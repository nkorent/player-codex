local _, ns = ...

-- GroupWatch (TASK-051, 1.2.0; DR-003; docs/superpowers/specs/2026-12-08-rate-after-group-design.md):
-- who gets a rate line when they leave your party. Pure: no WoW API, no global; the clock is
-- opts.now. Group.lua reads the roster and the kicks and hands them here; RateLine prints
-- what Roster returns; RateCard shows Rows.
--   GroupWatch.Init({ now = fn, state = tbl })  state is Store.Setting("rateWatch"), read and
--       written in place, so the clocks and lines survive /reload; content of the wrong shape
--       (a time that is no number from 0 up, a key that is no string) is dropped. A state that
--       is no table: a table of GroupWatch's own
--   GroupWatch.Roster(kind, members) -> { entry, ... }  the players to announce now (no one: a shared
--       empty list, read only).
--       kind "party": members ({ [key] = { name, class, race, level, guild } }, the readable
--         party without yourself) replace the roster: a new key starts its clock, a key that
--         is gone has left. members nil (names unreadable): the last roster stays, and a
--         player found gone once names are readable again left when last seen
--       kind "none" (no group): every tracked member has left
--       kind "raid" (a raid, a battleground or an arena): the roster and kicks are dropped,
--         nothing is announced
--     A leaver is announced when the two of you were together MIN_TOGETHER seconds or more,
--     or you kicked them within KICK_WINDOW seconds, and they had no line in the last QUIET
--     seconds. entry = { key, name, class, race, level, guild, at }, kept for Rows
--   GroupWatch.Kicked(key)  a kick by you (the post-hook on C_PartyInfo.UninviteUnit)
--   GroupWatch.Rows(key) -> { entry, ... }  the card's rows: key's own entry (or { key = key })
--       first, then the other lines of the last QUIET seconds, newest first, MAX_ROWS at most;
--       older lines are dropped
--   GroupWatch.NewSession()  a login (not a /reload): the roster and kicks are dropped, so a
--       group that ended while you were away prints nothing; the lines stay
--   GroupWatch.Reset()  the setting turned off: roster, kicks and lines dropped
local GroupWatch = {}
ns.GroupWatch = GroupWatch

GroupWatch.MIN_TOGETHER = 300 -- 5 minutes in the party together
GroupWatch.KICK_WINDOW = 120 -- long enough for a Dungeon Finder kick vote
GroupWatch.QUIET = 3600 -- one line per player per hour
GroupWatch.MAX_ROWS = 5

local DETAILS = { "name", "class", "race", "level", "guild" }

local now = function() return 0 end
local state = { members = {}, kicks = {}, lines = {} }
local hidden = false -- names were unreadable at the last Roster

local function isTime(v) return type(v) == "number" and v >= 0 and v == v and v < math.huge end

-- t when it is a table, else a new one in place of the field.
local function field(s, name)
  if type(s[name]) ~= "table" then s[name] = {} end
  return s[name]
end

local function repair(s)
  local members, kicks, lines = field(s, "members"), field(s, "kicks"), field(s, "lines")
  for key, m in pairs(members) do
    if type(key) ~= "string" or type(m) ~= "table" or not isTime(m.since) or not isTime(m.seen) then
      members[key] = nil
    end
  end
  for key, at in pairs(kicks) do
    if type(key) ~= "string" or not isTime(at) then kicks[key] = nil end
  end
  local good = {}
  for _, e in ipairs(lines) do
    if type(e) == "table" and type(e.key) == "string" and isTime(e.at) then good[#good + 1] = e end
  end
  for i = #lines, 1, -1 do lines[i] = nil end
  for i, e in ipairs(good) do lines[i] = e end
end

function GroupWatch.Init(opts)
  if type(opts) ~= "table" or type(opts.now) ~= "function" then return false end
  now = opts.now
  state = type(opts.state) == "table" and opts.state or {}
  repair(state)
  hidden = false
  return true
end

local function prune(t)
  local lines = state.lines
  for i = #lines, 1, -1 do
    if t - lines[i].at >= GroupWatch.QUIET then table.remove(lines, i) end
  end
end

local function quiet(key, t)
  for _, e in ipairs(state.lines) do
    if e.key == key and t - e.at < GroupWatch.QUIET then return true end
  end
  return false
end

local function entry(key, m, t)
  local e = { key = key, at = t }
  for _, f in ipairs(DETAILS) do e[f] = m[f] end
  return e
end

-- key's member m has left, last there at leftAt: announced or not.
-- The answer of a Roster that announces no one: one shared empty list (callers only read it), so a
-- roster event makes no garbage (the owner, 2026-12-09: as little memory as it can).
local NONE = {}

local function left(key, m, leftAt, t, out)
  local kick = state.kicks[key]
  state.kicks[key] = nil
  local together = leftAt - m.since >= GroupWatch.MIN_TOGETHER
  local kicked = kick ~= nil and t - kick <= GroupWatch.KICK_WINDOW
  if (together or kicked) and not quiet(key, t) then
    local e = entry(key, m, t)
    state.lines[#state.lines + 1] = e
    if out == NONE then out = {} end
    out[#out + 1] = e
  end
  return out
end

local function clear(t)
  for k in pairs(t) do t[k] = nil end
end

-- The members and kicks emptied in place (a raid's every roster event comes here).
local function drop()
  clear(state.members)
  clear(state.kicks)
end

function GroupWatch.Roster(kind, members)
  local t, out = now(), NONE
  prune(t)
  if kind == "raid" then
    drop()
    hidden = false
    return out
  end
  local current = state.members
  if kind == "none" then
    for key, m in pairs(current) do out = left(key, m, hidden and m.seen or t, t, out) end
    drop()
    hidden = false
    return out
  end
  if type(members) ~= "table" then
    hidden = true
    return out
  end
  for key, m in pairs(current) do
    if members[key] == nil then
      out = left(key, m, hidden and m.seen or t, t, out)
      current[key] = nil
    end
  end
  for key, details in pairs(members) do
    if type(key) == "string" and type(details) == "table" then
      local m = current[key]
      if not m then
        m = { since = t }
        current[key] = m
      end
      m.seen = t
      for _, f in ipairs(DETAILS) do m[f] = details[f] end
    end
  end
  hidden = false
  return out
end

function GroupWatch.Kicked(key)
  if type(key) ~= "string" or key == "" then return end
  state.kicks[key] = now()
end

function GroupWatch.Rows(key)
  local t = now()
  prune(t)
  local lines, rows = state.lines, {}
  local own
  for i = #lines, 1, -1 do
    if lines[i].key == key then own = lines[i] break end
  end
  rows[1] = own or { key = key }
  local others = {}
  for i, e in ipairs(lines) do
    if e.key ~= key then others[#others + 1] = { e = e, i = i } end
  end
  table.sort(others, function(a, b)
    if a.e.at ~= b.e.at then return a.e.at > b.e.at end
    return a.i > b.i
  end)
  for _, o in ipairs(others) do
    if #rows >= GroupWatch.MAX_ROWS then break end
    rows[#rows + 1] = o.e
  end
  return rows
end

function GroupWatch.NewSession()
  drop()
  hidden = false
end

function GroupWatch.Reset()
  drop()
  local lines = state.lines
  for i = #lines, 1, -1 do lines[i] = nil end
  hidden = false
end
