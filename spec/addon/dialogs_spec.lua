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
  -- 1.3.1 (TASK-054): the preview is a window (UI/ImportPreview.lua); Dialogs keeps its summary text.
  local IMPORT_POPUPS = {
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

  it("DG12b defines the import report once, on its first use; no import popup since 1.3.1", function()
    assert.is_nil(fake.popupDialogs.PLAYERCODEX_IMPORT_RESULT)
    D.ImportNothing(plan(0))
    local result = fake.popupDialogs.PLAYERCODEX_IMPORT_RESULT
    assert.is_table(result)
    D.ImportDone(1, 0)
    assert.equals(result, fake.popupDialogs.PLAYERCODEX_IMPORT_RESULT)
    assert.is_nil(fake.popupDialogs.PLAYERCODEX_IMPORT)
    assert.is_nil(D.ConfirmImport)
  end)

  it("DG16 ImportSummary gives the preview's lines and shows no popup", function()
    local text = D.ImportSummary("Character Notes", plan(2))
    assert.equals("Found 3 notes in Character Notes.", text:match("^[^\n]+"))
    assert.truthy(text:find("2 will be imported.", 1, true))
    assert.truthy(text:find("1 you already have will be skipped.", 1, true))
    assert.same({}, fake.shownPopups())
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
  -- TASK-053 (1.3.0): the share's popups. Each: hideOnEscape, whileDead, the name escaped.
  describe("SH-dialogs", function()
    local function dialog(which) return fake.popupDialogs[which] end

    it("ShareWho asks for a name in an edit box; Share and Enter pass the trimmed name, an empty one nothing", function()
      local names = {}
      assert.is_true(D.ShareWho(37, function(name) names[#names + 1] = name end))
      local p = last()
      assert.equals("PLAYERCODEX_SHARE_WHO", p.which)
      assert.equals("Share 37 notes with which player?", p.text)
      local d = dialog("PLAYERCODEX_SHARE_WHO")
      assert.same({ "Share", "Cancel", true, true, true }, { d.button1, d.button2, d.hasEditBox, d.hideOnEscape, d.whileDead })
      fake.typePopup(p, "  Thrall-Kazzak ")
      fake.clickPopup(p, 1)
      assert.same({ "Thrall-Kazzak" }, names)
      D.ShareWho(1, function(name) names[#names + 1] = name end)
      assert.equals("Share 1 note with which player?", last().text)
      fake.typePopup(last(), "Jaina")
      fake.enterPopup(last())
      assert.same({ "Thrall-Kazzak", "Jaina" }, names)
      assert.is_nil(last())
      D.ShareWho(2, function(name) names[#names + 1] = name end)
      fake.typePopup(last(), "   ")
      fake.clickPopup(last(), 1)
      assert.same({ "Thrall-Kazzak", "Jaina" }, names)
    end)

    it("ShareOffer: View or Decline, Esc declines, each once", function()
      local got = {}
      D.ShareOffer("Mirelle|cffff0000", 37, function() got[#got + 1] = "view" end, function() got[#got + 1] = "decline" end)
      local p = last()
      assert.equals("PLAYERCODEX_SHARE_OFFER", p.which)
      assert.equals("Mirelle||cffff0000 shares 37 notes with you.", p.text)
      local d = dialog("PLAYERCODEX_SHARE_OFFER")
      assert.same({ "View", "Decline", true, true }, { d.button1, d.button2, d.hideOnEscape, d.whileDead })
      fake.clickPopup(p, 1)
      assert.same({ "view" }, got)
      D.ShareOffer("Mirelle", 1, function() got[#got + 1] = "view" end, function() got[#got + 1] = "decline" end)
      assert.equals("Mirelle shares 1 note with you.", last().text)
      fake.escapePopups()
      assert.same({ "view", "decline" }, got)
      D.ShareOffer("Mirelle", 2, function() got[#got + 1] = "view" end, function() got[#got + 1] = "decline" end)
      fake.clickPopup(last(), 2)
      assert.same({ "view", "decline", "decline" }, got)
    end)

    it("ShareReceiving: Cancel or Esc cancels; HideShareReceiving hides it without cancelling", function()
      local cancels = 0
      D.ShareReceiving("Mirelle", function() cancels = cancels + 1 end)
      local p = last()
      assert.equals("PLAYERCODEX_SHARE_RECEIVING", p.which)
      assert.equals("Receiving notes from Mirelle…", p.text)
      local d = dialog("PLAYERCODEX_SHARE_RECEIVING")
      assert.same({ "Cancel", true, true }, { d.button1, d.hideOnEscape, d.whileDead })
      assert.is_nil(d.button2)
      fake.clickPopup(p, 1)
      assert.equals(1, cancels)
      D.ShareReceiving("Mirelle", function() cancels = cancels + 1 end)
      fake.escapePopups()
      assert.equals(2, cancels)
      D.ShareReceiving("Mirelle", function() cancels = cancels + 1 end)
      D.HideShareReceiving()
      assert.is_nil(last())
      assert.equals(2, cancels)
    end)

    it("ShareStopped says so, with Okay", function()
      D.ShareStopped("Mirelle")
      assert.equals("PLAYERCODEX_IMPORT_RESULT", last().which)
      assert.equals("Mirelle stopped sharing.", last().text)
    end)

    it("ConfirmDeleteList names the count, the sender and the day; Delete deletes", function()
      local runs = 0
      D.ConfirmDeleteList("Mirelle", "9 Dec", 30, function() runs = runs + 1 end)
      local p = last()
      assert.equals("PLAYERCODEX_DELETE_NOTE", p.which)
      assert.equals("Delete the 30 notes you received from Mirelle on 9 Dec?", p.text)
      fake.clickPopup(p, 1)
      assert.equals(1, runs)
      D.ConfirmDeleteList("Mirelle", "9 Dec", 1, function() runs = runs + 1 end)
      assert.equals("Delete the 1 note you received from Mirelle on 9 Dec?", last().text)
    end)

    it("ImportSummary from a player reads Found %d notes from %s.", function()
      local plan = { found = 3, toImport = { {}, {} }, conflicts = { {} }, skippedExisting = 0, skippedDuplicates = 0,
        skippedInvalid = 0, skippedShared = 0, skippedIgnored = 0 }
      assert.equals("Found 3 notes from Mirelle.", D.ImportSummary("Mirelle", plan, true):match("^[^\n]+"))
      assert.equals("Found 3 notes in Character Notes.", D.ImportSummary("Character Notes", plan):match("^[^\n]+"))
    end)
  end)
  -- 1.4.0 (TASK-057): a note by typing a name.
  describe("a note by name", function()
    local calls
    local function handlers()
      calls = {}
      return { save = function() calls[#calls + 1] = "save" end, again = function() calls[#calls + 1] = "again" end,
        cancel = function() calls[#calls + 1] = "cancel" end }
    end

    it("DG-open asks before opening the note the name already has: Open it / Keep editing", function()
      local opened, kept = 0, 0
      assert.is_true(D.ConfirmOpenExisting("Thrall", function() opened = opened + 1 end, function() kept = kept + 1 end))
      local p = last()
      assert.equals("PLAYERCODEX_OPEN_EXISTING", p.which)
      assert.equals("You already have a note on Thrall. Open it? What you wrote here is discarded.", p.text)
      assert.same({ "Open it", "Keep editing" }, { p.button1, p.button2 })
      local dialog = fake.popupDialogs.PLAYERCODEX_OPEN_EXISTING
      assert.is_true(dialog.hideOnEscape and dialog.whileDead and true)
      fake.clickPopup(p, 1)
      assert.same({ 1, 0 }, { opened, kept })
      D.ConfirmOpenExisting("Thrall", function() opened = opened + 1 end, function() kept = kept + 1 end)
      fake.clickPopup(last(), 2)
      D.ConfirmOpenExisting("Thrall", function() opened = opened + 1 end, function() kept = kept + 1 end)
      fake.escapePopups()
      assert.same({ 1, 2 }, { opened, kept })
      -- replaced by a newer one: Keep editing never runs
      D.ConfirmOpenExisting("A", nil, function() kept = kept + 1 end)
      D.ConfirmOpenExisting("B", nil, function() kept = kept + 1 end)
      assert.same({ 1, 2 }, { opened, kept })
      D.ConfirmOpenExisting("a|cffff0000b", function() end)
      assert.equals("You already have a note on a||cffff0000b. Open it? What you wrote here is discarded.", last().text)
    end)

    it("DG-ask offers Save anyway, Check again and Cancel, in that order, each once", function()
      assert.is_true(D.AskUnchecked("notfound", "Thrall", handlers()))
      local p = last()
      assert.equals("PLAYERCODEX_SAVE_UNCHECKED", p.which)
      assert.equals("Thrall is not online right now, or the name is misspelled. Save the note anyway?", p.text)
      assert.same({ "Save anyway", "Check again", "Cancel" }, { p.button1, p.button2, p.button3 })
      local dialog = fake.popupDialogs.PLAYERCODEX_SAVE_UNCHECKED
      assert.is_true(dialog.hideOnEscape and dialog.whileDead and dialog.selectCallbackByIndex and true)
      assert.is_nil(dialog.OnAccept)
      assert.is_nil(dialog.OnCancel)
      fake.clickPopup(p, 2)
      assert.same({ "again" }, calls)
      assert.is_false(p.shown)
      D.AskUnchecked("timeout", "Thrall", handlers())
      assert.equals("Player Codex couldn't check Thrall right now. Save the note anyway?", last().text)
      fake.clickPopup(last(), 1)
      assert.same({ "save" }, calls)
      D.AskUnchecked("notfound", "Thrall", handlers())
      fake.clickPopup(last(), 3)
      assert.same({ "cancel" }, calls)
      D.AskUnchecked("notfound", "Thrall", handlers())
      assert.equals("dialog", fake.escape())
      assert.same({ "cancel" }, calls)
    end)

    it("DG-ask runs nothing when a newer one replaces it, and still shows while dead", function()
      local first = handlers()
      D.AskUnchecked("notfound", "A", first)
      local firstCalls = calls
      D.AskUnchecked("notfound", "B", handlers())
      assert.same({}, firstCalls)
      fake.dead = true
      assert.is_true(D.AskUnchecked("timeout", "a|r", handlers()))
      assert.equals("Player Codex couldn't check a||r right now. Save the note anyway?", last().text)
    end)

    it("DG-hide hides both popups without running anything", function()
      local kept = 0
      D.AskUnchecked("notfound", "Thrall", handlers())
      D.ConfirmOpenExisting("Thrall", function() end, function() kept = kept + 1 end)
      assert.equals(2, #fake.shownPopups())
      D.HideUnchecked()
      assert.same({}, fake.shownPopups())
      assert.same({}, calls)
      assert.equals(0, kept)
      D.HideUnchecked() -- none shown: nothing
    end)
  end)
end)
