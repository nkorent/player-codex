-- The /who list fakes (TASK-035, DR-010; spec/helpers/who.lua): each behaves as the Blizzard
-- facts it cites. No Player Codex file is loaded.
local addon = require("spec.helpers.addon")
local lfg = require("spec.helpers.lfg_forever")
local secret = require("spec.helpers.secret")
local ui = require("spec.helpers.ui")
local who = require("spec.helpers.who")

local EPS = 1e-6
local LONG = string.rep("Thrallica", 4) .. " Hammerxx" -- 45 letters: past Forever's 292-wide name

local function info(name, extra)
  local t = { fullName = name, level = 60, classStr = "Warrior", area = "Orgrimmar", raceStr = "Orc",
    fullGuildName = "Iron Horde", filename = "WARRIOR" }
  for k, v in pairs(extra or {}) do t[k] = v end
  return t
end

local function point(r, i) local p, rel, rp, x, y = r:GetPoint(i or 1); return { p, rel, rp, x, y } end

describe("the /who list fakes", function()
  local env, fake, W
  local function boot(client)
    local _
    _, env, fake = ui.load({ client = client, files = {}, strict_safe = false })
    W = who.install(fake, env)
  end

  describe("Forever", function()
    before_each(function() boot("forever") end)

    it("WK1 loads on demand: no LFGWhoListFrame until it loads, then a client global and one ADDON_LOADED", function()
      assert.is_nil(env.LFGWhoListFrame)
      local seen = {}
      local f = fake.newFrame("Frame", nil, env.UIParent)
      f:RegisterEvent("ADDON_LOADED")
      f.scripts.OnEvent = function(_, _, name) seen[#seen + 1] = name end
      W.load()
      assert.is_true(rawequal(W.frame, env.LFGWhoListFrame))
      assert.same({}, addon.writes(env))
      assert.same({ "Blizzard_GroupFinder_VanillaStyle" }, seen)
      local l, _, r = fake.rect(W.box)
      assert.is_true(math.abs((r - l) - 302) < EPS)
    end)

    it("WK1 the Group Finder fake's load builds the /who list too (TOC:23-24), unless left out", function()
      local F = lfg.install(fake, env)
      F.load()
      assert.is_table(F.who)
      assert.is_true(rawequal(F.who.frame, env.LFGWhoListFrame))
      assert.is_table(env.LFGWhoListFrame.ScrollBox)
    end)

    it("WK1 F.load({ retail = true }) and without = { 'LFGWhoListFrame' } build no /who list", function()
      local F = lfg.install(fake, env)
      F.load({ retail = true })
      assert.is_nil(env.LFGWhoListFrame)
      boot("forever")
      F = lfg.install(fake, env)
      F.load({ without = { "LFGWhoListFrame" } })
      assert.is_nil(env.LFGWhoListFrame)
      assert.is_nil(F.who)
    end)

    it("WK2 a row: Name spans the row, Level and Variable under it, the invite button at RIGHT -20", function()
      W.load()
      W.results = { info("Thrallica Doomhammer") }
      W.update()
      local row = W.rows()[1]
      local rl, _, rr, rt = fake.rect(row)
      local nl, _, nr, nt = fake.rect(row.Name)
      assert.is_true(math.abs(nl - (rl + 10)) < EPS and math.abs(nr - rr) < EPS and math.abs(nt - (rt - 8)) < EPS)
      assert.equals("GameFontNormalMed1", row.Name:GetFontObject())
      assert.equals(1, row.Name:GetMaxLines())
      assert.same({ "TOPLEFT", row.Name, "BOTTOMLEFT", 0, -6 }, point(row.Level))
      assert.same({ "TOPLEFT", row.Level, "BOTTOMLEFT", 0, -6 }, point(row.Variable))
      local il, _, ir = fake.rect(row.InviteButton)
      assert.is_true(math.abs((ir - il) - 36) < EPS and math.abs(ir - (rr - 20)) < EPS)
      assert.equals(nl, row.Name:GetLeft())
      assert.equals(nr, row.Name:GetRight())
      assert.equals(il, row.InviteButton:GetLeft())
    end)

    it("WK3 InitButton: the texts; the invite button hidden only on the player's own row", function()
      W.load()
      W.results = { info("Thrallica Doomhammer"), info(W.player) }
      W.update()
      local a, own = W.row(1), W.row(2)
      assert.equals("Thrallica Doomhammer", a.Name:GetText())
      assert.equals("Level 60", a.Level:GetText())
      assert.equals("Orc", a.Race:GetText())
      assert.equals("Warrior", a.Class:GetText())
      assert.equals("Orgrimmar", a.Variable:GetText())
      assert.equals("Iron Horde", a.GuildName:GetText())
      assert.is_true(a.InviteButton:IsShown())
      assert.is_false(own.InviteButton:IsShown())
    end)

    it("WK3 the tooltip fields only for a truncated name", function()
      W.load()
      W.results = { info("Thrallica Doomhammer"), info(LONG) }
      W.update()
      assert.is_nil(W.row(1).tooltip1)
      assert.equals(LONG, W.row(2).tooltip1)
      assert.equals("Level 60", W.row(2).tooltip2)
      assert.equals("Orgrimmar", W.row(2).tooltip3)
    end)
  end)

  describe("Retail", function()
    before_each(function() boot("retail") end)

    it("WK5 WhoFrame and its row: Name LEFT 6, 106 wide; Variable 98 at its RIGHT +5; Level 34; Class", function()
      W.build()
      assert.is_true(rawequal(W.frame, env.WhoFrame))
      W.results = { info("Thrallica") }
      W.update()
      local row = W.rows()[1]
      assert.same({ "LEFT", row, "LEFT", 6, 0 }, point(row.Name))
      assert.equals(106, row.Name:GetWidth())
      assert.equals("UserScaledFontGameNormalSmall", row.Name:GetFontObject())
      assert.same({ "LEFT", row.Name, "RIGHT", 5, 0 }, point(row.Variable))
      assert.equals(98, row.Variable:GetWidth())
      assert.same({ "LEFT", row.Variable, "RIGHT", 4, 0 }, point(row.Level))
      assert.equals(34, row.Level:GetWidth())
      assert.same({ "LEFT", row.Level, "RIGHT", 15, 0 }, point(row.Class))
      assert.same({ "RIGHT", row, "RIGHT", 0, 0 }, point(row.Class, 2))
      assert.equals(22, row:GetHeight())
    end)

    it("WK5 the row extent follows the font: 32 in zhCN", function()
      local _
      _, env, fake = ui.load({ client = "retail", files = {}, strict_safe = false, locale = "zhCN" })
      W = who.install(fake, env)
      W.build()
      W.results = { info("Thrallica") }
      W.update()
      assert.equals(32, W.rows()[1]:GetHeight())
    end)

    it("WK6 W.update: { index, info, fontObject } in order; the scroll offset kept; rows reused", function()
      W.build()
      for i = 1, 30 do W.results[i] = info("Player" .. i) end
      W.update()
      local first = W.rows()[1]:GetElementData()
      assert.equals(1, first.index)
      assert.is_true(rawequal(W.results[1], first.info))
      assert.equals("UserScaledFontGameNormalSmall", first.fontObject)
      local before = {}
      for _, r in ipairs(W.rows()) do before[r] = true end
      W.scroll(1)
      local p = W.box:GetScrollPercentage()
      for _, r in ipairs(W.rows()) do assert.is_true(before[r] == true) end
      W.update()
      assert.equals(p, W.box:GetScrollPercentage())
    end)

    it("WK8 the level shows as given, as text", function()
      W.build()
      W.results = { info("Thrallica") }
      W.update()
      assert.equals("60", W.rows()[1].Level:GetText())
    end)
  end)

  for _, client in ipairs({ "forever", "retail" }) do
    describe(client, function()
      before_each(function() boot(client) end)

      it("WK4 OnEnter: no tooltip for a row whose texts fit; a truncated row owns it at ANCHOR_LEFT", function()
        W.load()
        W.results = { info("Thrallica"), info(LONG) }
        W.update()
        local tip = fake.tooltip
        fake.hover(W.row(1))
        assert.is_false(tip:IsShown())
        assert.is_false(tip:IsOwned(W.row(1)))
        fake.hover(W.row(2))
        assert.is_true(tip:IsShown())
        assert.is_true(tip:IsOwned(W.row(2)))
        assert.equals("ANCHOR_LEFT", tip.anchor)
        local lines = {}
        for i, l in ipairs(tip.lines) do lines[i] = l[1] end
        assert.same({ LONG, "Level 60", "Orgrimmar" }, lines)
        fake.leave(W.row(2))
        assert.is_false(tip:IsShown())
      end)

      it("WK7 a secret fullName: kept by SetText, Name's widths secret, no tooltip, no error", function()
        W.load()
        local s = secret.new("string")
        W.results = { info(s) }
        W.update()
        local row = W.rows()[1]
        assert.is_true(rawequal(s, row.Name:GetText()))
        assert.is_true(secret.is(row.Name:GetStringWidth()))
        assert.is_nil(row.tooltip1)
        assert.same({}, env.errors)
      end)

      it("WK7 a secret info leaves the texts empty", function()
        W.load()
        W.results = { secret.new("string") }
        W.update()
        assert.equals("", W.rows()[1].Name:GetText())
        assert.same({}, env.errors)
      end)
    end)
  end
end)
