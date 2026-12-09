-- RateCard (UI/RateCard.lua, TASK-051; design 2026-12-08-rate-after-group; DESIGN.md Rate Card): the
-- card the [Rate] link opens. The clicked player's row first, then the others who got a line in the
-- last hour, newest first, 5 rows at most (GroupWatch.Rows). A row: the name in its class colour,
-- the note window's details line (Format.Details), the three status buttons (one click saves the
-- standing with the captured details, as the note window does) and Note (the note window). The
-- welcome card's frame (PortraitFrameTemplate, "Player Codex"), movable, its place kept
-- (WindowPosition, "RateCard"); it opens in combat and while Blizzard restricts addons (a click).
local ui = require("spec.helpers.ui")

local function people(c)
  local forever = c == "forever"
  return {
    thrall = { key = forever and "thrall doomhammer" or "thrall-argentdawn", name = forever and "Thrall Doomhammer" or "Thrall-ArgentDawn",
      class = "SHAMAN", race = "Orc", level = 60, guild = "Horde Elite" },
    jaina = { key = forever and "jaina proudmoore" or "jaina-stormrage", name = forever and "Jaina Proudmoore" or "Jaina-Stormrage",
      class = "MAGE", level = 58 },
  }
end
local SHAMAN, MAGE = { 0, 0x70 / 255, 0xdd / 255 }, { 0x3f / 255, 0xc7 / 255, 0xeb / 255 }

for _, c in ipairs({ "forever", "retail" }) do
  describe("RateCard (" .. c .. ")", function()
    local ns, env, fake, clock
    local P = people(c)

    local function boot(notes, opts)
      opts = opts or {}
      clock = 1000
      ns, env, fake = ui.load({ client = c, globals = { time = function() return clock end },
        db = opts.db or { version = 2, client = c, notes = notes or {}, settings = { introSeen = true, newsSeen = "9.9.9" } } })
    end
    -- A line for who at time at (5 minutes together, then gone).
    local function announce(who, at)
      local details = {}
      for k, v in pairs(who) do if k ~= "key" then details[k] = v end end
      clock = at - 300
      ns.GroupWatch.Roster("party", { [who.key] = details })
      clock = at
      ns.GroupWatch.Roster("party", {})
    end
    local function card() return env.PlayerCodexRateCard end
    local function shownRows()
      local out = {}
      for _, r in ipairs(card().Rows) do if r:IsShown() then out[#out + 1] = r end end
      return out
    end
    local function selected(row)
      for _, b in ipairs(row.Statuses) do
        if b.Plate[1]:IsShown() then return b.status end
      end
      return nil
    end
    local function rgb(fs) return { fs:GetTextColor() } end
    local function near(want, got)
      for i = 1, 3 do assert.is_true(math.abs(want[i] - got[i]) < 1e-6) end
    end

    before_each(function() boot() end)

    describe("RC-open", function()
      it("shows the card with the clicked player first, then the others newest first", function()
        announce(P.thrall, 1300)
        announce(P.jaina, 1700)
        assert.is_true(ns.RateCard.Open(P.thrall.key))
        assert.is_true(card():IsShown())
        assert.equals("Player Codex", card():GetTitleText():GetText())
        assert.equals("Rate the players who left your group?", card().Heading:GetText())
        local rows = shownRows()
        assert.equals(2, #rows)
        assert.equals(P.thrall.name, rows[1].Name:GetText())
        assert.equals("Level 60 Orc Shaman · <Horde Elite>", rows[1].Details:GetText())
        near(SHAMAN, rgb(rows[1].Name))
        local muted = ns.Format.Colors.WarmMuted
        near({ muted.r, muted.g, muted.b }, rgb(rows[1].Details)) -- DESIGN.md: secondary facts in Warm Muted
        assert.equals(P.jaina.name, rows[2].Name:GetText())
        assert.equals("Level 58 Mage", rows[2].Details:GetText())
        near(MAGE, rgb(rows[2].Name))
      end)

      it("redraws on another link: that player first", function()
        announce(P.thrall, 1300)
        announce(P.jaina, 1700)
        ns.RateCard.Open(P.thrall.key)
        ns.RateCard.Open(P.jaina.key)
        local rows = shownRows()
        assert.equals(P.jaina.name, rows[1].Name:GetText())
        assert.equals(P.thrall.name, rows[2].Name:GetText())
      end)

      it("shows at most 5 rows", function()
        for i = 1, 7 do
          announce({ key = "p" .. i, name = "P" .. i }, 1000 + i * 400)
        end
        ns.RateCard.Open("p1")
        local rows = shownRows()
        assert.equals(5, #rows)
        assert.equals("P1", rows[1].Name:GetText())
        assert.equals("P7", rows[2].Name:GetText())
      end)

      it("shows a player it knows nothing of by its note's name, or its key, with no details", function()
        boot({ ["mirelle"] = { name = "Mirelle", status = "positive", comment = "", created = 1, updated = 1, source = "codex" } })
        ns.RateCard.Open("mirelle")
        assert.equals("Mirelle", shownRows()[1].Name:GetText())
        assert.equals("", shownRows()[1].Details:GetText() or "")
        ns.RateCard.Open("zed")
        assert.equals("zed", shownRows()[1].Name:GetText())
      end)

      it("opens nothing for a key that is no text", function()
        assert.is_false(ns.RateCard.Open(nil))
        assert.is_false(ns.RateCard.Open(""))
        assert.is_nil(card())
      end)
    end)

    describe("RC-rate", function()
      it("saves the standing with the captured details on one click, and shows it chosen", function()
        announce(P.thrall, 1300)
        ns.RateCard.Open(P.thrall.key)
        local row = shownRows()[1]
        assert.is_nil(selected(row))
        clock = 1400
        fake.click(row.Statuses[1])
        local note = ns.Store.Get(P.thrall.key)
        assert.equals("positive", note.status)
        assert.equals(P.thrall.name, note.name)
        assert.equals("SHAMAN", note.class)
        assert.equals("Orc", note.race)
        assert.equals(60, note.level)
        assert.equals("Horde Elite", note.guild)
        assert.equals("", note.comment)
        assert.equals("positive", selected(row))
        fake.click(row.Statuses[3])
        assert.equals("negative", ns.Store.Get(P.thrall.key).status)
        assert.equals("negative", selected(row))
      end)

      it("keeps an existing note's text", function()
        boot({ [P.thrall.key] = { name = P.thrall.name, status = "neutral", comment = "Pulled early.", created = 1, updated = 1,
          source = "codex" } })
        announce(P.thrall, 1300)
        ns.RateCard.Open(P.thrall.key)
        fake.click(shownRows()[1].Statuses[3])
        local note = ns.Store.Get(P.thrall.key)
        assert.equals("negative", note.status)
        assert.equals("Pulled early.", note.comment)
      end)
    end)

    describe("RC-current", function()
      it("shows a rated player's stored standing", function()
        boot({ [P.thrall.key] = { name = P.thrall.name, status = "negative", comment = "", created = 1, updated = 1, source = "codex" } })
        announce(P.thrall, 1300)
        announce(P.jaina, 1700)
        ns.RateCard.Open(P.thrall.key)
        assert.equals("negative", selected(shownRows()[1]))
        assert.is_nil(selected(shownRows()[2]))
      end)
    end)

    describe("RC-note", function()
      it("opens the note window for that player with the captured details, the card staying", function()
        announce(P.thrall, 1300)
        ns.RateCard.Open(P.thrall.key)
        local spy = ui.spy(ns.NoteWindow, "Open")
        fake.click(shownRows()[1].NoteButton)
        assert.equals(1, spy.n)
        assert.equals(P.thrall.key, spy.calls[1][1])
        assert.same({ name = P.thrall.name, class = "SHAMAN", race = "Orc", level = 60, guild = "Horde Elite" }, spy.calls[1][2])
        assert.is_true(card():IsShown())
      end)
    end)

    describe("RC-close", function()
      it("closes with the footer button, the close button and Escape, and opens again", function()
        announce(P.thrall, 1300)
        ns.RateCard.Open(P.thrall.key)
        fake.click(card().FooterButton)
        assert.is_false(card():IsShown())
        ns.RateCard.Open(P.thrall.key)
        fake.click(card().CloseButton)
        assert.is_false(card():IsShown())
        ns.RateCard.Open(P.thrall.key)
        assert.equals("window", fake.escape())
        assert.is_false(card():IsShown())
        ns.RateCard.Open(P.thrall.key)
        assert.is_true(card():IsShown())
        assert.equals("Close", card().FooterButton:GetText())
      end)
    end)

    describe("RC-move", function()
      it("opens at the top centre first, then where it was dragged, after a reload too", function()
        announce(P.thrall, 1300)
        ns.RateCard.Open(P.thrall.key)
        assert.same({ "TOP", env.UIParent, "TOP", 0, -250 }, { card():GetPoint(1) })
        fake.drag(card(), 100, -30)
        assert.same({ point = "TOP", relativePoint = "TOP", x = 100, y = -280 }, ns.Store.Setting("windows").RateCard)
        boot(nil, { db = env.PlayerCodexDB })
        ns.RateCard.Open(P.thrall.key)
        assert.same({ "TOP", env.UIParent, "TOP", 100, -280 }, { card():GetPoint(1) })
      end)
    end)

    describe("RC-combat", function()
      it("opens in combat and while Blizzard restricts addons", function()
        announce(P.thrall, 1300)
        fake.enterCombat()
        assert.is_true(ns.RateCard.Open(P.thrall.key))
        assert.is_true(card():IsShown())
        fake.click(card().CloseButton)
        assert.is_false(card():IsShown())
        fake.changeRestriction(env.Enum.AddOnRestrictionType.PvPMatch, true)
        fake.flush()
        assert.is_true(ns.RateCard.Open(P.thrall.key))
        assert.is_true(card():IsShown())
      end)
    end)
  end)
end
