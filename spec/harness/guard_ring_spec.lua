local guard_ring = require("spec.helpers.guard_ring")
local addon = require("spec.helpers.addon")
local contained = require("spec.helpers.contained")
local load_addon = require("spec.helpers.load_addon")
local shell = require("spec.helpers.shell")

-- A namespace whose Guard ring holds the given entries.
local function nsWith(entries)
  return { Guard = { Errors = function() return entries end } }
end

local function checkFails(label)
  local ok, err = pcall(guard_ring.check, label)
  assert.is_false(ok)
  return tostring(err)
end

describe("guard_ring.check", function()
  it("passes when every tracked ring is empty, and forgets the namespaces", function()
    guard_ring.track(nsWith({}))
    assert.has_no.errors(function() guard_ring.check("empty") end)
  end)

  it("raises naming each unacknowledged entry and the label, then forgets", function()
    guard_ring.track(nsWith({ { msg = "boom" }, "plain string entry" }))
    local err = checkFails("spec label")
    assert.matches("Guard ring not empty after spec label", err, 1, true)
    assert.matches("boom", err, 1, true)
    assert.matches("plain string entry", err, 1, true)
    assert.matches("guard_ring.allow()", err, 1, true)
    assert.has_no.errors(function() guard_ring.check("again") end)
  end)

  it("lets a test opt out with allow()", function()
    guard_ring.track(nsWith({ { msg = "expected" } }))
    guard_ring.allow()
    assert.has_no.errors(function() guard_ring.check("opted out") end)
  end)

  it("clears exactly the acknowledged entry", function()
    local a, b = { msg = "first failure" }, { msg = "second failure" }
    guard_ring.track(nsWith({ a, b }))
    guard_ring.acknowledge(a)
    local err = checkFails("partial")
    assert.is_nil(err:find("first failure", 1, true))
    assert.matches("second failure", err, 1, true)

    guard_ring.track(nsWith({ a, b }))
    guard_ring.acknowledge(a)
    guard_ring.acknowledge(b)
    assert.has_no.errors(function() guard_ring.check("all acknowledged") end)
  end)

  it("ignores a namespace without Guard or without Errors", function()
    guard_ring.track({})
    guard_ring.track({ Guard = {} })
    assert.has_no.errors(function() guard_ring.check("no guard") end)
  end)

  it("reports an Errors() that raises", function()
    guard_ring.track({ Guard = { Errors = function() error("ring exploded") end } })
    local err = checkFails("raising")
    assert.matches("ring exploded", err, 1, true)
  end)
end)

describe("guard_ring tracking", function()
  it("tracks every namespace load_addon fills, once", function()
    local env = addon.env()
    local ns = load_addon(addon.ADDON_DIR, { "Core/Util.lua" }, env)
    ns.Guard = { Errors = function() return { { msg = "tracked by load_addon" } } end }
    load_addon(addon.ADDON_DIR, { "Core/Util.lua" }, env, ns)
    local err = checkFails("load_addon")
    local _, count = err:gsub("tracked by load_addon", "")
    assert.equals(1, count)
  end)

  it("treats the entry assert_contained returns as acknowledged", function()
    local ring = {}
    local ns = { Guard = {
      Errors = function() return ring end,
      Safe = function(fn)
        return function()
          local ok, err = pcall(fn)
          if not ok then ring[#ring + 1] = { msg = tostring(err) } end
        end
      end,
    }, Dep = { Get = function() end } }
    guard_ring.track(ns)
    local env = addon.env()
    contained.assert_contained(ns.Guard.Safe(function() ns.Dep.Get() end),
      { ns = ns, env = env, fail = { { ns.Dep, "Get" } } })
    assert.has_no.errors(function() guard_ring.check("contained") end)
  end)
end)

-- The hook itself, in a busted run of its own: an unacknowledged entry fails its test,
-- allow() opts a test out, and nothing carries over to the next test.
describe("the global after_each hook", function()
  local root
  before_each(function() root = shell.tmpdir() end)
  after_each(function() shell.rm(root) end)

  it("fails a test that leaves an entry, spares one that opted out, and resets in between", function()
    local spec = root .. "/hook_spec.lua"
    shell.write(spec, table.concat({
      'local guard_ring = require("spec.helpers.guard_ring")',
      'local function nsWith(entries) return { Guard = { Errors = function() return entries end } } end',
      'describe("hook", function()',
      '  it("leaves an entry", function() guard_ring.track(nsWith({ { msg = "left behind" } })) end)',
      '  it("starts clean", function() guard_ring.track(nsWith({})) end)',
      '  it("opts out", function() guard_ring.track(nsWith({ { msg = "expected" } })); guard_ring.allow() end)',
      '  it("starts clean again", function() guard_ring.track(nsWith({})) end)',
      'end)',
    }, "\n"))
    local code, out = shell.run("cd " .. shell.q(shell.ROOT) .. " && busted -o plainTerminal --helper="
      .. shell.q("spec/helpers/busted_helper.lua") .. " " .. shell.q(spec))
    assert.are_not.equal(0, code, out)
    -- busted reports the hook's failure as one error of the suite after_each, beside
    -- the test's own success: exactly one, so the clean tests after it passed.
    assert.matches("4 successes / 0 failures / 1 error", out, 1, true)
    assert.matches("Guard ring not empty after hook leaves an entry", out, 1, true)
    assert.matches("left behind", out, 1, true)
    assert.is_nil(out:find("expected", 1, true), out)
  end)
end)
