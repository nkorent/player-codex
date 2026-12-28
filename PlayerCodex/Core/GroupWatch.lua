local _, ns = ...

-- GroupWatch (TASK-051, 1.2.0; DR-003; docs/superpowers/specs/2026-12-08-rate-after-group-design.md):
-- who gets a rate line when they leave your party. Pure: no WoW API, no global; the clock is
-- opts.now. Group.lua reads the roster and the kicks and hands them here; RateLine prints
-- what Roster returns; RateCard shows Rows.
--   GroupWatch.Init({ now = fn, state = tbl, known = fn })  state is Store.Setting("rateWatch"), read
--       and written in place, so the clocks and lines survive /reload; content of the wrong shape
--       (a time that is no number from 0 up, a key that is no string) is dropped. A state that
--       is no table: a table of GroupWatch's own. known(key) -> true for a player the codex has
--       (1.3.1, TASK-054): asked when they leave; no function, no one is known
--   GroupWatch.Roster(kind, members) -> { entry, ... }  the players to announce now (no one: a shared
--       empty list, read only).
--       kind "party": members ({ [key] = { name, class, race, level, guild } }, the readable
--         party without yourself) replace the roster: a new key starts its clock, a key that
--         is gone has left. members nil (names unreadable): the last roster stays, and a
--         player found gone once names are readable again left when last seen
--       kind "none" (no group: you left, were removed, or it disbanded; 1.3.1, TASK-054, the owner,
--         2026-12-10: "kada izades iz partija ti, da ti se pojavi poruka s linkom u chatu da rateas
--         party"): every tracked member has left, and one record is announced for them all,
--         { party = id, at, members = { entry, ... } } (the members sorted by name, ignoring case,
--         then by key), when one member would have had a line of their own (the rule below; those
--         members count as asked: their entries join the lines). Every member is on it, the
--         newcomer and a player the codex has too. Kept for Party, the last MAX_PARTIES (20)
--       kind "raid" (a raid, a battleground or an arena): the roster and kicks are dropped,
--         nothing is announced
--     A leaver is announced when the two of you were together MIN_TOGETHER seconds or more,
--     or you kicked them within KICK_WINDOW seconds, they had no line in the last QUIET
--     seconds, and known(key) is not true (the owner, 2026-12-10: "ako iz partija izade netko tko
--     je vec rated - za njega ne treba ispisivati nista u chatu"; no line, so not on the card
--     either). entry = { key, name, class, race, level, guild, at }, kept for Rows
--   GroupWatch.Party(id) -> { entry, ... } | nil  a kept party's members (read only); nil for a party
--       not kept (MAX_PARTIES newer ones ended since, or a Reset) or an id that is no number
--   GroupWatch.Kicked(key)  a kick by you (the post-hook on C_PartyInfo.UninviteUnit)
--   GroupWatch.Rows(key) -> { entry, ... }  the card's rows: key's own entry (or { key = key })
--       first, then the other lines of the last QUIET seconds, newest first, MAX_ROWS at most;
--       older lines are dropped
--   GroupWatch.NewSession()  a login (not a /reload): the roster and kicks are dropped, so a
--       group that ended while you were away prints nothing; the lines and parties stay
--   GroupWatch.Reset()  the setting turned off: roster, kicks, lines and parties dropped
local GroupWatch = {}
ns.GroupWatch = GroupWatch

GroupWatch.MIN_TOGETHER = 300 -- 5 minutes in the party together
GroupWatch.KICK_WINDOW = 120 -- long enough for a Dungeon Finder kick vote
GroupWatch.QUIET = 3600 -- one line per player per hour
GroupWatch.MAX_ROWS = 5
GroupWatch.MAX_PARTIES = 20 -- the parties whose link still opens the card (3 until 1.5.0; the owner, 2026-12-28)

local DETAILS = { "name", "class", "race", "level", "guild" }

local now = function() return 0 end
local function nobody() return false end
local known = nobody
local state = { members = {}, kicks = {}, lines = {}, parties = {} }
local hidden = false -- names were unreadable at the last Roster

local function isTime(v) return type(v) == "number" and v >= 0 and v == v and v < math.huge end
local function isId(v) return isTime(v) and v >= 1 and v % 1 == 0 end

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
  local parties, kept = field(s, "parties"), {}
  for _, p in ipairs(parties) do
    if type(p) == "table" and isId(p.party) and isTime(p.at) and type(p.members) == "table" then
      local members = {}
      for _, e in ipairs(p.members) do
        if type(e) == "table" and type(e.key) == "string" then members[#members + 1] = e end
      end
      p.members = members
      kept[#kept + 1] = p
    end
  end
  for i = #parties, 1, -1 do parties[i] = nil end
  for i = math.max(1, #kept - GroupWatch.MAX_PARTIES + 1), #kept do parties[#parties + 1] = kept[i] end
end

function GroupWatch.Init(opts)
  if type(opts) ~= "table" or type(opts.now) ~= "function" then return false end
  now = opts.now
  known = type(opts.known) == "function" and opts.known or nobody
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

-- Whether key's member m, gone at leftAt, gets a line of their own; their kick is used up.
local function due(key, m, leftAt, t)
  local kick = state.kicks[key]
  state.kicks[key] = nil
  local together = leftAt - m.since >= GroupWatch.MIN_TOGETHER
  local kicked = kick ~= nil and t - kick <= GroupWatch.KICK_WINDOW
  return (together or kicked) and not quiet(key, t) and known(key) ~= true
end

local function left(key, m, leftAt, t, out)
  if due(key, m, leftAt, t) then
    local e = entry(key, m, t)
    state.lines[#state.lines + 1] = e
    if out == NONE then out = {} end
    out[#out + 1] = e
  end
  return out
end

local function sortName(e)
  local n = type(e.name) == "string" and e.name or e.key
  return n:lower()
end

local function byName(a, b)
  local x, y = sortName(a), sortName(b)
  if x ~= y then return x < y end
  return a.key < b.key
end

-- The group ended for you at t: one record for its members when one of them is due, else NONE.
-- Nothing is made while no member is tracked (a roster event out of a group).
local function ended(current, t)
  if next(current) == nil then return NONE end
  local members, asked = {}, false
  for key, m in pairs(current) do
    local e = entry(key, m, t)
    members[#members + 1] = e
    if due(key, m, hidden and m.seen or t, t) then
      state.lines[#state.lines + 1] = e
      asked = true
    end
  end
  if not asked then return NONE end
  table.sort(members, byName)
  local parties = state.parties
  local last = parties[#parties]
  local p = { party = last and last.party + 1 or 1, at = t, members = members }
  parties[#parties + 1] = p
  while #parties > GroupWatch.MAX_PARTIES do table.remove(parties, 1) end
  return { p }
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
    out = ended(current, t)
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

function GroupWatch.Party(id)
  for _, p in ipairs(state.parties) do
    if p.party == id then return p.members end
  end
  return nil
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
  local parties = state.parties
  for i = #parties, 1, -1 do parties[i] = nil end
  hidden = false
end
