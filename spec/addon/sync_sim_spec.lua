-- The guild sync with many clients (TASK-058; guild-sync design "The protocol"): each client its own
-- GuildBook, Store sync section, real SyncWire over the C_EncodingUtil fake and SyncEngine, on one bus
-- that carries the guild channel and whispers 0.2 s late, with a seeded random source. What the owner was
-- promised is checked end to end: everyone converges, notes travel while their author is away, a forger
-- is healed, a withdrawal clears, and a note about a guildmate reaches everyone but them.
local addon = require("spec.helpers.addon")
local enc = require("spec.helpers.encoding")

local G = "Horde Elite@ArgentDawn"
local CODEC = { serialize = enc.SerializeCBOR, deserialize = enc.DeserializeCBOR, compress = enc.CompressString,
  decompress = enc.DecompressString }
local function lower(name) return type(name) == "string" and name ~= "" and name:lower() or nil end

describe("the guild sync on a bus of clients", function()
  local ns, clock, events, seq, seed, clients, members, log, drop

  local function random(a, b)
    seed = (seed * 1103515245 + 12345) % 2147483648
    return a + math.floor(seed / 65536) % (b - a + 1)
  end

  local function at(t, fn)
    seq = seq + 1
    events[#events + 1] = { at = t, seq = seq, fn = fn }
  end

  local function advance(s)
    local target = clock + s
    while true do
      local best
      for i, e in ipairs(events) do
        if e.at <= target and (best == nil or e.at < events[best].at or (e.at == events[best].at and e.seq < events[best].seq)) then
          best = i
        end
      end
      if best == nil then break end
      local e = table.remove(events, best)
      clock = e.at
      e.fn()
    end
    clock = target
  end

  local function deliver(from, to, text)
    at(clock + 0.2, function()
      if not to.online or not to.engine then return end
      if drop and drop(from, to, text) then return end
      local kind, payload = to.wire:Receive(from.name, text, clock)
      if kind then
        to.received[#to.received + 1] = { kind = kind, payload = payload, from = from.name }
        to.engine:Receive(kind, payload, from.name)
      end
    end)
  end

  local function send(from, kind, payload, target)
    if not from.online then return end
    local texts = from.wire:Encode(kind, payload)
    assert(texts, "a payload did not fit: " .. kind)
    log[#log + 1] = { from = from.name, kind = kind, payload = payload, target = target }
    for _, c in pairs(clients) do
      local inGuild = members[c.key]
      if c ~= from and c.online and inGuild and (target == nil or target == c.name) then
        for _, t in ipairs(texts) do deliver(from, c, t) end
      end
    end
  end

  local function client(name)
    local c = { name = name, key = lower(name), online = false, shared = {}, gen = 0, received = {},
      sync = { counter = 0, own = {}, gone = {}, closed = { counter = 0, own = {}, gone = {} } },
      sections = { guilds = {}, history = {}, ignored = { members = {}, ids = {}, changes = {} } } }
    c.wire = ns.SyncWire.New(CODEC, random, lower)
    clients[name] = c
    return c
  end

  local function login(c)
    c.online = true
    c.gen = c.gen + 1
    local gen = c.gen
    c.book = ns.GuildBook.New(c.sections, { now = function() return clock end, selfId = function() return c.sync.id end,
      isSelf = function(k) return k == c.key end, key = lower })
    c.engine = ns.SyncEngine.New(c.book, c.sync, {
      now = function() return clock end,
      after = function(s, fn) at(clock + s, function() if c.gen == gen and c.online then fn() end end) end,
      random = random,
      send = function(kind, payload, target) send(c, kind, payload, target) end,
      guild = function() return members[c.key] and G or nil end,
      myName = function() return c.name end,
      keyOf = lower,
      isMember = function(key) return members[key] == true end,
      online = function(name) return clients[name] ~= nil and clients[name].online end,
      shared = function() return c.shared end,
    })
    c.engine:Start()
  end

  local function logout(c)
    c.online = false
    c.gen = c.gen + 1
    c.engine = nil
  end

  local function share(c, key, status, comment)
    c.shared[key] = { name = key:gsub("^%l", string.upper), status = status, comment = comment or "", updated = clock,
      shared = true }
    if c.engine then c.engine:OwnChanged() end
  end

  local function statusAt(c, key)
    c.book:Select(G)
    return c.book:Status(key)
  end

  -- The clients that received a DATA holding a note on key (what each client's wire handed its engine).
  local function reached(key)
    local out = {}
    for name, c in pairs(clients) do
      for _, m in ipairs(c.received) do
        if m.kind == "D" then
          for _, e in ipairs(m.payload.notes) do
            if e.key == key then out[name] = true end
          end
        end
      end
    end
    return out
  end

  before_each(function()
    ns = addon.load({ "Core/GuildBook.lua", "Core/SyncWire.lua", "Core/SyncEngine.lua" })
    clock, events, seq, seed, clients, log, drop = 1000, {}, 0, 42, {}, {}, nil
    members = {}
    for _, n in ipairs({ "anna", "bora", "cira", "dina", "ema", "fran" }) do members[n] = true end
  end)

  it("SIM-converge: five members with three notes each all end with everyone else's twelve", function()
    local names = { "Anna", "Bora", "Cira", "Dina", "Ema" }
    for i, n in ipairs(names) do
      local c = client(n)
      for j = 1, 3 do share(c, "p" .. i .. j, j == 1 and "negative" or "positive") end
      at(clock + i, function() login(c) end)
    end
    advance(180)
    for i, n in ipairs(names) do
      local c = clients[n]
      for k = 1, 5 do
        if k ~= i then
          assert.equals("negative", statusAt(c, "p" .. k .. "1"), n .. " lacks p" .. k .. "1")
          assert.equals("positive", statusAt(c, "p" .. k .. "3"), n .. " lacks p" .. k .. "3")
        end
      end
      assert.equals(12, c.book:Count())
    end
  end)

  it("SIM-relay: a note reaches a member who logs in after its author left, through someone else", function()
    local anna, bora, cira = client("Anna"), client("Bora"), client("Cira")
    login(anna)
    login(bora)
    advance(30)
    share(anna, "ninjaboy", "negative", "ninja")
    advance(10)
    assert.equals("negative", statusAt(bora, "ninjaboy"))
    logout(anna)
    login(cira)
    advance(60)
    assert.equals("negative", statusAt(cira, "ninjaboy"))
    local e = cira.book:Entries("ninjaboy")[1]
    assert.equals("Anna", e.authorName)
    assert.equals("bora", e.via)
  end)

  it("SIM-gap: a member who missed a DATA asks again and catches up", function()
    local anna, bora = client("Anna"), client("Bora")
    login(anna)
    login(bora)
    advance(30)
    local first = true
    drop = function(from, to, text)
      if from == anna and to == bora and text:sub(2, 2) == "D" and first then
        first = false
        return true
      end
    end
    share(anna, "a", "negative")
    advance(5)
    share(anna, "b", "negative")
    advance(5)
    assert.is_nil(statusAt(bora, "a"))
    assert.equals("negative", statusAt(bora, "b"))
    drop = nil
    bora.engine:Hello()
    advance(10)
    assert.equals("negative", statusAt(bora, "a"))
  end)

  it("SIM-forger: a note forged under another member's id is healed while that member is online", function()
    local anna, bora, ema = client("Anna"), client("Bora"), client("Ema")
    login(anna)
    login(bora)
    login(ema)
    advance(30)
    share(anna, "ninjaboy", "negative", "ninja")
    advance(10)
    send(ema, "D", { author = anna.sync.id, name = "Anna", lane = "open", from = 1, to = 50,
      notes = { { key = "ninjaboy", name = "Ninjaboy", status = "positive", comment = "great guy", counter = 50 } },
      gone = {} })
    advance(0.3)
    assert.equals("positive", statusAt(bora, "ninjaboy"))
    advance(10)
    assert.equals("negative", statusAt(bora, "ninjaboy"))
    assert.equals("ninja", bora.book:Entries("ninjaboy")[1].comment)
    assert.equals("ema", bora.book:History("ninjaboy")[2].via)
  end)

  it("SIM-withdraw: turning sync off removes the member's notes for everyone", function()
    local anna, bora = client("Anna"), client("Bora")
    login(anna)
    login(bora)
    advance(30)
    share(anna, "ninjaboy", "negative")
    advance(10)
    assert.equals("negative", statusAt(bora, "ninjaboy"))
    anna.engine:Stop()
    advance(1)
    assert.is_nil(statusAt(bora, "ninjaboy"))
  end)

  it("SIM-member: a note about a guildmate reaches everyone but that guildmate, now and through relays", function()
    local anna, bora, cira, dina = client("Anna"), client("Bora"), client("Cira"), client("Dina")
    login(anna)
    login(bora)
    login(dina)
    advance(30)
    share(anna, "dina", "negative", "ninja")
    advance(10)
    assert.equals("negative", statusAt(bora, "dina"))
    assert.is_nil(statusAt(dina, "dina"))
    logout(anna)
    login(cira)
    advance(60)
    assert.equals("negative", statusAt(cira, "dina"))
    local got = reached("dina")
    assert.is_true(got.Bora)
    assert.is_true(got.Cira)
    assert.is_nil(got.Dina)
    for _, m in ipairs(log) do
      if m.kind == "D" and m.target == nil then
        for _, e in ipairs(m.payload.notes) do assert.are_not.equal("dina", e.key) end
      end
    end
  end)

  it("SIM-joins: when the noted player joins the guild, everyone keeps the note and it never reaches them", function()
    local anna, bora, cira = client("Anna"), client("Bora"), client("Cira")
    local xeno = client("Xeno")
    login(anna)
    login(bora)
    advance(30)
    share(anna, "xeno", "negative", "ninja")
    advance(10)
    assert.equals("negative", statusAt(bora, "xeno"))
    members.xeno = true
    login(xeno)
    anna.engine:RosterChanged()
    bora.engine:RosterChanged()
    advance(60)
    login(cira)
    advance(60)
    assert.equals("negative", statusAt(bora, "xeno"))
    assert.equals("negative", statusAt(cira, "xeno"))
    assert.is_nil(statusAt(xeno, "xeno"))
    assert.is_nil(reached("xeno").Xeno)
  end)

  it("SIM-count: a late member's HELLO is answered about once per author", function()
    local names = { "Anna", "Bora", "Cira", "Dina", "Ema" }
    for i, n in ipairs(names) do
      local c = client(n)
      share(c, "p" .. i, "negative")
      login(c)
    end
    advance(120)
    local fran = client("Fran")
    local before = #log
    login(fran)
    advance(60)
    local perAuthor = {}
    for i = before + 1, #log do
      local m = log[i]
      if m.kind == "D" and m.target == nil and m.from ~= "Fran" then
        perAuthor[m.payload.author] = (perAuthor[m.payload.author] or 0) + 1
      end
    end
    local authors = 0
    for _, n in pairs(perAuthor) do
      authors = authors + 1
      assert.is_true(n <= 2, "an author answered " .. n .. " times")
    end
    assert.equals(5, authors)
    assert.equals(5, fran.book:Count())
  end)
end)
