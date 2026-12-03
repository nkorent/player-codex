-- The client's pixel snapping, as the hairline specs model it (TASK-030).
--   pixels.ppu(fake, region) -> the physical pixels one of region's units covers: the physical
--       height (GetPhysicalScreenSize) over 768, times region:GetEffectiveScale()
--   pixels.drawn(fake, region) -> wide, high  the whole pixels the client fills for region: each
--       side snaps to the nearest pixel line, so wide = Round(right * ppu) - Round(left * ppu) and
--       high = Round(top * ppu) - Round(bottom * ppu), the sides from fake.rect (UIParent units,
--       UIParent's left and bottom at 0). A region whose two sides snap to the same line draws
--       nothing: a 1-unit edge at 0.955 pixels per unit, the tester's missing plate edge.
-- The sides are rounded to 1e-6 pixel before snapping: the products carry float noise (2.5 units
-- at 0.6 px per unit plus one pixel's width can come out at 2.4999999 px) that the client's own
-- arithmetic does not share. The model is the task's; the client's own rule is C side (the
-- in-game checklist looks at the edges).
-- fake.rect reads anchors in UIParent units and models no frame's own scale, so a region under a
-- scaled frame is refused.
local M = {}

local function round(v)
  if v < 0 then return math.ceil(v - 0.5) end
  return math.floor(v + 0.5)
end

local function line(v, ppu)
  return round(math.floor(v * ppu * 1e6 + 0.5) / 1e6)
end

function M.ppu(fake, region)
  local _, high = fake.globals.GetPhysicalScreenSize()
  return high / 768 * region:GetEffectiveScale()
end

function M.drawn(fake, region)
  if region:GetEffectiveScale() ~= fake.globals.UIParent:GetScale() then
    error("pixels: a frame between the region and UIParent has its own scale", 2)
  end
  local ppu = M.ppu(fake, region)
  local l, b, r, t = fake.rect(region)
  return line(r, ppu) - line(l, ppu), line(t, ppu) - line(b, ppu)
end

return M
