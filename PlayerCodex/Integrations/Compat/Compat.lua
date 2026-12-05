local _, ns = ...

-- Compat (DR-006, COMPAT-002/004/005): turns a chat addon's adapter on once that addon
-- is loaded, and names the adapters that are on in the debug report.
--   Compat.Watch(name, addon, activate)  from an adapter's Init registration (PLAYER_LOGIN).
--                   activate() runs once, under its own Guard.Safe: at once when
--                   C_AddOns.IsAddOnLoaded(addon), else one frame after ADDON_LOADED(addon)
--                   (that addon's own ADDON_LOADED work, AceAddon's OnInitialize, is done
--                   by then, whatever the handler order). It returns true (on: listed as
--                   name), false, missing (off: the debug report notes "<name> adapter off:
--                   <missing> is missing") or false (nothing to adapt). Several watchers may
--                   share an addon (M8: three share Blizzard_GroupFinder_VanillaStyle): each
--                   activation waits in that addon's list; one frame after its ADDON_LOADED one
--                   timer runs the list once, in registration order, each activation under its
--                   own Guard.Safe, so one that fails stops no other
--   Compat.Active()  the names of the adapters that are on, in order (a new list), then
--                   "Chattynator" when TASK-017's adapter, which turns itself on, is on
-- Activation happens whatever the restriction state, like every registration; each
-- adapter callback checks Guard.IsChatLocked() first (SAFE-009, COMPAT-006).
local Compat = {}
ns.Compat = Compat

local Guard, Locale = ns.Guard, ns.Locale

local active = {}
local waiting = {} -- [addon] = its activations in registration order, until ADDON_LOADED(addon)
local frame

-- TASK-017's Chattynator adapter turns itself on (its own activation); list it too. Its
-- file precedes this one in the TOC; without it there is nothing to list.
local function chattynatorOn()
  local c = ns.CompatChattynator
  return c ~= nil and c.Active()
end

function Compat.Active()
  local out = {}
  for i, name in ipairs(active) do out[i] = name end
  if chattynatorOn() then out[#out + 1] = "Chattynator" end
  return out
end

local function loaded(addon)
  local api = C_AddOns
  if type(api) ~= "table" or type(api.IsAddOnLoaded) ~= "function" then return false end
  local ok, on = pcall(api.IsAddOnLoaded, addon)
  return ok and Guard.CanRead(on) and on == true
end

local function onAddonLoaded(_, _, addon)
  if not Guard.CanRead(addon) then return end
  local runs = waiting[addon]
  if runs == nil then return end
  waiting[addon] = nil
  C_Timer.After(0, Guard.Safe(function()
    for _, run in ipairs(runs) do run() end
  end))
end

function Compat.Watch(name, addon, activate)
  local run = Guard.Safe(function()
    local on, missing = activate()
    if on == true then
      active[#active + 1] = name
    elseif missing ~= nil then
      Guard.Record(Locale.format("%s adapter off: %s is missing", name, missing))
    end
  end)
  if loaded(addon) then return run() end
  local runs = waiting[addon]
  if runs == nil then
    runs = {}
    waiting[addon] = runs
  end
  runs[#runs + 1] = run
  if frame == nil then
    frame = CreateFrame("Frame")
    frame:RegisterEvent("ADDON_LOADED")
    frame:SetScript("OnEvent", Guard.Safe(onAddonLoaded))
  end
end

Guard.SetAdapterSource(Compat.Active)
