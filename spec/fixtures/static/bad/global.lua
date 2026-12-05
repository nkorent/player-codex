-- Rule global: no write to a global or to a field of one outside our names, and no
-- _G, getfenv or setfenv, anywhere: top level, functions, do blocks (NFR-003).
-- Never loaded.
local _, ns = ...
ns.brace = "{ an unbalanced brace in a string"
GameTooltip = nil -- flagged
ChatFrame1.AddMessage = function() end -- flagged
UIParent["Foo"] = 1 -- flagged
ns.x, Bar = 1, 2 -- flagged
StaticPopupDialogs = {} -- flagged
_G.SomeGlobal = 1 -- flagged
_G["OtherGlobal"] = 1 -- flagged
function ChatFrame_OnEvent() end -- flagged
function GameTooltip:SetUnit() end -- flagged
function Codex.Open() end -- flagged
function ns.Leak()
  count = 0 -- flagged
  Leaked = true -- flagged
  local t = _G["X"] -- flagged
  local send = _G["Send" .. "ChatMessage"] -- flagged
  rawset(_G, "Y", 1) -- flagged
  local some = rawget(_G, t) -- flagged
  local more = rawget(_G, "SomeAddonDB", t) -- flagged
  local raw = rawget
  local other = raw(_G, "SomeAddonDB") -- flagged
  local name = "SomeAddonDB"
  local mine = select(2, _G, "SomeAddonDB") -- flagged
  local typed = type(_G, "SomeAddonDB") -- flagged
  rawset(SlashCmdList, "Z", t) -- flagged
  getfenv(1).W = send -- flagged
  local frame = ChatFrame1
  frame.AddMessage = t -- flagged
  local alias = frame
  alias.Show = t -- flagged
  SlashCmdList.OTHERADDON = t -- flagged
  StaticPopupDialogs["OTHER_DIALOG"] = {} -- flagged
  setfenv(1, {}) -- flagged
  setglobal("V", getglobal("U")) -- flagged
end
do
  Hidden = 1 -- flagged
end
