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
local L, Locale = ns.L, ns.Locale

local NAME = "PlayerCodexNoteWindow"
local WIDTH, HEIGHT = 340, 326 -- DESIGN.md note-window
local CAUTION = 900 -- the counter turns Lifted Amber from here (NOTE-008)
local MIN_BUTTON = 84 -- FitToText, at least this wide (DESIGN.md Buttons, LOC-006)
local LINE = 14 -- the field's line (DESIGN.md Body)
local DOT = " \194\183 " -- " · "
local LABEL_ROOM = 56 - 4 - 28 - 2 -- a status button's height under its icon and the gap
local DETAILS = { "level", "race", "class", "guild" }
local MARKER_KEYS = { markerShowIcon = true, markerShowWord = true, markerWordSource = true, markerWords = true }

-- DESIGN.md: selected-plate / selected-outline are Blizzard Gold at .08 / .55; idle icons
-- at vertex .55; hover lifts to 40% grey at .85 with the label in #d8d0c2.
local GOLD_R, GOLD_G, GOLD_B = Util.rgb("ffd100")
local HOVER_R, HOVER_G, HOVER_B = Util.rgb("d8d0c2")
local IDLE, HOVER, HOVER_GREY = 0.55, 0.85, 0.4

local frame, field, editBox
local subscribers = {}
local state -- the note last shown: { key, context, name, exists, status, comment }
local selected = "neutral"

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

local function dirty()
  return selected ~= state.status or typed() ~= state.comment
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
  Dialogs.ConfirmDiscard(state.name, NoteWindow.Close)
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

local save = Guard.Safe(function()
  if state.context.practice == true then return emit("save") end -- the tour's practice: nothing kept
  local fields = { name = state.name, status = selected, comment = typed() }
  for _, k in ipairs(DETAILS) do fields[k] = state.context[k] end
  if Store.Save(state.key, fields) then
    emit("save")
    hide()
  end
end)

local delete = Guard.Safe(function()
  local key = state.key
  field:ClearFocus() -- Esc then reaches the popup first
  Dialogs.ConfirmDelete(state.name, function()
    if Store.Delete(key) and state.key == key then hide() end
  end)
end)

-- The context's readable value of a detail, else the note's.
local function detail(context, note, k)
  local v = context[k]
  if Guard.CanRead(v) and v ~= nil then return v end
  return note and note[k]
end

local function show(key, context)
  local note = Store.Get(key)
  local details = {}
  for _, k in ipairs(DETAILS) do details[k] = detail(context, note, k) end
  local name = readableText(context.name) or (note and note.name) or key
  state = {
    key = key, context = context, name = name, exists = note ~= nil,
    status = note and note.status or "neutral", comment = note and note.comment or "",
  }
  selected = state.status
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
  frame:Show()
  field:SetFocus()
  emit("open")
end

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

  label(L["Standing"], 16, -76)
  frame.Statuses = {}
  for i, status in ipairs(Icons.STATUSES) do frame.Statuses[i] = statusButton(status, i) end
  -- the three buttons' area as one region, for the tour's callout (Anchors); no mouse
  frame.StatusRow = CreateFrame("Frame", nil, frame)
  frame.StatusRow:SetPoint("TOPLEFT", frame.Statuses[1], "TOPLEFT")
  frame.StatusRow:SetPoint("BOTTOMRIGHT", frame.Statuses[#frame.Statuses], "BOTTOMRIGHT")

  local noteLabel = label(L["Note"], 16, -154)
  frame.Counter = frame:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
  frame.Counter:SetPoint("TOPRIGHT", -16, -156)
  frame.Counter:SetJustifyH("RIGHT")
  noteLabel:SetPoint("RIGHT", frame.Counter, "LEFT", -8, 0)

  local inset = CreateFrame("Frame", nil, frame, "InsetFrameTemplate")
  inset:SetPoint("TOPLEFT", 14, -171)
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

  frame.Dates = frame:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
  frame.Dates:SetPoint("TOPLEFT", 16, -260)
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
      Dialogs.ConfirmDiscard(state.name, function() show(key, context) end)
      return false
    end
  end
  show(key, context)
  return true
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
