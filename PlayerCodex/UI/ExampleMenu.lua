local _, ns = ...

-- The tour's example right-click menu (1.1.0, TASK-047; docs/superpowers/specs/2026-12-06-tour-v2-
-- and-minimap-button-design.md): an addon cannot open the game's own menu for a player, so step 1
-- shows this one, in the game's menu look, beside the chat: the example player's name, then
-- "Whisper", "Invite" and "Codex Note". Only Codex Note reacts.
--   ExampleMenu.Show(onCodexNote, name)  builds it on first use and shows it titled name (the
--                    welcome card's example player); a click on Codex Note calls onCodexNote (the
--                    tour moves on). Nothing while Blizzard restricts addons
--   ExampleMenu.Hide()  hides it
--   ExampleMenu.CodexEntry() -> the Codex Note row (the tour rings it), or nil before the first Show
--   ExampleMenu.Name() -> the name it was last shown with, or nil
-- SAFE-009: Show and the click check Guard.IsChatLocked() first and read no game value.
local ExampleMenu = {}
ns.ExampleMenu = ExampleMenu

local Guard = ns.Guard
local L = ns.L

local WIDTH, ROW_H, PAD, TITLE_GAP = 160, 18, 10, 4
local frame, codexRow, onCodex, shownName

local click = Guard.Safe(function()
  if Guard.IsChatLocked() then return end
  if onCodex then onCodex() end
end)

local function row(label, live)
  local b = CreateFrame("Button", nil, frame)
  b:SetHeight(ROW_H)
  local fs = b:CreateFontString(nil, "ARTWORK", live and "GameFontHighlightSmall" or "GameFontDisableSmall")
  fs:SetPoint("LEFT")
  fs:SetPoint("RIGHT")
  fs:SetJustifyH("LEFT")
  fs:SetText(label)
  b.Text = fs
  if live then
    b:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight", "ADD")
    b:SetScript("OnClick", click)
  end
  return b
end

local function build()
  frame = CreateFrame("Frame", nil, UIParent, "TooltipBackdropTemplate")
  frame:SetFrameStrata("DIALOG")
  frame:SetWidth(WIDTH)
  local title = frame:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
  title:SetPoint("TOPLEFT", PAD, -PAD)
  title:SetPoint("TOPRIGHT", -PAD, -PAD)
  title:SetJustifyH("LEFT")
  frame.Title = title
  frame.Whisper = row(L["Whisper"], false)
  frame.Invite = row(L["Invite"], false)
  codexRow = row(L["Codex Note"], true)
  frame.CodexNote = codexRow
  frame:SetPoint("BOTTOMLEFT", SELECTED_CHAT_FRAME or UIParent, "TOPLEFT", 40, 24)
  frame:Hide()
end

function ExampleMenu.Show(onCodexNote, name)
  if Guard.IsChatLocked() then return end
  if not frame then build() end
  onCodex, shownName = onCodexNote, name
  frame.Title:SetText(name)
  -- the rows under the title as tall as it is drawn, the frame round them
  local y = -PAD - frame.Title:GetStringHeight() - TITLE_GAP
  for i, b in ipairs({ frame.Whisper, frame.Invite, codexRow }) do
    b:ClearAllPoints()
    b:SetPoint("TOPLEFT", PAD, y - (i - 1) * ROW_H)
    b:SetPoint("TOPRIGHT", -PAD, y - (i - 1) * ROW_H)
  end
  frame:SetHeight(-(y - 3 * ROW_H) + PAD)
  frame:Show()
end

function ExampleMenu.Name()
  return shownName
end

function ExampleMenu.Hide()
  if frame then frame:Hide() end
end

function ExampleMenu.CodexEntry()
  return codexRow
end
