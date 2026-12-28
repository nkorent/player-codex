local addonName, ns = ...

-- Init: start-up and wiring (DR-005), the one place the core is configured.
--   Init.Register(name, fn) -> ok  an integration (Slash, Menu, ChatDecor, ChatHover,
--                   Tooltip, Settings, Compat) registers here when its file loads: nothing
--                   is registered with the game then. fn runs once, at PLAYER_LOGIN after
--                   the core is configured, in Register (TOC) order, under its own
--                   Guard.Safe: a throwing fn is contained and the others still run.
--                   Registered after PLAYER_LOGIN, fn runs at once. false, and nothing
--                   kept, for a name that is not a non-empty string or is taken, or an fn
--                   that is not a function
--   Init.Registered()  the registered names, in order (a new list)
-- One event frame, made at load on a supported client only: on Classic flavors and
-- Plunderstorm (Client.Supported() is false, NFR-013) Init does nothing at all. OnEvent
-- runs under Guard.Safe.
--   ADDON_LOADED(addonName)  once: Store.Load(PlayerCodexDB, ...) (the client assigns the
--                   SavedVariables just before), the result back into PlayerCodexDB, then
--                   Guard.UseLog(Store.Section("log"), News.Current()) (1.5.0: the errors kept
--                   in the SavedVariables); a store stamped for another client is kept and
--                   noted (Guard.Record).
--                   Other addons' ADDON_LOADED are ignored. A failed load is contained
--                   and not retried: Store stays unbound and PlayerCodexDB as it was
--   PLAYER_LOGIN    once: the player's realm, Names.Init, Format.Init, Guard.Start, each
--                   under its own Guard.Safe, then the registrations. Registration
--                   happens whatever the restriction state (SAFE-009 is checked by each
--                   entry point when it runs)
local Init = {}
ns.Init = Init

local Guard, Client, Store, Names, Format = ns.Guard, ns.Client, ns.Store, ns.Names, ns.Format
local L, Locale = ns.L, ns.Locale

local CLIENT = (Client.IS_FOREVER and "forever") or (Client.IS_RETAIL and "retail") or nil

local entries, taken = {}, {}
local loaded, started = false, false

function Init.Register(name, fn)
  if type(name) ~= "string" or name == "" or taken[name] or type(fn) ~= "function" then return false end
  taken[name] = true
  local run = Guard.Safe(fn)
  entries[#entries + 1] = { name = name, run = run }
  if started then run() end
  return true
end

function Init.Registered()
  local out = {}
  for i, e in ipairs(entries) do out[i] = e.name end
  return out
end

local function loadStore()
  local db, mismatch = Store.Load(PlayerCodexDB, { client = CLIENT, now = time, canRead = Guard.CanRead })
  PlayerCodexDB = db
  -- 1.5.0 (the owner, 2026-12-28): Guard's errors kept in the SavedVariables, with the version
  Guard.UseLog(Store.Section("log"), ns.News and ns.News.Current())
  if mismatch ~= nil then
    local shown = (mismatch == "forever" or mismatch == "retail") and mismatch or L["unknown"]
    Guard.Record(Locale.format("Saved notes come from another client (%s); kept as they are", shown))
  end
end

-- The core, configured at PLAYER_LOGIN, each step on its own.
local STEPS = {
  Guard.Safe(function() Client.PlayerRealm() end),
  Guard.Safe(function()
    Names.Init({ surnames = Client.UsesSurnames(), playerRealm = Client.PlayerRealm, canRead = Guard.CanRead })
  end),
  Guard.Safe(function()
    Format.Init({ canRead = Guard.CanRead, classColors = RAID_CLASS_COLORS,
      classNames = LOCALIZED_CLASS_NAMES_MALE, date = date })
  end),
  Guard.Safe(function() Guard.Start() end),
}

local function login()
  started = true
  for _, step in ipairs(STEPS) do step() end
  local list = {}
  for i, e in ipairs(entries) do list[i] = e end
  for _, e in ipairs(list) do e.run() end
end

local function onEvent(_, event, name)
  if event == "ADDON_LOADED" then
    if name ~= addonName or loaded then return end
    loaded = true
    loadStore()
  elseif event == "PLAYER_LOGIN" and not started then
    login()
  end
end

if Client.Supported() then
  local frame = CreateFrame("Frame")
  frame:RegisterEvent("ADDON_LOADED")
  frame:RegisterEvent("PLAYER_LOGIN")
  frame:SetScript("OnEvent", Guard.Safe(onEvent))
end
