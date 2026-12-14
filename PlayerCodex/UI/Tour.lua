local _, ns = ...

-- Tour (1.1.0, TASK-047; docs/superpowers/specs/2026-12-06-tour-v2-and-minimap-button-design.md,
-- DESIGN.md Tour Card; PRD-ONB-REQ-008..027): an eight-step practice tour, and the welcome card's
-- auto-show with its combat, battleground and restriction waits (specs/architecture/04-components/
-- onboarding.md). Each step is a card (the GlowBox callout: a gold title, the text, "Step n of 8",
-- Back and Next, Done on the last) beside a gold ring round what it is about; the tour opens the
-- windows the steps are about and closes what it opened when the step is left:
--   1 the example right-click menu (UI/ExampleMenu.lua), its Codex Note ringed; a click on it is Next
--   2-4 the note window for the example player in practice (nothing is saved): the rating buttons
--       (a rating picked is Next), the note box, Save (Save is Next)
--   5 the chat frame; 6 the minimap button (no ring while it is hidden); 7 the list of notes;
--   8 the settings page (out of combat only), its "How ratings look" ringed
-- A window the player had open before a step stays open; a real note open at step 2 waits for its
-- close ("Close your note window to continue.").
--   Tour.Start()     step 1, whatever introSeen says; hides the welcome and What's new cards; in
--                    combat the card waits and shows when combat ends. Nothing while locked
--   Tour.Stop(seen)  ends the tour and closes what it opened; seen == true (Done, the close button,
--                    Escape, the welcome card's "Not now", close button or Escape) records introSeen
--                    and makes the auto-show due again, tried one frame later with its guards: an
--                    account with news it has not seen gets the What's new card after the tour
--   Tour.Step() -> 1..8 | nil,  Tour.COUNT = 8
-- Auto-show (Init "Onboarding"): due from login, tried one frame after PLAYER_ENTERING_WORLD or
-- PLAYER_REGEN_ENABLED and on each unlock, once the world was entered. Never in combat, a
-- battleground or an arena (it stays due). Once, with no tour running: the welcome card to an
-- account that has not seen the tour, notes or not (newsSeen recorded first when it has no notes:
-- the tour teaches what the news would, PRD-ONB-REQ-033); else the What's new card with the news
-- after newsSeen, when there is any; else nothing.
-- Combat: at PLAYER_REGEN_DISABLED (InCombatLockdown still false) the card and the ring hide and
-- what the tour opened closes; at PLAYER_REGEN_ENABLED the same step shows again.
-- SAFE-009: every handler checks Guard.IsChatLocked() first; while locked the card, the ring, the
-- example menu, the practice window and the list the tour opened hide and nothing is read; the
-- unlock brings the same step back.
local Tour = {}
ns.Tour = Tour

local Guard, Store, NoteWindow, Welcome, WhatsNew, News = ns.Guard, ns.Store, ns.NoteWindow, ns.Welcome, ns.WhatsNew,
  ns.News
local ExampleMenu, MinimapButton, ListWindow, Page = ns.ExampleMenu, ns.MinimapButton, ns.ListWindow,
  ns.SettingsPanel
local L, Locale = ns.L, ns.Locale

local NAME = "PlayerCodexCallout"
local COUNT = 8
Tour.COUNT = COUNT
local PRACTICE_KEY = "#practice" -- no player's key: names never hold "#"
local TEXT_WIDTH, PAD, PAD_RIGHT, PAD_TOP = 220, 16, 32, 14 -- the text wraps at 220
local WIDTH = PAD + TEXT_WIDTH + PAD_RIGHT -- 268, DESIGN.md's tooltip width
local MIN_BUTTON, BUTTON_GAP, BUTTON_EDGE, BUTTON_H, TEXT_GAP = 84, 8, 12, 22, 12
local TITLE_GAP, COUNTER_GAP = 4, 6
local GAP = 8 -- from the ring to the card's arrow (or its edge, without an arrow)
local RING_PAD, FOLLOW = 6, 0.2 -- the ring 6 round its target; its target's rect read again every 0.2 s
local ARROW_LONG, ARROW_DEEP = 53, 21 -- GlowBoxArrowTemplate (Blizzard_HelpPlate.xml:105-107)
local ARROW_HALF = ARROW_LONG / 2
local SIDES = { "right", "left", "above", "below" }
-- The arrow per side: its rotation (it points down at 0) and the glow's offset from it, as
-- HelpTip turns them (HelpTip.lua:110, 118-123, 368-378, 656-667).
local ARROW = {
  right = { degrees = 90, x = -4, y = 0 }, left = { degrees = 270, x = 4, y = 0 },
  above = { degrees = 0, x = 0, y = -4 }, below = { degrees = 180, x = 0, y = 4 },
}

local step -- 1..8, or nil: no tour
local waiting = false -- hidden for combat or a restriction: the same step shows again after
local cardDue, entered = false, false
local callout, title, text, counter, arrow, backButton, nextButton, ring
local glowBox = false
local opened = {} -- what the tour opened and closes again: menu, note, list, settings
local quiet = false -- the tour hides the card itself: its OnHide records nothing
local closingNote = false -- the tour closes the practice window: its "close" is the tour's own
local blocked = false -- step 2-4 with the player's own note open: the practice waits for its close
local elapsed = 0
local showStep, resume, build -- below

---------------------------------------------------------------------------
-- Reading the game (vetted)
---------------------------------------------------------------------------
-- v when it is a readable, finite number, else nil.
local function number(v)
  if Guard.CanRead(v) and type(v) == "number" and v == v and v > -math.huge and v < math.huge then return v end
  return nil
end

local function inCombat()
  local c = InCombatLockdown()
  return not Guard.CanRead(c) or c == true
end

-- True in a battleground or an arena; also when the answer cannot be read (fail closed).
local function inPvP()
  local ok, _, kind = pcall(IsInInstance)
  if not ok or not Guard.CanRead(kind) or type(kind) ~= "string" then return true end
  return kind == "pvp" or kind == "arena"
end

-- The screen in UIParent units.
local function screen()
  return number(UIParent:GetWidth()), number(UIParent:GetHeight())
end

-- f's rectangle in UIParent units { l, b, r, t } while it is a usable anchor: a frame that is
-- shown, readable, of some size and at least partly on screen; else nil. Only read.
local function usable(f)
  if not Guard.CanRead(f) or type(f) ~= "table" then return nil end
  local okShown, shown = pcall(f.IsVisible, f)
  if not okShown or not Guard.CanRead(shown) or shown ~= true then return nil end
  local okRect, rl, rb, rw, rh = pcall(f.GetRect, f)
  if not okRect then return nil end
  local l, b, w, h = number(rl), number(rb), number(rw), number(rh)
  local okScale, rs = pcall(f.GetEffectiveScale, f)
  local scale = okScale and number(rs) or nil
  local base = number(UIParent:GetEffectiveScale())
  local sw, sh = screen()
  if not (l and b and w and h and scale and base and sw and sh) or w <= 0 or h <= 0 or base <= 0 then return nil end
  local s = scale / base -- GetRect is in f's own scale
  local a = { l = l * s, b = b * s, r = (l + w) * s, t = (b + h) * s }
  if a.r <= 0 or a.l >= sw or a.t <= 0 or a.b >= sh then return nil end
  return a
end

-- The client defines template name (GetTemplateInfo returns nothing for an unknown one).
local function defined(name)
  local ok, info = pcall(function() return C_XMLUtil.GetTemplateInfo(name) end)
  return ok and Guard.CanRead(info) and type(info) == "table"
end

---------------------------------------------------------------------------
-- Placement
---------------------------------------------------------------------------
local function clamp(v, lo, hi) return math.max(lo, math.min(hi, v)) end

-- Where a w x h callout goes beside anchor a on an sw x sh screen, depth (the arrow's) plus GAP
-- away: left, bottom and the side, or the centre and nil.
local function place(a, w, h, sw, sh, depth)
  local midX, midY, off = (a.l + a.r) / 2, (a.b + a.t) / 2, GAP + depth
  local function at(side)
    if side == "right" then return a.r + off, midY - h / 2 end
    if side == "left" then return a.l - off - w, midY - h / 2 end
    if side == "above" then return midX - w / 2, a.t + off end
    return midX - w / 2, a.b - off - h
  end
  local function fits(x, y) return x >= 0 and y >= 0 and x + w <= sw and y + h <= sh end
  for _, side in ipairs(SIDES) do
    local x, y = at(side)
    if fits(x, y) then return x, y, side end
  end
  for _, side in ipairs(SIDES) do
    local x, y = at(side)
    if side == "right" or side == "left" then y = clamp(y, 0, sh - h) else x = clamp(x, 0, sw - w) end
    if fits(x, y) then return x, y, side end
  end
  return (sw - w) / 2, (sh - h) / 2, nil
end

-- The arrow on the edge facing a, at a's middle; hidden when that middle is not ARROW_HALF in
-- from both ends of the edge (a slid callout), or without a side.
local function pointArrow(a, side, x, y, w, h)
  if not arrow then return end
  local across = side == "right" or side == "left"
  local mid, from, to
  if side then
    if across then mid, from, to = (a.b + a.t) / 2, y, y + h else mid, from, to = (a.l + a.r) / 2, x, x + w end
  end
  if not side or mid < from + ARROW_HALF or mid > to - ARROW_HALF then
    arrow:Hide()
    return
  end
  local spec, offset = ARROW[side], mid - (from + to) / 2
  SetClampedTextureRotation(arrow.Arrow, spec.degrees)
  SetClampedTextureRotation(arrow.Glow, spec.degrees)
  arrow.Glow:ClearAllPoints()
  arrow.Glow:SetPoint("CENTER", arrow.Arrow, "CENTER", spec.x, spec.y)
  arrow:ClearAllPoints()
  if across then arrow:SetSize(ARROW_DEEP, ARROW_LONG) else arrow:SetSize(ARROW_LONG, ARROW_DEEP) end
  if side == "right" then
    arrow:SetPoint("RIGHT", callout, "LEFT", 0, offset)
  elseif side == "left" then
    arrow:SetPoint("LEFT", callout, "RIGHT", 0, offset)
  elseif side == "above" then
    arrow:SetPoint("TOP", callout, "BOTTOM", offset, 0)
  else
    arrow:SetPoint("BOTTOM", callout, "TOP", offset, 0)
  end
  arrow:Show()
end

local function placeCallout(a)
  local w, h = callout:GetWidth(), callout:GetHeight()
  local sw, sh = screen()
  callout:ClearAllPoints()
  if not (sw and sh) then
    callout:SetPoint("CENTER")
    return pointArrow(nil)
  end
  local x, y, side = (sw - w) / 2, (sh - h) / 2, nil
  if a then x, y, side = place(a, w, h, sw, sh, arrow and ARROW_DEEP or 0) end
  callout:SetPoint("BOTTOMLEFT", UIParent, "BOTTOMLEFT", x, y)
  pointArrow(a, side, x, y, w, h)
end

---------------------------------------------------------------------------
-- The steps
---------------------------------------------------------------------------
local function anchors() return NoteWindow.Anchors() or {} end

-- What step n opens (needs) and the region its ring goes round (nil: no ring, the card centred).
local STEPS = {
  { needs = "menu", ring = function() return ExampleMenu.CodexEntry() end },
  { needs = "note", ring = function() return anchors().statuses end },
  { needs = "note", ring = function() return anchors().comment end },
  { needs = "note", ring = function() return anchors().save end },
  { ring = function() return SELECTED_CHAT_FRAME end },
  { ring = function() return MinimapButton.Frame() end },
  { needs = "list", ring = function() return ListWindow.Frame() end },
  { needs = "settings", ring = function() return Page.LookLabel() end },
}

local function stepTitle(n)
  if n == 1 then return L["Write a note"] end
  if n == 2 then return L["Rate them"] end
  if n == 3 then return L["Add your note"] end
  if n == 4 then return L["Save it"] end
  if n == 5 then return L["See it later"] end
  if n == 6 then return L["Minimap button"] end
  if n == 7 then return L["All your notes"] end
  return L["Settings"]
end

local function stepText(n)
  if n == 1 then
    return L["Right-click any player and choose Codex Note. It works on names in chat, on portraits and in player lists. Try it here: click Codex Note."]
  end
  if n == 2 then
    if blocked then return L["Close your note window to continue."] end
    return L["Pick how you rate this player: positive, neutral or negative."]
  end
  if n == 3 then return L["Write what you want to remember about them."] end
  if n == 4 then return L["Click Save to keep the note. This one is practice, so nothing is kept."] end
  if n == 5 then
    return L["Your rating shows next to their name in chat, in tooltips, in the Group Finder and in player lists. Hover the name to read your note. In PvP matches, ratings pause until the match ends."]
  end
  if n == 6 then return L["Click it to see all your notes. Right-click it for a menu with the settings, the tour and what's new. Drag it to move it."] end
  if n == 7 then return L["Every note in one place. Search by name and filter by rating. Type /charactercodex to open it any time."] end
  return L["Choose how ratings look, show or hide the minimap button, and import notes from other addons. Find this page under Options > AddOns > Player Codex."]
end

-- The settings panel shows (Blizzard's; read, vetted).
local function settingsShown()
  local ok, shown = pcall(function() return SettingsPanel:IsShown() end)
  return ok and Guard.CanRead(shown) and shown == true
end

-- The welcome card or the What's new card when one is due (callers checked the lock and combat).
-- No tour runs while it is due: Tour.Start clears cardDue.
local function showDue()
  if not (cardDue and entered) then return end
  if inPvP() then return end -- stays due
  cardDue = false
  if Store.Setting("introSeen") == false then
    if Store.Count() == 0 then Store.SetSetting("newsSeen", News.Current()) end
    return Welcome.Show()
  end
  local news = News.Since(Store.Setting("newsSeen")) -- every release after it, and a recap (1.3.2: the card scrolls)
  if #news > 0 then WhatsNew.Show(news) end
end


-- Opens what step n (nil: none) needs and closes what the tour opened that it does not. A window
-- the player had open is never marked, so it is never closed. The settings open and close out of
-- combat only.
local function sync(n)
  local needs = n and STEPS[n].needs
  if needs == "menu" then
    if not opened.menu then
      ExampleMenu.Show(function() Tour.Next() end, "Mirelle") -- the welcome card's second example
      opened.menu = true
    end
  elseif opened.menu then
    ExampleMenu.Hide()
    opened.menu = nil
  end
  blocked = false
  if needs == "note" then
    if not opened.note then
      if NoteWindow.IsShown() and not NoteWindow.IsPractice() then
        blocked = true
      else
        NoteWindow.Open(PRACTICE_KEY, { name = ExampleMenu.Name(), class = "PRIEST", practice = true })
        opened.note = true
      end
    end
  elseif opened.note then
    closingNote = true
    NoteWindow.Close()
    closingNote = false
    opened.note = nil
  end
  if needs == "list" then
    if not opened.list and not ListWindow.IsShown() then
      ListWindow.Open()
      opened.list = true
    end
  elseif opened.list then
    ListWindow.Close()
    opened.list = nil
  end
  if needs == "settings" then
    if not opened.settings and not inCombat() and not settingsShown() then
      local id = Page.CategoryID()
      if id ~= nil then
        Settings.OpenToCategory(id)
        opened.settings = true
      end
    end
  elseif opened.settings and not inCombat() then
    HideUIPanel(SettingsPanel)
    opened.settings = nil
  end
end

---------------------------------------------------------------------------
-- The card and the ring
---------------------------------------------------------------------------
local function hideCard()
  quiet = true
  if callout then callout:Hide() end
  if ring then ring:Hide() end
  quiet = false
end

-- The ring round region's rect (PAD out), or hidden; returns the ring's rect, or nil.
local function placeRing(region)
  local a = region and usable(region)
  if not a then
    ring:Hide()
    return nil
  end
  local r = { l = a.l - RING_PAD, b = a.b - RING_PAD, r = a.r + RING_PAD, t = a.t + RING_PAD }
  ring:ClearAllPoints()
  ring:SetPoint("BOTTOMLEFT", UIParent, "BOTTOMLEFT", r.l, r.b)
  ring:SetSize(r.r - r.l, r.t - r.b)
  ring:Show()
  return r
end

local function layout(n)
  title:SetText(stepTitle(n))
  text:SetText(stepText(n))
  counter:SetText(Locale.format("Step %d of %d", n, COUNT))
  backButton:SetShown(n > 1)
  nextButton:SetText(n == COUNT and L["Done"] or L["Next"])
  nextButton:FitToText()
  nextButton:SetWidth(math.max(MIN_BUTTON, nextButton:GetWidth()))
  nextButton:ClearAllPoints()
  nextButton:SetPoint("BOTTOMRIGHT", -BUTTON_EDGE, BUTTON_EDGE)
  backButton:ClearAllPoints()
  backButton:SetPoint("BOTTOMRIGHT", nextButton, "BOTTOMLEFT", -BUTTON_GAP, 0)
  callout:SetHeight(PAD_TOP + title:GetStringHeight() + TITLE_GAP + text:GetStringHeight() + COUNTER_GAP
    + counter:GetStringHeight() + TEXT_GAP + BUTTON_H + BUTTON_EDGE)
end

-- Ring and card where they belong now; called on each show and every FOLLOW s while shown.
local function placeAll()
  local target = not blocked and STEPS[step].ring() or nil
  local r = placeRing(target)
  placeCallout(r)
end

---------------------------------------------------------------------------
-- Moving through the steps
---------------------------------------------------------------------------
function showStep()
  if Guard.IsChatLocked() then return end
  if inCombat() then
    waiting = true
    hideCard()
    sync(nil)
    return
  end
  if not callout then build() end
  sync(step)
  layout(step)
  callout:EnableMouse(true)
  callout:Show()
  placeAll()
end

local function go(n)
  step = n
  showStep()
end

function Tour.Next()
  if Guard.IsChatLocked() then return end
  if step == nil or waiting then return end
  if step == COUNT then return Tour.Stop(true) end
  go(step + 1)
end

function Tour.Back()
  if Guard.IsChatLocked() then return end
  if step == nil or waiting then return end
  if step > 1 then go(step - 1) end
end

local function onNext()
  if Guard.IsChatLocked() then return end
  Tour.Next()
end
onNext = Guard.Safe(onNext)

local function onBack()
  if Guard.IsChatLocked() then return end
  Tour.Back()
end
onBack = Guard.Safe(onBack)

local function onClose()
  if Guard.IsChatLocked() then return end
  Tour.Stop(true)
end
onClose = Guard.Safe(onClose)

-- Escape hides the card (UISpecialFrames): the tour ends as seen; the tour's own hides are quiet.
local function onCardHide()
  if Guard.IsChatLocked() then return end
  if quiet or step == nil or waiting then return end
  Tour.Stop(true)
end
onCardHide = Guard.Safe(onCardHide)

-- While the card shows: the ring and the card follow a target that moved, every FOLLOW s.
local function onFollow(_, dt)
  if Guard.IsChatLocked() then return end
  if step == nil then return end
  elapsed = elapsed + (number(dt) or 0)
  if elapsed < FOLLOW then return end
  elapsed = 0
  placeAll()
end
onFollow = Guard.Safe(onFollow)

-- The practice window's events move the tour on: a rating picked on step 2, Save on step 4; the
-- player's own note closing ends the wait; the practice window closed by the player opens again.
local function onNote(event)
  if Guard.IsChatLocked() then return end
  if step == nil or waiting then return end
  if event == "status" and step == 2 and not blocked then return go(3) end
  if event == "save" and step == 4 then return go(5) end
  if event == "close" and step >= 2 and step <= 4 and not closingNote then
    opened.note = nil
    showStep()
  end
end
onNote = Guard.Safe(onNote)

---------------------------------------------------------------------------
-- Build (first show)
---------------------------------------------------------------------------
local function button(label, onClick)
  local b = CreateFrame("Button", nil, callout, "UIPanelButtonTemplate")
  b:SetText(label)
  b:FitToText()
  b:SetWidth(math.max(MIN_BUTTON, b:GetWidth()))
  b:SetScript("OnClick", onClick)
  return b
end

local function font(template, width)
  local fs = callout:CreateFontString(nil, "ARTWORK", template)
  fs:SetWidth(width)
  fs:SetJustifyH("LEFT")
  return fs
end

function build()
  glowBox = defined("GlowBoxTemplate") and defined("GlowBoxArrowTemplate")
  callout = CreateFrame("Frame", NAME, UIParent, glowBox and "GlowBoxTemplate" or "TooltipBackdropTemplate")
  callout:SetFrameStrata("DIALOG") -- as HelpTip.lua:497-501; the Options window is HIGH
  callout:SetToplevel(true)
  callout:EnableMouse(true) -- a click on the box stops there (HelpTipTemplate: HelpTip.xml:3)
  callout:EnableKeyboard(false)
  callout:SetWidth(WIDTH)
  title = font("GameFontNormal", TEXT_WIDTH)
  title:SetPoint("TOPLEFT", PAD, -PAD_TOP)
  text = font("GameFontHighlight", TEXT_WIDTH)
  text:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -TITLE_GAP)
  counter = font("GameFontDisableSmall", TEXT_WIDTH)
  counter:SetPoint("TOPLEFT", text, "BOTTOMLEFT", 0, -COUNTER_GAP)
  callout.TitleText, callout.Text, callout.Counter = title, text, counter
  local close = CreateFrame("Button", nil, callout, "UIPanelCloseButton")
  close:SetPoint("TOPRIGHT", -4, -4)
  close:SetScript("OnClick", onClose) -- our own: the template's calls HideUIPanel
  callout.CloseButton = close
  nextButton = button(L["Next"], onNext)
  backButton = button(L["Back"], onBack)
  callout.NextButton, callout.BackButton = nextButton, backButton
  if glowBox then
    arrow = CreateFrame("Frame", nil, callout, "GlowBoxArrowTemplate")
    arrow.Arrow:ClearAllPoints()
    arrow.Arrow:SetPoint("CENTER") -- as HelpTipTemplateMixin:OnLoad (HelpTip.lua:379-382)
    callout.Arrow = arrow
  end
  callout:SetScript("OnHide", onCardHide)
  callout:SetScript("OnUpdate", onFollow)
  table.insert(UISpecialFrames, NAME)
  -- The ring: Blizzard's gold GlowBox border with its body cleared, under the card, taking no mouse.
  ring = CreateFrame("Frame", nil, UIParent, glowBox and "GlowBoxTemplate" or "TooltipBackdropTemplate")
  ring:SetFrameStrata("DIALOG")
  ring:EnableMouse(false)
  if ring.BG then ring.BG:Hide() end
  callout.Ring = ring
  hideCard() -- quiet: a new frame is shown, and its first Hide must not end the tour
end

function Tour.Start()
  if Guard.IsChatLocked() then return end
  Welcome.Hide()
  WhatsNew.Hide()
  cardDue = false
  step, waiting = 1, false
  showStep()
end

function Tour.Stop(seen)
  step, waiting, blocked = nil, false, false
  hideCard()
  sync(nil)
  if seen == true then
    Store.SetSetting("introSeen", true)
    cardDue = true -- the news the tour did not show, one frame later (resume: its guards)
    C_Timer.After(0, resume)
  end
end

function Tour.Step()
  return step
end

function Tour.InCombat()
  return inCombat()
end

function Tour.CanShowCard()
  return not inCombat() and not inPvP()
end

---------------------------------------------------------------------------
-- Handlers (SAFE-009: the lock first)
---------------------------------------------------------------------------
-- A restriction hides the card and closes the frames of our own the tour opened (Blizzard's
-- settings stay as they are); its end shows the same step again, out of combat.
local function onGuardChange()
  if Guard.IsChatLocked() then
    hideCard()
    if opened.menu then ExampleMenu.Hide() end
    if opened.note then
      closingNote = true
      NoteWindow.Close()
      closingNote = false
    end
    if opened.list then ListWindow.Close() end
    opened.menu, opened.note, opened.list = nil, nil, nil
    if step then waiting = true end
    return
  end
  if not inCombat() then
    if step and waiting then
      waiting = false
      showStep()
    end
    showDue()
  end
end
onGuardChange = Guard.Safe(onGuardChange)

function resume()
  if Guard.IsChatLocked() then return end
  if inCombat() then return end
  if step and waiting then
    waiting = false
    showStep()
  end
  showDue()
  Welcome.Restore() -- a card a restriction hid while combat was on
  WhatsNew.Restore()
end
resume = Guard.Safe(resume)

local function onEvent(_, event)
  if Guard.IsChatLocked() then
    entered = true
    return
  end
  entered = true
  if event == "PLAYER_REGEN_DISABLED" then
    Welcome.SetMouse(false) -- InCombatLockdown() still reads false here (the client's order)
    WhatsNew.SetMouse(false)
    if step then
      waiting = true
      hideCard()
      sync(nil) -- before the lockdown: the settings the tour opened still close
    end
    return
  end
  if event == "PLAYER_REGEN_ENABLED" then
    Welcome.SetMouse(true)
    WhatsNew.SetMouse(true)
  end
  C_Timer.After(0, resume)
end
onEvent = Guard.Safe(onEvent)

ns.Init.Register("Onboarding", function()
  local events = CreateFrame("Frame")
  events:RegisterEvent("PLAYER_ENTERING_WORLD")
  events:RegisterEvent("PLAYER_REGEN_ENABLED")
  events:RegisterEvent("PLAYER_REGEN_DISABLED")
  events:SetScript("OnEvent", onEvent)
  Guard.OnChange(onGuardChange)
  NoteWindow.Subscribe(onNote)
  cardDue = true
end)
