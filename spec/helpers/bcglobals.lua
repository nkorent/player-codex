-- The global rule, on LuaJIT bytecode (spec/helpers/static_rules.lua runs it with a
-- bare luajit, as tools/check-lua-syntax.sh does: luarocks' LUA_PATH hides jit.*).
--   luajit spec/helpers/bcglobals.lua <file.lua>
-- Prints one "<line>\t<what>" per violation, in every function of the file:
--   GSET of a name outside own_globals.names           writes global <name>
--   a store into a table read from a global (GGET, also through a local copy),
--     unless own_globals allows it                     writes <key> into global <name>
--   rawset on a table read from a global               rawset on global <name>
--   any read of _G, getfenv, setfenv, getglobal or setglobal   uses <name>
--     (but rawget(_G, "<constant>"): one named global read raw, no metamethod; TASK-045)
-- Exits 1 when the file does not compile.
local jutil = require("jit.util")
local vmdef = require("jit.vmdef")
local bit = require("bit")
local band, rshift = bit.band, bit.rshift
local funcinfo, funcbc, funck = jutil.funcinfo, jutil.funcbc, jutil.funck

local here = (arg[0]:match("^(.*)/[^/]+$") or ".")
local OWN = dofile(here .. "/own_globals.lua")

local BANNED = { _G = true, getfenv = true, setfenv = true, getglobal = true, setglobal = true }
local MODE_DST, MODE_BASE = 1, 2 -- lj_bc.h BCMdst, BCMbase

local function own(name)
  for _, p in ipairs(OWN.names) do
    if name:match(p) then return true end
  end
  return false
end

-- May the addon store `key` (a constant string, or nil for a computed key) into
-- the global table `root`?
local function storeAllowed(root, key)
  if own(root) then return true end
  local rule = OWN.indexed[root]
  if rule == true then return true end
  return type(rule) == "string" and type(key) == "string" and key:match(rule) ~= nil
end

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

local found = {}
local function report(fn, pc, what)
  found[#found + 1] = funcinfo(fn, pc).currentline .. "\t" .. what
end

local function scan(fn)
  local info = funcinfo(fn)
  if info.children then
    for n = -1, -1e9, -1 do
      local k = funck(fn, n)
      if k == nil then break end
      if type(k) == "proto" then scan(k) end
    end
  end
  local global = {} -- register -> the global it holds (from GGET, or MOV of one)
  for pc = 1, 1e9 do
    local ins, m = funcbc(fn, pc)
    if not ins then break end
    local op = opname(ins)
    local a, d = band(rshift(ins, 8), 0xff), rshift(ins, 16)
    local b, c = rshift(ins, 24), band(d, 0xff)
    local held
    if op == "GGET" then
      local name = funck(fn, -d - 1)
      if BANNED[name] and not (name == "_G" and rawgetConstant(fn, pc, a)) then report(fn, pc, "uses " .. name) end
      held = name
    elseif op == "GSET" then
      local name = funck(fn, -d - 1)
      if not own(name) then report(fn, pc, "writes global " .. name) end
    elseif op == "MOV" then
      held = global[d]
    elseif op == "TSETS" or op == "TSETV" or op == "TSETB" then
      local root = global[b]
      local key = op == "TSETS" and funck(fn, -c - 1) or nil
      if root and not storeAllowed(root, key) then
        report(fn, pc, ("writes %s into global %s"):format(key or "a field", root))
      end
    elseif op == "CALL" or op == "CALLM" or op == "CALLT" or op == "CALLMT" then
      -- with LJ_FR2 the first argument sits at A + 2, else at A + 1
      local target = global[a + 1] or global[a + 2]
      if global[a] == "rawset" and target then report(fn, pc, "rawset on global " .. target) end
    end
    local mode = band(m, 7)
    if mode == MODE_BASE then
      for r = a, 255 do global[r] = nil end
    elseif mode == MODE_DST then
      global[a] = held
    end
  end
end

local chunk, err = loadfile(arg[1])
if not chunk then
  io.stderr:write(tostring(err) .. "\n")
  os.exit(1)
end
scan(chunk)
for _, line in ipairs(found) do print(line) end
