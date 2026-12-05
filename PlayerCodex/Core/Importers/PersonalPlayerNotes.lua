local _, ns = ...

-- Personal Player Notes as an Import source (DR-017; PRD IMP-008, IMP-022, IMP-025, IMP-029).
-- Its AceDB SavedVariables (its source read for the shape only): PersonalPlayerNotesDB.
-- profiles[<profile>] = { listedPlayers = { [i] = { id, name, realm, reason, description,
-- ... } }, reasons = { [id] = { id, reason, ... } }, ... } (PersonalPlayerNotesConfig.lua
-- :167-243, :1676-1697). realm: the realm on Retail, the surname on Forever (Config.lua:984),
-- or GetRealmName() for a unit without one (PersonalPlayerNotes.lua:365, 519, 598); reason:
-- an index into the profile's reasons, whose reason is the label (PersonalPlayerNotes.lua:606).
-- Reason 1 is the built-in "None" (Config.lua:212-214, :840-846), which its tooltip leaves
-- out (PersonalPlayerNotes.lua:622-623). Nothing else is read. Read(client) -> rows, counts:
-- one neutral row per listed player of every profile (IMP-022), profiles in byte order, then
-- players by index (Plan counts a character's later rows as duplicates, IMP-008); second =
-- realm, but on Forever (client.surnames) "Forever" or the player's own realm becomes ""
-- (IMP-025); the comment "label: description" of the trimmed parts, either alone when the
-- other is empty. The default example (Config.lua:232-241, either locale) is the addon's own
-- sample, dropped without a count (orchestrator decision 2026-12-04). An unreadable key, an
-- entry that is no table, a name that is no string, a realm or description there but no
-- string, a realm over Import.LONGEST_RAW bytes, or a reason there but no number is counted
-- invalid; a description is cut to Import.COMMENT_RAW bytes first. Bounds, vetting, rawget and
-- next only, no write, colours and cut: as in BlacklistWarden.lua.
local Guard, Import, Client, Util = ns.Guard, ns.Import, ns.Client, ns.Util
local trim, fold = Util.trim, Util.fold

-- The default example (Locales/enUS.lua:157-158, zhCN.lua:163-164): name -> realm. AceDB
-- writes it back at listedPlayers[1] whenever the list was saved empty (AceDB-3.0.lua
-- copyDefaults, :88-131).
local EXAMPLE = { ["Example"] = { ["Silvermoon"] = true }, ["变异骷髅"] = { ["灰烬使者"] = true } }
local NONE = 1 -- the built-in reason: no label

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

-- "a: b" of the trimmed parts, or the one that is not empty, or "" (IMP-022).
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

local function isExample(name, realm)
  local realms = EXAMPLE[name]
  return realms ~= nil and realms[realm] == true
end

local function bare(realm)
  return fold((realm:gsub("[%s%-%.]", "")))
end

-- On Forever a realm in the surname's place is no surname (IMP-025).
local function surnameOf(realm)
  local own = Client.PlayerRealm()
  if bare(realm) == "forever" or (own ~= nil and bare(realm) == bare(own)) then return "" end
  return realm
end

-- The label of reason id in the profile's reasons; "" for the built-in one, a missing one or
-- one without a readable string label.
local function labelOf(reasons, id)
  if not reasons or id == nil or id == NONE then return "" end
  local r = tableOf(rawget(reasons, id))
  local label = r and rawget(r, "reason")
  if Guard.CanRead(label) and type(label) == "string" then return label end
  return ""
end

-- The entry's row; nil when it is invalid, false for the example (dropped, not counted).
local function rowOf(entry, reasons, surnames)
  if not entry then return nil end
  local name = rawget(entry, "name")
  if not Guard.CanRead(name) or type(name) ~= "string" then return nil end
  local realm, description = textOf(rawget(entry, "realm")), textOf(rawget(entry, "description"))
  local reason = rawget(entry, "reason")
  if not realm or not description or not Guard.CanRead(reason) then return nil end
  if #realm > Import.LONGEST_RAW then return nil end -- Plan would refuse it; never bare() it
  description = description:sub(1, Import.COMMENT_RAW) -- before trim(); Plan cuts the comment
  if reason ~= nil and type(reason) ~= "number" then return nil end
  if isExample(name, realm) then return false end
  if surnames then realm = surnameOf(realm) end
  return { name = name, second = realm, status = "neutral", comment = joined(labelOf(reasons, reason), description) }
end

local function read(client)
  local rows, invalid = {}, 0
  local surnames = type(client) == "table" and client.surnames == true
  local db = tableOf(rawget(_G, "PersonalPlayerNotesDB"))
  local profiles = db and tableOf(rawget(db, "profiles"))
  if profiles then
    local names, left, unreadable = keysOf(profiles, Import.MAX_READS)
    invalid = unreadable
    for _, p in ipairs(names) do
      local profile = tableOf(rawget(profiles, p))
      local players = profile and tableOf(rawget(profile, "listedPlayers"))
      if players then
        local reasons = tableOf(rawget(profile, "reasons"))
        local ids
        ids, left, unreadable = keysOf(players, left)
        invalid = invalid + unreadable
        for _, i in ipairs(ids) do
          local row = rowOf(tableOf(rawget(players, i)), reasons, surnames)
          if row then
            rows[#rows + 1] = row
          elseif row == nil then
            invalid = invalid + 1
          end
        end
      end
    end
  end
  return rows, { shared = 0, ignored = 0, invalid = invalid }
end

Import.Register({ id = "personalplayernotes", folder = "PersonalPlayerNotes", label = "Personal Player Notes",
  clients = { forever = true, retail = true }, Read = read })
