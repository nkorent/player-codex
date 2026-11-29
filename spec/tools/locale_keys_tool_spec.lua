-- tools/locale-keys.lua: the locale key extractor, as a library (the scan data the
-- locale checker needs, spec/helpers/locale_check.lua) and as the command a
-- translator runs. The tool runs under a bare luajit, outside the fake env.
local shell = require("spec.helpers.shell")

local TOOL = shell.ROOT .. "/tools/locale-keys.lua"
local K = assert(loadfile(TOOL))("--lib")

-- The tool as a translator runs it: a bare luajit, no luarocks paths.
local function cli(args)
  return shell.run("env -u LUA_PATH -u LUA_CPATH -u LUA_PATH_5_1 -u LUA_CPATH_5_1 luajit "
    .. shell.q(TOOL) .. (args and (" " .. args) or ""))
end

local function lines(s)
  local out = {}
  for l in s:gmatch("[^\n]+") do out[#out + 1] = l end
  return out
end

local function src(t) return table.concat(t, "\n") end

describe("locale-keys tokenize", function()
  local function values(s, kind)
    local out = {}
    for _, t in ipairs(K.tokenize(s)) do
      if t.t == kind then out[#out + 1] = t.v end
    end
    return out
  end

  it("decodes the escapes of short strings, double- and single-quoted", function()
    assert.same({ 'a"b\n', "single" }, values([[x = "a\"b\n" .. 'single']], "string"))
  end)

  it("drops the first newline of a long string and keeps its brackets' content", function()
    assert.same({ "long", "a]]b" }, values("x = [[\nlong]] .. [==[a]]b]==]", "string"))
  end)

  it("skips line and long comments, counting their lines", function()
    local toks = K.tokenize(src({ "a -- one", "--[[ multi", "line ]] b", "--[==[ x ]==] c" }))
    assert.same({ "a", "b", "c" }, values(src({ "a -- one", "--[[ multi", "line ]] b", "--[==[ x ]==] c" }), "name"))
    assert.equals(1, toks[1].line)
    assert.equals(3, toks[2].line)
    assert.equals(4, toks[3].line)
  end)

  it("reads long strings with CRLF line ends as the text after the first line end", function()
    assert.same({ "long" }, values("x = [[\r\nlong]]", "string"))
  end)

  it("reads hex, decimal, fractional and exponent numbers as one token each", function()
    assert.same({ "0x1F", "1.5e3", ".5", "1e-2", "42" }, values("x = 0x1F + 1.5e3 + .5 + 1e-2 + 42", "number"))
  end)

  it("reads .. and ... as one operator each, == and ~= too", function()
    assert.same({ "=", "..", "==", "(", "...", ")", "~=" }, values("a = b .. c == f(...) ~= d", "op"))
  end)

  it("counts the line a backslash-newline continues a short string over", function()
    local toks = K.tokenize('a = "x\\\ny"\nb')
    assert.equals("x\ny", toks[3].v)
    assert.equals(3, toks[4].line)
  end)

  it("records the raw text and line of each string", function()
    local toks = K.tokenize('\n\nf("a\\tb")')
    local s = toks[3]
    assert.equals("string", s.t)
    assert.equals('"a\\tb"', s.raw)
    assert.equals("a\tb", s.v)
    assert.equals(3, s.line)
  end)
end)

describe("locale-keys scan", function()
  it("extracts the keys of L, ns.L, Locale.format and Locale.plural", function()
    local scan = K.scan(src({
      'local a = L["Save"]',
      'local b = ns.L["Also"]',
      'local c = Locale.format("Talk to %s", n)',
      'local d = ns.Locale.format("%s x", a)',
      'local e = Locale.plural(n, "%d notes")',
      'local f = Locale.plural(f(a, b), "%d x", n, s)',
    }))
    assert.same({
      { key = "Save", plural = false, line = 1, via = "L" },
      { key = "Also", plural = false, line = 2, via = "L" },
      { key = "Talk to %s", plural = false, line = 3, via = "format" },
      { key = "%s x", plural = false, line = 4, via = "format" },
      { key = "%d notes", plural = true, line = 5, via = "plural" },
      { key = "%d x", plural = true, line = 6, via = "plural" },
    }, scan.keys)
    assert.same({}, scan.dynamic)
  end)

  it("reports a key that is not a lone string literal as dynamic", function()
    local scan = K.scan(src({
      "local a = L[key]",
      'local b = L["a" .. b]',
      "local c = Locale.format(fmt)",
      'local d = Locale.format(L["x"])',
      'local e = Locale.plural("%d", n)',
    }))
    assert.same({
      { line = 1, what = "L" },
      { line = 2, what = "L" },
      { line = 3, what = "format" },
      { line = 4, what = "format" },
      { line = 5, what = "plural" },
    }, scan.dynamic)
    assert.same({ { key = "x", plural = false, line = 4, via = "L" } }, scan.keys)
  end)

  it("extracts a key that follows a concatenation", function()
    local scan = K.scan('local s = "Hi " .. L["Save"] .. ns.L["Open"]')
    assert.same({
      { key = "Save", plural = false, line = 1, via = "L" },
      { key = "Open", plural = false, line = 1, via = "L" },
    }, scan.keys)
  end)

  it("reports a key that only ends in a literal as dynamic, in every helper", function()
    local scan = K.scan(src({
      'local a = L[b .. "a"]',
      'local c = Locale.format(d .. "a %s")',
      'local e = Locale.plural(n, p .. "%d x")',
    }))
    assert.same({}, scan.keys)
    assert.same({
      { line = 1, what = "L" },
      { line = 2, what = "format" },
      { line = 3, what = "plural" },
    }, scan.dynamic)
  end)

  it("reports a literal after the key position as no key, in every helper", function()
    local scan = K.scan(src({
      'local a = Locale.plural(n, key, "%d things")',
      'local b = Locale.format(a, "%s x")',
    }))
    assert.same({}, scan.keys)
    assert.same({
      { line = 1, what = "plural" },
      { line = 2, what = "format" },
    }, scan.dynamic)
  end)

  it("reads an L right after a label as the locale table", function()
    local scan = K.scan('::done:: L["Save"](x)\n::L:: L["Open"](y)')
    assert.same({
      { key = "Save", plural = false, line = 1, via = "L" },
      { key = "Open", plural = false, line = 2, via = "L" },
    }, scan.keys)
  end)

  it("ignores another table's L, method syntax and concatenation", function()
    local scan = K.scan(src({
      'local a = obj.L["x"]',
      'local b = Locale:format("x %s")',
      'local c = L .. "x"',
    }))
    assert.same({}, scan.keys)
    assert.same({}, scan.dynamic)
  end)

  describe("function definitions", function()
    it("reads the parameter list of Locale.format's definition as no call", function()
      local scan = K.scan("function Locale.format(key, ...) return format(ns.L[key], ...) end")
      assert.same({ { line = 1, what = "L" } }, scan.dynamic)
      assert.same({}, scan.keys)
    end)

    it("reads the parameter lists of other definitions as no call", function()
      local scan = K.scan(src({
        "function Locale.plural(n, key, ...) end",
        "function ns.Locale.format(key) end",
        "local function format(fmt) end",
        "function M:x(a) end",
        "local f = function(a) end",
      }))
      assert.same({}, scan.dynamic)
      assert.same({}, scan.keys)
    end)

    it("still extracts a call right after a definition", function()
      local scan = K.scan(src({
        "function Locale.format(key) end",
        'local s = Locale.format("A %s", x)',
      }))
      assert.same({ { key = "A %s", plural = false, line = 2, via = "format" } }, scan.keys)
      assert.same({}, scan.dynamic)
    end)
  end)

  describe("dotted L access", function()
    it("reports L.name and ns.L.name", function()
      local scan = K.scan(src({ "local a = L.Save", "local b = ns.L.Open" }))
      assert.same({ { line = 1, name = "Save" }, { line = 2, name = "Open" } }, scan.dotted)
    end)

    it("does not report taking L itself or another table's L", function()
      local scan = K.scan(src({ "local L = ns.L", "local x = ns.L or y", "local z = obj.L.Save" }))
      assert.same({}, scan.dotted)
    end)
  end)

  describe("string metadata", function()
    local function only(s)
      local scan = K.scan(s)
      assert.equals(1, #scan.strings)
      return scan.strings[1]
    end

    it("names the call and argument position of a literal", function()
      local s = only('local f = CreateFrame("Frame")')
      assert.equals("CreateFrame", s.call)
      assert.equals(1, s.argi)
    end)

    it("names the method of Util.method(obj, \"Name\", ...)", function()
      local scan = K.scan('Util.method(tip, "AddLine", "Hi there")')
      local s = scan.strings[2]
      assert.equals("Hi there", s.value)
      assert.equals("AddLine", s.call)
      assert.equals(1, s.argi)
    end)

    it("names the method of Util.call(obj.Name, obj, ...)", function()
      local s = only('Util.call(obj.SetText, obj, "x")')
      assert.equals("SetText", s.call)
      assert.equals(2, s.argi)
    end)

    it("looks through string.format to the call that shows the text", function()
      local s = only('fs:SetText(string.format("%s left", n))')
      assert.equals("SetText", s.call)
      assert.equals(1, s.argi)
    end)

    -- table.concat is looked through by its separator argument; the literal must sit
    -- directly in each wrapper's argument list for the look-through to matter
    it("looks through string.format, tostring, table.concat and gsub alike", function()
      local wrapped = {
        'fs:SetText(string.format("Hi", n))',
        'fs:SetText(tostring("Hi"))',
        'fs:SetText(table.concat(t, "Hi"))',
        'fs:SetText(s:gsub("Hi", "x"))',
      }
      for _, code in ipairs(wrapped) do
        local s = K.scan(code).strings[1]
        assert.equals("SetText", s.call, code)
        assert.equals(1, s.argi, code)
      end
    end)

    it("does not take the parenthesis after a keyword for a call", function()
      assert.is_nil(only('return ("Hi")').call)
      assert.is_nil(only('if (k == "Hi") then end').call)
    end)

    it("names the method call itself when no name can be read before the literal", function()
      local s = only('method("Hello there")')
      assert.equals("method", s.call)
      assert.equals(1, s.argi)
      assert.equals("call", only('call("Hello there")').call)
    end)

    it("stops looking through at a call that is not a wrapper", function()
      local s = only('fs:SetText(Register("Hi"))')
      assert.equals("Register", s.call)
      assert.equals(1, s.argi)
    end)

    it("names the table field or assignment target", function()
      assert.equals("label", only('local m = { label = "Elite" }').field)
      assert.equals("title", only('x.title = "T"').field)
      local scan = K.scan('a, b = "x", "y"')
      assert.is_nil(scan.strings[1].field)
      assert.is_nil(scan.strings[2].field)
    end)

    local function fields(code)
      local out = {}
      for i, s in ipairs(K.scan(code).strings) do out[i] = s.field or false end
      return out
    end

    it("gives the field of every literal in a table, not of one that is a table or index argument", function()
      assert.same({ "label", "label" }, fields('local m = { label = { "a", "b" } }'))
    end)

    it("does not give the call of a literal inside a table or index of a call's argument", function()
      local scan = K.scan('fs:SetText(t["a"], { "b" }, "c")')
      assert.is_nil(scan.strings[1].call)
      assert.is_nil(scan.strings[2].call)
      assert.equals("SetText", scan.strings[3].call)
      assert.equals(3, scan.strings[3].argi)
    end)

    it("ends a field at the end of its table", function()
      assert.same({ "label", false }, fields('local m = { { label = "x" }, "y" }'))
    end)

    it("keeps a field through the words that continue its expression: and, or, not", function()
      assert.same({ "label" }, fields('local m = { label = ok and "Hello there" }'))
      assert.same({ "label" }, fields('local m = { label = ok or "Hello there" }'))
      assert.same({ "label" }, fields('local m = { label = not "Hello there" }'))
      assert.same({ "text", "text" }, fields('local m = { text = c and "Hello there" or "Bye now" }'))
    end)

    it("names the field that follows a positional entry of its table", function()
      assert.same({ "label" }, fields('local m = { 1, label = "x" }'))
      assert.same({ "label" }, fields('local m = { a, b, label = "x" }'))
      assert.same({ "m", "label" }, fields('local m = { "y", label = "x" }'))
    end)

    it("ends a field at a comma or a semicolon", function()
      assert.same({ "label", false }, fields('local m = { label = "x", "y" }'))
      assert.same({ "label", false }, fields('local m = { label = "x"; "y" }'))
    end)

    it("ends a field at the end of its value: the next statement or a call without parentheses", function()
      assert.same({ false }, fields('x = a\nfoo "Hi"'))
      assert.same({ false }, fields('local m = { label = Register "Hi" }'))
    end)

    it("ends a field at a statement keyword, also after a semicolon in a nested block", function()
      assert.same({ false }, fields('x = a\nreturn "Hi"'))
      assert.same({ false }, fields('local x = { function() (g)(); return ("Hi") end }'))
    end)

    it("names no field for the later targets of a multiple assignment, qualified or not", function()
      assert.same({ false, false }, fields('a, b.c = "x", "y"'))
      assert.same({ false, false }, fields('a, b:c.d = "x", "y"'))
      assert.same({ "d" }, fields('b.c.d = "x"'))
    end)

    it("has no field for a literal inside a call, whatever field the call is assigned to", function()
      local s = only('local m = { label = Register("x") }')
      assert.is_nil(s.field)
      assert.equals("Register", s.call)
      assert.is_nil(only('x.title = Register("x")').field)
    end)

    it("records the tokens around the literal", function()
      local s = only('if k == "pick up" then end')
      assert.equals("==", s.prev)
      assert.equals("then", s.after)
      assert.is_false(s.wrapped)
      assert.is_true(only('local a = L["Save"]').wrapped)
    end)
  end)
end)

describe("locale-keys files", function()
  local root
  before_each(function() root = shell.tmpdir() end)
  after_each(function() shell.rm(root) end)

  local function tree(files)
    for rel, text in pairs(files) do shell.write(root .. "/PlayerCodex/" .. rel, text) end
  end

  it("lists the source files recursively, Locale.lua included, translations not", function()
    tree({
      ["Locales/Locale.lua"] = "", ["Locales/deDE.lua"] = "", ["Locales/esMX.lua"] = "",
      ["Core/A.lua"] = "", ["Integrations/Compat/B.lua"] = "", ["UI/C.lua"] = "",
      ["Core/notes.txt"] = "", ["Media/x.tga"] = "",
    })
    assert.same({ "Core/A.lua", "Integrations/Compat/B.lua", "Locales/Locale.lua", "UI/C.lua" }, K.FILES(root))
    assert.same({ "Locales/deDE.lua", "Locales/esMX.lua" }, K.TRANSLATIONS(root))
  end)

  it("tells a translation file from the Locale core and nested files", function()
    assert.is_true(K.isTranslation("Locales/deDE.lua"))
    assert.is_false(K.isTranslation("Locales/Locale.lua"))
    assert.is_false(K.isTranslation("Locales/sub/deDE.lua"))
    assert.is_false(K.isTranslation("Core/deDE.lua"))
  end)

  it("lists nothing for a root without PlayerCodex/", function()
    assert.same({}, K.FILES(root))
    assert.same({}, K.TRANSLATIONS(root))
  end)

  it("lists each key once, plural and plain apart, sorted by printed line", function()
    tree({
      ["Core/A.lua"] = src({
        'local a = L["Save"]',
        'local b = L["Save"]',
        'local c = Locale.plural(n, "%d notes")',
        'local d = L["%d notes"]',
        'local e = L["Line\\nTwo"]',
      }),
      ["UI/B.lua"] = 'local f = L["Apply"]',
      ["Locales/deDE.lua"] = 'local g = L["Never"]',
    })
    local got = {}
    for i, k in ipairs(K.keys(root)) do got[i] = K.line(k) end
    assert.same({ "%d notes", "%d notes [plural]", "Apply", "Line\\nTwo", "Save" }, got)
  end)
end)

describe("locale-keys order", function()
  local root
  before_each(function() root = shell.tmpdir() end)
  after_each(function() shell.rm(root) end)

  local function printed(r)
    local got = {}
    for i, k in ipairs(K.keys(r)) do got[i] = K.line(k) end
    return got
  end

  -- the raw key order and the printed order differ: a newline (0x0A) sorts before "!"
  -- (0x21) but prints as backslash-n (0x5C), after it
  it("sorts by the printed line: a newline in a key prints as \\n", function()
    shell.write(root .. "/PlayerCodex/Core/A.lua", src({
      'local a = L["a\\nb"]',
      'local b = L["a!b"]',
    }))
    assert.same({ "a!b", "a\\nb" }, printed(root))
  end)

  -- raw: "x", "x" (plural), "x ";  printed: "x", "x ", "x [plural]"
  it("sorts a plural key by its printed ' [plural]' suffix", function()
    shell.write(root .. "/PlayerCodex/Core/A.lua", src({
      'local a = L["x"]',
      'local b = Locale.plural(n, "x")',
      'local c = L["x "]',
    }))
    assert.same({ "x", "x ", "x [plural]" }, printed(root))
  end)
end)

describe("locale-keys command", function()
  local root
  before_each(function() root = shell.tmpdir() end)
  after_each(function() shell.rm(root) end)

  it("prints the keys of a given root, plural keys marked", function()
    shell.write(root .. "/PlayerCodex/Core/A.lua", src({
      'local a = L["Zebra"]',
      'local b = Locale.format("Apple %s", x)',
      'local c = Locale.plural(n, "%d notes")',
    }))
    local code, out = cli(shell.q(root))
    assert.equals(0, code, out)
    assert.same({ "%d notes [plural]", "Apple %s", "Zebra" }, lines(out))
  end)

  it("prints the keys in the order of their printed lines", function()
    shell.write(root .. "/PlayerCodex/Core/A.lua", src({
      'local a = L["a\\nb"]',
      'local b = L["a!b"]',
      'local c = Locale.plural(n, "%d a")',
    }))
    local code, out = cli(shell.q(root))
    assert.equals(0, code, out)
    assert.same({ "%d a [plural]", "a!b", "a\\nb" }, lines(out))
  end)

  it("prints the real tree's keys, sorted and unique, as the library lists them", function()
    local code, out = cli()
    assert.equals(0, code, out)
    local want = {}
    for i, k in ipairs(K.keys(shell.ROOT)) do want[i] = K.line(k) end
    local got = lines(out)
    assert.same(want, got)
    for i = 2, #got do assert(got[i - 1] < got[i], "not sorted and unique at " .. got[i]) end
    local set = {}
    for _, l in ipairs(got) do set[l] = true end
    assert.is_true(set["Player Codex debug"])
    assert.is_true(set["Client: %s (build %s, interface %s)"])
  end)

  it("fails on a root with no Lua files", function()
    local code, out = cli(shell.q(root))
    assert.equals(1, code)
    assert.matches("no Lua files under", out)
  end)
end)
