local _, ns = ...

-- Group (TASK-051, 1.2.0; docs/superpowers/specs/2026-12-08-rate-after-group-design.md; DR-014
-- amended): the party read on the client's group events and handed to GroupWatch, and the post-hook
-- on the game's kick. Nothing touches the game at file load.
--   Init.Register("Group"): at PLAYER_LOGIN GroupWatch.Init({ now = time, state =
--     Store.Setting("rateWatch"), known = a note in Store (1.3.1) }), one frame for GROUP_ROSTER_UPDATE, GROUP_LEFT and
--     PLAYER_ENTERING_WORLD, and hooksecurefunc(C_PartyInfo, "UninviteUnit", onKick) when that is a
--     function (both clients have it: PartyInfoDocumentation.lua:596-607; every kick calls it:
--     UnitPopupSharedButtonMixins.lua:620-624, 896, SlashCommands.lua:875, and the deprecated
--     UninviteUnit global, Deprecated_PartyInfo.lua:36-37)
--   Group.Announce(fn)  fn(entry) for each player GroupWatch announces, and for the party record it
--     announces when the group ends for you (1.3.1) (RateLine); one subscriber, under its own Guard.Safe
--   Group.Refresh()  the setting changed: off, GroupWatch.Reset(); on, the party read now
-- While Store.Setting("askAfterGroup") is on, each event reads, in this order: the kind ("raid"
-- in a raid, a battleground or an arena; "none" out of a group; else "party"; an unreadable answer,
-- or an IsInInstance that raises, reads nothing), then party1..party4 by UnitName through
-- Guard.CanRead (a secret name or second part, or UNKNOWNOBJECT, a name the client has not got yet
-- (1.5.2): members nil, so GroupWatch keeps the last roster, and no unit read after it), each
-- member's details as the menu reads them
-- (Menu.lua:137-147); a unit UnitIsPlayer says is no player (a follower dungeon's NPC, a Delves
-- companion) is left out. Nothing is read before the first PLAYER_ENTERING_WORLD (the client can
-- send GROUP_ROSTER_UPDATE at login before it); its isInitialLogin starts a new session
-- (GroupWatch.NewSession, whatever the setting) before the read; a /reload keeps the clocks. onKick keys a readable
-- string name with Names.Key (the menu's "Name-Realm", "Name" or Forever's "First Surname",
-- UnitPopupUtils.lua:121-135) and only records it, and only in an instance (IsInInstance's type
-- readable and not "none": a dungeon's kick vote; 1.5.2, TASK-060, the owner, 2026-12-30, after a
-- layer swap: "dodaj tih 5 min"); a kick in the open world, or where the type is unreadable, is a
-- leave like any other (a line after 5 minutes together).
local Group = {}
ns.Group = Group

local Guard, Names, Store, GroupWatch = ns.Guard, ns.Names, ns.Store, ns.GroupWatch

local UNITS = { "party1", "party2", "party3", "party4" }
local EVENTS = { "GROUP_ROSTER_UPDATE", "GROUP_LEFT", "PLAYER_ENTERING_WORLD" }

local announce
local entered = false
-- members() answers in these, refilled at each read: GroupWatch copies what it keeps, so a roster
-- event makes no garbage (the owner, 2026-12-09: as little memory as it can).
local answer, pool, NOBODY = {}, {}, {} -- the first PLAYER_ENTERING_WORLD came: roster events before it read nothing

local function enabled() return Store.Setting("askAfterGroup") == true end
-- 1.3.1 (TASK-054): a player the codex has gets no rate line (GroupWatch asks when they leave).
local function known(key) return Store.Get(key) ~= nil end

-- "raid", "none", "party", or nil when the client's answer is unreadable.
local function kind()
  local ok, _, instanceType = pcall(IsInInstance)
  if not ok or not Guard.CanRead(instanceType) then return nil end
  if instanceType == "pvp" or instanceType == "arena" then return "raid" end
  local raid = IsInRaid()
  if not Guard.CanRead(raid) then return nil end
  if raid then return "raid" end
  local grouped = IsInGroup()
  if not Guard.CanRead(grouped) then return nil end
  return grouped and "party" or "none"
end

local function details(i, unit, name, second)
  local d = pool[i]
  if d == nil then
    d = {}
    pool[i] = d
  end
  d.name, d.class, d.race, d.level, d.guild = Names.Display(name, second), nil, nil, nil, nil
  local okClass, _, classFile = pcall(UnitClass, unit)
  if okClass and Guard.CanRead(classFile) then d.class = classFile end
  local okRace, race = pcall(UnitRace, unit)
  if okRace and Guard.CanRead(race) then d.race = race end
  local okLevel, level = pcall(UnitLevel, unit)
  if okLevel and Guard.CanRead(level) then d.level = level end
  local okGuild, guild = pcall(GetGuildInfo, unit)
  if okGuild and Guard.CanRead(guild) then d.guild = guild end
  return d
end

-- UnitName's answer for a unit whose name the client has not got yet (UNKNOWNOBJECT, "Unknown" in
-- enUS; Blizzard_RaidUI.lua:705-706 skips it), or false on a client without it.
local function unknown()
  local u = UNKNOWNOBJECT
  return type(u) == "string" and u
end

-- The readable party ({ [key] = details }), or nil at the first unreadable name.
local function members()
  local out = answer
  for k in pairs(out) do out[k] = nil end
  for i, unit in ipairs(UNITS) do
    local name, second = UnitName(unit)
    if not Guard.CanRead(name) or not Guard.CanRead(second) then return nil end
    if name == unknown() then return nil end -- not got yet: as unreadable (1.5.2)
    if type(name) == "string" and name ~= "" then
      local okPlayer, player = pcall(UnitIsPlayer, unit) -- a follower or a companion is no player
      if okPlayer and Guard.CanRead(player) and player == true then
        local key = Names.FromParts(name, second)
        if key then out[key] = details(i, unit, name, second) end
      end
    end
  end
  return out
end

local function read()
  local k = kind()
  if k == nil then return end
  local party = NOBODY
  if k == "party" then party = members() end -- nil when a name is unreadable: the last roster stays
  local entries = GroupWatch.Roster(k, party)
  for _, e in ipairs(entries) do
    if announce then announce(e) end
  end
end

local onEvent = Guard.Safe(function(_, event, isInitialLogin)
  if event == "PLAYER_ENTERING_WORLD" then
    entered = true
    if Guard.CanRead(isInitialLogin) and isInitialLogin == true then GroupWatch.NewSession() end
  end
  if not entered or not enabled() then return end
  read()
end)

-- Whether a kick now is made in an instance (a dungeon, a scenario or a Delve, a raid's instance):
-- a readable instance type that is not "none". In the open world, where a layer swap's player is
-- removed a minute after joining, a kick counts only through the 5 minutes together (1.5.2).
local function instanced()
  local ok, _, instanceType = pcall(IsInInstance)
  return ok and Guard.CanRead(instanceType) and type(instanceType) == "string" and instanceType ~= "none"
end

local onKick = Guard.Safe(function(name)
  if not enabled() or not Guard.CanRead(name) or type(name) ~= "string" or not instanced() then return end
  local key = Names.Key(name)
  if key then GroupWatch.Kicked(key) end
end)

function Group.Announce(fn)
  if type(fn) == "function" then announce = Guard.Safe(fn) end
end

Group.Refresh = Guard.Safe(function()
  if not enabled() then return GroupWatch.Reset() end
  if entered then read() end
end)

ns.Init.Register("Group", function()
  GroupWatch.Init({ now = time, state = Store.Setting("rateWatch"), known = known })
  local frame = CreateFrame("Frame")
  for _, event in ipairs(EVENTS) do frame:RegisterEvent(event) end
  frame:SetScript("OnEvent", onEvent)
  if type(C_PartyInfo) == "table" and type(C_PartyInfo.UninviteUnit) == "function" then
    hooksecurefunc(C_PartyInfo, "UninviteUnit", onKick)
  end
end)
