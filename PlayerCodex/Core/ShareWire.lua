local _, ns = ...

-- ShareWire (TASK-053, 1.3.0; docs/superpowers/specs/2026-12-08-share-notes-design.md "The wire"): the
-- messages a share sends, pure (DR-003): no WoW API, no global but Lua's own.
--   A message: "1\t<TYPE>\t<id>\t<fields>" (version "1"; id 6 lower-case letters), at most
--   MAX_MESSAGE (255) bytes, an addon message's limit. The fields are Escape'd and tab-separated.
--   The types and their field counts:
--     OFFER count | ACCEPT | DECLINE | CANCEL | END total
--     NOTE n total name status class race level guild comment   (class, race, guild, comment may be
--       empty; level a whole number or empty). The receiver keys the player from the name itself.
--     PART n i k slice   a NOTE's escaped fields too long for one message, cut into k slices on
--       UTF-8 character bounds; the slice is the rest of the message, verbatim
--   ShareWire.Escape(s), Unescape(s)  \ -> \\, tab -> \t, newline -> \n, and back
--   ShareWire.Encode(type, id, ...) -> text | nil  nil when it would pass MAX_MESSAGE
--   ShareWire.Decode(text) -> { type, id, fields } | nil  nil for another version, an unknown type,
--       a bad id or the wrong number of fields
--   ShareWire.NoteMessages(id, n, total, note) -> { text, ... }  one NOTE, or the PARTs
--   ShareWire.Assembler(id, most) -> a  most = the offer's count. A copy can hold fewer notes (the
--       note about its recipient is left out): its notes say its own total, at most most, the same
--       in every note
--     a:Add(msg) -> note | nil | false  a decoded NOTE or PART of this id: the note once whole
--       ({ name, status, class, race, level, guild, comment }, empty texts and level dropped), nil
--       while parts are missing (a repeated part changes nothing), false when the transfer is broken
--       (another id, a total past most or unlike the first note's, a number past the total, a part
--       past its count, a second note n, a bad note); after false every Add is false
--     a:Total() -> total | nil  the copy's total, once a note said it
--     a:Done() -> bool  every note of the total has arrived
--   ShareWire.NewId() -> 6 lower-case letters
local ShareWire = {}
ns.ShareWire = ShareWire

ShareWire.VERSION = "1"
ShareWire.MAX_MESSAGE = 255
local MAX_PARTS = 64 -- k at most: a note is at most 4000 bytes of comment, escaped at most twice that
local LIMITS = { name = 64, class = 32, race = 64, guild = 64, comment = 4000 } -- bytes, as Store keeps them
local STATUSES = { positive = true, neutral = true, negative = true }
local COUNTS = { OFFER = 1, ACCEPT = 0, DECLINE = 0, CANCEL = 0, END = 1, NOTE = 9, PART = 4 }
local NOTE_FIELDS = { "name", "status", "class", "race", "level", "guild", "comment" }

local UNESCAPE = { t = "\t", n = "\n", ["\\"] = "\\" }

function ShareWire.Escape(s)
  return (tostring(s):gsub("\\", "\\\\"):gsub("\t", "\\t"):gsub("\n", "\\n"))
end

function ShareWire.Unescape(s)
  return (s:gsub("\\(.)", function(c) return UNESCAPE[c] or ("\\" .. c) end))
end

local function join(type_, id, fields)
  local parts = { ShareWire.VERSION, type_, id }
  for _, f in ipairs(fields) do parts[#parts + 1] = f end
  return table.concat(parts, "\t")
end

function ShareWire.Encode(type_, id, ...)
  local fields = {}
  for i = 1, select("#", ...) do fields[i] = ShareWire.Escape((select(i, ...))) end
  local text = join(type_, id, fields)
  if #text > ShareWire.MAX_MESSAGE then return nil end
  return text
end

-- s split on tabs into at most limit pieces, the last taking the rest.
local function split(s, limit)
  local out, start = {}, 1
  while #out < limit - 1 do
    local at = s:find("\t", start, true)
    if not at then break end
    out[#out + 1] = s:sub(start, at - 1)
    start = at + 1
  end
  out[#out + 1] = s:sub(start)
  return out
end

function ShareWire.Decode(text)
  if type(text) ~= "string" then return nil end
  local head = split(text, 4)
  if head[1] ~= ShareWire.VERSION or COUNTS[head[2]] == nil or not (head[3] or ""):match("^%l%l%l%l%l%l$") then
    return nil
  end
  local type_, count = head[2], COUNTS[head[2]]
  local rest = head[4]
  local fields = {}
  if count == 0 then
    if rest ~= nil then return nil end
  else
    if rest == nil then return nil end
    if type_ == "PART" then
      fields = split(rest, 4)
      if #fields ~= 4 then return nil end
      for i = 1, 3 do fields[i] = ShareWire.Unescape(fields[i]) end
    else
      for f in (rest .. "\t"):gmatch("([^\t]*)\t") do fields[#fields + 1] = ShareWire.Unescape(f) end
      if #fields ~= count then return nil end
    end
  end
  return { type = type_, id = head[3], fields = fields }
end

-- The NOTE's escaped fields after the id: n, total, then the note's.
local function payload(n, total, note)
  local f = { tostring(n), tostring(total) }
  for _, k in ipairs(NOTE_FIELDS) do
    local v = note[k]
    f[#f + 1] = ShareWire.Escape(v == nil and "" or v)
  end
  return table.concat(f, "\t")
end

-- s cut into pieces of at most room bytes, never inside a UTF-8 character.
local function slices(s, room)
  local out, i = {}, 1
  while i <= #s do
    local j = math.min(#s, i + room - 1)
    while j < #s and j >= i do
      local b = s:byte(j + 1)
      if b < 0x80 or b >= 0xC0 then break end -- the next byte starts a character
      j = j - 1
    end
    if j < i then j = math.min(#s, i + room - 1) end -- no bound within room (not UTF-8): cut anyway
    out[#out + 1] = s:sub(i, j)
    i = j + 1
  end
  return out
end

function ShareWire.NoteMessages(id, n, total, note)
  local body = payload(n, total, note)
  local whole = join("NOTE", id, { body })
  if #whole <= ShareWire.MAX_MESSAGE then return { whole } end
  local head = join("PART", id, { tostring(n), tostring(MAX_PARTS), tostring(MAX_PARTS), "" })
  local pieces = slices(body, ShareWire.MAX_MESSAGE - #head)
  local out = {}
  for i, piece in ipairs(pieces) do
    out[i] = join("PART", id, { tostring(n), tostring(i), tostring(#pieces), piece })
  end
  return out
end

local function whole(s, low, high)
  local v = tonumber(s)
  if v == nil or v % 1 ~= 0 or v < low or v > high or tostring(v) ~= s then return nil end
  return v
end

-- The note of a NOTE's fields (after n and total), or nil when one is bad.
local function noteOf(fields, from)
  local note = {}
  for i, k in ipairs(NOTE_FIELDS) do
    local v = fields[from + i - 1]
    if k == "status" then
      if not STATUSES[v] then return nil end
      note.status = v
    elseif k == "level" then
      if v ~= "" then
        local level = whole(v, 1, 1000)
        if not level then return nil end
        note.level = level
      end
    else
      if #v > LIMITS[k] then return nil end
      if v ~= "" then note[k] = v end
    end
  end
  if note.name == nil then return nil end
  return note
end

local Assembler = {}
Assembler.__index = Assembler

function ShareWire.Assembler(id, most)
  return setmetatable({ id = id, most = most, total = nil, got = {}, count = 0, parts = {}, broken = false }, Assembler)
end

function Assembler:fail()
  self.broken = true
  return false
end

-- A whole NOTE's fields: the note, recorded; false when bad or repeated.
function Assembler:take(fields)
  local total = whole(fields[2], 1, self.most)
  if not total or (self.total ~= nil and total ~= self.total) then return self:fail() end
  local n = whole(fields[1], 1, total)
  if not n or self.got[n] then return self:fail() end
  self.total = total
  local note = noteOf(fields, 3)
  if not note then return self:fail() end
  self.got[n] = true
  self.count = self.count + 1
  self.parts[n] = nil
  return note
end

function Assembler:Add(msg)
  if self.broken or type(msg) ~= "table" or msg.id ~= self.id then return self:fail() end
  if msg.type == "NOTE" then return self:take(msg.fields) end
  if msg.type ~= "PART" then return self:fail() end
  local f = msg.fields
  local n, k = whole(f[1], 1, self.total or self.most), whole(f[3], 1, MAX_PARTS)
  local i = k and whole(f[2], 1, k)
  if not n or not k or not i or self.got[n] then return self:fail() end
  local p = self.parts[n]
  if p == nil then
    p = { k = k, pieces = {}, have = 0 }
    self.parts[n] = p
  elseif p.k ~= k then
    return self:fail()
  end
  if p.pieces[i] ~= nil then return nil end
  p.pieces[i] = f[4]
  p.have = p.have + 1
  if p.have < k then return nil end
  local body = table.concat(p.pieces, "", 1, k)
  local fields = {}
  for v in (body .. "\t"):gmatch("([^\t]*)\t") do fields[#fields + 1] = ShareWire.Unescape(v) end
  if #fields ~= COUNTS.NOTE then return self:fail() end
  return self:take(fields)
end

function Assembler:Total()
  return self.total
end

function Assembler:Done()
  return not self.broken and self.total ~= nil and self.count == self.total
end

function ShareWire.NewId()
  local out = {}
  for i = 1, 6 do out[i] = string.char(math.random(97, 122)) end
  return table.concat(out)
end
