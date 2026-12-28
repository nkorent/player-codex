local _, ns = ...

-- ChatHover (CHAT-004..007, CHAT-012, SAFE-009, DR-006): the note tooltip when a noted
-- player's name is hovered in chat.
--   ChatHover.Show(owner, linkData)  owner: the chat frame; linkData: the hovered link's
--       data, as OnHyperlinkEnter passes it ("player:<name>[:<lineID>:...]"). Returns at
--       once while chat is locked (before it reads either argument, SAFE-009), when either
--       is unreadable, for any other link type or a name Names cannot key, and when the
--       player has no note (CHAT-006/012): GameTooltip is not touched. Else it fills
--       GameTooltip, owned by owner above its top left and at least WIDTH wide:
--         1. Marker.NamePrefix (the 13-unit status icon while it shows, MARK-019) and the
--            name, in class colour (RAID_CLASS_COLORS), wrapping at the tooltip's width (a
--            long name never widens it past WIDTH)
--         2. the rating word (Marker.Word) in its lifted hue (Icons.TextColor), cut with "…"
--            to the columns the line has beside "edited <relative date>"
--            (NoteTooltip.WordRoom), then escaped; the date on the right in Warm Muted
--            (nothing there for a note without a time). A double line does not wrap: the
--            cut keeps the tooltip at WIDTH (MARK-019)
--         3. the details line in Warm Muted, when anything is known (Format.Details)
--         4. a gap, then the comment in white: at most MAX_LINES lines of about
--            LINE_CHARS columns, ending in "…" when cut (NoteTooltip.AddComment)
--         5. the source line: the 12-unit codex icon and "Player Codex" in Source Ink
--       The name and the comment show as typed: every "|" is doubled (Format.Escape).
--   ChatHover.Hide()  hides GameTooltip when a Player Codex tooltip is up and its owner
--       still owns it; another addon's tooltip is left alone. It reads no value from the
--       game, so it also runs while chat is locked: a tooltip shown before a restriction
--       still goes away
--   ChatHover.RegisterSource(src) -> ok  a hover source for a chat frame that does not
--       fire Blizzard's EventRegistry events (Compat, TASK-017). src(enter, leave) runs
--       once, under its own Guard.Safe, with the handlers to hook on its hyperlink frame:
--       enter(frame, link, ...) and leave(frame, ...), script-shaped (HookScript
--       OnHyperlinkEnter / OnHyperlinkLeave). Call it from an Init.Register fn or later.
--       false, and src not called, for a src that is not a function or is registered
--   ChatHover.WIDTH, ChatHover.MAX_LINES, ChatHover.LINE_CHARS  268, 8, 40
-- Stock chat: Init.Register("ChatHover") registers at PLAYER_LOGIN (whatever the
-- restriction state) one EventRegistry callback for "ChatFrame.OnHyperlinkEnter"
-- (owner, chatFrame, link, text, region, ...) and one for "ChatFrame.OnHyperlinkLeave"
-- (owner, chatFrame), as ChatFrameMixin triggers them (ChatFrame.lua:27-33). Every
-- handler is a Guard.Safe wrapper made once at load and hands the game its arguments back
-- unchanged on every path, a failure included (Guard.PassThrough). Clicks stay
-- Blizzard's: no link type of our own and no SetItemRef handling (CHAT-007).
local ChatHover = {}
ns.ChatHover = ChatHover

local Guard, Names, Store, Format, Icons, Init = ns.Guard, ns.Names, ns.Store, ns.Format, ns.Icons, ns.Init
local Marker = ns.Marker
local L, Locale = ns.L, ns.Locale

ChatHover.WIDTH = 268 -- DESIGN.md: the tooltip is at most 268 wide
ChatHover.MAX_LINES = 8 -- CHAT-004: the comment wraps to about eight lines
-- the columns a comment line holds at WIDTH (Format.Truncate: a CJK character takes two)
ChatHover.LINE_CHARS = 40
local LOGO_SIZE = 12 -- DESIGN.md: the codex icon at 12 in the source line

local active -- the owner of the Player Codex tooltip that is up, or nil

-- "edited <relative date>", or "" for a note without an edit time (a migrated one: 0).
local function edited(note)
  if note.updated <= 0 then return "" end
  return Locale.format("edited %s@@chat hover: when the note was last changed (today, 3 days ago, 21 Nov)",
    Format.RelativeDate(note.updated, time()))
end

function ChatHover.Show(owner, linkData)
  if Guard.IsChatLocked() then return end
  if not Guard.CanRead(linkData) or not Guard.CanRead(owner) then return end
  local key = Names.FromLink(linkData)
  if key == nil then return end
  local note = ns.Rating.Note(key) -- the player's own note, else the guild's view (1.5.0, TASK-058)
  if note == nil then return end
  local NoteTooltip, tip = ns.NoteTooltip, GameTooltip -- UI/ loads after Integrations/
  local status, muted, ink = note.status, Format.Colors.WarmMuted, Format.Colors.SourceInk
  tip:SetOwner(owner, "ANCHOR_TOPLEFT")
  active = owner
  tip:SetMinimumWidth(ChatHover.WIDTH)
  local cr, cg, cb = Format.ClassColor(note.class)
  tip:AddLine(Marker.NamePrefix(status) .. Format.Escape(note.name), cr, cg, cb, true)
  local r, g, b = Icons.TextColor(status)
  local date = edited(note)
  local word = Format.Escape((Format.Truncate(Marker.Word(status), 1, NoteTooltip.WordRoom(date, 0))))
  tip:AddDoubleLine(word, date, r, g, b, muted.r, muted.g, muted.b)
  local details = Format.Details(note)
  if details ~= "" then tip:AddLine(details, muted.r, muted.g, muted.b, true) end
  if not note.guildOnly then
    NoteTooltip.AddGap(tip)
    NoteTooltip.AddComment(tip, note.comment, ChatHover.MAX_LINES, ChatHover.LINE_CHARS)
  end
  NoteTooltip.AddGuildBlock(tip, ns.Rating.Guild(key))
  tip:AddLine(("|T%s:%d|t %s"):format(Icons.LOGO, LOGO_SIZE, L["Player Codex"]), ink.r, ink.g, ink.b)
  tip:Show()
end

function ChatHover.Hide()
  if active and GameTooltip:IsOwned(active) then GameTooltip:Hide() end
  active = nil
end

-- The handlers the game calls. EventRegistry passes its owner first, a hooked script
-- its frame first; each hands its arguments back as they came.
local enterEvent = Guard.Safe(function(owner, chatFrame, link, ...)
  ChatHover.Show(chatFrame, link)
  return owner, chatFrame, link, ...
end, Guard.PassThrough)

local enterScript = Guard.Safe(function(frame, link, ...)
  ChatHover.Show(frame, link)
  return frame, link, ...
end, Guard.PassThrough)

local leave = Guard.Safe(function(...)
  ChatHover.Hide()
  return ...
end, Guard.PassThrough)

local sources = {}

function ChatHover.RegisterSource(src)
  if type(src) ~= "function" or sources[src] then return false end
  sources[src] = true
  Guard.Safe(src)(enterScript, leave)
  return true
end

Init.Register("ChatHover", function()
  EventRegistry:RegisterCallback("ChatFrame.OnHyperlinkEnter", enterEvent, ChatHover)
  EventRegistry:RegisterCallback("ChatFrame.OnHyperlinkLeave", leave, ChatHover)
end)
