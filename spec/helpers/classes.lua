-- The client's class tables, as fakes for the specs that inject them (Format.Init; later
-- Init wires the real globals).
--   classes.FILES                  the nine classFile tokens DESIGN.md records (class-warrior
--     ... class-druid); the client's table holds more (ClassColors.lua lists 15 tokens)
--   classes.raidClassColors()      a fresh RAID_CLASS_COLORS. Blizzard_SharedXML/
--     ClassColors.lua:1-30 (Forever 1.60.1.71139, live 12.1.5.70961) fills it with
--     C_ClassColor.GetClassColor(className) for a list of class tokens, each a ColorMixin
--     (Blizzard_SharedXMLBase/Color.lua: r, g, b, and a = a or 1 from SetRGBA at :43-48,
--     GetRGB at :21-23), then sets colorStr = color:GenerateHexColor() ("ff" .. rrggbb).
--     The colours are C-side; these are Forever's values as DESIGN.md records them
--     (class-warrior ... class-druid, checked by spec/harness/classes_spec.lua). Retail's
--     extra classes are not modelled.
--   classes.localizedNames()       a fresh LOCALIZED_CLASS_NAMES_MALE for enUS
--     (Blizzard_FrameXMLBase/Constants.lua:37 on Forever, LocalizedClassList(false), C-side)
local M = {}

local HEX = {
  WARRIOR = "c69b6d", PALADIN = "f48cba", HUNTER = "aad372", ROGUE = "fff468", PRIEST = "ffffff",
  SHAMAN = "0070dd", MAGE = "3fc7eb", WARLOCK = "8788ee", DRUID = "ff7c0a",
}
local NAMES = {
  WARRIOR = "Warrior", PALADIN = "Paladin", HUNTER = "Hunter", ROGUE = "Rogue", PRIEST = "Priest",
  SHAMAN = "Shaman", MAGE = "Mage", WARLOCK = "Warlock", DRUID = "Druid",
}

M.FILES = { "WARRIOR", "PALADIN", "HUNTER", "ROGUE", "PRIEST", "SHAMAN", "MAGE", "WARLOCK", "DRUID" }

local function getRGB(self) return self.r, self.g, self.b end

function M.raidClassColors()
  local t = {}
  for file, hex in pairs(HEX) do
    t[file] = {
      r = tonumber(hex:sub(1, 2), 16) / 255, g = tonumber(hex:sub(3, 4), 16) / 255,
      b = tonumber(hex:sub(5, 6), 16) / 255, a = 1, colorStr = "ff" .. hex, GetRGB = getRGB,
    }
  end
  return t
end

function M.localizedNames()
  local t = {}
  for file, name in pairs(NAMES) do t[file] = name end
  return t
end

return M
