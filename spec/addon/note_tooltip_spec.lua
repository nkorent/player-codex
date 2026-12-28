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

  -- 1.5.0 (TASK-058; guild-sync design "Guild notes on your side"): the guild block.
  describe("GT the guild block", function()
    local function e(author, status, comment, edited)
      return { authorName = author, status = status, comment = comment, edited = edited or 1 }
    end
    local function owned()
      env.GameTooltip:SetOwner(env.UIParent, "ANCHOR_NONE")
      return env.GameTooltip
    end
    local function plain(text)
      return (text:gsub("|T[^|]*|t", ""):gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""))
    end

    it("GT-one: a gap, the header in Source Ink, one line: the rating in its hue, the author and the comment", function()
      NT.AddGuildBlock(owned(), { e("Mirela", "negative", "ninja na Onyxiji") })
      local lines = fake.tooltip.lines
      assert.equals(3, #lines)
      assert.equals(" ", lines[1][1])
      local ink = ns.Format.Colors.SourceInk
      assert.same({ "Your guild", ink.r, ink.g, ink.b }, { lines[2][1], lines[2][2], lines[2][3], lines[2][4] })
      local text = plain(lines[3][1])
      assert.truthy(text:find("Negative Mirela: ninja na Onyxiji", 1, true), text)
      local r, g, b = ns.Icons.TextColor("negative")
      assert.truthy(lines[3][1]:find(("|cff%02x%02x%02x"):format(math.floor(r * 255 + 0.5), math.floor(g * 255 + 0.5),
        math.floor(b * 255 + 0.5)), 1, true))
      assert.equals(1, lines[3][2])
      assert.is_true(lines[3].wrap)
    end)

    -- 1.5.0 (the owner, 2026-12-28: "da se prilagodi sirini prozora, tj. da breaka u novi redak"): a guild
    -- note wraps at the tooltip's edge, whole while it fits GUILD_NOTE_LINES lines of GUILD_COLUMNS.
    it("GT-wrap: a comment longer than one line wraps whole", function()
      assert.equals(3, NT.GUILD_NOTE_LINES)
      assert.equals(34, NT.GUILD_COLUMNS)
      NT.AddGuildBlock(owned(), { e("Mirela Dawnmist", "negative", "rolled need on every BoE in UBRS") })
      local line = fake.tooltip.lines[3]
      local text = plain(line[1])
      assert.truthy(text:find("Negative Mirela Dawnmist: rolled need on every BoE in UBRS$"), text)
      assert.is_true(ns.Format.Columns(text) > NT.GUILD_COLUMNS)
      assert.is_true(line.wrap)
    end)

    it("GT-more: three lines at most, then \"and %d more\" in Warm Muted", function()
      local list = {}
      for i = 1, 5 do list[i] = e("A" .. i, "positive", "c" .. i) end
      NT.AddGuildBlock(owned(), list)
      local lines = fake.tooltip.lines
      assert.equals(6, #lines)
      assert.truthy(plain(lines[5][1]):find("A3: c3", 1, true))
      local muted = ns.Format.Colors.WarmMuted
      assert.same({ "and 2 more", muted.r, muted.g, muted.b }, { lines[6][1], lines[6][2], lines[6][3], lines[6][4] })
    end)

    -- The icon and its space (3 columns: plain keeps the space), the word, the author and the comment,
    -- as the client wraps them: what fits GUILD_NOTE_LINES lines of GUILD_COLUMNS comes back whole
    -- from Format.Truncate.
    local function fits(text)
      local unescaped = "xx" .. text:gsub("||", "|")
      return ns.Format.Truncate(unescaped, NT.GUILD_NOTE_LINES, NT.GUILD_COLUMNS) == unescaped
    end

    it("GT-cut: a long comment is cut to three lines with the lead, and pipes are doubled", function()
      NT.AddGuildBlock(owned(), { e("Mirela", "negative", ("ninja |looted "):rep(10)) })
      local text = plain(fake.tooltip.lines[3][1])
      assert.truthy(text:find("^ Negative Mirela: ninja ||looted"), text)
      assert.truthy(text:find(ELLIPSIS .. "$"), text)
      assert.is_true(fits(text), text)
      -- three lines, not one: the cut comes after the second line's width
      assert.is_true(ns.Format.Columns(text) > 2 * NT.GUILD_COLUMNS, text)
    end)

    it("GT-cut-icon: the icon's columns count while it shows", function()
      ns.Store.SetSetting("markerShowWord", true) -- the icon can go only while the word shows
      local long = ("a "):rep(80)
      local function comment()
        fake.tooltip.lines = {}
        NT.AddGuildBlock(owned(), { e("Mirela", "negative", long) })
        local text = plain(fake.tooltip.lines[3][1])
        return text, text:match(": (.*)$")
      end
      local withIcon, c1 = comment()
      assert.is_true(fits(withIcon), withIcon)
      ns.Store.SetSetting("markerShowIcon", false)
      local without, c2 = comment()
      assert.equals(without, ns.Format.Truncate(without, NT.GUILD_NOTE_LINES, NT.GUILD_COLUMNS))
      assert.is_true(#c2 > #c1, c1 .. " / " .. c2)
    end)

    it("GT-trim: the comment's own spaces at either end are dropped", function()
      NT.AddGuildBlock(owned(), { e("Mirela", "negative", "   ninja na Onyxiji  ") })
      assert.truthy(plain(fake.tooltip.lines[3][1]):find("Negative Mirela: ninja na Onyxiji$"))
    end)

    it("GT-empty: an empty comment shows the author alone; no entries add nothing", function()
      NT.AddGuildBlock(owned(), { e("Mirela", "neutral", "") })
      local text = plain(fake.tooltip.lines[3][1])
      assert.truthy(text:find("Mirela$"), text)
      fake.tooltip.lines = {}
      NT.AddGuildBlock(owned(), {})
      NT.AddGuildBlock(owned(), nil)
      assert.same({}, fake.tooltip.lines)
    end)
  end)
end)
