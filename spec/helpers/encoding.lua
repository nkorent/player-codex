-- A faithful subset of C_EncodingUtil (EncodingUtilDocumentation.lua, Forever 1.60.1 = live 12.x; TASK-058)
-- for the guild sync, in plain Lua so it runs under busted.
--   M.SerializeCBOR(value) -> string  RFC 8949: nil, booleans, integers (major 0/1), other numbers as
--       doubles (0xfb), strings as text (major 3), tables with keys 1..n as arrays (major 4), any other
--       table as a map (major 5; an empty table is a map). A function, userdata, thread, NaN, infinity or
--       a table that holds itself raises, as the real one does without ignoreSerializationErrors.
--   M.DeserializeCBOR(source) -> value  the same subset, plus byte strings (major 2) and half and single
--       floats (0xf9, 0xfa); anything malformed, cut short, followed by extra bytes or nested past 64 raises
--       "Failed to deserialize CBOR".
--   M.CompressString(source) -> string  "PB", the length (4 bytes, big-endian), PackBits of source, then a
--       checksum (4 bytes): repeated bytes shrink (an expanding payload is real), others grow by 1/128.
--   M.DecompressString(source) -> string  the reverse; a bad header, length or checksum raises
--       "Decompression failed" (the real method's failure mode is for the in-game probe: the fake's knob
--       fake.decompressNil makes it return nil instead).
local M = {}

local byte, char, concat, floor = string.byte, string.char, table.concat, math.floor
local huge = math.huge

local function be(n, bytes)
  local out = {}
  for i = bytes, 1, -1 do
    out[i] = char(n % 256)
    n = floor(n / 256)
  end
  return concat(out)
end

local function head(major, n)
  local m = major * 32
  if n < 24 then return char(m + n) end
  if n < 256 then return char(m + 24) .. be(n, 1) end
  if n < 65536 then return char(m + 25) .. be(n, 2) end
  if n < 4294967296 then return char(m + 26) .. be(n, 4) end
  return char(m + 27) .. be(n, 8)
end

-- An IEEE 754 double, big-endian, for a finite number.
local function double(x)
  local sign = 0
  if x < 0 or (x == 0 and 1 / x < 0) then sign, x = 1, -x end
  local mant, exp
  if x == 0 then
    mant, exp = 0, 0
  else
    local m, e = math.frexp(x) -- x = m * 2^e, 0.5 <= m < 1
    exp = e + 1022
    if exp <= 0 then -- subnormal
      mant = m * 2 ^ (52 + exp)
      exp = 0
    else
      mant = (m * 2 - 1) * 2 ^ 52
    end
  end
  local hi = sign * 2 ^ 31 + exp * 2 ^ 20 + floor(mant / 2 ^ 32)
  local lo = mant % 2 ^ 32
  return be(hi, 4) .. be(lo, 4)
end

local function isArray(t)
  local n = 0
  for _ in pairs(t) do n = n + 1 end
  if n == 0 then return false, 0 end
  for i = 1, n do
    if t[i] == nil then return false, n end
  end
  return true, n
end

local function encode(v, out, seen)
  local kind = type(v)
  if v == nil then
    out[#out + 1] = char(0xf6)
  elseif kind == "boolean" then
    out[#out + 1] = char(v and 0xf5 or 0xf4)
  elseif kind == "number" then
    if v ~= v or v == huge or v == -huge then error("Cannot serialize a non-finite number", 0) end
    if v % 1 == 0 and v >= -2 ^ 53 and v <= 2 ^ 53 then
      if v >= 0 then out[#out + 1] = head(0, v) else out[#out + 1] = head(1, -1 - v) end
    else
      out[#out + 1] = char(0xfb) .. double(v)
    end
  elseif kind == "string" then
    out[#out + 1] = head(3, #v)
    out[#out + 1] = v
  elseif kind == "table" then
    if seen[v] then error("Cannot serialize a table that holds itself", 0) end
    seen[v] = true
    local array, n = isArray(v)
    if array then
      out[#out + 1] = head(4, n)
      for i = 1, n do encode(v[i], out, seen) end
    else
      out[#out + 1] = head(5, n)
      for k, x in pairs(v) do
        encode(k, out, seen)
        encode(x, out, seen)
      end
    end
    seen[v] = nil
  else
    error("Cannot serialize a value of type " .. kind, 0)
  end
end

function M.SerializeCBOR(v)
  local out = {}
  encode(v, out, {})
  return concat(out)
end

local FAIL = "Failed to deserialize CBOR"

local function uint(s, pos, bytes)
  if pos + bytes - 1 > #s then error(FAIL, 0) end
  local n = 0
  for i = pos, pos + bytes - 1 do n = n * 256 + byte(s, i) end
  return n, pos + bytes
end

local function half(h)
  local sign = h >= 0x8000 and -1 or 1
  local exp, mant = floor(h / 1024) % 32, h % 1024
  if exp == 0 then return sign * mant * 2 ^ -24 end
  if exp == 31 then return mant == 0 and sign * huge or 0 / 0 end
  return sign * (1 + mant / 1024) * 2 ^ (exp - 15)
end

local function single(b)
  local sign = b >= 2 ^ 31 and -1 or 1
  local exp, mant = floor(b / 2 ^ 23) % 256, b % 2 ^ 23
  if exp == 0 then return sign * mant * 2 ^ -149 end
  if exp == 255 then return mant == 0 and sign * huge or 0 / 0 end
  return sign * (1 + mant / 2 ^ 23) * 2 ^ (exp - 127)
end

local function dbl(hi, lo)
  local sign = hi >= 2 ^ 31 and -1 or 1
  local exp = floor(hi / 2 ^ 20) % 2048
  local mant = (hi % 2 ^ 20) * 2 ^ 32 + lo
  if exp == 0 then return sign * mant * 2 ^ -1074 end
  if exp == 2047 then return mant == 0 and sign * huge or 0 / 0 end
  return sign * (1 + mant / 2 ^ 52) * 2 ^ (exp - 1023)
end

local decode
local function argument(s, pos, info)
  if info < 24 then return info, pos end
  if info == 24 then return uint(s, pos, 1) end
  if info == 25 then return uint(s, pos, 2) end
  if info == 26 then return uint(s, pos, 4) end
  if info == 27 then return uint(s, pos, 8) end
  error(FAIL, 0)
end

function decode(s, pos, depth)
  if depth > 64 or pos > #s then error(FAIL, 0) end
  local b = byte(s, pos)
  local major, info = floor(b / 32), b % 32
  pos = pos + 1
  if major == 7 then
    if info == 20 then return false, pos end
    if info == 21 then return true, pos end
    if info == 22 or info == 23 then return nil, pos end
    if info == 25 then local h; h, pos = uint(s, pos, 2); return half(h), pos end
    if info == 26 then local w; w, pos = uint(s, pos, 4); return single(w), pos end
    if info == 27 then
      local hi, lo
      hi, pos = uint(s, pos, 4)
      lo, pos = uint(s, pos, 4)
      return dbl(hi, lo), pos
    end
    error(FAIL, 0)
  end
  local n
  n, pos = argument(s, pos, info)
  if major == 0 then return n, pos end
  if major == 1 then return -1 - n, pos end
  if major == 2 or major == 3 then
    if pos + n - 1 > #s then error(FAIL, 0) end
    return s:sub(pos, pos + n - 1), pos + n
  end
  if major == 4 then
    if n > #s then error(FAIL, 0) end
    local t = {}
    for i = 1, n do t[i], pos = decode(s, pos, depth + 1) end
    return t, pos
  end
  if major == 5 then
    if n > #s then error(FAIL, 0) end
    local t = {}
    for _ = 1, n do
      local k, v
      k, pos = decode(s, pos, depth + 1)
      v, pos = decode(s, pos, depth + 1)
      if k == nil or k ~= k then error(FAIL, 0) end
      t[k] = v
    end
    return t, pos
  end
  error(FAIL, 0) -- major 6 (tags) is not in the subset
end

function M.DeserializeCBOR(s)
  if type(s) ~= "string" or s == "" then error(FAIL, 0) end
  local v, pos = decode(s, 1, 0)
  if pos ~= #s + 1 then error(FAIL, 0) end
  return v
end

local function checksum(s)
  local a, b = 1, 0
  for i = 1, #s do
    a = (a + byte(s, i)) % 65521
    b = (b + a) % 65521
  end
  return b * 65536 + a
end

-- PackBits: a header n of 0..127 copies the next n + 1 bytes; 129..255 repeats the next byte 257 - n times.
local function pack(s)
  local out, i, len = {}, 1, #s
  while i <= len do
    local j = i
    while j < len and j - i < 127 and byte(s, j + 1) == byte(s, i) do j = j + 1 end
    if j > i then
      out[#out + 1] = char(257 - (j - i + 1)) .. s:sub(i, i)
      i = j + 1
    else
      local k = i
      while k < len and k - i < 127 and byte(s, k + 1) ~= byte(s, k) do k = k + 1 end
      if k < len and k > i and byte(s, k + 1) == byte(s, k) then k = k - 1 end
      out[#out + 1] = char(k - i) .. s:sub(i, k)
      i = k + 1
    end
  end
  return concat(out)
end

local function unpack(s, want)
  local out, i, len, size = {}, 1, #s, 0
  while i <= len do
    local n = byte(s, i)
    if n < 128 then
      if i + n + 1 > len then error("Decompression failed", 0) end
      out[#out + 1] = s:sub(i + 1, i + n + 1)
      size = size + n + 1
      i = i + n + 2
    elseif n > 128 then
      if i + 1 > len then error("Decompression failed", 0) end
      out[#out + 1] = s:sub(i + 1, i + 1):rep(257 - n)
      size = size + 257 - n
      i = i + 2
    else
      i = i + 1
    end
    if size > want then error("Decompression failed", 0) end
  end
  return concat(out)
end

function M.CompressString(s)
  if type(s) ~= "string" then error("bad argument #1 to 'CompressString'", 0) end
  return "PB" .. be(#s, 4) .. pack(s) .. be(checksum(s), 4)
end

function M.DecompressString(s)
  if type(s) ~= "string" or #s < 10 or s:sub(1, 2) ~= "PB" then error("Decompression failed", 0) end
  local want = uint(s, 3, 4)
  local out = unpack(s:sub(7, #s - 4), want)
  if #out ~= want or uint(s, #s - 3, 4) ~= checksum(out) then error("Decompression failed", 0) end
  return out
end

return M
