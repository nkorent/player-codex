local _, ns = ...

-- Lists (TASK-035; SOC-001..010/015/017/018; SAFE-009; DR-016; architecture 4.16): noted players'
-- markers in Blizzard's player lists, and their note on hover. One core for every list; a surface
-- file per list (Who.lua; Recent Allies and the guild list in TASK-036/037) names its ScrollBox,
-- reads its row's name and places the slot.
--   Lists.Paused() -> bool  the lock (asked first: SAFE-009), or "Show ratings in player lists"
--       not on (nil counts as off)
--   Lists.Attach(id, scrollBox, surface) -> ok  once per ScrollBox (a second call returns true and
--       does nothing): ScrollUtil.AddInitializedFrameCallback(scrollBox, onInit, owner, true)
--       (ScrollUtil.lua:21-30), owner a table of ours. false for an id that is no string, a
--       scrollBox that is unreadable or has no ForEachFrame / RegisterCallback, or a surface
--       without the fields below
--   Lists.Refresh()  paused: every slot hidden, every surface write put back, every row's player
--       forgotten and a tooltip of ours taken down, at once; otherwise visible rows redraw on Blizzard's next initialize (SOC-015).
--       Runs on Store.OnChange for listMarkers or a marker* setting, and on Guard.OnChange
--   Lists.BUDGET (0.4)  the most of the name's room a slot sharing it may take (DESIGN.md)
--   Lists.GAP (4)  between the name and the slot
--   Lists.WIDTH (268)  our own tooltip's width (DESIGN.md Player Lists: at most 268 wide)
-- The surface (the contract TASK-036 and TASK-037 build on):
--   name(row, elementData) -> name[, second]  the raw name, and the realm where the list gives it
--       apart; the surface vets every value it indexes, the core vets what comes back and keys it
--       with Names.FromParts (no second part on a surname client: no key)
--   opts = { size[, iconOnly] }  MarkerSlot.Set's options but the budget
--   room(row) -> number | nil[, size]  optional: the most the whole slot may take on this row, and
--       the icon's size on this row (default opts.size); nil or less than that size draws no marker
--       (the hover still notes). The word's budget is room less the icon and MarkerSlot.GAP while
--       the icon shows, else room
--   place(row, slot, marked[, width])  marked: anchor slot.tex and make the surface's writes for a
--       slot width wide; false: put them back, reading no game value. Called only for a row that
--       has a slot (one that never showed a marker was never written)
--   anchor  optional: the anchor Blizzard uses for the list's row tooltip (nil: "ANCHOR_RIGHT")
--   class(row, elementData) -> classFile | nil  optional: the row's class, for our tooltip's name
-- onInit gets two shapes (a fact of ScrollUtil.lua:21-30): the walk over the rows already shown
-- passes (row, elementData) (ScrollBoxListView.lua:150-159), the registry (owner, row,
-- elementData) (CallbackRegistry.lua:207-214). owners holds our owner tables; any other first
-- argument is the walk inside Attach, whose surface is `attaching`.
-- Each initialize redraws or hides the row's slot and replaces its player (SOC-006, -008). The
-- first time a row is seen it gets HookScript("OnEnter", hover) and HookScript("OnLeave", leave):
--   hover  the row's player's note (Store.Get at hover time): appended to Blizzard's tooltip when
--       GameTooltip is owned by the row and shown (NoteTooltip.AddNoteBlock(…, 4, 34), then Show to
--       resize); else, with GameTooltip hidden, a tooltip of ours (owner, 2026-12-04): owned by the
--       row at the surface's anchor, Lists.WIDTH wide, the name escaped in its class colour
--       (Highlight White without a readable class), wrapping, then the note block. A tooltip
--       another frame shows is left alone; an unnoted player gets nothing
--   leave  hides GameTooltip only when hover showed ours for this row and the row still owns it
-- A row initialized again in place (ScrollBoxListView.lua:449-457; no leave, no enter) while ours is
-- up for it: ours goes, and the player the row shows now gets theirs when the cursor is on the row.
-- The pause (the lock, or the setting off) takes our tooltip down at once without reading it.
-- Every entry point asks the lock first (onInit, hover, Refresh: Lists.Paused(); leave:
-- Guard.IsChatLocked(), so a tooltip of ours still goes with the setting off); paused, nothing
-- of the game is read. Every game value passes Guard.CanRead, then a type check. Our regions are
-- MarkerSlots and our per-row state lives in weak tables keyed by the row; nothing is written on
-- a Blizzard frame. ns.MarkerSlot and ns.NoteTooltip are read at call time (UI/ loads after
-- Integrations/).
local Lists = {}
ns.Lists = Lists

local Guard, Names, Store, Marker, Format = ns.Guard, ns.Names, ns.Store, ns.Marker, ns.Format

Lists.BUDGET = 0.4
Lists.GAP = 4
Lists.WIDTH = 268

local NOTE_LINES, NOTE_COLUMNS = 4, 34 -- the unit tooltip's note block (Tooltip.lua)
local ANCHOR = "ANCHOR_RIGHT" -- our tooltip's anchor on a surface that names none
local SETTINGS = { listMarkers = true, markerShowIcon = true, markerShowWord = true, markerWordSource = true,
  markerWords = true }
local WEAK = { __mode = "k" }

local attached = setmetatable({}, WEAK) -- [scrollBox] = true
local owners = {} -- [owner] = surface, one owner per attached ScrollBox
local slots = setmetatable({}, WEAK) -- [row] = its MarkerSlot
local surfaceOf = setmetatable({}, WEAK) -- [row] = the surface that made its slot
local current = setmetatable({}, WEAK) -- [row] = { key, name, class, surface }: the player it shows
local hooked = setmetatable({}, WEAK) -- [row] = true: OnEnter and OnLeave hooked
local shown = setmetatable({}, WEAK) -- [row] = true: the tooltip up is ours, shown for this row
local attaching -- the surface Attach is attaching while ScrollUtil walks the rows already shown
local subscribed = false

function Lists.Paused()
  return Guard.IsChatLocked() or Store.Setting("listMarkers") ~= true
end

-- Every slot hidden, every write put back, every row's player forgotten, a tooltip of ours taken
-- down (nothing else's: shown[] is ours only); no game value read, GameTooltip:Hide needs none.
-- Returns nothing: ForEachFrame stops at a true result (ScrollBoxListView.lua:152-155).
local function hideAll()
  local MarkerSlot = ns.MarkerSlot
  for row, slot in pairs(slots) do
    MarkerSlot.Hide(slot)
    surfaceOf[row].place(row, slot, false)
  end
  for row in pairs(current) do current[row] = nil end
  local ours = false
  for row in pairs(shown) do
    shown[row] = nil
    ours = true
  end
  if ours then GameTooltip:Hide() end
end

function Lists.Refresh()
  if Lists.Paused() then hideAll() end
end

local function onSetting(kind, name)
  if kind == "setting" and SETTINGS[name] then Lists.Refresh() end
end

local function onLock()
  Lists.Refresh()
end

-- v is a readable true.
local function yes(v)
  return Guard.CanRead(v) and v == true
end

local function hover(row)
  if Lists.Paused() then return end
  if not Guard.CanRead(row) then return end
  local who = current[row]
  if who == nil then return end
  local note = ns.Rating.Note(who.key) -- the player's own note, else the guild's view (1.5.0, TASK-058)
  if note == nil then return end
  local tip = GameTooltip
  local visible = yes(tip:IsShown())
  if visible and not yes(tip:IsOwned(row)) then
    shown[row] = nil -- another frame has it now: whatever ours was is gone
    return
  end
  if visible and shown[row] then return end -- ours is already up for this row, with its player's note
  if not visible then
    tip:SetOwner(row, who.surface.anchor or ANCHOR)
    tip:SetMinimumWidth(Lists.WIDTH)
    local r, g, b = Format.ClassColor(who.class)
    tip:AddLine(Format.Escape(who.name), r, g, b, true)
    shown[row] = true
  end
  ns.NoteTooltip.AddNoteBlock(tip, note.guildOnly and { status = note.status } or note, NOTE_LINES, NOTE_COLUMNS)
  ns.NoteTooltip.AddGuildBlock(tip, ns.Rating.Guild(who.key))
  tip:Show()
end
hover = Guard.Safe(hover)

local function leave(row)
  if Guard.IsChatLocked() then return end
  if not Guard.CanRead(row) or not shown[row] then return end
  shown[row] = nil
  if yes(GameTooltip:IsOwned(row)) then GameTooltip:Hide() end
end
leave = Guard.Safe(leave)

-- The player the row shows, { key, name, surface }, or nil: unreadable, no key, no second part.
-- name is as the list gives it, with "-" and the realm where the list gives that apart.
local function whoOf(surface, row, elementData)
  if not Guard.CanRead(elementData) or type(elementData) ~= "table" then return nil end
  local name, second = surface.name(row, elementData)
  if not Guard.CanRead(name) or not Guard.CanRead(second) then return nil end
  local key, full = Names.FromParts(name, second)
  if not full then return nil end
  if type(second) == "string" then name = name .. "-" .. second end
  return { key = key, name = name, surface = surface }
end

-- The row's class file from the surface, or nil.
local function classOf(surface, row, elementData)
  if surface.class == nil then return nil end
  local class = surface.class(row, elementData)
  if not Guard.CanRead(class) or type(class) ~= "string" then return nil end
  return class
end

-- MarkerSlot's options for this row, or nil when the surface leaves the slot no room. The icon is
-- the size room(row) names for this row, else opts.size. With a room, the word is never cut beside
-- the icon (MarkerSlot wholeWord).
local function optsFor(surface, row)
  local opts = surface.opts
  if surface.room == nil then return { size = opts.size, iconOnly = opts.iconOnly } end
  local room, size = surface.room(row)
  size = size or opts.size
  if room == nil or room < size then return nil end
  local budget = room
  if Marker.ShowIcon() then budget = room - size - ns.MarkerSlot.GAP end
  -- wholeWord (owner, 2026-12-05): with the icon on, a word that cannot show whole in the budget is
  -- not cut beside a cut name; the icon shows alone and the room stays with the name
  return { size = size, budget = budget, iconOnly = opts.iconOnly, wholeWord = true }
end

local function draw(surface, row, elementData)
  if not Guard.CanRead(row) or type(row) ~= "table" or type(row.HookScript) ~= "function" then return end
  if not hooked[row] then
    hooked[row] = true
    row:HookScript("OnEnter", hover)
    row:HookScript("OnLeave", leave)
  end
  local who = whoOf(surface, row, elementData)
  current[row] = who
  if shown[row] then
    -- initialized again in place (ScrollBoxListView.lua:449-457) with our tooltip up: it showed the
    -- player the row had; it goes, and the player the row has now gets theirs under the cursor
    leave(row)
    if yes(row:IsMouseOver()) then hover(row) end
  end
  local note = who and ns.Rating.Note(who.key)
  if note then who.class = classOf(surface, row, elementData) end
  local opts = note and optsFor(surface, row)
  local MarkerSlot, slot = ns.MarkerSlot, slots[row]
  if not opts then
    if slot then
      MarkerSlot.Hide(slot)
      surface.place(row, slot, false)
    end
    return
  end
  if slot == nil then
    slot = MarkerSlot.New(row)
    slots[row], surfaceOf[row] = slot, surface
  end
  surface.place(row, slot, true, MarkerSlot.Set(slot, note.status, opts))
end

-- The (surface, row, elementData) of an onInit call: (owner, row, elementData) from the registry, or
-- (row, elementData) from the walk inside Attach; nil when it is neither of ours.
local function shapeOf(first, second, third)
  local surface = owners[first]
  if surface ~= nil then return surface, second, third end
  if attaching ~= nil then return attaching, first, second end
  return nil
end

local function onInit(ownerOrRow, second, third)
  if Lists.Paused() then
    hideAll()
    return
  end
  if not Guard.CanRead(ownerOrRow) then return end
  local surface, row, elementData = shapeOf(ownerOrRow, second, third)
  if surface == nil then return end
  draw(surface, row, elementData)
end
onInit = Guard.Safe(onInit)

-- v is nil or of Lua type kind.
local function optional(v, kind)
  return v == nil or type(v) == kind
end

function Lists.Attach(id, scrollBox, surface)
  if type(id) ~= "string" or not Guard.CanRead(scrollBox) or type(scrollBox) ~= "table"
    or type(scrollBox.ForEachFrame) ~= "function" or type(scrollBox.RegisterCallback) ~= "function" then
    return false
  end
  if type(surface) ~= "table" or type(surface.name) ~= "function" or type(surface.place) ~= "function"
    or type(surface.opts) ~= "table" or not optional(surface.room, "function")
    or not optional(surface.class, "function") or not optional(surface.anchor, "string") then
    return false
  end
  if attached[scrollBox] then return true end
  if not subscribed then
    subscribed = true
    Store.OnChange(onSetting)
    Guard.OnChange(onLock)
  end
  local owner = { id = id }
  owners[owner] = surface
  attaching = surface
  ScrollUtil.AddInitializedFrameCallback(scrollBox, onInit, owner, true)
  attaching = nil
  attached[scrollBox] = true
  return true
end
