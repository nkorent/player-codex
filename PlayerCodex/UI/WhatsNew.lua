local _, ns = ...

-- WhatsNew (DESIGN.md What's New Card; PRD-ONB-REQ-028..036, TASK-044): the card that tells a
-- player who already uses Player Codex what a new version added, one gold title and one white
-- guide line per item. The welcome card's frame (Welcome.Card: PortraitFrameTemplate, 360 wide,
-- centred, not movable, in UISpecialFrames), its fonts and measures, built on the first Show.
--   WhatsNew.Show(items, intro)  draws items ({ { title, text }, ... }, News.Since / Latest)
--                   afresh and shows the card, closing the welcome card (Welcome.Hide); intro
--                   true (the auto-show for an account that never saw the tour) makes closing
--                   record introSeen too. Nothing while Blizzard restricts addons, in combat or
--                   in a battleground or an arena (Tour.CanShowCard), whoever calls
--   WhatsNew.Hide()  hides it, recording nothing (Tour.Start)
--   WhatsNew.Restore()  brings a card a restriction hid back, when it is wanted and neither
--                   combat nor a battleground forbids it (Tour, one frame after combat ends)
--   WhatsNew.SetMouse(on)  the card's body takes the mouse, or none while combat is on
-- Okay, the close button and Escape end in its OnHide and record newsSeen as the current
-- version (News.Current); "Show the tour" records it and starts the tour at step 1, which
-- hides the card. A restriction hides it and brings it back as it was; that hide,
-- WhatsNew.Hide and the UI hidden around it (Alt+Z) record nothing.
-- Layout: the heading beside the portrait ring, the version under it (Meta); the items from
-- the welcome card's row top (or under the version, when a long heading wraps lower), each
-- title over its line in the 320-unit column, the card growing in height only. Okay then
-- Show the tour at the bottom right, 8 apart, 12 from the edges.
-- SAFE-009: every handler checks Guard.IsChatLocked() first and reads no game value.
local WhatsNew = {}
ns.WhatsNew = WhatsNew

local Guard, Store, News, Welcome, Locale = ns.Guard, ns.Store, ns.News, ns.Welcome, ns.Locale
local L = ns.L
local LAYOUT = Welcome.LAYOUT

local NAME = "PlayerCodexWhatsNew"
local VERSION_GAP, TITLE_GAP, ITEM_GAP = 4, 2, 10

local frame, heading, version
local items = {} -- the font strings, { Title, Text } per item, made as a longer list needs them
local news = {} -- the items drawn
local wanted, quiet, intro = false, false, false

local function hideQuietly()
  if not frame then return end
  quiet = true
  frame:Hide()
  quiet = false
end

local function item(i)
  if not items[i] then
    items[i] = { Title = Welcome.Text(frame, "GameFontNormal", LAYOUT.COLUMN),
      Text = Welcome.Text(frame, "GameFontHighlight", LAYOUT.COLUMN) }
  end
  return items[i]
end

-- The version, the items and the card's height for the news to draw.
local function render()
  version:SetText(Locale.format("Version %s", News.Current()))
  local y = math.min(LAYOUT.TOP,
    LAYOUT.HEADING_Y - heading:GetStringHeight() - VERSION_GAP - version:GetStringHeight() - LAYOUT.BLOCK_GAP)
  for i, entry in ipairs(news) do
    local fs = item(i)
    fs.Title:SetText(entry.title)
    fs.Title:ClearAllPoints()
    fs.Title:SetPoint("TOPLEFT", LAYOUT.EDGE, y)
    fs.Title:Show()
    y = y - fs.Title:GetStringHeight() - TITLE_GAP
    fs.Text:SetText(entry.text)
    fs.Text:ClearAllPoints()
    fs.Text:SetPoint("TOPLEFT", LAYOUT.EDGE, y)
    fs.Text:Show()
    y = y - fs.Text:GetStringHeight() - ITEM_GAP
  end
  for i = #news + 1, #items do
    items[i].Title:Hide()
    items[i].Text:Hide()
  end
  y = y + ITEM_GAP - LAYOUT.BLOCK_GAP
  frame:SetHeight(-y + LAYOUT.BUTTON_H + LAYOUT.BUTTON_EDGE)
end

local function show()
  render()
  frame:EnableMouse(true) -- every caller checked combat (CanShowCard); combat's start turns it off
  frame:Show()
end

local function record()
  Store.SetSetting("newsSeen", News.Current())
  if intro then Store.SetSetting("introSeen", true) end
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
  heading = Welcome.Text(frame, "GameFontNormalLarge", LAYOUT.WIDTH - LAYOUT.HEADING_X - LAYOUT.EDGE)
  heading:SetPoint("TOPLEFT", LAYOUT.HEADING_X, LAYOUT.HEADING_Y)
  heading:SetText(L["What's new in Player Codex"])
  version = Welcome.Text(frame, "GameFontDisableSmall", LAYOUT.WIDTH - LAYOUT.HEADING_X - LAYOUT.EDGE)
  version:SetPoint("TOPLEFT", heading, "BOTTOMLEFT", 0, -VERSION_GAP)
  local tour = Welcome.Button(frame, L["Show the tour"], onTour)
  tour:SetPoint("BOTTOMRIGHT", -LAYOUT.BUTTON_EDGE, LAYOUT.BUTTON_EDGE)
  local okay = Welcome.Button(frame, L["Okay"], onOkay)
  okay:SetPoint("BOTTOMRIGHT", tour, "BOTTOMLEFT", -LAYOUT.BUTTON_GAP, 0)
  frame.Heading, frame.Version, frame.Items = heading, version, items
  frame.OkayButton, frame.TourButton = okay, tour
  Guard.OnChange(onGuardChange)
end

---------------------------------------------------------------------------
-- API
---------------------------------------------------------------------------
function WhatsNew.Show(list, upgrade)
  if Guard.IsChatLocked() then return end
  if not ns.Tour.CanShowCard() then return end -- never in combat, a battleground or an arena
  if not frame then build() end
  news, intro, wanted = list, upgrade == true, true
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
  if frame then frame:EnableMouse(on) end
end
