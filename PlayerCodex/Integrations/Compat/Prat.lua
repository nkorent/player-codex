local _, ns = ...

-- The Prat adapter (DR-006, COMPAT-002/003/006). Prat rebuilds each chat line it fully
-- processes from sections (services/chatsections.lua). On its normal path the name
-- section m.PLAYER is the bare name, so the icon the sender filter put on the name
-- (which Prat computes, then drops) is lost. Prat fires "Prat_PreAddMessage" with
-- (m, frame, event, ...) before it joins the sections (addon/addon.lua). The adapter
-- prefixes m.PLAYER there through ChatDecor.DecorateSender (lock, setting, readability,
-- one icon), keyed by m.PLAYERLINK: the sender of a player line, the link data of the
-- first player link of a system line ("<name>[:...]"), "" on Prat's secret path, whose
-- m.PLAYER already holds the sender-filtered name.
local Guard, ChatDecor = ns.Guard, ns.ChatDecor

local function decorate(m)
  if Guard.IsChatLocked() then return end
  if type(m) ~= "table" then return end
  local name, link = m.PLAYER, m.PLAYERLINK
  if not Guard.CanRead(name) or not Guard.CanRead(link) or type(link) ~= "string" then return end
  m.PLAYER = ChatDecor.DecorateSender(name, (link:match("^[^:]*")))
end

local onPreAddMessage = Guard.Safe(function(_, m)
  decorate(m)
end)

local function activate()
  local prat = Prat
  if type(prat) ~= "table" or type(prat.RegisterChatEvent) ~= "function" then
    return false, "Prat.RegisterChatEvent"
  end
  prat.RegisterChatEvent("PlayerCodex", "Prat_PreAddMessage", onPreAddMessage)
  return true
end

ns.Init.Register("Compat.Prat", function()
  ns.Compat.Watch("Prat", "Prat-3.0", activate)
end)
