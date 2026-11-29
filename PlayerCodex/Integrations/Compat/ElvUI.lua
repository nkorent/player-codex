local _, ns = ...

-- The ElvUI adapter (DR-006, COMPAT-002/003/006). ElvUI's chat module builds each
-- sender name itself (Chat.lua CH:GetColoredName) and never runs the Blizzard sender
-- filter, so ChatDecor's icon does not reach its lines. Its plugin hook does:
-- CH:AddPluginIcons(fn) keeps fn, and for each player line whose GUID and name are
-- readable ElvUI asks fn(guid) or fn(sender) and puts the first non-empty answer in the
-- player flags, before the player link (Chat.lua CH:GetPluginIcon, MessageFormatter).
-- fn answers ChatDecor.SenderIcon: the status icon of a noted sender, else nil.
-- On when ElvUI is loaded and its chat module is enabled (E.private.chat.enable).
local Guard, ChatDecor = ns.Guard, ns.ChatDecor

local icon = Guard.Safe(function(guidOrSender)
  return ChatDecor.SenderIcon(guidOrSender)
end)

local function activate()
  local engine = ElvUI
  local E = type(engine) == "table" and engine[1] or nil
  if type(E) ~= "table" or type(E.GetModule) ~= "function" then return false, "ElvUI[1]:GetModule" end
  local ok, chat = pcall(E.GetModule, E, "Chat", true)
  if not ok or type(chat) ~= "table" or type(chat.AddPluginIcons) ~= "function" then
    return false, "CH:AddPluginIcons"
  end
  local private = E.private
  local settings = type(private) == "table" and private.chat or nil
  if type(settings) ~= "table" then return false, "E.private.chat" end
  if settings.enable ~= true then return false end
  chat:AddPluginIcons(icon)
  return true
end

ns.Init.Register("Compat.ElvUI", function()
  ns.Compat.Watch("ElvUI", "ElvUI", activate)
end)
