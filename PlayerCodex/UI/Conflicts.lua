local _, ns = ...

-- Conflicts (TASK-053, 1.3.0; docs/superpowers/specs/2026-12-08-share-notes-design.md; the owner,
-- 2026-12-09): a player the codex has whom a source (an addon's import, a shared list) rates worse
-- is the player's to decide, one page at a time ("lista se po stranicama ... 'next' za iduci
-- konflikt"). Built on the first Show from the welcome card's frame (Welcome.Card), 420 wide,
-- movable, its place kept in Store.Setting("windows").Conflicts, first at TOP 0, -250.
--   Conflicts.Show(list, label) -> shown  list = Import.Plan's conflicts ({ key, name, mine = { status,
--       comment }, theirs = { status, comment } }), label the source's name ("Mirelle", "Character
--       Notes"); false, nothing shown, for no conflicts
-- A page: "n / total" by the close button; the name (class colour from the stored note, white
-- when unknown); "You:" and "<label>:" lines, each the status icon, the rating word (Marker.Word,
-- in its lifted hue) and the comment cut at two lines; Rating and Note, each Keep mine (the
-- default on every page) or Take theirs (UIRadioButtonTemplate); Skip all, then Next ("Done" on
-- the last page) at the bottom right. Next writes only what was taken (Store.Save with status
-- and/or comment), over the note as it is now; a player deleted meanwhile is left alone. Skip
-- all, the close button and Esc close, writing nothing more.
local Conflicts = {}
ns.Conflicts = Conflicts

local Guard, Store, Format, Icons, Marker, WindowPosition = ns.Guard, ns.Store, ns.Format, ns.Icons, ns.Marker,
  ns.WindowPosition
local L, Locale = ns.L, ns.Locale

local NAME = "PlayerCodexConflicts"
local WIDTH, EDGE = 420, 20
local COLUMN = WIDTH - 2 * EDGE
local HEADING_X, HEADING_Y = 62, -32
local TOP = -84
local LINE_GAP, BLOCK_GAP, ICON = 4, 12, 16
local RADIO_X, RADIO_GAP = 90, 140 -- the radios after their label, and the second after the first
local BUTTON_EDGE, BUTTON_GAP, BUTTON_H = 12, 8, 22
local FIRST_Y = -250

local frame
local pages, label, index

local function line(parent)
  local l = CreateFrame("Frame", nil, parent)
  l:SetSize(COLUMN, 1)
  l.Label = ns.Welcome.Text(l, "GameFontNormal", COLUMN)
  l.Label:SetPoint("TOPLEFT")
  l.Label:SetWordWrap(false)
  l.Icon = l:CreateTexture(nil, "ARTWORK")
  l.Icon:SetSize(ICON, ICON)
  l.Word = ns.Welcome.Text(l, "GameFontHighlight", COLUMN - ICON - 4)
  l.Word:SetWordWrap(false)
  l.Comment = ns.Welcome.Text(l, "GameFontHighlight", COLUMN)
  l.Comment:SetMaxLines(2)
  return l
end

local function fill(l, text, side)
  l.Label:SetText(text)
  l.Icon:SetTexture(Icons.Path(side.status))
  l.Word:SetText(Format.Escape(Marker.Word(side.status) or ""))
  l.Word:SetTextColor(Icons.TextColor(side.status))
  l.Comment:SetText(Format.Escape(type(side.comment) == "string" and side.comment or ""))
end

-- l's parts top to bottom from y (the label, then the icon and word, then the comment); the next y.
local function place(l, y)
  l:ClearAllPoints()
  l:SetPoint("TOPLEFT", EDGE, y)
  l.Icon:ClearAllPoints()
  l.Icon:SetPoint("TOPLEFT", l.Label, "BOTTOMLEFT", 0, -LINE_GAP)
  l.Word:ClearAllPoints()
  l.Word:SetPoint("LEFT", l.Icon, "RIGHT", 4, 0)
  l.Comment:ClearAllPoints()
  l.Comment:SetPoint("TOPLEFT", l.Icon, "BOTTOMLEFT", 0, -LINE_GAP)
  local h = l.Label:GetStringHeight() + LINE_GAP + ICON + LINE_GAP + l.Comment:GetStringHeight()
  l:SetHeight(h)
  return y - h - BLOCK_GAP
end

local function choose(mine, theirs, takeTheirs)
  mine:SetChecked(not takeTheirs)
  theirs:SetChecked(takeTheirs)
end

local function render()
  local c = pages[index]
  local note = Store.Get(c.key)
  frame.Counter:SetText(("%d / %d"):format(index, #pages))
  frame.Name:SetText(Format.Escape(c.name or c.key))
  frame.Name:SetTextColor(Format.ClassColor(note and note.class))
  fill(frame.Mine, L["You:"], c.mine)
  fill(frame.Theirs, Locale.format("%s:", Format.Escape(label)), c.theirs)
  local y = math.min(TOP, HEADING_Y - frame.Name:GetStringHeight() - BLOCK_GAP)
  y = place(frame.Mine, y)
  y = place(frame.Theirs, y)
  for _, row in ipairs({ { frame.RatingLabel, frame.RatingMine, frame.RatingTheirs },
    { frame.NoteLabel, frame.NoteMine, frame.NoteTheirs } }) do
    row[1]:ClearAllPoints()
    row[1]:SetPoint("TOPLEFT", EDGE, y - 4)
    row[2]:ClearAllPoints()
    row[2]:SetPoint("TOPLEFT", EDGE + RADIO_X, y)
    row[3]:ClearAllPoints()
    row[3]:SetPoint("TOPLEFT", EDGE + RADIO_X + RADIO_GAP, y)
    y = y - 26
  end
  choose(frame.RatingMine, frame.RatingTheirs, false)
  choose(frame.NoteMine, frame.NoteTheirs, false)
  frame.NextButton:SetText(index == #pages and L["Done"] or L["Next"])
  frame.NextButton:FitToText()
  frame.NextButton:SetWidth(math.max(84, frame.NextButton:GetWidth()))
  frame:SetHeight(-(y - BLOCK_GAP) + BUTTON_H + BUTTON_EDGE)
end

local onRadio = Guard.Safe(function(b)
  choose(b.mine, b.theirs, b == b.theirs)
end)

local onNext = Guard.Safe(function()
  local c = pages[index]
  if Store.Get(c.key) ~= nil then
    local fields = {}
    if frame.RatingTheirs:GetChecked() then fields.status = c.theirs.status end
    if frame.NoteTheirs:GetChecked() then fields.comment = type(c.theirs.comment) == "string" and c.theirs.comment or "" end
    if next(fields) then Store.Save(c.key, fields) end
  end
  if index < #pages then
    index = index + 1
    render()
  else
    frame:Hide()
  end
end)

local onClose = Guard.Safe(function() frame:Hide() end)
local onHide = Guard.Safe(function() end)

local function radio(text)
  local b = CreateFrame("CheckButton", nil, frame, "UIRadioButtonTemplate")
  b.text:SetText(text)
  b:SetScript("OnClick", onRadio)
  return b
end

local function pair(mineName, theirsName)
  local mine, theirs = radio(L["Keep mine"]), radio(L["Take theirs"])
  for _, b in ipairs({ mine, theirs }) do b.mine, b.theirs = mine, theirs end
  frame[mineName], frame[theirsName] = mine, theirs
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
    WindowPosition.Save(frame, "Conflicts")
  end))
  frame.Counter = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  frame.Counter:SetPoint("TOPRIGHT", -30, -6) -- in the title strip, left of the close button
  frame.Name = ns.Welcome.Text(frame, "GameFontNormalLarge", WIDTH - HEADING_X - EDGE)
  frame.Name:SetPoint("TOPLEFT", HEADING_X, HEADING_Y)
  frame.Name:SetWordWrap(false)
  frame.Mine, frame.Theirs = line(frame), line(frame)
  frame.RatingLabel = ns.Welcome.Text(frame, "GameFontNormal", RADIO_X - 8)
  frame.RatingLabel:SetText(L["Rating"])
  frame.NoteLabel = ns.Welcome.Text(frame, "GameFontNormal", RADIO_X - 8)
  frame.NoteLabel:SetText(L["Note"])
  pair("RatingMine", "RatingTheirs")
  pair("NoteMine", "NoteTheirs")
  frame.NextButton = ns.Welcome.Button(frame, L["Next"], onNext)
  frame.NextButton:SetPoint("BOTTOMRIGHT", -BUTTON_EDGE, BUTTON_EDGE)
  frame.SkipButton = ns.Welcome.Button(frame, L["Skip all"], onClose)
  frame.SkipButton:SetPoint("BOTTOMRIGHT", frame.NextButton, "BOTTOMLEFT", -BUTTON_GAP, 0)
end

function Conflicts.Show(list, sourceLabel)
  if type(list) ~= "table" or #list == 0 then return false end
  if not frame then build() end
  pages, label, index = list, type(sourceLabel) == "string" and sourceLabel or "", 1
  render()
  WindowPosition.Restore(frame, "Conflicts", "TOP", UIParent, "TOP", 0, FIRST_Y)
  frame:Show()
  frame:Raise()
  return true
end
