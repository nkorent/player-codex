-- Tooltip (TIP-001..005, SAFE-009): the note lines on the stock unit tooltip, driven the
-- way the client does it: GameTooltip:SetUnit(token) makes the unit's data the primary
-- data, adds Blizzard's lines, runs the unit post-calls and shows (spec/helpers/ui.lua,
-- TooltipDataHandler.lua:292-300). Expected text and colours are written out here, not
-- read from Icons, Format or NoteTooltip, so a changed size, hue or width is seen.
-- The addon loads its core, this integration and the shared NoteTooltip only: another
-- integration's hooks never change a result here (globals_spec loads the whole TOC).
local addon = require("spec.helpers.addon")
local contained = require("spec.helpers.contained")
local secret = require("spec.helpers.secret")
local style = require("spec.helpers.marker_style")
local ui = require("spec.helpers.ui")

local function hex(h) return { tonumber(h:sub(1, 2), 16) / 255, tonumber(h:sub(3, 4), 16) / 255, tonumber(h:sub(5, 6), 16) / 255 } end
local MEDIA = "|TInterface\\AddOns\\PlayerCodex\\Media\\Status-"
local LIFTED = { positive = hex("6fe064"), neutral = hex("ffcf4a"), negative = hex("ff6e5c") }
local LABEL = { positive = "Positive", neutral = "Neutral", negative = "Negative" }
local ICON = { positive = "Positive:13|t ", neutral = "Neutral:13|t ", negative = "Negative:13|t " }
local INK = hex("8f877b")
local BLIZZARD = { "Thrall Doomhammer", "Level 60 Orc Warrior (Player)", "<Horde Elite>", "Horde" }
local A, B, C, D = ("a"):rep(34), ("b"):rep(34), ("c"):rep(34), ("d"):rep(34)

local FILES = ui.filesBefore("Core/Init.lua")
for _, f in ipairs({ "Core/Init.lua", "Integrations/Tooltip.lua", "UI/NoteTooltip.lua" }) do FILES[#FILES + 1] = f end

local function copy(t)
  local out = {}
  for k, v in pairs(t) do out[k] = type(v) == "table" and copy(v) or v end
  return out
end

-- The double line a note adds: icon and status in the lifted hue | "Player Codex".
local function statusLine(status)
  local c = LIFTED[status]
  return { MEDIA .. ICON[status] .. LABEL[status], c[1], c[2], c[3], right = "Player Codex",
    rr = INK[1], rg = INK[2], rb = INK[3] }
end

local function db(notes, tooltipNotes)
  return { version = 1, client = "forever", notes = notes,
    settings = { chatIcons = true, tooltipNotes = tooltipNotes ~= false, windows = {} } }
end
local function note(status, comment)
  return { name = "Thrall Doomhammer", status = status, comment = comment, created = 1, updated = 1, source = "codex" }
end

describe("Tooltip", function()
  local ns, env, fake, U, T
  local function load(opts)
    opts = opts or {}
    opts.files = opts.files or FILES
    ns, env, fake = ui.load(opts)
    U, T = env.Enum.TooltipDataType.Unit, env.Enum.AddOnRestrictionType
    fake.units.mouseover = { guid = "Player-1-00000001", name = "Thrall", second = "Doomhammer", player = true,
      lines = copy(BLIZZARD) }
  end
  -- Shows the unit's tooltip; returns the lines Player Codex added after Blizzard's.
  local function hover(token)
    token = token or "mouseover"
    fake.tooltip:SetOwner(env.UIParent, "ANCHOR_NONE")
    fake.tooltip:SetUnit(token)
    local blizzard = fake.units[token].lines or {}
    local added = {}
    for i, line in ipairs(fake.tooltip.lines) do
      if i <= #blizzard then
        assert.same({ blizzard[i] }, line) -- Blizzard's lines unchanged, in place
      else
        added[#added + 1] = line
      end
    end
    return added
  end
  local function unchanged(token)
    assert.same({}, hover(token))
    assert.equals(#(fake.units[token or "mouseover"].lines or {}), fake.tooltip:NumLines())
  end
  local function postCall() return fake.tooltipPostCalls[U][1] end

  -- 1.5.0 (TASK-058): the guild's notes, read through Rating (a stand-in book here: GuildBook's own spec
  -- covers the book).
  describe("RT-unit the guild's notes", function()
    local function book(entries)
      return {
        Status = function(_, key)
          local es = key == "thrall doomhammer" and entries or nil
          if not es then return nil end
          for _, e in ipairs(es) do if e.status ~= es[1].status then return "neutral" end end
          return es[1].status
        end,
        Entries = function(_, key) return key == "thrall doomhammer" and entries or {} end,
      }
    end
    local MIRELA = { authorName = "Mirela", status = "negative", comment = "ninja", edited = 2, name = "Thrall Doomhammer" }
    local IVAN = { authorName = "Ivan", status = "positive", comment = "ok", edited = 1, name = "Thrall Doomhammer" }
    local function plain(text) return (text:gsub("|T[^|]*|t", ""):gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")) end

    it("a player only the guild noted gets the gap, the guild's rating, then the guild block", function()
      load({ db = db({}) })
      ns.Rating.SetGuild(book({ MIRELA, IVAN }))
      local added = hover()
      assert.same({ " " }, added[1])
      assert.same(statusLine("neutral"), added[2])
      assert.same({ " " }, added[3])
      assert.equals("Your guild", added[4][1])
      assert.truthy(plain(added[5][1]):find("Mirela: ninja", 1, true))
      assert.truthy(plain(added[6][1]):find("Ivan: ok", 1, true))
      assert.equals(6, #added)
    end)

    it("a player with the player's own note gets that note, then the guild block", function()
      load({ db = db({ ["thrall doomhammer"] = note("positive", "Healed us.") }) })
      ns.Rating.SetGuild(book({ MIRELA }))
      local added = hover()
      assert.same(statusLine("positive"), added[2])
      assert.equals("Healed us.", added[3][1])
      assert.equals("Your guild", added[5][1])
      assert.equals(6, #added)
    end)
  end)

  describe("a noted player (TIP-001, TIP-002)", function()
    for _, status in ipairs({ "positive", "neutral", "negative" }) do
      it("gains a gap, the " .. status .. " status line and the comment, after Blizzard's lines", function()
        load({ db = db({ ["thrall doomhammer"] = note(status, "Healed us through Warsong.") }) })
        assert.same({ { " " }, statusLine(status), { "Healed us through Warsong.", 1, 1, 1, wrap = true } }, hover())
        assert.is_true(fake.tooltip:IsShown())
        assert.equals(#BLIZZARD + 3, fake.tooltip:NumLines())
      end)
    end

    it("gains the gap and the status line only for an empty or blank comment", function()
      load({ db = db({ ["thrall doomhammer"] = note("negative", "") }) })
      assert.same({ { " " }, statusLine("negative") }, hover())
      ns.Store.Save("thrall doomhammer", { comment = "  \n  " })
      assert.same({ { " " }, statusLine("negative") }, hover())
    end)

    it("cuts the comment to 4 lines with an ellipsis (newlines end lines)", function()
      load({ db = db({ ["thrall doomhammer"] = note("neutral", "one\ntwo\nthree\nfour\nfive") }) })
      assert.same({ "one\ntwo\nthree\nfour\226\128\166", 1, 1, 1, wrap = true }, hover()[3])
      ns.Store.Save("thrall doomhammer", { comment = "one\ntwo\nthree\nfour" })
      assert.same({ "one\ntwo\nthree\nfour", 1, 1, 1, wrap = true }, hover()[3])
    end)

    it("wraps at 34 characters a line: a full fourth line gives up its last character for the ellipsis", function()
      load({ db = db({ ["thrall doomhammer"] = note("neutral", table.concat({ A, B, C, D, "e" }, " ")) }) })
      assert.same({ table.concat({ A, B, C, D:sub(2) }, " ") .. "\226\128\166", 1, 1, 1, wrap = true }, hover()[3])
      ns.Store.Save("thrall doomhammer", { comment = table.concat({ A, B, C, D }, " ") })
      assert.same({ table.concat({ A, B, C, D }, " "), 1, 1, 1, wrap = true }, hover()[3])
    end)

    it("shows escape sequences as typed: every | doubled, after the cut (never |…)", function()
      load({ db = db({ ["thrall doomhammer"] = note("negative", "|cffff0000red|r |Hplayer:x|h |T1:0|t") }) })
      assert.same({ "||cffff0000red||r ||Hplayer:x||h ||T1:0||t", 1, 1, 1, wrap = true }, hover()[3])
      ns.Store.Save("thrall doomhammer", { comment = table.concat({ A, B, C, ("d"):rep(32) .. "|x", "more" }, " ") })
      assert.same({ table.concat({ A, B, C, ("d"):rep(32) .. "||" }, " ") .. "\226\128\166", 1, 1, 1, wrap = true },
        hover()[3])
    end)

    it("keys the unit by name and surname on Forever, in either form UnitName gives", function()
      load({ db = db({ ["thrall doomhammer"] = note("positive", "x") }) })
      local get = ui.spy(ns.Store, "Get")
      assert.equals(3, #hover())
      fake.units.mouseover.name, fake.units.mouseover.second = "Thrall-Doomhammer", nil
      assert.equals(3, #hover())
      assert.same({ "thrall doomhammer", "thrall doomhammer" }, { get.calls[1][1], get.calls[2][1] })
    end)

    it("reads the unit of the token the tooltip shows, not the mouseover's", function()
      load({ db = db({ ["jaina proudmoore"] = note("negative", "the target") }) })
      fake.units.target = { guid = "Player-1-00000002", name = "Jaina", second = "Proudmoore", player = true,
        lines = { "Jaina Proudmoore" } }
      assert.same({ { " " }, statusLine("negative"), { "the target", 1, 1, 1, wrap = true } }, hover("target"))
      unchanged("mouseover")
    end)

    it("keys the unit by name and realm on Retail, the player's own realm when UnitName gives none", function()
      load({ client = "retail", db = { version = 1, client = "retail", notes = {
        ["jaina-argentdawn"] = note("positive", "home"), ["jaina-proudmoore"] = note("negative", "away") } } })
      fake.units.mouseover.name, fake.units.mouseover.second = "Jaina", nil
      assert.equals("home", hover()[3][1])
      fake.units.mouseover.second = ""
      assert.equals("home", hover()[3][1])
      fake.units.mouseover.second = "Proudmoore"
      assert.equals("away", hover()[3][1])
    end)

    it("reads the setting and the note on every hover", function()
      load({ db = db({ ["thrall doomhammer"] = note("positive", "first") }) })
      assert.equals("first", hover()[3][1])
      assert.is_true(ns.Store.SetSetting("tooltipNotes", false))
      unchanged()
      assert.is_true(ns.Store.SetSetting("tooltipNotes", true))
      ns.Store.Save("thrall doomhammer", { status = "negative", comment = "second" })
      assert.same({ { " " }, statusLine("negative"), { "second", 1, 1, 1, wrap = true } }, hover())
      ns.Store.Delete("thrall doomhammer")
      unchanged()
    end)
  end)

  -- TT-style (TASK-025; MARK-018, MARK-012/013, MARK-024): the status line's left in the chosen
  -- style, in the lifted hue (DESIGN.md through spec/helpers/marker_style.lua).
  describe("TT-style the marker style (MARK-018)", function()
    local function left()
      local line = hover()[2]
      assert.equals("Player Codex", line.right)
      assert.same(style.BYTES.negative, style.bytes(line[2], line[3], line[4]))
      return line[1]
    end
    before_each(function() load({ db = db({ ["thrall doomhammer"] = note("negative", "x") }) }) end)

    it("word only: Bad; both: the 13-unit icon, a space and Bad; icon only: the 0.1 line", function()
      assert.equals(MEDIA .. "Negative:13|t Negative", left())
      style.set(ns, false, true)
      assert.equals("Bad", left())
      style.set(ns, true, true)
      assert.equals(MEDIA .. "Negative:13|t Bad", left())
    end)

    it("a 12-letter CJK word is cut with … to the 21 columns beside Player Codex", function()
      style.set(ns, true, true)
      style.custom(ns, { negative = ("\231\149\140"):rep(12) })
      assert.equals(MEDIA .. "Negative:13|t " .. ("\231\149\140"):rep(10) .. "\226\128\166", left())
    end)

    it("word only: a 12-letter CJK word stays whole beside Player Codex (no icon columns kept)", function()
      style.set(ns, false, true)
      style.custom(ns, { negative = ("\231\149\140"):rep(12) })
      assert.equals(("\231\149\140"):rep(12), left())
    end)

    it("a custom word shows escaped", function()
      style.set(ns, true, true)
      style.custom(ns, { negative = "|cffNinja" })
      assert.equals(MEDIA .. "Negative:13|t ||cffNinja", left())
    end)

    it("TT-switch a change mid-session shows on the next tooltip", function()
      assert.equals(MEDIA .. "Negative:13|t Negative", left())
      style.set(ns, false, true)
      style.custom(ns, { negative = "Ninja" })
      assert.equals("Ninja", left())
      ns.Store.SetSetting("markerWordSource", "default")
      assert.equals("Bad", left())
    end)
  end)

  -- The owner (2026-12-09): as little memory as it can. The post-call runs for every unit tooltip:
  -- a player without a note makes no garbage.
  it("makes no garbage for a player without a note", function()
    load({ db = db({}) })
    fake.recordCalls = false
    local f, tip = postCall(), fake.tooltip
    tip:SetOwner(env.UIParent, "ANCHOR_NONE")
    tip:SetUnit("mouseover")
    local data = tip.data
    local alloc = require("spec.helpers.alloc")
    local grown = alloc.grown(function() f(tip, data) end)
    assert.is_true(grown < alloc.NONE, "grew " .. grown .. " KB")
  end)

  describe("leaves the tooltip unchanged (TIP-003, TIP-004, SET-002)", function()
    it("with tooltip notes off, without reading the unit", function()
      load({ db = db({ ["thrall doomhammer"] = note("positive", "x") }, false) })
      local getUnit = ui.spy(fake.tooltip, "GetUnit")
      unchanged()
      assert.equals(0, getUnit.n)
    end)

    it("for a player without a note", function()
      load({ db = db({ ["jaina proudmoore"] = note("positive", "x") }) })
      unchanged()
    end)

    it("for an NPC, even one whose name keys to a note", function()
      load({ db = db({ hogger = note("negative", "x") }) })
      fake.units.mouseover = { guid = "Creature-0-1", name = "Hogger", player = false, lines = { "Hogger", "Level 11 Elite" } }
      local fromParts = ui.spy(ns.Names, "FromParts")
      unchanged()
      assert.equals(0, fromParts.n)
    end)

    it("for a unit the client has no token for", function()
      load({ db = db({ ["thrall doomhammer"] = note("positive", "x") }) })
      fake.units.mouseover.token = false
      unchanged()
    end)

    it("on a tooltip without GetUnit (ShoppingTooltipTemplate), recording nothing", function()
      load({ db = db({ ["thrall doomhammer"] = note("positive", "x") }) })
      local shopping = env.CreateFrame("GameTooltip", nil, env.UIParent)
      assert.is_nil(shopping.GetUnit)
      fake.processTooltip(U, shopping, { type = U, guid = "Player-1-00000001" })
      assert.same({}, shopping.calls)
      assert.same({}, ns.Guard.Errors())
      assert.same({}, env.errors)
    end)

    it("when Store is unbound (no saved notes loaded), a nil setting being off: the unit is not read", function()
      load({ login = false })
      fake.units.mouseover = { guid = "Player-1-00000001", name = "Thrall", second = "Doomhammer", player = true, lines = copy(BLIZZARD) }
      fake.fire("PLAYER_LOGIN")
      assert.is_nil(ns.Store.Setting("tooltipNotes"))
      local getUnit = ui.spy(fake.tooltip, "GetUnit")
      unchanged()
      assert.equals(0, getUnit.n)
    end)
  end)

  describe("a secret unit identity (TIP-003)", function()
    local CASES = {
      { "the unit token", function(u, s) u.token = s end, "string" },
      { "the player flag", function(u, s) u.player = s end, "boolean" },
      { "the name", function(u, s) u.name = s end, "string" },
      { "the surname", function(u, s) u.second = s end, "string" },
    }
    for _, case in ipairs(CASES) do
      it("as " .. case[1] .. ": vetted, never keyed, the line count unchanged", function()
        load({ db = db({ ["thrall doomhammer"] = note("positive", "x") }) })
        local s = secret.new(case[3])
        case[2](fake.units.mouseover, s)
        local fromParts, get = ui.spy(ns.Names, "FromParts"), ui.spy(ns.Store, "Get")
        unchanged()
        assert.is_true(fake.secretCalls.vetted(s))
        assert.equals(0, fromParts.n)
        assert.equals(0, get.n)
        assert.same({}, env.errors)
      end)
    end

    it("never hands a secret token to UnitIsPlayer", function()
      load({ db = db({ ["thrall doomhammer"] = note("positive", "x") }) })
      fake.units.mouseover.token = secret.new("string")
      local isPlayer = ui.spy(env, "UnitIsPlayer")
      unchanged()
      assert.equals(0, isPlayer.n)
    end)
  end)

  describe("while a restricted state is active (TIP-005, SAFE-001..004)", function()
    for _, name in ipairs({ "Encounter", "ChallengeMode", "PvPMatch", "Map", "Chat" }) do
      it("adds nothing and never calls GetUnit during " .. name .. ", and shows the note once it ends", function()
        load({ db = db({ ["thrall doomhammer"] = note("positive", "x") }) })
        fake.changeRestriction(T[name], true)
        fake.flush()
        local getUnit, get = ui.spy(fake.tooltip, "GetUnit"), ui.spy(ns.Store, "Get")
        unchanged()
        assert.equals(0, getUnit.n)
        assert.equals(0, get.n)
        fake.changeRestriction(T[name], false)
        fake.flush()
        assert.equals(3, #hover())
        assert.equals(1, getUnit.n)
      end)
    end

    it("adds nothing under the provisional lock, before the re-check runs", function()
      load({ db = db({ ["thrall doomhammer"] = note("positive", "x") }) })
      fake.changeRestriction(T.PvPMatch, true)
      local getUnit = ui.spy(fake.tooltip, "GetUnit")
      unchanged()
      assert.equals(0, getUnit.n)
    end)

    it("adds nothing when the restriction state cannot be read", function()
      load({ db = db({ ["thrall doomhammer"] = note("positive", "x") }), without = { "C_RestrictedActions" } })
      assert.is_true(ns.Guard.IsChatLocked())
      unchanged()
    end)

    it("shows the note in combat alone (SAFE-004)", function()
      load({ db = db({ ["thrall doomhammer"] = note("positive", "x") }) })
      fake.restrictions[T.Combat] = true
      fake.fire("PLAYER_ENTERING_WORLD")
      assert.equals(3, #hover())
    end)
  end)

  describe("locked short-circuit proof (SAFE-009)", function()
    -- Spies on the vetting calls, Store's reads and every Names and NoteTooltip function.
    -- Store.Setting goes beyond the criterion's list: it pins "the lock check comes first".
    local function spyAll()
      local spies = { ui.spy(ns.Guard, "CanRead"), ui.spy(ns.Guard, "CanReadAll"), ui.spy(ns.Store, "Get"),
        ui.spy(ns.Store, "Setting") }
      for _, module in ipairs({ ns.Names, ns.NoteTooltip }) do
        for name, v in pairs(module) do
          if type(v) == "function" then spies[#spies + 1] = ui.spy(module, name) end
        end
      end
      return spies
    end
    local function locked()
      load({ db = db({ ["thrall doomhammer"] = note("positive", "x") }) })
      fake.changeRestriction(T.Chat, true)
      fake.flush()
      assert.is_true(ns.Guard.IsChatLocked())
    end

    for _, kind in ipairs({ "string", "number", "boolean" }) do
      it("reads no argument, vets nothing, keys nothing and returns nothing (" .. kind .. " sentinels)", function()
        locked()
        local spies = spyAll()
        local before = copy(fake.secretCalls)
        local tooltip, data = secret.new(kind), secret.new(kind)
        assert.equals(0, select("#", postCall()(tooltip, data)))
        for _, spy in ipairs(spies) do assert.equals(0, spy.n) end
        assert.equals(before.canaccessvalue, fake.secretCalls.canaccessvalue)
        assert.equals(before.issecretvalue, fake.secretCalls.issecretvalue)
        assert.same({}, ns.Guard.Errors())
        assert.same({}, env.errors)
      end)
    end

    it("leaves the real tooltip's lines as they were, given secret data", function()
      locked()
      local getUnit = ui.spy(fake.tooltip, "GetUnit")
      local spies = spyAll()
      fake.tooltip.lines = copy({ { "Thrall Doomhammer" } })
      assert.equals(0, select("#", postCall()(fake.tooltip, secret.new("string"))))
      assert.same({ { "Thrall Doomhammer" } }, fake.tooltip.lines)
      assert.equals(0, getUnit.n)
      for _, spy in ipairs(spies) do assert.equals(0, spy.n) end
    end)
  end)

  describe("containment (DR-005)", function()
    local function deps()
      return {
        { "Names.FromParts", function() return { ns.Names, "FromParts" } end },
        { "Store.Get", function() return { ns.Store, "Get" } end },
        { "Format.Truncate", function() return { ns.Format, "Truncate" } end },
        { "Format.Escape", function() return { ns.Format, "Escape" } end },
        { "Icons.Texture", function() return { ns.Icons, "Texture" } end },
        { "Icons.TextColor", function() return { ns.Icons, "TextColor" } end },
        { "Marker.TooltipLabel", function() return { ns.Marker, "TooltipLabel" } end },
        { "Marker.Word", function() return { ns.Marker, "Word" } end },
        { "NoteTooltip.Comment", function() return { ns.NoteTooltip, "Comment" } end },
        { "NoteTooltip.AddGap", function() return { ns.NoteTooltip, "AddGap" } end },
        { "UnitName", function() return { env, "UnitName" } end },
      }
    end
    for _, dep in ipairs(deps()) do
      it("adds no line when " .. dep[1] .. " fails, and records the failure once", function()
        load({ db = db({ ["thrall doomhammer"] = note("positive", "x") }) })
        contained.assert_contained(function() unchanged() end, { ns = ns, env = env, fail = { dep[2]() } })
      end)
    end
  end)

  describe("registration (NFR-003)", function()
    it("adds one wrapped unit post-call at PLAYER_LOGIN, through Init, and nothing at file load", function()
      ns, env, fake = ui.load({ login = false, files = FILES })
      local function postCalls()
        local out = {}
        for _, c in ipairs(fake.apiCalls) do
          if c[1] == "TooltipDataProcessor.AddTooltipPostCall" then out[#out + 1] = c end
        end
        return out
      end
      assert.same({}, postCalls())
      assert.same({}, fake.tooltipPostCalls)
      fake.fire("ADDON_LOADED", "PlayerCodex", false)
      fake.fire("PLAYER_LOGIN")
      local calls = postCalls()
      assert.equals(1, #calls)
      assert.equals(env.Enum.TooltipDataType.Unit, calls[1][2])
      assert.is_true(ns.Guard.IsWrapped(calls[1][3]))
      assert.same({ [env.Enum.TooltipDataType.Unit] = { calls[1][3] } }, fake.tooltipPostCalls)
      local registered = {}
      for _, name in ipairs(ns.Init.Registered()) do registered[name] = true end
      assert.is_true(registered.Tooltip)
    end)

    it("adds nothing on an unsupported client (NFR-013)", function()
      ns, env, fake = ui.load({ client = "classic", files = FILES })
      assert.same({}, fake.tooltipPostCalls)
    end)

    it("writes no global while it shows a note", function()
      load({ db = db({ ["thrall doomhammer"] = note("positive", "x") }) })
      addon.clearWrites(env)
      assert.equals(3, #hover())
      assert.same({}, addon.writes(env))
      assert.same({}, addon.leaks(env))
    end)
  end)
end)
