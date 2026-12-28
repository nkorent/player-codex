-- SyncEngine (Core/SyncEngine.lua, TASK-058; guild-sync design "The protocol"): one engine driven by
-- scripted messages, a fake clock and a recording send. The engine decides; GuildBook keeps; the wire and
-- the game are elsewhere.
local addon = require("spec.helpers.addon")

local G = "Horde Elite@ArgentDawn"
local IVAN = "qwertyui"

local function lower(name) return type(name) == "string" and name ~= "" and name:lower() or nil end

describe("SyncEngine", function()
  local ns, E, GB, book, sync, engine, sent, jobs, clock, randoms, shared, members, offline, guild

  local function advance(s)
    local target = clock + s
    while true do
      local best
      for i, j in ipairs(jobs) do
        if j.at <= target and (best == nil or j.at < jobs[best].at) then best = i end
      end
      if best == nil then break end
      local j = table.remove(jobs, best)
      clock = j.at
      j.fn()
    end
    clock = target
  end

  local function opts(extra)
    local o = {
      now = function() return clock end,
      after = function(s, fn) jobs[#jobs + 1] = { at = clock + s, fn = fn } end,
      random = function(a, b) randoms[#randoms + 1] = { a, b }; return a end,
      send = function(kind, payload, target) sent[#sent + 1] = { kind = kind, payload = payload, target = target } end,
      guild = function() return guild end,
      myName = function() return "Mirela" end,
      keyOf = lower,
      isMember = function(key) return members[key] == true end,
      online = function(name) return not offline[name] end,
      shared = function() return shared end,
    }
    for k, v in pairs(extra or {}) do o[k] = v end
    return o
  end

  local function newEngine(extra)
    sync = { counter = 0, own = {}, gone = {}, closed = { counter = 0, own = {}, gone = {} } }
    book = GB.New({ guilds = {}, history = {}, ignored = { members = {}, ids = {}, changes = {} } }, {
      now = function() return clock end, selfId = function() return sync.id end,
      isSelf = function(k) return k == "mirela" end, key = lower })
    engine = E.New(book, sync, opts(extra))
    return engine
  end

  local function noteOf(key, status, updated, comment)
    return { name = key:gsub("^%l", string.upper), status = status or "negative", comment = comment or "",
      updated = updated or 1, shared = true }
  end

  local function sends(kind, target)
    local out = {}
    for _, s in ipairs(sent) do
      if s.kind == kind and (target == nil or s.target == target) then out[#out + 1] = s end
    end
    return out
  end

  local function keysOf(d)
    local out = {}
    for _, e in ipairs(d.notes) do out[#out + 1] = e.key end
    table.sort(out)
    return out
  end

  local function ivanData(from, to, notes, lane, gone)
    return { author = IVAN, name = "Ivan", lane = lane or "open", from = from, to = to, notes = notes, gone = gone or {} }
  end
  local function entry(key, status, counter)
    return { key = key, name = key:gsub("^%l", string.upper), status = status, comment = "", counter = counter, edited = counter }
  end

  before_each(function()
    ns = addon.load({ "Core/GuildBook.lua", "Core/SyncEngine.lua" })
    E, GB = ns.SyncEngine, ns.GuildBook
    sent, jobs, clock, randoms, shared, members, offline, guild = {}, {}, 1000, {}, {}, { mirela = true, ivan = true }, {}, G
    newEngine()
  end)

  describe("SE-start", function()
    it("makes an id once, selects the guild and says HELLO after 10 to 20 s", function()
      engine:Start()
      assert.truthy(sync.id:find("^%l%l%l%l%l%l%l%l$"))
      local id = sync.id
      local seen = false
      for _, r in ipairs(randoms) do if r[1] == 100 and r[2] == 200 then seen = true end end
      assert.is_true(seen)
      advance(9.9)
      assert.equals(0, #sends("H"))
      advance(0.2)
      local h = sends("H")
      assert.equals(1, #h)
      assert.equals(id, h[1].payload.me)
      assert.same({ [id] = { open = 0, closed = 0 } }, h[1].payload.digest)
      assert.is_nil(h[1].target)
      engine:Stop()
      newEngine()
      sync.id = id
      engine:Start()
      assert.equals(id, sync.id)
    end)

    it("sends nothing outside a guild", function()
      guild = nil
      shared.ninjaboy = noteOf("ninjaboy")
      engine:Start()
      engine:OwnChanged()
      advance(30)
      assert.same({}, sent)
    end)
  end)

  describe("SE-own", function()
    before_each(function()
      engine:Start()
      advance(30)
      sent = {}
    end)

    it("batches saves within 2 s into one DATA on the guild channel", function()
      shared.a = noteOf("a", "negative", 1)
      engine:OwnChanged()
      advance(1)
      shared.b = noteOf("b", "positive", 2)
      engine:OwnChanged()
      advance(1)
      shared.c = noteOf("c", "neutral", 3)
      engine:OwnChanged()
      advance(1.9)
      assert.equals(0, #sends("D"))
      advance(0.2)
      local d = sends("D")
      assert.equals(1, #d)
      assert.is_nil(d[1].target)
      assert.equals(sync.id, d[1].payload.author)
      assert.equals("Mirela", d[1].payload.name)
      assert.equals("open", d[1].payload.lane)
      assert.equals(0, d[1].payload.from)
      assert.equals(3, d[1].payload.to)
      assert.same({ "a", "b", "c" }, keysOf(d[1].payload))
    end)

    it("an edit, an unshare and a delete each raise the counter once", function()
      shared.a, shared.b = noteOf("a"), noteOf("b")
      engine:OwnChanged()
      advance(3)
      sent = {}
      shared.a = noteOf("a", "positive")
      shared.b = nil
      engine:OwnChanged()
      advance(3)
      local d = sends("D")[1].payload
      assert.equals(2, d.from)
      assert.equals(4, d.to)
      assert.same({ "a" }, keysOf(d))
      assert.same({ b = 4 }, d.gone)
      sent = {}
      engine:OwnChanged()
      advance(3)
      assert.same({}, sent)
    end)

    it("shares the newest 500 by edit time", function()
      for i = 1, 501 do shared["p" .. i] = noteOf("p" .. i, "negative", i) end
      engine:OwnChanged()
      advance(3)
      local n, has1 = 0, false
      for _, s in ipairs(sends("D")) do
        for _, e in ipairs(s.payload.notes) do
          n = n + 1
          if e.key == "p1" then has1 = true end
        end
      end
      assert.equals(500, n)
      assert.is_false(has1)
    end)

    it("SE-split: a large change goes as several DATA with contiguous ranges, each within the size budget", function()
      for i = 1, 100 do shared["p" .. i] = noteOf("p" .. i, "negative", i, ("x"):rep(1000)) end
      engine:OwnChanged()
      advance(3)
      local d = sends("D")
      assert.is_true(#d > 1)
      local at, n = 0, 0
      for _, s in ipairs(d) do
        assert.equals(at, s.payload.from)
        local bytes = 0
        for _, e in ipairs(s.payload.notes) do bytes = bytes + #e.comment + 64 end
        assert.is_true(bytes <= E.SPLIT_BYTES)
        at = s.payload.to
        n = n + #s.payload.notes
      end
      assert.equals(100, at)
      assert.equals(100, n)
    end)

    it("SE-joins: a note whose player joins the guild moves to the closed lane, whispered to online peers but not them", function()
      shared.ninjaboy = noteOf("ninjaboy")
      engine:OwnChanged()
      advance(3)
      engine:Receive("H", { me = "trolltro", digest = {} }, "Troll")
      engine:Receive("H", { me = "ninjanin", digest = {} }, "Ninjaboy")
      engine:Receive("H", { me = "awayaway", digest = {} }, "Away")
      offline.Away = true
      members.ninjaboy, members.troll, members.away = true, true, true
      advance(10)
      sent = {}
      engine:RosterChanged()
      advance(3)
      local open = sends("D")
      local guildOpen, whispers = nil, {}
      for _, s in ipairs(open) do
        if s.target == nil then guildOpen = s.payload else whispers[s.target] = s.payload end
      end
      assert.same({ ninjaboy = 2 }, guildOpen.gone)
      assert.same({}, guildOpen.notes)
      assert.same({ "ninjaboy" }, keysOf(whispers.Troll))
      assert.equals("closed", whispers.Troll.lane)
      assert.is_nil(whispers.Away)
      assert.is_true(whispers.Ninjaboy == nil or #whispers.Ninjaboy.notes == 0)
      for _, s in ipairs(sent) do
        if s.target == "Ninjaboy" or s.target == nil then
          for _, e in ipairs(s.payload.notes or {}) do assert.are_not.equal("ninjaboy", e.key) end
        end
      end
    end)

    it("roster checks run at most once a minute", function()
      shared.ninjaboy = noteOf("ninjaboy")
      engine:OwnChanged()
      advance(3)
      engine:RosterChanged()
      advance(3)
      members.ninjaboy = true
      sent = {}
      engine:RosterChanged()
      advance(3)
      assert.same({}, sends("D"))
      advance(60)
      assert.is_true(#sends("D") > 0)
    end)
  end)

  describe("SE-answer", function()
    before_each(function()
      engine:Start()
      advance(30)
      book:Apply(G, ivanData(0, 2, { entry("ninjaboy", "negative", 1), entry("goodguy", "positive", 2) }), "ivan")
      shared.own = noteOf("own")
      engine:OwnChanged()
      advance(3)
      sent = {}
      randoms = {}
    end)

    it("answers a HELLO: its own notes after 0 to 1 s, another author's after 2 to 6 s, on the guild channel", function()
      engine:Receive("H", { me = "trolltro", digest = {} }, "Troll")
      advance(0.5)
      local d = sends("D")
      assert.equals(1, #d)
      assert.equals(sync.id, d[1].payload.author)
      advance(2)
      d = sends("D")
      assert.equals(2, #d)
      assert.equals(IVAN, d[2].payload.author)
      assert.same({ "goodguy", "ninjaboy" }, keysOf(d[2].payload))
      local ranges = {}
      for _, r in ipairs(randoms) do ranges[r[1] .. "-" .. r[2]] = true end
      assert.is_true(ranges["0-10"])
      assert.is_true(ranges["20-60"])
    end)

    it("answers only what the HELLO lacks", function()
      engine:Receive("H", { me = "trolltro", digest = { [IVAN] = { open = 1, closed = 0 }, [sync.id] = { open = 1, closed = 0 } } }, "Troll")
      advance(10)
      local d = sends("D")
      assert.equals(1, #d)
      assert.equals(IVAN, d[1].payload.author)
      assert.equals(1, d[1].payload.from)
      assert.same({ "goodguy" }, keysOf(d[1].payload))
    end)

    it("cancels its answer when another member's DATA covers it first", function()
      engine:Receive("H", { me = "trolltro", digest = { [sync.id] = { open = 1, closed = 0 } } }, "Troll")
      engine:Receive("D", ivanData(0, 1, { entry("ninjaboy", "negative", 1) }), "Other")
      engine:Receive("D", ivanData(1, 2, { entry("goodguy", "positive", 2) }), "Other")
      advance(10)
      assert.same({}, sends("D"))
    end)

    it("does not cancel for a DATA that covers only part of the range", function()
      engine:Receive("H", { me = "trolltro", digest = { [sync.id] = { open = 1, closed = 0 } } }, "Troll")
      engine:Receive("D", ivanData(1, 2, { entry("goodguy", "positive", 2) }), "Other")
      advance(10)
      assert.equals(1, #sends("D"))
    end)

    it("SE-behind: a HELLO ahead of us brings our own HELLO after 5 to 15 s, unless we caught up", function()
      engine:Receive("H", { me = "trolltro", digest = { [IVAN] = { open = 5, closed = 0 } } }, "Troll")
      advance(4.9)
      assert.equals(0, #sends("H"))
      advance(0.2)
      assert.equals(1, #sends("H"))
      sent = {}
      engine:Receive("H", { me = "trolltro", digest = { [IVAN] = { open = 3, closed = 0 } } }, "Troll")
      engine:Receive("D", ivanData(2, 3, { entry("x", "negative", 3) }), "Troll")
      advance(20)
      assert.equals(0, #sends("H"))
    end)

    it("SE-closed: the closed lane is offered on the guild channel, then whispered without the recipient's note", function()
      book:Apply(G, ivanData(0, 2, { entry("troll", "negative", 1), entry("guildie", "negative", 2) }, "closed"), "ivan")
      engine:Receive("H", { me = "trolltro", digest = { [IVAN] = { open = 2, closed = 0 }, [sync.id] = { open = 1, closed = 0 } } }, "Troll")
      advance(10)
      local o = sends("O")
      assert.equals(1, #o)
      assert.same({ to = "Troll", author = IVAN, closed = 2 }, o[1].payload)
      assert.is_nil(o[1].target)
      local w = sends("D", "Troll")
      assert.equals(1, #w)
      assert.same({ "guildie" }, keysOf(w[1].payload))
      assert.equals(2, w[1].payload.to)
      assert.equals("closed", w[1].payload.lane)
    end)

    it("an OFFER for the same recipient and author cancels our closed answer", function()
      book:Apply(G, ivanData(0, 1, { entry("guildie", "negative", 1) }, "closed"), "ivan")
      engine:Receive("H", { me = "trolltro", digest = { [IVAN] = { open = 2, closed = 0 }, [sync.id] = { open = 1, closed = 0 } } }, "Troll")
      engine:Receive("O", { to = "Troll", author = IVAN, closed = 1 }, "Other")
      advance(10)
      assert.same({}, sends("O"))
      assert.same({}, sends("D"))
    end)

    it("WITHDRAW drops the author", function()
      engine:Receive("W", { author = IVAN }, "Ivan")
      assert.is_nil(book:Status("ninjaboy"))
    end)

    it("hands a DATA to opts.apply when given, with the deliverer's key", function()
      local got = {}
      newEngine({ apply = function(g, d, via, name) got[#got + 1] = { g, d.author, via, name } end })
      engine:Start()
      engine:Receive("D", ivanData(0, 1, { entry("x", "negative", 1) }), "Troll")
      assert.same({ { G, IVAN, "troll", "Troll" } }, got)
    end)
  end)

  describe("SE-privacy (Final review)", function()
    it("SE-ready: nothing of the player's own is published before the guild roster is known", function()
      local ready = false
      newEngine({ ready = function() return ready end })
      engine:Start()
      shared.dina = noteOf("dina")
      engine:OwnChanged()
      advance(30)
      assert.same({}, sends("D"))
      ready = true
      engine:OwnChanged()
      advance(3)
      assert.equals(1, #sends("D"))
    end)

    it("SE-relay-member: a relayed open lane leaves out a note about a current guild member", function()
      engine:Start()
      advance(30)
      book:Apply(G, ivanData(0, 2, { entry("dina", "negative", 1), entry("goodguy", "positive", 2) }), "ivan")
      members.dina = true
      sent = {}
      engine:Receive("H", { me = "trolltro", digest = {} }, "Troll")
      advance(10)
      local d = sends("D")
      local keys = {}
      for _, s in ipairs(d) do
        if s.payload.author == IVAN then for _, e in ipairs(s.payload.notes) do keys[#keys + 1] = e.key end end
      end
      assert.same({ "goodguy" }, keys)
    end)
  end)

  describe("SE-heal", function()
    it("a forged entry under our id raises our counter past it and sends the true state again", function()
      engine:Start()
      advance(30)
      shared.a = noteOf("a", "negative")
      engine:OwnChanged()
      advance(3)
      sent = {}
      engine:Receive("D", { author = sync.id, name = "Mirela", lane = "open", from = 0, to = 7,
        notes = { { key = "a", name = "A", status = "positive", comment = "", counter = 7 } }, gone = {} }, "Troll")
      advance(1)
      local d = sends("D")
      assert.equals(1, #d)
      assert.equals(0, d[1].payload.from)
      assert.equals(8, d[1].payload.to)
      assert.equals("negative", d[1].payload.notes[1].status)
      assert.equals(8, d[1].payload.notes[1].counter)
      assert.equals(8, sync.counter)
    end)

    it("an older true version relayed late changes nothing", function()
      engine:Start()
      advance(30)
      shared.a = noteOf("a", "negative")
      engine:OwnChanged()
      advance(3)
      shared.a = noteOf("a", "positive")
      engine:OwnChanged()
      advance(3)
      sent = {}
      engine:Receive("D", { author = sync.id, name = "Mirela", lane = "open", from = 0, to = 1,
        notes = { { key = "a", name = "A", status = "negative", comment = "", counter = 1 } }, gone = {} }, "Troll")
      advance(3)
      assert.same({}, sent)
    end)
  end)

  describe("SE-stop", function()
    it("Stop sends one WITHDRAW and nothing after it", function()
      engine:Start()
      shared.a = noteOf("a")
      engine:OwnChanged()
      engine:Stop()
      advance(60)
      assert.equals(1, #sent)
      assert.equals("W", sent[1].kind)
      assert.same({ author = sync.id }, sent[1].payload)
      engine:Receive("H", { me = "trolltro", digest = {} }, "Troll")
      advance(60)
      assert.equals(1, #sent)
    end)

    it("SE-restart: a job from before a Stop never runs after the next Start", function()
      engine:Start()
      engine:Stop()
      engine:Start()
      advance(30)
      assert.equals(1, #sends("H"))
    end)

    it("Hello sends a HELLO at once", function()
      engine:Start()
      engine:Hello()
      assert.equals(1, #sends("H"))
    end)
  end)
end)
