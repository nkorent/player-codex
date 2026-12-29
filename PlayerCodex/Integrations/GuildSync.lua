local _, ns = ...

-- GuildSync (TASK-058, 1.5.0; docs/superpowers/specs/2026-12-28-guild-sync-design.md; DR-019): the guild
-- sync in the game. GuildBook keeps the guild's notes, SyncWire packs them, SyncEngine decides; this file
-- gives them the game: the prefix, CHAT_MSG_ADDON, the guild events, the paced send queue, the lockdown
-- and the setting. With Share.lua the only file that sends (the static rule send).
--   GuildSync.PREFIX           "PlayerCodexSync"
--   GuildSync.Enabled() -> bool  Guild sync is on, the client has C_EncodingUtil and the player is in a guild
--   GuildSync.SetEnabled(on)   stores the setting; on starts the engine; off: the queue emptied, one
--       WITHDRAW queued (it waits out a lock; sync.withdraw keeps it across a logout until it went), the
--       guild's notes and history cleared at once, Rating's guild unset
--   GuildSync.Book() -> book   the GuildBook (bound at login)
--   GuildSync.GuildKey() -> key | nil  "<guild name>@<the guild's realm, else the player's>", nil outside a guild
--   GuildSync.Unignore(key)    book:Unignore then a HELLO at once, so the member's notes come back
--   GuildSync.OnChange(fn)     fn(keys | nil) once a frame after guild notes changed (nil: anything may have);
--       each subscriber under Guard.Safe. Rating's views of those keys are dropped at once
--   GuildSync.Changed(keys | nil)  the same, for a change made to the book elsewhere (History, Settings)
-- Receiving (CHAT_MSG_ADDON): another prefix costs nothing; while sync is off, or locked, nothing is read.
--   Each argument passes Guard.CanRead and a type check; our own sender is dropped. The GUILD channel takes
--   HELLO, an open DATA, OFFER and WITHDRAW; WHISPER only a closed DATA from a guild member
--   (C_GuildInfo.MemberExistsByName). A DATA is applied SLICE (50) notes a frame (C_Timer.After(0)), its
--   counter bookkeeping with the last slice.
-- Sending: SyncWire's texts in order, PACE (4) a second; a throttle or lockdown result waits BACKOFF (2) s
--   and sends the same text again; while locked the queue waits, resumed by Guard.OnChange; a whisper's
--   TargetOffline drops that target's texts and marks it offline (no closed push until it is heard again).
-- Store: a save or delete of a note marked shared, or one the sync published, runs SyncEngine:OwnChanged.
-- Nothing of the player's own is published before the first GUILD_ROSTER_UPDATE (asked for with
--   C_GuildInfo.GuildRoster at start): until then MemberExistsByName may not know a member.
-- The account's characters (1.5.1): at a roster update, the guild members the game names as the player's own
--   (C_AccountInfo.IsGUIDRelatedToLocalAccount over C_Club's guild roster) join sync.chars and their guild notes go;
--   once a guild and session (learnAccount below).
-- Guild events (GUILD_ROSTER_UPDATE, PLAYER_GUILD_UPDATE): SyncEngine:RosterChanged; leaving the guild stops
--   every send (the engine's guild() is nil); joining one (or another) selects it and says HELLO at once; with
--   sync off, a WITHDRAW still owed from an earlier session goes once the player is in a guild.
local GuildSync = {}
ns.GuildSync = GuildSync

local Guard, Names, Store, Client = ns.Guard, ns.Names, ns.Store, ns.Client
local GuildBook, SyncWire, SyncEngine = ns.GuildBook, ns.SyncWire, ns.SyncEngine

GuildSync.PREFIX = "PlayerCodexSync"
local PREFIX = GuildSync.PREFIX
local PACE, BACKOFF, SLICE, MAX_QUEUE = 4, 2, 50, 4000
local INTERVAL = 1 / PACE

local book, wire, engine
local running = false
local queue, pumping = {}, false
local subscribers = {}
local changed, flushing = nil, false -- changed: { [key] = true }, or true for anything
local names = {} -- a name string seen for a key (senders, own notes): MemberExistsByName asks names
local lastGuild -- the guild the engine last spoke to: joining another says HELLO at once
local owed = false -- a WITHDRAW from an earlier session is in the queue
local rosterReady = false -- a GUILD_ROSTER_UPDATE came since sync started: MemberExistsByName can be trusted
local offline = {} -- whisper targets that came back TargetOffline
local accountRead = false -- 1.5.1: the guild's members of the player's account were read this session

local function readable(v)
  if Guard.CanRead(v) then return v end
  return nil
end

local function locked()
  if Guard.IsChatLocked() then return true end
  local f = type(C_ChatInfo) == "table" and C_ChatInfo.InChatMessagingLockdown
  return type(f) == "function" and readable(f()) == true
end

local function results() return type(Enum) == "table" and Enum.SendAddonMessageResult or {} end

local function myName()
  local name, second = UnitName("player")
  if not Guard.CanRead(name) or not Guard.CanRead(second) then return nil end
  return Names.Display(name, second)
end

local function myKey()
  local name, second = UnitName("player")
  if not Guard.CanRead(name) or not Guard.CanRead(second) then return nil end
  return Names.FromParts(name, second)
end

function GuildSync.GuildKey()
  if type(IsInGuild) ~= "function" or readable(IsInGuild()) ~= true then return nil end
  local ok, guild, _, _, realm = pcall(GetGuildInfo, "player")
  if not ok or not Guard.CanRead(guild) or type(guild) ~= "string" or guild == "" then return nil end
  if not Guard.CanRead(realm) or type(realm) ~= "string" or realm == "" then realm = Client.PlayerRealm() or "" end
  return guild .. "@" .. realm
end

local function supported()
  return type(C_EncodingUtil) == "table" and type(C_ChatInfo) == "table"
end

function GuildSync.Enabled()
  return Store.Setting("guildSync") == true and supported() and GuildSync.GuildKey() ~= nil
end

function GuildSync.Book() return book end

function GuildSync.OnChange(fn)
  subscribers[#subscribers + 1] = Guard.Safe(fn)
end

local function flush()
  flushing = false
  local keys = changed
  changed = nil
  if keys == true then keys = nil end
  for _, fn in ipairs(subscribers) do fn(keys) end
end

local function notify(keys)
  if ns.Rating then ns.Rating.Invalidate(keys) end -- at once: the markers read Rating's views
  if keys == nil then
    changed = true
  elseif changed ~= true then
    changed = changed or {}
    for k in pairs(keys) do changed[k] = true end
  end
  if flushing then return end
  flushing = true
  C_Timer.After(0, Guard.Safe(flush))
end

---------------------------------------------------------------------------
-- The queue
---------------------------------------------------------------------------
local sync -- Store's sync section

local function sendNow(item)
  local R = results()
  local r = C_ChatInfo.SendAddonMessage(PREFIX, item.text, item.channel, item.target)
  if not Guard.CanRead(r) then return R.GeneralError end
  if r == nil or r == true then return R.Success or 0 end
  if r == false then return R.GeneralError end
  return r
end

local pump
local function after(s)
  pumping = true
  C_Timer.After(s, Guard.Safe(function()
    pumping = false
    pump()
  end))
end

function pump()
  if pumping or queue[1] == nil then return end
  if locked() then return after(BACKOFF) end
  local R = results()
  local item = queue[1]
  local r = sendNow(item)
  if r == R.Success then
    table.remove(queue, 1)
    if item.withdraw and sync then sync.withdraw, owed = nil, false end
  elseif r == R.AddonMessageThrottle or r == R.ChannelThrottle or r == R.AddOnMessageLockdown then
    return after(BACKOFF)
  else
    table.remove(queue, 1)
    if r == R.TargetOffline and item.target then
      offline[item.target] = true
      for i = #queue, 1, -1 do
        if queue[i].target == item.target then table.remove(queue, i) end
      end
    end
  end
  if queue[1] then after(INTERVAL) end
end

local function enqueue(kind, payload, target, withdraw)
  local texts = wire:Encode(kind, payload)
  if texts == nil then return end
  if #queue + #texts > MAX_QUEUE then return end
  local channel = target and "WHISPER" or "GUILD"
  for _, text in ipairs(texts) do
    queue[#queue + 1] = { text = text, channel = channel, target = target, withdraw = withdraw }
  end
  pump()
end

---------------------------------------------------------------------------
-- The engine's game
---------------------------------------------------------------------------
local function memberByName(name)
  if not Guard.CanRead(name) or type(name) ~= "string" or name == "" then return false end
  local f = type(C_GuildInfo) == "table" and C_GuildInfo.MemberExistsByName
  if type(f) ~= "function" then return false end
  local ok, r = pcall(f, name)
  if ok and readable(r) == true then return true end
  local bare, realm = name:match("^([^%-]+)%-(.+)$")
  local own = Client.PlayerRealm()
  if bare and own and realm:gsub("[%s%-%.]", "") == own:gsub("[%s%-%.]", "") then
    ok, r = pcall(f, bare)
    return ok and readable(r) == true
  end
  return false
end

local function isMember(key)
  if key == nil then return false end
  local name = names[key]
  if name == nil then
    local note = Store.Get(key)
    name = note and note.name
  end
  return memberByName(name)
end

local function shared()
  local out = {}
  for key, note in pairs(Store.All()) do
    if note.shared == true then
      out[key] = note
      if names[key] == nil and type(note.name) == "string" then names[key] = note.name end
    end
  end
  return out
end

-- A DATA applied SLICE notes a frame: the early slices with from = to (no counter bookkeeping), the last
-- with the DATA's own range and its tombstones.
local function apply(guildKey, data, via, viaName)
  local notes = data.notes
  local i = 1
  local function step()
    if not running then return end
    local last = #notes - i + 1 <= SLICE
    local slice = { author = data.author, name = data.name, lane = data.lane, from = last and data.from or data.to,
      to = data.to, notes = {}, gone = last and data.gone or {} }
    for j = i, math.min(#notes, i + SLICE - 1) do slice.notes[#slice.notes + 1] = notes[j] end
    i = i + SLICE
    local got = book:Apply(guildKey, slice, via, viaName)
    if got and next(got) ~= nil then notify(got) end
    if not last then C_Timer.After(0, Guard.Safe(step)) end
  end
  step()
end

local function codec()
  local E = C_EncodingUtil
  local method = type(Enum) == "table" and Enum.CompressionMethod and Enum.CompressionMethod.Deflate or 0
  return {
    serialize = function(v) return E.SerializeCBOR(v) end,
    deserialize = function(s) return E.DeserializeCBOR(s) end,
    compress = function(s) return E.CompressString(s, method) end,
    decompress = function(s) return E.DecompressString(s, method) end,
  }
end

-- A WITHDRAW an earlier session could not send (sync.withdraw), queued once while in a guild and sync is off.
local function payWithdraw()
  if running or owed or not (sync and sync.withdraw) or type(sync.id) ~= "string" then return end
  if GuildSync.GuildKey() == nil then return end
  owed = true
  enqueue("W", { author = sync.id }, nil, true)
end

local function start()
  if running or not GuildSync.Enabled() then return end
  running = true
  rosterReady, accountRead = false, false
  lastGuild = GuildSync.GuildKey()
  book:Select(lastGuild)
  local ask = type(C_GuildInfo) == "table" and C_GuildInfo.GuildRoster
  if type(ask) == "function" then pcall(ask) end -- the roster, so GUILD_ROSTER_UPDATE follows
  if ns.Rating then ns.Rating.SetGuild(book) end
  engine:Start()
  notify(nil)
end

local function stop()
  if not running then return end
  running = false
  queue = {}
  sync.withdraw = true
  engine:Stop()
  book:Clear()
  if ns.Rating then ns.Rating.SetGuild(nil) end
  notify(nil)
end

function GuildSync.SetEnabled(on)
  Store.SetSetting("guildSync", on == true)
  if on == true then start() else stop() end
end

function GuildSync.Unignore(key)
  if book == nil then return end
  book:Unignore(key)
  if running then engine:Hello() end
  notify(nil)
end

-- 1.5.1 (TASK-059; the owner, 2026-12-29: "moze tu provjeru u 1.5.1"): the guild members the game names as
-- characters of the player's account (C_AccountInfo.IsGUIDRelatedToLocalAccount over C_Club's guild roster, as the
-- owner's in-game /run read them) join sync.chars, and what the book kept about them goes (book:Forget), though they
-- never logged in with 1.5.x. Read once a guild and session: at a roster update outside a chat lockdown (C_Club's
-- member calls answer secrets then), once the guild's club lists members; a secret or missing name or guid is passed
-- over (a secret guid is refused by the call); a client without these calls reads nothing.
local learnAccount = Guard.Safe(function()
  if accountRead or locked() then return end
  local club, account = C_Club, C_AccountInfo
  if type(club) ~= "table" or type(club.GetGuildClubId) ~= "function" or type(account) ~= "table"
    or type(account.IsGUIDRelatedToLocalAccount) ~= "function" then
    accountRead = true
    return
  end
  local id = readable(club.GetGuildClubId())
  if id == nil then return end
  local members = readable(club.GetClubMembers(id))
  if type(members) ~= "table" or members[1] == nil then return end
  accountRead = true
  for _, member in ipairs(members) do
    local info = Guard.CanRead(member) and club.GetMemberInfo(id, member)
    if type(info) == "table" and Guard.CanReadAll(info.name, info.guid) and type(info.name) == "string"
      and type(info.guid) == "string" and readable(account.IsGUIDRelatedToLocalAccount(info.guid)) == true then
      local key = Names.Key(info.name)
      if key ~= nil and sync.chars[key] ~= true then
        sync.chars[key] = true
        book:Forget(key)
      end
    end
  end
end) -- the roster update that called it ends in notify(nil): Rating's views and the windows follow

---------------------------------------------------------------------------
-- Events
---------------------------------------------------------------------------
local onEvent = Guard.Safe(function(_, event, prefix, text, channel, sender)
  if event ~= "CHAT_MSG_ADDON" then
    if not running then
      start()
      payWithdraw()
      return notify(nil) -- the settings' guild line follows joining or leaving a guild, sync on or off
    end
    local guild = GuildSync.GuildKey()
    if guild == nil then
      queue, lastGuild = {}, nil
      book:Select(nil)
      notify(nil)
      return
    end
    if guild ~= lastGuild then -- joined a guild (or another one): its notes, and a HELLO to it now
      lastGuild, rosterReady, accountRead = guild, false, false
      book:Select(guild)
      engine:Hello()
    end
    if event == "GUILD_ROSTER_UPDATE" then learnAccount() end
    if event == "GUILD_ROSTER_UPDATE" and not rosterReady then
      rosterReady = true
      engine:OwnChanged() -- the player's own notes, each in its lane, now that members are known
    end
    engine:RosterChanged()
    return notify(nil)
  end
  if not Guard.CanRead(prefix) or prefix ~= PREFIX or not running then return end
  if not Guard.CanReadAll(text, channel, sender) or type(text) ~= "string" or type(sender) ~= "string"
    or type(channel) ~= "string" then return end
  if locked() or (channel ~= "GUILD" and channel ~= "WHISPER") then return end
  local key = Names.FromChatSender(sender)
  if key == nil or key == myKey() then return end
  local kind, payload = wire:Receive(sender, text, GetTime())
  if kind == nil then return end
  if channel == "WHISPER" then
    if kind ~= "D" or payload.lane ~= "closed" or not memberByName(sender) then return end
  elseif kind == "D" and payload.lane ~= "open" then
    return
  end
  names[key], offline[sender] = sender, nil
  engine:Receive(kind, payload, sender)
end)

local onStore = Guard.Safe(function(kind, key)
  if not running or (kind ~= "save" and kind ~= "delete") or type(key) ~= "string" then return end
  local note = Store.Get(key)
  if (note and note.shared == true) or sync.own[key] or sync.gone[key] or sync.closed.own[key] then
    engine:OwnChanged()
  end
end)

local onLock = Guard.Safe(function(isLocked)
  if not isLocked then pump() end
end)

ns.Init.Register("GuildSync", function()
  if not supported() then return end
  sync = Store.Section("sync")
  book = GuildBook.New({ guilds = Store.Section("guilds"), history = Store.Section("history"),
    ignored = Store.Section("ignored") }, {
    now = time,
    selfId = function() return sync.id end,
    isSelf = function(key) return sync.chars[key] == true or key == myKey() end,
    key = Names.Key,
  })
  local me = myKey()
  if me ~= nil then -- this character joins the account's: what its alts kept about it goes
    sync.chars[me] = true
    book:Forget(me)
  end
  wire = SyncWire.New(codec(), math.random, Names.Key)
  engine = SyncEngine.New(book, sync, {
    now = GetTime,
    after = function(s, fn) C_Timer.After(s, Guard.Safe(fn)) end,
    random = math.random,
    send = function(kind, payload, target) enqueue(kind, payload, target, kind == "W") end,
    guild = function() return running and GuildSync.GuildKey() or nil end,
    myName = myName,
    keyOf = Names.Key,
    isMember = isMember,
    online = function(name) return not offline[name] end,
    shared = shared,
    apply = apply,
    onApplied = function(keys) notify(keys) end,
    ready = function() return rosterReady end,
  })
  C_ChatInfo.RegisterAddonMessagePrefix(PREFIX)
  local frame = CreateFrame("Frame")
  frame:RegisterEvent("CHAT_MSG_ADDON")
  frame:RegisterEvent("GUILD_ROSTER_UPDATE")
  frame:RegisterEvent("PLAYER_GUILD_UPDATE")
  frame:SetScript("OnEvent", onEvent)
  Store.OnChange(onStore)
  Guard.OnChange(onLock)
  if Store.Setting("guildSync") == true then
    start()
  else
    payWithdraw()
  end
end)

function GuildSync.Changed(keys) notify(keys) end
