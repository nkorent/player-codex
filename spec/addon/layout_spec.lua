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
local style = require("spec.helpers.marker_style")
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

-- The TOC without the files given.
-- ui.FILES without the given files; a name ending in "/" drops every file in that folder.
local function without(...)
  local drop = {}
  for _, f in ipairs({ ... }) do drop[f] = true end
  local out = {}
  for _, f in ipairs(ui.FILES) do
    if not drop[f] and not drop[f:match("^(.*/)") or ""] then out[#out + 1] = f end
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

      -- 1.4.0 (TASK-057): the new note's header: the name field, Check and the result line
      it("LN5 holds a new note by name: field, Check and a two-line result clear of each other and the labels", function()
        boot({ db = db({}) })
        ns.NoteWindow.OpenNew()
        local f = env.PlayerCodexNoteWindow
        fits(f)
        fake.type(f.NameBox, "Thrall Doomhammer")
        lockNamed()
        fake.pressEnter(f.NameBox)
        assert.is_true(fake.textLayout(f.Result).lines <= 2)
        fits(f)
        local standing
        for _, fs in ipairs(layout.texts(f)) do
          if fs:GetText() == L("Standing") then standing = fs end
        end
        assert.is_true(top(fake, f.Result) <= bottom(fake, f.NameBox) + EPS, "result over the field")
        assert.is_true(bottom(fake, f.Result) >= top(fake, standing) - EPS, "result over the Standing label")
        assert.is_true(right(fake, f.NameBox) <= left(fake, f.CheckButton) - 8 + EPS, "field into Check")
        assert.is_true(within(fake, f.CheckButton, f), "Check outside the window")
        assert.near(math.max(84, f.CheckButton:GetTextWidth() + 40), f.CheckButton:GetWidth(), 1e-9)
        assert.is_true(f.NamePrompt:GetStringWidth() <= right(fake, f.NameBox) - left(fake, f.NameBox) + EPS,
          "the prompt cut")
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
      local NAMES = { "PLAYERCODEX_DELETE_NOTE", "PLAYERCODEX_DISCARD_CHANGES", "PLAYERCODEX_IMPORT_RESULT" }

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

      it("SH-widest the share popups carry their whole localized text and labels, no fixed height", function()
        boot()
        local Locale = ns.Locale
        local name = "Verylongname Verylongsurnamexyz"
        ns.Dialogs.ShareWho(500, function() end)
        assert.equals(Locale.plural(500, "Share %d notes with which player?", Locale.number(500)), last().text)
        assert.same({ L("Share"), L("Cancel") }, { last().button1, last().button2 })
        ns.Dialogs.ShareOffer(name, 500, function() end, function() end)
        assert.equals(Locale.plural(500, "%s shares %d notes with you.", name, Locale.number(500)), last().text)
        assert.same({ L("View"), L("Decline") }, { last().button1, last().button2 })
        ns.Dialogs.ShareReceiving(name, function() end)
        assert.equals(Locale.format("Receiving notes from %s…", name), last().text)
        assert.equals(L("Cancel"), last().button1)
        ns.Dialogs.ConfirmDeleteList(name, "29 Nov", 500, function() end)
        assert.equals(Locale.plural(500, "Delete the %d notes you received from %s on %s?", Locale.number(500), name,
          "29 Nov"), last().text)
        ns.Dialogs.ShareStopped(name)
        assert.equals(Locale.format("%s stopped sharing.", name), last().text)
        for _, which in ipairs({ "PLAYERCODEX_SHARE_WHO", "PLAYERCODEX_SHARE_OFFER", "PLAYERCODEX_SHARE_RECEIVING" }) do
          assert.is_nil(fake.popupDialogs[which].height, which)
        end
      end)

      -- 1.3.1 (TASK-054): the preview is a window (UI/ImportPreview.lua); its summary carries the lines.
      it("LD2 the import preview and reports carry every localized line, no fixed height", function()
        boot()
        local Locale = ns.Locale
        local plan = { found = 42, toImport = {}, skippedExisting = 3, skippedDuplicates = 0, skippedInvalid = 0,
          skippedShared = 0, skippedIgnored = 0 }
        for i = 1, 39 do plan.toImport[i] = { key = "k" .. i, name = "K" .. i, status = "neutral", comment = "" } end
        ns.ImportPreview.Show("Character Notes", plan, function() end)
        local f = env.PlayerCodexImportPreview
        local shown = lines(f.Summary:GetText())
        assert.same({ Locale.plural(42, "Found %d notes in %s.", Locale.number(42), "Character Notes"),
          Locale.plural(39, "%d will be imported."), Locale.plural(3, "%d you already have will be skipped.") },
          { shown[1], plain(shown[2]), plain(shown[3]) })
        assert.same({ L("Import"), L("Cancel") }, { f.ImportButton:GetText(), f.CancelButton:GetText() })
        fake.click(f.CancelButton)
        local p
        plan.toImport, plan.skippedExisting = {}, 42
        ns.Dialogs.ImportNothing(plan)
        assert.same({ Locale.plural(42, "Nothing new to import. All %d notes are already in your codex.") },
          lines(last().text))
        ns.Dialogs.ImportDone(39, 3)
        p = last()
        assert.same({ Locale.plural(39, "Imported %d notes."), Locale.plural(3, "Skipped %d.") }, lines(p.text))
        assert.equals(L("Okay"), p.button1)
        assert.is_nil(p.button2)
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
        fake.addons.CharacterNotes = opts.cn ~= nil -- TASK-040: the source is enabled while its addon is loaded
        if opts.lock then opts.lock() end
        ns.ListWindow.Open()
        local f = env.PlayerCodexListWindow
        assert.is_true(f:IsShown())
        return f
      end

      -- 1.4.0 (TASK-057): Add note… in the top row, in every locale
      it("LL5 Add note… fits its text, 84 to 133 wide, clear of the search box and the filters", function()
        for _, notes in ipairs({ many(3), {} }) do
          local f = openList({ notes = notes })
          local b = f.AddNote
          assert.is_true(b:GetTextWidth() + 40 <= b:GetWidth() + EPS, "Add note… cut: " .. b:GetText())
          assert.is_true(b:GetWidth() >= 84 - EPS and b:GetWidth() <= 133 + EPS)
          assert.is_true(right(fake, f.Search) + 8 <= left(fake, b) + EPS, "into the search box")
          assert.is_true(f.Search:GetWidth() >= 110 - EPS)
          assert.near(left(fake, f.Toggles[1]) - 8, right(fake, b), EPS)
          assert.is_true(top(fake, f.Inset) <= bottom(fake, b) - 4 + EPS, "the inset over the button")
          fits(f)
        end
      end)

      -- 1.5.0 (TASK-058): the History window with long names, comments and its Ignore and note buttons
      it("LH1 the History window: every text inside, none overlapping, its buttons clear of each other", function()
        boot({ db = db({}) })
        local book = ns.GuildBook.New({ guilds = {}, history = {}, ignored = ns.Store.Section("ignored") }, {
          now = function() return NOW end, selfId = function() return nil end, isSelf = function() return false end,
          key = ns.Names.Key })
        book:Select("G")
        ui.spy(ns.GuildSync, "Book", function() return book end)
        ns.Rating.SetGuild(book)
        local long = ("lorem ipsum dolor sit amet "):rep(6)
        for i, who in ipairs({ "Verylongname Verylongsurnamexyz", "Anotherlongname Surnamelongerxyz" }) do
          book:Apply("G", { author = ("%08d"):format(i):gsub("%d", function(c) return string.char(97 + c) end),
            name = who, lane = "open", from = 0, to = 1, gone = {},
            notes = { { key = "player01 longsurname", name = "Player01 Longsurnamexyzabc", status = "negative",
              comment = long, counter = 1, edited = NOW } } }, "someone else", "Someoneelse Longsurnamexyz")
        end
        ns.HistoryWindow.Open("player01 longsurname")
        local f = env.PlayerCodexHistoryWindow
        assert.is_true(f:IsShown())
        local row = f.ScrollBox:GetFrames()[1]
        fake.hover(row)
        fits(f)
        assert.same({}, layout.apart(fake, { row.Ignore, row.Via }))
      end)

      -- 1.5.0 (TASK-058): My notes, Guild notes and Received under the window, in every locale
      it("LL6 the three tabs fit their texts and stay within the window's width", function()
        boot({ db = db(many(3)) })
        local book = { Keys = function() return {} end, Status = function() return nil end, Entries = function() return {} end }
        ui.spy(ns.GuildSync, "Enabled", function() return true end)
        ui.spy(ns.GuildSync, "Book", function() return book end)
        ns.Store.Save("someone", { name = "Someone", list = "aaaaaa-1", from = "Mirelle" })
        ns.ListWindow.Open()
        local f = env.PlayerCodexListWindow
        local last
        for i = 1, 3 do
          local t = f.Tabs[i]
          assert.is_true(t:IsShown())
          assert.is_true(t.Text:GetStringWidth() + 20 <= t:GetWidth() + EPS, "a tab's text cut: " .. t:GetText())
          last = t
        end
        assert.is_true(right(fake, last) <= right(fake, f) + EPS, "the tabs pass the window")
      end)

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
        assert.equals(ns.Locale.plural(42, "%d notes found in %s", ns.Locale.number(42), "Character Notes"),
          f.Import.Line:GetText())
        assert.equals(ns.Locale.format("Import from %s", "Character Notes"), f.Import.Button:GetText())
        assert.is_true(within(fake, f.Import.Button, f.Import))
        fits(f)

        -- TASK-040: none loaded, the "?" sentence and no button (IMP-028)
        f = openList({})
        assert.is_true(f.Import:IsVisible())
        assert.is_false(f.Import.Button:IsVisible())
        assert.equals(L("To import from other addons, they need to be active in the game during the import."),
          f.Import.Line:GetText())
        assert.is_true(within(fake, f.Import.Line, f.Import))
        fits(f)

        f = openList({ cn = characterNotes(42), lock = lockNamed })
        assert.is_true(f.Import:IsVisible())
        assert.is_false(f.Import.Button:IsVisible())
        assert.is_true(within(fake, f.Import.Line, f.Import))
        assert.equals(L("Paused while Blizzard restricts addons. Back when it ends."), f.Import.Line:GetText())
        fits(f)
        assert.same({}, layout.apart(fake, { f.Import.Line, f.Count, f.Options }))
        assert.is_true(f:GetHeight() >= 316)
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

      -- TASK-053 (1.3.0): the received lists' row and Share...
      it("LL-received the received row with long senders: inside, apart, and the list under it", function()
        local notes = many(6)
        local i = 0
        for _, n in pairs(notes) do
          i = i + 1
          n.source, n.from = "shared", "Verylongname Verylongsurnamexyz"
          n.list = i % 2 == 0 and "aaaaaa-1795700000" or "bbbbbb-1795900000"
        end
        local f = openList({ notes = notes })
        fake.click(f.Tabs[3]) -- 1.5.0: the received lists live on the Received tab
        fake.flush()
        assert.is_true(f.Received:IsShown())
        local root = fake.openDropdown(f.Received)
        local picks = {}
        for _, e in root:EnumerateElementDescriptions() do picks[#picks + 1] = e end
        fake.clickMenu(picks[2])
        fake.flush()
        fits(f)
        assert.same({}, layout.apart(fake, { f.Received, f.DeleteReceived }))
        assert.is_true(within(fake, f.DeleteReceived, f), "Delete these outside the window")
        assert.is_true(top(fake, f.Inset) <= bottom(fake, f.Received) - 9 + EPS, "the dropdown's art over the list")
      end)

      it("LL-share Share... beside Options and a long share line on the count: inside, apart, its tooltip fits", function()
        local f = openList({ notes = many(3) })
        ns.Share.Offer("Player01 Verylongsurnamexyzabc", { "player01 longsurname" })
        fake.advance(0)
        assert.not_equals(ns.Locale.plural(3, "%d notes"), f.Count:GetText())
        fits(f)
        assert.same({}, layout.apart(fake, { f.Count, f.Share, f.Options }))
        fake.hover(f.Share)
        assert.is_true(fake.tooltip.lines[1].wrap)
        tooltipFits()
      end)

      it("LL-share the disabled Share... tooltips wrap within 268: no notes shown, locked", function()
        local f = openList({ notes = many(3) })
        for _, b in ipairs(f.Toggles) do fake.click(b) end
        fake.flush()
        fake.hover(f.Share)
        assert.equals(L("No notes to share."), fake.tooltip.lines[1][1])
        tooltipFits()
        f = openList({ notes = many(3), lock = lockNamed })
        fake.hover(f.Share)
        tooltipFits()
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
    -- LY-words (TASK-025; MARK-020, MARK-023, LOC-006): the widest custom word, 12 CJK letters,
    -- on every surface that shows a word, with the word only and with both.
    describe("LY-words rating words", function()
      local WIDEST = ("\231\149\140"):rep(12) -- 12 x U+754C
      local WORDS = { positive = WIDEST, neutral = WIDEST, negative = WIDEST }
      local function styled(mode, notes, words)
        boot({ db = db(notes) })
        style.set(ns, mode[2], mode[3])
        if words then style.custom(ns, words) end
      end

      for _, mode in ipairs({ style.MODES[2], style.MODES[3] }) do
        for _, w in ipairs({ { "the default words" }, { "12 CJK letters", WORDS } }) do
          it("LY-words list rows, " .. mode[1] .. ", " .. w[1] .. ": nothing crosses the row or overlaps the date", function()
            styled(mode, many(12), w[2])
            ns.ListWindow.Open()
            local f = env.PlayerCodexListWindow
            fits(f)
            for _, row in ipairs(f.ScrollBox:GetFrames()) do
              assert.is_true(row.Word:IsShown())
              assert.is_true(within(fake, row.Word, row))
              assert.same({}, layout.apart(fake, { row.Word, row.Name, row.Date, row.Preview }))
              assert.is_true(right(fake, row.Word) < left(fake, row.Name))
              assert.is_true(right(fake, row.Name) <= left(fake, row.Date) + EPS)
            end
          end)

          it("LY-words-2 note window, " .. mode[1] .. ", " .. w[1] .. ": each label in its 88-unit button, at most two lines", function()
            styled(mode, { [KEY] = stored(nil, 3) }, w[2])
            ns.NoteWindow.Open(KEY, {})
            local f = env.PlayerCodexNoteWindow
            for _, b in ipairs(f.Statuses) do
              assert.is_true(fake.textLayout(b.Label).lines <= 2, b.status)
              assert.is_true(within(fake, b.Label, b), b.status)
              assert.is_true(top(fake, b.Label) <= bottom(fake, b.Icon) + EPS, b.status)
            end
            fits(f)
          end)

          it("LY-words-2 chat hover and unit tooltip, " .. mode[1] .. ", " .. w[1] .. ": every line within 268", function()
            styled(mode, { [KEY] = stored(nil, 400) }, w[2])
            local chat = fake.newFrame("Frame", nil, env.UIParent)
            fake.hyperlinkEnter(chat, "player:Thrall-Doomhammer:42:SAY", "|Hx|h[x]|h")
            assert.equals(MAX_TOOLTIP, tooltipFits()) -- line 2: the word, the gap and the date fit
            env.GameTooltip:Hide()
            fake.units.mouseover = { guid = "Player-1-00000001", name = "Thrall", second = "Doomhammer", player = true,
              lines = { "Thrall Doomhammer", "Level 60 Orc Warrior (Player)" } }
            fake.tooltip:SetOwner(env.UIParent, "ANCHOR_NONE")
            fake.tooltip:SetUnit("mouseover")
            assert.is_true(tooltipFits() <= MAX_TOOLTIP)
          end)
        end
      end

      it("LY-words-2 the menu entry carries the whole widest word, never cut", function()
        styled(style.MODES[2], { [KEY] = stored(nil, 3) }, WORDS)
        fake.units.target = { guid = "Player-1-00000001", name = "Thrall", second = "Doomhammer", player = true }
        local root = fake.openUnitPopup("TARGET", { unit = "target" })
        local e = root.elements[#root.elements]
        assert.equals(L("Edit Codex Note") .. " |cff" .. style.HEX.positive .. WIDEST .. "|r", e.text)
      end)

      it("LY-words a slot keeps the widest word within its budget: MarkerSlot.Set, budget 60", function()
        styled(style.MODES[2], {}, WORDS)
        local parent = fake.newFrame("Frame", nil, env.UIParent)
        parent:SetSize(200, 20)
        parent:SetPoint("TOPLEFT", env.UIParent, "TOPLEFT", 0, 0)
        local slot = ns.MarkerSlot.New(parent)
        slot.tex:SetPoint("LEFT", parent, "LEFT", 0, 0)
        local width = ns.MarkerSlot.Set(slot, "negative", { size = 16, budget = 60 })
        assert.is_true(width <= 60 + EPS)
        if slot.text:IsShown() then
          assert.is_true(right(fake, slot.text) - left(fake, slot.text) <= 60 + EPS)
          assert.equals("\226\128\166", slot.text:GetText():sub(-3))
        else
          assert.is_true(slot.tex:IsShown()) -- a font too large for one letter and "…": the icon
        end
      end)
    end)

    -------------------------------------------------------------------------
    describe("LS settings", function()
      local function openSettings(opts)
        boot({ db = db(), files = opts.files, globals = { CharacterNotesDB = opts.cn } })
        fake.addons.CharacterNotes = opts.cn ~= nil -- TASK-040: the source is enabled while its addon is loaded
        if opts.lock then opts.lock() end
        fake.settings.open()
        fake.settings.select(fake.settings.added[1])
        return fake.settings.current.frame
      end
      local SOURCES = {
        { "no import source", { files = without("Core/Import.lua", "Core/Importers/") } },
        { "Character Notes loaded", { cn = characterNotes(42) } },
        { "Character Notes not loaded", {} },
      }
      local LOCKS = { { "unlocked" }, { "named lock", lockNamed }, { "generic lock", lockGeneric } }

      -- LY-settings (TASK-026; SET-005..007, LOC-006): one column in the scroll frame. Every
      -- region in the scroll child stays inside it and left of the canvas's right edge less the
      -- bar's gutter (665 - 14), and no text or control overlaps another (a control and its own
      -- label or placeholder excepted), in three marker states, the widest own word included.
      local CJK12 = ("界"):rep(12)
      local MODES = {
        { "the word off", function() end },
        { "the default words", function() ns.Store.SetSetting("markerShowWord", true) end },
        { "own words of 12 CJK letters", function()
          ns.Store.SetSetting("markerShowWord", true)
          ns.Store.SetSetting("markerWordSource", "custom")
          ns.Store.SetSetting("markerWords", { positive = CJK12, neutral = CJK12, negative = CJK12 })
        end },
      }
      local function descendants(root)
        local out = {}
        for _, w in ipairs(fake.widgets) do
          local up = w.parent
          while up and not rawequal(up, root) do up = up.parent end
          if up and w:IsVisible() then out[#out + 1] = w end
        end
        return out
      end
      local function settled(f, mode, lock)
        mode()
        if lock then lock() end
        fake.flush()
        return f, env.PlayerCodexSettingsScroll, env.PlayerCodexSettingsScroll:GetScrollChild()
      end
      local function columnFits(f, column)
        local fl, _, fr = fake.rect(f)
        local cl, cb, cr, ct = fake.rect(column)
        assert.equals(fr - 14, cr)
        local shown = descendants(column)
        for _, w in ipairs(shown) do
          local l, b, r, t = fake.rect(w)
          local what = tostring(w.name or w.text or w.texture or w.kind)
          assert.is_true(r <= fr - 14 + EPS, what .. " crosses the gutter")
          assert.is_true(l >= fl - EPS and b >= cb - EPS and t <= ct + EPS, what .. " leaves the scroll child")
        end
        assert.same({}, layout.inside(fake, column))
        -- the scroll child is as tall as its lowest region: no blank scroll space, no bar for
        -- nothing. The import block's own Frame is left out: relayout computes its height, so
        -- counting it would check the column against itself.
        local lowest = math.huge
        for _, w in ipairs(shown) do
          if w.kind ~= "Frame" then lowest = math.min(lowest, (select(2, fake.rect(w)))) end
        end
        assert.near(ct - lowest, column:GetHeight(), 1e-6, "the column is not as tall as its content")
        -- texts and controls apart, a control and its own label or placeholder excepted
        local parts = {}
        for _, w in ipairs(shown) do
          if (w.kind == "FontString" and (w.text or "") ~= "") or w.kind == "CheckButton" or w.kind == "EditBox"
            or w.kind == "Button" or w.kind == "DropdownButton" or (w.kind == "Texture" and w.parent == column and w.texture) then
            parts[#parts + 1] = w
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
        for _, box in ipairs({ env.PlayerCodexSettingsWordPositive, env.PlayerCodexSettingsWordNeutral,
          env.PlayerCodexSettingsWordNegative }) do
          assert.is_true(text.width(box:GetText(), text.size("ChatFontNormal", fake.locale)) <= box:GetWidth(),
            "a word overflows its box")
        end
      end

      for _, s in ipairs(SOURCES) do
        for _, m in ipairs(MODES) do
          it("LY-settings " .. s[1] .. ", " .. m[1] .. ": the column fits, nothing overlaps, every reason fits a tooltip", function()
            local f, _, column = settled(openSettings({ files = s[2].files, cn = s[2].cn }), m[2])
            columnFits(f, column)
            for _, c in ipairs({ env.PlayerCodexSettingsShowIcon, env.PlayerCodexSettingsShowWord,
              env.PlayerCodexSettingsWordsDefault, env.PlayerCodexSettingsWordsCustom,
              env.PlayerCodexSettingsWordPositive }) do
              fake.hover(c)
              if fake.tooltip.shown then tooltipFits() end
            end
            fake.hover(nil)
          end)
        end
      end
      for _, l in ipairs(LOCKS) do
        it("LY-settings " .. l[1] .. ", own words of 12 CJK letters: the column fits and nothing overlaps", function()
          local f, _, column = settled(openSettings({ cn = characterNotes(42) }), MODES[3][2], l[2])
          columnFits(f, column)
        end)
      end

      -- SW-widest (TASK-032; SET-007/016): the word boxes hidden, shown with the widest own
      -- words, shown and disabled (the word off), then hidden again, under the import block's
      -- reason: in each state every region of the column, the four toggles' labels included,
      -- stays left of the gutter, inside the scroll child and apart from every other, the
      -- column is as tall as its content, and a shown box's reason fits a tooltip.
      it("SW-widest the boxes hidden, shown, shown disabled and hidden again: the column fits, nothing overlaps, every reason fits a tooltip", function()
        local f = openSettings({ cn = characterNotes(42) })
        local boxes = { env.PlayerCodexSettingsWordPositive, env.PlayerCodexSettingsWordNeutral,
          env.PlayerCodexSettingsWordNegative }
        local function hidden()
          ns.Store.SetSetting("markerShowWord", true)
          ns.Store.SetSetting("markerWordSource", "default")
        end
        for _, state in ipairs({
          { "hidden", hidden, false },
          { "shown", MODES[3][2], true },
          { "shown and disabled", function() ns.Store.SetSetting("markerShowWord", false) end, true },
          { "hidden again", hidden, false },
        }) do
          state[2]()
          fake.flush()
          local column = env.PlayerCodexSettingsScroll:GetScrollChild()
          columnFits(f, column)
          for _, name in ipairs({ "ChatIcons", "TooltipNotes", "GroupFinder", "Lists" }) do
            assert.is_true(env["PlayerCodexSettings" .. name]:IsVisible(), name)
          end
          for _, box in ipairs(boxes) do
            assert.equals(state[3], box:IsVisible(), state[1])
            if state[3] then
              fake.hover(box)
              if fake.tooltip.shown then tooltipFits() end
              fake.hover(nil)
            end
          end
        end
      end)

      -- DESIGN.md Layout: a toggle's label starts at its box, a wrapped second line too
      -- 1.5.0 (TASK-058): the ignores' block at the column's end, with long names in every locale
      it("LS-ignores the ignored guildmates and changes: inside, apart, buttons clear of the dropdowns' art", function()
        local f = openSettings({})
        local book = ns.GuildSync.Book()
        book:Select("G")
        book:IgnoreMember("verylong-x", "Verylongname Verylongsurnamexyz")
        book:Apply("G", { author = "abcdefgh", name = "Anotherlongname Surnamelongerxyz", lane = "open", from = 0, to = 1,
          gone = {}, notes = { { key = "player01 longsurname", name = "Player01 Longsurnamexyzabc", status = "negative",
          comment = "x", counter = 1 } } }, "y", "Y")
        book:IgnoreChange("player01 longsurname", book:History("player01 longsurname")[1].sum)
        ns.GuildSync.Changed(nil)
        fake.flush()
        local members = fake.named("PlayerCodexSettingsIgnoredMembers")
        assert.is_true(members:IsVisible())
        -- the column scrolls: its regions stay inside the scroll child (LY-settings' rule), apart from each other
        local column = env.PlayerCodexSettingsScroll:GetScrollChild()
        assert.same({}, layout.inside(fake, column))
        assert.same({}, layout.apart(fake, column))
        local _, cb = fake.rect(column)
        assert.is_true(select(2, fake.rect(fake.named("PlayerCodexSettingsUndoIgnore"))) >= cb - EPS, "Undo under the column")
        for _, pair in ipairs({ { "PlayerCodexSettingsIgnoredMembers", "PlayerCodexSettingsStopIgnoring" },
          { "PlayerCodexSettingsIgnoredChanges", "PlayerCodexSettingsUndoIgnore" } }) do
          local drop, b = fake.named(pair[1]), fake.named(pair[2])
          assert.is_true(right(fake, drop) + 8 <= left(fake, b) + EPS, pair[2] .. " on the dropdown's art")
          assert.is_true(right(fake, b) <= right(fake, f) + EPS, pair[2] .. " past the canvas")
        end
      end)

      it("LS5 the check box labels are drawn from their left edge, not centred in their 284 width", function()
        local f = openSettings({})
        local labels = {}
        for _, fs in ipairs(layout.texts(f)) do
          if fs:GetParent().kind == "CheckButton" then labels[#labels + 1] = fs end
        end
        assert.equals(12, #labels) -- eight toggles (1.1.0: the minimap button; 1.2.0: the rate line; 1.3.0: shared notes; 1.5.0: Guild sync), Show icon, Show word and the two radios
        for _, fs in ipairs(labels) do assert.near(0, indent(fake, fs), EPS, fs:GetText()) end
      end)

      -- IR-widest (TASK-040; DESIGN.md Import Block, LOC-006): the import row with Character Notes
      -- loaded (42 notes) and the four later importers as test sources, the longest label "Personal
      -- Player Notes" among them, in this profile's strings: label, dropdown 16 after it (180 wide,
      -- its art 8 clear of the label), the "?" 6 after the dropdown's art (8 past its frame) and
      -- Import 12 after the "?" (or 8 under the art, at the art's left edge),
      -- Import FitToText at least 84, all apart and inside the column; the description and the
      -- reason (the found line, and the "?" sentence with none loaded) wrap inside it; a disabled
      -- entry's reason fits a tooltip; the preview with all five reasons and the longest name.
      local LATER = { { "iwillremember", "iWillRemember", "iWillRemember", { forever = true } },
        { "globalignorelist", "GlobalIgnoreList", "Global Ignore List" },
        { "blacklistwarden", "BlacklistWarden", "Blacklist Warden" },
        { "personalplayernotes", "PersonalPlayerNotes", "Personal Player Notes" } }
      local function importRow(loaded)
        local f = openSettings({ cn = characterNotes(42) })
        for _, l in ipairs(LATER) do -- a source the TOC already has keeps its own entry (TASK-041/042)
          ns.Import.Register({ id = l[1], folder = l[2], label = l[3], clients = l[4] or { forever = true, retail = true },
            Read = function() return { { name = "Thrall", second = "Doomhammer", status = "negative" } }, {} end })
        end
        fake.addons.CharacterNotes = loaded
        fake.settings.close()
        fake.settings.open()
        fake.settings.select(fake.settings.added[1])
        return f
      end
      local function rowFits(f)
        local column = env.PlayerCodexSettingsScroll:GetScrollChild()
        columnFits(f, column)
        local b = env.PlayerCodexSettingsImport
        local block, dropdown, help = b:GetParent(), env.PlayerCodexSettingsImportSource, env.PlayerCodexSettingsImportHelp
        -- every gap is measured from the dropdown's art, which reaches 8 past each side of its
        -- frame and 9 under it: the label is 16 before the frame, 8 clear of the art; the "?"
        -- 6 after the art; Import 12 after the "?", or 8 under the art at the art's left edge
        local art = dropdown.Background
        assert.near(right(fake, block.Label) + 16, left(fake, dropdown), EPS)
        assert.near(right(fake, block.Label) + 8, left(fake, art), EPS)
        assert.equals(180, dropdown:GetWidth())
        assert.near(right(fake, dropdown) + 8, right(fake, art), EPS)
        assert.near(right(fake, art) + 6, left(fake, help), EPS)
        assert.same({}, layout.apart(fake, { block.Label, art, help }))
        if math.abs(right(fake, help) + 12 - left(fake, b)) > EPS then
          assert.near(bottom(fake, art) - 8, top(fake, b), EPS)
          assert.near(left(fake, art), left(fake, b), EPS)
          assert.same({}, layout.apart(fake, { art, b }))
        end
        assert.is_true(right(fake, art) <= right(fake, block) + EPS, "the art inside the block")
        assert.near(math.max(84, b:GetTextWidth() + 40), b:GetWidth(), 1e-9)
        assert.is_true(right(fake, b) <= left(fake, column) + 651 - 16 + EPS)
        assert.same({}, layout.apart(fake, { block.Label, dropdown, help, b, block.Reason, block.About }))
        assert.same({}, layout.inside(fake, block))
        assert.is_false(fake.textLayout(block.Label).truncated)
        return block
      end

      it("IR-widest the import row with five sources, Character Notes loaded and not: inside the column, nothing overlaps, the reasons fit", function()
        local f = importRow(true)
        local block = rowFits(f)
        assert.equals(ns.Locale.plural(42, "%d notes found in %s", ns.Locale.number(42), "Character Notes"), block.Reason:GetText())
        f = importRow(false)
        block = rowFits(f)
        assert.equals(ns.L["To import from other addons, they need to be active in the game during the import."],
          block.Reason:GetText())
        local root = fake.openDropdown(env.PlayerCodexSettingsImportSource)
        for _, e in ipairs(root.elements) do
          fake.hoverMenu(e)
          if not e:IsEnabled() then tooltipFits() end
        end
        local ppn
        for i, s in ipairs(ns.Import.SOURCES) do if s.id == "personalplayernotes" then ppn = i end end
        fake.hoverMenu(root.elements[ppn])
        assert.equals(ns.Locale.format("%s isn't loaded. Enable it in the AddOns list, type /reload, then import.",
          "Personal Player Notes"), fake.tooltip.lines[1][1])
        fake.hover(env.PlayerCodexSettingsImportHelp)
        tooltipFits(268)
        fake.hover(nil)
      end)

      -- 1.3.1 (TASK-054): the preview is a window: its summary wraps at 339 beside the portrait, the
      -- list starts under it with at least three rows, and Cancel and Import fit beside the count area.
      it("IR-widest the preview with five reasons and the longest name: every line wraps at 339, three rows stay, the buttons fit", function()
        boot({ db = db() })
        local plan = { found = 1400, toImport = {}, skippedExisting = 200, skippedDuplicates = 300, skippedInvalid = 400,
          skippedShared = 250, skippedIgnored = 150 }
        for i = 1, 100 do plan.toImport[i] = { key = "k" .. i, name = "K" .. i, status = "neutral", comment = "" } end
        ns.ImportPreview.Show("Personal Player Notes", plan, function() end)
        local f = env.PlayerCodexImportPreview
        local shown = lines(f.Summary:GetText())
        assert.equals(7, #shown)
        local size, rows = text.size("GameFontHighlight", fake.locale), 0
        for _, line in ipairs(shown) do
          assert.is_true(text.unbreakable(plain(line), size) <= 339 + EPS, plain(line)) -- nothing clipped
          rows = rows + #text.lines(plain(line), size, 339)
        end
        assert.is_true(rows > 3)
        assert.is_truthy(shown[1]:find("Personal Player Notes", 1, true))
        -- the inset starts under the summary and keeps three 38-high rows
        local _, _, _, _, insetY = f.Inset:GetPoint()
        assert.is_true(-insetY >= 31 + f.Summary:GetStringHeight() + 6 - EPS)
        assert.is_true(f.Inset:GetHeight() >= 3 * 38, tostring(f.Inset:GetHeight()))
        -- Cancel and Import fit in the window, right of the portrait's column
        assert.is_true(12 + f.ImportButton:GetWidth() + 8 + f.CancelButton:GetWidth() <= 420 - 60 + EPS)
      end)

      -- OB-settings-layout (TASK-038; SET-018, DESIGN.md Settings Column): "Show the tour" at
      -- x 16, 16 under the count line and 16 above the import block, within the column less the
      -- gutter, in both word-box states; the column fits and nothing overlaps.
      it("OB-settings-layout the tour button in place, the boxes hidden and shown with the widest words", function()
        local f = openSettings({ cn = characterNotes(42) })
        for _, state in ipairs({
          { "hidden", function() ns.Store.SetSetting("markerShowWord", true) end },
          { "shown", MODES[3][2] },
        }) do
          state[2]()
          fake.flush()
          local column = env.PlayerCodexSettingsScroll:GetScrollChild()
          columnFits(f, column)
          local b, block = env.PlayerCodexSettingsTour, env.PlayerCodexSettingsImport:GetParent()
          local count = ns.Locale.plural(ns.Store.Count(), "%d notes")
          local countLine = fake.find(function(w) return w.kind == "FontString" and w.text == count and w:IsVisible() end)
          assert.near(16, left(fake, b) - left(fake, column), EPS, state[1])
          assert.near(bottom(fake, countLine) - 16, top(fake, b), EPS, state[1])
          assert.near(bottom(fake, b) - 16, top(fake, block), EPS, state[1])
          assert.is_true(right(fake, b) <= left(fake, column) + 651 - 16 + EPS, state[1])
          assert.near(math.max(84, b:GetTextWidth() + 40), b:GetWidth(), 1e-9)
          assert.same({}, layout.apart(fake, { b, countLine, block }))
        end
      end)
    end)

    -------------------------------------------------------------------------
    -- OB-widest (TASK-038; DESIGN.md Welcome Card and Callouts, LOC-006): the card's texts stay in
    -- its 320-unit column in its 360-unit frame, which grows only in height, with the widest own
    -- word in word only and in both; each callout's text wraps at 220 inside its 268-unit box; the
    -- buttons fit their texts.
    describe("OB-widest onboarding", function()
      local CJK12 = ("界"):rep(12)
      local function card() return env.PlayerCodexWelcome end
      local function callout() return env.PlayerCodexCallout end
      local function enter()
        fake.fire("PLAYER_ENTERING_WORLD")
        fake.flush()
      end
      local function buttonsFit(list)
        for _, b in ipairs(list) do
          if b:IsShown() then assert.near(math.max(84, b:GetTextWidth() + 40), b:GetWidth(), 1e-9, b:GetText()) end
        end
      end
      local function cardFits()
        local c = card()
        local cl, cb, cr, ct = fake.rect(c)
        assert.equals(360, cr - cl)
        assert.same({}, layout.inside(fake, c))
        local parts = {}
        for _, fs in ipairs(layout.texts(c)) do
          if fs ~= c:GetTitleText() and fs.parent.kind ~= "Button" then -- a button's own text is the button's
            local l, _, r = fake.rect(fs)
            assert.is_true(l >= cl + 20 - EPS and r <= cr - 20 + EPS, fs:GetText() .. " leaves the 320-unit column")
            parts[#parts + 1] = fs
          end
        end
        for _, t in ipairs(fake.findAll(function(w) return w.kind == "Texture" and w.parent == c and w:IsShown() and w.texture
          and w.texture:find("Status") end)) do
          parts[#parts + 1] = t
        end
        parts[#parts + 1], parts[#parts + 2] = c.StartButton, c.SkipButton
        assert.same({}, layout.apart(fake, parts))
        for _, b in ipairs({ c.StartButton, c.SkipButton }) do
          local l, bb, r, t = fake.rect(b)
          assert.is_true(l >= cl and r <= cr and bb >= cb and t <= ct, b:GetText() .. " outside the card")
        end
        buttonsFit({ c.StartButton, c.SkipButton })
      end
      -- the slot: its texture (shown or not) and its word; the drawn width at most 40% of 136
      local function slotsFit()
        local c = card()
        for _, word in ipairs(fake.findAll(function(w)
          return w.kind == "FontString" and w.parent == c and w.font == "GameFontNormalSmall" and w:IsShown()
        end)) do
          local tex = word.points[1][2]
          local l = tex:IsShown() and left(fake, tex) or left(fake, word)
          assert.is_true(right(fake, word) - l <= 54 + EPS, word:GetText() .. " passes 40% of the first column")
          assert.is_true(left(fake, tex) >= left(fake, c) + 20 - EPS)
        end
      end

      for _, mode in ipairs(style.MODES) do
        it("OB-widest the card, " .. mode[1] .. " with own words of 12 CJK letters: inside, apart, the slot within 40%", function()
          boot({ db = db() })
          style.set(ns, mode[2], mode[3])
          style.custom(ns, { positive = CJK12, neutral = CJK12, negative = CJK12 })
          enter()
          assert.is_true(card():IsShown())
          cardFits()
          slotsFit()
          for _, t in ipairs(fake.findAll(function(w) return w.kind == "Texture" and w.parent == card()
            and w.texture and w.texture:find("Status") end)) do
            -- never an empty slot: the icon when the word cannot show one letter and "…"
            local word = fake.find(function(w) return w.kind == "FontString" and w.points[1] and w.points[1][2] == t end)
            assert.is_true(t:IsShown() or (word and word:IsShown()))
          end
        end)
      end

      it("OB-widest the card with the default words: inside and apart", function()
        boot({ db = db() })
        style.set(ns, true, true)
        enter()
        cardFits()
        slotsFit()
      end)

      -- 1.1.0 (TASK-047): each of the eight tour cards and the example menu.
      it("OB-widest each tour card: title, text and counter wrap at 220 inside a 268-unit card, the buttons and the close button inside", function()
        boot({ db = db() })
        enter()
        fake.click(card().StartButton)
        local menu = ns.ExampleMenu.CodexEntry():GetParent()
        assert.same({}, layout.inside(fake, menu))
        assert.same({}, layout.apart(fake, { menu.Title, menu.Whisper.Text, menu.Invite.Text, ns.ExampleMenu.CodexEntry().Text }))
        for n = 1, ns.Tour.COUNT do
          assert.equals(n, ns.Tour.Step())
          local c = callout()
          local cl, cb, cr, ct = fake.rect(c)
          assert.near(268, cr - cl, EPS) -- a card placed at a fractional x measures 268 within float error
          assert.equals(220, c.Text:GetWidth())
          assert.same({}, layout.inside(fake, c))
          local parts = { c.TitleText, c.Text, c.Counter, c.CloseButton, c.NextButton }
          if c.BackButton:IsShown() then parts[#parts + 1] = c.BackButton end
          for _, w in ipairs(parts) do
            local l, b, r, t = fake.rect(w)
            assert.is_true(l >= cl - EPS and r <= cr + EPS and b >= cb - EPS and t <= ct + EPS, tostring(w.text or w:GetText()))
          end
          assert.same({}, layout.apart(fake, parts))
          buttonsFit({ c.NextButton, c.BackButton })
          if n < ns.Tour.COUNT then fake.click(c.NextButton) end
        end
      end)

      -- WN-widest (TASK-044; DESIGN.md What's New Card, LOC-006): the What's new card's texts stay
      -- inside it, apart, above the buttons, which fit their texts. TASK-055 (1.3.2): the card is 420
      -- wide, the news in a 366-unit column (the scroll bar right of it, inside the 20 edge) that
      -- scrolls once the card would pass 600; checked with 1.5.0's, 1.4.0's and 1.3.3's news, 1.3.2's and its
      -- recap (newsSeen 1.3.1: eleven items, five labels; TASK-058) and with every release's (23 items, 11 labels),
      -- on the 768-high screen.
      for _, case in ipairs({ { "1.5.2's, 1.5.1's, 1.5.0's, 1.4.0's and 1.3.3's news, 1.3.2's and its recap", "1.3.1", 16, 7 },
        { "every release's news", nil, 28, 13 } }) do
        it("WN-widest the What's new card with " .. case[1] .. ": inside, apart, in its column, the buttons fitted, on the screen", function()
          local d = db()
          d.version, d.settings.introSeen, d.settings.newsSeen = 2, true, case[2]
          boot({ db = d, login = false })
          fake.fire("ADDON_LOADED", "PlayerCodex", false)
          fake.fire("PLAYER_LOGIN")
          enter()
          local c = env.PlayerCodexWhatsNew
          assert.is_true(c:IsShown())
          local cl, cb, cr, ct = fake.rect(c)
          assert.equals(420, cr - cl)
          assert.is_true(ct - cb <= 600 + EPS, ("the card is %.1f high"):format(ct - cb))
          local sl, sb, sr, st = fake.rect(c.Scroll)
          assert.near(cl + 20, sl, EPS)
          assert.is_true(sr + 14 <= cr - 20 + EPS, "the column leaves no room for the bar")
          assert.is_true(sb >= select(4, fake.rect(c.OkayButton)) - EPS, "the news reaches the buttons")
          for _, fs in ipairs({ c.Heading, c.Version }) do
            local l, b, r = fake.rect(fs)
            assert.is_true(l >= cl + 20 - EPS and r <= cr - 20 + EPS, fs:GetText() .. " leaves the card's column")
            assert.is_true(b >= st - EPS, fs:GetText() .. " reaches the news")
          end
          assert.same({}, layout.apart(fake, { c.Heading, c.Version }))
          assert.same({}, layout.inside(fake, c.Content))
          local parts, n = {}, 0
          for _, fs in ipairs(layout.texts(c.Content)) do
            local l, _, r = fake.rect(fs)
            assert.is_true(l >= sl - EPS and r <= sr + EPS, fs:GetText() .. " leaves the 366-unit column")
            parts[#parts + 1] = fs
            n = n + 1
          end
          assert.equals(2 * case[3] + case[4], n) -- each item's two lines and each label
          assert.same({}, layout.apart(fake, parts))
          local bar = c.Scroll.ScrollBar
          if bar:IsShown() then
            local bl, bb, br, bt = fake.rect(bar)
            assert.is_true(bl >= sr - EPS and br <= cr - 20 + EPS and bb >= cb and bt <= ct, "the bar outside the card")
          end
          for _, b in ipairs({ c.OkayButton, c.TourButton }) do
            local l, bb, r, t = fake.rect(b)
            assert.is_true(l >= cl and r <= cr and bb >= cb and t <= ct, b:GetText() .. " outside the card")
          end
          buttonsFit({ c.OkayButton, c.TourButton })
          local xl, xb, xr, xt = fake.rect(env.UIParent)
          assert.is_true(cl >= xl - EPS and cr <= xr + EPS and cb >= xb - EPS and ct <= xt + EPS,
            ("the card %.1f high leaves the %.1f-high screen"):format(ct - cb, xt - xb))
        end)
      end
    end)

    -- CF-widest (TASK-053; DESIGN.md Conflict Page, LOC-006): a conflict page with the longest name
    -- and comments: inside, apart, the comments cut at two lines, the buttons fitted, on the screen.
    it("CF-widest a conflict page: inside, apart, the comments at two lines, the buttons fitted", function()
      local long = ("Wwwwwwww "):rep(60)
      boot({ db = db({ [KEY] = stored({ comment = long }, 3) }) })
      assert.is_true(ns.Conflicts.Show({
        { key = KEY, name = NOTE.name, mine = { status = "positive", comment = long }, theirs = { status = "negative", comment = long } },
        { key = KEY, name = NOTE.name, mine = { status = "neutral", comment = "x" }, theirs = { status = "negative", comment = "y" } },
      }, "The Longest Guild Namexy"))
      local c = env.PlayerCodexConflicts
      local cl, cb, cr, ct = fake.rect(c)
      assert.equals(420, cr - cl)
      assert.same({}, layout.inside(fake, c))
      for _, l in ipairs({ c.Mine, c.Theirs }) do
        assert.is_true(fake.textLayout(l.Comment).lines <= 2)
        local lo, _, ro = fake.rect(l.Comment)
        assert.is_true(lo >= cl + 20 - EPS and ro <= cr - 20 + EPS)
      end
      local parts = { c.Name, c.Mine.Label, c.Mine.Word, c.Mine.Comment, c.Theirs.Label, c.Theirs.Word, c.Theirs.Comment,
        c.RatingLabel, c.NoteLabel, c.RatingMine, c.RatingTheirs, c.NoteMine, c.NoteTheirs, c.NextButton, c.SkipButton }
      assert.same({}, layout.apart(fake, parts))
      for _, b in ipairs({ c.NextButton, c.SkipButton }) do
        assert.near(math.max(84, b:GetTextWidth() + 40), b:GetWidth(), 1e-9)
      end
      local sl, sb, sr, st = fake.rect(env.UIParent)
      assert.is_true(cl >= sl - EPS and cr <= sr + EPS and cb >= sb - EPS and ct <= st + EPS)
    end)

    -- RC-widest (TASK-051; DESIGN.md Rate Card, LOC-006): the rate card with five rows of the
    -- longest names and details: its texts in the 380-unit column of its 420-unit frame, inside,
    -- apart, the name and details each cut on one line, the buttons fitted to their texts, the
    -- card on the screen.
    it("RC-widest the rate card with five rows: inside, apart, cut on one line, the buttons fitted", function()
      boot({ db = db() })
      for i = 1, 5 do
        local key = "p" .. i
        ns.GroupWatch.Roster("party", { [key] = { name = ("W"):rep(12) .. " " .. ("W"):rep(11) .. i, class = "WARRIOR",
          race = "Highmountain Tauren", level = 60, guild = "The Longest Guild Namexy" } })
        ns.GroupWatch.Kicked(key)
        ns.GroupWatch.Roster("party", {})
      end
      assert.is_true(ns.RateCard.Open("p1"))
      local c = env.PlayerCodexRateCard
      local cl, cb, cr, ct = fake.rect(c)
      assert.equals(420, cr - cl)
      assert.same({}, layout.inside(fake, c))
      local parts = { c.CancelButton, c.SaveButton }
      local rows = 0
      for _, row in ipairs(c.Rows) do
        if row:IsShown() then
          rows = rows + 1
          for _, fs in ipairs({ row.Name, row.Details }) do
            local l, _, r = fake.rect(fs)
            assert.is_true(l >= cl + 20 - EPS and r <= cr - 20 + EPS, fs:GetText() .. " leaves the 380-unit column")
            assert.equals(1, fake.textLayout(fs).lines)
            parts[#parts + 1] = fs
          end
          for _, b in ipairs(row.Statuses) do parts[#parts + 1] = b end
          parts[#parts + 1] = row.NoteButton
          local l, _, r = fake.rect(row.NoteButton)
          assert.is_true(l >= cl + 20 - EPS and r <= cr - 20 + EPS, "Note leaves the column")
          assert.near(math.max(84, row.NoteButton:GetTextWidth() + 40), row.NoteButton:GetWidth(), 1e-9)
        end
      end
      assert.equals(5, rows)
      local hl, hb, hr = fake.rect(c.Heading)
      assert.is_true(hr <= cr - 20 + EPS and hl >= cl + 20 - EPS)
      parts[#parts + 1] = c.Heading
      assert.same({}, layout.apart(fake, parts))
      for _, b in ipairs({ c.CancelButton, c.SaveButton }) do
        assert.near(math.max(84, b:GetTextWidth() + 40), b:GetWidth(), 1e-9)
        local l, _, r = fake.rect(b)
        assert.is_true(l >= cl + 12 - EPS and r <= cr - 12 + EPS, b:GetText() .. " leaves the card")
      end
      local sl, sb, sr, st = fake.rect(env.UIParent)
      assert.is_true(cl >= sl - EPS and cr <= sr + EPS and cb >= sb - EPS and ct <= st + EPS,
        ("the card %.1f high leaves the %.1f-high screen"):format(ct - cb, st - sb))
    end)

    -- RC-party-widest (TASK-054, 1.3.1): the party card, four members of the longest names, under its
    -- own heading: the heading in the column, wrapped if it must, apart from the rows under it.
    it("RC-party-widest the party card with four rows: the heading in the column, apart from the rows", function()
      boot({ db = db() })
      local members = {}
      for i = 1, 4 do
        members["p" .. i] = { name = ("W"):rep(12) .. " " .. ("W"):rep(11) .. i, class = "WARRIOR",
          race = "Highmountain Tauren", level = 60, guild = "The Longest Guild Namexy" }
      end
      ns.GroupWatch.Roster("party", members)
      ns.GroupWatch.Kicked("p1")
      assert.equals(1, ns.GroupWatch.Roster("none", {})[1].party)
      assert.is_true(ns.RateCard.OpenParty(1))
      local c = env.PlayerCodexRateCard
      local cl, cb, cr, ct = fake.rect(c)
      assert.same({}, layout.inside(fake, c))
      local hl, _, hr = fake.rect(c.Heading)
      assert.is_true(hr <= cr - 20 + EPS and hl >= cl + 20 - EPS, c.Heading:GetText() .. " leaves the column")
      local parts = { c.Heading, c.CancelButton, c.SaveButton }
      local rows = 0
      for _, row in ipairs(c.Rows) do
        if row:IsShown() then
          rows = rows + 1
          parts[#parts + 1] = row.Name
          parts[#parts + 1] = row.NoteButton
        end
      end
      assert.equals(4, rows)
      assert.same({}, layout.apart(fake, parts))
      local sl, sb, sr, st = fake.rect(env.UIParent)
      assert.is_true(cl >= sl - EPS and cr <= sr + EPS and cb >= sb - EPS and ct <= st + EPS)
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

  -- TASK-040: an overlong "Import" grows the button to its text and moves it under the dropdown,
  -- 8 under its art at the art's left edge; the "?" sentence (no source loaded) wraps under it.
  it("LS2 settings: a long label is cut at two lines, the import button grows and moves under the dropdown, the reason wraps", function()
    local twelve = ("Zeige die Statussymbole "):rep(8)
    local overrides = {
      ["Show ratings in chat"] = twelve,
      ["Paused while Blizzard restricts addons."] = ("Pausiert solange Blizzard "):rep(3),
      ["Import"] = ("Importieren "):rep(4),
      ["To import from other addons, they need to be active in the game during the import."] =
        ("Andere Addons muessen beim Import aktiv sein. "):rep(9), -- the wrapped Import is 1 lower since it clears the art
    }
    for _, generic in ipairs({ false, true }) do
      load(overrides, { db = db() })
      if generic then fake.fire("ADDON_RESTRICTION_STATE_CHANGED", T.PvPMatch, State.Activating) end
      fake.settings.open()
      fake.settings.select(fake.settings.added[1])
      local f = fake.settings.current.frame
      assert.same({ 2, true }, shape(fake.text(twelve)))
      local button, dropdown = env.PlayerCodexSettingsImport, env.PlayerCodexSettingsImportSource
      assert.near(button:GetTextWidth() + 40, button:GetWidth(), 1e-9)
      assert.is_true(right(fake, env.PlayerCodexSettingsImportHelp) + 12 + button:GetWidth() > left(fake, f) + 651 - 16)
      assert.near(bottom(fake, dropdown.Background) - 8, top(fake, button), EPS) -- 8 under the art
      assert.near(left(fake, dropdown.Background), left(fake, button), EPS) -- at the art's left edge
      local block = button:GetParent()
      assert.is_true(top(fake, block.Reason) <= bottom(fake, button) - 6 + EPS)
      if not generic then assert.is_true(fake.textLayout(block.Reason).lines > 1) end -- the "?" sentence wraps
      -- 1.1.0's fifth toggle makes this column scroll: the block is read scrolled to the bottom
      local sc = env.PlayerCodexSettingsScroll
      sc:SetVerticalScroll(sc:GetVerticalScrollRange())
      assert.same({}, layout.inside(fake, block))
      assert.same({}, layout.apart(fake, block))
      sc:SetVerticalScroll(0)
      assert.same({}, layout.inside(fake, fake.text(twelve)))
      assert.same({}, layout.apart(fake, { block.Label, dropdown, env.PlayerCodexSettingsImportHelp, button, block.Reason }))
    end
  end)

  -- OB-settings-layout (TASK-038): an overlong "Show the tour" grows the button to the column
  -- less two insets, never past the gutter.
  it("OB-settings-layout an overlong Show the tour: the button as wide as the column less 32, at x 16", function()
    load({ ["Show the tour"] = LONG }, { db = db() })
    fake.settings.open()
    fake.settings.select(fake.settings.added[1])
    local b, column = env.PlayerCodexSettingsTour, env.PlayerCodexSettingsScroll:GetScrollChild()
    assert.is_true(b:GetTextWidth() + 40 > 651 - 32)
    assert.equals(651 - 32, b:GetWidth())
    assert.near(16, left(fake, b) - left(fake, column), EPS)
    assert.near(left(fake, column) + 651 - 16, right(fake, b), EPS)
  end)

  -- 1.5.0 (TASK-058): "Report a bug…" beside "Show the tour" while the row fits the column less two insets, else
  -- under it, 12 down at x 16, and the import block 16 under it.
  it("BR-settings-layout Report a bug… beside Show the tour, and under it when the row would pass the column", function()
    load({ ["Show the tour"] = "Rundgang anzeigen", ["Report a bug…"] = "Fehler melden…" }, { db = db() })
    fake.settings.open()
    fake.settings.select(fake.settings.added[1])
    local t, r, column = env.PlayerCodexSettingsTour, env.PlayerCodexSettingsReport, env.PlayerCodexSettingsScroll:GetScrollChild()
    assert.near(right(fake, t) + 8, left(fake, r), EPS)
    assert.near(top(fake, t), top(fake, r), EPS)
    assert.is_true(right(fake, r) <= left(fake, column) + 651 - 16 + EPS)
    load({ ["Report a bug…"] = ("Fehlerbericht "):rep(30) }, { db = db() })
    fake.settings.open()
    fake.settings.select(fake.settings.added[1])
    t, r, column = env.PlayerCodexSettingsTour, env.PlayerCodexSettingsReport, env.PlayerCodexSettingsScroll:GetScrollChild()
    local block = env.PlayerCodexSettingsImport:GetParent()
    assert.equals(651 - 32, r:GetWidth())
    assert.near(16, left(fake, r) - left(fake, column), EPS)
    assert.near(bottom(fake, t) - 12, top(fake, r), EPS)
    assert.near(bottom(fake, r) - 16, top(fake, block), EPS)
    assert.same({}, layout.apart(fake, { t, r, block }))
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
    assert.is_true(f:GetHeight() > 316)
    -- the grown window holds the empty state exactly: its last part 12 above the inset's bottom
    assert.is_true(within(fake, f.Import, f.Empty))
    assert.near(bottom(fake, f.Inset) + 12, bottom(fake, f.Import), EPS)
  end)
end)

-------------------------------------------------------------------------------
-- English keeps DESIGN's sizes (the growth is only for a long translation).
-------------------------------------------------------------------------------
describe("English sizes", function()
  it("LL3 the empty list stays 316 high and the strip 20, with an import source, locked or not", function()
    local ns, env, fake = ui.load({ db = db(), globals = { CharacterNotesDB = characterNotes(42),
      time = function() return NOW end } })
    fake.addons.CharacterNotes = true
    ns.ListWindow.Open()
    local f = env.PlayerCodexListWindow
    assert.is_true(f.Import:IsVisible())
    assert.is_true(f.Import.Button:IsVisible())
    assert.equals(316, f:GetHeight())
    fake.changeRestriction(env.Enum.AddOnRestrictionType.PvPMatch, true)
    fake.flush()
    assert.equals(316, f:GetHeight())
    assert.equals(20, f.Strip:GetHeight())
    assert.same({}, layout.inside(fake, f))
    assert.same({}, layout.apart(fake, f))
  end)

  -- DESIGN.md Buttons (TASK-040): the settings "Import" button is FitToText, at least 84, 12 after
  -- the "?" on the dropdown's row. The model draws "Import" 39.6 wide (6 x 0.55 x 12), so the
  -- minimum holds in English; the real Friz Quadrata width decides in game (checklist).
  it("LS4 a short import label keeps DESIGN's 84", function()
    local strings = copy(layout.profiles()[1].strings)
    strings["Import"] = "Imp"
    local _, env, fake = layout.load({ name = "short", locale = "deDE", strings = strings }, { db = db() })
    fake.settings.open()
    fake.settings.select(fake.settings.added[1])
    assert.equals(84, env.PlayerCodexSettingsImport:GetWidth())
  end)

  it("LS2 the import button fits the English label, at least 84, on the row 12 after the \"?\"", function()
    local _, env, fake = ui.load({ db = db() })
    fake.settings.open()
    fake.settings.select(fake.settings.added[1])
    local b = env.PlayerCodexSettingsImport
    assert.equals(math.max(84, b:GetTextWidth() + 40), b:GetWidth())
    assert.equals(84, b:GetWidth())
    assert.near(right(fake, env.PlayerCodexSettingsImportHelp) + 12, left(fake, b), EPS)
    -- 1.3.0's seventh toggle makes the English column scroll too (619 in a 601 canvas): the block is read
    -- scrolled to the bottom, the rest at the top
    local sc = env.PlayerCodexSettingsScroll
    assert.is_true(sc:GetVerticalScrollRange() > 0)
    sc:SetVerticalScroll(sc:GetVerticalScrollRange())
    assert.same({}, layout.inside(fake, b:GetParent()))
    sc:SetVerticalScroll(0)
    assert.same({}, layout.inside(fake, fake.text("Show ratings in chat")))
  end)
end)

-- TASK-027 (LFG-010..012, LFG-014; DESIGN.md Group Finder): Forever's browse rows and the
-- Player Codex tooltip in every profile, with the word only and with both, the widest own word
-- (12 CJK letters) for leader and member, through the fake Blizzard_GroupFinder_VanillaStyle.
local lfg = require("spec.helpers.lfg_forever")
for _, P in ipairs(layout.profiles()) do
  describe("Group Finder layouts in " .. P.name, function()
    local WIDEST = ("\231\149\140"):rep(12)
    local LONG = { "Thrallicaxyz Doomhammerxyz", "Garroshxyzab Hellscreamxy" } -- 12 + 12 letters
    local ns, env, fake, F
    local function boot(mode, notes)
      ns, env, fake = layout.load(P, { db = { version = 1, client = "forever", notes = notes } })
      F = lfg.install(fake, env)
      F.load()
      fake.flush()
      style.set(ns, mode[2], mode[3])
      style.custom(ns, { positive = WIDEST, neutral = WIDEST, negative = WIDEST })
    end
    local function n(status, comment)
      return { name = "x", status = status, comment = comment or "", created = 1, updated = 1, source = "codex" }
    end
    local function result(names, extra)
      local members = {}
      for i, name in ipairs(names) do members[i] = { name = name, classFilename = "MAGE", level = 60, isLeader = i == 1 } end
      local r = { leaderName = names[1], numMembers = #names, members = members }
      for k, v in pairs(extra or {}) do r[k] = v end
      return r
    end

    for _, mode in ipairs({ style.MODES[2], style.MODES[3] }) do
      for _, shape in ipairs({ { "a group row", { LONG[1], LONG[2] } }, { "a solo row", { LONG[1] } },
        { "a member-only row", { "Unnotedxyzab Leaderxyzabc", LONG[2] } } }) do
        it("FL-widest " .. shape[1] .. ", " .. mode[1] .. ": the line ends by Blizzard's longest, the slot in 40%, clear of DataDisplay", function()
          boot(mode, { ["thrallicaxyz doomhammerxyz"] = n("negative"), ["garroshxyzab hellscreamxy"] = n("positive") })
          F.results[1] = result(shape[2], { discord = true, newPlayerFriendly = true })
          assert.is_true(ns.Store.SetSetting("lfgNotes", false))
          local row = F.row(1) -- Blizzard's own line: the longest name at its cap
          local blizzardEnd, nameEnd = right(fake, row.NewPlayerFriendlyIcon), right(fake, row.Name)
          assert.is_true(ns.Store.SetSetting("lfgNotes", true))
          F.update(row)
          local ours = {}
          for i, r in ipairs({ row:GetRegions() }) do
            if i > 7 and r:IsShown() then ours[#ours + 1] = r end
          end
          assert.is_true(#ours >= 1)
          local room, slotLeft, slotRight = 200 - 16 - 4 - 20 - 1, math.huge, -math.huge
          for _, r in ipairs(ours) do
            local l, _, rr = layout.drawn(fake, r)
            slotLeft, slotRight = math.min(slotLeft, l), math.max(slotRight, rr)
          end
          assert.is_true(slotRight - slotLeft <= 0.4 * room + EPS)
          assert.is_true(right(fake, row.NewPlayerFriendlyIcon) <= blizzardEnd + EPS)
          assert.is_true(right(fake, row.Name) <= nameEnd + EPS)
          assert.is_true(slotRight <= left(fake, row.Name) + EPS)
          for _, r in ipairs(ours) do assert.same({}, layout.apart(fake, { r, row.DataDisplay })) end
        end)
      end

      -- ActivityName (Browse.xml:187-190) is counter-anchored: where Blizzard's unshifted layout puts it,
      -- so the widest text Blizzard's own layout fits left of the role icons (104 from DataDisplay's
      -- right: PRD-LFG-REQ-012) still ends there with our slot in front of the name.
      for _, activity in ipairs({ "Scarlet Monastery - Graveyard and the Catacombs", "4 activities listed here" }) do
        for _, shape in ipairs({ { "a group row", { LONG[1], LONG[2] } }, { "a solo row", { LONG[1] } } }) do
          it("FL-activity " .. shape[1] .. ", " .. mode[1] .. ", " .. activity:sub(1, 12) .. ": stays where Blizzard puts it, left of the role icons", function()
            boot(mode, { ["thrallicaxyz doomhammerxyz"] = n("negative"), ["garroshxyzab hellscreamxy"] = n("positive") })
            local extra = { discord = true, newPlayerFriendly = true }
            assert.is_true(ns.Store.SetSetting("lfgNotes", false))
            local row, icons, fits
            for k = #activity, 1, -1 do -- the longest start of the text Blizzard's own line still fits
              extra.activity = activity:sub(1, k)
              F.results[1] = result(shape[2], extra)
              row = row or F.row(1)
              F.update(row)
              icons = right(fake, row.DataDisplay) - 104
              if select(3, layout.drawn(fake, row.ActivityName)) <= icons then fits = k break end
            end
            assert.is_true(fits ~= nil and fits >= 4)
            local bl, bb, br, bt = layout.drawn(fake, row.ActivityName)
            assert.is_true(ns.Store.SetSetting("lfgNotes", true))
            F.update(row)
            local ours = 0
            for i, r in ipairs({ row:GetRegions() }) do
              if i > 7 and r:IsShown() then ours = ours + 1 end
            end
            assert.is_true(ours >= 1)
            local al, ab, ar, at = layout.drawn(fake, row.ActivityName)
            for i, v in ipairs({ al, ab, ar, at }) do assert.is_true(math.abs(v - ({ bl, bb, br, bt })[i]) < EPS) end
            assert.is_true(ar <= icons + EPS)
          end)
        end
      end

      it("FT-widest " .. mode[1] .. ": the tooltip stays 268 wide, the leader tag, the widest word and and %d more", function()
        local notes, names = {}, {}
        for i = 1, 7 do
          names[i] = ("Playerxyz%02d Surnamexyzab"):format(i)
          notes[names[i]:lower()] = n("negative", ("A long comment about a player we met in Warsong Gulch. "):rep(3))
        end
        boot(mode, notes)
        F.results[1] = result(names)
        F.hover(F.row(1))
        local tip = env.PlayerCodexGroupTooltip
        local width, problems = layout.tooltip(fake, 268, tip)
        assert.same({}, problems)
        assert.equals(268, width)
        assert.is_truthy(tip.lines[2][1]:find(ns.L["leader"], 1, true))
        assert.is_truthy(tip.lines[3][1]:find(WIDEST, 1, true))
        assert.equals(ns.Locale.plural(2, "and %d more"), tip.lines[12][1])
      end)
    end
  end)
end

-- TASK-028 (LFG-010..012, LFG-014, LFG-022..025; DESIGN.md Group Finder): Retail's search row,
-- applicant row and the lines we add to GameTooltip in every profile, with the word only and with
-- both and the widest own word (12 CJK letters), through the fake Blizzard_GroupFinder LFGList.
local lfgRetail = require("spec.helpers.lfg_retail")
for _, P in ipairs(layout.profiles()) do
  describe("Retail Group Finder layouts in " .. P.name, function()
    local WIDEST = ("\231\149\140"):rep(12)
    local TITLE = ("Chill M+ keys, no leavers, all welcome "):rep(2)
    local COMMENT = ("A long comment about a player we met in Warsong Gulch. "):rep(6):sub(1, 300)
    local ns, env, fake, F
    local function boot(mode, notes)
      ns, env, fake = layout.load(P, { client = "retail", db = { version = 1, client = "retail", notes = notes } })
      F = lfgRetail.install(fake, env)
      F.load()
      fake.flush()
      style.set(ns, mode[2], mode[3])
      style.custom(ns, { positive = WIDEST, neutral = WIDEST, negative = WIDEST })
    end
    local function n(status, comment)
      return { name = "x", status = status, comment = comment or "", created = 1, updated = 1, source = "codex" }
    end
    -- Our shown regions on a frame (they follow the regions Blizzard's template made) and their span.
    local function ours(frame, before)
      local out, l, r = {}, math.huge, -math.huge
      for i, region in ipairs({ frame:GetRegions() }) do
        if i > before and region:IsShown() then
          out[#out + 1] = region
          local a, _, b = layout.drawn(fake, region)
          l, r = math.min(l, a), math.max(r, b)
        end
      end
      return out, l, r
    end

    for _, mode in ipairs({ style.MODES[2], style.MODES[3] }) do
      it("RL-widest the longest title, " .. mode[1] .. ": listed, with voice, applied and both, the slot ends by 10 + the cap, clear of DataDisplay", function()
        boot(mode, { ["thrallica-silvermoon"] = n("negative") })
        for _, c in ipairs({ { {}, 176, 176 }, { { voice = true }, 176, 154 }, { { appStatus = "applied" }, 165, 165 },
          { { voice = true, appStatus = "applied" }, 165, 143 } }) do
          local r = { name = TITLE, leaderName = "Thrallica-Silvermoon", numMembers = 1,
            members = { { name = "Thrallica-Silvermoon", isLeader = true } } }
          for k, v in pairs(c[1]) do r[k] = v end
          F.results[1] = r
          assert.is_true(ns.Store.SetSetting("lfgNotes", false))
          local row = F.row(1)
          local under = { fake.rect(row.ActivityName) } -- Blizzard's line under the title
          assert.is_true(ns.Store.SetSetting("lfgNotes", true))
          F.update(row)
          assert.same(under, { fake.rect(row.ActivityName) })
          local regions, l, rr = ours(row, lfgRetail.ROW_REGIONS)
          assert.is_true(#regions >= 1)
          assert.is_true(rr <= left(fake, row) + 10 + c[2] + EPS)
          assert.is_true(rr - l <= 0.4 * c[3] + EPS)
          assert.is_true(l >= right(fake, row.VoiceChat:IsShown() and row.VoiceChat or row.Name) - EPS)
          for _, region in ipairs(regions) do
            if row.DataDisplay:IsShown() then assert.same({}, layout.apart(fake, { region, row.DataDisplay })) end
          end
        end
      end)

      it("RL-widest the applicant row with the leaver and friend icons, " .. mode[1] .. ": nothing reaches the role icons at 104", function()
        boot(mode, { ["jaina-silvermoon"] = n("neutral") })
        F.applicants[3] = { members = { { name = "Jaina-Silvermoon", isLeaver = true, relationship = "friend" } } }
        local m = F.applicant(3).Members[1]
        local regions, l, rr = ours(m, lfgRetail.MEMBER_REGIONS)
        assert.is_true(#regions >= 1)
        assert.is_true(rr - l <= 0.4 * (95 - 37) + EPS)
        assert.is_true(rr <= left(fake, m.Name) + EPS)
        assert.is_true(right(fake, m.Name) <= left(fake, m) + 95 + EPS)
        for _, region in ipairs(regions) do
          assert.same({}, layout.apart(fake, { region, m.RoleIcon1, m.FriendIcon }))
        end
        assert.same({}, layout.apart(fake, { m.Name, m.RoleIcon1 }))
      end)

      it("RT-widest " .. mode[1] .. ": our search lines and the applicant note block wrap within 268 and widen nothing past it", function()
        local notes, members = { ["jaina-silvermoon"] = n("neutral", COMMENT) }, {}
        for i = 1, 7 do
          local name = ("Playerxyz%02d-Silvermoon"):format(i)
          notes[name:lower()] = n("negative", COMMENT)
          members[i] = { name = name, isLeader = i == 1 }
        end
        boot(mode, notes)
        F.results[1] = { name = TITLE, leaderName = members[1].name, numMembers = 7, members = members }
        F.applicants[3] = { members = { { name = "Jaina-Silvermoon" } } }
        local row, m = F.row(1), F.applicant(3).Members[1]
        for _, target in ipairs({ row, m }) do
          assert.is_true(ns.Store.SetSetting("lfgNotes", false))
          fake.hover(target)
          local own = layout.tooltip(fake)
          fake.hover(nil)
          assert.is_true(ns.Store.SetSetting("lfgNotes", true))
          fake.hover(target)
          local width, problems = layout.tooltip(fake, 268)
          assert.same({}, problems)
          assert.is_true(width <= math.max(own, 268) + EPS)
          fake.hover(nil)
        end
        fake.hover(row)
        local lines = fake.tooltip.lines
        local first = #lines - 11 -- the logo line: then 5 x 2 lines and "and %d more"
        assert.is_truthy(lines[first + 1][1]:find(ns.L["leader"], 1, true))
        assert.is_truthy(lines[first + 2][1]:find(WIDEST, 1, true))
        assert.equals(ns.Locale.plural(2, "and %d more"), lines[#lines][1])
      end)
    end
  end)
end

-- TASK-035: the /who rows on both clients (DESIGN.md Player Lists): the slot within 40% of the
-- name's room (Forever: also before the invite button), never empty, overlapping nothing of
-- Blizzard's; our own hover tooltip at most 268 wide.
local who = require("spec.helpers.who")
for _, P in ipairs(layout.profiles()) do
  describe("/who list layouts in " .. P.name, function()
    local WIDEST = ("\231\149\140"):rep(12)
    local COMMENT = ("A long comment about a player we met in Warsong Gulch. "):rep(6):sub(1, 300)
    local NAMES = {
      forever = { "Thrallica Doomhammer", "Thrallicaxyz Doomhammerxyz", "Thrallicaxyzabc Doomhammerxyz" },
      retail = { "Thrallica", "Thrallicaxyz-Shatteredhalls" },
    }
    local ns, env, fake, W
    local function n(status)
      return { name = "x", status = status, comment = COMMENT, created = 1, updated = 1, source = "codex" }
    end
    local function boot(client, mode)
      local notes = {}
      for _, name in ipairs(NAMES[client]) do
        local key = client == "forever" and name:lower() or name:lower()
        if client == "retail" and not key:find("-", 1, true) then key = key .. "-argentdawn" end
        notes[key] = n("negative")
      end
      ns, env, fake = layout.load(P, { client = client, db = { version = 1, client = client, notes = notes } })
      if client == "forever" then
        local F = lfg.install(fake, env)
        F.load()
        W = F.who
      else
        W = who.install(fake, env)
        W.load()
      end
      fake.flush()
      style.set(ns, mode[2], mode[3])
      style.custom(ns, { positive = WIDEST, neutral = WIDEST, negative = WIDEST })
      for i, name in ipairs(NAMES[client]) do
        W.results[i] = { fullName = name, level = 60, classStr = "Warrior", area = "Orgrimmar", raceStr = "Orc",
          fullGuildName = "Iron Horde", filename = "WARRIOR" }
      end
      W.update()
    end
    local function L(w) return (fake.rect(w)) end
    local function R(w) return (select(3, fake.rect(w))) end
    -- Our shown regions on a row (after Blizzard's) and their span.
    local function ours(client, row)
      local out, l, r = {}, math.huge, -math.huge
      local all = { row:GetRegions() }
      for i = who.REGIONS[client] + 1, #all do
        local region = all[i]
        if region:IsShown() then
          out[#out + 1] = region
          local a, _, b = layout.drawn(fake, region)
          l, r = math.min(l, a), math.max(r, b)
        end
      end
      return out, l, r, all[who.REGIONS[client] + 1], all[who.REGIONS[client] + 2]
    end

    for _, mode in ipairs({ style.MODES[2], style.MODES[3] }) do
      it("WH-budget Forever, " .. mode[1] .. ": within 40% of the name and before the invite button, never empty", function()
        boot("forever", mode)
        for i = 1, #NAMES.forever do
          local row = W.row(i)
          local regions, l, r, tex, txt = ours("forever", row)
          local start = L(row.Name) + row.Name:GetStringWidth() + 4
          local room = math.min(0.4 * (R(row.Name) - L(row.Name)), L(row.InviteButton) - 4 - start)
          if room < 16 then
            assert.equals(0, #regions, NAMES.forever[i])
          else
            assert.is_true(#regions >= 1, NAMES.forever[i])
            assert.is_true(r - l <= room + EPS, NAMES.forever[i])
            assert.is_true(l >= start - EPS)
            if not txt:IsShown() then
              assert.is_true(tex:IsShown())
              assert.same({ 16, 16 }, { tex:GetSize() })
            end
            -- with the icon on a word is whole beside it or not there (owner, 2026-12-05); never cut
            if mode[2] and txt:IsShown() then assert.equals(WIDEST, txt:GetText(), NAMES.forever[i]) end
          end
        end
      end)

      it("WH-budget Retail, " .. mode[1] .. ": within 40% of the name, the name keeps the rest, never empty", function()
        boot("retail", mode)
        for i = 1, #NAMES.retail do
          local row = W.row(i)
          local regions, l, r, tex, txt = ours("retail", row)
          assert.is_true(#regions >= 1)
          assert.is_true(r - l <= 0.4 * 106 + EPS)
          assert.is_true(math.abs(row.Name:GetWidth() - (106 - (r - l) - 4)) < EPS)
          if not txt:IsShown() then
            assert.is_true(tex:IsShown())
            assert.same({ 13, 13 }, { tex:GetSize() })
          end
          if mode[2] then
            -- the icon on: the 12 CJK letters never fit the 40% beside it, so the icon shows alone and
            -- the name keeps the rest of its width (owner, 2026-12-05)
            assert.is_false(txt:IsShown(), NAMES.retail[i])
            assert.is_true(tex:IsShown())
            assert.is_true(math.abs((r - l) - 13) < EPS, NAMES.retail[i])
            assert.is_true(math.abs(row.Name:GetWidth() - (106 - 13 - 4)) < EPS, NAMES.retail[i])
          elseif txt:IsShown() then
            -- the icon off: the cut-word rule stays (a word cut at whole letters, ending in the ellipsis)
            assert.equals("\226\128\166", txt:GetText():sub(-3), NAMES.retail[i])
          end
        end
      end)

      it("WH-widest Forever, " .. mode[1] .. ": nothing of ours reaches the invite button or the lines under the name", function()
        boot("forever", mode)
        for i = 1, #NAMES.forever do
          local row = W.row(i)
          local regions = ours("forever", row)
          for _, region in ipairs(regions) do
            local _, b, r = layout.drawn(fake, region)
            assert.is_true(r <= L(row.InviteButton) - 4 + EPS)
            assert.is_true(b >= select(4, fake.rect(row.Level)) - EPS) -- Level's line, 6 under the name's
            assert.same({}, layout.apart(fake, { region, row.Level, row.InviteButton }))
          end
        end
      end)

      it("WH-widest Retail, " .. mode[1] .. ": the name and slot end where the name column ended, apart from the rest", function()
        boot("retail", mode)
        for i = 1, #NAMES.retail do
          local row = W.row(i)
          local regions = ours("retail", row)
          assert.is_true(math.abs(R(row.Name) - (L(row) + 112)) < EPS)
          for _, region in ipairs(regions) do
            assert.is_true(select(3, layout.drawn(fake, region)) <= L(row.Name) + EPS)
            assert.same({}, layout.apart(fake, { region, row.Name, row.Variable, row.Level, row.Class }))
          end
        end
      end)

      it("WH-widest our own tooltip on both clients: at most 268 wide, its lines wrapping", function()
        for _, client in ipairs({ "forever", "retail" }) do
          boot(client, mode)
          local row = W.row(client == "forever" and 2 or 1)
          fake.hover(row)
          assert.is_true(fake.tooltip:IsOwned(row))
          assert.is_true(fake.tooltip.lines[1].wrap)
          local width, problems = layout.tooltip(fake, MAX_TOOLTIP)
          assert.same({}, problems)
          assert.is_true(width <= MAX_TOOLTIP + EPS)
          fake.hover(nil)
        end
      end)
    end
  end)
end

-- TASK-037: the guild member list (DESIGN.md Player Lists): in the roster view the status icon alone
-- at 13 (12 for a member on the mobile app, whose presence icon narrows the gap to 16) stays in
-- the 18-unit gap between the class icon and the name with 2 clear on each side,
-- whatever the marker choices and the longest name; nothing of Blizzard's on the row moves; the
-- compact view gets no slot; our own tooltip at most 268 wide.
local communities = require("spec.helpers.communities")
for _, P in ipairs(layout.profiles()) do
  describe("guild member list layouts in " .. P.name, function()
    local WIDEST = ("\231\149\140"):rep(12)
    local NAMES = { forever = "Thrallicaxyz Doomhammerxyz", retail = "Thrallicaxyz-Shatteredhalls" }
    local SHORT = { forever = "Ta Do", retail = "Ta" }
    local KEYS = { forever = { "thrallicaxyz doomhammerxyz", "ta do" }, retail = { "thrallicaxyz-shatteredhalls", "ta-argentdawn" } }
    local ns, env, fake, C
    local function boot(client, mode, on, extra)
      local notes = {}
      for _, key in ipairs(KEYS[client]) do
        notes[key] = { name = "x", status = "negative", comment = ("A long comment. "):rep(20), created = 1, updated = 1,
          source = "codex" }
      end
      ns, env, fake = layout.load(P, { client = client, db = { version = 1, client = client, notes = notes } })
      C = communities.install(fake, env)
      C.load()
      fake.flush()
      style.set(ns, mode[2], mode[3])
      style.custom(ns, { positive = WIDEST, neutral = WIDEST, negative = WIDEST })
      if not on then ns.Store.SetSetting("listMarkers", false) end
      C.members = {}
      for i, name in ipairs({ NAMES[client], SHORT[client] }) do
        local m = { name = name, classID = 1, race = 2, level = 60, presence = communities.PRESENCE.Online, zone = "Orgrimmar",
          guildRank = "Member" }
        for k, v in pairs(extra or {}) do m[k] = v end
        C.members[i] = m
      end
      C.open("roster")
    end
    local function L(w) return (fake.rect(w)) end
    local function R(w) return (select(3, fake.rect(w))) end
    local function rects(row)
      local nf = row.NameFrame
      local out = {}
      for k, r in pairs({ Level = row.Level, Class = row.Class, NameFrame = nf, PresenceIcon = nf.PresenceIcon, Name = nf.Name,
        RankIcon = nf.RankIcon, Zone = row.Zone, Rank = row.Rank, Note = row.Note }) do
        out[k] = { { fake.rect(r) }, r:IsShown() }
      end
      return out
    end
    -- case: name, member fields, the icon's size, what ends the gap on the right (a member on the mobile app has
    -- the presence icon 2 left of the name frame, so the gap is 16 and the icon 12)
    local CASES = { { "online", nil, 13 }, { "away", { presence = communities.PRESENCE.Away }, 13 }, { "a rank icon", { role = 2 }, 13 },
      { "on the mobile app", { presence = communities.PRESENCE.OnlineMobile }, 12, true } }

    for _, client in ipairs({ "forever", "retail" }) do
      for _, mode in ipairs(style.MODES) do
        for _, case in ipairs(CASES) do
          it(("GU-widest %s, %s, %s: the icon inside the gap, 2 clear, apart from every region; Blizzard's row unmoved"):format(
            client, mode[1], case[1]), function()
            boot(client, mode, false, case[2])
            local before = { rects(C.rows()[1]), rects(C.rows()[2]) }
            boot(client, mode, true, case[2])
            for i, row in ipairs(C.rows()) do
              local all = { row:GetRegions() }
              local tex, text = all[communities.REGIONS + 1], all[communities.REGIONS + 2]
              assert.is_true(tex:IsShown(), i)
              assert.is_false(text:IsShown(), i)
              local l, b, r, t = layout.drawn(fake, tex)
              local stop = case[4] and L(row.NameFrame.PresenceIcon) or L(row.NameFrame)
              assert.is_true(l >= R(row.Class) + 2 - 1e-6 and r <= stop - 2 + 1e-6, ("%s %s"):format(l, r))
              assert.is_true(math.abs((r - l) - case[3]) < 1e-6, ("width %s"):format(r - l))
              local _, rb, _, rt = fake.rect(row)
              assert.is_true(b >= rb - 1e-6 and t <= rt + 1e-6)
              local nf = row.NameFrame
              local list = { tex, row.Class, row.Level, nf.Name }
              if nf.PresenceIcon:IsShown() then list[#list + 1] = nf.PresenceIcon end
              if nf.RankIcon:IsShown() then list[#list + 1] = nf.RankIcon end
              assert.same({}, layout.apart(fake, list))
              assert.same(before[i], rects(row))
            end
          end)
        end
        it(("GU-widest %s, %s: the compact view gets no slot"):format(client, mode[1]), function()
          boot(client, mode, true)
          C.mode("chat")
          for _, row in ipairs(C.rows()) do
            local all = { row:GetRegions() }
            for i = communities.REGIONS + 1, #all do assert.is_false(all[i]:IsShown()) end
          end
        end)
      end

      it("GU-widest " .. client .. ": our own tooltip on a roster row whose texts fit stays at most 268 wide", function()
        boot(client, style.MODES[3], true)
        local row = C.rows()[2]
        fake.hover(row)
        assert.is_true(fake.tooltip:IsOwned(row) and fake.tooltip:IsShown())
        local width, problems = layout.tooltip(fake, 268)
        assert.same({}, problems)
        assert.is_true(width <= 268 + 1e-6)
      end)
    end
  end)
end

-- TASK-036: Recent Allies rows on both clients and Retail's card view (DESIGN.md Player Lists): the
-- slot within the smaller of 40% of the name's room and the row's free room, never empty,
-- overlapping nothing of Blizzard's and inside the row.
local allies = require("spec.helpers.recent_allies")
for _, P in ipairs(layout.profiles()) do
  describe("Recent Allies layouts in " .. P.name, function()
    local WIDEST = ("\231\149\140"):rep(12)
    local LONG = ("Thrallicaxyzabcdefghijklmnopqrs"):sub(1, 31)
    local ns, env, fake, R
    local function n() return { name = "x", status = "negative", comment = "c", created = 1, updated = 1, source = "codex" } end
    -- An ally of the client, noted, named name (Forever: with a surname).
    local function ally(client, name, classID, extra)
      local o = { name = name, fullName = client == "forever" and (name .. " Hammer") or name, realm = "Argent Dawn",
        classID = classID }
      for k, v in pairs(extra or {}) do o[k] = v end
      return R.ally(o)
    end
    local function boot(client, mode, names)
      local notes = {}
      for _, name in ipairs(names) do
        notes[client == "forever" and (name:lower() .. " hammer") or (name:lower() .. "-argentdawn")] = n()
      end
      ns, env, fake = layout.load(P, { client = client, db = { version = 1, client = client, notes = notes } })
      R = allies.install(fake, env)
      R.load()
      fake.flush()
      style.set(ns, mode[2], mode[3])
      style.custom(ns, { positive = WIDEST, neutral = WIDEST, negative = WIDEST })
    end
    local function L(w) return (fake.rect(w)) end
    local function Rt(w) return (select(3, fake.rect(w))) end
    -- Our shown regions on a row or card (after Blizzard's) and their span.
    local function ours(row, card)
      local out, l, r = {}, math.huge, -math.huge
      local all = { row:GetRegions() }
      local first = card and allies.CARD_REGIONS or allies.ROW_REGIONS
      for i = first + 1, #all do
        if all[i]:IsShown() then
          out[#out + 1] = all[i]
          local a, _, b = layout.drawn(fake, all[i])
          l, r = math.min(l, a), math.max(r, b)
        end
      end
      return out, l, r, all[first + 1], all[first + 2]
    end
    -- Class names one letter longer each (stand-ins for C_CreatureInfo, restored after).
    local GROWN = {}
    before_each(function()
      for i = 1, 40 do allies.CLASSES[100 + i] = ("W"):rep(i); GROWN[i] = 100 + i end
    end)
    after_each(function()
      for i = 1, 40 do allies.CLASSES[100 + i] = nil end
    end)
    -- The free room right of the class text on the first row (card), the lists off. The expanded
    -- card (a larger text size) has two rows that move with the name: Name's, up to TextHolder's
    -- right, and Level and Class's, Class ending at TextHolder (Templates.lua:973-1021).
    local function freeRoom(client, name, classID, card)
      ns.Store.SetSetting("listMarkers", false)
      local f
      if card then
        R.expanded = card == "expanded"
        R.allies = { ally(client, name, classID) }
        R.updateCards()
        local c = R.cards()[1]
        if R.expanded then
          f = math.min(Rt(c.TextHolder) - Rt(c.Name), Rt(c.Class) - L(c.Class) - c.Class:GetUnboundedStringWidth())
        else
          f = Rt(c.TextHolder) - Rt(c.Class)
        end
      else
        R.allies = { ally(client, name, classID) }
        R.update()
        local cls = R.rows()[1].CharacterData.Class
        f = Rt(cls) - L(cls) - cls:GetUnboundedStringWidth()
      end
      ns.Store.SetSetting("listMarkers", true)
      return f
    end
    local function draw(client, name, classID, card)
      R.allies = { ally(client, name, classID) }
      if card then R.expanded = card == "expanded"; R.updateCards(); return R.cards()[1] end
      R.update()
      return R.rows()[1]
    end
    local SURFACES = { { "forever", false, 0.4 * 150 }, { "retail", false, 0.4 * 150 }, { "retail", "card", 0.4 * 0.5 * 313 },
      { "retail", "expanded", 0.4 * 313 } }

    -- TASK-045: where the word-only slot gives way to the icon on the tightest row (12 CJK letters
    -- with the zhCN and zhTW fonts: one letter and "…" never fit the room; text.lua's measures):
    -- every list and the expanded card. The compact card's tightest room always fits one letter and
    -- "…", so there the word is cut. The cases are fixed per profile, asserted without a branch.
    local GIVES_WAY = { ["CJK (zhCN fonts)"] = true, zhCN = true, zhTW = true }
    -- The rows of a surface: the tightest a slot still draws in, one with room to spare, one between.
    local function rooms(s)
      local tight, wide, mid = nil, nil, nil
      for _, id in ipairs(GROWN) do
        local f = freeRoom(s[1], "Thrallica", id, s[2])
        -- the narrowest room a slot still draws in: the free room less the gap the chain moves
        -- by (Lists.GAP) at least the icon (16); one class letter narrower leaves none
        if f >= 16 + 4 and (not tight or f < tight[2]) then tight = { id, f } end
        if f >= 34 and f <= 54 and not mid then mid = { id, f } end
      end
      for _, id in ipairs({ 1, 2 }) do
        local f = freeRoom(s[1], "Thra", id, s[2])
        if f > 80 then wide = { id, f } end
      end
      return tight, wide, mid
    end
    -- Our slot on the first row (card) drawn for name and class id.
    local function slotAt(s, name, id)
      local regions, l, r, tex, txt = ours(draw(s[1], name, id, s[2]), s[2])
      return { regions = regions, l = l, r = r, tex = tex, txt = txt }
    end
    -- owner, 2026-12-05: with the icon on the 12 CJK letters never fit beside it (their budget is
    -- under 120), so the icon shows alone, at its size, and the room stays with the name; with the
    -- icon off the word is cut at whole letters, or gives way to the icon when not one letter fits
    local function iconAlone(slot, what)
      assert.is_true(slot.tex:IsShown(), what)
      assert.is_false(slot.txt:IsShown(), what)
      assert.is_true(math.abs((slot.r - slot.l) - 16) < EPS, what)
    end
    -- The word alone: whole, or its first letters and "…" (cut at whole letters).
    local function wordShown(slot, what)
      assert.is_false(slot.tex:IsShown(), what)
      assert.is_true(slot.txt:IsShown(), what)
      local t = slot.txt:GetText()
      assert.is_true(t == WIDEST or (t:sub(-3) == "\226\128\166" and #t > 3 and WIDEST:sub(1, #t - 3) == t:sub(1, -4)),
        what .. ": " .. t)
    end

    for _, mode in ipairs({ style.MODES[2], style.MODES[3] }) do
      for _, s in ipairs(SURFACES) do
        local label = s[1] .. (s[2] == "expanded" and " expanded card" or s[2] and " card" or " list")
        local wordOnly = not mode[2]
        local givesWay = wordOnly and GIVES_WAY[P.name] == true and s[2] ~= "card"
        local tightCheck = (givesWay or not wordOnly) and iconAlone or wordShown
        local roomCheck = wordOnly and wordShown or iconAlone
        local how = not wordOnly and "the icon alone" or givesWay and "the word gives way to the 16x16 icon"
          or "the word, cut at whole letters"
        it("RA-fit " .. label .. ", " .. mode[1] .. ": a tight row's slot is never empty (" .. how
          .. "); within 40% and the free room", function()
          boot(s[1], mode, { "Thrallica", "Thra" })
          local tight, wide, mid = rooms(s)
          assert.is_truthy(tight, "a class leaving 16 and the gap")
          assert.is_true(tight[2] < 16 + 4 + 0.55 * 16 * 1.4 + EPS, "within one letter of the narrowest")
          assert.is_truthy(wide, "a row with room to spare")
          assert.is_truthy(mid, "a class leaving 34 to 54")
          local slot = slotAt(s, "Thrallica", tight[1])
          assert.is_true(#slot.regions >= 1)
          assert.is_true(slot.r - slot.l <= tight[2] - 4 + EPS)
          assert.same({ 16, 16 }, { slot.tex:GetSize() })
          tightCheck(slot, "tight")
          slot = slotAt(s, "Thra", wide[1])
          assert.is_true(#slot.regions >= 1)
          assert.is_true(slot.r - slot.l <= s[3] + EPS)
          roomCheck(slot, "wide")
          slot = slotAt(s, "Thrallica", mid[1])
          assert.is_true(slot.r - slot.l <= mid[2] - 4 + EPS)
          roomCheck(slot, "mid")
        end)
      end

      it("RA-widest list, " .. mode[1] .. ": nothing of ours overlaps Blizzard's regions or passes the row's edge", function()
        local drawn = 0
        for _, client in ipairs({ "forever", "retail" }) do
          boot(client, mode, { LONG, "Thra", "Thrallica" })
          local cases = { { LONG, 1 }, { "Thra", 6 }, { "Thrallica", 12 } }
          local truncated = {}
          ns.Store.SetSetting("listMarkers", false)
          for i, c in ipairs(cases) do
            R.allies = { ally(client, c[1], c[2]) }
            R.update()
            truncated[i] = fake.textLayout(R.rows()[1].CharacterData.Class).truncated
          end
          ns.Store.SetSetting("listMarkers", true)
          for i, c in ipairs(cases) do
            local row = draw(client, c[1], c[2])
            local d = row.CharacterData
            local regions = ours(row)
            if #regions > 0 then drawn = drawn + 1 end
            for _, region in ipairs(regions) do
              assert.is_true(select(3, layout.drawn(fake, region)) <= Rt(row) + EPS)
              assert.same({}, layout.apart(fake, { region, d.Name, d.NameDivider, d.Level, d.LevelDivider, d.Class,
                d.MostRecentInteraction, d.Location, row.OnlineStatusIcon, row.StateIconContainer, row.PartyButton }))
            end
            assert.equals(truncated[i], fake.textLayout(d.Class).truncated, c[1])
          end
        end
        assert.is_true(drawn > 0)
      end)

      for _, case in ipairs({ { false, 1 }, { true, 1 }, { true, 1.2 }, { true, 1.5 } }) do
      local expanded, scale = case[1], case[2]
      it("RA-widest " .. (expanded and "expanded " or "") .. (scale ~= 1 and ("(text scale " .. scale .. ") ") or "")
        .. "card, " .. mode[1]
        .. ": nothing of ours overlaps the card's regions or passes TextHolder, nothing cut by us", function()
        boot("retail", mode, { LONG, "Thra", "Thrallica" })
        R.expanded, R.scale = expanded, scale
        local drawn, icons = 0, 0
        for _, c in ipairs({ { LONG, 1 }, { "Thra", 6, { pinned = 1, requested = true } }, { "Thrallica", 12, { pinned = 1 } } }) do
          R.allies = { ally("retail", c[1], c[2], c[3]) }
          ns.Store.SetSetting("listMarkers", false)
          R.updateCards()
          local name = { fake.rect(R.cards()[1].Name) } -- the box Blizzard's name had
          local cut = {}
          for _, k in ipairs({ "Name", "Level", "Class" }) do cut[k] = fake.textLayout(R.cards()[1][k]).truncated end
          ns.Store.SetSetting("listMarkers", true)
          R.updateCards()
          local card = R.cards()[1]
          for _, k in ipairs({ "Name", "Level", "Class" }) do
            assert.equals(cut[k], fake.textLayout(card[k]).truncated, k .. " " .. c[1])
          end
          local regions, _, _, tex, txt = ours(card, true)
          if #regions > 0 then drawn = drawn + 1 end
          if tex and tex:IsShown() then
            -- the icon is the card's header text height (16 at the default scale), whole word or icon alone
            assert.is_true(math.abs(tex:GetWidth() - 16 * scale) < EPS, "icon " .. tex:GetWidth())
            assert.equals(tex:GetWidth(), tex:GetHeight())
            icons = icons + 1
            if mode[2] then assert.is_false(txt:IsShown(), c[1]) end
          end
          for _, region in ipairs(regions) do
            local l, b, r, t = layout.drawn(fake, region)
            assert.is_true(r <= Rt(card.TextHolder) + EPS)
            -- TextHolder starts 4 left of and 3 above the presence icon's corner (Templates.xml:291-292,
            -- :876-888), so Blizzard's own name box overlaps that corner: ours stays inside that box there
            if #layout.apart(fake, { region, card.PresenceHolder }) > 0 then
              assert.is_true(l >= name[1] - EPS and t <= name[4] + EPS and b >= name[2] - EPS)
            end
            local list = { region, card.Name, card.Level, card.Class, card.MostRecentInteraction, card.Location,
              card.PartyButton }
            if card.StateDisplay:IsShown() then list[#list + 1] = card.StateDisplay end
            assert.same({}, layout.apart(fake, list))
          end
          assert.is_true(Rt(card.Class) <= Rt(card.TextHolder) + EPS)
          if card.StateDisplay:IsShown() then assert.is_true(Rt(card.StateDisplay) <= Rt(card.TextHolder) + EPS) end
        end
        assert.is_true(drawn > 0)
        if mode[2] then assert.is_true(icons > 0, "an icon was drawn and measured") end
      end)
      end
    end
  end)
end
