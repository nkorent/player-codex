-- DR-003 / DR-004 on the compiled bytecode (every function, run or not): Names, Format,
-- Icons and Store read no global but Lua's own, Client is the one file that reads the
-- client's project constants and name APIs, Init reads only what it wires, ChatDecor
-- reads only ChatFrameUtil, Slash reads only SlashCmdList and print (no other file
-- prints), the Chattynator adapter reads only C_AddOns, C_Timer, Chattynator and
-- CreateFrame, Menu reads Menu and the unit APIs, Compat reads only C_AddOns, C_Timer and
-- CreateFrame, the ElvUI and Prat adapters read only their addon's global, and
-- SettingsPanel reads only CreateFrame, Settings, C_Timer, GameTooltip and IsShiftKeyDown, ListWindow only the frame,
-- ScrollBox, tooltip, timer and settings globals it builds and acts with, Import reads
-- only C_AddOns (TASK-040: the registry asks which addons are loaded) and the Character Notes
-- source only CharacterNotesDB, the Forever Group Finder menu only its hook targets, hooksecurefunc,
-- LFGBrowseFrame and GetAppropriateTopLevelParent, and the 10 translation files read no global at all.
-- TASK-041: the iWillRemember source reads only iWRDatabase, iWRRulesetStores and iWRSettings,
-- the Global Ignore List source only GlobalIgnoreDB.
-- TASK-038: Welcome reads only its frame globals, Tour its frame, timer, template, combat and anchor
-- globals; Slash and SettingsPanel read InCombatLockdown (the tour's refusal).
-- TASK-042: each importer reads only its addon's SavedVariables (BlacklistWardenDB,
-- PersonalPlayerNotesDB).
-- TASK-045: every importer reads another addon's SavedVariables only by rawget(_G, "<name>") (DR-017:
-- rawget and next only; no __index another addon put on _G runs), which rules.globalReads lists as such.
local addon = require("spec.helpers.addon")
local rules = require("spec.helpers.static_rules")
local shell = require("spec.helpers.shell")

-- Init's wiring: the frame, the class tables and date for Format, the SavedVariables
-- and the clock for Store (sorted by byte, as rules.globalReads sorts).
local INIT_GLOBALS = { "CreateFrame", "LOCALIZED_CLASS_NAMES_MALE", "PlayerCodexDB", "RAID_CLASS_COLORS", "date", "time" }

local CLIENT_GLOBALS = { "GetNormalizedRealmName", "RegionalUniqueNamesEnabled", "WOW_PROJECT_CAMELOT",
  "WOW_PROJECT_ID", "WOW_PROJECT_MAINLINE" }

-- The globals path reads that are not standard Lua, sorted.
local function clientReads(path)
  local out = {}
  for _, name in ipairs(rules.globalReads(path)) do
    if not addon.LUA_GLOBALS[name] then out[#out + 1] = name end
  end
  return out
end

describe("purity", function()
  it("Names reads no global but Lua's own", function()
    assert.same({}, clientReads("PlayerCodex/Core/Names.lua"))
  end)

  it("Format reads no global but Lua's own", function()
    assert.same({}, clientReads("PlayerCodex/Core/Format.lua"))
  end)

  it("Icons reads no global but Lua's own", function()
    assert.same({}, clientReads("PlayerCodex/Core/Icons.lua"))
  end)

  -- TASK-051: who gets a rate line is pure core; Group.lua reads the game for it.
  it("GroupWatch reads no global but Lua's own", function()
    assert.same({}, clientReads("PlayerCodex/Core/GroupWatch.lua"))
  end)

  -- TASK-051: the party, the kind of group and the kick's post-hook; the clock for GroupWatch.
  -- 1.5.2 (TASK-060): UNKNOWNOBJECT, the name of a unit not known yet.
  it("Group reads exactly its group, unit, frame, hook and clock globals, besides Lua's own", function()
    assert.same({ "C_PartyInfo", "CreateFrame", "GetGuildInfo", "IsInGroup", "IsInInstance", "IsInRaid", "UNKNOWNOBJECT",
      "UnitClass", "UnitIsPlayer", "UnitLevel", "UnitName", "UnitRace", "hooksecurefunc", "time" },
      clientReads("PlayerCodex/Integrations/Group.lua"))
  end)

  it("RateLine reads exactly the chat frame, its colours and EventRegistry, besides Lua's own", function()
    assert.same({ "ChatTypeInfo", "DEFAULT_CHAT_FRAME", "EventRegistry" }, clientReads("PlayerCodex/UI/RateLine.lua"))
  end)

  -- 1.5.0 (TASK-058): UIErrorsFrame says a party no longer kept can't be rated (the owner, 2026-12-28)
  it("RateCard reads exactly CreateFrame, GameTooltip, UIErrorsFrame and UIParent, besides Lua's own", function()
    assert.same({ "CreateFrame", "GameTooltip", "UIErrorsFrame", "UIParent" }, clientReads("PlayerCodex/UI/RateCard.lua"))
  end)

  -- TASK-053: the conflict pages build through Welcome (Welcome.Card, Text, Button).
  it("Conflicts reads exactly CreateFrame and UIParent, besides Lua's own", function()
    assert.same({ "CreateFrame", "UIParent" }, clientReads("PlayerCodex/UI/Conflicts.lua"))
  end)

  -- TASK-053: Share is the one file that sends (DR-018); it reads the chat, group, friend and guild
  -- APIs and nothing else.
  it("Share reads exactly its addon-message, group, friend and guild APIs", function()
    assert.same({ "C_ChatInfo", "C_FriendList", "C_GuildInfo", "C_Timer", "CreateFrame", "Enum", "GetTime",
      "InCombatLockdown", "IsInGroup", "IsInRaid", "LE_PARTY_CATEGORY_INSTANCE", "UnitName", "time" },
      clientReads("PlayerCodex/Integrations/Share.lua"))
  end)

  -- TASK-057: the /who check reads the who API, its timer and event frame, and Blizzard's two who lists.
  it("WhoCheck reads exactly the who API, a timer, a frame and the two who lists", function()
    assert.same({ "C_FriendList", "C_Timer", "CreateFrame", "Enum", "LFGWhoListFrame", "WhoFrame" },
      clientReads("PlayerCodex/Integrations/WhoCheck.lua"))
  end)

  -- TASK-053: the share's messages are pure core.
  it("ShareWire reads no global but Lua's own", function()
    assert.same({}, clientReads("PlayerCodex/Core/ShareWire.lua"))
  end)

  it("GuildBook reads no global but Lua's own (bit included: the client's copy)", function()
    assert.same({}, clientReads("PlayerCodex/Core/GuildBook.lua"))
  end)

  it("SyncWire reads no global but Lua's own: the codec comes in", function()
    assert.same({}, clientReads("PlayerCodex/Core/SyncWire.lua"))
  end)

  it("SyncEngine reads no global but Lua's own: the clock, timers, random source and sending come in", function()
    assert.same({}, clientReads("PlayerCodex/Core/SyncEngine.lua"))
  end)

  it("Rating reads no global but Lua's own", function()
    assert.same({}, clientReads("PlayerCodex/Core/Rating.lua"))
  end)

  it("Marker reads no global but Lua's own (MK-pure)", function()
    assert.same({}, clientReads("PlayerCodex/Core/Marker.lua"))
  end)

  it("MarkerSlot reads no global but Lua's own: only the regions it made on the parent it was handed", function()
    assert.same({}, clientReads("PlayerCodex/UI/MarkerSlot.lua"))
    assert.same({ "table" }, rules.globalReads("PlayerCodex/UI/MarkerSlot.lua"))
  end)

  it("Store reads no global but Lua's own", function()
    assert.same({}, clientReads("PlayerCodex/Core/Store.lua"))
  end)

  it("NoteTooltip reads no global but Lua's own", function()
    assert.same({}, clientReads("PlayerCodex/UI/NoteTooltip.lua"))
  end)

  it("the Chattynator adapter reads exactly C_AddOns, C_Timer, Chattynator and CreateFrame, besides Lua's own", function()
    assert.same({ "C_AddOns", "C_Timer", "Chattynator", "CreateFrame" },
      clientReads("PlayerCodex/Integrations/Compat/Chattynator.lua"))
  end)

  it("ChatHover reads exactly EventRegistry, GameTooltip and time, besides Lua's own", function()
    assert.same({ "EventRegistry", "GameTooltip", "time" }, clientReads("PlayerCodex/Integrations/ChatHover.lua"))
  end)

  it("Tooltip reads exactly the post-call API and the two unit APIs, besides Lua's own", function()
    assert.same({ "Enum", "TooltipDataProcessor", "UnitIsPlayer", "UnitName" },
      clientReads("PlayerCodex/Integrations/Tooltip.lua"))
  end)

  it("Menu reads exactly Menu and the unit APIs, besides Lua's own", function()
    assert.same({ "GetGuildInfo", "Menu", "UnitClass", "UnitIsPlayer", "UnitIsUnit", "UnitLevel", "UnitName", "UnitRace" },
      clientReads("PlayerCodex/Integrations/Menu.lua"))
  end)

  it("Init reads exactly its wiring's globals, besides Lua's own", function()
    assert.same(INIT_GLOBALS, clientReads("PlayerCodex/Core/Init.lua"))
  end)

  it("ChatDecor reads exactly ChatFrameUtil, besides Lua's own", function()
    assert.same({ "ChatFrameUtil" }, clientReads("PlayerCodex/Integrations/ChatDecor.lua"))
  end)

  it("Compat reads exactly C_AddOns, C_Timer and CreateFrame, besides Lua's own", function()
    assert.same({ "C_AddOns", "C_Timer", "CreateFrame" }, clientReads("PlayerCodex/Integrations/Compat/Compat.lua"))
  end)

  -- TASK-027: GroupFinder reads only C_LFGList (its helpers none); Forever its hook targets,
  -- hooksecurefunc, and what its tooltip and its placement need.
  it("GroupFinder reads exactly C_LFGList, besides Lua's own", function()
    assert.same({ "C_LFGList" }, clientReads("PlayerCodex/Integrations/GroupFinder/GroupFinder.lua"))
  end)

  it("the Forever Group Finder reads exactly its hook targets, hooksecurefunc and its tooltip's globals", function()
    assert.same({ "C_Timer", "CreateFrame", "LFGBrowseSearchEntryTooltip", "LFGBrowseSearchEntryTooltip_UpdateAndShow",
      "LFGBrowseSearchEntry_Update", "UIParent", "hooksecurefunc" }, clientReads("PlayerCodex/Integrations/GroupFinder/Forever.lua"))
  end)

  -- TASK-028: Retail its hook targets, hooksecurefunc, C_LFGList (the applicant's name), GameTooltip
  -- (the applicant's note block) and GetMouseFoci (an update under the cursor).
  it("the Retail Group Finder reads exactly its hook targets, hooksecurefunc, C_LFGList, GameTooltip and GetMouseFoci", function()
    assert.same({ "C_LFGList", "GameTooltip", "GetMouseFoci", "LFGListApplicationViewer_UpdateApplicantMember",
      "LFGListSearchEntry_Update", "LFGListUtil_SetSearchEntryTooltip", "hooksecurefunc" },
      clientReads("PlayerCodex/Integrations/GroupFinder/Retail.lua"))
  end)

  -- TASK-033: GroupMenu reads only C_LFGList (the result's names); RetailMenu Menu (its two tags)
  -- and C_LFGList (the applicant's name). Neither reads a frame, hook or timer global.
  it("GroupMenu reads exactly C_LFGList, besides Lua's own", function()
    assert.same({ "C_LFGList" }, clientReads("PlayerCodex/Integrations/GroupFinder/GroupMenu.lua"))
    assert.same({ "C_LFGList", "ipairs", "math", "type" }, rules.globalReads("PlayerCodex/Integrations/GroupFinder/GroupMenu.lua"))
  end)

  it("RetailMenu reads exactly Menu and C_LFGList, besides Lua's own", function()
    assert.same({ "C_LFGList", "Menu" }, clientReads("PlayerCodex/Integrations/GroupFinder/RetailMenu.lua"))
    assert.same({ "C_LFGList", "Menu", "type" }, rules.globalReads("PlayerCodex/Integrations/GroupFinder/RetailMenu.lua"))
  end)

  -- TASK-034: the Forever menu reads its hook targets, hooksecurefunc, LFGBrowseFrame (the row menu's
  -- drop-down) and GetAppropriateTopLevelParent (MenuUtil's owner when there is none); C_LFGList is GroupMenu's.
  it("the Forever menu reads exactly its hook targets, hooksecurefunc, LFGBrowseFrame and GetAppropriateTopLevelParent", function()
    local FILE = "PlayerCodex/Integrations/GroupFinder/ForeverMenu.lua"
    assert.same({ "GetAppropriateTopLevelParent", "LFGBrowseFrame", "LFGBrowseSearchEntry_Update", "Menu", "hooksecurefunc" },
      clientReads(FILE))
    assert.same({ "GetAppropriateTopLevelParent", "LFGBrowseFrame", "LFGBrowseSearchEntry_Update", "Menu", "hooksecurefunc",
      "rawequal", "setmetatable", "type" }, rules.globalReads(FILE))
  end)

  -- TASK-035: the list core reads ScrollUtil (its one frame callback) and GameTooltip (the hover
  -- note); the /who surface only its two clients' frames.
  it("the list core reads exactly GameTooltip and ScrollUtil, besides Lua's own", function()
    assert.same({ "GameTooltip", "ScrollUtil" }, clientReads("PlayerCodex/Integrations/Lists/Lists.lua"))
    assert.same({ "GameTooltip", "ScrollUtil", "pairs", "setmetatable", "type" },
      rules.globalReads("PlayerCodex/Integrations/Lists/Lists.lua"))
  end)

  it("the /who surface reads exactly LFGWhoListFrame and WhoFrame, besides Lua's own", function()
    assert.same({ "LFGWhoListFrame", "WhoFrame" }, clientReads("PlayerCodex/Integrations/Lists/Who.lua"))
    assert.same({ "LFGWhoListFrame", "WhoFrame", "math", "setmetatable", "type" },
      rules.globalReads("PlayerCodex/Integrations/Lists/Who.lua"))
  end)

  -- TASK-037: the guild member list surface reads its frame path and C_CreatureInfo (the class
  -- file for our tooltip's name colour, as Blizzard's row does).
  it("the guild surface reads exactly C_CreatureInfo and CommunitiesFrame, besides Lua's own", function()
    assert.same({ "C_CreatureInfo", "CommunitiesFrame" }, clientReads("PlayerCodex/Integrations/Lists/Guild.lua"))
    assert.same({ "C_CreatureInfo", "CommunitiesFrame", "math", "rawequal", "setmetatable", "type" },
      rules.globalReads("PlayerCodex/Integrations/Lists/Guild.lua"))
  end)

  -- TASK-036: the Recent Allies surfaces read their two frames and C_CreatureInfo (the class of our
  -- own tooltip's name).
  it("the Recent Allies surface reads exactly C_CreatureInfo, RecentAlliesFrame and SocialUIFrame, besides Lua's own", function()
    assert.same({ "C_CreatureInfo", "RecentAlliesFrame", "SocialUIFrame" },
      clientReads("PlayerCodex/Integrations/Lists/RecentAllies.lua"))
    assert.same({ "C_CreatureInfo", "RecentAlliesFrame", "SocialUIFrame", "math", "rawequal", "setmetatable", "type" },
      rules.globalReads("PlayerCodex/Integrations/Lists/RecentAllies.lua"))
  end)

  it("the ElvUI adapter reads exactly ElvUI, besides Lua's own", function()
    assert.same({ "ElvUI" }, clientReads("PlayerCodex/Integrations/Compat/ElvUI.lua"))
  end)

  it("the Prat adapter reads exactly Prat, besides Lua's own", function()
    assert.same({ "Prat" }, clientReads("PlayerCodex/Integrations/Compat/Prat.lua"))
  end)

  it("Client reads exactly the project constants and the name APIs, besides Lua's own", function()
    assert.same(CLIENT_GLOBALS, clientReads("PlayerCodex/Core/Client.lua"))
  end)

  -- 1.1.2 (TASK-050): C_Timer, for the window an Esc hid with unsaved changes, back on the next frame
  -- 1.5.0 (TASK-058): Blizzard's PanelTemplates for the My note / Guild notes tabs
  it("NoteWindow reads exactly the frame globals it builds with, besides Lua's own", function()
    assert.same({ "C_Timer", "CreateAnchor", "CreateFrame", "GameTooltip", "PanelTemplates_SetNumTabs", "PanelTemplates_SetTab",
      "PanelTemplates_TabResize", "ScrollUtil", "UIParent", "UISpecialFrames", "time" },
      clientReads("PlayerCodex/UI/NoteWindow.lua"))
  end)

  -- TASK-030: Hairline reads PixelUtil (one pixel's size) and CreateFrame (its event frame).
  it("Hairline reads exactly CreateFrame and PixelUtil, besides Lua's own", function()
    assert.same({ "CreateFrame", "PixelUtil" }, clientReads("PlayerCodex/UI/Hairline.lua"))
  end)

  it("Import reads exactly C_AddOns, besides Lua's own", function()
    assert.same({ "C_AddOns" }, clientReads("PlayerCodex/Core/Import.lua"))
  end)

  -- TASK-040: the first import source reads only its addon's SavedVariables.
  it("the Character Notes source reads exactly CharacterNotesDB, by rawget(_G, ...), besides Lua's own", function()
    assert.same({ 'rawget(_G, "CharacterNotesDB")' }, clientReads("PlayerCodex/Core/Importers/CharacterNotes.lua"))
  end)

  -- TASK-042: each source reads its addon's SavedVariables and nothing else of the client.
  it("the Blacklist Warden source reads exactly BlacklistWardenDB, by rawget(_G, ...), besides Lua's own", function()
    assert.same({ 'rawget(_G, "BlacklistWardenDB")' }, clientReads("PlayerCodex/Core/Importers/BlacklistWarden.lua"))
  end)

  it("the Personal Player Notes source reads exactly PersonalPlayerNotesDB, by rawget(_G, ...), besides Lua's own", function()
    assert.same({ 'rawget(_G, "PersonalPlayerNotesDB")' }, clientReads("PlayerCodex/Core/Importers/PersonalPlayerNotes.lua"))
  end)

  it("Dialogs reads exactly the StaticPopup globals, besides Lua's own", function()
    -- 1.3.0 (TASK-053): StaticPopup_Hide closes the receiving popup when the notes are in
    assert.same({ "StaticPopupDialogs", "StaticPopup_Hide", "StaticPopup_Show" }, clientReads("PlayerCodex/UI/Dialogs.lua"))
  end)

  it("Slash reads exactly InCombatLockdown, SlashCmdList and print, besides Lua's own", function()
    assert.same({ "InCombatLockdown", "SlashCmdList", "print" }, clientReads("PlayerCodex/Integrations/Slash.lua"))
  end)

  -- NFR-006: only the slash handler prints, so no other file reaches the chat frames.
  it("no addon file but Slash reads print or a chat frame", function()
    local code, out = shell.run("find PlayerCodex -name '*.lua' | sort")
    assert.equals(0, code)
    local OUTPUT = { print = true, DEFAULT_CHAT_FRAME = true, SELECTED_CHAT_FRAME = true, ChatFrame1 = true,
      UIErrorsFrame = true, RaidNotice_AddMessage = true, message = true }
    local seen = {}
    for path in out:gmatch("[^\n]+") do
      for _, name in ipairs(rules.globalReads(path)) do
        if OUTPUT[name] then seen[#seen + 1] = path .. " reads " .. name end
      end
    end
    -- TASK-038: the tour reads SELECTED_CHAT_FRAME for its position and size only (a callout's
    -- anchor, ONB-REQ-021); it never writes to it
    -- 1.1.0 (TASK-047): the example menu anchors itself above it the same way, reading only
    -- 1.2.0 (TASK-051, NFR-006 amended by the owner): the rate line prints to the default chat frame
    -- 1.5.0 (TASK-058, the owner, 2026-12-28): a click on an old party's [Rate] says so in UIErrorsFrame, not in chat
    assert.same({ "PlayerCodex/Integrations/Slash.lua reads print", "PlayerCodex/UI/ExampleMenu.lua reads SELECTED_CHAT_FRAME",
      "PlayerCodex/UI/RateCard.lua reads UIErrorsFrame",
      "PlayerCodex/UI/RateLine.lua reads DEFAULT_CHAT_FRAME", "PlayerCodex/UI/Tour.lua reads SELECTED_CHAT_FRAME" }, seen)
  end)

  it("SettingsPanel reads exactly CreateFrame, Settings, C_Timer, GameTooltip, InCombatLockdown and IsShiftKeyDown, besides Lua's own", function()
    assert.same({ "C_Timer", "CreateFrame", "GameTooltip", "InCombatLockdown", "IsShiftKeyDown", "Settings" },
      clientReads("PlayerCodex/UI/SettingsPanel.lua"))
  end)

  -- TASK-038: the welcome card and the tour.
  it("Welcome reads exactly CreateFrame, UIParent and UISpecialFrames, besides Lua's own", function()
    assert.same({ "CreateFrame", "UIParent", "UISpecialFrames" }, clientReads("PlayerCodex/UI/Welcome.lua"))
  end)

  -- TASK-044: the What's new card builds through Welcome (Welcome.Card) and News is pure core.
  it("WhatsNew reads no client global at all, besides Lua's own; News none either", function()
    assert.same({}, clientReads("PlayerCodex/UI/WhatsNew.lua"))
    assert.same({}, clientReads("PlayerCodex/Core/News.lua"))
  end)

  -- 1.1.0 (TASK-047): the settings step opens and closes Blizzard's settings panel (Settings,
  -- SettingsPanel, HideUIPanel); Escape ends the tour (UISpecialFrames); TargetFrame is no anchor any more
  it("Tour reads exactly its frame, timer, template, combat, instance, anchor and settings globals, besides Lua's own", function()
    assert.same({ "C_Timer", "C_XMLUtil", "CreateFrame", "HideUIPanel", "InCombatLockdown", "IsInInstance",
      "SELECTED_CHAT_FRAME", "SetClampedTextureRotation", "Settings", "SettingsPanel", "UIParent", "UISpecialFrames" },
      clientReads("PlayerCodex/UI/Tour.lua"))
  end)

  it("ExampleMenu reads exactly CreateFrame, SELECTED_CHAT_FRAME and UIParent; MinimapButton its button's globals", function()
    assert.same({ "CreateFrame", "SELECTED_CHAT_FRAME", "UIParent" }, clientReads("PlayerCodex/UI/ExampleMenu.lua"))
    -- 1.3.3 (TASK-056): MenuUtil for the right-click menu, C_Timer for the compartment's one frame later
    assert.same({ "AddonCompartmentFrame", "C_Timer", "CreateFrame", "GameTooltip", "GetCursorPosition", "MenuUtil",
      "Minimap", "Settings" }, clientReads("PlayerCodex/UI/MinimapButton.lua"))
  end)

  it("HistoryWindow reads exactly the frame globals it builds with, besides Lua's own (1.5.0, TASK-058)", function()
    assert.same({ "CreateFrame", "CreateIndexRangeDataProvider", "CreateScrollBoxListLinearView", "MenuUtil",
      "ScrollUtil", "UIParent", "UISpecialFrames", "date", "time" }, clientReads("PlayerCodex/UI/HistoryWindow.lua"))
  end)

  it("ListWindow reads exactly the frame globals it builds with, besides Lua's own", function()
    -- 1.3.0 (TASK-053): IsInGroup for the share menu's Party, MenuUtil for that menu; 1.5.0 (TASK-058): Blizzard's
    -- tab helpers for My notes, Guild notes and Received
    assert.same({ "C_Timer", "CreateFrame", "CreateIndexRangeDataProvider", "CreateScrollBoxListLinearView",
      "GameTooltip", "IsInGroup", "MenuUtil", "PanelTemplates_SetNumTabs", "PanelTemplates_SetTab", "ScrollUtil",
      "Settings", "UIParent", "UISpecialFrames", "time" },
      clientReads("PlayerCodex/UI/ListWindow.lua"))
  end)

  it("each translation file reads no global at all (only its ns argument)", function()
    local K = require("spec.helpers.locale_check").K
    local files = K.TRANSLATIONS(".")
    assert.equals(10, #files)
    for _, rel in ipairs(files) do assert.same({}, rules.globalReads("PlayerCodex/" .. rel), rel) end
  end)

  it("no other addon file reads them", function()
    local code, out = shell.run("find PlayerCodex -name '*.lua' | sort")
    assert.equals(0, code)
    local forbidden, files = {}, {}
    for _, name in ipairs(CLIENT_GLOBALS) do forbidden[name] = true end
    for path in out:gmatch("[^\n]+") do
      files[path] = true
      if path ~= "PlayerCodex/Core/Client.lua" then
        for _, name in ipairs(rules.globalReads(path)) do
          assert.is_nil(forbidden[name] and name, path .. " reads " .. name)
        end
      end
    end
    assert.is_true(files["PlayerCodex/Core/Names.lua"])
    assert.is_true(files["PlayerCodex/Core/Guard.lua"])
    assert.is_true(files["PlayerCodex/Core/Client.lua"])
    assert.is_true(files["PlayerCodex/Core/Store.lua"])
    assert.is_true(files["PlayerCodex/Core/Init.lua"])
  end)

  -- TASK-041: each source reads only its addon's SavedVariables.
  it("the iWillRemember source reads exactly iWRDatabase, iWRRulesetStores and iWRSettings, by rawget(_G, ...), besides Lua's own", function()
    assert.same({ 'rawget(_G, "iWRDatabase")', 'rawget(_G, "iWRRulesetStores")', 'rawget(_G, "iWRSettings")' },
      clientReads("PlayerCodex/Core/Importers/iWillRemember.lua"))
  end)

  it("the Global Ignore List source reads exactly GlobalIgnoreDB, by rawget(_G, ...), besides Lua's own", function()
    assert.same({ 'rawget(_G, "GlobalIgnoreDB")' }, clientReads("PlayerCodex/Core/Importers/GlobalIgnoreList.lua"))
  end)

  -- TASK-045: no importer, present or later, reads a global plainly but Lua's own.
  it("every file under Core/Importers reads only Lua's own globals and rawget(_G, \"<name>\")", function()
    local code, listing = shell.run("ls PlayerCodex/Core/Importers/*.lua")
    assert.equals(0, code)
    local n = 0
    for path in listing:gmatch("[^\n]+") do
      n = n + 1
      local reads = clientReads(path)
      assert.is_true(#reads > 0, path)
      for _, name in ipairs(reads) do
        assert.is_truthy(name:match('^rawget%(_G, "[%w_]+"%)$'), path .. ": " .. name)
      end
    end
    assert.equals(5, n)
  end)
end)
