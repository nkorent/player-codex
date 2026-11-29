-- The shipped media (PlayerCodex/Media) and their sources (assets/source), read from the
-- real files: TGA headers and pixels (spec/helpers/tga.lua), the SVG elements
-- (spec/helpers/svg.lua), compared with DESIGN.md's tokens and icon geometry
-- (spec/helpers/design.lua). DESIGN.md: Shape-First, Flat Icon, Two-Tone Status, Stock Art.
local addon = require("spec.helpers.addon")
local design = require("spec.helpers.design")
local shell = require("spec.helpers.shell")
local svg = require("spec.helpers.svg")
local tga = require("spec.helpers.tga")

local MEDIA = "PlayerCodex/Media/"
local FILES = { "Logo.tga", "Status-Negative.tga", "Status-Neutral.tga", "Status-Positive.tga" }
local STATUSES = { "positive", "neutral", "negative" }
local FILE = { positive = "Status-Positive.tga", neutral = "Status-Neutral.tga", negative = "Status-Negative.tga" }

local function readText(path)
  local f = assert(io.open(path, "rb"))
  local s = f:read("*a")
  f:close()
  return s
end

local function icon(s) return tga.read(MEDIA .. FILE[s]) end

local function near(want, got, tol, what)
  assert(math.abs(want - got) <= tol, ("%s: want %d (+-%d), got %d"):format(what, want, tol, got))
end

-- r, g, b within +-2 of the "rrggbb" hex and alpha within +-2 of a
local function pixelIs(t, x, y, hex, a, what)
  local pr, pg, pb, pa = t.pixel(x, y)
  local r, g, b = design.bytes(hex)
  near(r, pr, 2, what .. " red")
  near(g, pg, 2, what .. " green")
  near(b, pb, 2, what .. " blue")
  near(a, pa, 2, what .. " alpha")
end

-- how many pixels of row y have alpha >= 128
local function span(t, y)
  local n = 0
  for x = 0, t.width - 1 do
    if t.alpha(x, y) >= 128 then n = n + 1 end
  end
  return n
end

local OUTLINE_HEX, OUTLINE_ALPHA
do
  local r, g, b, a = design.rgba("icon-outline")
  OUTLINE_HEX = ("%02x%02x%02x"):format(r, g, b)
  OUTLINE_ALPHA = math.floor(a * 255 + 0.5)
end

describe("the Media folder", function()
  it("holds exactly the four shipped TGAs", function()
    local code, out = shell.run("find PlayerCodex/Media -type f ! -name .DS_Store | sort")
    assert.equals(0, code, out)
    local got = {}
    for line in out:gmatch("[^\n]+") do got[#got + 1] = line:gsub("^PlayerCodex/Media/", "") end
    assert.same(FILES, got)
  end)

  it("has a file for every Icons path", function()
    local Icons = addon.load({ "Core/Util.lua", "Core/Icons.lua" }).Icons
    local paths = { Icons.LOGO }
    for _, s in ipairs(STATUSES) do paths[#paths + 1] = Icons.Path(s) end
    for _, p in ipairs(paths) do
      local file = p:gsub("^Interface\\AddOns\\PlayerCodex\\", "PlayerCodex/"):gsub("\\", "/") .. ".tga"
      local f = io.open(file, "rb")
      assert(f, p .. " names no shipped file (" .. file .. ")")
      f:close()
    end
  end)
end)

describe("TGA headers", function()
  for _, name in ipairs(FILES) do
    it(name .. " is uncompressed true colour, 64x64, 32 bits, 8 alpha bits, top-left origin", function()
      local t = tga.read(MEDIA .. name)
      local fields = { idLength = 0, colorMapType = 0, imageType = 2, colorMapFirst = 0, colorMapLength = 0,
        colorMapDepth = 0, xOrigin = 0, yOrigin = 0, width = 64, height = 64, bpp = 32 }
      for field, want in pairs(fields) do assert.equals(want, t[field], name .. " " .. field) end
      assert.equals("\64\0\64\0", readText(MEDIA .. name):sub(13, 16)) -- width, height little-endian
      -- bits 0-3: 8 alpha bits; bit 4: left to right; bit 5: top-left origin; bits 6-7: 0
      assert.equals(0x28, t.descriptor)
    end)

    it(name .. " holds nothing but the pixels", function()
      assert.equals(18 + 64 * 64 * 4, tga.read(MEDIA .. name).size)
    end)
  end

  it("Status-Negative.tga is a 64x64 32-bit TGA (the task's acceptance criterion; the per-file header tests above cover all four)", function()
    local t = tga.read(MEDIA .. "Status-Negative.tga")
    assert.equals(64, t.width)
    assert.equals(64, t.height)
    assert.equals(32, t.bpp)
    assert.equals(2, t.imageType)
  end)
end)

describe("status icon pixels", function()
  local function glyph(s)
    return s == "neutral" and design.color("status-neutral-glyph") or "ffffff"
  end
  local function fill(s) return design.color("status-" .. s) end

  for _, s in ipairs(STATUSES) do
    it(s .. ": the glyph crosses the centre in its colour", function()
      pixelIs(icon(s), 32, 32, glyph(s), 255, s .. " (32, 32)")
    end)

    it(s .. ": the fill hue shows clear of the glyph", function()
      pixelIs(icon(s), 20, 46, fill(s), 255, s .. " (20, 46)")
    end)

    it(s .. ": the outline at the top is icon-outline at its alpha", function()
      pixelIs(icon(s), 32, 3, OUTLINE_HEX, OUTLINE_ALPHA, s .. " (32, 3)")
    end)

    it(s .. ": the corners are clear", function()
      local t = icon(s)
      for _, xy in ipairs({ { 0, 0 }, { 63, 0 }, { 0, 63 }, { 63, 63 } }) do
        assert.equals(0, t.alpha(xy[1], xy[2]), ("%s (%d, %d)"):format(s, xy[1], xy[2]))
      end
    end)

    it(s .. ": the shipped fill matches Icons.FillColor", function()
      local Icons = addon.load({ "Core/Util.lua", "Core/Icons.lua" }).Icons
      local r, g, b = Icons.FillColor(s)
      local pr, pg, pb = icon(s).pixel(20, 46)
      near(math.floor(r * 255 + 0.5), pr, 1, s .. " red")
      near(math.floor(g * 255 + 0.5), pg, 1, s .. " green")
      near(math.floor(b * 255 + 0.5), pb, 1, s .. " blue")
    end)
  end

  for _, s in ipairs({ "positive", "neutral" }) do
    it(s .. ": the circle's sides are outline, the triangle's corners clear", function()
      local t = icon(s)
      pixelIs(t, 3, 32, OUTLINE_HEX, OUTLINE_ALPHA, s .. " (3, 32)")
      pixelIs(t, 60, 32, OUTLINE_HEX, OUTLINE_ALPHA, s .. " (60, 32)")
      assert.equals(0, t.alpha(8, 54))
      assert.equals(0, t.alpha(55, 54))
    end)
  end

  it("negative: the circle's sides are clear, the triangle's bottom corners outline", function()
    local t = icon("negative")
    assert.equals(0, t.alpha(3, 32))
    assert.equals(0, t.alpha(60, 32))
    pixelIs(t, 8, 54, OUTLINE_HEX, OUTLINE_ALPHA, "negative (8, 54)")
    pixelIs(t, 55, 54, OUTLINE_HEX, OUTLINE_ALPHA, "negative (55, 54)")
  end)
end)

describe("Shape-First silhouettes", function()
  local function alphas(t)
    local out = {}
    for y = 0, 63 do
      for x = 0, 63 do out[#out + 1] = t.alpha(x, y) end
    end
    return table.concat(out, ",")
  end

  it("positive and neutral share one silhouette, negative another", function()
    assert.equals(alphas(icon("positive")), alphas(icon("neutral")))
    assert.are_not.equal(alphas(icon("positive")), alphas(icon("negative")))
  end)

  it("the circles are round", function()
    local t = icon("positive")
    local widest = 0
    for y = 0, 63 do widest = math.max(widest, span(t, y)) end
    assert.equals(widest, span(t, 32))
    assert.equals(60, span(t, 32))
    assert.equals(span(t, 12), span(t, 51)) -- mirror rows about 31.5
    assert.is_true(span(t, 61) > 0)
    assert.equals(0, span(t, 62))
  end)

  it("the negative is a triangle, apex up, with a flat base", function()
    local t = icon("negative")
    local prev = -1
    for _, y in ipairs({ 6, 12, 20, 30, 40, 50 }) do
      assert(span(t, y) > prev, ("row %d: %d is not wider than %d"):format(y, span(t, y), prev))
      prev = span(t, y)
    end
    assert.is_true(span(t, 54) >= 56)
    for y = 58, 63 do assert.equals(0, span(t, y), "row " .. y) end
  end)

  it("the negative leaves more of the square clear", function()
    local function clear(t)
      local n = 0
      for y = 0, 63 do
        for x = 0, 63 do if t.alpha(x, y) == 0 then n = n + 1 end end
      end
      return n
    end
    assert.is_true(clear(icon("negative")) > clear(icon("positive")))
  end)
end)

describe("logo pixels", function()
  local t
  before_each(function() t = tga.read(MEDIA .. "Logo.tga") end)

  local function mean(x0, y0, size)
    local r, g, b = 0, 0, 0
    for y = y0, y0 + size - 1 do
      for x = x0, x0 + size - 1 do
        local pr, pg, pb = t.pixel(x, y)
        r, g, b = r + pr, g + pg, b + pb
      end
    end
    local n = size * size
    return r / n, g / n, b / n
  end

  it("is fully opaque", function()
    for y = 0, 63 do
      for x = 0, 63 do assert.equals(255, t.alpha(x, y), ("(%d, %d)"):format(x, y)) end
    end
  end)

  it("is an image, not an icon: over 1000 distinct colours", function()
    local seen, n = {}, 0
    for y = 0, 63 do
      for x = 0, 63 do
        local key = table.concat({ t.pixel(x, y) }, ",")
        if not seen[key] then seen[key], n = true, n + 1 end
      end
    end
    assert.is_true(n >= 1000, n .. " colours")
  end)

  it("has the teal glow in its top-left corner", function()
    local r, g, b = mean(0, 0, 6)
    assert.is_true(r < 16 and g > r + 8 and b > r + 8 and g < 64 and b < 64,
      ("mean %.1f, %.1f, %.1f"):format(r, g, b))
  end)

  it("has the gold emblem at its centre", function()
    local r, g, b = mean(28, 24, 8)
    assert.is_true(r > 150 and r > g and g > b, ("mean %.1f, %.1f, %.1f"):format(r, g, b))
  end)
end)

describe("source SVGs", function()
  -- the attributes each element may carry, and no others (so a transform, an opacity, a
  -- filter or a style cannot slip in); the xmlns and viewBox of the root included
  local ATTRS = {
    svg = { "xmlns", "viewBox", "width", "height" },
    circle = { "cx", "cy", "r", "fill", "fill-opacity" },
    path = { "d", "fill", "fill-opacity", "stroke", "stroke-opacity", "stroke-width", "stroke-linecap",
      "stroke-linejoin" },
    rect = { "x", "y", "width", "height", "rx", "fill" },
  }

  local function source(s) return readText("assets/source/status-" .. s .. ".svg") end
  -- the shapes (every element but the root), in document order
  local function shapes(s)
    local out = {}
    for i, e in ipairs(svg.parse(source(s))) do
      if i > 1 then out[#out + 1] = e end
    end
    return out
  end
  local function only(s, name)
    local out = {}
    for _, e in ipairs(shapes(s)) do if e.name == name then out[#out + 1] = e end end
    return out
  end
  -- "Icon geometry" bullet of DESIGN.md for the status
  local function geometry(s)
    local label = s:sub(1, 1):upper() .. s:sub(2)
    return assert(design.text():match("\n%- " .. label .. ": ([^\n]+)"), "no geometry bullet for " .. s)
  end

  -- shape index : attribute = value, for every opacity attribute of the source
  local OPACITY = {
    positive = { "1:fill-opacity=0.8" },
    neutral = { "1:fill-opacity=0.8" },
    negative = { "1:fill-opacity=0.8", "1:stroke-opacity=0.8" },
  }
  -- the outline's stroke (a circle has none; the triangle's is outlined too)
  local OUTLINE_STROKE = { positive = false, neutral = false, negative = "#" .. OUTLINE_HEX }

  for _, s in ipairs(STATUSES) do
    it(s .. " uses only flat shapes", function()
      local text = svg.strip(source(s))
      for _, e in ipairs(svg.parse(text)) do
        local allowed = {}
        for _, a in ipairs(ATTRS[e.name] or {}) do allowed[a] = true end
        assert(ATTRS[e.name], s .. ": element " .. e.name)
        for a in pairs(e.attrs) do assert(allowed[a], s .. ": " .. e.name .. " has attribute " .. a) end
      end
      for _, bad in ipairs({ "Gradient", "<filter", "<mask", "<pattern", "<image", "<use", "<style", "url(" }) do
        assert(not text:find(bad, 1, true), s .. ": has " .. bad)
      end
    end)

    it(s .. " allows opacity only on the outline, at the icon-outline alpha", function()
      local _, _, _, alpha = design.rgba("icon-outline")
      assert.equals(0.8, alpha)
      local found = {}
      for i, e in ipairs(shapes(s)) do
        for _, a in ipairs({ "fill-opacity", "stroke-opacity" }) do
          if e.attrs[a] then found[#found + 1] = i .. ":" .. a .. "=" .. e.attrs[a] end
        end
      end
      table.sort(found)
      assert.same(OPACITY[s], found)
    end)

    it(s .. " draws its outline shape in icon-outline", function()
      local outline = shapes(s)[1]
      assert.equals("#" .. OUTLINE_HEX, outline.attrs.fill)
      assert.equals(OUTLINE_STROKE[s] or nil, outline.attrs.stroke)
    end)

    it(s .. " fills with the status hue", function()
      assert.equals("#" .. design.color("status-" .. s), shapes(s)[2].attrs.fill)
    end)

    it(s .. " is a 64-unit square", function()
      local root = svg.parse(source(s))[1]
      assert.equals("svg", root.name)
      assert.equals("0 0 64 64", root.attrs.viewBox)
      assert.equals("64", root.attrs.width)
      assert.equals("64", root.attrs.height)
    end)

    it(s .. " uses exactly three colours", function()
      local set = {}
      for _, e in ipairs(shapes(s)) do
        for _, a in ipairs({ "fill", "stroke" }) do
          if e.attrs[a] and e.attrs[a] ~= "none" then set[e.attrs[a]] = true end
        end
      end
      local glyph = s == "neutral" and "#" .. design.color("status-neutral-glyph") or "#ffffff"
      assert.same({ ["#" .. OUTLINE_HEX] = true, ["#" .. design.color("status-" .. s)] = true, [glyph] = true }, set)
    end)
  end

  it("draws the glyphs in their colours (acceptance)", function()
    assert.equals("#2b1c00", "#" .. design.color("status-neutral-glyph"))
    assert.equals("#" .. design.color("status-neutral-glyph"), only("neutral", "path")[1].attrs.stroke)
    local check = only("positive", "path")[1]
    assert.equals("#ffffff", check.attrs.stroke)
    assert.equals("none", check.attrs.fill)
    local circles = only("negative", "circle")
    assert.equals("#ffffff", only("negative", "rect")[1].attrs.fill)
    assert.equals("#ffffff", circles[#circles].attrs.fill)
  end)

  for _, s in ipairs({ "positive", "neutral" }) do
    it(s .. " follows DESIGN.md's icon geometry", function()
      local g = geometry(s)
      local circles = only(s, "circle")
      assert.equals(2, #circles)
      for i, which in ipairs({ "outline", "fill" }) do
        assert.equals("32", circles[i].attrs.cx)
        assert.equals("32", circles[i].attrs.cy)
        assert.equals(g:match(which .. " circle r([%d%.]+)"), circles[i].attrs.r)
      end
      local p = only(s, "path")
      assert.equals(1, #p)
      assert.equals(g:match("`([^`]+)`"), p[1].attrs.d)
      assert.equals(g:match("stroke (%d+)"), p[1].attrs["stroke-width"])
      assert.equals("round", p[1].attrs["stroke-linecap"])
      if s == "positive" then assert.equals("round", p[1].attrs["stroke-linejoin"]) end
      assert.is_nil(p[1].attrs.d:find("Z", 1, true))
    end)
  end

  it("the negative's outline and fill triangles are stroked, at 9 and 4.5 wide, the fill in its own hue", function()
    local paths = only("negative", "path")
    assert.equals("#" .. OUTLINE_HEX, paths[1].attrs.stroke)
    assert.equals("0.8", paths[1].attrs["stroke-opacity"])
    assert.equals(paths[2].attrs.fill, paths[2].attrs.stroke)
    assert.equals("4.5", paths[2].attrs["stroke-width"])
  end)

  it("negative follows DESIGN.md's icon geometry", function()
    local g = geometry("negative")
    local outlineD, fillD = g:match("`([^`]+)`.-`([^`]+)`")
    local paths = only("negative", "path")
    assert.equals(2, #paths)
    assert.equals(outlineD, paths[1].attrs.d)
    assert.equals(fillD, paths[2].attrs.d)
    assert.equals(g:match("stroke (%d+)"), paths[1].attrs["stroke-width"])
    assert.equals("9", paths[1].attrs["stroke-width"])
    assert.equals("round", paths[1].attrs["stroke-linejoin"])
    assert.equals("round", paths[2].attrs["stroke-linejoin"])
    local w, h, x, y, rx = g:match("stem ([%d%.]+)×([%d%.]+) at %(([%d%.]+), ([%d%.]+)%) with radius ([%d%.]+)")
    local stem = only("negative", "rect")[1]
    assert.same({ x = x, y = y, width = w, height = h, rx = rx },
      { x = stem.attrs.x, y = stem.attrs.y, width = stem.attrs.width, height = stem.attrs.height, rx = stem.attrs.rx })
    local r, cx, cy = g:match("dot r([%d%.]+) at %(([%d%.]+), ([%d%.]+)%)")
    local dot = only("negative", "circle")[1]
    assert.same({ r = r, cx = cx, cy = cy }, { r = dot.attrs.r, cx = dot.attrs.cx, cy = dot.attrs.cy })
  end)

  it("the negative glyph is a triangle; positive and neutral draw circles", function()
    local TRIANGLE = "^M%s*[%d%.]+%s+[%d%.]+%s+L%s*[%d%.]+%s+[%d%.]+%s+L%s*[%d%.]+%s+[%d%.]+%s+Z$"
    for _, p in ipairs(only("negative", "path")) do
      assert.matches(TRIANGLE, p.attrs.d)
    end
    assert.equals(0, #only("negative", "circle") - 1) -- only the dot
    for _, s in ipairs({ "positive", "neutral" }) do
      assert.equals(2, #only(s, "circle"))
      for _, p in ipairs(only(s, "path")) do assert.is_nil(p.attrs.d:find("Z", 1, true)) end
    end
  end)
end)
