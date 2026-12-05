local _, ns = ...

-- RecentAllies (TASK-036; SOC-002/003/004/005/006/008/009/011/016; DR-016; architecture 4.16): Recent
-- Allies as Lists surfaces. Init.Register("ListsRecentAllies") makes two watches at PLAYER_LOGIN:
--   the list  RecentAlliesFrame.List.ScrollBox on both clients, made by Blizzard_FriendsFrame's XML
--       (Mainline/FriendsFrame.xml:863-870, Camelot/FriendsFrame.xml:775-782) from Blizzard_RecentAllies'
--       template; none of these addons is load on demand, so Compat runs it at once
--   the card view  Retail only: SocialUIFrame.RecentAlliesList.ScrollBox, made in SocialUIFrame's
--       OnLoad when C_RecentAllies.IsSystemSupported (Blizzard_SocialUI, SocialUI.lua:296-303). Forever
--       is left out (PRD 3.16)
-- A missing frame or ScrollBox attaches nothing and leaves "<name> adapter off: <path> is missing".
-- Names (RecentAlliesDocumentation.lua:261-275): Forever characterData.fullName (the name the menu keys
-- by: UnitPopupShared.lua:42-50); Retail characterData.name and realmName, an empty realm meaning the
-- player's. The card's element is a tree node, so its name is read from row.elementData, which
-- Blizzard's Initialize sets to the node's data (Blizzard_RecentAlliesTemplates.lua:739-746). Each
-- level passes Guard.CanRead and a type check.
-- Placement (DR-016's two writes, both put back when the row shows no marker): the slot starts where
-- Name started (the list's Name at CharacterData's TOPLEFT: Templates.xml:130-139; the card's on
-- TextHolder: :330-334), its icon at Icons.SIZES.row, centred on the name line; Name's one TOPLEFT
-- anchor moves right by the slot and Lists.GAP; the interaction line's TOPLEFT, hung from Name's
-- BOTTOMLEFT (:167-174 on the list, :890-900 on the card), gets the opposite offset, so it stays
-- where Blizzard put it. Level, the dividers and Class hang from Name's right edge in a chain
-- (:140-166, :956-965) and move with it; the room keeps them inside the row:
--   list  min(Lists.BUDGET x Name.maxWidth (150), Class's right - left - its text + the shift
--       applied - GAP): Class's right edge is CharacterData's, so the class text is never cut by us
--   card  min(Lists.BUDGET x half of TextHolder's width (the name's share of the line, :924-925),
--       TextHolder's right - the right of Class or of the state icons when shown + the shift - GAP)
--   expanded card  (a text size above the default, :973-1028: Level hangs from Name's BOTTOMLEFT,
--       Class from Level to TextHolder's RIGHT, the line from Level's BOTTOMLEFT; owner, 2026-12-04:
--       the marker shows, the Level and Class row moving with the name) min(Lists.BUDGET x the
--       name's row less the state icons, TextHolder's right - the right of Name or of the state
--       icons, Class's width - its text; each + the shift - GAP). The line's counter-anchor is then
--       on Level (the same write: its TOPLEFT offset), so the line and Location stay put and the
--       interaction text is never narrowed by us
--   (the chain moves by the slot and GAP, so the free room pays for both)
-- Name's anchor is recorded the first time the row shows a noted player, before any write: Blizzard
-- never re-anchors it (:299-333, :854-1021). Every room call first checks that Name still holds what
-- we left on it (the record's anchor, shifted, within a float tolerance): a Name another addon
-- re-anchored since is the new baseline, and a Name with any other anchor gets no marker and no
-- write. The interaction line's anchor is read on each room call: the list's is fixed, the card's is
-- re-anchored on every initialize (:893-895), from Name or from Level by layout; a line still where
-- we left it is ours. A line hung from anything that does not move with Name (another addon; a Level
-- another addon moved off Name) gets no marker. Unmarking writes back only what still holds our write;
-- locked (the restriction: Lists.hideAll) it reads nothing and restores from the record; with only the
-- setting off it checks like any unmark.
-- Hover: Blizzard always shows its row tooltip at ANCHOR_RIGHT (:139-157, :1054-1064;
-- GetAppropriateTooltip is GameTooltip in game: FrameUtil.lua:318-320), so the core appends the note;
-- our own tooltip (where another addon hid Blizzard's) uses the same anchor and names the player in
-- the class colour of characterData.classID through C_CreatureInfo.GetClassInfo (listClass).
local Guard, Client, Icons, Lists = ns.Guard, ns.Client, ns.Icons, ns.Lists

local GAP = Lists.GAP
local ANCHOR = "ANCHOR_RIGHT" -- Blizzard's row tooltip (Templates.lua:148, :1060)
local CARD_NAME_SHARE = 0.5 -- the card's name gets up to half its text line (Templates.lua:924-925)
local TOLERANCE = 0.01 -- what the client keeps of an offset we wrote (float32)
local WEAK = { __mode = "k" }

local records = setmetatable({}, WEAK) -- [row] = Name's and the line's anchors as Blizzard set them, what we moved

-- v when it is readable and of Lua type kind, else nil.
local function vetted(v, kind)
  if not Guard.CanRead(v) or type(v) ~= kind then return nil end
  return v
end

local function near(a, b)
  return math.abs(a - b) <= TOLERANCE
end

-- The anchor named want among region's points: rel, relPoint, x, y, each vetted; nil when there is
-- none or a part is unreadable.
local function anchor(region, want)
  local n = vetted(region:GetNumPoints(), "number") or 0
  for i = 1, n do
    local point, rel, relPoint, x, y = region:GetPoint(i)
    if Guard.CanRead(point) and point == want then
      if not (vetted(rel, "table") and vetted(relPoint, "string") and vetted(x, "number") and vetted(y, "number")) then
        return nil
      end
      return rel, relPoint, x, y
    end
  end
end

-- Name's one TOPLEFT anchor, or nil when it has another point, a second one, or an unreadable part.
local function nameAnchor(name)
  if vetted(name:GetNumPoints(), "number") ~= 1 then return nil end
  return anchor(name, "TOPLEFT")
end

-- Whether Name still holds what we last left on it: the record's anchor, shifted by r.shift.
local function intact(r)
  local rel, relPoint, x, y = nameAnchor(r.name)
  return rel ~= nil and rawequal(rel, r.rel) and relPoint == r.relPoint and near(x, r.x + r.shift) and near(y, r.y)
end

-- Name's anchor as it is now becomes the record's (Blizzard's at first, another addon's after it moved
-- Name); false when Name is anchored any other way.
local function rebase(r)
  local rel, relPoint, x, y = nameAnchor(r.name)
  if rel == nil then return false end
  r.rel, r.relPoint, r.x, r.y, r.shift = rel, relPoint, x, y, 0
  return true
end

-- Whether the interaction line still hangs where place left it.
local function lineIntact(r)
  local rel, relPoint, x, y = anchor(r.line, "TOPLEFT")
  return rel ~= nil and rawequal(rel, r.lineRel) and relPoint == "BOTTOMLEFT" and near(x, r.ix - r.lineShift)
    and near(y, r.iy)
end

-- Whether rel moves with Name: Name itself (the list; the compact card), or the card's Level hung
-- from Name's BOTTOMLEFT (the expanded card, Templates.lua:1008-1020).
local function follows(r, rel)
  if rawequal(rel, r.name) then return true end
  if r.level == nil or not rawequal(rel, r.level) then return false end
  local levelRel, levelPoint = anchor(r.level, "TOPLEFT")
  return levelRel ~= nil and rawequal(levelRel, r.name) and levelPoint == "BOTTOMLEFT"
end

-- The interaction line as it is now: still ours, or Blizzard's (re)anchor, recorded (r.lineRel,
-- r.ix, r.iy) when it hangs from the BOTTOMLEFT of a region that moves with Name (r.hung).
local function notice(r)
  if r.lineMoved and lineIntact(r) then
    r.hung = follows(r, r.lineRel)
    return
  end
  local rel, relPoint, x, y = anchor(r.line, "TOPLEFT")
  r.lineMoved = false
  r.hung = rel ~= nil and relPoint == "BOTTOMLEFT" and follows(r, rel)
  if r.hung then r.lineRel, r.ix, r.iy = rel, x, y end
end

-- The row's record with Name and the line as they are now, or nil when Name is anchored any other way
-- (nothing is recorded for a row we never wrote). level: the card's Level, nil on the list.
local function recordOf(row, name, line, level)
  local r = records[row]
  if r == nil then
    r = { name = name, line = line, level = level, shift = 0, lineShift = 0, lineMoved = false }
    if not rebase(r) then return nil end
    records[row] = r
  elseif not intact(r) and not rebase(r) then
    return nil
  end
  notice(r)
  return r
end

local function foreverName(_, elementData)
  if not Guard.CanRead(elementData) or type(elementData) ~= "table" then return nil end
  local character = elementData.characterData
  if not Guard.CanRead(character) or type(character) ~= "table" then return nil end
  local fullName = character.fullName
  if not Guard.CanRead(fullName) or type(fullName) ~= "string" then return nil end
  return fullName
end
foreverName = Guard.Safe(foreverName)

local function retailName(_, elementData)
  if not Guard.CanRead(elementData) or type(elementData) ~= "table" then return nil end
  local character = elementData.characterData
  if not Guard.CanRead(character) or type(character) ~= "table" then return nil end
  local name = character.name
  if not Guard.CanRead(name) or type(name) ~= "string" then return nil end
  local realm = character.realmName
  if not Guard.CanRead(realm) or type(realm) ~= "string" then return nil end
  if realm == "" then return name end
  return name, realm
end
retailName = Guard.Safe(retailName)

local function cardName(row)
  if not Guard.CanRead(row) or type(row) ~= "table" then return nil end
  local data = row.elementData
  if not Guard.CanRead(data) or type(data) ~= "table" then return nil end
  return retailName(row, data)
end
cardName = Guard.Safe(cardName)

-- The class file for our own tooltip's name: characterData.classID through
-- C_CreatureInfo.GetClassInfo, as Blizzard colours the row (Templates.lua:321-327, :798-803); nil
-- (Highlight White) for anything missing, mistyped or secret. The client raises on a classID that
-- is no number (CreatureInfoDocumentation.lua:11-24), so it is never handed one.
local function listClass(_, elementData)
  if not Guard.CanRead(elementData) or type(elementData) ~= "table" then return nil end
  local character = elementData.characterData
  if not Guard.CanRead(character) or type(character) ~= "table" then return nil end
  local classID, creatureInfo = vetted(character.classID, "number"), vetted(C_CreatureInfo, "table")
  if classID == nil or creatureInfo == nil then return nil end
  local getClassInfo = vetted(creatureInfo.GetClassInfo, "function")
  if getClassInfo == nil then return nil end
  local info = vetted(getClassInfo(classID), "table")
  return info and vetted(info.classFile, "string")
end
listClass = Guard.Safe(listClass)

local function cardClass(row)
  if not Guard.CanRead(row) or type(row) ~= "table" then return nil end
  local data = row.elementData
  if not Guard.CanRead(data) or type(data) ~= "table" then return nil end
  return listClass(row, data)
end
cardClass = Guard.Safe(cardClass)

local function listRoom(row)
  local data = vetted(row.CharacterData, "table")
  if data == nil then return nil end
  local name, line, class = vetted(data.Name, "table"), vetted(data.MostRecentInteraction, "table"),
    vetted(data.Class, "table")
  if not (name and line and class) then return nil end
  local maxWidth = vetted(name.maxWidth, "number")
  local r = recordOf(row, name, line)
  if not (r and r.hung and maxWidth) then return nil end
  local left, right = vetted(class:GetLeft(), "number"), vetted(class:GetRight(), "number")
  local text = vetted(class:GetUnboundedStringWidth(), "number")
  if not (left and right and text) then return nil end
  return math.min(Lists.BUDGET * maxWidth, right - left - text + r.shift - GAP)
end

-- The expanded card's room (Templates.lua:973-1021): two rows move with the name, so the slot fits
-- both. Row 1 is Name and the state icons after it, up to TextHolder's right; row 2 is Level, then
-- Class ending at TextHolder's right, which the shift narrows (the class text is never cut by us).
-- Blizzard gives the name row 1 less the state icons, of which the slot takes at most Lists.BUDGET.
local function expandedRoom(r, left, right, class, state, shown)
  local nameRight, classLeft = vetted(r.name:GetRight(), "number"), vetted(class:GetLeft(), "number")
  local classRight, text = vetted(class:GetRight(), "number"), vetted(class:GetUnboundedStringWidth(), "number")
  if not (nameRight and classLeft and classRight and text) then return nil end
  local first, nameRoom = nameRight, right - left
  if shown then
    local stateRight = vetted(state:GetRight(), "number")
    if stateRight == nil then return nil end
    first = math.max(first, stateRight)
    nameRoom = nameRoom - (stateRight - nameRight)
  end
  return math.min(Lists.BUDGET * nameRoom, right - first + r.shift - GAP, classRight - classLeft - text + r.shift - GAP)
end

-- The status icon's size on the expanded card (owner, 2026-12-05): Icons.SIZES.row at the default text
-- scale, grown with the card's text. Blizzard scales its header font by SetFontHeight(base x scale)
-- (TextSizeManager.lua:52-61); the size is the height the card's Name font reads now (FontString:GetFont,
-- the second value), at most twice the default, and the default for a height that is unreadable or not
-- above it.
local function expandedSize(name)
  local _, height = name:GetFont()
  height = vetted(height, "number")
  if height == nil or not (height > Icons.SIZES.row) then return Icons.SIZES.row end
  return math.min(height, 2 * Icons.SIZES.row)
end

local function cardRoom(row)
  local name, line, level = vetted(row.Name, "table"), vetted(row.MostRecentInteraction, "table"), vetted(row.Level, "table")
  local holder, class, state = vetted(row.TextHolder, "table"), vetted(row.Class, "table"), vetted(row.StateDisplay, "table")
  if not (name and line and level and holder and class and state) then return nil end
  local r = recordOf(row, name, line, level)
  if not (r and r.hung) then return nil end
  local left, right = vetted(holder:GetLeft(), "number"), vetted(holder:GetRight(), "number")
  local last, shown = vetted(class:GetRight(), "number"), vetted(state:IsShown(), "boolean")
  if not (left and right and last) or shown == nil then return nil end
  if not rawequal(r.lineRel, name) then return expandedRoom(r, left, right, class, state, shown), expandedSize(name) end
  if shown then
    local stateRight = vetted(state:GetRight(), "number")
    if stateRight == nil then return nil end
    last = math.max(last, stateRight)
  end
  return math.min(Lists.BUDGET * CARD_NAME_SHARE * (right - left), right - last + r.shift - GAP)
end

-- marked: the slot where Name started, Name moved right by it and GAP, the line counter-anchored.
-- Unmarked: each write put back where it still holds ours; under the chat lock, from the record, reading nothing.
-- The record takes each write just before it is made, so a SetPoint the client refuses (Guard.Safe
-- swallows it) leaves a record of what may be on the frame: intact() and lineIntact() then tell.
local function place(row, slot, marked, width)
  local r = records[row]
  if marked then
    local shift = width + GAP
    slot.tex:SetPoint("LEFT", r.name, "LEFT", -shift, 0)
    r.shift = shift
    r.name:SetPoint("TOPLEFT", r.rel, r.relPoint, r.x + shift, r.y)
    r.lineShift, r.lineMoved = shift, true
    r.line:SetPoint("TOPLEFT", r.lineRel, "BOTTOMLEFT", r.ix - shift, r.iy)
    return
  end
  if r == nil then return end
  local locked = Guard.IsChatLocked() -- the lock reads nothing; the setting alone still lets us check
  if r.shift ~= 0 then
    if locked or intact(r) then r.name:SetPoint("TOPLEFT", r.rel, r.relPoint, r.x, r.y) end
    r.shift = 0
  end
  if r.lineMoved then
    if locked or lineIntact(r) then r.line:SetPoint("TOPLEFT", r.lineRel, "BOTTOMLEFT", r.ix, r.iy) end
    r.lineMoved = false
  end
end

local OPTS = { size = Icons.SIZES.row }
local FOREVER = { name = foreverName, class = listClass, anchor = ANCHOR, opts = OPTS, room = listRoom, place = place }
local RETAIL = { name = retailName, class = listClass, anchor = ANCHOR, opts = OPTS, room = listRoom, place = place }
local CARD = { name = cardName, class = cardClass, anchor = ANCHOR, opts = OPTS, room = cardRoom, place = place }

local function activateList()
  local frame = RecentAlliesFrame
  local list = type(frame) == "table" and frame.List or nil
  local box = type(list) == "table" and list.ScrollBox or nil
  if Lists.Attach("RecentAllies", box, Client.IS_FOREVER and FOREVER or RETAIL) then return true end
  return false, "RecentAlliesFrame.List.ScrollBox"
end

local function activateCard()
  local frame = SocialUIFrame
  local list = type(frame) == "table" and frame.RecentAlliesList or nil
  local box = type(list) == "table" and list.ScrollBox or nil
  if Lists.Attach("RecentAlliesCard", box, CARD) then return true end
  return false, "SocialUIFrame.RecentAlliesList.ScrollBox"
end

ns.Init.Register("ListsRecentAllies", function()
  ns.Compat.Watch("ListsRecentAllies", "Blizzard_FriendsFrame", activateList)
  if Client.IS_RETAIL then ns.Compat.Watch("ListsRecentAlliesCard", "Blizzard_SocialUI", activateCard) end
end)
