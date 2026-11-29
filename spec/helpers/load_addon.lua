-- Loads addon files the way the WoW client does: each file receives
-- (addonName, ns). The addon name is the basename of dir (or name, when given: the
-- client reports the folder's name, whatever the addon is called). An optional env
-- table is used as the files' global environment (fake WoW API injection).
-- An optional ns continues loading into an existing namespace.
-- Returns ns so callers can load more files into the same namespace.
-- Every namespace is registered with the global empty-ring check (guard_ring).
local guard_ring = require("spec.helpers.guard_ring")

return function(dir, files, env, ns, name)
  ns = ns or {}
  guard_ring.track(ns)
  local addonName = name or dir:match("([^/]+)/*$")
  for _, f in ipairs(files) do
    local chunk = assert(loadfile(dir .. "/" .. f))
    if env then setfenv(chunk, env) end
    chunk(addonName, ns)
  end
  return ns
end
