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
--   NoteTooltip.AddGuildBlock(tip, entries)  (1.5.0) the guild's notes (Rating.Guild): a gap, "Your guild" in
--                         Source Ink, then at most GUILD_LINES (3) notes, newest first, each one line in
--                         white, wrapping at the tooltip's edge (the owner, 2026-12-28): the marker label in
--                         its lifted hue (Marker.TooltipLabel), the author and ": " and the comment (none
--                         when blank), cut with "…" where the whole would pass GUILD_NOTE_LINES (3) lines of
--                         GUILD_COLUMNS (34, the unit tooltip's comment width; the icon counts while it
--                         shows); "and %d more" in Warm Muted past three. Nothing for no entries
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

local L, Format, Icons, Marker, Locale, Util = ns.L, ns.Format, ns.Icons, ns.Marker, ns.Locale, ns.Util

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

-- 1.5.0 (TASK-058; guild-sync design "Guild notes on your side"): the guild's notes under the player's own.
NoteTooltip.GUILD_LINES = 3
NoteTooltip.GUILD_NOTE_LINES = 3 -- the lines one guild note wraps to at most
NoteTooltip.GUILD_COLUMNS = 34 -- a wrapped line's columns, as the unit tooltip's comment

local function hex(r, g, b)
  return ("|cff%02x%02x%02x"):format(math.floor(r * 255 + 0.5), math.floor(g * 255 + 0.5), math.floor(b * 255 + 0.5))
end

function NoteTooltip.AddGuildBlock(tip, entries)
  if type(entries) ~= "table" or entries[1] == nil then return end
  local ink, muted = Format.Colors.SourceInk, Format.Colors.WarmMuted
  NoteTooltip.AddGap(tip)
  tip:AddLine(L["Your guild@@tooltip: the header over the notes your guildmates shared"], ink.r, ink.g, ink.b)
  for i = 1, math.min(#entries, NoteTooltip.GUILD_LINES) do
    local e = entries[i]
    local word = Marker.Word(e.status) or ""
    local author = e.authorName or "?"
    local text = hex(Icons.TextColor(e.status)) .. Marker.TooltipLabel(e.status) .. "|r " .. Format.Escape(author)
    -- the lead as the client lays it out (the icon as a word of its columns), then the comment after it
    local lead = (Marker.ShowIcon() and ("x"):rep(ICON_COLUMNS - 1) .. " " or "") .. word .. " " .. author .. ": "
    local whole = type(e.comment) == "string" and Format.Truncate(lead .. Util.trim(e.comment),
      NoteTooltip.GUILD_NOTE_LINES, NoteTooltip.GUILD_COLUMNS)
    if whole and #whole > #lead and whole:sub(1, #lead) == lead then
      text = text .. ": " .. Format.Escape(whole:sub(#lead + 1))
    end
    tip:AddLine(text, 1, 1, 1, true)
  end
  if #entries > NoteTooltip.GUILD_LINES then
    tip:AddLine(Locale.plural(#entries - NoteTooltip.GUILD_LINES, "and %d more"), muted.r, muted.g, muted.b)
  end
end
