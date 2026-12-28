-- The locale checker (spec/helpers/locale_check.lua) on fixture trees built in temp
-- dirs: every check must fail its bad tree and pass its good one, so the real-tree
-- spec (spec/addon/locale_keys_spec.lua) cannot pass vacuously.
local shell = require("spec.helpers.shell")
local LC = require("spec.helpers.locale_check")

local function readFile(path)
  local f = assert(io.open(path, "rb"))
  local s = f:read("*a")
  f:close()
  return s
end

local LOCALE_SRC = readFile(shell.ROOT .. "/PlayerCodex/Locales/Locale.lua")

local function sortedKeys(t)
  local keys = {}
  for k in pairs(t) do keys[#keys + 1] = k end
  table.sort(keys, function(a, b) return tostring(a) < tostring(b) end)
  return keys
end

-- A translation file registering t under code (string values, or plural tables).
local function luaFile(code, t)
  local parts = {}
  for _, k in ipairs(sortedKeys(t)) do
    local v = t[k]
    if type(v) == "table" then
      local forms = {}
      for _, f in ipairs(sortedKeys(v)) do forms[#forms + 1] = ("%s = %q"):format(f, v[f]) end
      parts[#parts + 1] = ("  [%q] = { %s },"):format(k, table.concat(forms, ", "))
    else
      parts[#parts + 1] = ("  [%q] = %q,"):format(k, v)
    end
  end
  return ("local _, ns = ...\nns.Locale.register(%q, {\n%s\n})\n"):format(code, table.concat(parts, "\n"))
end

local function deepCopy(t)
  if type(t) ~= "table" then return t end
  local out = {}
  for k, v in pairs(t) do out[k] = deepCopy(v) end
  return out
end

local function set(list)
  local s = {}
  for _, v in ipairs(list) do s[v] = true end
  return s
end

local root
-- A temp repo root with files[rel] under PlayerCodex/; withLocale adds the real
-- Locales/Locale.lua.
local function tree(files, withLocale)
  root = shell.tmpdir()
  for rel, text in pairs(files) do shell.write(root .. "/PlayerCodex/" .. rel, text) end
  if withLocale then shell.write(root .. "/PlayerCodex/Locales/Locale.lua", LOCALE_SRC) end
  return root
end

after_each(function()
  shell.rm(root)
  root = nil
end)

describe("locale check: which literals are text", function()
  local function reasons(src)
    local seen = {}
    for _, s in ipairs(LC.K.scan(src).strings) do
      local why = LC.rule(s)
      if why then seen[#seen + 1] = s.value .. " / " .. why end
    end
    return seen
  end

  it("flags text calls, text fields, phrases and capitalised words", function()
    assert.same({
      "Hello / shown by SetText",
      "Hi there / shown by AddLine",
      "Elite / the label field",
      "pick up / a phrase",
      "Settings / shown by CreateButton",
      "Done / shown by AddMessage",
      "Dungeon / a capitalised word",
      "Okay / the button1 field",
    }, reasons(table.concat({
      'fs:SetText("Hello")',
      'Util.method(tip, "AddLine", "Hi there", 1, 1, 1)',
      'local m = { label = "Elite" }',
      'local s = "pick up" .. x',
      'root:CreateButton("Settings")',
      'DEFAULT_CHAT_FRAME:AddMessage("Done")',
      'local t = { { "Dungeon", 1 } }',
      'StaticPopupDialogs.X = { button1 = "Okay" }',
    }, "\n")))
  end)

  it("passes comparisons, symbols, frame types, index keys, atlases and keys", function()
    assert.same({}, reasons(table.concat({
      'if kind == "pick up" then end',
      'if "Map" ~= kind then end',
      'fs:SetText("·")',
      'local f = CreateFrame("Frame")',
      'local v = t["Some Key"]',
      'local m = { atlas = "UI-Frame" }',
      'fs:SetText(L["Save"])',
      'fs:SetText("|cffff0000%s|r")',
    }, "\n")))
  end)

  it("takes the shortest capitalised word for text, and one capital letter for a symbol", function()
    assert.same({}, reasons('local t = { { "X", 1 } }'))
    assert.same({ "Ab / a capitalised word" }, reasons('local t = { { "Ab", 1 } }'))
  end)

  it("exempts a lone literal index key, but not a literal that is part of a computed index", function()
    assert.same({}, reasons('local v = t["Some Key"]'))
    assert.same({ "some text / a phrase" }, reasons('local v = t["some text" .. x]'))
    assert.same({ "some text / a phrase" }, reasons('local v = t[x .. "some text"]'))
  end)

  -- Each escape is taken out of the text before it is judged: |n is a line break (so a
  -- word on each side is a phrase), the others vanish with what they enclose.
  local ESCAPES = {
    { "Hello|nWorld", "Hello|nWorld / a phrase" },
    { "|cffff0000 |r", nil },
    { "|Tx y|t", nil },
    { "|Ax y|a", nil },
    { "100%% sure", "100%% sure / a phrase" },
  }
  for _, case in ipairs(ESCAPES) do
    it("judges " .. ("%q"):format(case[1]) .. " after its escapes are removed", function()
      local want = case[2] and { case[2] } or {}
      assert.same(want, reasons('local s = "' .. case[1] .. '" .. x'))
    end)
  end

  -- Each text API gets a lone word inside its call: no other rule would flag it.
  local SINKS = {
    "SetText", "SetFormattedText", "AddLine", "AddDoubleLine", "AddMessage", "print", "SetTitle",
    "CreateButton", "CreateTitle", "CreateCheckbox", "CreateRadio",
    "GameTooltip_SetTitle", "GameTooltip_AddNormalLine", "GameTooltip_AddHighlightLine",
    "GameTooltip_AddInstructionLine", "GameTooltip_AddColoredLine",
  }
  it("knows exactly the text APIs of the planned UI", function()
    assert.same(set(SINKS), LC.SINKS)
  end)
  for _, name in ipairs(SINKS) do
    it("flags a word shown by " .. name, function()
      assert.same({ "objectives / shown by " .. name }, reasons(name .. '(x, "objectives")'))
    end)
  end
  it("passes the same word in a call that shows no text", function()
    assert.same({}, reasons('Register(x, "objectives")'))
  end)
  it("passes a word in a call that sits in a text field: the call decides, not the field", function()
    assert.same({}, reasons('local m = { label = Register("objectives") }'))
    assert.same({}, reasons('x.title = Register("objectives")'))
  end)

  -- Each text field gets a lone lower-case word: no other rule would flag it.
  local FIELDS = {
    "text", "button1", "button2", "button3", "label", "title", "tooltip", "tooltipText",
    "tooltipTitle", "reason", "header", "caption",
  }
  it("knows exactly the text fields", function()
    assert.same(set(FIELDS), LC.FIELDS)
  end)
  for _, name in ipairs(FIELDS) do
    it("flags a word in the " .. name .. " field", function()
      assert.same({ "objectives / the " .. name .. " field" }, reasons("local m = { " .. name .. ' = "objectives" }'))
    end)
  end
  it("passes the same word in a field that holds no text", function()
    assert.same({}, reasons('local m = { kind = "objectives" }'))
  end)
end)

describe("locale check: lint", function()
  local function lintOne(text, allow)
    tree({ ["Core/A.lua"] = text })
    return LC.lint(root, allow or {})
  end

  it("reports a literal outside L with its file, line, raw text and reason", function()
    local hits, stale = lintOne('local x = 1\nfs:SetText("Hello")')
    assert.same({ 'Core/A.lua:2  "Hello"  (shown by SetText)' }, hits)
    assert.same({}, stale)
  end)

  it("lets a literal through an ALLOW entry for its file and value", function()
    local hits, stale = lintOne('fs:SetText("Hello")', { { file = "Core/A.lua", value = "Hello", why = "x" } })
    assert.same({}, hits)
    assert.same({}, stale)
  end)

  it("keeps the hit and reports the entry stale when the entry names another file", function()
    local hits, stale = lintOne('fs:SetText("Hello")', { { file = "Core/B.lua", value = "Hello", why = "x" } })
    assert.same({ 'Core/A.lua:1  "Hello"  (shown by SetText)' }, hits)
    assert.same({ 'Core/B.lua  value "Hello"  (matches nothing)' }, stale)
  end)

  it("keeps the hit when the entry's value differs", function()
    local hits = lintOne('fs:SetText("Hello")', { { file = "Core/A.lua", value = "Hell", why = "x" } })
    assert.same({ 'Core/A.lua:1  "Hello"  (shown by SetText)' }, hits)
  end)

  it("matches a pattern entry in any file", function()
    local hits, stale = lintOne('fs:SetText("Hello")', { { file = "*", pattern = "^Hel", why = "x" } })
    assert.same({}, hits)
    assert.same({}, stale)
  end)

  it("matches a set entry by its keys", function()
    local hits, stale = lintOne('local t = { one = "a note", other = "some notes" }',
      { { file = "Core/A.lua", set = { ["a note"] = true, ["some notes"] = true }, why = "x" } })
    assert.same({}, hits)
    assert.same({}, stale)
  end)

  it("reports every unused entry as stale, whatever its matcher", function()
    local hits, stale = lintOne("local x = 1", {
      { file = "Core/A.lua", value = "Gone", why = "x" },
      { file = "*", pattern = "^Never", why = "x" },
      { file = "Core/A.lua", set = { Old = true }, why = "x" },
      { file = "Core/A.lua", dynamic = "L", why = "x" },
    })
    assert.same({}, hits)
    assert.same({
      'Core/A.lua  value "Gone"  (matches nothing)',
      '*  pattern "^Never"  (matches nothing)',
      'Core/A.lua  set  (matches nothing)',
      'Core/A.lua  dynamic L  (matches nothing)',
    }, stale)
  end)

  it("reports a dynamic key, which a dynamic entry for its file lets through", function()
    local src = "local a = L[key]\nlocal b = Locale.format(fmt)\nlocal c = Locale.plural(n, k)"
    assert.same({
      "Core/A.lua:1  a non-literal key in L[...]",
      "Core/A.lua:2  a non-literal key in Locale.format(...)",
      "Core/A.lua:3  a non-literal key in Locale.plural(...)",
    }, (lintOne(src)))
    shell.rm(root)
    local hits, stale = lintOne(src, { { file = "Core/A.lua", dynamic = "L", why = "x" } })
    assert.same({
      "Core/A.lua:2  a non-literal key in Locale.format(...)",
      "Core/A.lua:3  a non-literal key in Locale.plural(...)",
    }, hits)
    assert.same({}, stale)
  end)

  it("reports dotted L access, which no entry lets through", function()
    local hits = lintOne("local a = L.Save", { { file = "*", pattern = ".", why = "x" } })
    assert.same({ 'Core/A.lua:1  L.Save: write L["Save"] so the key is extracted' }, hits)
  end)

  it("reports a key that does not fit its helper, which no entry lets through", function()
    local hits = lintOne(table.concat({
      'local a = L["%s saved"]',
      'local b = L["100%% done"]',
      'local c = Locale.format("Saved")',
      'local d = Locale.plural(n, "notes")',
      'local e = Locale.format("%s 50%x", a)',
      'local f = Locale.plural(n, "%s notes", x)',
      'local g = L["Fine"] .. Locale.format("%s fine", a) .. Locale.plural(n, "%d fine")',
    }, "\n"), { { file = "*", pattern = ".", why = "x" } })
    assert.same({
      'Core/A.lua:1  an L key with a % (L shows it as it is: use Locale.format): "%s saved"',
      'Core/A.lua:2  an L key with a % (L shows it as it is: use Locale.format): "100%% done"',
      'Core/A.lua:3  a Locale.format key without a conversion (use L): "Saved"',
      'Core/A.lua:4  a Locale.plural key without %d: "notes"',
      'Core/A.lua:5  a key with a stray %: "%s 50%x"',
      'Core/A.lua:6  a Locale.plural key without %d: "%s notes"',
    }, hits)
  end)

  it("lints the Locale core but not the translation files", function()
    tree({
      ["Locales/Locale.lua"] = 'print("Hello there")',
      ["Locales/deDE.lua"] = 'print("Hallo du")\nlocal t = { label = "Speichern" }',
    })
    assert.same({ 'Locales/Locale.lua:1  "Hello there"  (shown by print)' }, (LC.lint(root, {})))
  end)

  it("lints nested source files", function()
    tree({ ["Integrations/Compat/B.lua"] = 'print("Hello there")' })
    assert.same({ 'Integrations/Compat/B.lua:1  "Hello there"  (shown by print)' }, (LC.lint(root, {})))
  end)

  -- line 2 against line 10: a string comparison would put "10" first
  it("orders hits by file, then line, numerically", function()
    tree({
      ["UI/B.lua"] = 'print("Bee one")',
      ["Core/A.lua"] = 'local x = 1\nlocal y = L[k]\n' .. ("\n"):rep(7) .. 'print("Ten here")\n',
      ["Core/C.lua"] = 'print("Sea one")',
    })
    assert.same({
      "Core/A.lua:2  a non-literal key in L[...]",
      'Core/A.lua:10  "Ten here"  (shown by print)',
      'Core/C.lua:1  "Sea one"  (shown by print)',
      'UI/B.lua:1  "Bee one"  (shown by print)',
    }, (LC.lint(root, {})))
  end)
end)

describe("locale check: placeholders", function()
  local P = LC.placeholderProblem

  it("accepts the same conversions in order, or all positional once each", function()
    assert.is_nil(P("%s of %d", "%s von %d"))
    assert.is_nil(P("%s of %d", "%2$d von %1$s", true))
    assert.is_nil(P("%.1f yd", "%1$.1f m", true))
    assert.is_nil(P("100%% %s", "%s zu 100%%"))
    assert.is_nil(P("Save", "Speichern"))
  end)

  it("names what is wrong", function()
    assert.equals("conversion 1 is %d, the key has %s", P("%s of %d", "%d von %s"))
    assert.equals("positional conversions are not filled here", P("%s of %d", "%2$d von %1$s", false))
    assert.equals("%1$ used twice", P("%s of %d", "%1$s von %1$s", true))
    assert.equals("positional and plain conversions mixed", P("%s of %d", "%2$d von %s", true))
    assert.equals("%3$ is beyond the key's 2 arguments", P("%s of %d", "%3$d von %1$s", true))
    assert.equals("1 conversions, the key has 2", P("%s of %d", "%s von", true))
    assert.equals("conversion 1 is %f, the key has %.1f", P("%.1f yd", "%f m"))
    assert.equals("%1$s, the key has %d", P("%d of %s", "%1$s von %2$s", true))
  end)

  it("rejects a % that is not a conversion", function()
    -- "% f" is a conversion (the space flag), so this text has one too many
    assert.equals("2 conversions, the key has 1", P("%s done", "%s 100% fertig"))
    assert.matches("stray", P("%s done", "%s fertig %"))
    assert.matches("stray", P("%s done", "%s 50%x"))
    assert.is_nil(P("%s done", "%s 100%% fertig"))
    local none, why = LC.conversions("a 5% b")
    assert.is_nil(none)
    assert.matches("stray", why)
  end)

  it("lists each conversion's position and spec", function()
    assert.same({ { spec = "s" }, { spec = ".1f" }, { pos = 2, spec = "d" } }, LC.conversions("%s %% %.1f %2$d"))
    assert.same({}, LC.conversions("100%% sure"))
  end)
end)

describe("locale check: plural forms per language", function()
  local WANT = {
    enUS = { "one", "other" }, deDE = { "one", "other" }, esES = { "one", "other" },
    esMX = { "one", "other" }, itIT = { "one", "other" }, frFR = { "one", "other" },
    ptBR = { "one", "other" }, ruRU = { "one", "few", "many" },
    koKR = { "other" }, zhCN = { "other" }, zhTW = { "other" },
  }
  for _, client in ipairs(sortedKeys(WANT)) do
    it(client .. " uses " .. table.concat(WANT[client], ", "), function()
      tree({}, true)
      assert.same(set(WANT[client]), LC.formsOf(client, root))
    end)
  end
end)

describe("locale check: translation files", function()
  local SOURCE = table.concat({
    "local _, ns = ...",
    "local L, Locale = ns.L, ns.Locale",
    "local M = {}",
    'function M.a() return L["Save"] end',
    'function M.b(name) return Locale.format("Delete your note on %s?", name) end',
    'function M.c(a, b) return Locale.format("%s of %d", a, b) end',
    'function M.d(n) return Locale.plural(n, "%d notes") end',
    "function M.e(n, who) return Locale.plural(n, '%d notes for \"%s\"', n, who) end",
    "return M",
  }, "\n")
  local DE = {
    ["Save"] = "Speichern",
    ["Delete your note on %s?"] = "Deine Notiz zu %s löschen?",
    ["%s of %d"] = "%2$d von %1$s",
    ["%d notes"] = { one = "%d Notiz", other = "%d Notizen" },
    ['%d notes for "%s"'] = { one = "%2$s: %1$d Notiz", other = "%2$s: %1$d Notizen" },
  }
  local RU = {
    ["Save"] = "Сохранить",
    ["Delete your note on %s?"] = "Удалить заметку о %s?",
    ["%s of %d"] = "%s из %d",
    ["%d notes"] = { one = "%d заметка", few = "%d заметки", many = "%d заметок" },
    ['%d notes for "%s"'] = { one = "%2$s: %1$d заметка", few = "%2$s: %1$d заметки", many = "%2$s: %1$d заметок" },
  }
  local KO = {
    ["Save"] = "저장",
    ["Delete your note on %s?"] = "%s 메모를 삭제할까요?",
    ["%s of %d"] = "%2$d 중 %1$s",
    ["%d notes"] = { other = "메모 %d개" },
    ['%d notes for "%s"'] = { other = "%2$s: 메모 %1$d개" },
  }

  local function check(files)
    local all = { ["Core/Source.lua"] = SOURCE }
    for rel, text in pairs(files) do all[rel] = text end
    tree(all, true)
    return LC.checkLocales(root)
  end

  it("passes good tables for German, Russian, Korean and Chinese", function()
    assert.same({}, check({
      ["Locales/deDE.lua"] = luaFile("deDE", DE),
      ["Locales/ruRU.lua"] = luaFile("ruRU", RU),
      ["Locales/koKR.lua"] = luaFile("koKR", KO),
      ["Locales/zhCN.lua"] = luaFile("zhCN", KO),
    }))
  end)

  it("passes one Spanish table registered as es for both Spanish clients", function()
    assert.same({}, check({
      ["Locales/esES.lua"] = luaFile("es", DE),
      ["Locales/esMX.lua"] = "local _, ns = ...\n",
    }))
  end)

  it("passes a Mexican Spanish table registered under the client's own code", function()
    assert.same({}, check({ ["Locales/esMX.lua"] = luaFile("esMX", DE) }))
  end)

  it("checks no translation file when there is none (Locale.lua is not one)", function()
    tree({ ["Core/Source.lua"] = SOURCE }, true)
    assert.same({}, LC.K.TRANSLATIONS(root))
    assert.same({}, LC.checkLocales(root))
  end)

  -- One mutation of the good German table per case, and the problem it must raise.
  local CASES = {
    { "a missing key", function(t) t["Save"] = nil end, "missing: Save$" },
    { "a missing plural key, marked", function(t) t["%d notes"] = nil end, "missing: %%d notes %[plural%]$" },
    { "an extra key", function(t) t["Cancel"] = "Abbrechen" end, "not a key: Cancel$" },
    { "a missing %d", function(t) t["%s of %d"] = "%s von" end, "1 conversions, the key has 2: %%s of %%d$" },
    { "a missing %d in a plural form", function(t) t["%d notes"].one = "eine Notiz" end,
      "0 conversions, the key has 1: %%d notes %[one%]$" },
    { "a %d for a %s", function(t) t["Delete your note on %s?"] = "Notiz zu %d löschen?" end,
      "conversion 1 is %%d, the key has %%s: Delete your note on %%s%?$" },
    { "swapped conversions", function(t) t["%s of %d"] = "%d von %s" end, "conversion 1 is %%d, the key has %%s: %%s of %%d$" },
    { "a position used twice", function(t) t["%s of %d"] = "%1$s von %1$s" end, "%%1%$ used twice: %%s of %%d$" },
    { "mixed conversions", function(t) t["%s of %d"] = "%2$d von %s" end, "positional and plain conversions mixed: %%s of %%d$" },
    { "positions in a one-conversion plural", function(t) t["%d notes"].one = "%1$d Notiz" end,
      "positional conversions are not filled here: %%d notes %[one%]$" },
    { "a % in the text of an L key", function(t) t["Save"] = "Speichern 100%" end,
      "a %% in the text of a key without one %(L shows it as it is%): Save$" },
    { "a stray %", function(t) t["Delete your note on %s?"] = "Notiz zu %s 100% löschen?" end, "stray" },
    { "a plain string for a plural key", function(t) t["%d notes"] = "%d Notizen" end, "not a plural table: %%d notes$" },
    { "a form the language does not use", function(t) t["%d notes"].few = "%d Notizen" end,
      "plural form few not used by deDE: %%d notes$" },
    { "a missing form", function(t) t["%d notes"].one = nil end, "plural form one missing: %%d notes$" },
    { "an empty form", function(t) t["%d notes"].one = "" end, "empty plural form one: %%d notes$" },
    { "an empty string", function(t) t["Save"] = "" end, "empty or not a string: Save$" },
    { "a table for a plain key", function(t) t["Save"] = { other = "x" } end, "empty or not a string: Save$" },
    { "a copied @@ context", function(t) t["Save"] = "Speichern@@button" end, "keeps the @@ context: Save$" },
    { "a copied @@ context in a form", function(t) t["%d notes"].other = "%d Notizen@@count" end,
      "keeps the @@ context: %%d notes %[other%]$" },
    -- English left is read against both English forms (Locale.ENGLISH_PLURALS: "%d note", "%d
    -- notes"), not the key alone, which never holds the singular (TR34)
    { "the English singular kept in a form", function(t) t["%d notes"].one = "%d note" end,
      "an English word: note: %%d notes %[one%]$" },
  }
  for _, case in ipairs(CASES) do
    local name, mutate, want = case[1], case[2], case[3]
    it("reports " .. name, function()
      local t = deepCopy(DE)
      mutate(t)
      local problems = check({ ["Locales/deDE.lua"] = luaFile("deDE", t) })
      assert.equals(1, #problems, table.concat(problems, "\n"))
      assert.matches("^Locales/deDE%.lua: ", problems[1])
      assert.matches(want, problems[1])
    end)
  end

  it("accepts one positional conversion for a one-conversion plain key, which Locale.format fills", function()
    local t = deepCopy(DE)
    t["Delete your note on %s?"] = "Notiz zu %1$s löschen?"
    assert.same({}, check({ ["Locales/deDE.lua"] = luaFile("deDE", t) }))
  end)

  it("reports a Russian table with other instead of many", function()
    local t = deepCopy(RU)
    t["%d notes"] = { one = "%d заметка", few = "%d заметки", other = "%d заметок" }
    assert.same({
      "Locales/ruRU.lua: plural form many missing: %d notes",
      "Locales/ruRU.lua: plural form other not used by ruRU: %d notes",
    }, check({ ["Locales/ruRU.lua"] = luaFile("ruRU", t) }))
  end)

  it("reports a Korean table with a one form", function()
    local t = deepCopy(KO)
    t["%d notes"].one = "메모 %d개"
    assert.same({ "Locales/koKR.lua: plural form one not used by koKR: %d notes" },
      check({ ["Locales/koKR.lua"] = luaFile("koKR", t) }))
  end)

  it("reports a file that registers no table for its locale", function()
    assert.same({ "Locales/deDE.lua: registers no table for deDE" },
      check({ ["Locales/deDE.lua"] = luaFile("frFR", DE) }))
  end)

  it("reports a file named after no non-English client locale", function()
    assert.same({
      "Locales/enUS.lua: not one of the 10 non-English client locales",
      "Locales/xxXX.lua: not one of the 10 non-English client locales",
    }, check({ ["Locales/enUS.lua"] = luaFile("enUS", DE), ["Locales/xxXX.lua"] = luaFile("xxXX", DE) }))
  end)

  it("reports a file that does not load, and only for that file", function()
    local problems = check({
      ["Locales/deDE.lua"] = 'error("boom")',
      ["Locales/frFR.lua"] = luaFile("frFR", DE),
    })
    assert.equals(1, #problems, table.concat(problems, "\n"))
    assert.matches("^Locales/deDE%.lua: does not load: .*boom", problems[1])
  end)

  it("knows the 10 non-English client locales in the PRD's order", function()
    assert.same({ "deDE", "frFR", "esES", "esMX", "ptBR", "itIT", "ruRU", "koKR", "zhCN", "zhTW" }, LC.CODES)
  end)
end)

describe("locale check: TOC", function()
  local BASE = table.concat({
    "## Interface: 120105, 120107, 16001",
    "## Title: Player Codex",
    "## Notes: Rate players.",
    "## Version: 0.1.0",
    "",
    "# Locales",
    "Locales\\Locale.lua",
    "",
  }, "\n")

  local function localized(kind, codes, value)
    local out = {}
    for _, c in ipairs(codes) do out[#out + 1] = ("## %s-%s:%s"):format(kind, c, value or " x") end
    return table.concat(out, "\n") .. "\n"
  end

  local function problems(extra)
    root = shell.tmpdir()
    local path = root .. "/A_Mainline.toc"
    shell.write(path, BASE .. (extra or ""))
    return LC.tocProblems(path)
  end

  local NINE = {}
  for i = 1, 9 do NINE[i] = LC.CODES[i] end

  it("passes a TOC without localized lines", function()
    assert.same({}, problems())
  end)

  it("passes a Title and Notes line for each of the 10 locales", function()
    assert.same({}, problems(localized("Title", LC.CODES) .. localized("Notes", LC.CODES)))
  end)

  it("lists every missing line once one exists", function()
    local p = problems("## Title-deDE: Player Codex\n")
    assert.equals(19, #p, table.concat(p, "\n"))
    local s = set(p)
    assert.is_true(s["## Title-zhTW missing"])
    assert.is_true(s["## Notes-deDE missing"])
    assert.is_nil(s["## Title-deDE missing"])
  end)

  it("reports a code that is not one of the 10", function()
    assert.same({ "## Title-enUS: not one of the 10 non-English client locales" },
      problems(localized("Title", LC.CODES) .. localized("Notes", LC.CODES) .. "## Title-enUS: Player Codex\n"))
  end)

  it("reports an empty line", function()
    assert.same({ "## Notes-ruRU is empty" },
      problems(localized("Title", LC.CODES) .. localized("Notes", LC.CODES):gsub("## Notes%-ruRU: x", "## Notes-ruRU:")))
  end)

  it("reports the missing Notes line of the last locale", function()
    assert.same({ "## Notes-zhTW missing" }, problems(localized("Title", LC.CODES) .. localized("Notes", NINE)))
  end)
end)

describe("locale check: English left in a translation", function()
  local function left(client, en, text, keep) return LC.englishLeft(client, en, text, keep) end
  it("finds an English word of four letters or more that the key has, in a Latin-script locale", function()
    assert.same({ "an English word: save" }, left("deDE", "Save", "Save"))
    assert.same({ "an English word: note" }, left("deDE", "Delete your note on %s?", "Note zu %s löschen?"))
    assert.same({}, left("deDE", "Save", "Speichern"))
  end)
  it("ignores case, words under four letters, the names, conversions and escapes", function()
    assert.same({ "an English word: save" }, left("frFR", "Save", "SAVE"))
    assert.same({}, left("frFR", "Delete your note on %s?", "on %s du"))
    assert.same({}, left("deDE", "Use the full name, for example /playercodex Thrall Doomhammer.",
      "Gebt den Namen ein, etwa /playercodex Thrall Doomhammer."))
    assert.same({}, left("deDE", "Player Codex", "Player Codex"))
    assert.same({}, left("deDE", "%s: %d", "%s: %d"))
  end)
  it("judges a short English text (no word of four letters) as a whole, case and all", function()
    assert.same({ "the English text: no" }, left("esES", "no", "no"))
    assert.same({}, left("esES", "May@@short month name", "may"))
    assert.same({}, left("esES", "no", "nein"))
  end)
  it("lets a KEEP word through and marks it used; any other word still counts", function()
    local used = {}
    assert.same({}, LC.englishLeft("deDE", "Status", "Status", { status = "STATUS" }, used))
    assert.same({ status = true }, used)
    assert.same({ "the English text: no" }, left("itIT", "no", "no", { si = "x" }))
    assert.same({}, LC.englishLeft("itIT", "no", "no", { no = "NO" }, {}))
  end)
  it("allows no Latin letter in ruRU, koKR, zhCN and zhTW beyond the names and KEEP tokens, case-sensitive", function()
    assert.same({ "Latin letters: Save" }, left("ruRU", "Save", "Save"))
    assert.same({ "Latin letters: x" }, left("koKR", "Codex Note", "도감 x"))
    assert.same({}, left("zhCN", "Player Codex debug", "Player Codex 调试"))
    assert.same({}, left("zhTW", "PvP match", "PvP比賽", { PvP = "tag" }))
    assert.same({ "Latin letters: PVP" }, left("zhTW", "PvP match", "PVP比賽", { PvP = "tag" }))
  end)
end)

describe("locale check: names kept as written", function()
  local function lost(client, en, text) return LC.nameProblems(client, en, text) end

  it("accepts a text that keeps every name of its English as written", function()
    assert.same({}, lost("deDE", "Use the full name, for example /playercodex Thrall Doomhammer.",
      "Gebt den vollstaendigen Namen ein, zum Beispiel /playercodex Thrall Doomhammer."))
    assert.same({}, lost("frFR", "Player Codex", "Player Codex"))
    assert.same({}, lost("deDE", "Save", "Speichern"))
  end)

  -- One name changed inside a longer text, per case.
  for _, case in ipairs({
    { "Player Codex", "Full name unavailable here. Player Codex needs the full first and last name.",
      "Der volle Name fehlt. Spielerkodex braucht den Namen." },
    { "/playercodex", "Use the full name, for example /playercodex Thrall Doomhammer.",
      "Gebt den Namen ein, zum Beispiel /kodex Thrall Doomhammer." },
    { "/reload", "Enable it in the AddOns list, type /reload, then import.",
      "Aktiviert es, gebt /neuladen ein, dann importiert." },
    { "Chattynator", "Chattynator is loaded without its hyperlink frame", "Chatty ist ohne Link-Rahmen geladen" },
    { "Thrall Doomhammer", "for example /playercodex Thrall Doomhammer.", "etwa /playercodex Thrall." },
    { "Blizzard", "Paused while Blizzard restricts addons.", "Pausiert, solange Schnee Addons einschraenkt." },
  }) do
    it("reports " .. case[1] .. " changed inside a longer text", function()
      assert.same({ "a name not kept as written: " .. case[1] }, lost("deDE", case[2], case[3]))
    end)
  end

  it("counts each name: one of two lost is a problem, one too many is one too", function()
    assert.same({ "a name not kept as written: /reload" },
      lost("deDE", "/reload or /reload", "/reload oder /neuladen"))
    assert.same({ "a name not kept as written: Player Codex" }, lost("deDE", "Save", "Player Codex speichern"))
  end)

  it("reports each changed name once, in the order of LC.NAMES", function()
    assert.same({ "a name not kept as written: Thrall Doomhammer", "a name not kept as written: /playercodex" },
      lost("deDE", "/playercodex Thrall Doomhammer", "/kodex Thrall"))
  end)

  it("does not read one name out of another", function()
    assert.same({}, lost("deDE", "Chattynator and Player Codex", "Player Codex und Chattynator"))
    assert.same({ "a name not kept as written: Player Codex" },
      lost("deDE", "Chattynator and Player Codex", "Chattynator und Kodex"))
  end)

  it("takes Blizzard in Korean and Chinese as the client writes it, and nowhere else", function()
    local en = "Paused while Blizzard restricts addons."
    assert.same({}, lost("koKR", en, "블리자드가 애드온을 제한하는 동안 일시 중지됨."))
    assert.same({}, lost("zhCN", en, "暴雪限制插件期间已暂停。"))
    assert.same({}, lost("zhTW", en, "暴雪限制插件期間已暫停。"))
    assert.same({ "a name not kept as written: Blizzard" }, lost("koKR", en, "Blizzard가 애드온을 제한하는 동안 일시 중지됨."))
    assert.same({ "a name not kept as written: Blizzard" }, lost("zhCN", en, "插件已暂停。"))
    for _, client in ipairs({ "deDE", "frFR", "esES", "esMX", "ptBR", "itIT", "ruRU" }) do
      assert.same({ "a name not kept as written: Blizzard" }, lost(client, en, "暴雪 pausa"), client)
    end
  end)

  it("lists the one documented exception and nothing else", function()
    -- 1.5.0 (TASK-058): Report a bug names CurseForge and the copy keys; German writes Strg for Ctrl
    assert.same({ koKR = { Blizzard = "블리자드" }, zhCN = { Blizzard = "暴雪" }, zhTW = { Blizzard = "暴雪" },
      deDE = { ["Ctrl+C"] = "Strg+C" } }, LC.NATIVE)
    assert.same({ "Personal Player Notes", "/playercodex tour", "/charactercodex", "Global Ignore List", "Thrall Doomhammer",
      "Blacklist Warden", "/playercodex", "iWillRemember", "Player Codex", "Chattynator", "Blizzard", "/reload", "/who",
      "CurseForge", "Ctrl+C", "Cmd+C", "Mac" }, LC.NAMES)
  end)

  -- TASK-043: 1.0.0's news names four import sources; an addon's name is never translated.
  it("flags an import source's name translated or dropped, and passes all four kept", function()
    local en = "iWillRemember, Global Ignore List, Blacklist Warden and Personal Player Notes: Import from."
    local kept = "iWillRemember, Global Ignore List, Blacklist Warden und Personal Player Notes: Importieren aus."
    assert.same({}, LC.nameProblems("deDE", en, kept))
    assert.same({}, LC.englishLeft("deDE", en, kept))
    assert.same({ "a name not kept as written: Global Ignore List" },
      LC.nameProblems("frFR", en, "iWillRemember, Liste d’ignorés, Blacklist Warden et Personal Player Notes\194\160: Importer depuis."))
    assert.same({ "a name not kept as written: Personal Player Notes", "a name not kept as written: Blacklist Warden" },
      LC.nameProblems("ruRU", en, "iWillRemember, Global Ignore List: Импорт из."))
    assert.same({}, LC.englishLeft("zhCN", en, "iWillRemember、Global Ignore List、Blacklist Warden和Personal Player Notes：导入来源。"))
  end)

  -- TASK-044: a typed command's word is part of the name, so a translated word is flagged.
  it("flags /playercodex tour with its word translated, and a translated /who; passes both kept", function()
    local en = "Type /playercodex tour, or look in /who."
    assert.same({}, LC.nameProblems("deDE", en, "Gebt /playercodex tour ein oder schaut in /who."))
    assert.same({ "a name not kept as written: /playercodex tour", "a name not kept as written: /playercodex" },
      LC.nameProblems("deDE", en, "Gebt /playercodex rundgang ein oder schaut in /who."))
    assert.same({ "a name not kept as written: /who" },
      LC.nameProblems("ruRU", en, "Введите /playercodex tour или посмотрите в /кто."))
    assert.same({}, LC.englishLeft("ruRU", en, "Введите /playercodex tour или посмотрите в /who."))
  end)
end)

describe("locale check: escapes and exclamation marks", function()
  it("accepts the key's own escape sequences in any order, and a doubled pipe", function()
    assert.is_nil(LC.escapeProblem("|cffffd100%s|r: x", "x: |cffffd100%s|r"))
    assert.is_nil(LC.escapeProblem("a || b", "b || a"))
    assert.is_nil(LC.escapeProblem("|T1:0|t %s", "%s |T1:0|t"))
    assert.is_nil(LC.escapeProblem("|cff111111a|r |cff222222b|r", "|cff222222b|r |cff111111a|r"))
  end)
  it("rejects an escape the key lacks, a lost one, a stray pipe and a changed line count", function()
    assert.equals("escape sequences differ from the key's", LC.escapeProblem("Save", "|cffffd100Save|r"))
    assert.equals("escape sequences differ from the key's", LC.escapeProblem("|cffffd100%s|r", "%s"))
    assert.equals("a | that starts no escape sequence", LC.escapeProblem("a b", "a | b"))
    assert.equals("a | that starts no escape sequence", LC.escapeProblem("|cff%s|r", "|cff%s|r"))
    assert.equals("line breaks differ from the key's", LC.escapeProblem("a\nb", "a b"))
  end)
  it("rejects an escape that is another one of the same kind or of another kind, count unchanged", function()
    local differ = "escape sequences differ from the key's"
    assert.equals(differ, LC.escapeProblem("|cffffd100%s|r", "|cffff0000%s|r"))
    assert.equals(differ, LC.escapeProblem("%s|r", "%s|n"))
    assert.equals(differ, LC.escapeProblem("|T1:0|t %s", "|A:x:0:0|a %s"))
    assert.equals(differ, LC.escapeProblem("|T1:0|t %s", "|T2:0|t %s"))
    assert.equals(differ, LC.escapeProblem("|cff111111a|r |cff222222b|r", "|cff111111a|r |cff111111b|r"))
    assert.equals(differ, LC.escapeProblem("a || b", "a b"))
    assert.equals(differ, LC.escapeProblem("a b", "a || b"))
  end)
  it("takes a hyperlink and an atlas as one escape each, in any order", function()
    assert.is_nil(LC.escapeProblem("|Hitem:1|h[x]|h %s", "%s |Hitem:1|h[x]|h"))
    assert.is_nil(LC.escapeProblem("|A:atlas:0:0|a %s", "%s |A:atlas:0:0|a"))
    assert.equals("escape sequences differ from the key's", LC.escapeProblem("|Hitem:1|h[x]|h", "|Hitem:2|h[x]|h"))
    assert.equals("escape sequences differ from the key's", LC.escapeProblem("|Hitem:1|h[x]|h", "[x]"))
    assert.equals("a | that starts no escape sequence", LC.escapeProblem("a", "|Hitem:1 x"))
  end)
  it("finds !, ¡ and the full-width ！", function()
    assert.is_true(LC.exclaims("Speichern!"))
    assert.is_true(LC.exclaims("\194\161Hola"))
    assert.is_true(LC.exclaims("保存\239\188\129"))
    assert.is_false(LC.exclaims("Speichern. ¿Sí? 保存。"))
  end)
end)

describe("locale check: translation policy over a tree", function()
  local SOURCE = 'local _, ns = ...\nlocal L = ns.L\nreturn function() return L["Status"], L["Save"] end\n'
  local function run(de, keep)
    tree({ ["Core/Source.lua"] = SOURCE, ["Locales/deDE.lua"] = luaFile("deDE", de) }, true)
    return LC.checkLocales(root, keep and { keep = keep } or nil)
  end
  it("reports English left, an escape and an exclamation mark, each once, with the file and the key", function()
    assert.same({
      "Locales/deDE.lua: an English word: status: Status",
      "Locales/deDE.lua: an exclamation mark: Save",
      "Locales/deDE.lua: escape sequences differ from the key's: Save",
    }, run({ ["Status"] = "Status", ["Save"] = "|cff00ff00Speichern!|r" }))
  end)
  it("reports a name changed inside a text, once, with the file and the key", function()
    tree({
      ["Core/Source.lua"] = 'local _, ns = ...\nlocal L = ns.L\nreturn function() return L["Open /playercodex, then /reload"] end\n',
      ["Locales/deDE.lua"] = luaFile("deDE", { ["Open /playercodex, then /reload"] = "Oeffnet /kodex, dann /reload" }),
    }, true)
    assert.same({ "Locales/deDE.lua: a name not kept as written: /playercodex: Open /playercodex, then /reload" },
      (LC.checkLocales(root)))
  end)
  -- The key's English forms in the tree's Locale.lua: each form holds the name once, both together
  -- twice, so a form is judged against its own English form (TR61), not both joined.
  it("reports a name changed inside a plural form, against the form's own English", function()
    local english = 'Locale.ENGLISH_PLURALS = {\n  ["%%d notes in Player Codex"] = { one = "%%d note in Player Codex", other = "%%d notes in Player Codex" },\n'
    local locale, n = LOCALE_SRC:gsub("Locale%.ENGLISH_PLURALS = {\n", english, 1)
    assert.equals(1, n)
    tree({
      ["Core/Source.lua"] = 'local _, ns = ...\nlocal Locale = ns.Locale\nreturn function(n) return Locale.plural(n, "%d notes in Player Codex") end\n',
      ["Locales/Locale.lua"] = locale,
      ["Locales/deDE.lua"] = luaFile("deDE", { ["%d notes in Player Codex"] = { one = "%d Notiz im Kodex", other = "%d Notizen in Player Codex" } }),
    })
    local problems = LC.checkLocales(root)
    assert.equals(1, #problems, table.concat(problems, "\n"))
    assert.matches("a name not kept as written: Player Codex: .*%[one%]$", problems[1])
  end)
  it("passes a KEEP word and reports a KEEP entry no translation needs as stale", function()
    local problems, stale = run({ ["Status"] = "Status", ["Save"] = "Speichern" },
      { deDE = { status = "STATUS", speichern = "unused" } })
    assert.same({}, problems)
    assert.same({ "deDE speichern" }, stale)
  end)
end)
