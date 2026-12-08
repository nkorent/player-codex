-- Onboarding (TASK-038; PRD-ONB-REQ-001..027, DESIGN.md Welcome Card and Callouts): the welcome
-- card (UI/Welcome.lua), the six-step tour (UI/Tour.lua) and the note window's event feed and
-- anchors it follows (NoteWindow.Subscribe, NoteWindow.Anchors). The whole TOC loads: the tour
-- follows the note window from every source (the player menu, the slash command, the list).
-- "At login" is the first PLAYER_ENTERING_WORLD, tried one frame later (enterWorld below):
-- ui.load fires only ADDON_LOADED and PLAYER_LOGIN.
-- Groups, one per task spec id: OB-auto, OB-card, OB-card-look, OB-skip, OB-restart, OB-pvp, and the
-- card's part of OB-lock and OB-combat-mouse. 1.1.0 (TASK-047) moved the tour's groups to tour_spec
-- (OB-anchor and OB-nofit as TV-place); the feed and the anchors are note_window_spec's NX10-NX16.
-- OB-widest and OB-settings-layout are in layout_spec.
local contained = require("spec.helpers.contained")
local design = require("spec.helpers.design")
local secret = require("spec.helpers.secret")
local style = require("spec.helpers.marker_style")
local ui = require("spec.helpers.ui")

local KEY = "thrall doomhammer"
local GAP, ARROW_DEEP, ARROW_HALF = 8, 21, 53 / 2 -- DESIGN.md Callouts; GlowBoxArrowTemplate 53 x 21
local SCREEN_W, SCREEN_H = 1024, 768
local STEP_TEXT = { -- 1.1.0 (TASK-047): the practice tour's texts; tour_spec has them all
  "Right-click any player and choose Codex Note. It works on names in chat, on portraits and in player lists. Try it here: click Codex Note.",
}
local PAUSED = "Paused while Blizzard restricts addons. Back when it ends."
local COMBAT = "Paused during combat. Back when it ends."

local function deepcopy(v)
  if type(v) ~= "table" then return v end
  local out = {}
  for k, x in pairs(v) do out[k] = deepcopy(x) end
  return out
end

local function overlap(a, b) return a[1] < b[3] and b[1] < a[3] and a[2] < b[4] and b[2] < a[4] end

-- The side of anchor a that rectangle c is on, and the distance between them across it.
local function facing(c, a)
  if c[1] >= a[3] then return "right", c[1] - a[3] end
  if c[3] <= a[1] then return "left", a[1] - c[3] end
  if c[2] >= a[4] then return "above", c[2] - a[4] end
  if c[4] <= a[2] then return "below", a[2] - c[4] end
  return nil, 0
end

local ROTATION = { right = 90, left = 270, above = 0, below = 180 }

describe("Onboarding", function()
  local ns, env, fake, T

  local function boot(opts)
    ns, env, fake = ui.load(opts or {})
    T = env.Enum.AddOnRestrictionType
  end
  local function enterWorld()
    fake.fire("PLAYER_ENTERING_WORLD")
    fake.flush()
  end
  local function card() return env.PlayerCodexWelcome end
  local function callout() return env.PlayerCodexCallout end
  local function noteFrame() return env.PlayerCodexNoteWindow end
  local function box() return noteFrame().Field:GetEditBox() end
  local function start()
    boot()
    enterWorld()
    fake.click(card().StartButton)
  end
  local function rect(w) return { fake.rect(w) } end
  local function lock()
    fake.changeRestriction(T.PvPMatch, true)
    fake.flush()
  end
  local function unlock()
    fake.changeRestriction(T.PvPMatch, false)
    fake.flush()
  end
  local function seen() return ns.Store.Setting("introSeen") end
  local function arrowShown() return callout().Arrow ~= nil and callout().Arrow:IsShown() end
  local function middle(r, across)
    if across then return (r[2] + r[4]) / 2 end
    return (r[1] + r[3]) / 2
  end

  -- NoteWindow.Open the way each source calls it.
  local FULL = "Thrall-Doomhammer" -- a Forever chat link's name
  local OPEN = {
    menu = function()
      local root = fake.openUnitPopup("FRIEND", { name = FULL })
      fake.clickMenu(root.elements[#root.elements])
    end,
    slash = function() env.SlashCmdList.PLAYERCODEX("Thrall Doomhammer") end,
    list = function()
      ns.Store.Save(KEY, { name = "Thrall Doomhammer", status = "positive", comment = "" })
      ns.ListWindow.Open()
      fake.click(env.PlayerCodexListWindow.ScrollBox:GetFrames()[1])
    end,
  }
  local open = OPEN.slash
  -- ChatFrame1 moved to l, b (w x h) with the target hidden; the tour restarted at step 1.
  local function chatAt(l, b, w, h)
    env.ChatFrame1:ClearAllPoints()
    env.ChatFrame1:SetPoint("BOTTOMLEFT", l, b)
    env.ChatFrame1:SetSize(w, h)
    ns.Tour.Start()
  end
  -- The callout's placement against anchor rectangle a: side and distance.
  local function placed(a) return facing(rect(callout()), a) end

  -----------------------------------------------------------------------------
  describe("OB-auto", function()
    it("OB-auto login with introSeen false: no card until the world is entered, then the card, once", function()
      boot({ login = false })
      local shows = ui.spy(ns.Welcome, "Show")
      fake.fire("ADDON_LOADED", "PlayerCodex", false)
      fake.fire("PLAYER_LOGIN")
      fake.flush()
      assert.is_nil(card())
      enterWorld()
      assert.is_true(card():IsShown())
      assert.equals(1, shows.n)
      enterWorld() -- a later loading screen
      fake.leaveCombat()
      fake.flush()
      assert.equals(1, shows.n)
    end)

    it("OB-auto with introSeen true: never", function()
      boot({ db = { version = 2, client = "forever", notes = {}, settings = { introSeen = true } } })
      enterWorld()
      unlock()
      fake.leaveCombat()
      fake.flush()
      assert.is_nil(card())
    end)

    it("OB-auto a restriction cycle before the world entry shows nothing; the entry then shows the card", function()
      boot()
      lock()
      unlock()
      assert.is_nil(card())
      enterWorld()
      assert.is_true(card():IsShown())
    end)

    it("OB-auto a locked login shows nothing until the unlock, then the card", function()
      boot({ login = false })
      fake.restrictions[T.PvPMatch] = true
      fake.fire("ADDON_LOADED", "PlayerCodex", false)
      fake.fire("PLAYER_LOGIN")
      enterWorld()
      assert.is_nil(card())
      unlock()
      assert.is_true(card():IsShown())
      assert.is_false(seen())
    end)

    it("OB-auto a login in combat shows nothing until PLAYER_REGEN_ENABLED, then the card", function()
      boot()
      fake.combat(true)
      enterWorld()
      assert.is_nil(card())
      fake.leaveCombat()
      assert.is_nil(card()) -- one frame later
      fake.flush()
      assert.is_true(card():IsShown())
    end)

    it("OB-auto an unreadable InCombatLockdown counts as combat", function()
      boot({ globals = { InCombatLockdown = function() return secret.new("boolean") end } })
      enterWorld()
      assert.is_nil(card())
    end)

    it("OB-auto the card hidden by a restriction is not restored while combat is on; PLAYER_REGEN_ENABLED restores it", function()
      boot()
      enterWorld()
      assert.is_true(card():IsShown())
      lock()
      fake.enterCombat()
      unlock() -- the restriction ends, combat does not
      assert.is_false(card():IsShown())
      assert.is_false(seen())
      fake.leaveCombat()
      assert.is_false(card():IsShown()) -- one frame later
      fake.flush()
      assert.is_true(card():IsShown())
      assert.is_false(seen())
    end)

    it("OB-auto a card that was skipped is not restored when combat ends", function()
      boot()
      enterWorld()
      fake.click(card().SkipButton)
      lock()
      fake.enterCombat()
      unlock()
      fake.leaveCombat()
      fake.flush()
      assert.is_false(card():IsShown())
    end)

    it("OB-auto entering combat never opens the card (seen, or after Skip)", function()
      boot({ db = { version = 2, client = "forever", notes = {}, settings = { introSeen = true } } })
      enterWorld()
      fake.enterCombat()
      fake.leaveCombat()
      fake.flush()
      assert.is_nil(card())
      boot()
      enterWorld()
      fake.click(card().SkipButton)
      fake.enterCombat()
      fake.flush()
      fake.leaveCombat()
      fake.flush()
      assert.is_false(card():IsShown())
    end)

    it("OB-auto card shown, combat, Start tour: card hidden, step 1 pending with no callout; PLAYER_REGEN_ENABLED shows it", function()
      boot()
      enterWorld()
      fake.enterCombat()
      fake.click(card().StartButton)
      assert.is_false(card():IsShown())
      assert.equals(1, ns.Tour.Step())
      assert.is_nil(callout())
      assert.is_false(seen())
      open() -- the feed waits with the step
      assert.equals(1, ns.Tour.Step())
      ns.NoteWindow.Close()
      fake.leaveCombat()
      fake.flush()
      assert.is_true(callout():IsShown())
      assert.equals(STEP_TEXT[1], callout().Text:GetText())
      assert.is_false(card():IsShown())
    end)

    it("OB-auto a tour running when combat starts hides and comes back at the same step after it (1.1.0)", function()
      start()
      fake.click(callout().NextButton)
      fake.enterCombat()
      assert.equals(2, ns.Tour.Step())
      assert.is_false(callout():IsShown())
      fake.leaveCombat()
      fake.flush()
      assert.is_true(callout():IsShown())
      assert.equals(2, ns.Tour.Step())
    end)
  end)

  -----------------------------------------------------------------------------
  describe("OB-card", function()
    local function rows()
      local c = card()
      local out = {}
      for _, name in ipairs({ "Kaelthorn", "Mirelle" }) do
        local fs = fake.find(function(w) return w.kind == "FontString" and w.text == name and w.parent == c end)
        out[#out + 1] = fs
      end
      return out
    end
    local function texture(row) -- the marker slot's texture on the name's line
      local c, n = card(), rect(row)
      return fake.find(function(w)
        return w.kind == "Texture" and w.parent == c and w.layer == "ARTWORK" and #w.points > 0
          and math.abs(select(4, fake.rect(w)) - (n[4] + 1)) < 1e-6
      end)
    end

    it("OB-card centred on the screen, not movable, keeping no position, 360 wide", function()
      boot()
      enterWorld()
      local c = card()
      assert.same({ "CENTER", env.UIParent, "CENTER", 0, 0 }, { c:GetPoint(1) })
      assert.equals(1, c:GetNumPoints())
      assert.is_false(c:IsMovable())
      local dont = false
      for _, call in ipairs(c.calls) do
        if call[1] == "SetDontSavePosition" and call[2] == true then dont = true end
      end
      assert.is_true(dont)
      assert.equals(360, c:GetWidth())
      assert.equals("PortraitFrameTemplate", c.template)
      assert.equals("Player Codex", c:GetTitleText():GetText())
    end)

    it("OB-card texts in the 320-unit column (20 in from each side); rows start 84 under the top", function()
      boot()
      enterWorld()
      local c = rect(card())
      for _, fs in ipairs(fake.findAll(function(w) return w.kind == "FontString" and w.parent == card() and w.text end)) do
        local r = rect(fs)
        assert.is_true(r[1] >= c[1] + 20 - 1e-6, fs.text)
        assert.is_true(r[3] <= c[3] - 20 + 1e-6, fs.text)
      end
      for _, row in ipairs(rows()) do assert.is_true(rect(row)[4] <= c[4] - 84 + 1e-6) end
    end)

    it("OB-card the title, the line, the two notes and the closing line from L; Not now then Start tour, 8 apart, 12 in", function()
      boot()
      enterWorld()
      local c = card()
      for _, s in ipairs({ "Don't get fooled twice.", "Took the caster ring as a rogue. Never group again.",
        "Stayed after the dungeon to help finish my quest.", "Next time they whisper you “inv”, you'll already know." }) do
        assert.is_truthy(fake.find(function(w) return w.parent == c and w.text == ns.L[s] end), s)
      end
      local startR, skipR, cr = rect(c.StartButton), rect(c.SkipButton), rect(c)
      assert.equals("Start tour", c.StartButton:GetText())
      assert.equals("Not now", c.SkipButton:GetText()) -- 1.1.0 (TASK-047)
      assert.near(8, startR[1] - skipR[3], 1e-6) -- 1.1.1: the main action on the far right
      assert.near(cr[3] - 12, startR[3], 1e-6)
      assert.near(cr[2] + 12, startR[2], 1e-6)
      assert.near(skipR[2], startR[2], 1e-6)
      assert.is_true(c.StartButton:GetWidth() >= 84 and c.SkipButton:GetWidth() >= 84)
    end)

    for _, mode in ipairs(style.MODES) do
      it("OB-card " .. mode[1] .. ": each row in two columns, the slot and the name first, the note 144 in; both names after one marker column", function()
        boot()
        style.set(ns, mode[2], mode[3])
        style.custom(ns, { positive = "Good", neutral = "", negative = "Bad" })
        enterWorld()
        local c = rect(card())
        local nameLeft
        for i, row in ipairs(rows()) do
          local status = i == 1 and "negative" or "positive"
          local tex = texture(row)
          assert.is_truthy(tex, "the slot's texture on row " .. i)
          local t = rect(tex)
          assert.near(c[1] + 20, t[1], 1e-6)
          assert.equals(mode[2], tex:IsShown())
          local word = fake.find(function(w)
            return w.kind == "FontString" and w.parent == card() and w.font == "GameFontNormalSmall" and w:IsShown()
              and w.text == (status == "negative" and "Bad" or "Good")
          end)
          assert.equals(mode[3], word ~= nil)
          local n = rect(row)
          nameLeft = nameLeft or n[1]
          assert.near(nameLeft, n[1], 1e-6) -- one marker column for both rows
          assert.is_true(n[1] > t[1])
          local note = fake.find(function(w)
            return w.kind == "FontString" and w.parent == card() and w.text == ns.L[i == 1
              and "Took the caster ring as a rogue. Never group again."
              or "Stayed after the dungeon to help finish my quest."]
          end)
          assert.near(c[1] + 20 + 144, rect(note)[1], 1e-6)
          assert.is_false(overlap(n, rect(note)))
        end
        -- the column: the wider slot, then 4
        local wide = 0
        for _, row in ipairs(rows()) do
          local tex, w = texture(row), 0
          if tex:IsShown() then w = 16 end
          local status = row.text == "Kaelthorn" and "Bad" or "Good"
          local word = fake.find(function(x) return x.parent == card() and x.text == status and x:IsShown() end)
          if word then w = w + (tex:IsShown() and 2 or 0) + word:GetStringWidth() end
          wide = math.max(wide, w)
        end
        assert.near(c[1] + 20 + wide + 4, nameLeft, 1e-6)
      end)
    end

    it("OB-card in deDE the names read Kaelthorn and Mirelle", function()
      boot({ locale = "deDE" })
      enterWorld()
      local r = rows()
      assert.is_truthy(r[1])
      assert.is_truthy(r[2])
    end)
  end)

  -----------------------------------------------------------------------------
  describe("OB-card-look", function()
    local function find(text)
      return fake.find(function(w) return w.kind == "FontString" and w.parent == card() and w.text == text end)
    end

    it("OB-card-look the heading GameFontNormalLarge (its own gold), the notes and the closing line GameFontHighlight (its own white)", function()
      boot()
      enterWorld()
      local h = find("Don't get fooled twice.")
      assert.equals("GameFontNormalLarge", h:GetFontObject())
      assert.is_nil(h.textColor)
      for _, s in ipairs({ "Took the caster ring as a rogue. Never group again.",
        "Stayed after the dungeon to help finish my quest.", "Next time they whisper you “inv”, you'll already know." }) do
        assert.equals("GameFontHighlight", find(s):GetFontObject(), s)
        assert.is_nil(find(s).textColor, s)
      end
    end)

    it("OB-card-look the names in RAID_CLASS_COLORS.ROGUE and .PRIEST, read again at each show", function()
      boot()
      enterWorld()
      local rogue, priest = env.RAID_CLASS_COLORS.ROGUE, env.RAID_CLASS_COLORS.PRIEST
      assert.same({ rogue.r, rogue.g, rogue.b }, { find("Kaelthorn"):GetTextColor() })
      assert.same({ priest.r, priest.g, priest.b }, { find("Mirelle"):GetTextColor() })
      rogue.r, rogue.g, rogue.b = 0.1, 0.2, 0.3
      priest.r, priest.g, priest.b = 0.4, 0.5, 0.6
      ns.Welcome.Hide()
      ns.Welcome.Show()
      assert.same({ 0.1, 0.2, 0.3 }, { find("Kaelthorn"):GetTextColor() })
      assert.same({ 0.4, 0.5, 0.6 }, { find("Mirelle"):GetTextColor() })
    end)

    it("OB-card-look the markers in their status hues (DESIGN.md tokens)", function()
      boot()
      style.set(ns, false, true)
      enterWorld()
      local bad = find(ns.L["Bad@@rating word"])
      local good = find(ns.L["Good@@rating word"])
      assert.same(style.BYTES.negative, style.bytes(bad:GetTextColor()))
      assert.same(style.BYTES.positive, style.bytes(good:GetTextColor()))
      assert.equals("ffffff", design.color("highlight-white"))
    end)

    it("OB-card-look the card and the callout are each in UISpecialFrames once (1.1.0: Escape ends the tour); its text GameFontHighlight", function()
      start()
      local n, c = 0, 0
      for _, name in ipairs(env.UISpecialFrames) do
        if name == "PlayerCodexWelcome" then n = n + 1 end
        if name == "PlayerCodexCallout" then c = c + 1 end
      end
      assert.equals(1, n)
      assert.equals(1, c)
      assert.equals("GameFontHighlight", callout().Text:GetFontObject())
      assert.is_nil(callout().Text.textColor)
      ns.Welcome.Show()
      ns.Welcome.Show()
      n = 0
      for _, name in ipairs(env.UISpecialFrames) do if name == "PlayerCodexWelcome" then n = n + 1 end end
      assert.equals(1, n)
    end)
  end)

  -----------------------------------------------------------------------------
  describe("OB-skip", function()
    it("OB-skip the card's Skip sets introSeen and starts no tour", function()
      boot()
      enterWorld()
      fake.click(card().SkipButton)
      assert.is_false(card():IsShown())
      assert.is_true(seen())
      assert.is_nil(ns.Tour.Step())
    end)

    it("OB-skip the card's close button sets introSeen, also in combat (our own handler, not HideUIPanel)", function()
      boot()
      enterWorld()
      fake.combat(true)
      fake.click(card().CloseButton)
      assert.is_false(card():IsShown())
      assert.is_true(seen())
      assert.equals(0, fake.blocked)
    end)

    it("OB-skip Escape hides the card and sets introSeen", function()
      boot()
      enterWorld()
      assert.equals("window", fake.escape())
      assert.is_false(card():IsShown())
      assert.is_true(seen())
      assert.is_nil(ns.Tour.Step())
    end)

    it("OB-skip the card's OnHide while the card is still shown (the UI hidden around it, Alt+Z) records nothing", function()
      boot()
      enterWorld()
      card():GetScript("OnHide")(card())
      assert.is_true(card():IsShown())
      assert.is_false(seen())
    end)

    it("OB-skip Start tour leaves introSeen false", function()
      start()
      assert.is_false(card():IsShown())
      assert.is_false(seen())
      assert.equals(1, ns.Tour.Step())
    end)

    -- 1.1.0: every step's close button ends the tour as seen, also in combat (TV-close has the rest)
    for step = 1, 8 do
      it("OB-skip the callout's close button on step " .. step .. " ends the tour and sets introSeen, also in combat", function()
        start()
        for _ = 2, step do fake.click(callout().NextButton) end
        assert.equals(step, ns.Tour.Step())
        fake.combat(true)
        fake.click(callout().CloseButton)
        assert.is_nil(ns.Tour.Step())
        assert.is_false(callout():IsShown())
        assert.is_true(seen())
        assert.equals(0, fake.blocked)
      end)
    end

  end)

  -----------------------------------------------------------------------------
  describe("OB-restart", function()
    local function done()
      start()
      fake.click(callout().CloseButton)
      assert.is_true(seen())
    end
    local function settingsButton()
      fake.settings.open()
      fake.settings.select(fake.settings.added[1])
      fake.flush()
      return env.PlayerCodexSettingsTour
    end

    it("OB-restart after the tour was seen, the settings button starts step 1", function()
      done()
      fake.click(settingsButton())
      assert.equals(1, ns.Tour.Step())
      assert.is_true(callout():IsShown())
    end)

    it("OB-restart /charactercodex tour starts step 1 and prints nothing", function()
      done()
      local n = #fake.out
      env.SlashCmdList.PLAYERCODEX("tour")
      assert.equals(1, ns.Tour.Step())
      assert.equals(n, #fake.out)
    end)

    it("OB-restart each closes the card when it is shown", function()
      boot()
      enterWorld()
      env.SlashCmdList.PLAYERCODEX("tour")
      assert.is_false(card():IsShown())
      assert.is_false(seen())
      boot()
      enterWorld()
      fake.click(settingsButton())
      assert.is_false(card():IsShown())
      assert.equals(1, ns.Tour.Step())
    end)

    it("OB-restart locked: the button disabled with the restriction reason and a Disabled Grey label; the command prints it and starts nothing", function()
      done()
      local b = settingsButton()
      lock()
      assert.is_false(b:IsEnabled())
      assert.equals("GameFontDisable", b.Text:GetFontObject())
      fake.hover(b)
      assert.equals(PAUSED, fake.tooltip.lines[1][1])
      fake.click(b)
      env.SlashCmdList.PLAYERCODEX("tour")
      assert.matches(PAUSED, fake.out[#fake.out], 1, true)
      assert.is_nil(ns.Tour.Step())
    end)

    it("OB-restart in combat: disabled with the combat reason; the command prints it and starts nothing; both end: enabled again", function()
      done()
      local b = settingsButton()
      fake.enterCombat()
      fake.flush()
      assert.is_false(b:IsEnabled())
      fake.hover(b)
      assert.equals(COMBAT, fake.tooltip.lines[1][1])
      env.SlashCmdList.PLAYERCODEX("tour")
      assert.matches(COMBAT, fake.out[#fake.out], 1, true)
      assert.is_nil(ns.Tour.Step())
      fake.leaveCombat()
      fake.flush()
      assert.is_true(b:IsEnabled())
      assert.equals("GameFontNormal", b.Text:GetFontObject())
      fake.click(b)
      assert.equals(1, ns.Tour.Step())
    end)

    it("OB-restart the help prints the tour line", function()
      boot()
      env.SlashCmdList.PLAYERCODEX(42) -- not text: the help
      local found = false
      for _, line in ipairs(fake.out) do
        if line == "  /charactercodex tour: show the tour again" then found = true end
      end
      assert.is_true(found)
    end)
  end)

  -----------------------------------------------------------------------------
  -- The card never opens in a battleground or an arena (the owner's anti-goal): the PvPMatch
  -- restriction is not the only guard. IsInInstance() returns inInstance, instanceType
  -- (PartyUtil.lua:100-101 reads "pvp" and "arena").
  describe("OB-pvp", function()
    for _, kind in ipairs({ "pvp", "arena" }) do
      it("OB-pvp in " .. kind .. " the card does not open, though no restriction is on; it stays due for the next world entry", function()
        boot()
        fake.instanceType = kind
        enterWorld()
        assert.is_nil(card())
        fake.instanceType = "none"
        enterWorld()
        assert.is_true(card():IsShown())
        assert.is_false(seen())
      end)
    end

    for _, kind in ipairs({ "none", "party", "raid", "scenario" }) do
      it("OB-pvp in " .. kind .. " the card opens as before", function()
        boot()
        fake.instanceType = kind
        enterWorld()
        assert.is_true(card():IsShown())
      end)
    end

    it("OB-pvp the restriction ending inside the battleground shows no card; leaving it does", function()
      boot()
      fake.instanceType = "pvp"
      lock()
      enterWorld()
      unlock()
      assert.is_nil(card())
      fake.instanceType = "none"
      enterWorld()
      assert.is_true(card():IsShown())
    end)

    it("OB-pvp combat ending inside the battleground shows no card", function()
      boot()
      fake.combat(true)
      fake.instanceType = "arena"
      enterWorld()
      fake.leaveCombat()
      fake.flush()
      assert.is_nil(card())
    end)

    it("OB-pvp the card hidden by a restriction is not restored inside a battleground", function()
      boot()
      enterWorld()
      lock()
      fake.instanceType = "pvp"
      unlock()
      assert.is_false(card():IsShown())
      assert.is_false(seen())
    end)

    it("OB-pvp the card hidden by a restriction stays hidden through world entries inside a battleground, and comes back after", function()
      boot()
      enterWorld()
      lock()
      fake.instanceType = "pvp"
      unlock()
      enterWorld()
      assert.is_false(card():IsShown())
      fake.instanceType = "none"
      enterWorld()
      assert.is_true(card():IsShown())
      assert.is_false(seen())
    end)

    it("OB-pvp an unreadable instance type counts as a battleground: nothing shown, the card still due", function()
      boot({ globals = { IsInInstance = function() return true, secret.new("string") end } })
      enterWorld()
      assert.is_nil(card())
      env.IsInInstance = function() return false, "none" end
      enterWorld()
      assert.is_true(card():IsShown())
    end)

    it("OB-pvp an IsInInstance that raises counts as a battleground, without an error", function()
      boot({ globals = { IsInInstance = function() error("boom") end } })
      enterWorld()
      assert.is_nil(card())
      assert.same({}, env.errors)
    end)

    it("OB-pvp an IsInInstance that returns no type counts as a battleground", function()
      boot({ globals = { IsInInstance = function() end } })
      enterWorld()
      assert.is_nil(card())
    end)

    it("OB-pvp a tour started by hand is not blocked by the instance check", function()
      boot()
      fake.instanceType = "party"
      enterWorld()
      ns.Tour.Start()
      assert.is_true(callout():IsShown())
    end)
  end)

  -----------------------------------------------------------------------------
  -- The card's own part of OB-lock and OB-combat-mouse (Welcome.lua onGuardChange, show,
  -- Welcome.SetMouse), back from before 1.1.0's trim; the tour's part is in tour_spec.
  describe("OB-lock", function()
    it("OB-lock the card hides while locked and comes back as it was, introSeen untouched", function()
      boot()
      enterWorld()
      lock()
      assert.is_false(card():IsShown())
      assert.is_false(seen())
      unlock()
      assert.is_true(card():IsShown())
      assert.is_false(seen())
    end)

    it("OB-lock the card comes back redrawn: a colour changed while locked shows on the unlock", function()
      boot()
      enterWorld()
      lock()
      local rogue = env.RAID_CLASS_COLORS.ROGUE
      rogue.r, rogue.g, rogue.b = 0.1, 0.2, 0.3
      unlock()
      local name = fake.find(function(w) return w.kind == "FontString" and w.parent == card() and w.text == "Kaelthorn" end)
      assert.same({ 0.1, 0.2, 0.3 }, { name:GetTextColor() })
    end)

    it("OB-lock a skipped card stays hidden after a restriction cycle", function()
      boot()
      enterWorld()
      fake.click(card().SkipButton)
      lock()
      unlock()
      assert.is_false(card():IsShown())
    end)
  end)

  -----------------------------------------------------------------------------
  describe("OB-combat-mouse", function()
    it("OB-combat-mouse the card: mouse off from the start of combat, on again when it ends", function()
      boot()
      enterWorld()
      assert.is_true(card():IsMouseEnabled())
      fake.enterCombat()
      assert.is_false(card():IsMouseEnabled())
      assert.is_true(card():IsShown())
      fake.leaveCombat()
      assert.is_true(card():IsMouseEnabled())
    end)

    it("OB-combat-mouse the card's buttons still work in combat", function()
      boot()
      enterWorld()
      fake.enterCombat()
      fake.click(card().SkipButton)
      assert.is_false(card():IsShown())
      assert.is_true(seen())
    end)

    it("OB-combat-mouse a card drawn while combat is on takes no mouse", function()
      boot()
      fake.combat(true)
      ns.Welcome.Show()
      assert.is_true(card():IsShown())
      assert.is_false(card():IsMouseEnabled())
    end)

    it("OB-combat-mouse combat before any frame exists raises nothing", function()
      boot()
      fake.enterCombat()
      fake.leaveCombat()
      assert.same({}, env.errors)
    end)
  end)
end)
