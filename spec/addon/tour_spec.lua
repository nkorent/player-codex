-- The practice tour (1.1.0, TASK-047; docs/superpowers/specs/2026-12-06-tour-v2-and-minimap-button-
-- design.md, DESIGN.md Tour Card; PRD-ONB-REQ-008..027 as amended): eight steps, each a card with a
-- title, a text, "Step n of 8", Back and Next (Done on the last), beside a gold ring round what it is
-- about; the tour opens the example menu, the practice note window, the list and the settings, and
-- closes what it opened. The whole TOC loads.
-- Groups: TV-card, TV-close, TV-ring, TV-place, TV-menu, TV-practice, TV-list, TV-settings, TV-combat,
-- TV-lock, TV-templates.
local secret = require("spec.helpers.secret")
local ui = require("spec.helpers.ui")

local PAD = 6
local TITLES = { "Write a note", "Rate them", "Add your note", "Save it", "See it later", "Minimap button",
  "All your notes", "Settings" }
local TEXTS = {
  "Right-click any player and choose Codex Note. It works on names in chat, on portraits and in player lists. Try it here: click Codex Note.",
  "Pick how you rate this player: positive, neutral or negative.",
  "Write what you want to remember about them.",
  "Click Save to keep the note. This one is practice, so nothing is kept.",
  "Your rating shows next to their name in chat, in tooltips, in the Group Finder and in player lists. Hover the name to read your note. In PvP matches, ratings pause until the match ends.",
  "Click it to see all your notes. Right-click it for a menu with the settings, the tour and what's new. Drag it to move it.", -- 1.3.3 (TASK-056)
  "Every note in one place. Search by name and filter by rating. Type /charactercodex to open it any time.",
  "Choose how ratings look, show or hide the minimap button, and import notes from other addons. Find this page under Options > AddOns > Player Codex.",
}
local BLOCKED = "Close your note window to continue."

describe("Tour (1.1.0)", function()
  local ns, env, fake, T

  -- A 1.1.0 store whose tour was seen and news read: no card at login.
  local function db(settings)
    local s = { introSeen = true, newsSeen = "9.9.9" }
    for k, v in pairs(settings or {}) do s[k] = v end
    return { version = 2, client = "forever", notes = {}, settings = s }
  end
  local function boot(opts)
    ns, env, fake = ui.load(opts or {})
    T = env.Enum.AddOnRestrictionType
    fake.fire("PLAYER_ENTERING_WORLD")
    fake.flush()
  end
  local function start(settings, opts)
    opts = opts or {}
    opts.db = db(settings)
    boot(opts)
    ns.Tour.Start()
  end
  local function callout() return env.PlayerCodexCallout end
  local function ring() return callout().Ring end
  local function note() return env.PlayerCodexNoteWindow end
  local function shown(f) return f ~= nil and f:IsShown() end
  local function step() return ns.Tour.Step() end
  local function nextStep() fake.click(callout().NextButton) end
  local function goTo(n)
    while step() < n do nextStep() end
    assert.equals(n, step())
  end
  local function lock()
    fake.changeRestriction(T.PvPMatch, true)
    fake.flush()
  end
  local function unlock()
    fake.changeRestriction(T.PvPMatch, false)
    fake.flush()
  end
  local function seen() return ns.Store.Setting("introSeen") end
  local function near(want, got) assert.is_true(math.abs(want - got) < 1e-6, ("%s ~= %s"):format(want, got)) end
  -- The ring sits PAD round region's rect (fake.rect: left, bottom, right, top).
  local function ringRound(region)
    assert.is_true(ring():IsShown())
    local l, b, r, t = fake.rect(region)
    local rl, rb, rr, rt = fake.rect(ring())
    near(l - PAD, rl)
    near(b - PAD, rb)
    near(r + PAD, rr)
    near(t + PAD, rt)
  end
  local function settingsShown() return env.SettingsPanel:IsShown() end

  -----------------------------------------------------------------------------
  describe("TV-card", function()
    it("TV-card step 1: its title, its text, Step 1 of 8, Next and no Back", function()
      start()
      assert.is_true(shown(callout()))
      assert.equals(TITLES[1], callout().TitleText:GetText())
      assert.equals(TEXTS[1], callout().Text:GetText())
      assert.equals("Step 1 of 8", callout().Counter:GetText())
      assert.is_false(callout().BackButton:IsShown())
      assert.equals("Next", callout().NextButton:GetText())
    end)

    it("TV-card Next walks the eight steps, each with its title, text and counter; the last button reads Done", function()
      start()
      for n = 1, 8 do
        assert.equals(n, step())
        assert.equals(TITLES[n], callout().TitleText:GetText())
        assert.equals(TEXTS[n], callout().Text:GetText())
        assert.equals(("Step %d of 8"):format(n), callout().Counter:GetText())
        assert.equals(n > 1, callout().BackButton:IsShown())
        assert.equals(n == 8 and "Done" or "Next", callout().NextButton:GetText())
        if n < 8 then nextStep() end
      end
    end)

    it("TV-card Back goes one step back", function()
      start()
      goTo(6)
      fake.click(callout().BackButton)
      assert.equals(5, step())
      fake.click(callout().BackButton)
      assert.equals(4, step())
    end)

    it("TV-card Done ends the tour as seen and closes what the tour opened", function()
      start({ introSeen = false })
      goTo(8)
      assert.is_true(settingsShown())
      nextStep()
      assert.is_nil(step())
      assert.is_true(seen())
      assert.is_false(shown(callout()))
      assert.is_false(ring():IsShown())
      assert.is_false(settingsShown())
    end)

    it("TV-card the texts wrap at 220 inside the 268-unit card; the card grows to hold them", function()
      start()
      for n = 1, 8 do
        assert.equals(268, callout():GetWidth())
        assert.equals(220, callout().Text:GetWidth())
        local _, cb, _, ct = fake.rect(callout())
        local _, nb, _, nt = fake.rect(callout().NextButton)
        local _, tb = fake.rect(callout().Counter)
        local _, _, _, tt = fake.rect(callout().TitleText)
        assert.is_true(tb >= nt, "the counter above the buttons on step " .. n)
        assert.is_true(nb >= cb, "the buttons inside on step " .. n)
        assert.is_true(tt <= ct, "the title inside on step " .. n)
        if n < 8 then nextStep() end
      end
    end)
  end)

  -----------------------------------------------------------------------------
  describe("TV-close", function()
    it("TV-close the close button ends the tour as seen on any step", function()
      for n = 1, 8 do
        start({ introSeen = false })
        goTo(n)
        fake.click(callout().CloseButton)
        assert.is_nil(step())
        assert.is_true(seen())
        assert.is_false(shown(note()))
      end
    end)

    it("TV-close Escape ends the tour as seen", function()
      start({ introSeen = false })
      goTo(5)
      fake.escape()
      assert.is_nil(step())
      assert.is_true(seen())
    end)

    it("TV-close Tour.Stop() without true records nothing", function()
      start({ introSeen = false })
      goTo(2)
      ns.Tour.Stop()
      assert.is_nil(step())
      assert.is_false(seen())
      assert.is_false(shown(note()))
    end)
  end)

  -----------------------------------------------------------------------------
  describe("TV-ring", function()
    it("TV-ring the ring takes no mouse and sits under the card", function()
      start()
      assert.is_false(ring():IsMouseEnabled())
      assert.equals("DIALOG", ring():GetFrameStrata())
      assert.equals("DIALOG", callout():GetFrameStrata())
    end)

    it("TV-ring step 5 rings the chat frame", function()
      start()
      goTo(5)
      ringRound(env.ChatFrame1)
    end)

    it("TV-ring step 6 rings the minimap button", function()
      start()
      goTo(6)
      ringRound(ns.MinimapButton.Frame())
    end)

    it("TV-ring step 6 with the minimap button off: no ring, the card in the screen's centre", function()
      start({ minimapButton = false })
      goTo(6)
      assert.is_false(ring():IsShown())
      local l, b, r, t = fake.rect(callout())
      local sw, sh = env.UIParent:GetWidth(), env.UIParent:GetHeight()
      near(sw / 2, (l + r) / 2)
      near(sh / 2, (b + t) / 2)
    end)

    it("TV-ring the card stays clear of the ring", function()
      start()
      for n = 1, 8 do
        if ring():IsShown() then
          local cl, cb, cr, ct = fake.rect(callout())
          local rl, rb, rr, rt = fake.rect(ring())
          local apart = cl >= rr or rl >= cr or cb >= rt or rb >= ct
          assert.is_true(apart, "the card over the ring on step " .. n)
        end
        if n < 8 then nextStep() end
      end
    end)
  end)

  -----------------------------------------------------------------------------
  -- Where the card goes beside the ring (Tour.lua place / pointArrow / usable). 1.1.0 kept the
  -- callout's placement for the card; the 1.0 tests of it (OB-anchor, OB-nofit) left with
  -- onboarding_spec's trim and come back here on the ring. Step 5 rings SELECTED_CHAT_FRAME,
  -- ChatFrame1, which each test moves before the step is shown.
  describe("TV-place", function()
    local GAP, ARROW_DEEP, ARROW_HALF = 8, 21, 53 / 2 -- DESIGN.md Tour Card; GlowBoxArrowTemplate 53 x 21
    local ROTATION = { right = 90, left = 270, above = 0, below = 180 }
    local function rect(w) return { fake.rect(w) } end
    local function overlap(a, b) return a[1] < b[3] and b[1] < a[3] and a[2] < b[4] and b[2] < a[4] end
    -- The side of rectangle a that rectangle c is on, and the distance between them across it.
    local function facing(c, a)
      if c[1] >= a[3] then return "right", c[1] - a[3] end
      if c[3] <= a[1] then return "left", a[1] - c[3] end
      if c[2] >= a[4] then return "above", c[2] - a[4] end
      if c[4] <= a[2] then return "below", a[2] - c[4] end
      return nil, 0
    end
    local function middle(r, across)
      if across then return (r[2] + r[4]) / 2 end
      return (r[1] + r[3]) / 2
    end
    local function arrowShown() return callout().Arrow ~= nil and callout().Arrow:IsShown() end
    -- ChatFrame1 at l, b (w x h), then the tour on step 5, which rings it.
    local function chatAt(l, b, w, h)
      start()
      env.ChatFrame1:ClearAllPoints()
      env.ChatFrame1:SetPoint("BOTTOMLEFT", l, b)
      env.ChatFrame1:SetSize(w, h)
      goTo(5)
    end
    local function screen() return env.UIParent:GetWidth(), env.UIParent:GetHeight() end
    local function centred()
      local c, sw, sh = rect(callout()), screen()
      near((sw - (c[3] - c[1])) / 2, c[1])
      near((sh - (c[4] - c[2])) / 2, c[2])
    end

    local SIDES = {
      { "right", function() chatAt(32, 95, 430, 120) end }, -- the chat frame where the client puts it
      { "left", function() chatAt(1024 - 440, 300, 430, 120) end },
      { "above", function() chatAt(0, 0, 1000, 120) end },
      { "below", function() chatAt(0, 600, 1000, 168) end },
    }
    for _, s in ipairs(SIDES) do
      it("TV-place " .. s[1] .. " of the ring: never over it, the arrow's tip 8 from it at its middle, turned to it", function()
        s[2]()
        local r = rect(ring())
        local side, d = facing(rect(callout()), r)
        assert.equals(s[1], side)
        near(GAP + ARROW_DEEP, d)
        assert.is_false(overlap(rect(callout()), r))
        assert.is_true(arrowShown())
        local ar = rect(callout().Arrow)
        local tipSide, tip = facing(ar, r)
        assert.equals(s[1], tipSide)
        near(GAP, tip)
        local across = s[1] == "right" or s[1] == "left"
        near(middle(r, across), middle(ar, across))
        assert.equals(ROTATION[s[1]], callout().Arrow.Arrow.rotationDegrees)
        assert.equals(ROTATION[s[1]], callout().Arrow.Glow.rotationDegrees)
        local c = rect(callout())
        assert.is_true(c[1] >= 0 and c[2] >= 0 and c[3] <= 1024 and c[4] <= 768)
      end)
    end

    it("TV-place right is tried before left: a ring with room on both sides gets the card on its right", function()
      chatAt(400, 300, 200, 100)
      assert.equals("right", (facing(rect(callout()), rect(ring()))))
    end)

    it("TV-place a ring in the bottom-left corner: slid down to the screen's bottom on its right, the arrow at its middle", function()
      chatAt(0, 0, 100, 60)
      local r, c = rect(ring()), rect(callout())
      local side, d = facing(c, r)
      assert.equals("right", side)
      near(GAP + ARROW_DEEP, d)
      near(0, c[2])
      assert.is_true(arrowShown())
      local ar = rect(callout().Arrow)
      near(middle(r, true), middle(ar, true))
      assert.is_true(middle(ar, true) - ARROW_HALF >= c[2] - 1e-6)
    end)

    it("TV-place a ring whose middle is less than half the arrow above the slid card's edge: no arrow", function()
      chatAt(0, 0, 100, 20) -- the ring 6 round it: its middle 10 up, under the arrow's half-width
      local r, c = rect(ring()), rect(callout())
      assert.equals("right", (facing(c, r)))
      near(0, c[2])
      assert.is_false(overlap(c, r))
      assert.is_false(arrowShown())
    end)

    it("TV-place a ring at the top right: slid left of it, clamped to the top", function()
      chatAt(1024 - 100, 768 - 60, 100, 60)
      local r, c = rect(ring()), rect(callout())
      assert.equals("left", (facing(c, r)))
      near(768, c[4])
      assert.is_false(overlap(c, r))
    end)

    it("TV-place a wide ring along the top: slid along below it, inside the left edge", function()
      chatAt(0, 768 - 40, 1000, 40)
      local r, c = rect(ring()), rect(callout())
      assert.equals("below", (facing(c, r)))
      assert.is_false(overlap(c, r))
      assert.is_true(c[1] >= 0)
    end)

    it("TV-place a ring over nearly the whole screen: the card centred, no arrow", function()
      chatAt(10, 10, 1024 - 20, 768 - 20)
      centred()
      assert.is_false(arrowShown())
    end)

    it("TV-place a chat frame off the screen: no ring, the card centred, no arrow", function()
      chatAt(-600, 10, 430, 120)
      assert.is_false(ring():IsShown())
      centred()
      assert.is_false(arrowShown())
    end)

    it("TV-place a chat frame scaled .5: the ring round where it is drawn (GetRect is in its own scale)", function()
      start()
      env.ChatFrame1:SetScale(0.5)
      goTo(5)
      ringRound(env.ChatFrame1)
      assert.equals("right", (facing(rect(callout()), rect(ring()))))
    end)

    it("TV-place at a UI scale of .8: the ring round the chat frame, the card beside it", function()
      boot({ db = db() })
      fake.setUIScale(0.8)
      ns.Tour.Start()
      goTo(5)
      ringRound(env.ChatFrame1)
      local side, d = facing(rect(callout()), rect(ring()))
      assert.equals("right", side)
      near(GAP + ARROW_DEEP, d)
    end)

    it("TV-place Back sits 8 left of Next, both on the card's bottom row", function()
      start()
      goTo(2)
      local b, n = rect(callout().BackButton), rect(callout().NextButton)
      near(8, n[1] - b[3])
      near(n[2], b[2])
    end)
  end)

  -----------------------------------------------------------------------------
  describe("TV-menu", function()
    it("TV-menu step 1 shows the example menu: Mirelle, Whisper, Invite, Codex Note; the ring round Codex Note", function()
      start()
      local row = ns.ExampleMenu.CodexEntry()
      local menu = row:GetParent()
      assert.is_true(menu:IsShown())
      assert.equals("Mirelle", menu.Title:GetText())
      assert.equals("Whisper", menu.Whisper.Text:GetText())
      assert.equals("Invite", menu.Invite.Text:GetText())
      assert.equals("Codex Note", row.Text:GetText())
      ringRound(row)
    end)

    it("TV-menu clicking Codex Note goes to step 2 and hides the menu; Whisper and Invite do nothing", function()
      start()
      local row = ns.ExampleMenu.CodexEntry()
      local menu = row:GetParent()
      fake.click(menu.Whisper)
      fake.click(menu.Invite)
      assert.equals(1, step())
      fake.click(row)
      assert.equals(2, step())
      assert.is_false(menu:IsShown())
    end)
  end)

  -----------------------------------------------------------------------------
  describe("TV-practice", function()
    it("TV-practice steps 2-4: the practice note window, the rating buttons, the note box and Save ringed", function()
      start()
      goTo(2)
      assert.is_true(ns.NoteWindow.IsPractice())
      local a = ns.NoteWindow.Anchors()
      ringRound(a.statuses)
      nextStep()
      ringRound(a.comment)
      nextStep()
      ringRound(a.save)
    end)

    it("TV-practice a rating picked on step 2 is Next; Save on step 4 is Next; nothing is saved; step 5 closes the window", function()
      start()
      goTo(2)
      fake.click(note().Statuses[1])
      assert.equals(3, step())
      fake.type(note().Field:GetEditBox(), "Healed us.")
      nextStep()
      fake.click(note().SaveButton)
      assert.equals(5, step())
      assert.equals(0, ns.Store.Count())
      assert.is_false(shown(note()))
    end)

    it("TV-practice Back from step 5 opens the practice window again", function()
      start()
      goTo(5)
      fake.click(callout().BackButton)
      assert.equals(4, step())
      assert.is_true(ns.NoteWindow.IsPractice())
    end)

    it("TV-practice the player closing the practice window on step 3 gets it back", function()
      start()
      goTo(3)
      fake.click(note().CloseButton)
      assert.is_true(ns.NoteWindow.IsPractice())
      assert.equals(3, step())
    end)

    it("TV-practice a real note open on step 2: it stays, the card asks to close it, no ring; its close opens the practice", function()
      start()
      env.SlashCmdList.PLAYERCODEX("Thrall Doomhammer")
      nextStep()
      assert.equals(2, step())
      assert.is_true(shown(note()))
      assert.is_false(ns.NoteWindow.IsPractice())
      assert.equals(BLOCKED, callout().Text:GetText())
      assert.is_false(ring():IsShown())
      fake.click(note().Statuses[1]) -- the player's own note: not the tour's step
      assert.equals(2, step())
      fake.click(note().CloseButton)
      local shown = fake.shownPopups() -- 1.1.2: the unsaved rating asks first; Discard closes
      assert.equals("PLAYERCODEX_DISCARD_CHANGES", shown[#shown].which)
      assert.is_false(ns.NoteWindow.IsPractice())
      fake.clickPopup(shown[#shown], 1)
      assert.is_true(ns.NoteWindow.IsPractice())
      assert.equals(TEXTS[2], callout().Text:GetText())
    end)
  end)

  -----------------------------------------------------------------------------
  describe("TV-list", function()
    it("TV-list step 7 opens the list and rings it; leaving the step closes it", function()
      start()
      goTo(7)
      assert.is_true(ns.ListWindow.IsShown())
      ringRound(ns.ListWindow.Frame())
      nextStep()
      assert.is_false(ns.ListWindow.IsShown())
    end)

    it("TV-list a list the player had open stays open after the step", function()
      start()
      ns.ListWindow.Open()
      goTo(8)
      assert.is_true(ns.ListWindow.IsShown())
    end)
  end)

  -----------------------------------------------------------------------------
  describe("TV-settings", function()
    it("TV-settings step 8 opens Player Codex's page and rings How ratings look", function()
      start()
      goTo(8)
      assert.is_true(settingsShown())
      assert.equals(ns.SettingsPanel.CategoryID(), fake.settings.current.ID)
      ringRound(ns.SettingsPanel.LookLabel())
    end)

    it("TV-settings Back from step 8 closes the settings the tour opened", function()
      start()
      goTo(8)
      fake.click(callout().BackButton)
      assert.is_false(settingsShown())
    end)

    it("TV-settings settings the player had open stay open", function()
      start()
      env.Settings.OpenToCategory(ns.SettingsPanel.CategoryID())
      goTo(8)
      fake.click(callout().BackButton)
      assert.is_true(settingsShown())
    end)
  end)

  -----------------------------------------------------------------------------
  describe("TV-combat", function()
    it("TV-combat combat on step 3 hides the card and the ring and closes the practice; its end brings step 3 back", function()
      start()
      goTo(3)
      fake.enterCombat()
      assert.is_false(shown(callout()))
      assert.is_false(ring():IsShown())
      assert.is_false(shown(note()))
      assert.equals(3, step())
      fake.leaveCombat()
      fake.flush()
      assert.is_true(shown(callout()))
      assert.equals(TITLES[3], callout().TitleText:GetText())
      assert.is_true(ns.NoteWindow.IsPractice())
      assert.equals(0, ns.Store.Count())
    end)

    it("TV-combat combat on step 8 closes the settings first; nothing is blocked", function()
      start()
      goTo(8)
      fake.enterCombat()
      assert.is_false(settingsShown())
      assert.equals(0, fake.blocked)
      fake.leaveCombat()
      fake.flush()
      assert.is_true(settingsShown())
    end)

    it("TV-combat a tour started in combat shows nothing until combat ends, then step 1", function()
      boot({ db = db() })
      fake.enterCombat()
      ns.Tour.Start()
      assert.equals(1, step())
      assert.is_true(callout() == nil or not callout():IsShown())
      fake.leaveCombat()
      fake.flush()
      assert.is_true(shown(callout()))
      assert.equals(TITLES[1], callout().TitleText:GetText())
    end)
  end)

  -----------------------------------------------------------------------------
  describe("TV-lock", function()
    it("TV-lock a restriction on step 3 hides the card, the ring and the practice; the unlock brings step 3 back", function()
      start()
      goTo(3)
      lock()
      assert.is_false(shown(callout()))
      assert.is_false(ring():IsShown())
      assert.is_false(shown(note()))
      assert.equals(3, step())
      unlock()
      assert.is_true(shown(callout()))
      assert.is_true(ns.NoteWindow.IsPractice())
      assert.equals(3, step())
    end)

    it("TV-lock locked: Next, Back, the close button, the menu and the feed read nothing and move nothing", function()
      start()
      goTo(2)
      lock()
      local spies = {}
      local function add(tbl, name) spies[#spies + 1] = { name, ui.spy(tbl, name) } end
      add(ns.Guard, "CanRead")
      add(ns.NoteWindow, "Anchors")
      add(ns.NoteWindow, "Open")
      add(ns.ListWindow, "Open")
      add(env, "InCombatLockdown")
      add(env.ChatFrame1, "GetRect")
      local before = { fake.secretCalls.issecretvalue, fake.secretCalls.canaccessvalue }
      local s, b = secret.new("string"), secret.new("boolean")
      for _, w in ipairs({ callout().NextButton, callout().BackButton, callout().CloseButton,
        ns.ExampleMenu.CodexEntry() }) do
        w:GetScript("OnClick")(w, s, b)
      end
      callout():GetScript("OnHide")(callout(), s)
      callout():GetScript("OnUpdate")(callout(), secret.new("number"))
      ns.Tour.Next()
      ns.Tour.Back()
      ns.Tour.Start()
      for _, sp in ipairs(spies) do assert.equals(0, sp[2].n, sp[1]) end
      assert.same(before, { fake.secretCalls.issecretvalue, fake.secretCalls.canaccessvalue })
      assert.equals(2, step())
      assert.same({}, ns.Guard.Errors())
    end)
  end)

  -----------------------------------------------------------------------------
  describe("TV-templates", function()
    for _, missing in ipairs({ { "GlowBoxTemplate" }, { "GlowBoxArrowTemplate" } }) do
      it("TV-templates without " .. missing[1] .. ": the card and the ring are tooltip boxes, no arrow, the tour runs", function()
        start(nil, { withoutTemplates = missing })
        assert.equals("TooltipBackdropTemplate", callout().template)
        assert.equals("TooltipBackdropTemplate", ring().template)
        assert.is_nil(callout().Arrow)
        goTo(8)
        nextStep()
        assert.is_nil(step())
      end)
    end
  end)
end)
