local _, ns = ...

-- Small helpers, after LevelingAdvisor's Core/Util.lua.
--   Util.trim(s)              s without leading and trailing whitespace (nil stays nil)
--   Util.fold(s)              s in lower case for matching, UTF-8 aware (nil for a non-string)
--   Util.call(fn, ...)        fn's results, or nil when fn is not a function or throws
--   Util.method(obj, name, ...)  obj:name(...) the same way, also nil when the lookup throws
--   Util.rgb(hex)             "rrggbb" (six hex digits, no #) as three numbers from 0 to 1,
--                             for SetTextColor; nil for anything else
-- The wrappers swallow errors: nothing is forwarded to the error handler.
local Util = {}
ns.Util = Util

-- Linear in the length of s: the one-pattern form ("^%s*(.-)%s*$") retries the trailing
-- %s* from every position of a long run of whitespace.
function Util.trim(s)
  if type(s) ~= "string" then return nil end
  if not s:find("%S") then return "" end
  return (s:match("^%s*(.*%S)"))
end

local function unwrap(ok, ...)
  if ok then return ... end
  return nil
end

function Util.call(fn, ...)
  if type(fn) ~= "function" then return nil end
  return unwrap(pcall(fn, ...))
end

function Util.method(obj, name, ...)
  if type(obj) ~= "table" then return nil end
  local ok, fn = pcall(function() return obj[name] end)
  if not ok or type(fn) ~= "function" then return nil end
  return unwrap(pcall(fn, obj, ...))
end

-- Two-byte UTF-8 capitals -> small letters: Latin-1 À–Þ (not ×) -> à–þ (C3 80–9E ->
-- C3 A0–BE), Cyrillic Ѐ–Џ (Ё) -> ѐ–џ (ё) (D0 80–8F -> D1 90–9F), А–П -> а–п (D0 90–9F ->
-- D0 B0–BF), Р–Я -> р–я (D0 A0–AF -> D1 80–8F). Anything else is kept as it is.
local function foldPair(lead, cont)
  local x, y = lead:byte(), cont:byte()
  if x == 0xC3 then
    if y <= 0x9E and y ~= 0x97 then return string.char(0xC3, y + 0x20) end
  elseif y <= 0x8F then
    return string.char(0xD1, y + 0x10)
  elseif y <= 0x9F then
    return string.char(0xD0, y + 0x20)
  elseif y <= 0xAF then
    return string.char(0xD1, y - 0x20)
  end
  return nil
end

-- string.lower (ASCII) plus the Latin-1 and Cyrillic capitals of the client
-- languages (string.lower leaves every byte over 127 alone). Other text (CJK,
-- other scripts) is unchanged, byte for byte.
function Util.fold(s)
  if type(s) ~= "string" then return nil end
  return (string.lower(s):gsub("([\195\208])([\128-\191])", foldPair))
end

function Util.rgb(hex)
  if type(hex) ~= "string" or not hex:match("^%x%x%x%x%x%x$") then return nil end
  return tonumber(hex:sub(1, 2), 16) / 255, tonumber(hex:sub(3, 4), 16) / 255, tonumber(hex:sub(5, 6), 16) / 255
end
