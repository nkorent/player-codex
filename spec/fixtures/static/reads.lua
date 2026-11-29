-- Fixture for rules.globalReads (spec/static_spec.lua). Reads TopLevel (twice), Nested
-- (in a function), Deeper (in a function in a function in a table), LateRead and print;
-- the locals, the vararg and the field stores are not globals.
local _, ns = ...
local x = TopLevel
local function f() return Nested end
local t = { g = function() return function() return Deeper.field end end }
local own = { y = 1, ns = ns, again = TopLevel }
own.z = x
print(LateRead, f, t, own)
