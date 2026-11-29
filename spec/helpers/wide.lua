-- The East Asian Wide and Fullwidth ranges (Unicode UAX #11, W and F) that Format.Truncate
-- (TASK-020: two columns) and the fake client's text model (spec/helpers/text.lua: one font
-- height of advance) count as wide, as literals both are checked against:
--   wide.RANGES  { first, last } of each range: Hangul Jamo, CJK radicals and punctuation, kana
--                and CJK symbols, CJK Extension A, CJK unified ideographs, Yi, Hangul
--                syllables, CJK compatibility ideographs, CJK compatibility forms, fullwidth
--                forms, fullwidth signs, CJK Extensions B and on (planes 2 and 3)
--   wide.NARROW  a code point just outside each range edge whose neighbour is in no range
--                (UAX #11 N, Na or H there)
--   wide.utf8(cp) the UTF-8 bytes of cp
local M = {}

M.RANGES = {
  { 0x1100, 0x115F }, { 0x2E80, 0x303E }, { 0x3041, 0x33FF }, { 0x3400, 0x4DBF }, { 0x4E00, 0x9FFF },
  { 0xA000, 0xA4CF }, { 0xAC00, 0xD7A3 }, { 0xF900, 0xFAFF }, { 0xFE30, 0xFE4F }, { 0xFF00, 0xFF60 },
  { 0xFFE0, 0xFFE6 }, { 0x20000, 0x3FFFD },
}

M.NARROW = { 0x10FF, 0x1160, 0x2E7F, 0x303F, 0x3040, 0x4DC0, 0x4DFF, 0xA4D0, 0xABFF, 0xD7A4, 0xF8FF, 0xFB00,
  0xFE2F, 0xFEFF, 0xFF61, 0xFFDF, 0xFFE7, 0x1FFFF, 0x3FFFE }

function M.utf8(cp)
  if cp < 0x80 then return string.char(cp) end
  if cp < 0x800 then return string.char(0xC0 + math.floor(cp / 64), 0x80 + cp % 64) end
  if cp < 0x10000 then
    return string.char(0xE0 + math.floor(cp / 4096), 0x80 + math.floor(cp / 64) % 64, 0x80 + cp % 64)
  end
  return string.char(0xF0 + math.floor(cp / 262144), 0x80 + math.floor(cp / 4096) % 64,
    0x80 + math.floor(cp / 64) % 64, 0x80 + cp % 64)
end

return M
