-- SettingsPanel (DR-009, TASK-014): Options -> AddOns -> Player Codex. The specs reach the
-- canvas the way the player does, through the Settings fake (spec/helpers/apis.lua,
-- following Blizzard_SettingsPanel.lua): fake.settings.open() opens the panel,
-- fake.settings.select(category) displays our canvas in the panel's canvas (its OnShow),
-- fake.settings.close() hides the panel. Guard.IsChatLocked is never stubbed: the lock
-- comes from the client's restriction state (fake.changeRestriction).
-- Groups: RG registration (SET-001), TG toggles (SET-002/003), ST status line (SET-004),
-- IM the import block (TASK-015's hook), CT containment (DR-005), NI non-interference.
-- Loads the core plus SettingsPanel only, so no integration's hooks change a count.
local contained = require("spec.helpers.contained")
local design = require("spec.helpers.design")
local secret = require("spec.helpers.secret")
local ui = require("spec.helpers.ui")

local FILES = ui.filesBefore("Core/Init.lua")
FILES[#FILES + 1] = "Core/Init.lua"
FILES[#FILES + 1] = "UI/SettingsPanel.lua"

local CHAT, TIPS = "Show status icons in chat", "Show notes in player tooltips"
local GENERIC = "Paused while Blizzard restricts addons."
local IMPORT_PAUSED = "Paused while Blizzard restricts addons. Back when it ends."
local ABOUT = "Copy notes and ratings from Character Notes. Notes you already have in Player Codex are never overwritten."

local function bytes(r, g, b)
  return { math.floor(r * 255 + 0.5), math.floor(g * 255 + 0.5), math.floor(b * 255 + 0.5) }
end
-- A colour token of DESIGN.md itself, as three bytes.
local function token(name) return { design.bytes(design.color(name)) } end
local WHITE = { 255, 255, 255 }

-- n stored notes.
local function notes(n)
  local out = {}
  for i = 1, n do
    out["player" .. i .. " realm"] = { name = "player" .. i, status = "neutral", comment = "" }
  end
  return out
end

describe("SettingsPanel", function()
  local ns, env, fake, T, State

  -- The core and SettingsPanel. opts: client, db (default: n notes, settings left to the
  -- defaults), n, login, without.
  local function load(opts)
    opts = opts or {}
    local c = opts.client or "forever"
    local db = opts.db
    if db == nil then db = { version = 1, client = c, notes = notes(opts.n or 0) } end
    ns, env, fake = ui.load({ client = c, files = FILES, db = db, login = opts.login, without = opts.without })
    T, State = env.Enum.AddOnRestrictionType, env.Enum.AddOnRestrictionState
    return ns, env, fake
  end
  local function login()
    fake.fire("ADDON_LOADED", "PlayerCodex", false)
    fake.fire("PLAYER_LOGIN")
  end
  local function category() return fake.settings.added[1] end
  local function canvas() return category().frame end
  -- Options -> AddOns -> Player Codex.
  local function show()
    fake.settings.open()
    fake.settings.select(category())
  end
  local function chat() return fake.named("PlayerCodexSettingsChatIcons") end
  local function tips() return fake.named("PlayerCodexSettingsTooltipNotes") end
  local function importButton() return fake.named("PlayerCodexSettingsImport") end
  local function block() return importButton():GetParent() end
  -- (not a button's own centred Text, which the template anchors to it too: TASK-020)
  local function anchoredTo(target)
    return fake.find(function(w)
      local p = w.points[1]
      return w.kind == "FontString" and p ~= nil and p[2] == target and w.parent ~= target
    end)
  end
  -- "Status", then the font string anchored to it, then the one anchored to that.
  local function statusLine()
    local label = fake.text("Status")
    local state = anchoredTo(label)
    return label, state, anchoredTo(state)
  end
  local function stateText() return (select(2, statusLine())).text end
  local function stateColor()
    local c = (select(2, statusLine())).textColor
    return bytes(c[1], c[2], c[3])
  end
  local function countText() return (select(3, statusLine())).text end
  -- The line beneath the import button.
  local function reason() return anchoredTo(importButton()) end
  local function reasonColor()
    local c = reason().textColor
    return bytes(c[1], c[2], c[3])
  end
  local function lock(kind)
    fake.changeRestriction(kind or T.PvPMatch, true)
    fake.flush()
  end
  local function unlock(kind)
    fake.changeRestriction(kind or T.PvPMatch, false)
    fake.flush()
  end
  local function settingsCalls()
    local out = {}
    for _, c in ipairs(fake.apiCalls) do
      if c[1]:find("^Settings%.") then out[#out + 1] = c end
    end
    return out
  end
  -- An import source: State returns the three values (counting .asked), Start counts
  -- .started.
  local function newSource(enabled, line, tone)
    local src = { asked = 0, started = 0 }
    src.State = function()
      src.asked = src.asked + 1
      return enabled, line, tone
    end
    src.Start = function() src.started = src.started + 1 end
    return src
  end
  -- w's i-th anchor is (point, rel, relPoint, x, y); rel compared by identity.
  local function assertPoint(w, i, point, rel, relPoint, x, y)
    local p = w.points[i]
    assert.is_not_nil(p, "no anchor #" .. i)
    assert.equals(point, p[1], "anchor #" .. i .. " point")
    assert.is_true(rawequal(rel, p[2]), "anchor #" .. i .. " relative frame")
    assert.equals(relPoint, p[3], "anchor #" .. i .. " relative point")
    assert.equals(x, p[4], "anchor #" .. i .. " x")
    assert.equals(y, p[5], "anchor #" .. i .. " y")
  end
  local function newDelays(from)
    local out = {}
    for i = from + 1, #fake.timerDelays do out[#out + 1] = fake.timerDelays[i] end
    return out
  end

  describe("registration", function()
    it("RG1 registers through Init and touches Settings only at PLAYER_LOGIN", function()
      load({ login = false })
      assert.same({}, settingsCalls())
      assert.same({}, fake.settings.categories)
      assert.is_nil(ns.SettingsPanel.CategoryID())
      local registered = {}
      for _, name in ipairs(ns.Init.Registered()) do registered[name] = true end
      assert.is_true(registered.Settings)
      login()
      assert.equals(1, #fake.settings.added)
    end)

    it("RG2 registers one hidden anonymous canvas and lists it under AddOns, nothing else", function()
      load()
      local calls = settingsCalls()
      assert.equals(2, #calls)
      local frame = calls[1][2]
      assert.equals("Settings.RegisterCanvasLayoutCategory", calls[1][1])
      assert.equals("Player Codex", calls[1][3])
      assert.equals("Frame", frame:GetObjectType())
      assert.is_nil(frame:GetName())
      assert.is_false(frame:IsShown())
      assert.equals(0, select("#", frame:GetChildren()))
      assert.equals(0, select("#", frame:GetRegions()))
      assert.is_true(ns.Guard.IsWrapped(frame:GetScript("OnShow")))
      local cat = calls[2][2]
      assert.equals("Settings.RegisterAddOnCategory", calls[2][1])
      assert.is_true(rawequal(cat, fake.settings.categories[1]))
      assert.is_true(rawequal(frame, cat.frame))
      assert.same({ cat }, fake.settings.added)
      assert.equals(cat:GetID(), ns.SettingsPanel.CategoryID())
      assert.same({}, fake.senderNameFilters)
      assert.same({}, fake.messageEventFilters)
      assert.same({}, fake.menuCallbacks)
      assert.same({}, fake.tooltipPostCalls)
      assert.same({}, fake.callbacks)
      assert.same({}, fake.timerDelays)
    end)

    it("RG3 shows the canvas inside the panel's canvas, built once", function()
      load()
      show()
      assert.is_true(rawequal(fake.settings.canvas, canvas():GetParent()))
      assert.is_true(rawequal(fake.settings.canvas, canvas().allPoints))
      assert.is_true(canvas():IsVisible())
      assert.is_true(chat():IsVisible())
      local title = fake.text("Player Codex")
      assert.equals("GameFontHighlightHuge", title:GetFontObject())
      assert.is_true(rawequal(canvas(), title:GetParent()))
      local widgets = #fake.widgets
      fake.settings.close()
      show()
      assert.equals(widgets, #fake.widgets)
      assert.is_true(chat():IsVisible())
    end)

    it("RG4 opens on our canvas through Settings.OpenToCategory(CategoryID())", function()
      load()
      env.Settings.OpenToCategory(ns.SettingsPanel.CategoryID())
      assert.is_true(chat():IsVisible())
    end)

    it("RG7 every widget the build creates hangs under the canvas, so the panel's close hides them all", function()
      load()
      local before = #fake.widgets
      show()
      local made = {}
      for i = before + 1, #fake.widgets do made[#made + 1] = fake.widgets[i] end
      assert.is_true(#made > 0)
      for _, w in ipairs(made) do
        local up, found = w, false
        while up do
          if rawequal(up, canvas()) then found = true end
          up = up:GetParent()
        end
        assert.is_true(found, tostring(w.name or w.kind or w.text) .. " is not under the canvas")
      end
      assert.is_true(rawequal(canvas(), chat():GetParent()))
      assert.is_true(rawequal(canvas(), tips():GetParent()))
      assert.is_true(rawequal(canvas(), block():GetParent()))
      fake.settings.close()
      for _, w in ipairs(made) do
        if w.kind == "CheckButton" or w.kind == "Button" or w.kind == "Frame" then
          assert.is_false(w:IsVisible(), tostring(w.name or w.kind) .. " still shows after the panel closed")
        end
      end
    end)

    it("RG5 a failed registration is contained: no category, no ID, no refresh work", function()
      load({ login = false })
      contained.assert_contained(login, { ns = ns, env = env,
        fail = { { env.Settings, "RegisterCanvasLayoutCategory" } } })
      assert.same({}, fake.settings.added)
      assert.is_nil(ns.SettingsPanel.CategoryID())
      local before = #fake.timerDelays
      ns.Store.Save("thrall doomhammer", {})
      lock()
      assert.same({ 0 }, newDelays(before)) -- Guard's own re-check only
    end)

    it("RG6 registers during a PvP match too, and shows Paused", function()
      load({ login = false })
      fake.restrictions[T.PvPMatch] = true
      login()
      show()
      assert.equals("Paused: PvP match", stateText())
    end)
  end)

  describe("toggles", function()
    for _, c in ipairs({ "forever", "retail" }) do
      it("TG1 both are on for a fresh store (" .. c .. ", SET-002)", function()
        load({ client = c })
        show()
        assert.is_true(chat():GetChecked())
        assert.is_true(tips():GetChecked())
      end)
    end

    it("TG2 unchecking chat icons stores false at once, the tooltip box untouched", function()
      load()
      show()
      fake.click(chat())
      assert.is_false(ns.Store.Setting("chatIcons"))
      assert.is_false(chat():GetChecked())
      assert.is_true(ns.Store.Setting("tooltipNotes"))
      assert.is_true(tips():GetChecked())
      fake.click(chat())
      assert.is_true(ns.Store.Setting("chatIcons"))
      assert.is_true(chat():GetChecked())
    end)

    it("TG3 the tooltip box switches tooltipNotes only", function()
      load()
      show()
      fake.click(tips())
      assert.is_false(ns.Store.Setting("tooltipNotes"))
      assert.is_false(tips():GetChecked())
      assert.is_true(ns.Store.Setting("chatIcons"))
      assert.is_true(chat():GetChecked())
    end)

    it("TG4 shows a stored chatIcons = false", function()
      load({ db = { version = 1, client = "forever", notes = {},
        settings = { chatIcons = false, tooltipNotes = true, windows = {} } } })
      show()
      assert.is_false(chat():GetChecked())
      assert.is_true(tips():GetChecked())
    end)

    it("TG5 a changed toggle survives a reload (SET-003)", function()
      load()
      show()
      fake.click(tips())
      local saved = env.PlayerCodexDB
      load({ db = saved })
      show()
      assert.is_false(tips():GetChecked())
      assert.is_true(chat():GetChecked())
      assert.is_false(ns.Store.Setting("tooltipNotes"))
    end)

    it("TG6 follows a store change one frame later while shown, on the next display while closed", function()
      load()
      show()
      ns.Store.SetSetting("chatIcons", false)
      assert.is_true(chat():GetChecked())
      fake.flush()
      assert.is_false(chat():GetChecked())
      fake.settings.close()
      ns.Store.SetSetting("chatIcons", true)
      fake.flush()
      assert.is_false(chat():GetChecked())
      show()
      assert.is_true(chat():GetChecked())
    end)

    it("TG7 a store that never loaded: the box shows off and a click stores nothing", function()
      load({ login = false })
      contained.assert_contained(function() fake.fire("ADDON_LOADED", "PlayerCodex", false) end,
        { ns = ns, env = env, fail = { { ns.Store, "Migrate" } } })
      fake.fire("PLAYER_LOGIN")
      show()
      assert.is_false(chat():GetChecked())
      fake.click(chat())
      assert.is_false(chat():GetChecked())
      assert.is_nil(ns.Store.Setting("chatIcons"))
    end)

    it("TG8 native UICheckButtonTemplate boxes with gold GameFontNormal labels", function()
      load()
      show()
      for _, case in ipairs({ { chat(), CHAT }, { tips(), TIPS } }) do
        local box, label = case[1], case[2]
        assert.equals("CheckButton", box:GetObjectType())
        assert.equals("UICheckButtonTemplate", box.template)
        assert.equals(label, box.Text:GetText())
        assert.equals("GameFontNormal", box.Text:GetFontObject())
        assert.equals("LEFT", box.Text.justifyH) -- a label in a 284-wide box starts at the box, not centred
        assert.is_nil(box.Text.textColor)
        assert.is_true(ns.Guard.IsWrapped(box:GetScript("OnClick")))
      end
      assert.is_true(rawequal(chat(), tips().points[1][2]))
    end)

    it("TG9 a click handler reads none of its arguments (secrets in, nothing vetted)", function()
      load()
      show()
      local vetted = fake.secretCalls.issecretvalue + fake.secretCalls.canaccessvalue
      chat():GetScript("OnClick")(secret.new("boolean"), secret.new("string"), secret.new("boolean"))
      assert.is_false(ns.Store.Setting("chatIcons"))
      assert.is_false(chat():GetChecked())
      assert.equals(vetted, fake.secretCalls.issecretvalue + fake.secretCalls.canaccessvalue)
    end)
  end)

  describe("toggles while restricted (SET-003, SAFE-009)", function()
    -- SAFE-009 stops what reads the game's values (chat decoration, hover, unit tooltip).
    -- The panel reads none: a toggle only writes the player's own choice, so SET-003 holds
    -- in a match too, and the paused features obey it when the restriction ends.
    for _, kind in ipairs({ "PvPMatch", "Encounter" }) do
      it("TG10 a click flips and stores the setting during " .. kind, function()
        load()
        show()
        lock(T[kind])
        fake.click(chat())
        assert.is_false(ns.Store.Setting("chatIcons"))
        assert.is_false(chat():GetChecked())
        fake.click(tips())
        assert.is_false(ns.Store.Setting("tooltipNotes"))
        assert.is_false(tips():GetChecked())
        fake.click(chat())
        assert.is_true(ns.Store.Setting("chatIcons"))
        assert.is_true(chat():GetChecked())
        assert.is_false(tips():GetChecked())
      end)
    end

    it("TG11 a choice made during a match is kept when it ends", function()
      load()
      show()
      lock()
      fake.click(chat())
      unlock()
      assert.is_false(ns.Store.Setting("chatIcons"))
      assert.is_false(chat():GetChecked())
      assert.is_true(tips():GetChecked())
      assert.equals("Active", stateText())
    end)

    it("TG12 a store change while restricted still shows in both boxes one frame later", function()
      load()
      show()
      lock()
      ns.Store.SetSetting("chatIcons", false)
      ns.Store.SetSetting("tooltipNotes", false)
      fake.flush()
      assert.is_false(chat():GetChecked())
      assert.is_false(tips():GetChecked())
      ns.Store.SetSetting("chatIcons", true)
      fake.flush()
      assert.is_true(chat():GetChecked())
      assert.is_false(tips():GetChecked())
    end)

    it("TG13 a panel first shown during a match shows the stored boxes", function()
      load({ db = { version = 1, client = "forever", notes = {},
        settings = { chatIcons = false, tooltipNotes = true, windows = {} } } })
      lock()
      show()
      assert.equals("Paused: PvP match", stateText())
      assert.is_false(chat():GetChecked())
      assert.is_true(tips():GetChecked())
    end)
  end)

  describe("status line", function()
    -- TASK-020: the count sits on its own line under the state, without the "· " (LOC-006)
    it("ST1 reads Status Active, then N notes: gold label, white Active, Warm Muted count", function()
      load({ n = 3 })
      show()
      local label = statusLine()
      assert.equals("GameFontNormalSmall", label:GetFontObject())
      assert.equals("Active", stateText())
      assert.same(WHITE, stateColor())
      assert.equals("GameFontHighlightSmall", (select(2, statusLine())):GetFontObject())
      assert.equals("3 notes", countText())
      local c = (select(3, statusLine())).textColor
      assert.same(token("muted-warm"), bytes(c[1], c[2], c[3]))
    end)

    it("ST2 counts in the plural form and follows a deletion", function()
      load({ n = 1 })
      show()
      assert.equals("1 note", countText())
      ns.Store.Delete("player1 realm")
      fake.flush()
      assert.equals("0 notes", countText())
    end)

    it("ST3 Paused: PvP match in Lifted Amber during a match, Active in white after", function()
      load()
      show()
      lock()
      assert.equals("Paused: PvP match", stateText())
      assert.same(token("status-neutral-text"), stateColor())
      unlock()
      assert.equals("Active", stateText())
      assert.same(WHITE, stateColor())
    end)

    for _, case in ipairs({ { "Encounter", "boss encounter" }, { "ChallengeMode", "Mythic+ dungeon" },
      { "Map", "restricted area" }, { "Chat", "chat lockdown" } }) do
      it("ST4 names " .. case[1], function()
        load()
        show()
        lock(T[case[1]])
        assert.equals("Paused: " .. case[2], stateText())
      end)
    end

    it("ST5 names the first restriction in Guard's order (PvPMatch before Map)", function()
      load()
      show()
      lock(T.Map)
      lock(T.PvPMatch)
      assert.equals("Paused: PvP match", stateText())
    end)

    it("ST6 a provisional lock names nothing: the generic pause in amber", function()
      load()
      fake.fire("ADDON_RESTRICTION_STATE_CHANGED", T.Chat, State.Activating)
      show()
      assert.equals(GENERIC, stateText())
      assert.same(token("status-neutral-text"), stateColor())
    end)

    it("ST7 an unknown restriction state: the generic pause", function()
      load({ without = { "C_RestrictedActions" } })
      show()
      assert.equals(GENERIC, stateText())
      assert.same(token("status-neutral-text"), stateColor())
    end)

    it("ST8 50 saves in one frame cost one refresh and one Count", function()
      load({ n = 2 })
      show()
      local counted = ui.spy(ns.Store, "Count")
      local before = #fake.timerDelays
      for i = 1, 50 do ns.Store.Save("new" .. i .. " realm", {}) end
      assert.equals("2 notes", countText())
      assert.same({ 0 }, newDelays(before))
      fake.flush()
      assert.equals("52 notes", countText())
      assert.equals(1, counted.n)
    end)

    it("ST9 a closed panel does no work and catches up on its next display", function()
      load()
      show()
      fake.settings.close()
      local before = #fake.timerDelays
      ns.Store.Save("thrall doomhammer", {})
      assert.same({}, newDelays(before))
      local counted = ui.spy(ns.Store, "Count")
      lock()
      assert.equals(0, counted.n)
      show()
      assert.equals("Paused: PvP match", stateText())
      assert.equals("1 note", countText())
    end)

    it("ST10 subscribes once, however often it is shown", function()
      load()
      for _ = 1, 3 do
        show()
        fake.settings.close()
      end
      show()
      local counted = ui.spy(ns.Store, "Count")
      lock()
      assert.equals(1, counted.n)
    end)
  end)

  -- DESIGN.md Layout: the Blizzard Options frame, two columns 28 apart (the toggles at
  -- the left edge, the import block from 14 right of the centre), 12 between the checkbox
  -- rows (the template's 32-unit buttons touch), the title and rule as Blizzard's own
  -- category header draws them (Blizzard_SettingsList.xml:15-24). The offsets are the
  -- design's numbers: a change must change this table.
  describe("layout", function()
    local function rule()
      return fake.find(function(w) return w.kind == "Texture" and w.atlas == "Options_HorizontalDivider" end)
    end

    it("LY1 the title and the rule sit as Blizzard's category header does", function()
      load()
      show()
      assertPoint(fake.text("Player Codex"), 1, "TOPLEFT", canvas(), "TOPLEFT", 7, -22)
      assert.equals(1, #fake.text("Player Codex").points)
      assert.is_not_nil(rule())
      assert.is_true(rule().useAtlasSize)
      assertPoint(rule(), 1, "TOP", canvas(), "TOP", 0, -50)
      assert.equals(1, #rule().points)
    end)

    it("LY2 the toggles stack from the left column, touching (their boxes 12 apart)", function()
      load()
      show()
      assertPoint(chat(), 1, "TOPLEFT", canvas(), "TOPLEFT", 4, -62)
      assert.equals(1, #chat().points)
      assertPoint(tips(), 1, "TOPLEFT", chat(), "BOTTOMLEFT", 0, 0)
      assert.equals(1, #tips().points)
    end)

    -- TASK-020 (LOC-006): the state wraps in the left column (14 short of the middle) and the
    -- count goes on the line under it, so a long paused line never runs into the import block
    it("LY3 the status row hangs under the tooltip box: the state 10 right of the label, the count under it", function()
      load()
      show()
      local label, state, count = statusLine()
      assertPoint(label, 1, "TOPLEFT", tips(), "BOTTOMLEFT", 6, -8)
      assertPoint(state, 1, "TOPLEFT", label, "TOPRIGHT", 10, 0)
      assertPoint(state, 2, "RIGHT", canvas(), "TOP", -14, 0)
      assert.equals(2, #state.points)
      assert.equals("LEFT", state.justifyH)
      assert.equals(2, state:GetMaxLines())
      assertPoint(count, 1, "TOPLEFT", state, "BOTTOMLEFT", 0, -4)
      assertPoint(count, 2, "RIGHT", canvas(), "TOP", -14, 0)
      assert.equals(2, #count.points)
      assert.equals("LEFT", count.justifyH)
      assert.is_false(count:CanWordWrap())
      assert.equals("GameFontHighlightSmall", count:GetFontObject())
    end)

    it("LY4 the import block is the right column: 14 right of the centre to 16 from the edge, level with the toggles", function()
      load()
      show()
      local b = block()
      assertPoint(b, 1, "TOPLEFT", canvas(), "TOP", 14, -62)
      -- TASK-020: down to 16 from the bottom right, as tall as its wrapped lines need
      assertPoint(b, 2, "BOTTOMRIGHT", canvas(), "BOTTOMRIGHT", -16, 16)
      assert.equals(2, #b.points)
      assert.equals(b.points[1][5], chat().points[1][5])
    end)

    it("LY5 inside the block: heading, wrapped description to the right edge, a 22-high button, the reason line", function()
      load()
      show()
      local heading = fake.text("Import")
      local about = fake.text(ABOUT)
      for _, w in ipairs({ heading, about, importButton(), reason() }) do
        assert.is_true(rawequal(block(), w:GetParent()), "not a child of the import block")
      end
      assertPoint(heading, 1, "TOPLEFT", block(), "TOPLEFT", 0, 0)
      assertPoint(about, 1, "TOPLEFT", heading, "BOTTOMLEFT", 0, -4)
      assertPoint(about, 2, "RIGHT", block(), "RIGHT", 0, 0)
      assert.equals(2, #about.points)
      assert.equals("LEFT", about.justifyH)
      assertPoint(importButton(), 1, "TOPLEFT", about, "BOTTOMLEFT", 0, -10)
      assert.equals(22, importButton():GetHeight())
      -- TASK-020: FitToText, at least 210 (DESIGN.md Buttons; a long translation widens it)
      assert.equals(math.max(210, importButton():GetTextWidth() + 40), importButton():GetWidth())
      assertPoint(reason(), 1, "TOPLEFT", importButton(), "BOTTOMLEFT", 0, -6)
      assertPoint(reason(), 2, "RIGHT", block(), "RIGHT", 0, 0)
      assert.equals("LEFT", reason().justifyH)
    end)
  end)

  describe("import block", function()
    it("IM1 without a source: built hidden, the button (fit to its text, at least 210) disabled, the reason line wraps", function()
      load()
      show()
      local button = importButton()
      assert.equals("UIPanelButtonTemplate", button.template)
      assert.equals("Import from Character Notes", button:GetText())
      assert.equals(math.max(210, button:GetTextWidth() + 40), button:GetWidth())
      assert.is_true(button:GetWidth() >= 210)
      assert.is_false(button:IsEnabled())
      assert.is_true(ns.Guard.IsWrapped(button:GetScript("OnClick")))
      local line = reason()
      assert.is_true(line.wordWrap)
      assert.equals("GameFontHighlightSmall", line:GetFontObject())
      assert.is_true(rawequal(block(), line.points[2][2]))
      assert.is_false(block():IsShown())
      assert.is_not_nil(fake.text("Import"))
      local about = fake.text(ABOUT)
      assert.equals("GameFontHighlightSmall", about:GetFontObject())
      assert.is_true(about.wordWrap)
      assert.same(token("muted-warm"), bytes(about.textColor[1], about.textColor[2], about.textColor[3]))
    end)

    it("IM2 takes one source with State and Start functions", function()
      load()
      local SP = ns.SettingsPanel
      assert.is_false(SP.SetImportSource(nil))
      assert.is_false(SP.SetImportSource({ State = function() end }))
      assert.is_false(SP.SetImportSource({ Start = function() end }))
      assert.is_false(SP.SetImportSource({ State = 1, Start = function() end }))
      assert.is_true(SP.SetImportSource(newSource(true)))
      assert.is_false(SP.SetImportSource(newSource(true)))
    end)

    it("IM3 an enabled state: the line in Lifted Green, a click starts the import", function()
      load()
      local src = newSource(true, "42 notes found in Character Notes", "positive")
      ns.SettingsPanel.SetImportSource(src)
      show()
      assert.is_true(importButton():IsVisible())
      assert.is_true(importButton():IsEnabled())
      assert.equals("42 notes found in Character Notes", reason().text)
      assert.same(token("status-positive-text"), reasonColor())
      fake.click(importButton())
      assert.equals(1, src.started)
    end)

    it("IM4 a disabled state: the line in Warm Muted (any tone but positive), a click starts nothing", function()
      load()
      local src = newSource(false, "Character Notes isn't loaded.", "negative")
      ns.SettingsPanel.SetImportSource(src)
      show()
      assert.is_false(importButton():IsEnabled())
      assert.equals("Character Notes isn't loaded.", reason().text)
      assert.same(token("muted-warm"), reasonColor())
      fake.click(importButton())
      assert.equals(0, src.started)
    end)

    it("IM5 locked: the source is not asked, the button off with the amber paused line", function()
      load()
      local src = newSource(true, "42 notes found in Character Notes", "positive")
      ns.SettingsPanel.SetImportSource(src)
      show()
      local asked = src.asked
      lock()
      assert.equals(asked, src.asked)
      assert.is_false(importButton():IsEnabled())
      assert.equals(IMPORT_PAUSED, reason().text)
      assert.same(token("status-neutral-text"), reasonColor())
      unlock()
      assert.equals(asked + 1, src.asked)
      assert.is_true(importButton():IsEnabled())
    end)

    it("IM6 a provisional lock no refresh has shown still blocks the click", function()
      load()
      local src = newSource(true, "x", "positive")
      ns.SettingsPanel.SetImportSource(src)
      show()
      fake.fire("ADDON_RESTRICTION_STATE_CHANGED", T.PvPMatch, State.Activating)
      assert.is_true(importButton():IsEnabled())
      fake.click(importButton())
      assert.equals(0, src.started)
    end)

    it("IM7 a source set while shown appears one frame later", function()
      load()
      show()
      ns.SettingsPanel.SetImportSource(newSource(true, "x", "positive"))
      assert.is_false(block():IsShown())
      fake.flush()
      assert.is_true(block():IsVisible())
    end)

    it("IM8 a failing State leaves the button off and the line empty; the rest refreshes", function()
      load({ n = 2 })
      local src = newSource(true, "x", "positive")
      ns.SettingsPanel.SetImportSource(src)
      contained.assert_contained(show, { ns = ns, env = env, fail = { { src, "State" } } })
      assert.is_false(importButton():IsEnabled())
      assert.equals("", reason().text)
      assert.equals("2 notes", countText())
    end)

    it("IM9 a failing Start is contained", function()
      load()
      local src = newSource(true, "x", "positive")
      ns.SettingsPanel.SetImportSource(src)
      show()
      contained.assert_contained(function() fake.click(importButton()) end,
        { ns = ns, env = env, fail = { { src, "Start" } } })
    end)

    it("IM10 only true enables, only a string is shown", function()
      load()
      ns.SettingsPanel.SetImportSource(newSource("yes", 42, "positive"))
      show()
      assert.is_false(importButton():IsEnabled())
      assert.equals("", reason().text)
    end)

    it("IM11 takes a source before the panel registers (an earlier Init fn) and shows it then", function()
      load({ login = false })
      local src = newSource(true, "x", "positive")
      assert.is_true(ns.SettingsPanel.SetImportSource(src))
      login()
      show()
      assert.is_true(importButton():IsVisible())
      assert.is_true(importButton():IsEnabled())
    end)
  end)

  describe("containment and non-interference", function()
    it("CT1 a click with a failing SetSetting is contained", function()
      load()
      show()
      contained.assert_contained(function() fake.click(chat()) end,
        { ns = ns, env = env, fail = { { ns.Store, "SetSetting" } } })
    end)

    it("CT2 a display with a failing Count is contained", function()
      load()
      contained.assert_contained(show, { ns = ns, env = env, fail = { { ns.Store, "Count" } } })
    end)

    it("CT3 a failing refresh is contained, and the next change refreshes again", function()
      load()
      show()
      ns.Store.Save("thrall doomhammer", {})
      contained.assert_contained(fake.flush, { ns = ns, env = env, fail = { { ns.Store, "Count" } } })
      ns.Store.Save("jaina proudmoore", {})
      fake.flush()
      assert.equals("2 notes", countText())
    end)

    it("CT4 a failing C_Timer.After is contained and does not stop later refreshes", function()
      load()
      show()
      contained.assert_contained(function() ns.Store.Save("thrall doomhammer", {}) end,
        { ns = ns, env = env, fail = { { env.C_Timer, "After" } } })
      ns.Store.Save("jaina proudmoore", {})
      fake.flush()
      assert.equals("2 notes", countText())
    end)

    it("CT5 a build that fails partway is contained, never retried, and leaves refresh inert", function()
      load()
      contained.assert_contained(show, { ns = ns, env = env, fail = { { env, "CreateFrame" } } })
      local regions, widgets = select("#", canvas():GetRegions()), #fake.widgets
      assert.is_true(regions > 0) -- the title and the rule were made before the failure
      assert.is_nil(chat())
      ns.Store.Save("thrall doomhammer", {})
      fake.flush() -- a refresh over the half-built panel would raise here
      fake.settings.close()
      show() -- and a second display must not build the title and the rule again
      assert.equals(regions, select("#", canvas():GetRegions()))
      assert.equals(widgets, #fake.widgets)
      assert.equals(1, #ns.Guard.Errors()) -- only the build's own failure
    end)

    it("NI1 no OnUpdate on any widget, and every timer is one frame", function()
      load()
      show()
      lock()
      ns.Store.Save("thrall doomhammer", {})
      fake.flush()
      for _, w in ipairs(fake.widgets) do assert.is_nil(w.scripts.OnUpdate) end
      for _, d in ipairs(fake.timerDelays) do assert.equals(0, d) end
    end)
  end)
end)
