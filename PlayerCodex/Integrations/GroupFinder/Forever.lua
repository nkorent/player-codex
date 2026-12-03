local _, ns = ...

-- The Group Finder on Forever (DR-014, group-finder.md; LFG-016..021): markers on the browse rows
-- of Blizzard_GroupFinder_VanillaStyle and our tooltip beside Blizzard's group tooltip.
-- Init.Register("GroupFinderForever"): at PLAYER_LOGIN Compat.Watch runs activate once that
-- LoadOnDemand addon is loaded. activate checks the two functions and the tooltip frame first; one
-- missing gives false, <its name> and no hook. Else three hooks: a post-hook on the row update
-- (rowHook), one on the tooltip update (tipHook) and the tooltip's OnHide (hideHook).
-- rowHook, tipHook, hideHook and placeHook are Guard.Safe wrappers made here; each asks
-- GroupFinder.Paused() first and, paused, hides every region of ours and reads nothing (see ActivityName).
-- Rows: our regions sit in slots[row] (weak keys, never a field on a Blizzard frame), made on the
-- first noted listing, filled or hidden on each update. The slot starts where Blizzard put the
-- name (the row's own offset keys): the leader's MarkerSlot, then "+" (member's hue, MarkerSlot's
-- font) and a MarkerSlot for Worst(list, true), icons at SIZES.row, within BUDGET of the name's
-- room (NameMaxWidth less the shown icons, as Blizzard counts them). The name is re-anchored from
-- those keys, slot + NAME_GAP further right (same result however often it runs), narrowed only by
-- FitName. ActivityName (the line under the name, anchored to the name's BOTTOMLEFT: Browse.xml:187-190;
-- the second Blizzard region we touch, re-anchor only) is counter-anchored by the slot's width so it
-- stays where Blizzard puts it. Blizzard never re-anchors it, so whenever our slot is hidden (nobody
-- noted, anything unreadable, lfgNotes off, paused) it is put back at 0, -2 from the slot's own
-- record of what it set: no game value is read for that, so it is safe while paused. A row we never
-- drew a slot on is never touched. Nobody noted, or anything unreadable: our slot hidden,
-- Blizzard's layout left alone.
-- Tooltip: PlayerCodexGroupTooltip (GameTooltipTemplate, made on first need), owned by Blizzard's,
-- 268 wide, shown under it at once; Blizzard anchors its own only after the update returns
-- (Blizzard_LFGVanilla_Browse.lua:534-536), so placeHook, next frame, picks the first spot that
-- fits: under it, right of it, left of it, else under it, clamped to the screen.
-- ns.MarkerSlot and ns.NoteTooltip (UI/ loads after Integrations/) are read at call time.
local Guard, Icons, GroupFinder = ns.Guard, ns.Icons, ns.GroupFinder

local ROW_ICON = Icons.SIZES.row -- 16: DESIGN.md, Forever's Group Finder row slots
local NAME_GAP = GroupFinder.NAME_GAP -- between the slot and the name
local ACTIVITY_GAP = -2 -- ActivityName's y below the name (Browse.xml:190)
local NAME_HALF = 7 -- half the name's height (14: Blizzard_LFGVanilla_Browse.xml:156): the line's middle
local DISCORD_GAP, NEW_PLAYER_GAP = 4, 1 -- what Blizzard counts beside each icon (Browse.lua:465, 483)
local WIDTH = 268 -- DESIGN.md: the tooltip is at most 268 wide
local TIP_GAP = 2 -- between Blizzard's tooltip and ours

local slots = setmetatable({}, { __mode = "k" }) -- [row] = { lead, plus, member }
local tip -- PlayerCodexGroupTooltip, made on the first noted listing
local blizzard -- LFGBrowseSearchEntryTooltip (activate)
local pending = false -- a placement is queued for the next frame
local where = "below" -- the spot placeTip chose last: "below", "right" or "left"

-- v when it is a readable number / a readable table, else nil.
local function number(v)
  if not Guard.CanRead(v) or type(v) ~= "number" then return nil end
  return v
end
local function frame(v)
  if not Guard.CanRead(v) or type(v) ~= "table" then return nil end
  return v
end
-- r is shown (a readable true).
local function shown(r)
  local v = r:IsShown()
  return Guard.CanRead(v) and v == true
end

-- ActivityName under the name, shift to the left of where the name is now (our slot moved the name
-- right by shift): 0 puts it where Blizzard anchors it. Both regions were vetted when drawn.
local function anchorActivity(s, shift)
  s.activity:SetPoint("TOPLEFT", s.name, "BOTTOMLEFT", -shift, ACTIVITY_GAP)
  s.shift = shift
end

local function hideSlot(s)
  local MarkerSlot = ns.MarkerSlot
  MarkerSlot.Hide(s.lead)
  s.plus:Hide()
  MarkerSlot.Hide(s.member)
  if s.shift ~= 0 then anchorActivity(s, 0) end
end

local function hideTip()
  pending = false
  if tip then tip:Hide() end
end

local function hideAll()
  for _, s in pairs(slots) do hideSlot(s) end
  hideTip()
end

local function slotFor(row)
  local s = slots[row]
  if s == nil then
    local MarkerSlot = ns.MarkerSlot
    s = { lead = MarkerSlot.New(row), plus = row:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall"),
      member = MarkerSlot.New(row), shift = 0 } -- shift: how far ActivityName is counter-anchored
    s.plus:SetText("+")
    s.plus:Hide()
    slots[row] = s
  end
  return s
end

-- Where Blizzard's update put the name and the room it allows it (Browse.lua:388, 398,
-- 459-491), or nil when any part is unreadable.
local function geometry(row)
  local icon, name, room = frame(row.PartyIcon), frame(row.Name), number(row.NameMaxWidth)
  local activity = frame(row.ActivityName)
  if icon == nil or name == nil or room == nil or activity == nil then return nil end
  local g = { icon = icon, name = name, activity = activity }
  if shown(icon) then
    g.point, g.x, g.y = "TOPRIGHT", number(row.NameGroupOffsetX), number(row.NameGroupOffsetY)
  else
    g.point, g.x, g.y = "TOPLEFT", number(row.NameSoloOffsetX), number(row.NameSoloOffsetY)
  end
  if g.x == nil or g.y == nil then return nil end
  for _, side in ipairs({ { row.DiscordIcon, DISCORD_GAP }, { row.NewPlayerFriendlyIcon, NEW_PLAYER_GAP } }) do
    local r = frame(side[1])
    if r and shown(r) then
      local w = number(r:GetWidth())
      if w == nil then return nil end
      room = room - w - side[2]
    end
  end
  g.room = room
  return g
end

local function place(r, g, x)
  r:SetPoint("LEFT", g.icon, g.point, x, g.y - NAME_HALF)
end

-- The slot's parts from g.x on; returns its width.
local function fill(s, g, lead, member)
  local MarkerSlot = ns.MarkerSlot
  local GAP = MarkerSlot.GAP -- between the parts of a slot
  local budget = GroupFinder.BUDGET * g.room
  local plus = s.plus:GetStringWidth()
  local width = 0
  if lead then
    local reserve = member and GAP + plus + GAP + ROW_ICON or 0 -- "+" and an icon at the least
    place(s.lead.tex, g, g.x)
    width = MarkerSlot.Set(s.lead, lead, { size = ROW_ICON, budget = GroupFinder.WordBudget(budget - reserve, ROW_ICON) })
  else
    MarkerSlot.Hide(s.lead)
  end
  if member then
    if lead then width = width + GAP end
    place(s.plus, g, g.x + width)
    s.plus:SetTextColor(Icons.TextColor(member))
    s.plus:Show()
    width = width + plus + GAP
    place(s.member.tex, g, g.x + width)
    width = width + MarkerSlot.Set(s.member, member, { size = ROW_ICON, budget = GroupFinder.WordBudget(budget - width, ROW_ICON) })
  else
    s.plus:Hide()
    MarkerSlot.Hide(s.member)
  end
  return width
end

local function drawRow(row)
  if frame(row) == nil then return end
  local list = GroupFinder.Noted(row.resultID)
  local s = slots[row]
  local first = list[1]
  local lead = first and first.isLeader and first.note.status or nil
  local member = GroupFinder.Worst(list, true)
  local g = (lead or member) and geometry(row)
  if not g then
    if s then hideSlot(s) end
    return
  end
  s = s or slotFor(row)
  local width = fill(s, g, lead, member) + NAME_GAP
  if GroupFinder.FitName(g.name, width, g.room) == nil then return hideSlot(s) end
  g.name:SetPoint("TOPLEFT", g.icon, g.point, g.x + width, g.y)
  s.activity, s.name = g.activity, g.name
  anchorActivity(s, width)
end

local placeHook

-- Ours at a spot beside Blizzard's tooltip (anchored to it: it follows Blizzard's).
local function anchor()
  tip:ClearAllPoints()
  if where == "right" then
    tip:SetPoint("TOPLEFT", blizzard, "TOPRIGHT", TIP_GAP, 0)
  elseif where == "left" then
    tip:SetPoint("TOPRIGHT", blizzard, "TOPLEFT", -TIP_GAP, 0)
  else
    tip:SetPoint("TOPLEFT", blizzard, "BOTTOMLEFT", 0, -TIP_GAP)
  end
end

local function showTip(resultID)
  local list, total = GroupFinder.Noted(resultID)
  if #list == 0 then return hideTip() end
  if tip == nil then
    tip = CreateFrame("GameTooltip", "PlayerCodexGroupTooltip", UIParent, "GameTooltipTemplate")
    tip:SetFrameStrata("TOOLTIP")
    tip:SetClampedToScreen(true)
    tip:Hide()
  end
  if not tip:IsShown() then where = "below" end -- a refresh keeps the spot it has
  tip:SetOwner(blizzard, "ANCHOR_NONE")
  tip:SetMinimumWidth(WIDTH)
  GroupFinder.FillTooltip(tip, list, total)
  anchor()
  tip:Show()
  if not pending then
    pending = true
    C_Timer.After(0, placeHook)
  end
end

-- The first spot where our tooltip fits fully on the screen (LFG-020); "below" when none
-- does or a size or position is unreadable (then clamped to the screen). Blizzard's tooltip is
-- clamped to the screen (Browse.xml:361), so its left is at least 0 and its top at most the
-- screen's height: only the far edges are asked.
local function spot()
  local l, r, t, b = number(blizzard:GetLeft()), number(blizzard:GetRight()), number(blizzard:GetTop()),
    number(blizzard:GetBottom())
  local w, h, sw = number(tip:GetWidth()), number(tip:GetHeight()), number(UIParent:GetWidth())
  if not (l and r and t and b and w and h and sw) then return "below" end
  if b - TIP_GAP - h >= 0 and l + w <= sw then return "below" end
  if t - h >= 0 and r + TIP_GAP + w <= sw then return "right" end
  if t - h >= 0 and l - TIP_GAP - w >= 0 then return "left" end
  return "below"
end

local function placeTip()
  if not pending then return end
  pending = false
  where = spot()
  anchor()
end

local rowHook = Guard.Safe(function(row)
  if GroupFinder.Paused() then return hideAll() end
  drawRow(row)
end)

local tipHook = Guard.Safe(function(_, resultID)
  if GroupFinder.Paused() then return hideAll() end
  showTip(resultID)
end)

local hideHook = Guard.Safe(function()
  if GroupFinder.Paused() then return hideAll() end
  hideTip()
end)

placeHook = Guard.Safe(function()
  if GroupFinder.Paused() then return hideAll() end
  placeTip()
end)

local function activate()
  local update, show, frameTip = LFGBrowseSearchEntry_Update, LFGBrowseSearchEntryTooltip_UpdateAndShow,
    LFGBrowseSearchEntryTooltip
  if type(update) ~= "function" then return false, "LFGBrowseSearchEntry_Update" end
  if type(show) ~= "function" then return false, "LFGBrowseSearchEntryTooltip_UpdateAndShow" end
  if type(frameTip) ~= "table" or type(frameTip.HookScript) ~= "function" then
    return false, "LFGBrowseSearchEntryTooltip"
  end
  blizzard = frameTip
  hooksecurefunc("LFGBrowseSearchEntry_Update", rowHook)
  hooksecurefunc("LFGBrowseSearchEntryTooltip_UpdateAndShow", tipHook)
  frameTip:HookScript("OnHide", hideHook)
  return true
end

ns.Init.Register("GroupFinderForever", function()
  ns.Compat.Watch("GroupFinder", "Blizzard_GroupFinder_VanillaStyle", activate)
end)
