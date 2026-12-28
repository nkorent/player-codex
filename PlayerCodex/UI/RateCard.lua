local _, ns = ...

-- RateCard (TASK-051, 1.2.0; docs/superpowers/specs/2026-12-08-rate-after-group-design.md;
-- DESIGN.md Rate Card): the card the rate line's [Rate] link opens. Built on the first Open from
-- the welcome card's frame (Welcome.Card: PortraitFrameTemplate, "Player Codex", the codex
-- portrait, in UISpecialFrames), 420 wide, movable, its place kept in
-- Store.Setting("windows").RateCard (WindowPosition), at the top centre (TOP 0, -250) the first time.
-- Nothing protected, so it opens in combat and while Blizzard restricts addons (a click, as Codex
-- Note).
--   RateCard.Open(key) -> opened  GroupWatch.Rows(key) drawn afresh: key's row first, then the others
--       who got a line in the last hour, newest first, MAX_ROWS at most, under "Rate the players who left
--       your group?", or "Rate the player who left your group?" for one (1.5.0, the owner, 2026-12-28: "i za
--       jednog igraca otvori popis. nek je same experience"; 1.2.1 to 1.4.x opened the note window for one,
--       which read as an empty window). false for a key that is no text
--   RateCard.OpenParty(id) -> opened  1.3.1 (TASK-054; the owner, 2026-12-10: "kad kliknes ti se otvara
--       window sa svima koji su bili s tobom u partiju iz kojeg si izasao ... taj window imas vec, pa
--       reusaj"): the party line's link. GroupWatch.Party(id): every member of the party you left,
--       sorted by name, under "Rate the players from your party?" ("Rate the player from your party?" for
--       one, as above); false, nothing opened, for a party GroupWatch no longer keeps, saying so in Blizzard's
--       yellow message at the top of the screen (UIErrorsFrame:AddExternalWarningMessage; 1.5.0, the owner,
--       2026-12-28: an old line scrolled up in chat), but not for an id that is no number
--   RateCard.Hide()  hides it
-- A row: the name (the entry's, else its note's, else the key) in its class colour, cut on one
-- line; under it the note window's details line (Format.Details) in Warm Muted; the three status
-- buttons (the note window's icons at 20 in a 28-unit button, idle desaturated, the chosen one on
-- the gold plate, the rating word as tooltip); then Note, which opens the note window with the
-- captured details. A status click chooses (1.2.1); Save (the far right) stores each row whose choice
-- differs from its note as { status, name, class, race, level, guild } through Store.Save (an
-- existing note keeps its text) and closes; Cancel, the close button and Esc close and store
-- nothing. A player with a note shows its standing.
local RateCard = {}
ns.RateCard = RateCard

local Guard, Store, Format, Icons, Marker, GroupWatch = ns.Guard, ns.Store, ns.Format, ns.Icons, ns.Marker, ns.GroupWatch
local WindowPosition, Hairline, Util = ns.WindowPosition, ns.Hairline, ns.Util
local L, Locale = ns.L, ns.Locale

local NAME = "PlayerCodexRateCard"
local WIDTH, EDGE = 420, 20
local COLUMN = WIDTH - 2 * EDGE
local HEADING_X, HEADING_Y = 62, -32 -- beside the portrait ring, as the welcome card's heading
local TOP = -84 -- the rows start under the portrait ring
local BLOCK_GAP, ROW_GAP, LINE_GAP = 14, 8, 2
local STATUS, STATUS_GAP, ICON = 28, 4, 20
local PART_GAP = 8 -- between the texts, the status buttons and Note
local BUTTON_EDGE, BUTTON_H = 12, 22
local FIRST_Y = -250 -- the first place: the top centre, under where Blizzard's popups show
local DETAILS = { "name", "class", "race", "level", "guild" }

-- DESIGN.md: the selected plate and outline are Blizzard Gold at .08 / .55; idle icons at vertex .55;
-- hover lifts to 40% grey at .85 (the note window's status buttons).
local GOLD_R, GOLD_G, GOLD_B = Util.rgb("ffd100")
local IDLE, HOVER, HOVER_GREY = 0.55, 0.85, 0.4

local frame, heading

local function paint(b)
  local on = b.status == b.row.selected
  for _, t in ipairs(b.Plate) do t:SetShown(on) end
  if on then
    b.Icon:SetDesaturated(false)
    b.Icon:SetVertexColor(1, 1, 1)
  elseif b.hover then
    b.Icon:SetDesaturation(HOVER_GREY)
    b.Icon:SetVertexColor(HOVER, HOVER, HOVER)
  else
    b.Icon:SetDesaturated(true)
    b.Icon:SetVertexColor(IDLE, IDLE, IDLE)
  end
end

local function paintRow(row)
  for _, b in ipairs(row.Statuses) do paint(b) end
end

-- 1.2.1 (TASK-052): a click chooses; Save stores the choices.
local onStatus = Guard.Safe(function(b)
  b.row.selected = b.status
  paintRow(b.row)
end)

local onStatusEnter = Guard.Safe(function(b)
  b.hover = true
  paint(b)
  GameTooltip:SetOwner(b, "ANCHOR_RIGHT")
  GameTooltip:SetText(Format.Escape(Marker.Word(b.status)))
  GameTooltip:Show()
end)

local onStatusLeave = Guard.Safe(function(b)
  b.hover = false
  paint(b)
  if GameTooltip:IsOwned(b) then GameTooltip:Hide() end
end)

local onNote = Guard.Safe(function(b)
  local e = b.row.entry
  local context = {}
  for _, f in ipairs(DETAILS) do context[f] = e[f] end
  context.name = b.row.displayName
  ns.NoteWindow.Open(e.key, context)
end)

local onClose = Guard.Safe(function() frame:Hide() end)

-- Every shown row whose choice differs from what is stored: { status, name, class, race, level,
-- guild } through Store.Save (an existing note keeps its text), then the card closes.
local onSave = Guard.Safe(function()
  for _, row in ipairs(frame.Rows) do
    local e = row.entry
    if e and row.selected and row.selected ~= row.stored then
      local fields = { status = row.selected }
      for _, f in ipairs(DETAILS) do fields[f] = e[f] end
      Store.Save(e.key, fields)
    end
  end
  frame:Hide()
end)
local onHide = Guard.Safe(function() end)

local function statusButton(row, status, i)
  local b = CreateFrame("Button", nil, row)
  b.row, b.status = row, status
  b:SetSize(STATUS, STATUS)
  local fill = b:CreateTexture(nil, "BACKGROUND")
  fill:SetAllPoints()
  fill:SetColorTexture(GOLD_R, GOLD_G, GOLD_B, 0.08)
  b.Plate = { fill, unpack(Hairline.Outline(frame, b, GOLD_R, GOLD_G, GOLD_B, 0.55)) }
  b.Icon = b:CreateTexture(nil, "ARTWORK")
  b.Icon:SetSize(ICON, ICON)
  b.Icon:SetPoint("CENTER")
  b.Icon:SetTexture(Icons.Path(status))
  b:SetScript("OnClick", onStatus)
  b:SetScript("OnEnter", onStatusEnter)
  b:SetScript("OnLeave", onStatusLeave)
  b.index = i
  return b
end

local function newRow()
  local row = CreateFrame("Frame", nil, frame)
  row:SetWidth(COLUMN)
  row.NoteButton = ns.Welcome.Button(row, L["Note"], onNote)
  row.NoteButton.row = row
  row.NoteButton:SetPoint("RIGHT")
  row.Statuses = {}
  for i, status in ipairs(Icons.STATUSES) do row.Statuses[i] = statusButton(row, status, i) end
  local right = row.NoteButton
  for i = #row.Statuses, 1, -1 do
    local b = row.Statuses[i]
    b:SetPoint("RIGHT", right, "LEFT", -(right == row.NoteButton and PART_GAP or STATUS_GAP), 0)
    right = b
  end
  local textWidth = COLUMN - row.NoteButton:GetWidth() - 2 * PART_GAP - #row.Statuses * STATUS
    - (#row.Statuses - 1) * STATUS_GAP
  row.Name = ns.Welcome.Text(row, "GameFontHighlight", textWidth)
  row.Name:SetWordWrap(false)
  row.Name:SetPoint("TOPLEFT")
  row.Details = ns.Welcome.Text(row, "GameFontHighlightSmall", textWidth)
  row.Details:SetWordWrap(false)
  row.Details:SetPoint("TOPLEFT", row.Name, "BOTTOMLEFT", 0, -LINE_GAP)
  local c = Format.Colors.WarmMuted
  row.Details:SetTextColor(c.r, c.g, c.b)
  return row
end

local function build()
  frame = ns.Welcome.Card(NAME, onHide, onClose)
  frame:SetWidth(WIDTH)
  frame:SetMovable(true)
  frame:SetClampedToScreen(true)
  frame:RegisterForDrag("LeftButton")
  frame:SetScript("OnDragStart", Guard.Safe(function(self) self:StartMoving() end))
  frame:SetScript("OnDragStop", Guard.Safe(function(self)
    self:StopMovingOrSizing()
    WindowPosition.Save(frame, "RateCard")
  end))
  heading = ns.Welcome.Text(frame, "GameFontNormal", WIDTH - HEADING_X - EDGE)
  heading:SetPoint("TOPLEFT", HEADING_X, HEADING_Y)
  frame.Heading = heading
  frame.Rows = {}
  for i = 1, GroupWatch.MAX_ROWS do frame.Rows[i] = newRow() end
  -- Cancel then Save, the main action on the far right (1.1.1)
  local save = ns.Welcome.Button(frame, L["Save"], onSave)
  save:SetPoint("BOTTOMRIGHT", -BUTTON_EDGE, BUTTON_EDGE)
  local cancel = ns.Welcome.Button(frame, L["Cancel"], onClose)
  cancel:SetPoint("BOTTOMRIGHT", save, "BOTTOMLEFT", -PART_GAP, 0)
  frame.SaveButton, frame.CancelButton = save, cancel
end

local function fill(row, e)
  row.entry = e
  local note = Store.Get(e.key)
  local name = e.name or (note and note.name) or e.key
  row.displayName = name
  row.Name:SetText(Format.Escape(name))
  row.Name:SetTextColor(Format.ClassColor(e.class))
  row.Details:SetText(Format.Details(e))
  row.stored = note and note.status or nil
  row.selected = row.stored
  paintRow(row)
end

local function render(entries)
  local y = math.min(TOP, HEADING_Y - heading:GetStringHeight() - BLOCK_GAP)
  for i, row in ipairs(frame.Rows) do
    local e = entries[i]
    if e then
      fill(row, e)
      local h = math.max(STATUS, row.Name:GetStringHeight() + LINE_GAP + row.Details:GetStringHeight())
      row:SetHeight(h)
      row:ClearAllPoints()
      row:SetPoint("TOPLEFT", EDGE, y)
      row:Show()
      y = y - h - ROW_GAP
    else
      row.entry = nil
      row:Hide()
    end
  end
  y = y + ROW_GAP - BLOCK_GAP
  frame:SetHeight(-y + BUTTON_H + BUTTON_EDGE)
end

-- The card drawn afresh for entries under text.
local function show(entries, text)
  if not frame then build() end
  heading:SetText(text)
  render(entries)
  WindowPosition.Restore(frame, "RateCard", "TOP", UIParent, "TOP", 0, FIRST_Y)
  frame:Show()
  frame:Raise()
  return true
end

function RateCard.Open(key)
  if not Guard.CanRead(key) or type(key) ~= "string" or key == "" then return false end
  local entries = GroupWatch.Rows(key)
  return show(entries, #entries == 1 and L["Rate the player who left your group?"] or L["Rate the players who left your group?"])
end

function RateCard.OpenParty(id)
  if type(id) ~= "number" then return false end
  local members = GroupWatch.Party(id)
  if members == nil or #members == 0 then
    UIErrorsFrame:AddExternalWarningMessage(Locale.format("Player Codex no longer keeps this party: it keeps your last %d.",
      GroupWatch.MAX_PARTIES))
    return false
  end
  return show(members, #members == 1 and L["Rate the player from your party?"] or L["Rate the players from your party?"])
end

function RateCard.Hide()
  if frame then frame:Hide() end
end
