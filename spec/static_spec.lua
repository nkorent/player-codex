-- Static rules over the shipped addon (NFR-003/005/007/011, No Shipped Font).
-- See spec/helpers/static_rules.lua for the rules.
local rules = require("spec.helpers.static_rules")
local shell = require("spec.helpers.shell")

local FIXTURES = "spec/fixtures/static"

local function listBad()
  local code, out = shell.run("ls " .. FIXTURES .. "/bad/*.lua")
  assert.equals(0, code)
  local files = {}
  for line in out:gmatch("[^\n]+") do files[#files + 1] = line end
  return files
end

-- The lines a fixture marks with a trailing `-- flagged` comment.
local function markedLines(path)
  local set, n = {}, 0
  for line in io.lines(path) do
    n = n + 1
    if line:match("%-%- flagged%s*$") then set[n] = true end
  end
  return set
end

local function flaggedLines(violations)
  local set = {}
  for _, v in ipairs(violations) do set[v.line] = true end
  return set
end

describe("static rules", function()
  describe("bad fixtures", function()
    local bad = listBad()

    it("cover every rule", function()
      local covered = {}
      for _, path in ipairs(bad) do covered[path:match("([%a]+)%.lua$")] = true end
      for name in pairs(rules.RULES) do
        assert.is_true(covered[name] == true, "no bad fixture for rule " .. name)
      end
    end)

    for _, path in ipairs(bad) do
      local rule = path:match("([%a]+)%.lua$")
      it(path .. " is flagged under rule " .. rule .. " on exactly its marked lines", function()
        local violations = rules.checkFile(path)
        assert.is_true(#violations > 0)
        for _, v in ipairs(violations) do
          assert.equals(rule, v.rule, rules.format({ v }))
        end
        assert.same(markedLines(path), flaggedLines(violations))
      end)
    end
  end)

  it("pass the look-alikes in good.lua", function()
    local violations = rules.checkFile(FIXTURES .. "/good.lua")
    assert.equals("", rules.format(violations))
  end)

  it("pass the real addon tree, having visited its TOC", function()
    local violations, visited = rules.scan("PlayerCodex")
    assert.equals("", rules.format(violations))
    local seen = {}
    for _, f in ipairs(visited) do seen[f] = true end
    assert.is_true(seen["PlayerCodex/PlayerCodex_Mainline.toc"])
  end)

  describe("scan of a tree", function()
    local root
    before_each(function() root = shell.tmpdir() end)
    after_each(function() shell.rm(root) end)

    local function rulesIn(violations)
      local set = {}
      for _, v in ipairs(violations) do set[v.rule .. ":" .. v.file:match("[^/]+$")] = true end
      return set
    end

    it("checks .toc and .xml files for libraries and .xml for secure templates", function()
      shell.write(root .. "/A_Mainline.toc", "## Title: A\nLibs\\LibStub\\LibStub.lua\n")
      shell.write(root .. "/UI/A.xml", '<Ui><Button inherits="SecureActionButtonTemplate"/>'
        .. '<Script file="Libs\\AceDB\\AceDB.lua"/></Ui>\n')
      local found = rulesIn((rules.scan(root)))
      assert.is_true(found["lib:A_Mainline.toc"])
      assert.is_true(found["lib:A.xml"])
      assert.is_true(found["secure:A.xml"])
    end)

    it("flags font files anywhere in the tree", function()
      shell.write(root .. "/Media/Codex.ttf", "")
      shell.write(root .. "/Media/Other.OTF", "")
      local found = rulesIn((rules.scan(root)))
      assert.is_true(found["font:Codex.ttf"])
      assert.is_true(found["font:Other.OTF"])
    end)

    it("reports the file and line of a Lua violation", function()
      shell.write(root .. "/Core/A.lua", "local x = 1\n\nGameTooltip = nil\n")
      local violations = rules.scan(root)
      assert.equals(1, #violations)
      assert.equals(root .. "/Core/A.lua", violations[1].file)
      assert.equals(3, violations[1].line)
      assert.equals("global", violations[1].rule)
    end)
  end)
end)

describe("global reads", function()
  it("lists every global a file reads, nested functions included, once each, sorted", function()
    assert.same({ "Deeper", "LateRead", "Nested", "TopLevel", "print" },
      rules.globalReads(FIXTURES .. "/reads.lua"))
  end)

  it("raises for a file that does not compile", function()
    local root = shell.tmpdir()
    local path = root .. "/broken.lua"
    shell.write(path, "local x = = 1\n")
    local ok, err = pcall(rules.globalReads, path)
    shell.rm(root)
    assert.is_false(ok)
    assert.matches("bcreads failed on .*broken%.lua", err)
  end)
end)

describe("vet order", function()
  local VET = FIXTURES .. "/vet.lua"

  local function lineHaving(path, text)
    local n = 0
    for line in io.lines(path) do
      n = n + 1
      if line:find(text, 1, true) then return n end
    end
    error("no line has " .. text)
  end

  -- { function, variable, vetter, from, the text of the flagged line (nil: passes) }
  local CASES = {
    { "vettedFirst", "s", "canRead" },
    { "typedFirst", "s", "canRead", nil, "return type(s) == \"string\" and canRead(s)" },
    { "comparedFirst", "s", "canRead", nil, "return s ~= \"\" and canRead(s)" },
    { "neverVetted", "s", "canRead", nil, "return s == \"x\"" },
    { "neverUsed", "s", "canRead", nil, "local function neverUsed" },
    { "liveAfterTheCall", "r", "Guard.CanRead", "pcall(GetRealm)" },
    { "comparedBeforeTheVet", "r", "Guard.CanRead", "pcall(GetRealm)", "if ok and r ~= \"\" and Guard.CanRead(r)" },
    { "twoValues", "name", "readable" },
    { "twoValues", "second", "canRead" },
    { "secondComparedFirst", "name", "readable" },
    { "secondComparedFirst", "second", "canRead", nil, "second == nil or not canRead(second)" },
    { "fieldAndLookalikes", "s", "canRead" },
    { "vetterWithAPrefix", "s", "canRead", nil, "return mycanRead(s)" },
    { "vetterNeedsTheWholeValue", "s", "canRead", nil, "return canRead(s.name)" },
  }

  for _, case in ipairs(CASES) do
    local fn, var, vetter, from, flagged = case[1], case[2], case[3], case[4], case[5]
    it(("%s %s of %s: %s"):format(vetter, var, fn, flagged and "flags the use before the vetting" or "passes"),
      function()
        local violations = rules.vetOrder(VET, { fn = fn, var = var, vetter = vetter, from = from })
        if flagged then
          assert.equals(1, #violations)
          assert.equals("vet", violations[1].rule)
          assert.equals(lineHaving(VET, flagged), violations[1].line)
        else
          assert.equals("", rules.format(violations))
        end
      end)
  end

  it("explains what it found", function()
    local v = rules.vetOrder(VET, { fn = "comparedFirst", var = "s", vetter = "canRead" })[1]
    assert.matches("s is used before it reaches canRead%(s%)", v.what)
    v = rules.vetOrder(VET, { fn = "neverUsed", var = "s", vetter = "canRead" })[1]
    assert.matches("neverUsed never reaches canRead%(s%)", v.what)
  end)

  it("raises for a function or a starting point that is not there", function()
    assert.matches("no `function missing%(` in", select(2, pcall(rules.vetOrder, VET,
      { fn = "missing", var = "s", vetter = "canRead" })))
    assert.matches("`nowhere` is not in vettedFirst", select(2, pcall(rules.vetOrder, VET,
      { fn = "vettedFirst", var = "s", vetter = "canRead", from = "nowhere" })))
  end)

  it("does not look beyond the function: a mention after its end is not its", function()
    local v = rules.vetOrder(VET, { fn = "neverUsed", var = "s", vetter = "canRead" })
    assert.equals(1, #v)
    assert.matches("never reaches", v[1].what)
  end)

  describe("lock first", function()
    local LOCK = FIXTURES .. "/lock.lua"
    local GATE = "if paused() then return a end"
    local ANON = "return Thing.Decorate(name, (select(2, ...)))"

    -- { spec, the text of the flagged line (nil: passes) }
    local CASES = {
      { { fn = "gateFirst", first = GATE } },
      { { fn = "typedBeforeTheGate", first = GATE }, "if type(a) ~= \"string\" then return a end" },
      { { fn = "comparedBeforeTheGate", first = GATE }, "local _ = a == nil or b == nil" },
      { { fn = "gateAlsoTestsTheValue", first = GATE }, "if paused() or a == nil then return a end" },
      { { fn = "gateAfterAComment", first = GATE } },
      { { fn = "gateOverSeveralLines", first = GATE } },
      { { fn = "emptyBody", first = GATE }, "local function emptyBody" },
      { { opens = "local anonymousOnlyDelegates = Guard.Safe(function(", first = ANON, only = true } },
      { { opens = "local anonymousReadsFirst = Guard.Safe(function(", first = ANON, only = true },
        "if not name then return name end" },
      { { opens = "local anonymousReadsAfter = Guard.Safe(function(", first = ANON, only = true },
        "return Thing.Decorate(name, (select(2, ...))) or type(name)" },
      { { opens = "local anonymousReadsAfter = Guard.Safe(function(", first = ANON } },
    }

    for _, case in ipairs(CASES) do
      local spec, flagged = case[1], case[2]
      local name = spec.fn or spec.opens:match("local (%w+)")
      it(("%s%s: %s"):format(name, spec.only and " (only)" or "",
        flagged and "flags what runs before the gate" or "passes"), function()
        local violations = rules.lockFirst(LOCK, spec)
        if flagged then
          assert.equals(1, #violations)
          assert.equals("lock", violations[1].rule)
          assert.equals(lineHaving(LOCK, flagged), violations[1].line)
          assert.is_truthy(violations[1].text:find(flagged, 1, true))
        else
          assert.equals("", rules.format(violations))
        end
      end)
    end

    it("explains what it found", function()
      local v = rules.lockFirst(LOCK, { fn = "typedBeforeTheGate", first = GATE })[1]
      assert.matches("typedBeforeTheGate does not start with `if paused%(%) then return a end`", v.what)
    end)

    it("raises for a function that is not there", function()
      assert.matches("no `function missing%(` in", select(2, pcall(rules.lockFirst, LOCK,
        { fn = "missing", first = GATE })))
      assert.matches("no `nowhere` in", select(2, pcall(rules.lockFirst, LOCK,
        { opens = "nowhere", first = GATE })))
    end)
  end)

  -- The addon's own functions that vet a value from the game (DR-010): each hands the
  -- value to its vetting call before it compares, indexes, keys or types it.
  local ADDON = {
    { "PlayerCodex/Core/Client.lua", "Client.UsesSurnames", "on", "Guard.CanRead", "pcall(RegionalUniqueNamesEnabled)" },
    { "PlayerCodex/Core/Client.lua", "Client.PlayerRealm", "r", "Guard.CanRead", "pcall(GetNormalizedRealmName)" },
    { "PlayerCodex/Core/Names.lua", "readable", "s", "canRead" },
    { "PlayerCodex/Core/Names.lua", "realmParts", "own", "canRead", "playerRealm()" },
    { "PlayerCodex/Core/Names.lua", "joined", "name", "readable" },
    { "PlayerCodex/Core/Names.lua", "joined", "second", "canRead" },
    { "PlayerCodex/Core/Names.lua", "Names.Key", "s", "readable" },
    { "PlayerCodex/Core/Names.lua", "Names.FromLink", "linkData", "readable" },
    { "PlayerCodex/Core/Format.lua", "known", "v", "canRead" },
    { "PlayerCodex/Core/Format.lua", "Format.Details", "level", "canRead", "local level = note.level" },
    { "PlayerCodex/Core/Format.lua", "Format.ClassColor", "classFile", "canRead" },
    { "PlayerCodex/Core/Store.lua", "noteOf", "key", "canRead" },
    { "PlayerCodex/Core/Store.lua", "Store.Save", "key", "canRead" },
    { "PlayerCodex/Core/Store.lua", "Store.Save", "source", "canRead", "local source = fields.source" },
    { "PlayerCodex/Core/Store.lua", "Store.Save", "v", "canRead", "local v = fields[field]" },
    -- TASK-010: ChatDecor. The from text is the lock gate (SAFE-009): returning the value
    -- untouched there is not a use.
    { "PlayerCodex/Integrations/ChatDecor.lua", "ChatDecor.Decorate", "text", "Guard.CanRead" },
    { "PlayerCodex/Integrations/ChatDecor.lua", "ChatDecor.DecorateSender", "sender", "Guard.CanRead", "if paused() then return nameText end" },
    { "PlayerCodex/Integrations/ChatDecor.lua", "ChatDecor.DecorateSender", "nameText", "Guard.CanRead", "if paused() then return nameText end" },
    { "PlayerCodex/Integrations/ChatDecor.lua", "ChatDecor.RewriteSystem", "msg", "Guard.CanRead", "if paused() then return msg end" },
    { "PlayerCodex/Integrations/ChatHover.lua", "ChatHover.Show", "linkData", "Guard.CanRead" },
    { "PlayerCodex/Integrations/ChatHover.lua", "ChatHover.Show", "owner", "Guard.CanRead" },
    { "PlayerCodex/UI/NoteWindow.lua", "NoteWindow.Open", "key", "Guard.CanRead" },
    { "PlayerCodex/UI/NoteWindow.lua", "readableText", "v", "Guard.CanRead" },
    { "PlayerCodex/UI/NoteWindow.lua", "detail", "v", "Guard.CanRead", "local v = context[k]" },
    { "PlayerCodex/UI/Dialogs.lua", "shownName", "name", "Guard.CanRead" },
    -- TASK-015: every key and value read from Character Notes' SavedVariables.
    { "PlayerCodex/Core/Import.lua", "tableOf", "v", "Guard.CanRead" },
    { "PlayerCodex/Core/Import.lua", "short", "s", "Guard.CanRead" },
    { "PlayerCodex/Core/Import.lua", "textOf", "note", "Guard.CanRead" },
    { "PlayerCodex/Core/Import.lua", "statusOf", "rating", "Guard.CanRead" },
    { "PlayerCodex/Core/Import.lua", "collect", "k", "Guard.CanRead", "for k in next, t do" },
    -- TASK-012: the unit tooltip vets each value the game hands it.
    { "PlayerCodex/Integrations/Tooltip.lua", "onUnitTooltip", "unit", "Guard.CanRead", "local _, unit = tooltip:GetUnit()" },
    { "PlayerCodex/Integrations/Tooltip.lua", "onUnitTooltip", "isPlayer", "Guard.CanRead", "local isPlayer = UnitIsPlayer(unit)" },
    { "PlayerCodex/Integrations/Tooltip.lua", "onUnitTooltip", "name", "Guard.CanRead", "local name, second = UnitName(unit)" },
    { "PlayerCodex/Integrations/Tooltip.lua", "onUnitTooltip", "second", "Guard.CanRead", "local name, second = UnitName(unit)" },
    { "PlayerCodex/Integrations/Slash.lua", "handle", "msg", "Guard.CanRead" },
    -- TASK-008: the menu entry vets each value the game hands it before any use.
    { "PlayerCodex/Integrations/Menu.lua", "isMe", "name", "Guard.CanRead", 'UnitName("player")' },
    { "PlayerCodex/Integrations/Menu.lua", "isMe", "second", "Guard.CanRead", 'UnitName("player")' },
    { "PlayerCodex/Integrations/Menu.lua", "MenuEntry.Resolve", "contextData", "Guard.CanRead" },
    { "PlayerCodex/Integrations/Menu.lua", "MenuEntry.Resolve", "unit", "Guard.CanRead", "local unit = contextData.unit" },
    { "PlayerCodex/Integrations/Menu.lua", "MenuEntry.Resolve", "isPlayer", "Guard.CanRead", "local isPlayer = UnitIsPlayer(unit)" },
    { "PlayerCodex/Integrations/Menu.lua", "MenuEntry.Resolve", "me", "Guard.CanRead", 'local me = UnitIsUnit(unit, "player")' },
    { "PlayerCodex/Integrations/Menu.lua", "MenuEntry.Resolve", "name", "Guard.CanRead", "name, second = UnitName(unit)" },
    { "PlayerCodex/Integrations/Menu.lua", "MenuEntry.Resolve", "second", "Guard.CanRead", "name, second = UnitName(unit)" },
    { "PlayerCodex/Integrations/Menu.lua", "MenuEntry.Resolve", "name", "Guard.CanRead", "name, second = contextData.name, secondPart(contextData)" },
    { "PlayerCodex/Integrations/Menu.lua", "MenuEntry.Resolve", "second", "Guard.CanRead", "name, second = contextData.name, secondPart(contextData)" },
    { "PlayerCodex/Integrations/Menu.lua", "secondPart", "v", "Guard.CanRead", "local v = contextData[field]" },
    { "PlayerCodex/Integrations/Menu.lua", "details", "name", "Guard.CanRead", "UnitName(unit)" },
    { "PlayerCodex/Integrations/Menu.lua", "details", "second", "Guard.CanRead", "UnitName(unit)" },
    { "PlayerCodex/Integrations/Menu.lua", "details", "classFile", "Guard.CanRead", "pcall(UnitClass, unit)" },
    { "PlayerCodex/Integrations/Menu.lua", "details", "race", "Guard.CanRead", "pcall(UnitRace, unit)" },
    { "PlayerCodex/Integrations/Menu.lua", "details", "level", "Guard.CanRead", "pcall(UnitLevel, unit)" },
    { "PlayerCodex/Integrations/Menu.lua", "details", "guild", "Guard.CanRead", "pcall(GetGuildInfo, unit)" },
    -- TASK-016: ChatDecor.SenderIcon, the Prat adapter and Compat's ADDON_LOADED payload.
    { "PlayerCodex/Integrations/ChatDecor.lua", "ChatDecor.SenderIcon", "sender", "Guard.CanRead", "if paused() then return nil end" },
    { "PlayerCodex/Integrations/Compat/Prat.lua", "decorate", "name", "Guard.CanRead", "local name, link = m.PLAYER, m.PLAYERLINK" },
    { "PlayerCodex/Integrations/Compat/Prat.lua", "decorate", "link", "Guard.CanRead", "local name, link = m.PLAYER, m.PLAYERLINK" },
    -- TASK-013: the one client value the list window reads is its own search box's text.
    { "PlayerCodex/UI/ListWindow.lua", "needle", "text", "Guard.CanRead", "local text = search:GetText()" },
    -- TASK-026: the settings panel's word boxes read their own text the same way.
    { "PlayerCodex/UI/SettingsPanel.lua", "boxText", "text", "Guard.CanRead", "local text = box:GetText()" },
    -- TASK-030: the effective scale (a secret aspect: SimpleRegionAPIDocumentation.lua:38-50)
    -- and the size PixelUtil returns from it.
    { "PlayerCodex/UI/Hairline.lua", "positive", "v", "Guard.CanRead" },
    { "PlayerCodex/UI/Hairline.lua", "Hairline.Size", "scale", "positive", "local scale = region:GetEffectiveScale()" },
    { "PlayerCodex/UI/Hairline.lua", "Hairline.Size", "size", "positive", "local ok, size = pcall(nearest, 0, scale, 1)" },
    { "PlayerCodex/Integrations/Compat/Compat.lua", "onAddonLoaded", "addon", "Guard.CanRead" },
    { "PlayerCodex/Integrations/Compat/Compat.lua", "loaded", "on", "Guard.CanRead", "pcall(api.IsAddOnLoaded, addon)" },
  }
  for _, c in ipairs(ADDON) do
    it(("%s vets %s with %s before any other use"):format(c[2], c[3], c[4]), function()
      local violations = rules.vetOrder(c[1], { fn = c[2], var = c[3], vetter = c[4], from = c[5] })
      assert.equals("", rules.format(violations))
    end)
  end

  -- SAFE-009: each ChatDecor entry point evaluates the lock check before anything else, so
  -- no read of a game value (type, == nil, a truth test, a table key) can come first while
  -- chat is restricted. The two closures only hand their arguments to an entry point.
  local CHATDECOR = "PlayerCodex/Integrations/ChatDecor.lua"
  local LOCK_FIRST = {
    { { fn = "paused", first = "return Guard.IsChatLocked()" } },
    { { fn = "ChatDecor.DecorateSender", first = "if paused() then return nameText end" } },
    { { fn = "ChatDecor.RewriteSystem", first = "if paused() then return msg end" } },
    { { opens = "local senderFilter = Guard.Safe(function(", only = true,
        first = "return ChatDecor.DecorateSender(decoratedName, (select(2, ...)))" } },
    { { opens = "local systemFilter = Guard.Safe(function(", only = true,
        first = "return false, ChatDecor.RewriteSystem(msg), ..." } },
    -- TASK-016: the icon the ElvUI adapter hands on.
    { { fn = "ChatDecor.SenderIcon", first = "if paused() then return nil end" } },
  }
  for _, c in ipairs(LOCK_FIRST) do
    local spec = c[1]
    it(("%s evaluates the lock check before any argument is touched (SAFE-009)"):format(
      spec.fn or spec.opens:match("local (%w+)")), function()
      assert.equals("", rules.format(rules.lockFirst(CHATDECOR, spec)))
    end)
  end

  -- The same for ChatHover (TASK-011): Show starts with the lock check, and the three
  -- handlers the game calls (the EventRegistry enter and leave callbacks, a registered
  -- source's two script handlers) only hand their arguments to Show or Hide, which are
  -- the first thing they run. Hide reads no game value, so it has no row.
  local CHATHOVER = "PlayerCodex/Integrations/ChatHover.lua"
  local HOVER_LOCK_FIRST = {
    { { fn = "ChatHover.Show", first = "if Guard.IsChatLocked() then return end" } },
    { { opens = "local enterEvent = Guard.Safe(function(", only = true,
        first = "ChatHover.Show(chatFrame, link) return owner, chatFrame, link, ..." } },
    { { opens = "local enterScript = Guard.Safe(function(", only = true,
        first = "ChatHover.Show(frame, link) return frame, link, ..." } },
    { { opens = "local leave = Guard.Safe(function(", only = true,
        first = "ChatHover.Hide() return ..." } },
  }
  for _, c in ipairs(HOVER_LOCK_FIRST) do
    local spec = c[1]
    it(("%s evaluates the lock check before any argument is touched (SAFE-009)"):format(
      spec.fn or spec.opens:match("local (%w+)")), function()
      assert.equals("", rules.format(rules.lockFirst(CHATHOVER, spec)))
    end)
  end

  -- The same for the unit tooltip (TASK-012): its post-call starts with the lock check,
  -- and the one Guard.Safe wrapper the game calls wraps that function itself, so no
  -- closure can read an argument ahead of it.
  local TOOLTIP = "PlayerCodex/Integrations/Tooltip.lua"
  it("onUnitTooltip evaluates the lock check before any argument is touched (SAFE-009)", function()
    assert.equals("", rules.format(rules.lockFirst(TOOLTIP,
      { fn = "onUnitTooltip", first = "if Guard.IsChatLocked() then return end" })))
  end)

  it("the unit tooltip's only Guard.Safe wrapper is onUnitTooltip itself (SAFE-009)", function()
    local f = assert(io.open(TOOLTIP, "rb"))
    local code = rules.lex(f:read("*a"))
    f:close()
    local wrappers = {}
    for call in code:gmatch("Guard%.Safe%s*(%b())") do wrappers[#wrappers + 1] = (call:gsub("%s+", "")) end
    assert.same({ "(onUnitTooltip)" }, wrappers)
  end)
  -- TASK-017: the Chattynator adapter. Its enter hook starts with the lock check; the
  -- activation handlers take no argument from the game, and each body is pinned whole so
  -- none can start reading one. Leave is ChatHover's own handler (rows above).
  local CHATTYNATOR = "PlayerCodex/Integrations/Compat/Chattynator.lua"
  local COMPAT_LOCK_FIRST = {
    { { opens = "local enter = Guard.Safe(function(",
        first = "if Guard.IsChatLocked() then return frame, link, text, region, ... end" } },
    { { opens = "local onAddOnLoaded = Guard.Safe(function(", only = true, first = "C_Timer.After(0, later)" } },
    { { opens = "local later = Guard.Safe(function(", only = true,
        first = "if activate() then listener:UnregisterEvent(\"ADDON_LOADED\") end" } },
    { { opens = "ns.Init.Register(\"CompatChattynator\", function(", first = "if activate() then return end" } },
  }
  for _, c in ipairs(COMPAT_LOCK_FIRST) do
    local spec = c[1]
    it(("Chattynator adapter: %s starts with %s (SAFE-009)"):format(spec.opens, spec.first), function()
      assert.equals("", rules.format(rules.lockFirst(CHATTYNATOR, spec)))
    end)
  end
  local COMPAT_VET = {
    { "loaded", "on", "Guard.CanRead", "pcall(api.IsAddOnLoaded, \"Chattynator\")" },
    { "hyperlinkFrame", "frame", "Guard.CanRead", "pcall(get)" },
    { "ownerOf", "region", "Guard.CanRead" },
    { "ownerOf", "parent", "Guard.CanRead", "region:GetParent()" },
  }
  for _, v in ipairs(COMPAT_VET) do
    it(("Chattynator adapter: %s vets %s before any other use"):format(v[1], v[2]), function()
      assert.equals("", rules.format(rules.vetOrder(CHATTYNATOR, { fn = v[1], var = v[2], vetter = v[3], from = v[4] })))
    end)
  end

  -- TASK-016: the ElvUI and Prat adapters. Prat's decorate starts with the lock check
  -- (ChatDecor.SenderIcon has its row above); the ElvUI icon function and the Prat
  -- callback only hand their arguments on.
  local ADAPTER_LOCK_FIRST = {
    { "PlayerCodex/Integrations/Compat/ElvUI.lua", { opens = "local icon = Guard.Safe(function(", only = true,
        first = "return ChatDecor.SenderIcon(guidOrSender)" } },
    { "PlayerCodex/Integrations/Compat/Prat.lua", { fn = "decorate", first = "if Guard.IsChatLocked() then return end" } },
    { "PlayerCodex/Integrations/Compat/Prat.lua", { opens = "local onPreAddMessage = Guard.Safe(function(", only = true,
        first = "decorate(m)" } },
  }
  for _, c in ipairs(ADAPTER_LOCK_FIRST) do
    local path, spec = c[1], c[2]
    it(("%s evaluates the lock check before any argument is touched (SAFE-009)"):format(
      spec.fn or spec.opens:match("local (%w+)")), function()
      assert.equals("", rules.format(rules.lockFirst(path, spec)))
    end)
  end
  -- The settings panel (TASK-014) reads no value the game passes: every handler it gives
  -- the client (OnShow, the OnClicks, the import click, the C_Timer flush, and from TASK-026
  -- the tooltips' OnEnter / OnLeave and the word boxes' text, focus, Enter, Escape and Tab
  -- handlers) and every other wrapper it builds is a function of no parameters, so no argument
  -- can be read before a lock check, or at all. The import click checks the lock first anyway: the
  -- provisional lock flips without a refresh, and the import source is held back while
  -- chat is restricted.
  local SETTINGS = "PlayerCodex/UI/SettingsPanel.lua"
  it("SettingsPanel's Guard.Safe wrappers all take no parameters (SAFE-009)", function()
    local f = assert(io.open(SETTINGS, "rb"))
    local code = rules.lex(f:read("*a"))
    f:close()
    local n = 0
    for params in code:gmatch("Guard%.Safe%(%s*function%s*%(([^)]*)%)") do
      n = n + 1
      assert.equals("", (params:gsub("%s", "")))
    end
    local _, calls = code:gsub("Guard%.Safe%(", "")
    assert.equals(calls, n) -- no wrapper of a named function slips past the pattern
    assert.equals(21, n) -- TASK-026: 11 at file load, 2 per explained control and 8 per word box, built once
  end)

  -- DR-010: a box's text is the one client value the panel reads, and boxText vets it; so no
  -- other site may read it raw (a secret string compared with == is never trapped).
  it("SettingsPanel reads a box's text only inside boxText (DR-010)", function()
    local f = assert(io.open(SETTINGS, "rb"))
    local code = rules.lex(f:read("*a"))
    f:close()
    local _, reads = code:gsub(":GetText%(%)", "")
    assert.equals(1, reads)
    local body = assert(code:match("local function boxText%(box%)(.-)\nend\n"))
    assert.is_truthy(body:find("box:GetText()", 1, true))
  end)

  it("startImport evaluates the lock check before anything else (SAFE-009)", function()
    assert.equals("", rules.format(rules.lockFirst(SETTINGS, {
      opens = "local startImport = Guard.Safe(function(",
      first = "if Guard.IsChatLocked() or not source then return end" })))
  end)

  -- The list window (TASK-013) runs while chat is restricted (SAFE-009 lists it): it reads the
  -- saved notes, Guard's state and its own widgets. Its two actions that reach outside it, the
  -- Options button (the settings panel is not on SAFE-009's list) and the import button (the
  -- import source is held back while restricted), check the lock first: the provisional lock
  -- flips without a pass, so the button's enabled state alone does not hold them back.
  local LIST = "PlayerCodex/UI/ListWindow.lua"
  for _, c in ipairs({
    { "openOptions", "if Guard.IsChatLocked() then return end" },
    { "startImport", "if Guard.IsChatLocked() or not source then return end" },
  }) do
    it(("ListWindow's %s evaluates the lock check before anything else (SAFE-009)"):format(c[1]), function()
      assert.equals("", rules.format(rules.lockFirst(LIST, { opens = "local " .. c[1] .. " = Guard.Safe(function(", first = c[2] })))
    end)
  end
  -- TASK-015: Import's entry points start with the lock check (SAFE-009: import is not on
  -- the restricted-state list), and its only Guard.Safe wrappers are State and Start.
  local IMPORT = "PlayerCodex/Core/Import.lua"
  local IMPORT_LOCK_FIRST = {
    { fn = "Import.Available", first = "if Guard.IsChatLocked() then return false end" },
    { fn = "state", first = "if Guard.IsChatLocked() then return false end" },
    { fn = "start", first = "if not Import.Available() then return end" },
    { fn = "Import.Apply", first = "if Guard.IsChatLocked() then return nil end" },
  }
  for _, spec in ipairs(IMPORT_LOCK_FIRST) do
    it(spec.fn .. " evaluates the lock check before anything else (SAFE-009)", function()
      assert.equals("", rules.format(rules.lockFirst(IMPORT, spec)))
    end)
  end

  it("Import's only Guard.Safe wrappers are State and Start themselves (SAFE-009)", function()
    local f = assert(io.open(IMPORT, "rb"))
    local code = rules.lex(f:read("*a"))
    f:close()
    local wrappers = {}
    for call in code:gmatch("Guard%.Safe%s*(%b())") do wrappers[#wrappers + 1] = (call:gsub("%s+", "")) end
    assert.same({ "(state,false)", "(start)" }, wrappers)
  end)
end)

-- TASK-027 (DR-014, SAFE-009, LFG-005): the Group Finder's entry points ask the lock first, each
-- of its vetting helpers hands the game's value to Guard.CanRead before any other use, and
-- hooksecurefunc passes only in the allowlisted form.
describe("Group Finder", function()
  local GF, FOREVER = "PlayerCodex/Integrations/GroupFinder/GroupFinder.lua", "PlayerCodex/Integrations/GroupFinder/Forever.lua"
  local GATE = "if GroupFinder.Paused() then return hideAll() end"

  it("GroupFinder.Paused asks the lock first and only then the setting", function()
    assert.equals("", rules.format(rules.lockFirst(GF, { fn = "GroupFinder.Paused", only = true,
      first = 'return Guard.IsChatLocked() or Store.Setting("lfgNotes") ~= true' })))
  end)

  -- the shared core asks the lock itself (TASK-028 reuses both)
  it("GroupFinder.Noted starts with the pause check (SAFE-009)", function()
    assert.equals("", rules.format(rules.lockFirst(GF, { fn = "GroupFinder.Noted", first = "if GroupFinder.Paused() then return {}, 0 end" })))
  end)
  it("GroupFinder.FitName starts with the pause check (SAFE-009)", function()
    assert.equals("", rules.format(rules.lockFirst(GF, { fn = "GroupFinder.FitName", first = "if GroupFinder.Paused() then return nil end" })))
  end)

  for _, hook in ipairs({ "rowHook", "tipHook", "hideHook" }) do
    it(hook .. " starts with the lock check (SAFE-009)", function()
      assert.equals("", rules.format(rules.lockFirst(FOREVER, { opens = "local " .. hook .. " = Guard.Safe(function(", first = GATE })))
    end)
  end
  it("placeHook starts with the lock check (SAFE-009)", function()
    assert.equals("", rules.format(rules.lockFirst(FOREVER, { opens = "placeHook = Guard.Safe(function(", first = GATE })))
  end)

  for _, c in ipairs({
    { GF, "vetted", "v", "Guard.CanRead" },
    { FOREVER, "number", "v", "Guard.CanRead" },
    { FOREVER, "frame", "v", "Guard.CanRead" },
    { FOREVER, "shown", "v", "Guard.CanRead", "local v = r:IsShown()" },
  }) do
    it(("%s vets %s with %s before any other use"):format(c[2], c[3], c[4]), function()
      assert.equals("", rules.format(rules.vetOrder(c[1], { fn = c[2], var = c[3], vetter = c[4], from = c[5] })))
    end)
  end

  describe("the hook rule", function()
    local root
    before_each(function() root = shell.tmpdir() end)
    after_each(function() shell.rm(root) end)
    local function hooks(rel, src)
      shell.write(root .. "/" .. rel, src)
      local out = {}
      for _, v in ipairs(rules.checkFile(root .. "/" .. rel)) do
        if v.rule == "hook" then out[#out + 1] = v.line end
      end
      return out
    end
    local DIR = "PlayerCodex/Integrations/GroupFinder/"

    it("passes Forever.lua and each allowlisted global, in either quote", function()
      local lines = {}
      for name in pairs(rules.HOOK_ALLOWED) do lines[#lines + 1] = ('hooksecurefunc("%s", f)'):format(name) end
      lines[#lines + 1] = "hooksecurefunc('LFGListSearchEntry_Update', f)"
      assert.same({}, hooks(DIR .. "A.lua", table.concat(lines, "\n") .. "\n"))
      local real = {}
      for _, v in ipairs(rules.checkFile(FOREVER)) do real[#real + 1] = v.rule end
      assert.same({}, real)
      local f = assert(io.open(FOREVER, "rb")); local src = f:read("*a"); f:close()
      assert.equals(2, select(2, rules.lex(src):gsub("hooksecurefunc%(", "")))
    end)

    it("fails any other hooksecurefunc there: another global, a table form, a computed name, an alias", function()
      assert.same({ 1, 2, 3, 4, 5 }, hooks(DIR .. "B.lua", table.concat({
        'hooksecurefunc("Foo", f)',
        'hooksecurefunc(GameTooltip, "SetUnit", f)',
        "hooksecurefunc(LFGBrowseSearchEntry_Update, f)",
        "local h = hooksecurefunc",
        'hooksecurefunc("LFGBrowseSearchEntry_Update", f) hooksecurefunc("Foo", g)',
      }, "\n") .. "\n"))
      assert.same({ 1 }, hooks(DIR .. "sub/C.lua", 'hooksecurefunc("LFGBrowseSearchEntry_Update", f)\n'))
      assert.same({ 1 }, hooks(DIR .. "D.xml", '<Script>hooksecurefunc("LFGBrowseSearchEntry_Update", f)</Script>\n'))
    end)

    it("allows exactly DR-014's five globals", function()
      local names = {}
      for name in pairs(rules.HOOK_ALLOWED) do names[#names + 1] = name end
      table.sort(names)
      assert.same({ "LFGBrowseSearchEntryTooltip_UpdateAndShow", "LFGBrowseSearchEntry_Update",
        "LFGListApplicationViewer_UpdateApplicantMember", "LFGListSearchEntry_Update", "LFGListUtil_SetSearchEntryTooltip" }, names)
    end)

    it("fails an allowlisted hook anywhere else", function()
      assert.same({ 1 }, hooks("PlayerCodex/Integrations/Tooltip.lua", 'hooksecurefunc("LFGBrowseSearchEntry_Update", f)\n'))
      assert.same({ 1 }, hooks("PlayerCodex/Integrations/GroupFinderX/A.lua", 'hooksecurefunc("LFGListSearchEntry_Update", f)\n'))
    end)
  end)
end)

describe("Group Finder on Retail", function()
  local RETAIL = "PlayerCodex/Integrations/GroupFinder/Retail.lua"
  local GATE = "if GroupFinder.Paused() then return hideAll() end"
  local HOOKS = { "LFGListSearchEntry_Update", "LFGListUtil_SetSearchEntryTooltip", "LFGListApplicationViewer_UpdateApplicantMember" }

  for _, hook in ipairs({ "rowHook", "tipHook", "applicantHook", "enterHook" }) do
    it(hook .. " starts with the lock check (SAFE-009)", function()
      assert.equals("", rules.format(rules.lockFirst(RETAIL, { opens = "local " .. hook .. " = Guard.Safe(function(", first = GATE })))
    end)
  end

  for _, c in ipairs({
    { "yes", "v" }, { "focused", "f", "for _, f in ipairs(foci) do" },
  }) do
    it(("%s vets %s with Guard.CanRead before any other use"):format(c[1], c[2]), function()
      assert.equals("", rules.format(rules.vetOrder(RETAIL, { fn = c[1], var = c[2], vetter = "Guard.CanRead", from = c[3] })))
    end)
  end

  it("Retail.lua breaks no rule and hooks exactly its three allowlisted globals", function()
    local real = {}
    for _, v in ipairs(rules.checkFile(RETAIL)) do real[#real + 1] = v.rule end
    assert.same({}, real)
    local f = assert(io.open(RETAIL, "rb")); local src = f:read("*a"); f:close()
    local code, targets = rules.lex(src), {}
    for t in code:gmatch('hooksecurefunc%("([%w_]+)",') do targets[#targets + 1] = t end
    assert.same(HOOKS, targets)
    assert.equals(3, select(2, code:gsub("hooksecurefunc%(", "")))
  end)

  it("the hook rule still fails any other global in Retail.lua", function()
    local root = shell.tmpdir()
    local f = assert(io.open(RETAIL, "rb")); local src = f:read("*a"); f:close()
    local path = root .. "/" .. RETAIL
    shell.write(path, src .. 'hooksecurefunc("LFGListApplicantMember_OnEnter", f)\n')
    local out, last = {}, select(2, src:gsub("\n", "")) + 1
    for _, v in ipairs(rules.checkFile(path)) do out[#out + 1] = { v.rule, v.line } end
    shell.rm(root)
    assert.same({ { "hook", last } }, out)
  end)
end)
