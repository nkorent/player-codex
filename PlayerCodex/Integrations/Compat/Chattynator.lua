local _, ns = ...

-- CompatChattynator (DR-006, COMPAT-002/004/005/006): the chat hover in Chattynator's
-- windows. No icon work: Chattynator runs the sender name filters (Core/Messages.lua:950-951
-- in Chattynator 241), so ChatDecor decorates its lines; a name modifier would add a second
-- icon (COMPAT-003).
--   CompatChattynator.Active()  true once the hover hooks are on Chattynator's frame
-- Through ChatHover.RegisterSource it HookScripts the frame Chattynator.API.GetHyperlinkHandler()
-- returns (its windows' hyperlink events end there; it fires no EventRegistry events).
-- Leave: ChatHover's handler. Enter: lock first (SAFE-009), then ChatHover's handler with the
-- hovered line's parent frame as owner: the handler frame has no anchors, so a tooltip it
-- owns would have no place on screen.
-- Activation (COMPAT-005): at PLAYER_LOGIN whatever the lock (it reads no value the game
-- passes); at once when Chattynator is loaded, else on the next frame after any ADDON_LOADED
-- (Chattynator sets the scripts we hook in its own). No usable frame: no hooks, one
-- Guard.Record note (COMPAT-004). A failed install is not retried (ChatHover marks a source
-- before it runs it).
-- The activation part (loaded, activate, later, onAddOnLoaded, the Init fn) is
-- self-contained so a shared Compat helper (TASK-016) can take it over.
local CompatChattynator = {}
ns.CompatChattynator = CompatChattynator

local Guard, L = ns.Guard, ns.L

local active = false -- the hover hooks are on Chattynator's frame
local handler -- Chattynator's hyperlink frame, once found
local showNote -- ChatHover's enter handler, handed to install
local listener -- the ADDON_LOADED frame, made only while Chattynator is not loaded

function CompatChattynator.Active()
  return active
end

---------------------------------------------------------------------------
-- The hover source
---------------------------------------------------------------------------
-- Chattynator's hyperlink frame, or nil when its API does not give one that HookScript works on.
local function hyperlinkFrame()
  local api = type(Chattynator) == "table" and Chattynator.API
  local get = type(api) == "table" and api.GetHyperlinkHandler
  local ok, frame = pcall(get)
  if not ok or not Guard.CanRead(frame) or type(frame) ~= "table" or type(frame.HookScript) ~= "function" then
    return nil
  end
  return frame
end

-- The tooltip's owner: the frame that holds the hovered line (the parent of the line's
-- font string, Chattynator's message area), else the handler frame itself.
local function ownerOf(region)
  if not Guard.CanRead(region) or type(region) ~= "table" or type(region.GetParent) ~= "function" then
    return handler
  end
  local parent = region:GetParent()
  if not Guard.CanRead(parent) or type(parent) ~= "table" then return handler end
  return parent
end

local enter = Guard.Safe(function(frame, link, text, region, ...)
  if Guard.IsChatLocked() then return frame, link, text, region, ... end
  showNote(ownerOf(region), link, text, region, ...)
  return frame, link, text, region, ...
end, Guard.PassThrough)

-- ChatHover's source: hooks the hover scripts of the handler frame.
local function install(enterScript, leave)
  showNote = enterScript
  handler:HookScript("OnHyperlinkEnter", enter)
  handler:HookScript("OnHyperlinkLeave", leave)
  active = true
end

---------------------------------------------------------------------------
-- Activation
---------------------------------------------------------------------------
local function loaded()
  local api = C_AddOns
  if type(api) ~= "table" or type(api.IsAddOnLoaded) ~= "function" then return false end
  local ok, on = pcall(api.IsAddOnLoaded, "Chattynator")
  return ok and Guard.CanRead(on) and on == true
end

-- Hooks Chattynator when it is loaded. True when nothing is left to wait for.
local function activate()
  if active then return true end
  if not loaded() then return false end
  handler = hyperlinkFrame()
  if handler == nil then
    Guard.Record(L["Chattynator is loaded without its hyperlink frame: no note on hover there"])
    return true
  end
  ns.ChatHover.RegisterSource(install)
  return true
end

local later = Guard.Safe(function()
  if activate() then listener:UnregisterEvent("ADDON_LOADED") end
end)

-- Any ADDON_LOADED: look again on the next frame. Reads none of the event's values.
local onAddOnLoaded = Guard.Safe(function()
  C_Timer.After(0, later)
end)

ns.Init.Register("CompatChattynator", function()
  if activate() then return end
  listener = CreateFrame("Frame")
  listener:RegisterEvent("ADDON_LOADED")
  listener:SetScript("OnEvent", onAddOnLoaded)
end)
