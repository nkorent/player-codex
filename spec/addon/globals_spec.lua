-- Global hygiene at run time (NFR-003): the fake env logs every global write
-- (spec/helpers/addon.lua), so a leak inside a function that runs is seen too. The
-- static rule (spec/helpers/bcglobals.lua) covers the code that does not run here.
local addon = require("spec.helpers.addon")
local chat_addons = require("spec.helpers.chat_addons")
local classes = require("spec.helpers.classes")
local guard_ring = require("spec.helpers.guard_ring")
local shell = require("spec.helpers.shell")
local ui = require("spec.helpers.ui")
local previewHelper = require("spec.helpers.preview")

local CORE = ui.filesBefore("Core/Init.lua")
CORE[#CORE + 1] = "Core/Init.lua"
-- What the whole TOC writes by the end of the login: Store's SavedVariables at
-- ADDON_LOADED, Slash's command name and (1.1.1) the minimap button, named so that button
-- collectors take it, at PLAYER_LOGIN.
local LOGIN = { "PlayerCodexDB", "SLASH_PLAYERCODEX1", "SLASH_PLAYERCODEX2", "PlayerCodexMinimapButton" }

describe("global hygiene", function()
  it("creates no global but its own when every TOC file loads and the login events fire", function()
    local _, env = ui.load()
    assert.same({}, addon.leaks(env))
  end)

  it("writes no global but PlayerCodexDB while Init starts and Store saves, deletes and sets", function()
    -- stamped retail on Forever: the client-mismatch note is recorded too. The core only:
    -- Slash writes SLASH_PLAYERCODEX1 and, from 1.5.0, SLASH_PLAYERCODEX2 at login (its own case below).
    local ns, env = ui.load({ files = CORE, db = { version = 1, client = "retail", notes = {} } })
    local Store = ns.Store
    Store.OnChange(function() end)
    assert.is_true(Store.Save("thrall doomhammer", { status = "negative", comment = "x" }))
    assert.is_true(Store.SetSetting("chatIcons", false))
    assert.is_true(Store.Delete("thrall doomhammer"))
    assert.is_true(ns.Init.Register("Late", function() end))
    assert.is_table(ns.Guard.DebugReport())
    assert.same({ "PlayerCodexDB" }, addon.writes(env))
    assert.same({}, addon.leaks(env))
  end)

  it("creates none while ChatDecor decorates sender names and system lines", function()
    local ns, env = ui.load({ db = { version = 1, notes = { ["thrall doomhammer"] = { status = "positive" } } } })
    local icon = ns.Icons.ChatString("positive")
    assert.equals(icon .. "Thrall", env.ChatFrameUtil.ProcessSenderNameFilters("CHAT_MSG_SAY", "Thrall", "hi",
      "Thrall-Doomhammer"))
    local msg = "|Hplayer:Thrall-Doomhammer|h[Thrall]|h"
    assert.equals("|Hplayer:Thrall-Doomhammer|h[" .. icon .. "Thrall]|h",
      select(2, env.ChatFrameUtil.ProcessMessageEventFilters({}, "CHAT_MSG_SYSTEM", msg)))
    assert.is_true(ns.Store.SetSetting("chatIcons", false))
    assert.equals("Thrall", env.ChatFrameUtil.ProcessSenderNameFilters("CHAT_MSG_SAY", "Thrall", "hi",
      "Thrall-Doomhammer"))
    assert.same(LOGIN, addon.writes(env))
    assert.same({}, addon.leaks(env))
  end)

  it("creates none while the ElvUI and Prat adapters turn on and decorate", function()
    local ns, env, fake = ui.load({ login = false,
      db = { version = 1, notes = { ["thrall doomhammer"] = { status = "positive" } } } })
    local elv = chat_addons.elvui(env, fake)
    local prat = chat_addons.prat(env, fake)
    fake.fire("ADDON_LOADED", "PlayerCodex", false)
    fake.fire("PLAYER_LOGIN")
    assert.same({ "ElvUI", "Prat" }, ns.Compat.Active())
    local icon = ns.Icons.ChatString("positive")
    assert.equals(icon, elv.CH:GetPluginIcon("Player-1-00000001", "Thrall-Doomhammer"))
    assert.is_truthy(prat.line("CHAT_MSG_SAY", "hi", "Thrall-Doomhammer"):find(icon, 1, true))
    assert.same(LOGIN, addon.writes(env))
    assert.same({}, addon.leaks(env))
  end)

  it("creates only PlayerCodexGroupTooltip while the Group Finder hooks, draws rows and shows its tooltip", function()
    local lfg = require("spec.helpers.lfg_forever")
    local ns, env, fake = ui.load({ db = { version = 1, notes = { ["thrallica doomhammer"] = { status = "negative" } } } })
    local F = lfg.install(fake, env)
    F.load()
    fake.flush()
    F.results[1] = { leaderName = "Thrallica Doomhammer", numMembers = 2, members = {
      { name = "Thrallica Doomhammer", isLeader = true }, { name = "Trol Llolo", isLeader = false } } }
    local row = F.row(1)
    F.hover(row)
    fake.flush()
    F.leave()
    assert.is_true(ns.Store.SetSetting("lfgNotes", false))
    F.update(row)
    assert.same({ "PlayerCodexDB", "SLASH_PLAYERCODEX1", "SLASH_PLAYERCODEX2", "PlayerCodexMinimapButton", "PlayerCodexGroupTooltip" }, addon.writes(env))
    assert.same({}, addon.leaks(env))
  end)

  it("creates none while the Forever menu hooks rows, records a right-click and adds its entries", function()
    local lfg = require("spec.helpers.lfg_forever")
    local ns, env, fake = ui.load({ db = { version = 1, notes = { ["thrallica doomhammer"] = { status = "negative" } } } })
    local F = lfg.install(fake, env)
    F.load()
    fake.flush()
    F.results[1] = { leaderName = "Thrallica Doomhammer", numMembers = 2, members = {
      { name = "Thrallica Doomhammer", isLeader = true }, { name = "Trol Llolo", isLeader = false } } }
    local root = F.rightClick(F.row(1))
    assert.equals("Codex Note", root.elements[#root.elements].text)
    fake.clickMenu(root.elements[#root.elements].elements[1]) -- the note window: its own two names
    assert.same({}, ns.Guard.Errors())
    assert.same({ "PlayerCodexDB", "SLASH_PLAYERCODEX1", "SLASH_PLAYERCODEX2", "PlayerCodexMinimapButton", "PlayerCodexNoteWindow",
      "PlayerCodexNoteWindowCloseButton" },
      addon.writes(env))
    assert.same({}, addon.leaks(env))
  end)

  it("creates none while the Retail Group Finder hooks, draws rows and applicants and adds tooltip lines", function()
    local lfg = require("spec.helpers.lfg_retail")
    local ns, env, fake = ui.load({ client = "retail", db = { version = 1, client = "retail", notes = {
      ["thrallica-silvermoon"] = { status = "negative" }, ["jaina-silvermoon"] = { status = "neutral" } } } })
    local F = lfg.install(fake, env)
    F.load()
    fake.flush()
    F.results[1] = { name = "Chill keys", leaderName = "Thrallica-Silvermoon", numMembers = 1, members = {
      { name = "Thrallica-Silvermoon", isLeader = true } } }
    F.applicants[3] = { members = { { name = "Jaina-Silvermoon" } } }
    local row = F.row(1)
    fake.hover(row)
    local button = F.applicant(3)
    fake.hover(button.Members[1])
    F.updateApplicant(button)
    fake.hover(nil)
    assert.is_true(ns.Store.SetSetting("lfgNotes", false))
    F.update(row)
    assert.same(LOGIN, addon.writes(env))
    assert.same({}, addon.leaks(env))
  end)

  it("creates none while Guard runs a restriction cycle, fails once and builds its report", function()
    local ns, env, fake = ui.load()
    local T = env.Enum.AddOnRestrictionType
    ns.Guard.Start()
    ns.Guard.OnChange(function() end)
    fake.changeRestriction(T.Chat, true)
    fake.flush()
    fake.changeRestriction(T.Chat, false)
    fake.flush()
    fake.fire("PLAYER_ENTERING_WORLD")
    ns.Guard.Safe(function() error("boom", 0) end)()
    guard_ring.acknowledge(ns.Guard.Errors()[1])
    ns.Guard.Record("a note")
    ns.Guard.DebugReport()
    assert.same({}, addon.leaks(env))
  end)

  for _, client in ipairs({ "forever", "retail" }) do
    it("creates none while Client and Names resolve names on " .. client, function()
      local ns, env = ui.load({ client = client })
      local Names = ns.Names
      assert.is_true(Names.Init({ surnames = ns.Client.UsesSurnames(), playerRealm = ns.Client.PlayerRealm,
        canRead = ns.Guard.CanRead }))
      assert.is_string(Names.Key("Thrall"))
      Names.FromParts("Thrall", "Doomhammer")
      Names.FromLink("player:Thrall-Kazzak:1")
      Names.FromChatSender("Thrall")
      assert.is_string(Names.Display("Thrall"))
      -- three inputs memoised above, so N510 crosses the 512 cap and clears the memo
      for i = 1, 513 do Names.Key("N" .. i) end
      assert.equals(4, Names.MemoCount())
      assert.same({}, addon.leaks(env))
    end)
  end

  it("creates none while Format and Icons run", function()
    local ns, env = ui.load()
    local Format, Icons = ns.Format, ns.Icons
    assert.is_true(Format.Init({ canRead = ns.Guard.CanRead, classColors = classes.raidClassColors(),
      classNames = classes.localizedNames(), date = env.date }))
    local now = 1795953600
    assert.equals("2 days ago", Format.RelativeDate(now - 2 * 86400, now))
    assert.equals("1w ago", Format.CompactAge(now - 7 * 86400, now))
    assert.equals("21 Nov", Format.Date(1795262400, now))
    assert.equals("Level 60 Orc Warrior", Format.Details({ level = 60, race = "Orc", class = "WARRIOR" }))
    assert.equals(1, (Format.ClassColor("ROGUE")))
    assert.is_true(select(2, Format.Truncate("abcdef", 1, 3)))
    for _, s in ipairs(Icons.STATUSES) do
      assert.is_string(Icons.Texture(s, Icons.SIZES.row))
      assert.is_string(Icons.ChatString(s))
      assert.is_number(Icons.TextColor(s))
      assert.is_number(Icons.FillColor(s))
      assert.is_string(Icons.Path(s))
    end
    assert.same({}, addon.leaks(env))
  end)

  -- Every file before Init: Init's frame is the one frame that registers at load, by
  -- design (spec/addon/init_spec.lua).
  it("registers no event and starts no timer while the addon loads (Format and Icons add none)", function()
    local ns, _, fake = ui.load({ files = ui.filesBefore("Core/Init.lua") })
    assert.is_table(ns.Format)
    assert.is_table(ns.Icons)
    assert.is_nil(fake.find(function(w) return w.events and next(w.events) ~= nil end))
    assert.same({}, fake.timerDelays)
  end)

  -- TASK-011: the chat hover, through the client's own dispatch (unnamed frames: a named
  -- fake frame is a global write).
  it("creates none while ChatHover shows and hides a note and a source registers", function()
    local ns, env, fake = ui.load({ db = { version = 1, client = "forever", notes = {
      ["thrall doomhammer"] = { name = "Thrall Doomhammer", status = "positive", comment = "ok" } } } })
    local chat = fake.newFrame("Frame", nil, env.UIParent)
    fake.hyperlinkEnter(chat, "player:Thrall-Doomhammer:1:SAY", "|Hx|h[x]|h")
    assert.is_true(fake.tooltip.shown)
    fake.hyperlinkLeave(chat)
    assert.is_false(fake.tooltip.shown)
    assert.is_true(ns.ChatHover.RegisterSource(function() end))
    assert.same(LOGIN, addon.writes(env))
    assert.same({}, addon.leaks(env))
  end)

  it("creates only the note window's names while it builds, saves, deletes, moves and asks", function()
    local ns, env, fake = ui.load()
    local W = ns.NoteWindow
    W.Open("thrall doomhammer", { name = "Thrall Doomhammer", class = "WARRIOR" })
    local f = env.PlayerCodexNoteWindow
    fake.type(f.Field:GetEditBox(), "x")
    fake.click(f.Statuses[1])
    fake.enter(f.Statuses[3])
    fake.leave(f.Statuses[3])
    fake.drag(f, 4, 4)
    W.Open("jaina proudmoore", {})
    fake.clickPopup(fake.shownPopups()[1], 1)
    fake.type(f.Field:GetEditBox(), "y")
    fake.click(f.SaveButton)
    W.Open("jaina proudmoore", {})
    fake.click(f.DeleteButton)
    fake.clickPopup(fake.shownPopups()[1], 1)
    W.Open("jaina proudmoore", {})
    fake.escape()
    assert.same({}, addon.leaks(env))
    local written = {}
    for _, name in ipairs(addon.writes(env)) do written[name] = true end
    assert.same({ PlayerCodexDB = true, SLASH_PLAYERCODEX1 = true, SLASH_PLAYERCODEX2 = true, PlayerCodexMinimapButton = true, PlayerCodexNoteWindow = true,
      PlayerCodexNoteWindowCloseButton = true }, written)
  end)

  -- TASK-030: Hairline's event frame is unnamed; the scale and display events re-size the edges.
  it("creates none while the hairlines size, re-size on a scale or display change and on show", function()
    local ns, env, fake = ui.load()
    local before = addon.writes(env)
    local w = env.CreateFrame("Frame", nil, env.UIParent)
    w:SetSize(100, 50)
    w:SetPoint("CENTER")
    ns.Hairline.Outline(w, w, 1, 1, 1, 1)
    fake.setUIScale(0.71)
    fake.setDisplay(1920, 1080)
    w:Hide()
    w:Show()
    assert.same(before, addon.writes(env))
    assert.same({}, addon.leaks(env))
  end)

  it("writes SLASH_PLAYERCODEX1, SLASH_PLAYERCODEX2 and nothing else while /playercodex registers and runs", function()
    local ns, env, fake = ui.load({ db = { version = 1, notes = {} } })
    ns.Slash.SetListOpener(function() end)
    for _, text in ipairs({ "/playercodex", "/playercodex debug", "/playercodex Thrall",
      "/playercodex Thrall Doomhammer", "/playercodex -" }) do
      assert.is_true(fake.slashCommand(text))
    end
    local writes = {}
    for _, name in ipairs(addon.writes(env)) do
      if not name:match("^PlayerCodex") then writes[#writes + 1] = name end
    end
    assert.same({ "SLASH_PLAYERCODEX1", "SLASH_PLAYERCODEX2" }, writes)
    assert.same({}, addon.leaks(env))
  end)

  -- TASK-035: the /who list attaches, draws, scrolls, hovers and pauses (the who fakes' globals are
  -- the client's, assigned as the client does: LFGWhoListFrame, WhoFrame).
  for _, client in ipairs({ "forever", "retail" }) do
    it("creates none while the /who list attaches, draws, scrolls, hovers and pauses on " .. client, function()
      local lfg = require("spec.helpers.lfg_forever")
      local who = require("spec.helpers.who")
      local key = client == "forever" and "thrall doomhammer" or "thrall-argentdawn"
      local name = client == "forever" and "Thrall Doomhammer" or "Thrall"
      local ns, env, fake = ui.load({ client = client, db = { version = 1, client = client, notes = {
        [key] = { name = name, status = "negative", comment = "ok" } } } })
      local W
      if client == "forever" then
        local F = lfg.install(fake, env)
        F.load()
        W = F.who
      else
        W = who.install(fake, env)
        W.load()
      end
      fake.flush()
      for i = 1, 20 do W.results[i] = { fullName = i % 2 == 0 and name or ("Player" .. i), level = 60, filename = "MAGE" } end
      W.update()
      W.scroll(1)
      W.scroll(0)
      fake.hover(W.rows()[2])
      fake.leave(W.rows()[2])
      ns.Store.SetSetting("listMarkers", false)
      ns.Store.SetSetting("listMarkers", true)
      W.update()
      assert.is_true(#W.callbacks() == 1)
      assert.same(LOGIN, addon.writes(env))
      assert.same({}, addon.leaks(env))
    end)
  end

  -- TASK-037: the guild member list attaches, draws in both views, scrolls, hovers and pauses (the
  -- communities fake's globals, CommunitiesFrame and C_CreatureInfo, are the client's).
  for _, client in ipairs({ "forever", "retail" }) do
    it("creates none while the guild list attaches, draws in both views, scrolls, hovers and pauses on " .. client, function()
      local communities = require("spec.helpers.communities")
      local key = client == "forever" and "thrall doomhammer" or "thrall-argentdawn"
      local name = client == "forever" and "Thrall Doomhammer" or "Thrall"
      local ns, env, fake = ui.load({ client = client, db = { version = 1, client = client, notes = {
        [key] = { name = name, status = "negative", comment = "ok" } } } })
      local C = communities.install(fake, env)
      C.load()
      fake.flush()
      for i = 1, 30 do C.members[i] = { name = i % 2 == 0 and name or ("Player" .. i), classID = 8, presence = 1 } end
      C.open("roster")
      C.scroll(1)
      C.scroll(0)
      fake.hover(C.rows()[2])
      fake.leave(C.rows()[2])
      C.mode("chat")
      fake.hover(C.rows()[2])
      fake.leave(C.rows()[2])
      ns.Store.SetSetting("listMarkers", false)
      ns.Store.SetSetting("listMarkers", true)
      C.update()
      assert.is_true(#C.callbacks() == 1)
      assert.same(LOGIN, addon.writes(env))
      assert.same({}, addon.leaks(env))
    end)
  end

  -- TASK-036: Recent Allies (and Retail's card view) attach, draw, scroll, hover and pause (the
  -- fakes' globals are the client's, assigned as the client does: RecentAlliesFrame, SocialUIFrame).
  for _, client in ipairs({ "forever", "retail" }) do
    it("creates none while Recent Allies and the card view attach, draw, scroll, hover and pause on " .. client, function()
      local allies = require("spec.helpers.recent_allies")
      local key = client == "forever" and "thrall doomhammer" or "thrall-argentdawn"
      local ns, env, fake = ui.load({ client = client, db = { version = 1, client = client, notes = {
        [key] = { name = "Thrall", status = "negative", comment = "ok" } } } })
      local R = allies.install(fake, env)
      R.load()
      fake.flush()
      for i = 1, 20 do
        R.allies[i] = R.ally(i % 2 == 0 and { name = "Thrall", fullName = "Thrall Doomhammer", realm = "Argent Dawn" }
          or { name = "Player" .. i, fullName = "Player" .. i .. " Nobody", realm = "Doomhammer" })
      end
      R.dividerAt = 4
      R.update()
      R.box:SetScrollPercentage(1)
      R.box:SetScrollPercentage(0)
      fake.hover(R.rows()[2])
      fake.leave(R.rows()[2])
      if client == "retail" then
        R.updateCards({ headers = true })
        fake.hover(R.cards()[2])
      end
      ns.Store.SetSetting("listMarkers", false)
      ns.Store.SetSetting("listMarkers", true)
      R.update()
      assert.equals(1, #R.callbacks())
      assert.same(LOGIN, addon.writes(env))
      assert.same({}, addon.leaks(env))
    end)
  end

  -- TASK-017: the Chattynator adapter waits for Chattynator, hooks it, shows and hides a
  -- note through it (the fake's global is Chattynator's, assigned as the client does).
  it("creates none while the Chattynator adapter waits, hooks and hovers", function()
    local chattynator = require("spec.helpers.chattynator")
    local ns, env, fake = ui.load({ db = { version = 1, client = "forever", notes = {
      ["thrall doomhammer"] = { name = "Thrall Doomhammer", status = "positive", comment = "ok" } } } })
    local c = chattynator.install(fake, env)
    c.load()
    fake.flush()
    assert.is_true(ns.CompatChattynator.Active())
    c.hover("player:Thrall-Doomhammer:1:SAY")
    assert.is_true(fake.tooltip.shown)
    c.leave()
    assert.same(LOGIN, addon.writes(env))
    assert.same({}, addon.leaks(env))
  end)

  it("creates none while the menu entry is added, drawn, hovered and clicked (only the window's names)", function()
    local _, env, fake = ui.load({ db = { version = 1, client = "forever",
      notes = { ["thrall doomhammer"] = { name = "Thrall Doomhammer", status = "positive" } } } })
    fake.units.target = { guid = "Player-1-00000001", name = "Thrall", second = "Doomhammer", player = true,
      class = { "Shaman", "SHAMAN", 7 }, race = { "Orc", "Orc", 2 }, level = 60, guild = { "Horde Elite", "Officer", 1 } }
    local root = fake.openUnitPopup("TARGET", { unit = "target" })
    local e = root.elements[#root.elements]
    assert.equals("Edit Codex Note", e.text)
    fake.renderMenu(e)
    local hidden = fake.openMenu("MENU_UNIT_FRIEND", nil, { name = "Thrall" })
    fake.hoverMenu(hidden.elements[#hidden.elements])
    assert.is_true(fake.clickMenu(e))
    assert.same({}, addon.leaks(env))
    local written = {}
    for _, name in ipairs(addon.writes(env)) do written[name] = true end
    assert.same({ PlayerCodexDB = true, SLASH_PLAYERCODEX1 = true, SLASH_PLAYERCODEX2 = true, PlayerCodexMinimapButton = true, PlayerCodexNoteWindow = true,
      PlayerCodexNoteWindowCloseButton = true }, written)
  end)

  it("creates none while the Group Finder menus add, draw, hover and click their entries (only the window's names)", function()
    local lfg = require("spec.helpers.lfg_retail")
    local _, env, fake = ui.load({ client = "retail", db = { version = 1, client = "retail", notes = {
      ["thrallica-silvermoon"] = { name = "Thrallica-Silvermoon", status = "negative" } } } })
    local F = lfg.install(fake, env)
    F.load()
    fake.flush()
    F.results[1] = { name = "Chill keys", leaderName = "Thrallica-Silvermoon", numMembers = 2, members = {
      { name = "Thrallica-Silvermoon", isLeader = true }, { name = "Garrosh" } } }
    F.applicants[3] = { members = { { name = "Jaina-Silvermoon" } } }
    local root = F.searchMenu(F.row(1))
    local kids = root.elements[#root.elements].elements
    fake.renderMenu(kids[1])
    fake.hoverMenu(kids[1])
    local applicant = F.applicantMenu(F.applicant(3).Members[1])
    assert.is_true(fake.clickMenu(applicant.elements[#applicant.elements]))
    assert.same({}, addon.leaks(env))
    local written = {}
    for _, name in ipairs(addon.writes(env)) do written[name] = true end
    assert.same({ PlayerCodexDB = true, SLASH_PLAYERCODEX1 = true, SLASH_PLAYERCODEX2 = true, PlayerCodexMinimapButton = true, PlayerCodexNoteWindow = true,
      PlayerCodexNoteWindowCloseButton = true }, written)
  end)

  -- TASK-013: the list window through /playercodex, every control and a PvP match.
  it("creates only the list window's names while it builds, filters, deletes and moves", function()
    local ns, env, fake = ui.load({ db = { version = 1, client = "forever", notes = {
      ["thrall doomhammer"] = { name = "Thrall Doomhammer", status = "positive", comment = "Rend" },
      ["jaina proudmoore"] = { name = "Jaina Proudmoore", status = "negative", comment = "x" } } } })
    assert.is_true(fake.slashCommand("/playercodex"))
    local f = env.PlayerCodexListWindow
    fake.type(f.Search, "rend")
    fake.flush()
    fake.click(f.Toggles[3])
    fake.hover(f.Toggles[3])
    fake.flush()
    local row = f.ScrollBox:GetFrames()[1]
    fake.hover(row)
    fake.hover(row.Delete)
    fake.click(row.Delete)
    fake.clickPopup(fake.shownPopups()[1], 1)
    fake.flush()
    fake.drag(f, 4, 4)
    ns.ListWindow.SetImportSource({ List = function() return {} end, State = function() return true, "x" end, Start = function() end })
    fake.changeRestriction(env.Enum.AddOnRestrictionType.PvPMatch, true)
    fake.flush()
    fake.hover(f.Options)
    fake.click(f.Options)
    fake.escape()
    assert.same({}, addon.leaks(env))
    local written = {}
    for _, name in ipairs(addon.writes(env)) do written[name] = true end
    assert.same({ PlayerCodexDB = true, SLASH_PLAYERCODEX1 = true, SLASH_PLAYERCODEX2 = true, PlayerCodexMinimapButton = true, PlayerCodexListWindow = true,
      PlayerCodexListWindowCloseButton = true, PlayerCodexListWindowInset = true, PlayerCodexListWindowSearch = true,
      PlayerCodexListWindowSearchSearchIcon = true, PlayerCodexListWindowSearchClearButton = true }, written)
  end)

  -- 1.3.1 (TASK-054): the import preview is a window with its own names (ButtonFrameTemplate's).
  local PREVIEW_WRITES = { "PlayerCodexDB", "PlayerCodexImportPreview", "PlayerCodexImportPreviewCloseButton",
    "PlayerCodexImportPreviewInset" }
  local function sorted(t) table.sort(t) return t end

  -- TASK-015: the core, Import and Dialogs (Slash's login write is its own case); TASK-040: the
  -- Character Notes source and a source registered later, listed, counted and imported.
  it("creates none while Import counts, previews, imports and reports", function()
    local files = {}
    for i, f in ipairs(CORE) do files[i] = f end
    files[#files + 1] = "Core/Import.lua"
    files[#files + 1] = "Core/Importers/CharacterNotes.lua"
    files[#files + 1] = "UI/Dialogs.lua"
    for _, f in ipairs(previewHelper.FILES) do files[#files + 1] = f end
    local cn = { realm = { Kazzak = { notes = { Thrall = "x", Jaina = "y" }, ratings = { Thrall = 1 } } } }
    local ns, env, fake = ui.load({ client = "retail", files = files, db = { version = 1, client = "retail", notes = {} },
      globals = { CharacterNotesDB = cn } })
    fake.addons.CharacterNotes = true
    assert.is_true(ns.Import.Register({ id = "x", folder = "X", label = "X", clients = { retail = true },
      Read = function() return { { name = "Anduin", second = "Kazzak", status = "neutral" } }, {} end }))
    fake.addons.X = true
    assert.equals(2, #ns.Import.Source.List())
    assert.is_true((ns.Import.Source.State("characternotes")))
    ns.Import.Source.Start("characternotes")
    previewHelper.click(fake, previewHelper.last(env, fake), 1)
    ns.Import.Source.Start("characternotes")
    ns.Import.Source.Start("x")
    previewHelper.click(fake, previewHelper.last(env, fake), 1)
    assert.equals(3, ns.Store.Count())
    ns.Store.Delete("anduin-kazzak")
    assert.equals(2, ns.Store.Count())
    assert.same(sorted(PREVIEW_WRITES), sorted(addon.writes(env)))
    assert.same({}, addon.leaks(env))
    local popups = {}
    for which in pairs(fake.popupDialogs) do
      if which:find("IMPORT") then popups[#popups + 1] = which end
    end
    table.sort(popups)
    assert.same({ "PLAYERCODEX_IMPORT_RESULT" }, popups)
  end)

  -- TASK-014: the settings panel through the Settings fake (Blizzard_SettingsPanel.lua).
  it("creates only its named widgets while the settings panel registers, shows, toggles and refreshes", function()
    local ns, env, fake = ui.load({ db = { version = 1, client = "forever", notes = {} } })
    fake.settings.open()
    fake.settings.select(fake.settings.added[1])
    fake.click(env.PlayerCodexSettingsChatIcons)
    fake.click(env.PlayerCodexSettingsTooltipNotes)
    fake.click(env.PlayerCodexSettingsGroupFinder)
    fake.click(env.PlayerCodexSettingsLists)
    fake.click(env.PlayerCodexSettingsShowWord)
    fake.click(env.PlayerCodexSettingsWordsCustom)
    fake.click(env.PlayerCodexSettingsWordNeutral)
    fake.type(env.PlayerCodexSettingsWordNeutral, "Meh")
    fake.pressEnter(env.PlayerCodexSettingsWordNeutral)
    ns.SettingsPanel.SetImportSource({ List = function() return {} end, State = function() return true, "x", "positive" end,
      Start = function() end })
    fake.addons.CharacterNotes = true
    fake.openDropdown(env.PlayerCodexSettingsImportSource)
    fake.hover(env.PlayerCodexSettingsImportHelp)
    ns.Store.Save("thrall doomhammer", {})
    fake.changeRestriction(env.Enum.AddOnRestrictionType.PvPMatch, true)
    fake.flush()
    fake.settings.close()
    local written = {}
    for _, name in ipairs(addon.writes(env)) do written[name] = true end
    assert.same({ PlayerCodexDB = true, SLASH_PLAYERCODEX1 = true, SLASH_PLAYERCODEX2 = true, PlayerCodexMinimapButton = true, PlayerCodexSettingsChatIcons = true, PlayerCodexSettingsChatIconsText = true,
      PlayerCodexSettingsTooltipNotes = true, PlayerCodexSettingsTooltipNotesText = true,
      PlayerCodexSettingsGroupFinder = true, PlayerCodexSettingsGroupFinderText = true,
      PlayerCodexSettingsLists = true, PlayerCodexSettingsListsText = true,
      PlayerCodexSettingsMinimap = true, PlayerCodexSettingsMinimapText = true, -- 1.1.0 (TASK-047)
      PlayerCodexSettingsAskAfterGroup = true, PlayerCodexSettingsAskAfterGroupText = true, -- 1.2.0 (TASK-051)
      PlayerCodexSettingsAcceptShared = true, PlayerCodexSettingsAcceptSharedText = true, PlayerCodexSettingsGuildSync = true, PlayerCodexSettingsGuildSyncText = true,
      PlayerCodexSettingsIgnoredMembers = true, PlayerCodexSettingsStopIgnoring = true, PlayerCodexSettingsIgnoredChanges = true,
      PlayerCodexSettingsUndoIgnore = true, -- 1.3.0 (TASK-053)
      PlayerCodexSettingsShowIcon = true, PlayerCodexSettingsShowIconText = true,
      PlayerCodexSettingsShowWord = true, PlayerCodexSettingsShowWordText = true,
      PlayerCodexSettingsWordsDefault = true, PlayerCodexSettingsWordsDefaultText = true,
      PlayerCodexSettingsWordsCustom = true, PlayerCodexSettingsWordsCustomText = true,
      PlayerCodexSettingsWordPositive = true, PlayerCodexSettingsWordNeutral = true,
      PlayerCodexSettingsWordNegative = true, PlayerCodexSettingsScroll = true,
      PlayerCodexSettingsImport = true, PlayerCodexSettingsTour = true, PlayerCodexSettingsReport = true, -- 1.5.0: Report a bug…
      PlayerCodexSettingsImportSource = true, PlayerCodexSettingsImportHelp = true }, written)
    assert.same({}, addon.leaks(env))
  end)

  -- TASK-038: the welcome card and the tour name only their own two frames.
  it("creates only the card and the callout while the welcome card and the tour run", function()
    local ns, env, fake = ui.load({ db = { version = 2, client = "forever", notes = {} } })
    fake.fire("PLAYER_ENTERING_WORLD")
    fake.flush()
    fake.click(env.PlayerCodexWelcome.StartButton)
    -- 1.1.0 (TASK-047): the example menu and the ring are unnamed; steps 1 to 5, then the close button
    fake.click(ns.ExampleMenu.CodexEntry())
    local note = env.PlayerCodexNoteWindow
    fake.click(note.Statuses[1])
    fake.type(note.Field:GetEditBox(), "x")
    fake.click(env.PlayerCodexCallout.NextButton)
    fake.click(note.SaveButton)
    assert.equals(5, ns.Tour.Step())
    fake.click(env.PlayerCodexCallout.CloseButton)
    assert.is_true(ns.Store.Setting("introSeen"))
    assert.equals(0, ns.Store.Count())
    local written = {}
    for _, name in ipairs(addon.writes(env)) do written[name] = true end
    assert.same({ PlayerCodexDB = true, SLASH_PLAYERCODEX1 = true, SLASH_PLAYERCODEX2 = true, PlayerCodexMinimapButton = true, PlayerCodexWelcome = true,
      PlayerCodexWelcomeCloseButton = true, PlayerCodexCallout = true, PlayerCodexNoteWindow = true,
      PlayerCodexNoteWindowCloseButton = true }, written)
    assert.same({}, addon.leaks(env))
  end)

  -- TASK-041: the iWillRemember and Global Ignore List sources, listed, counted, previewed
  -- and imported; their SavedVariables are read, never written.
  it("creates none while iWillRemember and Global Ignore List import, and leaves their data as they were", function()
    local iwr = require("spec.helpers.importers.iwillremember")
    local gil = require("spec.helpers.importers.globalignorelist")
    local files = {}
    for i, f in ipairs(CORE) do files[i] = f end
    for _, f in ipairs({ "Core/Import.lua", "Core/Importers/CharacterNotes.lua", "Core/Importers/iWillRemember.lua",
      "Core/Importers/GlobalIgnoreList.lua", "UI/Dialogs.lua" }) do files[#files + 1] = f end
    for _, f in ipairs(previewHelper.FILES) do files[#files + 1] = f end
    local db = iwr.note(iwr.note({}, "Garrosh Hellscream", { rating = -6, note = "x" }), "Jaina Proudmoore",
      { rating = 3, author = iwr.author("Someone Else") })
    local settings = { MyCharacters = { [iwr.ME] = true } }
    local gdb = gil.note(gil.ignore(gil.db(), "Spam Bot-Forever(US)", "Gold"), "Baine Bloodhoof-Forever(US)", "Tank", true)
    local function copy(v)
      if type(v) ~= "table" then return v end
      local out = {}
      for k, x in next, v do out[k] = copy(x) end
      return out
    end
    local before = copy({ db, settings, gdb })
    local ns, env, fake = ui.load({ client = "forever", files = files, db = { version = 1, client = "forever", notes = {} },
      globals = { iWRDatabase = db, iWRSettings = settings, GlobalIgnoreDB = gdb } })
    fake.addons.iWillRemember, fake.addons.GlobalIgnoreList = true, true
    for _, id in ipairs({ "iwillremember", "globalignorelist" }) do
      assert.is_true(ns.Import.Source.List()[id == "iwillremember" and 2 or 3].enabled)
      assert.is_true((ns.Import.Source.State(id)))
      ns.Import.Source.Start(id)
      previewHelper.click(fake, previewHelper.last(env, fake), 1)
    end
    assert.equals(3, ns.Store.Count())
    assert.same(sorted(PREVIEW_WRITES), sorted(addon.writes(env)))
    assert.same({}, addon.leaks(env))
    assert.same(before, copy({ db, settings, gdb }))
  end)

  -- TASK-044: the What's new card names only its own frame.
  it("creates only the What's new card while it shows and closes", function()
    local ns, env, fake = ui.load({ db = { version = 2, client = "forever", notes = {}, settings = { introSeen = true } } })
    fake.fire("PLAYER_ENTERING_WORLD")
    fake.flush()
    fake.click(env.PlayerCodexWhatsNew.OkayButton)
    env.SlashCmdList.PLAYERCODEX("news")
    fake.escape()
    assert.equals("1.5.1", ns.Store.Setting("newsSeen"))
    local written = {}
    for _, name in ipairs(addon.writes(env)) do written[name] = true end
    assert.same({ PlayerCodexDB = true, SLASH_PLAYERCODEX1 = true, SLASH_PLAYERCODEX2 = true, PlayerCodexMinimapButton = true, PlayerCodexWhatsNew = true,
      PlayerCodexWhatsNewCloseButton = true }, written)
    assert.same({}, addon.leaks(env))
  end)

  describe("the leak check", function()
    local root
    before_each(function() root = shell.tmpdir() end)
    after_each(function() shell.rm(root) end)

    it("names a global set in an event handler, a rawset one and a named frame", function()
      shell.write(root .. "/PlayerCodex/Core/A.lua", [[
        PlayerCodexDB = PlayerCodexDB or {}
        CreateFrame("Frame", "PlayerCodexOwnFrame")
        local f = CreateFrame("Frame", "LeakyFrame")
        f:RegisterEvent("PLAYER_LOGIN")
        f:SetScript("OnEvent", function()
          leaked = 1
          rawset(_G, "Hidden", 2)
        end)
      ]])
      local _, env = ui.load({ dir = root .. "/PlayerCodex", files = { "Core/A.lua" }, strict_safe = false })
      assert.same({ "Hidden (rawset)", "LeakyFrame", "leaked" }, addon.leaks(env))
    end)
  end)

  -- TASK-045: the Blacklist Warden and Personal Player Notes sources (TASK-042), as TASK-041's
  -- case above: listed, counted, previewed and imported on each client; their SavedVariables
  -- read, never written, and no global created.
  for _, case in ipairs({ { "blacklistwarden", "BlacklistWarden", "BlacklistWardenDB", "blacklistwarden" },
    { "personalplayernotes", "PersonalPlayerNotes", "PersonalPlayerNotesDB", "personalplayernotes" } }) do
    local id, folder, global, helper = case[1], case[2], case[3], case[4]
    for _, c in ipairs({ "forever", "retail" }) do
      it("creates none while " .. folder .. " imports on " .. c .. ", and leaves its data as it was", function()
        local files = {}
        for i, f in ipairs(CORE) do files[i] = f end
        for _, f in ipairs({ "Core/Import.lua", "Core/Importers/CharacterNotes.lua", "Core/Importers/iWillRemember.lua",
          "Core/Importers/GlobalIgnoreList.lua", "Core/Importers/BlacklistWarden.lua",
          "Core/Importers/PersonalPlayerNotes.lua", "UI/Dialogs.lua" }) do files[#files + 1] = f end
        for _, f in ipairs(previewHelper.FILES) do files[#files + 1] = f end
        local data = require("spec.helpers.importers." .. helper)[c]()
        local function copy(v)
          if type(v) ~= "table" then return v end
          local out = {}
          for k, x in next, v do out[k] = copy(x) end
          return out
        end
        local before = copy(data)
        local ns, env, fake = ui.load({ client = c, files = files, db = { version = 1, client = c, notes = {} },
          globals = { [global] = data } })
        fake.addons[folder] = true
        assert.is_true((ns.Import.Source.State(id)))
        ns.Import.Source.Start(id)
        previewHelper.click(fake, previewHelper.last(env, fake), 1)
        assert.is_true(ns.Store.Count() > 0)
        assert.same(sorted(PREVIEW_WRITES), sorted(addon.writes(env)))
        assert.same({}, addon.leaks(env))
        assert.same(before, copy(data))
      end)
    end
  end
end)
