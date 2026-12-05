-- The Forever Group Finder's right-click entries (TASK-034; LFG-028..037; SAFE-009; DR-014 amended).
-- Driven through the fake Blizzard_GroupFinder_VanillaStyle (spec/helpers/lfg_forever.lua): a row's
-- click runs its PreClick, OnClick and PostClick (fake.click); OnClick builds Blizzard's menu through
-- MenuUtil.CreateContextMenu and Menu.PopulateDescription (spec/helpers/apis.lua), where our post-hook
-- runs. Other menus (unit, chat, owner-less) go through the same PopulateDescription.
local addon = require("spec.helpers.addon")
local lfg = require("spec.helpers.lfg_forever")
local rules = require("spec.helpers.static_rules")
local secret = require("spec.helpers.secret")
local ui = require("spec.helpers.ui")

local FILE = "PlayerCodex/Integrations/GroupFinder/ForeverMenu.lua"
local HIDDEN = "Not available during this match. The player's name is hidden by Blizzard until the match ends."
local SURNAME = "Full name unavailable here. Player Codex needs the full first and last name."
-- Blizzard's five entries for a result led by leader (Browse.lua:1014-1039).
local function STOCK(leader)
  return { "title:" .. leader, "button:Send Message", "button:Invite", "button:Report Group", "button:Report Advertisement" }
end
local DOT = " \194\183 "

local function note(status)
  return { name = "x", status = status, comment = "", created = 1, updated = 1, source = "codex" }
end
local NOTES = { ["thrallica doomhammer"] = note("negative"), ["garrosh hellscream"] = note("positive") }
local function member(name, isLeader) return { name = name, classFilename = "WARRIOR", level = 60, isLeader = isLeader == true } end
local function result(leader, others, extra)
  local members = { member(leader, true) }
  for _, n in ipairs(others or {}) do members[#members + 1] = member(n) end
  local r = { leaderName = leader, numMembers = #members, members = members }
  for k, v in pairs(extra or {}) do r[k] = v end
  return r
end
local function texts(list)
  local out = {}
  for i, e in ipairs(list) do out[i] = e.kind .. (e.text and (":" .. e.text) or "") end
  return out
end
-- What was added after Blizzard's own entries.
local function ours(root)
  local out = {}
  for i = #root.stock + 1, #root.elements do out[#out + 1] = root.elements[i] end
  return out
end
-- A table any read or write of raises: proof that nothing touches it.
local function trap()
  return setmetatable({}, { __index = function(_, k) error("read " .. tostring(k), 2) end,
    __newindex = function(_, k) error("write " .. tostring(k), 2) end })
end
-- The fields of a Blizzard frame, its scripts aside (HookScript is the documented change there).
local function fields(t)
  local out = {}
  for k, v in pairs(t) do if k ~= "scripts" then out[k] = v end end
  return out
end

describe("ForeverMenu", function()
  local ns, env, fake, F
  local function boot(opts)
    opts = opts or {}
    ns, env, fake = ui.load({ db = { version = 1, client = "forever", notes = opts.notes or NOTES } })
    F = lfg.install(fake, env)
    F.load(opts.lfg)
    fake.flush()
  end
  local function T() return env.Enum.AddOnRestrictionType end
  local function lock() fake.changeRestriction(T().PvPMatch, true) end
  local function hooksOn(name, tbl)
    local out = {}
    for _, h in ipairs(fake.hooks) do if h.name == name and h.tbl == tbl then out[#out + 1] = h.hook end end
    return out
  end
  local function populatedHook() return hooksOn("PopulateDescription", env.Menu)[1] end
  local function trackHook() local all = hooksOn("LFGBrowseSearchEntry_Update"); return all[#all] end -- after the markers' own
  -- An owner-less menu, as Blizzard builds one (MenuUtil.lua:151-160): its owner is the top-level parent,
  -- the same region the browse row's menu gets on 1.60.1.
  local function ownerless()
    return env.MenuUtil.CreateContextMenu(nil, function(_, root) root:CreateButton("Blizzard", function() end) end)
  end
  -- Runs during the row's click, before Blizzard's OnClick (as code hooked in by another addon would).
  local function during(row, fn, after)
    local blizzard = row.scripts.OnClick
    row.scripts.OnClick = function(self, button)
      if not after then fn(self, button) end
      blizzard(self, button)
      if after then fn(self, button) end
    end
  end
  local function canRead() return ui.spy(ns.Guard, "CanRead") end

  describe("FV-entry", function()
    it("a solo row: Blizzard's five entries, then a divider and one Codex Note that opens the note window", function()
      boot()
      F.results[1] = result("Jaina Proudmoore")
      local root = F.rightClick(F.row(1))
      local stock = {}
      for i, x in ipairs(root.stock) do stock[i] = x[1] end
      assert.same(STOCK("Jaina Proudmoore"), texts(stock))
      assert.same({ "divider", "button:Codex Note" }, texts(ours(root)))
      local open = ui.spy(ns.NoteWindow, "Open")
      fake.clickMenu(ours(root)[2])
      assert.equals(1, open.n)
      assert.equals("jaina proudmoore", open.calls[1][1])
      assert.same({ name = "Jaina Proudmoore" }, open.calls[1][2])
    end)

    it("a noted solo player: Edit Codex Note with the status icon", function()
      boot()
      F.results[1] = result("Garrosh Hellscream")
      local add = ours(F.rightClick(F.row(1)))
      assert.same({ "divider", "button:Edit Codex Note" }, texts(add))
      assert.equals(1, #add[2].initializers)
    end)

    it("a group whose members the game does not name: the leader alone, one plain entry", function()
      boot()
      local r = result("Thrallica Doomhammer", { "x", "y" })
      r.members[2].name, r.members[3].name = nil, nil
      F.results[1] = r
      assert.same({ "divider", "button:Edit Codex Note" }, texts(ours(F.rightClick(F.row(1)))))
    end)

    it("a group: Codex Note opens the names, the leader first with · leader, then listing order", function()
      boot()
      F.results[1] = result("Trol Llolo", { "Garrosh Hellscream", "Jaina Proudmoore" })
      local add = ours(F.rightClick(F.row(1)))
      assert.same({ "divider", "button:Codex Note" }, texts(add))
      assert.same({ "button:Trol Llolo" .. DOT .. "leader", "button:Garrosh Hellscream", "button:Jaina Proudmoore" },
        texts(add[2].elements))
      assert.equals(1, #add[2].elements[2].initializers) -- the noted one carries its icon
    end)

    it("a member without a surname: a disabled child with the no-surname reason", function()
      boot()
      F.results[1] = result("Trol Llolo", { "Thrallica" })
      local child = ours(F.rightClick(F.row(1)))[2].elements[2]
      assert.equals("Thrallica", child.text)
      assert.is_false(child:IsEnabled())
      fake.hoverMenu(child)
      assert.same({ "Thrallica", SURNAME }, { fake.tooltip.lines[1][1], fake.tooltip.lines[2][1] })
    end)

    it("Blizzard's entries keep their place and fields, and no field of the row or LFGBrowseFrame is written", function()
      boot()
      F.results[1] = result("Trol Llolo", { "Garrosh Hellscream" })
      local row = F.row(1)
      local rowBefore, browseBefore = fields(row), fields(F.browse)
      local root = F.rightClick(row)
      for i, s in ipairs(root.stock) do
        assert.equals(s[1], root.elements[i])
        for k, v in pairs(s[2]) do if k ~= "initializers" then assert.equals(v, s[1][k], k) end end
      end
      assert.same(rowBefore, fields(row))
      assert.same(browseBefore, fields(F.browse))
    end)
  end)

  describe("FV-foreign", function()
    it("with no row recorded, an owner-less menu and a menu of another owner pass untouched: nothing read", function()
      boot()
      F.results[1] = result("Garrosh Hellscream")
      F.row(1)
      F.calls = 0
      local spy = canRead()
      local a = ownerless()
      local b = env.MenuUtil.CreateContextMenu(env.UIParent, function(_, root) root:CreateTitle("x") end)
      local c = env.MenuUtil.CreateContextMenu(F.browse, function(_, root) root:CreateTitle("eye") end) -- the minimap eye's own
      for _, root in ipairs({ a, b, c }) do assert.same({}, ours(root)) end
      assert.equals(0, spy.n)
      assert.equals(0, F.calls)
    end)

    it("outside a right-click, a UIParent-owned menu, a top-level-owned menu and an owner-less one get nothing: nothing read", function()
      boot()
      local top = fake.newFrame("Frame", "PCTopLevel", env.UIParent)
      fake.topLevel = top
      F.results[1] = result("Garrosh Hellscream")
      F.row(1)
      F.calls = 0
      local spy = canRead()
      local roots = {
        env.MenuUtil.CreateContextMenu(env.UIParent, function(_, root) root:CreateTitle("x") end),
        env.MenuUtil.CreateContextMenu(top, function(_, root) root:CreateTitle("x") end),
        ownerless(),
      }
      assert.equals(top, fake.contextMenus[#fake.contextMenus].owner)
      for _, root in ipairs(roots) do assert.same({}, ours(root)) end
      assert.equals(0, spy.n)
      assert.equals(0, F.calls)
    end)

    it("a unit menu and a chat menu get Menu's own entry only", function()
      boot()
      F.row(1)
      F.calls = 0
      local target = fake.openUnitPopup("FRIEND", { name = "Garrosh-Hellscream", ownerFrame = env.UIParent })
      local chat = fake.openUnitPopup("FRIEND", { name = "Garrosh-Hellscream", ownerFrame = fake.newFrame("Frame", nil, env.UIParent) })
      for _, root in ipairs({ target, chat }) do
        assert.same({ "divider", "button:Edit Codex Note" }, texts(ours(root)))
      end
      assert.equals(0, F.calls)
    end)

    it("a menu of another owner opened during the row's right-click gets nothing; Blizzard's menu still does", function()
      boot()
      F.results[1] = result("Garrosh Hellscream")
      local row = F.row(1)
      local foreign, reads
      during(row, function() -- after our PreClick has recorded the row
        local spy = canRead()
        foreign = env.MenuUtil.CreateContextMenu(fake.newFrame("Frame", nil, env.UIParent), function(_, root) root:CreateTitle("x") end)
        reads = spy.n
      end)
      local root = F.rightClick(row)
      assert.same({}, ours(foreign))
      assert.equals(0, reads)
      assert.same({ "divider", "button:Edit Codex Note" }, texts(ours(root)))
    end)

    it("the hook reads nothing of the owner or the description while no row is recorded", function()
      boot()
      local spy = canRead()
      populatedHook()(function() end, trap(), trap())
      assert.equals(0, spy.n)
      assert.same({}, ns.Guard.Errors())
    end)
  end)

  describe("FV-stale", function()
    it("a row hidden before Blizzard builds its menu adds nothing", function()
      boot()
      F.results[1] = result("Garrosh Hellscream")
      local row = F.row(1)
      during(row, function(self) self:Hide() end)
      F.calls = 0
      local root = F.rightClick(row)
      assert.same({}, ours(root))
      assert.equals(0, F.calls)
    end)

    it("a row reused for another result before the menu: only the current result's names", function()
      boot()
      F.results[1] = result("Garrosh Hellscream")
      F.results[2] = result("Jaina Proudmoore")
      local row = F.row(1)
      during(row, function(self) F.reuse(self, 2) end)
      local root = F.rightClick(row)
      assert.equals("Jaina Proudmoore", root.elements[1].text)
      assert.same({ "divider", "button:Codex Note" }, texts(ours(root)))
    end)

    it("one menu per click: a second owner-less menu in the same click gets nothing", function()
      boot()
      F.results[1] = result("Garrosh Hellscream")
      local row = F.row(1)
      local second
      during(row, function() second = ownerless() end, true)
      F.rightClick(row)
      assert.same({}, ours(second))
    end)

    it("one menu per click even when the first is refused: a hidden row shown again later in the click adds nothing", function()
      boot()
      F.results[1] = result("Garrosh Hellscream")
      local row = F.row(1)
      local second
      during(row, function(self) self:Hide() end)
      during(row, function(self) self:Show(); second = ownerless() end, true)
      assert.same({}, ours(F.rightClick(row)))
      assert.same({}, ours(second))
    end)
  end)

  describe("FV-delisted", function()
    for _, case in ipairs({
      { "a delisted result", { isDelisted = true } },
      { "the player's own listing", { hasSelf = true } },
    }) do
      it(case[1] .. ": the right-click opens no menu and leaves no row recorded", function()
        boot()
        F.results[1] = result("Garrosh Hellscream", nil, case[2])
        local row = F.row(1)
        F.calls = 0
        assert.is_nil(F.rightClick(row))
        local spy = canRead()
        assert.same({}, ours(ownerless()))
        assert.equals(0, spy.n)
        assert.equals(0, F.calls)
      end)
    end

    it("a result whose info is gone: no menu and no row recorded", function()
      boot()
      F.results[1] = result("Garrosh Hellscream")
      local row = F.row(1)
      F.results[1] = nil
      assert.is_nil(F.rightClick(row))
      assert.same({}, ours(ownerless()))
    end)

    it("a left click records nothing", function()
      boot()
      F.results[1] = result("Garrosh Hellscream")
      local row = F.row(1)
      local inside
      during(row, function() inside = ownerless() end)
      fake.click(row, "LeftButton")
      assert.same({ row }, F.selected)
      assert.same({}, ours(inside))
    end)
  end)

  describe("FV-locked", function()
    it("while locked a right-click still adds the names", function()
      boot()
      lock()
      assert.is_true(ns.Guard.IsChatLocked())
      F.results[1] = result("Trol Llolo", { "Garrosh Hellscream" })
      local add = ours(F.rightClick(F.row(1)))
      assert.same({ "divider", "button:Codex Note" }, texts(add))
      assert.equals(2, #add[2].elements)
    end)

    it("secret names: one disabled Codex Note with the hidden-name reason, every name vetted", function()
      boot()
      lock()
      local s = { secret.new("string"), secret.new("string"), secret.new("string") }
      F.results[1] = { leaderName = s[1], numMembers = 3,
        members = { { name = s[1], isLeader = true }, { name = s[2] }, { name = s[3] } } }
      local add = ours(F.rightClick(F.row(1)))
      assert.same({ "divider", "button:Codex Note" }, texts(add))
      assert.is_false(add[2]:IsEnabled())
      fake.hoverMenu(add[2])
      assert.same({ "Codex Note", HIDDEN }, { fake.tooltip.lines[1][1], fake.tooltip.lines[2][1] })
      for _, v in ipairs(s) do assert.is_true(fake.secretCalls.vetted(v)) end
      assert.same({}, ns.Guard.Errors())
    end)

    it("a secret resultID: nothing added, vetted, no C_LFGList call", function()
      boot()
      local id = secret.new("number")
      F.results[id] = result("Garrosh Hellscream")
      local row = F.row(id)
      F.calls = 0
      local root = F.rightClick(row)
      assert.same({}, ours(root))
      assert.is_true(fake.secretCalls.vetted(id))
      assert.equals(0, F.calls)
    end)

    it("a secret button records nothing and is vetted", function()
      boot()
      F.results[1] = result("Garrosh Hellscream")
      local row = F.row(1)
      local b = secret.new("string")
      row.scripts.PreClick(row, b)
      assert.same({}, ours(ownerless()))
      assert.is_true(fake.secretCalls.vetted(b))
    end)
  end)

  describe("FV-toggle", function()
    it("with lfgNotes off the entries are still added", function()
      boot()
      assert.is_true(ns.Store.SetSetting("lfgNotes", false))
      F.results[1] = result("Jaina Proudmoore")
      assert.same({ "divider", "button:Codex Note" }, texts(ours(F.rightClick(F.row(1)))))
    end)
  end)

  describe("FV-load", function()
    local function notes()
      local out, inside = {}, false
      for _, line in ipairs(ns.Guard.DebugReport()) do
        if line == "Notes:" then inside = true
        elseif inside and line:sub(1, 4) == "  - " then out[#out + 1] = line:sub(5)
        else inside = false end
      end
      return out
    end
    local function before(list, a, b)
      local ia, ib
      for i, v in ipairs(list) do if v == a then ia = i elseif v == b then ib = i end end
      return ia ~= nil and ib ~= nil and ia < ib
    end

    it("loaded at login: the two hooks at PLAYER_LOGIN, once, and every watcher of the addon on", function()
      ns, env, fake = ui.load({ db = { version = 1, notes = NOTES }, login = false })
      F = lfg.install(fake, env)
      F.load()
      fake.fire("ADDON_LOADED", "PlayerCodex", false)
      fake.fire("PLAYER_LOGIN")
      fake.flush()
      assert.equals(1, #hooksOn("PopulateDescription", env.Menu))
      assert.equals(2, #hooksOn("LFGBrowseSearchEntry_Update")) -- the markers' and the menu's
      assert.is_true(before(ns.Compat.Active(), "GroupFinder", "GroupMenuForever"))
      assert.same({}, notes())
    end)

    it("loaded later: one frame after its ADDON_LOADED, once; a second ADDON_LOADED adds nothing", function()
      ns, env, fake = ui.load({ db = { version = 1, notes = NOTES } })
      F = lfg.install(fake, env)
      F.load()
      assert.equals(0, #hooksOn("PopulateDescription", env.Menu))
      fake.flush()
      assert.equals(1, #hooksOn("PopulateDescription", env.Menu))
      fake.fire("ADDON_LOADED", lfg.ADDON, false)
      fake.flush()
      assert.equals(1, #hooksOn("PopulateDescription", env.Menu))
      assert.equals(2, #hooksOn("LFGBrowseSearchEntry_Update"))
      assert.is_true(before(ns.Compat.Active(), "GroupFinder", "GroupMenuForever"))
      assert.same({}, notes())
    end)

    it("each row's PreClick and PostClick hooked once, however often it updates or is reused", function()
      boot()
      F.results[1], F.results[2] = result("Jaina Proudmoore"), result("Garrosh Hellscream")
      local row = F.row(1)
      F.update(row)
      F.update(row)
      F.reuse(row, 2)
      assert.same({ "PreClick", "PostClick" }, F.rowHooks[row])
      assert.same({ "divider", "button:Edit Codex Note" }, texts(ours(F.rightClick(row))))
    end)
  end)

  describe("FV-missing", function()
    local function notes()
      local out = {}
      for _, line in ipairs(ns.Guard.DebugReport()) do
        if line:find("GroupMenuForever adapter off", 1, true) then out[#out + 1] = line:match("^%s*%- (.*)$") end
      end
      return out
    end
    for _, case in ipairs({
      { "only Retail's globals", { retail = true }, "LFGBrowseFrame" },
      { "no LFGBrowseFrame", { without = { "LFGBrowseFrame" } }, "LFGBrowseFrame" },
      { "no row update", { without = { "LFGBrowseSearchEntry_Update" } }, "LFGBrowseSearchEntry_Update" },
      { "no Menu.PopulateDescription", {}, "Menu.PopulateDescription", function() env.Menu.PopulateDescription = nil end },
      { "no GetAppropriateTopLevelParent", {}, "GetAppropriateTopLevelParent",
        function() addon.assign(env, "GetAppropriateTopLevelParent", nil) end },
    }) do
      it("with " .. case[1] .. ": activate hooks nothing, and the debug note names it", function()
        ns, env, fake = ui.load({ db = { version = 1, notes = NOTES } })
        F = lfg.install(fake, env)
        if case[4] then case[4]() end
        F.load(case[2])
        fake.flush()
        assert.equals(0, #hooksOn("PopulateDescription", env.Menu))
        local markersOn = env.LFGBrowseSearchEntryTooltip ~= nil and env.LFGBrowseSearchEntry_Update ~= nil
        assert.equals(markersOn and 1 or 0, #hooksOn("LFGBrowseSearchEntry_Update"))
        assert.same({ "GroupMenuForever adapter off: " .. case[3] .. " is missing" }, notes())
        for _, name in ipairs(ns.Compat.Active()) do assert.is_true(name ~= "GroupMenuForever") end
        assert.same({}, ns.Guard.Errors())
      end)
    end
  end)

  describe("FV-owner", function()
    it("on 1.60.1 the row's menu is built for the top-level parent, and the entries follow it", function()
      boot()
      F.results[1] = result("Jaina Proudmoore")
      F.rightClick(F.row(1))
      assert.equals(env.UIParent, fake.contextMenus[#fake.contextMenus].owner)
    end)

    -- A client whose GetAppropriateTopLevelParent() answers another frame (a stated model, spec/helpers/apis.lua):
    -- the row's menu is then built for that frame (MenuUtil.lua:152-154) and the entries follow it.
    it("when the top-level parent is another frame, the row's menu is built for it and gets the entries", function()
      boot()
      local top = fake.newFrame("Frame", "PCTopLevel", env.UIParent)
      fake.topLevel = top
      assert.equals(top, env.GetAppropriateTopLevelParent())
      F.results[1] = result("Jaina Proudmoore")
      local root = F.rightClick(F.row(1))
      assert.equals(top, fake.contextMenus[#fake.contextMenus].owner)
      assert.same({ "divider", "button:Codex Note" }, texts(ours(root)))
    end)

    it("when the top-level parent is another frame, a UIParent-owned menu opened in the click gets nothing and Blizzard's menu still does", function()
      boot()
      fake.topLevel = fake.newFrame("Frame", "PCTopLevel", env.UIParent)
      F.results[1] = result("Jaina Proudmoore")
      local row = F.row(1)
      local uiParented, reads
      during(row, function() -- after our PreClick has recorded the row
        local spy = canRead()
        uiParented = env.MenuUtil.CreateContextMenu(env.UIParent, function(_, root) root:CreateTitle("x") end)
        reads = spy.n
      end)
      local root = F.rightClick(row)
      assert.same({}, ours(uiParented))
      assert.equals(0, reads)
      assert.same({ "divider", "button:Codex Note" }, texts(ours(root)))
    end)

    it("when the top-level parent is another frame, a second owner-less menu in the same click gets nothing", function()
      boot()
      fake.topLevel = fake.newFrame("Frame", "PCTopLevel", env.UIParent)
      F.results[1] = result("Jaina Proudmoore")
      local row = F.row(1)
      local second
      during(row, function() second = ownerless() end, true)
      local root = F.rightClick(row)
      assert.same({ "divider", "button:Codex Note" }, texts(ours(root)))
      assert.same({}, ours(second))
    end)

    it("where the client defines SearchEntryDropDown, the entries follow that frame, not the top-level parent", function()
      boot({ lfg = { dropDown = true } })
      F.results[1] = result("Jaina Proudmoore")
      local row = F.row(1)
      local inside
      during(row, function() inside = ownerless() end)
      local root = F.rightClick(row)
      assert.equals(F.browse.SearchEntryDropDown, fake.contextMenus[#fake.contextMenus].owner)
      assert.same({ "divider", "button:Codex Note" }, texts(ours(root)))
      assert.same({}, ours(inside))
    end)
  end)

  describe("FV-row", function()
    it("track hooks nothing and raises nothing for a secret, nil, non-table row or one without HookScript", function()
      boot()
      local track = trackHook()
      local s = { secret.new("string"), secret.new("number"), secret.new("boolean") }
      for _, row in ipairs({ s[1], s[2], s[3], 42, "row", {}, { HookScript = true } }) do track(row) end
      track(nil)
      for _, v in ipairs(s) do assert.is_true(fake.secretCalls.vetted(v)) end
      assert.same({}, ns.Guard.Errors())
      assert.same({}, env.errors)
    end)
  end)

  describe("FV-boot", function()
    it("the whole TOC: the row's marker draws, and its right-click entry opens the note window", function()
      ns, env, fake = ui.load({ db = { version = 1, notes = NOTES }, files = ui.FILES })
      F = lfg.install(fake, env)
      F.load()
      fake.flush()
      F.results[1] = result("Thrallica Doomhammer", { "Garrosh Hellscream" })
      local row = F.row(1)
      assert.is_true(select("#", row:GetRegions()) > 7) -- the M6 slot was drawn
      local add = ours(F.rightClick(row))
      fake.clickMenu(add[2].elements[1])
      assert.is_true(fake.named("PlayerCodexNoteWindow"):IsShown())
      assert.same({}, ns.Guard.Errors())
    end)
  end)

  describe("FV-rule", function()
    it("ForeverMenu.lua breaks no rule: exactly its two hooks and its two HookScripts, rows in a weak-keyed set", function()
      assert.same({}, rules.checkFile(FILE))
      assert.same({}, rules.hookScript(FILE))
      local f = assert(io.open(FILE, "rb")); local code = rules.lex(f:read("*a")); f:close()
      assert.equals(2, select(2, code:gsub("hooksecurefunc%(", "")))
      assert.truthy(code:find('hooksecurefunc("LFGBrowseSearchEntry_Update", track)', 1, true))
      assert.truthy(code:find('hooksecurefunc(Menu, "PopulateDescription", populated)', 1, true))
      local scripts = {}
      for s in code:gmatch(':HookScript%("(%a+)"') do scripts[#scripts + 1] = s end
      assert.same({ "PreClick", "PostClick" }, scripts)
      assert.truthy(code:find('local hooked = setmetatable({}, { __mode = "k" })', 1, true))
      for _, word in ipairs({ "IsChatLocked", "Paused", "Setting" }) do assert.is_nil(code:find(word, 1, true), word) end
    end)
  end)
end)
