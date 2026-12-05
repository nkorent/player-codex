-- Every global a Lua file reads, on its LuaJIT bytecode (GGET), in every function:
-- one "<line>\t<name>" per read; rawget(_G, "K") with a constant K is listed as
-- `rawget(_G, "K")`, not as _G (TASK-045). Run with a bare luajit (luarocks' LUA_PATH hides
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

-- The constant name K when the GGET of _G at pc is the first argument of rawget(_G, "K"): the
-- GGET of rawget just before it (into the call's base; with LJ_FR2 the argument sits at base + 2,
-- else at base + 1), a KSTR into the next register, then a CALL or CALLT of base with two
-- arguments. nil for any other use of _G.
local function rawgetConstant(fn, pc, a)
  local prev, key, call = funcbc(fn, pc - 1), funcbc(fn, pc + 1), funcbc(fn, pc + 2)
  if not (prev and key and call) or opname(prev) ~= "GGET" or opname(key) ~= "KSTR" then return nil end
  local base = band(rshift(prev, 8), 0xff)
  if funck(fn, -rshift(prev, 16) - 1) ~= "rawget" or not (a == base + 1 or a == base + 2) then return nil end
  if band(rshift(key, 8), 0xff) ~= a + 1 or band(rshift(call, 8), 0xff) ~= base then return nil end
  local op = opname(call)
  local args = op == "CALL" and band(rshift(call, 16), 0xff) or op == "CALLT" and rshift(call, 16) or nil
  if args ~= 3 then return nil end
  return funck(fn, -rshift(key, 16) - 1)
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
      local name = funck(fn, -rshift(ins, 16) - 1)
      local raw = name == "_G" and rawgetConstant(fn, pc, band(rshift(ins, 8), 0xff))
      if raw then name = ('rawget(_G, "%s")'):format(raw) end
      print(funcinfo(fn, pc).currentline .. "\t" .. name)
    end
  end
end

local chunk, err = loadfile(arg[1])
if not chunk then
  io.stderr:write(tostring(err) .. "\n")
  os.exit(1)
end
scan(chunk)
