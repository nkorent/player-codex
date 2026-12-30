-- Group (Integrations/Group.lua, TASK-051; design 2026-12-08-rate-after-group): the party read on
-- the client's group events and handed to GroupWatch, and the post-hook on the game's kick
-- (C_PartyInfo.UninviteUnit, DR-014 amended for 1.2.0). On both clients: Forever names are
-- "First Surname", Retail's "Name-Realm" (the player's realm Argent Dawn when none is given).
-- Blizzard reads the party as "party"..i (LFGFrame.lua:317-318), the group's kind with
-- IsInRaid / IsInGroup (Blizzard_RaidUI.lua:282, LFGFrame.lua:294) and a battleground's or an
-- arena's by IsInInstance's second result.
local ui = require("spec.helpers.ui")
local secret = require("spec.helpers.secret")
local contained = require("spec.helpers.contained")
local alloc = require("spec.helpers.alloc")

local CLIENTS = { "forever", "retail" }

local function people(c)
  local forever = c == "forever"
  return {
    thrall = { guid = "Player-1-00000001", name = "Thrall", second = forever and "Doomhammer" or nil, player = true,
      class = { "Shaman", "SHAMAN", 7 }, race = { "Orc", "Orc", 2 }, level = 60, guild = { "Horde Elite", "Officer", 1 } },
    jaina = { guid = "Player-1-00000002", name = "Jaina", second = forever and "Proudmoore" or "Stormrage", player = true,
      class = { "Mage", "MAGE", 8 }, level = 58 },
  }
end
local KEY = {
  forever = { thrall = "thrall doomhammer", jaina = "jaina proudmoore" },
  retail = { thrall = "thrall-argentdawn", jaina = "jaina-stormrage" },
}
local DISPLAY = { forever = "Thrall Doomhammer", retail = "Thrall-ArgentDawn" }
local KICK_NAME = { forever = "Thrall Doomhammer", retail = "Thrall" } -- GetFullPlayerName (UnitPopupUtils.lua:121-135)

for _, c in ipairs(CLIENTS) do
  describe("Group (" .. c .. ")", function()
    local ns, env, fake, clock, announced
    local P = people(c)

    local function boot(settings, opts)
      opts = opts or {}
      clock = 1000
      local s = { introSeen = true, newsSeen = "9.9.9" }
      for k, v in pairs(settings or {}) do s[k] = v end
      ns, env, fake = ui.load({ client = c, login = opts.login, globals = { time = function() return clock end },
        db = { version = 2, client = c, notes = opts.notes or {}, settings = s } })
      announced = {}
      ns.Group.Announce(function(entry) announced[#announced + 1] = entry end)
      -- the world entered (as after a /reload): Group reads from then on
      if opts.login ~= false and not opts.noWorld then fake.fire("PLAYER_ENTERING_WORLD", false, true) end
    end
    -- The party: kind ("party", "raid" or nil) and its members in token order, then the event.
    local function group(at, kind, members, event)
      clock = at
      fake.group = { kind = kind, units = {} }
      for k in pairs(fake.units) do
        if k:match("^party%d$") then fake.units[k] = nil end
      end
      for i, who in ipairs(members or {}) do
        local token = "party" .. i
        fake.units[token] = who
        fake.group.units[i] = token
      end
      fake.fire(event or (kind and "GROUP_ROSTER_UPDATE" or "GROUP_LEFT"))
    end
    local function keys()
      local out = {}
      for i, e in ipairs(announced) do out[i] = e.key end
      return out
    end
    -- The keys of the one party record announced.
    local function members()
      assert.equals(1, #announced)
      local out = {}
      for i, e in ipairs(announced[1].members) do out[i] = e.key end
      return out
    end

    before_each(function() boot() end)

    describe("RG-events", function()
      it("listens to the roster, leaving the group and entering the world from login", function()
        local frames = fake.findAll(function(f) return f.kind == "Frame" and f:IsEventRegistered("GROUP_ROSTER_UPDATE") end)
        assert.equals(1, #frames)
        assert.is_true(frames[1]:IsEventRegistered("GROUP_LEFT"))
        assert.is_true(frames[1]:IsEventRegistered("PLAYER_ENTERING_WORLD"))
      end)

      it("registers nothing before login", function()
        boot(nil, { login = false })
        local frames = fake.findAll(function(f) return f.kind == "Frame" and f:IsEventRegistered("GROUP_ROSTER_UPDATE") end)
        assert.equals(0, #frames)
      end)
    end)

    describe("RG-roster", function()
      it("hands the party, keyed and with each member's details, to GroupWatch", function()
        group(1000, "party", { P.thrall, P.jaina })
        group(1300, "party", { P.jaina })
        assert.same({ { key = KEY[c].thrall, name = DISPLAY[c], class = "SHAMAN", race = "Orc", level = 60,
          guild = "Horde Elite", at = 1300 } }, announced)
      end)

      it("announces nobody gone within 5 minutes", function()
        group(1000, "party", { P.thrall, P.jaina })
        group(1299, "party", { P.jaina })
        assert.same({}, announced)
      end)

      -- 1.3.1 (TASK-054): the group ending for you announces one record for the party.
      it("ends the group on GROUP_LEFT: one party record with every member, by name", function()
        group(1000, "party", { P.thrall, P.jaina })
        group(1400, nil, {})
        assert.equals(1, #announced)
        assert.equals(1, announced[1].party)
        assert.same({ KEY[c].jaina, KEY[c].thrall }, members())
        assert.equals(DISPLAY[c], announced[1].members[2].name)
        assert.same(announced[1].members, ns.GroupWatch.Party(1))
      end)

      it("leaves out details it cannot read", function()
        local t = people(c).thrall
        t.class, t.guild = { "Shaman", secret.new("string"), 7 }, { secret.new("string"), "Officer", 1 }
        group(1000, "party", { t })
        group(1300, "party", {})
        assert.is_nil(announced[1].class)
        assert.is_nil(announced[1].guild)
        assert.equals("Orc", announced[1].race)
      end)
    end)

    -- 1.3.1 (TASK-054): a player the codex has, when they leave, gets no line.
    describe("RG-known", function()
      it("announces no one with a note, and the others as before", function()
        boot(nil, { notes = { [KEY[c].thrall] = { name = DISPLAY[c], status = "positive", comment = "",
          created = 1, updated = 1 } } })
        group(1000, "party", { P.thrall, P.jaina })
        group(1300, "party", {})
        assert.same({ KEY[c].jaina }, keys())
      end)

      it("announces the party you leave when one member has no note, with every member", function()
        boot(nil, { notes = { [KEY[c].thrall] = { name = DISPLAY[c], status = "positive", comment = "",
          created = 1, updated = 1 } } })
        group(1000, "party", { P.thrall, P.jaina })
        group(1300, nil, {})
        assert.same({ KEY[c].jaina, KEY[c].thrall }, members())
      end)

      it("asks the store when they leave: a note saved in the party silences the line", function()
        group(1000, "party", { P.thrall })
        ns.Store.Save(KEY[c].thrall, { status = "negative" })
        group(1300, nil, {})
        assert.same({}, announced)
      end)
    end)

    describe("RG-kind", function()
      it("never counts a raid", function()
        group(1000, "party", { P.thrall })
        group(1100, "raid", { P.thrall })
        group(1400, "raid", {})
        assert.same({}, announced)
      end)

      for _, instance in ipairs({ "pvp", "arena" }) do
        it("never counts a group in a " .. instance .. " instance", function()
          fake.instanceType = instance
          group(1000, "party", { P.thrall })
          group(1400, "party", {})
          assert.same({}, announced)
        end)
      end

      it("reads nothing, without an error, when IsInInstance raises", function()
        group(1000, "party", { P.thrall })
        env.IsInInstance = function() error("boom") end
        group(1400, "party", {})
        assert.same({}, announced)
        assert.same({}, ns.Guard.Errors())
      end)

      it("counts a party in a dungeon", function()
        fake.instanceType = "party"
        group(1000, "party", { P.thrall })
        group(1400, "party", {})
        assert.same({ KEY[c].thrall }, keys())
      end)
    end)

    describe("RG-secret", function()
      it("reads no unit after a secret name and keeps the last roster", function()
        group(1000, "party", { P.thrall, P.jaina })
        local hidden = people(c).thrall
        hidden.name = secret.new("string")
        local before = #fake.apiCalls
        group(1100, "party", { hidden, P.jaina })
        for i = before + 1, #fake.apiCalls do
          assert.are_not.equal("party2", fake.apiCalls[i][2])
        end
        assert.same({}, announced)
        -- readable again without Jaina, last seen at 1000: under 5 minutes, no line
        group(1500, "party", { P.thrall })
        assert.same({}, announced)
      end)

      -- 1.5.2 (TASK-060): the unreadable read reached GroupWatch as an empty party, so after 5 minutes
      -- together every member got a line though no one had left.
      it("takes no one for gone at a secret read after 5 minutes together", function()
        group(1000, "party", { P.thrall, P.jaina })
        local hidden = people(c).thrall
        hidden.name = secret.new("string")
        group(1400, "party", { hidden, P.jaina })
        assert.same({}, announced)
        group(1410, "party", { P.thrall, P.jaina })
        assert.same({}, announced)
      end)
    end)

    -- 1.5.2 (TASK-060): a party member whose name the client has not got yet reads UNKNOWNOBJECT
    -- (after joining, or when a layer change reloads the units): the names count as unreadable,
    -- so no one is taken for gone and "Unknown" is never a member.
    describe("RG-unknown", function()
      local function unknown(who)
        local u = people(c)[who]
        u.name, u.second = "Unknown", nil
        return u
      end

      it("does not take a member shown as Unknown for a moment for one who left", function()
        group(1000, "party", { P.thrall, P.jaina })
        group(1400, "party", { unknown("thrall"), P.jaina }) -- a layer change: Thrall's name not back yet
        assert.same({}, announced)
        group(1410, "party", { P.thrall, P.jaina })
        assert.same({}, announced)
        group(1500, "party", { P.jaina }) -- now he leaves: together since 1000
        assert.same({ KEY[c].thrall }, keys())
      end)

      it("never tracks Unknown as a member: a newcomer is counted from their name", function()
        group(1000, "party", { unknown("thrall") })
        group(1100, "party", { unknown("thrall"), unknown("jaina") })
        assert.same({}, ns.Store.Setting("rateWatch").members)
        group(1350, "party", { P.thrall, P.jaina }) -- the names arrive
        group(1400, "party", { P.jaina }) -- Thrall gone within 5 minutes of his name
        assert.same({}, announced)
      end)

      it("ends the group as usual while a name is Unknown, with the members last seen", function()
        group(1000, "party", { P.thrall })
        group(1290, "party", { unknown("thrall") })
        group(1600, nil, {})
        assert.same({}, announced) -- last seen at 1000: under 5 minutes together
      end)
    end)

    describe("RG-kick", function()
      -- 1.5.2 (TASK-060; the owner, 2026-12-30, after a layer swap: "dodaj tih 5 min"): a kick counts in
      -- an instance only (a dungeon's kick vote); in the open world the 5 minutes together decide.
      before_each(function() fake.instanceType = "party" end)

      it("counts a kick from the game's menu, the original still running first", function()
        group(1000, "party", { P.thrall })
        clock = 1010
        env.C_PartyInfo.UninviteUnit(KICK_NAME[c], nil, true)
        assert.same({ { KICK_NAME[c], nil, true } }, fake.uninvited)
        group(1040, "party", {})
        assert.same({ KEY[c].thrall }, keys())
      end)

      it("counts a kick by a full name with its second part", function()
        group(1000, "party", { P.thrall })
        clock = 1010
        env.C_PartyInfo.UninviteUnit(c == "forever" and "Thrall-Doomhammer" or "Thrall-ArgentDawn")
        group(1040, "party", {})
        assert.same({ KEY[c].thrall }, keys())
      end)

      for _, instance in ipairs({ "scenario", "raid" }) do
        it("counts a kick in a " .. instance .. " instance, the group a party", function()
          fake.instanceType = instance
          group(1000, "party", { P.thrall })
          clock = 1010
          env.C_PartyInfo.UninviteUnit(KICK_NAME[c])
          group(1040, "party", {})
          assert.same({ KEY[c].thrall }, keys())
        end)
      end

      it("does not count a kick in the open world: a layer swap's player gone within 5 minutes gets no line", function()
        fake.instanceType = "none"
        group(1000, "party", { P.thrall, P.jaina })
        clock = 1060
        env.C_PartyInfo.UninviteUnit(KICK_NAME[c])
        assert.equals(1, #fake.uninvited) -- the kick itself still goes through
        group(1070, "party", { P.jaina })
        assert.same({}, announced)
      end)

      it("does not count an open-world kick when the group ends with it", function()
        fake.instanceType = "none"
        group(1000, "party", { P.thrall })
        clock = 1060
        env.C_PartyInfo.UninviteUnit(KICK_NAME[c])
        group(1070, nil, {}) -- a party of two: the kick ends it
        assert.same({}, announced)
      end)

      it("still announces a player kicked in the open world after 5 minutes together", function()
        fake.instanceType = "none"
        group(1000, "party", { P.thrall, P.jaina })
        clock = 1290
        env.C_PartyInfo.UninviteUnit(KICK_NAME[c])
        group(1300, "party", { P.jaina })
        assert.same({ KEY[c].thrall }, keys())
      end)

      it("uses where the kick was made: a kick in the world, then a dungeon, counts nothing", function()
        fake.instanceType = "none"
        group(1000, "party", { P.thrall, P.jaina })
        clock = 1010
        env.C_PartyInfo.UninviteUnit(KICK_NAME[c])
        fake.instanceType = "party"
        group(1040, "party", { P.jaina })
        assert.same({}, announced)
      end)

      it("does not count a kick when where it was made is secret or cannot be read", function()
        group(1000, "party", { P.thrall, P.jaina })
        clock = 1010
        env.IsInInstance = function() return true, secret.new("string") end
        env.C_PartyInfo.UninviteUnit(KICK_NAME[c])
        env.IsInInstance = function() error("boom") end
        env.C_PartyInfo.UninviteUnit(KICK_NAME[c])
        env.IsInInstance = function() return true, "party" end
        group(1040, "party", { P.jaina })
        assert.same({}, announced)
        assert.same({}, ns.Guard.Errors())
      end)

      it("ignores a kick whose name is secret or no string", function()
        group(1000, "party", { P.thrall })
        clock = 1010
        env.C_PartyInfo.UninviteUnit(secret.new("string"))
        env.C_PartyInfo.UninviteUnit(nil)
        group(1040, "party", {})
        assert.same({}, announced)
        assert.same({}, env.errors)
      end)
    end)

    describe("RG-off", function()
      it("does nothing while the setting is off", function()
        boot({ askAfterGroup = false })
        fake.instanceType = "party" -- where a kick counts
        group(1000, "party", { P.thrall })
        clock = 1010
        env.C_PartyInfo.UninviteUnit(KICK_NAME[c])
        group(1400, "party", {})
        assert.same({}, announced)
      end)

      it("forgets everything when turned off, and starts counting when turned on", function()
        group(1000, "party", { P.thrall, P.jaina })
        group(1300, "party", { P.jaina })
        assert.same({ KEY[c].thrall }, keys())
        ns.Store.SetSetting("askAfterGroup", false)
        ns.Group.Refresh()
        assert.same({ { key = KEY[c].thrall } }, ns.GroupWatch.Rows(KEY[c].thrall))
        clock = 1600
        ns.Store.SetSetting("askAfterGroup", true)
        ns.Group.Refresh() -- the party read now: Jaina counted from 1600
        group(1900, "party", {})
        assert.same({ KEY[c].thrall, KEY[c].jaina }, keys())
      end)

      it("does not count a kick made while the setting was off", function()
        boot({ askAfterGroup = false })
        fake.instanceType = "party" -- where a kick counts
        group(1000, "party", { P.thrall })
        clock = 1010
        env.C_PartyInfo.UninviteUnit(KICK_NAME[c])
        clock = 1020
        ns.Store.SetSetting("askAfterGroup", true)
        ns.Group.Refresh()
        group(1040, "party", {})
        assert.same({}, announced)
      end)
    end)

    describe("RG-world", function()
      -- The client can send GROUP_ROSTER_UPDATE at login before PLAYER_ENTERING_WORLD: the saved party
      -- of the last session must not be compared with the new one then.
      it("reads nothing before the world is entered: a login never compares the past session's party", function()
        group(1000, "party", { P.thrall, P.jaina })
        local saved = env.PlayerCodexDB
        ns, env, fake = ui.load({ client = c, globals = { time = function() return clock end }, db = saved })
        announced = {}
        ns.Group.Announce(function(entry) announced[#announced + 1] = entry end)
        clock = 90000
        fake.fire("GROUP_ROSTER_UPDATE") -- at login, before the world; the group is gone
        assert.same({}, announced)
        fake.fire("PLAYER_ENTERING_WORLD", true, false)
        assert.same({}, announced)
      end)

      it("starts reading at the first PLAYER_ENTERING_WORLD", function()
        boot(nil, { noWorld = true })
        fake.group = { kind = "party", units = { "party1" } }
        fake.units.party1 = P.thrall
        clock = 1000
        fake.fire("GROUP_ROSTER_UPDATE") -- before the world: not read
        clock = 1200
        fake.fire("PLAYER_ENTERING_WORLD", false, true) -- read: Thrall counted from 1200
        group(1400, "party", {})
        assert.same({}, announced) -- 200 s together, not 400
      end)
    end)

    describe("RG-npc", function()
      it("never tracks a party member that is no player (a follower or a companion)", function()
        local brann = { guid = "Creature-0-1", name = "Brann", player = false, level = 80 }
        group(1000, "party", { P.thrall, brann })
        group(1400, nil, {})
        assert.same({ KEY[c].thrall }, members())
      end)
    end)

    describe("RG-session", function()
      it("forgets the party of a past session at login, keeps it at a reload", function()
        group(1000, "party", { P.thrall })
        clock = 1400
        fake.fire("PLAYER_ENTERING_WORLD", false, true) -- a /reload, still grouped
        group(1500, "party", {})
        assert.same({ KEY[c].thrall }, keys())

        group(2000, "party", { P.jaina })
        clock = 9000
        fake.group = { kind = nil, units = {} }
        fake.units.party1 = nil
        fake.fire("PLAYER_ENTERING_WORLD", true, false) -- a login: the group ended meanwhile
        group(9100, nil, {})
        assert.same({ KEY[c].thrall }, keys())
      end)
    end)

    -- The owner (2026-12-09): the addon spends as little memory as it can. A roster event comes for
    -- every change in the group: a steady party or a raid reads without making garbage.
    describe("RG-alloc", function()
      local function growth(event)
        local frame = fake.findAll(function(f) return f.kind == "Frame" and f:IsEventRegistered("GROUP_ROSTER_UPDATE") end)[1]
        local onEvent = frame:GetScript("OnEvent")
        fake.recordCalls = false
        return alloc.grown(function() onEvent(frame, event) end)
      end

      it("reads a steady party without garbage", function()
        group(1000, "party", { P.thrall, P.jaina })
        local grown = growth("GROUP_ROSTER_UPDATE")
        assert.is_true(grown < alloc.NONE, "grew " .. grown .. " KB")
      end)

      it("reads no group without garbage", function()
        group(1000, nil, {})
        local grown = growth("GROUP_ROSTER_UPDATE")
        assert.is_true(grown < alloc.NONE, "grew " .. grown .. " KB")
      end)

      it("reads a raid without garbage", function()
        group(1000, "raid", {})
        local grown = growth("GROUP_ROSTER_UPDATE")
        assert.is_true(grown < alloc.NONE, "grew " .. grown .. " KB")
      end)
    end)

    describe("RG-errors", function()
      it("contains a throwing subscriber", function()
        local sub = { fn = function() end }
        ns.Group.Announce(function(e) sub.fn(e) end)
        group(1000, "party", { P.thrall })
        contained.assert_contained(function() group(1300, "party", {}) end, { ns = ns, env = env, fail = { { sub, "fn" } } })
      end)

      it("still announces the others when the subscriber fails on one", function()
        local seen = {}
        ns.Group.Announce(function(e)
          if #seen == 0 then seen[1] = e.key error("first fails") end
          seen[#seen + 1] = e.key
        end)
        group(1000, "party", { P.thrall, P.jaina })
        require("spec.helpers.guard_ring").allow()
        group(1400, "party", {})
        assert.equals(2, #seen) -- the first, recorded before it failed, and the second
      end)

      it("contains a failure while reading the party", function()
        group(1000, "party", { P.thrall })
        contained.assert_contained(function() group(1300, "party", {}) end,
          { ns = ns, env = env, fail = { { ns.GroupWatch, "Roster" } } })
      end)

      it("contains a failure in the kick's post-hook, and the kick still goes through", function()
        fake.instanceType = "party" -- where a kick is recorded
        group(1000, "party", { P.thrall })
        contained.assert_contained(function() env.C_PartyInfo.UninviteUnit(KICK_NAME[c]) end,
          { ns = ns, env = env, fail = { { ns.GroupWatch, "Kicked" } } })
        assert.equals(1, #fake.uninvited)
      end)
    end)
  end)
end
