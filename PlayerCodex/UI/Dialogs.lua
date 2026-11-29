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
--   Dialogs.ConfirmImport(found, count, skipped, onConfirm) -> shown
--       "Found %d notes in Character Notes." / "%d will be imported." (Lifted Green) /
--       "%d you already have will be skipped." (Warm Muted)   Import / Cancel
--   Dialogs.ImportNothing(found) -> shown
--       "Nothing new to import. All %d notes are already in your codex."   Okay
--   Dialogs.ImportDone(imported, skipped) -> shown
--       "Imported %d notes." / "Skipped %d: already in your codex, duplicates or
--       unreadable."   Okay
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

function Dialogs.ConfirmImport(found, count, skipped, onConfirm)
  local muted = Format.Colors.WarmMuted
  return show("PLAYERCODEX_IMPORT", Locale.plural(found, "Found %d notes in Character Notes.") .. "\n"
    .. colored(Locale.plural(count, "%d will be imported."), Icons.TextColor("positive")) .. "\n"
    .. colored(Locale.plural(skipped, "%d you already have will be skipped."), muted.r, muted.g, muted.b),
    onConfirm)
end

function Dialogs.ImportNothing(found)
  return show("PLAYERCODEX_IMPORT_RESULT",
    Locale.plural(found, "Nothing new to import. All %d notes are already in your codex."))
end

function Dialogs.ImportDone(imported, skipped)
  return show("PLAYERCODEX_IMPORT_RESULT", Locale.plural(imported, "Imported %d notes.") .. "\n"
    .. Locale.plural(skipped, "Skipped %d: already in your codex, duplicates or unreadable."))
end
