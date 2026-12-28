-- The minimap button (1.1.0, TASK-047; docs/superpowers/specs/2026-12-06-tour-v2-and-minimap-button-design.md):
-- a round button on the Minimap's edge (LevelingAdvisor's design, no library), dragged round the
-- edge, shown unless "Show the minimap button" is off. From 1.3.3 (TASK-056) a click opens or closes
-- the list of notes and a right-click opens the Player Codex menu (until then a click opened the
-- settings and a right-click the list). The whole TOC loads.
local ui = require("spec.helpers.ui")
local secret = require("spec.helpers.secret")

local MARGIN, DEFAULT = 10, 200

describe("Minimap button", function()
  local ns, env, fake

  local function boot(settings, opts)
    opts = opts or {}
    opts.db = { version = 2, client = "forever", notes = {},
      settings = settings or { introSeen = true, newsSeen = "9.9.9" } }
    ns, env, fake = ui.load(opts)
  end
  local function button() return ns.MinimapButton.Frame() end
  -- The button's centre relative to the Minimap's centre.
  local function offset()
    local bx, by = button():GetCenter()
    local mx, my = env.Minimap:GetCenter()
    return bx - mx, by - my
  end
  local function near(want, got) assert.is_true(math.abs(want - got) < 0.01, ("%s ~= %s"):format(want, got)) end
  local function at(angle)
    local r = env.Minimap:GetWidth() / 2 + MARGIN
    local x, y = offset()
    near(math.cos(math.rad(angle)) * r, x)
    near(math.sin(math.rad(angle)) * r, y)
  end
  local function settingsOpened() return #fake.settings.opened end
  local function list() return env.PlayerCodexListWindow end
  -- 1.3.3 (TASK-056; the owner, 2026-12-13: "mislio sam na padajuci izbornik", and the items they
  -- picked): the right-click menu, each element as kind:text.
  -- 1.5.0 (TASK-058; the owner, 2026-12-28): "Report a bug…" under "What's new".
  local MENU = { "title:Player Codex", "button:All your notes", "button:Settings", "button:Show the tour",
    "button:What's new", "button:Report a bug…", "divider:", "button:Hide the minimap button" }
  local function shape(root)
    local out = {}
    for i, e in ipairs(root.elements) do out[i] = e.kind .. ":" .. (e.text or "") end
    return out
  end
  local function menus() return #fake.contextMenus end
  local function menu() return fake.contextMenus[#fake.contextMenus] end
  local function item(text)
    for _, e in ipairs(menu().root.elements) do
      if e.text == text then return e end
    end
    error("no menu item " .. text)
  end

  describe("MB-store", function()
    it("MB-store a fresh store shows the button at 200 degrees", function()
      boot({})
      assert.is_true(ns.Store.Setting("minimapButton"))
      assert.equals(DEFAULT, ns.Store.Setting("minimapAngle"))
    end)

    for _, bad in ipairs({ "x", true, {} }) do
      it("MB-store a stored angle of type " .. type(bad) .. " loads 200", function()
        boot({ minimapAngle = bad })
        assert.equals(DEFAULT, ns.Store.Setting("minimapAngle"))
      end)
    end
  end)

  describe("MB-show", function()
    it("MB-show after login the button is on the Minimap's edge at its stored angle, the codex logo in it", function()
      boot({ minimapAngle = 45 })
      assert.is_true(button():IsShown())
      assert.is_true(rawequal(env.Minimap, button():GetParent()))
      at(45)
      assert.equals(ns.Icons.LOGO, button().Icon:GetTexture())
    end)

    it("MB-show a fresh store: the button at 200 degrees", function()
      boot({})
      at(DEFAULT)
    end)

    it("MB-show with minimapButton false the button is hidden", function()
      boot({ minimapButton = false })
      assert.is_false(button():IsShown())
    end)

    it("MB-show without a Minimap (another addon removed it): no button, no error", function()
      boot({}, { without = { "Minimap" } })
      assert.is_nil(button())
      assert.same({}, ns.Guard.Errors())
    end)
  end)

  describe("MB-toggle", function()
    it("MB-toggle the setting hides and shows the button at once", function()
      boot({})
      ns.Store.SetSetting("minimapButton", false)
      assert.is_false(button():IsShown())
      ns.Store.SetSetting("minimapButton", true)
      assert.is_true(button():IsShown())
    end)

    it("MB-toggle the settings page's check box \"Show the minimap button\" turns it off and on", function()
      boot({})
      env.Settings.OpenToCategory(ns.SettingsPanel.CategoryID())
      local box = env.PlayerCodexSettingsMinimap
      assert.equals("Show the minimap button", box.Text:GetText())
      assert.is_true(box:GetChecked())
      fake.click(box)
      assert.is_false(ns.Store.Setting("minimapButton"))
      assert.is_false(button():IsShown())
      fake.click(box)
      assert.is_true(button():IsShown())
    end)
  end)

  -- 1.3.3 (TASK-056, the owner, 2026-12-13: "lijevi klik mora otvorit codex popis. a desni
  -- izbornik"): a left click opens or closes the list of notes, a right click opens the settings.
  -- Until 1.3.3 it was the other way round.
  describe("MB-click", function()
    it("MB-click a left click opens the list of notes, and again closes it", function()
      boot({})
      fake.click(button(), "LeftButton")
      assert.is_true(list():IsShown())
      assert.equals(0, settingsOpened())
      fake.click(button(), "LeftButton")
      assert.is_false(list():IsShown())
      assert.equals(0, settingsOpened())
    end)

    it("MB-click a right click opens the Player Codex menu on the button, and opens nothing else", function()
      boot({})
      fake.click(button(), "RightButton")
      assert.equals(1, menus())
      assert.is_true(rawequal(button(), menu().owner))
      assert.is_nil(menu().root.closed)
      assert.same(MENU, shape(menu().root))
      assert.equals(0, settingsOpened())
      assert.is_true(list() == nil or not list():IsShown())
    end)

    -- As the list window's Options button (UI/ListWindow.lua openOptions): the settings wait for
    -- the end of a restriction; the list is the note flow's and opens.
    it("MB-click while Blizzard restricts addons: the list still opens (the note flow), the settings do not", function()
      boot({})
      fake.changeRestriction(env.Enum.AddOnRestrictionType.PvPMatch, true)
      fake.flush()
      fake.click(button(), "LeftButton")
      assert.is_true(list():IsShown())
      fake.click(button(), "RightButton")
      assert.equals(0, menus())
      assert.equals(0, settingsOpened())
      assert.same({}, ns.Guard.Errors())
    end)
  end)

  -- MB-menu (1.3.3, TASK-056): what each of the menu's items does. Each pick closes the menu.
  describe("MB-menu", function()
    local function pick(text)
      fake.click(button(), "RightButton")
      local picked = fake.clickMenu(item(text))
      assert.is_true(picked)
      assert.is_true(menu().root.closed)
    end

    it("MB-menu All your notes opens the list of notes, and leaves it open when it already is", function()
      boot({})
      pick("All your notes")
      assert.is_true(list():IsShown())
      pick("All your notes")
      assert.is_true(list():IsShown())
      assert.equals(0, settingsOpened())
    end)

    it("MB-menu Settings opens the settings on Player Codex's page", function()
      boot({})
      pick("Settings")
      assert.equals(1, settingsOpened())
      assert.equals(ns.SettingsPanel.CategoryID(), fake.settings.opened[1].ID)
    end)

    it("MB-menu Settings opens nothing once Blizzard restricts addons while the menu is open", function()
      boot({})
      fake.click(button(), "RightButton")
      fake.changeRestriction(env.Enum.AddOnRestrictionType.PvPMatch, true)
      fake.flush()
      fake.clickMenu(item("Settings"))
      assert.equals(0, settingsOpened())
      assert.same({}, ns.Guard.Errors())
    end)

    it("MB-menu Show the tour starts the tour at step 1", function()
      boot({})
      pick("Show the tour")
      assert.equals(1, ns.Tour.Step())
    end)

    it("MB-menu What's new shows the What's new card with the current version's news", function()
      boot({})
      pick("What's new")
      local c = env.PlayerCodexWhatsNew
      assert.is_true(c:IsShown())
      assert.equals("Share notes with your guild automatically", c.Items[1].Title:GetText()) -- 1.5.0's six
      assert.equals("[Rate] always opens the rating window", c.Items[6].Title:GetText())
      assert.is_false(c.Items[7] ~= nil and c.Items[7].Title:IsShown())
    end)

    it("MB-menu Report a bug… opens the Report a bug window, also in combat (never greyed)", function()
      boot({})
      pick("Report a bug…")
      assert.is_true(env.PlayerCodexReportWindow:IsShown())
      env.PlayerCodexReportWindow:Hide()
      fake.enterCombat()
      fake.flush()
      pick("Report a bug…")
      assert.is_true(env.PlayerCodexReportWindow:IsShown())
      assert.same({}, env.errors)
    end)

    -- PRD-NFR-REQ-006: Player Codex prints only for a slash command, so the menu prints no reason:
    -- what cannot run now is greyed, its tooltip says why (as the list window's Options button).
    local function greyed(text, reason)
      local e = item(text)
      assert.is_false(e:IsEnabled(), text)
      fake.hoverMenu(e)
      assert.equals(reason, fake.tooltip.lines[1][1], text)
      assert.is_false(fake.clickMenu(e), text)
    end

    it("MB-menu in combat Show the tour and What's new are greyed, their tooltip says why, a pick does nothing", function()
      boot({})
      fake.combat(true)
      fake.click(button(), "RightButton")
      greyed("Show the tour", "Paused during combat. Back when it ends.")
      greyed("What's new", "Paused during combat. Back when it ends.")
      assert.is_true(item("All your notes"):IsEnabled())
      assert.is_true(item("Settings"):IsEnabled())
      assert.is_nil(ns.Tour.Step())
      assert.is_true(env.PlayerCodexWhatsNew == nil or not env.PlayerCodexWhatsNew:IsShown())
      assert.same({}, fake.out)
    end)

    it("MB-menu in a battleground What's new is greyed and its tooltip says why; the tour is offered", function()
      boot({})
      fake.instanceType = "pvp"
      fake.click(button(), "RightButton")
      greyed("What's new", "Paused in battlegrounds and arenas. Back when you leave.")
      assert.is_true(item("Show the tour"):IsEnabled())
      assert.same({}, fake.out)
    end)

    it("MB-menu combat starting while the menu is open: Show the tour and What's new start nothing", function()
      boot({})
      fake.click(button(), "RightButton")
      fake.combat(true)
      fake.clickMenu(item("Show the tour"))
      assert.is_nil(ns.Tour.Step())
      fake.combat(false)
      fake.click(button(), "RightButton")
      fake.combat(true)
      fake.clickMenu(item("What's new"))
      assert.is_true(env.PlayerCodexWhatsNew == nil or not env.PlayerCodexWhatsNew:IsShown())
      assert.same({}, fake.out)
    end)

    it("MB-menu Hide the minimap button hides it and turns the setting off", function()
      boot({})
      pick("Hide the minimap button")
      assert.is_false(button():IsShown())
      assert.is_false(ns.Store.Setting("minimapButton"))
    end)
  end)

  describe("MB-tip", function()
    it("MB-tip hovering shows the title and what each click does", function()
      boot({})
      fake.enter(button())
      local t = fake.tooltip
      assert.is_true(t.shown)
      assert.is_true(rawequal(button(), t.owner))
      local lines = {}
      for i, l in ipairs(t.lines) do lines[i] = l[1] end
      assert.same({ "Player Codex", "Click: all notes", "Right-click: menu", "Drag: move" }, lines)
      fake.leave(button())
      assert.is_false(fake.tooltip.shown)
    end)
  end)

  describe("MB-drag", function()
    -- The cursor (screen units: UIParent's scale is 1 here) at angle a on a circle round the
    -- Minimap's centre.
    local function cursorAt(a, r)
      local mx, my = env.Minimap:GetCenter()
      local s = env.Minimap:GetEffectiveScale()
      fake.cursor = { (mx + math.cos(math.rad(a)) * r) * s, (my + math.sin(math.rad(a)) * r) * s }
    end
    local function dragTo(a, r)
      local b = button()
      b:GetScript("OnDragStart")(b, "LeftButton")
      cursorAt(a, r or 300)
      b:GetScript("OnUpdate")(b, 0.02)
      b:GetScript("OnDragStop")(b)
    end

    for _, a in ipairs({ 0, 90, 135, 270 }) do
      it("MB-drag to " .. a .. " degrees: stored, the button on the edge there, wherever the cursor's distance", function()
        boot({})
        dragTo(a, 300)
        assert.is_true(math.abs(ns.Store.Setting("minimapAngle") - a) < 0.01)
        at(a)
        dragTo(a, 3)
        at(a)
      end)
    end

    it("MB-drag stops following the cursor once the drag ends", function()
      boot({})
      dragTo(90)
      assert.is_nil(button():GetScript("OnUpdate"))
    end)

    it("MB-drag an unreadable cursor position moves nothing, no error", function()
      boot({})
      local b = button()
      b:GetScript("OnDragStart")(b, "LeftButton")
      fake.cursor = { secret.new("number"), secret.new("number") }
      b:GetScript("OnUpdate")(b, 0.02)
      b:GetScript("OnDragStop")(b)
      assert.equals(DEFAULT, ns.Store.Setting("minimapAngle"))
      at(DEFAULT)
      assert.same({}, ns.Guard.Errors())
    end)
  end)

  -- 1.1.1: button collectors (addons that gather the minimap's buttons into a bar of their own) take
  -- only named buttons, as LevelingAdvisor's LevelingAdvisorMinimapButton; once one has taken ours
  -- (another parent), a drag no longer pulls it back onto the Minimap's edge.
  describe("MB-collect", function()
    it("MB-collect the button is the global PlayerCodexMinimapButton, on the Minimap", function()
      boot({})
      assert.is_true(rawequal(button(), env.PlayerCodexMinimapButton))
      assert.equals("PlayerCodexMinimapButton", button():GetName())
      assert.is_true(rawequal(env.Minimap, button():GetParent()))
    end)

    it("MB-collect taken by a collector's bar: a drag moves nothing and stores no angle", function()
      boot({})
      local bar = env.CreateFrame("Frame", nil, env.UIParent)
      local b = button()
      b:SetParent(bar)
      b:ClearAllPoints()
      b:SetPoint("TOPLEFT", bar, "TOPLEFT", 4, -4)
      b:GetScript("OnDragStart")(b, "LeftButton")
      fake.cursor = { 0, 0 }
      b:GetScript("OnUpdate")(b, 0.02)
      b:GetScript("OnDragStop")(b)
      assert.equals(DEFAULT, ns.Store.Setting("minimapAngle"))
      assert.same({ "TOPLEFT", bar, "TOPLEFT", 4, -4 }, { b:GetPoint(1) })
      assert.same({}, ns.Guard.Errors())
    end)
  end)

  -- 1.1.1: Blizzard's Addon Compartment (the list of addons behind the small button at the minimap's top right, both clients)
  -- lists Player Codex too, whether or not the minimap button shows: its clicks do what the button's do.
  describe("MB-compartment", function()
    local function entries()
      local out = {}
      for _, d in ipairs(env.AddonCompartmentFrame.registeredAddons) do
        if d.text == "Player Codex" then out[#out + 1] = d end
      end
      return out
    end
    local function entry() return entries()[1] end

    it("MB-compartment after login Player Codex is listed once, with the codex logo", function()
      boot({})
      assert.equals(1, #entries())
      assert.equals(ns.Icons.LOGO, entry().icon)
    end)

    it("MB-compartment listed with the minimap button off too", function()
      boot({ minimapButton = false })
      assert.equals(1, #entries())
    end)

    it("MB-compartment a click opens the list of notes, and again closes it (1.3.3)", function()
      boot({})
      fake.compartment.pick(entry(), "LeftButton")
      assert.is_true(list():IsShown())
      assert.equals(0, settingsOpened())
      fake.compartment.pick(entry(), "LeftButton")
      assert.is_false(list():IsShown())
    end)

    -- The compartment's own menu closes every menu once the entry's func returns (Menu.lua:2339-2348,
    -- CloseMenus :2038-2042), so the Player Codex menu opens on the next frame, on the compartment.
    it("MB-compartment a right click opens the Player Codex menu once the compartment's menu has closed (1.3.3)", function()
      boot({})
      fake.compartment.pick(entry(), "RightButton")
      fake.flush()
      assert.equals(1, menus())
      assert.is_true(rawequal(env.AddonCompartmentFrame, menu().owner))
      assert.is_nil(menu().root.closed)
      assert.same(MENU, shape(menu().root))
      assert.equals(0, settingsOpened())
      assert.is_true(list() == nil or not list():IsShown())
    end)

    it("MB-compartment a restriction starting before the menu's frame: no menu opens", function()
      boot({})
      fake.compartment.pick(entry(), "RightButton")
      fake.changeRestriction(env.Enum.AddOnRestrictionType.PvPMatch, true)
      fake.flush()
      assert.equals(0, menus())
      assert.same({}, ns.Guard.Errors())
    end)

    it("MB-compartment with the button hidden, the menu offers Show the minimap button, which shows it", function()
      boot({ minimapButton = false })
      fake.compartment.pick(entry(), "RightButton")
      fake.flush()
      local want = {}
      for i, t in ipairs(MENU) do want[i] = t end
      want[#want] = "button:Show the minimap button"
      assert.same(want, shape(menu().root))
      fake.clickMenu(item("Show the minimap button"))
      assert.is_true(button():IsShown())
      assert.is_true(ns.Store.Setting("minimapButton"))
    end)

    -- A menu that passes no input (Blizzard_Menu/Menu.lua:885-893 passes it; an older or changed
    -- client may not) counts as a plain click: the list.
    it("MB-compartment a pick without the menu's input opens the list, as a click", function()
      boot({})
      entry().func(nil, nil, {})
      assert.is_true(list():IsShown())
      assert.equals(0, settingsOpened())
      assert.same({}, ns.Guard.Errors())
    end)

    it("MB-compartment while Blizzard restricts addons: the list opens, the settings do not", function()
      boot({})
      fake.changeRestriction(env.Enum.AddOnRestrictionType.PvPMatch, true)
      fake.flush()
      fake.compartment.pick(entry(), "LeftButton")
      assert.is_true(list():IsShown())
      fake.compartment.pick(entry(), "RightButton")
      fake.flush()
      assert.equals(0, menus())
      assert.equals(0, settingsOpened())
      assert.same({}, ns.Guard.Errors())
    end)

    it("MB-compartment hovering the entry shows what each click does, without the drag", function()
      boot({})
      fake.compartment.enter(entry())
      local t = fake.tooltip
      assert.is_true(t.shown)
      assert.is_true(rawequal(fake.compartment.row, t.owner))
      local lines = {}
      for i, l in ipairs(t.lines) do lines[i] = l[1] end
      assert.same({ "Player Codex", "Click: all notes", "Right-click: menu" }, lines)
      fake.compartment.leave(entry())
      assert.is_false(fake.tooltip.shown)
    end)

    it("MB-compartment without the compartment (another addon removed it): the button still, no error", function()
      boot({}, { without = { "AddonCompartmentFrame" } })
      assert.is_true(button():IsShown())
      assert.same({}, ns.Guard.Errors())
    end)

    it("MB-compartment without a Minimap: Player Codex listed all the same", function()
      boot({}, { without = { "Minimap" } })
      assert.is_nil(button())
      assert.equals(1, #entries())
    end)
  end)
end)
