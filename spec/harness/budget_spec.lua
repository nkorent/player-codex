local budget = require("spec.helpers.budget")

-- What a call must not leave behind: a hook, or the JIT switched off, would change
-- every later spec.
local function state()
  local hook, mask, count = debug.gethook()
  return { hook = hook, mask = mask, count = count, jit = (jit.status()) }
end

-- A stand-in for a loop that never ends: one that ends after a hundred million rounds:
-- compiled (the compiler left on, so no hook sees it) it is over in a fraction of a
-- second, so a broken helper fails a spec instead of hanging the run.
local function spin()
  local n = 0
  for i = 1, 1e8 do n = n + i end
  return n
end

describe("budget.within", function()
  it("returns true and what the function returns, trailing nils included", function()
    local finished, a, b = budget.within(function() return "a", nil end)
    assert.is_true(finished)
    assert.equals("a", a)
    assert.is_nil(b)
    assert.equals(4, select("#", budget.within(function() return 1, nil, nil end)))
    assert.equals(1, select("#", budget.within(function() end)))
  end)

  it("returns false for a long loop the compiler would run to its end in no time", function()
    assert.is_false((budget.within(spin)))
  end)

  it("lets a short loop finish and a longer one run out, by the budget it is given", function()
    local function loop(n) return function() local x = 0 for i = 1, n do x = x + i end return x end end
    assert.is_true((budget.within(loop(10000), 1e6)))
    assert.is_false((budget.within(loop(10000), 1000)))
    assert.is_true((budget.within(loop(100000), 2e6)))
    assert.is_false((budget.within(loop(1e6), 2e6)))
  end)

  it("has a default budget that a thousand steps fit in and a million do not", function()
    local function loop(n) return function() local x = 0 for i = 1, n do x = x + i end return x end end
    assert.is_true((budget.within(loop(1000))))
    assert.is_false((budget.within(loop(1e6))))
  end)

  it("raises what the function raises, as it was raised", function()
    local ok, err = pcall(budget.within, function() error("boom", 0) end)
    assert.is_false(ok)
    assert.equals("boom", err)
    local t = {}
    ok, err = pcall(budget.within, function() error(t, 0) end)
    assert.is_false(ok)
    assert.is_true(rawequal(t, err))
  end)

  -- Whichever way the compiler was set when the call came, it is set that way after it:
  -- each state is forced first, as an earlier spec may have left it either way.
  for _, how in ipairs({ "finishes", "runs out", "raises" }) do
    for _, compiling in ipairs({ true, false }) do
      it(("leaves the hook and the compiler as they were (%s) when the function %s"):format(compiling and "on" or "off", how), function()
        local original = jit.status()
        if compiling then jit.on() else jit.off() end
        local before = state()
        pcall(budget.within, function()
          if how == "runs out" then spin() end
          if how == "raises" then error("boom", 0) end
        end)
        local after = state()
        if original then jit.on() else jit.off() end
        assert.same(before, after)
        assert.equals(compiling, after.jit)
      end)
    end
  end

  it("leaves a hook that was already set in place", function()
    local function mine() end
    debug.sethook(mine, "", 5000)
    budget.within(function() end)
    local hook, mask, count = debug.gethook()
    debug.sethook()
    assert.is_true(hook == mine)
    assert.equals("", mask)
    assert.equals(5000, count)
  end)
end)
