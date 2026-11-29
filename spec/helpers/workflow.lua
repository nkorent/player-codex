-- GitHub Actions as data, for spec/tools/release_workflow_spec.lua: reads the release
-- workflow and runs its job's steps on this machine as a fresh runner would.
--
-- It supports what .github/workflows/release.yml uses and raises on everything else
-- ("workflow YAML line N: ..." or a message naming the construct): a reader that guessed
-- would test a different file than the one GitHub runs. A construct the workflow starts
-- to use fails its specs until it is added here, with a spec of its own.
--
--   workflow.parse(text)      the YAML as Lua tables: block mappings with plain keys, "- "
--                             lists, plain and "double quoted" scalars (no backslashes),
--                             true/false, a flow list of one "item", "|" literal blocks
--                             and comments. YAML 1.1 and 1.2 read `on`, `yes`, `no` and
--                             `off` differently: the workflow avoids them (only `on` is
--                             a key, and GitHub reads it as the word).
--   workflow.load(path)       parse(the file at path)
--   workflow.rubyDiff(path)   compares load(path) with Ruby's YAML (Psych): nil when they
--                             agree, a message when not, "no ruby" without Ruby
--   workflow.eval(expr, ctx)  an `if:` expression: 'strings', true, false, the names
--                             github.event_name, github.ref_name, inputs.*, secrets.* and
--                             vars.*, and == && ||. As GitHub evaluates them
--                             (docs.github.com/en/actions/reference/workflows-and-actions/
--                             expressions): && and || give one of their operands; false,
--                             "" and null are falsy, any other string is truthy; strings
--                             compare without case. == between anything but two strings,
--                             numbers, ! != ( ), functions and other names raise.
--   workflow.run(wf, ctx)     runs the workflow's only job; ctx = { event, ref_name, inputs,
--                             secrets, vars, cwd, env }. A step runs when every earlier step
--                             succeeded and its `if:` is truthy (GitHub adds success() to an
--                             `if:` without a status function; status functions raise).
--                             `uses:` steps: only actions/checkout, which ctx.cwd stands in
--                             for. `run:` steps: run in ctx.cwd as
--                             `bash --noprofile --norc -eo pipefail <file>` when the job's
--                             defaults.run.shell is bash, else `bash -e <file>` (GitHub's
--                             Linux default), with a clean environment: ctx.env (PATH and the
--                             stub settings), GITHUB_EVENT_NAME, GITHUB_REF_NAME, then the
--                             job's and the step's env, with ${{ }} filled in (an unset
--                             secret or variable is ""). A ${{ }} in a run script raises: the
--                             values reach bash through env. Returns { ok = <job succeeded>,
--                             steps = { { name, ran, code, out, env } ... } } in file order.
local shell = require("spec.helpers.shell")

local M = {}

---------------------------------------------------------------------------
-- YAML subset
---------------------------------------------------------------------------
function M.parse(text)
  local lines = {}
  for line in (text:gsub("\n?$", "\n")):gmatch("([^\n]*)\n") do lines[#lines + 1] = line end
  local i = 1

  local function err(msg, n) error(("workflow YAML line %d: %s"):format(n or i, msg), 0) end
  local function indentOf(line) return #line:match("^ *") end
  local function skip()
    while i <= #lines do
      local line = lines[i]
      if line:match("^ *\t") then err("tab in the indentation") end
      if not (line:match("^%s*$") or line:match("^%s*#")) then return end
      i = i + 1
    end
  end

  local function afterQuote(rest, n)
    if not (rest:match("^%s*$") or rest:match("^%s+#")) then err("text after a quoted scalar", n) end
  end

  local function scalar(s, n)
    local first = s:sub(1, 1)
    if first == '"' then
      local body, rest = s:match('^"([^"]*)"(.*)$')
      if not body then err("unclosed double quote", n) end
      if body:find("\\", 1, true) then err("a backslash in a double-quoted scalar", n) end
      afterQuote(rest, n)
      return body
    elseif first == "[" then
      local item, rest = s:match('^%[%s*"([^"\\]*)"%s*%](.*)$')
      if not item then err("unsupported flow list (only [\"one item\"])", n) end
      afterQuote(rest, n)
      return { item }
    end
    if first:match("[{&*!|>%%@`']") then err("unsupported YAML at '" .. first .. "'", n) end
    local v = (s:gsub("%s+#.*$", "")):match("^(.-)%s*$")
    if v:find(": ", 1, true) or v:sub(-1) == ":" then err("a plain scalar with ': ' in it", n) end
    if v == "" or v == "~" or v == "null" then err("an empty or null value", n) end
    if v == "true" then return true end
    if v == "false" then return false end
    return v
  end

  local function literal(parentIndent)
    local body, ind = {}, nil
    while i <= #lines do
      local line = lines[i]
      if line:match("^%s*$") then
        body[#body + 1] = ""
      else
        local n = indentOf(line)
        if n <= parentIndent then break end
        ind = ind or n
        if n < ind then err("a block line less indented than the block's first line") end
        body[#body + 1] = line:sub(ind + 1)
      end
      i = i + 1
    end
    while body[#body] == "" do body[#body] = nil end
    if #body == 0 then err("an empty | block") end
    return table.concat(body, "\n") .. "\n"
  end

  local node

  local function mapping(ind)
    local map = {}
    while true do
      skip()
      if i > #lines or indentOf(lines[i]) < ind then return map end
      if indentOf(lines[i]) > ind then err("unexpected indentation") end
      local body = lines[i]:sub(ind + 1)
      local key, rest = body:match("^([%w_%-]+):%s+(.*)$")
      if not key then key, rest = body:match("^([%w_%-]+):$"), "" end
      if not key then err("expected 'key: value'") end
      if map[key] ~= nil then err("duplicate key " .. key) end
      i = i + 1
      if rest == "" or rest:match("^#") then
        skip()
        if i > #lines or indentOf(lines[i]) <= ind then err("key " .. key .. " has no value", i - 1) end
        map[key] = node(indentOf(lines[i]))
      elseif rest:match("^|%s*$") or rest:match("^|%s+#") then
        map[key] = literal(ind)
      else
        map[key] = scalar(rest, i - 1)
      end
    end
  end

  local function sequence(ind)
    local seq = {}
    while true do
      skip()
      if i > #lines or indentOf(lines[i]) < ind then return seq end
      if indentOf(lines[i]) > ind then err("unexpected indentation") end
      local pad, rest = lines[i]:sub(ind + 1):match("^%-( +)(.*)$")
      if not rest or rest == "" then err("expected '- item'") end
      if rest:match("^[%w_%-]+:%s") or rest:match("^[%w_%-]+:$") then
        local itemIndent = ind + 1 + #pad
        lines[i] = (" "):rep(itemIndent) .. rest
        seq[#seq + 1] = mapping(itemIndent)
      else
        i = i + 1
        seq[#seq + 1] = scalar(rest, i - 1)
      end
    end
  end

  function node(ind)
    if lines[i]:sub(ind + 1, ind + 1) == "-" then return sequence(ind) end
    return mapping(ind)
  end

  skip()
  if i > #lines then err("an empty file") end
  if indentOf(lines[i]) ~= 0 then err("the top level is indented") end
  local tree = node(0)
  skip()
  if i <= #lines then err("unexpected text") end
  return tree
end

function M.load(path)
  local f = assert(io.open(path, "rb"))
  local text = f:read("*a")
  f:close()
  return M.parse(text)
end

---------------------------------------------------------------------------
-- Comparison with Ruby's YAML
---------------------------------------------------------------------------
local function escape(s) return (s:gsub("\\", "\\\\"):gsub("\n", "\\n"):gsub("\t", "\\t")) end

-- Sorted "path<TAB>s:<string>" / "path<TAB>b:<bool>" lines of a tree.
local function flatten(tree)
  local out = {}
  local function walk(v, path)
    if type(v) == "table" then
      if v[1] ~= nil then
        for k, x in ipairs(v) do walk(x, ("%s[%d]"):format(path, k)) end
      else
        for k, x in pairs(v) do walk(x, path == "" and k or path .. "." .. k) end
      end
    elseif type(v) == "boolean" then
      out[#out + 1] = path .. "\tb:" .. tostring(v)
    else
      out[#out + 1] = path .. "\ts:" .. escape(v)
    end
  end
  walk(tree, "")
  table.sort(out)
  return out
end

-- The same lines from Ruby's YAML (Psych): ruby -e <this> <file>. YAML 1.1 reads the key
-- `on` as true; GitHub reads it as "on", so the walk names it back.
local RUBY_FLATTEN = [[
require "yaml"
def esc(s) s.gsub("\\", "\\\\\\\\").gsub("\n", "\\n").gsub("\t", "\\t") end
def walk(v, p, out)
  case v
  when Hash then v.each { |k, x| k = "on" if k == true; walk(x, p.empty? ? k.to_s : "#{p}.#{k}", out) }
  when Array then v.each_with_index { |x, i| walk(x, "#{p}[#{i + 1}]", out) }
  when true, false then out << "#{p}\tb:#{v}"
  when String then out << "#{p}\ts:#{esc(v)}"
  else out << "#{p}\t#{v.class}:#{v.inspect}"
  end
end
out = []
walk(YAML.safe_load(File.read(ARGV[0])), "", out)
puts out.sort
]]

local hasRuby -- looked up once: starting Ruby takes a tenth of a second

function M.rubyDiff(path)
  if hasRuby == nil then hasRuby = shell.run("ruby -ryaml -e 'exit 0'") == 0 end
  if not hasRuby then return "no ruby" end
  local code, theirs = shell.run("ruby -e " .. shell.q(RUBY_FLATTEN) .. " " .. shell.q(path))
  if code ~= 0 then return "ruby failed: " .. theirs end
  local ours = table.concat(flatten(M.load(path)), "\n") .. "\n"
  if ours ~= theirs then return "the reader and Ruby disagree.\nreader:\n" .. ours .. "ruby:\n" .. theirs end
end

---------------------------------------------------------------------------
-- Expressions
---------------------------------------------------------------------------
local function truthy(v)
  return v ~= nil and v ~= false and v ~= ""
end

local function equal(a, b)
  if type(a) ~= "string" or type(b) ~= "string" then error("== is supported between two strings only", 0) end
  return a:lower() == b:lower()
end

local function lookup(path, ctx)
  local root, key = path:match("^([%a_][%w_]*)%.([%w_%-]+)$")
  if root == "github" and (key == "event_name" or key == "ref_name") then
    return key == "event_name" and ctx.event or ctx.ref_name
  end
  if root == "inputs" or root == "secrets" or root == "vars" then return (ctx[root] or {})[key] end
  error("unsupported name in an expression: " .. path, 0)
end

local function tokens(s)
  local out, j = {}, 1
  while j <= #s do
    local c = s:sub(j, j)
    local two = s:sub(j, j + 1)
    if c:match("%s") then
      j = j + 1
    elseif two == "&&" or two == "||" or two == "==" then
      out[#out + 1] = { op = two }
      j = j + 2
    elseif c == "'" then
      local close = s:find("'", j + 1, true)
      if not close then error("unclosed string in: " .. s, 0) end
      out[#out + 1] = { literal = true, value = s:sub(j + 1, close - 1) }
      j = close + 1
    else
      local word = s:match("^[%w_%.%-]+", j)
      if not word then error("unsupported text in an expression: " .. s:sub(j), 0) end
      out[#out + 1] = { word = word }
      j = j + #word
    end
  end
  return out
end

function M.eval(expr, ctx)
  local toks, k = tokens(expr), 1
  local function take(op)
    if toks[k] and toks[k].op == op then
      k = k + 1
      return true
    end
  end
  local function primary()
    local t = toks[k]
    if not t then error("unexpected end of: " .. expr, 0) end
    k = k + 1
    if t.literal then return t.value end
    if not t.word then error("unexpected " .. t.op .. " in: " .. expr, 0) end
    if t.word == "true" then return true end
    if t.word == "false" then return false end
    return lookup(t.word, ctx)
  end
  local function compare()
    local a = primary()
    while take("==") do a = equal(a, primary()) end
    return a
  end
  local function andExpr()
    local a = compare()
    while take("&&") do
      local b = compare()
      if truthy(a) then a = b end
    end
    return a
  end
  local a = andExpr()
  while take("||") do
    local b = andExpr()
    if not truthy(a) then a = b end
  end
  if toks[k] then error("unexpected text in: " .. expr, 0) end
  return a
end

local function fill(text, ctx)
  return (text:gsub("%${{(.-)}}", function(e)
    local v = M.eval(e, ctx)
    if v == nil then return "" end
    return tostring(v)
  end))
end

---------------------------------------------------------------------------
-- Running a job
---------------------------------------------------------------------------
local STEP_KEYS = { name = true, ["if"] = true, uses = true, with = true, run = true, env = true }
local JOB_KEYS = { ["runs-on"] = true, defaults = true, steps = true, env = true }

function M.run(wf, ctx)
  local job, count = nil, 0
  for _, j in pairs(wf.jobs) do
    job = j
    count = count + 1
  end
  assert(count == 1, "workflow.run: the workflow must have exactly one job")
  for key in pairs(job) do assert(JOB_KEYS[key], "workflow.run: unsupported job key " .. key) end
  local bashArgs = "-e"
  if job.defaults then
    assert(job.defaults.run and job.defaults.run.shell == "bash", "workflow.run: only defaults.run.shell: bash is supported")
    bashArgs = "--noprofile --norc -eo pipefail"
  end
  local dir = shell.tmpdir()
  local result, failed = { ok = true, steps = {} }, false
  for n, step in ipairs(job.steps) do
    for key in pairs(step) do assert(STEP_KEYS[key], "workflow.run: unsupported step key " .. key) end
    -- Evaluated even after a failure, so a status function (always(), failure()) raises
    -- instead of being skipped as GitHub would not.
    local wanted = step["if"] == nil or truthy(M.eval(step["if"], ctx))
    local r = { name = step.name, ran = false }
    result.steps[n] = r
    if wanted and not failed then
      r.ran = true
      if step.uses then
        assert(step.uses:match("^actions/checkout@"), "workflow.run: only actions/checkout is supported, not " .. step.uses)
        r.code, r.out = 0, ""
      else
        assert(step.run, "workflow.run: a step needs uses or run: " .. tostring(step.name))
        assert(not step.run:find("${{", 1, true), "workflow.run: ${{ }} in a run script is not supported (use env): " .. step.name)
        local env = {}
        for k, v in pairs(ctx.env or {}) do env[k] = v end
        env.GITHUB_EVENT_NAME, env.GITHUB_REF_NAME = ctx.event, ctx.ref_name
        for _, layer in ipairs({ job.env or {}, step.env or {} }) do
          for k, v in pairs(layer) do env[k] = fill(tostring(v), ctx) end
        end
        r.env = env
        local script = dir .. "/step-" .. n .. ".sh"
        shell.write(script, step.run)
        local parts = {}
        for k, v in pairs(env) do parts[#parts + 1] = k .. "=" .. shell.q(v) end
        table.sort(parts)
        r.code, r.out = shell.run(("cd %s && env -i %s bash %s %s"):format(shell.q(ctx.cwd),
          table.concat(parts, " "), bashArgs, shell.q(script)))
        if r.code ~= 0 then failed = true end
      end
    end
  end
  shell.rm(dir)
  result.ok = not failed
  return result
end

return M
