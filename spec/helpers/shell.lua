-- Shell helper for specs that drive tools or build file trees at runtime.
--   shell.ROOT          the project root (busted runs from it)
--   shell.q(s)          s quoted for /bin/sh
--   shell.run(cmd)      -> exit code, combined stdout+stderr
--   shell.tmpdir()      a new empty temp dir (remove it with shell.rm)
--   shell.write(p, s)   writes s to p, creating parent dirs (a mkdir process only when
--                       the folder is missing)
--   shell.rm(p)         rm -rf p
local M = {}

local function q(s)
  return "'" .. tostring(s):gsub("'", "'\\''") .. "'"
end
M.q = q

local function capture(cmd)
  local p = assert(io.popen(cmd))
  local out = p:read("*a")
  p:close()
  return out
end

M.ROOT = (capture("pwd -P"):gsub("%s+$", ""))

-- io.popen's close() gives no exit status in Lua 5.1, so the command echoes it.
function M.run(cmd)
  local out = capture("(" .. cmd .. ") 2>&1; echo \"__EXIT:$?\"")
  local code = tonumber(out:match("__EXIT:(%d+)%s*$"))
  return code, (out:gsub("__EXIT:%d+%s*$", ""))
end

function M.tmpdir()
  return (capture("mktemp -d"):gsub("%s+$", ""))
end

function M.write(path, content)
  local f = io.open(path, "wb")
  if not f then -- the folder is missing: make it (a process only when needed)
    local dir = path:match("^(.*)/[^/]+$")
    if dir then assert(M.run("mkdir -p " .. q(dir)) == 0, "mkdir failed: " .. dir) end
    f = assert(io.open(path, "wb"))
  end
  f:write(content)
  f:close()
end

function M.rm(path)
  if path and path ~= "" and path ~= "/" then os.execute("rm -rf " .. q(path)) end
end

return M
