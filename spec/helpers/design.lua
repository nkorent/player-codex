-- DESIGN.md as data, read from the file, so a spec compares the code and the art with
-- the design document itself (never with a copy of its own constants).
--   design.text()        the whole file
--   design.color(name)   a "#rrggbb" token of the front matter, as "rrggbb" (lower case);
--                        raises for a missing token
--   design.rgba(name)    an "rgba(r,g,b,a)" token as four numbers; raises when missing
--   design.bytes(hex)    "rrggbb" as three numbers from 0 to 255
local M = {}

local cache

function M.text()
  if not cache then
    local f = assert(io.open("DESIGN.md", "rb"))
    cache = f:read("*a")
    f:close()
  end
  return cache
end

local function esc(name) return (name:gsub("%-", "%%-")) end

function M.color(name)
  local hex = M.text():match("\n  " .. esc(name) .. ': "#(%x%x%x%x%x%x)"\n')
  assert(hex, "DESIGN.md has no colour token " .. name)
  return hex:lower()
end

function M.rgba(name)
  local r, g, b, a = M.text():match("\n  " .. esc(name) .. ': "rgba%((%d+),(%d+),(%d+),([%d%.]+)%)"\n')
  assert(r, "DESIGN.md has no rgba token " .. name)
  return tonumber(r), tonumber(g), tonumber(b), tonumber(a)
end

function M.bytes(hex)
  return tonumber(hex:sub(1, 2), 16), tonumber(hex:sub(3, 4), 16), tonumber(hex:sub(5, 6), 16)
end

return M
