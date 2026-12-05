local secret = require("spec.helpers.secret")
local addon = require("spec.helpers.addon")

-- Never assert.equals on a sentinel: printing it for a failure message raises too.
local function raises(fn)
  local ok, err = pcall(fn)
  assert.is_false(ok)
  assert.matches("attempt to use a secret value", tostring(err))
end

describe("secret sentinel", function()
  local s
  before_each(function() s = secret.new("string") end)

  local uses = {
    { "concatenation on the right", function(v) return "x" .. v end },
    { "concatenation on the left", function(v) return v .. "x" end },
    { "<", function(v) return v < secret.new("string") end },
    { "<=", function(v) return v <= secret.new("string") end },
    { "> (via __lt)", function(v) return v > secret.new("string") end },
    { "== against another secret", function(v) return v == secret.new("string") end },
    { "#", function(v) return #v end },
    { "indexing", function(v) return v.name end },
    { "assigning a field", function(v) v.name = 1 end },
    { "calling", function(v) return v() end },
    { "tostring", function(v) return tostring(v) end },
    { "string.format %s", function(v) return string.format("%s", v) end },
    { "unary minus", function(v) return -v end },
    { "arithmetic", function(v) return v + 1 end },
    { "arithmetic on the right", function(v) return 2 * v end },
  }
  for _, u in ipairs(uses) do
    it("raises on " .. u[1], function() raises(function() return u[2](s) end) end)
  end

  for _, kind in ipairs({ "boolean", "string", "number", "table" }) do
    it("of kind " .. kind .. " still raises on every use", function()
      local v = secret.new(kind)
      for _, u in ipairs(uses) do raises(function() return u[2](v) end) end
    end)

    -- Real secrets keep their Lua type: Blizzard's Dump.lua calls type(val) first
    -- and only then issecretvalue(val).
    it("of kind " .. kind .. " reports that type to secret.type and inside the addon env", function()
      local v = secret.new(kind)
      assert.equals(kind, secret.type(v))
      assert.equals(kind, addon.env().type(v))
      assert.equals("userdata", type(v))
    end)
  end

  it("needs a kind: boolean, string, number or table", function()
    assert.has_error(function() secret.new() end)
    assert.has_error(function() secret.new("function") end)
  end)

  it("leaves type() of every other value alone", function()
    for _, v in ipairs({ "x", 1, true, {}, print, newproxy() }) do
      assert.equals(type(v), secret.type(v))
    end
    assert.equals("nil", secret.type(nil))
  end)

  it("is recognised by secret.is and nothing else is", function()
    assert.is_true(secret.is(s))
    assert.is_false(secret.is("Bob"))
    assert.is_false(secret.is({}))
    assert.is_false(secret.is(newproxy(true)))
    assert.is_true(secret.is(secret.new("boolean")))
    assert.is_false(secret.is(nil))
  end)

  describe("install(env)", function()
    local env, calls
    before_each(function()
      env = {}
      calls = secret.install(env)
    end)

    it("installs issecretvalue that recognises only sentinels", function()
      assert.is_true(env.issecretvalue(s))
      assert.is_false(env.issecretvalue("Bob"))
      assert.equals(2, calls.issecretvalue)
    end)

    it("installs canaccessvalue that rejects sentinels", function()
      assert.is_false(env.canaccessvalue(s))
      assert.is_true(env.canaccessvalue("Bob"))
      assert.is_true(env.canaccessvalue(nil))
      assert.equals(3, calls.canaccessvalue)
    end)

    it("records which secrets were vetted by either API", function()
      local a, b, c = secret.new("boolean"), secret.new("string"), secret.new("number")
      env.canaccessvalue(a)
      env.issecretvalue(b)
      assert.is_true(calls.vetted(a))
      assert.is_true(calls.vetted(b))
      assert.is_false(calls.vetted(c))
    end)
  end)
end)
