-- GroupFinder, the shared Group Finder core (TASK-027; LFG-001, LFG-005, LFG-006, LFG-009..011,
-- LFG-014, LFG-019; SAFE-009). Noted reads the fake C_LFGList (spec/helpers/lfg_forever.lua,
-- Doc lines cited there); the tooltip is checked against DESIGN.md's tokens
-- (spec/helpers/design.lua, spec/helpers/marker_style.lua), never against Icons or Format.
local design = require("spec.helpers.design")
local layout = require("spec.helpers.layout")
local lfg = require("spec.helpers.lfg_forever")
local secret = require("spec.helpers.secret")
local style = require("spec.helpers.marker_style")
local ui = require("spec.helpers.ui")

local ELLIPSIS = "\226\128\166"
local MEDIA = "Interface\\AddOns\\PlayerCodex\\Media\\"
local DOT = " \194\183 "

local function note(status, comment, class)
  return { name = "x", status = status, comment = comment or "", class = class, created = 1, updated = 1, source = "codex" }
end
local function member(name, isLeader) return { name = name, classFilename = "WARRIOR", level = 60, isLeader = isLeader == true } end
-- A result: the leader first among members, flagged, as the client lists it.
local function result(leader, others, extra)
  local members = { member(leader, true) }
  for _, n in ipairs(others or {}) do members[#members + 1] = type(n) == "table" and n or member(n) end
  local r = { leaderName = leader, numMembers = #members, members = members }
  for k, v in pairs(extra or {}) do r[k] = v end
  return r
end
local function names(list)
  local out = {}
  for i, e in ipairs(list) do out[i] = e.name end
  return out
end

describe("GroupFinder", function()
  local ns, env, fake, F, GF
  local function boot(notes)
    ns, env, fake = ui.load({ db = { version = 1, client = "forever", notes = notes or {} } })
    F = lfg.install(fake, env)
    GF = ns.GroupFinder
  end
  local function lock() fake.changeRestriction(env.Enum.AddOnRestrictionType.PvPMatch, true) end

  describe("GF-paused", function()
    it("is paused while locked, asking nothing of the store", function()
      boot()
      lock()
      local setting = ui.spy(ns.Store, "Setting")
      assert.is_true(GF.Paused())
      assert.equals(0, setting.n)
    end)
    it("is paused with lfgNotes off or missing, and runs with it on", function()
      boot()
      assert.is_false(GF.Paused())
      assert.is_true(ns.Store.SetSetting("lfgNotes", false))
      assert.is_true(GF.Paused())
      ui.spy(ns.Store, "Setting", function() return nil end)
      assert.is_true(GF.Paused())
    end)
  end)

  -- SAFE-009 in the shared core: TASK-028 reuses Noted and FitName, so each asks Paused() first
  -- itself and reads nothing while it is true, whoever calls it.
  describe("GF-lock the shared core pauses itself", function()
    local function reads()
      local out = { ui.spy(ns.Guard, "CanRead"), ui.spy(ns.Store, "Get"), ui.spy(ns.Names, "FromChatSender") }
      return out
    end
    it("Noted gives {} and 0 while locked: no C_LFGList call, no read", function()
      boot({ ["thrallica doomhammer"] = note("negative") })
      F.results[1] = result("Thrallica Doomhammer", { "Trol Llolo" })
      assert.equals(1, #GF.Noted(1)) -- the positive control
      lock()
      local spies, calls = reads(), F.calls
      local vets = fake.secretCalls.canaccessvalue + fake.secretCalls.issecretvalue
      local list, total = GF.Noted(1)
      assert.same({}, list)
      assert.equals(0, total)
      assert.equals(calls, F.calls)
      for _, spy in ipairs(spies) do assert.equals(0, spy.n) end
      assert.equals(vets, fake.secretCalls.canaccessvalue + fake.secretCalls.issecretvalue)
    end)
    it("Noted gives {} and 0 with lfgNotes off", function()
      boot({ ["thrallica doomhammer"] = note("negative") })
      F.results[1] = result("Thrallica Doomhammer", { "Trol Llolo" })
      assert.is_true(ns.Store.SetSetting("lfgNotes", false))
      local calls = F.calls
      local list, total = GF.Noted(1)
      assert.same({}, list)
      assert.equals(0, total)
      assert.equals(calls, F.calls)
    end)
    it("FitName reads and sets nothing of the region while locked, and gives nil", function()
      boot()
      local fs = env.UIParent:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
      fs:SetText("Thrallicaxyz Doomhammerxyz")
      assert.equals(160, GF.FitName(fs, 40, 200)) -- the positive control
      fs.width = nil
      lock()
      local width, set = ui.spy(fs, "GetUnboundedStringWidth"), ui.spy(fs, "SetWidth")
      assert.is_nil(GF.FitName(fs, 40, 200))
      assert.equals(0, width.n + set.n)
      assert.is_nil(fs.width)
    end)
    it("FitName gives nil with lfgNotes off", function()
      boot()
      local fs = env.UIParent:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
      fs:SetText("Thrallicaxyz Doomhammerxyz")
      assert.is_true(ns.Store.SetSetting("lfgNotes", false))
      assert.is_nil(GF.FitName(fs, 40, 200))
      assert.is_nil(fs.width)
    end)
  end)

  describe("GF-noted", function()
    local NOTES = {
      ["thrallica doomhammer"] = note("negative"), ["garrosh hellscream"] = note("positive"),
      ["anduin wrynn"] = note("positive"), ["jaina proudmoore"] = note("neutral"), ["sylvanas windrunner"] = note("negative"),
    }
    it("lists the noted leader and member, leader first, with the total", function()
      boot(NOTES)
      F.results[1] = result("Thrallica Doomhammer", { "Garrosh Hellscream", "Trol Llolo" })
      local list, total = GF.Noted(1)
      assert.same({ "Thrallica Doomhammer", "Garrosh Hellscream" }, names(list))
      assert.equals(2, total)
      assert.same({ "thrallica doomhammer", true }, { list[1].key, list[1].isLeader })
      assert.same({ "garrosh hellscream", false }, { list[2].key, list[2].isLeader })
      assert.is_true(rawequal(ns.Store.Get("garrosh hellscream"), list[2].note))
    end)
    it("RT-gf: lists a member only the guild noted, with the guild's view (1.5.0, TASK-058)", function()
      boot(NOTES)
      ns.Rating.SetGuild({ Status = function(_, k) return k == "trol llolo" and "negative" or nil end,
        Entries = function(_, k) return k == "trol llolo" and { { authorName = "Mirela", status = "negative",
          comment = "ninja", edited = 1, name = "Trol Llolo" } } or {} end })
      F.results[1] = result("Thrallica Doomhammer", { "Garrosh Hellscream", "Trol Llolo" })
      local list, total = GF.Noted(1)
      assert.equals(3, total)
      local trol
      for _, e in ipairs(list) do if e.key == "trol llolo" then trol = e end end
      assert.equals("negative", trol.note.status)
      assert.equals("Mirela: ninja", trol.note.comment)
    end)

    it("keeps a positive leader before a negative member", function()
      boot(NOTES)
      F.results[1] = result("Garrosh Hellscream", { "Sylvanas Windrunner" })
      assert.same({ "Garrosh Hellscream", "Sylvanas Windrunner" }, names((GF.Noted(1))))
    end)
    it("orders members of one severity by name, and a negative before a neutral", function()
      boot(NOTES)
      F.results[1] = result("Trol Llolo", { "Jaina Proudmoore", "Garrosh Hellscream", "Sylvanas Windrunner", "Anduin Wrynn" })
      assert.same({ "Sylvanas Windrunner", "Jaina Proudmoore", "Anduin Wrynn", "Garrosh Hellscream" }, names((GF.Noted(1))))
    end)
    it("counts the leader once: the flagged member and another spelling of the same key", function()
      boot(NOTES)
      F.results[1] = result("Thrallica Doomhammer", { "thrallica-doomhammer", "Garrosh Hellscream" })
      local list, total = GF.Noted(1)
      assert.same({ "Thrallica Doomhammer", "Garrosh Hellscream" }, names(list))
      assert.equals(2, total)
    end)
  end)

  describe("GF-secret", function()
    local NOTES = { ["thrallica doomhammer"] = note("negative"), ["garrosh hellscream"] = note("positive"),
      ["thrallica"] = note("negative") }
    it("gives a secret leader name no entry, vetted", function()
      boot(NOTES)
      local s = secret.new("string")
      F.results[1] = result("x", { "Garrosh Hellscream" })
      F.results[1].leaderName = s
      F.results[1].members[1].name = s
      assert.same({ "Garrosh Hellscream" }, names((GF.Noted(1))))
      assert.is_true(fake.secretCalls.vetted(s))
    end)
    it("gives a secret leader name no entry even when the leader's member row is readable", function()
      boot(NOTES)
      F.results[1] = result("Thrallica Doomhammer", { "Garrosh Hellscream" })
      F.results[1].leaderName = secret.new("string")
      assert.same({ "Garrosh Hellscream" }, names((GF.Noted(1))))
    end)
    it("skips a secret or missing member name, vetted", function()
      boot(NOTES)
      local s = secret.new("string")
      F.results[1] = result("Trol Llolo", { { name = s, isLeader = false }, { isLeader = false }, "Garrosh Hellscream" })
      assert.same({ "Garrosh Hellscream" }, names((GF.Noted(1))))
      assert.is_true(fake.secretCalls.vetted(s))
    end)
    it("gives a first name alone no entry, even with a note under it (LFG-006)", function()
      boot(NOTES)
      F.results[1] = result("Thrallica", { "Garrosh Hellscream" })
      assert.same({ "Garrosh Hellscream" }, names((GF.Noted(1))))
    end)
    for _, id in ipairs({ { "a secret number", secret.new("number") }, { "a secret string", secret.new("string") },
      { "a string", "1" }, { "true", true }, { "nil", nil }, { "a table", {} } }) do
      it("gives " .. id[1] .. " result id an empty list and no C_LFGList call", function()
        boot(NOTES)
        F.results[1] = result("Thrallica Doomhammer")
        local list, total = GF.Noted(id[2])
        assert.same({}, list)
        assert.equals(0, total)
        assert.equals(0, F.calls)
        if secret.is(id[2]) then assert.is_true(fake.secretCalls.vetted(id[2])) end
      end)
    end
    for _, n in ipairs({ { "a secret", secret.new("number") }, { "a string", "3" }, { "nil", nil } }) do
      it("gives " .. n[1] .. " member count an empty list, the leader too, and reads no member", function()
        boot(NOTES)
        F.results[1] = result("Thrallica Doomhammer", { "Garrosh Hellscream" })
        F.results[1].numMembers = n[2]
        assert.same({}, (GF.Noted(1)))
        assert.same({ "GetSearchResultInfo" }, F.callLog)
        if secret.is(n[2]) then assert.is_true(fake.secretCalls.vetted(n[2])) end
      end)
    end
    it("gives a missing result an empty list", function()
      boot(NOTES)
      assert.same({}, (GF.Noted(9)))
      assert.equals(1, F.calls)
    end)
    it("scans at most 40 members of a larger listing", function()
      boot({ ["member forty"] = note("neutral"), ["member fortyone"] = note("negative") })
      local others = {}
      for i = 2, 39 do others[#others + 1] = "Member" .. i .. " Surname" end
      others[#others + 1] = "Member Forty"
      others[#others + 1] = "Member Fortyone"
      F.results[1] = result("Trol Llolo", others)
      assert.same({ "Member Forty" }, names((GF.Noted(1))))
      local reads = 0
      for _, c in ipairs(F.callLog) do if c == "GetSearchResultPlayerInfo" then reads = reads + 1 end end
      assert.equals(40, reads)
    end)
    it("treats an unreadable leader flag as a member, still keyed once", function()
      boot(NOTES)
      local flag = secret.new("boolean")
      F.results[1] = result("Thrallica Doomhammer", { "Garrosh Hellscream" })
      F.results[1].members[1].isLeader = flag
      assert.same({ "Thrallica Doomhammer", "Garrosh Hellscream" }, names((GF.Noted(1))))
      assert.is_true(fake.secretCalls.vetted(flag))
    end)
    it("lists a member whose leader flag is unreadable, vetted", function()
      boot(NOTES)
      local flag = secret.new("boolean")
      F.results[1] = result("Trol Llolo", { "Garrosh Hellscream" })
      F.results[1].members[2].isLeader = flag
      assert.same({ "Garrosh Hellscream" }, names((GF.Noted(1))))
      assert.is_true(fake.secretCalls.vetted(flag))
    end)
  end)

  describe("GF-worst", function()
    it("gives the most severe status, the leader left out when asked", function()
      boot()
      local list = { { isLeader = true, note = note("negative") }, { isLeader = false, note = note("positive") },
        { isLeader = false, note = note("neutral") } }
      assert.equals("neutral", GF.Worst(list, true))
      assert.equals("negative", GF.Worst(list, false))
      list[3].note = note("negative")
      assert.equals("negative", GF.Worst(list, true))
      assert.is_nil(GF.Worst({ list[1] }, true))
      assert.is_nil(GF.Worst({}, false))
    end)
    it("exposes the constants TASK-028 uses", function()
      boot()
      assert.same({ negative = 1, neutral = 2, positive = 3 }, GF.SEVERITY)
      assert.same({ 5, 0.4 }, { GF.MAX_PLAYERS, GF.BUDGET })
    end)
  end)

  describe("GF-tooltip", function()
    local function entry(name, status, comment, class, isLeader)
      return { key = name:lower(), name = name, isLeader = isLeader == true, note = note(status, comment, class) }
    end
    local function fill(list, total)
      local tip = env.GameTooltip
      tip:SetOwner(env.UIParent, "ANCHOR_NONE")
      GF.FillTooltip(tip, list, total or #list)
      return tip.lines
    end
    local function bytes(line) return style.bytes(line[2], line[3], line[4]) end

    it("opens with the logo line in Source Ink", function()
      boot()
      local lines = fill({ entry("Garrosh Hellscream", "positive") })
      assert.equals("|T" .. MEDIA .. "Logo:12|t Player Codex", lines[1][1])
      assert.same({ design.bytes(design.color("source-ink")) }, bytes(lines[1]))
      assert.is_falsy(lines[1].wrap)
    end)

    it("lists 5 of 7, then and 2 more in Warm Muted", function()
      boot()
      local list = {}
      for i = 1, 7 do list[i] = entry("Player" .. i .. " Surname", "neutral") end
      local lines = fill(list, 7)
      assert.equals(1 + 5 * 2 + 1, #lines)
      assert.equals("and 2 more", lines[12][1])
      assert.same({ design.bytes(design.color("muted-warm")) }, bytes(lines[12]))
      assert.equals(1 + 5 * 2, #fill({ list[1], list[2], list[3], list[4], list[5] }, 5))
    end)

    it("line A: the icon, word only without it, and both; the leader tag on the leader's line only", function()
      boot()
      local list = { entry("Thrallica Doomhammer", "negative", "", "WARRIOR", true), entry("Garrosh Hellscream", "positive") }
      for _, mode in ipairs(style.MODES) do
        style.set(ns, mode[2], mode[3])
        local lines = fill(list)
        local icon = mode[2] and style.ICON13.negative or ""
        assert.equals(icon .. "Thrallica Doomhammer" .. DOT .. "leader", lines[2][1], mode[1])
        assert.equals((mode[2] and style.ICON13.positive or "") .. "Garrosh Hellscream", lines[4][1], mode[1])
        assert.is_true(lines[2].wrap == true and lines[4].wrap == true)
        if not mode[2] then assert.is_nil(lines[2][1]:find("|T", 1, true)) end
      end
    end)

    it("line A in the note's class colour, white for an unknown or unreadable class", function()
      boot()
      local lines = fill({ entry("Thrallica Doomhammer", "negative", "", "WARRIOR", true), entry("Garrosh Hellscream", "positive"),
        entry("Jaina Proudmoore", "neutral", "", secret.new("string")) })
      assert.same({ design.bytes(design.color("class-warrior")) }, bytes(lines[2]))
      assert.same({ design.bytes(design.color("highlight-white")) }, bytes(lines[4]))
      assert.same({ design.bytes(design.color("highlight-white")) }, bytes(lines[6]))
    end)

    it("line B: the word in its lifted hue, the separator in Warm Muted, the comment in white", function()
      boot()
      local lines = fill({ entry("Thrallica Doomhammer", "negative", "ninja looted the BoE", nil, true) })
      local want = "Negative|cff" .. design.color("muted-warm") .. DOT .. "|r|cff" .. design.color("highlight-white")
        .. "ninja looted the BoE|r"
      assert.equals(want, lines[3][1])
      assert.same(style.BYTES.negative, bytes(lines[3]))
      assert.is_true(lines[3].wrap)
      assert.equals("Positive", fill({ entry("Garrosh Hellscream", "positive", "   ") })[3][1]) -- blank: the word alone
    end)

    it("cuts a 300-character comment to 2 lines of 40 columns with …, then escapes it", function()
      boot()
      local comment = ("abcd "):rep(60)
      local lines = fill({ entry("Garrosh Hellscream", "positive", comment) })
      local cut = ("abcd "):rep(15) .. "abcd" .. ELLIPSIS
      assert.is_truthy(lines[3][1]:find("|cffffffff" .. cut .. "|r", 1, true))
      lines = fill({ entry("Bad|Name Surname", "positive", "a|cff00ff00b|r") })
      assert.equals(style.ICON13.positive .. "Bad||Name Surname", lines[2][1])
      assert.is_truthy(lines[3][1]:find("a||cff00ff00b||r", 1, true))
    end)

    it("shows a custom word escaped on line B", function()
      boot()
      style.set(ns, true, true)
      style.custom(ns, { positive = "|cffNinja", neutral = "", negative = "" })
      local lines = fill({ entry("Garrosh Hellscream", "positive") })
      assert.equals("||cffNinja", lines[3][1])
    end)

    it("stays within 268: no unwrapped line wider, no word wider in a wrapped one", function()
      boot()
      local list = {}
      for i = 1, 7 do list[i] = entry("Thrallicaxyz Doomhammerxyz", "negative", ("ninja looted "):rep(30), nil, i == 1) end
      fill(list, 7)
      local width, problems = layout.tooltip(fake, 268)
      assert.same({}, problems)
      assert.is_true(width <= 268)
    end)
  end)

  describe("GF-fit", function()
    local function region(s)
      local fs = env.UIParent:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
      fs:SetText(s)
      return fs
    end
    it("keeps a short name whole and its width unset", function()
      boot()
      local fs = region("Trol Llolo")
      local w = fs:GetUnboundedStringWidth()
      assert.equals(w, GF.FitName(fs, 40, 200))
      assert.is_nil(fs.width)
    end)
    it("gives a long name the room less the slot", function()
      boot()
      local fs = region("Thrallicaxyz Doomhammerxyz")
      assert.equals(160, GF.FitName(fs, 40, 200))
      assert.equals(160, fs.width)
    end)
    it("never gives a negative width for a slot wider than the room", function()
      boot()
      local fs = region("Thrallica Doomhammer")
      local w = GF.FitName(fs, 250, 200)
      assert.equals(1, w) -- 0 would mean "as wide as the text" (Browse.lua:623)
      assert.equals(1, fs.width)
    end)
    it("gives nil and sets nothing for an unreadable text width, vetted", function()
      boot()
      local fs = region("Thrallica Doomhammer")
      local s = secret.new("number")
      fs.GetUnboundedStringWidth = function() return s end
      assert.is_nil(GF.FitName(fs, 40, 200))
      assert.is_nil(fs.width)
      assert.is_true(fake.secretCalls.vetted(s))
    end)
  end)
end)
