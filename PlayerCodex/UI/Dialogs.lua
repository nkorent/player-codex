local _, ns = ...

-- Dialogs (DR-005; DESIGN.md Copy Conventions, Blizzard Order): the popups.
-- The StaticPopupDialogs entries are owned here and reused by TASK-013 (row delete) and
-- TASK-015 (import). They are written on first use, never at file load.
--   Dialogs.ConfirmDelete(name, onConfirm) -> shown
--       "Delete your note on %s?"              Delete / Cancel
--   Dialogs.ConfirmDiscard(name, onConfirm) -> shown
--       "Discard your unsaved changes to %s?"  Discard / Keep editing
--     name       the player's name as the window shows it (escaped here, so it shows
--                literally); "unknown" when it is not readable text
--     onConfirm  runs once when the player presses the confirm button (button1). Nothing
--                runs on Cancel / Keep editing, on Esc, or when the client refuses the
--                popup or replaces it with a newer one of the same kind
--     shown      true when the client shows the popup (StaticPopup_Show gave a dialog)
--   1.4.0 (TASK-057), a note by typing a name:
--   Dialogs.ConfirmOpenExisting(name, onConfirm, onKeep) -> shown
--       "You already have a note on %s. Open it? What you wrote here is discarded."  Open it / Keep
--       editing; onKeep runs on Keep editing and Esc only (not for a popup replaced or refused)
--   Dialogs.AskUnchecked(kind, name, handlers) -> shown  a name /who did not confirm; kind "notfound":
--       "%s is not online right now, or the name is misspelled. Save the note anyway?", else ("timeout")
--       "Player Codex couldn't check %s right now. Save the note anyway?"   Save anyway / Check again /
--       Cancel, laid out left to right in that order (GameDialog.lua:554-562), each calling
--       handlers.save, .again or .cancel by its index (selectCallbackByIndex: StaticPopup.lua:705-725);
--       Esc runs .cancel (OnEscape, :793-799). No OnAccept or OnCancel: a popup replaced by a newer one
--       runs nothing. Check again is the player's click, so it may send a /who (WhoCheck)
--   Dialogs.HideUnchecked()  hides both, running nothing (the note window closed or moved on)
--   Dialogs.ImportSummary(label, plan, fromPlayer) -> text  (TASK-040: IMP-004, IMP-026; the import
--       preview's summary since 1.3.1, TASK-054: ImportPreview shows it over the notes)
--       "Found %d notes in %s." (plan.found, the addon's name as given; fromPlayer: "Found %d notes
--       from %s.", the sender's name escaped) / "%d will be imported." (Lifted Green) / "%d you
--       already have will be skipped." (Warm Muted, always) / "%d you rate better: you choose."
--       (Lifted Amber, only above 0; 1.3.0's conflicts), then one Warm Muted line per further
--       reason above 0: duplicates, unreadable entries, other players, ignored players without a note
--   Dialogs.ImportNothing(plan) -> shown
--       every skipped note one the codex has: "Nothing new to import. All %d notes are already
--       in your codex."; else "Nothing new to import." and a Warm Muted line per reason above 0
--       (the codex's notes included)   Okay
--   Dialogs.ImportDone(imported, skipped) -> shown
--       "Imported %d notes." / "Skipped %d."   Okay
--     each line a plural key (Locale.plural), its meaning readable without colour
-- Every confirmation: the confirm action is button1 and Cancel / Keep editing is button2;
-- the import report has only Okay (button1). Every popup: hideOnEscape; whileDead
-- (without it the client refuses a popup while the player is dead or a ghost:
-- GameDialog.lua:907-912). Its text is "" so the client shows text_arg1 as it is
-- (GameDialog.lua:120-125): the message is formatted here, through Locale.format or
-- Locale.plural, so a translation may reorder it. OnAccept runs under Guard.Safe and
-- returns nothing (a true result keeps the popup open: StaticPopup.lua:729-731).
local Dialogs = {}
ns.Dialogs = Dialogs

local Guard, Format, Icons, L, Locale = ns.Guard, ns.Format, ns.Icons, ns.L, ns.Locale
local floor = math.floor

-- data is { confirm = fn[, cancel = fn] }, a new table per popup.
local accept = Guard.Safe(function(_, data)
  if type(data) == "table" and type(data.confirm) == "function" then data.confirm() end
end)
local cancel = Guard.Safe(function(_, data)
  if type(data) == "table" and type(data.cancel) == "function" then data.cancel() end
end)

-- 1.3.0 (TASK-053): the name typed in ShareWho's box, trimmed; nothing for an empty one.
local function typed(dialog, data)
  local box = dialog and dialog.GetEditBox and dialog:GetEditBox()
  local text = box and box:GetText()
  if not Guard.CanRead(text) or type(text) ~= "string" then return end
  text = text:match("^%s*(.-)%s*$")
  if text ~= "" and type(data) == "table" and type(data.confirm) == "function" then data.confirm(text) end
end
local whoAccept = Guard.Safe(function(dialog, data) typed(dialog, data) end)
local whoEnter = Guard.Safe(function(box, data)
  local dialog = box:GetParent()
  typed(dialog, data)
  dialog:Hide()
end)
local whoEscape = Guard.Safe(function(box) box:GetParent():Hide() end)

-- 1.4.0 (TASK-057): data is { save, again, cancel } (AskUnchecked) or { confirm, keep } (ConfirmOpenExisting).
local function call(data, name)
  if type(data) == "table" and type(data[name]) == "function" then data[name]() end
end
local uncheckedSave = Guard.Safe(function(_, data) call(data, "save") end)
local uncheckedAgain = Guard.Safe(function(_, data) call(data, "again") end)
local uncheckedCancel = Guard.Safe(function(_, data) call(data, "cancel") end)
-- Keep editing (button 2) or Esc, "clicked"; not a popup replaced ("override") or refused (no dialog)
local keepEditing = Guard.Safe(function(dialog, data, reason)
  if dialog ~= nil and reason == "clicked" then call(data, "keep") end
end)

local defined = false

local function define()
  if defined then return end
  StaticPopupDialogs.PLAYERCODEX_DELETE_NOTE = {
    text = "",
    button1 = L["Delete"],
    button2 = L["Cancel"],
    OnAccept = accept,
    hideOnEscape = true,
    whileDead = true,
  }
  -- 1.5.0 (TASK-058): Share with guild for the notes shown, and its undoing
  StaticPopupDialogs.PLAYERCODEX_GUILD_SHARE = {
    text = "",
    button1 = L["Share"],
    button2 = L["Cancel"],
    OnAccept = accept,
    hideOnEscape = true,
    whileDead = true,
  }
  StaticPopupDialogs.PLAYERCODEX_IGNORE_MEMBER = {
    text = "",
    button1 = L["Ignore"],
    button2 = L["Cancel"],
    OnAccept = accept,
    hideOnEscape = true,
    whileDead = true,
  }
  StaticPopupDialogs.PLAYERCODEX_GUILD_UNSHARE = {
    text = "",
    button1 = L["Stop sharing"],
    button2 = L["Cancel"],
    OnAccept = accept,
    hideOnEscape = true,
    whileDead = true,
  }
  StaticPopupDialogs.PLAYERCODEX_DISCARD_CHANGES = {
    text = "",
    button1 = L["Discard"],
    button2 = L["Keep editing"],
    OnAccept = accept,
    hideOnEscape = true,
    whileDead = true,
  }
  -- One button: a report, nothing to confirm.
  StaticPopupDialogs.PLAYERCODEX_IMPORT_RESULT = {
    text = "",
    button1 = L["Okay"],
    hideOnEscape = true,
    whileDead = true,
  }
  -- 1.3.0 (TASK-053): sharing. The name box: Share or Enter shares, Cancel or Esc closes.
  StaticPopupDialogs.PLAYERCODEX_SHARE_WHO = {
    text = "",
    button1 = L["Share"],
    button2 = L["Cancel"],
    hasEditBox = true,
    maxLetters = 64,
    OnAccept = whoAccept,
    EditBoxOnEnterPressed = whoEnter,
    EditBoxOnEscapePressed = whoEscape,
    hideOnEscape = true,
    whileDead = true,
  }
  -- An offer: View, or Decline (Esc declines; so does a popup the client refuses or replaces).
  StaticPopupDialogs.PLAYERCODEX_SHARE_OFFER = {
    text = "",
    button1 = L["View"],
    button2 = L["Decline"],
    OnAccept = accept,
    OnCancel = cancel,
    hideOnEscape = true,
    whileDead = true,
  }
  -- 1.4.0 (TASK-057): the name typed for a new note already has one.
  StaticPopupDialogs.PLAYERCODEX_OPEN_EXISTING = {
    text = "",
    button1 = L["Open it"],
    button2 = L["Keep editing"],
    OnAccept = accept,
    OnCancel = keepEditing,
    hideOnEscape = true,
    whileDead = true,
  }
  -- 1.4.0 (TASK-057): /who did not confirm the name. Three buttons called by index; Esc is Cancel.
  StaticPopupDialogs.PLAYERCODEX_SAVE_UNCHECKED = {
    text = "",
    button1 = L["Save anyway"],
    button2 = L["Check again"],
    button3 = L["Cancel"],
    selectCallbackByIndex = true,
    OnButton1 = uncheckedSave,
    OnButton2 = uncheckedAgain,
    OnButton3 = uncheckedCancel,
    OnEscape = uncheckedCancel,
    hideOnEscape = true,
    whileDead = true,
  }
  -- The notes coming in: Cancel (or Esc) stops them; Share hides it when they are in.
  StaticPopupDialogs.PLAYERCODEX_SHARE_RECEIVING = {
    text = "",
    button1 = L["Cancel"],
    OnAccept = accept,
    OnCancel = cancel,
    hideOnEscape = true,
    whileDead = true,
  }
  defined = true
end

local function shownName(name)
  if Guard.CanRead(name) and type(name) == "string" then return Format.Escape(name) end
  return L["unknown"]
end

local function show(which, text, onConfirm, onCancel)
  define()
  return StaticPopup_Show(which, text, nil, { confirm = onConfirm, cancel = onCancel }) ~= nil
end

function Dialogs.ConfirmDelete(name, onConfirm)
  return show("PLAYERCODEX_DELETE_NOTE", Locale.format("Delete your note on %s?", shownName(name)), onConfirm)
end

-- 1.5.0 (TASK-058): on true asks to share the count notes shown with the guild, false to stop sharing them.
function Dialogs.ConfirmGuildShare(count, on, onConfirm)
  if on then
    return show("PLAYERCODEX_GUILD_SHARE", Locale.plural(count, "Share the %d notes shown with your guild?",
      Locale.number(count)), onConfirm)
  end
  return show("PLAYERCODEX_GUILD_UNSHARE", Locale.plural(count, "Stop sharing the %d notes shown with your guild?",
    Locale.number(count)), onConfirm)
end

-- 1.5.0 (TASK-058): ignore everything a guildmate writes or brings (undone in Settings).
function Dialogs.ConfirmIgnoreMember(name, onConfirm)
  return show("PLAYERCODEX_IGNORE_MEMBER",
    Locale.format("Ignore everything %s writes or brings? You can undo this in Settings.", shownName(name)), onConfirm)
end

function Dialogs.ConfirmDiscard(name, onConfirm)
  return show("PLAYERCODEX_DISCARD_CHANGES",
    Locale.format("Discard your unsaved changes to %s?", shownName(name)), onConfirm)
end

function Dialogs.ConfirmOpenExisting(name, onConfirm, onKeep)
  define()
  local text = Locale.format("You already have a note on %s. Open it? What you wrote here is discarded.", shownName(name))
  return StaticPopup_Show("PLAYERCODEX_OPEN_EXISTING", text, nil, { confirm = onConfirm, keep = onKeep }) ~= nil
end

function Dialogs.AskUnchecked(kind, name, handlers)
  define()
  local text = kind == "notfound"
      and Locale.format("%s is not online right now, or the name is misspelled. Save the note anyway?", shownName(name))
    or Locale.format("Player Codex couldn't check %s right now. Save the note anyway?", shownName(name))
  handlers = type(handlers) == "table" and handlers or {}
  local data = { save = handlers.save, again = handlers.again, cancel = handlers.cancel }
  return StaticPopup_Show("PLAYERCODEX_SAVE_UNCHECKED", text, nil, data) ~= nil
end

function Dialogs.HideUnchecked()
  if not defined then return end
  StaticPopup_Hide("PLAYERCODEX_SAVE_UNCHECKED")
  StaticPopup_Hide("PLAYERCODEX_OPEN_EXISTING")
end

-- text in r, g, b (each 0 to 1) as a colour code.
local function colored(text, r, g, b)
  return ("|cff%02x%02x%02x%s|r"):format(floor(r * 255 + 0.5), floor(g * 255 + 0.5), floor(b * 255 + 0.5), text)
end

-- One Warm Muted line for a skip reason, only when its count is above 0 (IMP-026).
local function skipLine(n, text)
  if type(n) ~= "number" or n <= 0 then return "" end
  local muted = Format.Colors.WarmMuted
  return "\n" .. colored(text, muted.r, muted.g, muted.b)
end

-- The Warm Muted lines of the reasons after the codex's own notes, each only above 0.
local function reasons(plan)
  return skipLine(plan.skippedDuplicates, Locale.plural(plan.skippedDuplicates, "%d duplicates will be skipped."))
    .. skipLine(plan.skippedInvalid, Locale.plural(plan.skippedInvalid, "%d unreadable entries will be skipped."))
    .. skipLine(plan.skippedShared, Locale.plural(plan.skippedShared, "%d from other players will be skipped."))
    .. skipLine(plan.skippedIgnored, Locale.plural(plan.skippedIgnored, "%d ignored players without a note will be skipped."))
end

local function existingLine(plan)
  return Locale.plural(plan.skippedExisting, "%d you already have will be skipped.")
end

-- 1.3.0 (TASK-053): the players the source rates worse than the codex does, in Lifted Amber.
local function conflictLine(plan)
  local n = type(plan.conflicts) == "table" and #plan.conflicts or 0
  if n == 0 then return "" end
  return "\n" .. colored(Locale.plural(n, "%d you rate better: you choose."), Icons.TextColor("neutral"))
end

function Dialogs.ImportSummary(label, plan, fromPlayer)
  local muted = Format.Colors.WarmMuted
  local count = #plan.toImport
  local first = fromPlayer and Locale.plural(plan.found, "Found %d notes from %s.", Locale.number(plan.found), shownName(label))
    or Locale.plural(plan.found, "Found %d notes in %s.", Locale.number(plan.found), label)
  return first
    .. "\n" .. colored(Locale.plural(count, "%d will be imported."), Icons.TextColor("positive"))
    .. "\n" .. colored(existingLine(plan), muted.r, muted.g, muted.b) .. conflictLine(plan) .. reasons(plan)
end

function Dialogs.ImportNothing(plan)
  if plan.skippedExisting == plan.found then
    return show("PLAYERCODEX_IMPORT_RESULT",
      Locale.plural(plan.found, "Nothing new to import. All %d notes are already in your codex."))
  end
  return show("PLAYERCODEX_IMPORT_RESULT", L["Nothing new to import."]
    .. skipLine(plan.skippedExisting, existingLine(plan)) .. reasons(plan))
end

function Dialogs.ImportDone(imported, skipped)
  return show("PLAYERCODEX_IMPORT_RESULT", Locale.plural(imported, "Imported %d notes.") .. "\n"
    .. Locale.plural(skipped, "Skipped %d."))
end

-- 1.3.0 (TASK-053): sharing.
function Dialogs.ShareWho(count, onName)
  return show("PLAYERCODEX_SHARE_WHO", Locale.plural(count, "Share %d notes with which player?", Locale.number(count)), onName)
end

function Dialogs.ShareOffer(sender, count, onView, onDecline)
  return show("PLAYERCODEX_SHARE_OFFER",
    Locale.plural(count, "%s shares %d notes with you.", shownName(sender), Locale.number(count)), onView, onDecline)
end

function Dialogs.ShareReceiving(sender, onCancel)
  return show("PLAYERCODEX_SHARE_RECEIVING", Locale.format("Receiving notes from %s…", shownName(sender)), onCancel, onCancel)
end

function Dialogs.HideShareReceiving()
  StaticPopup_Hide("PLAYERCODEX_SHARE_RECEIVING")
end

function Dialogs.ShareStopped(sender)
  return show("PLAYERCODEX_IMPORT_RESULT", Locale.format("%s stopped sharing.", shownName(sender)))
end

function Dialogs.ConfirmDeleteList(from, day, count, onConfirm)
  return show("PLAYERCODEX_DELETE_NOTE", Locale.plural(count, "Delete the %d notes you received from %s on %s?",
    Locale.number(count), shownName(from), type(day) == "string" and day or ""), onConfirm)
end
