-- RateLine (UI/RateLine.lua, TASK-051; design 2026-12-08-rate-after-group; PRD-NFR-REQ-006 amended
-- by the owner): one chat line for each player Group announces, "Player Codex: <name> left your
-- party. Do you want to rate them? [Rate]", in the system colour of the default chat frame, as
-- Blizzard prints a system line (LFGFrame.lua:262-263). [Rate] is an addon link,
-- |Haddon:PlayerCodex:rate:<key>|h; its click reaches EventRegistry "SetItemRef"
-- (ItemRefHandlersShared.lua:279-282) and opens the rate card for the key, while Blizzard
-- restricts addons too (a click, as Codex Note).
local ui = require("spec.helpers.ui")
local secret = require("spec.helpers.secret")

local LINK_BLUE = "ff66bbff" -- DESIGN.md Link Blue
local CLASS = { SHAMAN = "ff0070dd", MAGE = "ff3fc7eb" } -- spec/helpers/classes.lua's RAID_CLASS_COLORS

local function people(c)
  local forever = c == "forever"
  return {
    thrall = { guid = "Player-1-00000001", name = "Thrall", second = forever and "Doomhammer" or nil, player = true,
      class = { "Shaman", "SHAMAN", 7 }, race = { "Orc", "Orc", 2 }, level = 60 },
    jaina = { guid = "Player-1-00000002", name = "Jaina", second = forever and "Proudmoore" or "Stormrage", player = true,
      class = { "Mage", "MAGE", 8 }, level = 58 },
    garrosh = { guid = "Player-1-00000003", name = "Garrosh", second = forever and "Hellscream" or "Kilrogg",
      player = true },
  }
end
local KEY = {
  forever = { thrall = "thrall doomhammer", jaina = "jaina proudmoore", garrosh = "garrosh hellscream" },
  retail = { thrall = "thrall-argentdawn", jaina = "jaina-stormrage", garrosh = "garrosh-kilrogg" },
}
local DISPLAY = {
  forever = { thrall = "Thrall Doomhammer", jaina = "Jaina Proudmoore", garrosh = "Garrosh Hellscream" },
  retail = { thrall = "Thrall-ArgentDawn", jaina = "Jaina-Stormrage", garrosh = "Garrosh-Kilrogg" },
}

for _, c in ipairs({ "forever", "retail" }) do
  describe("RateLine (" .. c .. ")", function()
    local ns, env, fake, clock, opened
    local P = people(c)

    local function boot(locale)
      clock = 1000
      ns, env, fake = ui.load({ client = c, locale = locale, globals = { time = function() return clock end },
        db = { version = 2, client = c, notes = {}, settings = { introSeen = true, newsSeen = "9.9.9" } } })
      opened = {}
      ns.RateCard = { Open = function(key) opened[#opened + 1] = key return true end } -- the card, stubbed
      fake.fire("PLAYER_ENTERING_WORLD", false, true) -- Group reads once the world is entered
    end
    local function group(at, kind, members)
      clock = at
      fake.group = { kind = kind, units = {} }
      for k in pairs(fake.units) do
        if k:match("^party%d$") then fake.units[k] = nil end
      end
      for i, who in ipairs(members or {}) do
        fake.units["party" .. i] = who
        fake.group.units[i] = "party" .. i
      end
      fake.fire(kind and "GROUP_ROSTER_UPDATE" or "GROUP_LEFT")
    end
    local function link(key) return "addon:PlayerCodex:rate:" .. key end

    before_each(function() boot() end)

    describe("RL-line", function()
      it("prints one line in the system colour for a player who left after 5 minutes", function()
        group(1000, "party", { P.thrall, P.jaina })
        group(1300, "party", { P.jaina })
        local info = env.ChatTypeInfo.SYSTEM
        assert.same({ {
          frame = env.ChatFrame1,
          text = "Player Codex: |c" .. CLASS.SHAMAN .. DISPLAY[c].thrall .. "|r left your party. Do you want to rate them? |c"
            .. LINK_BLUE .. "|H" .. link(KEY[c].thrall) .. "|h[Rate]|h|r",
          r = info.r, g = info.g, b = info.b, id = info.id,
        } }, fake.chat)
      end)

      it("prints one line for each player when the group ends", function()
        group(1000, "party", { P.thrall, P.jaina, P.garrosh })
        group(1400, nil, {})
        assert.equals(3, #fake.chat)
        local found = {}
        for _, line in ipairs(fake.chat) do found[line.text:match("rate:([^|]+)|h")] = true end
        assert.same({ [KEY[c].thrall] = true, [KEY[c].jaina] = true, [KEY[c].garrosh] = true }, found)
      end)

      it("names a player of unknown class in white", function()
        group(1000, "party", { P.garrosh })
        group(1300, "party", {})
        assert.truthy(fake.chat[1].text:find(": |cffffffff" .. DISPLAY[c].garrosh .. "|r left", 1, true))
      end)

      it("prints nothing for a player who left under 5 minutes", function()
        group(1000, "party", { P.thrall })
        group(1299, "party", {})
        assert.same({}, fake.chat)
      end)

      it("prints the line in the player's language", function()
        boot("deDE")
        group(1000, "party", { P.thrall })
        group(1300, "party", {})
        assert.truthy(fake.chat[1].text:find("hat Eure Gruppe verlassen", 1, true))
        assert.truthy(fake.chat[1].text:find("|h[Bewerten]|h", 1, true))
      end)
    end)

    describe("RL-click", function()
      it("opens the rate card for the clicked player", function()
        group(1000, "party", { P.thrall })
        group(1300, "party", {})
        local text = fake.chat[1].text
        local data, shown = text:match("|H(.-)|h(.-)|h")
        assert.is_true(fake.clickLink(data, "|H" .. data .. "|h" .. shown .. "|h", "LeftButton"))
        assert.same({ KEY[c].thrall }, opened)
      end)

      it("opens it while Blizzard restricts addons", function()
        fake.changeRestriction(env.Enum.AddOnRestrictionType.PvPMatch, true)
        fake.flush()
        assert.is_true(ns.Guard.IsChatLocked())
        fake.clickLink(link(KEY[c].thrall), "[Rate]", "LeftButton")
        assert.same({ KEY[c].thrall }, opened)
      end)
    end)

    describe("RL-foreign", function()
      it("ignores other addons' links and malformed ones, and other callbacks still run", function()
        local others = 0
        env.EventRegistry:RegisterCallback("SetItemRef", ns.Guard.Safe(function() others = others + 1 end), "other")
        for _, data in ipairs({ "addon:OtherAddon:rate:x", "addon:PlayerCodex:rate:", "addon:PlayerCodex:note:x",
          "addon:PlayerCodex", "addon:playercodex:rate:x" }) do
          fake.clickLink(data, "[x]", "LeftButton")
        end
        assert.same({}, opened)
        assert.equals(5, others)
        assert.same({}, env.errors)
      end)

      it("ignores a secret link", function()
        env.EventRegistry:TriggerEvent("SetItemRef", secret.new("string"), "[x]", "LeftButton", env.ChatFrame1)
        assert.same({}, opened)
      end)

      it("does nothing before the card exists", function()
        ns.RateCard = nil
        fake.clickLink(link(KEY[c].thrall), "[Rate]", "LeftButton")
        assert.same({}, env.errors)
      end)
    end)

    if c == "forever" then
      it("RL-forever keeps the space in a Forever key through the link", function()
        assert.equals("thrall doomhammer", ns.RateLine.KeyOf("addon:PlayerCodex:rate:thrall doomhammer"))
        fake.clickLink(link("thrall doomhammer"), "[Rate]", "LeftButton")
        assert.same({ "thrall doomhammer" }, opened)
      end)
    end
  end)
end
