-- Loaded by busted before every spec file (.busted: helper). Installs the global
-- empty-ring check (spec/helpers/guard_ring.lua) as a root after_each, so every
-- test, in every later task, inherits it.
local busted = require("busted")
local guard_ring = require("spec.helpers.guard_ring")

-- "describe it" names, up to (not including) the file block.
local function fullName(element)
  local names = {}
  local el = element
  while el and el.descriptor ~= "file" do
    if el.name then table.insert(names, 1, el.name) end
    el = busted.parent(el)
  end
  return table.concat(names, " ")
end

local current
busted.subscribe({ "test", "start" }, function(element)
  current = fullName(element)
  -- nil, true: let the other subscribers (the output handler) see the event too
  return nil, true
end)

busted.after_each(function() guard_ring.check(current) end)
