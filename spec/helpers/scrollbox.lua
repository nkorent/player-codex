-- ScrollBox list fakes after Blizzard_SharedXML (Forever 1.60.1; live 12.1.5 is the same for
-- every line cited, except that it drops the gamepad RefreshSmartNav calls):
--   ScrollBoxConstants                    Shared/Scroll/ScrollBox.lua:12-28
--   CreateIndexRangeDataProvider(size)    IndexRangeDataProvider.lua:1-77 (Enumerate yields
--                                         index, index; SetSize triggers OnSizeChanged)
--   CreateScrollBoxListLinearView(...)    ScrollBoxLinearView.lua:246-248; SetElementExtent,
--                                         SetElementInitializer (ScrollBoxListView.lua:496-507;
--                                         strict_safe: the client calls the initializer
--                                         through secureexecuterange, :421)
--   the WowScrollBoxList template         ScrollBox.xml:20-50, ScrollTemplates.xml:4-9: a
--                                         .ScrollTarget; Init(view) (ScrollBox.lua:51-96),
--                                         SetDataProvider(dp, retainScrollPosition)
--                                         (:703-716), the scroll offset and range (:154-194,
--                                         :296-334, :389-397)
--   ScrollUtil.InitScrollBoxListWithScrollBar  ScrollUtil.lua:85-139 (1:1 pairing)
-- An update keeps the scroll offset (or the top when nothing scrolls), shows the elements from
-- the one under the offset to the first past offset + height (ScrollBoxStride.lua:77-145),
-- releases every frame on a change (index elements are never recycled: ScrollBoxListView.lua:
-- 361-474) hidden with no points (FrameFactory.lua:12-40, Pools.lua:519-522), acquires each
-- from the pool (last released first) or CreateFrame(frameType, nil, ScrollTarget), sizes,
-- shows and lays it out, then calls the initializer through securecall. The row laid out
-- where a resting cursor is (the released row under it got OnLeave as it hid) is under the
-- cursor (IsMouseOver is a rect test) and holds fake.mouseFocus.
-- Not modelled: interpolation, drag, indents, factories, resetters, OnSizeChanged.
local M = {}

local function clamp(p) return math.max(0, math.min(1, p)) end

local function size(box)
  local dp = box.view and box.view.dataProvider
  return dp and dp:GetSize() or 0
end

local function extentOf(box)
  local view, n = box.view, size(box)
  if n == 0 then return 0 end
  return n * view.extent + (n - 1) * view.spacing + view.top + view.bottom
end

local function release(view, frame)
  for i, f in ipairs(view.frames) do
    if f == frame then table.remove(view.frames, i); break end
  end
  frame:Hide()
  frame:ClearAllPoints()
  frame.GetElementData, frame.GetElementDataIndex, frame.GetData = nil, nil, nil
  frame.ElementDataMatches, frame.GetOrderIndex = nil, nil
  view.pending[frame] = nil
  view.pool[#view.pool + 1] = frame
end

local function acquire(box, index, elementData)
  local view = box.view
  local frame = table.remove(view.pool)
  if not frame then frame = box._client.globals.CreateFrame(view.frameType, nil, box.ScrollTarget) end
  view.frames[#view.frames + 1] = frame
  frame:SetHeight(view.extent)
  frame.GetElementData = function() return elementData end
  frame.GetData = frame.GetElementData
  frame.GetElementDataIndex = function() return index end
  frame.ElementDataMatches = function(_, other) return other == elementData end
  frame.GetOrderIndex = function() return index end
  frame:Show()
  view.pending[frame] = view.initializer
end

-- The visible indices (ScrollBoxStride.lua:77-145, identical extents).
local function range(box)
  local view, n = box.view, size(box)
  local visible = box:GetVisibleExtent()
  if n == 0 or visible == 0 then return 0, 0 end
  local offset = math.floor(box:GetDerivedScrollOffset() + 0.5)
  local step = view.extent + view.spacing
  local intervals = math.floor(math.max(0, offset - view.top) / step)
  local first = 1 + intervals
  local reach = view.top + (1 + intervals) * step
  local last = first
  while last < n and reach < visible + offset do
    last = last + 1
    reach = reach + step
  end
  return first, math.min(last, n)
end

local function update(box, forceLayout)
  local view = box.view
  if not view or not view.dataProvider then return end
  local first, last = range(box)
  local changed = view.invalidated or first ~= view.first or last ~= view.last
  if not changed and not forceLayout then return end
  local cursorY -- the top of the row under a resting cursor, before the rows move
  if changed then
    for _, frame in ipairs(view.frames) do
      if frame.mouseOver then cursorY = frame.slotY end
    end
    view.first, view.last, view.invalidated = first, last, nil
    for i = #view.frames, 1, -1 do release(view, view.frames[i]) end
    if last > 0 then
      for index, elementData in view.dataProvider:Enumerate(first, last) do acquire(box, index, elementData) end
    end
  end
  local offset = view.top + (first - 1) * (view.extent + view.spacing)
  for i, frame in ipairs(view.frames) do
    local y = offset + (i - 1) * (view.extent + view.spacing) - box:GetDerivedScrollOffset()
    frame:SetPoint("TOPLEFT", box.ScrollTarget, "TOPLEFT", view.left, -y)
    frame:SetPoint("TOPRIGHT", box.ScrollTarget, "TOPRIGHT", 0, -y)
    frame.slotY = y
    -- IsMouseOver is a rect test: the row laid out where the cursor rests is under it, and the
    -- client's next mouse focus update hands it the focus (C side)
    if cursorY and cursorY >= y and cursorY < y + view.extent then
      frame.mouseOver = true
      box._client.mouseFocus = frame
    end
  end
  for _, frame in ipairs(view.frames) do
    local init = view.pending[frame]
    view.pending[frame] = nil
    if init then box._client.securecall(init, frame, frame:GetElementData()) end
  end
end

local function fullUpdate(box)
  local oldOffset = box:GetDerivedScrollOffset()
  box.extent = extentOf(box)
  local scrollRange = box:GetDerivedScrollRange()
  box.percentage = scrollRange > 0 and clamp(oldOffset / scrollRange) or 0
  update(box, true)
end

function M.TEMPLATE(w, fake)
  w.ScrollTarget = fake.newFrame("EventFrame", nil, w)
  w.ScrollTarget:SetSize(1, 1)
  -- the box anchors its target at its top, left to right (ScrollBox.lua:264-273); the fake
  -- folds the scroll offset into each row's own point (update), so the target's offset is 0
  w.ScrollTarget:SetPoint("TOPLEFT", w, "TOPLEFT", 0, 0)
  w.ScrollTarget:SetPoint("TOPRIGHT", w, "TOPRIGHT", 0, 0)
  w.percentage, w.extent = 0, 0
  function w:Init(view)
    if not view or type(view.SetScrollBox) ~= "function" or type(view.IsHorizontal) ~= "function" then
      error("ScrollBoxBaseMixin:SetView requires a ScrollBoxViewMixin-compatible view.", 2)
    end
    self.view = view
    view:SetScrollBox(self)
    self:ScrollToBegin()
  end
  function w:GetView() return self.view end
  function w:SetDataProvider(dp, retainScrollPosition)
    local view = self.view
    if not view then error("A view is required before assigning the data provider.", 2) end
    if dp == nil then error("SetDataProvider() dataProvider was nil. Call RemoveDataProvider() if this was your intent.", 2) end
    if view.initializer == nil then error("SetDataProvider() elementFactory was nil. Call SetElementFactory() before setting the data provider.", 2) end
    if view.dataProvider then view.dataProvider.onSizeChanged = nil end
    view.dataProvider, view.invalidated = dp, true
    dp.onSizeChanged = function() view.invalidated = true; fullUpdate(self) end
    fullUpdate(self)
    if not retainScrollPosition then self:ScrollToBegin() end
  end
  function w:GetDataProvider() return self.view and self.view.dataProvider end
  function w:GetFrames() return self.view.frames end
  function w:GetVisibleExtent() return math.floor(self:GetHeight() + 0.5) end
  function w:GetDerivedScrollRange() return math.max(0, self.extent - self:GetVisibleExtent()) end
  function w:GetDerivedScrollOffset() return self:GetDerivedScrollRange() * self.percentage end
  function w:GetScrollPercentage() return self.percentage end
  function w:SetScrollPercentage(p)
    self.percentage = clamp(p)
    update(self, false)
  end
  function w:ScrollToBegin() self:SetScrollPercentage(0) end
  function w:ScrollToEnd() self:SetScrollPercentage(1) end
end

-- The globals of one fake client.
function M.install(g, fake)
  g.ScrollBoxConstants = {
    UpdateQueued = false, UpdateImmediately = true, NoScrollInterpolation = true,
    RetainScrollPosition = true, DiscardScrollPosition = false,
  }

  g.CreateIndexRangeDataProvider = function(size)
    local dp = { size = math.max(0, size or 0) }
    function dp:GetSize() return self.size end
    function dp:Enumerate(b, e)
      local i, last = (b or 1) - 1, e or self.size
      return function()
        i = i + 1
        if i <= last then return i, i end
      end
    end
    function dp:SetSize(n)
      self.size = math.max(0, n)
      if self.onSizeChanged then self.onSizeChanged() end
    end
    return dp
  end

  g.CreateScrollBoxListLinearView = function(top, bottom, left, right, spacing)
    local view = {
      top = top or 0, bottom = bottom or 0, left = left or 0, right = right or 0, spacing = spacing or 0,
      frames = {}, pool = {}, pending = {},
    }
    function view:SetElementExtent(extent) self.extent = math.max(extent, 1) end
    function view:SetElementInitializer(frameType, initializer)
      fake.requireWrapped("ScrollBoxListView:SetElementInitializer", initializer)
      self.frameType, self.initializer = frameType, initializer
    end
    function view:GetFrames() return self.frames end
    function view:GetDataProvider() return self.dataProvider end
    function view:SetScrollBox(box) self.scrollBox = box end
    function view:IsHorizontal() return false end
    return view
  end

  g.ScrollUtil = g.ScrollUtil or {}
  g.ScrollUtil.InitScrollBoxListWithScrollBar = function(box, bar, view)
    if box.registeredScrollBar and box.registeredScrollBar ~= bar then
      error("ScrollUtil.RegisterScrollBoxWithScrollBar expected a 1:1 pairing, but this ScrollBox is already registered with another ScrollBar.", 2)
    end
    if bar.registeredScrollBox and bar.registeredScrollBox ~= box then
      error("ScrollUtil.RegisterScrollBoxWithScrollBar expected a 1:1 pairing, but this ScrollBar is already registered with another ScrollBox.", 2)
    end
    box.registeredScrollBar, bar.registeredScrollBox = bar, box
    box:Init(view)
  end
end

return M
