-- The fake client's text model (TASK-020, plan D1): how wide and how tall a string is drawn,
-- in the font object's height for the client's alphabet (Fonts.xml). A stated model:
--   text.FONTS, text.alphabet(locale), text.size(font, locale)  (raises for an unknown font)
--   text.width(s, size)  the widest line, unwrapped
--   text.lines(s, size, width, wrap) -> { widths }  wrapped at width (nil: no limit) unless
--                 wrap is false; raises for a width of 0 or less
--   text.unbreakable(s, size)  the widest run wrapping cannot split: a word between spaces, or
--                 one wide character
--   text.isWide(cp)  UAX #11 W or F
-- The parts and where they come from:
--   height   per font object and alphabet, Fonts.xml / FontStyles.xml (cited at M.FONTS)
--   alphabet koKR korean, zhCN simplifiedchinese, zhTW traditionalchinese, ruRU russian,
--            any other locale roman (the alphabets Fonts.xml names; the choice is C side)
--   advance  a wide character is 1.0 x the height, any other 0.55 x (TASK-020's estimate of
--            Friz Quadrata's average; calibrated in game, TASK-021 checklist)
--   lines    a line is the font height (GetLineHeight); n lines take n x height plus
--            (n - 1) x spacing. TASK-020 asked for 1.25 x the size: Blizzard's own layout
--            counts the font height plus explicit spacing (GameTooltip_InsertFrame steps
--            Round(GetLineHeight()) + 2, SharedTooltipTemplates.lua:203-221; TitleText at
--            y -5 of a 20-high container holds GameFontNormal's 15 in zhCN,
--            SharedUIPanelTemplates.xml:600-616), and 1.25 x made that title overflow.
--            The pessimism lives in the pseudo-locales instead (spec/helpers/pseudo.lua)
--   escapes  |cAARRGGBB and |r draw nothing, || is one glyph, |T path:h[:w]|t is w (else
--            h) wide with h 0 the font height, |H data|h text|h draws text, |n and "\n"
--            end a line
--   wrapping at spaces and between two wide characters; a word wider than the line is
--            cut at the edge
local M = { ADVANCE = 0.55, WIDE_ADVANCE = 1.0 }
-- A line holds what is at most this much wider than it: a width that comes from anchors
-- (right - left) differs from the same text's measured width in the last bits.
local SLACK = 1e-6

local function heights(roman, korean, chinese, russian)
  return { roman = roman, korean = korean, simplifiedchinese = chinese, traditionalchinese = chinese, russian = russian }
end
-- Fonts.xml: SystemFont_Shadow_Small :39, Med1 :275, Med3 :435, Large :597, Huge1 :703,
-- GameTooltipHeader :1273, Tooltip_Med :1385; FontStyles.xml :50-317 maps the objects.
local SMALL, MED1, MED3, HUGE = heights(10, 11, 15, 10), heights(12, 12, 15, 12), heights(14, 14, 14, 14),
  heights(20, 20, 20, 20)
M.FONTS = {
  GameFontNormalSmall = SMALL, GameFontHighlightSmall = SMALL, GameFontDisableSmall = SMALL,
  GameFontNormal = MED1, GameFontHighlight = MED1, GameFontDisable = MED1, GameFontHighlightMedium = MED3,
  GameFontNormalLarge = heights(16, 14, 17, 16), GameFontNormalHuge = HUGE, GameFontHighlightHuge = HUGE,
  GameTooltipText = heights(12, 13, 13, 12), GameTooltipHeaderText = heights(14, 12, 16, 14),
  -- InputBoxTemplate's text (TASK-026): ChatFontNormal inherits NumberFont_Shadow_Med
  -- (Blizzard_Fonts_Shared/Shared/Fonts.xml:1373-1375; Mainline/Fonts.xml:775-810: 14, 13, 14, 14)
  ChatFontNormal = heights(14, 13, 14, 14),
  -- TASK-035, the /who rows: GameFontNormalMed1 inherits SystemFont_Med2 (FontStyles.xml:245;
  -- Fonts.xml:399-414: 13, 13, 14, 13); UserScaledFontGameNormalSmall inherits
  -- GameFontNormalSmall (FontStyles.xml:448), at the user's text scale (1 here)
  GameFontNormalMed1 = heights(13, 13, 14, 13), UserScaledFontGameNormalSmall = SMALL,
  -- TASK-036, Recent Allies: Game11Font (GameFonts.xml:679-697: 11 in every alphabet); the card's
  -- UserScaledFontHeader and UserScaledFontBody (FontStyles.xml:430-436) inherit
  -- UserScaledFontSystem_Header and _Body (Fonts.xml:1913-1975: 16 and 14), at text scale 1
  Game11Font = heights(11, 11, 11, 11), UserScaledFontHeader = heights(16, 16, 16, 16),
  UserScaledFontBody = heights(14, 14, 14, 14),
}

local ALPHABETS = { koKR = "korean", zhCN = "simplifiedchinese", zhTW = "traditionalchinese", ruRU = "russian" }
function M.alphabet(locale) return ALPHABETS[locale] or "roman" end

function M.size(font, locale)
  local f = M.FONTS[font]
  if not f then error("text: no height for the font object " .. tostring(font), 2) end
  return f[M.alphabet(locale)]
end

function M.isWide(cp)
  return (cp >= 0x1100 and cp <= 0x115F) or (cp >= 0x2E80 and cp <= 0x303E) or (cp >= 0x3041 and cp <= 0x33FF)
    or (cp >= 0x3400 and cp <= 0x4DBF) or (cp >= 0x4E00 and cp <= 0x9FFF) or (cp >= 0xA000 and cp <= 0xA4CF)
    or (cp >= 0xAC00 and cp <= 0xD7A3) or (cp >= 0xF900 and cp <= 0xFAFF) or (cp >= 0xFE30 and cp <= 0xFE4F)
    or (cp >= 0xFF00 and cp <= 0xFF60) or (cp >= 0xFFE0 and cp <= 0xFFE6) or (cp >= 0x20000 and cp <= 0x3FFFD)
end

local function decode(s, i)
  local b = s:byte(i)
  local n = b >= 0xF0 and 4 or b >= 0xE0 and 3 or b >= 0xC0 and 2 or 1
  local cp = n == 1 and b or b % (2 ^ (7 - n))
  for k = 1, n - 1 do cp = cp * 64 + (s:byte(i + k) or 128) % 64 end
  return cp, i + n
end

-- The drawn pieces of s: { w, wide, space } or { newline = true }.
local function pieces(s, size)
  local out, i = {}, 1
  local function glyph(cp)
    local wide = M.isWide(cp)
    out[#out + 1] = { w = (wide and M.WIDE_ADVANCE or M.ADVANCE) * size, wide = wide, space = cp == 32 }
  end
  while i <= #s do
    local c = s:sub(i, i)
    if c == "\n" then out[#out + 1] = { newline = true }; i = i + 1
    elseif c == "|" then
      local n = s:sub(i + 1, i + 1)
      if n == "|" then glyph(124); i = i + 2
      elseif n == "c" then i = i + 10
      elseif n == "r" or n == "h" then i = i + 2
      elseif n == "n" then out[#out + 1] = { newline = true }; i = i + 2
      elseif n == "T" or n == "A" then
        local stop = s:find("|" .. (n == "T" and "t" or "a"), i + 2, true) or #s
        local h, w = s:sub(i + 2, stop - 1):match("^[^:]*:?(%-?%d*):?(%-?%d*)")
        h, w = tonumber(h) or 0, tonumber(w)
        if h <= 0 then h = size end
        out[#out + 1] = { w = (w and w > 0) and w or h }
        i = stop + 2
      elseif n == "H" then i = (s:find("|h", i + 2, true) or #s) + 2
      else glyph(124); i = i + 1 end
    else
      local cp, nxt = decode(s, i)
      glyph(cp)
      i = nxt
    end
  end
  return out
end

local function lineWidths(ps, width, wrap)
  local lines, cur, word, gap, pending = {}, 0, 0, 0, false
  local function flushWord()
    if not pending then return end
    if wrap and width and cur > 0 and cur + gap + word > width + SLACK then
      lines[#lines + 1] = cur
      cur, gap = 0, 0
    end
    cur = cur + gap + word
    while wrap and width and cur > width + SLACK do lines[#lines + 1] = width; cur = cur - width end
    word, gap, pending = 0, 0, false
  end
  for _, p in ipairs(ps) do
    if p.newline then flushWord(); lines[#lines + 1] = cur; cur, gap = 0, 0
    elseif p.space then flushWord(); gap = gap + p.w
    elseif p.wide then flushWord(); word, pending = p.w, true; flushWord()
    else word, pending = word + p.w, true end
  end
  flushWord()
  lines[#lines + 1] = cur
  return lines
end

function M.lines(s, size, width, wrap)
  if width and width <= 0 then error("text.lines: a line of width " .. width .. " holds no text", 2) end
  return lineWidths(pieces(s or "", size), width, wrap ~= false)
end

function M.width(s, size)
  local widest = 0
  for _, w in ipairs(M.lines(s, size, nil, false)) do widest = math.max(widest, w) end
  return widest
end

-- The widest run wrapping cannot split (a word between spaces, a wide character on its own):
-- the least width a wrapped line needs.
function M.unbreakable(s, size)
  local widest, word = 0, 0
  for _, p in ipairs(pieces(s or "", size)) do
    if p.newline or p.space then widest, word = math.max(widest, word), 0
    elseif p.wide then widest, word = math.max(widest, word, p.w), 0
    else word = word + p.w end
  end
  return math.max(widest, word)
end

return M
