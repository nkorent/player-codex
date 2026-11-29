-- Rule send: no chat or addon-message sending (NFR-005/007). Never loaded.
local _, ns = ...
function ns.Greet(name)
  SendChatMessage("hi", "WHISPER", nil, name) -- flagged
  C_ChatInfo.SendChatMessage("hi", "SAY") -- flagged
  C_ChatInfo.SendAddonMessage("PC", "x", "WHISPER", name) -- flagged
  SendAddonMessage("PC", "x", "GUILD") -- flagged
  C_ChatInfo.RegisterAddonMessagePrefix("PC") -- flagged
  BNSendWhisper(1, "hi") -- flagged
  local send = ns.lookup("SendChatMessage") -- flagged
  return send
end
