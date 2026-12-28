-- The Codex Note window (TASK-007; PRD-NOTE-REQ-001..016, NFR-003/010/012, DR-005/009;
-- DESIGN.md Note window, Status Icon Button, Note Field, Buttons, Checked-Plate, Blizzard
-- Order, Amber Means Caution, Two-Tone Status, Gold Label White Body).
local classes = require("spec.helpers.classes")
local contained = require("spec.helpers.contained")
local design = require("spec.helpers.design")
local guard_ring = require("spec.helpers.guard_ring")
local secret = require("spec.helpers.secret")
local style = require("spec.helpers.marker_style")
local ui = require("spec.helpers.ui")

local KEY, NAME = "thrall doomhammer", "Thrall Doomhammer"
local OTHER, OTHER_NAME = "jaina proudmoore", "Jaina Proudmoore"
local NOW = 1795953600 -- 29 Nov 2026, 12:00 UTC
local DAY = 86400
local CONTEXT = { name = NAME, class = "WARRIOR", race = "Orc", level = 60, guild = "Iron Horde" }

local function byte(x) return math.floor(x * 255 + 0.5) end
local function bytes(r, g, b) return { byte(r), byte(g), byte(b) } end
local function hexBytes(hex) return { design.bytes(hex) } end

describe("NoteWindow", function()
  local ns, env, fake, W, clock

  local function boot(opts)
    opts = opts or {}
    clock = NOW
    opts.globals = opts.globals or {}
    if opts.globals.time == nil then opts.globals.time = function() return clock end end
    ns, env, fake = ui.load(opts)
    W = ns.NoteWindow
  end

  local function frame() return env.PlayerCodexNoteWindow end
  local function field() return frame().Field end
  local function box() return field():GetEditBox() end
  local function status(s)
    for _, b in ipairs(frame().Statuses) do
      if b.status == s then return b end
    end
  end
  -- The statuses whose plate shows.
  local function plated()
    local out = {}
    for _, b in ipairs(frame().Statuses) do
      if b.Plate[1]:IsShown() then out[#out + 1] = b.status end
    end
    return out
  end
  local function textColor(fs) return bytes(fs:GetTextColor()) end
  local function warmMuted() return hexBytes(design.color("muted-warm")) end
  local function liftedAmber() return hexBytes(design.color("status-neutral-text")) end
  -- A stored note: created at `created`, saved again at `updated` (seconds before NOW).
  local function note(fields, created, updated)
    clock = NOW - (created or 0)
    assert.is_true(ns.Store.Save(KEY, fields))
    if updated then
      clock = NOW - updated
      assert.is_true(ns.Store.Save(KEY, {}))
    end
    clock = NOW
  end
  local function popup()
    local shown = fake.shownPopups()
    return shown[#shown]
  end

  before_each(function() boot() end)

  describe("building (lazy, from the note flow only)", function()
    it("NB1 builds nothing at load: no frame, no global, no special frame, no popup definition", function()
      assert.is_nil(env.PlayerCodexNoteWindow)
      assert.is_nil(fake.named("PlayerCodexNoteWindow"))
      assert.same({}, env.UISpecialFrames)
      assert.is_nil(next(fake.popupDialogs))
      assert.is_nil(fake.find(function(w) return w.template == "PortraitFrameTemplate" end))
      W.Close() -- before any Open: nothing to close
      assert.is_nil(env.PlayerCodexNoteWindow)
    end)

    it("NB2 builds the window once, on the first Open, and lists it once in UISpecialFrames", function()
      W.Open(KEY, CONTEXT)
      W.Close()
      W.Open(OTHER, {})
      assert.equals(1, #fake.findAll(function(w) return w.template == "PortraitFrameTemplate" end))
      assert.same({ "PlayerCodexNoteWindow" }, env.UISpecialFrames)
    end)

    it("NB3 is a movable 340x326 PortraitFrameTemplate titled Codex Note with the codex icon as portrait", function()
      W.Open(KEY, CONTEXT)
      local f = frame()
      assert.equals("PortraitFrameTemplate", f.template)
      assert.equals("PlayerCodexNoteWindow", f:GetName())
      assert.same({ 340, 326 }, { f:GetSize() })
      assert.equals("Codex Note", f:GetTitleText():GetText())
      assert.equals(ns.Icons.LOGO, f:GetPortrait():GetTexture())
      assert.is_true(f.movable)
      assert.is_true(f.mouse)
      assert.is_true(f.clamped)
      assert.is_true(f.toplevel)
      assert.same({ "LeftButton" }, f.drag)
      local dontSave
      for _, c in ipairs(f.calls) do
        if c[1] == "SetDontSavePosition" then dontSave = c[2] end
      end
      assert.is_true(dontSave)
    end)

    it("NB4 takes its title from L", function()
      ns.Locale._use("deDE")
      ns.Locale.register("deDE", { ["Codex Note"] = "Kodex-Notiz" })
      W.Open(KEY, CONTEXT)
      assert.equals("Kodex-Notiz", frame():GetTitleText():GetText())
    end)

    it("NB5 uses no secure template anywhere (NFR-003)", function()
      W.Open(KEY, CONTEXT)
      for _, w in ipairs(fake.widgets) do
        assert.is_nil(tostring(w.template):match("Secure"), tostring(w.template))
      end
    end)

    it("NB6 lays out the labels, field and dates at DESIGN.md's positions", function()
      W.Open(KEY, CONTEXT)
      local f = frame()
      local function at(fs) return { select(4, fs:GetPoint(1)) } end
      local standing = fake.text("Standing")
      local noteLabel = fake.text("Note")
      assert.same({ 16, -76 }, at(standing))
      assert.same({ 16, -154 }, at(noteLabel))
      assert.equals("GameFontNormal", standing:GetFontObject())
      assert.equals("GameFontNormal", noteLabel:GetFontObject())
      -- a FontString defaults to CENTRE: the labels and the dates line name LEFT (DESIGN.md Layout)
      assert.same({ "LEFT", "LEFT", "LEFT" }, { standing.justifyH, noteLabel.justifyH, f.Dates.justifyH })
      assert.same({ "TOPRIGHT", f, "TOPRIGHT", -16, -156 }, { f.Counter:GetPoint(1) })
      assert.same({ 16, -260 }, at(f.Dates))
      assert.same({ 62, -30 }, at(f.Name))
      assert.same({ "TOPLEFT", f.Name, "BOTTOMLEFT", 0, -2 }, { f.Details:GetPoint(1) })
      local inset = field():GetParent()
      assert.equals("InsetFrameTemplate", inset.template)
      assert.same({ "TOPLEFT", f, "TOPLEFT", 14, -171 }, { inset:GetPoint(1) })
      assert.same({ 312, 80 }, { inset:GetSize() })
      assert.equals("ScrollingEditBoxTemplate", field().template)
      assert.same({ "TOPLEFT", inset, "TOPLEFT", 8, -5 }, { field():GetPoint(1) })
      assert.same({ 296, 5 * ui.LINE_HEIGHT }, { field():GetSize() })
      assert.same({ "LEFT", "LEFT", "RIGHT" }, { f.Name.justifyH, f.Details.justifyH, f.Counter.justifyH })
      assert.same({ "TOPLEFT", field(), "TOPLEFT", 0, 0 }, { f.Placeholder:GetPoint(1) })
      assert.same({ "RIGHT", field(), "RIGHT", 0, 0 }, { f.Placeholder:GetPoint(2) })
      assert.equals("LEFT", f.Placeholder.justifyH)
      assert.equals("GameFontHighlight", f.Placeholder:GetFontObject())
    end)
  end)

  describe("opening an unnoted key (NOTE-001, NOTE-004)", function()
    it("NO1 shows Neutral selected, an empty field with the caret, no Delete and no dates", function()
      assert.is_true(W.Open(KEY, CONTEXT))
      assert.is_true(frame():IsShown())
      assert.same({ "neutral" }, plated())
      assert.equals("", box():GetText())
      assert.is_true(box():HasFocus())
      assert.is_false(frame().DeleteButton:IsShown())
      assert.equals("", frame().Dates:GetText())
      assert.equals("0 / 1000", frame().Counter:GetText())
    end)

    it("NO2 shows the placeholder in Placeholder Ink while the field is empty", function()
      W.Open(KEY, CONTEXT)
      local ph = frame().Placeholder
      assert.is_true(ph:IsShown())
      assert.equals("What should you remember about them?", ph:GetText())
      assert.same(hexBytes(design.color("placeholder-ink")), textColor(ph))
      fake.type(box(), "x")
      assert.is_false(ph:IsShown())
      fake.type(box(), "")
      assert.is_true(ph:IsShown())
    end)

    it("NO3 refuses a key that is not readable text and opens nothing", function()
      local s = secret.new("string")
      for _, key in ipairs({ s, "", 42 }) do
        assert.is_false(W.Open(key, CONTEXT))
      end
      assert.is_true(fake.secretCalls.vetted(s))
      assert.is_nil(env.PlayerCodexNoteWindow)
    end)

    it("NO4 opens without a context or with an empty name: the name falls back to the key", function()
      assert.is_true(W.Open(KEY))
      assert.equals(KEY, frame().Name:GetText())
      assert.equals("", frame().Details:GetText())
      W.Close()
      W.Open(KEY, { name = "" })
      assert.equals(KEY, frame().Name:GetText())
    end)
  end)

  describe("header (NOTE-002)", function()
    it("NH1 shows the name in its class colour and the details line in Warm Muted", function()
      W.Open(KEY, CONTEXT)
      local f = frame()
      assert.equals(NAME, f.Name:GetText())
      assert.equals("GameFontNormalLarge", f.Name:GetFontObject())
      local warrior = classes.raidClassColors().WARRIOR
      assert.same(bytes(warrior.r, warrior.g, warrior.b), textColor(f.Name))
      assert.equals("Level 60 Orc Warrior \194\183 <Iron Horde>", f.Details:GetText())
      assert.equals("GameFontDisableSmall", f.Details:GetFontObject())
      assert.same(warmMuted(), textColor(f.Details))
    end)

    it("NH2 shows a name of unknown class in white", function()
      W.Open(KEY, { name = NAME })
      assert.same({ 255, 255, 255 }, textColor(frame().Name))
    end)

    it("NH3 takes each detail from the context, else from the stored note", function()
      note({ name = NAME, class = "MAGE", race = "Human", level = 40, guild = "Old Guild" })
      W.Open(KEY, { level = 60, guild = "Iron Horde" })
      assert.equals("Level 60 Human Mage \194\183 <Iron Horde>", frame().Details:GetText())
      local mage = classes.raidClassColors().MAGE
      assert.same(bytes(mage.r, mage.g, mage.b), textColor(frame().Name))
      assert.equals(NAME, frame().Name:GetText())
    end)

    it("NH4 vets every context value: an unreadable name or detail is never shown", function()
      note({ name = NAME, class = "MAGE", level = 40 })
      local ctx = { name = secret.new("string"), class = secret.new("string"), level = secret.new("number"),
        race = secret.new("string"), guild = secret.new("string") }
      W.Open(KEY, ctx)
      for k, v in pairs(ctx) do assert.is_true(fake.secretCalls.vetted(v), k) end
      assert.equals(NAME, frame().Name:GetText())
      assert.equals("Level 40 Mage", frame().Details:GetText())
      assert.same({}, env.errors)
    end)

    it("NH5 shows a name's pipes literally (escaped)", function()
      W.Open(KEY, { name = "Thr|cffff0000all" })
      assert.equals("Thr||cffff0000all", frame().Name:GetText())
    end)

    it("NH6 truncates a long name or details line on one line, inside the frame", function()
      W.Open(KEY, CONTEXT)
      local f = frame()
      assert.is_false(f.Name.wordWrap)
      assert.is_false(f.Details.wordWrap)
      assert.same({ "RIGHT", f, "RIGHT", -14, 0 }, { f.Name:GetPoint(2) })
      assert.same({ "RIGHT", f, "RIGHT", -14, 0 }, { f.Details:GetPoint(2) })
    end)
  end)

  describe("an existing note (NOTE-005, NOTE-011)", function()
    it("NE1 shows its status, comment, Delete and the added and edited dates", function()
      note({ name = NAME, status = "negative", comment = "Ninja looted." }, 8 * DAY, 3 * DAY)
      W.Open(KEY, CONTEXT)
      assert.same({ "negative" }, plated())
      assert.equals("Ninja looted.", box():GetText())
      assert.is_true(frame().DeleteButton:IsShown())
      assert.equals("Added 21 Nov \194\183 edited 3 days ago", frame().Dates:GetText())
      assert.equals("GameFontDisableSmall", frame().Dates:GetFontObject())
      assert.same(warmMuted(), textColor(frame().Dates))
      assert.equals("13 / 1000", frame().Counter:GetText())
    end)

    it("NE2 says edited today for a note saved today", function()
      note({ name = NAME, comment = "x" })
      W.Open(KEY)
      assert.equals("Added 29 Nov \194\183 edited today", frame().Dates:GetText())
    end)

    it("NE3 leaves out an unknown (0) time, and shows no dates line when neither is known", function()
      note({ name = NAME })
      local stored = ns.Store.Get(KEY)
      stored.created = 0
      stored.updated = NOW - 3 * DAY
      W.Open(KEY)
      assert.equals("edited 3 days ago", frame().Dates:GetText())
      W.Close()
      stored.created, stored.updated = NOW - 8 * DAY, 0
      W.Open(KEY)
      assert.equals("Added 21 Nov", frame().Dates:GetText())
      W.Close()
      stored.created, stored.updated = 0, 0
      W.Open(KEY)
      assert.equals("", frame().Dates:GetText())
    end)

    it("NE4 leaves out the added date when no calendar date can be formed", function()
      note({ name = NAME }, 40 * DAY, 3 * DAY)
      ns.Format.Init({ canRead = ns.Guard.CanRead }) -- no date function
      W.Open(KEY)
      assert.equals("edited 3 days ago", frame().Dates:GetText())
    end)

    it("NE5 shows a stored comment's pipes literally and keeps them byte for byte", function()
      note({ name = NAME, comment = "|cffff0000red|r a||b" })
      W.Open(KEY)
      assert.equals("||cffff0000red||r a||||b", box():GetText())
      fake.click(frame().SaveButton)
      assert.equals("|cffff0000red|r a||b", ns.Store.Get(KEY).comment)
    end)
  end)

  describe("status buttons (NOTE-003, NOTE-016, Checked-Plate, Two-Tone Status)", function()
    before_each(function() W.Open(KEY, CONTEXT) end)

    it("NS1 shows three 88-wide buttons, positive, neutral, negative, each a 28-unit icon over its label", function()
      local f = frame()
      assert.equals(3, #f.Statuses)
      for i, s in ipairs({ "positive", "neutral", "negative" }) do
        local b = f.Statuses[i]
        assert.equals(s, b.status)
        assert.same({ 88, 56 }, { b:GetSize() })
        assert.same({ "TOPLEFT", f, "TOPLEFT", 24 + (i - 1) * 94, -93 }, { b:GetPoint(1) })
        assert.equals(ns.Icons.Path(s), b.Icon:GetTexture())
        assert.same({ 28, 28 }, { b.Icon:GetSize() })
        -- TASK-020: the icon 4 from the top and the label 2 under it, so two lines of Label
        -- Small fit in the 56-unit hit area (layout_spec LN2, LO2)
        assert.same({ "TOP", b, "TOP", 0, -4 }, { b.Icon:GetPoint(1) })
        assert.equals(84, b.Label:GetWidth()) -- a long label wraps inside the 88-wide hit area
        assert.same({ "TOP", b.Icon, "BOTTOM", 0, -2 }, { b.Label:GetPoint(1) })
        assert.equals(2, b.Label:GetMaxLines())
        assert.equals("GameFontHighlightSmall", b.Label:GetFontObject())
      end
      assert.same({ "Positive", "Neutral", "Negative" },
        { f.Statuses[1].Label:GetText(), f.Statuses[2].Label:GetText(), f.Statuses[3].Label:GetText() })
    end)

    it("NS2 keeps exactly one selected through every click", function()
      for _, s in ipairs({ "negative", "positive", "positive", "neutral", "negative" }) do
        fake.click(status(s))
        assert.same({ s }, plated())
      end
    end)

    it("NS3 draws the selected one in full colour on the plate, with its label in the lifted hue", function()
      fake.click(status("negative"))
      local b = status("negative")
      assert.equals(0, b.Icon:GetDesaturation())
      assert.same({ 1, 1, 1 }, { b.Icon:GetVertexColor() })
      for _, t in ipairs(b.Plate) do assert.is_true(t:IsShown()) end
      assert.same(bytes(ns.Icons.TextColor("negative")), textColor(b.Label))
      assert.same(hexBytes(design.color("status-negative-text")), textColor(b.Label))
    end)

    it("NS4 greys out the idle ones: desaturated, vertex 0.55, no plate, label Warm Muted", function()
      fake.click(status("negative"))
      for _, s in ipairs({ "positive", "neutral" }) do
        local b = status(s)
        assert.is_true(b.Icon:IsDesaturated())
        assert.equals(1, b.Icon:GetDesaturation())
        assert.same({ 0.55, 0.55, 0.55 }, { b.Icon:GetVertexColor() })
        for _, t in ipairs(b.Plate) do assert.is_false(t:IsShown()) end
        assert.same(warmMuted(), textColor(b.Label))
      end
    end)

    it("NS5 makes the plate a selected-plate fill with a 1-unit selected-outline", function()
      local r, g, b, a = design.rgba("selected-plate")
      local or_, og, ob, oa = design.rgba("selected-outline")
      local plate = status("neutral").Plate
      assert.equals(5, #plate)
      assert.same({ r, g, b }, bytes(unpack(plate[1].color, 1, 3)))
      assert.equals(a, plate[1].color[4])
      assert.equals(status("neutral"), plate[1].allPoints)
      for i = 2, 5 do
        assert.same({ or_, og, ob }, bytes(unpack(plate[i].color, 1, 3)))
        assert.equals(oa, plate[i].color[4])
      end
      assert.equals(1, plate[2].height)
      assert.equals(1, plate[3].height)
      assert.equals(1, plate[4].width)
      assert.equals(1, plate[5].width)
      assert.same({ "TOPLEFT", "TOPRIGHT" }, { plate[2]:GetPoint(1), (plate[2]:GetPoint(2)) })
      assert.same({ "BOTTOMLEFT", "BOTTOMRIGHT" }, { plate[3]:GetPoint(1), (plate[3]:GetPoint(2)) })
      assert.same({ "TOPLEFT", "BOTTOMLEFT" }, { plate[4]:GetPoint(1), (plate[4]:GetPoint(2)) })
      assert.same({ "TOPRIGHT", "BOTTOMRIGHT" }, { plate[5]:GetPoint(1), (plate[5]:GetPoint(2)) })
    end)

    it("NS6 adds no glow and no scale-up to the selected one", function()
      fake.click(status("positive"))
      local b = status("positive")
      assert.is_nil(b:GetHighlightTexture())
      assert.equals(1, b:GetScale())
      for _, t in ipairs({ b:GetRegions() }) do
        assert.is_nil(t.blend)
      end
      assert.equals(7, select("#", b:GetRegions())) -- plate (5), icon, label
    end)

    it("NS7 shows a GameTooltip naming the status on hover, and hides it on leave", function()
      local b = status("positive")
      fake.enter(b)
      assert.equals(b, env.GameTooltip:GetOwner())
      assert.equals("ANCHOR_RIGHT", env.GameTooltip.anchor)
      assert.same({ "Positive" }, { env.GameTooltip.lines[1][1] })
      assert.is_true(env.GameTooltip:IsShown())
      fake.leave(b)
      assert.is_false(env.GameTooltip:IsShown())
    end)

    it("NS8 lifts an idle icon part way on hover and greys it again on leave", function()
      local b = status("negative")
      fake.enter(b)
      assert.equals(0.4, b.Icon:GetDesaturation())
      assert.same({ 0.85, 0.85, 0.85 }, { b.Icon:GetVertexColor() })
      assert.same(hexBytes("d8d0c2"), textColor(b.Label))
      assert.is_false(b.Plate[1]:IsShown())
      fake.leave(b)
      assert.equals(1, b.Icon:GetDesaturation())
      assert.same({ 0.55, 0.55, 0.55 }, { b.Icon:GetVertexColor() })
      assert.same(warmMuted(), textColor(b.Label))
    end)

    it("NS9 keeps the selected one in full colour on hover; a click under the mouse selects it", function()
      local n = status("neutral")
      fake.enter(n)
      assert.equals(0, n.Icon:GetDesaturation())
      assert.same(liftedAmber(), textColor(n.Label))
      local p = status("positive")
      fake.enter(p)
      fake.click(p)
      assert.equals(0, p.Icon:GetDesaturation())
      assert.same({ 1, 1, 1 }, { p.Icon:GetVertexColor() })
      fake.leave(p)
      assert.equals(0, p.Icon:GetDesaturation())
    end)

    it("NS10 leaves another owner's tooltip alone on leave", function()
      local b = status("positive")
      fake.enter(b)
      env.GameTooltip:SetOwner(env.UIParent, "ANCHOR_NONE")
      env.GameTooltip:Show()
      fake.leave(b)
      assert.is_true(env.GameTooltip:IsShown())
    end)
  end)

  ---------------------------------------------------------------------------
  -- NW-style: the status buttons name the rating words (TASK-025; MARK-022, NOTE-016/017)
  describe("NW-style status labels (MARK-022, NOTE-017)", function()
    local function labels()
      local out = {}
      for i, b in ipairs(frame().Statuses) do out[i] = b.Label:GetText() end
      return out
    end
    local function icons()
      local out = {}
      for i, b in ipairs(frame().Statuses) do out[i] = b.Icon:GetTexture() end
      return out
    end
    local ICONS = { "Interface\\AddOns\\PlayerCodex\\Media\\Status-Positive",
      "Interface\\AddOns\\PlayerCodex\\Media\\Status-Neutral", "Interface\\AddOns\\PlayerCodex\\Media\\Status-Negative" }

    it("labels Good, Neutral and Bad with the word shown, in both modes, and keeps the icons", function()
      for _, mode in ipairs({ style.MODES[2], style.MODES[3] }) do
        boot()
        style.set(ns, mode[2], mode[3])
        W.Open(KEY, CONTEXT)
        assert.same({ "Good", "Neutral", "Bad" }, labels(), mode[1])
        assert.same(ICONS, icons(), mode[1])
      end
    end)

    it("labels the custom words escaped, and names the word in the hover tooltip", function()
      style.set(ns, true, true)
      style.custom(ns, { negative = "|cffNinja" })
      W.Open(KEY, CONTEXT)
      assert.same({ "Good", "Neutral", "||cffNinja" }, labels())
      fake.enter(status("negative"))
      assert.same({ "||cffNinja" }, { env.GameTooltip.lines[1][1] })
    end)

    it("relabels the open window when the word goes on or off, and a tooltip that is up", function()
      W.Open(KEY, CONTEXT)
      assert.same({ "Positive", "Neutral", "Negative" }, labels())
      fake.enter(status("positive"))
      style.set(ns, true, true)
      assert.same({ "Good", "Neutral", "Bad" }, labels())
      assert.same({ "Good" }, { env.GameTooltip.lines[1][1] })
      style.custom(ns, { neutral = "Meh" })
      assert.same({ "Good", "Meh", "Bad" }, labels())
      ns.Store.SetSetting("markerWordSource", "default") -- the source alone, the words kept
      assert.same({ "Good", "Neutral", "Bad" }, labels())
      assert.same({ "Good" }, { env.GameTooltip.lines[1][1] })
      ns.Store.SetSetting("markerWordSource", "custom")
      assert.same({ "Good", "Meh", "Bad" }, labels())
      style.set(ns, true, false)
      assert.same({ "Positive", "Neutral", "Negative" }, labels())
      assert.same(ICONS, icons())
      fake.leave(status("positive"))
      assert.is_false(env.GameTooltip:IsShown())
      style.set(ns, true, true) -- no tooltip pops up for a button the mouse has left
      assert.is_false(env.GameTooltip:IsShown())
    end)

    it("keeps the selected plate, the lifted label and the 0.55 idle look through a relabel", function()
      W.Open(KEY, CONTEXT)
      fake.click(status("negative"))
      style.set(ns, false, true)
      assert.same({ "negative" }, plated())
      assert.same(style.BYTES.negative, textColor(status("negative").Label))
      local idle = status("positive")
      assert.equals(1, idle.Icon:GetDesaturation())
      assert.same({ 0.55, 0.55, 0.55 }, { idle.Icon:GetVertexColor() })
      assert.same(warmMuted(), textColor(idle.Label))
      assert.equals("Bad", status("negative").Label:GetText())
    end)

    it("relabels a hidden window on its next open, not while hidden; ignores other settings", function()
      W.Open(KEY, CONTEXT)
      W.Close()
      local set = ui.spy(status("positive").Label, "SetText")
      style.set(ns, false, true)
      ns.Store.SetSetting("chatIcons", false)
      assert.equals(0, set.n)
      W.Open(KEY, CONTEXT)
      assert.same({ "Good", "Neutral", "Bad" }, labels())
      W.Open(KEY, CONTEXT) -- the same key again keeps what is typed and the labels
      set = ui.spy(status("positive").Label, "SetText")
      ns.Store.SetSetting("chatIcons", true)
      ns.Store.SetSetting("tooltipNotes", false)
      assert.equals(0, set.n)
    end)

    it("caps a label at the lines its button holds: two of Label Small, one in zhCN and zhTW fonts", function()
      for locale, n in pairs({ enUS = 2, koKR = 2, ruRU = 2, zhCN = 1, zhTW = 1 }) do
        boot({ locale = locale })
        W.Open(KEY, CONTEXT)
        for _, b in ipairs(frame().Statuses) do assert.equals(n, b.Label:GetMaxLines(), locale) end
      end
    end)

    it("relabels during a PvP match: the note window keeps working (SAFE-009)", function()
      W.Open(KEY, CONTEXT)
      fake.changeRestriction(env.Enum.AddOnRestrictionType.PvPMatch, true)
      fake.flush()
      style.set(ns, false, true)
      assert.same({ "Good", "Neutral", "Bad" }, labels())
    end)
  end)

  describe("comment field (NOTE-006, NOTE-007, NOTE-008, Amber Means Caution)", function()
    before_each(function() W.Open(KEY, CONTEXT) end)

    it("NC1 stops typing at Store.MAX_COMMENT (1000) letters", function()
      assert.equals(ns.Store.MAX_COMMENT, box():GetMaxLetters())
      assert.equals(1000, box():GetMaxLetters())
      fake.type(box(), ("a"):rep(1001))
      assert.equals(1000, #box():GetText())
      assert.equals("1000 / 1000", frame().Counter:GetText())
      fake.click(frame().SaveButton)
      assert.equals(("a"):rep(1000), ns.Store.Get(KEY).comment)
    end)

    it("NC2 counts letters, not bytes", function()
      fake.type(box(), ("\195\169"):rep(5)) -- é x5
      assert.equals("5 / 1000", frame().Counter:GetText())
    end)

    it("NC3 shows the counter in Warm Muted at 899 letters and Lifted Amber from 900", function()
      local c = frame().Counter
      assert.equals("GameFontDisableSmall", c:GetFontObject())
      for _, case in ipairs({ { 899, warmMuted() }, { 900, liftedAmber() }, { 1000, liftedAmber() }, { 899, warmMuted() } }) do
        fake.type(box(), ("x"):rep(case[1]))
        assert.equals(case[1] .. " / 1000", c:GetText())
        assert.same(case[2], textColor(c))
      end
    end)

    it("NC4 counts 0 when the client gives no letter count", function()
      box().GetNumLetters = function() end
      fake.type(box(), "abc")
      assert.equals("0 / 1000", frame().Counter:GetText())
      assert.same({}, ns.Guard.Errors())
    end)

    it("NC5 inserts a new line on Enter, saving nothing and keeping the window open", function()
      fake.type(box(), "one")
      fake.pressEnter(box())
      assert.equals("one\n", box():GetText())
      assert.is_true(frame():IsShown())
      assert.is_nil(ns.Store.Get(KEY))
    end)

    it("NC6 shows five lines: a sixth line scrolls", function()
      fake.type(box(), "1\n2\n3\n4\n5")
      assert.is_false(field():HasScrollableExtent())
      fake.type(box(), "1\n2\n3\n4\n5\n6")
      assert.is_true(field():HasScrollableExtent())
    end)

    it("NC7 pairs a MinimalScrollBar with the field, shown only when the text overflows", function()
      local scrollBox = field():GetScrollBox()
      local bar = fake.find(function(w) return w.template == "MinimalScrollBar" end)
      assert.equals("EventFrame", bar:GetObjectType())
      assert.equals(field():GetParent(), bar:GetParent())
      assert.same({ "TOPRIGHT", bar:GetParent(), "TOPRIGHT", -4, -5 }, { bar:GetPoint(1) })
      assert.equals(5 * ui.LINE_HEIGHT, bar:GetHeight())
      assert.equals(scrollBox, bar.registeredScrollBox)
      assert.equals(1, #fake.managedScrollBars)
      local m = fake.managedScrollBars[1]
      assert.equals(scrollBox, m.scrollBox)
      assert.equals(bar, m.scrollBar)
      assert.same({ "BOTTOMRIGHT", -10, 0 }, { m.withBar[2].point, m.withBar[2].x, m.withBar[2].y })
      assert.same({ "BOTTOMRIGHT", 0, 0 }, { m.withoutBar[2].point, m.withoutBar[2].x, m.withoutBar[2].y })
      assert.equals(field(), m.withBar[1].relativeTo)
    end)

    it("NC8 keeps the edit box's white GameFontHighlight body text", function()
      assert.equals("GameFontHighlight", box():GetFontObject())
      assert.is_true(box():IsMultiLine())
    end)
  end)

  it("NC9 takes Store's comment limit for the field and the counter (one number)", function()
    ns.Store.MAX_COMMENT = 5
    W.Open(KEY, CONTEXT)
    assert.equals(5, box():GetMaxLetters())
    fake.type(box(), "abcdefg")
    assert.equals("5 / 5", frame().Counter:GetText())
    fake.click(frame().SaveButton)
    assert.equals("abcde", ns.Store.Get(KEY).comment)
  end)

  -- The box shows Escape(comment): each pipe is two letters in it, one in the comment.
  -- Store.MAX_COMMENT and the counter count the comment as the player sees it, so the box's
  -- own letter limit grows by one for every doubled pipe. Whether SetText itself stops at
  -- SetMaxLetters is not documented: the fake assumes it does (spec/helpers/ui.lua), so a
  -- stored comment is shown whole only when the limit was raised before it is set.
  describe("pipes in the comment field (NOTE-007, NOTE-008, DATA-005)", function()
    local PIPES = ("|"):rep(600) -- stored: 600 characters; in the box: 1200 letters

    -- The window was open on another note before: its 1000-letter limit is still set.
    local function openAfterAnother()
      W.Open(OTHER, { name = OTHER_NAME })
      assert.equals(1000, box():GetMaxLetters())
      W.Close()
      W.Open(KEY, CONTEXT)
    end

    it("NC10 shows a stored comment of pipes whole, counted as the player sees it", function()
      note({ name = NAME, comment = PIPES })
      openAfterAnother()
      assert.equals(1200, ui.letters(box():GetText()))
      assert.equals(("||"):rep(600), box():GetText())
      assert.equals("600 / 1000", frame().Counter:GetText())
      assert.same(warmMuted(), textColor(frame().Counter))
      assert.equals(1600, box():GetMaxLetters())
    end)

    it("NC11 saves a stored comment of pipes without losing a character", function()
      note({ name = NAME, comment = PIPES })
      openAfterAnother()
      fake.click(status("negative"))
      fake.click(frame().SaveButton)
      assert.equals(PIPES, ns.Store.Get(KEY).comment)
    end)

    -- A stored comment at the 1000-character limit, in the shapes where a limit sized from
    -- anything but the box's own escaped text loses characters: the raw comment counts a run
    -- of n pipes as n/2 doubled pairs, the box as n.
    local EDGES = {
      { "1000 pipes", ("|"):rep(1000), 2000 },
      { "500 letters then 500 pipes", ("a"):rep(500) .. ("|"):rep(500), 1500 },
      { "500 pipes then 500 letters", ("|"):rep(500) .. ("a"):rep(500), 1500 },
      { "a letter and a pipe, 500 times", ("a|"):rep(500), 1500 },
    }
    local OPENERS = {
      { "as the first note", function() W.Open(KEY, CONTEXT) end },
      { "after another note", openAfterAnother },
    }
    for _, edge in ipairs(EDGES) do
      local label, comment, letters = edge[1], edge[2], edge[3]
      for _, opener in ipairs(OPENERS) do
        local how, open = opener[1], opener[2]

        it(("NC16 shows a stored comment of %s whole %s, at the limit"):format(label, how), function()
          note({ name = NAME, comment = comment })
          open()
          assert.equals(1000, #comment)
          assert.equals((comment:gsub("|", "||")), box():GetText())
          assert.equals(letters, ui.letters(box():GetText()))
          assert.equals(letters, box():GetMaxLetters())
          assert.equals("1000 / 1000", frame().Counter:GetText())
          assert.same(liftedAmber(), textColor(frame().Counter))
        end)

        it(("NC17 saves a stored comment of %s byte for byte %s"):format(label, how), function()
          note({ name = NAME, comment = comment })
          open()
          fake.click(status("negative"))
          fake.click(frame().SaveButton)
          assert.equals(comment, ns.Store.Get(KEY).comment)
          assert.equals("negative", ns.Store.Get(KEY).status)
        end)
      end
    end

    it("NC12 counts a typed pipe once and warns at 900 characters, not at 900 letters", function()
      W.Open(KEY, CONTEXT)
      fake.type(box(), ("||"):rep(450)) -- 450 characters, 900 letters
      assert.equals("450 / 1000", frame().Counter:GetText())
      assert.same(warmMuted(), textColor(frame().Counter))
      fake.type(box(), box():GetText() .. ("a"):rep(450))
      assert.equals("900 / 1000", frame().Counter:GetText())
      assert.same(liftedAmber(), textColor(frame().Counter))
    end)

    it("NC13 stops typing at 1000 characters whatever the pipes cost, and the limit follows the pipes", function()
      W.Open(KEY, CONTEXT)
      fake.type(box(), ("||"):rep(100)) -- the limit is 1100 letters now
      assert.equals(1100, box():GetMaxLetters())
      fake.type(box(), box():GetText() .. ("a"):rep(900))
      assert.equals(1100, ui.letters(box():GetText()))
      assert.equals("1000 / 1000", frame().Counter:GetText())
      fake.type(box(), box():GetText() .. "a") -- the 1001st character
      assert.equals(1100, ui.letters(box():GetText()))
      assert.equals("1000 / 1000", frame().Counter:GetText())
      fake.click(frame().SaveButton)
      assert.equals(("|"):rep(100) .. ("a"):rep(900), ns.Store.Get(KEY).comment)
      W.Open(KEY, CONTEXT)
      fake.type(box(), "") -- the pipes are gone: the limit falls back
      assert.equals(1000, box():GetMaxLetters())
      fake.type(box(), ("a"):rep(1001))
      assert.equals(1000, ui.letters(box():GetText()))
    end)

    it("NC14 counts a lone pipe once", function()
      W.Open(KEY, CONTEXT)
      fake.type(box(), "a|b||c|||d")
      assert.equals("8 / 1000", frame().Counter:GetText()) -- a, |, b, |, c, |, |, d
      assert.equals("a|b|c||d", ns.Format.Unescape(box():GetText()))
    end)

    it("NC15 counts 0 when the client gives no letter count, pipes or not", function()
      W.Open(KEY, CONTEXT)
      box().GetNumLetters = function() end
      fake.type(box(), "||||")
      assert.equals("0 / 1000", frame().Counter:GetText())
      assert.same({}, ns.Guard.Errors())
    end)
  end)

  -- 1.5.0 (TASK-058; guild-sync design "Marking notes"): Share with guild.
  describe("NG Share with guild", function()
    local function inGuild()
      ns.Store.SetSetting("guildSync", true)
      fake.inGuild = true
      fake.units.player.guild = { "Horde Elite", "Member", 3 }
    end
    local function tick() return frame().ShareTick end

    it("NG-off: the tick stays hidden while Guild sync is off, and the window keeps its height", function()
      W.Open(KEY, CONTEXT)
      assert.is_false(tick():IsShown())
      assert.equals(326, frame():GetHeight())
      fake.click(frame().SaveButton)
      assert.is_nil(ns.Store.Get(KEY).shared)
    end)

    it("NG-on: with Guild sync on in a guild the tick shows under the note, unticked, and the window grows by its row", function()
      inGuild()
      W.Open(KEY, CONTEXT)
      assert.is_true(tick():IsShown())
      assert.is_false(tick():GetChecked())
      assert.equals("Share with guild", tick().Text:GetText())
      assert.equals(326 + 28, frame():GetHeight())
      local _, _, _, _, y = frame().Dates:GetPoint(1)
      assert.equals(-260 - 28, y)
    end)

    it("NG-save: ticked saves the note shared; unticked again makes it private", function()
      inGuild()
      W.Open(KEY, CONTEXT)
      fake.click(tick())
      fake.click(frame().SaveButton)
      assert.is_true(ns.Store.Get(KEY).shared)
      W.Open(KEY, CONTEXT)
      assert.is_true(tick():GetChecked())
      fake.click(tick())
      fake.click(frame().SaveButton)
      assert.is_nil(ns.Store.Get(KEY).shared)
    end)

    it("NG-dirty: changing only the tick counts as a change to discard", function()
      inGuild()
      W.Open(KEY, CONTEXT)
      fake.click(tick())
      fake.click(frame().CancelButton)
      assert.is_not_nil(popup())
    end)

    it("NG-member: the tick is enabled for a guildmate too (the note goes by whisper)", function()
      inGuild()
      fake.guildMembers[NAME] = true
      W.Open(KEY, CONTEXT)
      assert.is_true(tick():IsEnabled())
    end)

    it("NG-new: a new note by name shows the tick unticked and saves it", function()
      inGuild()
      W.OpenNew()
      assert.is_true(tick():IsShown())
      assert.is_false(tick():GetChecked())
      assert.equals(336 + 28, frame():GetHeight())
    end)

    it("NG-hidden-off: a shared note opened while sync is off keeps its mark when saved", function()
      ns.Store.Save(KEY, { shared = true, status = "negative" })
      W.Open(KEY, CONTEXT)
      fake.click(status("positive"))
      fake.click(frame().SaveButton)
      assert.is_true(ns.Store.Get(KEY).shared)
    end)
  end)

  describe("Save (NOTE-009, DATA-005/006/007)", function()
    it("NV1 stores the status, comment, name and the context's details, then closes", function()
      W.Open(KEY, CONTEXT)
      fake.click(status("positive"))
      fake.type(box(), "Healed the whole run.")
      fake.click(frame().SaveButton)
      assert.is_false(frame():IsShown())
      local n = ns.Store.Get(KEY)
      assert.same({ name = NAME, status = "positive", comment = "Healed the whole run.", class = "WARRIOR",
        race = "Orc", level = 60, guild = "Iron Horde", created = NOW, updated = NOW, source = "codex" }, n)
    end)

    it("NV2 stores the text the player sees: the box's escaped pipes come back single", function()
      W.Open(KEY, CONTEXT)
      fake.type(box(), "a||b ||cff")
      fake.click(frame().SaveButton)
      assert.equals("a|b |cff", ns.Store.Get(KEY).comment)
    end)

    it("NV6 stores a multi-line comment with leading and trailing whitespace byte for byte", function()
      local comment = "  first line\n\tsecond line  \n\n"
      W.Open(KEY, CONTEXT)
      fake.type(box(), comment)
      fake.click(frame().SaveButton)
      assert.equals(comment, ns.Store.Get(KEY).comment)
    end)

    it("NV7 shows a saved multi-line comment again exactly as it was typed", function()
      local comment = "a\nb\n  c  "
      W.Open(KEY, CONTEXT)
      fake.type(box(), comment)
      fake.click(frame().SaveButton)
      W.Open(KEY, CONTEXT)
      assert.equals(comment, box():GetText())
    end)

    it("NV3 keeps the created time and the details the context lacks when saving again", function()
      note({ name = NAME, class = "MAGE", comment = "old" }, 8 * DAY)
      W.Open(KEY, {})
      fake.type(box(), "new")
      fake.click(frame().SaveButton)
      local n = ns.Store.Get(KEY)
      assert.same({ "new", "MAGE", NOW - 8 * DAY, NOW }, { n.comment, n.class, n.created, n.updated })
    end)

    it("NV4 stores no unreadable detail", function()
      local ctx = { name = NAME, class = secret.new("string"), level = secret.new("number") }
      W.Open(KEY, ctx)
      fake.click(frame().SaveButton)
      local n = ns.Store.Get(KEY)
      assert.is_nil(n.class)
      assert.is_nil(n.level)
      assert.equals(NAME, n.name)
    end)

    it("NV5 stays open, keeping what was typed, when Store refuses", function()
      W.Open(KEY, CONTEXT)
      fake.type(box(), "keep me")
      ui.spy(ns.Store, "Save", function() return false end)
      fake.click(frame().SaveButton)
      assert.is_true(frame():IsShown())
      assert.equals("keep me", box():GetText())
    end)
  end)

  describe("Cancel, Esc and the close button (NOTE-010)", function()
    local function edited()
      note({ name = NAME, status = "neutral", comment = "old" })
      W.Open(KEY, CONTEXT)
      fake.click(status("negative"))
      fake.type(box(), "new")
    end
    local function unchanged()
      local n = ns.Store.Get(KEY)
      assert.same({ "neutral", "old" }, { n.status, n.comment })
      assert.is_false(frame():IsShown())
      assert.is_false(box():HasFocus())
    end

    -- 1.1.2 (TASK-050): Cancel moved to Save's old place in 1.1.1, so closing a window with
    -- unsaved changes asks first (the owner, 2026-12-06); a window without changes closes at once.
    local function asked()
      local p = popup()
      assert.equals("PLAYERCODEX_DISCARD_CHANGES", p.which)
      assert.equals("Discard your unsaved changes to Thrall Doomhammer?", p.text)
      assert.is_true(frame():IsShown())
      assert.is_false(box():HasFocus()) -- Esc reaches the popup first
      return p
    end
    local function kept()
      local n = ns.Store.Get(KEY)
      assert.same({ "neutral", "old" }, { n.status, n.comment })
      assert.is_true(frame():IsShown())
      assert.same({ "negative" }, plated())
      assert.equals("new", box():GetText())
    end

    it("NX1 Cancel with unsaved changes asks; Discard closes without storing", function()
      edited()
      local save = ui.spy(ns.Store, "Save")
      fake.click(frame().CancelButton)
      fake.clickPopup(asked(), 1)
      unchanged()
      assert.equals(0, save.n)
    end)

    it("NX1b Keep editing keeps the window, the rating and the text, storing nothing", function()
      edited()
      fake.click(frame().CancelButton)
      fake.clickPopup(asked(), 2)
      kept()
      assert.same({}, fake.shownPopups())
    end)

    it("NX1c Cancel without changes closes at once, asking nothing", function()
      note({ name = NAME, status = "neutral", comment = "old" })
      W.Open(KEY, CONTEXT)
      fake.click(frame().CancelButton)
      unchanged()
      assert.same({}, fake.shownPopups())
    end)

    it("NX1d a rating changed and changed back is no change: Cancel closes at once", function()
      note({ name = NAME, status = "neutral", comment = "old" })
      W.Open(KEY, CONTEXT)
      fake.click(status("negative"))
      fake.click(status("neutral"))
      fake.click(frame().CancelButton)
      unchanged()
      assert.same({}, fake.shownPopups())
    end)

    it("NX2 the close button with unsaved changes asks too; Discard closes without storing", function()
      edited()
      fake.click(frame().CloseButton)
      fake.clickPopup(asked(), 1)
      unchanged()
    end)

    it("NX3 Esc in the field with unsaved changes asks; the next Esc closes the popup and keeps editing", function()
      edited()
      assert.is_true(box():HasFocus())
      assert.equals("editbox", fake.escape())
      asked()
      assert.equals("dialog", fake.escape())
      kept()
    end)

    it("NX4 Esc through UISpecialFrames (the field without the focus): the window comes back and asks", function()
      edited()
      box():ClearFocus()
      assert.equals("window", fake.escape())
      fake.flush()
      kept()
      fake.clickPopup(asked(), 1)
      unchanged()
      assert.equals("menu", fake.escape())
    end)

    it("NX4c after a window closed by Cancel or Save, Esc through UISpecialFrames still asks", function()
      note({ name = NAME, status = "neutral", comment = "old" })
      W.Open(KEY, CONTEXT)
      fake.click(frame().CancelButton) -- no changes: closed at once, by our own hide
      W.Open(KEY, CONTEXT)
      fake.click(frame().SaveButton)
      fake.click(status("negative"))
      W.Open(KEY, CONTEXT)
      fake.click(status("negative"))
      fake.type(box(), "new")
      box():ClearFocus()
      assert.equals("window", fake.escape())
      fake.flush()
      kept()
      asked()
    end)

    it("NX4b Esc through UISpecialFrames without changes closes at once", function()
      note({ name = NAME, status = "neutral", comment = "old" })
      W.Open(KEY, CONTEXT)
      box():ClearFocus()
      assert.equals("window", fake.escape())
      fake.flush()
      unchanged()
      assert.same({}, fake.shownPopups())
    end)

    it("NX5 a discarded window opens fresh: nothing typed survives", function()
      edited()
      fake.click(frame().CancelButton)
      fake.clickPopup(asked(), 1)
      W.Open(KEY, CONTEXT)
      assert.same({ "neutral" }, plated())
      assert.equals("old", box():GetText())
    end)

    it("NX6 Save and Delete close without asking", function()
      edited()
      fake.click(frame().SaveButton)
      assert.is_false(frame():IsShown())
      fake.flush()
      assert.is_false(frame():IsShown())
      W.Open(KEY, CONTEXT)
      fake.click(status("positive"))
      fake.click(frame().DeleteButton)
      fake.clickPopup(popup(), 1)
      fake.flush()
      assert.is_false(frame():IsShown())
      assert.same({}, fake.shownPopups())
    end)

    it("NX7 the tour's practice note closes at once, typed or not", function()
      W.Open("mirelle", { name = "Mirelle", class = "PRIEST", practice = true })
      fake.click(status("negative"))
      fake.type(box(), "practice")
      fake.click(frame().CancelButton)
      assert.is_false(frame():IsShown())
      assert.same({}, fake.shownPopups())
      W.Open("mirelle", { name = "Mirelle", class = "PRIEST", practice = true })
      fake.type(box(), "again")
      box():ClearFocus()
      assert.equals("window", fake.escape())
      fake.flush()
      assert.is_false(frame():IsShown())
    end)

    it("NX8 subscribers hear close once, after Discard, not when Esc's hide is undone", function()
      edited()
      local heard = {}
      W.Subscribe(function(e) heard[#heard + 1] = e end)
      box():ClearFocus()
      fake.escape()
      fake.flush()
      assert.same({}, heard)
      fake.clickPopup(asked(), 1)
      assert.same({ "close" }, heard)
    end)

    -- The feed's order and its silent hides (TASK-038's OB05, OB08, OB09: their onboarding tests
    -- went with 1.1.0's tour; 1.1.2 tests them here).
    it("NX10 Save on a real note: subscribers hear save, then the close it causes", function()
      local heard = {}
      W.Subscribe(function(e) heard[#heard + 1] = e end)
      W.Open(KEY, CONTEXT)
      fake.click(frame().SaveButton)
      assert.same({ "open", "save", "close" }, heard)
    end)

    -- The client runs a shown child's OnHide when the UI around it hides (Alt+Z) while the child
    -- stays shown; the fake does not propagate a parent's hide, so the script is run as the client would.
    it("NX11 the UI hidden around the window (Alt+Z) is no close, and with unsaved changes asks nothing", function()
      edited()
      local heard = {}
      W.Subscribe(function(e) heard[#heard + 1] = e end)
      frame():GetScript("OnHide")(frame())
      fake.flush()
      assert.same({}, heard)
      assert.is_true(frame():IsShown())
      assert.same({}, fake.shownPopups())
    end)

    it("NX11b Alt+Z on a window without changes is no close either", function()
      W.Open(KEY, CONTEXT)
      local heard = {}
      W.Subscribe(function(e) heard[#heard + 1] = e end)
      frame():GetScript("OnHide")(frame())
      assert.same({}, heard)
    end)

    it("NX12 the hide that ends the first build is no close", function()
      local heard = {}
      W.Subscribe(function(e) heard[#heard + 1] = e end)
      W.Open(KEY, CONTEXT)
      assert.same({ "open" }, heard)
    end)

    it("NX9 W.Close (the tour's own close) closes at once, unsaved changes or not", function()
      edited()
      W.Close()
      fake.flush()
      unchanged()
      assert.same({}, fake.shownPopups())
    end)

    -- The rest of the feed and the anchors the tour rings (TASK-038's OB07, OB10, OB11: their
    -- onboarding tests went with 1.1.0's tour, like OB05, OB08 and OB09's above).
    it("NX13 reopening the shown key sends open; a status click status; typing type; Save save then close; Cancel close", function()
      local heard = {}
      W.Subscribe(function(e) heard[#heard + 1] = e end)
      W.Open(KEY, CONTEXT)
      W.Open(KEY, CONTEXT)
      fake.click(status("positive"))
      fake.type(box(), "x")
      fake.click(frame().SaveButton)
      W.Open(KEY, CONTEXT)
      fake.click(frame().CancelButton)
      assert.same({ "open", "open", "status", "type", "save", "close", "open", "close" }, heard)
    end)

    it("NX14 a subscriber that throws stops neither the window nor the next subscriber", function()
      local bad, heard = {}, {}
      function bad.cb() end
      W.Subscribe(function(e) bad.cb(e) end)
      W.Subscribe(function(e) heard[#heard + 1] = e end)
      contained.assert_contained(function() W.Open(KEY, CONTEXT) end, { ns = ns, env = env, fail = { { bad, "cb" } } })
      assert.same({ "open" }, heard)
      assert.is_true(frame():IsShown())
    end)

    it("NX15 Subscribe ignores what is not a function", function()
      W.Subscribe("nope")
      W.Subscribe(nil)
      W.Open(KEY, CONTEXT)
      assert.is_true(frame():IsShown())
      assert.same({}, env.errors)
    end)

    it("NX16 Anchors() is nil before the first Open, then the status row round all three buttons, the inset and Save, a new table each call", function()
      assert.is_nil(W.Anchors())
      W.Open(KEY, CONTEXT)
      local a = W.Anchors()
      assert.equals(frame().SaveButton, a.save)
      assert.equals(field():GetParent(), a.comment)
      local s = { fake.rect(a.statuses) }
      local first, last = { fake.rect(frame().Statuses[1]) }, { fake.rect(frame().Statuses[3]) }
      assert.same({ first[1], last[2], last[3], first[4] }, s)
      assert.is_false(a.statuses:IsMouseEnabled())
      a.save = nil
      assert.equals(frame().SaveButton, W.Anchors().save)
    end)
  end)

  describe("Delete (NOTE-011, NOTE-012)", function()
    before_each(function()
      note({ name = NAME, comment = "x" })
      W.Open(KEY, CONTEXT)
    end)

    it("ND1 asks first: the Delete popup names the player and the note stays", function()
      fake.click(frame().DeleteButton)
      local p = popup()
      assert.equals("PLAYERCODEX_DELETE_NOTE", p.which)
      assert.equals("Delete your note on Thrall Doomhammer?", p.text)
      assert.is_table(ns.Store.Get(KEY))
      assert.is_true(frame():IsShown())
      assert.is_false(box():HasFocus())
    end)

    it("ND2 removes the note and closes once the player confirms", function()
      fake.click(frame().DeleteButton)
      fake.clickPopup(popup(), 1)
      assert.is_nil(ns.Store.Get(KEY))
      assert.is_false(frame():IsShown())
      assert.same({}, fake.shownPopups())
    end)

    it("ND3 keeps the note and the window on Cancel", function()
      fake.click(frame().DeleteButton)
      fake.clickPopup(popup(), 2)
      assert.is_table(ns.Store.Get(KEY))
      assert.is_true(frame():IsShown())
    end)

    it("ND4 Esc closes the popup first, keeping the note; the next Esc closes the window", function()
      fake.click(frame().DeleteButton)
      assert.equals("dialog", fake.escape())
      assert.is_table(ns.Store.Get(KEY))
      assert.is_true(frame():IsShown())
      assert.equals("window", fake.escape())
      assert.is_false(frame():IsShown())
    end)

    it("ND5 deletes the asked note even when the window has moved on, and leaves the window there", function()
      fake.click(frame().DeleteButton)
      local p = popup()
      W.Open(OTHER, { name = OTHER_NAME })
      fake.clickPopup(p, 1)
      assert.is_nil(ns.Store.Get(KEY))
      assert.is_true(frame():IsShown())
      assert.equals(OTHER_NAME, frame().Name:GetText())
    end)

    it("ND6 stays open when Store deletes nothing", function()
      fake.click(frame().DeleteButton)
      ui.spy(ns.Store, "Delete", function() return false end)
      fake.clickPopup(popup(), 1)
      assert.is_true(frame():IsShown())
    end)

    it("ND7 offers no Delete for a new note, even after typing", function()
      W.Close()
      W.Open(OTHER, {})
      fake.type(box(), "x")
      assert.is_false(frame().DeleteButton:IsShown())
      local delete = ui.spy(ns.Dialogs, "ConfirmDelete")
      fake.click(frame().DeleteButton) -- hidden: the client sends it no click
      assert.equals(0, delete.n)
    end)
  end)

  describe("opening another key (NOTE-013)", function()
    before_each(function()
      note({ name = NAME, status = "neutral", comment = "old" })
      W.Open(KEY, CONTEXT)
    end)

    it("NK1 asks before discarding typed changes, keeping the window on the first note", function()
      fake.type(box(), "new text")
      assert.is_false(W.Open(OTHER, { name = OTHER_NAME }))
      local p = popup()
      assert.equals("PLAYERCODEX_DISCARD_CHANGES", p.which)
      assert.equals("Discard your unsaved changes to Thrall Doomhammer?", p.text)
      assert.equals(NAME, frame().Name:GetText())
      assert.equals("new text", box():GetText())
      assert.is_false(box():HasFocus())
    end)

    it("NK2 asks for a changed status too", function()
      fake.click(status("positive"))
      assert.is_false(W.Open(OTHER, {}))
      assert.equals("PLAYERCODEX_DISCARD_CHANGES", popup().which)
    end)

    it("NK3 opens the other key on Discard, storing nothing for the first", function()
      fake.type(box(), "new text")
      W.Open(OTHER, { name = OTHER_NAME })
      fake.clickPopup(popup(), 1)
      assert.equals(OTHER_NAME, frame().Name:GetText())
      assert.same({ "neutral" }, plated())
      assert.equals("", box():GetText())
      assert.is_true(box():HasFocus())
      assert.equals("old", ns.Store.Get(KEY).comment)
    end)

    it("NK4 keeps editing on Keep editing", function()
      fake.type(box(), "new text")
      W.Open(OTHER, {})
      fake.clickPopup(popup(), 2)
      assert.equals(NAME, frame().Name:GetText())
      assert.equals("new text", box():GetText())
    end)

    it("NK5 switches at once when nothing changed, or the change was undone", function()
      assert.is_true(W.Open(OTHER, { name = OTHER_NAME }))
      assert.equals(OTHER_NAME, frame().Name:GetText())
      W.Open(KEY, CONTEXT)
      fake.type(box(), "changed")
      fake.type(box(), "old")
      fake.click(status("positive"))
      fake.click(status("neutral"))
      assert.is_true(W.Open(OTHER, { name = OTHER_NAME }))
      assert.same({}, fake.shownPopups())
    end)

    it("NK6 keeps what is typed when the same key opens again, raising it and focusing the field", function()
      fake.type(box(), "new text")
      box():ClearFocus()
      assert.is_true(W.Open(KEY, { name = "Someone Else" }))
      assert.equals(1, frame().raised)
      assert.same({}, fake.shownPopups())
      assert.equals("new text", box():GetText())
      assert.equals(NAME, frame().Name:GetText())
      assert.is_true(box():HasFocus())
    end)

    it("NK7 never asks once the window is closed", function()
      fake.type(box(), "new text")
      W.Close()
      assert.is_true(W.Open(OTHER, {}))
      assert.same({}, fake.shownPopups())
    end)

    it("NK8 opens only the newest key when a second switch replaces the first question", function()
      fake.type(box(), "new text")
      W.Open(OTHER, { name = OTHER_NAME })
      W.Open("anduin wrynn", { name = "Anduin Wrynn" })
      assert.equals(1, #fake.shownPopups())
      fake.clickPopup(popup(), 1)
      assert.equals("Anduin Wrynn", frame().Name:GetText())
    end)

    it("NK9 does not ask for a stored comment with pipes that nobody changed", function()
      note({ name = NAME, comment = "a|b ||c" })
      W.Close()
      W.Open(KEY, CONTEXT)
      assert.equals("a||b ||||c", box():GetText()) -- shown escaped, stored plain
      assert.is_true(W.Open(OTHER, { name = OTHER_NAME }))
      assert.same({}, fake.shownPopups())
    end)
  end)

  describe("opening another key from a new note (NOTE-013)", function()
    -- KEY has no stored note: the most common case, a player noting someone for the first time.
    before_each(function() W.Open(KEY, CONTEXT) end)

    it("NK10 asks before discarding the text typed for a new note", function()
      fake.type(box(), "first impressions")
      assert.is_false(W.Open(OTHER, { name = OTHER_NAME }))
      assert.equals("PLAYERCODEX_DISCARD_CHANGES", popup().which)
      assert.equals(NAME, frame().Name:GetText())
      assert.equals("first impressions", box():GetText())
      fake.clickPopup(popup(), 1)
      assert.equals(OTHER_NAME, frame().Name:GetText())
      assert.is_nil(ns.Store.Get(KEY))
    end)

    it("NK11 asks for a new note whose only change is its status", function()
      fake.click(status("negative"))
      assert.is_false(W.Open(OTHER, {}))
      assert.equals("PLAYERCODEX_DISCARD_CHANGES", popup().which)
      assert.equals(NAME, frame().Name:GetText())
      assert.same({ "negative" }, plated())
    end)

    it("NK12 switches at once from an untouched new note, or one whose change was undone", function()
      assert.is_true(W.Open(OTHER, { name = OTHER_NAME }))
      assert.same({}, fake.shownPopups())
      W.Open(KEY, CONTEXT)
      fake.type(box(), "typed")
      fake.type(box(), "")
      fake.click(status("positive"))
      fake.click(status("neutral"))
      assert.is_true(W.Open(OTHER, { name = OTHER_NAME }))
      assert.same({}, fake.shownPopups())
    end)
  end)

  describe("opening another key from a stored note's whitespace (NOTE-006, NOTE-013)", function()
    local COMMENT = "  first line\nsecond line  \n\n"

    before_each(function()
      note({ name = NAME, comment = COMMENT })
      W.Open(KEY, CONTEXT)
    end)

    it("NK13 does not ask for a multi-line comment with leading and trailing whitespace that nobody changed", function()
      assert.equals(COMMENT, box():GetText())
      assert.is_true(W.Open(OTHER, { name = OTHER_NAME }))
      assert.same({}, fake.shownPopups())
    end)

    it("NK14 asks when the only change is whitespace added at the end", function()
      note({ name = NAME, comment = "plain" })
      W.Close()
      W.Open(KEY, CONTEXT)
      fake.type(box(), "plain \n")
      assert.is_false(W.Open(OTHER, {}))
      assert.equals("PLAYERCODEX_DISCARD_CHANGES", popup().which)
      assert.equals("plain \n", box():GetText())
    end)
  end)

  describe("position (NOTE-014)", function()
    it("NP1 centres the window when nothing is saved", function()
      W.Open(KEY, CONTEXT)
      assert.same({ "CENTER", env.UIParent, "CENTER", 0, 0 }, { frame():GetPoint(1) })
    end)

    it("NP2 saves the dragged position in the windows setting", function()
      W.Open(KEY, CONTEXT)
      fake.drag(frame(), 120, -40)
      assert.is_false(frame().moving)
      assert.same({ point = "CENTER", relativePoint = "CENTER", x = 120, y = -40 },
        ns.Store.Setting("windows").NoteWindow)
    end)

    it("NP3 restores the saved position after a reload", function()
      W.Open(KEY, CONTEXT)
      fake.drag(frame(), 120, -40)
      local saved = env.PlayerCodexDB
      boot({ db = saved })
      W.Open(KEY, CONTEXT)
      assert.same({ "CENTER", env.UIParent, "CENTER", 120, -40 }, { frame():GetPoint(1) })
    end)

    it("NP4 restores any anchor point the client used", function()
      boot({ db = { version = 1, notes = {}, settings = { windows = {
        NoteWindow = { point = "TOPLEFT", relativePoint = "BOTTOMLEFT", x = 10.5, y = 300 } } } } })
      W.Open(KEY, CONTEXT)
      assert.same({ "TOPLEFT", env.UIParent, "BOTTOMLEFT", 10.5, 300 }, { frame():GetPoint(1) })
    end)

    it("NP7 saves the relative point the client reports, which may differ from the point", function()
      boot({ db = { version = 1, notes = {}, settings = { windows = {
        NoteWindow = { point = "TOPLEFT", relativePoint = "BOTTOMLEFT", x = 10, y = 300 } } } } })
      W.Open(KEY, CONTEXT)
      fake.drag(frame(), 5, -5)
      assert.same({ point = "TOPLEFT", relativePoint = "BOTTOMLEFT", x = 15, y = 295 },
        ns.Store.Setting("windows").NoteWindow)
    end)

    local BAD = {
      { "not a table", "x" },
      { "an unknown point", { point = "MIDDLE", relativePoint = "CENTER", x = 1, y = 1 } },
      { "an unknown relative point", { point = "CENTER", relativePoint = "middle", x = 1, y = 1 } },
      { "a string x", { point = "CENTER", relativePoint = "CENTER", x = "1", y = 1 } },
      { "a NaN y", { point = "CENTER", relativePoint = "CENTER", x = 1, y = 0 / 0 } },
      { "an infinite x", { point = "CENTER", relativePoint = "CENTER", x = math.huge, y = 1 } },
      { "a negative infinite y", { point = "CENTER", relativePoint = "CENTER", x = 1, y = -math.huge } },
      { "a number", 42 },
      { "a missing y", { point = "CENTER", relativePoint = "CENTER", x = 1 } },
    }
    for _, case in ipairs(BAD) do
      it("NP5 centres the window for a saved position with " .. case[1], function()
        boot({ db = { version = 1, notes = {}, settings = { windows = { NoteWindow = case[2] } } } })
        W.Open(KEY, CONTEXT)
        assert.same({ "CENTER", env.UIParent, "CENTER", 0, 0 }, { frame():GetPoint(1) })
      end)
    end

    it("NP6 opens, moves and saves nothing without a loaded store", function()
      boot({ login = false })
      assert.is_true(W.Open(KEY, CONTEXT))
      fake.drag(frame(), 5, 5)
      fake.click(frame().SaveButton)
      assert.is_true(frame():IsShown())
      assert.same({}, ns.Guard.Errors())
      assert.same({}, env.errors)
    end)
  end)

  describe("in combat and during restrictions (NOTE-015, SAFE-009)", function()
    it("NR1 opens, saves, deletes, moves and closes in combat, without a blocked action", function()
      fake.combat(true)
      assert.is_true(env.InCombatLockdown())
      W.Open(KEY, CONTEXT)
      fake.type(box(), "in combat")
      fake.click(frame().SaveButton)
      assert.equals("in combat", ns.Store.Get(KEY).comment)
      W.Open(KEY, CONTEXT)
      fake.drag(frame(), 10, 10)
      fake.click(frame().DeleteButton)
      fake.clickPopup(popup(), 1)
      assert.is_nil(ns.Store.Get(KEY))
      W.Open(KEY, CONTEXT)
      fake.click(frame().CloseButton)
      assert.is_false(frame():IsShown())
      W.Open(KEY, CONTEXT)
      fake.escape()
      assert.is_false(frame():IsShown())
      assert.equals(0, fake.blocked)
    end)

    it("NR2 still closes from the close button in combat, where the template's own close is blocked", function()
      fake.combat(true)
      local probe = env.CreateFrame("Frame", nil, env.UIParent, "PortraitFrameTemplate")
      fake.click(probe.CloseButton)
      assert.is_true(probe:IsShown()) -- the template's HideUIPanel refuses (control)
      assert.equals(1, fake.blocked)
      W.Open(KEY, CONTEXT)
      fake.click(frame().CloseButton)
      assert.is_false(frame():IsShown())
      assert.equals(1, fake.blocked)
    end)

    it("NR3 works while a PvP match restricts chat (the note flow keeps running)", function()
      fake.changeRestriction(env.Enum.AddOnRestrictionType.PvPMatch, true)
      fake.flush()
      assert.is_true(ns.Guard.IsChatLocked())
      W.Open(KEY, CONTEXT)
      fake.type(box(), "met in a battleground")
      fake.click(frame().SaveButton)
      assert.equals("met in a battleground", ns.Store.Get(KEY).comment)
    end)
  end)

  describe("buttons (Button Order Rule, LOC-006)", function()
    it("NL1 puts Delete bottom left, Save bottom right and Cancel 8 to the left of Save (1.1.1)", function()
      note({ name = NAME })
      W.Open(KEY, CONTEXT)
      local f = frame()
      assert.same({ "BOTTOMLEFT", f, "BOTTOMLEFT", 12, 10 }, { f.DeleteButton:GetPoint(1) })
      assert.same({ "BOTTOMRIGHT", f, "BOTTOMRIGHT", -12, 10 }, { f.SaveButton:GetPoint(1) })
      assert.same({ "BOTTOMRIGHT", f.SaveButton, "BOTTOMLEFT", -8, 0 }, { f.CancelButton:GetPoint(1) })
      for _, b in ipairs({ f.DeleteButton, f.SaveButton, f.CancelButton }) do
        assert.equals("UIPanelButtonTemplate", b.template)
      end
      assert.same({ "Delete", "Save", "Cancel" }, { f.DeleteButton:GetText(), f.SaveButton:GetText(), f.CancelButton:GetText() })
    end)

    it("NL2 sizes each button to its text, at least 84 wide", function()
      W.Open(KEY, CONTEXT)
      local f = frame()
      for _, b in ipairs({ f.DeleteButton, f.SaveButton, f.CancelButton }) do
        assert.equals(84, b:GetWidth())
      end
    end)

    it("NL3 widens a button whose text needs more than 84", function()
      ns.Locale._use("deDE")
      ns.Locale.register("deDE", { Delete = "Endgueltig entfernen" })
      W.Open(KEY, CONTEXT)
      local b = frame().DeleteButton
      assert.equals(b:GetTextWidth() + 40, b:GetWidth())
      assert.is_true(b:GetWidth() > 84)
    end)
  end)

  -- DR-005: every script and popup handler of the window is a Guard wrapper, and a failure
  -- inside it stays inside it (assert_contained: one ring entry, nothing escapes).
  describe("containment (DR-005)", function()
    local probes
    before_each(function()
      probes = {}
      note({ name = NAME, comment = "x" })
      W.Open(KEY, CONTEXT)
    end)
    local function check(trigger, fail)
      contained.assert_contained(trigger, { ns = ns, env = env, fail = fail })
    end

    it("NZ1 a status button's OnClick", function()
      check(function() fake.click(status("positive")) end, { { ns.Icons, "TextColor" } })
    end)
    it("NZ2 a status button's OnEnter", function()
      check(function() fake.enter(status("positive")) end, { { env.GameTooltip, "SetOwner" } })
    end)
    it("NZ3 a status button's OnLeave", function()
      fake.enter(status("positive"))
      check(function() fake.leave(status("positive")) end, { { env.GameTooltip, "IsOwned" } })
    end)
    it("NZ4 Save's OnClick, and the window still saves afterwards", function()
      check(function() fake.click(frame().SaveButton) end, { { ns.Store, "Save" } })
      assert.is_true(frame():IsShown())
      fake.type(box(), "y")
      fake.click(frame().SaveButton)
      assert.equals("y", ns.Store.Get(KEY).comment)
    end)
    it("NZ5 Cancel's OnClick", function()
      check(function() fake.click(frame().CancelButton) end, { { frame(), "Hide" } })
    end)
    it("NZ6 the close button's OnClick", function()
      check(function() fake.click(frame().CloseButton) end, { { frame(), "Hide" } })
    end)
    it("NZ7 Delete's OnClick", function()
      check(function() fake.click(frame().DeleteButton) end, { { ns.Dialogs, "ConfirmDelete" } })
    end)
    it("NZ8 the Delete popup's confirm", function()
      fake.click(frame().DeleteButton)
      local p = popup()
      check(function() fake.clickPopup(p, 1) end, { { ns.Store, "Delete" } })
    end)
    it("NZ9 the Discard popup's confirm", function()
      fake.type(box(), "changed")
      W.Open(OTHER, {})
      local p = popup()
      check(function() fake.clickPopup(p, 1) end, { { ns.Store, "Get" } })
    end)
    it("NZ10 OnDragStart", function()
      check(function() fake.drag(frame(), 1, 1) end, { { frame(), "StartMoving" } })
    end)
    it("NZ11 OnDragStop", function()
      check(function() fake.drag(frame(), 1, 1) end, { { ns.Store, "Setting" } })
    end)
    it("NZ12 OnHide", function()
      check(function() W.Close() end, { { field(), "ClearFocus" } })
      assert.is_false(frame():IsShown())
    end)
    it("NZ13 the field's OnTextChanged", function()
      check(function() fake.type(box(), "z") end, { { box(), "GetNumLetters" } })
    end)
    it("NZ14 the field's OnEscapePressed", function()
      check(function() fake.escape() end, { { frame(), "Hide" } })
    end)
  end)
end)

-- 1.4.0 (TASK-057; docs/superpowers/specs/2026-12-22-add-note-by-name-design.md "Note window: the new-note
-- mode"): NoteWindow.OpenNew() puts a name field with Check in the header and a result line under it; Check,
-- or Enter in the field, checks the name with one /who (WhoCheck); a name with a note opens that note.
for _, client in ipairs({ "forever", "retail" }) do
  local FOREVER = client == "forever"
  local FULL = FOREVER and "Thrall Doomhammer" or "Thrall-Draenor"
  local KEY = FOREVER and "thrall doomhammer" or "thrall-draenor"
  local PROMPT = FOREVER and "Thrall Doomhammer" or "Thrall-Draenor"
  local HINT = FOREVER and "Type the character's full name." or "Your own realm when you leave it out."
  local NOT_FOUND = "Not online right now, or the name is misspelled."
  local NO_ANSWER = "No answer from the server. Try again in a moment."

  local function byte(x) return math.floor(x * 255 + 0.5) end
  local function bytes(r, g, b) return { byte(r), byte(g), byte(b) } end
  local function hexBytes(hex) return { design.bytes(hex) } end

  describe("NoteWindow new-note mode (" .. client .. ")", function()
    local ns, env, fake, W

    local function boot(notes)
      ns, env, fake = ui.load({ client = client, db = notes and { version = 3, client = client, notes = notes,
        settings = { introSeen = true, newsSeen = "9.9.9" } } or nil })
      W = ns.NoteWindow
    end
    before_each(function() boot() end)

    local function frame() return env.PlayerCodexNoteWindow end
    local function box() return frame().NameBox end
    local function comment() return frame().Field:GetEditBox() end
    local function result() return frame().Result:GetText() end
    local function color(fs) return bytes(fs:GetTextColor()) end
    local function amber() return hexBytes(design.color("status-neutral-text")) end
    local function muted() return hexBytes(design.color("muted-warm")) end
    local function info(name, extra)
      local t = { fullName = name, fullGuildName = "Horde Elite", level = 60, raceStr = "Orc", classStr = "Warrior",
        area = "Orgrimmar", filename = "WARRIOR" }
      for k, v in pairs(extra or {}) do t[k] = v end
      return t
    end
    local function status(s)
      for _, b in ipairs(frame().Statuses) do
        if b.status == s then return b end
      end
    end
    local function lock()
      fake.changeRestriction(env.Enum.AddOnRestrictionType.PvPMatch, true)
      fake.advance(0)
    end
    local function shownPopup()
      local shown = fake.shownPopups()
      return shown[#shown]
    end

    it("NB-open shows an empty name field with the prompt, Check and the hint, and no Delete", function()
      assert.is_true(W.OpenNew())
      local f = frame()
      assert.is_true(f:IsShown())
      assert.is_true(W.IsNew())
      assert.equals("Codex Note", f:GetTitleText():GetText())
      assert.is_true(box():IsVisible())
      assert.is_true(box().focused)
      assert.equals("", box():GetText())
      assert.is_true(f.NamePrompt:IsVisible())
      assert.equals(PROMPT, f.NamePrompt:GetText())
      assert.is_true(f.CheckButton:IsVisible())
      assert.equals("Check", f.CheckButton:GetText())
      assert.equals(HINT, result())
      assert.same(muted(), color(f.Result))
      assert.is_false(f.DeleteButton:IsShown())
      assert.is_false(f.Name:IsShown())
      assert.is_false(f.Details:IsShown())
      assert.is_true(status("neutral").Plate[1]:IsShown())
      assert.equals("", comment():GetText())
      assert.equals(336, f:GetHeight()) -- the body 10 lower, under a two-line result
      assert.equals(-103, select(5, f.Statuses[1]:GetPoint()))
      assert.is_false(box():IsAutoFocus())
      assert.equals(64, box():GetMaxLetters())
      assert.equals(comment(), box().nextEditBox)
      fake.type(box(), "T")
      assert.is_false(f.NamePrompt:IsShown())
      -- an ordinary note afterwards: the header is the name again
      fake.type(box(), "")
      W.Open("jaina proudmoore", { name = "Jaina" })
      assert.is_false(W.IsNew())
      assert.is_true(f.Name:IsShown())
      assert.is_true(f.Details:IsShown())
      assert.is_false(box():IsShown())
      assert.is_false(f.CheckButton:IsShown())
      assert.is_false(f.Result:IsShown())
      assert.equals(326, f:GetHeight())
      assert.equals(-93, select(5, f.Statuses[1]:GetPoint()))
    end)

    it("NB-check checks the name on Enter: Checking…, then the details, the game's spelling, the class colour", function()
      W.OpenNew()
      local f = frame()
      fake.type(box(), FOREVER and "thrall doomhammer" or "thrall-draenor")
      fake.pressEnter(box())
      assert.equals(1, #fake.whoSent)
      assert.equals('n-"thrall"', fake.whoSent[1][1])
      assert.equals("Checking…", result())
      assert.is_false(f.CheckButton:IsEnabled())
      assert.is_false(f.SaveButton:IsEnabled())
      assert.is_true(f.CancelButton:IsEnabled())
      fake.answerWho({ info(FULL) })
      assert.equals("Level 60 Orc Warrior \194\183 <Horde Elite>", result())
      assert.same(muted(), color(f.Result))
      assert.equals(FULL, box():GetText())
      assert.same(bytes(ns.Format.ClassColor("WARRIOR")), color(box()))
      assert.is_true(f.CheckButton:IsEnabled())
      assert.is_true(f.SaveButton:IsEnabled())
      assert.is_true(W.IsShown())
      assert.equals(0, fake.whoPrinted)
    end)

    it("NB-check checks on the Check button too", function()
      W.OpenNew()
      fake.type(box(), FULL)
      fake.click(frame().CheckButton)
      assert.equals(1, #fake.whoSent)
      fake.answerWho({})
      assert.equals(NOT_FOUND, result())
      assert.same(amber(), color(frame().Result))
    end)

    it("NB-results: not found, no answer, not a name, paused", function()
      W.OpenNew()
      fake.type(box(), FULL)
      fake.pressEnter(box())
      fake.advance(5)
      assert.equals(NO_ANSWER, result())
      assert.same(amber(), color(frame().Result))
      fake.type(box(), FOREVER and "Thrall" or "Thrall Doom")
      fake.pressEnter(box())
      assert.equals(FOREVER and "Use the full name, for example Thrall Doomhammer." or "That is not a character name.",
        result())
      assert.same(amber(), color(frame().Result))
      assert.equals(1, #fake.whoSent)
      assert.is_true(box().focused)
      fake.type(box(), FULL)
      lock()
      fake.pressEnter(box())
      assert.equals("Checking paused: PvP match. The name is saved as you typed it.", result())
      assert.same(amber(), color(frame().Result))
      assert.equals(1, #fake.whoSent)
    end)

    it("NB-results: an unnamed restriction gives the general paused line", function()
      W.OpenNew()
      fake.type(box(), FULL)
      fake.fire("ADDON_RESTRICTION_STATE_CHANGED", env.Enum.AddOnRestrictionType.PvPMatch,
        env.Enum.AddOnRestrictionState.Activating)
      assert.is_true(ns.Guard.IsChatLocked())
      fake.pressEnter(box())
      assert.equals("Checking paused while Blizzard restricts addons. The name is saved as you typed it.", result())
    end)

    it("NB-edit cancels a check in progress when the name changes, and clears a found result", function()
      W.OpenNew()
      fake.type(box(), FULL)
      fake.pressEnter(box())
      fake.type(box(), FULL .. "x")
      assert.is_false(ns.WhoCheck.Busy())
      assert.equals(HINT, result())
      assert.is_true(frame().CheckButton:IsEnabled())
      assert.is_true(frame().SaveButton:IsEnabled())
      fake.answerWho({ info(FULL .. "x") }) -- the late answer to the old name
      assert.equals(HINT, result())
      assert.equals(FULL .. "x", box():GetText())
      fake.type(box(), FULL)
      fake.pressEnter(box())
      fake.answerWho({ info(FULL) })
      assert.same(bytes(ns.Format.ClassColor("WARRIOR")), color(box()))
      fake.type(box(), FULL .. "y")
      assert.same({ 255, 255, 255 }, color(box()))
      assert.equals(HINT, result())
    end)

    describe("a name that has a note", function()
      local NOTES = {}
      before_each(function()
        NOTES = { [KEY] = { name = FULL, status = "negative", comment = "Ninja looter", created = 1, updated = 2 } }
        boot(NOTES)
      end)

      it("NB-existing: Check with nothing entered opens that note", function()
        W.OpenNew()
        fake.type(box(), FULL)
        fake.pressEnter(box())
        assert.same({}, fake.whoSent)
        assert.is_false(W.IsNew())
        assert.equals(FULL, frame().Name:GetText())
        assert.equals("Ninja looter", comment():GetText())
        assert.is_true(frame().DeleteButton:IsShown())
      end)

      it("NB-existing: with a standing chosen it asks first; Keep editing keeps the new note", function()
        W.OpenNew()
        fake.click(status("positive"))
        fake.type(box(), FULL)
        fake.click(frame().CheckButton)
        local p = shownPopup()
        assert.equals("PLAYERCODEX_OPEN_EXISTING", p.which)
        assert.equals("You already have a note on " .. FULL .. ". Open it? What you wrote here is discarded.", p.text)
        assert.is_true(W.IsNew())
        fake.clickPopup(p, 2)
        assert.is_true(W.IsNew())
        assert.is_true(box().focused)
        assert.equals("negative", ns.Store.Get(KEY).status)
        fake.click(frame().CheckButton)
        fake.clickPopup(shownPopup(), 1)
        assert.is_false(W.IsNew())
        assert.equals("Ninja looter", comment():GetText())
        assert.equals("negative", ns.Store.Get(KEY).status)
        assert.same({}, fake.whoSent)
      end)
    end)

    it("NB-switch: OpenNew over unsaved changes asks first; Discard opens the new note", function()
      W.Open("jaina proudmoore", { name = "Jaina" })
      fake.type(comment(), "a mage")
      assert.is_false(W.OpenNew())
      local p = shownPopup()
      assert.equals("PLAYERCODEX_DISCARD_CHANGES", p.which)
      assert.is_false(W.IsNew())
      fake.clickPopup(p, 1)
      assert.is_true(W.IsNew())
      assert.equals("", comment():GetText())
      -- OpenNew while it already shows: it keeps what is typed
      fake.type(box(), "Thr")
      assert.is_true(W.OpenNew())
      assert.equals("Thr", box():GetText())
    end)

    it("NB-switch: a right-click's note over a typed name asks first; Discard ends the check", function()
      W.OpenNew()
      fake.type(box(), FULL)
      fake.pressEnter(box())
      assert.is_false(W.Open("jaina proudmoore", { name = "Jaina" }))
      assert.equals("PLAYERCODEX_DISCARD_CHANGES", shownPopup().which)
      assert.is_true(ns.WhoCheck.Busy())
      fake.clickPopup(shownPopup(), 1)
      assert.is_false(ns.WhoCheck.Busy())
      assert.is_false(W.IsNew())
      assert.equals("Jaina", frame().Name:GetText())
      assert.is_false(fake.whoToUi)
    end)

    it("NB-close: Cancel with a typed name asks first; closing ends the check", function()
      W.OpenNew()
      fake.type(box(), FULL)
      fake.click(frame().CancelButton)
      assert.equals("PLAYERCODEX_DISCARD_CHANGES", shownPopup().which)
      assert.is_true(W.IsShown())
      fake.clickPopup(shownPopup(), 2)
      fake.pressEnter(box())
      assert.is_true(ns.WhoCheck.Busy())
      W.Close()
      assert.is_false(ns.WhoCheck.Busy())
      assert.is_false(fake.whoToUi)
      fake.answerWho({ info(FULL) })
      assert.same({}, env.errors)
      -- an empty new note closes at once
      W.OpenNew()
      assert.equals(HINT, result())
      fake.click(frame().CancelButton)
      assert.is_false(W.IsShown())
    end)

    it("NB-close: Esc in the name field closes, asking first when a name is typed", function()
      W.OpenNew()
      assert.equals("editbox", fake.escape())
      assert.is_false(W.IsShown())
      W.OpenNew()
      fake.type(box(), "Thr")
      fake.escape()
      assert.is_true(W.IsShown())
      assert.equals("PLAYERCODEX_DISCARD_CHANGES", shownPopup().which)
    end)

    it("NB-tour: OpenNew over the tour's practice note replaces it as a right-click's note does", function()
      W.Open("practice", { name = "Mirelle", practice = true })
      assert.is_true(W.IsPractice())
      assert.is_true(W.OpenNew())
      assert.is_false(W.IsPractice())
      assert.is_true(W.IsNew())
    end)
  end)
end

-- 1.4.0 (TASK-057; the design's "Save in the new-note mode"): Save checks the name first, saves the found
-- character's details, asks Save anyway / Check again / Cancel otherwise, and never overwrites a note.
for _, client in ipairs({ "forever", "retail" }) do
  local FOREVER = client == "forever"
  local FULL = FOREVER and "Thrall Doomhammer" or "Thrall-Draenor"
  local KEY = FOREVER and "thrall doomhammer" or "thrall-draenor"
  local NOT_FOUND = "%s is not online right now, or the name is misspelled. Save the note anyway?"
  local NO_ANSWER = "Player Codex couldn't check %s right now. Save the note anyway?"

  describe("NoteWindow new-note Save (" .. client .. ")", function()
    local ns, env, fake, W

    local function boot(notes)
      ns, env, fake = ui.load({ client = client, db = notes and { version = 3, client = client, notes = notes,
        settings = { introSeen = true, newsSeen = "9.9.9" } } or nil })
      W = ns.NoteWindow
    end
    before_each(function() boot() end)

    local function frame() return env.PlayerCodexNoteWindow end
    local function box() return frame().NameBox end
    local function comment() return frame().Field:GetEditBox() end
    local function info(name, extra)
      local t = { fullName = name, fullGuildName = "Horde Elite", level = 60, raceStr = "Orc", classStr = "Warrior",
        area = "Orgrimmar", filename = "WARRIOR" }
      for k, v in pairs(extra or {}) do t[k] = v end
      return t
    end
    local function status(s)
      for _, b in ipairs(frame().Statuses) do
        if b.status == s then return b end
      end
    end
    local function shownPopup()
      local shown = fake.shownPopups()
      return shown[#shown]
    end
    local function lock()
      fake.changeRestriction(env.Enum.AddOnRestrictionType.PvPMatch, true)
      fake.advance(0)
    end
    -- A new note: the name typed, a standing and a comment.
    local function write(name)
      W.OpenNew()
      fake.type(box(), name or FULL)
      fake.click(status("negative"))
      fake.type(comment(), "Left mid-run")
    end
    local function save() fake.click(frame().SaveButton) end

    it("NS-invalid: a name that is no full name is not saved and gets no /who", function()
      write(FOREVER and "Thrall" or "Thrall Doom")
      save()
      assert.equals(FOREVER and "Use the full name, for example Thrall Doomhammer." or "That is not a character name.",
        frame().Result:GetText())
      assert.is_true(box().focused)
      assert.same({}, fake.whoSent)
      assert.equals(0, ns.Store.Count())
      assert.is_true(W.IsShown())
    end)

    it("NS-wait: Save checks first; found saves with the details and closes", function()
      write(FOREVER and "thrall doomhammer" or "thrall-draenor")
      save()
      assert.equals(1, #fake.whoSent)
      assert.equals("Checking…", frame().Result:GetText())
      assert.is_nil(ns.Store.Get(KEY))
      fake.answerWho({ info(FULL, { level = 58 }) })
      local n = ns.Store.Get(KEY)
      assert.same({ FULL, "negative", "Left mid-run", 58, "Orc", "WARRIOR", "Horde Elite" },
        { n.name, n.status, n.comment, n.level, n.race, n.class, n.guild })
      assert.is_false(W.IsShown())
      assert.same({}, fake.shownPopups())
      assert.equals(0, fake.whoPrinted)
    end)

    it("NS-checked: a name Check found saves at once, with no second /who", function()
      write()
      fake.click(frame().CheckButton)
      fake.answerWho({ info(FULL) })
      save()
      assert.equals(1, #fake.whoSent)
      assert.equals("WARRIOR", ns.Store.Get(KEY).class)
      assert.is_false(W.IsShown())
    end)

    it("NS-wait: not found asks; Save anyway saves the name as typed, without details", function()
      write()
      save()
      fake.answerWho({})
      local p = shownPopup()
      assert.equals("PLAYERCODEX_SAVE_UNCHECKED", p.which)
      assert.equals(NOT_FOUND:format(FULL), p.text)
      assert.is_nil(ns.Store.Get(KEY))
      assert.equals("Not online right now, or the name is misspelled.", frame().Result:GetText())
      fake.clickPopup(p, 1)
      local n = ns.Store.Get(KEY)
      assert.same({ FULL, "negative", "Left mid-run" }, { n.name, n.status, n.comment })
      assert.is_nil(n.class)
      assert.is_nil(n.level)
      assert.is_false(W.IsShown())
    end)

    it("NS-wait: no answer asks with its own text; Check again sends a new /who and saves when found", function()
      write()
      save()
      fake.advance(5)
      local p = shownPopup()
      assert.equals(NO_ANSWER:format(FULL), p.text)
      fake.clickPopup(p, 2)
      assert.equals(2, #fake.whoSent)
      assert.same({}, fake.forbidden)
      assert.is_nil(shownPopup())
      fake.answerWho({ info(FULL) })
      assert.equals("WARRIOR", ns.Store.Get(KEY).class)
      assert.is_false(W.IsShown())
    end)

    it("NS-wait: Check again that finds nothing again asks again", function()
      write()
      save()
      fake.answerWho({})
      fake.clickPopup(shownPopup(), 2)
      fake.answerWho({})
      assert.equals("PLAYERCODEX_SAVE_UNCHECKED", shownPopup().which)
      assert.is_nil(ns.Store.Get(KEY))
    end)

    it("NS-wait: Cancel and Esc go back to the name field, saving nothing", function()
      write()
      save()
      fake.answerWho({})
      fake.clickPopup(shownPopup(), 3)
      assert.is_true(W.IsShown())
      assert.is_true(box().focused)
      assert.is_nil(ns.Store.Get(KEY))
      save()
      fake.answerWho({})
      assert.equals("dialog", fake.escape())
      assert.is_true(W.IsShown())
      assert.is_true(box().focused)
      assert.is_nil(ns.Store.Get(KEY))
    end)

    it("NS-locked: while Blizzard restricts addons Save keeps the name as typed at once, with no /who", function()
      write(FOREVER and "thrall  doomhammer" or "thrall")
      lock()
      save()
      assert.same({}, fake.whoSent)
      local key = FOREVER and KEY or "thrall-argentdawn"
      local n = ns.Store.Get(key)
      assert.equals(FOREVER and "thrall doomhammer" or "thrall-ArgentDawn", n.name)
      assert.is_nil(n.class)
      assert.is_false(W.IsShown())
    end)

    it("NS-name: the game's spelling when found; the key is the typed name's", function()
      write(FOREVER and "thrall doomhammer" or "thrall")
      save()
      fake.answerWho({ info(FOREVER and "Thrall Doomhammer" or "Thrall") })
      local key = FOREVER and KEY or "thrall-argentdawn"
      assert.equals(FOREVER and "Thrall Doomhammer" or "Thrall-ArgentDawn", ns.Store.Get(key).name)
      assert.equals(1, ns.Store.Count())
    end)

    it("NS-restricted: a restriction during Save's wait saves nothing; the next Save keeps the name as typed", function()
      write()
      save()
      lock()
      assert.equals("Checking paused: PvP match. The name is saved as you typed it.", frame().Result:GetText())
      assert.is_nil(ns.Store.Get(KEY))
      assert.is_nil(shownPopup())
      assert.is_true(frame().SaveButton:IsEnabled())
      save()
      assert.equals(FULL, ns.Store.Get(KEY).name)
      assert.equals(1, #fake.whoSent)
    end)

    describe("a name that has a note", function()
      before_each(function()
        boot({ [KEY] = { name = FULL, status = "positive", comment = "Great tank", created = 1, updated = 2 } })
      end)

      it("NS-existing: Save never overwrites it: it asks, then opens it, or keeps editing", function()
        write()
        save()
        local p = shownPopup()
        assert.equals("PLAYERCODEX_OPEN_EXISTING", p.which)
        fake.clickPopup(p, 2)
        assert.is_true(W.IsNew())
        assert.same({ "positive", "Great tank" }, { ns.Store.Get(KEY).status, ns.Store.Get(KEY).comment })
        save()
        fake.clickPopup(shownPopup(), 1)
        assert.is_false(W.IsNew())
        assert.equals("Great tank", comment():GetText())
        assert.same({ "positive", "Great tank" }, { ns.Store.Get(KEY).status, ns.Store.Get(KEY).comment })
        assert.same({}, fake.whoSent)
      end)
    end)

    it("NS-existing: a note made while the /who was out is not overwritten when the answer comes", function()
      write()
      save()
      ns.Store.Save(KEY, { name = FULL, status = "positive", comment = "Imported" })
      fake.answerWho({ info(FULL) })
      assert.equals("Imported", ns.Store.Get(KEY).comment)
      assert.equals("PLAYERCODEX_OPEN_EXISTING", shownPopup().which)
    end)

    it("NS-away: closing the window, or opening another note, ends the wait and hides the popup", function()
      write()
      save()
      W.Close()
      fake.answerWho({ info(FULL) })
      assert.is_nil(ns.Store.Get(KEY))
      assert.is_false(fake.whoToUi)
      write()
      save()
      fake.answerWho({})
      assert.equals("PLAYERCODEX_SAVE_UNCHECKED", shownPopup().which)
      W.Close()
      assert.same({}, fake.shownPopups())
      assert.is_nil(ns.Store.Get(KEY))
      write()
      save()
      fake.answerWho({})
      fake.type(box(), FULL .. "x") -- editing the name drops the question
      assert.same({}, fake.shownPopups())
      W.Open("jaina proudmoore", { name = "Jaina" })
      fake.clickPopup(shownPopup(), 1) -- Discard
      assert.is_false(W.IsNew())
      assert.same({}, fake.shownPopups())
      assert.equals(0, ns.Store.Count())
    end)

    it("NS-popup: Check or Save while the question is up closes it first", function()
      write()
      save()
      fake.answerWho({})
      assert.equals("PLAYERCODEX_SAVE_UNCHECKED", shownPopup().which)
      fake.click(frame().CheckButton)
      assert.same({}, fake.shownPopups())
      assert.equals(2, #fake.whoSent)
      fake.answerWho({ info(FULL) })
      assert.is_nil(ns.Store.Get(KEY)) -- Check only checks
      assert.equals("Level 60 Orc Warrior \194\183 <Horde Elite>", frame().Result:GetText())
      fake.type(box(), FULL .. "x")
      save()
      fake.answerWho({})
      assert.equals("PLAYERCODEX_SAVE_UNCHECKED", shownPopup().which)
      save()
      assert.same({}, fake.shownPopups())
      assert.equals("Checking…", frame().Result:GetText())
    end)

    it("NS-throw: a /who that throws shows Checking…, then after 5 s no answer, and Save asks", function()
      env.C_FriendList.SendWho = function() error("who boom", 0) end
      write()
      fake.click(frame().CheckButton)
      guard_ring.acknowledge(ns.Guard.Errors()[1])
      assert.equals("Checking…", frame().Result:GetText())
      assert.is_false(frame().SaveButton:IsEnabled())
      fake.advance(5)
      assert.equals("No answer from the server. Try again in a moment.", frame().Result:GetText())
      assert.is_true(frame().CheckButton:IsEnabled())
      assert.is_true(frame().SaveButton:IsEnabled())
      save()
      for _, e in ipairs(ns.Guard.Errors()) do guard_ring.acknowledge(e) end
      fake.advance(5)
      assert.equals(NO_ANSWER:format(FULL), shownPopup().text)
      assert.is_nil(ns.Store.Get(KEY))
    end)

    it("NS-chat: no path prints to chat", function()
      write()
      save()
      fake.answerWho({})
      fake.clickPopup(shownPopup(), 2)
      fake.advance(5)
      fake.clickPopup(shownPopup(), 1)
      assert.equals(0, fake.whoPrinted)
      assert.same({}, fake.chat)
      assert.same({}, env.errors)
    end)
  end)
end
