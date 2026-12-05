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
--   Dialogs.ConfirmImport(addon, plan, onConfirm) -> shown  (TASK-040: IMP-004, IMP-026)
--       "Found %d notes in %s." (plan.found, the addon's name as given) / "%d will be imported."
--       (Lifted Green) / "%d you already have will be skipped." (Warm Muted, always), then one
--       Warm Muted line per further reason above 0: duplicates, unreadable entries, other
--       players, ignored players without a note   Import / Cancel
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

-- data is { confirm = fn }, a new table per popup.
local accept = Guard.Safe(function(_, data)
  if type(data) == "table" and type(data.confirm) == "function" then data.confirm() end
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
  StaticPopupDialogs.PLAYERCODEX_DISCARD_CHANGES = {
    text = "",
    button1 = L["Discard"],
    button2 = L["Keep editing"],
    OnAccept = accept,
    hideOnEscape = true,
    whileDead = true,
  }
  StaticPopupDialogs.PLAYERCODEX_IMPORT = {
    text = "",
    button1 = L["Import"],
    button2 = L["Cancel"],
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
  defined = true
end

local function shownName(name)
  if Guard.CanRead(name) and type(name) == "string" then return Format.Escape(name) end
  return L["unknown"]
end

local function show(which, text, onConfirm)
  define()
  return StaticPopup_Show(which, text, nil, { confirm = onConfirm }) ~= nil
end

function Dialogs.ConfirmDelete(name, onConfirm)
  return show("PLAYERCODEX_DELETE_NOTE", Locale.format("Delete your note on %s?", shownName(name)), onConfirm)
end

function Dialogs.ConfirmDiscard(name, onConfirm)
  return show("PLAYERCODEX_DISCARD_CHANGES",
    Locale.format("Discard your unsaved changes to %s?", shownName(name)), onConfirm)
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

function Dialogs.ConfirmImport(addon, plan, onConfirm)
  local muted = Format.Colors.WarmMuted
  local count = #plan.toImport
  return show("PLAYERCODEX_IMPORT", Locale.plural(plan.found, "Found %d notes in %s.", Locale.number(plan.found), addon)
    .. "\n" .. colored(Locale.plural(count, "%d will be imported."), Icons.TextColor("positive"))
    .. "\n" .. colored(existingLine(plan), muted.r, muted.g, muted.b) .. reasons(plan), onConfirm)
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
