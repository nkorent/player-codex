-- The locale checks (PRD-LOC-REQ-002/005/007, DR-008), over any repo root so they run
-- on the real tree (spec/addon/locale_keys_spec.lua) and on fixture trees
-- (spec/harness/locale_check_spec.lua).
--   LC.K                                 the extractor library (tools/locale-keys.lua)
--   LC.CODES                             the 10 non-English client locales, PRD order
--   LC.SINKS, LC.FIELDS                  [name] = true: the calls whose string arguments
--                                        are shown, the fields that hold shown text
--   LC.rule(s) -> reason | nil           why scanned literal s is user-visible text
--   LC.lint(root, allow) -> hits, stale  lists of strings; both empty = clean
--   LC.conversions(s) -> list | nil, err { {pos = n|nil, spec = "s"|"d"|".1f"|…} }
--   LC.placeholderProblem(key, text, allowPositional) -> nil | reason
--   LC.formsOf(client, root) -> set      the plural forms the client uses, read off
--                                        Locale.plural itself
--   LC.load(root, client) -> merged, registered, loadErrors
--                                        what a client in that locale sees once every
--                                        translation file has loaded
--   LC.NAMES                             the names every locale writes as they are
--   LC.NATIVE                            [client] = { [name] = text }: the one documented
--                                        exception, Blizzard in koKR, zhCN and zhTW
--   LC.nameProblems(client, en, text) -> { reason, ... }
--                                        each name as many times in text as in en (empty:
--                                        all kept as written)
--   LC.LATIN                             [client] = true for the 6 Latin-script clients
--   LC.englishLeft(client, en, text, keep, used) -> { reason, ... }
--                                        the English of en that text keeps (empty: none);
--                                        keep[word] lets a word through, used[word] = true
--   LC.escapeProblem(key, text) -> nil | reason   WoW escapes and line breaks vs the key's
--   LC.exclaims(s) -> boolean            "!", "¡" or the full-width "！" in s
--   LC.checkLocales(root, policy) -> problems, stale
--                                        sorted "Locales/<code>.lua: …" lines: keys,
--                                        placeholders, plural forms, escapes, "!" and
--                                        English left; policy = { keep = { [client] =
--                                        { [word] = reason } } }; stale = the KEEP
--                                        entries no translation needs ("<client> <word>")
--   LC.tocProblems(tocPath) -> problems  the localized Title-/Notes- lines, sorted
--
-- An ALLOW entry lets one literal (or dynamic key) of one file through the lint:
--   { file = "Core/Guard.lua", value = "Map", why = "…" }        the exact value
--   { file = "*", pattern = "^/codex", why = "…" }                a Lua pattern
--   { file = "Locales/Locale.lua", set = { [value] = true }, why = "…" }
--   { file = "Locales/Locale.lua", dynamic = "L", why = "…" }     a non-literal key of
--                                                                 that kind
-- file is relative to PlayerCodex/ ("*": any file). An entry that matches nothing is
-- stale. No entry lets dotted L access or a key that does not fit its helper through.
local shell = require("spec.helpers.shell")
local addon = require("spec.helpers.addon")
local load_addon = require("spec.helpers.load_addon")
local toc = require("spec.helpers.toc")

local LC = {}

local K = assert(loadfile(shell.ROOT .. "/tools/locale-keys.lua"))("--lib")
LC.K = K

LC.CODES = { "deDE", "frFR", "esES", "esMX", "ptBR", "itIT", "ruRU", "koKR", "zhCN", "zhTW" }
local IS_CODE = {}
for _, c in ipairs(LC.CODES) do IS_CODE[c] = true end

local function set(words)
  local s = {}
  for w in words:gmatch("%S+") do s[w] = true end
  return s
end

LC.SINKS = set([[
  SetText SetFormattedText AddLine AddDoubleLine AddMessage print SetTitle
  CreateButton CreateTitle CreateCheckbox CreateRadio
  GameTooltip_SetTitle GameTooltip_AddNormalLine GameTooltip_AddHighlightLine
  GameTooltip_AddInstructionLine GameTooltip_AddColoredLine
]])
LC.FIELDS = set([[
  text button1 button2 button3 label title tooltip tooltipText tooltipTitle reason header caption
]])

---------------------------------------------------------------------------
-- Which literals are text.
---------------------------------------------------------------------------
-- What is left once format conversions, colour codes, textures and escapes are gone.
local function prose(s)
  return (s:gsub("%%%%", ""):gsub("%%%d*%$?[%-%+ #0]*%d*%.?%d*[%a]", "")
    :gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""):gsub("|T.-|t", ""):gsub("|A.-|a", "")
    :gsub("|n", " "))
end

function LC.rule(s)
  local p = prose(s.value)
  if s.wrapped or not p:find("%a") then return nil end
  -- comparisons and table-index keys are code, not text
  if s.prev == "==" or s.prev == "~=" or s.after == "==" or s.after == "~=" then return nil end
  if s.prev == "[" and s.after == "]" then return nil end
  if s.call and LC.SINKS[s.call] then return "shown by " .. s.call end
  if s.field and LC.FIELDS[s.field] then return "the " .. s.field .. " field" end
  if p:find("%s") then return "a phrase" end
  if not s.call and s.value:match("^%u%l+$") then return "a capitalised word" end
  return nil
end

---------------------------------------------------------------------------
-- Placeholders.
---------------------------------------------------------------------------
function LC.conversions(s)
  local out, i = {}, 1
  while true do
    local at = s:find("%", i, true)
    if not at then break end
    if s:sub(at + 1, at + 1) == "%" then
      i = at + 2
    else
      local pos, spec = s:match("^%%(%d+)%$([%-%+ #0]*%d*%.?%d*[sdf])", at)
      if not pos then spec = s:match("^%%([%-%+ #0]*%d*%.?%d*[sdf])", at) end
      if not spec then return nil, "a stray % at " .. at end
      out[#out + 1] = { pos = tonumber(pos), spec = spec }
      i = at + 1 + (pos and #pos + 1 or 0) + #spec
    end
  end
  return out
end

function LC.placeholderProblem(key, text, allowPositional)
  local want = LC.conversions(key)
  if not want then return "the key has a stray %" end
  local got, err = LC.conversions(text)
  if not got then return err end
  if #got ~= #want then return #got .. " conversions, the key has " .. #want end
  local positional = 0
  for _, c in ipairs(got) do
    if c.pos then positional = positional + 1 end
  end
  if positional == 0 then
    for i, c in ipairs(got) do
      if c.spec ~= want[i].spec then
        return "conversion " .. i .. " is %" .. c.spec .. ", the key has %" .. want[i].spec
      end
    end
    return nil
  end
  if not allowPositional then return "positional conversions are not filled here" end
  if positional ~= #got then return "positional and plain conversions mixed" end
  local seen = {}
  for _, c in ipairs(got) do
    local w = want[c.pos]
    if not w then return "%" .. c.pos .. "$ is beyond the key's " .. #want .. " arguments" end
    if seen[c.pos] then return "%" .. c.pos .. "$ used twice" end
    seen[c.pos] = true
    if w.spec ~= c.spec then return "%" .. c.pos .. "$" .. c.spec .. ", the key has %" .. w.spec end
  end
  return nil
end

---------------------------------------------------------------------------
-- The lint.
---------------------------------------------------------------------------
local function describeEntry(a)
  local matcher = (a.value and ("value %q"):format(a.value))
    or (a.pattern and ("pattern %q"):format(a.pattern))
    or (a.set and "set")
    or ("dynamic " .. tostring(a.dynamic))
  return a.file .. "  " .. matcher .. "  (matches nothing)"
end

-- The first entry of allow for file rel that matches: matches(entry) is true.
local function allowedBy(allow, rel, matches)
  for _, a in ipairs(allow) do
    if (a.file == "*" or a.file == rel) and matches(a) then return a end
  end
  return nil
end

local function literalMatcher(value)
  return function(a)
    return (a.value ~= nil and a.value == value)
      or (a.pattern ~= nil and value:find(a.pattern) ~= nil)
      or (a.set ~= nil and a.set[value] == true)
  end
end

local function dynamicMatcher(what)
  return function(a) return a.dynamic == what end
end

local DYNAMIC = { L = "L[...]", format = "Locale.format(...)", plural = "Locale.plural(...)" }

-- Why key k does not fit the helper that uses it, or nil.
local function misuse(k)
  if k.via == "L" then
    if k.key:find("%", 1, true) then return "an L key with a % (L shows it as it is: use Locale.format)" end
    return nil
  end
  local conv = LC.conversions(k.key)
  if not conv then return "a key with a stray %" end
  if k.via == "format" and #conv == 0 then return "a Locale.format key without a conversion (use L)" end
  if k.via == "plural" then
    for _, c in ipairs(conv) do
      if c.spec == "d" then return nil end
    end
    return "a Locale.plural key without %d"
  end
  return nil
end

function LC.lint(root, allow)
  local hits, used = {}, {}
  local function hit(rel, line, text)
    hits[#hits + 1] = { rel = rel, line = line, text = ("%s:%d  %s"):format(rel, line, text) }
  end
  for _, rel in ipairs(K.FILES(root)) do
    local scan = K.scan(K.read(root, rel))
    for _, s in ipairs(scan.strings) do
      local why = LC.rule(s)
      if why then
        local a = allowedBy(allow, rel, literalMatcher(s.value))
        if a then used[a] = true else hit(rel, s.line, ("%s  (%s)"):format(s.raw, why)) end
      end
    end
    for _, d in ipairs(scan.dynamic) do
      local a = allowedBy(allow, rel, dynamicMatcher(d.what))
      if a then used[a] = true else hit(rel, d.line, "a non-literal key in " .. DYNAMIC[d.what]) end
    end
    for _, d in ipairs(scan.dotted) do
      hit(rel, d.line, ('L.%s: write L["%s"] so the key is extracted'):format(d.name, d.name))
    end
    for _, k in ipairs(scan.keys) do
      local problem = misuse(k)
      if problem then hit(rel, k.line, ("%s: %q"):format(problem, k.key)) end
    end
  end
  table.sort(hits, function(a, b)
    if a.rel ~= b.rel then return a.rel < b.rel end
    if a.line ~= b.line then return a.line < b.line end
    return a.text < b.text
  end)
  local out, stale = {}, {}
  for i, h in ipairs(hits) do out[i] = h.text end
  for _, a in ipairs(allow) do
    if not used[a] then stale[#stale + 1] = describeEntry(a) end
  end
  return out, stale
end

---------------------------------------------------------------------------
-- Translation files.
---------------------------------------------------------------------------
local function localeEnv(client)
  return (addon.env({ GetLocale = function() return client end }))
end

function LC.formsOf(client, root)
  local ns = load_addon(root .. "/" .. K.ADDON, { "Locales/Locale.lua" }, localeEnv(client))
  ns.Locale.register(ns.Locale.code, { ["%d probe"] = { one = "one", few = "few", many = "many", other = "other" } })
  local forms = {}
  for n = 0, 200 do forms[ns.Locale.plural(n, "%d probe")] = true end
  return forms
end

function LC.load(root, client)
  local dir = root .. "/" .. K.ADDON
  local env = localeEnv(client)
  local ns = load_addon(dir, { "Locales/Locale.lua" }, env)
  local merged, registered, loadErrors = {}, false, {}
  local register = ns.Locale.register
  ns.Locale.register = function(c, t)
    if (c == ns.Locale.code or c == ns.Locale.client) and type(t) == "table" then
      registered = true
      for k, v in pairs(t) do merged[k] = v end
    end
    return register(c, t)
  end
  for _, rel in ipairs(K.TRANSLATIONS(root)) do
    local ok, err = pcall(load_addon, dir, { rel }, env, ns)
    if not ok then loadErrors[rel] = tostring(err) end
  end
  return merged, registered, loadErrors
end

local function sortedKeys(t)
  local keys = {}
  for k in pairs(t) do keys[#keys + 1] = k end
  table.sort(keys, function(a, b) return tostring(a) < tostring(b) end)
  return keys
end

local function bareKey(key)
  local at = key:find("@@", 1, true)
  return at and key:sub(1, at - 1) or key
end

---------------------------------------------------------------------------
-- What a translation must not keep or add.
---------------------------------------------------------------------------
-- The names every locale writes as they are: the addon, a chat addon, the example name, the
-- commands and the company. Longest first. (TASK-040: no key names Character Notes any more;
-- the import sources' names reach the texts as a %s, never a key.) TASK-044: the typed
-- command "/playercodex tour" (its word is never translated) and "/who" (SLASH_WHO2 "/who"
-- in every client's GlobalStrings). TASK-043: the four import sources 1.0.0's news names in its
-- line, addons' names as written in every locale (glossary).
LC.NAMES = { "Personal Player Notes", "/playercodex tour", "/charactercodex", "Global Ignore List", "Thrall Doomhammer",
  "Blacklist Warden", "/playercodex", "iWillRemember", "Player Codex", "Chattynator", "Blizzard", "/reload", "/who",
  -- 1.5.0 (TASK-058): Report a bug's hint names the site and the keys as written
  "CurseForge", "Ctrl+C", "Cmd+C", "Mac" }
-- What a client writes for a name instead (D3: koKR and zh write Blizzard as their
-- GlobalStrings do); every other name stays as it is in every locale.
LC.NATIVE = { koKR = { Blizzard = "블리자드" }, zhCN = { Blizzard = "暴雪" }, zhTW = { Blizzard = "暴雪" },
  deDE = { ["Ctrl+C"] = "Strg+C" } } -- 1.5.0: German keyboards and the German client's key names write Strg
-- The locales written in Latin script; the others (ruRU, koKR, zhCN, zhTW) may hold no
-- Latin letter beyond LC.NAMES and their own KEEP tokens.
LC.LATIN = { deDE = true, frFR = true, esES = true, esMX = true, ptBR = true, itIT = true }
local NONE = {}

-- s without conversions, escapes and LC.NAMES.
local function bareText(s)
  s = prose(s)
  for _, name in ipairs(LC.NAMES) do s = s:gsub((name:gsub("%p", "%%%0")), " ") end
  return s
end

-- How many times needle (plain) is in s, and s with each of them replaced by a space.
local function consume(s, needle)
  local n, out, i = 0, {}, 1
  while true do
    local at = s:find(needle, i, true)
    if not at then break end
    n = n + 1
    out[#out + 1] = s:sub(i, at - 1)
    i = at + #needle
  end
  out[#out + 1] = s:sub(i)
  return n, table.concat(out, " ")
end

-- The names of en (LC.NAMES) that text does not hold as many times as written, as a list
-- of reasons in LC.NAMES order. Longest first, and a name found is not read again inside
-- another, so "Thrall Doomhammer" inside "/playercodex Thrall Doomhammer" is read once.
function LC.nameProblems(client, en, text)
  local out, native = {}, LC.NATIVE[client] or NONE
  for _, name in ipairs(LC.NAMES) do
    local want, got
    want, en = consume(en, name)
    got, text = consume(text, native[name] or name)
    if got ~= want then out[#out + 1] = "a name not kept as written: " .. name end
  end
  return out
end

local function words(s)
  local out = {}
  for w in s:gmatch("%a+") do
    if #w >= 4 then out[w:lower()] = true end
  end
  return out
end

-- The English text en leaves in translation text for client, as a list of reasons (empty:
-- none). keep[word] lets a word through (Latin: a lower-case cognate the locale writes too;
-- other scripts: a Latin token as written); used[word] is set for each entry that did.
function LC.englishLeft(client, en, text, keep, used)
  keep, used = keep or NONE, used or {}
  local e, t = bareText(en), bareText(text)
  local out = {}
  if not e:find("%a") then return out end
  if not LC.LATIN[client] then
    for w in t:gmatch("%a+") do
      if keep[w] then used[w] = true else out[#out + 1] = "Latin letters: " .. w end
    end
    return out
  end
  local E = words(e)
  if next(E) == nil then
    local short = (t:gsub("^%s+", ""):gsub("%s+$", ""))
    if short == (e:gsub("^%s+", ""):gsub("%s+$", "")) then
      if keep[short:lower()] then used[short:lower()] = true else out[1] = "the English text: " .. short end
    end
    return out
  end
  for _, w in ipairs(sortedKeys(words(t))) do
    if E[w] then
      if keep[w] then used[w] = true else out[#out + 1] = "an English word: " .. w end
    end
  end
  return out
end

-- The escape sequences of s, sorted, or nil and why a | is not one of them.
local ESCAPES = { "|c%x%x%x%x%x%x%x%x", "|r", "|n", "|T[^|]*|t", "|A[^|]*|a", "|H[^|]*|h", "|h" }
local function escapes(s)
  local list = {}
  local function take(m) list[#list + 1] = m; return "" end
  local rest = s:gsub("||", take)
  for _, p in ipairs(ESCAPES) do rest = rest:gsub(p, take) end
  if rest:find("|", 1, true) then return nil, "a | that starts no escape sequence" end
  table.sort(list)
  return list
end

function LC.escapeProblem(key, text)
  local want = escapes(key) or {}
  local got, err = escapes(text)
  if not got then return err end
  if table.concat(got, " ") ~= table.concat(want, " ") then return "escape sequences differ from the key's" end
  if select(2, text:gsub("\n", "")) ~= select(2, key:gsub("\n", "")) then return "line breaks differ from the key's" end
  return nil
end

-- "!" and its Spanish and full-width forms (DESIGN.md: no exclamation marks).
function LC.exclaims(s)
  return s:find("!", 1, true) ~= nil or s:find("\194\161", 1, true) ~= nil or s:find("\239\188\129", 1, true) ~= nil
end

-- The checks every text of a translation shares: escapes, names, exclamation marks, English left.
local function textProblems(client, key, en, text, where, state, report, enForm)
  local why = LC.escapeProblem(key, text)
  if why then report(why .. ": " .. where) end
  for _, r in ipairs(LC.nameProblems(client, enForm or en, text)) do report(r .. ": " .. where) end
  if LC.exclaims(text) then report("an exclamation mark: " .. where) end
  local keep = state.keep[client] or NONE
  state.used[keep] = state.used[keep] or {}
  for _, r in ipairs(LC.englishLeft(client, en, text, keep, state.used[keep])) do report(r .. ": " .. where) end
end

local function pluralProblems(k, v, forms, client, english, state, report)
  if type(v) ~= "table" then return report("not a plural table: " .. k.key) end
  local allowPositional = #LC.conversions(k.key) > 1
  local forEn = english[k.key]
  local en = forEn and (forEn.one .. " " .. forEn.other) or bareKey(k.key)
  for _, f in ipairs(sortedKeys(forms)) do
    if v[f] == nil then report("plural form " .. f .. " missing: " .. k.key) end
  end
  for _, f in ipairs(sortedKeys(v)) do
    local text, where = v[f], k.key .. " [" .. tostring(f) .. "]"
    if not forms[f] then
      report("plural form " .. tostring(f) .. " not used by " .. client .. ": " .. k.key)
    elseif type(text) ~= "string" or text == "" then
      report("empty plural form " .. f .. ": " .. k.key)
    else
      local why = LC.placeholderProblem(k.key, text, allowPositional)
      if why then report(why .. ": " .. where) end
      if text:find("@@", 1, true) then report("keeps the @@ context: " .. where) end
      local enForm = forEn and (f == "one" and forEn.one or forEn.other) or en
      textProblems(client, k.key, en, text, where, state, report, enForm)
    end
  end
end

local function stringProblems(k, v, client, state, report)
  if type(v) ~= "string" or v == "" then return report("empty or not a string: " .. k.key) end
  if not k.key:find("%", 1, true) then
    if v:find("%", 1, true) then report("a % in the text of a key without one (L shows it as it is): " .. k.key) end
  else
    local why = LC.placeholderProblem(k.key, v, true)
    if why then report(why .. ": " .. k.key) end
  end
  if v:find("@@", 1, true) then report("keeps the @@ context: " .. k.key) end
  textProblems(client, k.key, bareKey(k.key), v, k.key, state, report)
end

-- The problems of translation file rel (its locale's merged table) against keys.
local function fileProblems(root, rel, keys, english, state, report)
  local client = rel:match("^Locales/(.+)%.lua$")
  if not IS_CODE[client] then return report("not one of the 10 non-English client locales") end
  local merged, registered, loadErrors = LC.load(root, client)
  if loadErrors[rel] then return report("does not load: " .. loadErrors[rel]) end
  if not registered then return report("registers no table for " .. client) end
  local forms = LC.formsOf(client, root)
  local want = {}
  for _, k in ipairs(keys) do
    want[k.key] = true
    local v = merged[k.key]
    if v == nil then
      report("missing: " .. K.line(k))
    elseif k.plural then
      pluralProblems(k, v, forms, client, english, state, report)
    else
      stringProblems(k, v, client, state, report)
    end
  end
  for key in pairs(merged) do
    if not want[key] then report("not a key: " .. tostring(key)) end
  end
end

-- policy (optional): { keep = { [client] = { [word] = reason } } }; one table may serve
-- several clients (esES and esMX). Returns the sorted problems and the sorted KEEP entries
-- no translation needed ("<client> <word>").
function LC.checkLocales(root, policy)
  local state = { keep = (policy and policy.keep) or {}, used = {} }
  local keys, problems = K.keys(root), {}
  local english = load_addon(root .. "/" .. K.ADDON, { "Locales/Locale.lua" }, localeEnv("enUS")).Locale.ENGLISH_PLURALS
  for _, rel in ipairs(K.TRANSLATIONS(root)) do
    fileProblems(root, rel, keys, english, state, function(p) problems[#problems + 1] = rel .. ": " .. p end)
  end
  table.sort(problems)
  local stale = {}
  for client, keep in pairs(state.keep) do
    for word in pairs(keep) do
      if not (state.used[keep] and state.used[keep][word]) then stale[#stale + 1] = client .. " " .. word end
    end
  end
  table.sort(stale)
  return problems, stale
end

---------------------------------------------------------------------------
-- The TOC's localized lines.
---------------------------------------------------------------------------
function LC.tocProblems(path)
  local meta = toc.parse(path).meta
  local found, problems = {}, {}
  for key, value in pairs(meta) do
    local kind, code = key:match("^(Title)%-(.+)$")
    if not kind then kind, code = key:match("^(Notes)%-(.+)$") end
    if kind then
      found[#found + 1] = key
      if not IS_CODE[code] then
        problems[#problems + 1] = "## " .. key .. ": not one of the 10 non-English client locales"
      elseif value == "" then
        problems[#problems + 1] = "## " .. key .. " is empty"
      end
    end
  end
  if #found == 0 then return {} end
  for _, code in ipairs(LC.CODES) do
    for _, kind in ipairs({ "Title", "Notes" }) do
      if meta[kind .. "-" .. code] == nil then problems[#problems + 1] = "## " .. kind .. "-" .. code .. " missing" end
    end
  end
  table.sort(problems)
  return problems
end

return LC
