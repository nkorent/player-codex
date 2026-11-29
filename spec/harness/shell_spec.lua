-- spec/helpers/shell.lua, which every tool spec builds on. It must behave the same under
-- Homebrew's LuaJIT (os.execute returns 0) and the CI runner's (Ubuntu's LuaJIT is built
-- with Lua 5.2 compatibility: os.execute returns true, "exit", 0).
local shell = require("spec.helpers.shell")

local q = shell.q

describe("shell", function()
  local tmp
  before_each(function() tmp = shell.tmpdir() end)
  after_each(function() shell.rm(tmp) end)

  it("write creates the missing folders and writes the bytes as given", function()
    shell.write(tmp .. "/a/b c/d.bin", "x\0y\n")
    local f = assert(io.open(tmp .. "/a/b c/d.bin", "rb"))
    assert.equals("x\0y\n", f:read("*a"))
    f:close()
  end)

  it("write replaces a file in a folder that exists", function()
    shell.write(tmp .. "/f.txt", "first, longer")
    shell.write(tmp .. "/f.txt", "second")
    local f = assert(io.open(tmp .. "/f.txt", "rb"))
    assert.equals("second", f:read("*a"))
    f:close()
  end)

  it("write raises when a folder cannot be made", function()
    shell.write(tmp .. "/file", "x")
    local ok, msg = pcall(shell.write, tmp .. "/file/sub/d.txt", "y")
    assert.is_false(ok)
    assert.matches("mkdir failed: " .. (tmp .. "/file/sub"):gsub("%p", "%%%0"), msg)
  end)

  it("run gives the exit code and stdout with stderr", function()
    local code, out = shell.run("echo out; echo err >&2; exit 3")
    assert.equals(3, code)
    assert.equals("out\nerr\n", out)
  end)

  it("q quotes for /bin/sh, single quotes included", function()
    local code, out = shell.run("printf '%s' " .. q("it's $HOME `x`"))
    assert.equals(0, code)
    assert.equals("it's $HOME `x`", out)
  end)
end)

describe("os.execute", function()
  it("is never checked for a result in specs or tools (0 or true, by LuaJIT build): use shell.run", function()
    local _, list = shell.run("find spec tools -name '*.lua' ! -name mutants.lua | LC_ALL=C sort")
    local hits = {}
    for path in list:gmatch("[^\n]+") do
      local n = 0
      for line in io.lines(path) do
        n = n + 1
        local code = line:gsub("%-%-.*$", "")
        if code:find("os%.execute") and (code:find("os%.execute%b()%s*[=~<>]") or code:find("[=~<>]=?%s*os%.execute")
          or code:find("assert%(%s*os%.execute") or code:find("if%s+os%.execute") or code:find("=%s*os%.execute")) then
          hits[#hits + 1] = path .. ":" .. n
        end
      end
    end
    assert.same({}, hits)
  end)
end)
