-- WindowPosition (UI/WindowPosition.lua; PRD-NOTE-REQ-014, ui-layer.md): the saved position of
-- the note window and the list window, one validated read and one write. The windows' own specs
-- (NP in note_window_spec, PO in list_window_spec) drive it through a real drag; these are the
-- helper's own contract, with a key neither window uses.
local ui = require("spec.helpers.ui")

local FILES = ui.filesBefore("Core/Init.lua")
for _, f in ipairs({ "Core/Init.lua", "UI/WindowPosition.lua" }) do FILES[#FILES + 1] = f end

describe("WindowPosition", function()
  local ns, env, fake, WP

  local function boot(windows)
    ns, env, fake = ui.load({ files = FILES,
      db = { version = 1, client = "forever", notes = {}, settings = { windows = windows or {} } } })
    WP = ns.WindowPosition
  end
  local function newFrame() return env.CreateFrame("Frame", nil, env.UIParent) end

  before_each(function() boot() end)

  it("WP1 anchors at the fallback, replacing what the frame had, when nothing is saved", function()
    local f = newFrame()
    f:SetPoint("TOPLEFT", 5, 5)
    f:SetPoint("BOTTOMRIGHT", 1, 1)
    WP.Restore(f, "Other", "RIGHT", env.UIParent, "CENTER", -180, 0)
    assert.same({ { "RIGHT", env.UIParent, "CENTER", -180, 0 } }, f.points)
  end)

  it("WP2 anchors at the position saved under its own key, to UIParent", function()
    boot({ Other = { point = "TOPLEFT", relativePoint = "BOTTOMRIGHT", x = 12, y = -34 },
      Else = { point = "CENTER", relativePoint = "CENTER", x = 1, y = 2 } })
    local f = newFrame()
    WP.Restore(f, "Other", "CENTER")
    assert.same({ { "TOPLEFT", env.UIParent, "BOTTOMRIGHT", 12, -34 } }, f.points)
  end)

  local BAD = {
    { "a number", 42 },
    { "a point that is no anchor", { point = "MIDDLE", relativePoint = "CENTER", x = 1, y = 1 } },
    { "a relative point that is no anchor", { point = "CENTER", relativePoint = "MIDDLE", x = 1, y = 1 } },
    { "a missing point", { relativePoint = "CENTER", x = 1, y = 1 } },
    { "a missing relative point", { point = "CENTER", x = 1, y = 1 } },
    { "a text x", { point = "CENTER", relativePoint = "CENTER", x = "1", y = 1 } },
    { "a missing y", { point = "CENTER", relativePoint = "CENTER", x = 1 } },
    { "an infinite x", { point = "CENTER", relativePoint = "CENTER", x = math.huge, y = 1 } },
    { "a negative infinite x", { point = "CENTER", relativePoint = "CENTER", x = -math.huge, y = 1 } },
    { "an infinite y", { point = "CENTER", relativePoint = "CENTER", x = 1, y = math.huge } },
    { "a negative infinite y", { point = "CENTER", relativePoint = "CENTER", x = 1, y = -math.huge } },
    { "a NaN x", { point = "CENTER", relativePoint = "CENTER", x = 0 / 0, y = 1 } },
  }
  for _, case in ipairs(BAD) do
    it("WP3 falls back for a saved position with " .. case[1], function()
      boot({ Other = case[2] })
      local f = newFrame()
      WP.Restore(f, "Other", "BOTTOM", 3, 4)
      assert.same({ { "BOTTOM", env.UIParent, "BOTTOM", 3, 4 } }, f.points)
    end)
  end

  it("WP4 saves the first anchor under the key and leaves the other windows' alone", function()
    boot({ Else = { point = "CENTER", relativePoint = "CENTER", x = 1, y = 2 } })
    local f = newFrame()
    f:SetPoint("TOPLEFT", env.UIParent, "BOTTOMLEFT", 7, -8)
    f:SetPoint("BOTTOMRIGHT", env.UIParent, "TOPRIGHT", 1, 1)
    WP.Save(f, "Other")
    local w = ns.Store.Setting("windows")
    assert.same({ point = "TOPLEFT", relativePoint = "BOTTOMLEFT", x = 7, y = -8 }, w.Other)
    assert.same({ point = "CENTER", relativePoint = "CENTER", x = 1, y = 2 }, w.Else)
    f:ClearAllPoints()
    f:SetPoint("TOP", env.UIParent, "TOP", 0, -50)
    WP.Save(f, "Other")
    assert.same({ point = "TOP", relativePoint = "TOP", x = 0, y = -50 }, ns.Store.Setting("windows").Other)
  end)

  it("WP5 a saved position restores as saved, round trip", function()
    local f = newFrame()
    f:SetPoint("LEFT", env.UIParent, "TOPLEFT", 40.5, -60.25)
    WP.Save(f, "Other")
    local g = newFrame()
    WP.Restore(g, "Other", "CENTER")
    assert.same({ { "LEFT", env.UIParent, "TOPLEFT", 40.5, -60.25 } }, g.points)
  end)

  it("WP6 saves nothing and raises nothing without a windows setting", function()
    boot()
    ns.Store.Setting = function() return nil end
    local f = newFrame()
    f:SetPoint("CENTER")
    assert.has_no.errors(function() WP.Save(f, "Other") end)
    assert.has_no.errors(function() WP.Restore(f, "Other", "TOP") end)
    assert.same({ { "TOP", env.UIParent, "TOP", 0, 0 } }, f.points)
  end)
end)
