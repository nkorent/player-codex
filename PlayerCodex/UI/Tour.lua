local _, ns = ...

-- Tour (DESIGN.md Callouts; PRD-ONB-REQ-001..003, -008..027): the six-step tour, the welcome
-- card's auto-show and the combat wait (specs/architecture/04-components/onboarding.md).
--   Tour.Start()     step 1, whatever introSeen says; hides the card; in combat the step waits
--                    (Step() is 1, no callout) and shows when combat ends. Nothing while locked
--   Tour.Stop(seen)  ends the tour; seen == true (Okay, Skip, a close button, the welcome card's
--                    Skip, close button or Escape) records introSeen and makes the auto-show due
--                    again, tried one frame later with its guards: an account with news it has
--                    not seen gets the What's new card after the tour (1.0.1, TASK-046)
--   Tour.Step() -> 1..6 | nil
-- Auto-show (Init "Onboarding"): due from login, tried one frame after PLAYER_ENTERING_WORLD or
-- PLAYER_REGEN_ENABLED and on each unlock, once the world was entered (plan D2). Never in
-- combat, and never in a battleground or an arena (IsInInstance "pvp" or "arena", on top of the
-- PvPMatch restriction); it then stays due for the next try. Once, with no tour running, it
-- shows (PRD-ONB-REQ-029, as amended in 1.0.1 by TASK-046): the welcome card to an account that
-- has not seen the tour, notes or not, recording newsSeen as the current version first when it
-- has no notes (a new player: the tour teaches what the news would, PRD-ONB-REQ-033); else the
-- What's new card with the news after newsSeen (News.Since), when there is any; else nothing.
-- The tour never blocks play: from PLAYER_REGEN_DISABLED the card's and the callout's own bodies
-- take no mouse (their buttons still work), and again from PLAYER_REGEN_ENABLED; a frame shown
-- reads the combat state itself.
-- SAFE-009: every handler checks Guard.IsChatLocked() first; while locked the callout hides and
-- nothing is read; on unlock it comes back at its step (step 1 if 2..4 and the window closed).
local Tour = {}
ns.Tour = Tour

local Guard, Store, NoteWindow, Welcome, WhatsNew, News = ns.Guard, ns.Store, ns.NoteWindow, ns.Welcome, ns.WhatsNew,
  ns.News
local L = ns.L

local NAME = "PlayerCodexCallout"
local TEXT_WIDTH, PAD, PAD_RIGHT, PAD_TOP = 220, 16, 32, 14 -- the text wraps at 220
local WIDTH = PAD + TEXT_WIDTH + PAD_RIGHT -- 268, DESIGN.md's tooltip width
local MIN_BUTTON, BUTTON_GAP, BUTTON_EDGE, BUTTON_H, TEXT_GAP = 84, 8, 12, 22, 12
local GAP = 8 -- from the anchor to the callout's arrow (or its edge, without an arrow)
local ARROW_LONG, ARROW_DEEP = 53, 21 -- GlowBoxArrowTemplate (Blizzard_HelpPlate.xml:105-107)
local ARROW_HALF = ARROW_LONG / 2
local SIDES = { "right", "left", "above", "below" }
-- The arrow per side: its rotation (it points down at 0) and the glow's offset from it, as
-- HelpTip turns them (HelpTip.lua:110, 118-123, 368-378, 656-667).
local ARROW = {
  right = { degrees = 90, x = -4, y = 0 }, left = { degrees = 270, x = 4, y = 0 },
  above = { degrees = 0, x = 0, y = -4 }, below = { degrees = 180, x = 0, y = 4 },
}

local step -- 1..6, or nil: no tour
local waiting = false -- step 1 waits for combat to end
local cardDue, entered = false, false
local callout, text, arrow, nextButton, skipButton, okayButton
local glowBox = false
local showStep -- below: the callout for the current step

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

local function anchorFor(n)
  if n == 1 then return usable(TargetFrame) or usable(SELECTED_CHAT_FRAME) end
  if n == 5 then return usable(SELECTED_CHAT_FRAME) end
  if n >= 2 and n <= 4 then
    local a = NoteWindow.Anchors()
    if a == nil then return nil end
    if n == 2 then return usable(a.statuses) end
    if n == 3 then return usable(a.comment) end
    return usable(a.save)
  end
  return nil
end

local function noteOpen()
  local a = NoteWindow.Anchors()
  return a ~= nil and a.save:IsVisible()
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
-- The callout
---------------------------------------------------------------------------
local function stepText(n)
  if n == 1 then return L["Right-click any player, a name in chat or their portrait, and choose Codex Note."] end
  if n == 2 then return L["Pick how you rate them."] end
  if n == 3 then return L["Write what you want to remember."] end
  if n == 4 then return L["Done? Save."] end
  if n == 5 then
    return L["Their rating now shows next to their name in chat. Hover the name to read your note. All notes: /charactercodex. Settings: Options → AddOns → Player Codex."]
  end
  return L["It works in the Group Finder, /who, Recent Allies and your guild list too, and in every right-click menu. In PvP matches and while Blizzard restricts addons, ratings pause and come back when it ends."]
end

local function hideCallout()
  if callout then callout:Hide() end
end

-- Buttons right-aligned at the bottom, BUTTON_GAP apart: Next left of Skip on steps 3 and 5,
-- Skip alone on 1, 2 and 4, Okay alone on 6.
local function layoutButtons(n)
  nextButton:SetShown(n == 3 or n == 5)
  skipButton:SetShown(n <= 5)
  okayButton:SetShown(n == 6)
  local x = -BUTTON_EDGE
  for _, b in ipairs({ okayButton, skipButton, nextButton }) do
    if b:IsShown() then
      b:ClearAllPoints()
      b:SetPoint("BOTTOMRIGHT", x, BUTTON_EDGE)
      x = x - b:GetWidth() - BUTTON_GAP
    end
  end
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
  local news = News.Since(Store.Setting("newsSeen"))
  if #news > 0 then WhatsNew.Show(news) end
end

---------------------------------------------------------------------------
-- Handlers (SAFE-009: the lock first)
---------------------------------------------------------------------------
local function onNote(event)
  if Guard.IsChatLocked() then return end
  if step == nil or waiting then return end
  local was = step
  if event == "close" then
    if step >= 2 and step <= 4 then step = 1 end
  elseif (step == 1 and event == "open") or (step == 2 and event == "status") or (step == 3 and event == "type")
    or (step == 4 and event == "save") then
    step = step + 1
  end
  if step ~= was then showStep() end
end
onNote = Guard.Safe(onNote)

local function onNext()
  if Guard.IsChatLocked() then return end
  if step == 3 or step == 5 then
    step = step + 1
    showStep()
  end
end
onNext = Guard.Safe(onNext)

local function onFinish()
  if Guard.IsChatLocked() then return end
  Tour.Stop(true)
end
onFinish = Guard.Safe(onFinish)

local function onGuardChange()
  if Guard.IsChatLocked() then
    hideCallout()
    return
  end
  if step and step >= 2 and step <= 4 and not noteOpen() then step = 1 end
  if not inCombat() then
    waiting = false
    showDue()
  end
  if step and not waiting then showStep() end
end
onGuardChange = Guard.Safe(onGuardChange)

-- One frame after the world is entered or combat ends: the waiting step, then the card if due.
local function resume()
  if Guard.IsChatLocked() then return end
  if inCombat() then return end
  if waiting then
    waiting = false
    showStep()
  end
  showDue()
  Welcome.Restore() -- a card a restriction hid while combat was on
  WhatsNew.Restore()
end
resume = Guard.Safe(resume)

-- The callout's and the card's bodies catch no click in the world while combat is on.
local function setMouse(on)
  if callout then callout:EnableMouse(on) end
  Welcome.SetMouse(on)
  WhatsNew.SetMouse(on)
end

local function onEvent(_, event)
  if Guard.IsChatLocked() then
    entered = true
    return
  end
  entered = true
  if event == "PLAYER_REGEN_DISABLED" then
    setMouse(false) -- InCombatLockdown() still reads false here (the client's order)
    return
  end
  if event == "PLAYER_REGEN_ENABLED" then setMouse(true) end
  C_Timer.After(0, resume)
end
onEvent = Guard.Safe(onEvent)

---------------------------------------------------------------------------
-- Build (the first step shown)
---------------------------------------------------------------------------
local function button(label, onClick)
  local b = CreateFrame("Button", nil, callout, "UIPanelButtonTemplate")
  b:SetText(label)
  b:FitToText()
  b:SetWidth(math.max(MIN_BUTTON, b:GetWidth()))
  b:SetScript("OnClick", onClick)
  return b
end

local function build()
  glowBox = defined("GlowBoxTemplate") and defined("GlowBoxArrowTemplate")
  callout = CreateFrame("Frame", NAME, UIParent, glowBox and "GlowBoxTemplate" or "TooltipBackdropTemplate")
  callout:SetFrameStrata("DIALOG") -- as HelpTip.lua:497-501; the Options window is HIGH
  callout:SetToplevel(true)
  callout:EnableMouse(true) -- a click on the box stops there (HelpTipTemplate: HelpTip.xml:3)
  callout:EnableKeyboard(false)
  callout:SetWidth(WIDTH)
  text = callout:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
  text:SetPoint("TOPLEFT", PAD, -PAD_TOP)
  text:SetWidth(TEXT_WIDTH)
  text:SetJustifyH("LEFT")
  callout.Text = text
  local close = CreateFrame("Button", nil, callout, "UIPanelCloseButton")
  close:SetPoint("TOPRIGHT", -4, -4)
  close:SetScript("OnClick", onFinish) -- our own: the template's calls HideUIPanel
  callout.CloseButton = close
  nextButton = button(L["Next"], onNext)
  skipButton = button(L["Skip"], onFinish)
  okayButton = button(L["Okay"], onFinish)
  callout.NextButton, callout.SkipButton, callout.OkayButton = nextButton, skipButton, okayButton
  if glowBox then
    arrow = CreateFrame("Frame", nil, callout, "GlowBoxArrowTemplate")
    arrow.Arrow:ClearAllPoints()
    arrow.Arrow:SetPoint("CENTER") -- as HelpTipTemplateMixin:OnLoad (HelpTip.lua:379-382)
    callout.Arrow = arrow
  end
  callout:Hide()
end

function showStep()
  if not callout then build() end
  text:SetText(stepText(step))
  layoutButtons(step)
  callout:SetHeight(PAD_TOP + text:GetStringHeight() + TEXT_GAP + BUTTON_H + BUTTON_EDGE)
  placeCallout(anchorFor(step))
  callout:EnableMouse(not inCombat())
  callout:Show()
end

---------------------------------------------------------------------------
-- API and registration
---------------------------------------------------------------------------
function Tour.Start()
  if Guard.IsChatLocked() then return end
  Welcome.Hide()
  WhatsNew.Hide()
  cardDue = false
  step, waiting = 1, inCombat()
  if waiting then hideCallout() else showStep() end
end

function Tour.Stop(seen)
  step, waiting = nil, false
  hideCallout()
  if seen == true then
    Store.SetSetting("introSeen", true)
    cardDue = true -- the news the tour did not show, one frame later (resume: its guards)
    C_Timer.After(0, resume)
  end
end

function Tour.Step()
  return step
end

-- For the card (callers checked the lock): the combat state, and whether the card may open.
function Tour.InCombat()
  return inCombat()
end

function Tour.CanShowCard()
  return not inCombat() and not inPvP()
end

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
