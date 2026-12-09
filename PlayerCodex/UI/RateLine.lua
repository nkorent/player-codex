local _, ns = ...

-- RateLine (TASK-051, 1.2.0; docs/superpowers/specs/2026-12-08-rate-after-group-design.md): the
-- chat line for each player Group announces, and the click on its link. PRD-NFR-REQ-006 is amended
-- for it (the owner, 2026-12-08): the one line printed without a slash command, off with the
-- setting askAfterGroup (Group announces nothing then).
--   RateLine.Text(entry) -> text  "Player Codex: <name> left your party. Do you want to rate them?
--     [Rate]": the name (entry.name, else entry.key) in its class colour (Format.ClassColor:
--     white when unknown), escaped; [Rate] an addon link in Link Blue (DESIGN.md),
--     |Haddon:PlayerCodex:rate:<key>|h[Rate]|h
--   RateLine.KeyOf(link) -> key | nil  the key of our rate link's data
--     ("addon:PlayerCodex:rate:<key>"); nil for anything else
-- Init.Register("RateLine"): at PLAYER_LOGIN Group.Announce(printLine), printing each line to
-- DEFAULT_CHAT_FRAME in ChatTypeInfo.SYSTEM's colour, as Blizzard prints a system line
-- (LFGFrame.lua:262-263), and EventRegistry:RegisterCallback("SetItemRef", onLink, RateLine): a
-- click on an addon: link reaches it (ItemRefHandlersShared.lua:279-282, both clients); ours opens
-- ns.RateCard.Open(key) (looked up at click time), whatever the restriction state (a click, as
-- Codex Note). Every handler is a Guard.Safe wrapper.
local RateLine = {}
ns.RateLine = RateLine

local Guard, Format, Group = ns.Guard, ns.Format, ns.Group
local L, Locale = ns.L, ns.Locale

local PREFIX = "addon:PlayerCodex:rate:"
local LINK_BLUE = "ff66bbff" -- DESIGN.md Link Blue

local function hex(r, g, b)
  local function byte(x) return math.floor(x * 255 + 0.5) end
  return ("ff%02x%02x%02x"):format(byte(r), byte(g), byte(b))
end

function RateLine.Text(entry)
  local name = type(entry.name) == "string" and entry.name or entry.key
  local who = "|c" .. hex(Format.ClassColor(entry.class)) .. Format.Escape(name) .. "|r"
  local link = "|c" .. LINK_BLUE .. "|H" .. PREFIX .. entry.key .. "|h[" .. L["Rate"] .. "]|h|r"
  return L["Player Codex"] .. ": " .. Locale.format("%s left your party. Do you want to rate them?", who) .. " " .. link
end

function RateLine.KeyOf(link)
  if not Guard.CanRead(link) or type(link) ~= "string" then return nil end
  if link:sub(1, #PREFIX) ~= PREFIX then return nil end
  local key = link:sub(#PREFIX + 1)
  if key == "" then return nil end
  return key
end

local printLine = Guard.Safe(function(entry)
  local info = ChatTypeInfo and ChatTypeInfo.SYSTEM
  local r, g, b, id = 1, 1, 0, nil
  if type(info) == "table" then r, g, b, id = info.r, info.g, info.b, info.id end
  DEFAULT_CHAT_FRAME:AddMessage(RateLine.Text(entry), r, g, b, id)
end)

local onLink = Guard.Safe(function(_, link)
  local key = RateLine.KeyOf(link)
  if key and ns.RateCard then ns.RateCard.Open(key) end
end)

ns.Init.Register("RateLine", function()
  Group.Announce(printLine)
  EventRegistry:RegisterCallback("SetItemRef", onLink, RateLine)
end)
