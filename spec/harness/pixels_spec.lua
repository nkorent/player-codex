-- The pixel snapping model (spec/helpers/pixels.lua, TASK-030): what the hairline specs count.
local pixels = require("spec.helpers.pixels")
local ui = require("spec.helpers.ui")

describe("pixel snapping model", function()
  local env, fake
  before_each(function() _, env, fake = ui.load({ strict_safe = false, files = {} }) end)

  -- A w x h texture with its bottom-left corner at (x, y) in UIParent units.
  local function texture(x, y, w, h)
    local t = env.UIParent:CreateTexture(nil, "BORDER")
    t:SetPoint("BOTTOMLEFT", x, y)
    t:SetSize(w, h)
    return t
  end

  it("PXM1 ppu is the physical height over 768 times the region's effective scale", function()
    local t = texture(0, 0, 1, 1)
    assert.equals(1, pixels.ppu(fake, t))
    fake.setDisplay(1920, 1080)
    fake.setUIScale(0.68)
    assert.near(1080 / 768 * 0.68, pixels.ppu(fake, t), 1e-12)
  end)

  it("PXM2 a region fills Round(right * ppu) - Round(left * ppu) pixels across, the same up", function()
    local t = texture(10, 20, 3, 2)
    assert.same({ 3, 2 }, { pixels.drawn(fake, t) })
    fake.setUIScale(0.75) -- ppu 0.75
    -- left 7.5, right 9.75: 8 - 10; bottom 15, top 16.5: 15 - 17
    assert.same({ 2, 2 }, { pixels.drawn(fake, t) })
  end)

  it("PXM3 a 1-unit texture under one pixel per unit vanishes where both sides snap to one pixel", function()
    fake.setUIScale(0.75)
    -- left 2/3 unit = 0.5 px -> 1, right 1.25 px -> 1: nothing; at 0 it is one pixel
    assert.same({ 0, 0 }, { pixels.drawn(fake, texture(2 / 3, 2 / 3, 1, 1)) })
    assert.same({ 1, 1 }, { pixels.drawn(fake, texture(0, 0, 1, 1)) })
  end)

  it("PXM4 above one pixel per unit a half unit can still fill one pixel", function()
    fake.setDisplay(2048, 1536) -- ppu 2
    assert.same({ 1, 1 }, { pixels.drawn(fake, texture(0.25, 0.25, 0.5, 0.5)) })
    assert.same({ 2, 2 }, { pixels.drawn(fake, texture(0, 0, 1, 1)) })
  end)

  it("PXM5 strips float noise: one pixel's width drawn at a half-pixel boundary is one pixel", function()
    fake.setDisplay(1280, 720)
    fake.setUIScale(0.64) -- ppu 0.6: 2.5 units is 1.5 px; one pixel (768 / 720 / 0.64 units) on it ends at 2.4999999 px
    local one = 768 / 720 / 0.64
    assert.same({ 1, 1 }, { pixels.drawn(fake, texture(2.5, 2.5, one, one)) })
  end)

  it("PXM6 refuses a region under a scaled frame: fake.rect does not model a frame's own scale", function()
    local f = env.CreateFrame("Frame", nil, env.UIParent)
    f:SetScale(0.5)
    f:SetSize(10, 10)
    f:SetPoint("CENTER")
    local t = f:CreateTexture(nil, "BORDER")
    t:SetAllPoints()
    assert.has_error(function() pixels.drawn(fake, t) end, "pixels: a frame between the region and UIParent has its own scale")
  end)
end)
