-- The guild and community member list fake (TASK-037, DR-010; spec/helpers/communities.lua): each
-- fact it models behaves as the Blizzard lines it cites (CommunitiesMemberList.lua = L, .xml = X,
-- the same on Forever and live). No Player Codex file is loaded.
local addon = require("spec.helpers.addon")
local communities = require("spec.helpers.communities")
local secret = require("spec.helpers.secret")
local ui = require("spec.helpers.ui")

local EPS = 1e-6
local LONG = "Raid leader on Tuesdays and Thursdays, officer alt" -- wider than Note's 93

local function member(name, extra)
  local m = { name = name, classID = 1, race = 2, level = 60, presence = communities.PRESENCE.Online, zone = "Orgrimmar",
    guildRank = "Member" }
  for k, v in pairs(extra or {}) do m[k] = v end
  return m
end

local function point(r, i) local p, rel, rp, x, y = r:GetPoint(i or 1); return { p, rel, rp, x, y } end

for _, client in ipairs({ "forever", "retail" }) do
  describe("the member list fake on " .. client, function()
    local env, fake, C
    before_each(function()
      local _
      _, env, fake = ui.load({ client = client, files = {}, strict_safe = false })
      C = communities.install(fake, env)
    end)
    local function left(w) return (fake.rect(w)) end
    local function right(w) return (select(3, fake.rect(w))) end
    local function middle(w) local _, b, _, t = fake.rect(w); return (b + t) / 2 end
    local function near(a, b) return math.abs(a - b) < EPS end
    local function texts() local out = {}; for i, l in ipairs(fake.tooltip.lines) do out[i] = l[1] end; return out end

    it("GK1 no CommunitiesFrame before it loads (TOC: no LoadOnDemand line; CommunitiesFrame.lua:343-350), then a hidden client global and one ADDON_LOADED", function()
      assert.is_nil(env.CommunitiesFrame)
      local seen = {}
      local f = fake.newFrame("Frame", nil, env.UIParent)
      f:RegisterEvent("ADDON_LOADED")
      f.scripts.OnEvent = function(_, _, name) seen[#seen + 1] = name end
      C.load()
      assert.is_true(rawequal(C.frame, env.CommunitiesFrame))
      assert.same({}, addon.writes(env))
      assert.is_false(env.CommunitiesFrame:IsShown())
      assert.same({ "Blizzard_Communities" }, seen)
      assert.is_true(rawequal(env.CommunitiesFrame.MemberList.ScrollBox, C.box))
      local l, b, r, t = fake.rect(C.frame)
      assert.same({ 814, 426 }, { r - l, t - b })
    end)

    it("GK1 noFrame, noMemberList and noScrollBox each leave out what they name", function()
      C.load({ noFrame = true })
      assert.is_nil(env.CommunitiesFrame)
      C = communities.install(fake, env)
      C.load({ noMemberList = true })
      assert.is_nil(env.CommunitiesFrame.MemberList)
      C = communities.install(fake, env)
      C.load({ noScrollBox = true })
      assert.is_table(env.CommunitiesFrame.MemberList)
      assert.is_nil(env.CommunitiesFrame.MemberList.ScrollBox)
    end)

    it("GK2 the compact view (CommunitiesFrame.xml:467-472, L:1344-1354, :1427-1428): 139 wide at the frame's right, no class icon, the name frame 130 wide at LEFT 4", function()
      C.load()
      C.members = { member("Thrallica") }
      C.open("chat")
      local fl, _, fr = fake.rect(C.frame)
      local ll, _, lr = fake.rect(C.list)
      assert.is_true(near(ll, fr - 165) and near(lr, fr - 26), ("%s %s %s"):format(fl, ll, lr))
      local row = C.row(1)
      assert.is_false(row.Class:IsShown())
      assert.same({ "LEFT", row, "LEFT", 4, 0 }, point(row.NameFrame))
      assert.equals(130, row.NameFrame:GetWidth())
      assert.is_true(near(left(row.NameFrame) - left(row), 4))
    end)

    it("GK3 the roster view (X:188-217, L:1283-1290, :1424-1426): Level, the class icon 52 in, the name frame 18 past it and 95 wide, the columns after it, all level", function()
      C.load()
      C.members = { member("Thrallica") }
      C.open("roster")
      local row = C.row(1)
      assert.same({ "LEFT", row, "LEFT", 4, 0 }, point(row.Level))
      assert.equals(40, row.Level:GetWidth())
      assert.is_true(row.Class:IsShown())
      assert.same({ 16, 16 }, { row.Class:GetWidth(), row.Class:GetHeight() })
      assert.is_true(near(left(row.Class) - left(row), 52))
      assert.same({ "LEFT", row.Class, "RIGHT", 18, 0 }, point(row.NameFrame))
      assert.equals(95, row.NameFrame:GetWidth())
      assert.is_true(near(left(row.NameFrame) - right(row.Class), 18))
      assert.same({ "LEFT", row.NameFrame, "RIGHT", 8, 0 }, point(row.Zone))
      assert.same({ "LEFT", row.Zone, "RIGHT", 7, 0 }, point(row.Rank))
      assert.equals(75, row.Rank:GetWidth())
      assert.same({ "LEFT", row.Rank, "RIGHT", 8, 0 }, point(row.Note))
      assert.is_true(near(middle(row.Class), middle(row)) and near(middle(row.NameFrame), middle(row)))
    end)

    it("GK4 roster rows without a class icon (L:1268-1290, :1114-1129): an unknown class, a Battle.net club, the invitation header: the name frame at LEFT 4, 140 wide", function()
      C.load()
      C.members = { member("Thrallica", { classID = 99 }) }
      C.invitations = { { invitee = member("Garrosh") } }
      C.open("roster")
      local rows = C.rows()
      assert.equals(3, #rows)
      assert.equals(1, rows[2]:GetElementData().invitationHeaderCount)
      for i = 1, 2 do
        assert.is_false(rows[i].Class:IsShown())
        assert.same({ "LEFT", rows[i], "LEFT", 4, 0 }, point(rows[i].NameFrame))
        assert.equals(140, rows[i].NameFrame:GetWidth())
      end
      assert.is_true(rows[3].Class:IsShown()) -- the invitee shows a class icon
      C.clubType = communities.CLUB.BattleNet
      C.members = { member("Thrallica") }
      C.invitations = {}
      C.open("roster")
      local row = C.row(1)
      assert.is_false(row.Class:IsShown() or row.Level:IsShown() or row.Zone:IsShown())
      assert.same({ "LEFT", row.NameFrame, "RIGHT", 10, 0 }, point(row.Rank))
      assert.same({ "LEFT", row, "LEFT", 4, 0 }, point(row.NameFrame))
      assert.equals(140, row.NameFrame:GetWidth())
    end)

    it("GK5 presence (L:1004-1046, :1395-1402): Away and Busy at LEFT 0, OnlineMobile at -2, Online and Offline hidden; the name after a shown icon", function()
      C.load()
      local P = communities.PRESENCE
      C.members = { member("A", { presence = P.Away }), member("B", { presence = P.Busy }),
        member("C", { presence = P.OnlineMobile }), member("D", { presence = P.Online }), member("E", { presence = P.Offline }) }
      C.open("roster")
      for i, x in ipairs({ 0, 0, -2 }) do
        local nf = C.row(i).NameFrame
        assert.is_true(nf.PresenceIcon:IsShown())
        assert.same({ "LEFT", nf, "LEFT", x, 0 }, point(nf.PresenceIcon))
        assert.same({ "LEFT", nf.PresenceIcon, "RIGHT", 0, 0 }, point(nf.Name))
      end
      for i = 4, 5 do
        local nf = C.row(i).NameFrame
        assert.is_false(nf.PresenceIcon:IsShown())
        assert.same({ "LEFT", nf, "LEFT", 0, 0 }, point(nf.Name))
      end
      for _, m in ipairs(C.members) do m.presence = P.Online end
      C.update() -- the mobile member's row is reused: its hidden icon is back at LEFT 0
      for _, row in ipairs(C.rows()) do
        assert.is_false(row.NameFrame.PresenceIcon:IsShown())
        assert.same({ "LEFT", row.NameFrame, "LEFT", 0, 0 }, point(row.NameFrame.PresenceIcon))
      end
    end)

    it("GK6 elements (L:309-339): { memberInfo } in order, invitations in the roster view only; pooled rows; a mode change re-initializes every shown row", function()
      C.load()
      C.members = { member("A"), member("B") }
      C.invitations = { { invitee = member("I") } }
      C.open("chat")
      assert.equals(2, #C.rows())
      for i, row in ipairs(C.rows()) do assert.is_true(rawequal(C.members[i], row:GetElementData().memberInfo)) end
      C.mode("roster")
      local rows = C.rows()
      assert.equals(4, #rows)
      assert.is_true(rawequal(C.invitations[1], rows[4]:GetElementData().invitationInfo))
      C.members = {}
      for i = 1, 30 do C.members[i] = member("Member" .. i) end
      C.invitations = {}
      C.update()
      assert.equals(16, #C.rows())
      local frames = {}
      for _, row in ipairs(C.rows()) do frames[row] = true end
      C.scroll(1)
      local reused = 0
      for _, row in ipairs(C.rows()) do if frames[row] then reused = reused + 1 end end
      assert.is_true(reused > 0)
      local n = 0
      local view = C.box.view
      local init = view.initializer
      view.initializer = function(...) n = n + 1; return init(...) end
      C.mode("chat")
      assert.equals(#C.rows(), n)
      assert.is_false(C.rows()[1].Class:IsShown())
    end)

    it("GK7 OnEnter (L:1169-1225): a roster row whose texts fit shows nothing; a cut one owns GameTooltip with Blizzard's lines; compact always; OnLeave hides", function()
      C.load()
      C.members = { member("Thrallica"), member("Garrosh", { memberNote = LONG }) }
      C.invitations = { { invitee = member("I") } }
      C.open("roster")
      local fit = C.row(1)
      for _, fs in ipairs({ fit.NameFrame.Name, fit.Rank, fit.Note, fit.Zone }) do assert.is_false(fs:IsTruncated()) end
      fake.hover(fit)
      assert.is_false(fake.tooltip:IsShown())
      local cut = C.row(2)
      assert.is_true(cut.Note:IsTruncated())
      fake.hover(cut)
      assert.is_true(fake.tooltip:IsShown() and fake.tooltip:IsOwned(cut))
      assert.is_nil(fake.tooltip.anchor)
      assert.same({ "Garrosh", "Member", "Level 60 Orc Warrior", "Orgrimmar", "Note: " .. LONG }, texts())
      fake.hover(nil)
      assert.is_false(fake.tooltip:IsShown())
      fake.hover(C.rows()[3]) -- the invitation header
      assert.is_false(fake.tooltip:IsShown())
      C.mode("chat")
      fake.hover(C.row(1))
      assert.is_true(fake.tooltip:IsShown() and fake.tooltip:IsOwned(C.row(1)))
      assert.equals("Thrallica", texts()[1])
    end)

    it("GK8 chat-messaging lockdown (ClubDocumentation.lua:433-437, 611-615): member data turns secret; rows keep it until the next refresh", function()
      C.load()
      local m = member("Thrallica")
      C.members = { m }
      C.open("roster")
      local chat = env.Enum.AddOnRestrictionType.Chat
      fake.changeRestriction(chat, true)
      C.update()
      local data = C.rows()[1]:GetElementData().memberInfo
      assert.is_true(secret.is(data.name) and secret.is(data.zone) and secret.is(data.guildRank))
      assert.is_true(secret.is(C.rows()[1].NameFrame.Name:GetText()))
      fake.changeRestriction(chat, false)
      C.scroll(0)
      assert.is_true(secret.is(C.rows()[1]:GetElementData().memberInfo.name))
      C.update()
      assert.equals("Thrallica", C.rows()[1].NameFrame.Name:GetText())
      assert.is_false(secret.is(m.name)) -- the member list itself is untouched
    end)

    it("GK9 C_CreatureInfo (CreatureInfoDocumentation.lua): className, classFile and classID, nil for an unknown id, a secret id raises", function()
      C.load()
      assert.same({ className = "Warrior", classFile = "WARRIOR", classID = 1 }, env.C_CreatureInfo.GetClassInfo(1))
      assert.equals("DEATHKNIGHT", env.C_CreatureInfo.GetClassInfo(6).classFile)
      assert.is_nil(env.C_CreatureInfo.GetClassInfo(99))
      assert.equals("Orc", env.C_CreatureInfo.GetRaceInfo(2).raceName)
      assert.is_false(pcall(env.C_CreatureInfo.GetClassInfo, secret.new("number")))
    end)

    it("GK10 C_CreatureInfo arguments (CreatureInfoDocumentation.lua:17, :108): the id is a number, Nilable = false, so a string, a table, a boolean or nothing raises", function()
      C.load()
      for _, bad in ipairs({ "1", "warrior", {}, true }) do
        assert.is_false(pcall(env.C_CreatureInfo.GetClassInfo, bad))
        assert.is_false(pcall(env.C_CreatureInfo.GetRaceInfo, bad))
      end
      assert.is_false(pcall(env.C_CreatureInfo.GetClassInfo))
      assert.is_false(pcall(env.C_CreatureInfo.GetRaceInfo))
    end)
  end)
end
