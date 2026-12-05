-- The Blizzard_GroupFinder_VanillaStyle and C_LFGList fakes (TASK-027, DR-010) and the
-- client's hooksecurefunc (spec/helpers/ui.lua): each behaves as the facts it cites
-- (spec/helpers/lfg_forever.lua). No Player Codex file is loaded.
local addon = require("spec.helpers.addon")
local lfg = require("spec.helpers.lfg_forever")
local secret = require("spec.helpers.secret")
local text = require("spec.helpers.text")
local ui = require("spec.helpers.ui")

local LONG = "Thrallicaxyz Doomhammerxyz" -- 26 letters: past NameMaxWidth in GameFontNormalLarge

local function group(leader, n)
  local members = { { name = leader, classFilename = "WARRIOR", level = 60, isLeader = true } }
  for i = 2, n do members[i] = { name = "Member" .. i .. " Surname", classFilename = "MAGE", level = 60, isLeader = false } end
  return { leaderName = leader, numMembers = n, members = members }
end

describe("the Blizzard_GroupFinder_VanillaStyle fake", function()
  local env, fake, F
  before_each(function()
    local _
    _, env, fake = ui.load({ files = {}, strict_safe = false })
    F = lfg.install(fake, env)
  end)

  it("FK1 loads on demand: nothing of it until it loads, then its globals and one ADDON_LOADED", function()
    local seen = {}
    local f = fake.newFrame("Frame", nil, env.UIParent)
    f:RegisterEvent("ADDON_LOADED")
    f.scripts.OnEvent = function(_, _, name) seen[#seen + 1] = name end
    for _, g in ipairs({ "LFGBrowseSearchEntry_Update", "LFGBrowseSearchEntryTooltip_UpdateAndShow",
      "LFGBrowseSearchEntryTooltip", "LFGBrowseSearchEntry_OnEnter" }) do assert.is_nil(env[g]) end
    assert.is_false(env.C_AddOns.IsAddOnLoaded(lfg.ADDON))
    assert.is_table(env.C_LFGList) -- the engine API is there before
    F.load()
    assert.is_function(env.LFGBrowseSearchEntry_Update)
    assert.is_function(env.LFGBrowseSearchEntryTooltip_UpdateAndShow)
    assert.equals(F.tooltip, env.LFGBrowseSearchEntryTooltip)
    assert.is_true(env.C_AddOns.IsAddOnLoaded(lfg.ADDON))
    assert.same({ lfg.ADDON }, seen)
    assert.same({}, addon.writes(env)) -- the client's globals, not an addon's
  end)

  it("FK2 a solo row: the crown hidden, the name at its TOPLEFT +5, the new-player icon after the class", function()
    F.load()
    F.results[1] = group("Thrallica Doomhammer", 1)
    local row = F.row(1)
    assert.is_false(row.PartyIcon:IsShown())
    local p, rel, rp, x, y = row.Name:GetPoint(1)
    assert.same({ "TOPLEFT", "TOPLEFT", 5, 0 }, { p, rp, x, y })
    assert.equals(row.PartyIcon, rel)
    assert.equals("Lvl 60", row.Level:GetText())
    assert.equals(row.ClassIcon, select(2, row.NewPlayerFriendlyIcon:GetPoint(1)))
  end)

  it("FK3 a group row: the crown shown, the name at its TOPRIGHT +0, the new-player icon after Discord", function()
    F.load()
    F.results[1] = group("Thrallica Doomhammer", 3)
    local row = F.row(1)
    assert.is_true(row.PartyIcon:IsShown())
    local p, rel, rp, x, y = row.Name:GetPoint(1)
    assert.same({ "TOPLEFT", "TOPRIGHT", 0, 0 }, { p, rp, x, y })
    assert.equals(row.PartyIcon, rel)
    assert.is_false(row.Level:IsShown())
    assert.equals(row.DiscordIcon, select(2, row.NewPlayerFriendlyIcon:GetPoint(1)))
  end)

  it("FK4 resets the name's width each update, then caps it at NameMaxWidth less the shown icons", function()
    F.load()
    for _, c in ipairs({ { false, false, 200 }, { true, false, 180 }, { false, true, 179 }, { true, true, 159 } }) do
      local r = group(LONG, 3)
      r.discord, r.newPlayerFriendly = c[1], c[2]
      F.results[1] = r
      local row = F.row(1)
      assert.equals(c[3], row.Name:GetWidth())
      assert.equals(c[3], row.Name.width)
    end
    F.results[2] = group(LONG, 3)
    F.results[3] = group("Trol Llolo", 3)
    local row = F.row(2)
    assert.equals(200, row.Name.width)
    row.resultID = 3
    F.update(row)
    assert.equals(0, row.Name.width) -- SetWidth(0): as wide as the text again
    assert.equals(text.width("Trol Llolo", 16), row.Name:GetWidth())
    assert.equals(row.Name:GetStringWidth(), row.Name:GetUnboundedStringWidth())
  end)

  it("FK5 OnEnter looks the tooltip global up at call time, then anchors the tooltip to the row", function()
    F.load()
    F.results[7] = group("Thrallica Doomhammer", 3)
    local row = F.row(7)
    local calls = {}
    env.LFGBrowseSearchEntryTooltip_UpdateAndShow = function(...) calls[#calls + 1] = { ... } end
    F.hover(row)
    assert.equals(1, #calls)
    assert.equals(F.tooltip, calls[1][1])
    assert.equals(7, calls[1][2])
    local p, rel, rp, x, y = F.tooltip:GetPoint(1)
    assert.same({ "TOPLEFT", "TOPRIGHT", 8, 38 }, { p, rp, x, y })
    assert.equals(row, rel)
    F.update(row) -- the row under the cursor: the update ends in OnEnter (Browse.lua:497-503)
    assert.equals(2, #calls)
  end)

  it("FK6 the tooltip lists the leader, other members only up to 10, shows, and hides on leave", function()
    F.load()
    F.results[1] = group("Thrallica Doomhammer", 10)
    F.results[2] = group("Thrallica Doomhammer", 11)
    F.hover(F.row(1))
    assert.equals(10, #F.listed)
    assert.is_true(F.tooltip:IsShown())
    assert.equals(200, F.tooltip:GetWidth())
    F.leave()
    assert.is_false(F.tooltip:IsShown())
    F.hover(F.row(2))
    assert.same({ "Thrallica Doomhammer" }, F.listed)
  end)

  it("FK7 C_LFGList answers from the results in new tables, counts only the addon's reads, refuses a secret", function()
    F.load()
    F.results[1] = group("Thrallica Doomhammer", 3)
    F.row(1)
    assert.equals(0, F.calls) -- Blizzard's own reads are not counted
    local a, b = env.C_LFGList.GetSearchResultInfo(1), env.C_LFGList.GetSearchResultInfo(1)
    assert.is_false(rawequal(a, b))
    assert.equals(3, a.numMembers)
    assert.equals("Thrallica Doomhammer", a.leaderName)
    assert.is_nil(env.C_LFGList.GetSearchResultInfo(2))
    assert.is_true(env.C_LFGList.GetSearchResultPlayerInfo(1, 1).isLeader)
    assert.is_nil(env.C_LFGList.GetSearchResultPlayerInfo(1, 4))
    assert.equals(5, F.calls)
    assert.same({ "GetSearchResultInfo", "GetSearchResultInfo", "GetSearchResultInfo", "GetSearchResultPlayerInfo",
      "GetSearchResultPlayerInfo" }, { F.callLog[1], F.callLog[2], F.callLog[3], F.callLog[4], F.callLog[5] })
    assert.has_error(function() env.C_LFGList.GetSearchResultInfo(secret.new("number")) end)
  end)

  it("FK8 the tooltip is clamped: placed past the right edge it reports the clamped rect", function()
    F.load()
    F.results[1] = group("Thrallica Doomhammer", 3)
    F.hover(F.row(1, 800, 600)) -- TOPRIGHT + 8 = 1120 > 1024
    local l, b, r, t = F.tooltip:GetLeft(), F.tooltip:GetBottom(), F.tooltip:GetRight(), F.tooltip:GetTop()
    assert.equals(1024, r)
    assert.equals(824, l)
    assert.equals(638, t)
    assert.equals(t - F.tooltip:GetHeight(), b)
  end)

  it("FK9 a GameTooltipTemplate tooltip: hidden, the line API, laid out when shown", function()
    local tip = env.CreateFrame("GameTooltip", "X", env.UIParent, "GameTooltipTemplate")
    assert.is_false(tip:IsShown())
    tip:SetOwner(env.UIParent, "ANCHOR_NONE")
    tip:SetMinimumWidth(268)
    tip:AddLine("Header")
    tip:AddLine(("word "):rep(80), 1, 1, 1, true)
    assert.equals(2, tip:NumLines())
    tip:Show()
    assert.equals(268 + 2 * lfg.PADDING, tip:GetWidth())
    local wrapped = #text.lines(("word "):rep(80), 12, 268, true)
    assert.equals(14 + wrapped * 12 + 2 + 2 * lfg.PADDING, tip:GetHeight())
    tip:SetOwner(env.UIParent, "ANCHOR_NONE")
    assert.equals(0, tip:NumLines())
    assert.equals(0, tip:GetMinimumWidth())
  end)

  it("FK10 a hidden Discord icon takes no width (collapsesLayout)", function()
    F.load()
    F.results[1] = group("Trol Llolo", 3)
    local row = F.row(1)
    assert.equals(0, row.DiscordIcon:GetWidth())
    F.results[1].discord = true
    F.update(row)
    assert.equals(16, row.DiscordIcon:GetWidth())
  end)

  it("FK11 ActivityName hangs off the name's bottom left (0, -2), 0 x 15, and the update sets its text", function()
    F.load()
    F.results[1] = group("Trol Llolo", 3)
    F.results[1].activity = "Scarlet Monastery"
    local row = F.row(1)
    local a = row.ActivityName
    assert.same({ "TOPLEFT", row.Name, "BOTTOMLEFT", 0, -2 }, { a:GetPoint(1) })
    assert.same({ 0, 15 }, { a.width, a.height })
    assert.equals("Scarlet Monastery", a:GetText())
    assert.equals((fake.rect(row.Name)), (fake.rect(a)))
    assert.is_true(a:GetWidth() > 0) -- as wide as its text: it has no cap of its own
    F.results[1].activity = "3 activities"
    F.update(row)
    assert.equals("3 activities", a:GetText())
    assert.is_true(a:GetStringWidth() > 0)
    row.Name:SetPoint("TOPLEFT", row.PartyIcon, "TOPRIGHT", 30, 0) -- the name moves: it follows
    assert.equals((fake.rect(row.Name)), (fake.rect(a)))
    assert.equals(8 + 16 + 30, (fake.rect(a)) - 100)
  end)

  -- TASK-034: the row's clicks and its right-click menu.
  local function texts(list)
    local out = {}
    for i, e in ipairs(list) do out[i] = e.kind .. (e.text and (":" .. e.text) or "") end
    return out
  end

  it("FK12 a row's own scripts: OnClick, no PreClick or PostClick; it takes left and right button-up clicks", function()
    F.load()
    F.results[1] = group("Trol Llolo", 1)
    local row = F.row(1)
    assert.is_function(row.scripts.OnClick)
    assert.is_nil(row.scripts.PreClick)
    assert.is_nil(row.scripts.PostClick)
    assert.same({ "LeftButtonUp", "RightButtonUp" }, row.clicks)
  end)

  it("FK13 one right click: PreClick, then OnClick, which builds the menu (PopulateDescription's post-hook), then PostClick", function()
    F.load()
    F.results[1] = group("Trol Llolo", 1)
    local row, order = F.row(1), {}
    row:HookScript("PreClick", function(self, button) order[#order + 1] = { "PreClick", self, button } end)
    row:HookScript("PostClick", function(self, button) order[#order + 1] = { "PostClick", self, button } end)
    env.hooksecurefunc(env.Menu, "PopulateDescription", function(_, _, d) order[#order + 1] = { "populated", #d.elements } end)
    local root = F.rightClick(row)
    assert.same({ { "PreClick", row, "RightButton" }, { "populated", 5 }, { "PostClick", row, "RightButton" } }, order)
    assert.same({ "PreClick", "PostClick" }, F.rowHooks[row])
    assert.is_table(root)
  end)

  it("FK14 the menu: built for LFGBrowseFrame.SearchEntryDropDown, which 1.60.1 lacks, so for the top-level parent; no tag; five entries", function()
    F.load()
    F.results[1] = group("Trol Llolo", 1)
    local root = F.rightClick(F.row(1))
    assert.is_nil(env.LFGBrowseFrame.SearchEntryDropDown)
    assert.equals(env.UIParent, env.GetAppropriateTopLevelParent())
    assert.equals(env.UIParent, fake.contextMenus[#fake.contextMenus].owner)
    assert.equals(root, fake.contextMenus[#fake.contextMenus].root)
    assert.is_nil(root.tag)
    assert.same({ "title:Trol Llolo", "button:Send Message", "button:Invite", "button:Report Group", "button:Report Advertisement" },
      texts(root.elements))
    assert.is_true(root.elements[3]:IsEnabled()) -- a solo result can be invited (:1462-1478)
    F.results[2] = group("Trol Llolo", 3)
    assert.is_false(F.rightClick(F.row(2)).elements[3]:IsEnabled())
    F.load({ dropDown = true })
    F.results[3] = group("Trol Llolo", 1)
    F.rightClick(F.row(3))
    assert.equals(env.LFGBrowseFrame.SearchEntryDropDown, fake.contextMenus[#fake.contextMenus].owner)
  end)

  it("FK15 MenuUtil calls Menu.PopulateDescription through the table field: a post-hook runs after the generator", function()
    F.load()
    F.results[1] = group("Trol Llolo", 1)
    local got
    env.hooksecurefunc(env.Menu, "PopulateDescription", function(...) got = { select("#", ...), ... } end)
    local root = F.rightClick(F.row(1))
    assert.equals(3, got[1])
    assert.is_function(got[2])
    assert.equals(env.UIParent, got[3])
    assert.equals(root, got[4])
  end)

  it("FK16 no menu for a delisted result, the player's own listing or a result that is gone; PostClick runs anyway", function()
    F.load()
    for id, extra in ipairs({ { isDelisted = true }, { hasSelf = true }, {} }) do
      F.results[id] = group("Trol Llolo", 1)
      for k, v in pairs(extra) do F.results[id][k] = v end
      local row, post = F.row(id), 0
      if id == 3 then F.results[3] = nil end
      row:HookScript("PostClick", function() post = post + 1 end)
      local menus = #fake.contextMenus
      assert.is_nil(F.rightClick(row))
      assert.equals(menus, #fake.contextMenus)
      assert.equals(1, post)
    end
    F.results[4] = group("Trol Llolo", 1)
    local row = F.row(4)
    fake.click(row, "LeftButton")
    assert.same({ row }, F.selected)
    assert.is_nil(F.menu)
  end)

  it("FK17 other menus go through the same PopulateDescription with their own owner, and a tagged one runs its callbacks", function()
    F.load()
    local owners, chat = {}, fake.newFrame("Frame", nil, env.UIParent)
    env.hooksecurefunc(env.Menu, "PopulateDescription", function(_, owner, d) owners[#owners + 1] = { owner, d.tag } end)
    local called = 0
    env.Menu.ModifyMenu("MENU_UNIT_FRIEND", function() called = called + 1 end)
    fake.openUnitPopup("FRIEND", { name = "Garrosh-Hellscream", ownerFrame = chat }) -- FriendsFrame.lua:205-227
    env.MenuUtil.CreateContextMenu(nil, function() end)
    assert.same({ { chat, "MENU_UNIT_FRIEND" }, { env.UIParent, nil } }, owners)
    assert.equals(1, called)
  end)

  it("FK18 a pooled row given another result is Init'ed again: its resultID, isDelisted reset, the update", function()
    F.load()
    F.results[1] = group("Trol Llolo", 1)
    F.results[1].isDelisted = true
    F.results[2] = group("Garrosh Hellscream", 1)
    local row = F.row(1)
    assert.is_true(row.isDelisted)
    F.reuse(row, 2)
    assert.equals(2, row.resultID)
    assert.is_nil(row.isDelisted) -- false from Init, then the update's own (nil here)
    assert.equals("Garrosh Hellscream", row.Name:GetText())
  end)
end)

describe("the client's hooksecurefunc", function()
  local env, fake
  before_each(function()
    local _
    _, env, fake = ui.load({ files = {}, strict_safe = false })
  end)

  it("HS1 runs the original, then the hook with the same arguments, and returns the original's results", function()
    local order = {}
    addon.assign(env, "Target", function(a, b) order[#order + 1] = "original " .. a .. b; return "r1", nil, "r3" end)
    env.hooksecurefunc("Target", function(a, b) order[#order + 1] = "hook " .. a .. b; return "dropped" end)
    local r = { n = select("#", env.Target("x", "y")), env.Target("x", "y") }
    assert.same({ "original xy", "hook xy", "original xy", "hook xy" }, order)
    assert.same({ n = 3, "r1", nil, "r3" }, r)
    assert.equals("Target", fake.hooks[1].name)
    assert.is_nil(fake.hooks[1].tbl)
    assert.same({}, addon.writes(env)) -- the client's write
  end)

  it("HS2 hooks a table's function, refuses a target that is no function, and reports a hook's error", function()
    local t = { f = function() return 1 end }
    env.hooksecurefunc(t, "f", function() error("boom") end)
    assert.equals(1, t.f())
    assert.equals(1, #env.errors)
    assert.has_error(function() env.hooksecurefunc("Missing", function() end) end)
  end)

  it("HS3 under strict_safe a hook that is no Guard wrapper is refused", function()
    local _, e = ui.load({ files = {}, isWrapped = function() return false end, strict_safe = true })
    addon.assign(e, "Target", function() end)
    assert.has_error(function() e.hooksecurefunc("Target", function() end) end)
  end)
end)
