local _, ns = ...

-- SettingsPanel (DR-009, SET-001..004): Options -> AddOns -> Player Codex. A canvas frame
-- registered at PLAYER_LOGIN through Init (Settings.RegisterCanvasLayoutCategory, then
-- Settings.RegisterAddOnCategory); nothing touches the game at file load. Its children
-- are built on the first display (the canvas's first OnShow):
--   the title "Player Codex", two UICheckButtonTemplate toggles ("Show status icons in
--   chat" -> chatIcons, "Show notes in player tooltips" -> tooltipNotes), the status line
--   ("Status" Active / Paused: <restriction>, wrapping in the left column) with the note
--   count under it, and the import block (hidden until TASK-015 sets a source). Long
--   translations (LOC-006, TASK-020): a toggle's label wraps to two lines, the import button
--   widens past 210 for its text and the block reaches the canvas's bottom.
-- A toggle flips the stored setting (Store.SetSetting, applied at once: ChatDecor and the
-- tooltip read it per line), then shows what the store holds: it reads nothing from the
-- game, not even its own checked state. While Blizzard restricts addons the panel still
-- works (it reads Guard's state, the store and its own widgets only); the import source is
-- not asked then.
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

local Guard, Store, Format, Icons = ns.Guard, ns.Store, ns.Format, ns.Icons
local L, Locale = ns.L, ns.Locale

local IMPORT_WIDTH = 210 -- DESIGN.md Buttons: import 200 to 210, or wider for its text (LOC-006)
-- The left column's text, from the check box's label to 14 short of the canvas's middle
-- (DESIGN.md: two columns 28 apart) in the default 665-unit canvas (Blizzard_SettingsPanel.xml).
local LABEL_WIDTH = 284

local frame, categoryID, source
local started, ready, pending = false, false, false
local chat, tips, state, count, block, button, reason

local function warmMuted()
  local c = Format.Colors.WarmMuted
  return c.r, c.g, c.b
end

---------------------------------------------------------------------------
-- Refresh
---------------------------------------------------------------------------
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

local function refresh()
  if not ready then return end -- a build that failed partway leaves no widgets to fill
  chat:SetChecked(Store.Setting("chatIcons") == true)
  tips:SetChecked(Store.Setting("tooltipNotes") == true)
  local text, r, g, b = status()
  state:SetText(text)
  state:SetTextColor(r, g, b)
  count:SetText(Locale.plural(Store.Count(), "%d notes"))
  refreshImport()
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

local toggleChat = Guard.Safe(function() toggle("chatIcons", chat) end)
local toggleTips = Guard.Safe(function() toggle("tooltipNotes", tips) end)

local startImport = Guard.Safe(function()
  if Guard.IsChatLocked() or not source then return end
  source.Start()
end)

local function checkbox(name, label, onClick)
  local box = CreateFrame("CheckButton", name, frame, "UICheckButtonTemplate")
  box.Text:SetFontObject("GameFontNormal")
  box.Text:SetWidth(LABEL_WIDTH) -- a long label wraps to a second line in its 32-unit row
  box.Text:SetJustifyH("LEFT")
  box.Text:SetMaxLines(2)
  box.Text:SetText(label)
  box:SetScript("OnClick", onClick)
  return box
end

local function fontString(parent, font)
  return parent:CreateFontString(nil, "ARTWORK", font)
end

local function buildImport()
  block = CreateFrame("Frame", nil, frame)
  block:SetPoint("TOPLEFT", frame, "TOP", 14, -62)
  block:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -16, 16) -- as tall as its wrapped lines need
  local heading = fontString(block, "GameFontHighlight")
  heading:SetPoint("TOPLEFT")
  heading:SetText(L["Import"])
  local about = fontString(block, "GameFontHighlightSmall")
  about:SetPoint("TOPLEFT", heading, "BOTTOMLEFT", 0, -4)
  about:SetPoint("RIGHT", block, "RIGHT")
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
  -- The one-line reason or found count beneath the button (TASK-015 fills it; long
  -- translations wrap: TASK-020).
  reason = fontString(block, "GameFontHighlightSmall")
  reason:SetPoint("TOPLEFT", button, "BOTTOMLEFT", 0, -6)
  reason:SetPoint("RIGHT", block, "RIGHT")
  reason:SetJustifyH("LEFT")
  reason:SetWordWrap(true)
  block:Hide()
end

-- The canvas's children, as Blizzard's own category header draws its title and rule
-- (Blizzard_SettingsList.xml:15-24): two columns 28 apart (DESIGN.md Layout).
local function build()
  local title = fontString(frame, "GameFontHighlightHuge")
  title:SetPoint("TOPLEFT", 7, -22)
  title:SetText(L["Player Codex"])
  local rule = frame:CreateTexture(nil, "ARTWORK")
  rule:SetAtlas("Options_HorizontalDivider", true)
  rule:SetPoint("TOP", 0, -50)

  chat = checkbox("PlayerCodexSettingsChatIcons", L["Show status icons in chat"], toggleChat)
  chat:SetPoint("TOPLEFT", 4, -62)
  -- the template's 32-unit buttons touch: their boxes sit 12 apart (DESIGN.md Layout)
  tips = checkbox("PlayerCodexSettingsTooltipNotes", L["Show notes in player tooltips"], toggleTips)
  tips:SetPoint("TOPLEFT", chat, "BOTTOMLEFT", 0, 0)

  local label = fontString(frame, "GameFontNormalSmall")
  label:SetPoint("TOPLEFT", tips, "BOTTOMLEFT", 6, -8)
  label:SetText(L["Status"])
  -- The state wraps within the left column; the count goes on the line under it (LOC-006).
  state = fontString(frame, "GameFontHighlightSmall")
  state:SetPoint("TOPLEFT", label, "TOPRIGHT", 10, 0)
  state:SetPoint("RIGHT", frame, "TOP", -14, 0)
  state:SetJustifyH("LEFT")
  state:SetMaxLines(2)
  count = fontString(frame, "GameFontHighlightSmall")
  count:SetPoint("TOPLEFT", state, "BOTTOMLEFT", 0, -4)
  count:SetPoint("RIGHT", frame, "TOP", -14, 0)
  count:SetJustifyH("LEFT")
  count:SetWordWrap(false)
  count:SetTextColor(warmMuted())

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
end)
