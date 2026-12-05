local _, ns = ...

-- Character Notes as an Import source (DR-017; PRD IMP-005/006/009/012/013). Its AceDB
-- SavedVariables: CharacterNotesDB.realm[<bucket>] = { notes = { [name] = text },
-- ratings = { [name] = n } }, <bucket> = GetRealmName(), or on Forever the ruleset ("PvE",
-- "Hardcore", ...); nothing else (profiles, global, the oldNotes / oldRatings backups) is read.
-- Read(client) -> rows, counts (Import's contract): one entry per name in a bucket's notes,
-- plus each name of its ratings the notes lack; buckets, then names, string keys in byte order
-- first, then the rest (the first occurrence never depends on next order). An entry with
-- neither non-empty text nor a rating -1/0/1 is counted invalid (IMP-012); any other is a row:
-- -1/0/1 negative/neutral/positive, no rating neutral, no text "" (IMP-006). second: on
-- Retail a name without a written realm (none, or only spaces, hyphens and periods after its
-- first hyphen) takes its bucket (IMP-013); on Forever (client.surnames) a bucket is never a
-- surname. Every key read, buckets included, counts against Import.MAX_READS (read per call);
-- every key and value passes Guard.CanRead first, through rawget and next only.
local Guard, Import = ns.Guard, ns.Import

-- Character Notes' ratings (Core.lua RatingOptions, NotesDB:SetRating).
local STATUSES = { [-1] = "negative", [0] = "neutral", [1] = "positive" }

local function tableOf(v)
  if Guard.CanRead(v) and type(v) == "table" then return v end
  return nil
end

-- Readable, non-empty note text, or nil.
local function textOf(note)
  if Guard.CanRead(note) and type(note) == "string" and note ~= "" then return note end
  return nil
end

local function statusOf(rating)
  if not Guard.CanRead(rating) then return nil end
  return STATUSES[rating]
end

-- Adds t's readable keys that skip lacks to strings (string keys) or others, reading at
-- most left keys; returns what is left.
local function collect(t, skip, strings, others, left)
  if not t then return left end
  for k in next, t do
    if left <= 0 then return 0 end
    left = left - 1
    if Guard.CanRead(k) and not (skip and rawget(skip, k) ~= nil) then
      if type(k) == "string" then strings[#strings + 1] = k else others[#others + 1] = k end
    end
  end
  return left
end

local function ordered(strings, others)
  table.sort(strings)
  for _, k in ipairs(others) do strings[#strings + 1] = k end
  return strings
end

-- visit(bucket, name, note, rating) for each entry of cnDB.realm, in byte order.
local function walk(cnDB, visit)
  local realms = tableOf(cnDB) and tableOf(rawget(cnDB, "realm"))
  if not realms then return end
  local buckets, others = {}, {}
  local left = collect(realms, nil, buckets, others, Import.MAX_READS)
  for _, bucket in ipairs(ordered(buckets, others)) do
    local b = tableOf(rawget(realms, bucket))
    if b then
      local notes, ratings = tableOf(rawget(b, "notes")), tableOf(rawget(b, "ratings"))
      local names, odd = {}, {}
      left = collect(notes, nil, names, odd, left)
      left = collect(ratings, notes, names, odd, left)
      for _, name in ipairs(ordered(names, odd)) do
        visit(bucket, name, notes and rawget(notes, name), ratings and rawget(ratings, name))
      end
    end
  end
end

-- A name with a written realm: something but spaces, hyphens and periods after its first
-- hyphen (Names strips those from a realm, so nothing else is left: IMP-013).
local function hasRealm(name)
  local realm = name:match("^[^%-]*%-(.*)$")
  return realm ~= nil and realm:find("[^%s%-%.]") ~= nil
end

-- The row's second part: the bucket for a Retail name without a written realm, else nil.
local function secondOf(bucket, name, surnames)
  if surnames or type(name) ~= "string" or hasRealm(name) then return nil end
  return bucket
end

local function read(client)
  local rows, invalid = {}, 0
  local surnames = type(client) == "table" and client.surnames == true
  walk(rawget(_G, "CharacterNotesDB"), function(bucket, name, note, rating)
    local comment, status = textOf(note), statusOf(rating)
    if comment == nil and status == nil then
      invalid = invalid + 1
    else
      rows[#rows + 1] = { name = name, second = secondOf(bucket, name, surnames), status = status or "neutral",
        comment = comment or "" }
    end
  end)
  return rows, { shared = 0, ignored = 0, invalid = invalid }
end

Import.Register({ id = "characternotes", folder = "CharacterNotes", label = "Character Notes",
  clients = { forever = true, retail = true }, Read = read })
