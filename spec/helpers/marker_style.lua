-- The marker choices of a loaded addon, set through its real Store (TASK-025, DR-015), and the
-- texts a marker is made of, written out from DESIGN.md (never read from Icons or Marker).
--   style.MODES               { { "icon only", true, false }, { "word only", false, true },
--                             { "both", true, true } }: name, icon, word
--   style.set(ns, icon, word) the two choices through Store.SetSetting, the word turned on
--                             first so the store never refuses; asserts each write
--   style.custom(ns, words)   the custom source with words ({ positive, neutral, negative })
--   style.HEX[status]         DESIGN.md's status-*-text token, "rrggbb"
--   style.BYTES[status]       the same as three numbers from 0 to 255
--   style.ICON[status]        the chat icon string, |T<media>Status-<Status>:0|t
--   style.ICON13[status]      the 13-unit icon string and its space
--   style.chatWord(status, w) "|cfe" .. HEX .. w .. "|r ": a word in chat (w as shown, escaped)
--   style.bytes(r, g, b)      a colour as three numbers from 0 to 255
local design = require("spec.helpers.design")

local style = {}

style.MODES = { { "icon only", true, false }, { "word only", false, true }, { "both", true, true } }

local MEDIA = "Interface\\AddOns\\PlayerCodex\\Media\\Status-"
local NAMES = { positive = "Positive", neutral = "Neutral", negative = "Negative" }
style.HEX, style.BYTES, style.ICON, style.ICON13 = {}, {}, {}, {}
for status, name in pairs(NAMES) do
  style.HEX[status] = design.color("status-" .. status .. "-text")
  style.BYTES[status] = { design.bytes(style.HEX[status]) }
  style.ICON[status] = "|T" .. MEDIA .. name .. ":0|t"
  style.ICON13[status] = "|T" .. MEDIA .. name .. ":13|t "
end

function style.set(ns, icon, word)
  assert(ns.Store.SetSetting("markerShowWord", true), "markerShowWord on")
  assert(ns.Store.SetSetting("markerShowIcon", icon), "markerShowIcon")
  assert(ns.Store.SetSetting("markerShowWord", word), "markerShowWord")
end

function style.custom(ns, words)
  assert(ns.Store.SetSetting("markerWordSource", "custom"), "markerWordSource")
  assert(ns.Store.SetSetting("markerWords", words), "markerWords")
end

function style.chatWord(status, w)
  return "|cfe" .. style.HEX[status] .. w .. "|r "
end

function style.bytes(r, g, b)
  local f = math.floor
  return { f(r * 255 + 0.5), f(g * 255 + 0.5), f(b * 255 + 0.5) }
end

return style
