-- The Retail Blizzard_GroupFinder LFGList fake (TASK-028, DR-010) and the client's GetMouseFoci
-- (spec/helpers/ui.lua): each behaves as the facts it cites (spec/helpers/lfg_retail.lua). No
-- Player Codex file is loaded.
local addon = require("spec.helpers.addon")
local lfg = require("spec.helpers.lfg_retail")
local secret = require("spec.helpers.secret")
local text = require("spec.helpers.text")
local ui = require("spec.helpers.ui")

local EPS = 1e-6
local LONG = "Chill M+ keys, no leavers, all welcome, be nice" -- past 176 in GameFontNormal

local function listing(title, extra)
  local r = { name = title, leaderName = "Thrallica-Silvermoon", numMembers = 2, members = {
    { name = "Thrallica-Silvermoon", classFilename = "WARRIOR", isLeader = true },
    { name = nil, classFilename = "MAGE", isLeader = false } } }
  for k, v in pairs(extra or {}) do r[k] = v end
  return r
end
local function point(r, i) local p, rel, rp, x, y = r:GetPoint(i or 1); return { p, rel, rp, x, y } end

describe("the Retail Blizzard_GroupFinder LFGList fake", function()
  local env, fake, F
  before_each(function()
    local _
    _, env, fake = ui.load({ files = {}, strict_safe = false, client = "retail" })
    F = lfg.install(fake, env)
  end)
  local GLOBALS = { "LFGListSearchEntry_Update", "LFGListSearchEntry_OnEnter", "LFGListUtil_SetSearchEntryTooltip",
    "LFGListApplicationViewer_UpdateApplicantMember", "LFGListApplicantMember_OnEnter" }

  it("RK1 loads with the UI: its globals, then one ADDON_LOADED; the client's writes, not an addon's", function()
    local seen = {}
    local f = fake.newFrame("Frame", nil, env.UIParent)
    f:RegisterEvent("ADDON_LOADED")
    f.scripts.OnEvent = function(_, _, name) seen[#seen + 1] = name end
    for _, g in ipairs(GLOBALS) do assert.is_nil(env[g]) end
    assert.is_table(env.C_LFGList)
    F.load()
    for _, g in ipairs(GLOBALS) do assert.is_function(env[g]) end
    assert.is_true(env.C_AddOns.IsAddOnLoaded(lfg.ADDON))
    assert.same({ lfg.ADDON }, seen)
    assert.same({}, addon.writes(env))
    F.load({ without = { "LFGListUtil_SetSearchEntryTooltip" } }) -- a second client, for the without list
  end)

  it("RK2 the search row: 312 x 54, the title at TOPLEFT 10,-6, the activity under it, DataDisplay right, voice after the title", function()
    F.load()
    F.results[1] = listing("Chill keys")
    local row = F.row(1)
    assert.same({ 312, 54 }, { row:GetSize() })
    assert.same({ "TOPLEFT", row, "TOPLEFT", 10, -6 }, point(row.Name))
    assert.equals("GameFontNormal", row.Name:GetFontObject())
    assert.equals(1, row.Name:GetMaxLines())
    assert.same({ "TOPLEFT", row.Name, "BOTTOMLEFT", 0, 0 }, point(row.ActivityName))
    assert.same({ 125, 24 }, { row.DataDisplay:GetSize() })
    assert.same({ "RIGHT", row, "RIGHT", 0, -1 }, point(row.DataDisplay))
    assert.same({ "LEFT", row.Name, "RIGHT", 5, -1 }, point(row.VoiceChat))
    assert.same({ 16, 16 }, { row.VoiceChat:GetSize() })
    assert.is_false(row.VoiceChat:IsShown())
    assert.is_true(row.DataDisplay:IsShown())
    assert.equals(lfg.ROW_REGIONS, select("#", row:GetRegions()))
  end)

  it("RK3 resets the title's width, caps it at 176, 165 applied, 22 less with voice; never re-anchors it", function()
    F.load()
    for _, c in ipairs({
      { {}, 176, true }, { { appStatus = "applied" }, 165, false }, { { pendingStatus = "applied" }, 165, false },
      { { voice = true }, 154, true }, { { voice = true, appStatus = "invited" }, 143, false },
    }) do
      F.results[1] = listing(LONG, c[1])
      local row = F.row(1)
      assert.equals(c[2], row.Name:GetWidth())
      assert.equals(c[3], row.DataDisplay:IsShown())
      assert.equals(c[1].voice == true, row.VoiceChat:IsShown())
      row.Name:SetPoint("TOPLEFT", row, "TOPLEFT", 30, -6) -- a stray offset: the update leaves it
      F.update(row)
      assert.same({ "TOPLEFT", row, "TOPLEFT", 30, -6 }, point(row.Name))
    end
    F.results[2] = listing(LONG)
    F.results[3] = listing("Chill keys")
    local row = F.row(2)
    row.resultID = 3
    F.update(row)
    assert.equals(0, row.Name.width)
    assert.equals(text.width("Chill keys", 12), row.Name:GetWidth())
    assert.equals(row.Name:GetStringWidth(), row.Name:GetUnboundedStringWidth())
  end)

  it("RK4 an update without a result returns before anything", function()
    F.load()
    F.results[1] = listing("Chill keys")
    local row = F.row(1)
    row.Name:SetWidth(99)
    for _, id in ipairs({ 2, false, secret.new("number") }) do
      row.resultID = id
      F.update(row)
      assert.equals("Chill keys", row.Name:GetText())
      assert.equals(99, row.Name.width)
    end
  end)

  it("RK5 OnEnter owns GameTooltip and calls the tooltip function by name; an update under the cursor calls it again", function()
    F.load()
    F.results[7] = listing("Chill keys")
    local row = F.row(7)
    local seen = {}
    addon.assign(env, "LFGListUtil_SetSearchEntryTooltip", function(tip, id) seen[#seen + 1] = { tip, id } end)
    fake.hover(row)
    assert.same({ { env.GameTooltip, 7 } }, seen)
    assert.equals(row, env.GameTooltip:GetOwner())
    assert.equals("ANCHOR_RIGHT", env.GameTooltip.anchor)
    assert.same({ 25, 0 }, env.GameTooltip.offset)
    F.update(row)
    assert.equals(2, #seen)
    env.GameTooltip:Show()
    fake.hover(nil)
    assert.is_false(env.GameTooltip:IsShown())
  end)

  it("RK6 the search tooltip: Blizzard's lines, the leader named and no member, then Show", function()
    F.load()
    F.results[1] = listing("Chill keys", { comment = "no leavers" })
    F.results[2] = listing("Quiet keys")
    F.results[2].leaderName = nil
    local row = F.row(1)
    local shows = {}
    local show = env.GameTooltip.Show
    env.GameTooltip.Show = function(self) shows[#shows + 1] = #self.lines; return show(self) end
    fake.hover(row)
    local lines = {}
    for i, l in ipairs(env.GameTooltip.lines) do lines[i] = l[1] end
    assert.same({ "Chill keys", "Ara-Kara, City of Echoes", "no leavers", " ", "Thrallica-Silvermoon", " ",
      "Members: 2 (0/0/2)" }, lines)
    assert.is_true(env.GameTooltip.lines[1].wrap and env.GameTooltip.lines[3].wrap)
    assert.same({ 7 }, shows)
    fake.hover(F.row(2))
    assert.equals(5, #env.GameTooltip.lines) -- no comment, no leader
  end)

  it("RK7 the applicant member row: 250 x 20, the icons at 7, the role icons at 104, the name up to x 95", function()
    F.load()
    F.applicants[3] = { members = { { name = "Jaina-Silvermoon", class = "MAGE" } } }
    local button = F.applicant(3)
    local m = button.Members[1]
    assert.same({ 309, 20 }, { button:GetSize() })
    assert.same({ 250, 20 }, { m:GetSize() })
    assert.same({ "TOPLEFT", button, "TOPLEFT", 0, -3 }, point(m))
    assert.same({ 14, 12 }, { m.LeaverIcon:GetSize() })
    assert.same({ "LEFT", m, "LEFT", 7, 0 }, point(m.LeaverIcon))
    assert.same({ 16, 19 }, { m.FriendIcon:GetSize() })
    local left = fake.rect(m)
    assert.is_true(math.abs(fake.rect(m.RoleIcon1) - (left + 104)) < EPS)
    assert.same({ "LEFT", m.RoleIcon1, "RIGHT", 1, 0 }, point(m.RoleIcon2))
    assert.equals("GameFontNormalSmall", m.Name:GetFontObject())
    assert.equals("LEFT", m.Name.justifyH)
    assert.same({ "RIGHT", m, "LEFT", 95, 0 }, point(m.Name, 2))
    local l, _, r = fake.rect(m.Name)
    assert.is_true(math.abs(l - (left + 7)) < EPS and math.abs(r - (left + 95)) < EPS)
    assert.equals(lfg.MEMBER_REGIONS, select("#", m:GetRegions()))
  end)

  it("RK8 each update re-anchors the name after the friend icon, the leaver icon or at x 7, and resets its width", function()
    F.load()
    F.applicants[3] = { members = { { name = "Jaina-Silvermoon" }, { name = "Anduin" } } }
    local button = F.applicant(3)
    local m, second = button.Members[1], button.Members[2]
    assert.same({ "TOPLEFT", m, "BOTTOMLEFT", 0, 0 }, point(second))
    assert.equals("Jaina", m.Name:GetText())
    assert.equals("  Anduin", second.Name:GetText())
    assert.equals(2, second.memberIdx)
    for _, c in ipairs({
      { false, nil, { "LEFT", m, "LEFT", 7, 0 } },
      { true, nil, { "LEFT", m.LeaverIcon, "RIGHT", 0, 0 } },
      { false, "friend", { "LEFT", m.FriendIcon, "RIGHT", 0, 0 }, { "LEFT", m, "LEFT", 7, 0 } },
      { true, "guild", { "LEFT", m.FriendIcon, "RIGHT", 0, 0 }, { "LEFT", m.LeaverIcon, "RIGHT", 0, 0 } },
    }) do
      F.applicants[3].members[1].isLeaver, F.applicants[3].members[1].relationship = c[1], c[2]
      m.Name:SetWidth(40)
      F.updateApplicant(button)
      assert.equals(0, m.Name.width)
      assert.equals(c[1], m.LeaverIcon:IsShown())
      assert.equals(c[2] ~= nil, m.FriendIcon:IsShown())
      assert.same(c[3], point(m.Name))
      if c[4] then assert.same(c[4], point(m.FriendIcon)) end
    end
    F.applicants[3].members[1].name = nil
    F.updateApplicant(button)
    assert.equals("", m.Name:GetText())
  end)

  it("RK9 the member's OnEnter, bound at creation, fills and shows GameTooltip; the update and the role icons call it by name", function()
    F.load()
    F.applicants[3] = { comment = "LF healer spot", members = { { name = "Jaina-Silvermoon", level = 80, itemLevel = 640 } } }
    local m = F.applicant(3).Members[1]
    fake.hover(m)
    local tip = env.GameTooltip
    assert.equals(m, tip:GetOwner())
    assert.equals("ANCHOR_NONE", tip.anchor)
    assert.same({ "BOTTOMLEFT", m, "TOPLEFT", 105, 0 }, point(tip))
    local lines = {}
    for i, l in ipairs(tip.lines) do lines[i] = l[1] end
    assert.same({ "Jaina-Silvermoon", "Level 80", "Item Level 640", " ", "LF healer spot" }, lines)
    assert.is_true(tip:IsShown())
    fake.hover(nil)
    assert.is_false(tip:IsShown())
    local seen = {}
    addon.assign(env, "LFGListApplicantMember_OnEnter", function(member) seen[#seen + 1] = member end)
    fake.hover(m)
    assert.same({}, seen) -- the script is the function bound at creation, not the global
    F.updateApplicant(m:GetParent())
    fake.hover(m.RoleIcon2)
    assert.same({ m, m }, seen)
    F.entry = false
    tip:Hide()
    fake.hover(nil)
    fake.hover(m)
    assert.is_false(tip:IsShown())
  end)

  it("RK10 C_LFGList: the addon's reads are counted, Blizzard's are not; copies; nil for a missing one; a secret argument raises", function()
    F.load()
    F.results[1] = listing("Chill keys")
    F.applicants[3] = { members = { { name = "Jaina-Silvermoon", class = "MAGE", isLeaver = true, relationship = "friend" } } }
    fake.hover(F.row(1))
    F.applicant(3)
    assert.equals(0, F.calls)
    local a, b = env.C_LFGList.GetSearchResultInfo(1), env.C_LFGList.GetSearchResultInfo(1)
    assert.is_false(rawequal(a, b))
    assert.same({ "Chill keys", "Thrallica-Silvermoon", 2 }, { a.name, a.leaderName, a.numMembers })
    assert.is_nil(env.C_LFGList.GetSearchResultPlayerInfo(1, 2).name)
    local all = { env.C_LFGList.GetApplicantMemberInfo(3, 1) }
    assert.equals(17, #all)
    assert.same({ "Jaina-Silvermoon", "MAGE", "friend", true }, { all[1], all[2], all[11], all[17] })
    assert.is_nil(env.C_LFGList.GetApplicantMemberInfo(3, 2))
    assert.is_nil(env.C_LFGList.GetSearchResultInfo(9))
    assert.equals(6, F.calls)
    assert.same({ "GetSearchResultInfo", "GetSearchResultInfo", "GetSearchResultPlayerInfo", "GetApplicantMemberInfo",
      "GetApplicantMemberInfo", "GetSearchResultInfo" }, F.callLog)
    assert.has_error(function() env.C_LFGList.GetApplicantMemberInfo(secret.new("number"), 1) end)
    assert.has_error(function() env.C_LFGList.GetSearchResultInfo(secret.new("number")) end)
    assert.equals(6, F.calls)
  end)

  it("RK11 GetMouseFoci lists the frame under the cursor, a new list each call", function()
    assert.same({}, env.GetMouseFoci())
    local f = fake.newFrame("Button", nil, env.UIParent)
    fake.hover(f)
    local one, two = env.GetMouseFoci(), env.GetMouseFoci()
    assert.same({ f }, one)
    assert.is_false(rawequal(one, two))
  end)

  it("RK15 GetMouseFoci lists every frame under the cursor, the topmost first; hover(nil) clears them", function()
    local f = fake.newFrame("Button", nil, env.UIParent)
    local over, under = fake.newFrame("Frame", nil, env.UIParent), fake.newFrame("Frame", nil, env.UIParent)
    fake.hover(f, { over, under })
    assert.same({ over, under, f }, env.GetMouseFoci())
    assert.is_true(rawequal(f, fake.mouseFocus)) -- only f got the cursor's OnEnter
    fake.hover(f)
    assert.same({ f }, env.GetMouseFoci())
    fake.hover(f, { over })
    fake.hover(nil)
    assert.same({}, env.GetMouseFoci())
  end)

  it("RK12 Blizzard's member update walks the whole GetMouseFoci list: the member anywhere in it gets its OnEnter, once", function()
    F.load()
    F.applicants[3] = { members = { { name = "Jaina-Silvermoon" } } }
    local button = F.applicant(3)
    local m = button.Members[1]
    local over = fake.newFrame("Frame", nil, env.UIParent)
    local enters = 0
    env.LFGListApplicantMember_OnEnter = function() enters = enters + 1 end
    fake.hover(m, { over })
    enters = 0
    F.updateApplicant(button)
    assert.equals(1, enters)
    fake.hover(m)
    enters = 0
    F.updateApplicant(button)
    assert.equals(1, enters)
    fake.hover(over)
    enters = 0
    F.updateApplicant(button)
    assert.equals(0, enters) -- the member is not under the cursor
    fake.hover(m, { m.FriendIcon })
    F.updateApplicant(button)
    assert.equals(0, enters) -- the friend icon is listed first: the walk ends there (:2144-2146)
  end)

  it("RK13 Blizzard's row update walks the whole GetMouseFoci list: the row anywhere in it gets its OnEnter, once", function()
    F.load()
    F.results[1] = listing("Chill keys")
    local row = F.row(1)
    local over = fake.newFrame("Frame", nil, env.UIParent)
    local enters = 0
    env.LFGListSearchEntry_OnEnter = function() enters = enters + 1 end
    fake.hover(row, { over })
    enters = 0
    F.update(row)
    assert.equals(1, enters)
    fake.hover(over)
    enters = 0
    F.update(row)
    assert.equals(0, enters)
    fake.hover(row, { row.VoiceChat })
    F.update(row)
    assert.equals(0, enters) -- the voice icon is listed first: the walk ends there (:3470-3472)
  end)

  it("RK14 Blizzard's updates read the cursor through the client's own function, not the one a test or an addon replaced", function()
    F.load()
    F.applicants[3] = { members = { { name = "Jaina-Silvermoon" } } }
    local button = F.applicant(3)
    local m = button.Members[1]
    fake.hover(m)
    local enters = 0
    env.LFGListApplicantMember_OnEnter = function() enters = enters + 1 end
    addon.assign(env, "GetMouseFoci", function() return {} end)
    F.updateApplicant(button)
    assert.equals(1, enters)
  end)

  -- TASK-033: the two right-click menus (LFGList.lua:3496-3534, 2204-2233; Menu.lua:2622-2660).
  local function callback(log)
    return env.Menu and function(owner, root, contextData)
      log[#log + 1] = { owner = owner, root = root, contextData = contextData, tag = root:GetTag(), n = #root.elements }
    end
  end

  it("RK16 the search row's menu: tag MENU_LFG_FRAME_SEARCH_ENTRY, no contextData, the row as owner, Blizzard's four entries first", function()
    F.load()
    F.results[1] = listing("Chill keys")
    local row = F.row(1)
    local log = {}
    env.Menu.ModifyMenu("MENU_LFG_FRAME_SEARCH_ENTRY", callback(log))
    local root = F.searchMenu(row)
    assert.equals(1, #log)
    assert.is_true(rawequal(row, log[1].owner))
    assert.is_true(rawequal(root, log[1].root))
    assert.is_nil(log[1].contextData)
    assert.equals("MENU_LFG_FRAME_SEARCH_ENTRY", log[1].tag)
    assert.equals(4, log[1].n) -- the callbacks run after Blizzard's generator
    assert.same({ "title", "button", "button", "button" }, { root.elements[1].kind, root.elements[2].kind,
      root.elements[3].kind, root.elements[4].kind })
    assert.equals("Chill keys", root.elements[1].text)
    assert.is_true(root.elements[2]:IsEnabled())
    assert.equals(1, row.resultID)
    assert.equals(0, F.calls) -- Blizzard's own reads are not the addon's
  end)

  it("RK17 no leaderName (before sign-up): Whisper disabled with the sign-up tooltip unless applied or invited; member names may be nil or secret", function()
    F.load()
    F.results[1] = listing("Chill keys", { leaderName = false })
    F.results[1].leaderName = nil
    local root = F.searchMenu(F.row(1))
    assert.is_false(root.elements[2]:IsEnabled())
    assert.is_function(root.elements[2].onEnter)
    F.results[2] = listing("Chill keys", { appStatus = "applied" })
    F.results[2].leaderName = nil
    root = F.searchMenu(F.row(2))
    assert.is_false(root.elements[2]:IsEnabled())
    assert.is_nil(root.elements[2].onEnter)
    local s = secret.new("string")
    F.results[1].members[2].name = s
    assert.is_nil(env.C_LFGList.GetSearchResultInfo(1).leaderName)
    assert.is_true(rawequal(s, env.C_LFGList.GetSearchResultPlayerInfo(1, 2).name))
    local n = secret.new("number")
    F.results[1].numMembers = n
    assert.is_true(rawequal(n, env.C_LFGList.GetSearchResultInfo(1).numMembers))
  end)

  it("RK18 the applicant's menu: tag MENU_LFG_FRAME_MEMBER_APPLY, no contextData, the member as owner, its parent's applicantID and its memberIdx", function()
    F.load()
    F.applicants[3] = { members = { { name = "Jaina-Silvermoon" }, {} } }
    local button = F.applicant(3)
    local log = {}
    env.Menu.ModifyMenu("MENU_LFG_FRAME_MEMBER_APPLY", callback(log))
    local root = F.applicantMenu(button.Members[1])
    assert.is_true(rawequal(button.Members[1], log[1].owner))
    assert.is_nil(log[1].contextData)
    assert.equals(4, log[1].n)
    assert.equals(3, button.Members[1]:GetParent().applicantID)
    assert.equals(1, button.Members[1].memberIdx)
    assert.equals("Jaina-Silvermoon", root.elements[1].text)
    assert.is_true(root.elements[2]:IsEnabled())
    root = F.applicantMenu(button.Members[2])
    assert.equals("", root.elements[1].text)
    assert.is_false(root.elements[2]:IsEnabled())
    assert.is_true(root.elements[3]:IsEnabled())
    assert.is_false(root.elements[4]:IsEnabled())
    assert.equals(0, F.calls)
  end)
end)
