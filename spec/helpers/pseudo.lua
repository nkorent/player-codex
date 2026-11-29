-- Pseudo-locale tables (TASK-020, LOC-006, plan D3): every source key rewritten as a long
-- (+40%) or CJK translation would be; placeholders, escapes and spaces stay as they are.
--   pseudo.long(s), pseudo.cjk(s), pseudo.table(kind, locale[, root]) -> strings
local M = { CJK_RATIO = 0.45 }
local K = assert(loadfile("tools/locale-keys.lua"))("--lib")
local GLYPH, FILL = "\229\173\151", "\195\182" -- 字 U+5B57, ö U+00F6
local KEEP = { "^%%%%", "^%%%d+%$[-+ #0]*%d*%.?%d*%a", "^%%[-+ #0]*%d*%.?%d*%a", "^|c%x%x%x%x%x%x%x%x", "^|r",
  "^|T.-|t", "^|H.-|h", "^||", "^|n" }

-- s as { keep = text } / { space = text } / { word = { characters } }.
local function split(s)
  local out, i, word = {}, 1, nil
  local function close() if word then out[#out + 1] = { word = word }; word = nil end end
  while i <= #s do
    local kept
    for _, p in ipairs(KEEP) do
      local a, b = s:find(p, i)
      if a then kept = s:sub(a, b); break end
    end
    if kept then close(); out[#out + 1] = { keep = kept }; i = i + #kept
    elseif s:sub(i, i) == " " or s:sub(i, i) == "\n" then close(); out[#out + 1] = { space = s:sub(i, i) }; i = i + 1
    else
      local c = s:match("^[%z\1-\127\194-\244][\128-\191]*", i)
      word = word or {}
      word[#word + 1] = c
      i = i + #c
    end
  end
  close()
  return out
end

local function rewrite(s, ratio, make)
  local out, seen = {}, 0
  for _, p in ipairs(split(s)) do
    if p.word then
      local before = math.ceil(ratio * seen - 1e-9)
      seen = seen + #p.word
      out[#out + 1] = make(p.word, math.ceil(ratio * seen - 1e-9) - before)
    else
      out[#out + 1] = p.keep or p.space
    end
  end
  return table.concat(out)
end

function M.long(s) return rewrite(s, 0.4, function(word, share) return table.concat(word) .. FILL:rep(share) end) end
function M.cjk(s) return rewrite(s, M.CJK_RATIO, function(_, share) return GLYPH:rep(math.max(1, share)) end) end

local FORMS = { ruRU = { "one", "few", "many" }, koKR = { "other" }, zhCN = { "other" }, zhTW = { "other" } }

function M.table(kind, locale, root)
  local make = assert(M[kind], "pseudo.table: kind is long or cjk")
  local ns, chunk = {}, assert(loadfile((root or ".") .. "/PlayerCodex/Locales/Locale.lua"))
  setfenv(chunk, setmetatable({ GetLocale = function() return "enUS" end }, { __index = _G }))
  chunk("PlayerCodex", ns)
  local Locale, out = ns.Locale, {}
  for _, k in ipairs(K.keys(root or ".")) do
    if k.plural then
      local en, forms = Locale.ENGLISH_PLURALS[k.key], {}
      for _, form in ipairs(FORMS[locale] or { "one", "other" }) do forms[form] = make(en[form] or en.other) end
      out[k.key] = forms
    else
      out[k.key] = make(Locale.bare(k.key))
    end
  end
  return out
end

return M
