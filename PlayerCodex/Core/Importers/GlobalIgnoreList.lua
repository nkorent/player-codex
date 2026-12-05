local _, ns = ...

-- Global Ignore List as an Import source (DR-017; PRD IMP-020/024/025), both clients. Its
-- account-wide SavedVariables, GlobalIgnoreDB:
--   .playerNotes = { { name, note, kos, faction, date }, ... }, sorted by name; kos true
--     marks kill on sight (GIL_Notes.lua:8, 124-132, 177-197)
--   .ignoreList[i], .notes[i], .typeList[i]: parallel lists, one index per ignored entry
--     (GlobalIgnoreList.lua:139-150, 172-185); notes[i] is "" without a note; typeList is
--     "player", "npc" or "server", and a missing one counts as "player" (GIL_Share.lua:552,
--     GlobalIgnoreList.lua:1031-1037)
--   A name is "<name>-<server>": on Forever "First Surname-Forever(US)", the server Global
--     Ignore List's own region name (GIL_Globals.lua:409-447, 529-538); on Retail
--     "Name-Realm", the realm respelled (GIL_Globals.lua:112-152, 540)
-- Read(client) -> rows, counts (Import's contract): the player notes first, kill on sight
-- negative, else neutral, the note the comment; then each ignored player (type "player" or
-- none) with a note, negative, the note the comment; one without a note is counted ignored
-- (IMP-024); any other type is no player and gives nothing. On Forever the server is dropped
-- and the part after the name's first space is the second part (Plan keys "First Surname", or
-- "Name-Realm" without regional names; partsOf); on Retail the name keeps its realm (Names
-- matches it whatever its case or spaces, and gives a realm-less name the player's own). A value that decides
-- what an entry is (its name, kos, type, an ignored player's note) must be readable, else
-- the entry is invalid; a player note's text that is no readable string gives no comment.
-- Each list is read to its first nil; their entries count against Import.MAX_READS (read per
-- call); every value passes Guard.CanRead and a type check first, through rawget only;
-- nothing is written.
local Guard, Import = ns.Guard, ns.Import

local function tableOf(v)
  if Guard.CanRead(v) and type(v) == "table" then return v end
  return nil
end

local function stringOf(v)
  if Guard.CanRead(v) and type(v) == "string" then return v end
  return nil
end

-- The row's name and second part. Retail: the name as written (Names reads its realm). Forever:
-- the server after the first hyphen is Global Ignore List's own region name, written in place of
-- any realm (GIL_Globals.lua:425-449), so it is dropped; what UnitName gave after the name follows a
-- space (the surname, or the realm without regional names) and becomes the second part, which
-- Names reads in the client's form (client.surnames) as for every source.
local function partsOf(name, forever)
  if not forever then return name end
  name = name:match("^[^%-]*")
  local first, second = name:match("^%s*(%S+)%s+(%S.*)$")
  if first then return first, second end
  return name
end

local function row(name, forever, status, comment)
  local first, second = partsOf(name, forever)
  return { name = first, second = second, status = status, comment = comment }
end

-- fn(i, v) for list[1], list[2], ... to the first nil, at most left of them (rawget only: no
-- metamethod runs, and a table that holds itself ends); v may be unreadable. Returns the
-- reads left.
local function each(list, left, fn)
  if not list then return left end
  for i = 1, left do
    local v = rawget(list, i)
    if Guard.CanRead(v) and v == nil then return left - i + 1 end
    fn(i, v)
  end
  return 0
end

-- A player note: kill on sight negative, else neutral.
local function noteRow(v, forever, rows, counts)
  local entry = tableOf(v)
  local name = entry and stringOf(rawget(entry, "name"))
  local kos = entry and rawget(entry, "kos")
  if name == nil or not Guard.CanRead(kos) then
    counts.invalid = counts.invalid + 1
    return
  end
  rows[#rows + 1] = row(name, forever, kos and "negative" or "neutral", stringOf(rawget(entry, "note")))
end

-- An ignore list entry: a player with a note negative; without one counted ignored.
local function ignoredRow(v, note, kind, forever, rows, counts)
  if not Guard.CanRead(kind) then
    counts.invalid = counts.invalid + 1
  elseif kind == nil or kind == "player" then
    local name = stringOf(v)
    if name == nil or not Guard.CanRead(note) then
      counts.invalid = counts.invalid + 1
    elseif type(note) == "string" and note:find("%S") then
      rows[#rows + 1] = row(name, forever, "negative", note)
    else
      counts.ignored = counts.ignored + 1
    end
  end
end

local function read(client)
  local rows, counts = {}, { shared = 0, ignored = 0, invalid = 0 }
  local db = tableOf(rawget(_G, "GlobalIgnoreDB"))
  if not db then return rows, counts end
  local forever = type(client) == "table" and client.id == "forever"
  local left = each(tableOf(rawget(db, "playerNotes")), Import.MAX_READS, function(_, entry)
    noteRow(entry, forever, rows, counts)
  end)
  local notes, types = tableOf(rawget(db, "notes")), tableOf(rawget(db, "typeList"))
  each(tableOf(rawget(db, "ignoreList")), left, function(i, name)
    ignoredRow(name, notes and rawget(notes, i), types and rawget(types, i), forever, rows, counts)
  end)
  return rows, counts
end

Import.Register({ id = "globalignorelist", folder = "GlobalIgnoreList", label = "Global Ignore List",
  clients = { forever = true, retail = true }, Read = read })
