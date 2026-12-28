local _, ns = ...

-- HistoryWindow (TASK-058, 1.5.0; docs/superpowers/specs/2026-12-28-guild-sync-design.md "History and
-- Ignore"): every guild change that reached the player about one character, newest first.
--   HistoryWindow.Open(key)  the window for key (a key GuildSync's book holds history for): the name in its
--       class colour and the details from the newest guild note, "Your guild: %s" (the rating word) or
--       "Your guild: %s (they disagree)", then one line a change: date and time, the author, what happened
--       ("new note", "changed the rating", "changed the note", "removed the note"; "Ignored" after it while
--       ignored, the line greyed), the rating and the comment (at most 3 lines), and "· brought by %s" when
--       its deliverer is not the author's named character. Hovering a line shows Ignore (a menu: "Ignore this
--       change", "Ignore everything from %s": the deliverer, or the author who brought it), or Undo on an
--       ignored line. "Your note" or "Write your own note" opens the note window for the player, its details
--       from the newest guild note. Esc closes; the window follows GuildSync.OnChange and closes when the
--       player has no history left. The position is kept (Store windows HistoryWindow).
--   HistoryWindow.Hide(), HistoryWindow.IsShown() -> bool
local HistoryWindow = {}
ns.HistoryWindow = HistoryWindow

local Guard, Store, Format, Icons, Names, Marker = ns.Guard, ns.Store, ns.Format, ns.Icons, ns.Names, ns.Marker
local L, Locale = ns.L, ns.Locale
local WindowPosition = ns.WindowPosition

local NAME = "PlayerCodexHistoryWindow"
local WIDTH, HEIGHT = 340, 420 -- the note window's width; four and a half changes
local LIST_TOP, BOTTOM, ROW, EDGE = 92, 40, 68, 14 -- a row: the head and three lines of comment in CJK fonts
local VIA_MAX = 130 -- "· brought by …" at most this wide
local MIN_BUTTON = 84
local GREY = { 0.5, 0.5, 0.5 } -- DESIGN disabled-grey
local KINDS = {
  new = L["new note@@history: a guildmate wrote a note"],
  rating = L["changed the rating@@history"],
  note = L["changed the note@@history"],
  removed = L["removed the note@@history"],
}

local frame, scrollBox, key
local lines = {} -- the shown player's history, newest first

local function book() return ns.GuildSync and ns.GuildSync.Book() end

local function hex(r, g, b)
  return ("|cff%02x%02x%02x"):format(math.floor(r * 255 + 0.5), math.floor(g * 255 + 0.5), math.floor(b * 255 + 0.5))
end

-- The member an Ignore of this line ignores: who brought it, or its author when they brought it.
local function memberOf(line)
  local authorKey = Names.Key(line.name)
  if line.via ~= nil and line.via ~= authorKey then return line.via, line.viaName or line.via end
  return authorKey, line.name
end

local render -- below

local function changed()
  if ns.GuildSync then ns.GuildSync.Changed(nil) end
end

local onIgnoreChange = Guard.Safe(function(line)
  local b = book()
  if b then b:IgnoreChange(key, line.sum) end
  changed()
end)
local onIgnoreMember = Guard.Safe(function(line)
  local member, name = memberOf(line)
  ns.Dialogs.ConfirmIgnoreMember(name, function()
    local b = book()
    if b and member then b:IgnoreMember(member, name) end
    changed()
  end)
end)

local ignoreMenu = Guard.Safe(function(owner, root)
  local line = owner.line
  local _, name = memberOf(line)
  root:CreateButton(L["Ignore this change"], function() onIgnoreChange(line) end)
  root:CreateButton(Locale.format("Ignore everything from %s", Format.Escape(name or "?")), function()
    onIgnoreMember(line)
  end)
end)

local onIgnore = Guard.Safe(function(b)
  local line = b.line
  if line == nil then return end
  if line.ignored then
    local bk = book()
    if bk then bk:UndoChange(line.sum) end
    return changed()
  end
  MenuUtil.CreateContextMenu(b, ignoreMenu)
end)

local function hover(row, over)
  row.Wash:SetShown(over)
  row.Ignore:SetShown(over)
end
local onRowEnter = Guard.Safe(function(row) hover(row, true) end)
local onRowLeave = Guard.Safe(function(row)
  if not row:IsMouseOver() then hover(row, false) end
end)
local onIgnoreLeave = Guard.Safe(function(b)
  local row = b:GetParent()
  if not row:IsMouseOver() then hover(row, false) end
end)

local function buildRow(row)
  row:SetHeight(ROW)
  row.Wash = row:CreateTexture(nil, "BACKGROUND")
  row.Wash:SetAllPoints()
  row.Wash:SetColorTexture(1, 0.82, 0, 0.1)
  row.Head = row:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
  row.Head:SetPoint("TOPLEFT", 8, -4)
  row.Head:SetJustifyH("LEFT")
  row.Head:SetWordWrap(false)
  row.Via = row:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
  row.Via:SetPoint("TOPRIGHT", -8, -4)
  row.Via:SetJustifyH("RIGHT")
  row.Via:SetWordWrap(false)
  local muted = Format.Colors.WarmMuted
  row.Via:SetTextColor(muted.r, muted.g, muted.b)
  row.Head:SetPoint("RIGHT", row.Via, "LEFT", -6, 0)
  row.Ignore = CreateFrame("Button", nil, row, "UIPanelButtonTemplate")
  row.Ignore:SetPoint("BOTTOMRIGHT", -6, 4)
  -- the comment ends left of the Ignore button's column, so the button never covers it
  row.Body = row:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
  row.Body:SetPoint("TOPLEFT", 8, -20)
  row.Body:SetPoint("RIGHT", row.Ignore, "LEFT", -6, 0)
  row.Body:SetJustifyH("LEFT")
  row.Body:SetJustifyV("TOP")
  row.Body:SetMaxLines(3)
  row.Ignore:SetScript("OnClick", onIgnore)
  row.Ignore:SetScript("OnLeave", onIgnoreLeave)
  row.Ignore:Hide()
  row:SetScript("OnEnter", onRowEnter)
  row:SetScript("OnLeave", onRowLeave)
end

local initRow = Guard.Safe(function(row, index)
  if not row.Head then buildRow(row) end
  local line = lines[index]
  row.line = line
  row.Ignore.line = line
  local now = time()
  local when = (Format.Date(line.at, now) or "") .. " " .. date("%H:%M", line.at)
  local head = when .. "  " .. Format.Escape(line.name or "?") .. "  " .. (KINDS[line.kind] or "")
  if line.ignored then head = head .. " · " .. L["Ignored@@history: a change the player chose to ignore"] end
  row.Head:SetText(head)
  local body = ""
  if line.status then
    body = hex(Icons.TextColor(line.status)) .. Marker.TooltipLabel(line.status) .. "|r"
    local comment = Format.Truncate(line.comment or "", 3, 40)
    if comment ~= "" then body = body .. "  " .. Format.Escape(comment) end
  end
  row.Body:SetText(body)
  local member = memberOf(line)
  local relayed = line.via ~= nil and line.via ~= Names.Key(line.name)
  row.Via:SetText(relayed and Locale.format("· brought by %s", Format.Escape(line.viaName or line.via)) or "")
  -- at most VIA_MAX wide (cut with "…"), so the line's head always keeps room
  row.Via:SetWidth(0)
  row.Via:SetWidth(math.min(row.Via:GetUnboundedStringWidth(), VIA_MAX))
  if line.ignored then
    row.Head:SetTextColor(GREY[1], GREY[2], GREY[3])
    row.Body:SetTextColor(GREY[1], GREY[2], GREY[3])
  else
    row.Head:SetTextColor(1, 0.82, 0)
    row.Body:SetTextColor(1, 1, 1)
  end
  row.Ignore:SetText(line.ignored and L["Undo"] or L["Ignore"])
  row.Ignore:FitToText()
  row.Ignore:SetEnabled(member ~= nil or line.ignored == true)
  hover(row, row:IsMouseOver())
end)

function render()
  local b = book()
  lines = b and b:History(key) or {}
  if #lines == 0 then return frame:Hide() end
  local entries = b:Entries(key)
  local newest = entries[1] or {}
  frame.Name:SetText(Format.Escape(newest.name or lines[1].name or key))
  frame.Name:SetTextColor(Format.ClassColor(newest.class))
  frame.Details:SetText(Format.Details(newest))
  local guildStatus = b:Status(key)
  local differ = false
  for _, e in ipairs(entries) do
    if e.status ~= entries[1].status then differ = true end
  end
  if guildStatus then
    local word = hex(Icons.TextColor(guildStatus)) .. Format.Escape(Marker.Word(guildStatus)) .. "|r"
    frame.Rating:SetText(differ and Locale.format("Your guild: %s (they disagree)", word)
      or Locale.format("Your guild: %s", word))
  else
    frame.Rating:SetText("")
  end
  frame.NoteButton:SetText(Store.Get(key) and L["Your note"] or L["Write your own note"])
  frame.NoteButton:FitToText()
  frame.NoteButton:SetWidth(math.max(MIN_BUTTON, frame.NoteButton:GetWidth()))
  scrollBox:SetDataProvider(CreateIndexRangeDataProvider(#lines), true)
end

local onNote = Guard.Safe(function()
  local b = book()
  local newest = b and b:Entries(key)[1] or {}
  local context = { name = newest.name, class = newest.class, race = newest.race, level = newest.level,
    guild = newest.guild }
  ns.NoteWindow.Open(key, context)
end)

local close = Guard.Safe(function() frame:Hide() end)
local onGuildChange = function()
  if frame and frame:IsShown() and key then render() end
end

local function build()
  frame = CreateFrame("Frame", NAME, UIParent, "PortraitFrameTemplate")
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
    WindowPosition.Save(frame, "HistoryWindow")
  end))
  frame.CloseButton:SetScript("OnClick", close)
  table.insert(UISpecialFrames, NAME)

  frame.Name = frame:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
  frame.Name:SetPoint("TOPLEFT", 62, -30)
  frame.Name:SetPoint("RIGHT", -14, 0)
  frame.Name:SetJustifyH("LEFT")
  frame.Name:SetWordWrap(false)
  frame.Details = frame:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
  frame.Details:SetPoint("TOPLEFT", frame.Name, "BOTTOMLEFT", 0, -2)
  frame.Details:SetPoint("RIGHT", -14, 0)
  frame.Details:SetJustifyH("LEFT")
  frame.Details:SetWordWrap(false)
  local muted = Format.Colors.WarmMuted
  frame.Details:SetTextColor(muted.r, muted.g, muted.b)
  frame.Rating = frame:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
  frame.Rating:SetPoint("TOPLEFT", 16, -70)
  frame.Rating:SetPoint("RIGHT", -14, 0)
  frame.Rating:SetJustifyH("LEFT")
  frame.Rating:SetWordWrap(false)

  local inset = CreateFrame("Frame", nil, frame, "InsetFrameTemplate")
  inset:SetPoint("TOPLEFT", EDGE, -LIST_TOP)
  inset:SetPoint("BOTTOMRIGHT", -EDGE, BOTTOM)
  frame.Inset = inset
  scrollBox = CreateFrame("Frame", nil, inset, "WowScrollBoxList")
  scrollBox:SetPoint("TOPLEFT", 2, -2)
  scrollBox:SetSize(WIDTH - 2 * EDGE - 20, HEIGHT - LIST_TOP - BOTTOM - 4) -- the list view reads its own size
  local bar = CreateFrame("EventFrame", nil, inset, "MinimalScrollBar")
  bar:SetPoint("TOPLEFT", scrollBox, "TOPRIGHT", 3, -4)
  bar:SetPoint("BOTTOMLEFT", scrollBox, "BOTTOMRIGHT", 3, 4)
  local view = CreateScrollBoxListLinearView()
  view:SetElementExtent(ROW)
  view:SetElementInitializer("Button", initRow)
  ScrollUtil.InitScrollBoxListWithScrollBar(scrollBox, bar, view)
  frame.ScrollBox = scrollBox

  frame.NoteButton = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
  frame.NoteButton:SetPoint("BOTTOMRIGHT", -12, 10)
  frame.NoteButton:SetScript("OnClick", onNote)

  if ns.GuildSync then ns.GuildSync.OnChange(onGuildChange) end
  WindowPosition.Restore(frame, "HistoryWindow", "CENTER", UIParent, "CENTER", 180, 0)
  frame:Hide()
end

function HistoryWindow.Open(k)
  if not Guard.CanRead(k) or type(k) ~= "string" or k == "" then return false end
  if not frame then build() end
  key = k
  frame:Show()
  frame:Raise()
  render()
  return frame:IsShown()
end

function HistoryWindow.Hide()
  if frame then frame:Hide() end
end

function HistoryWindow.IsShown()
  return frame ~= nil and frame:IsShown()
end
