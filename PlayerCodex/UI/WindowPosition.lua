local _, ns = ...

-- WindowPosition (ui-layer.md: a window's position lives in Store.Setting("windows").<key>,
-- validated on read): the one place the note window and the list window keep theirs.
--   WindowPosition.Restore(frame, key, ...)  anchors frame at the position saved under key; a
--       missing or invalid one (not a table, an anchor name that is not one, a coordinate that
--       is not a finite number) anchors it with the SetPoint arguments after key instead
--   WindowPosition.Save(frame, key)  keeps the frame's first anchor under key; with no windows
--       setting to keep it in, nothing is saved (the move itself is not affected)
local WindowPosition = {}
ns.WindowPosition = WindowPosition

local Store = ns.Store

local POINTS = {
  CENTER = true, TOP = true, BOTTOM = true, LEFT = true, RIGHT = true,
  TOPLEFT = true, TOPRIGHT = true, BOTTOMLEFT = true, BOTTOMRIGHT = true,
}

local function finite(n)
  return type(n) == "number" and n > -math.huge and n < math.huge
end

function WindowPosition.Restore(frame, key, ...)
  frame:ClearAllPoints()
  local w = Store.Setting("windows")
  local p = w and w[key]
  if type(p) == "table" and POINTS[p.point] and POINTS[p.relativePoint] and finite(p.x) and finite(p.y) then
    frame:SetPoint(p.point, UIParent, p.relativePoint, p.x, p.y)
  else
    frame:SetPoint(...)
  end
end

function WindowPosition.Save(frame, key)
  local w = Store.Setting("windows")
  if not w then return end
  local point, _, relativePoint, x, y = frame:GetPoint(1)
  w[key] = { point = point, relativePoint = relativePoint, x = x, y = y }
end
