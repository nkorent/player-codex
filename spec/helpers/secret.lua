-- Secret value sentinel (DR-010): stands in for the opaque values the client hands
-- out under secret restrictions.
--   secret.new(kind)    a fresh sentinel of a declared Lua kind: "boolean", "string",
--                       "number" or "table" (a record the client withholds whole). It is an opaque userdata whose every use raises
--                       "attempt to use a secret value" (concatenation, ordering, ==
--                       against another sentinel, #, indexing, assignment, calling,
--                       tostring, unary minus and arithmetic)
--   secret.type(v)      type(v), except that a sentinel reports its kind. Real secrets
--                       keep their Lua type (Blizzard's Dump.lua calls type(val), then
--                       issecretvalue(val)), so the fake env's type() is this function:
--                       a `type(v) == "boolean"` check is no secret filter
--   secret.is(v)        v is a sentinel (rawequal lookup; never touches v's metatable)
--   secret.install(env) -> calls
--                       sets env.issecretvalue (true only for sentinels) and
--                       env.canaccessvalue (false only for sentinels); calls counts
--                       each (calls.issecretvalue, calls.canaccessvalue), and
--                       calls.vetted(v) tells whether v was passed to either
--
-- Limits of Lua 5.1: `v == "Bob"` or `v == true` is plainly false (Lua never calls
-- __eq across types), `if v then` is a raw truth test and using v as a table key is a
-- raw operation, so none can be trapped. On the client each raises. Specs therefore
-- check that every client value is vetted (calls.vetted, for every declared kind: type()
-- reports the kind, so a type check ahead of the vetting would leave a number unvetted),
-- and spec/static_spec.lua reads the vetting functions' source (rules.vetOrder in
-- spec/helpers/static_rules.lua) for the one thing no sentinel can show: that the value
-- reaches the vetting call before any comparison.
-- The fake canaccessvalue answers for sentinels only; the real one also depends on
-- the caller's permissions (checked in game, DR-010).
-- Never assert.equals on a sentinel: the failure message would tostring it.
local M = {}

local kinds = setmetatable({}, { __mode = "k" })

local KINDS = { boolean = true, string = true, number = true, table = true }

local function raise() error("attempt to use a secret value", 2) end

local TRAPS = {
  "__concat", "__lt", "__le", "__eq", "__len", "__index", "__newindex", "__call",
  "__tostring", "__unm", "__add", "__sub", "__mul", "__div", "__mod", "__pow",
}

function M.new(kind)
  if not KINDS[kind] then
    error("secret.new: kind must be \"boolean\", \"string\", \"number\" or \"table\", got " .. tostring(kind), 2)
  end
  local v = newproxy(true)
  local mt = getmetatable(v)
  for _, name in ipairs(TRAPS) do mt[name] = raise end
  -- getmetatable(v) must not hand the traps out for removal.
  mt.__metatable = false
  kinds[v] = kind
  return v
end

function M.is(v)
  return type(v) == "userdata" and kinds[v] ~= nil
end

function M.type(v)
  local t = type(v)
  if t == "userdata" and kinds[v] then return kinds[v] end
  return t
end

function M.install(env)
  local vetted = setmetatable({}, { __mode = "k" })
  local calls = { issecretvalue = 0, canaccessvalue = 0 }
  local function vet(v)
    if M.is(v) then vetted[v] = true end
  end
  function calls.vetted(v) return vetted[v] == true end
  env.issecretvalue = function(v)
    calls.issecretvalue = calls.issecretvalue + 1
    vet(v)
    return M.is(v)
  end
  env.canaccessvalue = function(v)
    calls.canaccessvalue = calls.canaccessvalue + 1
    vet(v)
    return not M.is(v)
  end
  return calls
end

return M
