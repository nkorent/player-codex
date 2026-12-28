-- GroupWatch (Core/GroupWatch.lua, TASK-051; DR-003; design 2026-12-08-rate-after-group): who
-- gets a rate line when they leave your party. Pure: loaded with the TOC files up to it, no
-- client, no frame; the clock is the spec's. The rules, from the design: 5 minutes together
-- (300 s), a kick by you counts for 120 s, one line per player per hour (3600 s), at most 5
-- rows on the card, a raid never counts.
local ui = require("spec.helpers.ui")

local FILES = ui.filesBefore("Core/GroupWatch.lua")
FILES[#FILES + 1] = "Core/GroupWatch.lua"

local THRALL = { name = "Thrall", class = "SHAMAN", race = "Orc", level = 60, guild = "Horde" }
local JAINA = { name = "Jaina", class = "MAGE", race = "Human", level = 60 }
local ANDUIN = { name = "Anduin", class = "PRIEST", race = "Human", level = 58 }

describe("GroupWatch", function()
  local ns, GW, state, t

  local function boot(s)
    ns = ui.load({ files = FILES })
    GW = ns.GroupWatch
    state = s or {}
    GW.Init({ now = function() return t end, state = state })
  end
  before_each(function()
    t = 1000
    boot()
  end)

  -- The party at time at, as Group.lua hands it: key -> details.
  local function party(at, members)
    t = at
    return GW.Roster("party", members)
  end
  local function keys(entries)
    local out = {}
    for i, e in ipairs(entries) do out[i] = e.key end
    return out
  end

  describe("GW-five 5 minutes together", function()
    it("announces nobody who leaves after 299 s", function()
      party(1000, { thrall = THRALL })
      assert.same({}, party(1299, {}))
    end)

    it("announces a player who leaves after 300 s, with the details captured while present", function()
      party(1000, { thrall = THRALL })
      local out = party(1300, {})
      assert.same({ { key = "thrall", name = "Thrall", class = "SHAMAN", race = "Orc", level = 60, guild = "Horde", at = 1300 } }, out)
    end)

    it("keeps the latest details while the player stays", function()
      party(1000, { thrall = THRALL })
      party(1100, { thrall = { name = "Thrall", class = "SHAMAN", race = "Orc", level = 61, guild = "Horde" } })
      assert.equals(61, party(1400, {})[1].level)
    end)

    it("counts from the second join when a player leaves and comes back", function()
      party(1000, { thrall = THRALL })
      party(1100, {})
      party(1200, { thrall = THRALL })
      assert.same({}, party(1450, {}))
    end)
  end)

  describe("GW-kick a kick by you", function()
    it("announces a player kicked at 10 s and gone at 40 s", function()
      party(1000, { thrall = THRALL })
      t = 1010
      GW.Kicked("thrall")
      assert.same({ "thrall" }, keys(party(1040, {})))
    end)

    it("counts a kick for 120 s only: gone 121 s later, only the 5-minute rule", function()
      party(1000, { thrall = THRALL })
      t = 1010
      GW.Kicked("thrall")
      assert.same({}, party(1131, {}))
    end)

    it("still announces at exactly 120 s", function()
      party(1000, { thrall = THRALL })
      t = 1010
      GW.Kicked("thrall")
      assert.same({ "thrall" }, keys(party(1130, {})))
    end)

    it("announces nothing for a kick that failed (a lost vote: the player stays)", function()
      party(1000, { thrall = THRALL })
      t = 1010
      GW.Kicked("thrall")
      assert.same({}, party(1040, { thrall = THRALL }))
      assert.same({}, party(1200, { thrall = THRALL }))
    end)

    it("announces nothing for a kick of a player not in the party", function()
      party(1000, { thrall = THRALL })
      t = 1010
      GW.Kicked("nobody")
      assert.same({}, party(1040, { thrall = THRALL }))
    end)
  end)

  describe("GW-end the group ends", function()
    -- 1.3.1 (TASK-054; the owner, 2026-12-10: "kada izades iz partija ti, da ti se pojavi poruka s
    -- linkom u chatu da rateas party"): one party record, not a line per member.
    it("announces the party once, every member in it sorted by name, the newcomer too", function()
      party(1000, { thrall = THRALL, jaina = JAINA })
      party(1200, { thrall = THRALL, jaina = JAINA, anduin = ANDUIN })
      t = 1400
      local out = GW.Roster("none", {})
      assert.equals(1, #out)
      assert.equals(1, out[1].party)
      assert.equals(1400, out[1].at)
      assert.is_nil(out[1].key)
      assert.same({ "anduin", "jaina", "thrall" }, keys(out[1].members))
    end)

    it("starts afresh after the end", function()
      party(1000, { thrall = THRALL })
      t = 1400
      GW.Roster("none", {})
      assert.same({}, party(1500, { jaina = JAINA }))
      assert.same({}, party(1700, {}))
    end)
  end)

  describe("GW-raid a raid never counts", function()
    it("announces nothing when the party becomes a raid, and forgets the clocks", function()
      party(1000, { thrall = THRALL })
      t = 1400
      assert.same({}, GW.Roster("raid", { thrall = THRALL }))
      assert.same({}, GW.Roster("raid", {}))
      -- back to a party: the clock starts again
      party(1500, { thrall = THRALL })
      assert.same({}, party(1700, {}))
    end)

    it("announces after 5 minutes counted from the return to a party", function()
      party(1000, { thrall = THRALL })
      t = 1100
      GW.Roster("raid", { thrall = THRALL })
      party(1500, { thrall = THRALL })
      assert.same({ "thrall" }, keys(party(1800, {})))
    end)

    it("drops a kick when the party becomes a raid", function()
      party(1000, { thrall = THRALL })
      t = 1010
      GW.Kicked("thrall")
      t = 1020
      GW.Roster("raid", { thrall = THRALL })
      party(1030, { thrall = THRALL })
      assert.same({}, party(1040, {}))
    end)
  end)

  describe("GW-hidden unreadable names", function()
    it("keeps the last roster and its clocks while names are unreadable", function()
      party(1000, { thrall = THRALL })
      t = 1100
      assert.same({}, GW.Roster("party", nil))
      assert.same({}, party(1400, { thrall = THRALL })) -- still there, on the clock from 1000
      assert.same({ "thrall" }, keys(party(1450, {})))
    end)

    it("times a player who left while hidden from when they were last seen", function()
      party(1000, { thrall = THRALL, jaina = JAINA })
      party(1250, { thrall = THRALL, jaina = JAINA }) -- last seen at 1250
      t = 1260
      GW.Roster("party", nil) -- hidden from here (a restriction)
      t = 2000
      GW.Roster("party", nil)
      -- readable again: Jaina is gone; she was last seen at 1250, 250 s in: not announced
      assert.same({}, party(2100, { thrall = THRALL }))
    end)

    it("announces a player who left while hidden after 5 minutes seen together", function()
      party(1000, { thrall = THRALL })
      party(1350, { thrall = THRALL })
      t = 1360
      GW.Roster("party", nil)
      local out = party(2000, {})
      assert.same({ "thrall" }, keys(out))
      assert.equals(2000, out[1].at)
    end)

    it("times each player of a group that ended while hidden from when last seen", function()
      party(1000, { thrall = THRALL }) -- seen only at 1000
      t = 1100
      GW.Roster("party", nil)
      t = 1400
      assert.same({}, GW.Roster("none", nil))
    end)

    it("ends a group whose names were hidden at its end with the last roster", function()
      party(1000, { thrall = THRALL })
      party(1400, { thrall = THRALL })
      t = 1500
      GW.Roster("party", nil)
      t = 1600
      assert.same({ "thrall" }, keys(GW.Roster("none", nil)[1].members))
    end)
  end)

  describe("GW-quiet one line per player per hour", function()
    it("announces the same player once within 3600 s", function()
      party(1000, { thrall = THRALL })
      assert.same({ "thrall" }, keys(party(1300, {})))
      party(1400, { thrall = THRALL })
      t = 1450
      GW.Kicked("thrall")
      assert.same({}, party(1460, {}))
      party(1500, { thrall = THRALL })
      assert.same({}, party(4899, {}))
    end)

    it("announces them again after the hour", function()
      party(1000, { thrall = THRALL })
      party(1300, {})
      party(4600, { thrall = THRALL })
      assert.same({ "thrall" }, keys(party(4900, {})))
    end)
  end)

  -- 1.3.1 (TASK-054; the owner, 2026-12-10: "ako iz partija izade netko tko je vec rated - za njega
  -- ne treba ispisivati nista u chatu"): a player the codex has, when they leave, gets no line.
  describe("GW-known a player the codex has", function()
    local function bootKnown(known)
      ns = ui.load({ files = FILES })
      GW = ns.GroupWatch
      state = {}
      GW.Init({ now = function() return t end, state = state, known = known })
    end

    it("RW-known announces no one the codex has, and leaves them off the card", function()
      bootKnown(function(key) return key == "thrall" end)
      party(1000, { thrall = THRALL, jaina = JAINA })
      assert.same({ "jaina" }, keys(party(1300, {})))
      t = 1400
      assert.same({ "jaina" }, keys(GW.Rows("jaina")))
      assert.same({ "thrall", "jaina" }, keys(GW.Rows("thrall")))
      assert.is_nil(GW.Rows("thrall")[1].name)
    end)

    it("RW-known-kick announces no one the codex has, kicked by you", function()
      bootKnown(function(key) return key == "thrall" end)
      party(1000, { thrall = THRALL })
      t = 1010
      GW.Kicked("thrall")
      assert.same({}, party(1040, {}))
      assert.same({}, state.kicks)
    end)

    it("asks when they leave: a player rated after leaving keeps the line", function()
      local rated = {}
      bootKnown(function(key) return rated[key] == true end)
      party(1000, { thrall = THRALL })
      assert.same({ "thrall" }, keys(party(1300, {})))
      rated.thrall = true
      t = 1400
      assert.same({ "thrall" }, keys(GW.Rows("thrall")))
    end)

    it("knows no one when known is no function", function()
      bootKnown({})
      party(1000, { thrall = THRALL })
      assert.same({ "thrall" }, keys(party(1300, {})))
    end)
  end)

  -- 1.3.1 (TASK-054): the group ends for you (you leave, you are removed, it disbands): one record
  -- for the party, { party = id, at, members }, announced when one member would have had a line of
  -- their own; the card lists every member (GroupWatch.Party).
  describe("GW-party the party you leave", function()
    local function bootKnown(known)
      ns = ui.load({ files = FILES })
      GW = ns.GroupWatch
      state = {}
      GW.Init({ now = function() return t end, state = state, known = known })
    end
    local function leave(at)
      t = at
      return GW.Roster("none", {})
    end

    it("keeps each member's details captured in the party", function()
      party(1000, { thrall = THRALL })
      local members = leave(1300)[1].members
      assert.same({ { key = "thrall", name = "Thrall", class = "SHAMAN", race = "Orc", level = 60, guild = "Horde", at = 1300 } },
        members)
      assert.same(members, GW.Party(1))
    end)

    it("announces nothing when no member was there 5 minutes, and keeps no party", function()
      party(1000, { thrall = THRALL, jaina = JAINA })
      assert.same({}, leave(1299))
      assert.is_nil(GW.Party(1))
      assert.same({}, state.parties)
    end)

    it("counts a member you kicked just before you left", function()
      party(1000, { thrall = THRALL, jaina = JAINA })
      t = 1010
      GW.Kicked("thrall")
      assert.same({ "jaina", "thrall" }, keys(leave(1020)[1].members))
    end)

    it("lists a member the codex has when another one is new to rate", function()
      bootKnown(function(key) return key == "thrall" end)
      party(1000, { thrall = THRALL, jaina = JAINA })
      assert.same({ "jaina", "thrall" }, keys(leave(1300)[1].members))
    end)

    it("announces nothing when the codex has every member", function()
      bootKnown(function() return true end)
      party(1000, { thrall = THRALL, jaina = JAINA })
      assert.same({}, leave(1300))
    end)

    it("announces nothing when every member had a line in the last hour", function()
      party(1000, { thrall = THRALL })
      party(1300, {}) -- Thrall's own line
      party(1400, { thrall = THRALL })
      assert.same({}, leave(1800))
    end)

    it("counts the members it asks about as asked: no line of their own in the hour", function()
      party(1000, { thrall = THRALL, jaina = JAINA })
      party(1200, { thrall = THRALL, jaina = JAINA, anduin = ANDUIN })
      leave(1400)
      assert.same({ "thrall", "jaina" }, keys(GW.Rows("thrall")))
      party(1500, { thrall = THRALL, anduin = ANDUIN })
      assert.same({ "anduin" }, keys(party(1900, {})))
    end)

    it("sorts by the name, not the key, ignoring case; a member with no name by the key", function()
      party(1000, { k1 = { name = "bram" }, k2 = { name = "Aldo" }, k3 = { name = "Cid" }, w = {} })
      assert.same({ "k2", "k1", "k3", "w" }, keys(leave(1300)[1].members))
    end)

    it("sorts members of one name by the key", function()
      party(1000, { d = { name = "Thrall" }, b = { name = "thrall" }, a = { name = "THRALL" }, c = { name = "Thrall" } })
      assert.same({ "a", "b", "c", "d" }, keys(leave(1300)[1].members))
    end)

    it("gives nil for a party it does not keep or an id that is no number", function()
      party(1000, { thrall = THRALL })
      leave(1300)
      assert.is_nil(GW.Party(2))
      assert.is_nil(GW.Party("1"))
      assert.is_nil(GW.Party(nil))
    end)

    it("prints nothing when you were alone in the party", function()
      t = 1000
      assert.same({}, GW.Roster("none", {}))
      assert.same({}, state.parties)
    end)
  end)

  -- 1.5.0 (TASK-058; the owner, 2026-12-28: "ili da pamti 20 grupa, da"): twenty kept, not three, so an
  -- older party line scrolled up in chat still opens its card.
  describe("GW-parties twenty kept parties", function()
    local function end_(at, key)
      party(at, { [key] = { name = key } })
      t = at + 300
      return GW.Roster("none", {})[1].party
    end

    it("drops the oldest party at the twenty-first", function()
      for i = 1, 20 do assert.equals(i, end_(1000 * i, "p" .. i)) end
      assert.same({ "p1" }, keys(GW.Party(1)))
      assert.equals(21, end_(21000, "p21"))
      assert.is_nil(GW.Party(1))
      assert.same({ "p2" }, keys(GW.Party(2)))
      assert.same({ "p21" }, keys(GW.Party(21)))
      assert.equals(20, #state.parties)
    end)

    it("keeps them past the hour", function()
      end_(1000, "a")
      t = 9000
      GW.Rows("a") -- prunes the lines
      assert.same({ "a" }, keys(GW.Party(1)))
    end)

    it("keeps them across a reload and a new session, and goes on numbering", function()
      end_(1000, "a")
      boot(state)
      GW.NewSession()
      assert.same({ "a" }, keys(GW.Party(1)))
      assert.equals(2, end_(2000, "b"))
    end)

    it("forgets them on a reset", function()
      end_(1000, "a")
      GW.Reset()
      assert.is_nil(GW.Party(1))
      assert.equals(1, end_(2000, "b"))
    end)
  end)

  describe("GW-rows the card's rows", function()
    local function announce(key, at)
      party(at - 300, { [key] = { name = key } })
      party(at, {})
    end

    it("puts the clicked player first, then the others newest first", function()
      announce("a", 2000)
      announce("b", 3000)
      announce("c", 4000)
      t = 4100
      assert.same({ "a", "c", "b" }, keys(GW.Rows("a")))
      assert.same({ "c", "b", "a" }, keys(GW.Rows("c")))
    end)

    it("gives at most 5 rows", function()
      for i, k in ipairs({ "a", "b", "c", "d", "e", "f", "g" }) do announce(k, 2000 + i * 400) end
      t = 5000
      assert.same({ "a", "g", "f", "e", "d" }, keys(GW.Rows("a")))
    end)

    it("gives an unknown clicked player first, with its key only", function()
      announce("a", 2000)
      t = 2100
      local rows = GW.Rows("zed")
      assert.same({ key = "zed" }, rows[1])
      assert.same({ "zed", "a" }, keys(rows))
    end)

    it("leaves out lines older than an hour, and prunes them", function()
      announce("a", 2000)
      announce("b", 3000)
      t = 5601 -- a is 3601 s old, b 2601 s
      assert.same({ "b" }, keys(GW.Rows("b")))
      assert.same({ { key = "a" }, }, { GW.Rows("a")[1] })
      assert.equals(1, #state.lines)
    end)

    it("gives the clicked player's own entry with its details", function()
      party(1000, { thrall = THRALL })
      party(1300, {})
      t = 1310
      assert.same({ key = "thrall", name = "Thrall", class = "SHAMAN", race = "Orc", level = 60, guild = "Horde", at = 1300 },
        GW.Rows("thrall")[1])
    end)
  end)

  describe("GW-reload the state survives a reload", function()
    it("keeps the clocks across a fresh Init on the same state", function()
      party(1000, { thrall = THRALL })
      boot(state)
      assert.same({ "thrall" }, keys(party(1300, {})))
    end)

    it("prints no line twice after a reload", function()
      party(1000, { thrall = THRALL })
      party(1300, {})
      boot(state)
      assert.same({}, party(1310, {}))
      assert.same({ "thrall" }, keys(GW.Rows("thrall")))
    end)
  end)

  describe("GW-bad-state a corrupt saved state", function()
    it("starts empty from a state of the wrong shapes, without an error", function()
      local bad = { members = "x", kicks = 3, lines = { "a", { key = 1, at = 5 }, { key = "b", at = -1 } } }
      boot(bad)
      assert.same({}, party(1000, { thrall = THRALL }))
      assert.same({ { key = "nobody" } }, GW.Rows("nobody"))
    end)

    it("drops members and lines with bad times, keeps the good ones", function()
      local saved = {
        members = { thrall = { since = 700, seen = 900, name = "Thrall" }, bad = { since = "x" }, neg = { since = -5, seen = 1 } },
        lines = { { key = "jaina", name = "Jaina", at = 990 }, { key = "old", at = "soon" } },
        kicks = { thrall = "now" },
      }
      boot(saved)
      assert.same({ "jaina" }, keys(GW.Rows("jaina")))
      assert.same({ "thrall" }, keys(party(1000, {})))
    end)

    it("drops saved parties of the wrong shape, and members that are no entry", function()
      local saved = { parties = {
        "x",
        { party = "1", at = 5, members = {} },
        { party = 2, at = -1, members = {} },
        { party = 3, at = 5, members = "m" },
        { party = 1.5, at = 5, members = {} },
        { party = 4, at = 900, members = { { key = "jaina", name = "Jaina" }, "y", { key = 7 }, { name = "x" } } },
      } }
      boot(saved)
      assert.same({ { key = "jaina", name = "Jaina" } }, GW.Party(4))
      assert.equals(1, #saved.parties)
      party(1000, { thrall = THRALL })
      t = 1300
      assert.equals(5, GW.Roster("none", {})[1].party)
    end)

    it("keeps only the last twenty of more saved parties", function()
      local saved = { parties = {} }
      for i = 1, 22 do saved.parties[i] = { party = i, at = i, members = { { key = "p" .. i } } } end
      boot(saved)
      assert.is_nil(GW.Party(2))
      assert.same({ "p3" }, keys(GW.Party(3)))
      assert.same({ "p22" }, keys(GW.Party(22)))
      assert.equals(20, #saved.parties)
    end)

    it("starts with no parties from a parties field that is no table", function()
      boot({ parties = 3 })
      assert.is_nil(GW.Party(1))
    end)

    it("works on a state that is not a table", function()
      ns = ui.load({ files = FILES })
      GW = ns.GroupWatch
      GW.Init({ now = function() return t end, state = "x" })
      party(1000, { thrall = THRALL })
      assert.same({ "thrall" }, keys(party(1300, {})))
    end)
  end)

  describe("GW-session a new session", function()
    -- A login (not a /reload): nothing from before the logout counts, so a group that ended
    -- while you were away prints nothing; the lines of the last hour stay for the card.
    it("forgets the members and kicks, keeps the lines", function()
      party(1000, { thrall = THRALL, jaina = JAINA })
      party(1300, { jaina = JAINA })
      t = 1310
      GW.Kicked("jaina")
      GW.NewSession()
      assert.same({}, party(1400, {})) -- Jaina, 400 s in and kicked, is forgotten
      assert.same({ "thrall" }, keys(GW.Rows("thrall")))
    end)
  end)

  describe("GW-reset", function()
    it("forgets members, kicks and lines", function()
      party(1000, { thrall = THRALL, jaina = JAINA })
      party(1300, { jaina = JAINA })
      t = 1310
      GW.Kicked("jaina")
      GW.Reset()
      assert.same({ { key = "thrall" } }, GW.Rows("thrall"))
      assert.same({}, party(1320, {}))
    end)
  end)
end)
