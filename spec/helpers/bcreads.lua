-- Every global a Lua file reads, on its LuaJIT bytecode (GGET), in every function:
-- one "<line>\t<name>" per read. Run with a bare luajit (luarocks' LUA_PATH hides
-- jit.*), as spec/helpers/static_rules.lua globalReads does.
--   luajit spec/helpers/bcreads.lua <file.lua>
-- Exits 1 when the file does not compile.
local jutil = require("jit.util")
local vmdef = require("jit.vmdef")
local bit = require("bit")
local band, rshift = bit.band, bit.rshift
local funcinfo, funcbc, funck = jutil.funcinfo, jutil.funcbc, jutil.funck

local function opname(ins)
  local at = 6 * band(ins, 0xff)
  return (vmdef.bcnames:sub(at + 1, at + 6):gsub("%s+$", ""))
end

local function scan(fn)
  if funcinfo(fn).children then
    for n = -1, -1e9, -1 do
      local k = funck(fn, n)
      if k == nil then break end
      if type(k) == "proto" then scan(k) end
    end
  end
  for pc = 1, 1e9 do
    local ins = funcbc(fn, pc)
    if not ins then break end
    if opname(ins) == "GGET" then
      print(funcinfo(fn, pc).currentline .. "\t" .. funck(fn, -rshift(ins, 16) - 1))
    end
  end
end

local chunk, err = loadfile(arg[1])
if not chunk then
  io.stderr:write(tostring(err) .. "\n")
  os.exit(1)
end
scan(chunk)
