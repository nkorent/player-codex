local _, ns = ...

-- SyncWire (TASK-058, 1.5.0; docs/superpowers/specs/2026-12-28-guild-sync-design.md "The protocol",
-- "Hostile input"): the guild sync's payloads to addon-message texts and back. Pure (DR-003): the codec
-- (C_EncodingUtil's SerializeCBOR, DeserializeCBOR, CompressString, DecompressString), the random source
-- and the name keys (Names.Key) come in.
--   SyncWire.New(codec, random, keyOf) -> wire  codec { serialize, deserialize, compress, decompress } (each
--       may raise or give nil: a failure drops the transfer); random(a, b) -> whole; keyOf(name) -> key | nil
--   wire:Encode(kind, payload) -> { text } | nil  kind "H" (HELLO), "D" (DATA), "O" (OFFER), "W" (WITHDRAW).
--       compress(serialize(payload)), escaped so no NUL goes out (0x01 -> 0x01 0x01, 0x00 -> 0x01 0x02), cut
--       into chunks of at most MAX_MESSAGE (255) bytes, each "1" .. kind .. id (4 lower-case letters) ..
--       char(32 + i) .. char(32 + n) .. its escaped piece; nil past MAX_CHUNKS (64) or on a codec failure
--   wire:Receive(sender, text, now) -> kind, payload | nil  per sender at most MAX_FLIGHT (2) transfers (a
--       third drops the one heard from longest ago), each dropped TIMEOUT (30) s after its last chunk; an
--       unknown version or kind, a bad id, chunk or count, a count that changes, a repeated chunk, a bad
--       escape or a NUL drops it. Whole: unescaped, decompressed (at most MAX_PLAIN, 512 KB), deserialized,
--       then Vet. Never raises
--   SyncWire.Vet(kind, t, keyOf) -> clean copy | nil  field by field, unknown fields refused:
--     H { me = id, digest = { [id] = { open, closed } } }  at most 61 authors (60 guildmates and the sender)
--     D { author = id, name, lane = "open" | "closed", from, to, notes = { entry }, gone = { [key] = counter } }
--       from < to; at most 500 notes and 500 tombstones; every counter in (from, to]
--       entry { key, name, status, comment?, class?, race?, level?, guild?, counter, edited? }  key = keyOf(name)
--     O { to = name, author = id, closed = counter }
--     W { author = id }
--     id: 8 lower-case letters; counters whole, 0..2^31; texts within LIMITS (bytes), not empty
local SyncWire = {}
ns.SyncWire = SyncWire

local byte, char, concat, floor = string.byte, string.char, table.concat, math.floor
local pcall, type, pairs, next = pcall, type, pairs, next

SyncWire.VERSION = "1"
SyncWire.MAX_MESSAGE, SyncWire.MAX_CHUNKS, SyncWire.MAX_FLIGHT = 255, 64, 2
SyncWire.TIMEOUT, SyncWire.MAX_PLAIN = 30, 512 * 1024
SyncWire.MAX_NOTES, SyncWire.MAX_AUTHORS = 500, 61 -- a digest: 60 guildmates and the sender
local HEADER = 8
local KINDS = { H = true, D = true, O = true, W = true }
local LIMITS = { name = 64, class = 32, race = 64, guild = 64, comment = 4000, key = 130, target = 129 }
local STATUSES = { positive = true, neutral = true, negative = true }
local MAX_COUNTER = 2 ^ 31

---------------------------------------------------------------------------
-- Vetting
---------------------------------------------------------------------------
local function isId(v) return type(v) == "string" and #v == 8 and v:find("^%l+$") ~= nil end

local function whole(v, lo, hi)
  return type(v) == "number" and v == v and v % 1 == 0 and v >= lo and v <= hi
end

local function text(v, max)
  return type(v) == "string" and v ~= "" and #v <= max
end

local function only(t, allowed)
  for k in pairs(t) do
    if not allowed[k] then return false end
  end
  return true
end

-- t's values at 1..n with nothing else, or nil.
local function list(t, max)
  if type(t) ~= "table" then return nil end
  local n = 0
  for _ in pairs(t) do n = n + 1 end
  if n > max then return nil end
  for i = 1, n do
    if t[i] == nil then return nil end
  end
  return n
end

local ENTRY = { key = true, name = true, status = true, comment = true, class = true, race = true, level = true,
  guild = true, counter = true, edited = true }
local OPTIONAL = { "class", "race", "guild" }

local function vetEntry(e, from, to, keyOf)
  if type(e) ~= "table" or not only(e, ENTRY) then return nil end
  if not text(e.name, LIMITS.name) or type(e.key) ~= "string" or keyOf(e.name) ~= e.key then return nil end
  if not STATUSES[e.status] then return nil end
  if not whole(e.counter, from + 1, to) then return nil end
  local out = { key = e.key, name = e.name, status = e.status, counter = e.counter }
  if e.comment ~= nil then
    if type(e.comment) ~= "string" or #e.comment > LIMITS.comment then return nil end
    out.comment = e.comment
  end
  for _, f in ipairs(OPTIONAL) do
    if e[f] ~= nil then
      if not text(e[f], LIMITS[f]) then return nil end
      out[f] = e[f]
    end
  end
  if e.level ~= nil then
    if not whole(e.level, 1, MAX_COUNTER) then return nil end
    out.level = e.level
  end
  if e.edited ~= nil then
    local v = e.edited
    if type(v) ~= "number" or v ~= v or v < 0 or v == math.huge then return nil end
    out.edited = v
  end
  return out
end

local DATA = { author = true, name = true, lane = true, from = true, to = true, notes = true, gone = true }
local LANES = { open = true, closed = true }

local VET = {}
function VET.D(t, keyOf)
  if not only(t, DATA) or not isId(t.author) or not text(t.name, LIMITS.name) or not LANES[t.lane] then return nil end
  local from, to = t.from, t.to
  if not whole(from, 0, MAX_COUNTER) or not whole(to, 0, MAX_COUNTER) or from >= to then return nil end
  local n = list(t.notes, SyncWire.MAX_NOTES)
  if n == nil or type(t.gone) ~= "table" then return nil end
  local notes = {}
  for i = 1, n do
    local e = vetEntry(t.notes[i], from, to, keyOf)
    if e == nil then return nil end
    notes[i] = e
  end
  local gone, count = {}, 0
  for k, c in pairs(t.gone) do
    count = count + 1
    if count > SyncWire.MAX_NOTES or not text(k, LIMITS.key) or not whole(c, from + 1, to) then return nil end
    gone[k] = c
  end
  return { author = t.author, name = t.name, lane = t.lane, from = from, to = to, notes = notes, gone = gone }
end

local HELLO, COUNTS = { me = true, digest = true }, { open = true, closed = true }
function VET.H(t)
  if not only(t, HELLO) or not isId(t.me) or type(t.digest) ~= "table" then return nil end
  local digest, count = {}, 0
  for id, c in pairs(t.digest) do
    count = count + 1
    if count > SyncWire.MAX_AUTHORS or not isId(id) or type(c) ~= "table" or not only(c, COUNTS) then return nil end
    if not whole(c.open, 0, MAX_COUNTER) or not whole(c.closed, 0, MAX_COUNTER) then return nil end
    digest[id] = { open = c.open, closed = c.closed }
  end
  return { me = t.me, digest = digest }
end

local OFFER = { to = true, author = true, closed = true }
function VET.O(t)
  if not only(t, OFFER) or not text(t.to, LIMITS.target) or not isId(t.author) then return nil end
  if not whole(t.closed, 0, MAX_COUNTER) then return nil end
  return { to = t.to, author = t.author, closed = t.closed }
end

local WITHDRAW = { author = true }
function VET.W(t)
  if not only(t, WITHDRAW) or not isId(t.author) then return nil end
  return { author = t.author }
end

function SyncWire.Vet(kind, t, keyOf)
  local vet = VET[kind]
  if vet == nil or type(t) ~= "table" then return nil end
  return vet(t, keyOf)
end

---------------------------------------------------------------------------
-- Chunks
---------------------------------------------------------------------------
local ESCAPE = { ["\0"] = "\1\2", ["\1"] = "\1\1" }

local Wire = {}
Wire.__index = Wire

function Wire:Encode(kind, payload)
  if not KINDS[kind] then return nil end
  local codec = self.codec
  local ok, bytes = pcall(function() return codec.compress(codec.serialize(payload)) end)
  if not ok or type(bytes) ~= "string" then return nil end
  local room = SyncWire.MAX_MESSAGE - HEADER
  local pieces, piece, size = {}, {}, 0
  for i = 1, #bytes do
    local c = bytes:sub(i, i)
    local out = ESCAPE[c] or c
    if size + #out > room then
      pieces[#pieces + 1] = concat(piece)
      piece, size = {}, 0
    end
    piece[#piece + 1] = out
    size = size + #out
  end
  if size > 0 then pieces[#pieces + 1] = concat(piece) end
  local n = #pieces
  if n == 0 or n > SyncWire.MAX_CHUNKS then return nil end
  local random = self.random
  local id = char(random(97, 122), random(97, 122), random(97, 122), random(97, 122))
  local texts = {}
  for i = 1, n do texts[i] = SyncWire.VERSION .. kind .. id .. char(32 + i, 32 + n) .. pieces[i] end
  return texts
end

-- The escaped body back to bytes, or nil for a bare escape or a NUL.
local function unescape(s)
  local out, i, len = {}, 1, #s
  while i <= len do
    local b = byte(s, i)
    if b == 0 then return nil end
    if b == 1 then
      local nx = byte(s, i + 1)
      if nx == 1 then out[#out + 1] = "\1" elseif nx == 2 then out[#out + 1] = "\0" else return nil end
      i = i + 2
    else
      local j = s:find("[%z\1]", i)
      j = j and j - 1 or len
      out[#out + 1] = s:sub(i, j)
      i = j + 1
    end
  end
  return concat(out)
end

local function sweep(self, now)
  for sender, flows in pairs(self.flows) do
    for id, t in pairs(flows) do
      if now - t.last > SyncWire.TIMEOUT then flows[id] = nil end
    end
    if next(flows) == nil then self.flows[sender] = nil end
  end
end

local function finish(self, kind, body)
  local raw = unescape(body)
  if raw == nil then return nil end
  local codec = self.codec
  local ok, plain = pcall(codec.decompress, raw)
  if not ok or type(plain) ~= "string" or #plain > SyncWire.MAX_PLAIN then return nil end
  local ok2, t = pcall(codec.deserialize, plain)
  if not ok2 then return nil end
  local clean = SyncWire.Vet(kind, t, self.keyOf)
  if clean == nil then return nil end
  return kind, clean
end

function Wire:Receive(sender, text, now)
  if type(sender) ~= "string" or type(text) ~= "string" or type(now) ~= "number" then return nil end
  sweep(self, now)
  if #text <= HEADER or text:sub(1, 1) ~= SyncWire.VERSION then return nil end
  local kind, id = text:sub(2, 2), text:sub(3, 6)
  if not KINDS[kind] or not id:find("^%l%l%l%l$") then return nil end
  local i, n = byte(text, 7) - 32, byte(text, 8) - 32
  if n < 1 or n > SyncWire.MAX_CHUNKS or i < 1 or i > n then return nil end
  local flows = self.flows[sender]
  if flows == nil then
    flows = {}
    self.flows[sender] = flows
  end
  local t = flows[id]
  if t ~= nil and (t.kind ~= kind or t.n ~= n or t.parts[i] ~= nil) then
    flows[id] = nil
    return nil
  end
  if t == nil then
    local count, oldestId, oldestLast = 0, nil, nil
    for fid, f in pairs(flows) do
      count = count + 1
      if oldestLast == nil or f.last < oldestLast then oldestId, oldestLast = fid, f.last end
    end
    if count >= SyncWire.MAX_FLIGHT then flows[oldestId] = nil end
    t = { kind = kind, n = n, parts = {}, got = 0, last = now }
    flows[id] = t
  end
  t.parts[i] = text:sub(HEADER + 1)
  t.got = t.got + 1
  t.last = now
  if t.got < n then return nil end
  flows[id] = nil
  if next(flows) == nil then self.flows[sender] = nil end
  return finish(self, kind, concat(t.parts))
end

function SyncWire.New(codec, random, keyOf)
  return setmetatable({ codec = codec, random = random, keyOf = keyOf, flows = {} }, Wire)
end
