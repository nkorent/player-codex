local _, ns = ...

-- Guard (DR-005): makes "never error" structural.
--
-- Restriction state
--   Guard.Start()             creates Guard's event frame (once) and refreshes; Init
--                             calls it at PLAYER_LOGIN. Refreshes on PLAYER_ENTERING_WORLD,
--                             ZONE_CHANGED_NEW_AREA and one frame after
--                             ADDON_RESTRICTION_STATE_CHANGED (the query reads false
--                             during that event's dispatch)
--   Guard.IsChatLocked()      Encounter, ChallengeMode, PvPMatch, Map or Chat is active,
--                             or the state is unknown (missing API, query error,
--                             unreadable result). Combat alone never locks. True
--                             before the first refresh
--   Guard.ActiveRestrictions()  the active locking restrictions, in a fixed order (a
--                             copy; empty while locked when the state is unknown)
--   Guard.OnChange(cb)        cb(locked, active) after a refresh that changed either;
--                             each subscriber runs under its own Safe
--
-- Readability
--   Guard.CanRead(v)          canaccessvalue(v), else not issecretvalue(v), else true
--   Guard.CanReadAll(...)     every argument passes CanRead (true for none)
--
-- Safety net
--   Guard.Safe(fn, fallback...)  a tagged wrapper that calls fn. When fn throws, the
--                             wrapper records {time, msg, stack} in a 20-entry ring
--                             and returns fallback(...) (called with the original
--                             arguments) when fallback is a function, else the
--                             fallback values. Nothing reaches the error handler.
--                             Call Safe once, at registration, and reuse the wrapper:
--                             its success path allocates nothing
--   Guard.PassThrough(...)    returns its arguments (a generic fallback)
--   Guard.IsWrapped(f)        f is a Safe wrapper (a raw lookup: safe on any value)
--   Guard.Errors()            the ring entries, oldest first (a new list)
--   Guard.UseLog(log, version)  (1.5.0; the owner, 2026-12-28) the ring moves into log, Store's
--                             log section in the SavedVariables, so it outlasts a /reload and a
--                             login: log's entries of the wrong shape dropped (a field of the
--                             wrong type cleared), the ring's entries after them stamped with
--                             version, the newest RING_SIZE kept; from then on each entry is
--                             { time, msg, stack (its first STACK_MAX bytes), version }. Nothing
--                             for a log that is no table
--   Guard.Record(note)        a non-throw note for DebugReport (e.g. a self-disabled
--                             adapter); never touches the ring
--
-- Report
--   Guard.SetAdapterSource(fn)  fn() -> a list of adapter names for DebugReport
--   Guard.DebugReport()       the debug lines: the addon's version (UseLog's), client, build, secret restrictions,
--                             each restriction's live state, the cached lock,
--                             adapters, notes and recent errors
local Guard = {}
ns.Guard = Guard

local L = ns.L or setmetatable({}, { __index = function(_, k) return k end })
local Locale = ns.Locale or { format = string.format }

local RING_SIZE = 20
Guard.STACK_MAX = 1000 -- a saved stack's bytes at most: the log stays small in the SavedVariables
local NOTES_SIZE = 20
local LOCKING = { "Encounter", "ChallengeMode", "PvPMatch", "Map", "Chat" }
local ALL = { "Combat", "Encounter", "ChallengeMode", "PvPMatch", "Map", "Chat" }
local EVENTS = { "PLAYER_ENTERING_WORLD", "ZONE_CHANGED_NEW_AREA", "ADDON_RESTRICTION_STATE_CHANGED" }

local function pack(...) return { n = select("#", ...), ... } end

---------------------------------------------------------------------------
-- Readability
---------------------------------------------------------------------------
function Guard.CanRead(v)
  if type(canaccessvalue) == "function" then
    local ok, r = pcall(canaccessvalue, v)
    return ok and r == true
  end
  if type(issecretvalue) == "function" then
    local ok, r = pcall(issecretvalue, v)
    return ok and r == false
  end
  return true
end

function Guard.CanReadAll(...)
  for i = 1, select("#", ...) do
    if not Guard.CanRead((select(i, ...))) then return false end
  end
  return true
end

---------------------------------------------------------------------------
-- Safety net
---------------------------------------------------------------------------
local tagged = setmetatable({}, { __mode = "k" })
local ring = {}
local notes = {}
local version -- the addon's version, once UseLog has it
local CAPTURED = {} -- marks what the xpcall handler returns

-- The xpcall message handler: the error plus the stack where it was raised.
-- debugstack counts every frame, C ones included: 1 is pcall, 2 this handler, 3 the
-- frame that raised (or error's C frame, which firstLine skips).
local function capture(err)
  local stack
  if type(debugstack) == "function" then
    local ok, s = pcall(debugstack, 3)
    if ok and type(s) == "string" then stack = s end
  end
  return { [CAPTURED] = true, err = err, stack = stack }
end

local function now()
  local ok, t = pcall(time)
  if ok and type(t) == "number" then return t end
  return 0
end

local function message(err)
  if not Guard.CanRead(err) then return L["(unreadable)"] end
  if type(err) == "string" then return err end
  local ok, s = pcall(tostring, err)
  if ok and type(s) == "string" then return s end
  return L["(unreadable)"]
end

-- c is what capture returned, or a plain error (from a failed fallback or handler).
local function record(c)
  pcall(function()
    local err, stack = c, nil
    if type(c) == "table" and rawget(c, CAPTURED) then err, stack = c.err, c.stack end
    if type(stack) == "string" and #stack > Guard.STACK_MAX then stack = stack:sub(1, Guard.STACK_MAX) end
    if #ring >= RING_SIZE then table.remove(ring, 1) end
    ring[#ring + 1] = { time = now(), msg = message(err), stack = stack, version = version }
  end)
end

local function finishFallback(ok, ...)
  if ok then return ... end
  record((...))
end

-- Slow path, used only when a wrapper is re-entered while a call is in flight (the
-- fast path's per-wrapper slot is taken): packs the arguments and builds a closure.
local function finish(fallback, fixed, args, ok, ...)
  if ok then return ... end
  record((...))
  if type(fallback) == "function" then
    return finishFallback(pcall(fallback, unpack(args, 1, args.n)))
  end
  return unpack(fixed, 1, fixed.n)
end

-- Safe is meant to be called once, at registration, with the wrapper reused. The
-- success path of a wrapper allocates nothing: Lua 5.1's xpcall takes no extra
-- arguments, so the call's arguments wait in a per-wrapper slot (built once here)
-- that a per-wrapper trampoline unpacks. The slot also keeps the arguments for a
-- function fallback to replay. A re-entrant or interleaved call (the slot is busy)
-- takes the slow path.
function Guard.Safe(fn, ...)
  local fallback = ...
  local fixed = type(fallback) ~= "function" and pack(...) or nil
  local slot, count, busy = {}, 0, false

  local function run() return fn(unpack(slot, 1, count)) end

  -- Hands the arguments back on the stack and frees the slot.
  local function release(n, ...)
    for i = 1, n do slot[i] = nil end
    busy = false
    return ...
  end

  local function settle(ok, ...)
    if ok then
      for i = 1, count do slot[i] = nil end
      busy = false
      return ...
    end
    record((...))
    if type(fallback) == "function" then
      return finishFallback(pcall(fallback, release(count, unpack(slot, 1, count))))
    end
    for i = 1, count do slot[i] = nil end
    busy = false
    return unpack(fixed, 1, fixed.n)
  end

  local function wrapper(...)
    if busy then
      local args = pack(...)
      return finish(fallback, fixed or pack(), args, xpcall(function() return fn(unpack(args, 1, args.n)) end, capture))
    end
    busy = true
    count = select("#", ...)
    for i = 1, count do slot[i] = (select(i, ...)) end
    return settle(xpcall(run, capture))
  end
  tagged[wrapper] = true
  return wrapper
end

function Guard.PassThrough(...) return ... end

function Guard.IsWrapped(f)
  return tagged[f] == true
end

function Guard.Errors()
  local out = {}
  for i, e in ipairs(ring) do out[i] = e end
  return out
end

function Guard.UseLog(log, v)
  if type(log) ~= "table" then return end
  version = type(v) == "string" and v or nil
  local kept = {}
  for _, e in ipairs(log) do
    if type(e) == "table" and type(e.time) == "number" and type(e.msg) == "string" then
      if type(e.stack) ~= "string" then e.stack = nil end
      if type(e.version) ~= "string" then e.version = nil end
      kept[#kept + 1] = e
    end
  end
  for _, e in ipairs(ring) do
    if e.version == nil then e.version = version end
    kept[#kept + 1] = e
  end
  for k in pairs(log) do log[k] = nil end
  for i = math.max(1, #kept - RING_SIZE + 1), #kept do log[#log + 1] = kept[i] end
  ring = log
end

function Guard.Record(note)
  local text = L["(unreadable)"]
  if Guard.CanRead(note) and type(note) == "string" then text = note end
  for _, n in ipairs(notes) do
    if n == text then return end
  end
  if #notes < NOTES_SIZE then notes[#notes + 1] = text end
end

---------------------------------------------------------------------------
-- Restriction state
---------------------------------------------------------------------------
-- true / false, or nil when the state cannot be known.
local function restrictionState(name)
  local api, enum = C_RestrictedActions, Enum
  if type(api) ~= "table" or type(enum) ~= "table" then return nil end
  local query, types = api.IsAddOnRestrictionActive, enum.AddOnRestrictionType
  if type(query) ~= "function" or type(types) ~= "table" or types[name] == nil then return nil end
  local ok, r = pcall(query, types[name])
  if not ok or not Guard.CanRead(r) or type(r) ~= "boolean" then return nil end
  return r
end

local function signature(locked, active)
  return (locked and "1" or "0") .. table.concat(active, ",")
end

-- Fail-closed until the first refresh.
local state = { locked = true, active = {} }
local notified = signature(state.locked, state.active)
local subscribers = {}
local pending = false
local frame

function Guard.IsChatLocked() return state.locked end

function Guard.ActiveRestrictions()
  local out = {}
  for i, name in ipairs(state.active) do out[i] = name end
  return out
end

function Guard.OnChange(cb)
  if type(cb) == "function" then subscribers[#subscribers + 1] = Guard.Safe(cb) end
end

local function notify()
  local snapshot = {}
  for i, cb in ipairs(subscribers) do snapshot[i] = cb end
  for _, cb in ipairs(snapshot) do cb(state.locked, Guard.ActiveRestrictions()) end
end

-- Combat is never queried: it does not lock chat.
local function refresh()
  local locked, active = false, {}
  for _, name in ipairs(LOCKING) do
    local on = restrictionState(name)
    if on == true then active[#active + 1] = name end
    if on ~= false then locked = true end
  end
  state.locked, state.active = locked, active
  local sig = signature(locked, active)
  if sig ~= notified then
    notified = sig
    notify()
  end
end

local deferred = Guard.Safe(function()
  pending = false
  refresh()
end)

local function onEvent(_, event)
  if event ~= "ADDON_RESTRICTION_STATE_CHANGED" then return refresh() end
  -- Provisional lock until the re-check, which runs once per frame.
  state.locked = true
  if pending then return end
  local timer = C_Timer
  if type(timer) ~= "table" or type(timer.After) ~= "function" then return end
  timer.After(0, deferred)
  pending = true
end

function Guard.Start()
  if frame then return end
  frame = CreateFrame("Frame")
  for _, e in ipairs(EVENTS) do pcall(frame.RegisterEvent, frame, e) end
  frame:SetScript("OnEvent", Guard.Safe(onEvent))
  refresh()
end

---------------------------------------------------------------------------
-- Report
---------------------------------------------------------------------------
local adapterSource

function Guard.SetAdapterSource(fn)
  adapterSource = fn
end

-- fn's results when the call succeeds and every result is readable, else nothing.
local function readable(fn, ...)
  local results = pack(pcall(fn, ...))
  if not results[1] or not Guard.CanReadAll(unpack(results, 2, results.n)) then return nil end
  return unpack(results, 2, results.n)
end

-- A readable string or number as text, else "unknown".
local function shown(v)
  if (type(v) == "string" or type(v) == "number") and Guard.CanRead(v) then return tostring(v) end
  return L["unknown"]
end

local function yesNo(v)
  if v == true then return L["yes"] end
  if v == false then return L["no"] end
  return L["unknown"]
end

local function clientLine()
  local version, build, interface
  if type(GetBuildInfo) == "function" then
    local r = pack(readable(GetBuildInfo))
    version, build, interface = r[1], r[2], r[4]
  end
  return Locale.format("Client: %s (build %s, interface %s)", shown(version), shown(build), shown(interface))
end

local function secretLine()
  local api, has = C_Secrets, nil
  if type(api) == "table" and type(api.HasSecretRestrictions) == "function" then
    has = readable(api.HasSecretRestrictions)
  end
  return Locale.format("Secret restrictions: %s", yesNo(has))
end

local function restrictionsLine()
  local parts = {}
  for i, name in ipairs(ALL) do
    local on = restrictionState(name)
    local word = L["unknown"]
    if on == true then word = L["on"] elseif on == false then word = L["off"] end
    parts[i] = name .. "=" .. word
  end
  return Locale.format("Restrictions: %s", table.concat(parts, ", "))
end

local function adaptersLine()
  local text = L["none"]
  if adapterSource ~= nil then
    local ok, list = pcall(adapterSource)
    if not ok or type(list) ~= "table" then
      text = L["unknown"]
    elseif #list > 0 then
      local names = {}
      for i, name in ipairs(list) do names[i] = shown(name) end
      text = table.concat(names, ", ")
    end
  end
  return Locale.format("Adapters: %s", text)
end

local function clock(t)
  if type(date) == "function" then
    local ok, s = pcall(date, "%Y-%m-%d %H:%M:%S", t)
    if ok and type(s) == "string" then return s end
  end
  return tostring(t)
end

-- The first stack line that is not the C side of the error call.
local function firstLine(stack)
  if type(stack) ~= "string" then return nil end
  for line in stack:gmatch("[^\n]+") do
    if line:sub(1, 3) ~= "[C]" then return line end
  end
  return nil
end

function Guard.DebugReport()
  local lines = {
    L["Player Codex debug"],
    Locale.format("Version: %s", shown(version)), -- 1.5.0: the report is meant to be sent (Report a bug)
    clientLine(),
    secretLine(),
    restrictionsLine(),
    Locale.format("Chat locked (cached): %s", yesNo(state.locked)),
    adaptersLine(),
  }
  if #notes > 0 then
    lines[#lines + 1] = L["Notes:"]
    for _, note in ipairs(notes) do lines[#lines + 1] = "  - " .. note end
  end
  lines[#lines + 1] = Locale.format("Recent errors: %s", #ring > 0 and #ring or L["none"])
  for _, e in ipairs(ring) do
    lines[#lines + 1] = "  [" .. clock(e.time) .. (e.version and ", " .. e.version or "") .. "] " .. e.msg
    local where = firstLine(e.stack)
    if where then lines[#lines + 1] = "    " .. where end
  end
  return lines
end
