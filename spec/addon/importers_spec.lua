-- The import sources (DR-017; PRD IMP-007..029). Each task owns its own describe group:
-- TASK-041 iWillRemember and Global Ignore List; TASK-042 Blacklist Warden and Personal
-- Player Notes. Each addon's SavedVariables come from spec/helpers/importers/<addon>.lua,
-- rebuilt from facts of its source; the addon's folder is loaded through fake.addons.
local budget = require("spec.helpers.budget")
local design = require("spec.helpers.design")
local secret = require("spec.helpers.secret")
local ui = require("spec.helpers.ui")
local previewHelper = require("spec.helpers.preview")

describe("TASK-041: iWillRemember and Global Ignore List", function()
  local iwr = require("spec.helpers.importers.iwillremember")
  local gil = require("spec.helpers.importers.globalignorelist")
  local FILES = ui.filesBefore("Core/Init.lua")
  for _, f in ipairs({ "Core/Init.lua", "Core/Import.lua", "Core/Importers/CharacterNotes.lua",
    "Core/Importers/iWillRemember.lua", "Core/Importers/GlobalIgnoreList.lua", "UI/Dialogs.lua" }) do
    FILES[#FILES + 1] = f
  end
  for _, f in ipairs(previewHelper.FILES) do FILES[#FILES + 1] = f end
  local NOT_HERE = "%s isn't available on this version of the game."
  local NOT_LOADED = "%s isn't loaded. Enable it in the AddOns list, type /reload, then import."
  local MUTED = design.color("muted-warm")
  local function muted(s) return "|cff" .. MUTED .. s .. "|r" end
  local NOW = 1764000000
  local ns, env, fake

  -- opts: client ("forever" by default), iwr (iWRDatabase), settings (iWRSettings), stores
  -- (iWRRulesetStores), gil
  -- (GlobalIgnoreDB), notes (the codex). An addon is loaded when its data is given.
  -- regional = false: Forever without regional names (Names' realm form, as PL13).
  local function load(opts)
    opts = opts or {}
    local c = opts.client or "forever"
    ns, env, fake = ui.load({ client = c, files = FILES, db = { version = 1, client = c, notes = opts.notes or {} },
      login = opts.regional == nil,
      globals = { iWRDatabase = opts.iwr, iWRSettings = opts.settings, iWRRulesetStores = opts.stores,
        GlobalIgnoreDB = opts.gil,
        time = function() return NOW end } })
    if opts.regional ~= nil then
      fake.regionalNames = opts.regional
      fake.fire("ADDON_LOADED", "PlayerCodex", false)
      fake.fire("PLAYER_LOGIN")
    end
    fake.addons.iWillRemember = opts.iwr ~= nil
    fake.addons.GlobalIgnoreList = opts.gil ~= nil
  end
  -- Secret sentinels made for a case; each must have been vetted (DR-010).
  local secrets
  before_each(function() secrets = {} end)
  local function hidden(kind)
    local v = secret.new(kind)
    secrets[#secrets + 1] = v
    return v
  end
  local function assertVetted()
    for i, v in ipairs(secrets) do assert(fake.secretCalls.vetted(v), "secret " .. i .. " was never vetted") end
  end
  -- The TOC's place of an addon file (ui.FILES is the TOC's order).
  local function tocAt(file)
    for i, f in ipairs(ui.FILES) do
      if f == file then return i end
    end
  end
  local function source(id)
    for i, s in ipairs(ns.Import.SOURCES) do
      if s.id == id then return s, i end
    end
  end
  local function client() return { id = fake.client, surnames = ns.Client.UsesSurnames() } end
  local function read(id) return source(id).Read(client()) end
  local function plan(id)
    local rows, counts = read(id)
    return ns.Import.Plan(rows, counts, ns.Store, client())
  end
  local function tally(p)
    return { p.found, #p.toImport, p.skippedExisting, p.skippedDuplicates, p.skippedInvalid, p.skippedShared,
      p.skippedIgnored }
  end
  -- A plan's imports as "key=status:comment", sorted.
  local function listed(p)
    local out = {}
    for _, e in ipairs(p.toImport) do out[#out + 1] = e.key .. "=" .. e.status .. ":" .. e.comment end
    table.sort(out)
    return out
  end
  local function last() return previewHelper.last(env, fake) end
  local function click(p, i) previewHelper.click(fake, p, i) end
  local function lines(p)
    local out = {}
    for line in (p.text .. "\n"):gmatch("([^\n]*)\n") do out[#out + 1] = line end
    return out
  end
  local function assertNoError()
    assert.same({}, ns.Guard.Errors())
    assert.same({}, env.errors)
  end
  -- A copy without metatables, read raw (the trapped tables' metamethods never run here).
  local function rawcopy(v, seen)
    if type(v) ~= "table" then return v end
    seen = seen or {}
    if seen[v] then return seen[v] end
    local out = {}
    seen[v] = out
    for k, x in next, v do out[rawcopy(k, seen)] = rawcopy(x, seen) end
    return out
  end
  -- Every table in v gets mt (v's own cycles included); returns v.
  local function trap(v, mt, seen)
    if type(v) ~= "table" then return v end
    seen = seen or {}
    if seen[v] then return v end
    seen[v] = true
    for k, x in next, v do trap(k, mt, seen); trap(x, mt, seen) end
    return setmetatable(v, mt)
  end
  local fired
  local function raising()
    local function boom() fired = true; error("metamethod ran") end
    return { __index = boom, __newindex = boom, __pairs = boom }
  end
  local function looping()
    local function spin() fired = true; while true do end end
    return { __index = spin, __newindex = spin, __pairs = spin }
  end
  -- How many C_AddOns.IsAddOnLoaded calls asked for folder.
  local function asked(folder)
    local n = 0
    for _, c in ipairs(fake.apiCalls) do
      if c[1] == "C_AddOns.IsAddOnLoaded" and c[2] == folder then n = n + 1 end
    end
    return n
  end

  ---------------------------------------------------------------------------
  -- iWillRemember
  ---------------------------------------------------------------------------
  local ME = iwr.author(iwr.ME, "WARRIOR")
  local OTHER = iwr.author("Jaina Proudmoore", "MAGE")
  local function mine() return { MyCharacters = { [iwr.ME] = true } } end

  describe("IWR-fake", function()
    it("IWR-fake-1 the key, the author and an entry are iWillRemember's shapes", function()
      assert.equals("Thrall Doomhammer-Forever", iwr.key("Thrall Doomhammer"))
      assert.equals("|cFFC79C6EThrall Doomhammer|r", iwr.author("Thrall Doomhammer", "WARRIOR"))
      local e = iwr.entry({ note = "n", rating = -3 })
      assert.same({ "n", -3, "|cFFC79C6EThrall Doomhammer|r", "Forever", "WARRIOR", "Orc" },
        { e[1], e[2], e[6], e[7], e[12], e[13] })
    end)

    it("IWR-fake-2 pending, then activate: the pending notes move into the bucket, the globals follow", function()
      local stores, fakeEnv = iwr.stores(), {}
      local hc = iwr.bucket(stores, iwr.HARDCORE)
      iwr.note(hc.database, "Kept Stone", { rating = 1 })
      local p = iwr.pending(fakeEnv, stores)
      assert.equals(p.database, fakeEnv.iWRDatabase)
      assert.same({}, stores.legacy.database) -- kept before the pending store took the global
      iwr.note(fakeEnv.iWRDatabase, "Window Stone", { rating = 2 })
      iwr.activate(fakeEnv, stores, iwr.HARDCORE)
      assert.is_nil(stores.pending)
      assert.equals(hc.database, fakeEnv.iWRDatabase)
      assert.equals(hc.settings.MyCharacters, fakeEnv.iWRSettings.MyCharacters)
      assert.is_table(hc.database[iwr.key("Window Stone")])
      assert.is_table(hc.database[iwr.key("Kept Stone")])
    end)

    it("IWR-fake-3 the first activation keeps the old saves as legacy and gives them to its new bucket; later rulesets start empty", function()
      local stores, fakeEnv = iwr.stores(), { iWRSettings = { MyCharacters = { [iwr.ME] = true } } }
      local saved = iwr.note({}, "Old Stone", { rating = 1 })
      fakeEnv.iWRDatabase = saved
      iwr.activate(fakeEnv, stores, iwr.NORMAL)
      assert.is_false(rawequal(saved, stores.legacy.database)) -- a copy, as CopyTable makes
      assert.equals(iwr.NORMAL, stores.legacyAssignedTo)
      local normal = stores.buckets[iwr.NORMAL]
      assert.equals(normal.database, fakeEnv.iWRDatabase)
      assert.is_table(normal.database[iwr.key("Old Stone")])
      assert.is_table(stores.legacy.database[iwr.key("Old Stone")])
      assert.is_false(rawequal(normal.database, stores.legacy.database))
      assert.is_true(stores.legacy.settings.MyCharacters[iwr.ME])
      iwr.activate(fakeEnv, stores, iwr.HARDCORE)
      assert.same({}, stores.buckets[iwr.HARDCORE].database)
      assert.equals(iwr.NORMAL, stores.legacyAssignedTo)
      assert.is_table(stores.legacy.database[iwr.key("Old Stone")])
    end)
  end)

  describe("IWR-register", function()
    it("IWR-register-1 registers iwillremember second, Forever only, under its folder and label", function()
      load()
      local s, i = source("iwillremember")
      assert.equals(2, i)
      assert.equals(tocAt("Core/Importers/CharacterNotes.lua") + 1, tocAt("Core/Importers/iWillRemember.lua"))
      assert.same({ id = "iwillremember", folder = "iWillRemember", label = "iWillRemember",
        clients = { forever = true, retail = false } },
        { id = s.id, folder = s.folder, label = s.label, clients = s.clients })
      assert.equals("function", type(s.Read))
    end)

    it("IWR-register-2 on Retail its entry is disabled whatever C_AddOns says, and nothing is read", function()
      for _, on in ipairs({ true, false }) do
        load({ client = "retail", iwr = iwr.note({}, "Garrosh Hellscream", { rating = -5 }), settings = mine() })
        fake.addons.iWillRemember = on
        local reads, real = 0, source("iwillremember").Read
        source("iwillremember").Read = function(...) reads = reads + 1; return real(...) end
        local e = ns.Import.Source.List()[2]
        assert.same({ id = "iwillremember", label = "iWillRemember", enabled = false,
          why = NOT_HERE:format("iWillRemember") }, e)
        assert.same({ false, NOT_HERE:format("iWillRemember") }, { ns.Import.Source.State("iwillremember") })
        ns.Import.Source.Start("iwillremember")
        assert.equals(0, #fake.shownPopups())
        assert.equals(0, reads)
        assert.equals(0, asked("iWillRemember"))
        assertNoError()
      end
    end)

    it("IWR-register-3 on Forever it is enabled while loaded, and says to load it while not", function()
      load({ iwr = iwr.note({}, "Garrosh Hellscream", { rating = -5 }), settings = mine() })
      assert.is_true(ns.Import.Source.List()[2].enabled)
      fake.addons.iWillRemember = false
      assert.same({ false, NOT_LOADED:format("iWillRemember") },
        { ns.Import.Source.List()[2].enabled, ns.Import.Source.List()[2].why })
    end)
  end)

  describe("IWR-map", function()
    it("IWR-map-1 ratings -10, -1, 0, 1 and 10 give negative, negative, neutral, positive and positive", function()
      local db = {}
      for i, r in ipairs({ -10, -1, 0, 1, 10 }) do
        iwr.note(db, "Player" .. i .. " Stone", { rating = r, note = "Rated " .. r })
      end
      load({ iwr = db, settings = mine() })
      assert.same({ "player1 stone=negative:Rated -10", "player2 stone=negative:Rated -1",
        "player3 stone=neutral:Rated 0", "player4 stone=positive:Rated 1", "player5 stone=positive:Rated 10" },
        listed(plan("iwillremember")))
    end)

    it("IWR-map-2 fractions keep their sign; an empty note gives an empty comment", function()
      load({ iwr = iwr.note(iwr.note({}, "Ana Tide", { rating = -0.5 }), "Bo Reef", { rating = 2.5, note = "" }),
        settings = mine() })
      assert.same({ "ana tide=negative:", "bo reef=positive:" }, listed(plan("iwillremember")))
    end)

    it("IWR-map-4 a second run imports 0", function()
      local db = {}
      for i = 1, 4 do iwr.note(db, "Pal" .. i .. " Stone", { rating = i }) end
      load({ iwr = db, settings = mine() })
      ns.Import.Source.Start("iwillremember")
      click(last(), 1)
      assert.equals(4, ns.Store.Count())
      local before = rawcopy(env.PlayerCodexDB)
      assert.same({ 4, 0, 4, 0, 0, 0, 0 }, tally(plan("iwillremember")))
      ns.Import.Source.Start("iwillremember")
      assert.equals("PLAYERCODEX_IMPORT_RESULT", last().which)
      assert.same(before, rawcopy(env.PlayerCodexDB))
    end)
  end)

  describe("IWR-buckets", function()
    -- Three rulesets, Hardcore active after login.
    local function three()
      local stores = iwr.stores()
      local normal, hc, rp = iwr.bucket(stores, iwr.NORMAL), iwr.bucket(stores, iwr.HARDCORE), iwr.bucket(stores, iwr.RPPVP)
      iwr.note(normal.database, "Varian Wrynn", { rating = 6, note = "normal" })
      iwr.note(normal.database, "Both Stone", { rating = 5, note = "normal" })
      for i = 1, 2 do iwr.note(hc.database, "Hc" .. i .. " Stone", { rating = -6 }) end
      iwr.note(hc.database, "Both Stone", { rating = -5, note = "hardcore" })
      iwr.note(rp.database, "Rp Stone", { rating = 0 })
      iwr.note(normal.database, "Twice Stone", { rating = 1, note = "pve" })  -- inactive buckets: byte order
      iwr.note(rp.database, "Twice Stone", { rating = -1, note = "rppvp" })
      return stores, normal, hc, rp
    end

    it("IWR-buckets-1 every ruleset's notes are imported, the active one's first, each table once", function()
      local stores = three()
      load({ iwr = {}, settings = {}, stores = stores })
      iwr.activate(env, stores, iwr.HARDCORE)
      local p = plan("iwillremember")
      assert.same({ 8, 6, 0, 2, 0, 0, 0 }, tally(p))
      assert.same({ "both stone=negative:hardcore", "hc1 stone=negative:", "hc2 stone=negative:",
        "rp stone=neutral:", "twice stone=positive:pve", "varian wrynn=positive:normal" }, listed(p))
      ns.Import.Source.Start("iwillremember")
      assert.equals("Found 8 notes in iWillRemember.", lines(last())[1])
      click(last(), 1)
      assert.equals(6, ns.Store.Count())
      assert.equals("iwillremember", ns.Store.Get("varian wrynn").source)
    end)

    it("IWR-buckets-2 read at the press: the ruleset active then is the one whose notes win", function()
      local stores = three()
      load({ iwr = {}, settings = {}, stores = stores })
      iwr.activate(env, stores, iwr.NORMAL)
      assert.matches("^8 notes found", select(2, ns.Import.Source.State("iwillremember")))
      assert.same({ "both stone=positive:normal" }, (function()
        local out = {}
        for _, e in ipairs(listed(plan("iwillremember"))) do if e:find("^both") then out[#out + 1] = e end end
        return out
      end)())
      iwr.activate(env, stores, iwr.HARDCORE)
      ns.Import.Source.Start("iwillremember")
      click(last(), 1)
      assert.equals("negative", ns.Store.Get("both stone").status)
    end)

    it("IWR-buckets-3 the swap timing: before the ruleset is known and after, the same notes, never twice", function()
      local stores = three()
      load({ iwr = {}, settings = {}, stores = stores })
      iwr.pending(env, stores)
      iwr.note(env.iWRDatabase, "Window Stone", { rating = 2, note = "made before the swap" })
      local before = plan("iwillremember")
      assert.same({ 9, 7, 0, 2, 0, 0, 0 }, tally(before))
      iwr.activate(env, stores, iwr.HARDCORE)
      local after = plan("iwillremember")
      assert.same({ 9, 7, 0, 2, 0, 0, 0 }, tally(after))
      assert.same(listed(before), listed(after))
    end)

    it("IWR-buckets-4 the legacy copy is read only while no ruleset has adopted it (legacyAssignedTo as the addon tests it)", function()
      local stores = three()
      stores.legacy = { database = iwr.note({}, "Old Stone", { rating = 1 }), backup = {}, memory = {}, settings = {} }
      load({ iwr = {}, settings = {}, stores = stores })
      iwr.activate(env, stores, iwr.HARDCORE)
      assert.equals(9, plan("iwillremember").found)
      stores.legacyAssignedTo = false -- the addon still adopts it then: "not legacyAssignedTo" (SharingScope.lua:104)
      assert.equals(9, plan("iwillremember").found)
      stores.legacyAssignedTo = iwr.NORMAL
      assert.equals(8, plan("iwillremember").found)
    end)

    it("IWR-buckets-5 a store copied into its successor (scopeMigrations) is not read", function()
      local stores = three()
      iwr.note(iwr.bucket(stores, iwr.OLD).database, "Gone Stone", { rating = 1 })
      load({ iwr = {}, settings = {}, stores = stores })
      iwr.activate(env, stores, iwr.HARDCORE)
      assert.equals(9, plan("iwillremember").found)
      stores.scopeMigrations = { [iwr.OLD] = iwr.NORMAL }
      assert.equals(8, plan("iwillremember").found)
    end)

    it("IWR-buckets-6 an alt recorded in another ruleset's MyCharacters is the player's own", function()
      local stores = three()
      stores.buckets[iwr.RPPVP].settings.MyCharacters["Go'el Alt"] = true
      iwr.note(stores.buckets[iwr.HARDCORE].database, "By Alt Stone", { rating = 1, author = iwr.author("Go'el Alt") })
      load({ iwr = {}, settings = {}, stores = stores })
      iwr.activate(env, stores, iwr.HARDCORE)
      assert.same({ 9, 7, 0, 2, 0, 0, 0 }, tally(plan("iwillremember")))
    end)

    it("IWR-buckets-7 bucket keys and each characters table are charged once: MAX_READS 7 reads 2 notes", function()
      local stores = three()
      load({ iwr = {}, settings = {}, stores = stores })
      iwr.activate(env, stores, iwr.HARDCORE)
      ns.Import.MAX_READS = 7 -- 3 bucket keys, 3 characters tables of one name each (the live one is Hardcore's)
      local p = plan("iwillremember")
      assert.equals(1, p.found)
      ns.Import.MAX_READS = 9
      assert.equals(3, plan("iwillremember").found)
    end)

    it("IWR-buckets-8 the addon's own first activation: the old saves go to the first ruleset and stay as legacy, read once", function()
      local old = {}
      for i = 1, 3 do iwr.note(old, "Old" .. i .. " Stone", { rating = -i, note = "before rulesets" }) end
      local stores = iwr.stores()
      load({ iwr = old, settings = mine(), stores = stores })
      iwr.activate(env, stores, iwr.NORMAL)   -- OnEnable: Normal adopts the old saves
      iwr.note(env.iWRDatabase, "New Stone", { rating = 4 })
      iwr.activate(env, stores, iwr.HARDCORE) -- a Hardcore realm later: an empty bucket
      iwr.note(env.iWRDatabase, "Hc Stone", { rating = 0 })
      assert.equals(iwr.NORMAL, stores.legacyAssignedTo)
      local p = plan("iwillremember")
      assert.same({ 5, 5, 0, 0, 0, 0, 0 }, tally(p))
      assert.same({ "hc stone=neutral:", "new stone=positive:", "old1 stone=negative:before rulesets",
        "old2 stone=negative:before rulesets", "old3 stone=negative:before rulesets" }, listed(p))
    end)
  end)

  describe("IWR-names", function()
    it("IWR-names-1 First Surname, First-Surname and First Surname-Forever key alike", function()
      for _, key in ipairs({ "Thrall Doomhammer", "Thrall-Doomhammer", "Thrall Doomhammer-Forever",
        "thrall  doomhammer-Forever" }) do
        load({ iwr = { [key] = iwr.entry({ rating = 3 }) }, settings = mine() })
        local p = plan("iwillremember")
        assert.equals("thrall doomhammer", p.toImport[1].key)
        assert.is_false(p.toImport[1].surnameless)
      end
    end)

    it("IWR-names-2 the three spellings in one table: the first in byte order wins, two duplicates", function()
      load({ iwr = { ["Thrall Doomhammer-Forever"] = iwr.entry({ rating = 3, note = "a" }),
        ["Thrall-Doomhammer"] = iwr.entry({ rating = -3, note = "b" }),
        ["Thrall Doomhammer"] = iwr.entry({ rating = 0, note = "c" }) }, settings = mine() })
      local p = plan("iwillremember")
      assert.same({ 3, 1, 0, 2, 0, 0, 0 }, tally(p))
      assert.same({ "thrall doomhammer=neutral:c" }, listed(p))
    end)

    it("IWR-names-2b keys in byte order, not in next's: 20 pairs, the spaced spelling first each time", function()
      local db = {}
      for i = 1, 20 do
        db["P" .. i .. " Stone"] = iwr.entry({ rating = 1, note = "spaced" })
        db["P" .. i .. "-Stone"] = iwr.entry({ rating = -1, note = "hyphened" })
      end
      load({ iwr = db, settings = mine() })
      local p = plan("iwillremember")
      assert.same({ 40, 20, 0, 20, 0, 0, 0 }, tally(p))
      for _, e in ipairs(p.toImport) do assert.equals("spaced", e.comment) end
    end)

    it("IWR-names-3 a first-name-only entry keeps its own key, marked surname-less (IMP-009)", function()
      load({ iwr = iwr.note({}, "Rexxar", { rating = 1 }), settings = mine() })
      local e = plan("iwillremember").toImport[1]
      assert.same({ "rexxar", "Rexxar", true }, { e.key, e.name, e.surnameless })
    end)

    it("IWR-names-4 only a trailing -Forever is dropped", function()
      load({ iwr = { ["Forever Young-Forever"] = iwr.entry({ rating = 1 }),
        ["Ana Forever"] = iwr.entry({ rating = 1 }), ["Ann-Foreverly"] = iwr.entry({ rating = 1 }) }, settings = mine() })
      assert.same({ "ana forever=positive:", "ann foreverly=positive:", "forever young=positive:" },
        listed(plan("iwillremember")))
    end)
  end)

  describe("IWR-shared", function()
    it("IWR-shared-1 12 notes, 2 by another author: 10 rows, shared 2, and the preview says so", function()
      local db = {}
      for i = 1, 10 do iwr.note(db, "Own" .. i .. " Stone", { rating = 1, author = ME }) end
      for i = 1, 2 do iwr.note(db, "Their" .. i .. " Stone", { rating = -8, author = OTHER }) end
      load({ iwr = db, settings = mine() })
      local rows, counts = read("iwillremember")
      assert.equals(10, #rows)
      assert.same({ shared = 2, ignored = 0, invalid = 0 }, counts)
      ns.Import.Source.Start("iwillremember")
      local l = lines(last())
      assert.equals("Found 12 notes in iWillRemember.", l[1])
      assert.equals(muted("2 from other players will be skipped."), l[#l])
    end)

    it("IWR-shared-2 an alt's note is the player's own; no author is too; a personal flag decides nothing", function()
      load({ iwr = iwr.note(iwr.note(iwr.note(iwr.note({}, "A1 Stone", { rating = 1, author = iwr.author("Go'el Alt") }),
        "A2 Stone", { rating = 1, author = "" }), "A3 Stone", { rating = 1, author = "|cFF40C7EB|r" }),
        "A4 Stone", { rating = 1, author = OTHER, personal = true }),
        settings = { MyCharacters = { [iwr.ME] = true, ["Go'el Alt"] = true } } })
      local p = plan("iwillremember")
      assert.same({ 4, 3, 0, 0, 0, 1, 0 }, tally(p))
    end)

    it("IWR-shared-3 MyCharacters is matched as Names keys a name: case, hyphen and colour do not matter", function()
      load({ iwr = iwr.note(iwr.note({}, "B1 Stone", { rating = 1, author = "|cFFC79C6Ethrall-DOOMHAMMER|r" }),
        "B2 Stone", { rating = 1, author = "Thrall Doomhammer" }), settings = mine() })
      assert.same({ 2, 2, 0, 0, 0, 0, 0 }, tally(plan("iwillremember")))
    end)

    it("IWR-shared-4 without MyCharacters, or with it false, every authored note is another player's", function()
      for _, settings in ipairs({ {}, { MyCharacters = { [iwr.ME] = false } }, { MyCharacters = 7 } }) do
        load({ iwr = iwr.note(iwr.note({}, "C1 Stone", { rating = 1, author = ME }), "C2 Stone", { rating = 1, author = "" }),
          settings = settings })
        assert.same({ 2, 1, 0, 0, 0, 1, 0 }, tally(plan("iwillremember")))
      end
      load({ iwr = iwr.note({}, "C1 Stone", { rating = 1, author = ME }) })
      assert.same({ 1, 0, 0, 0, 0, 1, 0 }, tally(plan("iwillremember")))
    end)
  end)

  describe("IWR-hostile", function()
    it("IWR-hostile-1 wrong types at every level: no error, each bad entry counted invalid, every secret vetted", function()
      local db = {
        ["Ok1 Stone"] = iwr.entry({ rating = 2, author = "" }),
        ["Mine Stone"] = iwr.entry({ rating = 2 }),          -- by iwr.ME, whose flag is unreadable
        ["Bad1 Stone"] = "x",
        ["Bad2 Stone"] = { "note", "2" },
        ["Bad3 Stone"] = { "note", 0 / 0 },
        ["Bad4 Stone"] = { "note", math.huge },
        ["Bad5 Stone"] = { "note", hidden("number") },
        ["Bad6 Stone"] = { "note", 1, nil, nil, nil, 42 },
        ["Bad7 Stone"] = { "note", 1, nil, nil, nil, hidden("string") },
        ["Bad8 Stone"] = { "note", 1, nil, nil, nil, ("A"):rep(129) },
        ["Bad9 Stone"] = hidden("string"),
        ["BadA Stone"] = { "note", -math.huge },
        [42] = iwr.entry({ rating = 1 }),
        [hidden("string")] = iwr.entry({ rating = 1 }),
        ["Ok2 Stone"] = { 7, -1 },
        ["Ok3 Stone"] = { hidden("string"), 1 },
      }
      load({ iwr = db, settings = { MyCharacters = { [hidden("string")] = true, [iwr.ME] = hidden("boolean") } } })
      local p = plan("iwillremember")
      assert.same({ 16, 3, 0, 0, 12, 1, 0 }, tally(p))
      assert.same({ "ok1 stone=positive:", "ok2 stone=negative:", "ok3 stone=positive:" }, listed(p))
      assertVetted()
      assertNoError()
    end)

    it("IWR-hostile-2 iWRDatabase, iWRSettings or iWRRulesetStores of the wrong type: nothing read, no error", function()
      for _, v in ipairs({ 42, "x", true, hidden("string") }) do
        load({ iwr = v, settings = v, stores = v })
        fake.addons.iWillRemember = true
        local rows, counts = read("iwillremember")
        assert.same({}, rows)
        assert.same({ shared = 0, ignored = 0, invalid = 0 }, counts)
        assert.same({ false, "0 notes found in iWillRemember" }, { ns.Import.Source.State("iwillremember") })
      end
      assertVetted()
      assertNoError()
    end)

    it("IWR-hostile-10 MyCharacters keyed by a number, a boolean or a table: those keys are no character, the rest read, no error", function()
      -- iWillRemember keys MyCharacters by the character's name (SharingScope.lua:47 settings
      -- table, EventHandler.lua:49-58 fills it); a hand-edited file can hold any key type.
      local db = iwr.note(iwr.note({}, "Mine Stone", { rating = 1, author = ME }), "Theirs Stone", { rating = 1, author = OTHER })
      load({ iwr = db, settings = { MyCharacters = { [42] = true, [-1.5] = true, [true] = true, [{}] = true,
        [iwr.ME] = true } } })
      local rows, counts = read("iwillremember")
      assert.same({ "mine stone" }, (function() local out = {}; for i, r in ipairs(rows) do out[i] = r.name:lower() end; return out end)())
      assert.same({ shared = 1, ignored = 0, invalid = 0 }, counts)
      assertNoError()
    end)

    for _, wrong in ipairs({ { "a number", 42 }, { "a string", "x" }, { "true", true } }) do
      it("IWR-hostile-11 iWRSettings is " .. wrong[1] .. " beside a readable iWRDatabase, as is a bucket's settings: the notes read, none is the player's own, no error", function()
        local function notes() return iwr.note(iwr.note({}, "Mine Stone", { rating = 1, author = ME }), "Free Stone", { rating = 1, author = "" }) end
        load({ iwr = notes(), settings = wrong[2] })
        local rows, counts = read("iwillremember")
        assert.same({ "Free Stone" }, (function() local out = {}; for i, r in ipairs(rows) do out[i] = r.name end; return out end)())
        assert.same({ shared = 1, ignored = 0, invalid = 0 }, counts)
        load({ iwr = {}, settings = {}, stores = { buckets = { r1 = { database = notes(), settings = wrong[2] } } } })
        rows, counts = read("iwillremember")
        assert.same({ 1, 1 }, { #rows, counts.shared })
        assertNoError()
      end)
    end

    it("IWR-hostile-12 iWRSettings is unreadable beside a readable iWRDatabase: the notes read, vetted, no error", function()
      local function notes() return iwr.note(iwr.note({}, "Mine Stone", { rating = 1, author = ME }), "Free Stone", { rating = 1, author = "" }) end
      load({ iwr = notes(), settings = hidden("string") })
      local rows, counts = read("iwillremember")
      assert.same({ 1, 1 }, { #rows, counts.shared })
      assertVetted()
      assertNoError()
    end)

    it("IWR-hostile-13 a bucket's settings is unreadable beside its readable database: the notes read, vetted, no error", function()
      local db = iwr.note(iwr.note({}, "Mine Stone", { rating = 1, author = ME }), "Free Stone", { rating = 1, author = "" })
      load({ iwr = {}, settings = {}, stores = { buckets = { r1 = { database = db, settings = hidden("table") } } } })
      local rows, counts = read("iwillremember")
      assert.same({ 1, 1 }, { #rows, counts.shared })
      assertVetted()
      assertNoError()
    end)

    it("IWR-hostile-3 100,000 entries: MAX_READS keys read in all, MyCharacters' first, within the budget", function()
      local db = {}
      for i = 1, 100000 do db[iwr.key("P" .. i .. " Stone")] = iwr.entry({ rating = 1 }) end
      load({ iwr = db, settings = mine() })
      local done, p = budget.within(function() return plan("iwillremember") end, 6e7)
      assert.is_true(done)
      assert.equals(19999, p.found)
      ns.Import.MAX_READS = 10
      assert.equals(9, plan("iwillremember").found)
      ns.Import.MAX_READS = 1
      assert.equals(0, plan("iwillremember").found)
    end)

    it("IWR-hostile-3b MyCharacters' keys are charged first: a flood of them leaves no read for the notes", function()
      local chars = {}
      for i = 1, 100 do chars["Alt" .. i .. " Stone"] = true end
      load({ iwr = iwr.note({}, "Lone Stone", { rating = 1 }), settings = { MyCharacters = chars } })
      ns.Import.MAX_READS = 50
      local real, keyed = ns.Names.Key, 0
      ns.Names.Key = function(...) keyed = keyed + 1; return real(...) end
      local rows, counts = read("iwillremember")
      ns.Names.Key = real
      assert.equals(50, keyed)
      assert.same({}, rows)
      assert.same({ shared = 0, ignored = 0, invalid = 0 }, counts)
    end)

    it("IWR-hostile-4 colour codes and 5,000-character notes: names and comments plain, at most 1000", function()
      load({ iwr = { ["|cffff0000Red Stone|r-Forever"] = iwr.entry({ rating = 1, note = "a |cff00ff00b|r " .. ("é"):rep(5000) }) },
        settings = mine() })
      local e = plan("iwillremember").toImport[1]
      assert.equals("red stone", e.key)
      assert.equals("Red Stone", e.name)
      assert.equals("a b " .. ("é"):rep(996), e.comment)
    end)

    it("IWR-hostile-5 a table that holds itself ends", function()
      local db = {}
      db["Loop Stone-Forever"] = db
      db["Ok Stone"] = iwr.entry({ rating = 1 })
      local settings = { MyCharacters = { [iwr.ME] = true } }
      settings.MyCharacters.self = settings.MyCharacters
      load({ iwr = db, settings = settings })
      local done, p = budget.within(function() return plan("iwillremember") end)
      assert.is_true(done)
      assert.same({ 2, 1, 0, 0, 1, 0, 0 }, tally(p))
      local stores = { buckets = {} }
      local loop = {}
      loop.database, loop.settings = loop, loop
      stores.buckets.self, stores.buckets.loop, stores.legacy = stores.buckets, loop, stores
      env.iWRRulesetStores = stores
      local done2, p2 = budget.within(function() return plan("iwillremember") end)
      assert.is_true(done2)
      assert.same({ 4, 1, 0, 0, 3, 0, 0 }, tally(p2))
    end)

    for _, case in ipairs({ { "raise", raising }, { "never return", looping } }) do
      it("IWR-hostile-6 metamethods that " .. case[1] .. " never run, and iWillRemember's data stay as they were", function()
        local db = iwr.note(iwr.note({}, "Mm1 Stone", { rating = 1, note = "x" }), "Mm2 Stone", { rating = -1, author = OTHER })
        db[iwr.key("Mm3 Stone")] = { [2] = 1 }   -- no note, no author: absent fields an index would ask for
        db[iwr.key("Mm4 Stone")] = { "no rating" } -- no rating
        local settings = { Other = 1 }          -- no MyCharacters
        local before = rawcopy({ db, settings })
        local mt = case[2]()
        trap(db, mt); trap(settings, mt)
        fired = false
        load({ iwr = db, settings = settings })
        local done, p = budget.within(function() return plan("iwillremember") end, 1e6)
        assert.is_true(done)
        assert.same({ 4, 1, 0, 0, 1, 2, 0 }, tally(p))
        local done2 = budget.within(function()
          ns.Import.Source.Start("iwillremember")
          click(last(), 1)
        end, 1e6)
        assert.is_true(done2)
        assert.equals(1, ns.Store.Count())
        assert.is_false(fired)
        assert.same(before, rawcopy({ db, settings }))
        assert.equals(mt, getmetatable(db))
        assertNoError()
      end)
    end
    it("IWR-hostile-7 iWRRulesetStores wrong at every level: the readable stores read, no error, every secret vetted", function()
      local stores = { buckets = {
          [42] = { database = iwr.note({}, "Num Stone", { rating = 1 }) },
          [hidden("string")] = { database = iwr.note({}, "Sec Stone", { rating = 1 }) },
          a = "x",
          b = { database = hidden("string"), settings = 7 },
          c = { database = iwr.note({}, "Good Stone", { rating = 1 }), settings = { MyCharacters = "x" } },
          d = hidden("string"),
          e = { database = iwr.note({}, "Moved Stone", { rating = 1 }) },
          f = { settings = {} },
        }, scopeMigrations = { e = hidden("string") }, legacyAssignedTo = hidden("string"),
        legacy = { database = iwr.note({}, "Legacy Stone", { rating = 1 }) } }
      load({ iwr = {}, settings = mine(), stores = stores })
      local p = plan("iwillremember")
      assert.same({ 1, 1, 0, 0, 0, 0, 0 }, tally(p))
      assert.same({ "good stone=positive:" }, listed(p))
      for _, v in ipairs({ { buckets = 7 }, { buckets = hidden("string"), legacy = hidden("string") }, { legacy = 7 } }) do
        env.iWRRulesetStores = v
        assert.same({ 0, 0, 0, 0, 0, 0, 0 }, tally(plan("iwillremember")))
      end
      assertVetted()
      assertNoError()
    end)

    for _, case in ipairs({ { "raise", raising }, { "never return", looping } }) do
      it("IWR-hostile-8 the stores' metamethods that " .. case[1] .. " never run, and the stores stay as they were", function()
        local live = iwr.note({}, "Live Stone", { rating = 1, author = "" })
        local empty = {}                                   -- no buckets, migrations or legacy
        local a = { buckets = { [iwr.NORMAL] = { database = iwr.note({}, "A1 Stone", { rating = 1, author = "" }) },
          [iwr.RPPVP] = { settings = {} } }, legacy = {} } -- no settings; no database; an empty legacy
        local b = { buckets = { [iwr.HARDCORE] = { database = iwr.note({}, "B1 Stone", { rating = -1, author = "" }),
          settings = {} } }, scopeMigrations = {} }       -- no MyCharacters; no migration for the key
        local before = rawcopy({ live, empty, a, b })
        local mt = case[2]()
        for _, t in ipairs({ live, empty, a, b }) do trap(t, mt) end
        fired = false
        load({ iwr = live, settings = {}, stores = empty })
        for _, stores in ipairs({ empty, a, b }) do
          env.iWRRulesetStores = stores
          local done, p = budget.within(function() return plan("iwillremember") end, 1e6)
          assert.is_true(done)
          assert.equals(stores == empty and 1 or 2, #p.toImport)
        end
        local done2 = budget.within(function()
          ns.Import.Source.Start("iwillremember")
          click(last(), 1)
        end, 1e6)
        assert.is_true(done2)
        assert.equals(2, ns.Store.Count())
        assert.is_false(fired)
        assert.same(before, rawcopy({ live, empty, a, b }))
        assertNoError()
      end)
    end
  end)

  describe("IWR-hostile (huge strings)", function()
    it("IWR-hostile-9 megabyte keys, notes, authors and character names, pipe runs included: linear time, each refused or cut", function()
      local mb = 1000000
      local db = {
        [("|"):rep(mb) .. "-Forever"] = iwr.entry({ rating = 1 }),
        [("|cx"):rep(mb / 4) .. "-Forever"] = iwr.entry({ rating = 1 }),
        ["Pipe Stone-Forever"] = iwr.entry({ rating = 1, note = ("|"):rep(mb) }),
        ["Long Stone-Forever"] = iwr.entry({ rating = -1, note = ("é"):rep(mb) }),
        ["Author Stone-Forever"] = iwr.entry({ rating = 1, author = ("|"):rep(mb) }),
        ["Coded Stone-Forever"] = iwr.entry({ rating = 1, author = ("|cffffffff"):rep(mb / 10) }),
      }
      local chars = { [iwr.ME] = true, [("|cffffffff"):rep(mb / 10)] = true, [("x"):rep(mb)] = true }
      load({ iwr = db, settings = { MyCharacters = chars } })
      local real, longest = ns.Names.Key, 0
      ns.Names.Key = function(name, ...)
        if type(name) == "string" then longest = math.max(longest, #name) end
        return real(name, ...)
      end
      local t = os.clock()
      local finished, rows, counts = budget.within(function() return read("iwillremember") end, 2000000)
      local seconds = os.clock() - t
      ns.Names.Key = real
      assert.is_true(finished, "Read ran out of its instruction budget") -- TASK-045: a regression fails fast
      assert.is_true(seconds < 1, "took " .. seconds .. " s") -- the C side's string work, which no budget counts
      assert.is_true(longest <= 128, "Names keyed " .. longest .. " bytes") -- no character's name is longer
      local p = ns.Import.Plan(rows, counts, ns.Store, client())
      assert.same({ 6, 2, 0, 0, 4, 0, 0 }, tally(p))
      assert.same({ "long stone=negative:" .. ("é"):rep(1000), "pipe stone=positive:" .. ("|"):rep(1000) }, listed(p))
      assertNoError()
    end)
  end)

  ---------------------------------------------------------------------------
  -- Global Ignore List
  ---------------------------------------------------------------------------
  local F = function(name) return name .. "-Forever(US)" end

  describe("GIL-fake", function()
    it("GIL-fake-1 ignore appends one index to the seven lists; note sorts by the lower-cased name", function()
      local db = gil.ignore(gil.ignore(gil.db(), "A-Forever(US)", "x"), "B-Forever(US)", nil, "npc")
      for _, list in ipairs({ "ignoreList", "factionList", "dateList", "notes", "expList", "typeList", "syncInfo" }) do
        assert.equals(2, #db[list])
      end
      assert.same({ "x", "", "player", "npc" }, { db.notes[1], db.notes[2], db.typeList[1], db.typeList[2] })
      gil.note(gil.note(db, "b-X", "", 1), "A-X", "", true)
      assert.same({ "A-X", "b-X", true, false },
        { db.playerNotes[1].name, db.playerNotes[2].name, db.playerNotes[1].kos, db.playerNotes[2].kos })
    end)
  end)

  describe("GIL-register", function()
    it("GIL-register-1 registers globalignorelist third, both clients, under its folder and label", function()
      load()
      local s, i = source("globalignorelist")
      assert.equals(3, i)
      assert.equals(tocAt("Core/Importers/iWillRemember.lua") + 1, tocAt("Core/Importers/GlobalIgnoreList.lua"))
      assert.same({ id = "globalignorelist", folder = "GlobalIgnoreList", label = "Global Ignore List",
        clients = { forever = true, retail = true } },
        { id = s.id, folder = s.folder, label = s.label, clients = s.clients })
    end)

    it("GIL-register-2 enabled on both clients while loaded; not loaded says so", function()
      for _, c in ipairs({ "forever", "retail" }) do
        load({ client = c, gil = gil.db() })
        assert.is_true(ns.Import.Source.List()[3].enabled)
        fake.addons.GlobalIgnoreList = false
        assert.equals(NOT_LOADED:format("Global Ignore List"), ns.Import.Source.List()[3].why)
      end
    end)
  end)

  describe("GIL-map", function()
    local function sample()
      local db = gil.db()
      gil.note(db, F("Garrosh Hellscream"), "Camps the flight master.", true)
      gil.note(db, F("Baine Bloodhoof"), "Good healer.", false)
      gil.ignore(db, F("Spam Bot"), "Gold seller")
      gil.ignore(db, F("Quiet Guy"))
      gil.ignore(db, "Tradeseller", "", "npc")
      gil.ignore(db, "Spamrealm", "server note", "server")
      return db
    end

    it("GIL-map-1 a kos note negative, another note neutral, an ignored player with a note negative", function()
      load({ gil = sample() })
      local p = plan("globalignorelist")
      assert.same({ "baine bloodhoof=neutral:Good healer.", "garrosh hellscream=negative:Camps the flight master.",
        "spam bot=negative:Gold seller" }, listed(p))
      assert.same({ 4, 3, 0, 0, 0, 0, 1 }, tally(p))
    end)

    it("GIL-map-2 the preview names the source and the ignored line; confirming saves source globalignorelist", function()
      load({ gil = sample() })
      ns.Import.Source.Start("globalignorelist")
      local l = lines(last())
      assert.equals("Found 4 notes in Global Ignore List.", l[1])
      assert.equals(muted("1 ignored player without a note will be skipped."), l[#l])
      click(last(), 1)
      assert.equals("globalignorelist", ns.Store.Get("spam bot").source)
    end)

    it("GIL-map-3 a second run imports 0", function()
      load({ gil = sample() })
      ns.Import.Source.Start("globalignorelist")
      click(last(), 1)
      local before = rawcopy(env.PlayerCodexDB)
      assert.same({ 4, 0, 3, 0, 0, 0, 1 }, tally(plan("globalignorelist")))
      ns.Import.Source.Start("globalignorelist")
      assert.equals("PLAYERCODEX_IMPORT_RESULT", last().which)
      assert.same(before, rawcopy(env.PlayerCodexDB))
    end)

    it("GIL-map-4 a player in both lists: the note first wins, the ignore entry is a duplicate", function()
      local db = gil.db()
      gil.note(db, F("Two Lists"), "From the notes.", false)
      gil.ignore(db, F("Two Lists"), "From the ignore list.")
      load({ gil = db })
      local p = plan("globalignorelist")
      assert.same({ "two lists=neutral:From the notes." }, listed(p))
      assert.equals(1, p.skippedDuplicates)
    end)

    it("GIL-map-6 the table read is the one GlobalIgnoreDB holds at the press (the addon may replace it)", function()
      load({ gil = gil.db() })
      env.GlobalIgnoreDB = sample()
      ns.Import.Source.Start("globalignorelist")
      assert.equals("Found 4 notes in Global Ignore List.", lines(last())[1])
    end)

    it("GIL-map-5 kos as Global Ignore List reads it: any value but nil and false", function()
      local db = gil.db()
      db.playerNotes = { { name = F("K1 Stone"), note = "", kos = 1 }, { name = F("K2 Stone"), note = "" },
        { name = F("K3 Stone"), kos = false } }
      load({ gil = db })
      assert.same({ "k1 stone=negative:", "k2 stone=neutral:", "k3 stone=neutral:" }, listed(plan("globalignorelist")))
    end)
  end)

  describe("GIL-names", function()
    it("GIL-names-1 Forever: the server is dropped, First Surname keys", function()
      local db = gil.db()
      gil.ignore(db, "Thrall Doomhammer-Forever(US)", "a")
      gil.ignore(db, "Jaina Proudmoore-Forever(EU)", "b")
      gil.ignore(db, "Rexxar-Forever(US)", "c")
      gil.note(db, "Anduin Wrynn-Old Realm Text", "d", false)
      load({ gil = db })
      local p = plan("globalignorelist")
      assert.same({ "anduin wrynn=neutral:d", "jaina proudmoore=negative:b", "rexxar=negative:c",
        "thrall doomhammer=negative:a" }, listed(p))
      for _, e in ipairs(p.toImport) do assert.equals(e.key == "rexxar", e.surnameless) end
    end)

    it("GIL-names-2 Retail: Name-Realm in any case or spacing keys alike; a realm-less name takes the player's", function()
      for _, name in ipairs({ "Thrall-Argentdawn", "thrall-argent dawn", "THRALL-ArgentDawn", "Thrall - Argent Dawn" }) do
        local db = gil.db()
        gil.ignore(db, name, "x")
        load({ client = "retail", gil = db })
        assert.same({ "thrall-argentdawn=negative:x" }, listed(plan("globalignorelist")))
      end
      local db = gil.db()
      gil.ignore(db, "Garrosh", "y")
      gil.ignore(db, "Baine-Kazzak", "z")
      load({ client = "retail", gil = db })
      assert.same({ "baine-kazzak=negative:z", "garrosh-argentdawn=negative:y" }, listed(plan("globalignorelist")))
    end)

    it("GIL-names-3 Forever without regional names: the server is still dropped, the player's realm is taken", function()
      local db = gil.db()
      gil.ignore(db, "Thrall-Forever(US)", "x")
      load({ gil = db, regional = false })
      assert.same({ "thrall-argentdawn=negative:x" }, listed(plan("globalignorelist")))
    end)
  end)

  describe("GIL-ignored", function()
    it("GIL-ignored-1 an ignored player without a note is counted ignored, not a row", function()
      local db = gil.db()
      gil.ignore(db, F("No Note"))
      gil.ignore(db, F("Blank Note"), "   ")
      gil.ignore(db, F("With Note"), "Rude.")
      load({ gil = db })
      local rows, counts = read("globalignorelist")
      assert.equals(1, #rows)
      assert.same({ shared = 0, ignored = 2, invalid = 0 }, counts)
    end)

    it("GIL-ignored-2 a non-player ignore entry is no row and no count; a missing type is a player", function()
      local db = gil.db()
      gil.ignore(db, "Gamon", "an npc", "npc")
      gil.ignore(db, "Spamrealm", "a server", "server")
      gil.ignore(db, F("Untyped Stone"), "typed nil")
      db.typeList[3] = nil
      load({ gil = db })
      local p = plan("globalignorelist")
      assert.same({ "untyped stone=negative:typed nil" }, listed(p))
      assert.same({ 1, 1, 0, 0, 0, 0, 0 }, tally(p))
    end)
  end)

  describe("GIL-hostile", function()
    it("GIL-hostile-1 wrong types at every level: no error, each bad entry counted invalid, every secret vetted", function()
      local db = gil.db()
      db.playerNotes = { { name = F("Ok1 Stone"), note = 7, kos = true }, "x", hidden("string"), { name = 5 },
        { name = hidden("string") }, { name = F("Bad Kos"), kos = hidden("boolean") },
        { name = F("Ok2 Stone"), note = hidden("string") } }
      gil.ignore(db, F("Ok3 Stone"), "fine")
      gil.ignore(db, 42, "named by a number")
      gil.ignore(db, F("Secret Note"), hidden("string"))
      gil.ignore(db, F("Secret Type"), "x")
      db.typeList[4] = hidden("string")
      gil.ignore(db, F("Number Note"), 12)
      gil.ignore(db, hidden("string"), "x")
      gil.ignore(db, F("After Stone"), "still read")
      load({ gil = db })
      local p = plan("globalignorelist")
      assert.same({ "after stone=negative:still read", "ok1 stone=negative:", "ok2 stone=neutral:",
        "ok3 stone=negative:fine" }, listed(p))
      assert.same({ 14, 4, 0, 0, 9, 0, 1 }, tally(p))
      assertVetted()
      assertNoError()
    end)

    it("GIL-hostile-2 GlobalIgnoreDB or its lists of the wrong type: nothing read, no error", function()
      for _, v in ipairs({ 42, "x", hidden("string") }) do
        load({ gil = v })
        assert.same({ 0, 0, 0, 0, 0, 0, 0 }, tally(plan("globalignorelist")))
        load({ gil = { playerNotes = v, ignoreList = v, notes = v, typeList = v } })
        assert.same({ 0, 0, 0, 0, 0, 0, 0 }, tally(plan("globalignorelist")))
      end
      assertVetted()
      assertNoError()
    end)

    it("GIL-hostile-3 parallel lists of different lengths: a missing note is none, a missing type a player", function()
      local db = gil.db()
      for i = 1, 4 do gil.ignore(db, F("L" .. i .. " Stone"), "n" .. i) end
      db.notes[3], db.notes[4] = nil, nil
      db.typeList[2], db.typeList[3], db.typeList[4] = nil, nil, nil
      db.notes[9] = "beyond the list"
      load({ gil = db })
      local p = plan("globalignorelist")
      assert.same({ "l1 stone=negative:n1", "l2 stone=negative:n2" }, listed(p))
      assert.same({ 4, 2, 0, 0, 0, 0, 2 }, tally(p))
    end)

    it("GIL-hostile-4 100,000 ignored players: MAX_READS entries in all, the notes first, within the budget", function()
      local db = gil.db()
      for i = 1, 5 do gil.note(db, F("N" .. i .. " Stone"), "", false) end
      for i = 1, 100000 do db.ignoreList[i] = F("I" .. i .. " Stone") end
      load({ gil = db })
      local done, p = budget.within(function() return plan("globalignorelist") end, 4e7)
      assert.is_true(done)
      assert.same({ 20000, 5, 0, 0, 0, 0, 19995 }, tally(p))
      ns.Import.MAX_READS = 7
      assert.same({ 7, 5, 0, 0, 0, 0, 2 }, tally(plan("globalignorelist")))
      ns.Import.MAX_READS = 5
      assert.same({ 5, 5, 0, 0, 0, 0, 0 }, tally(plan("globalignorelist")))
      ns.Import.MAX_READS = 3
      assert.same({ 3, 3, 0, 0, 0, 0, 0 }, tally(plan("globalignorelist")))
    end)

    it("GIL-hostile-5 colour codes and 5,000-character notes: names and comments plain, at most 1000", function()
      local db = gil.db()
      gil.ignore(db, "|cffff0000Red Stone|r-Forever(US)", "a |cff00ff00b|r " .. ("é"):rep(5000))
      load({ gil = db })
      local e = plan("globalignorelist").toImport[1]
      assert.same({ "red stone", "Red Stone", "a b " .. ("é"):rep(996) }, { e.key, e.name, e.comment })
    end)

    it("GIL-hostile-6 a list that holds itself ends", function()
      local db = gil.db()
      db.playerNotes[1] = db.playerNotes
      db.ignoreList[1] = db.ignoreList
      load({ gil = db })
      local done, p = budget.within(function() return plan("globalignorelist") end)
      assert.is_true(done)
      assert.same({ 2, 0, 0, 0, 2, 0, 0 }, tally(p))
    end)

    for _, case in ipairs({ { "raise", raising }, { "never return", looping } }) do
      it("GIL-hostile-7 metamethods that " .. case[1] .. " never run, and Global Ignore List's data stay as they were", function()
        local db = gil.db()
        gil.note(db, F("Mm1 Stone"), "x", true)
        db.playerNotes[2] = { name = F("Mm2 Stone") } -- no note, no kos
        db.playerNotes[3] = { note = "nameless" }     -- no name
        gil.ignore(db, F("Mm3 Stone"), "y")
        gil.ignore(db, F("Mm4 Stone"))
        db.notes[2], db.typeList[2] = nil, nil      -- shorter parallel lists
        local bare = { ignoreList = { F("Solo Stone") } } -- no playerNotes, notes or typeList
        local notesOnly = { playerNotes = { { name = F("Np Stone"), note = "z", kos = false } } } -- no ignoreList
        local before = rawcopy({ db, bare, notesOnly })
        local mt = case[2]()
        trap(db, mt); trap(bare, mt); trap(notesOnly, mt)
        fired = false
        load({ gil = notesOnly })
        local doneN, pN = budget.within(function() return plan("globalignorelist") end, 1e6)
        assert.is_true(doneN)
        assert.same({ 1, 1, 0, 0, 0, 0, 0 }, tally(pN))
        load({ gil = bare })
        local done0, p0 = budget.within(function() return plan("globalignorelist") end, 1e6)
        assert.is_true(done0)
        assert.same({ 1, 0, 0, 0, 0, 0, 1 }, tally(p0))
        load({ gil = db })
        local done, p = budget.within(function() return plan("globalignorelist") end, 1e6)
        assert.is_true(done)
        assert.same({ 5, 3, 0, 0, 1, 0, 1 }, tally(p))
        local done2 = budget.within(function()
          ns.Import.Source.Start("globalignorelist")
          click(last(), 1)
        end, 1e6)
        assert.is_true(done2)
        assert.equals(3, ns.Store.Count())
        assert.is_false(fired)
        assert.same(before, rawcopy({ db, bare, notesOnly }))
        assert.equals(mt, getmetatable(db.playerNotes))
        assertNoError()
      end)
    end

    it("GIL-hostile-8 megabyte names and notes, pipe runs included: linear time, each refused or cut", function()
      local mb = 1000000
      for _, c in ipairs({ "forever", "retail" }) do
        -- each client's name form: Forever "First Surname-Forever(US)", Retail "Name-Realm"
        local function who(name) return c == "forever" and F(name) or name:gsub(" ", "") .. "-Argentdawn" end
        local db = gil.db()
        gil.note(db, who(("|"):rep(mb)), "a", true)
        gil.note(db, who("Long Stone"), ("é"):rep(mb), false)
        gil.ignore(db, ("-"):rep(mb), "dashes")
        gil.ignore(db, ("|cx"):rep(mb / 4), "coded")
        gil.ignore(db, who("Pipe Stone"), ("|"):rep(mb))
        gil.ignore(db, who("Blank Stone"), (" "):rep(mb))
        load({ client = c, gil = db })
        local t = os.clock()
        local finished, p = budget.within(function() return plan("globalignorelist") end, 2000000)
        local seconds = os.clock() - t
        assert.is_true(finished, c .. ": Read and Plan ran out of their instruction budget") -- TASK-045: fails fast
        assert.is_true(seconds < 1, c .. " took " .. seconds .. " s") -- the C side's string work, which no budget counts
        local key = c == "forever" and { "long stone", "pipe stone" } or { "longstone-argentdawn", "pipestone-argentdawn" }
        assert.same({ key[1] .. "=neutral:" .. ("é"):rep(1000), key[2] .. "=negative:" .. ("|"):rep(1000) }, listed(p))
        assert.same({ 6, 2, 0, 0, 3, 0, 1 }, tally(p), c)
      end
      assertNoError()
    end)
  end)
end)

-- TASK-042: Blacklist Warden (BLW-*) and Personal Player Notes (PPN-*), plus their registry
-- entries (IR-list). Loads the core, Import, every source the TOC lists and Dialogs.
describe("Blacklist Warden and Personal Player Notes sources (TASK-042)", function()
  local budget = require("spec.helpers.budget")
  local secret = require("spec.helpers.secret")
  local ui = require("spec.helpers.ui")
  local blw = require("spec.helpers.importers.blacklistwarden")
  local ppn = require("spec.helpers.importers.personalplayernotes")

  local FILES = ui.filesBefore("Core/Init.lua")
  FILES[#FILES + 1] = "Core/Init.lua"
  for _, f in ipairs(ui.FILES) do
    if f == "Core/Import.lua" or f:find("^Core/Importers/") then FILES[#FILES + 1] = f end
  end
  FILES[#FILES + 1] = "UI/Dialogs.lua"
  for _, f in ipairs(previewHelper.FILES) do FILES[#FILES + 1] = f end
  local NOW = 1764000000
  local NOT_LOADED = "%s isn't loaded. Enable it in the AddOns list, type /reload, then import."
  local PAUSED = "Paused while Blizzard restricts addons. Back when it ends."

  local ns, env, fake

  -- opts: client ("retail"), blw / ppn (the globals; nil: not loaded), notes (the codex),
  -- login (false: before PLAYER_LOGIN, the player's realm unknown), regional (false: Forever
  -- without regional names, Names' realm form, as PL13: RegionalUniqueNamesEnabled answers
  -- false before the addon loads).
  local function load(opts)
    opts = opts or {}
    local c = opts.client or "retail"
    ns, env, fake = ui.load({ client = c, files = FILES, login = opts.login ~= false and opts.regional == nil,
      db = { version = 1, client = c, notes = opts.notes or {} },
      globals = { BlacklistWardenDB = opts.blw, PersonalPlayerNotesDB = opts.ppn, time = function() return NOW end } })
    if opts.regional ~= nil then
      fake.regionalNames = opts.regional
      fake.fire("ADDON_LOADED", "PlayerCodex", false)
      fake.fire("PLAYER_LOGIN")
    end
    fake.addons.BlacklistWarden = opts.blw ~= nil
    fake.addons.PersonalPlayerNotes = opts.ppn ~= nil
  end
  local function source(id)
    for _, s in ipairs(ns.Import.SOURCES) do
      if s.id == id then return s end
    end
  end
  -- The client argument as Import builds it (clientOf: Client.UsesSurnames(), asked each time).
  local function client() return { id = fake.client, surnames = ns.Client.UsesSurnames() } end
  -- The source's Read called directly: an error fails the case.
  local function read(id) return source(id).Read(client()) end
  local function plan(id)
    local rows, tally = read(id)
    return ns.Import.Plan(rows, tally, ns.Store, client())
  end
  -- A plan's imports as "key=status:comment".
  local function listed(p)
    local out = {}
    for _, e in ipairs(p.toImport) do out[#out + 1] = e.key .. "=" .. e.status .. ":" .. e.comment end
    return out
  end
  local function names(rows)
    local out = {}
    for i, r in ipairs(rows) do out[i] = r.name end
    return out
  end
  local function last() return previewHelper.last(env, fake) end
  local function click(p, i) previewHelper.click(fake, p, i) end
  local function assertNoError()
    assert.same({}, ns.Guard.Errors())
    assert.same({}, env.errors)
  end
  local function lock()
    fake.changeRestriction(env.Enum.AddOnRestrictionType.PvPMatch, true)
    fake.flush()
  end
  -- Every table in v (keys and values, once each) gets __index, __newindex and __pairs that
  -- count a trip, then raise ("raise") or never return ("loop"). Returns v and the trips.
  local function trap(v, how)
    local trips = { n = 0 }
    local function trip()
      trips.n = trips.n + 1
      if how == "loop" then while true do end end
      error("metamethod ran", 2)
    end
    local mt = { __index = trip, __newindex = trip, __pairs = trip }
    local seen = {}
    local function wrap(t)
      if type(t) ~= "table" or seen[t] then return end
      seen[t] = true
      for k, x in next, t do wrap(k); wrap(x) end
      setmetatable(t, mt)
    end
    wrap(v)
    return v, trips
  end
  -- A copy and a comparison that read with next and rawget only (no metamethod runs).
  local function rawcopy(v, seen)
    if type(v) ~= "table" then return v end
    seen = seen or {}
    if seen[v] then return seen[v] end
    local out = {}
    seen[v] = out
    for k, x in next, v do rawset(out, rawcopy(k, seen), rawcopy(x, seen)) end
    return out
  end
  local function rawsame(a, b)
    if type(a) ~= "table" or type(b) ~= "table" then return rawequal(a, b) end
    for k, x in next, a do
      if not rawsame(x, rawget(b, k)) then return false end
    end
    for k in next, b do
      if rawget(a, k) == nil then return false end
    end
    return true
  end
  -- Read, then Start and Import: the saved table is deep-equal before and after each, and
  -- no trap fired.
  local function unchanged(id, global, sv)
    local before = rawcopy(sv)
    local rows = read(id)
    assert.is_true(#rows > 0)
    assert.is_true(rawsame(before, env[global]))
    ns.Import.Source.Start(id)
    click(last(), 1)
    assert.is_true(ns.Store.Count() > 0)
    assert.is_true(rawsame(before, env[global]))
  end

  describe("IR-list: the two sources in the registry", function()
    it("IR-list-B1 registers Blacklist Warden and Personal Player Notes, in that order, last", function()
      load()
      local ids = {}
      for i, s in ipairs(ns.Import.SOURCES) do ids[i] = s.id end
      assert.same({ "blacklistwarden", "personalplayernotes" }, { ids[#ids - 1], ids[#ids] })
      local b, p = source("blacklistwarden"), source("personalplayernotes")
      assert.same({ "blacklistwarden", "BlacklistWarden", "Blacklist Warden", { forever = true, retail = true } },
        { b.id, b.folder, b.label, b.clients })
      assert.same({ "personalplayernotes", "PersonalPlayerNotes", "Personal Player Notes", { forever = true, retail = true } },
        { p.id, p.folder, p.label, p.clients })
      assert.equals("function", type(b.Read))
      assert.equals("function", type(p.Read))
    end)

    for _, c in ipairs({ "retail", "forever" }) do
      it("IR-list-B2 " .. c .. ": each is enabled while its addon is loaded, else names it in the reload hint", function()
        load({ client = c, blw = blw.retail() })
        local by = {}
        for _, e in ipairs(ns.Import.Source.List()) do by[e.id] = e end
        assert.same({ id = "blacklistwarden", label = "Blacklist Warden", enabled = true }, by.blacklistwarden)
        assert.same({ id = "personalplayernotes", label = "Personal Player Notes", enabled = false,
          why = NOT_LOADED:format("Personal Player Notes") }, by.personalplayernotes)
      end)
    end

    it("IR-list-B3 locked: both disabled with the paused reason, and neither is read", function()
      load({ blw = blw.retail(), ppn = ppn.retail() })
      local b, p = ui.spy(source("blacklistwarden"), "Read"), ui.spy(source("personalplayernotes"), "Read")
      lock()
      for _, e in ipairs(ns.Import.Source.List()) do assert.same(PAUSED, e.why) end
      assert.is_false(ns.Import.Source.State("blacklistwarden"))
      ns.Import.Source.Start("personalplayernotes")
      assert.same({ 0, 0 }, { b.n, p.n })
      assert.is_nil(last())
    end)
  end)

  describe("BLW-map: every player negative, the comment reason: notes (IMP-021)", function()
    it("BLW-map-1 each entry is a negative row: both parts, the reason alone, the notes alone, none; the catch-all \"All\" is no reason", function()
      load({ blw = blw.retail() })
      local rows, tally = read("blacklistwarden")
      assert.same({ shared = 0, ignored = 0, invalid = 0 }, tally)
      assert.same({
        { name = "Anduin", second = "Silvermoon", status = "negative", comment = "" },
        { name = "Garrosh", second = "Kazzak", status = "negative", comment = "Quitter" },
        { name = "Jaina", second = "Proudmoore", status = "negative", comment = "Left before the last boss." },
        { name = "Sylvanas", second = "Draenor", status = "negative", comment = "Spams trade chat." },
        { name = "Thrall", second = "Argent Dawn", status = "negative", comment = "Toxic: Ninja-looted the chest." },
      }, rows)
    end)

    it("BLW-map-2 the parts are trimmed: blank parts count as empty; \"All\" in either locale is no reason", function()
      load({ blw = blw.db({
        blw.entry("Aerin", "Kazzak", "  Toxic \n", "  "),
        blw.entry("Broll", "Kazzak", " ", " left at the boss\n"),
        blw.entry("Cairne", "Kazzak", "\t", ""),
        blw.entry("Drek", "Kazzak", " Quitter ", " twice "),
        blw.entry("Eitrigg", "Kazzak", "全部", "rolled need"),
        blw.entry("Fandral", "Kazzak", " All ", ""),
        blw.entry("Gul", "Kazzak", "All in", "x"),
        blw.entry("Hal", "Kazzak", "Other", "All"),
      }) })
      local p = plan("blacklistwarden")
      assert.same({ "aerin-kazzak=negative:Toxic", "broll-kazzak=negative:left at the boss",
        "cairne-kazzak=negative:", "drek-kazzak=negative:Quitter: twice", "eitrigg-kazzak=negative:rolled need",
        "fandral-kazzak=negative:", "gul-kazzak=negative:All in: x", "hal-kazzak=negative:Other: All" }, listed(p))
    end)

    it("BLW-map-3 Import saves each as negative, with Blacklist Warden as its source; a second run imports 0", function()
      load({ blw = blw.retail() })
      ns.Import.Source.Start("blacklistwarden")
      local preview = last()
      assert.equals("PLAYERCODEX_IMPORT", preview.which)
      assert.equals("Found 5 notes in Blacklist Warden.", preview.text:match("^[^\n]*"))
      click(preview, 1)
      assert.equals(5, ns.Store.Count())
      assert.same({ name = "Thrall-ArgentDawn", status = "negative", comment = "Toxic: Ninja-looted the chest.",
        created = NOW, updated = NOW, source = "blacklistwarden" }, ns.Store.Get("thrall-argentdawn"))
      local again = plan("blacklistwarden")
      assert.same({ 5, 0, 5 }, { again.found, #again.toImport, again.skippedExisting })
      ns.Import.Source.Start("blacklistwarden")
      assert.equals("PLAYERCODEX_IMPORT_RESULT", last().which)
      assert.equals(5, ns.Store.Count())
      assertNoError()
    end)
  end)

  describe("BLW-names: name with its server or surname, keyed as the client keys it (IMP-025)", function()
    it("BLW-names-1 Forever: First Surname from name and surname; no surname keeps its own key, marked", function()
      load({ client = "forever", blw = blw.forever() })
      assert.same({
        { key = "arthas menethil", name = "Arthas Menethil", status = "negative", comment = "Bad player: Pulled the whole room.", surnameless = false },
        { key = "jaina", name = "Jaina", status = "negative", comment = "AFKer", surnameless = true },
      }, plan("blacklistwarden").toImport)
    end)

    it("BLW-names-2 Retail: Name-Realm from name and server, the realm in any case or spacing", function()
      load({ blw = blw.db({
        blw.entry("Thrall", "Argent Dawn", "Toxic", "first"),
        blw.entry("Thrall", "ARGENTDAWN", "Toxic", "second"),
        blw.entry("Thrall", "argent dawn ", "Toxic", "third"),
      }) })
      local p = plan("blacklistwarden")
      -- keys "thrall-argent dawn" < "thrall-argent dawn " < "thrall-argentdawn": the first wins
      assert.same({ "thrall-argentdawn=negative:Toxic: first" }, listed(p))
      assert.equals("Thrall-ArgentDawn", p.toImport[1].name)
      assert.equals(2, p.skippedDuplicates)
    end)

    it("BLW-names-3 Retail: an entry without a server, or with an empty one, is on the player's realm", function()
      load({ blw = blw.db({ blw.entry("Garrosh", nil, "Toxic", ""), blw.entry("Varian", "", "Quitter", "") }) })
      local p = plan("blacklistwarden")
      assert.same({ "garrosh-argentdawn=negative:Toxic", "varian-argentdawn=negative:Quitter" }, listed(p))
      assert.same({ "Garrosh-ArgentDawn", "Varian-ArgentDawn" }, { p.toImport[1].name, p.toImport[2].name })
    end)

    it("BLW-names-4 the entry's own name and server count, not the addon's key", function()
      local db = blw.db({})
      db.global.blacklistedPlayers["somebody-else"] = blw.entry("Rexxar", "Kazzak", "Toxic", "")
      load({ blw = db })
      assert.same({ "rexxar-kazzak=negative:Toxic" }, listed(plan("blacklistwarden")))
    end)

    it("BLW-names-5 rows come in the addon's key order, whatever the table's order", function()
      local list = {}
      for _, n in ipairs({ "Hamuul", "Zul", "Baine", "Malfurion", "Aerin", "Tyrande", "Cairne", "Oxxein" }) do
        list[#list + 1] = blw.entry(n, "Kazzak", "Toxic", "")
      end
      load({ blw = blw.db(list) })
      assert.same({ "Aerin", "Baine", "Cairne", "Hamuul", "Malfurion", "Oxxein", "Tyrande", "Zul" }, names(read("blacklistwarden")))
    end)

    it("BLW-names-6 Forever without regional names, through Start: the server is the realm, an empty one the player's (IMP-025)", function()
      load({ client = "forever", regional = false, blw = blw.forever() })
      assert.is_false(ns.Client.UsesSurnames())
      ns.Import.Source.Start("blacklistwarden")
      click(last(), 1)
      assert.equals(2, ns.Store.Count())
      assert.equals("Arthas-Menethil", ns.Store.Get("arthas-menethil").name)
      assert.equals("negative", ns.Store.Get("arthas-menethil").status)
      assert.equals("Jaina-ArgentDawn", ns.Store.Get("jaina-argentdawn").name)
      assert.is_nil(ns.Store.Get("jaina"))
      assertNoError()
    end)
  end)

  describe("BLW-hostile: malformed data is bounded, counted and never an error (IMP-012, IMP-029)", function()
    it("BLW-hostile-1 wrong types at every level: no rows, or each bad entry counted invalid", function()
      for _, db in ipairs({ 42, "x", true, {}, { global = 42 }, { global = {} }, { global = { blacklistedPlayers = "x" } },
        { profiles = {}, profileKeys = {} } }) do
        load({ blw = db })
        local rows, tally = read("blacklistwarden")
        assert.same({ {}, 0 }, { rows, tally.invalid })
      end
      local players = {
        a = 42, b = "x", c = true, d = {}, e = { name = 5 }, f = { name = {} },
        g = blw.entry("Gul", 5, "Toxic", ""), h = blw.entry("Hal", "Kazzak", {}, ""), i = blw.entry("Ion", "Kazzak", "Toxic", 7),
        z = blw.entry("Zed", "Kazzak", "Toxic", ""),
      }
      players[7] = blw.entry("Num", "Kazzak", "Toxic", "")
      players[true] = blw.entry("Tru", "Kazzak", "Toxic", "") -- a key neither number nor string: read last
      load({ blw = { global = { blacklistedPlayers = players } } })
      local rows, tally = read("blacklistwarden")
      assert.same({ "Num", "Zed", "Tru" }, names(rows))
      assert.equals(9, tally.invalid)
      assert.same({ 12, 3, 9 }, (function(p) return { p.found, #p.toImport, p.skippedInvalid } end)(plan("blacklistwarden")))
      assertNoError()
    end)

    it("BLW-hostile-2 secret values at every level are vetted and skip what holds them", function()
      local s = {}
      for i = 1, 9 do s[i] = secret.new(i <= 4 and "table" or (i % 3 == 0 and "number" or "string")) end
      for i, db in ipairs({ s[1], { global = s[2] }, { global = { blacklistedPlayers = s[3] } } }) do
        load({ blw = db })
        local rows, tally = read("blacklistwarden")
        assert.same({ 0, 0 }, { #rows, tally.invalid })
        assert.is_true(fake.secretCalls.vetted(s[i]))
      end
      local players = { a = s[4], b = blw.entry(s[5], "Kazzak", "Toxic", ""), c = blw.entry("Cel", s[6], "Toxic", ""),
        d = blw.entry("Dar", "Kazzak", s[7], ""), e = blw.entry("Eli", "Kazzak", "Toxic", s[8]),
        z = blw.entry("Zed", "Kazzak", "Toxic", "") }
      players[s[9]] = blw.entry("Key", "Kazzak", "Toxic", "")
      load({ blw = { global = { blacklistedPlayers = players } } })
      local rows, tally = read("blacklistwarden")
      assert.same({ "Zed" }, names(rows))
      assert.equals(6, tally.invalid)
      for i = 4, 9 do assert.is_true(fake.secretCalls.vetted(s[i])) end
      assertNoError()
    end)

    it("BLW-hostile-3 a table that holds itself ends", function()
      local players = { z = blw.entry("Zed", "Kazzak", "Toxic", "") }
      players.loop = players
      local global = { blacklistedPlayers = players }
      load({ blw = { global = global } })
      local done, rows, tally = budget.within(function() return read("blacklistwarden") end)
      assert.is_true(done)
      assert.same({ { "Zed" }, 1 }, { names(rows), tally.invalid })
      global.blacklistedPlayers = global
      local done2, rows2, tally2 = budget.within(function() return read("blacklistwarden") end)
      assert.is_true(done2)
      assert.same({ 0, 1 }, { #rows2, tally2.invalid })
      assertNoError()
    end)

    it("BLW-hostile-4 100,000 entries: MAX_READS of them within the budget", function()
      local players = {}
      for i = 1, 100000 do players["p" .. i .. "-kazzak"] = blw.entry("P" .. i, "Kazzak", "Toxic", "") end
      load({ blw = { global = { blacklistedPlayers = players } } })
      local done, p = budget.within(function() return plan("blacklistwarden") end, 6e7)
      assert.is_true(done)
      assert.same({ 20000, 20000 }, { p.found, #p.toImport })
    end)

    it("BLW-hostile-5 the limit counts every key, read at each call: 100 entries read 100, 101 read 100", function()
      local function many(n)
        local list = {}
        for i = 1, n do list[i] = blw.entry(("P%03d"):format(i), "Kazzak", "Toxic", "") end
        return blw.db(list)
      end
      load({ blw = many(100) })
      ns.Import.MAX_READS = 100
      assert.equals(100, #read("blacklistwarden"))
      env.BlacklistWardenDB = many(101)
      local rows = read("blacklistwarden")
      assert.equals(100, #rows)
      ns.Import.MAX_READS = 3
      assert.equals(3, #read("blacklistwarden"))
    end)

    it("BLW-hostile-6 colour codes leave names and comments; a 5,000-character reason is cut to 1000", function()
      load({ blw = blw.db({ blw.entry("|cffff0000Thrall|r", "Kazzak", "|cff00ff00Toxic|r", ("é"):rep(5000)) }) })
      local e = plan("blacklistwarden").toImport[1]
      assert.same({ "thrall-kazzak", "Thrall-Kazzak" }, { e.key, e.name })
      assert.equals("Toxic: " .. ("é"):rep(993), e.comment)
      env.BlacklistWardenDB = blw.db({ blw.entry("Aerin", "Kazzak", ("x"):rep(5000), "") })
      assert.equals(1000, #plan("blacklistwarden").toImport[1].comment)
      -- a 5,000-byte name, and runs of 30,001 pipes in a name and in the notes: bounded,
      -- the name invalid (too long), the pipes' row imported with its text
      local pipes = ("|"):rep(30001)
      env.BlacklistWardenDB = blw.db({ blw.entry(("N"):rep(5000), "Kazzak", "Toxic", ""),
        blw.entry(pipes .. "cffff0000Pip", "Kazzak", "Toxic", ""), blw.entry("Rho", "Kazzak", "Toxic", pipes .. "r") })
      local done, p = budget.within(function() return plan("blacklistwarden") end, 1e7)
      assert.is_true(done)
      assert.same({ 3, 1, 2 }, { p.found, #p.toImport, p.skippedInvalid })
      assert.equals("rho-kazzak", p.toImport[1].key)
      assert.equals(1000, #p.toImport[1].comment)
      assertNoError()
    end)

    for _, how in ipairs({ "raise", "loop" }) do
      it("BLW-hostile-7 metamethods that " .. how .. ": none runs at any field the reader looks up, the rows are the same", function()
        -- Each field the reader looks up is missing from some trapped table, so a plain index
        -- there would run __index: global, blacklistedPlayers, an entry's name, server, reason
        -- (Sylvanas) and notes.
        local plain = blw.retail()
        local players = plain.global.blacklistedPlayers
        players["no-notes"] = { name = "Nonotes", server = "Kazzak", reason = "Toxic" }
        players["no-server"] = { name = "Noserver", reason = "Toxic", notes = "n" }
        players["no-name"] = { server = "Kazzak", reason = "Toxic", notes = "x" }
        load({ blw = plain })
        local want, wantTally = read("blacklistwarden")
        assert.same({ 7, 1 }, { #want, wantTally.invalid })
        local db, trips = trap(rawcopy(plain), how)
        env.BlacklistWardenDB = db
        local done, rows, tally = budget.within(function() return read("blacklistwarden") end)
        assert.is_true(done)
        assert.same(want, rows)
        assert.same(wantTally, tally)
        for _, empty in ipairs({ { profiles = {}, profileKeys = {} }, { global = { dataCleanupV1 = true } } }) do
          env.BlacklistWardenDB = trap(empty, how)
          local done2, none, tally2 = budget.within(function() return read("blacklistwarden") end)
          assert.is_true(done2)
          assert.same({ {}, 0 }, { none, tally2.invalid })
        end
        assert.equals(0, trips.n)
        assertNoError()
      end)
    end

    it("BLW-hostile-8 the saved table is deep-equal before and after Read and Import, and its write trap never fires", function()
      local db, trips = trap(blw.retail(), "raise")
      load({ blw = db })
      unchanged("blacklistwarden", "BlacklistWardenDB", db)
      assert.equals(0, trips.n)
      assertNoError()
    end)
  end)

  describe("PPN-map: every listed player neutral, the comment label: description (IMP-022)", function()
    it("PPN-map-1 each player is a neutral row: label and description, the label alone, the description alone", function()
      load({ ppn = ppn.retail() })
      local rows, tally = read("personalplayernotes")
      assert.same({
        { name = "Thrall", second = "ArgentDawn", status = "neutral", comment = "Tank: Alt view" },
        { name = "Thrall", second = "Argent Dawn", status = "neutral", comment = "Healer: Great heals in Mythic+" },
        { name = "Garrosh", second = "Kazzak", status = "neutral", comment = "Ninja: Rolled need on everything" },
        { name = "Sylvanas", second = "Draenor", status = "neutral", comment = "Met in Stormwind" },
        { name = "Jaina", second = "Proudmoore", status = "neutral", comment = "Healer" },
      }, rows)
      assert.same({ shared = 0, ignored = 0, invalid = 0 }, tally) -- Default's example: dropped, not counted
    end)

    it("PPN-map-2 the built-in reason 1 gives no label, nor does a reason that is missing or has no text; parts are trimmed", function()
      load({ ppn = ppn.db({ Default = ppn.running({
        reasons = { [2] = ppn.reason(2, "  Healer "), [3] = ppn.reason(3, 7), [4] = 9 },
        listedPlayers = {
          [2] = ppn.player(2, "Aerin", "Kazzak", 1, "x"), [3] = ppn.player(3, "Broll", "Kazzak", 2, " \n"),
          [4] = ppn.player(4, "Cairne", "Kazzak", 3, "c"), [5] = ppn.player(5, "Drek", "Kazzak", 4, "d"),
          [6] = ppn.player(6, "Eitrigg", "Kazzak", 99, ""), [7] = { name = "Fandral", realm = "Kazzak" },
        },
      }) }) })
      assert.same({ "aerin-kazzak=neutral:x", "broll-kazzak=neutral:Healer", "cairne-kazzak=neutral:c", "drek-kazzak=neutral:d",
        "eitrigg-kazzak=neutral:", "fandral-kazzak=neutral:" }, listed(plan("personalplayernotes")))
    end)

    it("PPN-map-3 the default example is dropped without a count, in either locale, even edited; a real Example of another realm is not", function()
      for _, locale in ipairs({ "enUS", "zhCN" }) do
        load({ ppn = ppn.db({ Default = ppn.running({}, locale) }) })
        local rows, tally = read("personalplayernotes")
        assert.same({ 0, 0 }, { #rows, tally.invalid })
        assert.equals(0, plan("personalplayernotes").found)
      end
      local t = ppn.TEXT.zhCN
      load({ ppn = ppn.db({ Default = { listedPlayers = {
        ppn.player(1, "Example", "Silvermoon", 2, "edited"), ppn.player(2, t.name, t.realm, 1, ""),
        ppn.player(3, "Example", "Kazzak", 1, "real"), ppn.player(4, t.name, "Silvermoon", 1, "real too"),
      } } }) })
      local rows, tally = read("personalplayernotes")
      assert.same({ { "Example", "变异骷髅" }, 0 }, { names(rows), tally.invalid })
      assert.same({ "Kazzak", "Silvermoon" }, { rows[1].second, rows[2].second })
    end)

    it("PPN-map-4 Import saves each as neutral with its source; a second run imports 0", function()
      load({ ppn = ppn.retail() })
      ns.Import.Source.Start("personalplayernotes")
      local preview = last()
      assert.equals("Found 5 notes in Personal Player Notes.", preview.text:match("^[^\n]*"))
      click(preview, 1)
      assert.equals(4, ns.Store.Count())
      assert.same({ name = "Garrosh-Kazzak", status = "neutral", comment = "Ninja: Rolled need on everything",
        created = NOW, updated = NOW, source = "personalplayernotes" }, ns.Store.Get("garrosh-kazzak"))
      local again = plan("personalplayernotes")
      assert.same({ 5, 0, 4, 1, 0 }, { again.found, #again.toImport, again.skippedExisting, again.skippedDuplicates, again.skippedInvalid })
      ns.Import.Source.Start("personalplayernotes")
      assert.equals("PLAYERCODEX_IMPORT_RESULT", last().which)
      assert.equals(4, ns.Store.Count())
      assertNoError()
    end)
  end)

  describe("PPN-names: name with its realm or surname, keyed as the client keys it (IMP-025)", function()
    it("PPN-names-1 Forever: First Surname from name and surname; no surname keeps its own key, marked", function()
      load({ client = "forever", ppn = ppn.forever() })
      assert.same({
        { key = "arthas menethil", name = "Arthas Menethil", status = "neutral", comment = "Kind: Helped with the quest", surnameless = false },
        { key = "ysolde", name = "Ysolde", status = "neutral", comment = "No surname yet", surnameless = true },
      }, plan("personalplayernotes").toImport)
    end)

    it("PPN-names-2 Forever: a realm in the surname's place (Forever, or the player's own realm) is no surname", function()
      load({ client = "forever", ppn = ppn.db({ Default = { listedPlayers = {
        ppn.player(1, "Anduin", "Forever"), ppn.player(2, "Bolvar", " forever "), ppn.player(3, "Cairne", "Argent Dawn"),
        ppn.player(4, "Durotan", "ArgentDawn"), ppn.player(5, "Eitrigg", "Foreverlong"), ppn.player(6, "Fenris", "Argent.Dawn"),
      } } }) })
      local p = plan("personalplayernotes")
      assert.same({ "anduin", "bolvar", "cairne", "durotan", "eitrigg foreverlong", "fenris" }, (function()
        local out = {}
        for i, e in ipairs(p.toImport) do out[i] = e.key end
        return out
      end)())
      assert.same({ true, true, true, true, false, true }, (function()
        local out = {}
        for i, e in ipairs(p.toImport) do out[i] = e.surnameless end
        return out
      end)())
    end)

    it("PPN-names-2b Forever before the player's realm is known: \"Forever\" is still no surname, any other realm stays, no error", function()
      load({ client = "forever", login = false, ppn = ppn.db({ Default = { listedPlayers = {
        ppn.player(1, "Anduin", "Forever"), ppn.player(2, "Cairne", "Argent Dawn") } } }) })
      assert.is_nil(ns.Client.PlayerRealm())
      local rows = read("personalplayernotes")
      assert.same({ { "Anduin", "" }, { "Cairne", "Argent Dawn" } }, { { rows[1].name, rows[1].second }, { rows[2].name, rows[2].second } })
      assertNoError()
    end)

    it("PPN-names-2c Forever without regional names, through Start: Name-Realm, a realm named Forever stays a realm, an empty one is the player's (IMP-025)", function()
      load({ client = "forever", regional = false, ppn = ppn.db({ Default = { listedPlayers = {
        ppn.player(1, "Anduin", "Forever", 1, "a"), ppn.player(2, "Cairne", "Argent Dawn", 1, "b"),
        ppn.player(3, "Durotan", "", 1, "c"), ppn.player(4, "Eitrigg", "ArgentDawn", 1, "d") } } }) })
      assert.is_false(ns.Client.UsesSurnames())
      ns.Import.Source.Start("personalplayernotes")
      click(last(), 1)
      assert.equals(4, ns.Store.Count())
      assert.equals("Anduin-Forever", ns.Store.Get("anduin-forever").name)
      assert.equals("a", ns.Store.Get("anduin-forever").comment)
      assert.is_nil(ns.Store.Get("anduin-argentdawn"))
      assert.equals("Cairne-ArgentDawn", ns.Store.Get("cairne-argentdawn").name)
      assert.equals("Durotan-ArgentDawn", ns.Store.Get("durotan-argentdawn").name)
      assert.equals("Eitrigg-ArgentDawn", ns.Store.Get("eitrigg-argentdawn").name)
      assertNoError()
    end)

    it("PPN-names-3 Retail: Name-Realm in any case or spacing; a realm named Forever stays a realm", function()
      load({ ppn = ppn.db({ Default = { listedPlayers = {
        ppn.player(1, "Thrall", "Argent Dawn", 1, "a"), ppn.player(2, "Thrall", "ARGENTDAWN", 1, "b"),
        ppn.player(3, "Anduin", "Forever", 1, "c"),
      } } }) })
      local p = plan("personalplayernotes")
      assert.same({ "thrall-argentdawn=neutral:a", "anduin-forever=neutral:c" }, listed(p))
      assert.equals(1, p.skippedDuplicates)
    end)

    it("PPN-names-4 Retail: an empty or missing realm is the player's realm", function()
      load({ ppn = ppn.db({ Default = { listedPlayers = { ppn.player(1, "Garrosh", ""), { name = "Varian", description = "v" } } } }) })
      assert.same({ "garrosh-argentdawn=neutral:", "varian-argentdawn=neutral:v" }, listed(plan("personalplayernotes")))
    end)
  end)

  describe("PPN-profiles: every profile, each character once, in a fixed order (IMP-008, IMP-022)", function()
    it("PPN-profiles-1 players across three profiles are all read: profiles in byte order, players by index", function()
      load({ ppn = ppn.db({
        Raid = { listedPlayers = { [3] = ppn.player(3, "Rexxar", "Kazzak"), [1] = ppn.player(1, "Rokhan", "Kazzak") } },
        Default = { listedPlayers = { [100] = ppn.player(100, "Drek", "Kazzak"), [7] = ppn.player(7, "Daelin", "Kazzak"),
          [50] = ppn.player(50, "Dagran", "Kazzak"), [9] = ppn.player(9, "Dalaran", "Kazzak") } },
        Alt = { listedPlayers = { ppn.player(1, "Aerin", "Kazzak") } },
      }) })
      assert.same({ "Aerin", "Daelin", "Dalaran", "Dagran", "Drek", "Rokhan", "Rexxar" }, names(read("personalplayernotes")))
    end)

    it("PPN-profiles-2 one character in two profiles: one import, one duplicate, the byte-first profile's", function()
      for _, order in ipairs({ { "Zeta", "Alpha" }, { "Alpha", "Zeta" } }) do
        local profiles = {}
        for _, n in ipairs(order) do
          profiles[n] = { listedPlayers = { ppn.player(1, "Thrall", "Argent Dawn", 1, "from " .. n) } }
        end
        for i = 1, 6 do profiles["Filler" .. i] = { listedPlayers = { ppn.player(1, "Filler" .. i, "Kazzak") } } end
        load({ ppn = ppn.db(profiles) })
        local p = plan("personalplayernotes")
        local want = { "thrall-argentdawn=neutral:from Alpha" }
        for i = 1, 6 do want[#want + 1] = "filler" .. i .. "-kazzak=neutral:" end
        assert.same(want, listed(p))
        assert.equals(1, p.skippedDuplicates)
      end
    end)

    it("PPN-profiles-3 a reason id is looked up in the row's own profile", function()
      load({ ppn = ppn.db({
        A = { reasons = { [2] = ppn.reason(2, "Healer") }, listedPlayers = { ppn.player(1, "Aerin", "Kazzak", 2, "") } },
        B = { reasons = { [2] = ppn.reason(2, "Tank") }, listedPlayers = { ppn.player(1, "Broll", "Kazzak", 2, "") } },
      }) })
      assert.same({ "aerin-kazzak=neutral:Healer", "broll-kazzak=neutral:Tank" }, listed(plan("personalplayernotes")))
    end)

    it("PPN-profiles-4 a profile saved without the example (no listedPlayers[1]) still gives its other players", function()
      local db = ppn.retail()
      assert.is_nil(rawget(db.profiles.Alt.listedPlayers, 1))
      load({ ppn = db })
      assert.equals("Thrall", read("personalplayernotes")[1].name)
    end)

    it("PPN-profiles-5 profileKeys, global and the other profile fields are never read", function()
      local s = { secret.new("string"), secret.new("string"), secret.new("string"), secret.new("string") }
      local db = ppn.retail()
      db.profileKeys = { ["Arthas - Argent Dawn"] = s[1] }
      db.global = s[2]
      db.profiles.Default.listedPlayer = s[3]
      db.profiles.Default.minimap = s[4]
      load({ ppn = db })
      assert.equals(5, #read("personalplayernotes"))
      for i = 1, 4 do assert.is_false(fake.secretCalls.vetted(s[i])) end
    end)
  end)

  describe("PPN-hostile: malformed data is bounded, counted and never an error (IMP-012, IMP-029)", function()
    it("PPN-hostile-1 wrong types at every level: no rows, or each bad entry counted invalid", function()
      for _, db in ipairs({ 42, "x", true, {}, { profiles = 42 }, { profiles = "x" }, { profiles = { Default = 42 } },
        { profiles = { Default = {} } }, { profiles = { Default = { listedPlayers = "x" } } } }) do
        load({ ppn = db })
        local rows, tally = read("personalplayernotes")
        assert.same({ {}, 0 }, { rows, tally.invalid })
      end
      load({ ppn = ppn.db({ Default = { reasons = 42, listedPlayers = {
        42, "x", true, {}, { name = 5 }, ppn.player(6, "Fen", 5), ppn.player(7, "Gul", "Kazzak", "2"),
        ppn.player(8, "Hal", "Kazzak", {}), { name = "Ion", realm = "Kazzak", description = 7 },
        ppn.player(10, "Zed", "Kazzak", 2, "z"), [true] = ppn.player(11, "Tee", "Kazzak", 1, "t"),
      } } }) })
      local rows, tally = read("personalplayernotes")
      assert.same({ "Zed", "Tee" }, names(rows)) -- a key neither number nor string: read last
      assert.equals("z", rows[1].comment)
      assert.equals(9, tally.invalid)
      -- Read never raises, whatever client it is handed: anything but a table is the realm form
      for _, c in ipairs({ false, "forever", 7 }) do
        local list = source("personalplayernotes").Read(c)
        assert.same({ "Zed", "Tee" }, names(list))
        assert.equals("Kazzak", list[1].second)
      end
      assert.same({ "Zed", "Tee" }, names(source("personalplayernotes").Read()))
      -- every profile is swept: wrong types beside good profiles, bad rows in each
      load({ ppn = ppn.db({ A = 42, B = {}, C = { listedPlayers = "x" }, D = { reasons = "x", listedPlayers = { 7, ppn.player(2, "Dar", "Kazzak", 2, "d") } },
        E = { listedPlayers = { { name = "Eli", realm = {} }, ppn.player(2, "Eve", "Kazzak", 1, "e") } } }) })
      rows, tally = read("personalplayernotes")
      assert.same({ "Dar", "Eve" }, names(rows))
      assert.equals(2, tally.invalid)
      assertNoError()
    end)

    it("PPN-hostile-2 secret values at every level are vetted and skip what holds them", function()
      local s = {}
      for i = 1, 12 do s[i] = secret.new((i <= 3 or i == 5 or i == 6) and "table" or (i % 4 == 0 and "number" or "string")) end
      for _, case in ipairs({ { s[1], 1 }, { { profiles = s[2] }, 2 }, { { profiles = { Default = s[3] } }, 3 },
        { { profiles = { Default = { listedPlayers = s[5] } } }, 5 } }) do
        load({ ppn = case[1] })
        local rows, tally = read("personalplayernotes")
        assert.same({ 0, 0 }, { #rows, tally.invalid })
        assert.is_true(fake.secretCalls.vetted(s[case[2]]))
      end
      local players = { s[6], ppn.player(2, s[7], "Kazzak"), ppn.player(3, "Cel", s[9]), ppn.player(4, "Dar", "Kazzak", s[8]),
        { name = "Eli", realm = "Kazzak", description = s[10] }, ppn.player(6, "Zed", "Kazzak", 2, "z") }
      players[s[11]] = ppn.player(7, "Key", "Kazzak")
      local profiles = { Default = { reasons = { [2] = ppn.reason(2, s[12]), [3] = secret.new("table") }, listedPlayers = players } }
      players[8] = ppn.player(8, "Yul", "Kazzak", 3, "y")
      profiles[s[4]] = { listedPlayers = { ppn.player(1, "Hidden", "Kazzak") } }
      load({ ppn = ppn.db(profiles) })
      local rows, tally = read("personalplayernotes")
      assert.same({ "Zed", "Yul" }, names(rows))
      assert.same({ "z", "y" }, { rows[1].comment, rows[2].comment }) -- a secret label or reason is no label
      assert.equals(7, tally.invalid)
      for _, i in ipairs({ 4, 6, 7, 8, 9, 10, 11, 12 }) do assert.is_true(fake.secretCalls.vetted(s[i])) end
      assertNoError()
    end)

    it("PPN-hostile-3 tables that hold themselves end", function()
      local profiles = {}
      local players = { ppn.player(1, "Zed", "Kazzak") }
      players[2] = players
      local profile = { listedPlayers = players }
      profile.reasons = profile
      profiles.Default, profiles.Loop = profile, profiles
      load({ ppn = { profiles = profiles } })
      local done, rows, tally = budget.within(function() return read("personalplayernotes") end)
      assert.is_true(done)
      assert.same({ { "Zed" }, 1 }, { names(rows), tally.invalid })
      assertNoError()
    end)

    it("PPN-hostile-4 100,000 players: MAX_READS keys read (the profile's own included) within the budget", function()
      local players = {}
      for i = 1, 100000 do players[i] = ppn.player(i, "P" .. i, "Kazzak") end
      load({ ppn = ppn.db({ Default = { listedPlayers = players } }) })
      local done, p = budget.within(function() return plan("personalplayernotes") end, 6e7)
      assert.is_true(done)
      assert.same({ 19999, 19999 }, { p.found, #p.toImport })
    end)

    it("PPN-hostile-5 the limit is shared by every profile, read at each call: two profiles of 60 read 98 (2 profile keys, 60, 38)", function()
      local function sixty(prefix)
        local list = {}
        for i = 1, 60 do list[i] = ppn.player(i, prefix .. i, "Kazzak") end
        return { listedPlayers = list }
      end
      load({ ppn = ppn.db({ A = sixty("A"), B = sixty("B") }) })
      ns.Import.MAX_READS = 100
      local rows = read("personalplayernotes")
      assert.equals(98, #rows)
      assert.same({ "A60", "B1", "B38" }, { rows[60].name, rows[61].name, rows[98].name })
      ns.Import.MAX_READS = 2
      assert.equals(0, #read("personalplayernotes"))
    end)

    it("PPN-hostile-6 colour codes leave names and comments; a 5,000-character description is cut to 1000", function()
      load({ ppn = ppn.db({ Default = { reasons = { [2] = ppn.reason(2, "|cffff8000Healer|r") },
        listedPlayers = { ppn.player(1, "|cff00ff00Thrall|r", "Kazzak", 2, ("é"):rep(5000)) } } }) })
      local e = plan("personalplayernotes").toImport[1]
      assert.same({ "thrall-kazzak", "Thrall-Kazzak" }, { e.key, e.name })
      assert.equals("Healer: " .. ("é"):rep(992), e.comment)
      -- Forever: runs of 30,001 pipes as a realm and as a description are bounded; the long
      -- surname is invalid, the description's row imports
      local pipes = ("|"):rep(30001)
      load({ client = "forever", ppn = ppn.db({ Default = { listedPlayers = {
        ppn.player(1, "Pip", pipes .. "cffff0000x", 1, ""), ppn.player(2, "Rho", "Kazzak", 1, pipes .. "r") } } }) })
      local done, p = budget.within(function() return plan("personalplayernotes") end, 1e7)
      assert.is_true(done)
      assert.same({ 2, 1, 1 }, { p.found, #p.toImport, p.skippedInvalid })
      assert.same({ "rho kazzak", 1000 }, { p.toImport[1].key, #p.toImport[1].comment })
      assertNoError()
    end)

    for _, how in ipairs({ "raise", "loop" }) do
      it("PPN-hostile-7 metamethods that " .. how .. ": none runs at any field the reader looks up, the rows are the same", function()
        -- Each field the reader looks up is missing from some trapped table, so a plain index
        -- there would run __index: profiles, a profile's listedPlayers (Empty) and reasons
        -- (Bare), a row's name, realm, reason and description, a reason id the profile's
        -- reasons lack, and a reason without its label.
        local plain = ppn.retail()
        local d = plain.profiles.Default
        d.reasons[5] = { id = 5 }
        local more = {
          [9] = { name = "Nodesc", realm = "Kazzak", reason = 2 },
          [10] = { realm = "Kazzak", reason = 2, description = "x" },
          [11] = { name = "Norealm", reason = 2, description = "r" },
          [12] = { name = "Noreason", realm = "Kazzak", description = "n" },
          [13] = ppn.player(13, "Unknown", "Kazzak", 7, "u"),
          [14] = ppn.player(14, "Unlabelled", "Kazzak", 5, "l"),
        }
        for i, row in pairs(more) do d.listedPlayers[i] = row end
        plain.profiles.Empty = { reasons = {} }
        plain.profiles.Bare = { listedPlayers = { ppn.player(1, "Bare", "Kazzak", 2, "b") } }
        load({ ppn = plain })
        local want, wantTally = read("personalplayernotes")
        assert.same({ 11, 1 }, { #want, wantTally.invalid })
        local db, trips = trap(rawcopy(plain), how)
        env.PersonalPlayerNotesDB = db
        local done, rows, tally = budget.within(function() return read("personalplayernotes") end)
        assert.is_true(done)
        assert.same(want, rows)
        assert.same(wantTally, tally)
        env.PersonalPlayerNotesDB = trap({ profileKeys = { ["Arthas - Argent Dawn"] = "Default" } }, how)
        local done2, none, tally2 = budget.within(function() return read("personalplayernotes") end)
        assert.is_true(done2)
        assert.same({ {}, 0 }, { none, tally2.invalid })
        assert.equals(0, trips.n)
        assertNoError()
      end)
    end

    it("PPN-hostile-8 the saved table is deep-equal before and after Read and Import, and its write trap never fires", function()
      local db, trips = trap(ppn.retail(), "raise")
      load({ ppn = db })
      unchanged("personalplayernotes", "PersonalPlayerNotesDB", db)
      assert.equals(0, trips.n)
      assertNoError()
    end)
  end)
end)

-- TASK-045 (final review M8/M9, 2026-12-05): the small fixes before 1.0.0, each failing first.
describe("TASK-045: small fixes before 1.0.0", function()
  local budget = require("spec.helpers.budget")
  local ui = require("spec.helpers.ui")
  local iwr = require("spec.helpers.importers.iwillremember")
  local gil = require("spec.helpers.importers.globalignorelist")
  local blw = require("spec.helpers.importers.blacklistwarden")
  local ppn = require("spec.helpers.importers.personalplayernotes")

  local FILES = ui.filesBefore("Core/Init.lua")
  FILES[#FILES + 1] = "Core/Init.lua"
  for _, f in ipairs(ui.FILES) do
    if f == "Core/Import.lua" or f:find("^Core/Importers/") then FILES[#FILES + 1] = f end
  end
  FILES[#FILES + 1] = "UI/Dialogs.lua"
  for _, f in ipairs(previewHelper.FILES) do FILES[#FILES + 1] = f end
  local NOW = 1764000000
  local IDS = { "characternotes", "iwillremember", "globalignorelist", "blacklistwarden", "personalplayernotes" }

  local ns, env, fake

  -- opts: client ("forever"), globals (the SavedVariables, set raw as the client sets them),
  -- regional (false: Forever without regional names, Names' realm form, as PL13), realm (the
  -- player's realm, GetNormalizedRealmName's answer).
  local function load(opts)
    opts = opts or {}
    local c = opts.client or "forever"
    local globals = { time = function() return NOW end }
    for k, v in pairs(opts.globals or {}) do globals[k] = v end
    ns, env, fake = ui.load({ client = c, files = FILES, login = opts.regional == nil and opts.realm == nil,
      db = { version = 1, client = c, notes = {} }, globals = globals })
    if opts.regional ~= nil or opts.realm ~= nil then
      if opts.regional ~= nil then fake.regionalNames = opts.regional end
      if opts.realm ~= nil then fake.realm = opts.realm end
      fake.fire("ADDON_LOADED", "PlayerCodex", false)
      fake.fire("PLAYER_LOGIN")
    end
  end
  local function source(id)
    for _, s in ipairs(ns.Import.SOURCES) do
      if s.id == id then return s end
    end
  end
  local function client() return { id = fake.client, surnames = ns.Client.UsesSurnames() } end
  local function read(id) return source(id).Read(client()) end
  local function plan(id)
    local rows, counts = read(id)
    return ns.Import.Plan(rows, counts, ns.Store, client())
  end
  local function listed(p)
    local out = {}
    for _, e in ipairs(p.toImport) do out[#out + 1] = e.key .. "=" .. e.status .. ":" .. e.comment end
    table.sort(out)
    return out
  end

  -- What each addon's SavedVariables would hold: data every source imports rows from.
  local function supplied()
    local db = iwr.note({}, "Jaina Proudmoore", { note = "kind", rating = 5 })
    local stores = iwr.stores()
    iwr.note(iwr.bucket(stores, iwr.NORMAL).database, "Rexxar Misha", { rating = -5 })
    return {
      CharacterNotesDB = { realm = { PvE = { notes = { ["Thrall Doomhammer"] = "a note" }, ratings = {} } } },
      iWRDatabase = db, iWRSettings = { MyCharacters = { [iwr.ME] = true } }, iWRRulesetStores = stores,
      GlobalIgnoreDB = gil.note(gil.db(), "Anduin Wrynn-Forever(US)", "d", true),
      BlacklistWardenDB = blw.forever(), PersonalPlayerNotesDB = ppn.forever(),
    }
  end

  -- DR-017 (rawget and next only): another addon's __index on _G (a strict-globals helper) never
  -- runs. In game _G is the globals table; here it is the env's store (spec/helpers/addon.lua).
  describe("PF-meta: SavedVariables read by rawget(_G, name)", function()
    for _, id in ipairs(IDS) do
      it("PF-meta " .. id .. ": none set and an __index on _G that would supply them: no metamethod call, no row", function()
        load()
        local store, data, calls = getmetatable(env).__index, supplied(), {}
        finally(function() setmetatable(store, nil) end)
        setmetatable(store, { __index = function(_, k)
          calls[#calls + 1] = tostring(k)
          return data[k]
        end })
        local rows = read(id)
        setmetatable(store, nil)
        assert.same({}, calls)
        assert.same({}, rows)
      end)

      it("PF-meta " .. id .. ": the same data set as the client sets SavedVariables is read (the control)", function()
        load({ globals = supplied() })
        assert.is_true(#read(id) > 0)
      end)
    end
  end)
  -- Global Ignore List on Forever writes its own region name after the hyphen in place of any realm
  -- (addServer and GetUnitFullName: GIL_Globals.lua:425-449; the name "Forever(<region>)", :529-538),
  -- and what UnitName gave after the name (the surname, or the realm without regional names)
  -- follows a space. Names reads that second part in the client's form (client.surnames).
  describe("PF-gil: Global Ignore List names on Forever, keyed in the client's form", function()
    it("PF-gil-1 without regional names (Names' realm form, PL13): \"Name Realm-Forever(US)\" is Name on Realm", function()
      local db = gil.db()
      gil.ignore(db, "Thrall Kazzak-Forever(US)", "x")
      gil.note(db, "Jaina Argent Dawn-Forever(EU)", "y", false)
      load({ globals = { GlobalIgnoreDB = db }, regional = false })
      assert.same({ "jaina-argentdawn=neutral:y", "thrall-kazzak=negative:x" }, listed(plan("globalignorelist")))
    end)

    it("PF-gil-2 without regional names: a surnameless \"Name-Forever(US)\" is Name on the player's realm (GIL kept none)", function()
      local db = gil.db()
      gil.ignore(db, "Rexxar-Forever(US)", "x")
      load({ globals = { GlobalIgnoreDB = db }, regional = false })
      assert.same({ "rexxar-argentdawn=negative:x" }, listed(plan("globalignorelist")))
    end)

    it("PF-gil-3 with regional names: \"First Surname-Forever(US)\" keys First Surname, shown so; \"First-Forever(US)\" surname-less", function()
      local db = gil.db()
      gil.ignore(db, "Thrall Doomhammer-Forever(US)", "x")
      gil.ignore(db, "Rexxar-Forever(US)", "y")
      load({ globals = { GlobalIgnoreDB = db } })
      local p = plan("globalignorelist")
      assert.same({ "rexxar=negative:y", "thrall doomhammer=negative:x" }, listed(p))
      local shown = {}
      for _, e in ipairs(p.toImport) do shown[e.key] = { e.name, e.surnameless } end
      assert.same({ "Thrall Doomhammer", false }, shown["thrall doomhammer"])
      assert.same({ "Rexxar", true }, shown["rexxar"])
    end)
  end)
  -- Hostile or corrupt SavedVariables: each text is bounded before any per-byte work on it.
  describe("PF-bound: input bounded before it is worked on", function()
    local MEGA = 1000000
    -- Plan with one row, inside an instruction budget (a hang fails fast, budget.within).
    local function planned(rows, instructions)
      return budget.within(function() return ns.Import.Plan(rows, { invalid = 0 }, ns.Store, client()) end, instructions)
    end

    it("PF-bound-1 a megabyte comment of pipe runs is cut to its raw bound before its colour codes are looked at", function()
      load()
      local ok, p = planned({ { name = "Thrall", second = "Doomhammer", status = "negative", comment = ("|a"):rep(MEGA / 2) } }, 2000000)
      assert.is_true(ok)
      assert.equals(("|a"):rep(500), p.toImport[1].comment)
    end)

    it("PF-bound-2 a megabyte comment of colour codes: what the raw bound keeps, codes out, cut to 1000", function()
      load()
      local ok, p = planned({ { name = "Thrall", second = "Doomhammer", status = "negative",
        comment = ("|cff112233x|r"):rep(MEGA / 13) } }, 4000000)
      assert.is_true(ok)
      assert.equals(("x"):rep(1000), p.toImport[1].comment)
    end)

    it("PF-bound-3 the raw bound is 32 bytes per comment character: 1000 characters each in its colour code keep all 1000", function()
      load()
      local text = ("|cff112233\195\169|r"):rep(1000) .. ("|cff112233y|r"):rep(10) -- 14 bytes a character, then more
      local ok, p = planned({ { name = "Thrall", second = "Doomhammer", status = "negative", comment = text } })
      assert.is_true(ok)
      assert.equals(("\195\169"):rep(1000), p.toImport[1].comment)
      assert.equals(8 * 4 * ns.Store.MAX_COMMENT, ns.Import.COMMENT_RAW)
      assert.equals(8 * 128, ns.Import.LONGEST_RAW)
    end)

    it("PF-bound-4 Personal Player Notes: a megabyte realm on Forever is an invalid entry, refused before bare() and fold()", function()
      load({ globals = { PersonalPlayerNotesDB = ppn.db({ Default = { listedPlayers = {
        ppn.player(1, "Anduin", ("\195\128"):rep(MEGA / 2)), ppn.player(2, "Bolvar", ("A"):rep(1024)),
        ppn.player(3, "Cairne", ("A"):rep(1025)) } } }) } })
      local ok, rows, counts = budget.within(function() return read("personalplayernotes") end)
      assert.is_true(ok)
      assert.same({ "Bolvar" }, (function() local out = {}; for i, r in ipairs(rows) do out[i] = r.name end; return out end)())
      assert.equals(2, counts.invalid)
    end)

    it("PF-bound-5 Personal Player Notes: a megabyte description reaches the row cut to the comment's raw bound", function()
      load({ globals = { PersonalPlayerNotesDB = ppn.db({ Default = { listedPlayers = {
        ppn.player(1, "Anduin", "Forever", 1, ("d"):rep(MEGA)) } } }) } })
      local rows = read("personalplayernotes")
      assert.equals(("d"):rep(ns.Import.COMMENT_RAW), rows[1].comment)
    end)
  end)
  -- Cases the final review's probes found missing (each kills the probe named).
  describe("PF-edge: the edges the probes found untested", function()
    local function namesOf(rows)
      local out = {}
      for i, r in ipairs(rows) do out[i] = r.name .. "|" .. tostring(r.second) end
      return out
    end

    it("PF-edge-1 PPN on Forever: the realm \"Azjol-Nerub\" against the player's \"AzjolNerub\" is no surname (hyphens out)", function()
      load({ realm = "AzjolNerub", globals = { PersonalPlayerNotesDB = ppn.db({ Default = { listedPlayers = {
        ppn.player(1, "Anduin", "Azjol-Nerub"), ppn.player(2, "Bolvar", "Azjol Nerub"), ppn.player(3, "Cairne", "Azjol") } } }) } })
      assert.same({ "Anduin|", "Bolvar|", "Cairne|Azjol" }, namesOf((read("personalplayernotes"))))
    end)

    it("PF-edge-2 PPN on Forever with the player on the example's realm (Silvermoon): the default example is still dropped", function()
      load({ realm = "Silvermoon", globals = { PersonalPlayerNotesDB = ppn.db({ Default = ppn.running({ listedPlayers = {
        [2] = ppn.player(2, "Arthas", "Silvermoon", 1, "Met in Dalaran") } }) }) } })
      local rows, counts = read("personalplayernotes")
      assert.equals("Example", rawget(rawget(rawget(rawget(env.PersonalPlayerNotesDB, "profiles"), "Default"), "listedPlayers"), 1).name)
      assert.same({ "Arthas|" }, namesOf(rows))
      assert.equals(0, counts.invalid)
    end)

    it("PF-edge-3 iWillRemember: an author of exactly 128 bytes is a name (shared), one of 129 is none (invalid)", function()
      local db = iwr.note({}, "Jaina Proudmoore", { rating = 1, author = ("A"):rep(128) })
      iwr.note(db, "Rexxar Misha", { rating = 1, author = ("A"):rep(129) })
      load({ globals = { iWRDatabase = db, iWRSettings = { MyCharacters = { [iwr.ME] = true } } } })
      local rows, counts = read("iwillremember")
      assert.same({}, rows)
      assert.same({ shared = 1, ignored = 0, invalid = 1 }, counts)
    end)

    it("PF-edge-4 iWillRemember: a character name of exactly 128 bytes in MyCharacters is the player's own; its note imports", function()
      local mine = ("B"):rep(128)
      local db = iwr.note({}, "Jaina Proudmoore", { rating = 1, author = mine })
      iwr.note(db, "Rexxar Misha", { rating = -1, author = ("C"):rep(129) })
      load({ globals = { iWRDatabase = db, iWRSettings = { MyCharacters = { [mine] = true, [("C"):rep(129)] = true } } } })
      local rows, counts = read("iwillremember")
      assert.same({ "Jaina Proudmoore|nil" }, namesOf(rows))
      assert.same({ shared = 0, ignored = 0, invalid = 1 }, counts)
    end)

    it("PF-edge-5 Blacklist Warden: numeric keys out of next's order are read ascending", function()
      local db = blw.db({}, true)
      local players = {}
      for _, k in ipairs({ 300, 10, 2000, 5, 77, 41 }) do players[k] = blw.entry("P" .. k, "S" .. k, "", "") end
      db.global.blacklistedPlayers = players
      local order = {}
      for k in next, players do order[#order + 1] = k end
      assert.are_not.same({ 5, 10, 41, 77, 300, 2000 }, order) -- the case needs next's order to differ
      load({ globals = { BlacklistWardenDB = db } })
      assert.same({ "P5|S5", "P10|S10", "P41|S41", "P77|S77", "P300|S300", "P2000|S2000" },
        namesOf((read("blacklistwarden"))))
    end)

    for _, bad in ipairs({ { "nil" }, { "7", 7 }, { "a string", "forever" }, { "a table without id", {} } }) do
      it("PF-edge-6 Global Ignore List read with " .. bad[1] .. " for client: no error, the names as written (no server dropped)", function()
        local db = gil.ignore(gil.db(), "Thrall Doomhammer-Forever(US)", "x")
        load({ globals = { GlobalIgnoreDB = db } })
        local rows, counts = source("globalignorelist").Read(bad[2])
        assert.same({ "Thrall Doomhammer-Forever(US)|nil" }, namesOf(rows))
        assert.same({ shared = 0, ignored = 0, invalid = 0 }, counts)
      end)
    end
  end)
end)

-- TASK-043: the import dropdown's order is the TOC's registration order (DESIGN.md Import Block,
-- PRD-IMP-REQ-014): pinned here as the docs and the checklist name it. The whole TOC loads.
describe("Import.SOURCES order (TASK-043)", function()
  it("SRC-order lists exactly the five sources, Character Notes first, in the dropdown's order", function()
    local ns = ui.load()
    local ids, labels = {}, {}
    for i, s in ipairs(ns.Import.SOURCES) do
      ids[i], labels[i] = s.id, s.label
    end
    assert.same({ "characternotes", "iwillremember", "globalignorelist", "blacklistwarden", "personalplayernotes" }, ids)
    assert.same({ "Character Notes", "iWillRemember", "Global Ignore List", "Blacklist Warden", "Personal Player Notes" },
      labels)
  end)
end)
