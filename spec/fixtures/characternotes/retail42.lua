-- The PRD's IMP acceptance scenario on Retail: 42 valid, distinct entries in retail.lua's
-- shape (realm-less names, cross-realm names, ratings with and without notes); import_spec
-- gives the codex 3 of them first.
local KAZZAK = { "Aerin", "Baine", "Cairne", "Drakk", "Elun", "Faol", "Gorn", "Halduron", "Illidan", "Jarod",
  "Kael", "Lorthemar", "Magni", "Nazgrel", "Orgrim", "Pyralis", "Quell", "Rokhan", "Saurfang", "Tirion",
  "Uldar", "Velen", "Wrathion", "Xalatath", "Yrel", "Zuljin" }
local DRAENOR = { "Akama-Draenor", "Broll-Draenor", "Chen-Draenor", "Durotan-Draenor", "Eitrigg-Draenor",
  "Fandral-Draenor", "Genn-Draenor", "Hamuul-Draenor" }
local RATING_ONLY = { "Ishanah", "Jorach", "Kurdran", "Liadrin" }
local ARGENT_DAWN = { "Muradin", "Nobundo", "Oshu", "Parqual" }

local function bucket(names, ratingsToo)
  local b = { removedSpacesFromRealm = true, notes = {}, ratings = {} }
  for i, name in ipairs(names) do
    b.notes[name] = "Note on " .. name .. "."
    if ratingsToo then b.ratings[name] = (i % 3) - 1 end
  end
  return b
end

local kazzak = bucket(KAZZAK, true)
for _, name in ipairs(DRAENOR) do kazzak.notes[name] = "Cross-realm, met in a dungeon." end
for i, name in ipairs(RATING_ONLY) do kazzak.ratings[name] = (i % 3) - 1 end

return {
  profileKeys = { ["Nino - Kazzak"] = "Default" },
  profiles = { Default = {} },
  realm = { Kazzak = kazzak, ["Argent Dawn"] = bucket(ARGENT_DAWN, false) }, -- 26 + 8 + 4 + 4 = 42
}
