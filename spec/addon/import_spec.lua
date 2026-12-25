-- Import (TASK-015, TASK-040; PRD-IMP-REQ-001..018, 025..029, LIST-011, SAFE-009, DR-005,
-- DR-010, DR-017; DESIGN.md Import Block, Empty State, Fixed strings). The registry of sources
-- (Core/Import.lua) and Character Notes as its first source (Core/Importers/CharacterNotes.lua):
-- every Character Notes case of TASK-015 runs through Register, the source's Read and Plan.
-- Character Notes' data are fixtures
-- in its real shape (spec/fixtures/characternotes/, facts from its source), handed to the
-- env as the CharacterNotesDB global before the addon loads (the TOC's OptionalDeps:
-- Character Notes loads first). Popups go through the StaticPopup fake, the Settings block
-- through the Settings fake (spec/helpers/apis.lua), and the lock through
-- fake.changeRestriction: Guard.IsChatLocked is never stubbed.
-- Groups: AC the 42/3 scenario, RR second run, MF malformed (IMP-012), RT realm-less names
-- (IMP-013), SH ratings as Character Notes saves them (IMP-006), NW nothing written before confirm (IMP-004), ST button states, CT containment
-- (DR-005), PV preview, NO nothing new, SU summary, PL plan rules, FX fixtures, LK the
-- SAFE-009 proof, BG bounded cost, RG registration, EL the empty list window (LIST-010/011);
-- TASK-040: IR-register, IR-plan, IR-list, IR-dropdown, IR-help, IR-preview, IR-fresh,
-- IR-source, IR-locked, IR-empty and IR-hostile. Test sources register through
-- Import.Register after login, as a later importer file would at load.
-- Loads the core, Import, Dialogs and SettingsPanel only (the EL group adds Slash, the
-- window position, NoteWindow and ListWindow), so no other integration changes a count.
local budget = require("spec.helpers.budget")
local contained = require("spec.helpers.contained")
local design = require("spec.helpers.design")
local secret = require("spec.helpers.secret")
local ui = require("spec.helpers.ui")

local CORE = ui.filesBefore("Core/Init.lua")
CORE[#CORE + 1] = "Core/Init.lua"
local function files(...)
  local out = {}
  for _, f in ipairs(CORE) do out[#out + 1] = f end
  out[#out + 1] = "Core/Import.lua"
  out[#out + 1] = "Core/Importers/CharacterNotes.lua"
  for _, f in ipairs({ ... }) do out[#out + 1] = f end
  return out
end
local FILES = files("UI/Dialogs.lua", "UI/SettingsPanel.lua", "UI/WindowPosition.lua", "UI/ImportPreview.lua")
-- The empty list's host: the list window and what it opens (the TOC's order).
local LIST = files("Integrations/Slash.lua", "Integrations/WhoCheck.lua", "UI/Dialogs.lua", "UI/WindowPosition.lua", "UI/Hairline.lua",
  "UI/NoteWindow.lua", "UI/SettingsPanel.lua", "UI/ListWindow.lua", "UI/ImportPreview.lua")
local NOT_LOADED = "Character Notes isn't loaded. Enable it in the AddOns list, type /reload, then import."
local HINT = "To import from other addons, they need to be active in the game during the import."
local IMPORTERS = { "CharacterNotes", "iWillRemember", "GlobalIgnoreList", "BlacklistWarden", "PersonalPlayerNotes" }
local function notLoaded(label) return label .. " isn't loaded. Enable it in the AddOns list, type /reload, then import." end
local function notHere(label) return label .. " isn't available on this version of the game." end
local PAUSED = "Paused while Blizzard restricts addons. Back when it ends."
local SKIPPED = "Skipped %d."
local GREEN, MUTED = design.color("status-positive-text"), design.color("muted-warm")
local NOW = 1764000000

local function fixture(name) return dofile("spec/fixtures/characternotes/" .. name .. ".lua") end
-- A colour token of DESIGN.md itself, as three bytes.
local function token(name) return { design.bytes(design.color(name)) } end
local function bytes(c) return { math.floor(c[1] * 255 + 0.5), math.floor(c[2] * 255 + 0.5), math.floor(c[3] * 255 + 0.5) } end
-- Raw: next, never pairs, so a hostile table's __pairs never runs here (the CI's LuaJIT is built
-- with Lua 5.2 compatibility, where pairs honours __pairs; the client's Lua 5.1 does not).
local function deepcopy(v)
  if type(v) ~= "table" then return v end
  local out = {}
  for k, x in next, v do out[deepcopy(k)] = deepcopy(x) end
  return out
end
local function note(status, comment)
  return { name = "Kept", status = status, comment = comment, created = 5, updated = 6, source = "codex" }
end
-- A CharacterNotesDB with one bucket.
local function one(bucket, notes, ratings) return { realm = { [bucket] = { notes = notes, ratings = ratings } } } end
local function green(s) return "|cff" .. GREEN .. s .. "|r" end
local function muted(s) return "|cff" .. MUTED .. s .. "|r" end
local function skipped(n) return (SKIPPED:gsub("%%d", n)) end
-- A plan's imports as "key=status:comment".
local function listed(p)
  local out = {}
  for _, e in ipairs(p.toImport) do out[#out + 1] = e.key .. "=" .. e.status .. ":" .. e.comment end
  return out
end

describe("Import", function()
  local ns, env, fake, T

  -- opts: client ("retail" by default), cn (the CharacterNotesDB global; nil: not loaded),
  -- notes (the codex), files, login.
  local function load(opts)
    opts = opts or {}
    local c = opts.client or "retail"
    ns, env, fake = ui.load({ client = c, files = opts.files or FILES, login = opts.login,
      db = { version = 1, client = c, notes = opts.notes or {} },
      globals = { CharacterNotesDB = opts.cn, time = function() return NOW end } })
    T = env.Enum.AddOnRestrictionType
    fake.addons.CharacterNotes = opts.loaded ~= false and opts.cn ~= nil
  end
  local function lock() fake.changeRestriction(T.PvPMatch, true); fake.flush() end
  local function unlock() fake.changeRestriction(T.PvPMatch, false); fake.flush() end
  -- 1.3.1 (TASK-054): the preview is a window (UI/ImportPreview.lua), read here as the popup it was:
  -- which "PLAYERCODEX_IMPORT", its summary as the text; click(p, 1) Import, click(p, 2) Cancel.
  local function preview()
    local f = env.PlayerCodexImportPreview
    if f and f:IsShown() then return { which = "PLAYERCODEX_IMPORT", text = f.Summary:GetText(), frame = f } end
  end
  local function last()
    local p = preview()
    if p then return p end
    local shown = fake.shownPopups()
    return shown[#shown]
  end
  local function click(p, i)
    if p.frame then fake.click(i == 1 and p.frame.ImportButton or p.frame.CancelButton)
    else fake.clickPopup(p, i) end
  end
  local function lines(p)
    local out = {}
    for line in (p.text .. "\n"):gmatch("([^\n]*)\n") do out[#out + 1] = line end
    return out
  end
  local function read(cn, client)
    env.CharacterNotesDB = cn
    local c = { id = client == "forever" and "forever" or "retail", surnames = client == "forever" }
    local rows, counts = ns.Import.SOURCES[1].Read(c)
    return rows, counts, c
  end
  local function plan(cn, client)
    local rows, counts, c = read(cn, client)
    return ns.Import.Plan(rows, counts, ns.Store, c)
  end
  -- The number State("characternotes") reads in cn (its line's count).
  local function found(cn)
    env.CharacterNotesDB = cn
    local _, line = ns.Import.Source.State("characternotes")
    return tonumber((line:gsub(",", "")):match("%d+"))
  end
  local function counts(p) return { p.found, #p.toImport, p.skippedExisting, p.skippedDuplicates, p.skippedInvalid } end
  local function show() fake.settings.open(); fake.settings.select(fake.settings.added[1]) end
  local function button() return fake.named("PlayerCodexSettingsImport") end
  -- The import block and its reason line under the row (TASK-040: block.Reason).
  local function block() return button():GetParent() end
  local function reason() return block().Reason end
  local function reasonColor() return bytes(reason().textColor) end
  local function assertNoError()
    assert.same({}, ns.Guard.Errors())
    assert.same({}, env.errors)
  end
  local EXISTING = { "baine-kazzak", "akama-draenor", "muradin-argentdawn" }
  local function existing()
    local out = {}
    for i, key in ipairs(EXISTING) do out[key] = note("negative", "Original " .. i) end
    return out
  end
  local function db() return env.PlayerCodexDB end
  local function start() ns.Import.Source.Start("characternotes") end

  describe("the 42/3 scenario", function()
    it("AC1 previews found 42, 39 to import, 3 skipped, and leaves the 3 originals unchanged", function()
      load({ cn = fixture("retail42"), notes = existing() })
      local before = deepcopy(db().notes)
      start()
      local p = last()
      assert.equals("PLAYERCODEX_IMPORT", p.which)
      assert.same({ "Found 42 notes in Character Notes.", green("39 will be imported."),
        muted("3 you already have will be skipped.") }, lines(p))
      click(p, 1)
      assert.equals(42, ns.Store.Count())
      for _, key in ipairs(EXISTING) do assert.same(before[key], ns.Store.Get(key)) end
      local done = last()
      assert.equals("PLAYERCODEX_IMPORT_RESULT", done.which)
      assert.same({ "Imported 39 notes.", skipped(3) }, lines(done))
    end)

    it("AC2 stores each import with its name, status, comment, time and source", function()
      load({ cn = fixture("retail42"), notes = existing() })
      start()
      click(last(), 1)
      local S = ns.Store
      assert.same({ name = "Aerin-Kazzak", status = "neutral", comment = "Note on Aerin.", created = NOW,
        updated = NOW, source = "characternotes" }, S.Get("aerin-kazzak"))
      assert.equals("negative", S.Get("cairne-kazzak").status)
      assert.equals("positive", S.Get("elun-kazzak").status)
      assert.same({ name = "Ishanah-Kazzak", status = "neutral", comment = "", created = NOW, updated = NOW,
        source = "characternotes" }, S.Get("ishanah-kazzak"))
      assert.equals("Cross-realm, met in a dungeon.", S.Get("broll-draenor").comment)
      assert.equals("neutral", S.Get("nobundo-argentdawn").status)
      assert.equals("Nobundo-ArgentDawn", S.Get("nobundo-argentdawn").name)
    end)
  end)

  describe("a second run", function()
    it("RR1 imports nothing and says so with the found count", function()
      load({ cn = fixture("retail42"), notes = existing() })
      start()
      click(last(), 1)
      local saved = deepcopy(db())
      local saves = ui.spy(ns.Store, "Save")
      start()
      local p = last()
      assert.equals("PLAYERCODEX_IMPORT_RESULT", p.which)
      assert.equals("Nothing new to import. All 42 notes are already in your codex.", p.text)
      assert.same({ 42, 0, 42, 0, 0 }, counts(plan(env.CharacterNotesDB)))
      assert.equals(0, saves.n)
      assert.same(saved, db())
    end)
  end)

  describe("malformed data (IMP-012)", function()
    -- { name, CharacterNotesDB, found, invalid }: nothing imports and nothing is recorded.
    local CASES = {
      { "a number for the whole table", 42, 0, 0 },
      { "a realm section that is no table", { realm = "Kazzak" }, 0, 0 },
      { "a bucket that is no table", { realm = { Kazzak = true } }, 0, 0 },
      { "notes and ratings that are no tables", one("Kazzak", "x", 7), 0, 0 },
      { "names that are no strings", one("Kazzak", { [1] = "a", [true] = "b", [{}] = "c" }, { [2.5] = 1 }), 4, 4 },
      { "an empty name", one("Kazzak", { [""] = "x" }), 1, 1 },
      { "a Retail name with a space", one("Kazzak", { ["Thrall Doomhammer"] = "x" }), 1, 1 },
      { "texts that are no non-empty strings", one("Kazzak", { A = 42, B = {}, C = false, D = "" }), 4, 4 },
      { "ratings Player Codex does not know, without a note",
        one("Kazzak", nil, { A = 2, B = "1", C = 0 / 0, D = true, E = 0.5 }), 5, 5 },
      { "a realm-less name under a bucket that is no realm", { realm = { [7] = { notes = { Thrall = "x" } } } }, 1, 1 },
      { "a 129-byte name", one("Kazzak", { [("A"):rep(129)] = "x" }), 1, 1 },
    }
    for _, case in ipairs(CASES) do
      it("MF1 " .. case[1] .. ": counted, never imported, no error", function()
        load({ cn = case[2] })
        local p = plan(case[2])
        assert.same({ case[3], case[4], 0 }, { p.found, p.skippedInvalid, #p.toImport })
        assertNoError()
      end)
    end

    it("MF2 a bucket mixing good and bad entries: the good ones import, the rest are skipped", function()
      load({ cn = one("Kazzak", { Thrall = "ok", [5] = "bad", Jaina = 3 }, { Rexxar = 1, Uther = "x" }) })
      start()
      assert.same({ "Found 5 notes in Character Notes.", green("2 will be imported."),
        muted("0 you already have will be skipped."), muted("3 unreadable entries will be skipped.") }, lines(last()))
      click(last(), 1)
      assert.equals("ok", ns.Store.Get("thrall-kazzak").comment)
      assert.equals("positive", ns.Store.Get("rexxar-kazzak").status)
      assert.equals(2, ns.Store.Count())
      assert.same({ "Imported 2 notes.", skipped(3) }, lines(last()))
      assertNoError()
    end)

    it("MF3 secret keys and values are vetted first: an unreadable key is no entry, unreadable values are invalid", function()
      local key, text, rating = secret.new("string"), secret.new("string"), secret.new("number")
      local cn = one("Kazzak", { [key] = "x", Thrall = text }, { Jaina = rating })
      load({ cn = cn })
      local p = plan(cn)
      assert.same({ 2, 2, 0 }, { p.found, p.skippedInvalid, #p.toImport })
      assert.is_true(fake.secretCalls.vetted(key))
      assert.is_true(fake.secretCalls.vetted(text))
      assert.is_true(fake.secretCalls.vetted(rating))
      assertNoError()
    end)
  end)

  -- IMP-006: "A rating without note text becomes that status with an empty comment". AceDB drops
  -- an empty defaults table at logout and SetRating alone creates exactly the first shape; a
  -- note cleared to "" while its rating stays is the second.
  describe("ratings as Character Notes saves them (IMP-006)", function()
    it("SH1 a bucket with ratings and no notes table imports each rating with an empty comment", function()
      local cn = { realm = { Kazzak = { ratings = { Rexxar = 1, Uther = -1, Valeera = 0 } } } }
      load({ cn = cn })
      local p = plan(cn)
      assert.same({ 3, 3, 0, 0 }, { p.found, #p.toImport, p.skippedInvalid, p.skippedDuplicates })
      assert.same({ "rexxar-kazzak=positive:", "uther-kazzak=negative:", "valeera-kazzak=neutral:" }, listed(p))
      assert.equals(3, found(cn))
      start()
      click(last(), 1)
      assert.same({ name = "Rexxar-Kazzak", status = "positive", comment = "", created = NOW, updated = NOW,
        source = "characternotes" }, ns.Store.Get("rexxar-kazzak"))
      assert.equals(3, ns.Store.Count())
      assertNoError()
    end)

    -- Every value of a note that is no usable text, with a rating that is one.
    for _, case in ipairs({ { "an empty note", "" }, { "a note of false", false }, { "a number", 42 }, { "a table", {} } }) do
      it("SH2 " .. case[1] .. " with a rating: one entry, the rating's status, an empty comment", function()
        local cn = one("Kazzak", { Thrall = case[2] }, { Thrall = -1 })
        load({ cn = cn })
        local p = plan(cn)
        assert.same({ 1, 1, 0, 0 }, { p.found, #p.toImport, p.skippedInvalid, p.skippedDuplicates })
        assert.same({ "thrall-kazzak=negative:" }, listed(p))
        assert.equals(1, found(cn))
        assertNoError()
      end)
    end

    it("SH3 an empty note with a rating Player Codex does not know is invalid", function()
      local cn = one("Kazzak", { Thrall = "" }, { Thrall = 0.5 })
      load({ cn = cn })
      local p = plan(cn)
      assert.same({ 1, 0, 1 }, { p.found, #p.toImport, p.skippedInvalid })
    end)
  end)

  describe("realm-less names on Retail (IMP-013)", function()
    it("RT1 a bucket 'Kazzak' entry 'Thrall' imports as thrall-kazzak, not under the player's realm", function()
      load({ cn = one("Kazzak", { Thrall = "x" }) })
      assert.equals("Argent Dawn", fake.realm)
      assert.same({ { key = "thrall-kazzak", name = "Thrall-Kazzak", status = "neutral", comment = "x",
        surnameless = false } }, plan(env.CharacterNotesDB).toImport)
    end)

    it("RT2 a written realm is kept; a blank one (spaces, hyphens, periods) takes the bucket", function()
      local cn = one("Kazzak", { Thrall = "x", ["Jaina-ArgentDawn"] = "x", ["Rexxar - Aman'Thul"] = "x",
        ["Uther-"] = "x", ["Varian - "] = "x", ["Anduin-."] = "x" })
      load({ cn = cn })
      local out = {}
      for _, e in ipairs(plan(cn).toImport) do out[#out + 1] = e.key .. "|" .. e.name end
      table.sort(out)
      assert.same({ "anduin-kazzak|Anduin-Kazzak", "jaina-argentdawn|Jaina-ArgentDawn", "rexxar-aman'thul|Rexxar-Aman'Thul",
        "thrall-kazzak|Thrall-Kazzak", "uther-kazzak|Uther-Kazzak", "varian-kazzak|Varian-Kazzak" }, out)
    end)

    it("RT3 a bucket's realm loses its spaces and hyphens, as GetNormalizedRealmName gives it", function()
      local cn = { realm = { ["Argent Dawn"] = { notes = { Anduin = "x" } }, ["Azjol-Nerub"] = { notes = { Anub = "x" } } } }
      load({ cn = cn })
      local keys = {}
      for _, e in ipairs(plan(cn).toImport) do keys[#keys + 1] = e.key end
      assert.same({ "anduin-argentdawn", "anub-azjolnerub" }, keys)
    end)
  end)

  describe("nothing is written before the player confirms (IMP-004)", function()
    it("NW1 Plan reads the store and writes nothing", function()
      load({ cn = fixture("retail"), notes = { ["thrall-kazzak"] = note("negative", "mine") } })
      local before = deepcopy(db())
      local writes = { ui.spy(ns.Store, "Save"), ui.spy(ns.Store, "Delete"), ui.spy(ns.Store, "SetSetting") }
      local gets = ui.spy(ns.Store, "Get")
      local p = plan(env.CharacterNotesDB)
      for _, w in ipairs(writes) do assert.equals(0, w.n) end
      assert.is_true(gets.n > 0)
      assert.equals(1, p.skippedExisting)
      assert.same(before, db())
    end)

    it("NW2 Plan asks the store it is given, once per new key", function()
      load({ cn = one("Kazzak", { Thrall = "x", ["Thrall-Kazzak"] = "y" }) })
      local asked = {}
      local rows, tally = read(env.CharacterNotesDB)
      local p = ns.Import.Plan(rows, tally, { Get = function(k) asked[#asked + 1] = k; return {} end }, {})
      assert.same({ "thrall-kazzak" }, asked)
      assert.same({ 2, 0, 1, 1, 0 }, counts(p))
    end)

    it("NW3 the preview, Cancel and Esc write nothing; Import writes", function()
      load({ cn = fixture("retail") })
      local before = deepcopy(db())
      start()
      assert.same(before, db())
      click(last(), 2)
      assert.is_nil(preview())
      start()
      assert.equals("window", fake.escape())
      assert.is_nil(preview())
      assert.same(before, db())
      start()
      click(last(), 1)
      assert.equals(7, ns.Store.Count())
    end)

    it("NW4 a note saved while the preview is open is not overwritten", function()
      load({ cn = one("Kazzak", { Thrall = "a", Jaina = "b" }) })
      start()
      ns.Store.Save("thrall-kazzak", { status = "negative", comment = "mine" })
      click(last(), 1)
      local kept = ns.Store.Get("thrall-kazzak")
      assert.same({ "mine", "codex", "negative" }, { kept.comment, kept.source, kept.status })
      assert.equals("b", ns.Store.Get("jaina-kazzak").comment)
      assert.same({ "Imported 1 note.", skipped(1) }, lines(last()))
    end)

    it("NW5 a restriction that starts while the preview is open: Import writes nothing", function()
      load({ cn = fixture("retail") })
      local before = deepcopy(db())
      start()
      lock()
      click(last(), 1)
      assert.same(before, db())
      assert.same({}, fake.shownPopups())
      assert.is_nil(ns.Import.Apply(plan(env.CharacterNotesDB)))
      assert.same(before, db())
    end)
  end)

  describe("button states (the Settings block)", function()
    it("ST1 loaded: enabled with the found count in Lifted Green; a click opens the preview", function()
      load({ cn = fixture("retail") })
      show()
      assert.is_true(button():IsEnabled())
      assert.equals("10 notes found in Character Notes", reason().text)
      assert.same(token("status-positive-text"), reasonColor())
      fake.click(button())
      assert.equals("PLAYERCODEX_IMPORT", last().which)
    end)

    it("ST2 not loaded: disabled with the \"?\" sentence in Warm Muted (no source enabled); a click opens nothing", function()
      load({ cn = fixture("retail"), loaded = false })
      show()
      assert.is_false(button():IsEnabled())
      assert.equals(HINT, reason().text)
      assert.same(token("muted-warm"), reasonColor())
      fake.click(button())
      assert.same({}, fake.shownPopups())
    end)

    it("ST3 flips to the amber paused reason on a restriction (source not asked), and back when it ends", function()
      load({ cn = fixture("retail") })
      show()
      local asked = ui.spy(ns.Import.Source, "State")
      lock()
      assert.is_false(button():IsEnabled())
      assert.equals(PAUSED, reason().text)
      assert.same(token("status-neutral-text"), reasonColor())
      assert.equals(0, asked.n)
      unlock()
      assert.equals(1, asked.n)
      assert.is_true(button():IsEnabled())
      assert.equals("10 notes found in Character Notes", reason().text)
    end)

    it("ST4 counts on each display, never cached; one note reads in the singular", function()
      load({ cn = one("Kazzak", { Thrall = "x" }) })
      show()
      assert.equals("1 note found in Character Notes", reason().text)
      env.CharacterNotesDB.realm.Kazzak.notes.Jaina = "y"
      fake.settings.close()
      show()
      assert.equals("2 notes found in Character Notes", reason().text)
    end)

    it("ST5 nothing found: disabled, '0 notes found in Character Notes' in Warm Muted", function()
      load({ cn = one("Kazzak", {}) })
      show()
      assert.is_false(button():IsEnabled())
      assert.equals("0 notes found in Character Notes", reason().text)
      assert.same(token("muted-warm"), reasonColor())
    end)

    it("ST6 State: false alone while locked; false and the not-loaded reason, no tone, when not loaded", function()
      load({ cn = fixture("retail") })
      local function State() return ns.Import.Source.State("characternotes") end
      lock()
      assert.same({ n = 1, false }, { n = select("#", State()), State() })
      load({ cn = fixture("retail"), loaded = false })
      assert.same({ n = 2, false, NOT_LOADED }, { n = select("#", State()), State() })
      assert.same({ n = 1, false }, { n = select("#", ns.Import.Source.State("nosuchsource")),
        ns.Import.Source.State("nosuchsource") })
    end)

    for _, case in ipairs({ { "a string", "CharacterNotes" }, { "a number", 42 }, { "true", true },
      { "a function", function() end } }) do
      it("ST7 a CharacterNotesDB that is " .. case[1] .. " while the addon is loaded: enabled, 0 found, nothing to import", function()
        load({ cn = case[2] })
        assert.is_true(ns.Import.Source.List()[1].enabled)
        assert.same({ false, "0 notes found in Character Notes" }, { ns.Import.Source.State("characternotes") })
        start()
        assert.same({}, fake.shownPopups())
        assertNoError()
      end)
    end
  end)

  describe("containment (DR-005)", function()
    local function opts(fail) return { ns = ns, env = env, fail = fail } end

    it("CT1 a failing save inside Import is contained; the popup closes", function()
      load({ cn = fixture("retail") })
      start()
      local p = last()
      contained.assert_contained(function() click(p, 1) end, opts({ { ns.Store, "Save" } }))
      assert.is_false(p.frame:IsShown())
      assert.same({}, fake.shownPopups())
    end)

    it("CT2 a failing plan on the button's click is contained; no popup", function()
      load({ cn = fixture("retail") })
      show()
      contained.assert_contained(function() fake.click(button()) end, opts({ { ns.Import, "Plan" } }))
      assert.same({}, fake.shownPopups())
    end)

    it("CT3 a failing State is contained; the button stays disabled with no line", function()
      load({ cn = fixture("retail") })
      contained.assert_contained(show, opts({ { ns.Import.Source, "State" } }))
      assert.is_false(button():IsEnabled())
      assert.equals("", reason().text)
    end)

    it("CT3b a failing List is contained; the block stays hidden", function()
      load({ cn = fixture("retail") })
      contained.assert_contained(show, opts({ { ns.Import.Source, "List" } }))
      assert.is_false(block():IsShown())
    end)

    it("CT4 every handler the game calls is a Guard.Safe wrapper; the report has none", function()
      load({ cn = fixture("retail") })
      start()
      ns.Dialogs.ImportDone(1, 0)
      assert.is_true(ns.Guard.IsWrapped(last().frame.ImportButton:GetScript("OnClick")))
      assert.is_true(ns.Guard.IsWrapped(ns.Import.Source.List))
      assert.is_true(ns.Guard.IsWrapped(ns.Import.Source.State))
      assert.is_true(ns.Guard.IsWrapped(ns.Import.Source.Start))
      local result = fake.popupDialogs.PLAYERCODEX_IMPORT_RESULT
      assert.is_nil(result.OnAccept)
      assert.is_nil(result.OnCancel)
    end)
  end)

  describe("the preview (DESIGN.md Settings and Import)", function()
    it("PV1 a line per reason above 0, Import then Cancel, closes on Esc, shows while dead", function()
      load({ cn = fixture("retail"), notes = { ["thrall-kazzak"] = note("positive", "mine") } })
      fake.dead = true
      start()
      local p = last()
      assert.equals("PLAYERCODEX_IMPORT", p.which)
      -- 1.3.1: a window (UI/ImportPreview.lua): Cancel, then Import on the right; Esc closes it
      assert.same({ "Import", "Cancel" }, { p.frame.ImportButton:GetText(), p.frame.CancelButton:GetText() })
      assert.same({ "Found 10 notes in Character Notes.", green("6 will be imported."),
        muted("1 you already have will be skipped."), muted("2 duplicates will be skipped."),
        muted("1 unreadable entry will be skipped.") }, lines(p))
    end)

    it("PV2 its lines and buttons come from the locale", function()
      load({ cn = fixture("retail") })
      ns.Locale._use("deDE")
      ns.Locale.register("deDE", {
        ["Found %d notes in %s."] = { one = "%d Notiz in %s.", other = "%2$s: %1$d Notizen." },
        ["%d will be imported."] = { one = "%d wird importiert.", other = "%d werden importiert." },
        ["%d you already have will be skipped."] = { one = "%d vorhanden.", other = "%d vorhanden (alle)." },
        ["%d duplicates will be skipped."] = { one = "%d Duplikat.", other = "%d Duplikate." },
        ["%d unreadable entries will be skipped."] = { one = "%d unlesbar.", other = "%d unlesbar (alle)." },
        Import = "Importieren", Cancel = "Abbrechen",
      })
      start()
      assert.same({ "Character Notes: 10 Notizen.", green("7 werden importiert."), muted("0 vorhanden (alle)."),
        muted("2 Duplikate."), muted("1 unlesbar.") }, lines(last()))
      local f = last().frame
      assert.same({ "Importieren", "Abbrechen" }, { f.ImportButton:GetText(), f.CancelButton:GetText() })
    end)

    it("PV3 every line says its meaning without colour", function()
      load({ cn = fixture("retail") })
      start()
      local plain = last().text:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")
      assert.equals("Found 10 notes in Character Notes.\n7 will be imported.\n0 you already have will be skipped.\n"
        .. "2 duplicates will be skipped.\n1 unreadable entry will be skipped.", plain)
    end)

    it("PV4 one note reads in the singular", function()
      load({ cn = one("Kazzak", { Thrall = "x" }) })
      start()
      assert.same({ "Found 1 note in Character Notes.", green("1 will be imported."),
        muted("0 you already have will be skipped.") }, lines(last()))
    end)
  end)

  describe("nothing new, and the summary", function()
    it("NO1 nothing importable for more reasons than the codex: \"Nothing new to import.\" and the reason lines above 0, a single Okay, closed by Esc", function()
      load({ cn = one("Kazzak", { Thrall = "x" }, { Jaina = 2 }), notes = { ["thrall-kazzak"] = note("neutral", "") } })
      start()
      local p = last()
      assert.equals("PLAYERCODEX_IMPORT_RESULT", p.which)
      assert.same({ "Nothing new to import.", muted("1 you already have will be skipped."),
        muted("1 unreadable entry will be skipped.") }, lines(p))
      assert.equals("Okay", p.button1)
      assert.is_nil(p.button2)
      assert.is_true(fake.popupDialogs.PLAYERCODEX_IMPORT_RESULT.hideOnEscape)
      assert.is_true(fake.escapePopups())
      assert.same({}, fake.shownPopups())
    end)

    it("NO2 one existing note reads in the singular", function()
      load({ cn = one("Kazzak", { Thrall = "x" }), notes = { ["thrall-kazzak"] = note("neutral", "") } })
      start()
      assert.equals("Nothing new to import. Your 1 note is already in your codex.", last().text)
    end)

    it("NO3 the report shows while the player is dead or a ghost (whileDead)", function()
      load({ cn = one("Kazzak", { Thrall = "x", Jaina = "y" }), notes = { ["thrall-kazzak"] = note("neutral", "") } })
      fake.dead = true
      start()
      click(last(), 1)
      local p = last()
      assert.equals("PLAYERCODEX_IMPORT_RESULT", p.which)
      assert.same({ "Imported 1 note.", skipped(1) }, lines(p))
      start()
      assert.equals("Nothing new to import. All 2 notes are already in your codex.", last().text)
      assert.is_true(fake.popupDialogs.PLAYERCODEX_IMPORT_RESULT.whileDead)
    end)

    it("NO4 nothing new from duplicates alone: no \"already in your codex\" claim, the duplicates line, no 0 lines", function()
      load({ cn = one("Kazzak", { Thrall = "x", ["Thrall-Kazzak"] = "y" }), notes = { ["thrall-kazzak"] = note("neutral", "") } })
      start()
      assert.same({ "Nothing new to import.", muted("1 you already have will be skipped."),
        muted("1 duplicate will be skipped.") }, lines(last()))
    end)

    it("NO5 Start with nothing found at all shows no popup (nothing to report)", function()
      load({ cn = one("Kazzak", {}) })
      start()
      assert.same({}, fake.shownPopups())
    end)

    it("SU1 Forever: the summary counts imported and skipped, with Okay alone", function()
      load({ client = "forever", cn = fixture("forever") })
      start()
      click(last(), 1)
      local p = last()
      assert.equals("PLAYERCODEX_IMPORT_RESULT", p.which)
      assert.same({ "Imported 7 notes.", skipped(3) }, lines(p))
      assert.equals("Okay", p.button1)
      assert.is_nil(p.button2)
      assert.equals("Sells portals", ns.Store.Get("ysolde").comment)
      assert.equals("negative", ns.Store.Get("garrosh hellscream").status)
    end)
  end)

  -- 1.3.0 (TASK-053; the owner): a player the codex has is skipped when the source rates them the
  -- same or better, and becomes a conflict, the player's to decide, when it rates them worse.
  describe("CF the conflict rule", function()
    local AMBER = design.color("status-neutral-text")
    local function amber(s) return "|cff" .. AMBER .. s .. "|r" end
    local CLIENT = { id = "retail", surnames = false }
    local function storeWith(notes)
      return { Get = function(k) return notes[k] end }
    end

    it("CF-plan a worse rating is a conflict; the same or better is skipped", function()
      load({})
      local notes = {
        ["thrall-argentdawn"] = note("positive", "Healed us."),
        ["jaina-argentdawn"] = note("negative", "Ninja."),
        ["anduin-argentdawn"] = note("neutral", "Fine."),
      }
      local p = ns.Import.Plan({
        { name = "Thrall", status = "negative", comment = "Ninja-looted." },
        { name = "Jaina", status = "positive", comment = "Nice." },
        { name = "Anduin", status = "neutral", comment = "Same." },
        { name = "Garrosh", status = "negative" },
      }, {}, storeWith(notes), CLIENT)
      assert.same({ { key = "thrall-argentdawn", name = "Thrall-ArgentDawn",
        mine = { status = "positive", comment = "Healed us." }, theirs = { status = "negative", comment = "Ninja-looted." } } },
        p.conflicts)
      assert.equals(2, p.skippedExisting)
      assert.equals(1, #p.toImport)
      assert.equals(4, p.found)
      assert.same({ negative = 1, neutral = 2, positive = 3 }, ns.Import.RANK)
    end)

    -- TASK-053 (1.3.0): a shared note brings its class, race, level and guild, and a received list
    -- marks what it adds (Store's from and list); the addons' rows have none of these.
    it("SH-plan carries a row's details (class, race, level, guild) when readable, and drops bad ones", function()
      load({})
      local p = ns.Import.Plan({
        { name = "Thrall", status = "negative", details = { class = "SHAMAN", race = "Orc", level = 60, guild = "Horde Elite" } },
        { name = "Jaina", status = "neutral", details = { class = 7, race = ("R"):rep(200), level = 1.5, guild = "" } },
        { name = "Anduin", status = "positive" },
      }, {}, storeWith({}), CLIENT)
      assert.same({ key = "thrall-argentdawn", name = "Thrall-ArgentDawn", status = "negative", comment = "",
        surnameless = false, class = "SHAMAN", race = "Orc", level = 60, guild = "Horde Elite" }, p.toImport[1])
      assert.same({ key = "jaina-argentdawn", name = "Jaina-ArgentDawn", status = "neutral", comment = "",
        surnameless = false }, p.toImport[2])
      assert.same({ key = "anduin-argentdawn", name = "Anduin-ArgentDawn", status = "positive", comment = "",
        surnameless = false }, p.toImport[3])
    end)

    it("SH-apply saves the details and the list's mark with the source; without a mark, none", function()
      load({})
      local p = ns.Import.Plan({ { name = "Thrall", status = "negative", comment = "Ninja.", details = { class = "SHAMAN",
        race = "Orc", level = 60, guild = "Horde Elite" } } }, {}, ns.Store, CLIENT)
      assert.equals(1, ns.Import.Apply(p, "shared", { from = "Mirelle-ArgentDawn", list = "abcdef-1234" }))
      local n = ns.Store.Get("thrall-argentdawn")
      assert.same({ "shared", "Mirelle-ArgentDawn", "abcdef-1234", "SHAMAN", "Orc", 60, "Horde Elite", "Ninja." },
        { n.source, n.from, n.list, n.class, n.race, n.level, n.guild, n.comment })
      local q = ns.Import.Plan({ { name = "Jaina", status = "neutral" } }, {}, ns.Store, CLIENT)
      assert.equals(1, ns.Import.Apply(q, "characternotes"))
      local j = ns.Store.Get("jaina-argentdawn")
      assert.same({ "characternotes" }, { j.source, j.from, j.list })
    end)

    it("CF-confirm the preview adds the conflicts in Lifted Amber after the skipped line", function()
      load({ cn = one("Kazzak", { Thrall = "x" }, { Thrall = -1 }), notes = { ["thrall-kazzak"] = note("positive", "mine") } })
      start()
      assert.equals("PLAYERCODEX_IMPORT", last().which)
      assert.same({ "Found 1 note in Character Notes.", green("0 will be imported."),
        muted("0 you already have will be skipped."), amber("1 you rate better: you choose.") }, lines(last()))
    end)

    it("CF-flow Import with conflicts opens the conflict pages with the addon's name", function()
      load({ cn = one("Kazzak", { Thrall = "x", Jaina = "y" }, { Thrall = -1, Jaina = -1 }), notes = { ["thrall-kazzak"] = note("positive", "mine") } })
      local shown = {}
      ns.Conflicts = { Show = function(list, label) shown[#shown + 1] = { list = list, label = label } return true end }
      start()
      click(last(), 1)
      assert.equals(1, #shown)
      assert.equals("Character Notes", shown[1].label)
      assert.equals("thrall-kazzak", shown[1].list[1].key)
      assert.equals("negative", ns.Store.Get("jaina-kazzak").status) -- the new one imported
      assert.equals("positive", ns.Store.Get("thrall-kazzak").status) -- the conflict untouched until a page decides
    end)
  end)

  describe("plan rules", function()
    it("PL1 notes and ratings meet per name; -1/0/1 map to negative/neutral/positive (IMP-006)", function()
      local cn = one("Kazzak", { A = "a", B = "b", C = "c", D = "d" }, { A = -1, B = 0, C = 1, E = 1 })
      load({ cn = cn })
      assert.same({ "a-kazzak=negative:a", "b-kazzak=neutral:b", "c-kazzak=positive:c", "d-kazzak=neutral:d",
        "e-kazzak=positive:" }, listed(plan(cn)))
    end)

    it("PL2 Forever: case and separator variants are one key; the first bucket in byte order wins (IMP-008)", function()
      local cn = { realm = {
        PvP = { notes = { ["Thrall Doomhammer"] = "pvp", ["thrall-doomhammer"] = "typed" } },
        Hardcore = { notes = { ["THRALL DOOMHAMMER"] = "hardcore" } },
      } }
      load({ client = "forever", cn = cn })
      local p = plan(cn, "forever")
      assert.same({ 3, 1, 0, 2, 0 }, counts(p))
      assert.same({ "thrall doomhammer", "THRALL DOOMHAMMER", "hardcore" },
        { p.toImport[1].key, p.toImport[1].name, p.toImport[1].comment })
    end)

    it("PL3 an invalid entry never hides a later valid one with the same key", function()
      local cn = one("Kazzak", { Thrall = "x" }, { THRALL = 9 })
      load({ cn = cn })
      assert.same({ 2, 1, 0, 0, 1 }, counts(plan(cn)))
    end)

    -- Replaces the catalog's CI39 (an invalid entry's line in Plan, unreachable since TASK-040
    -- moved the checks into entryOf): invalid rows of every kind, walked past, hide nothing.
    it("PL3b an invalid row of any kind (false, a number, a bad status) never hides a later valid one", function()
      load({ cn = one("Kazzak", {}) })
      local p = ns.Import.Plan({ false, 42, { name = "Thrall", second = "Kazzak", status = "great" }, "x",
        { name = "Thrall", second = "Kazzak", status = "positive", comment = "valid" } }, {}, ns.Store, { id = "retail", surnames = false })
      assert.same({ 5, 1, 0, 0, 4 }, counts(p))
      assert.equals("thrall-kazzak", p.toImport[1].key)
      assert.equals("valid", p.toImport[1].comment)
    end)

    it("PL4 the first occurrence of a codex key is existing, the next a duplicate", function()
      local cn = one("Kazzak", { Thrall = "x", ["Thrall-Kazzak"] = "y" })
      load({ cn = cn, notes = { ["thrall-kazzak"] = note("neutral", "") } })
      assert.same({ 2, 0, 1, 1, 0 }, counts(plan(cn)))
    end)

    it("PL5 Forever: a surname-less name keeps its own key and is flagged (IMP-009)", function()
      local cn = one("PvE", { Ysolde = "y", ["Jaina-Proudmoore"] = "j" })
      load({ client = "forever", cn = cn })
      assert.same({
        { key = "jaina proudmoore", name = "Jaina Proudmoore", status = "neutral", comment = "j", surnameless = false },
        { key = "ysolde", name = "Ysolde", status = "neutral", comment = "y", surnameless = true },
      }, plan(cn, "forever").toImport)
    end)

    it("PL6 Forever: a bucket is no realm, whatever it holds", function()
      local cn = { realm = { [7] = { notes = { ["Thrall Doomhammer"] = "x" } } } }
      load({ client = "forever", cn = cn })
      local p = plan(cn, "forever")
      assert.equals(1, #p.toImport)
      assert.equals("thrall doomhammer", p.toImport[1].key)
    end)

    it("PL7 reads only the buckets' notes and ratings, never the other sections or the old backups", function()
      local cn = {
        realm = { Kazzak = { removedSpacesFromRealm = true, oldNotes = { Thrall = "x" }, oldRatings = { Thrall = 1 } } },
        profiles = { Default = { notes = { Jaina = "y" } } },
        global = { data = { Anduin = "z" } },
      }
      load({ cn = cn })
      assert.same({ 0, 0, 0, 0, 0 }, counts(plan(cn)))
      assert.equals(0, found(cn))
    end)

    it("PL8 a long note is cut to 1000 characters by the store", function()
      local cn = one("Kazzak", { Thrall = ("\195\169"):rep(1500) })
      load({ cn = cn })
      assert.equals(1, ns.Import.Apply(plan(cn)))
      assert.equals(("\195\169"):rep(1000), ns.Store.Get("thrall-kazzak").comment)
    end)

    for _, f in ipairs({ { "forever", "forever" }, { "retail", "retail" }, { "retail42", "retail" } }) do
      it("PL9 " .. f[1] .. ": found is the sum of the six outcomes, and State agrees", function()
        local cn = fixture(f[1])
        load({ client = f[2], cn = cn })
        local p = plan(cn, f[2])
        assert.equals(p.found, #p.toImport + p.skippedExisting + p.skippedDuplicates + p.skippedInvalid
          + p.skippedShared + p.skippedIgnored)
        assert.equals(p.found, #p.toImport + p.skippedExisting + p.skippedDuplicates + p.skippedInvalid)
        assert.equals(p.found, found(cn))
      end)
    end

    it("PL10 a 128-byte realm-less name imports", function()
      local cn = one("Kazzak", { [("A"):rep(128)] = "x" })
      load({ cn = cn })
      assert.same({ 1, 1, 0, 0, 0 }, counts(plan(cn)))
    end)

    it("PL11 Forever: string buckets come before the rest, so a ruleset's note wins over an odd bucket's", function()
      local cn = { realm = { [7] = { notes = { ["Thrall Doomhammer"] = "seven" } },
        PvE = { notes = { ["Thrall Doomhammer"] = "pve" } } } }
      load({ client = "forever", cn = cn })
      local p = plan(cn, "forever")
      assert.same({ 2, 1, 0, 1, 0 }, counts(p))
      assert.equals("pve", p.toImport[1].comment)
    end)

    it("PL12 Apply counts only the saves the store accepts", function()
      load({ cn = one("Kazzak", { Thrall = "x" }) })
      local refused = { toImport = { { key = "", name = "Nobody", status = "neutral", comment = "x" } } }
      assert.equals(0, ns.Import.Apply(refused))
      assert.equals(0, ns.Store.Count())
    end)

    it("PL12b Apply goes on after a save the store refuses: the entries behind it are saved", function()
      load({ cn = one("Kazzak", { Thrall = "x" }) })
      local plan = { toImport = {
        { key = "", name = "Nobody", status = "neutral", comment = "x" },
        { key = "thrall-kazzak", name = "Thrall-Kazzak", status = "positive", comment = "kept" },
        { key = "", name = "Nobody", status = "neutral", comment = "x" },
        { key = "jaina-kazzak", name = "Jaina-Kazzak", status = "negative", comment = "" },
      } }
      assert.equals(2, ns.Import.Apply(plan))
      assert.equals("kept", ns.Store.Get("thrall-kazzak").comment)
      assert.equals("negative", ns.Store.Get("jaina-kazzak").status)
      assert.equals(2, ns.Store.Count())
    end)

    it("PL12c Apply answers 0 for a plan with nothing to import; only a restriction answers nil", function()
      load({ cn = one("Kazzak", { Thrall = "x" }) })
      assert.equals(0, ns.Import.Apply({ toImport = {} }))
      lock()
      assert.is_nil(ns.Import.Apply({ toImport = {} }))
    end)

    it("PL13 Forever without regional names plans in Names' realm form: the bucket is the realm", function()
      load({ client = "forever", login = false, cn = one("Kazzak", { Ysolde = "y" }) })
      fake.regionalNames = false
      fake.fire("ADDON_LOADED", "PlayerCodex", false)
      fake.fire("PLAYER_LOGIN")
      start()
      click(last(), 1)
      assert.equals("y", ns.Store.Get("ysolde-kazzak").comment)
      assert.equals(1, ns.Store.Count())
    end)
  end)

  describe("fixtures", function()
    local function summary(p)
      local out = {}
      for _, e in ipairs(p.toImport) do out[#out + 1] = e.key .. "=" .. e.status end
      return { p.found, p.skippedExisting, p.skippedDuplicates, p.skippedInvalid, out }
    end

    it("FX1 Forever", function()
      local cn = fixture("forever")
      load({ client = "forever", cn = cn })
      assert.same({ 10, 0, 2, 1, { "anduin wrynn=neutral", "thrall doomhammer=neutral", "garrosh hellscream=negative",
        "jaina proudmoore=positive", "rexxar misha=neutral", "ysolde=neutral", "illidan stormrage=negative" } },
        summary(plan(cn, "forever")))
    end)

    it("FX2 Retail", function()
      local cn = fixture("retail")
      load({ cn = cn })
      assert.same({ 10, 0, 2, 1, { "rexxar-aman'thul=neutral", "anduin-argentdawn=positive", "jaina-argentdawn=negative",
        "garrosh-draenor=negative", "thrall-kazzak=positive", "valeera-kazzak=neutral",
        "illidan-twistingnether=negative" } }, summary(plan(cn)))
    end)
  end)

  describe("while Blizzard restricts addons (SAFE-009)", function()
    -- Guard.CanRead, every Names, Store and Dialogs function, Import.Plan/Apply and the
    -- Character Notes source's Read.
    local function spies()
      local s = { CanRead = ui.spy(ns.Guard, "CanRead") }
      for _, mod in ipairs({ { "Names", ns.Names }, { "Store", ns.Store }, { "Dialogs", ns.Dialogs },
        { "ImportPreview", ns.ImportPreview } }) do
        local keys = {}
        for k, v in pairs(mod[2]) do if type(v) == "function" then keys[#keys + 1] = k end end
        for _, k in ipairs(keys) do s[mod[1] .. "." .. k] = ui.spy(mod[2], k) end
      end
      for _, k in ipairs({ "Plan", "Apply" }) do s["Import." .. k] = ui.spy(ns.Import, k) end
      s.Read = ui.spy(ns.Import.SOURCES[1], "Read")
      return s
    end
    local function total(s)
      local n = 0
      for _, spy in pairs(s) do n = n + spy.n end
      return n
    end
    -- Calls of Lua's own type, next and rawget with the Character Notes table.
    local function touches(cn)
      local n = { 0 }
      for _, k in ipairs({ "type", "next", "rawget" }) do
        local real = env[k]
        env[k] = function(v, ...)
          if rawequal(v, cn) then n[1] = n[1] + 1 end
          return real(v, ...)
        end
      end
      return n
    end

    it("LK1 locked: nothing reads CharacterNotesDB, no Names, Store, Dialogs or plan call", function()
      local cn = fixture("retail")
      load({ cn = cn })
      lock()
      local s, n = spies(), touches(cn)
      start()
      assert.same({ false }, { ns.Import.Source.State("characternotes") })
      assert.is_false(ns.Import.Source.List()[1].enabled)
      assert.equals(0, total(s))
      assert.equals(0, n[1])
      assert.same({}, fake.shownPopups())
    end)

    it("LK2 unlocked control: the same calls read it, plan and preview", function()
      local cn = fixture("retail")
      load({ cn = cn })
      local s, n = spies(), touches(cn)
      assert.is_true((ns.Import.Source.State("characternotes")))
      start()
      assert.equals(2, s.Read.n) -- State, then Start: each reads at the time it is asked
      assert.equals(1, s["Import.Plan"].n)
      assert.equals(1, s["ImportPreview.Show"].n)
      assert.is_true(s.CanRead.n > 0)
      assert.is_true(n[1] >= 2)
    end)
  end)

  describe("bounded cost (NFR-009)", function()
    local function big(n)
      local notes = {}
      for i = 1, n do notes["Player" .. i] = "note " .. i end
      return one("Kazzak", notes)
    end

    it("BG1 5000 entries plan within the budget", function()
      local cn = big(5000)
      load({ cn = cn })
      local done, p = budget.within(function() return plan(cn) end, 1e7)
      assert.is_true(done)
      assert.same({ 5000, 5000, 0 }, { p.found, #p.toImport, p.skippedInvalid })
    end)

    it("BG2 reading stops at MAX_READS keys, the bucket key included", function()
      local cn = big(1000)
      load({ cn = cn })
      assert.equals(20000, ns.Import.MAX_READS)
      ns.Import.MAX_READS = 100
      assert.equals(99, plan(cn).found)
      assert.equals(99, found(cn))
    end)

    it("BG3 20100 entries: the first 19999 within the budget", function()
      local cn = big(20100)
      load({ cn = cn })
      local done, p = budget.within(function() return plan(cn) end, 3e7)
      assert.is_true(done)
      assert.same({ 19999, 19999 }, { p.found, #p.toImport })
    end)

    it("BG4 no metamethod runs: every table's __index loops forever", function()
      local trap = { __index = function() while true do end end }
      local function trapped(t) return setmetatable(t, trap) end
      local cn = trapped({ realm = trapped({
        Kazzak = trapped({ notes = trapped({ Thrall = "x", Solo = "z" }), ratings = trapped({ Thrall = 1, Jaina = 1 }) }),
        Draenor = trapped({ notes = trapped({ Garrosh = "y" }) }),
      }) })
      load({ cn = cn })
      local done, p = budget.within(function() return plan(cn) end)
      assert.is_true(done)
      assert.same({ 4, 4 }, { p.found, #p.toImport })
      local done2, empty = budget.within(function() return plan(trapped({})) end)
      assert.is_true(done2)
      assert.equals(0, empty.found)
      env.CharacterNotesDB = cn
      local done3, enabled = budget.within(function() return ns.Import.Source.State("characternotes") end)
      assert.is_true(done3)
      assert.is_true(enabled)
      assertNoError()
    end)

    it("BG5 a table holding itself ends", function()
      local bucket = {}
      bucket.notes, bucket.ratings = bucket, bucket
      local realm = { Kazzak = bucket }
      realm.Loop = realm
      local cn = { realm = realm }
      load({ cn = cn })
      local done, p = budget.within(function() return plan(cn) end)
      assert.is_true(done)
      assert.equals(0, #p.toImport)
      assertNoError()
    end)

    it("BG6 a megabyte name or bucket is refused before Names sees it", function()
      local long = ("A"):rep(2 ^ 20)
      local cn = { realm = { Kazzak = { notes = { [long] = "x" } }, [long] = { notes = { Thrall = "x" } } } }
      load({ cn = cn })
      local key, parts = ui.spy(ns.Names, "Key"), ui.spy(ns.Names, "FromParts")
      local p = plan(cn)
      assert.same({ 2, 2 }, { p.found, p.skippedInvalid })
      assert.same({ 0, 0 }, { key.n, parts.n })
    end)

    it("BG7 a megabyte of continuation bytes saves in bounded time, cut to 4000 bytes", function()
      local cn = one("Kazzak", { Thrall = "a" .. ("\128"):rep(2 ^ 20) })
      load({ cn = cn })
      local p = plan(cn)
      local done, imported = budget.within(function() return ns.Import.Apply(p) end)
      assert.is_true(done)
      assert.equals(1, imported)
      assert.equals(4000, #ns.Store.Get("thrall-kazzak").comment)
    end)

    -- MAX_READS lowered, so a few hundred entries exercise what 20000 would. Every key read
    -- from Character Notes costs one: the buckets first, then in each bucket its notes, then
    -- its ratings (a ratings key its notes table has too included), buckets and names in byte
    -- order. Exact counts, not only "it finished": budget.within raises from a hook that a
    -- pcall inside Guard.CanRead can swallow (plan D8).
    -- n names "<prefix>1" ... "<prefix>n", each with value.
    local function table_of(prefix, n, value)
      local t = {}
      for i = 1, n do t[prefix .. i] = value end
      return t
    end
    -- Plan and Count over cn with MAX_READS = max, both within the instruction budget, never
    -- raising: Plan's plan (its found, and Count, are what was read).
    local function limited(cn, max)
      ns.Import.MAX_READS = max
      local done, p = budget.within(function() return plan(cn) end, 5e6)
      assert.is_true(done)
      local done2, counted = budget.within(function() return found(cn) end, 5e6)
      assert.is_true(done2)
      assert.equals(p.found, counted)
      assertNoError()
      return p
    end
    -- How many of the plan's entries each realm suffix has.
    local function per(p, ...)
      local out = {}
      for i, suffix in ipairs({ ... }) do
        out[i] = 0
        for _, e in ipairs(p.toImport) do
          if e.key:sub(-#suffix) == suffix then out[i] = out[i] + 1 end
        end
      end
      return out
    end

    it("BG8 the limit is shared by all buckets: two buckets of 80 notes read 98 (2 bucket keys, 80, then 18)", function()
      local cn = { realm = { ["Argent Dawn"] = { notes = table_of("A", 80, "a") }, Kazzak = { notes = table_of("K", 80, "k") } } }
      load({ cn = cn })
      local p = limited(cn, 100)
      assert.same({ 98, 98 }, { p.found, #p.toImport })
      assert.same({ 80, 18 }, per(p, "-argentdawn", "-kazzak"))
    end)

    it("BG9 a ratings table's keys are charged: the next bucket gets only what is left", function()
      local cn = { realm = {
        ["Argent Dawn"] = { notes = table_of("N", 10, "n"), ratings = table_of("R", 200, 1) },
        Kazzak = { notes = table_of("K", 50, "k") },
      } }
      load({ cn = cn })
      local p = limited(cn, 100)
      -- 2 bucket keys, 10 notes, then the other 88 reads are ratings: nothing is left for Kazzak.
      assert.same({ 98, 98 }, { p.found, #p.toImport })
      assert.same({ 98, 0 }, per(p, "-argentdawn", "-kazzak"))
    end)

    it("BG10 a ratings key the notes table has is still a read", function()
      local cn = { realm = {
        ["Argent Dawn"] = { notes = table_of("N", 30, "n"), ratings = table_of("N", 30, 1) },
        Kazzak = { notes = table_of("K", 80, "k") },
      } }
      load({ cn = cn })
      local p = limited(cn, 100)
      -- 2 bucket keys, 30 notes, 30 ratings (their own names, so no new entry), 38 left for Kazzak.
      assert.same({ 68, 68 }, { p.found, #p.toImport })
      assert.same({ 30, 38 }, per(p, "-argentdawn", "-kazzak"))
    end)

    it("BG11 more buckets than the limit: the bucket keys use it all and no name is read", function()
      local realm = {}
      for i = 1, 150 do realm[("Realm%03d"):format(i)] = { notes = { Thrall = "x" } } end
      local cn = { realm = realm }
      load({ cn = cn })
      local p = limited(cn, 100)
      assert.same({ 0, 0, 0 }, { p.found, #p.toImport, p.skippedInvalid })
    end)

    it("BG12 fewer buckets than the limit: the names get the rest, buckets in byte order", function()
      local realm = {}
      for i = 1, 90 do realm[("Realm%03d"):format(i)] = { notes = { Thrall = "x" } } end
      local cn = { realm = realm }
      load({ cn = cn })
      local p = limited(cn, 100)
      local keys = {}
      for i = 1, 10 do keys[i] = ("thrall-realm%03d=neutral:x"):format(i) end
      assert.same({ 10, 10 }, { p.found, #p.toImport })
      assert.same(keys, listed(p))
    end)

    it("BG13 a bucket of ratings alone stops at the limit too: 20100 ratings read 19999", function()
      local cn = { realm = { Kazzak = { ratings = table_of("Player", 20100, 1) } } }
      load({ cn = cn })
      local done, p = budget.within(function() return plan(cn) end, 3e7)
      assert.is_true(done)
      assert.same({ 19999, 19999, 0 }, { p.found, #p.toImport, p.skippedInvalid })
      assertNoError()
    end)

    it("BG14 an unreadable key is a read too: a flood of them leaves nothing for the next table", function()
      local flood = {}
      for i = 1, 200 do flood[secret.new("string")] = "x" end
      local cn = one("Kazzak", flood, { Jaina = 1 })
      load({ cn = cn })
      -- 1 bucket key and 99 reads of notes, none readable; ratings is not reached.
      local p = limited(cn, 100)
      assert.same({ 0, 0, 0 }, { p.found, #p.toImport, p.skippedInvalid })
    end)

    it("BG15 the limit counts exactly: 99 notes and the bucket key all read, 100 notes read 99", function()
      local at = one("Kazzak", table_of("P", 99, "x"))
      local over = one("Kazzak", table_of("P", 100, "x"))
      load({ cn = at })
      assert.equals(99, limited(at, 100).found)
      assert.equals(99, limited(over, 100).found)
      assert.equals(0, limited(at, 1).found)
      assert.equals(0, limited(at, 0).found)
    end)
  end)

  describe("registration", function()
    it("RG1 at file load: the module and an Init registration, no popup, no Settings call", function()
      load({ login = false, cn = fixture("retail") })
      assert.is_table(ns.Import)
      assert.equals("Import", ns.Init.Registered()[1])
      assert.is_nil(next(fake.popupDialogs))
      assert.same({}, fake.settings.added)
    end)

    it("RG2 at PLAYER_LOGIN the Settings panel gets the source, once", function()
      load({ login = false, cn = fixture("retail") })
      local set = ui.spy(ns.SettingsPanel, "SetImportSource")
      fake.fire("ADDON_LOADED", "PlayerCodex", false)
      fake.fire("PLAYER_LOGIN")
      assert.equals(1, set.n)
      assert.is_true(rawequal(ns.Import.Source, set.calls[1][1]))
      assert.is_false(ns.SettingsPanel.SetImportSource(ns.Import.Source))
    end)

    it("RG3 without a host the login hands nothing over and records nothing", function()
      load({ files = files("UI/Dialogs.lua"), cn = fixture("retail") })
      assertNoError()
      assert.is_true((ns.Import.Source.State("characternotes")))
    end)

    it("RG4 the list window present at login gets the same source, once", function()
      load({ login = false, cn = fixture("retail"), files = LIST })
      local set = ui.spy(ns.ListWindow, "SetImportSource")
      fake.fire("ADDON_LOADED", "PlayerCodex", false)
      fake.fire("PLAYER_LOGIN")
      assert.equals(1, set.n)
      assert.is_true(rawequal(ns.Import.Source, set.calls[1][1]))
      assert.is_false(ns.ListWindow.SetImportSource(ns.Import.Source))
      assertNoError()
    end)
  end)

  ---------------------------------------------------------------------------
  -- TASK-040
  ---------------------------------------------------------------------------
  -- A test source registered after login (as an importer file registers at load): read(client)
  -- gives its rows and counts (default none).
  local function source(id, opts)
    opts = opts or {}
    return ns.Import.Register({ id = id, folder = opts.folder or id, label = opts.label or id,
      clients = opts.clients or { forever = true, retail = true },
      Read = opts.read or function() return {}, { shared = 0, ignored = 0, invalid = 0 } end })
  end
  local function rows(...) local list = { ... } return function() return list, {} end end
  local function ids(list)
    local out = {}
    for i, s in ipairs(list) do out[i] = s.id end
    return out
  end
  -- The four later importers as test sources: iWillRemember Forever only, Global Ignore List not
  -- loaded, Blacklist Warden and Personal Player Notes loaded with two rows each.
  local LATER = {
    { "iwillremember", "iWillRemember", "iWillRemember", { forever = true } },
    { "globalignorelist", "GlobalIgnoreList", "Global Ignore List" },
    { "blacklistwarden", "BlacklistWarden", "Blacklist Warden" },
    { "personalplayernotes", "PersonalPlayerNotes", "Personal Player Notes" },
  }
  local function later(loaded)
    loaded = loaded or { iWillRemember = true, BlacklistWarden = true, PersonalPlayerNotes = true }
    for _, l in ipairs(LATER) do
      source(l[1], { folder = l[2], label = l[3], clients = l[4],
        read = rows({ name = "Thrall", second = l[2], status = "negative" }, { name = "Jaina", second = l[2], status = "positive" }) })
      fake.addons[l[2]] = loaded[l[2]] == true
    end
  end
  local function plain(...) return ns.Import.Plan({ ... }, {}, ns.Store, { id = "retail", surnames = false }) end

  describe("IR-register: the registry follows the TOC", function()
    it("IR-register-1 the TOC lists Core\\Importers\\*.lua right after Core\\Import.lua in the pinned order, and SOURCES reads their names lowercased", function()
      local at
      for i, f in ipairs(ui.FILES) do if f == "Core/Import.lua" then at = i end end
      assert.is_number(at)
      local names = {}
      for i = at + 1, #ui.FILES do
        local name = ui.FILES[i]:match("^Core/Importers/(.+)%.lua$")
        if not name then break end
        names[#names + 1] = name
      end
      assert.is_true(#names >= 1)
      assert.equals("CharacterNotes", names[1])
      local at = 0 -- each listed importer later in IMPORTERS than the one before (TASK-041/042 merge in any order)
      for _, name in ipairs(names) do
        local found
        for j = at + 1, #IMPORTERS do if IMPORTERS[j] == name then found = j; break end end
        assert.is_not_nil(found, name .. " is not in the pinned order after " .. tostring(IMPORTERS[at]))
        at = found
      end
      for _, f in ipairs(ui.FILES) do
        if f:match("^Core/Importers/") then assert.is_truthy(table.concat(names, ","):find(f:match("([^/]+)%.lua$"), 1, true)) end
      end
      ns = ui.load({ client = "retail", db = { version = 1, client = "retail", notes = {} } })
      local want = {}
      for i, name in ipairs(names) do want[i] = name:lower() end
      assert.same(want, ids(ns.Import.SOURCES))
      assert.equals("characternotes", ns.Import.SOURCES[1].id)
    end)

    it("IR-register-2 Character Notes is the first source: its folder, label, both clients and a Read", function()
      load({ cn = fixture("retail") })
      local s = ns.Import.SOURCES[1]
      assert.same({ id = "characternotes", folder = "CharacterNotes", label = "Character Notes",
        clients = { forever = true, retail = true } },
        { id = s.id, folder = s.folder, label = s.label, clients = s.clients })
      assert.is_function(s.Read)
    end)

    it("IR-register-3 a malformed or repeated source is refused: false, nothing kept, nothing recorded", function()
      load({ cn = fixture("retail") })
      local function base()
        return { id = "x", folder = "X", label = "X", clients = { retail = true }, Read = function() end }
      end
      local cases = {}
      for _, change in ipairs({ { "id", nil }, { "id", "" }, { "id", 7 }, { "folder", nil }, { "folder", "" },
        { "label", nil }, { "clients", nil }, { "clients", "retail" }, { "Read", "x" }, { "Read", nil } }) do
        local s = base()
        s[change[1]] = change[2]
        cases[#cases + 1] = s
      end
      cases[#cases + 1] = "not a table"
      cases[#cases + 1] = { id = "characternotes", folder = "CharacterNotes", label = "Copy", clients = { retail = true },
        Read = function() end }
      for _, s in ipairs(cases) do assert.is_false(ns.Import.Register(s)) end
      assert.is_false(ns.Import.Register())
      assert.equals(1, #ns.Import.SOURCES)
      assert.equals("Character Notes", ns.Import.SOURCES[1].label)
      assertNoError()
    end)

    it("IR-register-4 a valid source is appended as a copy: clients as booleans, later changes to the caller's table ignored", function()
      load({ cn = fixture("retail") })
      local given = { id = "x", folder = "X", label = "X", clients = { forever = 1, retail = true }, Read = function() end }
      assert.is_true(ns.Import.Register(given))
      assert.same({ "characternotes", "x" }, ids(ns.Import.SOURCES))
      local s = ns.Import.SOURCES[2]
      assert.same({ forever = false, retail = true }, s.clients)
      given.clients.forever, given.label, given.folder = true, "Y", "Y"
      assert.same({ "X", "X", false }, { s.label, s.folder, s.clients.forever })
      assert.is_false(rawequal(given, s))
    end)
  end)

  describe("IR-plan: one planner for every source", function()
    it("IR-plan-1 a Retail row without a realm takes the player's realm; a Character Notes row keeps its bucket's", function()
      load({ cn = one("Kazzak", { Thrall = "x" }) })
      assert.equals("Argent Dawn", fake.realm)
      assert.same({ "thrall-argentdawn" }, { plain({ name = "Thrall", status = "positive" }).toImport[1].key })
      assert.equals("thrall-kazzak", plan(env.CharacterNotesDB).toImport[1].key)
    end)

    it("IR-plan-2 the first occurrence wins in a source, and between two sources the first import wins", function()
      load({ cn = one("Kazzak", {}) })
      local p = plain({ name = "Thrall", second = "Kazzak", status = "negative", comment = "first" },
        { name = "THRALL", second = "Kazzak", status = "positive", comment = "second" })
      assert.same({ 2, 1, 0, 1, 0 }, counts(p))
      assert.equals("first", p.toImport[1].comment)
      source("a", { label = "A", read = rows({ name = "Thrall", second = "Kazzak", status = "negative", comment = "from a" }) })
      source("b", { label = "B", read = rows({ name = "Thrall", second = "Kazzak", status = "positive", comment = "from b" }) })
      fake.addons.a, fake.addons.b = true, true
      ns.Import.Source.Start("a")
      click(last(), 1)
      ns.Import.Source.Start("b")
      assert.equals("Nothing new to import. Your 1 note is already in your codex.", last().text)
      assert.same({ "from a", "negative" }, { ns.Store.Get("thrall-kazzak").comment, ns.Store.Get("thrall-kazzak").status })
    end)

    it("IR-plan-3 a comment is cut to 1000 characters in the plan, multi-byte ones counted as one", function()
      load({ cn = one("Kazzak", {}) })
      local function cut(comment) return plain({ name = "Thrall", status = "neutral", comment = comment }).toImport[1].comment end
      assert.equals(("a"):rep(1000), cut(("a"):rep(1001)))
      assert.equals(("a"):rep(1000), cut(("a"):rep(1000)))
      assert.equals(("a"):rep(999), cut(("a"):rep(999)))
      assert.equals(("\195\169"):rep(1000), cut(("\195\169"):rep(1500)))
      assert.equals(("\195\169"):rep(999), cut(("\195\169"):rep(999)))
      assert.equals(("\226\130\172"):rep(1000), cut(("\226\130\172"):rep(1000) .. "x"))
    end)

    it("IR-plan-4 colour codes are stripped from names, seconds and comments; an escaped pipe stays", function()
      load({ cn = one("Kazzak", {}) })
      local p = plain({ name = "|cffff0000Thrall|r", second = "|cff00ff00Kazzak|r", status = "neutral", comment = "a |cff00ff00b|r c" },
        { name = "Jaina", second = "Kazzak", status = "neutral", comment = "x ||cffffffff y ||r" },
        { name = "Anduin", second = "Kazzak", status = "neutral", comment = "|||r" },
        { name = "Rexxar", second = "Kazzak", status = "neutral", comment = "|CFFFF0000up|R" })
      assert.same({ "thrall-kazzak", "Thrall-Kazzak", "a b c" }, { p.toImport[1].key, p.toImport[1].name, p.toImport[1].comment })
      assert.equals("x ||cffffffff y ||r", p.toImport[2].comment)
      assert.equals("||", p.toImport[3].comment)
      assert.equals("|CFFFF0000up|R", p.toImport[4].comment)
    end)

    it("IR-plan-5 an entry keeps exactly key, name, status, comment and surnameless; no comment is \"\"", function()
      load({ client = "forever", cn = one("PvE", {}) })
      local p = ns.Import.Plan({ { name = "Ysolde", status = "positive" }, { name = "Thrall", second = "Doomhammer", status = "neutral", comment = "c" } },
        {}, ns.Store, { id = "forever", surnames = true })
      assert.same({ { key = "ysolde", name = "Ysolde", status = "positive", comment = "", surnameless = true },
        { key = "thrall doomhammer", name = "Thrall Doomhammer", status = "neutral", comment = "c", surnameless = false } }, p.toImport)
    end)
  end)

  describe("IR-list: which sources can import now (IMP-015, IMP-017)", function()
    it("IR-list-1 a loaded Character Notes is enabled with no reason, on Forever and on Retail", function()
      for _, c in ipairs({ "forever", "retail" }) do
        load({ client = c, cn = fixture(c) })
        assert.same({ { id = "characternotes", label = "Character Notes", enabled = true } }, ns.Import.Source.List())
      end
    end)

    it("IR-list-2 not loaded: disabled with the not-loaded reason, whatever CharacterNotesDB holds", function()
      load({ cn = fixture("retail"), loaded = false })
      assert.same({ { id = "characternotes", label = "Character Notes", enabled = false, why = NOT_LOADED } },
        ns.Import.Source.List())
      local calls = {}
      for _, c in ipairs(fake.apiCalls) do if c[1] == "C_AddOns.IsAddOnLoaded" then calls[#calls + 1] = c[2] end end
      assert.same({ "CharacterNotes" }, calls)
      start() -- a disabled source is never read nor previewed, whatever its data
      assert.same({}, fake.shownPopups())
      load({ cn = fixture("retail") })
      source("iwillremember", { folder = "iWillRemember", label = "iWillRemember", clients = { forever = true },
        read = rows({ name = "Thrall", second = "Kazzak", status = "positive" }) })
      fake.addons.iWillRemember = true
      ns.Import.Source.Start("iwillremember")
      assert.same({}, fake.shownPopups())
    end)

    it("IR-list-3 the client's answer is vetted: only a readable true enables; a secret, 1, \"true\", an error or a missing API do not", function()
      local answers = {
        { "a secret", function() local s = secret.new("boolean"); return function() return s, s end, s end },
        { "1", function() return function() return 1, 1 end end },
        { "\"true\"", function() return function() return "true", "true" end end },
        { "an error", function() return function() error("no") end end },
      }
      for _, a in ipairs(answers) do
        load({ cn = fixture("retail") })
        local fn, s = a[2]()
        env.C_AddOns = { IsAddOnLoaded = fn }
        assert.same({ false, NOT_LOADED }, { ns.Import.Source.List()[1].enabled, ns.Import.Source.List()[1].why }, a[1])
        if s then assert.is_true(fake.secretCalls.vetted(s)) end
        assertNoError()
      end
      for _, api in ipairs({ false, {} }) do
        load({ cn = fixture("retail") })
        env.C_AddOns = api or nil
        assert.is_false(ns.Import.Source.List()[1].enabled)
        assertNoError()
      end
    end)

    it("IR-list-4 a client the source does not list: not available, whatever C_AddOns says, and C_AddOns is not asked", function()
      for _, on in ipairs({ true, false }) do
        load({ cn = fixture("retail") })
        source("iwillremember", { folder = "iWillRemember", label = "iWillRemember", clients = { forever = true } })
        fake.addons.iWillRemember = on
        fake.apiCalls = {}
        local e = ns.Import.Source.List()[2]
        assert.same({ id = "iwillremember", label = "iWillRemember", enabled = false, why = notHere("iWillRemember") }, e)
        for _, c in ipairs(fake.apiCalls) do assert.is_false(c[2] == "iWillRemember") end
      end
      load({ client = "forever", cn = fixture("forever") })
      source("iwillremember", { folder = "iWillRemember", label = "iWillRemember", clients = { forever = true } })
      fake.addons.iWillRemember = true
      assert.same({ id = "iwillremember", label = "iWillRemember", enabled = true }, ns.Import.Source.List()[2])
      fake.addons.iWillRemember = false
      assert.equals(notLoaded("iWillRemember"), ns.Import.Source.List()[2].why)
    end)

    it("IR-list-5 the entries follow SOURCES order", function()
      load({ cn = fixture("retail") })
      later()
      assert.same({ "characternotes", "iwillremember", "globalignorelist", "blacklistwarden", "personalplayernotes" },
        ids(ns.Import.Source.List()))
      local enabled = {}
      for i, e in ipairs(ns.Import.Source.List()) do enabled[i] = e.enabled end
      assert.same({ true, false, false, true, true }, enabled)
    end)

    for _, code in ipairs({ "deDE", "frFR", "esES", "esMX", "ptBR", "itIT", "ruRU", "koKR", "zhCN", "zhTW" }) do
      it("IR-list-6 " .. code .. ": the labels stay as written, each reason carries its label verbatim and is translated", function()
        ns, env, fake = ui.load({ client = "retail", files = FILES, locale = code,
          db = { version = 1, client = "retail", notes = {} }, globals = { CharacterNotesDB = fixture("retail") } })
        later()
        local list = ns.Import.Source.List()
        local labels = {}
        for i, e in ipairs(list) do labels[i] = e.label end
        assert.same({ "Character Notes", "iWillRemember", "Global Ignore List", "Blacklist Warden", "Personal Player Notes" }, labels)
        for _, i in ipairs({ 1, 2, 3 }) do
          assert.is_truthy(list[i].why:find(list[i].label, 1, true))
        end
        assert.are_not.equal(notLoaded("Character Notes"), list[1].why)
        assert.are_not.equal(notHere("iWillRemember"), list[2].why)
        assert.are_not.equal(notLoaded("Global Ignore List"), list[3].why)
      end)
    end
  end)

  describe("IR-dropdown: Import from [addon] (?) [Import]", function()
    local function dd() return fake.named("PlayerCodexSettingsImportSource") end
    local function menu()
      if dd():IsMenuOpen() then dd():CloseMenu() end
      return fake.openDropdown(dd())
    end
    local function rect(w) return { fake.rect(w) } end
    local GREY = { design.bytes(design.color("disabled-grey")) }

    it("IR-dropdown-1 the dropdown: a WowStyle1DropdownTemplate DropdownButton, 180 x 25, 16 after the label (8 clear of its art), in the block", function()
      load({ cn = fixture("retail") })
      show()
      local d = dd()
      assert.equals("DropdownButton", d:GetObjectType())
      assert.equals("WowStyle1DropdownTemplate", d.template)
      assert.same({ 180, 25 }, { d:GetSize() })
      assert.is_true(rawequal(block(), d:GetParent()))
      assert.is_true(math.abs(rect(d)[1] - (rect(block().Label)[3] + 16)) < 1e-6)
      -- the 8 clear is measured from the dropdown's art, which reaches 8 past its frame (MenuTemplates.xml:3-12)
      local art = { fake.rect(d.Background) }
      assert.is_true(math.abs(art[1] - (rect(block().Label)[3] + 8)) < 1e-6)
    end)

    it("IR-dropdown-2 one radio per source in order, each its label; a disabled one is grey, its tooltip its own reason, unpickable", function()
      load({ cn = fixture("retail") })
      later()
      show()
      local root = menu()
      local texts, enabled = {}, {}
      for i, e in ipairs(root.elements) do
        texts[i], enabled[i] = e.text, e:IsEnabled()
        assert.is_true(e:IsRadio())
      end
      assert.same({ "Character Notes", "iWillRemember", "Global Ignore List", "Blacklist Warden", "Personal Player Notes" }, texts)
      assert.same({ true, false, false, true, true }, enabled)
      local whys = { [2] = notHere("iWillRemember"), [3] = notLoaded("Global Ignore List") }
      for i, e in ipairs(root.elements) do
        local frame = fake.renderMenu(e)
        fake.tooltip:Hide()
        fake.tooltip.lines = {}
        fake.hoverMenu(e, frame)
        if whys[i] then
          assert.same(GREY, bytes({ frame.fontString:GetTextColor() }))
          assert.is_true(rawequal(frame, fake.tooltip.owner))
          assert.equals("ANCHOR_RIGHT", fake.tooltip.anchor)
          assert.same({ whys[i], 1, 1, 1 }, { unpack(fake.tooltip.lines[1], 1, 4) })
          assert.is_true(fake.tooltip.lines[1].wrap)
          assert.equals(1, #fake.tooltip.lines)
          assert.is_false(fake.clickMenu(e))
        else
          assert.same({ 255, 255, 255 }, bytes({ frame.fontString:GetTextColor() }))
          assert.is_nil(e.onEnter)
        end
      end
      lock()
      root = menu()
      assert.is_table(root)
      for _, e in ipairs(root.elements) do
        assert.is_false(e:IsEnabled())
        fake.hoverMenu(e)
        assert.equals(PAUSED, fake.tooltip.lines[1][1])
        assert.is_false(fake.clickMenu(e))
      end
    end)

    it("IR-dropdown-3 the first enabled entry is chosen; a pick changes the face, the reason and what Import starts, and outlives a lock", function()
      load({ cn = fixture("retail") })
      later()
      show()
      assert.equals("Character Notes", dd().Text:GetText())
      assert.same({ 255, 255, 255 }, bytes({ dd().Text:GetTextColor() }))
      assert.equals("10 notes found in Character Notes", reason().text)
      local root = menu()
      assert.is_true(root.elements[1]:IsSelected())
      assert.is_false(root.elements[4]:IsSelected())
      assert.is_true(fake.clickMenu(root.elements[4]))
      assert.is_true(root.closed)
      assert.equals("Blacklist Warden", dd().Text:GetText())
      assert.equals("2 notes found in Blacklist Warden", reason().text)
      assert.same(token("status-positive-text"), reasonColor())
      local started = ui.spy(ns.Import.Source, "Start")
      fake.click(button())
      assert.same({ "blacklistwarden" }, { started.calls[1][1] })
      assert.equals("Found 2 notes in Blacklist Warden.", lines(last())[1])
      fake.clickPopup(last(), 2)
      lock()
      unlock()
      assert.equals("Blacklist Warden", dd().Text:GetText())
      assert.is_true(menu().elements[4]:IsSelected())
      fake.addons.BlacklistWarden = false
      fake.settings.close()
      show()
      assert.equals("Character Notes", dd().Text:GetText())
      fake.addons.BlacklistWarden = true
      fake.settings.close()
      show()
      assert.equals("Blacklist Warden", dd().Text:GetText())
    end)

    it("IR-dropdown-4 none enabled: the face is the first label in Disabled Grey, the menu still opens, Import disabled with the \"?\" sentence", function()
      load({ cn = fixture("retail"), loaded = false })
      later({})
      show()
      local face = dd().Text:GetText()
      assert.equals("|cff7f7f7fCharacter Notes|r", face)
      assert.same(GREY, { tonumber(face:sub(5, 6), 16), tonumber(face:sub(7, 8), 16), tonumber(face:sub(9, 10), 16) })
      assert.is_true(dd():IsEnabled())
      assert.is_table(menu())
      assert.is_false(button():IsEnabled())
      assert.equals(HINT, reason().text)
      assert.same(token("muted-warm"), reasonColor())
      fake.click(button())
      assert.same({}, fake.shownPopups())
    end)

    it("IR-dropdown-5 the block's texts: heading GameFontHighlight, the description Warm Muted, \"Import from\" gold GameFontNormal; the reason green above 0, muted at 0", function()
      load({ cn = fixture("retail42") })
      show()
      local b = block()
      assert.same({ "Import from other addons", "GameFontHighlight" }, { b.Heading:GetText(), b.Heading:GetFontObject() })
      assert.same({ "Copy notes and ratings from another notes addon. A player you already have in Player Codex keeps your note, unless the addon rates them worse: then it asks you.",
        "GameFontHighlightSmall" }, { b.About:GetText(), b.About:GetFontObject() })
      assert.same(token("muted-warm"), bytes(b.About.textColor))
      assert.same({ "Import from", "GameFontNormal" }, { b.Label:GetText(), b.Label:GetFontObject() })
      assert.is_nil(b.Label.textColor)
      assert.is_false(b.Label:CanWordWrap())
      assert.equals("42 notes found in Character Notes", reason().text)
      assert.same(token("status-positive-text"), reasonColor())
      load({ cn = one("Kazzak", {}) })
      show()
      assert.equals("0 notes found in Character Notes", reason().text)
      assert.same(token("muted-warm"), reasonColor())
    end)

    it("IR-dropdown-6 the Import button: UIPanelButtonTemplate \"Import\", FitToText at least 84, 12 after the \"?\", centred on the dropdown", function()
      load({ cn = fixture("retail") })
      show()
      local b = button()
      assert.equals("UIPanelButtonTemplate", b.template)
      assert.equals("Import", b:GetText())
      assert.equals(math.max(84, b:GetTextWidth() + 40), b:GetWidth())
      assert.equals(84, b:GetWidth())
      local help = fake.named("PlayerCodexSettingsImportHelp")
      assert.is_true(math.abs(rect(b)[1] - (rect(help)[3] + 12)) < 1e-6)
      local d = rect(dd())
      assert.is_true(math.abs((rect(b)[2] + rect(b)[4]) / 2 - (d[2] + d[4]) / 2) < 1e-6)
    end)
  end)

  describe("IR-help: the \"?\"", function()
    local function help() return fake.named("PlayerCodexSettingsImportHelp") end

    it("IR-help-1 a 16 x 16 button 6 after the dropdown: a gold GameFontNormal \"?\", no texture of ours, the stock highlight", function()
      load({ cn = fixture("retail") })
      show()
      local h = help()
      assert.equals("Button", h:GetObjectType())
      assert.is_nil(h.template)
      assert.same({ 16, 16 }, { h:GetSize() })
      -- the 6 is measured from the right edge of the dropdown's Background art, which reaches 8
      -- past the frame (MenuTemplates.xml:3-12): 14 from the frame, clear of the art
      local dropdown = fake.named("PlayerCodexSettingsImportSource")
      local d = { fake.rect(dropdown) }
      local art = { fake.rect(dropdown.Background) }
      assert.is_true(math.abs(art[3] - (d[3] + 8)) < 1e-6)
      assert.is_true(math.abs(select(1, fake.rect(h)) - (art[3] + 6)) < 1e-6)
      assert.is_true(math.abs(select(1, fake.rect(h)) - (d[3] + 14)) < 1e-6)
      assert.is_true(math.abs(select(1, fake.rect(button())) - (select(3, fake.rect(h)) + 12)) < 1e-6, "Import 12 after the \"?\"")
      local fs = h:GetFontString()
      assert.same({ "?", "GameFontNormal" }, { fs:GetText(), fs:GetFontObject() })
      assert.is_nil(fs.textColor)
      assert.same({ "Interface\\Buttons\\UI-Common-MouseHilight", "ADD" }, { h.highlight, h.highlightBlend })
      assert.is_nil(h.normal)
      assert.is_nil(h.pushed)
      for _, call in ipairs(h.calls) do assert.is_nil(call[1]:find("Texture", 1, true), call[1]) end
      for _, r in ipairs({ h:GetRegions() }) do assert.equals("FontString", r:GetObjectType()) end
    end)

    it("IR-help-3 the row's width counts the dropdown's art: Import goes under the dropdown, at the art's left edge, when it would pass the column only by the art's 8", function()
      load({ cn = fixture("retail") })
      show()
      local b, dropdown, label = button(), fake.named("PlayerCodexSettingsImportSource"), block().Label
      -- the label's room on the row: 16 after it, the 180 dropdown, its 8 of art, 6, the "?" 16, 12, Import
      local room = block():GetWidth() - (16 + 180 + 8 + 6 + 16 + 12 + b:GetWidth())
      local n = 0
      repeat
        n = n + 1
        label:SetText(("a"):rep(n))
      until label:GetStringWidth() > room
      assert.is_true(label:GetStringWidth() <= room + 8, "a label that fits only without the art")
      fake.settings.close(); show() -- the column lays out again
      local left = fake.rect(b)
      local dl = fake.rect(dropdown)
      local art = { fake.rect(dropdown.Background) }
      -- Import's left edge is the art's (8 before the frame), 8 under the art's bottom (9 under the frame)
      assert.same({ dl - 8, art[2] - 8 }, { left, select(4, fake.rect(b)) }, "Import at the art's left edge, 8 under its art")
    end)

    -- Blizzard's title-plus-body idiom (GameTooltip_SetTitle, SharedTooltipTemplates.lua:128-131:
    -- ClearLines, then the title as a white line in the header font; the body after it as a
    -- wrapping line, here white): the heading, then the owner's sentence as one wrapping line.
    it("IR-help-2 hovering it shows the heading as the title and the owner's sentence under it as one white wrapping line, at ANCHOR_RIGHT, at most 268 wide; in the client's locale", function()
      local layout = require("spec.helpers.layout")
      load({ cn = fixture("retail") })
      show()
      fake.hover(help())
      assert.is_true(rawequal(help(), fake.tooltip.owner))
      assert.equals("ANCHOR_RIGHT", fake.tooltip.anchor)
      assert.equals(2, #fake.tooltip.lines)
      local title, body = fake.tooltip.lines[1], fake.tooltip.lines[2]
      assert.same({ "Import from other addons", 1, 1, 1 }, { title[1], title[2], title[3], title[4] })
      assert.is_false(title.wrap == true) -- the title is one line, in the header font
      assert.same({ HINT, 1, 1, 1 }, { body[1], body[2], body[3], body[4] })
      assert.is_true(body.wrap) -- one wrapping line, not our own breaks
      local width, problems = layout.tooltip(fake, 268)
      assert.same({}, problems)
      assert.is_true(width <= 268 + 1e-6)
      fake.hover(nil)
      assert.is_false(fake.tooltip:IsShown())
      for locale in pairs({ deDE = true, zhCN = true }) do
        ns, env, fake = ui.load({ client = "retail", files = FILES, locale = locale,
          db = { version = 1, client = "retail", notes = {} }, globals = { CharacterNotesDB = fixture("retail") } })
        fake.addons.CharacterNotes = true
        show()
        fake.hover(help())
        assert.equals(2, #fake.tooltip.lines, locale)
        assert.equals(ns.L["Import from other addons"], fake.tooltip.lines[1][1], locale)
        assert.are_not.equal("Import from other addons", fake.tooltip.lines[1][1], locale)
        assert.equals(ns.L["To import from other addons, they need to be active in the game during the import."],
          fake.tooltip.lines[2][1], locale)
        assert.are_not.equal(HINT, fake.tooltip.lines[2][1], locale)
        assert.is_true(fake.tooltip.lines[2].wrap, locale)
        assert.same({}, select(2, layout.tooltip(fake, 268)), locale)
      end
    end)
  end)

  describe("IR-preview: the confirmation names the addon and every skip reason (IMP-004, IMP-010, IMP-026)", function()
    local function full(o)
      o = o or {}
      local p = { found = 20, toImport = {}, skippedExisting = o.existing or 4, skippedDuplicates = o.duplicates or 3,
        skippedInvalid = o.invalid or 2, skippedShared = o.shared or 1, skippedIgnored = o.ignored or 5 }
      for i = 1, o.count or 5 do p.toImport[i] = { key = "k" .. i } end
      return p
    end

    it("IR-preview-1 the addon in the first line, then imported, existing and one Warm Muted line per further reason", function()
      load({ cn = fixture("retail") })
      assert.is_true(ns.ImportPreview.Show("Blacklist Warden", full(), function() end))
      assert.same({ "Found 20 notes in Blacklist Warden.", green("5 will be imported."),
        muted("4 you already have will be skipped."), muted("3 duplicates will be skipped."),
        muted("2 unreadable entries will be skipped."), muted("1 from another player will be skipped."),
        muted("5 ignored players without a note will be skipped.") }, lines(last()))
      assert.equals(last().text, ns.Dialogs.ImportSummary("Blacklist Warden", full()))
    end)

    it("IR-preview-2 a reason at 0 has no line; the existing line always shows", function()
      load({ cn = fixture("retail") })
      local REASONS = { { "duplicates", "duplicates will be skipped." }, { "invalid", "unreadable entries will be skipped." },
        { "shared", "from other players will be skipped." }, { "ignored", "ignored players without a note will be skipped." } }
      for _, r in ipairs(REASONS) do
        ns.ImportPreview.Show("X", full({ [r[1]] = 0 }), function() end)
        local text = last().text
        assert.is_nil(text:find(r[2], 1, true), r[1])
        assert.equals(6, #lines(last()))
      end
      ns.ImportPreview.Show("X", full({ existing = 0, duplicates = 0, invalid = 0, shared = 0, ignored = 0 }), function() end)
      assert.same({ "Found 20 notes in X.", green("5 will be imported."), muted("0 you already have will be skipped.") }, lines(last()))
    end)

    it("IR-preview-3 Import then Cancel, closes on Esc, shows while dead; Import applies with the source's id", function()
      load({ cn = one("Kazzak", {}) })
      source("x", { label = "X", read = rows({ name = "Thrall", second = "Kazzak", status = "positive" }) })
      fake.addons.x = true
      fake.dead = true
      ns.Import.Source.Start("x")
      local f = last().frame
      assert.same({ "Import", "Cancel" }, { f.ImportButton:GetText(), f.CancelButton:GetText() })
      local applied = ui.spy(ns.Import, "Apply")
      click(last(), 1)
      assert.same({ "x" }, { applied.calls[1][2] })
      assert.equals(1, ns.Store.Count())
    end)

    it("IR-preview-4 the summary: \"Imported %d notes.\" and \"Skipped %d.\", a single Okay; one note in the singular", function()
      load({ cn = fixture("retail") })
      assert.is_true(ns.Dialogs.ImportDone(39, 3))
      assert.same({ "Imported 39 notes.", "Skipped 3." }, lines(last()))
      assert.same({ "Okay" }, { last().button1, last().button2 })
      ns.Dialogs.ImportDone(1, 1)
      assert.same({ "Imported 1 note.", "Skipped 1." }, lines(last()))
    end)

    it("IR-preview-5 nothing new: the codex-only sentence when every skip is a note the codex has, else \"Nothing new to import.\" and the reason lines above 0", function()
      load({ cn = fixture("retail") })
      local p = full({ count = 0, existing = 20, duplicates = 0, invalid = 0, shared = 0, ignored = 0 })
      assert.is_true(ns.Dialogs.ImportNothing(p))
      assert.equals("Nothing new to import. All 20 notes are already in your codex.", last().text)
      p = full({ count = 0, existing = 0, duplicates = 0, invalid = 0, shared = 15, ignored = 5 })
      ns.Dialogs.ImportNothing(p)
      assert.same({ "Nothing new to import.", muted("15 from other players will be skipped."),
        muted("5 ignored players without a note will be skipped.") }, lines(last()))
      p = full({ count = 0, existing = 9, duplicates = 3, invalid = 2, shared = 1, ignored = 5 })
      ns.Dialogs.ImportNothing(p)
      assert.same({ "Nothing new to import.", muted("9 you already have will be skipped."), muted("3 duplicates will be skipped."),
        muted("2 unreadable entries will be skipped."), muted("1 from another player will be skipped."),
        muted("5 ignored players without a note will be skipped.") }, lines(last()))
      assert.same({ "Okay" }, { last().button1, last().button2 })
      ui.spy(env, "StaticPopup_Show", function() return nil end)
      assert.is_false(ns.Dialogs.ImportNothing(p))
    end)
  end)

  describe("IR-fresh: Start reads the source at the press (IMP-018)", function()
    it("IR-fresh-1 a CharacterNotesDB swapped after State is the one Start imports; a source is read once per State and per Start", function()
      load({ cn = fixture("retail") })
      assert.equals("10 notes found in Character Notes", select(2, ns.Import.Source.State("characternotes")))
      env.CharacterNotesDB = one("Kazzak", { A = "a", B = "b", C = "c" })
      start()
      assert.equals("Found 3 notes in Character Notes.", lines(last())[1])
      local n, data = 0, { { name = "Thrall", second = "Kazzak", status = "positive" } }
      source("x", { label = "X", read = function() n = n + 1 return data, {} end })
      fake.addons.x = true
      assert.equals("1 note found in X", select(2, ns.Import.Source.State("x")))
      assert.equals(1, n)
      data = { { name = "Thrall", second = "Kazzak", status = "positive" }, { name = "Jaina", second = "Kazzak", status = "neutral" } }
      ns.Import.Source.Start("x")
      assert.equals(2, n)
      assert.equals("Found 2 notes in X.", lines(last())[1])
    end)
  end)

  describe("IR-source: notes keep the id of the source they came from (IMP-027)", function()
    it("IR-source-1 confirming saves with the source's id; Apply(plan, id) for each of the four new ids", function()
      load({ cn = one("Kazzak", {}) })
      source("iwillremember", { folder = "iWillRemember", label = "iWillRemember",
        read = rows({ name = "Thrall", second = "Kazzak", status = "positive" }) })
      fake.addons.iWillRemember = true
      ns.Import.Source.Start("iwillremember")
      click(last(), 1)
      assert.equals("iwillremember", ns.Store.Get("thrall-kazzak").source)
      for i, id in ipairs({ "globalignorelist", "blacklistwarden", "personalplayernotes" }) do
        local key = "p" .. i .. "-kazzak"
        assert.equals(1, ns.Import.Apply({ toImport = { { key = key, name = "P" .. i, status = "neutral", comment = "" } } }, id))
        assert.equals(id, ns.Store.Get(key).source)
      end
      assert.equals(1, ns.Import.Apply({ toImport = { { key = "q-kazzak", name = "Q", status = "neutral", comment = "" } } }, "characternotes"))
      assert.equals("characternotes", ns.Store.Get("q-kazzak").source)
    end)
  end)

  describe("IR-locked: while Blizzard restricts addons no source is read (SAFE-009)", function()
    local function spied()
      local reads = {}
      for i, s in ipairs(ns.Import.SOURCES) do reads[i] = ui.spy(s, "Read") end
      return reads
    end
    local function readCount(reads)
      local n = 0
      for _, r in ipairs(reads) do n = n + r.n end
      return n
    end
    local function addOnCalls()
      local n = 0
      for _, c in ipairs(fake.apiCalls) do if c[1] == "C_AddOns.IsAddOnLoaded" then n = n + 1 end end
      return n
    end

    it("IR-locked-1 locked: every entry paused, State false alone, Start no popup, no Read and no C_AddOns call; the block disabled in amber without State", function()
      load({ cn = fixture("retail") })
      later()
      show()
      local reads = spied()
      local states = ui.spy(ns.Import.Source, "State")
      lock()
      fake.apiCalls = {}
      for _, e in ipairs(ns.Import.Source.List()) do
        assert.same({ false, PAUSED }, { e.enabled, e.why })
      end
      for _, s in ipairs(ns.Import.SOURCES) do
        assert.same({ n = 1, false }, { n = select("#", ns.Import.Source.State(s.id)), ns.Import.Source.State(s.id) })
        ns.Import.Source.Start(s.id)
      end
      assert.same({}, fake.shownPopups())
      assert.equals(0, readCount(reads))
      assert.equals(0, addOnCalls())
      states = ui.spy(ns.Import.Source, "State")
      fake.settings.close()
      show()
      assert.equals(0, states.n)
      assert.is_false(button():IsEnabled())
      assert.equals(PAUSED, reason().text)
      assert.same(token("status-neutral-text"), reasonColor())
      fake.click(button())
      assert.same({}, fake.shownPopups())
      assert.equals(0, readCount(reads))
      assert.equals(0, addOnCalls())
    end)

    it("IR-locked-2 unlocked control: List asks C_AddOns once per listed source; State and Start each read once", function()
      load({ cn = fixture("retail") })
      later()
      local reads = spied()
      fake.apiCalls = {}
      ns.Import.Source.List()
      assert.equals(4, addOnCalls()) -- iWillRemember is not listed on Retail
      ns.Import.Source.State("blacklistwarden")
      ns.Import.Source.Start("blacklistwarden")
      assert.same({ 0, 0, 0, 2, 0 }, { reads[1].n, reads[2].n, reads[3].n, reads[4].n, reads[5].n })
    end)
  end)

  describe("IR-empty: the empty list window imports from the first enabled source (IMP-028, LIST-011)", function()
    local function window() return fake.named("PlayerCodexListWindow") end
    local function area() return window().Import end
    local function openList() ns.ListWindow.Open() end
    local function lineColor() return bytes({ area().Line:GetTextColor() }) end

    it("IR-empty-1 a loaded Character Notes: \"Import from Character Notes\", the found line in Warm Muted; the click previews", function()
      load({ cn = fixture("retail"), files = LIST })
      openList()
      assert.is_true(fake.visible(window().Empty))
      assert.is_true(fake.visible(area()))
      assert.is_true(fake.visible(area().Button))
      assert.is_true(area().Button:IsEnabled())
      assert.equals("Import from Character Notes", area().Button:GetText())
      assert.equals(math.max(200, area().Button:GetTextWidth() + 40), area().Button:GetWidth())
      assert.equals("10 notes found in Character Notes", area().Line:GetText())
      assert.same(token("muted-warm"), lineColor())
      fake.click(area().Button)
      assert.same({ "Found 10 notes in Character Notes.", green("7 will be imported."),
        muted("0 you already have will be skipped."), muted("2 duplicates will be skipped."),
        muted("1 unreadable entry will be skipped.") }, lines(last()))
      assertNoError()
    end)

    it("IR-empty-2 Character Notes not loaded: the first enabled later source names the button and is previewed", function()
      load({ cn = fixture("retail"), loaded = false, files = LIST })
      source("x", { label = "X", read = rows({ name = "A", second = "Kazzak", status = "positive" }, { name = "B", second = "Kazzak", status = "neutral" }) })
      source("y", { label = "Y", read = rows({ name = "C", second = "Kazzak", status = "positive" }) })
      fake.addons.x, fake.addons.y = true, true
      openList()
      assert.equals("Import from X", area().Button:GetText())
      assert.equals("2 notes found in X", area().Line:GetText())
      fake.click(area().Button)
      assert.equals("Found 2 notes in X.", lines(last())[1])
    end)

    it("IR-empty-3 none enabled: no button, the \"?\" sentence in Warm Muted at the area's top, the area as tall as the line", function()
      load({ cn = fixture("retail"), loaded = false, files = LIST })
      openList()
      assert.is_true(fake.visible(area()))
      assert.is_false(fake.visible(area().Button))
      assert.is_true(fake.visible(area().Line))
      assert.equals(HINT, area().Line:GetText())
      assert.same(token("muted-warm"), lineColor())
      assert.same({ "TOP", area(), "TOP", 0, 0 }, { area().Line:GetPoint(1) })
      assert.equals(area().Line:GetStringHeight(), area():GetHeight())
      assert.is_nil(next(fake.shownPopups()))
    end)

    it("IR-empty-4 the first enabled source with nothing found hides the area", function()
      load({ cn = one("Kazzak", {}), files = LIST })
      openList()
      assert.is_true(fake.visible(window().Empty))
      assert.is_false(fake.visible(area()))
      assert.is_false(fake.visible(area().Button))
    end)

    it("IR-empty-5 locked: no button, the amber paused line, the source never asked; unlocked the button is back", function()
      load({ cn = fixture("retail"), files = LIST })
      local asked = { ui.spy(ns.Import.Source, "List"), ui.spy(ns.Import.Source, "State"), ui.spy(ns.Import.Source, "Start") }
      lock()
      openList()
      assert.is_false(fake.visible(area().Button))
      assert.equals(PAUSED, area().Line:GetText())
      assert.same(token("status-neutral-text"), lineColor())
      assert.same({ 0, 0, 0 }, { asked[1].n, asked[2].n, asked[3].n })
      unlock()
      assert.same({ 1, 1, 0 }, { asked[1].n, asked[2].n, asked[3].n })
      assert.is_true(fake.visible(area().Button))
      assert.is_true(area().Button:IsEnabled())
      assert.equals("10 notes found in Character Notes", area().Line:GetText())
      assert.same(token("muted-warm"), lineColor())
    end)

    it("IR-empty-6 importing from the list swaps the empty state for the seven notes", function()
      load({ cn = fixture("retail"), files = LIST })
      openList()
      fake.click(area().Button)
      click(last(), 1)
      fake.flush()
      assert.same({ "Imported 7 notes.", skipped(3) }, lines(last()))
      assert.is_false(fake.visible(window().Empty))
      assert.equals(7, ns.Store.Count())
      assert.equals(7, #window().ScrollBox:GetFrames())
      assert.equals("7 notes", window().Count:GetText())
      assertNoError()
    end)
  end)

  describe("IR-hostile: what a source hands over is never trusted (Review Focus 4)", function()
    it("IR-hostile-1 rows of the wrong shape, type or readability are each counted invalid; a good row after a secret one imports", function()
      load({ cn = one("Kazzak", {}) })
      local s1, s2, s3, s4, s5 = secret.new("string"), secret.new("string"), secret.new("string"), secret.new("string"), secret.new("string")
      local bad = { 42, "x", true, false, {}, s1, { name = 5, status = "positive" }, { name = s2, status = "positive" },
        { name = "A", status = "great" }, { name = "A", status = s3 }, { name = "A", status = "positive", comment = 7 },
        { name = "A", status = "positive", comment = s4 }, { name = "A", second = 9, status = "positive" },
        { name = ("A"):rep(129), status = "positive" }, { name = "Thrall Doomhammer", status = "positive" },
        { name = "A", second = s5, status = "positive" }, { name = "", status = "positive" } }
      local list = {}
      for i, r in ipairs(bad) do list[i] = r end
      list[#list + 1] = { name = "Jaina", second = "Kazzak", status = "positive" }
      local p = ns.Import.Plan(list, {}, ns.Store, { id = "retail", surnames = false })
      assert.same({ #bad + 1, 1, 0, 0, #bad }, counts(p))
      assert.equals("jaina-kazzak", p.toImport[1].key)
      for _, s in ipairs({ s1, s2, s3, s4, s5 }) do assert.is_true(fake.secretCalls.vetted(s)) end
      for _, whole in ipairs({ 42, "x", false, secret.new("string") }) do
        local q = ns.Import.Plan(whole, secret.new("number"), ns.Store, {})
        assert.same({ 0, 0, 0, 0, 0 }, counts(q))
      end
      assertNoError()
    end)

    it("IR-hostile-2 a source's own counts: a readable whole number 0 to MAX_READS, anything else 0", function()
      load({ cn = one("Kazzak", {}) })
      local function invalid(n) return ns.Import.Plan({}, { invalid = n, shared = n, ignored = n }, ns.Store, {}) end
      for i, n in ipairs({ 1e9, -1, 1.5, 0 / 0, 1 / 0, "3", true, secret.new("number") }) do
        local p = invalid(n)
        assert.same({ 0, 0, 0, 0 }, { p.found, p.skippedInvalid, p.skippedShared, p.skippedIgnored }, "case " .. i)
      end
      local p = invalid(20000)
      assert.same({ 60000, 20000, 20000, 20000 }, { p.found, p.skippedInvalid, p.skippedShared, p.skippedIgnored })
      p = ns.Import.Plan({}, { invalid = 3, shared = 4, ignored = 5 }, ns.Store, {})
      assert.same({ 12, 3, 4, 5 }, { p.found, p.skippedInvalid, p.skippedShared, p.skippedIgnored })
      ns.Import.MAX_READS = 100
      assert.same({ 0, 100 }, { invalid(101).skippedInvalid, invalid(100).skippedInvalid })
      assertNoError()
    end)

    it("IR-hostile-3 bounded: a table that holds itself ends, 100,000 rows read MAX_READS, a raising __index never runs", function()
      load({ cn = one("Kazzak", {}) })
      local loop = {}
      loop[1] = loop
      local p = ns.Import.Plan(loop, {}, ns.Store, {})
      assert.same({ 1, 0, 0, 0, 1 }, counts(p))
      local many = {}
      for i = 1, 100000 do many[i] = { name = "P" .. i, second = "Kazzak", status = "positive" } end
      local done, q = budget.within(function() return ns.Import.Plan(many, {}, ns.Store, {}) end, 3e7)
      assert.is_true(done)
      assert.same({ 20000, 20000 }, { q.found, #q.toImport })
      local trapped = setmetatable({ { name = "A", second = "Kazzak", status = "positive" },
        { name = "B", second = "Kazzak", status = "positive" }, { name = "C", second = "Kazzak", status = "positive" } },
        { __index = function() error("metamethod ran") end })
      assert.equals(3, ns.Import.Plan(trapped, {}, ns.Store, {}).found)
      local row = setmetatable({}, { __index = function() error("metamethod ran") end })
      assert.equals(1, ns.Import.Plan({ row }, setmetatable({}, { __index = function() error("metamethod ran") end }), ns.Store, {}).skippedInvalid)
      -- a row with a good name and second, but no status (the status read) or no comment (the
      -- comment read), has a raising __index too: each of those reads is a rawget
      local function trap(t) return setmetatable(t, { __index = function() error("metamethod ran") end }) end
      local noStatus = ns.Import.Plan({ trap({ name = "A", second = "Kazzak" }) }, {}, ns.Store, {})
      assert.same({ 1, 0, 1 }, { noStatus.found, #noStatus.toImport, noStatus.skippedInvalid })
      local noComment = ns.Import.Plan({ trap({ name = "A", second = "Kazzak", status = "positive" }) }, {}, ns.Store, {})
      assert.same({ 1, "" }, { #noComment.toImport, noComment.toImport[1].comment })
      assertNoError()
    end)

    -- Colour stripping is linear in the length of a run of pipes (a hostile name or comment must
    -- not freeze the client on Import): C-side work is invisible to budget.within (one VM
    -- instruction), so the time is measured. 30,000 pipes took the quadratic pattern about 10 s.
    it("IR-hostile-6 a run of pipes costs linear time in a comment and a name, and the stripped text is right", function()
      load({ cn = one("Kazzak", {}) })
      local function timed(fn)
        local t = os.clock()
        local r = fn()
        return os.clock() - t, r
      end
      local run = string.rep("|", 30000)
      local rows = {}
      for i, tail in ipairs({ "x", "r", "cff112233x", "cx" }) do
        rows[i] = { name = "P" .. i, second = "Kazzak", status = "positive", comment = run .. tail }
      end
      rows[5] = { name = run .. "x", second = "Kazzak", status = "positive" }
      rows[6] = { name = "Q", second = run, status = "positive" }
      local seconds, p = timed(function() return ns.Import.Plan(rows, {}, ns.Store, {}) end)
      assert.is_true(seconds < 1, "took " .. seconds .. " s")
      -- the comments: no code after the run, an even run before r and before a code stay whole, cut to 1000
      assert.same({ 4, 2 }, { #p.toImport, p.skippedInvalid })
      for i = 1, 4 do assert.equals(string.rep("|", 1000), p.toImport[i].comment, i) end
      local odd = string.rep("|", 29999)
      local q = ns.Import.Plan({ { name = "A", second = "Kazzak", status = "positive", comment = odd .. "cff112233hi" },
        { name = "B", second = "Kazzak", status = "positive", comment = odd .. "rhi" } }, {}, ns.Store, {})
      assert.equals(string.rep("|", 1000), q.toImport[1].comment)
      assert.equals(string.rep("|", 1000), q.toImport[2].comment)
      -- the same text below the cut: an odd run drops its first pipe and the code, an even run stays
      local r = ns.Import.Plan({ { name = "A", second = "Kazzak", status = "positive", comment = "|||cff112233 |cff112233a ||r |||rb |r|r" },
        { name = "B", second = "Kazzak", status = "positive", comment = "|c12345 |cff11223 |cff1122334 |" } }, {}, ns.Store, {})
      assert.equals("|| a ||r ||b ", r.toImport[1].comment)
      assert.equals("|c12345 |cff11223 4 |", r.toImport[2].comment)
      -- a name is looked at only up to 8 x LONGEST bytes (1024) before its codes are stripped:
      -- 100 codes and a name (1006 bytes) import, a 1,060-byte one is unreadable
      local coded = ("|cff112233"):rep(100)
      local s = ns.Import.Plan({ { name = coded .. "Thrall", second = "Kazzak", status = "positive" },
        { name = coded .. ("|cff112233"):rep(5) .. "Jaina", second = "Kazzak", status = "positive" } }, {}, ns.Store, {})
      assert.same({ 1, 1, "thrall-kazzak" }, { #s.toImport, s.skippedInvalid, s.toImport[1].key })
      assertNoError()
    end)

    for _, case in ipairs({ { "a string", function() error("boom") end }, { "a table", function() error({}) end } }) do
      it("IR-hostile-4a Read that raises " .. case[1] .. " is no data: State false with 0 found, Start shows nothing, nothing recorded", function()
        load({ cn = one("Kazzak", {}) })
        source("x", { label = "X", read = case[2] })
        fake.addons.x = true
        assert.same({ false, "0 notes found in X" }, { ns.Import.Source.State("x") })
        ns.Import.Source.Start("x")
        assert.same({}, fake.shownPopups())
        assertNoError()
      end)
    end

    -- Every table of a Character Notes shape carries metamethods that raise (or never return):
    -- a CN table without realm, a bucket without notes, a ratings-only name, a name with only notes
    -- (Solo) in a bucket that has a ratings table.
    local function shape(mt)
      local function t(x) return setmetatable(x, mt) end
      return t({ realm = t({
        Kazzak = t({ notes = t({ Thrall = "x", Solo = "y" }), ratings = t({ Thrall = 1, Jaina = -1 }) }),
        Draenor = t({ ratings = t({ Garrosh = 0 }) }),
      }), profiles = t({}) })
    end
    local function plainShape()
      return { realm = { Kazzak = { notes = { Thrall = "x", Solo = "y" }, ratings = { Thrall = 1, Jaina = -1 } }, Draenor = { ratings = { Garrosh = 0 } } },
        profiles = {} }
    end

    it("IR-hostile-5 Character Notes: no metamethod of the saved data runs, Read gives the same rows, and the data is unchanged after Read, Start and Apply", function()
      local wrote = 0
      local raising = { __index = function() error("metamethod ran") end,
        __newindex = function() wrote = wrote + 1; error("write") end, __pairs = function() error("metamethod ran") end }
      local cn = shape(raising)
      load({ cn = cn })
      local before = deepcopy(cn)
      local c = { id = "retail", surnames = false }
      local rowsA, countsA = ns.Import.SOURCES[1].Read(c)
      env.CharacterNotesDB = plainShape()
      local rowsB, countsB = ns.Import.SOURCES[1].Read(c)
      assert.same(rowsB, rowsA)
      assert.same(countsB, countsA)
      assert.equals(4, #rowsA)
      env.CharacterNotesDB = cn
      local noRealm = setmetatable({ profiles = {} }, raising)
      env.CharacterNotesDB = noRealm
      assert.same({}, (ns.Import.SOURCES[1].Read(c)))
      env.CharacterNotesDB = cn
      assert.same(before, deepcopy(cn))
      start()
      assert.equals("Found 4 notes in Character Notes.", lines(last())[1])
      assert.same(before, deepcopy(cn))
      click(last(), 1)
      assert.equals(4, ns.Store.Count())
      assert.same(before, deepcopy(cn))
      assert.equals(0, wrote)
      assertNoError()
    end)

    it("IR-hostile-5b Character Notes: metamethods that never return are never run (bounded)", function()
      local looping = { __index = function() while true do end end, __newindex = function() while true do end end,
        __pairs = function() while true do end end }
      local cn = shape(looping)
      load({ cn = cn })
      local done, list = budget.within(function() return (ns.Import.SOURCES[1].Read({ id = "retail", surnames = false })) end)
      assert.is_true(done)
      assert.equals(4, #list)
      env.CharacterNotesDB = setmetatable({}, looping)
      local done2, empty = budget.within(function() return (ns.Import.SOURCES[1].Read({ id = "retail" })) end)
      assert.is_true(done2)
      assert.same({}, empty)
      assertNoError()
    end)
  end)
end)
