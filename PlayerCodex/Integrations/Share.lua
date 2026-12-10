local _, ns = ...

-- Share (TASK-053, 1.3.0; docs/superpowers/specs/2026-12-08-share-notes-design.md; DR-018): notes sent to
-- the party or one player through addon messages, and notes received from them. The only file that
-- sends (the static rule send). Nothing is sent without the player's Share... or their answer to an
-- offer they saw; nothing touches the game at file load.
--   Share.Offer(target, keys) -> id | nil, why  target "party" or a player's name; keys the notes the
--       list shows, in order. The notes as they are now (500 at most, and 600 KB of messages) are kept
--       until the share ends. why: "locked" (Guard.IsChatLocked or C_ChatInfo.InChatMessagingLockdown),
--       "busy" (a share still open or sending), "none" (no note), "name" (Names keys no player),
--       "noparty". One OFFER: to INSTANCE_CHAT in an instance group (IsInGroup(LE_PARTY_CATEGORY_INSTANCE)),
--       else PARTY, or by whisper to the name; no note content.
--   Share.Status() -> { text, tone } | nil  the sender's line: "Offered to your party." / "Offered to
--       %s.", "Sharing with %s: %d / %d", "Shared with %s." (positive), "%s declined." and "No answer
--       from %s." / "No answer from your party." (neutral), "Sharing stopped: %s is offline." (negative)
--       The last line stays HOLD (10) seconds after the share ends, then Status is nil again.
--   Share.Busy() -> bool  a share is open or sending (the list window's Share button waits)
--   Share.OnChange(fn)  fn() when the line changes (the list window); one subscriber, Guard.Safe
-- Sender: within OFFER_TTL (120 s) each ACCEPT of the offer's id from a party member (party offers;
--   the group's units keyed with Names) or the named player (whisper offers), once each, queues that
--   player. Players are served one after another: their copy (the note keyed as them left out, numbered
--   1..total), END total last, by whisper to the sender string the game gave. The messages go out
--   PACE (4) a second; a throttle result waits BACKOFF (2 s) and sends the same message again; while
--   locked (or on a lockdown result) the queue waits, polled every BACKOFF and resumed by Guard.OnChange;
--   TargetOffline stops that player ("offline"), so does any other refusal. A DECLINE (or a receiver's
--   CANCEL) ends that player. The share ends when the offer is closed (OFFER_TTL, or a whisper offer
--   answered) and no one is left to serve.
-- Receiver (Init: RegisterAddonMessagePrefix, CHAT_MSG_ADDON and PLAYER_REGEN_ENABLED): each argument
--   passes Guard.CanRead and a type check, and nothing is read while locked. Messages of another prefix
--   cost nothing (no table, no string made); our own (the party channel echoes) are dropped. An OFFER
--   (count 1..500) is taken from a party member, a friend (C_FriendList.GetFriendInfo) or a guild member
--   (C_GuildInfo.MemberExistsByName), not ignored (C_FriendList.IsIgnored), while acceptShared is on,
--   and none from that player shown, waiting or running; the sender string and, when its realm is the
--   player's own, its bare name are both asked. MAX_WAITING (3) wait behind the shown one; a fourth is
--   dropped. The next is shown out of combat, while nothing is shown or received and not locked, by
--   Dialogs.ShareOffer(name, count, onView, onDecline); one waiting past OFFER_TTL is dropped. View sends
--   ACCEPT, shows Dialogs.ShareReceiving(name, onCancel) and runs ShareWire's Assembler on the offer's
--   NOTE and PART messages from that sender (another id or sender: dropped). When the copy is whole
--   (or END 0 comes for an empty one): Dialogs.HideShareReceiving, then rows to Import.Plan (a note keyed
--   as the player left out), then ImportPreview.Show(name, plan, onImport, true), the notes listed
--   (1.3.1; before, the Dialogs.ConfirmImport popup), or Dialogs.ImportNothing;
--   onImport Import.Apply(plan, "shared", { from = sender, list = id .. "-" .. time() }), then
--   Conflicts.Show(conflicts, name) or Dialogs.ImportDone. A broken copy (the Assembler's false, an END
--   that does not match, over MAX_BYTES), the sender's CANCEL or IDLE (60 s) without a message (the
--   clock paused while locked) stop it: the popup hidden, then Dialogs.ShareStopped(name) ("%s stopped
--   sharing."; a popup, not a chat line: NFR-006 keeps printing to the slash replies and the rate line).
-- Dialogs' share popups are looked up at call time (UI files load after this one).
local Share = {}
ns.Share = Share

local Guard, Names, Store, ShareWire, Import = ns.Guard, ns.Names, ns.Store, ns.ShareWire, ns.Import
local L, Locale = ns.L, ns.Locale

local PREFIX = "PlayerCodex"
local PACE, BACKOFF, OFFER_TTL, IDLE = 4, 2, 120, 60
local HOLD = 10 -- seconds the last line stays after a share ends
local MAX_WAITING, MAX_NOTES, MAX_BYTES = 3, 500, 600 * 1024
local INTERVAL = 1 / PACE
local PARTY_UNITS = { "party1", "party2", "party3", "party4" }
local RAID_UNITS = {}
for i = 1, 40 do RAID_UNITS[i] = "raid" .. i end

local out -- the running share (sender)
local line -- the sender's line { text, tone }
local subscriber
local waiting, shown, inn = {}, nil, nil -- offers waiting, the one shown, the running reception

---------------------------------------------------------------------------
-- The game
---------------------------------------------------------------------------
local function readable(v) return Guard.CanRead(v) and v end

local function locked()
  if Guard.IsChatLocked() then return true end
  local f = type(C_ChatInfo) == "table" and C_ChatInfo.InChatMessagingLockdown
  return type(f) == "function" and readable(f()) == true
end

local function results() return type(Enum) == "table" and Enum.SendAddonMessageResult or {} end

-- The send's result as a number: an older client's true or nothing reads as Success, false as an error.
local function sendAddon(text, channel, target)
  local R = results()
  local r = C_ChatInfo.SendAddonMessage(PREFIX, text, channel, target)
  if not Guard.CanRead(r) then return R.GeneralError end
  if r == nil or r == true then return R.Success or 0 end
  if r == false then return R.GeneralError end
  return r
end

local function myKey()
  local name, second = UnitName("player")
  if not Guard.CanRead(name) or not Guard.CanRead(second) then return nil end
  return Names.FromParts(name, second)
end

local function shownName(who) return Names.Display(who) or who end

-- The group's members include key.
local function inGroup(key)
  local raid = readable(IsInRaid()) == true
  for _, unit in ipairs(raid and RAID_UNITS or PARTY_UNITS) do
    local name, second = UnitName(unit)
    if Guard.CanRead(name) and Guard.CanRead(second) and type(name) == "string" and Names.FromParts(name, second) == key then
      return true
    end
  end
  return false
end

-- t[fn](name), readable, or nil when the client has no such function.
local function asked(t, fn, name)
  local f = type(t) == "table" and t[fn]
  if type(f) ~= "function" then return nil end
  return readable(f(name))
end

local function ignored(name) return asked(C_FriendList, "IsIgnored", name) == true end
local function friend(name) return type(asked(C_FriendList, "GetFriendInfo", name)) == "table" end
local function guild(name) return asked(C_GuildInfo, "MemberExistsByName", name) == true end

-- The sender string, and its bare name when its realm is the player's own (the lists may hold either).
local function forms(who, key)
  local bare = who:match("^([^%-]+)%-")
  if bare and Names.Key(bare) == key then return who, bare end
  return who, nil
end

local function trusted(who, key)
  local a, b = forms(who, key)
  if ignored(a) or (b and ignored(b)) then return false end
  return inGroup(key) or friend(a) or guild(a) or (b ~= nil and (friend(b) or guild(b)))
end

local function dialog(name, ...)
  local f = ns.Dialogs and ns.Dialogs[name]
  if type(f) == "function" then return f(...) end
end

local function whole(s, low, high)
  local v = tonumber(s)
  if v == nil or v % 1 ~= 0 or v < low or v > high or tostring(v) ~= s then return nil end
  return v
end

---------------------------------------------------------------------------
-- The sender
---------------------------------------------------------------------------
local function setLine(text, tone)
  line = { text = text, tone = tone }
  if subscriber then subscriber() end
end

local function busy(s)
  return s ~= nil and (s.open or s.current ~= nil or #s.acceptors > 0 or #s.queue > 0)
end

-- The share's notes are dropped once it ends; its last line stays HOLD seconds, unless a new one
-- replaced it by then.
local function settle(s)
  if out ~= s or busy(s) then return end
  out = nil
  local held = line
  C_Timer.After(HOLD, Guard.Safe(function()
    if line ~= held or busy(out) then return end
    line = nil
    if subscriber then subscriber() end
  end))
end

local pump, serveNext

local function schedule(s, delay)
  s.token = s.token + 1
  local token = s.token
  s.waiting = true
  C_Timer.After(delay, Guard.Safe(function()
    if out ~= s or s.token ~= token then return end
    s.waiting = false
    pump(s)
  end))
end

local function resume(s)
  s.token = s.token + 1
  s.waiting = false
  pump(s)
end

-- The player a ends: their messages left out of the queue.
local function drop(s, a)
  local kept = {}
  for _, m in ipairs(s.queue) do
    if m.acceptor ~= a then kept[#kept + 1] = m end
  end
  s.queue = kept
  if s.current == a then s.current = nil end
end

local function progress(s, a)
  setLine(Locale.format("Sharing with %s: %d / %d", a.label, a.done, a.total))
end

local function failed(s, m, r)
  local a = m.acceptor
  if a then
    drop(s, a)
    setLine(Locale.format("Sharing stopped: %s is offline.", a.label), "negative")
    serveNext(s)
  else -- the offer itself
    s.open = false
    if not s.party then setLine(Locale.format("Sharing stopped: %s is offline.", s.label), "negative") end
  end
  settle(s)
end

function pump(s)
  if out ~= s or s.waiting then return end
  local m = s.queue[1]
  if m == nil then return settle(s) end
  local wait = INTERVAL - (GetTime() - s.last)
  if wait > 1e-6 then return schedule(s, wait) end
  if locked() then return schedule(s, BACKOFF) end
  local R = results()
  local r = sendAddon(m.text, m.channel, m.target)
  if r == R.Success then
    s.last = GetTime()
    table.remove(s.queue, 1)
    local a = m.acceptor
    if m.ends then
      a.done = a.done + 1
      progress(s, a)
    elseif m.final then
      s.current = nil
      setLine(Locale.format("Shared with %s.", a.label), "positive")
      serveNext(s)
    end
    if s.queue[1] then schedule(s, INTERVAL) else settle(s) end
  elseif r == R.AddonMessageThrottle or r == R.ChannelThrottle or r == R.AddOnMessageLockdown then
    schedule(s, BACKOFF)
  else
    table.remove(s.queue, 1)
    failed(s, m, r)
    if s.queue[1] then schedule(s, INTERVAL) end
  end
end

function serveNext(s)
  if s.current ~= nil then return end
  local a = table.remove(s.acceptors, 1)
  if a == nil then return settle(s) end
  s.current = a
  local copy = {}
  for _, n in ipairs(s.notes) do
    if n.key ~= a.key then copy[#copy + 1] = n end
  end
  a.total, a.done = #copy, 0
  for i, n in ipairs(copy) do
    local texts = ShareWire.NoteMessages(s.id, i, #copy, n)
    for j, text in ipairs(texts) do
      s.queue[#s.queue + 1] = { text = text, channel = "WHISPER", target = a.who, acceptor = a, ends = j == #texts }
    end
  end
  s.queue[#s.queue + 1] = { text = ShareWire.Encode("END", s.id, #copy), channel = "WHISPER", target = a.who,
    acceptor = a, final = true }
  progress(s, a)
  pump(s)
end

local function expire(s)
  if out ~= s or not s.open then return end
  s.open = false
  if not s.answered.any then
    if s.party then setLine(L["No answer from your party."], "neutral")
    else setLine(Locale.format("No answer from %s.", s.label), "neutral") end
  end
  settle(s)
end

-- who answered the share s: true when they may (the offer still open, not answered yet, a member of
-- the party or the named player); recorded.
local function answerer(s, key)
  if not s.open or s.answered[key] then return false end
  if s.party then
    if not inGroup(key) then return false end
  elseif key ~= s.targetKey then
    return false
  end
  s.answered[key], s.answered.any = true, true
  if not s.party then s.open = false end
  return true
end

local function onAccept(msg, who, key)
  local s = out
  if s == nil or msg.id ~= s.id or not answerer(s, key) then return end
  s.acceptors[#s.acceptors + 1] = { who = who, key = key, label = shownName(who) }
  serveNext(s)
end

local function onDecline(msg, who, key)
  local s = out
  if s == nil or msg.id ~= s.id or not answerer(s, key) then return end
  if s.current == nil then setLine(Locale.format("%s declined.", shownName(who)), "neutral") end
  settle(s)
end

-- A notes copy of keys, as the notes are now: 500 at most, and MAX_BYTES of messages (counted with
-- three-digit numbers, at least what any copy takes).
local function snapshot(id, keys)
  local notes, bytes = {}, 0
  if type(keys) ~= "table" then return notes end
  for _, key in ipairs(keys) do
    if #notes >= MAX_NOTES then break end
    local note = Store.Get(key)
    if note ~= nil then
      local n = { key = key, name = Names.Display(note.name) or note.name, status = note.status, class = note.class,
        race = note.race, level = note.level, guild = note.guild, comment = note.comment }
      for _, text in ipairs(ShareWire.NoteMessages(id, 999, 999, n)) do bytes = bytes + #text end
      if bytes > MAX_BYTES then break end
      notes[#notes + 1] = n
    end
  end
  return notes
end

function Share.Offer(target, keys)
  if locked() then return nil, "locked" end
  if busy(out) then return nil, "busy" end
  local s = { id = ShareWire.NewId(), queue = {}, acceptors = {}, answered = {}, token = 0, last = -math.huge,
    waiting = false, open = true }
  if target == "party" then
    if readable(IsInGroup()) ~= true then return nil, "noparty" end
    s.party = true
    local instance = LE_PARTY_CATEGORY_INSTANCE and readable(IsInGroup(LE_PARTY_CATEGORY_INSTANCE)) == true
    s.channel = instance and "INSTANCE_CHAT" or "PARTY"
  else
    local key = Guard.CanRead(target) and type(target) == "string" and Names.Key(target)
    if not key then return nil, "name" end
    s.target, s.targetKey, s.label, s.channel = target, key, shownName(target), "WHISPER"
  end
  s.notes = snapshot(s.id, keys)
  if #s.notes == 0 then return nil, "none" end
  out = s
  s.queue[1] = { text = ShareWire.Encode("OFFER", s.id, #s.notes), channel = s.channel, target = s.target }
  if s.party then setLine(L["Offered to your party."]) else setLine(Locale.format("Offered to %s.", s.label)) end
  C_Timer.After(OFFER_TTL, Guard.Safe(function() expire(s) end))
  pump(s)
  return s.id
end

function Share.Status()
  return line
end

function Share.Busy()
  return busy(out)
end

function Share.OnChange(fn)
  if type(fn) == "function" then subscriber = Guard.Safe(fn) end
end

---------------------------------------------------------------------------
-- The receiver
---------------------------------------------------------------------------
local showNext

local function sendTo(who, kind, id)
  local text = ShareWire.Encode(kind, id)
  if text then sendAddon(text, "WHISPER", who) end
end

local function stopped(r)
  if inn ~= r then return end
  inn = nil
  dialog("HideShareReceiving")
  dialog("ShareStopped", r.label)
  showNext()
end

local function idleCheck(r)
  if inn ~= r then return end
  local now = GetTime()
  if locked() then r.heard = now end
  local left = IDLE - (now - r.heard)
  if left <= 1e-6 then return stopped(r) end
  C_Timer.After(left, Guard.Safe(function() idleCheck(r) end))
end

local function complete(r)
  inn = nil
  dialog("HideShareReceiving")
  local me, rows = myKey(), {}
  for _, n in ipairs(r.notes) do
    if Names.Key(n.name) ~= me then
      rows[#rows + 1] = { name = n.name, status = n.status, comment = n.comment,
        details = { class = n.class, race = n.race, level = n.level, guild = n.guild } }
    end
  end
  local plan = Import.Plan(rows, nil, Store)
  if #plan.toImport == 0 and #plan.conflicts == 0 then
    if plan.found > 0 then dialog("ImportNothing", plan) end
    return showNext()
  end
  ns.ImportPreview.Show(r.label, plan, Guard.Safe(function()
    local imported = Import.Apply(plan, "shared", { from = r.who, list = r.id .. "-" .. time() })
    if not imported then return end
    if #plan.conflicts > 0 then ns.Conflicts.Show(plan.conflicts, r.label)
    else dialog("ImportDone", imported, plan.found - imported) end
  end), true)
  showNext()
end

local function view(o)
  if shown ~= o then return end
  shown = nil
  if GetTime() - o.at > OFFER_TTL then return showNext() end -- the sender takes no ACCEPT by now
  sendTo(o.who, "ACCEPT", o.id)
  local r = { id = o.id, who = o.who, key = o.key, label = o.label, asm = ShareWire.Assembler(o.id, o.count),
    notes = {}, bytes = 0, heard = GetTime() }
  inn = r
  dialog("ShareReceiving", o.label, Guard.Safe(function()
    if inn ~= r then return end
    inn = nil
    sendTo(r.who, "CANCEL", r.id)
    showNext()
  end))
  C_Timer.After(IDLE, Guard.Safe(function() idleCheck(r) end))
end

local function decline(o)
  if shown ~= o then return end
  shown = nil
  sendTo(o.who, "DECLINE", o.id)
  showNext()
end

function showNext()
  if shown or inn or locked() or readable(InCombatLockdown()) ~= false then return end
  while waiting[1] do
    local o = table.remove(waiting, 1)
    if GetTime() - o.at <= OFFER_TTL then
      shown = o
      dialog("ShareOffer", o.label, o.count, Guard.Safe(function() view(o) end), Guard.Safe(function() decline(o) end))
      return
    end
  end
end

local function from(key)
  if (shown and shown.key == key) or (inn and inn.key == key) then return true end
  for _, o in ipairs(waiting) do
    if o.key == key then return true end
  end
  return false
end

local function onOffer(msg, who, key)
  local count = whole(msg.fields[1], 1, MAX_NOTES)
  if not count or Store.Setting("acceptShared") ~= true or from(key) or #waiting >= MAX_WAITING then return end
  if not trusted(who, key) then return end
  waiting[#waiting + 1] = { id = msg.id, who = who, key = key, label = shownName(who), count = count, at = GetTime() }
  showNext()
end

local function onNote(msg, who, key, text)
  local r = inn
  if r == nil or msg.id ~= r.id or key ~= r.key then return end
  r.heard = GetTime()
  r.bytes = r.bytes + #text
  if r.bytes > MAX_BYTES then return stopped(r) end
  local note = r.asm:Add(msg)
  if note == false then return stopped(r) end
  if note then r.notes[#r.notes + 1] = note end
  if r.asm:Done() then complete(r) end
end

local function onEnd(msg, who, key)
  local r = inn
  if r == nil or msg.id ~= r.id or key ~= r.key then return end
  if msg.fields[1] == "0" and r.asm:Total() == nil and #r.notes == 0 then return complete(r) end
  stopped(r) -- a whole copy completed on its last note: an END still running is a broken one
end

local function onCancel(msg, who, key)
  local r = inn
  if r ~= nil and msg.id == r.id and key == r.key then return stopped(r) end
  local s = out
  if s == nil or msg.id ~= s.id then return end
  local a = s.current
  if a ~= nil and a.key == key then
    drop(s, a)
    setLine(Locale.format("%s declined.", a.label), "neutral")
    serveNext(s)
  end
  settle(s)
end

local HANDLERS = { OFFER = onOffer, ACCEPT = onAccept, DECLINE = onDecline, CANCEL = onCancel, NOTE = onNote,
  PART = onNote, END = onEnd }

local onEvent = Guard.Safe(function(_, event, prefix, text, channel, sender)
  if event ~= "CHAT_MSG_ADDON" then return showNext() end
  if not Guard.CanRead(prefix) or prefix ~= PREFIX then return end
  if not Guard.CanReadAll(text, channel, sender) or type(text) ~= "string" or type(sender) ~= "string" then return end
  if locked() then return end
  local msg = ShareWire.Decode(text)
  if msg == nil then return end
  local key = Names.FromChatSender(sender)
  if key == nil or key == myKey() then return end
  HANDLERS[msg.type](msg, sender, key, text)
end)

local onLock = Guard.Safe(function(isLocked)
  if isLocked then return end
  if out ~= nil then resume(out) end
  if inn ~= nil then inn.heard = GetTime() end
  showNext()
end)

ns.Init.Register("Share", function()
  C_ChatInfo.RegisterAddonMessagePrefix(PREFIX)
  local frame = CreateFrame("Frame")
  frame:RegisterEvent("CHAT_MSG_ADDON")
  frame:RegisterEvent("PLAYER_REGEN_ENABLED")
  frame:SetScript("OnEvent", onEvent)
  Guard.OnChange(onLock)
end)
