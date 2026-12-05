-- The confirmation popups (TASK-007; PRD-NOTE-REQ-012/013, DR-005; DESIGN.md Copy
-- Conventions, Blizzard Order). The StaticPopup fake follows Forever's StaticPopup.lua and
-- GameDialog.lua (spec/helpers/apis.lua).
local contained = require("spec.helpers.contained")
local secret = require("spec.helpers.secret")
local ui = require("spec.helpers.ui")

local KINDS = {
  { fn = "ConfirmDelete", which = "PLAYERCODEX_DELETE_NOTE", key = "Delete your note on %s?",
    text = "Delete your note on Thrall?", button1 = "Delete", button2 = "Cancel" },
  { fn = "ConfirmDiscard", which = "PLAYERCODEX_DISCARD_CHANGES", key = "Discard your unsaved changes to %s?",
    text = "Discard your unsaved changes to Thrall?", button1 = "Discard", button2 = "Keep editing" },
}

describe("Dialogs", function()
  local ns, env, fake, D

  before_each(function()
    ns, env, fake = ui.load()
    D = ns.Dialogs
  end)

  local function last()
    local shown = fake.shownPopups()
    return shown[#shown]
  end

  it("DG1 defines no popup at load", function()
    assert.is_table(D)
    assert.is_nil(next(fake.popupDialogs))
  end)

  for _, k in ipairs(KINDS) do
    describe(k.fn, function()
      it("DG2 shows the fixed text with the name, the confirm button first, and closes on Esc", function()
        assert.is_true(D[k.fn]("Thrall", function() end))
        local p = last()
        assert.equals(k.which, p.which)
        assert.equals(k.text, p.text)
        local dialog = fake.popupDialogs[k.which]
        assert.equals("", dialog.text)
        assert.same({ k.button1, k.button2 }, { dialog.button1, dialog.button2 })
        assert.is_true(dialog.hideOnEscape)
        assert.is_true(ns.Guard.IsWrapped(dialog.OnAccept))
        assert.is_nil(dialog.OnCancel)
      end)

      it("DG3 takes its text and buttons from the locale (L / Locale.format)", function()
        ns.Locale._use("deDE")
        ns.Locale.register("deDE", { [k.key] = "%1$s: OK?", [k.button1] = "Ja", [k.button2] = "Nein" })
        D[k.fn]("Thrall", function() end)
        assert.equals("Thrall: OK?", last().text)
        local dialog = fake.popupDialogs[k.which]
        assert.same({ "Ja", "Nein" }, { dialog.button1, dialog.button2 })
      end)

      it("DG4 runs the confirm callback once, on the confirm button, and then closes", function()
        local runs = 0
        D[k.fn]("Thrall", function() runs = runs + 1 end)
        local p = last()
        fake.clickPopup(p, 1)
        fake.clickPopup(p, 1)
        assert.equals(1, runs)
        assert.is_false(p.shown)
      end)

      it("DG5 runs nothing on the second button or on Esc", function()
        local runs = 0
        local function confirm() runs = runs + 1 end
        D[k.fn]("Thrall", confirm)
        fake.clickPopup(last(), 2)
        D[k.fn]("Thrall", confirm)
        assert.is_true(fake.escapePopups())
        assert.equals(0, runs)
        assert.same({}, fake.shownPopups())
      end)

      it("DG6 shows while the player is dead or a ghost (whileDead)", function()
        fake.dead = true
        assert.is_true(D[k.fn]("Thrall", function() end))
        assert.is_true(fake.popupDialogs[k.which].whileDead)
      end)

      it("DG7 shows the name's pipes literally", function()
        D[k.fn]("Th|cffff0000rall", function() end)
        assert.equals((k.text:gsub("Thrall", "Th||cffff0000rall")), last().text)
      end)

      it("DG8 shows an unreadable or non-text name as unknown, vetting it first", function()
        local s = secret.new("string")
        D[k.fn](s, function() end)
        assert.is_true(fake.secretCalls.vetted(s))
        assert.equals((k.text:gsub("Thrall", "unknown")), last().text)
        D[k.fn](42, function() end)
        assert.equals((k.text:gsub("Thrall", "unknown")), last().text)
      end)

      it("DG9 runs only the newer callback when a newer popup of the kind replaces the older", function()
        local ran = {}
        D[k.fn]("A", function() ran[#ran + 1] = "A" end)
        local older = last()
        D[k.fn]("B", function() ran[#ran + 1] = "B" end)
        assert.is_false(older.shown)
        fake.clickPopup(older, 1)
        fake.clickPopup(last(), 1)
        assert.same({ "B" }, ran)
      end)

      it("DG10 reports false when the client shows no popup", function()
        ui.spy(env, "StaticPopup_Show", function() return nil end)
        assert.is_false(D[k.fn]("Thrall", function() end))
      end)

      it("DG11 contains a failing confirm callback (DR-005)", function()
        local probes = { bad = function() end }
        D[k.fn]("Thrall", function() probes.bad() end)
        local p = last()
        contained.assert_contained(function() fake.clickPopup(p, 1) end,
          { ns = ns, env = env, fail = { { probes, "bad" } } })
        assert.is_false(p.shown)
      end)
    end)
  end

  -- The import popups (TASK-015): the preview asks, the two reports tell. `shown` is true when
  -- the client shows the popup, false when it refuses.
  -- TASK-040: a plan of three found, two to import, one the codex has.
  local function plan(n)
    local p = { found = 3, toImport = {}, skippedExisting = 3 - n, skippedDuplicates = 0, skippedInvalid = 0,
      skippedShared = 0, skippedIgnored = 0 }
    for i = 1, n do p.toImport[i] = { key = "k" .. i } end
    return p
  end
  local IMPORT_POPUPS = {
    { "ConfirmImport", function() return D.ConfirmImport("Character Notes", plan(2), function() end) end },
    { "ImportNothing", function() return D.ImportNothing(plan(0)) end },
    { "ImportDone", function() return D.ImportDone(2, 1) end },
  }
  for _, popup in ipairs(IMPORT_POPUPS) do
    it("DG15 " .. popup[1] .. " reports true when the popup shows and false when the client shows none", function()
      assert.is_true(popup[2]())
      assert.equals(1, #fake.shownPopups())
      ui.spy(env, "StaticPopup_Show", function() return nil end)
      assert.is_false(popup[2]())
    end)
  end

  it("DG12b defines the import popups once, on their first use", function()
    assert.is_nil(fake.popupDialogs.PLAYERCODEX_IMPORT)
    assert.is_nil(fake.popupDialogs.PLAYERCODEX_IMPORT_RESULT)
    D.ImportNothing(plan(0))
    local confirm, result = fake.popupDialogs.PLAYERCODEX_IMPORT, fake.popupDialogs.PLAYERCODEX_IMPORT_RESULT
    assert.is_table(confirm)
    assert.is_table(result)
    D.ConfirmImport("Character Notes", plan(1), function() end)
    D.ImportDone(1, 0)
    assert.equals(confirm, fake.popupDialogs.PLAYERCODEX_IMPORT)
    assert.equals(result, fake.popupDialogs.PLAYERCODEX_IMPORT_RESULT)
  end)

  it("DG12 defines both popups once, on first use", function()
    D.ConfirmDelete("A", function() end)
    local delete, discard = fake.popupDialogs.PLAYERCODEX_DELETE_NOTE, fake.popupDialogs.PLAYERCODEX_DISCARD_CHANGES
    assert.is_table(delete)
    assert.is_table(discard)
    D.ConfirmDiscard("A", function() end)
    assert.equals(delete, fake.popupDialogs.PLAYERCODEX_DELETE_NOTE)
    assert.equals(discard, fake.popupDialogs.PLAYERCODEX_DISCARD_CHANGES)
  end)

  it("DG14 keeps each popup's own callback while a Delete and a Discard popup show together", function()
    local ran = {}
    D.ConfirmDelete("A", function() ran[#ran + 1] = "delete" end)
    local delete = last()
    D.ConfirmDiscard("B", function() ran[#ran + 1] = "discard" end)
    assert.equals(2, #fake.shownPopups())
    fake.clickPopup(delete, 1)
    assert.same({ "delete" }, ran)
    fake.clickPopup(last(), 1)
    assert.same({ "delete", "discard" }, ran)
  end)

  it("DG13 ignores a confirm with no callback in its data", function()
    D.ConfirmDelete("A", nil)
    fake.clickPopup(last(), 1)
    local accept = fake.popupDialogs.PLAYERCODEX_DELETE_NOTE.OnAccept
    accept(nil, nil)
    accept(nil, "data")
    accept(nil, { confirm = "x" })
    assert.same({}, ns.Guard.Errors())
    assert.same({}, env.errors)
  end)
end)
