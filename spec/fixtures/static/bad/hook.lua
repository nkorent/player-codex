-- Rule hook: no hooksecurefunc anywhere (NFR-003). Never loaded.
local _, ns = ...
hooksecurefunc("ChatFrame_OnHyperlinkShow", function() end) -- flagged
function ns.Install()
  hooksecurefunc(GameTooltip, "SetUnit", ns.OnUnit) -- flagged
  local h = hooksecurefunc -- flagged
  return h
end
-- DR-016 (TASK-035): ScrollUtil's frame callbacks only in Lists.lua, only in its one form.
ScrollUtil.AddInitializedFrameCallback(ns.box, ns.fn, ns, true) -- flagged
ScrollUtil.AddAcquiredFrameCallback(ns.box, ns.fn, ns, true) -- flagged
ScrollUtil.AddReleasedFrameCallback(ns.box, ns.fn, ns) -- flagged
