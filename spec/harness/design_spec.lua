-- spec/helpers/design.lua reads DESIGN.md's tokens from the file itself, so the specs of
-- Format, Icons and the media compare with the design document, never with a copy.
local design = require("spec.helpers.design")

describe("design helper", function()
  it("reads colour tokens, each from its own line", function()
    assert.equals("ffd100", design.color("gold"))
    -- three tokens share the status-neutral prefix: each resolves to its own line
    assert.equals("eaab22", design.color("status-neutral"))
    assert.equals("2b1c00", design.color("status-neutral-glyph"))
    assert.equals("ffcf4a", design.color("status-neutral-text"))
  end)

  it("returns colour tokens in lower case", function()
    local hex = design.color("status-negative-text")
    assert.equals(hex:lower(), hex)
    assert.equals("ff6e5c", hex)
  end)

  it("reads rgba tokens as four numbers", function()
    local r, g, b, a = design.rgba("icon-outline")
    assert.equals(13, r)
    assert.equals(13, g)
    assert.equals(13, b)
    assert.equals(0.8, a)
  end)

  it("raises for a missing colour token, naming it", function()
    local ok, err = pcall(design.color, "no-such-token")
    assert.is_false(ok)
    assert.matches("no%-such%-token", tostring(err))
  end)

  it("raises for a token that is not an rgba one", function()
    local ok, err = pcall(design.rgba, "gold")
    assert.is_false(ok)
    assert.matches("gold", tostring(err))
  end)

  it("converts hex to bytes", function()
    assert.same({ 143, 135, 123 }, { design.bytes("8f877b") })
    assert.same({ 255, 0, 16 }, { design.bytes("ff0010") })
  end)

  it("hands out the whole file", function()
    assert.matches("Icon geometry on a 64 grid", design.text(), 1, true)
  end)
end)
