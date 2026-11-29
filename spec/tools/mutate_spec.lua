-- tools/mutate.lua against a tiny throwaway repo (never this one: running the real
-- suite from inside the suite would recurse).
local shell = require("spec.helpers.shell")

local SCRIPT = shell.ROOT .. "/tools/mutate.lua"

describe("tools/mutate.lua", function()
  local repo
  before_each(function()
    repo = shell.tmpdir()
    shell.write(repo .. "/.busted", 'return { _all = { lua = "luajit", lpath = "./?.lua", ROOT = { "spec" }, pattern = "_spec" } }\n')
    shell.write(repo .. "/lib.lua", table.concat({
      "local M = {}",
      "function M.add(a, b) return a + b end",
      "function M.untested(a) return a * 2 end",
      "return M",
      "",
    }, "\n"))
    shell.write(repo .. "/spec/lib_spec.lua",
      'describe("lib", function() it("adds", function() assert.equals(3, require("lib").add(1, 2)) end) end)\n')
  end)
  after_each(function() shell.rm(repo) end)

  -- MUTATE_SPECS= keeps a scope set around this suite (an outer mutate run) out of it.
  local function mutate(...)
    local parts = { "MUTATE_SPECS=", "luajit", shell.q(SCRIPT), shell.q(repo) }
    for i = 1, select("#", ...) do parts[#parts + 1] = shell.q((select(i, ...))) end
    return shell.run(table.concat(parts, " "))
  end

  local function line(out, id)
    return out:match("\n?(" .. id .. "\t[^\n]*)")
  end

  it("reports KILLED and exits 0 when the suite catches the mutant", function()
    local code, out = mutate("lib.lua", "return a + b", "return a - b")
    assert.equals(0, code, out)
    assert.matches("^M1\tKILLED\t", line(out, "M1"))
    assert.matches("1 killed / 0 survived / 0 badpatch", out, 1, true)
  end)

  it("reports SURVIVED and exits 1 when the suite misses the mutant", function()
    local code, out = mutate("lib.lua", "return a * 2", "return a * 3")
    assert.equals(1, code, out)
    assert.matches("^M1\tSURVIVED\t1 success / 0 failures", line(out, "M1"))
  end)

  it("reports BADPATCH and exits 2 when the old text is missing or not unique", function()
    local code, out = mutate("lib.lua", "no such text", "x")
    assert.equals(2, code, out)
    assert.matches("^M1\tBADPATCH\told text not found", line(out, "M1"))
    code, out = mutate("lib.lua", "function M.", "function N.")
    assert.equals(2, code, out)
    assert.matches("more than once", out, 1, true)
  end)

  it("takes a Lua pattern with --pattern", function()
    local code, out = mutate("--pattern", "lib.lua", "a %+ b", "a + b + 1")
    assert.equals(0, code, out)
    assert.matches("^M1\tKILLED", line(out, "M1"))
  end)

  it("runs the selected mutants of a catalog, in order, by id", function()
    shell.write(repo .. "/mutants.lua", table.concat({
      "return {",
      '  { id = "A1", file = "lib.lua", desc = "subtracts", old = "a + b", new = "a - b" },',
      '  { id = "A2", file = "lib.lua", desc = "triples", old = "a * 2", new = "a * 3" },',
      '  { id = "A3", file = "lib.lua", desc = "unused", old = "a + b", new = "b + a + 0" },',
      "}",
    }, "\n"))
    local code, out = mutate("--catalog", "mutants.lua", "A2", "A1")
    assert.equals(1, code, out)
    assert.matches("^A1\tKILLED\t.*\tsubtracts$", line(out, "A1"))
    assert.matches("^A2\tSURVIVED\t.*\ttriples$", line(out, "A2"))
    assert.is_nil(line(out, "A3"))
    assert.matches("1 killed / 1 survived / 0 badpatch (of 2)", out, 1, true)
  end)

  it("restores each mutated file, so a mutant never leaks into the next", function()
    shell.write(repo .. "/mutants.lua", table.concat({
      "return {",
      '  { id = "B1", file = "lib.lua", old = "a + b", new = "a - b" },',
      '  { id = "B2", file = "lib.lua", old = "a * 2", new = "a * 3" },',
      "}",
    }, "\n"))
    local _, out = mutate("--catalog", "mutants.lua")
    assert.matches("^B2\tSURVIVED", line(out, "B2"))
  end)

  it("never touches the original repo", function()
    mutate("lib.lua", "return a + b", "return a - b")
    local f = assert(io.open(repo .. "/lib.lua"))
    local src = f:read("*a")
    f:close()
    assert.matches("return a + b", src, 1, true)
  end)

  it("refuses to run when the unmutated suite already fails", function()
    shell.write(repo .. "/spec/broken_spec.lua", 'it("fails", function() assert.is_true(false) end)\n')
    local code, out = mutate("lib.lua", "return a + b", "return a - b")
    assert.equals(2, code, out)
    assert.matches("unmutated suite fails", out, 1, true)
  end)

  -- busted relaunches itself in a child process (the .busted `lua` option), so a
  -- timeout that only kills the direct child leaves the looping grandchild holding
  -- the output pipe and the run hangs. The outer perl is only this test's safety
  -- net: it kills its whole process group after 60 s so a regression fails here
  -- instead of hanging the suite.
  it("times out a mutant that loops forever, killing busted's child too", function()
    local cmd = "MUTATE_SPECS= MUTATE_TIMEOUT=2 perl -e " .. shell.q(
      'my $t = shift; my $pid = fork; defined $pid or exit 99;'
      .. ' if (!$pid) { setpgrp(0, 0); exec @ARGV; exit 127 }'
      .. ' $SIG{ALRM} = sub { kill "KILL", -$pid; exit 98 }; alarm $t;'
      .. ' waitpid($pid, 0); exit($? >> 8)')
      .. " 60 luajit " .. shell.q(SCRIPT) .. " " .. shell.q(repo)
      .. " lib.lua " .. shell.q("return a + b") .. " " .. shell.q("while true do end")
    local started = os.time()
    local code, out = shell.run(cmd)
    assert.are_not.equal(98, code, "mutate hung past the 60 s safety net:\n" .. out)
    assert.equals(0, code, out)
    assert.matches("^M1\tKILLED\ttimed out after 2s", line(out, "M1"))
    assert.is_true(os.time() - started < 30, "took " .. (os.time() - started) .. " s")
  end)

  -- MUTATE_SPECS scopes every busted run (the baseline too) to the named spec files,
  -- so a mutant costs only the specs that load its code. A scoped KILLED is a real
  -- kill; a scoped SURVIVED says "(scoped)" because a spec left out might kill it.
  describe("MUTATE_SPECS", function()
    before_each(function()
      shell.write(repo .. "/spec/twice_spec.lua",
        'describe("twice", function() it("doubles", function() assert.equals(4, require("lib").untested(2)) end) end)\n')
    end)

    local function scoped(specs, ...)
      local parts = { "MUTATE_SPECS=" .. shell.q(specs), "luajit", shell.q(SCRIPT), shell.q(repo) }
      for i = 1, select("#", ...) do parts[#parts + 1] = shell.q((select(i, ...))) end
      return shell.run(table.concat(parts, " "))
    end

    it("runs only the named specs, the baseline included", function()
      local code, out = scoped("spec/lib_spec.lua", "lib.lua", "return a * 2", "return a * 3")
      assert.equals(1, code, out)
      assert.matches("^baseline\tPASS\t1 success / 0 failures / 0 errors / 0 pending %(scoped: spec/lib_spec.lua%)", line(out, "baseline"))
      assert.matches("^M1\tSURVIVED\t1 success / 0 failures / 0 errors / 0 pending %(scoped%)", line(out, "M1"))
    end)

    it("still kills a mutant one of the named specs catches", function()
      local code, out = scoped("spec/lib_spec.lua", "lib.lua", "return a + b", "return a - b")
      assert.equals(0, code, out)
      assert.matches("^M1\tKILLED\t0 successes / 1 failure", line(out, "M1"))
    end)

    it("takes several space-separated paths", function()
      local code, out = scoped("spec/lib_spec.lua  spec/twice_spec.lua", "lib.lua", "return a * 2", "return a * 3")
      assert.equals(0, code, out)
      assert.matches("^baseline\tPASS\t2 successes", line(out, "baseline"))
      assert.matches("^M1\tKILLED", line(out, "M1"))
    end)

    it("does not pass the scope on to the suite it runs (a nested mutate run)", function()
      shell.write(repo .. "/spec/env_spec.lua",
        'describe("env", function() it("sees no scope", function() assert.equals("", os.getenv("MUTATE_SPECS") or "") end) end)\n')
      local code, out = scoped("spec/env_spec.lua spec/lib_spec.lua", "lib.lua", "return a + b", "return a - b")
      assert.equals(0, code, out)
      assert.matches("^baseline\tPASS\t2 successes", line(out, "baseline"))
    end)

    it("runs the whole suite when it is empty or blank", function()
      local code, out = scoped(" ", "lib.lua", "return a * 2", "return a * 3")
      assert.equals(0, code, out)
      assert.matches("^baseline\tPASS\t2 successes / 0 failures / 0 errors / 0 pending$", line(out, "baseline"))
    end)
  end)

  it("exits 2 on bad usage and on an unknown catalog id", function()
    assert.equals(2, (mutate("lib.lua", "only two")))
    shell.write(repo .. "/mutants.lua", "return {}\n")
    local code, out = mutate("--catalog", "mutants.lua", "Z9")
    assert.equals(2, code, out)
    assert.matches("no mutant Z9", out, 1, true)
  end)
end)
