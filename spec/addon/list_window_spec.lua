-- The codex list window (TASK-013; PRD-LIST-REQ-001..014, NFR-009/010/012, SAFE-009, DR-005/
-- 007/009; DESIGN.md List Window, Empty State, Checked-Plate, Amber Means Caution, Shape-First).
-- The specs drive the window only through the fake client, as the player does: fake.hover for
-- every mouse move (mouse focus: OnLeave before OnEnter, IsMouseOver of parents), fake.type and
-- fake.click, fake.escape, fake.clickPopup, fake.slashCommand, fake.settings and the
-- ScrollBox fake (spec/helpers/scrollbox.lua). Guard.IsChatLocked is never stubbed: the lock
-- comes from the client's restriction state (fake.changeRestriction).
-- Groups: LB building, RW rows, SR search, SC search cache, TG toggles, HN no match, DE hover and delete, PF
-- 5,000 notes, RS restriction strip, EM empty state, CN count, RF refresh, OP Options, IM the
-- import hook (TASK-015), SL slash, PO position, SF safety, CT containment.
-- Loads the core, Slash, Dialogs, NoteWindow, SettingsPanel and ListWindow only, so no other
-- integration's hooks change a count.
local budget = require("spec.helpers.budget")
local contained = require("spec.helpers.contained")
local design = require("spec.helpers.design")
local guard_ring = require("spec.helpers.guard_ring")
local secret = require("spec.helpers.secret")
local style = require("spec.helpers.marker_style")
local ui = require("spec.helpers.ui")

local FILES = ui.filesBefore("Core/Init.lua")
for _, f in ipairs({ "Core/Init.lua", "Core/ShareWire.lua", "Integrations/Slash.lua", "Integrations/Share.lua",
  "Integrations/WhoCheck.lua",
  "UI/Dialogs.lua", "UI/WindowPosition.lua", "UI/Hairline.lua", "UI/NoteWindow.lua", "UI/SettingsPanel.lua",
  "UI/ListWindow.lua" }) do
  FILES[#FILES + 1] = f
end

local NOW, DAY = 1795953600, 86400 -- 29 Nov 2026 12:00 UTC
local MEDIA = "Interface\\AddOns\\PlayerCodex\\Media\\Status-"
local PAUSED = "Paused while Blizzard restricts addons. Back when it ends."
local NO_SURNAME = "|cffa39b8f(no surname)|r"

-- A stored note, created and last saved `age` seconds before NOW.
local function note(name, status, comment, age, class)
  return { name = name, status = status, comment = comment, class = class, created = NOW - (age or 0),
    updated = NOW - (age or 0), source = "codex" }
end

-- Newest first: Jaina (now), Thrall (3 days), Rexxar (8 days), Ysolde (15 days, no surname).
local function four()
  return {
    ["thrall doomhammer"] = note("Thrall Doomhammer", "positive", "Helped at Rend's door", 3 * DAY, "SHAMAN"),
    ["jaina proudmoore"] = note("Jaina Proudmoore", "negative", "Ninja-looted", 0, "MAGE"),
    ["rexxar misha"] = note("Rexxar Misha", "neutral", "Sells pets", 8 * DAY, "HUNTER"),
    ["ysolde"] = note("Ysolde", "neutral", "Portals in Ironforge", 15 * DAY, "MAGE"),
  }
end

-- n notes with 100-letter comments over the three statuses, note i saved i minutes ago.
local STATUSES = { "positive", "neutral", "negative" }
local function many(n)
  local out = {}
  local filler = string.rep("abcdefghij", 10)
  for i = 1, n do
    out[("player%05d realm"):format(i)] = note(("Player%05d Realm"):format(i), STATUSES[i % 3 + 1],
      filler, i * 60, "WARRIOR")
  end
  return out
end

local function byte(x) return math.floor(x * 255 + 0.5) end
local function bytes(r, g, b) return { byte(r), byte(g), byte(b) } end
local function token(name) return { design.bytes(design.color(name)) } end
local function textColor(fs) return bytes(fs:GetTextColor()) end

describe("ListWindow", function()
  local ns, env, fake, T, State, clock

  -- opts: notes (default FOUR), client, db (the whole saved table), files, login
  local function boot(opts)
    opts = opts or {}
    local c = opts.client or "forever"
    clock = NOW
    local db = opts.db
    if db == nil then db = { version = 1, client = c, notes = opts.notes or four() } end
    local files = opts.files
    if files == nil then files = FILES elseif files == false then files = nil end
    ns, env, fake = ui.load({ client = c, files = files, db = db, login = opts.login,
      globals = { time = function() return clock end } })
    T, State = env.Enum.AddOnRestrictionType, env.Enum.AddOnRestrictionState
  end
  local function open() ns.ListWindow.Open() end
  local function frame() return env.PlayerCodexListWindow end
  local function box() return frame().ScrollBox end
  local function rows() return box():GetFrames() end
  local function keys()
    local out = {}
    for _, r in ipairs(rows()) do out[#out + 1] = r.key end
    return out
  end
  local function names()
    local out = {}
    for _, r in ipairs(rows()) do out[#out + 1] = r.Name:GetText() end
    return out
  end
  local function rowFrames()
    return fake.findAll(function(w) return w.parent == box().ScrollTarget end)
  end
  local function typeSearch(s) fake.type(frame().Search, s) end
  local function toggle(status)
    for _, b in ipairs(frame().Toggles) do
      if b.status == status then return b end
    end
  end
  local function lock(kind)
    fake.changeRestriction(kind or T.PvPMatch, true)
    fake.flush() -- Guard's re-check, then the list's pass it schedules
  end
  local function unlock(kind)
    fake.changeRestriction(kind or T.PvPMatch, false)
    fake.flush()
  end
  local function popup()
    local shown = fake.shownPopups()
    return shown[#shown]
  end
  local function point(w, name)
    for _, p in ipairs(w.points) do
      if p[1] == name then return p end
    end
  end
  local function timers() return #fake.timerDelays end
  local function tipText() return fake.tooltip.lines[1] and fake.tooltip.lines[1][1] end
  local function importArea() return frame().Import end

  before_each(function() boot() end)

  ---------------------------------------------------------------------------
  describe("LB building (lazy; one hook at load)", function()
    it("LB1 builds nothing at load; the slash opener builds and shows the window", function()
      assert.is_nil(env.PlayerCodexListWindow)
      assert.same({}, env.UISpecialFrames)
      assert.equals(0, timers())
      assert.is_nil(fake.find(function(w) return w.template == "WowScrollBoxList" end))
      ns.ListWindow.Close() -- before any Open: nothing to close
      assert.is_true(fake.slashCommand("/playercodex"))
      assert.is_true(frame():IsShown())
      assert.same({}, fake.out)
    end)

    it("LB2 builds one 420x466 ButtonFrameTemplate titled Player Codex, listed once in UISpecialFrames", function()
      open()
      ns.ListWindow.Close()
      open()
      local f = frame()
      assert.equals(1, #fake.findAll(function(w) return w.template == "ButtonFrameTemplate" end))
      assert.equals("ButtonFrameTemplate", f.template)
      assert.same({ 420, 466 }, { f:GetSize() })
      assert.equals("Player Codex", f:GetTitleText():GetText())
      assert.equals(ns.Icons.LOGO, f:GetPortrait():GetTexture())
      assert.is_true(f.movable)
      assert.is_true(f.clamped)
      assert.is_true(f.toplevel)
      assert.same({ "LeftButton" }, f.drag)
      assert.same({ "PlayerCodexListWindow" }, env.UISpecialFrames)
      assert.is_true(ns.Guard.IsWrapped(f.CloseButton:GetScript("OnClick")))
      local dontSave
      for _, c in ipairs(f.calls) do
        if c[1] == "SetDontSavePosition" then dontSave = c[2] end
      end
      assert.is_true(dontSave)
    end)

    it("LB3 has a SearchBoxTemplate 20 high, in the width Add note… leaves, prompting Search notes in Disabled Grey, keeping the template's handler", function()
      open()
      local s = frame().Search
      assert.equals("SearchBoxTemplate", s.template)
      assert.is_true(rawequal(s, env.PlayerCodexListWindowSearch))
      -- 1.4.0: 207 before; now from x 67 to 8 short of Add note… (102 from the right)
      assert.same({ 420 - 102 - frame().AddNote:GetWidth() - 8 - 67, 20 }, { s:GetSize() })
      assert.same({ "TOPLEFT", frame(), "TOPLEFT", 67, -31 }, s.points[1])
      assert.equals("Search notes", s.Instructions:GetText())
      assert.same(token("disabled-grey"), textColor(s.Instructions))
      s:SetFocus()
      typeSearch("a")
      assert.is_false(s.Instructions:IsShown())
      assert.is_true(s.clearButton:IsShown())
    end)

    it("LB4 has three 24x24 status toggles, 28 apart from TOPRIGHT -14, -28, with 18-unit icons, all on", function()
      open()
      local t = frame().Toggles
      assert.equals(3, #t)
      for i, status in ipairs({ "positive", "neutral", "negative" }) do
        local b = t[i]
        assert.equals(status, b.status)
        assert.same({ 24, 24 }, { b:GetSize() })
        assert.same({ "TOPRIGHT", frame(), "TOPRIGHT", -14 - (3 - i) * 28, -28 }, b.points[1])
        assert.same({ 18, 18 }, { b.Icon:GetSize() })
        assert.equals(MEDIA .. status:gsub("^%l", string.upper), b.Icon:GetTexture())
        assert.is_false(b.Icon:IsDesaturated())
      end
    end)

    it("LB5 lists the rows in a WowScrollBoxList bound 1:1 to a MinimalScrollBar, 38-high Button rows", function()
      open()
      local sb = box()
      assert.equals("WowScrollBoxList", sb.template)
      assert.is_true(rawequal(sb:GetParent(), frame().Inset))
      assert.equals("MinimalScrollBar", sb.registeredScrollBar.template)
      assert.is_true(rawequal(sb.registeredScrollBar.registeredScrollBox, sb))
      for _, r in ipairs(rows()) do
        assert.equals("Button", r:GetObjectType())
        assert.is_true(rawequal(r:GetParent(), sb.ScrollTarget))
        assert.equals(38, r:GetHeight())
      end
    end)

    -- A frame or region with no anchor draws nothing in the client (and the fake still calls it
    -- visible), so every region the window places itself has its anchors pinned here.
    local function only(w, rel, point, relPoint, x, y)
      assert.same({ { point, rel, relPoint or point, x or 0, y or 0 } }, w.points)
    end
    local function span(w, rel, p1, p2)
      assert.same({ { p1, rel, p1, 0, 0 }, { p2, rel, p2, 0, 0 } }, w.points)
    end
    local function outlined(parent, edges)
      span(edges[1], parent, "TOPLEFT", "TOPRIGHT")
      span(edges[2], parent, "BOTTOMLEFT", "BOTTOMRIGHT")
      span(edges[3], parent, "TOPLEFT", "BOTTOMLEFT")
      span(edges[4], parent, "TOPRIGHT", "BOTTOMRIGHT")
      assert.equals(1, edges[1].height)
      assert.equals(1, edges[2].height)
      assert.equals(1, edges[3].width)
      assert.equals(1, edges[4].width)
    end
    local function textures(parent)
      return fake.findAll(function(w) return w.kind == "Texture" and rawequal(w.parent, parent) end)
    end

    it("LB6 places every region the window draws: the toggles' plate, the strip, the empty state, the list", function()
      open()
      local f = frame()
      for _, b in ipairs(f.Toggles) do
        local plate = b.Plate
        assert.is_true(rawequal(plate[1].allPoints, b)) -- the fill covers the button
        span(plate[1], b, "TOPLEFT", "BOTTOMRIGHT")
        outlined(b, { plate[2], plate[3], plate[4], plate[5] })
        only(b.Icon, b, "CENTER")
      end
      local strip = f.Strip
      local tex = textures(strip) -- creation order: tint, four edges, two pause bars
      assert.is_true(rawequal(tex[1].allPoints, strip))
      span(tex[1], strip, "TOPLEFT", "BOTTOMRIGHT")
      outlined(strip, { tex[2], tex[3], tex[4], tex[5] })
      for i, bar in ipairs(strip.Pause) do only(bar, strip, "LEFT", "LEFT", 8 + (i - 1) * 5, 0) end
      -- TASK-020 (LOC-006): the text wraps to two lines in a SetWidth of 362 (between the pause
      -- mark and 8 from the strip's end), so its height can be read at once
      assert.same({ { "LEFT", strip, "LEFT", 22, 0 } }, strip.Text.points)
      assert.equals(420 - 2 * 14 - 30, strip.Text:GetWidth())
      assert.equals("LEFT", strip.Text.justifyH)
      assert.is_true(strip.Text:CanWordWrap())
      assert.equals(2, strip.Text:GetMaxLines())
      local inset = f.Inset
      only(box(), inset, "TOPLEFT")
      assert.same({ { "TOPLEFT", box(), "TOPRIGHT", 3, -6 }, { "BOTTOMLEFT", box(), "BOTTOMRIGHT", 3, 6 } }, f.Bar.points)
      only(f.Hint, inset, "CENTER")
      -- 1.3.0: the count line stops 8 short of Share... (one line), Share 8 left of Options
      assert.same({ { "BOTTOMLEFT", f, "BOTTOMLEFT", 16, 13 }, { "RIGHT", f.Share, "LEFT", -8, 0 } }, f.Count.points)
      only(f.Share, f.Options, "BOTTOMRIGHT", "BOTTOMLEFT", -8, 0)
      only(f.DeleteReceived, f.Received, "LEFT", "RIGHT", 16, 0)
      only(f.Options, f, "BOTTOMRIGHT", "BOTTOMRIGHT", -12, 9)
      assert.is_true(rawequal(rows()[1].Wash.allPoints, rows()[1])) -- the hover wash covers the row
      span(rows()[1].Wash, rows()[1], "TOPLEFT", "BOTTOMRIGHT")
    end)

    it("LB7 places the empty state over its inset: three icons, the heading, the instruction and the import area", function()
      boot({ notes = {} })
      ns.ListWindow.SetImportSource({ List = function() return { { id = "s", label = "Source", enabled = true } } end,
        State = function() return true, "x" end, Start = function() end })
      open()
      local e, inset = frame().Empty, frame().Inset
      assert.is_true(rawequal(e.allPoints, inset))
      span(e, inset, "TOPLEFT", "BOTTOMRIGHT")
      for i, t in ipairs(e.Icons) do only(t, e, "TOP", "TOP", (i - 2) * 30, -36) end
      only(e.Title, e, "TOP", "TOP", 0, -70)
      -- TASK-020 (LOC-006): the heading 280 wide on two lines at most; the import area as wide
      -- as the inset less 28 (its button may be wider than the copy) and as tall as the button,
      -- 4 and its line; the line 280 wide on three lines at most
      assert.equals(280, e.Title:GetWidth())
      assert.equals(2, e.Title:GetMaxLines())
      only(e.Text, e.Title, "TOP", "BOTTOM", 0, -6)
      assert.equals(280, e.Text:GetWidth())
      local area = frame().Import
      only(area, e.Text, "TOP", "BOTTOM", 0, -12)
      assert.same({ 420 - 2 * 14 - 28, 22 + 4 + area.Line:GetStringHeight() }, { area:GetSize() })
      assert.equals(36, area:GetHeight()) -- one line of "x"
      only(area.Button, area, "TOP")
      only(area.Line, area.Button, "TOP", "BOTTOM", 0, -4)
      assert.equals(280, area.Line:GetWidth())
      assert.equals(3, area.Line:GetMaxLines())
      -- the empty state is centred in the inset (DESIGN.md Empty list): no SetJustifyH, so the
      -- client's default CENTER stands
      for _, fs in ipairs({ e.Title, e.Text, area.Line }) do
        assert.is_true(fs.justifyH == nil or fs.justifyH == "CENTER", tostring(fs:GetText()))
      end
    end)
  end)

  ---------------------------------------------------------------------------
  describe("RW rows", function()
    it("RW1 lists every note, newest edit first; equal times sort by key", function()
      open()
      assert.same({ "jaina proudmoore", "thrall doomhammer", "rexxar misha", "ysolde" }, keys())
      local notes = four()
      notes["b c"] = note("B C", "neutral", "", DAY)
      notes["a b"] = note("A B", "neutral", "", DAY)
      boot({ notes = notes })
      open()
      assert.same({ "jaina proudmoore", "a b", "b c", "thrall doomhammer", "rexxar misha", "ysolde" }, keys())
    end)

    it("RW2 marks a Forever note without a surname with the muted (no surname)", function()
      open()
      assert.same({ "Jaina Proudmoore", "Thrall Doomhammer", "Rexxar Misha", "Ysolde " .. NO_SURNAME }, names())
    end)

    it("RW3 never marks a Retail note, even one whose key Names cannot read", function()
      boot({ client = "retail", notes = {
        ["ysolde-argentdawn"] = note("Ysolde", "neutral", "", 0),
        ["two words-realm"] = note("Two Words", "neutral", "", DAY),
      } })
      assert.is_nil((ns.Names.Key("two words-realm")))
      open()
      assert.same({ "Ysolde", "Two Words" }, names())
    end)

    it("RW4 shows the name escaped, in GameFontHighlight and the class colour (white when unknown)", function()
      local notes = four()
      notes["bad name"] = note("Bad|cffff0000Name", "neutral", "", DAY, "NOPE")
      boot({ notes = notes })
      open()
      local r = rows()
      assert.equals("Bad||cffff0000Name", r[2].Name:GetText())
      assert.same({ 255, 255, 255 }, textColor(r[2].Name))
      assert.equals("GameFontHighlight", r[3].Name:GetFontObject())
      assert.same(token("class-shaman"), textColor(r[3].Name))
      assert.same(token("class-mage"), textColor(r[1].Name))
    end)

    it("RW5 previews one line cut with an ellipsis, escaped after the cut, in Preview Ink", function()
      boot({ notes = {
        ["a b"] = note("A B", "neutral", "line one\nline two", 0),
        ["c d"] = note("C D", "neutral", string.rep("x", 80), DAY),
        ["e f"] = note("E F", "neutral", "|Hitem:1|h[x]|h", 2 * DAY),
      } })
      open()
      local r = rows()
      assert.equals("line one\226\128\166", r[1].Preview:GetText())
      assert.equals(string.rep("x", 59) .. "\226\128\166", r[2].Preview:GetText())
      assert.equals("||Hitem:1||h[x]||h", r[3].Preview:GetText())
      assert.equals("GameFontHighlightSmall", r[1].Preview:GetFontObject())
      assert.same(token("preview-ink"), textColor(r[1].Preview))
    end)

    it("RW6 dates each row by its last edit in the compact form, Warm Muted; an unknown time shows nothing", function()
      local notes = {
        ["a b"] = note("A B", "neutral", "", 0),
        ["c d"] = note("C D", "neutral", "", 3 * DAY),
        ["e f"] = note("E F", "neutral", "", 8 * DAY),
        ["g h"] = note("G H", "neutral", "", 30 * DAY),
        ["i j"] = note("I J", "neutral", "", 50 * DAY),
      }
      notes["c d"].created = NOW - 20 * DAY -- created 20 days ago, edited 3 days ago
      notes["i j"].updated = 0 -- a repaired note
      boot({ notes = notes })
      open()
      local dates = {}
      for _, r in ipairs(rows()) do dates[#dates + 1] = r.Date:GetText() end
      assert.same({ "today", "3d ago", "1w ago", "30 Oct", "" }, dates)
      assert.equals("GameFontDisableSmall", rows()[1].Date:GetFontObject())
      assert.same(token("muted-warm"), textColor(rows()[1].Date))
    end)

    it("RW7 lays a row out per DESIGN: the status icon 16x16 at (10, -6), name at x 34, preview at y 21", function()
      open()
      local r = rows()[1]
      assert.same({ "TOPLEFT", r, "TOPLEFT", 34, -4 }, point(r.Name, "TOPLEFT"))
      assert.same({ "RIGHT", r.Date, "LEFT", -6, 0 }, point(r.Name, "RIGHT"))
      assert.same({ "TOPLEFT", r, "TOPLEFT", 34, -21 }, point(r.Preview, "TOPLEFT"))
      -- Both edges of the preview hang from the row's top: a RIGHT point is the row's vertical
      -- centre (-19), above the preview's top (-21), and would give the line a negative height.
      assert.same({ "TOPRIGHT", r, "TOPRIGHT", -12, -21 }, point(r.Preview, "TOPRIGHT"))
      assert.is_nil(point(r.Preview, "RIGHT"))
      assert.equals(2, #r.Preview.points)
      -- one line each (DESIGN.md Rows: a one-line preview, the date right-aligned): a long name or
      -- preview would wrap onto the next line in the client unless wrapping is off
      assert.is_false(r.Name.wordWrap)
      assert.is_false(r.Preview.wordWrap)
      assert.equals("LEFT", r.Name.justifyH)
      assert.equals("LEFT", r.Preview.justifyH)
      assert.equals("RIGHT", r.Date.justifyH)
      assert.same({ { "TOPRIGHT", r, "TOPRIGHT", -12, -6 } }, r.Date.points)
      assert.equals(2, #r.Name.points)
      local icon = rows()[1].Icon
      assert.same({ 16, 16 }, { icon:GetSize() })
      assert.same({ "TOPLEFT", rows()[1], "TOPLEFT", 10, -6 }, icon.points[1])
      assert.equals(MEDIA .. "Negative", icon:GetTexture())
      assert.equals(MEDIA .. "Positive", rows()[2].Icon:GetTexture())
    end)

    it("RW8 opens the clicked row's note in the note window, also during a PvP match", function()
      open()
      fake.click(rows()[2])
      assert.equals("Thrall Doomhammer", env.PlayerCodexNoteWindow.Name:GetText())
      ns.NoteWindow.Close()
      lock()
      fake.click(rows()[3])
      assert.equals("Rexxar Misha", env.PlayerCodexNoteWindow.Name:GetText())
    end)
  end)

  ---------------------------------------------------------------------------
  -- LW-style / LW-tips: markers in the chosen style (TASK-025; MARK-020, MARK-022, LIST-015)
  describe("MK markers (MARK-020/022, LIST-015)", function()
    local function x(w) return (fake.rect(w)) end
    local function rowOf(key)
      for _, r in ipairs(rows()) do if r.key == key then return r end end
    end

    it("LW-style icon only: the 0.1 row, no word", function()
      open()
      local r = rowOf("jaina proudmoore")
      assert.is_true(r.Icon:IsShown())
      assert.is_false(r.Word:IsShown())
      assert.near(x(r) + 34, x(r.Name), 1e-9)
      assert.near(x(r) + 34, x(r.Preview), 1e-9)
    end)

    it("LW-style word only: the word where the icon was, the name after it, the preview under the word", function()
      style.set(ns, false, true)
      open()
      local r = rowOf("jaina proudmoore")
      assert.is_false(r.Icon:IsShown())
      assert.is_true(r.Word:IsShown())
      assert.equals("Bad", r.Word:GetText())
      assert.equals("GameFontNormalSmall", r.Word:GetFontObject())
      assert.same(style.BYTES.negative, textColor(r.Word))
      assert.near(x(r) + 10, x(r.Word), 1e-9)
      assert.near(x(r.Word), x(r.Preview), 1e-9) -- one left edge
      assert.near(select(3, fake.rect(r.Word)) + 4, x(r.Name), 1e-9)
      assert.equals("Jaina Proudmoore", r.Name:GetText()) -- the name text itself is unchanged
    end)

    it("LW-style both: the icon, then the word at x 34, then the name; the preview at 34", function()
      style.set(ns, true, true)
      open()
      local r = rowOf("thrall doomhammer")
      assert.is_true(r.Icon:IsShown() and r.Word:IsShown())
      assert.equals("Good", r.Word:GetText())
      assert.same(style.BYTES.positive, textColor(r.Word))
      assert.near(x(r) + 34, x(r.Word), 1e-9)
      assert.near(x(r) + 34, x(r.Preview), 1e-9)
      assert.near(select(3, fake.rect(r.Word)) + 4, x(r.Name), 1e-9)
      assert.is_true(select(3, fake.rect(r.Icon)) < x(r.Word))
    end)

    it("LW-style a custom word shows escaped", function()
      style.set(ns, false, true)
      style.custom(ns, { negative = "|cffNinja" })
      open()
      assert.equals("||cffNinja", rowOf("jaina proudmoore").Word:GetText())
    end)

    it("LW-style a marker setting redraws the open rows on the next frame; another setting does not", function()
      open()
      local t = timers()
      ns.Store.SetSetting("chatIcons", false)
      ns.Store.SetSetting("tooltipNotes", false)
      ns.Store.SetSetting("lfgNotes", false)
      assert.equals(t, timers()) -- no other setting redraws the rows
      style.set(ns, false, true) -- three marker writes, one pass
      assert.equals(t + 1, timers())
      assert.is_false(rowOf("jaina proudmoore").Word:IsShown()) -- not before the pass
      fake.flush()
      local r = rowOf("jaina proudmoore")
      assert.is_true(r.Word:IsShown())
      assert.is_false(r.Icon:IsShown())
      style.custom(ns, { negative = "Ninja" })
      fake.flush()
      assert.equals("Ninja", rowOf("jaina proudmoore").Word:GetText())
      local all = ui.spy(ns.Store, "All")
      ns.Store.SetSetting("markerWords", { negative = "Ronin" }) -- the words alone schedule a pass too
      assert.equals(t + 3, timers())
      fake.flush()
      assert.equals("Ronin", rowOf("jaina proudmoore").Word:GetText())
      assert.equals(0, all.n) -- a marker setting redraws; it does not rebuild the snapshot
      style.set(ns, true, false)
      fake.flush()
      r = rowOf("jaina proudmoore")
      assert.is_false(r.Word:IsShown())
      assert.is_true(r.Icon:IsShown())
      assert.near(x(r) + 34, x(r.Name), 1e-9) -- a reused row goes back to the 0.1 layout
    end)

    it("LW-style each marker setting alone redraws the open rows (the icon choice, the word source)", function()
      open()
      style.set(ns, true, true) -- icon and word
      fake.flush()
      local r = rowOf("jaina proudmoore")
      assert.is_true(r.Icon:IsShown())
      assert.equals("Bad", r.Word:GetText())
      local t = timers()
      ns.Store.SetSetting("markerShowIcon", false) -- the one key
      assert.equals(t + 1, timers())
      fake.flush()
      assert.is_false(rowOf("jaina proudmoore").Icon:IsShown())
      assert.is_true(rowOf("jaina proudmoore").Word:IsShown())
      ns.Store.SetSetting("markerShowIcon", true)
      style.custom(ns, { negative = "Ninja" })
      fake.flush()
      assert.equals("Ninja", rowOf("jaina proudmoore").Word:GetText())
      t = timers()
      ns.Store.SetSetting("markerWordSource", "default") -- the one key
      assert.equals(t + 1, timers())
      fake.flush()
      assert.equals("Bad", rowOf("jaina proudmoore").Word:GetText())
    end)

    it("LW-style a hidden window does no work for a marker setting; opening it shows the new look", function()
      open()
      ns.ListWindow.Close()
      local t = timers()
      style.set(ns, false, true)
      assert.equals(t, timers())
      open()
      assert.is_true(rowOf("jaina proudmoore").Word:IsShown())
    end)

    it("LW-tips the toggles keep their icons and their tooltips name Marker.Word", function()
      style.set(ns, true, true)
      open()
      for status, word in pairs({ positive = "Good", neutral = "Neutral", negative = "Bad" }) do
        local b = toggle(status)
        assert.equals(MEDIA .. status:sub(1, 1):upper() .. status:sub(2), b.Icon:GetTexture())
        fake.hover(b)
        assert.equals(word, tipText())
      end
      style.custom(ns, { negative = "|cffNinja" })
      fake.hover(nil)
      fake.hover(toggle("negative"))
      assert.equals("||cffNinja", tipText())
    end)

    it("LW-tips a tooltip up when the words change is relabelled at once; no tooltip, none shown", function()
      open()
      fake.hover(toggle("positive"))
      assert.equals("Positive", tipText())
      style.set(ns, false, true)
      assert.equals("Good", tipText())
      assert.is_true(rawequal(toggle("positive"), fake.tooltip.owner))
      ns.Store.SetSetting("chatIcons", false)
      assert.equals("Good", tipText())
      fake.hover(nil)
      assert.is_false(fake.tooltip.shown)
      style.custom(ns, { positive = "Hero" })
      assert.is_false(fake.tooltip.shown)
    end)

    it("LW-tips the toggles keep their Checked-Plate look in every mode", function()
      for _, mode in ipairs(style.MODES) do
        boot()
        style.set(ns, mode[2], mode[3])
        open()
        fake.click(toggle("neutral"))
        local b = toggle("neutral")
        assert.equals(1, b.Icon:GetDesaturation(), mode[1])
        assert.same({ 0.55, 0.55, 0.55 }, { b.Icon:GetVertexColor() }, mode[1])
        assert.equals(0, toggle("positive").Icon:GetDesaturation(), mode[1])
      end
    end)
  end)

  describe("SR search", function()
    it("SR1 'rend' and 'REND' leave only the note whose comment says Rend, after one pass", function()
      open()
      typeSearch("rend")
      assert.equals(4, #rows()) -- the next frame filters
      fake.flush()
      assert.same({ "thrall doomhammer" }, keys())
      typeSearch("REND")
      fake.flush()
      assert.same({ "thrall doomhammer" }, keys())
    end)

    it("SR2 matches a name", function()
      open()
      typeSearch("proud")
      fake.flush()
      assert.same({ "jaina proudmoore" }, keys())
    end)

    it("SR3 trims the search text and folds Latin-1 letters", function()
      local notes = four()
      notes["élodie brume"] = note("Élodie Brume", "neutral", "", DAY)
      boot({ notes = notes })
      open()
      typeSearch("  rend  ")
      fake.flush()
      assert.same({ "thrall doomhammer" }, keys())
      typeSearch("élodie")
      fake.flush()
      assert.same({ "élodie brume" }, keys())
      typeSearch("ÉLODIE")
      fake.flush()
      assert.same({ "élodie brume" }, keys())
    end)

    it("SR4 finds the text as it is, not as a pattern", function()
      local notes = four()
      notes["a b"] = note("A B", "neutral", "Rend (heroic)", DAY)
      boot({ notes = notes })
      open()
      typeSearch("(h")
      fake.flush()
      assert.same({ "a b" }, keys())
      typeSearch("r.nd")
      fake.flush()
      assert.same({}, keys())
    end)

    it("SR5 the clear button brings every row back after one pass", function()
      open()
      frame().Search:SetFocus()
      typeSearch("rend")
      fake.flush()
      fake.click(frame().Search.clearButton)
      fake.flush()
      assert.equals(4, #rows())
      assert.equals("", frame().Search:GetText())
    end)

    it("SR6 a search text it cannot read filters nothing and is vetted first", function()
      open()
      local s = secret.new("string")
      typeSearch(s)
      fake.flush()
      assert.equals(4, #rows())
      assert.is_true(fake.secretCalls.vetted(s))
      assert.same({}, env.errors)
    end)
  end)

  describe("SC search cache (NFR-009: the fold is C-side string work, no VM budget sees it)", function()
    it("SC1 once the notes were searched, a keystroke or a toggle folds the search text only", function()
      open()
      typeSearch("rend")
      fake.flush()
      local fold = ui.spy(ns.Util, "fold")
      typeSearch("ren")
      fake.flush()
      assert.equals(1, fold.n) -- the needle; every name and comment is folded already
      assert.same({ "thrall doomhammer" }, keys())
      fake.click(toggle("positive"))
      fake.flush()
      assert.equals(2, fold.n)
      assert.same({}, keys())
    end)

    it("SC2 folds no note while nothing is searched, and each note's text once per snapshot", function()
      open()
      local fold = ui.spy(ns.Util, "fold")
      fake.click(toggle("negative"))
      fake.flush()
      assert.equals(0, fold.n)
      assert.equals(3, #rows())
      typeSearch("e")
      fake.flush()
      assert.equals(1 + 2 * 3, fold.n) -- the needle, then name and comment of the three notes shown
      typeSearch("el")
      fake.flush()
      assert.equals(1 + 2 * 3 + 1, fold.n) -- the needle only
      fake.click(toggle("negative"))
      fake.flush()
      assert.equals(1 + 2 * 3 + 1 + 1 + 2, fold.n) -- the needle and the note the toggle brought back
    end)

    it("SC3 a save or a delete refreshes what a search matches: the old text is gone, the new one found", function()
      open()
      typeSearch("rend")
      fake.flush()
      assert.same({ "thrall doomhammer" }, keys())
      ns.Store.Save("thrall doomhammer", { name = "Garrosh Hellscream", status = "positive", comment = "Sells pets" })
      fake.flush()
      assert.same({}, keys()) -- the comment no longer says Rend
      typeSearch("garrosh")
      fake.flush()
      assert.same({ "thrall doomhammer" }, keys())
      typeSearch("thrall")
      fake.flush()
      assert.same({}, keys()) -- nor does the name keep the old text
      typeSearch("pets")
      fake.flush()
      assert.same({ "thrall doomhammer", "rexxar misha" }, keys())
      assert.is_true(ns.Store.Delete("rexxar misha"))
      fake.flush()
      assert.same({ "thrall doomhammer" }, keys())
    end)

    it("SC4 5,000 notes with 1,000-letter Cyrillic comments: a keystroke folds only the search text", function()
      local big = {}
      local comment = string.rep("\208\159\209\128\208\184\208\178\208\181\209\130 ", 100) -- "Привет " x 100
      for i = 1, 5000 do
        big[("player%05d realm"):format(i)] = note(("Player%05d Realm"):format(i), "neutral", comment:sub(1, 1000), i * 60)
      end
      boot({ notes = big })
      open()
      typeSearch("zzz")
      fake.flush()
      local fold = ui.spy(ns.Util, "fold")
      typeSearch("zzzz")
      fake.flush()
      assert.equals(1, fold.n)
      assert.same({}, rows())
    end)
  end)

  ---------------------------------------------------------------------------
  describe("TG toggles (Checked-Plate)", function()
    it("TG1 turning off the negative toggle hides the negative notes; on again brings them back", function()
      open()
      fake.click(toggle("negative"))
      fake.flush()
      assert.same({ "thrall doomhammer", "rexxar misha", "ysolde" }, keys())
      fake.click(toggle("negative"))
      fake.flush()
      assert.equals(4, #rows())
    end)

    it("TG2 each toggle names its status in a tooltip on hover", function()
      open()
      for status, label in pairs({ positive = "Positive", neutral = "Neutral", negative = "Negative" }) do
        fake.hover(toggle(status))
        assert.is_true(fake.tooltip.shown)
        assert.is_true(rawequal(toggle(status), fake.tooltip.owner))
        assert.equals("ANCHOR_RIGHT", fake.tooltip.anchor)
        assert.equals(label, tipText())
      end
      fake.hover(nil)
      assert.is_false(fake.tooltip.shown)
    end)

    it("TG2b leaving a toggle leaves a tooltip that another frame took meanwhile", function()
      open()
      fake.hover(toggle("positive"))
      local other = fake.newFrame("Frame", nil, env.UIParent)
      env.GameTooltip:SetOwner(other, "ANCHOR_LEFT")
      env.GameTooltip:SetText("other")
      env.GameTooltip:Show()
      fake.hover(nil)
      assert.is_true(fake.tooltip.shown)
      assert.equals("other", tipText())
    end)

    it("TG3 on: the gold plate and full colour; off: no plate, desaturated, vertex 0.55", function()
      open()
      local b = toggle("neutral")
      local fill = b.Plate[1]
      local plate = { design.rgba("selected-plate") }
      local outline = { design.rgba("selected-outline") }
      assert.same({ plate[1], plate[2], plate[3] }, bytes(fill.color[1], fill.color[2], fill.color[3]))
      assert.equals(plate[4], fill.color[4])
      for i = 2, 5 do
        local c = b.Plate[i].color
        assert.same({ outline[1], outline[2], outline[3] }, bytes(c[1], c[2], c[3]))
        assert.equals(outline[4], c[4])
      end
      for _, t in ipairs(b.Plate) do assert.is_true(t:IsShown()) end
      assert.same({ 1, 1, 1 }, { b.Icon:GetVertexColor() })
      fake.click(b)
      for _, t in ipairs(b.Plate) do assert.is_false(t:IsShown()) end
      assert.is_true(b.Icon:IsDesaturated())
      assert.same({ 0.55, 0.55, 0.55 }, { b.Icon:GetVertexColor() })
    end)

    it("TG4 all off: no rows and the filter hint, Warm Muted; no import area even with a source", function()
      ns.ListWindow.SetImportSource({ State = function() return true, "x" end, Start = function() end })
      open()
      for _, s in ipairs({ "positive", "neutral", "negative" }) do fake.click(toggle(s)) end
      fake.flush()
      assert.same({}, rows())
      assert.is_true(fake.visible(frame().Hint))
      assert.equals("Turn on a status filter to see notes.", frame().Hint:GetText())
      assert.same(token("muted-warm"), textColor(frame().Hint))
      assert.is_false(fake.visible(importArea()))
    end)
  end)

  ---------------------------------------------------------------------------
  describe("HN no match", function()
    it("HN1 a search with no match shows its hint and no import button", function()
      ns.ListWindow.SetImportSource({ State = function() return true, "x" end, Start = function() end })
      open()
      typeSearch("zzz")
      fake.flush()
      assert.same({}, rows())
      assert.equals("No notes match your search.", frame().Hint:GetText())
      assert.is_true(fake.visible(frame().Hint))
      assert.is_false(fake.visible(importArea()))
      typeSearch("")
      fake.flush()
      assert.is_false(frame().Hint:IsShown())
    end)

    it("HN2 all toggles off wins over a search with no match", function()
      open()
      typeSearch("zzz")
      for _, s in ipairs({ "positive", "neutral", "negative" }) do fake.click(toggle(s)) end
      fake.flush()
      assert.equals("Turn on a status filter to see notes.", frame().Hint:GetText())
    end)
  end)

  ---------------------------------------------------------------------------
  describe("DE hover and delete", function()
    it("DE1 hover lights the row and shows its delete control with a Delete note tooltip", function()
      open()
      local r = rows()[1]
      local d = r.Delete
      assert.equals("UIPanelCloseButton", d.template)
      assert.same({ 16, 16 }, { d:GetSize() })
      assert.same({ "TOPRIGHT", r, "TOPRIGHT", -8, -18 }, d.points[1])
      assert.is_true(ns.Guard.IsWrapped(d:GetScript("OnClick")))
      assert.is_false(r.Wash:IsShown())
      assert.is_false(d:IsShown())
      assert.same({ "TOPRIGHT", r, "TOPRIGHT", -12, -6 }, point(r.Date, "TOPRIGHT"))
      fake.hover(r)
      assert.is_true(r.Wash:IsShown())
      assert.is_true(d:IsShown())
      assert.same({ "TOPRIGHT", r, "TOPRIGHT", -30, -6 }, point(r.Date, "TOPRIGHT"))
      assert.same({ "TOPRIGHT", r, "TOPRIGHT", -30, -21 }, point(r.Preview, "TOPRIGHT"))
      assert.equals(2, #r.Preview.points)
      local wash = r.Wash.color
      assert.same(token("gold"), bytes(wash[1], wash[2], wash[3]))
      assert.equals(0.1, wash[4])
      fake.hover(d) -- the row gets OnLeave while the cursor is still inside it
      assert.is_true(r.Wash:IsShown())
      assert.is_true(d:IsShown())
      assert.is_true(fake.tooltip.shown)
      assert.is_true(rawequal(d, fake.tooltip.owner))
      assert.equals("Delete note", tipText())
      fake.hover(nil)
      assert.is_false(r.Wash:IsShown())
      assert.is_false(d:IsShown())
      assert.is_false(fake.tooltip.shown)
      assert.same({ "TOPRIGHT", r, "TOPRIGHT", -12, -6 }, point(r.Date, "TOPRIGHT"))
      assert.same({ "TOPRIGHT", r, "TOPRIGHT", -12, -21 }, point(r.Preview, "TOPRIGHT"))
    end)

    it("DE1b leaving the row for another row unlights it", function()
      open()
      fake.hover(rows()[1])
      fake.hover(rows()[2])
      assert.is_false(rows()[1].Wash:IsShown())
      assert.is_true(rows()[2].Wash:IsShown())
    end)

    it("DE2 the hidden delete control takes no click", function()
      open()
      fake.click(rows()[1].Delete)
      assert.same({}, fake.shownPopups())
    end)

    it("DE3 asks first (Delete / Cancel, hideOnEscape); Cancel and Esc keep the note", function()
      open()
      fake.hover(rows()[1])
      fake.click(rows()[1].Delete)
      local p = popup()
      assert.equals("Delete your note on Jaina Proudmoore?", p.text)
      assert.equals("Delete", p.button1)
      assert.equals("Cancel", p.button2)
      assert.is_true(p.hideOnEscape)
      assert.is_table(ns.Store.Get("jaina proudmoore"))
      fake.clickPopup(p, 2)
      assert.is_table(ns.Store.Get("jaina proudmoore"))
      fake.click(rows()[1].Delete)
      assert.equals("dialog", fake.escape())
      assert.is_table(ns.Store.Get("jaina proudmoore"))
    end)

    it("DE4 the confirm deletes the key that was clicked, even after the rows moved, and the count follows", function()
      open()
      fake.hover(rows()[2])
      fake.click(rows()[2].Delete) -- Thrall
      local p = popup()
      clock = NOW + 60
      ns.Store.Save("new one", { name = "New One" })
      fake.flush() -- the rows shift down by one
      assert.equals("thrall doomhammer", rows()[3].key)
      fake.clickPopup(p, 1)
      assert.is_nil(ns.Store.Get("thrall doomhammer"))
      assert.is_table(ns.Store.Get("jaina proudmoore"))
      assert.is_table(ns.Store.Get("new one"))
      fake.flush()
      assert.equals("4 notes", frame().Count:GetText())
      assert.same({ "new one", "jaina proudmoore", "rexxar misha", "ysolde" }, keys())
    end)

    it("DE5 the row under a resting cursor stays lit across a pass", function()
      open()
      fake.hover(rows()[2])
      clock = NOW - DAY -- an older save: the rows keep their places
      ns.Store.Save("thrall doomhammer", { comment = "x" })
      fake.flush()
      assert.equals("thrall doomhammer", rows()[2].key)
      assert.is_true(rows()[2].Wash:IsShown())
      assert.is_true(rows()[2].Delete:IsShown())
      assert.is_false(rows()[1].Wash:IsShown())
    end)

    -- The client hands the new row the mouse focus on its next focus update, a frame later (C
    -- side), and only then sends OnEnter; the row is drawn before that. DE5's end state cannot
    -- tell a row lit by its initializer from one lit by that OnEnter (LW32 survived it once the
    -- fake modelled the focus update, TASK-035).
    it("DE6 the row laid out under a resting cursor is lit as it is initialized, before the focus update's OnEnter", function()
      open()
      fake.hover(rows()[2])
      local first = rows()[1].key
      local lit = {}
      box():RegisterCallback("OnInitializedFrame", function(_, row) lit[row.key] = row.Wash:IsShown() end, {})
      clock = NOW - DAY
      ns.Store.Save("thrall doomhammer", { comment = "x" })
      fake.flush()
      assert.equals("thrall doomhammer", rows()[2].key)
      assert.is_true(lit["thrall doomhammer"])
      assert.is_false(lit[first])
    end)
  end)

  ---------------------------------------------------------------------------
  describe("PF 5,000 notes (NFR-009)", function()
    before_each(function() boot({ notes = many(5000) }) end)

    it("PF1 opens within the budget and gives frames to the visible rows only", function()
      local done = budget.within(open, 1.5e6)
      assert.same({}, ns.Guard.Errors()) -- a run-out caught inside Guard.Safe leaves an entry
      assert.is_true(done)
      assert.is_true(#rowFrames() <= 12)
      assert.equals(10, #rows())
      assert.equals("player00001 realm", rows()[1].key)
      assert.equals("player00010 realm", rows()[10].key)
      assert.equals("5,000 notes", frame().Count:GetText())
    end)

    it("PF2 four letters in one frame: one timer, one pass within the budget, no store read, no frame", function()
      open()
      local t, widgets = timers(), #fake.widgets
      local all = ui.spy(ns.Store, "All")
      for _, s in ipairs({ "p", "pl", "pla", "play" }) do typeSearch(s) end
      assert.equals(t + 1, timers())
      assert.equals("player00001 realm", rows()[1].key)
      local done = budget.within(fake.flush, 6e5)
      assert.same({}, ns.Guard.Errors())
      assert.is_true(done)
      assert.equals(0, all.n)
      assert.equals(widgets, #fake.widgets)
      typeSearch("player04999")
      fake.flush()
      assert.same({ "player04999 realm" }, keys())
    end)

    it("PF3 scrolling to the end and back creates no frame; the last row is the oldest note", function()
      open()
      local widgets = #fake.widgets
      box():ScrollToEnd()
      assert.is_true(#rowFrames() <= 12)
      assert.equals("player05000 realm", rows()[#rows()].key)
      box():SetScrollPercentage(0.5)
      assert.is_true(#rowFrames() <= 12)
      assert.equals(widgets, #fake.widgets)
    end)

    it("PF4 50 saves in one frame with a search typed: one timer, one store read, within the budget", function()
      open()
      typeSearch("rend")
      fake.flush()
      local t = timers()
      local all = ui.spy(ns.Store, "All")
      for i = 1, 50 do ns.Store.Save(("rend%02d realm"):format(i), { name = "Rend" .. i }) end
      assert.equals(t + 1, timers())
      local done = budget.within(fake.flush, 1.8e6)
      assert.same({}, ns.Guard.Errors())
      assert.is_true(done)
      assert.equals(1, all.n)
      assert.equals(10, #rows())
      assert.equals("5,050 notes", frame().Count:GetText())
    end)
  end)

  ---------------------------------------------------------------------------
  describe("RS restriction strip (SAFE-009, Amber Means Caution)", function()
    it("RS1 no restriction: no strip; the rows start at y 60", function()
      open()
      assert.is_false(frame().Strip:IsShown())
      local inset = frame().Inset
      assert.same({ { "TOPLEFT", frame(), "TOPLEFT", 14, -60 } }, inset.points)
      assert.same({ 392, 368 }, { inset:GetSize() })
      assert.same({ 378, 368 }, { box():GetSize() })
    end)

    it("RS2 a PvP match: the amber strip at y 60 names it and the rows move down", function()
      open()
      lock(T.PvPMatch)
      local strip = frame().Strip
      assert.is_true(strip:IsShown())
      assert.equals(20, strip:GetHeight())
      assert.same({ "TOPLEFT", frame(), "TOPLEFT", 14, -60 }, point(strip, "TOPLEFT"))
      assert.same({ "TOPRIGHT", frame(), "TOPRIGHT", -14, -60 }, point(strip, "TOPRIGHT"))
      assert.equals("Chat ratings paused: PvP match. Back when it ends.", strip.Text:GetText())
      assert.same(token("status-neutral-text"), textColor(strip.Text))
      local tint = strip:GetRegions()
      assert.same(token("status-neutral"), bytes(tint.color[1], tint.color[2], tint.color[3]))
      assert.is_true(tint.color[4] < 0.2)
      local regions = { strip:GetRegions() }
      for i = 2, 5 do
        assert.same(token("status-neutral"), bytes(regions[i].color[1], regions[i].color[2], regions[i].color[3]))
        assert.equals(0.28, regions[i].color[4])
      end
      assert.equals(2, #strip.Pause)
      for _, bar in ipairs(strip.Pause) do
        assert.same(token("status-neutral-text"), bytes(bar.color[1], bar.color[2], bar.color[3]))
        assert.same({ 3, 8 }, { bar:GetSize() })
      end
      assert.same({ "TOPLEFT", frame(), "TOPLEFT", 14, -86 }, frame().Inset.points[1])
      assert.equals(342, frame().Inset:GetHeight())
      assert.equals(342, box():GetHeight())
    end)

    it("RS3 a lock that names nothing shows the generic paused copy", function()
      open()
      fake.restrictions[T.Encounter] = function() error("x", 0) end
      fake.fire("PLAYER_ENTERING_WORLD")
      fake.flush()
      assert.is_true(ns.Guard.IsChatLocked())
      assert.same({}, ns.Guard.ActiveRestrictions())
      assert.equals(PAUSED, frame().Strip.Text:GetText())
      boot()
      fake.fire("ADDON_RESTRICTION_STATE_CHANGED", T.PvPMatch, State.Activating) -- provisional, no re-check yet
      open()
      assert.is_true(frame().Strip:IsShown())
      assert.equals(PAUSED, frame().Strip.Text:GetText())
    end)

    it("RS4 the strip goes and the rows move up when the restriction ends, without reopening", function()
      open()
      lock()
      unlock()
      assert.is_false(frame().Strip:IsShown())
      assert.same({ "TOPLEFT", frame(), "TOPLEFT", 14, -60 }, frame().Inset.points[1])
      assert.equals(368, frame().Inset:GetHeight())
    end)

    it("RS5 names the first restriction in Guard's order", function()
      open()
      lock(T.Map)
      lock(T.PvPMatch)
      assert.equals("Chat ratings paused: PvP match. Back when it ends.", frame().Strip.Text:GetText())
      unlock(T.Map)
      unlock(T.PvPMatch)
      lock(T.Encounter)
      assert.equals("Chat ratings paused: boss encounter. Back when it ends.", frame().Strip.Text:GetText())
    end)

    it("RS6 on the empty state the strip sits at y 60, under Add note…, and the inset under it", function()
      boot({ notes = {} })
      open()
      lock()
      assert.same({ "TOPLEFT", frame(), "TOPLEFT", 14, -60 }, point(frame().Strip, "TOPLEFT"))
      assert.same({ "TOPLEFT", frame(), "TOPLEFT", 14, -86 }, frame().Inset.points[1])
      assert.equals(316 - 86 - 38, frame().Inset:GetHeight())
    end)
  end)

  ---------------------------------------------------------------------------
  describe("EM empty state", function()
    before_each(function() boot({ notes = {} }) end)

    it("EM1 shows DESIGN's empty state at 420x316: three icons, the heading and the instruction", function()
      open()
      local f = frame()
      assert.same({ 420, 316 }, { f:GetSize() })
      assert.is_false(fake.visible(f.Search))
      for _, b in ipairs(f.Toggles) do assert.is_false(fake.visible(b)) end
      assert.is_false(fake.visible(box()))
      assert.is_false(fake.visible(f.Bar))
      local e = f.Empty
      assert.is_true(fake.visible(e))
      for i, status in ipairs({ "Positive", "Neutral", "Negative" }) do
        assert.equals(MEDIA .. status, e.Icons[i]:GetTexture())
        assert.same({ 22, 22 }, { e.Icons[i]:GetSize() })
      end
      assert.equals("Your codex is empty", e.Title:GetText())
      assert.equals("GameFontHighlightMedium", e.Title:GetFontObject())
      assert.equals("Right-click any player, on their portrait or their name in chat, and choose |cffffd100Codex Note|r.",
        e.Text:GetText())
      local sentence = design.text():match('"(Right%-click any player[^"]*)"')
      assert.equals(sentence:gsub("%*%*", ""), (e.Text:GetText():gsub("|cff%x%x%x%x%x%x", ""):gsub("|r", "")))
      assert.same(token("muted-warm"), textColor(e.Text))
      assert.equals("0 notes", f.Count:GetText())
      assert.is_false(fake.visible(importArea()))
      assert.is_false(fake.visible(f.Hint)) -- "No notes match" has no place over the empty state
    end)

    it("EM2 Esc first leaves the focused search box, then closes the window; unfocused, one Esc closes it", function()
      boot()
      open()
      frame().Search:SetFocus()
      assert.equals("editbox", fake.escape())
      assert.is_true(frame():IsShown())
      assert.equals("window", fake.escape())
      assert.is_false(frame():IsShown())
      open()
      assert.equals("window", fake.escape())
      assert.is_false(frame():IsShown())
    end)

    it("EM2b closing the window releases the search box's keyboard focus", function()
      boot()
      open()
      frame().Search:SetFocus()
      fake.click(frame().CloseButton)
      assert.is_false(frame().Search:HasFocus())
    end)

    it("EM3 the first save while the empty window shows switches to the list after one pass", function()
      open()
      ns.Store.Save("a b", { name = "A B" })
      fake.flush()
      assert.same({ 420, 466 }, { frame():GetSize() })
      assert.same({ "a b" }, keys())
      assert.is_false(frame().Empty:IsShown())
      assert.is_true(fake.visible(frame().Search))
    end)

    it("EM4 deleting the last note while the list shows switches to the empty state, with no match hint", function()
      boot({ notes = { ["a b"] = note("A B", "neutral", "x", 0) } })
      open()
      typeSearch("zzz") -- a search that matches nothing must not leave its hint behind either
      fake.flush()
      assert.is_true(fake.visible(frame().Hint))
      assert.is_true(ns.Store.Delete("a b"))
      fake.flush()
      local f = frame()
      assert.same({ 420, 316 }, { f:GetSize() })
      assert.is_true(fake.visible(f.Empty))
      assert.is_false(fake.visible(f.Hint))
      assert.is_false(fake.visible(box()))
      assert.is_false(fake.visible(f.Search))
      assert.equals("0 notes", f.Count:GetText())
    end)
  end)

  ---------------------------------------------------------------------------
  describe("CN count (LIST-009)", function()
    it("CN1 counts every note with Locale.plural, whatever the search", function()
      open()
      local c = frame().Count
      assert.equals("4 notes", c:GetText())
      assert.same({ "BOTTOMLEFT", frame(), "BOTTOMLEFT", 16, 13 }, c.points[1])
      assert.same(token("muted-warm"), textColor(c))
      typeSearch("rend")
      fake.flush()
      assert.equals("4 notes", c:GetText())
      boot({ notes = { ["a b"] = note("A B", "neutral", "", 0) } })
      open()
      assert.equals("1 note", frame().Count:GetText())
      boot()
      ns.Locale._use("deDE")
      ns.Locale.register("deDE", { ["%d notes"] = { one = "%d Notiz", other = "%d Notizen" } })
      open()
      assert.equals("4 Notizen", frame().Count:GetText())
    end)
  end)

  ---------------------------------------------------------------------------
  describe("RF refresh (LIST-013)", function()
    it("RF1 a save while open appears after one pass; a delete goes; changes in two frames both render", function()
      open()
      clock = NOW + 60
      ns.Store.Save("new one", { name = "New One" })
      fake.flush()
      assert.equals("new one", rows()[1].key)
      ns.Store.Delete("new one")
      fake.flush()
      assert.equals("jaina proudmoore", rows()[1].key)
      ns.Store.Save("second one", { name = "Second One" })
      fake.flush()
      assert.equals("second one", rows()[1].key)
      assert.equals("5 notes", frame().Count:GetText())
    end)

    it("RF2 nothing renders before the pass", function()
      open()
      clock = NOW + 60
      ns.Store.Save("new one", { name = "New One" })
      assert.equals("jaina proudmoore", rows()[1].key)
      assert.equals("4 notes", frame().Count:GetText())
    end)

    it("RF3 a setting change schedules nothing", function()
      open()
      local t = timers()
      ns.Store.SetSetting("chatIcons", false)
      assert.equals(t, timers())
    end)

    it("RF4 a hidden window schedules nothing; opening it shows the change", function()
      open()
      ns.ListWindow.Close()
      local t = timers()
      clock = NOW + 60
      ns.Store.Save("new one", { name = "New One" })
      assert.equals(t, timers())
      open()
      assert.equals("new one", rows()[1].key)
    end)

    it("RF4b a pass queued before the window closes does no work", function()
      open()
      ns.Store.Save("new one", { name = "New One" })
      ns.ListWindow.Close()
      local all = ui.spy(ns.Store, "All")
      fake.flush()
      assert.equals(0, all.n)
    end)

    it("RF5 a save keeps the scroll offset; typing or a toggle goes back to the top", function()
      boot({ notes = many(30) })
      open()
      box():ScrollToEnd()
      local at = box():GetDerivedScrollOffset()
      assert.is_true(at > 0)
      clock = NOW - 100 * 60
      ns.Store.Save("older one", { name = "Older One" })
      fake.flush()
      assert.is_true(math.abs(box():GetDerivedScrollOffset() - at) < 1e-6)
      typeSearch("player")
      fake.flush()
      assert.equals(0, box():GetDerivedScrollOffset())
      box():ScrollToEnd()
      fake.click(toggle("positive"))
      fake.flush()
      assert.equals(0, box():GetDerivedScrollOffset())
    end)

    it("RF6 subscribes to the store and Guard once, however often it opens", function()
      local store = ui.spy(ns.Store, "OnChange")
      local guard = ui.spy(ns.Guard, "OnChange")
      open()
      ns.ListWindow.Close()
      open()
      assert.equals(1, store.n)
      assert.equals(1, guard.n)
    end)
  end)

  ---------------------------------------------------------------------------
  describe("OP Options (LIST-014)", function()
    local function settingsCalls()
      local n = 0
      for _, c in ipairs(fake.apiCalls) do
        if tostring(c[1]):match("^Settings%.") then n = n + 1 end
      end
      return n
    end

    it("OP1 opens the addon's settings category", function()
      open()
      local b = frame().Options
      assert.equals("UIPanelButtonTemplate", b.template)
      assert.equals("Options", b:GetText())
      assert.is_true(b:GetWidth() >= 84)
      assert.same({ "BOTTOMRIGHT", frame(), "BOTTOMRIGHT", -12, 9 }, b.points[1])
      fake.click(b)
      assert.is_table(fake.settings.current)
      assert.equals(ns.SettingsPanel.CategoryID(), fake.settings.current:GetID())
    end)

    it("OP2 while locked it is disabled with the paused reason and opens nothing; enabled again after", function()
      open()
      lock()
      local b = frame().Options
      assert.is_false(b:IsEnabled())
      fake.hover(b)
      assert.is_true(fake.tooltip.shown)
      assert.equals(PAUSED, tipText())
      fake.hover(nil)
      assert.is_false(fake.tooltip.shown)
      local before = settingsCalls()
      fake.click(b)
      assert.equals(before, settingsCalls())
      unlock()
      assert.is_true(b:IsEnabled())
      fake.hover(b)
      assert.is_false(fake.tooltip.shown)
    end)

    it("OP3 a provisional lock no pass has shown yet still blocks the click", function()
      open()
      fake.fire("ADDON_RESTRICTION_STATE_CHANGED", T.PvPMatch, State.Activating)
      assert.is_true(frame().Options:IsEnabled())
      local before = settingsCalls()
      fake.click(frame().Options)
      assert.equals(before, settingsCalls())
      assert.is_nil(fake.settings.current)
    end)

    it("OP4 opens nothing when the settings category is not registered", function()
      open()
      ns.SettingsPanel.CategoryID = function() return nil end
      local before = settingsCalls()
      fake.click(frame().Options)
      assert.equals(before, settingsCalls())
    end)
  end)

  ---------------------------------------------------------------------------
  -- TASK-053 (1.3.0): sharing from the list window, and the received lists.
  describe("SH sharing", function()
    local AMBER = token("status-neutral-text")
    local NEWEST = { "jaina proudmoore", "thrall doomhammer", "rexxar misha", "ysolde" }
    local function inParty()
      fake.units.party1 = { name = "Garrosh", second = "Hellscream", player = true }
      fake.group = { kind = "party", units = { "party1" } }
    end
    local function menu() return fake.contextMenus[#fake.contextMenus].root end
    local function elements(root)
      local out = {}
      for _, e in root:EnumerateElementDescriptions() do out[#out + 1] = e end
      return out
    end
    local function texts(root)
      local out = {}
      for _, e in ipairs(elements(root)) do out[#out + 1] = e.text end
      return out
    end

    it("SH-button sits 8 left of Options, enabled while notes show; disabled locked, empty or busy, with reasons", function()
      open()
      local b = frame().Share
      assert.equals("UIPanelButtonTemplate", b.template)
      assert.equals("Share…", b:GetText())
      assert.is_true(b:GetWidth() >= 84)
      assert.same({ "BOTTOMRIGHT", frame().Options, "BOTTOMLEFT", -8, 0 }, b.points[1])
      assert.is_true(b:IsEnabled())
      lock()
      assert.is_false(b:IsEnabled())
      fake.hover(b)
      assert.equals(PAUSED, tipText())
      fake.hover(nil)
      unlock()
      assert.is_true(b:IsEnabled())
      for _, t in ipairs(frame().Toggles) do fake.click(t) end
      fake.flush()
      assert.is_false(b:IsEnabled())
      fake.hover(b)
      assert.equals("No notes to share.", tipText())
      fake.hover(nil)
      for _, t in ipairs(frame().Toggles) do fake.click(t) end
      fake.flush()
      ns.Share.Offer("Garrosh Hellscream", NEWEST)
      fake.advance(0)
      assert.is_false(b:IsEnabled())
      fake.hover(b)
      assert.equals("Offered to Garrosh Hellscream.", tipText())
    end)

    it("SH-menu offers the notes shown to the party or a player; Party waits for a party", function()
      open()
      local offer = ui.spy(ns.Share, "Offer", function() return "abcdef" end)
      fake.click(frame().Share)
      assert.same({ "Share 4 notes with:", "Party", "A player…" }, texts(menu()))
      local party = elements(menu())[2]
      assert.equals("title", elements(menu())[1].kind)
      assert.is_false(party:IsEnabled())
      fake.hoverMenu(party)
      assert.equals("Not in a party.", tipText())
      inParty()
      fake.click(frame().Share)
      party = elements(menu())[2]
      assert.is_true(party:IsEnabled())
      fake.clickMenu(party)
      assert.same({ "party", NEWEST }, { offer.calls[1][1], offer.calls[1][2] })
      fake.click(frame().Share)
      fake.clickMenu(elements(menu())[3])
      local p = popup()
      assert.equals("PLAYERCODEX_SHARE_WHO", p.which)
      assert.equals("Share 4 notes with which player?", p.text)
      fake.typePopup(p, "Garrosh Hellscream")
      fake.clickPopup(p, 1)
      assert.same({ "Garrosh Hellscream", NEWEST }, { offer.calls[2][1], offer.calls[2][2] })
      typeSearch("rend")
      fake.flush()
      fake.click(frame().Share)
      assert.equals("Share 1 note with:", texts(menu())[1])
      fake.clickMenu(elements(menu())[2])
      assert.same({ "thrall doomhammer" }, offer.calls[3][2])
    end)

    it("SH-menu says only the first 500 go when more show", function()
      boot({ notes = many(600) })
      open()
      fake.click(frame().Share)
      assert.same({ "Share 500 notes with:", "Only the first 500 are shared.", "Party", "A player…" }, texts(menu()))
    end)

    it("SH-line the count line shows the share's line in its tone, then the count again", function()
      open()
      inParty()
      fake.click(frame().Share)
      fake.clickMenu(elements(menu())[2])
      fake.advance(0)
      local c = frame().Count
      assert.equals("Offered to your party.", c:GetText())
      assert.same(token("muted-warm"), textColor(c))
      fake.advance(120)
      assert.equals("No answer from your party.", c:GetText())
      assert.same(AMBER, textColor(c))
      fake.advance(10)
      assert.equals("4 notes", c:GetText())
      assert.same(token("muted-warm"), textColor(c))
    end)

    describe("SH-received", function()
      local MIRELLE, GARROSH = "aaaaaa-1795700000", "bbbbbb-1795900000"
      local function received()
        local n = four()
        n["thrall doomhammer"].list, n["thrall doomhammer"].from = MIRELLE, "Mirelle-ArgentDawn"
        n["rexxar misha"].list, n["rexxar misha"].from = MIRELLE, "Mirelle-ArgentDawn"
        n["ysolde"].list, n["ysolde"].from = GARROSH, "Garrosh"
        n["thrall doomhammer"].source, n["rexxar misha"].source, n["ysolde"].source = "shared", "shared", "shared"
        -- a list's day is when its notes came: Mirelle's 3 days ago (26 Nov), Garrosh's today (29 Nov)
        n["thrall doomhammer"].created, n["rexxar misha"].created, n["ysolde"].created = NOW - 3 * DAY, NOW - 3 * DAY, NOW
        return n
      end
      -- 1.5.0 (TASK-058): received notes and their lists live on the Received tab (the last one shown)
      local function openReceived()
        open()
        local tabs = frame().Tabs
        fake.click(tabs[#tabs])
        fake.flush()
      end

      it("shows no row without a received list", function()
        open()
        assert.is_false(frame().Received:IsShown())
        assert.is_false(frame().DeleteReceived:IsShown())
        assert.same({ "TOPLEFT", frame(), "TOPLEFT", 14, -60 }, frame().Inset.points[1])
      end)

      it("lists All notes, then each list newest first; a pick filters; Delete these asks, deletes, and the row goes", function()
        boot({ db = { version = 3, client = "forever", notes = received() } })
        openReceived()
        local dd, del = frame().Received, frame().DeleteReceived
        assert.is_true(dd:IsShown())
        assert.equals("WowStyle1DropdownTemplate", dd.template)
        assert.equals(180, dd:GetWidth())
        assert.equals("Delete these", del:GetText())
        assert.is_false(del:IsEnabled())
        assert.same({ "TOPLEFT", frame(), "TOPLEFT", 14, -100 }, frame().Inset.points[1])
        -- Guild sync off: My notes and Received only, Received chained to My notes (1.5.0)
        assert.is_false(frame().Tabs[2]:IsShown())
        assert.same({ "TOPLEFT", frame().Tabs[1], "TOPRIGHT", 3, 0 }, frame().Tabs[3].points[1])
        assert.equals("3 notes", frame().Count:GetText())
        local root = fake.openDropdown(dd)
        assert.same({ "All notes", "Garrosh, 29 Nov: 1 note", "Mirelle-ArgentDawn, 26 Nov: 2 notes" }, texts(root))
        assert.is_true(elements(root)[1]:IsSelected())
        fake.clickMenu(elements(root)[3])
        fake.flush()
        assert.same({ "thrall doomhammer", "rexxar misha" }, keys())
        assert.is_true(del:IsEnabled())
        fake.click(del)
        local p = popup()
        assert.equals("Delete the 2 notes you received from Mirelle-ArgentDawn on 26 Nov?", p.text)
        fake.clickPopup(p, 1)
        fake.flush()
        assert.is_nil(ns.Store.Get("thrall doomhammer"))
        assert.is_nil(ns.Store.Get("rexxar misha"))
        assert.same({ "ysolde" }, keys()) -- the Received tab: Garrosh's list is left
        assert.is_true(dd:IsShown())
        assert.is_false(del:IsEnabled())
        root = fake.openDropdown(dd)
        assert.same({ "All notes", "Garrosh, 29 Nov: 1 note" }, texts(root))
        fake.clickMenu(elements(root)[2])
        fake.flush()
        fake.click(del)
        fake.clickPopup(popup(), 1)
        fake.flush()
        assert.is_false(dd:IsShown())
        assert.is_false(del:IsShown())
        assert.same({ "jaina proudmoore" }, keys()) -- no received note left: back on My notes, no tabs
        assert.is_false(frame().Tabs[3]:IsShown())
        assert.same({ "TOPLEFT", frame(), "TOPLEFT", 14, -60 }, frame().Inset.points[1])
      end)

      it("goes back to all notes when the chosen list empties another way (its note edited, so yours)", function()
        boot({ db = { version = 3, client = "forever", notes = received() } })
        openReceived()
        local root = fake.openDropdown(frame().Received)
        local picks = {}
        for _, e in root:EnumerateElementDescriptions() do picks[#picks + 1] = e end
        fake.clickMenu(picks[2]) -- Garrosh's list: Ysolde alone
        fake.flush()
        assert.same({ "ysolde" }, keys())
        ns.Store.Save("ysolde", { comment = "Mine now." })
        fake.flush()
        assert.same({ "thrall doomhammer", "rexxar misha" }, keys()) -- Ysolde is yours now: My notes has her
        assert.is_false(frame().DeleteReceived:IsEnabled())
        fake.click(frame().Tabs[1])
        fake.flush()
        assert.same({ "jaina proudmoore", "ysolde" }, keys())
      end)

      -- The owner (2026-12-09): as little memory as it can. Typing in the search box builds no new menu.
      it("builds the received menu again only when the lists change, not per keystroke", function()
        boot({ db = { version = 3, client = "forever", notes = received() } })
        openReceived()
        local gen = ui.spy(frame().Received, "GenerateMenu")
        typeSearch("r")
        fake.flush()
        typeSearch("re")
        fake.flush()
        assert.equals(0, gen.n)
        ns.Store.Save("ysolde", { comment = "Mine now." }) -- Garrosh's list goes
        fake.flush()
        assert.equals(1, gen.n)
      end)

      it("Delete these with All notes chosen does nothing, and Cancel deletes nothing", function()
        boot({ db = { version = 3, client = "forever", notes = received() } })
        openReceived()
        fake.click(frame().DeleteReceived)
        assert.is_nil(popup())
        local root = fake.openDropdown(frame().Received)
        fake.clickMenu(elements(root)[2])
        fake.flush()
        fake.click(frame().DeleteReceived)
        fake.clickPopup(popup(), 2)
        fake.flush()
        assert.is_table(ns.Store.Get("ysolde"))
      end)
    end)
  end)

  ---------------------------------------------------------------------------
  describe("IM the import hook (TASK-015, TASK-040)", function()
    -- A source with one entry (enabled unless listed is false) whose State says enabled, line.
    local function newSource(enabled, line, listed)
      local src = { asked = 0, started = 0, listed = 0, ids = {} }
      function src.List()
        src.listed = src.listed + 1
        return { { id = "x", label = "Character Notes", enabled = listed ~= false } }
      end
      function src.State(id)
        src.asked = src.asked + 1
        src.ids[#src.ids + 1] = id
        return enabled, line
      end
      function src.Start(id)
        src.started = src.started + 1
        src.ids[#src.ids + 1] = id
      end
      return src
    end
    before_each(function() boot({ notes = {} }) end)

    it("IM1 takes one table with List, State and Start, once", function()
      local LW = ns.ListWindow
      assert.is_false(LW.SetImportSource(nil))
      assert.is_false(LW.SetImportSource("x"))
      assert.is_false(LW.SetImportSource({ State = function() end }))
      assert.is_false(LW.SetImportSource({ Start = function() end }))
      assert.is_false(LW.SetImportSource({ State = function() end, Start = function() end }))
      assert.is_false(LW.SetImportSource({ List = function() end, Start = function() end }))
      local first = newSource(true, "first")
      assert.is_true(LW.SetImportSource(first))
      assert.is_false(LW.SetImportSource(newSource(true, "second")))
      open()
      assert.equals("first", importArea().Line:GetText())
    end)

    it("IM2 an importable source shows the button and its line; the click starts it", function()
      local src = newSource(true, "42 notes found in Character Notes")
      open()
      ns.ListWindow.SetImportSource(src)
      fake.flush() -- a source set while the window shows appears on the next pass
      local area = importArea()
      assert.is_true(fake.visible(area))
      assert.equals("Import from Character Notes", area.Button:GetText())
      assert.is_true(area.Button:GetWidth() >= 200)
      assert.is_true(area.Button:IsEnabled())
      assert.equals("42 notes found in Character Notes", area.Line:GetText())
      assert.same(token("muted-warm"), textColor(area.Line))
      fake.click(area.Button)
      assert.equals(1, src.started)
      assert.same({ "x", "x" }, src.ids) -- State and Start of List's first enabled entry
    end)

    it("IM3 a source that says no hides the area", function()
      ns.ListWindow.SetImportSource(newSource(false, "x"))
      open()
      assert.is_false(fake.visible(importArea()))
    end)

    it("IM3b an importable source without a line shows the button over an empty line", function()
      ns.ListWindow.SetImportSource(newSource(true, nil))
      open()
      assert.is_true(fake.visible(importArea()))
      assert.equals("", importArea().Line:GetText())
      boot({ notes = {} })
      ns.ListWindow.SetImportSource(newSource(true, 42))
      open()
      assert.equals("", importArea().Line:GetText())
    end)

    it("IM3c no entry enabled: no button, the \"?\" sentence in Warm Muted, State never asked", function()
      local src = newSource(true, "x", false)
      ns.ListWindow.SetImportSource(src)
      open()
      local area = importArea()
      assert.is_true(fake.visible(area))
      assert.is_false(fake.visible(area.Button))
      assert.equals("To import from other addons, they need to be active in the game during the import.", area.Line:GetText())
      assert.same(token("muted-warm"), textColor(area.Line))
      assert.equals(0, src.asked)
    end)

    it("IM4 while locked: no button, the amber paused line, the source never listed, asked or started", function()
      local src = newSource(true, "x")
      ns.ListWindow.SetImportSource(src)
      lock()
      open()
      local area = importArea()
      assert.is_true(fake.visible(area))
      assert.is_false(fake.visible(area.Button))
      assert.equals(PAUSED, area.Line:GetText())
      assert.same(token("status-neutral-text"), textColor(area.Line))
      assert.same({ 0, 0 }, { src.listed, src.asked })
      unlock()
      assert.is_true(fake.visible(area.Button))
      assert.is_true(area.Button:IsEnabled())
      fake.fire("ADDON_RESTRICTION_STATE_CHANGED", T.PvPMatch, State.Activating) -- provisional
      fake.click(area.Button)
      assert.equals(0, src.started)
    end)

    it("IM5 a failing State is contained and shows no area", function()
      local src = newSource(true, "x")
      ns.ListWindow.SetImportSource(src)
      contained.assert_contained(open, { ns = ns, env = env, fail = { { src, "State" } } })
      assert.is_false(fake.visible(importArea()))
    end)

    it("IM5b a failing List is contained: no button, the \"?\" sentence", function()
      local src = newSource(true, "x")
      ns.ListWindow.SetImportSource(src)
      contained.assert_contained(open, { ns = ns, env = env, fail = { { src, "List" } } })
      assert.is_false(fake.visible(importArea().Button))
      assert.equals(0, src.asked)
    end)
  end)

  ---------------------------------------------------------------------------
  describe("SL slash (LIST-001)", function()
    it("SL1 /playercodex opens the list with the whole addon loaded; again raises it, never toggles", function()
      boot({ files = ui.FILES })
      fake.slashCommand("/playercodex")
      assert.is_true(frame():IsShown())
      local raised = frame().raised
      fake.slashCommand("/playercodex")
      assert.is_true(frame():IsShown())
      assert.is_true(frame().raised > raised)
      assert.same({}, fake.out)
    end)

    it("SL2 opens during a PvP match", function()
      boot({ files = ui.FILES })
      lock()
      fake.slashCommand("/playercodex")
      assert.is_true(frame():IsShown())
      assert.equals(4, #rows())
    end)

    it("SL3 the help lists the open-your-codex line", function()
      boot({ client = "retail", files = ui.FILES, notes = {} })
      fake.slashCommand("/playercodex Thrall Doomhammer")
      local listed = false
      for _, line in ipairs(fake.out) do listed = listed or line == "  /playercodex: open your codex" end
      assert.is_true(listed)
    end)
  end)

  ---------------------------------------------------------------------------
  describe("PO position", function()
    it("PO1 opens left of the centre, so the note window opens beside it", function()
      open()
      assert.same({ { "RIGHT", env.UIParent, "CENTER", -180, 0 } }, frame().points)
    end)

    it("PO2 keeps the dragged position for the next session", function()
      open()
      fake.drag(frame(), 30, -20)
      local saved = env.PlayerCodexDB.settings.windows.ListWindow
      assert.same({ point = "RIGHT", relativePoint = "CENTER", x = -150, y = -20 }, saved)
      boot({ db = env.PlayerCodexDB })
      open()
      assert.same({ { "RIGHT", env.UIParent, "CENTER", -150, -20 } }, frame().points)
    end)

    it("PO3 ignores a saved position that is not one", function()
      for _, bad in ipairs({
        { point = "NOPE", relativePoint = "CENTER", x = 1, y = 1 },
        { point = "LEFT", relativePoint = "NOPE", x = 1, y = 1 },
        { point = "LEFT", relativePoint = "CENTER", x = "1", y = 1 },
        { point = "LEFT", relativePoint = "CENTER", x = math.huge, y = 1 },
        { point = "LEFT", relativePoint = "CENTER", x = 1, y = 0 / 0 },
        "LEFT",
      }) do
        boot({ db = { version = 1, client = "forever", notes = four(), settings = { windows = { ListWindow = bad } } } })
        open()
        assert.same({ { "RIGHT", env.UIParent, "CENTER", -180, 0 } }, frame().points)
      end
    end)

    it("PO4 with no windows setting to keep it in, a drag still moves the window and records no error", function()
      open()
      ns.Store.Setting = function() return nil end
      fake.drag(frame(), 30, -20)
      assert.same({ { "RIGHT", env.UIParent, "CENTER", -150, -20 } }, frame().points)
      assert.same({}, ns.Guard.Errors())
    end)
  end)

  ---------------------------------------------------------------------------
  describe("SF safety (SAFE-009, NOTE-015)", function()
    it("SF1 during a PvP match: open, search, toggle, open a note and delete all work", function()
      lock()
      open()
      typeSearch("o")
      fake.flush()
      fake.click(toggle("negative"))
      fake.flush()
      assert.same({ "thrall doomhammer", "ysolde" }, keys()) -- Jaina is negative; Rexxar has no "o"
      fake.click(rows()[1])
      assert.equals("Thrall Doomhammer", env.PlayerCodexNoteWindow.Name:GetText())
      ns.NoteWindow.Close()
      fake.hover(rows()[1])
      fake.click(rows()[1].Delete)
      fake.clickPopup(popup(), 1)
      fake.flush()
      assert.is_nil(ns.Store.Get("thrall doomhammer"))
      assert.same({ "ysolde" }, keys())
      assert.same({}, env.errors)
    end)

    it("SF2 the close button closes the window in combat", function()
      open()
      fake.combat(true)
      fake.click(frame().CloseButton)
      assert.is_false(frame():IsShown())
      assert.equals(0, fake.blocked)
    end)
  end)

  ---------------------------------------------------------------------------
  describe("CT containment (DR-005)", function()
    it("CT1 a failing row click", function()
      open()
      contained.assert_contained(function() fake.click(rows()[1]) end,
        { ns = ns, env = env, fail = { { ns.NoteWindow, "Open" } } })
    end)

    it("CT2 a failing search pass, and the next pass works", function()
      open()
      typeSearch("rend")
      contained.assert_contained(fake.flush, { ns = ns, env = env, fail = { { ns.Util, "fold" } } })
      typeSearch("ninja")
      fake.flush()
      assert.same({ "jaina proudmoore" }, keys())
    end)

    it("CT3 a failing delete confirm", function()
      open()
      fake.hover(rows()[1])
      fake.click(rows()[1].Delete)
      local p = popup()
      contained.assert_contained(function() fake.clickPopup(p, 1) end,
        { ns = ns, env = env, fail = { { ns.Store, "Delete" } } })
    end)

    it("CT4 a failing row initializer leaves the window shown and the other rows filled", function()
      boot({ notes = { ["a b"] = note("A B", "neutral", "x", 0) } })
      contained.assert_contained(open, { ns = ns, env = env, fail = { { ns.Format, "Truncate" } } })
      assert.is_true(frame():IsShown())
      boot()
      local truncate = ns.Format.Truncate
      ns.Format.Truncate = function(text, ...)
        if text == "Ninja-looted" then error(contained.MARKER, 0) end
        return truncate(text, ...)
      end
      open()
      local errors = ns.Guard.Errors()
      assert.equals(1, #errors)
      guard_ring.acknowledge(errors[1])
      assert.same({}, env.errors)
      assert.is_true(frame():IsShown())
      assert.equals("Helped at Rend's door", rows()[2].Preview:GetText())
      assert.equals("Portals in Ironforge", rows()[4].Preview:GetText())
    end)

    it("CT5 a failing timer does not stop the next change from scheduling its pass", function()
      open()
      contained.assert_contained(function() typeSearch("rend") end,
        { ns = ns, env = env, fail = { { env.C_Timer, "After" } } })
      local t = timers()
      typeSearch("ninja")
      assert.equals(t + 1, timers())
      fake.flush()
      assert.same({ "jaina proudmoore" }, keys())
    end)
  end)

  ---------------------------------------------------------------------------
  -- 1.4.0 (TASK-057): Add note… opens the note window for a typed name.
  describe("AB Add note…", function()
    it("AB-click opens a new note by name, with notes or without, and while Blizzard restricts addons", function()
      for _, notes in ipairs({ four(), {} }) do
        boot({ notes = notes })
        open()
        local b = frame().AddNote
        assert.equals("UIPanelButtonTemplate", b.template)
        assert.equals("Add note…", b:GetText())
        assert.is_true(fake.visible(b))
        fake.click(b)
        assert.is_true(ns.NoteWindow.IsNew())
        ns.NoteWindow.Close()
        lock()
        assert.is_true(fake.visible(b))
        assert.is_true(b:IsEnabled())
        fake.click(b)
        assert.is_true(ns.NoteWindow.IsNew())
      end
    end)

    it("AB-layout sits 8 before the first standing filter and 8 after the search box, which narrows to fit", function()
      boot()
      open()
      local f = frame()
      local b = f.AddNote
      assert.same({ "TOPRIGHT", f, "TOPRIGHT", -102, -30 }, point(b, "TOPRIGHT"))
      assert.near(math.max(84, b:GetTextWidth() + 40), b:GetWidth(), 1e-9) -- FitToText, at least 84
      -- the search box: 67 + its width + 8 = the button's left edge
      assert.equals(420 - 102 - b:GetWidth() - 8 - 67, f.Search:GetWidth())
      assert.equals(-14 - 2 * 28, select(4, f.Toggles[1]:GetPoint()))
    end)

    it("AB-cap stops an overlong translation at 133, leaving the search box 110", function()
      local files = {} -- without the translation files: the strings below are deDE's (a pseudo-locale, TASK-020)
      for _, f in ipairs(FILES) do
        if not f:match("^Locales/%a%a%u%u%.lua$") then files[#files + 1] = f end
      end
      ns, env, fake = ui.load({ files = files, db = { version = 1, client = "forever", notes = four() }, locale = "deDE",
        strings = { ["Add note…"] = ("Eine neue Notiz "):rep(3) } })
      ns.ListWindow.Open()
      assert.equals(133, frame().AddNote:GetWidth())
      assert.equals(110, frame().Search:GetWidth())
    end)
  end)

  ---------------------------------------------------------------------------
  -- 1.5.0 (TASK-058; guild-sync design "Guild notes on your side", the owner's tabs): My notes and Guild notes.
  describe("LG guild notes", function()
    local book
    local function entry(key, name, status, counter, comment)
      return { key = key, name = name, status = status, comment = comment or "", counter = counter,
        edited = NOW - counter * DAY }
    end
    -- The full TOC, Guild sync reported on, and a real GuildBook holding Mirela's and Ivan's notes.
    local function guild(opts)
      opts = opts or {}
      boot({ files = false, notes = opts.notes })
      book = ns.GuildBook.New({ guilds = {}, history = {}, ignored = { members = {}, ids = {}, changes = {} } }, {
        now = function() return clock end, selfId = function() return nil end, isSelf = function() return false end,
        key = ns.Names.Key })
      book:Select("G")
      local function apply(author, name, notes)
        book:Apply("G", { author = author, name = name, lane = "open", from = 0, to = 99, notes = notes, gone = {} },
          name:lower())
      end
      apply("abcdefgh", "Mirela", { entry("ninja boy", "Ninja Boy", "negative", 3, "ninja na Onyxiji"),
        entry("good guy", "Good Guy", "positive", 1, "great tank") })
      apply("qwertyui", "Ivan", { entry("ninja boy", "Ninja Boy", "negative", 2, "rude") })
      ui.spy(ns.GuildSync, "Enabled", function() return opts.off ~= true end)
      ui.spy(ns.GuildSync, "Book", function() return book end)
      ns.Rating.SetGuild(book)
    end
    local function tab(i) return frame().Tabs[i] end
    local function guildTab()
      open()
      fake.click(tab(2))
      fake.flush()
    end

    it("LG-off: with Guild sync off there are no tabs and the list is the player's notes", function()
      guild({ off = true })
      open()
      for _, t in ipairs(frame().Tabs or {}) do assert.is_false(t:IsShown()) end
      assert.equals(4, #keys())
    end)

    it("LG-tabs: My notes (chosen) and Guild notes hang under the window, Blizzard's tabs", function()
      guild()
      open()
      assert.equals(3, #frame().Tabs)
      assert.equals("PanelTabButtonTemplate", tab(1).template)
      assert.equals("My notes", tab(1):GetText())
      assert.equals("Guild notes", tab(2):GetText())
      assert.equals("Received", tab(3):GetText())
      assert.is_true(tab(1):IsShown() and tab(2):IsShown())
      assert.is_false(tab(3):IsShown()) -- no received note
      assert.same({ "TOPLEFT", tab(1), "TOPRIGHT", 3, 0 }, tab(2).points[1])
      assert.equals(1, frame().selectedTab)
      assert.is_false(tab(1):IsEnabled())
      assert.same({ "TOPLEFT", frame(), "BOTTOMLEFT", 11, 2 }, tab(1).points[1])
      assert.equals(4, #keys())
    end)

    it("LG-rows: Guild notes lists the players the guild noted, newest first, with author and age and the newest comment", function()
      guild()
      guildTab()
      assert.same({ "good guy", "ninja boy" }, keys())
      local row = rows()[2]
      assert.equals("Ninja Boy", row.Name:GetText())
      assert.equals("Ivan, 2d ago", row.Date:GetText())
      assert.equals("rude", row.Preview:GetText())
      assert.equals(2, frame().selectedTab)
      assert.equals("2 from your guild", frame().Count:GetText())
      assert.is_false(frame().Share:IsShown())
      assert.is_true(frame().AddNote:IsShown())
      fake.hover(row)
      assert.is_false(row.Delete:IsShown())
    end)

    it("LG-filter: the status toggles and the search narrow the guild's rows too", function()
      guild()
      guildTab()
      fake.click(toggle("negative"))
      fake.flush()
      assert.same({ "good guy" }, keys())
      fake.click(toggle("negative"))
      typeSearch("ninja")
      fake.flush()
      assert.same({ "ninja boy" }, keys())
    end)

    it("LG-click: a guild row opens its history; a row of My notes the note window", function()
      guild()
      local history = { n = 0 }
      ns.HistoryWindow = ns.HistoryWindow or { Open = function() end }
      ui.spy(ns.HistoryWindow, "Open", function(key) history.n, history.key = history.n + 1, key end)
      guildTab()
      fake.click(rows()[1])
      assert.equals(1, history.n)
      assert.equals("good guy", history.key)
      fake.click(tab(1))
      fake.flush()
      fake.click(rows()[1])
      assert.is_true(ns.NoteWindow.IsShown())
    end)

    it("LG-back: My notes again shows the player's notes and Share…", function()
      guild()
      guildTab()
      fake.click(tab(1))
      fake.flush()
      assert.equals(4, #keys())
      assert.is_true(frame().Share:IsShown())
      assert.equals("4 notes", frame().Count:GetText())
    end)

    it("LG-share: Share… offers Your guild and Stop sharing with your guild; each asks, then marks the notes shown", function()
      guild()
      open()
      typeSearch("o")
      fake.flush()
      local shown = keys()
      fake.click(frame().Share)
      local root = fake.contextMenus[#fake.contextMenus].root
      local items = {}
      for _, e in root:EnumerateElementDescriptions() do items[#items + 1] = e end
      local mine, stop
      for _, e in ipairs(items) do
        if e.text == "Your guild" then mine = e end
        if e.text == "Stop sharing with your guild" then stop = e end
      end
      fake.clickMenu(mine)
      local p = popup()
      assert.equals(("Share the %d notes shown with your guild?"):format(#shown), p.text1)
      fake.clickPopup(p, 1)
      for _, k in ipairs(shown) do assert.is_true(ns.Store.Get(k).shared, k) end
      fake.click(frame().Share)
      root = fake.contextMenus[#fake.contextMenus].root
      for _, e in root:EnumerateElementDescriptions() do if e.text == "Stop sharing with your guild" then stop = e end end
      fake.clickMenu(stop)
      p = popup()
      assert.equals(("Stop sharing the %d notes shown with your guild?"):format(#shown), p.text1)
      fake.clickPopup(p, 2)
      assert.is_true(ns.Store.Get(shown[1]).shared)
      fake.click(frame().Share)
      root = fake.contextMenus[#fake.contextMenus].root
      for _, e in root:EnumerateElementDescriptions() do if e.text == "Stop sharing with your guild" then stop = e end end
      fake.clickMenu(stop)
      fake.clickPopup(popup(), 1)
      for _, k in ipairs(shown) do assert.is_nil(ns.Store.Get(k).shared, k) end
    end)

    it("LG-share-off: without Guild sync the Share… menu has no guild entries", function()
      boot()
      open()
      fake.click(frame().Share)
      local root = fake.contextMenus[#fake.contextMenus].root
      for _, e in root:EnumerateElementDescriptions() do
        assert.are_not.equal("Your guild", e.text)
      end
    end)

    it("LG-mark: a shared note's row shows the guild mark, its tooltip says so; others none", function()
      guild()
      ns.Store.Save("thrall doomhammer", { shared = true })
      open()
      local marked
      for _, r in ipairs(rows()) do
        assert.equals(r.key == "thrall doomhammer", r.Shared:IsShown())
        if r.key == "thrall doomhammer" then marked = r end
      end
      fake.hover(marked.Shared)
      assert.equals("Shared with your guild.", tipText())
      fake.hover(nil)
      assert.is_false(fake.tooltip:IsShown())
    end)

    it("LG-refresh: a change in the guild's notes shows on the next frame", function()
      guild()
      guildTab()
      book:Apply("G", { author = "zzzzzzzz", name = "Troll", lane = "open", from = 0, to = 1,
        notes = { entry("new guy", "New Guy", "neutral", 0) }, gone = {} }, "troll")
      ns.GuildSync.Changed(nil)
      fake.flush()
      assert.equals("new guy", keys()[1])
    end)
  end)
end)
