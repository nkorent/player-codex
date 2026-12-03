-- Format (Core/Format.lua): relative and compact dates, calendar dates, the details line,
-- class colours, the secondary text colours and truncation. Format is pure: Init injects
-- Guard.CanRead and the client's tables (spec/helpers/classes.lua fakes them as Blizzard
-- builds them), as TASK-005's Init will. The env's date formats in UTC, so every date
-- below is a UTC date; the day boundaries count elapsed seconds and need no time zone.
local addon = require("spec.helpers.addon")
local load_addon = require("spec.helpers.load_addon")
local secret = require("spec.helpers.secret")
local classes = require("spec.helpers.classes")
local design = require("spec.helpers.design")
local facts = dofile("spec/fixtures/blizzard/facts.lua")

local DAY = facts.SECONDS_PER_DAY -- Blizzard_SharedXML/TimeUtil.lua:8
local NOW = 1795953600 -- 2026-11-29 12:00:00 UTC
local NOV21 = 1795262400 -- 2026-11-21 12:00:00 UTC
local FULL = { level = 60, race = "Orc", class = "WARRIOR", guild = "Iron Horde" }
local ELLIPSIS = "\226\128\166"

local function byteTriple(r, g, b)
  return { math.floor(r * 255 + 0.5), math.floor(g * 255 + 0.5), math.floor(b * 255 + 0.5) }
end

local function with(base, extra)
  local t = {}
  for k, v in pairs(base) do t[k] = v end
  for k, v in pairs(extra) do t[k] = v end
  return t
end

describe("Format", function()
  local ns, env, calls, Format, Locale, COLORS, NAMES

  before_each(function()
    ns, env = addon.load({ "Locales/Locale.lua", "Core/Util.lua", "Core/Guard.lua", "Core/Format.lua" })
    calls = secret.install(env)
    Format, Locale = ns.Format, ns.Locale
    COLORS, NAMES = classes.raidClassColors(), classes.localizedNames()
  end)

  -- The wiring TASK-005's Init will do, with overrides.
  local function init(extra)
    local opts = { canRead = ns.Guard.CanRead, classColors = COLORS, classNames = NAMES, date = env.date }
    for k, v in pairs(extra or {}) do opts[k] = v end
    return Format.Init(opts)
  end

  local function white(...)
    assert.equals(3, select("#", ...))
    assert.same({ 1, 1, 1 }, { ... })
  end

  describe("Colors", function()
    it("has exactly the four secondary colours", function()
      local keys = {}
      for k in pairs(Format.Colors) do keys[#keys + 1] = k end
      table.sort(keys)
      assert.same({ "PlaceholderInk", "PreviewInk", "SourceInk", "WarmMuted" }, keys)
    end)

    for name, token in pairs({ SourceInk = "source-ink", WarmMuted = "muted-warm",
      PlaceholderInk = "placeholder-ink", PreviewInk = "preview-ink" }) do
      it(name .. " matches DESIGN.md's " .. token, function()
        local c = Format.Colors[name]
        for _, ch in ipairs({ "r", "g", "b" }) do
          assert.is_number(c[ch])
          assert.is_true(c[ch] >= 0 and c[ch] <= 1)
        end
        assert.same({ design.bytes(design.color(token)) }, byteTriple(c.r, c.g, c.b))
      end)
    end

    it("keeps Source Ink and Placeholder Ink distinct", function()
      local s, p = Format.Colors.SourceInk, Format.Colors.PlaceholderInk
      assert.are_not.same(byteTriple(s.r, s.g, s.b), byteTriple(p.r, p.g, p.b))
    end)
  end)

  describe("Init", function()
    it("accepts canRead alone, and the full wiring", function()
      assert.is_true(Format.Init({ canRead = ns.Guard.CanRead }))
      assert.is_true(init())
    end)

    for _, bad in ipairs({ { "nil" }, { "a string", "x" }, { "a number", 42 }, { "no canRead", {} },
      { "a canRead that is not a function", { canRead = "yes" } } }) do
      it("refuses " .. bad[1] .. " and then reads nothing", function()
        assert.is_false(Format.Init(bad[2]))
        assert.equals("", Format.Details(FULL))
        white(Format.ClassColor("WARRIOR"))
      end)
    end

    it("drops the previous configuration on a failed Init", function()
      assert.is_true(init())
      assert.equals("Level 60 Orc Warrior · <Iron Horde>", Format.Details(FULL))
      assert.is_false(Format.Init({}))
      assert.equals("", Format.Details(FULL))
      white(Format.ClassColor("WARRIOR"))
      assert.is_nil(Format.Date(NOV21, NOW))
    end)

    it("works unconfigured before any Init", function()
      assert.equals("", Format.Details(FULL))
      white(Format.ClassColor("WARRIOR"))
      assert.is_nil(Format.Date(NOV21, NOW))
      assert.equals("4 weeks ago", Format.RelativeDate(NOW - 30 * DAY, NOW))
      assert.equals("4w ago", Format.CompactAge(NOW - 30 * DAY, NOW))
      assert.same({ "abc", false }, { Format.Truncate("abc", 1, 5) })
    end)

    it("ignores class tables that are not tables", function()
      assert.is_true(init({ classColors = 42, classNames = true }))
      white(Format.ClassColor("WARRIOR"))
      assert.equals("", Format.Details({ class = "WARRIOR" }))
    end)

    it("ignores a date that is not a function", function()
      assert.is_true(init({ date = 42 }))
      assert.is_nil(Format.Date(NOV21, NOW))
      assert.equals("4 weeks ago", Format.RelativeDate(NOW - 30 * DAY, NOW))
    end)
  end)

  describe("RelativeDate", function()
    before_each(function() init() end)

    local ROWS = {
      { 0, "today" }, { 1, "today" }, { DAY - 1, "today" },
      { DAY, "1 day ago" }, { DAY + 1, "1 day ago" }, { 2 * DAY, "2 days ago" }, { 7 * DAY - 1, "6 days ago" },
      { 7 * DAY, "1 week ago" }, { 14 * DAY - 1, "1 week ago" }, { 14 * DAY, "2 weeks ago" },
      { 21 * DAY, "3 weeks ago" }, { 28 * DAY - 1, "3 weeks ago" },
      { 28 * DAY, "1 Nov" }, { 400 * DAY, "25 Oct 2025" },
    }
    for _, row in ipairs(ROWS) do
      it(("is %q at %d seconds"):format(row[2], row[1]), function()
        assert.equals(row[2], Format.RelativeDate(NOW - row[1], NOW))
      end)
    end

    for _, ahead in ipairs({ 1, 3600, 30 * DAY }) do
      it("is today for a time " .. ahead .. " seconds ahead of now", function()
        assert.equals("today", Format.RelativeDate(NOW + ahead, NOW))
      end)
    end

    it("counts Blizzard's day of 86400 seconds", function()
      assert.equals(86400, facts.SECONDS_PER_DAY)
      assert.equals("1 day ago", Format.RelativeDate(NOW - facts.SECONDS_PER_DAY, NOW))
      assert.equals("today", Format.RelativeDate(NOW - facts.SECONDS_PER_DAY + 1, NOW))
    end)

    for _, bad in ipairs({ { "nil" }, { "a string", "x" }, { "a table", {} }, { "NaN", 0 / 0 },
      { "infinity", math.huge }, { "minus infinity", -math.huge } }) do
      it("is nil for a timestamp that is " .. bad[1], function()
        local ok, v = pcall(Format.RelativeDate, bad[2], NOW)
        assert.is_true(ok)
        assert.is_nil(v)
      end)
    end

    for _, bad in ipairs({ { "nil" }, { "NaN", 0 / 0 }, { "infinity", math.huge },
      { "minus infinity", -math.huge } }) do
      it("is nil for a now that is " .. bad[1], function()
        local ok, v = pcall(Format.RelativeDate, NOW - DAY, bad[2])
        assert.is_true(ok)
        assert.is_nil(v)
      end)
    end

    it("is plural-aware", function()
      Locale._use("ruRU")
      Locale.register("ruRU", {
        ["%d days ago"] = { one = "%d день назад", few = "%d дня назад", many = "%d дней назад" },
        ["%d weeks ago"] = { one = "%d неделю назад", few = "%d недели назад", many = "%d недель назад" },
      })
      assert.equals("1 день назад", Format.RelativeDate(NOW - DAY, NOW))
      assert.equals("2 дня назад", Format.RelativeDate(NOW - 2 * DAY, NOW))
      assert.equals("5 дней назад", Format.RelativeDate(NOW - 5 * DAY, NOW))
      assert.equals("1 неделю назад", Format.RelativeDate(NOW - 7 * DAY, NOW))
      assert.equals("2 недели назад", Format.RelativeDate(NOW - 14 * DAY, NOW))
    end)

    it("localizes today", function()
      Locale._use("deDE")
      Locale.register("deDE", { today = "heute" })
      assert.equals("heute", Format.RelativeDate(NOW, NOW))
    end)

    local NO_DATE = {
      { "without a date function", { date = false } },
      { "with a date that throws", { date = function() error("boom") end } },
      { "with a date that returns nil", { date = function() return nil end } },
    }
    for _, case in ipairs(NO_DATE) do
      it("stays in weeks " .. case[1], function()
        if case[2].date == false then
          Format.Init({ canRead = ns.Guard.CanRead })
        else
          init(case[2])
        end
        assert.equals("4 weeks ago", Format.RelativeDate(NOW - 28 * DAY, NOW))
        assert.equals("57 weeks ago", Format.RelativeDate(NOW - 400 * DAY, NOW))
      end)
    end
  end)

  describe("CompactAge", function()
    before_each(function() init() end)

    local ROWS = {
      { 0, "today" }, { DAY - 1, "today" }, { DAY, "1d ago" }, { 7 * DAY - 1, "6d ago" },
      { 7 * DAY, "1w ago" }, { 28 * DAY - 1, "3w ago" }, { 28 * DAY, "1 Nov" }, { -3600, "today" },
    }
    for _, row in ipairs(ROWS) do
      it(("is %q at %d seconds"):format(row[2], row[1]), function()
        assert.equals(row[2], Format.CompactAge(NOW - row[1], NOW))
      end)
    end

    it("is nil for a timestamp that is not a number", function()
      assert.is_nil(Format.CompactAge(nil, NOW))
      assert.is_nil(Format.CompactAge("x", NOW))
    end)

    it("is plural-aware", function()
      Locale._use("ruRU")
      Locale.register("ruRU", {
        ["%dd ago"] = { one = "%d д-один", few = "%d д-несколько", many = "%d д-много" },
        ["%dw ago"] = { one = "%d н-один", few = "%d н-несколько", many = "%d н-много" },
      })
      assert.equals("1 д-один", Format.CompactAge(NOW - DAY, NOW))
      assert.equals("2 д-несколько", Format.CompactAge(NOW - 2 * DAY, NOW))
      assert.equals("5 д-много", Format.CompactAge(NOW - 5 * DAY, NOW))
      assert.equals("1 н-один", Format.CompactAge(NOW - 7 * DAY, NOW))
      assert.equals("2 н-несколько", Format.CompactAge(NOW - 14 * DAY, NOW))
    end)

    it("agrees with RelativeDate at every hour up to 40 days", function()
      for hours = 0, 40 * 24 do
        local ts = NOW - hours * 3600
        local long, short = Format.RelativeDate(ts, NOW), Format.CompactAge(ts, NOW)
        local msg = ("at %d hours: %q / %q"):format(hours, long, short)
        assert(((long == "today") == (short == "today")), msg)
        if hours >= 24 and hours < 28 * 24 then
          assert(long:match("^%d+") == short:match("^%d+"), msg)
        elseif hours >= 28 * 24 then
          assert(long == short, msg)
        end
      end
    end)

    it("localizes today", function()
      Locale._use("deDE")
      Locale.register("deDE", { today = "heute" })
      assert.equals("heute", Format.CompactAge(NOW, NOW))
    end)

    it("stays in weeks without a calendar date", function()
      Format.Init({ canRead = ns.Guard.CanRead })
      assert.equals("4w ago", Format.CompactAge(NOW - 30 * DAY, NOW))
    end)
  end)

  describe("Date", function()
    before_each(function() init() end)

    it("leaves out the year in now's year", function()
      assert.equals("21 Nov", Format.Date(NOV21, NOW))
    end)

    it("shows the year outside now's year, before and after it", function()
      assert.equals("31 Dec 2025", Format.Date(1767182400, NOW))
      assert.equals("29 Nov 2026", Format.Date(NOW, 1799150400)) -- now in 2027
      assert.equals("5 Jan 2027", Format.Date(1799150400, NOW)) -- ts in 2027
    end)

    local MONTHS = { "Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec" }
    local FIFTEENTHS = { 1768478400, 1771156800, 1773576000, 1776254400, 1778846400, 1781524800,
      1784116800, 1786795200, 1789473600, 1792065600, 1794744000, 1797336000 } -- 15th, 12:00 UTC, 2026
    for m, ts in ipairs(FIFTEENTHS) do
      it("names month " .. m .. " " .. MONTHS[m], function()
        assert.equals("15 " .. MONTHS[m], Format.Date(ts, NOW))
      end)
    end

    it("follows the injected calendar, not UTC (a client ahead of UTC)", function()
      -- a UTC+14 client: 2026-12-31 12:00 UTC is already 1 Jan 2027 there
      init({ date = function(_, t) return os.date("!*t", t + 14 * 3600) end })
      assert.equals("1 Jan 2027", Format.Date(1798718400, NOW))
      -- now is 1 Jan 2027 02:00 there, so a UTC afternoon of 31 Dec is in the other year
      assert.equals("31 Dec 2026", Format.Date(1798696800, 1798718400))
      assert.equals("1 Jan", Format.Date(1798718400, 1798718400 + 3600))
    end)

    it("shows the year when now is unknown", function()
      assert.equals("21 Nov 2026", Format.Date(NOV21))
      assert.equals("21 Nov 2026", Format.Date(NOV21, "x"))
    end)

    for _, bad in ipairs({ { "nil" }, { "NaN", 0 / 0 }, { "infinity", math.huge } }) do
      it("is nil for a timestamp that is " .. bad[1], function()
        local ok, v = pcall(Format.Date, bad[2], NOW)
        assert.is_true(ok)
        assert.is_nil(v)
      end)
    end

    for _, case in ipairs({
      { "throws", function() error("boom") end },
      { "returns nil", function() return nil end },
      { "returns a number", function() return 42 end },
      { "returns month 13", function() return { year = 2026, month = 13, day = 1 } end },
    }) do
      it("is nil when date " .. case[1], function()
        init({ date = case[2] })
        local ok, v = pcall(Format.Date, NOV21, NOW)
        assert.is_true(ok)
        assert.is_nil(v)
      end)
    end

    it("is localized and reorderable", function()
      Locale._use("deDE")
      Locale.register("deDE", {
        ["Nov@@short month name"] = "Nov.",
        ["%d %s@@a date: day and short month name"] = "%1$d. %2$s",
        ["%d %s %d@@a date: day, short month name and year"] = "%1$d. %2$s %3$d",
      })
      assert.equals("21. Nov.", Format.Date(NOV21, NOW))
      assert.equals("21. Nov. 2025", Format.Date(1763726400, NOW))
    end)
  end)

  describe("Escape", function()
    it("doubles every pipe, so Blizzard's escape sequences show as text", function()
      assert.equals("||cffff0000x||r", Format.Escape("|cffff0000x|r"))
      assert.equals("||TInterface\\Icons\\INV_Misc_Book_09:16||t", Format.Escape("|TInterface\\Icons\\INV_Misc_Book_09:16|t"))
      assert.equals("||Hitem:19019||h[Thunderfury]||h", Format.Escape("|Hitem:19019|h[Thunderfury]|h"))
      assert.equals("a||b||||c||", Format.Escape("a|b||c|"))
    end)

    it("leaves text without a pipe as it is", function()
      assert.equals("Тралл 玩家 …", Format.Escape("Тралл 玩家 …"))
      assert.equals("", Format.Escape(""))
    end)

    it("is nil for a non-string", function()
      for _, v in ipairs({ 42, true, {} }) do
        local ok, r = pcall(Format.Escape, v)
        assert.is_true(ok)
        assert.is_nil(r)
      end
      assert.is_nil(Format.Escape(nil))
    end)

    it("escapes what Truncate returned, after the cut", function()
      -- escaping first would count each pipe twice and could split a pair
      local cut = Format.Truncate("|cffff0000red|r and more words", 1, 12)
      assert.equals("|cffff0000r…", cut) -- 11 characters and the ellipsis
      assert.equals("||cffff0000r…", Format.Escape(cut))
    end)
  end)

  describe("Unescape", function()
    it("UE1 turns every doubled pipe back into one", function()
      assert.equals("|cffff0000x|r", Format.Unescape("||cffff0000x||r"))
      assert.equals("a|b||c|", Format.Unescape("a||b||||c||"))
      assert.equals("|", Format.Unescape("||"))
    end)

    it("UE2 keeps a single pipe and text without a pipe as they are", function()
      assert.equals("a|b", Format.Unescape("a|b"))
      assert.equals("||", Format.Unescape("|||"))
      assert.equals("Тралл 玩家 …", Format.Unescape("Тралл 玩家 …"))
      assert.equals("", Format.Unescape(""))
    end)

    it("UE3 undoes Escape for every string", function()
      for _, s in ipairs({ "", "|", "||", "|||", "a|b||c|", "|cffff0000red|r", "x", "|T:0|t |Hi|h" }) do
        assert.equals(s, Format.Unescape(Format.Escape(s)))
      end
    end)

    it("UE4 is nil for a non-string", function()
      for _, v in ipairs({ 42, true, {} }) do
        local ok, r = pcall(Format.Unescape, v)
        assert.is_true(ok)
        assert.is_nil(r)
      end
      assert.is_nil(Format.Unescape(nil))
    end)
  end)

  -- CW: a custom rating word as Store keeps it (MARK-009). The counts are UTF-8 characters,
  -- counted here independently of Format.
  describe("CleanWord (MARK-009)", function()
    local function letters(s) local n = 0; for _ in s:gmatch("[^\128-\191]") do n = n + 1 end; return n end

    it("CW1 removes control characters and trims the edges; leading spaces take no letter's place", function()
      assert.equals("abcdefghijkl", Format.CleanWord("   abcdefghijklm"))
      assert.equals("Ninja", Format.CleanWord("  Ninja\n "))
      assert.equals("Ninja", Format.CleanWord("Nin\0ja\127"))
      assert.equals("Ni nja", Format.CleanWord("\tNi\31 nja\r"))
      assert.equals("", Format.CleanWord(" \t\n "))
    end)

    it("CW2 keeps at most 12 UTF-8 letters, never cutting one, and trims a cut that ends in a space", function()
      assert.equals(12, Format.MAX_WORD)
      assert.equals(("ж"):rep(12), Format.CleanWord(("ж"):rep(13)))
      assert.equals(("界"):rep(12), Format.CleanWord(("界"):rep(20)))
      assert.equals(("a"):rep(12), Format.CleanWord(("a"):rep(12)))
      assert.equals("Ninja looter", Format.CleanWord("Ninja looter ok"))
      assert.equals("Ninjalooter", Format.CleanWord("Ninjalooter abc"))
      assert.equals(Format.MAX_WORD, letters(Format.CleanWord(("é"):rep(40))))
    end)

    it("CW3 gives \"\" for anything but a string", function()
      for _, v in ipairs({ 42, true, {}, function() end }) do assert.equals("", Format.CleanWord(v)) end
      assert.equals("", Format.CleanWord(nil))
    end)

    it("CW4 keeps pipes as typed (Marker escapes them when it shows the word)", function()
      assert.equals("|cffNinja", Format.CleanWord("|cffNinja"))
    end)

    it("CW5 keeps a 4-byte letter whole and counts it as one of the 12", function()
      local G = "\240\160\128\128" -- U+20000, a wide letter
      assert.equals(G:rep(12), Format.CleanWord(G:rep(13)))
      assert.equals(G:rep(12), Format.CleanWord(G:rep(12)))
      assert.equals("ab" .. G:rep(10), Format.CleanWord("ab" .. G:rep(40)))
      assert.equals(12, letters(Format.CleanWord(G:rep(40))))
    end)

    it("CW6 drops stray continuation bytes and dangling leads instead of keeping them (any byte string)", function()
      assert.equals("a", Format.CleanWord("a" .. ("\128"):rep(2 ^ 20))) -- not a megabyte
      assert.equals("abcdefghijkl", Format.CleanWord("abcdefghijkl" .. ("\191"):rep(2 ^ 20)))
      assert.equals("", Format.CleanWord(("\128"):rep(100)))
      assert.equals("abcdefghijk", Format.CleanWord("abcdefghijk\228")) -- a 3-byte lead with nothing after it
      assert.equals("x", Format.CleanWord("\228\184x")) -- cut short by a plain letter
      assert.equals("x", Format.CleanWord("\240\160\128x")) -- a 4-byte letter one byte short
      assert.equals("ab", Format.CleanWord("a\192\193\245\248\255b")) -- bytes no UTF-8 letter starts with
      assert.equals("ab", Format.CleanWord("a\192\128b")) -- an overlong 2-byte lead, and the byte after it
      assert.equals("ab", Format.CleanWord("a\245\128\128\128b")) -- a lead past U+10FFFF, and its tail
      assert.equals("ж", Format.CleanWord("\208\182\182")) -- the stray continuation after a whole letter
    end)

    it("CW9 keeps a whole letter at each edge of every byte range (nothing a player can type is lost)", function()
      local kept = {
        ["~ (126, the last printable ASCII)"] = "~",
        ["NBSP U+00A0 (lead 194, the first 2-byte lead)"] = "\194\160",
        ["inverted ? U+00BF (194 191)"] = "\194\191",
        ["e acute U+00E9 (lead 195)"] = "\195\169",
        ["y diaeresis U+00FF (195 191)"] = "\195\191",
        ["U+07FF (lead 223, the last 2-byte lead)"] = "\223\191",
        ["Thai ko kai U+0E01 (lead 224)"] = "\224\184\129",
        ["Devanagari a U+0905 (lead 224)"] = "\224\164\133",
        ["U+0800 (224 160 128, the first 3-byte letter)"] = "\224\160\128",
        ["CJK U+754C (lead 231)"] = "\231\149\140",
        ["fullwidth A U+FF21 (lead 239)"] = "\239\188\161",
        ["U+FFFF (lead 239, the last 3-byte letter)"] = "\239\191\191",
        ["U+10000 (lead 240, the first 4-byte letter)"] = "\240\144\128\128",
        ["U+20000 (lead 240)"] = "\240\160\128\128",
        ["U+10FFFF (lead 244, the last letter)"] = "\244\143\191\191",
      }
      assert.equals("a b", Format.CleanWord("a b")) -- 32, the first printable byte
      for what, letter in pairs(kept) do
        assert.equals(letter, Format.CleanWord(letter), what)
        assert.equals("a" .. letter .. "b", Format.CleanWord("a" .. letter .. "b"), what) -- and between others
        assert.equals(12, letters(Format.CleanWord(letter:rep(13))), what)
      end
    end)

    it("CW10 drops the byte before each range starts (31, 127, 128, 192, 193, 245) and keeps its neighbours", function()
      assert.equals("ab", Format.CleanWord("a\31b")) -- 31 goes, 32 stays (CW1, CW9)
      assert.equals("ab", Format.CleanWord("a\127b")) -- 127 goes, 126 stays (CW9)
      assert.equals("ab", Format.CleanWord("a\128b")) -- the first continuation byte, alone
      assert.equals("ab", Format.CleanWord("a\191b")) -- the last
      assert.equals("ab", Format.CleanWord("a\192b"))
      assert.equals("ab", Format.CleanWord("a\193b"))
      assert.equals("ab", Format.CleanWord("a\245b"))
      assert.equals("ab", Format.CleanWord("a\255b"))
    end)

    it("CW11 drops a lead whose next byte is not a continuation byte (127, 192, 255), and that byte too", function()
      assert.equals("ab", Format.CleanWord("a\228\127\128b")) -- DEL after a lead: no letter, DEL and the stray gone
      assert.equals("ab", Format.CleanWord("a\228\192\128b"))
      assert.equals("ab", Format.CleanWord("a\228\184\255b"))
      assert.equals("ab", Format.CleanWord("a\195\127b"))
      assert.equals("ab", Format.CleanWord("a\195\192b"))
      assert.equals("ab", Format.CleanWord("a\240\144\128\127b"))
      assert.equals("ab", Format.CleanWord("a\240\144\128\192b"))
    end)

    it("CW7 never returns more than 12 letters or 48 bytes, whatever the bytes", function()
      local all = {}
      for b = 0, 255 do all[#all + 1] = string.char(b) end
      local every = table.concat(all):rep(64)
      local runs = { every, ("\255"):rep(5000), "a" .. ("\128"):rep(5000), ("\128"):rep(5000) .. "a", ("\224\128"):rep(5000), ("\240\128\128"):rep(5000),
        ("\226\130\172"):rep(5000), ("\226\130"):rep(5000) .. "a", " " .. ("\128 "):rep(5000) .. "z" }
      for i, run in ipairs(runs) do
        local word = Format.CleanWord(run)
        assert.is_true(#word <= 4 * Format.MAX_WORD, i)
        assert.is_true(letters(word) <= Format.MAX_WORD, i)
        assert.equals(word, Format.CleanWord(word), i) -- already clean: it stays as it is
      end
    end)
  end)

  describe("Columns", function()
    it("CW8 counts one column a character and two a wide one, as Truncate does; 0 for a non-string", function()
      assert.equals(0, Format.Columns(""))
      assert.equals(3, Format.Columns("abc"))
      assert.equals(6, Format.Columns("é界ж界")) -- 1 + 2 + 1 + 2
      assert.equals(0, Format.Columns(nil))
      assert.equals(0, Format.Columns(42))
    end)
  end)

  describe("Details", function()
    before_each(function() init() end)

    it("shows a pipe in race, class or guild as text, never as an escape sequence", function()
      init({ classNames = { WARRIOR = "|cff00ff00Warrior|r" } })
      assert.equals("Level 60 ||cffff0000Orc||r ||cff00ff00Warrior||r · <||TInterface\\Icons\\INV_Misc_Book_09:16||t>",
        Format.Details(with(FULL, { race = "|cffff0000Orc|r", guild = "|TInterface\\Icons\\INV_Misc_Book_09:16|t" })))
    end)

    it("gives level, race, localized class and the guild, in order (acceptance)", function()
      local s = Format.Details(FULL)
      assert.equals("Level 60 Orc Warrior · <Iron Horde>", s)
      local a, b = s:find("60", 1, true), s:find("Orc", 1, true)
      local c, d = s:find("Warrior", 1, true), s:find("<Iron Horde>", 1, true)
      assert.is_true(a < b and b < c and c < d)
    end)

    -- every subset of FULL's four fields, with the expected text written out
    local SUBSETS = {
      { "nothing", {}, "" },
      { "level", { level = 60 }, "Level 60" },
      { "race", { race = "Orc" }, "Orc" },
      { "level, race", { level = 60, race = "Orc" }, "Level 60 Orc" },
      { "class", { class = "WARRIOR" }, "Warrior" },
      { "level, class", { level = 60, class = "WARRIOR" }, "Level 60 Warrior" },
      { "race, class", { race = "Orc", class = "WARRIOR" }, "Orc Warrior" },
      { "level, race, class", { level = 60, race = "Orc", class = "WARRIOR" }, "Level 60 Orc Warrior" },
      { "guild", { guild = "Iron Horde" }, "<Iron Horde>" },
      { "level, guild", { level = 60, guild = "Iron Horde" }, "Level 60 · <Iron Horde>" },
      { "race, guild", { race = "Orc", guild = "Iron Horde" }, "Orc · <Iron Horde>" },
      { "level, race, guild", { level = 60, race = "Orc", guild = "Iron Horde" }, "Level 60 Orc · <Iron Horde>" },
      { "class, guild", { class = "WARRIOR", guild = "Iron Horde" }, "Warrior · <Iron Horde>" },
      { "level, class, guild", { level = 60, class = "WARRIOR", guild = "Iron Horde" }, "Level 60 Warrior · <Iron Horde>" },
      { "race, class, guild", { race = "Orc", class = "WARRIOR", guild = "Iron Horde" }, "Orc Warrior · <Iron Horde>" },
      { "level, race, class, guild", FULL, "Level 60 Orc Warrior · <Iron Horde>" },
    }
    for _, case in ipairs(SUBSETS) do
      it(("with only {%s} reads %q"):format(case[1], case[3]), function()
        assert.equals(case[3], Format.Details(case[2]))
      end)
    end

    for _, bad in ipairs({ { "0", 0 }, { "-1 (UnitLevel's ??)", -1 }, { "1.5", 1.5 }, { 'the string "60"', "60" },
      { "NaN", 0 / 0 }, { "infinity", math.huge }, { "true", true }, { "a table", {} } }) do
      it("leaves out the level " .. bad[1], function()
        local ok, v = pcall(Format.Details, { level = bad[2], race = "Orc" })
        assert.is_true(ok)
        assert.equals("Orc", v)
      end)
    end

    it("shows the levels 1 and 80", function()
      assert.equals("Level 1 Orc", Format.Details({ level = 1, race = "Orc" }))
      assert.equals("Level 80 Orc", Format.Details({ level = 80, race = "Orc" }))
    end)

    for _, bad in ipairs({ { "empty", "" }, { "spaces", "   " }, { "a tab", "\t" }, { "a number", 42 },
      { "true", true }, { "a table", {} } }) do
      it("leaves out a race or guild that is " .. bad[1], function()
        local ok, v = pcall(Format.Details, with(FULL, { race = bad[2] }))
        assert.is_true(ok)
        assert.equals("Level 60 Warrior · <Iron Horde>", v)
        ok, v = pcall(Format.Details, with(FULL, { guild = bad[2] }))
        assert.is_true(ok)
        assert.equals("Level 60 Orc Warrior", v)
      end)
    end

    it("trims race and guild", function()
      assert.equals("Level 60 Orc Warrior · <Iron Horde>",
        Format.Details(with(FULL, { race = " Orc ", guild = "  Iron Horde " })))
    end)

    it("leaves out a class token the client does not name, never showing the token", function()
      assert.equals("Level 60 Orc · <Iron Horde>", Format.Details(with(FULL, { class = "JEDI" })))
      assert.equals("Level 60 Orc · <Iron Horde>", Format.Details(with(FULL, { class = "warrior" })))
    end)

    it("shows the client's localized class name", function()
      init({ classNames = { WARRIOR = "Krieger" } })
      assert.equals("Level 60 Orc Krieger · <Iron Horde>", Format.Details(FULL))
    end)

    it("leaves out the class without a names table, and a blank name", function()
      Format.Init({ canRead = ns.Guard.CanRead })
      local ok, v = pcall(Format.Details, FULL)
      assert.is_true(ok)
      assert.equals("Level 60 Orc · <Iron Horde>", v)
      init({ classNames = { BLANK = "  " } })
      assert.equals("Level 60 Orc · <Iron Horde>", Format.Details(with(FULL, { class = "BLANK" })))
    end)

    for _, bad in ipairs({ { "nil" }, { "a string", "x" }, { "a number", 42 } }) do
      it("is empty for a note that is " .. bad[1], function()
        local ok, v = pcall(Format.Details, bad[2])
        assert.is_true(ok)
        assert.equals("", v)
      end)
    end

    local SECRET = {
      { "level", "number", "Orc Warrior · <Iron Horde>" },
      { "race", "string", "Level 60 Warrior · <Iron Horde>" },
      { "class", "string", "Level 60 Orc · <Iron Horde>" },
      { "guild", "string", "Level 60 Orc Warrior" },
    }
    for _, case in ipairs(SECRET) do
      it("leaves out an unreadable " .. case[1] .. ", vetting it first", function()
        local s = secret.new(case[2])
        local ok, v = pcall(Format.Details, with(FULL, { [case[1]] = s }))
        assert.is_true(ok, tostring(v))
        assert.equals(case[3], v)
        assert.is_true(calls.vetted(s))
      end)
    end

    it("is empty when every field is unreadable", function()
      local note = { level = secret.new("number"), race = secret.new("string"), class = secret.new("string"),
        guild = secret.new("string") }
      local ok, v = pcall(Format.Details, note)
      assert.is_true(ok, tostring(v))
      assert.equals("", v)
    end)

    it("asks the injected canRead", function()
      init({ canRead = function(v) return v ~= "Orc" end })
      assert.equals("Level 60 Warrior · <Iron Horde>", Format.Details(FULL))
    end)

    it("localizes the level, positional placeholders included", function()
      Locale._use("deDE")
      Locale.register("deDE", { ["Level %d"] = "Stufe %d" })
      assert.equals("Stufe 60 Orc Warrior · <Iron Horde>", Format.Details(FULL))
      Locale._use("koKR")
      Locale.register("koKR", { ["Level %d"] = "%1$d 레벨" })
      assert.equals("60 레벨 Orc Warrior · <Iron Horde>", Format.Details(FULL))
    end)
  end)

  describe("ClassColor", function()
    before_each(function() init() end)

    for _, file in ipairs(classes.FILES) do
      it("gives " .. file .. " its RAID_CLASS_COLORS colour", function()
        assert.same({ design.bytes(design.color("class-" .. file:lower())) }, byteTriple(Format.ClassColor(file)))
      end)
    end

    it("reads the r, g, b fields, so a plain replacement table works", function()
      COLORS.MAGE = { r = 0.1, g = 0.2, b = 0.3 }
      assert.same({ 0.1, 0.2, 0.3 }, { Format.ClassColor("MAGE") })
    end)

    it("follows a later change to the injected table", function()
      COLORS.WARRIOR = { r = 0, g = 1, b = 0 }
      assert.same({ 0, 1, 0 }, { Format.ClassColor("WARRIOR") })
    end)

    for _, bad in ipairs({ { "JEDI", "JEDI" }, { "warrior", "warrior" }, { "nil" }, { "42", 42 }, { "a table", {} } }) do
      it("is white for the unknown class " .. bad[1], function()
        local ok = pcall(Format.ClassColor, bad[2])
        assert.is_true(ok)
        white(Format.ClassColor(bad[2]))
      end)
    end

    it("is white for an unreadable class, vetting it first", function()
      local s = secret.new("string")
      white(Format.ClassColor(s))
      assert.is_true(calls.vetted(s))
    end)

    it("is white without a colour table", function()
      Format.Init({ canRead = ns.Guard.CanRead })
      white(Format.ClassColor("WARRIOR"))
    end)

    local BAD = {
      { "a 0-255 channel", { r = 255, g = 0, b = 0 } },
      { "a non-number channel", { r = 0.5, g = "x", b = 0 } },
      { "a negative channel", { r = 0.5, g = 0.5, b = -0.1 } },
      { "a channel over 1", { r = 1.0001, g = 0, b = 0 } },
      { "a missing channel", { r = 0.5, g = 0.5 } },
      { "an entry that is not a table", true },
    }
    for _, case in ipairs(BAD) do
      it("is white for " .. case[1], function()
        COLORS.MAGE = case[2]
        white(Format.ClassColor("MAGE"))
      end)
    end

    it("accepts channels of exactly 0 and 1", function()
      COLORS.MAGE = { r = 0, g = 1, b = 0 }
      assert.same({ 0, 1, 0 }, { Format.ClassColor("MAGE") })
      local r = Format.ClassColor("ROGUE") -- fff468: red is 1
      assert.equals(1, r)
      assert.same({ 255, 244, 104 }, byteTriple(Format.ClassColor("ROGUE")))
    end)

    it("returns exactly three values", function()
      assert.equals(3, select("#", Format.ClassColor("DRUID")))
      assert.equals(3, select("#", Format.ClassColor("JEDI")))
    end)
  end)

  describe("Truncate", function()
    local CORPUS = {
      { "", 1, 5, "", false },
      { "abc", 1, 5, "abc", false },
      { "abcde", 1, 5, "abcde", false },
      { "abcdef", 1, 5, "abcd…", true },
      { "aaa bbb", 1, 7, "aaa bbb", false },
      { "aaa bbb", 1, 6, "aaa…", true },
      { "aaa bbb ccc", 2, 7, "aaa bbb ccc", false },
      { "aaa bbb ccc", 1, 7, "aaa bb…", true },
      { "aaa bbb ccc", 2, 3, "aaa bb…", true },
      { "one two three four five six seven eight", 2, 10, "one two three fou…", true },
      { "a b c d e f", 2, 3, "a b c…", true },
      { "a\nb\nc", 3, 5, "a\nb\nc", false },
      { "a\nb\nc", 2, 5, "a\nb…", true },
      { "a\nb\nc\n", 3, 5, "a\nb\nc", false },
      { "a\n\n\nb", 2, 5, "a\n…", true },
      { "abcd\nx", 1, 4, "abc…", true },
      { "a\n   bbbbbb cc", 2, 6, "a\n   bbbbb…", true },
      { "abcdefghij", 1, 4, "abc…", true },
      { "abcdefghij", 2, 4, "abcdefg…", true },
      { "abcdefghij", 3, 4, "abcdefghij", false },
      { "abcdefgh", 2, 4, "abcdefgh", false },
      { "xx abcdefghij", 2, 4, "xx abc…", true },
      { "ab", 1, 1, "…", true },
      { "   indented", 1, 11, "indented", false },
      { "end   ", 1, 3, "end", false },
      { "  \n\n  ", 1, 3, "", false },
      { "word  spaced", 1, 12, "word  spaced", false },
      { "word  spaced", 1, 11, "word…", true },
      { "aaaa bbbb", 2, 4, "aaaa bbbb", false },
      { "aaaa bbbb cccc", 2, 4, "aaaa bbb…", true },
      { "aaaa b", 1, 4, "aaa…", true },
      { "a    b c", 1, 6, "a…", true },
      { "ab   cd ef", 1, 5, "ab…", true },
      { "héllo wörld", 1, 11, "héllo wörld", false },
      { "héllo wörld", 1, 10, "héllo…", true },
      { "ÄÄÄÄÄÄ", 1, 4, "ÄÄÄ…", true },
      { "Тралл молотрок", 1, 8, "Тралл…", true },
      { "Тралл молотрок", 1, 14, "Тралл молотрок", false },
      -- TASK-020: widths are columns, an East Asian wide or fullwidth character takes two
      -- (UAX #11 W, F), so a CJK line is as long on screen as a Latin one
      { "玩家名字很长", 1, 8, "玩家名…", true },
      { "玩家名字很长", 1, 4, "玩…", true },
      { "玩家名字很长", 1, 12, "玩家名字很长", false },
      { "玩家名字很长呀", 2, 6, "玩家名字很…", true },
      { "ab玩家", 1, 5, "ab玩…", true },
      { "ab玩家", 1, 6, "ab玩家", false },
      { "a长长长长 bb", 2, 6, "a长长长长…", true }, -- a split line took 5 of its 6 columns
      { "玩家", 1, 1, "…", true },
      { "가나다라", 1, 6, "가나…", true },
      { "ＡＢＣ", 1, 4, "Ａ…", true },
      { "\240\160\128\128\240\160\128\128\240\160\128\128", 1, 4, "\240\160\128\128…", true }, -- U+20000
      -- characters whose continuation bytes include 0x80 or 0xBF: п is D0 BF, р is D1 80,
      -- 长 is E9 95 BF, – is E2 80 93 and … is E2 80 A6
      { "пппппппп", 1, 4, "ппп…", true },
      { "рррррррр", 1, 4, "ррр…", true },
      { "长长长长长长", 1, 8, "长长长…", true },
      { "––––––", 1, 3, "––…", true },
      { "a…b…c", 1, 4, "a…b…", true },
      { "a…b…c", 1, 5, "a…b…c", false },
      { "ппп ппп", 1, 7, "ппп ппп", false },
      { "ппп ппп", 1, 6, "ппп…", true },
      { "ррр ррр", 1, 7, "ррр ррр", false },
      { "ррр ррр", 1, 6, "ррр…", true },
      { "长长长 长长长", 1, 13, "长长长 长长长", false },
      { "长长长 长长长", 1, 12, "长长长…", true },
      { "长长长 长长长", 1, 6, "长长…", true },
      { "ab–cd–ef", 2, 4, "ab–cd–ef", false },
      { "ab–cd–ef", 1, 4, "ab–…", true },
      { "ппппп", 2, 3, "ппппп", false },
      { "ппппппп", 2, 3, "ппппп…", true },
      { "рр\nрр", 2, 2, "рр\nрр", false },
      { "ррр\nррр", 2, 3, "ррр\nррр", false },
    }
    for _, row in ipairs(CORPUS) do
      it(("cuts %q at %d lines of %d to %q"):format(row[1], row[2], row[3], row[4]), function()
        local text, cut = Format.Truncate(row[1], row[2], row[3])
        assert.equals(row[4], text)
        if row[5] then assert.is_true(cut) else assert.is_false(cut) end
      end)
    end

    -- TASK-020: each wide range's first and last character takes two columns, and the narrow
    -- characters just outside them one (UAX #11 edges: spec/helpers/wide.lua)
    it("counts two columns for each edge of every wide range, one just outside", function()
      local wide = require("spec.helpers.wide")
      for _, range in ipairs(wide.RANGES) do
        for _, cp in ipairs(range) do
          local c = wide.utf8(cp)
          assert.same({ c .. ELLIPSIS, true }, { Format.Truncate(c .. c, 1, 3) }, ("U+%X"):format(cp))
        end
      end
      for _, cp in ipairs(wide.NARROW) do
        local c = wide.utf8(cp)
        assert.same({ c .. c, false }, { Format.Truncate(c .. c, 1, 3) }, ("U+%X"):format(cp))
      end
    end)

    local BAD = {
      { "a nil text", nil, 2, 5 }, { "a number text", 42, 2, 5 }, { "a table text", {}, 2, 5 },
    }
    for _, v in ipairs({ { "0", 0 }, { "-1", -1 }, { "1.5", 1.5 }, { "NaN", 0 / 0 }, { "infinity", math.huge },
      { 'the string "2"', "2" }, { "nil" } }) do
      BAD[#BAD + 1] = { "maxLines " .. v[1], "abc", v[2], 5 }
      BAD[#BAD + 1] = { "width " .. v[1], "abc", 2, v[2] }
    end
    for _, case in ipairs(BAD) do
      it("is nil for " .. case[1], function()
        local ok, v, cut = pcall(Format.Truncate, case[2], case[3], case[4])
        assert.is_true(ok)
        assert.is_nil(v)
        assert.is_nil(cut)
      end)
    end

    local function lines(n)
      local t = {}
      for i = 1, n do t[i] = "line " .. i end
      return table.concat(t, "\n")
    end

    it("cuts a long comment to the line cap with an ellipsis (acceptance)", function()
      assert.same({ lines(8) .. ELLIPSIS, true }, { Format.Truncate(lines(20), 8, 40) }) -- CHAT-004
      assert.same({ "line 1\nline 2\nline 3\nline 4" .. ELLIPSIS, true }, { Format.Truncate(lines(20), 4, 40) })
    end)

    it("cuts wrapped prose to a text that then fits", function()
      local words = {}
      while #table.concat(words, " ") < 300 do
        for w in ("lorem ipsum dolor sit amet consectetur adipiscing elit"):gmatch("%S+") do words[#words + 1] = w end
      end
      local result, cut = Format.Truncate(table.concat(words, " "), 4, 44)
      assert.is_true(cut)
      assert.equals(ELLIPSIS, result:sub(-3))
      assert.same({ result, false }, { Format.Truncate(result, 4, 44) })
    end)

    -- An independent line counter written from the contract: each "\n" ends a line; per
    -- paragraph, a word with its leading gap goes on the line when it fits, else on a new
    -- line (the gap belongs to no line); a word longer than a line is split into lines of the
    -- characters that fit in `width` columns (at least one); a paragraph with no word is one
    -- empty line. Columns (TASK-020): the alphabet's wide "长" (U+957F) takes two, any other one.
    local function columns(s)
      local out = {}
      for c in s:gmatch("[^\128-\191][\128-\191]*") do out[#out + 1] = c == "\233\149\191" and 2 or 1 end
      return out
    end
    local function sum(t)
      local n = 0
      for _, v in ipairs(t) do n = n + v end
      return n
    end
    local function oracleLines(s, width)
      local total = 0
      for par in (s .. "\n"):gmatch("([^\n]*)\n") do
        local n, col = 1, 0
        for gap, word in par:gmatch("( *)([^ ]+)") do
          local g, cols = #gap, columns(word)
          local w = sum(cols)
          if col + g + w <= width then
            col = col + g + w
          else
            if col > 0 then n = n + 1 end
            while w > width do -- each line takes the characters that fit in width columns (at least one)
              local used, k = 0, 0
              while k < #cols and (k == 0 or used + cols[k + 1] <= width) do k = k + 1; used = used + cols[k] end
              for _ = 1, k do table.remove(cols, 1) end
              n, w = n + 1, w - used
            end
            col = w
          end
        end
        total = total + n
      end
      return total
    end
    local function trim(s) return (s:match("^%s*(.-)%s*$")) end

    it("holds its contract over 3000 generated inputs", function()
      local seed = 12345
      local function rand(n)
        seed = (seed * 1103515245 + 12345) % 2 ^ 31
        return seed % n
      end
      local ALPHABET = { "a", "b", "c", "é", "Ж", "п", "р", "长", "–", "…", " ", " ", "\n" }
      for i = 1, 3000 do
        local parts = {}
        for j = 1, rand(31) do parts[j] = ALPHABET[rand(#ALPHABET) + 1] end
        local text, maxLines, width = table.concat(parts), rand(4) + 1, rand(8) + 1
        local t = trim(text)
        local result, cut = Format.Truncate(text, maxLines, width)
        local where = ("input %d: Truncate(%q, %d, %d) = %q, %s"):format(i, text, maxLines, width,
          tostring(result), tostring(cut))
        assert(cut == (oracleLines(t, width) > maxLines), "P1 " .. where)
        if not cut then
          assert(result == t, "P2 " .. where)
        else
          assert(result:sub(-3) == ELLIPSIS, "P3 " .. where)
          local kept = result:sub(1, -4)
          assert(#kept < #t and t:sub(1, #kept) == kept, "P3 prefix " .. where)
          local nextByte = t:byte(#kept + 1)
          assert(not (nextByte >= 128 and nextByte < 192), "P3 split " .. where)
          assert(kept:sub(-1) ~= " ", "P3 space " .. where)
          local again, again_cut = Format.Truncate(result, maxLines, width)
          assert(again == result and again_cut == false, "P4 " .. where)
          assert(oracleLines(result, width) <= maxLines, "P4 lines " .. where)
        end
      end
    end)

    -- A long run of spaces must not cost quadratic time (a note is capped at 1000
    -- characters, but Truncate takes any string). 16000 spaces took 0.6 to 2.4 s with the
    -- pattern scans; linear scans take a few milliseconds, so 0.2 s is far from both.
    local RUN = string.rep(" ", 16000)
    local function seconds(fn)
      local from = os.clock()
      fn()
      return os.clock() - from
    end
    for _, case in ipairs({
      { "before a newline", "a" .. RUN .. "\nb", 5, 40, "a" .. RUN .. "\nb", false },
      { "inside a line that is cut after the run", "a" .. RUN .. "b c d", 1, 16003, "a" .. RUN .. "b…", true },
      { "between words, past the width", "a" .. RUN .. "b c", 1, 40, "a…", true },
      { "around the text", RUN .. "a b" .. RUN, 1, 40, "a b", false },
      { "alone", RUN, 1, 40, "", false },
    }) do
      it("handles a run of 16000 spaces " .. case[1] .. " in well under a second", function()
        local result, cut
        local took = seconds(function() result, cut = Format.Truncate(case[2], case[3], case[4]) end)
        assert.is_true(took < 0.2, ("took %.3f s"):format(took))
        assert.equals(case[5], result)
        assert.equals(case[6], cut)
      end)
    end

    it("returns exactly two values", function()
      assert.equals(2, select("#", Format.Truncate("abc", 1, 5)))
      assert.equals(2, select("#", Format.Truncate("abcdef", 1, 5)))
    end)
  end)

  -- The names of the locking restrictions as Guard.ActiveRestrictions lists them
  -- (TASK-014's status line, TASK-013's paused strip).
  describe("RestrictionName", function()
    it("names each locking restriction Guard lists", function()
      assert.equals("boss encounter", Format.RestrictionName("Encounter"))
      assert.equals("Mythic+ dungeon", Format.RestrictionName("ChallengeMode"))
      assert.equals("PvP match", Format.RestrictionName("PvPMatch"))
      assert.equals("restricted area", Format.RestrictionName("Map"))
      assert.equals("chat lockdown", Format.RestrictionName("Chat"))
    end)

    it("names nothing else, Combat included", function()
      for _, v in ipairs({ "Combat", "pvpmatch", "", 3 }) do
        assert.is_nil(Format.RestrictionName(v))
      end
      assert.is_nil(Format.RestrictionName(nil))
    end)

    it("translates at call time", function()
      Locale._use("deDE")
      Locale.register("deDE", { ["PvP match"] = "PvP-Match" })
      assert.equals("PvP-Match", Format.RestrictionName("PvPMatch"))
    end)
  end)

  describe("purity", function()
    it("loads and runs with no WoW global", function()
      local pns = addon.load({ "Locales/Locale.lua", "Core/Util.lua" })
      local strict = setmetatable({}, {
        __index = function(_, k)
          if addon.LUA_GLOBALS[k] then return _G[k] end
          error("reads global " .. tostring(k), 2)
        end,
        __newindex = function(_, k) error("writes global " .. tostring(k), 2) end,
      })
      load_addon(addon.ADDON_DIR, { "Core/Format.lua" }, strict, pns)
      local F = pns.Format
      local utcDate = function(_, t) return os.date("!*t", t) end
      assert.is_true(F.Init({ canRead = function() return true end, classColors = classes.raidClassColors(),
        classNames = classes.localizedNames(), date = utcDate }))
      assert.equals("3 weeks ago", F.RelativeDate(NOW - 21 * DAY, NOW))
      assert.equals("1 Nov", F.CompactAge(NOW - 28 * DAY, NOW))
      assert.equals("21 Nov", F.Date(NOV21, NOW))
      assert.equals("Level 60 Orc Warrior · <Iron Horde>", F.Details(FULL))
      assert.equals(1, (F.ClassColor("ROGUE")))
      assert.same({ "ab" .. ELLIPSIS, true }, { F.Truncate("abcdef", 1, 3) })
      assert.equals("PvP match", F.RestrictionName("PvPMatch"))
    end)
  end)
end)
