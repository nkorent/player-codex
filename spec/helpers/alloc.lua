-- Memory a call makes (TASK-053; the owner, 2026-12-09: "da nam addon trosi minimalno memorije").
--
--   alloc.grown(fn[, n]) -> KB  calls fn 100 times to warm it, then n times (default 20000) with the
--       collector stopped, and gives what the heap grew by. The compiler is off for the whole of it
--       (and its traces dropped), as budget.lua does: the game runs PUC Lua 5.1, which has no JIT, and
--       LuaJIT's compiled code sinks a table that never escapes, hiding an allocation the game makes.
--   alloc.NONE = 64  KB over 20000 calls a hot path may grow (about 3 bytes a call): none.
--
-- A spec turns the fake's API record off first (fake.recordCalls = false): it allocates per call.
local alloc = {}

alloc.NONE = 64

function alloc.grown(fn, n)
  n = n or 20000
  local compiling = jit ~= nil and jit.status()
  if jit then
    jit.off()
    jit.flush()
  end
  for _ = 1, 100 do fn() end
  collectgarbage("collect")
  collectgarbage("stop")
  local before = collectgarbage("count")
  local ok, err = pcall(function()
    for _ = 1, n do fn() end
  end)
  local grown = collectgarbage("count") - before
  collectgarbage("restart")
  if compiling then jit.on() end
  if not ok then error(err, 0) end
  return grown
end

return alloc
