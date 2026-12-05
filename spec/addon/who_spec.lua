-- The /who surface (Integrations/Lists/Who.lua, TASK-035; SOC-002/005/006/007/009/012/013/017/018;
-- MARK-023/024; DR-016) on both clients, driven through the who fakes (spec/helpers/who.lua): the
-- Forever list loads with the Group Finder addon (spec/helpers/lfg_forever.lua), Retail's with
-- Blizzard_FriendsFrame. Positions come from fake.rect.
local addon = require("spec.helpers.addon")
local layout = require("spec.helpers.layout")
local lfg = require("spec.helpers.lfg_forever")
local secret = require("spec.helpers.secret")
local style = require("spec.helpers.marker_style")
local ui = require("spec.helpers.ui")
local who = require("spec.helpers.who")

local EPS = 1e-6
local MEDIA = "Interface\\AddOns\\PlayerCodex\\Media\\Status-"
local CJK8 = ("\231\149\140"):rep(8) -- 8 x U+754C 界
local CJK12 = ("\231\149\140"):rep(12)

local function note(status, comment)
  return { name = "x", status = status, comment = comment or "", created = 1, updated = 1, source = "codex" }
end
local NOTES = {
  forever = {
    ["thrallica doomhammer"] = note("negative", "ninja looted the BoE"),
    ["garrosh hellscream"] = note("positive", "great healer"),
    ["thrallicaxyz doomhammerxyz"] = note("negative", "long one"),
    ["arthasxyz menethilxyz"] = note("neutral", "me"),
    [("thrallica"):rep(4) .. " hammerxx"] = note("negative", "cut one"),
  },
  retail = {
    ["thrallica-argentdawn"] = note("negative", "ninja looted the BoE"),
    ["garrosh-argentdawn"] = note("positive", "great healer"),
    ["thrallicaxyzabcdefghijkl-argentdawn"] = note("negative", "cut one"),
    ["thrallicaxyz-shatteredhalls"] = note("negative", "long one"),
  },
}
local NOTED = { forever = "Thrallica Doomhammer", retail = "Thrallica" } -- fits: no Blizzard tooltip
local CUT = { forever = ("Thrallica"):rep(4) .. " Hammerxx", retail = "Thrallicaxyzabcdefghijkl" }

local function info(name, extra)
  local t = { fullName = name, level = 60, classStr = "Warrior", area = "Orgrimmar", raceStr = "Orc",
    fullGuildName = "Iron Horde", filename = "WARRIOR" }
  for k, v in pairs(extra or {}) do t[k] = v end
  return t
end

local function point(r, i) local p, rel, rp, x, y = r:GetPoint(i or 1); return { p, rel, rp, x, y } end

describe("the /who surface", function()
  local ns, env, fake, W, F

  local function boot(client, opts)
    opts = opts or {}
    ns, env, fake = ui.load({ client = client, db = { version = 1, client = client, notes = opts.notes or NOTES[client] },
      login = opts.login, locale = opts.locale })
    if client == "forever" then F = lfg.install(fake, env) else W = who.install(fake, env) end
  end
  -- Loads the client's /who list (Forever: with its Group Finder addon) and flushes.
  local function load(client, opts)
    if client == "forever" then
      F.load(opts)
      W = F.who
    else
      W.load(opts)
    end
    fake.flush()
  end
  local function show(results)
    W.results = results
    W.update()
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
  local function slotOf(client, row)
    local all = { row:GetRegions() }
    return { tex = all[who.REGIONS[client] + 1], text = all[who.REGIONS[client] + 2], n = #all - who.REGIONS[client] }
  end
  local function marked(client, row)
    local s = slotOf(client, row)
    return s.n > 0 and (s.tex:IsShown() or s.text:IsShown())
  end
  -- The right end of what our slot shows.
  local function slotRight(s)
    local r = s.tex:IsShown() and right(s.tex) or -math.huge
    if s.text:IsShown() then r = math.max(r, right(s.text)) end
    return r
  end
  local function slotLeft(s)
    if s.tex:IsShown() then return left(s.tex) end
    return left(s.text)
  end
  -- Points, width and text of each of Blizzard's regions on a row.
  local REGIONS = { forever = { "Name", "Level", "Race", "Class", "Variable", "GuildName", "InviteButton" },
    retail = { "Name", "Variable", "Level", "Class" } }
  local function snapshot(client, row)
    local out = {}
    for _, k in ipairs(REGIONS[client]) do
      local r = row[k]
      local pts = {}
      for i = 1, r:GetNumPoints() do pts[i] = point(r, i) end
      out[k] = { pts, r:GetWidth(), r.GetText and r:GetText() or nil, r:IsShown() }
    end
    return out
  end

  after_each(function()
    assert.same({}, env.errors)
  end)

  describe("WH-forever-load", function()
    it("WH-forever-load loaded at login: attached once, every Forever watcher on", function()
      boot("forever", { login = false })
      F.load()
      fake.fire("ADDON_LOADED", "PlayerCodex", false)
      fake.fire("PLAYER_LOGIN")
      assert.equals(1, #F.who.callbacks())
      assert.same({ "GroupFinder", "GroupMenuForever", "ListsWho" }, ns.Compat.Active())
      fake.fire("ADDON_LOADED", lfg.ADDON, false)
      fake.flush()
      assert.equals(1, #F.who.callbacks())
    end)

    it("WH-forever-load on demand: attached one frame after ADDON_LOADED, once, with the Group Finder's hooks", function()
      boot("forever")
      F.load()
      assert.equals(0, #F.who.callbacks())
      fake.flush()
      assert.equals(1, #F.who.callbacks())
      assert.same({ "GroupFinder", "GroupMenuForever", "ListsWho" }, ns.Compat.Active())
      assert.is_true(#fake.hooks > 0)
      fake.fire("ADDON_LOADED", lfg.ADDON, false)
      fake.flush()
      assert.equals(1, #F.who.callbacks())
    end)

    for _, mode in ipairs(style.MODES) do
      it("WH-forever-load " .. mode[1] .. ": the slot right after the name text, clear of the invite button", function()
        boot("forever")
        load("forever")
        style.set(ns, mode[2], mode[3])
        show({ info(NOTED.forever) })
        local row = W.row(1)
        local s = slotOf("forever", row)
        assert.equals(2, s.n)
        local start = left(row.Name) + row.Name:GetStringWidth() + 4
        assert.is_true(math.abs(slotLeft(s) - start) < EPS)
        assert.same({ 16, 16 }, { s.tex:GetSize() })
        assert.equals(mode[2], s.tex:IsShown())
        assert.equals(MEDIA .. "Negative", s.tex:GetTexture())
        assert.is_true(math.abs(middle(s.tex) - middle(row.Name)) < EPS)
        assert.is_true(slotRight(s) <= left(row.InviteButton) - 4 + EPS)
        if mode[3] then
          assert.is_true(s.text:IsShown())
          assert.same(style.BYTES.negative, style.bytes(s.text:GetTextColor()))
        end
      end)
    end

    it("WH-forever-load writes nothing of Blizzard's: every region as with the lists off", function()
      boot("forever")
      load("forever")
      style.set(ns, true, true)
      show({ info(NOTED.forever) })
      local on = snapshot("forever", W.row(1))
      assert.is_true(marked("forever", W.row(1)))
      ns.Store.SetSetting("listMarkers", false)
      W.update()
      assert.same(snapshot("forever", W.row(1)), on)
    end)

    -- The twin of WH-retail's spy test: Forever has no write of ours at all, so the snapshot above
    -- (taken against the same row toggled off, where place(false) is a no-op) cannot see one that is
    -- never put back; this counts every call on Blizzard's regions while a noted player is drawn.
    it("WH-forever-load the callback writes nothing to any of Blizzard's regions", function()
      boot("forever")
      load("forever")
      show({ info("Bystander") })
      local row = W.row(1)
      local spies = {}
      for _, k in ipairs(REGIONS.forever) do
        for _, m in ipairs({ "SetPoint", "ClearAllPoints", "SetWidth", "SetSize", "SetHeight", "SetText", "SetTextColor",
          "SetFont", "SetAlpha", "SetShown", "Show", "Hide", "SetParent", "SetEnabled", "Enable", "Disable" }) do
          spies[k .. ":" .. m] = ui.spy(row[k], m)
        end
      end
      local before = snapshot("forever", row)
      local cb = W.callbacks()[1]
      W.results = { info(NOTED.forever) }
      cb.func(cb.owner, row, { index = 1, info = W.results[1] })
      assert.is_true(marked("forever", row))
      local used = {}
      for k, s in pairs(spies) do if s.n > 0 then used[#used + 1] = k end end
      table.sort(used)
      assert.same({}, used)
      assert.same(before, snapshot("forever", row))
    end)
  end)

  describe("WH-missing", function()
    it("WH-missing Forever without LFGWhoListFrame: nothing attaches, a debug note, no error", function()
      boot("forever")
      load("forever", { without = { "LFGWhoListFrame" } })
      assert.same({ "ListsWho adapter off: LFGWhoListFrame.ScrollBox is missing" }, notes())
      assert.same({ "GroupFinder", "GroupMenuForever" }, ns.Compat.Active())
      assert.same({}, ns.Guard.Errors())
    end)

    it("WH-missing Forever with a frame but no ScrollBox: the same note", function()
      boot("forever")
      W = who.install(fake, env)
      W.build({ noScrollBox = true })
      load("forever", { without = { "LFGWhoListFrame" } })
      assert.same({ "ListsWho adapter off: LFGWhoListFrame.ScrollBox is missing" }, notes())
    end)

    it("WH-missing Retail without WhoFrame at login: the note names it", function()
      boot("retail", { login = false })
      fake.addons[who.ADDONS.retail] = true
      fake.fire("ADDON_LOADED", "PlayerCodex", false)
      fake.fire("PLAYER_LOGIN")
      -- Blizzard_FriendsFrame makes RecentAlliesFrame too (TASK-036 D12): both notes, in TOC order
      assert.same({ "ListsWho adapter off: WhoFrame.ScrollBox is missing",
        "ListsRecentAllies adapter off: RecentAlliesFrame.List.ScrollBox is missing" }, notes())
      assert.same({}, ns.Compat.Active())
    end)

    it("WH-missing Retail with a WhoFrame that has no ScrollBox: the same note", function()
      boot("retail")
      load("retail", { noScrollBox = true })
      assert.same({ "ListsWho adapter off: WhoFrame.ScrollBox is missing" }, notes())
      assert.same({}, ns.Guard.Errors())
    end)

    it("WH-missing Forever's Camelot friends frame (no WhoFrame) leaves Retail's watcher out", function()
      boot("forever")
      fake.addons[who.ADDONS.retail] = true
      fake.fire("ADDON_LOADED", who.ADDONS.retail, false)
      fake.flush()
      -- only Recent Allies (in Blizzard_FriendsFrame on both clients, TASK-036) notes its missing list
      assert.same({ "ListsRecentAllies adapter off: RecentAlliesFrame.List.ScrollBox is missing" }, notes())
    end)
  end)

  describe("WH-retail", function()
    it("WH-retail at login: attached once", function()
      boot("retail", { login = false })
      W.build()
      fake.addons[who.ADDONS.retail] = true
      fake.fire("ADDON_LOADED", "PlayerCodex", false)
      fake.fire("PLAYER_LOGIN")
      assert.equals(1, #W.callbacks())
      -- the Recent Allies list W.build makes with it attaches too (TASK-036 D12)
      assert.same({ "ListsWho", "ListsRecentAllies" }, ns.Compat.Active())
    end)

    it("WH-retail later: attached one frame after Blizzard_FriendsFrame loads, once", function()
      boot("retail")
      load("retail")
      assert.equals(1, #W.callbacks())
      fake.fire("ADDON_LOADED", who.ADDONS.retail, false)
      fake.flush()
      assert.equals(1, #W.callbacks())
    end)

    for _, mode in ipairs(style.MODES) do
      it("WH-retail " .. mode[1] .. ": the slot where Name started; Name moved and narrowed, its right edge kept", function()
        boot("retail")
        load("retail")
        style.set(ns, mode[2], mode[3])
        show({ info("Bystander") })
        local before = { fake.rect(W.row(1).Variable) }
        show({ info(NOTED.retail) })
        local row = W.row(1)
        local s = slotOf("retail", row)
        local w = (s.tex:IsShown() and 13 or 0)
        if s.text:IsShown() then w = w + (s.tex:IsShown() and 2 or 0) + s.text:GetStringWidth() end
        assert.is_true(math.abs(slotLeft(s) - (left(row) + 6)) < EPS)
        assert.same({ 13, 13 }, { s.tex:GetSize() })
        assert.equals(mode[2], s.tex:IsShown())
        assert.is_true(math.abs(middle(s.tex) - middle(row)) < EPS)
        assert.same({ "LEFT", row, "LEFT", 6 + w + 4, 0 }, point(row.Name))
        assert.is_true(math.abs(row.Name:GetWidth() - (106 - w - 4)) < EPS)
        assert.is_true(math.abs(right(row.Name) - (left(row) + 112)) < EPS)
        assert.same(before, { fake.rect(row.Variable) })
        if mode[3] then
          assert.is_true(s.text:IsShown())
          assert.same(style.BYTES.negative, style.bytes(s.text:GetTextColor()))
        end
      end)
    end

    it("WH-retail the callback writes only Name's point and width of Blizzard's regions", function()
      boot("retail")
      load("retail")
      show({ info("Bystander") })
      local row = W.row(1)
      local spies = {}
      for _, k in ipairs({ "Name", "Variable", "Level", "Class" }) do
        for _, m in ipairs({ "SetPoint", "ClearAllPoints", "SetWidth", "SetSize", "SetText", "Hide", "Show",
          "SetTextColor", "SetShown", "SetHeight" }) do
          spies[k .. ":" .. m] = ui.spy(row[k], m)
        end
      end
      local cb = W.callbacks()[1]
      W.results = { info(NOTED.retail) }
      cb.func(cb.owner, row, { index = 1, info = W.results[1] })
      local used = {}
      for k, s in pairs(spies) do if s.n > 0 then used[#used + 1] = k end end
      table.sort(used)
      assert.same({ "Name:SetPoint", "Name:SetWidth" }, used)
    end)
  end)

  describe("WH-fit", function()
    it("WH-fit Retail: a row reused for an unnoted player gets Blizzard's own anchor and width back", function()
      boot("retail")
      load("retail")
      show({ info(NOTED.retail) })
      local row = W.row(1)
      assert.are_not.equal(6, point(row.Name)[4])
      show({ info("Bystander") })
      assert.is_true(rawequal(row, W.row(1)))
      assert.same({ "LEFT", row, "LEFT", 6, 0 }, point(row.Name))
      assert.equals(106, row.Name:GetWidth())
      assert.is_false(marked("retail", row))
    end)

    it("WH-fit Retail: initialized again and again, Name is shifted once from Blizzard's anchor", function()
      boot("retail")
      load("retail")
      show({ info(NOTED.retail) })
      local at, width = point(W.row(1).Name), W.row(1).Name:GetWidth()
      W.update()
      W.update()
      assert.same(at, point(W.row(1).Name))
      assert.equals(width, W.row(1).Name:GetWidth())
    end)

    for _, case in ipairs({
      { "a second point", function(row) row.Name:SetPoint("RIGHT", row, "RIGHT", -10, 0) end },
      { "another point", function(row) row.Name:ClearAllPoints(); row.Name:SetPoint("TOPLEFT", row, "TOPLEFT", 6, 0) end },
    }) do
      it("WH-fit Retail: a Name re-anchored by someone else (" .. case[1] .. ") gets no marker and no write", function()
        boot("retail")
        load("retail")
        show({ info("Bystander") })
        local row = W.row(1)
        case[2](row)
        local pts = {}
        for i = 1, row.Name:GetNumPoints() do pts[i] = point(row.Name, i) end
        show({ info(NOTED.retail) })
        assert.is_true(rawequal(row, W.row(1)))
        assert.is_false(marked("retail", row))
        local now = {}
        for i = 1, row.Name:GetNumPoints() do now[i] = point(row.Name, i) end
        assert.same(pts, now)
        assert.equals(106, row.Name:GetWidth())
      end)
    end

    -- The record is Blizzard's anchor and width as they were when the row was first seen; another addon
    -- may move Name later (security-reviewer-iter1-4). Each draw checks that Name still holds what we
    -- left on it, and takes the row as it is now when it does not.
    local function writes(row, fn)
      local spies = {}
      for _, m in ipairs({ "SetPoint", "ClearAllPoints", "SetWidth", "SetSize" }) do spies[m] = ui.spy(row.Name, m) end
      fn()
      local n = 0
      for _, s in pairs(spies) do n = n + s.n end
      return n
    end
    local function allPoints(r)
      local out = {}
      for i = 1, r:GetNumPoints() do out[i] = point(r, i) end
      return out
    end

    it("WH-fit Retail: a Name another addon re-anchored after our shift is the new baseline, not overwritten", function()
      boot("retail")
      load("retail")
      show({ info(NOTED.retail) })
      local row = W.row(1)
      row.Name:ClearAllPoints()
      row.Name:SetPoint("LEFT", row, "LEFT", 40, 0)
      row.Name:SetWidth(90)
      show({ info(NOTED.retail) })
      local s = slotOf("retail", row)
      local w = right(s.tex) - left(s.tex)
      assert.is_true(marked("retail", row))
      assert.is_true(math.abs(slotLeft(s) - (left(row) + 40)) < EPS)
      assert.same({ "LEFT", row, "LEFT", 40 + w + 4, 0 }, point(row.Name))
      assert.is_true(math.abs(row.Name:GetWidth() - (90 - w - 4)) < EPS)
      show({ info("Bystander") })
      assert.same({ "LEFT", row, "LEFT", 40, 0 }, point(row.Name))
      assert.equals(90, row.Name:GetWidth())
    end)

    it("WH-fit Retail: a Name another addon gave a second point after our shift gets no marker and no write", function()
      boot("retail")
      load("retail")
      show({ info(NOTED.retail) })
      local row = W.row(1)
      row.Name:SetPoint("RIGHT", row, "RIGHT", -10, 0)
      local pts, width = allPoints(row.Name), row.Name:GetWidth()
      local n = writes(row, function() show({ info(NOTED.retail) }) end)
      assert.is_false(marked("retail", row))
      assert.equals(0, n)
      assert.same(pts, allPoints(row.Name))
      assert.equals(width, row.Name:GetWidth())
    end)

    it("WH-fit Retail: a Name another addon moved after our shift is not restored over when the row goes unmarked", function()
      boot("retail")
      load("retail")
      show({ info(NOTED.retail) })
      local row = W.row(1)
      row.Name:ClearAllPoints()
      row.Name:SetPoint("TOPLEFT", row, "TOPLEFT", 3, -2)
      local pts, width = allPoints(row.Name), row.Name:GetWidth()
      local n = writes(row, function() show({ info("Bystander") }) end)
      assert.is_false(marked("retail", row))
      assert.equals(0, n)
      assert.same(pts, allPoints(row.Name))
      assert.equals(width, row.Name:GetWidth())
    end)

    it("WH-fit Retail: the setting going off writes back only what still holds our write (DR-016)", function()
      boot("retail")
      load("retail")
      show({ info(NOTED.retail) })
      local row = W.row(1)
      row.Name:ClearAllPoints()
      row.Name:SetPoint("TOPLEFT", row, "TOPLEFT", 3, -2) -- another addon moves Name after our shift
      local pts, width = allPoints(row.Name), row.Name:GetWidth()
      local n = writes(row, function() ns.Store.SetSetting("listMarkers", false) end)
      assert.is_false(marked("retail", row))
      assert.equals(0, n)
      assert.same(pts, allPoints(row.Name))
      assert.equals(width, row.Name:GetWidth())
    end)

    it("WH-fit Retail: a Name another addon re-anchored on a row we had restored is the new baseline", function()
      boot("retail")
      load("retail")
      show({ info(NOTED.retail) })
      show({ info("Bystander") }) -- restored: Blizzard's anchor and width, moved off
      local row = W.row(1)
      row.Name:ClearAllPoints()
      row.Name:SetPoint("LEFT", row, "LEFT", 30, 0)
      row.Name:SetWidth(80)
      show({ info(NOTED.retail) })
      local s = slotOf("retail", row)
      local w = right(s.tex) - left(s.tex)
      assert.is_true(math.abs(slotLeft(s) - (left(row) + 30)) < EPS)
      assert.same({ "LEFT", row, "LEFT", 30 + w + 4, 0 }, point(row.Name))
      show({ info("Bystander") })
      assert.same({ "LEFT", row, "LEFT", 30, 0 }, point(row.Name))
      assert.equals(80, row.Name:GetWidth())
    end)

    it("WH-fit Retail: a Name another addon gave a second point on a row we had restored gets no marker, no write", function()
      boot("retail")
      load("retail")
      show({ info(NOTED.retail) })
      show({ info("Bystander") })
      local row = W.row(1)
      row.Name:SetPoint("RIGHT", row, "RIGHT", -10, 0)
      local n = writes(row, function() show({ info(NOTED.retail) }) end)
      assert.is_false(marked("retail", row))
      assert.equals(0, n)
    end)

    it("WH-fit Retail: a Name another addon only resized after our shift is the new baseline, anchor as it is", function()
      boot("retail")
      load("retail")
      show({ info(NOTED.retail) })
      local row = W.row(1)
      local at = point(row.Name)
      row.Name:SetWidth(70)
      show({ info(NOTED.retail) })
      local s = slotOf("retail", row)
      local w = right(s.tex) - left(s.tex)
      assert.is_true(math.abs(slotLeft(s) - (left(row) + at[4])) < EPS)
      assert.same({ "LEFT", row, "LEFT", at[4] + w + 4, 0 }, point(row.Name))
      assert.is_true(math.abs(row.Name:GetWidth() - (70 - w - 4)) < EPS)
    end)

    it("WH-fit Retail: the client's rounding of what we wrote (a hair off) is no other addon's move", function()
      boot("retail")
      load("retail")
      show({ info(NOTED.retail) })
      local row = W.row(1)
      local getPoint, getWidth = row.Name.GetPoint, row.Name.GetWidth
      row.Name.GetPoint = function(self, i)
        local p, rel, rp, x, y = getPoint(self, i)
        return p, rel, rp, x + 1e-5, y
      end
      row.Name.GetWidth = function(self) return getWidth(self) + 1e-5 end
      show({ info(NOTED.retail) })
      local s = slotOf("retail", row)
      assert.is_true(math.abs(slotLeft(s) - (left(row) + 6)) < EPS) -- Blizzard's anchor is still the baseline
    end)

    it("WH-fit Retail: Name still as we left it is shifted and restored as before (the check is no false alarm)", function()
      boot("retail")
      load("retail")
      for _ = 1, 3 do show({ info(NOTED.retail) }) end
      local row = W.row(1)
      assert.is_true(marked("retail", row))
      show({ info("Bystander") })
      assert.same({ "LEFT", row, "LEFT", 6, 0 }, point(row.Name))
      assert.equals(106, row.Name:GetWidth())
    end)

    it("WH-fit Forever: a long name's widest word is cut with … or gives way to the icon, clear of the button", function()
      boot("forever")
      load("forever")
      style.set(ns, false, true)
      style.custom(ns, { negative = CJK12 })
      show({ info("Thrallicaxyz Doomhammerxyz") }) -- 26 letters: about 42 of room left
      local row = W.row(1)
      local s = slotOf("forever", row)
      assert.is_true(marked("forever", row))
      if s.text:IsShown() then assert.equals("\226\128\166", s.text:GetText():sub(-3)) end
      assert.is_true(slotRight(s) <= left(row.InviteButton) - 4 + EPS)
    end)

    it("WH-fit Forever: a name too long for a 16 icon gets no slot and Blizzard is untouched; hover still notes", function()
      boot("forever")
      load("forever")
      show({ info(CUT.forever) })
      local row = W.row(1)
      assert.is_false(marked("forever", row))
      local snap = snapshot("forever", row)
      ns.Store.SetSetting("listMarkers", false)
      W.update()
      assert.same(snapshot("forever", row), snap)
      ns.Store.SetSetting("listMarkers", true)
      W.update()
      fake.hover(W.row(1))
      local tip = fake.tooltip
      assert.equals(CUT.forever, tip.lines[1][1])
      assert.equals("cut one", tip.lines[#tip.lines][1])
    end)

    it("WH-fit Forever: on the player's own row (no invite button) the room reaches the name's right end", function()
      boot("forever")
      load("forever")
      W.player = "Arthasxyz Menethilxyz"
      style.set(ns, false, true)
      style.custom(ns, { neutral = CJK8 })
      show({ info("Arthasxyz Menethilxyz") })
      local row = W.row(1)
      assert.is_false(row.InviteButton:IsShown())
      local s = slotOf("forever", row)
      assert.is_true(s.text:IsShown())
      assert.equals(CJK8, s.text:GetText())
      assert.is_true(slotRight(s) > left(row.InviteButton) - 4) -- past where the button would stop it
    end)

    it("WH-fit Retail: the slot never takes more than 40% of Name's 106", function()
      boot("retail")
      load("retail")
      style.set(ns, false, true)
      style.custom(ns, { negative = ("\231\149\140"):rep(40) }) -- far wider than any room
      show({ info(NOTED.retail) })
      local row = W.row(1)
      local s = slotOf("retail", row)
      assert.is_true(s.text:IsShown())
      assert.is_true(slotRight(s) - slotLeft(s) <= 0.4 * 106 + EPS)
      assert.is_true(slotRight(s) - slotLeft(s) > 0.4 * 106 - 20)
    end)

    it("WH-fit Forever: the slot never takes more than 40% of the name's width, even with the room to spare", function()
      boot("forever")
      load("forever")
      W.player = "Arthasxyz Menethilxyz"
      style.set(ns, false, true)
      style.custom(ns, { neutral = ("\231\149\140"):rep(40) }) -- far wider than any room
      show({ info("Arthasxyz Menethilxyz") })
      local row = W.row(1)
      assert.is_false(row.InviteButton:IsShown())
      local s = slotOf("forever", row)
      assert.is_true(s.text:IsShown())
      local nameWidth = right(row.Name) - left(row.Name)
      local room = right(row.Name) - slotLeft(s) -- what is left of the name's span after the slot's start
      assert.is_true(room > 0.4 * nameWidth) -- so the 40% is what binds, not the span's end
      assert.is_true(slotRight(s) - slotLeft(s) <= 0.4 * nameWidth + EPS)
      assert.is_true(slotRight(s) - slotLeft(s) > 0.4 * nameWidth - 20) -- and it does fill what it may
    end)

    it("WH-fit Forever: the same name with the invite button shown is cut before it", function()
      boot("forever")
      load("forever")
      style.set(ns, false, true)
      style.custom(ns, { neutral = CJK8 })
      show({ info("Arthasxyz Menethilxyz") })
      local s = slotOf("forever", W.row(1))
      assert.are_not.equal(CJK8, s.text:IsShown() and s.text:GetText() or CJK8 .. "x")
      assert.is_true(slotRight(s) <= left(W.row(1).InviteButton) - 4 + EPS)
    end)
  end)

  for _, client in ipairs({ "forever", "retail" }) do
    describe(client, function()
      local function noted(i) return i % 3 == 0 end
      local function results()
        local out = {}
        for i = 1, 30 do out[i] = info(noted(i) and NOTED[client] or ("Player" .. i .. (client == "forever" and " Bystander" or ""))) end
        return out
      end

      it("WH-pool scrolling never leaves a stale marker", function()
        boot(client)
        load(client)
        show(results())
        for step = 0, 10 do
          W.scroll(step / 10)
          for _, row in ipairs(W.rows()) do
            assert.equals(noted(row:GetElementData().index), marked(client, row))
          end
        end
      end)

      it("WH-pool with the lists paused, hovering a row that showed a marker shows nothing", function()
        boot(client)
        load(client)
        show(results())
        local row = W.row(3)
        assert.is_true(marked(client, row))
        ns.Store.SetSetting("listMarkers", false)
        fake.hover(row)
        assert.is_false(fake.tooltip:IsShown())
      end)

      it("WH-hover a noted row whose texts fit: our tooltip, the name line and the note block, at ANCHOR_LEFT", function()
        boot(client)
        load(client)
        show({ info(NOTED[client]) })
        local row = W.row(1)
        fake.hover(row)
        local tip = fake.tooltip
        assert.is_true(tip:IsShown() and tip:IsOwned(row))
        assert.equals("ANCHOR_LEFT", tip.anchor)
        assert.equals(NOTED[client], tip.lines[1][1])
        local c = env.RAID_CLASS_COLORS.WARRIOR
        assert.same({ c.r, c.g, c.b }, { tip.lines[1][2], tip.lines[1][3], tip.lines[1][4] })
        assert.equals(ns.L["Player Codex"], tip.lines[3].right)
        assert.equals("ninja looted the BoE", tip.lines[4][1])
        who.hook(row, "OnLeave")(row)
        assert.is_false(tip:IsShown())
      end)

      it("WH-hover a cut row: Blizzard's tooltip with our block appended; leaving leaves Blizzard's", function()
        boot(client)
        load(client)
        show({ info(CUT[client]) })
        local row = W.row(1)
        fake.hover(row)
        local tip = fake.tooltip
        assert.same({ CUT[client], "Level 60", "Orgrimmar", " " }, { tip.lines[1][1], tip.lines[2][1], tip.lines[3][1],
          tip.lines[4][1] })
        assert.equals("cut one", tip.lines[6][1])
        who.hook(row, "OnLeave")(row)
        assert.is_true(tip:IsShown())
      end)

      it("WH-hover an unnoted row gets no tooltip of ours", function()
        boot(client)
        load(client)
        show({ info(client == "forever" and "Nobody Atall" or "Nobody") })
        fake.hover(W.row(1))
        assert.is_false(fake.tooltip:IsShown())
      end)

      it("WH-hover a secret class reads Highlight White and is vetted", function()
        boot(client)
        load(client)
        local s = secret.new("string")
        show({ info(NOTED[client], { filename = s }) })
        fake.hover(W.row(1))
        local l = fake.tooltip.lines[1]
        assert.same({ 1, 1, 1 }, { l[2], l[3], l[4] })
        assert.is_true(fake.secretCalls.vetted(s))
      end)
    end)
  end

  it("WH-secret a secret info or fullName on either client: no marker, each vetted", function()
    for _, client in ipairs({ "forever", "retail" }) do
      boot(client)
      load(client)
      local si, sn = secret.new("string"), secret.new("string")
      show({ si, info(sn) })
      for _, row in ipairs(W.rows()) do assert.is_false(marked(client, row)) end
      assert.is_true(fake.secretCalls.vetted(si))
      assert.is_true(fake.secretCalls.vetted(sn))
      assert.same({}, ns.Guard.Errors())
    end
  end)

  it("WH-secret an info or a fullName of another type, or a row whose regions are secret: no marker, no error", function()
    for _, client in ipairs({ "forever", "retail" }) do
      boot(client)
      load(client)
      show({ info("Bystander Atall"), info(42) })
      for _, row in ipairs(W.rows()) do assert.is_false(marked(client, row)) end
      local cb = W.callbacks()[1]
      for _, odd in ipairs({ 42, "x", true }) do -- Blizzard's own InitButton would not survive these: called directly
        cb.func(cb.owner, W.row(1), { index = 1, info = odd })
        assert.is_false(marked(client, W.row(1)))
      end
      local s = secret.new("table")
      local row = { HookScript = function() end, Name = s, InviteButton = s }
      cb.func(cb.owner, row, { index = 1, info = info(NOTED[client]) })
      assert.is_true(fake.secretCalls.vetted(s))
      assert.same({}, ns.Guard.Errors())
    end
  end)

  describe("WH-fit unreadable geometry", function()
    local function secretly(region, method, kind, i)
      local real = region[method]
      region[method] = function(self, ...)
        local out = { real(self, ...) }
        out[i or 1] = secret.new(kind)
        return unpack(out, 1, math.max(#out, i or 1))
      end
    end

    for _, case in ipairs({
      { "Name's width", function(row) secretly(row.Name, "GetWidth", "number") end },
      { "Name's relative region", function(row) secretly(row.Name, "GetPoint", "string", 2) end },
      { "Name's point count", function(row) secretly(row.Name, "GetNumPoints", "number") end },
    }) do
      it("WH-fit Retail: an unreadable " .. case[1] .. " gives no marker and no write", function()
        boot("retail")
        load("retail")
        show({ info("Bystander") })
        local row = W.row(1)
        case[2](row)
        local set = { point = ui.spy(row.Name, "SetPoint"), width = ui.spy(row.Name, "SetWidth") }
        show({ info(NOTED.retail) })
        assert.is_true(rawequal(row, W.row(1)))
        assert.is_false(marked("retail", row))
        assert.equals(0, set.point.n + set.width.n)
        assert.same({}, ns.Guard.Errors())
      end)
    end

    for _, case in ipairs({
      { "invite button's left", function(row) secretly(row.InviteButton, "GetLeft", "number") end },
      { "invite button's shown state", function(row) secretly(row.InviteButton, "IsShown", "boolean") end },
      { "name's text width", function(row) secretly(row.Name, "GetStringWidth", "number") end },
    }) do
      it("WH-fit Forever: an unreadable " .. case[1] .. " gives no marker", function()
        boot("forever")
        load("forever")
        show({ info("Bystander Atall") })
        local row = W.row(1)
        case[2](row)
        show({ info(NOTED.forever) })
        assert.is_true(rawequal(row, W.row(1)))
        assert.is_false(marked("forever", row))
        assert.same({}, ns.Guard.Errors())
      end)
    end
  end)

  it("WH-names the surface reads nothing but fullName and filename of the info", function()
    boot("retail")
    load("retail")
    local seen = {}
    local t = info(NOTED.retail)
    local proxy = setmetatable({}, { __index = function(_, k) seen[k] = true; return t[k] end })
    local cb = W.callbacks()[1]
    show({ info("Bystander") })
    cb.func(cb.owner, W.row(1), { index = 1, info = proxy })
    seen = {}
    cb.func(cb.owner, W.row(1), { index = 1, info = proxy })
    assert.same({ fullName = true, filename = true }, seen)
    assert.is_nil(addon.writes(env).WhoFrame)
  end)

  it("WH-widest our tooltip stays at most 268 wide with the longest name", function()
    boot("retail")
    load("retail")
    show({ info("Thrallicaxyz-Shatteredhalls") })
    fake.hover(W.row(1))
    local width, problems = layout.tooltip(fake, 268)
    assert.same({}, problems)
    assert.is_true(width <= 268)
  end)
end)
