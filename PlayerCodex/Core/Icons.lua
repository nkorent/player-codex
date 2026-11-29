local _, ns = ...

-- Icons (DESIGN.md: Shape-First, Flat Icon, Two-Tone Status): the three status icons and
-- the codex logo as texture paths, texture strings and colours. Pure: no WoW API. The
-- arguments are the addon's own values (Store statuses), never values from the game.
--   Icons.MARKER        "Interface\AddOns\PlayerCodex\Media\Status-": in every status
--                       texture string and in nothing else, so ChatDecor can tell a
--                       decorated name with a plain find (COMPAT-003)
--   Icons.LOGO          the codex logo's path (TOC IconTexture, portraits, source lines)
--   Icons.STATUSES      the three statuses in display order: positive, neutral, negative
--   Icons.SIZES         the sizes the art is drawn at, in UI units (DESIGN.md Status Icon
--                       Button): window 28, empty 22, filter 18, row 16, tooltip 13 (and
--                       menus), chat 0 (the font height, CHAT-003)
--   Icons.Path(status)  the status icon's texture path
--   Icons.Texture(status, size)  "|T<path>:<size>|t" for a size in SIZES (a value, such
--                       as Icons.SIZES.row); nil for any other size
--   Icons.ChatString(status)     Texture(status, SIZES.chat): "|T<path>:0|t"
--   Icons.TextColor(status)  r, g, b of the lifted hue: the only colour for status text
--   Icons.FillColor(status)  r, g, b of the icon's fill hue: for tints, never for text
-- Each returns nil for anything that is not a status.
local Icons = {}
ns.Icons = Icons

local rgb = ns.Util.rgb

Icons.MARKER = "Interface\\AddOns\\PlayerCodex\\Media\\Status-"
Icons.LOGO = "Interface\\AddOns\\PlayerCodex\\Media\\Logo"
Icons.STATUSES = { "positive", "neutral", "negative" }
Icons.SIZES = { window = 28, empty = 22, filter = 18, row = 16, tooltip = 13, chat = 0 }

local PATHS = {
  positive = "Interface\\AddOns\\PlayerCodex\\Media\\Status-Positive",
  neutral = "Interface\\AddOns\\PlayerCodex\\Media\\Status-Neutral",
  negative = "Interface\\AddOns\\PlayerCodex\\Media\\Status-Negative",
}

-- DESIGN.md status-*-text (lifted) and status-* (fill)
local TEXT = { positive = { rgb("6fe064") }, neutral = { rgb("ffcf4a") }, negative = { rgb("ff6e5c") } }
local FILL = { positive = { rgb("3cb83a") }, neutral = { rgb("eaab22") }, negative = { rgb("dc3b2c") } }

local ALLOWED = {}
for _, size in pairs(Icons.SIZES) do ALLOWED[size] = true end

function Icons.Path(status)
  return PATHS[status]
end

function Icons.Texture(status, size)
  local path = PATHS[status]
  if not path or not ALLOWED[size] then return nil end
  return ("|T%s:%d|t"):format(path, size)
end

function Icons.ChatString(status)
  return Icons.Texture(status, Icons.SIZES.chat)
end

local function colorOf(hues, status)
  local c = hues[status]
  if not c then return nil end
  return c[1], c[2], c[3]
end

function Icons.TextColor(status)
  return colorOf(TEXT, status)
end

function Icons.FillColor(status)
  return colorOf(FILL, status)
end
