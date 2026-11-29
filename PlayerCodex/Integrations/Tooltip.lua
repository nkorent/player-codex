local _, ns = ...

-- Tooltip (TIP-001..005, SAFE-009; architecture 4.9): the note on the stock unit tooltip.
-- At PLAYER_LOGIN (Init.Register) one Guard.Safe post-call is added for unit tooltips:
-- TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Unit, ...). The client calls
-- it with (tooltip, tooltipData) after Blizzard's lines and before Show
-- (TooltipDataHandler.lua:292-300) and ignores what it returns (:62-72, :141-151). For a
-- noted player, with tooltip notes on, it appends up to three lines and changes nothing else:
--   " "                           a gap (NoteTooltip.AddGap)
--   icon + status | Player Codex  a double line: the status icon at 13 and the status label
--                                 (NoteTooltip.StatusLabel) in its lifted hue
--                                 (Icons.TextColor); "Player Codex" in Source Ink
--                                 (Format.Colors.SourceInk)
--   the comment                   white, wrapped, cut to 4 lines of 34 characters with "…"
--                                 and escaped (NoteTooltip.Comment); left out when blank
-- The lines are worked out first and added together, so a failure adds none.
-- Anything else leaves the tooltip as it is: chat locked (checked first, before any
-- argument is read: SAFE-009), tooltip notes off, a tooltip without GetUnit
-- (ShoppingTooltipTemplate), an unreadable unit, player flag or name (TIP-003), not a
-- player, no key, no note (TIP-004). Every module is called through its table at call
-- time (no local copies of its functions); NoteTooltip is read at call time, as UI/ loads
-- after Integrations/.
local Guard, Store, Names, Format, Icons = ns.Guard, ns.Store, ns.Names, ns.Format, ns.Icons
local L = ns.L

local COMMENT_LINES = 4 -- TIP-002: about four lines
-- Characters a line: GameTooltipText (12) in a unit tooltip about 230 wide (DESIGN.md);
-- an estimate (Format.Truncate), checked in game.
local COMMENT_WIDTH = 34

local function addNote(tooltip, note)
  local NoteTooltip = ns.NoteTooltip
  local status = note.status
  local left = Icons.Texture(status, Icons.SIZES.tooltip) .. " " .. NoteTooltip.StatusLabel(status)
  local r, g, b = Icons.TextColor(status)
  local ink = Format.Colors.SourceInk
  local comment = NoteTooltip.Comment(note.comment, COMMENT_LINES, COMMENT_WIDTH)
  NoteTooltip.AddGap(tooltip)
  tooltip:AddDoubleLine(left, L["Player Codex"], r, g, b, ink.r, ink.g, ink.b)
  if comment then tooltip:AddLine(comment, 1, 1, 1, true) end
end

local function onUnitTooltip(tooltip)
  if Guard.IsChatLocked() then return end
  if not Store.Setting("tooltipNotes") then return end
  if type(tooltip.GetUnit) ~= "function" then return end
  local _, unit = tooltip:GetUnit()
  if not Guard.CanRead(unit) then return end
  local isPlayer = UnitIsPlayer(unit)
  if not Guard.CanRead(isPlayer) or isPlayer ~= true then return end
  local name, second = UnitName(unit)
  if not Guard.CanRead(name) or not Guard.CanRead(second) then return end
  local key = Names.FromParts(name, second)
  local note = Store.Get(key)
  if note then addNote(tooltip, note) end
end

local postCall = Guard.Safe(onUnitTooltip)

ns.Init.Register("Tooltip", function()
  TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Unit, postCall)
end)
