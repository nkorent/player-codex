local _, ns = ...

-- Blacklist Warden as an Import source (DR-017; PRD IMP-021, IMP-025, IMP-029). Its AceDB
-- SavedVariables (its source read for the shape only): BlacklistWardenDB.global.
-- blacklistedPlayers[<its lower-cased key>] = { name, server, class, reason, notes, date,
-- muted } (Core.lua:111-115, :578-595, :510-521). server: the realm on Retail (the player's
-- own for a unit without one, :493-509), the surname or "" on Forever (:480-484). reason: one
-- of its reason labels as shown (:117-126), the first, its catch-all "All" ("全部" in a
-- Chinese client, local.lua:12-13, :37), when the player picks none (:626, :633). Nothing
-- else is read. Read(client) -> rows, counts (Import's contract): one negative row per entry,
-- keys in byte order (the first occurrence never depends on next order), second = server,
-- the comment "reason: notes" of the trimmed parts, either alone when the other is empty
-- (IMP-021); the catch-all is no reason. An unreadable key, an entry that is no table, a name
-- that is no string, or a server, reason or notes there but no string is counted invalid.
-- Every key read counts against Import.MAX_READS (read per call); Guard.CanRead first on
-- every key and value; rawget and next only; nothing is written. Plan strips colour codes
-- and cuts the comment.
local Guard, Import, trim = ns.Guard, ns.Import, ns.Util.trim

-- The catch-all reason in Blacklist Warden's two languages (orchestrator decision 2026-12-04).
local CATCH_ALL = { ["All"] = true, ["全部"] = true }

local function tableOf(v)
  if Guard.CanRead(v) and type(v) == "table" then return v end
  return nil
end

-- A text field: "" when absent, the string when it is a readable one, else false.
local function textOf(v)
  if not Guard.CanRead(v) then return false end
  if v == nil then return "" end
  if type(v) ~= "string" then return false end
  return v
end

-- "a: b" of the trimmed parts, or the one that is not empty, or "" (IMP-021).
local function joined(a, b)
  a, b = trim(a), trim(b)
  if a == "" then return b end
  if b == "" then return a end
  return a .. ": " .. b
end

-- t's keys, reading at most left: numbers ascending, strings in byte order, then the rest;
-- returns them, what is left and how many keys were unreadable.
local function keysOf(t, left)
  local numbers, strings, others, unreadable = {}, {}, {}, 0
  for k in next, t do
    if left <= 0 then break end
    left = left - 1
    if not Guard.CanRead(k) then
      unreadable = unreadable + 1
    elseif type(k) == "number" then
      numbers[#numbers + 1] = k
    elseif type(k) == "string" then
      strings[#strings + 1] = k
    else
      others[#others + 1] = k
    end
  end
  table.sort(numbers)
  table.sort(strings)
  for _, k in ipairs(strings) do numbers[#numbers + 1] = k end
  for _, k in ipairs(others) do numbers[#numbers + 1] = k end
  return numbers, left, unreadable
end

-- The entry's row, or nil when it is invalid.
local function rowOf(entry)
  if not entry then return nil end
  local name = rawget(entry, "name")
  if not Guard.CanRead(name) or type(name) ~= "string" then return nil end
  local server, reason = textOf(rawget(entry, "server")), textOf(rawget(entry, "reason"))
  local notes = textOf(rawget(entry, "notes"))
  if not server or not reason or not notes then return nil end
  if CATCH_ALL[trim(reason)] then reason = "" end
  return { name = name, second = server, status = "negative", comment = joined(reason, notes) }
end

local function read()
  local rows, invalid = {}, 0
  local db = tableOf(rawget(_G, "BlacklistWardenDB"))
  local global = db and tableOf(rawget(db, "global"))
  local players = global and tableOf(rawget(global, "blacklistedPlayers"))
  if players then
    local keys, _, unreadable = keysOf(players, Import.MAX_READS)
    invalid = unreadable
    for _, k in ipairs(keys) do
      local row = rowOf(tableOf(rawget(players, k)))
      if row then rows[#rows + 1] = row else invalid = invalid + 1 end
    end
  end
  return rows, { shared = 0, ignored = 0, invalid = invalid }
end

Import.Register({ id = "blacklistwarden", folder = "BlacklistWarden", label = "Blacklist Warden",
  clients = { forever = true, retail = true }, Read = read })
