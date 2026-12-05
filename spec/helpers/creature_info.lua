-- The C_CreatureInfo fake the list fakes share (spec/helpers/communities.lua for the guild list,
-- spec/helpers/recent_allies.lua for Recent Allies), so whichever installs it first, every spec
-- gets the same behaviour. Facts (CreatureInfoDocumentation.lua, Forever and live):
--   GetClassInfo(classID) (:11-24) and GetRaceInfo(raceID) (:104-117): SecretArguments =
--     "AllowedWhenUntainted", so a secret raises in our (tainted) code; the argument is { Type =
--     "number", Nilable = false } (:17, :110), so a missing one or one of another type raises too.
--     (Whether the client also coerces a numeric string is not in the documentation; the fake takes
--     the documented type strictly, so a caller that does not vet its argument fails loudly.)
--   ClassInfo (:127-134): className, classFile, classID; nil for an unknown id. RaceInfo: raceName,
--     raceID here (the other fields are not read).
--   Class and race ids are the client's: classID 1 Warrior ... 13 Evoker, raceID 1 Human ... 8 Troll.
-- API: creature.install(env) (once per env: an existing C_CreatureInfo is left as it is),
-- creature.CLASSES / CLASS_FILES / RACES (id -> name, file).
local addon = require("spec.helpers.addon")
local secret = require("spec.helpers.secret")

local M = {
  CLASSES = { "Warrior", "Paladin", "Hunter", "Rogue", "Priest", "Death Knight", "Shaman", "Mage",
    "Warlock", "Monk", "Druid", "Demon Hunter", "Evoker" },
  CLASS_FILES = { "WARRIOR", "PALADIN", "HUNTER", "ROGUE", "PRIEST", "DEATHKNIGHT", "SHAMAN", "MAGE", "WARLOCK",
    "MONK", "DRUID", "DEMONHUNTER", "EVOKER" },
  RACES = { "Human", "Orc", "Dwarf", "Night Elf", "Undead", "Tauren", "Gnome", "Troll" },
}

local function untainted(v)
  if secret.is(v) then error("C_CreatureInfo: secret argument", 3) end
  if type(v) ~= "number" then error("C_CreatureInfo: number expected, got " .. type(v), 3) end
end

function M.install(env)
  if env.C_CreatureInfo ~= nil then return end
  addon.assign(env, "C_CreatureInfo", {
    GetClassInfo = function(id)
        untainted(id)
        if M.CLASSES[id] == nil then return nil end
        return { className = M.CLASSES[id], classFile = M.CLASS_FILES[id], classID = id }
    end,
    GetRaceInfo = function(id)
        untainted(id)
        if M.RACES[id] == nil then return nil end
        return { raceName = M.RACES[id], raceID = id }
    end,
  })
end

return M
