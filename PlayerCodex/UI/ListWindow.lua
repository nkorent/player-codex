local _, ns = ...

-- ListWindow (DR-009; DESIGN.md List Window, Empty State): the "Player Codex" list /playercodex
-- opens (LIST-001). Built from Blizzard templates on the first Open, never at file load; at load
-- it only hands Slash its opener.
--   ListWindow.Open()   shows (and raises) the list and renders it at once
--   ListWindow.IsShown()  whether the list shows (1.1.0: the minimap button toggles it)
--   ListWindow.Close()  hides it (the close button and Esc do this)
--   Add note… (1.4.0, TASK-057): in the top row, 8 before the first status toggle (UIPanelButtonTemplate,
--       FitToText, at least 84, at most ADD_MAX), in every state (empty, full, locked); a click opens the
--       note window for a typed name (NoteWindow.OpenNew). The search box takes the width left, 8 short of
--       it (159 in English; at least 110 with ADD_MAX). The empty list's inset starts under the row, as the
--       list's does (316 high, DESIGN.md Empty list)
--   ListWindow.SetImportSource(source) -> ok  Import's hook for the empty state (TASK-040): a
--       table with List(), State(id) -> enabled, line and Start(id), once; anything else or a
--       second source: false. The empty state imports from List's first enabled entry: the
--       button "Import from %s" (its label; FitToText, at least 200) and State's line under it in
--       Warm Muted, the area hidden while that source finds nothing; with no entry enabled, no
--       button and the line "To import from other addons, they need to be active in the game
--       during the import." (IMP-028); while locked, no button and the amber paused line, the
--       source never asked
-- Every note, newest edit first, filtered by the search text (name or comment, Util.fold, plain
-- find) and the status toggles; a ScrollBox over an IndexRangeDataProvider gives frames to the
-- visible rows only (NFR-009). While Guard.IsChatLocked(): the amber strip, Options disabled
-- with its reason, the import source never asked (SAFE-009: only saved notes and the search
-- box's own text, vetted, are read). Open renders at once; a typed letter, a toggle, a Store
-- save/delete, a marker setting (MARKER_KEYS, LIST-015) or a Guard change schedules one pass on
-- the next frame; a hidden window does no work, and the snapshot, with the folded text a search
-- matches against, is rebuilt only after a save or delete.
-- Markers (DR-015, MARK-020/022): a row shows the 16-unit status icon while it shows and the
-- rating word (escaped, lifted hue) at the start of its name line while the word shows; with
-- the word alone the icon column closes up, so name line and preview share one left edge. The
-- status toggles keep their icons; their tooltips name Marker.Word, also one shown when a
-- marker setting changes.
-- Long translations (LOC-006, TASK-020): the strip wraps to two lines and grows, the empty
-- state's heading, copy and import line wrap, and the empty window grows only when they need it.
local ListWindow = {}
ns.ListWindow = ListWindow

local Guard, Store, Format, Icons, Names, Util = ns.Guard, ns.Store, ns.Format, ns.Icons, ns.Names, ns.Util
local Marker = ns.Marker
local L, Locale = ns.L, ns.Locale
local WindowPosition, Hairline = ns.WindowPosition, ns.Hairline

local NAME = "PlayerCodexListWindow"
local WIDTH, HEIGHT, EMPTY_HEIGHT = 420, 466, 316 -- DESIGN.md list-window, Empty list (1.4.0: 296 + 20)
local EDGE, BOTTOM = 14, 38 -- the inset's sides and its distance from the bottom
local LIST_TOP = 60 -- where the strip or the inset starts, under the top row (empty too since 1.4.0)
local STRIP, STRIP_GAP = 20, 6 -- the restriction strip (at least) and the gap under it
local STRIP_TEXT = WIDTH - 2 * EDGE - 30 -- 362: the strip's text, from the pause mark to 8 short of its end
local AREA_LINE = 280 -- the empty state's copy width (DESIGN.md Empty State)
local ROW, BAR = 38, 14 -- row height (DESIGN row-height); the scroll bar's gutter
local PREVIEW = 60 -- characters in a row's one-line preview (Format.Truncate)
local PREVIEW_TOP = 21 -- the preview's top edge under the row's (DESIGN.md: preview at y21)
local MIN_BUTTON = 84 -- FitToText, at least this wide (DESIGN.md Buttons, LOC-006)
local IMPORT_BUTTON = 200 -- the empty state's import button: FitToText, at least 200 (DESIGN.md Buttons)
local IDLE = 0.55 -- an off toggle's vertex (Checked-Plate)
local ICON_X, TEXT_X = 10, 34 -- a row's icon column, and where its name line and preview start after it
local WORD_GAP = 4 -- between a row's rating word and its name
local MARKER_KEYS = { markerShowIcon = true, markerShowWord = true, markerWordSource = true, markerWords = true }
-- 1.3.0 (TASK-053): sharing and the received lists
local MAX_SHARE = 500 -- Share sends the first 500
local RECEIVED_W, RECEIVED_ROW = 180, 40 -- the received-lists dropdown, and the row it takes (its art reaches
local ART_SIDE = 8 -- 7 above and 9 under its 25: 40 keeps it off the inset), and its art past each side
local BUTTON_GAP = 8
-- 1.4.0 (TASK-057): Add note… ends 8 before the first status toggle (24 wide, 28 apart, from EDGE): 102 from
-- the right; the search box starts at 67 (its art at 62) and keeps at least 110
local ADD_RIGHT = EDGE + 2 * 28 + 24 + BUTTON_GAP
local SEARCH_X, SEARCH_MIN = 67, 110
local ADD_MAX = WIDTH - ADD_RIGHT - BUTTON_GAP - SEARCH_X - SEARCH_MIN -- 133
local GOLD_R, GOLD_G, GOLD_B = Util.rgb("ffd100") -- DESIGN gold (plates, washes)
local AMBER_R, AMBER_G, AMBER_B = Util.rgb("eaab22") -- DESIGN status-neutral (the strip's tint)
local GOLD, MUTED = "|cffffd100", "|cffa39b8f" -- gold and muted-warm, inline
local NO_SURNAME = MUTED .. L["(no surname)"] .. "|r"

local frame, search, scrollBox, source
local lists, chosenList = {}, nil -- Store.Lists() at the snapshot; the received list the window shows (nil: all)
local listsChanged = true -- the received menu is built again only then (a keystroke builds nothing)
local notes, keys, shown = {}, {}, {} -- the Store.All() snapshot, its keys newest first, the filtered keys
local folded = {} -- key -> { name, comment } folded for matching, filled as a search reaches the note
local guildFolded = {} -- the same for the Guild notes tab (1.5.0)
local on = { positive = true, neutral = true, negative = true }
local stale, pending, refilter = true, false, false
-- 1.5.0 (TASK-058): the tabs, shown while Guild sync runs; "mine" or "guild". The Guild notes tab reads
-- GuildSync's book through Rating.GuildView; guildKeys is its snapshot, newest edit first.
local tab, tabsShown, guildOn, guildKeys, mineCount = "mine", false, false, {}, 0
local TABS = { "mine", "guild", "received" } -- 1.5.0: My notes, Guild notes, Received (the owner's order)
local GUILD_MARK = "Interface\\Icons\\achievement_guildperk_havegroup willtravel" -- Blizzard's own (ClubFinder)
local MARK = 12 -- the shared mark's size

local function color(c) return c.r, c.g, c.b end

-- wrap: a sentence, in white (HIGHLIGHT_FONT_COLOR), wrapping at the tooltip's width (LOC-006)
local function tip(owner, text, wrap)
  GameTooltip:SetOwner(owner, "ANCHOR_RIGHT")
  if wrap then GameTooltip:SetText(text, 1, 1, 1, 1, true) else GameTooltip:SetText(text) end
  GameTooltip:Show()
end
local function untip(owner)
  if GameTooltip:IsOwned(owner) then GameTooltip:Hide() end
end

-- Data
local function newer(a, b)
  local x, y = notes[a].updated, notes[b].updated
  if x ~= y then return x > y end
  return a < b
end

local function snapshot()
  notes, keys, folded, guildFolded = Store.All(), {}, {}, {}
  mineCount = 0
  for key, note in pairs(notes) do
    keys[#keys + 1] = key
    if note.list == nil then mineCount = mineCount + 1 end
  end
  table.sort(keys, newer)
  lists = Store.Lists()
  guildKeys = {}
  local sync = ns.GuildSync
  guildOn = sync ~= nil and sync.Enabled() == true
  tabsShown = guildOn or #lists > 0
  if (tab == "guild" and not guildOn) or (tab == "received" and #lists == 0) then tab = "mine" end
  local book = guildOn and sync.Book()
  if book then
    for _, key in ipairs(book:Keys()) do
      if ns.Rating.GuildView(key) then guildKeys[#guildKeys + 1] = key end
    end
    table.sort(guildKeys, function(a, b)
      local x, y = ns.Rating.GuildView(a).updated, ns.Rating.GuildView(b).updated
      if x ~= y then return x > y end
      return a < b
    end)
  end
  local still = false
  for _, l in ipairs(lists) do
    if l.list == chosenList then still = true end
  end
  if not still then chosenList = nil end
  listsChanged = true
  stale = false
end

-- The search box's text, folded and trimmed ("" when it is not readable text).
local function needle()
  local text = search:GetText()
  if not Guard.CanRead(text) or type(text) ~= "string" then return "" end
  return Util.fold(Util.trim(text))
end

local function anyOn() return on.positive or on.neutral or on.negative end

-- The note's name and comment folded, once per snapshot: a keystroke would otherwise fold
-- every note again (milliseconds of string work at 5,000 notes with long comments, NFR-009).
local function foldedText(key)
  local cache = tab == "guild" and guildFolded or folded
  local text = cache[key]
  if not text then
    local note = tab == "guild" and ns.Rating.GuildView(key) or notes[key]
    text = { name = Util.fold(note.name or key), comment = Util.fold(tab == "guild" and note.text or note.comment) }
    cache[key] = text
  end
  return text
end

local function filter()
  shown = {}
  if not anyOn() then return end
  local find = needle()
  local guild = tab == "guild"
  for _, key in ipairs(guild and guildKeys or keys) do
    local note = guild and ns.Rating.GuildView(key) or notes[key]
    local inTab = guild or (tab == "mine" and note.list == nil)
      or (tab == "received" and note.list ~= nil and (chosenList == nil or note.list == chosenList))
    if note and on[note.status] and inTab then
      if find == "" then
        shown[#shown + 1] = key
      else
        local text = foldedText(key)
        if text.name:find(find, 1, true) or text.comment:find(find, 1, true) then
          shown[#shown + 1] = key
        end
      end
    end
  end
end

-- Rows (the ScrollBox's element initializer)
local function hover(row, over)
  row.Wash:SetShown(over)
  row.Delete:SetShown(over and not row.guild)
  local right = (over and not row.guild) and -30 or -12
  row.Shared:SetPoint("TOPRIGHT", right, -7)
  if row.Shared:IsShown() then right = right - MARK - 4 end
  row.Date:SetPoint("TOPRIGHT", right, -6)
  -- a top edge on both sides: a RIGHT point is the row's vertical centre, above the preview's top
  row.Preview:SetPoint("TOPRIGHT", right, -PREVIEW_TOP)
end

local onRowClick = Guard.Safe(function(row)
  if row.guild and ns.HistoryWindow then return ns.HistoryWindow.Open(row.key) end
  ns.NoteWindow.Open(row.key)
end)
local onMarkEnter = Guard.Safe(function(mark) tip(mark, L["Shared with your guild."]) end)
local onMarkLeave = Guard.Safe(untip)
local onRowEnter = Guard.Safe(function(row) hover(row, true) end)
local onRowLeave = Guard.Safe(function(row)
  if not row:IsMouseOver() then hover(row, false) end
end)
local onDeleteClick = Guard.Safe(function(button)
  local key = button:GetParent().key
  ns.Dialogs.ConfirmDelete(notes[key] and notes[key].name, function() Store.Delete(key) end)
end)
local onDeleteEnter = Guard.Safe(function(button) tip(button, L["Delete note"]) end)
local onDeleteLeave = Guard.Safe(function(button)
  untip(button)
  local row = button:GetParent()
  if not row:IsMouseOver() then hover(row, false) end
end)

local function buildRow(row)
  row.Wash = row:CreateTexture(nil, "BACKGROUND")
  row.Wash:SetAllPoints()
  row.Wash:SetColorTexture(GOLD_R, GOLD_G, GOLD_B, 0.1)
  row.Icon = row:CreateTexture(nil, "ARTWORK")
  row.Icon:SetSize(Icons.SIZES.row, Icons.SIZES.row)
  row.Icon:SetPoint("TOPLEFT", ICON_X, -6)
  row.Date = row:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
  row.Date:SetJustifyH("RIGHT")
  row.Date:SetTextColor(color(Format.Colors.WarmMuted))
  row.Name = row:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
  row.Name:SetPoint("RIGHT", row.Date, "LEFT", -6, 0)
  row.Name:SetJustifyH("LEFT")
  row.Name:SetWordWrap(false)
  -- the rating word, centred on the name line, its right edge WORD_GAP short of the name
  row.Word = row:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
  row.Word:SetPoint("RIGHT", row.Name, "LEFT", -WORD_GAP, 0)
  row.Preview = row:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
  row.Preview:SetJustifyH("LEFT")
  row.Preview:SetWordWrap(false)
  row.Preview:SetTextColor(color(Format.Colors.PreviewInk))
  -- 1.5.0: the Share with guild mark, a 12-unit icon left of the date, its own tooltip
  row.Shared = CreateFrame("Frame", nil, row)
  row.Shared:SetSize(MARK, MARK)
  row.Shared.Icon = row.Shared:CreateTexture(nil, "ARTWORK")
  row.Shared.Icon:SetAllPoints()
  row.Shared.Icon:SetTexture(GUILD_MARK)
  row.Shared.Icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
  row.Shared:EnableMouse(true)
  row.Shared:SetScript("OnEnter", onMarkEnter)
  row.Shared:SetScript("OnLeave", onMarkLeave)
  row.Delete = CreateFrame("Button", nil, row, "UIPanelCloseButton")
  row.Delete:SetSize(Icons.SIZES.row, Icons.SIZES.row)
  row.Delete:SetPoint("TOPRIGHT", -8, -18)
  row.Delete:SetScript("OnClick", onDeleteClick)
  row.Delete:SetScript("OnEnter", onDeleteEnter)
  row.Delete:SetScript("OnLeave", onDeleteLeave)
  row:SetScript("OnClick", onRowClick)
  row:SetScript("OnEnter", onRowEnter)
  row:SetScript("OnLeave", onRowLeave)
end

local initRow = Guard.Safe(function(row, index)
  if not row.Icon then buildRow(row) end
  local key = shown[index]
  local guild = tab == "guild"
  local note = guild and ns.Rating.GuildView(key) or notes[key]
  row.key, row.guild = key, guild
  row.Shared:SetShown(not guild and note.shared == true)
  local status, icon, word = note.status, Marker.ShowIcon(), Marker.ShowWord()
  local x = icon and TEXT_X or ICON_X
  row.Icon:SetTexture(Icons.Path(status))
  row.Icon:SetShown(icon)
  local nameX = x
  if word then
    row.Word:SetText(Format.Escape(Marker.Word(status)))
    row.Word:SetTextColor(Icons.TextColor(status))
    nameX = x + row.Word:GetStringWidth() + WORD_GAP
  end
  row.Word:SetShown(word)
  row.Name:SetPoint("TOPLEFT", nameX, -4)
  row.Preview:SetPoint("TOPLEFT", x, -PREVIEW_TOP)
  local name = Format.Escape(note.name)
  local k, full = Names.Key(key)
  if k and not full then name = name .. " " .. NO_SURNAME end
  row.Name:SetText(name)
  row.Name:SetTextColor(Format.ClassColor(note.class))
  local age = (note.updated or 0) > 0 and Format.CompactAge(note.updated, time()) or ""
  if guild then age = Locale.format("%s, %s", Format.Escape(note.author), age) end
  row.Date:SetText(age)
  row.Preview:SetText(Format.Escape((Format.Truncate(guild and note.text or note.comment, 1, PREVIEW))))
  hover(row, row:IsMouseOver())
end)

-- Status toggles (Checked-Plate)
local function paintToggle(b)
  local lit = on[b.status]
  for _, t in ipairs(b.Plate) do t:SetShown(lit) end
  b.Icon:SetDesaturated(not lit)
  if lit then b.Icon:SetVertexColor(1, 1, 1) else b.Icon:SetVertexColor(IDLE, IDLE, IDLE) end
end

local schedule -- defined with the refresh below

local onToggle = Guard.Safe(function(b)
  on[b.status] = not on[b.status]
  paintToggle(b)
  schedule(true)
end)
local function toggleTip(b) tip(b, Format.Escape(Marker.Word(b.status))) end
local onToggleEnter = Guard.Safe(toggleTip)
local onTipLeave = Guard.Safe(untip)

local function toggle(status, i)
  local b = CreateFrame("Button", nil, frame)
  b.status = status
  b:SetSize(24, 24)
  b:SetPoint("TOPRIGHT", -EDGE - (3 - i) * 28, -28)
  local fill = b:CreateTexture(nil, "BACKGROUND")
  fill:SetAllPoints()
  fill:SetColorTexture(GOLD_R, GOLD_G, GOLD_B, 0.08)
  b.Plate = Hairline.Outline(frame, b, GOLD_R, GOLD_G, GOLD_B, 0.55) -- one physical pixel each
  table.insert(b.Plate, 1, fill)
  b.Icon = b:CreateTexture(nil, "ARTWORK")
  b.Icon:SetSize(Icons.SIZES.filter, Icons.SIZES.filter)
  b.Icon:SetPoint("CENTER")
  b.Icon:SetTexture(Icons.Path(status))
  b:SetScript("OnClick", onToggle)
  b:SetScript("OnEnter", onToggleEnter)
  b:SetScript("OnLeave", onTipLeave)
  paintToggle(b)
  return b
end

-- Strip, import, layout and the pass
local function stripText()
  local name = Format.RestrictionName(Guard.ActiveRestrictions()[1])
  if name then return Locale.format("Chat ratings paused: %s. Back when it ends.", name) end
  return L["Paused while Blizzard restricts addons. Back when it ends."]
end

local firstId -- the source the empty state imports from
local askList = Guard.Safe(function() return source.List() end)
local askSource = Guard.Safe(function() return source.State(firstId) end, false)

-- The first enabled entry of the source's List, or nil.
local function firstEnabled()
  local list = askList()
  if type(list) ~= "table" then return nil end
  for _, e in ipairs(list) do
    if e.enabled == true then return e end
  end
  return nil
end

local function refreshImport(paused)
  local area = frame.Import
  firstId = nil
  if not source then area:Hide(); return end
  local first = not paused and firstEnabled() or nil
  local b, line = area.Button, area.Line
  line:ClearAllPoints()
  if first == nil then
    -- no button: the amber paused line, or the "?" sentence when no source can import (IMP-028)
    b:Hide()
    line:SetPoint("TOP", area, "TOP")
    if paused then
      line:SetText(L["Paused while Blizzard restricts addons. Back when it ends."])
      line:SetTextColor(Icons.TextColor("neutral"))
    else
      line:SetText(L["To import from other addons, they need to be active in the game during the import."])
      line:SetTextColor(color(Format.Colors.WarmMuted))
    end
    area:Show()
    area:SetHeight(line:GetStringHeight())
    return
  end
  firstId = first.id
  local enabled, found = askSource()
  if enabled ~= true then area:Hide(); return end
  b:SetText(Locale.format("Import from %s", first.label))
  b:FitToText()
  b:SetWidth(math.max(IMPORT_BUTTON, b:GetWidth()))
  b:Show()
  line:SetPoint("TOP", b, "BOTTOM", 0, -4)
  line:SetText(type(found) == "string" and found or "")
  line:SetTextColor(color(Format.Colors.WarmMuted))
  area:Show()
  area:SetHeight(22 + 4 + line:GetStringHeight()) -- the button, 4, then the line's wrapped lines
end

-- The empty state's height under the inset's top: icons, heading, instruction, the import area
-- when it shows, and 12 under the last (a long translation grows the window; LOC-006).
local function emptyContent()
  local e, area = frame.Empty, frame.Import
  local h = 70 + e.Title:GetStringHeight() + 6 + e.Text:GetStringHeight()
  if area:IsShown() then h = h + 12 + area:GetHeight() end
  return h + 12
end

local function layout(empty, paused)
  local top = LIST_TOP
  search:SetShown(not empty)
  for _, b in ipairs(frame.Toggles) do b:SetShown(not empty) end
  -- the received lists' row, under the search box while any list holds notes
  local received = not empty and #lists > 0 and tab == "received"
  frame.Received:SetShown(received)
  frame.DeleteReceived:SetShown(received)
  if received then
    frame.Received:ClearAllPoints()
    frame.Received:SetPoint("TOPLEFT", EDGE + ART_SIDE, -top)
    top = top + RECEIVED_ROW
  end
  frame.Strip:SetShown(paused)
  frame.Strip:SetPoint("TOPLEFT", EDGE, -top)
  frame.Strip:SetPoint("TOPRIGHT", -EDGE, -top)
  if paused then
    frame.Strip.Text:SetText(stripText())
    -- two lines of a long translation make the strip taller (LOC-006)
    local h = math.max(STRIP, frame.Strip.Text:GetStringHeight() + 8)
    frame.Strip:SetHeight(h)
    top = top + h + STRIP_GAP
  end
  -- the empty window grows only when a long translation needs it
  local height = empty and math.max(EMPTY_HEIGHT, top + emptyContent() + BOTTOM) or HEIGHT
  frame:SetHeight(height)
  local inset = frame.Inset
  inset:ClearAllPoints()
  inset:SetPoint("TOPLEFT", EDGE, -top)
  inset:SetSize(WIDTH - 2 * EDGE, height - top - BOTTOM)
  scrollBox:SetSize(WIDTH - 2 * EDGE - BAR, height - top - BOTTOM)
  scrollBox:SetShown(not empty)
  frame.Bar:SetShown(not empty)
  frame.Empty:SetShown(empty)
end

-- The count line: the share's line while it lasts (in its tone), else the count.
local function paintCount()
  local status = ns.Share and ns.Share.Status()
  if status then
    frame.Count:SetText(status.text)
    if status.tone then frame.Count:SetTextColor(Icons.TextColor(status.tone))
    else frame.Count:SetTextColor(color(Format.Colors.WarmMuted)) end
    return
  end
  if tab == "guild" then
    frame.Count:SetText(Locale.plural(#guildKeys, "%d from your guild", Locale.number(#guildKeys)))
  else
    local n = not tabsShown and #keys or tab == "mine" and mineCount or #keys - mineCount
    frame.Count:SetText(Locale.plural(n, "%d notes"))
  end
  frame.Count:SetTextColor(color(Format.Colors.WarmMuted))
end

-- 1.5.0 (TASK-058): the tabs under the window while Guild sync runs or a received note exists, only the
-- ones with something to show chained from the left (Blizzard's PanelTemplates keep the chosen one lit).
local function paintTabs()
  local want = { mine = tabsShown, guild = tabsShown and guildOn, received = tabsShown and #lists > 0 }
  local last, chosen
  for i, name in ipairs(TABS) do
    local t = frame.Tabs[i]
    t:SetShown(want[name])
    if want[name] then
      t:ClearAllPoints()
      if last then t:SetPoint("TOPLEFT", last, "TOPRIGHT", 3, 0) else t:SetPoint("TOPLEFT", frame, "BOTTOMLEFT", 11, 2) end
      last = t
    end
    if name == tab then chosen = i end
  end
  PanelTemplates_SetTab(frame, chosen)
end

local function paintShare(paused)
  local busy = ns.Share ~= nil and ns.Share.Busy()
  frame.Share:SetEnabled(not paused and not busy and #shown > 0)
  frame.DeleteReceived:SetEnabled(chosenList ~= nil)
  if listsChanged and frame.Received:IsShown() then
    frame.Received:GenerateMenu()
    listsChanged = false
  end
end

local function render()
  if stale then snapshot() end
  local paused = Guard.IsChatLocked()
  local empty = #keys == 0 and tab ~= "guild"
  paintTabs()
  frame.Share:SetShown(tab ~= "guild")
  if empty then refreshImport(paused) end -- the window's height counts the import line
  layout(empty, paused)
  paintCount()
  frame.Options:SetEnabled(not paused)
  frame.Hint:Hide()
  if empty then
    shown = {}
    return paintShare(paused)
  end
  filter()
  paintShare(paused)
  local retain = not refilter
  refilter = false
  scrollBox:SetDataProvider(CreateIndexRangeDataProvider(#shown), retain)
  if #shown == 0 then
    local none = tab == "guild" and #guildKeys == 0
    frame.Hint:SetText(none and L["No guild notes yet."]
      or anyOn() and L["No notes match your search."] or L["Turn on a status filter to see notes."])
    frame.Hint:Show()
  end
end

local flush = Guard.Safe(function()
  pending = false
  if frame:IsShown() then render() end
end)

function schedule(filtering)
  if filtering then refilter = true end
  if pending or not frame or not frame:IsShown() then return end
  C_Timer.After(0, flush)
  pending = true
end

local onStore = function(kind, key)
  if kind ~= "setting" then
    stale = true
  elseif MARKER_KEYS[key] then
    for _, b in ipairs(frame.Toggles) do
      if GameTooltip:IsShown() and GameTooltip:IsOwned(b) then toggleTip(b) end
    end
  else
    return
  end
  schedule()
end
local onGuard = function() schedule() end

-- Actions
function ListWindow.Close()
  if frame then frame:Hide() end
end

local close = Guard.Safe(ListWindow.Close)
local onSearch = Guard.Safe(function() schedule(true) end)
local onAddNote = Guard.Safe(function() ns.NoteWindow.OpenNew() end) -- 1.4.0

local openOptions = Guard.Safe(function()
  if Guard.IsChatLocked() then return end -- the provisional lock flips without a pass
  local id = ns.SettingsPanel.CategoryID()
  if id ~= nil then Settings.OpenToCategory(id) end
end)
local onOptionsEnter = Guard.Safe(function(b)
  if not b:IsEnabled() then tip(b, L["Paused while Blizzard restricts addons. Back when it ends."], true) end
end)
local startImport = Guard.Safe(function()
  if Guard.IsChatLocked() or not source then return end
  source.Start(firstId)
end)

-- 1.3.0 (TASK-053): Share... and its menu. The notes shown go (Share copies the first 500).
local function offer(target)
  ns.Share.Offer(target, shown)
  schedule()
end
local onParty = Guard.Safe(function() offer("party") end)
local onName = function(name) offer(name) end
local onPlayer = Guard.Safe(function()
  ns.Dialogs.ShareWho(math.min(#shown, MAX_SHARE), onName)
end)
-- 1.5.0 (TASK-058): Share with guild for the notes shown (each a Store save, so the sync publishes them).
local function markShown(on)
  local marked = {}
  for i, key in ipairs(shown) do marked[i] = key end
  ns.Dialogs.ConfirmGuildShare(#marked, on, function()
    for _, key in ipairs(marked) do Store.Save(key, { shared = on }) end
  end)
end
local onGuildShare = Guard.Safe(function() markShown(true) end)
local onGuildUnshare = Guard.Safe(function() markShown(false) end)
local partyTip = Guard.Safe(function() GameTooltip:SetText(L["Not in a party."], 1, 1, 1, 1, true) end)
local shareMenu = Guard.Safe(function(_, root)
  local n = math.min(#shown, MAX_SHARE)
  root:CreateTitle(Locale.plural(n, "Share %d notes with:", Locale.number(n)))
  if #shown > MAX_SHARE then root:CreateTitle(L["Only the first 500 are shared."]) end
  local grouped = IsInGroup()
  grouped = Guard.CanRead(grouped) and grouped == true
  local party = root:CreateButton(L["Party"], onParty)
  party:SetEnabled(grouped)
  if not grouped then party:SetTooltip(partyTip) end
  root:CreateButton(L["A player…"], onPlayer)
  if guildOn then -- 1.5.0: mark the notes shown Share with guild, or take the mark off
    root:CreateButton(L["Your guild@@the Share… menu: mark the notes shown Share with guild"], onGuildShare)
    root:CreateButton(L["Stop sharing with your guild"], onGuildUnshare)
  end
end)
local onShare = Guard.Safe(function(b)
  if not b:IsEnabled() or Guard.IsChatLocked() then return end
  MenuUtil.CreateContextMenu(b, shareMenu)
end)
local onShareEnter = Guard.Safe(function(b)
  if b:IsEnabled() then return end
  local status = ns.Share and ns.Share.Busy() and ns.Share.Status()
  if Guard.IsChatLocked() then tip(b, L["Paused while Blizzard restricts addons. Back when it ends."], true)
  elseif status then tip(b, status.text, true)
  else tip(b, L["No notes to share."], true) end
end)

-- The received lists' dropdown: All notes, then each list (the sender escaped, the day, the count).
local isChosen = Guard.Safe(function(data) return data == chosenList end)
local onChoose = Guard.Safe(function(data)
  chosenList = data
  schedule(true)
end)
local receivedMenu = Guard.Safe(function(_, root)
  root:CreateRadio(L["All notes"], isChosen, onChoose, nil)
  local now = time()
  for _, l in ipairs(lists) do
    root:CreateRadio(Locale.plural(l.count, "%s, %s: %d notes", Format.Escape(l.from), Format.Date(l.day, now) or "",
      Locale.number(l.count)), isChosen, onChoose, l.list)
  end
end)
local onDeleteReceived = Guard.Safe(function()
  local chosen
  for _, l in ipairs(lists) do
    if l.list == chosenList then chosen = l end
  end
  if not chosen then return end
  ns.Dialogs.ConfirmDeleteList(chosen.from, Format.Date(chosen.day, time()) or "", chosen.count, function()
    Store.DeleteList(chosen.list)
    chosenList = nil
    schedule(true)
  end)
end)
local onShareChange = function() schedule() end
local TAB_TEXT = { mine = L["My notes"], guild = L["Guild notes"],
  received = L["Received@@the list window's tab: notes other players shared with you"] }
local onTab = Guard.Safe(function(t)
  tab = TABS[t:GetID()]
  if search:HasFocus() then search:ClearFocus() end
  schedule(true)
end)
local onGuildChange = function()
  stale = true
  schedule(true)
end

function ListWindow.SetImportSource(s)
  if source or type(s) ~= "table" or type(s.List) ~= "function" or type(s.State) ~= "function"
    or type(s.Start) ~= "function" then
    return false
  end
  source = s
  schedule()
  return true
end

-- Build (first Open)
local function button(parent, text, minWidth)
  local b = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
  b:SetText(text)
  b:FitToText()
  b:SetWidth(math.max(minWidth, b:GetWidth()))
  return b
end

local function buildStrip()
  local strip = CreateFrame("Frame", nil, frame)
  strip:SetHeight(STRIP)
  local tint = strip:CreateTexture(nil, "BACKGROUND")
  tint:SetAllPoints()
  tint:SetColorTexture(AMBER_R, AMBER_G, AMBER_B, 0.08)
  Hairline.Outline(frame, strip, AMBER_R, AMBER_G, AMBER_B, 0.28)
  local r, g, b = Icons.TextColor("neutral")
  strip.Pause = {}
  for i = 1, 2 do
    local bar = strip:CreateTexture(nil, "ARTWORK")
    bar:SetColorTexture(r, g, b, 1)
    bar:SetSize(3, 8)
    bar:SetPoint("LEFT", 8 + (i - 1) * 5, 0)
    strip.Pause[i] = bar
  end
  strip.Text = strip:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
  strip.Text:SetPoint("LEFT", 22, 0)
  strip.Text:SetWidth(STRIP_TEXT) -- a SetWidth, so its wrapped height reads at once
  strip.Text:SetJustifyH("LEFT")
  strip.Text:SetMaxLines(2) -- a long translation wraps (LOC-006)
  strip.Text:SetTextColor(r, g, b)
  strip:Hide()
  return strip
end

local function buildEmpty()
  local empty = CreateFrame("Frame", nil, frame.Inset)
  empty:SetAllPoints()
  empty.Icons = {}
  for i, status in ipairs(Icons.STATUSES) do
    local t = empty:CreateTexture(nil, "ARTWORK")
    t:SetSize(Icons.SIZES.empty, Icons.SIZES.empty)
    t:SetPoint("TOP", (i - 2) * (Icons.SIZES.empty + 8), -36)
    t:SetTexture(Icons.Path(status))
    empty.Icons[i] = t
  end
  empty.Title = empty:CreateFontString(nil, "ARTWORK", "GameFontHighlightMedium")
  empty.Title:SetPoint("TOP", 0, -70)
  empty.Title:SetWidth(AREA_LINE)
  empty.Title:SetMaxLines(2)
  empty.Title:SetText(L["Your codex is empty"])
  empty.Text = empty:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
  empty.Text:SetPoint("TOP", empty.Title, "BOTTOM", 0, -6)
  empty.Text:SetWidth(AREA_LINE)
  empty.Text:SetText(Locale.format("Right-click any player, on their portrait or their name in chat, and choose %s.",
    GOLD .. L["Codex Note"] .. "|r"))
  empty.Text:SetTextColor(color(Format.Colors.WarmMuted))
  local area = CreateFrame("Frame", nil, empty)
  area:SetPoint("TOP", empty.Text, "BOTTOM", 0, -12)
  area:SetSize(WIDTH - 2 * EDGE - 28, 26) -- the button may be wider than the copy; refreshImport sets the height
  area.Button = button(area, "", IMPORT_BUTTON) -- its label names the source on each refresh
  area.Button:SetPoint("TOP")
  area.Button:SetScript("OnClick", startImport)
  area.Line = area:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
  area.Line:SetPoint("TOP", area.Button, "BOTTOM", 0, -4) -- refreshImport re-anchors it
  area.Line:SetWidth(AREA_LINE)
  area.Line:SetMaxLines(3)
  area:Hide()
  frame.Import = area
  return empty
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
    WindowPosition.Save(frame, "ListWindow")
  end))
  frame:SetScript("OnHide", Guard.Safe(function() search:ClearFocus() end))
  frame.CloseButton:SetScript("OnClick", close) -- the template's HideUIPanel refuses in combat
  table.insert(UISpecialFrames, NAME)

  search = CreateFrame("EditBox", NAME .. "Search", frame, "SearchBoxTemplate")
  -- 1.4.0: Add note… first, then the search box in the width left (207 before; 159 in English)
  frame.AddNote = button(frame, L["Add note…"], MIN_BUTTON)
  frame.AddNote:SetWidth(math.min(ADD_MAX, frame.AddNote:GetWidth()))
  frame.AddNote:SetPoint("TOPRIGHT", -ADD_RIGHT, -30)
  frame.AddNote:SetScript("OnClick", onAddNote)
  search:SetSize(WIDTH - ADD_RIGHT - frame.AddNote:GetWidth() - BUTTON_GAP - SEARCH_X, 20) -- the template draws its
  search:SetPoint("TOPLEFT", SEARCH_X, -31) -- left edge 5 to the left: from x 62
  search.Instructions:SetText(L["Search notes"])
  search.Instructions:SetTextColor(Util.rgb("7f7f7f")) -- DESIGN disabled-grey: search prompts
  search:HookScript("OnTextChanged", onSearch) -- the template's own handler stays
  frame.Search = search

  frame.Toggles = {}
  for i, status in ipairs(Icons.STATUSES) do frame.Toggles[i] = toggle(status, i) end
  frame.Strip = buildStrip()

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
  frame.Hint:SetTextColor(color(Format.Colors.WarmMuted))
  frame.Empty = buildEmpty()

  frame.Count = frame:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
  frame.Count:SetPoint("BOTTOMLEFT", 16, 13)
  frame.Count:SetTextColor(color(Format.Colors.WarmMuted))
  frame.Options = button(frame, L["Options"], MIN_BUTTON)
  frame.Options:SetPoint("BOTTOMRIGHT", -12, 9)
  frame.Options:SetMotionScriptsWhileDisabled(true)
  frame.Options:SetScript("OnClick", openOptions)
  frame.Options:SetScript("OnEnter", onOptionsEnter)
  frame.Options:SetScript("OnLeave", onTipLeave)
  -- 1.3.0 (TASK-053): Share..., 8 left of Options; the count line stops 8 short of it, on one line
  frame.Share = button(frame, L["Share…"], MIN_BUTTON)
  frame.Share:SetPoint("BOTTOMRIGHT", frame.Options, "BOTTOMLEFT", -BUTTON_GAP, 0)
  frame.Share:SetMotionScriptsWhileDisabled(true)
  frame.Share:SetScript("OnClick", onShare)
  frame.Share:SetScript("OnEnter", onShareEnter)
  frame.Share:SetScript("OnLeave", onTipLeave)
  frame.Count:SetPoint("RIGHT", frame.Share, "LEFT", -BUTTON_GAP, 0)
  frame.Count:SetJustifyH("LEFT")
  frame.Count:SetWordWrap(false)
  -- the received lists' row (layout shows it and places it)
  frame.Received = CreateFrame("DropdownButton", nil, frame, "WowStyle1DropdownTemplate") -- no global name
  frame.Received:SetWidth(RECEIVED_W)
  frame.Received:SetupMenu(receivedMenu)
  frame.Received:Hide()
  frame.DeleteReceived = button(frame, L["Delete these"], MIN_BUTTON)
  frame.DeleteReceived:SetPoint("LEFT", frame.Received, "RIGHT", ART_SIDE + BUTTON_GAP, 0)
  frame.DeleteReceived:SetScript("OnClick", onDeleteReceived)
  frame.DeleteReceived:Hide()
  if ns.Share then ns.Share.OnChange(onShareChange) end
  -- 1.5.0 (TASK-058): My notes, Guild notes, Received: Blizzard's tabs under the window
  for i, name in ipairs(TABS) do
    local t = CreateFrame("Button", nil, frame, "PanelTabButtonTemplate") -- frame.Tabs[i] (parentArray)
    t:SetText(TAB_TEXT[name])
    t:SetScript("OnClick", onTab)
    t:SetID(i)
    t:Hide()
  end
  PanelTemplates_SetNumTabs(frame, #TABS)
  if ns.GuildSync then ns.GuildSync.OnChange(onGuildChange) end

  Store.OnChange(onStore)
  Guard.OnChange(onGuard)
  -- the note window opens beside it, at the centre
  WindowPosition.Restore(frame, "ListWindow", "RIGHT", UIParent, "CENTER", -180, 0)
  frame:Hide()
end

-- 1.1.0: the minimap button's right-click toggles the list.
function ListWindow.IsShown()
  return frame ~= nil and frame:IsShown()
end

-- 1.1.0: the window, or nil before the first Open (the tour rings it).
function ListWindow.Frame()
  return frame
end

function ListWindow.Open()
  if not frame then build() end
  frame:Show()
  frame:Raise()
  render()
end

ns.Slash.SetListOpener(ListWindow.Open)
