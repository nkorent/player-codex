local _, ns = ...

-- NoteTooltip (DESIGN.md Tooltips): what the two note tooltips share, the chat hover
-- (TASK-011) and the unit tooltip (TASK-012). The tooltip comes in as an argument: this
-- file reads no global.
--   NoteTooltip.StatusLabel(status)  "Positive", "Neutral" or "Negative" through L; nil
--                         for anything that is not a status (case-sensitive)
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
local NoteTooltip = {}
ns.NoteTooltip = NoteTooltip

local L, Format = ns.L, ns.Format

function NoteTooltip.StatusLabel(status)
  if status == "positive" then return L["Positive"] end
  if status == "neutral" then return L["Neutral"] end
  if status == "negative" then return L["Negative"] end
  return nil
end

function NoteTooltip.Comment(text, maxLines, lineChars)
  local cut = Format.Truncate(text, maxLines, lineChars)
  if cut == "" then return nil end
  return Format.Escape(cut)
end

function NoteTooltip.AddGap(tip)
  tip:AddLine(" ")
end

function NoteTooltip.AddComment(tip, text, maxLines, lineChars)
  local comment = NoteTooltip.Comment(text, maxLines, lineChars)
  if comment then tip:AddLine(comment, 1, 1, 1, true) end
end
