local _, ns = ...

-- The guild member list surface of Lists (TASK-037, DR-016, lists.md): CommunitiesFrame.MemberList's
-- ScrollBox (Blizzard_Communities, watched through Compat: CommunitiesMemberList.xml:338-343,
-- CommunitiesFrame.xml:467-472), the same list on both clients and for every club it shows.
--   The name: elementData.memberInfo.name (CommunitiesMemberList.lua:316-321), each level vetted.
--     Member data turns secret during chat-messaging lockdown (ClubDocumentation.lua:433-437,
--     611-615); the core's lock check comes first, and a secret value outside a lock gets nothing.
--   The view: told apart by the row's own layout, read when the row is initialized (after
--     Blizzard's Init: :1114-1129, which ends in UpdateNameFrame). In the roster view the name
--     frame's one anchor is LEFT on the class icon's RIGHT, 18 on (:1425-1426); in the compact
--     view, or on a row without a class icon, it is LEFT 4 on the row (:1427-1428, :1243-1246,
--     :1344-1353). A presence icon shown for a member on the mobile app sits 2 left of the name
--     frame (:1023-1030) and narrows the gap. The gap keeps CLEAR on each side; any other layout,
--     or an unreadable part, is a view this file cannot tell: no marker (the key stays for the
--     hover note).
--   The marker: the status icon alone (iconOnly) at Icons.SIZES.tooltip (13), centred in the gap,
--     or at 12 where the gap is 16 (a member on the mobile app: the owner's decision of
--     2026-12-04), as room() names it per row (DESIGN.md Player Lists). Nothing of Blizzard's is
--     written.
--   The hover: Blizzard's row tooltip is SetOwner(self) with no anchor named (:1169-1221), shown in
--     the roster view only for a cut text (:1170-1174), so the surface names no anchor and the
--     core's own tooltip takes its default. The class: memberInfo.classID through
--     C_CreatureInfo.GetClassInfo to its classFile, as Blizzard colours the row's name (:1009-1011).
local Guard, Icons, Lists = ns.Guard, ns.Icons, ns.Lists

local CLEAR = 2 -- at least 2 units clear of the class icon and of the name (DESIGN.md Player Lists)
local SIZE = Icons.SIZES.tooltip -- the icon's size (13): 18 - 2 * CLEAR = 14 is the room it has
local NARROW = SIZE - 1 -- 12: the size on a row whose gap is 16, where 12 + 2 * CLEAR fits and 13 does not
local WEAK = { __mode = "k" }

local spots = setmetatable({}, WEAK) -- [row] = { class = the class icon, x = the gap's centre past its right edge }

-- v when it is readable and of Lua type kind, else nil.
local function vetted(v, kind)
  if not Guard.CanRead(v) or type(v) ~= kind then return nil end
  return v
end

local function name(_, elementData)
  if not Guard.CanRead(elementData) or type(elementData) ~= "table" then return nil end
  local memberInfo = elementData.memberInfo
  if not Guard.CanRead(memberInfo) or type(memberInfo) ~= "table" then return nil end
  local memberName = memberInfo.name
  if not Guard.CanRead(memberName) or type(memberName) ~= "string" then return nil end
  return memberName
end
name = Guard.Safe(name)

local function class(_, elementData)
  if not Guard.CanRead(elementData) or type(elementData) ~= "table" then return nil end
  local memberInfo = elementData.memberInfo
  if not Guard.CanRead(memberInfo) or type(memberInfo) ~= "table" then return nil end
  local classID = vetted(memberInfo.classID, "number")
  local creatureInfo = vetted(C_CreatureInfo, "table")
  if classID == nil or creatureInfo == nil or type(creatureInfo.GetClassInfo) ~= "function" then return nil end
  local info = vetted(creatureInfo.GetClassInfo(classID), "table")
  return info and vetted(info.classFile, "string")
end
class = Guard.Safe(class)

-- How far the presence icon reaches left of the name frame (0 or less), or nil when it is not
-- where Blizzard puts it. Blizzard resets it to LEFT 0 for every member before it hides it (:1023,
-- :1031-1032), so a hidden icon reads 0 and needs no IsShown check.
local function presenceShift(frame)
  local icon = vetted(frame.PresenceIcon, "table")
  if icon == nil then return nil end
  local point, rel, _, offset = icon:GetPoint(1)
  if vetted(point, "string") ~= "LEFT" or not Guard.CanRead(rel) or not rawequal(rel, frame) then return nil end
  offset = vetted(offset, "number")
  if offset == nil then return nil end
  return math.min(0, offset)
end

-- The room the icon has in the gap between the class icon and the name frame, CLEAR kept on each
-- side, and NARROW as the icon's size where SIZE does not fit (nil: opts.size), as in the gap of a
-- member on the mobile app, 16; or nil when the row shows no such gap.
local function room(row)
  local class, frame = vetted(row.Class, "table"), vetted(row.NameFrame, "table")
  if not (class and frame) then return nil end
  local point, rel, relPoint, x = frame:GetPoint(1)
  if vetted(point, "string") ~= "LEFT" or not Guard.CanRead(rel) or not rawequal(rel, class)
    or vetted(relPoint, "string") ~= "RIGHT" then
    return nil
  end
  x = vetted(x, "number")
  if x == nil then return nil end
  local shift = presenceShift(frame)
  if shift == nil then return nil end
  local gap = x + shift
  spots[row] = { class = class, x = gap / 2 }
  local space = gap - 2 * CLEAR
  return space, space < SIZE and NARROW or nil
end

local function place(row, slot, marked)
  if not marked then return end
  local spot = spots[row]
  slot.tex:SetPoint("CENTER", spot.class, "RIGHT", spot.x, 0)
end

local GUILD = { name = name, class = class, opts = { size = SIZE, iconOnly = true }, room = room, place = place }

local function activate()
  local frame = vetted(CommunitiesFrame, "table")
  local list = frame and vetted(frame.MemberList, "table")
  if list and Lists.Attach("Guild", list.ScrollBox, GUILD) then return true end
  return false, "CommunitiesFrame.MemberList.ScrollBox"
end

ns.Init.Register("ListsGuild", function()
  ns.Compat.Watch("ListsGuild", "Blizzard_Communities", activate)
end)
