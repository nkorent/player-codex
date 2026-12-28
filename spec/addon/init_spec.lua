-- Init (DR-005): the one event frame, driven through the client's real start-up order:
-- every TOC file runs, the client assigns PlayerCodexDB, then ADDON_LOADED(name,
-- containsBindings) fires for each addon (others' before and after ours), then
-- PLAYER_LOGIN. boot() loads with login = false so each spec fires the events itself.
--
-- boot() loads the core only (the TOC through Core/Init.lua): the integrations the later
-- tasks add (Slash, Menu, ChatDecor, ...) register through Init.Register when their files
-- load and hook the client when they run, so with them loaded every registry count here
-- would be theirs, not the probe's. Their own specs drive them. bootAll() loads the whole
-- TOC, for the specs whose claim is about every file: nothing is registered with the game
-- at load, and nothing at all runs on an unsupported client.
local addon = require("spec.helpers.addon")
local classes = require("spec.helpers.classes")
local contained = require("spec.helpers.contained")
local secret = require("spec.helpers.secret")
local ui = require("spec.helpers.ui")
local facts = dofile("spec/fixtures/blizzard/facts.lua")

local function fixture(name) return dofile("spec/fixtures/store/" .. name .. ".lua") end
-- A fresh store's settings (Store DEFAULTS, M6 and M8 keys included).
local FRESH_SETTINGS = { chatIcons = true, tooltipNotes = true, windows = {}, lfgNotes = true, markerShowIcon = true,
  markerShowWord = false, markerWordSource = "default", markerWords = { positive = "", neutral = "", negative = "" },
  listMarkers = true, introSeen = false, minimapButton = true, minimapAngle = 200,
  askAfterGroup = true, rateWatch = {}, -- 1.2.0 (TASK-051)
  acceptShared = true, -- 1.3.0 (TASK-053)
  guildSync = false } -- 1.5.0 (TASK-058)
-- 1.5.0 (TASK-058): the guild sync's sections every loaded store has.
local SECTIONS = function()
  return { counter = 0, own = {}, gone = {}, chars = {}, closed = { counter = 0, own = {}, gone = {} } }, {}, {},
    { members = {}, ids = {}, changes = {} }
end
local function freshDb()
  local sync, guilds, history, ignored = SECTIONS()
  return { version = 4, client = "forever", notes = {}, settings = FRESH_SETTINGS, sync = sync, guilds = guilds,
    history = history, ignored = ignored, log = {} }
end
local ADDON = "PlayerCodex"
local CORE = ui.filesBefore("Core/Init.lua")
CORE[#CORE + 1] = "Core/Init.lua"
local MISMATCH = "Saved notes come from another client (%s); kept as they are"

describe("Init", function()
  local ns, env, fake
  -- Every TOC file runs and the SavedVariables are assigned; no event has fired.
  local function boot(opts)
    opts = opts or {}
    opts.login = false
    opts.files = opts.files or CORE
    ns, env, fake = ui.load(opts)
    return ns, env, fake
  end
  local function bootAll(opts)
    opts = opts or {}
    opts.files = ui.FILES
    return boot(opts)
  end
  local function addonLoaded(name) fake.fire("ADDON_LOADED", name or ADDON, false) end
  local function login()
    addonLoaded()
    fake.fire("PLAYER_LOGIN")
  end
  -- How many client API calls named name were made.
  local function count(name)
    local n = 0
    for _, c in ipairs(fake.apiCalls) do
      if c[1] == name then n = n + 1 end
    end
    return n
  end
  local function framesWithEvents()
    return fake.findAll(function(w) return w.events ~= nil and next(w.events) ~= nil end)
  end
  -- The lines DebugReport lists under "Notes:".
  local function reportNotes()
    local out, inside = {}, false
    for _, line in ipairs(ns.Guard.DebugReport()) do
      if line == "Notes:" then
        inside = true
      elseif inside and line:sub(1, 4) == "  - " then
        out[#out + 1] = line
      else
        inside = false
      end
    end
    return out
  end

  -- A registration that hooks the client the ways the integrations will: the slash
  -- command, a unit menu, both chat filters, the unit tooltip, an EventRegistry event and
  -- a settings category. probe.runs counts its runs.
  local function newProbe()
    local probe = { runs = 0 }
    function probe.fn()
      probe.runs = probe.runs + 1
      local Safe = ns.Guard.Safe
      env.SLASH_PLAYERCODEX1 = "/playercodex"
      env.SlashCmdList.PLAYERCODEX = Safe(function() end)
      env.Menu.ModifyMenu("MENU_UNIT_PLAYER", Safe(function() end))
      env.ChatFrameUtil.AddSenderNameFilter(Safe(function(_, name) return name end))
      env.ChatFrameUtil.AddMessageEventFilter("CHAT_MSG_SYSTEM", Safe(function() return false end))
      env.TooltipDataProcessor.AddTooltipPostCall(env.Enum.TooltipDataType.Unit, Safe(function() end))
      env.EventRegistry:RegisterCallback("ChatFrame.OnHyperlinkEnter", Safe(function() end), probe)
      env.Settings.RegisterAddOnCategory(env.Settings.RegisterCanvasLayoutCategory(env.CreateFrame("Frame"), "Player Codex"))
    end
    return probe
  end

  -- What the client's registries hold, read from the fakes' own stores.
  local function registries()
    local function size(t)
      local n = 0
      for _, v in pairs(t) do n = n + (type(v) == "table" and #v or 1) end
      return n
    end
    return {
      slash = size(fake.slashCmds), slashName = env.SLASH_PLAYERCODEX1 ~= nil,
      menu = size(fake.menuCallbacks), sender = #fake.senderNameFilters, message = size(fake.messageEventFilters),
      tooltip = size(fake.tooltipPostCalls), events = size(fake.callbacks), settings = #fake.settings.added,
    }
  end
  local NONE = { slash = 0, slashName = false, menu = 0, sender = 0, message = 0, tooltip = 0, events = 0, settings = 0 }
  local ONCE = { slash = 1, slashName = true, menu = 1, sender = 1, message = 1, tooltip = 1, events = 1, settings = 1 }

  -- A spy on tbl[name] that calls through and keeps each result.
  local function resultSpy(tbl, name)
    local original, results = tbl[name], {}
    local spy = ui.spy(tbl, name, function(...)
      local ok = original(...)
      results[#results + 1] = ok
      return ok
    end)
    return spy, results
  end

  describe("at load (nothing registers at file load)", function()
    before_each(function() bootAll({ db = fixture("v2") }) end)

    it("makes one frame, listening to ADDON_LOADED and PLAYER_LOGIN only, its OnEvent a Guard wrapper", function()
      local frames = framesWithEvents()
      assert.equals(1, #frames)
      assert.same({ ADDON_LOADED = true, PLAYER_LOGIN = true }, frames[1].events)
      assert.is_true(ns.Guard.IsWrapped(frames[1].scripts.OnEvent))
    end)

    it("hooks nothing, calls no API, writes no global and starts nothing", function()
      local probe = newProbe()
      assert.is_true(ns.Init.Register("Probe", probe.fn))
      assert.equals(0, probe.runs)
      assert.same(NONE, registries())
      assert.same({}, fake.apiCalls)
      assert.same({}, fake.timerDelays)
      assert.same({}, addon.writes(env))
      assert.same(fixture("v2"), env.PlayerCodexDB)
      assert.is_true(ns.Guard.IsChatLocked())
      assert.equals(0, ns.Store.Count())
      assert.is_nil(ns.Names.Key("Thrall Doomhammer"))
    end)
  end)

  describe("ADDON_LOADED", function()
    it("ignores another addon's, then loads the SavedVariables on its own", function()
      boot({ db = fixture("v0") })
      addonLoaded("Blizzard_Communities")
      addonLoaded("CharacterNotes")
      assert.same(fixture("v0"), env.PlayerCodexDB)
      assert.is_nil(ns.Store.Get("thrall doomhammer"))
      addonLoaded()
      assert.equals(4, env.PlayerCodexDB.version)
      assert.equals("forever", env.PlayerCodexDB.client)
      assert.equals("Thrall Doomhammer", ns.Store.Get("thrall doomhammer").name)
    end)

    -- The client reports the addon's folder name (a GitHub zip unpacks to
    -- PlayerCodex-main), so the name Init waits for is the one its files were given.
    it("waits for the name its files were given, whatever the folder is called", function()
      boot({ name = "PlayerCodex-main", db = fixture("v0") })
      addonLoaded("PlayerCodex")
      assert.same(fixture("v0"), env.PlayerCodexDB)
      assert.equals(0, ns.Store.Count())
      addonLoaded("PlayerCodex-main")
      assert.equals(4, env.PlayerCodexDB.version)
      assert.equals("Thrall Doomhammer", ns.Store.Get("thrall doomhammer").name)
    end)

    for _, near in ipairs({ "playercodex", "PLAYERCODEX", "PlayerCodex2", "PlayerCodex ", " PlayerCodex", "Player", "", "42" }) do
      it(("ignores an addon named %q, as it is not this one"):format(near), function()
        boot({ db = fixture("v0") })
        addonLoaded(near)
        assert.same(fixture("v0"), env.PlayerCodexDB)
        assert.equals(0, ns.Store.Count())
        addonLoaded()
        assert.equals(4, env.PlayerCodexDB.version)
      end)
    end

    it("ignores an ADDON_LOADED without a name, or with a number or a boolean", function()
      boot({ db = fixture("v0") })
      fake.fire("ADDON_LOADED")
      fake.fire("ADDON_LOADED", 42, false)
      fake.fire("ADDON_LOADED", true, false)
      assert.same(fixture("v0"), env.PlayerCodexDB)
      assert.same({}, ns.Guard.Errors())
      addonLoaded()
      assert.equals(4, env.PlayerCodexDB.version)
    end)

    it("migrates the SavedVariables table in place", function()
      boot({ db = fixture("v0") })
      local saved = env.PlayerCodexDB
      addonLoaded()
      assert.is_true(rawequal(saved, env.PlayerCodexDB))
    end)

    it("makes a fresh store on a first run and puts it in PlayerCodexDB", function()
      boot()
      assert.is_nil(env.PlayerCodexDB)
      addonLoaded()
      assert.same(freshDb(),
        env.PlayerCodexDB)
      assert.same({ "PlayerCodexDB" }, addon.writes(env))
      assert.is_true(ns.Store.Save("k", {}))
      assert.equals("k", env.PlayerCodexDB.notes.k.name)
    end)

    for _, case in ipairs({ { "42", 42 }, { '"x"', "x" }, { "true", true }, { "false", false } }) do
      it("replaces SavedVariables that are not a table (" .. case[1] .. ") with a fresh store", function()
        boot({ db = case[2] })
        assert.equals(case[2], env.PlayerCodexDB)
        addonLoaded()
        assert.same(freshDb(),
          env.PlayerCodexDB)
        assert.is_true(ns.Store.Save("k", {}))
        assert.equals("k", env.PlayerCodexDB.notes.k.name)
      end)
    end

    it("loads once: neither a later addon's ADDON_LOADED nor a second of its own loads again", function()
      boot()
      local load = ui.spy(ns.Store, "Load")
      addonLoaded()
      addonLoaded("WeakAuras")
      addonLoaded()
      assert.equals(1, load.n)
    end)

    it("keeps a note with an unknown status, as neutral (DATA-011)", function()
      boot({ db = fixture("malformed") })
      addonLoaded()
      assert.equals("neutral", ns.Store.Get("weird status").status)
      assert.equals("kept", ns.Store.Get("weird status").comment)
    end)

    for _, c in ipairs({ "forever", "retail" }) do
      it("stamps an unstamped store with the client on " .. c, function()
        boot({ client = c, db = fixture("v0") })
        addonLoaded()
        assert.equals(c, env.PlayerCodexDB.client)
        assert.same({}, reportNotes())
      end)
    end

    for _, pair in ipairs({ { "retail", "forever" }, { "forever", "retail" } }) do
      local stamp, client = pair[1], pair[2]
      it("keeps a store stamped " .. stamp .. " untouched on " .. client .. " and notes the mismatch for the debug report", function()
        local db = fixture("v4")
        db.client = stamp
        boot({ client = client, db = db })
        addonLoaded()
        assert.same(db, env.PlayerCodexDB)
        assert.same({ "  - " .. MISMATCH:format(stamp) }, reportNotes())
        assert.equals("Thrall Doomhammer", ns.Store.Get("thrall doomhammer").name)
        assert.same({}, ns.Guard.Errors())
      end)
    end

    -- Only the two client names are shown as they are: a stamp is the file's, and may be
    -- anything (another addon's client name, a long edited string, a table).
    local stamps = {
      { "a table", { "x" } }, { "another client's name", "classic" }, { "a long string", ("x"):rep(500) },
      { "a number", 42 }, { "false", false }, { "an empty string", "" }, { "a name in capitals", "Forever" },
    }
    for _, case in ipairs(stamps) do
      it("shows a stamp that is " .. case[1] .. " as unknown, notes it, and keeps it", function()
        local db = fixture("v4")
        db.client = case[2]
        boot({ db = db })
        addonLoaded()
        assert.same({ "  - " .. MISMATCH:format("unknown") }, reportNotes())
        assert.same(db, env.PlayerCodexDB)
        assert.same({}, ns.Guard.Errors())
      end)
    end

    it("gives Store the client's clock and Guard.CanRead", function()
      local clock = 5000
      boot({ globals = { time = function() return clock end } })
      addonLoaded()
      ns.Store.Save("k", {})
      clock = 6000
      ns.Store.Save("k", {})
      assert.equals(5000, ns.Store.Get("k").created)
      assert.equals(6000, ns.Store.Get("k").updated)
      local s = secret.new("string")
      assert.is_nil(ns.Store.Get(s))
      assert.is_true(fake.secretCalls.vetted(s))
    end)

    it("contains a failing migration, leaving the SavedVariables untouched and the store unbound", function()
      boot({ db = fixture("v0") })
      local saved = env.PlayerCodexDB
      contained.assert_contained(function() addonLoaded() end,
        { ns = ns, env = env, fail = { { ns.Store, "Migrate" } } })
      assert.is_true(rawequal(saved, env.PlayerCodexDB))
      assert.same(fixture("v0"), env.PlayerCodexDB)
      assert.equals(0, ns.Store.Count())
      -- not retried: ADDON_LOADED fires once per session
      addonLoaded()
      assert.equals(0, ns.Store.Count())
      assert.same(fixture("v0"), env.PlayerCodexDB)
      local probe = newProbe()
      ns.Init.Register("Probe", probe.fn)
      fake.fire("PLAYER_LOGIN")
      assert.equals(1, probe.runs)
      assert.is_false(ns.Guard.IsChatLocked())
    end)
  end)

  describe("PLAYER_LOGIN", function()
    it("configures Names, Format and Guard before the registrations run", function()
      boot()
      local seen
      ns.Init.Register("Spy", function()
        local guard = #fake.findAll(function(w) return w.events ~= nil and w.events.PLAYER_ENTERING_WORLD == true end) > 0
        seen = {
          key = ns.Names.Key("Thrall-Doomhammer"), color = { ns.Format.ClassColor("MAGE") },
          locked = ns.Guard.IsChatLocked(), guard = guard,
        }
      end)
      login()
      local mage = classes.raidClassColors().MAGE
      assert.same({ key = "thrall doomhammer", color = { mage.r, mage.g, mage.b }, locked = false, guard = true }, seen)
    end)

    it("reads the player's realm once, at login", function()
      boot({ client = "retail" })
      login()
      assert.equals(1, count("GetNormalizedRealmName"))
      fake.realm = "Kazzak"
      assert.equals("thrall-argentdawn", ns.Names.Key("Thrall"))
    end)

    it("calls Names.Init once with the client's form, realm and Guard.CanRead, and it accepts them", function()
      boot()
      local init, results = resultSpy(ns.Names, "Init")
      login()
      assert.equals(1, init.n)
      assert.same({ true }, results)
      local opts = init.calls[1][1]
      assert.is_true(opts.surnames)
      assert.is_true(rawequal(ns.Client.PlayerRealm, opts.playerRealm))
      assert.is_true(rawequal(ns.Guard.CanRead, opts.canRead))
    end)

    it("passes Names the realm form on Retail", function()
      boot({ client = "retail" })
      local init, results = resultSpy(ns.Names, "Init")
      login()
      assert.same({ true }, results)
      assert.is_false(init.calls[1][1].surnames)
    end)

    it("keys by realm on Retail", function()
      boot({ client = "retail" })
      fake.realm = "Kazzak"
      login()
      assert.equals("thrall-kazzak", ns.Names.Key("Thrall"))
      assert.is_nil(ns.Names.Key("Thrall Doomhammer"))
    end)

    it("keys by realm on Forever without regional names", function()
      boot()
      fake.regionalNames = false
      login()
      assert.equals("thrall-argentdawn", ns.Names.Key("Thrall"))
    end)

    it("calls Format.Init once with all four injections, and it accepts them (a missed call fails silently)", function()
      boot()
      local init, results = resultSpy(ns.Format, "Init")
      login()
      assert.equals(1, init.n)
      assert.same({ true }, results)
      local opts = init.calls[1][1]
      assert.is_true(rawequal(ns.Guard.CanRead, opts.canRead))
      assert.is_true(rawequal(env.RAID_CLASS_COLORS, opts.classColors))
      assert.is_true(rawequal(env.LOCALIZED_CLASS_NAMES_MALE, opts.classNames))
      assert.is_true(rawequal(env.date, opts.date))
      assert.equals("Level 60 Mage", ns.Format.Details({ level = 60, class = "MAGE" }))
    end)

    it("configures the core in the documented order: realm, Names, Format, Guard", function()
      boot()
      local order = {}
      local function label(tbl, name, tag)
        local original = tbl[name]
        tbl[name] = function(...)
          order[#order + 1] = tag
          return original(...)
        end
      end
      label(ns.Client, "PlayerRealm", "realm")
      label(ns.Names, "Init", "Names")
      label(ns.Format, "Init", "Format")
      label(ns.Guard, "Start", "Guard")
      login()
      assert.same({ "realm", "Names", "Format", "Guard" }, order)
    end)

    it("runs the registrations once each, in Register order, with no arguments", function()
      boot()
      local ran = {}
      for _, name in ipairs({ "Slash", "Menu", "ChatDecor" }) do
        ns.Init.Register(name, function(...) ran[#ran + 1] = name .. ":" .. select("#", ...) end)
      end
      login()
      fake.fire("PLAYER_LOGIN")
      assert.same({ "Slash:0", "Menu:0", "ChatDecor:0" }, ran)
    end)

    it("configures the core once when PLAYER_LOGIN comes twice", function()
      boot()
      local init = ui.spy(ns.Names, "Init")
      login()
      fake.fire("PLAYER_LOGIN")
      assert.equals(1, init.n)
    end)

    it("contains a throwing registration and still runs the others", function()
      boot()
      local ran, probes = {}, { bad = function() end }
      ns.Init.Register("A", function() ran[#ran + 1] = "A" end)
      ns.Init.Register("B", function() probes.bad() end)
      ns.Init.Register("C", function() ran[#ran + 1] = "C" end)
      contained.assert_contained(login, { ns = ns, env = env, fail = { { probes, "bad" } } })
      assert.same({ "A", "C" }, ran)
    end)

    local steps = {
      { "the realm", function() return ns.Client, "PlayerRealm" end },
      { "Names.Init", function() return ns.Names, "Init" end },
      { "Format.Init", function() return ns.Format, "Init" end },
      { "Guard.Start", function() return ns.Guard, "Start" end },
    }
    for _, step in ipairs(steps) do
      it("contains a failing core step and still configures the rest and runs the registrations: " .. step[1], function()
        boot()
        local probe = newProbe()
        ns.Init.Register("Probe", probe.fn)
        local tbl, key = step[2]()
        contained.assert_contained(login, { ns = ns, env = env, fail = { { tbl, key } } })
        assert.equals(1, probe.runs)
        assert.equals(step[1] == "Guard.Start", ns.Guard.IsChatLocked())
        assert.equals(step[1] ~= "Names.Init", ns.Names.Key("Thrall-Doomhammer") == "thrall doomhammer")
        assert.equals(step[1] ~= "Format.Init", ns.Format.Details({ class = "MAGE" }) == "Mage")
      end)
    end

    it("still registers everything during a restriction (a reload in a battleground, SAFE-009)", function()
      boot()
      local probe = newProbe()
      ns.Init.Register("Probe", probe.fn)
      fake.restrictions[env.Enum.AddOnRestrictionType.PvPMatch] = true
      login()
      assert.same(ONCE, registries())
      assert.is_true(ns.Guard.IsChatLocked())
      assert.same({ "PvPMatch" }, ns.Guard.ActiveRestrictions())
    end)
  end)

  describe("Register", function()
    before_each(function() boot() end)

    it("runs a registration made after PLAYER_LOGIN at once, contained", function()
      login()
      local runs = 0
      assert.is_true(ns.Init.Register("Late", function() runs = runs + 1 end))
      assert.equals(1, runs)
      local probes = { bad = function() end }
      contained.assert_contained(function()
        assert.is_true(ns.Init.Register("LateBad", function() probes.bad() end))
      end, { ns = ns, env = env, fail = { { probes, "bad" } } })
    end)

    it("runs a registration made by a registration once", function()
      local inner = 0
      ns.Init.Register("Outer", function()
        ns.Init.Register("Inner", function() inner = inner + 1 end)
      end)
      login()
      assert.equals(1, inner)
      assert.same({ "Outer", "Inner" }, ns.Init.Registered())
    end)

    it("refuses a bad name, a taken name or a non-function, keeping nothing", function()
      local runs = 0
      local function fn() runs = runs + 1 end
      assert.is_true(ns.Init.Register("Menu", fn))
      assert.is_false(ns.Init.Register("", fn))
      assert.is_false(ns.Init.Register(42, fn))
      assert.is_false(ns.Init.Register("Menu", fn))
      assert.is_false(ns.Init.Register("Other", 42))
      assert.is_false(ns.Init.Register("Other", "fn"))
      assert.is_false(ns.Init.Register(nil, fn))
      assert.is_false(ns.Init.Register("Other", nil))
      assert.same({ "Menu" }, ns.Init.Registered())
      login()
      assert.equals(1, runs)
    end)

    it("lists the names in a new table each time", function()
      ns.Init.Register("A", function() end)
      local list = ns.Init.Registered()
      list[1], list[2] = "changed", "B"
      assert.same({ "A" }, ns.Init.Registered())
    end)
  end)

  describe("on an unsupported client (NFR-013)", function()
    local function unsupported(globals, without)
      bootAll({ client = "classic", globals = globals, without = without, db = fixture("v0") })
      local probe = newProbe()
      assert.is_true(ns.Init.Register("Probe", probe.fn))
      login()
      assert.equals(0, probe.runs)
      assert.same(NONE, registries())
      assert.same({}, framesWithEvents())
      assert.same({}, fake.apiCalls)
      assert.same({}, fake.timerDelays)
      assert.same(fixture("v0"), env.PlayerCodexDB)
      assert.same({}, addon.writes(env))
      assert.equals(0, ns.Store.Count())
      assert.is_nil(ns.Names.Key("Thrall Doomhammer"))
      assert.is_true(ns.Guard.IsChatLocked())
    end

    for _, id in ipairs({ "WOW_PROJECT_CLASSIC", "WOW_PROJECT_WOWLABS", "WOW_PROJECT_BURNING_CRUSADE_CLASSIC",
      "WOW_PROJECT_WRATH_CLASSIC", "WOW_PROJECT_CATACLYSM_CLASSIC", "WOW_PROJECT_MISTS_CLASSIC" }) do
      it("does nothing at all with WOW_PROJECT_ID = " .. id, function()
        assert.is_number(facts[id])
        unsupported({ WOW_PROJECT_ID = facts[id] })
      end)
    end

    it("does nothing at all without project constants", function()
      unsupported(nil, { "WOW_PROJECT_ID", "WOW_PROJECT_MAINLINE", "WOW_PROJECT_CAMELOT", "WOW_PROJECT_CLASSIC" })
    end)
  end)

  -- The control of the unsupported-client specs: the same probe, on a supported client,
  -- does hook every registry (so NONE above is Init's doing, not a probe that hooks nothing).
  describe("on a supported client (the control of the unsupported ones)", function()
    for _, c in ipairs({ "forever", "retail" }) do
      it("the same probe hooks every registry once on " .. c, function()
        boot({ client = c, db = fixture("v0") })
        local probe = newProbe()
        ns.Init.Register("Probe", probe.fn)
        login()
        assert.equals(1, probe.runs)
        assert.same(ONCE, registries())
      end)
    end
  end)

  describe("across a reload (DATA-001, SET-003)", function()
    it("keeps notes and settings: the saved table comes back at the next ADDON_LOADED", function()
      local clock = 1000
      local globals = { time = function() return clock end }
      boot({ globals = globals })
      login()
      ns.Store.Save("thrall doomhammer", { name = "Thrall Doomhammer", status = "negative", comment = "Griefer." })
      ns.Store.SetSetting("chatIcons", false)
      local saved = env.PlayerCodexDB
      clock = 9000
      boot({ db = saved, globals = globals })
      login()
      assert.same({ name = "Thrall Doomhammer", status = "negative", comment = "Griefer.", created = 1000, updated = 1000,
        source = "codex" }, ns.Store.Get("thrall doomhammer"))
      assert.is_false(ns.Store.Setting("chatIcons"))
      ns.Store.Save("thrall doomhammer", {})
      assert.equals(1000, ns.Store.Get("thrall doomhammer").created)
      assert.equals(9000, ns.Store.Get("thrall doomhammer").updated)
    end)
  end)
end)
