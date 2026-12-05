-- MarkerSlot (UI/MarkerSlot.lua, TASK-025; DR-015; MARK-012/013/023): a rating drawn into a frame
-- slot, on the fake client's regions, measured by its text model (spec/helpers/text.lua: a wide
-- character is 1.0 x the font height, any other 0.55 x; GameFontNormalSmall is 10 in enUS).
local style = require("spec.helpers.marker_style")
local ui = require("spec.helpers.ui")

local ELLIPSIS = "\226\128\166"
local CJK = ("\231\149\140"):rep(12) -- 12 x U+754C 界, the widest custom word
local MEDIA = "Interface\\AddOns\\PlayerCodex\\Media\\Status-"

describe("MarkerSlot", function()
  local ns, env, fake, S, parent, slot

  before_each(function()
    ns, env, fake = ui.load({ db = { version = 1, client = "forever", notes = {} } })
    S = ns.MarkerSlot
    parent = fake.newFrame("Frame", nil, env.UIParent)
    parent:SetSize(300, 20)
    parent:SetPoint("TOPLEFT", env.UIParent, "TOPLEFT", 0, 0)
    slot = S.New(parent)
    slot.tex:SetPoint("LEFT", parent, "LEFT", 8, 0)
  end)

  local function left(w) return (fake.rect(w)) end
  local function right(w) return select(3, fake.rect(w)) end

  it("MS-new makes a hidden texture and a hidden GameFontNormalSmall string on the parent", function()
    assert.equals("Texture", slot.tex:GetObjectType())
    assert.equals("FontString", slot.text:GetObjectType())
    assert.is_true(rawequal(parent, slot.tex:GetParent()))
    assert.is_true(rawequal(parent, slot.text:GetParent()))
    assert.equals("GameFontNormalSmall", slot.text:GetFontObject())
    assert.is_false(slot.tex:IsShown())
    assert.is_false(slot.text:IsShown())
  end)

  it("MS-modes draws the icon, the word right of it (gap 2) or the word at the slot's start", function()
    -- icon only
    assert.equals(16, S.Set(slot, "negative", { size = 16 }))
    assert.is_true(slot.tex:IsShown())
    assert.is_false(slot.text:IsShown())
    assert.equals(MEDIA .. "Negative", slot.tex:GetTexture())
    assert.same({ 16, 16 }, { slot.tex:GetSize() })
    -- both
    style.set(ns, true, true)
    local w = S.Set(slot, "negative", { size = 16 })
    assert.is_true(slot.tex:IsShown() and slot.text:IsShown())
    assert.equals("Bad", slot.text:GetText())
    assert.near(16 + 2 + slot.text:GetStringWidth(), w, 1e-9)
    assert.near(right(slot.tex) + 2, left(slot.text), 1e-9)
    assert.same(style.BYTES.negative, style.bytes(slot.text:GetTextColor()))
    -- word only
    style.set(ns, false, true)
    w = S.Set(slot, "positive", { size = 16 })
    assert.is_false(slot.tex:IsShown())
    assert.is_true(slot.text:IsShown())
    assert.equals("Good", slot.text:GetText())
    assert.near(slot.text:GetStringWidth(), w, 1e-9)
    assert.near(left(parent) + 8, left(slot.text), 1e-9)
    assert.same(style.BYTES.positive, style.bytes(slot.text:GetTextColor()))
  end)

  it("MS-fit cuts a 12-letter CJK word with … at whole letters to fit the budget", function()
    style.set(ns, false, true)
    style.custom(ns, { negative = CJK })
    local w = S.Set(slot, "negative", { size = 16, budget = 60 })
    local shown = slot.text:GetText()
    assert.is_true(slot.text:GetStringWidth() <= 60)
    assert.near(slot.text:GetStringWidth(), w, 1e-9)
    assert.equals(ELLIPSIS, shown:sub(-3))
    assert.equals(CJK:sub(1, #shown - 3), shown:sub(1, -4)) -- whole letters of the word, in order
    assert.equals(0, (#shown - 3) % 3)
    assert.equals(("\231\149\140"):rep(5) .. ELLIPSIS, shown) -- 5 x 10 + 5.5 = 55.5; 6 letters would be 65.5
    -- without a budget, or with room, the whole word
    assert.near(120, S.Set(slot, "negative", { size = 16 }), 1e-9)
    assert.equals(CJK, slot.text:GetText())
    S.Set(slot, "negative", { size = 16, budget = 120 })
    assert.equals(CJK, slot.text:GetText())
  end)

  it("MS-whole with the icon on and wholeWord, a word that cannot show whole leaves the icon alone", function()
    style.set(ns, true, true)
    style.custom(ns, { negative = CJK })
    local w = S.Set(slot, "negative", { size = 16, budget = 60, wholeWord = true })
    assert.equals(16, w) -- the icon alone: nothing of the word's room is kept
    assert.is_true(slot.tex:IsShown())
    assert.is_false(slot.text:IsShown())
    -- the same budget cuts the word next to the icon where the caller does not ask for it (the Group Finder)
    w = S.Set(slot, "negative", { size = 16, budget = 60 })
    assert.equals(CJK:sub(1, 15) .. ELLIPSIS, slot.text:GetText())
    assert.is_true(slot.tex:IsShown() and slot.text:IsShown())
    assert.near(16 + 2 + slot.text:GetStringWidth(), w, 1e-9)
    -- a word that fits whole (its width is the budget) shows whole beside the icon
    assert.near(16 + 2 + 120, S.Set(slot, "negative", { size = 16, budget = 120, wholeWord = true }), 1e-9)
    assert.equals(CJK, slot.text:GetText())
    assert.is_true(slot.tex:IsShown() and slot.text:IsShown())
    -- and without a budget there is nothing to be cut by
    assert.near(16 + 2 + 120, S.Set(slot, "negative", { size = 16, wholeWord = true }), 1e-9)
  end)

  it("MS-whole with the icon off the cut-word rule stays: the cut word, else the icon", function()
    style.set(ns, false, true)
    style.custom(ns, { negative = CJK })
    S.Set(slot, "negative", { size = 16, budget = 60, wholeWord = true })
    assert.equals(("\231\149\140"):rep(5) .. ELLIPSIS, slot.text:GetText())
    assert.is_true(slot.text:IsShown())
    assert.is_false(slot.tex:IsShown())
    assert.equals(16, S.Set(slot, "negative", { size = 16, budget = 5, wholeWord = true })) -- not one letter and …
    assert.is_true(slot.tex:IsShown())
    assert.is_false(slot.text:IsShown())
  end)

  it("MS-fit only ever measures whole letters: every text it tries is valid UTF-8 before the …", function()
    style.set(ns, false, true)
    style.custom(ns, { negative = "a" .. ("\231\149\140"):rep(5) .. "\208\182b" }) -- Latin, CJK, Cyrillic
    local set = ui.spy(slot.text, "SetText")
    S.Set(slot, "negative", { size = 16, budget = 20 })
    assert.is_true(set.n > 2)
    for _, call in ipairs(set.calls) do
      local s = call[2]:gsub("\226\128\166$", "")
      local rest = s:gsub("[%z\1-\127]", ""):gsub("[\192-\223][\128-\191]", ""):gsub("[\224-\239][\128-\191][\128-\191]", "")
      assert.equals("", rest, ("%q"):format(call[2]))
    end
  end)

  it("MS-fit cuts 4-byte letters whole too, and each one counts as a letter", function()
    local G = "\240\160\128\128" -- U+20000, a wide letter: 10 units like the CJK letters
    style.set(ns, false, true)
    style.custom(ns, { negative = G:rep(12) })
    S.Set(slot, "negative", { size = 16, budget = 60 })
    assert.equals(G:rep(5) .. ELLIPSIS, slot.text:GetText()) -- 5 x 10 + 5.5 = 55.5; 6 letters would be 65.5
    assert.is_true(slot.text:IsShown())
    local set = ui.spy(slot.text, "SetText")
    S.Set(slot, "negative", { size = 16, budget = 26 })
    assert.equals(G:rep(2) .. ELLIPSIS, slot.text:GetText())
    for _, call in ipairs(set.calls) do
      local rest = call[2]:gsub("\226\128\166$", ""):gsub("[%z\1-\127]", ""):gsub("[\192-\223][\128-\191]", "")
        :gsub("[\224-\239][\128-\191][\128-\191]", ""):gsub("[\240-\247][\128-\191][\128-\191][\128-\191]", "")
      assert.equals("", rest, ("%q"):format(call[2]))
    end
  end)

  it("MS-fit escapes after the cut: a custom |cffNinja shows its pipes doubled, never split", function()
    style.set(ns, true, true)
    style.custom(ns, { negative = "|cffNinja" })
    S.Set(slot, "negative", { size = 16 })
    assert.equals("||cffNinja", slot.text:GetText())
    S.Set(slot, "negative", { size = 16, budget = 30 }) -- "|cf…" is 4 glyphs: 22 wide; "|cff…" 27.5; "|cffN…" 33
    assert.equals("||cff" .. ELLIPSIS, slot.text:GetText())
  end)

  it("MS-fit drops the spaces a cut ends on before the …", function()
    style.set(ns, false, true)
    style.custom(ns, { positive = "Ninja looter" })
    S.Set(slot, "positive", { size = 16, budget = 40 }) -- "Ninja …" (38.5) would fit and end on a space
    assert.equals("Ninja" .. ELLIPSIS, slot.text:GetText())
  end)

  it("MS-min shows the icon instead when not even one letter and … fit, whatever the icon choice", function()
    style.set(ns, false, true)
    style.custom(ns, { negative = CJK })
    local w = S.Set(slot, "negative", { size = 14, budget = 15 }) -- one letter and … take 15.5
    assert.equals(14, w)
    assert.is_true(slot.tex:IsShown())
    assert.is_false(slot.text:IsShown())
    assert.equals(MEDIA .. "Negative", slot.tex:GetTexture())
    -- one letter and … just fit: the word, no icon
    assert.near(15.5, S.Set(slot, "negative", { size = 14, budget = 15.5 }), 1e-9)
    assert.is_false(slot.tex:IsShown())
    -- with both, a word that cannot show leaves the icon alone
    style.set(ns, true, true)
    assert.equals(14, S.Set(slot, "negative", { size = 14, budget = 2 }))
    assert.is_true(slot.tex:IsShown())
    assert.is_false(slot.text:IsShown())
  end)

  it("MS-hide hides both and draws 0 for anything that is not a status; Hide hides both", function()
    style.set(ns, true, true)
    S.Set(slot, "positive", { size = 16 })
    for _, v in ipairs({ "x", "Positive", 1 }) do
      assert.equals(0, S.Set(slot, v, { size = 16 }))
      assert.is_false(slot.tex:IsShown())
      assert.is_false(slot.text:IsShown())
      S.Set(slot, "positive", { size = 16 })
    end
    assert.equals(0, S.Set(slot, nil, { size = 16 }))
    S.Set(slot, "positive", { size = 16 })
    S.Hide(slot)
    assert.is_false(slot.tex:IsShown())
    assert.is_false(slot.text:IsShown())
  end)

  it("MS-reuse a slot set again in another mode shows no stale region (a pooled row)", function()
    style.set(ns, true, true)
    S.Set(slot, "negative", { size = 16 })
    style.set(ns, true, false)
    S.Set(slot, "positive", { size = 16 })
    assert.is_false(slot.text:IsShown())
    assert.equals(MEDIA .. "Positive", slot.tex:GetTexture())
    style.set(ns, false, true)
    S.Set(slot, "neutral", { size = 16 })
    assert.is_false(slot.tex:IsShown())
    assert.equals("Neutral", slot.text:GetText())
    assert.near(left(parent) + 8, left(slot.text), 1e-9) -- re-anchored to the slot's start
  end)

  -- TASK-035 (the guild list's gap, lists.md): iconOnly draws the icon alone, whatever the choices.
  for _, mode in ipairs(style.MODES) do
    it("LC-icononly " .. mode[1] .. ": the icon at size, no word, the width the icon's, whatever the budget", function()
      style.set(ns, mode[2], mode[3])
      for _, budget in ipairs({ false, 0, 1000 }) do
        S.Hide(slot)
        local w = S.Set(slot, "negative", { size = 13, budget = budget or nil, iconOnly = true })
        assert.equals(13, w)
        assert.is_true(slot.tex:IsShown())
        assert.is_false(slot.text:IsShown())
        assert.same({ 13, 13 }, { slot.tex:GetSize() })
        assert.equals(MEDIA .. "Negative", slot.tex:GetTexture())
      end
    end)
  end

  it("LC-icononly the 12-letter CJK word: still the icon alone", function()
    style.set(ns, false, true)
    style.custom(ns, { negative = CJK })
    assert.equals(13, S.Set(slot, "negative", { size = 13, budget = 20, iconOnly = true }))
    assert.is_true(slot.tex:IsShown())
    assert.is_false(slot.text:IsShown())
  end)

  it("LC-icononly a non-status hides both and draws 0", function()
    S.Set(slot, "negative", { size = 13, iconOnly = true })
    assert.equals(0, S.Set(slot, "x", { size = 13, iconOnly = true }))
    assert.is_false(slot.tex:IsShown())
    assert.is_false(slot.text:IsShown())
  end)

  it("LC-icononly iconOnly = false draws as without it (word only shows the word)", function()
    style.set(ns, false, true)
    local w = S.Set(slot, "positive", { size = 13, iconOnly = false })
    assert.is_false(slot.tex:IsShown())
    assert.is_true(slot.text:IsShown())
    assert.near(slot.text:GetStringWidth(), w, 1e-9)
  end)
end)
