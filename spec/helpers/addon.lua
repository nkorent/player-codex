-- Addon spec helper: a minimal fake WoW environment.
--   env(extra) -> env, out
--     env.flush()   runs queued C_Timer.After callbacks (and ones they queue)
--     env.frames    every frame the minimal CreateFrame made
--     env.errors    errors sent to geterrorhandler() (Guard never sends any: assert empty)
--     out           the printed lines
--   load(files, extra) -> ns, env, out
--     loads the listed PlayerCodex/ files (relative paths) into env.
--   writes(env)     the global names written since the env was made (or cleared), in
--                   order; clearWrites(env) forgets them
--   assign(env, name, value)  sets a global as the client does (the SavedVariables), not
--                   logged as the addon's write
--   leaks(env)      the written names that are not the addon's own (OWN_GLOBALS), plus
--                   "<name> (rawset)" for each global set around the log, sorted
--   OWN_GLOBALS     patterns of the globals the addon may create (own_globals.lua)
-- The client is Forever 1.60.1 (interface 16001) in enUS. For widgets and the
-- modern APIs use spec/helpers/ui.lua, which builds on this env; project constants and
-- name APIs: ui.load's `client` option.
--   LUA_GLOBALS     the standard Lua globals the env has (STANDARD, LIBRARIES, type), as
--                   a set
--
-- The env is what the client gives an addon, and nothing of the host Lua: the
-- standard globals WoW has (copies of string, table, math, coroutine and bit), the
-- fakes below and the extras. Anything else reads as nil, as an unknown global does
-- in the game; io, os, require, debug and jit do not exist there. type() is
-- secret-aware (spec/helpers/secret.lua). date() formats in UTC (WoW uses local
-- time) and debugstack() reads the host stack, in the client's line format.
-- Known limits (DR-010, checked in game): debugstack() reads the LuaJIT stack while the
-- client runs PUC Lua 5.1, so frame counts can differ; C_Timer.After runs callbacks
-- from flush() in queue order whatever the delay; the real CallbackRegistry dispatches
-- in unordered pairs() order (the fake: registration order), and Menu.ModifyMenu also
-- calls SignalUpdate (not faked).
-- The env is an empty proxy: every global write goes through it and is logged, so
-- writes inside functions are seen; a rawset(_G, ...) lands on the proxy itself, and a
-- rawget(_G, name) reads the store, as it reads the globals table in game.
local load_addon = require("spec.helpers.load_addon")
local secret = require("spec.helpers.secret")

local M = {}

M.ADDON_DIR = "PlayerCodex"

M.OWN_GLOBALS = require("spec.helpers.own_globals").names

local STANDARD = {
  "assert", "error", "ipairs", "pairs", "next", "pcall", "xpcall", "select", "tonumber",
  "tostring", "unpack", "rawequal", "rawget", "rawset", "setmetatable", "getmetatable",
}
local LIBRARIES = { "string", "table", "math", "coroutine", "bit" }

-- The standard Lua globals the env has (STANDARD, LIBRARIES and type), as a set.
M.LUA_GLOBALS = { type = true }
for _, name in ipairs(STANDARD) do M.LUA_GLOBALS[name] = true end
for _, name in ipairs(LIBRARIES) do M.LUA_GLOBALS[name] = true end

local function copy(t)
  local out = {}
  for k, v in pairs(t) do out[k] = v end
  return out
end

-- debugstack(start): the stack from level `start` (1 = the caller), one frame per
-- line as the client prints it ("file:line: in function ..."), without the header.
local traceback = debug.traceback
local function debugstack(start)
  local lines = {}
  for line in traceback("", (start or 1) + 1):gmatch("[^\n]+") do
    if line ~= "stack traceback:" then lines[#lines + 1] = (line:gsub("^%s+", "")) end
  end
  return table.concat(lines, "\n") .. "\n"
end

local hostDate = os.date
-- An env's globals and its write log live on its own metatable (__index, log), not in weak-keyed
-- side tables: LuaJIT has no ephemerons, and store._G = env would keep every env alive.
local function meta(env) return getmetatable(env) end

function M.env(extra)
  local out, queue, frames, errors = {}, {}, {}, {}
  local store = {}
  for _, name in ipairs(STANDARD) do store[name] = _G[name] end
  for _, name in ipairs(LIBRARIES) do
    if type(_G[name]) == "table" then store[name] = copy(_G[name]) end
  end
  store.type = secret.type

  local log = {}
  local env = setmetatable({}, {
    __index = store,
    __newindex = function(_, k, v)
      log[#log + 1] = k
      store[k] = v
    end,
    log = log,
  })

  store._G = env
  -- In game _G is the globals table itself, so rawget(_G, name) reads what the client set; here
  -- that is the store behind the proxy. Any other table: Lua's rawget (it raises on a non-table).
  local luaRawget = rawget
  store.rawget = function(t, k)
    if t == env then t = store end
    return luaRawget(t, k)
  end
  store.geterrorhandler = function() return function(e) errors[#errors + 1] = tostring(e) end end
  -- print (Blizzard_PrintHandler.lua:66-72, 84-95; Forever 1.60.1 and live 12.1.5
  -- alike): the default handler joins tostring of every argument with " " and adds the
  -- line to DEFAULT_CHAT_FRAME (here: out); print runs it under securecall(pcall), so a
  -- failing handler (tostring of a secret, say) goes to the error handler and print
  -- itself raises nothing and returns nothing.
  local function printHandler(...)
    local parts = {}
    for i = 1, select("#", ...) do parts[i] = tostring((select(i, ...))) end
    out[#out + 1] = table.concat(parts, " ")
  end
  store.print = function(...)
    local ok, err = pcall(printHandler, ...)
    if not ok then store.geterrorhandler()(err) end
  end
  store.SlashCmdList = {}
  store.CreateFrame = function()
    local f = { events = {} }
    function f:RegisterEvent(e) self.events[e] = true end
    function f:UnregisterEvent(e) self.events[e] = nil end
    function f:SetScript(name, fn) self[name == "OnEvent" and "onEvent" or name] = fn end
    frames[#frames + 1] = f
    return f
  end
  store.C_Timer = { After = function(_, fn) queue[#queue + 1] = fn end }
  store.InCombatLockdown = function() return false end
  store.GetBuildInfo = function() return "1.60.1", "71139", "Nov 1 2026", 16001 end
  store.GetLocale = function() return "enUS" end
  store.time = function() return 1234 end
  store.date = function(fmt, t)
    fmt = fmt or "%c"
    if fmt:sub(1, 1) == "!" then fmt = fmt:sub(2) end
    return hostDate("!" .. fmt, t or env.time())
  end
  store.debugstack = debugstack
  for k, v in pairs(extra or {}) do store[k] = v end
  store.frames = frames
  store.errors = errors
  store.flush = function()
    while #queue > 0 do table.remove(queue, 1)() end
  end
  return env, out
end

function M.writes(env)
  return copy(meta(env).log)
end

-- Sets a global as the client does (SavedVariables), not logged as the addon's write.
function M.assign(env, name, value)
  meta(env).__index[name] = value
end

function M.clearWrites(env)
  local log = meta(env).log
  for i = #log, 1, -1 do log[i] = nil end
end

local function own(name)
  if type(name) ~= "string" then return false end
  for _, p in ipairs(M.OWN_GLOBALS) do
    if name:match(p) then return true end
  end
  return false
end

function M.leaks(env)
  local found, seen = {}, {}
  for _, name in ipairs(meta(env).log) do
    if not own(name) and not seen[name] then
      seen[name] = true
      found[#found + 1] = tostring(name)
    end
  end
  for name in pairs(env) do found[#found + 1] = tostring(name) .. " (rawset)" end
  table.sort(found)
  return found
end

function M.load(files, extra)
  local env, out = M.env(extra)
  local ns = load_addon(M.ADDON_DIR, files, env)
  return ns, env, out
end

return M
