-- Small helpers (Core/Util.lua): trim, fold, and the call/method safe wrappers.
local addon = require("spec.helpers.addon")

describe("Util", function()
  local Util, env
  before_each(function()
    local ns
    ns, env = addon.load({ "Core/Util.lua" })
    Util = ns.Util
  end)

  describe("trim", function()
    it("strips leading and trailing whitespace", function()
      assert.equals("a b", Util.trim("  a b \t\n"))
    end)

    it("strips leading and trailing tabs and newlines, not only spaces", function()
      assert.equals("a", Util.trim("\t\n a"))
      assert.equals("a", Util.trim("a \t\n"))
      assert.equals("a b", Util.trim("\r\n\ta b\t\r\n"))
    end)

    it("is nil for a non-string, not only for nil", function()
      assert.is_nil(Util.trim(42))
      assert.is_nil(Util.trim({}))
      assert.is_nil(Util.trim(true))
    end)

    it("empties a string of only whitespace", function()
      assert.equals("", Util.trim("   "))
      assert.equals("", Util.trim(" \t\r\n "))
    end)

    it("keeps whitespace inside, in any amount", function()
      assert.equals("a  \t b", Util.trim(" a  \t b "))
    end)

    it("takes a run of 16000 spaces in well under a second", function()
      local run, took = string.rep(" ", 16000), {}
      for i, text in ipairs({ "a" .. run .. "b", "a" .. run, run .. "a", run .. "a" .. run .. "b" .. run }) do
        local from = os.clock()
        local result = Util.trim(text)
        took[i] = os.clock() - from
        assert.equals(({ "a" .. run .. "b", "a", "a", "a" .. run .. "b" })[i], result)
        assert.is_true(took[i] < 0.2, ("text %d took %.3f s"):format(i, took[i]))
      end
    end)

    it("keeps an empty string and passes nil through", function()
      assert.equals("", Util.trim(""))
      assert.is_nil(Util.trim(nil))
    end)
  end)

  describe("fold", function()
    it("lowercases ASCII", function()
      assert.equals("hello world 42", Util.fold("HeLLo World 42"))
    end)

    it("lowercases Latin-1 capitals", function()
      assert.equals("ärger", Util.fold("ÄRGER"))
      assert.equals("àþ", Util.fold("ÀÞ"))
    end)

    it("keeps the German sharp s and ÿ, the top of the Latin-1 range", function()
      assert.equals("weiß", Util.fold("WEIß"))
      assert.equals("ß", Util.fold("ß"))
      assert.equals("ÿ", Util.fold("ÿ"))
    end)

    it("passes already-lowercase Latin-1 through", function()
      assert.equals("ärger", Util.fold("ärger"))
    end)

    it("keeps the multiplication sign", function()
      assert.equals("×", Util.fold("×"))
    end)

    it("lowercases Cyrillic capitals, Ё included", function()
      assert.equals("жёлтый", Util.fold("ЖЁЛТЫЙ"))
      assert.equals("абвгдеёжзийклмнопрстуфхцчшщъыьэюя",
        Util.fold("АБВГДЕЁЖЗИЙКЛМНОПРСТУФХЦЧШЩЪЫЬЭЮЯ"))
    end)

    it("passes lowercase Cyrillic, ё included, through unchanged", function()
      local lower = "абвгдеёжзийклмнопрстуфхцчшщъыьэюя"
      assert.equals(lower, Util.fold(lower))
      assert.equals("ѐђѓєѕіїјљњћќѝўџ", Util.fold("ѐђѓєѕіїјљњћќѝўџ"))
    end)

    -- Ѐ (D0 80) to Џ (D0 8F) fold to ѐ (D1 90) to џ (D1 9F); А (D0 90) starts the
    -- next range.
    it("folds the Ѐ–Џ range, both ends included", function()
      assert.equals("ѐ", Util.fold("Ѐ"))
      assert.equals("џ", Util.fold("Џ"))
      assert.equals("ђѓєѕіїјљњћќѝў", Util.fold("ЂЃЄЅІЇЈЉЊЋЌЍЎ"))
      assert.equals("а", Util.fold("А"))
    end)

    it("keeps CJK text byte for byte", function()
      assert.equals("玩家", Util.fold("玩家"))
    end)

    it("is nil for a non-string", function()
      assert.is_nil(Util.fold(nil))
      assert.is_nil(Util.fold(42))
    end)
  end)

  describe("call", function()
    it("returns every result of the function", function()
      local a, b, c = Util.call(function(x, y) return x, y, x + y end, 1, 2)
      assert.same({ 1, 2, 3 }, { a, b, c })
    end)

    it("is nil for a non-function", function()
      assert.is_nil(Util.call(nil))
      assert.is_nil(Util.call("print"))
    end)

    it("accepts only a function, not a callable table", function()
      local callable = setmetatable({}, { __call = function() return "called" end })
      assert.is_nil(Util.call(callable))
    end)

    it("is nil when the function throws, without reporting the error", function()
      assert.is_nil(Util.call(function() error("boom") end))
      assert.same({}, env.errors)
    end)
  end)

  describe("method", function()
    it("calls obj:name with self and the arguments", function()
      local obj = { base = 10 }
      function obj:add(a, b) return self.base + a + b end
      assert.equals(13, Util.method(obj, "add", 1, 2))
    end)

    it("is nil for a missing method or a non-table", function()
      assert.is_nil(Util.method({}, "missing"))
      assert.is_nil(Util.method({ x = 1 }, "x"))
      assert.is_nil(Util.method("str", "len"))
      assert.is_nil(Util.method(nil, "x"))
    end)

    it("returns every result of the method", function()
      local obj = {}
      function obj:pair(a) return a, self == obj, nil end
      local r = { n = select("#", Util.method(obj, "pair", 7)), Util.method(obj, "pair", 7) }
      assert.equals(7, r[1])
      assert.is_true(r[2])
      assert.equals(3, r.n)
    end)

    it("accepts only a function as the method, not a callable table", function()
      local callable = setmetatable({}, { __call = function() return "called" end })
      assert.is_nil(Util.method({ run = callable }, "run"))
      assert.is_nil(Util.method({ run = "x" }, "run"))
    end)

    it("is nil when the method throws", function()
      assert.is_nil(Util.method({ bad = function() error("boom") end }, "bad"))
      assert.same({}, env.errors)
    end)

    it("is nil when the lookup itself throws", function()
      local obj = setmetatable({}, { __index = function() error("no access") end })
      assert.is_nil(Util.method(obj, "anything"))
      assert.same({}, env.errors)
    end)
  end)

  describe("rgb", function()
    local function bytes(r, g, b)
      return { math.floor(r * 255 + 0.5), math.floor(g * 255 + 0.5), math.floor(b * 255 + 0.5) }
    end

    it("converts six hex digits to three numbers from 0 to 1", function()
      assert.same({ 1, 1, 1 }, { Util.rgb("ffffff") })
      assert.same({ 0, 0, 0 }, { Util.rgb("000000") })
      assert.same({ 143, 135, 123 }, bytes(Util.rgb("8f877b")))
      assert.same({ 1, 0, 16 / 255 }, { Util.rgb("ff0010") })
    end)

    it("reads upper-case digits like lower-case ones", function()
      assert.same({ Util.rgb("ff6e5c") }, { Util.rgb("FF6E5C") })
    end)

    for _, bad in ipairs({ { "nil" }, { "42", 42 }, { "an empty string", "" }, { "three digits", "fff" },
      { "a leading #", "#ffffff" }, { "eight digits", "ffffff00" }, { "non-hex letters", "gggggg" },
      { "a leading space", " ffffff" }, { "a table", {} } }) do
      it("is nil, without raising, for " .. bad[1], function()
        local ok, r, g, b = pcall(Util.rgb, bad[2])
        assert.is_true(ok)
        assert.is_nil(r)
        assert.is_nil(g)
        assert.is_nil(b)
      end)
    end

    it("returns exactly three values", function()
      assert.equals(3, select("#", Util.rgb("123456")))
    end)
  end)
end)
