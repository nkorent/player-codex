local addon = require("spec.helpers.addon")
local ui = require("spec.helpers.ui")
local secret = require("spec.helpers.secret")
local shell = require("spec.helpers.shell")
local toc = require("spec.helpers.toc")

local function pack(...) return { n = select("#", ...), ... } end

describe("addon.env", function()
  -- The interface number is the version's (1.60.1 -> 16001), and the addon's TOC
  -- must list it.
  it("reports a client whose interface matches its version and is one the TOC lists", function()
    local env = addon.env()
    local version, build, _, interface = env.GetBuildInfo()
    local major, minor, patch = version:match("^(%d+)%.(%d+)%.(%d+)$")
    assert.equals(major * 10000 + minor * 100 + patch, interface)
    assert.matches("^%d+$", build)
    local listed = {}
    for v in toc.parse("PlayerCodex/" .. toc.NAME).meta.Interface:gmatch("%d+") do listed[tonumber(v)] = true end
    assert.is_true(listed[interface])
  end)

  it("captures print lines and errors sent to the error handler", function()
    local env, out = addon.env()
    env.print("a", 1, nil)
    env.geterrorhandler()("boom")
    assert.same({ "a 1 nil" }, out)
    assert.same({ "boom" }, env.errors)
  end)

  it("queues C_Timer.After callbacks until flush, including ones queued while flushing", function()
    local env = addon.env()
    local ran = {}
    env.C_Timer.After(0, function()
      ran[#ran + 1] = 1
      env.C_Timer.After(0, function() ran[#ran + 1] = 2 end)
    end)
    assert.same({}, ran)
    env.flush()
    assert.same({ 1, 2 }, ran)
  end)

  it("takes extra globals", function()
    local env = addon.env({ Foo = 1 })
    assert.equals(1, env.Foo)
  end)

  -- The client has no io, os, require, debug or jit: an addon that reaches for one
  -- must fail here as it would in the game.
  it("does not fall through to the host Lua's globals", function()
    local env = addon.env()
    for _, name in ipairs({ "io", "os", "require", "debug", "jit", "package", "dofile", "loadfile",
      "load", "module", "newproxy", "arg", "getfenv", "setfenv", "busted", "describe", "assert_contained" }) do
      assert.is_nil(env[name], name)
    end
  end)

  it("has the standard Lua globals the client has, as copies the addon cannot change for the host", function()
    local env = addon.env()
    for _, name in ipairs({ "assert", "error", "ipairs", "pairs", "next", "pcall", "xpcall", "select",
      "tonumber", "tostring", "type", "unpack", "rawequal", "rawget", "rawset", "setmetatable",
      "getmetatable" }) do
      assert.is_function(env[name], name)
    end
    assert.equals("a-1", env.string.format("%s-%d", "a", 1))
    assert.equals(3, env.math.floor(3.7))
    assert.equals("a,b", env.table.concat({ "a", "b" }, ","))
    env.string.planted = true
    assert.is_nil(string.planted)
  end)

  it("is its own _G", function()
    local env = addon.env()
    assert.equals(env, env._G)
  end)

  -- TASK-045: in game _G is the globals table itself, so rawget(_G, name) reads a global the client
  -- set (SavedVariables) with no metamethod (OneWoW_Bags BaganatorImport.lua:380 reads another
  -- addon's SavedVariables so). The env is a logging proxy over its store: its rawget reads the
  -- store for the env and is Lua's own for every other table.
  it("rawget(_G, name) reads a global the client set, never through a metamethod; Lua's rawget elsewhere", function()
    local env = addon.env({ Plain = 1 })
    addon.assign(env, "SomeAddonDB", { 1 })
    local calls = 0
    setmetatable(getmetatable(env).__index, { __index = function() calls = calls + 1; return {} end })
    local chunk = assert(loadstring('return rawget(_G, "SomeAddonDB"), rawget(_G, "Plain"), rawget(_G, "Absent"), '
      .. 'rawget(setmetatable({}, { __index = function() return 1 end }), "x"), rawget({ y = 2 }, "y")'))
    setfenv(chunk, env)
    local db, plain, absent, viaMeta, own = chunk()
    assert.same({ 1 }, db)
    assert.equals(1, plain)
    assert.is_nil(absent)
    assert.is_nil(viaMeta)
    assert.equals(2, own)
    assert.equals(0, calls)
    assert.is_false(pcall(env.rawget, nil, "x"))
  end)

  -- WoW's date() formats local time; the fake uses UTC so specs are deterministic.
  it("formats date() from the fake clock like the client's strftime", function()
    local env = addon.env()
    assert.equals(1234, env.time())
    assert.equals("00:20:34", env.date("%H:%M:%S"))
    assert.equals("01:00:00", env.date("%H:%M:%S", 3600))
    assert.equals(1970, env.date("*t", 0).year)
  end)

  it("gives debugstack the calling file and line, from the given level down", function()
    local env = addon.env()
    local function where() return env.debugstack(1) end
    local stack = where()
    assert.is_string(stack)
    assert.matches("^[^\n]*spec/harness/ui_spec%.lua:%d+:", stack)
    assert.is_nil(stack:find("stack traceback", 1, true))
  end)

  -- Every spec file runs in one busted process, so a client the harness keeps after its test
  -- is memory for the rest of the run. LuaJIT has no ephemerons: a weak-keyed table whose
  -- value points back at its key (env -> store, store._G = env) keeps every env for good, and
  -- layout_spec alone grew past 2 GB that way. jit.flush first: a compiled trace keeps the
  -- tables it was compiled against until LuaJIT flushes its (bounded) trace cache.
  local function freed(make)
    local held = setmetatable({}, { __mode = "v" })
    held[1] = make()
    jit.flush()
    collectgarbage("collect")
    collectgarbage("collect")
    return held[1] == nil
  end

  it("lets go of an env nothing else holds", function()
    assert.is_true(freed(function()
      local env = addon.env()
      addon.assign(env, "PlayerCodexDB", {})
      env.Leaked = 1
      return env
    end))
  end)

  -- The whole client: the env, its frames and the loaded addon. guard_ring keeps the test's
  -- namespaces until the root after_each; checked (and so let go) here by hand.
  it("lets go of a loaded client once the guard ring has checked it", function()
    local guard_ring = require("spec.helpers.guard_ring")
    assert.is_true(freed(function()
      local ns, env = ui.load()
      ns.ListWindow.Open()
      guard_ring.check("the freed client")
      return env
    end))
  end)

  describe("global writes", function()
    local function run(env, src)
      local chunk = assert(loadstring(src))
      setfenv(chunk, env)
      chunk()
    end

    it("logs every global the code writes, inside functions and do blocks too", function()
      local env = addon.env()
      run(env, [[
        PlayerCodexDB = {}
        local function f() Leaked = 1; _G.Other = 2 end
        f()
        do lower = 3 end
        CreateFrame = nil
      ]])
      assert.same({ "PlayerCodexDB", "Leaked", "Other", "lower", "CreateFrame" }, addon.writes(env))
    end)

    it("lists the writes outside the addon's own names, and rawset ones, as leaks", function()
      local env = addon.env()
      run(env, [[
        PlayerCodexDB, SLASH_PLAYERCODEX1, PlayerCodex_OnAddonCompartmentClick = {}, "/codex", print
        Leaked = 1
        rawset(_G, "Hidden", 2)
      ]])
      assert.same({ "Hidden (rawset)", "Leaked" }, addon.leaks(env))
    end)

    it("forgets the log on clearWrites", function()
      local env = addon.env()
      run(env, "Leaked = 1")
      addon.clearWrites(env)
      assert.same({}, addon.writes(env))
      assert.same({}, addon.leaks(env))
    end)

    it("does not log the env's own setup or the extra globals", function()
      assert.same({}, addon.writes(addon.env({ Foo = 1 })))
    end)
  end)
end)

describe("ui fake client", function()
  local ns, env, fake
  -- strict_safe off: these specs test the fake itself with plain handlers.
  before_each(function() ns, env, fake = ui.load({ strict_safe = false }) end)

  describe("widgets", function()
    it("rejects unknown frame types", function()
      assert.has_error(function() env.CreateFrame("Texture") end)
      assert.has_error(function() env.CreateFrame("Slider") end)
    end)

    it("accepts frame types in any case, as the client does", function()
      assert.equals("Frame", env.CreateFrame("FRAME"):GetObjectType())
      assert.equals("Button", env.CreateFrame("button"):GetObjectType())
    end)

    it("rejects a script the widget type does not have", function()
      local f = env.CreateFrame("Frame")
      assert.has_error(function() f:SetScript("OnClick", function() end) end)
      assert.has_error(function() f:HookScript("OnTextChanged", function() end) end)
      assert.has_error(function() f:SetScript("OnEvnet", function() end) end)
      assert.is_false(f:HasScript("OnClick"))
      assert.is_true(f:HasScript("OnEvent"))
      local b = env.CreateFrame("Button")
      assert.has_no.errors(function() b:SetScript("OnClick", function() end) end)
      assert.is_true(b:HasScript("OnShow"))
      assert.is_true(env.CreateFrame("EditBox"):HasScript("OnTextChanged"))
    end)

    it("resolves only the methods of the widget's type", function()
      local f = env.CreateFrame("Frame")
      assert.is_nil(f.SetText)
      assert.has_error(function() f:SetTxet("x") end)
      local b = env.CreateFrame("Button")
      assert.is_function(b.SetText)
      assert.is_nil(b.SetChecked)
    end)

    it("records calls to methods it does not implement", function()
      local f = env.CreateFrame("Frame")
      f:SetResizable(true)
      assert.same({ "SetResizable", true }, f.calls[1])
    end)

    it("makes a named frame a global and keeps parents and children in order", function()
      local f = env.CreateFrame("Frame", "PlayerCodexTestFrame", env.UIParent)
      local a = env.CreateFrame("Button", nil, f)
      local t = f:CreateTexture(nil, "ARTWORK")
      local b = env.CreateFrame("CheckButton", nil, f)
      assert.equals(f, env.PlayerCodexTestFrame)
      assert.equals(f, fake.named("PlayerCodexTestFrame"))
      assert.equals(env.UIParent, f:GetParent())
      assert.same({ a, b }, { f:GetChildren() })
      assert.same({ t }, { f:GetRegions() })
    end)

    it("fires OnTextChanged(false) on SetText and (true) on typing", function()
      local box = env.CreateFrame("EditBox")
      local seen = {}
      box:SetScript("OnTextChanged", function(_, user) seen[#seen + 1] = user end)
      box:SetText("a")
      fake.type(box, "ab")
      assert.same({ false, true }, seen)
      assert.equals("ab", box:GetText())
    end)

    it("clicks through PreClick, OnClick and PostClick, toggling check buttons", function()
      local cb = env.CreateFrame("CheckButton")
      local order = {}
      for _, s in ipairs({ "PreClick", "OnClick", "PostClick" }) do
        cb:SetScript(s, function(_, button) order[#order + 1] = s .. ":" .. button end)
      end
      fake.click(cb)
      assert.same({ "PreClick:LeftButton", "OnClick:LeftButton", "PostClick:LeftButton" }, order)
      assert.is_true(cb:GetChecked())
    end)

    it("does not click a hidden button, or one whose parent is hidden", function()
      local parent = env.CreateFrame("Frame")
      local b = env.CreateFrame("Button", nil, parent)
      local clicks = 0
      b:SetScript("OnClick", function() clicks = clicks + 1 end)
      b:Hide()
      fake.click(b)
      b:Show()
      parent:Hide()
      fake.click(b)
      assert.equals(0, clicks)
      parent:Show()
      fake.click(b)
      assert.equals(1, clicks)
    end)

    it("does not click a disabled button", function()
      local b = env.CreateFrame("Button")
      local n = 0
      b:SetScript("OnClick", function() n = n + 1 end)
      b:Disable()
      fake.click(b)
      assert.equals(0, n)
    end)

    it("sends OnLeave when a widget under the mouse is hidden", function()
      local b = env.CreateFrame("Button")
      local events = {}
      b:SetScript("OnEnter", function() events[#events + 1] = "enter" end)
      b:SetScript("OnLeave", function() events[#events + 1] = "leave" end)
      fake.enter(b)
      assert.is_true(b:IsMouseOver())
      b:Hide()
      assert.same({ "enter", "leave" }, events)
      assert.is_false(b:IsMouseOver())
    end)

    it("is visible only when every parent is shown", function()
      local p = env.CreateFrame("Frame")
      local c = env.CreateFrame("Frame", nil, p)
      p:Hide()
      assert.is_false(fake.visible(c))
      p:Show()
      assert.is_true(fake.visible(c))
    end)

    it("dispatches events to the frames registered for them", function()
      local f = env.CreateFrame("Frame")
      local got
      f:RegisterEvent("PLAYER_ENTERING_WORLD")
      f:SetScript("OnEvent", function(_, e, a) got = e .. ":" .. tostring(a) end)
      fake.fire("PLAYER_ENTERING_WORLD", true)
      fake.fire("ZONE_CHANGED_NEW_AREA")
      assert.equals("PLAYER_ENTERING_WORLD:true", got)
    end)
  end)

  describe("templates", function()
    it("gives UIPanelButtonTemplate a GameFontNormal font string", function()
      local b = env.CreateFrame("Button", nil, env.UIParent, "UIPanelButtonTemplate")
      b:SetText("Save")
      assert.equals("Save", b:GetFontString():GetText())
      assert.equals("GameFontNormal", b:GetFontString():GetFontObject())
    end)

    it("makes UIPanelCloseButton hide its parent", function()
      local f = env.CreateFrame("Frame")
      local close = env.CreateFrame("Button", nil, f, "UIPanelCloseButton")
      fake.click(close)
      assert.is_false(f:IsShown())
    end)

    it("gives UICheckButtonTemplate a Text font string", function()
      local cb = env.CreateFrame("CheckButton", nil, nil, "UICheckButtonTemplate")
      assert.equals("FontString", cb.Text:GetObjectType())
    end)

    -- CheckButtonTemplates.xml:50-64 and SharedUIPanelTemplates.lua:1088-1091 (the alias).
    it("makes UICheckButtonTemplate 32x32 with $parentText (.Text and .text) on its right", function()
      local cb = env.CreateFrame("CheckButton", "PlayerCodexSpecBox", nil, "UICheckButtonTemplate")
      assert.same({ 32, 32 }, { cb:GetSize() })
      assert.equals("PlayerCodexSpecBoxText", cb.Text:GetName())
      assert.is_true(rawequal(cb.Text, env.PlayerCodexSpecBoxText))
      assert.is_true(rawequal(cb.Text, cb.text))
      assert.equals("GameFontNormalSmall", cb.Text:GetFontObject())
      assert.same({ { "LEFT", cb, "RIGHT", -2, 0 } }, cb.Text.points)
      local anonymous = env.CreateFrame("CheckButton", nil, nil, "UICheckButtonTemplate")
      assert.is_nil(anonymous.Text:GetName())
    end)

    it("flips a check button before its OnClick runs", function()
      local cb = env.CreateFrame("CheckButton", nil, env.UIParent, "UICheckButtonTemplate")
      local seen = {}
      cb:SetScript("OnClick", function(self) seen[#seen + 1] = self:GetChecked() end)
      fake.click(cb)
      fake.click(cb)
      assert.same({ true, false }, seen)
    end)

    -- TASK-013 (HL1): SharedUIPanelTemplates.xml:687-720 (live :660-693): the portrait base
    -- with its named close button, plus $parentInset (InsetFrameTemplate) at TOPLEFT 4, -60
    -- and BOTTOMRIGHT -6, 26.
    it("HL1 gives ButtonFrameTemplate the portrait frame's parts and a named inset", function()
      local f = env.CreateFrame("Frame", "PlayerCodexSpecButtonFrame", env.UIParent, "ButtonFrameTemplate")
      assert.same({ 338, 424 }, { f:GetSize() })
      f:SetTitle("Codex")
      assert.equals("Codex", f:GetTitleText():GetText())
      assert.is_true(rawequal(f.CloseButton, env.PlayerCodexSpecButtonFrameCloseButton))
      assert.equals("UIPanelCloseButton", f.CloseButton.template)
      assert.is_true(rawequal(f.Inset, env.PlayerCodexSpecButtonFrameInset))
      assert.equals("InsetFrameTemplate", f.Inset.template)
      assert.same({ { "TOPLEFT", f, "TOPLEFT", 4, -60 }, { "BOTTOMRIGHT", f, "BOTTOMRIGHT", -6, 26 } }, f.Inset.points)
      f:SetPortraitToAsset("x")
      assert.equals("x", f:GetPortrait():GetTexture())
    end)

    it("applies each template of a comma-separated list", function()
      ui.TEMPLATES.PlayerCodexSpecTemplate = function(w) w.fromSpec = true end
      local ok, b = pcall(env.CreateFrame, "Button", nil, nil, "UIPanelButtonTemplate, PlayerCodexSpecTemplate")
      ui.TEMPLATES.PlayerCodexSpecTemplate = nil
      assert.is_true(ok)
      assert.is_true(b.fromSpec)
      assert.is_table(b:GetFontString())
    end)

    it("raises on an unknown template", function()
      assert.has_error(function() env.CreateFrame("Frame", nil, nil, "NoSuchTemplate") end)
    end)

    it("raises on any secure template", function()
      for _, t in ipairs({ "SecureActionButtonTemplate", "SecureHandlerBaseTemplate", "SecureUnitButtonTemplate" }) do
        assert.has_error(function() env.CreateFrame("Button", nil, nil, t) end)
      end
    end)
  end)

  -- 1.5.0 (TASK-058): PanelTabButtonTemplate and the tab helpers (Mainline/SharedUIPanelTemplates, Forever =
  -- live), and Frame:SetID / GetID.
  describe("TB the panel tabs", function()
    local function tabs()
      local f = fake.newFrame("Frame", nil, env.UIParent)
      f:SetSize(420, 466)
      local a = env.CreateFrame("Button", nil, f, "PanelTabButtonTemplate")
      local b = env.CreateFrame("Button", nil, f, "PanelTabButtonTemplate")
      a:SetText("My notes")
      b:SetText("Guild notes")
      return f, a, b
    end

    it("TB1 a tab joins its parent's Tabs, 32 high, its text centred 2 up, its sides 35 wide", function()
      local f, a, b = tabs()
      assert.same({ a, b }, f.Tabs)
      assert.equals(32, a:GetHeight())
      assert.same({ "CENTER", a, "CENTER", 0, 2 }, a.Text.points[1])
      assert.equals(35, a.Left:GetWidth())
      assert.equals(35, a.Right:GetWidth())
    end)

    it("TB2 OnShow sizes a tab to its text and 20, never under its two sides", function()
      local _, a = tabs()
      a:SetText(("Guild notes "):rep(3))
      a:Hide()
      a:Show()
      assert.is_true(a.Text:GetStringWidth() + 20 > 70)
      assert.equals(a.Text:GetStringWidth() + 20, a:GetWidth())
      a:SetText("X")
      a:Hide()
      a:Show()
      assert.equals(70, a:GetWidth())
    end)

    it("TB3 SetNumTabs chains each tab 3 right of the last; SetTab lights the chosen one and disables it", function()
      local f, a, b = tabs()
      env.PanelTemplates_SetNumTabs(f, 2)
      assert.same({ "TOPLEFT", a, "TOPRIGHT", 3, 0 }, b.points[1])
      env.PanelTemplates_SetTab(f, 2)
      assert.equals(2, env.PanelTemplates_GetSelectedTab(f))
      assert.is_false(b:IsEnabled())
      assert.is_true(b.LeftActive:IsShown())
      assert.is_false(b.Left:IsShown())
      assert.same({ "CENTER", b, "CENTER", 0, -3 }, b.Text.points[#b.Text.points])
      assert.is_true(a:IsEnabled())
      assert.is_false(a.LeftActive:IsShown())
      assert.is_true(a.Left:IsShown())
      env.PanelTemplates_SetTab(f, 1)
      assert.is_true(b:IsEnabled())
      assert.is_false(a:IsEnabled())
    end)

    it("TB4 a frame's id is 0 until set", function()
      local f = fake.newFrame("Frame", nil, env.UIParent)
      assert.equals(0, f:GetID())
      f:SetID(3)
      assert.equals(3, f:GetID())
    end)
  end)

  describe("GameTooltip", function()
    it("records owner and lines", function()
      local b = env.CreateFrame("Button")
      env.GameTooltip:SetOwner(b, "ANCHOR_RIGHT")
      env.GameTooltip:SetText("Edit note")
      env.GameTooltip:AddLine("Bob", 1, 1, 1)
      assert.equals(b, fake.tooltip.owner)
      assert.equals("Edit note", fake.tooltip.lines[1][1])
      assert.equals("Bob", fake.tooltip.lines[2][1])
    end)

    -- TASK-011: SetOwner(owner, anchor, x, y), the line calls and the minimum width as
    -- Blizzard passes them (SharedTooltipTemplates.lua:166-200,
    -- FrameAPITooltipDocumentation.lua:47, :94).
    it("keeps the anchor and offsets, and starts a new tooltip with no lines and no minimum width", function()
      local a, b = env.CreateFrame("Button"), env.CreateFrame("Button")
      local tip = env.GameTooltip
      tip:SetOwner(a, "ANCHOR_RIGHT")
      tip:AddLine("old")
      tip:SetMinimumWidth(268)
      tip:SetOwner(b, "ANCHOR_TOPLEFT", 4, -2)
      assert.equals(b, fake.tooltip.owner)
      assert.equals("ANCHOR_TOPLEFT", fake.tooltip.anchor)
      assert.same({ 4, -2 }, fake.tooltip.offset)
      assert.same({}, fake.tooltip.lines)
      assert.same({ 0, false }, { tip:GetMinimumWidth() })
      assert.is_true(tip:IsOwned(b))
      assert.is_false(tip:IsOwned(a))
    end)

    it("keeps each line's texts, colours, wrap and offset as Blizzard passes them", function()
      local tip = env.GameTooltip
      tip:SetOwner(env.UIParent, "ANCHOR_NONE")
      tip:AddLine("plain")
      tip:AddLine("wrapped", .1, .2, .3, true, 8)
      tip:AddDoubleLine("left", "right", .1, .2, .3, .4, .5, .6, true, 2)
      assert.same({
        { "plain" },
        { "wrapped", .1, .2, .3, wrap = true, leftOffset = 8 },
        { "left", .1, .2, .3, right = "right", rr = .4, rg = .5, rb = .6, wrap = true, leftOffset = 2 },
      }, fake.tooltip.lines)
      assert.equals(3, tip:NumLines())
    end)

    it("keeps the minimum width and whether it is forced", function()
      local tip = env.GameTooltip
      tip:SetMinimumWidth(250)
      assert.same({ 250, false }, { tip:GetMinimumWidth() })
      tip:SetMinimumWidth(140, true)
      assert.same({ 140, true }, { tip:GetMinimumWidth() })
    end)
  end)

  -- TASK-012: SetUnit processes the unit's data as TooltipDataHandler.lua:241-300 does,
  -- and GetUnit is TooltipUtil.GetDisplayedUnit (TooltipUtil.lua:34-42).
  describe("GameTooltip unit data", function()
    local U
    -- Without the addon: its own unit post-call (Integrations/Tooltip.lua) registers at login.
    before_each(function()
      _, env, fake = ui.load({ strict_safe = false, files = {} })
      U = env.Enum.TooltipDataType.Unit
      fake.units.mouseover = { guid = "Player-1-0001", name = "Thrall", second = "Doomhammer", player = true,
        lines = { "Thrall Doomhammer", "Level 60 Orc Warrior (Player)" } }
    end)

    it("adds Blizzard's lines, runs the unit post-calls with the unit's data, then shows", function()
      local tip, seen = env.GameTooltip, {}
      env.TooltipDataProcessor.AddTooltipPostCall(U, function(t, data)
        seen[#seen + 1] = { t:NumLines(), t:IsShown(), data.type, data.guid, (select(2, t:GetUnit())) }
      end)
      tip:SetOwner(env.UIParent, "ANCHOR_NONE")
      tip:AddLine("stale")
      assert.is_true(tip:SetUnit("mouseover"))
      assert.same({ { 2, false, U, "Player-1-0001", "mouseover" } }, seen)
      assert.same({ { "Thrall Doomhammer" }, { "Level 60 Orc Warrior (Player)" } }, fake.tooltip.lines)
      assert.is_true(tip:IsShown())
    end)

    it("hides for a unit the client does not know, and runs no post-call", function()
      local tip, ran = env.GameTooltip, false
      env.TooltipDataProcessor.AddTooltipPostCall(U, function() ran = true end)
      tip:Show()
      assert.is_false(tip:SetUnit("target"))
      assert.is_false(tip:IsShown())
      assert.is_false(ran)
    end)

    it("reads back name, token and guid, and nothing once the tooltip is owned anew", function()
      local tip = env.GameTooltip
      tip:SetUnit("mouseover")
      assert.same(pack("Thrall", "mouseover", "Player-1-0001"), pack(tip:GetUnit()))
      tip:SetOwner(env.UIParent, "ANCHOR_NONE")
      assert.equals(0, select("#", tip:GetUnit()))
    end)

    it("reads nothing back when the primary data is another type's", function()
      fake.tooltip.data = { type = env.Enum.TooltipDataType.Item, guid = "Player-1-0001" }
      assert.equals(0, select("#", env.GameTooltip:GetUnit()))
    end)

    it("gives the guid alone for a unit without a token, and a secret token as it is", function()
      local tip = env.GameTooltip
      fake.units.mouseover.token = false
      tip:SetUnit("mouseover")
      assert.same(pack(nil, nil, "Player-1-0001"), pack(tip:GetUnit()))
      local s = secret.new("string")
      fake.units.mouseover.token = s
      local name, unit, guid = tip:GetUnit()
      assert.is_true(rawequal(s, unit))
      assert.is_true(secret.is(name))
      assert.equals("Player-1-0001", guid)
    end)

    it("has GetUnit on GameTooltip (GameTooltipTemplate) only, not on a plain GameTooltip widget", function()
      assert.is_function(env.GameTooltip.GetUnit)
      assert.is_nil(env.CreateFrame("GameTooltip", nil, env.UIParent).GetUnit)
    end)
  end)

  describe("secret values", function()
    it("installs canaccessvalue and issecretvalue that reject the sentinel", function()
      local before = fake.secretCalls.canaccessvalue
      assert.is_false(env.canaccessvalue(secret.new("string")))
      assert.is_true(env.issecretvalue(secret.new("number")))
      assert.equals(before + 1, fake.secretCalls.canaccessvalue)
    end)
  end)
end)

describe("ui.load options", function()
  local root
  before_each(function() root = shell.tmpdir() end)
  after_each(function() shell.rm(root) end)

  local function addonDir(source)
    local dir = root .. "/PlayerCodex"
    shell.write(dir .. "/Core/A.lua", source)
    return dir
  end

  -- An event logger: the files' view of PlayerCodexDB at load and at ADDON_LOADED.
  local LOGGER = [[
      local name, ns = ...
      ns.name, ns.atLoad, ns.events = name, PlayerCodexDB, {}
      local f = CreateFrame("Frame")
      f:RegisterEvent("ADDON_LOADED")
      f:RegisterEvent("PLAYER_LOGIN")
      f:SetScript("OnEvent", function(_, e, ...)
        local parts = { e }
        for i = 1, select("#", ...) do parts[#parts + 1] = tostring((select(i, ...))) end
        ns.events[#ns.events + 1] = table.concat(parts, ":")
        if e == "ADDON_LOADED" then ns.atEvent = PlayerCodexDB end
      end)
    ]]

  local function loadLogger(opts)
    opts.dir, opts.files, opts.strict_safe = addonDir(LOGGER), { "Core/A.lua" }, false
    return ui.load(opts)
  end

  it("loads the files with the addon name, then fires ADDON_LOADED(name, false) and PLAYER_LOGIN", function()
    local ns, env = loadLogger({})
    assert.same({}, env.errors)
    assert.equals("PlayerCodex", ns.name)
    assert.same({ "ADDON_LOADED:PlayerCodex:false", "PLAYER_LOGIN" }, ns.events)
  end)

  it("with name, hands the files that folder name and fires ADDON_LOADED with it", function()
    local ns, env = loadLogger({ name = "PlayerCodex-main" })
    assert.same({}, env.errors)
    assert.equals("PlayerCodex-main", ns.name)
    assert.same({ "ADDON_LOADED:PlayerCodex-main:false", "PLAYER_LOGIN" }, ns.events)
  end)

  -- The client runs an addon's files, then assigns its SavedVariables, then fires
  -- ADDON_LOADED (warcraft.wiki.gg AddOn loading process; C-side).
  it("assigns the SavedVariables after the files ran and before ADDON_LOADED, as a copy", function()
    local db = { notes = { Bob = 1 } }
    local ns, env = loadLogger({ db = db })
    assert.is_nil(ns.atLoad)
    assert.same(db, ns.atEvent)
    assert.is_false(rawequal(db, ns.atEvent))
    assert.is_true(rawequal(ns.atEvent, env.PlayerCodexDB))
  end)

  it("leaves what the files set when the saved file has no such variable, and replaces it when it has", function()
    local source = "PlayerCodexDB = { fresh = true }"
    local _, env = ui.load({ dir = addonDir(source), files = { "Core/A.lua" }, strict_safe = false })
    assert.same({ fresh = true }, env.PlayerCodexDB)
    _, env = ui.load({ dir = addonDir(source), files = { "Core/A.lua" }, strict_safe = false, db = { saved = 1 } })
    assert.same({ saved = 1 }, env.PlayerCodexDB)
    _, env = ui.load({ dir = addonDir(source), files = { "Core/A.lua" }, strict_safe = false, db = false })
    assert.is_false(env.PlayerCodexDB)
  end)

  it("registers opts.strings right after Locales/Locale.lua, so a translation file loaded later overrides them (as the client loads a locale's file)", function()
    local ns = ui.load({ files = { "Locales/Locale.lua", "Locales/deDE.lua" }, locale = "deDE",
      strings = { ["Codex Note"] = "PSEUDO", ["Zzz only pseudo"] = "PSEUDO ONLY" }, strict_safe = false, login = false })
    assert.equals("Kodex-Notiz", ns.L["Codex Note"]) -- deDE.lua, loaded after the strings, wins
    assert.equals("PSEUDO ONLY", ns.L["Zzz only pseudo"]) -- a key deDE.lua lacks keeps the pseudo string
  end)

  it("does not log the SavedVariables as the addon's write", function()
    local _, env = ui.load({ dir = addonDir("local x = 1"), files = { "Core/A.lua" }, strict_safe = false, db = {} })
    assert.same({}, env.PlayerCodexDB)
    assert.same({}, addon.writes(env))
  end)

  it("with login = false assigns the SavedVariables but fires neither event", function()
    local ns, env, fake = loadLogger({ db = { a = 1 }, login = false })
    assert.same({}, ns.events)
    assert.same({ a = 1 }, env.PlayerCodexDB)
    assert.is_false(fake.loggedIn)
    fake.fire("ADDON_LOADED", "Other", false)
    fake.fire("ADDON_LOADED", "PlayerCodex", false)
    assert.same({ "ADDON_LOADED:Other:false", "ADDON_LOADED:PlayerCodex:false" }, ns.events)
  end)

  it("lists the TOC files before an entry, and raises for one not in the TOC", function()
    local entry = "Core/Init.lua"
    local files = ui.filesBefore(entry)
    assert.is_true(#files > 0)
    assert.same({ unpack(ui.FILES, 1, #files) }, files)
    assert.equals(entry, ui.FILES[#files + 1])
    assert.same({}, ui.filesBefore(ui.FILES[1]))
    local ok, err = pcall(ui.filesBefore, "Core/Nope.lua")
    assert.is_false(ok)
    assert.truthy(tostring(err):find("Core/Nope.lua is not in the TOC", 1, true))
  end)

  it("applies globals, wrap and without before the files load", function()
    local dir = addonDir([[
      local _, ns = ...
      ns.extra, ns.locale, ns.timer = MyGlobal, GetLocale(), C_Timer
    ]])
    local ns = ui.load({
      dir = dir, files = { "Core/A.lua" },
      globals = { MyGlobal = 7 },
      wrap = { GetLocale = function(orig) return function() return "de" .. orig() end end },
      without = { "C_Timer" },
    })
    assert.equals(7, ns.extra)
    assert.equals("deenUS", ns.locale)
    assert.is_nil(ns.timer)
  end)

  it("reads the file list from a TOC: .lua entries only, in order, with / separators", function()
    shell.write(root .. "/PlayerCodex/PlayerCodex_Mainline.toc", table.concat({
      "## Interface: 120105",
      "## Title: Player Codex",
      "# a comment",
      "Locales\\enUS.lua",
      "UI\\Frames.xml",
      "",
      "Core\\Guard.lua",
      "Core\\Store.lua",
      "UI\\Main.lua",
    }, "\n"))
    assert.same({ "Locales/enUS.lua", "Core/Guard.lua", "Core/Store.lua", "UI/Main.lua" },
      ui.tocFiles(root .. "/PlayerCodex"))
  end)
end)

-- Blizzard_SharedXML/ClassColors.lua:1 and Blizzard_FrameXMLBase/Constants.lua:37: both
-- tables are globals on every client; spec/helpers/classes.lua builds them.
describe("class tables", function()
  local classes = require("spec.helpers.classes")
  for _, c in ipairs({ "forever", "retail", "retail_ptr", "classic" }) do
    it("RAID_CLASS_COLORS and LOCALIZED_CLASS_NAMES_MALE as classes.lua builds them, fresh per load, on " .. c, function()
      local _, env = ui.load({ client = c, files = {} })
      local colors, names = classes.raidClassColors(), classes.localizedNames()
      for _, f in ipairs(classes.FILES) do
        assert.same({ colors[f].r, colors[f].g, colors[f].b }, { env.RAID_CLASS_COLORS[f]:GetRGB() })
        assert.equals(names[f], env.LOCALIZED_CLASS_NAMES_MALE[f])
      end
      local _, again = ui.load({ client = c, files = {} })
      assert.is_false(rawequal(env.RAID_CLASS_COLORS, again.RAID_CLASS_COLORS))
      assert.is_false(rawequal(env.LOCALIZED_CLASS_NAMES_MALE, again.LOCALIZED_CLASS_NAMES_MALE))
    end)
  end
end)

describe("ui.spy", function()
  it("counts calls, keeps their args and calls through", function()
    local t = { f = function(a, b) return a + b end }
    local spy = ui.spy(t, "f")
    assert.equals(3, t.f(1, 2))
    assert.equals(1, spy.n)
    assert.same({ n = 2, 1, 2 }, spy.calls[1])
  end)
end)

-- The fakes follow the real client code; each block cites the Blizzard source it
-- mirrors (Forever 1.60.1 unless marked live).
describe("API fakes", function()
  local env, fake, T, State
  -- strict_safe off: these specs test the fake itself with plain handlers. No addon
  -- files: the addon's own registrations (the menu entry's 18 tags) stay out.
  before_each(function()
    _, env, fake = ui.load({ strict_safe = false, files = {} })
    T, State = env.Enum.AddOnRestrictionType, env.Enum.AddOnRestrictionState
  end)

  -- A frame that records what OnEvent saw.
  local function listener(event, onEvent)
    local f = env.CreateFrame("Frame")
    f:RegisterEvent(event)
    f:SetScript("OnEvent", onEvent)
    return f
  end

  -- The client's enum values as recorded in spec/fixtures/blizzard/facts.lua (with the
  -- Blizzard source of each), so no spec restates a value the fake defines.
  local facts = dofile("spec/fixtures/blizzard/facts.lua")

  -- TASK-016: the fake C_Timer.After refuses what the client refuses.
  it("C_Timer.After refuses a callback that is no function (UITimerDocumentation.lua:11-19)", function()
    for _, v in ipairs({ false, 1, "f", {} }) do
      assert.has_error(function() env.C_Timer.After(0, v) end, "C_Timer.After: callback must be a function")
    end
    assert.has_error(function() env.C_Timer.After(0, nil) end, "C_Timer.After: callback must be a function")
    assert.same({}, fake.timerDelays)
  end)

  -- TASK-053: time for timers. GetTime() (UtilDocumentation: seconds since the client started, a float)
  -- reads fake.now; fake.advance(s) moves it and runs each C_Timer callback whose delay has passed, in
  -- the order they come due (then queue order), including one queued meanwhile that comes due in the
  -- window. flush() still runs everything queued, whatever the delay.
  it("advance runs timers as they come due, and GetTime follows", function()
    local ran = {}
    local start = env.GetTime()
    env.C_Timer.After(2, function() ran[#ran + 1] = "two" end)
    env.C_Timer.After(0.25, function()
      ran[#ran + 1] = "quarter@" .. (env.GetTime() - start)
      env.C_Timer.After(0.25, function() ran[#ran + 1] = "half@" .. (env.GetTime() - start) end)
    end)
    fake.advance(0.2)
    assert.same({}, ran)
    fake.advance(0.3)
    assert.same({ "quarter@0.25", "half@0.5" }, ran)
    assert.equals(start + 0.5, env.GetTime())
    fake.advance(1.5)
    assert.same({ "quarter@0.25", "half@0.5", "two" }, ran)
  end)

  it("advance runs the timers due in one step in due order, not queue order", function()
    local ran = {}
    env.C_Timer.After(2, function() ran[#ran + 1] = "late" end)
    env.C_Timer.After(1, function() ran[#ran + 1] = "early" end)
    fake.advance(3)
    assert.same({ "early", "late" }, ran)
  end)

  it("flush still runs every queued timer at once, and advance then finds none", function()
    local ran = 0
    env.C_Timer.After(100, function() ran = ran + 1 end)
    env.flush()
    assert.equals(1, ran)
    fake.advance(200)
    assert.equals(1, ran)
  end)

  it("define each tooltip data type it has with its recorded value", function()
    assert.is_number(env.Enum.TooltipDataType.Unit)
    for name, value in pairs(env.Enum.TooltipDataType) do
      assert.equals(facts.TooltipDataType[name], value, name)
    end
    assert.same(facts.TooltipDataType, env.Enum.TooltipDataType)
  end)

  -- TASK-012: the unit APIs answer from fake.units (UnitDocumentation.lua; GetGuildInfo
  -- as TabardFrame.lua:91 reads it).
  describe("units", function()
    before_each(function()
      fake.units.party1 = { guid = "Player-1-0002", name = "Jaina", second = "Proudmoore", player = true,
        class = { "Mage", "MAGE", 8 }, race = { "Human", "Human", 1 }, level = 60,
        guild = { "Kirin Tor", "Archmage", 0 } }
      fake.units.target = { guid = "Creature-0-1", name = "Hogger", player = false, level = -1 }
    end)

    it("answer for the unit a token names", function()
      local calls = #fake.apiCalls
      assert.equals("Player-1-0002", env.UnitGUID("party1"))
      assert.same({ "UnitGUID", "party1" }, fake.apiCalls[calls + 1])
      assert.same(pack("Jaina", "Proudmoore"), pack(env.UnitName("party1")))
      assert.same(pack("Hogger", nil), pack(env.UnitName("target")))
      assert.is_true(env.UnitIsPlayer("party1"))
      assert.is_false(env.UnitIsPlayer("target"))
      assert.same(pack("Mage", "MAGE", 8), pack(env.UnitClass("party1")))
      assert.same(pack("Human", "Human", 1), pack(env.UnitRace("party1")))
      assert.equals(60, env.UnitLevel("party1"))
      assert.equals(-1, env.UnitLevel("target"))
      assert.same(pack("Kirin Tor", "Archmage", 0), pack(env.GetGuildInfo("party1")))
    end)

    it("know nothing of an unknown or nil unit, nor a class, race or guild not set", function()
      assert.is_nil(env.UnitGUID("focus"))
      assert.is_nil(env.UnitName("focus"))
      assert.is_false(env.UnitIsPlayer("focus"))
      assert.is_false(env.UnitIsPlayer(nil))
      assert.equals(0, env.UnitLevel("focus"))
      for _, token in ipairs({ "focus", "target" }) do
        assert.equals(0, select("#", env.UnitClass(token)))
        assert.equals(0, select("#", env.UnitRace(token)))
        assert.equals(0, select("#", env.GetGuildInfo(token)))
      end
    end)

    it("find a token by guid (a secret guid too), or its override, or nothing", function()
      assert.equals("party1", env.UnitTokenFromGUID("Player-1-0002"))
      assert.is_nil(env.UnitTokenFromGUID("Player-1-9999"))
      local g = secret.new("string")
      fake.units.party1.guid = g
      assert.equals("party1", env.UnitTokenFromGUID(g))
      fake.units.party1.token = false
      assert.is_nil(env.UnitTokenFromGUID(g))
      local s = secret.new("string")
      fake.units.party1.token = s
      assert.is_true(rawequal(s, env.UnitTokenFromGUID(g)))
    end)

    it("tell whether two tokens name the same unit, secretly when either identity is", function()
      fake.units.mouseover = { guid = "Player-1-0002", name = "Jaina", player = true }
      assert.is_true(env.UnitIsUnit("party1", "mouseover"))
      assert.is_false(env.UnitIsUnit("party1", "target"))
      assert.is_false(env.UnitIsUnit("party1", "focus"))
      assert.is_false(env.UnitIsUnit("focus", "raid1"))
      fake.units.target.guid = secret.new("string")
      assert.is_true(secret.is(env.UnitIsUnit("party1", "target")))
    end)

    it("hand back secret fields as they are", function()
      local name, class = secret.new("string"), secret.new("string")
      fake.units.party1.name, fake.units.party1.class = name, { class, "MAGE", 8 }
      assert.is_true(rawequal(name, (env.UnitName("party1"))))
      assert.is_true(rawequal(class, (env.UnitClass("party1"))))
    end)

    -- SecretArguments: AllowedWhenTainted takes a secret from the addon and answers
    -- secretly; AllowedWhenUntainted raises for it, as the addon is tainted code.
    it("refuse a secret argument where only untainted code may pass one", function()
      local s = secret.new("string")
      for _, name in ipairs({ "UnitGUID", "UnitIsPlayer", "UnitClass", "UnitRace", "UnitLevel" }) do
        assert.has_error(function() env[name](s) end, name .. ": a secret argument from tainted code")
      end
      assert.has_error(function() env.UnitIsUnit("party1", s) end, "UnitIsUnit: a secret argument from tainted code")
      assert.has_error(function() env.UnitIsUnit(s, "party1") end, "UnitIsUnit: a secret argument from tainted code")
      assert.is_true(secret.is(env.UnitName(s)))
    end)

    -- TASK-008: the logged-in character, UnitNameUnmodified and the restriction flags.
    it("know the logged-in character as player: a surname on Forever, no realm on Retail", function()
      assert.same(pack("Arthas", "Menethil"), pack(env.UnitName("player")))
      assert.is_true(env.UnitIsPlayer("player"))
      fake.units.focus = fake.units.player
      assert.is_true(env.UnitIsUnit("focus", "player"))
      assert.is_false(env.UnitIsUnit("party1", "player"))
      local _, renv = ui.load({ client = "retail", strict_safe = false, files = {} })
      assert.same(pack("Arthas", nil), pack(renv.UnitName("player")))
    end)

    it("answer UnitNameUnmodified as UnitName, and nothing for an unknown unit", function()
      assert.same(pack("Jaina", "Proudmoore"), pack(env.UnitNameUnmodified("party1")))
      assert.same(pack("Hogger", nil), pack(env.UnitNameUnmodified("target")))
      assert.equals(0, select("#", env.UnitNameUnmodified("focus")))
      assert.has_error(function() env.UnitNameUnmodified(secret.new("string")) end,
        "UnitNameUnmodified: a secret argument from tainted code")
    end)

    it("hide identity under identityRestricted, while UnitName stays readable", function()
      fake.units.party1.identityRestricted = true
      assert.same(pack("Jaina", "Proudmoore"), pack(env.UnitName("party1")))
      local name, second = env.UnitNameUnmodified("party1")
      assert.is_true(secret.is(name) and secret.is(second))
      local class = pack(env.UnitClass("party1"))
      local race = pack(env.UnitRace("party1"))
      assert.same({ 3, 3 }, { class.n, race.n })
      for i = 1, 3 do assert.is_true(secret.is(class[i]) and secret.is(race[i])) end
      assert.equals("number", secret.type(class[3]))
      assert.equals(60, env.UnitLevel("party1"))
    end)

    it("hide both name parts under nameRestricted, a missing one staying nil", function()
      fake.units.party1.nameRestricted = true
      local name, second = env.UnitName("party1")
      assert.is_true(secret.is(name) and secret.is(second))
      assert.equals("Jaina", (env.UnitNameUnmodified("party1")))
      fake.units.party1.second = nil
      local before = #fake.apiCalls
      local n = pack(env.UnitName("party1"))
      assert.is_true(secret.is(n[1]))
      assert.is_nil(n[2])
      assert.equals(before + 1, #fake.apiCalls) -- one recorded call
      assert.same({ "UnitName", "party1" }, fake.apiCalls[before + 1])
    end)
  end)

  -- TASK-051: the group the player is in. IsInGroup, IsInRaid and GetNumGroupMembers are C
  -- globals Blizzard reads bare (LFGFrame.lua:294, Blizzard_RaidUI.lua:282,
  -- Blizzard_PVPUI.lua:740); the party is "party"..i (LFGFrame.lua:317-318), its count with the
  -- player. C_PartyInfo.UninviteUnit(name, reason, exactNameMatch) (PartyInfoDocumentation.lua:
  -- 596-607) is what every kick calls (UnitPopupSharedButtonMixins.lua:620-624).
  describe("group", function()
    it("answers no group by default", function()
      assert.is_false(env.IsInGroup())
      assert.is_false(env.IsInRaid())
      assert.equals(0, env.GetNumGroupMembers())
    end)

    it("answers a party from fake.group, counting the player", function()
      fake.group = { kind = "party", units = { "party1", "party2" } }
      assert.is_true(env.IsInGroup())
      assert.is_false(env.IsInRaid())
      assert.equals(3, env.GetNumGroupMembers())
    end)

    it("answers a raid", function()
      fake.group = { kind = "raid", units = { "party1" } }
      assert.is_true(env.IsInGroup())
      assert.is_true(env.IsInRaid())
    end)

    it("records each kick, and a post-hook on it runs after the original", function()
      local order = {}
      local original = env.C_PartyInfo.UninviteUnit
      env.hooksecurefunc(env.C_PartyInfo, "UninviteUnit", function(name)
        order[#order + 1] = tostring(name) .. " hooked after " .. #fake.uninvited .. " recorded"
      end)
      assert.are_not.equal(original, env.C_PartyInfo.UninviteUnit)
      env.C_PartyInfo.UninviteUnit("Thrall", nil, true)
      assert.same({ { "Thrall", nil, true } }, fake.uninvited)
      assert.same({ "Thrall hooked after 1 recorded" }, order)
    end)
  end)

  -- TASK-051: the chat frame's messages and a click on a link in it. ChatFrame1 is a
  -- ScrollingMessageFrame (FloatingChatFrame.xml:709-716) and DEFAULT_CHAT_FRAME; Blizzard prints a
  -- system line as AddMessage(text, info.r, info.g, info.b, info.id) with ChatTypeInfo["SYSTEM"]
  -- (LFGFrame.lua:262-263). A link click: OnHyperlinkClick (ChatFrame.lua:19-25) -> SetItemRef
  -- (ItemRef.lua:6-12) -> LinkUtil.ProcessLink; an addon: link triggers EventRegistry "SetItemRef"
  -- (ItemRefHandlersShared.lua:279-282).
  describe("chat", function()
    it("records each message ChatFrame1, the default chat frame, adds", function()
      assert.is_true(rawequal(env.ChatFrame1, env.DEFAULT_CHAT_FRAME))
      assert.equals("ScrollingMessageFrame", env.ChatFrame1.kind)
      local info = env.ChatTypeInfo.SYSTEM
      env.DEFAULT_CHAT_FRAME:AddMessage("hello", info.r, info.g, info.b, info.id)
      assert.same({ { frame = env.ChatFrame1, text = "hello", r = 1, g = 1, b = 0, id = info.id } }, fake.chat)
      assert.is_number(info.id)
    end)

    it("passes a click on an addon link to the SetItemRef callbacks, as the client does", function()
      local seen = {}
      env.EventRegistry:RegisterCallback("SetItemRef", function(owner, link, text, button, frame)
        seen[#seen + 1] = { owner, link, text, button, frame }
      end, "me")
      assert.is_true(fake.clickLink("addon:Me:x", "|Haddon:Me:x|h[x]|h", "LeftButton"))
      assert.same({ { "me", "addon:Me:x", "|Haddon:Me:x|h[x]|h", "LeftButton", env.ChatFrame1 } }, seen)
    end)

    it("passes no other link type to them", function()
      local seen = 0
      env.EventRegistry:RegisterCallback("SetItemRef", function() seen = seen + 1 end, "me")
      assert.is_false(fake.clickLink("player:Thrall", "|Hplayer:Thrall|h[Thrall]|h", "LeftButton"))
      assert.equals(0, seen)
    end)
  end)

  -- TASK-053: addon messages (ChatInfoDocumentation.lua:469-482 RegisterAddonMessagePrefix, :516-533
  -- SendAddonMessage, :293-301 InChatMessagingLockdown; the results ChatConstantsDocumentation.lua:146-165),
  -- friends, ignores and the guild (FriendListDocumentation.lua IsIgnored, GetFriendInfo;
  -- GuildInfoDocumentation.lua:236-244 MemberExistsByName), UnitInParty by name, and a popup's edit box
  -- (GameDialog.lua:574-576 GetEditBox).
  describe("addon messages", function()
    it("records a sent message and answers Success", function()
      local R = env.Enum.SendAddonMessageResult
      assert.equals(0, env.C_ChatInfo.RegisterAddonMessagePrefix("PlayerCodex"))
      assert.is_true(fake.prefixes.PlayerCodex)
      assert.equals(R.Success, env.C_ChatInfo.SendAddonMessage("PlayerCodex", "hi", "WHISPER", "Thrall"))
      assert.same({ { "PlayerCodex", "hi", "WHISPER", "Thrall" } }, fake.addonSent)
    end)

    it("refuses a message over 255 bytes, a whisper without a target, a party message out of a group", function()
      local R = env.Enum.SendAddonMessageResult
      assert.equals(R.InvalidMessage, env.C_ChatInfo.SendAddonMessage("P", ("x"):rep(256), "WHISPER", "T"))
      assert.equals(R.TargetRequired, env.C_ChatInfo.SendAddonMessage("P", "x", "WHISPER"))
      assert.equals(R.NotInGroup, env.C_ChatInfo.SendAddonMessage("P", "x", "PARTY"))
      assert.same({}, fake.addonSent)
    end)

    it("refuses everything while chat messaging is locked down, and answers a set result", function()
      local R = env.Enum.SendAddonMessageResult
      fake.chatLockdown = true
      assert.is_true(env.C_ChatInfo.InChatMessagingLockdown())
      assert.equals(R.AddOnMessageLockdown, env.C_ChatInfo.SendAddonMessage("P", "x", "WHISPER", "T"))
      fake.chatLockdown = false
      fake.addonResult = R.AddonMessageThrottle
      assert.equals(R.AddonMessageThrottle, env.C_ChatInfo.SendAddonMessage("P", "x", "WHISPER", "T"))
      fake.addonResult = function(_, text) return text == "y" and R.TargetOffline or R.Success end
      assert.equals(R.TargetOffline, env.C_ChatInfo.SendAddonMessage("P", "y", "WHISPER", "T"))
      assert.same({}, fake.addonSent) -- a refused message is not sent
    end)

    it("delivers a received message to CHAT_MSG_ADDON for a registered prefix only", function()
      local got = {}
      listener("CHAT_MSG_ADDON", function(_, _, ...) got[#got + 1] = { ... } end)
      fake.receiveAddon("PlayerCodex", "hi", "WHISPER", "Thrall-ArgentDawn")
      assert.same({}, got)
      env.C_ChatInfo.RegisterAddonMessagePrefix("PlayerCodex")
      fake.receiveAddon("PlayerCodex", "hi", "WHISPER", "Thrall-ArgentDawn")
      assert.equals(1, #got)
      assert.same({ "PlayerCodex", "hi", "WHISPER", "Thrall-ArgentDawn" }, { got[1][1], got[1][2], got[1][3], got[1][4] })
    end)

    it("answers ignores, friends and guild members from the fake's lists", function()
      fake.ignored = { Garrosh = true }
      fake.friends = { Jaina = true }
      fake.guildMembers = { Anduin = true }
      assert.is_true(env.C_FriendList.IsIgnored("Garrosh"))
      assert.is_false(env.C_FriendList.IsIgnored("Jaina"))
      assert.equals("Jaina", env.C_FriendList.GetFriendInfo("Jaina").name)
      assert.is_nil(env.C_FriendList.GetFriendInfo("Garrosh"))
      assert.is_true(env.C_GuildInfo.MemberExistsByName("Anduin"))
      assert.is_false(env.C_GuildInfo.MemberExistsByName("Jaina"))
    end)

    it("answers UnitInParty for a party member's token or name, and the instance group's category", function()
      fake.units.party1 = { name = "Thrall", second = "Kazzak", player = true }
      fake.group = { kind = "party", units = { "party1" }, instance = true }
      assert.is_true(env.UnitInParty("party1"))
      assert.is_true(env.UnitInParty("Thrall-Kazzak"))
      assert.is_true(env.UnitInParty("Thrall"))
      assert.is_false(env.UnitInParty("Jaina"))
      assert.is_true(env.IsInGroup(env.LE_PARTY_CATEGORY_INSTANCE))
      fake.group.instance = nil
      assert.is_false(env.IsInGroup(env.LE_PARTY_CATEGORY_INSTANCE))
      assert.is_true(env.IsInGroup(env.LE_PARTY_CATEGORY_HOME))
    end)

    it("presses Enter in a popup's edit box through EditBoxOnEnterPressed, and hides popups by which", function()
      local got
      env.StaticPopupDialogs.TEST_ENTER = { text = "Who?", button1 = "OK", hasEditBox = true,
        EditBoxOnEnterPressed = function(box, data)
          got = { box:GetText(), data }
          box:GetParent():Hide()
        end }
      local popup = env.StaticPopup_Show("TEST_ENTER", nil, nil, "d")
      fake.typePopup(popup, "Jaina")
      fake.enterPopup(popup)
      assert.same({ "Jaina", "d" }, got)
      assert.is_false(popup.shown)
      local hidden = 0
      env.StaticPopupDialogs.TEST_HIDE = { text = "x", button1 = "OK", OnHide = function() hidden = hidden + 1 end,
        OnCancel = function() error("no cancel on a hide") end }
      local a = env.StaticPopup_Show("TEST_HIDE")
      env.StaticPopup_Hide("TEST_HIDE")
      assert.is_false(a.shown)
      assert.equals(1, hidden)
      env.StaticPopup_Hide("TEST_HIDE") -- none shown: nothing
      assert.equals(1, hidden)
    end)

    it("gives a popup with hasEditBox an edit box the player types into", function()
      local typed
      env.StaticPopupDialogs.TEST_EDIT = { text = "Who?", button1 = "OK", button2 = "Cancel", hasEditBox = true,
        OnAccept = function(dialog) typed = dialog:GetEditBox():GetText() end }
      local popup = env.StaticPopup_Show("TEST_EDIT")
      assert.equals("", popup:GetEditBox():GetText())
      fake.typePopup(popup, "Thrall")
      fake.clickPopup(popup, 1)
      assert.equals("Thrall", typed)
    end)
  end)

  -- 1.4.0 (TASK-057): /who. C_FriendList.SendWho (FriendListDocumentation.lua:330-342, both
  -- clients: HasRestrictions, sent only in a hardware event), SetWhoToUi (:395-404), GetNumWhoResults
  -- (:171-180), GetWhoInfo (:202-217) and WHO_LIST_UPDATE (:639-643); the answer goes to the UI or,
  -- with whoToUi off and at most three results, to chat (checklist PL-03, PL-04).
  describe("who", function()
    local function info(name) return { fullName = name, fullGuildName = "", level = 60, raceStr = "Orc",
      classStr = "Warrior", area = "Orgrimmar", filename = "WARRIOR" } end

    it("WQ-hard sends a /who only in a hardware event: a click, not a timer", function()
      local b = env.CreateFrame("Button", nil, env.UIParent)
      b:SetScript("OnClick", function() env.C_FriendList.SendWho('n-"Thrall"', 1) end)
      fake.click(b)
      assert.same({ { 'n-"Thrall"', 1 } }, fake.whoSent)
      assert.is_false(fake.hardware)
      env.C_Timer.After(0, function() env.C_FriendList.SendWho('n-"Jaina"') end)
      fake.flush()
      assert.equals(1, #fake.whoSent)
      assert.same({ "C_FriendList.SendWho" }, fake.forbidden)
      local box = env.CreateFrame("EditBox", nil, env.UIParent)
      box:SetScript("OnEnterPressed", function() env.C_FriendList.SendWho('n-"Jaina"') end)
      fake.pressEnter(box)
      assert.equals(2, #fake.whoSent)
      env.C_FriendList.SendWho('n-"Bob"') -- no event at all
      assert.equals(2, #fake.whoSent)
      assert.same({ "C_FriendList.SendWho", "C_FriendList.SendWho" }, fake.forbidden)
    end)

    it("WQ-enum gives the client's SocialWhoOrigin values", function()
      assert.same(facts.SocialWhoOrigin, env.Enum.SocialWhoOrigin)
    end)

    it("WQ-ui answers to the UI with whoToUi on, else up to three results to chat", function()
      local updates = 0
      local f = env.CreateFrame("Frame")
      f:RegisterEvent("WHO_LIST_UPDATE")
      f:SetScript("OnEvent", function() updates = updates + 1 end)
      local system = 0
      local g = env.CreateFrame("Frame")
      g:RegisterEvent("CHAT_MSG_SYSTEM")
      g:SetScript("OnEvent", function() system = system + 1 end)
      assert.is_false(fake.whoToUi)
      env.C_FriendList.SetWhoToUi(true)
      fake.answerWho({ info("Thrall") })
      assert.same({ 1, 0, 0 }, { updates, fake.whoPrinted, system })
      env.C_FriendList.SetWhoToUi(false)
      fake.answerWho({ info("A"), info("B") })
      assert.same({ 1, 2, 2 }, { updates, fake.whoPrinted, system })
      assert.same({ 2, 2 }, { env.C_FriendList.GetNumWhoResults() })
      assert.equals("B", env.C_FriendList.GetWhoInfo(2).fullName)
      assert.equals(0, select("#", env.C_FriendList.GetWhoInfo(3)))
      fake.answerWho({ info("A"), info("B"), info("C"), info("D") })
      assert.same({ 2, 2 }, { updates, fake.whoPrinted })
      fake.answerWho({ info("A"), info("B"), info("C") })
      assert.same({ 2, 5 }, { updates, fake.whoPrinted })
    end)
  end)

  describe("restrictions", function()
    it("define the restriction type and state enums with the recorded values", function()
      assert.same(facts.AddOnRestrictionType, env.Enum.AddOnRestrictionType)
      assert.same(facts.AddOnRestrictionState, env.Enum.AddOnRestrictionState)
    end)

    it("answer IsAddOnRestrictionActive from fake.restrictions, nil reading false", function()
      fake.restrictions[T.PvPMatch] = true
      assert.is_true(env.C_RestrictedActions.IsAddOnRestrictionActive(T.PvPMatch))
      assert.is_false(env.C_RestrictedActions.IsAddOnRestrictionActive(T.Combat))
    end)

    it("let a spec make IsAddOnRestrictionActive throw or return a secret", function()
      fake.restrictions[T.Chat] = function() error("query failed") end
      assert.has_error(function() env.C_RestrictedActions.IsAddOnRestrictionActive(T.Chat) end)
      local s = secret.new("boolean")
      fake.restrictions[T.Map] = s
      assert.is_true(rawequal(s, env.C_RestrictedActions.IsAddOnRestrictionActive(T.Map)))
    end)

    -- RestrictedActionsDocumentation.lua:58: "Will always return false during dispatch
    -- of ADDON_RESTRICTION_STATE_CHANGED."
    it("read false during ADDON_RESTRICTION_STATE_CHANGED dispatch, whatever their state", function()
      fake.restrictions[T.PvPMatch] = true
      fake.restrictions[T.Chat] = function() error("not asked during dispatch") end
      local seen = {}
      listener("ADDON_RESTRICTION_STATE_CHANGED", function(_, _, kind, state)
        seen[#seen + 1] = { kind, state, env.C_RestrictedActions.IsAddOnRestrictionActive(T.PvPMatch),
          env.C_RestrictedActions.IsAddOnRestrictionActive(T.Chat) }
      end)
      fake.fire("ADDON_RESTRICTION_STATE_CHANGED", T.PvPMatch, State.Activating)
      assert.same({ { T.PvPMatch, State.Activating, false, false } }, seen)
      assert.is_true(env.C_RestrictedActions.IsAddOnRestrictionActive(T.PvPMatch))
    end)

    -- RestrictedActionsDocumentation.lua:102-106: the event carries (type, state).
    it("refuse an ADDON_RESTRICTION_STATE_CHANGED without a valid type and state", function()
      assert.has_error(function() fake.fire("ADDON_RESTRICTION_STATE_CHANGED") end)
      assert.has_error(function() fake.fire("ADDON_RESTRICTION_STATE_CHANGED", 99, State.Active) end)
      assert.has_error(function() fake.fire("ADDON_RESTRICTION_STATE_CHANGED", T.Map, 7) end)
    end)

    -- RestrictedActionsDocumentation.lua:101: fired before a restriction becomes
    -- active, or after it is deactivated.
    it("change state in the client's order: the event before activating, after deactivating", function()
      local seen = {}
      listener("ADDON_RESTRICTION_STATE_CHANGED", function(_, _, kind, state)
        seen[#seen + 1] = { kind, state, fake.restrictions[kind] }
      end)
      fake.changeRestriction(T.Encounter, true)
      assert.is_true(env.C_RestrictedActions.IsAddOnRestrictionActive(T.Encounter))
      fake.changeRestriction(T.Encounter, false)
      assert.is_false(env.C_RestrictedActions.IsAddOnRestrictionActive(T.Encounter))
      assert.same({ { T.Encounter, State.Activating, nil }, { T.Encounter, State.Inactive, false } }, seen)
    end)

    it("answer HasSecretRestrictions from fake.secretRestrictions", function()
      assert.is_false(env.C_Secrets.HasSecretRestrictions())
      fake.secretRestrictions = true
      assert.is_true(env.C_Secrets.HasSecretRestrictions())
    end)
  end)

  -- Blizzard_ChatFrameBase/Shared/ChatFrameFilters.lua:6-71 (sender names) and
  -- :76-171 (message events). Callbacks run through securecallfunction: an error goes
  -- to the error handler and counts as no result.
  describe("ChatFrameUtil", function()
    local CFU
    before_each(function() CFU = env.ChatFrameUtil end)

    it("adds a sender name filter once and removes it", function()
      local f = function(_, name) return name .. "!" end
      CFU.AddSenderNameFilter(f)
      CFU.AddSenderNameFilter(f)
      assert.equals("Bob!", CFU.ProcessSenderNameFilters("CHAT_MSG_SAY", "Bob"))
      CFU.RemoveSenderNameFilter(f)
      assert.equals("Bob", CFU.ProcessSenderNameFilters("CHAT_MSG_SAY", "Bob"))
    end)

    it("chains sender name filters in order; nil keeps the name", function()
      local got = {}
      CFU.AddSenderNameFilter(function(event, name, a) got[#got + 1] = { event, name, a }; return "[" .. name .. "]" end)
      CFU.AddSenderNameFilter(function() return nil end)
      CFU.AddSenderNameFilter(function(_, name) return name .. "*" end)
      assert.equals("[Bob]*", CFU.ProcessSenderNameFilters("CHAT_MSG_WHISPER", "Bob", "extra"))
      assert.same({ { "CHAT_MSG_WHISPER", "Bob", "extra" } }, got)
    end)

    it("skips a sender name filter for an unreadable name and keeps the name", function()
      local called = false
      CFU.AddSenderNameFilter(function() called = true; return "replaced" end)
      local s = secret.new("string")
      assert.is_true(rawequal(s, CFU.ProcessSenderNameFilters("CHAT_MSG_SAY", s)))
      assert.is_false(called)
    end)

    it("reports a failing sender name filter to the error handler and goes on", function()
      CFU.AddSenderNameFilter(function() error("filter boom", 0) end)
      CFU.AddSenderNameFilter(function(_, name) return name .. "!" end)
      assert.equals("Bob!", CFU.ProcessSenderNameFilters("CHAT_MSG_SAY", "Bob"))
      assert.same({ "filter boom" }, env.errors)
    end)

    it("passes every message through when an event has no filters", function()
      assert.same({ n = 3, false, "hi", "Bob" }, pack(CFU.ProcessMessageEventFilters({}, "CHAT_MSG_SAY", "hi", "Bob")))
    end)

    it("adds a message filter once per event and removes it", function()
      local f = function(_, _, msg, ...) return false, msg .. "!", ... end
      CFU.AddMessageEventFilter("CHAT_MSG_SAY", f)
      CFU.AddMessageEventFilter("CHAT_MSG_SAY", f)
      assert.same({ n = 3, false, "hi!", "Bob" }, pack(CFU.ProcessMessageEventFilters({}, "CHAT_MSG_SAY", "hi", "Bob")))
      CFU.RemoveMessageEventFilter("CHAT_MSG_SAY", f)
      assert.same({ n = 3, false, "hi", "Bob" }, pack(CFU.ProcessMessageEventFilters({}, "CHAT_MSG_SAY", "hi", "Bob")))
    end)

    it("replaces the arguments when a message filter returns them, and keeps them on nil or false", function()
      local frame = {}
      local got = {}
      CFU.AddMessageEventFilter("CHAT_MSG_SAY", function(cf, event, msg, author)
        got[#got + 1] = { cf, event, msg, author }
        return false, "changed", author
      end)
      CFU.AddMessageEventFilter("CHAT_MSG_SAY", function() return false, nil end)
      CFU.AddMessageEventFilter("CHAT_MSG_SAY", function(_, _, msg, author) return false, msg .. "+", author end)
      assert.same({ n = 3, false, "changed+", "Bob" }, pack(CFU.ProcessMessageEventFilters(frame, "CHAT_MSG_SAY", "hi", "Bob")))
      assert.equals(frame, got[1][1])
      assert.same({ "CHAT_MSG_SAY", "hi", "Bob" }, { got[1][2], got[1][3], got[1][4] })
    end)

    it("stops at a filter that discards the message", function()
      local later = false
      CFU.AddMessageEventFilter("CHAT_MSG_SAY", function() return true end)
      CFU.AddMessageEventFilter("CHAT_MSG_SAY", function() later = true end)
      assert.is_true((CFU.ProcessMessageEventFilters({}, "CHAT_MSG_SAY", "hi")))
      assert.is_false(later)
    end)

    it("skips a message filter when the message is unreadable", function()
      local called = false
      CFU.AddMessageEventFilter("CHAT_MSG_SAY", function() called = true; return true end)
      local s = secret.new("string")
      local r = pack(CFU.ProcessMessageEventFilters({}, "CHAT_MSG_SAY", s, "Bob"))
      assert.is_false(called)
      assert.is_nil(r[1]) -- the skipped filter's nothing becomes the discard flag
      assert.is_true(rawequal(s, r[2]))
    end)

    it("reports a failing message filter to the error handler and goes on", function()
      CFU.AddMessageEventFilter("CHAT_MSG_SAY", function() error("message boom", 0) end)
      CFU.AddMessageEventFilter("CHAT_MSG_SAY", function(_, _, msg) return false, msg .. "!" end)
      assert.same({ n = 2, false, "hi!" }, pack(CFU.ProcessMessageEventFilters({}, "CHAT_MSG_SAY", "hi")))
      assert.same({ "message boom" }, env.errors)
    end)
  end)

  -- Blizzard_SharedXMLBase/CallbackRegistry.lua:120-136 (register) and :200-211
  -- (trigger: closures, then plain callbacks, each through securecallfunction).
  describe("EventRegistry", function()
    local ER
    before_each(function() ER = env.EventRegistry end)

    it("calls a callback with its owner and the event's arguments until unregistered", function()
      local got, owner = {}, {}
      ER:RegisterCallback("Spec.Event", function(...) got[#got + 1] = pack(...) end, owner)
      ER:TriggerEvent("Spec.Event", 1, nil)
      ER:UnregisterCallback("Spec.Event", owner)
      ER:TriggerEvent("Spec.Event", 2)
      assert.equals(1, #got)
      assert.equals(owner, got[1][1])
      assert.same({ 1, nil }, { got[1][2], got[1][3] })
      assert.equals(3, got[1].n)
    end)

    it("keeps one callback per owner and event: registering again replaces it", function()
      local got, owner = {}, {}
      ER:RegisterCallback("Spec.Event", function() got[#got + 1] = "first" end, owner)
      ER:RegisterCallback("Spec.Event", function() got[#got + 1] = "second" end, owner)
      ER:TriggerEvent("Spec.Event")
      assert.same({ "second" }, got)
    end)

    -- TASK-011: ChatFrameMixin's hyperlink scripts (ChatFrame.lua:27-33).
    it("hears a chat frame's hyperlink enter and leave with the frame's arguments", function()
      local got, owner = {}, {}
      local frame, region = env.CreateFrame("Frame"), {}
      ER:RegisterCallback("ChatFrame.OnHyperlinkEnter", function(...) got.enter = pack(...) end, owner)
      ER:RegisterCallback("ChatFrame.OnHyperlinkLeave", function(...) got.leave = pack(...) end, owner)
      fake.hyperlinkEnter(frame, "player:Bob:12:SAY", "|Hplayer:Bob:12:SAY|h[Bob]|h", region, 1, 2, 3, 4)
      assert.same({ n = 9, owner, frame, "player:Bob:12:SAY", "|Hplayer:Bob:12:SAY|h[Bob]|h", region, 1, 2, 3, 4 },
        got.enter)
      fake.hyperlinkLeave(frame)
      assert.same({ n = 2, owner, frame }, got.leave)
    end)

    it("generates a numeric owner when none is given and returns it", function()
      local a = ER:RegisterCallback("Spec.Event", function() end)
      local b = ER:RegisterCallback("Spec.Event", function() end)
      assert.is_number(a)
      assert.are_not.equal(a, b)
    end)

    it("refuses a numeric owner, a non-string event, a non-function callback and a nil owner on unregister", function()
      assert.has_error(function() ER:RegisterCallback("Spec.Event", function() end, 5) end)
      assert.has_error(function() ER:RegisterCallback(1, function() end) end)
      assert.has_error(function() ER:RegisterCallback("Spec.Event", "not a function") end)
      assert.has_error(function() ER:UnregisterCallback("Spec.Event", nil) end)
    end)

    it("closes over the extra registration arguments, after the owner", function()
      local got, owner = nil, {}
      ER:RegisterCallback("Spec.Event", function(...) got = pack(...) end, owner, "x", "y")
      ER:TriggerEvent("Spec.Event", 1)
      assert.same({ n = 4, owner, "x", "y", 1 }, got)
    end)

    it("reports a failing callback to the error handler and still calls the others", function()
      local ran = false
      ER:RegisterCallback("Spec.Event", function() error("callback boom", 0) end, {})
      ER:RegisterCallback("Spec.Event", function() ran = true end, {})
      assert.has_no.errors(function() ER:TriggerEvent("Spec.Event") end)
      assert.is_true(ran)
      assert.same({ "callback boom" }, env.errors)
    end)

    it("does not call a callback registered during the same dispatch", function()
      local late = 0
      ER:RegisterCallback("Spec.Event", function()
        ER:RegisterCallback("Spec.Event", function() late = late + 1 end, {})
      end, {})
      ER:TriggerEvent("Spec.Event")
      assert.equals(0, late)
      ER:TriggerEvent("Spec.Event")
      assert.equals(1, late)
    end)
  end)

  -- Blizzard_Menu/Menu.lua:2751-2786 (Forever).
  describe("Menu.ModifyMenu", function()
    it("calls the callback with the owner, the description and its contextData when the menu opens", function()
      local got
      env.Menu.ModifyMenu("MENU_UNIT_PLAYER", function(...) got = pack(...) end)
      local owner, context = env.CreateFrame("Frame"), { name = "Bob" }
      local description = fake.openMenu("MENU_UNIT_PLAYER", owner, context)
      assert.same({ n = 3, owner, description, context }, got)
      assert.equals("MENU_UNIT_PLAYER", description.tag)
    end)

    it("calls a late callback at once for a menu that was already generated", function()
      local owner, context = env.CreateFrame("Frame"), { name = "Bob" }
      fake.openMenu("MENU_UNIT_PLAYER", owner, context)
      local got
      env.Menu.ModifyMenu("MENU_UNIT_PLAYER", function(o, _, c) got = { o, c } end)
      assert.same({ owner, context }, got)
    end)

    it("returns a handle that unregisters the callback", function()
      local n = 0
      local handle = env.Menu.ModifyMenu("MENU_UNIT_PLAYER", function() n = n + 1 end)
      handle:Unregister()
      fake.openMenu("MENU_UNIT_PLAYER", env.CreateFrame("Frame"), {})
      assert.equals(0, n)
    end)

    it("asserts that the tag is a string", function()
      assert.has_error(function() env.Menu.ModifyMenu(nil, function() end) end)
      assert.has_error(function() env.Menu.ModifyMenu(1, function() end) end)
    end)

    it("keeps each registration in fake.menuCallbacks under its tag", function()
      local player = env.Menu.ModifyMenu("MENU_UNIT_PLAYER", function() end)
      env.Menu.ModifyMenu("MENU_UNIT_TARGET", function() end)
      assert.equals(1, #fake.menuCallbacks.MENU_UNIT_PLAYER)
      assert.equals(1, #fake.menuCallbacks.MENU_UNIT_TARGET)
      assert.is_nil(fake.menuCallbacks.MENU_UNIT_FOCUS)
      player:Unregister()
      assert.equals(0, #fake.menuCallbacks.MENU_UNIT_PLAYER)
    end)

    it("only calls the callbacks of the opened tag", function()
      local n = 0
      env.Menu.ModifyMenu("MENU_UNIT_PLAYER", function() n = n + 1 end)
      fake.openMenu("MENU_UNIT_TARGET", env.CreateFrame("Frame"), {})
      assert.equals(0, n)
    end)
  end)

  -- TASK-008: menu descriptions as Blizzard_Menu builds, draws, hovers and picks them
  -- (Menu.lua, MenuUtil.lua, MenuTemplates.lua, Compositor.lua; spec/helpers/apis.lua),
  -- and UnitPopup's per-client contextData (UnitPopupShared.lua:22-66).
  describe("menu descriptions", function()
    local function texts(list)
      local out = {}
      for i, e in ipairs(list) do out[i] = e.kind .. (e.text and (":" .. e.text) or "") end
      return out
    end

    it("append a button, a divider and a title and return each, in order", function()
      local root = fake.openMenu("MENU_UNIT_SPEC")
      local cb = function() end
      local b = root:CreateButton("Whisper", cb, "data")
      local d = root:CreateDivider()
      local t = root:CreateTitle("Thrall")
      assert.equals(3, #root.elements)
      assert.is_true(rawequal(b, root.elements[1]) and rawequal(d, root.elements[2]) and rawequal(t, root.elements[3]))
      assert.same({ "button", "Whisper" }, { b.kind, b.text })
      assert.is_true(rawequal(cb, b.responder))
      assert.equals("data", b:GetData())
      assert.same({ "divider", "title", "Thrall" }, { d.kind, t.kind, t.text })
      local walked = {}
      for i, e in root:EnumerateElementDescriptions() do walked[i] = e end
      assert.is_true(rawequal(b, walked[1]) and rawequal(d, walked[2]) and rawequal(t, walked[3]))
    end)

    it("insert what is queued only with the next element, and drop it when cleared", function()
      local root = fake.openMenu("MENU_UNIT_SPEC")
      root:QueueTitle("Gone")
      root:QueueDivider(true)
      root:QueueTitle("Interact")
      assert.equals(0, #root.elements)
      root:CreateButton("Invite")
      assert.same({ "divider", "title:Interact", "button:Invite" }, texts(root.elements))
      root:QueueTitle("Later")
      root:ClearQueuedDescriptions()
      root:CreateDivider()
      assert.same({ "divider", "title:Interact", "button:Invite", "divider" }, texts(root.elements))
    end)

    it("are enabled by default, by a boolean, or by a function polled with the element", function()
      local e = fake.openMenu("MENU_UNIT_SPEC"):CreateButton("x")
      assert.is_true(e:IsEnabled())
      e:SetEnabled(false)
      assert.is_false(e:IsEnabled())
      local got
      e:SetEnabled(function(el) got = el return false end)
      assert.is_false(e:IsEnabled())
      assert.is_true(rawequal(e, got))
    end)

    it("keep each initializer once, in the order added", function()
      local e = fake.openMenu("MENU_UNIT_SPEC"):CreateButton("x")
      local a, b = function() end, function() end
      e:AddInitializer(a)
      e:AddInitializer(b)
      e:AddInitializer(a)
      assert.equals(2, #e.initializers)
      assert.is_true(rawequal(a, e.initializers[1]) and rawequal(b, e.initializers[2]))
    end)

    it("pick an enabled element through its responder, which closes the menu unless it answers", function()
      local root = fake.openMenu("MENU_UNIT_SPEC")
      local got, response = nil, nil
      local e = root:CreateButton("x", function(...) got = pack(...) return response end, "data")
      e:SetEnabled(false)
      assert.is_false(fake.clickMenu(e))
      assert.is_nil(got)
      e:SetEnabled(true)
      assert.is_true(fake.clickMenu(e))
      assert.same({ n = 3, "data", { context = 2, buttonName = "LeftButton" }, root }, got)
      assert.is_true(rawequal(root, got[3]))
      assert.is_true(root.closed)
      root.closed = nil
      response = 1 -- MenuResponse.Open
      fake.clickMenu(e)
      assert.is_nil(root.closed)
      assert.is_false(fake.clickMenu(root:CreateButton("no responder")))
    end)

    it("show a title-and-text tooltip on hover, disabled or not", function()
      local e = fake.openMenu("MENU_UNIT_SPEC"):CreateButton("x")
      e:SetEnabled(false)
      e:SetTitleAndTextTooltip("Title", "Body")
      local frame = env.CreateFrame("Button")
      fake.hoverMenu(e, frame)
      local tip = fake.tooltip
      assert.is_true(rawequal(frame, tip.owner))
      assert.equals("ANCHOR_RIGHT", tip.anchor)
      assert.equals(2, #tip.lines)
      assert.same({ "Title", 1, 1, 1 }, { unpack(tip.lines[1], 1, 4) })
      assert.same({ "Body", 1, 0.82, 0 }, { unpack(tip.lines[2], 1, 4) })
      assert.is_true(tip.lines[2].wrap)
      assert.is_true(tip:IsShown())
    end)

    it("a description with elements can open a submenu, its children its own (Menu.lua:409-415)", function()
      local root = fake.openMenu("MENU_UNIT_SPEC")
      local b = root:CreateButton("Codex Note")
      assert.is_false(b:CanOpenSubmenu())
      local child = b:CreateButton("Thrall")
      assert.is_true(b:HasElements())
      assert.is_true(b:CanOpenSubmenu())
      assert.same({ child }, b.elements)
      assert.same({ b }, root.elements)
    end)

    it("a drawn button's text is Highlight White, and Disabled Grey once disabled (MenuTemplates.lua:109-121, 197-273)", function()
      local design = require("spec.helpers.design")
      local function bytes(fs)
        local r, g, b = fs:GetTextColor()
        return { math.floor(r * 255 + 0.5), math.floor(g * 255 + 0.5), math.floor(b * 255 + 0.5) }
      end
      local e = fake.openMenu("MENU_UNIT_SPEC"):CreateButton("Codex Note")
      assert.same({ design.bytes(design.color("highlight-white")) }, bytes(fake.renderMenu(e).fontString))
      e:SetEnabled(false)
      assert.same({ design.bytes(design.color("disabled-grey")) }, bytes(fake.renderMenu(e).fontString))
    end)

    it("draw a button: its text at LEFT, then its initializers, on a compositor frame", function()
      local e = fake.openMenu("MENU_UNIT_SPEC"):CreateButton("Codex Note")
      local seen = {}
      e:AddInitializer(function(frame, desc, menu)
        seen[#seen + 1] = { frame.fontString and frame.fontString:GetText(), desc, menu }
      end)
      local frame = fake.renderMenu(e)
      local text = frame.fontString
      assert.same({ "LEFT", frame, "LEFT", 0, 0 }, { text:GetPoint(1) })
      assert.equals(20, text:GetHeight())
      assert.equals("Codex Note", text:GetText())
      assert.equals(1, #seen)
      assert.equals("Codex Note", seen[1][1])
      assert.is_true(rawequal(e, seen[1][2]))
      local tex = frame:AttachTexture()
      assert.is_true(rawequal(frame, tex:GetParent()))
      assert.has_error(function() frame:CreateTexture() end, "Use of function 'CreateTexture' is disallowed (Call).")
      assert.has_error(function() frame:CreateFontString() end, "Use of function 'CreateFontString' is disallowed (Call).")
      assert.is_true(frame:IsEnabled())
      e:SetEnabled(false)
      assert.is_false(fake.renderMenu(e):IsEnabled())
    end)

    it("open with the tag set first, the generator's elements in place, and a copy of them", function()
      local ctx = { name = "Thrall" }
      local tagSeen, stockSeen
      local root = fake.openMenu("MENU_UNIT_SPEC", nil, ctx, function(_, r)
        tagSeen = pack(r:GetTag())
        r:CreateButton("Whisper", function() end)
      end)
      assert.same({ n = 2, "MENU_UNIT_SPEC", ctx }, tagSeen)
      env.Menu.ModifyMenu("MENU_UNIT_SPEC", function(_, r) stockSeen = #r.elements end)
      assert.equals(1, stockSeen)
      assert.equals(1, #root.stock)
      assert.is_true(rawequal(root.elements[1], root.stock[1][1]))
      root.elements[1].text = "Changed"
      assert.equals("Whisper", root.stock[1][2].text)
    end)

    it("open a unit popup with each client's contextData", function()
      fake.units.target = { guid = "Player-1-0001", name = "Thrall", second = "Doomhammer", player = true }
      local root = fake.openUnitPopup("TARGET", { unit = "target" })
      assert.equals("MENU_UNIT_TARGET", (root:GetTag()))
      assert.same({ "TARGET", "Thrall", "Doomhammer" }, { root.contextData.which, root.contextData.name, root.contextData.surname })
      assert.is_nil(root.contextData.server)
      assert.equals("Thrall-Doomhammer", fake.openUnitPopup("FRIEND", { name = "Thrall-Doomhammer" }).contextData.name)
      fake.regionalNames = false
      local split = fake.openUnitPopup("FRIEND", { name = "Thrall-Doomhammer" }).contextData
      assert.same({ "Thrall", "Doomhammer" }, { split.name, split.surname })
      local _, retail, rfake = ui.load({ client = "retail", strict_safe = false, files = {} })
      rfake.units.target = { guid = "Player-1-0001", name = "Thrall", second = "Doomhammer", player = true }
      local r = rfake.openUnitPopup("TARGET", { unit = "target" }).contextData
      assert.same({ "Thrall", "Doomhammer" }, { r.name, r.server })
      assert.is_nil(r.surname)
      local j = rfake.openUnitPopup("FRIEND", { name = "Jaina-Stormrage" }).contextData
      assert.same({ "Jaina", "Stormrage" }, { j.name, j.server })
      assert.is_function(retail.Menu.ModifyMenu)
    end)

    -- Retail 12.1.7 (Gethe live, build 71263) Blizzard_UnitPopupShared/UnitPopupShared.lua:33-50
    -- writes surname, and splits a unit-less name (NameUtil.SplitPlayerNameIntoParts,
    -- Blizzard_FrameXMLUtil/NameUtil.lua:38-41) only while RegionalUniqueNamesEnabled() is false.
    it("open a 12.1.7 unit popup with surname, split only without regional names", function()
      local _, _, pfake = ui.load({ client = "retail_ptr", strict_safe = false, files = {} })
      pfake.units.target = { guid = "Player-1-0001", name = "Thrall", second = "Doomhammer", player = true }
      local r = pfake.openUnitPopup("TARGET", { unit = "target" }).contextData
      assert.same({ "Thrall", "Doomhammer" }, { r.name, r.surname })
      assert.is_nil(r.server)
      pfake.regionalNames = false
      local split = pfake.openUnitPopup("CHAT_ROSTER", { name = "Jaina-Stormrage-Two" }).contextData
      assert.same({ "Jaina", "Stormrage-Two" }, { split.name, split.surname })
      assert.is_nil(split.server)
      local bare = pfake.openUnitPopup("GUILD", { name = "Jaina" }).contextData
      assert.same({ "Jaina" }, { bare.name, bare.surname, bare.server })
      pfake.regionalNames = true
      local whole = pfake.openUnitPopup("FRIEND", { name = "Jaina-Stormrage" }).contextData
      assert.same({ "Jaina-Stormrage" }, { whole.name, whole.surname, whole.server })
    end)

    it("open a 12.1.5 unit popup with server, split whatever RegionalUniqueNamesEnabled would say", function()
      local _, renv, rfake = ui.load({ client = "retail", strict_safe = false, files = {} })
      assert.is_nil(renv.RegionalUniqueNamesEnabled)
      local j = rfake.openUnitPopup("GUILD", { name = "Jaina-Stormrage" }).contextData
      assert.same({ "Jaina", "Stormrage" }, { j.name, j.server })
      assert.is_nil(j.surname)
    end)

    it("open the stock popup: title, a polled entry, a queued section, Copy Character Name last", function()
      local root = fake.openUnitPopup("FRIEND", { name = "Thrall" })
      assert.same({ "title", "button:Whisper", "divider", "title:Other Options", "button:Copy Character Name" },
        texts(root.elements))
      assert.is_function(root.elements[2].isEnabled)
    end)
  end)

  -- Blizzard_SharedXMLGame/Tooltip/TooltipDataHandler.lua:55-90 and :177-200.
  describe("TooltipDataProcessor", function()
    -- Without the addon: its own unit post-call (Integrations/Tooltip.lua) registers at login.
    before_each(function() _, env, fake = ui.load({ strict_safe = false, files = {} }) end)

    it("runs the AllTypes post-calls, then the type's, with the tooltip and its data", function()
      local order = {}
      local U = env.Enum.TooltipDataType.Unit
      env.TooltipDataProcessor.AddTooltipPostCall(U, function(tip, data) order[#order + 1] = { "unit", tip, data } end)
      env.TooltipDataProcessor.AddTooltipPostCall(env.TooltipDataProcessor.AllTypes, function() order[#order + 1] = { "all" } end)
      env.TooltipDataProcessor.AddTooltipPostCall(env.Enum.TooltipDataType.Item, function() order[#order + 1] = { "item" } end)
      local data = { type = U }
      fake.processTooltip(U, env.GameTooltip, data)
      assert.same({ { "all" }, { "unit", env.GameTooltip, data } }, order)
    end)

    it("reports a failing post-call to the error handler and runs the rest", function()
      local U = env.Enum.TooltipDataType.Unit
      local ran = false
      env.TooltipDataProcessor.AddTooltipPostCall(U, function() error("tooltip boom", 0) end)
      env.TooltipDataProcessor.AddTooltipPostCall(U, function() ran = true end)
      fake.processTooltip(U, env.GameTooltip, {})
      assert.is_true(ran)
      assert.same({ "tooltip boom" }, env.errors)
    end)

  end)

  -- live Blizzard_Settings_Shared/Blizzard_Category.lua:8 (numeric IDs from a counter)
  -- and Blizzard_Settings.lua:143 (OpenToCategory takes that ID).
  describe("Settings", function()
    it("numbers categories and opens a registered one by its ID", function()
      local panel = env.CreateFrame("Frame")
      local a = env.Settings.RegisterCanvasLayoutCategory(panel, "Player Codex")
      local b = env.Settings.RegisterCanvasLayoutCategory(env.CreateFrame("Frame"), "Other")
      assert.is_number(a:GetID())
      assert.are_not.equal(a:GetID(), b:GetID())
      assert.equals("Player Codex", a:GetName())
      env.Settings.RegisterAddOnCategory(a)
      env.Settings.OpenToCategory(a:GetID())
      assert.same({ a }, fake.settings.opened)
      assert.equals(panel, fake.settings.opened[1].frame)
    end)

    it("opens nothing for an unregistered or unknown ID, and refuses a non-number", function()
      local a = env.Settings.RegisterCanvasLayoutCategory(env.CreateFrame("Frame"), "Player Codex")
      env.Settings.OpenToCategory(a:GetID())
      env.Settings.OpenToCategory(999)
      assert.same({}, fake.settings.opened)
      assert.is_nil(fake.settings.current)
      assert.has_error(function() env.Settings.OpenToCategory("Player Codex") end)
    end)

    -- Blizzard_Settings.lua:161-163, SettingsInbound.lua:18-31, 189-194,
    -- SettingsLayouts.lua:61-83.
    it("returns the category and its canvas layout, and refuses a function argument", function()
      local f = env.CreateFrame("Frame")
      local cat, layout = env.Settings.RegisterCanvasLayoutCategory(f, "Player Codex")
      assert.is_true(rawequal(f, layout:GetFrame()))
      assert.same({}, layout:GetAnchorPoints())
      assert.is_true(rawequal(layout, cat.layout))
      local refused = "Function values are not allowed for settings APIs"
      assert.has_error(function() env.Settings.RegisterCanvasLayoutCategory(function() end, "x") end, refused)
      assert.has_error(function() env.Settings.RegisterCanvasLayoutCategory(f, function() end) end, refused)
    end)

    -- SettingsUtilDocumentation.lua:15-24: OpenSettingsPanel(number?, string?).
    it("opens the panel without a category for a nil ID", function()
      env.Settings.OpenToCategory(nil)
      assert.is_true(fake.settings.panel:IsShown())
      assert.is_nil(fake.settings.current)
    end)

    -- SettingsPanel.lua:799-809 (SelectCategory), :853-866 (ClearCurrentCategoryCanvas),
    -- :890-918 (DisplayLayout).
    it("displays a listed canvas in its canvas and clears the last one", function()
      local a, b = env.CreateFrame("Frame"), env.CreateFrame("Frame")
      a:Hide(); b:Hide()
      b:SetPoint("CENTER")
      local shows = 0
      a:SetScript("OnShow", function() shows = shows + 1 end)
      local ca = env.Settings.RegisterCanvasLayoutCategory(a, "A")
      local cb, lb = env.Settings.RegisterCanvasLayoutCategory(b, "B")
      lb:AddAnchorPoint("TOPLEFT", 50, -50)
      env.Settings.RegisterAddOnCategory(ca)
      env.Settings.RegisterAddOnCategory(cb)
      local canvas = fake.settings.canvas
      fake.settings.open()
      fake.settings.select(ca)
      assert.equals(1, shows)
      assert.is_true(rawequal(canvas, a:GetParent()))
      assert.is_true(rawequal(canvas, a.allPoints))
      assert.is_true(a:IsVisible())
      assert.is_true(rawequal(ca, fake.settings.current))
      fake.settings.select(cb)
      assert.is_false(a:IsShown())
      assert.is_nil(a:GetParent())
      assert.same({}, a.points)
      assert.same({ { "TOPLEFT", canvas, "TOPLEFT", 50, -50 } }, b.points)
      assert.is_true(b:IsVisible())
      assert.is_true(rawequal(cb, fake.settings.current))
    end)

    it("refuses to display a category on a closed panel or one not listed", function()
      local ca = env.Settings.RegisterCanvasLayoutCategory(env.CreateFrame("Frame"), "A")
      assert.has_error(function() fake.settings.select(ca) end, "fake.settings.select: the settings panel is closed")
      fake.settings.open()
      assert.has_error(function() fake.settings.select(ca) end, "fake.settings.select: not a listed category")
    end)

    -- SettingsPanel.lua:153-190 (OnShow: SelectFirstCategory(force), CallRefreshOnCanvases),
    -- :530-541, :569-573 (xpcall: errors go to the handler).
    it("reopening clears the canvas on display and refreshes every listed canvas, errors to the handler", function()
      local a, b = env.CreateFrame("Frame"), env.CreateFrame("Frame")
      a:Hide(); b:Hide()
      local refreshed = {}
      a.OnRefresh = function() refreshed[#refreshed + 1] = "a"; error("refresh boom", 0) end
      b.OnRefresh = function() refreshed[#refreshed + 1] = "b" end
      local ca = env.Settings.RegisterCanvasLayoutCategory(a, "A")
      env.Settings.RegisterAddOnCategory(ca)
      env.Settings.RegisterAddOnCategory((env.Settings.RegisterCanvasLayoutCategory(b, "B")))
      fake.settings.open()
      assert.same({ "a", "b" }, refreshed)
      assert.same({ "refresh boom" }, env.errors)
      fake.settings.select(ca)
      assert.equals(3, #refreshed)
      fake.settings.open()
      assert.equals(3, #refreshed)
      fake.settings.close()
      assert.is_true(a:IsShown())
      assert.is_false(a:IsVisible())
      fake.settings.open()
      assert.is_false(a:IsShown())
      assert.is_nil(fake.settings.current)
      assert.equals(5, #refreshed)
    end)
  end)

  describe("StaticPopup_Show", function()
    it("shows a defined dialog with its arguments", function()
      env.StaticPopupDialogs.PLAYERCODEX_SPEC = { text = "Delete?" }
      local popup = env.StaticPopup_Show("PLAYERCODEX_SPEC", "Bob", nil, { key = "Bob" })
      assert.equals(popup, fake.popups[1])
      assert.equals("PLAYERCODEX_SPEC", popup.which)
      assert.equals("Bob", popup.text1)
      assert.same({ key = "Bob" }, popup.data)
    end)

    it("raises for an unknown dialog and shows nothing, as the client does (StaticPopup.lua:309-313)", function()
      local ok, err = pcall(env.StaticPopup_Show, "PLAYERCODEX_NOPE")
      assert.is_false(ok)
      assert.matches("Dialog PLAYERCODEX_NOPE does not exist.", err, 1, true)
      assert.same({}, fake.popups)
    end)
  end)

  -- The backing stores sit behind proxies so strict_safe sees every assignment.
  it("keeps SlashCmdList and StaticPopupDialogs entries in their backing stores", function()
    local handler, dialog = function() end, { text = "x" }
    assert.is_nil(fake.slashCmds.PLAYERCODEX_SPEC)
    env.SlashCmdList.PLAYERCODEX_SPEC = handler
    env.StaticPopupDialogs.PLAYERCODEX_SPEC = dialog
    assert.equals(handler, fake.slashCmds.PLAYERCODEX_SPEC)
    assert.equals(dialog, fake.popupDialogs.PLAYERCODEX_SPEC)
    assert.equals(handler, env.SlashCmdList.PLAYERCODEX_SPEC)
  end)

  it("logs every API call with its arguments", function()
    env.C_Secrets.HasSecretRestrictions()
    env.C_RestrictedActions.IsAddOnRestrictionActive(T.Map)
    assert.same({ "C_Secrets.HasSecretRestrictions" }, fake.apiCalls[#fake.apiCalls - 1])
    assert.same({ "C_RestrictedActions.IsAddOnRestrictionActive", T.Map }, fake.apiCalls[#fake.apiCalls])
  end)
  -- The clients ui.load can be (its `client` option): project constants, build and
  -- name APIs, checked against facts.lua (Blizzard_ProjectConstants, version.txt,
  -- Blizzard_APIDocumentationGenerated).
  describe("client profiles", function()
    local CLIENTS = { "forever", "retail", "retail_ptr" }
    local function client(name, opts)
      opts = opts or {}
      opts.client, opts.strict_safe = name, false
      local _, e, f = ui.load(opts)
      return e, f
    end

    it("default to Forever", function()
      assert.equals(facts.WOW_PROJECT_CAMELOT, env.WOW_PROJECT_ID)
      assert.equals("forever", fake.client)
    end)

    for _, name in ipairs({ "forever", "retail", "retail_ptr", "classic" }) do
      it("define the project constants of " .. name .. " with the recorded values", function()
        local e, f = client(name)
        assert.equals(name, f.client)
        assert.equals(facts.WOW_PROJECT_MAINLINE, e.WOW_PROJECT_MAINLINE)
        assert.equals(facts.WOW_PROJECT_CLASSIC, e.WOW_PROJECT_CLASSIC)
        if name == "forever" then
          assert.equals(facts.WOW_PROJECT_CAMELOT, e.WOW_PROJECT_CAMELOT)
          assert.equals(facts.WOW_PROJECT_CAMELOT, e.WOW_PROJECT_ID)
        elseif name == "classic" then
          assert.is_nil(e.WOW_PROJECT_CAMELOT)
          assert.equals(facts.WOW_PROJECT_CLASSIC, e.WOW_PROJECT_ID)
        else
          assert.is_nil(e.WOW_PROJECT_CAMELOT)
          assert.equals(facts.WOW_PROJECT_MAINLINE, e.WOW_PROJECT_ID)
        end
      end)
    end

    for _, name in ipairs(CLIENTS) do
      it("report the build of " .. name .. ", with an interface the TOC lists", function()
        local e = client(name)
        local version, build, _, interface = e.GetBuildInfo()
        assert.same(facts.builds[name], { version, build, interface })
        local listed = {}
        for v in toc.parse("PlayerCodex/" .. toc.NAME).meta.Interface:gmatch("%d+") do listed[tonumber(v)] = true end
        assert.is_true(listed[interface])
      end)

      it("have RegionalUniqueNamesEnabled exactly where " .. name .. " has it", function()
        local e = client(name)
        assert.equals(facts.apis.RegionalUniqueNamesEnabled[name], type(e.RegionalUniqueNamesEnabled) == "function")
        assert.equals(facts.apis.GetNormalizedRealmName[name], type(e.GetNormalizedRealmName) == "function")
      end)
    end

    it("refuse an unknown client name", function()
      local ok, err = pcall(ui.load, { client = "vanilla" })
      assert.is_false(ok)
      assert.matches("unknown client vanilla", err)
    end)

    it("let globals override the client's constants", function()
      local e = client("retail", { globals = { WOW_PROJECT_ID = 2 } })
      assert.equals(2, e.WOW_PROJECT_ID)
    end)

    it("let without remove the client's constants", function()
      local e = client("forever", { without = { "WOW_PROJECT_CAMELOT" } })
      assert.is_nil(e.WOW_PROJECT_CAMELOT)
      assert.equals(facts.WOW_PROJECT_CAMELOT, e.WOW_PROJECT_ID)
    end)

    describe("GetNormalizedRealmName", function()
      it("is nil before PLAYER_LOGIN and the realm after", function()
        assert.is_true(fake.loggedIn)
        fake.loggedIn = false
        assert.is_nil(env.GetNormalizedRealmName())
        fake.fire("PLAYER_LOGIN")
        assert.is_true(fake.loggedIn)
        assert.equals("ArgentDawn", env.GetNormalizedRealmName())
      end)

      for _, case in ipairs({
        { "Argent Dawn", "ArgentDawn" },
        { "Azjol-Nerub", "AzjolNerub" },
        { "Area 52", "Area52" },
        { "Dr. Boom", "DrBoom" },
        { "Mal'Ganis", "Mal'Ganis" },
        { "Pozzo dell'Eternità", "Pozzodell'Eternità" },
        { "Свежеватель Душ", "СвежевательДуш" },
      }) do
        it(("strips spaces, hyphens and periods only: %q -> %q"):format(case[1], case[2]), function()
          fake.realm = case[1]
          assert.equals(case[2], env.GetNormalizedRealmName())
        end)
      end

      it("returns nil for no realm and calls a function placed in fake.realm", function()
        fake.realm = nil
        assert.is_nil(env.GetNormalizedRealmName())
        fake.realm = function() error("boom") end
        assert.has_error(function() env.GetNormalizedRealmName() end)
        local s = secret.new("string")
        fake.realm = function() return s end
        assert.is_true(rawequal(s, env.GetNormalizedRealmName()))
      end)

      it("logs each call", function()
        fake.apiCalls = {}
        env.GetNormalizedRealmName()
        env.GetNormalizedRealmName()
        assert.same({ { "GetNormalizedRealmName" }, { "GetNormalizedRealmName" } }, fake.apiCalls)
      end)
    end)

    describe("RegionalUniqueNamesEnabled", function()
      it("answers fake.regionalNames", function()
        assert.is_true(env.RegionalUniqueNamesEnabled())
        fake.regionalNames = false
        assert.is_false(env.RegionalUniqueNamesEnabled())
      end)

      it("calls a function placed in fake.regionalNames", function()
        fake.regionalNames = function() error("boom") end
        assert.has_error(function() env.RegionalUniqueNamesEnabled() end)
        local s = secret.new("boolean")
        fake.regionalNames = function() return s end
        assert.is_true(rawequal(s, env.RegionalUniqueNamesEnabled()))
      end)

      it("logs each call", function()
        fake.apiCalls = {}
        env.RegionalUniqueNamesEnabled()
        assert.same({ { "RegionalUniqueNamesEnabled" } }, fake.apiCalls)
      end)

      it("answers on the 12.1.7 PTR too", function()
        local e, f = client("retail_ptr")
        assert.is_true(e.RegionalUniqueNamesEnabled())
        f.regionalNames = false
        assert.is_false(e.RegionalUniqueNamesEnabled())
      end)
    end)
  end)
end)

-- The fakes the note window needs (TASK-007): each follows the Blizzard source cited in
-- spec/helpers/ui.lua and spec/helpers/apis.lua.
describe("note window fakes", function()
  local env, fake
  before_each(function() _, env, fake = ui.load({ strict_safe = false, files = {} }) end)

  local function editBox(max)
    local b = env.CreateFrame("EditBox", nil, env.UIParent)
    if max then b:SetMaxLetters(max) end
    return b
  end

  describe("edit boxes", function()
    it("HF1 count letters, not bytes", function()
      local b = editBox()
      b:SetText("a\195\169\228\184\173") -- a, é, 中
      assert.equals(3, b:GetNumLetters())
      b:SetText("")
      assert.equals(0, b:GetNumLetters())
    end)

    it("HF2 refuse typed letters past SetMaxLetters, never cutting one", function()
      local b = editBox(3)
      fake.type(b, "ab\195\169\195\169")
      assert.equals("ab\195\169", b:GetText())
      fake.type(b, "abc")
      assert.equals("abc", b:GetText())
      local free, zero = editBox(), editBox(0)
      fake.type(free, ("x"):rep(5000))
      fake.type(zero, ("x"):rep(5000))
      assert.equals(5000, #free:GetText())
      assert.equals(5000, #zero:GetText()) -- 0: no limit
    end)

    it("HF3 insert at the end within the limit and report the change", function()
      local b, changes = editBox(4), {}
      b:SetScript("OnTextChanged", function(_, user) changes[#changes + 1] = user end)
      b:SetText("abc")
      b:Insert("de")
      assert.equals("abcd", b:GetText())
      assert.same({ false, false }, changes)
    end)

    it("HF4 give the keyboard focus to one box at a time", function()
      local a, b = editBox(), editBox()
      a:SetFocus()
      b:SetFocus()
      assert.is_false(a:HasFocus())
      assert.is_true(b:HasFocus())
    end)

    -- Whether the client's SetText stops at SetMaxLetters is not documented (the API
    -- documentation lists SetMaxLetters's argument only, SimpleEditBoxAPIDocumentation.lua:
    -- 759-767). The fake assumes it does, the stricter reading: an addon that sets a long
    -- text must raise the limit first. In game: check a text set past the limit.
    it("HF34 SetText keeps at most SetMaxLetters letters, never cutting one", function()
      local b, changes = editBox(3), {}
      b:SetScript("OnTextChanged", function(_, user) changes[#changes + 1] = { b:GetText(), user } end)
      b:SetText("ab\195\169\195\169")
      assert.equals("ab\195\169", b:GetText())
      assert.same({ { "ab\195\169", false } }, changes)
      b:SetMaxLetters(5)
      b:SetText("abcdef")
      assert.equals("abcde", b:GetText())
      local free, zero = editBox(), editBox(0)
      free:SetText(("x"):rep(5000))
      zero:SetText(("x"):rep(5000))
      assert.equals(5000, #free:GetText())
      assert.equals(5000, #zero:GetText()) -- 0: no limit
    end)

    it("HF31 count a letter whose last byte is 0xBF (Cyrillic pe, D0 BF) once", function()
      local b = editBox(2)
      fake.type(b, "\208\191\208\191\208\191")
      assert.equals("\208\191\208\191", b:GetText())
      assert.equals(2, b:GetNumLetters())
    end)

    it("HF5 run OnEnterPressed on Enter and insert nothing themselves", function()
      local b, pressed = editBox(), 0
      b:SetScript("OnEnterPressed", function() pressed = pressed + 1 end)
      b:SetText("x")
      fake.pressEnter(b)
      assert.equals(1, pressed)
      assert.equals("x", b:GetText())
    end)
  end)

  it("HF6 desaturate a texture fully or part way", function()
    local t = env.CreateFrame("Frame"):CreateTexture()
    assert.is_false(t:IsDesaturated())
    t:SetDesaturated(true)
    assert.equals(1, t:GetDesaturation())
    t:SetDesaturation(0.4)
    assert.is_true(t:IsDesaturated())
    t:SetDesaturated(false)
    assert.equals(0, t:GetDesaturation())
  end)

  it("HF39 SetAtlas(atlas, true) takes the atlas's own size, SetAtlas(atlas) does not, SetTexture drops the atlas", function()
    local t = env.CreateFrame("Frame"):CreateTexture()
    t:SetAtlas("Options_HorizontalDivider", true)
    assert.equals("Options_HorizontalDivider", t:GetAtlas())
    assert.is_true(t.useAtlasSize)
    t:SetAtlas("Options_HorizontalDivider")
    assert.is_false(t.useAtlasSize)
    t:SetAtlas("Options_HorizontalDivider", true)
    t:SetTexture("Interface\\Icons\\x")
    assert.is_nil(t:GetAtlas())
    assert.is_nil(t.useAtlasSize)
  end)

  describe("templates", function()
    it("HF7 PortraitFrameTemplate: 338x424, a title, a portrait and a named close button", function()
      local f = env.CreateFrame("Frame", "PlayerCodexSpecFrame", env.UIParent, "PortraitFrameTemplate")
      assert.same({ 338, 424 }, { f:GetSize() })
      f:SetTitle("Codex")
      assert.equals("Codex", f:GetTitleText():GetText())
      assert.equals("GameFontNormal", f:GetTitleText():GetFontObject())
      f:SetPortraitToAsset("Interface\\Icons\\x")
      assert.equals("Interface\\Icons\\x", f:GetPortrait():GetTexture())
      assert.equals(f.CloseButton, env.PlayerCodexSpecFrameCloseButton)
      assert.equals("UIPanelCloseButton", f.CloseButton.template)
      assert.same({ 28, 28 }, { f.CloseButton:GetSize() })
    end)

    it("HF8 UIPanelCloseButton hides its parent out of combat; in combat HideUIPanel refuses", function()
      local f = env.CreateFrame("Frame")
      local close = env.CreateFrame("Button", nil, f, "UIPanelCloseButton")
      fake.combat(true)
      fake.click(close)
      assert.is_true(f:IsShown())
      assert.equals(1, fake.blocked)
      fake.combat(false)
      fake.click(close)
      assert.is_false(f:IsShown())
      assert.equals(1, fake.blocked)
    end)

    it("HF9 UIPanelButtonTemplate: 40x22, .Text, FitToText = text width + 40, may shrink", function()
      local b = env.CreateFrame("Button", nil, env.UIParent, "UIPanelButtonTemplate")
      assert.same({ 40, 22 }, { b:GetSize() })
      assert.equals(b.Text, b:GetFontString())
      b:SetWidth(300)
      b:SetText("Save")
      b:FitToText()
      assert.equals(b:GetTextWidth() + 40, b:GetWidth())
      assert.equals(b.Text:GetStringWidth(), b:GetTextWidth())
      b:SetTextToFit("Much longer text")
      assert.equals(b.Text:GetStringWidth() + 40, b:GetWidth())
    end)

    it("HF10 InsetFrameTemplate: a background and an edge", function()
      local f = env.CreateFrame("Frame", nil, env.UIParent, "InsetFrameTemplate")
      assert.equals("Texture", f.Bg:GetObjectType())
      assert.equals("Frame", f.NineSlice:GetObjectType())
    end)

    it("HF11 MinimalScrollBar: an 8-wide EventFrame", function()
      local bar = env.CreateFrame("EventFrame", nil, env.UIParent, "MinimalScrollBar")
      assert.equals("EventFrame", bar:GetObjectType())
      assert.equals(8, bar:GetWidth())
    end)

    describe("ScrollingEditBoxTemplate", function()
      local f, box
      before_each(function()
        f = env.CreateFrame("Frame", nil, env.UIParent, "ScrollingEditBoxTemplate")
        box = f:GetEditBox()
      end)

      it("HF12 holds a multi-line, white edit box in its scroll box", function()
        assert.equals(f:GetScrollBox(), box:GetParent())
        assert.equals("EditBox", box:GetObjectType())
        assert.is_true(box:IsMultiLine())
        assert.equals("GameFontHighlight", box:GetFontObject())
        f:SetText("abc")
        assert.equals("abc", f:GetText())
        assert.equals("abc", box:GetText())
        f:SetFocus()
        assert.is_true(f:HasFocus())
        f:ClearFocus()
        assert.is_false(box:HasFocus())
      end)

      it("HF13 hands its callbacks the owner, the edit box and whether the player typed", function()
        local seen = {}
        f:RegisterCallback("OnTextChanged", function(owner, b, user) seen[#seen + 1] = { owner, b, user } end, "me")
        f:SetText("x")
        fake.type(box, "xy")
        assert.same({ { "me", box, false }, { "me", box, true } }, seen)
      end)

      it("HF14 inserts a new line on Enter when multi-line, and nothing when not", function()
        f:SetText("a")
        fake.pressEnter(box)
        assert.equals("a\n", f:GetText())
        box:SetMultiLine(false)
        fake.pressEnter(box)
        assert.equals("a\n", f:GetText())
      end)

      it("HF15 clears the focus on Escape and still calls the owner's callback", function()
        local escaped = 0
        f:RegisterCallback("OnEscapePressed", function() escaped = escaped + 1 end, "me")
        f:SetFocus()
        assert.equals("editbox", fake.escape())
        assert.is_false(f:HasFocus())
        assert.equals(1, escaped)
      end)

      it("HF16 scrolls once its lines pass its height", function()
        f:SetHeight(3 * ui.LINE_HEIGHT)
        f:SetText("1\n2\n3")
        assert.is_false(f:HasScrollableExtent())
        f:SetText("1\n2\n3\n4")
        assert.is_true(f:HasScrollableExtent())
      end)

      it("HF17 keeps one callback per owner, and reports a failing one to the error handler", function()
        local calls = 0
        f:RegisterCallback("OnTextChanged", function() calls = calls + 1 end, "me")
        f:RegisterCallback("OnTextChanged", function() calls = calls + 10 end, "me")
        f:RegisterCallback("OnTextChanged", function() error("cb boom", 0) end, "other")
        f:SetText("x")
        assert.equals(10, calls)
        assert.same({ "cb boom" }, env.errors)
      end)

      it("HF18 checks each registration under strict_safe", function()
        local _, strictEnv = ui.load({ strict_safe = true, files = {}, isWrapped = function() return false end })
        local g = strictEnv.CreateFrame("Frame", nil, strictEnv.UIParent, "ScrollingEditBoxTemplate")
        local ok, err = pcall(g.RegisterCallback, g, "OnTextChanged", function() end, g)
        assert.is_false(ok)
        assert.matches("ScrollingEditBox:RegisterCallback(OnTextChanged)", err, 1, true)
      end)
    end)
  end)

  describe("ScrollUtil and CreateAnchor", function()
    it("HF19 bind a scroll bar to one scroll box, and record a managed visibility", function()
      local box1, box2 = env.CreateFrame("Frame"), env.CreateFrame("Frame")
      local bar = env.CreateFrame("EventFrame", nil, env.UIParent, "MinimalScrollBar")
      env.ScrollUtil.RegisterScrollBoxWithScrollBar(box1, bar)
      env.ScrollUtil.RegisterScrollBoxWithScrollBar(box1, bar)
      assert.equals(box1, bar.registeredScrollBox)
      assert.has_error(function() env.ScrollUtil.RegisterScrollBoxWithScrollBar(box2, bar) end)
      local behavior = env.ScrollUtil.AddManagedScrollBarVisibilityBehavior(box1, bar, { 1 }, { 2 })
      assert.same({ behavior }, fake.managedScrollBars)
      assert.same({ 1 }, behavior.withBar)
    end)

    it("HF20 default an anchor's relative point to its point and its offsets to 0", function()
      local a = env.CreateAnchor("TOPLEFT", "rel")
      assert.same({ point = "TOPLEFT", relativeTo = "rel", relativePoint = "TOPLEFT", x = 0, y = 0 }, a)
    end)
  end)

  describe("Escape", function()
    it("HF21 closes the shown popups first, then the special frames, else opens the game menu", function()
      local w = env.CreateFrame("Frame", "PlayerCodexSpecWindow", env.UIParent)
      env.UISpecialFrames[#env.UISpecialFrames + 1] = "PlayerCodexSpecWindow"
      local cancelled = {}
      env.StaticPopupDialogs.PLAYERCODEX_SPEC = { text = "", hideOnEscape = true,
        OnCancel = function(_, data, reason) cancelled[#cancelled + 1] = data .. ":" .. reason end }
      env.StaticPopup_Show("PLAYERCODEX_SPEC", "t", nil, "d")
      assert.equals("dialog", fake.escape())
      assert.same({ "d:clicked" }, cancelled)
      assert.is_true(w:IsShown())
      assert.equals("window", fake.escape())
      assert.is_false(w:IsShown())
      assert.equals("menu", fake.escape())
    end)

    it("HF32 skips a focused edit box whose frame is hidden (a hidden frame takes no key)", function()
      local f = env.CreateFrame("Frame", nil, env.UIParent)
      local box = env.CreateFrame("EditBox", nil, f)
      local escaped = 0
      box:SetScript("OnEscapePressed", function() escaped = escaped + 1 end)
      box:SetFocus()
      f:Hide()
      assert.equals("menu", fake.escape())
      assert.equals(0, escaped)
    end)

    it("HF33 cancels the shown popups newest first (StaticPopup_EscapePressed: ipairs_reverse)", function()
      local order = {}
      for _, which in ipairs({ "PLAYERCODEX_SPEC_A", "PLAYERCODEX_SPEC_B" }) do
        env.StaticPopupDialogs[which] = { text = "", hideOnEscape = true,
          OnCancel = function() order[#order + 1] = which end }
        env.StaticPopup_Show(which, "t")
      end
      assert.equals("dialog", fake.escape())
      assert.same({ "PLAYERCODEX_SPEC_B", "PLAYERCODEX_SPEC_A" }, order)
      assert.same({}, fake.shownPopups())
    end)

    it("HF22 leaves a popup without hideOnEscape open", function()
      env.StaticPopupDialogs.PLAYERCODEX_SPEC = { text = "" }
      local p = env.StaticPopup_Show("PLAYERCODEX_SPEC")
      assert.equals("menu", fake.escape())
      assert.is_true(p.shown)
    end)
  end)

  -- Dragging: the client moves a frame between StartMoving and StopMovingOrSizing. Blizzard's
  -- own handlers call StartMoving in OnDragStart and StopMovingOrSizing in OnDragStop
  -- (ClickToDragMixin, Blizzard_SharedXML/Mainline/SharedUIPanelTemplates.lua:1523-1535),
  -- and an addon that reads the anchors must do so after the stop. The fake commits the
  -- move at StopMovingOrSizing, so GetPoint inside a drag still reports the old anchors (the
  -- stricter reading; in game: check a frame's anchors while it moves).
  describe("dragging", function()
    local function draggable(startMoving)
      local f, seen = env.CreateFrame("Frame", nil, env.UIParent), {}
      f:SetPoint("CENTER", 10, 20)
      f:SetScript("OnDragStart", function(self, b)
        seen[#seen + 1] = "start:" .. b
        if startMoving then self:StartMoving() end
      end)
      return f, seen
    end

    it("HF23 drags a frame: OnDragStart, OnDragStop, and the first point moves at StopMovingOrSizing", function()
      local f, seen = draggable(true)
      f:SetScript("OnDragStop", function(self)
        seen[#seen + 1] = "before-stop:" .. select(4, self:GetPoint(1))
        self:StopMovingOrSizing()
        seen[#seen + 1] = "after-stop:" .. select(4, self:GetPoint(1))
      end)
      fake.drag(f, 5, -5)
      assert.same({ "start:LeftButton", "before-stop:10", "after-stop:15" }, seen)
      assert.same({ 15, 15 }, { select(4, f:GetPoint(1)) })
      assert.is_false(f.moving)
    end)

    it("HF36 keeps a frame that never stops moving where it was", function()
      local f = draggable(true)
      f:SetScript("OnDragStop", function() end)
      fake.drag(f, 5, -5)
      assert.is_true(f.moving)
      assert.same({ 10, 20 }, { select(4, f:GetPoint(1)) })
    end)

    it("HF37 moves nothing for a drag whose OnDragStart never starts moving", function()
      local f = draggable(false)
      f:SetScript("OnDragStop", function(self) self:StopMovingOrSizing() end)
      fake.drag(f, 5, -5)
      assert.same({ 10, 20 }, { select(4, f:GetPoint(1)) })
      assert.is_false(f.moving)
    end)

    it("HF38 moves a frame once per drag", function()
      local f = draggable(true)
      f:SetScript("OnDragStop", function(self) self:StopMovingOrSizing() end)
      fake.drag(f, 5, -5)
      f:StartMoving()
      f:StopMovingOrSizing() -- no mouse movement: nothing left to commit
      assert.same({ 15, 15 }, { select(4, f:GetPoint(1)) })
      fake.drag(f, 1, 1)
      assert.same({ 16, 16 }, { select(4, f:GetPoint(1)) })
    end)
  end)

  describe("StaticPopup", function()
    local cancels
    before_each(function()
      cancels = {}
      env.StaticPopupDialogs.PLAYERCODEX_SPEC = { text = "Delete %s?", button1 = "Yes", button2 = "No",
        OnCancel = function(p, data, reason) cancels[#cancels + 1] = { p, data, reason } end }
    end)

    it("HF24 formats its text with the arguments, or shows the first as it is for empty text", function()
      local p = env.StaticPopup_Show("PLAYERCODEX_SPEC", "Bob")
      assert.equals("Delete Bob?", p.text)
      assert.same({ "Yes", "No" }, { p.button1, p.button2 })
      env.StaticPopupDialogs.PLAYERCODEX_SPEC.text = ""
      assert.equals("100%s", env.StaticPopup_Show("PLAYERCODEX_SPEC", "100%s").text)
    end)

    it("HF25 accepts on button 1 with data and data2, closing unless OnAccept returns true", function()
      local got
      env.StaticPopupDialogs.PLAYERCODEX_SPEC.OnAccept = function(p, data, data2) got = { p, data, data2 }; return true end
      local p = env.StaticPopup_Show("PLAYERCODEX_SPEC", "Bob", nil, "d")
      p.data2 = "d2"
      fake.clickPopup(p, 1)
      assert.same({ p, "d", "d2" }, got)
      assert.is_true(p.shown)
      env.StaticPopupDialogs.PLAYERCODEX_SPEC.OnAccept = function() end
      fake.clickPopup(p, 1)
      assert.is_false(p.shown)
    end)

    it("HF26 cancels on button 2 with the reason clicked; a closed popup takes no click", function()
      local p = env.StaticPopup_Show("PLAYERCODEX_SPEC", "Bob", nil, "d")
      fake.clickPopup(p, 2)
      fake.clickPopup(p, 2)
      assert.same({ { p, "d", "clicked" } }, cancels)
      assert.is_false(p.shown)
    end)

    it("HF27 replaces a shown popup of the same kind, cancelling it with override", function()
      local first = env.StaticPopup_Show("PLAYERCODEX_SPEC", "A", nil, "a")
      local second = env.StaticPopup_Show("PLAYERCODEX_SPEC", "B", nil, "b")
      assert.is_false(first.shown)
      assert.is_true(second.shown)
      assert.same({ { first, "a", "override" } }, cancels)
      assert.same({ second }, fake.shownPopups())
    end)

    it("HF28 refuses a popup without whileDead while the player is dead, cancelling it with no dialog", function()
      fake.dead = true
      assert.is_nil(env.StaticPopup_Show("PLAYERCODEX_SPEC", "A", nil, "a"))
      assert.same({ { nil, "a" } }, cancels)
      env.StaticPopupDialogs.PLAYERCODEX_SPEC.whileDead = true
      assert.is_table(env.StaticPopup_Show("PLAYERCODEX_SPEC", "A", nil, "a"))
    end)

    it("HF30 formats a text with two conversions with both arguments (GameDialog.lua:120-129)", function()
      env.StaticPopupDialogs.PLAYERCODEX_SPEC.text = "%s and %s"
      assert.equals("A and B", env.StaticPopup_Show("PLAYERCODEX_SPEC", "A", "B").text)
    end)

    it("PB-three lays three buttons by index and calls each by index with selectCallbackByIndex", function()
      local got = {}
      local function rec(name) return function(p, data, reason) got[#got + 1] = { name, data, reason } end end
      env.StaticPopupDialogs.PLAYERCODEX_THREE = { text = "", button1 = "One", button2 = "Two", button3 = "Three",
        selectCallbackByIndex = true, OnButton1 = rec(1), OnButton2 = rec(2), OnButton3 = rec(3),
        OnEscape = rec("esc"), hideOnEscape = true }
      local p = env.StaticPopup_Show("PLAYERCODEX_THREE", "x", nil, "d")
      assert.same({ "One", "Two", "Three" }, { p.button1, p.button2, p.button3 })
      fake.clickPopup(p, 2)
      assert.same({ { 2, "d", "clicked" } }, got)
      assert.is_false(p.shown)
      p = env.StaticPopup_Show("PLAYERCODEX_THREE", "x", nil, "e")
      fake.clickPopup(p, 3)
      assert.same({ 3, "e", "clicked" }, got[2])
      assert.is_false(p.shown)
      p = env.StaticPopup_Show("PLAYERCODEX_THREE", "x", nil, "f")
      fake.clickPopup(p, 1)
      assert.same({ 1, "f", "clicked" }, got[3])
      p = env.StaticPopup_Show("PLAYERCODEX_THREE", "x", nil, "g")
      assert.is_true(fake.escapePopups())
      assert.same({ "esc", "g", "clicked" }, got[4])
      assert.is_false(p.shown)
      -- replaced by a newer one: no OnCancel, so nothing runs
      env.StaticPopup_Show("PLAYERCODEX_THREE", "x", nil, "h")
      env.StaticPopup_Show("PLAYERCODEX_THREE", "x", nil, "i")
      assert.equals(4, #got)
    end)

    it("PB-alt calls OnAlt on button 3 without selectCallbackByIndex, and OnEscape before OnCancel", function()
      local got = {}
      env.StaticPopupDialogs.PLAYERCODEX_ALT = { text = "", button1 = "A", button2 = "B", button3 = "C",
        OnAlt = function(_, data, reason) got[#got + 1] = { "alt", data, reason } end,
        OnCancel = function(_, data, reason) got[#got + 1] = { "cancel", data, reason } end,
        OnEscape = function(_, data, reason) got[#got + 1] = { "esc", data, reason } end, hideOnEscape = true }
      fake.clickPopup(env.StaticPopup_Show("PLAYERCODEX_ALT", "x", nil, "d"), 3)
      env.StaticPopup_Show("PLAYERCODEX_ALT", "x", nil, "e")
      fake.escapePopups()
      assert.same({ { "alt", "d", "clicked" }, { "esc", "e", "clicked" } }, got)
    end)

    it("PB-hard runs a popup's buttons in a hardware event", function()
      local during
      env.StaticPopupDialogs.PLAYERCODEX_HW = { text = "", button1 = "A", button2 = "B",
        OnAccept = function() during = fake.hardware end }
      fake.clickPopup(env.StaticPopup_Show("PLAYERCODEX_HW", "x"), 1)
      assert.is_true(during)
      assert.is_false(fake.hardware)
    end)

    it("HF29 reports a failing button handler to the error handler, as the client's script", function()
      env.StaticPopupDialogs.PLAYERCODEX_SPEC.OnAccept = function() error("accept boom", 0) end
      fake.clickPopup(env.StaticPopup_Show("PLAYERCODEX_SPEC", "A"), 1)
      assert.same({ "accept boom" }, env.errors)
    end)
  end)
end)

-- TASK-013: the list window's fakes. SearchBoxTemplate (InputBoxTemplates.xml:180-257, .lua:
-- 131-235), mouse focus (fake.hover), SetMotionScriptsWhileDisabled and the ScrollBox list
-- (spec/helpers/scrollbox.lua, after Blizzard_SharedXML's ScrollBox, ScrollBoxListView,
-- ScrollBoxStride, IndexRangeDataProvider and ScrollUtil).
describe("list window fakes", function()
  local env, fake
  before_each(function() _, env, fake = ui.load({ strict_safe = false, files = {} }) end)

  describe("SearchBoxTemplate", function()
    local box
    before_each(function()
      box = env.CreateFrame("EditBox", "PlayerCodexSpecSearch", env.UIParent, "SearchBoxTemplate")
    end)

    it("HL2 prompts with SEARCH, hides it and shows the clear button on typing; the clear button empties the box", function()
      assert.equals("Search", env.SEARCH)
      assert.equals(env.SEARCH, box.Instructions:GetText())
      assert.equals("GameFontDisableSmall", box.Instructions:GetFontObject())
      assert.equals("GameFontHighlightSmall", box:GetFontObject())
      assert.is_true(box.Instructions:IsShown())
      assert.is_false(box.clearButton:IsShown())
      assert.is_true(rawequal(box.clearButton, env.PlayerCodexSpecSearchClearButton))
      assert.is_true(rawequal(box.searchIcon, env.PlayerCodexSpecSearchSearchIcon))
      box:SetFocus()
      fake.type(box, "a")
      assert.is_false(box.Instructions:IsShown())
      assert.is_true(box.clearButton:IsShown())
      fake.click(box.clearButton)
      assert.equals("", box:GetText())
      assert.is_false(box:HasFocus())
      assert.is_true(box.Instructions:IsShown())
    end)

    it("HL3 loses the template's text handler to SetScript and keeps it with HookScript", function()
      local ran = 0
      box:SetScript("OnTextChanged", function() ran = ran + 1 end)
      fake.type(box, "a")
      assert.equals(1, ran)
      assert.is_true(box.Instructions:IsShown()) -- the template's handler is gone
      local hooked = env.CreateFrame("EditBox", nil, env.UIParent, "SearchBoxTemplate")
      hooked:HookScript("OnTextChanged", function() ran = ran + 1 end)
      fake.type(hooked, "a")
      assert.equals(2, ran)
      assert.is_false(hooked.Instructions:IsShown())
    end)

    it("HL3b clears the focus on Escape and Enter; losing the focus hides the clear button only when empty", function()
      box:SetFocus()
      assert.equals("editbox", fake.escape())
      assert.is_false(box:HasFocus())
      box:SetFocus()
      fake.pressEnter(box)
      assert.is_false(box:HasFocus())
      box:SetText("x") -- text in the box: losing the focus keeps the button
      box:SetFocus()
      box:ClearFocus()
      assert.is_true(box.clearButton:IsShown())
      box:SetText("")
      assert.is_false(box.clearButton:IsShown()) -- not focused and empty
    end)

    -- InputBoxTemplates.lua:156-176 and the client: SetFocus runs OnEditFocusGained, ClearFocus
    -- OnEditFocusLost (only on the box that had the focus), and taking the focus takes it from
    -- the box that had it.
    it("HL3c runs the focus scripts: gained shows the clear button, lost hides it when empty", function()
      assert.is_false(box.clearButton:IsShown())
      box:SetFocus()
      assert.is_true(box.clearButton:IsShown())
      box:SetFocus() -- already focused: nothing more happens
      box:ClearFocus()
      assert.is_false(box.clearButton:IsShown())
      local seen = {}
      box:SetScript("OnEditFocusGained", function() seen[#seen + 1] = "gained" end)
      box:SetScript("OnEditFocusLost", function() seen[#seen + 1] = "lost" end)
      box:ClearFocus() -- it has no focus: no script
      box:SetFocus()
      box:SetFocus()
      box:ClearFocus()
      assert.same({ "gained", "lost" }, seen)
    end)

    it("HL3d takes the focus from the box that had it, which loses it", function()
      local other = env.CreateFrame("EditBox", nil, env.UIParent, "SearchBoxTemplate")
      local lost = 0
      other:HookScript("OnEditFocusLost", function() lost = lost + 1 end)
      other:SetFocus()
      assert.is_true(other.clearButton:IsShown())
      box:SetFocus()
      assert.is_false(other:HasFocus())
      assert.is_true(box:HasFocus())
      assert.equals(1, lost)
      assert.is_false(other.clearButton:IsShown()) -- empty and unfocused now
    end)

    -- SearchBoxTemplate_OnTextChanged: the button hides only when the box is empty AND unfocused.
    it("HL2b shows the clear button for typed text without focus and keeps it on an empty focused box", function()
      box:SetText("a")
      assert.is_true(box.clearButton:IsShown())
      assert.is_false(box.Instructions:IsShown())
      box:SetText("")
      assert.is_false(box.clearButton:IsShown())
      assert.is_true(box.Instructions:IsShown())
      box:SetFocus()
      box:SetText("a")
      box:SetText("")
      assert.is_true(box.clearButton:IsShown()) -- focused: the button stays
      assert.is_true(box.Instructions:IsShown())
    end)
  end)

  describe("mouse focus", function()
    it("HL4 sends OnLeave to the last frame while the cursor is still over its parent, then OnEnter", function()
      local f = env.CreateFrame("Frame", nil, env.UIParent)
      local child = env.CreateFrame("Button", nil, f)
      local seen = {}
      f:SetScript("OnEnter", function() seen[#seen + 1] = "f enter" end)
      f:SetScript("OnLeave", function(self) seen[#seen + 1] = "f leave over=" .. tostring(self:IsMouseOver()) end)
      child:SetScript("OnEnter", function() seen[#seen + 1] = "child enter" end)
      child:SetScript("OnLeave", function() seen[#seen + 1] = "child leave" end)
      fake.hover(f)
      assert.is_true(f:IsMouseOver())
      fake.hover(child)
      assert.is_true(child:IsMouseOver())
      fake.hover(nil)
      assert.same({ "f enter", "f leave over=true", "child enter", "child leave" }, seen)
      assert.is_false(f:IsMouseOver())
      assert.is_false(child:IsMouseOver())
    end)

    it("HL4b hovering the frame the cursor is already on sends nothing", function()
      local f = env.CreateFrame("Frame", nil, env.UIParent)
      local seen = {}
      f:SetScript("OnEnter", function() seen[#seen + 1] = "enter" end)
      f:SetScript("OnLeave", function() seen[#seen + 1] = "leave" end)
      fake.hover(f)
      fake.hover(f)
      assert.same({ "enter" }, seen)
      fake.hover(nil)
      fake.hover(nil)
      assert.same({ "enter", "leave" }, seen)
    end)

    it("HL4c a frame hidden under the cursor gets OnLeave and no longer holds the mouse focus", function()
      local f = env.CreateFrame("Frame", nil, env.UIParent)
      local left = 0
      f:SetScript("OnLeave", function() left = left + 1 end)
      fake.hover(f)
      assert.is_true(rawequal(f, fake.mouseFocus))
      f:Hide()
      assert.equals(1, left)
      assert.is_nil(fake.mouseFocus)
      fake.hover(nil)
      assert.equals(1, left) -- no second leave for the hidden frame
    end)

    it("HL5 gives a disabled button no motion scripts unless SetMotionScriptsWhileDisabled(true)", function()
      local b = env.CreateFrame("Button", nil, env.UIParent)
      local n = 0
      b:SetScript("OnEnter", function() n = n + 1 end)
      b:SetScript("OnLeave", function() n = n + 10 end)
      b:Disable()
      fake.hover(b)
      fake.hover(nil)
      assert.equals(0, n)
      assert.is_false(b:GetMotionScriptsWhileDisabled())
      b:SetMotionScriptsWhileDisabled(true)
      assert.is_true(b:GetMotionScriptsWhileDisabled())
      fake.hover(b)
      fake.hover(nil)
      assert.equals(11, n)
      local f = env.CreateFrame("Frame", nil, env.UIParent) -- a frame has no enabled state
      f:SetScript("OnEnter", function() n = n + 100 end)
      fake.hover(f)
      assert.equals(111, n)
    end)
  end)

  describe("ScrollBox list", function()
    local inits
    -- A WowScrollBoxList of the given height over n indices (extent 38).
    local function list(n, height, initializer)
      local box = env.CreateFrame("Frame", nil, env.UIParent, "WowScrollBoxList")
      box:SetSize(378, height or 368)
      local bar = env.CreateFrame("EventFrame", nil, env.UIParent, "MinimalScrollBar")
      local view = env.CreateScrollBoxListLinearView()
      view:SetElementExtent(38)
      inits = {}
      view:SetElementInitializer("Button", initializer or function(frame, data) inits[#inits + 1] = { frame, data } end)
      env.ScrollUtil.InitScrollBoxListWithScrollBar(box, bar, view)
      if n then box:SetDataProvider(env.CreateIndexRangeDataProvider(n)) end
      return box, view, bar
    end
    local function shown(box)
      local out = {}
      for _, f in ipairs(box:GetFrames()) do out[#out + 1] = f:GetElementData() end
      return out
    end
    local function offset(box) return math.floor(box:GetDerivedScrollOffset() + 0.5) end

    it("HL6 refuses a box without a view, a nil data provider and a view without an initializer", function()
      local box = env.CreateFrame("Frame", nil, env.UIParent, "WowScrollBoxList")
      assert.matches("requires a ScrollBoxViewMixin%-compatible view", select(2, pcall(box.Init, box)))
      local b2 = list()
      assert.matches("dataProvider was nil", select(2, pcall(b2.SetDataProvider, b2, nil)))
      local b3 = env.CreateFrame("Frame", nil, env.UIParent, "WowScrollBoxList")
      b3:Init(env.CreateScrollBoxListLinearView())
      assert.matches("elementFactory was nil", select(2, pcall(b3.SetDataProvider, b3, env.CreateIndexRangeDataProvider(3))))
    end)

    it("HL7 gives frames to the visible range only, children of the ScrollTarget, laid out 38 apart", function()
      local box = list(100, 368)
      assert.same({ 1, 2, 3, 4, 5, 6, 7, 8, 9, 10 }, shown(box))
      for i, f in ipairs(box:GetFrames()) do
        assert.equals("Button", f:GetObjectType())
        assert.is_true(rawequal(f:GetParent(), box.ScrollTarget))
        assert.is_true(f:IsShown())
        assert.equals(38, f:GetHeight())
        assert.same({ { "TOPLEFT", box.ScrollTarget, "TOPLEFT", 0, -(i - 1) * 38 },
          { "TOPRIGHT", box.ScrollTarget, "TOPRIGHT", 0, -(i - 1) * 38 } }, f.points)
      end
      assert.equals(10, #inits)
      for i, call in ipairs(inits) do
        assert.is_true(rawequal(call[1], box:GetFrames()[i]))
        assert.equals(i, call[2])
      end
      assert.equals(10, #list(100, 380):GetFrames()) -- exactly ten rows fill 380
      local scrolled = list(100, 368)
      scrolled:SetScrollPercentage(20 / 3432) -- 20 down: rows 1 to 11 are partly visible
      assert.equals(11, #scrolled:GetFrames())
    end)

    it("HL8 reuses released frames and hides the ones that leave the range", function()
      local box = list(100, 368)
      local first = box:GetFrames()[1]
      local widgets = #fake.widgets
      box:SetDataProvider(env.CreateIndexRangeDataProvider(100))
      assert.equals(widgets, #fake.widgets)
      box:SetDataProvider(env.CreateIndexRangeDataProvider(3))
      assert.same({ 1, 2, 3 }, shown(box))
      assert.equals(widgets, #fake.widgets)
      local reused = false
      for _, f in ipairs(box:GetFrames()) do reused = reused or rawequal(f, first) end
      assert.is_true(reused)
      local released = fake.findAll(function(w) return w.parent == box.ScrollTarget and not w:IsShown() end)
      assert.equals(7, #released)
      for _, f in ipairs(released) do assert.same({}, f.points) end
      box:SetDataProvider(env.CreateIndexRangeDataProvider(100))
      box:ScrollToEnd()
      assert.equals(3432, offset(box))
      assert.same({ 91, 92, 93, 94, 95, 96, 97, 98, 99, 100 }, shown(box))
      assert.equals(widgets, #fake.widgets)
    end)

    -- ScrollBoxListView.lua:361-474 releases every frame and acquires again: the pool gives the
    -- last released first, so row i gets frame i back when nothing about the range changed.
    it("HL8b gives row i the same frame back after an update of the same size", function()
      local box = list(100, 368)
      local before = box:GetFrames()
      local copy = {}
      for i, f in ipairs(before) do copy[i] = f end
      box:SetDataProvider(env.CreateIndexRangeDataProvider(100), true)
      local after = box:GetFrames()
      assert.equals(#copy, #after)
      for i, f in ipairs(copy) do assert.is_true(rawequal(f, after[i])) end
    end)

    it("HL9 calls the initializer through securecall: an error reaches the handler and the other rows are still filled", function()
      local filled = {}
      local box = list(nil, 368, function(frame, i)
        if i == 2 then error("init boom", 0) end
        filled[#filled + 1] = i
        frame.filled = i
      end)
      box:SetDataProvider(env.CreateIndexRangeDataProvider(4))
      assert.same({ "init boom" }, env.errors)
      assert.same({ 1, 3, 4 }, filled)
    end)

    it("HL10 keeps the offset on a retained update and goes to the top otherwise", function()
      local box = list(100, 368)
      box:SetScrollPercentage(380 / 3432)
      assert.equals(380, offset(box))
      box:SetDataProvider(env.CreateIndexRangeDataProvider(100), true)
      assert.equals(380, offset(box))
      box:SetDataProvider(env.CreateIndexRangeDataProvider(100), false)
      assert.equals(0, offset(box))
      box:SetScrollPercentage(380 / 3432)
      box:SetDataProvider(env.CreateIndexRangeDataProvider(50), true)
      assert.equals(380, offset(box))
      assert.is_true(math.abs(box:GetScrollPercentage() - 380 / 1532) < 1e-9)
      box:SetDataProvider(env.CreateIndexRangeDataProvider(5), true)
      assert.equals(0, offset(box)) -- nothing scrolls
      assert.same({ 1, 2, 3, 4, 5 }, shown(box))
    end)

    it("HL11 enumerates an index range and updates at once when its size changes", function()
      local dp = env.CreateIndexRangeDataProvider(9)
      local seen = {}
      for i, data in dp:Enumerate(3, 5) do seen[#seen + 1] = i .. ":" .. data end
      assert.same({ "3:3", "4:4", "5:5" }, seen)
      assert.equals(9, dp:GetSize())
      local box = list(5, 368)
      assert.equals(5, #box:GetFrames())
      box:GetDataProvider():SetSize(20)
      assert.equals(10, #box:GetFrames())
    end)

    -- IsMouseOver is a rect test: an update hides every row (OnLeave for the one under the
    -- cursor) and lays the new ones out in the same slots, so the row placed where the cursor
    -- rests is under it and has the mouse focus (the client's next focus update; C side).
    it("HL13 puts the row laid out under a resting cursor under it, with the mouse focus", function()
      local box = list(100, 368)
      local left = {}
      for _, f in ipairs(box:GetFrames()) do
        f:SetScript("OnLeave", function(self) left[#left + 1] = self end)
      end
      local second = box:GetFrames()[2]
      fake.hover(second)
      box:SetDataProvider(env.CreateIndexRangeDataProvider(100), true)
      assert.same({ second }, left) -- hidden under the cursor
      local over = {}
      for i, f in ipairs(box:GetFrames()) do
        if f:IsMouseOver() then over[#over + 1] = i end
      end
      assert.same({ 2 }, over)
      assert.is_true(rawequal(box:GetFrames()[2], fake.mouseFocus))
      box:SetScrollPercentage(38 / 3432) -- one row down: the cursor rests on what is now row 3
      over = {}
      for _, f in ipairs(box:GetFrames()) do
        if f:IsMouseOver() then over[#over + 1] = f:GetElementData() end
      end
      assert.same({ 3 }, over)
      local third
      for _, f in ipairs(box:GetFrames()) do
        if f:GetElementData() == 3 then third = f end
      end
      assert.is_true(rawequal(third, fake.mouseFocus)) -- the focus moved to the row now under it
      left = {}
      for _, f in ipairs(box:GetFrames()) do
        f:SetScript("OnLeave", function(self) left[#left + 1] = self end)
      end
      fake.hover(nil)
      assert.same({ third }, left) -- the leave goes to that row, not to a stale hidden frame
      for _, f in ipairs(box:GetFrames()) do assert.is_false(f:IsMouseOver()) end
    end)

    -- The same focus update that hands the row the focus sends it OnEnter, after the Lua update
    -- is over: the row has been laid out and initialized by then (C side; ScrollBoxListView.lua
    -- :361-474 hides the released row, which is what sent OnLeave).
    it("HL14 sends OnEnter to the row laid out under a resting cursor, after its initializer", function()
      local order = {}
      local box = list(100, 368, function(frame, data) order[#order + 1] = "init" .. data end)
      for _, f in ipairs(box:GetFrames()) do
        f:SetScript("OnEnter", function(self) order[#order + 1] = "enter" .. self:GetElementData() end)
        f:SetScript("OnLeave", function(self) order[#order + 1] = "leave" .. self:GetElementData() end)
      end
      fake.hover(box:GetFrames()[2])
      order = {}
      box:SetDataProvider(env.CreateIndexRangeDataProvider(100), true)
      -- the released row 2 left, every row was initialized, then the row now under the cursor entered
      local entered, lastInit
      for i, e in ipairs(order) do
        if e:sub(1, 5) == "enter" then entered = i end
        if e:sub(1, 4) == "init" then lastInit = i end
      end
      assert.equals("leave2", order[1])
      assert.is_true(entered ~= nil and lastInit ~= nil and entered > lastInit)
      assert.equals("enter2", order[entered])
      assert.is_true(rawequal(box:GetFrames()[2], fake.mouseFocus))
      -- nothing else enters, and no cursor means no OnEnter
      local enters = 0
      for _, e in ipairs(order) do if e:sub(1, 5) == "enter" then enters = enters + 1 end end
      assert.equals(1, enters)
      fake.hover(nil)
      order = {}
      box:SetDataProvider(env.CreateIndexRangeDataProvider(100), true)
      for _, e in ipairs(order) do assert.is_nil(e:find("^enter")) end
    end)

    -- ScrollBox.lua:614-616 -> ScrollBoxListView.lua:449-457: every shown row's initializer runs
    -- again in place, then OnInitializedFrame; nothing is released, hidden or entered.
    it("HL15 ReinitializeFrames runs each shown row's initializer again, in place", function()
      local box = list(100, 368)
      local frames, count = {}, #box:GetFrames()
      for i, f in ipairs(box:GetFrames()) do frames[i] = f end
      local events = {}
      box:RegisterCallback("OnInitializedFrame", function(_, frame, data) events[#events + 1] = { frame, data } end)
      local left = 0
      for _, f in ipairs(frames) do f:SetScript("OnLeave", function() left = left + 1 end) end
      fake.hover(frames[2])
      inits = {}
      box:ReinitializeFrames()
      assert.equals(count, #inits)
      assert.equals(count, #events)
      for i = 1, count do
        assert.is_true(rawequal(frames[i], inits[i][1]) and rawequal(frames[i], events[i][1]))
        assert.is_true(rawequal(frames[i], box:GetFrames()[i]))
        assert.equals(i, inits[i][2])
      end
      assert.equals(0, left)
      assert.is_true(frames[2]:IsShown() and frames[2]:IsMouseOver())
    end)

    it("HL12 binds a box and a bar 1:1", function()
      local box, view, bar = list(3)
      local other = env.CreateFrame("Frame", nil, env.UIParent, "WowScrollBoxList")
      assert.matches("1:1 pairing", select(2, pcall(env.ScrollUtil.InitScrollBoxListWithScrollBar, other, bar, view)))
      local otherBar = env.CreateFrame("EventFrame", nil, env.UIParent, "MinimalScrollBar")
      assert.matches("1:1 pairing", select(2, pcall(env.ScrollUtil.InitScrollBoxListWithScrollBar, box, otherBar, view)))
      assert.has_no.errors(function() env.ScrollUtil.InitScrollBoxListWithScrollBar(box, bar, view) end)
    end)
  end)
end)

-- TASK-026: the settings column's fakes. ScrollFrameTemplate (SecureUIPanelTemplates.xml:24-36,
-- ScrollFrame_OnLoad in SecureUIPanelTemplates.lua:1-33, ScrollDefine.lua:1-4,
-- ScrollUtil.InitScrollFrameWithScrollBar in ScrollUtil.lua:215-272) over the ScrollFrame and the
-- ScrollBarMixin part (ScrollBar.lua, ScrollController.lua), UIRadioButtonTemplate
-- (CheckButtonTemplates.xml:4-24), InputBoxTemplate (InputBoxTemplates.xml:4-11, 42-70 and
-- InputBoxTemplates.lua:1-19), the wheel, IsShiftKeyDown, a click into an edit box and Escape
-- over the Settings panel (Blizzard_SettingsPanel.lua:40-46). Forever = live for every line.
describe("settings column fakes", function()
  local env, fake
  before_each(function() _, env, fake = ui.load({ strict_safe = false, files = {} }) end)

  -- A 300 x 200 ScrollFrameTemplate frame and a 300 x h scroll child.
  local function scrollFrame(h)
    local sf = env.CreateFrame("ScrollFrame", nil, env.UIParent, "ScrollFrameTemplate")
    sf:SetPoint("TOPLEFT", 10, -10)
    sf:SetSize(300, 200)
    local c = env.CreateFrame("Frame", nil, sf)
    c:SetSize(300, h)
    sf:SetScrollChild(c)
    return sf, c
  end

  describe("ScrollFrameTemplate", function()
    it("HS1 makes .ScrollBar, an 8-wide MinimalScrollBar EventFrame 6 right of the frame (+2 at the top, +5 at the bottom), shown", function()
      local sf = scrollFrame(100)
      local bar = sf.ScrollBar
      assert.equals("EventFrame", bar:GetObjectType())
      assert.equals("MinimalScrollBar", bar.template)
      assert.is_true(rawequal(sf, bar:GetParent()))
      local _, b, r, t = fake.rect(sf)
      assert.same({ r + 6, b + 5, r + 14, t + 2 }, { fake.rect(bar) })
      assert.is_true(bar:IsShown()) -- no scrollBarHideIfUnscrollable key: shown with nothing to scroll
    end)

    it("HS2 each range is how far the child passes the frame, 0 when it fits; a new child size fires OnScrollRangeChanged once", function()
      local sf, c = scrollFrame(100)
      assert.equals(0, sf:GetVerticalScrollRange())
      assert.equals(0, sf:GetHorizontalScrollRange())
      local seen = {}
      sf:HookScript("OnScrollRangeChanged", function(_, x, y) seen[#seen + 1] = { x, y } end)
      c:SetHeight(450)
      assert.equals(250, sf:GetVerticalScrollRange())
      c:SetWidth(320)
      assert.equals(20, sf:GetHorizontalScrollRange())
      c:SetWidth(320)
      assert.same({ { 0, 250 }, { 20, 250 } }, seen)
    end)

    it("HS3 SetHideIfUnscrollable(true): the bar shows exactly while the child is taller than the frame", function()
      local sf, c = scrollFrame(100)
      sf.ScrollBar:SetHideIfUnscrollable(true)
      assert.is_false(sf.ScrollBar:IsShown())
      c:SetHeight(200)
      assert.is_false(sf.ScrollBar:IsShown()) -- visible extent 1: nothing to scroll
      c:SetHeight(201)
      assert.is_true(sf.ScrollBar:IsShown())
      assert.near(200 / 201, sf.ScrollBar:GetVisibleExtentPercentage(), 1e-9)
      c:SetHeight(150)
      assert.is_false(sf.ScrollBar:IsShown())
    end)

    it("HS4 a wheel notch scrolls 30 units, or what is left; the child is drawn moved up by the offset", function()
      local sf, c = scrollFrame(400)
      local top = select(4, fake.rect(c))
      assert.equals(select(4, fake.rect(sf)), top)
      fake.wheel(sf, -1)
      assert.near(30, sf:GetVerticalScroll(), 1e-9)
      assert.near(top + 30, select(4, fake.rect(c)), 1e-9)
      for _ = 1, 10 do fake.wheel(sf, -1) end
      assert.near(200, sf:GetVerticalScroll(), 1e-9)
      for _ = 1, 10 do fake.wheel(sf, 1) end
      assert.near(0, sf:GetVerticalScroll(), 1e-9)
      c:SetHeight(220)
      fake.wheel(sf, -1)
      assert.near(20, sf:GetVerticalScroll(), 1e-9)
    end)

    it("HS5 nothing to scroll leaves the offset at 0; a hidden frame takes no wheel", function()
      local sf = scrollFrame(100)
      fake.wheel(sf, -1)
      assert.equals(0, sf:GetVerticalScroll())
      local hidden = scrollFrame(400)
      hidden:Hide()
      fake.wheel(hidden, -1)
      assert.equals(0, hidden:GetVerticalScroll())
    end)

    it("HS6 SetVerticalScroll moves the bar to offset / range, and the bar's OnScroll sets the offset", function()
      local sf = scrollFrame(400)
      sf:SetVerticalScroll(50)
      assert.near(0.25, sf.ScrollBar:GetScrollPercentage(), 1e-9)
      sf.ScrollBar:SetScrollPercentage(1)
      assert.near(200, sf:GetVerticalScroll(), 1e-9)
      sf.ScrollBar:SetScrollPercentage(2) -- Saturate (ScrollController.lua:178)
      assert.equals(1, sf.ScrollBar:GetScrollPercentage())
      assert.near(200, sf:GetVerticalScroll(), 1e-9)
    end)
  end)

  describe("UIRadioButtonTemplate", function()
    it("HS7 a 16x16 CheckButton with $parentText as .text (no .Text), GameFontNormalSmall on its RIGHT +5; a click flips it", function()
      local r = env.CreateFrame("CheckButton", "PlayerCodexSpecRadio", env.UIParent, "UIRadioButtonTemplate")
      assert.same({ 16, 16 }, { r:GetSize() })
      assert.is_true(rawequal(r.text, env.PlayerCodexSpecRadioText))
      assert.is_nil(r.Text)
      assert.equals("GameFontNormalSmall", r.text:GetFontObject())
      local p = r.text.points[1]
      assert.same({ "LEFT", "RIGHT", 5, 0 }, { p[1], p[3], p[4], p[5] })
      assert.is_true(rawequal(r, p[2]))
      assert.equals("Interface\\Buttons\\UI-RadioButton", r.normal)
      assert.is_nil(r:GetScript("OnClick"))
      fake.click(r)
      assert.is_true(r:GetChecked())
      fake.click(r)
      assert.is_false(r:GetChecked())
    end)
  end)

  describe("InputBoxTemplate", function()
    local box, other
    before_each(function()
      box = env.CreateFrame("EditBox", nil, env.UIParent, "InputBoxTemplate")
      other = env.CreateFrame("EditBox", nil, env.UIParent, "InputBoxTemplate")
      box:SetPoint("TOPLEFT", 100, -100)
      box:SetSize(180, 20)
    end)

    it("HS8 ChatFontNormal text, the border 5 left of the box, the mouse on, the EditBox autoFocus default kept; 12 letters are 12 UTF-8 letters", function()
      assert.equals("ChatFontNormal", box:GetFontObject())
      assert.same({ 8, 20 }, { box.Left:GetSize() })
      assert.equals(95, (fake.rect(box.Left)))
      assert.is_true(box.mouse)
      assert.is_true(box:IsAutoFocus())
      box:SetAutoFocus(false)
      assert.is_false(box:IsAutoFocus())
      box:SetMaxLetters(12)
      fake.type(box, ("界"):rep(13))
      assert.equals(12, box:GetNumLetters())
    end)

    it("HS9 the stock focus highlight: gaining the focus highlights the text, losing it clears it; Escape clears the focus", function()
      box:SetText("abc")
      box:SetFocus()
      assert.is_true(fake.highlighted(box))
      box:ClearFocus()
      assert.is_false(fake.highlighted(box))
      box:SetFocus()
      assert.equals("editbox", fake.escape())
      assert.is_false(box:HasFocus())
    end)

    it("HS10 Tab focuses the nextEditBox, Shift+Tab the previousEditBox; neither set, the focus stays", function()
      box.nextEditBox, other.previousEditBox = other, box
      box:SetFocus()
      box:GetScript("OnTabPressed")(box)
      assert.is_true(other:HasFocus())
      fake.shift(true)
      other:GetScript("OnTabPressed")(other)
      assert.is_true(box:HasFocus())
      assert.is_true(env.IsShiftKeyDown())
      fake.shift(false)
      assert.is_false(env.IsShiftKeyDown())
      other:SetFocus()
      other:GetScript("OnTabPressed")(other)
      assert.is_true(other:HasFocus())
    end)

    it("HS11 a click focuses an enabled, visible box; a disabled or hidden one takes no focus", function()
      fake.click(box)
      assert.is_true(box:HasFocus())
      other:Disable()
      fake.click(other)
      assert.is_true(box:HasFocus())
      other:Enable()
      other:Hide()
      fake.click(other)
      assert.is_false(other:HasFocus())
    end)
  end)

  it("HS12 Escape: a focused box first, then the shown Settings panel closes, then the game menu", function()
    local box = env.CreateFrame("EditBox", nil, env.UIParent, "InputBoxTemplate")
    fake.settings.open()
    box:SetFocus()
    assert.equals("editbox", fake.escape())
    assert.is_true(fake.settings.panel:IsShown())
    assert.equals("settings", fake.escape())
    assert.is_false(fake.settings.panel:IsShown())
    assert.equals("menu", fake.escape())
  end)

  it("HS13 SetHitRectInsets round-trips; a frame starts with none", function()
    local b = env.CreateFrame("CheckButton", nil, env.UIParent, "UICheckButtonTemplate")
    assert.same({ 0, 0, 0, 0 }, { b:GetHitRectInsets() })
    b:SetHitRectInsets(0, -282, 0, 0)
    assert.same({ 0, -282, 0, 0 }, { b:GetHitRectInsets() })
  end)
end)

-- TASK-030: the screen, the UI scale and Blizzard's PixelUtil, as the hairlines read them.
describe("screen and scale fakes", function()
  local env, fake
  before_each(function() _, env, fake = ui.load({ strict_safe = false, files = {} }) end)

  it("PX-f1 GetPhysicalScreenSize returns the display's pixels: 1024 x 768 until fake.setDisplay", function()
    assert.same({ 1024, 768 }, { env.GetPhysicalScreenSize() })
    fake.setDisplay(2560, 1440)
    assert.same({ 2560, 1440 }, { env.GetPhysicalScreenSize() })
  end)

  it("PX-f2 Round rounds to the nearest integer, a half away from zero", function()
    assert.equals(1, env.Round(0.5))
    assert.equals(0, env.Round(0.49))
    assert.equals(2, env.Round(1.5))
    assert.equals(-1, env.Round(-0.5))
    assert.equals(-1, env.Round(-1.49))
    assert.equals(-2, env.Round(-1.5))
    assert.equals(3, env.Round(3))
  end)

  it("PX-f3 GetEffectiveScale multiplies the region's own scale up the parent chain to UIParent's", function()
    local f = env.CreateFrame("Frame", nil, env.UIParent)
    local c = env.CreateFrame("Frame", nil, f)
    local t = c:CreateTexture(nil, "BORDER")
    assert.equals(1, t:GetEffectiveScale())
    fake.setUIScale(0.8)
    f:SetScale(0.5)
    assert.equals(0.8, env.UIParent:GetEffectiveScale())
    assert.equals(0.4, f:GetEffectiveScale())
    assert.equals(0.4, c:GetEffectiveScale())
    c:SetScale(2)
    assert.equals(0.8, t:GetEffectiveScale())
  end)

  it("PX-f4 setUIScale sets UIParent's scale, then fires UI_SCALE_CHANGED (the new scale already read)", function()
    local seen = {}
    local f = env.CreateFrame("Frame")
    f:RegisterEvent("UI_SCALE_CHANGED")
    f:SetScript("OnEvent", function(_, event) seen[#seen + 1] = { event, env.UIParent:GetScale() } end)
    fake.setUIScale(0.71)
    assert.same({ { "UI_SCALE_CHANGED", 0.71 } }, seen)
  end)

  it("PX-f5 setDisplay sets the physical size, then fires DISPLAY_SIZE_CHANGED (the new size already read)", function()
    local seen = {}
    local f = env.CreateFrame("Frame")
    f:RegisterEvent("DISPLAY_SIZE_CHANGED")
    f:SetScript("OnEvent", function(_, event) seen[#seen + 1] = { event, select(2, env.GetPhysicalScreenSize()) } end)
    fake.setDisplay(1920, 1080)
    assert.same({ { "DISPLAY_SIZE_CHANGED", 1080 } }, seen)
  end)

  it("PX-f6 UIParent spans the screen in its own units: 768 / scale high, the display's aspect wide", function()
    assert.same({ 0, 0, 1024, 768 }, { fake.rect(env.UIParent) })
    fake.setDisplay(1920, 1080)
    assert.near(768, env.UIParent:GetHeight(), 1e-9)
    assert.near(1920 / 1080 * 768, env.UIParent:GetWidth(), 1e-9)
    fake.setUIScale(0.75)
    local l, b, r, t = fake.rect(env.UIParent)
    assert.same({ 0, 0 }, { l, b })
    assert.near(1024, t, 1e-9)
    assert.near(1920 / 1080 * 1024, r, 1e-9)
    assert.near(1024, env.UIParent:GetHeight(), 1e-9)
    assert.near(1920 / 1080 * 1024, env.UIParent:GetWidth(), 1e-9)
    local f = env.CreateFrame("Frame", nil, env.UIParent)
    f:SetSize(10, 10)
    f:SetPoint("TOPRIGHT")
    assert.near(t, select(4, fake.rect(f)), 1e-9)
  end)

  it("PX-f7 PixelUtil.GetPixelToUIUnitFactor is 768 / the physical height", function()
    assert.equals(1, env.PixelUtil.GetPixelToUIUnitFactor())
    fake.setDisplay(1920, 1080)
    assert.equals(768 / 1080, env.PixelUtil.GetPixelToUIUnitFactor())
  end)

  it("PX-f8 GetNearestPixelSize rounds the size to whole pixels at the scale, then back to units", function()
    fake.setDisplay(1920, 1080)
    local P, f = env.PixelUtil, 768 / 1080
    -- 1 unit at scale 0.68 is 0.956 pixels: one pixel, 1.046 units
    assert.near(1 * f / 0.68, P.GetNearestPixelSize(1, 0.68), 1e-12)
    -- 1 unit at scale 1.15 is 1.617 pixels: two
    assert.near(2 * f / 1.15, P.GetNearestPixelSize(1, 1.15), 1e-12)
    -- 10 units at scale 1 is 14.06 pixels: fourteen
    assert.near(14 * f, P.GetNearestPixelSize(10, 1), 1e-12)
    -- a negative size rounds the same way
    assert.near(-14 * f, P.GetNearestPixelSize(-10, 1), 1e-12)
  end)

  it("PX-f9 GetNearestPixelSize clamps to minPixels: up for a positive size, down for a negative one", function()
    fake.setDisplay(1920, 1080)
    local P, f = env.PixelUtil, 768 / 1080
    assert.equals(0, P.GetNearestPixelSize(0.2, 1)) -- 0.28 pixels rounds to none
    assert.near(1 * f, P.GetNearestPixelSize(0.2, 1, 1), 1e-12)
    assert.near(-1 * f, P.GetNearestPixelSize(-0.2, 1, 1), 1e-12)
    assert.near(3 * f, P.GetNearestPixelSize(0.2, 1, 3), 1e-12)
    -- minPixels below the rounded count changes nothing
    assert.near(14 * f, P.GetNearestPixelSize(10, 1, 1), 1e-12)
  end)

  it("PX-f10 GetNearestPixelSize of 0 is 0 without minPixels (or minPixels 0), else minPixels pixels", function()
    fake.setDisplay(1920, 1080)
    local P = env.PixelUtil
    assert.equals(0, P.GetNearestPixelSize(0, 0.7))
    assert.equals(0, P.GetNearestPixelSize(0, 0.7, 0))
    assert.near(768 / 1080 / 0.7, P.GetNearestPixelSize(0, 0.7, 1), 1e-12)
  end)

  it("PX-f11 PixelUtil reads GetPhysicalScreenSize and Round from the env at each call", function()
    env.GetPhysicalScreenSize = function() return 100, 384 end
    assert.equals(2, env.PixelUtil.GetPixelToUIUnitFactor())
    env.Round = function() return 7 end
    assert.equals(14, env.PixelUtil.GetNearestPixelSize(1, 1))
    env.GetPhysicalScreenSize = function() error("no screen") end
    assert.has_error(function() env.PixelUtil.GetNearestPixelSize(1, 1, 1) end, "no screen")
  end)
end)

-- TASK-038: the onboarding's fakes, each fact as the client gives it (citations in ui.lua).
describe("onboarding fakes (TASK-038)", function()
  local env, fake
  before_each(function() _, env, fake = ui.load({ strict_safe = false, files = {} }) end)

  it("OB-fake-glowarrow GlowBoxArrowTemplate: 53 x 21; Arrow ARTWORK 53 x 21 at TOPLEFT; Glow BORDER 65 x 28, ADD, .5, at TOP", function()
    local a = env.CreateFrame("Frame", nil, env.UIParent, "GlowBoxArrowTemplate")
    assert.same({ 53, 21 }, { a:GetSize() })
    assert.same({ 53, 21 }, { a.Arrow:GetSize() })
    assert.equals("ARTWORK", (a.Arrow:GetDrawLayer()))
    assert.equals("TOPLEFT", (a.Arrow:GetPoint(1)))
    assert.same({ 0.78515625, 0.54687500, 0.78515625, 0.58789063, 0.99218750, 0.54687500, 0.99218750, 0.58789063 },
      { a.Arrow:GetTexCoord() })
    assert.same({ 65, 28 }, { a.Glow:GetSize() })
    assert.equals("BORDER", (a.Glow:GetDrawLayer()))
    assert.equals("ADD", a.Glow:GetBlendMode())
    assert.equals(0.5, a.Glow:GetAlpha())
    assert.equals("TOP", (a.Glow:GetPoint(1)))
  end)

  it("OB-fake-glowbox GlowBoxTemplate: a BG inset 1, eight ADD glow edges under it and eight shadows under those; no size, text or close button", function()
    local b = env.CreateFrame("Frame", nil, env.UIParent, "GlowBoxTemplate")
    assert.same({ 0, 0 }, { b:GetSize() })
    assert.equals("BACKGROUND", (b.BG:GetDrawLayer()))
    assert.same({ "TOPLEFT", b, "TOPLEFT", 1, -1 }, { b.BG:GetPoint(1) })
    assert.same({ "BOTTOMRIGHT", b, "BOTTOMRIGHT", -1, 1 }, { b.BG:GetPoint(2) })
    for _, part in ipairs({ "TopLeft", "TopRight", "BottomLeft", "BottomRight", "Top", "Bottom", "Left", "Right" }) do
      assert.same({ "BACKGROUND", -1 }, { b["Glow" .. part]:GetDrawLayer() })
      assert.equals("ADD", b["Glow" .. part]:GetBlendMode())
      assert.same({ "BACKGROUND", -2 }, { b["Shadow" .. part]:GetDrawLayer() })
    end
    assert.is_nil(b.CloseButton)
    assert.is_nil(b.Text)
  end)

  it("OB-fake-backdrop TooltipBackdropTemplate: a NineSlice over the frame that takes the backdrop colours", function()
    local f = env.CreateFrame("Frame", nil, env.UIParent, "TooltipBackdropTemplate")
    assert.equals("TooltipDefaultLayout", f.layoutType)
    assert.equals(f, f.NineSlice.allPoints)
    f:SetBackdropColor(0.1, 0.2, 0.3, 0.9)
    f:SetBackdropBorderColor(1, 0.8, 0, 1)
    assert.same({ 0.1, 0.2, 0.3, 0.9 }, f.NineSlice.centerColor)
    assert.same({ 1, 0.8, 0, 1 }, f.NineSlice.borderColor)
  end)

  it("OB-fake-templateinfo GetTemplateInfo: a table for a defined template, nothing for an unknown one", function()
    assert.equals("table", type(env.C_XMLUtil.GetTemplateInfo("GlowBoxTemplate")))
    assert.equals(0, select("#", env.C_XMLUtil.GetTemplateInfo("NoSuchTemplate")))
    assert.has_error(function() env.C_XMLUtil.GetTemplateInfo(nil) end)
  end)

  it("OB-fake-without withoutTemplates: CreateFrame raises for each and GetTemplateInfo returns nothing", function()
    local _, e = ui.load({ strict_safe = false, files = {}, withoutTemplates = { "GlowBoxTemplate", "GlowBoxArrowTemplate" } })
    for _, t in ipairs({ "GlowBoxTemplate", "GlowBoxArrowTemplate" }) do
      assert.equals(0, select("#", e.C_XMLUtil.GetTemplateInfo(t)))
      assert.has_error(function() e.CreateFrame("Frame", nil, e.UIParent, t) end,
        "CreateFrame: unknown template '" .. t .. "' (register it in ui.TEMPLATES)")
    end
    assert.equals("table", type(e.C_XMLUtil.GetTemplateInfo("TooltipBackdropTemplate")))
  end)

  it("OB-fake-rotation SetClampedTextureRotation swaps the size at 90 and 270, reorders the coordinates, returns early on a repeat, raises for 45", function()
    local t = env.UIParent:CreateTexture(nil, "ARTWORK")
    t:SetSize(53, 21)
    t:SetTexCoord(1, 2, 3, 4, 5, 6, 7, 8)
    env.SetClampedTextureRotation(t, 90)
    assert.same({ 21, 53 }, { t:GetSize() })
    assert.same({ 3, 4, 7, 8, 1, 2, 5, 6 }, { t:GetTexCoord() })
    t:SetSize(1, 1)
    env.SetClampedTextureRotation(t, 90) -- a repeat: nothing
    assert.same({ 1, 1 }, { t:GetSize() })
    env.SetClampedTextureRotation(t, 180)
    assert.same({ 53, 21 }, { t:GetSize() })
    assert.same({ 7, 8, 5, 6, 3, 4, 1, 2 }, { t:GetTexCoord() })
    env.SetClampedTextureRotation(t, 270)
    assert.same({ 21, 53 }, { t:GetSize() })
    assert.same({ 5, 6, 1, 2, 7, 8, 3, 4 }, { t:GetTexCoord() })
    env.SetClampedTextureRotation(t, 0)
    assert.same({ 1, 2, 3, 4, 5, 6, 7, 8 }, { t:GetTexCoord() })
    assert.has_error(function() env.SetClampedTextureRotation(t, 45) end,
      "SetRotation: rotationDegrees must be 0, 90, 180, or 270")
  end)

  it("OB-fake-rect GetRect is in the region's own scale (a frame at .5 reports twice its drawn rect), nothing without points", function()
    local f = env.CreateFrame("Frame", nil, env.UIParent)
    f:SetSize(100, 50)
    f:SetPoint("BOTTOMLEFT", 10, 20)
    assert.same({ 10, 20, 100, 50 }, { f:GetRect() })
    f:SetScale(0.5)
    local l, b, r, t = fake.rect(f)
    assert.same({ 2 * l, 2 * b, 2 * (r - l), 2 * (t - b) }, { f:GetRect() })
    local loose = env.CreateFrame("Frame", nil, env.UIParent)
    assert.equals(0, select("#", loose:GetRect()))
  end)

  it("OB-fake-keyboard a frame takes no keyboard until EnableKeyboard(true); then Escape is its OnKeyDown, after a focused edit box", function()
    local f = env.CreateFrame("Frame", nil, env.UIParent)
    assert.is_false(f:IsKeyboardEnabled())
    local keys = {}
    f:SetScript("OnKeyDown", function(_, key) keys[#keys + 1] = key end)
    local w = env.CreateFrame("Frame", "PlayerCodexSpecKeys", env.UIParent)
    env.UISpecialFrames[#env.UISpecialFrames + 1] = "PlayerCodexSpecKeys"
    f:EnableKeyboard(true)
    assert.is_true(f:IsKeyboardEnabled())
    local box = env.CreateFrame("EditBox", nil, env.UIParent)
    box:SetFocus()
    assert.equals("editbox", fake.escape())
    box:ClearFocus()
    assert.equals("keyboard", fake.escape())
    assert.same({ "ESCAPE" }, keys)
    assert.is_true(w:IsShown())
    f:EnableKeyboard(false)
    assert.equals("window", fake.escape())
    assert.is_false(w:IsShown())
  end)

  it("OB-fake-combat enterCombat fires PLAYER_REGEN_DISABLED while InCombatLockdown() is false; leaveCombat fires ENABLED once it is false", function()
    local seen = {}
    local f = env.CreateFrame("Frame")
    f:RegisterEvent("PLAYER_REGEN_DISABLED")
    f:RegisterEvent("PLAYER_REGEN_ENABLED")
    f:SetScript("OnEvent", function(_, event) seen[#seen + 1] = { event, env.InCombatLockdown() } end)
    fake.enterCombat()
    assert.is_true(env.InCombatLockdown())
    fake.leaveCombat()
    assert.is_false(env.InCombatLockdown())
    assert.same({ { "PLAYER_REGEN_DISABLED", false }, { "PLAYER_REGEN_ENABLED", false } }, seen)
  end)

  it("OB-fake-buttonfont a UIPanelButtonTemplate draws its text in GameFontNormal, and in GameFontDisable while disabled", function()
    local b = env.CreateFrame("Button", nil, env.UIParent, "UIPanelButtonTemplate")
    assert.equals("GameFontNormal", b:GetNormalFontObject())
    assert.equals("GameFontDisable", b:GetDisabledFontObject())
    b:Disable()
    assert.equals("GameFontDisable", b.Text:GetFontObject())
    b:Enable()
    assert.equals("GameFontNormal", b.Text:GetFontObject())
    b:SetEnabled(false)
    assert.equals("GameFontDisable", b.Text:GetFontObject())
    b:SetEnabled(true)
    assert.equals("GameFontNormal", b.Text:GetFontObject())
  end)

  it("OB-fake-movable IsMovable follows SetMovable (false by default)", function()
    local f = env.CreateFrame("Frame", nil, env.UIParent)
    assert.is_false(f:IsMovable())
    f:SetMovable(true)
    assert.is_true(f:IsMovable())
  end)

  it("OB-fake-frames the settings panel is HIGH; TargetFrame a hidden 232 x 100 Button, LOW, level 500; ChatFrame1 a shown 430 x 120 frame at BOTTOMLEFT 32, 95, SELECTED_CHAT_FRAME", function()
    assert.equals("HIGH", fake.settings.panel:GetFrameStrata())
    local t = env.TargetFrame
    assert.equals("Button", t:GetObjectType())
    assert.is_false(t:IsShown())
    assert.same({ 232, 100 }, { t:GetSize() })
    assert.equals("LOW", t:GetFrameStrata())
    assert.equals(500, t:GetFrameLevel())
    local c = env.ChatFrame1
    assert.is_true(c:IsShown())
    assert.same({ 430, 120 }, { c:GetSize() })
    assert.same({ "BOTTOMLEFT", env.UIParent, "BOTTOMLEFT", 32, 95 }, { c:GetPoint(1) })
    assert.equals(c, env.SELECTED_CHAT_FRAME)
  end)

  it("OB-fake-strata ui.STRATA is UI.xsd's FRAMESTRATA order", function()
    assert.same({ "BACKGROUND", "LOW", "MEDIUM", "HIGH", "DIALOG", "FULLSCREEN", "FULLSCREEN_DIALOG", "TOOLTIP" }, ui.STRATA)
  end)
end)

-- TASK-040: the DropdownButton intrinsic, WowStyle1DropdownTemplate and radio menus, as
-- Blizzard_Menu builds them (Gethe forever = live, byte-identical: DropdownButton.xml:3-16,
-- DropdownButton.lua, Mainline/MenuTemplates.xml:3-39, MenuTemplates.lua, Menu.lua, MenuUtil.lua).
describe("dropdown fakes (TASK-040)", function()
  local design = require("spec.helpers.design")
  local env, fake
  before_each(function() _, env, fake = ui.load({ strict_safe = false, files = {} }) end)
  local function bytes(c) return { math.floor(c[1] * 255 + 0.5), math.floor(c[2] * 255 + 0.5), math.floor(c[3] * 255 + 0.5) } end
  local function grey() return { design.bytes(design.color("disabled-grey")) } end
  local function dropdown()
    return env.CreateFrame("DropdownButton", nil, env.UIParent, "WowStyle1DropdownTemplate")
  end
  -- A root with two radios, the second disabled; chosen is the selected radio's data.
  local function radios(d, chosen)
    local root = d:CreateDefaultRootMenuDescription()
    local picked = {}
    local function isSelected(data) return data == chosen[1] end
    local function onPick(...) picked[#picked + 1] = pack(...) end
    local a = root:CreateRadio("Alpha", isSelected, onPick, 1)
    local b = root:CreateRadio("Beta", isSelected, onPick, 2)
    b:SetEnabled(false)
    return root, a, b, picked
  end

  it("DD-fake-template WowStyle1DropdownTemplate: a DropdownButton 120 x 25; Background, Arrow and Text (GameFontHighlight, one line) where the XML puts them", function()
    local d = dropdown()
    assert.equals("DropdownButton", d:GetObjectType())
    assert.equals("DropdownButton", d.intrinsic)
    assert.same({ 120, 25 }, { d:GetSize() })
    assert.equals("BACKGROUND", (d.Background:GetDrawLayer()))
    assert.same({ "TOPLEFT", d, "TOPLEFT", -8, 7 }, { d.Background:GetPoint(1) })
    assert.same({ "BOTTOMRIGHT", d, "BOTTOMRIGHT", 8, -9 }, { d.Background:GetPoint(2) })
    assert.equals("OVERLAY", (d.Arrow:GetDrawLayer()))
    assert.same({ "RIGHT", d, "RIGHT", 1, -3 }, { d.Arrow:GetPoint(1) })
    assert.equals("GameFontHighlight", d.Text:GetFontObject())
    assert.is_false(d.Text:CanWordWrap())
    assert.same({ "TOPLEFT", d, "TOPLEFT", 8, -8 }, { d.Text:GetPoint(1) })
    assert.same({ "TOPRIGHT", d.Arrow, "LEFT", 0, 0 }, { d.Text:GetPoint(2) })
    assert.equals(10, d.Text:GetHeight())
    assert.has_error(function() env.CreateFrame("Frame", nil, env.UIParent, "WowStyle1DropdownTemplate") end)
  end)

  it("DD-fake-colour its text is white while enabled and Disabled Grey while not (WowStyle1DropdownMixin:OnButtonStateChanged)", function()
    local d = dropdown()
    assert.same({ 255, 255, 255 }, bytes({ d.Text:GetTextColor() }))
    d:SetEnabled(false)
    assert.same(grey(), bytes({ d.Text:GetTextColor() }))
    d:Enable()
    assert.same({ 255, 255, 255 }, bytes({ d.Text:GetTextColor() }))
    d:Disable()
    assert.same(grey(), bytes({ d.Text:GetTextColor() }))
  end)

  it("DD-fake-default with no selection the face is the default text; RegisterMenu shows the selected radio's text", function()
    local d = dropdown()
    d:SetDefaultText("Pick one")
    assert.equals("Pick one", d.Text:GetText())
    local chosen = {}
    local root = radios(d, chosen)
    d:RegisterMenu(root)
    assert.equals("Pick one", d.Text:GetText())
    assert.is_true(rawequal(root, d:GetMenuDescription()))
    assert.equals(120, root:GetMinimumWidth())
    chosen[1] = 1
    d:RegisterMenu(radios(d, chosen))
    assert.equals("Alpha", d.Text:GetText())
    assert.equals("Alpha", d:GetText())
  end)

  it("DD-fake-open openDropdown opens the registered menu; nil while disabled or without a menu, nothing generated without a generator", function()
    local d = dropdown()
    assert.is_nil(fake.openDropdown(d))
    local root = radios(d, {})
    d:RegisterMenu(root)
    d:Disable()
    assert.is_nil(fake.openDropdown(d))
    assert.is_false(d:IsMenuOpen())
    d:Enable()
    assert.is_true(rawequal(root, fake.openDropdown(d)))
    assert.is_true(d:IsMenuOpen())
    assert.is_nil(fake.openDropdown(d)) -- a second press closes it (SetMenuOpen(not IsMenuOpen()))
    assert.is_false(d:IsMenuOpen())
  end)

  it("DD-fake-disabled a disabled radio draws in Disabled Grey, shows its SetTooltip on GameTooltip at ANCHOR_RIGHT, and takes no pick", function()
    local d = dropdown()
    local root, _, b, picked = radios(d, {})
    b:SetTooltip(function(tooltip) tooltip:SetText("Why not", 1, 1, 1, 1, true) end)
    d:RegisterMenu(root)
    fake.openDropdown(d)
    local frame = fake.renderMenu(b)
    assert.equals("Beta", frame.fontString:GetText())
    assert.same(grey(), bytes({ frame.fontString:GetTextColor() }))
    fake.hoverMenu(b, frame)
    assert.is_true(rawequal(frame, fake.tooltip.owner))
    assert.equals("ANCHOR_RIGHT", fake.tooltip.anchor)
    assert.equals("Why not", fake.tooltip.lines[1][1])
    assert.is_false(fake.clickMenu(b))
    assert.same({}, picked)
    assert.is_false(b:CanSelect())
  end)

  it("DD-fake-pick picking a radio calls its responder (data, input, menu), closes the menu (no default response), then the response callbacks update the face", function()
    local d = dropdown()
    local chosen = {}
    local root, a, _, picked = radios(d, chosen)
    d:SetDefaultText("None")
    d:RegisterMenu(root)
    fake.openDropdown(d)
    local order = {}
    root:AddMenuResponseCallback(function(menu, e) order[#order + 1] = { menu, e } end)
    a:SetResponder(function(data, input, menu)
      picked[#picked + 1] = pack(data, input, menu)
      chosen[1] = data
    end)
    assert.is_true(fake.clickMenu(a))
    assert.same({ n = 3, 1, { context = 2, buttonName = "LeftButton" }, root }, picked[1])
    assert.is_true(root.closed)
    assert.is_false(d:IsMenuOpen())
    assert.equals("Alpha", d.Text:GetText())
    assert.is_true(rawequal(a, order[1][2]))
  end)

  it("DD-fake-radio CreateRadio returns the inserted radio: a button, IsRadio, IsSelected asks isSelected(data), no selection ignored", function()
    local d = dropdown()
    local root = d:CreateDefaultRootMenuDescription()
    local asked
    local r = root:CreateRadio("Gamma", function(data) asked = data return true end, function() end, 7)
    assert.is_true(rawequal(r, root.elements[1]))
    assert.same({ "button", "Gamma", 7 }, { r.kind, r.text, r:GetData() })
    assert.is_true(r:IsRadio())
    assert.is_true(r:IsSelected())
    assert.equals(7, asked)
    assert.is_false(r:IsSelectionIgnored())
    assert.is_true(r:CanSelect())
  end)

  it("DD-fake-strict CreateRadio, SetTooltip and the generator refuse an unwrapped function under strict_safe", function()
    _, env, fake = ui.load({ files = {} })
    local d = env.CreateFrame("DropdownButton", nil, env.UIParent, "WowStyle1DropdownTemplate")
    local root = d:CreateDefaultRootMenuDescription()
    assert.has_error(function() root:CreateRadio("x", function() end, function() end, 1) end)
    assert.has_error(function() d:SetupMenu(function() end) end)
  end)
end)
