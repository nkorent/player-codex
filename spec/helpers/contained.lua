-- Containment check (DR-005): a failure inside anything the game calls must stay
-- inside Guard.Safe.
--   contained.assert_contained(trigger, opts) -> the new ring entry
--     opts.ns     the addon namespace (its Guard is used unless opts.guard is given)
--     opts.env    the fake env (env.errors must stay empty)
--     opts.fail   { {tbl, key}, ... }: each tbl[key] is replaced with a function that
--                 throws contained.MARKER for the duration of the call (and restored
--                 afterwards, even when the check fails)
--     opts.guard  optional Guard to read Errors() from
--   It runs pcall(trigger) and asserts: nothing escaped, nothing reached
--   geterrorhandler, and exactly one new Guard ring entry, carrying the marker.
--   The ring must not be full beforehand (the global after_each keeps it empty).
--   The returned entry is acknowledged for the global empty-ring check.
--   contained.MARKER  the forced failure's message
local guard_ring = require("spec.helpers.guard_ring")

local M = {}

M.MARKER = "assert_contained: forced failure"

local function throw() error(M.MARKER, 2) end

local function carriesMarker(entry)
  if type(entry) == "string" then return entry:find(M.MARKER, 1, true) ~= nil end
  if type(entry) ~= "table" then return false end
  for _, v in pairs(entry) do
    if type(v) == "string" and v:find(M.MARKER, 1, true) then return true end
  end
  return false
end

function M.assert_contained(trigger, opts)
  local guard = opts.guard or (opts.ns and opts.ns.Guard)
  assert(guard and guard.Errors, "assert_contained: no Guard (pass opts.ns with a Guard, or opts.guard)")
  assert(opts.env and opts.env.errors, "assert_contained: opts.env must be the fake env")
  local fail = opts.fail or {}
  assert(#fail > 0, "assert_contained: opts.fail lists no dependency to fail")

  local saved = {}
  for i, dep in ipairs(fail) do
    local tbl, key = dep[1], dep[2]
    assert(type(tbl) == "table" and tbl[key] ~= nil,
      "assert_contained: fail[" .. i .. "] names nothing (" .. tostring(key) .. ")")
    saved[i] = tbl[key]
  end
  local before = #guard.Errors()
  local errorsBefore = #opts.env.errors

  for _, dep in ipairs(fail) do dep[1][dep[2]] = throw end
  local ok, err = pcall(trigger)
  for i = #fail, 1, -1 do fail[i][1][fail[i][2]] = saved[i] end

  assert(ok, "assert_contained: the error escaped: " .. tostring(err))
  local reported = opts.env.errors[errorsBefore + 1]
  assert(reported == nil, "assert_contained: the error reached geterrorhandler: " .. tostring(reported))
  local ring = guard.Errors()
  assert(#ring == before + 1,
    ("assert_contained: expected 1 new Guard ring entry, got %d"):format(#ring - before))
  local entry = ring[#ring]
  assert(carriesMarker(entry), "assert_contained: the new ring entry is not the forced failure")
  guard_ring.acknowledge(entry)
  return entry
end

return M
