local _, ns = ...

-- Tooltip (TIP-001..005, SAFE-009; architecture 4.9): the note on the stock unit tooltip.
-- At PLAYER_LOGIN (Init.Register) one Guard.Safe post-call is added for unit tooltips:
-- TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Unit, ...). The client calls
-- it with (tooltip, tooltipData) after Blizzard's lines and before Show
-- (TooltipDataHandler.lua:292-300) and ignores what it returns (:62-72, :141-151). For a
-- noted player, with tooltip notes on, it appends the note block and changes nothing else:
-- NoteTooltip.AddNoteBlock(tooltip, note, 4, 34): a gap, the marker (Marker.TooltipLabel,
-- MARK-018) in its lifted hue | "Player Codex" in Source Ink, then the comment cut to 4 lines
-- of 34 characters with "…" and escaped, left out when blank. The block works its lines out
-- first and adds them together, so a failure adds none.
-- Anything else leaves the tooltip as it is: chat locked (checked first, before any
-- argument is read: SAFE-009), tooltip notes off, a tooltip without GetUnit
-- (ShoppingTooltipTemplate), an unreadable unit, player flag or name (TIP-003), not a
-- player, no key, no note (TIP-004). Every module is called through its table at call
-- time (no local copies of its functions); NoteTooltip is read at call time, as UI/ loads
-- after Integrations/.
local Guard, Store, Names = ns.Guard, ns.Store, ns.Names

local COMMENT_LINES = 4 -- TIP-002: about four lines
-- Characters a line: GameTooltipText (12) in a unit tooltip about 230 wide (DESIGN.md);
-- an estimate (Format.Truncate), checked in game.
local COMMENT_WIDTH = 34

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
  -- the player's own note, else the guild's rating alone (1.5.0, TASK-058), then the guild's notes
  local note = ns.Rating.Note(key)
  if note == nil then return end
  local NoteTooltip = ns.NoteTooltip
  NoteTooltip.AddNoteBlock(tooltip, note.guildOnly and { status = note.status } or note, COMMENT_LINES, COMMENT_WIDTH)
  NoteTooltip.AddGuildBlock(tooltip, ns.Rating.Guild(key))
end

local postCall = Guard.Safe(onUnitTooltip)

ns.Init.Register("Tooltip", function()
  TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Unit, postCall)
end)
