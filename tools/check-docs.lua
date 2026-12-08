-- Keeps the in-game checklist honest (TASK-021). Under a bare luajit, from the repo root or
-- by its path from any directory (not from inside tools/):
--   luajit tools/check-docs.lua [--prd <prd.md>]
-- Silent, exit 0 when all holds; else one problem a line on stderr, exit 1; 2: bad usage
-- or an unreadable file. Checklist (docs/testing/in-game-checklist.md): every task-list
-- line reads "- [ ] **AB-01** [Forever|Retail|Both] text", ids unique, each item under
-- "## Must-check…" (blocks the release) or "## Nice-to-check", both tiers non-empty.
-- --prd: the "### In-game trace" rows "| <ref> | <starts with> | <covered by> |": <ref>
-- is MENU-AC1 (first acceptance criterion of the (`MENU`) block) or a requirement id;
-- <starts with> is the exact start of its text; <covered by> lists checklist ids and
-- spec/…_spec.lua files (under the repo root). One row per acceptance criterion.
-- Cross-references: an id named in an item's text (BG-01) must be an item of the checklist;
-- with --prd, a pointer to a requirement or open question (COMPAT-007, OQ-001) must be one
-- of the PRD's (PRD-COMPAT-REQ-007, "- OQ-001").
-- Library: D = loadfile("tools/check-docs.lua")("--lib"): D.checklist, D.criteria,
-- D.requirements, D.trace, D.traceProblems(prd, items, exists), D.refProblems(items),
-- D.prdRefProblems(items, prd), and the text checks the spec runs on every shipped doc:
-- D.withoutCode, D.quoted, D.sourcePatterns, D.unknownQuoted, D.idRefs, D.commandProblems,
-- D.validDate. Lua 5.1, no requires.
local mode = ...

local D = {}

D.CHECKLIST = "docs/testing/in-game-checklist.md"
D.CLIENTS = { Forever = true, Retail = true, Both = true }
D.TIERS = { { "Must-check", "must" }, { "Nice-to-check", "nice" } }

local function lines(text)
  local out = {}
  for l in (text:gsub("\r\n", "\n") .. "\n"):gmatch("([^\n]*)\n") do out[#out + 1] = l end
  return out
end

local function trim(s) return (s:gsub("^%s+", ""):gsub("%s+$", "")) end

local function tierOf(heading)
  for _, t in ipairs(D.TIERS) do
    if heading:sub(1, #t[1]) == t[1] then return t[2] end
  end
  return nil
end

function D.checklist(text)
  local items, problems, seen, count, tier = {}, {}, {}, { must = 0, nice = 0 }, nil
  local function bad(n, msg) problems[#problems + 1] = ("checklist line %d: %s"):format(n, msg) end
  for n, line in ipairs(lines(text)) do
    local h = line:match("^##%s+(.-)%s*$")
    if h then tier = tierOf(h) end
    if line:match("^%s*[-*+]%s+%[.%]") then
      local id, client, rest = line:match("^%- %[ %] %*%*(%u%u%-%d%d)%*%* %[(%a+)%] (%S.*)$")
      if not id then
        bad(n, "an item reads '- [ ] **AB-01** [Forever|Retail|Both] text'")
      elseif not D.CLIENTS[client] then
        bad(n, ("%s: [%s] is not Forever, Retail or Both"):format(id, client))
      elseif seen[id] then
        bad(n, ("%s: also the id of line %d"):format(id, seen[id]))
      elseif not tier then
        bad(n, ("%s: outside the Must-check and Nice-to-check sections"):format(id))
      else
        seen[id] = n
        count[tier] = count[tier] + 1
        items[#items + 1] = { id = id, client = client, tier = tier, line = n, text = rest }
      end
    end
  end
  for _, t in ipairs(D.TIERS) do
    if count[t[2]] == 0 then problems[#problems + 1] = ("checklist: no item under '## %s'"):format(t[1]) end
  end
  return items, problems
end

-- The acceptance criteria, numbered per feature block: "### 3.3 Title (`MENU`)", then the
-- "- " bullets after its "**Acceptance criteria**" line, up to the next bold line,
-- heading or rule.
function D.criteria(prd)
  local list, byRef, area, on, k = {}, {}, nil, false, 0
  for n, line in ipairs(lines(prd)) do
    if line:match("^#") or line:match("^%-%-%-") or line:match("^%*%*") then
      on = false
      local a = line:match("^###%s+%d+%.%d+%s.-%(`(%u+)`%)%s*$")
      if a then area, k = a, 0 elseif line:match("^#") then area = nil end
      if area and line:match("^%*%*Acceptance criteria%*%*") then on = true end
    elseif on then
      local text = line:match("^%- (%S.*)$")
      if text then
        k = k + 1
        local c = { ref = ("%s-AC%d"):format(area, k), text = text, line = n }
        list[#list + 1] = c
        byRef[c.ref] = c
      end
    end
  end
  return list, byRef
end

-- The requirements: "- `PRD-AREA-REQ-NNN` text".
function D.requirements(prd)
  local out = {}
  for _, line in ipairs(lines(prd)) do
    local id, text = line:match("^%s*%- `(PRD%-%u+%-REQ%-%d+)` (.+)$")
    if id then out[id] = text end
  end
  return out
end

function D.trace(prd)
  local rows, problems, on = {}, {}, false
  for n, line in ipairs(lines(prd)) do
    if line:match("^#") then on = line:match("^###%s+In%-game trace%s*$") ~= nil
    elseif on and line:match("^|") and not line:match("^|%s*:?%-") then
      local cells = {}
      for cell in line:gmatch("|([^|]*)") do cells[#cells + 1] = trim(cell) end
      if cells[#cells] == "" then cells[#cells] = nil end
      if #cells ~= 3 then
        problems[#problems + 1] = ("PRD line %d: a trace row has 3 cells, not %d"):format(n, #cells)
      elseif cells[1] ~= "Ref" then
        local cover = {}
        for token in cells[3]:gmatch("[^,]+") do cover[#cover + 1] = (trim(token):gsub("^`(.*)`$", "%1")) end
        rows[#rows + 1] = { ref = cells[1], starts = cells[2], cover = cover, line = n }
      end
    end
  end
  if #rows == 0 then problems[#problems + 1] = "PRD: no rows under '### In-game trace'" end
  return rows, problems
end

function D.traceProblems(prd, items, exists)
  local rows, problems = D.trace(prd)
  local list, byRef = D.criteria(prd)
  local reqs = D.requirements(prd)
  local ids, done = {}, {}
  for _, item in ipairs(items) do ids[item.id] = true end
  local function bad(row, msg) problems[#problems + 1] = ("PRD line %d: %s: %s"):format(row.line, row.ref, msg) end
  for _, row in ipairs(rows) do
    local target = byRef[row.ref] and byRef[row.ref].text or reqs[row.ref]
    if target == nil then
      bad(row, "no such acceptance criterion or requirement")
    elseif done[row.ref] then
      bad(row, "a second row")
    elseif row.starts == "" or target:sub(1, #row.starts) ~= row.starts then
      bad(row, ("does not start with \"%s\""):format(row.starts))
    end
    done[row.ref] = true
    if #row.cover == 0 then bad(row, "covered by nothing") end
    for _, token in ipairs(row.cover) do
      if token:match("^%u%u%-%d%d$") then
        if not ids[token] then bad(row, token .. " is not in the checklist") end
      elseif token:match("^spec/.+_spec%.lua$") then
        if not exists(token) then bad(row, token .. " does not exist") end
      else
        bad(row, ("'%s' is neither a checklist id nor a spec file"):format(token))
      end
    end
  end
  for _, c in ipairs(list) do
    if not done[c.ref] then
      problems[#problems + 1] = ("PRD line %d: %s has no trace row"):format(c.line, c.ref)
    end
  end
  return problems
end

---------------------------------------------------------------------------
-- Cross-references
---------------------------------------------------------------------------
local function idSet(items)
  local ids = {}
  for _, item in ipairs(items) do ids[item.id] = true end
  return ids
end

-- The checklist ids (BG-01) a text names that are not in ids: { "BG-92", ... } in order.
function D.idRefs(text, ids)
  local bad = {}
  for id in text:gmatch("%f[%w](%u%u%-%d%d)%f[%W]") do
    if not ids[id] then bad[#bad + 1] = id end
  end
  return bad
end

-- The ids an item's text names that no item has, one problem each.
function D.refProblems(items)
  local ids, problems = idSet(items), {}
  for _, item in ipairs(items) do
    for _, id in ipairs(D.idRefs(item.text, ids)) do
      problems[#problems + 1] = ("checklist line %d: %s names %s, which is not an item"):format(item.line, item.id, id)
    end
  end
  return problems
end

-- The PRD's open questions: "- OQ-001 ...".
function D.questions(prd)
  local out = {}
  for _, line in ipairs(lines(prd)) do
    local n = line:match("^%s*%- OQ%-(%d+)%f[%D]")
    if n then out["OQ-" .. n] = true end
  end
  return out
end

-- A pointer in an item's text to a requirement (COMPAT-007: PRD-COMPAT-REQ-007) or to an
-- open question (OQ-001) that the PRD does not have.
function D.prdRefProblems(items, prd)
  local reqs, questions, problems = D.requirements(prd), D.questions(prd), {}
  for _, item in ipairs(items) do
    for area, n in item.text:gmatch("%f[%w](%u+)%-(%d%d%d)%f[%W]") do
      local ok
      if area == "OQ" then ok = questions["OQ-" .. n] else ok = reqs[("PRD-%s-REQ-%s"):format(area, n)] ~= nil end
      if not ok then
        problems[#problems + 1] = ("checklist line %d: %s points to %s-%s, which the PRD does not have")
          :format(item.line, item.id, area, n)
      end
    end
  end
  return problems
end

---------------------------------------------------------------------------
-- Text checks (the spec runs them on every shipped doc against the build)
---------------------------------------------------------------------------
-- The text with its `code spans` blanked out (same lines).
function D.withoutCode(text)
  return (text:gsub("`[^`\n]*`", " "))
end

-- The straight-quoted strings of a text outside code spans: { { text, line } }. Straight
-- "double quotes" mark what the addon itself shows (checked against its strings); curly
-- quotes mark anything else: Blizzard's text, what the player types, other languages. A
-- quote that opens an attribute (alt="...") is not one.
function D.quoted(text)
  local out = {}
  for n, line in ipairs(lines(D.withoutCode(text))) do
    local pos = 1
    while true do
      local a = line:find('"', pos, true)
      if not a then break end
      local b = line:find('"', a + 1, true)
      if not b then break end
      if line:sub(a - 1, a - 1) ~= "=" then out[#out + 1] = { text = line:sub(a + 1, b - 1), line = n } end
      pos = b + 1
    end
  end
  return out
end

-- Without trailing punctuation and ellipses: a quote may stop at a colon or "…".
local function trimEnd(s)
  while true do
    local t = s:gsub("…$", ""):gsub("[%s:;,%.!%?]$", "")
    if t == s then return t end
    s = t
  end
end

-- %s takes any text; %d and %f a number ("1,250", "-2", "0.5") or one letter for it ("N notes"):
-- with any text, "and %d more" accepted "Type more." (DK88).
local function toPattern(s)
  s = s:gsub("%%%%", "\1"):gsub("%%[%d%$%.]*s", "\2"):gsub("%%[%d%$%.]*[df]", "\3")
  s = s:gsub("[%^%$%(%)%%%.%[%]%*%+%-%?]", "%%%0")
  return "^" .. s:gsub("\1", "%%%%"):gsub("\2", ".+"):gsub("\3", "%%-?[%%d,%%.]*%%a?") .. "$"
end

-- The Lua patterns that accept text the addon can show from one of its strings (an English
-- key or plural form, %s for any text and %d for a number): the whole string, or any run of its
-- words (a doc may quote "adapter off" of "%s adapter off: %s is missing"). A run with fewer
-- than three letters of its own ("%d", "%dd") is no pattern: it would accept anything.
function D.sourcePatterns(source)
  source = source:match("^(.-)@@") or source
  local words = {}
  for w in source:gmatch("%S+") do words[#words + 1] = w end
  local out = {}
  for i = 1, #words do
    for j = i, #words do
      local run = trimEnd(table.concat(words, " ", i, j))
      local literal = run:gsub("%%%%", "%%"):gsub("%%[%d%$%.]*[sdf]", "")
      if #literal:gsub("[^%a\128-\255]", "") >= 3 then out[#out + 1] = toPattern(run) end
    end
  end
  return out
end

-- The problems of the straight-quoted strings of a text that no source can show.
function D.unknownQuoted(text, sources)
  local patterns, problems = {}, {}
  for _, source in ipairs(sources) do
    for _, p in ipairs(D.sourcePatterns(source)) do patterns[#patterns + 1] = p end
  end
  for _, q in ipairs(D.quoted(text)) do
    local s, known = trimEnd(q.text), false
    for _, p in ipairs(patterns) do
      if s:find(p) then known = true; break end
    end
    if not known then
      problems[#problems + 1] = ('line %d: "%s" is not text the addon shows'):format(q.line, q.text)
    end
  end
  return problems
end

-- The slash commands a text names: in code spans (the span's first word and its rest) and
-- bare in prose. { { cmd, args, span, line } }
function D.commands(text)
  local out = {}
  for n, line in ipairs(lines(text)) do
    for span in line:gmatch("`([^`]*)`") do
      local cmd = span:match("^(/%a+)")
      if cmd then out[#out + 1] = { cmd = cmd, args = trim(span:sub(#cmd + 1)), span = true, line = n } end
    end
    local prose = line:gsub("`[^`]*`", "\1")
    local pos = 1
    while true do
      local a, b = prose:find("/%a+", pos)
      if not a then break end
      local before, after = prose:sub(a - 1, a - 1), prose:sub(b + 1, b + 1)
      if (a == 1 or before:match("[%s%(\"“]")) and not after:match("[/_%.%-%w]") then
        out[#out + 1] = { cmd = prose:sub(a, b), args = "", span = false, line = n }
      end
      pos = b + 1
    end
  end
  return out
end

-- cfg.addon: the addon's commands, lower case; cfg.other: Blizzard's commands the docs may
-- name; cfg.subs: the addon's subcommand words, lower case. The addon reads any other
-- text after its command as a character name, so what a doc shows after it is a
-- subcommand, or a name: a <placeholder>, a Capitalised name, or one with a hyphen
-- (thrall-doomhammer). A lone lower-case word (dbg, status) is a made-up subcommand.
function D.commandProblems(text, cfg)
  local problems = {}
  local function bad(c, msg) problems[#problems + 1] = ("line %d: %s %s"):format(c.line, c.cmd, msg) end
  for _, c in ipairs(D.commands(text)) do
    local lower = c.cmd:lower()
    if cfg.addon[lower] then
      local a = c.args:lower()
      local nameish = c.args:match("^[<%u]") or c.args:find("-", 1, true)
      if c.span and a ~= "" and not cfg.subs[a] and not nameish then
        bad(c, ("takes no '%s': it is not a subcommand and does not look like a name"):format(c.args))
      end
    elseif not cfg.other[lower] then
      bad(c, "is not a command of the addon or one of Blizzard's the docs may name")
    end
  end
  return problems
end

-- A real calendar date "YYYY-MM-DD".
function D.validDate(s)
  local y, m, d = s:match("^(%d%d%d%d)%-(%d%d)%-(%d%d)$")
  if not y then return false end
  y, m, d = tonumber(y), tonumber(m), tonumber(d)
  if m < 1 or m > 12 or d < 1 then return false end
  local days = ({ 31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31 })[m]
  if m == 2 and (y % 4 == 0 and (y % 100 ~= 0 or y % 400 == 0)) then days = 29 end
  return d <= days
end

if mode == "--lib" then return D end

local function read(path)
  local f = io.open(path, "rb")
  if not f then
    io.stderr:write("check-docs: cannot read " .. path .. "\n")
    os.exit(2)
  end
  local s = f:read("*a")
  f:close()
  return s
end

local args, prd = { ... }, nil
if args[1] == "--prd" then
  prd = args[2]
  if not prd or args[3] then
    io.stderr:write("usage: luajit tools/check-docs.lua [--prd <prd.md>]\n")
    os.exit(2)
  end
elseif #args > 0 then
  io.stderr:write("usage: luajit tools/check-docs.lua [--prd <prd.md>]\n")
  os.exit(2)
end

local root = (arg and arg[0] or ""):match("^(.*)/tools/[^/]+$") or "."
local items, problems = D.checklist(read(root .. "/" .. D.CHECKLIST))
for _, p in ipairs(D.refProblems(items)) do problems[#problems + 1] = p end
if prd then
  local function exists(p)
    local f = io.open(root .. "/" .. p, "rb")
    if f then f:close() end
    return f ~= nil
  end
  local text = read(prd)
  for _, p in ipairs(D.traceProblems(text, items, exists)) do problems[#problems + 1] = p end
  for _, p in ipairs(D.prdRefProblems(items, text)) do problems[#problems + 1] = p end
end
for _, p in ipairs(problems) do io.stderr:write(p .. "\n") end
os.exit(#problems == 0 and 0 or 1)
