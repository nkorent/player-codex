local _, ns = ...

-- Format (DR-003): the text and colour helpers the windows and tooltips share. Pure: no
-- WoW API. Init injects the client's tables; TASK-005's Init passes Guard.CanRead,
-- RAID_CLASS_COLORS, LOCALIZED_CLASS_NAMES_MALE and date.
--
--   Format.Init(opts) -> ok
--       opts.canRead      function(v) -> bool, required (Guard.CanRead): every note field
--                         is vetted with it before any other use
--       opts.classColors  classFile -> colour with r, g, b fields (RAID_CLASS_COLORS)
--       opts.classNames   classFile -> localized class name (LOCALIZED_CLASS_NAMES_MALE)
--       opts.date         function(fmt, t) (date): the calendar date of a timestamp
--     The three tables and date are optional; a value of the wrong type is ignored. Bad
--     opts give false and leave Format unconfigured, as before the first Init: no note
--     field is read, class colours are white and no calendar date is formed.
--   Format.Colors            the secondary text colours, { r, g, b } each (DESIGN.md):
--     SourceInk (the "Player Codex" tooltip line), WarmMuted (details, dates, counts),
--     PlaceholderInk (the empty field's prompt), PreviewInk (list row previews)
--   Format.RelativeDate(ts, now)  "today" under one day (and for a time ahead of now),
--     "%d days ago" under a week, "%d weeks ago" under four weeks, then Date(ts, now);
--     whole elapsed days of 86400 seconds, as Blizzard's FriendsFrame_GetLastOnline
--     counts them. Plural-aware (Locale.plural). nil unless ts and now are finite numbers
--   Format.CompactAge(ts, now)    the same steps in the list's short form: "today",
--     "%dd ago", "%dw ago", then Date(ts, now)
--     Both fall back to weeks for four weeks and older when no date can be formed.
--   Format.Date(ts, now)          "21 Nov", or "21 Nov 2025" when ts is not in now's year
--     (or now is unknown); localized month names. nil without date or for a bad ts
--   Format.Details(note)          "Level 60 Orc Warrior · <Iron Horde>": the known level,
--     race and localized class, then the guild in angle brackets; unknown, blank or
--     unreadable fields are left out; "" when none is known. Race, class and guild are
--     escaped (Format.Escape): the result is safe to show as it is
--   Format.ClassColor(classFile)  r, g, b of the class colour; white (1, 1, 1) for an
--     unknown or unreadable class or a colour that is not three numbers from 0 to 1
--   Format.Truncate(text, maxLines, width) -> text, truncated
--     text trimmed, as it wraps at width columns a line: a character takes one column, an
--     East Asian wide or fullwidth one (UAX #11 W, F: CJK, kana, Hangul) two, so a CJK line
--     is as long on screen as a Latin one (TASK-020). Each newline ends a line, a word that
--     passes the width moves to the next line (the spaces at the break belong to no line)
--     and a word longer than a line is split into the characters that fit (at least one; a
--     wide character never crosses the edge). Fits in maxLines lines: the trimmed text and
--     false. Else the text up to the end of line maxLines, then "…" (a full last line gives
--     up a column for it, and the spaces that then end it), and true. Characters are UTF-8
--     characters, never split. nil for a text that is not a string or a maxLines or width
--     that is not a whole number of at least 1.
--     Linear in the length of text (a run of spaces costs no more than any other text).
--   Format.Escape(text) -> text with every "|" doubled, so Blizzard's escape sequences
--     (|c, |H, |T ...) show as text; nil for a non-string. Anything that shows a note's
--     comment (TASK-007/011/012/013) calls Truncate first and Escape on its result:
--     escaping first would count each pipe as two characters and could cut a pair apart.
--     Format.Details escapes race, class and guild itself.
--   Format.Unescape(text) -> text with every "||" turned back into "|", the inverse of
--     Escape: Unescape(Escape(s)) == s for every string. The note window shows the stored
--     comment as Escape(comment) in its edit box and stores Unescape(box text), so the
--     stored comment is the text the player sees; nil for a non-string.
--   Format.Columns(text) -> n  the columns text takes as Truncate counts them (a wide character
--     two, any other one); 0 for a non-string
--   Format.MAX_WORD          12: the letters a custom rating word keeps (Marker.MAX_WORD)
--   Format.CleanWord(s) -> word  a custom rating word as Store keeps it (MARK-009): "" for a
--     non-string. Keeps only whole, well-formed UTF-8 letters: control characters (bytes 0-31
--     and 127), stray continuation bytes, cut-short sequences and bytes no letter starts with
--     are dropped. Leading spaces are skipped, at most MAX_WORD letters are kept (so at most
--     4 x MAX_WORD bytes, for any byte string) and the trailing spaces are trimmed
--   Format.RestrictionName(name)  the short localized name of a locking restriction, as
--     Guard.ActiveRestrictions lists it (Encounter, ChallengeMode, PvPMatch, Map, Chat):
--     "boss encounter", "Mythic+ dungeon", "PvP match", "restricted area", "chat lockdown";
--     nil for any other value. For the Settings status line and the list's paused strip

local Format = {}
ns.Format = Format

local L, Locale, Util = ns.L, ns.Locale, ns.Util
local floor, huge = math.floor, math.huge

local DAY = 86400 -- SECONDS_PER_DAY, Blizzard_SharedXML/TimeUtil.lua:8
local WEEK_DAYS = 7
local DATE_DAYS = 28 -- from four weeks on, the calendar date
local DOT = " \194\183 " -- " · ", U+00B7
local ELLIPSIS = "\226\128\166" -- "…", U+2026

local function color(hex)
  local r, g, b = Util.rgb(hex)
  return { r = r, g = g, b = b }
end

Format.Colors = {
  SourceInk = color("8f877b"), -- DESIGN.md source-ink
  WarmMuted = color("a39b8f"), -- muted-warm
  PlaceholderInk = color("8f887d"), -- placeholder-ink
  PreviewInk = color("c9c1b2"), -- preview-ink
}

local function refuse() return false end

local canRead, classColors, classNames, dateFn = refuse, nil, nil, nil

function Format.Init(opts)
  canRead, classColors, classNames, dateFn = refuse, nil, nil, nil
  if type(opts) ~= "table" or type(opts.canRead) ~= "function" then return false end
  canRead, dateFn = opts.canRead, opts.date
  if type(opts.classColors) == "table" then classColors = opts.classColors end
  if type(opts.classNames) == "table" then classNames = opts.classNames end
  return true
end

local function finite(n)
  return type(n) == "number" and n > -huge and n < huge
end

---------------------------------------------------------------------------
-- Dates
---------------------------------------------------------------------------
-- date("*t", t), or nil (also without a date function: pcall catches the call).
local function calendar(t)
  if not finite(t) then return nil end
  local ok, c = pcall(dateFn, "*t", t)
  if ok and type(c) == "table" then return c end
  return nil
end

local function shortMonth(m)
  return ({
    L["Jan@@short month name"], L["Feb@@short month name"], L["Mar@@short month name"],
    L["Apr@@short month name"], L["May@@short month name"], L["Jun@@short month name"],
    L["Jul@@short month name"], L["Aug@@short month name"], L["Sep@@short month name"],
    L["Oct@@short month name"], L["Nov@@short month name"], L["Dec@@short month name"],
  })[m]
end

function Format.Date(ts, now)
  local t = calendar(ts)
  local month = t and shortMonth(t.month)
  if not month then return nil end
  local n = calendar(now)
  if n and n.year == t.year then
    return Locale.format("%d %s@@a date: day and short month name", t.day, month)
  end
  return Locale.format("%d %s %d@@a date: day, short month name and year", t.day, month, t.year)
end

-- How long ago ts was, at now: "today"; "days" or "weeks" and the count; "date" and the
-- date (four weeks and older, when one can be formed); nil for bad times.
local function ageOf(ts, now)
  if not finite(ts) or not finite(now) then return nil end
  local days = floor((now - ts) / DAY) -- below 0 for a time ahead of now: today
  if days < 1 then return "today" end
  if days < WEEK_DAYS then return "days", days end
  local date = days >= DATE_DAYS and Format.Date(ts, now)
  if date then return "date", date end
  return "weeks", floor(days / WEEK_DAYS)
end

function Format.RelativeDate(ts, now)
  local kind, v = ageOf(ts, now)
  if kind == "today" then return L["today"] end
  if kind == "days" then return Locale.plural(v, "%d days ago") end
  if kind == "weeks" then return Locale.plural(v, "%d weeks ago") end
  return v
end

function Format.CompactAge(ts, now)
  local kind, v = ageOf(ts, now)
  if kind == "today" then return L["today"] end
  if kind == "days" then return Locale.plural(v, "%dd ago") end
  if kind == "weeks" then return Locale.plural(v, "%dw ago") end
  return v
end

---------------------------------------------------------------------------
-- Details and class colour
---------------------------------------------------------------------------
-- v trimmed when it is readable text with something in it, else nil.
local function known(v)
  local s = canRead(v) and Util.trim(v)
  if s and s ~= "" then return s end
  return nil
end

local function add(list, v)
  if v then list[#list + 1] = v end
end

function Format.Escape(text)
  if type(text) ~= "string" then return nil end
  return (text:gsub("|", "||"))
end
local escape = Format.Escape

function Format.Unescape(text)
  if type(text) ~= "string" then return nil end
  return (text:gsub("||", "|"))
end

Format.MAX_WORD = 12

-- How many continuation bytes (128-191) the UTF-8 letter that starts with lead has; nil for a
-- byte no letter starts with: a control character (0-31, 127), a stray continuation byte,
-- 192, 193 and 245-255.
local function tail(lead)
  if lead >= 32 and lead < 127 then return 0 end
  if lead >= 194 and lead <= 223 then return 1 end
  if lead >= 224 and lead <= 239 then return 2 end
  if lead >= 240 and lead <= 244 then return 3 end
  return nil
end

-- The whole letter that starts at byte i of s, or nil: no letter starts there, or it is cut short.
local function letterAt(s, i)
  local extra = tail(s:byte(i))
  if not extra then return nil end
  for j = i + 1, i + extra do
    local b = s:byte(j)
    if not b or b < 128 or b > 191 then return nil end
  end
  return s:sub(i, i + extra)
end

function Format.CleanWord(s)
  if type(s) ~= "string" then return "" end
  local out, i = {}, 1
  while i <= #s and #out < Format.MAX_WORD do
    local letter = letterAt(s, i)
    if letter == nil then
      i = i + 1 -- dropped: a control character, or a byte that is no whole letter
    else
      i = i + #letter
      if letter ~= " " or #out > 0 then out[#out + 1] = letter end -- no leading spaces
    end
  end
  return Util.trim(table.concat(out))
end

function Format.Details(note)
  if type(note) ~= "table" then return "" end
  local head = {}
  local level = note.level
  if canRead(level) and type(level) == "number" and level >= 1 and level % 1 == 0 then
    add(head, Locale.format("Level %d", level))
  end
  add(head, escape(known(note.race)))
  local file = known(note.class)
  add(head, escape(file and classNames and known(classNames[file])))
  local parts = {}
  if #head > 0 then parts[1] = table.concat(head, " ") end
  local guild = known(note.guild)
  if guild then parts[#parts + 1] = "<" .. escape(guild) .. ">" end
  return table.concat(parts, DOT)
end

local function unit(v)
  return type(v) == "number" and v >= 0 and v <= 1
end

function Format.ClassColor(classFile)
  local c = canRead(classFile) and classColors and classColors[classFile]
  if type(c) == "table" and unit(c.r) and unit(c.g) and unit(c.b) then return c.r, c.g, c.b end
  return 1, 1, 1
end

---------------------------------------------------------------------------
-- Truncate
---------------------------------------------------------------------------
local function whole(n)
  return type(n) == "number" and n >= 1 and n % 1 == 0
end

-- The characters of s: each byte that is not a UTF-8 continuation byte starts one.
-- East Asian Wide and Fullwidth (UAX #11 W, F): CJK ideographs, kana, Hangul, fullwidth forms.
-- Such a character takes two columns of a line: the client draws it about twice as wide as a
-- Latin letter (TASK-020).
local function wide(cp)
  return (cp >= 0x1100 and cp <= 0x115F) or (cp >= 0x2E80 and cp <= 0x303E) or (cp >= 0x3041 and cp <= 0x33FF)
    or (cp >= 0x3400 and cp <= 0x4DBF) or (cp >= 0x4E00 and cp <= 0x9FFF) or (cp >= 0xA000 and cp <= 0xA4CF)
    or (cp >= 0xAC00 and cp <= 0xD7A3) or (cp >= 0xF900 and cp <= 0xFAFF) or (cp >= 0xFE30 and cp <= 0xFE4F)
    or (cp >= 0xFF00 and cp <= 0xFF60) or (cp >= 0xFFE0 and cp <= 0xFFE6) or (cp >= 0x20000 and cp <= 0x3FFFD)
end

-- The columns of the character at byte i of s (each byte that is not a UTF-8 continuation byte
-- starts one), and the byte after it.
local function step(s, i)
  local b, j = s:byte(i), i + 1
  while j <= #s and s:byte(j) >= 128 and s:byte(j) < 192 do j = j + 1 end
  if b < 0xE0 or j - i < 3 then return 1, j end
  local cp = b % (b >= 0xF0 and 8 or 16)
  for k = i + 1, j - 1 do cp = cp * 64 + s:byte(k) % 64 end
  return wide(cp) and 2 or 1, j
end

local function colLen(s)
  local n, i, c = 0, 1, 0
  while i <= #s do
    c, i = step(s, i)
    n = n + c
  end
  return n
end

-- The byte where the characters of s from byte `from` that fit in n columns end (from - 1 for
-- none), and the columns they take; atLeastOne: one character even when it does not fit.
local function colsEnd(s, from, n, atLeastOne)
  local i, used = from, 0
  while i <= #s do
    local c, j = step(s, i)
    if used + c > n and not (atLeastOne and i == from) then break end
    used, i = used + c, j
  end
  return i - 1, used
end

-- s up to byte cut, then the ellipsis. A full last line (col columns from byte lineStart)
-- gives up its last column for it, and the spaces that then end it.
local function cutAt(s, cut, col, width, lineStart)
  if col >= width then cut = colsEnd(s, lineStart, width - 1) end
  while s:byte(cut) == 32 do cut = cut - 1 end
  return s:sub(1, cut) .. ELLIPSIS, true
end

-- Each word of par as gapAt, at, stop: the byte its leading spaces start at, its first
-- byte and the byte after it. One scan forward, where a "() *()[^ ]+()" pattern retries
-- from every byte of a run of spaces.
local function words(par)
  local pos = 1
  return function()
    local at, last = par:find("[^ ]+", pos)
    if not at then return nil end
    local gapAt = pos
    pos = last + 1
    return gapAt, at, pos
  end
end

function Format.Columns(text)
  if type(text) ~= "string" then return 0 end
  return colLen(text)
end

function Format.Truncate(text, maxLines, width)
  if type(text) ~= "string" or not whole(maxLines) or not whole(width) then return nil end
  local s = Util.trim(text)
  -- the line being filled, its characters, the byte the kept text ends at, its first byte
  local line, col, cut, lineStart = 1, 0, 0, 1
  for par, after in (s .. "\n"):gmatch("([^\n]*)()\n") do
    local parStart = after - #par
    if parStart > 1 then
      if line == maxLines then return cutAt(s, cut, col, width, lineStart) end
      line, col, cut, lineStart = line + 1, 0, parStart - 1, parStart
    end
    for gapAt, at, stop in words(par) do
      local gap, len = at - gapAt, colLen(par:sub(at, stop - 1))
      if col + gap + len <= width then
        col = col + gap + len
      else
        if col > 0 then
          if line == maxLines then return cutAt(s, cut, col, width, lineStart) end
          line = line + 1
        end
        lineStart = parStart + at - 1
        while len > width do
          local taken
          cut, taken = colsEnd(s, lineStart, width, true)
          if line == maxLines then return cutAt(s, cut, width, width, lineStart) end
          line, lineStart, len = line + 1, cut + 1, len - taken
        end
        col = len
      end
      cut = parStart + stop - 2
    end
  end
  return s, false
end

-- Guard's own names (never a value from the game), looked up at call time.
local RESTRICTIONS = {
  Encounter = function() return L["boss encounter"] end,
  ChallengeMode = function() return L["Mythic+ dungeon"] end,
  PvPMatch = function() return L["PvP match"] end,
  Map = function() return L["restricted area"] end,
  Chat = function() return L["chat lockdown"] end,
}

function Format.RestrictionName(name)
  local get = RESTRICTIONS[name]
  if get then return get() end
  return nil
end
