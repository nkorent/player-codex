-- TASK-020 (LOC-006): the fake client's text model, its anchor resolver, the pseudo-locales
-- and the layout checks. Fidelity specs: each pins a modelled fact or rule with an exact value
-- (spec/helpers/text.lua names where each fact comes from).
local ui = require("spec.helpers.ui")
local text = require("spec.helpers.text")
local pseudo = require("spec.helpers.pseudo")
local layout = require("spec.helpers.layout")

local K = assert(loadfile("tools/locale-keys.lua"))("--lib")
local function near(expected, actual, what) assert.is_true(math.abs(expected - actual) < 1e-6, ("%s: %s, expected %s"):format(what or "value", tostring(actual), tostring(expected))) end

local function nearList(expected, actual)
  assert.equals(#expected, #actual, "line count")
  for i, v in ipairs(expected) do near(v, actual[i], "line " .. i) end
end

local function rect(fake, w)
  return { fake.rect(w) }
end

local function nearRect(expected, actual)
  for i = 1, 4 do near(expected[i], actual[i], ({ "left", "bottom", "right", "top" })[i]) end
end

describe("text model", function()
  -- Fonts.xml (Blizzard_Fonts_Shared/Shared): each font object's height for the client's
  -- alphabet (koKR korean, zhCN simplifiedchinese, zhTW traditionalchinese, ruRU russian).
  it("TX1 gives each font object the height Fonts.xml sets for the client's alphabet", function()
    local LOCALES = { "enUS", "ruRU", "koKR", "zhCN", "zhTW" }
    local HEIGHTS = {
      GameFontHighlightSmall = { 10, 10, 11, 15, 15 },
      GameFontNormal = { 12, 12, 12, 15, 15 },
      GameTooltipText = { 12, 12, 13, 13, 13 },
      GameTooltipHeaderText = { 14, 14, 12, 16, 16 },
      GameFontNormalLarge = { 16, 16, 14, 17, 17 },
      GameFontHighlightHuge = { 20, 20, 20, 20, 20 },
      ChatFontNormal = { 14, 14, 13, 14, 14 }, -- NumberFont_Shadow_Med (Mainline/Fonts.xml:775-810)
    }
    for font, heights in pairs(HEIGHTS) do
      for i, l in ipairs(LOCALES) do assert.equals(heights[i], text.size(font, l), font .. " " .. l) end
    end
    assert.equals(10, text.size("GameFontNormalSmall", "deDE"))
    assert.equals(14, text.size("GameFontHighlightMedium", "zhCN"))
    assert.has_error(function() text.size("NoSuchFont", "enUS") end)
  end)

  it("TX2 advances a wide character (UAX #11 W, F) by the font height and any other by 0.55 of it", function()
    near(39.6, text.width("Delete", 12))
    near(30, text.width("\229\136\160\233\153\164", 15)) -- 删除
    near(15.5, text.width("a\229\173\151", 10)) -- a字
    near(10, text.width("\234\176\128", 10)) -- 가 U+AC00
    near(10, text.width("\239\188\161", 10)) -- Ａ U+FF21
    near(10, text.width("\240\160\128\128", 10)) -- U+20000, 4 bytes
    near(5.5, text.width("\208\150", 10)) -- Ж
    local wide = require("spec.helpers.wide")
    for _, range in ipairs(wide.RANGES) do
      for _, cp in ipairs(range) do
        assert.is_true(text.isWide(cp), ("U+%X"):format(cp))
        near(10, text.width(wide.utf8(cp), 10), ("U+%X"):format(cp))
      end
    end
    for _, cp in ipairs(wide.NARROW) do
      assert.is_false(text.isWide(cp), ("U+%X"):format(cp))
      near(5.5, text.width(wide.utf8(cp), 10), ("U+%X"):format(cp))
    end
    assert.is_false(text.isWide(0x0416))
  end)

  it("TX3 draws escape sequences as the client does", function()
    near(16.5, text.width("|cffff0000Red|r", 10))
    near(5.5, text.width("||", 10))
    near(24, text.width("|Tx:13|t x", 10))
    near(10, text.width("|Tx:0|t", 10))
    near(24, text.width("|Tx:12:24|t", 10))
    near(44, text.width("|Hplayer:x|h[Thrall]|h", 10))
  end)

  it("TX4 wraps at spaces and between wide characters, and cuts a word wider than the line", function()
    nearList({ 16.5, 16.5 }, text.lines("aaa bbb", 10, 20))
    nearList({ 20, 20, 10 }, text.lines(("\229\173\151"):rep(5), 10, 25))
    nearList({ 5.5, 11 }, text.lines("a\nbb", 10, nil, false))
    nearList({ 5.5, 11 }, text.lines("a|nbb", 10, nil, false))
    nearList({ 22, 22, 11 }, text.lines("aaaaaaaaaa", 10, 22))
    nearList({ 38.5 }, text.lines("aaa bbb", 10, 20, false))
    -- a width from anchors (right - left) may miss the measured width in the last bits
    nearList({ 59.4 }, text.lines("Importooo", 12, (631.5 + text.width("Importooo", 12)) - 631.5))
    nearList({ 22, 11 }, text.lines("aaaaaa", 10, 22 - 1e-9))
    assert.has_error(function() text.lines("x", 10, 0) end)
    assert.has_error(function() text.lines("x", 10, -1) end)
  end)

  it("TX5 unbreakable: the widest run wrapping cannot split, a word between spaces or one wide character", function()
    near(16.5, text.unbreakable("aa bbb c", 10)) -- "bbb": three letters of 5.5
    near(22, text.unbreakable("aaaa bb", 10))
    near(11, text.unbreakable("a bb", 10))
    near(10, text.unbreakable("a\227\129\130a", 10)) -- a wide character is its own run: "a", wide, "a"
    near(5.5, text.unbreakable("a\nb", 10)) -- a newline ends a word
    near(11, text.unbreakable("|cffffd100ab|r c", 10)) -- escapes draw nothing
    near(0, text.unbreakable("", 10))
    near(0, text.unbreakable(nil, 10))
  end)
end)

describe("FontString measures", function()
  local function fontString(locale, s)
    local _, env, fake = ui.load({ files = {}, locale = locale })
    local fs = env.UIParent:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    fs:SetText(s)
    return fs, fake, env
  end

  it("FS1 measures in the font height of the profile's locale", function()
    local zh = fontString("zhCN", "AB")
    near(16.5, zh:GetStringWidth())
    assert.equals(15, zh:GetLineHeight())
    local en, fake, env = fontString(nil, "AB")
    near(11, en:GetStringWidth())
    assert.equals(10, en:GetLineHeight())
    assert.equals("enUS", fake.locale)
    assert.equals("enUS", env.GetLocale())
    local _, _, zfake = ui.load({ files = {}, locale = "zhCN" })
    assert.equals("zhCN", zfake.locale)
    assert.equals("zhCN", zfake.global("GetLocale")())
  end)

  it("FS2 wraps the immediate measures at the SetWidth width only", function()
    local fs = fontString(nil, "aaa bbb ccc")
    fs:SetWidth(30)
    assert.equals(3, fs:GetNumLines())
    near(30, fs:GetStringHeight())
    assert.is_false(fs:IsTruncated())
    fs:SetMaxLines(2)
    assert.equals(2, fs:GetMaxLines())
    assert.equals(2, fs:GetNumLines())
    assert.is_true(fs:IsTruncated())
    near(20, fs:GetStringHeight())
    fs:SetSpacing(2)
    assert.equals(2, fs:GetSpacing())
    near(22, fs:GetStringHeight())

    local nowrap = fontString(nil, "aaa bbb ccc")
    nowrap:SetWidth(30)
    nowrap:SetWordWrap(false)
    assert.is_false(nowrap:CanWordWrap())
    assert.equals(1, nowrap:GetNumLines())
    assert.is_true(nowrap:IsTruncated())

    local tall = fontString(nil, "aaa bbb ccc")
    tall:SetWidth(30)
    tall:SetHeight(15)
    assert.equals(1, tall:GetNumLines())
    assert.is_true(tall:IsTruncated())

    local empty = fontString(nil, "")
    empty:SetWidth(30)
    assert.equals(0, empty:GetNumLines())
    assert.equals(0, empty:GetStringHeight())

    -- an anchored width is laid out on the next frame (plan D6): the immediate measures do
    -- not wrap at it, the drawn layout does
    local anchored, fake, env = fontString(nil, "aaa bbb ccc")
    anchored:SetPoint("TOPLEFT", env.UIParent, "TOPLEFT", 0, 0)
    anchored:SetPoint("TOPRIGHT", env.UIParent, "TOPLEFT", 30, 0)
    assert.equals(1, anchored:GetNumLines())
    near(10, anchored:GetStringHeight())
    assert.equals(3, fake.textLayout(anchored).lines)
    near(30, fake.textLayout(anchored).height)
  end)
end)

describe("fake.rect", function()
  local function client()
    local _, env, fake = ui.load({ files = {} })
    return fake, env
  end

  it("RC1 places a sized frame at its point", function()
    local fake, env = client()
    local f = fake.newFrame("Frame", nil, env.UIParent)
    f:SetSize(100, 50)
    f:SetPoint("TOPLEFT", 10, -20)
    nearRect({ 10, 698, 110, 748 }, rect(fake, f))
    nearRect({ 0, 0, 1024, 768 }, rect(fake, env.UIParent))
  end)

  it("RC2 sizes a frame between two corners", function()
    local fake, env = client()
    local p = fake.newFrame("Frame", nil, env.UIParent)
    p:SetSize(200, 100)
    p:SetPoint("BOTTOMLEFT", 100, 50)
    local f = fake.newFrame("Frame", nil, p)
    f:SetPoint("TOPLEFT", 5, -5)
    f:SetPoint("BOTTOMRIGHT", -5, 5)
    nearRect({ 105, 55, 295, 145 }, rect(fake, f))
  end)

  it("RC3 centres a frame on its CENTER point", function()
    local fake, env = client()
    local f = fake.newFrame("Frame", nil, env.UIParent)
    f:SetSize(100, 50)
    f:SetPoint("CENTER")
    nearRect({ 462, 359, 562, 409 }, rect(fake, f))
  end)

  it("RC4 places a frame at a sibling's point plus the offset", function()
    local fake, env = client()
    local a = fake.newFrame("Frame", nil, env.UIParent)
    a:SetSize(100, 50)
    a:SetPoint("TOPLEFT", 10, -20)
    local b = fake.newFrame("Frame", nil, env.UIParent)
    b:SetSize(20, 10)
    b:SetPoint("TOPLEFT", a, "BOTTOMRIGHT", 4, -6)
    nearRect({ 114, 682, 134, 692 }, rect(fake, b))
  end)

  -- Blizzard's TOPLEFT + RIGHT texts keep their top and their own height
  -- (FriendRequestsListTemplates.xml:166-182, GameTooltip.xml:54-60).
  it("RC5 lets an edge beat a centre on each axis", function()
    local fake, env = client()
    local f = fake.newFrame("Frame", nil, env.UIParent)
    f:SetSize(340, 326)
    f:SetPoint("CENTER")
    local fs = f:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
    fs:SetPoint("TOPLEFT", 62, -30)
    fs:SetPoint("RIGHT", -14, 0)
    fs:SetText("Thrall")
    nearRect({ 404, 501, 668, 517 }, rect(fake, fs))
  end)

  it("RC6 sizes a FontString from its text unless its width is set", function()
    local fake, env = client()
    local fs = env.UIParent:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    fs:SetPoint("TOPLEFT", 0, 0)
    fs:SetText("Positive")
    nearRect({ 0, 758, 44, 768 }, rect(fake, fs))
    local two = env.UIParent:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    two:SetPoint("TOPLEFT", 0, 0)
    two:SetWidth(84)
    two:SetText("Wwwwwwww Wwwwwwww")
    nearRect({ 0, 748, 84, 768 }, rect(fake, two))
  end)

  it("RC7 raises for a region without points, as the client draws none", function()
    local fake, env = client()
    local f = fake.newFrame("Frame", nil, env.UIParent)
    f:SetSize(10, 10)
    assert.has_error(function() fake.rect(f) end, "fake.rect: Frame has no points")
  end)

  -- live Blizzard_SettingsPanel.xml:4-73: the panel 920 x 724 at CENTER; its Container (the
  -- canvas) from (233, -76) to RIGHT -22, 47 from the bottom
  it("RC9 the Settings canvas is Blizzard's 665 x 601 container", function()
    local fake = client()
    local l, b, r, t = fake.rect(fake.settings.canvas)
    near(665, r - l, "width")
    near(601, t - b, "height")
    nearRect({ 52 + 233, 22 + 47, 52 + 920 - 22, 746 - 76 }, { l, b, r, t })
  end)

  -- SharedUIPanelTemplates.xml:600-616 (TitleContainer, TitleText);
  -- SecureUIPanelTemplates.xml:39-85 (a ButtonText without anchors is centred).
  it("RC8 gives template regions their template's anchors", function()
    local fake, env = client()
    local f = fake.newFrame("Frame", nil, env.UIParent, "PortraitFrameTemplate")
    f:SetSize(340, 326)
    f:SetPoint("CENTER")
    f:SetTitle("Codex Note")
    local fl, _, fr, ft = fake.rect(f)
    local l, _, r, t = fake.rect(f:GetTitleText())
    near(258, r - l, "title width")
    near(fl + 58, l, "title left")
    near(fr - 24, r, "title right")
    near(ft - 6, t, "title top")
    local b = fake.newFrame("Button", nil, env.UIParent, "UIPanelButtonTemplate")
    b:SetSize(100, 22)
    b:SetPoint("TOPLEFT", 0, 0)
    b:SetText("Save")
    local bl, bb, br, bt = fake.rect(b)
    local tl, tb, tr, tt = fake.rect(b.Text)
    near((bl + br) / 2, (tl + tr) / 2, "button text centre x")
    near((bb + bt) / 2, (tb + tt) / 2, "button text centre y")
  end)
end)

describe("pseudo-locales", function()
  it("PS1 lengthens each word by its share of 40% and keeps placeholders and escapes", function()
    assert.equals("Delete\195\182\195\182\195\182", pseudo.long("Delete"))
    assert.equals("Delete\195\182\195\182\195\182 your\195\182 note\195\182\195\182 on\195\182 %s?",
      pseudo.long("Delete your note on %s?"))
    assert.equals("|cffffd100Codex\195\182\195\182 Note\195\182\195\182|r", pseudo.long("|cffffd100Codex Note|r"))
    assert.equals("%d days\195\182\195\182 ago\195\182", pseudo.long("%d days ago"))
    for key, v in pairs(pseudo.table("long", "deDE")) do
      local function convs(s)
        local out = {}
        for c in s:gsub("%%%%", ""):gmatch("%%[-+ #0]*%d*%.?%d*%a") do out[#out + 1] = c end
        return table.concat(out, ",")
      end
      local values = type(v) == "table" and v or { v }
      for _, s in pairs(values) do assert.equals(convs((key:gsub("@@.*", ""))), convs(s), key) end
    end
  end)

  it("PS2 writes each word as its share of 45% in wide glyphs, at least one a word", function()
    local G = "\229\173\151"
    assert.equals(G:rep(3), pseudo.cjk("Delete"))
    assert.equals(G:rep(3) .. " " .. G:rep(2) .. " " .. G:rep(2) .. " " .. G .. " %s" .. G,
      pseudo.cjk("Delete your note on %s?"))
    assert.equals("%d " .. G:rep(2) .. " " .. G:rep(2), pseudo.cjk("%d days ago"))
  end)

  it("PS3 rewrites every source key, with the plural forms of the profile's language", function()
    local long = pseudo.table("long", "deDE")
    local want, got = {}, {}
    for _, k in ipairs(K.keys(".")) do want[#want + 1] = k.key end
    for k in pairs(long) do got[#got + 1] = k end
    table.sort(want)
    table.sort(got)
    assert.same(want, got)
    local function forms(t)
      local out = {}
      for f in pairs(t) do out[#out + 1] = f end
      table.sort(out)
      return out
    end
    assert.same({ "one", "other" }, forms(long["%d days ago"]))
    assert.same({ "few", "many", "one" }, forms(pseudo.table("long", "ruRU")["%d days ago"]))
    assert.same({ "other" }, forms(pseudo.table("cjk", "zhCN")["%d days ago"]))
    assert.equals("%d day\195\182\195\182 ago\195\182", long["%d days ago"].one)
    for k, v in pairs(long) do
      if type(v) == "string" then assert.is_nil(v:find("@@", 1, true), k) end
    end
    assert.equals("edited\195\182\195\182\195\182 %s",
      long["edited %s@@chat hover: when the note was last changed (today, 3 days ago, 21 Nov)"])
  end)
end)

describe("layout checks", function()
  local function client(opts)
    local _, env, fake = ui.load(opts or { files = {} })
    return fake, env
  end
  local function frame(fake, parent, w, h, ...)
    local f = fake.newFrame("Frame", nil, parent)
    f:SetSize(w, h)
    f:SetPoint(...)
    return f
  end
  local function str(parent, s, ...)
    local fs = parent:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    fs:SetPoint(...)
    fs:SetText(s)
    return fs
  end

  it("LA1 inside: reports text outside its parent or the window, and lets a check box label sit beside its box", function()
    local fake, env = client()
    local root = frame(fake, env.UIParent, 300, 100, "CENTER")
    local p = frame(fake, root, 100, 50, "TOPLEFT", 10, -10)
    local fs = str(p, "x", "TOPLEFT")
    fs:SetWidth(120)
    local problems = layout.inside(fake, root)
    assert.equals(1, #problems)
    assert.equals('"x" is 20.00 outside its parent', problems[1])

    fake, env = client()
    root = frame(fake, env.UIParent, 100, 100, "CENTER")
    p = frame(fake, root, 50, 50, "TOPLEFT", 60, 0)
    fs = str(p, "y", "TOPLEFT")
    fs:SetWidth(50)
    assert.same({ '"y" is 10.00 outside the window' }, layout.inside(fake, root))

    fake, env = client()
    root = frame(fake, env.UIParent, 300, 100, "CENTER")
    local box = fake.newFrame("CheckButton", nil, root, "UICheckButtonTemplate")
    box:SetPoint("TOPLEFT", 4, -4)
    box.Text:SetText("Show status icons in chat")
    assert.same({}, layout.inside(fake, root))
    box.Text:SetWidth(400)
    assert.equals(2, #layout.inside(fake, root))

    fake, env = client()
    root = frame(fake, env.UIParent, 300, 100, "CENTER")
    local flat = str(root, "z", "TOPLEFT")
    flat:SetHeight(5)
    assert.same({ '"z" is lower than one of its lines' }, layout.inside(fake, root))
  end)

  -- one text "x" in a 100 x 20 parent at (60, -40) of a 300 x 100 window; place moves the text
  local function overflow(place)
    local fake, env = client()
    local root = frame(fake, env.UIParent, 300, 100, "CENTER")
    local p = frame(fake, root, 100, 20, "TOPLEFT", 60, -40)
    local fs = str(p, "x", "TOPLEFT")
    place(fs, p)
    return layout.inside(fake, root)
  end

  it("LA1b inside: reports a text below its parent's bottom, above its top or left of its left edge, by the amount", function()
    -- 40 high in a 20-high parent: 20 under it
    assert.same({ '"x" is 20.00 outside its parent' }, overflow(function(fs) fs:SetHeight(40) end))
    -- one 10-high line standing 5 over the parent's top: 15 above it
    assert.same({ '"x" is 15.00 outside its parent' }, overflow(function(fs, p)
      fs:ClearAllPoints()
      fs:SetPoint("BOTTOMLEFT", p, "TOPLEFT", 0, 5)
    end))
    -- 30 wide ending on the parent's left edge: 30 left of it
    assert.same({ '"x" is 30.00 outside its parent' }, overflow(function(fs, p)
      fs:ClearAllPoints()
      fs:SetPoint("TOPRIGHT", p, "TOPLEFT", 0, 0)
      fs:SetWidth(30)
    end))
  end)

  it("LA1c inside: the same three edges of the window count, and a text inside both is clean", function()
    local function shifted(dx, dy)
      local fake, env = client()
      local root = frame(fake, env.UIParent, 100, 100, "CENTER")
      local p = frame(fake, root, 50, 50, "TOPLEFT", dx, dy)
      str(p, "y", "TOPLEFT"):SetSize(50, 50)
      return layout.inside(fake, root)
    end
    assert.same({}, shifted(0, 0))
    assert.same({ '"y" is 20.00 outside the window' }, shifted(0, -70)) -- under it
    assert.same({ '"y" is 20.00 outside the window' }, shifted(0, 20)) -- over it
    assert.same({ '"y" is 10.00 outside the window' }, shifted(-10, 0)) -- left of it
  end)

  it("LA1e inside: a text on one of Blizzard's panel tabs is held to its tab, not to the window (1.5.0)", function()
    local function under(template)
      local fake, env = client()
      local root = frame(fake, env.UIParent, 100, 100, "CENTER")
      local tab = frame(fake, root, 50, 30, "TOPLEFT", 0, -100) -- under the window, as the tabs hang
      tab.template = template
      str(tab, "y", "TOPLEFT"):SetSize(50, 30)
      return layout.inside(fake, root)
    end
    assert.same({}, under("PanelTabButtonTemplate"))
    assert.same({ '"y" is 30.00 outside the window' }, under(nil))
  end)

  it("LA1d inside: a hair over (rounding) passes, half a unit over does not", function()
    assert.same({}, overflow(function(fs) fs:SetWidth(100 + layout.EPS / 2) end))
    assert.same({ '"x" is 0.50 outside its parent' }, overflow(function(fs) fs:SetWidth(100.5) end))
    assert.same({}, overflow(function(fs) fs:SetHeight(20 + layout.EPS / 2) end))
    assert.same({ '"x" is 0.50 outside its parent' }, overflow(function(fs) fs:SetHeight(20.5) end))
  end)

  it("LA2 apart: touching is fine, overlapping is not, and a text is its drawn box", function()
    local fake, env = client()
    local root = frame(fake, env.UIParent, 300, 100, "CENTER")
    local a = frame(fake, root, 50, 20, "TOPLEFT", 0, 0)
    local b = frame(fake, root, 50, 20, "TOPLEFT", 50, 0)
    assert.same({}, layout.apart(fake, { a, b }))
    b:SetPoint("TOPLEFT", 49, 0)
    assert.equals(1, #layout.apart(fake, { a, b }))

    local left = str(root, "ab", "TOPLEFT", 0, -40)
    left:SetWidth(200)
    left:SetJustifyH("LEFT")
    local right = str(root, "cd", "TOPLEFT", 180, -40)
    assert.same({}, layout.apart(fake, { left, right }))
    assert.same({}, layout.apart(fake, root))
    left:SetJustifyH("RIGHT")
    assert.same({ '"ab" overlaps "cd"' }, layout.apart(fake, root))

    -- a TOP-justified line in a 40-high rect is drawn at its top, clear of a text at its bottom
    fake, env = client()
    root = frame(fake, env.UIParent, 300, 100, "CENTER")
    local tall = str(root, "ab", "TOPLEFT", 0, 0)
    tall:SetSize(100, 40)
    tall:SetJustifyH("LEFT")
    tall:SetJustifyV("TOP")
    local under = str(root, "cd", "TOPLEFT", 0, -30)
    assert.same({}, layout.apart(fake, root))
    tall:SetJustifyV("BOTTOM")
    assert.same({ '"ab" overlaps "cd"' }, layout.apart(fake, root))
    assert.near(-30, select(4, fake.rect(under)) - select(4, fake.rect(root)), 1e-9)
  end)

  it("LA3 tooltip: the content width and each non-wrapping line over the cap", function()
    local fake = client()
    local tip = fake.tooltip
    tip:SetOwner(fake.globals.UIParent, "ANCHOR_RIGHT")
    tip:SetMinimumWidth(268)
    tip:AddLine("a")
    local w, problems = layout.tooltip(fake, 268)
    assert.equals(268, w)
    assert.same({}, problems)

    tip:SetOwner(fake.globals.UIParent, "ANCHOR_RIGHT")
    tip:AddLine("a")
    near(7.7, (layout.tooltip(fake)))
    tip:AddDoubleLine("a", "b")
    near(33.2, (layout.tooltip(fake)))
    tip:AddLine(("a "):rep(50), 1, 1, 1, true)
    near(33.2, (layout.tooltip(fake)))
    tip:AddLine(("a"):rep(50))
    local width, over = layout.tooltip(fake, 268)
    near(330, width)
    assert.equals(1, #over)
    assert.matches("tooltip line 4", over[1])

    tip:SetOwner(fake.globals.UIParent, "ANCHOR_RIGHT")
    tip:SetText("a", 1, 1, 1, 1, true)
    assert.is_true(tip.lines[1].wrap)
    assert.equals(0, (layout.tooltip(fake)))
  end)

  -- A wrapped line can break at spaces, so the model checks the one thing it can: no word
  -- (or wide character) is wider than the cap (the rest of the width is the client's).
  it("LA3b tooltip: a wrapped line's widest word counts against the cap; lines of words wrap freely", function()
    local fake = client()
    local tip = fake.tooltip
    local function tipWith(add) -- a one-letter header (7.7 wide), then add's lines
      tip:SetOwner(fake.globals.UIParent, "ANCHOR_RIGHT")
      tip:AddLine("a")
      add()
      return layout.tooltip(fake, 268)
    end
    -- many short words: 3 x 100 characters wide in all, but no word over 268
    local width, problems = tipWith(function() tip:AddLine(("word "):rep(60), 1, 1, 1, true) end)
    near(7.7, width)
    assert.same({}, problems)
    -- a word of 41 letters (6.6 each at GameTooltipText's 12) is 270.6 wide: over the cap
    _, problems = tipWith(function() tip:AddLine("aa " .. ("a"):rep(41), 1, 1, 1, true) end)
    assert.equals(1, #problems)
    assert.matches('tooltip line 2 "aa a+" has a word 270.6 wide', problems[1])
    -- 40 letters are 264: fits
    _, problems = tipWith(function() tip:AddLine(("a"):rep(40), 1, 1, 1, true) end)
    assert.same({}, problems)
    -- the line's left offset narrows the room: 264 + 8 is over
    _, problems = tipWith(function() tip:AddLine(("a"):rep(40), 1, 1, 1, true, 8) end)
    assert.equals(1, #problems)
    -- line 1 is in the header font (14 high): 35 letters are 269.5 wide (SetText replaces the header)
    _, problems = tipWith(function() tip:SetText(("a"):rep(35), 1, 1, 1, 1, true) end)
    assert.equals(1, #problems)
    -- a non-wrapping line over the cap by less than 30 is still over (270.6 against 268)
    local w
    w, problems = tipWith(function() tip:AddLine(("a"):rep(41)) end)
    assert.equals(1, #problems)
    near(270.6, w)
    -- a non-wrapping line's left offset is part of its width
    w = tipWith(function() tip:AddLine("a", 1, 1, 1, false, 12) end)
    near(6.6 + 12, w)
    -- the same in a double line: both texts and the gap
    w = tipWith(function() tip:AddDoubleLine("a", "a", 1, 1, 1, 1, 1, 1, false, 12) end)
    near(12 + 6.6 + layout.DOUBLE_GAP + 6.6, w)
  end)

  it("LA4 profiles: the two pseudo-locales, then every translation file in the TOC", function()
    local ps = layout.profiles({ "Locales/Locale.lua", "Locales/deDE.lua", "Core/Util.lua" })
    local names = {}
    for i, p in ipairs(ps) do names[i] = p.name end
    assert.same({ "long (+40%, deDE fonts)", "CJK (zhCN fonts)", "deDE" }, names)
    assert.equals("table", type(ps[1].strings))
    assert.equals("table", type(ps[2].strings))
    assert.is_nil(ps[3].strings)
    assert.equals("deDE", ps[3].locale)
    assert.equals("deDE", ps[1].locale)
    assert.equals("zhCN", ps[2].locale)
  end)

  -- NoteWindow reads LABELS at file load: the pseudo strings register right after Locale.lua.
  it("LA5 a pseudo profile is what the window shows", function()
    local P = layout.profiles()[1]
    local ns, _, fake = layout.load(P)
    assert.equals("deDE", fake.locale)
    ns.NoteWindow.Open("Thrall-Doomhammer", {})
    local f = fake.named("PlayerCodexNoteWindow")
    assert.equals(P.strings["Codex Note"], f:GetTitleText():GetText())
    assert.equals(P.strings["Positive"], f.Statuses[1].Label:GetText())
  end)
end)
