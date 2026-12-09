-- The Group Finder on Retail (TASK-028; LFG-001..014, LFG-022..025; MARK-018/023/024; SAFE-009;
-- DATA-012; DR-014). Driven through the fake Blizzard_GroupFinder LFGList (spec/helpers/
-- lfg_retail.lua): rows, tooltips and applicants update and hover as Blizzard's code does, and
-- our hooks run through the client's hooksecurefunc and HookScript. Positions come from fake.rect.
local addon = require("spec.helpers.addon")
local lfg = require("spec.helpers.lfg_retail")
local secret = require("spec.helpers.secret")
local style = require("spec.helpers.marker_style")
local ui = require("spec.helpers.ui")

local EPS = 1e-6
local MEDIA = "Interface\\AddOns\\PlayerCodex\\Media\\"
local LONG = "Chill M+ keys, no leavers, all welcome, be nice" -- past 176 in GameFontNormal
local DOT = " \194\183 "

local function note(status, comment)
  return { name = "x", status = status, comment = comment or "", created = 1, updated = 1, source = "codex" }
end
-- The player's realm is the fake's "Argent Dawn": a realm-less name keys "<name>-argentdawn".
local NOTES = {
  ["thrallica-silvermoon"] = note("negative", "ninja looted the BoE"), ["garrosh-argentdawn"] = note("positive", "great healer"),
  ["jaina-silvermoon"] = note("neutral", "quiet"),
}
-- A listing: the leader first, flagged; a false member has no name (Retail may give none).
local function listing(title, leader, others, extra)
  local members = { { name = leader, classFilename = "WARRIOR", isLeader = true } }
  for _, n in ipairs(others or {}) do members[#members + 1] = { name = n or nil, classFilename = "MAGE", isLeader = false } end
  local r = { name = title, leaderName = leader, numMembers = #members, members = members }
  for k, v in pairs(extra or {}) do r[k] = v end
  return r
end

local function left(fake, w) return (fake.rect(w)) end
local function right(fake, w) return select(3, fake.rect(w)) end
local function middle(fake, w) local _, b, _, t = fake.rect(w); return (b + t) / 2 end
local function point(r, i) local p, rel, rp, x, y = r:GetPoint(i or 1); return { p, rel, rp, x, y } end
local function near(a, b) return math.abs(a - b) < EPS end

describe("Group Finder on Retail", function()
  local ns, env, fake, F
  local function boot(opts)
    opts = opts or {}
    ns, env, fake = ui.load({ client = "retail", db = { version = 1, client = "retail", notes = opts.notes or NOTES },
      locale = opts.locale })
    F = lfg.install(fake, env)
    F.load()
    fake.flush()
  end
  local function T() return env.Enum.AddOnRestrictionType end
  local function lock() fake.changeRestriction(T().PvPMatch, true) end
  local function unlock() fake.changeRestriction(T().PvPMatch, false); fake.flush() end
  local function hookOf(name)
    for _, h in ipairs(fake.hooks) do if h.name == name then return h.hook end end
  end
  -- Our slot's regions on a frame: they come after the regions Blizzard's template made.
  local function slot(frame, before)
    local all = { frame:GetRegions() }
    return { tex = all[before + 1], text = all[before + 2], n = #all - before }
  end
  local function rowSlot(row) return slot(row, lfg.ROW_REGIONS) end
  local function memberSlot(m) return slot(m, lfg.MEMBER_REGIONS) end
  local function shown(s) return s.n > 0 and (s.tex:IsShown() or s.text:IsShown()) end
  local function texts(tip)
    local out = {}
    for i, l in ipairs(tip.lines) do out[i] = l[1] end
    return out
  end
  local function blocks(tip)
    local n = 0
    for _, l in ipairs(tip.lines) do if l.right == ns.L["Player Codex"] then n = n + 1 end end
    return n
  end
  local function showsAt(tip)
    local at, show = {}, tip.Show
    tip.Show = function(self) at[#at + 1] = #self.lines; return show(self) end
    return at
  end

  describe("RR search rows", function()
    it("RR-title a noted leader: the slot right after the title at 13, the title's anchor and width kept", function()
      boot()
      F.results[1] = listing("Chill keys", "Thrallica-Silvermoon")
      local row = F.row(1)
      local s = rowSlot(row)
      assert.is_true(s.tex:IsShown())
      assert.equals(MEDIA .. "Status-Negative", s.tex:GetTexture())
      assert.equals(13, ns.Icons.SIZES.tooltip)
      assert.same({ 13, 13 }, { s.tex:GetSize() })
      assert.same({ "LEFT", row.Name, "RIGHT", 4, 0 }, point(s.tex))
      assert.is_true(near(left(fake, s.tex), right(fake, row.Name) + 4))
      assert.is_true(near(middle(fake, s.tex), middle(fake, row.Name)))
      assert.same({ "TOPLEFT", row, "TOPLEFT", 10, -6 }, point(row.Name))
      assert.same({ "TOPLEFT", row.Name, "BOTTOMLEFT", 0, 0 }, point(row.ActivityName))
      assert.equals(0, row.Name.width) -- a short title keeps its width: as wide as its text
    end)

    it("RR-title a long title shrinks so title and slot end at the cap; the lines under it stay; again changes nothing", function()
      boot()
      F.results[1] = listing(LONG, "Thrallica-Silvermoon")
      assert.is_true(ns.Store.SetSetting("lfgNotes", false))
      local row = F.row(1)
      local under = { fake.rect(row.ActivityName) } -- where Blizzard put the line under the title
      assert.is_true(ns.Store.SetSetting("lfgNotes", true))
      F.update(row)
      local s = rowSlot(row)
      assert.same(under, { fake.rect(row.ActivityName) })
      assert.equals(176 - 4 - 13, row.Name.width)
      assert.is_true(right(fake, s.tex) <= left(fake, row) + 10 + 176 + EPS)
      assert.is_true(near(right(fake, s.tex), left(fake, row) + 10 + 176))
      hookOf("LFGListSearchEntry_Update")(row)
      hookOf("LFGListSearchEntry_Update")(row)
      assert.equals(176 - 4 - 13, row.Name.width)
      assert.same({ "TOPLEFT", row, "TOPLEFT", 10, -6 }, point(row.Name))
      assert.equals(2, s.n) -- no second slot
    end)

    it("RR-title with voice chat the slot follows the voice icon, on the title's line; the room is 154", function()
      boot()
      F.results[1] = listing(LONG, "Thrallica-Silvermoon", nil, { voice = true })
      local row = F.row(1)
      local s = rowSlot(row)
      assert.same({ "LEFT", row.VoiceChat, "RIGHT", 4, 1 }, point(s.tex))
      assert.is_true(near(middle(fake, s.tex), middle(fake, row.Name)))
      assert.equals(154 - 4 - 13, row.Name.width)
      assert.is_true(right(fake, s.tex) <= left(fake, row) + 10 + 176 + EPS)
      assert.is_true(right(fake, row.VoiceChat) <= left(fake, s.tex) + EPS)
    end)

    it("RR-title as an application the room is 165 (Blizzard hid DataDisplay)", function()
      boot()
      F.results[1] = listing(LONG, "Thrallica-Silvermoon", nil, { appStatus = "applied" })
      local row = F.row(1)
      assert.equals(165 - 4 - 13, row.Name.width)
      assert.is_true(right(fake, rowSlot(row).tex) <= left(fake, row) + 10 + 165 + EPS)
    end)

    it("RR-title with voice chat as an application the room is 143: Blizzard takes both 22 and 11 off", function()
      boot()
      F.results[1] = listing(LONG, "Thrallica-Silvermoon", nil, { voice = true, appStatus = "applied" })
      local row = F.row(1)
      local s = rowSlot(row)
      assert.is_false(row.DataDisplay:IsShown())
      assert.is_true(row.VoiceChat:IsShown())
      assert.same({ "LEFT", row.VoiceChat, "RIGHT", 4, 1 }, point(s.tex))
      assert.equals(143 - 4 - 13, row.Name.width)
      assert.is_true(right(fake, s.tex) <= left(fake, row) + 10 + 165 + EPS)
      assert.is_true(near(right(fake, s.tex), left(fake, row) + 10 + 126 + 5 + 16 + 4 + 13))
      assert.is_true(right(fake, row.VoiceChat) <= left(fake, s.tex) + EPS)
    end)

    -- The rule for Retail rows: the lines under the title never move and the title's anchor is
    -- never touched. A re-anchor to the same spot leaves every rect alone, so the anchor calls
    -- themselves are counted, in every state our row hook meets.
    it("RR-anchor no row hook call ever anchors the title or the line under it, or sizes that line", function()
      boot()
      local hook = hookOf("LFGListSearchEntry_Update")
      local seen = 0
      for _, extra in ipairs({ {}, { voice = true }, { appStatus = "applied" }, { voice = true, pendingStatus = "applied" } }) do
        for _, title in ipairs({ "Chill keys", LONG }) do
          for _, leader in ipairs({ "Thrallica-Silvermoon", "Trol-Silvermoon" }) do
            F.results[1] = listing(title, leader, { false }, extra)
            local row = F.row(1)
            local under, at = { fake.rect(row.ActivityName) }, { point(row.Name), point(row.ActivityName) }
            local spies = {}
            for _, k in ipairs({ "SetPoint", "ClearAllPoints", "SetAllPoints" }) do
              spies[#spies + 1] = ui.spy(row.Name, k)
              spies[#spies + 1] = ui.spy(row.ActivityName, k)
            end
            spies[#spies + 1] = ui.spy(row.ActivityName, "SetWidth")
            spies[#spies + 1] = ui.spy(row.ActivityName, "SetSize")
            local function total()
              local n = 0
              for _, spy in ipairs(spies) do n = n + spy.n end
              return n
            end
            -- Blizzard's update (our hook runs after it), then our hook alone, counted.
            local function step()
              F.update(row)
              local before = total()
              hook(row)
              assert.equals(before, total())
            end
            step()
            if shown(rowSlot(row)) then seen = seen + 1 end
            style.set(ns, false, true)
            step()
            style.set(ns, true, false)
            assert.is_true(ns.Store.SetSetting("lfgNotes", false))
            step()
            assert.is_true(ns.Store.SetSetting("lfgNotes", true))
            lock()
            step()
            unlock()
            step()
            assert.same(at, { point(row.Name), point(row.ActivityName) })
            assert.same(under, { fake.rect(row.ActivityName) })
          end
        end
      end
      assert.equals(8, seen) -- every noted listing drew its slot: the hook did run each time
      assert.same({}, ns.Guard.Errors())
    end)

    it("RR-member a noted member the API names counts; a nameless member is skipped; the most severe shows", function()
      boot()
      F.results[1] = listing("Chill keys", "Trol-Silvermoon", { false, "Garrosh" })
      F.results[2] = listing("Chill keys", "Garrosh", { false, "Thrallica-Silvermoon", "Jaina-Silvermoon" })
      F.results[3] = listing("Chill keys", "Trol-Silvermoon", { false })
      local row = F.row(1)
      assert.equals(MEDIA .. "Status-Positive", rowSlot(row).tex:GetTexture())
      row.resultID = 2
      F.update(row)
      assert.equals(MEDIA .. "Status-Negative", rowSlot(row).tex:GetTexture()) -- a positive leader, a negative member
      row.resultID = 3
      F.update(row)
      assert.is_false(shown(rowSlot(row)))
      assert.same({}, ns.Guard.Errors())
    end)

    it("RR-secret a secret member or leader name is skipped, vetted, with no error", function()
      boot()
      local name = secret.new("string")
      F.results[1] = listing("Chill keys", "Trol-Silvermoon", { name })
      local row = F.row(1)
      assert.is_false(shown(rowSlot(row)))
      assert.is_true(fake.secretCalls.vetted(name))
      local leader = secret.new("string")
      F.results[2] = listing("Chill keys", leader, { "Garrosh" })
      row.resultID = 2
      F.update(row)
      assert.equals(MEDIA .. "Status-Positive", rowSlot(row).tex:GetTexture()) -- the member still counts
      assert.is_true(fake.secretCalls.vetted(leader))
      assert.same({}, ns.Guard.Errors())
    end)

    for _, case in ipairs({
      { "a secret number", function() return secret.new("number") end }, { "a secret string", function() return secret.new("string") end },
      { "a string", function() return "1" end }, { "true", function() return true end },
      { "a table", function() return {} end }, { "nil", function() return nil end },
    }) do
      it("RR-secret a result id that is " .. case[1] .. ": a hidden slot, no C_LFGList call, no error", function()
        boot()
        F.results[1] = listing("Chill keys", "Thrallica-Silvermoon")
        local row = F.row(1)
        assert.is_true(shown(rowSlot(row)))
        local calls = F.calls
        local id = case[2]()
        row.resultID = id
        F.update(row)
        hookOf("LFGListSearchEntry_Update")(row)
        assert.equals(calls, F.calls)
        assert.is_false(shown(rowSlot(row)))
        if secret.is(id) then assert.is_true(fake.secretCalls.vetted(id)) end
        assert.same({}, ns.Guard.Errors())
      end)
    end

    it("RR-secret an unreadable title width: no slot, the title left as Blizzard set it", function()
      boot()
      local title = secret.new("string")
      F.results[1] = listing(title, "Thrallica-Silvermoon")
      local row = F.row(1)
      assert.is_false(shown(rowSlot(row)))
      assert.equals(0, row.Name.width)
      assert.same({}, ns.Guard.Errors())
    end)

    -- Which room and anchor Blizzard used is read from these shown states: unreadable, the slot
    -- could sit on the voice icon or past the cap, so the row gets none.
    for _, part in ipairs({ "DataDisplay", "VoiceChat" }) do
      it("RR-secret an unreadable " .. part .. " shown state: no slot, the title left as Blizzard set it", function()
        boot()
        F.results[1] = listing(LONG, "Thrallica-Silvermoon")
        local row = F.row(1)
        assert.is_true(shown(rowSlot(row)))
        local v = secret.new("boolean")
        row[part].IsShown = function() return v end
        F.update(row)
        assert.is_false(shown(rowSlot(row)))
        assert.equals(176, row.Name.width)
        assert.is_true(fake.secretCalls.vetted(v))
        assert.same({}, ns.Guard.Errors())
      end)
    end

    it("RR-secret every hook handed secrets while unlocked: each vetted, no call, no error", function()
      boot()
      F.results[1] = listing("Chill keys", "Thrallica-Silvermoon")
      F.applicants[3] = { members = { { name = "Jaina-Silvermoon" } } }
      F.row(1)
      F.applicant(3)
      local calls = F.calls
      local frames = { secret.new("string"), secret.new("string"), secret.new("string"), secret.new("string") }
      hookOf("LFGListSearchEntry_Update")(frames[1])
      hookOf("LFGListUtil_SetSearchEntryTooltip")(frames[2], 1)
      hookOf("LFGListApplicationViewer_UpdateApplicantMember")(frames[3], 3, 1)
      F.scriptHooks[1][3](frames[4], false)
      for _, v in ipairs(frames) do assert.is_true(fake.secretCalls.vetted(v)) end
      assert.equals(calls, F.calls)
      assert.same({}, ns.Guard.Errors())
    end)

    it("RR-realm Name-Realm and a realm-less own-realm name key as chat does", function()
      boot()
      for _, c in ipairs({
        { "Thrallica-Silvermoon", "Negative" }, { "Garrosh", "Positive" }, { "Garrosh-ArgentDawn", "Positive" },
        { "Garrosh-Argent Dawn", "Positive" }, { "Thrallica", nil }, { "Jaina-Silver moon", "Neutral" },
      }) do
        F.results[1] = listing("Chill keys", c[1])
        local s = rowSlot(F.row(1))
        if c[2] then
          assert.equals(MEDIA .. "Status-" .. c[2], s.tex:GetTexture())
        else
          assert.is_false(shown(s))
        end
      end
    end)

    it("RR-realm on a client that keys surnames, a first name alone gets no applicant slot", function()
      ns, env, fake = ui.load({ db = { version = 1, client = "forever", notes = {
        ["jaina"] = note("neutral"), ["jaina proudmoore"] = note("negative") } } })
      F = lfg.install(fake, env)
      F.load()
      fake.flush()
      F.applicants[3] = { members = { { name = "Jaina" }, { name = "Jaina Proudmoore" } } }
      local button = F.applicant(3)
      assert.is_false(shown(memberSlot(button.Members[1])))
      assert.equals(MEDIA .. "Status-Negative", memberSlot(button.Members[2]).tex:GetTexture())
    end)

    it("RR-pool a reused row with nobody noted: a hidden slot and Blizzard's width; a lock hides every slot", function()
      boot()
      F.results[1] = listing(LONG, "Thrallica-Silvermoon")
      F.results[2] = listing(LONG, "Trol-Silvermoon")
      F.results[3] = listing("Chill keys", "Garrosh")
      local row, other = F.row(1), F.row(3)
      assert.is_true(shown(rowSlot(row)) and shown(rowSlot(other)))
      row.resultID = 2
      F.update(row)
      assert.is_false(shown(rowSlot(row)))
      assert.equals(176, row.Name.width)
      lock()
      F.update(row)
      assert.is_false(shown(rowSlot(other)))
      unlock()
      F.update(other)
      assert.is_true(shown(rowSlot(other)))
    end)

    it("RR-setting lfgNotes off: a hidden slot on the next update; the word switched on: the new look on the next", function()
      boot()
      F.results[1] = listing(LONG, "Thrallica-Silvermoon")
      local row = F.row(1)
      assert.is_true(ns.Store.SetSetting("lfgNotes", false))
      F.update(row)
      assert.is_false(shown(rowSlot(row)))
      assert.equals(176, row.Name.width)
      assert.is_true(ns.Store.SetSetting("lfgNotes", true))
      F.update(row)
      style.set(ns, false, true)
      local s = rowSlot(row)
      assert.is_true(s.tex:IsShown()) -- the old look until Blizzard's next update
      F.update(row)
      assert.is_false(s.tex:IsShown())
      assert.equals("Bad", s.text:GetText())
      assert.same(style.BYTES.negative, style.bytes(s.text:GetTextColor()))
      assert.equals(176 - 4 - s.text:GetStringWidth(), row.Name.width)
    end)
  end)

  describe("RT search tooltip", function()
    it("RT-lines Blizzard's lines untouched, then a gap and the Player Codex list; Show after our lines", function()
      boot()
      F.results[1] = listing("Chill keys", "Thrallica-Silvermoon", { "Garrosh" })
      local row = F.row(1)
      assert.is_true(ns.Store.SetSetting("lfgNotes", false))
      fake.hover(row)
      local blizzard = texts(env.GameTooltip)
      fake.hover(nil)
      assert.is_true(ns.Store.SetSetting("lfgNotes", true))
      local at = showsAt(env.GameTooltip)
      fake.hover(row)
      local lines = texts(env.GameTooltip)
      assert.same(blizzard, { unpack(lines, 1, #blizzard) })
      local n = #blizzard
      assert.equals(" ", lines[n + 1])
      assert.equals("|T" .. MEDIA .. "Logo:12|t Player Codex", lines[n + 2])
      assert.equals(style.ICON13.negative .. "Thrallica-Silvermoon" .. DOT .. ns.L["leader"], lines[n + 3])
      assert.is_truthy(lines[n + 4]:find("ninja looted the BoE", 1, true))
      assert.equals(style.ICON13.positive .. "Garrosh", lines[n + 5])
      assert.equals(n + 6, #lines)
      assert.same({ n, n + 6 }, at)
      assert.is_true(env.GameTooltip:IsShown())
      assert.equals(0, env.GameTooltip.minWidth) -- Blizzard's width stays Blizzard's
    end)

    it("RT-lines a listing with nobody noted gets no line and no second Show", function()
      boot()
      F.results[1] = listing("Chill keys", "Trol-Silvermoon")
      local at = showsAt(env.GameTooltip)
      fake.hover(F.row(1))
      assert.same({ 6 }, at)
    end)

    it("RT-lock while locked nothing is added and nothing is read; a slot shown before hides", function()
      boot()
      F.results[1] = listing("Chill keys", "Thrallica-Silvermoon")
      local row = F.row(1)
      assert.is_true(shown(rowSlot(row)))
      lock()
      local calls = F.calls
      fake.hover(row)
      assert.equals(6, #env.GameTooltip.lines)
      assert.equals(calls, F.calls)
      assert.is_false(shown(rowSlot(row)))
    end)

    it("RT-setting with lfgNotes off no tooltip line is added", function()
      boot()
      F.results[1] = listing("Chill keys", "Thrallica-Silvermoon")
      assert.is_true(ns.Store.SetSetting("lfgNotes", false))
      fake.hover(F.row(1))
      assert.equals(6, #env.GameTooltip.lines)
    end)

    -- SAFE-009: each entry point alone, called with typed secrets while locked: nothing read,
    -- nothing of Blizzard's touched, every slot of ours hidden.
    for _, case in ipairs({
      { "the row hook", "LFGListSearchEntry_Update", function(S) return { S("string"), S("number"), S("boolean") } end },
      { "the tooltip hook", "LFGListUtil_SetSearchEntryTooltip", function(S) return { S("string"), S("number") } end },
      { "the applicant hook", "LFGListApplicationViewer_UpdateApplicantMember",
        function(S) return { S("string"), S("number"), S("number"), S("string"), S("boolean") } end },
      { "the OnEnter hook", "OnEnter", function(S) return { S("boolean"), S("boolean") } end },
    }) do
      it("RT-lock " .. case[1] .. ", called with secrets while locked, reads nothing and touches nothing of Blizzard's", function()
        boot()
        F.results[1] = listing(LONG, "Thrallica-Silvermoon")
        F.applicants[3] = { members = { { name = "Jaina-Silvermoon" } } }
        local row, m = F.row(1), F.applicant(3).Members[1]
        assert.is_true(shown(rowSlot(row)) and shown(memberSlot(m)))
        lock()
        local spies = { ui.spy(ns.Guard, "CanRead"), ui.spy(ns.Guard, "CanReadAll"), ui.spy(env, "GetMouseFoci") }
        for _, k in ipairs({ "Get", "Setting", "All", "Count", "Save", "Delete" }) do spies[#spies + 1] = ui.spy(ns.Store, k) end
        for _, k in ipairs({ "Key", "FromChatSender", "FromParts", "FromLink", "Display" }) do spies[#spies + 1] = ui.spy(ns.Names, k) end
        for _, k in ipairs({ "SetPoint", "SetWidth", "SetText" }) do
          spies[#spies + 1] = ui.spy(row.Name, k)
          spies[#spies + 1] = ui.spy(m.Name, k)
        end
        for _, k in ipairs({ "AddLine", "AddDoubleLine", "Show", "IsOwned", "IsShown", "SetOwner" }) do
          spies[#spies + 1] = ui.spy(env.GameTooltip, k)
        end
        local calls, vets = F.calls, fake.secretCalls.canaccessvalue + fake.secretCalls.issecretvalue
        local hook = case[2] == "OnEnter" and F.scriptHooks[1][3] or hookOf(case[2])
        hook(unpack(case[3](secret.new)))
        local n = 0
        for _, spy in ipairs(spies) do n = n + spy.n end
        assert.equals(0, n)
        assert.equals(calls, F.calls)
        assert.equals(vets, fake.secretCalls.canaccessvalue + fake.secretCalls.issecretvalue)
        assert.is_false(shown(rowSlot(row)))
        assert.is_false(shown(memberSlot(m)))
        assert.same({}, ns.Guard.Errors())
      end)
    end

    it("RT-lock positive control: unlocked, the same spies see the hooks read", function()
      boot()
      F.applicants[3] = { members = { { name = "Jaina-Silvermoon" } } }
      local m = F.applicant(3).Members[1]
      local canRead, get, key = ui.spy(ns.Guard, "CanRead"), ui.spy(ns.Store, "Get"), ui.spy(ns.Names, "FromChatSender")
      local foci = ui.spy(env, "GetMouseFoci")
      local calls = F.calls
      hookOf("LFGListApplicationViewer_UpdateApplicantMember")(m, 3, 1)
      assert.is_true(canRead.n > 0 and get.n == 1 and key.n == 1 and foci.n == 1)
      assert.equals(calls + 1, F.calls)
    end)
  end)

  describe("RA applicants", function()
    it("RA-slot a noted applicant: the slot where the name started, at 13; the name moves once per update", function()
      boot()
      F.applicants[3] = { members = { { name = "Jaina-Silvermoon" } } }
      local button = F.applicant(3)
      local m = button.Members[1]
      local s = memberSlot(m)
      assert.is_true(s.tex:IsShown())
      assert.equals(MEDIA .. "Status-Neutral", s.tex:GetTexture())
      assert.same({ 13, 13 }, { s.tex:GetSize() })
      assert.same({ "LEFT", m, "LEFT", 7, 0 }, point(s.tex))
      assert.same({ "LEFT", m, "LEFT", 7 + 13 + 4, 0 }, point(m.Name))
      assert.same({ "RIGHT", m, "LEFT", 95, 0 }, point(m.Name, 2))
      hookOf("LFGListApplicationViewer_UpdateApplicantMember")(m, 3, 1)
      assert.same({ "LEFT", m, "LEFT", 7 + 13 + 4, 0 }, point(m.Name))
      F.updateApplicant(button)
      assert.same({ "LEFT", m, "LEFT", 7 + 13 + 4, 0 }, point(m.Name))
      assert.equals(2, s.n)
    end)

    it("RA-slot after the leaver icon, the friend icon or both, as Blizzard anchored the name; nothing reaches 104", function()
      boot()
      F.applicants[3] = { members = { { name = "Jaina-Silvermoon" } } }
      local button = F.applicant(3)
      local m = button.Members[1]
      local a = F.applicants[3].members[1]
      for _, c in ipairs({ { true, nil, m.LeaverIcon }, { false, "friend", m.FriendIcon }, { true, "guild", m.FriendIcon } }) do
        a.isLeaver, a.relationship = c[1], c[2]
        F.updateApplicant(button)
        local s = memberSlot(m)
        assert.same({ "LEFT", c[3], "RIGHT", 0, 0 }, point(s.tex))
        assert.same({ "LEFT", c[3], "RIGHT", 13 + 4, 0 }, point(m.Name))
        local edge = left(fake, m) + 104
        assert.is_true(right(fake, s.tex) <= edge and right(fake, m.Name) <= left(fake, m) + 95 + EPS)
        assert.is_true(near(left(fake, m.RoleIcon1), edge))
      end
    end)

    it("RA-pool a reused member frame for an unnoted applicant: a hidden slot and Blizzard's anchor", function()
      boot()
      F.applicants[3] = { members = { { name = "Jaina-Silvermoon" } } }
      local button = F.applicant(3)
      local m = button.Members[1]
      F.applicants[3].members[1].name = "Trol-Silvermoon"
      F.updateApplicant(button)
      assert.is_false(shown(memberSlot(m)))
      assert.same({ "LEFT", m, "LEFT", 7, 0 }, point(m.Name))
    end)

    for _, case in ipairs({ { "nil", function() return nil end }, { "secret", function() return secret.new("string") end } }) do
      it("RA-secret a " .. case[1] .. " applicant name: a hidden slot and no note block on hover", function()
        boot()
        F.applicants[3] = { members = { { name = "Jaina-Silvermoon" } } }
        local button = F.applicant(3)
        local m = button.Members[1]
        local name = case[2]()
        F.applicants[3].members[1].name = name
        F.updateApplicant(button)
        assert.is_false(shown(memberSlot(m)))
        fake.hover(m)
        assert.equals(0, blocks(env.GameTooltip))
        if name then assert.is_true(fake.secretCalls.vetted(name)) end
        assert.same({}, ns.Guard.Errors())
      end)
    end

    for _, case in ipairs({
      { "a secret applicant ID", function() return secret.new("number"), 1 end },
      { "a string applicant ID", function() return "3", 1 end },
      { "a secret member index", function() return 3, secret.new("number") end },
      { "a nil member index", function() return 3, nil end },
    }) do
      it("RA-secret " .. case[1] .. " in the applicant hook and the OnEnter hook: no call, no marker, no block, no error", function()
        boot()
        F.applicants[3] = { members = { { name = "Jaina-Silvermoon" } } }
        local button = F.applicant(3)
        local m = button.Members[1]
        assert.is_true(shown(memberSlot(m)))
        local calls = F.calls
        local id, index = case[2]()
        hookOf("LFGListApplicationViewer_UpdateApplicantMember")(m, id, index)
        assert.is_false(shown(memberSlot(m)))
        button.applicantID, m.memberIdx = id, index
        env.GameTooltip:SetOwner(m, "ANCHOR_NONE")
        env.GameTooltip:Show()
        F.scriptHooks[1][3](m, false)
        assert.equals(0, blocks(env.GameTooltip))
        assert.equals(calls, F.calls)
        for _, v in ipairs({ id, index }) do
          if secret.is(v) then assert.is_true(fake.secretCalls.vetted(v)) end
        end
        assert.same({}, ns.Guard.Errors())
      end)
    end

    it("RA-secret an unreadable icon width: no slot, the name where Blizzard put it", function()
      boot()
      F.applicants[3] = { members = { { name = "Jaina-Silvermoon", isLeaver = true } } }
      local button = F.applicant(3)
      local m = button.Members[1]
      assert.is_true(shown(memberSlot(m)))
      local w = secret.new("number")
      m.LeaverIcon.GetWidth = function() return w end
      F.updateApplicant(button)
      assert.is_false(shown(memberSlot(m)))
      assert.same({ "LEFT", m.LeaverIcon, "RIGHT", 0, 0 }, point(m.Name))
      assert.is_true(fake.secretCalls.vetted(w))
      assert.same({}, ns.Guard.Errors())
    end)

    for _, part in ipairs({ "LeaverIcon", "FriendIcon" }) do
      it("RA-secret an unreadable " .. part .. " shown state: no slot, the name where Blizzard put it", function()
        boot()
        F.applicants[3] = { members = { { name = "Jaina-Silvermoon", isLeaver = true, relationship = "friend" } } }
        local button = F.applicant(3)
        local m = button.Members[1]
        assert.is_true(shown(memberSlot(m)))
        local v = secret.new("boolean")
        m[part].IsShown = function() return v end
        F.updateApplicant(button)
        assert.is_false(shown(memberSlot(m)))
        assert.same({ "LEFT", m.FriendIcon, "RIGHT", 0, 0 }, point(m.Name))
        assert.is_true(fake.secretCalls.vetted(v))
        assert.same({}, ns.Guard.Errors())
      end)
    end

    it("RA-secret an unreadable GetMouseFoci list in a refresh under the cursor: no block, no error", function()
      boot()
      F.applicants[3] = { members = { { name = "Jaina-Silvermoon" } } }
      local button = F.applicant(3)
      fake.hover(button.Members[1])
      assert.equals(1, blocks(env.GameTooltip))
      local v = secret.new("string")
      addon.assign(env, "GetMouseFoci", function() return v end)
      F.updateApplicant(button) -- Blizzard refills its tooltip; our test of the cursor reads v
      assert.equals(0, blocks(env.GameTooltip))
      assert.is_true(fake.secretCalls.vetted(v))
      assert.same({}, ns.Guard.Errors())
    end)

    -- GetMouseFoci lists every frame under the cursor, topmost first (spec/helpers/ui.lua); Blizzard
    -- walks the whole list (LFGList.lua:2139-2148), so the member can be anywhere in it.
    for _, case in ipairs({
      { "another frame above it", function() return fake.newFrame("Frame", nil, env.UIParent) end },
      { "an unreadable entry above it", function() return secret.new("string") end },
    }) do
      it("RA-tip a refresh under the cursor re-adds the block with the member second in GetMouseFoci's list: " .. case[1], function()
        boot()
        F.applicants[3] = { members = { { name = "Jaina-Silvermoon" } } }
        local button = F.applicant(3)
        local m = button.Members[1]
        local above = case[2]()
        fake.hover(m, { above })
        assert.same({ above, m }, env.GetMouseFoci())
        assert.equals(1, blocks(env.GameTooltip))
        F.updateApplicant(button) -- Blizzard's OnEnter by name, the member found second in the list
        assert.equals(1, blocks(env.GameTooltip))
        F.updateApplicant(button)
        assert.equals(1, blocks(env.GameTooltip))
        if secret.is(above) then assert.is_true(fake.secretCalls.vetted(above)) end
        assert.same({}, ns.Guard.Errors())
      end)
    end

    it("RA-tip a refresh under the cursor where our GetMouseFoci lists the member nowhere, or nothing: no block", function()
      boot()
      F.applicants[3] = { members = { { name = "Jaina-Silvermoon" } } }
      local button = F.applicant(3)
      local m = button.Members[1]
      local other = fake.newFrame("Frame", nil, env.UIParent)
      for _, list in ipairs({ { other, other }, {}, false }) do
        fake.hover(nil)
        fake.hover(m)
        assert.equals(1, blocks(env.GameTooltip))
        addon.assign(env, "GetMouseFoci", function()
          if list then return list end
        end)
        F.updateApplicant(button) -- Blizzard's own list still holds the member: its OnEnter ran by name
        assert.equals(0, blocks(env.GameTooltip))
        assert.same({}, ns.Guard.Errors())
      end
    end)

    it("RA-secret an unreadable parent in the OnEnter hook: no block, no call, no error", function()
      boot()
      F.applicants[3] = { members = { { name = "Jaina-Silvermoon" } } }
      local m = F.applicant(3).Members[1]
      local v = secret.new("string")
      m.GetParent = function() return v end
      env.GameTooltip:SetOwner(m, "ANCHOR_NONE")
      env.GameTooltip:Show()
      local calls = F.calls
      F.scriptHooks[1][3](m, false)
      assert.equals(0, blocks(env.GameTooltip))
      assert.equals(calls, F.calls)
      assert.is_true(fake.secretCalls.vetted(v))
      assert.same({}, ns.Guard.Errors())
    end)

    it("RA-setting lfgNotes off: a hidden slot; the word switched on: the new look on the next update", function()
      boot()
      F.applicants[3] = { members = { { name = "Jaina-Silvermoon" } } }
      local button = F.applicant(3)
      local m = button.Members[1]
      assert.is_true(ns.Store.SetSetting("lfgNotes", false))
      F.updateApplicant(button)
      assert.is_false(shown(memberSlot(m)))
      fake.hover(m)
      assert.equals(0, blocks(env.GameTooltip))
      fake.hover(nil)
      assert.is_true(ns.Store.SetSetting("lfgNotes", true))
      style.set(ns, false, true)
      F.updateApplicant(button)
      local s = memberSlot(m)
      assert.is_false(s.tex:IsShown())
      assert.equals("Neutr\226\128\166", s.text:GetText()) -- cut to 40% of the room 88
      assert.same(style.BYTES.neutral, style.bytes(s.text:GetTextColor()))
      assert.same({ "LEFT", m, "LEFT", 7 + s.text:GetStringWidth() + 4, 0 }, point(m.Name))
    end)

    it("RA-tip hovering a noted applicant ends GameTooltip with the note block, then Show; one OnEnter hook per frame", function()
      boot()
      F.applicants[3] = { members = { { name = "Jaina-Silvermoon" }, { name = "Garrosh" } } }
      local button = F.applicant(3)
      F.updateApplicant(button)
      F.updateApplicant(button)
      assert.equals(2, #F.scriptHooks)
      assert.same({ button.Members[1], "OnEnter" }, { F.scriptHooks[1][1], F.scriptHooks[1][2] })
      local at = showsAt(env.GameTooltip)
      fake.hover(button.Members[1])
      local tip = env.GameTooltip
      local lines = texts(tip)
      assert.same({ "Jaina-Silvermoon", "Level 80", "Item Level 600", " ", style.ICON13.neutral .. "Neutral", "quiet" }, lines)
      assert.equals(ns.L["Player Codex"], tip.lines[5].right)
      assert.same({ 3, 6 }, at)
      fake.hover(button.Members[2])
      assert.equals("great healer", tip.lines[#tip.lines][1])
      assert.equals(1, blocks(tip))
      local long = ("A long comment about a player we met in Warsong Gulch. "):rep(6)
      ns.Store.Get("garrosh-argentdawn").comment = long
      fake.hover(nil)
      fake.hover(button.Members[2])
      assert.equals(ns.NoteTooltip.Comment(long, 4, 34), tip.lines[#tip.lines][1]) -- the unit tooltip's 4 lines of 34
      assert.are_not.equal(ns.NoteTooltip.Comment(long, 3, 34), tip.lines[#tip.lines][1])
    end)

    it("RA-tip every member frame is hooked once, on first sight, noted or not (frames are pooled)", function()
      boot()
      F.applicants[3] = { members = { { name = "Trol-Silvermoon" } } }
      local button = F.applicant(3)
      assert.equals(1, #F.scriptHooks)
      F.applicants[3].members[1].name = "Jaina-Silvermoon"
      F.updateApplicant(button)
      assert.equals(1, #F.scriptHooks)
      fake.hover(button.Members[1])
      assert.equals(1, blocks(env.GameTooltip))
    end)

    it("RA-tip when Blizzard's OnEnter returns at once, a tooltip another frame owns gets no block", function()
      boot()
      F.applicants[3] = { members = { { name = "Jaina-Silvermoon" } } }
      local button = F.applicant(3)
      local m = button.Members[1]
      local tip, other = env.GameTooltip, fake.newFrame("Frame", nil, env.UIParent)
      F.entry = false -- no active listing: Blizzard's OnEnter neither owns nor shows it (LFGList.lua:2239-2247)
      tip:SetOwner(other, "ANCHOR_NONE")
      tip:AddLine("another tooltip")
      tip:Show()
      fake.hover(m)
      assert.equals(0, blocks(tip))
      F.updateApplicant(button) -- the refresh under the cursor
      assert.equals(0, blocks(tip))
      assert.same({ "another tooltip" }, texts(tip))
    end)

    it("RA-tip a list refresh under the cursor keeps one block; a role icon's tooltip and a missing listing get none", function()
      boot()
      F.applicants[3] = { members = { { name = "Jaina-Silvermoon" } } }
      local button = F.applicant(3)
      local m = button.Members[1]
      local tip = env.GameTooltip
      fake.hover(m)
      F.updateApplicant(button) -- Blizzard calls its OnEnter by name: the script does not run
      assert.equals(1, blocks(tip))
      F.updateApplicant(button)
      assert.equals(1, blocks(tip))
      fake.hover(m.RoleIcon1) -- Blizzard's own call for the parent (known limit: no block)
      assert.equals(0, blocks(tip))
      F.updateApplicant(button)
      F.updateApplicant(button)
      assert.equals(0, blocks(tip))
      fake.hover(nil)
      F.entry = false
      fake.hover(m)
      assert.equals(0, blocks(tip))
      assert.is_false(tip:IsShown())
    end)
  end)

  -- DR-014 / no taint on sign-up, invite or whisper: unlocked, our hooks call nothing that sets,
  -- hides, shows, adds or hooks on a Blizzard frame or region except what the plan documents (the
  -- applicant name's SetPoint, the title's width through FitName, one HookScript per member
  -- frame, lines and Show on GameTooltip), and write no field on one. Every mutating method of
  -- each Blizzard object is logged (our own regions are made on a frame, not recorded); each
  -- object's fields, its points and its script table are compared before and after.
  describe("RN non-interference (unlocked)", function()
    local MUTATORS = { "^Set", "^Clear", "^Hide$", "^Show$", "^Enable", "^Disable", "^Adjust", "^HookScript$", "^Stop",
      "^Register", "^Unregister", "^Add" }
    -- Every mutating method on each object logs "label:Method" into log, then runs.
    local function record(objects, log)
      for label, o in pairs(objects) do
        local names, t = {}, o
        while true do
          local mt = getmetatable(t)
          if not (mt and type(mt.__index) == "table") then break end
          for k, v in pairs(mt.__index) do if type(v) == "function" then names[k] = true end end
          t = mt.__index
        end
        for name in pairs(names) do
          for _, pattern in ipairs(MUTATORS) do
            if name:find(pattern) then
              local original = o[name]
              ui.spy(o, name, function(...) log[#log + 1] = label .. ":" .. name; return original(...) end)
              break
            end
          end
        end
      end
    end
    -- A value as a string, a frame as its label: a table is shown by content only for a field that
    -- holds points or scripts (two levels), a function as "fn".
    local function show(v, labels, depth)
      if type(v) == "function" then return "fn" end
      if type(v) ~= "table" then return tostring(v) end
      if labels[v] then return "<" .. labels[v] .. ">" end
      if depth == 0 then return "tbl" end
      local parts = {}
      for k, x in pairs(v) do parts[#parts + 1] = tostring(k) .. "=" .. show(x, labels, depth - 1) end
      table.sort(parts)
      return "{" .. table.concat(parts, ",") .. "}"
    end
    local function snapshot(objects)
      local labels, out = {}, {}
      for label, o in pairs(objects) do labels[o] = label end
      for label, o in pairs(objects) do
        for k, v in pairs(o) do
          if k ~= "_children" then -- regions of ours are appended there
            local deep = k == "points" or k == "scripts"
            out[label .. "." .. tostring(k)] = show(v, labels, deep and 2 or 0)
          end
        end
      end
      return out
    end
    -- The keys whose value is not the same in a and b, sorted.
    local function changes(a, b)
      local out, seen = {}, {}
      for k, v in pairs(a) do seen[k] = true; if b[k] ~= v then out[#out + 1] = k end end
      for k in pairs(b) do if not seen[k] then out[#out + 1] = k end end
      table.sort(out)
      return out
    end
    local function rowObjects(row)
      return { row = row, Name = row.Name, ActivityName = row.ActivityName, DataDisplay = row.DataDisplay,
        VoiceChat = row.VoiceChat, UIParent = env.UIParent, GameTooltip = env.GameTooltip }
    end
    local function memberObjects(m)
      return { member = m, button = m:GetParent(), Name = m.Name, LeaverIcon = m.LeaverIcon, FriendIcon = m.FriendIcon,
        RoleIcon1 = m.RoleIcon1, RoleIcon2 = m.RoleIcon2, RoleIcon3 = m.RoleIcon3, UIParent = env.UIParent,
        GameTooltip = env.GameTooltip }
    end
    local function sorted(t)
      local out = { unpack(t) }
      table.sort(out)
      return out
    end
    -- hook(...) once with every object watched: what it called and which fields changed.
    local function watch(objects, hook, ...)
      local log = {}
      record(objects, log)
      local before = snapshot(objects)
      hook(...)
      return log, changes(before, snapshot(objects))
    end
    local function only(log, allowed)
      for _, entry in ipairs(log) do
        if not allowed[entry] then return entry end
      end
    end

    for _, case in ipairs({
      { "a short title", "Chill keys", {}, {} },
      { "a long title: Name:SetWidth, and nothing else", LONG, {}, { "Name:SetWidth" }, { "Name.width" } },
      { "a long title with voice and an application", LONG, { voice = true, appStatus = "applied" }, { "Name:SetWidth" }, { "Name.width" } },
    }) do
      it("RN-row the row hook with " .. case[1], function()
        boot()
        F.results[1] = listing(case[2], "Thrallica-Silvermoon", nil, case[3])
        assert.is_true(ns.Store.SetSetting("lfgNotes", false))
        local row = F.row(1) -- Blizzard's update only: our hook is paused
        assert.is_true(ns.Store.SetSetting("lfgNotes", true))
        local log, changed = watch(rowObjects(row), hookOf("LFGListSearchEntry_Update"), row)
        assert.is_true(shown(rowSlot(row)))
        assert.same(case[4], log)
        assert.same(case[5] or {}, changed)
        local again, still = watch(rowObjects(row), hookOf("LFGListSearchEntry_Update"), row)
        assert.same(case[4], again)
        assert.same({}, still) -- the same width again: no change at all
      end)
    end

    it("RN-row the tooltip hook adds lines and one Show to GameTooltip, and touches nothing else", function()
      boot()
      F.results[1] = listing("Chill keys", "Thrallica-Silvermoon", { "Garrosh" })
      local row = F.row(1)
      fake.hover(row)
      local log, changed = watch(rowObjects(row), hookOf("LFGListUtil_SetSearchEntryTooltip"), env.GameTooltip, 1)
      assert.is_true(#log > 2)
      assert.equals("GameTooltip:Show", log[#log])
      assert.is_nil(only(log, { ["GameTooltip:AddLine"] = true, ["GameTooltip:AddDoubleLine"] = true, ["GameTooltip:Show"] = true }))
      assert.same({}, changed)
    end)

    it("RN-member the applicant hook calls only Name:SetPoint, changing nothing but the name's points", function()
      boot()
      F.applicants[3] = { members = { { name = "Jaina-Silvermoon", isLeaver = true, relationship = "friend" } } }
      local m = F.applicant(3).Members[1]
      for _ = 1, 2 do -- Blizzard's anchor again, then ours: the second call finds ours in place
        local log, changed = watch(memberObjects(m), hookOf("LFGListApplicationViewer_UpdateApplicantMember"), m, 3, 1)
        assert.same({ "Name:SetPoint" }, log)
        assert.same({}, changed)
      end
      assert.equals(1, #F.scriptHooks)
    end)

    it("RN-member hovering a noted applicant adds lines and one Show to GameTooltip, nothing else; no script is replaced", function()
      boot()
      F.applicants[3] = { members = { { name = "Jaina-Silvermoon" } } }
      local m = F.applicant(3).Members[1]
      local scripts = { m.scripts.OnEnter, m.scripts.OnLeave, m.RoleIcon1.scripts.OnEnter }
      -- the cursor arrives: Blizzard's OnEnter owned and showed GameTooltip, then our hooked script
      env.GameTooltip:SetOwner(m, "ANCHOR_NONE")
      env.GameTooltip:Show()
      local log, changed = watch(memberObjects(m), F.scriptHooks[1][3], m)
      assert.same({ "GameTooltip:AddLine", "GameTooltip:AddDoubleLine", "GameTooltip:AddLine", "GameTooltip:Show" }, log)
      assert.same({}, changed)
      -- a list refresh under the cursor: Blizzard's own OnEnter by name (its calls on GameTooltip), then our hook
      fake.hover(m)
      log, changed = watch(memberObjects(m), hookOf("LFGListApplicationViewer_UpdateApplicantMember"), m, 3, 1)
      assert.equals("GameTooltip:AddLine", log[#log - 3])
      assert.same({ "Name:SetPoint", "GameTooltip:AddLine", "GameTooltip:AddDoubleLine", "GameTooltip:AddLine", "GameTooltip:Show" },
        log)
      assert.same({}, changed)
      assert.same(scripts, { m.scripts.OnEnter, m.scripts.OnLeave, m.RoleIcon1.scripts.OnEnter }) -- kept since creation
    end)

    -- A member frame's first sight, from its creation: Blizzard's update alone (our hook paused) and
    -- ours on, compared. What ours adds is the HookScript and the name's SetPoint, and the name's
    -- points are the only field that differs.
    it("RN-member a member frame's first sight adds HookScript(OnEnter) once and the name's SetPoint, nothing else, no field", function()
      local function run(on)
        boot()
        assert.is_true(ns.Store.SetSetting("lfgNotes", on))
        local log, objects = {}, nil
        F.onNewMember = function(m)
          objects = memberObjects(m)
          record(objects, log)
        end
        F.applicants[3] = { members = { { name = "Jaina-Silvermoon", isLeaver = true } } }
        F.applicant(3)
        return log, snapshot(objects)
      end
      local off, offAfter = run(false)
      local on, onAfter = run(true)
      local extra = sorted(on)
      for _, entry in ipairs(off) do
        for i, e in ipairs(extra) do
          if e == entry then table.remove(extra, i); break end
        end
      end
      assert.same({ "Name:SetPoint", "member:HookScript" }, extra)
      assert.same({ "Name.points" }, changes(offAfter, onAfter))
      assert.equals(1, #F.scriptHooks)
      assert.equals("OnEnter", F.scriptHooks[1][2])
    end)
  end)

  describe("RL loading", function()
    local ALL = { "LFGListSearchEntry_Update", "LFGListUtil_SetSearchEntryTooltip", "LFGListApplicationViewer_UpdateApplicantMember" }
    local function hooked()
      local out = {}
      for _, h in ipairs(fake.hooks) do
        if h.name ~= "UninviteUnit" then out[#out + 1] = h.name end -- TASK-051: Group's kick hook, not the Group Finder's
      end
      return out
    end
    local function notes()
      local out, inside = {}, false
      for _, line in ipairs(ns.Guard.DebugReport()) do
        if line == "Notes:" then inside = true
        elseif inside and line:sub(1, 4) == "  - " then out[#out + 1] = line:sub(5)
        else inside = false end
      end
      return out
    end

    it("RL-load loaded at login: three hooks at PLAYER_LOGIN, once", function()
      ns, env, fake = ui.load({ client = "retail", db = { version = 1, client = "retail", notes = NOTES }, login = false })
      F = lfg.install(fake, env)
      F.load()
      fake.fire("ADDON_LOADED", "PlayerCodex", false)
      fake.fire("PLAYER_LOGIN")
      assert.same(ALL, hooked())
      fake.flush()
      assert.same(ALL, hooked())
      assert.same({ "GroupFinder Retail" }, ns.Compat.Active())
    end)

    it("RL-load loaded later: three hooks one frame after its ADDON_LOADED, once", function()
      ns, env, fake = ui.load({ client = "retail", db = { version = 1, client = "retail", notes = NOTES } })
      F = lfg.install(fake, env)
      F.load()
      assert.same({}, hooked())
      fake.flush()
      assert.same(ALL, hooked())
      fake.fire("ADDON_LOADED", lfg.ADDON, false)
      fake.flush()
      assert.same(ALL, hooked())
    end)

    for _, case in ipairs({
      { "only Forever's globals", ALL, "LFGListSearchEntry_Update" },
      { "no tooltip function", { "LFGListUtil_SetSearchEntryTooltip" }, "LFGListUtil_SetSearchEntryTooltip" },
      { "no applicant update", { "LFGListApplicationViewer_UpdateApplicantMember" }, "LFGListApplicationViewer_UpdateApplicantMember" },
    }) do
      it("RL-missing with " .. case[1] .. ": activate returns false and the name, and no hook is made", function()
        ns, env, fake = ui.load({ client = "retail", db = { version = 1, client = "retail", notes = NOTES } })
        F = lfg.install(fake, env)
        for _, n in ipairs({ "LFGBrowseSearchEntry_Update", "LFGBrowseSearchEntryTooltip_UpdateAndShow" }) do
          addon.assign(env, n, function() end)
        end
        F.load({ without = case[2] })
        fake.flush()
        assert.same({}, hooked())
        assert.same({ "GroupFinder Retail adapter off: " .. case[3] .. " is missing" }, notes())
        assert.same({}, ns.Compat.Active())
      end)
    end

    it("RL-boot the whole TOC, then a row update draws a marker, a hover lists the note, an applicant gets its block", function()
      ns, env, fake = ui.load({ client = "retail", db = { version = 1, client = "retail", notes = NOTES }, files = ui.FILES })
      F = lfg.install(fake, env)
      F.load()
      fake.flush()
      F.results[1] = listing("Chill keys", "Thrallica-Silvermoon")
      local row = F.row(1)
      assert.is_true(rowSlot(row).tex:IsShown())
      fake.hover(row)
      assert.is_truthy(env.GameTooltip.lines[#env.GameTooltip.lines][1]:find("ninja looted the BoE", 1, true))
      F.applicants[3] = { members = { { name = "Jaina-Silvermoon" } } }
      fake.hover(F.applicant(3).Members[1])
      assert.equals(1, blocks(env.GameTooltip))
      assert.same({}, ns.Guard.Errors())
    end)
  end)
end)
