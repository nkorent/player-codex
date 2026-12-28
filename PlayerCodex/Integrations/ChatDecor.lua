local _, ns = ...

-- ChatDecor (DR-006): the marker before a noted sender's name, inside the player link, on
-- stock chat (CHAT-001/002/003, MARK-015). Registers through Init at PLAYER_LOGIN: nothing
-- touches the game at file load.
--   ChatDecor.Decorate(text, status)  Marker.Chat(status) .. text (the icon, the coloured
--                   word or both, DR-015); text as it is when it is unreadable or not a
--                   string, when status is not a status, or when text is already decorated
--                   (Marker.IsDecorated: COMPAT-003, MARK-017, run twice, one marker). No
--                   gates: callers check the lock and the setting. Also the Prat adapter's
--                   prefix (TASK-016)
--   ChatDecor.DecorateSender(nameText, sender)  nameText decorated with the status of
--                   the note keyed by sender (the chat event's sender argument, never the
--                   text: CHAT-011); nameText as it is while paused, when either value is
--                   unreadable, or when nobody is noted under that key. One Store.Get
--   ChatDecor.SenderIcon(sender)  Marker.Chat of the note keyed by sender, or nil:
--                   while paused, for an unreadable value or one that is no string, for a
--                   GUID ("Player-<server>-<id>": ElvUI asks with the GUID first) and when
--                   nobody is noted. Never "" (ElvUI stops asking at "", TASK-016). One
--                   Store.Get, none for a GUID
--   ChatDecor.RewriteSystem(msg)  msg with the icon at the start of the text of each
--                   |Hplayer:<data>|h[<text>]|h link to a noted character (CHAT-002);
--                   msg as it is while paused or when it is unreadable. One value.
--                   Stateless: a second run adds nothing. One Store.Get per player link
-- Paused: Guard.IsChatLocked() (asked first, before any argument is touched:
-- SAFE-009, CHAT-008/009) or the chatIcons setting is not on (nil before the store
-- loads counts as off).
-- The filters (ChatFrameFilters.lua): the sender name filter is called as
-- (event, decoratedName, text, sender, ...) and returns the name; the CHAT_MSG_SYSTEM
-- message filter as (chatFrame, event, msg, ...) and returns discard, msg, .... Each is
-- one Guard.Safe wrapper, built once, whose fallback returns the input unchanged.
local ChatDecor = {}
ns.ChatDecor = ChatDecor

local Guard, Names, Store, Marker = ns.Guard, ns.Names, ns.Store, ns.Marker

-- |Hplayer:<data>|h[<text>]|h: the opening up to "[", the link data and the text.
local LINK = "(|H(player:[^|]*)|h%[)(.-)%]|h"

local function paused()
  return Guard.IsChatLocked() or Store.Setting("chatIcons") ~= true
end

-- The rating under key, or nil: the player's own note, else the guild's (Rating.Status: one Store.Get and,
-- with Guild sync on, one table read; no allocation).
local function statusOf(key)
  if key == nil then return nil end
  return ns.Rating.Status(key)
end

function ChatDecor.Decorate(text, status)
  if not Guard.CanRead(text) or type(text) ~= "string" then return text end
  local marker = Marker.Chat(status)
  if marker == nil or Marker.IsDecorated(text) then return text end
  return marker .. text
end

function ChatDecor.DecorateSender(nameText, sender)
  if paused() then return nameText end
  if not Guard.CanRead(sender) or not Guard.CanRead(nameText) then return nameText end
  return ChatDecor.Decorate(nameText, statusOf((Names.FromChatSender(sender))))
end

-- A player GUID: "Player-<server id>-<hex id>". It names no note.
local GUID = "^Player%-%d+%-%x+$"

function ChatDecor.SenderIcon(sender)
  if paused() then return nil end
  if not Guard.CanRead(sender) or type(sender) ~= "string" or sender:find(GUID) then return nil end
  return Marker.Chat(statusOf((Names.FromChatSender(sender))))
end

-- One link: the icon at the start of its text when its player is noted.
local function relink(open, data, text)
  return open .. ChatDecor.Decorate(text, statusOf((Names.FromLink(data)))) .. "]|h"
end

function ChatDecor.RewriteSystem(msg)
  if paused() then return msg end
  if not Guard.CanRead(msg) or type(msg) ~= "string" then return msg end
  return (msg:gsub(LINK, relink))
end

local senderFilter = Guard.Safe(function(_, decoratedName, ...)
  return ChatDecor.DecorateSender(decoratedName, (select(2, ...)))
end, function(_, name) return name end)

local systemFilter = Guard.Safe(function(_, _, msg, ...)
  return false, ChatDecor.RewriteSystem(msg), ...
end, function(_, _, msg, ...) return false, msg, ... end)

ns.Init.Register("ChatDecor", function()
  ChatFrameUtil.AddSenderNameFilter(senderFilter)
  ChatFrameUtil.AddMessageEventFilter("CHAT_MSG_SYSTEM", systemFilter)
end)
