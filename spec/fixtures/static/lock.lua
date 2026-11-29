-- Functions for the lock-first rule (rules.lockFirst in spec/helpers/static_rules.lua).
-- Never loaded. Each function is named for what it does; static_spec lists which ones
-- must pass and which are flagged, and on which line. `end` stands at column 0, as in
-- the addon.
local function gateFirst(a, b)
  if paused() then return a end
  return type(a) == "string" and b
end

local function typedBeforeTheGate(a)
  if type(a) ~= "string" then return a end
  if paused() then return a end
end

local function comparedBeforeTheGate(a, b)
  local _ = a == nil or b == nil
  if paused() then return a end
end

local function gateAlsoTestsTheValue(a)
  if paused() or a == nil then return a end
  return a
end

local function gateAfterAComment(a)
  -- a comment is not a statement: the gate is still first
  if paused() then return a end
  return a
end

local function gateOverSeveralLines(a)
  if   paused()
  then return a end
  return a
end

local function emptyBody(a)
end

local anonymousOnlyDelegates = Guard.Safe(function(_, name, ...)
  return Thing.Decorate(name, (select(2, ...)))
end, function(_, name) return name end)

local anonymousReadsFirst = Guard.Safe(function(_, name, ...)
  if not name then return name end
  return Thing.Decorate(name, (select(2, ...)))
end, function(_, name) return name end)

local anonymousReadsAfter = Guard.Safe(function(_, name, ...)
  return Thing.Decorate(name, (select(2, ...))) or type(name)
end, function(_, name) return name end)
