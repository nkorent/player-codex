local _, ns = ...

-- GroupFinder Retail (TASK-028; LFG-001..014, LFG-022..025; SAFE-009; DR-014; architecture
-- 4.15): noted players in Retail's Premade Groups. Registered through Init and Compat.Watch
-- ("GroupFinder Retail", Blizzard_GroupFinder); activate checks its three targets are functions,
-- else hooks nothing and names the missing one. Then three allowlisted post-hooks, each a
-- Guard.Safe wrapper made here once, plus one HookScript("OnEnter") per applicant member frame:
--   LFGListSearchEntry_Update        the most severe noted player of the listing (leader and
--       every member the API names, GroupFinder.Noted / Worst) as a slot right after the title
--       (after the voice icon when it shows: it hangs from the title's right, LFGList.xml:866-869),
--       its icon at Icons.SIZES.tooltip. The title's room is the cap Blizzard's update used:
--       176, 165 for an application (it hid DataDisplay then), 22 less with the voice icon
--       (LFGList.lua:3316, 3322, 3448, 3455-3461); the slot gets GroupFinder.BUDGET of it, and the
--       title narrows only through GroupFinder.FitName. The title's anchor is never touched
--   LFGListUtil_SetSearchEntryTooltip  for a listing with a noted player, a gap and
--       GroupFinder.FillTooltip at the tooltip's end, then Show again to resize (Blizzard showed
--       it before: LFGList.lua:4603). Blizzard's lines and width are left as they are
--   LFGListApplicationViewer_UpdateApplicantMember  a noted applicant's slot where Blizzard put
--       the name (LFGList.lua:2100-2110: after the friend icon, else the leaver icon, else x 7),
--       the name shifted right by the slot and a gap from that anchor, never from its current
--       one; its right anchor at x 95 (LFGList.xml:272) bounds it, so the client narrows it
--       only when the text no longer fits and nothing reaches the role icons at 104. The first
--       time a member frame is seen, member:HookScript("OnEnter", enterHook)
--   enterHook  the member's tooltip, which Blizzard's OnEnter owned and showed, gets
--       NoteTooltip.AddNoteBlock(GameTooltip, note, 4, 34) after Blizzard's lines, then Show.
--       It finds the applicant as Blizzard's OnEnter does: the parent's applicantID and the
--       member's memberIdx (LFGList.lua:2236-2237). Blizzard's update calls that OnEnter by name,
--       not through the script, when the member has the mouse (:2139-2148): the update hook adds
--       the block then
-- Each entry point asks GroupFinder.Paused() first: locked or off, every slot of ours hides and
-- nothing is read. Every game value passes Guard.CanRead, then a type check (vetted, yes);
-- a secret or odd ID, index, name, width or shown state gets no slot and no line (an unreadable
-- shown state would leave the room and the anchor Blizzard used unknown). Names key with
-- Names.FromChatSender ("Name-Realm", or the player's realm when none). Our regions are
-- MarkerSlots in weak tables of our own, made on a frame's first noted listing and re-filled or
-- hidden on every update; nothing is written on a Blizzard frame but the title's width and the
-- applicant name's LEFT offset. ns.MarkerSlot and ns.NoteTooltip are read at call time (UI/
-- loads after Integrations/), as is every module function.
local Guard, Names, Store, Icons, GroupFinder = ns.Guard, ns.Names, ns.Store, ns.Icons, ns.GroupFinder

local ICON = Icons.SIZES.tooltip -- 13: DESIGN.md, Retail's title and applicant slots
local NAME_GAP = GroupFinder.NAME_GAP -- between the title and the slot, and between the slot and a name
local TITLE_ROOM, APPLIED_ROOM, VOICE_ROOM = 176, 165, 22 -- LFGList.lua:3455-3458
local VOICE_Y = 1 -- the voice icon sits 1 below the title's middle (LFGList.xml:868)
local NAME_X, NAME_RIGHT = 7, 95 -- the name's start without icons (LFGList.lua:2109), its right anchor (LFGList.xml:272)
local NOTE_LINES, NOTE_COLUMNS = 4, 34 -- the unit tooltip's note block (Tooltip.lua)

local rows = setmetatable({}, { __mode = "k" }) -- [search row] = its slot
local applicants = setmetatable({}, { __mode = "k" }) -- [applicant member frame] = its slot
local entered = setmetatable({}, { __mode = "k" }) -- [applicant member frame] = true: OnEnter hooked

local vetted = GroupFinder.Vetted -- v when readable and of Lua type kind, else nil

-- v is a readable true.
local function yes(v)
  return Guard.CanRead(v) and v == true
end

local function hideAll()
  local MarkerSlot = ns.MarkerSlot
  for _, s in pairs(rows) do MarkerSlot.Hide(s) end
  for _, s in pairs(applicants) do MarkerSlot.Hide(s) end
end

local function hide(slots, frame)
  local s = slots[frame]
  if s then ns.MarkerSlot.Hide(s) end
end

local function slotFor(slots, frame)
  local s = slots[frame]
  if s == nil then
    s = ns.MarkerSlot.New(frame)
    slots[frame] = s
  end
  return s
end

-- The slot for status within GroupFinder.BUDGET of room; returns its width.
local function fill(s, status, room)
  return ns.MarkerSlot.Set(s, status, { size = ICON, budget = GroupFinder.WordBudget(GroupFinder.BUDGET * room, ICON) })
end

-- The title, the region the slot follows and the title's room, or nil when a part is unreadable.
local function titleGeometry(row)
  local name, data, voice = vetted(row.Name, "table"), vetted(row.DataDisplay, "table"), vetted(row.VoiceChat, "table")
  if not (name and data and voice) then return nil end
  local listed, voiced = vetted(data:IsShown(), "boolean"), vetted(voice:IsShown(), "boolean")
  if listed == nil or voiced == nil then return nil end
  local g = { name = name, after = name, y = 0, room = listed and TITLE_ROOM or APPLIED_ROOM }
  if voiced then g.after, g.y, g.room = voice, VOICE_Y, g.room - VOICE_ROOM end
  return g
end

local function drawRow(row)
  if vetted(row, "table") == nil then return end
  local list = GroupFinder.Noted(row.resultID)
  local worst = GroupFinder.Worst(list, false)
  local g = worst and titleGeometry(row)
  if not g then return hide(rows, row) end
  local s = slotFor(rows, row)
  s.tex:SetPoint("LEFT", g.after, "RIGHT", NAME_GAP, g.y)
  local width = fill(s, worst, g.room)
  if GroupFinder.FitName(g.name, width + NAME_GAP, g.room) == nil then ns.MarkerSlot.Hide(s) end
end

local function addList(tooltip, resultID)
  local tip = vetted(tooltip, "table")
  if tip == nil then return end
  local list, total = GroupFinder.Noted(resultID)
  if #list == 0 then return end
  ns.NoteTooltip.AddGap(tip)
  GroupFinder.FillTooltip(tip, list, total)
  tip:Show()
end

-- The note of member memberIdx of applicant appID, or nil: an unreadable or odd ID, index or
-- name, a name without a key, no note.
local function noteFor(appID, memberIdx)
  local id, index = vetted(appID, "number"), vetted(memberIdx, "number")
  if id == nil or index == nil then return nil end
  local name = vetted((C_LFGList.GetApplicantMemberInfo(id, index)), "string")
  if name == nil then return nil end
  local key, full = Names.FromChatSender(name)
  if key == nil or not full then return nil end
  return ns.Rating.Note(key) -- the player's own note, else the guild's view (1.5.0, TASK-058)
end

-- Where Blizzard's update anchored the name and its room up to the right anchor, or nil when a
-- part is unreadable. The friend icon follows the leaver icon, or sits at x 7 alone.
local function applicantGeometry(member)
  local name, leaver, friend = vetted(member.Name, "table"), vetted(member.LeaverIcon, "table"),
    vetted(member.FriendIcon, "table")
  if not (name and leaver and friend) then return nil end
  local g = { name = name, rel = member, point = "LEFT", x = NAME_X, start = NAME_X }
  for _, icon in ipairs({ leaver, friend }) do
    local on = vetted(icon:IsShown(), "boolean")
    if on == nil then return nil end
    if on then
      local w = vetted(icon:GetWidth(), "number")
      if w == nil then return nil end
      g.rel, g.point, g.x, g.start = icon, "RIGHT", 0, g.start + w
    end
  end
  g.room = NAME_RIGHT - g.start
  return g
end

-- member is under the cursor.
local function focused(member)
  local foci = vetted(GetMouseFoci(), "table")
  if foci == nil then return false end
  for _, f in ipairs(foci) do
    if Guard.CanRead(f) and f == member then return true end
  end
  return false
end

-- The note block after Blizzard's lines, when Blizzard's OnEnter owned GameTooltip to member and
-- showed it (LFGList.lua:2254, 2390; it returns before both without a listing, :2239-2247).
local function addNote(member, note)
  local tip = GameTooltip
  if not (yes(tip:IsOwned(member)) and yes(tip:IsShown())) then return end
  ns.NoteTooltip.AddNoteBlock(tip, note, NOTE_LINES, NOTE_COLUMNS)
  tip:Show()
end

local enterHook = Guard.Safe(function(member)
  if GroupFinder.Paused() then return hideAll() end
  if vetted(member, "table") == nil then return end
  local parent = vetted(member:GetParent(), "table")
  local note = parent and noteFor(parent.applicantID, member.memberIdx)
  if note then addNote(member, note) end
end)

local function drawApplicant(member, appID, memberIdx)
  if vetted(member, "table") == nil then return end
  if not entered[member] then
    entered[member] = true
    member:HookScript("OnEnter", enterHook)
  end
  local note = noteFor(appID, memberIdx)
  local g = note and applicantGeometry(member)
  if not g then return hide(applicants, member) end
  local s = slotFor(applicants, member)
  s.tex:SetPoint("LEFT", g.rel, g.point, g.x, 0)
  local width = fill(s, note.status, g.room)
  g.name:SetPoint("LEFT", g.rel, g.point, g.x + width + NAME_GAP, 0)
  if focused(member) then addNote(member, note) end
end

local rowHook = Guard.Safe(function(row)
  if GroupFinder.Paused() then return hideAll() end
  drawRow(row)
end)

local tipHook = Guard.Safe(function(tooltip, resultID)
  if GroupFinder.Paused() then return hideAll() end
  addList(tooltip, resultID)
end)

local applicantHook = Guard.Safe(function(member, appID, memberIdx)
  if GroupFinder.Paused() then return hideAll() end
  drawApplicant(member, appID, memberIdx)
end)

local function activate()
  if type(LFGListSearchEntry_Update) ~= "function" then return false, "LFGListSearchEntry_Update" end
  if type(LFGListUtil_SetSearchEntryTooltip) ~= "function" then return false, "LFGListUtil_SetSearchEntryTooltip" end
  if type(LFGListApplicationViewer_UpdateApplicantMember) ~= "function" then
    return false, "LFGListApplicationViewer_UpdateApplicantMember"
  end
  hooksecurefunc("LFGListSearchEntry_Update", rowHook)
  hooksecurefunc("LFGListUtil_SetSearchEntryTooltip", tipHook)
  hooksecurefunc("LFGListApplicationViewer_UpdateApplicantMember", applicantHook)
  return true
end

ns.Init.Register("GroupFinderRetail", function()
  ns.Compat.Watch("GroupFinder Retail", "Blizzard_GroupFinder", activate)
end)
