-- Layouts that hold localized text (TASK-020; PRD-LOC-REQ-006, DR-009; DESIGN.md Localization).
-- Every Player Codex window, popup and tooltip is shown in each profile of layout.profiles():
-- a long pseudo-locale (+40%, deDE fonts), a CJK one (zhCN fonts) and every real translation
-- file in the TOC (TASK-019's Locales/<code>.lua join with no extra code). Then:
--   layout.inside  no text leaves its parent or the window, none is lower than its lines
--   layout.apart   no two drawn texts overlap
--   layout.tooltip no non-wrapping tooltip line is wider than DESIGN's 268
-- The text model, the anchor resolver and the checks are spec/helpers/{text,ui,layout}.lua;
-- spec/harness/text_spec.lua pins their numbers. Groups: LN note window, LD popups, LM menu
-- entry, LH chat hover, LT unit tooltip, LL list window, LS settings, LO overlong translations.
-- A failure in a real translation's profile means that translation is too long: shorten it;
-- never change the layout or the model for it.
local layout = require("spec.helpers.layout")
local secret = require("spec.helpers.secret")
local text = require("spec.helpers.text")
local ui = require("spec.helpers.ui")

local NOW, DAY = 1795953600, 86400 -- 29 Nov 2026 12:00 UTC
local KEY = "thrall doomhammer"
-- the guild at its 24-character cap
local NOTE = { name = "Thrall Doomhammer", status = "positive", comment = "Tanked the whole raid. Invite again.",
  class = "WARRIOR", race = "Highmountain Tauren", level = 60, guild = "The Longest Guild Namexy" }
local AGES = { 0, 3, 14, 40, 400 } -- today, days, weeks, a date this year, a date last year
local MAX_TOOLTIP = 268 -- DESIGN.md Tooltips
local EPS = layout.EPS
local STRIPPED = "|c%x%x%x%x%x%x%x%x"

local function copy(t)
  local out = {}
  for k, v in pairs(t) do out[k] = type(v) == "table" and copy(v) or v end
  return out
end

-- A stored note: created 400 days ago, edited age days ago; fields override NOTE.
local function stored(fields, age)
  local n = copy(NOTE)
  for k, v in pairs(fields or {}) do n[k] = v end
  n.created, n.updated, n.source = NOW - 400 * DAY, NOW - (age or 0) * DAY, "codex"
  return n
end

local function db(notes)
  return { version = 1, client = "forever", notes = notes or {},
    settings = { chatIcons = true, tooltipNotes = true, windows = {} } }
end

-- A CharacterNotesDB with n notes in one bucket.
local function characterNotes(n)
  local notes = {}
  for i = 1, n do notes[("Player%02d"):format(i)] = "note " .. i end
  return { realm = { Kazzak = { notes = notes, ratings = {} } } }
end

-- n notes with long names and long comments, newest first.
local function many(n)
  local out = {}
  for i = 1, n do
    out[("player%02d longsurname"):format(i)] = stored({ name = ("Player%02d Verylongsurnamexyz"):format(i),
      comment = ("A long comment about a player we met in Warsong Gulch. "):rep(4) }, i)
  end
  return out
end

-- The TOC without one file.
local function without(file)
  local out = {}
  for _, f in ipairs(ui.FILES) do
    if f ~= file then out[#out + 1] = f end
  end
  return out
end

local function lines(s)
  local out = {}
  for line in (s .. "\n"):gmatch("([^\n]*)\n") do out[#out + 1] = line end
  return out
end
local function plain(s) return (s:gsub(STRIPPED, ""):gsub("|r", "")) end

local function top(fake, w) return select(4, fake.rect(w)) end
local function left(fake, w) return (fake.rect(w)) end
local function right(fake, w) return select(3, fake.rect(w)) end
local function bottom(fake, w) return select(2, fake.rect(w)) end

-- A text's drawn left edge (layout.drawn) less its region's left edge: 0 for a LEFT-justified text.
local function indent(fake, fs)
  return (layout.drawn(fake, fs)) - left(fake, fs)
end

-- The rects of a and b: a inside b (EPS).
local function within(fake, a, b)
  local l, bo, r, t = fake.rect(a)
  local pl, pb, pr, pt = fake.rect(b)
  return l >= pl - EPS and r <= pr + EPS and bo >= pb - EPS and t <= pt + EPS
end

for _, P in ipairs(layout.profiles()) do
  describe("layouts in " .. P.name, function()
    local ns, env, fake, T, State

    -- layout.load with a fixed clock; opts as ui.load's (globals merged)
    local function boot(opts)
      opts = opts or {}
      opts.globals = opts.globals or {}
      opts.globals.time = function() return NOW end
      ns, env, fake = layout.load(P, opts)
      T, State = env.Enum.AddOnRestrictionType, env.Enum.AddOnRestrictionState
      return ns, env, fake
    end
    local function L(key) return ns.L[key] end
    local function fits(root)
      assert.same({}, layout.inside(fake, root))
      assert.same({}, layout.apart(fake, root))
    end
    local function lockNamed()
      fake.changeRestriction(T.PvPMatch, true)
      fake.flush()
    end
    -- a provisional lock (no re-check yet): locked, naming nothing (the generic line)
    local function lockGeneric()
      fake.fire("ADDON_RESTRICTION_STATE_CHANGED", T.PvPMatch, State.Activating)
    end
    local function tooltipFits(max)
      local width, problems = layout.tooltip(fake, max or MAX_TOOLTIP)
      assert.same({}, problems)
      return width
    end

    -------------------------------------------------------------------------
    describe("LN note window", function()
      local function openNote(age)
        boot({ db = db(age and { [KEY] = stored(nil, age) } or {}) })
        ns.NoteWindow.Open(KEY, {})
        return env.PlayerCodexNoteWindow
      end

      for _, age in ipairs(AGES) do
        it("LN1 holds a note edited " .. age .. " days ago: every text inside, none overlapping", function()
          local f = openNote(age)
          assert.not_equals("", f.Dates:GetText())
          fits(f)
          assert.same({}, layout.apart(fake, { f.DeleteButton, f.SaveButton, f.CancelButton }))
        end)
      end

      -- DESIGN.md Layout: the labels and the dates line start at x16, in every length of text
      it("LN4 the gold labels and the dates line are drawn from their left edge, not centred in their width", function()
        local f = openNote(3)
        local named = { f.Dates }
        for _, fs in ipairs(layout.texts(f)) do -- the two gold labels: GameFontNormal, children of the window
          if fs:GetFontObject() == "GameFontNormal" and fs:GetParent() == f then named[#named + 1] = fs end
        end
        assert.equals(3, #named)
        for _, fs in ipairs(named) do
          assert.near(0, indent(fake, fs), EPS, fs:GetText())
          assert.near(16, left(fake, fs) - left(fake, f), EPS, fs:GetText())
        end
      end)

      it("LN1 holds a new note: the placeholder inside the field", function()
        local f = openNote(nil)
        assert.is_true(f.Placeholder:IsVisible())
        fits(f)
        assert.same({}, layout.apart(fake, { f.SaveButton, f.CancelButton }))
      end)

      it("LN2 a status label takes at most two lines, under its icon, inside its button", function()
        local f = openNote(3)
        for _, b in ipairs(f.Statuses) do
          assert.is_true(fake.textLayout(b.Label).lines <= 2, b.status)
          assert.is_true(top(fake, b.Label) <= bottom(fake, b.Icon) + EPS, b.status .. ": label over the icon")
          assert.is_true(within(fake, b.Label, b), b.status .. ": label outside its button")
          assert.is_true(within(fake, b.Icon, b), b.status .. ": icon outside its button")
        end
      end)

      it("LN3 a button fits its text and is at least 84 wide", function()
        local f = openNote(3)
        for _, b in ipairs({ f.DeleteButton, f.SaveButton, f.CancelButton }) do
          assert.near(math.max(84, b:GetTextWidth() + 40), b:GetWidth(), 1e-9)
        end
      end)
    end)

    -------------------------------------------------------------------------
    describe("LD popups", function()
      local function last()
        local shown = fake.shownPopups()
        return shown[#shown]
      end
      local NAMES = { "PLAYERCODEX_DELETE_NOTE", "PLAYERCODEX_DISCARD_CHANGES", "PLAYERCODEX_IMPORT",
        "PLAYERCODEX_IMPORT_RESULT" }

      -- The client lays out a popup's text, buttons and size (GameDialog.lua:619-728): the
      -- addon's part is the whole localized message and labels, and no fixed height, which
      -- would clip a long one (:704-706).
      it("LD1 the delete and discard popups carry the whole localized text and labels, no fixed height", function()
        boot()
        ns.Dialogs.ConfirmDelete(NOTE.name, function() end)
        local p = last()
        assert.equals(ns.Locale.format("Delete your note on %s?", NOTE.name), p.text)
        assert.same({ L("Delete"), L("Cancel") }, { p.button1, p.button2 })
        ns.Dialogs.ConfirmDiscard(NOTE.name, function() end)
        p = last()
        assert.equals(ns.Locale.format("Discard your unsaved changes to %s?", NOTE.name), p.text)
        assert.same({ L("Discard"), L("Keep editing") }, { p.button1, p.button2 })
        for _, which in ipairs(NAMES) do
          local dialog = fake.popupDialogs[which]
          assert.is_table(dialog, which)
          assert.is_nil(dialog.height, which)
        end
      end)

      it("LD2 the import popups carry every localized line, no fixed height", function()
        boot()
        local Locale = ns.Locale
        ns.Dialogs.ConfirmImport(42, 39, 3, function() end)
        local p = last()
        local shown = lines(p.text)
        assert.same({ Locale.plural(42, "Found %d notes in Character Notes."), Locale.plural(39, "%d will be imported."),
          Locale.plural(3, "%d you already have will be skipped.") }, { shown[1], plain(shown[2]), plain(shown[3]) })
        assert.same({ L("Import"), L("Cancel") }, { p.button1, p.button2 })
        ns.Dialogs.ImportNothing(42)
        assert.same({ Locale.plural(42, "Nothing new to import. All %d notes are already in your codex.") },
          lines(last().text))
        ns.Dialogs.ImportDone(39, 3)
        p = last()
        assert.same({ Locale.plural(39, "Imported %d notes."),
          Locale.plural(3, "Skipped %d: already in your codex, duplicates or unreadable.") }, lines(p.text))
        assert.equals(L("Okay"), p.button1)
        assert.is_nil(p.button2)
        assert.is_nil(fake.popupDialogs.PLAYERCODEX_IMPORT.height)
        assert.is_nil(fake.popupDialogs.PLAYERCODEX_IMPORT_RESULT.height)
      end)
    end)

    -------------------------------------------------------------------------
    describe("LM menu entry", function()
      local function hoverEntry(context)
        local root = fake.openMenu("MENU_UNIT_FRIEND", nil, context)
        local e = root.elements[#root.elements]
        assert.is_false(e:IsEnabled())
        fake.hoverMenu(e)
        local out = {}
        for i, line in ipairs(fake.tooltip.lines) do out[i] = line[1] end
        return out
      end

      it("LM1 the disabled entry's hidden-name reason is localized and wraps within 268", function()
        boot()
        assert.same({ L("Codex Note"),
          L("Not available during this match. The player's name is hidden by Blizzard until the match ends.") },
          hoverEntry({ name = secret.new("string") }))
        tooltipFits()
      end)

      it("LM2 the disabled entry's full-name reason is localized and wraps within 268", function()
        boot()
        assert.same({ L("Codex Note"), L("Full name unavailable here. Player Codex needs the full first and last name.") },
          hoverEntry({ name = "Thrall" }))
        tooltipFits()
      end)
    end)

    -------------------------------------------------------------------------
    describe("LH chat hover", function()
      local chat
      local function hover(notes, link)
        boot({ db = db(notes) })
        chat = fake.newFrame("Frame", nil, env.UIParent)
        fake.hyperlinkEnter(chat, link or "player:Thrall-Doomhammer:42:SAY", "|Hx|h[x]|h")
        assert.is_true(fake.tooltip:IsShown())
      end

      for _, age in ipairs(AGES) do
        it("LH1 a note edited " .. age .. " days ago: no line wider than 268, the tooltip exactly 268", function()
          hover({ [KEY] = stored(nil, age) })
          assert.equals(MAX_TOOLTIP, tooltipFits())
        end)
      end

      it("LH2 a long name wraps instead of widening the tooltip", function()
        -- 41 characters: wider than 268 together, each word narrower (a word wider than the line
        -- cannot wrap; layout.tooltip reports it)
        local name = ("Thrallthrall"):sub(1, 12) .. " " .. ("Doomhammerxyz"):rep(3):sub(1, 28)
        hover({ [name:lower()] = stored({ name = name }, 3) }, "player:" .. name:gsub(" ", "-") .. ":42:SAY")
        assert.is_true(fake.tooltip.lines[1].wrap)
        assert.equals(MAX_TOOLTIP, tooltipFits())
      end)

      it("LH3 a CJK comment takes at most MAX_LINES drawn lines at 268", function()
        hover({ [KEY] = stored({ comment = ("\233\149\191"):rep(400) }, 3) })
        local tl = fake.tooltip.lines
        local comment = tl[#tl - 1][1]
        assert.is_true(tl[#tl - 1].wrap)
        local drawn = #text.lines(comment, text.size("GameTooltipText", fake.locale), MAX_TOOLTIP)
        assert.is_true(drawn <= ns.ChatHover.MAX_LINES, drawn .. " drawn lines")
      end)
    end)

    -------------------------------------------------------------------------
    describe("LT unit tooltip", function()
      it("LT1 the added status line fits in 268 and the comment wraps", function()
        boot({ db = db({ [KEY] = stored(nil, 3) }) })
        fake.units.mouseover = { guid = "Player-1-00000001", name = "Thrall", second = "Doomhammer", player = true,
          lines = { "Thrall Doomhammer", "Level 60 Orc Warrior (Player)" } }
        fake.tooltip:SetOwner(env.UIParent, "ANCHOR_NONE")
        fake.tooltip:SetUnit("mouseover")
        local tl = fake.tooltip.lines
        assert.equals(5, #tl)
        assert.equals(L("Player Codex"), tl[4].right)
        assert.is_true(tl[5].wrap)
        tooltipFits()
      end)
    end)

    -------------------------------------------------------------------------
    describe("LL list window", function()
      local function openList(opts)
        opts = opts or {}
        boot({ db = db(opts.notes or {}), globals = { CharacterNotesDB = opts.cn } })
        if opts.lock then opts.lock() end
        ns.ListWindow.Open()
        local f = env.PlayerCodexListWindow
        assert.is_true(f:IsShown())
        return f
      end

      it("LL1 list mode with long names and comments: every text inside, none overlapping", function()
        local f = openList({ notes = many(12) })
        assert.is_true(#f.ScrollBox:GetFrames() > 0)
        fits(f)
        assert.same({}, layout.apart(fake, { f.Count, f.Options }))
      end)

      for _, lock in ipairs({ { "named", lockNamed }, { "generic", lockGeneric } }) do
        it("LL2 the restriction strip (" .. lock[1] .. " lock) wraps to two lines at most and the rows start under it", function()
          local f = openList({ notes = many(3), lock = lock[2] })
          local strip = f.Strip
          assert.is_true(strip:IsShown())
          local lay = fake.textLayout(strip.Text)
          assert.is_false(lay.truncated)
          assert.is_true(lay.lines <= 2)
          fits(f)
          -- 5 above and under one line of text (DESIGN's 20), 4 round two
          assert.near(math.max(20, lay.height + 8), strip:GetHeight(), EPS)
          assert.near(bottom(fake, strip) - 6, top(fake, f.Inset), EPS)
        end)
      end

      it("LL3 the empty state's import area holds its line: loaded, not loaded and locked", function()
        local f = openList({ cn = characterNotes(42) })
        assert.is_true(f.Import:IsVisible())
        assert.equals(ns.Locale.plural(42, "%d notes found in Character Notes"), f.Import.Line:GetText())
        fits(f)

        f = openList({})
        assert.is_false(f.Import:IsVisible())
        fits(f)

        assert.is_true(within(fake, f.Import.Button, f.Import))

        f = openList({ cn = characterNotes(42), lock = lockNamed })
        assert.is_true(f.Import:IsVisible())
        assert.is_true(within(fake, f.Import.Button, f.Import))
        assert.equals(L("Paused while Blizzard restricts addons. Back when it ends."), f.Import.Line:GetText())
        fits(f)
        assert.same({}, layout.apart(fake, { f.Import.Line, f.Count, f.Options }))
        assert.is_true(f:GetHeight() >= 296)
      end)

      -- DESIGN.md Empty list: the empty state is centred in the inset
      it("LL3b the empty state's heading, copy and import line are centred on the inset", function()
        local f = openList({ cn = characterNotes(42) })
        local il, _, ir = fake.rect(f.Inset)
        for _, fs in ipairs({ f.Empty.Title, f.Empty.Text, f.Import.Line }) do
          local x, _, x2 = layout.drawn(fake, fs)
          assert.near((il + ir) / 2, (x + x2) / 2, EPS, fs:GetText())
        end
      end)

      it("LL4 the search and filter hints fit", function()
        local f = openList({ notes = many(3) })
        fake.type(f.Search, "zzzz no such player")
        fake.flush()
        assert.is_true(f.Hint:IsVisible())
        fits(f)
        fake.type(f.Search, "")
        for _, b in ipairs(f.Toggles) do fake.click(b) end
        fake.flush()
        assert.equals(L("Turn on a status filter to see notes."), f.Hint:GetText())
        fits(f)
      end)

      it("LL5 the disabled Options tooltip wraps within 268", function()
        local f = openList({ notes = many(3), lock = lockNamed })
        fake.hover(f.Options)
        assert.equals(L("Paused while Blizzard restricts addons. Back when it ends."), fake.tooltip.lines[1][1])
        assert.is_true(fake.tooltip.lines[1].wrap)
        tooltipFits()
      end)

      it("LL6 the toggle and row-delete tooltips fit in 268", function()
        local f = openList({ notes = many(3) })
        for _, b in ipairs(f.Toggles) do
          fake.hover(b)
          assert.is_true(fake.tooltip.shown)
          tooltipFits()
        end
        local row = f.ScrollBox:GetFrames()[1]
        fake.hover(row)
        fake.hover(row.Delete)
        assert.equals(L("Delete note"), fake.tooltip.lines[1][1])
        tooltipFits()
      end)
    end)

    -------------------------------------------------------------------------
    describe("LS settings", function()
      local function openSettings(opts)
        boot({ db = db(), files = opts.files, globals = { CharacterNotesDB = opts.cn } })
        if opts.lock then opts.lock() end
        fake.settings.open()
        fake.settings.select(fake.settings.added[1])
        return fake.settings.current.frame
      end
      local SOURCES = {
        { "no import source", { files = without("Core/Import.lua") } },
        { "Character Notes loaded", { cn = characterNotes(42) } },
        { "Character Notes not loaded", {} },
      }
      local LOCKS = { { "unlocked" }, { "named lock", lockNamed }, { "generic lock", lockGeneric } }

      for _, s in ipairs(SOURCES) do
        for _, l in ipairs(LOCKS) do
          it("LS1 " .. s[1] .. ", " .. l[1] .. ": every text inside the canvas, none overlapping", function()
            local f = openSettings({ files = s[2].files, cn = s[2].cn, lock = l[2] })
            fits(f)
          end)
        end
      end

      -- DESIGN.md Layout: two columns 28 apart about the canvas's middle.
      for _, l in ipairs(LOCKS) do
        it("LS3 the left column ends 14 short of the middle and the import block starts 14 past it (" .. l[1] .. ")", function()
          local f = openSettings({ lock = l[2] })
          local fl, _, fr = fake.rect(f)
          local middle = (fl + fr) / 2
          local left, block = {}, {}
          for _, fs in ipairs(layout.texts(f)) do
            local parent = fs:GetParent()
            if parent.kind == "CheckButton" or parent == f then
              if fs:GetText() ~= L("Player Codex") then left[#left + 1] = fs end
            else
              block[#block + 1] = fs
            end
          end
          assert.equals(5, #left) -- two check box labels, "Status", the state and the count
          assert.equals(4, #block) -- the heading, the description, the button's text, the reason
          for _, fs in ipairs(left) do
            local _, _, r = fake.rect(fs)
            assert.is_true(r <= middle - 14 + EPS, fs:GetText() .. " passes the left column")
          end
          for _, fs in ipairs(block) do
            local l2 = fake.rect(fs)
            assert.is_true(l2 >= middle + 14 - EPS, fs:GetText() .. " starts in the left column")
          end
        end)
      end

      -- DESIGN.md Layout: a toggle's label starts at its box, a wrapped second line too
      it("LS5 the check box labels are drawn from their left edge, not centred in their 284 width", function()
        local f = openSettings({})
        local labels = {}
        for _, fs in ipairs(layout.texts(f)) do
          if fs:GetParent().kind == "CheckButton" then labels[#labels + 1] = fs end
        end
        assert.equals(2, #labels)
        for _, fs in ipairs(labels) do assert.near(0, indent(fake, fs), EPS, fs:GetText()) end
      end)
    end)
  end)
end

-------------------------------------------------------------------------------
-- Overlong translations: the bounds hold whatever the length (deDE fonts).
-------------------------------------------------------------------------------
describe("overlong translations", function()
  local LONG = ("Sehr lange Beschriftung "):rep(12)
  local ns, env, fake, T, State

  -- the long profile's strings with overrides, in deDE fonts (or locale's)
  local function load(overrides, opts, locale)
    local strings = copy(layout.profiles()[1].strings)
    for k, v in pairs(overrides) do strings[k] = v end
    opts = opts or {}
    opts.globals = opts.globals or {}
    opts.globals.time = function() return NOW end
    ns, env, fake = layout.load({ name = "overlong", locale = locale or "deDE", strings = strings }, opts)
    T, State = env.Enum.AddOnRestrictionType, env.Enum.AddOnRestrictionState
  end
  local function fits(root)
    assert.same({}, layout.inside(fake, root))
    assert.same({}, layout.apart(fake, root))
  end
  local function shape(fs)
    local lay = fake.textLayout(fs)
    return { lay.lines, lay.truncated }
  end

  it("LO1 the details, dates and gold labels are cut on one line", function()
    load({ ["Added %s"] = LONG .. "%s", ["edited %s"] = LONG .. "%s", ["Standing"] = LONG, ["Note"] = LONG .. "x" },
      { db = db({ [KEY] = stored({ race = LONG, guild = LONG }, 3) }) })
    ns.NoteWindow.Open(KEY, {})
    local f = env.PlayerCodexNoteWindow
    assert.same({ 1, true }, shape(f.Details))
    assert.same({ 1, true }, shape(f.Dates))
    assert.same({ 1, true }, shape(fake.text(LONG)))
    assert.same({ 1, true }, shape(fake.text(LONG .. "x")))
    -- cut at the window's 16-unit right gutter; "Note" 8 short of the counter
    local _, _, fr = fake.rect(f)
    for _, fs in ipairs({ f.Dates, fake.text(LONG) }) do assert.near(fr - 16, right(fake, fs), EPS) end
    assert.near(left(fake, f.Counter) - 8, right(fake, fake.text(LONG .. "x")), EPS)
    fits(f)
  end)

  it("LO2 a status label wraps to two lines under its icon, then is cut", function()
    local two = "Wwwwwwww Wwwwwwww"
    load({ ["Positive"] = two, ["Neutral"] = (two .. " "):rep(3) }, { db = db({ [KEY] = stored(nil, 3) }) })
    ns.NoteWindow.Open(KEY, {})
    local f = env.PlayerCodexNoteWindow
    local positive, neutral = f.Statuses[1], f.Statuses[2]
    assert.same({ 2, false }, shape(positive.Label))
    assert.same({ 2, true }, shape(neutral.Label))
    for _, b in ipairs({ positive, neutral }) do
      assert.is_true(top(fake, b.Label) <= bottom(fake, b.Icon) + EPS)
      assert.is_true(within(fake, b.Label, b))
    end
    fits(f)
  end)

  -- koKR's small font is 11 (Fonts.xml): two lines end exactly at the 56-unit button's bottom
  -- (icon 4 from the top, 28 high, the label 2 under it: plan D9)
  it("LO3 two lines of a status label in koKR fonts still end inside the button", function()
    load({ ["Positive"] = "Wwwwwwww Wwwwwwww" }, { db = db({ [KEY] = stored(nil, 3) }) }, "koKR")
    ns.NoteWindow.Open(KEY, {})
    local b = env.PlayerCodexNoteWindow.Statuses[1]
    assert.same({ 2, false }, shape(b.Label))
    assert.equals(22, fake.textLayout(b.Label).height)
    assert.is_true(top(fake, b.Label) <= bottom(fake, b.Icon) + EPS)
    assert.is_true(within(fake, b.Label, b))
    fits(env.PlayerCodexNoteWindow)
  end)

  it("LS2 settings: a long label is cut at two lines, the import button grows, the reason wraps", function()
    local twelve = ("Zeige die Statussymbole "):rep(4)
    local overrides = {
      ["Show status icons in chat"] = twelve,
      ["Paused while Blizzard restricts addons."] = ("Pausiert solange Blizzard "):rep(3),
      ["Import from Character Notes"] = "Importieren aus Character Notes jetzt sofort",
      ["Character Notes isn't loaded. Enable it in the AddOns list, type /reload, then import."] =
        ("Character Notes ist nicht geladen. "):rep(10),
    }
    for _, generic in ipairs({ false, true }) do
      load(overrides, { db = db() })
      if generic then fake.fire("ADDON_RESTRICTION_STATE_CHANGED", T.PvPMatch, State.Activating) end
      fake.settings.open()
      fake.settings.select(fake.settings.added[1])
      local f = fake.settings.current.frame
      assert.same({ 2, true }, shape(fake.text(twelve)))
      local button = env.PlayerCodexSettingsImport
      assert.is_true(button:GetWidth() > 210)
      assert.near(button:GetTextWidth() + 40, button:GetWidth(), 1e-9)
      fits(f)
    end
  end)

  it("LL7 list: a long paused line is cut at two lines, a long instruction grows the empty window", function()
    local paused = "Paused while Blizzard restricts addons. Back when it ends."
    load({ [paused] = ("Pausiert solange Blizzard Addons einschraenkt. "):rep(4) }, { db = db(many(3)) })
    fake.fire("ADDON_RESTRICTION_STATE_CHANGED", T.PvPMatch, State.Activating)
    ns.ListWindow.Open()
    local f = env.PlayerCodexListWindow
    assert.same({ 2, true }, shape(f.Strip.Text))
    assert.same({}, layout.inside(fake, f))

    local instruction = "Right-click any player, on their portrait or their name in chat, and choose %s."
    load({ [instruction] = ("Klicke mit rechts auf einen Spieler "):rep(10) .. "%s.",
      ["Your codex is empty"] = ("Dein Kodex ist noch leer "):rep(4) },
      { db = db(), globals = { CharacterNotesDB = characterNotes(42) } })
    ns.ListWindow.Open()
    f = env.PlayerCodexListWindow
    fits(f)
    assert.same({ 2, true }, shape(f.Empty.Title))
    assert.is_true(f:GetHeight() > 296)
    -- the grown window holds the empty state exactly: its last part 12 above the inset's bottom
    assert.is_true(within(fake, f.Import, f.Empty))
    assert.near(bottom(fake, f.Inset) + 12, bottom(fake, f.Import), EPS)
  end)
end)

-------------------------------------------------------------------------------
-- English keeps DESIGN's sizes (the growth is only for a long translation).
-------------------------------------------------------------------------------
describe("English sizes", function()
  it("LL3 the empty list stays 296 high and the strip 20, with an import source, locked or not", function()
    local ns, env, fake = ui.load({ db = db(), globals = { CharacterNotesDB = characterNotes(42),
      time = function() return NOW end } })
    ns.ListWindow.Open()
    local f = env.PlayerCodexListWindow
    assert.is_true(f.Import:IsVisible())
    assert.equals(296, f:GetHeight())
    fake.changeRestriction(env.Enum.AddOnRestrictionType.PvPMatch, true)
    fake.flush()
    assert.equals(296, f:GetHeight())
    assert.equals(20, f.Strip:GetHeight())
    assert.same({}, layout.inside(fake, f))
    assert.same({}, layout.apart(fake, f))
  end)

  -- DESIGN.md Buttons: the import button is 200 to 210, wider only for its text. The model
  -- draws the English label 178.2 wide (27 x 0.55 x 12), so FitToText's 40 of padding makes
  -- 218.2 here; the real Friz Quadrata width decides in game (TASK-021 checklist).
  it("LS4 a short import label keeps DESIGN's 210", function()
    local strings = copy(layout.profiles()[1].strings)
    strings["Import from Character Notes"] = "Import"
    local _, env, fake = layout.load({ name = "short", locale = "deDE", strings = strings }, { db = db() })
    fake.settings.open()
    fake.settings.select(fake.settings.added[1])
    assert.equals(210, env.PlayerCodexSettingsImport:GetWidth())
  end)

  it("LS2 the import button fits the English label, at least 210", function()
    local _, env, fake = ui.load({ db = db() })
    fake.settings.open()
    fake.settings.select(fake.settings.added[1])
    local b = env.PlayerCodexSettingsImport
    assert.equals(math.max(210, b:GetTextWidth() + 40), b:GetWidth())
    assert.same({}, layout.inside(fake, fake.settings.current.frame))
  end)
end)
