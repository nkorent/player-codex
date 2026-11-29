-- spec/helpers/svg.lua: the small SVG reader the media specs rely on.
local svg = require("spec.helpers.svg")

describe("svg helper", function()
  it("lists elements in document order with their attributes", function()
    local els = svg.parse([[<svg viewBox="0 0 64 64" width="64"><circle cx="32" r="30"/><path d="M1 2 L3 4 Z" stroke-width="9"></path></svg>]])
    assert.equals(3, #els)
    assert.equals("svg", els[1].name)
    assert.same({ viewBox = "0 0 64 64", width = "64" }, els[1].attrs)
    assert.equals("circle", els[2].name)
    assert.same({ cx = "32", r = "30" }, els[2].attrs)
    assert.equals("path", els[3].name)
    assert.same({ d = "M1 2 L3 4 Z", ["stroke-width"] = "9" }, els[3].attrs)
  end)

  it("reads namespaced attribute names", function()
    local els = svg.parse([[<image width="64" xlink:href="codex-icon.png"/>]])
    assert.equals("codex-icon.png", els[1].attrs["xlink:href"])
  end)

  it("reads attributes after spaces and before a self-closing slash", function()
    local els = svg.parse('<circle   cx="1"\n  cy="2" />')
    assert.same({ cx = "1", cy = "2" }, els[1].attrs)
  end)

  it("skips the xml declaration and closing tags", function()
    local els = svg.parse('<?xml version="1.0"?><svg width="1"></svg>')
    assert.equals(1, #els)
    assert.equals("svg", els[1].name)
  end)

  -- an attribute it cannot read would be invisible to every spec built on it
  for _, case in ipairs({
    { "single quotes", [[<circle opacity='0.5'/>]], "opacity='0.5'" },
    { "no quotes", [[<circle r=3/>]], "r=3" },
    { "a bare attribute", [[<circle hidden r="3"/>]], "hidden" },
    { "a stray word after a good attribute", [[<circle r="3" junk/>]], "junk" },
  }) do
    it("refuses " .. case[1] .. " instead of dropping the attribute", function()
      local ok, err = pcall(svg.parse, case[2])
      assert.is_false(ok)
      assert.matches(case[3], err, 1, true)
    end)
  end

  it("ignores comments, closing tags and elements inside comments", function()
    local text = [[<svg><!-- a <rect x="1"/> in a comment --><circle r="1"/></svg>]]
    local els = svg.parse(text)
    assert.equals(2, #els)
    assert.equals("circle", els[2].name)
    assert.is_nil(svg.strip(text):find("rect", 1, true))
  end)
end)
