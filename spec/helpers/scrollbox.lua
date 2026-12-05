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
-- TASK-035 (DR-016), the frame callbacks; Forever and live are the same for each line cited:
--   the box's callback registry          Blizzard_SharedXMLBase/CallbackRegistry.lua:112-142
--                                         (RegisterCallback: the event a string, the func a
--                                         function, else it raises; a nil owner gets an id, a
--                                         numeric one raises; one callback per owner per event)
--                                         and :184-223 (TriggerEvent: securecallfunction(func,
--                                         owner, ...) for each, so one error stops no other)
--   OnInitializedFrame                    ScrollBoxListView.lua:397-411 (right after the row's
--                                         initializer, with the row and its element data),
--                                         re-triggered by the box: ScrollBox.lua:583, 743-745
--   box:ForEachFrame(func)                ScrollBox.lua:594-596, ScrollBoxListView.lua:150-159:
--                                         func(row, row:GetElementData()) per shown row in
--                                         order; it stops at the first true result and returns it
--   ScrollUtil.AddInitializedFrameCallback(box, callback, owner, iterateExisting)
--                                         ScrollUtil.lua:21-30: with iterateExisting,
--                                         box:ForEachFrame(callback) first (so the callback gets
--                                         (row, elementData)), then the registry calls it as
--                                         (owner, row, elementData) after each initialize.
--                                         strict_safe checks the callback (the game calls it)
--   scrollbox.TEMPLATE_TYPES[template] = frame type  rows of a template are made as
--                                         CreateFrame(type, nil, ScrollTarget, template)
--                                         (SetElementInitializer(frameTemplateOrFrameType, ...):
--                                         ScrollBoxListView.lua:496-507)
--   scrollbox.setInitializer(view, templateOrType, fn)  Blizzard's own initializer (not checked)
--   scrollbox.list(elements)              CreateDataProvider + Insert, in order (WhoList.lua:
--                                         266-272, FriendsFrame.lua:1101-1107)
-- The fake walks callbacks in registration order, where the client walks them in pairs order
-- (secureexecuterange; DR-010 limit): only the order among one event's callbacks differs.
-- An update keeps the scroll offset (or the top when nothing scrolls), shows the elements from
-- the one under the offset to the first past offset + height (ScrollBoxStride.lua:77-145),
-- releases every frame on a change (index elements are never recycled: ScrollBoxListView.lua:
-- 361-474) hidden with no points (FrameFactory.lua:12-40, Pools.lua:519-522), acquires each
-- from the pool (last released first) or CreateFrame(frameType, nil, ScrollTarget), sizes,
-- shows and lays it out, then calls the initializer through securecall. The row laid out
-- where a resting cursor is (the released row under it got OnLeave as it hid) is under the
-- cursor (IsMouseOver is a rect test), holds fake.mouseFocus and gets OnEnter once the
-- initializers have run (the client's next focus update, C side).
-- box:ReinitializeFrames()              ScrollBox.lua:614-616, ScrollBoxListView.lua:449-457:
--                                         every shown row initialized again in place
-- TASK-036 (Recent Allies); Forever and live are the same for each line cited:
--   view:SetElementFactory(fn)            ScrollBoxListView.lua:24-37, :376, :535-537: per element
--                                         fn(factory, elementData) names the template (or frame
--                                         type) and an initializer, which may be nil; frames come
--                                         from one pool per template (the view's frame factory, :21)
--   InvokeInitializer                     :397-421: run for each acquired row under
--                                         secureexecuterange; OnInitializedFrame fires without an
--                                         initializer too (canSignalWithoutInitializer, :18,
--                                         :403-410); an initializer that raises ends that row's
--                                         turn, so no event follows for it
--   the right padding                     ScrollBox.lua:271-272: rows end at the box's right less it
--   CreateScrollBoxListTreeListView(indent, top, bottom, left, right, spacing)
--                                         ScrollBoxTreeView.lua:164: here a linear view over a flat
--                                         provider of nodes in display order (collapsing and indents
--                                         are not modelled)
--   view:SetElementExtentCalculator(fn)   ScrollBoxLinearView.lua:107; limit: every row gets the
--                                         largest element's extent (the fake keeps one extent)
-- Not modelled: interpolation, drag, indents, resetters, OnSizeChanged; ReinitializeFrames runs
-- the element initializer only (not a factory's).
local M = { TEMPLATE_TYPES = {} } -- [template] = frame type: rows of a template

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
  local pool = view.pools[view.templateOf[frame]]
  pool[#pool + 1] = frame
end

local function acquire(box, index, elementData)
  local view = box.view
  local template, init = view.frameType, view.initializer
  -- a factory names the template and initializer per element (ScrollBoxListView.lua:24-37, :376)
  if view.factory then view.factory(function(t, i) template, init = t, i end, elementData) end
  local pool = view.pools[template] or {} -- one pool per template (the view's frame factory, :21)
  view.pools[template] = pool
  local frame = table.remove(pool)
  if not frame then
    local kind = M.TEMPLATE_TYPES[template]
    if kind then
      frame = box._client.globals.CreateFrame(kind, nil, box.ScrollTarget, template)
    else
      frame = box._client.globals.CreateFrame(template, nil, box.ScrollTarget)
    end
  end
  view.templateOf[frame] = template
  view.frames[#view.frames + 1] = frame
  frame:SetHeight(view.extent)
  frame.GetElementData = function() return elementData end
  frame.GetData = frame.GetElementData
  frame.GetElementDataIndex = function() return index end
  frame.ElementDataMatches = function(_, other) return other == elementData end
  frame.GetOrderIndex = function() return index end
  frame:Show()
  view.pending[frame] = { init = init or false }
end

-- InvokeInitializer (ScrollBoxListView.lua:397-411), run under secureexecuterange (:416-421): the
-- event fires without an initializer too (:403-410); an initializer that raises ends the row's turn
local function invoke(box, frame, init)
  if init then init(frame, frame:GetElementData()) end
  box:TriggerEvent("OnInitializedFrame", frame, frame:GetElementData())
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
    frame:SetPoint("TOPRIGHT", box.ScrollTarget, "TOPRIGHT", -view.right, -y)
    frame.slotY = y
    -- IsMouseOver is a rect test: the row laid out where the cursor rests is under it, and the
    -- client's next mouse focus update hands it the focus (C side)
    if cursorY and cursorY >= y and cursorY < y + view.extent then
      frame.mouseOver = true
      box._client.mouseFocus = frame
    end
  end
  for _, frame in ipairs(view.frames) do
    local p = view.pending[frame]
    view.pending[frame] = nil
    if p then
      box._client.securecall(invoke, box, frame, p.init)
    end
  end
  -- the focus update that handed the row the focus sends it OnEnter, after the update is over
  local entered = cursorY and box._client.mouseFocus
  local onEnter = entered and entered:GetScript("OnEnter")
  if onEnter then onEnter(entered, false) end
end

local function fullUpdate(box)
  local view = box.view
  if view.extentCalculator and view.dataProvider then
    local most = 1
    for i, e in view.dataProvider:Enumerate() do most = math.max(most, view.extentCalculator(i, e)) end
    view.extent = most
  end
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
    if view.initializer == nil and view.factory == nil then error("SetDataProvider() elementFactory was nil. Call SetElementFactory() before setting the data provider.", 2) end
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
  -- TASK-035: the registry (CallbackRegistry.lua:112-142, 184-223) and ForEachFrame.
  w.callbacks = {} -- [event] = { { owner, func } } in registration order
  function w:RegisterCallback(event, func, owner)
    if type(event) ~= "string" then error("CallbackRegistryMixin::RegisterCallback 'event' requires string type.", 2) end
    if type(func) ~= "function" then error("CallbackRegistryMixin::RegisterCallback 'func' requires function type.", 2) end
    if owner == nil then
      fake.ownerIDs = (fake.ownerIDs or 0) + 1
      owner = fake.ownerIDs
    elseif type(owner) == "number" then
      error("CallbackRegistryMixin:RegisterCallback 'owner' as number is reserved internally.", 2)
    end
    self:UnregisterCallback(event, owner)
    local list = self.callbacks[event] or {}
    self.callbacks[event] = list
    list[#list + 1] = { owner = owner, func = func }
    return owner
  end
  function w:UnregisterCallback(event, owner)
    if owner == nil then error("CallbackRegistryMixin:UnregisterCallback 'owner' is required.", 2) end
    local list = self.callbacks[event] or {}
    for i = #list, 1, -1 do
      if list[i].owner == owner then table.remove(list, i) end
    end
  end
  function w:TriggerEvent(event, ...)
    local snapshot = {}
    for i, c in ipairs(self.callbacks[event] or {}) do snapshot[i] = c end
    for _, c in ipairs(snapshot) do self._client.securecall(c.func, c.owner, ...) end
  end
  -- ScrollBox.lua:614-616 -> ScrollBoxListView.lua:449-457: each shown row's initializer again, in
  -- place (no secureexecuterange, nothing released), then OnInitializedFrame (:397-411)
  function w:ReinitializeFrames()
    local view = self.view
    local frames = {}
    for i, frame in ipairs(view.frames) do frames[i] = frame end
    for _, frame in ipairs(frames) do
      if view.initializer then view.initializer(frame, frame:GetElementData()) end
      self:TriggerEvent("OnInitializedFrame", frame, frame:GetElementData())
    end
  end
  function w:ForEachFrame(func)
    for _, frame in ipairs(self.view and self.view.frames or {}) do
      local result = func(frame, frame:GetElementData())
      if result then return result end
    end
  end
end

-- Blizzard's own element initializer for a template or frame type (not the addon's: no check).
function M.setInitializer(view, templateOrType, fn)
  view.frameType, view.initializer = templateOrType, fn
end

-- A data provider over elements, in order (CreateDataProvider + Insert).
function M.list(elements)
  local dp = { elements = elements }
  function dp:GetSize() return #self.elements end
  function dp:Enumerate(b, e)
    local i, last = (b or 1) - 1, e or #self.elements
    return function()
      i = i + 1
      if i <= last then return i, self.elements[i] end
    end
  end
  return dp
end

-- The globals of one fake client.
function M.install(g, fake)
  g.ScrollBoxConstants = {
    UpdateQueued = false, UpdateImmediately = true, NoScrollInterpolation = true,
    RetainScrollPosition = true, DiscardScrollPosition = false,
  }

  g.CreateIndexRangeDataProvider = function(count)
    local dp = { size = math.max(0, count or 0) }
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
      frames = {}, pools = {}, templateOf = setmetatable({}, { __mode = "k" }), pending = {},
    }
    function view:SetElementFactory(fn) self.factory = fn end -- ScrollBoxListView.lua:535-537
    function view:SetElementExtentCalculator(fn) self.extentCalculator = fn end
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

  -- RecentAlliesTemplates.lua:546-548: a linear view over a flat provider of nodes (see the header)
  g.CreateScrollBoxListTreeListView = function(_, top, bottom, left, right, spacing)
    return g.CreateScrollBoxListLinearView(top, bottom, left, right, spacing)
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
  g.ScrollUtil.AddInitializedFrameCallback = function(box, callback, owner, iterateExisting)
    fake.requireWrapped("ScrollUtil.AddInitializedFrameCallback", callback)
    if iterateExisting then box:ForEachFrame(callback) end
    box:RegisterCallback("OnInitializedFrame", function(o, frame, elementData) callback(o, frame, elementData) end, owner)
  end
end

return M
