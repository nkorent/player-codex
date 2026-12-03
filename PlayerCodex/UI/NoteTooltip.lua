local _, ns = ...

-- NoteTooltip (DESIGN.md Tooltips): what the two note tooltips share, the chat hover
-- (TASK-011) and the unit tooltip (TASK-012). The tooltip comes in as an argument: this
-- file reads no global.
--   NoteTooltip.Comment(text, maxLines, lineChars)  the comment as a tooltip shows it:
--                         cut to maxLines lines of about lineChars characters, with "…"
--                         when cut (Format.Truncate), then every "|" doubled
--                         (Format.Escape), in that order (escaping first could cut a "||"
--                         in two). nil for a text that is not a string or is blank, and
--                         for a maxLines or lineChars Truncate refuses
--   NoteTooltip.AddGap(tip)  one blank line (Blizzard's GameTooltip_AddBlankLineToTooltip,
--                         SharedTooltipTemplates.lua:116-126)
--   NoteTooltip.AddComment(tip, text, maxLines, lineChars)  Comment(...) in white (what the
--                         player wrote: Gold Label, White Body), wrapping at the tooltip's
--                         edge; no line for a blank comment
--   NoteTooltip.LINE_COLUMNS  40: the columns a 268-wide tooltip line holds (Format.Truncate's
--                         count; ChatHover.LINE_CHARS)
--   NoteTooltip.WordRoom(right, lead) -> columns  what a double line of LINE_COLUMNS has left
--                         for a rating word beside the text right (Format.Columns) and the
--                         client's gap (GAP_COLUMNS), after lead columns before the word; at
--                         least WORD_MIN (a letter and "…": never an empty marker). A double
--                         line does not wrap, so a word cut to it keeps the tooltip at 268
--   NoteTooltip.AddNoteBlock(tip, note, lines, columns)  the note block of the unit tooltip
--                         (TIP-001/002, MARK-018) and the Retail applicant tooltip: a gap, the
--                         double line Marker.TooltipLabel(status, WordRoom("Player Codex",
--                         ICON_COLUMNS while the icon shows, else 0)) in its lifted hue
--                         (Icons.TextColor) | "Player Codex" in Source Ink, then the comment
--                         (Comment(note.comment, lines, columns), white, wrapping; left out
--                         when blank). Every text is worked out before the first line is
--                         added, so a failure there adds none
local NoteTooltip = {}
ns.NoteTooltip = NoteTooltip

local L, Format, Icons, Marker = ns.L, ns.Format, ns.Icons, ns.Marker

NoteTooltip.LINE_COLUMNS = 40
local GAP_COLUMNS = 4 -- the client's gap between a double line's texts (about 20 units)
local ICON_COLUMNS = 3 -- the 13-unit icon and its space
local WORD_MIN = 3 -- one wide letter and "…"

function NoteTooltip.WordRoom(right, lead)
  return math.max(WORD_MIN, NoteTooltip.LINE_COLUMNS - GAP_COLUMNS - lead - Format.Columns(right))
end

function NoteTooltip.Comment(text, maxLines, lineChars)
  local cut = Format.Truncate(text, maxLines, lineChars)
  if cut == "" then return nil end
  return Format.Escape(cut)
end

function NoteTooltip.AddGap(tip)
  tip:AddLine(" ")
end

-- A comment as Comment gives it, in white and wrapping; nothing for none.
local function addComment(tip, comment)
  if comment then tip:AddLine(comment, 1, 1, 1, true) end
end

function NoteTooltip.AddComment(tip, text, maxLines, lineChars)
  addComment(tip, NoteTooltip.Comment(text, maxLines, lineChars))
end

function NoteTooltip.AddNoteBlock(tip, note, lines, columns)
  local status = note.status
  local source = L["Player Codex"]
  local left = Marker.TooltipLabel(status, NoteTooltip.WordRoom(source, Marker.ShowIcon() and ICON_COLUMNS or 0))
  local r, g, b = Icons.TextColor(status)
  local ink = Format.Colors.SourceInk
  local comment = NoteTooltip.Comment(note.comment, lines, columns)
  NoteTooltip.AddGap(tip)
  tip:AddDoubleLine(left, source, r, g, b, ink.r, ink.g, ink.b)
  addComment(tip, comment)
end
