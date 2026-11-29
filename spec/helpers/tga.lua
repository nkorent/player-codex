-- Reads an uncompressed TGA (spec/addon/media_spec.lua, spec/tools/*): the 18-byte header
-- of the Truevision TGA 2.0 spec and the pixels, so specs check real bytes.
--   tga.read(path) -> t, or raises when the file is shorter than its header says
--   tga.parse(bytes) -> t
--     t.idLength, t.colorMapType, t.imageType, t.colorMapFirst, t.colorMapLength,
--     t.colorMapDepth, t.xOrigin, t.yOrigin, t.width, t.height, t.bpp, t.descriptor
--     t.size          the byte count
--     t.pixel(x, y)   r, g, b, a of the pixel x across, y down from the top-left
--                     (0-based), for a 32-bit top-left image: BGRA at 18 + idLength +
--                     (y * width + x) * 4
--     t.alpha(x, y)   its alpha
local M = {}

local function u16(s, at) return s:byte(at) + 256 * s:byte(at + 1) end

function M.parse(s)
  assert(#s >= 18, "tga: shorter than a header")
  local t = {
    idLength = s:byte(1), colorMapType = s:byte(2), imageType = s:byte(3),
    colorMapFirst = u16(s, 4), colorMapLength = u16(s, 6), colorMapDepth = s:byte(8),
    xOrigin = u16(s, 9), yOrigin = u16(s, 11), width = u16(s, 13), height = u16(s, 15),
    bpp = s:byte(17), descriptor = s:byte(18), size = #s,
  }
  local base = 18 + t.idLength
  assert(#s >= base + t.width * t.height * 4, "tga: shorter than its pixels")
  function t.pixel(x, y)
    assert(x >= 0 and x < t.width and y >= 0 and y < t.height, "tga: pixel out of range")
    local at = base + (y * t.width + x) * 4
    local b, g, r, a = s:byte(at + 1, at + 4)
    return r, g, b, a
  end
  function t.alpha(x, y)
    return select(4, t.pixel(x, y))
  end
  return t
end

function M.read(path)
  local f = assert(io.open(path, "rb"))
  local s = f:read("*a")
  f:close()
  return M.parse(s)
end

return M
