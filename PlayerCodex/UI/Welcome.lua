local _, ns = ...

-- Welcome (DESIGN.md Welcome Card; PRD-ONB-REQ-001..007, -017, -019, -020): the card that opens
-- the tour, a PortraitFrameTemplate frame of our own built on the first Show (DR-009), centred,
-- not movable, keeping no position, in UISpecialFrames (Esc closes it).
--   Welcome.Show()  draws it afresh (the markers through MarkerSlot.Set with the player's marker
--                   choices, the names in RAID_CLASS_COLORS via Format.ClassColor); nothing
--                   while Blizzard restricts addons
--   Welcome.Hide()  hides it, recording nothing (Tour.Start)
--   Welcome.Restore()  brings a card a restriction hid back, when it is wanted and neither combat
--                   nor a battleground forbids it (Tour, one frame after combat ends)
--   Welcome.SetMouse(on)  the card's body takes the mouse, or none while combat is on (the
--                   buttons keep theirs)
-- Shared with the What's new card (UI/WhatsNew.lua, TASK-044):
--   Welcome.Card(name, onHide, onClose) -> frame  the card's frame, hidden: PortraitFrameTemplate
--                   titled "Player Codex" with the codex portrait, 360 wide, centred, toplevel,
--                   not movable, keeping no position, its body taking the mouse, onHide its
--                   OnHide, onClose its close button's click, name in UISpecialFrames
--   Welcome.Text(owner, font, width), Welcome.Button(owner, label, onClick)  a left-justified
--                   font string of that width; a UIPanelButtonTemplate button fitted to its
--                   text, at least 84
--   Welcome.Scroll(owner, width) -> scroll, content  1.3.2 (TASK-055, the What's new card's news): a
--                   ScrollFrameTemplate on owner, its bar hidden while nothing scrolls, and its
--                   scroll child, width wide (the bar hangs 6 right of the frame, 8 wide)
--   Welcome.LAYOUT  the card's measures (below)
-- Skip, the close button and Escape end in its OnHide and end the tour as seen (Tour.Stop(true):
-- introSeen, then the news an upgrader has not seen, 1.0.1). A restriction hides
-- it and brings it back as it was; that hide, Welcome.Hide and the UI hidden around it (Alt+Z)
-- record nothing.
-- Layout: 360 wide, the texts in a 320-unit column 20 in from each side; the heading beside the
-- portrait ring; two rows in two columns (the marker slot and the name in the first, 136 wide,
-- the note 8 after it), both names after one marker column (the wider slot) and 4; the slot at
-- most 40% of the first column; the card grows in height only. Start tour then Skip at the
-- bottom right, 8 apart, 12 from the edges.
-- SAFE-009: every handler checks Guard.IsChatLocked() first and reads no game value.
local Welcome = {}
ns.Welcome = Welcome

local Guard, Store, Format, Icons, Marker, MarkerSlot = ns.Guard, ns.Store, ns.Format, ns.Icons, ns.Marker, ns.MarkerSlot
local L = ns.L

local NAME = "PlayerCodexWelcome"
local WIDTH, EDGE = 360, 20 -- DESIGN.md: 360 wide, the texts in a 320-unit column
local COLUMN = WIDTH - 2 * EDGE
local HEADING_X, HEADING_Y = 62, -32 -- beside the 64-unit portrait ring, as the note window's header
local TOP = -84 -- the rows start under the portrait ring (64 at -10, -10) with 10 to spare
local COL1, COL_GAP = 136, 8 -- the rows' first column (marker slot, name) and the gap to the note
local SLOT_MAX = math.floor(COL1 * 0.4) -- the marker slot: at most 40% of the first column
local NAME_GAP, ROW_GAP, BLOCK_GAP = 4, 10, 14
local MIN_BUTTON, BUTTON_GAP, BUTTON_EDGE, BUTTON_H = 84, 8, 12, 22
Welcome.LAYOUT = { WIDTH = WIDTH, EDGE = EDGE, COLUMN = COLUMN, HEADING_X = HEADING_X, HEADING_Y = HEADING_Y,
  TOP = TOP, BLOCK_GAP = BLOCK_GAP, BUTTON_GAP = BUTTON_GAP, BUTTON_EDGE = BUTTON_EDGE, BUTTON_H = BUTTON_H }

local frame, heading, closing
local rows = {}
local wanted, quiet = false, false

local function hideQuietly()
  if not frame then return end
  quiet = true
  frame:Hide()
  quiet = false
end

-- The rows, the closing line and the card's height for the marker choices now in use: both
-- rows' names start after one marker column, the wider of the two slots.
local function render()
  local budget = SLOT_MAX - (Marker.ShowIcon() and Icons.SIZES.row + MarkerSlot.GAP or 0)
  local markerColumn = 0
  for _, row in ipairs(rows) do
    markerColumn = math.max(markerColumn, MarkerSlot.Set(row.slot, row.status, { size = Icons.SIZES.row, budget = budget }))
  end
  local y = math.min(TOP, HEADING_Y - heading:GetStringHeight() - BLOCK_GAP)
  for _, row in ipairs(rows) do
    row.slot.tex:ClearAllPoints()
    row.slot.tex:SetPoint("TOPLEFT", EDGE, y)
    row.name:ClearAllPoints()
    row.name:SetPoint("TOPLEFT", EDGE + markerColumn + NAME_GAP, y - 1)
    row.name:SetWidth(COL1 - markerColumn - NAME_GAP)
    row.name:SetTextColor(Format.ClassColor(row.class))
    y = y - math.max(Icons.SIZES.row, row.note:GetStringHeight() + 1) - ROW_GAP
  end
  y = y + ROW_GAP - BLOCK_GAP
  closing:ClearAllPoints()
  closing:SetPoint("TOPLEFT", EDGE, y)
  y = y - closing:GetStringHeight() - BLOCK_GAP
  frame:SetHeight(-y + BUTTON_H + BUTTON_EDGE)
end

local function show()
  render()
  frame:EnableMouse(not ns.Tour.InCombat())
  frame:Show()
end

---------------------------------------------------------------------------
-- Handlers (SAFE-009: the lock first)
---------------------------------------------------------------------------
local function onStart()
  if Guard.IsChatLocked() then return end
  ns.Tour.Start()
end
onStart = Guard.Safe(onStart)

-- Skip and the close button (our own: the template's calls HideUIPanel, refused in combat).
local function onSkip()
  if Guard.IsChatLocked() then return end
  frame:Hide()
end
onSkip = Guard.Safe(onSkip)

-- Skip, the close button and Escape (CloseSpecialWindows hides the card) end here.
local function onHide()
  if Guard.IsChatLocked() then return end
  if quiet or frame:IsShown() then return end
  wanted = false
  ns.Tour.Stop(true)
end
onHide = Guard.Safe(onHide)

local function onGuardChange()
  if Guard.IsChatLocked() then
    hideQuietly()
    return
  end
  if wanted and ns.Tour.CanShowCard() then show() end
end
onGuardChange = Guard.Safe(onGuardChange)

---------------------------------------------------------------------------
-- Build (first Show)
---------------------------------------------------------------------------
function Welcome.Text(owner, font, width)
  local fs = owner:CreateFontString(nil, "ARTWORK", font)
  fs:SetWidth(width)
  fs:SetJustifyH("LEFT")
  return fs
end

local function text(font, width) return Welcome.Text(frame, font, width) end

local function row(note, name, class, status)
  local r = { slot = MarkerSlot.New(frame), class = class, status = status }
  r.name = text("GameFontHighlight", COL1)
  r.name:SetWordWrap(false)
  r.name:SetText(name) -- invented, the same in every locale (PRD-ONB-REQ-005)
  r.note = text("GameFontHighlight", COLUMN - COL1 - COL_GAP)
  r.note:SetText(note)
  return r
end

function Welcome.Button(owner, label, onClick)
  local b = CreateFrame("Button", nil, owner, "UIPanelButtonTemplate")
  b:SetText(label)
  b:FitToText()
  b:SetWidth(math.max(MIN_BUTTON, b:GetWidth()))
  b:SetScript("OnClick", onClick)
  return b
end

local function button(label, onClick) return Welcome.Button(frame, label, onClick) end

function Welcome.Scroll(owner, width)
  local scroll = CreateFrame("ScrollFrame", nil, owner, "ScrollFrameTemplate")
  scroll.ScrollBar:SetHideIfUnscrollable(true)
  local content = CreateFrame("Frame", nil, scroll)
  content:SetWidth(width)
  scroll:SetScrollChild(content)
  return scroll, content
end

-- The close button gets our own handler: the template's calls HideUIPanel, refused in combat.
function Welcome.Card(name, onHide, onClose)
  local card = CreateFrame("Frame", name, UIParent, "PortraitFrameTemplate")
  card:Hide() -- before its OnHide is set: this hide is no close
  card:SetWidth(WIDTH)
  card:SetPoint("CENTER")
  card:SetTitle(L["Player Codex"])
  card:SetPortraitToAsset(Icons.LOGO)
  card:SetToplevel(true)
  card:SetMovable(false)
  card:SetDontSavePosition(true)
  card:EnableMouse(true)
  card:SetScript("OnHide", onHide)
  card.CloseButton:SetScript("OnClick", onClose)
  table.insert(UISpecialFrames, name)
  return card
end

local function build()
  frame = Welcome.Card(NAME, onHide, onSkip)
  heading = text("GameFontNormalLarge", WIDTH - HEADING_X - EDGE)
  heading:SetPoint("TOPLEFT", HEADING_X, HEADING_Y)
  heading:SetText(L["Don't get fooled twice."])
  rows[1] = row(L["Took the caster ring as a rogue. Never group again."], "Kaelthorn", "ROGUE", "negative")
  rows[2] = row(L["Stayed after the dungeon to help finish my quest."], "Mirelle", "PRIEST", "positive")
  for _, r in ipairs(rows) do
    r.note:SetPoint("TOPLEFT", r.slot.tex, "TOPLEFT", COL1 + COL_GAP, -1)
  end
  closing = text("GameFontHighlight", COLUMN)
  closing:SetText(L["Next time they whisper you “inv”, you'll already know."])

  local start = button(L["Start tour"], onStart) -- the main action on the far right (1.1.1)
  start:SetPoint("BOTTOMRIGHT", -BUTTON_EDGE, BUTTON_EDGE)
  local skip = button(L["Not now"], onSkip)
  skip:SetPoint("BOTTOMRIGHT", start, "BOTTOMLEFT", -BUTTON_GAP, 0)
  frame.StartButton, frame.SkipButton = start, skip
  Guard.OnChange(onGuardChange)
end

---------------------------------------------------------------------------
-- API
---------------------------------------------------------------------------
function Welcome.Show()
  if Guard.IsChatLocked() then return end
  if not frame then build() end
  wanted = true
  show()
end

function Welcome.Hide()
  wanted = false
  hideQuietly()
end

function Welcome.Restore()
  if Guard.IsChatLocked() then return end
  if wanted and not frame:IsShown() and ns.Tour.CanShowCard() then show() end
end

function Welcome.SetMouse(on)
  if frame then frame:EnableMouse(on) end
end
