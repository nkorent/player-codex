local contained = require("spec.helpers.contained")
local addon = require("spec.helpers.addon")

local assert_contained = contained.assert_contained

-- A stand-in for Guard (TASK-003): Safe pcalls and records failures in a ring.
local function standInGuard()
  local ring, G = {}, {}
  function G.Safe(fn)
    return function(...)
      local r = { pcall(fn, ...) }
      if r[1] then return unpack(r, 2) end
      ring[#ring + 1] = { time = 0, msg = tostring(r[2]) }
    end
  end
  function G.Errors() return ring end
  return G
end

describe("assert_contained", function()
  local ns, env, dep
  before_each(function()
    env = addon.env()
    dep = function() return "real" end
    ns = { Guard = standInGuard(), Store = { Get = dep } }
  end)

  local function opts(extra)
    local o = { ns = ns, env = env, fail = { { ns.Store, "Get" } } }
    for k, v in pairs(extra or {}) do o[k] = v end
    return o
  end

  it("passes when the forced failure is recorded once and nothing escapes", function()
    local trigger = ns.Guard.Safe(function() return ns.Store.Get() end)
    local entry = assert_contained(trigger, opts())
    assert.matches(contained.MARKER, entry.msg, 1, true)
    assert.equals(1, #ns.Guard.Errors())
  end)

  it("restores the failed dependency afterwards", function()
    assert_contained(ns.Guard.Safe(function() ns.Store.Get() end), opts())
    assert.equals(dep, ns.Store.Get)
  end)

  -- Each negative case must be rejected by the check it names, so the message is
  -- matched (plain find: the messages hold no pattern characters that matter).
  local function failsWith(message, trigger, o)
    local ok, err = pcall(assert_contained, trigger, o or opts())
    assert.is_false(ok)
    assert.matches(message, err, 1, true)
  end

  it("fails, and still restores, when the error escapes", function()
    failsWith("the error escaped", function() ns.Store.Get() end)
    assert.equals(dep, ns.Store.Get)
  end)

  it("fails when the error reaches geterrorhandler even though the ring has one entry", function()
    local trigger = function()
      ns.Guard.Safe(function() ns.Store.Get() end)()
      env.geterrorhandler()("boom")
    end
    failsWith("reached geterrorhandler", trigger)
  end)

  it("fails when the failure is swallowed without a ring entry", function()
    failsWith("expected 1 new Guard ring entry, got 0", function() pcall(ns.Store.Get) end)
  end)

  it("fails when more than one ring entry is recorded", function()
    local trigger = function()
      ns.Guard.Safe(function() ns.Store.Get() end)()
      ns.Guard.Safe(function() ns.Store.Get() end)()
    end
    failsWith("expected 1 new Guard ring entry, got 2", trigger)
  end)

  it("fails when the recorded entry is not the forced failure", function()
    local trigger = ns.Guard.Safe(function() error("something else") end)
    failsWith("not the forced failure", trigger)
  end)

  it("fails every listed dependency", function()
    ns.Names = { Key = function() return "k" end }
    local reached = {}
    local trigger = function()
      reached.namesFailed = not pcall(ns.Names.Key)
      ns.Guard.Safe(function() ns.Store.Get(); reached.store = true end)()
    end
    local o = opts({ fail = { { ns.Store, "Get" }, { ns.Names, "Key" } } })
    assert_contained(trigger, o)
    assert.is_true(reached.namesFailed)
    assert.is_nil(reached.store)
    assert.equals("k", ns.Names.Key())
  end)

  it("raises for a dependency that does not exist (a typo in the spec)", function()
    local o = opts({ fail = { { ns.Store, "Gte" } } })
    failsWith("names nothing (Gte)", function() end, o)
  end)

  it("uses opts.guard when given", function()
    local other = standInGuard()
    local trigger = other.Safe(function() ns.Store.Get() end)
    assert.has_no.errors(function() assert_contained(trigger, opts({ guard = other })) end)
    assert.equals(0, #ns.Guard.Errors())
  end)
end)
