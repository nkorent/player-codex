-- The global empty-ring check (DR-005): after every test, each Guard ring the test
-- filled must be empty unless the test expected the failures.
--   guard_ring.track(ns)         check ns.Guard after this test (load_addon calls it
--                                for every namespace it fills; once per namespace)
--   guard_ring.allow()           opt the current test out (a failure-path spec)
--   guard_ring.acknowledge(e)    ring entry e is expected (assert_contained calls it
--                                for the entry it returns)
--   guard_ring.check(label)      raises naming every unacknowledged entry, then forgets
--                                the test's state either way; spec/helpers/busted_helper.lua
--                                runs it from a root after_each
-- Limitation: only the namespaces loaded during the test are checked.
local M = {}

local tracked, seen, acked, optedOut

local function reset()
  tracked, seen, acked, optedOut = {}, {}, {}, false
end
reset()

function M.track(ns)
  if type(ns) ~= "table" or seen[ns] then return end
  seen[ns] = true
  tracked[#tracked + 1] = ns
end

function M.allow() optedOut = true end

function M.acknowledge(entry)
  if entry ~= nil then acked[entry] = true end
end

local function describe(e)
  if type(e) == "table" then return tostring(e.msg) end
  return tostring(e)
end

function M.check(label)
  local namespaces, expected, skip = tracked, acked, optedOut
  reset()
  if skip then return end

  local lines = {}
  for _, ns in ipairs(namespaces) do
    local guard = type(ns.Guard) == "table" and ns.Guard or nil
    if guard and type(guard.Errors) == "function" then
      local ok, ring = pcall(guard.Errors)
      if not ok then
        lines[#lines + 1] = "Guard.Errors() raised: " .. tostring(ring)
      else
        for _, e in ipairs(ring) do
          if not expected[e] then lines[#lines + 1] = describe(e) end
        end
      end
    end
  end
  if #lines > 0 then
    error("Guard ring not empty after " .. tostring(label)
      .. " (call guard_ring.allow() or acknowledge(entry) in a failure-path spec):\n  "
      .. table.concat(lines, "\n  "), 0)
  end
end

return M
