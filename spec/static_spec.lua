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
    assert.same({ "Deeper", "LateRead", "Nested", "TopLevel", "print", "rawget", 'rawget(_G, "SavedDB")' },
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
    -- TASK-015 (moved by TASK-040 to the Character Notes source): every key and value read from
    -- Character Notes' SavedVariables.
    { "PlayerCodex/Core/Importers/CharacterNotes.lua", "tableOf", "v", "Guard.CanRead" },
    { "PlayerCodex/Core/Importers/CharacterNotes.lua", "textOf", "note", "Guard.CanRead" },
    { "PlayerCodex/Core/Importers/CharacterNotes.lua", "statusOf", "rating", "Guard.CanRead" },
    { "PlayerCodex/Core/Importers/CharacterNotes.lua", "collect", "k", "Guard.CanRead", "for k in next, t do" },
    -- TASK-040: what any source hands the planner, and the client's answer on a loaded addon.
    { "PlayerCodex/Core/Import.lua", "part", "v", "Guard.CanRead" },
    { "PlayerCodex/Core/Import.lua", "entryOf", "status", 'Guard.CanRead', 'local status, comment = rawget(row, "status"), rawget(row, "comment")' },
    { "PlayerCodex/Core/Import.lua", "entryOf", "comment", 'Guard.CanRead', 'local status, comment = rawget(row, "status"), rawget(row, "comment")' },
    { "PlayerCodex/Core/Import.lua", "counted", "counts", "Guard.CanRead" },
    { "PlayerCodex/Core/Import.lua", "counted", "n", "Guard.CanRead", "local n = " },
    { "PlayerCodex/Core/Import.lua", "eachRow", "rows", "Guard.CanRead" },
    { "PlayerCodex/Core/Import.lua", "eachRow", "row", "Guard.CanRead", "local row = rawget(rows, i)" },
    { "PlayerCodex/Core/Import.lua", "loaded", "on", "Guard.CanRead", "local ok, on = pcall(" },
    -- TASK-041: every key and value read from iWillRemember's and Global Ignore List's data.
    { "PlayerCodex/Core/Importers/iWillRemember.lua", "tableOf", "v", "Guard.CanRead" },
    { "PlayerCodex/Core/Importers/iWillRemember.lua", "textOf", "note", "Guard.CanRead" },
    { "PlayerCodex/Core/Importers/iWillRemember.lua", "statusOf", "rating", "Guard.CanRead" },
    { "PlayerCodex/Core/Importers/iWillRemember.lua", "sortedKeys", "key", "Guard.CanRead", "for key, value in next, t do" },
    { "PlayerCodex/Core/Importers/iWillRemember.lua", "add", "database", "tableOf" },
    { "PlayerCodex/Core/Importers/iWillRemember.lua", "migrated", "to", "Guard.CanRead", "local to = migrations and rawget(migrations, key)" },
    { "PlayerCodex/Core/Importers/iWillRemember.lua", "storesOf", "assigned", "Guard.CanRead", "local assigned = rawget(s, \"legacyAssignedTo\")" },
    { "PlayerCodex/Core/Importers/iWillRemember.lua", "mine", "name", "Guard.CanRead", "for name, on in next, chars or {} do" },
    { "PlayerCodex/Core/Importers/iWillRemember.lua", "mine", "on", "Guard.CanRead", "for name, on in next, chars or {} do" },
    { "PlayerCodex/Core/Importers/iWillRemember.lua", "authorship", "author", "Guard.CanRead" },
    { "PlayerCodex/Core/Importers/GlobalIgnoreList.lua", "tableOf", "v", "Guard.CanRead" },
    { "PlayerCodex/Core/Importers/GlobalIgnoreList.lua", "stringOf", "v", "Guard.CanRead" },
    { "PlayerCodex/Core/Importers/GlobalIgnoreList.lua", "each", "v", "Guard.CanRead", "local v = rawget(list, i)" },
    { "PlayerCodex/Core/Importers/GlobalIgnoreList.lua", "noteRow", "v", "tableOf" },
    { "PlayerCodex/Core/Importers/GlobalIgnoreList.lua", "noteRow", "kos", "Guard.CanRead", "local kos = entry and rawget(entry, \"kos\")" },
    { "PlayerCodex/Core/Importers/GlobalIgnoreList.lua", "ignoredRow", "kind", "Guard.CanRead" },
    { "PlayerCodex/Core/Importers/GlobalIgnoreList.lua", "ignoredRow", "v", "stringOf" },
    { "PlayerCodex/Core/Importers/GlobalIgnoreList.lua", "ignoredRow", "note", "Guard.CanRead" },
    -- TASK-042: every key and value read from Blacklist Warden's and Personal Player Notes' SavedVariables.
    { "PlayerCodex/Core/Importers/BlacklistWarden.lua", "tableOf", "v", "Guard.CanRead" },
    { "PlayerCodex/Core/Importers/BlacklistWarden.lua", "textOf", "v", "Guard.CanRead" },
    { "PlayerCodex/Core/Importers/BlacklistWarden.lua", "keysOf", "k", "Guard.CanRead", "for k in next, t do" },
    { "PlayerCodex/Core/Importers/BlacklistWarden.lua", "rowOf", "name", "Guard.CanRead", 'local name = rawget(entry, "name")' },
    { "PlayerCodex/Core/Importers/PersonalPlayerNotes.lua", "tableOf", "v", "Guard.CanRead" },
    { "PlayerCodex/Core/Importers/PersonalPlayerNotes.lua", "textOf", "v", "Guard.CanRead" },
    { "PlayerCodex/Core/Importers/PersonalPlayerNotes.lua", "keysOf", "k", "Guard.CanRead", "for k in next, t do" },
    { "PlayerCodex/Core/Importers/PersonalPlayerNotes.lua", "labelOf", "label", "Guard.CanRead", 'local label = r and rawget(r, "reason")' },
    { "PlayerCodex/Core/Importers/PersonalPlayerNotes.lua", "rowOf", "name", "Guard.CanRead", 'local name = rawget(entry, "name")' },
    { "PlayerCodex/Core/Importers/PersonalPlayerNotes.lua", "rowOf", "reason", "Guard.CanRead", 'local reason = rawget(entry, "reason")' },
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
    assert.equals(39, n) -- 1.5.0: Report a bug…'s click; TASK-058: Guild sync's toggle, Stop ignoring, Undo, and the two callbacks of each ignored
    -- entry (memberEntry, changeEntry), made with each menu; TASK-053: the shared notes' toggle; TASK-051: the rate line's toggle; TASK-047: the minimap box's toggle; TASK-032: 12 at file load, 2 per explained control and 8 per word box, built once;
    -- TASK-038: the tour button's click and the canvas's combat OnEvent; TASK-040: askList at file load
    -- and the three per-entry menu callbacks, built once per source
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

  -- TASK-040: a pick in the source dropdown checks the lock first (the menu opens while locked so
  -- each reason stays readable; a pick then changes nothing).
  it("the dropdown's pick evaluates the lock check before anything else (SAFE-009)", function()
    assert.equals("", rules.format(rules.lockFirst(SETTINGS, {
      opens = "onPick[i] = Guard.Safe(function(",
      first = "if Guard.IsChatLocked() or not (entries[i] and entries[i].enabled == true) then return end" })))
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
  -- the restricted-state list), and its only Guard.Safe wrappers are List, State and Start
  -- (TASK-040: List asks the lock before anything, so no source and no C_AddOns is read then).
  local IMPORT = "PlayerCodex/Core/Import.lua"
  local IMPORT_LOCK_FIRST = {
    { fn = "list", first = "local locked = Guard.IsChatLocked()" },
    { fn = "state", first = "if Guard.IsChatLocked() then return false end" },
    { fn = "start", first = "if Guard.IsChatLocked() then return end" },
    { fn = "Import.Apply", first = "if Guard.IsChatLocked() then return nil end" },
  }
  for _, spec in ipairs(IMPORT_LOCK_FIRST) do
    it(spec.fn .. " evaluates the lock check before anything else (SAFE-009)", function()
      assert.equals("", rules.format(rules.lockFirst(IMPORT, spec)))
    end)
  end

  it("Import's only Guard.Safe wrappers are List, State and Start themselves (SAFE-009)", function()
    local f = assert(io.open(IMPORT, "rb"))
    local code = rules.lex(f:read("*a"))
    f:close()
    local wrappers = {}
    for call in code:gmatch("Guard%.Safe%s*(%b())") do wrappers[#wrappers + 1] = (call:gsub("%s+", "")) end
    assert.same({ "(list)", "(state,false)", "(start)" }, wrappers)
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

-- TASK-053 (DR-018, 1.3.0): sharing sends addon messages from one file only: Integrations/Share.lua may
-- call C_ChatInfo.SendAddonMessage and C_ChatInfo.RegisterAddonMessagePrefix; chat (SendChatMessage)
-- and Battle.net whispers stay banned everywhere.
describe("the send rule", function()
  local root
  before_each(function() root = shell.tmpdir() end)
  after_each(function() shell.rm(root) end)
  local function sends(rel, src)
    shell.write(root .. "/" .. rel, src)
    local out = {}
    for _, v in ipairs(rules.checkFile(root .. "/" .. rel)) do
      if v.rule == "send" then out[#out + 1] = v.line end
    end
    return out
  end
  local SHARE = "PlayerCodex/Integrations/Share.lua"

  it("SH-rule passes the two addon-message calls in Share.lua", function()
    assert.same({}, sends(SHARE, table.concat({
      'C_ChatInfo.RegisterAddonMessagePrefix(PREFIX)',
      'local result = C_ChatInfo.SendAddonMessage(PREFIX, text, "WHISPER", target)',
      'C_ChatInfo.SendAddonMessage( PREFIX, text, channel)',
    }, "\n") .. "\n"))
  end)

  it("SH-rule passes them in GuildSync.lua too (1.5.0, TASK-058; DR-019), and nowhere else", function()
    local src = table.concat({
      'C_ChatInfo.RegisterAddonMessagePrefix(PREFIX)',
      'local r = C_ChatInfo.SendAddonMessage(PREFIX, item.text, item.channel, item.target)',
    }, "\n") .. "\n"
    assert.same({}, sends("PlayerCodex/Integrations/GuildSync.lua", src))
    assert.same({ 1, 2 }, sends("PlayerCodex/Integrations/GuildSyncX.lua", src))
    assert.same({ 1, 2 }, sends("PlayerCodex/Core/GuildSync.lua", src))
    assert.same({ 1 }, sends("PlayerCodex/Integrations/GuildSync.lua", 'SendChatMessage("hi", "GUILD")\n'))
  end)

  it("SH-rule fails them anywhere else, and chat, a bare call or Battle.net whispers in Share.lua too", function()
    assert.same({ 1, 2 }, sends("PlayerCodex/Integrations/Group.lua",
      'C_ChatInfo.SendAddonMessage(P, t, "PARTY")\nC_ChatInfo.RegisterAddonMessagePrefix(P)\n'))
    assert.same({ 1, 2, 3, 4, 5 }, sends(SHARE, table.concat({
      'SendChatMessage("hi", "PARTY")',
      'C_ChatInfo.SendChatMessage("hi")',
      'SendAddonMessage(P, t, "PARTY")',
      'BNSendWhisper(id, "x")',
      'local send = C_ChatInfo.SendAddonMessage',
    }, "\n") .. "\n"))
  end)
end)

-- TASK-051 (DR-014 amended for 1.2.0): the kick's post-hook, hooksecurefunc(C_PartyInfo,
-- "UninviteUnit", f), passes in PlayerCodex/Integrations/Group.lua only, in that form only.
describe("the kick hook", function()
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
  local GROUP = "PlayerCodex/Integrations/Group.lua"

  it("RG-rule passes hooksecurefunc(C_PartyInfo, \"UninviteUnit\", f) in Group.lua, in either quote", function()
    assert.same({}, hooks(GROUP, 'hooksecurefunc(C_PartyInfo, "UninviteUnit", onKick)\nhooksecurefunc( C_PartyInfo ,\'UninviteUnit\', f)\n'))
  end)

  it("RG-rule fails it in any other file, and any other hook in Group.lua", function()
    assert.same({ 1 }, hooks("PlayerCodex/Integrations/Menu.lua", 'hooksecurefunc(C_PartyInfo, "UninviteUnit", f)\n'))
    assert.same({ 1 }, hooks("PlayerCodex/Integrations/GroupFinder/Forever.lua", 'hooksecurefunc(C_PartyInfo, "UninviteUnit", f)\n'))
    assert.same({ 1, 2, 3, 4, 5, 6 }, hooks(GROUP, table.concat({
      'hooksecurefunc(C_PartyInfo, "LeaveParty", f)',
      'hooksecurefunc("UninviteUnit", f)',
      'hooksecurefunc(C_PartyInfo, name, f)',
      'hooksecurefunc(PartyInfo, "UninviteUnit", f)',
      "local h = hooksecurefunc",
      'hooksecurefunc(C_PartyInfo, "UninviteUnit", f) hooksecurefunc(Menu, "PopulateDescription", g)',
    }, "\n") .. "\n"))
  end)
end)

-- TASK-034 (DR-014 amended, SAFE-009, LFG-035/037): the Forever right-click menu's handlers vet every
-- game value before any use, the hook rule passes its one table form in ForeverMenu.lua only, and the
-- HookScript rule holds in the GroupFinder and Lists folders.
describe("Group Finder menu on Forever", function()
  local MENU = "PlayerCodex/Integrations/GroupFinder/ForeverMenu.lua"
  local root
  before_each(function() root = shell.tmpdir() end)
  after_each(function() shell.rm(root) end)
  local function found(rule, rel, src)
    shell.write(root .. "/" .. rel, src)
    local out = {}
    local list = rule == "hookscript" and rules.hookScript(root .. "/" .. rel) or rules.checkFile(root .. "/" .. rel)
    for _, v in ipairs(list) do if v.rule == rule then out[#out + 1] = v.line end end
    return out
  end

  for _, c in ipairs({
    { "track", "row" }, { "pre", "button" },
    { "populated", "isShown", "local isShown = row:IsShown()" },
    { "populated", "resultID", "local resultID = row.resultID" },
  }) do
    it(("FV-rule %s vets %s with Guard.CanRead before any other use"):format(c[1], c[2]), function()
      assert.equals("", rules.format(rules.vetOrder(MENU, { fn = c[1], var = c[2], vetter = "Guard.CanRead", from = c[3] })))
    end)
  end

  it("FV-rule the hook rule passes hooksecurefunc(Menu, \"PopulateDescription\", f) in ForeverMenu.lua, in either quote", function()
    local rel = "PlayerCodex/Integrations/GroupFinder/ForeverMenu.lua"
    assert.same({}, found("hook", rel, table.concat({
      'hooksecurefunc(Menu, "PopulateDescription", populated)',
      "hooksecurefunc( Menu ,'PopulateDescription', f)",
      'hooksecurefunc("LFGBrowseSearchEntry_Update", track)',
    }, "\n") .. "\n"))
  end)

  it("FV-rule the hook rule fails the table form in any other file and on any other table or method", function()
    assert.same({ 1 }, found("hook", "PlayerCodex/Integrations/GroupFinder/Forever.lua", 'hooksecurefunc(Menu, "PopulateDescription", f)\n'))
    assert.same({ 1 }, found("hook", "PlayerCodex/Integrations/GroupFinder/RetailMenu.lua", 'hooksecurefunc(Menu, "PopulateDescription", f)\n'))
    assert.same({ 1 }, found("hook", "PlayerCodex/Integrations/Menu.lua", 'hooksecurefunc(Menu, "PopulateDescription", f)\n'))
    assert.same({ 1, 2, 3, 4, 5, 6 }, found("hook", "PlayerCodex/Integrations/GroupFinder/ForeverMenu.lua", table.concat({
      'hooksecurefunc(Menu, "ModifyMenu", f)',
      'hooksecurefunc(MenuUtil, "PopulateDescription", f)',
      'hooksecurefunc(GameTooltip, "SetUnit", f)',
      'hooksecurefunc(Menu, name, f)',
      'hooksecurefunc(MyMenu, "PopulateDescription", f)',
      'hooksecurefunc(Menu, "PopulateDescription", f) hooksecurefunc(Menu, "OpenMenu", g)',
    }, "\n") .. "\n"))
  end)

  it("FV-rule the HookScript rule passes the five literals and a type check in the GroupFinder and Lists folders", function()
    for _, dir in ipairs({ "PlayerCodex/Integrations/GroupFinder/", "PlayerCodex/Integrations/Lists/" }) do
      assert.same({}, found("hookscript", dir .. "A.lua", table.concat({
        'row:HookScript("PreClick", pre)', "row:HookScript('PostClick', post)",
        'row:HookScript( "OnEnter" , hover)', 'row:HookScript("OnLeave", leave)', 'tip:HookScript("OnHide", hide)',
        'if type(row) ~= "table" or type(row.HookScript) ~= "function" then return end',
      }, "\n") .. "\n"))
    end
  end)

  it("FV-rule the HookScript rule fails another script, a computed or joined name, a dot call and an alias there", function()
    for _, dir in ipairs({ "PlayerCodex/Integrations/GroupFinder/", "PlayerCodex/Integrations/Lists/", "PlayerCodex/Integrations/Lists/sub/" }) do
      assert.same({ 1, 2, 3, 4, 5, 6 }, found("hookscript", dir .. "B.lua", table.concat({
        'row:HookScript("OnShow", f)',
        "row:HookScript(name, f)",
        'row:HookScript("On" .. "Enter", f)',
        'row.HookScript(row, "OnEnter", f)',
        "local h = row.HookScript",
        'row:HookScript("OnEnter", f) row:HookScript("OnClick", g)',
      }, "\n") .. "\n"))
    end
  end)

  it("FV-rule the HookScript rule does not check other folders, and the real tree passes it", function()
    assert.same({}, found("hookscript", "PlayerCodex/UI/A.lua", 'window:HookScript("OnShow", f)\n'))
    assert.same({}, found("hookscript", "PlayerCodex/Integrations/Compat/A.lua", 'h:HookScript("OnHyperlinkEnter", f)\n'))
    assert.same({}, found("hookscript", "PlayerCodex/Integrations/A.lua", 'h:HookScript("OnShow", f)\n'))
    local code, listing = shell.run("find PlayerCodex -name '*.lua' | sort")
    assert.equals(0, code)
    local seen, lists = 0, 0
    for path in listing:gmatch("[^\n]+") do
      assert.equals("", rules.format(rules.hookScript(path)))
      if path:find("Integrations/GroupFinder/", 1, true) then seen = seen + 1 end
      if path:find("Integrations/Lists/", 1, true) then lists = lists + 1 end
    end
    assert.is_true(seen >= 6, "GroupFinder files seen: " .. seen)
    assert.is_true(lists >= 2, "Lists files seen: " .. lists) -- TASK-035: Lists.lua's OnEnter and OnLeave hooks pass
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

-- TASK-033 (DR-014 amended, SAFE-009, LFG-035): the Group Finder's right-click entries vet every
-- value the game hands them, and Menu.ModifyMenu passes only on its tags in its two files (GM-rule).
describe("Group Finder menus", function()
  local MENU = "PlayerCodex/Integrations/Menu.lua"
  local GROUPMENU = "PlayerCodex/Integrations/GroupFinder/GroupMenu.lua"
  local RETAILMENU = "PlayerCodex/Integrations/GroupFinder/RetailMenu.lua"

  for _, c in ipairs({
    { MENU, "MenuEntry.FromName", "name" },
    { GROUPMENU, "add", "name" },
    { GROUPMENU, "GroupMenu.Names", "resultID" },
    { GROUPMENU, "GroupMenu.Names", "info", "local info = api.GetSearchResultInfo(resultID)" },
    { GROUPMENU, "GroupMenu.Names", "count", "local count = info.numMembers" },
    { GROUPMENU, "GroupMenu.Names", "player", "local player = api.GetSearchResultPlayerInfo(resultID, i)" },
    { RETAILMENU, "onSearch", "owner" },
    { RETAILMENU, "onSearch", "resultID", "local resultID = owner.resultID" },
    { RETAILMENU, "onApplicant", "owner" },
    { RETAILMENU, "onApplicant", "parent", "local parent = owner:GetParent()" },
    { RETAILMENU, "onApplicant", "applicantID", "local applicantID, memberIdx = parent.applicantID, owner.memberIdx" },
    { RETAILMENU, "onApplicant", "memberIdx", "local applicantID, memberIdx = parent.applicantID, owner.memberIdx" },
  }) do
    it(("%s vets %s with Guard.CanRead before any other use"):format(c[2], c[3]), function()
      assert.equals("", rules.format(rules.vetOrder(c[1], { fn = c[2], var = c[3], vetter = "Guard.CanRead", from = c[4] })))
    end)
  end

  describe("GM-rule the menu rule", function()
    local root
    before_each(function() root = shell.tmpdir() end)
    after_each(function() shell.rm(root) end)
    local function menus(rel, src)
      shell.write(root .. "/" .. rel, src)
      local out = {}
      for _, v in ipairs(rules.checkFile(root .. "/" .. rel)) do
        if v.rule == "menu" then out[#out + 1] = v.line end
      end
      return out
    end

    it("passes the unit tags in Menu.lua and the two LFG tags in RetailMenu.lua, in either quote", function()
      assert.same({}, menus(MENU, 'Menu.ModifyMenu("MENU_UNIT_" .. tag, onMenu)\nMenu.ModifyMenu( \'MENU_UNIT_\'..t, f)\n'))
      assert.same({}, menus(RETAILMENU, 'Menu.ModifyMenu("MENU_LFG_FRAME_SEARCH_ENTRY", onSearch)\n'
        .. "Menu.ModifyMenu('MENU_LFG_FRAME_MEMBER_APPLY', onApplicant)\n"))
      for _, path in ipairs({ MENU, RETAILMENU }) do
        local real = {}
        for _, v in ipairs(rules.checkFile(path)) do real[#real + 1] = v.rule end
        assert.same({}, real, path)
      end
      local f = assert(io.open(RETAILMENU, "rb")); local src = f:read("*a"); f:close()
      local tags = {}
      for t in rules.lex(src):gmatch('Menu%.ModifyMenu%("([%w_]+)",') do tags[#tags + 1] = t end
      assert.same({ "MENU_LFG_FRAME_SEARCH_ENTRY", "MENU_LFG_FRAME_MEMBER_APPLY" }, tags)
    end)

    it("fails another tag, a computed tag, an alias or an indexed form in either file", function()
      assert.same({ 1, 2, 3, 4, 5 }, menus(MENU, table.concat({
        'Menu.ModifyMenu("MENU_UNIT_TARGET", f)',
        "Menu.ModifyMenu(tag, f)",
        'Menu.ModifyMenu("MENU_LFG_FRAME_SEARCH_ENTRY", f)',
        "local m = Menu.ModifyMenu",
        'Menu.ModifyMenu("MENU_UNIT_" .. t, f) Menu["ModifyMenu"](t, f)',
      }, "\n") .. "\n"))
      assert.same({ 1, 2, 3 }, menus(RETAILMENU, table.concat({
        'Menu.ModifyMenu("MENU_LFG_FRAME_GROUP", f)',
        'Menu.ModifyMenu("MENU_UNIT_" .. t, f)',
        'Menu.ModifyMenu("MENU_LFG_FRAME_" .. "SEARCH_ENTRY", f)',
      }, "\n") .. "\n"))
    end)

    it("fails any ModifyMenu in another file or in XML", function()
      assert.same({ 1 }, menus("PlayerCodex/Integrations/Tooltip.lua", 'Menu.ModifyMenu("MENU_UNIT_" .. t, f)\n'))
      assert.same({ 1 }, menus("PlayerCodex/Integrations/GroupFinder/ForeverMenu.lua", 'Menu.ModifyMenu("MENU_LFG_FRAME_SEARCH_ENTRY", f)\n'))
      assert.same({ 1 }, menus("PlayerCodex/Integrations/GroupFinder/Retail.lua", 'Menu.ModifyMenu("MENU_LFG_FRAME_MEMBER_APPLY", f)\n'))
      assert.same({ 1 }, menus("PlayerCodex/UI/A.xml", '<Script>Menu.ModifyMenu("MENU_UNIT_" .. t, f)</Script>\n'))
      -- a path that only ends in the allowed one's characters is another file (whole path segments)
      assert.same({ 1 }, menus("XPlayerCodex/Integrations/Menu.lua", 'Menu.ModifyMenu("MENU_UNIT_" .. t, f)\n'))
      assert.same({ 1 }, menus("PlayerCodex/Integrations/GroupFinder/NotRetailMenu.lua",
        'Menu.ModifyMenu("MENU_LFG_FRAME_SEARCH_ENTRY", f)\n'))
      assert.same({}, menus("PlayerCodex/Integrations/Tooltip.lua", "-- Menu.ModifyMenu(tag, f) in a comment\nlocal ModifyMenus = 1\n"))
    end)

    it("allows exactly DR-014's two files", function()
      local files = {}
      for rel in pairs(rules.MENU_ALLOWED) do files[#files + 1] = rel end
      table.sort(files)
      assert.same({ RETAILMENU, MENU }, files)
    end)
  end)
end)

-- TASK-038: the onboarding (SAFE-009, PRD-ONB-REQ-019/020). Every handler the game can reach (the
-- card's and the callout's buttons, the card's OnHide, both Guard.OnChange subscribers, the
-- NoteWindow feed, the event frame, the timer) and the two public starts check the lock before
-- anything else; the values they read from the game are vetted first.
describe("onboarding", function()
  local TOUR, WELCOME = "PlayerCodex/UI/Tour.lua", "PlayerCodex/UI/Welcome.lua"
  local WHATSNEW = "PlayerCodex/UI/WhatsNew.lua" -- TASK-044
  local GATE = "if Guard.IsChatLocked() then return end"
  local LOCK_FIRST = {
    { TOUR, { fn = "onNote", first = GATE } },
    { TOUR, { fn = "onNext", first = GATE } },
    { TOUR, { fn = "onBack", first = GATE } },
    { TOUR, { fn = "onClose", first = GATE } },
    { TOUR, { fn = "onCardHide", first = GATE } },
    { TOUR, { fn = "onFollow", first = GATE } },
    { TOUR, { fn = "Tour.Next", first = GATE } },
    { TOUR, { fn = "Tour.Back", first = GATE } },
    { TOUR, { fn = "onGuardChange", first = "if Guard.IsChatLocked() then" } },
    { TOUR, { fn = "resume", first = GATE } },
    { TOUR, { fn = "onEvent", first = "if Guard.IsChatLocked() then" } },
    { TOUR, { fn = "Tour.Start", first = GATE } },
    { WELCOME, { fn = "onStart", first = GATE } },
    { WELCOME, { fn = "onSkip", first = GATE } },
    { WELCOME, { fn = "onHide", first = GATE } },
    { WELCOME, { fn = "onGuardChange", first = "if Guard.IsChatLocked() then" } },
    { WELCOME, { fn = "Welcome.Show", first = GATE } },
    { WELCOME, { fn = "Welcome.Restore", first = GATE } },
    { WHATSNEW, { fn = "onOkay", first = GATE } },
    { WHATSNEW, { fn = "onTour", first = GATE } },
    { WHATSNEW, { fn = "onHide", first = GATE } },
    { WHATSNEW, { fn = "onGuardChange", first = "if Guard.IsChatLocked() then" } },
    { WHATSNEW, { fn = "WhatsNew.Show", first = GATE } },
    { WHATSNEW, { fn = "WhatsNew.Restore", first = GATE } },
    { "PlayerCodex/Integrations/Slash.lua", { fn = "showNews",
      first = 'if Guard.IsChatLocked() then return say(L["Paused while Blizzard restricts addons. Back when it ends."]) end' } },
    { "PlayerCodex/UI/SettingsPanel.lua", { opens = "local startTour = Guard.Safe(function(",
      first = "if Guard.IsChatLocked() or inCombat() then return end" } },
    { "PlayerCodex/Integrations/Slash.lua", { fn = "startTour",
      first = 'if Guard.IsChatLocked() then return say(L["Paused while Blizzard restricts addons. Back when it ends."]) end' } },
  }
  for _, c in ipairs(LOCK_FIRST) do
    local path, spec = c[1], c[2]
    it(("%s: %s evaluates the lock check before anything else (SAFE-009)"):format(path:match("[^/]+$"), spec.fn or spec.opens), function()
      assert.equals("", rules.format(rules.lockFirst(path, spec)))
    end)
  end

  -- Each handler is wrapped once, by name, right after its column-0 body: the wrapped functions
  -- are exactly the handlers above, so no anonymous closure reaches the game unchecked.
  for _, c in ipairs({
    { TOUR, { "(onNext)", "(onBack)", "(onClose)", "(onCardHide)", "(onFollow)", "(onNote)", "(onGuardChange)", "(resume)",
      "(onEvent)" } },
    { WELCOME, { "(onStart)", "(onSkip)", "(onHide)", "(onGuardChange)" } },
    { WHATSNEW, { "(onOkay)", "(onTour)", "(onHide)", "(onGuardChange)" } },
  }) do
    it(c[1]:match("[^/]+$") .. "'s only Guard.Safe wrappers are its named handlers", function()
      local f = assert(io.open(c[1], "rb"))
      local code = rules.lex(f:read("*a"))
      f:close()
      local wrappers = {}
      for call in code:gmatch("Guard%.Safe%s*(%b())") do wrappers[#wrappers + 1] = (call:gsub("%s+", "")) end
      assert.same(c[2], wrappers)
    end)
  end

  local VET = {
    { TOUR, "number", "v", "Guard.CanRead" },
    { TOUR, "inCombat", "c", "Guard.CanRead", "local c = InCombatLockdown()" },
    { TOUR, "inPvP", "kind", "Guard.CanRead", "local ok, _, kind = pcall(IsInInstance)" },
    { TOUR, "usable", "f", "Guard.CanRead" },
    { TOUR, "usable", "shown", "Guard.CanRead", "local okShown, shown = pcall(f.IsVisible, f)" },
    { TOUR, "usable", "rl", "number", "local okRect, rl, rb, rw, rh = pcall(f.GetRect, f)" },
    { TOUR, "usable", "rb", "number", "local okRect, rl, rb, rw, rh = pcall(f.GetRect, f)" },
    { TOUR, "usable", "rw", "number", "local okRect, rl, rb, rw, rh = pcall(f.GetRect, f)" },
    { TOUR, "usable", "rh", "number", "local okRect, rl, rb, rw, rh = pcall(f.GetRect, f)" },
    { TOUR, "usable", "rs", "number", "local okScale, rs = pcall(f.GetEffectiveScale, f)" },
    { TOUR, "defined", "info", "Guard.CanRead", "local ok, info = pcall(" },
    { "PlayerCodex/UI/NoteWindow.lua", "typedByPlayer", "userChanged", "Guard.CanRead" },
    { "PlayerCodex/UI/SettingsPanel.lua", "inCombat", "c", "Guard.CanRead", "local c = InCombatLockdown()" },
    { "PlayerCodex/Integrations/Slash.lua", "inCombat", "c", "Guard.CanRead", "local c = InCombatLockdown()" },
  }
  for _, c in ipairs(VET) do
    it(("%s: %s vets %s with %s before any other use"):format(c[1]:match("[^/]+$"), c[2], c[3], c[4]), function()
      assert.equals("", rules.format(rules.vetOrder(c[1], { fn = c[2], var = c[3], vetter = c[4], from = c[5] })))
    end)
  end

  it("Tour.lua, Welcome.lua and WhatsNew.lua break no static rule (no HelpTip, no secure template, no SetFont)", function()
    for _, path in ipairs({ TOUR, WELCOME, WHATSNEW, "PlayerCodex/Core/News.lua" }) do
      local real = {}
      for _, v in ipairs(rules.checkFile(path)) do real[#real + 1] = v.rule .. ":" .. v.line end
      assert.same({}, real, path)
      local f = assert(io.open(path, "rb"))
      local code = rules.lex(f:read("*a"))
      f:close()
      assert.is_nil(code:find("HelpTip", 1, true), path)
      assert.is_nil(code:find("SetFont%f[^O]"), path)
    end
  end)
end)

-- TASK-035 (DR-016, SAFE-009): the player-list core and the /who surface ask the lock first and
-- vet every value; ScrollUtil.AddInitializedFrameCallback passes the hook rule in Lists.lua only,
-- in DR-016's one form (LC-rule).
describe("player lists", function()
  local LISTS = "PlayerCodex/Integrations/Lists/Lists.lua"
  local WHO = "PlayerCodex/Integrations/Lists/Who.lua"
  local PAUSED = "if Lists.Paused() then hideAll() return end"

  for _, c in ipairs({
    { "onInit", PAUSED },
    { "hover", "if Lists.Paused() then return end" },
    { "leave", "if Guard.IsChatLocked() then return end" },
    { "Lists.Refresh", "if Lists.Paused() then hideAll() end", true },
    { "Lists.Paused", 'return Guard.IsChatLocked() or Store.Setting("listMarkers") ~= true', true },
  }) do
    it(c[1] .. " asks the lock first (SAFE-009)", function()
      assert.equals("", rules.format(rules.lockFirst(LISTS, { fn = c[1], first = c[2], only = c[3] })))
    end)
  end

  for _, c in ipairs({
    { LISTS, "onInit", "ownerOrRow" }, { LISTS, "draw", "row" }, { LISTS, "hover", "row" }, { LISTS, "leave", "row" },
    { LISTS, "whoOf", "elementData" },
    { LISTS, "whoOf", "name", "local name, second = surface.name(row, elementData)" },
    { LISTS, "whoOf", "second", "local name, second = surface.name(row, elementData)" },
    { LISTS, "classOf", "class", "local class = surface.class(row, elementData)" },
    { LISTS, "yes", "v" }, { LISTS, "Lists.Attach", "scrollBox" },
    { WHO, "infoOf", "elementData" }, { WHO, "infoOf", "info", "local info = elementData.info" },
    { WHO, "name", "fullName", "local fullName = info.fullName" }, { WHO, "vetted", "v" },
  }) do
    it(("%s vets %s with Guard.CanRead before any other use"):format(c[2], c[3]), function()
      assert.equals("", rules.format(rules.vetOrder(c[1], { fn = c[2], var = c[3], vetter = "Guard.CanRead", from = c[4] })))
    end)
  end

  local function lexed(path)
    local f = assert(io.open(path, "rb"))
    local src = f:read("*a")
    f:close()
    return rules.lex(src)
  end

  it("Lists.lua and Who.lua break no rule; Lists.lua makes the one frame callback and the two row hooks", function()
    for _, path in ipairs({ LISTS, WHO }) do
      local real = {}
      for _, v in ipairs(rules.checkFile(path)) do real[#real + 1] = v.rule end
      assert.same({}, real)
    end
    local code = lexed(LISTS)
    assert.equals(1, select(2, code:gsub("AddInitializedFrameCallback%(", "")))
    local scripts = {}
    for s in code:gmatch('HookScript%(%s*"(%w+)"') do scripts[#scripts + 1] = s end
    assert.same({ "OnEnter", "OnLeave" }, scripts)
    assert.equals(2, select(2, code:gsub("HookScript%(", "")))
    assert.equals(0, select(2, lexed(WHO):gsub("HookScript", "")))
  end)

  it("each game-called handler is wrapped once, right after its column-0 body", function()
    for _, c in ipairs({ { LISTS, "hover" }, { LISTS, "leave" }, { LISTS, "onInit" }, { WHO, "name" }, { WHO, "class" } }) do
      local code = lexed(c[1])
      assert.equals(1, select(2, code:gsub("\n" .. c[2] .. " = Guard%.Safe%(" .. c[2] .. "%)\n", "")), c[2])
      assert.is_truthy(code:find("\nlocal function " .. c[2] .. "%b()\n.-\nend\n" .. c[2] .. " = Guard%.Safe%(" .. c[2] .. "%)\n"),
        c[2])
    end
    assert.equals(5, select(2, (lexed(LISTS) .. lexed(WHO)):gsub("Guard%.Safe%(", "")))
  end)

  describe("LC-rule", function()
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
    local FORM = "ScrollUtil.AddInitializedFrameCallback(scrollBox, onInit, owner, true)\n"

    it("LC-rule passes DR-016's form in Lists.lua, spaced either way", function()
      assert.same({}, hooks("PlayerCodex/Integrations/Lists/Lists.lua",
        FORM .. "ScrollUtil.AddInitializedFrameCallback( box,fn , o,true )\n"))
    end)

    it("LC-rule fails the same form in any other file", function()
      for _, rel in ipairs({ "PlayerCodex/Integrations/Lists/Who.lua", "PlayerCodex/Integrations/Lists/Guild.lua",
        "PlayerCodex/Integrations/GroupFinder/A.lua", "PlayerCodex/UI/A.lua", "PlayerCodex/Integrations/Lists/XLists.lua",
        "PlayerCodex/Integrations/Lists/Lists.xml" }) do
        assert.same({ 1 }, hooks(rel, FORM), rel)
      end
    end)

    it("LC-rule fails any other form in Lists.lua, and ScrollUtil's other frame callbacks", function()
      assert.same({ 1, 2, 3, 4, 5, 6, 7 }, hooks("PlayerCodex/Integrations/Lists/Lists.lua", table.concat({
        "ScrollUtil.AddInitializedFrameCallback(scrollBox, onInit, owner, false)",
        "ScrollUtil.AddInitializedFrameCallback(scrollBox, onInit, owner)",
        "local add = ScrollUtil.AddInitializedFrameCallback",
        'ScrollUtil["AddInitializedFrameCallback"](a, b, c, true)',
        "ScrollUtil.AddAcquiredFrameCallback(a, b, c, true)",
        "ScrollUtil.AddReleasedFrameCallback(a, b, c, true)",
        "ScrollUtil.AddInitializedFrameCallback(a, function() end, c, true)",
      }, "\n") .. "\n"))
    end)

    it("LC-rule ignores a comment and a longer name", function()
      assert.same({}, hooks("PlayerCodex/Integrations/Lists/Who.lua",
        "-- ScrollUtil.AddInitializedFrameCallback(a, b, c, true)\nlocal AddInitializedFrameCallbacks = 1\n"))
    end)
  end)
end)

-- TASK-037 (DR-016, SAFE-005/006): the guild member list surface vets every value it reads before
-- any other use, writes nothing of Blizzard's (only our own texture's anchor) and wraps its two
-- game-called handlers once each.
describe("guild list (TASK-037)", function()
  local GUILD = "PlayerCodex/Integrations/Lists/Guild.lua"

  for _, c in ipairs({
    { "name", "elementData" },
    { "name", "memberInfo", "local memberInfo = elementData.memberInfo" },
    { "name", "memberName", "local memberName = memberInfo.name" },
    { "class", "elementData" },
    { "class", "memberInfo", "local memberInfo = elementData.memberInfo" },
    { "vetted", "v" },
    { "room", "rel", "local point, rel, relPoint, x = frame:GetPoint(1)" },
    { "presenceShift", "rel", "local point, rel, _, offset = icon:GetPoint(1)" },
  }) do
    it(("Guild.lua's %s vets %s with Guard.CanRead before any other use"):format(c[1], c[2]), function()
      assert.equals("", rules.format(rules.vetOrder(GUILD, { fn = c[1], var = c[2], vetter = "Guard.CanRead", from = c[3] })))
    end)
  end

  local function lexed()
    local f = assert(io.open(GUILD, "rb"))
    local src = f:read("*a")
    f:close()
    return rules.lex(src)
  end

  it("Guild.lua breaks no rule, hooks nothing and writes nothing of Blizzard's: one SetPoint, on our own texture", function()
    local real = {}
    for _, v in ipairs(rules.checkFile(GUILD)) do real[#real + 1] = v.rule end
    assert.same({}, real)
    local code = lexed()
    assert.equals(0, select(2, code:gsub("HookScript", "")))
    assert.equals(0, select(2, code:gsub("hooksecurefunc", "")))
    local writes = 0
    for _, w in ipairs({ "SetPoint", "ClearAllPoints", "SetWidth", "SetSize", "SetText", "Show", "Hide", "SetShown" }) do
      writes = writes + select(2, code:gsub(":" .. w .. "%(", ""))
    end
    assert.equals(1, writes)
    assert.equals(1, select(2, code:gsub("slot%.tex:SetPoint%(", "")))
  end)

  it("Guild.lua's name and class are each wrapped once, right after their column-0 body", function()
    local code = lexed()
    for _, fn in ipairs({ "name", "class" }) do
      assert.equals(1, select(2, code:gsub("\n" .. fn .. " = Guard%.Safe%(" .. fn .. "%)\n", "")), fn)
      assert.is_truthy(code:find("\nlocal function " .. fn .. "%b()\n.-\nend\n" .. fn .. " = Guard%.Safe%(" .. fn .. "%)\n"), fn)
    end
    assert.equals(2, select(2, code:gsub("Guard%.Safe%(", "")))
  end)
end)

-- TASK-036 (DR-016, SAFE-009): the Recent Allies surfaces vet every value their name functions
-- index or return, break no rule and hook nothing (the core hooks the rows).
describe("Recent Allies (TASK-036)", function()
  local RA = "PlayerCodex/Integrations/Lists/RecentAllies.lua"

  for _, c in ipairs({
    { "foreverName", "elementData" },
    { "foreverName", "character", "local character = elementData.characterData" },
    { "foreverName", "fullName", "local fullName = character.fullName" },
    { "retailName", "elementData" },
    { "retailName", "character", "local character = elementData.characterData" },
    { "retailName", "name", "local name = character.name" },
    { "retailName", "realm", "local realm = character.realmName" },
    { "cardName", "row" },
    { "cardName", "data", "local data = row.elementData" },
    { "vetted", "v" },
    { "anchor", "point", "local point, rel, relPoint, x, y = region:GetPoint(i)" },
    { "listClass", "elementData" },
    { "listClass", "character", "local character = elementData.characterData" },
    { "cardClass", "row" },
    { "cardClass", "data", "local data = row.elementData" },
  }) do
    it(("%s vets %s with Guard.CanRead before any other use"):format(c[1], c[2]), function()
      assert.equals("", rules.format(rules.vetOrder(RA, { fn = c[1], var = c[2], vetter = "Guard.CanRead", from = c[3] })))
    end)
  end

  local function lexed(path)
    local f = assert(io.open(path, "rb"))
    local src = f:read("*a")
    f:close()
    return rules.lex(src)
  end

  it("RecentAllies.lua breaks no rule and hooks nothing", function()
    local real = {}
    for _, v in ipairs(rules.checkFile(RA)) do real[#real + 1] = v.rule end
    assert.same({}, real)
    local code = lexed(RA)
    for _, word in ipairs({ "HookScript", "hooksecurefunc", "AddInitializedFrameCallback", "SetScript", "rawset" }) do
      assert.is_nil(code:find(word, 1, true), word)
    end
  end)

  it("each name and class function is wrapped once, right after its column-0 body", function()
    local code = lexed(RA)
    for _, fn in ipairs({ "foreverName", "retailName", "cardName", "listClass", "cardClass" }) do
      assert.equals(1, select(2, code:gsub("\n" .. fn .. " = Guard%.Safe%(" .. fn .. "%)\n", "")), fn)
      assert.is_truthy(code:find("\nlocal function " .. fn .. "%b()\n.-\nend\n" .. fn .. " = Guard%.Safe%(" .. fn .. "%)\n"), fn)
    end
    assert.equals(5, select(2, code:gsub("Guard%.Safe%(", "")))
  end)
end)
