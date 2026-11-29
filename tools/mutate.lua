-- Mutation runner: does the suite notice a deliberate bug? Run through tools/mutate.sh.
--
--   tools/mutate.sh <file> <old> <new>             one mutant: replace the single
--                                                  occurrence of the plain text <old>
--   tools/mutate.sh --pattern <file> <pat> <repl>  the same with a Lua pattern (gsub
--                                                  syntax; it must match exactly once)
--   tools/mutate.sh --catalog <catalog.lua> [ID ...]  the catalog's mutants (all when no
--                                                  ID is given); see spec/mutants.lua
--
-- The repo is copied once to a temp dir (without .git, .worktrees and dist), the
-- unmutated suite must pass there, then each mutant is applied to the copy, busted
-- runs, and the file is restored. One line per mutant:
--   <id> TAB KILLED|SURVIVED|BADPATCH TAB <busted summary> TAB <description>
-- KILLED: busted failed (or ran out of time, MUTATE_TIMEOUT seconds, default 300).
-- BADPATCH: <old> does not occur exactly once, so nothing was tested.
-- Exit: 0 every mutant killed, 1 any survived, 2 bad usage, bad patch or failing baseline.
-- MUTATE_KEEP=1 keeps the temp copy.
-- MUTATE_SPECS="spec/a_spec.lua spec/dir" runs only those specs (baseline included),
-- so a mutant costs only the specs that load its code. A scoped KILLED is a real
-- kill; a scoped SURVIVED is marked "(scoped)": rerun it on the whole suite before
-- calling it a survivor.
local ROOT = assert(arg[1], "mutate.lua: the repo root is the first argument (use tools/mutate.sh)")

local function q(s) return "'" .. tostring(s):gsub("'", "'\\''") .. "'" end

local function run(cmd)
  local p = assert(io.popen("(" .. cmd .. ") 2>&1; echo \"__EXIT:$?\""))
  local out = p:read("*a")
  p:close()
  local code = tonumber(out:match("__EXIT:(%d+)%s*$"))
  return code, (out:gsub("__EXIT:%d+%s*$", ""))
end

local function readFile(path)
  local f = assert(io.open(path, "rb"))
  local s = f:read("*a")
  f:close()
  return s
end

local function writeFile(path, s)
  local f = assert(io.open(path, "wb"))
  f:write(s)
  f:close()
end

local function usage(msg)
  if msg then io.stderr:write("mutate: " .. msg .. "\n") end
  io.stderr:write("usage: tools/mutate.sh <file> <old> <new>\n"
    .. "       tools/mutate.sh --pattern <file> <lua-pattern> <replacement>\n"
    .. "       tools/mutate.sh --catalog <catalog.lua> [ID ...]\n")
  os.exit(2)
end

-- The mutated text, or nil and the reason.
local function apply(src, m)
  if m.pattern then
    local ok, out, n = pcall(string.gsub, src, m.old, m.new)
    if not ok then return nil, "bad pattern: " .. tostring(out) end
    if n ~= 1 then return nil, ("pattern matches %d times"):format(n) end
    return out
  end
  local at = src:find(m.old, 1, true)
  if not at then return nil, "old text not found" end
  if src:find(m.old, at + 1, true) then return nil, "old text occurs more than once" end
  return src:sub(1, at - 1) .. m.new .. src:sub(at + #m.old)
end

---------------------------------------------------------------------------
-- Arguments.
---------------------------------------------------------------------------
local args = { select(2, unpack(arg)) }
local mutants = {}
if args[1] == "--catalog" then
  local path = args[2] or usage("--catalog needs a file")
  if not path:match("^/") then path = ROOT .. "/" .. path end
  local catalog = dofile(path)
  local wanted, all = {}, #args < 3
  for i = 3, #args do wanted[args[i]] = true end
  for _, m in ipairs(catalog) do
    if all or wanted[m.id] then mutants[#mutants + 1] = m end
    wanted[m.id] = nil
  end
  local missing = next(wanted)
  if missing then usage("no mutant " .. missing .. " in " .. path) end
elseif args[1] == "--pattern" then
  if #args ~= 4 then usage() end
  mutants[1] = { id = "M1", file = args[2], old = args[3], new = args[4], pattern = true, desc = "ad hoc (pattern)" }
else
  if #args ~= 3 then usage() end
  mutants[1] = { id = "M1", file = args[1], old = args[2], new = args[3], desc = "ad hoc" }
end
if #mutants == 0 then usage("no mutants") end

---------------------------------------------------------------------------
-- The copy.
---------------------------------------------------------------------------
local _, tmp = run("mktemp -d")
tmp = tmp:gsub("%s+$", "")
local copy = tmp .. "/repo"
local code, out = run(("rsync -a --exclude .git --exclude .worktrees --exclude dist %s/ %s/"):format(q(ROOT), q(copy)))
if code ~= 0 then io.stderr:write("mutate: copy failed: " .. out .. "\n"); os.exit(2) end

local function cleanup()
  if os.getenv("MUTATE_KEEP") == "1" then
    io.stderr:write("mutate: kept " .. copy .. "\n")
  else
    os.execute("rm -rf " .. q(tmp))
  end
end

local TIMEOUT = tonumber(os.getenv("MUTATE_TIMEOUT") or "") or 300

-- Runs a command in its own process group and kills the whole group on timeout
-- (exit 142, as SIGALRM would). busted relaunches itself in a child process, so
-- killing only the direct child would leave a looping mutant holding the pipe.
local TIMED = [[my $t = shift; my $pid = fork; defined $pid or exit 2;
if (!$pid) { setpgrp(0, 0); exec @ARGV; exit 127 }
eval { setpgrp($pid, $pid) };
$SIG{ALRM} = sub { kill "KILL", -$pid; waitpid($pid, 0); exit 142 };
alarm $t; waitpid($pid, 0);
exit($? & 127 ? 128 + ($? & 127) : $? >> 8)]]

local SPECS, scope = {}, ""
for path in (os.getenv("MUTATE_SPECS") or ""):gmatch("%S+") do
  SPECS[#SPECS + 1] = path
  scope = scope .. " " .. q(path)
end

-- busted in the copy: exit code and its summary line.
local function suite()
  -- MUTATE_SPECS= : the scope is this run's, not the suite's (spec/tools/mutate_spec runs mutate.lua itself).
  local c, o = run(("cd %s && MUTATE_SPECS= perl -e %s %d busted -o plainTerminal%s"):format(q(copy), q(TIMED), TIMEOUT, scope))
  local summary = o:match("%d+ success[es]* / %d+ failures? / %d+ errors? / %d+ pending") or
    (c == 142 and ("timed out after " .. TIMEOUT .. "s")) or
    o:sub(-200):gsub("%s+", " ")
  return c, summary
end

local baseCode, baseSummary = suite()
if baseCode ~= 0 then
  io.stderr:write("mutate: the unmutated suite fails in the copy: " .. baseSummary .. "\n")
  cleanup()
  os.exit(2)
end
io.stdout:write("baseline\tPASS\t" .. baseSummary
  .. (#SPECS > 0 and (" (scoped: " .. table.concat(SPECS, " ") .. ")") or "") .. "\n")
io.stdout:flush()

local counts = { KILLED = 0, SURVIVED = 0, BADPATCH = 0 }
for _, m in ipairs(mutants) do
  local path = copy .. "/" .. m.file
  local ok, original = pcall(readFile, path)
  local status, summary
  if not ok then
    status, summary = "BADPATCH", "no file " .. m.file
  else
    local mutated, why = apply(original, m)
    if not mutated then
      status, summary = "BADPATCH", why
    else
      writeFile(path, mutated)
      local c, s = suite()
      writeFile(path, original)
      status, summary = c == 0 and "SURVIVED" or "KILLED", s
      if status == "SURVIVED" and #SPECS > 0 then summary = summary .. " (scoped)" end
    end
  end
  counts[status] = counts[status] + 1
  io.stdout:write(("%s\t%s\t%s\t%s\n"):format(m.id, status, summary, m.desc or ""))
  io.stdout:flush()
end

io.stdout:write(("%d killed / %d survived / %d badpatch (of %d)\n"):format(
  counts.KILLED, counts.SURVIVED, counts.BADPATCH, #mutants))
cleanup()
if counts.BADPATCH > 0 then os.exit(2) end
os.exit(counts.SURVIVED > 0 and 1 or 0)
