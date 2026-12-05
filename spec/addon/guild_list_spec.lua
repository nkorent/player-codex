-- The guild and community member list surface (Integrations/Lists/Guild.lua, TASK-037; SOC-002..008,
-- -010, -014; MARK-018; SAFE-005/006/009; DR-016) on both clients, driven through the member list
-- fake (spec/helpers/communities.lua): the status icon alone at 13 (12 for a member on the mobile
-- app), centred in the 18-unit gap (16 there) between the class icon and the name in the roster view; no marker in the compact view; the note
-- on hover (Blizzard's tooltip, or the core's own where Blizzard shows none). Positions come from
-- fake.rect.
local communities = require("spec.helpers.communities")
local secret = require("spec.helpers.secret")
local style = require("spec.helpers.marker_style")
local ui = require("spec.helpers.ui")

local EPS = 1e-6
local MEDIA = "Interface\\AddOns\\PlayerCodex\\Media\\Status-"
local CJK12 = ("\231\149\140"):rep(12)
local LONG = "Raid leader on Tuesdays and Thursdays, officer alt" -- cuts Note (93): Blizzard's tooltip shows

local function note(status, comment)
  return { name = "x", status = status, comment = comment or "", created = 1, updated = 1, source = "codex" }
end
local NOTES = {
  ["thrallica doomhammer"] = note("negative", "ninja looted the BoE"), ["garrosh hellscream"] = note("positive", "great healer"),
  ["thrallica-argentdawn"] = note("negative", "ninja looted the BoE"), ["garrosh-silvermoon"] = note("positive", "great healer"),
  ["thrallica"] = note("negative", "first name only"), ["ta do"] = note("negative", "short name"),
}
local NAMES = {
  forever = { bad = "Thrallica Doomhammer", good = "Garrosh Hellscream", none = "Jaina Proudmoore", fit = "Ta Do",
    fitNote = "short name" },
  retail = { bad = "Thrallica", good = "Garrosh-Silvermoon", none = "Jaina", fit = "Thrallica", fitNote = "ninja looted the BoE" },
}

local function member(name, extra)
  local m = { name = name, classID = 1, race = 2, level = 60, presence = communities.PRESENCE.Online, zone = "Orgrimmar",
    guildRank = "Member" }
  for k, v in pairs(extra or {}) do m[k] = v end
  return m
end

local function point(r, i) local p, rel, rp, x, y = r:GetPoint(i or 1); return { p, rel, rp, x, y } end

describe("the guild member list surface", function()
  local ns, env, fake, C

  local function boot(client, opts)
    opts = opts or {}
    ns, env, fake = ui.load({ client = client, db = { version = 1, client = client, notes = NOTES }, login = opts.login })
    C = communities.install(fake, env)
    if not opts.later and opts.login ~= false then
      C.load()
      fake.flush()
    end
  end
  local function left(w) return (fake.rect(w)) end
  local function right(w) return (select(3, fake.rect(w))) end
  local function middle(w) local _, b, _, t = fake.rect(w); return (b + t) / 2 end
  local function slot(row)
    local all = { row:GetRegions() }
    return { tex = all[communities.REGIONS + 1], text = all[communities.REGIONS + 2], n = #all - communities.REGIONS }
  end
  local function marked(row)
    local s = slot(row)
    return s.n > 0 and (s.tex:IsShown() or s.text:IsShown())
  end
  local function cb() return C.callbacks()[1] end
  -- Runs our callback again on the row, as the registry would after another addon's change.
  local function again(row) cb().func(cb().owner, row, row:GetElementData()) end
  -- Rect, every point (the frame it hangs from by name), shown and text of each of Blizzard's
  -- regions on the row.
  local function snapshot(row)
    local nf = row.NameFrame
    local parts = { row = row, NameFrame = nf, PresenceIcon = nf.PresenceIcon, Name = nf.Name, RankIcon = nf.RankIcon,
      Level = row.Level, Class = row.Class, Zone = row.Zone, Rank = row.Rank, Note = row.Note }
    local function named(rel)
      for k, r in pairs(parts) do if rawequal(r, rel) then return k end end
      return tostring(rel)
    end
    local out = {}
    for k, r in pairs(parts) do
      if k ~= "row" then
        local pts = {}
        for i = 1, r:GetNumPoints() do
          local p = point(r, i)
          p[2] = named(p[2])
          pts[i] = p
        end
        out[k] = { { fake.rect(r) }, pts, r:IsShown(), r.GetText and r:GetText() or nil, r:GetWidth() }
      end
    end
    return out
  end
  local function texts() local out = {}; for i, l in ipairs(fake.tooltip.lines) do out[i] = l[1] end; return out end
  local function ours()
    for _, l in ipairs(fake.tooltip.lines) do if l.right == ns.L["Player Codex"] then return true end end
    return false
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
  -- The icon sits in the gap: at least 2 clear of the class icon and of the name frame, centred 9
  -- past the class icon's right edge, level with its middle.
  -- size: the icon's width (13 unless said); neighbour: what ends the gap on the right (the name frame, or
  -- the presence icon of a member on the mobile app, which sits 2 left of it).
  local function inGap(row, centre, size, neighbour)
    centre = centre or 9
    local s = slot(row)
    local cr, nl = right(row.Class), left(neighbour or row.NameFrame)
    local tl, tr = left(s.tex), right(s.tex)
    assert.is_true(math.abs((tr - tl) - (size or 13)) < EPS, ("width %s"):format(tr - tl))
    assert.is_true(tl - cr >= 2 - EPS and nl - tr >= 2 - EPS, ("%s %s %s %s"):format(cr, tl, tr, nl))
    assert.is_true(math.abs((tl + tr) / 2 - (cr + centre)) < EPS, ("%s %s"):format((tl + tr) / 2, cr))
    assert.is_true(math.abs(middle(s.tex) - middle(row.Class)) < EPS)
  end

  after_each(function()
    assert.same({}, env.errors)
    assert.same({}, ns.Guard.Errors())
  end)

  for _, client in ipairs({ "forever", "retail" }) do
    local N = NAMES[client]
    describe("GU-roster on " .. client, function()
      local modes = { style.MODES[1], style.MODES[2], style.MODES[3], { "own CJK words, both", true, true, CJK12 } }
      for _, mode in ipairs(modes) do
        it("GU-roster " .. mode[1] .. ": the status icon alone at 13, centred in the gap, 2 clear each side; Blizzard's row unchanged", function()
          local function run(on)
            boot(client)
            style.set(ns, mode[2], mode[3])
            if mode[4] then style.custom(ns, { positive = mode[4], neutral = mode[4], negative = mode[4] }) end
            if not on then ns.Store.SetSetting("listMarkers", false) end
            C.members = { member(N.bad, { memberNote = LONG }), member(N.none) }
            C.open("roster")
            return C.row(1), C.row(2)
          end
          local row, other = run(true)
          local s = slot(row)
          assert.is_true(s.tex:IsShown())
          assert.is_false(s.text:IsShown())
          assert.same({ 13, 13 }, { s.tex:GetWidth(), s.tex:GetHeight() })
          assert.equals(MEDIA .. "Negative", s.tex:GetTexture())
          inGap(row)
          assert.equals(0, slot(other).n)
          local with = snapshot(row)
          row = run(false)
          assert.same(snapshot(row), with)
        end)
      end

      it("GU-roster hovering a cut row: Blizzard's lines, then the note block, shown again to resize", function()
        local function run(on)
          boot(client)
          if not on then ns.Store.SetSetting("listMarkers", false) end
          C.members = { member(N.bad, { memberNote = LONG }) }
          C.open("roster")
          local shows = ui.spy(fake.tooltip, "Show")
          fake.hover(C.row(1))
          return texts(), shows.n
        end
        local blizzard, n = run(false)
        assert.equals(1, n)
        assert.same({ N.bad, "Member", "Level 60 Orc Warrior", "Orgrimmar", "Note: " .. LONG }, blizzard)
        local all, m = run(true)
        assert.equals(2, m)
        for i, line in ipairs(blizzard) do assert.equals(line, all[i]) end
        local tip = fake.tooltip
        assert.equals(" ", tip.lines[6][1])
        assert.equals(ns.L["Player Codex"], tip.lines[7].right)
        assert.equals(ns.Marker.TooltipLabel("negative", ns.NoteTooltip.WordRoom(ns.L["Player Codex"],
          ns.Marker.ShowIcon() and 3 or 0)), tip.lines[7][1])
        assert.equals("ninja looted the BoE", tip.lines[8][1])
        assert.equals(8, #tip.lines)
      end)

      it("GU-roster a noted row whose texts fit: Blizzard shows none, the core shows ours (no anchor named, the class colour); leaving hides it", function()
        boot(client)
        C.members = { member(N.fit), member(N.none) }
        C.open("roster")
        local row = C.row(1)
        for _, fs in ipairs({ row.NameFrame.Name, row.Rank, row.Note, row.Zone }) do assert.is_false(fs:IsTruncated()) end
        assert.is_true(marked(row))
        fake.hover(row)
        local tip = fake.tooltip
        assert.is_true(tip:IsShown() and tip:IsOwned(row))
        assert.equals("ANCHOR_RIGHT", tip.anchor) -- Blizzard's SetOwner(self) names none (L:1178)
        assert.equals(N.fit, tip.lines[1][1])
        local c = env.RAID_CLASS_COLORS.WARRIOR
        assert.same({ c.r, c.g, c.b }, { tip.lines[1][2], tip.lines[1][3], tip.lines[1][4] })
        assert.equals(ns.L["Player Codex"], tip.lines[3].right)
        assert.equals(N.fitNote, tip.lines[4][1])
        fake.hover(nil)
        assert.is_false(tip:IsShown())
        fake.hover(C.row(2)) -- unnoted, texts fit: nothing at all
        assert.is_false(tip:IsShown())
      end)

      it("GU-roster our tooltip's class: another class's colour, an unknown class, a secret classID and one of another type read Highlight White (vetted)", function()
        boot(client)
        local s = secret.new("number")
        C.members = { member(N.fit, { classID = 8 }) }
        C.open("roster")
        fake.hover(C.row(1))
        local c = env.RAID_CLASS_COLORS.MAGE
        local l = fake.tooltip.lines[1]
        assert.same({ c.r, c.g, c.b }, { l[2], l[3], l[4] })
        fake.hover(nil)
        for _, id in ipairs({ s, "1", "warrior", {}, true }) do -- GetClassInfo takes a number (CreatureInfoDocumentation.lua:17): any other raises
          C.members = { member(N.fit, { classID = id }) }
          C.update()
          fake.hover(C.row(1))
          l = fake.tooltip.lines[1]
          assert.same({ 1, 1, 1 }, { l[2], l[3], l[4] })
          fake.hover(nil)
        end
        assert.is_true(fake.secretCalls.vetted(s))
      end)

      it("GU-roster our tooltip's class without a usable C_CreatureInfo (missing, no table, no GetClassInfo, a secret result): Highlight White, nothing raised", function()
        local addon = require("spec.helpers.addon")
        boot(client)
        local s = secret.new("table")
        C.members = { member(N.fit) }
        C.open("roster")
        for _, api in ipairs({ "missing", true, {}, { GetClassInfo = function() return s end } }) do
          addon.assign(env, "C_CreatureInfo", api ~= "missing" and api or nil)
          C.update() -- a row whose texts fit: Blizzard's OnEnter returns before its own C_CreatureInfo read
          fake.hover(C.row(1))
          local l = fake.tooltip.lines[1]
          assert.equals(N.fit, l[1])
          assert.same({ 1, 1, 1 }, { l[2], l[3], l[4] })
          fake.hover(nil)
        end
        assert.is_true(fake.secretCalls.vetted(s))
      end)

      it("GU-roster paused: the setting off hides the icon at once and a hover adds nothing; on again, the next refresh draws", function()
        boot(client)
        C.members = { member(N.bad, { memberNote = LONG }) }
        C.open("roster")
        local row = C.row(1)
        assert.is_true(marked(row))
        ns.Store.SetSetting("listMarkers", false)
        assert.is_false(marked(row))
        fake.hover(row)
        assert.same({ N.bad, "Member", "Level 60 Orc Warrior", "Orgrimmar", "Note: " .. LONG }, texts())
        assert.is_false(ours())
        fake.hover(nil)
        ns.Store.SetSetting("listMarkers", true)
        assert.is_false(marked(row))
        C.update()
        assert.is_true(marked(C.row(1)))
      end)

      it("GU-roster presence: a member on the mobile app gets the icon at 12 (the presence icon narrows the gap to 16), 2 clear each side; Away and a rank icon keep 13", function()
        local P = communities.PRESENCE
        boot(client)
        C.members = { member(N.bad, { presence = P.OnlineMobile, memberNote = LONG }) }
        C.open("roster")
        local row = C.row(1)
        assert.is_true(marked(row))
        assert.is_true(row.NameFrame.PresenceIcon:IsShown())
        assert.equals(16, left(row.NameFrame.PresenceIcon) - right(row.Class))
        inGap(row, 8, 12, row.NameFrame.PresenceIcon)
        fake.hover(row)
        assert.is_true(ours())
        fake.hover(nil)
        C.members = { member(N.bad, { presence = P.Online, memberNote = LONG }) } -- the same row, the member back online
        C.update()
        inGap(C.row(1), 9, 13)
        local function run(on, extra)
          boot(client)
          if not on then ns.Store.SetSetting("listMarkers", false) end
          C.members = { member(N.bad, extra) }
          C.open("roster")
          return C.row(1)
        end
        for _, extra in ipairs({ { presence = P.Away }, { presence = P.Busy }, { role = 2 }, { presence = P.OnlineMobile } }) do
          row = run(true, extra)
          assert.is_true(marked(row))
          if extra.presence == P.OnlineMobile then inGap(row, 8, 12, row.NameFrame.PresenceIcon) else inGap(row) end
          local with = snapshot(row)
          assert.same(snapshot(run(false, extra)), with)
        end
      end)

      it("GU-roster another addon's layout: only LEFT on the class icon's RIGHT with 16 or more (less a presence icon's reach) gets the icon: 13 from 17, 12 from 16", function()
        boot(client)
        C.members = { member(N.bad) }
        C.open("roster")
        local row = C.row(1)
        local nf, icon = row.NameFrame, row.NameFrame.PresenceIcon
        local function frameAt(...) nf:ClearAllPoints(); nf:SetPoint(...) end
        local function iconAt(...) icon:ClearAllPoints(); icon:SetPoint(...) end
        local function try(fn)
          frameAt("LEFT", row.Class, "RIGHT", 18, 0)
          iconAt("LEFT", nf, "LEFT", 0, 0)
          fn()
          again(row)
          return marked(row)
        end
        assert.is_true(try(function() end))
        assert.is_false(try(function() frameAt("RIGHT", row.Class, "RIGHT", 18, 0) end))
        assert.is_false(try(function() frameAt("LEFT", row.Level, "RIGHT", 18, 0) end))
        assert.is_false(try(function() frameAt("LEFT", row.Class, "LEFT", 18, 0) end))
        assert.is_false(try(function() frameAt("LEFT", row.Class, "RIGHT", 15.9, 0) end))
        assert.is_true(try(function() frameAt("LEFT", row.Class, "RIGHT", 16, 0) end)) -- 12 + 2 + 2
        inGap(row, 8, 12)
        assert.is_true(try(function() frameAt("LEFT", row.Class, "RIGHT", 16.9, 0) end)) -- 13 does not fit yet
        inGap(row, 8.45, 12)
        assert.is_true(try(function() frameAt("LEFT", row.Class, "RIGHT", 17, 0) end)) -- 13 + 2 + 2
        inGap(row, 8.5, 13)
        assert.is_false(try(function() iconAt("CENTER", nf, "LEFT", 0, 0) end))
        assert.is_false(try(function() iconAt("LEFT", row, "LEFT", 70, 0) end))
        assert.is_true(try(function() iconAt("LEFT", nf, "LEFT", -2, 0) end)) -- the mobile app's: 18 - 2
        inGap(row, 8, 12, icon)
        assert.is_false(try(function() iconAt("LEFT", nf, "LEFT", -2.1, 0) end)) -- 15.9
        assert.is_true(try(function() iconAt("LEFT", nf, "LEFT", 4, 0) end)) -- right of the frame: the gap stays 18
        inGap(row, 9, 13)
        assert.is_true(try(function() frameAt("LEFT", row.Class, "RIGHT", 19, 0); iconAt("LEFT", nf, "LEFT", -2.5, 0) end))
        inGap(row, 8.25, 12, icon) -- 16.5
        assert.is_true(try(function() frameAt("LEFT", row.Class, "RIGHT", 19, 0); iconAt("LEFT", nf, "LEFT", -2, 0) end))
        inGap(row, 8.5, 13, icon) -- 17
      end)

      if client == "forever" then
        it("GU-roster Forever: a first name alone keys nothing (SOC-005)", function()
          boot(client)
          C.members = { member("Thrallica", { memberNote = LONG }) }
          C.open("roster")
          assert.is_false(marked(C.row(1)))
          fake.hover(C.row(1))
          assert.is_false(ours())
        end)
      end
    end)

    describe("GU-compact on " .. client, function()
      for _, mode in ipairs(style.MODES) do
        it("GU-compact " .. mode[1] .. ": no slot on any row, Blizzard's rows unchanged", function()
          local function run(on)
            boot(client)
            style.set(ns, mode[2], mode[3])
            if not on then ns.Store.SetSetting("listMarkers", false) end
            C.members = { member(N.bad), member(N.good) }
            C.open("chat")
            return C.rows()
          end
          local rows = run(true)
          local with = {}
          for i, row in ipairs(rows) do
            assert.equals(0, slot(row).n)
            with[i] = snapshot(row)
          end
          for i, row in ipairs(run(false)) do assert.same(with[i], snapshot(row)) end
        end)
      end

      it("GU-compact a roster row that showed the icon hides it in the compact view", function()
        boot(client)
        C.members = { member(N.bad) }
        C.open("roster")
        local row = C.row(1)
        assert.is_true(marked(row))
        C.mode("chat")
        assert.is_false(marked(row))
        for _, r in ipairs(C.rows()) do assert.is_false(marked(r)) end
      end)

      it("GU-compact hovering a noted member: Blizzard's tooltip (always shown there), then the note block", function()
        boot(client)
        C.members = { member(N.good) }
        C.open("chat")
        fake.hover(C.row(1))
        local all = texts()
        assert.equals(N.good, all[1])
        assert.equals("Orgrimmar", all[4])
        assert.equals(" ", all[5])
        assert.equals(ns.L["Player Codex"], fake.tooltip.lines[6].right)
        assert.equals("great healer", all[7])
      end)

      it("GU-compact roster rows without a class icon (a Battle.net club, an unknown class): no slot, the note follows Blizzard's tooltip", function()
        boot(client)
        C.clubType = communities.CLUB.BattleNet
        C.members = { member(N.bad, { memberNote = LONG }) }
        C.open("roster")
        assert.equals(0, slot(C.row(1)).n)
        fake.hover(C.row(1))
        assert.equals(N.bad, texts()[1])
        assert.is_true(ours())
        fake.hover(nil)
        boot(client)
        C.members = { member(N.bad, { classID = 99, memberNote = LONG }) }
        C.open("roster")
        assert.equals(0, slot(C.row(1)).n)
        fake.hover(C.row(1))
        assert.is_true(ours())
      end)

      it("GU-compact members only: the invitation header and a noted invitee's row get nothing (D6)", function()
        boot(client)
        C.members = { member(N.none) }
        C.invitations = { { invitee = member(N.bad, { memberNote = LONG }) } }
        C.open("roster")
        local rows = C.rows()
        assert.equals(3, #rows)
        for _, row in ipairs(rows) do assert.is_false(marked(row)) end
        fake.hover(rows[3])
        assert.equals(N.bad, texts()[1]) -- Blizzard's tooltip for the invitee
        assert.is_false(ours())
      end)
    end)

    describe("GU-secret on " .. client, function()
      it("GU-secret a secret memberInfo or name, or a name of another type, outside a lock: no marker, each vetted", function()
        boot(client)
        C.members = { member(N.none) }
        C.open("roster")
        local row = C.row(1)
        local si, sn = secret.new("string"), secret.new("string")
        for _, data in ipairs({ { memberInfo = si }, { memberInfo = { name = sn } }, { memberInfo = { name = 42 } },
          { memberInfo = 42 } }) do
          cb().func(cb().owner, row, data)
          assert.is_false(marked(row))
        end
        assert.is_true(fake.secretCalls.vetted(si))
        assert.is_true(fake.secretCalls.vetted(sn))
        local s = secret.new("string")
        C.members = { member(s) }
        C.update()
        assert.is_true(fake.secretCalls.vetted(s))
        assert.equals(0, slot(C.rows()[1]).n)
      end)

      it("GU-secret secret parts of the row's layout: no marker, each vetted", function()
        boot(client)
        C.members = { member(N.bad) }
        C.open("roster")
        local row = C.row(1)
        local nf, icon = row.NameFrame, row.NameFrame.PresenceIcon
        local cases = {
          function(s) nf.GetPoint = function() return "LEFT", s, "RIGHT", 18, 0 end end,
          function(s) icon.GetPoint = function() return "LEFT", s, "LEFT", 0, 0 end end,
          function(s) nf.GetPoint = function() return "LEFT", row.Class, "RIGHT", s, 0 end end,
          function(s) nf.GetPoint = function() return s, row.Class, "RIGHT", 18, 0 end end,
          function(s) nf.GetPoint = function() return "LEFT", row.Class, s, 18, 0 end end,
          function(s) icon.GetPoint = function() return "LEFT", nf, "LEFT", s, 0 end end,
          function(s) icon.GetPoint = function() return s, nf, "LEFT", 0, 0 end end,
          function(s) row.Class = s end,
          function(s) row.NameFrame = s end,
          function(s) nf.PresenceIcon = s end,
        }
        local kinds = { "string", "string", "number", "string", "string", "number", "string", "string", "string", "string" }
        for i, set in ipairs(cases) do
          local class = row.Class
          local s = secret.new(kinds[i])
          set(s)
          again(row)
          assert.is_false(marked(row), i)
          assert.is_true(fake.secretCalls.vetted(s), i)
          nf.GetPoint, icon.GetPoint = nil, nil
          row.Class, row.NameFrame, nf.PresenceIcon = class, nf, icon
          again(row)
          assert.is_true(marked(row), i)
        end
      end)

      it("GU-secret chat lockdown: the icon hides at once; nothing is read while it lasts; after it, still-secret rows get nothing until the refresh", function()
        boot(client)
        C.members = { member(N.bad, { memberNote = LONG }), member(N.good) }
        C.open("roster")
        assert.is_true(marked(C.row(1)))
        local chat = env.Enum.AddOnRestrictionType.Chat
        fake.changeRestriction(chat, true)
        fake.flush()
        for _, row in ipairs(C.rows()) do assert.is_false(marked(row)) end
        local spies = {}
        for _, f in ipairs({ "CanRead", "CanReadAll" }) do spies[#spies + 1] = ui.spy(ns.Guard, f) end
        for _, f in ipairs({ "Get", "Setting", "All", "Count", "Save", "Delete" }) do spies[#spies + 1] = ui.spy(ns.Store, f) end
        for _, f in ipairs({ "Key", "FromChatSender", "FromParts", "FromLink", "Display" }) do spies[#spies + 1] = ui.spy(ns.Names, f) end
        local function counts() return fake.secretCalls.issecretvalue + fake.secretCalls.canaccessvalue end
        local before = counts()
        C.update()
        C.scroll(1)
        C.scroll(0)
        for _, row in ipairs(C.rows()) do fake.hover(row) end
        fake.hover(nil)
        for i, s in ipairs(spies) do assert.equals(0, s.n, i) end
        assert.equals(before, counts())
        for _, row in ipairs(C.rows()) do assert.is_false(marked(row)) end
        fake.changeRestriction(chat, false)
        fake.flush()
        local name = C.rows()[1]:GetElementData().memberInfo.name
        assert.is_true(secret.is(name))
        for _, row in ipairs(C.rows()) do again(row) end -- initialized again with the data it still holds
        assert.is_true(fake.secretCalls.vetted(name))
        for _, row in ipairs(C.rows()) do assert.is_false(marked(row)) end
        C.update()
        assert.is_true(marked(C.row(1)))
      end)
    end)

    describe("GU-pool on " .. client, function()
      it("GU-pool a row reused for an unnoted member hides the icon; one reused for another noted member shows theirs and their note", function()
        boot(client)
        local bad, none, good = member(N.bad, { memberNote = LONG }), member(N.none, { memberNote = LONG }),
          member(N.good, { memberNote = LONG })
        C.members = { bad, none, good }
        C.open("roster")
        C.members = { none, good, bad }
        C.update()
        assert.is_false(marked(C.row(1)))
        assert.equals(MEDIA .. "Positive", slot(C.row(2)).tex:GetTexture())
        assert.equals(MEDIA .. "Negative", slot(C.row(3)).tex:GetTexture())
        fake.hover(C.row(1))
        assert.is_false(ours())
        fake.hover(C.row(2))
        local all = table.concat(texts(), "|")
        assert.is_truthy(all:find("great healer", 1, true))
        assert.is_falsy(all:find("ninja", 1, true))
        fake.hover(nil)
        C.members = { good, bad, none }
        C.update()
        fake.hover(C.row(1))
        assert.is_truthy(table.concat(texts(), "|"):find("great healer", 1, true))
      end)

      for _, view in ipairs({ "roster", "chat" }) do
        it("GU-pool scrolling 30 members in the " .. view .. " view never leaves a stale icon", function()
          boot(client)
          local noted = {}
          C.members = {}
          for i = 1, 30 do
            local name = client == "forever" and ("Member" .. string.char(96 + i % 26 + 1) .. " Bystander") or ("Member" .. i)
            if i % 3 == 0 then
              name = client == "forever" and ("Thrallica" .. string.char(96 + i % 26 + 1) .. " Doomhammer") or ("Thrallica" .. i)
              ns.Store.Save(ns.Names.Key(name), "negative", "noted " .. i)
              noted[name] = true
            end
            C.members[i] = member(name)
          end
          C.open(view)
          for step = 0, 10 do
            C.scroll(step / 10)
            for _, row in ipairs(C.rows()) do
              local m = row:GetElementData().memberInfo
              assert.equals(view == "roster" and noted[m.name] == true, marked(row), m.name)
            end
          end
        end)
      end
    end)

    describe("GU-locked on " .. client, function()
      it("GU-locked with a restriction on (SAFE-009): no call to Guard.CanRead, Names or Store from the callback, the hover or a refresh; the icon hidden", function()
        boot(client)
        C.members = { member(N.bad, { memberNote = LONG }) }
        C.open("roster")
        local row = C.row(1)
        assert.is_true(marked(row))
        fake.changeRestriction(env.Enum.AddOnRestrictionType.PvPMatch, true)
        local spies = {}
        for _, f in ipairs({ "CanRead", "CanReadAll" }) do spies[#spies + 1] = ui.spy(ns.Guard, f) end
        for _, f in ipairs({ "Get", "Setting", "All", "Count", "Save", "Delete" }) do spies[#spies + 1] = ui.spy(ns.Store, f) end
        for _, f in ipairs({ "Key", "FromChatSender", "FromParts", "FromLink", "Display" }) do spies[#spies + 1] = ui.spy(ns.Names, f) end
        local before = fake.secretCalls.issecretvalue + fake.secretCalls.canaccessvalue
        local trap = setmetatable({}, { __index = function() error("read while locked") end })
        cb().func(secret.new("string"), secret.new("number"), secret.new("boolean"))
        cb().func(cb().owner, trap, trap)
        cb().func(cb().owner, row, row:GetElementData())
        row.scripts.OnEnter(row)
        fake.hover(row)
        C.update()
        for i, s in ipairs(spies) do assert.equals(0, s.n, i) end
        assert.equals(before, fake.secretCalls.issecretvalue + fake.secretCalls.canaccessvalue)
        for _, r in ipairs(C.rows()) do assert.is_false(marked(r)) end
        assert.is_false(ours())
      end)

      it("GU-locked positive control: unlocked, the same refresh reads through Guard.CanRead and Store.Get", function()
        boot(client)
        C.members = { member(N.bad) }
        C.open("roster")
        local can, get = ui.spy(ns.Guard, "CanRead"), ui.spy(ns.Store, "Get")
        C.update()
        assert.is_true(can.n > 0)
        assert.is_true(get.n >= 1)
      end)
    end)

    describe("GU-load on " .. client, function()
      it("GU-load Blizzard_Communities loaded at login: attached at once, once", function()
        boot(client, { login = false })
        C.build()
        fake.addons[communities.ADDON] = true
        fake.fire("ADDON_LOADED", "PlayerCodex", false)
        fake.fire("PLAYER_LOGIN")
        assert.equals(1, #C.callbacks())
        assert.is_truthy(table.concat(ns.Compat.Active(), ","):find("ListsGuild", 1, true))
        fake.fire("ADDON_LOADED", communities.ADDON, false)
        fake.flush()
        assert.equals(1, #C.callbacks())
        C.members = { member(N.bad) }
        C.open("roster")
        assert.is_true(marked(C.row(1)))
      end)

      it("GU-load on demand: nothing before it loads, attached one frame after ADDON_LOADED, once", function()
        boot(client, { later = true })
        local active = #ns.Compat.Active()
        C.load()
        assert.equals(0, #C.callbacks())
        fake.flush()
        assert.equals(1, #C.callbacks())
        assert.equals(active + 1, #ns.Compat.Active())
        local n = 0
        for _, id in ipairs(ns.Compat.Active()) do if id == "ListsGuild" then n = n + 1 end end
        assert.equals(1, n)
        fake.fire("ADDON_LOADED", communities.ADDON, false)
        fake.flush()
        assert.equals(1, #C.callbacks())
        C.members = { member(N.bad) }
        C.open("roster")
        assert.is_true(marked(C.row(1)))
      end)

      -- Another addon's global by that name, or a field it set: indexing it would raise.
      for _, case in ipairs({ { "CommunitiesFrame", function() return true end },
        { "CommunitiesFrame.MemberList", function(frame) frame.MemberList = true; return frame end } }) do
        it("GU-load " .. case[1] .. " that is no table: nothing attaches, the debug note, no error", function()
          local addon = require("spec.helpers.addon")
          boot(client, { later = true })
          addon.assign(env, "CommunitiesFrame", case[2](C.build()))
          fake.addons[communities.ADDON] = true
          fake.fire("ADDON_LOADED", communities.ADDON, false)
          fake.flush()
          assert.same({ "ListsGuild adapter off: CommunitiesFrame.MemberList.ScrollBox is missing" }, notes())
          for _, id in ipairs(ns.Compat.Active()) do assert.is_not.equals("ListsGuild", id) end
        end)
      end

      for _, missing in ipairs({ "noFrame", "noMemberList", "noScrollBox" }) do
        it("GU-load " .. missing .. ": nothing attaches, the debug note names the path, no error", function()
          boot(client, { later = true })
          C.load({ [missing] = true })
          fake.flush()
          assert.same({ "ListsGuild adapter off: CommunitiesFrame.MemberList.ScrollBox is missing" }, notes())
          for _, id in ipairs(ns.Compat.Active()) do assert.is_not.equals("ListsGuild", id) end
        end)
      end
    end)
  end

  it("GU-load the other list watchers are unaffected: Forever's /who list still attaches with the Group Finder addon", function()
    local lfg = require("spec.helpers.lfg_forever")
    boot("forever")
    local F = lfg.install(fake, env)
    F.load()
    fake.flush()
    assert.equals(1, #F.who.callbacks())
    local seen = {}
    for _, id in ipairs(ns.Compat.Active()) do seen[id] = (seen[id] or 0) + 1 end
    assert.same({ GroupFinder = 1, GroupMenuForever = 1, ListsWho = 1, ListsGuild = 1 }, seen)
  end)
end)
