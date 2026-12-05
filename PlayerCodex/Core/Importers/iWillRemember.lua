local _, ns = ...

-- iWillRemember as an Import source (DR-017; PRD IMP-018/019/023/025), Forever only (its
-- TOC is 16001). iWillRemember keeps one note set per server ruleset (Normal, Hardcore,
-- RP-PvP, ...) in its SavedVariables (iWillRemember.toc:13), files iWillRemember_<x>.lua:
--   iWRRulesetStores.buckets[<ruleset key>] = { database, backup, memory,
--     settings = { MyCharacters, ... }, label, lastUsed }   (SharingScope.lua:47, 67-68,
--     94-111, 135); .scopeMigrations[<old key>] = <new key>: an early store copied into its
--     successor and kept as it was (:96-103); .legacy = { database, settings, ... }: the
--     pre-ruleset saves, adopted by the first ruleset, which sets .legacyAssignedTo (:72-78,
--     104-106); .pending: the store while no ruleset is known (:79-90, merged at :112-127)
--   iWRDatabase and iWRSettings.MyCharacters: the active store's tables, assigned at OnEnable
--     (PLAYER_LOGIN), 5 s later and on a ruleset change (SharingScope.lua:128-133,
--     EventHandler.lua:49-58, 122-123), or the pending store's (:85-89)
--   a database: ["<First Surname>-Forever"] = { [1] note, [2] rating -10..10, [3] time,
--     [4] coloured name, [5] date, [6] author (the writer's name in a class colour), [7]
--     "Forever", [8] faction, [9] personal, [10] history, [11] tombstones, [12] class,
--     [13] race }   (iWRFunctions.lua:2794-2808; the key :84-106)
-- Read(client) -> rows, counts (Import's contract), read when the player presses Import:
-- every store's notes, each table once: iWRDatabase first (the live one), then each bucket's
-- database in byte order of its key, skipping a migrated store, then the legacy copy while
-- no ruleset has adopted it. In each, keys in byte order (Plan keeps the first occurrence).
-- The rating decides: below 0 negative, 0 neutral, above 0 positive; one that is no readable
-- finite number makes the entry invalid. An author who is none of the player's characters
-- (MyCharacters of every store read) wrote it and shared it in: counted shared (IMP-023); no
-- author: the player's own. Otherwise a row: the key without its "-Forever" (Plan keys it),
-- the note the comment (none when it is no readable string). Bucket keys, then the
-- characters, then the notes count against Import.MAX_READS (read per call); every key and
-- value passes Guard.CanRead and a type check first, through rawget and next only; nothing is
-- written.
local Guard, Import, Names = ns.Guard, ns.Import, ns.Names

local LONGEST = 128 -- bytes: longer than any character's name

local function tableOf(v)
  if Guard.CanRead(v) and type(v) == "table" then return v end
  return nil
end

-- The note's text, or nil.
local function textOf(note)
  if Guard.CanRead(note) and type(note) == "string" then return note end
  return nil
end

-- The rating's status; nil unless it is a readable, finite number.
local function statusOf(rating)
  if not Guard.CanRead(rating) or type(rating) ~= "number" or rating ~= rating
    or rating == math.huge or rating == -math.huge then
    return nil
  end
  if rating < 0 then return "negative" end
  if rating > 0 then return "positive" end
  return "neutral"
end

-- t's readable string keys in byte order and their values as next gave them (never read
-- again), at most left read; the reads left; how many keys were no readable string.
local function sortedKeys(t, left)
  local keys, values, bad = {}, {}, 0
  for key, value in next, t do
    if left <= 0 then break end
    left = left - 1
    if Guard.CanRead(key) and type(key) == "string" then
      keys[#keys + 1] = key
      values[key] = value
    else
      bad = bad + 1
    end
  end
  table.sort(keys)
  return keys, values, left, bad
end

-- Adds a store to list unless its database is no table or was added already.
local function add(list, seen, database, settings)
  local db = tableOf(database)
  if db == nil or seen[db] then return end
  seen[db] = true
  list[#list + 1] = { db = db, settings = tableOf(settings) }
end

-- Whether the bucket under key was copied into a successor (scopeMigrations names it), or
-- that cannot be read.
local function migrated(migrations, key)
  local to = migrations and rawget(migrations, key)
  return not Guard.CanRead(to) or to ~= nil
end

-- Every store to read, in order (see the header), and the reads left.
local function storesOf(left)
  local list, seen = {}, {}
  add(list, seen, rawget(_G, "iWRDatabase"), rawget(_G, "iWRSettings"))
  local s = tableOf(rawget(_G, "iWRRulesetStores"))
  if s == nil then return list, left end
  local buckets, migrations = tableOf(rawget(s, "buckets")), tableOf(rawget(s, "scopeMigrations"))
  if buckets then
    local keys, values
    keys, values, left = sortedKeys(buckets, left)
    for _, key in ipairs(keys) do
      local b = not migrated(migrations, key) and tableOf(values[key])
      if b then add(list, seen, rawget(b, "database"), rawget(b, "settings")) end
    end
  end
  -- Unadopted as the addon tests it: "not legacyAssignedTo" (SharingScope.lua:104).
  local assigned = rawget(s, "legacyAssignedTo")
  local legacy = Guard.CanRead(assigned) and not assigned and tableOf(rawget(s, "legacy"))
  if legacy then add(list, seen, rawget(legacy, "database"), rawget(legacy, "settings")) end
  return list, left
end

-- The player's characters as iWillRemember records them, in every store read (each store's
-- own table: a store reached twice is never read, add), keyed as Names keys a name; and the
-- reads left.
local function mine(list, left)
  local own = {}
  for _, store in ipairs(list) do
    local chars = store.settings and tableOf(rawget(store.settings, "MyCharacters"))
    for name, on in next, chars or {} do
      if left <= 0 then break end
      left = left - 1
      if Guard.CanRead(name) and Guard.CanRead(on) and on and type(name) == "string" and #name <= LONGEST then
        local key = Names.Key(name)
        if key then own[key] = true end
      end
    end
  end
  return own, left
end

-- "own" (no author, or one of the player's characters), "shared" (another player's), or
-- nil (an author that is no name).
local function authorship(author, own)
  if not Guard.CanRead(author) then return nil end
  if author == nil then return "own" end
  if type(author) ~= "string" or #author > LONGEST then return nil end
  author = author:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")
  if not author:find("%S") then return "own" end
  local key = Names.Key(author)
  if key ~= nil and own[key] then return "own" end
  return "shared"
end

local function read()
  local rows, counts = {}, { shared = 0, ignored = 0, invalid = 0 }
  local list, left = storesOf(Import.MAX_READS)
  local own
  own, left = mine(list, left)
  for _, store in ipairs(list) do
    local keys, values, bad
    keys, values, left, bad = sortedKeys(store.db, left)
    counts.invalid = counts.invalid + bad
    for _, key in ipairs(keys) do
      local entry = tableOf(values[key])
      local status = entry and statusOf(rawget(entry, 2))
      local whose = status and authorship(rawget(entry, 6), own)
      if not whose then
        counts.invalid = counts.invalid + 1
      elseif whose == "shared" then
        counts.shared = counts.shared + 1
      else
        rows[#rows + 1] = { name = (key:gsub("%-Forever$", "")), status = status, comment = textOf(rawget(entry, 1)) }
      end
    end
  end
  return rows, counts
end

Import.Register({ id = "iwillremember", folder = "iWillRemember", label = "iWillRemember",
  clients = { forever = true }, Read = read })
