-- The player-list core (Integrations/Lists/Lists.lua, TASK-035; SOC-001..010/015/017/018;
-- SAFE-009; DR-016). Driven through the ScrollBox fake's real callback registry (spec/helpers/
-- scrollbox.lua) on Retail's /who list (spec/helpers/who.lua): a recording surface on a bare
-- WhoFrame, or the real Who surface once Blizzard_FriendsFrame loads. Positions from fake.rect.
local layout = require("spec.helpers.layout")
local secret = require("spec.helpers.secret")
local style = require("spec.helpers.marker_style")
local ui = require("spec.helpers.ui")
local who = require("spec.helpers.who")

local A = "Thrallicaxyzabcdefghijkl" -- 24 letters: past Retail's 106-wide name, so Blizzard shows its tooltip
local B = "Unnotedxyzabcdefghijklmn" -- 24 letters, nobody's note
local C = "Garroshxyzabcdefghijklmn" -- 24 letters
local SHORT = "Thrallica" -- fits: Blizzard shows no tooltip
local LONG_COMMENT = ("lorem ipsum dolor sit amet "):rep(12)

local function note(status, comment)
  return { name = "x", status = status, comment = comment or "", created = 1, updated = 1, source = "codex" }
end
-- The player's realm is the fake's "Argent Dawn": a realm-less name keys "<name>-argentdawn".
local N = {
  ["thrallicaxyzabcdefghijkl-argentdawn"] = note("negative", "ninja looted the BoE"),
  ["garroshxyzabcdefghijklmn-argentdawn"] = note("positive", "great healer"),
  ["thrallica-argentdawn"] = note("negative", "short one"),
  ["jaina-silvermoon"] = note("neutral", "quiet"),
  ["bad|name-argentdawn"] = note("neutral", "piped"),
}

local function info(name, extra)
  local t = { fullName = name, level = 60, classStr = "Warrior", area = "Orgrimmar", raceStr = "Orc",
    fullGuildName = "", filename = "WARRIOR" }
  for k, v in pairs(extra or {}) do t[k] = v end
  return t
end

local function texts(tip)
  local out = {}
  for i, l in ipairs(tip.lines) do out[i] = l[1] end
  return out
end

-- How many note blocks tip holds (a double line with "Player Codex" on the right).
local function blocks(ns, tip)
  local n = 0
  for _, l in ipairs(tip.lines) do if l.right == ns.L["Player Codex"] then n = n + 1 end end
  return n
end

describe("the player-list core", function()
  local ns, env, fake, W

  local function boot(opts)
    opts = opts or {}
    ns, env, fake = ui.load({ client = "retail", db = { version = 1, client = "retail", notes = opts.notes or N } })
    W = who.install(fake, env)
  end
  -- The real Who surface (Blizzard_FriendsFrame loads now).
  local function real(results)
    W.load()
    fake.flush()
    W.results = results or {}
    W.update()
  end
  local function T() return env.Enum.AddOnRestrictionType end
  local function lock() fake.changeRestriction(T().PvPMatch, true); fake.flush() end
  local function unlock() fake.changeRestriction(T().PvPMatch, false); fake.flush() end

  -- Our slot's regions on a row: they come after the regions Blizzard's template made.
  local function slotOf(row)
    local all = { row:GetRegions() }
    return { tex = all[who.REGIONS.retail + 1], text = all[who.REGIONS.retail + 2] }
  end
  local function marked(row)
    local s = slotOf(row)
    return s.tex ~= nil and (s.tex:IsShown() or s.text:IsShown())
  end
  local function nameAt(row) local p, rel, rp, x, y = row.Name:GetPoint(1); return { p, rel, rp, x, y } end

  -- A surface that records each call; its place anchors the slot at the row's LEFT 6.
  local function recorder(opts)
    local r = { calls = {}, opts = opts or { size = 13 } }
    function r.name(row, data)
      r.calls[#r.calls + 1] = { "name", row, data }
      return data.info.fullName, r.realm
    end
    function r.place(row, slot, isMarked, width)
      r.calls[#r.calls + 1] = { "place", row, slot, isMarked, width }
      if isMarked then slot.tex:SetPoint("LEFT", row, "LEFT", 6, 0) end
    end
    return r
  end
  local function count(r, kind)
    local n = 0
    for _, c in ipairs(r.calls) do if c[1] == kind then n = n + 1 end end
    return n
  end

  after_each(function()
    assert.same({}, env.errors)
  end)

  describe("LC-attach", function()
    before_each(function()
      boot()
      W.build()
    end)

    it("LC-attach attaches once per ScrollBox however often Attach runs", function()
      local rec = recorder()
      assert.is_true(ns.Lists.Attach("T", W.box, rec))
      assert.is_true(ns.Lists.Attach("T", W.box, rec))
      assert.is_true(ns.Lists.Attach("U", W.box, recorder()))
      assert.equals(1, #W.callbacks())
      W.results = { info(A), info(B), info(C) }
      W.update()
      assert.equals(3, count(rec, "name"))
    end)

    it("LC-attach a bad id, a non-frame or an incomplete surface gives false and registers nothing", function()
      local ok = recorder()
      assert.is_false(ns.Lists.Attach(42, W.box, ok))
      for _, box in ipairs({ false, {}, "x", secret.new("string"), { ForEachFrame = function() end } }) do
        assert.is_false(ns.Lists.Attach("T", box or nil, ok))
      end
      local function without(k, v)
        local r = recorder()
        r[k] = v
        return r
      end
      for _, s in ipairs({ without("name", nil), without("place", nil), without("opts", 3), without("room", "x"),
        without("class", 1), without("anchor", 5), "surface" }) do
        assert.is_false(ns.Lists.Attach("T", W.box, s))
      end
      assert.equals(0, #W.callbacks())
      assert.same({}, ns.Guard.Errors())
    end)

    it("LC-attach rows already shown get the callback at once, as (row, elementData) (ScrollUtil.lua:22-24)", function()
      W.results = { info(A), info(B) }
      W.update()
      local rec = recorder()
      ns.Lists.Attach("T", W.box, rec)
      assert.equals(2, count(rec, "name"))
      local names = {}
      for _, c in ipairs(rec.calls) do if c[1] == "name" then names[#names + 1] = c end end
      assert.is_true(rawequal(W.row(1), names[1][2]))
      assert.is_true(rawequal(W.row(1):GetElementData(), names[1][3]))
      assert.is_true(marked(W.row(1)))
      assert.is_false(marked(W.row(2)))
    end)

    it("RT-list: a row only the guild noted gets the guild's marker (1.5.0, TASK-058)", function()
      local key = B:lower() .. "-argentdawn"
      ns.Rating.SetGuild({ Status = function(_, k) return k == key and "negative" or nil end,
        Entries = function(_, k) return k == key and { { authorName = "Mirela", status = "negative", comment = "x", edited = 1,
          name = B } } or {} end })
      W.results = { info(A), info(B) }
      W.update()
      ns.Lists.Attach("T", W.box, recorder())
      assert.is_true(marked(W.row(2)))
    end)

    it("LC-attach a second ScrollBox gets its own surface; the walk of one never draws for the other", function()
      local rec1, rec2 = recorder(), recorder()
      W.results = { info(A) }
      W.update()
      ns.Lists.Attach("T", W.box, rec1)
      local W2 = who.install(fake, env)
      W2.build()
      W2.results = { info(C) }
      W2.update()
      ns.Lists.Attach("U", W2.box, rec2)
      assert.equals(1, count(rec1, "name"))
      assert.equals(1, count(rec2, "name"))
      W2.update()
      W.update()
      assert.equals(2, count(rec1, "name"))
      assert.equals(2, count(rec2, "name"))
      for _, c in ipairs(rec1.calls) do assert.is_true(rawequal(W.row(1), c[2])) end
    end)

    it("LC-attach a call in the walk's shape outside Attach draws nothing and raises nothing", function()
      local rec = recorder()
      ns.Lists.Attach("T", W.box, rec)
      W.results = { info(A) }
      W.update()
      local W2 = who.install(fake, env)
      W2.build()
      W2.results = { info(C) }
      W2.update()
      local cb = W.callbacks()[1]
      local before = #rec.calls
      cb.func(W2.row(1), W2.row(1):GetElementData()) -- (row, elementData), no walk going on
      assert.equals(before, #rec.calls)
      assert.is_false(marked(W2.row(1)))
      assert.same({}, ns.Guard.Errors())
    end)

    it("LC-attach room: nil or under the icon size draws nothing and never places; else the word's budget", function()
      local set = ui.spy(ns.MarkerSlot, "Set")
      local room
      local rec = recorder()
      rec.room = function() return room end
      ns.Lists.Attach("T", W.box, rec)
      W.results = { info(A) }
      for _, r in ipairs({ false, 12 }) do
        room = r or nil
        W.update()
        assert.equals(0, set.n)
        assert.equals(0, count(rec, "place"))
        assert.is_false(marked(W.row(1)))
      end
      room = 40
      W.update()
      assert.equals(40 - 13 - ns.MarkerSlot.GAP, set.calls[1][3].budget) -- icon shows: its size and gap come off
      assert.is_true(set.calls[1][3].wholeWord) -- the lists never cut a word beside the icon
      style.set(ns, false, true)
      W.update()
      assert.equals(40, set.calls[2][3].budget)
      assert.equals(13, set.calls[2][3].size)
    end)

    it("LC-attach a word that cannot show whole beside the icon: the icon alone, its width the icon's; with the icon off the cut word", function()
      local CJK = ("\231\149\140"):rep(12) -- 120 wide in GameFontNormalSmall
      style.set(ns, true, true)
      style.custom(ns, { negative = CJK })
      local rec = recorder()
      rec.room = function() return 80 end -- the word's budget is 80 - 13 - 2 = 65
      ns.Lists.Attach("T", W.box, rec)
      W.results = { info(A) }
      W.update()
      local slot = slotOf(W.row(1))
      assert.is_true(slot.tex:IsShown())
      assert.is_false(slot.text:IsShown())
      assert.equals(13, rec.calls[#rec.calls][5])
      style.set(ns, false, true)
      W.update()
      assert.is_false(slot.tex:IsShown())
      assert.is_true(slot.text:IsShown())
      assert.equals(("\231\149\140"):rep(7) .. "\226\128\166", slot.text:GetText())
      assert.is_true(rec.calls[#rec.calls][5] <= 80)
    end)

    it("LC-attach room(row) -> room, size: the size is this row's icon (the surface's size is the default); room under it draws nothing", function()
      local set = ui.spy(ns.MarkerSlot, "Set")
      local room, size
      local rec = recorder()
      rec.room = function() return room, size end
      ns.Lists.Attach("T", W.box, rec)
      W.results = { info(A) }
      room, size = 40, 12
      W.update()
      assert.equals(12, set.calls[1][3].size)
      assert.equals(40 - 12 - ns.MarkerSlot.GAP, set.calls[1][3].budget) -- the row's size comes off, not the surface's 13
      room, size = 12, 12
      W.update()
      assert.equals(2, set.n)
      assert.equals(12, set.calls[2][3].size)
      assert.is_true(marked(W.row(1)))
      room, size = 11.9, 12
      W.update()
      assert.equals(2, set.n)
      assert.is_false(marked(W.row(1)))
      room, size = 40, nil
      W.update()
      assert.equals(13, set.calls[3][3].size)
    end)

    it("LC-attach without room: no budget; iconOnly reaches MarkerSlot.Set", function()
      local set = ui.spy(ns.MarkerSlot, "Set")
      ns.Lists.Attach("T", W.box, recorder({ size = 13, iconOnly = true }))
      W.results = { info(A) }
      W.update()
      assert.equals(1, set.n)
      assert.is_nil(set.calls[1][3].budget)
      assert.is_true(set.calls[1][3].iconOnly)
      style.set(ns, false, true)
      W.update()
      assert.is_true(slotOf(W.row(1)).tex:IsShown())
      assert.is_false(slotOf(W.row(1)).text:IsShown())
    end)

    it("LC-attach room with iconOnly: the budget object still carries iconOnly", function()
      local set = ui.spy(ns.MarkerSlot, "Set")
      local rec = recorder({ size = 13, iconOnly = true })
      rec.room = function() return 40 end
      ns.Lists.Attach("T", W.box, rec)
      W.results = { info(A) }
      W.update()
      assert.is_true(set.calls[1][3].iconOnly)
    end)

    it("LC-attach place(row, slot, true, w) gets exactly MarkerSlot.Set's width", function()
      style.set(ns, true, true)
      local rec = recorder()
      ns.Lists.Attach("T", W.box, rec)
      local widths = {}
      local real = ns.MarkerSlot.Set
      ns.MarkerSlot.Set = function(...)
        local w = real(...)
        widths[#widths + 1] = w
        return w
      end
      W.results = { info(A) }
      W.update()
      local placed
      for _, c in ipairs(rec.calls) do if c[1] == "place" then placed = c end end
      assert.is_true(placed[4])
      assert.is_true(widths[1] > 13)
      assert.equals(widths[1], placed[5])
    end)
  end)

  describe("LC-pool", function()
    before_each(function()
      boot()
      W.build()
    end)

    it("LC-pool a row reused for an unnoted player hides its slot and puts the writes back", function()
      local rec = recorder()
      ns.Lists.Attach("T", W.box, rec)
      W.results = { info(A), info(B), info(C) }
      W.update()
      local row1 = W.row(1)
      local slot1 = slotOf(row1)
      assert.is_true(marked(row1))
      W.results = { info(B), info(C), info(A) }
      rec.calls = {}
      W.update()
      local reused = W.row(1)
      assert.is_false(marked(reused))
      local back
      for _, c in ipairs(rec.calls) do if c[1] == "place" and rawequal(c[2], reused) then back = c end end
      assert.is_false(back[4])
      assert.is_true(rawequal(slotOf(reused).tex, back[3].tex))
      assert.is_true(marked(W.row(2)) and marked(W.row(3)))
      assert.is_not_nil(slot1)
    end)

    it("LC-pool a row reused for another noted player shows that player's marker", function()
      ns.Lists.Attach("T", W.box, recorder())
      W.results = { info(A) }
      W.update()
      assert.equals("Interface\\AddOns\\PlayerCodex\\Media\\Status-Negative", slotOf(W.row(1)).tex:GetTexture())
      W.results = { info(C) }
      W.update()
      assert.equals("Interface\\AddOns\\PlayerCodex\\Media\\Status-Positive", slotOf(W.row(1)).tex:GetTexture())
    end)

    it("LC-pool a row that was never noted is never placed (nothing of it was written)", function()
      local rec = recorder()
      ns.Lists.Attach("T", W.box, rec)
      W.results = { info(B) }
      W.update()
      W.update()
      assert.equals(0, count(rec, "place"))
    end)

    it("LC-pool the hover note after reuse is the new player's, never the previous one's", function()
      real({ info(A), info(B), info(C) })
      local tip = fake.tooltip
      W.results = { info(B), info(C), info(A) }
      W.update()
      fake.hover(W.row(1)) -- now B: Blizzard's tooltip, nothing of ours
      assert.equals(0, blocks(ns, tip))
      fake.hover(nil)
      W.results = { info(C), info(A), info(B) }
      W.update()
      fake.hover(W.row(1))
      local all = table.concat(texts(tip), "\n")
      assert.matches("great healer", all, 1, true)
      assert.is_nil(all:find("ninja", 1, true))
    end)

    it("LC-pool a row reused for an unreadable name adds nothing on hover", function()
      real({ info(A) })
      W.results = { info(42) }
      W.update()
      fake.hover(W.row(1))
      assert.is_false(fake.tooltip:IsShown())
      assert.equals(0, blocks(ns, fake.tooltip))
    end)
  end)

  -- Our own tooltip on a pooled row while the cursor rests on it (Review Focus #2). The ScrollBox
  -- hides the released row under the cursor (OnLeave), lays the new rows out in the same slots and,
  -- once the initializers have run, sends OnEnter to the row now under the cursor (spec/helpers/
  -- scrollbox.lua); ReinitializeFrames initializes the shown rows again with no leave or enter.
  describe("LC-pool-hover", function()
    local JARED = "Garroshy" -- a second short name with a note: Blizzard shows no tooltip for either
    local UN = "Bystander" -- short and unnoted: Blizzard shows no tooltip for it either
    local NOTES = { ["thrallica-argentdawn"] = note("negative", "short one"),
      ["garroshy-argentdawn"] = note("positive", "great healer") }
    local function whole(tip)
      local out = {}
      for _, l in ipairs(tip.lines) do out[#out + 1] = tostring(l[1]) .. "|" .. tostring(l.right) end
      return table.concat(out, "\n")
    end

    before_each(function()
      boot({ notes = NOTES })
      real({ info(SHORT), info(JARED), info(UN) })
    end)

    it("LC-pool-hover a recycled row under the cursor, now unnoted: our tooltip goes and nothing replaces it", function()
      local row = W.row(1)
      fake.hover(row)
      assert.is_true(fake.tooltip:IsShown())
      assert.matches("short one", whole(fake.tooltip), 1, true)
      W.results = { info(UN), info(JARED), info(SHORT) }
      W.update()
      assert.is_true(rawequal(row, fake.mouseFocus))
      assert.is_false(fake.tooltip:IsShown())
      fake.hover(nil)
      assert.is_false(fake.tooltip:IsShown())
    end)

    it("LC-pool-hover a recycled row under the cursor, now another noted player: only that player's note", function()
      local row = W.row(1)
      fake.hover(row)
      W.results = { info(JARED), info(SHORT), info(UN) }
      W.update()
      assert.is_true(rawequal(row, fake.mouseFocus))
      assert.is_true(fake.tooltip:IsShown())
      assert.is_true(fake.tooltip:IsOwned(row))
      local all = whole(fake.tooltip)
      assert.equals(JARED, fake.tooltip.lines[1][1])
      assert.matches("great healer", all, 1, true)
      assert.is_nil(all:find("short one", 1, true))
      assert.is_nil(all:find(SHORT, 1, true))
      assert.equals(1, blocks(ns, fake.tooltip))
      fake.hover(nil)
      assert.is_false(fake.tooltip:IsShown())
    end)

    it("LC-pool-hover a scroll that puts another noted player under the cursor: that player's tooltip only", function()
      local row = W.row(1)
      fake.hover(row)
      W.results = { info(UN), info(JARED), info(SHORT) }
      W.update() -- row 1 is B (unnoted): ours is gone
      assert.is_false(fake.tooltip:IsShown())
      W.results = { info(JARED), info(UN), info(SHORT) }
      W.update()
      assert.equals(JARED, fake.tooltip.lines[1][1])
      assert.is_nil(whole(fake.tooltip):find("short one", 1, true))
      assert.equals(1, blocks(ns, fake.tooltip))
    end)

    it("LC-pool-hover initialized again in place under the cursor: the tooltip follows the row's current player", function()
      local row = W.row(1)
      fake.hover(row)
      assert.matches("short one", whole(fake.tooltip), 1, true)
      row:GetElementData().info = info(JARED)
      W.box:ReinitializeFrames()
      assert.is_true(fake.tooltip:IsShown())
      assert.is_true(fake.tooltip:IsOwned(row))
      local all = whole(fake.tooltip)
      assert.equals(JARED, fake.tooltip.lines[1][1])
      assert.matches("great healer", all, 1, true)
      assert.is_nil(all:find("short one", 1, true))
      assert.equals(1, blocks(ns, fake.tooltip))
      row:GetElementData().info = info(UN)
      W.box:ReinitializeFrames()
      assert.is_false(fake.tooltip:IsShown())
      row:GetElementData().info = info(SHORT)
      W.box:ReinitializeFrames()
      assert.is_false(fake.tooltip:IsShown()) -- no OnEnter comes with an in-place initialize: none until the next
      fake.hover(nil)
      fake.hover(row)
      assert.matches("short one", whole(fake.tooltip), 1, true)
      fake.hover(nil)
      assert.is_false(fake.tooltip:IsShown()) -- the leave takes it: nothing is orphaned
    end)

    it("LC-pool-hover a second OnEnter with no leave between: our tooltip stays one, still ours to hide", function()
      local row = W.row(1)
      fake.hover(row)
      local before = #fake.tooltip.lines
      local enter, leave = who.hook(row, "OnEnter"), who.hook(row, "OnLeave") -- ours alone, not Blizzard's
      enter(row)
      assert.equals(before, #fake.tooltip.lines)
      assert.equals(1, blocks(ns, fake.tooltip))
      leave(row)
      assert.is_false(fake.tooltip:IsShown())
    end)

    it("LC-pool-hover the note deleted while our tooltip is up: a second enter adds nothing, the leave still takes it", function()
      local row = W.row(1)
      fake.hover(row)
      assert.is_true(fake.tooltip:IsShown())
      ns.Store.Delete("thrallica-argentdawn")
      who.hook(row, "OnEnter")(row)
      who.hook(row, "OnLeave")(row)
      assert.is_false(fake.tooltip:IsShown()) -- not orphaned
    end)

    it("LC-pool-hover another frame took GameTooltip from ours: a later enter drops the claim, a later leave leaves Blizzard's", function()
      local row = W.row(1)
      fake.hover(row)
      fake.tooltip:SetOwner(env.UIParent, "ANCHOR_CURSOR") -- somebody else's, ours is gone
      fake.tooltip:AddLine("somebody else's")
      fake.tooltip:Show()
      who.hook(row, "OnEnter")(row)
      assert.equals("somebody else's", fake.tooltip.lines[1][1])
      assert.equals(0, blocks(ns, fake.tooltip))
      fake.tooltip:SetOwner(row, "ANCHOR_LEFT") -- now Blizzard's own, for this row
      fake.tooltip:AddLine("Blizzard's")
      fake.tooltip:Show()
      who.hook(row, "OnLeave")(row)
      assert.is_true(fake.tooltip:IsShown())
    end)

    it("LC-pool-hover initialized again in place with the cursor elsewhere: no tooltip appears", function()
      local row = W.row(1)
      fake.hover(W.row(3))
      W.box:ReinitializeFrames()
      assert.is_false(fake.tooltip:IsShown())
      assert.is_true(rawequal(row, W.row(1)))
    end)

    it("LC-pool-hover Blizzard's tooltip up on a row initialized again in place: its lines stay, nobody's note is added twice", function()
      local row = W.row(2)
      row.tooltip1, row.tooltip2, row.tooltip3 = JARED, "Level 60", "Orgrimmar"
      fake.hover(row)
      assert.equals(1, blocks(ns, fake.tooltip))
      W.box:ReinitializeFrames()
      assert.equals(1, blocks(ns, fake.tooltip))
    end)
  end)

  describe("LC-hover", function()
    before_each(function() boot() end)

    it("LC-hover Blizzard showed its tooltip: our note block follows its lines, then Show again", function()
      real({ info(A) })
      local shows = ui.spy(fake.tooltip, "Show")
      local tip = fake.tooltip
      fake.hover(W.row(1))
      local t = texts(tip)
      assert.same({ A, "Level 60", "Orgrimmar", " " }, { t[1], t[2], t[3], t[4] })
      assert.equals(ns.L["Player Codex"], tip.lines[5].right)
      assert.equals("ninja looted the BoE", t[6])
      assert.equals(6, #t)
      assert.equals(2, shows.n)
      assert.equals("ANCHOR_LEFT", tip.anchor)
      assert.equals(0, tip.minWidth)
    end)

    it("LC-hover Show runs after the note block: the last Show sees every line, ours and Blizzard's", function()
      real({ info(A), info(SHORT) })
      local tip, at = fake.tooltip, {}
      local show = tip.Show
      tip.Show = function(self) at[#at + 1] = #self.lines; return show(self) end
      fake.hover(W.row(1))
      assert.same({ 3, 6 }, at)
      fake.hover(nil)
      at = {}
      fake.hover(W.row(2))
      assert.same({ 4 }, at)
    end)

    it("LC-hover the appended comment is cut as the unit tooltip's: 4 lines of 34 columns", function()
      boot({ notes = { ["thrallicaxyzabcdefghijkl-argentdawn"] = note("negative", LONG_COMMENT) } })
      real({ info(A) })
      fake.hover(W.row(1))
      assert.equals(ns.NoteTooltip.Comment(LONG_COMMENT, 4, 34), fake.tooltip.lines[6][1])
    end)

    it("LC-hover Blizzard showed none: ours, owned by the row at the surface's anchor, name then block", function()
      real({ info(SHORT, { filename = "MAGE" }) })
      local tip = fake.tooltip
      local row = W.row(1)
      fake.hover(row)
      assert.is_true(tip:IsShown())
      assert.is_true(tip:IsOwned(row))
      assert.equals("ANCHOR_LEFT", tip.anchor) -- Who's pinned anchor (WhoList.lua:33, FriendsFrame.lua:2193)
      local c = env.RAID_CLASS_COLORS.MAGE
      assert.same({ SHORT, c.r, c.g, c.b, true }, { tip.lines[1][1], tip.lines[1][2], tip.lines[1][3], tip.lines[1][4],
        tip.lines[1].wrap })
      assert.equals(" ", tip.lines[2][1])
      assert.equals(ns.L["Player Codex"], tip.lines[3].right)
      assert.equals("short one", tip.lines[4][1])
      assert.equals(4, #tip.lines)
      local width, problems = layout.tooltip(fake, 268)
      assert.same({}, problems)
      assert.equals(268, width)
    end)

    it("LC-hover our name line is Highlight White without a readable class, and escaped", function()
      real({ info(SHORT, { filename = false }) })
      fake.hover(W.row(1))
      assert.same({ 1, 1, 1 }, { fake.tooltip.lines[1][2], fake.tooltip.lines[1][3], fake.tooltip.lines[1][4] })
      fake.hover(nil)
      local s = secret.new("string")
      W.results = { info(SHORT, { filename = s }) }
      W.update()
      fake.hover(W.row(1))
      assert.same({ 1, 1, 1 }, { fake.tooltip.lines[1][2], fake.tooltip.lines[1][3], fake.tooltip.lines[1][4] })
      assert.is_true(fake.secretCalls.vetted(s))
      fake.hover(nil)
      W.results = { info("Bad|Name") }
      W.update()
      fake.hover(W.row(1))
      assert.equals("Bad||Name", fake.tooltip.lines[1][1])
      assert.equals("piped", fake.tooltip.lines[#fake.tooltip.lines][1])
    end)

    it("LC-hover a recorded surface without anchor or class: ANCHOR_RIGHT, Highlight White, the realm joined", function()
      W.build()
      local rec = recorder()
      rec.realm = "Silvermoon"
      ns.Lists.Attach("T", W.box, rec)
      W.results = { info("Jaina") }
      W.update()
      fake.hover(W.row(1))
      local tip = fake.tooltip
      assert.equals("ANCHOR_RIGHT", tip.anchor)
      assert.same({ "Jaina-Silvermoon", 1, 1, 1 }, { tip.lines[1][1], tip.lines[1][2], tip.lines[1][3], tip.lines[1][4] })
    end)

    it("LC-hover an unnoted player gets no tooltip at all", function()
      real({ info("Unnoted") , info(B) })
      local tip = fake.tooltip
      fake.hover(W.row(1))
      assert.is_false(tip:IsShown())
      assert.is_false(tip:IsOwned(W.row(1)))
      fake.hover(W.row(2)) -- Blizzard's tooltip, nothing added
      assert.same({ B, "Level 60", "Orgrimmar" }, texts(tip))
    end)

    it("LC-hover a tooltip shown by another frame is left alone", function()
      real({ info(SHORT) })
      local tip, other = fake.tooltip, fake.newFrame("Frame", nil, env.UIParent)
      tip:SetOwner(other, "ANCHOR_TOP")
      tip:AddLine("theirs")
      tip:Show()
      W.row(1).scripts.OnEnter(W.row(1))
      assert.is_true(tip:IsOwned(other))
      assert.same({ "theirs" }, texts(tip))
    end)

    it("LC-hover a tooltip owned by the row but hidden: ours shows", function()
      real({ info(SHORT) })
      local tip, row = fake.tooltip, W.row(1)
      tip:SetOwner(row, "ANCHOR_LEFT")
      tip:AddLine("stale")
      W.row(1).scripts.OnEnter(row)
      assert.is_true(tip:IsShown())
      assert.equals(SHORT, tip.lines[1][1])
      assert.equals(1, blocks(ns, tip))
    end)

    it("LC-hover OnLeave hides our tooltip", function()
      real({ info(SHORT) })
      fake.hover(W.row(1))
      assert.is_true(fake.tooltip:IsShown())
      fake.leave(W.row(1))
      assert.is_false(fake.tooltip:IsShown())
    end)

    it("LC-hover leave never hides Blizzard's tooltip, nor ours once another frame owns it", function()
      real({ info(A), info(SHORT) })
      local tip = fake.tooltip
      local blizz, ours = W.row(1), W.row(2)
      fake.hover(blizz)
      who.hook(blizz, "OnLeave")(blizz) -- our leave alone (Blizzard's OnLeave hides it before it)
      assert.is_true(tip:IsShown())
      fake.hover(ours)
      local other = fake.newFrame("Frame", nil, env.UIParent)
      tip:SetOwner(other)
      tip:Show()
      who.hook(ours, "OnLeave")(ours)
      assert.is_true(tip:IsShown())
      assert.is_true(tip:IsOwned(other))
    end)

    it("LC-hover leave after our tooltip was replaced on the same row by Blizzard's hides nothing", function()
      real({ info(SHORT) })
      local tip, row = fake.tooltip, W.row(1)
      fake.hover(row)
      fake.hover(nil)
      W.results = { info(A) }
      W.update()
      fake.hover(W.row(1)) -- Blizzard's tooltip, our block appended
      who.hook(W.row(1), "OnLeave")(W.row(1))
      assert.is_true(tip:IsShown())
    end)

    it("LC-hover the OnEnter and OnLeave hooks are added once per row however often it is initialized", function()
      real({ info(A), info(B), info(SHORT) })
      W.update()
      W.update()
      for _, row in ipairs(W.rows()) do
        assert.equals(1, who.hooks(row, "OnEnter"))
        assert.equals(1, who.hooks(row, "OnLeave"))
      end
      local add = ui.spy(ns.NoteTooltip, "AddNoteBlock")
      fake.hover(W.row(1))
      fake.hover(W.row(3))
      assert.equals(2, add.n)
    end)

    it("LC-hover a note saved or deleted after the initialize shows as it is at hover time", function()
      real({ info(SHORT), info("Newcomer") })
      ns.Store.Delete("thrallica-argentdawn")
      fake.hover(W.row(1))
      assert.is_false(fake.tooltip:IsShown())
      fake.hover(nil)
      ns.Store.Save("newcomer-argentdawn", { name = "Newcomer", status = "positive", comment = "welcome" })
      fake.hover(W.row(2))
      assert.is_true(fake.tooltip:IsShown())
      assert.equals("welcome", fake.tooltip.lines[#fake.tooltip.lines][1])
    end)
  end)

  describe("LC-locked (SAFE-009)", function()
    local spies
    local function spyAll()
      spies = {}
      for _, n in ipairs({ "CanRead", "CanReadAll" }) do spies["Guard." .. n] = ui.spy(ns.Guard, n) end
      for _, n in ipairs({ "Get", "Setting", "All", "Count", "Save", "Delete" }) do
        spies["Store." .. n] = ui.spy(ns.Store, n)
      end
      for _, n in ipairs({ "Key", "FromChatSender", "FromParts", "FromLink", "Display" }) do
        spies["Names." .. n] = ui.spy(ns.Names, n)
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
    local function secrets() return fake.secretCalls.issecretvalue + fake.secretCalls.canaccessvalue end

    before_each(function() boot() end)

    it("LC-locked the callback, hover and leave read nothing; our slot hides and Name's writes are back", function()
      real({ info(SHORT) })
      local row = W.row(1)
      assert.is_true(marked(row))
      local enter, leave = who.hook(row, "OnEnter"), who.hook(row, "OnLeave")
      local cb = W.callbacks()[1]
      fake.changeRestriction(T().PvPMatch, true) -- provisional: no Refresh has run yet
      spyAll()
      local before = secrets()
      cb.func(cb.owner, trap(), trap())
      cb.func(secret.new("string"), secret.new("number"), secret.new("boolean"))
      row.scripts.OnEnter(row)
      enter(secret.new("string"))
      enter(trap())
      leave(secret.new("string"))
      leave(trap())
      row.scripts.OnLeave(row)
      assert.same({}, calls())
      assert.equals(before, secrets())
      assert.is_false(marked(row))
      assert.same({ "LEFT", row, "LEFT", 6, 0 }, nameAt(row))
      assert.equals(106, row.Name:GetWidth())
      assert.is_false(fake.tooltip:IsShown())
    end)

    it("LC-locked positive control: unlocked, the same spies see the reads", function()
      real({ info(SHORT) })
      spyAll()
      W.update()
      assert.is_true(spies["Guard.CanRead"].n > 0)
      assert.equals(1, spies["Store.Get"].n)
      assert.equals(1, spies["Names.FromParts"].n)
    end)

    it("LC-locked a restriction starting hides every slot and puts the writes back at once (Guard.OnChange)", function()
      real({ info(SHORT), info(A) })
      local row = W.row(1)
      assert.are_not.equal(6, nameAt(row)[4])
      lock()
      assert.is_false(marked(W.row(1)) or marked(W.row(2)))
      assert.same({ "LEFT", row, "LEFT", 6, 0 }, nameAt(row))
      assert.equals(106, row.Name:GetWidth())
      unlock()
      assert.is_false(marked(W.row(1)))
      W.update()
      assert.is_true(marked(W.row(1)))
    end)

    it("LC-locked a row that showed a marker adds nothing on hover once the restriction ends, until redrawn", function()
      real({ info(SHORT) })
      lock()
      unlock()
      fake.hover(W.row(1))
      assert.is_false(fake.tooltip:IsShown())
    end)

    -- security-reviewer-iter1-2: nothing hides our tooltip once leave returns at the lock, so the
    -- lock change itself hides it, without a read (GameTooltip:Hide needs none).
    it("LC-locked a restriction starting while our tooltip is up hides it, reading nothing", function()
      real({ info(SHORT) })
      local row = W.row(1)
      fake.hover(row)
      local tip = fake.tooltip
      assert.is_true(tip:IsShown() and tip:IsOwned(row))
      spyAll()
      -- Guard's own refresh reads the restriction state through CanRead on the same dispatch: count
      -- only the checks that Lists.lua makes
      local fromLists = 0
      local canRead = ns.Guard.CanRead
      ns.Guard.CanRead = function(...)
        if debug.traceback():find("Integrations/Lists/Lists.lua", 1, true) then fromLists = fromLists + 1 end
        return canRead(...)
      end
      local reads = { ui.spy(tip, "IsShown"), ui.spy(tip, "IsOwned"), ui.spy(tip, "GetOwner") }
      local hides = ui.spy(tip, "Hide")
      lock()
      ns.Guard.CanRead = canRead
      for i, r in ipairs(reads) do assert.equals(0, r.n, "tooltip read " .. i) end
      assert.equals(0, fromLists)
      local seen = calls()
      seen["Guard.CanRead"] = nil
      assert.same({}, seen)
      assert.equals(1, hides.n)
      assert.is_false(tip:IsShown())
      fake.hover(nil) -- the leave that follows (ours returns at the lock; Blizzard's hides its own)
      assert.is_false(tip:IsShown())
    end)

    it("LC-locked a restriction starting while Blizzard's tooltip is up (our note appended) leaves it alone", function()
      real({ info(A) })
      local row = W.row(1)
      fake.hover(row)
      assert.is_true(fake.tooltip:IsShown())
      assert.equals(1, blocks(ns, fake.tooltip))
      lock()
      assert.is_true(fake.tooltip:IsShown())
    end)

    it("LC-locked a tooltip another frame took after ours left is not hidden by the restriction", function()
      real({ info(SHORT) })
      local row = W.row(1)
      fake.hover(row)
      fake.hover(nil) -- ours goes with the leave
      assert.is_false(fake.tooltip:IsShown())
      fake.tooltip:SetOwner(env.UIParent, "ANCHOR_CURSOR")
      fake.tooltip:AddLine("somebody else's")
      fake.tooltip:Show()
      lock()
      assert.is_true(fake.tooltip:IsShown())
    end)

    it("LC-locked our tooltip from before the restriction is not hidden by a later leave on that row", function()
      real({ info(SHORT) })
      local row = W.row(1)
      fake.hover(row)
      lock()
      unlock()
      local tip = fake.tooltip
      tip:SetOwner(row, "ANCHOR_LEFT") -- Blizzard's own, as for a cut text
      tip:Show()
      who.hook(row, "OnLeave")(row)
      assert.is_true(tip:IsShown())
    end)
  end)

  describe("LC-setting", function()
    before_each(function() boot() end)

    it("LC-setting off hides every slot and puts back every write at once; hover adds nothing", function()
      real({ info(SHORT), info(A) })
      local row = W.row(1)
      assert.is_true(ns.Store.SetSetting("listMarkers", false))
      assert.is_false(marked(W.row(1)) or marked(W.row(2)))
      assert.same({ "LEFT", row, "LEFT", 6, 0 }, nameAt(row))
      assert.equals(106, row.Name:GetWidth())
      fake.hover(W.row(1))
      assert.is_false(fake.tooltip:IsShown())
      fake.hover(W.row(2)) -- Blizzard's tooltip only
      assert.equals(0, blocks(ns, fake.tooltip))
    end)

    it("LC-setting off while our tooltip is up hides it, and the leave that follows adds nothing", function()
      real({ info(SHORT) })
      local row = W.row(1)
      fake.hover(row)
      assert.is_true(fake.tooltip:IsShown())
      ns.Store.SetSetting("listMarkers", false)
      assert.is_false(fake.tooltip:IsShown())
      fake.hover(nil)
      assert.is_false(fake.tooltip:IsShown())
    end)

    it("LC-setting on again: nothing until the next initialize, and hovering before it adds nothing", function()
      real({ info(SHORT) })
      ns.Store.SetSetting("listMarkers", false)
      ns.Store.SetSetting("listMarkers", true)
      assert.is_false(marked(W.row(1)))
      fake.hover(W.row(1))
      assert.is_false(fake.tooltip:IsShown())
      fake.hover(nil)
      W.update()
      assert.is_true(marked(W.row(1)))
    end)

    it("LC-setting a marker setting change shows by the next initialize, the word in its lifted hue", function()
      real({ info(SHORT) })
      style.set(ns, true, true)
      W.update()
      local s = slotOf(W.row(1))
      assert.is_true(s.text:IsShown())
      assert.same(style.BYTES.negative, style.bytes(s.text:GetTextColor()))
    end)

    it("LC-setting a store with no listMarkers value (nil) counts as off", function()
      real({ info(SHORT) })
      local setting = ns.Store.Setting
      ns.Store.Setting = function(name)
        if name == "listMarkers" then return nil end
        return setting(name)
      end
      W.update()
      assert.is_false(marked(W.row(1)))
    end)

    it("LC-setting a note save or another setting changes nothing visible", function()
      real({ info(SHORT) })
      ns.Store.Save("newcomer-argentdawn", { name = "Newcomer", status = "positive", comment = "" })
      assert.is_true(marked(W.row(1)))
      assert.is_true(ns.Store.SetSetting("lfgNotes", false))
      assert.is_true(marked(W.row(1)))
    end)
  end)

  describe("LC-secret", function()
    before_each(function() boot() end)

    it("LC-secret a secret elementData, info or name gives no marker, no note and nothing raised", function()
      real({ info(SHORT) })
      local row = W.row(1)
      local cb = W.callbacks()[1]
      for _, data in ipairs({ secret.new("string"), { info = secret.new("string") },
        { info = { fullName = secret.new("string") } } }) do
        cb.func(cb.owner, row, data)
        assert.is_false(marked(row))
        local probe = data
        if type(data) == "table" and not secret.is(data) then probe = data.info end
        if type(probe) == "table" and not secret.is(probe) then probe = probe.fullName end
        assert.is_true(fake.secretCalls.vetted(probe))
        fake.hover(row)
        assert.is_false(fake.tooltip:IsShown())
        fake.hover(nil)
      end
      for _, r in ipairs({ secret.new("string"), {} }) do
        cb.func(cb.owner, r, { info = info(SHORT) })
      end
      assert.same({}, ns.Guard.Errors())
    end)

    it("LC-secret a realm given apart keys with it; none means the player's realm", function()
      W.build()
      local rec = recorder()
      ns.Lists.Attach("T", W.box, rec)
      rec.realm = "Silvermoon"
      W.results = { info("Jaina") }
      W.update()
      assert.is_true(marked(W.row(1)))
      rec.realm = nil
      W.update()
      assert.is_false(marked(W.row(1)))
    end)

    it("LC-secret a secret realm gives nothing", function()
      W.build()
      local rec = recorder()
      ns.Lists.Attach("T", W.box, rec)
      local s = secret.new("string")
      rec.realm = s
      W.results = { info("Jaina") }
      W.update()
      assert.is_false(marked(W.row(1)))
      assert.is_true(fake.secretCalls.vetted(s))
    end)
  end)
end)

describe("the player-list core on Forever", function()
  it("LC-secret a first name alone gets nothing, even with a note under it", function()
    local ns, env, fake = ui.load({ client = "forever", db = { version = 1, client = "forever",
      notes = { thrallica = note("negative", "first name only") } } })
    local W = who.install(fake, env)
    W.build()
    local placed = 0
    assert.is_true(ns.Lists.Attach("T", W.box, {
      name = function(_, data) return data.info.fullName end,
      place = function() placed = placed + 1 end,
      opts = { size = 16 },
    }))
    W.results = { info("Thrallica") }
    W.update()
    assert.equals(0, placed)
    fake.hover(W.row(1))
    assert.is_false(fake.tooltip:IsShown())
    assert.same({}, env.errors)
  end)
end)
