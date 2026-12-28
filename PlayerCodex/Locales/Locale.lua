local _, ns = ...

-- Locale core, after LevelingAdvisor's Core/Locale.lua. English strings are the
-- keys: ns.L["Codex Note"] returns the translation for the active client locale,
-- or the key itself.
--
--   Locale.client             the client's own code (GetLocale, read once at load;
--                             missing or failing GetLocale is enUS)
--   Locale.code               its table code: enUS, deDE, frFR, es (esES and esMX
--                             share it), itIT, ptBR, ruRU, koKR, zhTW, zhCN
--   ns.L[key]                 the translation when it is a non-empty string, else
--                             the key; writes are ignored
--   Locale.format(key, ...)   translated string.format; translations may use
--                             positional placeholders (%1$s, %2$d, %1$.1f), which
--                             WoW's string.format supports and LuaJIT's does not
--   Locale.plural(n, key)     key is the English "other" form ("%d notes"); picks
--                             the form by the active code's plural rule and fills
--                             %d with Locale.number(n)
--   Locale.plural(n, key, ...)  a key with more than the count ('%d notes for "%s"'):
--                             picks the form for n and formats it with the
--                             arguments as Locale.format does (positional %N$ too).
--                             The caller passes the count in its place:
--                             Locale.number(n) to group it, or n as it is
--
-- Context: a key may end in "@@<note>" ("Level %s@@a level range") so that two
-- texts that read the same in English are two keys. The note is for translators;
-- it is never shown (an untranslated key shows the text before "@@").
--   Locale.register(code, t)  merge t when code is the active table code or the
--                             client's own code ("es" and "esMX" on esMX), else ignore
--   Locale.number(n)          n rounded, through BreakUpLargeNumbers when it exists,
--                             else "7,030"
--   Locale.bare(key)          key without its "@@" context
--   Locale._resolve(locale)   client code -> table code
--   Locale._use(client)       TEST ONLY: switch the client code and clear all
--                             registered translations
local Locale = {}
ns.Locale = Locale

local CODES = {
  deDE = "deDE", frFR = "frFR", esES = "es", esMX = "es", itIT = "itIT", ptBR = "ptBR",
  ruRU = "ruRU", koKR = "koKR", zhTW = "zhTW", zhCN = "zhCN",
}

function Locale._resolve(locale)
  return CODES[locale] or "enUS"
end

-- The English forms of every plural key (the key is the "other" form).
Locale.ENGLISH_PLURALS = {
  ["%d notes"] = { one = "%d note", other = "%d notes" },
  -- 1.5.0 (TASK-058): guild sync
  ["Share the %d notes shown with your guild?"] = { one = "Share the %d note shown with your guild?",
    other = "Share the %d notes shown with your guild?" },
  ["Stop sharing the %d notes shown with your guild?"] = { one = "Stop sharing the %d note shown with your guild?",
    other = "Stop sharing the %d notes shown with your guild?" },
  ["%d from your guild"] = { one = "%d from your guild", other = "%d from your guild" },
  ["%d days ago"] = { one = "%d day ago", other = "%d days ago" },
  ["%d weeks ago"] = { one = "%d week ago", other = "%d weeks ago" },
  ["%dd ago"] = { one = "%dd ago", other = "%dd ago" },
  ["%dw ago"] = { one = "%dw ago", other = "%dw ago" },
  ["%d notes found in %s"] = { one = "%d note found in %s", other = "%d notes found in %s" },
  ["Found %d notes in %s."] = { one = "Found %d note in %s.", other = "Found %d notes in %s." },
  ["%d will be imported."] = { one = "%d will be imported.", other = "%d will be imported." },
  ["%d you already have will be skipped."] = { one = "%d you already have will be skipped.",
    other = "%d you already have will be skipped." },
  ["%d you rate better: you choose."] = { one = "%d you rate better: you choose.", other = "%d you rate better: you choose." },
  ["Nothing new to import. All %d notes are already in your codex."] = {
    one = "Nothing new to import. Your %d note is already in your codex.",
    other = "Nothing new to import. All %d notes are already in your codex." },
  ["Imported %d notes."] = { one = "Imported %d note.", other = "Imported %d notes." },
  ["Skipped %d."] = { one = "Skipped %d.", other = "Skipped %d." },
  ["%d duplicates will be skipped."] = { one = "%d duplicate will be skipped.", other = "%d duplicates will be skipped." },
  ["%d unreadable entries will be skipped."] = { one = "%d unreadable entry will be skipped.",
    other = "%d unreadable entries will be skipped." },
  ["%d from other players will be skipped."] = { one = "%d from another player will be skipped.",
    other = "%d from other players will be skipped." },
  ["%d ignored players without a note will be skipped."] = { one = "%d ignored player without a note will be skipped.",
    other = "%d ignored players without a note will be skipped." },
  ["and %d more"] = { one = "and %d more", other = "and %d more" },
  -- 1.3.0 (TASK-053): sharing
  ["Found %d notes from %s."] = { one = "Found %d note from %s.", other = "Found %d notes from %s." },
  ["Share %d notes with which player?"] = { one = "Share %d note with which player?",
    other = "Share %d notes with which player?" },
  ["%s shares %d notes with you."] = { one = "%s shares %d note with you.", other = "%s shares %d notes with you." },
  ["Delete the %d notes you received from %s on %s?"] = { one = "Delete the %d note you received from %s on %s?",
    other = "Delete the %d notes you received from %s on %s?" },
  ["Share %d notes with:"] = { one = "Share %d note with:", other = "Share %d notes with:" },
  ["%s, %s: %d notes"] = { one = "%s, %s: %d note", other = "%s, %s: %d notes" },
}

local translations = {}

-- The shown text of an untranslated key: without its "@@" context.
local function bare(key)
  local at = type(key) == "string" and key:find("@@", 1, true)
  return at and key:sub(1, at - 1) or key
end
Locale.bare = bare

ns.L = setmetatable({}, {
  __index = function(_, key)
    local v = translations[key]
    if type(v) == "string" and v ~= "" then return v end
    return bare(key)
  end,
  __newindex = function() end,
})

local function clientLocale()
  if type(GetLocale) ~= "function" then return nil end
  local ok, v = pcall(GetLocale)
  return ok and v or nil
end

function Locale._use(client)
  Locale.client = client or "enUS"
  Locale.code = Locale._resolve(client)
  translations = {}
end

Locale._use(clientLocale())

function Locale.register(code, tbl)
  if (code ~= Locale.code and code ~= Locale.client) or type(tbl) ~= "table" then return end
  for k, v in pairs(tbl) do translations[k] = v end
end

---------------------------------------------------------------------------
-- Numbers
---------------------------------------------------------------------------
-- Rounded to a whole number first (BreakUpLargeNumbers keeps decimals below
-- 1,000 and leaves negative numbers ungrouped).
function Locale.number(n)
  n = math.floor((tonumber(n) or 0) + 0.5)
  local sign = n < 0 and "-" or ""
  if type(BreakUpLargeNumbers) == "function" then
    local ok, s = pcall(BreakUpLargeNumbers, math.abs(n))
    if ok and s ~= nil then return sign .. tostring(s) end
  end
  local out = string.format("%d", math.abs(n)):reverse():gsub("(%d%d%d)", "%1,"):reverse()
  if out:sub(1, 1) == "," then out = out:sub(2) end
  return sign .. out
end

---------------------------------------------------------------------------
-- Format with positional placeholders
---------------------------------------------------------------------------
-- Expands a format by hand, one conversion at a time through string.format:
-- positional %N$ conversions, plain ones in order, and a %d given a string (a
-- count from Locale.number, "1,234") printed as it is.
local SPEC = "[%-%+ #0]*%d*%.?%d*" -- flags, width and precision of a conversion
local function expand(fmt, args)
  local out, i, len, nextArg = {}, 1, #fmt, 1
  while i <= len do
    local at = fmt:find("%", i, true)
    if not at then
      out[#out + 1] = fmt:sub(i)
      break
    end
    if at > i then out[#out + 1] = fmt:sub(i, at - 1) end
    if fmt:sub(at + 1, at + 1) == "%" then
      out[#out + 1] = "%"
      i = at + 2
    else
      local _, stop, idx, spec, conv = fmt:find("^%%(%d+)%$(" .. SPEC .. ")(%a)", at)
      if stop then
        idx = tonumber(idx)
      else
        _, stop, spec, conv = fmt:find("^%%(" .. SPEC .. ")(%a)", at)
        idx, nextArg = nextArg, nextArg + 1
      end
      if not conv then error("invalid conversion in format: " .. fmt, 3) end
      local arg = args[idx]
      if conv == "d" and type(arg) == "string" then conv = "s" end
      out[#out + 1] = string.format("%" .. spec .. conv, arg)
      i = stop + 1
    end
  end
  return table.concat(out)
end

-- string.format, or expand when the format has positional conversions.
local function format(fmt, ...)
  if not fmt:find("%%%d+%$") then return string.format(fmt, ...) end
  return expand(fmt, { ... })
end

function Locale.format(key, ...)
  return format(ns.L[key], ...)
end

---------------------------------------------------------------------------
-- Plurals
---------------------------------------------------------------------------
-- The CLDR form of n for a table code.
local function rule(code, n)
  if code == "ruRU" then
    local m10, m100 = n % 10, n % 100
    if m10 == 1 and m100 ~= 11 then return "one" end
    if m10 >= 2 and m10 <= 4 and (m100 < 12 or m100 > 14) then return "few" end
    return "many"
  elseif code == "frFR" or code == "ptBR" then
    return (n == 0 or n == 1) and "one" or "other"
  elseif code == "koKR" or code == "zhTW" or code == "zhCN" then
    return "other"
  end
  return n == 1 and "one" or "other"
end

local function pluralText(n, key)
  local forms = translations[key]
  if type(forms) == "table" then
    local text = forms[rule(Locale.code, n)] or forms.other or forms.many or forms.one
    if text then return text end
  elseif type(forms) == "string" and forms ~= "" then
    return forms
  end
  local en = Locale.ENGLISH_PLURALS[key]
  return en and en[n == 1 and "one" or "other"] or bare(key)
end

function Locale.plural(n, key, ...)
  n = tonumber(n) or 0
  local text = pluralText(n, key)
  if select("#", ...) > 0 then return expand(text, { ... }) end
  return (text:gsub("%%d", (Locale.number(n):gsub("%%", "%%%%")), 1))
end
