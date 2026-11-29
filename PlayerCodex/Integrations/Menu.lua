local _, ns = ...

-- MenuEntry (menu-integration.md): "Codex Note", or "Edit Codex Note" with the note's
-- status icon, at the very end of every player menu, after a divider (MENU-001..010).
-- Registers through Init at PLAYER_LOGIN: nothing touches the game at file load.
--   MenuEntry.TAGS   the UnitPopup menus it joins, as "MENU_UNIT_" .. tag
--   MenuEntry.Resolve(contextData) -> entry | nil  what a menu gets, worked out before
--       anything is added. nil: no entry (not a player, the player's own character, no
--       name). { reason }: a disabled entry whose tooltip says why (the name is
--       unreadable, MENU-006; a Forever name without a surname, MENU-007). Else
--       { key, display, unit, noted, icon }: an enabled one.
--     The name comes from the unit first (MENU-005/009: in PvP UnitName can stay readable
--     where the menu's own name, from UnitNameUnmodified, is secret), then from
--     contextData.name and its second part (surname on Forever, server on Retail). On
--     Retail a missing realm is the player's (MENU-010, Names).
-- The ModifyMenu callback (one Guard.Safe wrapper for every tag) resolves first, then adds
-- CreateDivider and CreateButton together: a failure adds nothing (NFR-004). It never
-- reads, moves or changes Blizzard's elements. It runs while chat is restricted
-- (SAFE-009: the note flow works in a PvP match). The click (the button's responder) and
-- the icon initializer are Guard.Safe wrappers too, built once here.
local MenuEntry = {}
ns.MenuEntry = MenuEntry

local Guard, Names, Store, Icons, Client, L = ns.Guard, ns.Names, ns.Store, ns.Icons, ns.Client, ns.L

MenuEntry.TAGS = {
  "TARGET", "FOCUS", "PLAYER", "PARTY", "RAID_PLAYER", "RAID", "ENEMY_PLAYER",
  "FRIEND", "FRIEND_OFFLINE", "CHAT_ROSTER", "GUILD", "GUILD_OFFLINE",
  "COMMUNITIES_WOW_MEMBER", "COMMUNITIES_GUILD_MEMBER", "RECENT_ALLY", "RECENT_ALLY_OFFLINE",
  "PVP_SCOREBOARD", "WORLD_STATE_SCORE",
}

-- contextData's second name part: Forever's UnitPopup stores it as surname, Retail's as
-- server (UnitPopupShared.lua:33-52).
local SECOND = Client.IS_FOREVER and "surname" or "server"

-- The logged-in character's own key (MENU-008: chat, guild and community menus carry
-- no unit to compare).
local function isMe(key)
  local name, second = UnitName("player")
  if not Guard.CanRead(name) or not Guard.CanRead(second) then return false end
  return Names.FromParts(name, second) == key
end

function MenuEntry.Resolve(contextData)
  if not Guard.CanRead(contextData) or type(contextData) ~= "table" then return nil end
  local unit = contextData.unit
  if not Guard.CanRead(unit) or type(unit) ~= "string" then unit = nil end
  local name, second
  if unit then
    local isPlayer = UnitIsPlayer(unit)
    if Guard.CanRead(isPlayer) then
      if isPlayer ~= true then return nil end
      local me = UnitIsUnit(unit, "player")
      if Guard.CanRead(me) and me == true then return nil end
      name, second = UnitName(unit)
      if not Guard.CanRead(name) or not Guard.CanRead(second) then name, second = nil, nil end
    end
  end
  if name == nil then
    name, second = contextData.name, contextData[SECOND]
    if not Guard.CanRead(name) or not Guard.CanRead(second) then
      return { reason = L["Not available during this match. The player's name is hidden by Blizzard until the match ends."] }
    end
  end
  local key, full = Names.FromParts(name, second)
  if key == nil or isMe(key) then return nil end
  if not full then
    return { reason = L["Full name unavailable here. Player Codex needs the full first and last name."] }
  end
  local note = Store.Get(key)
  return { key = key, display = Names.Display(name, second), unit = unit, noted = note ~= nil,
    icon = note and Icons.Path(note.status) }
end

-- context gets the unit's class (file name), race, level and guild, each only when
-- readable, and only while the unit is still the entry's character (DATA-006/007).
local function details(unit, key, context)
  local name, second = UnitName(unit)
  if not Guard.CanRead(name) or not Guard.CanRead(second) or Names.FromParts(name, second) ~= key then return end
  local okClass, _, classFile = pcall(UnitClass, unit)
  if okClass and Guard.CanRead(classFile) then context.class = classFile end
  local okRace, race = pcall(UnitRace, unit)
  if okRace and Guard.CanRead(race) then context.race = race end
  local okLevel, level = pcall(UnitLevel, unit)
  if okLevel and Guard.CanRead(level) then context.level = level end
  local okGuild, guild = pcall(GetGuildInfo, unit)
  if okGuild and Guard.CanRead(guild) then context.guild = guild end
end

-- The responder (Pick calls it with the entry as data): the note window for the
-- entry's character (MENU-004). Returns nothing, so the menu closes.
local click = Guard.Safe(function(entry)
  local context = { name = entry.display }
  if entry.unit then details(entry.unit, entry.key, context) end
  ns.NoteWindow.Open(entry.key, context)
end)

-- The status icon (13, as in tooltips) before the label, attached through the
-- compositor as Blizzard's own menu buttons do (MENU-003, Shape-First).
local decorate = Guard.Safe(function(button, description)
  local icon = button:AttachTexture()
  icon:SetSize(Icons.SIZES.tooltip, Icons.SIZES.tooltip)
  icon:SetPoint("LEFT")
  icon:SetTexture(description:GetData().icon)
  button.fontString:SetPoint("LEFT", icon, "RIGHT", 6, 0)
end)

local onMenu = Guard.Safe(function(_, root, contextData)
  local entry = MenuEntry.Resolve(contextData)
  if entry == nil then return end
  local label = entry.noted and L["Edit Codex Note"] or L["Codex Note"]
  root:CreateDivider()
  if entry.reason then
    local button = root:CreateButton(label)
    button:SetEnabled(false)
    button:SetTitleAndTextTooltip(label, entry.reason)
    return
  end
  local button = root:CreateButton(label, click, entry)
  if entry.icon then button:AddInitializer(decorate) end
end)

ns.Init.Register("Menu", function()
  for _, tag in ipairs(MenuEntry.TAGS) do Menu.ModifyMenu("MENU_UNIT_" .. tag, onMenu) end
end)
