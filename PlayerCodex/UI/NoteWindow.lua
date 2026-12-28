local _, ns = ...

-- NoteWindow (DR-009, DESIGN.md Note window, Status Icon Button, Note Field, Buttons): the
-- "Codex Note" window. Built on the first Open from Blizzard templates (no secure template,
-- no protected call: usable in combat, NOTE-015), never at file load.
--   NoteWindow.Open(key, context) -> opened
--       key      a name key (Names.Key); not readable text: nothing opens, false
--       context  optional, from the note flow: { name, class, race, level, guild } as the
--                caller read them (each may be unreadable: Format and Store vet them);
--                practice = true (1.1.0, the tour): Save fires "save", writes nothing and keeps
--                the window open
--     The window shows key's note, or a new one (Neutral, empty field). Opening the key
--     already shown keeps what is typed. Opening another key while there are unsaved
--     changes asks first (Discard / Keep editing) and returns false; the key opens once
--     the player discards. The comment field takes the keyboard focus.
--   NoteWindow.OpenNew() -> opened  (1.4.0, TASK-057) a note for a name the player types: the header's
--       name line becomes a name field (InputBoxTemplate, at most 64 letters, an example name as its
--       grey prompt: "Thrall Doomhammer" on Forever, "Thrall-Draenor" on Retail, never translated) with
--       Check at its right, and a result line under it (two lines at most, Warm Muted, amber for a
--       problem); the body below moves NEW_DROP down and the window grows as much; no Delete. Switching follows Open's rules: with
--       unsaved changes it asks first (Discard / Keep editing) and returns false; while it already
--       shows, it raises the window and focuses the name. Check, or Enter in the field, checks the
--       name (WhoCheck): "Checking…" with Check and Save disabled, then the found character's details
--       (the field takes the game's spelling and the class colour), "Not online right now, or the name
--       is misspelled.", "No answer from the server. Try again in a moment.", a name Names does not
--       key ("Use the full name, for example Thrall Doomhammer." on Forever without a surname, else
--       "That is not a character name."), or, while Blizzard restricts addons, the paused line (no
--       /who). Typing in the field ends a check in progress and clears its result. A name that has a
--       note opens that note, asking first (Open it / Keep editing) when a standing or comment was
--       entered. Unsaved, here, is a typed name, a standing or a comment. Any hide or switch of the
--       window ends a check and hides its popups
--   1.5.0 (TASK-058; the owner, 2026-12-28: "kao tabovi kod lika? 'my notes' i 'guild notes'"): while Guild sync runs
--       (GuildSync.Enabled) and the selected guild has notes about the player (Rating.Guild), never for a new note by
--       name nor the tour's practice, Blizzard's tabs (PanelTabButtonTemplate) sit under the window, as the list
--       window's: "My note" and "Guild notes (N)". Every show starts on My note. Guild notes hides the note's body (its
--       rows, Delete, Save, Cancel) and shows an inset with a scroll frame listing each guild note, newest first: the
--       marker label in its lifted hue, the author and the date in Warm Muted (one line, cut), then the whole comment,
--       white, wrapping (none when blank), GUILD_GAP apart; "History…" (bottom right) opens the History window.
--       Switching keeps what was typed; My note focuses the field again. GuildSync.OnChange about the shown player
--       (or anything) recounts and redraws; with no guild note left the tabs hide and My note shows
--   NoteWindow.IsNew() -> bool  the window shows a new note by name
--   NoteWindow.Close()  closes without saving, at once (the tour's own close)
--   Cancel, the close button and Esc close without saving too, but with unsaved changes (outside
--   the tour's practice) they ask first (Discard / Keep editing) and close only on Discard (1.1.2,
--   TASK-050: Cancel took Save's old place in 1.1.1). Esc while the field has no focus reaches the
--   window through UISpecialFrames, which hides it: the window then comes back on the next frame
--   and asks. Save, Delete and Close hide it without asking.
--   NoteWindow.Subscribe(cb)  cb(event) on "open" (Open shows a key, from any caller), "status" (a
--       status button clicked), "type" (the player changed the comment's text), "save" (Store took
--       the save; before the "close" the save causes) and "close" (the window hid); each cb under
--       its own Guard.Safe, made once here, in subscription order (TASK-038: the tour)
--   NoteWindow.Anchors() -> { statuses, comment, save } | nil  the status buttons' row, the
--       comment field's inset and Save: the regions the tour's callouts point at; nil until the
--       window is built. A new table each call
-- The box holds Format.Escape(comment) and the limit and counter count the comment as the
-- player sees it (Store.MAX_COMMENT characters): a doubled pipe is two letters in the box
-- and one character, so the box's SetMaxLetters is MAX_COMMENT plus the doubled pipes.
-- Save stores the status, the comment (the text as the player sees it: Format.Unescape of
-- the box) and the context's details through Store.Save, then closes; the window stays
-- open when Store refuses. Delete (existing notes only) asks first, then Store.Delete.
-- The position is kept in Store.Setting("windows").NoteWindow (NOTE-014), by WindowPosition. Status buttons
-- are mouse-driven: Blizzard's radio buttons take no keyboard focus.
-- Long translations (LOC-006, TASK-020): the gold labels, the header, the details and the dates
-- stay on one line and are cut with "..."; a status label wraps to two lines under its icon.
-- Status buttons keep their icons whatever the marker choices; their labels and hover tooltips
-- name the rating word (Marker.Word, escaped: MARK-022), set on every show and again when a
-- marker setting (MARKER_KEYS) changes while the window is open (NOTE-017). Only the text
-- changes: idle, hover and selected colours stay as they are.
local NoteWindow = {}
ns.NoteWindow = NoteWindow

local Guard, Store, Format, Icons, Dialogs, Util = ns.Guard, ns.Store, ns.Format, ns.Icons, ns.Dialogs, ns.Util
local Marker = ns.Marker
local WindowPosition, Hairline = ns.WindowPosition, ns.Hairline
local Names, Client, WhoCheck = ns.Names, ns.Client, ns.WhoCheck
local L, Locale = ns.L, ns.Locale

local NAME = "PlayerCodexNoteWindow"
local WIDTH, HEIGHT = 340, 326 -- DESIGN.md note-window
local TICK_ROW = 28 -- 1.5.0: Share with guild's row (a 32-unit box over the field's bottom gap)
local CAUTION = 900 -- the counter turns Lifted Amber from here (NOTE-008)
local MIN_BUTTON = 84 -- FitToText, at least this wide (DESIGN.md Buttons, LOC-006)
local LINE = 14 -- the field's line (DESIGN.md Body)
local DOT = " \194\183 " -- " · "
local LABEL_ROOM = 56 - 4 - 28 - 2 -- a status button's height under its icon and the gap
local DETAILS = { "level", "race", "class", "guild" }
local MARKER_KEYS = { markerShowIcon = true, markerShowWord = true, markerWordSource = true, markerWords = true }
local NAME_LETTERS = 64 -- the name field (1.4.0)
local NEW_DROP = 10 -- 1.4.0: a new note by name moves the body down by this and grows as much (a two-line result)
local GUILD_TOP, GUILD_BOTTOM, GUILD_EDGE = 72, 40, 14 -- 1.5.0: the Guild notes inset, under the details line
local GUILD_GAP, GUILD_LINE_GAP = 10, 2 -- between two guild notes; between a note's head and its comment
local GUILD_WIDTH = WIDTH - 2 * GUILD_EDGE - 8 - 22 -- the list's column: the inset less its padding and the scroll bar

-- DESIGN.md: selected-plate / selected-outline are Blizzard Gold at .08 / .55; idle icons
-- at vertex .55; hover lifts to 40% grey at .85 with the label in #d8d0c2.
local GOLD_R, GOLD_G, GOLD_B = Util.rgb("ffd100")
local HOVER_R, HOVER_G, HOVER_B = Util.rgb("d8d0c2")
local IDLE, HOVER, HOVER_GREY = 0.55, 0.85, 0.4

local frame, field, editBox, nameBox
local subscribers = {}
-- the note last shown: { key, context, name, exists, status, comment }; a new note by name (1.4.0) has
-- new = true and no key, checking = the key of the /who out, check = { key, result, info } of the last
-- answer
local state
local selected = "neutral"
local page = "mine" -- 1.5.0: the tab shown, "mine" or "guild"

local function warmMuted()
  local c = Format.Colors.WarmMuted
  return c.r, c.g, c.b
end

-- v when it is readable text with something in it, else nil.
local function readableText(v)
  if Guard.CanRead(v) and type(v) == "string" and v ~= "" then return v end
  return nil
end

---------------------------------------------------------------------------
-- State
---------------------------------------------------------------------------
-- The comment as the player sees it.
local function typed()
  return Format.Unescape(field:GetText())
end

-- How many pipes the box's text spends on escaping: each "||" is two letters in the box for
-- one character of the comment (Format.Unescape).
local function escapedPipes(text)
  return select(2, (text or ""):gsub("||", ""))
end

-- The box's letter limit for text: MAX_COMMENT counts the comment as the player sees it, the
-- box counts its escaped letters, so every doubled pipe raises the limit by one. Set before
-- the text is, so a stored comment of pipes is not cut short.
local function fit(text)
  editBox:SetMaxLetters(Store.MAX_COMMENT + escapedPipes(text))
end

-- 1.4.0: the name typed in the new note's field, trimmed ("" when unreadable).
local function typedName()
  local text = nameBox:GetText()
  if Guard.CanRead(text) and type(text) == "string" then return Util.trim(text) end
  return ""
end

local function dirty()
  return (state.new == true and typedName() ~= "") or selected ~= state.status or typed() ~= state.comment
    or (state.tick == true and (frame.ShareTick:GetChecked() == true) ~= state.shared)
end

-- The name the popups name: the typed one for a new note (nil, "unknown", when none is typed).
local function shownName()
  if not state.new then return state.name end
  local name = typedName()
  return name ~= "" and name or nil
end

---------------------------------------------------------------------------
-- Status buttons
---------------------------------------------------------------------------
local function paint(b)
  local icon, label = b.Icon, b.Label
  local on = b.status == selected
  for _, t in ipairs(b.Plate) do t:SetShown(on) end
  if on then
    icon:SetDesaturated(false)
    icon:SetVertexColor(1, 1, 1)
    label:SetTextColor(Icons.TextColor(b.status))
  elseif b.hover then
    icon:SetDesaturation(HOVER_GREY)
    icon:SetVertexColor(HOVER, HOVER, HOVER)
    label:SetTextColor(HOVER_R, HOVER_G, HOVER_B)
  else
    icon:SetDesaturated(true)
    icon:SetVertexColor(IDLE, IDLE, IDLE)
    label:SetTextColor(warmMuted())
  end
end

local function paintAll()
  for _, b in ipairs(frame.Statuses) do paint(b) end
end

local function choose(status)
  selected = status
  paintAll()
end

-- Every subscriber hears event (each is its own Guard.Safe: one that throws stops nothing).
local function emit(event)
  for _, cb in ipairs(subscribers) do cb(event) end
end

local onStatusClick = Guard.Safe(function(b)
  choose(b.status)
  emit("status")
end)

-- The status's rating word as a label shows it.
local function label(status) return Format.Escape(Marker.Word(status)) end

local function statusTip(b)
  GameTooltip:SetOwner(b, "ANCHOR_RIGHT")
  GameTooltip:SetText(label(b.status))
  GameTooltip:Show()
end

-- Every button's label, and the tooltip of one that has it, from the words now in use.
local function relabel()
  for _, b in ipairs(frame.Statuses) do
    b.Label:SetText(label(b.status))
    if GameTooltip:IsShown() and GameTooltip:IsOwned(b) then statusTip(b) end
  end
end

local onStatusEnter = Guard.Safe(function(b)
  b.hover = true
  paint(b)
  statusTip(b)
end)

local onStatusLeave = Guard.Safe(function(b)
  b.hover = false
  paint(b)
  if GameTooltip:IsOwned(b) then GameTooltip:Hide() end
end)

local function statusButton(status, i)
  local b = CreateFrame("Button", nil, frame)
  b.status = status
  b:SetSize(88, 56)
  b:SetPoint("TOPLEFT", 24 + (i - 1) * 94, -93)
  local fill = b:CreateTexture(nil, "BACKGROUND")
  fill:SetAllPoints()
  fill:SetColorTexture(GOLD_R, GOLD_G, GOLD_B, 0.08)
  -- the fill, then its outline's top, bottom, left and right edges: one physical pixel each
  b.Plate = { fill, unpack(Hairline.Outline(frame, b, GOLD_R, GOLD_G, GOLD_B, 0.55)) }
  b.Icon = b:CreateTexture(nil, "ARTWORK")
  b.Icon:SetSize(Icons.SIZES.window, Icons.SIZES.window)
  b.Icon:SetPoint("TOP", 0, -4)
  b.Icon:SetTexture(Icons.Path(status))
  b.Label = b:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
  b.Label:SetPoint("TOP", b.Icon, "BOTTOM", 0, -2)
  b.Label:SetWidth(84)
  -- the lines the button holds under the icon: two of Label Small, one in zhCN/zhTW (LOC-006)
  b.Label:SetMaxLines(math.max(1, math.floor(LABEL_ROOM / b.Label:GetLineHeight())))
  b:SetScript("OnClick", onStatusClick)
  b:SetScript("OnEnter", onStatusEnter)
  b:SetScript("OnLeave", onStatusLeave)
  return b
end

---------------------------------------------------------------------------
-- Counter, placeholder, dates
---------------------------------------------------------------------------
local function updateCounter()
  -- The client's own count of the box's letters, less the pipes escaping costs: the comment's
  -- characters, which is what Store.MAX_COMMENT and the limit in fit count.
  local letters = editBox:GetNumLetters()
  local n = letters and letters - escapedPipes(editBox:GetText()) or 0
  frame.Counter:SetText(("%d / %d"):format(n, Store.MAX_COMMENT))
  if n >= CAUTION then
    frame.Counter:SetTextColor(Icons.TextColor("neutral"))
  else
    frame.Counter:SetTextColor(warmMuted())
  end
end

-- The change came from the player's typing (ScrollingEditBox's OnTextChanged(editBox,
-- userChanged): ScrollTemplates.lua:216-220), not from SetText.
local function typedByPlayer(userChanged)
  return Guard.CanRead(userChanged) and userChanged == true
end

local onTextChanged = Guard.Safe(function(_, _, userChanged)
  fit(field:GetText())
  updateCounter()
  frame.Placeholder:SetShown(field:GetText() == "")
  if typedByPlayer(userChanged) then emit("type") end
end)

-- "Added 21 Nov · edited 3 days ago"; a time of 0 is unknown (a repaired note). "" when
-- nothing is known or there is no note.
local function datesText(note, now)
  if not note then return "" end
  local parts = {}
  local added = note.created > 0 and Format.Date(note.created, now)
  if added then parts[#parts + 1] = Locale.format("Added %s", added) end
  local edited = note.updated > 0 and Format.RelativeDate(note.updated, now)
  if edited then parts[#parts + 1] = Locale.format("edited %s", edited) end
  return table.concat(parts, DOT)
end

---------------------------------------------------------------------------
-- Actions
---------------------------------------------------------------------------
-- A hide Player Codex asks for (Close, Save, Delete): OnHide lets it through. Any other hide of a
-- window with unsaved changes (Esc through UISpecialFrames) is undone and asked about.
local asked = false
local function hide()
  asked = true
  frame:Hide()
  asked = false
end

function NoteWindow.Close()
  if frame then hide() end
end

-- Unsaved changes outside the tour's practice (its typing is never kept anyway).
local function unsaved()
  return state ~= nil and state.context.practice ~= true and dirty()
end

local function askDiscard()
  field:ClearFocus() -- Esc then reaches the popup first
  nameBox:ClearFocus()
  Dialogs.ConfirmDiscard(shownName(), NoteWindow.Close)
end

-- Cancel, the close button and Esc in the field.
local close = Guard.Safe(function()
  if unsaved() then return askDiscard() end
  NoteWindow.Close()
end)

-- The next frame after a hide that was not ours: show the window again and ask.
local reopen = Guard.Safe(function()
  if frame:IsShown() or not unsaved() then return end
  frame:Show()
  askDiscard()
end)

local delete = Guard.Safe(function()
  local key = state.key
  field:ClearFocus() -- Esc then reaches the popup first
  Dialogs.ConfirmDelete(state.name, function()
    if Store.Delete(key) and state.key == key then hide() end
  end)
end)

---------------------------------------------------------------------------
-- 1.4.0 (TASK-057): a new note by name
---------------------------------------------------------------------------
local function setResult(text, problem)
  frame.Result:SetText(text)
  if problem then
    frame.Result:SetTextColor(Icons.TextColor("neutral"))
  else
    frame.Result:SetTextColor(warmMuted())
  end
end

local function hintLine()
  if Client.UsesSurnames() then return L["Type the character's full name."] end
  return L["Your own realm when you leave it out."]
end

local function pausedLine()
  local name = Format.RestrictionName(Guard.ActiveRestrictions()[1])
  if name then return Locale.format("Checking paused: %s. The name is saved as you typed it.", name) end
  return L["Checking paused while Blizzard restricts addons. The name is saved as you typed it."]
end

local function setBusy(on)
  frame.CheckButton:SetEnabled(not on)
  frame.SaveButton:SetEnabled(not on)
end

-- The body under the header (each region's one point), NEW_DROP lower in a new note by name; what sits under
-- the note field TICK_ROW lower again while Share with guild shows (1.5.0).
local function placeBody(dy)
  local tick = state ~= nil and state.tick == true and TICK_ROW or 0
  for _, p in ipairs(frame.Body) do p[1]:SetPoint(p[2], p[3], p[4] - dy - (p.belowTick and tick or 0)) end
  frame:SetHeight(HEIGHT + dy + tick)
end

-- 1.5.0 (TASK-058): Share with guild shows while Guild sync runs, for a real note (not the tour's practice).
local function paintTick()
  local sync = ns.GuildSync -- Integrations load before UI
  state.tick = state.context.practice ~= true and sync ~= nil and sync.Enabled() == true
  frame.ShareTick:SetShown(state.tick)
  frame.ShareTick:SetChecked(state.shared == true)
  placeBody(state.new and NEW_DROP or 0)
end

-- The header: the name line and the details, or the name field, Check and the result line.
local function setMode(new)
  placeBody(new and NEW_DROP or 0)
  frame.Name:SetShown(not new)
  frame.Details:SetShown(not new)
  nameBox:SetShown(new)
  frame.CheckButton:SetShown(new)
  frame.Result:SetShown(new)
end

-- Ends a check in progress (no answer comes) and hides its popups; Check and Save work again.
local function resetCheck()
  WhoCheck.Cancel()
  Dialogs.HideUnchecked()
  if state and state.checking then
    state.checking = nil
    if state.new then setResult(hintLine()) end
  end
  setBusy(false)
end

-- The typed name's key and how it shows; or nil and the line that says what is wrong.
local function parseName()
  local text = typedName()
  local key, full = Names.Key(text)
  if key and full then return key, Names.Display(text) end
  if (key or text == "") and Client.UsesSurnames() then
    return nil, L["Use the full name, for example Thrall Doomhammer."]
  end
  return nil, L["That is not a character name."]
end

local function paintCheck(result, info)
  if result == "found" then
    if info.name then nameBox:SetText(info.name) end
    nameBox:SetTextColor(Format.ClassColor(info.class))
    return setResult(Format.Details(info))
  end
  if result == "notfound" then return setResult(L["Not online right now, or the name is misspelled."], true) end
  if result == "restricted" then return setResult(pausedLine(), true) end
  setResult(L["No answer from the server. Try again in a moment."], true)
end

-- One /who for key (WhoCheck), from the player's click or Enter; after(result, info) runs with the
-- answer, once it is painted. "Checking…" shows before the /who goes out, so a /who that throws (the
-- error kept for the debug report) waits like any other and ends as no answer.
local function runCheck(key, display, after)
  state.check = nil
  state.checking = key
  setBusy(true)
  setResult(L["Checking…"])
  local started = WhoCheck.Start(key, display, function(result, info)
    state.checking = nil
    setBusy(false)
    state.check = { key = key, result = result, info = info }
    paintCheck(result, info)
    if after then after(result, info) end
  end)
  if not started then
    state.checking = nil
    setBusy(false)
    local result = Guard.IsChatLocked() and "restricted" or "timeout"
    paintCheck(result)
    if after then after(result) end
  end
end

local onNameChanged = Guard.Safe(function(_, userInput)
  frame.NamePrompt:SetShown(nameBox:GetText() == "")
  if not (Guard.CanRead(userInput) and userInput == true) or not (state and state.new) then return end
  resetCheck()
  state.check = nil
  nameBox:SetTextColor(1, 1, 1)
  setResult(hintLine())
end)

-- The context's readable value of a detail, else the note's.
---------------------------------------------------------------------------
-- 1.5.0 (TASK-058): the tabs, My note and Guild notes
---------------------------------------------------------------------------
-- The guild's notes about the shown player, newest first, or nil: none, Guild sync off, a new note by name, the tour.
local function guildNotes()
  if state == nil or state.key == nil or state.context.practice == true then return nil end -- a new note has no key
  local sync = ns.GuildSync -- Integrations load before UI
  if sync == nil or sync.Enabled() ~= true then return nil end
  return ns.Rating.Guild(state.key)
end

local function hex(r, g, b)
  return ("|cff%02x%02x%02x"):format(math.floor(r * 255 + 0.5), math.floor(g * 255 + 0.5), math.floor(b * 255 + 0.5))
end

local function guildRow(i)
  local row = frame.GuildRows[i]
  if row then return row end
  row = CreateFrame("Frame", nil, frame.GuildChild)
  row:SetWidth(GUILD_WIDTH)
  row.Head = row:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
  row.Head:SetPoint("TOPLEFT")
  row.Head:SetWidth(GUILD_WIDTH)
  row.Head:SetJustifyH("LEFT")
  row.Head:SetWordWrap(false)
  row.Body = row:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
  row.Body:SetPoint("TOPLEFT", row.Head, "BOTTOMLEFT", 0, -GUILD_LINE_GAP)
  row.Body:SetWidth(GUILD_WIDTH)
  row.Body:SetJustifyH("LEFT")
  row.Body:SetJustifyV("TOP")
  frame.GuildRows[i] = row
  return row
end

-- The list drawn afresh: each note's head (the marker label in its hue, the author, the date) and its whole comment.
local function renderGuild(entries)
  local now, y = time(), 0
  local muted = hex(warmMuted())
  for i, e in ipairs(entries) do
    local row = guildRow(i)
    local head = hex(Icons.TextColor(e.status)) .. Marker.TooltipLabel(e.status) .. "|r  " .. Format.Escape(e.authorName or "?")
    local when = Format.Date(e.edited, now)
    if when then head = head .. muted .. DOT .. when .. "|r" end
    row.Head:SetText(head)
    local comment = type(e.comment) == "string" and Util.trim(e.comment) or ""
    row.Body:SetText(Format.Escape(comment))
    row.Body:SetShown(comment ~= "")
    local h = row.Head:GetStringHeight()
    if comment ~= "" then h = h + GUILD_LINE_GAP + row.Body:GetStringHeight() end
    row:SetHeight(h)
    row:ClearAllPoints()
    row:SetPoint("TOPLEFT", frame.GuildChild, "TOPLEFT", 0, -y)
    row:Show()
    y = y + h + GUILD_GAP
  end
  for i = #entries + 1, #frame.GuildRows do frame.GuildRows[i]:Hide() end
  frame.GuildChild:SetHeight(math.max(1, y - GUILD_GAP))
end

-- The page the chosen tab shows: the note's body, or the Guild notes list and History….
local function paintPage()
  local guild = page == "guild"
  for _, p in ipairs(frame.Body) do p[1]:SetShown(not guild) end
  frame.ShareTick:SetShown(not guild and state.tick == true)
  frame.DeleteButton:SetShown(not guild and state.exists == true)
  frame.SaveButton:SetShown(not guild)
  frame.CancelButton:SetShown(not guild)
  frame.GuildPanel:SetShown(guild)
  frame.HistoryButton:SetShown(guild)
  if guild then
    field:ClearFocus()
    renderGuild(state.guild)
  end
end

-- The tabs while the guild has notes about the player (My note again when it has none), then the page.
local function paintTabs()
  local entries = guildNotes()
  state.guild = entries
  if entries == nil then page = "mine" end
  for _, t in ipairs(frame.Tabs) do t:SetShown(entries ~= nil) end
  if entries ~= nil then
    frame.Tabs[2]:SetText(Locale.format("Guild notes (%d)", #entries))
    for _, t in ipairs(frame.Tabs) do PanelTemplates_TabResize(t, 0) end
    PanelTemplates_SetTab(frame, page == "guild" and 2 or 1)
  end
  paintPage()
end

local onTab = Guard.Safe(function(t)
  page = t:GetID() == 2 and "guild" or "mine"
  PanelTemplates_SetTab(frame, t:GetID())
  paintPage()
  if page == "mine" then field:SetFocus() end
end)

local openHistory = Guard.Safe(function()
  if ns.HistoryWindow and state and state.key then ns.HistoryWindow.Open(state.key) end
end)

-- A guild change about the shown player (or anything): recount and redraw.
local onGuildChange = Guard.Safe(function(keys)
  if not frame:IsShown() or state == nil or state.new then return end
  if type(keys) == "table" and not keys[state.key] then return end
  paintTabs()
end)

local function detail(context, note, k)
  local v = context[k]
  if Guard.CanRead(v) and v ~= nil then return v end
  return note and note[k]
end

local function show(key, context)
  resetCheck()
  setMode(false)
  local note = Store.Get(key)
  local details = {}
  for _, k in ipairs(DETAILS) do details[k] = detail(context, note, k) end
  local name = readableText(context.name) or (note and note.name) or key
  state = {
    key = key, context = context, name = name, exists = note ~= nil,
    status = note and note.status or "neutral", comment = note and note.comment or "",
    shared = note ~= nil and note.shared == true,
  }
  selected = state.status
  paintTick()
  frame.Name:SetText(Format.Escape(name))
  frame.Name:SetTextColor(Format.ClassColor(details.class))
  frame.Details:SetText(Format.Details(details))
  frame.Dates:SetText(datesText(note, time()))
  frame.DeleteButton:SetShown(state.exists)
  relabel()
  local text = Format.Escape(state.comment)
  fit(text)
  field:SetText(text)
  paintAll()
  page = "mine" -- 1.5.0: every show starts on My note
  paintTabs()
  frame:Show()
  field:SetFocus()
  emit("open")
end

-- 1.4.0: the new note by name, empty.
local function showNew()
  resetCheck()
  state = { new = true, context = {}, name = "", exists = false, status = "neutral", comment = "", shared = false }
  selected = "neutral"
  setMode(true)
  paintTick()
  nameBox:SetText("")
  nameBox:SetTextColor(1, 1, 1)
  -- an example name, as written in every locale (a name is never translated); set here, not in the build,
  -- so an ordinary note's first Open asks the client nothing (Client.UsesSurnames reads it)
  frame.NamePrompt:SetText(Client.UsesSurnames() and "Thrall Doomhammer" or "Thrall-Draenor")
  frame.NamePrompt:Show()
  setResult(hintLine())
  frame.Dates:SetText("")
  frame.DeleteButton:Hide()
  relabel()
  fit("")
  field:SetText("")
  paintAll()
  page = "mine"
  paintTabs() -- a new note by name has no tabs
  frame:Show()
  nameBox:SetFocus()
  emit("open")
end

-- The typed name has a note: open it, asking first when a standing or a comment was entered.
local function toExisting(key)
  if selected == "neutral" and typed() == "" then return show(key, {}) end
  nameBox:ClearFocus() -- Esc then reaches the popup first
  field:ClearFocus()
  local note = Store.Get(key)
  Dialogs.ConfirmOpenExisting(note and note.name or key, function() show(key, {}) end, function()
    if frame:IsShown() and state.new then nameBox:SetFocus() end
  end)
end

-- Check, and Enter in the name field.
local onCheck = Guard.Safe(function()
  if not (state and state.new) or state.checking then return end
  Dialogs.HideUnchecked() -- a question still up is about to be out of date
  local key, display = parseName()
  if not key then
    setResult(display, true)
    return nameBox:SetFocus()
  end
  if Store.Get(key) ~= nil then return toExisting(key) end
  if Guard.IsChatLocked() then return setResult(pausedLine(), true) end
  runCheck(key, display)
end)

-- 1.4.0 (TASK-057): Save of a new note by name. In order: a name Names does not key gets its line and
-- the focus; a name with a note opens that note (asking first when something was entered), so no note is
-- ever overwritten; while Blizzard restricts addons the name is kept as typed (Names.Display) without
-- details; a name Check found is saved with its details at once; otherwise one /who goes out (this click
-- is the hardware event it needs): found saves with the details, a restriction meanwhile saves nothing,
-- and not found or no answer asks Save anyway (as typed) / Check again (this flow again, from the popup's
-- click) / Cancel or Esc (back to the name field). The status and comment are read when it saves.
local saveFlow

-- The new note still shows key's name (a popup's answer only acts on the note it asked about).
local function stillFor(key)
  return state ~= nil and state.new == true and frame:IsShown() and parseName() == key
end

local function saveNew(key, name, info)
  if Store.Get(key) ~= nil then return toExisting(key) end -- a note made meanwhile (an import, a share)
  local fields = { name = name, status = selected, comment = typed() }
  if state.tick then fields.shared = frame.ShareTick:GetChecked() == true end
  if info then
    for _, k in ipairs(DETAILS) do fields[k] = info[k] end
  end
  if Store.Save(key, fields) then
    emit("save")
    hide()
  end
end

local function askUnchecked(key, display, result)
  nameBox:ClearFocus() -- Esc then reaches the popup first
  field:ClearFocus()
  Dialogs.AskUnchecked(result, display, {
    save = function() if stillFor(key) then saveNew(key, display) end end,
    again = function() if stillFor(key) then saveFlow() end end,
    cancel = function() if stillFor(key) then nameBox:SetFocus() end end,
  })
end

saveFlow = function()
  if not (state and state.new) or state.checking then return end
  Dialogs.HideUnchecked() -- a question still up is about to be out of date
  local key, display = parseName()
  if not key then
    setResult(display, true)
    return nameBox:SetFocus()
  end
  if Store.Get(key) ~= nil then return toExisting(key) end
  if Guard.IsChatLocked() then return saveNew(key, display) end
  local c = state.check
  if c and c.key == key and c.result == "found" then return saveNew(key, c.info.name or display, c.info) end
  runCheck(key, display, function(result, found)
    if not stillFor(key) then return end
    if result == "found" then return saveNew(key, found.name or display, found) end
    if result == "restricted" then return end -- the paused line shows; the next Save keeps the name as typed
    askUnchecked(key, display, result)
  end)
end

local save = Guard.Safe(function()
  if state.new then return saveFlow() end
  if state.context.practice == true then return emit("save") end -- the tour's practice: nothing kept
  local fields = { name = state.name, status = selected, comment = typed() }
  if state.tick then fields.shared = frame.ShareTick:GetChecked() == true end
  for _, k in ipairs(DETAILS) do fields[k] = state.context[k] end
  if Store.Save(state.key, fields) then
    emit("save")
    hide()
  end
end)

---------------------------------------------------------------------------
-- Build (first Open)
---------------------------------------------------------------------------
-- A gold label on one line, cut with "..." at the window's right gutter (LOC-006).
local function label(text, x, y)
  local fs = frame:CreateFontString(nil, "ARTWORK", "GameFontNormal")
  fs:SetPoint("TOPLEFT", x, y)
  fs:SetPoint("RIGHT", -16, 0)
  fs:SetJustifyH("LEFT")
  fs:SetWordWrap(false)
  fs:SetText(text)
  return fs
end

local function button(text)
  local b = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
  b:SetText(text)
  b:FitToText()
  b:SetWidth(math.max(MIN_BUTTON, b:GetWidth()))
  return b
end

local function build()
  frame = CreateFrame("Frame", NAME, UIParent, "PortraitFrameTemplate")
  frame:SetSize(WIDTH, HEIGHT)
  frame:SetTitle(L["Codex Note"])
  frame:SetPortraitToAsset(Icons.LOGO)
  frame:SetToplevel(true)
  frame:SetMovable(true)
  frame:EnableMouse(true)
  frame:SetClampedToScreen(true)
  frame:SetDontSavePosition(true) -- the position lives in Store, account-wide
  frame:RegisterForDrag("LeftButton")
  frame:SetScript("OnDragStart", Guard.Safe(function(self) self:StartMoving() end))
  frame:SetScript("OnDragStop", Guard.Safe(function(self)
    self:StopMovingOrSizing()
    WindowPosition.Save(frame, "NoteWindow") -- NOTE-014
  end))
  frame:SetScript("OnHide", Guard.Safe(function()
    field:ClearFocus()
    nameBox:ClearFocus()
    if state and not frame:IsShown() then resetCheck() end -- 1.4.0: the check ends with the window
    -- the window itself hid after showing a note (not the UI around it, Alt+Z, nor the hide that
    -- ends its build): the tour hears it; a hide that was not ours, with unsaved changes, is undone
    -- on the next frame instead (1.1.2)
    if state and not frame:IsShown() then
      if not asked and unsaved() then return C_Timer.After(0, reopen) end
      emit("close")
    end
  end))
  -- Our own close: the template's calls HideUIPanel, which refuses in combat.
  frame.CloseButton:SetScript("OnClick", close)
  table.insert(UISpecialFrames, NAME)

  frame.Name = frame:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
  frame.Name:SetPoint("TOPLEFT", 62, -30)
  frame.Name:SetPoint("RIGHT", -14, 0)
  frame.Name:SetJustifyH("LEFT")
  frame.Name:SetWordWrap(false)
  frame.Details = frame:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
  frame.Details:SetPoint("TOPLEFT", frame.Name, "BOTTOMLEFT", 0, -2)
  frame.Details:SetPoint("RIGHT", -14, 0)
  frame.Details:SetJustifyH("LEFT")
  frame.Details:SetWordWrap(false)
  frame.Details:SetTextColor(warmMuted())

  -- 1.4.0 (TASK-057): the new note's header: the name field, Check at its right, the result line under it
  frame.CheckButton = button(L["Check"])
  frame.CheckButton:SetPoint("TOPRIGHT", -14, -27)
  frame.CheckButton:SetScript("OnClick", onCheck)
  nameBox = CreateFrame("EditBox", nil, frame, "InputBoxTemplate")
  nameBox:SetAutoFocus(false)
  nameBox:SetMaxLetters(NAME_LETTERS)
  nameBox:SetHeight(20)
  nameBox:SetPoint("TOPLEFT", 67, -28) -- the template's art reaches 5 to the left: from x 62, as the name line
  nameBox:SetPoint("RIGHT", frame.CheckButton, "LEFT", -8, 0)
  nameBox:SetScript("OnEnterPressed", onCheck)
  nameBox:SetScript("OnEscapePressed", close) -- as the comment field: one Esc closes, asking when unsaved
  nameBox:SetScript("OnTextChanged", onNameChanged)
  frame.NameBox = nameBox
  frame.NamePrompt = nameBox:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
  frame.NamePrompt:SetPoint("LEFT", 0, 0)
  frame.NamePrompt:SetPoint("RIGHT", 0, 0)
  frame.NamePrompt:SetJustifyH("LEFT")
  frame.NamePrompt:SetWordWrap(false)
  local promptInk = Format.Colors.PlaceholderInk
  frame.NamePrompt:SetTextColor(promptInk.r, promptInk.g, promptInk.b)
  frame.Result = frame:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
  frame.Result:SetPoint("TOPLEFT", 62, -50)
  frame.Result:SetWidth(WIDTH - 62 - 14)
  frame.Result:SetJustifyH("LEFT")
  frame.Result:SetMaxLines(2) -- the paused line takes two in English (LOC-006)

  frame.Body = {} -- 1.4.0: placeBody moves these
  frame.Body[#frame.Body + 1] = { label(L["Standing"], 16, -76), "TOPLEFT", 16, -76 }
  frame.Statuses = {}
  for i, status in ipairs(Icons.STATUSES) do
    frame.Statuses[i] = statusButton(status, i)
    frame.Body[#frame.Body + 1] = { frame.Statuses[i], "TOPLEFT", 24 + (i - 1) * 94, -93 }
  end
  -- the three buttons' area as one region, for the tour's callout (Anchors); no mouse
  frame.StatusRow = CreateFrame("Frame", nil, frame)
  frame.StatusRow:SetPoint("TOPLEFT", frame.Statuses[1], "TOPLEFT")
  frame.StatusRow:SetPoint("BOTTOMRIGHT", frame.Statuses[#frame.Statuses], "BOTTOMRIGHT")

  local noteLabel = label(L["Note"], 16, -154)
  frame.Body[#frame.Body + 1] = { noteLabel, "TOPLEFT", 16, -154 }
  frame.Counter = frame:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
  frame.Counter:SetPoint("TOPRIGHT", -16, -156)
  frame.Body[#frame.Body + 1] = { frame.Counter, "TOPRIGHT", -16, -156 }
  frame.Counter:SetJustifyH("RIGHT")
  noteLabel:SetPoint("RIGHT", frame.Counter, "LEFT", -8, 0)

  local inset = CreateFrame("Frame", nil, frame, "InsetFrameTemplate")
  inset:SetPoint("TOPLEFT", 14, -171)
  frame.Body[#frame.Body + 1] = { inset, "TOPLEFT", 14, -171 }
  inset:SetSize(WIDTH - 28, 80)
  frame.Inset = inset
  field = CreateFrame("Frame", nil, inset, "ScrollingEditBoxTemplate")
  field:SetPoint("TOPLEFT", 8, -5)
  field:SetSize(WIDTH - 44, 5 * LINE) -- five visible lines (DESIGN.md Note Field)
  editBox = field:GetEditBox()
  field:RegisterCallback("OnTextChanged", onTextChanged, frame)
  field:RegisterCallback("OnEscapePressed", close, frame) -- one Esc closes, focused or not
  local bar = CreateFrame("EventFrame", nil, inset, "MinimalScrollBar")
  bar:SetPoint("TOPRIGHT", -4, -5)
  bar:SetHeight(5 * LINE)
  local scrollBox = field:GetScrollBox()
  ScrollUtil.RegisterScrollBoxWithScrollBar(scrollBox, bar)
  ScrollUtil.AddManagedScrollBarVisibilityBehavior(scrollBox, bar,
    { CreateAnchor("TOPLEFT", field, "TOPLEFT", 0, 0), CreateAnchor("BOTTOMRIGHT", field, "BOTTOMRIGHT", -10, 0) },
    { CreateAnchor("TOPLEFT", field, "TOPLEFT", 0, 0), CreateAnchor("BOTTOMRIGHT", field, "BOTTOMRIGHT", 0, 0) })
  frame.Field = field
  frame.Placeholder = field:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
  frame.Placeholder:SetPoint("TOPLEFT", 0, 0)
  frame.Placeholder:SetPoint("RIGHT", 0, 0)
  frame.Placeholder:SetJustifyH("LEFT")
  frame.Placeholder:SetText(L["What should you remember about them?"])
  local ink = Format.Colors.PlaceholderInk
  frame.Placeholder:SetTextColor(ink.r, ink.g, ink.b)

  -- 1.5.0 (TASK-058): Share with guild, under the note field, left-aligned with it (hidden until paintTick)
  frame.ShareTick = CreateFrame("CheckButton", nil, frame, "UICheckButtonTemplate")
  frame.ShareTick:SetPoint("TOPLEFT", 12, -251)
  frame.Body[#frame.Body + 1] = { frame.ShareTick, "TOPLEFT", 12, -251 }
  frame.ShareTick.Text:SetText(L["Share with guild"])
  frame.ShareTick:Hide()

  frame.Dates = frame:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
  frame.Dates:SetPoint("TOPLEFT", 16, -260)
  frame.Body[#frame.Body + 1] = { frame.Dates, "TOPLEFT", 16, -260, belowTick = true }
  frame.Dates:SetPoint("RIGHT", -16, 0)
  frame.Dates:SetJustifyH("LEFT")
  frame.Dates:SetWordWrap(false)
  frame.Dates:SetTextColor(warmMuted())

  frame.DeleteButton = button(L["Delete"])
  frame.DeleteButton:SetPoint("BOTTOMLEFT", 12, 10)
  frame.DeleteButton:SetScript("OnClick", delete)
  frame.SaveButton = button(L["Save"]) -- the main action on the far right, Cancel left of it (1.1.1)
  frame.SaveButton:SetPoint("BOTTOMRIGHT", -12, 10)
  frame.SaveButton:SetScript("OnClick", save)
  frame.CancelButton = button(L["Cancel"])
  frame.CancelButton:SetPoint("BOTTOMRIGHT", frame.SaveButton, "BOTTOMLEFT", -8, 0)
  frame.CancelButton:SetScript("OnClick", close)
  nameBox.nextEditBox = editBox -- Tab: from the name to the comment (InputBoxTemplate's OnTabPressed)

  -- 1.5.0 (TASK-058): Guild notes: an inset under the details line with a scroll frame, History…, and the tabs
  frame.GuildPanel = CreateFrame("Frame", nil, frame, "InsetFrameTemplate")
  frame.GuildPanel:SetPoint("TOPLEFT", GUILD_EDGE, -GUILD_TOP)
  frame.GuildPanel:SetPoint("BOTTOMRIGHT", -GUILD_EDGE, GUILD_BOTTOM)
  frame.GuildScroll = CreateFrame("ScrollFrame", nil, frame.GuildPanel, "ScrollFrameTemplate")
  frame.GuildScroll:SetPoint("TOPLEFT", 8, -6)
  frame.GuildScroll:SetPoint("BOTTOMRIGHT", -22, 6) -- the template's bar sits 6 right of it, 8 wide
  frame.GuildScroll.ScrollBar:SetHideIfUnscrollable(true)
  frame.GuildChild = CreateFrame("Frame", nil, frame.GuildScroll)
  frame.GuildChild:SetSize(GUILD_WIDTH, 1)
  frame.GuildScroll:SetScrollChild(frame.GuildChild)
  frame.GuildRows = {}
  frame.GuildPanel:Hide()
  frame.HistoryButton = button(L["History…"])
  frame.HistoryButton:SetPoint("BOTTOMRIGHT", -12, 10)
  frame.HistoryButton:SetScript("OnClick", openHistory)
  frame.HistoryButton:Hide()
  for i, text in ipairs({ L["My note"], L["Guild notes"] }) do
    local t = CreateFrame("Button", nil, frame, "PanelTabButtonTemplate") -- frame.Tabs[i] (parentArray)
    t:SetID(i)
    t:SetText(text)
    t:SetScript("OnClick", onTab)
    t:Hide()
  end
  frame.Tabs[1]:SetPoint("TOPLEFT", frame, "BOTTOMLEFT", 11, 2)
  frame.Tabs[2]:SetPoint("TOPLEFT", frame.Tabs[1], "TOPRIGHT", 3, 0)
  PanelTemplates_SetNumTabs(frame, 2)
  if ns.GuildSync then ns.GuildSync.OnChange(onGuildChange) end
  setMode(false)

  Store.OnChange(function(kind, name)
    if kind == "setting" and MARKER_KEYS[name] and frame:IsShown() then relabel() end
  end)
  WindowPosition.Restore(frame, "NoteWindow", "CENTER") -- NOTE-014
  frame:Hide()
end

function NoteWindow.Open(key, context)
  if not Guard.CanRead(key) or type(key) ~= "string" or key == "" then return false end
  if type(context) ~= "table" then context = {} end
  if not frame then build() end
  if frame:IsShown() then
    if state.key == key then
      frame:Raise()
      field:SetFocus()
      emit("open")
      return true
    end
    if dirty() then
      field:ClearFocus() -- Esc then reaches the popup first
      nameBox:ClearFocus()
      Dialogs.ConfirmDiscard(shownName(), function() show(key, context) end)
      return false
    end
  end
  show(key, context)
  return true
end

function NoteWindow.OpenNew()
  if not frame then build() end
  if frame:IsShown() then
    if state.new then
      frame:Raise()
      nameBox:SetFocus()
      emit("open")
      return true
    end
    if dirty() then
      field:ClearFocus() -- Esc then reaches the popup first
      Dialogs.ConfirmDiscard(shownName(), showNew)
      return false
    end
  end
  showNew()
  return true
end

function NoteWindow.IsNew()
  return NoteWindow.IsShown() and state ~= nil and state.new == true
end

function NoteWindow.Subscribe(cb)
  if type(cb) == "function" then subscribers[#subscribers + 1] = Guard.Safe(cb) end
end

-- 1.1.0 (the tour): whether the window shows, and whether what it shows is the tour's practice.
function NoteWindow.IsShown()
  return frame ~= nil and frame:IsShown()
end

function NoteWindow.IsPractice()
  return NoteWindow.IsShown() and state ~= nil and state.context.practice == true
end

function NoteWindow.Anchors()
  if not frame then return nil end
  return { statuses = frame.StatusRow, comment = frame.Inset, save = frame.SaveButton }
end
