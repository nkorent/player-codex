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
        announce(P.thrall, 1300)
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

    -- 1.5.0 (TASK-058; the owner, 2026-12-28: "ajde napravi da i za jednog igraca otvori popis. nek je same
    -- experience"): one player to rate shows the card too, under a heading for one (1.2.1 to 1.4.x opened the
    -- note window instead, which read as an empty window with no one to rate). Note opens the note window.
    describe("RC-one", function()
      it("shows the card for the one player who left, under the heading for one", function()
        announce(P.thrall, 1300)
        local spy = ui.spy(ns.NoteWindow, "Open")
        assert.is_true(ns.RateCard.Open(P.thrall.key))
        assert.equals(0, spy.n)
        assert.is_true(card():IsShown())
        assert.equals("Rate the player who left your group?", card().Heading:GetText())
        local rows = shownRows()
        assert.equals(1, #rows)
        assert.equals(P.thrall.name, rows[1].Name:GetText())
        assert.equals("Level 60 Orc Shaman · <Horde Elite>", rows[1].Details:GetText())
        fake.click(rows[1].NoteButton)
        assert.equals(1, spy.n)
        assert.same({ name = P.thrall.name, class = "SHAMAN", race = "Orc", level = 60, guild = "Horde Elite" }, spy.calls[1][2])
      end)

      it("shows the card for a link the last hour no longer holds, by its key", function()
        local spy = ui.spy(ns.NoteWindow, "Open")
        assert.is_true(ns.RateCard.Open("zed"))
        assert.equals(0, spy.n)
        local rows = shownRows()
        assert.equals(1, #rows)
        assert.equals("zed", rows[1].Name:GetText())
        assert.equals("Rate the player who left your group?", card().Heading:GetText())
      end)

      it("redraws the card for one player when the others' lines are past the hour", function()
        announce(P.thrall, 1300)
        announce(P.jaina, 1700)
        ns.RateCard.Open(P.thrall.key)
        assert.equals(2, #shownRows())
        clock = 1700 + 3600 - 400 -- Thrall's line is past the hour, Jaina's not
        ns.RateCard.Open(P.jaina.key)
        assert.is_true(card():IsShown())
        assert.equals(1, #shownRows())
        assert.equals(P.jaina.name, shownRows()[1].Name:GetText())
        assert.equals("Rate the player who left your group?", card().Heading:GetText())
        clock = 1700
        announce(P.thrall, 1800)
        ns.RateCard.Open(P.jaina.key)
        assert.equals("Rate the players who left your group?", card().Heading:GetText())
      end)

      it("saves the one player's standing on Save", function()
        announce(P.thrall, 1300)
        ns.RateCard.Open(P.thrall.key)
        fake.click(shownRows()[1].Statuses[3])
        fake.click(card().SaveButton)
        assert.equals("negative", ns.Store.Get(P.thrall.key).status)
        assert.equals("SHAMAN", ns.Store.Get(P.thrall.key).class)
        assert.is_false(card():IsShown())
      end)
    end)

    -- 1.3.1 (TASK-054; the owner, 2026-12-10: "kad kliknes ti se otvara window sa svima koji su bili s
    -- tobom u partiju iz kojeg si izasao ... taj window imas vec, pa reusaj"): the party line's link
    -- opens the same card with every member of the party you left.
    describe("RC-party", function()
      -- The party with who at at - 400, then left by you at at; its id.
      local function leave(at, ...)
        local members = {}
        for _, who in ipairs({ ... }) do
          local details = {}
          for k, v in pairs(who) do if k ~= "key" then details[k] = v end end
          members[who.key] = details
        end
        clock = at - 400
        ns.GroupWatch.Roster("party", members)
        clock = at
        local out = ns.GroupWatch.Roster("none", {})
        return out[1] and out[1].party
      end

      it("shows every member, by name, under the party's heading", function()
        local id = leave(1400, P.thrall, P.jaina)
        assert.is_true(ns.RateCard.OpenParty(id))
        assert.is_true(card():IsShown())
        assert.equals("Rate the players from your party?", card().Heading:GetText())
        local rows = shownRows()
        assert.equals(2, #rows)
        assert.equals(P.jaina.name, rows[1].Name:GetText())
        assert.equals("Level 58 Mage", rows[1].Details:GetText())
        near(MAGE, rgb(rows[1].Name))
        assert.equals(P.thrall.name, rows[2].Name:GetText())
        assert.equals("Level 60 Orc Shaman · <Horde Elite>", rows[2].Details:GetText())
      end)

      it("shows a member you have rated with their standing, and saves a change with the details", function()
        boot({ [P.thrall.key] = { name = P.thrall.name, status = "negative", comment = "Ninja.", created = 1, updated = 1,
          source = "codex" } })
        local id = leave(1400, P.thrall, P.jaina)
        ns.RateCard.OpenParty(id)
        local rows = shownRows()
        assert.equals("negative", selected(rows[2]))
        assert.is_nil(selected(rows[1]))
        fake.click(rows[1].Statuses[1])
        fake.click(rows[2].Statuses[2])
        fake.click(card().SaveButton)
        assert.equals("positive", ns.Store.Get(P.jaina.key).status)
        assert.equals("MAGE", ns.Store.Get(P.jaina.key).class)
        assert.equals("neutral", ns.Store.Get(P.thrall.key).status)
        assert.equals("Ninja.", ns.Store.Get(P.thrall.key).comment)
      end)

      it("shows the card for a party of one other player, under the heading for one", function()
        local id = leave(1400, P.thrall)
        local spy = ui.spy(ns.NoteWindow, "Open")
        assert.is_true(ns.RateCard.OpenParty(id))
        assert.equals(0, spy.n)
        assert.is_true(card():IsShown())
        assert.equals("Rate the player from your party?", card().Heading:GetText())
        local rows = shownRows()
        assert.equals(1, #rows)
        assert.equals(P.thrall.name, rows[1].Name:GetText())
        assert.equals("Level 60 Orc Shaman · <Horde Elite>", rows[1].Details:GetText())
      end)

      -- 1.5.0 (TASK-058; the owner, 2026-12-28: "nek se ispise poruka korisniku da nemoze vise ratat taj
      -- party"): Blizzard's yellow message at the top of the screen, in sight while chat is scrolled up.
      it("opens nothing for a party it does not keep, and says so in Blizzard's yellow message", function()
        assert.is_false(ns.RateCard.OpenParty(1))
        assert.is_nil(card())
        assert.same({ { text = "Player Codex no longer keeps this party: it keeps your last 20.", kind = "warning" } },
          fake.uiErrors)
        assert.equals(0, #fake.chat)
      end)

      it("says so for a party dropped by newer ones, and for one forgotten when rating was turned off", function()
        local id = leave(1400, P.thrall)
        for i = 1, 20 do leave(2000 + 1000 * i, { key = "p" .. i, name = "P" .. i }) end
        assert.is_false(ns.RateCard.OpenParty(id))
        assert.equals(1, #fake.uiErrors)
        local last = leave(30000, P.jaina)
        ns.GroupWatch.Reset()
        assert.is_false(ns.RateCard.OpenParty(last))
        assert.equals(2, #fake.uiErrors)
      end)

      it("says nothing for a link that is no party", function()
        assert.is_false(ns.RateCard.OpenParty(nil))
        assert.is_false(ns.RateCard.OpenParty("1"))
        assert.same({}, fake.uiErrors)
      end)

      it("puts the heading back for a player's link", function()
        local id = leave(1400, P.thrall, P.jaina)
        ns.RateCard.OpenParty(id)
        ns.RateCard.Open(P.thrall.key)
        assert.equals("Rate the players who left your group?", card().Heading:GetText())
      end)

      it("redraws a card shown for a player with the party", function()
        announce(P.thrall, 1300)
        announce(P.jaina, 1700)
        ns.RateCard.Open(P.jaina.key)
        local id = leave(2400, { key = "anduin", name = "Anduin" }, { key = "bolvar", name = "Bolvar" },
          { key = "cairne", name = "Cairne" })
        ns.RateCard.OpenParty(id)
        local rows = shownRows()
        assert.same({ "Anduin", "Bolvar", "Cairne" }, { rows[1].Name:GetText(), rows[2].Name:GetText(), rows[3].Name:GetText() })
        assert.equals(3, #rows)
      end)
    end)

    describe("RC-rate", function()
      it("chooses a standing on a click and saves it, with the captured details, only on Save", function()
        announce(P.thrall, 1300)
        announce(P.jaina, 1700)
        ns.RateCard.Open(P.thrall.key)
        local row = shownRows()[1]
        assert.is_nil(selected(row))
        clock = 1800
        fake.click(row.Statuses[1])
        assert.equals("positive", selected(row))
        assert.is_nil(ns.Store.Get(P.thrall.key)) -- nothing saved yet
        fake.click(row.Statuses[3])
        assert.equals("negative", selected(row))
        fake.click(card().SaveButton)
        assert.is_false(card():IsShown())
        local note = ns.Store.Get(P.thrall.key)
        assert.equals("negative", note.status)
        assert.equals(P.thrall.name, note.name)
        assert.equals("SHAMAN", note.class)
        assert.equals("Orc", note.race)
        assert.equals(60, note.level)
        assert.equals("Horde Elite", note.guild)
        assert.equals("", note.comment)
        assert.is_nil(ns.Store.Get(P.jaina.key)) -- a row left alone saves nothing
      end)

      it("keeps an existing note's text, and saves several rows at once", function()
        boot({ [P.thrall.key] = { name = P.thrall.name, status = "neutral", comment = "Pulled early.", created = 1, updated = 1,
          source = "codex" } })
        announce(P.thrall, 1300)
        announce(P.jaina, 1700)
        ns.RateCard.Open(P.thrall.key)
        fake.click(shownRows()[1].Statuses[3])
        fake.click(shownRows()[2].Statuses[1])
        fake.click(card().SaveButton)
        local note = ns.Store.Get(P.thrall.key)
        assert.equals("negative", note.status)
        assert.equals("Pulled early.", note.comment)
        assert.equals("positive", ns.Store.Get(P.jaina.key).status)
      end)

      it("leaves a noted player's row alone when its standing was not changed", function()
        boot({ [P.thrall.key] = { name = P.thrall.name, status = "neutral", comment = "", created = 1, updated = 1,
          source = "codex" } })
        announce(P.thrall, 1300)
        announce(P.jaina, 1700)
        ns.RateCard.Open(P.thrall.key)
        clock = 1800
        fake.click(shownRows()[2].Statuses[1])
        fake.click(card().SaveButton)
        assert.equals(1, ns.Store.Get(P.thrall.key).updated) -- not saved again
        assert.equals("positive", ns.Store.Get(P.jaina.key).status)
      end)

      it("saves nothing on Cancel, the close button or Escape", function()
        announce(P.thrall, 1300)
        announce(P.jaina, 1700)
        for _, close in ipairs({ function() fake.click(card().CancelButton) end, function() fake.click(card().CloseButton) end,
          function() assert.equals("window", fake.escape()) end }) do
          ns.RateCard.Open(P.thrall.key)
          fake.click(shownRows()[1].Statuses[1])
          close()
          assert.is_false(card():IsShown())
          assert.is_nil(ns.Store.Get(P.thrall.key))
        end
        ns.RateCard.Open(P.thrall.key)
        assert.is_nil(selected(shownRows()[1])) -- a reopened card shows what is stored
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
        announce(P.jaina, 1700)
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
      it("has Cancel then Save at the bottom right, Save the far right (the main action), 8 apart", function()
        announce(P.thrall, 1300)
        announce(P.jaina, 1700)
        ns.RateCard.Open(P.thrall.key)
        assert.equals("Cancel", card().CancelButton:GetText())
        assert.equals("Save", card().SaveButton:GetText())
        local _, _, cr = fake.rect(card())
        local sl, sb, sr = fake.rect(card().SaveButton)
        local _, cb, cr2 = fake.rect(card().CancelButton)
        assert.near(cr - 12, sr, 1e-6)
        assert.near(sl - 8, cr2, 1e-6)
        assert.near(sb, cb, 1e-6)
      end)
    end)

    describe("RC-move", function()
      it("opens at the top centre first, then where it was dragged, after a reload too", function()
        announce(P.thrall, 1300)
        announce(P.jaina, 1700)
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
        announce(P.jaina, 1700)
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
