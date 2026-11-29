-- Icons (Core/Icons.lua): the status texture paths and strings, the size whitelist and the
-- two status hues (DESIGN.md: Shape-First, Flat Icon, Two-Tone Status). Colours and sizes
-- are compared with DESIGN.md itself (spec/helpers/design.lua).
local addon = require("spec.helpers.addon")
local load_addon = require("spec.helpers.load_addon")
local design = require("spec.helpers.design")

local STATUSES = { "positive", "neutral", "negative" }
local FILE = { positive = "Positive", neutral = "Neutral", negative = "Negative" }

local function bytes(r, g, b)
  return { math.floor(r * 255 + 0.5), math.floor(g * 255 + 0.5), math.floor(b * 255 + 0.5) }
end

-- WCAG relative luminance of an "rrggbb" triple given as 0-1 numbers.
local function luminance(r, g, b)
  local function lin(c) return c <= 0.03928 and c / 12.92 or ((c + 0.055) / 1.055) ^ 2.4 end
  return 0.2126 * lin(r) + 0.7152 * lin(g) + 0.0722 * lin(b)
end

describe("Icons", function()
  local Icons
  before_each(function()
    Icons = addon.load({ "Core/Util.lua", "Core/Icons.lua" }).Icons
  end)

  describe("paths", function()
    it("MARKER is the shared path prefix of chat-decoration.md", function()
      assert.equals("Interface\\AddOns\\PlayerCodex\\Media\\Status-", Icons.MARKER)
    end)

    for _, s in ipairs(STATUSES) do
      it("the " .. s .. " status has its icon path, starting with MARKER", function()
        assert.equals(Icons.MARKER .. FILE[s], Icons.Path(s))
        assert.equals(1, Icons.Path(s):find(Icons.MARKER, 1, true))
      end)
    end

    it("LOGO is the codex logo and does not hold MARKER", function()
      assert.equals("Interface\\AddOns\\PlayerCodex\\Media\\Logo", Icons.LOGO)
      assert.is_nil(Icons.LOGO:find(Icons.MARKER, 1, true))
    end)

    for _, bad in ipairs({ { "a capitalised status", "Positive" }, { "an empty string", "" }, { "nil" },
      { "a number", 1 }, { "a table", {} }, { "a status with a trailing space", "neutral " } }) do
      it("Path is nil for " .. bad[1], function()
        assert.is_nil(Icons.Path(bad[2]))
      end)
    end

    it("STATUSES lists the three in display order", function()
      assert.same({ "positive", "neutral", "negative" }, Icons.STATUSES)
    end)
  end)

  describe("SIZES", function()
    it("are the six sizes", function()
      assert.same({ window = 28, empty = 22, filter = 18, row = 16, tooltip = 13, chat = 0 }, Icons.SIZES)
    end)

    it("match DESIGN.md's Status Icon Button sizes", function()
      local line = design.text():match("\n%- %*%*Sizes:%*%*([^\n]+)")
      assert.is_string(line)
      local function n(pattern) return tonumber(line:match(pattern)) end
      assert.equals(n("(%d+) in the note window"), Icons.SIZES.window)
      assert.equals(n("(%d+) in the empty state"), Icons.SIZES.empty)
      assert.equals(n("(%d+) for list filters"), Icons.SIZES.filter)
      assert.equals(n("(%d+) on list rows"), Icons.SIZES.row)
      assert.equals(n("(%d+) in tooltips and menus"), Icons.SIZES.tooltip)
      assert.equals(n(":(%d+)|t`"), Icons.SIZES.chat)
    end)
  end)

  describe("Texture", function()
    for _, s in ipairs(STATUSES) do
      for _, size in ipairs({ 28, 22, 18, 16, 13, 0 }) do
        it(("is |T<path>:%d|t for %s"):format(size, s), function()
          assert.equals("|T" .. Icons.Path(s) .. ":" .. size .. "|t", Icons.Texture(s, size))
        end)
      end
    end

    -- CreateSimpleTextureMarkup (Blizzard_SharedXMLBase/TextureUtil.lua:279-286) writes
    -- the path, then the height: "|T%s:%d:%d:%d:%d|t" with height first.
    it("follows Blizzard's texture-escape order: path, then height", function()
      for _, s in ipairs(STATUSES) do
        for name, size in pairs(Icons.SIZES) do
          local where = ("%s at %s (%d)"):format(s, name, size)
          local path, height = Icons.Texture(s, size):match("^|T(.-):(%d+)|t$")
          assert.equals(Icons.Path(s), path, where)
          assert.equals(tostring(size), height, where)
        end
      end
    end)

    for _, bad in ipairs({ { "12 (the chat font height is 0, not 12)", 12 }, { "14", 14 }, { "27", 27 },
      { "29", 29 }, { "1", 1 }, { "-13", -13 }, { "64", 64 }, { "13.5", 13.5 }, { 'the string "13"', "13" },
      { 'the name "tooltip"', "tooltip" }, { "nil" }, { "NaN", 0 / 0 }, { "infinity", math.huge },
      { "true", true } }) do
      it("refuses the size " .. bad[1], function()
        local ok, v = pcall(Icons.Texture, "positive", bad[2])
        assert.is_true(ok)
        assert.is_nil(v)
      end)
    end

    for _, bad in ipairs({ { "bogus", "bogus" }, { "nil" }, { "Positive", "Positive" } }) do
      it("is nil for the unknown status " .. bad[1] .. " at a valid size", function()
        local ok, v = pcall(Icons.Texture, bad[2], 13)
        assert.is_true(ok)
        assert.is_nil(v)
      end)
    end
  end)

  describe("ChatString", function()
    for _, s in ipairs(STATUSES) do
      it("is the texture escape of " .. s .. " at the chat font's height 0", function()
        assert.equals("|T" .. Icons.Path(s) .. ":0|t", Icons.ChatString(s))
      end)
    end

    it("differs per status", function()
      local a, b, c = Icons.ChatString("positive"), Icons.ChatString("neutral"), Icons.ChatString("negative")
      assert.are_not.equal(a, b)
      assert.are_not.equal(b, c)
      assert.are_not.equal(a, c)
    end)

    it("is nil for an unknown status", function()
      assert.is_nil(Icons.ChatString("bogus"))
      assert.is_nil(Icons.ChatString(nil))
    end)

    it("lets ChatDecor tell a decorated name with a plain find (COMPAT-003)", function()
      assert.is_not_nil((Icons.ChatString("negative") .. "Thrall"):find(Icons.MARKER, 1, true))
      assert.is_nil(("Thrall"):find(Icons.MARKER, 1, true))
      assert.is_nil(("|T" .. Icons.LOGO .. ":0|tThrall"):find(Icons.MARKER, 1, true))
    end)
  end)

  describe("colours (Two-Tone Status)", function()
    for _, s in ipairs(STATUSES) do
      it("TextColor of " .. s .. " is DESIGN.md's lifted hue", function()
        assert.same({ design.bytes(design.color("status-" .. s .. "-text")) }, bytes(Icons.TextColor(s)))
      end)

      it("FillColor of " .. s .. " is DESIGN.md's icon fill hue", function()
        assert.same({ design.bytes(design.color("status-" .. s)) }, bytes(Icons.FillColor(s)))
      end)

      it("the text hue of " .. s .. " is never its fill hue, and is lighter", function()
        assert.are_not.same(bytes(Icons.FillColor(s)), bytes(Icons.TextColor(s)))
        assert.is_true(luminance(Icons.TextColor(s)) > luminance(Icons.FillColor(s)))
      end)
    end

    it("TextColor of negative is #ff6e5c, not the fill #dc3b2c (acceptance)", function()
      assert.same({ 0xff, 0x6e, 0x5c }, bytes(Icons.TextColor("negative")))
      assert.are_not.same({ 0xdc, 0x3b, 0x2c }, bytes(Icons.TextColor("negative")))
      assert.same({ 0xdc, 0x3b, 0x2c }, bytes(Icons.FillColor("negative")))
    end)

    for _, bad in ipairs({ { "bogus", "bogus" }, { "nil" }, { "Negative", "Negative" } }) do
      it("both are nil, without raising, for " .. bad[1], function()
        local ok, v = pcall(Icons.TextColor, bad[2])
        assert.is_true(ok)
        assert.is_nil(v)
        ok, v = pcall(Icons.FillColor, bad[2])
        assert.is_true(ok)
        assert.is_nil(v)
      end)
    end

    it("both are three numbers for a known status", function()
      assert.equals(3, select("#", Icons.TextColor("neutral")))
      assert.equals(3, select("#", Icons.FillColor("neutral")))
    end)
  end)

  describe("purity", function()
    it("loads and runs with no WoW global", function()
      local ns = addon.load({ "Core/Util.lua" })
      local strict = setmetatable({}, {
        __index = function(_, k)
          if addon.LUA_GLOBALS[k] then return _G[k] end
          error("reads global " .. tostring(k), 2)
        end,
        __newindex = function(_, k) error("writes global " .. tostring(k), 2) end,
      })
      load_addon(addon.ADDON_DIR, { "Core/Icons.lua" }, strict, ns)
      local I = ns.Icons
      for _, s in ipairs({ "positive", "neutral", "negative" }) do
        assert.is_string(I.Path(s), s)
        assert.equals("|T" .. I.Path(s) .. ":16|t", I.Texture(s, I.SIZES.row), s)
        assert.is_nil(I.Texture(s, 12), s)
        assert.equals("|T" .. I.Path(s) .. ":0|t", I.ChatString(s), s)
        assert.equals(3, select("#", I.TextColor(s)), s)
        assert.equals(3, select("#", I.FillColor(s)), s)
      end
      assert.is_nil(I.Path("bogus"))
      assert.is_nil(I.Texture("bogus", I.SIZES.row))
      assert.is_nil(I.ChatString("bogus"))
      assert.is_nil(I.TextColor("bogus"))
      assert.is_nil(I.FillColor("bogus"))
      assert.equals("|T" .. I.MARKER .. "Neutral:16|t", I.Texture("neutral", 16))
    end)
  end)
end)
