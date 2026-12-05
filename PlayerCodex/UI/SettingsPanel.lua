local _, ns = ...

-- SettingsPanel (DR-009, SET-001..014): Options -> AddOns -> Player Codex. A canvas frame
-- registered at PLAYER_LOGIN through Init (Settings.RegisterCanvasLayoutCategory, then
-- Settings.RegisterAddOnCategory); nothing touches the game at file load. Its children are
-- built on the first display (the canvas's first OnShow), once.
-- One column (TASK-026) in PlayerCodexSettingsScroll, a ScrollFrameTemplate frame over the
-- canvas less the scroll bar's gutter (the template puts its 8-wide bar 6 right of the frame).
-- The scroll child is the column's width and exactly as tall as its content; the bar shows
-- only when that is taller than the canvas, and the wheel scrolls it (the template's). Top
-- to bottom:
--   the title "Player Codex" and the rule, where Blizzard's own category header draws them;
--   four UICheckButtonTemplate toggles: "Show ratings in chat" -> chatIcons, "Show notes in
--     player tooltips" -> tooltipNotes, "Show notes in the Group Finder" -> lfgNotes, "Show
--     ratings in player lists" -> listMarkers (TASK-032);
--   "How ratings look": "Show icon" (the three status icons beside it) and "Show word", the
--     last checked of the two disabled; the UIRadioButtonTemplate radios "Good / Neutral /
--     Bad" (the three default words beside it, in their lifted hues) and "My own words",
--     enabled while the word shows; three InputBoxTemplate word boxes labelled with the status
--     labels, shown only while the own words are chosen (TASK-032: hidden, they are disabled too)
--     and enabled while the word shows, an empty one showing its default word as a placeholder.
--     A disabled control gives its reason in its tooltip;
--   the status line ("Status" Active / Paused: <restriction>, two lines at most) with the note
--     count under it;
--   "Show the tour" (TASK-038, SET-018): a UIPanelButtonTemplate button (FitToText, at least 84,
--     at most the column less two insets) SECTION_GAP under the count; its click starts the tour
--     at step 1 (Tour.Start, read at call time). While Blizzard restricts addons or in combat it
--     is disabled with its reason in its tooltip, the template drawing its label in
--     GameFontDisable (ONB-REQ-025); the canvas frame refreshes on PLAYER_REGEN_DISABLED and
--     _ENABLED (a frame later, when InCombatLockdown() reads the new state);
--   the import block (hidden until TASK-015 sets a source).
-- Rows start LABEL_X (DESIGN label-x) in from the column's left, a nested row one more
-- LABEL_X in. Check rows touch (the template's 32-unit art leaves their boxes 12 apart), the
-- other rows are ROW_GAP apart. Every text that can wrap has a width, so its height is known
-- at once (GetStringHeight) and the column's height is the sum of its rows. relayout() places
-- the status line under the boxes while they show, else under "My own words" (their rows close
-- up), then the tour button, then the import block, and sets the scroll child's height: on each refresh and at once
-- after a marker choice.
-- A toggle, check box or radio writes the store (Store.SetSetting, applied at once: chat and
-- tooltips read it per line, the list and note windows follow Store.OnChange), then shows what
-- the store holds (through Marker). A word box saves each change (Store cleans it) but never
-- rewrites its text while it has the focus: it shows the stored word when it loses the focus
-- (Enter and Escape clear it) and on a refresh while unfocused; that text change saves nothing,
-- since its cleaned text is the stored word. Tab moves Positive -> Neutral -> Negative ->
-- Positive, Shift+Tab back. A box never takes the focus by itself, nor while disabled; a box
-- that hides is disabled first, so it gives its focus up and Tab never lands in it.
-- SAFE-009: every handler is Guard.Safe(function() ... end) of no parameters, so nothing the
-- game passes is read; a box's text is read through its upvalue and vetted. The panel keeps
-- working while Blizzard restricts addons (it reads Guard's state, the store and its own
-- widgets only); the import source is not asked then.
-- Refresh: each display (OnShow), and one frame after a Guard.OnChange or Store.OnChange
-- while the canvas is visible (coalesced: one refresh per frame, none while hidden).
--   SettingsPanel.CategoryID()  the registered category's ID (for Settings.OpenToCategory,
--                   TASK-013's Options button), or nil before PLAYER_LOGIN or when the
--                   registration failed
--   SettingsPanel.SetImportSource(source) -> ok  TASK-015's hook. source.State() ->
--                   enabled, line, tone ("positive" or anything else: Warm Muted) is asked
--                   on each refresh while unlocked; source.Start() runs on the button's
--                   click while unlocked. While locked the button is disabled with the
--                   amber paused line and neither is called. false, and nothing kept, for
--                   a source that is not a table with both functions, or when one is set
local SettingsPanel = {}
ns.SettingsPanel = SettingsPanel

local Guard, Store, Format, Icons, Marker, Util = ns.Guard, ns.Store, ns.Format, ns.Icons, ns.Marker, ns.Util
local L, Locale = ns.L, ns.Locale

-- The default canvas is 665 wide (Blizzard_SettingsPanel.xml:4-73). ScrollFrameTemplate
-- hangs its 8-wide bar 6 right of the frame (ScrollDefine.lua:1-4): frame and column stop
-- that gutter short of the canvas's right edge.
local GUTTER = 8 + 6
local COLUMN = 665 - GUTTER
local LABEL_X = 16 -- DESIGN.md label-x: a row's left edge; a nested row one more step in
local TOP = 62 -- the first toggle, under Blizzard's header (title at 22, rule at 50)
local ROW_GAP = 12 -- between rows; check rows touch (their 32-unit art leaves the 12)
local SECTION_GAP = 16 -- before "How ratings look", the status line and the import block
local CHECK_ROW, RADIO_ROW, BOX_ROW = 32, 16, 20 -- the templates' heights (a box's art is 20)
local PREVIEW_X = 346 -- the previews' left edge, 16 past a 284-wide check box label at 46
local LABEL_GAP = 12 -- between the widest status label and the word boxes
local BOX_WIDTH = 180 -- twelve wide ChatFontNormal letters (14 each) and the caret
local ICON_GAP, WORD_GAP = 4, 8 -- between the previewed icons (DESIGN filters) and words
local MIN_BUTTON = 84 -- DESIGN.md Buttons: FitToText, at least 84 ("Show the tour")
local IMPORT_WIDTH = 210 -- DESIGN.md Buttons: import 200 to 210, or wider for its text (LOC-006)
local STATUSES = { "positive", "neutral", "negative" } -- the boxes' order, and Tab's
local GOLD = { Util.rgb("ffd100") } -- DESIGN gold, GameFontNormal's own colour
local GREY = { Util.rgb("7f7f7f") } -- DESIGN disabled-grey (DISABLED_FONT_COLOR)

local frame, categoryID, source
local started, ready, pending = false, false, false
local scroll, child, statusTop, boxesRoom
local chat, tips, lfg, lists, showIcon, showWord, wordsDefault, wordsCustom
local boxes, hints, labels = {}, {}, {}
local statusName, state, count, block, heading, about, button, reason, tour

local function warmMuted()
  local c = Format.Colors.WarmMuted
  return c.r, c.g, c.b
end

-- The default rating word and the status label of status (looked up at call time).
local function defaultWord(status)
  if status == "positive" then return L["Good@@rating word"] end
  if status == "neutral" then return L["Neutral@@rating word"] end
  return L["Bad@@rating word"]
end
local function statusLabel(status)
  if status == "positive" then return L["Positive"] end
  if status == "neutral" then return L["Neutral"] end
  return L["Negative"]
end

---------------------------------------------------------------------------
-- Disabled reasons
---------------------------------------------------------------------------
-- A control's reason in its tooltip (white, wrapping) while the cursor is on it; none while
-- the control is enabled.
local function tip(control)
  if control.reason then
    GameTooltip:SetOwner(control, "ANCHOR_RIGHT")
    GameTooltip:SetText(control.reason, 1, 1, 1, 1, true)
    GameTooltip:Show()
  elseif GameTooltip:IsOwned(control) then
    GameTooltip:Hide()
  end
end

local function untip(control)
  if GameTooltip:IsOwned(control) then GameTooltip:Hide() end
end

-- control's reason (nil: enabled); under the cursor, its tooltip follows at once.
local function setReason(control, why)
  control.reason = why
  if control:IsMouseOver() then tip(control) end
end

---------------------------------------------------------------------------
-- Word boxes
---------------------------------------------------------------------------
-- The stored, cleaned word of status ("" for none).
local function storedWord(words, status)
  local word = type(words) == "table" and words[status]
  return type(word) == "string" and word or ""
end

-- A box's text, or nil when it cannot be read (DR-010: vetted before any use).
local function boxText(box)
  local text = box:GetText()
  if not Guard.CanRead(text) or type(text) ~= "string" then return nil end
  return text
end

-- A change in status's box: saved (Store cleans it) unless its cleaned text is the stored
-- word already, so the box's own SetText of the stored word saves nothing.
local function save(status)
  local text = boxText(boxes[status])
  if text == nil then return end
  local words = Store.Setting("markerWords")
  if Format.CleanWord(text) == storedWord(words, status) then return end
  local new = {}
  for _, s in ipairs(STATUSES) do new[s] = storedWord(words, s) end
  new[status] = text
  Store.SetSetting("markerWords", new)
end

-- status's box shows the stored word (never while it has the focus: callers check).
local function show(status)
  local box, word = boxes[status], storedWord(Store.Setting("markerWords"), status)
  if boxText(box) ~= word then box:SetText(word) end
end

local function paintBox(status, enabled, why)
  local box, hint = boxes[status], hints[status]
  if not enabled then box:ClearFocus() end
  box:SetEnabled(enabled)
  if not box:HasFocus() then show(status) end
  if enabled then
    box:SetTextColor(Icons.TextColor(status))
    local ink = Format.Colors.PlaceholderInk
    hint:SetTextColor(ink.r, ink.g, ink.b)
  else
    box:SetTextColor(unpack(GREY))
    hint:SetTextColor(unpack(GREY))
  end
  hint:SetShown(boxText(box) == "")
  setReason(box, why)
end

---------------------------------------------------------------------------
-- Refresh
---------------------------------------------------------------------------
-- A check box or radio: its state, and while disabled its label in Disabled Grey and why.
local function paintCheck(control, checked, enabled, why)
  control:SetChecked(checked)
  control:SetEnabled(enabled)
  control.text:SetTextColor(unpack(enabled and GOLD or GREY))
  setReason(control, not enabled and why or nil)
end

local function paintControls()
  chat:SetChecked(Store.Setting("chatIcons") == true)
  tips:SetChecked(Store.Setting("tooltipNotes") == true)
  lfg:SetChecked(Store.Setting("lfgNotes") == true)
  lists:SetChecked(Store.Setting("listMarkers") == true)
  local icon, word, custom = Marker.ShowIcon(), Marker.ShowWord(), Marker.WordSource() == "custom"
  local last, off = L["At least one of icon or word stays on."], L["Turn on Show word to choose the words."]
  -- the last one checked is disabled: the icon while the word is off, the word while the icon is
  paintCheck(showIcon, icon, word, last)
  paintCheck(showWord, word, icon, last)
  paintCheck(wordsDefault, not custom, word, off)
  paintCheck(wordsCustom, custom, word, off)
  -- The boxes and their labels show only with My own words (SET-015); hidden they are
  -- disabled, so a focused one gives its focus up (paintBox) and Tab never lands in one (SET-017).
  local why = not word and off or nil
  for _, status in ipairs(STATUSES) do
    paintBox(status, word and custom, why)
    boxes[status]:SetShown(custom)
    labels[status]:SetShown(custom)
  end
end

-- The status text and its colour: Active in white (HIGHLIGHT_FONT_COLOR, DESIGN.md
-- highlight-white), else Paused in Lifted Amber, naming the first active restriction, or
-- the generic line when the lock names none (provisional or unknown state).
local function status()
  if not Guard.IsChatLocked() then return L["Active"], 1, 1, 1 end
  local name = Format.RestrictionName(Guard.ActiveRestrictions()[1])
  local r, g, b = Icons.TextColor("neutral")
  if name then return Locale.format("Paused: %s", name), r, g, b end
  return L["Paused while Blizzard restricts addons."], r, g, b
end

local function inCombat()
  local c = InCombatLockdown()
  return not Guard.CanRead(c) or c == true
end

-- "Show the tour": disabled with its reason while Blizzard restricts addons or in combat
-- (ONB-REQ-025); the template draws a disabled label in GameFontDisable (Disabled Grey).
local function paintTour()
  local why
  if Guard.IsChatLocked() then
    why = L["Paused while Blizzard restricts addons. Back when it ends."]
  elseif inCombat() then
    why = L["Paused during combat. Back when it ends."]
  end
  tour:SetEnabled(why == nil)
  setReason(tour, why)
end

local askSource = Guard.Safe(function() return source.State() end, false)

local function refreshImport()
  if not source then return end
  block:Show()
  if Guard.IsChatLocked() then
    button:Disable()
    reason:SetText(L["Paused while Blizzard restricts addons. Back when it ends."])
    reason:SetTextColor(Icons.TextColor("neutral"))
    return
  end
  local enabled, line, tone = askSource()
  button:SetEnabled(enabled == true)
  reason:SetText(type(line) == "string" and line or "")
  if tone == "positive" then
    reason:SetTextColor(Icons.TextColor("positive"))
  else
    reason:SetTextColor(warmMuted())
  end
end

-- The status line SECTION_GAP under the boxes while they show, else under "My own words" (the
-- boxes' rows close up: SET-016), the tour button SECTION_GAP under it (SET-018), the import
-- block under that, and the scroll child exactly as tall as the column: down to the button, or
-- to the reason line while the block shows.
local function relayout()
  local top = statusTop
  if not boxes.positive:IsShown() then top = top + boxesRoom end
  statusName:SetPoint("TOPLEFT", LABEL_X, top)
  local bottom = top - math.max(statusName:GetStringHeight(), state:GetStringHeight()) - 4
    - count:GetStringHeight()
  tour:SetPoint("TOPLEFT", child, "TOPLEFT", LABEL_X, bottom - SECTION_GAP)
  bottom = bottom - SECTION_GAP - tour:GetHeight()
  block:SetPoint("TOPLEFT", child, "TOPLEFT", LABEL_X, bottom - SECTION_GAP)
  if block:IsShown() then
    local h = heading:GetStringHeight() + 4 + about:GetStringHeight() + 10 + button:GetHeight() + 6
      + reason:GetStringHeight()
    block:SetHeight(h)
    bottom = bottom - SECTION_GAP - h
  end
  child:SetHeight(-bottom)
end

local function refresh()
  if not ready then return end -- a build that failed partway leaves no widgets to fill
  paintControls()
  paintTour()
  local text, r, g, b = status()
  state:SetText(text)
  state:SetTextColor(r, g, b)
  count:SetText(Locale.plural(Store.Count(), "%d notes"))
  refreshImport()
  relayout()
end

local flush = Guard.Safe(function()
  pending = false
  refresh()
end)

-- A Guard or Store change: one refresh on the next frame while the canvas is visible
-- (a hidden canvas refreshes on its next display).
local function changed()
  if pending or not frame or not frame:IsVisible() then return end
  C_Timer.After(0, flush)
  pending = true
end

---------------------------------------------------------------------------
-- Controls
---------------------------------------------------------------------------
local function toggle(name, box)
  Store.SetSetting(name, Store.Setting(name) ~= true)
  box:SetChecked(Store.Setting(name) == true)
end

-- A marker choice: stored (Store refuses both off), then the section shows what it holds and
-- the column closes up or opens around the boxes at once.
local function choose(name, v)
  Store.SetSetting(name, v)
  paintControls()
  relayout()
end

local toggleChat = Guard.Safe(function() toggle("chatIcons", chat) end)
local toggleTips = Guard.Safe(function() toggle("tooltipNotes", tips) end)
local toggleLfg = Guard.Safe(function() toggle("lfgNotes", lfg) end)
local toggleLists = Guard.Safe(function() toggle("listMarkers", lists) end)
local clickIcon = Guard.Safe(function() choose("markerShowIcon", not Marker.ShowIcon()) end)
local clickWord = Guard.Safe(function() choose("markerShowWord", not Marker.ShowWord()) end)
local clickDefault = Guard.Safe(function() choose("markerWordSource", "default") end)
local clickCustom = Guard.Safe(function() choose("markerWordSource", "custom") end)

local startTour = Guard.Safe(function()
  if Guard.IsChatLocked() or inCombat() then return end
  ns.Tour.Start()
end)

local startImport = Guard.Safe(function()
  if Guard.IsChatLocked() or not source then return end
  source.Start()
end)

---------------------------------------------------------------------------
-- Build
---------------------------------------------------------------------------
local function fontString(parent, font)
  return parent:CreateFontString(nil, "ARTWORK", font)
end

-- The column's running bottom while it is built: each row goes gap below the last.
local y
local function row(region, x, gap, height)
  y = y - gap
  region:SetPoint("TOPLEFT", child, "TOPLEFT", x, y)
  y = y - height
  return region
end

-- A check box's or radio's gold label, two lines at most: to PREVIEW_X less 16 beside a
-- preview, else to LABEL_X short of the column's edge. Clicking it clicks the control.
local function label(control, fs, left, beside, preview)
  local width = (preview and PREVIEW_X - 16 or COLUMN - LABEL_X) - left
  fs:SetFontObject("GameFontNormal")
  fs:SetWidth(width)
  fs:SetJustifyH("LEFT")
  fs:SetMaxLines(2)
  control:SetHitRectInsets(0, -(beside + width), 0, 0)
end

local function checkbox(name, text, x, onClick, preview)
  local box = CreateFrame("CheckButton", name, child, "UICheckButtonTemplate")
  label(box, box.Text, x + 30, -2, preview) -- the label sits on the box's RIGHT -2
  box.Text:SetText(text)
  box:SetScript("OnClick", onClick)
  return box
end

-- A control that can be disabled: its reason shows on hover, also while it is disabled.
local function explained(control)
  control:SetMotionScriptsWhileDisabled(true)
  control:SetScript("OnEnter", Guard.Safe(function() tip(control) end))
  control:SetScript("OnLeave", Guard.Safe(function() untip(control) end))
  return control
end

local function radio(name, text, x, onClick, preview)
  local b = CreateFrame("CheckButton", name, child, "UIRadioButtonTemplate")
  label(b, b.text, x + 21, 5, preview) -- the label sits on the radio's RIGHT +5
  b.text:SetText(text)
  b:SetScript("OnClick", onClick)
  return explained(b)
end

-- The three status icons beside "Show icon" (Icons.SIZES.row), centred on its row.
local function iconPreview()
  local size, middle = Icons.SIZES.row, y + CHECK_ROW / 2
  for i, s in ipairs(STATUSES) do
    local t = child:CreateTexture(nil, "ARTWORK")
    t:SetTexture(Icons.Path(s))
    t:SetSize(size, size)
    t:SetPoint("LEFT", child, "TOPLEFT", PREVIEW_X + (i - 1) * (size + ICON_GAP), middle)
  end
end

-- The three default words beside "Good / Neutral / Bad", in their lifted hues.
local function wordPreview()
  local last
  for _, s in ipairs(STATUSES) do
    local w = fontString(child, "GameFontNormalSmall")
    if last then
      w:SetPoint("LEFT", last, "RIGHT", WORD_GAP, 0)
    else
      w:SetPoint("LEFT", child, "TOPLEFT", PREVIEW_X, y + RADIO_ROW / 2)
    end
    w:SetText(defaultWord(s))
    w:SetTextColor(Icons.TextColor(s))
    last = w
  end
end

local BOX_NAMES = { positive = "PlayerCodexSettingsWordPositive", neutral = "PlayerCodexSettingsWordNeutral",
  negative = "PlayerCodexSettingsWordNegative" }

-- The word boxes, two steps in, each after its status label (gold), with a placeholder.
local function buildBoxes()
  local x, room = LABEL_X * 3, 0
  for _, s in ipairs(STATUSES) do
    labels[s] = fontString(child, "GameFontNormal")
    labels[s]:SetText(statusLabel(s))
    room = math.max(room, labels[s]:GetStringWidth())
  end
  for i, status in ipairs(STATUSES) do
    local box = CreateFrame("EditBox", BOX_NAMES[status], child, "InputBoxTemplate")
    box:SetSize(BOX_WIDTH, BOX_ROW)
    box:SetAutoFocus(false)
    box:SetMaxLetters(Marker.MAX_WORD)
    row(box, x + room + LABEL_GAP, ROW_GAP, BOX_ROW)
    labels[status]:SetPoint("LEFT", child, "TOPLEFT", x, y + BOX_ROW / 2)
    local hint = fontString(box, "ChatFontNormal")
    hint:SetPoint("LEFT")
    hint:SetPoint("RIGHT")
    hint:SetJustifyH("LEFT")
    hint:SetWordWrap(false)
    hint:SetText(defaultWord(status))
    boxes[status], hints[status] = box, hint
    local nextStatus, prevStatus = STATUSES[i % 3 + 1], STATUSES[(i + 1) % 3 + 1]
    box:SetScript("OnTextChanged", Guard.Safe(function()
      hint:SetShown(boxText(box) == "")
      save(status)
    end))
    box:HookScript("OnEditFocusGained", Guard.Safe(function()
      if not box:IsEnabled() then box:ClearFocus() end
    end))
    box:HookScript("OnEditFocusLost", Guard.Safe(function() show(status) end))
    box:SetScript("OnEnterPressed", Guard.Safe(function() box:ClearFocus() end))
    box:SetScript("OnEscapePressed", Guard.Safe(function() box:ClearFocus() end))
    box:SetScript("OnTabPressed", Guard.Safe(function()
      boxes[IsShiftKeyDown() and prevStatus or nextStatus]:SetFocus()
    end))
    box:SetScript("OnEnter", Guard.Safe(function() tip(box) end))
    box:SetScript("OnLeave", Guard.Safe(function() untip(box) end))
  end
end

local function buildImport()
  local width = COLUMN - 2 * LABEL_X
  block = CreateFrame("Frame", nil, child)
  block:SetWidth(width)
  heading = fontString(block, "GameFontHighlight")
  heading:SetPoint("TOPLEFT")
  heading:SetText(L["Import"])
  about = fontString(block, "GameFontHighlightSmall")
  about:SetPoint("TOPLEFT", heading, "BOTTOMLEFT", 0, -4)
  about:SetWidth(width)
  about:SetJustifyH("LEFT")
  about:SetWordWrap(true)
  about:SetTextColor(warmMuted())
  about:SetText(L["Copy notes and ratings from Character Notes. Notes you already have in Player Codex are never overwritten."])
  button = CreateFrame("Button", "PlayerCodexSettingsImport", block, "UIPanelButtonTemplate")
  button:SetSize(IMPORT_WIDTH, 22)
  button:SetPoint("TOPLEFT", about, "BOTTOMLEFT", 0, -10)
  button:SetText(L["Import from Character Notes"])
  button:FitToText()
  button:SetWidth(math.max(IMPORT_WIDTH, button:GetWidth()))
  button:Disable()
  button:SetScript("OnClick", startImport)
  -- The reason or found count beneath the button (TASK-015 fills it; long translations wrap).
  reason = fontString(block, "GameFontHighlightSmall")
  reason:SetPoint("TOPLEFT", button, "BOTTOMLEFT", 0, -6)
  reason:SetWidth(width)
  reason:SetJustifyH("LEFT")
  reason:SetWordWrap(true)
  block:Hide()
end

local function build()
  scroll = CreateFrame("ScrollFrame", "PlayerCodexSettingsScroll", frame, "ScrollFrameTemplate")
  scroll:SetPoint("TOPLEFT")
  scroll:SetPoint("BOTTOMRIGHT", -GUTTER, 0)
  scroll.ScrollBar:SetHideIfUnscrollable(true)
  child = CreateFrame("Frame", nil, scroll)
  child:SetWidth(COLUMN)
  scroll:SetScrollChild(child)
  -- The title and the rule as Blizzard's category header draws them (Blizzard_SettingsList.xml:
  -- 15-24); the rule spans the column, so it never runs under the bar.
  local title = fontString(child, "GameFontHighlightHuge")
  title:SetPoint("TOPLEFT", 7, -22)
  title:SetText(L["Player Codex"])
  local rule = child:CreateTexture(nil, "ARTWORK")
  rule:SetAtlas("Options_HorizontalDivider", true)
  rule:SetPoint("TOPLEFT", 0, -50)
  rule:SetPoint("TOPRIGHT", 0, -50)

  y = -TOP
  chat = row(checkbox("PlayerCodexSettingsChatIcons", L["Show ratings in chat"], LABEL_X, toggleChat), LABEL_X, 0, CHECK_ROW)
  tips = row(checkbox("PlayerCodexSettingsTooltipNotes", L["Show notes in player tooltips"], LABEL_X, toggleTips),
    LABEL_X, 0, CHECK_ROW)
  lfg = row(checkbox("PlayerCodexSettingsGroupFinder", L["Show notes in the Group Finder"], LABEL_X, toggleLfg),
    LABEL_X, 0, CHECK_ROW)
  lists = row(checkbox("PlayerCodexSettingsLists", L["Show ratings in player lists"], LABEL_X, toggleLists),
    LABEL_X, 0, CHECK_ROW)

  local look = fontString(child, "GameFontHighlight")
  look:SetText(L["How ratings look"])
  row(look, LABEL_X, SECTION_GAP, look:GetStringHeight())
  showIcon = explained(row(checkbox("PlayerCodexSettingsShowIcon", L["Show icon"], LABEL_X, clickIcon, true),
    LABEL_X, 4, CHECK_ROW))
  iconPreview()
  showWord = explained(row(checkbox("PlayerCodexSettingsShowWord", L["Show word"], LABEL_X, clickWord),
    LABEL_X, 0, CHECK_ROW))
  wordsDefault = row(radio("PlayerCodexSettingsWordsDefault", L["Good / Neutral / Bad"], LABEL_X * 2, clickDefault, true),
    LABEL_X * 2, ROW_GAP, RADIO_ROW)
  wordPreview()
  wordsCustom = row(radio("PlayerCodexSettingsWordsCustom", L["My own words"], LABEL_X * 2, clickCustom),
    LABEL_X * 2, ROW_GAP, RADIO_ROW)
  local radioBottom = y
  buildBoxes()
  boxesRoom = radioBottom - y -- the boxes' three rows, 3 x (ROW_GAP + BOX_ROW), gone while they hide

  -- The state wraps across the column (two lines at most); the count goes on the line under it.
  statusTop = y - SECTION_GAP
  statusName = fontString(child, "GameFontNormalSmall")
  statusName:SetPoint("TOPLEFT", LABEL_X, statusTop)
  statusName:SetText(L["Status"])
  local width = COLUMN - 2 * LABEL_X - statusName:GetStringWidth() - 10
  state = fontString(child, "GameFontHighlightSmall")
  state:SetPoint("TOPLEFT", statusName, "TOPRIGHT", 10, 0)
  state:SetWidth(width)
  state:SetJustifyH("LEFT")
  state:SetMaxLines(2)
  count = fontString(child, "GameFontHighlightSmall")
  count:SetPoint("TOPLEFT", state, "BOTTOMLEFT", 0, -4)
  count:SetWidth(width)
  count:SetJustifyH("LEFT")
  count:SetWordWrap(false)
  count:SetTextColor(warmMuted())

  tour = explained(CreateFrame("Button", "PlayerCodexSettingsTour", child, "UIPanelButtonTemplate"))
  tour:SetText(L["Show the tour"])
  tour:FitToText()
  tour:SetWidth(math.min(COLUMN - 2 * LABEL_X, math.max(MIN_BUTTON, tour:GetWidth())))
  tour:SetScript("OnClick", startTour)

  buildImport()
  ready = true
end

-- The build is tried once: a failure partway (a contained Blizzard API error) would leave
-- half the widgets, and a retry would stack the same named frames, title and rule again.
-- The panel then stays as far as it got, and refresh does nothing.
local onShow = Guard.Safe(function()
  if not started then
    started = true
    build()
  end
  refresh()
end)

---------------------------------------------------------------------------
-- API and registration
---------------------------------------------------------------------------
function SettingsPanel.CategoryID()
  return categoryID
end

function SettingsPanel.SetImportSource(src)
  if source ~= nil or type(src) ~= "table" or type(src.State) ~= "function" or type(src.Start) ~= "function" then
    return false
  end
  source = src
  changed()
  return true
end

ns.Init.Register("Settings", function()
  frame = CreateFrame("Frame")
  frame:Hide()
  frame:SetScript("OnShow", onShow)
  local category = Settings.RegisterCanvasLayoutCategory(frame, L["Player Codex"])
  Settings.RegisterAddOnCategory(category)
  categoryID = category:GetID()
  Guard.OnChange(changed)
  Store.OnChange(changed)
  -- combat enables and disables "Show the tour": refreshed a frame later, when InCombatLockdown()
  -- reads the new state (it still reads false during PLAYER_REGEN_DISABLED)
  frame:RegisterEvent("PLAYER_REGEN_DISABLED")
  frame:RegisterEvent("PLAYER_REGEN_ENABLED")
  frame:SetScript("OnEvent", Guard.Safe(function() changed() end))
end)
