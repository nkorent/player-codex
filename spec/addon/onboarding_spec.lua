-- Onboarding (TASK-038; PRD-ONB-REQ-001..027, DESIGN.md Welcome Card and Callouts): the welcome
-- card (UI/Welcome.lua), the six-step tour (UI/Tour.lua) and the note window's event feed and
-- anchors it follows (NoteWindow.Subscribe, NoteWindow.Anchors). The whole TOC loads: the tour
-- follows the note window from every source (the player menu, the slash command, the list).
-- "At login" is the first PLAYER_ENTERING_WORLD, tried one frame later (enterWorld below):
-- ui.load fires only ADDON_LOADED and PLAYER_LOGIN.
-- Groups, one per task spec id: OB-auto, OB-card, OB-card-look, OB-flow, OB-back, OB-skip,
-- OB-lock, OB-reload, OB-anchor, OB-nofit, OB-layer, OB-callout-buttons, OB-restart,
-- OB-templates, OB-pvp, OB-combat-mouse. OB-widest and OB-settings-layout are in layout_spec.
local contained = require("spec.helpers.contained")
local design = require("spec.helpers.design")
local secret = require("spec.helpers.secret")
local style = require("spec.helpers.marker_style")
local ui = require("spec.helpers.ui")

local KEY = "thrall doomhammer"
local GAP, ARROW_DEEP, ARROW_HALF = 8, 21, 53 / 2 -- DESIGN.md Callouts; GlowBoxArrowTemplate 53 x 21
local SCREEN_W, SCREEN_H = 1024, 768
local STEP_TEXT = {
  "Right-click any player, a name in chat or their portrait, and choose Codex Note.",
  "Pick how you rate them.",
  "Write what you want to remember.",
  "Done? Save.",
  "Their rating now shows next to their name in chat. Hover the name to read your note. All notes: /charactercodex. Settings: Options → AddOns → Player Codex.",
  "It works in the Group Finder, /who, Recent Allies and your guild list too, and in every right-click menu. In PvP matches and while Blizzard restricts addons, ratings pause and come back when it ends.", -- TASK-044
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
      boot({ db = { version = 1, client = "forever", notes = {}, settings = { introSeen = true } } })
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
      boot({ db = { version = 1, client = "forever", notes = {}, settings = { introSeen = true } } })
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

    it("OB-auto a tour already running continues through combat", function()
      start()
      open()
      fake.enterCombat()
      fake.click(noteFrame().Statuses[1])
      assert.equals(3, ns.Tour.Step())
      assert.is_true(callout():IsShown())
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

    it("OB-card the title, the line, the two notes and the closing line from L; Start tour then Skip, 8 apart, 12 in", function()
      boot()
      enterWorld()
      local c = card()
      for _, s in ipairs({ "Don't get fooled twice.", "Took the caster ring as a rogue. Never group again.",
        "Stayed after the dungeon to help finish my quest.", "Next time they whisper you “inv”, you'll already know." }) do
        assert.is_truthy(fake.find(function(w) return w.parent == c and w.text == ns.L[s] end), s)
      end
      local startR, skipR, cr = rect(c.StartButton), rect(c.SkipButton), rect(c)
      assert.equals("Start tour", c.StartButton:GetText())
      assert.equals("Skip", c.SkipButton:GetText())
      assert.near(8, skipR[1] - startR[3], 1e-6)
      assert.near(cr[3] - 12, skipR[3], 1e-6)
      assert.near(cr[2] + 12, skipR[2], 1e-6)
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

    it("OB-card-look the card is in UISpecialFrames once; the callout never is; its text GameFontHighlight", function()
      start()
      local n = 0
      for _, name in ipairs(env.UISpecialFrames) do
        if name == "PlayerCodexWelcome" then n = n + 1 end
        assert.is_true(name ~= "PlayerCodexCallout")
      end
      assert.equals(1, n)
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
  describe("OB-flow", function()
    for _, source in ipairs({ "menu", "slash", "list" }) do
      it("OB-flow from the " .. source .. ": open 1 -> 2, status 3, typing 4, Save 5, Next 6, Okay ends and sets introSeen", function()
        start()
        assert.equals(1, ns.Tour.Step())
        assert.equals(STEP_TEXT[1], callout().Text:GetText())
        OPEN[source]()
        assert.equals(2, ns.Tour.Step())
        assert.equals(STEP_TEXT[2], callout().Text:GetText())
        fake.click(noteFrame().Statuses[3])
        assert.equals(3, ns.Tour.Step())
        assert.equals(STEP_TEXT[3], callout().Text:GetText())
        fake.type(box(), "ninja")
        assert.equals(4, ns.Tour.Step())
        assert.equals(STEP_TEXT[4], callout().Text:GetText())
        fake.click(noteFrame().SaveButton)
        assert.equals(5, ns.Tour.Step())
        assert.equals(STEP_TEXT[5], callout().Text:GetText())
        assert.is_false(seen())
        fake.click(callout().NextButton)
        assert.equals(6, ns.Tour.Step())
        assert.equals(STEP_TEXT[6], callout().Text:GetText())
        fake.click(callout().OkayButton)
        assert.is_nil(ns.Tour.Step())
        assert.is_false(callout():IsShown())
        assert.is_true(seen())
      end)
    end

    it("OB-flow Next on step 3 goes to 4; the events of other steps are ignored", function()
      start()
      fake.click(noteFrame() and noteFrame().SaveButton or env.UIParent) -- no window yet: nothing
      open()
      fake.type(box(), "early") -- typing on step 2: ignored
      assert.equals(2, ns.Tour.Step())
      fake.click(noteFrame().Statuses[1])
      fake.click(noteFrame().Statuses[2]) -- another status on step 3: ignored
      assert.equals(3, ns.Tour.Step())
      fake.click(callout().NextButton)
      assert.equals(4, ns.Tour.Step())
      fake.type(box(), "late") -- typing on 4: ignored
      assert.equals(4, ns.Tour.Step())
      open() -- reopening the shown key on 4: ignored
      assert.equals(4, ns.Tour.Step())
    end)

    it("OB-flow each step's anchor: 1 the chat frame, 2 the status row, 3 the comment's inset, 4 Save, 5 the chat frame, 6 the centre", function()
      start()
      local depth = GAP + ARROW_DEEP
      local function at(anchor)
        local side, d = placed(rect(anchor))
        assert.is_truthy(side)
        assert.near(depth, d, 1e-6)
        assert.is_true(arrowShown())
      end
      at(env.ChatFrame1)
      open()
      local a = ns.NoteWindow.Anchors()
      at(a.statuses)
      fake.click(noteFrame().Statuses[1])
      at(a.comment)
      fake.click(callout().NextButton)
      at(a.save)
      fake.click(noteFrame().SaveButton)
      at(env.ChatFrame1)
      fake.click(callout().NextButton)
      local c = rect(callout())
      assert.near((SCREEN_W - (c[3] - c[1])) / 2, c[1], 1e-6)
      assert.near((SCREEN_H - (c[4] - c[2])) / 2, c[2], 1e-6)
      assert.is_false(arrowShown())
    end)

    it("OB-flow Next shows only on steps 3 and 5, Okay alone on step 6", function()
      start()
      local shown = {}
      local function snap()
        shown[#shown + 1] = { callout().NextButton:IsShown(), callout().SkipButton:IsShown(), callout().OkayButton:IsShown() }
      end
      snap()
      open(); snap()
      fake.click(noteFrame().Statuses[1]); snap()
      fake.click(callout().NextButton); snap()
      fake.click(noteFrame().SaveButton); snap()
      fake.click(callout().NextButton); snap()
      assert.same({ { false, true, false }, { false, true, false }, { true, true, false }, { false, true, false },
        { true, true, false }, { false, false, true } }, shown)
    end)

    describe("the feed (NoteWindow.Subscribe)", function()
      local heard
      local function listen()
        heard = {}
        ns.NoteWindow.Subscribe(function(event) heard[#heard + 1] = event end)
      end

      it("OB-flow Anchors() is nil before the first Open, then the status row, the inset and Save, a new table each call", function()
        boot()
        assert.is_nil(ns.NoteWindow.Anchors())
        open()
        local a = ns.NoteWindow.Anchors()
        assert.equals(noteFrame().SaveButton, a.save)
        assert.equals(noteFrame().Field:GetParent(), a.comment)
        local s, first, last = rect(a.statuses), rect(noteFrame().Statuses[1]), rect(noteFrame().Statuses[3])
        assert.same({ first[1], last[2], last[3], first[4] }, s)
        assert.is_false(a.statuses.mouse == true)
        a.save = nil
        assert.equals(noteFrame().SaveButton, ns.NoteWindow.Anchors().save)
      end)

      it("OB-flow a first Open of a stored note sends exactly open (no type for its SetText, no close for the build's hide)", function()
        boot({ db = { version = 1, client = "forever", settings = { introSeen = true },
          notes = { [KEY] = { name = "Thrall Doomhammer", status = "negative", comment = "Ninja", created = 1, updated = 1,
            source = "codex" } } } })
        listen()
        open()
        assert.same({ "open" }, heard)
      end)

      it("OB-flow reopening the shown key sends open; a status click status; typing type; Save save then close; Cancel close", function()
        boot()
        listen()
        open()
        open()
        fake.click(noteFrame().Statuses[1])
        fake.type(box(), "x")
        fake.click(noteFrame().SaveButton)
        open()
        fake.click(noteFrame().CancelButton)
        assert.same({ "open", "open", "status", "type", "save", "close", "open", "close" }, heard)
      end)

      it("OB-flow a refused save sends nothing and keeps the window", function()
        boot()
        listen()
        open()
        local real = ns.Store.Save
        ns.Store.Save = function() return false end
        fake.click(noteFrame().SaveButton)
        ns.Store.Save = real
        assert.same({ "open" }, heard)
        assert.is_true(noteFrame():IsShown())
      end)

      it("OB-flow the window's OnHide while it is still shown (the UI hidden around it, Alt+Z) sends nothing", function()
        boot()
        listen()
        open()
        noteFrame():GetScript("OnHide")(noteFrame())
        assert.same({ "open" }, heard)
      end)

      it("OB-flow a subscriber that throws stops neither the window nor the next subscriber", function()
        boot()
        local bad = {}
        function bad.cb() end
        ns.NoteWindow.Subscribe(function(event) bad.cb(event) end)
        listen()
        contained.assert_contained(function() open() end, { ns = ns, env = env, fail = { { bad, "cb" } } })
        assert.same({ "open" }, heard)
        assert.is_true(noteFrame():IsShown())
      end)

      it("OB-flow Subscribe ignores what is not a function", function()
        boot()
        ns.NoteWindow.Subscribe("nope")
        ns.NoteWindow.Subscribe(nil)
        open()
        assert.is_true(noteFrame():IsShown())
      end)
    end)
  end)

  -----------------------------------------------------------------------------
  describe("OB-back", function()
    local CLOSES = {
      Cancel = function() fake.click(noteFrame().CancelButton) end,
      Escape = function() fake.escape() end,
      ["the close button"] = function() fake.click(noteFrame().CloseButton) end,
    }
    local TO = {
      [2] = function() open() end,
      [3] = function() open(); fake.click(noteFrame().Statuses[1]) end,
      [4] = function() open(); fake.click(noteFrame().Statuses[1]); fake.click(callout().NextButton) end,
    }
    for step = 2, 4 do
      for how, close in pairs(CLOSES) do
        it(("OB-back %s on step %d returns to step 1, the callout on the chat frame again"):format(how, step), function()
          start()
          TO[step]()
          assert.equals(step, ns.Tour.Step())
          close()
          assert.is_false(noteFrame():IsShown())
          assert.equals(1, ns.Tour.Step())
          assert.equals(STEP_TEXT[1], callout().Text:GetText())
          assert.near(GAP + ARROW_DEEP, select(2, placed(rect(env.ChatFrame1))), 1e-6)
        end)
      end
    end

    it("OB-back the close a save causes on step 4 leaves step 5", function()
      start()
      TO[4]()
      fake.click(noteFrame().SaveButton)
      assert.is_false(noteFrame():IsShown())
      assert.equals(5, ns.Tour.Step())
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

    local TO = {
      function() end,
      function() open() end,
      function() open(); fake.click(noteFrame().Statuses[1]) end,
      function() open(); fake.click(noteFrame().Statuses[1]); fake.click(callout().NextButton) end,
      function() open(); fake.click(noteFrame().Statuses[1]); fake.click(callout().NextButton); fake.click(noteFrame().SaveButton) end,
      function()
        open(); fake.click(noteFrame().Statuses[1]); fake.click(callout().NextButton); fake.click(noteFrame().SaveButton)
        fake.click(callout().NextButton)
      end,
    }
    for step = 1, 6 do
      if step <= 5 then
        it("OB-skip the callout's Skip on step " .. step .. " ends the tour and sets introSeen", function()
          start()
          TO[step]()
          assert.equals(step, ns.Tour.Step())
          fake.click(callout().SkipButton)
          assert.is_nil(ns.Tour.Step())
          assert.is_false(callout():IsShown())
          assert.is_true(seen())
        end)
      end
      it("OB-skip the callout's close button on step " .. step .. " ends the tour and sets introSeen, also in combat", function()
        start()
        TO[step]()
        fake.combat(true)
        fake.click(callout().CloseButton)
        assert.is_nil(ns.Tour.Step())
        assert.is_false(callout():IsShown())
        assert.is_true(seen())
        assert.equals(0, fake.blocked)
      end)
    end

    it("OB-skip Tour.Stop() without true ends the tour and records nothing", function()
      start()
      ns.Tour.Stop()
      assert.is_nil(ns.Tour.Step())
      assert.is_false(callout():IsShown())
      assert.is_false(seen())
      ns.Tour.Stop(true)
      assert.is_true(seen())
    end)
  end)

  -----------------------------------------------------------------------------
  describe("OB-lock", function()
    it("OB-lock a restriction on step 2 hides the callout; the unlock shows the same step", function()
      start()
      open()
      lock()
      assert.is_false(callout():IsShown())
      assert.equals(2, ns.Tour.Step())
      unlock()
      assert.is_true(callout():IsShown())
      assert.equals(2, ns.Tour.Step())
      assert.equals(STEP_TEXT[2], callout().Text:GetText())
    end)

    it("OB-lock the feed is ignored while locked: a status click on step 2 does not advance", function()
      start()
      open()
      lock()
      fake.click(noteFrame().Statuses[1]) -- the note window runs while locked (SAFE-009)
      assert.equals(2, ns.Tour.Step())
      unlock()
      assert.equals(2, ns.Tour.Step())
    end)

    for step = 2, 4 do
      it("OB-lock on step " .. step .. ", the note window closed meanwhile: the unlock shows step 1", function()
        start()
        open()
        if step >= 3 then fake.click(noteFrame().Statuses[1]) end
        if step >= 4 then fake.click(callout().NextButton) end
        assert.equals(step, ns.Tour.Step())
        lock()
        ns.NoteWindow.Close()
        unlock()
        assert.equals(1, ns.Tour.Step())
        assert.is_true(callout():IsShown())
        assert.equals(STEP_TEXT[1], callout().Text:GetText())
      end)
    end

    it("OB-lock on step 5 the closed window keeps step 5", function()
      start()
      open()
      fake.click(noteFrame().Statuses[1])
      fake.click(callout().NextButton)
      fake.click(noteFrame().SaveButton)
      lock()
      unlock()
      assert.equals(5, ns.Tour.Step())
      assert.is_true(callout():IsShown())
    end)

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

    it("OB-lock a step waiting for combat waits through a restriction too", function()
      boot()
      enterWorld()
      fake.enterCombat()
      fake.click(card().StartButton)
      lock()
      unlock()
      assert.is_nil(callout())
      fake.leaveCombat()
      fake.flush()
      assert.is_true(callout():IsShown())
      assert.equals(1, ns.Tour.Step())
    end)

    it("OB-lock Start tour, then a restriction cycle: the card stays hidden, the tour runs on", function()
      start()
      assert.equals(1, ns.Tour.Step())
      lock()
      unlock()
      assert.is_false(card():IsShown())
      assert.equals(1, ns.Tour.Step())
      assert.is_true(callout():IsShown())
      assert.equals(STEP_TEXT[1], callout().Text:GetText())
    end)

    it("OB-lock a step waiting for combat when combat ends while locked: the unlock shows it, and the feed advances it", function()
      boot()
      enterWorld()
      fake.enterCombat()
      fake.click(card().StartButton)
      lock()
      fake.leaveCombat() -- swallowed: nothing is read while locked
      fake.flush()
      assert.is_nil(callout())
      unlock()
      assert.equals(1, ns.Tour.Step())
      assert.is_true(callout():IsShown())
      assert.equals(STEP_TEXT[1], callout().Text:GetText())
      open()
      assert.equals(2, ns.Tour.Step())
    end)

    it("OB-lock a card due when combat ends while locked: the unlock shows it", function()
      boot()
      fake.combat(true)
      enterWorld()
      assert.is_nil(card())
      lock()
      fake.leaveCombat()
      fake.flush()
      assert.is_nil(card())
      unlock()
      assert.is_true(card():IsShown())
      assert.is_false(seen())
    end)

    it("OB-lock Start, Show and the card's buttons do nothing while locked", function()
      boot()
      enterWorld()
      lock()
      ns.Tour.Start()
      assert.is_nil(ns.Tour.Step())
      ns.Welcome.Show()
      assert.is_false(card():IsShown())
      fake.restrictions[T.PvPMatch] = false -- a provisional unlock the card has not heard yet
      card():Show()
      fake.restrictions[T.PvPMatch] = true
      fake.click(card().StartButton)
      fake.click(card().SkipButton)
      assert.is_nil(ns.Tour.Step())
      assert.is_false(seen())
    end)

    -- SAFE-009 proof: with Guard.IsChatLocked() true, every entry point, called with typed secret
    -- sentinels, reads no game value and no anchor; the positive control shows the same spies see
    -- the reads when unlocked.
    describe("the locked short-circuit proof", function()
      local subscribers, feed, spies

      local function prepare()
        boot({ login = false })
        local onChange = ui.spy(ns.Guard, "OnChange")
        local subscribe = ui.spy(ns.NoteWindow, "Subscribe")
        fake.fire("ADDON_LOADED", "PlayerCodex", false)
        fake.fire("PLAYER_LOGIN")
        enterWorld()
        ns.Welcome.Show() -- built, its subscriber taken
        fake.click(card().StartButton)
        open()
        assert.equals(2, ns.Tour.Step())
        subscribers = {}
        for _, call in ipairs(onChange.calls) do subscribers[#subscribers + 1] = call[1] end
        feed = subscribe.calls[1][1]
      end

      local function spyAll()
        spies = {}
        local statusRow = ns.NoteWindow.Anchors().statuses
        local function add(tbl, name) spies[#spies + 1] = { name, ui.spy(tbl, name) } end
        add(ns.Guard, "CanRead")
        for name, v in pairs(ns.Store) do
          if type(v) == "function" then add(ns.Store, name) end
        end
        add(ns.NoteWindow, "Anchors")
        add(ns.Welcome, "Show")
        add(env, "InCombatLockdown")
        add(env.C_Timer, "After")
        for _, f in ipairs({ env.TargetFrame, env.ChatFrame1, statusRow }) do
          add(f, "IsVisible")
          add(f, "GetRect")
        end
      end

      local function counts()
        local out = {}
        for _, s in ipairs(spies) do out[s[1]] = (out[s[1]] or 0) + s[2].n end
        return out
      end

      local function events()
        return fake.find(function(w)
          return w.events and w.events.PLAYER_ENTERING_WORLD and w.events.PLAYER_REGEN_ENABLED
        end)
      end

      it("OB-lock locked: every entry point given sentinels reads nothing and hides the card and the callout", function()
        prepare()
        local show, start = ns.Welcome.Show, ns.Tour.Start -- called below, not spied
        card():Show()
        lock()
        assert.is_false(card():IsShown())
        assert.is_false(callout():IsShown())
        spyAll()
        local before = { fake.secretCalls.issecretvalue, fake.secretCalls.canaccessvalue }
        local s, b, n = secret.new("string"), secret.new("boolean"), secret.new("number")
        for _, cb in ipairs(subscribers) do cb(b, s) end
        feed(s)
        feed("close")
        local f = events()
        assert.is_truthy(f)
        f:GetScript("OnEvent")(f, s, n)
        for _, b2 in ipairs({ callout().NextButton, callout().SkipButton, callout().OkayButton, callout().CloseButton,
          card().StartButton, card().SkipButton, card().CloseButton }) do
          b2:GetScript("OnClick")(b2, s, b)
        end
        card():GetScript("OnHide")(card(), s)
        start()
        show()
        local zero = {}
        for name in pairs(counts()) do zero[name] = 0 end
        assert.same(zero, counts())
        assert.same(before, { fake.secretCalls.issecretvalue, fake.secretCalls.canaccessvalue })
        assert.is_false(card():IsShown())
        assert.is_false(callout():IsShown())
        assert.equals(2, ns.Tour.Step())
        assert.is_false(seen())
        assert.same({}, env.errors)
      end)

      it("OB-lock positive control: unlocked, the same spies see the anchors, the shown states, the rects and the combat state", function()
        prepare()
        spyAll()
        for _, cb in ipairs(subscribers) do cb(false, {}) end
        feed("close")
        local c = counts()
        assert.is_true(c.Anchors > 0)
        assert.is_true(c.InCombatLockdown > 0)
        assert.is_true(c.IsVisible > 0)
        assert.is_true(c.GetRect > 0)
        assert.is_true(c.CanRead > 0)
        assert.equals(1, ns.Tour.Step())
      end)
    end)
  end)

  -----------------------------------------------------------------------------
  describe("OB-reload", function()
    it("OB-reload a /reload mid-tour (step 3) shows the card again: introSeen is still false", function()
      start()
      open()
      fake.click(noteFrame().Statuses[1])
      assert.equals(3, ns.Tour.Step())
      local db = deepcopy(env.PlayerCodexDB)
      boot({ db = db })
      enterWorld()
      assert.is_true(card():IsShown())
      assert.is_nil(ns.Tour.Step())
    end)

    it("OB-reload introSeen is written only by Okay, Skip, the close buttons and Escape", function()
      boot()
      local writes = {}
      local real = ns.Store.SetSetting
      ns.Store.SetSetting = function(name, v)
        if name == "introSeen" then writes[#writes + 1] = v end
        return real(name, v)
      end
      enterWorld()
      fake.click(card().StartButton)
      open()
      fake.click(noteFrame().Statuses[1])
      fake.click(callout().NextButton)
      fake.click(noteFrame().SaveButton)
      fake.click(callout().NextButton)
      lock()
      unlock()
      ns.Tour.Start()
      ns.Welcome.Show()
      ns.Welcome.Hide()
      assert.same({}, writes)
      fake.click(callout().SkipButton)
      assert.same({ true }, writes)
    end)
  end)

  -----------------------------------------------------------------------------
  describe("OB-anchor", function()
    -- Blizzard's frames as the tour found them: points, size, scale and shown state.
    local function snapshot()
      local out = {}
      for _, f in ipairs({ env.TargetFrame, env.ChatFrame1 }) do
        local points = {}
        for i = 1, f:GetNumPoints() do points[i] = { f:GetPoint(i) } end
        out[#out + 1] = { points, f:GetWidth(), f:GetHeight(), f:GetScale(), f:IsShown() }
      end
      return out
    end

    it("OB-anchor the target frame shown: the callout beside it, the arrow's tip 8 from it, pointing at it", function()
      boot()
      enterWorld()
      env.TargetFrame:Show()
      local before = snapshot()
      fake.click(card().StartButton)
      local t = rect(env.TargetFrame)
      local side, d = placed(t)
      assert.equals("right", side)
      assert.near(GAP + ARROW_DEEP, d, 1e-6)
      assert.is_false(overlap(rect(callout()), t))
      local a = rect(callout().Arrow)
      assert.near(GAP, a[1] - t[3], 1e-6)
      assert.near(middle(t, true), middle(a, true), 1e-6)
      assert.equals(90, callout().Arrow.Arrow.rotationDegrees)
      assert.same(before, snapshot())
    end)

    it("OB-anchor a target frame scaled .5: the callout beside where it is drawn (GetRect is in its own scale)", function()
      boot()
      enterWorld()
      env.TargetFrame:Show()
      env.TargetFrame:SetScale(0.5)
      fake.click(card().StartButton)
      local side, d = placed(rect(env.TargetFrame))
      assert.equals("right", side)
      assert.near(GAP + ARROW_DEEP, d, 1e-6)
    end)

    local UNUSABLE = {
      hidden = function() end,
      missing = function() env.TargetFrame = nil end,
      ["unreadable shown state"] = function()
        env.TargetFrame:Show()
        env.TargetFrame.IsVisible = function() return secret.new("boolean") end
      end,
      ["unreadable rect"] = function()
        env.TargetFrame:Show()
        env.TargetFrame.GetRect = function() return secret.new("number"), 1, 1, 1 end
      end,
      ["rect that raises"] = function()
        env.TargetFrame:Show()
        env.TargetFrame.GetRect = function() error("no rect") end
      end,
      ["no rect"] = function()
        env.TargetFrame:Show()
        env.TargetFrame:ClearAllPoints()
      end,
      ["off screen"] = function()
        env.TargetFrame:Show()
        env.TargetFrame:ClearAllPoints()
        env.TargetFrame:SetPoint("TOPLEFT", -600, -4)
      end,
    }
    for how, make in pairs(UNUSABLE) do
      it("OB-anchor the target frame " .. how .. ": the chat frame", function()
        boot()
        enterWorld()
        make()
        fake.click(card().StartButton)
        local side, d = placed(rect(env.ChatFrame1))
        assert.equals("right", side)
        assert.near(GAP + ARROW_DEEP, d, 1e-6)
        assert.is_true(arrowShown())
        assert.same({}, env.errors)
      end)
    end

    local CHAT_UNUSABLE = {
      hidden = function() env.ChatFrame1:Hide() end,
      missing = function() env.SELECTED_CHAT_FRAME = nil end,
      ["not a frame"] = function() env.SELECTED_CHAT_FRAME = "ChatFrame1" end,
      unreadable = function() env.SELECTED_CHAT_FRAME = secret.new("string") end,
      ["unreadable shown state"] = function() env.ChatFrame1.IsVisible = function() return secret.new("boolean") end end,
      ["off screen"] = function()
        env.ChatFrame1:ClearAllPoints()
        env.ChatFrame1:SetPoint("BOTTOMLEFT", -600, 10)
      end,
      ["of no size"] = function() env.ChatFrame1:SetSize(0, 120) end,
    }
    for how, make in pairs(CHAT_UNUSABLE) do
      it("OB-anchor no target and the chat frame " .. how .. ": the centre, the same text, no arrow", function()
        boot()
        enterWorld()
        local before = snapshot()
        make()
        fake.click(card().StartButton)
        local c = rect(callout())
        assert.near((SCREEN_W - (c[3] - c[1])) / 2, c[1], 1e-6)
        assert.near((SCREEN_H - (c[4] - c[2])) / 2, c[2], 1e-6)
        assert.equals(STEP_TEXT[1], callout().Text:GetText())
        assert.is_false(arrowShown())
        assert.same({}, env.errors)
        if how ~= "hidden" and how ~= "off screen" and how ~= "of no size" then assert.same(before, snapshot()) end
      end)
    end

    it("OB-anchor at a UI scale of .8: the callout still beside the chat frame (GetRect is in its own scale)", function()
      boot()
      fake.setUIScale(0.8)
      enterWorld()
      fake.click(card().StartButton)
      local side, d = placed(rect(env.ChatFrame1))
      assert.equals("right", side)
      assert.near(GAP + ARROW_DEEP, d, 1e-6)
    end)

    it("OB-anchor right is tried before left: an anchor with room on both sides gets the callout on its right", function()
      start()
      chatAt(400, 300, 200, 100)
      assert.equals("right", (placed(rect(env.ChatFrame1))))
    end)

    it("OB-anchor step 5 points at the chat frame even while the target frame is shown", function()
      start()
      env.TargetFrame:Show()
      open()
      fake.click(noteFrame().Statuses[1])
      fake.click(callout().NextButton)
      fake.click(noteFrame().SaveButton)
      assert.equals(5, ns.Tour.Step())
      local side, d = placed(rect(env.ChatFrame1))
      assert.is_truthy(side)
      assert.near(GAP + ARROW_DEEP, d, 1e-6)
    end)

    it("OB-anchor step 1 and 5 follow SELECTED_CHAT_FRAME to another chat frame", function()
      boot()
      enterWorld()
      local other = env.CreateFrame("Frame", nil, env.UIParent)
      other:SetSize(300, 100)
      other:SetPoint("BOTTOMLEFT", 600, 300)
      env.SELECTED_CHAT_FRAME = other
      fake.click(card().StartButton)
      local side = placed(rect(other))
      assert.is_truthy(side)
      assert.is_false(overlap(rect(callout()), rect(other)))
    end)

    local SIDES = {
      { "right", function() end },
      { "left", function() chatAt(SCREEN_W - 440, 300, 430, 120) end },
      { "above", function() chatAt(0, 0, 1000, 120) end },
      { "below", function() chatAt(0, 600, 1000, 168) end },
    }
    for _, s in ipairs(SIDES) do
      it("OB-anchor placed " .. s[1] .. ": never over the anchor, the arrow's tip 8 from it at its middle, turned to it", function()
        start()
        s[2]()
        local a = rect(env.ChatFrame1)
        local side, d = placed(a)
        assert.equals(s[1], side)
        assert.near(GAP + ARROW_DEEP, d, 1e-6)
        assert.is_false(overlap(rect(callout()), a))
        local ar = rect(callout().Arrow)
        local tipSide, tip = facing(ar, a)
        assert.equals(s[1], tipSide)
        assert.near(GAP, tip, 1e-6)
        local across = s[1] == "right" or s[1] == "left"
        assert.near(middle(a, across), middle(ar, across), 1e-6)
        assert.equals(ROTATION[s[1]], callout().Arrow.Arrow.rotationDegrees)
        assert.equals(ROTATION[s[1]], callout().Arrow.Glow.rotationDegrees)
        local c = rect(callout())
        assert.is_true(c[1] >= 0 and c[2] >= 0 and c[3] <= SCREEN_W and c[4] <= SCREEN_H)
      end)
    end
  end)

  -----------------------------------------------------------------------------
  describe("OB-nofit", function()
    it("OB-nofit a 100 x 30 anchor in the corner: slid right to the screen's bottom, no overlap, no arrow (its middle is under the half-width)", function()
      start()
      chatAt(0, 0, 100, 30)
      local a, c = rect(env.ChatFrame1), rect(callout())
      assert.equals("right", (placed(a)))
      assert.near(0, c[2], 1e-6)
      assert.is_false(overlap(c, a))
      assert.is_false(arrowShown())
    end)

    it("OB-nofit a 100 x 60 anchor in the corner: slid right, the arrow at the anchor's middle", function()
      start()
      chatAt(0, 0, 100, 60)
      local a, c = rect(env.ChatFrame1), rect(callout())
      assert.equals("right", (placed(a)))
      assert.near(0, c[2], 1e-6)
      assert.is_true(arrowShown())
      local ar = rect(callout().Arrow)
      assert.near(30, middle(ar, true), 1e-6)
      assert.near(GAP, ar[1] - a[3], 1e-6)
      assert.is_true(middle(ar, true) - ARROW_HALF >= c[2] - 1e-6)
    end)

    it("OB-nofit a 100 x 60 anchor at the top right: slid left, clamped to the top", function()
      start()
      chatAt(SCREEN_W - 100, SCREEN_H - 60, 100, 60)
      local a, c = rect(env.ChatFrame1), rect(callout())
      assert.equals("left", (placed(a)))
      assert.near(SCREEN_H, c[4], 1e-6)
      assert.is_false(overlap(c, a))
    end)

    it("OB-nofit a wide anchor along the top: slid along below it, clamped to the left edge", function()
      start()
      chatAt(0, SCREEN_H - 40, 1000, 40)
      local a, c = rect(env.ChatFrame1), rect(callout())
      assert.equals("below", (placed(a)))
      assert.is_false(overlap(c, a))
      assert.is_true(c[1] >= 0)
    end)

    it("OB-nofit an anchor covering nearly the whole screen: centred, no arrow", function()
      start()
      chatAt(10, 10, SCREEN_W - 20, SCREEN_H - 20)
      local c = rect(callout())
      assert.near((SCREEN_W - (c[3] - c[1])) / 2, c[1], 1e-6)
      assert.near((SCREEN_H - (c[4] - c[2])) / 2, c[2], 1e-6)
      assert.is_false(arrowShown())
    end)
  end)

  -----------------------------------------------------------------------------
  describe("OB-layer", function()
    local function rank(w)
      local s = w:GetFrameStrata()
      for i, name in ipairs(ui.STRATA) do if name == s then return i end end
      error("no strata " .. tostring(s))
    end

    it("OB-layer the callout's strata is above the note window's, the list window's and the Options window's", function()
      start()
      open()
      ns.ListWindow.Open()
      assert.is_true(rank(callout()) > rank(noteFrame()))
      assert.is_true(rank(callout()) > rank(env.PlayerCodexListWindow))
      assert.is_true(rank(callout()) > rank(fake.settings.panel))
    end)

    it("OB-layer the callout takes no keyboard and is not in UISpecialFrames", function()
      start()
      assert.is_false(callout():IsKeyboardEnabled())
      for _, name in ipairs(env.UISpecialFrames) do assert.is_true(name ~= "PlayerCodexCallout") end
    end)

    it("OB-layer with a callout shown, Esc closes only the note window; the tour falls back to step 1 and the callout stays", function()
      start()
      open()
      box():ClearFocus()
      assert.equals("window", fake.escape())
      assert.is_false(noteFrame():IsShown())
      assert.equals(1, ns.Tour.Step())
      assert.is_true(callout():IsShown())
    end)

    it("OB-layer typing in the focused comment field on step 3 reaches it and advances to 4", function()
      start()
      open()
      fake.click(noteFrame().Statuses[1])
      assert.is_true(box():HasFocus())
      fake.type(box(), "ninja")
      assert.equals("ninja", box():GetText())
      assert.equals(4, ns.Tour.Step())
    end)
  end)

  -----------------------------------------------------------------------------
  describe("OB-callout-buttons", function()
    local function buttonsAt(step)
      start()
      if step >= 2 then open() end
      if step >= 3 then fake.click(noteFrame().Statuses[1]) end
      if step >= 4 then fake.click(callout().NextButton) end
      if step >= 5 then fake.click(noteFrame().SaveButton) end
      if step >= 6 then fake.click(callout().NextButton) end
      assert.equals(step, ns.Tour.Step())
    end

    for _, step in ipairs({ 3, 5 }) do
      it("OB-callout-buttons step " .. step .. ": Next left of Skip, 8 apart, both at least 84, right-aligned 12 in", function()
        buttonsAt(step)
        local c, n, s = rect(callout()), rect(callout().NextButton), rect(callout().SkipButton)
        assert.near(8, s[1] - n[3], 1e-6)
        assert.near(c[3] - 12, s[3], 1e-6)
        assert.near(c[2] + 12, s[2], 1e-6)
        assert.near(s[2], n[2], 1e-6)
        assert.is_true(callout().NextButton:GetWidth() >= 84 and callout().SkipButton:GetWidth() >= 84)
      end)
    end

    for _, step in ipairs({ 1, 2, 4 }) do
      it("OB-callout-buttons step " .. step .. ": Skip alone, right-aligned", function()
        buttonsAt(step)
        assert.is_false(callout().NextButton:IsShown())
        assert.is_false(callout().OkayButton:IsShown())
        assert.near(rect(callout())[3] - 12, rect(callout().SkipButton)[3], 1e-6)
      end)
    end

    it("OB-callout-buttons step 6: Okay alone, right-aligned", function()
      buttonsAt(6)
      assert.is_false(callout().NextButton:IsShown())
      assert.is_false(callout().SkipButton:IsShown())
      assert.equals("Okay", callout().OkayButton:GetText())
      assert.near(rect(callout())[3] - 12, rect(callout().OkayButton)[3], 1e-6)
    end)

    for step = 1, 6 do
      it("OB-callout-buttons step " .. step .. ": the buttons and the close button inside the callout, 268 wide, the text wrapping at 220", function()
        buttonsAt(step)
        local c = rect(callout())
        assert.equals(268, c[3] - c[1])
        assert.equals(220, callout().Text:GetWidth())
        local inside = { callout().CloseButton, callout().NextButton, callout().SkipButton, callout().OkayButton, callout().Text }
        for _, w in ipairs(inside) do
          if w:IsShown() then
            local r = rect(w)
            assert.is_true(r[1] >= c[1] - 1e-6 and r[3] <= c[3] + 1e-6 and r[2] >= c[2] - 1e-6 and r[4] <= c[4] + 1e-6)
          end
        end
        local close = rect(callout().CloseButton)
        assert.is_true(close[1] > (c[1] + c[3]) / 2 and close[2] > (c[2] + c[4]) / 2) -- the top right
        assert.is_false(overlap(close, rect(callout().Text)))
      end)
    end
  end)

  -----------------------------------------------------------------------------
  describe("OB-restart", function()
    local function done()
      start()
      fake.click(callout().SkipButton)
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
  -- The tour never blocks play: a card or callout open when combat starts catches no click
  -- in the world (its body takes no mouse; the buttons still work), and takes it back when
  -- combat ends. PLAYER_REGEN_DISABLED and PLAYER_REGEN_ENABLED name the changes.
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

    it("OB-combat-mouse the callout: mouse off from the start of combat, on again when it ends", function()
      start()
      assert.is_true(callout():IsMouseEnabled())
      fake.enterCombat()
      assert.is_false(callout():IsMouseEnabled())
      assert.is_true(callout():IsShown())
      fake.leaveCombat()
      assert.is_true(callout():IsMouseEnabled())
    end)

    it("OB-combat-mouse a callout shown during combat (a step advanced) takes no mouse", function()
      start()
      open()
      fake.enterCombat()
      fake.click(noteFrame().Statuses[1])
      assert.equals(3, ns.Tour.Step())
      assert.is_false(callout():IsMouseEnabled())
    end)

    it("OB-combat-mouse combat started and ended while locked: the frames come back with the mouse on", function()
      start()
      lock()
      fake.enterCombat()
      fake.leaveCombat()
      fake.flush()
      unlock()
      assert.is_true(callout():IsShown())
      assert.is_true(callout():IsMouseEnabled())
    end)

    it("OB-combat-mouse the callout shown by an unlock while combat is on takes no mouse", function()
      start()
      lock()
      fake.enterCombat()
      unlock()
      assert.is_true(callout():IsShown())
      assert.is_false(callout():IsMouseEnabled())
      fake.leaveCombat()
      assert.is_true(callout():IsMouseEnabled())
    end)

    it("OB-combat-mouse the callout built after combat began (step 1 waited) has the mouse on", function()
      boot()
      enterWorld()
      fake.enterCombat()
      fake.click(card().StartButton)
      fake.leaveCombat()
      fake.flush()
      assert.is_true(callout():IsShown())
      assert.is_true(callout():IsMouseEnabled())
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

  -----------------------------------------------------------------------------
  describe("OB-templates", function()
    it("OB-templates with the GlowBox templates the callout inherits them and has an arrow", function()
      start()
      assert.equals("GlowBoxTemplate", callout().template)
      assert.equals("GlowBoxArrowTemplate", callout().Arrow.template)
      assert.is_true(arrowShown())
    end)

    for _, without in ipairs({ { "GlowBoxTemplate", "GlowBoxArrowTemplate" }, { "GlowBoxArrowTemplate" }, { "GlowBoxTemplate" } }) do
      it("OB-templates without " .. table.concat(without, " and ") .. ": the fallback box, no arrow, 8 from the anchor", function()
        boot({ withoutTemplates = without })
        enterWorld()
        fake.click(card().StartButton)
        assert.equals("TooltipBackdropTemplate", callout().template)
        assert.is_nil(callout().Arrow)
        local side, d = placed(rect(env.ChatFrame1))
        assert.equals("right", side)
        assert.near(GAP, d, 1e-6)
        assert.same({}, env.errors)
      end)
    end

    it("OB-templates without C_XMLUtil: the fallback box, no error", function()
      boot({ without = { "C_XMLUtil" } })
      enterWorld()
      fake.click(card().StartButton)
      assert.equals("TooltipBackdropTemplate", callout().template)
      assert.same({}, env.errors)
    end)

    it("OB-templates HelpTip is never called", function()
      local calls = 0
      boot({ globals = { HelpTip = { Show = function() calls = calls + 1 end } } })
      enterWorld()
      fake.click(card().StartButton)
      open()
      fake.click(noteFrame().Statuses[1])
      fake.click(callout().NextButton)
      fake.click(noteFrame().SaveButton)
      fake.click(callout().NextButton)
      fake.click(callout().OkayButton)
      assert.equals(0, calls)
    end)
  end)
end)
