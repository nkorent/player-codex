-- The ScrollBox list fake's callback registry and frame callbacks (TASK-035, DR-016, DR-010;
-- spec/helpers/scrollbox.lua): each behaves as the Blizzard_SharedXML facts it cites. No Player
-- Codex file is loaded.
local scrollbox = require("spec.helpers.scrollbox")
local ui = require("spec.helpers.ui")

describe("the ScrollBox list fake's callbacks", function()
  local env, fake
  before_each(function()
    local _
    _, env, fake = ui.load({ files = {}, strict_safe = false })
  end)

  -- A WowScrollBoxList 100 high over the given elements, rows 20 high (5 shown).
  local function list(elements, initializer)
    local box = env.CreateFrame("Frame", nil, env.UIParent, "WowScrollBoxList")
    box:SetSize(200, 100)
    local view = env.CreateScrollBoxListLinearView()
    view:SetElementExtent(20)
    view:SetElementInitializer("Button", initializer or function() end)
    env.ScrollUtil.InitScrollBoxListWithScrollBar(box, env.CreateFrame("EventFrame", nil, env.UIParent), view)
    if elements then box:SetDataProvider(scrollbox.list(elements)) end
    return box, view
  end
  local function elements(n)
    local out = {}
    for i = 1, n do out[i] = { index = i } end
    return out
  end

  it("SB1 runs each row's initializer, then every callback as (owner, row, elementData), rows in order", function()
    local log = {}
    local box = list(nil, function(row, data) log[#log + 1] = { "init", row, data } end)
    local a, b = {}, {}
    box:RegisterCallback("OnInitializedFrame", function(o, row, data) log[#log + 1] = { o, row, data } end, a)
    box:RegisterCallback("OnInitializedFrame", function() error("callback broke") end, b)
    box:RegisterCallback("OnInitializedFrame", function(o, row, data) log[#log + 1] = { o, row, data } end, "c")
    local els = elements(2)
    box:SetDataProvider(scrollbox.list(els))
    local rows = box:GetFrames()
    assert.equals(6, #log)
    for i = 1, 2 do
      local at = (i - 1) * 3
      assert.same({ "init", rows[i], els[i] }, log[at + 1])
      assert.is_true(rawequal(a, log[at + 2][1]))
      assert.is_true(rawequal(rows[i], log[at + 2][2]) and rawequal(els[i], log[at + 2][3]))
      assert.equals("c", log[at + 3][1])
    end
    -- CallbackRegistry.lua:207-214: securecallfunction per callback, so one error does not stop the next
    assert.equals(2, #env.errors)
    assert.matches("callback broke", env.errors[1])
  end)

  it("SB2 AddInitializedFrameCallback with iterateExisting walks the shown rows as (row, elementData) first", function()
    local box = list(elements(3))
    local walk, later, owner = {}, {}, {}
    env.ScrollUtil.AddInitializedFrameCallback(box, function(...)
      if select("#", ...) == 2 then walk[#walk + 1] = { ... } else later[#later + 1] = { ... } end
    end, owner, true)
    local rows = box:GetFrames()
    assert.equals(3, #walk)
    for i, w in ipairs(walk) do
      assert.is_true(rawequal(rows[i], w[1]))
      assert.is_true(rawequal(rows[i]:GetElementData(), w[2]))
    end
    assert.equals(0, #later)
    box:SetDataProvider(scrollbox.list(elements(2)))
    assert.equals(2, #later)
    assert.is_true(rawequal(owner, later[1][1]))
    assert.is_true(rawequal(box:GetFrames()[1], later[1][2]))
    assert.equals(1, later[1][3].index)
  end)

  it("SB2 without iterateExisting nothing is walked; the registry still calls back", function()
    local box = list(elements(3))
    local n = 0
    env.ScrollUtil.AddInitializedFrameCallback(box, function() n = n + 1 end, {}, false)
    assert.equals(0, n)
    box:SetDataProvider(scrollbox.list(elements(2)))
    assert.equals(2, n)
  end)

  it("SB3 ForEachFrame stops at the first true result and returns it", function()
    local box = list(elements(4))
    local seen = {}
    local result = box:ForEachFrame(function(row, data)
      seen[#seen + 1] = data.index
      if data.index == 2 then return "stop" end
    end)
    assert.equals("stop", result)
    assert.same({ 1, 2 }, seen)
    assert.is_nil(box:ForEachFrame(function() end))
  end)

  it("SB4 RegisterCallback refuses what CallbackRegistry.lua:112-121 refuses", function()
    local box = list()
    assert.matches("'event' requires string type", select(2, pcall(box.RegisterCallback, box, 1, function() end, {})))
    assert.matches("'func' requires function type", select(2, pcall(box.RegisterCallback, box, "E", 1, {})))
    assert.matches("'owner' as number is reserved internally",
      select(2, pcall(box.RegisterCallback, box, "E", function() end, 7)))
    local id1 = box:RegisterCallback("E", function() end)
    local id2 = box:RegisterCallback("E", function() end)
    assert.is_number(id1)
    assert.are_not.equal(id1, id2)
  end)

  it("SB4 one callback per owner: a second registration replaces the first (:128-138)", function()
    local box = list()
    local owner, n1, n2 = {}, 0, 0
    box:RegisterCallback("OnInitializedFrame", function() n1 = n1 + 1 end, owner)
    box:RegisterCallback("OnInitializedFrame", function() n2 = n2 + 1 end, owner)
    box:SetDataProvider(scrollbox.list(elements(3)))
    assert.equals(0, n1)
    assert.equals(3, n2)
  end)

  it("SB5 pooled rows: scrolling initializes the same frames for other elements; released rows hide", function()
    local box = list(elements(12))
    local seen = {}
    env.ScrollUtil.AddInitializedFrameCallback(box, function(_, row, data) seen[#seen + 1] = { row, data } end, {}, false)
    local before = {}
    for _, r in ipairs(box:GetFrames()) do before[r] = true end
    box:SetScrollPercentage(1)
    assert.is_true(#seen > 0)
    for _, s in ipairs(seen) do
      assert.is_true(before[s[1]] == true, "a row from the pool")
      assert.is_true(rawequal(s[1]:GetElementData(), s[2]))
      assert.is_true(s[2].index > 5)
    end
    local spare = env.CreateFrame("Frame", nil, env.UIParent, "WowScrollBoxList")
    spare:SetSize(200, 20)
    local view = env.CreateScrollBoxListLinearView()
    view:SetElementExtent(20)
    view:SetElementInitializer("Button", function() end)
    spare:Init(view)
    spare:SetDataProvider(scrollbox.list(elements(2)))
    local first = spare:GetFrames()[1]
    spare:SetDataProvider(scrollbox.list({}))
    assert.is_false(first:IsShown())
  end)

  it("SB7 a TEMPLATE_TYPES row is made from its frame type with the template applied", function()
    ui.TEMPLATES.ScrollboxSpecRow = function(row) row.made = true end
    scrollbox.TEMPLATE_TYPES.ScrollboxSpecRow = "Button"
    local box = env.CreateFrame("Frame", nil, env.UIParent, "WowScrollBoxList")
    box:SetSize(200, 100)
    local view = env.CreateScrollBoxListLinearView()
    view:SetElementExtent(20)
    scrollbox.setInitializer(view, "ScrollboxSpecRow", function() end)
    box:Init(view)
    box:SetDataProvider(scrollbox.list(elements(1)))
    local row = box:GetFrames()[1]
    assert.equals("Button", row:GetObjectType())
    assert.is_true(row.made)
    ui.TEMPLATES.ScrollboxSpecRow, scrollbox.TEMPLATE_TYPES.ScrollboxSpecRow = nil, nil
  end)

  it("SB7 list() enumerates its elements in order with their indices", function()
    local els = { "a", "b", "c" }
    local dp = scrollbox.list(els)
    assert.equals(3, dp:GetSize())
    local out = {}
    for i, e in dp:Enumerate(2, 3) do out[#out + 1] = { i, e } end
    assert.same({ { 2, "b" }, { 3, "c" } }, out)
  end)

  -- TASK-036: per-element factories (ScrollBoxListView.lua:24-37, :376, :535-537), the event
  -- without an initializer (:403-410), InvokeInitializer under secureexecuterange (:416-421),
  -- the right padding (ScrollBox.lua:271-272) and the extent calculator (ScrollBoxLinearView.lua:107).
  local function factoryList(elements, factory, opts)
    opts = opts or {}
    local box = env.CreateFrame("Frame", nil, env.UIParent, "WowScrollBoxList")
    box:SetSize(200, 100)
    box:SetPoint("TOPLEFT", env.UIParent, "TOPLEFT", 50, -50)
    local view = env.CreateScrollBoxListLinearView(0, 0, opts.left or 0, opts.right or 0, 0)
    view:SetElementExtent(20)
    view:SetElementFactory(factory)
    if opts.extent then view:SetElementExtentCalculator(opts.extent) end
    box:Init(view)
    if elements then box:SetDataProvider(scrollbox.list(elements)) end
    return box, view
  end

  it("SB8 a factory draws each element with its own template's frame, from that template's pool", function()
    ui.TEMPLATES.ScrollboxSpecA = function(f) f.tag = "A" end
    ui.TEMPLATES.ScrollboxSpecB = function(f) f.tag = "B" end
    scrollbox.TEMPLATE_TYPES.ScrollboxSpecA, scrollbox.TEMPLATE_TYPES.ScrollboxSpecB = "Button", "Frame"
    local inits = {}
    local function factory(make, data)
      if data.b then make("ScrollboxSpecB") else make("ScrollboxSpecA", function(f, d) inits[#inits + 1] = { f, d } end) end
    end
    local els = { { i = 1 }, { i = 2, b = true }, { i = 3 } }
    local box = factoryList(els, factory)
    local kinds = {}
    for i, f in ipairs(box:GetFrames()) do kinds[i] = f.tag end
    assert.same({ "A", "B", "A" }, kinds)
    assert.equals("Frame", box:GetFrames()[2]:GetObjectType())
    assert.equals(2, #inits)
    assert.is_true(rawequal(els[3], inits[2][2]))
    local orders = { { 3, 2, 1 }, { 2, 1, 3 }, { 1, 3, 2 }, { 2, 3, 1 } }
    for n = 1, 10 do
      local o = orders[n % #orders + 1]
      box:SetDataProvider(scrollbox.list({ els[o[1]], els[o[2]], els[o[3]] }))
      for _, f in ipairs(box:GetFrames()) do
        assert.equals(f:GetElementData().b and "B" or "A", f.tag)
      end
    end
    ui.TEMPLATES.ScrollboxSpecA, ui.TEMPLATES.ScrollboxSpecB = nil, nil
    scrollbox.TEMPLATE_TYPES.ScrollboxSpecA, scrollbox.TEMPLATE_TYPES.ScrollboxSpecB = nil, nil
  end)

  it("SB8 a row without an initializer still signals OnInitializedFrame with its element", function()
    local box = factoryList(nil, function(make, data)
      if data.plain then make("Frame") else make("Button", function() end) end
    end)
    local seen = {}
    box:RegisterCallback("OnInitializedFrame", function(_, row, data) seen[#seen + 1] = { row, data } end, {})
    local els = { { plain = true }, {} }
    box:SetDataProvider(scrollbox.list(els))
    assert.equals(2, #seen)
    assert.is_true(rawequal(els[1], seen[1][2]))
    assert.equals("Frame", seen[1][1]:GetObjectType())
  end)

  it("SB8 SetDataProvider takes a factory in place of an initializer", function()
    local box = factoryList(nil, function(make) make("Button") end)
    local ok, err = pcall(box.SetDataProvider, box, scrollbox.list(elements(1)))
    assert(ok, tostring(err))
    assert.equals(1, #box:GetFrames())
  end)

  it("SB9 an initializer that raises: its error reported, no event for that row, the next row's event fires", function()
    local box = factoryList(nil, function(make, data)
      make("Button", function() if data.bad then error("initializer broke") end end)
    end)
    local seen = {}
    box:RegisterCallback("OnInitializedFrame", function(_, _, data) seen[#seen + 1] = data end, {})
    local els = { { bad = true }, { i = 2 } }
    box:SetDataProvider(scrollbox.list(els))
    assert.equals(1, #env.errors)
    assert.is_truthy(tostring(env.errors[1]):find("initializer broke", 1, true))
    assert.equals(1, #seen)
    assert.is_true(rawequal(els[2], seen[1]))
    env.errors[1] = nil
  end)

  it("SB10 rows end at the box's right less the right padding, and start after the left padding", function()
    local box = factoryList(elements(1), function(make) make("Button", function() end) end, { left = 10, right = 7 })
    local row = box:GetFrames()[1]
    local bl, _, br = fake.rect(box)
    local l, _, r = fake.rect(row)
    assert.equals(bl + 10, l)
    assert.equals(br - 7, r)
  end)

  it("SB11 an extent calculator: every row gets the largest element's extent", function()
    local box = factoryList({ { e = 24 }, { e = 70 }, { e = 2 } }, function(make) make("Button", function() end) end,
      { extent = function(_, data) return data.e end })
    for _, f in ipairs(box:GetFrames()) do assert.equals(70, f:GetHeight()) end
  end)
end)
