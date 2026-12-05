local _, ns = ...

-- Who (TASK-035; SOC-002/012/013/017; DR-016; architecture 4.16): the /who list as a Lists surface.
-- Init.Register("ListsWho"): at PLAYER_LOGIN Compat.Watch runs the client's activation once its
-- Blizzard addon is loaded (at once when it already is), and Lists.Attach attaches the ScrollBox
-- once. A missing frame or ScrollBox attaches nothing and leaves the debug note
-- "ListsWho adapter off: <path> is missing".
--   Forever  LFGWhoListFrame.ScrollBox, in Blizzard_GroupFinder_VanillaStyle (load on demand; it
--       shares the addon with the Group Finder files). Name spans the row from TOPLEFT 10, -8 to
--       its RIGHT, the invite button 36 wide at RIGHT -20 over its end (WhoList.xml:12-17, 56-60),
--       hidden on the player's own row (WhoList.lua:94-95). The slot sits GAP after the name's
--       text (Name's left + GetStringWidth() + GAP), centred on the name line, its icon at
--       Icons.SIZES.row; its room is the smaller of Lists.BUDGET of the name's width and the room
--       up to GAP before the invite button (the name's right end when the button is hidden). The
--       row is laid out before its initializer (ScrollUtil.lua:17-19). Nothing of Blizzard's is
--       written
--   Retail  WhoFrame.ScrollBox (Blizzard_FriendsFrame). Name is 106 wide at LEFT 6, and Variable
--       hangs from its RIGHT +5 (FriendsFrame.xml:388-397); Blizzard never re-anchors it
--       (FriendsFrame.lua:1019-1058). The slot sits where Name started, its icon at
--       Icons.SIZES.tooltip, its room Lists.BUDGET of Name's width. Name's one LEFT anchor and
--       its width are recorded the first time the row shows a noted player, before any write of
--       ours; Name then moves right by the slot and GAP and narrows by as much, so its right edge
--       and Variable stay, and both are put back from the record when the row shows nobody noted.
--       Every draw first checks that Name still holds what we left on it; one that another addon
--       re-anchored or resized since is the row's new record, and a Name with another anchor
--       (another addon moved it) or an unreadable one gets no marker and no write, nor a restore.
--       Locked (the restriction), the unmark reads nothing and puts the record back as it is; with only the
--       setting off it checks first, like any unmark. These
--       are the task's only writes to Blizzard regions (DR-016)
-- Both rows show Blizzard's tooltip at ANCHOR_LEFT, only when a text is cut (WhoList.lua:31-39,
-- 84-92; FriendsFrame.lua:1038-1046, 2191-2199): our own tooltip uses the same anchor. The name is
-- elementData.info.fullName and the class info.filename (FriendListDocumentation.lua:685-699),
-- each level through Guard.CanRead and a type check.
local Guard, Client, Icons, Lists = ns.Guard, ns.Client, ns.Icons, ns.Lists

local GAP = Lists.GAP -- between the name and the slot, and between the slot and the invite button
local ANCHOR = "ANCHOR_LEFT" -- Blizzard's row tooltip (WhoList.lua:33, FriendsFrame.lua:2193)
local TOLERANCE = 0.001 -- what the client keeps of a number we wrote (float32)
local WEAK = { __mode = "k" }

local spots = setmetatable({}, WEAK) -- Forever: [row] = { name = Name, x = the slot's offset from Name's left }
local records = setmetatable({}, WEAK) -- Retail: [row] = Name's anchor and width as Blizzard set them, .moved

-- v when it is readable and of Lua type kind, else nil.
local function vetted(v, kind)
  if not Guard.CanRead(v) or type(v) ~= kind then return nil end
  return v
end

-- The row's info table, or nil.
local function infoOf(elementData)
  if not Guard.CanRead(elementData) or type(elementData) ~= "table" then return nil end
  local info = elementData.info
  if not Guard.CanRead(info) or type(info) ~= "table" then return nil end
  return info
end

local function name(_, elementData)
  local info = infoOf(elementData)
  if info == nil then return nil end
  local fullName = info.fullName
  if not Guard.CanRead(fullName) or type(fullName) ~= "string" then return nil end
  return fullName
end
name = Guard.Safe(name)

local function class(_, elementData)
  local info = infoOf(elementData)
  if info == nil then return nil end
  return vetted(info.filename, "string")
end
class = Guard.Safe(class)

local function foreverRoom(row)
  local fs, invite = vetted(row.Name, "table"), vetted(row.InviteButton, "table")
  if not (fs and invite) then return nil end
  local left, right = vetted(fs:GetLeft(), "number"), vetted(fs:GetRight(), "number")
  local text, shown = vetted(fs:GetStringWidth(), "number"), vetted(invite:IsShown(), "boolean")
  if not (left and right and text) or shown == nil then return nil end
  local stop = right
  if shown then
    stop = vetted(invite:GetLeft(), "number")
    if stop == nil then return nil end
    stop = stop - GAP
  end
  local x = text + GAP
  spots[row] = { name = fs, x = x }
  return math.min(Lists.BUDGET * (right - left), stop - left - x)
end

local function foreverPlace(row, slot, marked)
  if not marked then return end
  local spot = spots[row]
  slot.tex:SetPoint("LEFT", spot.name, "LEFT", spot.x, 0)
end

-- Name's one LEFT anchor and its width as they are now, or nil when a part is unreadable.
local function record(row)
  local fs = vetted(row.Name, "table")
  if fs == nil or vetted(fs:GetNumPoints(), "number") ~= 1 then return nil end
  local point, rel, relPoint, x, y = fs:GetPoint(1)
  local width = vetted(fs:GetWidth(), "number")
  if vetted(point, "string") ~= "LEFT" or not vetted(rel, "table") or not vetted(relPoint, "string")
    or not vetted(x, "number") or not vetted(y, "number") or width == nil then
    return nil
  end
  return { name = fs, rel = rel, relPoint = relPoint, x = x, y = y, width = width, moved = false }
end

local function near(a, b)
  return type(a) == "number" and math.abs(a - b) <= TOLERANCE
end

-- Whether Name still holds what we last left on it: the record's anchor and width, shifted by what
-- our last write took when moved. Another addon that re-anchored or resized it since says no.
local function intact(r)
  local fs, shift = r.name, r.moved and r.shift or 0
  if vetted(fs:GetNumPoints(), "number") ~= 1 then return false end
  local point, rel, relPoint, x, y = fs:GetPoint(1)
  local width = vetted(fs:GetWidth(), "number")
  return vetted(point, "string") == "LEFT" and vetted(rel, "table") == r.rel and vetted(relPoint, "string") == r.relPoint
    and near(vetted(x, "number"), r.x + shift) and near(vetted(y, "number"), r.y)
    and near(width, r.width - shift)
end

-- The row's record, taken from Name as it is when there is none or when Name is no longer what we
-- left on it (the other addon's layout is the new baseline, whether or not it suits us); nil when it
-- is unreadable or anchored any other way.
local function recordOf(row)
  local r = records[row]
  if r ~= nil and intact(r) then return r end
  r = record(row)
  records[row] = r
  return r
end

local function retailRoom(row)
  local r = recordOf(row)
  if r == nil then return nil end
  return Lists.BUDGET * r.width
end

-- Unmarking reads nothing under the chat lock (the restriction: Lists.hideAll); otherwise, with the
-- setting off too, it checks first that the row is still ours to put back.
local function retailPlace(row, slot, marked, width)
  local r = records[row]
  if marked then
    r.shift = width + GAP
    slot.tex:SetPoint("LEFT", r.rel, r.relPoint, r.x, r.y)
    r.name:SetPoint("LEFT", r.rel, r.relPoint, r.x + r.shift, r.y)
    r.name:SetWidth(r.width - r.shift)
    r.moved = true
  elseif r and r.moved then
    if not Guard.IsChatLocked() and not intact(r) then
      records[row] = nil
      return
    end
    r.name:SetPoint("LEFT", r.rel, r.relPoint, r.x, r.y)
    r.name:SetWidth(r.width)
    r.moved = false
  end
end

local FOREVER = { name = name, class = class, anchor = ANCHOR, opts = { size = Icons.SIZES.row }, room = foreverRoom,
  place = foreverPlace }
local RETAIL = { name = name, class = class, anchor = ANCHOR, opts = { size = Icons.SIZES.tooltip }, room = retailRoom,
  place = retailPlace }

local function attach(path, frame, surface)
  local box = type(frame) == "table" and frame.ScrollBox or nil
  if Lists.Attach("Who", box, surface) then return true end
  return false, path
end

local function activateForever()
  return attach("LFGWhoListFrame.ScrollBox", LFGWhoListFrame, FOREVER)
end

local function activateRetail()
  return attach("WhoFrame.ScrollBox", WhoFrame, RETAIL)
end

ns.Init.Register("ListsWho", function()
  if Client.IS_FOREVER then
    ns.Compat.Watch("ListsWho", "Blizzard_GroupFinder_VanillaStyle", activateForever)
  elseif Client.IS_RETAIL then
    ns.Compat.Watch("ListsWho", "Blizzard_FriendsFrame", activateRetail)
  end
end)
