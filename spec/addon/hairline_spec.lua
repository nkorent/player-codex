-- Hairlines (UI/Hairline.lua, TASK-030; DESIGN.md Checked-Plate: the outline is one physical
-- pixel): the plate and strip edges of the note window and the list window, one physical pixel
-- wide at every UI scale and display, so no side of a plate vanishes. A tester's note window drew
-- 340 units in about 325 pixels (0.956 pixels per unit, 1080 x 0.68) and lost the selected
-- plate's left edge: a 1-unit texture whose two sides snap to the same pixel draws nothing.
-- Pixels are counted with spec/helpers/pixels.lua (Round(right * ppu) - Round(left * ppu)).
local pixels = require("spec.helpers.pixels")
local secret = require("spec.helpers.secret")
local ui = require("spec.helpers.ui")

local FILES = ui.filesBefore("Core/Init.lua")
for _, f in ipairs({ "Core/Init.lua", "UI/Hairline.lua" }) do FILES[#FILES + 1] = f end

local HEIGHTS = { 720, 1080, 1440, 2160 }

-- One physical pixel in units at a physical height and an effective scale.
local function onePixel(height, scale) return 768 / height / scale end

describe("Hairline", function()
  local ns, env, fake, H

  local function boot(opts)
    opts = opts or {}
    opts.files = opts.files or FILES
    ns, env, fake = ui.load(opts)
    H = ns.Hairline
  end
  local function texture(parent)
    local t = (parent or env.UIParent):CreateTexture(nil, "BORDER")
    t:SetSize(5, 5)
    t:SetPoint("CENTER")
    return t
  end
  -- A shown 88 x 56 window at x, y (UIParent units) with one outlined plate inside.
  local function window(x, y)
    local w = env.CreateFrame("Frame", nil, env.UIParent)
    w:SetSize(200, 100)
    w:SetPoint("BOTTOMLEFT", x or 100, y or 100)
    local plate = env.CreateFrame("Button", nil, w)
    plate:SetSize(88, 56)
    plate:SetPoint("TOPLEFT", 24, -20)
    return w, plate
  end

  before_each(function() boot() end)

  describe("Size: one physical pixel in the region's units", function()
    it("HL1 is 768 / the physical height / the effective scale (PixelUtil.GetNearestPixelSize(0, scale, 1))", function()
      local t = texture()
      assert.equals(1, H.Size(t))
      for _, h in ipairs(HEIGHTS) do
        fake.setDisplay(h * 16 / 9, h)
        for _, s in ipairs({ 0.64, 0.68, 0.71, 1, 1.15 }) do
          fake.setUIScale(s)
          assert.near(onePixel(h, s), H.Size(t), 1e-12)
        end
      end
    end)

    it("HL2 stays one pixel where 1 unit rounds to two or three (GetNearestPixelSize(1, ...) would not)", function()
      local t = texture()
      fake.setDisplay(3840, 2160)
      fake.setUIScale(1.15) -- 3.23 pixels a unit
      assert.near(onePixel(2160, 1.15), H.Size(t), 1e-12)
      assert.near(3 * onePixel(2160, 1.15), env.PixelUtil.GetNearestPixelSize(1, 1.15, 1), 1e-12)
    end)

    it("HL3 reads the region's own effective scale: a frame's scale in the chain counts", function()
      fake.setDisplay(1920, 1080)
      fake.setUIScale(0.8)
      local f = env.CreateFrame("Frame", nil, env.UIParent)
      f:SetScale(0.5)
      assert.near(onePixel(1080, 0.4), H.Size(texture(f)), 1e-12)
    end)
  end)

  describe("Size falls back to 1 unit, and nothing errors", function()
    -- Size(region) after setup(t), with the Guard ring empty and no error reported.
    local function fallback(setup)
      local t = texture()
      fake.setDisplay(1920, 1080)
      fake.setUIScale(0.68)
      setup(t)
      local ok, size = pcall(H.Size, t)
      assert(ok, tostring(size))
      assert.equals(1, size)
      assert.same({}, ns.Guard.Errors())
      assert.same({}, env.errors)
    end

    it("HL4 without PixelUtil", function()
      boot({ without = { "PixelUtil" } })
      fallback(function() end)
    end)

    it("HL5 with a PixelUtil that is no table, or has no GetNearestPixelSize function", function()
      boot({ globals = { PixelUtil = 5 } })
      fallback(function() end)
      boot({ globals = { PixelUtil = "PixelUtil" } })
      fallback(function() end)
      boot({ globals = { PixelUtil = {} } })
      fallback(function() end)
      boot({ globals = { PixelUtil = { GetNearestPixelSize = 1 } } })
      fallback(function() end)
    end)

    it("HL6 with an unreadable effective scale, vetted before any use", function()
      local s = secret.new("number")
      fallback(function(t) t.GetEffectiveScale = function() return s end end)
      assert.is_true(fake.secretCalls.vetted(s))
    end)

    it("HL7 with an effective scale that is no finite positive number", function()
      for _, bad in ipairs({ "1", 0, -0.7, math.huge, -math.huge, 0 / 0, true }) do
        fallback(function(t) t.GetEffectiveScale = function() return bad end end)
      end
      fallback(function(t) t.GetEffectiveScale = function() end end)
    end)

    it("HL8 when PixelUtil raises, whatever it throws", function()
      -- level 0: the value is thrown as it is (a number would otherwise gain a position)
      for _, thrown in ipairs({ "no screen", 2, true, {}, false }) do
        fallback(function() env.GetPhysicalScreenSize = function() error(thrown, 0) end end)
      end
    end)

    it("HL9 when PixelUtil returns an unreadable size, or one that is no finite positive number", function()
      local s = secret.new("number")
      fallback(function() env.PixelUtil.GetNearestPixelSize = function() return s end end)
      assert.is_true(fake.secretCalls.vetted(s))
      for _, bad in ipairs({ 0, -1, math.huge, 0 / 0, "1" }) do
        fallback(function() env.PixelUtil.GetNearestPixelSize = function() return bad end end)
      end
      -- a zero physical height: the factor is infinite
      fallback(function() env.GetPhysicalScreenSize = function() return 0, 0 end end)
    end)

    it("HL10 asks PixelUtil for 0 units at the region's scale with a minimum of one pixel", function()
      local t = texture()
      fake.setDisplay(1920, 1080)
      fake.setUIScale(0.68)
      local spy = ui.spy(env.PixelUtil, "GetNearestPixelSize")
      H.Size(t)
      assert.equals(1, spy.n)
      assert.same({ n = 3, 0, t:GetEffectiveScale(), 1 }, spy.calls[1])
    end)
  end)

  describe("Outline", function()
    it("HO1 draws four BORDER edges along the parent's sides, in the colour given: top, bottom, left, right", function()
      local w, plate = window()
      local edges = H.Outline(w, plate, 1, 0.82, 0, 0.55)
      assert.equals(4, #edges)
      local SIDES = { { "TOPLEFT", "TOPRIGHT" }, { "BOTTOMLEFT", "BOTTOMRIGHT" }, { "TOPLEFT", "BOTTOMLEFT" },
        { "TOPRIGHT", "BOTTOMRIGHT" } }
      for i, e in ipairs(edges) do
        assert.equals("Texture", e:GetObjectType())
        assert.is_true(rawequal(plate, e:GetParent()))
        assert.equals("BORDER", e.layer)
        assert.same({ 1, 0.82, 0, 0.55 }, e.color)
        assert.same({ { SIDES[i][1], plate, SIDES[i][1], 0, 0 }, { SIDES[i][2], plate, SIDES[i][2], 0, 0 } }, e.points)
      end
    end)

    it("HO2 sizes each edge to one pixel at once: the top and bottom in height, the sides in width", function()
      fake.setDisplay(1920, 1080)
      fake.setUIScale(0.68)
      local w, plate = window()
      local e = H.Outline(w, plate, 1, 1, 1, 1)
      local px = onePixel(1080, 0.68)
      assert.near(px, e[1].height, 1e-12)
      assert.near(px, e[2].height, 1e-12)
      assert.near(px, e[3].width, 1e-12)
      assert.near(px, e[4].width, 1e-12)
      for i = 1, 4 do
        local wide, high = pixels.drawn(fake, e[i])
        assert.equals(1, i <= 2 and high or wide)
      end
      assert.is_nil(e[1].width)
      assert.is_nil(e[3].height)
    end)

    it("HO3 makes one event frame for every outline and window, and none before the first outline", function()
      local before = #fake.widgets
      local w1, p1 = window()
      local w2, p2 = window()
      local made = #fake.widgets
      assert.equals(before + 4, made)
      H.Outline(w1, p1, 1, 1, 1, 1)
      H.Outline(w1, w1, 1, 1, 1, 1)
      H.Outline(w2, p2, 1, 1, 1, 1)
      local frames = fake.findAll(function(f)
        return f.kind == "Frame" and f:IsEventRegistered("UI_SCALE_CHANGED")
      end)
      assert.equals(1, #frames)
      assert.is_true(frames[1]:IsEventRegistered("DISPLAY_SIZE_CHANGED"))
    end)
  end)

  describe("the window's own OnShow", function()
    it("HO4 is kept: the outline hooks OnShow, it never replaces the window's script", function()
      local w, plate = window()
      local shows = 0
      w:SetScript("OnShow", ns.Guard.Safe(function() shows = shows + 1 end))
      local edges = H.Outline(w, plate, 1, 1, 1, 1)
      w:Hide()
      fake.setDisplay(1920, 1080)
      w:Show()
      assert.equals(1, shows)
      assert.near(onePixel(1080, 1), edges[1].height, 1e-12)
    end)
  end)

  describe("re-sizing", function()
    local w, plate, edges
    -- Every edge draws exactly one pixel across its thin side, at window positions x, y.
    local function onePixelEach(positions)
      for _, p in ipairs(positions or { { 100, 100 } }) do
        w:ClearAllPoints()
        w:SetPoint("BOTTOMLEFT", p[1], p[2])
        for i, e in ipairs(edges) do
          local wide, high = pixels.drawn(fake, e)
          local thin = i <= 2 and high or wide
          assert.equals(1, thin, ("edge %d at %s, %s"):format(i, p[1], p[2]))
        end
      end
    end
    local POSITIONS = { { 100, 100 }, { 100.4, 99.7 }, { 333.33, 250.5 }, { 12.75, 600.25 }, { 2.5, 2.5 } }

    before_each(function()
      w, plate = window()
      edges = H.Outline(w, plate, 1, 1, 1, 1)
    end)

    it("HR1 on UI_SCALE_CHANGED while the window is shown", function()
      fake.setDisplay(1920, 1080)
      fake.setUIScale(0.68)
      assert.near(onePixel(1080, 0.68), edges[3].width, 1e-12)
      onePixelEach(POSITIONS)
      fake.setUIScale(1.15)
      assert.near(onePixel(1080, 1.15), edges[1].height, 1e-12)
      onePixelEach(POSITIONS)
    end)

    it("HR2 on DISPLAY_SIZE_CHANGED while the window is shown", function()
      fake.setUIScale(0.71)
      fake.setDisplay(3840, 2160)
      assert.near(onePixel(2160, 0.71), edges[4].width, 1e-12)
      onePixelEach(POSITIONS)
      fake.setDisplay(1280, 720)
      assert.near(onePixel(720, 0.71), edges[2].height, 1e-12)
      onePixelEach(POSITIONS)
    end)

    it("HR3 a hidden window does no work on either event", function()
      w:Hide()
      local spies = {}
      for i, e in ipairs(edges) do spies[i] = { ui.spy(e, "SetWidth"), ui.spy(e, "SetHeight") } end
      fake.setUIScale(0.68)
      fake.setDisplay(1920, 1080)
      for i = 1, 4 do
        assert.equals(0, spies[i][1].n)
        assert.equals(0, spies[i][2].n)
      end
      assert.equals(1, edges[1].height)
    end)

    it("HR4 when the window shows: a scale or display changed while it was hidden", function()
      w:Hide()
      fake.setDisplay(1920, 1080)
      fake.setUIScale(0.68)
      assert.equals(1, edges[3].width) -- not yet
      w:Show()
      assert.near(onePixel(1080, 0.68), edges[3].width, 1e-12)
      onePixelEach(POSITIONS)
    end)

    it("HR5 re-sizes every window's edges that is shown, and only those", function()
      local w2, p2 = window(400, 300)
      local e2 = H.Outline(w2, p2, 1, 1, 1, 1)
      w2:Hide()
      fake.setDisplay(1920, 1080)
      assert.near(onePixel(1080, 1), edges[1].height, 1e-12)
      assert.equals(1, e2[1].height)
      w2:Show()
      assert.near(onePixel(1080, 1), e2[1].height, 1e-12)
    end)

    it("HR8 re-sizes every shown window on one event, not just the first (the note and list windows open together)", function()
      local w2, p2 = window(400, 300)
      local e2 = H.Outline(w2, p2, 1, 1, 1, 1)
      local w3, p3 = window(300, 200)
      local e3 = H.Outline(w3, p3, 1, 1, 1, 1)
      fake.setDisplay(1280, 720)
      local want = onePixel(720, 1)
      for _, set in ipairs({ edges, e2, e3 }) do
        assert.near(want, set[1].height, 1e-12)
        assert.near(want, set[3].width, 1e-12)
      end
      fake.setUIScale(0.68)
      want = onePixel(720, 0.68)
      for _, set in ipairs({ edges, e2, e3 }) do
        assert.near(want, set[2].height, 1e-12)
        assert.near(want, set[4].width, 1e-12)
      end
    end)

    it("HR7 re-sizes a shown window while the whole UI is hidden (Alt-Z): right when the UI comes back", function()
      env.UIParent:Hide()
      fake.setDisplay(1920, 1080)
      fake.setUIScale(0.68)
      assert.near(onePixel(1080, 0.68), edges[3].width, 1e-12)
      env.UIParent:Show()
      onePixelEach(POSITIONS)
    end)

    it("HR6 each handler is a Guard.Safe wrapper: a failure is caught and recorded, nothing escapes", function()
      local contained = require("spec.helpers.contained")
      local opts = { ns = ns, env = env, fail = { { edges[1], "SetHeight" } } }
      contained.assert_contained(function() fake.setUIScale(0.9) end, opts)
      contained.assert_contained(function() fake.setDisplay(1920, 1080) end, opts)
      w:Hide()
      contained.assert_contained(function() w:Show() end, opts)
    end)
  end)
end)

-- The windows' own edges: the note window's three standing plates (the selected one shows) and
-- the list window's three filter toggles and its restriction strip. The window is moved over the
-- whole screen; each edge must fill exactly one pixel across its thin side.
describe("hairlines on the windows", function()
  local ns, env, fake

  local SIDES = { "top", "bottom", "left", "right" }
  local SCALES = {}
  for k = 64, 115 do SCALES[#SCALES + 1] = k / 100 end -- the UI scale slider's range

  local function boot(opts)
    opts = opts or {}
    opts.db = { version = 1, client = "forever", notes = {} }
    ns, env, fake = ui.load(opts)
  end
  local function noteWindow()
    assert.is_true(ns.NoteWindow.Open("thrall doomhammer", { name = "Thrall" }))
    local f = env.PlayerCodexNoteWindow
    local sets = {}
    for _, b in ipairs(f.Statuses) do
      sets[#sets + 1] = { name = "the " .. b.status .. " plate", edges = { unpack(b.Plate, 2, 5) } }
    end
    return f, sets
  end
  local function listWindow()
    ns.ListWindow.Open()
    local f = env.PlayerCodexListWindow
    -- the strip is anchored, and shown, while chat is locked
    fake.changeRestriction(env.Enum.AddOnRestrictionType.PvPMatch, true)
    fake.flush()
    assert.is_true(f.Strip:IsShown())
    local sets = {}
    for _, b in ipairs(f.Toggles) do
      sets[#sets + 1] = { name = "the " .. b.status .. " toggle", edges = { unpack(b.Plate, 2, 5) } }
    end
    local strip = fake.findAll(function(w)
      return w.kind == "Texture" and rawequal(w.parent, f.Strip) and w.layer == "BORDER"
    end)
    assert.equals(4, #strip)
    sets[#sets + 1] = { name = "the strip", edges = strip }
    return f, sets
  end
  -- Window positions over the screen, its bottom-left corner in UIParent units, off the whole
  -- units on purpose.
  local function positions(win)
    local sw, sh = fake.screenUnits()
    local room, up = sw - win:GetWidth(), sh - win:GetHeight()
    local out = {}
    for _, fx in ipairs({ 0, 0.13, 0.37, 0.5, 0.71, 0.96 }) do
      for _, fy in ipairs({ 0, 0.29, 0.64, 1 }) do
        out[#out + 1] = { room * fx + fx * 0.77, up * fy + fy * 0.41 }
      end
    end
    return out
  end
  -- The edges that do not fill exactly one pixel across, at each of the positions.
  local function misdrawn(win, sets, at)
    local bad = {}
    for _, p in ipairs(at or positions(win)) do
      win:ClearAllPoints()
      win:SetPoint("BOTTOMLEFT", env.UIParent, "BOTTOMLEFT", p[1], p[2])
      for _, set in ipairs(sets) do
        for i, e in ipairs(set.edges) do
          local wide, high = pixels.drawn(fake, e)
          local thin = i <= 2 and high or wide
          if thin ~= 1 then
            bad[#bad + 1] = ("%s's %s edge: %d px at %.2f, %.2f"):format(set.name, SIDES[i], thin, p[1], p[2])
          end
        end
      end
    end
    return bad
  end
  -- misdrawn over the sweep: every height and UI scale, the window over the whole screen.
  local function sweep(win, sets)
    local bad = {}
    for _, h in ipairs(HEIGHTS) do
      fake.setDisplay(h * 16 / 9, h)
      for _, s in ipairs(SCALES) do
        fake.setUIScale(s)
        for _, line in ipairs(misdrawn(win, sets)) do
          if #bad < 5 then bad[#bad + 1] = ("%d x %.2f: %s"):format(h, s, line) end
        end
      end
    end
    return bad
  end
  -- The tester's screen: 1080 pixels high at UI scale 0.68, 0.956 pixels a unit.
  local function testersScreen()
    fake.setDisplay(1920, 1080)
    fake.setUIScale(0.68)
  end

  it("HW1 at the tester's scale every edge of every note window plate draws one pixel, wherever the window is", function()
    local win, sets = noteWindow()
    testersScreen()
    assert.near(340 * 1080 / 768 * 0.68, 325, 1) -- the screenshot's 340 units in about 325 pixels
    assert.same({}, misdrawn(win, sets))
  end)

  it("HW2 the old 1-unit edge vanishes there: the selected plate loses a side (the regression)", function()
    boot({ without = { "PixelUtil" } }) -- Hairline falls back to 1 unit: the 0.2.0 edges
    local win, sets = noteWindow()
    testersScreen()
    assert.equals(1, sets[2].edges[3].width) -- the neutral (selected) plate's left edge: 1 unit
    local lost = misdrawn(win, { sets[2] })
    assert.is_true(#lost > 0, "no 1-unit edge vanished")
    for _, line in ipairs(lost) do assert.matches(": 0 px at", line) end
    -- the screenshot's case: the window a fraction of a unit further, and the left edge is gone
    local along = {}
    for i = 0, 60 do along[#along + 1] = { 300 + i * 0.05, 300 } end
    local left = {}
    for _, line in ipairs(misdrawn(win, { sets[2] }, along)) do
      if line:find("left edge", 1, true) then left[#left + 1] = line end
    end
    assert.is_true(#left > 0, "the left edge never vanished")
    assert.matches("^the neutral plate's left edge: 0 px at", left[1])
    -- and with PixelUtil the same positions draw it
    boot()
    win, sets = noteWindow()
    testersScreen()
    assert.same({}, misdrawn(win, sets, along))
  end)

  it("HW3 the note window's plates draw one-pixel edges at every display height and UI scale of the sweep", function()
    local win, sets = noteWindow()
    assert.same({}, sweep(win, sets))
  end)

  it("HW4 the list window's toggles and strip draw one-pixel edges at every display height and UI scale of the sweep", function()
    local win, sets = listWindow()
    assert.same({}, sweep(win, sets))
  end)

  it("HW5 the note window re-sizes its edges when it opens after a scale change, and on a change while open", function()
    local win, sets = noteWindow()
    ns.NoteWindow.Close()
    testersScreen()
    assert.equals(1, sets[1].edges[1].height) -- hidden: untouched
    noteWindow()
    assert.same({}, misdrawn(win, sets))
    fake.setUIScale(1.15)
    fake.setDisplay(3840, 2160)
    assert.near(768 / 2160 / 1.15, sets[3].edges[4].width, 1e-12)
    assert.same({}, misdrawn(win, sets))
  end)

  it("HW6 the list window re-sizes its edges when it opens after a scale change, and on a change while open", function()
    local win, sets = listWindow()
    ns.ListWindow.Close()
    testersScreen()
    assert.equals(1, sets[4].edges[3].width) -- hidden: untouched
    listWindow()
    assert.same({}, misdrawn(win, sets))
    fake.setDisplay(1280, 720)
    fake.setUIScale(0.64)
    assert.near(768 / 720 / 0.64, sets[1].edges[2].height, 1e-12)
    assert.same({}, misdrawn(win, sets))
  end)

  it("HW7 without PixelUtil both windows keep 1-unit edges and work without an error", function()
    boot({ without = { "PixelUtil" } })
    testersScreen()
    local _, notes = noteWindow()
    local _, lists = listWindow()
    for _, set in ipairs({ notes[1], notes[2], notes[3], lists[1], lists[2], lists[3], lists[4] }) do
      assert.same({ 1, 1, 1, 1 }, { set.edges[1].height, set.edges[2].height, set.edges[3].width, set.edges[4].width })
    end
    fake.setUIScale(0.9)
    assert.same({}, ns.Guard.Errors())
    assert.same({}, env.errors)
  end)

  before_each(function() boot() end)
end)
