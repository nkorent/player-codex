local _, ns = ...

-- GuildBook (TASK-058, 1.5.0; docs/superpowers/specs/2026-12-28-guild-sync-design.md "Guild notes on your
-- side", "History and Ignore", "Storage"): the notes guildmates share, kept apart from the player's own.
-- Pure (DR-003): Lua's own globals and bit only; the Store sections, the clock and the keys come in.
--   GuildBook.New(sections, opts) -> book  sections { guilds, history, ignored } (Store.Section's tables,
--       kept and changed in place); opts { now() -> seconds, selfId() -> id | nil, isSelf(key) -> boolean (any
--       character of the player's account), key(name) -> key | nil (Names.Key) }
--   GuildBook.Checksum(id, key, e) -> 16 hex  two 32-bit FNV-1a passes (seeds 2166136261 and 2538058380)
--       over id, key, status, comment, class, race, level and guild joined by "\31": the change's content,
--       never its counter, edit time or deliverer
--   The stored shapes:
--     guilds[guildKey] = { authors = { [id] = { name, chars = { [key] = true }, seen, lanes = {
--       open = { counter, notes = { [key] = entry } }, closed = { … } } } } }
--     entry = { name, status, comment, class, race, level, guild, counter, edited, via, sum[, hidden] } or a
--       tombstone { counter, gone = true }. hidden: the player ignored this change; still relayed (Delta),
--       never shown. The closed lane holds notes about guild members (only ever whispered).
--     history[guildKey][key] = { line, … } oldest first; line = { at, author, name, via, viaName, kind = "new" |
--       "rating" | "note" | "removed", status, comment, sum, counter, lane[, ignored] }
--     ignored = { members = { [key] = name }, ids = { [id] = the member's key }, changes = { [sum] = { at,
--       guildKey, key, author, name, player, lane, entry } } }
--   book:Select(guildKey | nil)  the guild the index, Status, Entries, Keys, Count and History read
--   book:Apply(guildKey, data, via[, viaName]) -> { [key] = true } | nil  a vetted DATA (SyncWire) delivered by via (a
--       key). nil for the player's own id, an ignored deliverer, author id or author name. Each entry not
--       about a character of the player's account and not an ignored change replaces the lane's entry for its key
--       when its counter is higher; a change of content against the author's previous entry in either lane
--       logs a line (a move between lanes logs none). The lane's known counter becomes data.to only when
--       data.from is at or below it. Caps: MAX_AUTHORS a guild and MAX_ENTRIES in all evict the author seen
--       longest ago; MAX_LINES a player and MAX_HISTORY in all drop the oldest lines
--   book:Digest(guildKey) -> { [id] = { open, closed } }
--   book:Delta(guildKey, id, lane, from[, exceptKey[, skip]]) -> data | nil  the lane's entries (hidden ones too)
--       and tombstones with a counter past from, exceptKey's and those skip(key) is true for left out; to = the
--       highest counter held past from (the left-out entries' included); nil when none
--   book:Status(key) -> status | nil  the selected guild's rating: all live entries alike give theirs, any
--       difference "neutral"; one table read, no allocation
--   book:Entries(key) -> { entry fields + author, authorName }  live, newest edit first
--   book:Keys() -> { key }, book:Count() -> n  the players with live entries in the selected guild
--   book:History(key) -> { line }  newest first (copies; ignored ones flagged)
--   book:IgnoreChange(key, sum), book:UndoChange(sum), book:IgnoredChanges() -> { { sum, at, key, name,
--       player, status } } newest first; MAX_IGNORED kept, the oldest lapse
--   book:IgnoreMember(key, name), book:Unignore(key), book:IgnoredMembers() -> { { key, name } } by name
--   book:Forget(key)  every entry, tombstone, history line and ignored change about key, in every guild, dropped
--       (a character of the account logging in for the first time: what reached its alts about it)
--   book:Authors(guildKey) -> { [id] = author }, book:DropAuthor(guildKey, id), book:Clear()
local GuildBook = {}
ns.GuildBook = GuildBook

local bxor, lshift, byte, concat, sort = bit.bxor, bit.lshift, string.byte, table.concat, table.sort
local format, tostring, pairs, next = string.format, tostring, pairs, next

GuildBook.MAX_AUTHORS, GuildBook.MAX_ENTRIES = 60, 20000
GuildBook.MAX_LINES, GuildBook.MAX_HISTORY = 50, 50000
GuildBook.MAX_IGNORED = 5000
local LANES = { "open", "closed" }
local TWO32 = 4294967296
local FIELDS = { "name", "status", "comment", "class", "race", "level", "guild" }

local function fnv(s, h)
  for i = 1, #s do
    h = bxor(h, byte(s, i)) % TWO32
    h = (lshift(h, 24) % TWO32 + h * 403) % TWO32 -- h * 16777619 (2^24 + 403), exact in doubles
  end
  return h
end

function GuildBook.Checksum(id, key, e)
  local level = e.level
  local s = concat({ id or "", key or "", e.status or "", e.comment or "", e.class or "", e.race or "",
    level ~= nil and tostring(level) or "", e.guild or "" }, "\31")
  return format("%08x%08x", fnv(s, 2166136261), fnv(s, 2538058380))
end

local Book = {}
Book.__index = Book

local function live(e) return e ~= nil and not e.gone end
local function shown(e) return e ~= nil and not e.gone and not e.hidden end

-- The index of the selected guild: index[key] = { status, n, positive, neutral, negative }.
local function indexAdd(self, key, status)
  local i = self.index[key]
  if i == nil then
    i = { n = 0, positive = 0, neutral = 0, negative = 0 }
    self.index[key] = i
  end
  if i.n == 0 then self.count = self.count + 1 end
  i.n = i.n + 1
  i[status] = (i[status] or 0) + 1
  local kinds = (i.positive > 0 and 1 or 0) + (i.neutral > 0 and 1 or 0) + (i.negative > 0 and 1 or 0)
  i.status = kinds > 1 and "neutral" or status
end

local function indexRemove(self, key, status)
  local i = self.index[key]
  if i == nil or i.n == 0 then return end
  i.n = i.n - 1
  i[status] = i[status] - 1
  if i.n == 0 then
    self.count = self.count - 1
    self.index[key] = nil
    return
  end
  local kinds = (i.positive > 0 and 1 or 0) + (i.neutral > 0 and 1 or 0) + (i.negative > 0 and 1 or 0)
  if kinds > 1 then
    i.status = "neutral"
  else
    i.status = i.positive > 0 and "positive" or i.negative > 0 and "negative" or "neutral"
  end
end

-- An entry stored in place of old under key (old may be nil), the index kept for the selected guild.
local function put(self, guildKey, lane, key, entry)
  local old = lane.notes[key]
  if self.selected == guildKey then
    if shown(old) then indexRemove(self, key, old.status) end
    if shown(entry) then indexAdd(self, key, entry.status) end
  end
  if old == nil and entry ~= nil then self.total = self.total + 1 end
  if old ~= nil and entry == nil then self.total = self.total - 1 end
  lane.notes[key] = entry
end

local function guildOf(self, guildKey, make)
  local g = self.guilds[guildKey]
  if g == nil and make then
    g = { authors = {} }
    self.guilds[guildKey] = g
  end
  return g
end

local function newAuthor()
  return { chars = {}, seen = 0, lanes = { open = { counter = 0, notes = {} }, closed = { counter = 0, notes = {} } } }
end

local function entriesOf(a)
  local n = 0
  for _, name in ipairs(LANES) do
    for _ in pairs(a.lanes[name].notes) do n = n + 1 end
  end
  return n
end

function Book:DropAuthor(guildKey, id)
  local g = guildOf(self, guildKey)
  local a = g and g.authors[id]
  if a == nil then return end
  for _, name in ipairs(LANES) do
    local lane = a.lanes[name]
    for key in pairs(lane.notes) do put(self, guildKey, lane, key, nil) end
  end
  g.authors[id] = nil
end

-- The author seen longest ago: in guildKey, or in every guild when guildKey is nil; never keep's id.
local function oldest(self, guildKey, keep)
  local bestG, bestId, bestSeen
  for gk, g in pairs(self.guilds) do
    if guildKey == nil or gk == guildKey then
      for id, a in pairs(g.authors) do
        if id ~= keep and (bestSeen == nil or a.seen < bestSeen) then bestG, bestId, bestSeen = gk, id, a.seen end
      end
    end
  end
  return bestG, bestId
end

local function linesOf(self, guildKey, key, make)
  local h = self.history[guildKey]
  if h == nil then
    if not make then return nil end
    h = {}
    self.history[guildKey] = h
  end
  local lines = h[key]
  if lines == nil and make then
    lines = {}
    h[key] = lines
  end
  return lines
end

-- MAX_HISTORY in all: past it, the oldest lines go until a tenth is free (one sort, rarely).
local function trimHistory(self)
  if self.lines <= GuildBook.MAX_HISTORY then return end
  local all = {}
  for gk, h in pairs(self.history) do
    for key, lines in pairs(h) do
      for i, l in ipairs(lines) do all[#all + 1] = { at = l.at, gk = gk, key = key, line = l, i = i } end
    end
  end
  sort(all, function(a, b) return a.at < b.at end)
  local drop = {}
  for i = 1, #all - math.floor(GuildBook.MAX_HISTORY * 0.9) do drop[all[i].line] = true end
  for _, h in pairs(self.history) do
    for key, lines in pairs(h) do
      local kept = {}
      for _, l in ipairs(lines) do if not drop[l] then kept[#kept + 1] = l end end
      if #kept == 0 then h[key] = nil else h[key] = kept end
    end
  end
  self.lines = 0
  for _, h in pairs(self.history) do
    for _, lines in pairs(h) do self.lines = self.lines + #lines end
  end
end

local function log(self, guildKey, key, line)
  local lines = linesOf(self, guildKey, key, true)
  lines[#lines + 1] = line
  self.lines = self.lines + 1
  if #lines > GuildBook.MAX_LINES then
    table.remove(lines, 1)
    self.lines = self.lines - 1
  end
  trimHistory(self)
end

-- The author's live entry for key in the lane other than laneName.
local function other(a, laneName, key)
  local o = a.lanes[laneName == "open" and "closed" or "open"].notes[key]
  if live(o) then return o end
  return nil
end

local function copyEntry(e, key)
  local out = { key = key }
  for _, f in ipairs(FIELDS) do out[f] = e[f] end
  out.counter, out.edited, out.via, out.sum = e.counter, e.edited, e.via, e.sum
  return out
end

function Book:Apply(guildKey, data, via, viaName)
  local ignored = self.ignored
  local id = data.author
  if id == self.opts.selfId() then return nil end
  if (via ~= nil and ignored.members[via]) or ignored.ids[id] then return nil end
  local nameKey = self.opts.key(data.name)
  if nameKey ~= nil and ignored.members[nameKey] then return nil end
  local g = guildOf(self, guildKey, true)
  local a = g.authors[id]
  if a == nil then
    a = newAuthor()
    g.authors[id] = a
    local count = 0
    for _ in pairs(g.authors) do count = count + 1 end
    if count > GuildBook.MAX_AUTHORS then
      local _, old = oldest(self, guildKey, id)
      self:DropAuthor(guildKey, old)
    end
  end
  a.name = data.name
  a.seen = self.opts.now()
  if via ~= nil and nameKey == via then a.chars[via] = true end
  local laneName = data.lane
  local lane = a.lanes[laneName]
  local isSelf = self.opts.isSelf
  local changed = {}
  local now = self.opts.now()

  for _, e in ipairs(data.notes) do
    local key = e.key
    if not isSelf(key) then
      local sum = GuildBook.Checksum(id, key, e)
      local cur = lane.notes[key]
      if not ignored.changes[sum] and (cur == nil or e.counter > cur.counter) then
        local stored = copyEntry(e, key)
        stored.key, stored.via, stored.sum = nil, via, sum
        local prev = live(cur) and cur or other(a, laneName, key)
        put(self, guildKey, lane, key, stored)
        changed[key] = true
        if prev == nil or prev.sum ~= sum then
          local kind = prev == nil and "new" or prev.status ~= e.status and "rating" or "note"
          log(self, guildKey, key, { at = now, author = id, name = data.name, via = via, viaName = viaName, kind = kind,
            status = e.status, comment = e.comment, sum = sum, counter = e.counter, lane = laneName })
        end
      end
    end
  end
  for key, counter in pairs(data.gone) do
    if not isSelf(key) then
      local cur = lane.notes[key]
      if cur == nil or counter > cur.counter then
        put(self, guildKey, lane, key, { counter = counter, gone = true })
        changed[key] = true
        if live(cur) and other(a, laneName, key) == nil then
          log(self, guildKey, key, { at = now, author = id, name = data.name, via = via, viaName = viaName, kind = "removed",
            counter = counter, lane = laneName })
        end
      end
    end
  end
  if data.from <= lane.counter and data.to > lane.counter then lane.counter = data.to end

  while self.total > GuildBook.MAX_ENTRIES do
    local gk, old = oldest(self, nil, id)
    if old == nil then break end
    self:DropAuthor(gk, old)
  end
  return changed
end

function Book:Digest(guildKey)
  local out = {}
  local g = guildOf(self, guildKey)
  if g == nil then return out end
  for id, a in pairs(g.authors) do out[id] = { open = a.lanes.open.counter, closed = a.lanes.closed.counter } end
  return out
end

function Book:Delta(guildKey, id, laneName, from, exceptKey, skip)
  local g = guildOf(self, guildKey)
  local a = g and g.authors[id]
  if a == nil then return nil end
  local lane = a.lanes[laneName]
  local notes, gone, to = {}, {}, nil
  for key, e in pairs(lane.notes) do
    if e.counter > from then
      -- to: the highest counter held past from, the excepted entry's too (it is never the recipient's)
      if to == nil or e.counter > to then to = e.counter end
      if key ~= exceptKey and not (skip and skip(key)) then
        if e.gone then
          gone[key] = e.counter
        else
          local out = copyEntry(e, key)
          out.via, out.sum = nil, nil
          notes[#notes + 1] = out
        end
      end
    end
  end
  if to == nil then return nil end
  -- Only what is held is claimed: entries this book never stored (about the player, or ignored on
  -- arrival) are not vouched for, so the recipient still asks others for them.
  return { author = id, name = a.name, lane = laneName, from = from, to = to, notes = notes, gone = gone }
end

function Book:Status(key)
  local i = self.index[key]
  return i and i.status
end

function Book:Count() return self.count end

function Book:Keys()
  local out = {}
  for key in pairs(self.index) do out[#out + 1] = key end
  sort(out)
  return out
end

function Book:Entries(key)
  local out = {}
  local g = self.selected and guildOf(self, self.selected)
  if g == nil then return out end
  for id, a in pairs(g.authors) do
    for _, name in ipairs(LANES) do
      local e = a.lanes[name].notes[key]
      if shown(e) then
        local c = copyEntry(e, key)
        c.author, c.authorName, c.lane = id, a.name, name
        out[#out + 1] = c
      end
    end
  end
  sort(out, function(x, y)
    if (x.edited or 0) ~= (y.edited or 0) then return (x.edited or 0) > (y.edited or 0) end
    return x.author < y.author
  end)
  return out
end

function Book:History(key)
  local out = {}
  local lines = self.selected and linesOf(self, self.selected, key)
  if lines == nil then return out end
  for i = #lines, 1, -1 do
    local c = {}
    for k, v in pairs(lines[i]) do c[k] = v end
    out[#out + 1] = c
  end
  return out
end

-- guildKey's line of key with sum, newest first.
local function lineWith(self, guildKey, key, sum)
  local lines = guildKey and linesOf(self, guildKey, key)
  if lines == nil then return nil end
  for i = #lines, 1, -1 do
    if lines[i].sum == sum then return lines[i] end
  end
  return nil
end

function Book:IgnoreChange(key, sum)
  local changes = self.ignored.changes
  if changes[sum] then return end
  local gk = self.selected
  local record = { at = self.opts.now(), guildKey = gk, key = key }
  local g = gk and guildOf(self, gk)
  if g then
    for id, a in pairs(g.authors) do
      for _, laneName in ipairs(LANES) do
        local lane = a.lanes[laneName]
        local e = lane.notes[key]
        if live(e) and e.sum == sum then
          record.author, record.name, record.player, record.lane = id, a.name, e.name, laneName
          record.entry = copyEntry(e, key)
          if not e.hidden then
            if self.selected == gk then indexRemove(self, key, e.status) end
            e.hidden = true
          end
        end
      end
    end
  end
  local line = lineWith(self, gk, key, sum)
  if line then
    line.ignored = true
    if record.entry == nil then
      record.author, record.name, record.lane = line.author, line.name, line.lane
      record.entry = { status = line.status, comment = line.comment, counter = line.counter, name = key }
    end
  end
  changes[sum] = record
  local n = 0
  for _ in pairs(changes) do n = n + 1 end
  while n > GuildBook.MAX_IGNORED do
    local oldSum, oldAt
    for s, r in pairs(changes) do
      if oldAt == nil or (r.at or 0) < oldAt then oldSum, oldAt = s, r.at or 0 end
    end
    changes[oldSum] = nil
    n = n - 1
  end
end

function Book:UndoChange(sum)
  local record = self.ignored.changes[sum]
  if record == nil then return end
  self.ignored.changes[sum] = nil
  local gk, key = record.guildKey, record.key
  local g = gk and guildOf(self, gk)
  if g and key then
    local restored = false
    for _, a in pairs(g.authors) do
      for _, laneName in ipairs(LANES) do
        local e = a.lanes[laneName].notes[key]
        if live(e) and e.sum == sum and e.hidden then
          e.hidden = nil
          if self.selected == gk then indexAdd(self, key, e.status) end
          restored = true
        end
      end
    end
    local entry = record.entry
    if not restored and record.author and entry and entry.status then
      local a = g.authors[record.author]
      if a == nil then
        a = newAuthor()
        a.name, a.seen = record.name, self.opts.now()
        g.authors[record.author] = a
      end
      local lane = a.lanes[record.lane or "open"]
      local cur = lane.notes[key]
      if cur == nil or (entry.counter or 0) > cur.counter then
        local stored = copyEntry(entry, key)
        stored.key, stored.sum = nil, sum
        stored.counter = entry.counter or 0
        put(self, gk, lane, key, stored)
      end
    end
  end
  local line = key and lineWith(self, gk, key, sum)
  if line then line.ignored = nil end
end

function Book:IgnoredChanges()
  local out = {}
  for sum, r in pairs(self.ignored.changes) do
    out[#out + 1] = { sum = sum, at = r.at, key = r.key, name = r.name, player = r.player or (r.entry and r.entry.name),
      status = r.entry and r.entry.status }
  end
  sort(out, function(a, b)
    if (a.at or 0) ~= (b.at or 0) then return (a.at or 0) > (b.at or 0) end
    return a.sum < b.sum
  end)
  return out
end

function Book:IgnoreMember(key, name)
  local ignored = self.ignored
  ignored.members[key] = name or key
  for gk, g in pairs(self.guilds) do
    for id, a in pairs(g.authors) do
      if a.chars[key] or self.opts.key(a.name) == key then
        ignored.ids[id] = key
        self:DropAuthor(gk, id)
        local h = self.history[gk]
        if h then
          for k, lines in pairs(h) do
            local kept = {}
            for _, l in ipairs(lines) do if l.author ~= id then kept[#kept + 1] = l end end
            self.lines = self.lines - (#lines - #kept)
            if #kept == 0 then h[k] = nil else h[k] = kept end
          end
        end
      end
    end
    for _, a in pairs(g.authors) do
      for _, laneName in ipairs(LANES) do
        local lane = a.lanes[laneName]
        local lowest
        for k, e in pairs(lane.notes) do
          if not e.gone and e.via == key then
            put(self, gk, lane, k, nil)
            if lowest == nil or e.counter < lowest then lowest = e.counter end
          end
        end
        if lowest ~= nil and lane.counter > lowest - 1 then lane.counter = lowest - 1 end
      end
    end
    local h = self.history[gk]
    if h then
      for k, lines in pairs(h) do
        local kept = {}
        for _, l in ipairs(lines) do if l.via ~= key then kept[#kept + 1] = l end end
        self.lines = self.lines - (#lines - #kept)
        if #kept == 0 then h[k] = nil else h[k] = kept end
      end
    end
  end
end

function Book:Unignore(key)
  local ignored = self.ignored
  ignored.members[key] = nil
  for id, by in pairs(ignored.ids) do
    if by == key then ignored.ids[id] = nil end
  end
end

function Book:IgnoredMembers()
  local out = {}
  for key, name in pairs(self.ignored.members) do
    out[#out + 1] = { key = key, name = type(name) == "string" and name or key }
  end
  sort(out, function(a, b) return a.name < b.name end)
  return out
end

function Book:Authors(guildKey)
  local g = guildOf(self, guildKey)
  return g and g.authors or {}
end

function Book:Select(guildKey)
  self.selected = guildKey
  self.index, self.count = {}, 0
  local g = guildKey and guildOf(self, guildKey)
  if g == nil then return end
  for _, a in pairs(g.authors) do
    for _, laneName in ipairs(LANES) do
      for key, e in pairs(a.lanes[laneName].notes) do
        if shown(e) then indexAdd(self, key, e.status) end
      end
    end
  end
end

function Book:Forget(key)
  for gk, g in pairs(self.guilds) do
    for _, a in pairs(g.authors) do
      for _, laneName in ipairs(LANES) do
        local lane = a.lanes[laneName]
        if lane.notes[key] ~= nil then put(self, gk, lane, key, nil) end
      end
    end
  end
  for _, h in pairs(self.history) do
    local lines = h[key]
    if lines ~= nil then
      self.lines = self.lines - #lines
      h[key] = nil
    end
  end
  local changes = self.ignored.changes
  for sum, c in pairs(changes) do
    if type(c) == "table" and c.key == key then changes[sum] = nil end
  end
end

function Book:Clear()
  for k in pairs(self.guilds) do self.guilds[k] = nil end
  for k in pairs(self.history) do self.history[k] = nil end
  self.index, self.count, self.total, self.lines = {}, 0, 0, 0
end

function GuildBook.New(sections, opts)
  local self = setmetatable({ guilds = sections.guilds, history = sections.history, ignored = sections.ignored,
    opts = opts, index = {}, count = 0, total = 0, lines = 0 }, Book)
  for _, g in pairs(self.guilds) do
    if type(g) == "table" and type(g.authors) == "table" then
      for _, a in pairs(g.authors) do self.total = self.total + entriesOf(a) end
    end
  end
  for _, h in pairs(self.history) do
    for _, lines in pairs(h) do self.lines = self.lines + #lines end
  end
  return self
end
