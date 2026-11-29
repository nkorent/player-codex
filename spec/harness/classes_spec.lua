-- spec/helpers/classes.lua: the RAID_CLASS_COLORS and LOCALIZED_CLASS_NAMES_MALE fakes.
-- The colours are C-side (C_ClassColor.GetClassColor), so the fake holds Forever's values
-- as DESIGN.md records them; this spec checks it against DESIGN.md, not against itself.
local classes = require("spec.helpers.classes")
local design = require("spec.helpers.design")

local function byte(x) return math.floor(x * 255 + 0.5) end

describe("class fakes", function()
  it("raidClassColors has exactly the nine classes", function()
    local keys, want = {}, {}
    for k in pairs(classes.raidClassColors()) do keys[#keys + 1] = k end
    for _, k in ipairs(classes.FILES) do want[#want + 1] = k end
    table.sort(keys)
    table.sort(want)
    assert.same(want, keys)
    assert.equals(9, #keys)
  end)

  for _, file in ipairs(classes.FILES) do
    it(file .. " has DESIGN.md's colour and ColorMixin's shape", function()
      local c = classes.raidClassColors()[file]
      local hex = design.color("class-" .. file:lower())
      assert.same({ design.bytes(hex) }, { byte(c.r), byte(c.g), byte(c.b) })
      -- Blizzard_SharedXMLBase/Color.lua: SetRGBA sets a = a or 1; ClassColors.lua sets
      -- colorStr = GenerateHexColor(), "ff" .. rrggbb
      assert.equals(1, c.a)
      assert.equals("ff" .. hex, c.colorStr)
      assert.same({ c.r, c.g, c.b }, { c:GetRGB() })
    end)
  end

  it("returns a fresh table on each call", function()
    local t1 = classes.raidClassColors()
    t1.WARRIOR = { r = 0, g = 0, b = 0 }
    t1.MAGE.r = 0
    local t2 = classes.raidClassColors()
    assert.equals(design.bytes(design.color("class-warrior")), byte(t2.WARRIOR.r))
    assert.equals(design.bytes(design.color("class-mage")), byte(t2.MAGE.r))
  end)

  it("localizedNames gives the enUS names", function()
    assert.same({
      WARRIOR = "Warrior", PALADIN = "Paladin", HUNTER = "Hunter", ROGUE = "Rogue", PRIEST = "Priest",
      SHAMAN = "Shaman", MAGE = "Mage", WARLOCK = "Warlock", DRUID = "Druid",
    }, classes.localizedNames())
    local t = classes.localizedNames()
    t.WARRIOR = "x"
    assert.equals("Warrior", classes.localizedNames().WARRIOR)
  end)
end)
