-- MenuEntry (MENU-001..010, DATA-006/007, NFR-004, SAFE-009): "Codex Note" / "Edit Codex
-- Note" at the end of every player menu. Menus open the way the client builds them
-- (spec/helpers/apis.lua): fake.openUnitPopup runs UnitPopupManager:OpenMenu (each client's
-- contextData: surname on Forever, server on Retail, the names from UnitNameUnmodified),
-- Blizzard's own entries first, then the ModifyMenu callbacks; fake.renderMenu draws an
-- element on a compositor frame, fake.hoverMenu runs its OnEnter, fake.clickMenu its Pick.
-- Expected text is written out here, not read from the addon. The addon loads its core,
-- Menu and the UI files only: no other integration registers anything.
local contained = require("spec.helpers.contained")
local secret = require("spec.helpers.secret")
local style = require("spec.helpers.marker_style")
local ui = require("spec.helpers.ui")

local MEDIA = "Interface\\AddOns\\PlayerCodex\\Media\\Status-"
local HIDDEN = "Not available during this match. The player's name is hidden by Blizzard until the match ends."
local PARTIAL = "Full name unavailable here. Player Codex needs the full first and last name."
local TAGS = { "TARGET", "FOCUS", "PLAYER", "PARTY", "RAID_PLAYER", "RAID", "ENEMY_PLAYER", "FRIEND",
  "FRIEND_OFFLINE", "CHAT_ROSTER", "GUILD", "GUILD_OFFLINE", "COMMUNITIES_WOW_MEMBER",
  "COMMUNITIES_GUILD_MEMBER", "RECENT_ALLY", "RECENT_ALLY_OFFLINE", "PVP_SCOREBOARD", "WORLD_STATE_SCORE" }

local FILES = ui.filesBefore("Core/Init.lua")
FILES[#FILES + 1] = "Core/Init.lua"
FILES[#FILES + 1] = "Integrations/Menu.lua"
FILES[#FILES + 1] = "Integrations/WhoCheck.lua" -- 1.4.0: the note window's new-note mode needs it
-- The UI files the note flow uses; the list window (TASK-013) hands Slash its opener at load
-- and has no part in the menu.
for _, f in ipairs(ui.FILES) do
  -- TASK-051: the rate line and card hang off Integrations/Group.lua, no part of the note flow
  if f:match("^UI/") and f ~= "UI/ListWindow.lua" and not f:match("^UI/Rate") then FILES[#FILES + 1] = f end
end

local function note(status) return { name = "x", status = status, comment = "", created = 1, updated = 1, source = "codex" } end
local NOTES = {
  forever = { ["thrall doomhammer"] = note("negative"), ["jaina proudmoore"] = note("positive") },
  retail = { ["thrall-argentdawn"] = note("negative"), ["jaina-stormrage"] = note("positive"),
    ["thrall-doomhammer"] = note("positive") },
}

-- target Thrall (noted Negative, every detail; Retail: the player's realm), party1 Jaina
-- (noted Positive; Retail: Stormrage), focus Garrosh (no note), npc Hogger (not a player).
local function units(c)
  local forever = c == "forever"
  return {
    target = { guid = "Player-1-00000001", name = "Thrall", second = forever and "Doomhammer" or nil, player = true,
      class = { "Shaman", "SHAMAN", 7 }, race = { "Orc", "Orc", 2 }, level = 60,
      guild = { "Horde Elite", "Officer", 1 } },
    party1 = { guid = "Player-1-00000002", name = "Jaina", second = forever and "Proudmoore" or "Stormrage",
      player = true, level = 60 },
    focus = { guid = "Player-1-00000003", name = "Garrosh", second = forever and "Hellscream" or nil, player = true },
    npc = { guid = "Creature-0-1", name = "Hogger", player = false, level = 11 },
  }
end

local THRALL = { forever = "thrall doomhammer", retail = "thrall-argentdawn" }
local THRALL_NAME = { forever = "Thrall Doomhammer", retail = "Thrall-ArgentDawn" }
local FULL = { forever = "Thrall-Doomhammer", retail = "Thrall-ArgentDawn" } -- a chat link's name
local OWN = { forever = "Arthas-Menethil", retail = "Arthas" }
local THRALL_DETAILS = { class = "SHAMAN", race = "Orc", level = 60, guild = "Horde Elite" }

local function copy(t)
  local out = {}
  for k, v in pairs(t) do out[k] = type(v) == "table" and copy(v) or v end
  return out
end

local function with(base, extra)
  local out = copy(base)
  for k, v in pairs(extra) do out[k] = v end
  return out
end

-- Every case runs on Forever and on both Retail builds the TOC lists: 12.1.5, whose UnitPopup
-- writes contextData.server, and 12.1.7, which writes contextData.surname and splits a
-- unit-less "Name-Realm" only while RegionalUniqueNamesEnabled() is false
-- (Blizzard_UnitPopupShared/UnitPopupShared.lua:33-50 on the live branch, build 71263). On
-- Retail it is false here: Retail names carry realms (the comment at :44; MN-07 checks it in
-- game). c is the name form (forever or retail), field the build's second-part field.
local BUILDS = {
  { client = "forever", form = "forever", label = "forever", field = "surname" },
  { client = "retail", form = "retail", label = "retail 12.1.5", field = "server" },
  { client = "retail_ptr", form = "retail", label = "retail 12.1.7", field = "surname" },
}

describe("MenuEntry", function()
  for _, build in ipairs(BUILDS) do
    local c, field = build.form, build.field
    describe("(" .. build.label .. ")", function()
      local ns, env, fake

      local function load(opts)
        opts = opts or {}
        ns, env, fake = ui.load({ client = build.client, files = FILES, login = opts.login,
          db = { version = 1, client = c, notes = copy(NOTES[c]) } })
        for token, u in pairs(units(c)) do fake.units[token] = u end
        if build.client == "retail_ptr" then fake.regionalNames = false end
      end

      -- The elements added after Blizzard's.
      local function ours(root)
        local out = {}
        for i = #root.stock + 1, #root.elements do out[#out + 1] = root.elements[i] end
        return out
      end

      -- Exactly a divider and one button after Blizzard's elements: the button.
      local function entry(root)
        local added = ours(root)
        assert.equals(2, #added, "a divider and one button after Blizzard's elements")
        assert.equals("divider", added[1].kind)
        assert.equals("button", added[2].kind)
        return added[2]
      end

      -- The tooltip lines hovering e shows.
      local function hover(e)
        fake.hoverMenu(e)
        local out = {}
        for i, line in ipairs(fake.tooltip.lines) do out[i] = line[1] end
        return out
      end

      local function openWindow()
        return ui.spy(ns.NoteWindow, "Open")
      end

      before_each(function() load() end)

      -------------------------------------------------------------------------
      describe("registration", function()
        it("registers through Init: one wrapped callback for each of the 18 tags at PLAYER_LOGIN", function()
          load({ login = false })
          assert.is_nil(next(fake.menuCallbacks))
          assert.same({ "Menu", "Settings", "MinimapButton", "Onboarding" }, ns.Init.Registered()) -- TASK-038: the tour's
          fake.fire("ADDON_LOADED", "PlayerCodex", false)
          fake.fire("PLAYER_LOGIN")
          local tags, first = {}, nil
          for _, call in ipairs(fake.apiCalls) do
            if call[1] == "Menu.ModifyMenu" then
              tags[#tags + 1] = call[2]
              assert.is_true(ns.Guard.IsWrapped(call[3]))
              first = first or call[3]
              assert.is_true(rawequal(first, call[3]))
            end
          end
          local expected = {}
          for i, tag in ipairs(TAGS) do expected[i] = "MENU_UNIT_" .. tag end
          assert.same(expected, tags)
          local n = 0
          for _, list in pairs(fake.menuCallbacks) do
            n = n + 1
            assert.equals(1, #list)
          end
          assert.equals(18, n)
        end)
      end)

      -------------------------------------------------------------------------
      describe("after Blizzard's elements, which stay as they were", function()
        for _, tag in ipairs(TAGS) do
          it("adds a divider and the entry at the end of MENU_UNIT_" .. tag, function()
            local root = fake.openUnitPopup(tag, { name = FULL[c] })
            assert.equals(#root.stock + 2, #root.elements)
            assert.is_true(#root.stock > 0)
            for i, stock in ipairs(root.stock) do
              local e, fields = stock[1], stock[2]
              assert.is_true(rawequal(e, root.elements[i]), "element " .. i .. " moved")
              for k, v in pairs(fields) do
                if k == "initializers" then
                  assert.same(v, e.initializers)
                else
                  assert.is_true(rawequal(v, e[k]), "element " .. i .. " field " .. k .. " changed")
                end
              end
            end
            assert.equals("Edit Codex Note", entry(root).text)
          end)
        end

        it("comes after a section title Blizzard left queued (Insert flushes it first)", function()
          local root = fake.openUnitPopup("FRIEND", { name = FULL[c] }, function(owner, r)
            fake.stockPopup(owner, r)
            r:QueueTitle("Interact")
          end)
          local n = #root.elements
          assert.same({ "title", "Interact" }, { root.elements[n - 2].kind, root.elements[n - 2].text })
          assert.equals("divider", root.elements[n - 1].kind)
          assert.equals("Edit Codex Note", root.elements[n].text)
        end)

        it("leaves the menus it does not join as they were", function()
          for _, tag in ipairs({ "SELF", "BN_FRIEND", "PET", "VEHICLE" }) do
            local root = fake.openUnitPopup(tag, { name = FULL[c] })
            assert.equals(#root.stock, #root.elements, tag)
          end
          assert.equals("Edit Codex Note", entry(fake.openUnitPopup("FRIEND", { name = FULL[c] })).text) -- control
        end)

        it("calls only CreateDivider and CreateButton on the menu and nothing on Blizzard's elements", function()
          local calls, depth = {}, 0
          local function record(obj)
            for k, v in pairs(obj) do
              if type(v) == "function" then
                obj[k] = function(...)
                  if depth == 0 then calls[#calls + 1] = k end
                  depth = depth + 1
                  local r = { n = 0 }
                  local function keep(ok, ...) r = { ok = ok, n = select("#", ...), ... } end
                  keep(pcall(v, ...))
                  depth = depth - 1
                  if not r.ok then error(r[1], 0) end
                  return unpack(r, 1, r.n)
                end
              end
            end
          end
          local root = fake.openUnitPopup("TARGET", { unit = "target" }, function(owner, r)
            fake.stockPopup(owner, r)
            record(r)
            for _, e in ipairs(r.elements) do record(e) end
          end)
          assert.same({ "CreateDivider", "CreateButton" }, calls)
          assert.equals("Edit Codex Note", entry(root).text)
        end)
      end)

      -------------------------------------------------------------------------
      describe("what the entry shows", function()
        it("reads Codex Note for a player without a note: enabled, wrapped, no icon", function()
          local e = entry(fake.openUnitPopup("FOCUS", { unit = "focus" }))
          assert.equals("Codex Note", e.text)
          assert.is_true(e:IsEnabled())
          assert.is_true(ns.Guard.IsWrapped(e.responder))
          assert.same({}, e.initializers)
          local frame = fake.renderMenu(e)
          assert.equals(1, select("#", frame:GetRegions()))
        end)

        for token, status in pairs({ target = "Negative", party1 = "Positive" }) do
          it("reads Edit Codex Note with the 13-unit " .. status .. " icon before the label (" .. token .. ")", function()
            local e = entry(fake.openUnitPopup("PARTY", { unit = token }))
            assert.equals("Edit Codex Note", e.text)
            assert.is_true(e:IsEnabled())
            assert.equals(1, #e.initializers)
            assert.is_true(ns.Guard.IsWrapped(e.initializers[1]))
            local frame = fake.renderMenu(e)
            local regions = { frame:GetRegions() }
            assert.equals(2, #regions)
            local icon = regions[2]
            assert.equals("Texture", icon:GetObjectType())
            assert.equals(MEDIA .. status, icon:GetTexture())
            assert.same({ 13, 13 }, { icon:GetSize() })
            assert.same({ "LEFT", frame, "LEFT", 0, 0 }, { icon:GetPoint(1) })
            assert.is_nil(icon.vertex) -- the shape, not a tint
            assert.is_nil(icon.color)
            assert.equals(1, frame.fontString:GetNumPoints())
            assert.same({ "LEFT", icon, "RIGHT", 6, 0 }, { frame.fontString:GetPoint(1) })
            assert.equals("Edit Codex Note", frame.fontString:GetText())
          end)
        end

        -- MN-style (TASK-025; MARK-021, MARK-013): the icon initializer while the icon shows, the
        -- escaped rating word in its lifted hue after the text while the word shows.
        local function colored(status, word)
          return "|cff" .. style.HEX[status] .. word .. "|r"
        end

        it("MN-style word only: Edit Codex Note and the coloured word, no icon initializer", function()
          style.set(ns, false, true)
          local e = entry(fake.openUnitPopup("PARTY", { unit = "target" }))
          assert.equals("Edit Codex Note " .. colored("negative", "Bad"), e.text)
          assert.same({}, e.initializers)
          local frame = fake.renderMenu(e)
          assert.equals(1, select("#", frame:GetRegions()))
          assert.equals("Edit Codex Note " .. colored("negative", "Bad"), frame.fontString:GetText())
          e = entry(fake.openUnitPopup("PARTY", { unit = "party1" }))
          assert.equals("Edit Codex Note " .. colored("positive", "Good"), e.text)
        end)

        it("MN-style both: the icon initializer and the word; icon only: the 0.1 entry", function()
          style.set(ns, true, true)
          local e = entry(fake.openUnitPopup("PARTY", { unit = "target" }))
          assert.equals("Edit Codex Note " .. colored("negative", "Bad"), e.text)
          assert.equals(1, #e.initializers)
          local regions = { fake.renderMenu(e):GetRegions() }
          assert.equals(MEDIA .. "Negative", regions[2]:GetTexture())
          style.set(ns, true, false)
          e = entry(fake.openUnitPopup("PARTY", { unit = "target" }))
          assert.equals("Edit Codex Note", e.text)
          assert.equals(1, #e.initializers)
        end)

        it("MN-style a custom word shows escaped and whole; an unnoted player reads Codex Note in every mode", function()
          style.set(ns, false, true)
          style.custom(ns, { negative = "|cffNinja" })
          assert.equals("Edit Codex Note " .. colored("negative", "||cffNinja"),
            entry(fake.openUnitPopup("PARTY", { unit = "target" })).text)
          style.custom(ns, { negative = ("\231\149\140"):rep(12) })
          assert.equals("Edit Codex Note " .. colored("negative", ("\231\149\140"):rep(12)),
            entry(fake.openUnitPopup("PARTY", { unit = "target" })).text)
          for _, mode in ipairs(style.MODES) do
            style.set(ns, mode[2], mode[3])
            local e = entry(fake.openUnitPopup("FOCUS", { unit = "focus" }))
            assert.equals("Codex Note", e.text, mode[1])
            assert.same({}, e.initializers, mode[1])
          end
        end)

        it("MN-style the disabled entry carries no marker, and the word shows during a PvP match", function()
          style.set(ns, false, true)
          assert.equals("Codex Note", entry(fake.openMenu("MENU_UNIT_FRIEND", nil, { name = secret.new("string") })).text)
          fake.changeRestriction(env.Enum.AddOnRestrictionType.PvPMatch, true)
          fake.flush()
          assert.equals("Edit Codex Note " .. colored("negative", "Bad"),
            entry(fake.openUnitPopup("PARTY", { unit = "target" })).text)
        end)

        it("is disabled, with the hidden-name tooltip, for a secret name and no unit", function()
          local window = openWindow()
          local s = secret.new("string")
          local e = entry(fake.openMenu("MENU_UNIT_FRIEND", nil, { name = s }))
          assert.equals("Codex Note", e.text)
          assert.is_false(e:IsEnabled())
          assert.is_nil(e.responder)
          assert.same({}, e.initializers)
          assert.is_true(fake.secretCalls.vetted(s))
          assert.same({ "Codex Note", HIDDEN }, hover(e))
          assert.is_false(fake.clickMenu(e))
          assert.equals(0, window.n)
          assert.same({}, env.errors)
        end)

        it("is disabled with the hidden-name tooltip when the unit's names are both hidden", function()
          fake.units.target.nameRestricted = true
          fake.units.target.identityRestricted = true
          local root = fake.openUnitPopup("TARGET", { unit = "target" })
          assert.is_true(secret.is(root.contextData.name))
          local e = entry(root)
          assert.is_false(e:IsEnabled())
          assert.same({ "Codex Note", HIDDEN }, hover(e))
        end)

        it("is disabled with the hidden-name tooltip for a readable name with a secret second part", function()
          local s = secret.new("string")
          local ctx = { name = "Thrall" }
          ctx[field] = s
          local e = entry(fake.openMenu("MENU_UNIT_FRIEND", nil, ctx))
          assert.is_false(e:IsEnabled())
          assert.same({ "Codex Note", HIDDEN }, hover(e))
          assert.is_true(fake.secretCalls.vetted(s))
        end)

        it("never hands a secret unit token to a unit API", function()
          local s = secret.new("string")
          local e = entry(fake.openMenu("MENU_UNIT_FRIEND", nil, { unit = s, name = FULL[c] }))
          assert.equals("Edit Codex Note", e.text)
          assert.is_true(fake.secretCalls.vetted(s))
          fake.clickMenu(e)
          for _, call in ipairs(fake.apiCalls) do
            for i = 2, #call do assert.is_false(rawequal(s, call[i]), call[1] .. " got the secret unit") end
          end
        end)

        it("takes a unit that is not a string for no unit", function()
          local e = entry(fake.openMenu("MENU_UNIT_FRIEND", nil, { unit = 7, name = FULL[c] }))
          assert.equals("Edit Codex Note", e.text)
          assert.same({}, env.errors)
        end)

        if c == "forever" then
          it("is disabled with the full-name tooltip for a name without a surname", function()
            fake.units.target.second = nil
            local fromUnit = entry(fake.openUnitPopup("TARGET", { unit = "target" }))
            local fromName = entry(fake.openMenu("MENU_UNIT_FRIEND", nil, { name = "Thrall" }))
            for _, e in ipairs({ fromUnit, fromName }) do
              assert.equals("Codex Note", e.text)
              assert.is_false(e:IsEnabled())
              assert.is_nil(e.responder)
              assert.same({ "Codex Note", PARTIAL }, hover(e))
            end
          end)
        else
          it("keys a unit without a realm with the player's realm, enabled", function()
            assert.is_nil(fake.units.target.second)
            local window = openWindow()
            local e = entry(fake.openUnitPopup("TARGET", { unit = "target" }))
            assert.equals("Edit Codex Note", e.text)
            assert.is_true(e:IsEnabled())
            fake.clickMenu(e)
            assert.equals("thrall-argentdawn", window.calls[1][1])
          end)
        end

        it("adds nothing for a contextData that is not a table", function()
          for _, ctx in ipairs({ false, "Thrall", 7 }) do
            local root = fake.openMenu("MENU_UNIT_FRIEND", nil, ctx)
            assert.equals(0, #root.elements)
          end
          assert.equals(0, #ns.Guard.Errors())
          assert.equals("Edit Codex Note", entry(fake.openMenu("MENU_UNIT_FRIEND", nil, { name = FULL[c] })).text)
        end)

        it("adds nothing for a blank or non-text name", function()
          for _, name in ipairs({ "", "  ", 42 }) do
            local root = fake.openMenu("MENU_UNIT_FRIEND", nil, { name = name })
            assert.equals(0, #root.elements)
          end
          assert.equals("Edit Codex Note", entry(fake.openMenu("MENU_UNIT_FRIEND", nil, { name = FULL[c] })).text)
        end)
      end)

      -------------------------------------------------------------------------
      describe("where the name comes from", function()
        it("works in a battleground: the unit's name while the menu's own is secret (SAFE-009)", function()
          fake.changeRestriction(env.Enum.AddOnRestrictionType.PvPMatch, true)
          fake.flush()
          assert.is_true(ns.Guard.IsChatLocked())
          fake.units.target.identityRestricted = true
          local window = openWindow()
          local root = fake.openUnitPopup("ENEMY_PLAYER", { unit = "target" })
          assert.is_true(secret.is(root.contextData.name))
          local e = entry(root)
          assert.equals("Edit Codex Note", e.text)
          assert.is_true(e:IsEnabled())
          assert.is_true(fake.clickMenu(e))
          assert.equals(1, window.n)
          assert.equals(THRALL[c], window.calls[1][1])
          assert.same({ name = THRALL_NAME[c], level = 60, guild = "Horde Elite" }, window.calls[1][2])
          assert.same({}, env.errors)
        end)

        it("prefers the unit's name to the menu's", function()
          local window = openWindow()
          fake.clickMenu(entry(fake.openMenu("MENU_UNIT_TARGET", nil, { unit = "target", name = "Garrosh" })))
          assert.equals(THRALL[c], window.calls[1][1])
        end)

        it("adds nothing for an NPC or a unit the client does not know, whatever the menu's name", function()
          for _, token in ipairs({ "npc", "boss1" }) do
            local root = fake.openMenu("MENU_UNIT_TARGET", nil, { unit = token, name = FULL[c] })
            assert.equals(0, #root.elements, token)
          end
          local control = fake.openMenu("MENU_UNIT_TARGET", nil, { unit = "target", name = FULL[c] })
          assert.equals("Edit Codex Note", entry(control).text)
        end)

        it("reads the second part from this client's own field", function()
          local window = openWindow()
          if c == "forever" then
            local e = entry(fake.openMenu("MENU_UNIT_RECENT_ALLY", nil, { name = "Thrall", server = "Doomhammer" }))
            assert.is_false(e:IsEnabled())
            assert.same({ "Codex Note", PARTIAL }, hover(e))
          else
            -- surname first (12.1.7), then server (12.1.5): whichever build opened the menu.
            fake.clickMenu(entry(fake.openMenu("MENU_UNIT_FRIEND", nil,
              { name = "Jaina", surname = "Proudmoore", server = "Stormrage" })))
            fake.clickMenu(entry(fake.openMenu("MENU_UNIT_FRIEND", nil, { name = "Jaina", server = "Stormrage" })))
            fake.clickMenu(entry(fake.openMenu("MENU_UNIT_FRIEND", nil, { name = "Jaina", surname = "Stormrage" })))
            assert.same({ "jaina-proudmoore", "jaina-stormrage", "jaina-stormrage" },
              { window.calls[1][1], window.calls[2][1], window.calls[3][1] })
          end
        end)

        it("falls back to the menu's name when UnitIsPlayer is secret", function()
          local s = secret.new("boolean")
          fake.units.focus.player = s
          local e = entry(fake.openMenu("MENU_UNIT_FOCUS", nil, { unit = "focus", name = FULL[c] }))
          assert.equals("Edit Codex Note", e.text)
          assert.is_true(fake.secretCalls.vetted(s))
        end)

        it("falls back to the menu's name when UnitName is secret, and reads no details", function()
          fake.units.target.nameRestricted = true
          local window = openWindow()
          local e = entry(fake.openUnitPopup("TARGET", { unit = "target" }))
          assert.is_true(e:IsEnabled())
          fake.clickMenu(e)
          assert.equals(THRALL[c], window.calls[1][1])
          assert.same({ name = THRALL_NAME[c] }, window.calls[1][2])
        end)

        it("adds nothing for the player's own character, by unit or by name", function()
          assert.equals("Codex Note", entry(fake.openUnitPopup("FOCUS", { unit = "focus" })).text) -- control
          fake.units.focus = fake.units.player
          assert.equals(0, #ours(fake.openUnitPopup("FOCUS", { unit = "focus" })))
          assert.equals(0, #ours(fake.openUnitPopup("FRIEND", { name = OWN[c] })))
        end)

        it("adds nothing for the player's own unit when the comparison is secret (by name)", function()
          fake.units.focus = fake.units.player
          fake.units.player.guid = secret.new("string")
          assert.equals(0, #ours(fake.openUnitPopup("FOCUS", { unit = "focus" })))
          assert.equals("Edit Codex Note", entry(fake.openUnitPopup("TARGET", { unit = "target" })).text) -- control
        end)

        it("adds nothing for the player's own unit when its names are hidden (by unit)", function()
          fake.units.focus = fake.units.player
          fake.units.player.nameRestricted = true
          fake.units.player.identityRestricted = true
          assert.equals(0, #ours(fake.openUnitPopup("FOCUS", { unit = "focus" })))
          fake.units.target.nameRestricted = true -- control: another player so hidden gets the disabled entry
          fake.units.target.identityRestricted = true
          assert.is_false(entry(fake.openUnitPopup("TARGET", { unit = "target" })):IsEnabled())
        end)
      end)

      -------------------------------------------------------------------------
      -- TASK-031: a player from another realm in a menu without a unit (friends, chat, guild,
      -- communities, recent allies) is keyed by the realm in his name, never the player's.
      -- Retail keeps a note for thrall-doomhammer (Positive) apart from thrall-argentdawn
      -- (Negative), so the wrong key shows the wrong icon.
      describe("a player from another realm in a menu without a unit", function()
        local CROSS = { forever = "thrall doomhammer", retail = "thrall-doomhammer" }
        local CROSS_NAME = { forever = "Thrall Doomhammer", retail = "Thrall-Doomhammer" }
        local CROSS_ICON = { forever = MEDIA .. "Negative", retail = MEDIA .. "Positive" }
        local NO_UNIT = { "FRIEND", "FRIEND_OFFLINE", "CHAT_ROSTER", "GUILD", "GUILD_OFFLINE",
          "COMMUNITIES_WOW_MEMBER", "COMMUNITIES_GUILD_MEMBER", "RECENT_ALLY", "RECENT_ALLY_OFFLINE" }

        -- The entry's key, display name and icon, by its click.
        local function opened(e)
          local window = openWindow()
          assert.is_true(e:IsEnabled())
          fake.clickMenu(e)
          return window.calls[1][1], window.calls[1][2].name, e:GetData().icon
        end

        for _, tag in ipairs(NO_UNIT) do
          it("keys Thrall-Doomhammer by his own realm on MENU_UNIT_" .. tag, function()
            local root = fake.openUnitPopup(tag, { name = "Thrall-Doomhammer" })
            if c == "retail" then assert.equals("Doomhammer", root.contextData[field]) end -- the build split it
            local e = entry(root)
            assert.equals("Edit Codex Note", e.text)
            assert.same({ CROSS[c], CROSS_NAME[c], CROSS_ICON[c] }, { opened(e) })
          end)
        end

        if c == "retail" then
          it("keys the realm from the second part of either build's field", function()
            for _, ctx in ipairs({ { name = "Thrall", surname = "Doomhammer" }, { name = "Thrall", server = "Doomhammer" } }) do
              assert.same({ CROSS.retail, CROSS_NAME.retail, CROSS_ICON.retail },
                { opened(entry(fake.openMenu("MENU_UNIT_CHAT_ROSTER", nil, ctx))) })
            end
          end)

          it("keys a hyphenated name with no second part as a chat sender (regional names, no split)", function()
            local key = { opened(entry(fake.openMenu("MENU_UNIT_GUILD", nil, { name = "Thrall-Doomhammer" }))) }
            assert.same({ CROSS.retail, CROSS_NAME.retail, CROSS_ICON.retail }, key)
            assert.equals(ns.Names.FromChatSender("Thrall-Doomhammer"), key[1])
            fake.regionalNames = true
            local root = fake.openUnitPopup("COMMUNITIES_WOW_MEMBER", { name = "Thrall-Doomhammer" })
            assert.is_nil(root.contextData.surname)
            assert.same({ CROSS.retail, CROSS_NAME.retail, CROSS_ICON.retail }, { opened(entry(root)) })
          end)

          it("still keys a player of the same realm with the player's realm", function()
            for _, name in ipairs({ "Thrall-ArgentDawn", "Thrall" }) do
              assert.same({ "thrall-argentdawn", "Thrall-ArgentDawn", MEDIA .. "Negative" },
                { opened(entry(fake.openUnitPopup("CHAT_ROSTER", { name = name }))) })
            end
          end)

          for _, f in ipairs({ "surname", "server" }) do
            it("is disabled with the hidden-name tooltip for a secret " .. f .. ", whatever the other field holds", function()
              local s = secret.new("string")
              local ctx = { name = "Thrall", surname = "Doomhammer", server = "Doomhammer" }
              ctx[f] = s
              if f == "server" then ctx.surname = nil end
              local e = entry(fake.openMenu("MENU_UNIT_RECENT_ALLY", nil, ctx))
              assert.is_false(e:IsEnabled())
              assert.same({ "Codex Note", HIDDEN }, hover(e))
              assert.is_true(fake.secretCalls.vetted(s))
            end)
          end

          it("keys the very value it vetted: each field is read once", function()
            for _, f in ipairs({ "surname", "server" }) do
              local reads, answers = 0, { "Doomhammer", "Stormrage" }
              local ctx = setmetatable({ name = "Thrall" }, { __index = function(_, k)
                if k ~= f then return nil end
                reads = reads + 1
                return answers[reads]
              end })
              assert.same({ CROSS.retail, CROSS_NAME.retail, CROSS_ICON.retail },
                { opened(entry(fake.openMenu("MENU_UNIT_GUILD", nil, ctx))) })
              assert.equals(1, reads, f)
            end
          end)

          it("adds nothing for a surname that is no text, and never falls back to the server", function()
            for _, bad in ipairs({ 7, false, {} }) do
              local root = fake.openMenu("MENU_UNIT_FRIEND", nil, { name = "Thrall", surname = bad, server = "Doomhammer" })
              assert.equals(0, #ours(root), tostring(bad))
            end
            assert.same({ CROSS.retail, CROSS_NAME.retail, CROSS_ICON.retail }, -- control
              { opened(entry(fake.openMenu("MENU_UNIT_FRIEND", nil, { name = "Thrall", server = "Doomhammer" }))) })
          end)
        end
      end)

      -------------------------------------------------------------------------
      -- The owner's main flow: right-click a portrait in a battleground. The chat lock is on
      -- (PvPMatch), the menu's own names can be secret, and the entry must still be there:
      -- enabled where a name is readable, present and disabled where it is not (MENU-006,
      -- SAFE-009). Nothing in Menu asks for the lock, so each outcome must equal the
      -- unlocked one.
      describe("in a PvP match, with the chat lock on", function()
        local GARROSH = { forever = "garrosh hellscream", retail = "garrosh-argentdawn" }

        before_each(function()
          fake.changeRestriction(env.Enum.AddOnRestrictionType.PvPMatch, true)
          fake.flush()
          assert.is_true(ns.Guard.IsChatLocked())
        end)

        it("reads Codex Note, enabled and clickable, for an unnoted player whose unit name is readable", function()
          local window = openWindow()
          local root = fake.openUnitPopup("ENEMY_PLAYER", { unit = "focus" })
          local e = entry(root)
          assert.equals("Codex Note", e.text)
          assert.is_true(e:IsEnabled())
          assert.is_true(ns.Guard.IsWrapped(e.responder))
          assert.same({}, e.initializers)
          assert.is_true(fake.clickMenu(e))
          assert.equals(1, window.n)
          assert.equals(GARROSH[c], window.calls[1][1])
          assert.same({}, env.errors)
        end)

        it("reads Edit Codex Note with the Negative icon before the label for a noted player", function()
          fake.units.target.identityRestricted = true
          local root = fake.openUnitPopup("ENEMY_PLAYER", { unit = "target" })
          assert.is_true(secret.is(root.contextData.name))
          local e = entry(root)
          assert.equals("Edit Codex Note", e.text)
          assert.is_true(e:IsEnabled())
          assert.equals(1, #e.initializers)
          local frame = fake.renderMenu(e)
          local regions = { frame:GetRegions() }
          assert.equals(2, #regions)
          assert.equals(MEDIA .. "Negative", regions[2]:GetTexture())
          assert.same({ "LEFT", regions[2], "RIGHT", 6, 0 }, { frame.fontString:GetPoint(1) })
          assert.equals("Edit Codex Note", frame.fontString:GetText())
        end)

        local HIDDEN_CASES = {
          { "a secret name and no unit", function()
            return fake.openMenu("MENU_UNIT_FRIEND", nil, { name = secret.new("string") })
          end },
          { "a unit whose names are both hidden, though the player is noted", function()
            fake.units.target.nameRestricted = true
            fake.units.target.identityRestricted = true
            return fake.openUnitPopup("ENEMY_PLAYER", { unit = "target" })
          end },
          { "a readable name with a secret second part", function()
            local ctx = { name = "Thrall" }
            ctx[field] = secret.new("string")
            return fake.openMenu("MENU_UNIT_PVP_SCOREBOARD", nil, ctx)
          end },
        }
        for _, case in ipairs(HIDDEN_CASES) do
          it("keeps the entry, disabled with the exact hidden-name tooltip, for " .. case[1], function()
            local window = openWindow()
            local e = entry(case[2]())
            assert.equals("Codex Note", e.text)
            assert.is_false(e:IsEnabled())
            assert.is_nil(e.responder)
            assert.same({}, e.initializers)
            assert.same({ "Codex Note", HIDDEN }, hover(e))
            assert.is_false(fake.clickMenu(e))
            assert.equals(0, window.n)
            assert.same({}, env.errors)
          end)
        end

        if c == "forever" then
          it("keeps the entry, disabled with the full-name tooltip, for a name without a surname", function()
            fake.units.target.second = nil
            local fromUnit = entry(fake.openUnitPopup("ENEMY_PLAYER", { unit = "target" }))
            local fromName = entry(fake.openMenu("MENU_UNIT_FRIEND", nil, { name = "Thrall" }))
            for _, e in ipairs({ fromUnit, fromName }) do
              assert.equals("Codex Note", e.text)
              assert.is_false(e:IsEnabled())
              assert.is_nil(e.responder)
              assert.same({ "Codex Note", PARTIAL }, hover(e))
            end
          end)
        else
          it("keys a unit without a realm with the player's realm, enabled, noted", function()
            assert.is_nil(fake.units.target.second)
            local window = openWindow()
            local e = entry(fake.openUnitPopup("ENEMY_PLAYER", { unit = "target" }))
            assert.equals("Edit Codex Note", e.text)
            assert.is_true(e:IsEnabled())
            assert.is_true(fake.clickMenu(e))
            assert.equals("thrall-argentdawn", window.calls[1][1])
          end)
        end
      end)

      -------------------------------------------------------------------------
      describe("the click", function()
        it("opens the note window with the unit's class, race, level and guild, and closes the menu", function()
          local window = openWindow()
          local root = fake.openUnitPopup("TARGET", { unit = "target" })
          assert.is_true(fake.clickMenu(entry(root)))
          assert.equals(1, window.n)
          assert.equals(2, window.calls[1].n)
          assert.equals(THRALL[c], window.calls[1][1])
          assert.same(with({ name = THRALL_NAME[c] }, THRALL_DETAILS), window.calls[1][2])
          assert.is_true(root.closed)
        end)

        local SECRET_FIELD = {
          class = function(u, s) u.class = { "Shaman", s, 7 } end,
          race = function(u, s) u.race = { s, "Orc", 2 } end,
          level = function(u, s) u.level = s end,
          guild = function(u, s) u.guild = { s, "Officer", 1 } end,
        }
        for field, set in pairs(SECRET_FIELD) do
          it("leaves out a secret " .. field .. " and keeps the rest", function()
            local s = secret.new(field == "level" and "number" or "string")
            set(fake.units.target, s)
            local window = openWindow()
            fake.clickMenu(entry(fake.openUnitPopup("TARGET", { unit = "target" })))
            local expected = with({ name = THRALL_NAME[c] }, THRALL_DETAILS)
            expected[field] = nil
            assert.same(expected, window.calls[1][2])
            assert.is_true(fake.secretCalls.vetted(s))
          end)
        end

        it("reads no details when the unit is someone else by the time of the click", function()
          local window = openWindow()
          local e = entry(fake.openUnitPopup("TARGET", { unit = "target" }))
          fake.units.target = fake.units.focus
          fake.clickMenu(e)
          assert.equals(THRALL[c], window.calls[1][1])
          assert.same({ name = THRALL_NAME[c] }, window.calls[1][2])
        end)

        it("asks no unit API at the click of a menu without a unit", function()
          local window = openWindow()
          local e = entry(fake.openUnitPopup("FRIEND", { name = FULL[c] }))
          local before = #fake.apiCalls
          local unitName = ui.spy(env, "UnitName")
          fake.clickMenu(e)
          assert.equals(0, unitName.n)
          assert.equals(before, #fake.apiCalls)
          assert.same({ name = THRALL_NAME[c] }, window.calls[1][2])
        end)

        for _, api in ipairs({ "UnitClass", "UnitRace", "UnitLevel", "GetGuildInfo" }) do
          it("leaves out a detail whose API throws (" .. api .. ") and still opens the window", function()
            local window = openWindow()
            local e = entry(fake.openUnitPopup("TARGET", { unit = "target" }))
            env[api] = function() error("client failure") end
            fake.clickMenu(e)
            assert.equals(1, window.n)
            local expected = with({ name = THRALL_NAME[c] }, THRALL_DETAILS)
            expected[({ UnitClass = "class", UnitRace = "race", UnitLevel = "level", GetGuildInfo = "guild" })[api]] = nil
            assert.same(expected, window.calls[1][2])
            assert.equals(0, #ns.Guard.Errors())
          end)
        end

        it("shows the real note window with the player's name", function()
          fake.clickMenu(entry(fake.openUnitPopup("TARGET", { unit = "target" })))
          local frame = fake.named("PlayerCodexNoteWindow")
          assert.is_true(fake.visible(frame))
          assert.equals(THRALL_NAME[c], frame.Name:GetText())
          assert.equals("Level 60 Orc Shaman \194\183 <Horde Elite>", frame.Details:GetText())
        end)
      end)

      -------------------------------------------------------------------------
      describe("failures", function()
        local FAIL = {
          { "Names.FromParts", function() return ns.Names, "FromParts" end },
          { "Names.Display", function() return ns.Names, "Display" end },
          { "Store.Get", function() return ns.Store, "Get" end },
          { "Icons.Path", function() return ns.Icons, "Path" end },
          { "UnitName", function() return env, "UnitName" end },
          { "UnitIsPlayer", function() return env, "UnitIsPlayer" end },
          { "UnitIsUnit", function() return env, "UnitIsUnit" end },
        }
        for _, f in ipairs(FAIL) do
          it("adds nothing, not even the divider, when " .. f[1] .. " fails while resolving", function()
            local tbl, key = f[2]()
            local root
            contained.assert_contained(function() root = fake.openUnitPopup("TARGET", { unit = "target" }) end,
              { ns = ns, env = env, fail = { { tbl, key } } })
            assert.equals(#root.stock, #root.elements)
          end)
        end

        it("contains a failing note window at the click", function()
          local e = entry(fake.openUnitPopup("TARGET", { unit = "target" }))
          contained.assert_contained(function() fake.clickMenu(e) end,
            { ns = ns, env = env, fail = { { ns.NoteWindow, "Open" } } })
        end)

        it("contains a failing icon initializer and keeps the label", function()
          local e = entry(fake.openUnitPopup("TARGET", { unit = "target" }))
          local frame
          contained.assert_contained(function() frame = fake.renderMenu(e) end,
            { ns = ns, env = env, fail = { { e, "GetData" } } })
          assert.equals("Edit Codex Note", frame.fontString:GetText())
        end)
      end)
    end)
  end
end)

-- TASK-031 acceptance: on each build, a note added from the chat roster menu of Thrall-Doomhammer
-- (no unit) is saved under his realm and decorates his chat lines, not those of a Thrall of the
-- player's own realm (Argent Dawn). Core, Menu, ChatDecor and the note window, all real.
describe("MenuEntry acceptance: a note from a chat menu decorates the player's chat lines", function()
  local CHAT_FILES = {}
  for i, f in ipairs(FILES) do CHAT_FILES[i] = f end
  CHAT_FILES[#CHAT_FILES + 1] = "Integrations/ChatDecor.lua"
  local KEY = { forever = "thrall doomhammer", retail = "thrall-doomhammer" }
  local ICON = "|T" .. MEDIA .. "Negative:0|t"

  for _, build in ipairs(BUILDS) do
    it("on " .. build.label, function()
      local ns, env, fake = ui.load({ client = build.client, files = CHAT_FILES,
        db = { version = 1, client = build.form, notes = {},
          settings = { chatIcons = true, tooltipNotes = true, windows = {} } } })
      if build.client == "retail_ptr" then fake.regionalNames = false end
      local function line(sender)
        return env.ChatFrameUtil.ProcessSenderNameFilters("CHAT_MSG_SAY", sender, "hello", sender, "", "", "", "",
          0, 0, "", 0, 7, "Player-1-00000009", 0, false, {})
      end
      local function last(root) return root.elements[#root.elements] end

      local e = last(fake.openUnitPopup("CHAT_ROSTER", { name = "Thrall-Doomhammer" }))
      assert.equals("Codex Note", e.text)
      assert.is_true(fake.clickMenu(e))
      local frame = fake.named("PlayerCodexNoteWindow")
      for _, b in ipairs(frame.Statuses) do
        if b.status == "negative" then fake.click(b) end
      end
      fake.click(frame.SaveButton)

      local saved = ns.Store.Get(KEY[build.form])
      assert.is_table(saved, "the note is saved under " .. KEY[build.form])
      assert.equals("negative", saved.status)
      assert.equals(ICON .. "Thrall-Doomhammer", line("Thrall-Doomhammer"))
      if build.form == "retail" then
        assert.is_nil(ns.Store.Get("thrall-argentdawn"))
        assert.equals("Thrall", line("Thrall"))
        assert.equals("Thrall-ArgentDawn", line("Thrall-ArgentDawn"))
      end
      assert.equals("Edit Codex Note", last(fake.openUnitPopup("GUILD", { name = "Thrall-Doomhammer" })).text)
      assert.same({}, env.errors)
    end)
  end
end)

-- TASK-033: the name-based resolver and the shared button builder the Group Finder menus use.
describe("MenuEntry.FromName and MenuEntry.AddButton (TASK-033)", function()
  local ns, env, fake
  local function load(c)
    ns, env, fake = ui.load({ client = c, files = FILES, db = { version = 1, client = c == "forever" and "forever" or "retail",
      notes = { ["thrallica doomhammer"] = note("negative"), ["thrallica-silvermoon"] = note("negative"),
        ["garrosh-argentdawn"] = note("positive") } } })
    for token, u in pairs(units(c == "forever" and "forever" or "retail")) do fake.units[token] = u end
  end
  local function bare() return fake.openMenu("MENU_TEST", nil, nil) end
  local function hover(e)
    fake.hoverMenu(e)
    local out = {}
    for i, line in ipairs(fake.tooltip.lines) do out[i] = line[1] end
    return out
  end

  describe("GM-fromname", function()
    it("a secret name gives the hidden-name reason and is never compared", function()
      load("retail")
      local s = secret.new("string")
      local names = ui.spy(ns.Names, "Key")
      assert.same({ reason = HIDDEN }, ns.MenuEntry.FromName(s))
      assert.is_true(fake.secretCalls.vetted(s))
      assert.equals(0, names.n)
    end)

    it("\"\", nil, a number and a table give nil", function()
      load("retail")
      for _, v in ipairs({ "", 42, {} }) do assert.is_nil(ns.MenuEntry.FromName(v)) end
      assert.is_nil(ns.MenuEntry.FromName(nil))
    end)

    it("Forever: a first name alone gives the full-name reason with the name; the player's own name gives nil", function()
      load("forever")
      assert.same({ reason = PARTIAL, display = "Thrallica" }, ns.MenuEntry.FromName("Thrallica"))
      assert.is_nil(ns.MenuEntry.FromName("Arthas Menethil"))
      assert.is_nil(ns.MenuEntry.FromName("Arthas-Menethil"))
    end)

    it("Forever: a first name alone gives the full-name reason before the own-name check (it may be someone else)", function()
      load("forever")
      fake.units.player.second = nil -- a character whose own name keys without a surname
      assert.same({ reason = PARTIAL, display = "Arthas" }, ns.MenuEntry.FromName("Arthas"))
    end)

    it("Forever: a noted full name gives key, display, noted and the marker by the choices", function()
      load("forever")
      assert.same({ key = "thrallica doomhammer", display = "Thrallica Doomhammer", noted = true,
        icon = MEDIA .. "Negative" }, ns.MenuEntry.FromName("Thrallica-Doomhammer"))
      style.set(ns, false, true)
      assert.same({ key = "thrallica doomhammer", display = "thrallica doomhammer", noted = true,
        word = "|cff" .. style.HEX.negative .. "Bad|r" }, ns.MenuEntry.FromName("thrallica doomhammer"))
      assert.same({ key = "garrosh hellscream", display = "Garrosh Hellscream", noted = false },
        ns.MenuEntry.FromName("Garrosh Hellscream"))
    end)

    it("Retail: Name-Realm keys by its realm, a realm-less name by the player's; no key gives the full-name reason", function()
      load("retail")
      assert.same({ key = "thrallica-silvermoon", display = "Thrallica-Silvermoon", noted = true, icon = MEDIA .. "Negative" },
        ns.MenuEntry.FromName("Thrallica-Silvermoon"))
      assert.same({ key = "garrosh-argentdawn", display = "Garrosh-ArgentDawn", noted = true, icon = MEDIA .. "Positive" },
        ns.MenuEntry.FromName("Garrosh"))
      assert.is_nil(ns.MenuEntry.FromName("Arthas"))
      assert.is_nil(ns.MenuEntry.FromName("Arthas-ArgentDawn"))
      assert.same({ reason = PARTIAL, display = "Two Words" }, ns.MenuEntry.FromName("Two Words"))
    end)
  end)

  describe("GM-button", function()
    it("a reason entry: disabled, its tooltip, no click, no addon code on hover", function()
      load("retail")
      local root = bare()
      local b = ns.MenuEntry.AddButton(root, { reason = HIDDEN }, "Hidden names")
      assert.is_true(rawequal(b, root.elements[1]))
      assert.equals("Hidden names", b.text)
      assert.is_false(b:IsEnabled())
      assert.is_nil(b.responder)
      assert.same({}, b.initializers)
      local spies = {}
      for _, k in ipairs({ "CanRead", "Safe" }) do spies[k] = ui.spy(ns.Guard, k) end
      assert.same({ "Hidden names", HIDDEN }, hover(b))
      assert.equals(0, spies.CanRead.n + spies.Safe.n)
    end)

    it("an enabled entry opens NoteWindow.Open(key, { name = display }), looked up at click time, and closes the menu", function()
      load("retail")
      local root = bare()
      local b = ns.MenuEntry.AddButton(root, ns.MenuEntry.FromName("Garrosh"), "Garrosh-ArgentDawn")
      assert.is_true(ns.Guard.IsWrapped(b.responder))
      local window = ui.spy(ns.NoteWindow, "Open")
      assert.is_true(fake.clickMenu(b))
      assert.same({ "garrosh-argentdawn", { name = "Garrosh-ArgentDawn" } }, { window.calls[1][1], window.calls[1][2] })
      assert.is_true(root.closed)
    end)

    it("with entry.unit the click captures class, race, level and guild; a FromName entry captures nothing and asks no unit API", function()
      load("forever")
      local root = bare()
      local window = ui.spy(ns.NoteWindow, "Open")
      local entry = ns.MenuEntry.Resolve({ unit = "target" })
      fake.clickMenu(ns.MenuEntry.AddButton(root, entry, "Edit Codex Note"))
      assert.same({ name = "Thrall Doomhammer", class = "SHAMAN", race = "Orc", level = 60, guild = "Horde Elite" }, window.calls[1][2])
      local named = ns.MenuEntry.FromName("Thrallica-Doomhammer")
      local unitName = ui.spy(env, "UnitName")
      fake.clickMenu(ns.MenuEntry.AddButton(root, named, "x"))
      assert.same({ name = "Thrallica Doomhammer" }, window.calls[2][2])
      assert.equals(0, unitName.n)
    end)

    it("the icon initializer only while entry.icon; the word after the label only while entry.word; on a submenu too", function()
      load("retail")
      local root = bare()
      local parent = root:CreateButton("Codex Note")
      local plain = ns.MenuEntry.AddButton(parent, { key = "k", display = "K" }, "K")
      assert.same({}, plain.initializers)
      assert.equals("K", plain.text)
      local marked = ns.MenuEntry.AddButton(parent, { key = "k", display = "K", icon = MEDIA .. "Negative", word = "W" }, "K")
      assert.equals(1, #marked.initializers)
      assert.equals("K W", marked.text)
      assert.same({ plain, marked }, parent.elements)
      assert.equals(1, #root.elements)
      local icon = select(2, fake.renderMenu(marked):GetRegions())
      assert.equals(MEDIA .. "Negative", icon:GetTexture())
    end)
  end)
end)
