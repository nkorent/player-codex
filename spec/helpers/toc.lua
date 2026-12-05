-- TOC helper.
--   toc.parse(path) -> { meta = { [Key] = value }, files = { entry, ... } }
--     meta holds the `## Key: Value` lines; files lists the file entries in order
--     (as written, backslashes kept).
--   toc.check(dir) -> { problem, ... }  (empty when the addon tree is valid)
--     The rules of DR-001 and the task contracts: exactly one TOC, named
--     PlayerCodex_Mainline.toc; the required metadata; backslash-only, existing,
--     unique entries in section order (Locales < Core < Integrations < UI); every
--     .lua / .xml file on disk listed.
local shell = require("spec.helpers.shell")

local M = {}

M.NAME = "PlayerCodex_Mainline.toc"
M.SECTIONS = { "Locales", "Core", "Integrations", "UI" }
M.INTERFACES = { "120105", "120107", "16001" }
M.REQUIRED = { Version = "0.3.0", SavedVariables = "PlayerCodexDB" }
M.NON_EMPTY = { "Title", "Notes", "IconTexture" }

local RANK = {}
for i, s in ipairs(M.SECTIONS) do RANK[s] = i end

function M.parse(path)
  local t = { meta = {}, files = {} }
  for line in io.lines(path) do
    line = line:gsub("%s+$", "")
    local key, value = line:match("^##%s*([%w%-_]+)%s*:%s*(.-)$")
    if key then
      t.meta[key] = value
    elseif line ~= "" and not line:match("^#") then
      t.files[#t.files + 1] = line
    end
  end
  return t
end

-- Files under dir matching a find(1) expression, relative to dir, sorted.
local function find(dir, expr)
  local code, out = shell.run("cd " .. shell.q(dir) .. " && find . -type f " .. expr .. " | sort")
  assert(code == 0, "find failed in " .. dir .. ": " .. out)
  local list = {}
  for line in out:gmatch("[^\n]+") do list[#list + 1] = line:gsub("^%./", "") end
  return list
end

local function toSet(list)
  local s = {}
  for _, v in ipairs(list) do s[v] = true end
  return s
end

-- The items of a comma-separated TOC value.
local function list(value)
  local items = {}
  for v in (value or ""):gmatch("[^,%s]+") do items[#items + 1] = v end
  return items
end

local function checkMeta(meta, problems)
  local got = list(meta.Interface)
  table.sort(got)
  local want = {}
  for i, v in ipairs(M.INTERFACES) do want[i] = v end
  table.sort(want)
  if table.concat(got, ",") ~= table.concat(want, ",") then
    problems[#problems + 1] = ("Interface must be %s, got '%s'"):format(
      table.concat(M.INTERFACES, ", "), meta.Interface or "")
  end
  for _, key in ipairs(M.NON_EMPTY) do
    if (meta[key] or "") == "" then problems[#problems + 1] = key .. " must not be empty" end
  end
  for key, value in pairs(M.REQUIRED) do
    if meta[key] ~= value then
      problems[#problems + 1] = ("%s must be %s, got '%s'"):format(key, value, meta[key] or "")
    end
  end
  if not toSet(list(meta.OptionalDeps)).CharacterNotes then problems[#problems + 1] = "OptionalDeps must include CharacterNotes" end
end

local function checkEntries(dir, files, problems)
  local seen, lastRank, lastEntry = {}, 0, nil
  for _, entry in ipairs(files) do
    local path = entry:gsub("\\", "/")
    if entry:find("/", 1, true) then
      problems[#problems + 1] = entry .. ": use backslash path separators"
    end
    if seen[path] then problems[#problems + 1] = entry .. ": listed twice" end
    seen[path] = true
    local fh = io.open(dir .. "/" .. path, "r")
    if fh then fh:close() else problems[#problems + 1] = entry .. ": listed but missing on disk" end
    local rank = RANK[path:match("^([^/]+)/")]
    if not rank then
      problems[#problems + 1] = entry .. ": not in a known section (" .. table.concat(M.SECTIONS, ", ") .. ")"
    elseif rank < lastRank then
      problems[#problems + 1] = ("%s comes before %s: section order must be %s"):format(
        lastEntry, entry, table.concat(M.SECTIONS, " < "))
    else
      lastRank, lastEntry = rank, entry
    end
  end
  return seen
end

function M.check(dir)
  local problems = {}
  local tocs = find(dir, "-name '*.toc'")
  local hasMain = false
  for _, f in ipairs(tocs) do
    if f == M.NAME then
      hasMain = true
    else
      problems[#problems + 1] = f .. ": only " .. M.NAME .. " may exist (DR-001)"
    end
  end
  if not hasMain then
    problems[#problems + 1] = M.NAME .. " is missing"
    return problems
  end

  local t = M.parse(dir .. "/" .. M.NAME)
  checkMeta(t.meta, problems)
  local listed = checkEntries(dir, t.files, problems)
  for _, f in ipairs(find(dir, "\\( -name '*.lua' -o -name '*.xml' \\)")) do
    if not listed[f] then problems[#problems + 1] = f .. ": not listed in the TOC" end
  end
  return problems
end

return M
