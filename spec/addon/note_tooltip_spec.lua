-- NoteTooltip (UI/NoteTooltip.lua): what the chat hover (TASK-011) and the unit tooltip
-- (TASK-012) share: the status label, the comment as a tooltip shows it, the gap line and
-- the comment line.
local ui = require("spec.helpers.ui")

local ELLIPSIS = "\226\128\166"

describe("NoteTooltip", function()
  local ns, env, fake, NT
  before_each(function()
    ns, env, fake = ui.load()
    NT = ns.NoteTooltip
  end)

  it("labels the three statuses, through L at call time", function()
    assert.equals("Positive", NT.StatusLabel("positive"))
    assert.equals("Neutral", NT.StatusLabel("neutral"))
    assert.equals("Negative", NT.StatusLabel("negative"))
    ns.Locale._use("deDE")
    ns.Locale.register("deDE", { Positive = "Positiv", Negative = "Negativ", Neutral = "Neutral" })
    assert.equals("Positiv", NT.StatusLabel("positive"))
    assert.equals("Negativ", NT.StatusLabel("negative"))
  end)

  it("has no label for anything that is not a status", function()
    for _, v in ipairs({ "Positive", "", "unknown", 1, true }) do
      assert.is_nil(NT.StatusLabel(v), tostring(v))
    end
    assert.is_nil(NT.StatusLabel(nil))
  end)

  it("trims a short comment, cuts a long one with an ellipsis and doubles pipes after the cut", function()
    assert.equals("a b", NT.Comment("  a b  ", 8, 40))
    assert.equals("aaa bbb" .. ELLIPSIS, NT.Comment("aaa bbb ccc", 1, 8))
    assert.equals("||cffff0000x||r", NT.Comment("|cffff0000x|r", 8, 40))
    -- Escaping first would cut a "||" pair in two and leave an odd run of pipes.
    assert.equals(("||"):rep(3) .. ELLIPSIS, NT.Comment(("|"):rep(10), 1, 4))
  end)

  it("has no comment for a blank text or one Truncate refuses", function()
    for _, t in ipairs({ "", "   ", "\n\n" }) do
      assert.is_nil(NT.Comment(t, 8, 40), ("%q"):format(t))
    end
    assert.is_nil(NT.Comment(42, 8, 40))
    assert.is_nil(NT.Comment("x", 0, 40))
    assert.is_nil(NT.Comment("x", 8, 0))
    assert.is_nil(NT.Comment("x", 1.5, 40))
  end)

  it("adds the gap as one blank line", function()
    env.GameTooltip:SetOwner(env.UIParent, "ANCHOR_NONE")
    NT.AddGap(env.GameTooltip)
    assert.same({ { " " } }, fake.tooltip.lines)
  end)

  it("adds the comment in white, wrapping, and nothing for a blank one", function()
    local tip = env.GameTooltip
    tip:SetOwner(env.UIParent, "ANCHOR_NONE")
    NT.AddComment(tip, "  ", 8, 40)
    assert.same({}, fake.tooltip.lines)
    NT.AddComment(tip, "aaa bbb ccc", 1, 8)
    assert.same({ { "aaa bbb" .. ELLIPSIS, 1, 1, 1, wrap = true } }, fake.tooltip.lines)
  end)
end)
