local _, ns = ...

-- Import (PRD IMP-001..013, LIST-011): Character Notes' notes and ratings into the codex,
-- previewed first, never over a note the codex has. Character Notes' AceDB SavedVariables:
-- CharacterNotesDB.realm[<bucket>] = { notes = { [name] = text }, ratings = { [name] = n } },
-- <bucket> = GetRealmName(), or on Forever the ruleset ("PvE", "Hardcore", ...); nothing else
-- (profiles, global, the oldNotes / oldRatings backups) is read.
--   Import.MAX_READS  keys read per call at most (buckets and names), so a huge or hostile
--                     table costs bounded time
--   Import.Available() -> bool  not while Blizzard restricts addons (asked first, SAFE-009),
--                     and CharacterNotesDB is a table; asked each time, never cached
--   Import.Count(cnDB) -> found  the entries Plan looks at
--   Import.Plan(cnDB, store, client) -> plan  pure: reads cnDB and store.Get only
--     client.surnames  true: the Forever form (Names keys "first surname"; a bucket is no realm)
--     plan = { found, toImport = { { key, name, status, comment, surnameless } },
--              skippedExisting, skippedDuplicates, skippedInvalid }, found their sum
--     One entry per name in a bucket's notes or ratings, buckets then names in byte order:
--     invalid (no key, or neither non-empty text nor a rating -1/0/1), then duplicate (an
--     earlier valid entry's key, IMP-008), then existing (IMP-007). -1/0/1 map to
--     negative/neutral/positive, no rating to neutral, no text to "" (IMP-006). Retail: a
--     realm-less name takes its bucket's realm (IMP-013); Forever: a surname-less name keeps
--     its own key, surnameless = true (IMP-009)
--   Import.Apply(plan) -> imported | nil  Store.Save (source characternotes) of each entry the
--                     codex still lacks; nil, writing nothing, while restricted (IMP-003)
--   Import.Source     { State, Start } (Guard.Safe each) for SettingsPanel and
--                     ListWindow.SetImportSource, handed over at PLAYER_LOGIN
--     State() -> enabled, line, tone  restricted: false; not loaded: false, the reload
--                     hint; else found > 0, "N notes found in Character Notes", "positive"
--                     when found > 0
--     Start()         Dialogs.ConfirmImport, or Dialogs.ImportNothing when nothing is new;
--                     on confirm Apply, then Dialogs.ImportDone
-- Every key and value read from Character Notes passes Guard.CanRead first, through rawget
-- and next only: no metamethod runs.
local Import = {}
ns.Import = Import

local Guard, Names, Store, Client = ns.Guard, ns.Names, ns.Store, ns.Client
local L, Locale = ns.L, ns.Locale

Import.MAX_READS = 20000
local LONGEST = 128 -- bytes: longer than any name or realm the client makes

-- Character Notes' ratings (Core.lua RatingOptions, NotesDB:SetRating).
local STATUSES = { [-1] = "negative", [0] = "neutral", [1] = "positive" }

local function tableOf(v)
  if Guard.CanRead(v) and type(v) == "table" then return v end
  return nil
end

-- A readable string of at most LONGEST bytes, or nil.
local function short(s)
  if Guard.CanRead(s) and type(s) == "string" and #s <= LONGEST then return s end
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

-- The key, the name as shown and whether it has its second part; nil without a key.
local function keyOf(bucket, name, surnames)
  name = short(name)
  if name == nil then return nil end
  if surnames then
    local key, has = Names.Key(name)
    return key, Names.Display(name), has
  end
  local realm = name:match("^[^%-]*%-(.*)$")
  local second
  if realm == nil or not realm:find("[^%s%-%.]") then
    second = short(bucket)
    if second == nil then return nil end
  end
  local key, has = Names.FromParts(name, second)
  return key, Names.Display(name, second), has
end

function Import.Available()
  if Guard.IsChatLocked() then return false end
  return type(CharacterNotesDB) == "table"
end

function Import.Count(cnDB)
  local found = 0
  walk(cnDB, function() found = found + 1 end)
  return found
end

function Import.Plan(cnDB, store, client)
  local plan = { found = 0, toImport = {}, skippedExisting = 0, skippedDuplicates = 0, skippedInvalid = 0 }
  local surnames = client.surnames == true
  local seen = {}
  walk(cnDB, function(bucket, name, note, rating)
    plan.found = plan.found + 1
    local key, shown, has = keyOf(bucket, name, surnames)
    local comment, status = textOf(note), statusOf(rating)
    if key == nil or (comment == nil and status == nil) then
      plan.skippedInvalid = plan.skippedInvalid + 1
    elseif seen[key] then
      plan.skippedDuplicates = plan.skippedDuplicates + 1
    else
      seen[key] = true
      if store.Get(key) ~= nil then
        plan.skippedExisting = plan.skippedExisting + 1
      else
        plan.toImport[#plan.toImport + 1] = { key = key, name = shown, status = status or "neutral",
          comment = comment or "", surnameless = not has }
      end
    end
  end)
  return plan
end

function Import.Apply(plan)
  if Guard.IsChatLocked() then return nil end
  local imported = 0
  for _, e in ipairs(plan.toImport) do
    if Store.Get(e.key) == nil
      and Store.Save(e.key, { name = e.name, status = e.status, comment = e.comment, source = "characternotes" }) then
      imported = imported + 1
    end
  end
  return imported
end

---------------------------------------------------------------------------
-- The hook (SettingsPanel and ListWindow.SetImportSource)
---------------------------------------------------------------------------
local function state()
  if Guard.IsChatLocked() then return false end
  if not Import.Available() then
    return false, L["Character Notes isn't loaded. Enable it in the AddOns list, type /reload, then import."]
  end
  local found = Import.Count(CharacterNotesDB)
  return found > 0, Locale.plural(found, "%d notes found in Character Notes"), found > 0 and "positive" or nil
end

local function start()
  if not Import.Available() then return end
  local plan = Import.Plan(CharacterNotesDB, Store, { surnames = Client.UsesSurnames() })
  local count = #plan.toImport
  if count == 0 then
    ns.Dialogs.ImportNothing(plan.found)
    return
  end
  ns.Dialogs.ConfirmImport(plan.found, count, plan.found - count, function()
    local imported = Import.Apply(plan)
    if imported then ns.Dialogs.ImportDone(imported, plan.found - imported) end
  end)
end

Import.Source = { State = Guard.Safe(state, false), Start = Guard.Safe(start) }

ns.Init.Register("Import", function()
  if ns.SettingsPanel then ns.SettingsPanel.SetImportSource(Import.Source) end
  if ns.ListWindow then ns.ListWindow.SetImportSource(Import.Source) end
end)
