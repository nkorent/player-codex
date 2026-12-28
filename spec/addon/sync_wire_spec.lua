-- SyncWire (Core/SyncWire.lua, TASK-058; guild-sync design "The protocol", "Hostile input"): a payload to
-- addon-message texts and back. CBOR then Deflate through an injected codec (the C_EncodingUtil fake
-- here), NUL escaped, cut into at most 64 chunks of at most 255 bytes under an 8-byte header
-- ("1", the kind, a 4-letter id, chunk and count + 32), reassembled per sender (2 in flight, 30 s), capped
-- at 512 KB decompressed, and vetted field by field.
local addon = require("spec.helpers.addon")
local enc = require("spec.helpers.encoding")

local CODEC = { serialize = enc.SerializeCBOR, deserialize = enc.DeserializeCBOR, compress = enc.CompressString,
  decompress = enc.DecompressString }
local function keyOf(name) return type(name) == "string" and name ~= "" and name:lower() or nil end

-- Deterministic bytes that PackBits cannot shrink.
local function noise(n, seed)
  local out, x = {}, seed or 1
  for i = 1, n do
    x = (x * 1103515245 + 12345) % 2147483648
    local b = 33 + x % 90
    if i > 1 and b == out[i - 1]:byte() then b = b + 1 end
    out[i] = string.char(b)
  end
  return table.concat(out)
end

local function note(key, counter, extra)
  local e = { key = key, name = key:gsub("^%l", string.upper), status = "negative", comment = "c", counter = counter,
    edited = 1766900000 }
  for k, v in pairs(extra or {}) do e[k] = v end
  return e
end

local function dataOf(notes, extra)
  local d = { author = "abcdefgh", name = "Mirela", lane = "open", from = 0, to = 100, notes = notes or { note("ninjaboy", 1) },
    gone = {} }
  for k, v in pairs(extra or {}) do d[k] = v end
  return d
end

describe("SyncWire", function()
  local W, wire, seed
  local function random(a, b)
    seed = (seed * 1103515245 + 12345) % 2147483648
    return a + seed % (b - a + 1)
  end
  before_each(function()
    W = addon.load({ "Core/SyncWire.lua" }).SyncWire
    seed = 7
    wire = W.New(CODEC, random, keyOf)
  end)

  local function deliver(texts, sender, now, order)
    local kind, payload
    for _, i in ipairs(order or {}) do kind, payload = wire:Receive(sender or "Ivan", texts[i], now or 0) end
    if not order then
      for _, t in ipairs(texts) do kind, payload = wire:Receive(sender or "Ivan", t, now or 0) end
    end
    return kind, payload
  end

  describe("SW-round-trip", function()
    it("each kind comes back as it went", function()
      local cases = {
        { "H", { me = "abcdefgh", digest = { qwertyui = { open = 3, closed = 0 } } } },
        { "D", dataOf() },
        { "O", { to = "Ninjaboy", author = "abcdefgh", closed = 4 } },
        { "W", { author = "abcdefgh" } },
      }
      for _, case in ipairs(cases) do
        local texts = wire:Encode(case[1], case[2])
        assert.equals(1, #texts)
        local kind, payload = deliver(texts)
        assert.equals(case[1], kind)
        assert.same(case[2], payload)
      end
    end)

    it("every text is at most 255 bytes, never holds a NUL, and starts with the header", function()
      local notes = {}
      for i = 1, 20 do notes[i] = note("p" .. i, i, { comment = noise(300, i) .. "\0\1\0\1\1" }) end
      local texts = wire:Encode("D", dataOf(notes))
      assert.is_true(#texts > 1)
      for i, t in ipairs(texts) do
        assert.is_true(#t <= 255)
        assert.is_nil(t:find("\0", 1, true))
        assert.equals("1D", t:sub(1, 2))
        assert.truthy(t:sub(3, 6):find("^%l%l%l%l$"))
        assert.equals(32 + i, t:byte(7))
        assert.equals(32 + #texts, t:byte(8))
      end
      local _, payload = deliver(texts)
      assert.same(dataOf(notes), payload)
    end)

    it("chunks arriving in any order make the payload", function()
      local notes = {}
      for i = 1, 10 do notes[i] = note("p" .. i, i, { comment = noise(200, i) }) end
      local texts = wire:Encode("D", dataOf(notes))
      local order = {}
      for i = #texts, 1, -1 do order[#order + 1] = i end
      local _, payload = deliver(texts, "Ivan", 0, order)
      assert.same(dataOf(notes), payload)
    end)

    it("SW-64: the largest payload that fits takes exactly 64 chunks and comes back; a byte more gives nil", function()
      local function payload(len)
        local notes = {}
        for i = 1, 4 do notes[i] = note("p" .. i, i, { comment = noise(3500, i) }) end
        notes[5] = note("p5", 5, { comment = noise(len, 99) })
        return dataOf(notes)
      end
      assert.is_not_nil(wire:Encode("D", payload(0)))
      assert.is_nil(wire:Encode("D", payload(4000)))
      local lo, hi = 0, 4000
      while hi - lo > 1 do
        local mid = math.floor((lo + hi) / 2)
        if wire:Encode("D", payload(mid)) then lo = mid else hi = mid end
      end
      local texts = wire:Encode("D", payload(lo))
      assert.equals(64, #texts)
      assert.is_nil(wire:Encode("D", payload(lo + 1)))
      assert.same(payload(lo), select(2, deliver(texts)))
    end)

    it("ids differ between transfers", function()
      local a = wire:Encode("W", { author = "abcdefgh" })[1]
      local b = wire:Encode("W", { author = "abcdefgh" })[1]
      assert.are_not.equal(a:sub(3, 6), b:sub(3, 6))
    end)
  end)

  describe("SW-receive", function()
    -- A DATA that takes exactly two chunks: one note, its comment grown until it does.
    local function twoChunks(seedN)
      for len = 100, 600, 10 do
        local d = dataOf({ note("p1", 1, { comment = noise(len, seedN or 0) }) })
        local texts = wire:Encode("D", d)
        if #texts == 2 then return texts, d end
      end
      error("no two-chunk payload")
    end

    it("keeps transfers apart per sender", function()
      local texts, want = twoChunks()
      assert.is_nil((wire:Receive("Ivan", texts[1], 0)))
      assert.is_nil((wire:Receive("Troll", texts[2], 0)))
      local _, payload = wire:Receive("Ivan", texts[2], 0)
      assert.same(want, payload)
    end)

    it("a third transfer from one sender drops the oldest", function()
      local a = twoChunks(1)
      local b, wantB = twoChunks(2)
      local c, wantC = twoChunks(3)
      wire:Receive("Ivan", a[1], 0)
      wire:Receive("Ivan", b[1], 1)
      wire:Receive("Ivan", c[1], 2)
      assert.same(wantB, select(2, wire:Receive("Ivan", b[2], 3)))
      assert.same(wantC, select(2, wire:Receive("Ivan", c[2], 3)))
      assert.is_nil((wire:Receive("Ivan", a[2], 3)))
    end)

    it("a transfer waits 30 s for its next chunk, then it is gone", function()
      local texts, want = twoChunks()
      wire:Receive("Ivan", texts[1], 0)
      assert.same(want, select(2, wire:Receive("Ivan", texts[2], 30)))
      wire:Receive("Ivan", texts[1], 100)
      assert.is_nil((wire:Receive("Ivan", texts[2], 131)))
    end)

    it("a repeated chunk drops the transfer", function()
      local texts = twoChunks()
      wire:Receive("Ivan", texts[1], 0)
      assert.is_nil((wire:Receive("Ivan", texts[1], 0))) -- never counted as the second chunk
      assert.is_nil((wire:Receive("Ivan", texts[2], 0)))
    end)

    it("a count that changes drops the transfer", function()
      local texts = twoChunks()
      wire:Receive("Ivan", texts[1], 0)
      local bad = texts[2]:sub(1, 7) .. string.char(32 + 3) .. texts[2]:sub(9)
      assert.is_nil((wire:Receive("Ivan", bad, 0)))
      assert.is_nil((wire:Receive("Ivan", texts[2], 0)))
    end)

    local one = function() return W.New(CODEC, random, keyOf):Encode("W", { author = "abcdefgh" })[1] end
    for _, case in ipairs({
      { "another version", function(t) return "2" .. t:sub(2) end },
      { "an unknown kind", function(t) return "1X" .. t:sub(3) end },
      { "a bad id", function(t) return t:sub(1, 2) .. "AB1d" .. t:sub(7) end },
      { "chunk 0", function(t) return t:sub(1, 6) .. string.char(32) .. t:sub(8) end },
      { "a chunk past the count", function(t) return t:sub(1, 6) .. string.char(34) .. t:sub(8) end },
      { "a count of 65", function(t) return t:sub(1, 7) .. string.char(97) .. t:sub(9) end },
      { "no body", function(t) return t:sub(1, 8) end },
      { "a bare escape", function(t) return t .. "\1" end },
      { "a NUL", function(t) return t .. "\0" end },
      { "a number", function() return 42 end },
    }) do
      it("drops " .. case[1] .. " without an error", function()
        local kind, payload = wire:Receive("Ivan", case[2](one()), 0)
        assert.is_nil(kind)
        assert.is_nil(payload)
      end)
    end

    it("SW-cap: a payload over 512 KB decompressed is dropped", function()
      local texts = wire:Encode("D", dataOf({ note("p", 1, { comment = ("a"):rep(600 * 1024) }) }))
      assert.is_true(#texts <= 64)
      assert.is_nil((deliver(texts)))
    end)

    it("SW-cap-first: past 512 KB the text is never deserialized", function()
      local called = false
      local big = W.New({ serialize = CODEC.serialize, compress = CODEC.compress,
        decompress = function() return ("x"):rep(512 * 1024 + 1) end,
        deserialize = function() called = true; return { author = "abcdefgh" } end }, random, keyOf)
      local texts = wire:Encode("W", { author = "abcdefgh" })
      assert.is_nil((big:Receive("Ivan", texts[1], 0)))
      assert.is_false(called)
    end)

    it("a codec that raises or returns nil drops the transfer", function()
      local texts = wire:Encode("W", { author = "abcdefgh" })
      local raising = W.New({ serialize = CODEC.serialize, deserialize = function() error("x") end,
        compress = CODEC.compress, decompress = CODEC.decompress }, random, keyOf)
      assert.is_nil((raising:Receive("Ivan", texts[1], 0)))
      local nothing = W.New({ serialize = CODEC.serialize, deserialize = CODEC.deserialize, compress = CODEC.compress,
        decompress = function() return nil end }, random, keyOf)
      assert.is_nil((nothing:Receive("Ivan", texts[1], 0)))
      local garbage = "1Wabcd" .. string.char(33, 33) .. "garbage"
      assert.is_nil((wire:Receive("Ivan", garbage, 0)))
    end)

    it("Encode gives nil when the codec raises", function()
      local bad = W.New({ serialize = function() error("x") end, deserialize = CODEC.deserialize,
        compress = CODEC.compress, decompress = CODEC.decompress }, random, keyOf)
      assert.is_nil(bad:Encode("W", { author = "abcdefgh" }))
    end)
  end)

  describe("SW-vet", function()
    local function vet(kind, t) return W.Vet(kind, t, keyOf) end

    it("takes the valid shapes and returns clean copies", function()
      local d = dataOf({ note("ninjaboy", 1, { class = "WARRIOR", race = "Orc", level = 60, guild = "G" }) },
        { gone = { goodguy = 2 } })
      local out = vet("D", d)
      assert.same(d, out)
      assert.is_false(rawequal(d, out))
      assert.is_not_nil(vet("H", { me = "abcdefgh", digest = {} }))
      assert.is_not_nil(vet("O", { to = "Ninjaboy-Argent Dawn", author = "abcdefgh", closed = 0 }))
      assert.is_not_nil(vet("W", { author = "abcdefgh" }))
      assert.is_not_nil(vet("D", dataOf({}, { lane = "closed" })))
    end)

    local function breaking(change)
      local d = dataOf({ note("ninjaboy", 5) }, { gone = { goodguy = 6 } })
      change(d, d.notes[1])
      return d
    end
    for _, case in ipairs({
      { "an unknown field", function(d) d.extra = 1 end },
      { "a bad author id", function(d) d.author = "ABCDEFGH" end },
      { "a short author id", function(d) d.author = "abc" end },
      { "an empty name", function(d) d.name = "" end },
      { "a name over 64 bytes", function(d) d.name = ("x"):rep(65) end },
      { "an unknown lane", function(d) d.lane = "secret" end },
      { "from past to", function(d) d.from = 101 end },
      { "from equal to to", function(d) d.from = 100 end },
      { "from equal to to and nothing in it", function(d) d.from, d.notes, d.gone = 100, {}, {} end },
      { "a fractional to", function(d) d.to = 100.5 end },
      { "a to past 2^31", function(d) d.to = 2 ^ 31 + 1 end },
      { "a negative from", function(d) d.from = -1 end },
      { "notes that are no list", function(d) d.notes = { x = d.notes[1] } end },
      { "501 notes", function(d) for i = 1, 501 do d.notes[i] = note("p" .. i, 1) end end },
      { "501 tombstones", function(d) for i = 1, 501 do d.gone["g" .. i] = 2 end end },
      { "a note with an unknown field", function(_, e) e.secret = 1 end },
      { "a note whose key is not its name's", function(_, e) e.key = "someone" end },
      { "a note without a name", function(_, e) e.name = nil end },
      { "an unknown status", function(_, e) e.status = "evil" end },
      { "a comment over 4000 bytes", function(_, e) e.comment = ("x"):rep(4001) end },
      { "a class over 32 bytes", function(_, e) e.class = ("x"):rep(33) end },
      { "an empty race", function(_, e) e.race = "" end },
      { "a guild over 64 bytes", function(_, e) e.guild = ("x"):rep(65) end },
      { "level 0", function(_, e) e.level = 0 end },
      { "a fractional level", function(_, e) e.level = 1.5 end },
      { "a counter at from", function(d, e) d.from, e.counter = 5, 5 end },
      { "a counter past to", function(_, e) e.counter = 101 end },
      { "a counter of another type", function(_, e) e.counter = "5" end },
      { "an edit time that is NaN", function(_, e) e.edited = 0 / 0 end },
      { "a negative edit time", function(_, e) e.edited = -1 end },
      { "a tombstone counter past to", function(d) d.gone.goodguy = 101 end },
      { "a tombstone under no string", function(d) d.gone[1] = 3 end },
      { "a tombstone with an empty key", function(d) d.gone[""] = 3 end },
    }) do
      it("SW-vet-data drops a DATA with " .. case[1], function()
        assert.is_nil(vet("D", breaking(case[2])))
      end)
    end

    for _, case in ipairs({
      { "H", "an unknown field", { me = "abcdefgh", digest = {}, x = 1 } },
      { "H", "a bad id", { me = "abc", digest = {} } },
      { "H", "a digest without closed", { me = "abcdefgh", digest = { qwertyui = { open = 1 } } } },
      { "H", "a digest key that is no id", { me = "abcdefgh", digest = { QW = { open = 1, closed = 0 } } } },
      { "H", "a digest with an extra field", { me = "abcdefgh", digest = { qwertyui = { open = 1, closed = 0, x = 1 } } } },
      { "O", "no target", { author = "abcdefgh", closed = 1 } },
      { "O", "a negative counter", { to = "Ninjaboy", author = "abcdefgh", closed = -1 } },
      { "W", "an extra field", { author = "abcdefgh", x = 1 } },
      { "W", "no table", "abcdefgh" },
      { "Z", "an unknown kind", { author = "abcdefgh" } },
    }) do
      it("SW-vet drops a " .. case[1] .. " with " .. case[2], function()
        assert.is_nil(vet(case[1], case[3]))
      end)
    end

    it("a digest of 62 authors is dropped, 61 kept (60 guildmates and the sender)", function()
      local digest = {}
      local function id(i) return ("%08d"):format(i):gsub("%d", function(c) return string.char(97 + c) end) end
      for i = 1, 61 do digest[id(i)] = { open = i, closed = 0 } end
      assert.is_not_nil(vet("H", { me = "abcdefgh", digest = digest }))
      digest[id(62)] = { open = 1, closed = 0 }
      assert.is_nil(vet("H", { me = "abcdefgh", digest = digest }))
    end)
  end)
end)
