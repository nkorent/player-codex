local _, ns = ...

-- ImportPreview (TASK-054, 1.3.1; docs/superpowers/specs/2026-12-10-import-preview-design.md; the owner,
-- 2026-12-10: "molim te da kod importa - "view" button fakat prikaze listu novih zapisa koji ce ici. a na
-- tom ekranu sa svim zapisima da ima "import" ili "cancel""): the import preview, for a shared list
-- (Share, after View, once the notes are in) and an addon's import (Import). Built from Blizzard
-- templates on the first Show (DR-009), as the list window is: ButtonFrameTemplate 420 x 466,
-- "Player Codex" with the logo, movable, its place kept as "ImportPreview" (first TOP 0, -120).
--   ImportPreview.Show(label, plan, onImport, fromPlayer) -> shown  plan = Import.Plan's; false, nothing
--       shown, for a plan that is no table. A Show while one shows replaces it: the first plan is
--       dropped, never imported (as a popup of the same kind was replaced).
--   ImportPreview.IsShown()
-- The window: Dialogs.ImportSummary(label, plan, fromPlayer) at 67, -31 beside the portrait (the
-- popup's lines: found, will be imported, skipped, you rate better, a line per reason), wrapping; the
-- inset under it (at 60 at least), each note of plan.toImport in its order as a 38-high row of the
-- list window (the status icon and rating word as the marker settings say, the name escaped in its
-- class colour, "(no surname)" as the list marks it, the comment's first line cut at 60 in Preview
-- Ink), a ScrollBox over an IndexRangeDataProvider giving frames to the visible rows only (NFR-009);
-- with no note to import (only conflicts) "Nothing new to import." in the inset. Cancel, then Import
-- at the bottom right, 8 apart (our own window: the main action on the right). Import hides the
-- window, then runs onImport once; Cancel, the close button and Esc hide it and run nothing. Hiding
-- drops the plan and onImport (the owner, 2026-12-09: as little memory as it can).
local ImportPreview = {}
ns.ImportPreview = ImportPreview

local Guard, Format, Icons, Marker, Names = ns.Guard, ns.Format, ns.Icons, ns.Marker, ns.Names
local WindowPosition = ns.WindowPosition
local L = ns.L

local NAME = "PlayerCodexImportPreview"
local WIDTH, HEIGHT = 420, 466 -- the list window's
local EDGE, BOTTOM = 14, 38 -- the inset's sides and its distance from the bottom
local SUMMARY_X, SUMMARY_Y = 67, 31 -- beside the portrait, as the list's search box
local SUMMARY_W = WIDTH - SUMMARY_X - EDGE
local LIST_TOP, SUMMARY_GAP = 60, 6
local ROW, BAR = 38, 14 -- the list window's row height and scroll bar gutter
local PREVIEW, PREVIEW_TOP = 60, 21
local ICON_X, TEXT_X, WORD_GAP = 10, 34, 4
local MIN_BUTTON, BUTTON_GAP = 84, 8
local FIRST_Y = -120
local NO_SURNAME = "|cffa39b8f" .. L["(no surname)"] .. "|r"

local frame, scrollBox
local entries, onImport -- the shown plan's toImport and the import to run; nil while hidden

local function buildRow(row)
  row.Icon = row:CreateTexture(nil, "ARTWORK")
  row.Icon:SetSize(Icons.SIZES.row, Icons.SIZES.row)
  row.Icon:SetPoint("TOPLEFT", ICON_X, -6)
  row.Name = row:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
  row.Name:SetPoint("RIGHT", -12, 0)
  row.Name:SetJustifyH("LEFT")
  row.Name:SetWordWrap(false)
  row.Word = row:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
  row.Word:SetPoint("RIGHT", row.Name, "LEFT", -WORD_GAP, 0)
  row.Preview = row:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
  row.Preview:SetPoint("TOPRIGHT", -12, -PREVIEW_TOP)
  row.Preview:SetJustifyH("LEFT")
  row.Preview:SetWordWrap(false)
  row.Preview:SetTextColor(Format.Colors.PreviewInk.r, Format.Colors.PreviewInk.g, Format.Colors.PreviewInk.b)
end

local initRow = Guard.Safe(function(row, index)
  if not row.Icon then buildRow(row) end
  local e = entries and entries[index]
  if e == nil then return end
  local icon, word = Marker.ShowIcon(), Marker.ShowWord()
  local x = icon and TEXT_X or ICON_X
  row.Icon:SetTexture(Icons.Path(e.status))
  row.Icon:SetShown(icon)
  local nameX = x
  if word then
    row.Word:SetText(Format.Escape(Marker.Word(e.status)))
    row.Word:SetTextColor(Icons.TextColor(e.status))
    nameX = x + row.Word:GetStringWidth() + WORD_GAP
  end
  row.Word:SetShown(word)
  row.Name:SetPoint("TOPLEFT", nameX, -4)
  row.Preview:SetPoint("TOPLEFT", x, -PREVIEW_TOP)
  local name = Format.Escape(e.name)
  local k, full = Names.Key(e.key)
  if k and not full then name = name .. " " .. NO_SURNAME end
  row.Name:SetText(name)
  row.Name:SetTextColor(Format.ClassColor(e.class))
  row.Preview:SetText(Format.Escape((Format.Truncate(e.comment, 1, PREVIEW))))
end)

local hide = Guard.Safe(function() frame:Hide() end) -- the template's HideUIPanel refuses in combat

local onHide = Guard.Safe(function()
  entries, onImport = nil, nil
  scrollBox:SetDataProvider(CreateIndexRangeDataProvider(0))
end)

local onImportClick = Guard.Safe(function()
  local run = onImport
  frame:Hide()
  if run then run() end
end)

local function button(text)
  local b = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
  b:SetText(text)
  b:FitToText()
  b:SetWidth(math.max(MIN_BUTTON, b:GetWidth()))
  return b
end

local function build()
  frame = CreateFrame("Frame", NAME, UIParent, "ButtonFrameTemplate")
  frame:SetSize(WIDTH, HEIGHT)
  frame:SetTitle(L["Player Codex"])
  frame:SetPortraitToAsset(Icons.LOGO)
  frame:SetToplevel(true)
  frame:SetMovable(true)
  frame:EnableMouse(true)
  frame:SetClampedToScreen(true)
  frame:SetDontSavePosition(true)
  frame:RegisterForDrag("LeftButton")
  frame:SetScript("OnDragStart", Guard.Safe(function(self) self:StartMoving() end))
  frame:SetScript("OnDragStop", Guard.Safe(function(self)
    self:StopMovingOrSizing()
    WindowPosition.Save(frame, "ImportPreview")
  end))
  frame:SetScript("OnHide", onHide)
  frame.CloseButton:SetScript("OnClick", hide)
  table.insert(UISpecialFrames, NAME)

  frame.Summary = frame:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
  frame.Summary:SetPoint("TOPLEFT", SUMMARY_X, -SUMMARY_Y)
  frame.Summary:SetWidth(SUMMARY_W)
  frame.Summary:SetJustifyH("LEFT")

  scrollBox = CreateFrame("Frame", nil, frame.Inset, "WowScrollBoxList")
  scrollBox:SetPoint("TOPLEFT")
  frame.Bar = CreateFrame("EventFrame", nil, frame.Inset, "MinimalScrollBar")
  frame.Bar:SetPoint("TOPLEFT", scrollBox, "TOPRIGHT", 3, -6)
  frame.Bar:SetPoint("BOTTOMLEFT", scrollBox, "BOTTOMRIGHT", 3, 6)
  local view = CreateScrollBoxListLinearView()
  view:SetElementExtent(ROW)
  view:SetElementInitializer("Button", initRow)
  ScrollUtil.InitScrollBoxListWithScrollBar(scrollBox, frame.Bar, view)
  frame.ScrollBox = scrollBox

  frame.Hint = frame.Inset:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
  frame.Hint:SetPoint("CENTER")
  frame.Hint:SetTextColor(Format.Colors.WarmMuted.r, Format.Colors.WarmMuted.g, Format.Colors.WarmMuted.b)
  frame.Hint:SetText(L["Nothing new to import."])

  frame.ImportButton = button(L["Import"])
  frame.ImportButton:SetPoint("BOTTOMRIGHT", -12, 9)
  frame.ImportButton:SetScript("OnClick", onImportClick)
  frame.CancelButton = button(L["Cancel"])
  frame.CancelButton:SetPoint("BOTTOMRIGHT", frame.ImportButton, "BOTTOMLEFT", -BUTTON_GAP, 0)
  frame.CancelButton:SetScript("OnClick", hide)
end

-- The inset from under the summary (at LIST_TOP at least) to BOTTOM.
local function layout()
  local top = math.max(LIST_TOP, SUMMARY_Y + frame.Summary:GetStringHeight() + SUMMARY_GAP)
  local inset = frame.Inset
  inset:ClearAllPoints()
  inset:SetPoint("TOPLEFT", EDGE, -top)
  inset:SetSize(WIDTH - 2 * EDGE, HEIGHT - top - BOTTOM)
  scrollBox:SetSize(WIDTH - 2 * EDGE - BAR, HEIGHT - top - BOTTOM)
end

function ImportPreview.Show(label, plan, fn, fromPlayer)
  if type(plan) ~= "table" or type(plan.toImport) ~= "table" then return false end
  if not frame then build() end
  if frame:IsShown() then frame:Hide() end -- the shown plan is dropped, never imported
  frame.Summary:SetText(ns.Dialogs.ImportSummary(label, plan, fromPlayer))
  layout()
  entries, onImport = plan.toImport, type(fn) == "function" and fn or nil
  frame.Hint:SetShown(#entries == 0)
  scrollBox:SetDataProvider(CreateIndexRangeDataProvider(#entries))
  WindowPosition.Restore(frame, "ImportPreview", "TOP", UIParent, "TOP", 0, FIRST_Y)
  frame:Show()
  frame:Raise()
  return true
end

function ImportPreview.IsShown()
  return frame ~= nil and frame:IsShown()
end
