-- ReportWindow (UI/ReportWindow.lua; 1.5.0, TASK-058; docs/superpowers/specs/2026-12-28-report-rate-guild-tab-design.md;
-- the owner, 2026-12-28: a button that reports a bug opens a window with the text to copy, saying to give it to the
-- developer). WoW's chat cannot be copied: the debug report sits selected in a box, Ctrl+C away.
local guard_ring = require("spec.helpers.guard_ring")
local ui = require("spec.helpers.ui")

local HINT = "Copy it with Ctrl+C (Cmd+C on a Mac) and post it on Player Codex's CurseForge page, with what you were doing."

for _, c in ipairs({ "forever", "retail" }) do
  describe("ReportWindow (" .. c .. ")", function()
    local ns, env, fake

    local function boot(db)
      ns, env, fake = ui.load({ client = c,
        db = db or { version = 2, client = c, notes = {}, settings = { introSeen = true, newsSeen = "9.9.9" } } })
    end
    local function win() return env.PlayerCodexReportWindow end
    local function box() return win().Field:GetEditBox() end
    local function report() return table.concat(ns.Guard.DebugReport(), "\n") end

    before_each(function() boot() end)

    it("BR-open: is built on the first Open, with the title, the heading, the hint and the report", function()
      assert.is_nil(win())
      assert.is_true(ns.ReportWindow.Open())
      assert.is_true(win():IsShown())
      assert.equals("Report a bug", win():GetTitleText():GetText())
      assert.equals("Give this to the developer", win().Heading:GetText())
      assert.equals(HINT, win().Hint:GetText())
      local muted = ns.Format.Colors.WarmMuted
      local r, g, b = win().Hint:GetTextColor()
      assert.same({ muted.r, muted.g, muted.b }, { r, g, b })
      assert.equals(report(), win().Field:GetText())
      assert.equals(report(), ns.ReportWindow.Text())
      assert.matches("^Player Codex debug\nVersion: " .. ns.News.Current():gsub("%.", "%%.") .. "\nClient: ", ns.ReportWindow.Text())
    end)

    it("BR-copy: the box has the focus and its whole text selected", function()
      ns.ReportWindow.Open()
      assert.is_true(box():HasFocus())
      assert.is_true(fake.highlighted(box()))
    end)

    it("BR-again: focusing the box again, or releasing the mouse over it, selects it all again", function()
      ns.ReportWindow.Open()
      box():HighlightText(0, 0)
      box():ClearFocus()
      fake.click(box())
      assert.is_true(box():HasFocus())
      assert.is_true(fake.highlighted(box()))
      box():HighlightText(0, 0)
      box():GetScript("OnMouseUp")(box(), "LeftButton")
      assert.is_true(fake.highlighted(box()))
    end)

    it("BR-typing: text typed into the box is put back, selected", function()
      ns.ReportWindow.Open()
      box():HighlightText(0, 0)
      fake.type(box(), "oops")
      assert.equals(report(), win().Field:GetText())
      assert.is_true(fake.highlighted(box()))
    end)

    it("BR-fresh: each Open reads the report anew: an error caught since shows", function()
      ns.ReportWindow.Open()
      assert.is_nil(ns.ReportWindow.Text():find("boom", 1, true))
      ns.Guard.Safe(function() error("boom") end)()
      guard_ring.acknowledge(ns.Guard.Errors()[1])
      ns.ReportWindow.Open()
      assert.is_truthy(ns.ReportWindow.Text():find("boom", 1, true))
      assert.equals(ns.ReportWindow.Text(), win().Field:GetText())
    end)

    it("BR-close: Close at the bottom right, the close button, Esc in the box and Esc close it", function()
      ns.ReportWindow.Open()
      local w = win()
      assert.equals("Close", w.CloseReport:GetText())
      local p, rel, rp, x, y = w.CloseReport:GetPoint(1)
      assert.same({ "BOTTOMRIGHT", w, "BOTTOMRIGHT", -12, 10 }, { p, rel, rp, x, y })
      assert.is_true(w.CloseReport:GetWidth() >= 84)
      fake.click(w.CloseReport)
      assert.is_false(w:IsShown())
      assert.is_false(ns.ReportWindow.IsShown())
      ns.ReportWindow.Open()
      fake.click(w.CloseButton)
      assert.is_false(w:IsShown())
      ns.ReportWindow.Open()
      assert.equals("editbox", fake.escape())
      assert.is_false(w:IsShown())
      ns.ReportWindow.Open()
      box():ClearFocus()
      assert.equals("window", fake.escape())
      assert.is_false(w:IsShown())
      assert.is_false(box():HasFocus())
    end)

    it("BR-hide: Hide closes it; IsShown is false before the first Open", function()
      assert.is_false(ns.ReportWindow.IsShown())
      ns.ReportWindow.Hide()
      ns.ReportWindow.Open()
      ns.ReportWindow.Hide()
      assert.is_false(win():IsShown())
    end)

    it("BR-move: opens at the centre first, then where it was dragged, after a reload too", function()
      ns.ReportWindow.Open()
      local p, rel, rp, x, y = win():GetPoint(1)
      assert.same({ "CENTER", env.UIParent, "CENTER", 0, 0 }, { p, rel, rp, x or 0, y or 0 })
      fake.drag(win(), 40, -30)
      local saved = env.PlayerCodexDB.settings.windows.ReportWindow
      assert.is_table(saved)
      boot(env.PlayerCodexDB)
      ns.ReportWindow.Open()
      local _, _, _, x2, y2 = win():GetPoint(1)
      assert.same({ saved.x, saved.y }, { x2, y2 })
    end)

    it("BR-combat: opens in combat and while Blizzard restricts addons", function()
      fake.enterCombat()
      fake.changeRestriction(env.Enum.AddOnRestrictionType.PvPMatch, true)
      fake.flush()
      assert.is_true(ns.ReportWindow.Open())
      assert.is_true(win():IsShown())
      assert.same({}, env.errors)
    end)
  end)
end
