-- The Recent Allies fakes (spec/helpers/recent_allies.lua, TASK-036, DR-010): each `it` pins one
-- fact of Blizzard_RecentAllies (Templates.xml / Templates.lua, byte-identical on Forever and live)
-- or Blizzard_SocialUI, cited where it is asserted. No Player Codex file is loaded.
local addon = require("spec.helpers.addon")
local allies = require("spec.helpers.recent_allies")
local secret = require("spec.helpers.secret")
local ui = require("spec.helpers.ui")

local EPS = 1e-6

describe("the Recent Allies fakes", function()
  local env, fake, R

  local function boot(client, opts)
    local _
    _, env, fake = ui.load({ files = {}, client = client or "retail", strict_safe = false })
    if opts and opts.regional then fake.regionalNames = true end
    R = allies.install(fake, env)
  end
  local function rect(w) return { fake.rect(w) } end
  local function left(w) return (fake.rect(w)) end
  local function right(w) return (select(3, fake.rect(w))) end
  local function top(w) return (select(4, fake.rect(w))) end
  local function bottom(w) return (select(2, fake.rect(w))) end
  local function points(r)
    local out = {}
    for i = 1, r:GetNumPoints() do out[i] = { r:GetPoint(i) } end
    return out
  end
  local function show(list)
    R.allies = list
    R.update()
  end
  local function showCards(list, opts)
    R.allies = list
    R.updateCards(opts)
  end

  after_each(function()
    assert.same({}, env.errors)
  end)

  it("RK1 the list and the card view are the client's globals, at their paths", function()
    boot("retail")
    R.buildList()
    R.buildCard()
    assert.same({}, addon.writes(env)) -- assigned as the client does, not an addon's write
    assert.is_not_nil(env.RecentAlliesFrame)
    assert.is_true(rawequal(R.box, env.RecentAlliesFrame.List.ScrollBox))
    assert.equals(350, R.box:GetWidth())
    assert.is_true(rawequal(R.cardBox, env.SocialUIFrame.RecentAlliesList.ScrollBox))
  end)

  it("RK1 without IsSystemSupported SocialUIFrame has no RecentAlliesList (SocialUI.lua:296-303)", function()
    boot("retail")
    R.buildCard({ unsupported = true })
    assert.is_not_nil(env.SocialUIFrame)
    assert.is_nil(env.SocialUIFrame.RecentAlliesList)
  end)

  it("RK2 the list row's layout (Templates.xml:86-182)", function()
    boot("retail")
    R.buildList()
    show({ R.ally({ name = "Thrallica", realm = "Argent Dawn" }) })
    local row = R.rows()[1]
    local d = row.CharacterData
    local rl, _, _, rt = fake.rect(row)
    assert.equals(53, row:GetHeight())
    assert.same({ rl + 2, rt - 4 - 16, rl + 18, rt - 4 }, rect(row.OnlineStatusIcon))
    assert.equals(rl + 20, left(d))
    assert.equals(rl + 292, right(d))
    assert.same({ { "TOPLEFT", d, "TOPLEFT", 0, 0 } }, points(d.Name))
    assert.equals(14, d.Name:GetHeight())
    assert.equals("GameFontNormal", d.Name:GetFontObject())
    assert.equals(150, d.Name.maxWidth)
    assert.is_true(math.abs(left(d.NameDivider) - (right(d.Name) + 6)) < EPS)
    assert.is_true(math.abs(left(d.Level) - (right(d.NameDivider) + 3)) < EPS)
    assert.is_true(math.abs(left(d.Class) - (right(d.LevelDivider) + 3)) < EPS)
    assert.equals(right(d), right(d.Class))
    assert.same({ { "TOPLEFT", d.Name, "BOTTOMLEFT", 0, -1 }, { "TOPRIGHT", d.Class, "BOTTOMRIGHT", 0, -1 } },
      points(d.MostRecentInteraction))
    assert.equals("Game11Font", d.MostRecentInteraction:GetFontObject())
    assert.equals(top(d.Location), bottom(d.MostRecentInteraction))
  end)

  it("RK3 initialize: Forever shows fullName, Retail name (fullName with regional names: Util.lua:40-42)", function()
    for _, c in ipairs({ { "forever", nil, "Thrallica Doomhammer" }, { "retail", nil, "Thrallica" },
      { "retail_ptr", true, "Thrallica-ArgentDawn" } }) do
      boot(c[1], { regional = c[2] })
      R.buildList()
      show({ R.ally({ name = "Thrallica", fullName = c[1] == "forever" and "Thrallica Doomhammer" or "Thrallica-ArgentDawn",
        realm = "Argent Dawn" }) })
      local d = R.rows()[1].CharacterData
      assert.equals("|cffffd200" .. c[3] .. "|r", d.Name:GetText(), c[1])
    end
  end)

  it("RK3 initialize: Name is min(its text, maxWidth 150) wide; Level its text; Class and the line (:310-333)", function()
    boot("retail")
    R.buildList()
    local long = ("Thrallicaxyzabcdefghijklmnopqrs"):sub(1, 31)
    local elements = { R.ally({ name = "Thrallica", classID = 6, interaction = "Grouped in Stockades" }), R.ally({ name = long }) }
    show(elements)
    local a, b = R.rows()[1], R.rows()[2]
    assert.is_true(rawequal(elements[1], a.elementData))
    local d = a.CharacterData
    assert.is_true(math.abs(d.Name:GetWidth() - d.Name:GetUnboundedStringWidth()) < EPS)
    assert.is_true(d.Name:GetWidth() < 150)
    assert.equals(150, b.CharacterData.Name:GetWidth())
    assert.is_true(b.CharacterData.Name:GetUnboundedStringWidth() > 150)
    assert.is_true(math.abs(d.Level:GetWidth() - d.Level:GetUnboundedStringWidth()) < EPS)
    assert.equals("Death Knight", d.Class:GetText())
    assert.equals("Grouped in Stockades", d.MostRecentInteraction:GetText())
  end)

  it("RK3 Blizzard never re-anchors Name or the interaction line on list rows", function()
    boot("retail")
    R.buildList()
    show({ R.ally({ name = "Thrallica" }) })
    local d = R.rows()[1].CharacterData
    local name, line = points(d.Name), points(d.MostRecentInteraction)
    for i = 1, 5 do
      show({ R.ally({ name = ("Thrallica"):rep(i) }) })
      assert.same(name, points(d.Name))
      assert.same(line, points(d.MostRecentInteraction))
    end
  end)

  it("RK4 a divider element makes a 16-high divider frame with no initializer; the event still fires (:15-31)", function()
    boot("retail")
    R.buildList()
    local seen = {}
    R.box:RegisterCallback("OnInitializedFrame", function(_, row, data) seen[#seen + 1] = { row, data } end, {})
    R.dividerAt = 2
    show({ R.ally({ name = "A" }), R.ally({ name = "B" }) })
    local frames = R.box:GetFrames()
    assert.equals(3, #frames)
    assert.is_nil(frames[2].CharacterData)
    assert.is_true(frames[2]:GetElementData().isDivider)
    assert.equals(3, #seen)
    assert.is_true(rawequal(frames[2], seen[2][1]))
    assert.is_true(seen[2][2].isDivider)
    assert.is_nil(frames[2].elementData)
  end)

  it("RK4 over re-orderings no divider frame becomes an entry row, and no entry row a divider", function()
    boot("retail")
    R.buildList()
    local list = { R.ally({ name = "A" }), R.ally({ name = "B" }), R.ally({ name = "C" }) }
    for n = 1, 10 do
      R.dividerAt = n % 4 + 1
      show({ list[n % 3 + 1], list[(n + 1) % 3 + 1], list[(n + 2) % 3 + 1] })
      for _, f in ipairs(R.box:GetFrames()) do
        assert.equals(f:GetElementData().isDivider == true, f.CharacterData == nil)
      end
    end
  end)

  it("RK5 OnEnter owns GameTooltip at ANCHOR_RIGHT with Blizzard's lines and shows it; OnLeave hides it (:139-157)", function()
    boot("retail")
    R.buildList()
    show({ R.ally({ name = "Thrallica", fullName = "Thrallica-ArgentDawn" }), R.ally({ name = "Jaina" }) })
    for _, row in ipairs(R.rows()) do
      row:GetScript("OnEnter")(row)
      local tip = fake.tooltip
      assert.is_true(tip.shown)
      assert.is_true(rawequal(row, tip.owner))
      assert.equals("ANCHOR_RIGHT", tip.anchor)
      assert.equals(row.elementData.characterData.fullName, tip.lines[1][1])
      row:GetScript("OnLeave")(row)
      assert.is_false(tip.shown)
    end
  end)

  it("RK6 pooled rows: scrolling 20 allies reuses frames, Name's width follows each element", function()
    boot("retail")
    R.buildList()
    local list = {}
    for i = 1, 20 do list[i] = R.ally({ name = ("Ally"):rep(i % 5 + 1) .. i }) end
    show(list)
    local before = {}
    for _, r in ipairs(R.rows()) do before[r] = true end
    R.box:SetScrollPercentage(1)
    for _, r in ipairs(R.rows()) do
      assert.is_true(before[r] == true)
      local fs = r.CharacterData.Name
      assert.is_true(math.abs(fs:GetWidth() - math.min(fs:GetUnboundedStringWidth(), 150)) < EPS)
    end
  end)

  for _, c in ipairs({ { "forever", "fullName" }, { "retail", "name" } }) do
    it("RK7 a secret " .. c[2] .. " on " .. c[1] .. ": Blizzard's initializer raises at its math.min, no event for that row", function()
      boot(c[1])
      R.buildList()
      local seen = {}
      R.box:RegisterCallback("OnInitializedFrame", function(_, _, data) seen[#seen + 1] = data end, {})
      local bad = R.ally({ name = "Thrallica" })
      bad.characterData[c[2]] = secret.new("string")
      local good = R.ally({ name = "Jaina" })
      show({ bad, good })
      assert.equals(1, #env.errors)
      env.errors[1] = nil
      assert.equals(1, #seen)
      assert.is_true(rawequal(good, seen[1]))
    end)
  end

  it("RK8 card rows are 364.5 wide at the box's left +10 (TreeListView padding 10 / 7: :546-548); TextHolder 313", function()
    boot("retail")
    R.buildCard()
    showCards({ R.ally({ name = "Thrallica" }) })
    local card = R.cards()[1]
    assert.equals(left(R.cardBox) + 10, left(card))
    assert.equals(364.5, right(card) - left(card))
    assert.equals(313, right(card.TextHolder) - left(card.TextHolder))
    assert.equals(70, card:GetHeight())
  end)

  it("RK9 compact card: Name on TextHolder, Level +6, Class +6; the line on Name's BOTTOMLEFT +1,-4 (:890-970)", function()
    boot("retail")
    R.buildCard()
    showCards({ R.ally({ name = "Thrallica" }) })
    local card = R.cards()[1]
    assert.same({ { "TOPLEFT", card.TextHolder, "TOPLEFT", 0, 0 } }, points(card.Name))
    assert.is_true(math.abs(left(card.Level) - (right(card.Name) + 6)) < EPS)
    assert.is_true(math.abs(left(card.Class) - (right(card.Level) + 6)) < EPS)
    assert.same({ { "TOPLEFT", card.Name, "BOTTOMLEFT", 1, -4 }, { "RIGHT", card.TextHolder, "RIGHT", 0, 0 } },
      points(card.MostRecentInteraction))
    assert.same({ { "TOPLEFT", card.MostRecentInteraction, "BOTTOMLEFT", 0, -4 }, { "RIGHT", card.TextHolder, "RIGHT", 0, 0 } },
      points(card.Location))
  end)

  it("RK9 compact card: a name that fits beside 30 of class keeps its width, the class gets the rest (:922-952)", function()
    boot("retail")
    R.buildCard()
    showCards({ R.ally({ name = "Thrallica Doomhammer", classID = 6 }) })
    local card = R.cards()[1]
    local need = card.Name:GetUnboundedStringWidth()
    assert.is_true(math.abs(card.Name:GetWidth() - need) < EPS)
    local rest = 313 - 12 - card.Level:GetWidth() - need
    assert.is_true(rest < card.Class:GetUnboundedStringWidth())
    assert.is_true(math.abs(card.Class:GetWidth() - rest) < EPS)
  end)

  it("RK9 compact card: a name too wide for the room beside 30 of class gets half the line when the whole class leaves less (:922-934)", function()
    boot("retail")
    R.buildCard()
    showCards({ R.ally({ name = ("Thrallicaxyzabcdefghijklmn"):sub(1, 26), classID = 12 }) })
    local card = R.cards()[1]
    local remaining = 313 - 12 - card.Level:GetWidth()
    assert.is_true(card.Name:GetUnboundedStringWidth() > remaining - 30) -- not the whole name
    assert.is_true(remaining - card.Class:GetUnboundedStringWidth() < 313 * 0.5) -- the class leaves less
    assert.is_true(math.abs(card.Name:GetWidth() - 313 * 0.5) < EPS)
  end)

  it("RK9 the card's line is re-anchored on every initialize; Name's point never is", function()
    boot("retail")
    R.buildCard()
    showCards({ R.ally({ name = "Thrallica" }) })
    local card = R.cards()[1]
    local name = points(card.Name)
    card.MostRecentInteraction:SetPoint("TOPLEFT", card, "TOPLEFT", 50, -50)
    card.MostRecentInteraction:SetPoint("BOTTOMLEFT", card, "BOTTOMLEFT", 0, 0) -- ClearAllPoints takes this too
    showCards({ R.ally({ name = "Jaina" }) })
    assert.same({ { "TOPLEFT", card.Name, "BOTTOMLEFT", 1, -4 }, { "RIGHT", card.TextHolder, "RIGHT", 0, 0 } },
      points(card.MostRecentInteraction))
    assert.same(name, points(card.Name))
  end)

  it("RK10 expanded card: Level on Name's BOTTOMLEFT 0,-4, the line on Level's, StateDisplay after Name (:973-1021)", function()
    boot("retail")
    R.buildCard()
    R.expanded = true
    showCards({ R.ally({ name = "Thrallica", pinned = 1 }) })
    local card = R.cards()[1]
    assert.same({ { "TOPLEFT", card.Name, "BOTTOMLEFT", 0, -4 } }, points(card.Level))
    assert.same({ "TOPLEFT", card.Level, "BOTTOMLEFT", 1, -4 }, { card.MostRecentInteraction:GetPoint(1) })
    assert.same({ { "LEFT", card.Name, "RIGHT", 2, 0 } }, points(card.StateDisplay))
  end)

  it("RK10 the state display: 18 per icon, 3 between, shown only with one (:1206-1237)", function()
    boot("retail")
    R.buildCard()
    showCards({ R.ally({ name = "A" }), R.ally({ name = "B", pinned = 1 }), R.ally({ name = "C", pinned = 1, requested = true }) })
    local cards = R.cards()
    assert.is_false(cards[1].StateDisplay:IsShown())
    assert.equals(0, cards[1].StateDisplay:GetWidth())
    assert.equals(18, cards[2].StateDisplay:GetWidth())
    assert.equals(39, cards[3].StateDisplay:GetWidth())
  end)

  it("RK11 card elements are tree nodes: node:GetData() the ally, card.elementData the ally (:739-746)", function()
    boot("retail")
    R.buildCard()
    local seen = {}
    R.cardBox:RegisterCallback("OnInitializedFrame", function(_, f, data) seen[#seen + 1] = { f, data } end, {})
    local a = R.ally({ name = "Thrallica" })
    showCards({ a }, { headers = true })
    local frames = R.cardBox:GetFrames()
    assert.equals(3, #frames)
    assert.is_truthy(frames[1]:GetElementData():GetData().headerText)
    assert.is_true(frames[2]:GetElementData():GetData().isSpacer)
    assert.is_nil(frames[1].TextHolder)
    assert.is_nil(frames[2].TextHolder)
    assert.is_true(rawequal(a, frames[3]:GetElementData():GetData()))
    assert.is_true(rawequal(a, frames[3].elementData))
    assert.equals(3, #seen)
    assert.is_true(rawequal(frames[2], seen[2][1]))
  end)

  it("RK12 card OnEnter: GameTooltip owned at ANCHOR_RIGHT, minimum width 250, the fullName first, shown (:1054-1070)", function()
    boot("retail")
    R.buildCard()
    showCards({ R.ally({ name = "Thrallica", fullName = "Thrallica-ArgentDawn" }) })
    local card = R.cards()[1]
    card:GetScript("OnEnter")(card)
    local tip = fake.tooltip
    assert.is_true(tip.shown)
    assert.is_true(rawequal(card, tip.owner))
    assert.equals("ANCHOR_RIGHT", tip.anchor)
    assert.equals(250, tip.minWidth)
    assert.equals("Thrallica-ArgentDawn", tip.lines[1][1])
    card:GetScript("OnLeave")(card)
    assert.is_false(tip.shown)
  end)

  -- C_CreatureInfo.GetClassInfo (CreatureInfoDocumentation.lua:11-24, ClassInfo :127-134), as Blizzard's row
  -- calls it for the class text and colour (Templates.lua:321-327, :798-803).
  it("RK13 GetClassInfo: ClassInfo for a known classID, nil for an unknown one", function()
    boot("retail")
    local info = env.C_CreatureInfo.GetClassInfo(1)
    assert.same({ className = "Warrior", classFile = "WARRIOR", classID = 1 }, info)
    assert.equals("DEATHKNIGHT", env.C_CreatureInfo.GetClassInfo(6).classFile)
    assert.is_nil(env.C_CreatureInfo.GetClassInfo(99))
  end)

  it("RK13 the guild list's fake and this one share C_CreatureInfo: either order gives the same answers", function()
    for _, first in ipairs({ "allies", "communities" }) do
      local _
      _, env, fake = ui.load({ files = {}, client = "retail", strict_safe = false })
      local communities = require("spec.helpers.communities")
      if first == "allies" then
        R = allies.install(fake, env); communities.install(fake, env)
      else
        communities.install(fake, env); R = allies.install(fake, env)
      end
      assert.equals("DEMONHUNTER", env.C_CreatureInfo.GetClassInfo(12).classFile, first)
      assert.equals("DRUID", env.C_CreatureInfo.GetClassInfo(11).classFile, first)
      assert.equals("Orc", env.C_CreatureInfo.GetRaceInfo(2).raceName, first)
      assert.is_false(pcall(env.C_CreatureInfo.GetClassInfo, "1"), first)
    end
  end)

  it("RK13 GetClassInfo: classID is a non-nilable number, a secret one raises (AllowedWhenUntainted)", function()
    boot("retail")
    for _, bad in ipairs({ { "nil", nil }, { "string", "1" }, { "table", {} }, { "boolean", true },
      { "secret", secret.new("number") } }) do
      local ok, err = pcall(env.C_CreatureInfo.GetClassInfo, bad[2])
      assert.is_false(ok, bad[1])
      assert.is_truthy(tostring(err):find(bad[1] == "secret" and "secret argument" or "number expected", 1, true), bad[1])
    end
  end)

  it("RK load marks the addons loaded and fires ADDON_LOADED, FriendsFrame first; no card on Forever", function()
    boot("retail")
    local fired = {}
    local f = env.CreateFrame("Frame")
    f:RegisterEvent("ADDON_LOADED")
    f:SetScript("OnEvent", function(_, _, name) fired[#fired + 1] = name end)
    R.load()
    assert.same({ "Blizzard_FriendsFrame", "Blizzard_SocialUI" }, fired)
    assert.is_true(fake.addons.Blizzard_SocialUI)
    boot("forever")
    R.load()
    assert.is_nil(env.SocialUIFrame)
    assert.is_nil(fake.addons.Blizzard_SocialUI)
  end)

  it("RK text scale: the user-scaled fonts read and measure at base x scale, others never (TextSizeManager.lua:52-61)", function()
    boot("retail")
    R.buildCard()
    local card = R.cardBox
    local scaled = card:CreateFontString(nil, "ARTWORK", "UserScaledFontHeader") -- base 16: Fonts.xml:1913-1915
    local plain = card:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
    scaled:SetText("Thrallica")
    plain:SetText("Thrallica")
    local w1, wp = scaled:GetStringWidth(), plain:GetStringWidth()
    local _, h, flags = scaled:GetFont() -- SimpleFontStringAPIDocumentation.lua:121-135
    assert.equals(16, h)
    assert.equals("string", type(flags))
    fake.userFontScale = 1.5
    assert.equals(24, select(2, scaled:GetFont()))
    assert.is_true(math.abs(scaled:GetStringWidth() - w1 * 1.5) < EPS)
    assert.equals(10, select(2, plain:GetFont())) -- GameFontNormalSmall is not user-scaled
    assert.equals(wp, plain:GetStringWidth())
    assert.is_nil(card:CreateFontString(nil, "ARTWORK"):GetFont()) -- no font object, no font
  end)

  it("RK text scale: the card's secondary lines sit lineSpacing x scale under their text (Templates.lua:891, :1008)", function()
    boot("retail")
    R.buildList()
    R.buildCard()
    R.expanded, R.scale = true, 1.5
    showCards({ R.ally({ name = "Thrallica", realm = "Argent Dawn" }) })
    local card = R.cards()[1]
    assert.equals(24, select(2, card.Name:GetFont()))
    local _, _, _, x, y = card.Level:GetPoint(1)
    assert.same({ 0, -6 }, { x, y }) -- 4 x 1.5 under Name
    _, _, _, x, y = card.MostRecentInteraction:GetPoint(1)
    assert.same({ 1, -6 }, { x, y })
    _, _, _, x, y = card.Location:GetPoint(1)
    assert.same({ 0, -6 }, { x, y })
    R.scale = 1
    showCards({ R.ally({ name = "Thrallica", realm = "Argent Dawn" }) })
    _, _, _, x, y = R.cards()[1].Level:GetPoint(1)
    assert.same({ 0, -4 }, { x, y })
  end)
end)
