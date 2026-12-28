-- Store (DR-007) on its own: pure Migrate, Load with the clock and the readability check
-- injected, merge Save, the 1000-character comment limit, settings and OnChange. Init's
-- wiring (ADDON_LOADED, the real SavedVariables) is spec/addon/init_spec.lua.
local addon = require("spec.helpers.addon")
local secret = require("spec.helpers.secret")
local contained = require("spec.helpers.contained")
local budget = require("spec.helpers.budget")

local function fixture(name) return dofile("spec/fixtures/store/" .. name .. ".lua") end

local function deepcopy(v)
  if type(v) ~= "table" then return v end
  local out = {}
  for k, x in pairs(v) do out[deepcopy(k)] = deepcopy(x) end
  return out
end

local function count(t)
  local n = 0
  for _ in pairs(t) do n = n + 1 end
  return n
end

local function with(t, changes)
  local out = deepcopy(t)
  for k, v in pairs(changes) do out[k] = v end
  return out
end

-- The number of UTF-8 characters of s, counted independently of Store: every byte that
-- is not 10xxxxxx starts one.
local function chars(s)
  local n = 0
  for i = 1, #s do
    local b = s:byte(i)
    if b < 0x80 or b >= 0xC0 then n = n + 1 end
  end
  return n
end

-- The M6 defaults (TASK-025): Group Finder notes on, icon only, the default words; and M8's
-- (TASK-032): ratings in player lists on; (TASK-038) the welcome card not seen yet.
local M6 = { lfgNotes = true, markerShowIcon = true, markerShowWord = false, markerWordSource = "default",
  markerWords = { positive = "", neutral = "", negative = "" }, listMarkers = true, introSeen = false,
  minimapButton = true, minimapAngle = 200, -- 1.1.0 (TASK-047): the minimap button
  askAfterGroup = true, rateWatch = {}, -- 1.2.0 (TASK-051): the rate line on, GroupWatch's state
  acceptShared = true, -- 1.3.0 (TASK-053): offers of shared notes taken
  guildSync = false } -- 1.5.0 (TASK-058): Guild sync off
local function settings(t)
  local out = deepcopy(M6)
  for k, v in pairs(t) do out[k] = v end
  return out
end
local FRESH = settings({ chatIcons = true, tooltipNotes = true, windows = {} })
local INF = 1 / 0

describe("Store", function()
  local ns, env, calls, Store, clock
  local function now() return clock end
  local function load(db, client)
    return Store.Load(db, { client = client or "forever", now = now, canRead = ns.Guard.CanRead })
  end
  -- The note a bare Save("k", {}) at 1000 creates.
  local function bare(key)
    return { name = key or "k", status = "neutral", comment = "", created = 1000, updated = 1000, source = "codex" }
  end

  before_each(function()
    ns, env = addon.load({ "Core/Util.lua", "Core/Guard.lua", "Core/Format.lua", "Core/Store.lua" })
    calls = secret.install(env)
    Store = ns.Store
    clock = 1000
  end)

  describe("Migrate", function()
    local function freshStore(client)
      return { version = 4, client = client, notes = {}, settings = FRESH, sync = { counter = 0, own = {}, gone = {}, chars = {}, closed = { counter = 0, own = {}, gone = {} } },
        guilds = {}, history = {}, ignored = { members = {}, ids = {}, changes = {} }, log = {} }
    end

    for _, case in ipairs({ { "nil", nil }, { "{}", {} }, { "42", 42 }, { '"x"', "x" }, { "true", true }, { "false", false } }) do
      it("makes a fresh version 4 store of " .. case[1], function()
        local db, mismatch = Store.Migrate(case[2], "forever")
        assert.same(freshStore("forever"), db)
        assert.is_nil(mismatch)
      end)
    end

    it("migrates a table in place and returns it", function()
      local t = fixture("v0")
      assert.is_true(rawequal(t, (Store.Migrate(t, "forever"))))
    end)

    it("upgrades the unversioned fixture", function()
      local db = Store.Migrate(fixture("v0"), "forever")
      assert.equals(4, db.version)
      assert.equals("forever", db.client)
      assert.same(fixture("v0").notes, db.notes)
      assert.same(settings({ chatIcons = false, tooltipNotes = true, windows = {} }), db.settings)
    end)

    it("leaves the complete version 4 fixture exactly as it is", function()
      assert.same(fixture("v4"), (Store.Migrate(fixture("v4"), "forever")))
    end)

    it("ST4-step upgrades the complete version 3 fixture to version 4, the rest as it was (step 4 is additive)", function()
      assert.same(fixture("v4"), (Store.Migrate(fixture("v3"), "forever")))
    end)

    it("upgrades the complete version 2 fixture to version 4, the rest as it was (steps 3 and 4 are additive)", function()
      assert.same(fixture("v4"), (Store.Migrate(fixture("v2"), "forever")))
    end)

    -- Step 2 (1.0.1, TASK-046, PRD-ONB-REQ-037): 1.0.0 recorded the tour as seen when the What's
    -- new card closed, so every store from before 1.0.1 has the tour not seen once.
    for _, seen in ipairs({ true, false }) do
      it("step 2 upgrades the version 1 fixture with introSeen " .. tostring(seen) .. ": introSeen false, version 4, the rest as it was", function()
        local t = fixture("v1")
        t.settings.introSeen = seen
        t.settings.newsSeen = "1.0.0"
        local want = fixture("v4")
        want.settings.newsSeen = "1.0.0"
        assert.same(want, (Store.Migrate(t, "forever")))
      end)
    end

    it("step 2 leaves a version 2 store's introSeen true as it is (it runs once)", function()
      local t = fixture("v2")
      t.settings.introSeen = true
      assert.is_true(Store.Migrate(t, "forever").settings.introSeen)
    end)

    it("step 2 on a store whose settings are no table: no error, the defaults after it", function()
      for _, bad in ipairs({ 42, "x", true }) do
        local db = Store.Migrate({ version = 1, settings = bad }, "forever")
        assert.equals(4, db.version)
        assert.is_false(db.settings.introSeen)
      end
    end)

    for _, name in ipairs({ "v0", "v1", "v2", "v3", "v4", "malformed", "newer", "corrupt" }) do
      it("is idempotent on the " .. name .. " fixture", function()
        local once, m1 = Store.Migrate(fixture(name), "forever")
        local snapshot = deepcopy(once)
        local twice, m2 = Store.Migrate(once, "forever")
        assert.same(snapshot, twice)
        assert.equals(m1, m2)
      end)
    end

    -- Stored versions that are no version number: read as unversioned (0). Each must also
    -- come back in a bounded time: the steps run from the stored version up, so a huge
    -- negative one would loop for ever (a hand-edited or corrupt SavedVariables file
    -- must not freeze the login).
    local UNVERSIONED = {
      { "a missing", nil }, { 'a string ("1")', "1" }, { "a fractional (1.5)", 1.5 }, { "a small fraction (-0.5)", -0.5 },
      { "a NaN", 0 / 0 }, { "an infinite", INF }, { "a -infinite", -INF }, { "a zero", 0 }, { "a negative (-3)", -3 },
      { "a table", { 1 } }, { "a negative million", -1e6 }, { "a negative ten billion", -1e10 },
      { "a negative 2^53", -(2 ^ 53) }, { "a negative 1e16", -1e16 }, { "a negative 1e300", -1e300 },
    }
    -- Whole numbers above any version this addon will have: a newer addon's store, kept.
    local NEWER = { { "100", 100 }, { "2^53", 2 ^ 53 }, { "1e16", 1e16 }, { "1e300", 1e300 } }

    describe("versions", function()
      for _, case in ipairs(UNVERSIONED) do
        it("reads " .. case[1] .. " version as unversioned and makes it 4, keeping every note", function()
          local note = { name = "K", status = "negative", comment = "c", created = 1, updated = 2, source = "codex" }
          local finished, db = budget.within(function()
            return Store.Migrate({ version = case[2], notes = { k = deepcopy(note) } }, "forever")
          end)
          assert.is_true(finished)
          assert.equals(4, db.version)
          assert.same({ k = note }, db.notes)
        end)
      end

      for _, case in ipairs(NEWER) do
        it("keeps " .. case[1] .. " as a newer version, in a bounded time, with its notes", function()
          local note = { name = "K", status = "negative", comment = "c", created = 1, updated = 2, source = "codex" }
          local finished, db = budget.within(function()
            return Store.Migrate({ version = case[2], notes = { k = deepcopy(note) } }, "forever")
          end)
          assert.is_true(finished)
          assert.equals(case[2], db.version)
          assert.same({ k = note }, db.notes)
        end)
      end

      it("keeps a newer version, its unknown fields and its notes", function()
        local db = Store.Migrate(fixture("newer"), "forever")
        assert.equals(99, db.version)
        assert.same({ kept = true }, db.future)
        assert.same(fixture("newer").notes, db.notes)
        assert.equals("dark", db.settings.theme)
      end)
    end)

    describe("steps", function()
      local log
      local function step(v)
        return function(db) log[#log + 1] = { v = v, db = db, notes = type(db.notes) } end
      end
      local function ran()
        local out = {}
        for i, e in ipairs(log) do out[i] = e.v end
        return out
      end
      before_each(function()
        log = {}
        Store.VERSION = 3
        for v = 1, 3 do Store.STEPS[v] = step(v) end
      end)

      for _, case in ipairs({ { "unversioned", nil, { 1, 2, 3 } }, { "1", 1, { 2, 3 } }, { "2", 2, { 3 } },
        { "3", 3, {} }, { "5", 5, {} } }) do
        it("runs each step from the stored version up once, in order: from " .. case[1], function()
          local db = Store.Migrate({ version = case[2] }, "forever")
          assert.same(case[3], ran())
          assert.equals(math.max(case[2] or 0, 3), db.version)
        end)
      end

      for _, case in ipairs(UNVERSIONED) do
        it("runs every step, from the first, for " .. case[1] .. " version, in a bounded time", function()
          local finished, db = budget.within(function() return Store.Migrate({ version = case[2] }, "forever") end)
          assert.is_true(finished)
          assert.same({ 1, 2, 3 }, ran())
          assert.equals(3, db.version)
        end)
      end

      for _, case in ipairs(NEWER) do
        it("runs no step for " .. case[1] .. " version, in a bounded time", function()
          local finished = budget.within(function() return Store.Migrate({ version = case[2] }, "forever") end)
          assert.is_true(finished)
          assert.same({}, ran())
        end)
      end

      it("hands each step the store itself, before the notes and settings are repaired", function()
        local t = { version = 2 }
        Store.Migrate(t, "forever")
        assert.is_true(rawequal(t, log[1].db))
        assert.equals("nil", log[1].notes)
      end)

      it("skips a version that has no step", function()
        Store.STEPS[2] = nil
        Store.Migrate({ version = 1 }, "forever")
        assert.same({ 3 }, ran())
      end)
    end)

    describe("notes (DATA-011)", function()
      local before, db
      before_each(function()
        before = fixture("malformed")
        db = Store.Migrate(fixture("malformed"), "forever")
      end)

      it("keeps a note with an unknown status, as neutral, everything else untouched", function()
        assert.same(with(before.notes["weird status"], { status = "neutral" }), db.notes["weird status"])
      end)

      local rows = {
        { "no status", { status = "neutral" } },
        { "capital status", { status = "neutral" } },
        { "number comment", { comment = "" } },
        { "no name", { name = "no name" } },
        { "blank name", { name = "blank name" } },
        { "bad source", { source = "codex" } },
        { "no stamps", { created = 0, updated = 0 } },
        { "nan stamps", { created = 0, updated = 0 } },
      }
      for _, row in ipairs(rows) do
        it("repairs one field and nothing else: " .. row[1], function()
          assert.same(with(before.notes[row[1]], row[2]), db.notes[row[1]])
        end)
      end

      it("keeps details of the wrong type and a comment over the limit as they are", function()
        assert.same(before.notes["odd details"], db.notes["odd details"])
        assert.same(before.notes["long comment"], db.notes["long comment"])
        assert.equals(1500, #db.notes["long comment"].comment)
      end)

      it("keeps entries that are not notes untouched", function()
        assert.equals("Griefed us in Arathi.", db.notes["a string"])
        assert.equals(7, db.notes["a number"])
        assert.same({ name = "Twelve", status = "weird" }, db.notes[12])
      end)

      it("loses no note", function()
        assert.equals(14, count(before.notes))
        assert.equals(14, count(db.notes))
      end)

      -- Each stamp is repaired on its own: a valid one beside a broken one stays, and a
      -- broken one is 0, whatever the other is.
      local stamps = {
        { "a -infinite created", { created = -INF, updated = 20 }, { created = 0, updated = 20 } },
        { "a -infinite updated", { created = 10, updated = -INF }, { created = 10, updated = 0 } },
        { "a +infinite created", { created = INF, updated = 20 }, { created = 0, updated = 20 } },
        { "a NaN updated", { created = 10, updated = 0 / 0 }, { created = 10, updated = 0 } },
        { "a string created", { created = "10", updated = 20 }, { created = 0, updated = 20 } },
        { "no updated beside a created", { created = 10 }, { created = 10, updated = 0 } },
        { "no created beside an updated", { updated = 20 }, { created = 0, updated = 20 } },
      }
      for _, row in ipairs(stamps) do
        it("repairs " .. row[1] .. " and keeps the other stamp", function()
          local note = with({ name = "K", status = "neutral", comment = "", source = "codex" }, row[2])
          local t = Store.Migrate({ notes = { k = note } }, "forever")
          assert.same(with({ name = "K", status = "neutral", comment = "", source = "codex" }, row[3]), t.notes.k)
        end)
      end

      it("repairs every field of a note given as an empty table", function()
        local t = Store.Migrate({ notes = { k = {} } }, "forever")
        assert.same({ name = "k", status = "neutral", comment = "", source = "codex", created = 0, updated = 0 }, t.notes.k)
      end)

      it("keeps finite stamps, whole or not, and every valid status and source", function()
        local a = { name = "A", comment = "", status = "positive", source = "characternotes", created = 1.5, updated = -2 }
        local b = { name = "B", comment = "", status = "negative", source = "codex", created = 0, updated = 3 }
        local t = Store.Migrate({ notes = { a = deepcopy(a), b = deepcopy(b) } }, "forever")
        assert.same(a, t.notes.a)
        assert.same(b, t.notes.b)
      end)

      it("makes a notes field of the wrong type an empty table", function()
        assert.same({}, Store.Migrate(fixture("corrupt"), "forever").notes)
      end)
    end)

    describe("settings", function()
      it("fills missing settings and replaces values of the wrong type with the defaults", function()
        local t = Store.Migrate({ settings = { chatIcons = "yes", tooltipNotes = 1, windows = 5 } }, "forever")
        assert.same(FRESH, t.settings)
        assert.same(FRESH, Store.Migrate({ settings = {} }, "forever").settings)
      end)

      it("keeps false toggles, the windows' contents and unknown settings", function()
        local w = { NoteWindow = { "CENTER", 1, 2 } }
        local t = Store.Migrate({ settings = { chatIcons = false, tooltipNotes = false, windows = w, future = 7 } }, "forever")
        assert.same(settings({ chatIcons = false, tooltipNotes = false, windows = { NoteWindow = { "CENTER", 1, 2 } },
          future = 7 }), t.settings)
        assert.is_true(rawequal(w, t.settings.windows))
      end)

      it("makes settings of the wrong type the defaults", function()
        assert.same(FRESH, Store.Migrate(fixture("corrupt"), "forever").settings)
      end)

      it("gives each store its own windows table", function()
        local a = Store.Migrate({}, "forever")
        a.settings.windows.NoteWindow = { "CENTER", 0, 0 }
        local b = Store.Migrate({}, "forever")
        assert.same({}, b.settings.windows)
        assert.is_false(rawequal(a.settings.windows, b.settings.windows))
      end)
    end)

    describe("client stamp (DATA-013)", function()
      for _, c in ipairs({ "forever", "retail" }) do
        it("stamps an unstamped store with the client: " .. c, function()
          local db, mismatch = Store.Migrate(fixture("v0"), c)
          assert.equals(c, db.client)
          assert.is_nil(mismatch)
        end)
      end

      it("reports no mismatch for a store stamped with the client", function()
        local db, mismatch = Store.Migrate(fixture("v4"), "forever")
        assert.equals("forever", db.client)
        assert.is_nil(mismatch)
      end)

      for _, pair in ipairs({ { "retail", "forever" }, { "forever", "retail" } }) do
        it("keeps a store stamped " .. pair[1] .. " on " .. pair[2] .. ", every note untouched, and reports the stamp", function()
          local t = fixture("v4")
          t.client = pair[1]
          local before = deepcopy(t)
          local db, mismatch = Store.Migrate(t, pair[2])
          assert.equals(pair[1], mismatch)
          assert.same(before, db)
        end)
      end

      it("reports a stamp of false, and keeps it: it is a stamp, not an unstamped store", function()
        local db, mismatch = Store.Migrate({ client = false }, "forever")
        assert.is_false(mismatch)
        assert.is_false(db.client)
        db, mismatch = Store.Migrate(db, "retail")
        assert.is_false(mismatch)
        assert.is_false(db.client)
      end)

      it("reports a stamp that is no client name, and keeps it", function()
        local db, mismatch = Store.Migrate(fixture("corrupt"), "forever")
        assert.equals(42, mismatch)
        assert.equals(42, db.client)
      end)

      for _, case in ipairs({ { "nil", nil }, { '"classic"', "classic" }, { "18", 18 } }) do
        it("stamps nothing and reports nothing for " .. case[1] .. " as the client", function()
          local db, mismatch = Store.Migrate({}, case[2])
          assert.is_nil(db.client)
          assert.is_nil(mismatch)
          db, mismatch = Store.Migrate({ client = "retail" }, case[2])
          assert.equals("retail", db.client)
          assert.is_nil(mismatch)
        end)
      end
    end)

    it("runs without Guard (pure)", function()
      local pure = addon.load({ "Core/Util.lua", "Core/Format.lua", "Core/Store.lua" })
      assert.is_nil(pure.Guard)
      assert.same(freshStore("retail"), (pure.Store.Migrate(nil, "retail")))
    end)
  end)

  describe("Load", function()
    it("migrates, binds and returns the store and the mismatch", function()
      local t = fixture("v4")
      t.client = "retail"
      local db, mismatch = load(t)
      assert.is_true(rawequal(t, db))
      assert.equals("retail", mismatch)
      assert.equals("Thrall Doomhammer", Store.Get("thrall doomhammer").name)
    end)

    local bad = {
      { "no opts", function() return nil end },
      { "opts 42", function() return 42 end },
      { "no now", function() return { client = "forever", canRead = ns.Guard.CanRead } end },
      { "now = 1000", function() return { client = "forever", now = 1000, canRead = ns.Guard.CanRead } end },
      { "no canRead", function() return { client = "forever", now = now } end },
      { "canRead = true", function() return { client = "forever", now = now, canRead = true } end },
    }
    for _, case in ipairs(bad) do
      it("with bad opts returns the store untouched and binds nothing: " .. case[1], function()
        local t = fixture("v0")
        local db, mismatch = Store.Load(t, case[2]())
        assert.is_true(rawequal(t, db))
        assert.is_nil(mismatch)
        assert.same(fixture("v0"), t)
        assert.is_nil(Store.Get("thrall doomhammer"))
        assert.is_false(Store.Save("x", {}))
        assert.equals(0, Store.Count())
      end)
    end

    it("binds the store a second Load gives", function()
      load(fixture("v4"))
      load({ notes = { other = { name = "Other" } } })
      assert.is_nil(Store.Get("thrall doomhammer"))
      assert.equals("Other", Store.Get("other").name)
    end)

    it("leaves everything inert before the first Load", function()
      assert.is_nil(Store.Get("thrall doomhammer"))
      assert.is_false(Store.Save("k", {}))
      assert.is_false(Store.Delete("k"))
      assert.same({}, Store.All())
      assert.equals(0, Store.Count())
      assert.is_nil(Store.Setting("chatIcons"))
      assert.is_false(Store.SetSetting("chatIcons", false))
    end)
  end)

  describe("Get", function()
    local db
    before_each(function() db = load(fixture("malformed")) end)

    it("returns the stored note itself", function()
      local note = Store.Get("weird status")
      assert.is_true(rawequal(db.notes["weird status"], note))
      assert.equals("neutral", note.status)
    end)

    local misses = {
      { '"nobody"', "nobody" }, { '""', "" }, { '"Weird Status"', "Weird Status" }, { '"WEIRD STATUS"', "WEIRD STATUS" },
      { "12 (a table under a number key)", 12 }, { "true", true }, { "{}", {} }, { "nil", nil },
      { '"a string" (no note)', "a string" }, { '"a number" (no note)', "a number" },
    }
    for _, case in ipairs(misses) do
      it("is nil for " .. case[1], function()
        assert.is_nil(Store.Get(case[2]))
      end)
    end
  end)

  describe("Save", function()
    before_each(function() load({}) end)

    it("creates a neutral note with an empty comment, the key as name, stamped now, from codex", function()
      assert.is_true(Store.Save("thrall doomhammer", {}))
      assert.same(bare("thrall doomhammer"), Store.Get("thrall doomhammer"))
    end)

    it("stores every field it is given", function()
      assert.is_true(Store.Save("k", {
        name = "Thrall Doomhammer", status = "negative", comment = "Griefer.", class = "SHAMAN", race = "Orc",
        level = 60, guild = "Horde Elite", source = "characternotes",
      }))
      assert.same({
        name = "Thrall Doomhammer", status = "negative", comment = "Griefer.", class = "SHAMAN", race = "Orc",
        level = 60, guild = "Horde Elite", source = "characternotes", created = 1000, updated = 1000,
      }, Store.Get("k"))
    end)

    it("keeps created and advances updated on each later save (DATA-005)", function()
      Store.Save("k", { comment = "a" })
      clock = 2000
      Store.Save("k", { comment = "b" })
      assert.equals(1000, Store.Get("k").created)
      assert.equals(2000, Store.Get("k").updated)
      clock = 3000
      Store.Save("k", {})
      assert.equals(1000, Store.Get("k").created)
      assert.equals(3000, Store.Get("k").updated)
    end)

    it("stamps a new note's created and updated from one reading of the clock", function()
      local ticks = 0
      Store.Load({}, { now = function() ticks = ticks + 1 return ticks end, canRead = ns.Guard.CanRead })
      Store.Save("k", {})
      assert.equals(1, Store.Get("k").created)
      assert.equals(1, Store.Get("k").updated)
    end)

    it("clears a comment given as the empty string, and only the comment", function()
      Store.Save("k", { comment = "c", status = "negative", name = "Old" })
      clock = 2000
      assert.is_true(Store.Save("k", { comment = "" }))
      assert.same(with(bare("Old"), { name = "Old", status = "negative", comment = "", created = 1000, updated = 2000 }), Store.Get("k"))
      Store.Save("n", { comment = "" })
      assert.same(with(bare("n"), { updated = 2000, created = 2000 }), Store.Get("n"))
    end)

    it("changes only the fields it is given", function()
      local full = { name = "Old", status = "positive", comment = "c", class = "MAGE", race = "Gnome", level = 9, guild = "G" }
      Store.Save("k", full)
      clock = 2000
      Store.Save("k", { status = "negative" })
      assert.same(with(full, { status = "negative", created = 1000, updated = 2000, source = "codex" }), Store.Get("k"))
    end)

    it("sets the source on the first save only", function()
      Store.Save("a", { source = "characternotes" })
      Store.Save("a", { source = "codex" })
      assert.equals("characternotes", Store.Get("a").source)
      Store.Save("b", { source = "bogus" })
      assert.equals("codex", Store.Get("b").source)
      Store.Save("b", { source = "characternotes" })
      assert.equals("codex", Store.Get("b").source)
    end)

    -- TASK-040 (IR-source, DATA-008): the four importers' ids, added at once.
    for _, id in ipairs({ "iwillremember", "globalignorelist", "blacklistwarden", "personalplayernotes" }) do
      it("IR-source keeps the source " .. id .. " on a new note, and Migrate keeps it", function()
        local db = { version = 1, client = "forever", notes = {
          kept = { name = "Kept", status = "neutral", comment = "", created = 1, updated = 1, source = id },
          odd = { name = "Odd", status = "neutral", comment = "", created = 1, updated = 1, source = "foo" } } }
        load(db)
        assert.equals(id, Store.Get("kept").source)
        assert.equals("codex", Store.Get("odd").source)
        Store.Save("a", { source = id })
        assert.equals(id, Store.Get("a").source)
        Store.Save("b", { source = "foo" })
        assert.equals("codex", Store.Get("b").source)
      end)
    end

    it("ignores created, updated and fields it does not know", function()
      Store.Save("k", { created = 1, updated = 2, foo = "bar", version = 9 })
      assert.same(bare(), Store.Get("k"))
    end)

    local OLD = { name = "Old", status = "positive", comment = "c", class = "MAGE", race = "Gnome", level = 9, guild = "G" }
    local invalid = {
      { "status", "weird" }, { "status", "Positive" }, { "status", 42 },
      { "comment", 42 }, { "comment", {} },
      { "name", "" }, { "name", 42 }, { "class", "" }, { "class", 42 }, { "race", "" },
      { "guild", "" }, { "guild", {} },
      { "level", 0 }, { "level", -1 }, { "level", 1.5 }, { "level", "60" }, { "level", 0 / 0 },
      { "level", INF }, { "level", -INF },
    }
    for _, row in ipairs(invalid) do
      local label = row[1] .. " = " .. (type(row[2]) == "string" and ("%q"):format(row[2]) or tostring(row[2]))
      it("ignores an invalid " .. label .. " on a new note", function()
        assert.is_true(Store.Save("k", { [row[1]] = row[2] }))
        assert.same(bare(), Store.Get("k"))
      end)
      it("ignores an invalid " .. label .. " on an existing note", function()
        Store.Save("k", OLD)
        assert.is_true(Store.Save("k", { [row[1]] = row[2] }))
        assert.equals(OLD[row[1]], Store.Get("k")[row[1]])
      end)
    end

    it("accepts level 1 and large whole levels", function()
      Store.Save("a", { level = 1 })
      Store.Save("b", { level = 2 ^ 31 })
      assert.equals(1, Store.Get("a").level)
      assert.equals(2 ^ 31, Store.Get("b").level)
    end)

    it("saves with fields that are not a table", function()
      assert.is_true(Store.Save("a", nil))
      assert.is_true(Store.Save("b", "comment"))
      assert.same(bare("a"), Store.Get("a"))
      assert.same(bare("b"), Store.Get("b"))
    end)

    for _, case in ipairs({ { '""', "" }, { "42", 42 }, { "true", true }, { "{}", {} }, { "nil", nil } }) do
      it("refuses the key " .. case[1] .. ", storing nothing", function()
        assert.is_false(Store.Save(case[2], { comment = "x" }))
        assert.equals(0, Store.Count())
      end)
    end

    it("replaces an entry that is not a note with a new note", function()
      local db = load({ notes = { bob = "hello" } })
      assert.is_true(Store.Save("bob", { comment = "x" }))
      assert.same(with(bare("bob"), { comment = "x" }), db.notes.bob)
    end)

    describe("the comment limit (NOTE-007): 1000 characters, never cutting one", function()
      local function saved(s)
        assert.is_true(Store.Save("k", { comment = s }))
        return Store.Get("k").comment
      end
      local a1000 = ("a"):rep(1000)

      it("keeps 999 ASCII characters", function()
        assert.equals(("a"):rep(999), saved(("a"):rep(999)))
      end)

      it("keeps 1000 ASCII characters", function()
        assert.equals(a1000, saved(a1000))
      end)

      it("cuts 1001 ASCII characters to 1000", function()
        assert.equals(a1000, saved(a1000 .. "b"))
      end)

      local CHARS = {
        { "2-byte e acute", "\195\169" },
        { "2-byte y diaeresis (continuation byte 0xBF)", "\195\191" },
        { "3-byte euro", "\226\130\172" },
        { "3-byte CJK", "\229\144\141" },
        { "4-byte emoji (last byte 0x80)", "\240\159\152\128" },
        { "newline", "\n" },
        { "DEL (0x7F)", "\127" },
      }
      for _, c in ipairs(CHARS) do
        it("counts a " .. c[1] .. " as one character: keeps 1000, cuts 1001 to 1000", function()
          assert.equals(c[2]:rep(1000), saved(c[2]:rep(1000)))
          assert.equals(c[2]:rep(1000), saved(c[2]:rep(1001)))
        end)
        it("drops a " .. c[1] .. " whole when it would be the 1001st character", function()
          assert.equals(a1000, saved(a1000 .. c[2]))
          assert.equals(("a"):rep(999) .. c[2], saved(("a"):rep(999) .. c[2] .. "b"))
        end)
      end

      it("cuts at a character boundary for every length from 995 to 1005 of mixed text", function()
        local cycle = { "a", "\195\169", "\226\130\172", "\240\159\152\128" }
        for n = 995, 1005 do
          local parts = {}
          for i = 1, n do parts[i] = cycle[(i - 1) % 4 + 1] end
          local s = table.concat(parts)
          local got = saved(s)
          assert.equals(math.min(n, 1000), chars(got))
          assert.equals(s:sub(1, #got), got)
          local nextByte = s:byte(#got + 1)
          if nextByte then assert.is_false(nextByte >= 0x80 and nextByte < 0xC0) end
        end
      end)

      it("keeps continuation bytes with the character before them", function()
        local s = "a" .. ("\128"):rep(2000)
        assert.equals(s, saved(s))
        assert.equals(a1000 .. "\128", saved(a1000 .. "\128"))
      end)

      it("cuts malformed text to 4000 bytes: no character is longer than 4 bytes", function()
        local s = "a" .. ("\128"):rep(10000)
        assert.equals(s:sub(1, 4000), saved(s))
      end)

      it("cuts malformed text at exactly 4000 bytes, whatever it is above that", function()
        local tail = ("\128"):rep(4000)
        assert.equals("a" .. tail:sub(2), saved("a" .. tail))
        assert.equals(4000, #saved("a" .. tail .. "\128"))
        assert.equals(4000, #saved("a" .. ("\128"):rep(4999)))
        assert.equals(4000, #saved("a" .. ("\128"):rep(8000)))
        assert.equals(4000, #saved("a" .. ("\128"):rep(8001)))
      end)

      it("keeps valid text of exactly 1000 four-byte characters, and cuts a 1001st", function()
        local emoji = "\240\159\152\128"
        assert.equals(emoji:rep(1000), saved(emoji:rep(1000)))
        assert.equals(emoji:rep(1000), saved(emoji:rep(1001)))
      end)

      it("starts a character at every byte from 0xC0 up, valid or not", function()
        assert.equals(a1000, saved(a1000 .. "\192\128"))
        assert.equals(a1000, saved(a1000 .. "\255"))
      end)

      it("leaves a longer stored comment alone when a save does not change the comment", function()
        load(fixture("malformed"))
        Store.Save("long comment", { status = "positive" })
        assert.equals(1500, #Store.Get("long comment").comment)
      end)
    end)

    describe("readability", function()
      for _, kind in ipairs({ "string", "number", "boolean" }) do
        it("refuses an unreadable " .. kind .. " key, vetting it", function()
          local s = secret.new(kind)
          local ok
          assert.has_no.errors(function() ok = Store.Save(s, {}) end)
          assert.is_false(ok)
          assert.is_true(calls.vetted(s))
          assert.equals(0, Store.Count())
        end)

        for _, field in ipairs({ "name", "status", "comment", "class", "race", "level", "guild", "source" }) do
          it("ignores an unreadable " .. kind .. " " .. field .. ", vetting it", function()
            local s = secret.new(kind)
            local ok
            assert.has_no.errors(function() ok = Store.Save("k", { [field] = s }) end)
            assert.is_true(ok)
            assert.is_true(calls.vetted(s))
            assert.same(bare(), Store.Get("k"))
          end)
        end

        it("finds nothing for an unreadable " .. kind .. " key, vetting it", function()
          local s = secret.new(kind)
          local got, deleted
          assert.has_no.errors(function() got, deleted = Store.Get(s), Store.Delete(s) end)
          assert.is_nil(got)
          assert.is_false(deleted)
          assert.is_true(calls.vetted(s))
        end)
      end

      it("asks the injected canRead", function()
        Store.Load({}, { now = now, canRead = function(v) return v ~= "Hidden" and v ~= "hidden" end })
        assert.is_false(Store.Save("hidden", {}))
        assert.is_true(Store.Save("k", { name = "Hidden", comment = "Hidden" }))
        assert.same(bare(), Store.Get("k"))
        assert.is_nil(Store.Get("hidden"))
      end)
    end)
  end)

  describe("Delete", function()
    local db
    before_each(function() db = load(fixture("malformed")) end)

    it("removes a note and says so", function()
      local before = Store.Count()
      assert.is_true(Store.Delete("weird status"))
      assert.is_nil(Store.Get("weird status"))
      assert.is_nil(db.notes["weird status"])
      assert.equals(before - 1, Store.Count())
    end)

    it("is false for an unknown key and leaves an entry that is not a note alone", function()
      assert.is_false(Store.Delete("nobody"))
      assert.is_false(Store.Delete("a string"))
      assert.equals("Griefed us in Arathi.", db.notes["a string"])
    end)
  end)

  describe("All and Count", function()
    it("list and count the notes only, in a new table each time", function()
      local db = load(fixture("malformed"))
      local all = Store.All()
      assert.equals(11, count(all))
      assert.equals(11, Store.Count())
      for key, note in pairs(all) do assert.is_true(rawequal(db.notes[key], note)) end
      assert.is_nil(all["a string"])
      assert.is_nil(all["a number"])
      assert.is_nil(all[12])
      all["weird status"] = nil
      assert.is_not_nil(db.notes["weird status"])
      assert.is_false(rawequal(Store.All(), Store.All()))
    end)

    it("follow saves and deletes", function()
      load({})
      Store.Save("a", {})
      Store.Save("b", {})
      Store.Save("a", {})
      assert.equals(2, Store.Count())
      Store.Delete("a")
      assert.equals(1, Store.Count())
      local keys = {}
      for k in pairs(Store.All()) do keys[#keys + 1] = k end
      assert.same({ "b" }, keys)
    end)

    it("handle 5000 notes (NFR-009)", function()
      local notes = {}
      for i = 1, 5000 do notes["player " .. i] = { name = "Player " .. i } end
      load({ notes = notes })
      assert.equals(5000, Store.Count())
      assert.equals(5000, count(Store.All()))
    end)
  end)

  describe("settings (SET-002/003)", function()
    it("start with chat icons and tooltip notes on and no window positions", function()
      load(nil)
      assert.is_true(Store.Setting("chatIcons"))
      assert.is_true(Store.Setting("tooltipNotes"))
      assert.same({}, Store.Setting("windows"))
    end)

    it("store a changed toggle, which survives a Migrate round trip and a reload", function()
      local db = load(nil)
      assert.is_true(Store.SetSetting("chatIcons", false))
      assert.is_false(Store.Setting("chatIcons"))
      assert.is_false(db.settings.chatIcons)
      assert.is_false(Store.Migrate(db, "forever").settings.chatIcons)
      load(deepcopy(db))
      assert.is_false(Store.Setting("chatIcons"))
      assert.is_true(Store.Setting("tooltipNotes"))
    end)

    local refused = {
      { "chatDots", false }, { "future", 1 }, { "chatIcons", "no" }, { "chatIcons", 0 }, { "tooltipNotes", {} },
      { "windows", true }, { nil, true }, { "chatIcons", nil }, { "future", nil },
    }
    for _, row in ipairs(refused) do
      it("refuse " .. tostring(row[1]) .. " = " .. tostring(row[2]) .. ", changing nothing", function()
        local db = load(nil)
        assert.is_false(Store.SetSetting(row[1], row[2]))
        assert.same(FRESH, db.settings)
      end)
    end

    it("refuse to delete a setting of a newer version: nil, for a name that is not a setting, changes nothing", function()
      local db = load(fixture("newer"))
      local heard = {}
      Store.OnChange(function(kind, name) heard[#heard + 1] = kind .. ":" .. name end)
      assert.is_false(Store.SetSetting("theme", nil))
      assert.is_false(Store.SetSetting("theme", "light"))
      assert.equals("dark", db.settings.theme)
      assert.same({}, heard)
    end)

    it("hand out the stored windows table, so a window keeps its position in it", function()
      local db = load(nil)
      Store.Setting("windows").NoteWindow = { "CENTER", 10, 20 }
      assert.same({ NoteWindow = { "CENTER", 10, 20 } }, db.settings.windows)
      local w = { ListWindow = { "TOP", 0, 0 } }
      assert.is_true(Store.SetSetting("windows", w))
      assert.is_true(rawequal(w, Store.Setting("windows")))
    end)

    it("read nil for a name that is not a setting, even one kept in the store", function()
      load(fixture("newer"))
      assert.is_nil(Store.Setting("theme"))
      assert.is_nil(Store.Setting(nil))
    end)
  end)

  -- ST: the marker settings (TASK-025; MARK-001..005, 009, 010, 014). Every refusal leaves the
  -- store as it was and tells nobody.
  describe("marker settings (MARK-001..014)", function()
    local db, heard
    before_each(function()
      db = load(nil)
      heard = {}
      Store.OnChange(function(kind, name) heard[#heard + 1] = kind .. ":" .. name end)
    end)

    it("ST-show defaults: icon on, word off, the default words, Group Finder notes on", function()
      assert.is_true(Store.Setting("markerShowIcon"))
      assert.is_false(Store.Setting("markerShowWord"))
      assert.equals("default", Store.Setting("markerWordSource"))
      assert.same({ positive = "", neutral = "", negative = "" }, Store.Setting("markerWords"))
      assert.is_true(Store.Setting("lfgNotes"))
      assert.same({ "default", "custom" }, Store.WORD_SOURCES)
    end)

    it("ST-show refuses turning the icon off while the word is off, and the word off while the icon is off", function()
      assert.is_false(Store.SetSetting("markerShowIcon", false))
      assert.same(FRESH, db.settings)
      assert.same({}, heard)
      assert.is_true(Store.SetSetting("markerShowWord", true))
      assert.is_true(Store.SetSetting("markerShowIcon", false))
      assert.is_false(Store.SetSetting("markerShowWord", false))
      assert.is_false(db.settings.markerShowIcon)
      assert.is_true(db.settings.markerShowWord)
      assert.same({ "setting:markerShowWord", "setting:markerShowIcon" }, heard)
      assert.is_true(Store.SetSetting("markerShowIcon", true))
      assert.is_true(Store.SetSetting("markerShowWord", false))
      assert.is_true(Store.SetSetting("markerShowIcon", true)) -- unchanged: true, nobody told
      assert.equals(4, #heard)
    end)

    it("ST-show takes only \"default\" or \"custom\" as the word source", function()
      for _, v in ipairs({ "x", "Custom", "", "default " }) do
        assert.is_false(Store.SetSetting("markerWordSource", v), v)
      end
      assert.is_false(Store.SetSetting("markerWordSource", 1))
      assert.equals("default", db.settings.markerWordSource)
      assert.is_true(Store.SetSetting("markerWordSource", "custom"))
      assert.equals("custom", Store.Setting("markerWordSource"))
      assert.same({ "setting:markerWordSource" }, heard)
    end)

    it("ST-words stores a new table of the three words, each cleaned; a missing or non-string word is \"\"", function()
      local given = { negative = "  Ninja looter ok  ", positive = 7, extra = "x" }
      assert.is_true(Store.SetSetting("markerWords", given))
      assert.same({ positive = "", neutral = "", negative = "Ninja looter" }, db.settings.markerWords)
      assert.is_false(rawequal(given, db.settings.markerWords))
      assert.same({ negative = "  Ninja looter ok  ", positive = 7, extra = "x" }, given) -- the caller's table untouched
      assert.is_true(Store.SetSetting("markerWords", { positive = ("界"):rep(13), neutral = "a\nb" }))
      assert.same({ positive = ("界"):rep(12), neutral = "ab", negative = "" }, Store.Setting("markerWords"))
      assert.is_false(Store.SetSetting("markerWords", "Ninja"))
      assert.same({ "setting:markerWords", "setting:markerWords" }, heard)
    end)

    it("ST-words keeps identical words for two statuses (MARK-014)", function()
      assert.is_true(Store.SetSetting("markerWords", { positive = "Same", neutral = "Same", negative = "Same" }))
      assert.same({ positive = "Same", neutral = "Same", negative = "Same" }, Store.Setting("markerWords"))
    end)

    it("ST-words stores a secret word as \"\", vetted, with no error", function()
      local s = secret.new("string")
      assert.is_true(Store.SetSetting("markerWords", { positive = s, negative = "Bad" }))
      assert.same({ positive = "", neutral = "", negative = "Bad" }, Store.Setting("markerWords"))
      assert.is_true(calls.vetted(s))
      assert.same({}, ns.Guard.Errors())
    end)

    it("ST-words survives a Migrate round trip and a reload", function()
      Store.SetSetting("markerShowWord", true)
      Store.SetSetting("markerWordSource", "custom")
      Store.SetSetting("markerWords", { negative = "Ninja" })
      local copy = deepcopy(db)
      assert.same(copy, (Store.Migrate(deepcopy(db), "forever")))
      load(copy)
      assert.equals("Ninja", Store.Setting("markerWords").negative)
      assert.equals("custom", Store.Setting("markerWordSource"))
    end)

    it("ST-migrate loads both choices off as icon on, an unknown source as default, malformed words cleaned", function()
      local t = Store.Migrate({ settings = { markerShowIcon = false, markerShowWord = false, markerWordSource = 5,
        markerWords = { positive = 7 } } }, "forever")
      assert.is_true(t.settings.markerShowIcon)
      assert.is_false(t.settings.markerShowWord)
      assert.equals("default", t.settings.markerWordSource)
      assert.same({ positive = "", neutral = "", negative = "" }, t.settings.markerWords)
      assert.equals("default", Store.Migrate({ settings = { markerWordSource = "bogus" } }, "forever").settings.markerWordSource)
      assert.equals("custom", Store.Migrate({ settings = { markerWordSource = "custom" } }, "forever").settings.markerWordSource)
    end)

    it("ST-migrate2 non-boolean choices take their default; long, control and non-table words are repaired", function()
      local words = { positive = ("界"):rep(13), neutral = "a\nb\0c", negative = "  Ok  ", extra = 1 }
      local t = Store.Migrate({ settings = { markerShowIcon = "yes", markerShowWord = 1, markerWords = words } }, "forever")
      assert.is_true(t.settings.markerShowIcon)
      assert.is_false(t.settings.markerShowWord)
      assert.same({ positive = ("界"):rep(12), neutral = "abc", negative = "Ok", extra = 1 }, t.settings.markerWords)
      assert.is_true(rawequal(words, t.settings.markerWords)) -- repaired in place, as the windows table is kept
      assert.same({ positive = "", neutral = "", negative = "" },
        Store.Migrate({ settings = { markerWords = "x" } }, "forever").settings.markerWords)
      local word = Store.Migrate({ settings = { markerShowIcon = false, markerShowWord = true } }, "forever").settings
      assert.is_false(word.markerShowIcon) -- word only is a valid choice: kept
      assert.is_true(word.markerShowWord)
    end)

    it("ST-migrate keeps identical stored words and gives each store its own words table", function()
      local t = Store.Migrate({ settings = { markerWords = { positive = "Same", neutral = "Same", negative = "Same" } } }, "forever")
      assert.same({ positive = "Same", neutral = "Same", negative = "Same" }, t.settings.markerWords)
      local a, b = Store.Migrate({}, "forever"), Store.Migrate({}, "forever")
      a.settings.markerWords.positive = "x"
      assert.equals("", b.settings.markerWords.positive)
    end)
  end)

  -- SW-store (TASK-032; SET-002, SOC-001): listMarkers, "Show ratings in player lists", under
  -- the same-type rule. Lists.Paused() (TASK-035) reads it; nothing else does yet.
  describe("SW-store listMarkers", function()
    local heard
    local function listen()
      heard = {}
      Store.OnChange(function(kind, name) heard[#heard + 1] = kind .. ":" .. name end)
    end
    -- the complete v1 fixture with listMarkers set to v (nil: absent, as in a 0.2.x store)
    local function stored(v)
      local db = fixture("v4")
      db.settings.listMarkers = v
      return db
    end

    it("SW-store a fresh store has listMarkers = true", function()
      local db = load(nil)
      assert.is_true(Store.Setting("listMarkers"))
      assert.is_true(db.settings.listMarkers)
    end)

    it("SW-store a 0.2.x store, without the key, gains true on its first load and keeps everything else", function()
      local db = load(stored(nil))
      assert.same(fixture("v4"), db)
      assert.is_true(Store.Setting("listMarkers"))
    end)

    it("SW-store a stored false survives Migrate, a reload and a second Migrate", function()
      local db = load(stored(false))
      assert.is_false(Store.Setting("listMarkers"))
      assert.same(stored(false), db)
      load(deepcopy(db))
      assert.is_false(Store.Setting("listMarkers"))
      assert.is_false(Store.Migrate(deepcopy(db), "forever").settings.listMarkers)
    end)

    for _, bad in ipairs({ { "a string", "yes" }, { "the string false", "false" }, { "a number", 0 },
      { "a table", {} } }) do
      it("SW-store " .. bad[1] .. " is repaired to true, the rest of the store untouched", function()
        local db = load(stored(bad[2]))
        assert.same(fixture("v4"), db)
        assert.is_true(Store.Setting("listMarkers"))
      end)
    end

    it("SW-store SetSetting accepts only a boolean: strings, numbers, a table and nil are refused, and nobody hears", function()
      local db = load(nil)
      listen()
      for _, v in ipairs({ "yes", "false", 0, 1, {} }) do
        assert.is_false(Store.SetSetting("listMarkers", v), tostring(v))
      end
      assert.is_false(Store.SetSetting("listMarkers", nil))
      assert.is_true(db.settings.listMarkers)
      assert.same({}, heard)
    end)

    it("SW-store a change notifies once; the same value again stores it and notifies nobody", function()
      local db = load(nil)
      listen()
      assert.is_true(Store.SetSetting("listMarkers", false))
      assert.is_false(db.settings.listMarkers)
      assert.same({ "setting:listMarkers" }, heard)
      assert.is_true(Store.SetSetting("listMarkers", false))
      assert.same({ "setting:listMarkers" }, heard)
      assert.is_true(Store.SetSetting("listMarkers", true))
      assert.same({ "setting:listMarkers", "setting:listMarkers" }, heard)
      assert.is_true(Store.Setting("listMarkers"))
    end)

    it("SW-store a store that never loaded reads nil and refuses the write", function()
      assert.is_nil(Store.Setting("listMarkers"))
      assert.is_false(Store.SetSetting("listMarkers", false))
    end)
  end)

  -- OB-store (TASK-038; ONB-REQ-017): introSeen, the welcome card's "seen" mark, under the same-type
  -- rule: false by default, so a 0.2.x store gains false and its player sees the card once.
  describe("OB-store introSeen", function()
    local function stored(v)
      local db = fixture("v4")
      db.settings.introSeen = v
      return db
    end

    it("OB-store a fresh store has introSeen = false", function()
      local db = load(nil)
      assert.is_false(Store.Setting("introSeen"))
      assert.is_false(db.settings.introSeen)
    end)

    it("OB-store a 0.2.x store, without the key, gains false on its first load and keeps everything else", function()
      local db = load(stored(nil))
      assert.same(fixture("v4"), db)
      assert.is_false(Store.Setting("introSeen"))
    end)

    it("OB-store a stored true survives Migrate, a reload and a second Migrate", function()
      local db = load(stored(true))
      assert.is_true(Store.Setting("introSeen"))
      assert.same(stored(true), db)
      load(deepcopy(db))
      assert.is_true(Store.Setting("introSeen"))
      assert.is_true(Store.Migrate(deepcopy(db), "forever").settings.introSeen)
    end)

    for _, bad in ipairs({ { "a string", "yes" }, { "the string true", "true" }, { "a number", 1 },
      { "a table", {} } }) do
      it("OB-store " .. bad[1] .. " is repaired to false, the rest of the store untouched", function()
        local db = load(stored(bad[2]))
        assert.same(fixture("v4"), db)
        assert.is_false(Store.Setting("introSeen"))
      end)
    end

    it("OB-store SetSetting takes only a boolean: a string, a number, a table and nil are refused", function()
      local db = load(nil)
      for _, v in ipairs({ "yes", "true", 1, {} }) do
        assert.is_false(Store.SetSetting("introSeen", v), tostring(v))
      end
      assert.is_false(Store.SetSetting("introSeen", nil))
      assert.is_false(db.settings.introSeen)
      assert.is_true(Store.SetSetting("introSeen", true))
      assert.is_true(db.settings.introSeen)
    end)
  end)

  -- WN-store (TASK-044; DR-007): newsSeen, the last version whose news the player has seen: a
  -- version string or nothing. Additive: a missing field reads nil (every news is new), a
  -- fresh store gets none, anything that is not a string is dropped.
  describe("WN-store newsSeen", function()
    local function stored(v)
      local db = fixture("v4")
      db.settings.newsSeen = v
      return db
    end

    it("WN-store a fresh store and a 0.2.x store hold no newsSeen and read nil; nothing else changes", function()
      local db = load(nil)
      assert.is_nil(Store.Setting("newsSeen"))
      assert.is_nil(db.settings.newsSeen)
      db = load(fixture("v4"))
      assert.same(fixture("v4"), db)
      assert.is_nil(Store.Setting("newsSeen"))
    end)

    it("WN-store a stored version survives Migrate, a reload and a second Migrate", function()
      local db = load(stored("0.3.0"))
      assert.equals("0.3.0", Store.Setting("newsSeen"))
      assert.same(stored("0.3.0"), db)
      load(deepcopy(db))
      assert.equals("0.3.0", Store.Setting("newsSeen"))
      assert.equals("0.3.0", Store.Migrate(deepcopy(db), "forever").settings.newsSeen)
    end)

    for _, bad in ipairs({ { "a boolean", true }, { "a number", 3 }, { "a table", { "0.3.0" } } }) do
      it("WN-store " .. bad[1] .. " is dropped, the rest of the store untouched", function()
        local db = load(stored(bad[2]))
        assert.same(fixture("v4"), db)
        assert.is_nil(Store.Setting("newsSeen"))
      end)
    end

    it("WN-store a malformed string is kept as it is (News reads it as never seen)", function()
      local db = load(stored("soon"))
      assert.equals("soon", db.settings.newsSeen)
      assert.equals("soon", Store.Setting("newsSeen"))
    end)

    it("WN-store SetSetting takes only a readable string, and tells the subscribers", function()
      local db = load(nil)
      local heard = {}
      Store.OnChange(function(kind, key) heard[#heard + 1] = kind .. ":" .. key end)
      for _, v in ipairs({ true, 3, {}, secret.new("string") }) do
        assert.is_false(Store.SetSetting("newsSeen", v), type(v))
      end
      assert.is_false(Store.SetSetting("newsSeen", nil))
      assert.is_nil(db.settings.newsSeen)
      assert.same({}, heard)
      assert.is_true(Store.SetSetting("newsSeen", "0.3.0"))
      assert.equals("0.3.0", db.settings.newsSeen)
      assert.equals("0.3.0", Store.Setting("newsSeen"))
      assert.same({ "setting:newsSeen" }, heard)
      assert.is_true(Store.SetSetting("newsSeen", "0.3.0"))
      assert.same({ "setting:newsSeen" }, heard)
    end)

    it("WN-store SetSetting takes any readable string, a malformed or empty one too (News judges it)", function()
      local db = load(nil)
      for _, v in ipairs({ "", "soon", "0.3" }) do
        assert.is_true(Store.SetSetting("newsSeen", v), v)
        assert.equals(v, db.settings.newsSeen)
      end
    end)

    it("WN-store a store that never loaded reads nil and refuses the write", function()
      assert.is_nil(Store.Setting("newsSeen"))
      assert.is_false(Store.SetSetting("newsSeen", "0.3.0"))
    end)
  end)

  -- 1.3.0 (TASK-053; share-notes design): a received list's hidden mark on each note it added.
  describe("ST3 the received lists' mark", function()
    local function mark(list, from) return { status = "negative", source = "shared", list = list, from = from } end

    it("ST3-step migrates a version 2 store to version 4 with its notes unchanged", function()
      local v2 = fixture("v2")
      local notes = deepcopy(v2.notes)
      local db = Store.Migrate(v2, "forever")
      assert.equals(4, db.version)
      assert.same(notes, db.notes)
    end)

    it("ST3-mark keeps the list, the sender and the source a received note is saved with", function()
      load({ version = 3, client = "forever", notes = {} })
      assert.is_true(Store.Save("thrall", mark("abcdef-1000", "Mirelle")))
      local n = Store.Get("thrall")
      assert.equals("abcdef-1000", n.list)
      assert.equals("Mirelle", n.from)
      assert.equals("shared", n.source)
    end)

    it("ST3-clear drops the mark on a later save without a list; the source stays", function()
      load({ version = 3, client = "forever", notes = {} })
      Store.Save("thrall", mark("abcdef-1000", "Mirelle"))
      Store.Save("thrall", { status = "positive" })
      local n = Store.Get("thrall")
      assert.is_nil(n.list)
      assert.is_nil(n.from)
      assert.equals("shared", n.source)
      assert.equals("positive", n.status)
    end)

    it("ST3-lists gives each list still held, newest first, with its sender, day and count", function()
      load({ version = 3, client = "forever", notes = {} })
      clock = 1000
      Store.Save("a", mark("aaaaaa-1000", "Mirelle"))
      Store.Save("b", mark("aaaaaa-1000", "Mirelle"))
      clock = 2000
      Store.Save("c", mark("bbbbbb-2000", "Thrall"))
      assert.same({ { list = "bbbbbb-2000", from = "Thrall", day = 2000, count = 1 },
        { list = "aaaaaa-1000", from = "Mirelle", day = 1000, count = 2 } }, Store.Lists())
      Store.Save("c", { status = "neutral" }) -- changed: no longer the list's
      assert.same({ { list = "aaaaaa-1000", from = "Mirelle", day = 1000, count = 2 } }, Store.Lists())
    end)

    it("ST3-delete deletes exactly the list's untouched notes and gives their count", function()
      load({ version = 3, client = "forever", notes = {} })
      Store.Save("a", mark("aaaaaa-1000", "Mirelle"))
      Store.Save("b", mark("aaaaaa-1000", "Mirelle"))
      Store.Save("mine", { status = "positive" })
      Store.Save("b", { comment = "My own words now." }) -- edited: kept
      assert.equals(1, Store.DeleteList("aaaaaa-1000"))
      assert.is_nil(Store.Get("a"))
      assert.is_not_nil(Store.Get("b"))
      assert.is_not_nil(Store.Get("mine"))
      assert.equals(0, Store.DeleteList("aaaaaa-1000"))
      assert.equals(0, Store.DeleteList(nil))
      assert.same({}, Store.Lists())
    end)

    it("ST3-bad drops a mark that is too long or no text, on a save and on loading", function()
      load({ version = 3, client = "forever", notes = {} })
      Store.Save("a", mark(("x"):rep(33), "Mirelle"))
      Store.Save("b", mark("abcdef-1000", ("y"):rep(65)))
      Store.Save("c", mark(42, "Mirelle"))
      for _, k in ipairs({ "a", "b", "c" }) do
        assert.is_nil(Store.Get(k).list, k)
        assert.is_nil(Store.Get(k).from, k)
      end
      local db = Store.Migrate({ version = 3, client = "forever", notes = {
        d = { name = "d", status = "neutral", comment = "", created = 1, updated = 1, source = "shared", list = {}, from = "M" },
      } }, "forever")
      assert.is_nil(db.notes.d.list)
      assert.is_nil(db.notes.d.from)
    end)
  end)

  -- 1.5.0 (TASK-058; guild-sync design): the Share with guild mark, the Guild sync setting and the
  -- sections the guild sync keeps (sync, guilds, history, ignored).
  describe("ST4 guild sync", function()
    local SECTIONS = { "sync", "guilds", "history", "ignored", "log" } -- log: Guard's errors (1.5.0, the owner)
    local function empty()
      return { sync = { counter = 0, own = {}, gone = {}, chars = {}, closed = { counter = 0, own = {}, gone = {} } }, guilds = {}, history = {},
        ignored = { members = {}, ids = {}, changes = {} }, log = {} }
    end

    it("ST4-sections: a version 3 store gains the four empty sections, its notes unchanged", function()
      local v3 = fixture("v3")
      local notes = deepcopy(v3.notes)
      local db = Store.Migrate(v3, "forever")
      assert.equals(4, db.version)
      assert.same(notes, db.notes)
      for name, want in pairs(empty()) do assert.same(want, db[name]) end
    end)

    it("ST4-keep: sections that hold data are kept as they are", function()
      local t = fixture("v4")
      t.sync = { id = "abcdefgh", counter = 7, own = { k = { counter = 7, sum = "0123456789abcdef" } }, gone = { j = 3 },
        chars = { ["mirela-argentdawn"] = true, ["ivan-argentdawn"] = true },
        closed = { counter = 2, own = { m = { counter = 2, sum = "fedcba9876543210" } }, gone = {} } }
      t.guilds = { ["G@R"] = { authors = {} } }
      t.history = { ["G@R"] = { k = { { at = 1 } } } }
      t.ignored = { members = { ivan = true }, ids = { qwertyui = true }, changes = { s = { at = 1 } } }
      t.log = { { time = 1, msg = "boom", version = "1.5.0" } }
      local before = deepcopy(t)
      assert.same(before, (Store.Migrate(t, "forever")))
    end)

    for _, bad in ipairs({ 42, "x", true }) do
      it("ST4-repair: a section, or a table inside one, that is " .. tostring(bad) .. " becomes empty", function()
        local t = fixture("v4")
        for _, name in ipairs(SECTIONS) do t[name] = bad end
        local db = Store.Migrate(t, "forever")
        for name, want in pairs(empty()) do assert.same(want, db[name]) end
        local u = fixture("v4")
        u.sync = { counter = "x", own = bad, gone = bad, chars = bad } -- 42 is a counter (ST4-counter); "x" is not
        u.ignored = { members = bad, ids = bad, changes = bad }
        db = Store.Migrate(u, "forever")
        assert.same(empty().sync, db.sync)
        local w = fixture("v4")
        w.sync.closed = bad
        assert.same(empty().sync, Store.Migrate(w, "forever").sync)
        local x = fixture("v4")
        x.sync.closed = { counter = "x", own = bad, gone = bad }
        assert.same(empty().sync, Store.Migrate(x, "forever").sync)
        assert.same(empty().ignored, db.ignored)
      end)
    end

    for _, case in ipairs({ { "ABCDEFGH", false }, { "abc", false }, { "abcdefghi", false }, { 12345678, false },
      { "abcdefgh", true }, { "zzzzzzzz", true } }) do
      it("ST4-id: sync.id " .. tostring(case[1]) .. " is " .. (case[2] and "kept" or "dropped"), function()
        local t = fixture("v4")
        t.sync.id = case[1]
        local db = Store.Migrate(t, "forever")
        if case[2] then assert.equals(case[1], db.sync.id) else assert.is_nil(db.sync.id) end
      end)
    end

    it("ST4-chars: the account's characters keep only text keys marked true (1.5.0 review: alts)", function()
      local t = fixture("v4")
      t.sync.chars = { ["mirela-argentdawn"] = true, ["ivan-argentdawn"] = "yes", [3] = true, [""] = true, x = false }
      assert.same({ ["mirela-argentdawn"] = true }, Store.Migrate(t, "forever").sync.chars)
    end)

    it("ST4-counter: a lane counter that is no whole number from 0 up is 0", function()
      for _, bad in ipairs({ -1, 1.5, INF, 0 / 0, "3" }) do
        local t = fixture("v4")
        t.sync.counter = bad
        t.sync.closed.counter = bad
        local db = Store.Migrate(t, "forever")
        assert.equals(0, db.sync.counter)
        assert.equals(0, db.sync.closed.counter)
      end
    end)

    it("ST4-shared: Save takes shared true and false, and ignores anything else", function()
      load(fixture("v4"))
      assert.is_true(Store.Save("k", { shared = true }))
      assert.is_true(Store.Get("k").shared)
      Store.Save("k", { comment = "x" })
      assert.is_true(Store.Get("k").shared)
      for _, other in ipairs({ "yes", 1, {}, "true" }) do
        Store.Save("k", { shared = other })
        assert.is_true(Store.Get("k").shared)
      end
      Store.Save("k", { shared = false })
      assert.is_nil(Store.Get("k").shared)
      Store.Save("j", { shared = "yes" })
      assert.is_nil(Store.Get("j").shared)
    end)

    it("ST4-shared-secret: an unreadable shared is vetted and ignored", function()
      load(fixture("v4"))
      Store.Save("k", { shared = true })
      local s = secret.new("boolean")
      assert.is_true(Store.Save("k", { shared = s }))
      assert.is_true(calls.vetted(s))
      assert.is_true(Store.Get("k").shared)
    end)

    it("ST4-repair-shared: repair keeps shared true and drops anything else", function()
      local t = fixture("v4")
      t.notes["thrall doomhammer"].shared = true
      t.notes["jaina proudmoore"].shared = "x"
      t.notes["élune dupré"].shared = false
      local db = Store.Migrate(t, "forever")
      assert.is_true(db.notes["thrall doomhammer"].shared)
      assert.is_nil(db.notes["jaina proudmoore"].shared)
      assert.is_nil(db.notes["élune dupré"].shared)
    end)

    it("ST4-setting: guildSync defaults to false and takes only a boolean", function()
      load({})
      assert.is_false(Store.Setting("guildSync"))
      assert.is_true(Store.SetSetting("guildSync", true))
      assert.is_true(Store.Setting("guildSync"))
      assert.is_false(Store.SetSetting("guildSync", "on"))
      assert.is_true(Store.Setting("guildSync"))
    end)

    it("ST4-section: Section returns the bound store's own tables, nil for any other name or unbound", function()
      for _, name in ipairs(SECTIONS) do assert.is_nil(Store.Section(name)) end
      local db = load(fixture("v4"))
      for _, name in ipairs(SECTIONS) do assert.is_true(rawequal(db[name], Store.Section(name))) end
      for _, other in ipairs({ "notes", "settings", "version", "client", 1, nil }) do
        assert.is_nil(Store.Section(other))
      end
    end)
  end)

  describe("OnChange", function()
    local heard
    local function listener(name)
      return function(kind, key) heard[#heard + 1] = name .. ":" .. kind .. ":" .. key end
    end
    before_each(function()
      heard = {}
      load(fixture("v4"))
    end)

    it("tells every subscriber, in order, about a save, a delete and a changed setting", function()
      Store.OnChange(listener("a"))
      Store.OnChange(listener("b"))
      Store.Save("k", {})
      Store.Delete("k")
      Store.SetSetting("chatIcons", false)
      assert.same({ "a:save:k", "b:save:k", "a:delete:k", "b:delete:k", "a:setting:chatIcons", "b:setting:chatIcons" }, heard)
    end)

    it("says nothing about a refused save, a failed delete or a setting that did not change", function()
      Store.OnChange(listener("a"))
      assert.is_false(Store.Save("", {}))
      assert.is_false(Store.Delete("nobody"))
      assert.is_true(Store.SetSetting("chatIcons", true))
      assert.is_false(Store.SetSetting("chatIcons", "no"))
      assert.same({}, heard)
    end)

    it("runs after the change, so a subscriber reads the new state", function()
      local seen = {}
      Store.OnChange(function() seen[#seen + 1] = Store.Get("k") and Store.Get("k").status or "none" end)
      Store.Save("k", { status = "negative" })
      Store.Delete("k")
      assert.same({ "negative", "none" }, seen)
    end)

    it("runs after the stamp, so a subscriber reads the time of the save it is told about", function()
      local seen = {}
      Store.OnChange(function(_, key) seen[#seen + 1] = Store.Get(key).updated end)
      Store.Save("k", {})
      clock = 2000
      Store.Save("k", { status = "positive" })
      assert.same({ 1000, 2000 }, seen)
    end)

    it("keeps a subscriber that throws from stopping the save or the others", function()
      local probes = { bad = function() end }
      Store.OnChange(listener("a"))
      Store.OnChange(function(kind, key) probes.bad(kind, key) end)
      Store.OnChange(listener("b"))
      local ok
      contained.assert_contained(function() ok = Store.Save("k", { status = "positive" }) end,
        { ns = ns, env = env, fail = { { probes, "bad" } } })
      assert.is_true(ok)
      assert.equals("positive", Store.Get("k").status)
      assert.same({ "a:save:k", "b:save:k" }, heard)
    end)

    it("calls a subscriber added during a change from the next change on", function()
      local added = false
      Store.OnChange(function()
        if not added then
          added = true
          Store.OnChange(listener("late"))
        end
      end)
      Store.Save("k", {})
      assert.same({}, heard)
      Store.Save("k", {})
      assert.same({ "late:save:k" }, heard)
    end)

    it("ignores a subscriber that is not a function", function()
      Store.OnChange(42)
      Store.OnChange(nil)
      Store.OnChange(listener("a"))
      assert.has_no.errors(function() Store.Save("k", {}) end)
      assert.same({ "a:save:k" }, heard)
    end)
  end)
end)
