local _, ns = ...

-- WhatsNew (DESIGN.md What's New Card; PRD-ONB-REQ-028..036, TASK-044): the card that tells a
-- player who already uses Player Codex what a new version added, one gold title and one white
-- guide text per item. The welcome card's frame (Welcome.Card: PortraitFrameTemplate, centred, not
-- movable, in UISpecialFrames), 420 wide from 1.3.2 (TASK-055), its fonts and measures, built on the
-- first Show.
--   WhatsNew.Show(items)  draws items ({ { title, text, version }, ... }, News.Since / Latest) afresh and
--                   shows the card, closing the welcome card (Welcome.Hide); closing it records
--                   nothing about the tour (1.0.1). Nothing while Blizzard restricts addons, in combat or
--                   in a battleground or an arena (Tour.CanShowCard), whoever calls
--   WhatsNew.Hide()  hides it, recording nothing (Tour.Start)
--   WhatsNew.Restore()  brings a card a restriction hid back, when it is wanted and neither
--                   combat nor a battleground forbids it (Tour, one frame after combat ends)
--   WhatsNew.SetMouse(on)  the card's body takes the mouse and its news the wheel, or neither while
--                   combat is on
-- Okay, the close button and Escape end in its OnHide and record newsSeen as the current
-- version (News.Current); "Show the tour" records it and starts the tour at step 1, which
-- hides the card. A restriction hides it and brings it back as it was; that hide,
-- WhatsNew.Hide and the UI hidden around it (Alt+Z) record nothing.
-- Layout: the heading beside the portrait ring, the version under it (Meta); the news from the
-- welcome card's row top (or under the version, when a long heading wraps lower) in a
-- ScrollFrameTemplate 366 wide (the bar right of it, inside the 20 edge; TASK-055, the owner's "a
-- kartica, opcija 2"): each title over its text, 10 between items, and before each release after
-- the first its "Version x.y.z" (Meta) 14 under the text above, the title 4 under it. The card
-- grows in height up to 600; past that the news scrolls, back at its top on every Show. Okay then
-- Show the tour at the bottom right, 8 apart, 12 from the edges.
-- SAFE-009: every handler checks Guard.IsChatLocked() first and reads no game value.
local WhatsNew = {}
ns.WhatsNew = WhatsNew

local Guard, Store, News, Welcome, Locale = ns.Guard, ns.Store, ns.News, ns.Welcome, ns.Locale
local L = ns.L
local LAYOUT = Welcome.LAYOUT

local NAME = "PlayerCodexWhatsNew"
local VERSION_GAP, TITLE_GAP, ITEM_GAP = 4, 2, 10
local WIDTH, GUTTER = 420, 14 -- ScrollFrameTemplate hangs its 8-wide bar 6 right of the frame (SettingsPanel)
local COLUMN = WIDTH - 2 * LAYOUT.EDGE - GUTTER
local MAX_HEIGHT = 600 -- on a 768-high screen, with room around it
local GROUP_GAP, LABEL_GAP = LAYOUT.BLOCK_GAP, 4

local frame, heading, version, scroll, content
local items = {} -- the font strings, { Title, Text } per item, made as a longer list needs them
local labels = {} -- the releases' "Version x.y.z", made as needed
local news = {} -- the items drawn
local wanted, quiet = false, false

local function hideQuietly()
  if not frame then return end
  quiet = true
  frame:Hide()
  quiet = false
end

local function item(i)
  if not items[i] then
    items[i] = { Title = Welcome.Text(content, "GameFontNormal", COLUMN),
      Text = Welcome.Text(content, "GameFontHighlight", COLUMN) }
  end
  return items[i]
end

local function label(i)
  if not labels[i] then labels[i] = Welcome.Text(content, "GameFontDisableSmall", COLUMN) end
  return labels[i]
end

-- fs at y in the news column, shown with text; y moved past it and gap.
local function place(fs, text, y, gap)
  fs:SetText(text)
  fs:ClearAllPoints()
  fs:SetPoint("TOPLEFT", 0, y)
  fs:Show()
  return y - fs:GetStringHeight() - gap
end

-- The version, the news column and the card's height for the news to draw.
local function render()
  version:SetText(Locale.format("Version %s", News.Current()))
  local top = -math.min(LAYOUT.TOP,
    LAYOUT.HEADING_Y - heading:GetStringHeight() - VERSION_GAP - version:GetStringHeight() - LAYOUT.BLOCK_GAP)
  local y, n = 0, 0
  for i, entry in ipairs(news) do
    if i > 1 and entry.version ~= nil and entry.version ~= news[i - 1].version then
      n = n + 1
      y = place(label(n), Locale.format("Version %s", entry.version), y - (GROUP_GAP - ITEM_GAP), LABEL_GAP)
    end
    local fs = item(i)
    y = place(fs.Title, entry.title, y, TITLE_GAP)
    y = place(fs.Text, entry.text, y, ITEM_GAP)
  end
  for i = #news + 1, #items do
    items[i].Title:Hide()
    items[i].Text:Hide()
  end
  for i = n + 1, #labels do labels[i]:Hide() end
  local total = math.max(0, -y - ITEM_GAP)
  local below = LAYOUT.BLOCK_GAP + LAYOUT.BUTTON_H + LAYOUT.BUTTON_EDGE
  local shown = math.min(total, MAX_HEIGHT - top - below)
  scroll:ClearAllPoints()
  scroll:SetPoint("TOPLEFT", LAYOUT.EDGE, -top)
  scroll:SetSize(COLUMN, shown)
  content:SetHeight(total)
  scroll:UpdateScrollChildRect() -- the range (and the bar) for this height, now
  scroll:SetVerticalScroll(0)
  frame:SetHeight(top + shown + below)
end

local function show()
  render()
  frame:EnableMouse(true) -- every caller checked combat (CanShowCard); combat's start turns it off
  scroll:EnableMouseWheel(true)
  frame:Show()
end

local function record()
  Store.SetSetting("newsSeen", News.Current())
end

---------------------------------------------------------------------------
-- Handlers (SAFE-009: the lock first)
---------------------------------------------------------------------------
-- Okay and the close button (our own: the template's calls HideUIPanel, refused in combat).
local function onOkay()
  if Guard.IsChatLocked() then return end
  frame:Hide()
end
onOkay = Guard.Safe(onOkay)

local function onTour()
  if Guard.IsChatLocked() then return end
  Store.SetSetting("newsSeen", News.Current())
  ns.Tour.Start()
end
onTour = Guard.Safe(onTour)

-- Okay, the close button and Escape (CloseSpecialWindows hides the card) end here.
local function onHide()
  if Guard.IsChatLocked() then return end
  if quiet or frame:IsShown() then return end
  wanted = false
  record()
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
local function build()
  frame = Welcome.Card(NAME, onHide, onOkay)
  frame:SetWidth(WIDTH)
  heading = Welcome.Text(frame, "GameFontNormalLarge", WIDTH - LAYOUT.HEADING_X - LAYOUT.EDGE)
  heading:SetPoint("TOPLEFT", LAYOUT.HEADING_X, LAYOUT.HEADING_Y)
  heading:SetText(L["What's new in Player Codex"])
  version = Welcome.Text(frame, "GameFontDisableSmall", WIDTH - LAYOUT.HEADING_X - LAYOUT.EDGE)
  version:SetPoint("TOPLEFT", heading, "BOTTOMLEFT", 0, -VERSION_GAP)
  local tour = Welcome.Button(frame, L["Show the tour"], onTour)
  tour:SetPoint("BOTTOMRIGHT", -LAYOUT.BUTTON_EDGE, LAYOUT.BUTTON_EDGE)
  local okay = Welcome.Button(frame, L["Okay"], onOkay)
  okay:SetPoint("BOTTOMRIGHT", tour, "BOTTOMLEFT", -LAYOUT.BUTTON_GAP, 0)
  scroll, content = Welcome.Scroll(frame, COLUMN)
  frame.Heading, frame.Version, frame.Items, frame.Labels = heading, version, items, labels
  frame.Scroll, frame.Content = scroll, content
  frame.OkayButton, frame.TourButton = okay, tour
  Guard.OnChange(onGuardChange)
end

---------------------------------------------------------------------------
-- API
---------------------------------------------------------------------------
function WhatsNew.Show(list)
  if Guard.IsChatLocked() then return end
  if not ns.Tour.CanShowCard() then return end -- never in combat, a battleground or an arena
  if not frame then build() end
  news, wanted = list, true
  Welcome.Hide()
  show()
end

function WhatsNew.Hide()
  wanted = false
  hideQuietly()
end

function WhatsNew.Restore()
  if Guard.IsChatLocked() then return end
  if wanted and not frame:IsShown() and ns.Tour.CanShowCard() then show() end
end

function WhatsNew.SetMouse(on)
  if not frame then return end
  frame:EnableMouse(on)
  scroll:EnableMouseWheel(on)
end
