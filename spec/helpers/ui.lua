-- UI spec helper: a strict fake WoW widget toolkit and a loader for the addon.
--
--   ui.FILES                 the addon's .lua files in TOC order
--   ui.tocFiles(dir)         the same for any addon dir (the .lua entries of its TOC)
--   ui.TEMPLATES             [templateName] = fn(widget, fake): the templates CreateFrame
--                            knows; later tasks register their own. Any other name raises,
--                            and so does every Secure*Template (NFR-003).
--   ui.load(opts) -> ns, env, fake, out
--   ui.filesBefore(entry)    the TOC files before entry (raises for an entry not in the
--                            TOC): a unit spec of a core module loads these, so the
--                            client logs in but Init does not exist
--   ui.spy(tbl, name[, fn])  wraps tbl[name] (or replaces it with fn); the spy counts
--                            calls in .n and keeps each call's args in .calls (a list
--                            of {n = select("#"), ...})
--   ui.letters(s)            the UTF-8 characters of s (what SetMaxLetters counts)
--   ui.capLetters(s, n)      s cut to n UTF-8 characters (nil or 0: no limit)
--   ui.LINE_HEIGHT           14: a GameFontHighlight line (DESIGN.md Body)
--   ui.STRATA                the frame stratas in drawing order, lowest first (TASK-038)
-- FontStrings are measured by spec/helpers/text.lua (TASK-020): in the font object's height
-- for the client's locale, wrapping at spaces; see W:GetStringWidth below.
--
-- ui.load opts:
--   client   the game client (spec/helpers/apis.lua M.CLIENTS): "forever" (default:
--            WOW_PROJECT_CAMELOT = WOW_PROJECT_ID = 18, RegionalUniqueNamesEnabled),
--            "retail" (live 12.1.5: WOW_PROJECT_ID = WOW_PROJECT_MAINLINE = 1, no
--            RegionalUniqueNamesEnabled), "retail_ptr" (12.1.7 PTR: Retail with
--            RegionalUniqueNamesEnabled) or "classic" (WOW_PROJECT_ID = 2, unsupported).
--            Each sets WOW_PROJECT_MAINLINE, WOW_PROJECT_CLASSIC, GetBuildInfo (not
--            classic) and GetNormalizedRealmName; globals and without apply after it
--   files    the files to load, relative to the addon dir (default ui.FILES)
--   dir      the addon dir (default "PlayerCodex"; harness specs use a temp tree)
--   name     the folder name the client reports: the files' first argument and the
--            ADDON_LOADED payload (default "PlayerCodex"; a GitHub zip unpacks to
--            "PlayerCodex-main", and the client then reports that)
--   db       PlayerCodexDB as the saved file holds it: deep-copied and assigned after
--            the files ran, before ADDON_LOADED (nil: the saved file has no such
--            variable, so whatever the files set stays; false is assigned)
--   login    false: assign the SavedVariables but fire no ADDON_LOADED / PLAYER_LOGIN
--            (the spec fires them)
--   globals  extra env globals (set before the addon files load)
--   wrap     { [globalName] = fn(original) -> replacement }, applied before loading
--   without  list of global names removed from the env
--   strict_safe  every handler the addon gives the client must be a Guard-tagged
--            wrapper, or the registering call raises (default ui.STRICT_SAFE). Checked:
--            SetScript and HookScript (OnEvent included), EventRegistry:RegisterCallback,
--            ChatFrameUtil.AddSenderNameFilter / AddMessageEventFilter, Menu.ModifyMenu,
--            TooltipDataProcessor.AddTooltipPostCall, C_Timer.After,
--            a Settings canvas frame's OnRefresh / OnCommit / OnDefault (at registration
--            and each call), ScrollBoxListView:SetElementInitializer,
--            StaticPopupDialogs[k].OnAccept / OnCancel / OnShow (on assignment and at
--            StaticPopup_Show) and SlashCmdList[k]. nil (clearing) is always allowed.
--   locale   the client's locale (default "enUS"): GetLocale returns it and FontStrings
--            are measured in its alphabet's font heights (fake.locale; TASK-020)
--   strings  a translation table registered for locale right after Locales/Locale.lua, as a
--            Locales/<code>.lua file registers its own (TASK-020's pseudo-locales)
--   withoutTemplates  template names the client does not define (TASK-038): CreateFrame raises
--            "unknown template" and C_XMLUtil.GetTemplateInfo returns nothing for each
--   isWrapped  fn(f) -> bool, the strict_safe predicate (default: ns.Guard exists and
--            ns.Guard.IsWrapped(f); fails closed before Guard is loaded)
-- After loading, ui.load assigns the SavedVariables and fires ADDON_LOADED(name,
-- false) and PLAYER_LOGIN (unless login = false).
--
-- fake:
--   newFrame(kind, name, parent, template)  CreateFrame without the type check
--   widgets, named(name), find(pred), findAll(pred)
--   text(s)       the first visible widget whose text is s, else the first one
--   visible(w)    w and every parent are shown
--   click(w, button)  PreClick, OnClick, PostClick (args: button or "LeftButton",
--                 down = false); toggles a CheckButton; a disabled or hidden button
--                 (it or a parent not shown) ignores it, as the client sends it no click;
--                 an enabled, visible edit box takes the keyboard focus instead (TASK-026)
--   wheel(w, delta)  the mouse wheel over w (1 up, -1 down): its OnMouseWheel(w, delta),
--                 when w is visible (TASK-026) and takes the wheel (IsMouseWheelEnabled; TASK-055)
--   shift(down)   IsShiftKeyDown() returns down (default false; TASK-026)
--   highlighted(editBox)  the box's text is highlighted (HighlightText's start ~= stop)
--   enter(w), leave(w)  OnEnter / OnLeave; hiding w under the mouse runs OnLeave
--   hover(w)      the cursor moves onto w (nil: off every frame): IsMouseOver is true for w
--                 and its parents; the frame that had the mouse focus gets OnLeave, then w
--                 OnEnter (a disabled button only with SetMotionScriptsWhileDisabled(true))
--   hover(w, above)  above: other frames the cursor is over too, listed before w in GetMouseFoci
--                 (the client lists every frame under the cursor, the topmost first); they get no
--                 OnEnter or OnLeave
--   mouseFocus    the frame under the cursor (fake.hover; a ScrollBox row laid out where the
--                 cursor rests takes it: spec/helpers/scrollbox.lua)
--   mouseAbove    the frames fake.hover(w, above) was given, or nil
--   type(editBox, s)  sets the text as typing does: OnTextChanged(self, true); the
--                 letters past the box's SetMaxLetters are refused
--   pressEnter(editBox)  OnEnterPressed (a box inserts nothing itself: the script does)
--   drag(w, dx, dy)  OnDragStart, w's first point moves by dx, dy, OnDragStop
--   hardware, forbidden, withHardware(fn, ...)  the player's input: hardware is true only while
--                 click, pressEnter, type, escape or a popup's button dispatches; a restricted API
--                 called outside one is refused and named in forbidden (TASK-057)
--   escape() -> what  the Escape key: a focused visible edit box's OnEscapePressed,
--                 else a shown keyboard-enabled frame's OnKeyDown("ESCAPE") ("keyboard",
--                 TASK-038), else the shown hideOnEscape popups, else the shown Settings panel closes,
--                 else every shown UISpecialFrames frame hides; "editbox", "dialog",
--                 "settings", "window" or "menu" (nothing took it)
--   hideUIPanel(frame)  HideUIPanel for an addon's frame: refused in combat (blocked
--                 counts the refusals), else frame:Hide()
--   securecall(fn, ...)  securecallfunction: an error goes to the error handler
--   managedScrollBars  ScrollUtil.AddManagedScrollBarVisibilityBehavior's records
--   fire(event, ...)  OnEvent on every frame registered for event, in creation order.
--                 ADDON_RESTRICTION_STATE_CHANGED needs its (type, state) payload, and
--                 every restriction query reads false while it is dispatched
--   changeRestriction(type, active)  turns a restriction on (the event, then active)
--                 or off (inactive, then the event), in the client's order
--   flush()       runs queued C_Timer callbacks (in queue order, whatever their delay:
--                 the real After(0) fires on the next frame, a longer delay later)
--   now, advance(s)  GetTime()'s value (seconds, from 1000), and the time moved on by s: each
--                 C_Timer callback runs once its delay has passed, in due order (TASK-053)
--   timerDelays   the delay of every C_Timer.After call, in call order (After refuses a
--                 callback that is no function, as the client does)
--   combat(bool)  the InCombatLockdown result
--   enterCombat(), leaveCombat()  combat in the client's order: PLAYER_REGEN_DISABLED, then
--                 InCombatLockdown() true; false, then PLAYER_REGEN_ENABLED (TASK-038)
--   tooltip       GameTooltip: { owner, anchor, offset = {x, y}, minWidth, shown,
--                 lines = {{text, r, g, b, wrap =, leftOffset =; double lines also
--                 right =, rr =, rg =, rb =}} }
--                 data: the primary tooltip data SetUnit(token) makes from
--                 fake.units[token] (TASK-012); GetUnit() reads it back
--   secretCalls   the issecretvalue / canaccessvalue call counts (spec/helpers/secret.lua)
--   client        the client's name (the client option)
--   locale        the client's locale (the locale option, default "enUS")
--   userFontScale the user text scale (default 1): the user-scaled font objects are measured
--                 and read back (FontString:GetFont) at their base height times it
--   rect(w[, cache]) -> left, bottom, right, top  where w is drawn, from its anchors, in
--                 UIParent units (1024 x 768, y up); raises for a region without points
--   textLayout(fs[, width]) -> { lines, truncated, height, lineHeight, widths }  the drawn
--                 layout of a FontString at width (default: its rect's width)
--   realm         the realm as the client names it (default "Argent Dawn"), or a
--                 function GetNormalizedRealmName calls instead
--   regionalNames what RegionalUniqueNamesEnabled returns (default true), or a function
--   loggedIn      set by fire("PLAYER_LOGIN"); ui.load leaves it true, a spec sets it
--                 false to model the time before login
--   out           the printed lines
--   plus the API state and client-side dispatch of spec/helpers/apis.lua
--   and the ScrollBox list globals of spec/helpers/scrollbox.lua (the WowScrollBoxList
--   template, CreateIndexRangeDataProvider, CreateScrollBoxListLinearView); SEARCH
--   (restrictions, chat filters, openMenu, processTooltip, settings, popups, ...)
-- env.errors collects errors sent to geterrorhandler(), including the errors client
-- code catches from addon callbacks (securecallfunction).
--
-- Widget fake: strict, like the client. Each widget kind has the method set of its
-- real widget type (ui.API[kind]: ScriptRegion < Region < Texture / FontString,
-- ScriptRegion < Frame < Button < CheckButton, ...). A method of that set is the
-- implementation below, or a stub that records the call in w.calls as {name, ...}
-- and returns nil. Any other key reads as nil, so calling a misspelt or missing
-- method raises "attempt to call method 'X' (a nil value)", as on the client.
-- CreateFrame rejects unknown frame types (any case is fine: "FRAME"); SetScript and
-- HookScript reject a script the type does not have (ui.SCRIPTS[kind]).
local addon = require("spec.helpers.addon")
local apis = require("spec.helpers.apis")
local load_addon = require("spec.helpers.load_addon")
local scrollbox = require("spec.helpers.scrollbox")
local secret = require("spec.helpers.secret")
local text = require("spec.helpers.text")
local toc = require("spec.helpers.toc")

local ADDON_NAME = "PlayerCodex"

local ui = {}

-- The strict_safe default: on since TASK-003 (Guard exists). Harness specs that
-- test the fake itself load with strict_safe = false.
ui.STRICT_SAFE = true

---------------------------------------------------------------------------
-- File list, read from the TOC so it follows the client's load order.
---------------------------------------------------------------------------
-- The .lua entries of dir's TOC, in order, with / separators.
function ui.tocFiles(dir)
  local files = {}
  for _, entry in ipairs(toc.parse(dir .. "/" .. toc.NAME).files) do
    if entry:match("%.lua$") then files[#files + 1] = (entry:gsub("\\", "/")) end
  end
  return files
end

ui.FILES = ui.tocFiles(ADDON_NAME)

-- The addon's TOC files before entry (a unit spec of a core module loads these: the
-- client logs in, Init does not exist), raising when entry is not in the TOC.
function ui.filesBefore(entry)
  local out = {}
  for _, f in ipairs(ui.FILES) do
    if f == entry then return out end
    out[#out + 1] = f
  end
  error("ui.filesBefore: " .. tostring(entry) .. " is not in the TOC", 2)
end

---------------------------------------------------------------------------
-- Small utilities.
---------------------------------------------------------------------------
local function deepcopy(v, seen)
  if type(v) ~= "table" then return v end
  seen = seen or {}
  if seen[v] then return seen[v] end
  local out = {}
  seen[v] = out
  for k, x in pairs(v) do out[deepcopy(k, seen)] = deepcopy(x, seen) end
  return out
end

local function packArgs(...)
  return { n = select("#", ...), ... }
end

function ui.spy(tbl, name, fn)
  local original = tbl[name]
  local impl = fn or original
  local spy = { n = 0, calls = {}, original = original }
  tbl[name] = function(...)
    spy.n = spy.n + 1
    spy.calls[spy.n] = packArgs(...)
    if type(impl) == "function" then return impl(...) end
  end
  return spy
end

-- The UTF-8 characters of s (each byte that is not a continuation byte starts one).
function ui.letters(s)
  return select(2, (s or ""):gsub("[^\128-\191]", ""))
end

-- s cut to at most n UTF-8 characters (n nil or 0: no limit), never inside one.
function ui.capLetters(s, n)
  if not n or n <= 0 then return s end
  local count = 0
  for i = 1, #s do
    local b = s:byte(i)
    if b < 128 or b > 191 then
      count = count + 1
      if count > n then return s:sub(1, i - 1) end
    end
  end
  return s
end

---------------------------------------------------------------------------
-- Widget fake.
---------------------------------------------------------------------------
local W = {} -- implemented widget methods

local function normPoint(self, point, a, b, c, d)
  if type(a) == "number" then return { point, self.parent, point, a, b or 0 } end
  if a == nil then return { point, self.parent, point, 0, 0 } end
  if type(b) == "number" then return { point, a, point, b, c or 0 } end
  return { point, a, b or point, c or 0, d or 0 }
end

function W:SetPoint(point, ...)
  local p = normPoint(self, point, ...)
  for i, old in ipairs(self.points) do
    if old[1] == point then self.points[i] = p; return end
  end
  self.points[#self.points + 1] = p
end
function W:GetPoint(i)
  local p = self.points[i or 1]
  if not p then return nil end
  return p[1], p[2], p[3], p[4], p[5]
end
function W:GetNumPoints() return #self.points end
function W:ClearAllPoints() self.points = {}; self.allPoints = nil end
function W:SetAllPoints(rel)
  rel = rel or self.parent
  self.points = { { "TOPLEFT", rel, "TOPLEFT", 0, 0 }, { "BOTTOMRIGHT", rel, "BOTTOMRIGHT", 0, 0 } }
  self.allPoints = rel
end

-- A scroll child's new size re-measures its scroll frame (W:SetScrollChild below).
local scrollRanges
local function resized(self)
  if self.scrollParent then scrollRanges(self.scrollParent) end
end
function W:SetSize(w, h) self.width, self.height = w, h; resized(self) end
function W:SetWidth(w) self.width = w; resized(self) end
function W:SetHeight(h) self.height = h; resized(self) end
function W:GetWidth() return self.width or 0 end
function W:GetHeight() return self.height or 0 end
function W:GetSize() return self:GetWidth(), self:GetHeight() end

local function run(self, script, ...)
  local fn = self.scripts[script]
  if fn then return fn(self, ...) end
end

function W:Show()
  if self.shown then return end
  self.shown = true
  run(self, "OnShow")
end
function W:Hide()
  if not self.shown then return end
  self.shown = false
  run(self, "OnHide")
  -- the client sends OnLeave to a frame hidden under the mouse
  if self.mouseOver then
    self.mouseOver = nil
    -- and it no longer holds the mouse focus (the next focus update hands it on)
    if self._client.mouseFocus == self then self._client.mouseFocus = nil end
    run(self, "OnLeave", false)
  end
end
function W:SetShown(v) if v then self:Show() else self:Hide() end end
function W:IsShown() return self.shown end
function W:IsMouseOver() return self.mouseOver == true end
-- TASK-038: GetRect in the region's own scale, nothing when it cannot be placed
-- (SimpleScriptRegionAPIDocumentation.lua:169-184, MayReturnNothing); fake.rect is where it is
-- drawn, in UIParent units.
function W:GetRect()
  local ok, l, b, r, t = pcall(self._client.rect, self)
  if not ok then return end
  local s = self:GetEffectiveScale() / self._client.globals.UIParent:GetEffectiveScale()
  return l / s, b / s, (r - l) / s, (t - b) / s
end
-- The rect's centre, in the same units as GetRect (1.1.0's minimap button reads its Minimap's).
function W:GetCenter()
  local l, b, w, h = self:GetRect()
  if not l then return end
  return l + w / 2, b + h / 2
end
function W:IsVisible()
  local w = self
  while w do
    if not w.shown then return false end
    w = w.parent
  end
  return true
end
function W:SetAttribute(name, value)
  self.attributes[name] = value
  run(self, "OnAttributeChanged", name, value)
end
function W:GetAttribute(name) return self.attributes[name] end

-- EditBox:SetText fires OnTextChanged(self, false), as on the client. A button's
-- SetText sets its font string's text too (GetFontString).
-- An edit box keeps at most SetMaxLetters letters of the text it is given (whether the
-- client's SetText does is not documented: the stricter reading, in-game checklist).
function W:SetText(t)
  if self.kind == "EditBox" then t = ui.capLetters(t, self.maxLetters) end
  self.text = t
  local fs = self.fontString
  if fs then fs.text = t end
  if self.kind == "EditBox" then run(self, "OnTextChanged", false) end
end
function W:SetFontString(fs) self.fontString = fs end
function W:GetFontString() return self.fontString end
function W:GetText() return self.text end
-- 1.5.0 (TASK-058): a frame's id (Frame:SetID / GetID, 0 until set, as the client gives it).
function W:SetID(id) self.id = id end
function W:GetID() return self.id or 0 end

-- 1.2.0 (TASK-051): a chat frame's line, kept in fake.chat (ScrollingMessageFrame).
function W:AddMessage(text, r, g, b, id)
  local chat = self._client.chat
  chat[#chat + 1] = { frame = self, text = text, r = r, g = g, b = b, id = id }
end
function W:SetFormattedText(fmt, ...) self.text = string.format(fmt, ...) end
function W:SetTextColor(r, g, b, a) self.textColor = { r, g, b, a } end
function W:GetTextColor()
  local c = self.textColor or {}
  return c[1], c[2], c[3], c[4]
end
function W:SetFontObject(f) self.font = f end
function W:GetFontObject() return self.font end
function W:SetShadowOffset(x, y) self.shadowOffset = { x, y } end
function W:GetShadowOffset()
  local o = self.shadowOffset or { 0, 0 }
  return o[1], o[2]
end
function W:SetShadowColor(r, g, b, a) self.shadowColor = { r, g, b, a } end
function W:GetShadowColor()
  local c = self.shadowColor or { 0, 0, 0, 0 }
  return c[1], c[2], c[3], c[4]
end
function W:SetWordWrap(v) self.wordWrap = v end
function W:SetJustifyH(v) self.justifyH = v end
function W:SetJustifyV(v) self.justifyV = v end
-- TASK-020: text is measured by spec/helpers/text.lua in the font object's height for the
-- client's locale (fake.locale). The immediate measures (GetStringHeight, GetNumLines,
-- IsTruncated) wrap at the SetWidth width only: a width that comes from anchors is laid out
-- by the client on the next frame (C side; the stricter reading, plan D6). fake.textLayout(fs)
-- is the drawn layout, at the anchored width.
-- The user text scale (fake.userFontScale, default 1) multiplies the height of every user-scaled font
-- object, as TextSizeManager does with SetFontHeight(baseHeight * scale) on each font that
-- canBeUserScaled (Blizzard_AccessibilityTemplates/TextSizeManager.lua:52-61); the objects are the
-- UserScaledFont* ones (FontStyles.xml:430-436).
local function fontSize(self)
  local size = text.size(self.font, self._client.locale)
  if type(self.font) == "string" and self.font:find("^UserScaledFont") then size = size * (self._client.userFontScale or 1) end
  return size
end
-- FontString:GetFont() -> fontFile, fontHeight, flags (SimpleFontStringAPIDocumentation.lua:121-135):
-- the height of its font object as it is now, scale included; nothing without a font object.
function W:GetFont()
  if self.font == nil then return nil end
  return "Fonts\\" .. "FRIZQT__" .. ".TTF", fontSize(self), ""
end
local function shownLines(self, width)
  local size, wrap = fontSize(self), self.wordWrap ~= false
  local lines, truncated = text.lines(self.text or "", size, width, wrap), false
  if width and not wrap then
    for i, w in ipairs(lines) do
      if w > width + 1e-6 then lines[i] = width; truncated = true end
    end
  end
  local cap, spacing = #lines, self.spacing or 0
  if (self.maxLines or 0) > 0 then cap = math.min(cap, self.maxLines) end
  local h = (self.height or 0) > 0 and self.height or nil
  if h then cap = math.min(cap, math.max(1, math.floor((h + spacing) / (size + spacing) + 1e-6))) end
  if cap < #lines then truncated = true end
  local n = (self.text or "") == "" and 0 or cap
  return { lines = n, truncated = truncated, height = n == 0 and 0 or n * size + (n - 1) * spacing,
    lineHeight = size, widths = lines }
end
local function setWidth(self) return (self.width or 0) > 0 and self.width or nil end
function W:GetStringWidth() return text.width(self.text or "", fontSize(self)) end
function W:GetUnboundedStringWidth() return self:GetStringWidth() end
function W:GetStringHeight() return shownLines(self, setWidth(self)).height end
function W:GetNumLines() return shownLines(self, setWidth(self)).lines end
function W:IsTruncated() return shownLines(self, setWidth(self)).truncated end
function W:GetLineHeight() return fontSize(self) end
function W:SetMaxLines(n) self.maxLines = n end
function W:GetMaxLines() return self.maxLines or 0 end
function W:SetSpacing(n) self.spacing = n end
function W:GetSpacing() return self.spacing or 0 end
function W:CanWordWrap() return self.wordWrap ~= false end

-- The client refuses a script the widget type does not have. Both check the
-- handler under strict_safe.
local function requireScript(self, method, name)
  if not ui.SCRIPTS[self.kind][name] then
    error(("%s:%s(): %s has no %q script"):format(self.kind, method, self.kind, tostring(name)), 3)
  end
end
function W:SetScript(name, fn)
  requireScript(self, "SetScript", name)
  self._client.requireWrapped("SetScript(" .. tostring(name) .. ")", fn)
  self.scripts[name] = fn
end
function W:GetScript(name) return self.scripts[name] end
function W:HasScript(name) return ui.SCRIPTS[self.kind][name] == true end
function W:HookScript(name, fn)
  requireScript(self, "HookScript", name)
  self._client.requireWrapped("HookScript(" .. tostring(name) .. ")", fn)
  local old = self.scripts[name]
  if old then
    self.scripts[name] = function(...) old(...); return fn(...) end
  else
    self.scripts[name] = fn
  end
end

-- Children are made by the client that made their parent.
function W:CreateTexture(name, layer, template, sub)
  local t = self._client.newFrame("Texture", name, self)
  t.layer, t.textureTemplate, t.sublevel = layer, template, sub
  return t
end
function W:CreateFontString(name, layer, font)
  local fs = self._client.newFrame("FontString", name, self)
  fs.layer, fs.font = layer, font
  return fs
end

function W:GetParent() return self.parent end
-- Each frame keeps its children in creation order (GetChildren / GetRegions).
local function adopt(parent, child)
  if not parent then return end
  parent._children[#parent._children + 1] = child
end
function W:SetParent(p)
  local old = self.parent and self.parent._children
  for i, c in ipairs(old or {}) do
    if c == self then table.remove(old, i); break end
  end
  self.parent = p
  adopt(p, self)
end
local function isRegion(w) return w.kind == "Texture" or w.kind == "FontString" end
function W:GetChildren()
  local out = {}
  for _, c in ipairs(self._children) do
    if not isRegion(c) then out[#out + 1] = c end
  end
  return unpack(out)
end
function W:GetRegions()
  local out = {}
  for _, c in ipairs(self._children) do
    if isRegion(c) then out[#out + 1] = c end
  end
  return unpack(out)
end
function W:GetName() return self.name end
function W:GetObjectType() return self.kind end
function W:RegisterEvent(e) self.events[e] = true end
function W:UnregisterEvent(e) self.events[e] = nil end
function W:UnregisterAllEvents() self.events = {} end
function W:IsEventRegistered(e) return self.events[e] == true end

-- Textures.
function W:SetAtlas(a, useAtlasSize) self.atlas = a; self.useAtlasSize = useAtlasSize == true; self.texture = nil end
function W:GetAtlas() return self.atlas end
function W:SetTexture(t) self.texture = t; self.atlas = nil; self.useAtlasSize = nil end
function W:GetTexture() return self.texture end
function W:SetTexCoord(...) self.texCoord = { ... } end
-- Always the 8 corner values (ULx, ULy, LLx, LLy, URx, URy, LRx, LRy), like the client.
function W:GetTexCoord()
  local c = self.texCoord
  if not c then return 0, 0, 0, 1, 1, 0, 1, 1 end
  if #c == 4 then return c[1], c[3], c[1], c[4], c[2], c[3], c[2], c[4] end
  return unpack(c, 1, 8)
end
function W:SetVertexColor(r, g, b, a) self.vertex = { r, g, b, a } end
function W:GetVertexColor()
  local c = self.vertex or { 1, 1, 1, 1 }
  return c[1], c[2], c[3], c[4]
end
-- SetDesaturated(v) is SetDesaturation(v and 1 or 0) (SimpleTextureBaseAPIDocumentation.lua:417-438).
function W:SetDesaturation(d) self.desaturation = d end
function W:GetDesaturation() return self.desaturation or 0 end
function W:SetDesaturated(v) self.desaturation = v and 1 or 0 end
function W:IsDesaturated() return (self.desaturation or 0) > 0 end
function W:SetColorTexture(r, g, b, a) self.color = { r, g, b, a } end
function W:SetBlendMode(m) self.blend = m end
function W:GetBlendMode() return self.blend end
function W:SetDrawLayer(layer, sub) self.layer, self.sublevel = layer, sub end
function W:GetDrawLayer() return self.layer, self.sublevel end

-- Frame state.
function W:SetAlpha(a) self.alpha = a end
function W:GetAlpha() return self.alpha or 1 end
function W:SetScale(s) self.scale = s end
function W:GetScale() return self.scale or 1 end
-- TASK-030: the scale the region is drawn at, its own times its parents' up to UIParent's (the UI
-- scale: fake.setUIScale). SimpleRegionAPIDocumentation.lua:38-50 / SimpleFrameAPIDocumentation.lua:
-- 381-393 (a number, never nil). A texture has no scale of its own here (the fake gives it none).
function W:GetEffectiveScale()
  local s = self.scale or 1
  if self.parent then return s * self.parent:GetEffectiveScale() end
  return s
end
function W:SetChecked(v) self.checked = v and true or false end
function W:GetChecked() return self.checked or false end
-- TASK-038: a button with a NormalFont and a DisabledFont draws its text in the DisabledFont
-- while disabled (C side; the fonts: SecureUIPanelTemplates.xml:81-84).
local function buttonFont(self)
  if self.normalFontObject and self.fontString then
    self.fontString.font = self.enabled == false and self.disabledFontObject or self.normalFontObject
  end
end
function W:Enable() self.enabled = true; buttonFont(self) end
function W:Disable() self.enabled = false; buttonFont(self) end
function W:SetEnabled(v) self.enabled = v and true or false; buttonFont(self) end
function W:GetNormalFontObject() return self.normalFontObject end
function W:GetDisabledFontObject() return self.disabledFontObject end
function W:IsEnabled() return self.enabled ~= false end
function W:SetFrameStrata(s) self.strata = s end
function W:GetFrameStrata() return self.strata or (self.parent and self.parent:GetFrameStrata()) or "MEDIUM" end
function W:SetFrameLevel(l) self.level = l end
function W:GetFrameLevel()
  if self.level then return self.level end
  return self.parent and self.parent:GetFrameLevel() + 1 or 0
end
function W:SetToplevel(v) self.toplevel = v end
function W:Raise() self.raised = (self.raised or 0) + 1 end

-- Mouse and moving.
function W:SetMovable(v) self.movable = v end
function W:IsMovable() return self.movable == true end
-- TASK-038: EnableKeyboard (a frame takes no keyboard input until enabled) and
-- IsKeyboardEnabled (SimpleFrameAPIDocumentation.lua:247-256, 848-858)
function W:EnableKeyboard(v) self.keyboard = v and true or false end
function W:IsKeyboardEnabled() return self.keyboard == true end
function W:EnableMouse(v) self.mouse = v end
-- TASK-038: IsMouseEnabled, the EnableMouse flag (SimpleScriptRegionAPIDocumentation.lua:73, 467)
function W:IsMouseEnabled() return self.mouse == true end
-- TASK-055: the wheel flag (SimpleScriptRegionAPIDocumentation.lua: EnableMouseWheel,
-- IsMouseWheelEnabled): a frame with an OnMouseWheel script takes the wheel until
-- EnableMouseWheel(false) (setting the script turns it on, C side: in-game checklist ST-12)
function W:EnableMouseWheel(v) self.wheel = v and true or false end
function W:IsMouseWheelEnabled()
  if self.wheel ~= nil then return self.wheel end
  return self.scripts ~= nil and self.scripts.OnMouseWheel ~= nil
end
function W:RegisterForDrag(...) self.drag = { ... } end
function W:RegisterForClicks(...) self.clicks = { ... } end
-- A frame follows the mouse between StartMoving and StopMovingOrSizing. The fake commits
-- the move at the stop (fake.drag records it in moveBy), so the anchors GetPoint reports
-- are the old ones until then: the stricter reading (see fake.drag).
function W:StartMoving() self.moving = true end
function W:StopMovingOrSizing()
  local by, p = self.moveBy, self.points[1]
  self.moveBy, self.moving = nil, false
  if by and p then p[4], p[5] = p[4] + by[1], p[5] + by[2] end
end
function W:SetClampedToScreen(v) self.clamped = v end
-- The clickable area's insets from the frame's edges (a negative inset reaches past the edge:
-- SimpleFrameAPIDocumentation SetHitRectInsets / GetHitRectInsets).
function W:SetHitRectInsets(l, r, t, b) self.hitRect = { l, r, t, b } end
function W:GetHitRectInsets()
  local h = self.hitRect or { 0, 0, 0, 0 }
  return h[1], h[2], h[3], h[4]
end

-- Button parts.
function W:SetHighlightTexture(t, blend) self.highlight = t; self.highlightBlend = blend end
-- The highlight texture object when one was set as a texture (a path reads as nil).
function W:GetHighlightTexture()
  if type(self.highlight) == "table" then return self.highlight end
end
function W:SetNormalTexture(t) self.normal = t end
-- A button's text width is its font string's (FitToText reads it).
function W:GetTextWidth()
  local fs = self.fontString
  return fs and fs:GetStringWidth() or 0
end
function W:SetPushedTexture(t) self.pushed = t end
-- Whether a disabled button still gets OnEnter / OnLeave (fake.hover reads it).
function W:SetMotionScriptsWhileDisabled(v) self.motionWhileDisabled = v and true or false end
function W:GetMotionScriptsWhileDisabled() return self.motionWhileDisabled == true end

-- Scroll and edit.
-- A ScrollFrame (C side; SimpleScrollFrameAPIDocumentation.lua:65-120 names the calls): the
-- scroll child is drawn from the frame's top-left, moved up by the vertical scroll (its own
-- points are not used: fake.rect); each range is how far the child passes the frame, 0 when it
-- fits. A new child, or a new size of it, re-measures both ranges and runs
-- OnScrollRangeChanged(self, xrange, yrange) when one changed (the client re-measures on its
-- next layout pass: the fake does it at once). SetVerticalScroll runs OnVerticalScroll(self,
-- offset) when the offset changes. The frame's size is its drawn rect (an anchored frame's
-- GetWidth / GetHeight on the client; the fake's return only SetSize).
local function frameSize(sf)
  local ok, l, b, r, t = pcall(sf._client.rect, sf)
  if not ok then return sf.width or 0, sf.height or 0 end
  return r - l, t - b
end
local function ranges(sf)
  local c = sf.scrollChild
  if not c then return 0, 0 end
  local w, h = frameSize(sf)
  return math.max(0, (c.width or 0) - w), math.max(0, (c.height or 0) - h)
end
scrollRanges = function(sf)
  local x, y = ranges(sf)
  if x == sf.xrange and y == sf.yrange then return end
  sf.xrange, sf.yrange = x, y
  run(sf, "OnScrollRangeChanged", x, y)
end
function W:SetScrollChild(c)
  if self.scrollChild then self.scrollChild.scrollParent = nil end
  self.scrollChild, c.scrollParent = c, self
  scrollRanges(self)
end
function W:GetScrollChild() return self.scrollChild end
function W:SetVerticalScroll(v)
  if v == self.verticalScroll then return end
  self.verticalScroll = v
  run(self, "OnVerticalScroll", v)
end
function W:GetVerticalScroll() return self.verticalScroll or 0 end
function W:GetVerticalScrollRange() return (select(2, ranges(self))) end
function W:GetHorizontalScrollRange() return (ranges(self)) end
function W:GetHorizontalScroll() return self.horizontalScroll or 0 end
function W:UpdateScrollChildRect() scrollRanges(self) end
-- One edit box has the keyboard focus at a time: taking it takes it from the box that had it
-- (OnEditFocusLost there), then OnEditFocusGained here; ClearFocus runs OnEditFocusLost on the
-- box that had it and nothing on one that had not (SearchBoxTemplate's clear button and icon
-- follow these: InputBoxTemplates.lua:156-176).
function W:SetFocus()
  if self.focused then return end
  for _, w in ipairs(self._client.widgets) do
    if w.focused then
      w.focused = false
      run(w, "OnEditFocusLost")
    end
  end
  self.focused = true
  run(self, "OnEditFocusGained")
end
function W:ClearFocus()
  if not self.focused then return end
  self.focused = false
  run(self, "OnEditFocusLost")
end
function W:HasFocus() return self.focused == true end
-- HighlightText(start = 0, stop = -1) selects the text from start to stop, all of it by
-- default; HighlightText(0, 0) selects nothing (SimpleEditBoxAPIDocumentation.lua:435-444).
function W:HighlightText(start, stop) self.highlightRange = { start or 0, stop or -1 } end
function W:SetMaxLetters(n) self.maxLetters = n end
-- Letters are UTF-8 characters (SetMaxLetters counts letters, SetMaxBytes bytes:
-- SimpleEditBoxAPIDocumentation.lua:759-777); escape sequences count as their letters
-- here (the client does not count invisible ones: in-game checklist).
function W:GetNumLetters() return ui.letters(self.text) end
-- Insert at the end (the fake has no cursor), refusing letters past the limit.
function W:Insert(t)
  self.text = ui.capLetters((self.text or "") .. t, self.maxLetters)
  run(self, "OnTextChanged", false)
end
function W:GetMaxLetters() return self.maxLetters or 0 end
function W:SetMultiLine(v) self.multiLine = v and true or false end
function W:IsMultiLine() return self.multiLine == true end
function W:SetAutoFocus(v) self.autoFocus = v and true or false end
-- An edit box takes the focus when shown unless told otherwise: autoFocus defaults to true
-- (Blizzard_SharedXML/UI.xsd:1065, EditBoxType). The fake keeps the flag; it does not focus
-- a box on show.
function W:IsAutoFocus() return self.autoFocus ~= false end

---------------------------------------------------------------------------
-- The method sets of the client's widget types (retail engine, 1.60.1). Only
-- these names resolve on a widget of that kind; see the note at the top.
---------------------------------------------------------------------------
local function list(...)
  local out = {}
  for i = 1, select("#", ...) do
    for _, k in ipairs((select(i, ...))) do out[#out + 1] = k end
  end
  return out
end

local SCRIPT_REGION = {
  "GetName", "GetObjectType", "IsObjectType", "GetParent", "SetParent", "IsForbidden",
  "SetScript", "GetScript", "HookScript", "HasScript",
  "Show", "Hide", "SetShown", "IsShown", "IsVisible",
  "SetPoint", "GetPoint", "GetNumPoints", "ClearAllPoints", "ClearPoint", "SetAllPoints",
  "AdjustPointsOffset", "GetPointByName",
  "SetSize", "SetWidth", "SetHeight", "GetSize", "GetWidth", "GetHeight",
  "GetLeft", "GetRight", "GetTop", "GetBottom", "GetCenter", "GetRect", "GetScaledRect",
  "GetBoundsRect", "IsRectValid", "IsAnchoringRestricted",
  "EnableMouse", "IsMouseEnabled", "IsMouseOver", "EnableMouseMotion", "EnableMouseClicks",
  "SetMouseClickEnabled", "SetMouseMotionEnabled", "IsMouseClickEnabled", "IsMouseMotionEnabled",
  "IsMouseMotionFocus", "SetPassThroughButtons",
  "SetAlpha", "GetAlpha", "GetEffectiveAlpha", "SetIgnoreParentAlpha", "IsIgnoringParentAlpha",
  "GetEffectiveScale", "CreateAnimationGroup", "GetAnimationGroups", "StopAnimating",
  "IsDragging", "CanChangeProtectedState", "IsProtected",
}
local REGION = { "SetDrawLayer", "GetDrawLayer", "SetVertexColor", "GetVertexColor" }
local TEXTURE = {
  "SetTexture", "GetTexture", "GetTextureFileID", "GetTextureFilePath", "SetAtlas", "GetAtlas",
  "SetTexCoord", "GetTexCoord", "SetColorTexture", "SetGradient", "SetBlendMode", "GetBlendMode",
  "SetDesaturated", "IsDesaturated", "SetDesaturation", "GetDesaturation", "SetRotation",
  "GetRotation", "SetMask", "AddMaskTexture", "RemoveMaskTexture", "GetNumMaskTextures",
  "SetHorizTile", "SetVertTile", "SetTexelSnappingBias", "SetSnapToPixelGrid", "SetNonBlocking",
}
local FONT_INSTANCE = {
  "SetFont", "GetFont", "SetFontObject", "GetFontObject", "SetTextColor", "GetTextColor",
  "SetJustifyH", "GetJustifyH", "SetJustifyV", "GetJustifyV", "SetShadowColor", "GetShadowColor",
  "SetShadowOffset", "GetShadowOffset", "SetSpacing", "GetSpacing", "SetIndentedWordWrap",
}
local FONT_STRING = {
  "SetText", "GetText", "SetFormattedText", "SetWordWrap", "CanWordWrap", "SetNonSpaceWrap",
  "CanNonSpaceWrap", "SetMaxLines", "GetMaxLines", "GetNumLines", "GetStringWidth",
  "GetStringHeight", "GetUnboundedStringWidth", "GetWrappedWidth", "IsTruncated", "SetTextHeight",
  "SetTextScale", "GetTextScale", "GetLineHeight", "SetTextToFit",
}
local FRAME = {
  "CreateTexture", "CreateFontString", "CreateMaskTexture", "CreateLine",
  "RegisterEvent", "UnregisterEvent", "UnregisterAllEvents", "IsEventRegistered", "RegisterUnitEvent",
  "SetFrameStrata", "GetFrameStrata", "SetFrameLevel", "GetFrameLevel", "SetFixedFrameStrata",
  "SetFixedFrameLevel", "SetToplevel", "IsToplevel", "Raise", "Lower",
  "SetMovable", "IsMovable", "SetResizable", "IsResizable", "StartMoving", "StartSizing",
  "StopMovingOrSizing", "SetUserPlaced", "IsUserPlaced", "SetDontSavePosition", "GetDontSavePosition",
  "SetClampedToScreen", "IsClampedToScreen", "SetClampRectInsets", "SetResizeBounds",
  "RegisterForDrag", "EnableMouseWheel", "IsMouseWheelEnabled", "EnableKeyboard",
  "IsKeyboardEnabled", "SetPropagateKeyboardInput", "SetPropagateMouseClicks", "SetHitRectInsets",
  "GetHitRectInsets", "SetScale", "GetScale", "SetClipsChildren", "DoesClipChildren",
  "GetChildren", "GetNumChildren", "GetRegions", "GetNumRegions", "SetID", "GetID",
  "SetAttribute", "GetAttribute", "SetHyperlinksEnabled", "SetFlattensRenderLayers",
  "SetUsingParentLevel", "SetIgnoreParentScale", "IsIgnoringParentScale",
  "SetIgnoreParentAlpha", "SetFrameBuffer", "SetDrawLayerEnabled",
}
local BUTTON = {
  "RegisterForClicks", "Click", "Enable", "Disable", "SetEnabled", "IsEnabled",
  "SetText", "GetText", "SetFormattedText", "GetTextWidth", "GetTextHeight", "SetFontString",
  "GetFontString", "SetNormalFontObject", "GetNormalFontObject", "SetHighlightFontObject",
  "GetHighlightFontObject", "SetDisabledFontObject", "GetDisabledFontObject",
  "SetNormalTexture", "GetNormalTexture", "SetPushedTexture", "GetPushedTexture",
  "SetHighlightTexture", "GetHighlightTexture", "SetDisabledTexture", "GetDisabledTexture",
  "SetNormalAtlas", "SetPushedAtlas", "SetHighlightAtlas", "SetDisabledAtlas",
  "SetButtonState", "GetButtonState", "LockHighlight", "UnlockHighlight", "IsHighlightLocked",
  "SetMotionScriptsWhileDisabled", "GetMotionScriptsWhileDisabled", "SetPushedTextOffset", "GetPushedTextOffset",
}
local CHECK_BUTTON = {
  "SetChecked", "GetChecked", "SetCheckedTexture", "GetCheckedTexture",
  "SetDisabledCheckedTexture", "GetDisabledCheckedTexture",
}
local EDIT_BOX = {
  "SetText", "GetText", "GetNumLetters", "Insert", "SetFocus", "ClearFocus", "HasFocus", "HighlightText",
  "SetAutoFocus", "IsAutoFocus", "SetMaxLetters", "GetMaxLetters", "SetMultiLine", "IsMultiLine",
  "SetNumeric", "IsNumeric", "GetNumber", "SetNumber", "SetCursorPosition", "GetCursorPosition",
  "SetTextInsets", "GetTextInsets", "SetCountInvisibleLetters", "SetHistoryLines",
  "AddHistoryLine", "ClearHistory", "SetBlinkSpeed", "Enable", "Disable", "SetEnabled",
  "IsEnabled", "SetSecurityDisablePaste", "SetHighlightColor",
}
local SCROLL_FRAME = {
  "SetScrollChild", "GetScrollChild", "SetVerticalScroll", "GetVerticalScroll",
  "SetHorizontalScroll", "GetHorizontalScroll", "GetVerticalScrollRange",
  "GetHorizontalScrollRange", "UpdateScrollChildRect",
}
local GAME_TOOLTIP = {
  "SetOwner", "GetOwner", "IsOwned", "ClearLines", "SetText", "AddLine", "AddDoubleLine",
  "AddTexture", "NumLines", "SetHyperlink", "SetUnit", "SetMinimumWidth", "GetMinimumWidth", "SetPadding",
  "FadeOut",
}

-- 1.2.0 (TASK-051): a ScrollingMessageFrame (the chat frames, FloatingChatFrame.xml:709-716):
-- the methods the rate line calls. AddMessage(text, r, g, b, id) records
-- { frame, text, r, g, b, id } in fake.chat.
local SCROLLING_MESSAGE_FRAME = { "AddMessage", "Clear", "GetNumMessages" }

local function apiSet(...)
  local t = {}
  for _, k in ipairs(list(...)) do t[k] = true end
  return t
end

-- kind -> { [methodName] = true }
ui.API = {
  Texture = apiSet(SCRIPT_REGION, REGION, TEXTURE),
  FontString = apiSet(SCRIPT_REGION, REGION, FONT_INSTANCE, FONT_STRING),
  Frame = apiSet(SCRIPT_REGION, FRAME),
  -- an intrinsic Frame (Blizzard_SharedXML/Shared/Frame/EventFrame.xml:3), e.g. MinimalScrollBar
  EventFrame = apiSet(SCRIPT_REGION, FRAME),
  Button = apiSet(SCRIPT_REGION, FRAME, BUTTON),
  CheckButton = apiSet(SCRIPT_REGION, FRAME, BUTTON, CHECK_BUTTON),
  EditBox = apiSet(SCRIPT_REGION, FRAME, FONT_INSTANCE, EDIT_BOX),
  ScrollFrame = apiSet(SCRIPT_REGION, FRAME, SCROLL_FRAME),
  GameTooltip = apiSet(SCRIPT_REGION, FRAME, GAME_TOOLTIP),
  -- TASK-040: an intrinsic Button (Blizzard_Menu/DropdownButton.xml:3-16, Forever = live)
  DropdownButton = apiSet(SCRIPT_REGION, FRAME, BUTTON),
  ScrollingMessageFrame = apiSet(SCRIPT_REGION, FRAME, FONT_INSTANCE, SCROLLING_MESSAGE_FRAME),
}
-- CreateFrame accepts these (not Texture or FontString), in any case ("FRAME").
local FRAME_TYPES = {}
for _, kind in ipairs({ "Frame", "EventFrame", "Button", "CheckButton", "EditBox", "ScrollFrame", "GameTooltip",
  "DropdownButton", "ScrollingMessageFrame" }) do
  FRAME_TYPES[kind:lower()] = kind
end

-- The script handlers of each widget type (Warcraft Wiki, "Widget script handlers").
-- SetScript and HookScript refuse any other name, as the client does.
local SCRIPT_REGION_SCRIPTS = { "OnEnter", "OnHide", "OnLeave", "OnLoad", "OnMouseDown", "OnMouseUp", "OnShow" }
local FRAME_SCRIPTS = {
  "OnAttributeChanged", "OnChar", "OnDisable", "OnDragStart", "OnDragStop", "OnEnable", "OnEvent",
  "OnGamePadButtonDown", "OnGamePadButtonUp", "OnGamePadStick", "OnHyperlinkClick", "OnHyperlinkEnter",
  "OnHyperlinkLeave", "OnKeyDown", "OnKeyUp", "OnMouseWheel", "OnReceiveDrag", "OnSizeChanged", "OnUpdate",
}
local BUTTON_SCRIPTS = { "OnClick", "OnDoubleClick", "PostClick", "PreClick" }
local EDIT_BOX_SCRIPTS = {
  "OnArrowPressed", "OnCharComposition", "OnCursorChanged", "OnEditFocusGained", "OnEditFocusLost",
  "OnEnterPressed", "OnEscapePressed", "OnInputLanguageChanged", "OnSpacePressed", "OnTabPressed",
  "OnTextChanged", "OnTextSet",
}
local SCROLL_FRAME_SCRIPTS = { "OnHorizontalScroll", "OnScrollRangeChanged", "OnVerticalScroll" }
local GAME_TOOLTIP_SCRIPTS = { "OnTooltipAddMoney", "OnTooltipCleared", "OnTooltipSetDefaultAnchor" }

-- kind -> { [scriptName] = true }
ui.SCRIPTS = {
  Texture = apiSet(SCRIPT_REGION_SCRIPTS),
  FontString = apiSet(SCRIPT_REGION_SCRIPTS),
  Frame = apiSet(SCRIPT_REGION_SCRIPTS, FRAME_SCRIPTS),
  EventFrame = apiSet(SCRIPT_REGION_SCRIPTS, FRAME_SCRIPTS),
  Button = apiSet(SCRIPT_REGION_SCRIPTS, FRAME_SCRIPTS, BUTTON_SCRIPTS),
  CheckButton = apiSet(SCRIPT_REGION_SCRIPTS, FRAME_SCRIPTS, BUTTON_SCRIPTS),
  EditBox = apiSet(SCRIPT_REGION_SCRIPTS, FRAME_SCRIPTS, EDIT_BOX_SCRIPTS),
  ScrollFrame = apiSet(SCRIPT_REGION_SCRIPTS, FRAME_SCRIPTS, SCROLL_FRAME_SCRIPTS),
  GameTooltip = apiSet(SCRIPT_REGION_SCRIPTS, FRAME_SCRIPTS, GAME_TOOLTIP_SCRIPTS),
  DropdownButton = apiSet(SCRIPT_REGION_SCRIPTS, FRAME_SCRIPTS, BUTTON_SCRIPTS),
  ScrollingMessageFrame = apiSet(SCRIPT_REGION_SCRIPTS, FRAME_SCRIPTS),
}

-- A method of the kind's set that the fake does not implement: records the call.
local stubs = {}
local function stub(k)
  local fn = stubs[k]
  if not fn then
    fn = function(self, ...)
      self.calls[#self.calls + 1] = { k, ... }
      return nil
    end
    stubs[k] = fn
  end
  return fn
end

-- One metatable per kind; its __index is a plain method table, as on the client.
-- Widget fields (mouseOver, attributes, fontString, _children, _client, ...) are
-- plain fields: none shares a name with a client method.
local KIND_MT = {}
for kind, api in pairs(ui.API) do
  local methods = {}
  for k in pairs(api) do methods[k] = W[k] or stub(k) end
  KIND_MT[kind] = { __index = methods }
end

---------------------------------------------------------------------------
-- Templates. Each builds what the Blizzard template gives the addon. Template
-- scripts are set on w.scripts directly: they are the client's, not the addon's.
---------------------------------------------------------------------------
-- A tiny CallbackRegistryMixin for template mixins (Blizzard_SharedXMLBase/
-- CallbackRegistry.lua): RegisterCallback(event, fn, owner) keeps one callback per owner
-- (a nil owner gets a fresh one), TriggerEvent calls each as fn(owner, ...) through
-- securecallfunction, in registration order (the client: pairs order, DR-010 limits).
-- where names the registration for strict_safe.
local function callbackRegistry(w, fake, where)
  local entries = {} -- [event] = { { owner, fn } }
  local anon = 0
  -- the template's own registrations (its OnLoad) are the client's: not checked
  local function add(event, fn, owner)
    if owner == nil then anon = anon + 1; owner = anon end
    local list = entries[event] or {}
    entries[event] = list
    for i = #list, 1, -1 do
      if list[i].owner == owner then table.remove(list, i) end
    end
    list[#list + 1] = { owner = owner, fn = fn }
    return owner
  end
  function w:RegisterCallback(event, fn, owner)
    fake.requireWrapped(where .. ":RegisterCallback(" .. tostring(event) .. ")", fn)
    return add(event, fn, owner)
  end
  function w:TriggerEvent(event, ...)
    local snapshot = {}
    for i, e in ipairs(entries[event] or {}) do snapshot[i] = e end
    for _, e in ipairs(snapshot) do fake.securecall(e.fn, e.owner, ...) end
  end
  return add
end

-- PortraitFrameBaseTemplate (SharedUIPanelTemplates.xml:566-622) with the Bg and close button
-- that PortraitFrameTemplate (:624-662) and ButtonFrameBaseTemplate (:687-709; live :660-682)
-- both add: 338x424, NineSlice, PortraitContainer.portrait (OVERLAY),
-- TitleContainer.TitleText (GameFontNormal), Bg, and CloseButton ($parentCloseButton,
-- UIPanelCloseButtonDefaultAnchors: 24x24 at TOPRIGHT 1, 0, SharedUIPanelTemplates.lua:
-- 137-143; Forever's Camelot override: 28x28 at 0, 3, Camelot/SharedUIPanelTemplates.lua:1-5).
-- Mixin methods (PortraitFrame.lua): GetTitleText, SetTitle (:5-15), GetPortrait,
-- SetPortraitToAsset (:34-49).
local function portraitBase(w, fake)
  w:SetSize(338, 424)
  w.NineSlice = fake.newFrame("Frame", nil, w)
  w.Bg = w:CreateTexture(nil, "BACKGROUND")
  w.PortraitContainer = fake.newFrame("Frame", nil, w)
  w.PortraitContainer.portrait = w.PortraitContainer:CreateTexture(nil, "OVERLAY")
  -- TitleContainer 20 high from TOPLEFT 58, -1 to TOPRIGHT -24, -1; TitleText at its TOP -5,
  -- LEFT and RIGHT, no word wrap (SharedUIPanelTemplates.xml:600-616; TASK-020)
  w.TitleContainer = fake.newFrame("Frame", nil, w)
  w.TitleContainer:SetHeight(20)
  w.TitleContainer:SetPoint("TOPLEFT", 58, -1)
  w.TitleContainer:SetPoint("TOPRIGHT", -24, -1)
  local title = w.TitleContainer:CreateFontString(nil, "OVERLAY", "GameFontNormal")
  title:SetPoint("TOP", 0, -5)
  title:SetPoint("LEFT")
  title:SetPoint("RIGHT")
  title:SetWordWrap(false)
  w.TitleContainer.TitleText = title
  w.CloseButton = fake.newFrame("Button", w.name and (w.name .. "CloseButton"), w, "UIPanelCloseButton")
  w.CloseButton:SetSize(28, 28)
  w.CloseButton:SetPoint("TOPRIGHT", 0, 3)
  function w:GetTitleText() return self.TitleContainer.TitleText end
  function w:SetTitle(title) self:GetTitleText():SetText(title) end
  function w:GetPortrait() return self.PortraitContainer.portrait end
  function w:SetPortraitToAsset(texture) self:GetPortrait():SetTexture(texture) end
end

-- The part of ScrollBarMixin a MinimalScrollBar's owner drives (Blizzard_SharedXML/Shared/
-- Scroll/ScrollBar.lua and ScrollController.lua, Forever = live; the thumb, track, steppers
-- and interpolation are not modelled):
--   OnLoad: visible extent 0 (ScrollBar.lua:9-12); pan extent .1 and scrolling allowed
--     (ScrollController.lua:83-90); a callback registry with the OnScroll event (:1-7)
--   SetHideIfUnscrollable / SetHideTrackIfThumbExceedsTrack store the flag and Update (:209-217)
--   Update: only while hideIfUnscrollable is set, the bar is shown exactly while it has a
--     scrollable extent (:219-265, the last step)
--   HasScrollableExtent: the visible extent strictly between MathUtil.Epsilon (.000001) and
--     1 - Epsilon (:181-183; MathUtil.lua:4, 87-89)
--   Set/GetVisibleExtentPercentage (Saturate, then Update: :133-141), Set/GetPanExtentPercentage
--     (ScrollController.lua:144-150), GetScrollPercentage (:160-162), SetScrollPercentage
--     without interpolation (:162-179: Saturate, Update, then OnScroll(percentage))
--   ScrollStepInDirection(d): ScrollInDirection(pan extent, d) (:117-119), which adds pan x d to
--     the percentage while scrolling is allowed (ScrollController.lua:128-142)
-- Returns the registry's unchecked add (the template's own registrations are the client's).
local EPSILON = 0.000001
local function saturate(v) return math.max(0, math.min(1, v)) end
local function scrollBarMixin(bar, fake)
  bar.visibleExtentPercentage, bar.panExtentPercentage, bar.scrollPercentage, bar.allowScroll = 0, 0.1, 0, true
  local add = callbackRegistry(bar, fake, "ScrollBar")
  function bar:Update()
    if self.hideIfUnscrollable then self:SetShown(self:HasScrollableExtent()) end
  end
  function bar:SetHideIfUnscrollable(hide)
    self.hideIfUnscrollable = hide
    self:Update()
  end
  function bar:SetHideTrackIfThumbExceedsTrack(hide)
    self.hideTrackIfThumbExceedsTrack = hide
    self:Update()
  end
  function bar:HasScrollableExtent()
    local p = self:GetVisibleExtentPercentage()
    return p > EPSILON and p < 1 - EPSILON
  end
  function bar:SetVisibleExtentPercentage(p)
    self.visibleExtentPercentage = saturate(p)
    self:Update()
  end
  function bar:GetVisibleExtentPercentage() return self.visibleExtentPercentage or 0 end
  function bar:SetPanExtentPercentage(p) self.panExtentPercentage = saturate(p) end
  function bar:GetPanExtentPercentage() return self.panExtentPercentage end
  function bar:GetScrollPercentage() return self.scrollPercentage or 0 end
  function bar:SetScrollPercentage(p)
    self.scrollPercentage = saturate(p)
    self:Update()
    self:TriggerEvent("OnScroll", self.scrollPercentage)
  end
  function bar:IsScrollAllowed() return self.allowScroll end
  function bar:ScrollInDirection(p, direction)
    if not self:IsScrollAllowed() then return end
    self:SetScrollPercentage(saturate(self:GetScrollPercentage() + p * direction))
  end
  function bar:ScrollStepInDirection(direction) self:ScrollInDirection(self:GetPanExtentPercentage(), direction) end
  return add
end

ui.LINE_HEIGHT = 14 -- DESIGN.md Body: GameFontHighlight on a 14-unit line

-- PanelTemplates_TabResize (Mainline/SharedUIPanelTemplates.lua:477-512, Forever = live): the text's width
-- reset, the tab its text width + 20 + padding, held between minWidth (else both sides' widths) and maxWidth;
-- an absoluteSize wins (never under the sides).
function ui.tabResize(tab, padding, absoluteSize, minWidth, maxWidth)
  tab.Text:SetWidth(0)
  local textWidth = tab.Text:GetStringWidth()
  local width = textWidth + 20 + (padding or 0)
  local sides = tab.Left:GetWidth() + tab.Right:GetWidth()
  minWidth = minWidth or sides
  if absoluteSize then
    width = absoluteSize < sides and sides or absoluteSize
    textWidth = width - 20 - (padding or 0)
  elseif maxWidth and width > maxWidth then
    width = maxWidth
    textWidth = width - 20 - (padding or 0)
  elseif minWidth and width < minWidth then
    width = minWidth
    textWidth = width - 20 - (padding or 0)
  end
  tab.Text:SetWidth(textWidth)
  tab:SetWidth(width)
end

ui.TEMPLATES = {
  -- SecureUIPanelTemplates.xml:39-85 (UIPanelButtonNoTooltipTemplate: 40x22,
  -- fitTextCanWidthDecrease, fitTextWidthPadding 40, mixin UIButtonFitToTextBehaviorMixin,
  -- ButtonText parentKey Text with NormalFont GameFontNormal: :81-82),
  -- SharedUIPanelTemplates.xml:315-320 (UIPanelButtonTemplate);
  -- FitToText and SetTextToFit: SecureUIPanelTemplates.lua:81-92.
  UIPanelButtonTemplate = function(w)
    w:SetSize(40, 22)
    w.Text = w:CreateFontString(nil, "ARTWORK", "GameFontNormal")
    w.Text:SetPoint("CENTER") -- a ButtonText without anchors is centred (C side)
    w:SetFontString(w.Text)
    w.fitTextCanWidthDecrease, w.fitTextWidthPadding = true, 40
    -- NormalFont GameFontNormal, DisabledFont GameFontDisable (SecureUIPanelTemplates.xml:81-84)
    w.normalFontObject, w.disabledFontObject = "GameFontNormal", "GameFontDisable"
    function w:FitToText()
      local minWidth = self.fitTextCanWidthDecrease and 0 or self:GetWidth()
      self:SetWidth(math.max(minWidth, self:GetTextWidth() + (self.fitTextWidthPadding or 0)))
    end
    function w:SetTextToFit(text)
      self:SetText(text)
      self:FitToText()
    end
  end,
  -- SharedUIPanelTemplates.xml:134-152 (24x24). Its OnClick, UIPanelCloseButton_OnClick
  -- (SharedUIPanelTemplates.lua:152-165), calls HideUIPanel(parent), which refuses while
  -- InCombatLockdown() and not issecure() (UIParentPanelManager.lua:854-862, 920-922). The
  -- fake treats an addon frame's close as insecure (fake.hideUIPanel): whether the
  -- template's own handler runs secure for an addon's frame is C-side (in-game checklist).
  UIPanelCloseButton = function(w, fake)
    w:SetSize(24, 24)
    w.scripts.OnClick = function(self) fake.hideUIPanel(self:GetParent()) end
  end,
  -- Blizzard_SharedXML/Shared/Button/CheckButtonTemplates.xml:42-64 (Forever = live): 32x32,
  -- the UICheckButtonArtTemplate textures, no script of its own (the client flips the
  -- checked state before OnClick); .Text is "$parentText" (GameFontNormalSmall, LEFT on the
  -- button's RIGHT at -2, 0), and its OnLoad UICheckButtonFontString_SetParentKeyAlias
  -- (Mainline/SharedUIPanelTemplates.lua:1088-1091) also makes it .text.
  UICheckButtonTemplate = function(w)
    w:SetSize(32, 32)
    w.Text = w:CreateFontString(w.name and (w.name .. "Text"), "ARTWORK", "GameFontNormalSmall")
    w.Text:SetPoint("LEFT", w, "RIGHT", -2, 0)
    w.text = w.Text
  end,
  PortraitFrameTemplate = function(w, fake) portraitBase(w, fake) end,
  -- SharedUIPanelTemplates.xml:389-401: a tiled Bg and a NineSlice edge.
  InsetFrameTemplate = function(w, fake)
    w.Bg = w:CreateTexture(nil, "BACKGROUND")
    w.NineSlice = fake.newFrame("Frame", nil, w)
  end,
  -- Blizzard_SharedXML/Shared/Scroll/MinimalScrollBar.xml:15-16 (an EventFrame, 8x560, inheriting
  -- VerticalScrollBarTemplate, so ScrollBarMixin: scrollBarMixin above).
  MinimalScrollBar = function(w, fake)
    w:SetSize(8, 560)
    w.addCallback = scrollBarMixin(w, fake)
  end,
  -- SecureUIPanelTemplates.xml:24-36 and ScrollFrame_OnLoad (SecureUIPanelTemplates.lua:1-33),
  -- Forever = live: a ScrollFrame whose OnLoad makes .ScrollBar, an EventFrame of
  -- SCROLL_FRAME_SCROLL_BAR_TEMPLATE "MinimalScrollBar" placed from the frame's TOPRIGHT +6, +2
  -- to its BOTTOMRIGHT +6, +5 (SCROLL_FRAME_SCROLL_BAR_OFFSET_LEFT/TOP/BOTTOM, Mainline/
  -- ScrollDefine.lua:1-4: outside the frame, right of it), hide-if-unscrollable as the frame's
  -- scrollBarHideIfUnscrollable key says (nil from CreateFrame: OnLoad runs before an addon can
  -- set a key), shown, then ScrollUtil.InitScrollFrameWithScrollBar (Shared/Scroll/
  -- ScrollUtil.lua:215-272):
  --   OnVerticalScroll(offset): the bar to offset / range (0 without a range)
  --   pan extent 30; OnScrollRangeChanged(_, _, yrange): the same, then the bar's visible extent
  --     height / (yrange + height) and its pan extent Saturate(30 / range) (0 without a range)
  --   OnMouseWheel(value): the bar steps by -value
  --   the bar's OnScroll(percentage): the vertical scroll becomes percentage x range
  -- height is the frame's drawn height (frameSize: the client's GetHeight of an anchored frame).
  ScrollFrameTemplate = function(w, fake)
    local bar = fake.newFrame("EventFrame", nil, w, "MinimalScrollBar")
    w.ScrollBar = bar
    bar:SetHideIfUnscrollable(w.scrollBarHideIfUnscrollable)
    bar:SetHideTrackIfThumbExceedsTrack(w.scrollBarHideTrackIfThumbExceedsTrack)
    bar:SetPoint("TOPLEFT", w, "TOPRIGHT", 6, 2)
    bar:SetPoint("BOTTOMLEFT", w, "BOTTOMRIGHT", 6, 5)
    bar:Show()
    local function onVerticalScroll(sf, offset)
      local range = sf:GetVerticalScrollRange()
      bar:SetScrollPercentage(range > 0 and offset / range or 0)
    end
    w.scripts.OnVerticalScroll = onVerticalScroll
    w.panExtent = 30
    w.scripts.OnScrollRangeChanged = function(sf, _, yrange)
      onVerticalScroll(sf, sf:GetVerticalScroll())
      local _, height = frameSize(sf)
      bar:SetVisibleExtentPercentage(height > 0 and height / (yrange + height) or 0)
      local range = sf:GetVerticalScrollRange()
      bar:SetPanExtentPercentage(range > 0 and saturate(w.panExtent / range) or 0)
    end
    w.scripts.OnMouseWheel = function(_, value) bar:ScrollStepInDirection(-value) end
    bar.addCallback("OnScroll", function(_, p) w:SetVerticalScroll(p * w:GetVerticalScrollRange()) end, w)
    bar:Update()
  end,
  -- Shared/Button/CheckButtonTemplates.xml:4-24 (Forever = live): 16x16; $parentText as .text
  -- (lower case only), GameFontNormalSmall, LEFT on the button's RIGHT +5, 0; the
  -- Interface\Buttons\UI-RadioButton normal, highlight (ADD) and checked textures; no script of
  -- its own (the client flips the checked state before OnClick, as for any CheckButton).
  UIRadioButtonTemplate = function(w)
    w:SetSize(16, 16)
    w.text = w:CreateFontString(w.name and (w.name .. "Text"), "BACKGROUND", "GameFontNormalSmall")
    w.text:SetPoint("LEFT", w, "RIGHT", 5, 0)
    w:SetNormalTexture("Interface\\Buttons\\UI-RadioButton")
    w:SetHighlightTexture("Interface\\Buttons\\UI-RadioButton", "ADD")
    w.checkedTexture = "Interface\\Buttons\\UI-RadioButton"
  end,
  -- Shared/InputBox/InputBoxTemplates.xml:4-11, 42-70 and InputBoxTemplates.lua:1-19 (Forever =
  -- live): InputBoxScriptTemplate (enableMouse) + InputBoxVisualTemplate. The template's own
  -- scripts (SetScript replaces one, HookScript keeps it):
  --   OnTabPressed EditBox_OnTabPressed: the box's previousEditBox takes the focus when
  --     IsShiftKeyDown() and it has one, else its nextEditBox does
  --   OnEscapePressed EditBox_ClearFocus
  --   OnEditFocusGained EditBox_HighlightText (HighlightText()) and OnEditFocusLost
  --     EditBox_ClearHighlight (HighlightText(0, 0)): the stock focus highlight
  -- The textures Left (atlas common-search-border-left, 8x20 at LEFT -5, 0: it reaches 5 left of
  -- the box), Right (8x20 at RIGHT) and Middle (20 high, between them); text in ChatFontNormal.
  -- No autoFocus key: the EditBox default (true) holds.
  InputBoxTemplate = function(w, fake)
    w:EnableMouse(true)
    w.Left = w:CreateTexture(nil, "BACKGROUND")
    w.Left:SetAtlas("common-search-border-left", false)
    w.Left:SetSize(8, 20)
    w.Left:SetPoint("LEFT", -5, 0)
    w.Right = w:CreateTexture(nil, "BACKGROUND")
    w.Right:SetAtlas("common-search-border-right", false)
    w.Right:SetSize(8, 20)
    w.Right:SetPoint("RIGHT", 0, 0)
    w.Middle = w:CreateTexture(nil, "BACKGROUND")
    w.Middle:SetAtlas("common-search-border-middle", false)
    w.Middle:SetSize(10, 20)
    w.Middle:SetPoint("LEFT", w.Left, "RIGHT")
    w.Middle:SetPoint("RIGHT", w.Right, "LEFT")
    w:SetFontObject("ChatFontNormal")
    w.scripts.OnTabPressed = function(self)
      if self.previousEditBox and fake.globals.IsShiftKeyDown() then
        self.previousEditBox:SetFocus()
      elseif self.nextEditBox then
        self.nextEditBox:SetFocus()
      end
    end
    w.scripts.OnEscapePressed = function(self) self:ClearFocus() end
    w.scripts.OnEditFocusGained = function(self) self:HighlightText() end
    w.scripts.OnEditFocusLost = function(self) self:HighlightText(0, 0) end
  end,
  -- Blizzard_SharedXML/Shared/Scroll/ScrollTemplates.xml:21-44 and ScrollTemplates.lua:1-260
  -- (ScrollingEditBoxMixin), with the EventEditBox of Shared/Frame/EventEditBox.{xml,lua}:
  --   .ScrollBox (WowScrollBox, all points) holding .EditBox (multiLine, autoFocus off,
  --   GameFontHighlight); GetEditBox, GetScrollBox, SetText (ApplyText), GetText,
  --   GetInputText, SetFocus, ClearFocus, HasFocus, Insert, HasScrollableExtent.
  --   The mixin is a callback registry: the edit box's OnTextChanged(userChanged),
  --   OnEnterPressed and OnEscapePressed trigger the same events, fn(owner, editBox, ...).
  --   OnLoad registers the template's own two first (useDefaultEnterHandling: Enter inserts
  --   "\n" when multi-line; useDefaultEscapeHandling: Escape clears the focus; :63-75).
  --   HasScrollableExtent: the text's lines (newlines only; the fake does not wrap) on
  --   ui.LINE_HEIGHT units pass the frame's height. The default text (placeholder) is not
  --   modelled: the addon does not use it.
  ScrollingEditBoxTemplate = function(w, fake)
    w.ScrollBox = fake.newFrame("Frame", nil, w)
    w.ScrollBox:SetAllPoints(w)
    local box = fake.newFrame("EditBox", nil, w.ScrollBox)
    w.ScrollBox.EditBox = box
    box:SetMultiLine(true)
    box:SetAutoFocus(false)
    box:SetFontObject("GameFontHighlight")
    local add = callbackRegistry(w, fake, "ScrollingEditBox")
    add("OnEnterPressed", function(_, editBox)
      if editBox:IsMultiLine() then w:Insert("\n") end
    end)
    add("OnEscapePressed", function() w:ClearFocus() end)
    box.scripts.OnTextChanged = function(self, userChanged) w:TriggerEvent("OnTextChanged", self, userChanged) end
    box.scripts.OnEnterPressed = function(self) w:TriggerEvent("OnEnterPressed", self) end
    box.scripts.OnEscapePressed = function(self) w:TriggerEvent("OnEscapePressed", self) end
    function w:GetScrollBox() return self.ScrollBox end
    function w:GetEditBox() return self.ScrollBox.EditBox end
    function w:SetText(text) self:GetEditBox():SetText(text) end
    function w:GetText() return self:GetEditBox():GetText() end
    function w:GetInputText() return self:GetEditBox():GetText() end
    function w:SetFocus() self:GetEditBox():SetFocus() end
    function w:ClearFocus() self:GetEditBox():ClearFocus() end
    function w:HasFocus() return self:GetEditBox():HasFocus() end
    function w:Insert(text) self:GetEditBox():Insert(text) end
    function w:HasScrollableExtent()
      local _, lines = (self:GetText() or ""):gsub("\n", "")
      return (lines + 1) * ui.LINE_HEIGHT > self:GetHeight()
    end
  end,
  -- SharedUIPanelTemplates.xml:711-720 (live :684-693): the portrait base plus $parentInset
  -- (InsetFrameTemplate) at TOPLEFT 4, -60 and BOTTOMRIGHT -6, 26.
  -- 1.5.0 (TASK-058): Mainline/SharedUIPanelTemplates.xml:932-1010 (Forever = live): a Button 10x32 in its
  -- parent's .Tabs (parentArray), motion scripts while disabled; the BACKGROUND textures LeftActive,
  -- RightActive, MiddleActive, Left, Right, Middle (atlas sizes: the fake gives each side 35 wide and 36
  -- high, unverified: in-game checklist) and their HIGHLIGHT copies; .Text (ButtonText, CENTER 0, 2),
  -- NormalFont GameFontNormalSmall, Highlight and Disabled GameFontHighlightSmall. Its mixin
  -- (SharedUIPanelTemplates.lua:251-281): OnShow runs PanelTemplates_TabResize with the parent's
  -- tabPadding, minTabWidth and maxTabWidth; OnEnter shows the text in a tooltip only when it is truncated.
  PanelTabButtonTemplate = function(w, fake)
    w:SetSize(10, 32)
    w:SetMotionScriptsWhileDisabled(true)
    local parent = w:GetParent()
    parent.Tabs = parent.Tabs or {}
    parent.Tabs[#parent.Tabs + 1] = w
    for _, key in ipairs({ "LeftActive", "RightActive", "MiddleActive", "Left", "Right", "Middle",
      "LeftHighlight", "MiddleHighlight", "RightHighlight" }) do
      local t = w:CreateTexture(nil, key:find("Highlight") and "HIGHLIGHT" or "BACKGROUND")
      t:SetSize(key:find("Middle") and 1 or 35, 36)
      w[key] = t
    end
    w.LeftActive:SetPoint("TOPLEFT", -1, 0)
    w.RightActive:SetPoint("TOPRIGHT", 8, 0)
    w.Left:SetPoint("TOPLEFT", -3, 0)
    w.Right:SetPoint("TOPRIGHT", 7, 0)
    w.Text = w:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
    w.Text:SetPoint("CENTER", 0, 2)
    w:SetFontString(w.Text)
    w.normalFontObject, w.disabledFontObject = "GameFontNormalSmall", "GameFontHighlightSmall"
    w.scripts.OnShow = function(self)
      local pp = self:GetParent()
      ui.tabResize(self, pp.tabPadding, nil, pp.minTabWidth, pp.maxTabWidth)
    end
    w.scripts.OnEnter = function(self)
      local tip = fake.tooltip
      tip:Hide()
      if self.Text:IsTruncated() then
        tip:SetOwner(self, "ANCHOR_RIGHT")
        tip:SetText(self.Text:GetText())
        tip:Show()
      end
    end
    w.scripts.OnLeave = function() fake.tooltip:Hide() end
  end,
  ButtonFrameTemplate = function(w, fake)
    portraitBase(w, fake)
    w.Inset = fake.newFrame("Frame", w.name and (w.name .. "Inset"), w, "InsetFrameTemplate")
    w.Inset:SetPoint("TOPLEFT", 4, -60)
    w.Inset:SetPoint("BOTTOMRIGHT", -6, 26)
  end,
  -- Shared/InputBox/InputBoxTemplates.xml:180-257 (live :177-254) and .lua:131-235: an EditBox,
  -- autoFocus off, GameFontHighlightSmall, with .Instructions (GameFontDisableSmall, TOPLEFT 16, 0
  -- to BOTTOMRIGHT -20, 0, colour .35), .searchIcon ($parentSearchIcon, 10x10) and .clearButton
  -- ($parentClearButton, 17x17, hidden; OnClick empties the box and clears the focus). OnLoad sets
  -- the Instructions to SEARCH. The template's own scripts (SetScript replaces them, HookScript
  -- keeps them): OnTextChanged shows the clear button unless the box is empty and unfocused and
  -- the Instructions only while the text is ""; Escape and Enter clear the focus; focus gained
  -- shows the clear button, focus lost hides it when empty (SetFocus/ClearFocus run them).
  SearchBoxTemplate = function(w, fake)
    w:SetAutoFocus(false)
    w:SetFontObject("GameFontHighlightSmall")
    w.Instructions = w:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
    w.Instructions:SetPoint("TOPLEFT", 16, 0)
    w.Instructions:SetPoint("BOTTOMRIGHT", -20, 0)
    w.Instructions:SetTextColor(0.35, 0.35, 0.35)
    w.searchIcon = w:CreateTexture(w.name and (w.name .. "SearchIcon"), "OVERLAY")
    w.searchIcon:SetSize(10, 10)
    w.clearButton = fake.newFrame("Button", w.name and (w.name .. "ClearButton"), w)
    w.clearButton:SetSize(17, 17)
    w.clearButton.shown = false
    w.clearButton.scripts.OnClick = function(self)
      local box = self:GetParent()
      box:SetText("")
      box:ClearFocus()
    end
    w.scripts.OnTextChanged = function(self)
      local empty = (self:GetText() or "") == ""
      self.clearButton:SetShown(self:HasFocus() or not empty)
      self.Instructions:SetShown(empty)
    end
    w.scripts.OnEscapePressed = function(self) self:ClearFocus() end
    w.scripts.OnEnterPressed = function(self) self:ClearFocus() end
    w.scripts.OnEditFocusGained = function(self) self.clearButton:Show() end
    w.scripts.OnEditFocusLost = function(self)
      if (self:GetText() or "") == "" then self.clearButton:Hide() end
    end
    w.Instructions:SetText(fake.globals.SEARCH)
  end,
}

ui.TEMPLATES.WowScrollBoxList = scrollbox.TEMPLATE -- spec/helpers/scrollbox.lua

-- TASK-038: Blizzard_HelpPlate/Blizzard_HelpPlate.xml (Forever = Retail 12.1.5 = 12.1.7; loaded on
-- both through Blizzard_SharedXML.toc:3). GlowBoxArrowTemplate :105-124: 53 x 21; .Arrow (ARTWORK,
-- HelpPlateArrowDown :3-6: 53 x 21, its texture coordinates, pointing down) at TOPLEFT; .Glow
-- (BORDER, HelpPlateArrow-GlowDown :11-14: 65 x 28, ADD, alpha .5) at TOP.
ui.TEMPLATES.GlowBoxArrowTemplate = function(w)
  w:SetSize(53, 21)
  w.Arrow = w:CreateTexture(nil, "ARTWORK")
  w.Arrow:SetSize(53, 21)
  w.Arrow:SetTexCoord(0.78515625, 0.99218750, 0.54687500, 0.58789063)
  w.Arrow:SetPoint("TOPLEFT")
  w.Glow = w:CreateTexture(nil, "BORDER")
  w.Glow:SetSize(65, 28)
  w.Glow:SetTexCoord(0.40625000, 0.66015625, 0.77343750, 0.82812500)
  w.Glow:SetBlendMode("ADD")
  w.Glow:SetAlpha(0.5)
  w.Glow:SetPoint("TOP")
end
-- GlowBoxTemplate :126-233: no size of its own; .BG (BACKGROUND, TOPLEFT 1, -1 to BOTTOMRIGHT
-- -1, 1), eight Glow* edges (BACKGROUND -1, ADD) and eight Shadow* edges (BACKGROUND -2); no text
-- and no close button.
ui.TEMPLATES.GlowBoxTemplate = function(w)
  w.BG = w:CreateTexture(nil, "BACKGROUND")
  w.BG:SetPoint("TOPLEFT", 1, -1)
  w.BG:SetPoint("BOTTOMRIGHT", -1, 1)
  for _, part in ipairs({ "TopLeft", "TopRight", "BottomLeft", "BottomRight", "Top", "Bottom", "Left", "Right" }) do
    w["Glow" .. part] = w:CreateTexture(nil, "BACKGROUND", nil, -1)
    w["Glow" .. part]:SetBlendMode("ADD")
    w["Shadow" .. part] = w:CreateTexture(nil, "BACKGROUND", nil, -2)
  end
end
-- TooltipBackdropTemplate: SharedTooltipTemplates.xml:111-121 (layoutType TooltipDefaultLayout, a
-- NineSlice over the frame), mixin SharedTooltipTemplates.lua:226-257 (live), :232-263 (Forever):
-- SetBackdropColor and SetBackdropBorderColor colour the NineSlice's centre and border.
ui.TEMPLATES.TooltipBackdropTemplate = function(w, fake)
  w.layoutType = "TooltipDefaultLayout"
  w.NineSlice = fake.newFrame("Frame", nil, w)
  w.NineSlice:SetAllPoints(w)
  function w:SetBackdropColor(r, g, b, a) self.NineSlice.centerColor = { r, g, b, a } end
  function w:SetBackdropBorderColor(r, g, b, a) self.NineSlice.borderColor = { r, g, b, a } end
end
-- TASK-040: the DropdownButton intrinsic and WowStyle1DropdownTemplate (Gethe forever = live,
-- byte-identical Blizzard_Menu files).
-- DropdownButtonMixin (DropdownButton.lua; the intrinsic's own methods, so CreateFrame of a
-- DropdownButton gets them): RegisterMenu(root) keeps the description, adds a response callback
-- (-> SignalUpdate) and a changed callback, sets the root's minimum width to its own when none is
-- set, then OnMenuAssigned -> SignalUpdate (:178-204); SetupMenu(generator) (:237-249, the
-- generator through fake.requireWrapped) generates at once while shown; GenerateMenu (:255-264)
-- does nothing without a generator, else a new default root, Menu.PopulateDescription(generator,
-- self, root) and RegisterMenu; CreateDefaultRootMenuDescription (:266-269: fake.newMenuRoot);
-- GetMenuDescription (:220-222); IsMenuOpen (:275-277); CloseMenu (:133-141, then SignalUpdate);
-- SignalUpdate (:279-288) -> UpdateToMenuSelections(root, the selected elements, MenuUtil.GetSelections).
local function dropdownIntrinsic(w, fake)
  w.intrinsic = "DropdownButton"
  function w:GetMenuDescription() return self.menuDescription end
  function w:IsMenuOpen() return self.menu ~= nil end
  function w:CreateDefaultRootMenuDescription() return fake.newMenuRoot() end
  function w:UpdateToMenuSelections() end
  function w:SignalUpdate()
    local root, selections = self:GetMenuDescription(), {}
    if root then
      for _, e in root:EnumerateElementDescriptions() do
        if e:IsSelected() then selections[#selections + 1] = e end
      end
    end
    self:UpdateToMenuSelections(root, selections)
  end
  function w:RegisterMenu(root)
    assert(type(root) == "table")
    self.menuDescription = root
    root:AddMenuResponseCallback(function() self:SignalUpdate() end)
    root:AddMenuChangedCallback(function() self:SignalUpdate() end)
    if (root:GetMinimumWidth() or 0) == 0 then root:SetMinimumWidth(self:GetWidth()) end
    if self.menu then self.menu = root end
    self:SignalUpdate()
  end
  function w:SetupMenu(generator)
    assert(type(generator) == "function", "DropdownButtonMixin:SetupMenu(generator): argument is not a function.")
    fake.requireWrapped("DropdownButton:SetupMenu", generator)
    self.menuGenerator = generator
    if self:IsShown() then self:GenerateMenu() end
  end
  function w:GenerateMenu()
    if not self.menuGenerator then return end
    local root = self:CreateDefaultRootMenuDescription()
    fake.globals.Menu.PopulateDescription(self.menuGenerator, self, root)
    self:RegisterMenu(root)
  end
  function w:CloseMenu()
    if self.menu then self.menu.closed = true end
    self.menu = nil
    self:SignalUpdate()
  end
end

-- Mainline/MenuTemplates.xml:3-39 (WowStyle1DropdownTemplate, a DropdownButton, 120 x 25):
-- .Background (BACKGROUND, atlas common-dropdown-textholder, TOPLEFT -8, 7 / BOTTOMRIGHT 8, -9);
-- .Arrow (OVERLAY, atlas common-dropdown-a-button at its atlas size, RIGHT 1, -3: the fake gives it
-- 22 x 22, an assumption, the atlas size is C side); .Text (OVERLAY, GameFontHighlight, no word
-- wrap, justifyH LEFT, height 10, TOPRIGHT to the Arrow's LEFT and TOPLEFT 8, -8). The two anchors
-- both set the text's top; the client draws it from TOPLEFT's (8, -8: the text centred on the
-- art, as in game), and fake.rect takes an edge from the first anchor that sets it, so the fake
-- sets TOPLEFT first. The 10-high box is shorter than a GameFontHighlight line: Blizzard's own
-- sizing, which layout.inside leaves to the in-game checklist.
-- WowStyle1DropdownMixin = ButtonStateBehaviorMixin + DropdownSelectionTextMixin (MenuTemplates.lua:
-- 982-998): OnButtonStateChanged paints .Text HIGHLIGHT_FONT_COLOR while enabled, else
-- DISABLED_FONT_COLOR (DESIGN.md disabled-grey); ButtonStateBehavior calls it from OnLoad,
-- OnEnable and OnDisable (Blizzard_SharedXMLBase/ButtonStateBehavior.lua), which the fake models
-- as the template's own SetEnabled / Enable / Disable. DropdownSelectionTextMixin (:718-848):
-- SetText / GetText / UpdateText (.Text shows text or defaultText), SetDefaultText / GetDefaultText,
-- OverrideText (fixed text for good, :804-811), UpdateToMenuSelections: the selected, not ignored
-- elements' texts joined with LIST_DELIMITER (", "), else the default text (:813-848).
ui.TEMPLATES.WowStyle1DropdownTemplate = function(w)
  assert(w.kind == "DropdownButton", "WowStyle1DropdownTemplate is a DropdownButton (ValidateIsDropdownButtonIntrinsic)")
  w:SetSize(120, 25)
  w.Background = w:CreateTexture(nil, "BACKGROUND")
  w.Background:SetPoint("TOPLEFT", -8, 7)
  w.Background:SetPoint("BOTTOMRIGHT", 8, -9)
  w.Arrow = w:CreateTexture(nil, "OVERLAY")
  w.Arrow:SetSize(22, 22)
  w.Arrow:SetPoint("RIGHT", w, "RIGHT", 1, -3)
  w.Text = w:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
  w.Text:SetWordWrap(false)
  w.Text:SetJustifyH("LEFT")
  w.Text:SetHeight(10)
  w.Text:SetPoint("TOPLEFT", 8, -8)
  w.Text:SetPoint("TOPRIGHT", w.Arrow, "LEFT")
  local setEnabled, enable, disable = w.SetEnabled, w.Enable, w.Disable
  function w:OnButtonStateChanged()
    if self:IsEnabled() then self.Text:SetTextColor(1, 1, 1) else self.Text:SetTextColor(127 / 255, 127 / 255, 127 / 255) end
  end
  function w:SetEnabled(v) setEnabled(self, v); self:OnButtonStateChanged() end
  function w:Enable() enable(self); self:OnButtonStateChanged() end
  function w:Disable() disable(self); self:OnButtonStateChanged() end
  function w:GetText() return self.text end
  function w:SetText(text) self.text = text; self:UpdateText() end
  function w:UpdateText() self.Text:SetText(self.text or self.defaultText) end
  function w:GetDefaultText() return self.defaultText end
  function w:SetDefaultText(text) self.defaultText = text; self:UpdateText() end
  function w:OverrideText(text)
    if not text then return end
    self.disableSelectionText = true
    self:SetText(text)
  end
  function w:UpdateToMenuSelections(_, selections)
    if self.disableSelectionText then return end
    local texts = {}
    for _, e in ipairs(selections or {}) do
      if not e:IsSelectionIgnored() then texts[#texts + 1] = e.text end
    end
    self:SetText(#texts > 0 and table.concat(texts, ", ") or self.defaultText)
  end
  w:OnButtonStateChanged()
end

-- TASK-038: UI.xsd:18-30 (FRAMESTRATA), the order frames are drawn in: the lowest first.
ui.STRATA = { "BACKGROUND", "LOW", "MEDIUM", "HIGH", "DIALOG", "FULLSCREEN", "FULLSCREEN_DIALOG", "TOOLTIP" }

local function isSecureTemplate(t)
  return t:match("^Secure%w*Template$") ~= nil or t:match("^SecureHandler") ~= nil
end

---------------------------------------------------------------------------
-- The fake client.
---------------------------------------------------------------------------
local function newClient(client)
  local fake = { widgets = {} }
  local env -- bound by ui.load
  local combat = false

  local function applyTemplates(w, template)
    for t in tostring(template):gmatch("[^,%s]+") do
      if isSecureTemplate(t) then
        error("CreateFrame: secure template '" .. t .. "' is forbidden (NFR-003)", 4)
      end
      local build = not fake.missingTemplates[t] and ui.TEMPLATES[t]
      if not build then error("CreateFrame: unknown template '" .. t .. "' (register it in ui.TEMPLATES)", 4) end
      build(w, fake)
    end
  end

  local function newWidget(kind, name, parent, template)
    local mt = assert(KIND_MT[kind], "the fake client has no widget type " .. tostring(kind))
    local w = setmetatable({
      kind = kind, name = name, parent = parent, template = template,
      shown = true, points = {}, scripts = {}, events = {}, calls = {},
      attributes = {}, _children = {}, _client = fake,
    }, mt)
    fake.widgets[#fake.widgets + 1] = w
    adopt(parent, w)
    if name and env then env[name] = w end
    if kind == "DropdownButton" then dropdownIntrinsic(w, fake) end
    if template then applyTemplates(w, template) end
    return w
  end

  fake.newFrame = function(kind, name, parent, template)
    return newWidget(kind or "Frame", name, parent, template)
  end
  local function createFrame(kind, name, parent, template)
    local canonical = type(kind) == "string" and FRAME_TYPES[kind:lower()]
    if not canonical then error("CreateFrame: Unknown frame type '" .. tostring(kind) .. "'", 2) end
    return newWidget(canonical, name, parent, template)
  end

  function fake.named(name)
    for _, w in ipairs(fake.widgets) do
      if w.name == name then return w end
    end
    return nil
  end
  function fake.find(pred)
    for _, w in ipairs(fake.widgets) do
      if pred(w) then return w end
    end
    return nil
  end
  function fake.findAll(pred)
    local out = {}
    for _, w in ipairs(fake.widgets) do
      if pred(w) then out[#out + 1] = w end
    end
    return out
  end
  function fake.visible(w)
    return w ~= nil and w:IsVisible()
  end
  function fake.text(s)
    local first
    for _, w in ipairs(fake.widgets) do
      if w.text == s then
        if w:IsVisible() then return w end
        first = first or w
      end
    end
    return first
  end
  -- 1.4.0 (TASK-057): the player's input is a hardware event: a click, Enter, typing, Esc and a
  -- popup's button (spec/helpers/apis.lua). fake.hardware is true only while one dispatches
  -- (nesting-safe); a restricted API (C_FriendList.SendWho: FriendListDocumentation.lua:330-342
  -- HasRestrictions) runs only then, else its name goes to fake.forbidden and it does nothing (C
  -- side: ADDON_ACTION_FORBIDDEN). A C_Timer callback or an event is no hardware event.
  fake.hardware, fake.forbidden = false, {}
  local hardwareDepth = 0
  local function hardwareDone(ok, ...)
    hardwareDepth = hardwareDepth - 1
    fake.hardware = hardwareDepth > 0
    if not ok then error((...), 0) end
    return ...
  end
  function fake.withHardware(fn, ...)
    hardwareDepth = hardwareDepth + 1
    fake.hardware = true
    return hardwareDone(pcall(fn, ...))
  end
  local click
  function fake.click(w, button) return fake.withHardware(click, w, button) end
  click = function(w, button)
    if w.enabled == false or not w:IsVisible() then return end
    -- a click in an edit box puts the caret there: it takes the keyboard focus (C side; a
    -- disabled box takes no click: EditBox:Disable, in-game checklist ST-09)
    if w.kind == "EditBox" then return w:SetFocus() end
    button = button or "LeftButton"
    if w.kind == "CheckButton" then w.checked = not w.checked end
    run(w, "PreClick", button, false)
    run(w, "OnClick", button, false)
    run(w, "PostClick", button, false)
  end
  -- The mouse wheel over w: its OnMouseWheel(w, delta) while w is visible (a frame with that
  -- script takes the wheel: C side, in-game checklist ST-12).
  function fake.wheel(w, delta)
    if w:IsVisible() and w:IsMouseWheelEnabled() then run(w, "OnMouseWheel", delta) end
  end
  local shiftDown = false
  function fake.shift(down) shiftDown = down and true or false end
  function fake.highlighted(box)
    local h = box.highlightRange
    return h ~= nil and h[1] ~= h[2]
  end
  fake.isShiftKeyDown = function() return shiftDown end
  function fake.enter(w)
    w.mouseOver = true
    run(w, "OnEnter", false)
  end
  function fake.leave(w)
    w.mouseOver = nil
    run(w, "OnLeave", false)
  end
  -- The cursor moves onto w (nil: off every frame). IsMouseOver tests the frame's rect, so the
  -- cursor is over w and each of its parents; only the frame under it has the mouse focus: the
  -- last one gets OnLeave (after the rects are updated), then w OnEnter. A disabled button gets
  -- no OnEnter / OnLeave unless SetMotionScriptsWhileDisabled(true) (SimpleButtonAPIDocumentation
  -- .lua:403-411; the rule itself is C side: warcraft.wiki.gg).
  local function motion(w)
    return w.enabled ~= false or w.motionWhileDisabled == true or not ui.API[w.kind].SetMotionScriptsWhileDisabled
  end
  function fake.hover(w, above)
    fake.mouseAbove = above
    for _, x in ipairs(fake.widgets) do x.mouseOver = nil end
    local p = w
    while p do p.mouseOver = true; p = p.parent end
    local last = fake.mouseFocus
    fake.mouseFocus = w
    if last and last ~= w and motion(last) then run(last, "OnLeave", false) end
    if w and last ~= w and motion(w) then run(w, "OnEnter", false) end
  end
  -- Enter in an edit box: its OnEnterPressed (a multi-line box inserts nothing by
  -- itself: the script decides, as ScrollingEditBoxTemplate's default handler does).
  function fake.pressEnter(box) return fake.withHardware(run, box, "OnEnterPressed") end
  -- Typing changes the text without SetText and reports user input.
  local function typeText(box, s)
    box.text = ui.capLetters(s, box.maxLetters)
    run(box, "OnTextChanged", true)
  end
  function fake.type(box, s) return fake.withHardware(typeText, box, s) end
  local function dispatch(event, ...)
    local targets = {}
    for _, w in ipairs(fake.widgets) do
      if w.events and w.events[event] then targets[#targets + 1] = w end
    end
    for _, w in ipairs(targets) do run(w, "OnEvent", event, ...) end
  end

  local function isEnumValue(enum, v)
    for _, x in pairs(enum) do
      if x == v then return true end
    end
    return false
  end

  -- ADDON_RESTRICTION_STATE_CHANGED carries (type, state) (RestrictedActions-
  -- Documentation.lua:102-106), and every restriction query reads false while it is
  -- dispatched (:58).
  local RESTRICTION_EVENT = "ADDON_RESTRICTION_STATE_CHANGED"
  function fake.fire(event, ...)
    if event == "PLAYER_LOGIN" then fake.loggedIn = true end
    if event ~= RESTRICTION_EVENT then return dispatch(event, ...) end
    local kind, state = ...
    local enum = fake.globals.Enum
    if not isEnumValue(enum.AddOnRestrictionType, kind) or not isEnumValue(enum.AddOnRestrictionState, state) then
      error(("fake.fire: %s needs a restriction type and state, got %s, %s"):format(
        RESTRICTION_EVENT, tostring(kind), tostring(state)), 2)
    end
    fake.inRestrictionDispatch = true
    local ok, err = pcall(dispatch, event, ...)
    fake.inRestrictionDispatch = false
    if not ok then error(err, 0) end
  end

  -- A restriction turns on or off in the client's order: the event fires before it
  -- becomes active (state Activating) and after it is deactivated (state Inactive)
  -- (RestrictedActionsDocumentation.lua:101).
  function fake.changeRestriction(kind, active)
    local State = fake.globals.Enum.AddOnRestrictionState
    if active then
      fake.fire(RESTRICTION_EVENT, kind, State.Activating)
      fake.restrictions[kind] = true
    else
      fake.restrictions[kind] = false
      fake.fire(RESTRICTION_EVENT, kind, State.Inactive)
    end
  end
  function fake.combat(v) combat = v and true or false end
  -- TASK-038: combat starts and ends as the client sends it: PLAYER_REGEN_DISABLED fires while
  -- InCombatLockdown() still reads false, PLAYER_REGEN_ENABLED once it reads false again
  -- (UnitDocumentation.lua:3759-3769 names them; the order is C side: warcraft.wiki.gg
  -- InCombatLockdown, in-game checklist).
  function fake.enterCombat()
    fake.fire("PLAYER_REGEN_DISABLED")
    combat = true
  end
  function fake.leaveCombat()
    combat = false
    fake.fire("PLAYER_REGEN_ENABLED")
  end

  -- securecallfunction: fn's results, or nothing when it throws (the error goes to the
  -- error handler, as for any script the client runs).
  local function finish(ok, ...)
    if ok then return ... end
    fake.reportError((...))
  end
  function fake.securecall(fn, ...) return finish(pcall(fn, ...)) end

  -- HideUIPanel for an addon's frame: refused in combat (fake.blocked counts the
  -- "Interface action blocked" messages), else frame:Hide()
  -- (UIParentPanelManager.lua:854-862, 905-930).
  fake.blocked = 0
  function fake.hideUIPanel(frame)
    if not frame or not frame:IsShown() then return end
    if combat then fake.blocked = fake.blocked + 1; return end
    frame:Hide()
  end

  -- The player drags w by dx, dy: OnDragStart, the mouse moves (a frame that StartMoving
  -- put on the move follows it), OnDragStop. The frame's first point changes only when
  -- StopMovingOrSizing commits the move, as Blizzard's own handlers read the anchors after
  -- it (ClickToDragMixin, Blizzard_SharedXML/Mainline/SharedUIPanelTemplates.lua:1523-1535);
  -- a handler that reads GetPoint(1) before the stop sees the old position.
  function fake.drag(w, dx, dy)
    run(w, "OnDragStart", "LeftButton")
    if w.moving then w.moveBy = { dx, dy } end
    run(w, "OnDragStop")
  end

  -- The Escape key. A focused, visible edit box takes it first (OnEscapePressed; C-side
  -- keyboard focus, in-game checklist ST-10). Else the TOGGLEGAMEMENU binding's handlers run by
  -- priority (Blizzard_GameMenuEsc.lua:6-61, 99-113): the shown StaticPopups first
  -- (Dialog = 1, StaticPopup_EscapePressed, GameDialog.lua:3), then CloseAllWindows
  -- (AddOnPost = 9), whose CloseSpecialWindows hides every shown frame named in
  -- UISpecialFrames (UIParentPanelManager.lua:1106-1116, 1134-1171). Returns what took it:
  -- "editbox", "dialog", "window" or "menu" (the game menu would open).
  local escape
  function fake.escape() return fake.withHardware(escape) end
  escape = function()
    local box = fake.find(function(w) return w.kind == "EditBox" and w.focused and w:IsVisible() end)
    if box then
      run(box, "OnEscapePressed")
      return "editbox"
    end
    -- TASK-038: else a shown frame that takes the keyboard gets the key (OnKeyDown) and the
    -- binding never runs (C side: warcraft.wiki.gg Frame:EnableKeyboard)
    local keys = fake.find(function(w) return w.keyboard == true and w:IsVisible() end)
    if keys then
      run(keys, "OnKeyDown", "ESCAPE")
      return "keyboard"
    end
    if fake.escapePopups() then return "dialog" end
    -- SettingsPanel_EscapePressed closes the shown Settings panel (live Blizzard_Settings_Shared/
    -- Blizzard_SettingsPanel.lua:40-46; its place in the Escape handlers is C side, in-game
    -- checklist ST-10: after the popups here)
    if fake.settings.panel:IsShown() then
      fake.settings.close()
      return "settings"
    end
    local closed = false
    for _, name in pairs(fake.globals.UISpecialFrames) do
      local f = env[name]
      if f and f:IsShown() then
        f:Hide()
        closed = true
      end
    end
    return closed and "window" or "menu"
  end

  -- TASK-020: where a region is drawn (plan D2). fake.rect(w) -> left, bottom, right, top in
  -- UIParent units (y up, 1024 x 768 at UI scale 1). Each point puts w's point at its relative
  -- region's relativePoint plus the offset. Per axis an edge beats a centre: two edges give the
  -- size, one edge a position (the size from SetSize, or a FontString's text), a centre counts
  -- only when no edge is set. A FontString without a width (SetWidth or two edges) is as wide as
  -- its widest unwrapped line; without a height, as tall as its drawn lines at the width it has.
  -- Raises for a region without points (the client draws none).
  local FRACTION = { TOPLEFT = { 0, 1 }, TOP = { 0.5, 1 }, TOPRIGHT = { 1, 1 }, LEFT = { 0, 0.5 },
    CENTER = { 0.5, 0.5 }, RIGHT = { 1, 0.5 }, BOTTOMLEFT = { 0, 0 }, BOTTOM = { 0.5, 0 }, BOTTOMRIGHT = { 1, 0 } }
  local rectOf
  local function axis(w, which, size, cache, depth)
    local lo, hi, mid
    for _, p in ipairs(w.points) do
      local f, rf = FRACTION[p[1]], FRACTION[p[3]]
      local l, b, r, t = rectOf(p[2] or w.parent, cache, depth + 1)
      local a, z, off = l, r, p[4]
      if which == 2 then a, z, off = b, t, p[5] end
      local at = a + rf[which] * (z - a) + off
      -- an edge beats a centre: Blizzard's TOPLEFT + RIGHT texts keep their top
      -- (FriendRequestsListTemplates.xml:166-182, GameTooltip.xml:54-60)
      if f[which] == 0 then lo = lo or at elseif f[which] == 1 then hi = hi or at else mid = mid or at end
    end
    if lo and hi then return lo, hi - lo, true end
    if not (lo or hi or mid) then error("fake.rect: " .. tostring(w.name or w.kind) .. " has no points", 0) end
    local len = size()
    if lo then return lo, len, false end
    if hi then return hi - len, len, false end
    return mid - len / 2, len, false
  end
  rectOf = function(w, cache, depth)
    if w == fake.globals.UIParent then return 0, 0, fake.screenUnits() end
    if depth > 64 then error("fake.rect: anchor loop", 0) end
    local hit = cache[w]
    if hit then return hit[1], hit[2], hit[3], hit[4] end
    -- a scroll child: from its scroll frame's top-left, moved up by the vertical scroll and
    -- left by the horizontal one, at its own size (W:SetScrollChild)
    local sf = w.scrollParent
    if sf then
      local l, _, _, t = rectOf(sf, cache, depth + 1)
      local x, y = l - (sf.horizontalScroll or 0), t + (sf.verticalScroll or 0)
      local width, height = w.width or 0, w.height or 0
      cache[w] = { x, y - height, x + width, y }
      return x, y - height, x + width, y
    end
    local isText = w.kind == "FontString"
    local left, width, anchored = axis(w, 1, function()
      if (w.width or 0) > 0 or not isText then return w.width or 0 end
      return w:GetStringWidth()
    end, cache, depth)
    local wrapAt = (isText and ((w.width or 0) > 0 or anchored)) and width or nil
    local bottom, height = axis(w, 2, function()
      if (w.height or 0) > 0 or not isText then return w.height or 0 end
      return shownLines(w, wrapAt).height
    end, cache, depth)
    cache[w] = { left, bottom, left + width, bottom + height }
    return left, bottom, left + width, bottom + height
  end
  function fake.rect(w, cache) return rectOf(w, cache or {}, 0) end
  -- The drawn layout of a FontString: { lines, truncated, height, lineHeight, widths } at
  -- width (default: the width its rect gets).
  function fake.textLayout(fs, width)
    if width == nil and #fs.points > 0 then
      local l, _, r = fake.rect(fs)
      width = r - l
    end
    return shownLines(fs, width)
  end

  -- Globals.
  local g = {}
  g.UIParent = newWidget("Frame", "UIParent")
  g.UIParent:SetSize(1024, 768)

  -- TASK-030: the display and the UI scale.
  -- GetPhysicalScreenSize() -> the display's width and height in pixels (ScreenDocumentation.lua:
  -- 19-27); 1024 x 768 until fake.setDisplay(w, h), which then fires DISPLAY_SIZE_CHANGED
  -- (VideoDocumentation.lua:135-139). fake.setUIScale(s) sets UIParent's scale (the client's UI
  -- scale), then fires UI_SCALE_CHANGED: Blizzard reads GetEffectiveScale in that event's handler
  -- and expects the new scale (ScaleToFitFrame.lua:3-12, :39; MarchingAnts.lua:8-22). UIParent
  -- covers the screen: 768 / scale units high, the display's aspect wide (fake.rect; 1024 x 768
  -- at the defaults, the size every layout spec assumes).
  fake.physical = { 1024, 768 }
  g.GetPhysicalScreenSize = function() return fake.physical[1], fake.physical[2] end
  function fake.screenUnits()
    local high = 768 / g.UIParent:GetScale()
    return fake.physical[1] / fake.physical[2] * high, high
  end
  local function fitUIParent() g.UIParent:SetSize(fake.screenUnits()) end
  function fake.setDisplay(w, h)
    fake.physical = { w, h }
    fitUIParent()
    fake.fire("DISPLAY_SIZE_CHANGED")
  end
  function fake.setUIScale(s)
    g.UIParent:SetScale(s)
    fitUIParent()
    fake.fire("UI_SCALE_CHANGED")
  end
  -- Round = math.round (Blizzard_SharedXMLBase/MathUtil.lua:14): the nearest integer, a half
  -- away from zero.
  g.Round = function(v)
    if v < 0 then return math.ceil(v - 0.5) end
    return math.floor(v + 0.5)
  end
  -- PixelUtil (Blizzard_SharedXML/PixelUtil.lua:3-27, Forever tree d9c22e32): the factor is 768
  -- over the physical height; GetNearestPixelSize(size, layoutScale, minPixels) is 0 for a 0 size
  -- without minPixels (or minPixels 0), else Round(size * layoutScale / factor) pixels, at least
  -- minPixels (at most -minPixels for a negative size), turned back into units: pixels * factor /
  -- layoutScale. Both read GetPhysicalScreenSize and Round as globals, at each call.
  g.PixelUtil = {}
  function g.PixelUtil.GetPixelToUIUnitFactor()
    local _, high = env.GetPhysicalScreenSize()
    return 768.0 / high
  end
  function g.PixelUtil.GetNearestPixelSize(size, layoutScale, minPixels)
    if size == 0 and (not minPixels or minPixels == 0) then return 0 end
    local factor = env.PixelUtil.GetPixelToUIUnitFactor()
    local pixels = env.Round((size * layoutScale) / factor)
    if minPixels then
      if size < 0.0 then
        if pixels > -minPixels then pixels = -minPixels end
      elseif pixels < minPixels then
        pixels = minPixels
      end
    end
    return pixels * factor / layoutScale
  end
  fake.locale = "enUS"
  fake.userFontScale = 1
  g.UISpecialFrames = {}
  g.CreateFrame = createFrame
  g.InCombatLockdown = function() return combat end
  -- TASK-038: IsInInstance() -> inInstance, instanceType: "none", "party", "raid", "pvp",
  -- "arena" or "scenario". Blizzard reads select(2, IsInInstance()) against "pvp" and "arena"
  -- (Blizzard_FrameXMLUtil/PartyUtil.lua:100-101, Blizzard_Deprecated_ArenaUI.lua:39-40);
  -- fake.instanceType sets it.
  fake.instanceType = "none"
  g.IsInInstance = function() return fake.instanceType ~= "none", fake.instanceType end
  g.SEARCH = "Search" -- GlobalStrings (C side), enUS
  -- UNKNOWNOBJECT: what UnitName answers for a unit whose name the client has not got yet (a party
  -- member who just joined or whom a layer change reloaded); Blizzard's own raid frames skip it
  -- (Blizzard_RaidUI.lua:705-706). GlobalStrings, enUS; a fake unit with name = "Unknown" is one.
  g.UNKNOWNOBJECT = "Unknown"
  -- IsShiftKeyDown() -> down (InputDocumentation.lua:236-243); fake.shift sets it
  g.IsShiftKeyDown = function() return fake.isShiftKeyDown() end
  -- ScrollUtil (Blizzard_SharedXML/Shared/Scroll/ScrollUtil.lua): the scroll bar is bound
  -- 1:1 to a scroll box (:100-111, :149-151, raising for a bar bound to another box);
  -- AddManagedScrollBarVisibilityBehavior (:350-354) is recorded in
  -- fake.managedScrollBars as { scrollBox, scrollBar, withBar, withoutBar }.
  fake.managedScrollBars = {}
  g.ScrollUtil = {
    RegisterScrollBoxWithScrollBar = function(scrollBox, scrollBar)
      if scrollBar.registeredScrollBox and scrollBar.registeredScrollBox ~= scrollBox then
        error("ScrollUtil.RegisterScrollBoxWithScrollBar expected a 1:1 pairing, but this ScrollBar is already registered with another ScrollBox.", 2)
      end
      scrollBar.registeredScrollBox = scrollBox
    end,
    AddManagedScrollBarVisibilityBehavior = function(scrollBox, scrollBar, withBar, withoutBar)
      local behavior = { scrollBox = scrollBox, scrollBar = scrollBar, withBar = withBar, withoutBar = withoutBar }
      fake.managedScrollBars[#fake.managedScrollBars + 1] = behavior
      return behavior
    end,
  }
  scrollbox.install(g, fake) -- ScrollBoxConstants, the list view, ScrollUtil.InitScrollBoxListWithScrollBar
  -- 1.5.0 (TASK-058): the tab helpers, ported from Mainline/SharedUIPanelTemplates.lua:441-650 (Forever; live
  -- :308-517, the same): a tab is frame.Tabs[i]; the selected one is disabled with its active textures shown
  -- and its text at CENTER 0, -3; the others enabled, their normal textures shown, text at CENTER 0, 2.
  g.PanelTemplates_TabResize = ui.tabResize
  g.PanelTemplates_GetSelectedTab = function(frame) return frame.selectedTab end
  local function selectTab(tab)
    tab.Left:Hide(); tab.Middle:Hide(); tab.Right:Hide()
    tab:Disable()
    tab:SetDisabledFontObject("GameFontHighlightSmall")
    tab.Text:SetPoint("CENTER", tab, "CENTER", tab.selectedTextX or 0, tab.selectedTextY or -3)
    tab.LeftActive:Show(); tab.MiddleActive:Show(); tab.RightActive:Show()
    if fake.tooltip:IsOwned(tab) then fake.tooltip:Hide() end
  end
  local function deselectTab(tab)
    tab.Left:Show(); tab.Middle:Show(); tab.Right:Show()
    tab:Enable()
    tab.Text:SetPoint("CENTER", tab, "CENTER", tab.deselectedTextX or 0, tab.deselectedTextY or 2)
    tab.LeftActive:Hide(); tab.MiddleActive:Hide(); tab.RightActive:Hide()
  end
  g.PanelTemplates_SelectTab, g.PanelTemplates_DeselectTab = selectTab, deselectTab
  g.PanelTemplates_UpdateTabs = function(frame)
    if not frame.selectedTab then return end
    for i = 1, frame.numTabs do
      local tab = frame.Tabs[i]
      if tab.isDisabled then
        tab:Disable()
      elseif i == frame.selectedTab then
        selectTab(tab)
      else
        deselectTab(tab)
      end
    end
  end
  g.PanelTemplates_SetTab = function(frame, id)
    frame.selectedTab = id
    g.PanelTemplates_UpdateTabs(frame)
  end
  g.PanelTemplates_SetNumTabs = function(frame, n)
    frame.numTabs = n
    for i = 2, n do frame.Tabs[i]:SetPoint("TOPLEFT", frame.Tabs[i - 1], "TOPRIGHT", 3, 0) end
  end
  -- Blizzard_SharedXMLBase/AnchorUtil.lua:58-60.
  g.CreateAnchor = function(point, relativeTo, relativePoint, x, y)
    return { point = point, relativeTo = relativeTo, relativePoint = relativePoint or point, x = x or 0, y = y or 0 }
  end
  g.CreateColor = function(r, g_, b, a)
    local c = { r = r, g = g_, b = b, a = a }
    function c:GetRGBA() return self.r, self.g, self.b, self.a end
    function c:GetRGB() return self.r, self.g, self.b end
    return c
  end

  local tip = newWidget("GameTooltip", "GameTooltip", g.UIParent)
  tip.shown = false
  tip.lines = {}
  -- SetOwner(owner, anchor, x, y) and the line calls as SharedTooltipTemplates.lua calls
  -- them (:166-200: AddLine(text, r, g, b, wrap, leftOffset), AddDoubleLine(left, right,
  -- lr, lg, lb, rr, rg, rb, wrap, leftOffset)). SetOwner starts a new tooltip: no lines and
  -- no minimum width. Blizzard sets a minimum width after SetOwner and never clears it
  -- (CharacterFrame.lua:364, FriendsListTemplates.lua:1112, GameTooltip.lua:544), so the
  -- client resets it per owner (C-side; in-game checklist).
  function tip:SetOwner(owner, anchor, x, y)
    self.owner, self.anchor, self.offset = owner, anchor, { x or 0, y or 0 }
    self.lines, self.link, self.unit, self.minWidth = {}, nil, nil, 0
    self.data = nil -- no primary tooltip data (GetUnit reads nothing)
  end
  function tip:GetOwner() return self.owner end
  function tip:IsOwned(o) return self.owner == o end
  function tip:ClearLines() self.lines = {} end
  function tip:NumLines() return #self.lines end
  -- SetText(text, r, g, b, alpha = 1, wrap = false) (FrameAPITooltipDocumentation.lua:120-133)
  function tip:SetText(t, r, g_, b, _, wrap) self.lines = { { t, r, g_, b, wrap = wrap } } end
  function tip:AddLine(t, r, g_, b, wrap, leftOffset)
    self.lines[#self.lines + 1] = { t, r, g_, b, wrap = wrap, leftOffset = leftOffset }
  end
  function tip:AddDoubleLine(l, rt, lr, lg, lb, rr, rg, rb, wrap, leftOffset)
    self.lines[#self.lines + 1] = { l, lr, lg, lb, right = rt, rr = rr, rg = rg, rb = rb, wrap = wrap,
      leftOffset = leftOffset }
  end
  -- FrameAPITooltipDocumentation.lua: SetMinimumWidth(width, force = false), GetMinimumWidth()
  -- -> width, forced.
  function tip:SetMinimumWidth(w, force) self.minWidth, self.minWidthForced = w, force == true end
  function tip:GetMinimumWidth() return self.minWidth or 0, self.minWidthForced == true end
  function tip:SetHyperlink(link) self.link = link end
  -- TASK-012: SetUnit is the data accessor for C_TooltipInfo.GetUnit (Blizzard_SharedXMLGame/
  -- Tooltip/TooltipDataHandler.lua:582), processed as InternalProcessInfo does (:241-300):
  -- no data hides the tooltip; else the lines are cleared, the unit's data becomes the
  -- primary data (type Unit, the unit's guid), Blizzard's lines are added (u.lines), the
  -- post-calls run (fake.processTooltip), then the tooltip shows.
  function tip:SetUnit(unit)
    self.unit = unit
    local u = fake.units[unit]
    if not u then
      self:Hide()
      return false
    end
    local Unit = env.Enum.TooltipDataType.Unit
    self.data = { type = Unit, guid = u.guid }
    self.lines = {}
    for _, text in ipairs(u.lines or {}) do self:AddLine(text) end
    fake.processTooltip(Unit, self, self.data)
    self:Show()
    return true
  end
  -- GetUnit is GameTooltipDataMixin's (Blizzard_GameTooltip/Mainline/GameTooltip.lua:1035;
  -- GameTooltip.xml:4), TooltipUtil.GetDisplayedUnit (Blizzard_SharedXMLGame/Tooltip/
  -- TooltipUtil.lua:34-42): for a unit tooltip, name, unit, guid from the primary data's
  -- guid, through the env's unit APIs. A plain GameTooltip widget (CreateFrame,
  -- ShoppingTooltipTemplate: GameTooltip.xml:109) has no GetUnit.
  function tip:GetUnit()
    local data = self.data
    if data and data.type == env.Enum.TooltipDataType.Unit then
      local guid = data.guid
      local unit = guid and env.UnitTokenFromGUID(guid)
      local name = unit and env.UnitName(unit)
      return name, unit, guid
    end
  end
  g.GameTooltip = tip
  fake.tooltip = tip

  -- TASK-027: hooksecurefunc([tbl,] name, hook) (C side; warcraft.wiki.gg API_hooksecurefunc):
  -- tbl[name] (a global without tbl) becomes a function that calls the original with every
  -- argument, then hook with the same arguments, and returns the original's results (hook's
  -- are dropped; an error in hook goes to the error handler). It raises for a target that is
  -- no function. The new global is the client's write (addon.assign), not the addon's.
  -- strict_safe checks hook. fake.hooks records each call: { tbl = tbl or nil, name, hook }.
  fake.hooks = {}
  g.hooksecurefunc = function(a, b, c)
    local tbl, name, hook = a, b, c
    if type(a) ~= "table" then tbl, name, hook = nil, a, b end
    local original
    if tbl then original = tbl[name] else original = env[name] end
    if type(original) ~= "function" then error("hooksecurefunc(): " .. tostring(name) .. " is not a function", 2) end
    if type(hook) ~= "function" then error("Usage: hooksecurefunc([table,] \"functionName\", hookfunc)", 2) end
    fake.requireWrapped("hooksecurefunc(" .. tostring(name) .. ")", hook)
    local function hooked(...)
      local results = packArgs(original(...))
      local ok, err = pcall(hook, ...)
      if not ok then fake.reportError(err) end
      return unpack(results, 1, results.n)
    end
    if tbl then tbl[name] = hooked else addon.assign(env, name, hooked) end
    fake.hooks[#fake.hooks + 1] = { tbl = tbl, name = name, hook = hook }
  end
  -- TASK-028: GetMouseFoci() -> the list of frames under the cursor, the topmost first, a new
  -- list each call (C side; warcraft.wiki.gg API_GetMouseFoci; InputDocumentation.lua:54 gives a
  -- table of ScriptRegion; Blizzard walks the whole list: LFGList.lua:2139-2148, 3464-3473, and
  -- Menu.lua:67 takes its first as "the top focus"). Here the frames fake.hover(w, above) was
  -- given, then w, the frame under the cursor; none when it is off every frame.
  g.GetMouseFoci = function()
    local out = {}
    for _, f in ipairs(fake.mouseAbove or {}) do out[#out + 1] = f end
    if fake.mouseFocus then out[#out + 1] = fake.mouseFocus end
    return out
  end

  -- TASK-038: C_XMLUtil.GetTemplateInfo(name) -> info, or nothing for a template the client does
  -- not define (XMLUtilDocumentation.lua:10-25, 41-55: MayReturnNothing); here the templates of
  -- ui.TEMPLATES less the ones ui.load's withoutTemplates removes.
  fake.missingTemplates = {}
  g.C_XMLUtil = {
    GetTemplateInfo = function(name)
      if type(name) ~= "string" then error("bad argument #1 to 'GetTemplateInfo'", 2) end
      if fake.missingTemplates[name] or not ui.TEMPLATES[name] then return end
      return { type = "Frame", width = 0, height = 0, keyValues = {}, sourceLocation = "fake" }
    end,
  }
  -- SetClampedTextureRotation(texture, degrees) (Blizzard_SharedXMLBase/TextureUtil.lua:60-110,
  -- Forever = live): 0, 90, 180 or 270, else it raises; the first call keeps the texture's
  -- coordinates and size; a repeat of the same rotation does nothing; 90 and 270 swap width
  -- and height and every rotation reorders the original eight coordinates.
  local ROTATED = { [0] = { 1, 2, 3, 4, 5, 6, 7, 8 }, [90] = { 3, 4, 7, 8, 1, 2, 5, 6 },
    [180] = { 7, 8, 5, 6, 3, 4, 1, 2 }, [270] = { 5, 6, 1, 2, 7, 8, 3, 4 } }
  g.SetClampedTextureRotation = function(t, degrees)
    if degrees ~= 0 and degrees ~= 90 and degrees ~= 180 and degrees ~= 270 then
      error("SetRotation: rotationDegrees must be 0, 90, 180, or 270", 2)
    end
    if not t.rotationDegrees then
      t.origTexCoords = { t:GetTexCoord() }
      t.origWidth, t.origHeight = t:GetWidth(), t:GetHeight()
    end
    if t.rotationDegrees == degrees then return end
    t.rotationDegrees = degrees
    if degrees == 0 or degrees == 180 then t:SetSize(t.origWidth, t.origHeight) else t:SetSize(t.origHeight, t.origWidth) end
    local c, order = t.origTexCoords, ROTATED[degrees]
    t:SetTexCoord(c[order[1]], c[order[2]], c[order[3]], c[order[4]], c[order[5]], c[order[6]], c[order[7]], c[order[8]])
  end
  -- TargetFrame (Blizzard_UnitFrame/Mainline/TargetFrame.xml:52-53 template: 232 x 100, LOW,
  -- frame level 500; the frame :549 Forever, :542 live), shown only while there is a target
  -- (TargetFrame.lua:130-136 Forever). Edit Mode places it (no anchor in the XML): here TOPLEFT
  -- 250, -4. A Button built by the client: no template here (SecureUnitButtonTemplate).
  g.TargetFrame = newWidget("Button", "TargetFrame", g.UIParent)
  g.TargetFrame:SetSize(232, 100)
  g.TargetFrame:SetPoint("TOPLEFT", 250, -4)
  g.TargetFrame:SetFrameStrata("LOW")
  g.TargetFrame:SetFrameLevel(500)
  g.TargetFrame.shown = false
  -- ChatFrame1 (Blizzard_ChatFrameBase/Mainline/FloatingChatFrame.xml:709-716 Forever, :698-705
  -- live: 430 x 120 at BOTTOMLEFT 32, 95; a ScrollingMessageFrame, a Frame here) and
  -- SELECTED_CHAT_FRAME (FloatingChatFrame.lua:355 Forever sets it to ChatFrame1; a chat tab's
  -- click changes it: :1726).
  g.ChatFrame1 = newWidget("ScrollingMessageFrame", "ChatFrame1", g.UIParent)
  g.ChatFrame1:SetSize(430, 120)
  g.ChatFrame1:SetPoint("BOTTOMLEFT", 32, 95)
  g.SELECTED_CHAT_FRAME = g.ChatFrame1
  -- 1.2.0 (TASK-051): DEFAULT_CHAT_FRAME is ChatFrame1 (FloatingChatFrame.lua sets it at load);
  -- ChatTypeInfo.SYSTEM once chat settings load: the default system yellow, its id an index
  -- (ChatTypeInfoColors.lua:8-13 fills r, g, b with 1 and id with GetChatTypeIndex; the settings
  -- colour it). fake.chat holds each AddMessage; fake.clickLink(link, text, button[, frame]) is a
  -- click on a link in a chat frame (ChatFrame1 unless given): OnHyperlinkClick (ChatFrame.lua:19-25)
  -- calls SetItemRef, which hands an addon: link to EventRegistry "SetItemRef" with (link, text,
  -- button, frame) (ItemRef.lua:6-12, ItemRefHandlersShared.lua:279-282) and returns true; other
  -- link types are not modelled here (false).
  g.DEFAULT_CHAT_FRAME = g.ChatFrame1
  g.ChatTypeInfo = { SYSTEM = { r = 1, g = 1, b = 0, id = 1 } }
  fake.chat = {}
  -- 1.5.0 (TASK-058): UIErrorsFrame, the messages at the top of the screen
  -- (Blizzard_UIErrorsFrame/Mainline/UIErrorsFrame.lua:159-172, live :178-191): AddExternalWarningMessage(text)
  -- in YELLOW_FONT_COLOR and AddExternalErrorMessage(text) in RED_FONT_COLOR, each kept in fake.uiErrors as
  -- { text, kind = "warning" | "error" }.
  g.UIErrorsFrame = newWidget("Frame", "UIErrorsFrame", g.UIParent)
  fake.uiErrors = {}
  function g.UIErrorsFrame.AddExternalWarningMessage(_, text)
    fake.uiErrors[#fake.uiErrors + 1] = { text = text, kind = "warning" }
  end
  function g.UIErrorsFrame.AddExternalErrorMessage(_, text)
    fake.uiErrors[#fake.uiErrors + 1] = { text = text, kind = "error" }
  end
  fake.clickLink = function(link, text, button, frame)
    if type(link) ~= "string" or link:match("^([^:]*)") ~= "addon" then return false end
    g.EventRegistry:TriggerEvent("SetItemRef", link, text, button, frame or g.ChatFrame1)
    return true
  end
  -- Minimap (Blizzard_Minimap/Mainline/Minimap.xml:56-60 on both clients: a Minimap widget, 198 x
  -- 198, in MinimapCluster at the screen's top right; a Frame here, its place a stand-in) and
  -- GetCursorPosition (the cursor in screen units, unscaled: fake.cursor = { x, y }, default 0, 0;
  -- 1.1.0's minimap button).
  g.Minimap = newWidget("Frame", "Minimap", g.UIParent)
  g.Minimap:SetSize(198, 198)
  g.Minimap:SetPoint("TOPRIGHT", -20, -30)
  fake.cursor = { 0, 0 }
  g.GetCursorPosition = function() return fake.cursor[1], fake.cursor[2] end
  -- AddonCompartmentFrame (1.1.1): Blizzard's list of addons, the small button with the count at
  -- the minimap's top right, under the calendar, on both clients (Blizzard_Minimap/Mainline/AddonCompartment.lua, the same file
  -- on Forever and live; the frame: Camelot/AddonCompartment.xml:3 on Forever, Mainline's on live).
  -- RegisterAddon(data) appends data to registeredAddons (:161-164); the menu lists them sorted
  -- by text (:20), each a button whose click the menu runs as data.func(nil, menuInputData, menu)
  -- (Blizzard_Menu/Menu.lua:885-893: CreateButton(text, func) gives the entry no data;
  -- menuInputData = { context = MenuInputContext.MouseButton, 2, buttonName }, MenuTemplates.lua:137)
  -- and whose OnEnter and OnLeave run data.funcOnEnter(frame, description) (Menu.lua:781-787).
  --   fake.compartment.pick(data, buttonName)  a click on the entry; a nil or CloseAll response
  --                                            then closes every open menu (fake.closeMenus)
  --   fake.compartment.enter(data), .leave(data)  the cursor onto and off the entry's row
  --   fake.compartment.row  the entry's row in the menu (a Button)
  g.AddonCompartmentFrame = newWidget("Button", "AddonCompartmentFrame", g.UIParent)
  g.AddonCompartmentFrame.registeredAddons = {}
  function g.AddonCompartmentFrame.RegisterAddon(self, data)
    table.insert(self.registeredAddons, data)
  end
  local row = newWidget("Button", nil, g.UIParent)
  fake.compartment = {
    row = row,
    -- The entry is a button of the compartment's menu: a nil or CloseAll response closes every menu
    -- once func returns (Menu.lua:2339-2348), one func opened too (TASK-056).
    pick = function(data, buttonName)
      local response = data.func(nil, { context = 2, buttonName = buttonName }, {})
      if response == nil or response == 4 then fake.closeMenus() end
      return response
    end,
    enter = function(data) return data.funcOnEnter(row, {}) end,
    leave = function(data) return data.funcOnLeave(row, {}) end,
  }

  apis.install(g, fake, client)

  fake.globals = g
  fake.bind = function(e) env = e end
  fake.global = function(name) return env and env[name] end
  return fake
end

---------------------------------------------------------------------------
-- Loader.
---------------------------------------------------------------------------
function ui.load(opts)
  opts = opts or {}
  local fake = newClient(opts.client)
  local extra = {}
  for k, v in pairs(fake.globals) do extra[k] = v end
  if opts.locale then
    fake.locale = opts.locale
    extra.GetLocale = function() return opts.locale end
  end
  for k, v in pairs(opts.globals or {}) do extra[k] = v end
  local env, out = addon.env(extra)
  fake.secretCalls = secret.install(env)
  fake.bind(env)
  fake.reportError = function(e) env.geterrorhandler()(e) end

  local ns = {}
  local strict = opts.strict_safe
  if strict == nil then strict = ui.STRICT_SAFE end
  local isWrapped = opts.isWrapped or function(f)
    return ns.Guard ~= nil and ns.Guard.IsWrapped(f) == true
  end
  function fake.requireWrapped(where, fn)
    if strict and fn ~= nil and not isWrapped(fn) then
      error(where .. ": handler is not a Guard.Safe wrapper (strict_safe)", 3)
    end
  end
  fake.timerDelays = {}
  -- TASK-053: the timers keep their due time. GetTime() reads fake.now (seconds, starting at 1000);
  -- fake.advance(s) moves it and runs each callback once its delay has passed, in due order (then
  -- queue order), one queued meanwhile included when it comes due in the window; flush() runs every
  -- queued callback in queue order, whatever its delay (as before).
  local timers, timerSeq = {}, 0
  fake.now = 1000
  env.GetTime = function() return fake.now end
  -- C_Timer.After(seconds, callback): neither may be nil (UITimerDocumentation.lua:11-19,
  -- Forever and live); the C side refuses a callback that is no function.
  env.C_Timer = { After = function(delay, fn)
    if type(fn) ~= "function" then error("C_Timer.After: callback must be a function", 2) end
    fake.timerDelays[#fake.timerDelays + 1] = delay
    fake.requireWrapped("C_Timer.After", fn)
    timerSeq = timerSeq + 1
    timers[#timers + 1] = { due = fake.now + (tonumber(delay) or 0), seq = timerSeq, fn = fn }
  end }
  env.flush = function()
    while #timers > 0 do table.remove(timers, 1).fn() end
  end
  function fake.advance(seconds)
    local target = fake.now + seconds
    while true do
      local best
      for i, t in ipairs(timers) do
        if t.due <= target + 1e-9 and (best == nil or t.due < timers[best].due
          or (t.due == timers[best].due and t.seq < timers[best].seq)) then
          best = i
        end
      end
      if best == nil then break end
      local t = table.remove(timers, best)
      if t.due > fake.now then fake.now = t.due end
      t.fn()
    end
    fake.now = target
  end
  for k, fn in pairs(opts.wrap or {}) do env[k] = fn(env[k]) end
  for _, k in ipairs(opts.without or {}) do env[k] = nil end
  for _, t in ipairs(opts.withoutTemplates or {}) do fake.missingTemplates[t] = true end

  addon.clearWrites(env) -- the setup above is not the addon's
  local name = opts.name or ADDON_NAME
  -- opts.strings: registered for opts.locale right after Locales/Locale.lua, as a translation
  -- file registers its table (TASK-020's pseudo-locales)
  local files, dir, split = opts.files or ui.FILES, opts.dir or ADDON_NAME, 0
  if opts.strings then
    for i, f in ipairs(files) do if f == "Locales/Locale.lua" then split = i end end
    assert(split > 0, "ui.load: strings need Locales/Locale.lua among the files")
  end
  load_addon(dir, { unpack(files, 1, split) }, env, ns, name)
  if opts.strings then ns.Locale.register(opts.locale, opts.strings) end
  load_addon(dir, { unpack(files, split + 1) }, env, ns, name)
  -- The client runs the addon's files, then assigns its SavedVariables (a variable the
  -- saved file lacks keeps what the files set), then fires ADDON_LOADED(name,
  -- containsBindings) (AddOnsDocumentation.lua:389-397); PLAYER_LOGIN follows once
  -- every addon has loaded. C-side order: warcraft.wiki.gg AddOn loading process.
  if opts.db ~= nil then addon.assign(env, "PlayerCodexDB", deepcopy(opts.db)) end
  if opts.login ~= false then
    fake.fire("ADDON_LOADED", name, false)
    fake.fire("PLAYER_LOGIN")
  end

  fake.out = out
  fake.flush = env.flush
  return ns, env, fake, out
end

return ui
