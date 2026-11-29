local shell = require("spec.helpers.shell")

local SCRIPT = shell.ROOT .. "/tools/check-lua-syntax.sh"

describe("tools/check-lua-syntax.sh", function()
  local root
  before_each(function() root = shell.tmpdir() end)
  after_each(function() shell.rm(root) end)

  local function check(files)
    for name, src in pairs(files) do shell.write(root .. "/" .. name, src) end
    return shell.run(shell.q(SCRIPT) .. " " .. shell.q(root))
  end

  it("passes the real addon", function()
    local code, out = shell.run(shell.q(SCRIPT) .. " " .. shell.q(shell.ROOT .. "/PlayerCodex"))
    assert.equals(0, code, out)
  end)

  it("passes valid Lua 5.1", function()
    local code, out = check({ ["Core/A.lua"] = "local t = { unpack({ 1, 2 }) }\nreturn t\n" })
    assert.equals(0, code, out)
    assert.matches("checked 1 file", out)
  end)

  it("fails a syntax error, naming the file", function()
    local code, out = check({ ["Core/Bad.lua"] = "local x = = 1\n" })
    assert.equals(1, code)
    assert.matches("SYNTAX FAIL: .-Core/Bad%.lua", out)
  end)

  local constructs = {
    { "goto", "for i = 1, 2 do\n  goto done\nend\n::done::\n" },
    { "a label", "do ::top:: end\n" },
    { "table.unpack", "local a = table.unpack({ 1 })\n" },
    { "table.pack", "local a = table.pack(1)\n" },
  }
  for _, c in ipairs(constructs) do
    it("fails " .. c[1] .. " (Lua 5.2+, not in WoW)", function()
      local code, out = check({ ["Core/New.lua"] = c[2] })
      assert.equals(1, code)
      assert.matches("Lua 5.2%+ construct", out)
    end)
  end

  it("ignores those constructs in comments", function()
    local code, out = check({ ["Core/A.lua"] = "local x = 1 -- table.unpack goto\n" })
    assert.equals(0, code, out)
  end)

  it("exits 2 without exactly one directory argument", function()
    assert.equals(2, (shell.run(shell.q(SCRIPT))))
    assert.equals(2, (shell.run(shell.q(SCRIPT) .. " " .. shell.q(root .. "/missing"))))
  end)
end)
