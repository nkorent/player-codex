local ui = require("spec.helpers.ui")

-- Every way the addon hands the client a function it will call back. Under
-- strict_safe each must be a Guard-tagged wrapper (DR-005).
local REGISTRATIONS = {
  { "SetScript", function(env, _, fn) env.CreateFrame("Frame"):SetScript("OnShow", fn) end },
  { "SetScript", function(env, _, fn) env.CreateFrame("Frame"):SetScript("OnEvent", fn) end, "OnEvent" },
  { "HookScript", function(env, _, fn) env.CreateFrame("Frame"):HookScript("OnEvent", fn) end },
  { "EventRegistry:RegisterCallback", function(env, _, fn) env.EventRegistry:RegisterCallback("Spec.Event", fn) end },
  { "ChatFrameUtil.AddSenderNameFilter", function(env, _, fn) env.ChatFrameUtil.AddSenderNameFilter(fn) end },
  { "ChatFrameUtil.AddMessageEventFilter", function(env, _, fn)
    env.ChatFrameUtil.AddMessageEventFilter("CHAT_MSG_SYSTEM", fn)
  end },
  { "Menu.ModifyMenu", function(env, _, fn) env.Menu.ModifyMenu("MENU_UNIT_PLAYER", fn) end },
  -- TASK-008: what the addon hands a menu element description (Blizzard_Menu).
  { "description:CreateButton", function(_, fake, fn) fake.openMenu("MENU_UNIT_SPEC"):CreateButton("x", fn) end },
  { "description:SetResponder", function(_, fake, fn) fake.openMenu("MENU_UNIT_SPEC"):CreateButton("x"):SetResponder(fn) end },
  { "description:AddInitializer", function(_, fake, fn)
    fake.openMenu("MENU_UNIT_SPEC"):CreateButton("x"):AddInitializer(fn)
  end },
  { "description:SetOnEnter", function(_, fake, fn) fake.openMenu("MENU_UNIT_SPEC"):CreateButton("x"):SetOnEnter(fn) end },
  { "description:SetOnLeave", function(_, fake, fn) fake.openMenu("MENU_UNIT_SPEC"):CreateButton("x"):SetOnLeave(fn) end },
  { "description:SetTooltip", function(_, fake, fn) fake.openMenu("MENU_UNIT_SPEC"):CreateButton("x"):SetTooltip(fn) end },
  { "description:SetEnabled", function(_, fake, fn) fake.openMenu("MENU_UNIT_SPEC"):CreateButton("x"):SetEnabled(fn) end },
  { "TooltipDataProcessor.AddTooltipPostCall", function(env, _, fn)
    env.TooltipDataProcessor.AddTooltipPostCall(env.Enum.TooltipDataType.Unit, fn)
  end },
  { "C_Timer.After", function(env, _, fn) env.C_Timer.After(0, fn) end },
  { "StaticPopupDialogs.PLAYERCODEX_SPEC.OnAccept", function(env, _, fn)
    env.StaticPopupDialogs.PLAYERCODEX_SPEC = { text = "x", OnAccept = fn }
  end },
  { "StaticPopupDialogs.PLAYERCODEX_SPEC.OnCancel", function(env, _, fn)
    env.StaticPopupDialogs.PLAYERCODEX_SPEC = { text = "x", OnCancel = fn }
  end },
  { "StaticPopupDialogs.PLAYERCODEX_SPEC.OnShow", function(env, _, fn)
    env.StaticPopupDialogs.PLAYERCODEX_SPEC = { text = "x", OnShow = fn }
  end },
  { "StaticPopupDialogs.PLAYERCODEX_SPEC.OnAccept", function(env, _, fn)
    -- a handler added after registration is caught when the popup is shown
    env.StaticPopupDialogs.PLAYERCODEX_SPEC = { text = "x" }
    env.StaticPopupDialogs.PLAYERCODEX_SPEC.OnAccept = fn
    env.StaticPopup_Show("PLAYERCODEX_SPEC")
  end, "set late, at StaticPopup_Show" },
  { "SlashCmdList.PLAYERCODEX", function(env, _, fn) env.SlashCmdList.PLAYERCODEX = fn end },
  { "ScrollingEditBox:RegisterCallback(OnTextChanged)", function(env, _, fn)
    env.CreateFrame("Frame", nil, env.UIParent, "ScrollingEditBoxTemplate"):RegisterCallback("OnTextChanged", fn)
  end },
  -- TASK-014: a Settings canvas frame's panel callbacks (Blizzard_SettingsPanel.lua:1-11).
  { "Settings canvas OnRefresh", function(env, _, fn)
    local f = env.CreateFrame("Frame")
    f.OnRefresh = fn
    env.Settings.RegisterCanvasLayoutCategory(f, "x")
  end },
  { "Settings canvas OnCommit", function(env, _, fn)
    local f = env.CreateFrame("Frame")
    f.OnCommit = fn
    env.Settings.RegisterCanvasLayoutCategory(f, "x")
  end },
  { "Settings canvas OnDefault", function(env, _, fn)
    local f = env.CreateFrame("Frame")
    f.OnDefault = fn
    env.Settings.RegisterCanvasLayoutCategory(f, "x")
  end },
  -- TASK-013: the client calls a ScrollBox list's element initializer through
  -- secureexecuterange (ScrollBoxListView.lua:421).
  { "ScrollBoxListView:SetElementInitializer", function(env, _, fn)
    env.CreateScrollBoxListLinearView():SetElementInitializer("Button", fn)
  end },
  -- TASK-035: the box calls the frame callback through its registry's securecallfunction
  -- (CallbackRegistry.lua:207-214; ScrollUtil.lua:21-30).
  { "ScrollUtil.AddInitializedFrameCallback", function(env, _, fn)
    local box = env.CreateFrame("Frame", nil, env.UIParent, "WowScrollBoxList")
    box:Init(env.CreateScrollBoxListLinearView())
    env.ScrollUtil.AddInitializedFrameCallback(box, fn, {}, true)
  end },
  { "Settings canvas OnRefresh", function(env, fake, fn)
    local f = env.CreateFrame("Frame")
    env.Settings.RegisterAddOnCategory((env.Settings.RegisterCanvasLayoutCategory(f, "x")))
    f.OnRefresh = fn
    fake.settings.open()
  end, "set late, when the panel opens" },
}

local function label(r) return r[1] .. (r[3] and (" (" .. r[3] .. ")") or "") end

describe("strict_safe", function()
  local tagged
  local function wrap(fn)
    local w = function(...) return fn(...) end
    tagged[w] = true
    return w
  end
  local function load(opts)
    opts = opts or {}
    if opts.isWrapped == nil and opts.useTag ~= false then
      opts.isWrapped = function(f) return tagged[f] == true end
      -- the spec's own tag predicate: the addon (whose wrappers it does not know) stays out
      if opts.files == nil then opts.files = {} end
    end
    return ui.load(opts)
  end

  before_each(function() tagged = setmetatable({}, { __mode = "k" }) end)

  for _, r in ipairs(REGISTRATIONS) do
    describe(label(r), function()
      it("raises for an unwrapped handler, naming where", function()
        local _, env, fake = load({ strict_safe = true })
        local ok, err = pcall(r[2], env, fake, function() end)
        assert.is_false(ok)
        assert.matches(r[1], tostring(err), 1, true)
        assert.matches("not a Guard.Safe wrapper", tostring(err), 1, true)
      end)

      it("accepts a wrapped handler", function()
        local _, env, fake = load({ strict_safe = true })
        assert.has_no.errors(function() r[2](env, fake, wrap(function() end)) end)
      end)

      it("accepts an unwrapped handler when strict_safe is off", function()
        local _, env, fake = load({ strict_safe = false })
        assert.has_no.errors(function() r[2](env, fake, function() end) end)
      end)
    end)
  end

  it("allows clearing a script or registration with nil", function()
    local _, env = load({ strict_safe = true })
    assert.has_no.errors(function()
      env.CreateFrame("Frame"):SetScript("OnShow", nil)
      env.SlashCmdList.PLAYERCODEX = nil
      env.StaticPopupDialogs.PLAYERCODEX_SPEC = nil
    end)
  end)

  it("does not flag the scripts Blizzard templates set themselves", function()
    local _, env = load({ strict_safe = true })
    assert.has_no.errors(function()
      env.CreateFrame("Frame", nil, env.UIParent, "ButtonFrameTemplate")
      env.CreateFrame("Frame", "PlayerCodexSpecFrame", env.UIParent, "PortraitFrameTemplate")
      env.CreateFrame("Frame", nil, env.UIParent, "ScrollingEditBoxTemplate")
      env.CreateFrame("Frame", nil, env.UIParent, "WowScrollBoxList")
      env.CreateFrame("EditBox", "PlayerCodexSpecSearch", env.UIParent, "SearchBoxTemplate")
    end)
  end)

  -- TASK-008: Blizzard's own menu generator hands plain functions to its descriptions.
  it("does not flag the functions Blizzard's own menu generator hands over", function()
    local _, _, fake = load({ strict_safe = true })
    assert.has_no.errors(function()
      fake.openMenu("MENU_UNIT_SPEC", nil, {}, function(_, root)
        local b = root:CreateButton("Whisper", function() end)
        b:SetEnabled(function() return true end)
        b:AddInitializer(function() end)
      end)
      fake.openUnitPopup("FRIEND", { name = "Thrall-Doomhammer" })
    end)
    -- and checks the addon again once the generator is done
    local root = fake.openMenu("MENU_UNIT_SPEC", nil, {}, function() end)
    assert.has_error(function() root:CreateButton("x", function() end) end)
  end)

  describe("default from ui.STRICT_SAFE", function()
    local saved
    before_each(function() saved = ui.STRICT_SAFE end)
    after_each(function() ui.STRICT_SAFE = saved end)

    it("is strict when ui.STRICT_SAFE is true", function()
      ui.STRICT_SAFE = true
      local _, env = load()
      local ok, err = pcall(function() env.SlashCmdList.PLAYERCODEX = function() end end)
      assert.is_false(ok)
      assert.matches("(strict_safe)", tostring(err), 1, true)
    end)

    it("is on when ui.load is left to its defaults, since TASK-003", function()
      local ns, env = ui.load()
      local ok, err = pcall(function() env.SlashCmdList.PLAYERCODEX = function() end end)
      assert.is_false(ok)
      assert.matches("not a Guard.Safe wrapper", tostring(err), 1, true)
      assert.has_no.errors(function() env.SlashCmdList.PLAYERCODEX = ns.Guard.Safe(function() end) end)
    end)

    it("is lenient when ui.STRICT_SAFE is false", function()
      ui.STRICT_SAFE = false
      local _, env = load()
      assert.has_no.errors(function() env.SlashCmdList.PLAYERCODEX = function() end end)
    end)
  end)

  -- files = {}: the real addon would load the real Guard.
  describe("default predicate", function()
    it("fails closed while ns.Guard does not exist", function()
      local ns, env = load({ strict_safe = true, useTag = false, files = {} })
      assert.is_nil(ns.Guard)
      local ok, err = pcall(function() env.SlashCmdList.PLAYERCODEX = wrap(function() end) end)
      assert.is_false(ok)
      assert.matches("not a Guard.Safe wrapper", tostring(err), 1, true)
    end)

    it("asks ns.Guard.IsWrapped once Guard exists", function()
      local ns, env = load({ strict_safe = true, useTag = false, files = {} })
      ns.Guard = { IsWrapped = function(f) return tagged[f] == true end }
      assert.has_no.errors(function() env.SlashCmdList.PLAYERCODEX = wrap(function() end) end)
      local ok, err = pcall(function() env.SlashCmdList.PLAYERCODEX = function() end end)
      assert.is_false(ok)
      assert.matches("not a Guard.Safe wrapper", tostring(err), 1, true)
    end)
  end)
end)
