local _, ns = ...

-- GroupFinder (DR-014, group-finder.md): what the Forever and Retail Group Finder integrations
-- share. No hook, frame or script of its own; one client global, C_LFGList, read in Noted.
--   GroupFinder.Paused() -> bool  the lock (asked first: SAFE-009), or lfgNotes not on (nil counts as off)
--   Noted and FitName ask Paused() first themselves (SAFE-009: they read the game and a Blizzard region),
--   so a caller that forgot its own gate still reads nothing while locked: {}, 0 and nil.
--   GroupFinder.Noted(resultID) -> list, total  the leader (leaderName) and members 1..numMembers, at
--       most MAX_MEMBERS (a member flagged isLeader is the leader: read once, from leaderName). Every
--       value passes Guard.CanRead first: a resultID that is no readable number gives {} before any
--       call; a missing result or an unreadable numMembers gives {}; an unreadable name is skipped.
--       Names key as chat senders; a name without its second part (Forever: a first name alone) gets
--       nothing (LFG-006). Entries { key, note, name, isLeader }, one per key, sorted leader first,
--       then SEVERITY, then name; total = #list
--   GroupFinder.Worst(list, skipLeader) -> status | nil  the most severe, the leader left out on request
--   GroupFinder.SEVERITY, MAX_PLAYERS (5), BUDGET (0.4): severity order, tooltip players, slot share
--   GroupFinder.NAME_GAP (4): between a name and our slot beside it (Forever rows, Retail titles and names)
--   GroupFinder.Vetted(v, kind) -> v | nil  v when readable and of Lua type kind (Guard.CanRead first:
--       a secret reports its type); the one vet helper of the Retail integration
--   GroupFinder.WordBudget(part, iconSize) -> number  what MarkerSlot may give a part's word: it bounds
--       the word alone, so the part less the icon and MarkerSlot.GAP while the icon shows
--   GroupFinder.FillTooltip(tip, list, total)  only adds lines (the caller owns, sizes, shows): the logo
--       line in Source Ink; per entry (at most MAX_PLAYERS) line A, NamePrefix .. escaped name (and
--       " · " .. L["leader"]) in the note's class colour, white when unknown; line B, the escaped word
--       in its lifted hue, then " · " in Warm Muted and the comment in white (NoteTooltip.Comment:
--       2 x 40 columns, escaped; none when blank); then "and %d more" in Warm Muted. Lines wrap
--   GroupFinder.FitName(nameRegion, slotWidth, room) -> width  min(text width, room - slotWidth), at
--       least 1 (0 is "as wide as the text": Blizzard_LFGVanilla_Browse.lua:623); set only when it
--       narrows; nil and nothing set when paused, or when the width is unreadable (secret with a secret text)
local GroupFinder = {}
ns.GroupFinder = GroupFinder

local Guard, Names, Store, Format, Icons, Marker = ns.Guard, ns.Names, ns.Store, ns.Format, ns.Icons, ns.Marker
local L, Locale = ns.L, ns.Locale

GroupFinder.SEVERITY = { negative = 1, neutral = 2, positive = 3 }
GroupFinder.MAX_PLAYERS = 5
GroupFinder.BUDGET = 0.4
GroupFinder.NAME_GAP = 4

local MAX_MEMBERS = 40 -- a raid (LFG-019)
local COMMENT_LINES, COMMENT_COLUMNS = 2, 40 -- LFG-014: 2 lines of about 40 columns at 268
local LOGO_SIZE = 12 -- DESIGN.md: the codex icon at 12 in the source line
local DOT = " \194\183 " -- " · ", U+00B7
local WHITE = { r = 1, g = 1, b = 1 } -- DESIGN.md highlight-white

-- v when it is readable and of Lua type kind, else nil (asked in that order: a secret
-- reports its type, so type() first would let one through).
local function vetted(v, kind)
  if not Guard.CanRead(v) or type(v) ~= kind then return nil end
  return v
end

GroupFinder.Vetted = vetted

function GroupFinder.WordBudget(part, iconSize)
  if Marker.ShowIcon() then return part - iconSize - ns.MarkerSlot.GAP end -- UI/ loads after Integrations/
  return part
end

function GroupFinder.Paused()
  return Guard.IsChatLocked() or Store.Setting("lfgNotes") ~= true
end

-- The noted entry for name, added to list unless its key was seen (the leader once).
local function add(list, seen, name, isLeader)
  if name == nil then return end
  local key, full = Names.FromChatSender(name)
  if key == nil or not full or seen[key] then return end
  seen[key] = true
  local note = ns.Rating.Note(key) -- the player's own note, else the guild's view (1.5.0, TASK-058)
  if note == nil then return end
  list[#list + 1] = { key = key, note = note, name = name, isLeader = isLeader }
end

-- Leader first, then the more severe, then by name.
local function before(a, b)
  if a.isLeader ~= b.isLeader then return a.isLeader end
  local sa, sb = GroupFinder.SEVERITY[a.note.status], GroupFinder.SEVERITY[b.note.status]
  if sa ~= sb then return sa < sb end
  return a.name < b.name
end

function GroupFinder.Noted(resultID)
  if GroupFinder.Paused() then return {}, 0 end
  local list, seen = {}, {}
  local id = vetted(resultID, "number")
  if id == nil then return list, 0 end
  local api = C_LFGList
  local info = vetted(api.GetSearchResultInfo(id), "table")
  if info == nil then return list, 0 end
  local members = vetted(info.numMembers, "number")
  if members == nil then return list, 0 end
  add(list, seen, vetted(info.leaderName, "string"), true)
  for i = 1, math.min(members, MAX_MEMBERS) do
    local player = vetted(api.GetSearchResultPlayerInfo(id, i), "table")
    if player and vetted(player.isLeader, "boolean") ~= true then
      add(list, seen, vetted(player.name, "string"), false)
    end
  end
  table.sort(list, before)
  return list, #list
end

function GroupFinder.Worst(list, skipLeader)
  local worst
  for _, e in ipairs(list) do
    if not (skipLeader and e.isLeader) then
      local status = e.note.status
      if worst == nil or GroupFinder.SEVERITY[status] < GroupFinder.SEVERITY[worst] then worst = status end
    end
  end
  return worst
end

-- text in colour c ({ r, g, b }, each 0 to 1) as a colour code.
local function colored(text, c)
  local floor = math.floor
  return ("|cff%02x%02x%02x%s|r"):format(floor(c.r * 255 + 0.5), floor(c.g * 255 + 0.5), floor(c.b * 255 + 0.5), text)
end

function GroupFinder.FillTooltip(tip, list, total)
  local NoteTooltip = ns.NoteTooltip -- UI/ loads after Integrations/
  local ink, muted = Format.Colors.SourceInk, Format.Colors.WarmMuted
  tip:AddLine(("|T%s:%d|t %s"):format(Icons.LOGO, LOGO_SIZE, L["Player Codex"]), ink.r, ink.g, ink.b)
  for i = 1, math.min(#list, GroupFinder.MAX_PLAYERS) do
    local e = list[i]
    local status = e.note.status
    local name = Marker.NamePrefix(status) .. Format.Escape(e.name)
    if e.isLeader then name = name .. DOT .. L["leader"] end
    local cr, cg, cb = Format.ClassColor(e.note.class)
    tip:AddLine(name, cr, cg, cb, true)
    local line = Format.Escape(Marker.Word(status))
    local comment = NoteTooltip.Comment(e.note.comment, COMMENT_LINES, COMMENT_COLUMNS)
    if comment then line = line .. colored(DOT, muted) .. colored(comment, WHITE) end
    local r, g, b = Icons.TextColor(status)
    tip:AddLine(line, r, g, b, true)
  end
  if total > GroupFinder.MAX_PLAYERS then
    tip:AddLine(Locale.plural(total - GroupFinder.MAX_PLAYERS, "and %d more"), muted.r, muted.g, muted.b, true)
  end
end

function GroupFinder.FitName(nameRegion, slotWidth, room)
  if GroupFinder.Paused() then return nil end
  local text = vetted(nameRegion:GetUnboundedStringWidth(), "number")
  if text == nil then return nil end
  local width = math.max(1, math.min(text, room - slotWidth))
  if width < text then nameRegion:SetWidth(width) end
  return width
end
