local _, ns = ...

-- SyncEngine (TASK-058, 1.5.0; docs/superpowers/specs/2026-12-28-guild-sync-design.md "The protocol"): what
-- the guild sync sends and when. Pure (DR-003): the clock, timers, random source, sending and the game's
-- answers come in as opts; GuildBook keeps the guild's notes, Store's sync section the player's own.
--   SyncEngine.New(book, sync, opts) -> engine  opts: now(), after(seconds, fn), random(a, b), send(kind,
--       payload, target) (target nil: the guild channel; else a whisper to that character), guild() ->
--       guildKey | nil, myName() -> the character's name, keyOf(name) -> key, isMember(key) -> bool,
--       online(name) -> bool, shared() -> { [key] = note } (the player's notes marked Share with guild),
--       apply(guildKey, data, viaKey, sender) optional (else book:Apply), onApplied(changed) optional, ready()
--       optional: false while the guild roster is unknown, when nothing of the player's own is published
--   sync = { id, counter, own, gone, closed = { counter, own, gone } }  the open lane (notes about players
--       outside the guild) and the closed lane (notes about guild members, only ever whispered): own[key] =
--       { counter, sum } published, gone[key] = counter withdrawn
--   engine:Start()  an id (8 letters) once; the guild selected; own changes reconciled; a HELLO after
--       HELLO_DELAY (10-20 s)
--   engine:Stop()  everything pending dropped; one WITHDRAW; nothing more until Start
--   engine:Hello()  a HELLO now: { me = id, digest = the book's counters and the player's own }
--   engine:OwnChanged()  DEBOUNCE (2 s) after the last call: the newest MAX_SHARED (500) shared notes are
--       published, each in its lane (closed when its player is a guild member), each change raising its
--       lane's counter; a note that moved leaves a tombstone in the old lane, one no longer shared a
--       tombstone. Open changes go to the guild; closed ones are whispered to each guildmate heard this
--       session who is online, each copy without the note about its recipient
--   engine:RosterChanged()  at most once in ROSTER_EVERY (60) s (a later call runs when the minute ends):
--       the guild selected again, own changes reconciled (lanes follow membership), and authors dropped
--       when every character they were heard from has left the guild
--   engine:Receive(kind, payload, sender)  a vetted payload (SyncWire) and the character that sent it:
--     H  for each author we hold past their digest: the open lane answered on the guild channel after
--        OWN_DELAY (0-1 s) for our own notes or ANSWER_DELAY (2-6 s), cancelled once DATA from others has
--        covered the same range; the closed lane after the same delay, cancelled by an OFFER for that
--        recipient and author reaching our counter, else our OFFER then the closed DATA whispered to the
--        sender without the note about them. Authors their digest has past ours bring a HELLO after
--        BEHIND_DELAY (5-15 s) if we are still behind then
--     D  under our id: a forged entry (one that would win over ours) brings self-heal: the lane's counter
--        past everything seen, every own entry stamped with it, the whole lane sent again. Otherwise the
--        book takes it (opts.apply), and it extends the coverage of our pending answers for that author
--     O  cancels our closed answer it covers; W drops the author
--   Delays are drawn in tenths of a second. Large deltas go as several DATA with contiguous ranges, each within SPLIT_BYTES (12000) of comments
--   plus 64 a note, so each fits the wire's 64 chunks.
local SyncEngine = {}
ns.SyncEngine = SyncEngine

local sort, pairs, ipairs = table.sort, pairs, ipairs

SyncEngine.HELLO_DELAY, SyncEngine.OWN_DELAY = { 10, 20 }, { 0, 1 }
SyncEngine.ANSWER_DELAY, SyncEngine.BEHIND_DELAY = { 2, 6 }, { 5, 15 }
SyncEngine.DEBOUNCE, SyncEngine.ROSTER_EVERY = 2, 60
SyncEngine.MAX_SHARED, SyncEngine.SPLIT_BYTES = 500, 12000
local FIELDS = { "name", "status", "comment", "class", "race", "level", "guild" }

local Engine = {}
Engine.__index = Engine

-- A random delay within range, in tenths of a second: answers from several members spread out.
local function delay(self, range)
  return self.opts.random(range[1] * 10, range[2] * 10) / 10
end

local function laneOf(self, name)
  return name == "closed" and self.sync.closed or self.sync
end

-- A job runs fn after s seconds unless cancelled or the engine stopped (or restarted) meanwhile.
local function later(self, s, fn)
  local job = { cancelled = false }
  local run = self.run
  self.opts.after(s, function()
    if job.cancelled or self.run ~= run or not self.running then return end
    fn(job)
  end)
  return job
end

-- data cut into pieces with contiguous ranges, each within SPLIT_BYTES (comments + 64 a note).
local function split(data)
  local items = {}
  for _, e in ipairs(data.notes) do items[#items + 1] = { counter = e.counter, note = e, size = #(e.comment or "") + 64 } end
  for key, c in pairs(data.gone) do items[#items + 1] = { counter = c, key = key, size = 64 } end
  sort(items, function(a, b)
    if a.counter ~= b.counter then return a.counter < b.counter end
    return (a.key or a.note.key) < (b.key or b.note.key)
  end)
  local out, cur, size = {}, nil, 0
  local function close(to)
    cur.to = to
    out[#out + 1] = cur
  end
  for i, it in ipairs(items) do
    if cur ~= nil and size + it.size > SyncEngine.SPLIT_BYTES and items[i - 1].counter < it.counter then
      close(items[i - 1].counter)
      cur = nil
    end
    if cur == nil then
      cur = { author = data.author, name = data.name, lane = data.lane, from = out[#out] and out[#out].to or data.from,
        notes = {}, gone = {} }
      size = 0
    end
    if it.note then cur.notes[#cur.notes + 1] = it.note else cur.gone[it.key] = it.counter end
    size = size + it.size
  end
  if cur ~= nil then close(data.to) end
  if #out == 0 then out[1] = data end
  return out
end

local function sendData(self, data, target)
  for _, piece in ipairs(split(data)) do self.opts.send("D", piece, target) end
end

-- The player's own lane as a DATA past from (exceptKey's note left out, its counter still counted).
local function ownDelta(self, laneName, from, exceptKey)
  local lane = laneOf(self, laneName)
  local shared = self.opts.shared()
  local notes, gone, to = {}, {}, nil
  for key, p in pairs(lane.own) do
    local note = shared[key]
    if p.counter > from and note ~= nil then
      if to == nil or p.counter > to then to = p.counter end
      if key ~= exceptKey then
        local e = { key = key, counter = p.counter, edited = note.updated }
        for _, f in ipairs(FIELDS) do e[f] = note[f] end
        if e.comment == "" then e.comment = nil end
        notes[#notes + 1] = e
      end
    end
  end
  for key, c in pairs(lane.gone) do
    if c > from then
      if to == nil or c > to then to = c end
      if key ~= exceptKey then gone[key] = c end
    end
  end
  if to == nil then return nil end
  return { author = self.sync.id, name = self.opts.myName(), lane = laneName, from = from, to = to, notes = notes,
    gone = gone }
end

-- Another author's lane is relayed without, in the open lane, any note about a current guild member: the
-- guild channel would carry it to that member (the author's client moves it to the closed lane).
local function delta(self, id, laneName, from, exceptKey)
  if id == self.sync.id then return ownDelta(self, laneName, from, exceptKey) end
  local g = self.opts.guild()
  return g and self.book:Delta(g, id, laneName, from, exceptKey, laneName == "open" and self.opts.isMember or nil)
end

-- Every author we know, with our counters: the book's and our own.
local function digest(self)
  local g = self.opts.guild()
  local out = g and self.book:Digest(g) or {}
  out[self.sync.id] = { open = self.sync.counter, closed = self.sync.closed.counter }
  return out
end

-- The closed lane's change past from whispered to each online guildmate heard this session.
local function pushClosed(self, from)
  for name in pairs(self.peers) do
    local key = self.opts.keyOf(name)
    if self.opts.online(name) and key ~= nil and self.opts.isMember(key) then
      local d = ownDelta(self, "closed", from, key)
      if d then sendData(self, d, name) end
    end
  end
end

local function reconcile(self)
  if not self.running or self.opts.guild() == nil then return end
  if self.opts.ready and not self.opts.ready() then return end -- the roster unknown: a member would read as none
  local sync, opts = self.sync, self.opts
  local list = {}
  for key, note in pairs(opts.shared()) do list[#list + 1] = { key = key, note = note } end
  sort(list, function(a, b)
    local ua, ub = a.note.updated or 0, b.note.updated or 0
    if ua ~= ub then return ua > ub end
    return a.key < b.key
  end)
  local want = {}
  for i = 1, math.min(#list, SyncEngine.MAX_SHARED) do
    local key = list[i].key
    want[key] = opts.isMember(key) and "closed" or "open"
  end
  local before = { open = sync.counter, closed = sync.closed.counter }
  local changed = {}
  local function bump(laneName)
    local lane = laneOf(self, laneName)
    lane.counter = lane.counter + 1
    changed[laneName] = true
    return lane.counter
  end
  local shared = opts.shared()
  for key, laneName in pairs(want) do
    local lane = laneOf(self, laneName)
    local sum = ns.GuildBook.Checksum(sync.id, key, shared[key])
    local p = lane.own[key]
    if p == nil or p.sum ~= sum then
      lane.own[key] = { counter = bump(laneName), sum = sum }
      lane.gone[key] = nil
    end
  end
  for _, laneName in ipairs({ "open", "closed" }) do
    local lane = laneOf(self, laneName)
    for key in pairs(lane.own) do
      if want[key] ~= laneName then
        lane.own[key] = nil
        lane.gone[key] = bump(laneName)
      end
    end
  end
  if changed.open then
    local d = ownDelta(self, "open", before.open)
    if d then sendData(self, d) end
  end
  if changed.closed then pushClosed(self, before.closed) end
end

function Engine:OwnChanged()
  if not self.running then return end
  self.ownSerial = self.ownSerial + 1
  local mine = self.ownSerial
  later(self, SyncEngine.DEBOUNCE, function()
    if self.ownSerial == mine then reconcile(self) end
  end)
end

local function roster(self)
  self.lastRoster = self.opts.now()
  self.book:Select(self.opts.guild())
  reconcile(self)
  local g = self.opts.guild()
  if g == nil then return end
  for id, a in pairs(self.book:Authors(g)) do
    local any, stays = false, false
    for key in pairs(a.chars) do
      any = true
      if self.opts.isMember(key) then stays = true end
    end
    if any and not stays then self.book:DropAuthor(g, id) end
  end
end

function Engine:RosterChanged()
  if not self.running then return end
  local now = self.opts.now()
  if self.lastRoster == nil or now - self.lastRoster >= SyncEngine.ROSTER_EVERY then
    roster(self)
    return
  end
  if self.rosterPending then return end
  self.rosterPending = true
  later(self, self.lastRoster + SyncEngine.ROSTER_EVERY - now, function()
    self.rosterPending = false
    roster(self)
  end)
end

function Engine:Hello()
  if not self.running or self.opts.guild() == nil then return end
  self.opts.send("H", { me = self.sync.id, digest = digest(self) })
end

local LETTERS = "abcdefghijklmnopqrstuvwxyz"

function Engine:Start()
  local sync = self.sync
  if type(sync.id) ~= "string" then
    local id = {}
    for i = 1, 8 do
      local n = self.opts.random(1, 26)
      id[i] = LETTERS:sub(n, n)
    end
    sync.id = table.concat(id)
  end
  self.run = self.run + 1
  self.running = true
  self.answers, self.peers, self.behind = {}, {}, nil
  self.book:Select(self.opts.guild())
  self:OwnChanged()
  later(self, delay(self, SyncEngine.HELLO_DELAY), function() self:Hello() end)
end

function Engine:Stop()
  if not self.running then return end
  self.running = false
  self.run = self.run + 1
  self.answers = {}
  if self.sync.id then self.opts.send("W", { author = self.sync.id }) end
end

-- A HELLO's answers: per author and lane, what we hold past their digest.
local function answerHello(self, h, sender)
  local mine = digest(self)
  local senderKey = self.opts.keyOf(sender)
  local behind = false
  for id, c in pairs(mine) do
    local theirs = h.digest[id] or { open = 0, closed = 0 }
    local wait = delay(self, id == self.sync.id and SyncEngine.OWN_DELAY or SyncEngine.ANSWER_DELAY)
    if c.open > theirs.open then
      local key = "open:" .. id
      local job = self.answers[key]
      if job == nil or job.cancelled or theirs.open < job.covered then
        local j
        j = later(self, wait, function()
          if self.answers[key] == j then self.answers[key] = nil end
          local d = delta(self, id, "open", j.from)
          if d then sendData(self, d) end
        end)
        j.from, j.covered, j.to, j.author = theirs.open, theirs.open, c.open, id
        if job then job.cancelled = true end
        self.answers[key] = j
      end
    end
    if c.closed > theirs.closed and senderKey ~= nil then
      local key = "closed:" .. id .. ":" .. sender
      if self.answers[key] then self.answers[key].cancelled = true end
      local j
      j = later(self, wait, function()
        if self.answers[key] == j then self.answers[key] = nil end
        local d = delta(self, id, "closed", j.from, senderKey)
        if d == nil then return end
        self.opts.send("O", { to = sender, author = id, closed = d.to })
        sendData(self, d, sender)
      end)
      j.from, j.to = theirs.closed, c.closed
      self.answers[key] = j
    end
  end
  for id, c in pairs(h.digest) do
    if id ~= self.sync.id then
      local have = mine[id] or { open = 0, closed = 0 }
      if c.open > have.open or c.closed > have.closed then behind = true end
    end
  end
  if behind and not self.behind then
    local wanted = h.digest
    self.behind = later(self, delay(self, SyncEngine.BEHIND_DELAY), function()
      self.behind = nil
      local now = digest(self)
      for id, c in pairs(wanted) do
        local have = now[id] or { open = 0, closed = 0 }
        if id ~= self.sync.id and (c.open > have.open or c.closed > have.closed) then
          self:Hello()
          return
        end
      end
    end)
  end
end

-- An entry under our id would win over what we published: past our counter, or at least our counter for
-- its key with other content, or a note we withdrew (or never had) at or past the withdrawal.
local function forgedEntry(lane, key, counter, sum)
  if counter > lane.counter then return true end
  local p = lane.own[key]
  if p ~= nil then return counter >= p.counter and (sum ~= p.sum or counter ~= p.counter) end
  local g = lane.gone[key]
  return g == nil or counter >= g
end

-- A tombstone under our id would win over a note we still publish.
local function forgedGone(lane, key, counter)
  if counter > lane.counter then return true end
  local p = lane.own[key]
  return p ~= nil and counter >= p.counter
end

-- A DATA under our own id: heal when it carries anything that would win over what we published. The lane's
-- notes and tombstones are stamped again past everything seen, one counter each (so the lane still splits),
-- and the whole lane goes out again.
local function checkOwn(self, d)
  local lane = laneOf(self, d.lane)
  local forged, top = false, d.to
  for _, e in ipairs(d.notes) do
    if e.counter > top then top = e.counter end
    if forgedEntry(lane, e.key, e.counter, ns.GuildBook.Checksum(self.sync.id, e.key, e)) then forged = true end
  end
  for key, c in pairs(d.gone) do
    if forgedGone(lane, key, c) then forged = true end
  end
  if not forged then return end
  local stamp = math.max(lane.counter, top)
  local keys = {}
  for key in pairs(lane.own) do keys[#keys + 1] = key end
  for key in pairs(lane.gone) do keys[#keys + 1] = key end
  sort(keys)
  for _, key in ipairs(keys) do
    stamp = stamp + 1
    if lane.own[key] then lane.own[key].counter = stamp else lane.gone[key] = stamp end
  end
  lane.counter = math.max(stamp, math.max(lane.counter, top) + 1)
  if d.lane == "open" then
    local full = ownDelta(self, "open", 0)
    if full then sendData(self, full) end
  else
    pushClosed(self, 0)
  end
end

function Engine:Receive(kind, payload, sender)
  if not self.running then return end
  local g = self.opts.guild()
  if g == nil or type(sender) ~= "string" then return end
  self.peers[sender] = true
  if kind == "H" then
    answerHello(self, payload, sender)
  elseif kind == "D" then
    if payload.author == self.sync.id then return checkOwn(self, payload) end
    local via = self.opts.keyOf(sender)
    local changed
    if self.opts.apply then
      changed = self.opts.apply(g, payload, via, sender)
    else
      changed = self.book:Apply(g, payload, via, sender)
      if self.opts.onApplied and changed then self.opts.onApplied(changed) end
    end
    if payload.lane == "open" then
      local job = self.answers["open:" .. payload.author]
      if job and payload.from <= job.covered and payload.to > job.covered then
        job.covered = payload.to
        if job.covered >= job.to then job.cancelled = true end
      end
    end
  elseif kind == "O" then
    local job = self.answers["closed:" .. payload.author .. ":" .. payload.to]
    if job and payload.closed >= job.to then job.cancelled = true end
  elseif kind == "W" then
    self.book:DropAuthor(g, payload.author)
    if self.opts.onApplied then self.opts.onApplied(nil) end
  end
end

function SyncEngine.New(book, sync, opts)
  return setmetatable({ book = book, sync = sync, opts = opts, running = false, run = 0, ownSerial = 0,
    answers = {}, peers = {} }, Engine)
end
