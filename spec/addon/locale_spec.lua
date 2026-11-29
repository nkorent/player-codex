-- Locale core (Locales/Locale.lua), ported from LevelingAdvisor's Core/Locale.lua.
local addon = require("spec.helpers.addon")
local load_addon = require("spec.helpers.load_addon")

local FILES = { "Locales/Locale.lua" }

local function load(extra)
  return (addon.load(FILES, extra))
end

describe("Locale core", function()
  local ns, Locale
  before_each(function()
    ns = load()
    Locale = ns.Locale
  end)

  describe("_resolve", function()
    it("maps esES and esMX to the shared Spanish table", function()
      assert.equals("es", Locale._resolve("esES"))
      assert.equals("es", Locale._resolve("esMX"))
    end)

    it("keeps itIT and the other supported codes as they are", function()
      assert.equals("itIT", Locale._resolve("itIT"))
      assert.equals("deDE", Locale._resolve("deDE"))
      assert.equals("frFR", Locale._resolve("frFR"))
      assert.equals("ptBR", Locale._resolve("ptBR"))
      assert.equals("ruRU", Locale._resolve("ruRU"))
      assert.equals("koKR", Locale._resolve("koKR"))
      assert.equals("zhTW", Locale._resolve("zhTW"))
      assert.equals("zhCN", Locale._resolve("zhCN"))
    end)

    it("is enUS for enGB, unknown codes and nil", function()
      assert.equals("enUS", Locale._resolve("enGB"))
      assert.equals("enUS", Locale._resolve("xxXX"))
      assert.equals("enUS", Locale._resolve(nil))
    end)
  end)

  describe("code", function()
    it("is enUS on the default enUS client", function()
      assert.equals("enUS", Locale.code)
      assert.equals("enUS", Locale.client)
    end)

    it("follows GetLocale", function()
      local ns2 = load({ GetLocale = function() return "ruRU" end })
      assert.equals("ruRU", ns2.Locale.code)
    end)

    it("keeps the raw client code beside the table code", function()
      local ns2 = load({ GetLocale = function() return "esMX" end })
      assert.equals("es", ns2.Locale.code)
      assert.equals("esMX", ns2.Locale.client)
    end)

    it("is enUS when GetLocale is missing", function()
      local env = addon.env()
      env.GetLocale = nil
      local ns2 = load_addon(addon.ADDON_DIR, FILES, env)
      assert.equals("enUS", ns2.Locale.code)
    end)

    it("is enUS, client code included, when GetLocale throws", function()
      local ns2, env = addon.load(FILES, { GetLocale = function() error("boom") end })
      assert.equals("enUS", ns2.Locale.code)
      assert.equals("enUS", ns2.Locale.client)
      assert.same({}, env.errors)
    end)

    it("reads GetLocale exactly once", function()
      local calls = 0
      local ns2 = load({ GetLocale = function() calls = calls + 1; return "deDE" end })
      local _ = ns2.L.Hello, ns2.Locale.format("%s", "x"), ns2.Locale.plural(2, "%d notes")
      assert.equals(1, calls)
    end)
  end)

  describe("L", function()
    it("returns the key when there is no translation", function()
      assert.equals("Codex Note", ns.L["Codex Note"])
    end)

    it("ignores writes", function()
      ns.L["Codex Note"] = "changed"
      assert.equals("Codex Note", ns.L["Codex Note"])
      assert.is_nil(rawget(ns.L, "Codex Note"))
    end)

    it("never shows a key's @@ context", function()
      assert.equals("Level %s", ns.L["Level %s@@a level range"])
      assert.equals("Level 22–28", Locale.format("Level %s@@a level range", "22–28"))
      Locale._use("deDE")
      Locale.register("deDE", { ["Level %s@@a level range"] = "Stufe %s" })
      assert.equals("Stufe 1–2", Locale.format("Level %s@@a level range", "1–2"))
    end)

    it("falls back to the key for a non-string or empty translation", function()
      Locale._use("deDE")
      Locale.register("deDE", {
        Empty = "",
        Number = 7,
        ["%d notes@@count"] = { one = "%d Notiz", other = "%d Notizen" },
      })
      assert.equals("Empty", ns.L.Empty)
      assert.equals("Number", ns.L.Number)
      assert.equals("%d notes", ns.L["%d notes@@count"])
    end)

    it("is never assigned as a global", function()
      local _, env = addon.load(FILES)
      assert.is_nil(rawget(env, "L"))
      assert.is_nil(rawget(env, "Locale"))
    end)
  end)

  describe("register", function()
    it("ignores a table for a code that is not active", function()
      Locale.register("deDE", { Hello = "Hallo" })
      assert.equals("Hello", ns.L.Hello)
    end)

    it("merges the active code's table", function()
      Locale._use("deDE")
      Locale.register("deDE", { Hello = "Hallo" })
      Locale.register("frFR", { Hello = "Bonjour" })
      assert.equals("Hallo", ns.L.Hello)
    end)

    it("merges the shared Spanish table and the client's own, not the other Spanish one", function()
      Locale._use("esMX")
      assert.equals("es", Locale.code)
      assert.equals("esMX", Locale.client)
      Locale.register("es", { Hello = "Hola", Bye = "Adiós" })
      Locale.register("esMX", { Bye = "Chao" })
      Locale.register("esES", { Hello = "Buenas", Bye = "Hasta luego" })
      assert.equals("Hola", ns.L.Hello)
      assert.equals("Chao", ns.L.Bye)
    end)

    it("ignores a registration that is not a table", function()
      Locale._use("deDE")
      assert.has_no.errors(function()
        Locale.register("deDE", nil)
        Locale.register("deDE", "Hallo")
        Locale.register("deDE", 42)
      end)
      Locale.register("deDE", { Hello = "Hallo" })
      assert.equals("Hallo", ns.L.Hello)
    end)

    it("clears registered translations on _use", function()
      Locale._use("deDE")
      Locale.register("deDE", { Hello = "Hallo" })
      Locale._use("deDE")
      assert.equals("Hello", ns.L.Hello)
    end)
  end)

  describe("format", function()
    it("reorders positional placeholders", function()
      Locale._use("deDE")
      Locale.register("deDE", { ["%s of %d"] = "%2$d von %1$s" })
      assert.equals("3 von A", Locale.format("%s of %d", "A", 3))
    end)

    it("keeps %% on the positional path", function()
      Locale._use("deDE")
      Locale.register("deDE", { ["100%% %s"] = "%1$s zu 100%%" })
      assert.equals("A zu 100%", Locale.format("100%% %s", "A"))
    end)

    it("raises on a malformed conversion on the positional path", function()
      Locale._use("deDE")
      Locale.register("deDE", { ["%s of %d"] = "%2$d von %1$ " })
      assert.has_error(function() Locale.format("%s of %d", "A", 3) end)
    end)

    it("takes the positional path for a translation that uses only a later position", function()
      Locale._use("deDE")
      Locale.register("deDE", { ["%s of %d"] = "Nummer %2$d" })
      assert.equals("Nummer 3", Locale.format("%s of %d", "A", 3))
    end)

    it("uses string.format for a plain format", function()
      assert.equals("Hi Bob 7", Locale.format("Hi %s %d", "Bob", 7))
      assert.equals("50%", Locale.format("%d%%", 50))
    end)

    it("keeps string.format's conversions on the positional path", function()
      assert.equals("1.5", Locale.format("%.1f", 1.5))
      Locale._use("deDE")
      Locale.register("deDE", { ["%s at %.1f, %.1f (%d)"] = "%4$d: %1$s bei %2$.1f, %3$.1f" })
      assert.equals("7: Bob bei 37.4, 40.1", Locale.format("%s at %.1f, %.1f (%d)", "Bob", 37.44, 40.06, 7))
    end)
  end)

  describe("plural", function()
    local function register(client, forms)
      Locale._use(client)
      Locale.register(Locale.code, { ["%d notes"] = forms })
    end

    it("uses the English forms on an English client", function()
      assert.equals("1 note", Locale.plural(1, "%d notes"))
      assert.equals("0 notes", Locale.plural(0, "%d notes"))
      assert.equals("2 notes", Locale.plural(2, "%d notes"))
      assert.equals("1,200 notes", Locale.plural(1200, "%d notes"))
    end)

    describe("in Russian", function()
      local rows = {
        { 0, "0 заметок" }, { 1, "1 заметка" }, { 2, "2 заметки" }, { 3, "3 заметки" },
        { 4, "4 заметки" }, { 5, "5 заметок" }, { 11, "11 заметок" }, { 12, "12 заметок" },
        { 13, "13 заметок" }, { 14, "14 заметок" }, { 21, "21 заметка" }, { 22, "22 заметки" },
        { 25, "25 заметок" }, { 100, "100 заметок" }, { 101, "101 заметка" }, { 102, "102 заметки" },
        { 111, "111 заметок" }, { 112, "112 заметок" }, { 113, "113 заметок" }, { 114, "114 заметок" },
      }
      for _, row in ipairs(rows) do
        it("picks the form for " .. row[1], function()
          register("ruRU", { one = "%d заметка", few = "%d заметки", many = "%d заметок" })
          assert.equals(row[2], Locale.plural(row[1], "%d notes"))
        end)
      end
    end)

    it("treats 0 and 1 as one in French", function()
      register("frFR", { one = "%d note", other = "%d notes" })
      assert.equals("0 note", Locale.plural(0, "%d notes"))
      assert.equals("1 note", Locale.plural(1, "%d notes"))
      assert.equals("2 notes", Locale.plural(2, "%d notes"))
    end)

    it("treats 0 and 1 as one in Brazilian Portuguese", function()
      register("ptBR", { one = "%d nota", other = "%d notas" })
      assert.equals("0 nota", Locale.plural(0, "%d notes"))
      assert.equals("1 nota", Locale.plural(1, "%d notes"))
      assert.equals("2 notas", Locale.plural(2, "%d notes"))
    end)

    it("has a single form in Simplified Chinese", function()
      register("zhCN", { other = "%d 条笔记" })
      assert.equals("0 条笔记", Locale.plural(0, "%d notes"))
      assert.equals("1 条笔记", Locale.plural(1, "%d notes"))
      assert.equals("11 条笔记", Locale.plural(11, "%d notes"))
    end)

    it("has a single form in Traditional Chinese", function()
      register("zhTW", { other = "%d 則筆記" })
      assert.equals("0 則筆記", Locale.plural(0, "%d notes"))
      assert.equals("1 則筆記", Locale.plural(1, "%d notes"))
      assert.equals("2 則筆記", Locale.plural(2, "%d notes"))
    end)

    it("has a single form in Korean", function()
      register("koKR", { other = "메모 %d개" })
      assert.equals("메모 0개", Locale.plural(0, "%d notes"))
      assert.equals("메모 1개", Locale.plural(1, "%d notes"))
      assert.equals("메모 2개", Locale.plural(2, "%d notes"))
    end)

    it("uses the other form in Korean even when a one form is registered", function()
      register("koKR", { one = "ONE %d", other = "메모 %d개" })
      assert.equals("메모 1개", Locale.plural(1, "%d notes"))
      assert.equals("메모 0개", Locale.plural(0, "%d notes"))
    end)

    it("uses one and other in German", function()
      register("deDE", { one = "%d Notiz", other = "%d Notizen" })
      assert.equals("1 Notiz", Locale.plural(1, "%d notes"))
      assert.equals("0 Notizen", Locale.plural(0, "%d notes"))
      assert.equals("2 Notizen", Locale.plural(2, "%d notes"))
    end)

    it("uses one and other in Italian", function()
      register("itIT", { one = "%d nota", other = "%d note" })
      assert.equals("1 nota", Locale.plural(1, "%d notes"))
      assert.equals("0 note", Locale.plural(0, "%d notes"))
      assert.equals("2 note", Locale.plural(2, "%d notes"))
    end)

    it("uses one and other in Spanish", function()
      register("esES", { one = "%d nota", other = "%d notas" })
      assert.equals("1 nota", Locale.plural(1, "%d notes"))
      assert.equals("0 notas", Locale.plural(0, "%d notes"))
      assert.equals("2 notas", Locale.plural(2, "%d notes"))
    end)

    it("uses a plain string translation for every count", function()
      register("deDE", "%d Notiz(en)")
      assert.equals("1 Notiz(en)", Locale.plural(1, "%d notes"))
      assert.equals("4 Notiz(en)", Locale.plural(4, "%d notes"))
    end)

    it("falls back to English when untranslated", function()
      Locale._use("ruRU")
      assert.equals("5 notes", Locale.plural(5, "%d notes"))
      assert.equals("1 note", Locale.plural(1, "%d notes"))
    end)

    it("falls back to the bare key when there are no English forms", function()
      assert.equals("3 things", Locale.plural(3, "%d things@@unknown"))
    end)

    it("formats the chosen form with extra arguments, positional too", function()
      local key = '%d notes for "%s"'
      assert.equals('2 notes for "Bob"', Locale.plural(2, key, 2, "Bob"))
      Locale._use("ruRU")
      Locale.register("ruRU", { [key] = {
        one = "%2$s: %1$d заметка", few = "%2$s: %1$d заметки", many = "%2$s: %1$d заметок",
      } })
      assert.equals("Bob: 21 заметка", Locale.plural(21, key, 21, "Bob"))
      assert.equals("Bob: 1,234 заметки", Locale.plural(1234, key, Locale.number(1234), "Bob"))
      assert.equals("Bob: 11 заметок", Locale.plural(11, key, 11, "Bob"))
    end)
  end)

  describe("plural with one extra argument", function()
    local key = "%s notes@@count only"

    it("formats the English text with it", function()
      assert.equals("1,234 notes", Locale.plural(1234, "%s notes@@count only", "1,234"))
      assert.equals("5 notes", Locale.plural(5, "%s notes", "5"))
    end)

    it("formats the chosen translated form with it", function()
      Locale._use("ruRU")
      Locale.register("ruRU", { [key] = { one = "%1$s заметка", few = "%1$s заметки", many = "%1$s заметок" } })
      assert.equals("21 заметка", Locale.plural(21, key, "21"))
      assert.equals("3 заметки", Locale.plural(3, key, "3"))
    end)
  end)

  describe("plural fallbacks", function()
    local function register(client, forms)
      Locale._use(client)
      Locale.register(Locale.code, { ["%d notes"] = forms })
    end

    it("uses the one form when it is the only one registered", function()
      register("deDE", { one = "%d Notiz" })
      assert.equals("5 Notiz", Locale.plural(5, "%d notes"))
    end)

    it("prefers other, then many, then one", function()
      register("deDE", { many = "%d viele", one = "%d eine" })
      assert.equals("5 viele", Locale.plural(5, "%d notes"))
      register("deDE", { other = "%d andere", many = "%d viele", one = "%d eine" })
      assert.equals("5 andere", Locale.plural(5, "%d notes"))
    end)

    it("falls back to English for an empty string translation", function()
      register("deDE", "")
      assert.equals("5 notes", Locale.plural(5, "%d notes"))
      assert.equals("1 note", Locale.plural(1, "%d notes"))
    end)

    it("falls back to English for a table with no usable form", function()
      register("deDE", {})
      assert.equals("5 notes", Locale.plural(5, "%d notes"))
    end)

    it("takes a numeric string as the count", function()
      assert.equals("1 note", Locale.plural("1", "%d notes"))
      assert.equals("2 notes", Locale.plural("2", "%d notes"))
      register("frFR", { one = "%d note", other = "%d notes" })
      assert.equals("0 note", Locale.plural("0", "%d notes"))
    end)

    it("reads a count that is not a number as 0", function()
      assert.equals("0 notes", Locale.plural("many", "%d notes"))
      assert.equals("0 notes", Locale.plural(nil, "%d notes"))
    end)
  end)

  describe("number", function()
    it("groups thousands and rounds", function()
      assert.equals("7,030", Locale.number(7030))
      assert.equals("-1,234", Locale.number(-1234))
      assert.equals("0", Locale.number(nil))
      assert.equals("3", Locale.number(2.6))
    end)

    it("rounds a half up, toward positive infinity", function()
      assert.equals("3", Locale.number(2.5))
      assert.equals("-2", Locale.number(-2.5))
      assert.equals("1,001", Locale.number(1000.5))
    end)

    it("groups itself when BreakUpLargeNumbers returns nothing", function()
      local ns2 = load({ BreakUpLargeNumbers = function() return nil end })
      assert.equals("7,030", ns2.Locale.number(7030))
      assert.equals("-1,234", ns2.Locale.number(-1234))
    end)

    it("groups itself when BreakUpLargeNumbers raises", function()
      local ns2 = load({ BreakUpLargeNumbers = function() error("boom") end })
      assert.equals("7,030", ns2.Locale.number(7030))
    end)

    it("uses BreakUpLargeNumbers when the client has it", function()
      local ns2 = load({ BreakUpLargeNumbers = function(n) return "<" .. n .. ">" end })
      assert.equals("<7030>", ns2.Locale.number(7030))
      assert.equals("-<1234>", ns2.Locale.number(-1234))
    end)
  end)
end)
