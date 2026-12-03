local _, ns = ...

-- Hairline (TASK-030; DESIGN.md Checked-Plate, hairline): the plate and strip outlines, one
-- physical pixel wide at every UI scale and display. A 1-unit texture is under one pixel when
-- the UI draws fewer pixels than units (1080 high at UI scale 0.68: 0.956 a unit); the client
-- snaps both of its sides to the same pixel line and the edge draws nothing.
--   Hairline.Size(region) -> units  one physical pixel in region's units:
--       PixelUtil.GetNearestPixelSize(0, region:GetEffectiveScale(), 1), no units rounded to whole
--       pixels with a minimum of one (Blizzard_SharedXML/PixelUtil.lua; GetNearestPixelSize(1, ...)
--       would round 1 unit to two pixels from 1.5 a unit). 1 when PixelUtil or its function is
--       missing, or the scale or the size is unreadable or no finite positive number; a PixelUtil
--       that raises gives 1 too
--   Hairline.Outline(window, parent, r, g, b, a) -> { top, bottom, left, right }  four BORDER
--       textures in that colour along parent's sides, sized at once, again whenever window shows,
--       and on UI_SCALE_CHANGED or DISPLAY_SIZE_CHANGED while it is shown (the scale is already
--       the new one then: Blizzard_SharedXML/ScaleToFitFrame.lua, MarchingAnts.lua). window is
--       one of our own frames; the first outline makes the one event frame
local Hairline = {}
ns.Hairline = Hairline

local Guard = ns.Guard

local lines = {} -- window -> its edges: { texture, horizontal }
local events

local function positive(v)
  return Guard.CanRead(v) and type(v) == "number" and v > 0 and v < math.huge
end

function Hairline.Size(region)
  local nearest = type(PixelUtil) == "table" and PixelUtil.GetNearestPixelSize
  local scale = region:GetEffectiveScale()
  if not positive(scale) then return 1 end
  local ok, size = pcall(nearest, 0, scale, 1) -- not ok when there is no function to call
  if ok and positive(size) then return size end
  return 1
end

local function fit(line)
  local size = Hairline.Size(line[1])
  if line[2] then line[1]:SetHeight(size) else line[1]:SetWidth(size) end
end

local function fitWindow(window)
  for _, line in ipairs(lines[window]) do fit(line) end
end

local onShow = Guard.Safe(fitWindow)
local onScale = Guard.Safe(function()
  for window in pairs(lines) do
    if window:IsShown() then fitWindow(window) end
  end
end)

local function watch(window)
  if lines[window] then return end
  lines[window] = {}
  window:HookScript("OnShow", onShow)
  if events then return end
  events = CreateFrame("Frame")
  events:RegisterEvent("UI_SCALE_CHANGED")
  events:RegisterEvent("DISPLAY_SIZE_CHANGED")
  events:SetScript("OnEvent", onScale)
end

local function edge(window, parent, a1, a2, horizontal, r, g, b, a)
  local t = parent:CreateTexture(nil, "BORDER")
  t:SetColorTexture(r, g, b, a)
  t:SetPoint(a1)
  t:SetPoint(a2)
  local line = { t, horizontal }
  table.insert(lines[window], line)
  fit(line)
  return t
end

function Hairline.Outline(window, parent, r, g, b, a)
  watch(window)
  return {
    edge(window, parent, "TOPLEFT", "TOPRIGHT", true, r, g, b, a),
    edge(window, parent, "BOTTOMLEFT", "BOTTOMRIGHT", true, r, g, b, a),
    edge(window, parent, "TOPLEFT", "BOTTOMLEFT", false, r, g, b, a),
    edge(window, parent, "TOPRIGHT", "BOTTOMRIGHT", false, r, g, b, a),
  }
end
