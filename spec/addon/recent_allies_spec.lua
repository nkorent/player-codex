-- The Recent Allies surfaces (Integrations/Lists/RecentAllies.lua, TASK-036; SOC-002/003/004/005/006/
-- 008/009/011/016; SAFE-009; DR-016) on both clients and Retail's card view, driven through the
-- Recent Allies fakes (spec/helpers/recent_allies.lua). Positions come from fake.rect. Group names
-- here are this file's (groupfinder_retail_spec.lua has its own RA-slot, RA-pool, ...).
local addon = require("spec.helpers.addon")
local allies = require("spec.helpers.recent_allies")
local secret = require("spec.helpers.secret")
local style = require("spec.helpers.marker_style")
local ui = require("spec.helpers.ui")
local guard_ring = require("spec.helpers.guard_ring")

local EPS = 1e-6

local function note(status, comment)
  return { name = "x", status = status, comment = comment or "", created = 1, updated = 1, source = "codex" }
end
local NOTES = {
  forever = {
    ["thrallica doomhammer"] = note("negative", "ninja looted the BoE"),
    ["garrosh hellscream"] = note("positive", "great healer"),
    ["thrallica"] = note("negative", "a first name alone, never hit"),
  },
  retail = {
    ["thrallica-argentdawn"] = note("negative", "ninja looted the BoE"),
    ["garrosh-shatteredhalls"] = note("positive", "great healer"),
    ["jaina-stormrage"] = note("neutral", "kind"),
  },
}
NOTES.retail_ptr = NOTES.retail
-- The noted, unnoted and second noted ally of each client, as R.ally options.
local NOTED = { forever = { name = "Thrallica", fullName = "Thrallica Doomhammer" },
  retail = { name = "Thrallica", realm = "Argent Dawn" } }
local OTHER = { forever = { name = "Jaina", fullName = "Jaina Proudmoore" }, retail = { name = "Jaina", realm = "Doomhammer" } }
local SECOND = { forever = { name = "Garrosh", fullName = "Garrosh Hellscream" },
  retail = { name = "Garrosh", realm = "Shattered Halls" } }
local COMMENT = { forever = "ninja looted the BoE", retail = "ninja looted the BoE" }
local LIST_REGIONS = { "Name", "NameDivider", "Level", "LevelDivider", "Class", "MostRecentInteraction", "Location" }
local CARD_REGIONS = { "Name", "Level", "Class", "StateDisplay", "MostRecentInteraction", "Location" }

local function points(r)
  local out = {}
  for i = 1, r:GetNumPoints() do out[i] = { r:GetPoint(i) } end
  return out
end

describe("the Recent Allies surfaces", function()
  local ns, env, fake, R

  -- Loads the addon with notes, builds the frames (unless opts.late) and logs in.
  local function boot(client, opts)
    opts = opts or {}
    ns, env, fake = ui.load({ client = client, db = { version = 1, client = client, notes = opts.notes or NOTES[client] },
      login = false, locale = opts.locale })
    if opts.regional then fake.regionalNames = true end
    R = allies.install(fake, env)
    if not opts.late then
      R.buildList()
      if client ~= "forever" and not opts.noCard then R.buildCard(opts.card) end
      fake.addons[allies.ADDONS.list] = true
      if client ~= "forever" then fake.addons[allies.ADDONS.card] = true end
    end
    fake.fire("ADDON_LOADED", "PlayerCodex", false)
    fake.fire("PLAYER_LOGIN")
    fake.flush()
  end
  local function show(list)
    R.allies = list
    R.update()
  end
  local function showCards(list, opts)
    R.allies = list
    R.updateCards(opts)
  end
  local function notes()
    local out, inside = {}, false
    for _, line in ipairs(ns.Guard.DebugReport()) do
      if line == "Notes:" then inside = true
      elseif inside and line:sub(1, 4) == "  - " then out[#out + 1] = line:sub(5)
      else inside = false end
    end
    return out
  end
  local function left(w) return (fake.rect(w)) end
  local function right(w) return (select(3, fake.rect(w))) end
  local function middle(w) local _, b, _, t = fake.rect(w); return (b + t) / 2 end
  local function slotOf(row, card)
    local all = { row:GetRegions() }
    local n = card and allies.CARD_REGIONS or allies.ROW_REGIONS
    return { tex = all[n + 1], text = all[n + 2], n = #all - n }
  end
  local function marked(row, card)
    local s = slotOf(row, card)
    return s.n > 0 and (s.tex:IsShown() or s.text:IsShown())
  end
  local function slotLeft(s)
    if s.tex:IsShown() then return left(s.tex) end
    return left(s.text)
  end
  local function slotRight(s)
    local r = s.tex:IsShown() and right(s.tex) or -math.huge
    if s.text:IsShown() then r = math.max(r, right(s.text)) end
    return r
  end
  local function regionsOf(row, card)
    local out = {}
    for _, k in ipairs(card and CARD_REGIONS or LIST_REGIONS) do
      out[k] = card and row[k] or row.CharacterData[k]
    end
    return out
  end
  local function rects(row, card)
    local out = {}
    for k, r in pairs(regionsOf(row, card)) do out[k] = { fake.rect(r) } end
    return out
  end
  -- The rects of the list's (or card view's) rows as Blizzard lays them out, the lists off.
  local function baseOf(card, list, opts)
    ns.Store.SetSetting("listMarkers", false)
    local out = {}
    if card then showCards(list, opts) else show(list) end
    for i, row in ipairs(card and R.cards() or R.rows()) do out[i] = rects(row, card) end
    ns.Store.SetSetting("listMarkers", true)
    return out
  end
  local function lineAt(row, card)
    local line = card and row.MostRecentInteraction or row.CharacterData.MostRecentInteraction
    return { line:GetPoint(1) }
  end
  local function nameAt(row, card)
    return points(card and row.Name or row.CharacterData.Name)
  end

  after_each(function()
    assert.same({}, env.errors)
  end)

  describe("RA-load", function()
    it("RA-load at login on Forever: the list attached once", function()
      boot("forever")
      assert.same({ "ListsRecentAllies" }, ns.Compat.Active())
      assert.equals(1, #R.callbacks())
      fake.fire("ADDON_LOADED", allies.ADDONS.list, false)
      fake.flush()
      assert.equals(1, #R.callbacks())
    end)

    it("RA-load at login on Retail: the list and the card view, each attached once", function()
      boot("retail")
      local active = ns.Compat.Active()
      assert.same({ "ListsRecentAllies", "ListsRecentAlliesCard" }, active)
      assert.equals(1, #R.callbacks(R.box))
      assert.equals(1, #R.callbacks(R.cardBox))
    end)

    it("RA-load on demand: built and loaded after login, each attached once, a second load changes nothing", function()
      boot("retail", { late = true })
      assert.same({}, ns.Compat.Active())
      R.load()
      fake.flush()
      assert.same({ "ListsRecentAllies", "ListsRecentAlliesCard" }, ns.Compat.Active())
      fake.fire("ADDON_LOADED", allies.ADDONS.list, false)
      fake.fire("ADDON_LOADED", allies.ADDONS.card, false)
      fake.flush()
      assert.equals(1, #R.callbacks(R.box))
      assert.equals(1, #R.callbacks(R.cardBox))
    end)

    it("RA-load a social window without the Recent Allies tab: the card view's note, the list attached", function()
      boot("retail", { card = { unsupported = true } })
      assert.same({ "ListsWho adapter off: WhoFrame.ScrollBox is missing",
        "ListsRecentAlliesCard adapter off: SocialUIFrame.RecentAlliesList.ScrollBox is missing" }, notes())
      assert.same({ "ListsRecentAllies" }, ns.Compat.Active())
    end)

    it("RA-load Blizzard_FriendsFrame loaded without RecentAlliesFrame: the list's note names it", function()
      boot("forever", { late = true })
      fake.addons[allies.ADDONS.list] = true
      fake.fire("ADDON_LOADED", allies.ADDONS.list, false)
      fake.flush()
      assert.same({ "ListsRecentAllies adapter off: RecentAlliesFrame.List.ScrollBox is missing" }, notes())
    end)

    it("RA-load Retail with Blizzard_SocialUI loaded and no SocialUIFrame: the card view's note", function()
      boot("retail", { noCard = true })
      fake.fire("ADDON_LOADED", allies.ADDONS.card, false)
      fake.flush()
      local found = false
      for _, n in ipairs(notes()) do
        if n == "ListsRecentAlliesCard adapter off: SocialUIFrame.RecentAlliesList.ScrollBox is missing" then found = true end
      end
      assert.is_true(found)
    end)

    it("RA-load Forever with a social window and Blizzard_SocialUI loaded: no card view (PRD 3.16)", function()
      boot("forever")
      R.buildCard()
      fake.addons[allies.ADDONS.card] = true
      fake.fire("ADDON_LOADED", allies.ADDONS.card, false)
      fake.flush()
      assert.equals(0, #R.callbacks(R.cardBox))
      assert.same({}, notes())
      assert.same({ "ListsRecentAllies" }, ns.Compat.Active())
    end)
  end)

  for _, client in ipairs({ "forever", "retail" }) do
    describe("RA-" .. client, function()
      local function list()
        return { R.ally(NOTED[client]), R.ally(OTHER[client]), R.ally(SECOND[client]) }
      end

      it("RA-" .. client .. " icon only: the slot where the name started, Name +20, the interaction line unmoved", function()
        boot(client)
        style.set(ns, true, false)
        R.dividerAt = 3
        local base = baseOf(false, list())
        show(list())
        local rows = R.rows()
        local row, d = rows[1], rows[1].CharacterData
        local s = slotOf(row)
        assert.is_true(s.tex:IsShown())
        assert.is_false(s.text:IsShown())
        assert.same({ 16, 16 }, { s.tex:GetSize() })
        assert.is_true(math.abs(left(s.tex) - base[1].Name[1]) < EPS)
        assert.is_true(math.abs(middle(s.tex) - middle(d.Name)) < EPS)
        assert.is_true(math.abs(left(d.Name) - (base[1].Name[1] + 16 + 4)) < EPS)
        local now = rects(row)
        assert.same(base[1].MostRecentInteraction, now.MostRecentInteraction)
        assert.same(base[1].Location, now.Location)
        assert.equals(base[1].Class[3], now.Class[3])
        assert.is_false(fake.textLayout(d.Class).truncated)
        for _, k in ipairs({ "NameDivider", "Level", "LevelDivider" }) do
          assert.is_true(math.abs(now[k][1] - (base[1][k][1] + 20)) < EPS, k)
        end
        assert.is_false(marked(rows[2]))
        assert.same(base[2], rects(rows[2]))
        assert.is_true(marked(rows[3]))
      end)

      for _, mode in ipairs({ style.MODES[2], style.MODES[3] }) do
        it("RA-" .. client .. " " .. mode[1] .. ": the word in the lifted hue, Name moved by the slot and the gap", function()
          boot(client)
          style.set(ns, mode[2], mode[3])
          local base = baseOf(false, list())
          show(list())
          local row = R.rows()[1]
          local s = slotOf(row)
          assert.is_true(s.text:IsShown())
          assert.same(style.BYTES.negative, style.bytes(s.text:GetTextColor()))
          assert.equals(mode[2], s.tex:IsShown())
          assert.is_true(math.abs(slotLeft(s) - base[1].Name[1]) < EPS)
          local width = slotRight(s) - slotLeft(s)
          assert.is_true(math.abs(left(row.CharacterData.Name) - (base[1].Name[1] + width + 4)) < EPS)
          assert.same(base[1].MostRecentInteraction, rects(row).MostRecentInteraction)
        end)
      end

      it("RA-" .. client .. " the divider frame gets no slot and raises nothing", function()
        boot(client)
        R.dividerAt = 2
        show(list())
        local divider = R.box:GetFrames()[2]
        assert.is_true(divider:GetElementData().isDivider)
        assert.equals(0, #{ divider:GetRegions() })
        assert.same({}, ns.Guard.Errors())
      end)

      it("RA-" .. client .. " a callback writes only Name's point and the line's point of Blizzard's regions", function()
        boot(client)
        show(list())
        local row = R.rows()[1]
        local d = row.CharacterData
        local spies = {}
        local regions = { OnlineStatusIcon = row.OnlineStatusIcon, PartyButton = row.PartyButton,
          StateIconContainer = row.StateIconContainer, CharacterData = d }
        for _, k in ipairs(LIST_REGIONS) do regions[k] = d[k] end
        for k, r in pairs(regions) do
          for _, m in ipairs({ "SetPoint", "ClearAllPoints", "SetWidth", "SetSize", "SetText", "Show", "Hide",
            "SetShown", "SetHeight", "SetTextColor", "SetAllPoints" }) do
            spies[k .. ":" .. m] = ui.spy(r, m)
          end
        end
        local cb = R.callbacks()[1]
        cb.func(cb.owner, row, row:GetElementData())
        local used = {}
        for k, sp in pairs(spies) do if sp.n > 0 then used[#used + 1] = k .. "=" .. sp.n end end
        table.sort(used)
        assert.same({ "MostRecentInteraction:SetPoint=1", "Name:SetPoint=1" }, used)
      end)

      it("RA-" .. client .. " hover: Blizzard's lines, then the gap, the label and the comment", function()
        boot(client)
        show(list())
        local rows = R.rows()
        fake.hover(rows[1])
        local tip = fake.tooltip
        assert.is_true(tip:IsShown() and tip:IsOwned(rows[1]))
        assert.equals(rows[1].elementData.characterData.fullName, tip.lines[1][1])
        assert.equals(" ", tip.lines[4][1])
        assert.equals(ns.L["Player Codex"], tip.lines[5].right)
        assert.equals(COMMENT[client], tip.lines[6][1])
        fake.hover(rows[2])
        assert.equals(3, #tip.lines)
      end)

      it("RA-" .. client .. " a Name another addon gave a second point first: no slot, no write", function()
        boot(client)
        show({ R.ally(OTHER[client]) })
        local d = R.rows()[1].CharacterData
        d.Name:SetPoint("RIGHT", d, "RIGHT", -100, 0)
        local before = { nameAt(R.rows()[1]), lineAt(R.rows()[1]) }
        show({ R.ally(NOTED[client]) })
        assert.is_false(marked(R.rows()[1]))
        assert.same(before, { nameAt(R.rows()[1]), lineAt(R.rows()[1]) })
      end)

      it("RA-" .. client .. " an interaction line another addon hung elsewhere first: no slot, no write", function()
        boot(client)
        show({ R.ally(OTHER[client]) })
        local d = R.rows()[1].CharacterData
        d.MostRecentInteraction:SetPoint("TOPLEFT", d, "TOPLEFT", 0, -15)
        local before = { nameAt(R.rows()[1]), lineAt(R.rows()[1]) }
        show({ R.ally(NOTED[client]) })
        assert.is_false(marked(R.rows()[1]))
        assert.same(before, { nameAt(R.rows()[1]), lineAt(R.rows()[1]) })
      end)
    end)
  end

  it("RA-forever a fullName without a surname gets no slot", function()
    boot("forever")
    show({ R.ally({ name = "Thrallica", fullName = "Thrallica" }) })
    assert.is_false(marked(R.rows()[1]))
  end)

  describe("RA-retail keys", function()
    for _, c in ipairs({ { "Garrosh", "Shattered Halls", true }, { "Garrosh", "Doomhammer", false },
      { "Thrallica", "", true }, { "Thrallica", "Argent Dawn", true }, { "Thrallica", "Shattered Halls", false } }) do
      it(("RA-retail %s of %q is %s"):format(c[1], c[2], c[3] and "marked" or "not marked"), function()
        boot("retail")
        show({ R.ally({ name = c[1], realm = c[2] }) })
        assert.equals(c[3], marked(R.rows()[1]))
      end)
    end

    it("RA-retail with regional names on (Name shows fullName) the key still comes from name and realmName", function()
      boot("retail_ptr", { regional = true })
      show({ R.ally({ name = "Garrosh", fullName = "Garrosh-ShatteredHalls", realm = "Shattered Halls" }),
        R.ally({ name = "Garrosh", fullName = "Garrosh-Doomhammer", realm = "Doomhammer" }) })
      local rows = R.rows()
      assert.equals("|cffffd200Garrosh-ShatteredHalls|r", rows[1].CharacterData.Name:GetText())
      assert.is_true(marked(rows[1]))
      assert.is_false(marked(rows[2]))
    end)
  end)

  describe("RA-card", function()
    local function cards()
      return { R.ally({ name = "Thrallica", realm = "Argent Dawn" }), R.ally({ name = "Jaina", realm = "Doomhammer" }) }
    end

    for _, mode in ipairs(style.MODES) do
      it("RA-card " .. mode[1] .. ": the slot where the name started, the line unmoved, the chain inside TextHolder", function()
        boot("retail")
        style.set(ns, mode[2], mode[3])
        local base = baseOf(true, cards(), { headers = true })
        showCards(cards(), { headers = true })
        local card = R.cards()[1]
        local s = slotOf(card, true)
        assert.equals(mode[2], s.tex:IsShown())
        if mode[2] then assert.same({ 16, 16 }, { s.tex:GetSize() }) end
        if mode[3] then assert.same(style.BYTES.negative, style.bytes(s.text:GetTextColor())) end
        assert.is_true(math.abs(slotLeft(s) - base[1].Name[1]) < EPS)
        local width = slotRight(s) - slotLeft(s)
        assert.is_true(math.abs(left(card.Name) - (base[1].Name[1] + width + 4)) < EPS)
        local now = rects(card, true)
        assert.same(base[1].MostRecentInteraction, now.MostRecentInteraction)
        assert.same(base[1].Location, now.Location)
        assert.is_true(right(card.Class) <= right(card.TextHolder) + EPS)
        assert.is_false(marked(R.cards()[2], true))
        assert.same(base[2], rects(R.cards()[2], true))
      end)
    end

    it("RA-card a callback writes only Name's point and the line's point of the card's regions", function()
      boot("retail")
      showCards(cards())
      local card = R.cards()[1]
      local spies = {}
      for _, k in ipairs({ "Background", "PresenceHolder", "PartyButton", "TextHolder", "StateDisplay", "Name", "Level",
        "Class", "MostRecentInteraction", "Location" }) do
        for _, m in ipairs({ "SetPoint", "ClearAllPoints", "SetWidth", "SetSize", "SetText", "Show", "Hide", "SetShown",
          "SetHeight", "SetTextColor", "SetAllPoints" }) do
          spies[k .. ":" .. m] = ui.spy(card[k], m)
        end
      end
      local cb = R.callbacks(R.cardBox)[1]
      cb.func(cb.owner, card, card:GetElementData())
      local used = {}
      for k, sp in pairs(spies) do if sp.n > 0 then used[#used + 1] = k .. "=" .. sp.n end end
      table.sort(used)
      assert.same({ "MostRecentInteraction:SetPoint=1", "Name:SetPoint=1" }, used)
    end)

    it("RA-card the callback run three times without an update leaves one shift", function()
      boot("retail")
      showCards(cards())
      local card = R.cards()[1]
      local name, line, at = nameAt(card, true), lineAt(card, true), left(slotOf(card, true).tex)
      local cb = R.callbacks(R.cardBox)[1]
      for _ = 1, 3 do cb.func(cb.owner, card, card:GetElementData()) end
      assert.same(name, nameAt(card, true))
      assert.same(line, lineAt(card, true))
      assert.equals(at, left(slotOf(card, true).tex))
    end)

    it("RA-card three updates (Blizzard re-anchors the line each time) leave the same layout", function()
      boot("retail")
      showCards(cards())
      local card = R.cards()[1]
      local first = rects(card, true)
      for _ = 1, 3 do showCards(cards()) end
      assert.same(first, rects(card, true))
    end)

    -- The expanded layout (a text size above the default, Templates.lua:973-1028): Level hangs from
    -- Name's BOTTOMLEFT and the line from Level's, so Name's shift carries Level and Class (owner,
    -- 2026-12-04); the line's counter-anchor, now on Level, keeps the line and Location in place.
    it("RA-card expanded: the slot where the name started, Level and Class moved with it, the line and Location kept; hover notes", function()
      boot("retail")
      R.expanded = true
      local base = baseOf(true, cards())
      showCards(cards())
      local card = R.cards()[1]
      assert.is_true(marked(card, true))
      local s = slotOf(card, true)
      assert.is_true(math.abs(slotLeft(s) - base[1].Name[1]) < EPS)
      local shift = left(card.Name) - base[1].Name[1]
      assert.is_true(math.abs(shift - (slotRight(s) - slotLeft(s) + 4)) < EPS)
      local now = rects(card, true)
      assert.is_true(math.abs(now.Level[1] - (base[1].Level[1] + shift)) < EPS)
      assert.is_true(math.abs(now.Class[1] - (base[1].Class[1] + shift)) < EPS)
      assert.same(base[1].Class[3], now.Class[3])
      assert.is_false(fake.textLayout(card.Class).truncated)
      assert.same(base[1].MostRecentInteraction, now.MostRecentInteraction)
      assert.same(base[1].Location, now.Location)
      assert.same({ "TOPLEFT", card.Level, "BOTTOMLEFT", 1 - shift, -4 }, lineAt(card, true))
      assert.same(base[2], rects(R.cards()[2], true))
      fake.hover(card)
      assert.equals("ninja looted the BoE", fake.tooltip.lines[#fake.tooltip.lines][1])
    end)

    -- Owner, 2026-12-05: the expanded card's icon scales with its text. Blizzard sets the text scale by
    -- SetFontHeight(base x scale) on each user-scaled font object (TextSizeManager.lua:52-61, the
    -- header font's base 16: Fonts.xml:1913-1915) and the card's own offsets by GetScaledValue (:125-127,
    -- Templates.lua:1008); the addon reads the card's Name font height (FontString:GetFont, the second
    -- value: SimpleFontStringAPIDocumentation.lua:121-135), 16 at scale 1.
    for _, case in ipairs({ { 1, 16 }, { 1.2, 19.2 }, { 1.5, 24 } }) do
      it("RA-card expanded at text scale " .. case[1] .. ": the icon is " .. case[2] .. ", the shift is the icon and the gap", function()
        boot("retail")
        R.expanded, R.scale = true, case[1]
        local base = baseOf(true, cards())
        showCards(cards())
        local card = R.cards()[1]
        local s = slotOf(card, true)
        assert.is_true(marked(card, true))
        assert.same({ case[2], case[2] }, { s.tex:GetSize() })
        local shift = left(card.Name) - base[1].Name[1]
        assert.is_true(math.abs(shift - (case[2] + 4)) < EPS, "the shift " .. shift)
        local now = rects(card, true)
        assert.is_true(math.abs(now.Level[1] - (base[1].Level[1] + shift)) < EPS)
        assert.same(base[1].MostRecentInteraction, now.MostRecentInteraction) -- the line and Location kept
        assert.same(base[1].Location, now.Location)
        -- Blizzard's lineSpacing 4 and indent 1 scaled by the same text scale (Templates.lua:1008, :891)
        local l = lineAt(card, true)
        assert.is_true(math.abs(l[5] - (-4 * case[1])) < 0.001)
        assert.is_true(math.abs(l[4] - (1 - shift)) < 0.001)
      end)
    end

    it("RA-card the compact card keeps the icon at 16 whatever its font reads; an unreadable height too", function()
      boot("retail")
      R.scale = 0.9 -- below the default: still the compact layout
      showCards(cards())
      assert.same({ 16, 16 }, { slotOf(R.cards()[1], true).tex:GetSize() })
      R.scale = 1.2 -- the header font reads larger, but a compact card is the default-size card
      R.expanded = false
      showCards(cards())
      assert.same({ 16, 16 }, { slotOf(R.cards()[1], true).tex:GetSize() })
      R.expanded, R.scale = true, 1
      showCards(cards())
      local card = R.cards()[1]
      local h = secret.new("number")
      local real = card.Name.GetFont
      card.Name.GetFont = function() return "font", h, "" end -- a secret height: the default size, nothing raised
      local cb = R.callbacks(R.cardBox)[1]
      cb.func(cb.owner, card, card:GetElementData())
      assert.same({ 16, 16 }, { slotOf(card, true).tex:GetSize() })
      assert.is_true(fake.secretCalls.vetted(h))
      for _, big in ipairs({ 32, 33, 100, math.huge }) do -- at most twice the default, whatever the font reads
        card.Name.GetFont = function() return "font", big, "" end
        cb.func(cb.owner, card, card:GetElementData())
        assert.same({ 32, 32 }, { slotOf(card, true).tex:GetSize() }, tostring(big))
      end
      for _, bad in ipairs({ 0, -5, 8, 16, 0 / 0, "big" }) do -- no larger than the default: the default size
        card.Name.GetFont = function() return "font", bad, "" end
        cb.func(cb.owner, card, card:GetElementData())
        assert.same({ 16, 16 }, { slotOf(card, true).tex:GetSize() }, tostring(bad))
      end
      card.Name.GetFont = real
    end)

    it("RA-card expanded: the callback writes only Name's point and the line's point; three runs leave one shift", function()
      boot("retail")
      R.expanded = true
      showCards(cards())
      local card = R.cards()[1]
      local name, line = nameAt(card, true), lineAt(card, true)
      local spies = {}
      for _, k in ipairs({ "Background", "PresenceHolder", "PartyButton", "TextHolder", "StateDisplay", "Name", "Level",
        "Class", "MostRecentInteraction", "Location" }) do
        for _, m in ipairs({ "SetPoint", "ClearAllPoints", "SetWidth", "SetSize", "SetText", "Show", "Hide", "SetShown",
          "SetHeight", "SetTextColor", "SetAllPoints" }) do
          spies[k .. ":" .. m] = ui.spy(card[k], m)
        end
      end
      local cb = R.callbacks(R.cardBox)[1]
      for _ = 1, 3 do cb.func(cb.owner, card, card:GetElementData()) end
      local used = {}
      for k, sp in pairs(spies) do if sp.n > 0 then used[#used + 1] = k .. "=" .. sp.n end end
      table.sort(used)
      assert.same({ "MostRecentInteraction:SetPoint=3", "Name:SetPoint=3" }, used)
      assert.same(name, nameAt(card, true))
      assert.same(line, lineAt(card, true))
    end)

    it("RA-card a pooled card switching layouts, marked both ways: each draw as a fresh one, no stale shift or counter-anchor", function()
      boot("retail")
      local function fresh()
        ns.Store.SetSetting("listMarkers", false)
        ns.Store.SetSetting("listMarkers", true)
        showCards(cards())
        return rects(R.cards()[1], true), { left(slotOf(R.cards()[1], true).tex) }, lineAt(R.cards()[1], true)
      end
      for _, order in ipairs({ { false, true, false }, { true, false, true } }) do
        R.expanded = order[1]
        showCards(cards())
        for _, expanded in ipairs({ order[2], order[3] }) do
          R.expanded = expanded
          showCards(cards())
          local card = R.cards()[1]
          assert.is_true(marked(card, true))
          local got = { rects(card, true), { left(slotOf(card, true).tex) }, lineAt(card, true) }
          local want = { fresh() }
          assert.same(want, got)
        end
      end
    end)

    it("RA-card a pooled card switching layouts to an unnoted ally: Name and the line exactly as Blizzard put them", function()
      for _, from in ipairs({ false, true }) do
        boot("retail")
        R.expanded = from
        showCards(cards())
        local card = R.cards()[1]
        assert.is_true(marked(card, true))
        R.expanded = not from
        showCards({ R.ally(OTHER.retail) })
        assert.is_false(marked(card, true))
        assert.same({ { "TOPLEFT", card.TextHolder, "TOPLEFT", 0, 0 } }, nameAt(card, true))
        assert.same({ "TOPLEFT", from and card.Name or card.Level, "BOTTOMLEFT", 1, -4 }, lineAt(card, true))
      end
    end)

    it("RA-card expanded: a Level another addon hung elsewhere: no slot, the line put back on Level as Blizzard hung it", function()
      boot("retail")
      R.expanded = true
      showCards(cards())
      local card = R.cards()[1]
      assert.is_true(marked(card, true))
      card.Level:ClearAllPoints()
      card.Level:SetPoint("TOPLEFT", card.TextHolder, "TOPLEFT", 0, -30)
      local cb = R.callbacks(R.cardBox)[1]
      cb.func(cb.owner, card, card:GetElementData())
      assert.is_false(marked(card, true))
      assert.same({ { "TOPLEFT", card.TextHolder, "TOPLEFT", 0, 0 } }, nameAt(card, true))
      assert.same({ "TOPLEFT", card.Level, "BOTTOMLEFT", 1, -4 }, lineAt(card, true))
    end)

    it("RA-card a line another addon hung elsewhere after our shift: no slot, Name back, the line left as it was left", function()
      for _, expanded in ipairs({ false, true }) do
        boot("retail")
        R.expanded = expanded
        showCards(cards())
        local card = R.cards()[1]
        assert.is_true(marked(card, true))
        for _, at in ipairs({ { card, "TOPLEFT" }, { card.TextHolder, "BOTTOMLEFT" } }) do
          showCards(cards())
          assert.is_true(marked(card, true))
          card.MostRecentInteraction:SetPoint("TOPLEFT", at[1], at[2], 30, -40)
          local cb = R.callbacks(R.cardBox)[1]
          cb.func(cb.owner, card, card:GetElementData())
          assert.is_false(marked(card, true))
          assert.same({ { "TOPLEFT", card.TextHolder, "TOPLEFT", 0, 0 } }, nameAt(card, true))
          assert.same({ "TOPLEFT", at[1], at[2], 30, -40 }, lineAt(card, true))
        end
      end
    end)

    it("RA-card expanded: a Level another addon hung from Name's TOPRIGHT (not Blizzard's expanded row): no slot", function()
      boot("retail")
      R.expanded = true
      showCards(cards())
      local card = R.cards()[1]
      assert.is_true(marked(card, true))
      card.Level:ClearAllPoints()
      card.Level:SetPoint("TOPLEFT", card.Name, "TOPRIGHT", 6, 0)
      local cb = R.callbacks(R.cardBox)[1]
      cb.func(cb.owner, card, card:GetElementData())
      assert.is_false(marked(card, true))
      assert.same({ { "TOPLEFT", card.TextHolder, "TOPLEFT", 0, 0 } }, nameAt(card, true))
    end)

    it("RA-card expanded: a pinned ally whose long name leaves little room: the state icons stay inside TextHolder", function()
      local long = ("Thrallicaxyzabcdefghijklmnopqrs"):sub(1, 30)
      boot("retail", { notes = { [long:lower() .. "-argentdawn"] = note("negative", "x") } })
      style.set(ns, true, true)
      R.expanded = true
      local a = { name = long, realm = "Argent Dawn", pinned = 1 }
      local base = baseOf(true, { R.ally(a) })[1]
      local free = right(R.cards()[1].TextHolder) - base.StateDisplay[3]
      assert.is_true(free > 16 + 4 and free < 16 + 4 + 20, "the name's row binds: " .. free)
      showCards({ R.ally(a) })
      local card = R.cards()[1]
      assert.is_true(marked(card, true))
      assert.is_true(right(card.StateDisplay) <= right(card.TextHolder) + EPS)
    end)

    it("RA-card expanded: the slot within 40% of the name's row less the state icons", function()
      boot("retail")
      local wide = ("\231\149\140"):rep(12) -- the longest custom word, 12 wide characters
      style.set(ns, false, true)
      style.custom(ns, { positive = wide, neutral = wide, negative = wide })
      R.expanded = true
      local a = { name = "Thrallica", realm = "Argent Dawn", pinned = 1 }
      local base = baseOf(true, { R.ally(a) })[1]
      local bound = 0.4 * (right(R.cards()[1].TextHolder) - left(R.cards()[1].TextHolder)
        - (base.StateDisplay[3] - base.Name[3]))
      showCards({ R.ally(a) })
      local s = slotOf(R.cards()[1], true)
      local span = slotRight(s) - slotLeft(s)
      assert.is_true(span <= bound + EPS, span .. " within " .. bound)
      assert.is_true(span > bound - 10, "the bound binds: " .. span)
    end)

    it("RA-card the card's Level or the expanded Class's text width unreadable: no slot, vetted, nothing raised", function()
      boot("retail")
      showCards(cards())
      local card = R.cards()[1]
      local cb = R.callbacks(R.cardBox)[1]
      local lv = secret.new("string")
      local stub = setmetatable({ Level = lv }, { __index = card })
      local before = nameAt(card, true)
      cb.func(cb.owner, stub, card:GetElementData())
      assert.same(before, nameAt(card, true)) -- no record, no write for a card whose Level is unreadable
      assert.is_true(fake.secretCalls.vetted(lv))
      R.expanded = true
      showCards(cards())
      local w = secret.new("number")
      card.Class.GetUnboundedStringWidth = function() return w end
      cb.func(cb.owner, card, card:GetElementData())
      assert.is_false(marked(card, true))
      assert.is_true(fake.secretCalls.vetted(w))
      assert.same({}, ns.Guard.Errors())
    end)

    it("RA-card a pinned ally whose class leaves no room gets no slot; one with room keeps the state icons inside", function()
      boot("retail")
      showCards({ R.ally({ name = "Thrallica", realm = "Argent Dawn", classID = 12, pinned = 1, requested = true }) })
      local tight = R.cards()[1]
      local free = right(tight.TextHolder) - right(tight.StateDisplay)
      assert.is_true(free < 16)
      assert.is_false(marked(tight, true))
      showCards({ R.ally({ name = "Thrallica", realm = "Argent Dawn", pinned = 1 }) })
      local card = R.cards()[1]
      assert.is_true(marked(card, true))
      assert.is_true(card.StateDisplay:IsShown())
      assert.is_true(right(card.StateDisplay) <= right(card.TextHolder) + EPS)
    end)

    it("RA-card hover: the note block after Blizzard's lines; the minimum width stays 250", function()
      boot("retail")
      showCards(cards())
      fake.hover(R.cards()[1])
      local tip = fake.tooltip
      assert.equals("Thrallica", tip.lines[1][1])
      assert.equals(" ", tip.lines[3][1])
      assert.equals(ns.L["Player Codex"], tip.lines[4].right)
      assert.equals("ninja looted the BoE", tip.lines[5][1])
      assert.equals(250, tip.minWidth)
    end)
  end)

  describe("RA-pool", function()
    for _, client in ipairs({ "forever", "retail" }) do
      it("RA-pool " .. client .. ": a reused row gets Blizzard's anchors back, and never another player's marker or note", function()
        boot(client)
        local A, B, C = R.ally(NOTED[client]), R.ally(OTHER[client]), R.ally(SECOND[client])
        R.dividerAt = 3
        show({ A, B, C })
        local rows = R.rows()
        local first = rows[1]
        assert.is_true(marked(first))
        show({ B, A, C })
        rows = R.rows()
        assert.is_true(rawequal(first, rows[1]))
        assert.is_false(marked(rows[1]))
        assert.same({ { "TOPLEFT", rows[1].CharacterData, "TOPLEFT", 0, 0 } }, nameAt(rows[1]))
        assert.same({ "TOPLEFT", rows[1].CharacterData.Name, "BOTTOMLEFT", 0, -1 }, lineAt(rows[1]))
        assert.is_true(marked(rows[2]))
        fake.hover(rows[2])
        assert.equals(COMMENT[client], fake.tooltip.lines[#fake.tooltip.lines][1])
        show({ C, A, B })
        rows = R.rows()
        assert.is_true(marked(rows[1]))
        fake.hover(rows[1])
        assert.equals("great healer", fake.tooltip.lines[#fake.tooltip.lines][1])
      end)
    end

    it("RA-pool a row whose free room is the bound keeps the same slot over three updates (list and card)", function()
      local notes = { ["thrallicaxyzabcdefg-argentdawn"] = note("negative", "x"), ["thrallicaxyzab-argentdawn"] = note("negative", "x") }
      boot("retail", { notes = notes })
      style.set(ns, true, true)
      local ally, cardAlly = { name = "Thrallicaxyzabcdefg", realm = "Argent Dawn", classID = 6 },
        { name = "Thrallicaxyzab", realm = "Argent Dawn", classID = 1 }
      local base = baseOf(false, { R.ally(ally) })[1]
      local free = base.Class[3] - base.Class[1] - R.rows()[1].CharacterData.Class:GetUnboundedStringWidth()
      assert.is_true(free > 16 + 2 and free < 60, "the row's free room is the bound: " .. free)
      show({ R.ally(ally) })
      local row = R.rows()[1]
      local first = { left(row.CharacterData.Name), slotRight(slotOf(row)), slotOf(row).text:IsShown() }
      assert.is_true(marked(row))
      for _ = 1, 3 do show({ R.ally(ally) }) end
      assert.same(first, { left(row.CharacterData.Name), slotRight(slotOf(row)), slotOf(row).text:IsShown() })
      local cardBase = baseOf(true, { R.ally(cardAlly) })[1]
      local card = R.cards()[1]
      local cardFree = right(card.TextHolder) - cardBase.Class[3]
      assert.is_true(cardFree > 16 + 2 and cardFree < 62.6, "the card's free room is the bound: " .. cardFree)
      showCards({ R.ally(cardAlly) })
      first = { left(card.Name), slotRight(slotOf(card, true)) }
      assert.is_true(marked(card, true))
      for _ = 1, 3 do showCards({ R.ally(cardAlly) }) end
      assert.same(first, { left(card.Name), slotRight(slotOf(card, true)) })
    end)

    it("RA-pool an expanded card bound by its Level and Class row, or by its name's row, keeps the same slot over three updates", function()
      local long = ("Thrallicaxyzabcdefghijklmnopqrs"):sub(1, 31)
      local notes = { ["thra-argentdawn"] = note("negative", "x"), [long:lower() .. "-argentdawn"] = note("negative", "x") }
      boot("retail", { notes = notes })
      finally(function() allies.CLASSES[150] = nil end)
      allies.CLASSES[150] = ("W"):rep(22)
      style.set(ns, true, true)
      R.expanded = true
      for _, c in ipairs({ { "class", { name = "Thra", realm = "Argent Dawn", classID = 150 } },
        { "name", { name = long, realm = "Argent Dawn", classID = 1 } } }) do
        local base = baseOf(true, { R.ally(c[2]) })[1]
        local holder = R.cards()[1].TextHolder
        local free = c[1] == "class" and (base.Class[3] - base.Class[1] - R.cards()[1].Class:GetUnboundedStringWidth())
          or (right(holder) - base.Name[3])
        assert.is_true(free > 16 + 4 and free < 0.4 * 313 - 20, c[1] .. " row binds: " .. free)
        showCards({ R.ally(c[2]) })
        local card = R.cards()[1]
        assert.is_true(marked(card, true), c[1])
        local first = { left(card.Name), slotRight(slotOf(card, true)) }
        for _ = 1, 3 do showCards({ R.ally(c[2]) }) end
        assert.same(first, { left(card.Name), slotRight(slotOf(card, true)) }, c[1])
        assert.is_false(fake.textLayout(card.Class).truncated, c[1])
      end
    end)

    it("RA-pool paused twice (the setting off, then a restriction): Name and the line are each written back once", function()
      for _, card in ipairs({ false, true }) do
        boot("retail")
        local row
        if card then
          showCards({ R.ally(NOTED.retail) })
          row = R.cards()[1]
        else
          show({ R.ally(NOTED.retail) })
          row = R.rows()[1]
        end
        assert.is_true(marked(row, card))
        local name = card and row.Name or row.CharacterData.Name
        local line = card and row.MostRecentInteraction or row.CharacterData.MostRecentInteraction
        local nameSet, lineSet = ui.spy(name, "SetPoint"), ui.spy(line, "SetPoint")
        ns.Store.SetSetting("listMarkers", false)
        fake.changeRestriction(env.Enum.AddOnRestrictionType.Chat, true)
        fake.flush()
        assert.equals(1, nameSet.n, card and "card" or "list")
        assert.equals(1, lineSet.n, card and "card" or "list")
        fake.changeRestriction(env.Enum.AddOnRestrictionType.Chat, false)
        fake.flush()
      end
    end)

    it("RA-pool paused: every slot hidden and every point back at once; hovering adds nothing; back on waits", function()
      boot("retail")
      show({ R.ally(NOTED.retail) })
      showCards({ R.ally(NOTED.retail) })
      local row, card = R.rows()[1], R.cards()[1]
      ns.Store.SetSetting("listMarkers", false)
      assert.is_false(marked(row))
      assert.is_false(marked(card, true))
      assert.same({ { "TOPLEFT", row.CharacterData, "TOPLEFT", 0, 0 } }, nameAt(row))
      assert.same({ "TOPLEFT", row.CharacterData.Name, "BOTTOMLEFT", 0, -1 }, lineAt(row))
      assert.same({ { "TOPLEFT", card.TextHolder, "TOPLEFT", 0, 0 } }, nameAt(card, true))
      assert.same({ "TOPLEFT", card.Name, "BOTTOMLEFT", 1, -4 }, lineAt(card, true))
      fake.hover(row)
      assert.equals(3, #fake.tooltip.lines)
      ns.Store.SetSetting("listMarkers", true)
      assert.is_false(marked(row))
      show({ R.ally(NOTED.retail) })
      assert.is_true(marked(row))
    end)

    for _, client in ipairs({ "forever", "retail" }) do
      it("RA-pool " .. client .. ": scrolling 30 allies never leaves a stale marker", function()
        boot(client)
        local list = {}
        local function noted(i) return i % 3 == 0 end
        for i = 1, 30 do
          if noted(i) then list[i] = R.ally(NOTED[client])
          else list[i] = R.ally({ name = "Ally" .. i, fullName = "Ally" .. i .. " Nobody", realm = "Doomhammer" }) end
          list[i].index = i
        end
        show(list)
        if client == "retail" then showCards(list) end
        local seen = 0
        for step = 0, 10 do
          R.box:SetScrollPercentage(step / 10)
          for _, row in ipairs(R.rows()) do
            assert.equals(noted(row.elementData.index), marked(row))
            if marked(row) then seen = seen + 1 end
          end
          if client == "retail" then
            R.cardBox:SetScrollPercentage(step / 10)
            for _, card in ipairs(R.cards()) do assert.equals(noted(card.elementData.index), marked(card, true)) end
          end
        end
        assert.is_true(seen > 0)
      end)
    end
  end)

  describe("RA-moved (another addon moves Name after our shift)", function()
    it("RA-moved a Name re-anchored after our shift is the new baseline, not overwritten", function()
      boot("retail")
      show({ R.ally(NOTED.retail) })
      local row = R.rows()[1]
      local d = row.CharacterData
      d.Name:SetPoint("TOPLEFT", d, "TOPLEFT", 8, 0)
      show({ R.ally(NOTED.retail) })
      assert.is_true(marked(row))
      assert.same({ { "TOPLEFT", d, "TOPLEFT", 8 + 20, 0 } }, nameAt(row))
      assert.same({ "TOPLEFT", d.Name, "BOTTOMLEFT", -20, -1 }, lineAt(row))
      show({ R.ally(OTHER.retail) })
      assert.same({ { "TOPLEFT", d, "TOPLEFT", 8, 0 } }, nameAt(row))
      assert.same({ "TOPLEFT", d.Name, "BOTTOMLEFT", 0, -1 }, lineAt(row))
    end)

    it("RA-moved a Name another addon moved on a tight row: the room is the row as it is now, the class never cut", function()
      boot("retail")
      finally(function() for i = 1, 30 do allies.CLASSES[100 + i] = nil end end)
      for i = 1, 30 do allies.CLASSES[100 + i] = ("W"):rep(i) end
      local wide = ("W"):rep(20)
      style.set(ns, false, true)
      style.custom(ns, { positive = wide, neutral = wide, negative = wide })
      -- a class leaving 30 to 50 of free room with the lists off
      local id, f
      ns.Store.SetSetting("listMarkers", false)
      for i = 1, 30 do
        show({ R.ally({ name = "Thrallica", realm = "Argent Dawn", classID = 100 + i }) })
        local c = R.rows()[1].CharacterData.Class
        local free = right(c) - left(c) - c:GetUnboundedStringWidth()
        if free >= 30 and free <= 50 then id, f = 100 + i, free end
      end
      ns.Store.SetSetting("listMarkers", true)
      assert.is_truthy(id)
      local ally = { name = "Thrallica", realm = "Argent Dawn", classID = id }
      show({ R.ally(ally) })
      local row = R.rows()[1]
      local d = row.CharacterData
      assert.is_true(marked(row))
      d.Name:SetPoint("TOPLEFT", d, "TOPLEFT", 8, 0)
      show({ R.ally(ally) })
      local s = slotOf(row)
      assert.is_true(marked(row))
      assert.is_true(slotRight(s) - slotLeft(s) <= f - 8 - 4 + EPS)
      assert.is_false(fake.textLayout(d.Class).truncated)
    end)

    it("RA-moved a Name hung from another frame or another height after our shift: the unmark leaves it", function()
      for _, move in ipairs({ { "row", 20, 0 }, { "data", 20, -5 } }) do
        boot("retail")
        show({ R.ally(NOTED.retail) })
        local row = R.rows()[1]
        local d = row.CharacterData
        local rel = move[1] == "row" and row or d
        d.Name:SetPoint("TOPLEFT", rel, "TOPLEFT", move[2], move[3])
        show({ R.ally(OTHER.retail) })
        assert.same({ { "TOPLEFT", rel, "TOPLEFT", move[2], move[3] } }, nameAt(row), move[1])
      end
    end)

    it("RA-moved an interaction line another addon hung from Name's TOPLEFT after our shift is left alone", function()
      boot("retail")
      show({ R.ally(NOTED.retail) })
      local row = R.rows()[1]
      local d = row.CharacterData
      d.MostRecentInteraction:SetPoint("TOPLEFT", d.Name, "TOPLEFT", -20, -1)
      show({ R.ally(OTHER.retail) })
      assert.same({ "TOPLEFT", d.Name, "TOPLEFT", -20, -1 }, lineAt(row))
    end)

    it("RA-moved a Name another addon hung by one other point first: no slot, no write", function()
      boot("retail")
      show({ R.ally(OTHER.retail) })
      local row = R.rows()[1]
      local d = row.CharacterData
      d.Name:ClearAllPoints()
      d.Name:SetPoint("LEFT", d, "LEFT", 0, 0)
      local set = ui.spy(d.Name, "SetPoint")
      show({ R.ally(NOTED.retail) })
      assert.is_false(marked(row))
      assert.equals(0, set.n)
      assert.same({ { "LEFT", d, "LEFT", 0, 0 } }, nameAt(row))
    end)

    it("RA-moved a Name given a second point after our shift: no marker, Name left as the other addon left it", function()
      boot("retail")
      show({ R.ally(NOTED.retail) })
      local row = R.rows()[1]
      local d = row.CharacterData
      d.Name:SetPoint("RIGHT", d, "RIGHT", -100, 0)
      local theirs = nameAt(row)
      show({ R.ally(NOTED.retail) })
      assert.is_false(marked(row))
      assert.same(theirs, nameAt(row))
      assert.same({ "TOPLEFT", d.Name, "BOTTOMLEFT", 0, -1 }, lineAt(row))
    end)

    it("RA-moved an interaction line another addon re-anchored after our shift is left alone", function()
      boot("retail")
      show({ R.ally(NOTED.retail) })
      local row = R.rows()[1]
      local d = row.CharacterData
      d.MostRecentInteraction:SetPoint("TOPLEFT", d, "TOPLEFT", 0, -20)
      show({ R.ally(OTHER.retail) })
      assert.same({ "TOPLEFT", d, "TOPLEFT", 0, -20 }, lineAt(row))
      assert.same({ { "TOPLEFT", d, "TOPLEFT", 0, 0 } }, nameAt(row))
    end)

    it("RA-moved an interaction line another addon moved sideways alone after our shift is left alone", function()
      boot("retail")
      show({ R.ally(NOTED.retail) })
      local row = R.rows()[1]
      local d = row.CharacterData
      assert.same({ "TOPLEFT", d.Name, "BOTTOMLEFT", -20, -1 }, lineAt(row)) -- ours: counter-anchored by the shift
      d.MostRecentInteraction:SetPoint("TOPLEFT", d.Name, "BOTTOMLEFT", -13, -1) -- x only: same frame, point and y
      show({ R.ally(OTHER.retail) })
      assert.same({ "TOPLEFT", d.Name, "BOTTOMLEFT", -13, -1 }, lineAt(row))
    end)

    it("RA-moved a move of half a unit is another addon's move: the client's rounding is only a hair", function()
      boot("retail")
      show({ R.ally(NOTED.retail) })
      local row = R.rows()[1]
      local d = row.CharacterData
      d.Name:SetPoint("TOPLEFT", d, "TOPLEFT", 20.5, 0)
      d.MostRecentInteraction:SetPoint("TOPLEFT", d.Name, "BOTTOMLEFT", -20.5, -1)
      show({ R.ally(OTHER.retail) })
      assert.same({ { "TOPLEFT", d, "TOPLEFT", 20.5, 0 } }, nameAt(row))
      assert.same({ "TOPLEFT", d.Name, "BOTTOMLEFT", -20.5, -1 }, lineAt(row))
    end)

    it("RA-moved the setting going off writes back only what still holds our write (list and card)", function()
      for _, card in ipairs({ false, true }) do
        local label = card and "card" or "list"
        boot("retail")
        local row
        if card then
          showCards({ R.ally(NOTED.retail) })
          row = R.cards()[1]
        else
          show({ R.ally(NOTED.retail) })
          row = R.rows()[1]
        end
        assert.is_true(marked(row, card), label)
        local name = card and row.Name or row.CharacterData.Name
        local line = card and row.MostRecentInteraction or row.CharacterData.MostRecentInteraction
        name:SetPoint("TOPLEFT", row, "TOPLEFT", 50, -3) -- another addon moves Name after our shift
        line:SetPoint("TOPLEFT", row, "TOPLEFT", 0, -20) -- and the interaction line
        local nameSet, lineSet = ui.spy(name, "SetPoint"), ui.spy(line, "SetPoint")
        ns.Store.SetSetting("listMarkers", false)
        assert.is_false(marked(row, card), label)
        assert.equals(0, nameSet.n, label)
        assert.equals(0, lineSet.n, label)
        assert.same({ { "TOPLEFT", row, "TOPLEFT", 50, -3 } }, nameAt(row, card), label)
        assert.same({ "TOPLEFT", row, "TOPLEFT", 0, -20 }, lineAt(row, card), label)
      end
    end)

    it("RA-moved the client's rounding of what we wrote (a hair off) is no other addon's move", function()
      boot("retail")
      show({ R.ally(NOTED.retail) })
      local row = R.rows()[1]
      local d = row.CharacterData
      d.Name:SetPoint("TOPLEFT", d, "TOPLEFT", 20.004, 0)
      d.MostRecentInteraction:SetPoint("TOPLEFT", d.Name, "BOTTOMLEFT", -20.004, -1)
      show({ R.ally(OTHER.retail) })
      assert.same({ { "TOPLEFT", d, "TOPLEFT", 0, 0 } }, nameAt(row))
      assert.same({ "TOPLEFT", d.Name, "BOTTOMLEFT", 0, -1 }, lineAt(row))
    end)
  end)

  describe("RA-hover (the core's own tooltip, where Blizzard's is gone)", function()
    it("RA-hover another addon hid Blizzard's tooltip first: ours at ANCHOR_RIGHT, the name in its class colour", function()
      boot("retail")
      ns.Store.SetSetting("listMarkers", false)
      show({ R.ally(NOTED.retail) })
      local row = R.rows()[1]
      -- another addon's HookScript, composed as the client does (strict_safe checks only our handlers)
      local blizzard = row.scripts.OnEnter
      row.scripts.OnEnter = function(...) blizzard(...); fake.tooltip:Hide() end
      ns.Store.SetSetting("listMarkers", true)
      show({ R.ally(NOTED.retail) })
      fake.hover(row)
      local tip = fake.tooltip
      assert.is_true(tip:IsShown() and tip:IsOwned(row))
      assert.equals("ANCHOR_RIGHT", tip.anchor)
      assert.equals(ns.Lists.WIDTH, tip.minWidth)
      assert.equals("Thrallica-Argent Dawn", tip.lines[1][1]) -- the name as the list gives it, with its realm
      local c = env.RAID_CLASS_COLORS.WARRIOR -- classID 1 through C_CreatureInfo.GetClassInfo
      assert.same({ c.r, c.g, c.b }, { tip.lines[1][2], tip.lines[1][3], tip.lines[1][4] })
      assert.equals("ninja looted the BoE", tip.lines[#tip.lines][1])
    end)

    it("RA-hover an own-realm ally (realmName empty) in our own tooltip: the name alone, no dangling realm", function()
      boot("retail")
      ns.Store.SetSetting("listMarkers", false)
      local own = { name = "Thrallica", realm = "" }
      show({ R.ally(own) })
      local row = R.rows()[1]
      local blizzard = row.scripts.OnEnter
      row.scripts.OnEnter = function(...) blizzard(...); fake.tooltip:Hide() end
      ns.Store.SetSetting("listMarkers", true)
      show({ R.ally(own) })
      assert.is_true(marked(row))
      fake.hover(row)
      assert.equals("Thrallica", fake.tooltip.lines[1][1])
      assert.equals("ninja looted the BoE", fake.tooltip.lines[#fake.tooltip.lines][1])
    end)
  end)

  -- The class for our own tooltip: characterData.classID through C_CreatureInfo.GetClassInfo to its
  -- classFile, as Blizzard colours the row (Templates.lua:321-327, :798-803), each value vetted.
  describe("RA-class", function()
    -- Shows list (or cards) with another addon's hook that hides Blizzard's tooltip on every row,
    -- composed before ours as the client composes HookScript (the rows drawn first while paused).
    local function hidden(list, card)
      ns.Store.SetSetting("listMarkers", false)
      if card then showCards(list) else show(list) end
      for _, row in ipairs(card and R.cards() or R.rows()) do
        local blizzard = row.scripts.OnEnter
        row.scripts.OnEnter = function(...) blizzard(...); fake.tooltip:Hide() end
      end
      ns.Store.SetSetting("listMarkers", true)
      if card then showCards(list) else show(list) end
    end
    -- Our own tooltip's first line colour for the row's player.
    local function colour(row)
      fake.hover(row)
      local l = fake.tooltip.lines[1]
      assert.is_true(fake.tooltip:IsShown() and fake.tooltip:IsOwned(row))
      fake.leave(row)
      return { l[2], l[3], l[4] }
    end
    local function rgb(file) local c = env.RAID_CLASS_COLORS[file]; return { c.r, c.g, c.b } end

    for _, client in ipairs({ "forever", "retail" }) do
      it("RA-class " .. client .. " list: our own tooltip names the player in the class colour of its classID", function()
        boot(client)
        local a = R.ally(NOTED[client])
        a.characterData.classID = 2
        hidden({ a })
        assert.same(rgb("PALADIN"), colour(R.rows()[1]))
      end)
    end

    it("RA-class card: our own tooltip names the player in the class colour of the card's classID", function()
      boot("retail")
      local a = R.ally(NOTED.retail)
      a.characterData.classID = 2
      hidden({ a }, true)
      assert.same(rgb("PALADIN"), colour(R.cards()[1]))
    end)

    it("RA-class Highlight White, nothing raised, when C_CreatureInfo or its answer is missing, mistyped or secret", function()
      local cases = {
        { "no C_CreatureInfo", function() env.C_CreatureInfo = nil end },
        { "C_CreatureInfo not a table", function() env.C_CreatureInfo = 7 end },
        { "no GetClassInfo", function() env.C_CreatureInfo = {} end },
        { "GetClassInfo not a function", function() env.C_CreatureInfo = { GetClassInfo = "x" } end },
        { "an unknown class (nil)", function() env.C_CreatureInfo = { GetClassInfo = function() return nil end } end },
        { "a ClassInfo that is no table", function() env.C_CreatureInfo = { GetClassInfo = function() return "WARRIOR" end } end },
        { "a secret ClassInfo", function(v) env.C_CreatureInfo = { GetClassInfo = function() return v end } end, "boolean" },
        { "a secret classFile", function(v) env.C_CreatureInfo = { GetClassInfo = function() return { classFile = v } end } end,
          "string" },
        { "a classFile that is no string", function() env.C_CreatureInfo = { GetClassInfo = function() return { classFile = 7 } end } end },
      }
      for _, c in ipairs(cases) do
        boot("retail")
        local v = c[3] and secret.new(c[3])
        c[2](v)
        hidden({ R.ally(NOTED.retail) })
        assert.same({ 1, 1, 1 }, colour(R.rows()[1]), c[1])
        if v then assert.is_true(fake.secretCalls.vetted(v), c[1]) end
        assert.same({}, ns.Guard.Errors(), c[1])
      end
    end)

    it("RA-class a classID that is secret or no number never reaches GetClassInfo (the client raises): Highlight White", function()
      for _, bad in ipairs({ { "secret", secret.new("number") }, { "string", "1" }, { "table", {} }, { "nil", nil } }) do
        boot("retail")
        hidden({ R.ally(OTHER.retail) })
        local row = R.rows()[1]
        local seen = 0
        local real = env.C_CreatureInfo.GetClassInfo
        env.C_CreatureInfo.GetClassInfo = function(id) seen = seen + 1; return real(id) end
        local data = R.ally(NOTED.retail)
        data.characterData.classID = bad[2]
        local cb = R.callbacks()[1]
        cb.func(cb.owner, row, data)
        assert.is_true(marked(row), bad[1])
        assert.same({ 1, 1, 1 }, colour(row), bad[1])
        assert.equals(0, seen, bad[1])
        if bad[1] == "secret" then assert.is_true(fake.secretCalls.vetted(bad[2])) end
        assert.same({}, ns.Guard.Errors(), bad[1])
        env.C_CreatureInfo.GetClassInfo = real
      end
    end)
  end)

  describe("RA-locked (SAFE-009)", function()
    local spies
    local function spyAll()
      spies = {}
      for _, n in ipairs({ "CanRead", "CanReadAll" }) do spies["Guard." .. n] = ui.spy(ns.Guard, n) end
      spies["Store.Get"] = ui.spy(ns.Store, "Get")
      for k, v in pairs(ns.Names) do
        if type(v) == "function" then spies["Names." .. k] = ui.spy(ns.Names, k) end
      end
    end
    local function calls()
      local out = {}
      for k, s in pairs(spies) do if s.n > 0 then out[k] = s.n end end
      return out
    end
    local function trap()
      return setmetatable({}, { __index = function() error("read while locked", 2) end })
    end
    local function T() return env.Enum.AddOnRestrictionType end
    local function secrets() return fake.secretCalls.issecretvalue + fake.secretCalls.canaccessvalue end

    for _, client in ipairs({ "forever", "retail" }) do
      it("RA-locked " .. client .. ": the callbacks and the hover read nothing; slots hidden, both anchors back", function()
        boot(client)
        show({ R.ally(NOTED[client]) })
        local rows = { { R.rows()[1], false } }
        local cbs = { R.callbacks()[1] }
        if client == "retail" then
          showCards({ R.ally(NOTED.retail) })
          rows[2] = { R.cards()[1], true }
          cbs[2] = R.callbacks(R.cardBox)[1]
        end
        for _, r in ipairs(rows) do assert.is_true(marked(r[1], r[2])) end
        fake.changeRestriction(T().PvPMatch, true) -- provisional: no Refresh has run yet
        spyAll()
        local before = secrets()
        for _, cb in ipairs(cbs) do
          cb.func(cb.owner, trap(), trap())
          cb.func(secret.new("string"), secret.new("number"), secret.new("boolean"))
        end
        for _, r in ipairs(rows) do r[1]:GetScript("OnEnter")(r[1]); fake.hover(r[1]) end
        assert.same({}, calls())
        assert.equals(before, secrets())
        local row = rows[1][1]
        assert.is_false(marked(row))
        assert.same({ { "TOPLEFT", row.CharacterData, "TOPLEFT", 0, 0 } }, nameAt(row))
        assert.same({ "TOPLEFT", row.CharacterData.Name, "BOTTOMLEFT", 0, -1 }, lineAt(row))
        if rows[2] then
          local card = rows[2][1]
          assert.is_false(marked(card, true))
          assert.same({ { "TOPLEFT", card.TextHolder, "TOPLEFT", 0, 0 } }, nameAt(card, true))
          assert.same({ "TOPLEFT", card.Name, "BOTTOMLEFT", 1, -4 }, lineAt(card, true))
        end
      end)
    end

    it("RA-locked positive control: unlocked, the same spies see the reads", function()
      boot("retail")
      spyAll()
      show({ R.ally(NOTED.retail) })
      assert.is_true(spies["Guard.CanRead"].n > 0)
      assert.equals(1, spies["Store.Get"].n)
    end)

    it("RA-locked a restriction starting hides every slot and puts both anchors back at once (Guard.OnChange)", function()
      boot("retail")
      show({ R.ally(NOTED.retail) })
      showCards({ R.ally(NOTED.retail) })
      local row, card = R.rows()[1], R.cards()[1]
      fake.changeRestriction(T().PvPMatch, true)
      fake.flush()
      assert.is_false(marked(row))
      assert.is_false(marked(card, true))
      assert.same({ { "TOPLEFT", row.CharacterData, "TOPLEFT", 0, 0 } }, nameAt(row))
      assert.same({ "TOPLEFT", row.CharacterData.Name, "BOTTOMLEFT", 0, -1 }, lineAt(row))
      assert.same({ "TOPLEFT", card.Name, "BOTTOMLEFT", 1, -4 }, lineAt(card, true))
    end)
  end)

  describe("RA-secret", function()
    for _, client in ipairs({ "forever", "retail" }) do
      it("RA-secret " .. client .. ": a secret or mistyped element, characterData or name: no slot, each vetted", function()
        boot(client)
        show({ R.ally(OTHER[client]) })
        local row = R.rows()[1]
        local cb = R.callbacks()[1]
        local function try(data, sentinel)
          cb.func(cb.owner, row, data)
          assert.is_false(marked(row))
          if sentinel then assert.is_true(fake.secretCalls.vetted(sentinel)) end
        end
        local s = secret.new("string")
        try(s, s)
        local sc = secret.new("string")
        try({ characterData = sc }, sc)
        try({ characterData = 7 })
        for _, field in ipairs({ "fullName", "name", "realmName" }) do
          local data = R.ally(NOTED[client])
          local sf = secret.new("string")
          data.characterData[field] = sf
          cb.func(cb.owner, row, data)
          local read = (client == "forever") == (field == "fullName") -- the fields the client keys by
          assert.equals(not read, marked(row), field)
          assert.equals(read, fake.secretCalls.vetted(sf), field)
        end
        local typed = R.ally(NOTED[client])
        typed.characterData.realmName, typed.characterData.fullName = 42, 42
        if client == "retail" then try(typed) end
        assert.same({}, ns.Guard.Errors())
      end)
    end

    it("RA-secret a Name whose anchor offset reads secret: no slot, no write, nothing raised, the offset vetted", function()
      boot("retail")
      show({ R.ally(OTHER.retail) })
      local row = R.rows()[1]
      local d = row.CharacterData
      local x = secret.new("number")
      d.Name.GetPoint = function() return "TOPLEFT", d, "TOPLEFT", x, 0 end
      local set = ui.spy(d.Name, "SetPoint")
      show({ R.ally(NOTED.retail) })
      assert.is_false(marked(row))
      assert.equals(0, set.n)
      assert.is_true(fake.secretCalls.vetted(x))
      assert.same({}, ns.Guard.Errors())
    end)

    it("RA-secret Name's maxWidth or Class's text width unreadable: no slot, nothing raised, vetted", function()
      for _, which in ipairs({ "maxWidth", "class" }) do
        boot("retail")
        show({ R.ally(OTHER.retail) })
        local row = R.rows()[1]
        local d = row.CharacterData
        local v = secret.new("number")
        if which == "maxWidth" then
          d.Name.maxWidth = v -- a direct callback: Blizzard's SetCharacterName, which reads it too, does not run
          local cb = R.callbacks()[1]
          cb.func(cb.owner, row, R.ally(NOTED.retail))
        else
          d.Class.GetUnboundedStringWidth = function() return v end
          show({ R.ally(NOTED.retail) })
        end
        assert.is_false(marked(row), which)
        assert.is_true(fake.secretCalls.vetted(v), which)
        assert.same({}, ns.Guard.Errors())
      end
    end)

    it("RA-secret the card's state icons' shown flag unreadable: no slot, vetted", function()
      boot("retail")
      showCards({ R.ally(OTHER.retail) })
      local card = R.cards()[1]
      local v = secret.new("boolean")
      card.StateDisplay.IsShown = function() return v end
      showCards({ R.ally(NOTED.retail) })
      assert.is_false(marked(card, true))
      assert.is_true(fake.secretCalls.vetted(v))
      assert.same({}, ns.Guard.Errors())
    end)

    it("RA-secret the card's elementData secret or mistyped: no slot, vetted", function()
      boot("retail")
      showCards({ R.ally(NOTED.retail) })
      local card = R.cards()[1]
      local cb = R.callbacks(R.cardBox)[1]
      local s = secret.new("string")
      local fakeCard = setmetatable({ elementData = s }, { __index = card })
      cb.func(cb.owner, fakeCard, card:GetElementData())
      assert.is_true(fake.secretCalls.vetted(s))
      local typed = setmetatable({ elementData = 7 }, { __index = card })
      cb.func(cb.owner, typed, card:GetElementData())
      assert.is_true(marked(card, true))
      assert.same({}, ns.Guard.Errors())
    end)
  end)

  describe("RA-boot", function()
    for _, client in ipairs({ "forever", "retail" }) do
      it("RA-boot " .. client .. ": the whole TOC, frames loaded after login, a noted row draws its marker", function()
        local nsx, envx, fakex = ui.load({ client = client, db = { version = 1, client = client, notes = NOTES[client] } })
        ns, env, fake = nsx, envx, fakex
        R = allies.install(fake, env)
        R.load()
        fake.flush()
        show({ R.ally(NOTED[client]) })
        assert.is_true(marked(R.rows()[1]))
        if client == "retail" then
          showCards({ R.ally(NOTED.retail) })
          assert.is_true(marked(R.cards()[1], true))
        end
      end)

      it("RA-boot " .. client .. ": the frames built before login", function()
        boot(client)
        show({ R.ally(NOTED[client]) })
        assert.is_true(marked(R.rows()[1]))
      end)
    end
  end)

  describe("RA-taint (the pinned facts of the OQ-017 review)", function()
    -- the fake's own widget state, kept by spec/helpers/ui.lua and the scrollbox fake
    local OWN = { points = true, width = true, height = true, shown = true, text = true, textColor = true, scripts = true,
      mouseOver = true, lines = true, owner = true, anchor = true, offset = true, minWidth = true, minWidthForced = true,
      data = true, unit = true, link = true, slotY = true, GetElementData = true, GetData = true, GetElementDataIndex = true,
      ElementDataMatches = true, GetOrderIndex = true, elementData = true, hookedScripts = true, wrap = true,
      leftOffset = true, regions = true, children = true }
    local function snap(t)
      local out = {}
      for k, v in pairs(t) do
        if not OWN[k] then out[k] = v end
      end
      return out
    end

    for _, client in ipairs({ "forever", "retail" }) do
      it("RA-taint " .. client .. ": no field written on a Blizzard frame, table or GameTooltip", function()
        boot(client)
        local A = R.ally(NOTED[client])
        show({ A })
        if client == "retail" then showCards({ A }) end
        local watched = { A, A.characterData, A.stateData, fake.tooltip, R.box }
        local function add(row)
          watched[#watched + 1] = row
          for _, v in pairs(row) do
            if type(v) == "table" and v.GetObjectType and v ~= row and v ~= fake.tooltip then
              watched[#watched + 1] = v
            end
          end
        end
        add(R.rows()[1])
        add(R.rows()[1].CharacterData)
        if client == "retail" then add(R.cards()[1]) end
        local before = {}
        for i, t in ipairs(watched) do before[i] = snap(t) end
        for _ = 1, 3 do
          show({ A })
          if client == "retail" then showCards({ A }) end
        end
        fake.hover(R.rows()[1])
        ns.Store.SetSetting("listMarkers", false)
        ns.Store.SetSetting("listMarkers", true)
        show({ A })
        for i, t in ipairs(watched) do assert.same(before[i], snap(t), tostring(i)) end
        assert.same({}, addon.leaks(env))
      end)
    end

    for _, which in ipairs({ "RECENT_ALLY", "RECENT_ALLY_OFFLINE" }) do
      it("RA-taint " .. which .. ": our entry writes nothing to Blizzard's menu context and hands back no value", function()
        boot("retail")
        local A = R.ally({ name = "Thrallica", fullName = "Thrallica-ArgentDawn", realm = "Argent Dawn" })
        show({ A })
        local function frozen(t)
          return setmetatable({}, { __index = t, __newindex = function(_, k) error("wrote " .. tostring(k), 2) end })
        end
        local writes = {}
        local raw = { recentAllyData = frozen({ characterData = frozen(A.characterData), stateData = A.stateData }),
          name = A.characterData.fullName, guid = A.characterData.guid, isOffline = which == "RECENT_ALLY_OFFLINE",
          ownerFrame = R.rows()[1] }
        local ctx = setmetatable({}, { __index = raw, __newindex = function(_, k, v)
          writes[#writes + 1] = k
          raw[k] = v
        end })
        local root = fake.openUnitPopup(which, ctx)
        table.sort(writes)
        assert.same({ "name", "server", "which" }, writes) -- Blizzard's OpenMenu fields only
        local e = root.elements[#root.elements]
        assert.is_truthy(e.text:find("Codex Note", 1, true))
        writes = {}
        assert.equals(0, select("#", e.responder(e.data, { context = 2, buttonName = "LeftButton" }, root)))
        ns.NoteWindow.Close()
        assert.is_true(fake.clickMenu(e))
        assert.same({}, writes)
        assert.same({}, ns.Guard.Errors())
      end)
    end
  end)

  -- TASK-045 (final review M8/M9): a SetPoint the client refuses after Name moved (Guard.Safe
  -- swallows it) leaves a record that says what was written, so the unmark puts back exactly.
  describe("RA-throw (a counter-anchor the client refuses mid-place)", function()
    -- line:SetPoint raises once, on our counter-anchor only (x below Blizzard's 0); nothing written.
    local function refuseOnce(line)
      local real, armed = line.SetPoint, true
      line.SetPoint = function(self, point, rel, relPoint, x, y)
        if armed and type(x) == "number" and x < 0 then
          armed = false
          error("SetPoint refused", 2)
        end
        return real(self, point, rel, relPoint, x, y)
      end
    end
    local function acknowledged()
      local errors = ns.Guard.Errors()
      for _, e in ipairs(errors) do guard_ring.acknowledge(e) end
      return #errors
    end

    for _, card in ipairs({ false, true }) do
      local label = card and "card" or "list"
      local function draw(ally)
        if card then showCards({ R.ally(ally) }) else show({ R.ally(ally) }) end
        return card and R.cards()[1] or R.rows()[1]
      end
      local function lineOf(row) return card and row.MostRecentInteraction or row.CharacterData.MostRecentInteraction end

      it("RA-throw " .. label .. ": the line refused after Name moved, then unmarked: Name and the line at Blizzard's anchors", function()
        boot("retail")
        local row = draw(OTHER.retail)
        local name0, line0 = nameAt(row, card), lineAt(row, card)
        refuseOnce(lineOf(row))
        draw(NOTED.retail)
        assert.equals(1, acknowledged())
        draw(OTHER.retail)
        assert.same(name0, nameAt(row, card))
        assert.same(line0, lineAt(row, card))
      end)

      it("RA-throw " .. label .. ": after the refused line, the next mark leaves one shift and its unmark Blizzard's anchors", function()
        boot("retail")
        local row = draw(OTHER.retail)
        local name0, line0 = nameAt(row, card), lineAt(row, card)
        refuseOnce(lineOf(row))
        draw(NOTED.retail)
        assert.equals(1, acknowledged())
        draw(NOTED.retail)
        local p = nameAt(row, card)[1]
        assert.is_true(math.abs(p[4] - (name0[1][4] + 20)) < EPS, label)
        assert.is_true(math.abs(lineAt(row, card)[4] - (line0[4] - 20)) < EPS, label)
        draw(OTHER.retail)
        assert.same(name0, nameAt(row, card))
        assert.same(line0, lineAt(row, card))
      end)
    end
  end)

end)
