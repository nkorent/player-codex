-- Rule hook: no hooksecurefunc anywhere (NFR-003). Never loaded.
local _, ns = ...
hooksecurefunc("ChatFrame_OnHyperlinkShow", function() end) -- flagged
function ns.Install()
  hooksecurefunc(GameTooltip, "SetUnit", ns.OnUnit) -- flagged
  local h = hooksecurefunc -- flagged
  return h
end
