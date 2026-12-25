-- WhoCheck (Integrations/WhoCheck.lua, TASK-057; docs/superpowers/specs/2026-12-22-add-note-by-name-design.md
-- "The /who check"): one /who from the player's click or Enter, the first WHO_LIST_UPDATE within
-- TIMEOUT seconds matched by name key, whoToUi set back to what Blizzard's who lists imply. The client
-- is spec/helpers/apis.lua's /who fake: SendWho only in a hardware event (fake.hardware), the answer
-- to the UI with whoToUi on, else to chat (fake.whoPrinted).
local guard_ring = require("spec.helpers.guard_ring")
local secret = require("spec.helpers.secret")
local ui = require("spec.helpers.ui")
local who = require("spec.helpers.who")

local function info(name, extra)
  local t = { fullName = name, fullGuildName = "Iron Horde", level = 60, raceStr = "Orc", classStr = "Warrior",
    area = "Orgrimmar", filename = "WARRIOR" }
  for k, v in pairs(extra or {}) do t[k] = v end
  return t
end

for _, client in ipairs({ "forever", "retail" }) do
  local FULL = client == "forever" and "Thrall Doomhammer" or "Thrall-Draenor"
  local KEY = client == "forever" and "thrall doomhammer" or "thrall-draenor"

  describe("WhoCheck (" .. client .. ")", function()
    local ns, env, fake, WC
    local done

    before_each(function()
      ns, env, fake = ui.load({ client = client })
      WC = ns.WhoCheck
      done = {}
    end)

    local function onDone(result, data) done[#done + 1] = { result, data } end
    -- A frame still listening for WHO_LIST_UPDATE (none once a wait ends: no work while idle).
    local function listening()
      return fake.find(function(w) return w.events ~= nil and w.events.WHO_LIST_UPDATE ~= nil end)
    end

    -- Start from a click, as the note window's Check does (a hardware event).
    local function start(key, display)
      local started
      local b = env.CreateFrame("Button", nil, env.UIParent)
      b:SetScript("OnClick", ns.Guard.Safe(function() started = WC.Start(key, display, onDone) end))
      fake.click(b)
      return started
    end

    it("WK-query asks for the first part of the name, quoted", function()
      assert.equals('n-"Thrall"', WC.Query(FULL))
      assert.is_nil(WC.Query(nil))
      assert.is_nil(WC.Query(""))
      assert.is_nil(WC.Query("   "))
      assert.is_nil(WC.Query(secret.new("string")))
      assert.equals(5, WC.TIMEOUT)
    end)

    it("WK-send sends one /who from the click, with the answer routed to the UI", function()
      assert.is_false(ns.Guard.IsChatLocked())
      assert.is_true(start(KEY, FULL))
      assert.same({ { 'n-"Thrall"', env.Enum.SocialWhoOrigin.Social } }, fake.whoSent)
      assert.is_true(fake.whoToUi)
      assert.is_true(WC.Busy())
      assert.same({}, done)
    end)

    it("WK-send sends nothing while Blizzard restricts addons, and a bad name starts nothing", function()
      fake.changeRestriction(env.Enum.AddOnRestrictionType.PvPMatch, true)
      fake.advance(0)
      assert.is_true(ns.Guard.IsChatLocked())
      assert.is_false(start(KEY, FULL))
      fake.changeRestriction(env.Enum.AddOnRestrictionType.PvPMatch, false)
      fake.advance(0)
      assert.is_false(start(nil, FULL))
      assert.is_false(start(KEY, ""))
      assert.is_false(start(secret.new("string"), FULL))
      assert.same({}, fake.whoSent)
      assert.is_false(WC.Busy())
      assert.is_false(fake.whoToUi)
    end)

    it("WK-send leaves the hardware event to its caller: from a timer the client refuses it", function()
      env.C_Timer.After(0, ns.Guard.Safe(function() WC.Start(KEY, FULL, onDone) end))
      fake.advance(0)
      assert.same({}, fake.whoSent)
      assert.same({ "C_FriendList.SendWho" }, fake.forbidden)
    end)

    it("WK-match finds the name among the results and hands its details", function()
      start(KEY, FULL)
      fake.answerWho({ info("Thrall Hammer"), info(FULL, { level = 58, raceStr = "Orc", fullGuildName = "Horde" }) })
      assert.equals(1, #done)
      assert.equals("found", done[1][1])
      assert.same({ name = FULL, class = "WARRIOR", race = "Orc", level = 58, guild = "Horde" }, done[1][2])
      assert.is_false(WC.Busy())
      assert.is_nil(listening())
    end)

    it("WK-match answers notfound when no result has the key, and an empty guild is no guild", function()
      start(KEY, FULL)
      fake.answerWho({ info("Thrall Hammer"), info("Thrallo-Draenor") })
      assert.same({ { "notfound" } }, done)
      done = {}
      start(KEY, FULL)
      fake.answerWho({ info(FULL, { fullGuildName = "" }) })
      assert.is_nil(done[1][2].guild)
    end)

    if client == "forever" then
      it("WK-match keys the typed name and the game's alike: spacing and case", function()
        start("thrall doomhammer", "thrall   doomhammer")
        assert.equals('n-"thrall"', fake.whoSent[1][1])
        fake.answerWho({ info("Thrall Doomhammer") })
        assert.equals("Thrall Doomhammer", done[1][2].name)
      end)
    else
      it("WK-match reads a name without a realm as the player's own realm's", function()
        start("thrall-argentdawn", "Thrall-ArgentDawn")
        fake.answerWho({ info("Thrall-Draenor"), info("Thrall") })
        assert.equals("found", done[1][1])
        assert.equals("Thrall-ArgentDawn", done[1][2].name)
        done = {}
        start("thrall-draenor", "Thrall-Draenor")
        fake.answerWho({ info("Thrall") })
        assert.same({ { "notfound" } }, done)
      end)
    end

    it("WK-secret never matches a secret name and leaves out a secret detail", function()
      start(KEY, FULL)
      fake.answerWho({ info(secret.new("string")), info(FULL, { level = secret.new("number"),
        raceStr = secret.new("string"), fullGuildName = secret.new("string"), filename = secret.new("string") }) })
      assert.equals("found", done[1][1])
      assert.same({ name = FULL }, done[1][2])
      done = {}
      start(KEY, FULL)
      fake.answerWho({ info(secret.new("string")) })
      assert.same({ { "notfound" } }, done)
      done = {}
      start(KEY, FULL)
      fake.answerWho({ info(FULL, { level = 0 }), info(FULL, { level = 1.5 }) })
      assert.is_nil(done[1][2].level)
    end)

    it("WK-time gives up after TIMEOUT seconds without an answer", function()
      start(KEY, FULL)
      fake.advance(4.9)
      assert.same({}, done)
      fake.advance(0.1)
      assert.same({ { "timeout" } }, done)
      assert.is_false(WC.Busy())
      assert.is_false(fake.whoToUi)
    end)

    it("WK-time takes an answer just before the timeout, and the timer then does nothing", function()
      start(KEY, FULL)
      fake.advance(4.9)
      fake.answerWho({ info(FULL) })
      fake.advance(1)
      assert.equals(1, #done)
      assert.equals("found", done[1][1])
    end)

    it("WK-late ignores an answer after the timeout", function()
      start(KEY, FULL)
      fake.advance(5)
      fake.answerWho({ info(FULL) })
      assert.same({ { "timeout" } }, done)
    end)

    it("WK-late lets a second Start replace the first, whose answer and timer then do nothing", function()
      start(KEY, FULL)
      fake.advance(3)
      local first = done
      done = {}
      local second = {}
      local b = env.CreateFrame("Button", nil, env.UIParent)
      b:SetScript("OnClick", ns.Guard.Safe(function()
        WC.Start(KEY, FULL, function(r) second[#second + 1] = r end)
      end))
      fake.click(b)
      assert.equals(2, #fake.whoSent)
      fake.advance(2.5) -- the first one's timeout has passed
      assert.same({}, second)
      fake.answerWho({ info(FULL) })
      assert.same({ "found" }, second)
      assert.same({}, first)
    end)

    it("WK-late: Cancel ends the wait with no callback", function()
      start(KEY, FULL)
      assert.is_not_nil(listening())
      WC.Cancel()
      assert.is_nil(listening())
      assert.is_false(WC.Busy())
      assert.is_false(fake.whoToUi)
      fake.answerWho({ info(FULL) })
      fake.advance(10)
      assert.same({}, done)
    end)

    it("WK-restore keeps whoToUi on while Blizzard's who list shows, after an answer, a timeout or Cancel", function()
      local W = who.install(fake, env)
      W.load()
      local list = client == "forever" and env.LFGWhoListFrame or env.WhoFrame
      list:Show()
      start(KEY, FULL)
      fake.answerWho({ info(FULL) })
      assert.is_true(fake.whoToUi)
      start(KEY, FULL)
      fake.advance(5)
      assert.is_true(fake.whoToUi)
      start(KEY, FULL)
      WC.Cancel()
      assert.is_true(fake.whoToUi)
      list:Hide()
      start(KEY, FULL)
      fake.answerWho({})
      assert.is_false(fake.whoToUi)
    end)

    it("WK-locked ends the wait with restricted when Blizzard starts restricting addons", function()
      start(KEY, FULL)
      fake.changeRestriction(env.Enum.AddOnRestrictionType.Encounter, true)
      fake.advance(0)
      assert.same({ { "restricted" } }, done)
      assert.is_false(WC.Busy())
      assert.is_false(fake.whoToUi)
      fake.answerWho({ info(FULL) })
      fake.advance(10)
      assert.equals(1, #done)
    end)

    it("WK-throw: a /who that throws still ends, as no answer, after TIMEOUT seconds", function()
      env.C_FriendList.SendWho = function() error("who boom", 0) end
      start(KEY, FULL)
      local errors = ns.Guard.Errors()
      assert.equals(1, #errors) -- the caller's Guard.Safe keeps it for the debug report
      guard_ring.acknowledge(errors[1])
      assert.is_true(WC.Busy())
      fake.advance(5)
      assert.same({ { "timeout" } }, done)
      assert.is_false(WC.Busy())
      assert.is_false(fake.whoToUi)
      assert.is_nil(listening())
    end)

    it("WK-chat never lets an answer reach chat", function()
      start(KEY, FULL)
      fake.answerWho({ info(FULL) })
      start(KEY, FULL)
      fake.advance(5)
      assert.equals(0, fake.whoPrinted)
      assert.same({}, env.errors)
    end)
  end)
end
