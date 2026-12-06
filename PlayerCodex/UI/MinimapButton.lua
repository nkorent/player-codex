local _, ns = ...

-- The minimap button (1.1.0, TASK-047; docs/superpowers/specs/2026-12-06-tour-v2-and-minimap-button-
-- design.md): a round button on the Minimap's edge, written as LevelingAdvisor's (no library,
-- DR-002). Left-click opens the settings on Player Codex's page, right-click opens or closes the
-- list of notes, a drag moves it round the edge; its tooltip says so.
--   MinimapButton.Refresh()  shows it when Store.Setting("minimapButton") is true, else hides it
--                            (Store.OnChange calls it: the settings' check box acts at once)
--   MinimapButton.Frame() -> the button, or nil before login or without a Minimap (the tour rings it)
--   MinimapButton.Position(angle) -> x, y  the centre's offset from the Minimap's centre for an angle
--                            in degrees: on a circle of the Minimap's half width plus MARGIN
-- Built at login (Init "MinimapButton") on the Minimap, which another addon may have removed: then
-- there is no button. The angle lives in Store.Setting("minimapAngle"), the one source of truth.
-- 1.1.1: the button is named PlayerCodexMinimapButton, as LevelingAdvisor's is, because addons that
-- gather the minimap's buttons into a bar of their own take only named ones; once one has (the
-- button's parent is no longer the Minimap), a drag moves nothing. At login Player Codex is listed in
-- Blizzard's Addon Compartment too (AddonCompartmentFrame, the list of addons at the minimap's top
-- right on both clients; Blizzard_Minimap/Mainline/AddonCompartment.lua:161), button or not: its
-- click and right-click do what the button's do.
-- SAFE-009: the list is the note flow's and opens while Blizzard restricts addons; the settings wait,
-- as the list window's Options button does. Every handler runs under Guard.Safe.
local MinimapButton = {}
ns.MinimapButton = MinimapButton

local Guard, Store, Icons = ns.Guard, ns.Store, ns.Icons
local L = ns.L


local MARGIN = 10 -- the button's centre this far outside the Minimap's edge
local SIZE, ICON, BORDER = 31, 18, 50 -- Blizzard's minimap button art (MiniMap-TrackingBorder)
local MM = "Interface\\Minimap\\"
local MASK = "Interface\\CharacterFrame\\TempPortraitAlphaMask"
local button

local function number(v)
  if Guard.CanRead(v) and type(v) == "number" and v == v then return v end
end

function MinimapButton.Position(angle)
  local w = number(Minimap:GetWidth()) or 0
  local r = w / 2 + MARGIN
  return math.cos(math.rad(angle)) * r, math.sin(math.rad(angle)) * r
end

local function place()
  local x, y = MinimapButton.Position(Store.Setting("minimapAngle"))
  button:ClearAllPoints()
  button:SetPoint("CENTER", Minimap, "CENTER", x, y)
end

function MinimapButton.Refresh()
  if button then button:SetShown(Store.Setting("minimapButton") == true) end
end

function MinimapButton.Frame()
  return button
end

-- While dragging: the angle from the Minimap's centre to the cursor (screen units, so divided by the
-- Minimap's effective scale), stored, the button moved there. An unreadable value moves nothing.
local follow = Guard.Safe(function()
  if not rawequal(button:GetParent(), Minimap) then return end -- a collector's bar has it
  local cx, cy = GetCursorPosition()
  cx, cy = number(cx), number(cy)
  local scale = number(Minimap:GetEffectiveScale())
  local mx, my = Minimap:GetCenter()
  mx, my = number(mx), number(my)
  if not (cx and cy and scale and scale > 0 and mx and my) then return end
  Store.SetSetting("minimapAngle", math.deg(math.atan2(cy / scale - my, cx / scale - mx)) % 360)
  place()
end)

-- A click on the button or the compartment's entry: the right button opens or closes the list, any
-- other opens the settings.
local function act(which)
  if which == "RightButton" then
    if ns.ListWindow.IsShown() then ns.ListWindow.Close() else ns.ListWindow.Open() end
    return
  end
  if Guard.IsChatLocked() then return end
  local id = ns.SettingsPanel.CategoryID()
  if id ~= nil then Settings.OpenToCategory(id) end
end
local onClick = Guard.Safe(function(_, which) act(which) end)
-- The compartment's menu calls func(data, menuInputData, menu) (Blizzard_Menu/Menu.lua:885-893).
local onPick = Guard.Safe(function(_, input)
  if type(input) == "table" then act(input.buttonName) else act(nil) end
end)

local function tooltip(owner, drag)
  GameTooltip:SetOwner(owner, "ANCHOR_LEFT")
  GameTooltip:SetText(L["Player Codex"])
  GameTooltip:AddLine(L["Click: settings"], 1, 1, 1)
  GameTooltip:AddLine(L["Right-click: all notes"], 1, 1, 1)
  if drag then GameTooltip:AddLine(L["Drag: move"], 1, 1, 1) end
  GameTooltip:Show()
end
local onEnter = Guard.Safe(function(self) tooltip(self, true) end)
local onEntryEnter = Guard.Safe(function(row) tooltip(row, false) end)
local onLeave = Guard.Safe(function() GameTooltip:Hide() end)
local onDragStart = Guard.Safe(function(self) self:SetScript("OnUpdate", follow) end)
local onDragStop = Guard.Safe(function(self) self:SetScript("OnUpdate", nil) end)

local function build()
  button = CreateFrame("Button", "PlayerCodexMinimapButton", Minimap)
  button:SetSize(SIZE, SIZE)
  button:SetFrameStrata("MEDIUM")
  button:SetFrameLevel(Minimap:GetFrameLevel() + 8)
  button:RegisterForClicks("LeftButtonUp", "RightButtonUp")
  button:RegisterForDrag("LeftButton")
  local bg = button:CreateTexture(nil, "BACKGROUND")
  bg:SetSize(20, 20)
  bg:SetPoint("CENTER")
  bg:SetTexture(MM .. "UI-Minimap-Background")
  local icon = button:CreateTexture(nil, "ARTWORK")
  icon:SetSize(ICON, ICON)
  icon:SetPoint("CENTER", 1, -1)
  icon:SetTexture(Icons.LOGO)
  icon:SetMask(MASK)
  button.Icon = icon
  local border = button:CreateTexture(nil, "OVERLAY")
  border:SetSize(BORDER, BORDER)
  border:SetPoint("TOPLEFT")
  border:SetTexture(MM .. "MiniMap-TrackingBorder")
  button:SetHighlightTexture(MM .. "UI-Minimap-ZoomButton-Highlight", "ADD")
  button:SetScript("OnClick", onClick)
  button:SetScript("OnEnter", onEnter)
  button:SetScript("OnLeave", onLeave)
  button:SetScript("OnDragStart", onDragStart)
  button:SetScript("OnDragStop", onDragStop)
  place()
  MinimapButton.Refresh()
end

local function list()
  local frame = AddonCompartmentFrame
  if type(frame) ~= "table" or type(frame.RegisterAddon) ~= "function" then return end
  frame:RegisterAddon({ text = L["Player Codex"], icon = Icons.LOGO, notCheckable = true,
    func = onPick, funcOnEnter = onEntryEnter, funcOnLeave = onLeave })
end

ns.Init.Register("MinimapButton", function()
  list()
  if type(Minimap) ~= "table" then return end
  build()
  Store.OnChange(function(kind, name)
    if kind ~= "setting" then return end
    if name == "minimapButton" then MinimapButton.Refresh() end
  end)
end)
