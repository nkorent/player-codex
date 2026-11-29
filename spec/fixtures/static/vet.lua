-- Functions for the vet-order rule (rules.vetOrder in spec/helpers/static_rules.lua).
-- Never loaded. Each function is named for what it does; static_spec lists which ones
-- must pass and which are flagged, and on which line. `end` stands at column 0, as in
-- the addon.
local function vettedFirst(s)
  return canRead(s) and type(s) == "string" and s ~= ""
end

local function typedFirst(s)
  return type(s) == "string" and canRead(s)
end

local function comparedFirst(s)
  return s ~= "" and canRead(s)
end

local function neverVetted(s)
  return s == "x"
end

local function neverUsed(s)
  return true
end

local function liveAfterTheCall()
  local ok, r = pcall(GetRealm)
  if ok and Guard.CanRead(r) and type(r) == "string" and r ~= "" then return r end
end

local function comparedBeforeTheVet()
  local ok, r = pcall(GetRealm)
  if ok and r ~= "" and Guard.CanRead(r) then return r end
end

local function twoValues(name, second)
  if not readable(name) or not canRead(second) or name == "" then return nil end
end

local function secondComparedFirst(name, second)
  if not readable(name) or second == nil or not canRead(second) then return nil end
end

local function fieldAndLookalikes(s)
  local t = {}
  t.s = 1
  local ss, s2 = 1, 2
  return canRead(s) and ss == s2
end

local function vetterWithAPrefix(s)
  return mycanRead(s)
end

local function vetterNeedsTheWholeValue(s)
  return canRead(s.name)
end
