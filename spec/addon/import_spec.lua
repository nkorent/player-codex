-- Import from Character Notes (TASK-015; PRD-IMP-REQ-001..013, LIST-011, SAFE-009, DR-005,
-- DR-010; DESIGN.md Settings and Import, Fixed strings). Character Notes' data are fixtures
-- in its real shape (spec/fixtures/characternotes/, facts from its source), handed to the
-- env as the CharacterNotesDB global before the addon loads (the TOC's OptionalDeps:
-- Character Notes loads first). Popups go through the StaticPopup fake, the Settings block
-- through the Settings fake (spec/helpers/apis.lua), and the lock through
-- fake.changeRestriction: Guard.IsChatLocked is never stubbed.
-- Groups: AC the 42/3 scenario, RR second run, MF malformed (IMP-012), RT realm-less names
-- (IMP-013), SH ratings as Character Notes saves them (IMP-006), NW nothing written before confirm (IMP-004), ST button states, CT containment
-- (DR-005), PV preview, NO nothing new, SU summary, PL plan rules, FX fixtures, LK the
-- SAFE-009 proof, BG bounded cost, RG registration, EL the empty list window (LIST-010/011).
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
  for _, f in ipairs({ ... }) do out[#out + 1] = f end
  return out
end
local FILES = files("UI/Dialogs.lua", "UI/SettingsPanel.lua")
-- The empty list's host: the list window and what it opens (the TOC's order).
local LIST = files("Integrations/Slash.lua", "UI/Dialogs.lua", "UI/WindowPosition.lua", "UI/Hairline.lua",
  "UI/NoteWindow.lua", "UI/SettingsPanel.lua", "UI/ListWindow.lua")
local NOT_LOADED = "Character Notes isn't loaded. Enable it in the AddOns list, type /reload, then import."
local PAUSED = "Paused while Blizzard restricts addons. Back when it ends."
local SKIPPED = "Skipped %d: already in your codex, duplicates or unreadable."
local GREEN, MUTED = design.color("status-positive-text"), design.color("muted-warm")
local NOW = 1764000000

local function fixture(name) return dofile("spec/fixtures/characternotes/" .. name .. ".lua") end
-- A colour token of DESIGN.md itself, as three bytes.
local function token(name) return { design.bytes(design.color(name)) } end
local function bytes(c) return { math.floor(c[1] * 255 + 0.5), math.floor(c[2] * 255 + 0.5), math.floor(c[3] * 255 + 0.5) } end
local function deepcopy(v)
  if type(v) ~= "table" then return v end
  local out = {}
  for k, x in pairs(v) do out[deepcopy(k)] = deepcopy(x) end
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
  end
  local function lock() fake.changeRestriction(T.PvPMatch, true); fake.flush() end
  local function unlock() fake.changeRestriction(T.PvPMatch, false); fake.flush() end
  local function last() local shown = fake.shownPopups(); return shown[#shown] end
  local function lines(p)
    local out = {}
    for line in (p.text .. "\n"):gmatch("([^\n]*)\n") do out[#out + 1] = line end
    return out
  end
  local function plan(cn, client) return ns.Import.Plan(cn, ns.Store, { surnames = client == "forever" }) end
  local function counts(p) return { p.found, #p.toImport, p.skippedExisting, p.skippedDuplicates, p.skippedInvalid } end
  local function show() fake.settings.open(); fake.settings.select(fake.settings.added[1]) end
  local function button() return fake.named("PlayerCodexSettingsImport") end
  -- The font string anchored to the import button (TASK-014's reason line); not the button's
  -- own centred Text, which the template anchors to it too (TASK-020).
  local function reason()
    return fake.find(function(w)
      local p = w.points[1]
      return w.kind == "FontString" and p ~= nil and p[2] == button() and w.parent ~= button()
    end)
  end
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
  local function start() ns.Import.Source.Start() end

  describe("the 42/3 scenario", function()
    it("AC1 previews found 42, 39 to import, 3 skipped, and leaves the 3 originals unchanged", function()
      load({ cn = fixture("retail42"), notes = existing() })
      local before = deepcopy(db().notes)
      start()
      local p = last()
      assert.equals("PLAYERCODEX_IMPORT", p.which)
      assert.same({ "Found 42 notes in Character Notes.", green("39 will be imported."),
        muted("3 you already have will be skipped.") }, lines(p))
      fake.clickPopup(p, 1)
      assert.equals(42, ns.Store.Count())
      for _, key in ipairs(EXISTING) do assert.same(before[key], ns.Store.Get(key)) end
      local done = last()
      assert.equals("PLAYERCODEX_IMPORT_RESULT", done.which)
      assert.same({ "Imported 39 notes.", skipped(3) }, lines(done))
    end)

    it("AC2 stores each import with its name, status, comment, time and source", function()
      load({ cn = fixture("retail42"), notes = existing() })
      start()
      fake.clickPopup(last(), 1)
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
      fake.clickPopup(last(), 1)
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
        muted("3 you already have will be skipped.") }, lines(last()))
      fake.clickPopup(last(), 1)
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
      assert.equals(3, ns.Import.Count(cn))
      start()
      fake.clickPopup(last(), 1)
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
        assert.equals(1, ns.Import.Count(cn))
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
      local p = ns.Import.Plan(env.CharacterNotesDB, { Get = function(k) asked[#asked + 1] = k; return {} end }, {})
      assert.same({ "thrall-kazzak" }, asked)
      assert.same({ 2, 0, 1, 1, 0 }, counts(p))
    end)

    it("NW3 the preview, Cancel and Esc write nothing; Import writes", function()
      load({ cn = fixture("retail") })
      local before = deepcopy(db())
      start()
      assert.same(before, db())
      fake.clickPopup(last(), 2)
      start()
      assert.is_true(fake.escapePopups())
      assert.same(before, db())
      start()
      fake.clickPopup(last(), 1)
      assert.equals(7, ns.Store.Count())
    end)

    it("NW4 a note saved while the preview is open is not overwritten", function()
      load({ cn = one("Kazzak", { Thrall = "a", Jaina = "b" }) })
      start()
      ns.Store.Save("thrall-kazzak", { status = "negative", comment = "mine" })
      fake.clickPopup(last(), 1)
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
      fake.clickPopup(last(), 1)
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

    it("ST2 not loaded: disabled with the reload hint in Warm Muted; a click opens nothing", function()
      load()
      show()
      assert.is_false(button():IsEnabled())
      assert.equals(NOT_LOADED, reason().text)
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

    it("ST6 State: false alone while locked; false and the hint, no tone, when not loaded", function()
      load({ cn = fixture("retail") })
      local State = ns.Import.Source.State
      lock()
      assert.same({ n = 1, false }, { n = select("#", State()), State() })
      load()
      State = ns.Import.Source.State
      assert.same({ n = 2, false, NOT_LOADED }, { n = select("#", State()), State() })
    end)

    for _, case in ipairs({ { "a string", "CharacterNotes" }, { "a number", 42 }, { "true", true },
      { "a function", function() end } }) do
      it("ST7 a CharacterNotesDB that is " .. case[1] .. " is not loaded", function()
        load({ cn = case[2] })
        assert.is_false(ns.Import.Available())
        assert.same({ false, NOT_LOADED }, { ns.Import.Source.State() })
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
      contained.assert_contained(function() fake.clickPopup(p, 1) end, opts({ { ns.Store, "Save" } }))
      assert.is_false(p.shown)
      assert.same({}, fake.shownPopups())
    end)

    it("CT2 a failing plan on the button's click is contained; no popup", function()
      load({ cn = fixture("retail") })
      show()
      contained.assert_contained(function() fake.click(button()) end, opts({ { ns.Import, "Plan" } }))
      assert.same({}, fake.shownPopups())
    end)

    it("CT3 a failing count is contained; the button stays disabled with no line", function()
      load({ cn = fixture("retail") })
      contained.assert_contained(show, opts({ { ns.Import, "Count" } }))
      assert.is_false(button():IsEnabled())
      assert.equals("", reason().text)
    end)

    it("CT4 every handler the game calls is a Guard.Safe wrapper; the report has none", function()
      load({ cn = fixture("retail") })
      start()
      ns.Dialogs.ImportDone(1, 0)
      assert.is_true(ns.Guard.IsWrapped(fake.popupDialogs.PLAYERCODEX_IMPORT.OnAccept))
      assert.is_true(ns.Guard.IsWrapped(ns.Import.Source.State))
      assert.is_true(ns.Guard.IsWrapped(ns.Import.Source.Start))
      local result = fake.popupDialogs.PLAYERCODEX_IMPORT_RESULT
      assert.is_nil(result.OnAccept)
      assert.is_nil(result.OnCancel)
    end)
  end)

  describe("the preview (DESIGN.md Settings and Import)", function()
    it("PV1 three lines, Import then Cancel, closes on Esc, shows while dead", function()
      load({ cn = fixture("retail"), notes = { ["thrall-kazzak"] = note("positive", "mine") } })
      fake.dead = true
      start()
      local p = last()
      assert.equals("PLAYERCODEX_IMPORT", p.which)
      local dialog = fake.popupDialogs.PLAYERCODEX_IMPORT
      assert.equals("", dialog.text)
      assert.same({ "Import", "Cancel" }, { dialog.button1, dialog.button2 })
      assert.is_true(dialog.hideOnEscape)
      assert.is_true(dialog.whileDead)
      assert.same({ "Found 10 notes in Character Notes.", green("6 will be imported."),
        muted("4 you already have will be skipped.") }, lines(p))
    end)

    it("PV2 its lines and buttons come from the locale", function()
      load({ cn = fixture("retail") })
      ns.Locale._use("deDE")
      ns.Locale.register("deDE", {
        ["Found %d notes in Character Notes."] = { one = "%d Notiz gefunden.", other = "%d Notizen gefunden." },
        ["%d will be imported."] = { one = "%d wird importiert.", other = "%d werden importiert." },
        ["%d you already have will be skipped."] = { one = "%d vorhanden.", other = "%d vorhanden (alle)." },
        Import = "Importieren", Cancel = "Abbrechen",
      })
      start()
      assert.same({ "10 Notizen gefunden.", green("7 werden importiert."), muted("3 vorhanden (alle).") }, lines(last()))
      local dialog = fake.popupDialogs.PLAYERCODEX_IMPORT
      assert.same({ "Importieren", "Abbrechen" }, { dialog.button1, dialog.button2 })
    end)

    it("PV3 every line says its meaning without colour", function()
      load({ cn = fixture("retail") })
      start()
      local plain = last().text:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")
      assert.equals("Found 10 notes in Character Notes.\n7 will be imported.\n3 you already have will be skipped.", plain)
    end)

    it("PV4 one note reads in the singular", function()
      load({ cn = one("Kazzak", { Thrall = "x" }) })
      start()
      assert.same({ "Found 1 note in Character Notes.", green("1 will be imported."),
        muted("0 you already have will be skipped.") }, lines(last()))
    end)
  end)

  describe("nothing new, and the summary", function()
    it("NO1 nothing importable: the nothing-new text with a single Okay, closed by Esc", function()
      load({ cn = one("Kazzak", { Thrall = "x" }, { Jaina = 2 }), notes = { ["thrall-kazzak"] = note("neutral", "") } })
      start()
      local p = last()
      assert.equals("PLAYERCODEX_IMPORT_RESULT", p.which)
      assert.equals("Nothing new to import. All 2 notes are already in your codex.", p.text)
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
      fake.clickPopup(last(), 1)
      local p = last()
      assert.equals("PLAYERCODEX_IMPORT_RESULT", p.which)
      assert.same({ "Imported 1 note.", skipped(1) }, lines(p))
      start()
      assert.equals("Nothing new to import. All 2 notes are already in your codex.", last().text)
      assert.is_true(fake.popupDialogs.PLAYERCODEX_IMPORT_RESULT.whileDead)
    end)

    it("SU1 Forever: the summary counts imported and skipped, with Okay alone", function()
      load({ client = "forever", cn = fixture("forever") })
      start()
      fake.clickPopup(last(), 1)
      local p = last()
      assert.equals("PLAYERCODEX_IMPORT_RESULT", p.which)
      assert.same({ "Imported 7 notes.", skipped(3) }, lines(p))
      assert.equals("Okay", p.button1)
      assert.is_nil(p.button2)
      assert.equals("Sells portals", ns.Store.Get("ysolde").comment)
      assert.equals("negative", ns.Store.Get("garrosh hellscream").status)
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
      assert.equals(0, ns.Import.Count(cn))
    end)

    it("PL8 a long note is cut to 1000 characters by the store", function()
      local cn = one("Kazzak", { Thrall = ("\195\169"):rep(1500) })
      load({ cn = cn })
      assert.equals(1, ns.Import.Apply(plan(cn)))
      assert.equals(("\195\169"):rep(1000), ns.Store.Get("thrall-kazzak").comment)
    end)

    for _, f in ipairs({ { "forever", "forever" }, { "retail", "retail" }, { "retail42", "retail" } }) do
      it("PL9 " .. f[1] .. ": found is the sum of the four outcomes, and Count agrees", function()
        local cn = fixture(f[1])
        load({ client = f[2], cn = cn })
        local p = plan(cn, f[2])
        assert.equals(p.found, #p.toImport + p.skippedExisting + p.skippedDuplicates + p.skippedInvalid)
        assert.equals(p.found, ns.Import.Count(cn))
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
      fake.clickPopup(last(), 1)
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
    -- Guard.CanRead, every Names, Store and Dialogs function, and Import.Count/Plan/Apply.
    local function spies()
      local s = { CanRead = ui.spy(ns.Guard, "CanRead") }
      for _, mod in ipairs({ { "Names", ns.Names }, { "Store", ns.Store }, { "Dialogs", ns.Dialogs } }) do
        local keys = {}
        for k, v in pairs(mod[2]) do if type(v) == "function" then keys[#keys + 1] = k end end
        for _, k in ipairs(keys) do s[mod[1] .. "." .. k] = ui.spy(mod[2], k) end
      end
      for _, k in ipairs({ "Count", "Plan", "Apply" }) do s["Import." .. k] = ui.spy(ns.Import, k) end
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
      assert.same({ false }, { ns.Import.Source.State() })
      assert.is_false(ns.Import.Available())
      assert.equals(0, total(s))
      assert.equals(0, n[1])
      assert.same({}, fake.shownPopups())
    end)

    it("LK2 unlocked control: the same calls read it, plan and preview", function()
      local cn = fixture("retail")
      load({ cn = cn })
      local s, n = spies(), touches(cn)
      assert.is_true((ns.Import.Source.State()))
      start()
      assert.equals(1, s["Import.Count"].n)
      assert.equals(1, s["Import.Plan"].n)
      assert.equals(1, s["Dialogs.ConfirmImport"].n)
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
      assert.equals(99, ns.Import.Count(cn))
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
        Kazzak = trapped({ notes = trapped({ Thrall = "x" }), ratings = trapped({ Thrall = 1, Jaina = 1 }) }),
        Draenor = trapped({ notes = trapped({ Garrosh = "y" }) }),
      }) })
      load({ cn = cn })
      local done, p = budget.within(function() return plan(cn) end)
      assert.is_true(done)
      assert.same({ 3, 3 }, { p.found, #p.toImport })
      local done2, empty = budget.within(function() return plan(trapped({})) end)
      assert.is_true(done2)
      assert.equals(0, empty.found)
      local done3, enabled = budget.within(function() return ns.Import.Source.State() end)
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
      local done2, counted = budget.within(function() return ns.Import.Count(cn) end, 5e6)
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
      assert.is_true((ns.Import.Source.State()))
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

  describe("the empty list window", function()
    local function window() return fake.named("PlayerCodexListWindow") end
    local function area() return window().Import end
    local function openList() ns.ListWindow.Open() end
    local function lineColor() return bytes({ area().Line:GetTextColor() }) end

    it("EL1 an importable Character Notes shows the button and the found line; the click previews", function()
      load({ cn = fixture("retail"), files = LIST })
      openList()
      assert.is_true(fake.visible(window().Empty))
      assert.is_true(fake.visible(area()))
      assert.is_true(fake.visible(area().Button))
      assert.is_true(area().Button:IsEnabled())
      assert.equals("Import from Character Notes", area().Button:GetText())
      assert.equals("10 notes found in Character Notes", area().Line:GetText())
      assert.same(token("muted-warm"), lineColor())
      fake.click(area().Button)
      local p = last()
      assert.equals("PLAYERCODEX_IMPORT", p.which)
      assert.same({ "Found 10 notes in Character Notes.", green("7 will be imported."),
        muted("3 you already have will be skipped.") }, lines(p))
      assertNoError()
    end)

    it("EL2 without Character Notes neither the button nor its line shows", function()
      load({ files = LIST })
      openList()
      assert.is_true(fake.visible(window().Empty))
      assert.is_false(fake.visible(area().Button))
      assert.is_false(fake.visible(area().Line))
      assert.is_nil(next(fake.shownPopups()))
    end)

    it("EL3 Character Notes with nothing in it hides the area", function()
      load({ cn = one("Kazzak", {}), files = LIST })
      openList()
      assert.is_true(fake.visible(window().Empty))
      assert.is_false(fake.visible(area()))
      assert.is_false(fake.visible(area().Button))
    end)

    it("EL4 while locked the button is disabled with the amber paused line, and the source is never asked", function()
      load({ cn = fixture("retail"), files = LIST })
      local asked = ui.spy(ns.Import.Source, "State")
      lock()
      openList()
      assert.is_true(fake.visible(area().Button))
      assert.is_false(area().Button:IsEnabled())
      assert.equals(PAUSED, area().Line:GetText())
      assert.same(token("status-neutral-text"), lineColor())
      assert.equals(0, asked.n)
      fake.click(area().Button)
      assert.is_nil(next(fake.shownPopups()))
      unlock()
      assert.equals(1, asked.n)
      assert.is_true(area().Button:IsEnabled())
      assert.equals("10 notes found in Character Notes", area().Line:GetText())
      assert.same(token("muted-warm"), lineColor())
    end)

    it("EL5 importing from the list swaps the empty state for the seven notes", function()
      load({ cn = fixture("retail"), files = LIST })
      openList()
      fake.click(area().Button)
      fake.clickPopup(last(), 1)
      fake.flush()
      assert.same({ "Imported 7 notes.", skipped(3) }, lines(last()))
      assert.is_false(fake.visible(window().Empty))
      assert.equals(7, ns.Store.Count())
      assert.equals(7, #window().ScrollBox:GetFrames())
      assert.equals("7 notes", window().Count:GetText())
      assertNoError()
    end)
  end)
end)
