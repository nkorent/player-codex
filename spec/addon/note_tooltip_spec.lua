-- NoteTooltip (UI/NoteTooltip.lua): what the chat hover (TASK-011) and the unit tooltip
-- (TASK-012) share: the comment as a tooltip shows it, the gap line, the comment line and the
-- note block (AddNoteBlock, TASK-025; its marker is spec/addon/tooltip_spec.lua TT-style).
local ui = require("spec.helpers.ui")

local ELLIPSIS = "\226\128\166"

describe("NoteTooltip", function()
  local ns, env, fake, NT
  before_each(function()
    ns, env, fake = ui.load()
    NT = ns.NoteTooltip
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

  it("WR1 gives a rating word the columns a 40-column line has beside its right text and the gap", function()
    assert.equals(40, NT.LINE_COLUMNS)
    assert.equals(21, NT.WordRoom("Player Codex", 3)) -- 40 - 4 - 3 - 12
    assert.equals(32, NT.WordRoom("\231\149\140\231\149\140", 0)) -- a wide letter takes two
    assert.equals(36, NT.WordRoom("", 0))
  end)

  it("WR2 leaves a word at least a wide letter and the ellipsis, however long the right text", function()
    assert.equals(3, NT.WordRoom(("x"):rep(40), 0))
    assert.equals(3, NT.WordRoom(("x"):rep(33), 0))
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
