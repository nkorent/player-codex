-- Slash (CMD-001..004, NFR-006, SAFE-009): /playercodex through the client's own
-- dispatch (fake.slashCommand: ChatFrameEditBox.lua:218-293, the lists imported as
-- ChatFrameUtil.lua:809-834 does), the note window spied through its real Open, the
-- debug report built by the real Guard. A secret msg cannot come through the dispatch
-- (the edit box text is a string), so those cases call the registered handler directly.
-- Loads the core, Slash and TASK-007's UI files: no other integration registers anything.
local contained = require("spec.helpers.contained")
local guard_ring = require("spec.helpers.guard_ring")
local secret = require("spec.helpers.secret")
local ui = require("spec.helpers.ui")

local FILES = ui.filesBefore("Core/Init.lua")
for _, f in ipairs({ "Core/Init.lua", "Integrations/Slash.lua", "Integrations/WhoCheck.lua", "UI/Dialogs.lua", "UI/WindowPosition.lua", "UI/Hairline.lua",
  "UI/NoteWindow.lua" }) do
  FILES[#FILES + 1] = f
end

local CMD = "/playercodex"
local PREFIX = "|cffffd100Player Codex:|r "
local FULL_NAME = PREFIX .. "Use the full name, for example /playercodex Thrall Doomhammer."
local HELP = {
  PREFIX .. "Commands:",
  "  /playercodex <name>: open your note on that character",
  "  /playercodex debug: open a bug report to copy",
  "  /playercodex news: show what's new", -- TASK-044
  "  /playercodex tour: show the tour again", -- TASK-038
}
local LIST_LINE = "  /playercodex: open your codex"
local LOCALES = { "enUS", "enGB", "deDE", "frFR", "esES", "esMX", "ptBR", "itIT", "ruRU", "koKR", "zhCN", "zhTW" }
-- The debug report's title each translation file registers, read from the file (not
-- through L), so a client that falls back to English fails RG3.
local DEBUG_TITLE = {}
do
  local LC = require("spec.helpers.locale_check")
  for _, code in ipairs(LC.CODES) do DEBUG_TITLE[code] = LC.load(".", code)["Player Codex debug"] end
end
local WINDOW = "PlayerCodexNoteWindow"

local function note(name)
  return { name = name, status = "positive", comment = "", created = 1, updated = 1, source = "codex" }
end
local function escaped(s) return (s:gsub("%p", "%%%0")) end
local function repeated(list, n)
  local t = {}
  for _ = 1, n do
    for _, v in ipairs(list) do t[#t + 1] = v end
  end
  return t
end

describe("Slash", function()
  local ns, env, fake, out, open

  -- The core, Slash and the note window on client (default forever), logged in unless
  -- opts.login = false; opts.notes are the saved notes.
  local function load(client, opts)
    opts = opts or {}
    client = client or "forever"
    ns, env, fake, out = ui.load({ client = client, files = FILES, login = opts.login, globals = opts.globals,
      db = opts.db or { version = 1, client = client, notes = opts.notes or {} } })
    if ns.NoteWindow then open = ui.spy(ns.NoteWindow, "Open") end -- calls through: the real window opens
    return ns, env, fake
  end
  local function loginNow()
    fake.fire("ADDON_LOADED", "PlayerCodex", false)
    fake.fire("PLAYER_LOGIN")
  end
  local function run(text) return fake.slashCommand(text) end
  local function handler() return env.SlashCmdList.PLAYERCODEX end
  local function T() return env.Enum.AddOnRestrictionType end
  local function lock()
    fake.changeRestriction(T().PvPMatch, true)
    fake.flush()
    assert.is_true(ns.Guard.IsChatLocked())
  end
  local function opened(i) return open.calls[i or 1][1] end
  local function clear()
    for i = #out, 1, -1 do out[i] = nil end
  end
  local function opts() return { ns = ns, env = env } end
  local function failing(...)
    local o = opts()
    o.fail = { ... }
    return o
  end

  describe("registration", function()
    it("registers at PLAYER_LOGIN through Init, not at file load (RG1)", function()
      load("forever", { login = false })
      assert.is_nil(fake.slashCmds.PLAYERCODEX)
      assert.is_nil(env.SLASH_PLAYERCODEX1)
      assert.is_false(run(CMD .. " debug"))
      assert.equals(1, fake.slashHelp)
      loginNow()
      assert.equals(CMD, env.SLASH_PLAYERCODEX1)
      assert.is_true(run(CMD .. " debug"))
      assert.equals("Player Codex debug", out[1])
      assert.same({}, env.errors)
    end)

    it("registers one Guard.Safe handler under /playercodex and, from 1.5.0, /charactercodex too (RG2)", function()
      load()
      assert.is_true(ns.Guard.IsWrapped(fake.slashCmds.PLAYERCODEX))
      assert.equals("/charactercodex", env.SLASH_PLAYERCODEX2)
      assert.equals("/charactercodex", ns.Slash.ALIAS)
      assert.is_nil(env.SLASH_PLAYERCODEX3)
      assert.is_true(run(CMD .. " debug"))
      assert.is_true(rawequal(fake.slashImported.PLAYERCODEX, env.hash_SlashCmdList["/PLAYERCODEX"]))
      assert.is_true(rawequal(fake.slashImported.PLAYERCODEX, env.hash_SlashCmdList["/CHARACTERCODEX"]))
      local n = 0
      for _ in pairs(env.hash_SlashCmdList) do n = n + 1 end
      assert.equals(2, n)
      assert.same({}, fake.senderNameFilters)
      assert.same({}, fake.messageEventFilters)
      assert.same({}, fake.menuCallbacks)
      assert.same({}, fake.tooltipPostCalls)
      assert.same({}, fake.callbacks)
      assert.same({}, fake.settings.added)
    end)

    for _, code in ipairs(LOCALES) do
      it("is /playercodex in " .. code .. " (RG3)", function()
        load("forever", { globals = { GetLocale = function() return code end } })
        assert.equals(CMD, env.SLASH_PLAYERCODEX1)
        assert.is_true(run("/PlayerCodex debug"))
        assert.equals(DEBUG_TITLE[code] or "Player Codex debug", out[1])
        assert.is_true(run("/CharacterCodex debug"))
      end)
    end

    it("registers during a PvP match and opens a note there (RG4)", function()
      load("forever", { login = false })
      fake.restrictions[T().PvPMatch] = true
      loginNow()
      assert.is_true(ns.Guard.IsChatLocked())
      assert.is_true(run(CMD .. " Thrall Doomhammer"))
      assert.equals(1, open.n)
      assert.equals("thrall doomhammer", opened())
    end)

    it("registers nothing on an unsupported client (RG5)", function()
      load("classic")
      assert.is_nil(fake.slashCmds.PLAYERCODEX)
      assert.is_nil(env.SLASH_PLAYERCODEX1)
      assert.is_false(run(CMD))
    end)
  end)

  describe("Forever names", function()
    it("opens one note for every spelling of the full name (NV1)", function()
      load()
      for _, typed in ipairs({ "thrall-doomhammer", "Thrall Doomhammer", "Thrall-Doomhammer", "THRALL  DOOMHAMMER",
        "  Thrall   Doomhammer  " }) do
        assert.is_true(run(CMD .. " " .. typed))
      end
      assert.equals(5, open.n)
      for i = 1, 5 do assert.equals("thrall doomhammer", opened(i)) end
    end)

    it("heads a new note with the typed name (NV2)", function()
      load()
      run(CMD .. " Thrall Doomhammer")
      assert.same({ name = "Thrall Doomhammer" }, open.calls[1][2])
      assert.equals(2, open.calls[1].n)
    end)

    it("keeps an existing note's stored name: no context (NV3)", function()
      load("forever", { notes = { ["thrall doomhammer"] = note("Thrall Doomhammer") } })
      run(CMD .. " thrall-doomhammer")
      assert.equals("thrall doomhammer", opened())
      assert.is_nil(open.calls[1][2])
    end)

    it("prints nothing when it opens a note (NV4)", function()
      load()
      run(CMD .. " Thrall Doomhammer")
      assert.equals(1, open.n)
      assert.same({}, out)
    end)

    it("trims a direct caller's text (NV5)", function()
      load()
      handler()("  Thrall Doomhammer \t")
      assert.equals("thrall doomhammer", opened())
      assert.same({ name = "Thrall Doomhammer" }, open.calls[1][2])
      handler()(" debug  ")
      assert.equals("Player Codex debug", out[1])
      assert.equals(1, open.n)
    end)
  end)

  describe("Forever, no surname", function()
    for _, typed in ipairs({ "Thrall", "thrall", "Thrall-", "  Thrall  " }) do
      it("explains the full name and opens nothing for '" .. typed .. "' (SU1)", function()
        load()
        local count = ns.Store.Count()
        assert.is_true(run(CMD .. " " .. typed))
        assert.same({ FULL_NAME }, out)
        assert.equals(0, open.n)
        assert.equals(count, ns.Store.Count())
        assert.is_nil(fake.named(WINDOW))
      end)
    end

    it("opens the realm form when regional names are off: the refusal follows Names' form (SU2)", function()
      load("forever", { login = false })
      fake.regionalNames = false
      loginNow()
      run(CMD .. " Thrall")
      assert.equals("thrall-argentdawn", opened())
      assert.same({}, out)
    end)
  end)

  describe("Retail", function()
    it("opens one note for the bare name and the name with the player's realm (RT1)", function()
      load("retail")
      for _, typed in ipairs({ "Thrall", "Thrall-ArgentDawn", "thrall-argent dawn", "Thrall-Argent Dawn" }) do
        run(CMD .. " " .. typed)
      end
      assert.equals(4, open.n)
      for i = 1, 4 do assert.equals("thrall-argentdawn", opened(i)) end
      assert.same({ name = "Thrall-ArgentDawn" }, open.calls[1][2])
      assert.same({}, out)
    end)

    it("opens another realm's character under its own key (RT2)", function()
      load("retail")
      run(CMD .. " Thrall-Stormrage")
      assert.equals("thrall-stormrage", opened())
    end)

    it("prints the help for a name with a space (RT3)", function()
      load("retail")
      run(CMD .. " Thrall Doomhammer")
      assert.same(HELP, out)
      assert.equals(0, open.n)
    end)
  end)

  describe("the debug word", function()
    for _, client in ipairs({ "forever", "retail" }) do
      it("wins over a name in any case on " .. client .. " (SP1)", function()
        load(client)
        local report = ns.Guard.DebugReport()
        for _, typed in ipairs({ "debug", "DEBUG", "Debug", "  debug  " }) do run(CMD .. " " .. typed) end
        assert.equals(0, open.n)
        assert.equals(4 * #report, #out)
        assert.equals("Player Codex debug", out[#report + 1])
      end)
    end

    it("is only the exact word: Debug-Realm, debugger and Debug Surname are names (SP2)", function()
      load("retail")
      run(CMD .. " Debug-ArgentDawn")
      run(CMD .. " debugger")
      assert.equals("debug-argentdawn", opened(1))
      assert.equals("debugger-argentdawn", opened(2))
      load("forever")
      run(CMD .. " Debug Doomhammer")
      assert.equals("debug doomhammer", opened(1))
      assert.same({}, out)
    end)

    it("is only the exact word: a name that ENDS in it is a name, retail Antidebug and forever Thrall Debug (SP3)", function()
      load("retail")
      run(CMD .. " Antidebug")
      assert.equals(1, open.n)
      assert.equals("antidebug-argentdawn", opened(1))
      assert.same({}, out)
      load("forever")
      run(CMD .. " Thrall Debug")
      assert.equals(1, open.n)
      assert.equals("thrall debug", opened(1))
      assert.same({}, out)
    end)
  end)

  -- 1.5.0 (TASK-058; the owner, 2026-12-28): with the Report a bug window loaded (as in the game), the word opens
  -- it, with the report selected to copy, and prints nothing: chat can't be copied. The tests below load no window,
  -- so the word prints the report instead (it does so whenever the window can't open).
  describe("the Report a bug window", function()
    local function loadWithWindow(client)
      local files = {}
      for _, f in ipairs(FILES) do files[#files + 1] = f end
      files[#files + 1] = "UI/ReportWindow.lua"
      ns, env, fake, out = ui.load({ client = client or "forever", files = files,
        db = { version = 1, client = client or "forever", notes = {} } })
    end

    for _, client in ipairs({ "forever", "retail" }) do
      it("opens it on " .. client .. " and prints nothing (DBW1)", function()
        loadWithWindow(client)
        for _, typed in ipairs({ "debug", "DEBUG", "  Debug  " }) do
          assert.is_true(run(CMD .. " " .. typed))
          assert.is_true(env.PlayerCodexReportWindow:IsShown())
          env.PlayerCodexReportWindow:Hide()
        end
        assert.same({}, out)
        assert.equals(table.concat(ns.Guard.DebugReport(), "\n"), ns.ReportWindow.Text())
      end)
    end

    it("prints the report when the window can't open (DBW2)", function()
      loadWithWindow()
      ns.ReportWindow.Open = function() return false end
      run(CMD .. " debug")
      assert.same(ns.Guard.DebugReport(), out)
    end)

    it("prints the report when opening it fails (DBW3)", function()
      loadWithWindow()
      contained.assert_contained(function() run(CMD .. " debug") end, failing({ ns.ReportWindow, "Open" }))
      assert.equals("Player Codex debug", out[1])
    end)
  end)

  -- 1.5.0 (TASK-058): line 2 names the addon's version, so each line after it is one further down.
  describe("the debug report", function()
    it("prints exactly Guard.DebugReport(), one line each (DB1)", function()
      load()
      run(CMD .. " debug")
      assert.same(ns.Guard.DebugReport(), out)
      assert.equals("Version: " .. ns.News.Current(), out[2])
    end)

    it("lists the PvPMatch state and the cached lock (DB2)", function()
      load()
      fake.changeRestriction(T().PvPMatch, true)
      run(CMD .. " debug")
      assert.matches("PvPMatch=on", out[5], 1, true)
      assert.equals("Chat locked (cached): yes", out[6])
      fake.flush()
      fake.changeRestriction(T().PvPMatch, false)
      fake.flush()
      clear()
      run(CMD .. " debug")
      assert.equals("Restrictions: Combat=off, Encounter=off, ChallengeMode=off, PvPMatch=off, Map=off, Chat=off", out[5])
      assert.equals("Chat locked (cached): no", out[6])
    end)

    it("lists the last recorded error (DB3)", function()
      load()
      contained.assert_contained(function() run(CMD .. " Thrall Doomhammer") end, failing({ ns.Names, "Key" }))
      run(CMD .. " debug")
      assert.equals("Recent errors: 1", out[#out - 2])
      assert.matches("^  %[%d%d%d%d%-%d%d%-%d%d %d%d:%d%d:%d%d, " .. escaped(ns.News.Current()) .. "%] .*"
        .. escaped(contained.MARKER) .. "$", out[#out - 1])
    end)

    -- 1.5.0 (the owner, 2026-12-28): the errors are kept in the SavedVariables.
    it("EL-relog: lists an error caught before a login, from the saved log", function()
      load()
      contained.assert_contained(function() run(CMD .. " Thrall Doomhammer") end, failing({ ns.Names, "Key" }))
      assert.equals(1, #env.PlayerCodexDB.log)
      load("forever", { db = env.PlayerCodexDB }) -- the same SavedVariables at the next login
      local ring = ns.Guard.Errors()
      assert.equals(1, #ring)
      guard_ring.acknowledge(ring[1])
      run(CMD .. " debug")
      assert.equals("Recent errors: 1", out[#out - 2])
      assert.matches(escaped(contained.MARKER) .. "$", out[#out - 1])
    end)

    it("shows the HasSecretRestrictions flag (DB4)", function()
      load()
      fake.secretRestrictions = true
      run(CMD .. " debug")
      assert.equals("Secret restrictions: yes", out[4])
      fake.secretRestrictions = false
      clear()
      run(CMD .. " debug")
      assert.equals("Secret restrictions: no", out[4])
    end)

    it("shows Guard.Record's notes (DB5)", function()
      load()
      ns.Guard.Record("ElvUI adapter disabled: spec")
      run(CMD .. " debug")
      assert.equals("Notes:", out[8])
      assert.equals("  - ElvUI adapter disabled: spec", out[9])
    end)

    it("prints no secret and raises nothing when every input is secret (DB6)", function()
      load()
      env.GetBuildInfo = function()
        return secret.new("string"), secret.new("string"), secret.new("string"), secret.new("number")
      end
      for _, v in pairs(T()) do fake.restrictions[v] = function() return secret.new("boolean") end end
      fake.secretRestrictions = secret.new("boolean")
      ns.Guard.Record(secret.new("string"))
      ns.Guard.SetAdapterSource(function() return { secret.new("string") } end)
      ns.Guard.Safe(function() error(secret.new("string")) end)()
      guard_ring.acknowledge(ns.Guard.Errors()[1])
      run(CMD .. " debug")
      assert.same({}, env.errors)
      assert.equals(1, #ns.Guard.Errors())
      assert.equals("Client: unknown (build unknown, interface unknown)", out[3])
      assert.equals("Secret restrictions: unknown", out[4])
      assert.equals("  - (unreadable)", out[9])
      assert.matches("%] %(unreadable%)$", out[#out - 1])
    end)

    it("prints its title and the recorded errors when building it fails (DB7)", function()
      load()
      contained.assert_contained(function() run(CMD .. " debug") end, failing({ ns.Guard, "DebugReport" }))
      assert.equals(2, #out)
      assert.equals("Player Codex debug", out[1])
      assert.equals("  ", out[2]:sub(1, 2))
      assert.matches(contained.MARKER, out[2], 1, true)
    end)

    it("prints every recorded error, oldest first, when building it fails (DB8)", function()
      load()
      ns.Guard.Safe(function() error("earlier failure", 0) end)()
      guard_ring.acknowledge(ns.Guard.Errors()[1])
      contained.assert_contained(function() run(CMD .. " debug") end, failing({ ns.Guard, "DebugReport" }))
      assert.equals(3, #out)
      assert.equals("Player Codex debug", out[1])
      assert.equals("  earlier failure", out[2])
      assert.matches(contained.MARKER, out[3], 1, true)
    end)
  end)

  describe("the list hook", function()
    it("prints the help for no argument while no list opener is set (LH1)", function()
      load()
      run(CMD)
      run(CMD .. "    ")
      assert.same(repeated(HELP, 2), out)
      assert.equals(0, open.n)
    end)

    it("calls the opener with no argument, and the help lists the list line (LH2)", function()
      load()
      local calls = {}
      assert.is_true(ns.Slash.SetListOpener(function(...) calls[#calls + 1] = select("#", ...) end))
      run(CMD)
      assert.same({ 0 }, calls)
      assert.same({}, out)
      load("retail")
      ns.Slash.SetListOpener(function() end)
      run(CMD .. " Thrall Doomhammer")
      assert.same({ HELP[1], LIST_LINE, HELP[2], HELP[3], HELP[4], HELP[5] }, out)
    end)

    it("refuses an opener that is not a function and keeps the earlier one (LH3)", function()
      load()
      local runs = 0
      assert.is_true(ns.Slash.SetListOpener(function() runs = runs + 1 end))
      for _, v in ipairs({ "open", 42, {}, true }) do assert.is_false(ns.Slash.SetListOpener(v)) end
      assert.is_false(ns.Slash.SetListOpener(nil))
      run(CMD)
      assert.equals(1, runs)
    end)

    it("runs the opener while restricted, contained (LH4)", function()
      load()
      local list = { open = function() end }
      ns.Slash.SetListOpener(function() list.open() end)
      lock()
      contained.assert_contained(function() run(CMD) end, failing({ list, "open" }))
      assert.same({}, out)
    end)
  end)

  describe("restricted states", function()
    it("opens, refuses and reports during a PvP match (RS1)", function()
      load()
      lock()
      run(CMD .. " Thrall Doomhammer")
      assert.equals("thrall doomhammer", opened())
      run(CMD .. " Thrall")
      assert.same({ FULL_NAME }, out)
      run(CMD .. " debug")
      assert.equals("Player Codex debug", out[2])
    end)

    it("still opens a note when every restriction query throws (RS2)", function()
      load()
      for _, v in pairs(T()) do fake.restrictions[v] = function() error("boom") end end
      fake.fire("PLAYER_ENTERING_WORLD")
      assert.is_true(ns.Guard.IsChatLocked())
      run(CMD .. " Thrall Doomhammer")
      assert.equals("thrall doomhammer", opened())
      assert.same({}, env.errors)
    end)
  end)

  describe("unreadable input", function()
    for _, kind in ipairs({ "string", "number", "boolean" }) do
      it("vets a secret " .. kind .. " msg first and prints the help (SC1)", function()
        load()
        local key = ui.spy(ns.Names, "Key")
        local s = secret.new(kind)
        handler()(s, fake.chatEditBox)
        assert.is_true(fake.secretCalls.vetted(s))
        assert.same(HELP, out)
        assert.equals(0, key.n)
        assert.equals(0, open.n)
        assert.same({}, env.errors)
      end)
    end

    it("prints the help for a msg that is not text (SC2)", function()
      load()
      handler()(nil)
      handler()(42)
      handler()({})
      assert.same(repeated(HELP, 3), out)
      assert.equals(0, open.n)
    end)
  end)

  describe("containment", function()
    for _, dep in ipairs({ { "Names", "Key" }, { "Store", "Get" }, { "NoteWindow", "Open" }, { "Names", "Display" } }) do
      it("contains a failing " .. dep[1] .. "." .. dep[2] .. " (CT1)", function()
        load()
        contained.assert_contained(function() assert.is_true(run(CMD .. " Thrall Doomhammer")) end,
          failing({ ns[dep[1]], dep[2] }))
        assert.same({}, out)
      end)
    end

    it("contains a failing Locale.format on the help path (CT2)", function()
      load()
      contained.assert_contained(function() run(CMD) end, failing({ ns.Locale, "format" }))
    end)

    it("contains a failing print (CT3)", function()
      load()
      contained.assert_contained(function() run(CMD .. " Thrall") end, failing({ env, "print" }))
    end)
  end)

  describe("printing", function()
    it("prints nothing but in reply to a command (PR1)", function()
      load()
      fake.changeRestriction(T().Chat, true)
      fake.flush()
      fake.changeRestriction(T().Chat, false)
      fake.flush()
      fake.fire("PLAYER_ENTERING_WORLD")
      assert.is_true(ns.Store.Save("jaina proudmoore", { status = "negative" }))
      run(CMD .. " Thrall Doomhammer")
      assert.same({}, out)
      run(CMD)
      assert.equals(#HELP, #out)
    end)

    it("starts no timer: every reply is immediate (PR2)", function()
      load()
      local before = #fake.timerDelays
      run(CMD)
      run(CMD .. " debug")
      run(CMD .. " Thrall")
      assert.equals(before, #fake.timerDelays)
    end)

    it("prints its replies through L and Locale.format (PR3)", function()
      load()
      ns.Locale._use("deDE")
      ns.Locale.register("deDE", {
        ["Use the full name, for example /playercodex Thrall Doomhammer."] = "Vollen Namen nutzen",
        ["Commands:"] = "Befehle:",
        ["%s <name>: open your note on that character"] = "%s <Name>: Notiz",
        ["Player Codex debug"] = "Player Codex Fehlerbericht",
        ["%s:@@a slash reply's prefix: the addon name, then a colon"] = "%s -",
      })
      run(CMD .. " Thrall")
      run(CMD)
      run(CMD .. " debug")
      -- the prefix too is translated when the reply is printed, not at file load
      assert.equals("|cffffd100Player Codex -|r Vollen Namen nutzen", out[1])
      assert.equals("|cffffd100Player Codex -|r Befehle:", out[2])
      assert.equals("  /playercodex <Name>: Notiz", out[3])
      assert.equals("  /playercodex news: show what's new", out[5]) -- TASK-044; no German key here
      assert.equals("  /playercodex tour: show the tour again", out[6]) -- TASK-038; no German key here
      assert.equals("Player Codex Fehlerbericht", out[7])
    end)
  end)

  -- TASK-007's real window: the slash command reaches the same note, keeps what is typed
  -- and stores the typed name on a new note only.
  describe("through the note window", function()
    local function window() return fake.named(WINDOW) end
    local function box() return window().Field:GetEditBox() end

    it("opens one note for both Forever forms and keeps what is typed (NW1)", function()
      load()
      run(CMD .. " Thrall Doomhammer")
      assert.is_true(fake.visible(window()))
      fake.type(box(), "remember")
      run(CMD .. " thrall-doomhammer")
      assert.same({}, fake.popups)
      assert.equals("remember", box():GetText())
      run(CMD .. " Jaina Proudmoore")
      assert.equals(1, #fake.popups)
      assert.equals("PLAYERCODEX_DISCARD_CHANGES", fake.popups[1].which)
    end)

    it("saves the typed name on a new note and keeps a stored one (NW2)", function()
      load()
      run(CMD .. " Thrall-Doomhammer")
      fake.click(window().SaveButton)
      assert.equals("Thrall Doomhammer", ns.Store.Get("thrall doomhammer").name)
      load("forever", { notes = { ["thrall doomhammer"] = note("Thrall Doomhammer") } })
      run(CMD .. " thrall-doomhammer")
      fake.click(window().SaveButton)
      assert.equals("Thrall Doomhammer", ns.Store.Get("thrall doomhammer").name)
    end)

    it("opens the window during a PvP match (NW3)", function()
      load()
      lock()
      run(CMD .. " Thrall Doomhammer")
      assert.is_true(fake.visible(window()))
      assert.same({}, ns.Guard.Errors())
      assert.same({}, env.errors)
    end)
  end)
end)

-- OB-restart (TASK-038; CMD-005, ONB-REQ-025): the word tour, with the onboarding's files loaded so
-- the command reaches the real Tour.Start.
describe("Slash tour (OB-restart)", function()
  local TOUR_FILES = {}
  for _, f in ipairs(FILES) do TOUR_FILES[#TOUR_FILES + 1] = f end
  for _, f in ipairs({ "UI/MarkerSlot.lua", "UI/Welcome.lua", "UI/WhatsNew.lua", "UI/ExampleMenu.lua", "UI/Tour.lua" }) do
    TOUR_FILES[#TOUR_FILES + 1] = f
  end
  local PAUSED = PREFIX .. "Paused while Blizzard restricts addons. Back when it ends."
  local COMBAT = PREFIX .. "Paused during combat. Back when it ends."
  local ns, env, fake, out, open
  local function load(client, globals)
    ns, env, fake, out = ui.load({ client = client or "forever", files = TOUR_FILES, globals = globals,
      db = { version = 1, client = client or "forever", notes = {} } })
    open = ui.spy(ns.NoteWindow, "Open")
  end
  local function run(text) return fake.slashCommand(text) end

  for _, client in ipairs({ "forever", "retail" }) do
    it("OB-restart tour in any case starts the tour at step 1 and prints nothing on " .. client, function()
      for _, typed in ipairs({ "tour", "TOUR", "Tour", "  tOuR  " }) do
        load(client)
        run(CMD .. " " .. typed)
        assert.equals(1, ns.Tour.Step(), typed)
        assert.same({}, out)
        assert.equals(0, open.n)
      end
    end)
  end

  it("OB-restart on Retail Tour-ArgentDawn opens that character's note and starts no tour; Forever Tour Doomhammer too", function()
    load("retail")
    run(CMD .. " Tour-ArgentDawn")
    assert.equals("tour-argentdawn", open.calls[1][1])
    assert.is_nil(ns.Tour.Step())
    run(CMD .. " Tourist")
    assert.equals("tourist-argentdawn", open.calls[2][1])
    load("forever")
    run(CMD .. " Tour Doomhammer")
    assert.equals("tour doomhammer", open.calls[1][1])
    assert.is_nil(ns.Tour.Step())
  end)

  it("OB-restart while locked: prints the restriction reason and starts nothing", function()
    load()
    fake.changeRestriction(env.Enum.AddOnRestrictionType.PvPMatch, true)
    fake.flush()
    run(CMD .. " tour")
    assert.same({ PAUSED }, out)
    assert.is_nil(ns.Tour.Step())
  end)

  it("OB-restart in combat: prints the combat reason and starts nothing; an unreadable InCombatLockdown counts as combat", function()
    load()
    fake.combat(true)
    run(CMD .. " tour")
    assert.same({ COMBAT }, out)
    assert.is_nil(ns.Tour.Step())
    load("forever", { InCombatLockdown = function() return secret.new("boolean") end })
    run(CMD .. " tour")
    assert.same({ COMBAT }, out)
    assert.is_nil(ns.Tour.Step())
  end)

  it("OB-restart locked and in combat: the restriction reason", function()
    load()
    fake.combat(true)
    fake.changeRestriction(env.Enum.AddOnRestrictionType.PvPMatch, true)
    fake.flush()
    run(CMD .. " tour")
    assert.same({ PAUSED }, out)
  end)

  it("OB-restart the help lists the tour line last", function()
    load()
    env.SlashCmdList.PLAYERCODEX(42) -- not text: the help
    assert.equals("  /playercodex tour: show the tour again", out[#out])
  end)
end)

-- WN-slash (TASK-044; CMD-006, ONB-REQ-035): the word news shows the What's new card with the
-- current version's news, with the onboarding's files loaded so the command reaches the real card.
describe("Slash news (WN-slash)", function()
  local NEWS_FILES = {}
  for _, f in ipairs(FILES) do NEWS_FILES[#NEWS_FILES + 1] = f end
  for _, f in ipairs({ "UI/MarkerSlot.lua", "UI/Welcome.lua", "UI/WhatsNew.lua", "UI/ExampleMenu.lua", "UI/Tour.lua" }) do
    NEWS_FILES[#NEWS_FILES + 1] = f
  end
  local PAUSED = PREFIX .. "Paused while Blizzard restricts addons. Back when it ends."
  local COMBAT = PREFIX .. "Paused during combat. Back when it ends."
  local ns, env, fake, out, open
  local function load(client, globals, settings)
    ns, env, fake, out = ui.load({ client = client or "forever", files = NEWS_FILES, globals = globals,
      db = { version = 1, client = client or "forever", notes = {}, settings = settings } })
    open = ui.spy(ns.NoteWindow, "Open")
  end
  local function run(text) return fake.slashCommand(text) end
  local function card() return env.PlayerCodexWhatsNew end
  local function titles()
    local t = {}
    for _, item in ipairs(card().Items) do
      if item.Title:IsShown() then t[#t + 1] = item.Title:GetText() end
    end
    return t
  end

  for _, client in ipairs({ "forever", "retail" }) do
    it("WN-slash news in any case shows the card with the current version's news and prints nothing on " .. client, function()
      for _, typed in ipairs({ "news", "NEWS", "News", "  nEwS  " }) do
        load(client, nil, { introSeen = true, newsSeen = "1.0.0" })
        run(CMD .. " " .. typed)
        assert.is_true(card():IsShown(), typed)
        -- 1.5.0's news (TASK-058): the release before it, 1.4.0, is the floor
        assert.same({ "Share notes with your guild automatically", "Guild notes, their history, and Ignore",
          "The command is now /playercodex", "Guild notes in the note window", "Report a bug in one click",
          "[Rate] always opens the rating window" }, titles())
        assert.same({}, out)
        assert.equals(0, open.n)
      end
    end)
  end

  it("WN-slash only the current version's news, though older news was never seen", function()
    load("forever", nil, { introSeen = true })
    ns.News.RELEASES[#ns.News.RELEASES + 1] = { version = "1.6.0", items = function() -- the list is oldest first
      return { { title = "Title 1.6.0", text = "Text 1.6.0" } }
    end }
    run(CMD .. " news")
    assert.same({ "Title 1.6.0" }, titles())
  end)

  it("WN-slash on Retail News-ArgentDawn opens that character's note and shows no card; Forever News Doomhammer too", function()
    load("retail")
    run(CMD .. " News-ArgentDawn")
    assert.equals("news-argentdawn", open.calls[1][1])
    assert.is_nil(card())
    load("forever")
    run(CMD .. " News Doomhammer")
    assert.equals("news doomhammer", open.calls[1][1])
    assert.is_nil(card())
  end)

  it("WN-slash while locked: prints the restriction reason and shows nothing", function()
    load()
    fake.changeRestriction(env.Enum.AddOnRestrictionType.PvPMatch, true)
    fake.flush()
    run(CMD .. " news")
    assert.same({ PAUSED }, out)
    assert.is_nil(card())
  end)

  it("WN-slash in combat: prints the combat reason and shows nothing; an unreadable InCombatLockdown counts as combat", function()
    load()
    fake.combat(true)
    run(CMD .. " news")
    assert.same({ COMBAT }, out)
    assert.is_nil(card())
    load("forever", { InCombatLockdown = function() return secret.new("boolean") end })
    run(CMD .. " news")
    assert.same({ COMBAT }, out)
    assert.is_nil(card())
  end)

  it("WN-slash locked and in combat: the restriction reason", function()
    load()
    fake.combat(true)
    fake.changeRestriction(env.Enum.AddOnRestrictionType.PvPMatch, true)
    fake.flush()
    run(CMD .. " news")
    assert.same({ PAUSED }, out)
  end)

  for _, kind in ipairs({ "pvp", "arena" }) do
    it("WN-slash in " .. kind .. " (no restriction on): prints the battleground reason and shows nothing", function()
      load()
      fake.instanceType = kind
      run(CMD .. " news")
      assert.same({ PREFIX .. "Paused in battlegrounds and arenas. Back when you leave." }, out)
      assert.is_nil(card())
    end)
  end

  it("WN-slash the help lists the news line before the tour line", function()
    load()
    env.SlashCmdList.PLAYERCODEX(42) -- not text: the help
    assert.equals("  /playercodex news: show what's new", out[#out - 1])
  end)
end)
