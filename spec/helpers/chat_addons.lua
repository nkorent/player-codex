-- Fakes of two chat addons' hook points (TASK-016): only what the adapters touch, each
-- behaviour from the public sources (facts only, nothing copied): ElvUI @318769c
-- (tukui-org/ElvUI, Game/Shared/Modules/Chat/Chat.lua, one file for Forever and Retail),
-- Prat @0cdc18a (Legacy-of-Sylvanaar/prat-3-0), CallbackHandler-1.0 and AceAddon-3.0
-- (WoWUIDev/Ace3 @0111af4).
-- CA.elvui(env, fake, opts) -> elv: the global ElvUI = { E, L, V, P, G } (Initialize.lua
--   :44-75); "ElvUI" counts as loaded unless opts.loaded == false.
--   E:GetModule(name, silent) raises for a missing module unless silent (AceAddon-3.0.lua
--     :206-211); E.private.chat.enable (Private.lua:69-71), set at ElvUI's ADDON_LOADED
--     (Initialize.lua:726-727; elv.initialize() when opts.initialized == false)
--   CH:AddPluginIcons(func) appends to elv.plugins; CH:GetPluginIcon(guid, sender): per
--     func, func(guid) or func(sender), the first truthy answer that is not "" (Chat.lua
--     :1919-1931)
--   elv.line(guid, name, text): ElvUI's own name (CH:GetColoredName :1942-1988, no sender
--     filter); the plugin icon only for a readable GUID and name (:2185), in the flags
--     before the player link (:2218-2239; the "says:" header left out); nil for a secret name
--   opts: chat, private, module, getModule, addPluginIcons = false take that piece away
-- CA.prat(env, fake, opts) -> prat: the global Prat (addon.lua:30); "Prat-3.0" counts as
--   loaded unless opts.loaded == false.
--   Prat.RegisterChatEvent(self, event, fn): CallbackHandler (:96-158, made in
--     OnInitialize, addon.lua:165): one entry per self and event, called as fn(event, ...);
--     raises on bad arguments. opts.register = false: none;
--     opts.initialized = false: it appears at prat.initialize()
--   prat.fire(event, ...): each entry through securecallfunction (:15-22); prat.entries(event)
--   prat.line(event, arg1, arg2[, l]) -> output, m: a fully processed event (events.lua:9-31)
--     as addon.lua:585-700 and chatsections.lua:224-636 build it: isSecret = arg1 secret
--     (:592); the sender filters run on arg2 (:244, helpers.lua:103-104; Ambiguate and the
--     class colour left out: PLAYERLINK is taken before them, :388-396); arg2 trimmed and
--     the message filters applied (:274-276, :21, :284-290); a player line's sections
--     (:380-418; EMOTE :381-386), the first player link of a SYSTEM line split out with its
--     text dropped (:602-629), or on the secret path the whole link around the filtered
--     name with PLAYERLINK "" (:357-378; a secret part gives a fresh secret); m reads
--     through the original (:123-140); Prat_FrameMessage with PlayerNames' colour (on by
--     default, addon.lua:143, PlayerNames.lua:797, 833-867), Prat_PreAddMessage(m, frame,
--     event, text, r, g, b, id) (addon.lua:677), output = BuildChatText(m) (:686, order
--     :84-121). Blizzard's proxy run (addon.lua:657-664) is left out: its output is replaced.
--     l: { lineID = 7, guid = "Player-1-00000001" }; opts.playerNames = false: no colour
local addon = require("spec.helpers.addon")
local secret = require("spec.helpers.secret")

local CA = {}

local function securecall(fake, fn, ...)
  local ok, err = pcall(fn, ...)
  if not ok then fake.reportError(err) end
end

---------------------------------------------------------------------------
-- ElvUI
---------------------------------------------------------------------------
function CA.elvui(env, fake, opts)
  opts = opts or {}
  local elv = { plugins = {} }
  local CH = {}
  if opts.addPluginIcons ~= false then
    function CH:AddPluginIcons(func) elv.plugins[#elv.plugins + 1] = func end
  end
  function CH:GetPluginIcon(guid, sender)
    for _, func in ipairs(elv.plugins) do
      local icon = func(guid) or func(sender)
      if icon and icon ~= "" then return icon end
    end
  end
  local modules = {}
  if opts.module ~= false then modules.Chat = CH end
  local E = { modules = modules }
  if opts.getModule ~= false then
    function E:GetModule(name, silent)
      if not self.modules[name] and not silent then
        error("GetModule: no module " .. tostring(name), 2)
      end
      return self.modules[name]
    end
  end
  function elv.initialize()
    E.private = opts.private == false and {} or { chat = { enable = opts.chat ~= false } }
  end
  if opts.initialized ~= false then elv.initialize() end
  function elv.line(guid, name, text)
    local flags = ""
    if not secret.is(guid) and not secret.is(name) then
      local icon = CH:GetPluginIcon(guid, name)
      if icon then flags = flags .. icon end
    end
    if secret.is(name) then return nil end
    return flags .. "|Hplayer:" .. name .. "|h[" .. name .. "]|h: " .. text
  end
  elv.E, elv.CH = E, CH
  addon.assign(env, "ElvUI", { E, {}, {}, {}, {} })
  if opts.loaded ~= false then fake.addons.ElvUI = true end
  return elv
end

---------------------------------------------------------------------------
-- Prat
---------------------------------------------------------------------------
local ORDER = { "TYPEPREFIX", "pP", "lL", "PLAYERLINK", "PLAYERLINKDATA", "LL", "PLAYER", "sS", "SERVER",
  "Ll", "Pp", "TYPEPOSTFIX", "MESSAGE" }
local DEFAULTS = {}
for _, k in ipairs(ORDER) do DEFAULTS[k] = "" end
DEFAULTS.PLAYERLINKRAW = ""
local FULL = { CHAT_MSG_SAY = true, CHAT_MSG_YELL = true, CHAT_MSG_GUILD = true, CHAT_MSG_PARTY = true,
  CHAT_MSG_RAID = true, CHAT_MSG_WHISPER = true, CHAT_MSG_CHANNEL = true, CHAT_MSG_EMOTE = true,
  CHAT_MSG_SYSTEM = true }

local function trim(s) return (s:gsub("^%s*(.-)%s*$", "%1")) end

-- a .. b .. ..., or a fresh secret when any part is secret.
local function join(...)
  local out = ""
  for i = 1, select("#", ...) do
    local v = select(i, ...)
    if secret.is(v) then return secret.new("string") end
    out = out .. v
  end
  return out
end

local function build(m)
  local parts = {}
  for i, k in ipairs(ORDER) do parts[i] = m[k] end
  return join(unpack(parts, 1, #ORDER))
end

function CA.prat(env, fake, opts)
  opts = opts or {}
  local prat = {}
  local events = {}
  local Prat = {}

  -- A function method only (the adapter's form; method names and the extra arg are
  -- not modelled).
  local function register(self, eventname, method)
    if type(eventname) ~= "string" then error("RegisterChatEvent: the event name is no string", 2) end
    if type(method) ~= "function" then error("RegisterChatEvent: the method is no function", 2) end
    if type(self) ~= "table" and type(self) ~= "string" and type(self) ~= "thread" then
      error("RegisterChatEvent: self is no table, string or thread", 2)
    end
    events[eventname] = events[eventname] or {}
    events[eventname][self] = method
  end

  -- PlayerNames colours the name section of a player line (Prat_FrameMessage).
  local function playerNames(_, m)
    if m.PLAYERLINKRAW == "" then return end
    m.PLAYER = "|cffc79c6e" .. m.PLAYER .. "|r"
  end

  function prat.initialize()
    Prat.RegisterChatEvent = register
    if opts.playerNames ~= false then register("PlayerNames", "Prat_FrameMessage", playerNames) end
  end
  if opts.register ~= false and opts.initialized ~= false then prat.initialize() end

  function prat.entries(eventname) return events[eventname] or {} end
  function prat.fire(eventname, ...)
    local list = {}
    for _, fn in pairs(events[eventname] or {}) do list[#list + 1] = fn end
    for _, fn in ipairs(list) do securecall(fake, fn, eventname, ...) end
  end

  function prat.line(event, arg1, arg2, l)
    assert(FULL[event], "prat.line: " .. tostring(event) .. " is not modelled")
    l = l or {}
    local lineID, guid = l.lineID or 7, l.guid or "Player-1-00000001"
    local kind = event:sub(10)
    local isSecret = secret.is(arg1)
    local CFU = env.ChatFrameUtil
    local colored = CFU.ProcessSenderNameFilters(event, arg2, arg1, arg2, "", "", "", "", 0, 0, "", 0, lineID, guid, 0,
      false, nil)
    if not isSecret and arg2 then arg2 = trim(arg2) end
    local r = { CFU.ProcessMessageEventFilters({}, event, arg1, arg2, "", "", "", "", 0, 0, "", 0, lineID, guid, 0, false) }
    if r[1] then return nil end
    if r[2] ~= nil then arg1, arg2 = r[2], r[3] end

    local s = setmetatable({}, { __index = DEFAULTS })
    s.MESSAGE = isSecret and arg1 or trim(arg1)
    if kind ~= "SYSTEM" and kind ~= "EMOTE" then s.TYPEPOSTFIX = ": " end
    if kind == "SYSTEM" then
      local data, _, more = (isSecret and "" or s.MESSAGE):match("|Hplayer:(.-)|h%[(.-)%]|h(.+)")
      if data then
        local name, server = data:match("^([^%-]+)%-?(.*)$")
        s.pP, s.lL, s.PLAYERLINK, s.PLAYERLINKRAW, s.LL, s.PLAYER, s.Ll, s.Pp = "[", "|Hplayer:", data, data,
          "|h", name, "|h", "]"
        s.PLAYERLINKDATA, s.MESSAGE = ":" .. lineID, more
        if server ~= "" then s.sS, s.SERVER = "-", server end
      end
    elseif isSecret then
      s.PLAYER = join("|Hplayer:", arg2, ":", lineID, ":", kind, "|h[", colored, "]|h")
    elseif #arg2 > 0 then
      local name, server = arg2:match("^([^%-]+)%-?(.*)$")
      if kind == "EMOTE" then
        s.lL, s.PLAYERLINK, s.LL, s.PLAYER, s.Ll = "|Hplayer:", arg2, "|h", name, "|h"
      else
        s.PLAYERLINK, s.PLAYERLINKRAW = arg2, arg2
        s.pP, s.lL, s.LL, s.PLAYER, s.Ll, s.Pp = "[", "|Hplayer:", "|h", name, "|h", "]"
        s.PLAYERLINKDATA = ":" .. lineID .. ":" .. kind
        if server ~= "" then s.sS, s.SERVER = "-", server end
      end
    end
    local m = setmetatable({}, { __index = s })
    prat.fire("Prat_FrameMessage", m, {}, event)
    prat.fire("Prat_PreAddMessage", m, {}, event, build(m), 1, 1, 1, 1)
    return build(m), m
  end

  prat.Prat = Prat
  addon.assign(env, "Prat", Prat)
  if opts.loaded ~= false then fake.addons["Prat-3.0"] = true end
  return prat
end

return CA
