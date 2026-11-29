-- Lists every locale key the addon's code uses (after LevelingAdvisor's tool):
--   luajit tools/locale-keys.lua           the keys of the repo this script is in
--   luajit tools/locale-keys.lua <root>    the keys of <root>/PlayerCodex
-- prints the keys, one per line, sorted (byte order) and unique; a plural key ends in
-- " [plural]" and a newline in a key prints as \n. Exits 1, with a message on stderr,
-- when there is no source file under <root>/PlayerCodex.
--
-- A key is the string-literal argument of
--   L["…"]                    a plain key
--   Locale.format("…", …)     a format key
--   Locale.plural(n, "…", …)  a plural key (its English forms: Locale.ENGLISH_PLURALS)
-- (or ns.L[…], ns.Locale.…) in every source file: each .lua file under PlayerCodex/,
-- Locales/Locale.lua included, the translation files Locales/<code>.lua excepted.
--
-- As a library (spec/helpers/locale_check.lua):
--   local K = assert(loadfile("tools/locale-keys.lua"))("--lib")
--   K.ADDON               "PlayerCodex"
--   K.isTranslation(rel)  rel is a translation file (Locales/<x>.lua, not Locale.lua)
--   K.FILES(root)         the source files, relative to root/PlayerCodex, sorted
--   K.TRANSLATIONS(root)  the translation files, relative to root/PlayerCodex, sorted
--   K.read(root, rel)     the text of root/PlayerCodex/rel
--   K.tokenize(src)       Lua 5.1 tokens: { t = "name"|"string"|"number"|"op", v, raw, line }
--   K.scan(src)           { keys = { {key, plural, line, via = "L"|"format"|"plural"} },
--                           dynamic = { {line, what = "L"|"format"|"plural"} },
--                           dotted = { {line, name} },
--                           strings = { {value, raw, line, wrapped, call, argi, field,
--                                        prev, after} } }
--     wrapped  the literal is the key of L / Locale.format / Locale.plural
--     call     the innermost enclosing call's function name (string.format, tostring,
--              table.concat and gsub are looked through); for method(obj, "Name", …)
--              and call(obj.Name, …) it is "Name"; nil outside calls
--     argi     the literal's argument position in that call
--     field    the table field or assignment target the literal's expression sets
--              (`label = "…"`, `x.title = "…"`); nil inside a call (see call)
--     prev, after  the tokens around the literal
--     dynamic  an L / Locale.format / Locale.plural key that is not a lone literal
--     dotted   an L.name access: a key the extractor cannot see
--   K.keys(root)          unique { key, plural } over FILES(root), in the order of
--                         their printed lines
--   K.line(k)             the printed line of key k
-- Lua 5.1 and no requires: it runs under a bare luajit.
local mode = ...

local K = {}

K.ADDON = "PlayerCodex"

---------------------------------------------------------------------------
-- Tokenizer (Lua 5.1).
---------------------------------------------------------------------------
local function longBracket(src, i)
  -- at src[i] == "[": the level and the index after the opening, or nil
  local eq = src:match("^%[(=*)%[", i)
  if not eq then return nil end
  return #eq, i + #eq + 2
end

function K.tokenize(src)
  local toks, i, n, line = {}, 1, #src, 1
  local function add(t, v, raw, l) toks[#toks + 1] = { t = t, v = v, raw = raw, line = l } end
  while i <= n do
    local c = src:sub(i, i)
    if c == "\n" then
      line = line + 1
      i = i + 1
    elseif c:match("%s") then
      i = i + 1
    elseif src:sub(i, i + 1) == "--" then
      local level, after = nil, nil
      if src:sub(i + 2, i + 2) == "[" then level, after = longBracket(src, i + 2) end
      if level then
        local close = "]" .. string.rep("=", level) .. "]"
        local e = src:find(close, after, true) or n
        for _ in src:sub(i, e):gmatch("\n") do line = line + 1 end
        i = e + #close
      else
        i = src:find("\n", i, true) or n + 1
      end
    elseif c == '"' or c == "'" then
      local j, startLine = i + 1, line
      while j <= n do
        local d = src:sub(j, j)
        if d == "\\" then
          if src:sub(j + 1, j + 1) == "\n" then line = line + 1 end
          j = j + 2
        elseif d == c then
          break
        else
          if d == "\n" then line = line + 1 end
          j = j + 1
        end
      end
      local raw = src:sub(i, j)
      local ok, v = pcall(function() return assert(loadstring("return " .. raw))() end)
      add("string", ok and v or raw:sub(2, -2), raw, startLine)
      i = j + 1
    elseif c == "[" and longBracket(src, i) then
      local level, after = longBracket(src, i)
      local close = "]" .. string.rep("=", level) .. "]"
      local e = src:find(close, after, true) or n
      local body = src:sub(after, e - 1):gsub("^\r?\n", "")
      local startLine = line
      for _ in src:sub(i, e):gmatch("\n") do line = line + 1 end
      add("string", body, src:sub(i, e + #close - 1), startLine)
      i = e + #close
    elseif c:match("[%a_]") then
      local w = src:match("^[%w_]+", i)
      add("name", w, w, line)
      i = i + #w
    elseif c:match("%d") or (c == "." and src:sub(i + 1, i + 1):match("%d")) then
      local num = src:match("^0[xX]%x+", i) or src:match("^%d*%.?%d*[eE][%+%-]?%d+", i)
        or src:match("^%d*%.?%d*", i)
      add("number", num, num, line)
      i = i + #num
    else
      local op = src:match("^%.%.%.", i) or src:match("^%.%.", i) or src:match("^[=~<>]=", i) or c
      add("op", op, op, line)
      i = i + #op
    end
  end
  return toks
end

---------------------------------------------------------------------------
-- Scanner.
---------------------------------------------------------------------------
-- Calls looked through when naming a literal's call: they only wrap text.
local TRANSPARENT = { format = true, tostring = true, concat = true, gsub = true }
local KEYWORDS = {}
for w in ("and break do else elseif end false for function if in local nil not or repeat return then true until while"):gmatch("%a+") do
  KEYWORDS[w] = true
end
-- Words that continue an expression (or start a function value) rather than a statement.
local EXPR_WORDS = { ["and"] = true, ["or"] = true, ["not"] = true, ["nil"] = true,
  ["true"] = true, ["false"] = true, ["function"] = true }
local CONTINUE = { ["and"] = true, ["or"] = true, ["not"] = true }

local function isName(tok, v) return tok and tok.t == "name" and (v == nil or tok.v == v) end
local function isOp(tok, v) return tok and tok.t == "op" and tok.v == v end

-- toks[i] is the addon's locale table: a bare L or ns.L (not obj.L). Callers only ask
-- about an L that is indexed (`L[`, `L.name`), which `obj:L` never is in valid Lua; a `:`
-- before it can only end a label (`::done:: L["k"](x)`), and that L is the table.
local function isLocaleTable(toks, i)
  if not isName(toks[i], "L") then return false end
  if isOp(toks[i - 1], ".") then return isName(toks[i - 2], "ns") end
  return true
end

-- The `(` at toks[i] opens the parameter list of a function definition:
-- `function a.b(` (the name chain right after the keyword function). A method
-- `function a:b(` needs no check: its parameter list holds names only, so reading it as a
-- call of b changes nothing.
local function isDefinition(toks, i)
  local j = i - 1
  while isName(toks[j]) and isOp(toks[j - 1], ".") do
    j = j - 2
  end
  return isName(toks[j]) and isName(toks[j - 1], "function")
end

local function valueEnd(t) return t.t ~= "op" or t.v == ")" or t.v == "]" or t.v == "}" end

-- The expression of field ({ name, depth }, read since its `=`) is over at tok, the
-- token after prev, with depth brackets open: the table closed, a `,` or `;` of its own
-- table, a statement keyword, or a value followed by something that does not continue it.
local function fieldEnded(field, tok, prev, depth)
  if depth < field.depth then return true end
  if depth == field.depth and tok.t == "op" and (tok.v == "," or tok.v == ";") then return true end
  if tok.t == "name" and KEYWORDS[tok.v] and not EXPR_WORDS[tok.v] then return true end
  return tok.t ~= "op" and not EXPR_WORDS[tok.v] and prev ~= nil and valueEnd(prev)
    and not CONTINUE[prev.v]
end

-- The frame for the bracket opened at toks[idx]: which function it calls, which locale
-- helper (L, Locale.format, Locale.plural) it is the argument list of, if any.
local function openFrame(toks, idx)
  local tok, prev = toks[idx], toks[idx - 1]
  local f = { open = tok.v, start = idx, args = 1 }
  if tok.v == "(" and isName(prev) and not KEYWORDS[prev.v] and not isDefinition(toks, idx) then
    f.name = prev.v
    if isOp(toks[idx - 2], ".") and isName(toks[idx - 3], "Locale")
        and (prev.v == "format" or prev.v == "plural") then
      f.locale = prev.v
    end
  elseif tok.v == "[" and isLocaleTable(toks, idx - 1) then
    f.locale = "L"
  end
  return f
end

-- toks[idx] is the `=` after a name, with depth brackets open and fr the innermost one:
-- the field or assignment target it sets (`label = …`, `x.title = …`, `local name = …`),
-- or nil. In `a, b = x, y` the values do not say which target they set.
local function assignedField(toks, idx, fr, depth)
  local j = idx - 1
  while isName(toks[j]) and (isOp(toks[j - 1], ".") or isOp(toks[j - 1], ":")) and isName(toks[j - 2]) do
    j = j - 2
  end
  if (not fr or fr.open ~= "{") and isOp(toks[j - 1], ",") then return nil end
  return { name = toks[idx - 1].v, depth = depth }
end

-- The string toks[idx] inside frame fr is the key of fr's locale helper: alone as the
-- first argument (L, format) or the second (plural).
local function isLocaleKey(toks, idx, fr)
  if not (fr and fr.locale and not fr.key) then return false end
  local after = toks[idx + 1]
  local alone = after and after.t == "op" and (after.v == "," or after.v == ")" or after.v == "]")
  local at = fr.locale == "plural" and (fr.args == 2 and isOp(toks[idx - 1], ","))
    or (fr.locale ~= "plural" and idx - 1 == fr.start)
  return (alone and at) and true or false
end

-- For method(obj, "Name", …) / call(obj.Name, obj, …), the token that names the called
-- method in the argument list f (reading up to toks[idx]), or nil.
local function methodNameToken(toks, f, idx)
  local shift = f.name == "method" and 2 or 1
  local commas, nameTok = 0, nil
  for j = f.start + 1, idx - 1 do
    local tj = toks[j]
    if tj.t == "op" and tj.v == "," then
      commas = commas + 1
      if commas >= shift then break end
    elseif f.name == "method" and commas == 1 and tj.t == "string" then
      nameTok = tj
    elseif f.name == "call" and commas == 0 and tj.t == "name" then
      nameTok = tj
    end
  end
  return nameTok, shift
end

-- The innermost call around toks[idx] that does more than wrap text, and the literal's
-- argument position in it; nil when a table or index (or nothing) is in the way.
local function enclosingCall(toks, stack, idx)
  for s = #stack, 1, -1 do
    local f = stack[s]
    if f.open ~= "(" then break end
    if f.name == "method" or f.name == "call" then
      local nameTok, shift = methodNameToken(toks, f, idx)
      if nameTok then return nameTok.v, f.args - shift end
      return f.name, f.args -- the name itself, or no name to read
    elseif f.name and not TRANSPARENT[f.name] then
      return f.name, f.args
    end
  end
  return nil, nil
end

function K.scan(src)
  local toks = K.tokenize(src)
  local out = { keys = {}, dynamic = {}, dotted = {}, strings = {} }
  -- open brackets: { open = "(" | "[" | "{", start = token index, name = the called
  -- function's name, locale = "L" | "format" | "plural", args = argument number, key }
  local stack = {}
  local field -- { name, depth }: the expression after `name =` being read

  for idx, tok in ipairs(toks) do
    local prev = toks[idx - 1]
    local fr = stack[#stack]
    if field and fieldEnded(field, tok, prev, #stack) then field = nil end

    if tok.t == "op" and (tok.v == "(" or tok.v == "[" or tok.v == "{") then
      stack[#stack + 1] = openFrame(toks, idx)
    elseif tok.t == "op" and (tok.v == ")" or tok.v == "]" or tok.v == "}") then
      local f = table.remove(stack)
      if f and f.locale and not f.key then
        out.dynamic[#out.dynamic + 1] = { line = toks[f.start].line, what = f.locale }
      end
    elseif tok.t == "op" and tok.v == "," and fr then
      fr.args = fr.args + 1
    elseif tok.t == "name" and isOp(prev, ".") and isLocaleTable(toks, idx - 2) then
      out.dotted[#out.dotted + 1] = { line = tok.line, name = tok.v }
    elseif tok.t == "op" and tok.v == "=" and isName(prev) then
      field = assignedField(toks, idx, fr, #stack)
    elseif tok.t == "string" then
      local wrapped = isLocaleKey(toks, idx, fr)
      if wrapped then
        fr.key = true
        out.keys[#out.keys + 1] = { key = tok.v, plural = fr.locale == "plural", line = tok.line, via = fr.locale }
      end
      local call, argi = enclosingCall(toks, stack, idx)
      out.strings[#out.strings + 1] = {
        value = tok.v, raw = tok.raw, line = tok.line, wrapped = wrapped,
        call = call, argi = argi, field = (field and not call) and field.name or nil,
        prev = prev and prev.v, after = toks[idx + 1] and toks[idx + 1].v,
      }
    end
  end
  return out
end

---------------------------------------------------------------------------
-- Files and keys.
---------------------------------------------------------------------------
local function q(s) return "'" .. tostring(s):gsub("'", "'\\''") .. "'" end

function K.isTranslation(rel)
  return rel:match("^Locales/[^/]+%.lua$") ~= nil and rel ~= "Locales/Locale.lua"
end

-- Every .lua file under root/PlayerCodex, relative to it, sorted; empty when the
-- directory does not exist.
local function luaFiles(root)
  local p = io.popen("cd " .. q((root or ".") .. "/" .. K.ADDON) .. " 2>/dev/null && find . -type f -name '*.lua'")
  local out = {}
  if p then
    for line in p:lines() do out[#out + 1] = (line:gsub("^%./", "")) end
    p:close()
  end
  table.sort(out)
  return out
end

local function filesWhere(root, translations)
  local out = {}
  for _, rel in ipairs(luaFiles(root)) do
    if K.isTranslation(rel) == translations then out[#out + 1] = rel end
  end
  return out
end

function K.FILES(root) return filesWhere(root, false) end

function K.TRANSLATIONS(root) return filesWhere(root, true) end

function K.read(root, rel)
  local f = assert(io.open((root or ".") .. "/" .. K.ADDON .. "/" .. rel, "r"))
  local src = f:read("*a")
  f:close()
  return src
end

function K.line(k)
  return (k.key:gsub("\n", "\\n")) .. (k.plural and " [plural]" or "")
end

function K.keys(root)
  local seen, list = {}, {}
  for _, rel in ipairs(K.FILES(root)) do
    for _, k in ipairs(K.scan(K.read(root, rel)).keys) do
      local id = k.key .. (k.plural and "\0p" or "")
      if not seen[id] then
        seen[id] = true
        list[#list + 1] = { key = k.key, plural = k.plural }
      end
    end
  end
  table.sort(list, function(a, b) return K.line(a) < K.line(b) end)
  return list
end

if mode == "--lib" then return K end

local root = mode or (((arg and arg[0]) or ""):match("^(.*)/tools/[^/]*$") or ".")
if #K.FILES(root) == 0 then
  io.stderr:write("locale-keys: no Lua files under " .. root .. "/" .. K.ADDON .. "\n")
  os.exit(1)
end
for _, k in ipairs(K.keys(root)) do io.write(K.line(k), "\n") end
