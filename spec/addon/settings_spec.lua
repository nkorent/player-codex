-- SettingsPanel (DR-009, TASK-014): Options -> AddOns -> Player Codex. The specs reach the
-- canvas the way the player does, through the Settings fake (spec/helpers/apis.lua,
-- following Blizzard_SettingsPanel.lua): fake.settings.open() opens the panel,
-- fake.settings.select(category) displays our canvas in the panel's canvas (its OnShow),
-- fake.settings.close() hides the panel. Guard.IsChatLocked is never stubbed: the lock
-- comes from the client's restriction state (fake.changeRestriction).
-- Groups: RG registration (SET-001), TG toggles (SET-002/003), ST status line (SET-004),
-- IM the import block (TASK-015's hook), CT containment (DR-005), NI non-interference; from
-- TASK-026 the SP-* groups (the one scrolling column, How ratings look, the word boxes); from
-- TASK-032 the SW-* groups (the fourth toggle, the boxes shown only for My own words).
-- Loads the core plus SettingsPanel only, so no integration's hooks change a count.
local contained = require("spec.helpers.contained")
local design = require("spec.helpers.design")
local layout = require("spec.helpers.layout")
local secret = require("spec.helpers.secret")
local ui = require("spec.helpers.ui")

local FILES = ui.filesBefore("Core/Init.lua")
FILES[#FILES + 1] = "Core/Init.lua"
FILES[#FILES + 1] = "UI/SettingsPanel.lua"

local CHAT, TIPS, LFG = "Show ratings in chat", "Show notes in player tooltips", "Show notes in the Group Finder"
local LAST = "At least one of icon or word stays on."
local OFF = "Turn on Show word to choose the words."
local GENERIC = "Paused while Blizzard restricts addons."
local IMPORT_PAUSED = "Paused while Blizzard restricts addons. Back when it ends."
local ABOUT = "Copy notes and ratings from another notes addon. A player you already have in Player Codex keeps your note, unless the addon rates them worse: then it asks you."
local HINT = "To import from other addons, they need to be active in the game during the import."

local function bytes(r, g, b)
  return { math.floor(r * 255 + 0.5), math.floor(g * 255 + 0.5), math.floor(b * 255 + 0.5) }
end
-- A colour token of DESIGN.md itself, as three bytes.
local function token(name) return { design.bytes(design.color(name)) } end
local WHITE = { 255, 255, 255 }
local GOLD, GREY = token("gold"), token("disabled-grey")
local STATUSES = { "positive", "neutral", "negative" }
local CANVAS_W, CANVAS_H, GUTTER, COLUMN = 665, 601, 14, 651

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
    ns, env, fake = ui.load({ client = c, files = opts.files or FILES, db = db, login = opts.login, without = opts.without,
      globals = opts.globals, locale = opts.locale })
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
  local function lfg() return fake.named("PlayerCodexSettingsGroupFinder") end
  local function scroll() return fake.named("PlayerCodexSettingsScroll") end
  local function column() return scroll():GetScrollChild() end
  local function iconBox() return fake.named("PlayerCodexSettingsShowIcon") end
  local function wordBox() return fake.named("PlayerCodexSettingsShowWord") end
  local function defaultRadio() return fake.named("PlayerCodexSettingsWordsDefault") end
  local function customRadio() return fake.named("PlayerCodexSettingsWordsCustom") end
  local BOX = { positive = "Positive", neutral = "Neutral", negative = "Negative" }
  local function box(status) return fake.named("PlayerCodexSettingsWord" .. BOX[status]) end
  -- the placeholder: the one font string an InputBoxTemplate box holds (the template's are textures)
  local function hint(status)
    return fake.find(function(w) return w.kind == "FontString" and rawequal(w.parent, box(status)) end)
  end
  local function rgb(c) return bytes(c[1], c[2], c[3]) end
  local function words() return ns.Store.Setting("markerWords") end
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
  -- The reason line under the import row (TASK-040: block.Reason), and the block's heading.
  local function reason() return block().Reason end
  local function heading() return block().Heading end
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
  -- An import source (TASK-040: { List, State, Start }): List gives one entry "s", enabled unless
  -- listed is false (counting .listed); State returns the three values (counting .asked, the ids
  -- asked in .ids), Start counts .started (its ids in .ids too).
  local function newSource(enabled, line, tone, listed)
    local src = { asked = 0, started = 0, listed = 0, ids = {} }
    src.List = function()
      src.listed = src.listed + 1
      return { { id = "s", label = "Source", enabled = listed ~= false, why = listed == false and "why" or nil } }
    end
    src.State = function(id)
      src.asked = src.asked + 1
      src.ids[#src.ids + 1] = id
      return enabled, line, tone
    end
    src.Start = function(id)
      src.started = src.started + 1
      src.ids[#src.ids + 1] = id
    end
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
      assert.is_true(rawequal(column(), title:GetParent()))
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
      assert.is_true(rawequal(canvas(), scroll():GetParent()))
      for _, w in ipairs({ chat(), tips(), lfg(), iconBox(), defaultRadio(), box("neutral"), block() }) do
        assert.is_true(rawequal(column(), w:GetParent()))
      end
      fake.settings.close()
      for _, w in ipairs(made) do
        if w.kind ~= "Texture" and w.kind ~= "FontString" then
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
      it("TG1 all three are on for a fresh store (" .. c .. ", SET-002)", function()
        load({ client = c })
        show()
        assert.is_true(chat():GetChecked())
        assert.is_true(tips():GetChecked())
        assert.is_true(lfg():GetChecked())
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
      for _, case in ipairs({ { chat(), CHAT }, { tips(), TIPS }, { lfg(), LFG } }) do
        local box, label = case[1], case[2]
        assert.equals("CheckButton", box:GetObjectType())
        assert.equals("UICheckButtonTemplate", box.template)
        assert.equals(label, box.Text:GetText())
        assert.equals("GameFontNormal", box.Text:GetFontObject())
        assert.equals("LEFT", box.Text.justifyH) -- a label across the column starts at the box, not centred
        assert.equals(2, box.Text:GetMaxLines())
        assert.equals(COLUMN - 16 - 46, box.Text:GetWidth()) -- from the box to 16 short of the column's edge
        assert.is_nil(box.Text.textColor)
        assert.is_true(ns.Guard.IsWrapped(box:GetScript("OnClick")))
      end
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

  describe("import block", function()
    it("IM1 without a source: built hidden, the button \"Import\" (fit to its text, at least 84) disabled, the reason line wraps", function()
      load()
      show()
      local button = importButton()
      assert.equals("UIPanelButtonTemplate", button.template)
      assert.equals("Import", button:GetText())
      assert.equals(math.max(84, button:GetTextWidth() + 40), button:GetWidth())
      assert.is_true(button:GetWidth() >= 84)
      assert.is_false(button:IsEnabled())
      assert.is_true(ns.Guard.IsWrapped(button:GetScript("OnClick")))
      local line = reason()
      assert.is_true(line.wordWrap)
      assert.equals("GameFontHighlightSmall", line:GetFontObject())
      assert.equals(block():GetWidth(), line:GetWidth()) -- wraps across the block
      assert.is_false(block():IsShown())
      assert.equals("Import from other addons", heading():GetText())
      local about = fake.text(ABOUT)
      assert.equals("GameFontHighlightSmall", about:GetFontObject())
      assert.is_true(about.wordWrap)
      assert.same(token("muted-warm"), bytes(about.textColor[1], about.textColor[2], about.textColor[3]))
    end)

    it("IM2 takes one source with List, State and Start functions", function()
      load()
      local SP = ns.SettingsPanel
      assert.is_false(SP.SetImportSource(nil))
      assert.is_false(SP.SetImportSource({ State = function() end }))
      assert.is_false(SP.SetImportSource({ Start = function() end }))
      assert.is_false(SP.SetImportSource({ State = 1, Start = function() end }))
      assert.is_false(SP.SetImportSource({ State = function() end, Start = function() end }))
      assert.is_false(SP.SetImportSource({ List = 1, State = function() end, Start = function() end }))
      assert.is_false(SP.SetImportSource({ List = function() end, State = function() end }))
      assert.is_false(SP.SetImportSource({ List = function() end, State = function() end, Start = 1 }))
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
      assert.same({ "s", "s" }, src.ids) -- State and Start of the chosen entry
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

    it("IM5 locked: List is asked (it reads nothing then), State is not, the button off with the amber paused line", function()
      load()
      local src = newSource(true, "42 notes found in Character Notes", "positive")
      ns.SettingsPanel.SetImportSource(src)
      show()
      local asked, listed = src.asked, src.listed
      lock()
      assert.equals(asked, src.asked)
      assert.equals(listed + 1, src.listed)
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

    it("IM8b a failing List hides the block; the rest refreshes", function()
      load({ n = 2 })
      local src = newSource(true, "x", "positive")
      ns.SettingsPanel.SetImportSource(src)
      contained.assert_contained(show, { ns = ns, env = env, fail = { { src, "List" } } })
      assert.is_false(block():IsShown())
      assert.equals(0, src.asked)
      assert.equals("2 notes", countText())
    end)

    it("IM8d an empty List hides the block, with no error (no source to name)", function()
      load()
      local src = newSource(true, "x", "positive")
      src.List = function() return {} end
      ns.SettingsPanel.SetImportSource(src)
      show()
      assert.is_false(block():IsShown())
      assert.equals(0, src.asked)
      assert.same({}, ns.Guard.Errors())
    end)

    it("IM8c no entry enabled: State never asked, the button off with the \"?\" sentence in Warm Muted", function()
      load()
      local src = newSource(true, "x", "positive", false)
      ns.SettingsPanel.SetImportSource(src)
      show()
      assert.is_true(block():IsShown())
      assert.equals(0, src.asked)
      assert.is_false(importButton():IsEnabled())
      assert.equals(HINT, reason().text)
      assert.same(token("muted-warm"), reasonColor())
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

    -- Two failure points: the first CreateFrame (nothing built), and the icon preview halfway
    -- (the scroll frame, title, rule, toggles and "Show icon" exist, "Show word" does not).
    for _, case in ipairs({ { "the first CreateFrame", function() return { env, "CreateFrame" } end, 0 },
      { "the icon preview", function() return { ns.Icons, "Path" } end, 1 } }) do
      it("CT5 a build that fails at " .. case[1] .. " is contained, never retried, and leaves refresh inert", function()
        load()
        contained.assert_contained(show, { ns = ns, env = env, fail = { case[2]() } })
        local kids, widgets = select("#", canvas():GetChildren()), #fake.widgets
        assert.equals(case[3], kids)
        assert.is_nil(wordBox())
        if case[3] == 1 then
          assert.is_not_nil(fake.text("Player Codex"))
          assert.is_not_nil(iconBox())
        end
        ns.Store.Save("thrall doomhammer", {})
        fake.flush() -- a refresh over the half-built panel would raise here
        fake.settings.close()
        show() -- and a second display must not build again
        assert.equals(kids, select("#", canvas():GetChildren()))
        assert.equals(widgets, #fake.widgets)
        assert.equals(1, #ns.Guard.Errors()) -- only the build's own failure
      end)
    end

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
  ---------------------------------------------------------------------------
  -- TASK-026: one scrolling column, the Group Finder toggle and "How ratings look".
  ---------------------------------------------------------------------------
  -- The lowest bottom of every visible region and control under root (fake.rect: UIParent
  -- units, y up). A plain Frame is left out: the import block's own height is what relayout
  -- computes, so counting it would only check the column against itself.
  local function lowest(root)
    local low
    for _, w in ipairs(fake.widgets) do
      local up = w.parent
      while up and not rawequal(up, root) do up = up.parent end
      if up and w.kind ~= "Frame" and w:IsVisible() then
        local _, b = fake.rect(w)
        low = low and math.min(low, b) or b
      end
    end
    return low
  end
  local function top(w) return select(4, fake.rect(w)) end
  local function bottom(w) return select(2, fake.rect(w)) end
  local function left(w) return (fake.rect(w)) end
  local function inColumn(w) return left(w) - left(column()) end
  local function setWords(t) assert(ns.Store.SetSetting("markerWords", t)) end
  local function custom() -- the word on, my own words chosen
    assert(ns.Store.SetSetting("markerShowWord", true))
    assert(ns.Store.SetSetting("markerWordSource", "custom"))
    fake.flush()
  end
  -- The tooltip a hover on control shows: its first line, or nil when none is shown.
  local function reasonOf(control)
    fake.hover(control)
    local line = fake.tooltip.shown and rawequal(fake.tooltip.owner, control) and fake.tooltip.lines[1]
    fake.hover(nil)
    return line and (line[1] or "") or nil
  end
  -- A source whose line can change: { line = ... }.
  local function liveSource(line)
    local src = { line = line, listed = true }
    src.List = function() return src.listed and { { id = "s", label = "Source", enabled = true } } or {} end
    src.State = function() return false, src.line, "negative" end
    src.Start = function() end
    return src
  end
  local LONG = ("Character Notes isn't loaded. "):rep(40)

  describe("SP-scroll one column in a scroll frame (SET-005/006/007)", function()
    it("SP-scroll the canvas's one child is PlayerCodexSettingsScroll, the canvas less the bar's gutter", function()
      load()
      show()
      assert.equals(1, select("#", canvas():GetChildren()))
      assert.is_true(rawequal(scroll(), (canvas():GetChildren())))
      assert.equals(0, select("#", canvas():GetRegions()))
      assert.equals("ScrollFrame", scroll():GetObjectType())
      assert.equals("ScrollFrameTemplate", scroll().template)
      local cl, cb, cr, ct = fake.rect(canvas())
      assert.same({ cl, cb, cr - GUTTER, ct }, { fake.rect(scroll()) })
      local bl, _, br = fake.rect(scroll().ScrollBar)
      assert.equals(cr - GUTTER + 6, bl) -- the template's bar, 6 right of the frame
      assert.equals(cr, br) -- 8 wide: it ends at the canvas's edge
      assert.equals(CANVAS_W, cr - cl)
    end)

    for _, case in ipairs({
      { "no import source", function() end },
      { "a one-line reason", function() ns.SettingsPanel.SetImportSource(newSource(false, "x", "negative")) end },
      { "an empty reason", function() ns.SettingsPanel.SetImportSource(newSource(true, nil, "positive")) end },
      { "a 20-line reason", function() ns.SettingsPanel.SetImportSource(newSource(false, LONG, "negative")) end },
      { "locked", function() ns.SettingsPanel.SetImportSource(newSource(true, "x", "positive")); lock() end },
    }) do
      it("SP-scroll the scroll child is the column's width (horizontal range 0) and as tall as its lowest region (" .. case[1] .. ")", function()
        load()
        case[2]()
        show()
        assert.equals(COLUMN, column():GetWidth())
        assert.equals(0, scroll():GetHorizontalScrollRange())
        assert.near(top(column()) - lowest(column()), column():GetHeight(), 1e-6)
      end)
    end

    it("SP-scroll no bar and no scrolling while the column fits the canvas", function()
      load()
      show()
      assert.is_true(column():GetHeight() <= CANVAS_H)
      assert.is_false(scroll().ScrollBar:IsShown())
      fake.wheel(scroll(), -1)
      assert.equals(0, scroll():GetVerticalScroll())
    end)

    it("SP-scroll a column taller than 601 shows the bar and the wheel scrolls it; it hides when the column fits again", function()
      load()
      local src = liveSource("x")
      src.listed = false -- no source listed: no import block (1.3.0's seventh toggle makes the column with it taller than 601)
      ns.SettingsPanel.SetImportSource(src)
      show() -- the word boxes hidden (TASK-032; TASK-038's tour button makes the column with them taller than 601)
      assert.is_false(scroll().ScrollBar:IsShown())
      src.listed, src.line = true, LONG
      ns.Store.Save("thrall doomhammer", {})
      fake.flush()
      local h = column():GetHeight()
      assert.is_true(h > CANVAS_H)
      assert.is_true(scroll().ScrollBar:IsShown())
      assert.equals(h - CANVAS_H, scroll():GetVerticalScrollRange())
      local before = top(chat())
      fake.wheel(scroll(), -1) -- one notch down: 30 units (ScrollUtil's pan extent)
      assert.near(math.min(30, h - CANVAS_H), scroll():GetVerticalScroll(), 1e-6)
      assert.near(before + math.min(30, h - CANVAS_H), top(chat()), 1e-6)
      fake.wheel(scroll(), 1)
      assert.near(0, scroll():GetVerticalScroll(), 1e-6)
      src.listed = false
      ns.Store.Save("jaina proudmoore", {})
      fake.flush()
      assert.is_false(scroll().ScrollBar:IsShown())
    end)
  end)

  describe("SP-toggles three toggles (SET-002/003)", function()
    it("SP-toggles Show notes in the Group Finder writes lfgNotes only, at once, and survives a reload", function()
      load()
      show()
      fake.click(lfg())
      assert.is_false(ns.Store.Setting("lfgNotes"))
      assert.is_false(lfg():GetChecked())
      assert.is_true(ns.Store.Setting("chatIcons"))
      assert.is_true(ns.Store.Setting("tooltipNotes"))
      load({ db = env.PlayerCodexDB })
      show()
      assert.is_false(lfg():GetChecked())
      fake.click(lfg())
      assert.is_true(ns.Store.Setting("lfgNotes"))
      assert.is_true(lfg():GetChecked())
    end)

    it("SP-toggles a stored lfgNotes = false shows unchecked, and a store change follows one frame later", function()
      load({ db = { version = 1, client = "forever", notes = {}, settings = { lfgNotes = false } } })
      show()
      assert.is_false(lfg():GetChecked())
      ns.Store.SetSetting("lfgNotes", true)
      fake.flush()
      assert.is_true(lfg():GetChecked())
    end)
  end)

  describe("SP-show Show icon and Show word (SET-008/009, MARK-001/002)", function()
    it("SP-show defaults: Show icon checked and disabled, grey, with its reason; Show word unchecked, enabled, gold, no tooltip", function()
      load()
      show()
      assert.is_true(iconBox():GetChecked())
      assert.is_false(iconBox():IsEnabled())
      assert.same(GREY, rgb(iconBox().Text.textColor))
      assert.equals(LAST, reasonOf(iconBox()))
      assert.is_false(wordBox():GetChecked())
      assert.is_true(wordBox():IsEnabled())
      assert.same(GOLD, rgb(wordBox().Text.textColor))
      assert.is_nil(reasonOf(wordBox()))
      assert.equals("Show icon", iconBox().Text:GetText())
      assert.equals("Show word", wordBox().Text:GetText())
    end)

    it("SP-show checking Show word stores true and enables Show icon; unchecking Show icon stores false and disables Show word", function()
      load()
      show()
      fake.click(wordBox())
      assert.is_true(ns.Store.Setting("markerShowWord"))
      assert.is_true(wordBox():GetChecked())
      assert.is_true(iconBox():IsEnabled())
      assert.is_true(wordBox():IsEnabled())
      assert.is_nil(reasonOf(iconBox()))
      fake.click(iconBox())
      assert.is_false(ns.Store.Setting("markerShowIcon"))
      assert.is_false(iconBox():GetChecked())
      assert.is_true(iconBox():IsEnabled())
      assert.is_false(wordBox():IsEnabled())
      assert.same(GREY, rgb(wordBox().Text.textColor))
      assert.equals(LAST, reasonOf(wordBox()))
      fake.click(iconBox())
      assert.is_true(ns.Store.Setting("markerShowIcon"))
      assert.is_true(wordBox():IsEnabled())
    end)

    it("SP-show no click stores both off: the last checked box ignores clicks, and its handler run anyway changes nothing", function()
      load()
      show()
      fake.click(iconBox())
      iconBox():GetScript("OnClick")()
      assert.is_true(ns.Store.Setting("markerShowIcon"))
      assert.is_false(ns.Store.Setting("markerShowWord"))
      assert.is_true(iconBox():GetChecked())
      fake.click(wordBox())
      fake.click(iconBox())
      wordBox():GetScript("OnClick")()
      assert.is_true(ns.Store.Setting("markerShowWord"))
      assert.is_false(ns.Store.Setting("markerShowIcon"))
      assert.is_true(wordBox():GetChecked())
    end)

    -- The three allowed (icon, word) pairs times the word source: every dependent control's
    -- checked state, enabled state and reason, spelled out per cell (the word-only pair is the
    -- main use of own words: its radios and boxes must stay enabled and typable). The boxes:
    -- { shown, enabled, reason }; hidden with the default words (TASK-032), so no reason then.
    local NONE = false -- no reason: nil in a cell, spelled out so a missing one reads as a mistake
    for _, cell in ipairs({
      { "icon only, Good / Neutral / Bad", true, false, "default",
        { icon = { true, false, LAST }, word = { false, true, NONE }, default = { true, false, OFF },
          custom = { false, false, OFF }, boxes = { false, false } } },
      { "icon only, My own words chosen", true, false, "custom",
        { icon = { true, false, LAST }, word = { false, true, NONE }, default = { false, false, OFF },
          custom = { true, false, OFF }, boxes = { true, false, OFF } } },
      { "icon and word, Good / Neutral / Bad", true, true, "default",
        { icon = { true, true, NONE }, word = { true, true, NONE }, default = { true, true, NONE },
          custom = { false, true, NONE }, boxes = { false, false } } },
      { "icon and word, My own words chosen", true, true, "custom",
        { icon = { true, true, NONE }, word = { true, true, NONE }, default = { false, true, NONE },
          custom = { true, true, NONE }, boxes = { true, true, NONE } } },
      { "word only, Good / Neutral / Bad", false, true, "default",
        { icon = { false, true, NONE }, word = { true, false, LAST }, default = { true, true, NONE },
          custom = { false, true, NONE }, boxes = { false, false } } },
      { "word only, My own words chosen", false, true, "custom",
        { icon = { false, true, NONE }, word = { true, false, LAST }, default = { false, true, NONE },
          custom = { true, true, NONE }, boxes = { true, true, NONE } } },
    }) do
      it("SP-show " .. cell[1] .. ": checked state, enabled state and reason of every dependent control", function()
        load({ db = { version = 1, client = "forever", notes = {},
          settings = { markerShowIcon = cell[2], markerShowWord = cell[3], markerWordSource = cell[4] } } })
        show()
        local want = cell[5]
        for _, c in ipairs({ { "Show icon", iconBox(), want.icon }, { "Show word", wordBox(), want.word },
          { "Good / Neutral / Bad", defaultRadio(), want.default }, { "My own words", customRadio(), want.custom } }) do
          local what, control, expected = c[1], c[2], c[3]
          assert.equals(expected[1], control:GetChecked(), what .. " checked")
          assert.equals(expected[2], control:IsEnabled(), what .. " enabled")
          assert.equals(expected[3] or nil, reasonOf(control), what .. " reason")
        end
        for _, s in ipairs(STATUSES) do
          assert.equals(want.boxes[1], box(s):IsVisible(), s .. " box shown")
          assert.equals(want.boxes[2], box(s):IsEnabled(), s .. " box enabled")
          if want.boxes[1] then assert.equals(want.boxes[3] or nil, reasonOf(box(s)), s .. " box reason") end
        end
      end)
    end

    it("SP-show word only with My own words: the boxes take focus and typing, and store the words", function()
      load({ db = { version = 1, client = "forever", notes = {},
        settings = { markerShowIcon = false, markerShowWord = true, markerWordSource = "custom" } } })
      show()
      for _, s in ipairs(STATUSES) do
        local b = box(s)
        b:SetFocus()
        assert.is_true(b:HasFocus(), s)
        fake.type(b, "Mine " .. s:sub(1, 1))
        assert.equals("Mine " .. s:sub(1, 1), words()[s])
      end
    end)

    it("SP-show leaving a control hides only its own tooltip", function()
      load()
      show()
      fake.hover(iconBox())
      assert.is_true(fake.tooltip.shown)
      env.GameTooltip:SetOwner(env.UIParent, "ANCHOR_CURSOR")
      env.GameTooltip:SetText("someone else's")
      env.GameTooltip:Show()
      iconBox():GetScript("OnLeave")()
      assert.is_true(fake.tooltip.shown)
      assert.equals("someone else's", fake.tooltip.lines[1][1])
    end)

    it("SP-show a reason tooltip sits on the control's right (ANCHOR_RIGHT), in white, wrapping", function()
      load()
      show()
      fake.hover(iconBox())
      assert.is_true(rawequal(iconBox(), fake.tooltip.owner))
      assert.equals("ANCHOR_RIGHT", fake.tooltip.anchor)
      local line = fake.tooltip.lines[1]
      assert.same({ LAST, 1, 1, 1, true }, { line[1], line[2], line[3], line[4], line.wrap })
      fake.hover(nil)
    end)

    it("SP-show the icon preview: the three status icons at 16, 4 apart, beside the label, centred on its row", function()
      load()
      show()
      local icons = fake.findAll(function(w)
        return w.kind == "Texture" and rawequal(w.parent, column()) and (w.texture or ""):find("Status%-") ~= nil
      end)
      assert.equals(3, #icons)
      local _, ib, _, it = fake.rect(iconBox())
      for i, name in ipairs({ "Positive", "Neutral", "Negative" }) do
        local t = icons[i]
        assert.equals("Interface\\AddOns\\PlayerCodex\\Media\\Status-" .. name, t.texture)
        assert.same({ 16, 16 }, { t:GetSize() })
        assert.is_true(t:IsVisible())
        local l, b, _, tt = fake.rect(t)
        assert.equals(346 + (i - 1) * 20, l - left(column()))
        assert.near((ib + it) / 2, (b + tt) / 2, 1e-6)
      end
      assert.is_true(select(3, fake.rect(iconBox().Text)) <= left(icons[1]) - 16)
    end)
  end)

  describe("SP-source the word radios (SET-010, MARK-004/005)", function()
    it("SP-source while the word shows both radios are enabled; custom stores 'custom' and default 'default', one checked", function()
      load()
      show()
      fake.click(wordBox())
      assert.is_true(defaultRadio():IsEnabled())
      assert.is_true(customRadio():IsEnabled())
      assert.is_true(defaultRadio():GetChecked())
      assert.is_false(customRadio():GetChecked())
      fake.click(customRadio())
      assert.equals("custom", ns.Store.Setting("markerWordSource"))
      assert.is_false(defaultRadio():GetChecked())
      assert.is_true(customRadio():GetChecked())
      fake.click(customRadio()) -- the client unchecks a checked radio on a click: the panel checks it again
      assert.equals("custom", ns.Store.Setting("markerWordSource"))
      assert.is_true(customRadio():GetChecked())
      fake.click(defaultRadio())
      assert.equals("default", ns.Store.Setting("markerWordSource"))
      assert.is_true(defaultRadio():GetChecked())
      assert.is_false(customRadio():GetChecked())
      assert.same(GOLD, rgb(defaultRadio().text.textColor))
      assert.is_nil(reasonOf(defaultRadio()))
    end)

    it("SP-source while the word is off both radios are disabled, grey, with the reason, still showing the stored source", function()
      load({ db = { version = 1, client = "forever", notes = {}, settings = { markerWordSource = "custom" } } })
      show()
      for _, r in ipairs({ defaultRadio(), customRadio() }) do
        assert.equals("UIRadioButtonTemplate", r.template)
        assert.is_false(r:IsEnabled())
        assert.same(GREY, rgb(r.text.textColor))
        assert.equals(OFF, reasonOf(r))
      end
      assert.is_true(customRadio():GetChecked())
      assert.is_false(defaultRadio():GetChecked())
    end)

    it("SP-source a reason shown on a radio follows when the word turns on or off elsewhere", function()
      load()
      show()
      fake.hover(customRadio())
      assert.equals(OFF, fake.tooltip.lines[1][1])
      ns.Store.SetSetting("markerShowWord", true)
      fake.flush()
      assert.is_false(fake.tooltip.shown)
      ns.Store.SetSetting("markerShowWord", false)
      fake.flush()
      assert.is_true(fake.tooltip.shown)
      assert.equals(OFF, fake.tooltip.lines[1][1])
      fake.hover(nil)
      assert.is_false(fake.tooltip.shown)
      ns.Store.SetSetting("markerShowWord", true)
      fake.flush()
      ns.Store.SetSetting("markerShowWord", false)
      fake.flush()
      assert.is_false(fake.tooltip.shown) -- the cursor left: nothing comes back
    end)

    it("SP-source the default radio previews Good, Neutral and Bad in their lifted hues, 8 apart", function()
      load()
      show()
      local last
      for _, case in ipairs({ { "Good", "positive" }, { "Neutral", "neutral" }, { "Bad", "negative" } }) do
        local w = fake.find(function(x)
          return x.kind == "FontString" and x.text == case[1] and rawequal(x.parent, column())
        end)
        assert.equals("GameFontNormalSmall", w:GetFontObject())
        assert.same(token("status-" .. case[2] .. "-text"), rgb(w.textColor))
        if last then
          assert.near(select(3, fake.rect(last)) + 8, left(w), 1e-6)
        else
          assert.equals(346, inColumn(w))
        end
        last = w
      end
    end)
  end)

  describe("SP-words the word boxes (SET-011, MARK-009)", function()
    it("SP-words typing Ninja into the negative box stores markerWords.negative = 'Ninja' at once, the others kept", function()
      load()
      show()
      custom()
      setWords({ positive = "Ace", neutral = "", negative = "" })
      fake.flush()
      box("negative"):SetFocus()
      fake.type(box("negative"), "Ninja")
      assert.same({ positive = "Ace", neutral = "", negative = "Ninja" }, words())
    end)

    it("SP-words the boxes: InputBoxTemplate, 12 letters, after their gold status labels, text in the lifted hue", function()
      load()
      show()
      custom()
      for _, s in ipairs(STATUSES) do
        local b = box(s)
        assert.equals("InputBoxTemplate", b.template)
        assert.same({ 180, 20 }, { b:GetSize() }) -- the template's 20-unit art; 12 wide letters
        assert.equals(12, b:GetMaxLetters())
        assert.same(token("status-" .. s .. "-text"), rgb(b.textColor))
        local _, bb0, _, bt0 = fake.rect(b)
        local label = fake.find(function(w) -- the text left of the box, on its line
          if w.kind ~= "FontString" or not rawequal(w.parent, column()) then return false end
          local _, lb0, lr0, lt0 = fake.rect(w)
          return lr0 <= left(b) and math.abs((lb0 + lt0) - (bb0 + bt0)) < 1e-6
        end)
        assert.equals(BOX[s], label:GetText())
        assert.equals("GameFontNormal", label:GetFontObject())
        assert.is_nil(label.textColor)
        local _, lb, lr, lt = fake.rect(label)
        local _, bb, _, bt = fake.rect(b)
        assert.near((lb + lt) / 2, (bb + bt) / 2, 1e-6)
        assert.is_true(lr + 12 <= left(b) + 1e-6)
      end
    end)

    for _, case in ipairs({
      { "the word off, My own words chosen", { markerWordSource = "custom" }, OFF },
    }) do
      it("SP-words with " .. case[1] .. " the boxes are disabled, grey, with the reason " .. case[3], function()
        load({ db = { version = 1, client = "forever", notes = {}, settings = case[2] } })
        show()
        setWords({ positive = "Ace", neutral = "", negative = "" })
        fake.flush()
        for _, s in ipairs(STATUSES) do
          assert.is_false(box(s):IsEnabled())
          assert.same(GREY, rgb(box(s).textColor))
          assert.same(GREY, rgb(hint(s).textColor))
          assert.equals(case[3], reasonOf(box(s)))
        end
        assert.equals("Ace", box("positive"):GetText())
        assert.is_false(hint("positive"):IsShown())
        assert.is_true(hint("neutral"):IsShown())
      end)
    end

    it("SP-words leaving a disabled box hides its reason; a tooltip someone else owns stays", function()
      load({ db = { version = 1, client = "forever", notes = {}, settings = { markerWordSource = "custom" } } })
      show() -- My own words with the word off: the boxes shown and disabled (TASK-032)
      fake.hover(box("neutral"))
      assert.is_true(fake.tooltip.shown)
      assert.is_true(rawequal(box("neutral"), fake.tooltip.owner))
      fake.hover(nil)
      assert.is_false(fake.tooltip.shown)
      fake.hover(box("neutral"))
      env.GameTooltip:SetOwner(env.UIParent, "ANCHOR_CURSOR")
      env.GameTooltip:SetText("someone else's")
      env.GameTooltip:Show()
      box("neutral"):GetScript("OnLeave")()
      assert.is_true(fake.tooltip.shown)
      assert.equals("someone else's", fake.tooltip.lines[1][1])
    end)

    it("SP-words enabled while the word shows and My own words is chosen: no reason; an empty box shows its default word in Placeholder Ink", function()
      load()
      show()
      custom()
      for _, case in ipairs({ { "positive", "Good" }, { "neutral", "Neutral" }, { "negative", "Bad" } }) do
        local s = case[1]
        assert.is_true(box(s):IsEnabled())
        assert.is_nil(reasonOf(box(s)))
        assert.equals("", box(s):GetText())
        assert.is_true(hint(s):IsVisible())
        assert.equals(case[2], hint(s):GetText())
        assert.equals("ChatFontNormal", hint(s):GetFontObject())
        assert.same(token("placeholder-ink"), rgb(hint(s).textColor))
      end
      box("neutral"):SetFocus()
      fake.type(box("neutral"), "M")
      assert.is_false(hint("neutral"):IsShown())
      fake.type(box("neutral"), "")
      assert.is_true(hint("neutral"):IsShown())
    end)

    for _, case in ipairs({ { "nothing", "" }, { "spaces only", "   " } }) do
      it("SP-words emptying a box (" .. case[1] .. ") clears the stored word; the box then shows its default word as a placeholder", function()
        load()
        show()
        custom()
        setWords({ positive = "Ace", neutral = "Meh", negative = "Rat" })
        fake.flush()
        local b = box("neutral")
        b:SetFocus()
        assert.equals("Meh", b:GetText())
        fake.type(b, case[2])
        assert.same({ positive = "Ace", neutral = "", negative = "Rat" }, words())
        b:ClearFocus()
        assert.equals("", b:GetText())
        assert.is_true(hint("neutral"):IsShown())
        assert.equals("Neutral", hint("neutral"):GetText())
      end)
    end

    it("SP-words a stored word that is not a string (a hand-edited file) shows an empty box", function()
      load()
      show()
      custom()
      env.PlayerCodexDB.settings.markerWords.neutral = 7
      ns.Store.Save("thrall doomhammer", {})
      fake.flush()
      assert.equals("", box("neutral"):GetText())
      assert.is_true(hint("neutral"):IsShown())
    end)

    it("SP-words a 13th letter is refused, in letters, not bytes (12 CJK letters fill the box)", function()
      load()
      show()
      custom()
      box("positive"):SetFocus()
      fake.type(box("positive"), ("界"):rep(13))
      assert.equals(("界"):rep(12), box("positive"):GetText())
      assert.equals(("界"):rep(12), words().positive)
    end)
  end)

  describe("SP-type typing in a box (SET-013)", function()
    it("SP-type 'Ninja', ' ', 'looter' keeps the space in the focused box and stores 'Ninja looter'", function()
      load()
      show()
      custom()
      local b = box("negative")
      b:SetFocus()
      fake.type(b, "Ninja")
      assert.equals("Ninja", words().negative)
      local set = ui.spy(ns.Store, "SetSetting")
      fake.type(b, "Ninja ")
      assert.equals("Ninja ", b:GetText())
      assert.equals("Ninja", words().negative)
      assert.equals(0, set.n) -- cleaned, nothing changed: nothing saved
      fake.type(b, "Ninja looter")
      assert.equals("Ninja looter", b:GetText())
      assert.equals("Ninja looter", words().negative)
    end)

    for _, case in ipairs({ { "focus loss", function(b) b:ClearFocus() end }, { "Enter", function(b) fake.pressEnter(b) end } }) do
      it("SP-type the box shows the cleaned stored word after " .. case[1], function()
        load()
        show()
        custom()
        local b = box("neutral")
        b:SetFocus()
        fake.type(b, "  Meh \t")
        assert.equals("  Meh \t", b:GetText())
        assert.equals("Meh", words().neutral)
        ns.Store.Save("thrall doomhammer", {}) -- a refresh while focused leaves the text alone
        fake.flush()
        assert.equals("  Meh \t", b:GetText())
        case[2](b)
        assert.is_false(b:HasFocus())
        assert.equals("Meh", b:GetText())
      end)
    end

    it("SP-type an external change refreshes an unfocused box one frame later, never a focused one", function()
      load()
      show()
      custom()
      box("positive"):SetFocus()
      fake.type(box("positive"), "Ace")
      setWords({ positive = "Hero", neutral = "Meh", negative = "Rat" })
      fake.flush()
      assert.equals("Ace", box("positive"):GetText())
      assert.equals("Meh", box("neutral"):GetText())
      assert.equals("Rat", box("negative"):GetText())
      box("positive"):ClearFocus()
      assert.equals("Hero", box("positive"):GetText())
    end)

    it("SP-type a refresh never calls Store.SetSetting", function()
      load()
      show()
      custom()
      setWords({ positive = "Hero", neutral = "", negative = "Rat" })
      local set = ui.spy(ns.Store, "SetSetting")
      fake.flush()
      assert.equals("Hero", box("positive"):GetText())
      fake.settings.close()
      show()
      ns.Store.Save("thrall doomhammer", {})
      fake.flush()
      assert.equals(0, set.n)
    end)

    it("SP-type a box text it cannot read is vetted first and saves nothing: the stored word stays", function()
      load()
      show()
      custom()
      setWords({ positive = "Ace", neutral = "", negative = "" })
      fake.flush()
      local b = box("positive")
      b:SetFocus()
      local s = secret.new("string")
      b.text = s -- the client hands the box's own text back (DR-010: vetted like any client value)
      b:GetScript("OnTextChanged")(b, true)
      assert.is_true(fake.secretCalls.vetted(s))
      assert.equals("Ace", words().positive)
      assert.is_false(hint("positive"):IsShown())
      assert.same({}, env.errors)
    end)

    it("SP-type an unreadable box text is vetted on every path that reads it: a refresh unfocused, a refresh focused, focus loss", function()
      load()
      show()
      custom()
      setWords({ positive = "Ace", neutral = "", negative = "" })
      fake.flush()
      local b = box("positive")
      local function unreadable(path)
        local s = secret.new("string")
        b.text = s -- the client hands the box's own text back
        path()
        assert.is_true(fake.secretCalls.vetted(s))
        assert.same({}, env.errors)
        assert.equals("Ace", words().positive)
      end
      unreadable(function() -- show() reads it to compare with the stored word
        ns.Store.Save("thrall doomhammer", {})
        fake.flush()
      end)
      b:SetFocus()
      unreadable(function() -- while focused only the placeholder reads it
        ns.Store.Save("jaina proudmoore", {})
        fake.flush()
      end)
      unreadable(function() b:ClearFocus() end) -- OnEditFocusLost: show() again
    end)

    for _, case in ipairs({ { "a number", 7 }, { "nothing", nil }, { "a boolean", true }, { "a table", {} } }) do
      it("SP-type a box text that is " .. case[1] .. " saves nothing: the stored word stays", function()
        load()
        show()
        custom()
        setWords({ positive = "Ace", neutral = "", negative = "" })
        fake.flush()
        local b = box("positive")
        b:SetFocus()
        b.text = case[2]
        b:GetScript("OnTextChanged")(b, true)
        assert.equals("Ace", words().positive)
        assert.same({}, env.errors)
      end)
    end
  end)

  describe("SP-keys the boxes' keys (SET-014)", function()
    it("SP-keys no box takes the focus by itself; a click focuses one, with the stock highlight, cleared on focus loss", function()
      load()
      show()
      custom()
      for _, s in ipairs(STATUSES) do
        assert.is_false(box(s):IsAutoFocus())
        assert.is_false(box(s):HasFocus())
      end
      fake.type(box("neutral"), "Meh")
      fake.click(box("neutral"))
      assert.is_true(box("neutral"):HasFocus())
      assert.is_true(fake.highlighted(box("neutral")))
      box("neutral"):ClearFocus()
      assert.is_false(fake.highlighted(box("neutral")))
    end)

    it("SP-keys Enter and Escape clear the focus; Escape in a box never closes the Options window", function()
      load()
      show()
      custom()
      fake.click(box("positive"))
      fake.pressEnter(box("positive"))
      assert.is_false(box("positive"):HasFocus())
      fake.click(box("positive"))
      assert.equals("editbox", fake.escape())
      assert.is_false(box("positive"):HasFocus())
      assert.is_true(fake.settings.panel:IsShown())
      assert.equals("settings", fake.escape()) -- the next Escape closes Options
      assert.is_false(fake.settings.panel:IsShown())
    end)

    it("SP-keys Tab runs Positive, Neutral, Negative and back to Positive; Shift+Tab runs the other way", function()
      load()
      show()
      custom()
      fake.click(box("positive"))
      local focused = {}
      local function tab()
        local from = fake.find(function(w) return w.kind == "EditBox" and w.focused end)
        from:GetScript("OnTabPressed")(from)
        local to = fake.find(function(w) return w.kind == "EditBox" and w.focused end)
        focused[#focused + 1] = to:GetName()
      end
      for _ = 1, 3 do tab() end
      fake.shift(true)
      for _ = 1, 3 do tab() end
      local P, N, X = "PlayerCodexSettingsWordPositive", "PlayerCodexSettingsWordNeutral", "PlayerCodexSettingsWordNegative"
      assert.same({ N, X, P, X, N, P }, focused)
    end)

    it("SP-keys a disabled box takes no focus: not by a click, nor SetFocus, and a focused box gives it up when disabled", function()
      load({ db = { version = 1, client = "forever", notes = {}, settings = { markerWordSource = "custom" } } })
      show() -- My own words with the word off: the boxes shown and disabled (TASK-032)
      fake.click(box("positive"))
      box("positive"):SetFocus()
      assert.is_false(box("positive"):HasFocus())
      custom()
      fake.click(box("positive"))
      fake.type(box("positive"), "Ace")
      assert.is_true(box("positive"):HasFocus())
      fake.click(defaultRadio())
      assert.is_false(box("positive"):HasFocus())
      assert.is_false(box("positive"):IsEnabled())
      assert.equals("Ace", box("positive"):GetText())
    end)
  end)

  describe("SP-layout the settings column (DESIGN.md Settings Column)", function()
    it("SP-layout top to bottom: title, rule, the toggles, How ratings look, the status line, the import block", function()
      load()
      ns.SettingsPanel.SetImportSource(newSource(true, "x", "positive"))
      show()
      custom() -- the boxes shown (TASK-032)
      local rule = fake.find(function(w) return w.kind == "Texture" and w.atlas == "Options_HorizontalDivider" end)
      assertPoint(fake.text("Player Codex"), 1, "TOPLEFT", column(), "TOPLEFT", 7, -22)
      assertPoint(rule, 1, "TOPLEFT", column(), "TOPLEFT", 0, -50)
      assertPoint(rule, 2, "TOPRIGHT", column(), "TOPRIGHT", 0, -50)
      assert.is_true(rule.useAtlasSize)
      local order = { fake.text("Player Codex"), chat(), tips(), lfg(), fake.named("PlayerCodexSettingsLists"),
        fake.named("PlayerCodexSettingsAskAfterGroup"), fake.named("PlayerCodexSettingsMinimap"), -- 1.2.0, 1.1.0
        fake.text("How ratings look"), iconBox(),
        wordBox(), defaultRadio(), customRadio(), box("positive"), box("neutral"), box("negative"), fake.text("Status"),
        heading(), importButton() }
      for i = 2, #order do assert.is_true(top(order[i]) < top(order[i - 1]), "row " .. i) end
      assert.equals(top(column()) - 62, top(chat()))
    end)

    it("SP-layout spacing: check rows touch, the other rows 12 apart, sections 16 apart; insets 16, 32 and 48", function()
      load()
      ns.SettingsPanel.SetImportSource(newSource(true, "x", "positive"))
      show()
      custom() -- the boxes shown (TASK-032)
      local look, lists = fake.text("How ratings look"), fake.named("PlayerCodexSettingsLists")
      local minimap = fake.named("PlayerCodexSettingsMinimap") -- 1.1.0 (TASK-047)
      assert.equals(bottom(chat()), top(tips()))
      assert.equals(bottom(tips()), top(lfg()))
      assert.equals(bottom(lfg()), top(lists))
      local ask = fake.named("PlayerCodexSettingsAskAfterGroup") -- 1.2.0 (TASK-051)
      local accept = fake.named("PlayerCodexSettingsAcceptShared") -- 1.3.0 (TASK-053)
      assert.equals(bottom(lists), top(ask))
      assert.equals(bottom(ask), top(accept))
      local guild = fake.named("PlayerCodexSettingsGuildSync") -- 1.5.0 (TASK-058)
      assert.equals(bottom(accept), top(guild))
      assert.equals(bottom(guild), top(minimap))
      assert.equals(bottom(minimap) - 16, top(look))
      assert.equals(bottom(look) - 4, top(iconBox()))
      assert.equals(bottom(iconBox()), top(wordBox()))
      assert.equals(bottom(wordBox()) - 12, top(defaultRadio()))
      assert.equals(bottom(defaultRadio()) - 12, top(customRadio()))
      assert.equals(bottom(customRadio()) - 12, top(box("positive")))
      assert.equals(bottom(box("positive")) - 12, top(box("neutral")))
      assert.equals(bottom(box("neutral")) - 12, top(box("negative")))
      assert.equals(bottom(box("negative")) - 16, top(fake.text("Status")))
      assert.equals(bottom((select(3, statusLine()))) - 16, top(fake.named("PlayerCodexSettingsTour"))) -- TASK-038
      assert.equals(bottom(fake.named("PlayerCodexSettingsTour")) - 16, top(block()))
      for _, w in ipairs({ chat(), tips(), lfg(), lists, look, iconBox(), wordBox(), fake.text("Status"), block() }) do
        assert.equals(16, inColumn(w))
      end
      assert.equals(32, inColumn(defaultRadio()))
      assert.equals(32, inColumn(customRadio()))
      assert.equals(48, inColumn(fake.text("Positive")))
      assert.equals(COLUMN - 32, block():GetWidth())
    end)

    it("SP-layout the status line: the state 10 right of Status, wrapping to 16 short of the column's edge, the count 4 under it", function()
      load()
      lock()
      show()
      local label, st, cnt = statusLine()
      local _, _, lr, lt = fake.rect(label)
      local sl, sb, sr, stop = fake.rect(st)
      assert.equals(lr + 10, sl)
      assert.equals(lt, stop)
      assert.equals(left(column()) + COLUMN - 16, sr)
      assert.equals(2, st:GetMaxLines())
      local cl, _, cr, ct = fake.rect(cnt)
      assert.same({ sl, sb - 4, sr }, { cl, ct, cr })
      assert.is_false(cnt:CanWordWrap())
      assert.equals("GameFontHighlightSmall", cnt:GetFontObject())
    end)

    -- deDE too: SC128 (a gap that grows only where the texts are not English) moved nothing in
    -- the English layout, and layout_spec's column check has room for it
    for _, locale in ipairs({ "enUS", "deDE" }) do
      it("SP-layout the import block in " .. locale .. ": heading at its top left, the description 4 under it, the 25-high row 10 under that, the reason 6 under the row", function()
        load({ locale = locale })
        ns.SettingsPanel.SetImportSource(newSource(false, "Character Notes isn't loaded.", "negative"))
        show()
        local head, about = heading(), block().About
        if locale == "enUS" then assert.equals(ABOUT, about:GetText()) else assert.are_not.equal(ABOUT, about:GetText()) end
        local dropdown, label = fake.named("PlayerCodexSettingsImportSource"), block().Label
        for _, w in ipairs({ head, about, label, dropdown, fake.named("PlayerCodexSettingsImportHelp"), importButton(), reason() }) do
          assert.is_true(rawequal(block(), w:GetParent()), "not a child of the import block")
        end
        assertPoint(head, 1, "TOPLEFT", block(), "TOPLEFT", 0, 0)
        assertPoint(about, 1, "TOPLEFT", head, "BOTTOMLEFT", 0, -4)
        local rowTop = bottom(about) - 10
        assert.near(rowTop, top(dropdown), 1e-6)
        assert.near((top(label) + bottom(label)) / 2, (top(dropdown) + bottom(dropdown)) / 2, 1e-6) -- centred on the row
        assert.near((top(importButton()) + bottom(importButton())) / 2, (top(dropdown) + bottom(dropdown)) / 2, 1e-6)
        assert.equals(22, importButton():GetHeight())
        assert.near(bottom(dropdown) - 6, top(reason()), 1e-6)
        for _, w in ipairs({ about, reason() }) do
          assert.equals(block():GetWidth(), w:GetWidth()) -- wraps across the block
          assert.equals("LEFT", w.justifyH)
          assert.equals(1, #w.points)
        end
        assert.near(bottom(reason()), bottom(block()), 1e-6) -- the block is as tall as its lines
      end)
    end

    it("SP-layout fonts: toggle, checkbox, radio and box labels gold GameFontNormal; the heading GameFontHighlight like Import", function()
      load()
      show()
      custom()
      local look = fake.text("How ratings look")
      assert.equals("GameFontHighlight", look:GetFontObject())
      assert.equals(heading():GetFontObject(), look:GetFontObject())
      for _, b in ipairs({ chat(), tips(), lfg(), iconBox(), wordBox() }) do
        assert.equals("GameFontNormal", b.Text:GetFontObject())
        assert.is_true(b.Text.textColor == nil or rgb(b.Text.textColor)[2] == GOLD[2] and rgb(b.Text.textColor)[1] == GOLD[1])
      end
      for _, r in ipairs({ defaultRadio(), customRadio() }) do
        assert.equals("GameFontNormal", r.text:GetFontObject())
        assert.same(GOLD, rgb(r.text.textColor))
        assert.equals(2, r.text:GetMaxLines())
      end
      assert.equals(346 - 16 - 53, defaultRadio().text:GetWidth()) -- stops 16 short of the preview
      assert.equals(COLUMN - 16 - 53, customRadio().text:GetWidth())
      assert.equals(346 - 16 - 46, iconBox().Text:GetWidth())
    end)

    it("SP-layout a label is part of its control's click target", function()
      load()
      show()
      for _, b in ipairs({ chat(), iconBox(), wordBox() }) do
        assert.same({ 0, -(b.Text:GetWidth() - 2), 0, 0 }, { b:GetHitRectInsets() })
      end
      for _, r in ipairs({ defaultRadio(), customRadio() }) do
        assert.same({ 0, -(r.text:GetWidth() + 5), 0, 0 }, { r:GetHitRectInsets() })
      end
    end)
  end)

  describe("SP-locked the column while Blizzard restricts addons (SET-012, SAFE-009)", function()
    it("SP-locked toggles, check boxes, radios and boxes still write the store; the import button stays disabled with its reason", function()
      load()
      local src = newSource(true, "x", "positive")
      ns.SettingsPanel.SetImportSource(src)
      show()
      lock()
      fake.click(lfg())
      assert.is_false(ns.Store.Setting("lfgNotes"))
      fake.click(wordBox())
      assert.is_true(ns.Store.Setting("markerShowWord"))
      fake.click(customRadio())
      assert.equals("custom", ns.Store.Setting("markerWordSource"))
      fake.click(box("neutral"))
      fake.type(box("neutral"), "Meh")
      assert.equals("Meh", words().neutral)
      assert.is_false(importButton():IsEnabled())
      assert.equals(IMPORT_PAUSED, reason().text)
      fake.click(importButton())
      assert.equals(0, src.started)
    end)
  end)

  describe("SP-follow the open windows follow the panel (SET-003, NOTE-017)", function()
    it("SP-follow a word typed in the panel relabels the open note window at once", function()
      ns, env, fake = ui.load({ db = { version = 1, client = "forever", notes = notes(1) } })
      T, State = env.Enum.AddOnRestrictionType, env.Enum.AddOnRestrictionState
      show()
      custom()
      ns.NoteWindow.Open("player1 realm", {})
      fake.click(box("negative"))
      fake.type(box("negative"), "Rat")
      assert.equals("Rat", env.PlayerCodexNoteWindow.Statuses[3].Label:GetText())
    end)
  end)
  ---------------------------------------------------------------------------
  -- TASK-032: the fourth toggle, and the word boxes shown only for My own words.
  ---------------------------------------------------------------------------
  local LISTS = "Show ratings in player lists"
  local RETIRED = "Choose My own words to type your own."
  local ROWS = 3 * (12 + 20) -- the boxes' rows: ROW_GAP and a box's 20-unit art, three times
  local function lists() return fake.named("PlayerCodexSettingsLists") end
  -- status's label: the gold GameFontNormal status label in the column (the default-word
  -- preview's "Neutral" is GameFontNormalSmall)
  local function boxLabel(status)
    return fake.find(function(w)
      return w.kind == "FontString" and rawequal(w.parent, column()) and w.text == BOX[status]
        and w:GetFontObject() == "GameFontNormal"
    end)
  end
  local function boxesShown(want, what)
    for _, s in ipairs(STATUSES) do
      assert.equals(want, box(s):IsVisible(), (what or "") .. " " .. s .. " box")
      assert.equals(want, boxLabel(s):IsVisible(), (what or "") .. " " .. s .. " label")
    end
  end
  local function focused()
    return fake.find(function(w) return w.kind == "EditBox" and w.focused == true end)
  end
  -- Where the regions under the boxes are, and the column's height.
  local function measure()
    return { status = top(fake.text("Status")), import = top(block()), button = top(importButton()),
      height = column():GetHeight() }
  end
  -- Every drawn part of the column (texts, check buttons, boxes, buttons, the previews' icons)
  -- left of the canvas's edge less the bar's gutter and apart from every other, a control and
  -- its own label or placeholder excepted; every text inside its holder (enUS: layout_spec's
  -- SW-widest runs the other profiles).
  local function apart()
    local parts, edge = {}, select(3, fake.rect(canvas())) - GUTTER
    for _, w in ipairs(fake.widgets) do
      local up = w.parent
      while up and not rawequal(up, column()) do up = up.parent end
      if up and w:IsVisible() and ((w.kind == "FontString" and (w.text or "") ~= "") or w.kind == "CheckButton"
        or w.kind == "EditBox" or w.kind == "Button" or (w.kind == "Texture" and rawequal(w.parent, column()) and w.texture)) then
        parts[#parts + 1] = w
        assert.is_true(select(3, fake.rect(w)) <= edge + 1e-6, tostring(w.name or w.text or w.kind) .. " crosses the gutter")
      end
    end
    for i = 1, #parts do
      for j = i + 1, #parts do
        local a, c = parts[i], parts[j]
        if not rawequal(a.parent, c) and not rawequal(c.parent, a) then
          assert.same({}, layout.apart(fake, { a, c }))
        end
      end
    end
    assert.same({}, layout.inside(fake, column()))
  end

  describe("SW-toggle the fourth toggle (SET-002/003, SOC-001)", function()
    for _, c in ipairs({ "forever", "retail" }) do
      it("SW-toggle eight toggles top to bottom, chat, tooltips, Group Finder, player lists, the rate line, shared notes, Guild sync (off), the minimap button, all but Guild sync on for a fresh store (" .. c .. ")", function()
        load({ client = c })
        show()
        local minimap = fake.named("PlayerCodexSettingsMinimap") -- 1.1.0 (TASK-047)
        local ask = fake.named("PlayerCodexSettingsAskAfterGroup") -- 1.2.0 (TASK-051)
        local accept = fake.named("PlayerCodexSettingsAcceptShared") -- 1.3.0 (TASK-053)
        assert.equals("Ask to rate players who leave your group", ask.Text:GetText())
        assert.equals("Accept shared notes", accept.Text:GetText())
        local guild = fake.named("PlayerCodexSettingsGuildSync") -- 1.5.0 (TASK-058): off by default
        local order = { chat(), tips(), lfg(), lists(), ask, accept, guild, minimap }
        for i, b in ipairs(order) do
          assert.equals(b ~= guild, b:GetChecked(), "toggle " .. i)
          assert.equals(16, inColumn(b))
          if i > 1 then assert.equals(bottom(order[i - 1]), top(b)) end -- check rows touch
        end
        assert.equals(bottom(minimap) - 16, top(fake.text("How ratings look")))
        assert.equals(10, #fake.findAll(function(w) return w.template == "UICheckButtonTemplate" end))
      end)
    end

    it("SW-toggle PlayerCodexSettingsLists writes listMarkers only, at once, and survives a reload", function()
      load()
      show()
      fake.click(lists())
      assert.is_false(ns.Store.Setting("listMarkers"))
      assert.is_false(lists():GetChecked())
      for _, k in ipairs({ "chatIcons", "tooltipNotes", "lfgNotes" }) do assert.is_true(ns.Store.Setting(k), k) end
      load({ db = env.PlayerCodexDB })
      show()
      assert.is_false(lists():GetChecked())
      fake.click(lists())
      assert.is_true(ns.Store.Setting("listMarkers"))
      assert.is_true(lists():GetChecked())
    end)

    -- 1.3.0 (TASK-053): offers of shared notes, read by Share at each offer
    it("SW-toggle PlayerCodexSettingsAcceptShared writes acceptShared only, at once, and survives a reload", function()
      load()
      show()
      local accept = function() return fake.named("PlayerCodexSettingsAcceptShared") end
      fake.click(accept())
      assert.is_false(ns.Store.Setting("acceptShared"))
      assert.is_false(accept():GetChecked())
      for _, k in ipairs({ "chatIcons", "tooltipNotes", "lfgNotes", "listMarkers", "askAfterGroup", "minimapButton" }) do
        assert.is_true(ns.Store.Setting(k), k)
      end
      load({ db = env.PlayerCodexDB })
      show()
      assert.is_false(accept():GetChecked())
      fake.click(accept())
      assert.is_true(ns.Store.Setting("acceptShared"))
      assert.is_true(accept():GetChecked())
    end)

    -- 1.2.0 (TASK-051): the rate line's toggle tells Group at once (off: GroupWatch forgets everything)
    it("SW-toggle PlayerCodexSettingsAskAfterGroup writes askAfterGroup, tells Group, and survives a reload", function()
      local files = { "Integrations/Group.lua" } -- Group (TASK-051) beside the panel
      for i = #FILES, 1, -1 do table.insert(files, 1, FILES[i]) end
      load({ files = files })
      show()
      local ask = function() return fake.named("PlayerCodexSettingsAskAfterGroup") end
      local refresh = ui.spy(ns.Group, "Refresh")
      fake.click(ask())
      assert.is_false(ns.Store.Setting("askAfterGroup"))
      assert.is_false(ask():GetChecked())
      assert.equals(1, refresh.n)
      for _, k in ipairs({ "chatIcons", "tooltipNotes", "lfgNotes", "listMarkers", "minimapButton" }) do
        assert.is_true(ns.Store.Setting(k), k)
      end
      load({ db = env.PlayerCodexDB, files = files })
      show()
      assert.is_false(ask():GetChecked())
      fake.click(ask())
      assert.is_true(ns.Store.Setting("askAfterGroup"))
      assert.is_true(ask():GetChecked())
    end)

    it("SW-toggle shows the stored state, not the click's: a refused write leaves it checked", function()
      load()
      show()
      ui.spy(ns.Store, "SetSetting", function() return false end)
      fake.click(lists()) -- the client unchecks it before OnClick; the panel shows the store again
      assert.is_true(lists():GetChecked())
      assert.is_true(ns.Store.Setting("listMarkers"))
    end)

    it("SW-toggle a stored false shows unchecked; a store change shows one frame later, a closed panel on its next display", function()
      load({ db = { version = 1, client = "forever", notes = {}, settings = { listMarkers = false } } })
      show()
      assert.is_false(lists():GetChecked())
      assert.is_true(chat():GetChecked())
      ns.Store.SetSetting("listMarkers", true)
      assert.is_false(lists():GetChecked())
      fake.flush()
      assert.is_true(lists():GetChecked())
      fake.settings.close()
      ns.Store.SetSetting("listMarkers", false)
      fake.flush()
      show()
      assert.is_false(lists():GetChecked())
    end)

    it("SW-toggle a gold GameFontNormal label across the column, two lines at most, part of the click target", function()
      load()
      show()
      local b = lists()
      assert.equals("CheckButton", b:GetObjectType())
      assert.equals("UICheckButtonTemplate", b.template)
      assert.equals(LISTS, b.Text:GetText())
      assert.equals("GameFontNormal", b.Text:GetFontObject())
      assert.is_nil(b.Text.textColor) -- GameFontNormal's own NORMAL_FONT_COLOR, never overridden:
      assert.same(GOLD, bytes(1, 0.82, 0)) -- which is DESIGN.md's gold token (Gold Label)
      assert.equals("LEFT", b.Text.justifyH)
      assert.equals(2, b.Text:GetMaxLines())
      assert.equals(COLUMN - 16 - 46, b.Text:GetWidth())
      assert.same({ 0, -(b.Text:GetWidth() - 2), 0, 0 }, { b:GetHitRectInsets() })
      assert.is_true(ns.Guard.IsWrapped(b:GetScript("OnClick")))
    end)

    it("SW-toggle its click reads none of its arguments (secrets in, nothing vetted)", function()
      load()
      show()
      local vetted = fake.secretCalls.issecretvalue + fake.secretCalls.canaccessvalue
      lists():GetScript("OnClick")(secret.new("boolean"), secret.new("string"), secret.new("boolean"))
      assert.is_false(ns.Store.Setting("listMarkers"))
      assert.is_false(lists():GetChecked())
      assert.equals(vetted, fake.secretCalls.issecretvalue + fake.secretCalls.canaccessvalue)
    end)
    it("SW-toggle a store that never loaded: the lists box shows off, as the other three, and a click stores nothing", function()
      load({ login = false })
      contained.assert_contained(function() fake.fire("ADDON_LOADED", "PlayerCodex", false) end,
        { ns = ns, env = env, fail = { { ns.Store, "Migrate" } } })
      fake.fire("PLAYER_LOGIN")
      show()
      for _, b in ipairs({ chat(), tips(), lfg(), lists() }) do assert.is_false(b:GetChecked(), b:GetName()) end
      fake.click(lists())
      assert.is_false(lists():GetChecked())
      assert.is_nil(ns.Store.Setting("listMarkers"))
    end)
  end)

  describe("SW-boxes the word boxes show only for My own words (SET-008/015)", function()
    for _, case in ipairs({ { "the word off", {} }, { "the word on", { markerShowWord = true } },
      { "the word only", { markerShowWord = true, markerShowIcon = false } } }) do
      it("SW-boxes Good / Neutral / Bad with " .. case[1] .. ": the boxes and their labels are hidden and disabled", function()
        load({ db = { version = 1, client = "forever", notes = {}, settings = case[2] } })
        show()
        boxesShown(false)
        for _, s in ipairs(STATUSES) do assert.is_false(box(s):IsEnabled(), s) end
      end)
    end

    it("SW-boxes clicking My own words shows them at once, Good / Neutral / Bad hides them at once", function()
      load()
      show()
      fake.click(wordBox())
      fake.click(customRadio()) -- no frame passes
      boxesShown(true, "custom")
      for _, s in ipairs(STATUSES) do assert.is_true(box(s):IsEnabled(), s) end
      fake.click(defaultRadio())
      boxesShown(false, "default")
      fake.click(customRadio())
      boxesShown(true, "custom again")
    end)

    it("SW-boxes a change elsewhere shows or hides them one frame later, a closed panel on its next display", function()
      load()
      show()
      ns.Store.SetSetting("markerWordSource", "custom")
      boxesShown(false, "before the frame")
      fake.flush()
      boxesShown(true, "after it")
      ns.Store.SetSetting("markerWordSource", "default")
      boxesShown(true, "before the frame")
      fake.flush()
      boxesShown(false, "after it")
      fake.settings.close()
      ns.Store.SetSetting("markerWordSource", "custom")
      fake.flush()
      show()
      boxesShown(true, "next display")
    end)

    it("SW-boxes a store with My own words shows them on the first display", function()
      load({ db = { version = 1, client = "forever", notes = {},
        settings = { markerShowWord = true, markerWordSource = "custom" } } })
      show()
      boxesShown(true)
    end)
  end)

  describe("SW-disabled My own words with the word off (SET-011/015)", function()
    it("SW-disabled the boxes stay shown, disabled, text and placeholder in Disabled Grey, with the word-off reason", function()
      load({ db = { version = 1, client = "forever", notes = {}, settings = { markerWordSource = "custom" } } })
      show()
      setWords({ positive = "Ace", neutral = "", negative = "" })
      fake.flush()
      boxesShown(true)
      for _, s in ipairs(STATUSES) do
        assert.is_false(box(s):IsEnabled(), s)
        assert.same(GREY, rgb(box(s).textColor))
        assert.same(GREY, rgb(hint(s).textColor))
        assert.equals(OFF, reasonOf(box(s)))
      end
      assert.equals("Ace", box("positive"):GetText())
      assert.is_true(hint("neutral"):IsVisible())
    end)

    it("SW-disabled turning Show word off keeps them shown and in place, disabled at once, the focus given up; on again enables them", function()
      load()
      show()
      custom()
      local before = measure()
      fake.click(box("neutral"))
      assert.is_true(box("neutral"):HasFocus())
      fake.click(wordBox())
      boxesShown(true)
      assert.is_false(box("neutral"):IsEnabled())
      assert.is_nil(focused())
      assert.same(before, measure())
      fake.click(wordBox())
      for _, s in ipairs(STATUSES) do
        assert.is_true(box(s):IsEnabled(), s)
        assert.is_nil(reasonOf(box(s)))
      end
    end)

    it("SW-disabled no path shows " .. RETIRED .. ": every look, every source, each box hovered", function()
      for _, look in ipairs({ { true, false }, { true, true }, { false, true } }) do
        for _, source in ipairs({ "default", "custom" }) do
          load({ db = { version = 1, client = "forever", notes = {},
            settings = { markerShowIcon = look[1], markerShowWord = look[2], markerWordSource = source } } })
          show()
          for _, s in ipairs(STATUSES) do
            local why = reasonOf(box(s))
            assert.is_true(why == nil or why == OFF, tostring(why))
          end
        end
      end
    end)

    it("SW-disabled the retired reason is in no source file and no translation", function()
      for _, rel in ipairs(ui.FILES) do
        local f = assert(io.open("PlayerCodex/" .. rel, "rb"))
        local src = f:read("*a")
        f:close()
        assert.is_nil(src:find(RETIRED, 1, true), rel)
      end
    end)
  end)

  describe("SW-height the column closes up and opens around the boxes (SET-006/016)", function()
    it("SW-height hiding moves the status line and the import block up by exactly the boxes' rows and shrinks the column by as much; showing moves all back", function()
      load()
      ns.SettingsPanel.SetImportSource(newSource(false, "x", "negative"))
      show()
      custom()
      local shown = measure()
      assert.equals(ROWS, bottom(customRadio()) - bottom(box("negative")))
      assert.equals(bottom(box("negative")) - 16, shown.status)
      fake.click(defaultRadio()) -- at once, no frame passes
      local hidden = measure()
      for k, v in pairs(shown) do assert.near(k == "height" and v - ROWS or v + ROWS, hidden[k], 1e-6, k) end
      assert.equals(bottom(customRadio()) - 16, hidden.status) -- no gap where the boxes were
      assert.near(top(column()) - lowest(column()), column():GetHeight(), 1e-6)
      fake.click(customRadio())
      for k, v in pairs(shown) do assert.near(v, measure()[k], 1e-6, k) end
      assert.near(top(column()) - lowest(column()), column():GetHeight(), 1e-6)
    end)

    it("SW-height a change elsewhere moves the column on the next refresh, with the boxes", function()
      load()
      ns.SettingsPanel.SetImportSource(newSource(false, "x", "negative"))
      show()
      local hidden = measure()
      ns.Store.SetSetting("markerWordSource", "custom")
      fake.flush()
      for k, v in pairs(hidden) do assert.near(k == "height" and v + ROWS or v - ROWS, measure()[k], 1e-6, k) end
    end)

    it("SW-height the bar follows: a column that crosses the canvas only with the boxes shows it with them, hides it without, scrolled back to the top", function()
      load()
      -- no import block: with TASK-038's tour button, 1.1.0's minimap row, 1.2.0's rate line row and 1.3.0's
      -- shared notes row the column then passes the canvas by less than three notches (516, 612 with the boxes)
      show()
      assert.is_true(column():GetHeight() <= CANVAS_H)
      assert.is_false(scroll().ScrollBar:IsShown())
      fake.click(wordBox())
      fake.click(customRadio())
      local h = column():GetHeight()
      assert.is_true(h > CANVAS_H)
      assert.is_true(h - ROWS <= CANVAS_H)
      assert.is_true(scroll().ScrollBar:IsShown())
      assert.near(h - CANVAS_H, scroll():GetVerticalScrollRange(), 1e-6)
      fake.wheel(scroll(), -1)
      fake.wheel(scroll(), -1)
      fake.wheel(scroll(), -1)
      assert.near(h - CANVAS_H, scroll():GetVerticalScroll(), 1e-6) -- at the bottom
      fake.click(defaultRadio())
      assert.is_false(scroll().ScrollBar:IsShown())
      assert.equals(0, scroll():GetVerticalScrollRange())
      assert.equals(0, scroll():GetVerticalScroll()) -- nothing left scrolled out of sight
      assert.near(top(scroll()) - 62, top(chat()), 1e-6)
    end)

    for _, case in ipairs({
      { "hidden", function() end },
      { "shown", function() custom() end },
      { "shown and disabled", function() custom(); ns.Store.SetSetting("markerShowWord", false); fake.flush() end },
    }) do
      it("SW-height the boxes " .. case[1] .. ": no two regions overlap, none leaves the column", function()
        load()
        ns.SettingsPanel.SetImportSource(newSource(false, "Character Notes isn't loaded.", "negative"))
        show()
        case[2]()
        apart()
      end)
    end
  end)

  describe("SW-tab Tab and Shift+Tab only among shown boxes (SET-014/017)", function()
    -- every handler a Tab can reach in the column: each widget's OnTabPressed, Shift up and down
    local function tabEverywhere()
      for _, shift in ipairs({ false, true }) do
        fake.shift(shift)
        for _, w in ipairs(fake.findAll(function(x) return x.scripts.OnTabPressed ~= nil end)) do
          w:GetScript("OnTabPressed")(w)
          assert.is_nil(focused(), tostring(w:GetName()) .. (shift and " Shift+Tab" or " Tab"))
        end
      end
      fake.shift(false)
    end

    it("SW-tab shown: Tab runs Positive, Neutral, Negative and wraps; Shift+Tab runs back", function()
      load()
      show()
      custom()
      fake.click(box("positive"))
      local names = {}
      local function tab()
        local from = focused()
        from:GetScript("OnTabPressed")(from)
        names[#names + 1] = focused():GetName()
      end
      for _ = 1, 3 do tab() end
      fake.shift(true)
      for _ = 1, 3 do tab() end
      fake.shift(false)
      local P, N, X = "PlayerCodexSettingsWordPositive", "PlayerCodexSettingsWordNeutral", "PlayerCodexSettingsWordNegative"
      assert.same({ N, X, P, X, N, P }, names)
    end)

    it("SW-tab hidden: neither Tab nor Shift+Tab from any control focuses a box, nor does a click", function()
      load()
      show()
      custom()
      fake.click(box("negative"))
      fake.click(defaultRadio())
      assert.is_nil(focused())
      tabEverywhere()
      for _, s in ipairs(STATUSES) do
        fake.click(box(s))
        assert.is_nil(focused(), s)
      end
    end)

    it("SW-tab shown but disabled (the word off): no Tab focuses a box", function()
      load()
      show()
      custom()
      fake.click(box("positive"))
      fake.click(wordBox())
      assert.is_nil(focused())
      tabEverywhere()
    end)
  end)

  describe("SW-focus a box that hides gives its focus up (SET-017)", function()
    it("SW-focus by a click on Good / Neutral / Bad: the focus and its highlight go, the word stays stored, a later show gives no focus back", function()
      load()
      show()
      custom()
      fake.click(box("neutral"))
      fake.type(box("neutral"), "Meh ")
      assert.is_true(box("neutral"):HasFocus())
      fake.click(defaultRadio())
      assert.is_false(box("neutral"):HasFocus())
      assert.is_nil(focused())
      assert.is_false(fake.highlighted(box("neutral")))
      assert.equals("Meh", words().neutral)
      fake.click(customRadio())
      assert.is_nil(focused())
      assert.equals("Meh", box("neutral"):GetText()) -- the stored, cleaned word
    end)

    it("SW-focus by a change elsewhere: gone on the next refresh, and not back after", function()
      load()
      show()
      custom()
      fake.click(box("positive"))
      ns.Store.SetSetting("markerWordSource", "default")
      fake.flush()
      assert.is_false(box("positive"):HasFocus())
      ns.Store.SetSetting("markerWordSource", "custom")
      fake.flush()
      assert.is_nil(focused())
    end)
  end)

  describe("SW-locked while Blizzard restricts addons (SET-012, SAFE-009)", function()
    for _, kind in ipairs({ "PvPMatch", "Encounter", "Chat" }) do
      it("SW-locked during " .. kind .. ": the lists toggle and the radios write the store, the boxes show and hide, the import button stays off", function()
        load()
        local src = newSource(true, "x", "positive")
        ns.SettingsPanel.SetImportSource(src)
        show()
        lock(T[kind])
        local asked = src.asked
        fake.click(lists())
        assert.is_false(ns.Store.Setting("listMarkers"))
        assert.is_false(lists():GetChecked())
        fake.click(wordBox())
        fake.click(customRadio())
        assert.equals("custom", ns.Store.Setting("markerWordSource"))
        boxesShown(true)
        local shown = top(fake.text("Status"))
        fake.click(defaultRadio())
        assert.equals("default", ns.Store.Setting("markerWordSource"))
        boxesShown(false)
        assert.near(shown + ROWS, top(fake.text("Status")), 1e-6)
        fake.click(lists())
        assert.is_true(ns.Store.Setting("listMarkers"))
        assert.is_false(importButton():IsEnabled())
        assert.equals(IMPORT_PAUSED, reason().text)
        fake.click(importButton())
        assert.equals(0, src.started)
        assert.equals(asked, src.asked)
      end)
    end
  end)

  ---------------------------------------------------------------------------
  -- TASK-038: "Show the tour" (SET-018, ONB-REQ-025). With the onboarding's files, so the click
  -- reaches the real Tour.Start.
  ---------------------------------------------------------------------------
  local TOUR_FILES = {}
  for _, f in ipairs(FILES) do TOUR_FILES[#TOUR_FILES + 1] = f end
  for _, f in ipairs({ "Integrations/WhoCheck.lua", "UI/MarkerSlot.lua", "UI/Dialogs.lua", "UI/WindowPosition.lua",
    "UI/Hairline.lua", "UI/NoteWindow.lua",
    "UI/Welcome.lua", "UI/WhatsNew.lua", "UI/ExampleMenu.lua", "UI/Tour.lua" }) do
    TOUR_FILES[#TOUR_FILES + 1] = f
  end
  local PAUSED_TOUR = "Paused while Blizzard restricts addons. Back when it ends."
  local COMBAT_TOUR = "Paused during combat. Back when it ends."
  local function tour() return fake.named("PlayerCodexSettingsTour") end

  -- 1.5.0 (TASK-058; the owner, 2026-12-28: a button that reports a bug): "Report a bug…" right of "Show the tour",
  -- never disabled (the window is nothing protected); its click opens the Report a bug window.
  local REPORT_FILES = {}
  for _, f in ipairs(TOUR_FILES) do REPORT_FILES[#REPORT_FILES + 1] = f end
  REPORT_FILES[#REPORT_FILES + 1] = "UI/ReportWindow.lua"
  local function report() return fake.named("PlayerCodexSettingsReport") end

  describe("BR-settings the Report a bug… button", function()
    it("BR-settings a UIPanelButtonTemplate button right of Show the tour, 8 apart, FitToText, at least 84", function()
      load({ files = REPORT_FILES })
      show()
      assert.equals("UIPanelButtonTemplate", report().template)
      assert.equals("Report a bug…", report():GetText())
      assert.near(math.max(84, report():GetTextWidth() + 40), report():GetWidth(), 1e-6)
      local p, rel, rp, x, y = report():GetPoint(1)
      assert.same({ "TOPLEFT", tour(), "TOPRIGHT", 8, 0 }, { p, rel, rp, x, y })
      assert.is_true(report():IsVisible())
    end)

    it("BR-settings its click opens the Report a bug window, also locked and in combat", function()
      load({ files = REPORT_FILES })
      show()
      fake.click(report())
      assert.is_true(env.PlayerCodexReportWindow:IsShown())
      env.PlayerCodexReportWindow:Hide()
      lock()
      fake.enterCombat()
      fake.flush()
      assert.is_true(report():IsEnabled())
      assert.is_nil(reasonOf(report()))
      fake.click(report())
      assert.is_true(env.PlayerCodexReportWindow:IsShown())
      assert.same({}, env.errors)
    end)
  end)

  describe("OB-restart the Show the tour button (SET-018, ONB-REQ-025)", function()
    it("OB-restart a UIPanelButtonTemplate button, FitToText, at least 84; its click starts the tour at step 1", function()
      load({ files = TOUR_FILES })
      show()
      assert.equals("UIPanelButtonTemplate", tour().template)
      assert.equals("Show the tour", tour():GetText())
      assert.is_true(tour():GetWidth() >= 84)
      assert.near(math.max(84, tour():GetTextWidth() + 40), tour():GetWidth(), 1e-6)
      assert.is_true(tour():IsEnabled())
      assert.is_nil(reasonOf(tour()))
      fake.click(tour())
      assert.equals(1, ns.Tour.Step())
    end)

    it("OB-restart locked: disabled, the restriction reason on hover, the label in GameFontDisable; the unlock enables it", function()
      load({ files = TOUR_FILES })
      show()
      lock()
      assert.is_false(tour():IsEnabled())
      assert.equals(PAUSED_TOUR, reasonOf(tour()))
      assert.equals("GameFontDisable", tour().Text:GetFontObject())
      unlock()
      assert.is_true(tour():IsEnabled())
      assert.is_nil(reasonOf(tour()))
      assert.equals("GameFontNormal", tour().Text:GetFontObject())
    end)

    it("OB-restart combat: disabled a frame after PLAYER_REGEN_DISABLED with the combat reason; enabled a frame after ENABLED", function()
      load({ files = TOUR_FILES })
      show()
      fake.enterCombat()
      fake.flush()
      assert.is_false(tour():IsEnabled())
      assert.equals(COMBAT_TOUR, reasonOf(tour()))
      fake.leaveCombat()
      fake.flush()
      assert.is_true(tour():IsEnabled())
    end)

    it("OB-restart locked and in combat: the restriction reason first; an unreadable InCombatLockdown counts as combat", function()
      load({ files = TOUR_FILES })
      show()
      fake.enterCombat()
      lock()
      assert.equals(PAUSED_TOUR, reasonOf(tour()))
      load({ files = TOUR_FILES, globals = { InCombatLockdown = function() return secret.new("boolean") end } })
      show()
      assert.is_false(tour():IsEnabled())
      assert.equals(COMBAT_TOUR, reasonOf(tour()))
    end)

    it("OB-restart the reason follows at once under the cursor", function()
      load({ files = TOUR_FILES })
      show()
      fake.hover(tour())
      fake.enterCombat()
      fake.flush()
      assert.equals(COMBAT_TOUR, fake.tooltip.lines[1][1])
      assert.is_true(rawequal(tour(), fake.tooltip.owner))
    end)

    it("OB-restart its click starts nothing while locked or in combat, even before the button heard of it", function()
      load({ files = TOUR_FILES })
      show()
      fake.combat(true) -- no event yet: the button still enabled
      assert.is_true(tour():IsEnabled())
      fake.click(tour())
      assert.is_nil(ns.Tour.Step())
      fake.combat(false)
      fake.changeRestriction(T.PvPMatch, true) -- the provisional lock, no frame has passed
      assert.is_true(tour():IsEnabled())
      fake.click(tour())
      assert.is_nil(ns.Tour.Step())
    end)

    it("OB-restart a hidden canvas does no work on the combat events", function()
      load() -- no tour: its own event frame is not the panel's
      local n = #fake.timerDelays
      fake.enterCombat()
      fake.leaveCombat()
      assert.equals(n, #fake.timerDelays)
    end)
  end)

  describe("OB-settings-order the tour button in the column (DESIGN.md Settings Column)", function()
    it("OB-settings-order title, the four toggles, How ratings look, the status line, the tour button, the import block", function()
      load({ files = TOUR_FILES })
      ns.SettingsPanel.SetImportSource(newSource(true, "x", "positive"))
      show()
      local order = { fake.text("Player Codex"), chat(), tips(), lfg(), lists(), fake.text("How ratings look"),
        fake.text("Status"), (select(3, statusLine())), tour(), heading(), importButton() }
      for i = 2, #order do assert.is_true(top(order[i]) < top(order[i - 1]), "row " .. i) end
      assert.equals(16, inColumn(tour()))
      assert.equals(bottom((select(3, statusLine()))) - 16, top(tour()))
      assert.equals(bottom(tour()) - 16, top(block()))
      assert.is_true(select(3, fake.rect(tour())) <= left(column()) + COLUMN - 16)
    end)

    it("OB-settings-order showing the word boxes moves the button down by exactly their rows, hiding them moves it back", function()
      load({ files = TOUR_FILES })
      show()
      local hidden = top(tour())
      custom()
      assert.near(hidden - ROWS, top(tour()), 1e-6)
      fake.click(defaultRadio())
      assert.near(hidden, top(tour()), 1e-6)
    end)

    it("OB-settings-order the column ends under the import block, or under the button without one", function()
      load({ files = TOUR_FILES })
      show()
      assert.near(top(column()) - bottom(tour()), column():GetHeight(), 1e-6)
      ns.SettingsPanel.SetImportSource(newSource(true, "x", "positive"))
      fake.flush()
      assert.near(top(column()) - bottom(reason()), column():GetHeight(), 1e-6)
    end)
  end)

  -- 1.5.0 (TASK-058; guild-sync design "Turning it on and off", "History and Ignore"): Guild sync and the ignores.
  describe("SG guild sync", function()
    local book
    local function loadAll(opts)
      opts = opts or {}
      load({ files = ui.filesBefore("UI/ListWindow.lua") })
      book = ns.GuildSync.Book()
    end
    local function guildBox() return fake.named("PlayerCodexSettingsGuildSync") end
    local function members() return fake.named("PlayerCodexSettingsIgnoredMembers") end
    local function stop() return fake.named("PlayerCodexSettingsStopIgnoring") end
    local function changes() return fake.named("PlayerCodexSettingsIgnoredChanges") end
    local function undo() return fake.named("PlayerCodexSettingsUndoIgnore") end
    local function picks(dd)
      local root = fake.openDropdown(dd)
      local out = {}
      for _, e in root:EnumerateElementDescriptions() do out[#out + 1] = e end
      return out
    end

    it("SG-toggle: Guild sync, unchecked, calls GuildSync.SetEnabled with the new state", function()
      loadAll()
      local calls = ui.spy(ns.GuildSync, "SetEnabled")
      show()
      assert.equals("Guild sync", guildBox().Text:GetText())
      assert.is_false(guildBox():GetChecked())
      fake.click(guildBox())
      assert.equals(1, calls.n)
      assert.is_true(calls.calls[1][1])
    end)

    it("SG-tip: the toggle's tooltip says what it does, that the player is not in a guild while so, and the authorship", function()
      loadAll()
      show()
      local function tipText()
        local out = {}
        for _, l in ipairs(fake.tooltip.lines) do out[#out + 1] = l[1] end
        return table.concat(out, "\n")
      end
      fake.hover(guildBox())
      local t = tipText()
      assert.truthy(t:find("Guild sync", 1, true))
      assert.truthy(t:find("Shares the notes you mark Share with guild with guildmates who use Player Codex, and shows theirs.", 1, true))
      assert.truthy(t:find("You are not in a guild.", 1, true))
      assert.truthy(t:find("cannot prove who wrote them", 1, true))
      fake.hover(nil)
      fake.inGuild = true
      fake.units.player.guild = { "Horde Elite", "Member", 3 }
      fake.fire("PLAYER_GUILD_UPDATE", "player")
      fake.flush()
      fake.hover(guildBox())
      assert.is_nil(tipText():find("You are not in a guild.", 1, true))
    end)

    it("SG-block: the ignores' block shows only while anyone or any change is ignored", function()
      loadAll()
      show()
      assert.is_false(members():IsVisible())
      book:IgnoreMember("troll-x", "Troll")
      ns.GuildSync.Changed(nil)
      fake.flush()
      assert.is_true(members():IsVisible())
      assert.is_true(changes():IsVisible())
    end)

    it("SG-members: the ignored guildmates, or No one ignored; Stop ignoring takes the picked one back", function()
      loadAll()
      show()
      assert.equals("|cff7f7f7fNo one ignored|r", members():GetText())
      assert.is_false(stop():IsEnabled())
      book:IgnoreMember("troll-x", "Troll")
      book:IgnoreMember("ivan-x", "Ivan")
      ns.GuildSync.Changed(nil)
      fake.flush()
      local items = picks(members())
      assert.equals("Ivan", items[1].text)
      assert.equals("Troll", items[2].text)
      local un = ui.spy(ns.GuildSync, "Unignore")
      fake.clickMenu(items[2])
      fake.flush()
      assert.is_true(stop():IsEnabled())
      fake.click(stop())
      assert.equals(1, un.n)
      assert.equals("troll-x", un.calls[1][1])
    end)

    it("SG-changes: the ignored changes as author on player: rating, or No changes ignored; Undo takes one back", function()
      loadAll()
      show()
      assert.equals("|cff7f7f7fNo changes ignored|r", changes():GetText())
      assert.is_false(undo():IsEnabled())
      book:Select("G")
      book:Apply("G", { author = "abcdefgh", name = "Mirela", lane = "open", from = 0, to = 1, gone = {},
        notes = { { key = "ninja boy", name = "Ninja Boy", status = "negative", comment = "x", counter = 1 } } }, "mirela", "Mirela")
      local sum = book:History("ninja boy")[1].sum
      book:IgnoreChange("ninja boy", sum)
      ns.GuildSync.Changed(nil)
      fake.flush()
      local items = picks(changes())
      assert.equals("Mirela on Ninja Boy: Negative", items[1].text)
      fake.clickMenu(items[1])
      fake.flush()
      fake.click(undo())
      assert.same({}, book:IgnoredChanges())
      fake.flush()
      assert.equals("|cff7f7f7fNo changes ignored|r", changes():GetText())
    end)
  end)
end)
