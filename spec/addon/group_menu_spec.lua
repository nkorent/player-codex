-- The Group Finder's right-click entries (TASK-033; LFG-026..037, MENU-002/003/006/007/008,
-- MARK-021, SAFE-009, NFR-004; DR-014 amended): GroupMenu (names, entries, the submenu) and
-- RetailMenu (Retail's two LFG menu tags). Menus open the way the client builds them: the Retail
-- LFGList fake (spec/helpers/lfg_retail.lua) runs Blizzard's generator, then the tag's ModifyMenu
-- callbacks (spec/helpers/apis.lua); fake.renderMenu, hoverMenu and clickMenu draw, hover and
-- pick an element. Expected text is written out here, not read from the addon. Loads the core,
-- Menu, GroupMenu, RetailMenu and the UI files the note flow uses, unless a group says otherwise.
local contained = require("spec.helpers.contained")
local design = require("spec.helpers.design")
local lfg = require("spec.helpers.lfg_retail")
local rules = require("spec.helpers.static_rules")
local secret = require("spec.helpers.secret")
local style = require("spec.helpers.marker_style")
local ui = require("spec.helpers.ui")

local MEDIA = "Interface\\AddOns\\PlayerCodex\\Media\\Status-"
local HIDDEN = "Not available during this match. The player's name is hidden by Blizzard until the match ends."
local PARTIAL = "Full name unavailable here. Player Codex needs the full first and last name."
local DOT = " \194\183 "
local RETAILMENU = "PlayerCodex/Integrations/GroupFinder/RetailMenu.lua"

local FILES = ui.filesBefore("Core/Init.lua")
for _, f in ipairs({ "Core/Init.lua", "Integrations/Menu.lua", "Integrations/GroupFinder/GroupMenu.lua",
  "Integrations/GroupFinder/RetailMenu.lua", "Integrations/WhoCheck.lua" }) do FILES[#FILES + 1] = f end
for _, f in ipairs(ui.FILES) do
  -- TASK-051: the rate line and card hang off Integrations/Group.lua, no part of the note flow
  if f:match("^UI/") and f ~= "UI/ListWindow.lua" and not f:match("^UI/Rate") then FILES[#FILES + 1] = f end
end

local function note(status) return { name = "x", status = status, comment = "", created = 1, updated = 1, source = "codex" } end
-- The player is Arthas (Retail: of Argent Dawn, the fake's realm; Forever: Arthas Menethil).
local NOTES = {
  retail = { ["thrallica-silvermoon"] = note("negative"), ["garrosh-argentdawn"] = note("positive") },
  forever = { ["thrallica doomhammer"] = note("negative") },
}
local function token(name) return { design.bytes(design.color(name)) } end
local function colored(status, word) return "|cff" .. style.HEX[status] .. word .. "|r" end

describe("GroupMenu", function()
  local ns, env, fake, F

  local function load(c, opts)
    opts = opts or {}
    ns, env, fake = ui.load({ client = c or "retail", files = opts.files or FILES, login = opts.login,
      db = { version = 1, client = c or "retail", notes = NOTES[c or "retail"] } })
    F = lfg.install(fake, env)
    F.load()
    fake.flush()
  end
  -- A listing: the leader (listed again as member 1, flagged), then the others.
  local function listing(leader, others, extra)
    local members = { { name = leader, classFilename = "WARRIOR", isLeader = true } }
    for _, n in ipairs(others or {}) do members[#members + 1] = { name = n, classFilename = "MAGE", isLeader = false } end
    local r = { name = "Chill keys", leaderName = leader, numMembers = #members, members = members }
    for k, v in pairs(extra or {}) do r[k] = v end
    return r
  end
  -- What Add put after the elements a root already had.
  local function ours(root)
    local out = {}
    for i = #(root.stock or {}) + 1, #root.elements do out[#out + 1] = root.elements[i] end
    return out
  end
  local function texts(list)
    local out = {}
    for i, e in ipairs(list) do out[i] = e.text end
    return out
  end
  local function bare() return fake.openMenu("MENU_TEST", nil, nil) end
  local function hover(e)
    fake.hoverMenu(e)
    local out = {}
    for i, line in ipairs(fake.tooltip.lines) do out[i] = line[1] end
    return out
  end
  local function pack(...) return { n = select("#", ...), ... } end

  -------------------------------------------------------------------------
  describe("GM-names", function()
    before_each(function() load() end)

    it("lists the leader, then member 1..numMembers in order; the leader's repeat stays (Add keeps one)", function()
      F.results[1] = listing("Thrallica-Silvermoon", { "Garrosh", "Jaina-Silvermoon" })
      assert.same({ { name = "Thrallica-Silvermoon", leader = true }, { name = "Thrallica-Silvermoon", leader = false },
        { name = "Garrosh", leader = false }, { name = "Jaina-Silvermoon", leader = false } }, ns.GroupMenu.Names(1))
      assert.same({ "GetSearchResultInfo", "GetSearchResultPlayerInfo", "GetSearchResultPlayerInfo",
        "GetSearchResultPlayerInfo" }, F.callLog)
    end)

    it("reads at most MAX_NAMES (40) members", function()
      local others = {}
      for i = 1, 44 do others[i] = "Member" .. i end
      F.results[1] = listing("Thrallica-Silvermoon", others)
      assert.equals(40, ns.GroupMenu.MAX_NAMES)
      local names = ns.GroupMenu.Names(1)
      assert.equals(41, #names)
      assert.equals("Member39", names[41].name)
      assert.equals(41, F.calls)
    end)

    it("drops a nil name (no leader before sign-up, a member the API names not) and keeps an unreadable one", function()
      local s = secret.new("string")
      F.results[1] = listing(nil, { s, "Garrosh" })
      F.results[1].members[1].name = nil
      F.results[1].numMembers = 4 -- member 4 the API does not return (MayReturnNothing)
      local names = ns.GroupMenu.Names(1)
      assert.equals(2, #names)
      assert.is_true(rawequal(s, names[1].name))
      assert.is_false(names[1].leader)
      assert.same({ name = "Garrosh", leader = false }, names[2])
      assert.is_true(fake.secretCalls.vetted(s))
    end)

    for _, c in ipairs({ { "a secret id", function() return secret.new("number") end }, { "a string id", function() return "1" end },
      { "nil", function() return nil end } }) do
      it("gives {} for " .. c[1] .. " with no C_LFGList call", function()
        F.results[1] = listing("Thrallica-Silvermoon")
        local id = c[2]()
        assert.same({}, ns.GroupMenu.Names(id))
        assert.equals(0, F.calls)
        if secret.is(id) then assert.is_true(fake.secretCalls.vetted(id)) end
      end)
    end

    it("gives {} for a missing result after one call", function()
      assert.same({}, ns.GroupMenu.Names(9))
      assert.same({ "GetSearchResultInfo" }, F.callLog)
    end)

    it("gives {} for a secret result table, vetted before any use", function()
      local info = secret.new("table")
      F.results[1] = info
      assert.same({}, ns.GroupMenu.Names(1))
      assert.same({ "GetSearchResultInfo" }, F.callLog)
      assert.is_true(fake.secretCalls.vetted(info))
    end)

    it("skips a secret member table, keeps the others, and vets it", function()
      local member = secret.new("table")
      F.results[1] = listing("Thrallica-Silvermoon", { "Garrosh", "Jaina-Silvermoon" })
      F.results[1].members[3] = member
      assert.same({ { name = "Thrallica-Silvermoon", leader = true }, { name = "Thrallica-Silvermoon", leader = false },
        { name = "Garrosh", leader = false } }, ns.GroupMenu.Names(1))
      assert.same({ "GetSearchResultInfo", "GetSearchResultPlayerInfo", "GetSearchResultPlayerInfo",
        "GetSearchResultPlayerInfo" }, F.callLog)
      assert.is_true(fake.secretCalls.vetted(member))
    end)

    it("gives the leader alone for a secret or odd numMembers", function()
      for _, n in ipairs({ secret.new("number"), "2" }) do
        F.results[1] = listing("Thrallica-Silvermoon", { "Garrosh" })
        F.results[1].numMembers = n
        F.calls, F.callLog = 0, {}
        assert.same({ { name = "Thrallica-Silvermoon", leader = true } }, ns.GroupMenu.Names(1))
        assert.same({ "GetSearchResultInfo" }, F.callLog)
        if secret.is(n) then assert.is_true(fake.secretCalls.vetted(n)) end
      end
    end)
  end)

  -------------------------------------------------------------------------
  describe("GM-one", function()
    before_each(function() load() end)

    it("one name: a divider and a single Codex Note that opens the window with the name", function()
      local window = ui.spy(ns.NoteWindow, "Open")
      local root = bare()
      assert.equals(1, ns.GroupMenu.Add(root, { { name = "Jaina-Silvermoon", leader = false } }))
      local added = ours(root)
      assert.same({ "divider", "button" }, { added[1].kind, added[2].kind })
      assert.equals("Codex Note", added[2].text)
      assert.same({}, added[2].elements)
      assert.is_false(added[2]:CanOpenSubmenu())
      assert.is_true(fake.clickMenu(added[2]))
      assert.equals(1, window.n)
      assert.same({ "jaina-silvermoon", { name = "Jaina-Silvermoon" } }, { window.calls[1][1], window.calls[1][2] })
    end)

    it("one noted name: Edit Codex Note with the 13-unit icon and, while the word shows, the word", function()
      local root = bare()
      ns.GroupMenu.Add(root, { { name = "Thrallica-Silvermoon", leader = true } })
      local e = ours(root)[2]
      assert.equals("Edit Codex Note", e.text)
      local regions = { fake.renderMenu(e):GetRegions() }
      assert.equals(MEDIA .. "Negative", regions[2]:GetTexture())
      assert.same({ 13, 13 }, { regions[2]:GetSize() })
      style.set(ns, true, true)
      root = bare()
      ns.GroupMenu.Add(root, { { name = "Thrallica-Silvermoon", leader = true } })
      assert.equals("Edit Codex Note " .. colored("negative", "Bad"), ours(root)[2].text)
    end)

    it("the leader twice is one name: one entry, no submenu", function()
      local root = bare()
      assert.equals(1, ns.GroupMenu.Add(root, { { name = "Thrallica-Silvermoon", leader = true },
        { name = "thrallica-silvermoon", leader = false } }))
      assert.same({ "", "Edit Codex Note" }, { ours(root)[1].text or "", ours(root)[2].text })
    end)
  end)

  -------------------------------------------------------------------------
  describe("GM-many", function()
    before_each(function() load() end)

    it("a divider, a Codex Note parent that opens a submenu, and one child per name: leader first, then listing order", function()
      local window = ui.spy(ns.NoteWindow, "Open")
      local root = bare()
      local names = { { name = "Garrosh", leader = false }, { name = "Jaina-Silvermoon", leader = false },
        { name = "Thrallica-Silvermoon", leader = true } }
      assert.equals(3, ns.GroupMenu.Add(root, names))
      local added = ours(root)
      assert.equals(2, #added)
      assert.equals("divider", added[1].kind)
      local parent = added[2]
      assert.equals("Codex Note", parent.text)
      assert.is_true(parent:IsEnabled())
      assert.is_nil(parent.responder)
      assert.is_true(parent:CanOpenSubmenu())
      assert.is_false(fake.clickMenu(parent)) -- a submenu root never closes the menu
      assert.is_nil(root.closed)
      assert.same({ "Thrallica-Silvermoon" .. DOT .. "leader", "Garrosh-ArgentDawn", "Jaina-Silvermoon" }, texts(parent.elements))
      assert.is_true(fake.clickMenu(parent.elements[2]))
      assert.same({ "garrosh-argentdawn", { name = "Garrosh-ArgentDawn" } }, { window.calls[1][1], window.calls[1][2] })
    end)

    it("a repeat that is the leader keeps the flag: that name comes first, marked", function()
      local root = bare()
      assert.equals(2, ns.GroupMenu.Add(root, { { name = "Garrosh", leader = false }, { name = "Thrallica-Silvermoon", leader = false },
        { name = "thrallica-silvermoon", leader = true } }))
      assert.same({ "Thrallica-Silvermoon" .. DOT .. "leader", "Garrosh-ArgentDawn" }, texts(ours(root)[2].elements))
    end)

    it("noted children carry their marker: the 13-unit icon while it shows, the word after the name while it shows", function()
      style.set(ns, true, true)
      local root = bare()
      ns.GroupMenu.Add(root, { { name = "Thrallica-Silvermoon", leader = true }, { name = "Garrosh", leader = false },
        { name = "Jaina-Silvermoon", leader = false } })
      local kids = ours(root)[2].elements
      assert.equals("Thrallica-Silvermoon" .. DOT .. "leader " .. colored("negative", "Bad"), kids[1].text)
      assert.equals("Garrosh-ArgentDawn " .. colored("positive", "Good"), kids[2].text)
      assert.equals("Jaina-Silvermoon", kids[3].text)
      assert.same({}, kids[3].initializers)
      local icon = select(2, fake.renderMenu(kids[1]):GetRegions())
      assert.equals(MEDIA .. "Negative", icon:GetTexture())
      assert.same({ ns.Icons.SIZES.tooltip, ns.Icons.SIZES.tooltip }, { icon:GetSize() })
      style.set(ns, false, true)
      root = bare()
      ns.GroupMenu.Add(root, { { name = "Thrallica-Silvermoon", leader = true }, { name = "Garrosh", leader = false } })
      assert.same({}, ours(root)[2].elements[1].initializers)
    end)

    it("names are escaped: a | shows as text; the name in Highlight White, disabled entries in Disabled Grey", function()
      local root = bare()
      local s = secret.new("string")
      ns.GroupMenu.Add(root, { { name = "Jai|cffff0000na-Silvermoon", leader = false }, { name = "Garrosh", leader = false },
        { name = s, leader = false } })
      local kids = ours(root)[2].elements
      assert.equals("Jai||cffff0000na-Silvermoon", kids[1].text)
      local white, grey = fake.renderMenu(kids[2]).fontString, fake.renderMenu(kids[3]).fontString
      assert.same(token("highlight-white"), style.bytes(white:GetTextColor()))
      assert.same(token("disabled-grey"), style.bytes(grey:GetTextColor()))
      assert.is_nil(kids[2].text:find("|c", 1, true))
      assert.is_nil(kids[3].text:find("|c", 1, true))
    end)
  end)

  -------------------------------------------------------------------------
  describe("GM-secret", function()
    before_each(function() load() end)

    it("three unreadable names collapse into one disabled Hidden names entry, last, with the hidden-name reason", function()
      local window = ui.spy(ns.NoteWindow, "Open")
      local s1, s2, s3 = secret.new("string"), secret.new("string"), secret.new("string")
      local root = bare()
      assert.equals(3, ns.GroupMenu.Add(root, { { name = s1, leader = true }, { name = "Garrosh", leader = false },
        { name = s2, leader = false }, { name = "Jaina-Silvermoon", leader = false }, { name = s3, leader = false } }))
      local kids = ours(root)[2].elements
      assert.same({ "Garrosh-ArgentDawn", "Jaina-Silvermoon", "Hidden names" }, texts(kids))
      assert.is_false(kids[3]:IsEnabled())
      assert.is_nil(kids[3].responder)
      assert.same({ "Hidden names", HIDDEN }, hover(kids[3]))
      assert.is_false(fake.clickMenu(kids[3]))
      assert.equals(0, window.n)
      for _, s in ipairs({ s1, s2, s3 }) do assert.is_true(fake.secretCalls.vetted(s)) end
      assert.same({}, env.errors)
    end)

    it("only unreadable names: a single disabled Codex Note with the hidden-name reason", function()
      local root = bare()
      assert.equals(1, ns.GroupMenu.Add(root, { { name = secret.new("string"), leader = true },
        { name = secret.new("string"), leader = false } }))
      local e = ours(root)[2]
      assert.equals("Codex Note", e.text)
      assert.is_false(e:IsEnabled())
      assert.same({ "Codex Note", HIDDEN }, hover(e))
    end)
  end)

  -------------------------------------------------------------------------
  describe("GM-self", function()
    before_each(function() load() end)

    it("the player's own name gives no entry; a menu left with none gets nothing, not even the divider", function()
      local root = bare()
      local before = #root.elements
      assert.equals(0, ns.GroupMenu.Add(root, { { name = "Arthas", leader = true }, { name = "Arthas-ArgentDawn", leader = false },
        { name = "", leader = false }, { name = 7, leader = false } }))
      assert.equals(before, #root.elements)
      assert.equals(1, ns.GroupMenu.Add(root, { { name = "Arthas", leader = true }, { name = "Jaina-Silvermoon", leader = false } }))
      assert.equals("Codex Note", root.elements[#root.elements].text)
    end)
  end)

  -------------------------------------------------------------------------
  describe("GM-forever-surname", function()
    it("a first name alone gives a disabled child with the full-name reason, its name escaped; once per name", function()
      load("forever")
      local root = bare()
      assert.equals(3, ns.GroupMenu.Add(root, { { name = "Thrallica", leader = true }, { name = "Thrallica", leader = false },
        { name = "Garrosh", leader = false }, { name = "Thrallica Doomhammer", leader = false } }))
      local kids = ours(root)[2].elements
      assert.same({ "Thrallica" .. DOT .. "leader", "Garrosh", "Thrallica Doomhammer" }, texts(kids))
      assert.is_false(kids[1]:IsEnabled())
      assert.same({ "Thrallica" .. DOT .. "leader", PARTIAL }, hover(kids[1]))
      assert.is_false(kids[2]:IsEnabled())
      assert.is_true(kids[3]:IsEnabled())
      root = bare()
      ns.GroupMenu.Add(root, { { name = "Thrallica", leader = true } })
      assert.same({ "Codex Note", PARTIAL }, hover(ours(root)[2]))
    end)
  end)

  -------------------------------------------------------------------------
  describe("GM-locked and GM-toggle", function()
    before_each(function() load() end)

    it("GM-locked while chat is locked the entries are still added and every value is still vetted", function()
      fake.changeRestriction(env.Enum.AddOnRestrictionType.PvPMatch, true)
      fake.flush()
      assert.is_true(ns.Guard.IsChatLocked())
      local s = secret.new("string")
      F.results[1] = listing("Thrallica-Silvermoon", { s, "Garrosh" })
      local root = F.searchMenu(F.row(1))
      assert.same({ "Thrallica-Silvermoon" .. DOT .. "leader", "Garrosh-ArgentDawn", "Hidden names" }, texts(ours(root)[2].elements))
      assert.is_true(fake.secretCalls.vetted(s))
    end)

    it("GM-locked the applicant's entry too", function()
      fake.changeRestriction(env.Enum.AddOnRestrictionType.PvPMatch, true)
      fake.flush()
      F.applicants[3] = { members = { { name = "Thrallica-Silvermoon" } } }
      assert.equals("Edit Codex Note", ours(F.applicantMenu(F.applicant(3).Members[1]))[2].text)
    end)

    it("GM-toggle with lfgNotes off the entries are still added", function()
      assert.is_true(ns.Store.SetSetting("lfgNotes", false))
      F.results[1] = listing("Thrallica-Silvermoon")
      assert.equals("Edit Codex Note", ours(F.searchMenu(F.row(1)))[2].text)
    end)
  end)

  -------------------------------------------------------------------------
  describe("GM-search", function()
    before_each(function() load() end)

    it("registers through Init: one wrapped callback for each of the two tags at PLAYER_LOGIN", function()
      load("retail", { login = false })
      assert.is_nil(fake.menuCallbacks.MENU_LFG_FRAME_SEARCH_ENTRY)
      fake.fire("ADDON_LOADED", "PlayerCodex", false)
      fake.fire("PLAYER_LOGIN")
      local tags = {}
      for _, call in ipairs(fake.apiCalls) do
        if call[1] == "Menu.ModifyMenu" and call[2]:match("^MENU_LFG") then
          tags[#tags + 1] = call[2]
          assert.is_true(ns.Guard.IsWrapped(call[3]))
        end
      end
      assert.same({ "MENU_LFG_FRAME_SEARCH_ENTRY", "MENU_LFG_FRAME_MEMBER_APPLY" }, tags)
    end)

    it("Blizzard's entries stay as they were, in order; ours come after a divider at the end", function()
      F.results[1] = listing("Thrallica-Silvermoon", { "Garrosh" })
      local root = F.searchMenu(F.row(1))
      assert.equals(4, #root.stock)
      for i, s in ipairs(root.stock) do
        assert.is_true(rawequal(s[1], root.elements[i]))
        for k, v in pairs(s[2]) do
          if k ~= "initializers" then assert.is_true(rawequal(v, s[1][k]), k) end
        end
      end
      local added = ours(root)
      assert.same({ "divider", "button" }, { added[1].kind, added[2].kind })
      assert.same({ "Thrallica-Silvermoon" .. DOT .. "leader", "Garrosh-ArgentDawn" }, texts(added[2].elements))
    end)

    it("no leader before sign-up and no member names: Blizzard's Whisper is disabled and we add nothing", function()
      F.results[1] = listing(nil, { nil })
      local root = F.searchMenu(F.row(1))
      assert.is_false(root.stock[2][1]:IsEnabled())
      assert.same({}, ours(root))
    end)

    it("a secret or odd resultID on the owner, or an owner that is no table, adds nothing and never errors", function()
      local cb = fake.menuCallbacks
      for _, owner in ipairs({ { resultID = secret.new("number") }, { resultID = "1" }, secret.new("string"), 5 }) do
        local root = fake.openMenu("MENU_LFG_FRAME_SEARCH_ENTRY", owner, nil)
        assert.same({}, root.elements)
        if secret.is(owner) then assert.is_true(fake.secretCalls.vetted(owner)) end
        if type(owner) == "table" and secret.is(owner.resultID) then assert.is_true(fake.secretCalls.vetted(owner.resultID)) end
      end
      assert.equals(0, F.calls)
      assert.is_table(cb)
      assert.same({}, env.errors)
    end)
  end)

  -------------------------------------------------------------------------
  describe("GM-applicant", function()
    before_each(function() load() end)

    it("one Codex Note for GetApplicantMemberInfo's name after Blizzard's entries; Edit Codex Note when noted", function()
      F.applicants[3] = { members = { { name = "Jaina-Silvermoon" }, { name = "Thrallica-Silvermoon" } } }
      local button = F.applicant(3)
      local root = F.applicantMenu(button.Members[1])
      assert.equals(4, #root.stock)
      local added = ours(root)
      assert.same({ "divider", "button" }, { added[1].kind, added[2].kind })
      assert.equals("Codex Note", added[2].text)
      assert.same({ "GetApplicantMemberInfo" }, F.callLog)
      assert.equals("Edit Codex Note", ours(F.applicantMenu(button.Members[2]))[2].text)
    end)

    it("a secret name: the disabled Codex Note with the hidden-name reason", function()
      local s = secret.new("string")
      F.applicants[3] = { members = { { name = s } } }
      local root = F.applicantMenu(F.applicant(3).Members[1])
      local e = ours(root)[2]
      assert.is_false(e:IsEnabled())
      assert.same({ "Codex Note", HIDDEN }, hover(e))
      assert.is_true(fake.secretCalls.vetted(s))
    end)

    it("a secret or odd applicantID or memberIdx adds nothing and asks nothing, never an error", function()
      F.applicants[3] = { members = { { name = "Jaina-Silvermoon" } } }
      local button = F.applicant(3)
      local member = button.Members[1]
      for _, c in ipairs({ { secret.new("number"), 1 }, { 3, secret.new("number") }, { "3", 1 }, { 3, "1" } }) do
        button.applicantID, member.memberIdx = c[1], c[2]
        local root = fake.openMenu("MENU_LFG_FRAME_MEMBER_APPLY", member, nil)
        assert.same({}, root.elements)
        for _, v in ipairs(c) do if secret.is(v) then assert.is_true(fake.secretCalls.vetted(v)) end end
      end
      assert.equals(0, F.calls)
      assert.same({}, env.errors)
    end)

    it("an owner, or an owner's parent, that is no readable table adds nothing, never an error", function()
      for _, owner in ipairs({ 5, "x", secret.new("string") }) do
        assert.same({}, fake.openMenu("MENU_LFG_FRAME_MEMBER_APPLY", owner, nil).elements)
        if secret.is(owner) then assert.is_true(fake.secretCalls.vetted(owner)) end
      end
      for _, parent in ipairs({ 7, "x", secret.new("string") }) do
        local member = { memberIdx = 1, GetParent = function() return parent end }
        assert.same({}, fake.openMenu("MENU_LFG_FRAME_MEMBER_APPLY", member, nil).elements)
        if secret.is(parent) then assert.is_true(fake.secretCalls.vetted(parent)) end
      end
      assert.equals(0, F.calls)
      assert.same({}, env.errors)
      assert.same({}, ns.Guard.Errors())
    end)

    it("no name: nothing", function()
      F.applicants[3] = { members = { {} } }
      assert.same({}, ours(F.applicantMenu(F.applicant(3).Members[1])))
    end)
  end)

  -------------------------------------------------------------------------
  describe("GM-rule", function()
    it("the real files pass the menu rule; at runtime ModifyMenu gets exactly the 18 unit tags and the two LFG tags", function()
      for _, path in ipairs({ "PlayerCodex/Integrations/Menu.lua", RETAILMENU }) do
        local out = {}
        for _, v in ipairs(rules.checkFile(path)) do out[#out + 1] = v.rule end
        assert.same({}, out, path)
      end
      local ns2, _, fake2 = ui.load({ client = "retail" })
      local tags = {}
      for _, call in ipairs(fake2.apiCalls) do
        if call[1] == "Menu.ModifyMenu" then tags[#tags + 1] = call[2] end
      end
      local want = {}
      for _, t in ipairs(ns2.MenuEntry.TAGS) do want[#want + 1] = "MENU_UNIT_" .. t end
      want[#want + 1] = "MENU_LFG_FRAME_SEARCH_ENTRY"
      want[#want + 1] = "MENU_LFG_FRAME_MEMBER_APPLY"
      assert.same(want, tags)
    end)
  end)

  -------------------------------------------------------------------------
  describe("GM-boot", function()
    it("the whole TOC loads in order; the search menu adds the entry and its click finds the note window", function()
      ns, env, fake = ui.load({ client = "retail", db = { version = 1, client = "retail", notes = NOTES.retail } })
      F = lfg.install(fake, env)
      F.load()
      fake.flush()
      F.results[1] = listing("Thrallica-Silvermoon")
      local e = ours(F.searchMenu(F.row(1)))[2]
      assert.equals("Edit Codex Note", e.text)
      assert.is_true(fake.clickMenu(e))
      assert.is_true(fake.named("PlayerCodexNoteWindow"):IsShown())
      assert.same({}, env.errors)
    end)
  end)

  describe("GM-fail", function()
    before_each(function() load() end)
    for _, dep in ipairs({ { "Names", "Key" }, { "Format", "Escape" }, { "Store", "Get" } }) do
      it("a failing " .. dep[1] .. "." .. dep[2] .. " while resolving adds nothing, not even the divider", function()
        F.results[1] = listing("Thrallica-Silvermoon", { "Garrosh" })
        local row, root = F.row(1), nil
        contained.assert_contained(function() root = F.searchMenu(row) end,
          { ns = ns, env = env, fail = { { ns[dep[1]], dep[2] } } })
        assert.same({}, ours(root))
      end)
    end
  end)

  it("Add returns the count it added and nothing else", function()
    load()
    local r = pack(ns.GroupMenu.Add(bare(), { { name = "Garrosh", leader = false } }))
    assert.same({ n = 1, 1 }, r)
  end)
end)
