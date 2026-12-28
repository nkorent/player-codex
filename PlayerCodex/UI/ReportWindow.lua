local _, ns = ...

-- ReportWindow (1.5.0, TASK-058; docs/superpowers/specs/2026-12-28-report-rate-guild-tab-design.md "1. Report a bug";
-- the owner, 2026-12-28: a button that reports a bug opens a window with the text ready to copy, saying to give it to
-- the developer). WoW's chat cannot be copied, so the debug report goes in a box whose text is selected.
--   ReportWindow.Open() -> opened  built on the first Open: PortraitFrameTemplate, the codex portrait, "Report a bug",
--       WIDTH x HEIGHT, movable, its place kept in Store.Setting("windows").ReportWindow (the centre the first time),
--       in UISpecialFrames. Beside the portrait "Give this to the developer" (GameFontNormalLarge, on one line); under
--       the portrait the hint, in Warm Muted, wrapping; under it an inset with a ScrollingEditBoxTemplate box and a
--       MinimalScrollBar (as the note window's field) holding the report: Guard.DebugReport()'s lines joined by
--       newlines, read anew on each Open (when building it fails: its title and the recorded errors); Close at the
--       bottom right. The box takes the focus with its whole text selected; focusing it again or releasing the mouse
--       over it selects it all again, and text typed into it is put back, selected. Close, the close button, Esc in
--       the box and Esc (UISpecialFrames) close it. Nothing protected: it opens in combat and while Blizzard
--       restricts addons
--   ReportWindow.Text() -> text  the report the box shows ("" before the first Open)
--   ReportWindow.Hide(), ReportWindow.IsShown() -> bool
local ReportWindow = {}
ns.ReportWindow = ReportWindow

local Guard, Format, Icons, WindowPosition = ns.Guard, ns.Format, ns.Icons, ns.WindowPosition
local L = ns.L

local NAME = "PlayerCodexReportWindow"
local WIDTH, HEIGHT = 420, 380
local EDGE, BOTTOM = 14, 40 -- the inset's sides and its gap over the window's bottom (Close's row)
local MIN_BUTTON = 84 -- DESIGN.md Buttons: FitToText, at least 84

local frame, field, editBox
local text = ""

-- The report's lines; when building it fails, its title and the recorded errors (the newest is that failure).
local report = Guard.Safe(function() return Guard.DebugReport() end, function()
  local lines = { L["Player Codex debug"] }
  for _, e in ipairs(Guard.Errors()) do lines[#lines + 1] = "  " .. e.msg end
  return lines
end)

local function selectAll() editBox:HighlightText() end

-- The player typed: the report goes back, selected.
local onTextChanged = Guard.Safe(function(_, _, userChanged)
  if not userChanged then return end
  field:SetText(text)
  selectAll()
end)
local onFocus = Guard.Safe(function() selectAll() end)
local close = Guard.Safe(function() frame:Hide() end)

local function build()
  frame = CreateFrame("Frame", NAME, UIParent, "PortraitFrameTemplate")
  frame:SetSize(WIDTH, HEIGHT)
  frame:SetTitle(L["Report a bug"])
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
    WindowPosition.Save(frame, "ReportWindow")
  end))
  frame:SetScript("OnHide", Guard.Safe(function() editBox:ClearFocus() end))
  -- Our own close: the template's calls HideUIPanel, which refuses in combat.
  frame.CloseButton:SetScript("OnClick", close)
  table.insert(UISpecialFrames, NAME)

  frame.Heading = frame:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
  frame.Heading:SetPoint("TOPLEFT", 62, -30)
  frame.Heading:SetPoint("RIGHT", -EDGE, 0)
  frame.Heading:SetJustifyH("LEFT")
  frame.Heading:SetWordWrap(false)
  frame.Heading:SetText(L["Give this to the developer"])
  frame.Hint = frame:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
  frame.Hint:SetPoint("TOPLEFT", 16, -70)
  frame.Hint:SetWidth(WIDTH - 32)
  frame.Hint:SetJustifyH("LEFT")
  local muted = Format.Colors.WarmMuted
  frame.Hint:SetTextColor(muted.r, muted.g, muted.b)
  frame.Hint:SetText(L["Copy it with Ctrl+C (Cmd+C on a Mac) and post it on Player Codex's CurseForge page, with what you were doing."])

  local inset = CreateFrame("Frame", nil, frame, "InsetFrameTemplate")
  inset:SetPoint("TOPLEFT", frame.Hint, "BOTTOMLEFT", -2, -8)
  inset:SetPoint("BOTTOMRIGHT", -EDGE, BOTTOM)
  frame.Inset = inset
  field = CreateFrame("Frame", nil, inset, "ScrollingEditBoxTemplate")
  field:SetPoint("TOPLEFT", 8, -5)
  field:SetPoint("BOTTOMRIGHT", -8, 5)
  editBox = field:GetEditBox()
  field:RegisterCallback("OnTextChanged", onTextChanged, frame)
  field:RegisterCallback("OnEscapePressed", close, frame)
  editBox:HookScript("OnEditFocusGained", onFocus)
  editBox:HookScript("OnMouseUp", onFocus)
  local bar = CreateFrame("EventFrame", nil, inset, "MinimalScrollBar")
  bar:SetPoint("TOPRIGHT", -4, -5)
  bar:SetPoint("BOTTOMRIGHT", -4, 5)
  local scrollBox = field:GetScrollBox()
  ScrollUtil.RegisterScrollBoxWithScrollBar(scrollBox, bar)
  ScrollUtil.AddManagedScrollBarVisibilityBehavior(scrollBox, bar,
    { CreateAnchor("TOPLEFT", field, "TOPLEFT", 0, 0), CreateAnchor("BOTTOMRIGHT", field, "BOTTOMRIGHT", -10, 0) },
    { CreateAnchor("TOPLEFT", field, "TOPLEFT", 0, 0), CreateAnchor("BOTTOMRIGHT", field, "BOTTOMRIGHT", 0, 0) })
  frame.Field = field

  frame.CloseReport = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
  frame.CloseReport:SetText(L["Close"])
  frame.CloseReport:FitToText()
  frame.CloseReport:SetWidth(math.max(MIN_BUTTON, frame.CloseReport:GetWidth()))
  frame.CloseReport:SetPoint("BOTTOMRIGHT", -12, 10)
  frame.CloseReport:SetScript("OnClick", close)

  WindowPosition.Restore(frame, "ReportWindow", "CENTER")
  frame:Hide()
end

function ReportWindow.Open()
  if not frame then build() end
  text = table.concat(report(), "\n")
  field:SetText(text)
  frame:Show()
  frame:Raise()
  editBox:SetFocus()
  selectAll()
  return true
end

function ReportWindow.Text() return text end

function ReportWindow.Hide()
  if frame then frame:Hide() end
end

function ReportWindow.IsShown()
  return frame ~= nil and frame:IsShown()
end
