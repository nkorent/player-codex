-- iWillRemember's SavedVariables, rebuilt from facts (none of its code): the shapes
-- iWillRemember 0.24.11 (Crasling; TOC 16001, Forever only) writes, read in
-- Crasling/iWillRemember at 3fa2659 (2026-11-29; research-importers/src/Crasling_iWillRemember/repo).
-- Files are iWillRemember_<name>.lua, cited as <name>.lua.
--   iwr.key(name)             the database key on Forever: "<First Surname>-Forever"
--                             (iWRFunctions.lua:84-106: the realm is always "Forever")
--   iwr.author(name[, class]) the author CreateNote saves: the writer's name in its class
--                             colour, then "|r" (iWRFunctions.lua:1271-1279, :2723-2724;
--                             the class colours Main.lua:242-256)
--   iwr.entry(o)              one entry, CreateNote's array (iWRFunctions.lua:2794-2808):
--                             [1] o.note or "", [2] o.rating or 0, [3] a time, [4] the
--                             coloured name, [5] a date, [6] o.author or the default
--                             author, [7] "Forever", [8] "Horde", [9] o.personal,
--                             [10] o.history, [12] class, [13] race
--   iwr.note(db, name, o)     db[iwr.key(name)] = iwr.entry(o); returns db
--   iwr.stores()              an iWRRulesetStores, the SavedVariable that holds every
--                             ruleset's store (iWillRemember.toc:13; SharingScope.lua:67-68):
--                             { buckets = {} }
--   iwr.bucket(stores, key)   a ruleset's bucket under stores.buckets[key]: { database,
--                             backup, memory, settings = { MyCharacters = { [iwr.ME] = true } },
--                             label } (SharingScope.lua:94-111, 135); keys as
--                             ReadSharingRuleset builds them (:47): iwr.NORMAL "s-11-1-0-0-pve",
--                             iwr.HARDCORE "s-11-1-0-0-hc", iwr.RPPVP "s-11-1-0-0-rppvp"; an early
--                             test build's key iwr.OLD "f-11-1-0-0-0" (:48, 96-103)
--   Both calls below first keep the old saves the way every ActivateSharingRuleset does:
--                             while stores.legacy is nil, it becomes a deep copy of
--                             env.iWRDatabase and its MyCharacters (SharingScope.lua:72-78)
--   iwr.pending(env, stores)  ActivateSharingRuleset while no ruleset can be read (OnEnable
--                             before the game rules are known: SharingScope.lua:79-90):
--                             stores.pending = { database, backup, memory, settings }, and
--                             env.iWRDatabase / env.iWRSettings.MyCharacters become its tables;
--                             MyCharacters holds iwr.ME (EventHandler.lua:187-191)
--   iwr.activate(env, stores, key)  ActivateSharingRuleset once the ruleset is known (OnEnable,
--                             5 s after login, a ruleset change: EventHandler.lua:49-58, 122-123;
--                             Sharing.lua:713-723): a ruleset without a bucket gets a deep copy
--                             of the legacy store while no ruleset has adopted it, and sets
--                             stores.legacyAssignedTo, else an empty one (:104-110); then
--                             pending notes the bucket lacks move into it
--                             and stores.pending goes (:112-127); env.iWRDatabase becomes the
--                             bucket's database and env.iWRSettings.MyCharacters its
--                             MyCharacters (:128-133); the other buckets stay as they were
--   iwr.ME                    the player's character, "Thrall Doomhammer"
local iwr = {}

iwr.NORMAL, iwr.HARDCORE, iwr.RPPVP, iwr.OLD = "s-11-1-0-0-pve", "s-11-1-0-0-hc", "s-11-1-0-0-rppvp", "f-11-1-0-0-0"
iwr.ME = "Thrall Doomhammer"

function iwr.key(name) return name .. "-Forever" end

function iwr.author(name, class)
  local colours = { WARRIOR = "|cFFC79C6E", MAGE = "|cFF40C7EB" }
  return (colours[class] or "|cffff9716") .. name .. "|r"
end

function iwr.entry(o)
  o = o or {}
  return { o.note or "", o.rating or 0, 1764000000, "|cFFC79C6E" .. (o.shown or "Someone"), "04 Dec 2026",
    o.author == nil and iwr.author(iwr.ME, "WARRIOR") or o.author, "Forever", "Horde", o.personal, o.history,
    nil, [12] = "WARRIOR", [13] = "Orc" }
end

function iwr.note(db, name, o)
  db[iwr.key(name)] = iwr.entry(o)
  return db
end

function iwr.stores() return { buckets = {} } end

function iwr.bucket(stores, key)
  local b = { database = {}, backup = {}, memory = {}, settings = { MyCharacters = { [iwr.ME] = true } }, label = key }
  stores.buckets[key] = b
  return b
end

-- A deep copy, as the client's CopyTable makes.
local function copy(v)
  if type(v) ~= "table" then return v end
  local out = {}
  for k, x in pairs(v) do out[k] = copy(x) end
  return out
end

local function keepLegacy(env, stores)
  if stores.legacy then return end
  local chars = env.iWRSettings and env.iWRSettings.MyCharacters
  stores.legacy = copy({ database = env.iWRDatabase or {}, backup = {}, memory = {}, settings = { MyCharacters = chars } })
end

function iwr.pending(env, stores)
  keepLegacy(env, stores)
  stores.pending = stores.pending
    or { database = {}, backup = {}, memory = {}, settings = { MyCharacters = { [iwr.ME] = true } } }
  env.iWRDatabase = stores.pending.database
  env.iWRSettings = env.iWRSettings or {}
  env.iWRSettings.MyCharacters = stores.pending.settings.MyCharacters
  return stores.pending
end

function iwr.activate(env, stores, key)
  keepLegacy(env, stores)
  local b = stores.buckets[key]
  if not b then
    if not stores.legacyAssignedTo then
      b, stores.legacyAssignedTo = copy(stores.legacy), key
    else
      b = { database = {}, backup = {}, memory = {}, settings = {} }
    end
    b.settings.MyCharacters = b.settings.MyCharacters or {}
    stores.buckets[key] = b
  end
  if stores.pending then
    for name, entry in pairs(stores.pending.database) do
      if not b.database[name] then b.database[name] = entry end
    end
    for name, on in pairs(stores.pending.settings.MyCharacters) do b.settings.MyCharacters[name] = on end
    stores.pending = nil
  end
  env.iWRDatabase = b.database
  env.iWRSettings = env.iWRSettings or {}
  env.iWRSettings.MyCharacters = b.settings.MyCharacters
end

return iwr
