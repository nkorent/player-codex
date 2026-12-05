-- Global Ignore List's SavedVariables, rebuilt from facts (none of its code): the shapes
-- Global Ignore List 12.1.7.7 (IceyPop; TOC 16001, 110207, 120000, 120105, 120107) writes,
-- read in the CurseForge download of that version (research-importers/dl_gil/x/GlobalIgnoreList).
--   gil.db()                 a GlobalIgnoreDB as the addon leaves it after loading
--                            (GlobalIgnoreList.lua:940-1060): the seven parallel lists and
--                            playerNotes empty, revision 2
--   gil.ignore(db, name[, note[, kind]])  AddToList (GlobalIgnoreList.lua:139-150): one
--                            index more in ignoreList, factionList, dateList, notes (note or
--                            ""), expList, typeList (kind or "player") and syncInfo
--   gil.note(db, name, note, kos)  AddNote (GIL_Notes.lua:177-197): { name, note,
--                            kos = (kos == true), faction = "Unknown", date }, then sorted by
--                            the lower-cased name (SortNotes, :124-132)
--   Names in each client's form: Forever "First Surname-Forever(US)" (GetUnitFullName and
--   addServer, GIL_Globals.lua:409-447; the server "Forever(<region>)", :529-538); Retail
--   "Name-Realm", the realm as Proper spells GetRealmName() with spaces dropped and lower
--   case after the first letter (GIL_Globals.lua:112-152, 540): "Thrall-Argentdawn"
local gil = {}

function gil.db()
  return { ignoreList = {}, factionList = {}, dateList = {}, notes = {}, expList = {}, typeList = {},
    syncInfo = {}, playerNotes = {}, delList = {}, revision = 2, defexpire = 0, kosEnabled = true }
end

function gil.ignore(db, name, note, kind)
  local i = #db.ignoreList + 1
  db.ignoreList[i], db.factionList[i], db.dateList[i] = name, "Horde", "04 Dec 2026"
  db.notes[i], db.expList[i], db.typeList[i], db.syncInfo[i] = note or "", 0, kind or "player", {}
  return db
end

function gil.note(db, name, note, kos)
  local list = db.playerNotes
  list[#list + 1] = { name = name, note = note, kos = (kos == true), faction = "Unknown", date = "04 Dec 2026" }
  table.sort(list, function(a, b) return a.name:lower() < b.name:lower() end)
  return db
end

return gil
