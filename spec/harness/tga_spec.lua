-- spec/helpers/tga.lua reads TGA bytes (header and pixels), so the media specs check
-- the real files. The TGAs here are packed by hand from the Truevision TGA 2.0 header
-- layout: 18 bytes, 16-bit fields little-endian, then the ID field, then the pixels.
local shell = require("spec.helpers.shell")
local tga = require("spec.helpers.tga")

local function u16(n) return string.char(n % 256, math.floor(n / 256)) end

local function header(t)
  return string.char(t.idLength or 0, t.colorMapType or 0, t.imageType or 2)
    .. u16(t.colorMapFirst or 0) .. u16(t.colorMapLength or 0) .. string.char(t.colorMapDepth or 0)
    .. u16(t.xOrigin or 0) .. u16(t.yOrigin or 0) .. u16(t.width) .. u16(t.height)
    .. string.char(t.bpp or 32, t.descriptor or 0x28)
end

describe("tga helper", function()
  local dir
  before_each(function() dir = shell.tmpdir() end)
  after_each(function() shell.rm(dir) end)

  local function write(bytes)
    local path = dir .. "/t.tga"
    shell.write(path, bytes)
    return path
  end

  it("parses every header field", function()
    local bytes = header({ idLength = 3, colorMapType = 1, imageType = 2, colorMapFirst = 258,
      colorMapLength = 513, colorMapDepth = 24, xOrigin = 7, yOrigin = 772, width = 3, height = 2,
      bpp = 32, descriptor = 0x28 }) .. "abc" .. ("\0"):rep(3 * 2 * 4)
    local t = tga.read(write(bytes))
    assert.equals(3, t.idLength)
    assert.equals(1, t.colorMapType)
    assert.equals(2, t.imageType)
    assert.equals(258, t.colorMapFirst)
    assert.equals(513, t.colorMapLength)
    assert.equals(24, t.colorMapDepth)
    assert.equals(7, t.xOrigin)
    assert.equals(772, t.yOrigin)
    assert.equals(3, t.width)
    assert.equals(2, t.height)
    assert.equals(32, t.bpp)
    assert.equals(0x28, t.descriptor)
    assert.equals(18 + 3 + 24, t.size)
  end)

  it("reads pixels as r, g, b, a past the ID field, top-left first", function()
    -- six distinct pixels in file order, each stored b, g, r, a
    local body = ""
    for i = 1, 6 do body = body .. string.char(10 * i + 1, 10 * i + 2, 10 * i + 3, 10 * i + 4) end
    local t = tga.read(write(header({ idLength = 3, width = 3, height = 2 }) .. "abc" .. body))
    assert.same({ 13, 12, 11, 14 }, { t.pixel(0, 0) })
    assert.same({ 23, 22, 21, 24 }, { t.pixel(1, 0) })
    assert.same({ 43, 42, 41, 44 }, { t.pixel(0, 1) })
    assert.same({ 63, 62, 61, 64 }, { t.pixel(2, 1) })
    assert.equals(64, t.alpha(2, 1))
  end)

  it("reads the width and height little-endian", function()
    local t = tga.parse(header({ width = 300, height = 1 }) .. ("\0"):rep(300 * 4))
    assert.equals(300, t.width)
    assert.equals(1, t.height)
  end)

  it("raises for a pixel out of range", function()
    local t = tga.parse(header({ width = 2, height = 2 }) .. ("\0"):rep(16))
    for _, xy in ipairs({ { 2, 0 }, { 0, 2 }, { -1, 0 }, { 0, -1 } }) do
      local ok, err = pcall(t.pixel, xy[1], xy[2])
      assert.is_false(ok)
      assert.matches("out of range", tostring(err))
    end
  end)

  it("raises for a file shorter than its pixels or its header", function()
    local ok, err = pcall(tga.parse, header({ width = 2, height = 2 }) .. ("\0"):rep(15))
    assert.is_false(ok)
    assert.matches("shorter than its pixels", tostring(err))
    ok, err = pcall(tga.parse, ("\0"):rep(17))
    assert.is_false(ok)
    assert.matches("shorter than a header", tostring(err))
  end)
end)
