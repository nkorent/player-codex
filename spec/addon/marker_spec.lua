-- Marker (Core/Marker.lua, TASK-025; DR-015; MARK-001..017, MARK-024): what a rating looks like,
-- driven through the real Store as the settings panel will write it. Expected texts are written
-- out (spec/helpers/marker_style.lua, from DESIGN.md), never read from Icons or Marker.
local style = require("spec.helpers.marker_style")
local ui = require("spec.helpers.ui")

local STATUSES = { "positive", "neutral", "negative" }
local DEFAULT = { positive = "Good", neutral = "Neutral", negative = "Bad" }
local LABEL = { positive = "Positive", neutral = "Neutral", negative = "Negative" }

describe("Marker", function()
  local ns, env, M

  -- The whole TOC, logged in, with the store's M6 defaults (settings = nil: Migrate fills them).
  local function boot(settings)
    ns, env = ui.load({ db = { version = 1, client = "forever", notes = {}, settings = settings } })
    M = ns.Marker
  end
  before_each(function() boot() end)

  describe("MK-show the choices (MARK-001..005)", function()
    it("reads the defaults as icon on, word off, the default words", function()
      assert.is_true(M.ShowIcon())
      assert.is_false(M.ShowWord())
      assert.equals("default", M.WordSource())
      assert.equals(12, M.MAX_WORD)
      assert.is_true(rawequal(ns.Store.WORD_SOURCES, M.SOURCES))
      assert.equals(ns.Format.MAX_WORD, M.MAX_WORD)
      assert.equals("|cfe", M.SIGNATURE)
    end)

    it("reads each mode the store holds", function()
      for _, mode in ipairs(style.MODES) do
        style.set(ns, mode[2], mode[3])
        assert.equals(mode[2], M.ShowIcon(), mode[1])
        assert.equals(mode[3], M.ShowWord(), mode[1])
      end
    end)

    it("reads a store forced to both off as icon on, and one that is not loaded as icon only", function()
      env.PlayerCodexDB.settings.markerShowIcon = false -- past Store's refusal, as a hand-edited file
      assert.is_true(M.ShowIcon())
      assert.is_false(M.ShowWord())
      env.PlayerCodexDB.settings.markerShowWord = true
      env.PlayerCodexDB.settings.markerShowIcon = "yes" -- forced: only true shows the icon beside the word
      assert.is_false(M.ShowIcon())
      boot()
      ns.Store.Load(nil, {}) -- refused: nothing bound
      local unbound = ui.load({ login = false })
      assert.is_true(unbound.Marker.ShowIcon())
      assert.is_false(unbound.Marker.ShowWord())
      assert.equals("default", unbound.Marker.WordSource())
    end)

    it("reads a source other than custom as default", function()
      for _, v in ipairs({ "bogus", 5, "Custom" }) do
        env.PlayerCodexDB.settings.markerWordSource = v
        assert.equals("default", M.WordSource(), tostring(v))
      end
      env.PlayerCodexDB.settings.markerWordSource = "custom"
      assert.equals("custom", M.WordSource())
    end)
  end)

  describe("MK-words the rating word (MARK-006..008)", function()
    it("names the status labels while only the icon shows", function()
      for _, s in ipairs(STATUSES) do assert.equals(LABEL[s], M.Word(s)) end
      style.custom(ns, { negative = "Ninja" })
      assert.equals("Negative", M.Word("negative")) -- a custom word shows only with the word
    end)

    it("names Good, Neutral and Bad while the word shows with the default source, in both modes", function()
      for _, mode in ipairs({ style.MODES[2], style.MODES[3] }) do
        style.set(ns, mode[2], mode[3])
        for _, s in ipairs(STATUSES) do assert.equals(DEFAULT[s], M.Word(s), mode[1]) end
      end
    end)

    it("names the player's word with the custom source, and the default for an empty one", function()
      style.set(ns, false, true)
      style.custom(ns, { negative = "Ninja", positive = "Same", neutral = "Same" })
      assert.same({ "Same", "Same", "Ninja" }, { M.Word("positive"), M.Word("neutral"), M.Word("negative") })
      style.custom(ns, { negative = "Ninja" })
      assert.same({ "Good", "Neutral", "Ninja" }, { M.Word("positive"), M.Word("neutral"), M.Word("negative") })
    end)

    it("reads the rating word keys apart from the status labels, through L at call time", function()
      ns.Locale._use("deDE")
      ns.Locale.register("deDE", { ["Good@@rating word"] = "G", ["Neutral@@rating word"] = "N",
        ["Bad@@rating word"] = "B", Positive = "P", Neutral = "X", Negative = "M" })
      assert.same({ "P", "X", "M" }, { M.Word("positive"), M.Word("neutral"), M.Word("negative") })
      style.set(ns, true, true)
      assert.same({ "G", "N", "B" }, { M.Word("positive"), M.Word("neutral"), M.Word("negative") })
    end)

    it("has no word for anything that is not a status", function()
      style.set(ns, true, true)
      for _, v in ipairs({ "Positive", "", "unknown", 1, true }) do assert.is_nil(M.Word(v), tostring(v)) end
      assert.is_nil(M.Word(nil))
    end)
  end)

  describe("MK-blank a blank custom word (MARK-011)", function()
    it("shows the default word for spaces or control characters, saved or forced into the store", function()
      style.set(ns, false, true)
      for _, blank in ipairs({ "   ", "\t", "\n\0" }) do
        style.custom(ns, { neutral = blank })
        assert.equals("Neutral", M.Word("neutral"), ("%q"):format(blank))
        env.PlayerCodexDB.settings.markerWords.neutral = blank -- past Store's cleaning
        assert.equals("Neutral", M.Word("neutral"), ("%q forced"):format(blank))
        assert.equals(style.chatWord("neutral", "Neutral"), M.Chat("neutral"))
        assert.is_truthy(M.Chat("neutral"):find("Neutral|r ", 1, true))
      end
      env.PlayerCodexDB.settings.markerWords = "x" -- forced: not a table
      assert.equals("Neutral", M.Word("neutral"))
      env.PlayerCodexDB.settings.markerWords = { neutral = (" x"):rep(20) } -- forced: too long
      assert.equals("x x x x x x", M.Word("neutral"))
    end)
  end)

  describe("MK-chat the chat marker (MARK-015)", function()
    it("is exactly today's icon string with the defaults", function()
      for _, s in ipairs(STATUSES) do
        assert.equals(style.ICON[s], M.Chat(s))
        assert.equals(ns.Icons.ChatString(s), M.Chat(s))
      end
    end)

    it("is the coloured word and a space with the word only, the icon then the word with both", function()
      style.set(ns, false, true)
      assert.equals("|cfeff6e5cBad|r ", M.Chat("negative"))
      for _, s in ipairs(STATUSES) do assert.equals(style.chatWord(s, DEFAULT[s]), M.Chat(s)) end
      style.set(ns, true, true)
      assert.equals("|TInterface\\AddOns\\PlayerCodex\\Media\\Status-Negative:0|t|cfeff6e5cBad|r ", M.Chat("negative"))
      for _, s in ipairs(STATUSES) do assert.equals(style.ICON[s] .. style.chatWord(s, DEFAULT[s]), M.Chat(s)) end
    end)

    it("uses DESIGN.md's lifted hues (status-*-text)", function()
      style.set(ns, false, true)
      for _, s in ipairs(STATUSES) do
        assert.equals(style.HEX[s], M.Chat(s):sub(5, 10))
        assert.same(style.BYTES[s], style.bytes(ns.Icons.TextColor(s))) -- the same hue the slots use
      end
    end)

    it("is nil, never \"\", for anything that is not a status", function()
      for _, mode in ipairs(style.MODES) do
        style.set(ns, mode[2], mode[3])
        for _, v in ipairs({ "Positive", "", 1 }) do assert.is_nil(M.Chat(v)) end
        assert.is_nil(M.Chat(nil))
      end
    end)

    it("follows a change on the next call (MARK-024)", function()
      assert.equals(style.ICON.positive, M.Chat("positive"))
      style.set(ns, false, true)
      assert.equals(style.chatWord("positive", "Good"), M.Chat("positive"))
      style.custom(ns, { positive = "Hero" })
      assert.equals(style.chatWord("positive", "Hero"), M.Chat("positive"))
    end)
  end)

  describe("MK-escape every custom word shown with its pipes doubled (MARK-012)", function()
    it("doubles each | in Chat and TooltipLabel and returns Word plain", function()
      style.set(ns, false, true)
      style.custom(ns, { negative = "|cffNinja", positive = "|Hx|h|T1|t" })
      assert.equals("|cfeff6e5c||cffNinja|r ", M.Chat("negative"))
      assert.equals(style.chatWord("positive", "||Hx||h||T1||t"), M.Chat("positive"))
      assert.equals("||cffNinja", M.TooltipLabel("negative"))
      assert.equals("|cffNinja", M.Word("negative"))
    end)
  end)

  describe("MK-decorated the idempotency test (MARK-017)", function()
    it("finds its own marker in every mode, for every status, and nothing in a plain or coloured name", function()
      for _, mode in ipairs(style.MODES) do
        style.set(ns, mode[2], mode[3])
        for _, s in ipairs(STATUSES) do
          assert.is_true(M.IsDecorated(M.Chat(s) .. "Thrall"), mode[1] .. " " .. s)
          assert.is_true(M.IsDecorated("|cffc79c6e" .. M.Chat(s) .. "Thrall|r"), mode[1] .. " " .. s .. " wrapped")
        end
      end
      for _, v in ipairs({ "|cffc79c6eThrall|r", "Thrall", "", "|cFFc79c6eThrall|r", "|TInterface\\Icons\\X:0|t Thrall" }) do
        assert.is_false(M.IsDecorated(v), v)
      end
      assert.is_false(M.IsDecorated(nil))
      assert.is_false(M.IsDecorated(42))
    end)

    it("uses plain finds: a pattern character in the text is no wildcard", function()
      assert.is_false(M.IsDecorated("|c.e"))
      assert.is_false(M.IsDecorated("Interface\\AddOns\\PlayerCodex\\Media\\StatusX"))
    end)
  end)

  describe("NamePrefix and TooltipLabel (MARK-018, MARK-019)", function()
    it("give the 13-unit icon and a space while it shows, and the escaped word after it", function()
      for _, mode in ipairs(style.MODES) do
        style.set(ns, mode[2], mode[3])
        for _, s in ipairs(STATUSES) do
          local prefix = mode[2] and style.ICON13[s] or ""
          local word = mode[3] and DEFAULT[s] or LABEL[s]
          assert.equals(prefix, M.NamePrefix(s), mode[1])
          assert.equals(prefix .. word, M.TooltipLabel(s), mode[1])
        end
      end
    end)

    it("TooltipLabel cuts the word to the columns given, then escapes it", function()
      style.set(ns, true, true)
      style.custom(ns, { negative = "|cffNinja", positive = ("\231\149\140"):rep(12) })
      assert.equals(style.ICON13.negative .. "||cff\226\128\166", M.TooltipLabel("negative", 5))
      assert.equals(style.ICON13.negative .. "||cffNinja", M.TooltipLabel("negative", 9))
      assert.equals(style.ICON13.positive .. ("\231\149\140"):rep(10) .. "\226\128\166", M.TooltipLabel("positive", 21))
      assert.equals(style.ICON13.positive .. ("\231\149\140"):rep(12), M.TooltipLabel("positive"))
    end)

    it("give \"\" and nil for anything that is not a status", function()
      assert.equals("", M.NamePrefix("x"))
      assert.equals("", M.NamePrefix(nil))
      assert.is_nil(M.TooltipLabel("x"))
    end)
  end)
end)
