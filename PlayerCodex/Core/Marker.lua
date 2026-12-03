local _, ns = ...

-- Marker (DR-015, marker.md): what a rating looks like on every surface: the status icon,
-- the coloured rating word, or both (MARK-001..024). Pure, like Icons and Format: no WoW
-- API, no global; the choices are read through Store.Setting on every call (no cache), so a
-- change shows on the next line, tooltip or refresh (MARK-024).
--   Marker.MAX_WORD          Format.MAX_WORD (12): the letters a custom word keeps
--   Marker.SOURCES           Store.WORD_SOURCES: { "default", "custom" }
--   Marker.SIGNATURE         "|cfe": the colour code a chat word starts with. Its alpha byte
--                            fe is one Blizzard and other addons do not write (the client
--                            ignores the alpha of |c), so it marks a decorated name
--   Marker.ShowIcon(), Marker.ShowWord() -> bool  the stored choices; ShowIcon is true when
--                            both read false or the store is not loaded (never both off)
--   Marker.WordSource() -> "default" | "custom"  anything else reads "default"
--   Marker.Word(status) -> word  plain, unescaped: while the word shows, Good / Neutral /
--                            Bad (L "...@@rating word") or, from the custom source, the
--                            player's word cleaned again (Format.CleanWord), the default
--                            word when that is ""; while it does not, the status label
--                            Positive / Neutral / Negative. nil for anything not a status
--   Marker.NamePrefix(status) -> text  the 13-unit icon and a space while the icon shows,
--                            else ""; "" for anything not a status
--   Marker.TooltipLabel(status[, columns]) -> text  NamePrefix .. Format.Escape(Word), the
--                            word first cut with "…" to columns (Format.Truncate, one line)
--                            when given: for a tooltip line the caller colours with
--                            Icons.TextColor; nil off a status
--   Marker.Chat(status) -> text  the chat marker: Icons.ChatString while the icon shows,
--                            then, while the word shows, SIGNATURE .. the lifted hue ..
--                            Format.Escape(Word) .. "|r "; icon only is exactly
--                            Icons.ChatString(status). nil for anything not a status
--   Marker.IsDecorated(text) -> bool  text holds Icons.MARKER or SIGNATURE (plain finds);
--                            false for a non-string
-- The arguments are the addon's own values (Store statuses, decorated text its callers
-- vetted), never raw values from the game.
local Marker = {}
ns.Marker = Marker

local Store, Format, Icons, L = ns.Store, ns.Format, ns.Icons, ns.L

Marker.MAX_WORD = Format.MAX_WORD
Marker.SOURCES = Store.WORD_SOURCES
Marker.SIGNATURE = "|cfe"

-- DESIGN.md status-*-text, the lifted hues (Two-Tone Status, MARK-013)
local HEX = { positive = "6fe064", neutral = "ffcf4a", negative = "ff6e5c" }

-- Looked up at call time, so a translation registered later is used.
local function defaultWord(status)
  if status == "positive" then return L["Good@@rating word"] end
  if status == "neutral" then return L["Neutral@@rating word"] end
  return L["Bad@@rating word"]
end

local function statusLabel(status)
  if status == "positive" then return L["Positive"] end
  if status == "neutral" then return L["Neutral"] end
  return L["Negative"]
end

function Marker.ShowWord()
  return Store.Setting("markerShowWord") == true
end

function Marker.ShowIcon()
  return Store.Setting("markerShowIcon") == true or not Marker.ShowWord()
end

function Marker.WordSource()
  if Store.Setting("markerWordSource") == "custom" then return "custom" end
  return "default"
end

function Marker.Word(status)
  if not HEX[status] then return nil end
  if not Marker.ShowWord() then return statusLabel(status) end
  if Marker.WordSource() == "custom" then
    local words = Store.Setting("markerWords")
    local word = Format.CleanWord(type(words) == "table" and words[status] or nil)
    if word ~= "" then return word end
  end
  return defaultWord(status)
end

function Marker.NamePrefix(status)
  if not HEX[status] or not Marker.ShowIcon() then return "" end
  return Icons.Texture(status, Icons.SIZES.tooltip) .. " "
end

function Marker.TooltipLabel(status, columns)
  local word = Marker.Word(status)
  if word == nil then return nil end
  if columns ~= nil then word = (Format.Truncate(word, 1, columns)) end
  return Marker.NamePrefix(status) .. Format.Escape(word)
end

function Marker.Chat(status)
  local hex = HEX[status]
  if not hex then return nil end
  local out = Marker.ShowIcon() and Icons.ChatString(status) or ""
  if Marker.ShowWord() then
    out = out .. Marker.SIGNATURE .. hex .. Format.Escape(Marker.Word(status)) .. "|r "
  end
  return out
end

function Marker.IsDecorated(text)
  if type(text) ~= "string" then return false end
  return text:find(Icons.MARKER, 1, true) ~= nil or text:find(Marker.SIGNATURE, 1, true) ~= nil
end
