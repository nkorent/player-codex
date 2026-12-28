-- Static rules for the shipped addon (Non-interference contract, No Shipped Font).
--   rules.RULES            [name] = what the rule forbids
--   rules.lex(src) -> code  src with comments replaced by spaces (newlines kept), so
--                          positions and line numbers line up; strings are kept
--   rules.checkFile(path) -> { {rule, file, line, text[, what]}, ... }
--   rules.scan(dir) -> violations, visited
--                          every .lua / .xml / .toc under dir, plus any font file
--   rules.format(violations) -> "file:line: [rule] text" lines ("" when none)
--   rules.vetOrder(path, spec) -> violations  the vet-before-use order of one function
--                          (a secret is compared or keyed only after Guard.CanRead)
--   rules.lockFirst(path, spec) -> violations  the lock check is the first thing an entry point
--                          evaluates (SAFE-009: no game value is read while chat is locked)
--   rules.globalReads(path) -> names  every global the file reads (GGET, in every
--                          function, spec/helpers/bcreads.lua), once each, sorted
--   rules.hookScript(path) -> violations  the HookScript rule (DR-014 amended, TASK-034), for
--                          a .lua file under PlayerCodex/Integrations/GroupFinder/ or
--                          PlayerCodex/Integrations/Lists/; {} for any other file
--
-- What each file kind is checked for:
--   .lua  send, font, hook, secure, lib, menu (comments stripped; strings kept), and global
--         (on the bytecode, spec/helpers/bcglobals.lua; allowlist in own_globals.lua);
--         hook: hooksecurefunc anywhere, but for the DR-014 allowlist (rules.HOOK_ALLOWED) and,
--         in ForeverMenu.lua only, hooksecurefunc(Menu, "PopulateDescription", ...);
--         and ScrollUtil's frame callbacks anywhere, but for DR-016's one form in Lists.lua;
--         menu: ModifyMenu anywhere, but for the tags DR-014 allows in their files (rules.MENU_ALLOWED)
--   .xml  send, font, hook, secure, lib, menu (raw text)
--   .toc  lib (raw text)
local shell = require("spec.helpers.shell")

local M = {}

M.RULES = {
  send = "chat or addon-message sending (NFR-005/007)",
  font = "SetFont or a font file (No Shipped Font)",
  global = "a write to a global or into one outside our names, or _G / getfenv / setfenv / getglobal / setglobal (NFR-003)",
  hook = "hooksecurefunc outside the DR-014 allowlist and its one table form, or a ScrollUtil frame callback outside DR-016's one form (NFR-003)",
  lib = "an embedded library: LibStub or Libs\\ (NFR-011)",
  secure = "a secure template or handler (NFR-003)",
  menu = "Menu.ModifyMenu outside its tags and files (DR-014, amended in M8)",
}

---------------------------------------------------------------------------
-- Lexer.
---------------------------------------------------------------------------
local function spaces(s) return (s:gsub("[^\n]", " ")) end

function M.lex(src)
  local code = {}
  local function emit(c) code[#code + 1] = c end
  local i, n = 1, #src
  while i <= n do
    local c = src:sub(i, i)
    local level = src:match("^%[(=*)%[", c == "-" and i + 2 or i)
    if c == "-" and src:sub(i + 1, i + 1) == "-" then
      local j
      if level then
        local _, e = src:find("]" .. level .. "]", i + 4 + #level, true)
        j = e or n
      else
        j = (src:find("\n", i, true) or n + 1) - 1
      end
      emit(spaces(src:sub(i, j)))
      i = j + 1
    elseif c == '"' or c == "'" then
      local j = i + 1
      while j <= n do
        local d = src:sub(j, j)
        if d == "\\" then
          j = j + 2
        elseif d == c or d == "\n" then
          break
        else
          j = j + 1
        end
      end
      j = math.min(j, n)
      emit(src:sub(i, j))
      i = j + 1
    elseif c == "[" and level then
      local _, e = src:find("]" .. level .. "]", i + 2 + #level, true)
      e = e or n
      emit(src:sub(i, e))
      i = e + 1
    else
      emit(c)
      i = i + 1
    end
  end
  return table.concat(code)
end

local function lines(s)
  local out = {}
  for line in (s .. "\n"):gmatch("([^\n]*)\n") do out[#out + 1] = line end
  return out
end

---------------------------------------------------------------------------
-- Text rules: patterns over a line. `lower` patterns match the lowercased line.
---------------------------------------------------------------------------
local function word(w) return "%f[%w_]" .. w .. "%f[^%w_]" end

local TEXT_RULES = {
  send = { word("SendChatMessage"), word("SendAddonMessage"), word("RegisterAddonMessagePrefix"),
    word("BNSendWhisper") },
  font = { "%f[%w_]SetFont%s*%(", lower = { "%.ttf", "%.otf", "fonts[\\/]" } },
  hook = { word("hooksecurefunc"), word("AddInitializedFrameCallback"), word("AddAcquiredFrameCallback"),
    word("AddReleasedFrameCallback") },
  lib = { word("LibStub"), "%f[%w_]Libs[\\/]" },
  secure = { "%f[%w]Secure%w*Template", "%f[%w]SecureHandler" },
  menu = { word("ModifyMenu") },
}

local function matchesRule(spec, line)
  for _, p in ipairs(spec) do
    if line:find(p) then return true end
  end
  local lowered = line:lower()
  for _, p in ipairs(spec.lower or {}) do
    if lowered:find(p) then return true end
  end
  return false
end

-- DR-014: the one allowed hook form, hooksecurefunc("<name>", ...) with a string-literal first
-- argument naming one of these globals, in a .lua file right under
-- PlayerCodex/Integrations/GroupFinder/. Any other mention of hooksecurefunc is a violation.
M.HOOK_ALLOWED = {
  LFGBrowseSearchEntry_Update = true, LFGBrowseSearchEntryTooltip_UpdateAndShow = true,
  LFGListSearchEntry_Update = true, LFGListUtil_SetSearchEntryTooltip = true,
  LFGListApplicationViewer_UpdateApplicantMember = true,
}
local HOOK_FILES = "PlayerCodex/Integrations/GroupFinder/[^/]+%.lua$"
-- DR-014 (amended, M8): the one table form allowed anywhere, in this file only.
local TABLE_HOOK_FILE = "PlayerCodex/Integrations/GroupFinder/ForeverMenu%.lua$"
local TABLE_HOOK = "%f[%w_]hooksecurefunc%s*%(%s*Menu%s*,%s*([\"'])PopulateDescription%1%s*,"
-- DR-014 (amended, 1.2.0, TASK-051): the kick's post-hook, the second table form, in this file only.
local GROUP_HOOK_FILE = "PlayerCodex/Integrations/Group%.lua$"
local GROUP_HOOK = "%f[%w_]hooksecurefunc%s*%(%s*C_PartyInfo%s*,%s*([\"'])UninviteUnit%1%s*,"

-- DR-016 (TASK-035): ScrollUtil.AddInitializedFrameCallback(<box>, <fn>, <owner>, true), names as
-- its first three arguments and true last, in PlayerCodex/Integrations/Lists/Lists.lua only;
-- ScrollUtil's other frame callbacks nowhere.
local LISTS_FILE = "PlayerCodex/Integrations/Lists/Lists%.lua$"
local SCROLL_FORM = "%f[%w_]ScrollUtil%.AddInitializedFrameCallback%(%s*[%w_]+%s*,%s*[%w_]+%s*,%s*[%w_]+%s*,%s*true%s*%)"

local function allowedHooks(file, line)
  local rest = line
  if file:find(HOOK_FILES) then
    rest = rest:gsub("%f[%w_]hooksecurefunc%s*%(%s*([\"'])([%w_]+)%1%s*,", function(_, target)
      if M.HOOK_ALLOWED[target] then return "" end
    end)
    if file:find(TABLE_HOOK_FILE) then rest = rest:gsub(TABLE_HOOK, "") end
  end
  if file:find(GROUP_HOOK_FILE) then rest = rest:gsub(GROUP_HOOK, "") end
  if file:find(LISTS_FILE) then rest = rest:gsub(SCROLL_FORM, "") end
  return not matchesRule(TEXT_RULES.hook, rest)
end

-- DR-014 (amended in M8): Menu.ModifyMenu passes only in these files, each with its own tag
-- form; any other mention of ModifyMenu (another tag or form, a computed tag, an alias, another
-- file, XML) is a violation. Each pattern is removed from the lexed line, then nothing may be left.
M.MENU_ALLOWED = {
  ["PlayerCodex/Integrations/Menu.lua"] = { "%f[%w_]Menu%.ModifyMenu%(%s*([\"'])MENU_UNIT_%1%s*%.%." },
  ["PlayerCodex/Integrations/GroupFinder/RetailMenu.lua"] = {
    "%f[%w_]Menu%.ModifyMenu%(%s*([\"'])MENU_LFG_FRAME_SEARCH_ENTRY%1%s*,",
    "%f[%w_]Menu%.ModifyMenu%(%s*([\"'])MENU_LFG_FRAME_MEMBER_APPLY%1%s*,",
  },
}

-- The MENU_ALLOWED forms of the file path is (the path itself, or one ending in "/" .. it), or nil.
local function menuForms(file)
  for rel, forms in pairs(M.MENU_ALLOWED) do
    if file == rel or file:sub(-(#rel + 1)) == "/" .. rel then return forms end
  end
end

local function allowedMenus(file, line)
  local forms = menuForms(file)
  if not forms then return false end
  local rest = line
  for _, form in ipairs(forms) do rest = rest:gsub(form, "") end
  return not rest:find(word("ModifyMenu"))
end

-- DR-018 (1.3.0, TASK-053): the share's addon messages, in Integrations/Share.lua only, and only as
-- C_ChatInfo.SendAddonMessage(...) and C_ChatInfo.RegisterAddonMessagePrefix(...) calls; anything
-- of the send rule left on the line (SendChatMessage, BNSendWhisper, a bare or aliased call) fails.
-- Share.lua (1.3.0, DR-018) and GuildSync.lua (1.5.0, DR-019) are the only files that send.
local SEND_FILES = { "PlayerCodex/Integrations/Share%.lua$", "PlayerCodex/Integrations/GuildSync%.lua$" }
local SEND_FORMS = { "%f[%w_]C_ChatInfo%.SendAddonMessage%s*%(", "%f[%w_]C_ChatInfo%.RegisterAddonMessagePrefix%s*%(" }

local function allowedSend(file, line)
  local allowed = false
  for _, pattern in ipairs(SEND_FILES) do
    if file:find(pattern) then allowed = true end
  end
  if not allowed then return false end
  local rest = line
  for _, form in ipairs(SEND_FORMS) do rest = rest:gsub(form, "") end
  return not matchesRule(TEXT_RULES.send, rest)
end

local ALLOWED = { hook = allowedHooks, menu = allowedMenus, send = allowedSend }

local function checkText(textLines, names, file, raw, out)
  for n, line in ipairs(textLines) do
    for _, name in ipairs(names) do
      if matchesRule(TEXT_RULES[name], line) and not (ALLOWED[name] and ALLOWED[name](file, line)) then
        out[#out + 1] = { rule = name, file = file, line = n, text = raw[n] }
      end
    end
  end
end

---------------------------------------------------------------------------
-- The global rule (Lua only), on the compiled bytecode: see spec/helpers/bcglobals.lua.
-- It sees every function and block, not just column-0 statements, and _G indexing
-- with a computed key.
---------------------------------------------------------------------------
local BCGLOBALS = shell.ROOT .. "/spec/helpers/bcglobals.lua"

local function checkGlobals(path, raw, out)
  local code, listing = shell.run("env -u LUA_PATH -u LUA_CPATH -u LUA_PATH_5_1 -u LUA_CPATH_5_1 luajit "
    .. shell.q(BCGLOBALS) .. " " .. shell.q(path))
  assert(code == 0, "bcglobals failed on " .. path .. ": " .. listing)
  for n, what in listing:gmatch("(%d+)\t([^\n]+)") do
    n = tonumber(n)
    out[#out + 1] = { rule = "global", file = path, line = n, text = raw[n], what = what }
  end
end

---------------------------------------------------------------------------
-- Files and trees.
---------------------------------------------------------------------------
local function read(path)
  local f = assert(io.open(path, "rb"))
  local s = f:read("*a")
  f:close()
  return s
end

local LUA_TEXT_RULES = { "send", "font", "hook", "secure", "lib", "menu" }

function M.checkFile(path)
  local src = read(path)
  local raw = lines(src)
  local out = {}
  if path:match("%.lua$") then
    local codeLines = lines((M.lex(src)))
    checkText(codeLines, LUA_TEXT_RULES, path, raw, out)
    checkGlobals(path, raw, out)
  elseif path:match("%.xml$") then
    checkText(raw, LUA_TEXT_RULES, path, raw, out)
  elseif path:match("%.toc$") then
    checkText(raw, { "lib" }, path, raw, out)
  end
  table.sort(out, function(a, b)
    if a.line ~= b.line then return a.line < b.line end
    return a.rule < b.rule
  end)
  return out
end

function M.scan(dir)
  local code, listing = shell.run("find " .. shell.q(dir) .. " -type f | sort")
  assert(code == 0, "find failed: " .. listing)
  local violations, visited = {}, {}
  for path in listing:gmatch("[^\n]+") do
    local lower = path:lower()
    if lower:match("%.ttf$") or lower:match("%.otf$") then
      violations[#violations + 1] = { rule = "font", file = path, line = 0, text = "font file" }
      visited[#visited + 1] = path
    elseif path:match("%.lua$") or path:match("%.xml$") or path:match("%.toc$") then
      visited[#visited + 1] = path
      for _, v in ipairs(M.checkFile(path)) do violations[#violations + 1] = v end
    end
  end
  return violations, visited
end

function M.format(violations)
  local out = {}
  for _, v in ipairs(violations) do
    out[#out + 1] = ("%s:%d: [%s] %s"):format(v.file, v.line, v.rule, v.text or "")
  end
  return table.concat(out, "\n")
end

-- The vet-order rule: a value from the game must be handed to its vetting function
-- (Guard.CanRead) before anything else touches it. On the client a comparison, a table
-- key or a truth test of a secret raises, and Lua 5.1 cannot make a fake sentinel raise
-- there (spec/helpers/secret.lua), so no dynamic test sees a compare placed before the
-- vetting. This rule reads the source instead:
--   rules.vetOrder(path, { fn, var, vetter[, from] }) -> { {rule = "vet", file, line, text, what}, ... }
--     fn      the function's name as written after `function` ("Client.PlayerRealm",
--             "readable"); its body runs to the first `end` at column 0
--     var     the variable holding the value (a parameter, or a local set by `from`)
--     vetter  the vetting call as written ("Guard.CanRead", "canRead")
--     from    plain text in the body after which var is live (omit for a parameter)
--   The first mention of var after that point must be the argument of vetter(var).
--   Comments are ignored; a mention after a `.` is a field, not the variable. It does
--   not follow aliases: the rule is a guard on the shape of the few functions that
--   vet, not a taint analysis.
local function lineOf(code, at)
  return select(2, code:sub(1, at):gsub("\n", "")) + 1
end

-- A function's header and body in comment-free code: `function NAME(` by its name, or an
-- anonymous one by plain text that opens it (`opens`). The body runs from the header's
-- line end to the first `end` at column 0. Returns headerAt, bodyStart, bodyEnd.
local function locate(code, path, fn, opens, who)
  local headerAt
  if opens then
    headerAt = code:find(opens, 1, true)
    assert(headerAt, ("%s: no `%s` in %s"):format(who, opens, path))
  else
    headerAt = code:find("%f[%w_]function%s+" .. fn:gsub("%p", "%%%0") .. "%s*%(")
    assert(headerAt, ("%s: no `function %s(` in %s"):format(who, fn, path))
  end
  local bodyStart = assert(code:find("\n", headerAt, true), who .. ": no body")
  local bodyEnd = assert(select(2, code:find("\nend%f[^%w_]", bodyStart)),
    ("%s: %s has no `end` at column 0 in %s"):format(who, fn or opens, path))
  return headerAt, bodyStart, bodyEnd
end

function M.vetOrder(path, spec)
  local src = read(path)
  local code = M.lex(src)
  local raw = lines(src)
  local headerAt, bodyStart, bodyEnd = locate(code, path, spec.fn, nil, "vetOrder")
  local live = bodyStart
  if spec.from then
    local _, e = code:find(spec.from, bodyStart, true)
    assert(e and e <= bodyEnd, ("vetOrder: `%s` is not in %s"):format(spec.from, spec.fn))
    live = e + 1
  end
  local function violation(at, what)
    local n = lineOf(code, at)
    return { { rule = "vet", file = path, line = n, text = raw[n], what = what } }
  end
  local var = "%f[%w_]" .. spec.var .. "%f[^%w_]"
  local at = live
  while true do
    at = code:find(var, at)
    if not at or at > bodyEnd then
      return violation(headerAt, ("%s never reaches %s(%s)"):format(spec.fn, spec.vetter, spec.var))
    end
    if code:sub(at - 1, at - 1) ~= "." then break end
    at = at + 1
  end
  local call = spec.vetter .. "("
  local callAt = at - #call
  local ok = callAt >= 1 and code:sub(callAt, at - 1) == call
    and not code:sub(callAt - 1, callAt - 1):find("[%w_.]")
    and code:sub(at + #spec.var, at + #spec.var) == ")"
  if ok then return {} end
  return violation(at, ("%s is used before it reaches %s(%s)"):format(spec.var, spec.vetter, spec.var))
end

-- The lock-first rule (SAFE-009): while chat is restricted an entry point returns before
-- it reads any value the game gave it, and Lua 5.1 cannot make a fake sentinel raise on
-- type(), `== nil`, a truth test or a table key (spec/helpers/secret.lua). So no dynamic
-- test sees such a read placed ahead of the lock check. This rule pins the order in the
-- source instead: the body starts with the gate, so nothing is evaluated before it.
--   rules.lockFirst(path, { fn | opens, first[, only] }) -> { {rule = "lock", file, line, text, what} }
--     fn      the function's name as written after `function`
--     opens   plain text that opens an anonymous function (its header), instead of fn
--     first   the body's first statement as code (comments and the spacing between
--             words do not count), e.g. "if paused() then return a end"
--     only    true: the body is that one statement and nothing else (a closure that only
--             hands its arguments on); otherwise anything may follow the first statement
--   The body runs to the first `end` at column 0.
local function squash(s) return (s:gsub("%s+", " "):gsub("^ ", ""):gsub(" $", "")) end

function M.lockFirst(path, spec)
  local src = read(path)
  local code = M.lex(src)
  local raw = lines(src)
  local headerAt, bodyStart, bodyEnd = locate(code, path, spec.fn, spec.opens, "lockFirst")
  local body = code:sub(bodyStart, bodyEnd - 4)
  local want = squash(spec.first)
  local have = squash(body)
  local ok
  if spec.only then
    ok = have == want
  else
    ok = have == want or have:sub(1, #want + 1) == want .. " "
  end
  if ok then return {} end
  local first = body:find("%S")
  local n = lineOf(code, first and bodyStart + first - 1 or headerAt)
  local name = spec.fn or spec.opens
  return { { rule = "lock", file = path, line = n, text = raw[n],
    what = ("%s does not %s `%s`"):format(name, spec.only and "consist of only" or "start with", spec.first) } }
end

-- The HookScript rule (DR-014 amended, TASK-034). In a .lua file under PlayerCodex/Integrations/
-- GroupFinder/ or PlayerCodex/Integrations/Lists/, where the hooked frames are Blizzard's, every
-- HookScript is a method call whose first argument is one of these string literals, or the type
-- check type(<name>.HookScript); any other mention there is a violation (another script, a computed
-- or concatenated name, a dot call, an alias). Other files are not checked: their HookScript calls
-- are on frames of our own and the Chattynator exception, and a text rule cannot tell Blizzard's
-- frames from ours, so the folder is the boundary.
M.HOOKSCRIPT_ALLOWED = { PreClick = true, PostClick = true, OnEnter = true, OnLeave = true, OnHide = true }
local HOOKSCRIPT_FILES = { "PlayerCodex/Integrations/GroupFinder/.+%.lua$", "PlayerCodex/Integrations/Lists/.+%.lua$" }

function M.hookScript(path)
  local checked = false
  for _, p in ipairs(HOOKSCRIPT_FILES) do checked = checked or path:find(p) ~= nil end
  if not checked then return {} end
  local src = read(path)
  local raw, out = lines(src), {}
  for n, line in ipairs(lines((M.lex(src)))) do
    local rest = line:gsub(":%s*HookScript%s*%(%s*([\"'])([%w_]+)%1%s*,", function(_, script)
      if M.HOOKSCRIPT_ALLOWED[script] then return "" end
    end)
    rest = rest:gsub("%f[%w_]type%s*%(%s*[%w_]+%.HookScript%s*%)", "")
    if rest:find(word("HookScript")) then out[#out + 1] = { rule = "hookscript", file = path, line = n, text = raw[n] } end
  end
  return out
end

local BCREADS = shell.ROOT .. "/spec/helpers/bcreads.lua"

-- The globals a Lua file reads (GGET, every function), once each, sorted by byte.
function M.globalReads(path)
  local code, listing = shell.run("env -u LUA_PATH -u LUA_CPATH -u LUA_PATH_5_1 -u LUA_CPATH_5_1 luajit "
    .. shell.q(BCREADS) .. " " .. shell.q(path))
  assert(code == 0, "bcreads failed on " .. path .. ": " .. listing)
  local seen, out = {}, {}
  for name in listing:gmatch("%d+\t([^\n]+)") do
    if not seen[name] then
      seen[name] = true
      out[#out + 1] = name
    end
  end
  table.sort(out)
  return out
end

return M
