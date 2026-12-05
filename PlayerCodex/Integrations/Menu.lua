local _, ns = ...

-- MenuEntry (menu-integration.md): "Codex Note", or "Edit Codex Note" with the note's
-- marker (MARK-021: the 13-unit status icon while it shows, the coloured rating word after
-- the text while the word shows), at the very end of every player menu, after a divider
-- (MENU-001..010).
-- Registers through Init at PLAYER_LOGIN: nothing touches the game at file load.
--   MenuEntry.TAGS   the UnitPopup menus it joins, as "MENU_UNIT_" .. tag
--   MenuEntry.Resolve(contextData) -> entry | nil  what a menu gets, worked out before
--       anything is added. nil: no entry (not a player, the player's own character, no
--       name). { reason }: a disabled entry whose tooltip says why (the name is
--       unreadable, MENU-006; a Forever name without a surname, MENU-007). Else
--       { key, display, unit, noted, icon, word }: an enabled one; icon is the status icon's
--       path while Marker.ShowIcon(), word the escaped rating word in its lifted hue while
--       Marker.ShowWord() (each nil otherwise, and for a player with no note).
--     The name comes from the unit first (MENU-005/009: in PvP UnitName can stay readable
--     where the menu's own name, from UnitNameUnmodified, is secret), then from
--     contextData.name and its second part (surname on Forever; on Retail surname, then
--     server for 12.1.5). A name that still carries "-Realm" with no second part keys as
--     Names.FromChatSender would (Names.FromParts(name, nil) is Names.Key(name)). On
--     Retail a missing realm is the player's (MENU-010, Names).
--   MenuEntry.FromName(name) -> entry | nil  the same for a full name as the game lists it
--       (the chat-sender form; TASK-033, the Group Finder menus), in this order: unreadable:
--       { reason } (MENU-006), nothing else read; not a non-empty string: nil; no key from
--       Names.Key, or a Forever name without a surname: { reason, display } (MENU-007, the name);
--       the player's own key: nil; else { key, display, noted, icon, word } with no unit, so
--       its click captures no details. Resolve and FromName build that entry alike (enabled).
--   MenuEntry.AddButton(description, entry, label) -> button  one button with label on
--       description (a root or any element: a submenu). A reason entry: disabled, its tooltip
--       Blizzard's SetTitleAndTextTooltip(label, reason), no marker. Else the click opens
--       ns.NoteWindow.Open(key, { name = display }) (looked up at click time, plus the unit's
--       details while entry.unit), the coloured word after label while entry.word and the
--       icon initializer while entry.icon.
-- The ModifyMenu callback (one Guard.Safe wrapper for every tag) resolves first, then adds
-- CreateDivider, then its button through AddButton: a failure adds nothing (NFR-004). It never
-- reads, moves or changes Blizzard's elements. It runs while chat is restricted
-- (SAFE-009: the note flow works in a PvP match). The click (the button's responder) and
-- the icon initializer are Guard.Safe wrappers too, built once here.
local MenuEntry = {}
ns.MenuEntry = MenuEntry

local Guard, Names, Store, Icons, Client, L = ns.Guard, ns.Names, ns.Store, ns.Icons, ns.Client, ns.L
local Marker, Format = ns.Marker, ns.Format

MenuEntry.TAGS = {
  "TARGET", "FOCUS", "PLAYER", "PARTY", "RAID_PLAYER", "RAID", "ENEMY_PLAYER",
  "FRIEND", "FRIEND_OFFLINE", "CHAT_ROSTER", "GUILD", "GUILD_OFFLINE",
  "COMMUNITIES_WOW_MEMBER", "COMMUNITIES_GUILD_MEMBER", "RECENT_ALLY", "RECENT_ALLY_OFFLINE",
  "PVP_SCOREBOARD", "WORLD_STATE_SCORE",
}

-- The contextData fields that can hold the second name part, in order. UnitPopupManager:
-- OpenMenu (Blizzard_UnitPopupShared/UnitPopupShared.lua) stores it as surname on Forever
-- and on Retail 12.1.7 (:33-50), as server on Retail 12.1.5 (:33-46). Forever never reads
-- server, so a recent ally's realm is never keyed as a surname.
local SECOND = Client.IS_FOREVER and { "surname" } or { "surname", "server" }

-- The first SECOND field that is unreadable or set (nil when none is): a secret stops the
-- search before any comparison, so it gives the hidden-name entry, never the next field.
local function secondPart(contextData)
  for _, field in ipairs(SECOND) do
    local v = contextData[field]
    if not Guard.CanRead(v) or v ~= nil then return v end
  end
end

-- text in the lifted hue of status (Icons.TextColor, MARK-013), as a colour code.
local function colored(status, text)
  local r, g, b = Icons.TextColor(status)
  local floor = math.floor
  return ("|cff%02x%02x%02x%s|r"):format(floor(r * 255 + 0.5), floor(g * 255 + 0.5), floor(b * 255 + 0.5), text)
end

-- The logged-in character's own key (MENU-008: chat, guild and community menus carry
-- no unit to compare).
local function isMe(key)
  local name, second = UnitName("player")
  if not Guard.CanRead(name) or not Guard.CanRead(second) then return false end
  return Names.FromParts(name, second) == key
end

-- The enabled entry for key: its name for the window (display), the unit whose details the
-- click captures (nil: none), whether a note exists, and that note's marker: icon while
-- Marker.ShowIcon(), the escaped word in its lifted hue while Marker.ShowWord() (MARK-021).
local function enabled(key, display, unit)
  local note = Store.Get(key)
  local status = note and note.status
  return { key = key, display = display, unit = unit, noted = note ~= nil,
    icon = note and Marker.ShowIcon() and Icons.Path(status) or nil,
    word = note and Marker.ShowWord() and colored(status, Format.Escape(Marker.Word(status))) or nil }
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
    name, second = contextData.name, secondPart(contextData)
    if not Guard.CanRead(name) or not Guard.CanRead(second) then
      return { reason = L["Not available during this match. The player's name is hidden by Blizzard until the match ends."] }
    end
  end
  local key, full = Names.FromParts(name, second)
  if key == nil or isMe(key) then return nil end
  if not full then
    return { reason = L["Full name unavailable here. Player Codex needs the full first and last name."] }
  end
  return enabled(key, Names.Display(name, second), unit)
end

function MenuEntry.FromName(name)
  if not Guard.CanRead(name) then
    return { reason = L["Not available during this match. The player's name is hidden by Blizzard until the match ends."] }
  end
  if type(name) ~= "string" or name == "" then return nil end
  local key, has = Names.Key(name)
  if key == nil or not has then
    return { reason = L["Full name unavailable here. Player Codex needs the full first and last name."], display = name }
  end
  if isMe(key) then return nil end
  return enabled(key, Names.Display(name))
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

function MenuEntry.AddButton(description, entry, label)
  if entry.reason then
    local button = description:CreateButton(label)
    button:SetEnabled(false)
    button:SetTitleAndTextTooltip(label, entry.reason)
    return button
  end
  if entry.word then label = label .. " " .. entry.word end
  local button = description:CreateButton(label, click, entry)
  if entry.icon then button:AddInitializer(decorate) end
  return button
end

local onMenu = Guard.Safe(function(_, root, contextData)
  local entry = MenuEntry.Resolve(contextData)
  if entry == nil then return end
  local label = entry.noted and L["Edit Codex Note"] or L["Codex Note"]
  root:CreateDivider()
  MenuEntry.AddButton(root, entry, label)
end)

ns.Init.Register("Menu", function()
  for _, tag in ipairs(MenuEntry.TAGS) do Menu.ModifyMenu("MENU_UNIT_" .. tag, onMenu) end
end)
