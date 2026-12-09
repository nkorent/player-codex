-- The Group Finder on Forever (TASK-027; LFG-001..004, LFG-007, LFG-008, LFG-010..013,
-- LFG-016..021; SAFE-009; DR-014). Driven through the fake Blizzard_GroupFinder_VanillaStyle
-- (spec/helpers/lfg_forever.lua): rows update and hover as Blizzard's code does, our hooks run
-- through the client's hooksecurefunc and HookScript. Positions come from fake.rect.
local addon = require("spec.helpers.addon")
local lfg = require("spec.helpers.lfg_forever")
local secret = require("spec.helpers.secret")
local style = require("spec.helpers.marker_style")
local ui = require("spec.helpers.ui")

local EPS = 1e-6
local ELLIPSIS = "\226\128\166"
local MEDIA = "Interface\\AddOns\\PlayerCodex\\Media\\"
local CJK = ("\231\149\140"):rep(12) -- 12 x U+754C

local function note(status, comment)
  return { name = "x", status = status, comment = comment or "", created = 1, updated = 1, source = "codex" }
end
local NOTES = {
  ["thrallica doomhammer"] = note("negative", "ninja looted the BoE"), ["garrosh hellscream"] = note("positive", "great healer"),
  ["jaina proudmoore"] = note("neutral"), ["member eighteen"] = note("negative", "left mid-raid"),
}
local function member(name, isLeader) return { name = name, classFilename = "WARRIOR", level = 60, isLeader = isLeader == true } end
local function result(leader, others, extra)
  local members = { member(leader, true) }
  for _, n in ipairs(others or {}) do members[#members + 1] = member(n) end
  local r = { leaderName = leader, numMembers = #members, members = members }
  for k, v in pairs(extra or {}) do r[k] = v end
  return r
end

-- The markers' specs load the TOC without the right-click menu (TASK-034): it hooks the same row update,
-- vets each row while locked (the note flow) and watches the same addon; forever_menu_spec covers it and
-- FL-boot loads the whole TOC.
local FILES = {}
for _, f in ipairs(ui.FILES) do
  if f ~= "Integrations/GroupFinder/ForeverMenu.lua" then FILES[#FILES + 1] = f end
end

local function left(fake, w) return (fake.rect(w)) end
local function right(fake, w) return select(3, fake.rect(w)) end
local function middle(fake, w) local _, b, _, t = fake.rect(w); return (b + t) / 2 end

describe("Group Finder on Forever", function()
  local ns, env, fake, F
  local function boot(opts)
    opts = opts or {}
    ns, env, fake = ui.load({ db = { version = 1, client = "forever", notes = opts.notes or NOTES }, locale = opts.locale, files = FILES })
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
  -- Our regions on a row, in the order the row hook makes them.
  local function slot(row)
    local all = { row:GetRegions() }
    return { lead = { tex = all[8], text = all[9] }, plus = all[10], member = { tex = all[11], text = all[12] }, n = #all - 7 }
  end
  local function ourShown(row)
    local s = slot(row)
    if s.n == 0 then return false end
    return s.lead.tex:IsShown() or s.lead.text:IsShown() or s.plus:IsShown() or s.member.tex:IsShown() or s.member.text:IsShown()
  end
  local function point(fs) local p, rel, rp, x, y = fs:GetPoint(1); return { p, rel, rp, x, y } end
  local function tip() return env.PlayerCodexGroupTooltip end

  describe("FR rows", function()
    it("FR-leader a noted leader: the slot right after the crown, its icon at 16; the name moves by slot and gap", function()
      boot()
      F.results[1] = result("Thrallica Doomhammer", { "Trol Llolo" })
      local row = F.row(1)
      local s = slot(row)
      assert.is_true(s.lead.tex:IsShown())
      assert.equals(MEDIA .. "Status-Negative", s.lead.tex:GetTexture())
      assert.same({ 16, 16 }, { s.lead.tex:GetSize() })
      assert.equals(16, ns.Icons.SIZES.row)
      assert.is_true(math.abs(left(fake, s.lead.tex) - right(fake, row.PartyIcon)) < EPS)
      assert.is_true(math.abs(middle(fake, s.lead.tex) - middle(fake, row.Name)) < EPS)
      assert.same({ "TOPLEFT", row.PartyIcon, "TOPRIGHT", 16 + 4, 0 }, point(row.Name))
      assert.is_false(s.plus:IsShown())
      assert.is_false(s.member.tex:IsShown())
      assert.is_true(right(fake, s.lead.tex) + 4 - EPS <= left(fake, row.Name))
      assert.equals(0, row.Name.width) -- a short name keeps its width: as wide as its text
    end)

    it("FR-member only a member noted: + in the member's hue and the member's icon, from the slot's start", function()
      boot()
      F.results[1] = result("Trol Llolo", { "Garrosh Hellscream" })
      local row = F.row(1)
      local s = slot(row)
      assert.is_false(s.lead.tex:IsShown())
      assert.is_true(s.plus:IsShown())
      assert.equals("+", s.plus:GetText())
      assert.same(style.BYTES.positive, style.bytes(s.plus:GetTextColor()))
      assert.equals(s.member.text:GetFontObject(), s.plus:GetFontObject())
      assert.is_true(math.abs(left(fake, s.plus) - right(fake, row.PartyIcon)) < EPS)
      assert.is_true(math.abs(left(fake, s.member.tex) - (right(fake, s.plus) + 2)) < EPS)
      assert.equals(MEDIA .. "Status-Positive", s.member.tex:GetTexture())
      local plus = s.plus:GetStringWidth()
      assert.same({ "TOPLEFT", row.PartyIcon, "TOPRIGHT", plus + 2 + 16 + 4, 0 }, point(row.Name))
    end)

    it("FR-member a noted leader and members: the leader's icon, then + and the most severe member's", function()
      boot()
      F.results[1] = result("Garrosh Hellscream", { "Jaina Proudmoore", "Thrallica Doomhammer" })
      local s = slot(F.row(1))
      assert.equals(MEDIA .. "Status-Positive", s.lead.tex:GetTexture())
      assert.equals(MEDIA .. "Status-Negative", s.member.tex:GetTexture())
      assert.same(style.BYTES.negative, style.bytes(s.plus:GetTextColor()))
      assert.is_true(math.abs(left(fake, s.plus) - (right(fake, s.lead.tex) + 2)) < EPS)
    end)

    it("FR-solo a noted solo player: the slot where the name starts, crown TOPLEFT +5", function()
      boot()
      F.results[1] = result("Thrallica Doomhammer")
      local row = F.row(1)
      local s = slot(row)
      assert.is_true(math.abs(left(fake, s.lead.tex) - (left(fake, row.PartyIcon) + 5)) < EPS)
      assert.same({ "TOPLEFT", row.PartyIcon, "TOPLEFT", 5 + 16 + 4, 0 }, point(row.Name))
      assert.is_false(s.plus:IsShown())
    end)

    it("FR-twice running the row hook again for one update moves the name once", function()
      boot()
      F.results[1] = result("Thrallicaxyz Doomhammerxyz", { "Garrosh Hellscream" })
      local row = F.row(1)
      local before, width = point(row.Name), row.Name.width
      hookOf("LFGBrowseSearchEntry_Update")(row)
      hookOf("LFGBrowseSearchEntry_Update")(row)
      assert.same(before, point(row.Name))
      assert.equals(width, row.Name.width)
      assert.equals(5, slot(row).n) -- no second set of regions
    end)

    it("FR-pool a row reused for a listing with nobody noted: no marker, Blizzard's offset and width", function()
      boot()
      F.results[1] = result("Thrallicaxyz Doomhammerxyz", { "Garrosh Hellscream" })
      F.results[2] = result("Trolllolo Longsurnamexy", { "Anyone Else" })
      F.results[3] = result("Nobody Noted")
      local row = F.row(1)
      assert.is_true(ourShown(row))
      row.resultID = 2
      F.update(row)
      assert.is_false(ourShown(row))
      assert.same({ "TOPLEFT", row.PartyIcon, "TOPRIGHT", 0, 0 }, point(row.Name))
      assert.equals(200, row.Name.width)
      row.resultID = 3
      F.update(row)
      assert.is_false(ourShown(row))
      assert.same({ "TOPLEFT", row.PartyIcon, "TOPLEFT", 5, 0 }, point(row.Name))
      assert.equals(0, row.Name.width)
    end)

    it("FR-setting the next update follows a setting: lfgNotes off hides, the word shows, the icon goes", function()
      boot()
      F.results[1] = result("Thrallica Doomhammer")
      local row = F.row(1)
      local s = slot(row)
      assert.is_true(ns.Store.SetSetting("lfgNotes", false))
      F.update(row)
      assert.is_false(ourShown(row))
      assert.same({ "TOPLEFT", row.PartyIcon, "TOPLEFT", 5, 0 }, point(row.Name))
      assert.is_true(ns.Store.SetSetting("lfgNotes", true))
      style.set(ns, false, true)
      F.update(row)
      assert.is_false(s.lead.tex:IsShown())
      assert.is_true(s.lead.text:IsShown())
      assert.equals("Bad", s.lead.text:GetText())
      assert.same(style.BYTES.negative, style.bytes(s.lead.text:GetTextColor()))
      assert.same({ "TOPLEFT", row.PartyIcon, "TOPLEFT", 5 + s.lead.text:GetStringWidth() + 4, 0 }, point(row.Name))
    end)

    it("FR-locked a locked update reads no C_LFGList value, hides our slot and leaves Blizzard's layout", function()
      boot()
      F.results[1] = result("Thrallicaxyz Doomhammerxyz", { "Garrosh Hellscream" })
      local row = F.row(1)
      assert.is_true(ourShown(row))
      lock()
      local calls = F.calls
      F.update(row)
      assert.equals(calls, F.calls)
      assert.is_false(ourShown(row))
      assert.same({ "TOPLEFT", row.PartyIcon, "TOPRIGHT", 0, 0 }, point(row.Name))
      assert.equals(200, row.Name.width)
      unlock()
      F.update(row)
      assert.is_true(ourShown(row))
    end)

    -- Each hook alone: ours shown (a noted row, hovered, placement queued), then locked, then the
    -- hook called with typed secrets: nothing read, nothing of Blizzard's touched, ours hidden.
    for _, case in ipairs({
      { "the row hook", function(S) return { S("string"), S("number"), S("boolean") } end, "LFGBrowseSearchEntry_Update" },
      { "the tooltip hook", function(S) return { S("string"), S("number") } end, "LFGBrowseSearchEntryTooltip_UpdateAndShow" },
      { "the OnHide hook", function(S) return { S("boolean") } end, "OnHide" },
      { "the placement", function() return {} end, "place" },
    }) do
      it("FR-locked " .. case[1] .. ", called with secrets while locked, reads nothing and touches nothing of Blizzard's", function()
        boot()
        F.results[1] = result("Thrallica Doomhammer", { "Garrosh Hellscream" })
        local row = F.row(1)
        local after = ui.spy(env.C_Timer, "After")
        F.hover(row)
        assert.is_true(tip():IsShown() and ourShown(row))
        local place = after.calls[1][2] -- placeHook, queued by the hover
        lock()
        local spies = { ui.spy(ns.Guard, "CanRead"), ui.spy(ns.Guard, "CanReadAll") }
        for _, k in ipairs({ "Get", "Setting", "All", "Count", "Save", "Delete" }) do spies[#spies + 1] = ui.spy(ns.Store, k) end
        for _, k in ipairs({ "Key", "FromChatSender", "FromParts", "FromLink", "Display" }) do spies[#spies + 1] = ui.spy(ns.Names, k) end
        for _, k in ipairs({ "SetPoint", "SetWidth", "SetText" }) do spies[#spies + 1] = ui.spy(row.Name, k) end
        for _, k in ipairs({ "Hide", "Show", "SetPoint" }) do spies[#spies + 1] = ui.spy(F.tooltip, k) end
        local calls, vets = F.calls, fake.secretCalls.canaccessvalue + fake.secretCalls.issecretvalue
        local hook = case[3] == "OnHide" and F.scriptHooks[1][2] or case[3] == "place" and place or hookOf(case[3])
        hook(unpack(case[2](secret.new)))
        local n = 0
        for _, spy in ipairs(spies) do n = n + spy.n end
        assert.equals(0, n)
        assert.equals(calls, F.calls)
        assert.equals(vets, fake.secretCalls.canaccessvalue + fake.secretCalls.issecretvalue)
        assert.is_false(ourShown(row))
        assert.is_false(tip():IsShown())
        assert.same({}, ns.Guard.Errors())
      end)
    end

    it("FR-locked positive control: unlocked, the same spies see the hooks read", function()
      boot()
      F.results[1] = result("Thrallica Doomhammer", { "Garrosh Hellscream" })
      local row = F.row(1)
      local canRead, get = ui.spy(ns.Guard, "CanRead"), ui.spy(ns.Store, "Get")
      local key = ui.spy(ns.Names, "FromChatSender")
      local calls = F.calls
      hookOf("LFGBrowseSearchEntry_Update")(row)
      assert.is_true(canRead.n > 0 and get.n == 2 and key.n == 2)
      assert.is_true(F.calls > calls)
    end)

    it("FR-split the leader part is allotted first, the member part gets what is left", function()
      boot()
      style.set(ns, false, true)
      style.custom(ns, { positive = "Ninjalooters", neutral = "", negative = "Ninjalooters" })
      F.results[1] = result("Thrallica Doomhammer", { "Garrosh Hellscream" })
      local row = F.row(1)
      local s = slot(row)
      local budget = 0.4 * 200
      local lead, rest = s.lead.text:GetText(), s.member.text:GetText()
      assert.equals(ELLIPSIS, lead:sub(-3))
      assert.is_true(#lead > #rest)
      assert.is_true(right(fake, s.member.text) - left(fake, s.lead.text) <= budget + EPS)
      local short = s.member.text:GetStringWidth()
      style.custom(ns, { positive = "Ninjalooters", neutral = "", negative = "" }) -- the leader's word: "Bad"
      F.update(row)
      assert.equals("Bad", s.lead.text:GetText())
      assert.is_true(s.member.text:GetStringWidth() > short)
      assert.is_true(right(fake, s.member.text) - left(fake, s.lead.text) <= budget + EPS)
    end)

    -- zhCN small font, 15 high (spec/helpers/text.lua): a CJK letter 15, a Latin one and "…" 8.25.
    -- Discord and new-player icons: room 159, budget 63.6; the leader's word may take 63.6 less
    -- "+" and an icon (28.25) = 35.35: "界a…" (31.5). The member keeps 63.6 - 31.5 - 12.25 = 19.85,
    -- under "界…" (23.25): its icon.
    it("FR-plus a member part too narrow for one letter and … shows + and the member's icon, word only", function()
      boot({ locale = "zhCN" })
      style.set(ns, false, true)
      style.custom(ns, { positive = CJK, neutral = "", negative = "\231\149\140" .. ("a"):rep(11) })
      F.results[1] = result("Thrallica Doomhammer", { "Garrosh Hellscream" }, { discord = true, newPlayerFriendly = true })
      local row = F.row(1)
      local s = slot(row)
      assert.equals("\231\149\140a" .. ELLIPSIS, s.lead.text:GetText())
      assert.is_true(s.plus:IsShown())
      assert.is_false(s.member.text:IsShown())
      assert.is_true(s.member.tex:IsShown())
      assert.equals(MEDIA .. "Status-Positive", s.member.tex:GetTexture())
      assert.is_true(right(fake, s.member.tex) - left(fake, s.lead.text) <= 0.4 * (200 - 20 - 21) + EPS)
    end)

    it("FR-plus with icon and word, a member part with no room for its word shows + and the icon", function()
      boot()
      style.set(ns, true, true)
      style.custom(ns, { positive = "Ninjalooters", neutral = "", negative = "Ninjalooters" })
      F.results[1] = result("Thrallica Doomhammer", { "Garrosh Hellscream" }, { discord = true, newPlayerFriendly = true })
      local s = slot(F.row(1))
      assert.is_true(s.plus:IsShown() and s.member.tex:IsShown())
      assert.is_false(s.member.text:IsShown())
    end)

    it("FR-secret a name whose width is unreadable gets no slot and keeps Blizzard's anchor and width", function()
      boot()
      F.results[1] = result("Thrallica Doomhammer", { "Garrosh Hellscream" })
      local row = F.row(1)
      local s = secret.new("number")
      row.Name.GetUnboundedStringWidth = function() return s end
      F.update(row)
      assert.is_false(ourShown(row))
      assert.same({ "TOPLEFT", row.PartyIcon, "TOPRIGHT", 0, 0 }, point(row.Name))
      assert.equals(0, row.Name.width)
      assert.is_true(fake.secretCalls.vetted(s))
    end)

    it("FR-secret a secret row handed to the row hook unlocked: nothing drawn, nothing raised", function()
      boot()
      for _, kind in ipairs({ "string", "number", "boolean" }) do
        local v = secret.new(kind)
        hookOf("LFGBrowseSearchEntry_Update")(v)
        assert.is_true(fake.secretCalls.vetted(v))
      end
      assert.equals(0, F.calls)
      assert.same({}, ns.Guard.Errors())
    end)

    it("FR-secret a shown icon whose width is unreadable: no slot, Blizzard's layout kept", function()
      boot()
      F.results[1] = result("Trol Llolo", { "Anyone Else" })
      local row = F.row(1) -- nobody noted: Blizzard's own layout
      F.results[1] = result("Thrallica Doomhammer", { "Trol Llolo" }, { discord = true })
      row.DiscordIcon:Show()
      local s = secret.new("number")
      row.DiscordIcon.GetWidth = function() return s end
      hookOf("LFGBrowseSearchEntry_Update")(row) -- (the fake's own update cannot do sums with a secret)
      assert.is_false(ourShown(row))
      assert.same({ "TOPLEFT", row.PartyIcon, "TOPRIGHT", 0, 0 }, point(row.Name))
      assert.is_true(fake.secretCalls.vetted(s))
    end)

    it("FR-secret an unreadable name offset key: no slot, the name left as it is", function()
      boot()
      F.results[1] = result("Thrallica Doomhammer", { "Trol Llolo" })
      local row = F.row(1)
      local before, width = point(row.Name), row.Name.width
      local s = secret.new("number")
      row.NameGroupOffsetX = s -- read by our hook only (Blizzard's update is not run again)
      hookOf("LFGBrowseSearchEntry_Update")(row)
      assert.is_false(ourShown(row))
      assert.same(before, point(row.Name))
      assert.equals(width, row.Name.width)
      assert.is_true(fake.secretCalls.vetted(s))
    end)

    -- ActivityName hangs off Name (Browse.xml:187-190) and Blizzard never re-anchors it, so a name
    -- shifted by our slot would drag it along: it is counter-anchored to stay where Blizzard puts it.
    local ACTIVITIES = { "Scarlet Monastery - Graveyard", "3 activities" }
    local function activityRect(row) return { fake.rect(row.ActivityName) } end
    local function blizzardActivity(results)
      F.results[1] = results
      assert.is_true(ns.Store.SetSetting("lfgNotes", false))
      local row = F.row(1)
      local rect = activityRect(row)
      assert.is_true(ns.Store.SetSetting("lfgNotes", true))
      return rect, row
    end

    for _, activity in ipairs(ACTIVITIES) do
      for _, shape in ipairs({
        { "a group", function() return result("Thrallica Doomhammer", { "Garrosh Hellscream" }, { activity = activity }) end },
        { "a solo player", function() return result("Thrallica Doomhammer", nil, { activity = activity }) end },
        { "a group with Discord and new-player icons", function()
          return result("Thrallica Doomhammer", { "Garrosh Hellscream" }, { activity = activity, discord = true, newPlayerFriendly = true })
        end },
      }) do
        it("FR-activity " .. shape[1] .. ", " .. activity .. ": drawn exactly where Blizzard's unshifted layout puts it", function()
          boot()
          local rect, row = blizzardActivity(shape[2]())
          F.update(row)
          assert.is_true(ourShown(row))
          assert.is_true(left(fake, row.Name) > select(1, fake.rect(row.PartyIcon)) + 5) -- the name did move
          assert.same(rect, activityRect(row))
          local p, rel, rp = row.ActivityName:GetPoint(1)
          assert.equals("TOPLEFT", p)
          assert.is_true(rel == row.Name) -- still hangs off the name, as Blizzard's XML has it
          assert.equals("BOTTOMLEFT", rp)
        end)
      end
    end

    it("FR-activity in word-only mode, with both, and with a long word: still where Blizzard puts it", function()
      boot()
      style.custom(ns, { positive = "Ninjalooters", neutral = "", negative = "Ninjalooters" })
      for _, mode in ipairs({ style.MODES[2], style.MODES[3] }) do
        style.set(ns, mode[2], mode[3])
        local rect, row = blizzardActivity(result("Thrallica Doomhammer", { "Garrosh Hellscream" }, { activity = ACTIVITIES[1] }))
        F.update(row)
        assert.same(rect, activityRect(row))
      end
    end)

    it("FR-activity running the row hook again moves ActivityName once", function()
      boot()
      local rect, row = blizzardActivity(result("Thrallica Doomhammer", { "Garrosh Hellscream" }, { activity = ACTIVITIES[1] }))
      F.update(row)
      hookOf("LFGBrowseSearchEntry_Update")(row)
      hookOf("LFGBrowseSearchEntry_Update")(row)
      assert.same(rect, activityRect(row))
      local x = select(4, row.ActivityName:GetPoint(1)) -- one slot's counter, not two
      assert.is_true(x < 0 and x == -(left(fake, row.Name) - right(fake, row.PartyIcon)))
    end)

    it("FR-activity a row reused for a listing with nobody noted gets ActivityName back at 0, -2", function()
      boot()
      local _, row = blizzardActivity(result("Thrallica Doomhammer", { "Garrosh Hellscream" }, { activity = ACTIVITIES[1] }))
      F.update(row)
      assert.is_true((select(4, row.ActivityName:GetPoint(1))) < 0)
      F.results[2] = result("Nobody Noted", { "Anyone Else" }, { activity = ACTIVITIES[2] })
      row.resultID = 2
      F.update(row)
      assert.is_false(ourShown(row))
      assert.same({ "TOPLEFT", row.Name, "BOTTOMLEFT", 0, -2 }, { row.ActivityName:GetPoint(1) })
      assert.equals(ACTIVITIES[2], row.ActivityName:GetText())
    end)

    it("FR-activity lfgNotes turned off: the next update restores it to 0, -2", function()
      boot()
      local _, row = blizzardActivity(result("Thrallica Doomhammer", { "Garrosh Hellscream" }, { activity = ACTIVITIES[1] }))
      F.update(row)
      assert.is_true(ns.Store.SetSetting("lfgNotes", false))
      F.update(row)
      assert.same({ "TOPLEFT", row.Name, "BOTTOMLEFT", 0, -2 }, { row.ActivityName:GetPoint(1) })
    end)

    it("FR-activity a lock puts it back at 0, -2 without reading a game value, so a Blizzard-placed name keeps it under it", function()
      boot()
      local _, row = blizzardActivity(result("Thrallica Doomhammer", { "Garrosh Hellscream" }, { activity = ACTIVITIES[1] }))
      F.update(row)
      lock()
      local reads = { ui.spy(ns.Guard, "CanRead"), ui.spy(ns.Store, "Get"), ui.spy(ns.Store, "Setting") }
      local calls = F.calls
      F.update(row) -- Blizzard re-anchors the name to its own place; ours is paused
      for _, spy in ipairs(reads) do assert.equals(0, spy.n) end
      assert.equals(calls, F.calls)
      assert.same({ "TOPLEFT", row.Name, "BOTTOMLEFT", 0, -2 }, { row.ActivityName:GetPoint(1) })
      assert.same({}, ns.Guard.Errors())
    end)

    it("FR-activity a row never noted: ActivityName is not touched at all", function()
      boot()
      F.results[1] = result("Trol Llolo", { "Anyone Else" }, { activity = ACTIVITIES[1] })
      local row = F.row(1)
      local spy = ui.spy(row.ActivityName, "SetPoint")
      F.update(row)
      lock()
      F.update(row)
      assert.equals(0, spy.n)
    end)

    it("FR-secret an unreadable ActivityName: no slot, Blizzard's layout kept", function()
      boot()
      F.results[1] = result("Thrallica Doomhammer", { "Trol Llolo" })
      local row = F.row(1)
      local before, width = point(row.Name), row.Name.width
      local s = secret.new("number")
      row.ActivityName = s
      hookOf("LFGBrowseSearchEntry_Update")(row)
      assert.is_false(ourShown(row))
      assert.same(before, point(row.Name))
      assert.equals(width, row.Name.width)
      assert.is_true(fake.secretCalls.vetted(s))
    end)

    -- Every game value is vetted at its own read (secret values keep their Lua type): one case per
    -- read, each with a row that has our slot up, then the read gone unreadable. Nothing raises, the
    -- slot goes, Blizzard's anchor and width stay, and the secret went through the vet.
    local function drawn(opts)
      boot(opts and opts.boot)
      F.results[1] = result("Thrallica Doomhammer", { "Garrosh Hellscream" }, opts and opts.extra)
      local row = F.row(1)
      assert.is_true(ourShown(row))
      return row
    end
    for _, key in ipairs({ "NameMaxWidth", "NameGroupOffsetX", "NameGroupOffsetY" }) do
      it("FR-secret a group row whose " .. key .. " is unreadable: no slot, nothing raised", function()
        local row = drawn()
        local before, width = point(row.Name), row.Name.width
        local s = secret.new("number")
        row[key] = s
        hookOf("LFGBrowseSearchEntry_Update")(row)
        assert.is_false(ourShown(row))
        assert.same(before, point(row.Name))
        assert.equals(width, row.Name.width)
        assert.is_true(fake.secretCalls.vetted(s))
        assert.same({}, ns.Guard.Errors())
      end)
    end
    for _, key in ipairs({ "NameMaxWidth", "NameSoloOffsetX", "NameSoloOffsetY" }) do
      it("FR-secret a solo row whose " .. key .. " is unreadable: no slot, nothing raised", function()
        boot()
        F.results[1] = result("Thrallica Doomhammer")
        local row = F.row(1)
        assert.is_true(ourShown(row))
        local before, width = point(row.Name), row.Name.width
        local s = secret.new("number")
        row[key] = s
        hookOf("LFGBrowseSearchEntry_Update")(row)
        assert.is_false(ourShown(row))
        assert.same(before, point(row.Name))
        assert.equals(width, row.Name.width)
        assert.is_true(fake.secretCalls.vetted(s))
        assert.same({}, ns.Guard.Errors())
      end)
    end

    -- A readable value that is no number where a number is read (indexing or adding it would raise).
    for _, key in ipairs({ "NameMaxWidth", "NameGroupOffsetX", "NameGroupOffsetY" }) do
      it("FR-secret a group row whose " .. key .. " is a readable string: no slot, nothing raised", function()
        local row = drawn()
        local before = point(row.Name)
        row[key] = "wide"
        hookOf("LFGBrowseSearchEntry_Update")(row)
        assert.is_false(ourShown(row))
        assert.same(before, point(row.Name))
        assert.same({}, ns.Guard.Errors())
      end)
    end

    -- A value that is no table where a frame or an API table is read: a secret (it keeps its type),
    -- and a readable number or string (indexing either would raise).
    local function misfits(S) return { S("number"), 7, "oops" } end
    for _, key in ipairs({ "PartyIcon", "Name", "ActivityName" }) do
      for i, label in ipairs({ "a secret", "a number", "a string" }) do
        it("FR-secret row." .. key .. " is " .. label .. ": no slot, nothing raised", function()
          local row = drawn()
          local before = point(row.Name)
          local v = misfits(secret.new)[i]
          row[key] = v
          hookOf("LFGBrowseSearchEntry_Update")(row)
          assert.is_false(ourShown(row))
          assert.same({}, ns.Guard.Errors())
          if key ~= "Name" then assert.same(before, point(row.Name)) end
          if i == 1 then assert.is_true(fake.secretCalls.vetted(v)) end
        end)
      end
    end
    for _, key in ipairs({ "DiscordIcon", "NewPlayerFriendlyIcon" }) do
      for i, label in ipairs({ "a secret", "a number", "a string" }) do
        it("FR-secret row." .. key .. " is " .. label .. ": taken as absent, nothing raised", function()
          local row = drawn()
          local v = misfits(secret.new)[i]
          row[key] = v
          hookOf("LFGBrowseSearchEntry_Update")(row)
          assert.is_true(ourShown(row))
          assert.same({}, ns.Guard.Errors())
          if i == 1 then assert.is_true(fake.secretCalls.vetted(v)) end
        end)
      end
    end
    for _, call in ipairs({ "GetSearchResultInfo", "GetSearchResultPlayerInfo" }) do
      for i, label in ipairs({ "a secret", "a number", "a string" }) do
        it("FR-secret C_LFGList." .. call .. " answers " .. label .. ": the noted ones it names are skipped, nothing raised", function()
          local row = drawn()
          local v = misfits(secret.new)[i]
          env.C_LFGList[call] = function() return v end
          hookOf("LFGBrowseSearchEntry_Update")(row)
          assert.same({}, ns.Guard.Errors())
          if call == "GetSearchResultInfo" then assert.is_false(ourShown(row)) end
          if i == 1 then assert.is_true(fake.secretCalls.vetted(v)) end
        end)
      end
    end

    it("FR-secret a secret leader name with a noted member: the slot cannot be sized, so none; nothing raised", function()
      boot()
      F.results[1] = result("Garrosh Hellscream", { "Thrallica Doomhammer" })
      local row = F.row(1)
      assert.is_true(ourShown(row))
      local s = secret.new("string")
      F.results[1].leaderName = s
      F.update(row) -- the name's widths read as secret now
      assert.is_false(ourShown(row))
      assert.same({}, ns.Guard.Errors())
      assert.same({ "TOPLEFT", row.Name, "BOTTOMLEFT", 0, -2 }, { row.ActivityName:GetPoint(1) })
      assert.same({ "TOPLEFT", row.PartyIcon, "TOPRIGHT", 0, 0 }, point(row.Name))
    end)

    -- DR-014 / no taint: our hooks mutate Blizzard's frames and regions only by the plan's documented
    -- Name and ActivityName re-anchor and the Name width (our own regions are made on the row: Create* is
    -- not recorded). Called one by one, unlocked, every set, hide, show or script call is logged.
    local MUTATORS = { "^Set", "^Clear", "^Hide$", "^Show$", "^Enable", "^Adjust", "^HookScript$", "^Stop", "^Register", "^Unregister" }
    local function record(objects)
      local log = {}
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
      return log
    end
    local function blizzardObjects(row)
      return { row = row, PartyIcon = row.PartyIcon, Name = row.Name, DiscordIcon = row.DiscordIcon, Level = row.Level,
        ClassIcon = row.ClassIcon, NewPlayerFriendlyIcon = row.NewPlayerFriendlyIcon, ActivityName = row.ActivityName,
        DataDisplay = row.DataDisplay, tooltip = F.tooltip, UIParent = env.UIParent }
    end

    it("FR-nointerference unlocked, the row hook calls only Name:SetPoint and ActivityName:SetPoint on Blizzard's frames", function()
      boot()
      F.results[1] = result("Trol Llolo", { "Garrosh Hellscream" }) -- a short name: no narrowing
      local row = F.row(1)
      assert.is_true(ourShown(row))
      local log = record(blizzardObjects(row))
      hookOf("LFGBrowseSearchEntry_Update")(row)
      assert.same({ "Name:SetPoint", "ActivityName:SetPoint" }, log)
    end)

    it("FR-nointerference a name too long for its room: also Name:SetWidth, and nothing else", function()
      boot()
      F.results[1] = result("Thrallicaxyz Doomhammerxyz", { "Garrosh Hellscream" }, { discord = true, newPlayerFriendly = true })
      local row = F.row(1)
      local log = record(blizzardObjects(row))
      hookOf("LFGBrowseSearchEntry_Update")(row)
      assert.same({ "Name:SetWidth", "Name:SetPoint", "ActivityName:SetPoint" }, log)
    end)

    it("FR-nointerference the tooltip hook, the placement and the OnHide hook call nothing that mutates Blizzard's frames", function()
      local row = drawn()
      F.hover(row) -- ours made, placed
      fake.flush()
      F.leave()
      local log = record(blizzardObjects(row))
      hookOf("LFGBrowseSearchEntryTooltip_UpdateAndShow")(F.tooltip, 1)
      fake.flush() -- the placement
      F.scriptHooks[1][2]() -- OnHide
      assert.same({}, log)
    end)

    it("FR-delisted a row whose result went away hides our slot", function()
      boot()
      F.results[1] = result("Thrallica Doomhammer")
      local row = F.row(1)
      F.results[1] = nil
      F.update(row)
      assert.is_false(row:IsShown())
      assert.is_false(ourShown(row))
    end)
  end)

  describe("FT tooltip", function()
    it("FT-show a noted listing: ours under Blizzard's at its left edge, owned by it, made on first need", function()
      boot()
      F.results[1] = result("Trol Llolo", { "Anyone Else" })
      F.results[2] = result("Thrallica Doomhammer", { "Garrosh Hellscream" })
      F.hover(F.row(1))
      assert.is_nil(tip())
      F.leave()
      F.hover(F.row(2, 100, 500))
      assert.is_true(tip():IsShown())
      assert.equals(F.tooltip, tip():GetOwner())
      assert.equals("|T" .. MEDIA .. "Logo:12|t Player Codex", tip().lines[1][1])
      assert.equals(268, tip():GetMinimumWidth())
      assert.equals("TOOLTIP", tip().strata) -- as Blizzard's (Browse.xml:361)
      for _, flushed in ipairs({ false, true }) do
        if flushed then fake.flush() end
        local bl, bb = F.clamped(F.tooltip)
        local l, _, _, t = fake.rect(tip())
        assert.equals(bl, l)
        assert.equals(bb - 2, t)
      end
    end)

    it("FT-show waits one frame to place it, with one timer however often Blizzard refreshes", function()
      boot()
      F.results[1] = result("Thrallica Doomhammer")
      local row = F.row(1)
      local timers = #fake.timerDelays
      F.hover(row)
      F.update(row) -- the hovered row refreshes: UpdateAndShow again
      assert.same({ 0 }, { unpack(fake.timerDelays, timers + 1) })
    end)

    it("FT-edge no room below: to the right; no room right either: to the left", function()
      boot()
      F.results[1] = result("Thrallica Doomhammer", { "Garrosh Hellscream" })
      F.hover(F.row(1, 100, 120))
      fake.flush()
      assert.same({ "TOPLEFT", F.tooltip, "TOPRIGHT", 2, 0 }, point(tip()))
      local l, b, r, t = fake.rect(tip())
      assert.is_true(l >= 0 and b >= 0 and r <= 1024 and t <= 768)
      F.leave()
      F.hover(F.row(1, 500, 120))
      fake.flush()
      assert.same({ "TOPRIGHT", F.tooltip, "TOPLEFT", -2, 0 }, point(tip()))
      l, b, r, t = fake.rect(tip())
      assert.is_true(l >= 0 and b >= 0 and r <= 1024 and t <= 768)
      local bl = F.clamped(F.tooltip)
      assert.is_true(r <= bl)
    end)

    it("FT-edge a refresh while shown keeps the spot; room below but past the screen's right edge: left", function()
      boot()
      F.results[1] = result("Thrallica Doomhammer", { "Garrosh Hellscream" })
      local row = F.row(1, 100, 120)
      F.hover(row)
      fake.flush()
      F.update(row) -- Blizzard refreshes the hovered row: ours stays where it is until placed again
      assert.same({ "TOPLEFT", F.tooltip, "TOPRIGHT", 2, 0 }, point(tip()))
      F.leave()
      F.hover(F.row(1, 100, 600)) -- a new show starts under Blizzard's again
      assert.same({ "TOPLEFT", F.tooltip, "BOTTOMLEFT", 0, -2 }, point(tip()))
      F.leave()
      F.hover(F.row(1, 700, 600)) -- Blizzard's clamped to 824..1024: under it ours would end at 1112
      fake.flush()
      assert.same({ "TOPRIGHT", F.tooltip, "TOPLEFT", -2, 0 }, point(tip()))
    end)

    it("FT-edge none of the three fits: under Blizzard's, clamped to the screen", function()
      boot({ notes = (function()
        local n = {}
        for i = 1, 6 do n[("player%d surname"):format(i)] = note("negative", ("ninja looted the BoE again "):rep(4)) end
        return n
      end)() })
      local others = {}
      for i = 2, 6 do others[#others + 1] = ("Player%d Surname"):format(i) end
      F.results[1] = result("Player1 Surname", others)
      F.hover(F.row(1, 100, 120))
      fake.flush()
      assert.same({ "TOPLEFT", F.tooltip, "BOTTOMLEFT", 0, -2 }, point(tip()))
      assert.is_true(tip().clamped) -- SetClampedToScreen(true)
      local l, b, r, t = F.clamped(tip())
      assert.is_true(l >= 0 and b >= 0 and r <= 1024 and t <= 768)
      assert.is_true(tip():GetHeight() > select(4, F.clamped(F.tooltip)))
    end)

    it("FT-edge an unreadable position of Blizzard's tooltip: under it, nothing compared", function()
      boot()
      F.results[1] = result("Thrallica Doomhammer", { "Garrosh Hellscream" })
      local row = F.row(1, 100, 120) -- no room below: a readable position would go right
      local s = secret.new("number")
      F.tooltip.GetLeft = function() return s end
      F.hover(row)
      fake.flush()
      assert.same({ "TOPLEFT", F.tooltip, "BOTTOMLEFT", 0, -2 }, point(tip()))
      assert.is_true(fake.secretCalls.vetted(s))
    end)

    local function below() return { "TOPLEFT", F.tooltip, "BOTTOMLEFT", 0, -2 } end
    local function beside() return { "TOPLEFT", F.tooltip, "TOPRIGHT", 2, 0 } end

    it("FT-refresh after it was placed, a refresh that makes ours not fit queues one more placement and moves it", function()
      boot()
      F.results[1] = result("Thrallica Doomhammer", { "Garrosh Hellscream" })
      local row = F.row(1, 100, 600)
      F.hover(row)
      fake.flush()
      assert.same(below(), point(tip()))
      F.tipHeight = 700 -- Blizzard's tooltip grew with the refresh: nothing left below it
      local timers = #fake.timerDelays
      F.update(row)
      assert.same({ 0 }, { unpack(fake.timerDelays, timers + 1) })
      fake.flush()
      assert.same(beside(), point(tip()))
    end)

    it("FT-lock a lock that arrives while a placement is queued does not strand the next show", function()
      boot()
      F.results[1] = result("Thrallica Doomhammer", { "Garrosh Hellscream" })
      local row = F.row(1, 100, 120) -- no room below: a placed tooltip goes right
      F.hover(row)
      lock()
      fake.flush() -- the queued placement runs paused
      unlock()
      F.leave()
      F.hover(row)
      fake.flush()
      assert.same(beside(), point(tip()))
    end)

    it("FT-hide a placement still queued when Blizzard's tooltip hid leaves ours where it was", function()
      boot()
      F.results[1] = result("Thrallica Doomhammer", { "Garrosh Hellscream" })
      F.hover(F.row(1, 100, 120)) -- placed right if it ran
      F.leave()
      fake.flush()
      assert.same(below(), point(tip()))
      assert.is_false(tip():IsShown())
    end)

    it("FT-hide two rows in one frame: one placement, by the second row's geometry", function()
      boot()
      F.results[1] = result("Thrallica Doomhammer", { "Garrosh Hellscream" })
      local a, b = F.row(1, 100, 600), F.row(1, 100, 120)
      F.hover(a)
      F.leave()
      F.hover(b)
      fake.flush()
      assert.same(beside(), point(tip()))
    end)

    it("FT-refresh the listing losing its noted players while shown hides ours", function()
      boot()
      F.results[1] = result("Thrallica Doomhammer", { "Garrosh Hellscream" })
      local row = F.row(1)
      F.hover(row)
      assert.is_true(tip():IsShown())
      F.results[1] = result("Trol Llolo", { "Anyone Else" }) -- members left, the row was reused
      F.update(row)
      assert.is_false(tip():IsShown())
    end)

    it("FT-refresh the content is rebuilt, not added to, when the listing changes while shown", function()
      boot()
      F.results[1] = result("Thrallica Doomhammer")
      local row = F.row(1)
      F.hover(row)
      assert.equals(3, tip():NumLines()) -- the logo, the leader, the word
      F.results[1] = result("Thrallica Doomhammer", { "Garrosh Hellscream" })
      F.update(row)
      assert.equals(5, tip():NumLines())
      assert.is_truthy(tip().lines[4][1]:find("Garrosh Hellscream", 1, true))
      F.leave()
      F.hover(row)
      assert.equals(5, tip():NumLines()) -- as a fresh show
    end)

    it("FT-edge neither side has the width: under Blizzard's, clamped; ours still gets one placement", function()
      boot()
      F.results[1] = result("Thrallica Doomhammer", { "Garrosh Hellscream" })
      env.UIParent:SetSize(700, 768)
      F.hover(F.row(1, -50, 120)) -- Blizzard's at 270..470: ours (288) fits neither to its right (760) nor to its left
      fake.flush()
      assert.same(below(), point(tip()))
    end)

    it("FT-edge right fits to the exact pixel, and not a pixel less: then to the left", function()
      boot()
      F.results[1] = result("Thrallica Doomhammer", { "Garrosh Hellscream" })
      local row = F.row(1, 100, 120)
      F.hover(row)
      local w, r = tip():GetWidth(), select(3, F.clamped(F.tooltip))
      env.UIParent:SetSize(r + 2 + w, 768)
      fake.flush()
      assert.same(beside(), point(tip()))
      F.leave()
      env.UIParent:SetSize(r + 2 + w - 0.5, 768)
      F.hover(row)
      fake.flush()
      assert.same({ "TOPRIGHT", F.tooltip, "TOPLEFT", -2, 0 }, point(tip()))
    end)

    for _, case in ipairs({
      { "Blizzard's left", function(s) F.tooltip.GetLeft = function() return s end end },
      { "Blizzard's right", function(s) F.tooltip.GetRight = function() return s end end },
      { "Blizzard's top", function(s) F.tooltip.GetTop = function() return s end end },
      { "Blizzard's bottom", function(s) F.tooltip.GetBottom = function() return s end end },
      { "our width", function(s) tip().GetWidth = function() return s end end },
      { "our height", function(s) tip().GetHeight = function() return s end end },
      { "the screen's width", function(s) env.UIParent.GetWidth = function() return s end end },
    }) do
      it("FT-edge " .. case[1] .. " unreadable: under Blizzard's, nothing compared, nothing raised", function()
        boot()
        F.results[1] = result("Thrallica Doomhammer", { "Garrosh Hellscream" })
        local row = F.row(1, 100, 120) -- a readable position would go right
        F.hover(row)
        local s = secret.new("number")
        case[2](s)
        fake.flush()
        assert.same(below(), point(tip()))
        assert.is_true(fake.secretCalls.vetted(s))
        assert.same({}, ns.Guard.Errors())
      end)
    end

    it("FT-hide Blizzard's tooltip hiding hides ours", function()
      boot()
      F.results[1] = result("Thrallica Doomhammer")
      F.hover(F.row(1))
      assert.is_true(tip():IsShown())
      F.leave()
      assert.is_false(tip():IsShown())
      fake.flush() -- a queued placement does not bring it back
      assert.is_false(tip():IsShown())
    end)

    it("FT-lock a restriction starting while ours shows: the next hook hides it and reads nothing", function()
      boot()
      F.results[1] = result("Thrallica Doomhammer")
      local row = F.row(1)
      F.hover(row)
      lock()
      local calls = F.calls
      F.update(row) -- the hovered row refreshes: row hook, then tooltip hook
      assert.is_false(tip():IsShown())
      assert.equals(calls, F.calls)
      fake.flush()
      assert.is_false(tip():IsShown())
    end)

    it("FT-none a listing with nobody noted leaves ours hidden", function()
      boot()
      F.results[1] = result("Thrallica Doomhammer")
      F.results[2] = result("Trol Llolo")
      F.hover(F.row(1))
      F.leave()
      F.hover(F.row(2))
      assert.is_false(tip():IsShown())
    end)

    it("FT-off with lfgNotes off ours never shows", function()
      boot()
      assert.is_true(ns.Store.SetSetting("lfgNotes", false))
      F.results[1] = result("Thrallica Doomhammer")
      F.hover(F.row(1))
      fake.flush()
      assert.is_true(tip() == nil or not tip():IsShown())
    end)

    it("FT-raid member 18 of 25 is listed, though Blizzard's tooltip lists no member", function()
      boot()
      local others = {}
      for i = 2, 25 do others[#others + 1] = i == 18 and "Member Eighteen" or ("Member%d Surname"):format(i) end
      F.results[1] = result("Trol Llolo", others)
      F.hover(F.row(1))
      assert.same({ "Trol Llolo" }, F.listed)
      assert.equals(style.ICON13.negative .. "Member Eighteen", tip().lines[2][1])
    end)
  end)

  describe("FL loading", function()
    local function notes()
      local out, inside = {}, false
      for _, line in ipairs(ns.Guard.DebugReport()) do
        if line == "Notes:" then inside = true
        elseif inside and line:sub(1, 4) == "  - " then out[#out + 1] = line:sub(5)
        else inside = false end
      end
      return out
    end
    local function hooked()
      local out = {}
      for _, h in ipairs(fake.hooks) do
        if h.name ~= "UninviteUnit" then out[#out + 1] = h.name end -- TASK-051: Group's kick hook, not the Group Finder's
      end
      for _, h in ipairs(F and F.scriptHooks or {}) do out[#out + 1] = h[1] end
      return out
    end
    local ALL = { "LFGBrowseSearchEntry_Update", "LFGBrowseSearchEntryTooltip_UpdateAndShow", "OnHide" }

    it("FL-load loaded at login: three hooks at PLAYER_LOGIN, once", function()
      ns, env, fake = ui.load({ db = { version = 1, notes = NOTES }, login = false, files = FILES })
      F = lfg.install(fake, env)
      F.load()
      fake.fire("ADDON_LOADED", "PlayerCodex", false)
      fake.fire("PLAYER_LOGIN")
      assert.same(ALL, hooked())
      fake.flush()
      assert.same(ALL, hooked())
      -- TASK-035: the /who list loads with the addon (TOC:23-24) and its watcher activates too
      assert.same({ "GroupFinder", "ListsWho" }, ns.Compat.Active())
    end)

    it("FL-load loaded later: three hooks one frame after its ADDON_LOADED, once", function()
      ns, env, fake = ui.load({ db = { version = 1, notes = NOTES }, files = FILES })
      F = lfg.install(fake, env)
      F.load()
      assert.same({}, hooked())
      fake.flush()
      assert.same(ALL, hooked())
      fake.fire("ADDON_LOADED", lfg.ADDON, false)
      fake.flush()
      assert.same(ALL, hooked())
    end)

    -- TASK-035: each case also carries the /who list's note and Active() (ListsWho shares the addon).
    local WHO_OFF = "ListsWho adapter off: LFGWhoListFrame.ScrollBox is missing"
    for _, case in ipairs({
      { "only Retail's globals", { retail = true }, "LFGBrowseSearchEntry_Update", { WHO_OFF }, {} },
      { "no tooltip update", { without = { "LFGBrowseSearchEntryTooltip_UpdateAndShow" } },
        "LFGBrowseSearchEntryTooltip_UpdateAndShow", {}, { "ListsWho" } },
      { "no tooltip frame", { without = { "LFGBrowseSearchEntryTooltip" } }, "LFGBrowseSearchEntryTooltip", {},
        { "ListsWho" } },
    }) do
      it("FL-missing with " .. case[1] .. ": no hook at all, and the debug note names it", function()
        ns, env, fake = ui.load({ db = { version = 1, notes = NOTES }, files = FILES })
        F = lfg.install(fake, env)
        F.load(case[2])
        fake.flush()
        assert.same({}, hooked())
        local want = { "GroupFinder adapter off: " .. case[3] .. " is missing" }
        for _, n in ipairs(case[4]) do want[#want + 1] = n end
        assert.same(want, notes())
        assert.same(case[5], ns.Compat.Active())
      end)
    end

    it("FL-missing a tooltip that is no frame with HookScript counts as missing", function()
      ns, env, fake = ui.load({ db = { version = 1, notes = NOTES }, files = FILES })
      F = lfg.install(fake, env)
      F.load({ without = { "LFGBrowseSearchEntryTooltip" } })
      addon.assign(env, "LFGBrowseSearchEntryTooltip", { Show = function() end })
      fake.flush()
      assert.same({}, hooked())
      assert.same({ "GroupFinder adapter off: LFGBrowseSearchEntryTooltip is missing" }, notes())
    end)

    it("FL-boot the whole TOC, then a Blizzard update draws a marker and a hover fills the tooltip", function()
      ns, env, fake = ui.load({ db = { version = 1, notes = NOTES }, files = ui.FILES })
      F = lfg.install(fake, env)
      F.load()
      fake.flush()
      F.results[1] = result("Thrallica Doomhammer", { "Garrosh Hellscream" })
      local row = F.row(1)
      assert.is_true(slot(row).lead.tex:IsShown())
      F.hover(row)
      assert.is_truthy(tip().lines[3][1]:find("ninja looted the BoE", 1, true))
      assert.same({}, ns.Guard.Errors())
    end)
  end)
end)
