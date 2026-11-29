-- A time bound for a call that might never return, counted in Lua VM instructions so it
-- does not depend on the machine: busted has no timeout, and a hang would hold the whole
-- run (and a mutation run, until its own 300 s limit).
--
--   budget.within(fn[, instructions]) -> finished, results...
--       calls fn; true and its results when it returns within the budget (default
--       budget.DEFAULT instructions), false when it ran out (fn is stopped where it
--       was). An error fn raises is raised again as it was. The hook and the compiler's
--       state are put back either way.
--
-- LuaJIT calls no hook from compiled code, and compiles a long numeric loop to a few
-- machine instructions, so the compiler is switched off for the call (and its traces
-- dropped) and switched back on after it, when it was on.
local budget = {}

budget.DEFAULT = 200000

local EXCEEDED = {}

local function pack(...) return { n = select("#", ...), ... } end

function budget.within(fn, instructions)
  local hook, mask, count = debug.gethook()
  local compiling = jit ~= nil and jit.status()
  if jit then
    jit.off()
    jit.flush()
  end
  debug.sethook(function() error(EXCEEDED, 0) end, "", instructions or budget.DEFAULT)
  local r = pack(pcall(fn))
  debug.sethook(hook, mask, count)
  if compiling then jit.on() end
  if r[1] then return true, unpack(r, 2, r.n) end
  if rawequal(r[2], EXCEEDED) then return false end
  error(r[2], 0)
end

return budget
