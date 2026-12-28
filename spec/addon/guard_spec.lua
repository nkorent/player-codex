local ui = require("spec.helpers.ui")
local secret = require("spec.helpers.secret")
local guard_ring = require("spec.helpers.guard_ring")
local contained = require("spec.helpers.contained")
local rules = require("spec.helpers.static_rules")

-- Failure-path specs acknowledge the entries they expect (or call allow()), so the
-- global empty-ring check (spec/helpers/busted_helper.lua) still guards the rest.
-- Never assert.equals on a secret sentinel: use rawequal.
describe("Guard", function()
  local ns, env, fake, Guard, T

  -- Guard on its own: every file before Init, so nothing starts Guard at login.
  local function load(opts)
    opts = opts or {}
    if opts.files == nil then opts.files = ui.filesBefore("Core/Init.lua") end
    ns, env, fake = ui.load(opts)
    Guard = ns.Guard
    T = env.Enum and env.Enum.AddOnRestrictionType
  end

  local function pack(...) return { n = select("#", ...), ... } end

  local function throw(msg) return function() error(msg, 0) end end

  -- Acknowledges every entry now in the ring and returns them.
  local function expectErrors(n)
    local ring = Guard.Errors()
    assert.equals(n, #ring)
    for _, e in ipairs(ring) do guard_ring.acknowledge(e) end
    return ring
  end

  local QUERY = "C_RestrictedActions.IsAddOnRestrictionActive"
  local function queries()
    local n = 0
    for _, call in ipairs(fake.apiCalls) do
      if call[1] == QUERY then n = n + 1 end
    end
    return n
  end

  local function isGuardFrame(w) return w.events.PLAYER_ENTERING_WORLD == true end
  local function guardFrame() return fake.find(isGuardFrame) end

  -- Chat locked with exactly these restrictions listed, after Start.
  local function locks(expected)
    Guard.Start()
    assert.is_true(Guard.IsChatLocked())
    assert.same(expected, Guard.ActiveRestrictions())
  end

  before_each(function() load() end)

  describe("loading", function()
    it("makes no restriction query and creates no frame", function()
      assert.is_table(Guard)
      assert.same({}, fake.apiCalls)
      assert.is_nil(fake.find(function(w) return w.events and next(w.events) ~= nil end))
    end)

    it("treats chat as locked before the first refresh", function()
      assert.is_true(Guard.IsChatLocked())
    end)
  end)

  describe("Safe", function()
    it("passes arguments and results through, nil holes included", function()
      local f = Guard.Safe(function(...) return ... end)
      local r = pack(f(1, nil, 3, nil))
      assert.equals(4, r.n)
      assert.same({ n = 4, 1, nil, 3, nil }, r)
    end)

    describe("on the success path", function()
      -- KB the heap grows over 20000 successful calls of f. A per-call args table and
      -- closure (the re-entrant slow path) would grow it by several MB.
      local function growth(f)
        local a = {}
        for _ = 1, 100 do f(1, a, 3, "x", 5, a, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17) end
        collectgarbage("collect")
        collectgarbage("stop")
        local before = collectgarbage("count")
        for _ = 1, 20000 do f(1, a, 3, "x", 5, a, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17) end
        local grown = collectgarbage("count") - before
        collectgarbage("restart")
        return grown
      end

      -- Wrapped chat filters run per message, so the wrapper must not make garbage.
      it("allocates nothing per call", function()
        local grown = growth(Guard.Safe(function(...) return ... end, Guard.PassThrough))
        assert.is_true(grown < 64, "grew " .. grown .. " KB")
      end)

      -- A failure must hand the slot back, or every later call takes the slow path.
      for _, case in ipairs({
        { "a function fallback", Guard.PassThrough },
        { "fallback values", "fb" },
        { "no fallback" },
      }) do
        it("allocates nothing again after a failure with " .. case[1], function()
          local fail = true
          local f = Guard.Safe(function(...)
            if fail then error("boom", 0) end
            return ...
          end, case[2])
          f(1)
          fail = false
          local grown = growth(f)
          assert.is_true(grown < 64, "grew " .. grown .. " KB")
          expectErrors(1)
        end)
      end

      it("keeps nil holes and the argument count after a failed call", function()
        local fail = true
        local f = Guard.Safe(function(...)
          if fail then error("boom", 0) end
          return ...
        end, Guard.PassThrough)
        assert.same({ n = 3, "a", nil, "c" }, pack(f("a", nil, "c")))
        fail = false
        assert.same({ n = 1, "z" }, pack(f("z")))
        assert.same({ n = 0 }, pack(f()))
        expectErrors(1)
      end)

      it("handles re-entrant calls of the same wrapper", function()
        local f
        f = Guard.Safe(function(depth, ...)
          if depth == 0 then return "inner", ... end
          local inner = pack(f(0, "n", nil))
          assert.same({ n = 3, "inner", "n", nil }, inner)
          return depth, ...
        end)
        assert.same({ n = 3, 1, "x", nil }, pack(f(1, "x", nil)))
      end)

      it("replays each call's own arguments to a function fallback when re-entered", function()
        local got, inner = {}, nil
        local f
        f = Guard.Safe(function(depth, ...)
          if depth == 0 then error("inner boom", 0) end
          inner = pack(f(depth - 1, "own", nil))
          error("outer boom", 0)
        end, function(...)
          got[#got + 1] = pack(...)
          return "fb", ...
        end)
        assert.same({ n = 4, "fb", 1, "a", nil }, pack(f(1, "a", nil)))
        assert.same({ { n = 3, 0, "own", nil }, { n = 3, 1, "a", nil } }, got)
        assert.same({ n = 4, "fb", 0, "own", nil }, inner)
        local ring = expectErrors(2)
        assert.equals("inner boom", ring[1].msg)
        assert.equals("outer boom", ring[2].msg)
      end)

      it("returns the fallback values, trailing nils included, when a re-entered call fails", function()
        local inner
        local f
        f = Guard.Safe(function(depth)
          if depth == 0 then error("inner boom", 0) end
          inner = pack(f(0))
          return "outer ok"
        end, "fb", nil)
        assert.equals("outer ok", f(1))
        assert.same({ n = 2, "fb", nil }, inner)
        expectErrors(1)
      end)

      it("records a re-entered fallback's own failure and returns nothing", function()
        local inner
        local f
        f = Guard.Safe(function(depth)
          if depth == 0 then error("inner boom", 0) end
          inner = pack(f(0))
          return "outer ok"
        end, function(depth)
          if depth == 0 then error("fallback boom", 0) end
        end)
        assert.equals("outer ok", f(1))
        assert.same({ n = 0 }, inner)
        local ring = expectErrors(2)
        assert.equals("fallback boom", ring[2].msg)
      end)
    end)

    describe("IsWrapped", function()
      it("is true for a Safe wrapper", function()
        assert.is_true(Guard.IsWrapped(Guard.Safe(function() end)))
      end)

      it("is false for anything else", function()
        local f = function() end
        assert.is_false(Guard.IsWrapped(f))
        assert.is_false(Guard.IsWrapped(Guard.PassThrough))
        assert.is_false(Guard.IsWrapped(nil))
        assert.is_false(Guard.IsWrapped("x"))
        assert.is_false(Guard.IsWrapped({}))
      end)

      it("is false for a secret value, without raising", function()
        assert.is_false(Guard.IsWrapped(secret.new("boolean")))
      end)
    end)

    it("returns the fallback, records one entry and reports nothing when fn throws", function()
      local handler = ui.spy(env, "geterrorhandler")
      local f = Guard.Safe(throw("boom"), "fb")
      assert.equals("fb", f())
      assert.equals(0, handler.n)
      assert.same({}, env.errors)
      local e = expectErrors(1)[1]
      assert.matches("boom", e.msg, 1, true)
      assert.equals(1234, e.time)
      assert.is_string(e.stack)
    end)

    it("stamps time 0 when time() returns something that is not a number", function()
      for _, bad in ipairs({ "noon", true }) do
        env.time = function() return bad end
        Guard.Safe(throw("boom"))()
      end
      env.time = function() return {} end
      assert.has_no.errors(function() Guard.Safe(throw("boom"))() end)
      local ring = expectErrors(3)
      for _, e in ipairs(ring) do assert.equals(0, e.time) end
    end)

    it("records the stack from the frame that raised, not from its own handler", function()
      local raiser = function() error("boom", 0) end
      Guard.Safe(raiser)()
      expectErrors(1)
      local where = Guard.DebugReport()[#Guard.DebugReport()]
      assert.matches("^    spec/addon/guard_spec%.lua:%d+:", where)
    end)

    it("returns every fallback value", function()
      local r = pack(Guard.Safe(throw("boom"), false, "x")())
      assert.same({ n = 2, false, "x" }, r)
      expectErrors(1)
    end)

    it("returns trailing nil fallback values", function()
      assert.same({ n = 3, "x", nil, nil }, pack(Guard.Safe(throw("boom"), "x", nil, nil)()))
      assert.same({ n = 1, nil }, pack(Guard.Safe(throw("boom"), nil)()))
      expectErrors(2)
    end)

    it("returns nothing without a fallback", function()
      assert.equals(0, select("#", Guard.Safe(throw("boom"))()))
      expectErrors(1)
    end)

    it("calls a function fallback with the original arguments", function()
      local got
      local f = Guard.Safe(throw("boom"), function(...)
        got = pack(...)
        return "from fallback"
      end)
      assert.equals("from fallback", f("a", nil, "c"))
      assert.same({ n = 3, "a", nil, "c" }, got)
      expectErrors(1)
    end)

    it("records the fallback's own failure and returns nothing", function()
      local f = Guard.Safe(throw("boom"), throw("fallback boom"))
      assert.equals(0, select("#", f()))
      local ring = expectErrors(2)
      assert.matches("fallback boom", ring[2].msg, 1, true)
      assert.same({}, env.errors)
    end)

    it("records the stack when debugstack works", function()
      load({ globals = { debugstack = function() return "a\nb" end } })
      Guard.Safe(throw("boom"))()
      assert.equals("a\nb", expectErrors(1)[1].stack)
    end)

    for name, value in pairs({ ["nil"] = false, ["a table"] = {}, ["a number"] = 7 }) do
      it("records no stack when debugstack returns " .. name, function()
        load({ globals = { debugstack = function() if value then return value end end } })
        Guard.Safe(throw("boom"))()
        local e = expectErrors(1)[1]
        assert.matches("boom", e.msg, 1, true)
        assert.is_nil(e.stack)
        assert.has_no.errors(function() Guard.DebugReport() end)
      end)
    end

    it("still records the message when debugstack throws", function()
      load({ globals = { debugstack = throw("no stack") } })
      Guard.Safe(throw("boom"))()
      local e = expectErrors(1)[1]
      assert.matches("boom", e.msg, 1, true)
      assert.is_nil(e.stack)
    end)

    for _, kind in ipairs({ "string", "number", "boolean" }) do
      it("records a " .. kind .. " secret error as the unreadable placeholder, without raising", function()
        local s = secret.new(kind)
        Guard.Safe(function() error(s, 0) end)()
        local e = expectErrors(1)[1]
        assert.equals("string", type(e.msg))
        assert.equals("(unreadable)", e.msg)
        assert.is_true(fake.secretCalls.vetted(s))
        assert.has_no.errors(function() Guard.DebugReport() end)
      end)
    end

    it("records a table error through tostring", function()
      local t = setmetatable({}, { __tostring = function() return "table error" end })
      Guard.Safe(function() error(t) end)()
      assert.equals("table error", expectErrors(1)[1].msg)
    end)
  end)

  describe("PassThrough", function()
    it("returns its arguments, nil holes included", function()
      assert.same({ n = 3, 1, nil, 3 }, pack(Guard.PassThrough(1, nil, 3)))
    end)

    it("as a fallback returns exactly the call's arguments", function()
      local sender = Guard.Safe(throw("boom"), Guard.PassThrough)
      assert.same({ n = 1, "decoratedName" }, pack(sender("decoratedName")))
      local message = Guard.Safe(throw("boom"), Guard.PassThrough)
      assert.same({ n = 3, false, "msg", "Bob" }, pack(message(false, "msg", "Bob")))
      expectErrors(2)
    end)

    it("returns a secret argument untouched", function()
      local s = secret.new("string")
      local f = Guard.Safe(throw("boom"), Guard.PassThrough)
      assert.is_true(rawequal(s, (f(s))))
      expectErrors(1)
    end)
  end)

  describe("error ring", function()
    it("keeps the newest 20 of 21 errors", function()
      for i = 1, 21 do Guard.Safe(throw("e" .. i))() end
      local ring = expectErrors(20)
      assert.equals("e2", ring[1].msg)
      assert.equals("e21", ring[20].msg)
    end)

    it("hands out a copy that keeps the entries themselves", function()
      Guard.Safe(throw("boom"))()
      local a, b = Guard.Errors(), Guard.Errors()
      assert.are_not.equal(a, b)
      assert.equals(a[1], b[1])
      a[1] = nil
      assert.equals(1, #Guard.Errors())
      expectErrors(1)
    end)
  end)

  -- 1.5.0 (the owner, 2026-12-28: "imamo logs file sto ne? sto ne moze u njega zapisati"): the ring lives in
  -- the SavedVariables (Store's log section, handed over by Init), so /playercodex debug still shows an
  -- error from before a /reload or a login, with the version that caught it.
  describe("error log", function()
    -- 1.5.0 (TASK-058): the report names the version, since Report a bug sends it to the developer
    it("EL-version: the report's second line names the version UseLog was given, unknown before", function()
      assert.equals("Version: unknown", Guard.DebugReport()[2])
      Guard.UseLog({}, "1.5.0")
      assert.equals("Version: 1.5.0", Guard.DebugReport()[2])
      assert.equals("Player Codex debug", Guard.DebugReport()[1])
    end)

    it("EL-use: records into the table it is given, stamped with the version", function()
      local log = {}
      Guard.UseLog(log, "1.5.0")
      Guard.Safe(throw("boom"))()
      local ring = expectErrors(1)
      assert.equals(log[1], ring[1])
      assert.equals("boom", log[1].msg)
      assert.equals("1.5.0", log[1].version)
    end)

    it("EL-move: an error caught before the log is handed over moves into it, stamped", function()
      Guard.Safe(throw("early"))()
      local log = {}
      Guard.UseLog(log, "1.5.0")
      assert.equals(1, #log)
      assert.equals("early", log[1].msg)
      assert.equals("1.5.0", log[1].version)
      assert.equals(log[1], expectErrors(1)[1])
    end)

    it("EL-keep: the log's earlier errors stay first, and the newest 20 are kept", function()
      local log = {}
      for i = 1, 19 do log[i] = { time = i, msg = "old" .. i, version = "1.4.0" } end
      Guard.UseLog(log, "1.5.0")
      Guard.Safe(throw("new1"))()
      Guard.Safe(throw("new2"))()
      local ring = expectErrors(20)
      assert.equals(20, #log)
      assert.equals("old2", ring[1].msg)
      assert.equals("1.4.0", ring[1].version)
      assert.equals("new2", ring[20].msg)
      assert.equals("1.5.0", ring[20].version)
    end)

    it("EL-cap: a saved log longer than 20 keeps its newest 20", function()
      local log = {}
      for i = 1, 25 do log[i] = { time = i, msg = "old" .. i } end
      Guard.UseLog(log, "1.5.0")
      local ring = expectErrors(20)
      assert.equals(20, #log)
      assert.equals("old6", ring[1].msg)
      assert.equals("old25", ring[20].msg)
    end)

    it("EL-repair: an entry of the wrong shape is dropped, a field of the wrong type cleared", function()
      local log = { "x", { time = 1, msg = "a" }, { time = "2", msg = "b" }, { time = 3 },
        { time = 4, msg = "d", stack = 5, version = 6 }, { time = 5, msg = "e", stack = "s", version = "1.4.0" } }
      Guard.UseLog(log, "1.5.0")
      local ring = expectErrors(3)
      assert.same({ "a", "d", "e" }, { ring[1].msg, ring[2].msg, ring[3].msg })
      assert.is_nil(ring[2].stack)
      assert.is_nil(ring[2].version)
      assert.equals("s", ring[3].stack)
      assert.equals("1.4.0", ring[3].version)
      assert.equals(3, #log)
    end)

    it("EL-stack: a stack is kept to its first STACK_MAX bytes", function()
      load({ globals = { debugstack = function() return ("x"):rep(5000) end } })
      Guard.UseLog({}, "1.5.0")
      Guard.Safe(throw("boom"))()
      assert.equals(1000, Guard.STACK_MAX)
      assert.equals(Guard.STACK_MAX, #expectErrors(1)[1].stack)
    end)

    it("EL-none: without a table the errors stay in memory", function()
      Guard.UseLog(nil, "1.5.0")
      Guard.UseLog("log", "1.5.0")
      Guard.Safe(throw("boom"))()
      assert.equals("boom", expectErrors(1)[1].msg)
    end)
  end)

  describe("CanRead", function()
    it("asks canaccessvalue when it exists", function()
      local calls = fake.secretCalls
      local access, secretCalls = calls.canaccessvalue, calls.issecretvalue
      assert.is_false(Guard.CanRead(secret.new("string")))
      assert.is_false(Guard.CanRead(secret.new("boolean")))
      assert.is_true(Guard.CanRead("Bob"))
      assert.is_true(Guard.CanRead(nil))
      assert.equals(access + 4, calls.canaccessvalue)
      assert.equals(secretCalls, calls.issecretvalue)
    end)

    it("falls back to issecretvalue", function()
      load({ without = { "canaccessvalue" } })
      local before = fake.secretCalls.issecretvalue
      assert.is_false(Guard.CanRead(secret.new("number")))
      assert.is_true(Guard.CanRead("Bob"))
      assert.equals(before + 2, fake.secretCalls.issecretvalue)
    end)

    it("reads everything as readable without either API, never touching the value", function()
      load({ without = { "canaccessvalue", "issecretvalue" } })
      assert.is_true(Guard.CanRead(secret.new("string")))
      assert.is_true(Guard.CanRead("Bob"))
    end)

    for name, value in pairs({ ["nil"] = false, ["a number"] = 1, ["a string"] = "yes" }) do
      it("is false when canaccessvalue returns " .. name .. " instead of a boolean", function()
        env.canaccessvalue = function() if value then return value end end
        assert.is_false(Guard.CanRead("Bob"))
      end)

      it("is false when issecretvalue returns " .. name .. " instead of a boolean", function()
        load({ without = { "canaccessvalue" } })
        env.issecretvalue = function() if value then return value end end
        assert.is_false(Guard.CanRead("Bob"))
      end)
    end

    it("is false when canaccessvalue raises", function()
      env.canaccessvalue = throw("no access")
      assert.is_false(Guard.CanRead("Bob"))
    end)

    it("is false when issecretvalue raises", function()
      load({ without = { "canaccessvalue" } })
      env.issecretvalue = throw("no answer")
      assert.is_false(Guard.CanRead("Bob"))
    end)
  end)

  describe("CanReadAll", function()
    it("is true when every argument is readable, nil holes included", function()
      assert.is_true(Guard.CanReadAll("a", nil, "b"))
      assert.is_true(Guard.CanReadAll())
    end)

    it("is false when any argument is unreadable", function()
      local s = secret.new("string")
      assert.is_false(Guard.CanReadAll(s, "a"))
      assert.is_false(Guard.CanReadAll("a", s))
      assert.is_false(Guard.CanReadAll("a", nil, s))
    end)
  end)

  describe("restriction state", function()
    for _, kind in ipairs({ "Encounter", "ChallengeMode", "PvPMatch", "Map", "Chat" }) do
      it("locks chat when only " .. kind .. " is active", function()
        fake.restrictions[T[kind]] = true
        locks({ kind })
      end)
    end

    it("does not lock chat when only Combat is active", function()
      fake.restrictions[T.Combat] = true
      Guard.Start()
      assert.is_false(Guard.IsChatLocked())
      assert.same({}, Guard.ActiveRestrictions())
    end)

    it("lists every active restriction in a fixed order", function()
      fake.restrictions[T.Chat] = true
      fake.restrictions[T.PvPMatch] = true
      locks({ "PvPMatch", "Chat" })
    end)

    it("unlocks chat when nothing is active", function()
      Guard.Start()
      assert.is_false(Guard.IsChatLocked())
      assert.same({}, Guard.ActiveRestrictions())
    end)

    it("hands out a copy of the active list", function()
      fake.restrictions[T.Map] = true
      Guard.Start()
      Guard.ActiveRestrictions()[1] = "changed"
      assert.same({ "Map" }, Guard.ActiveRestrictions())
    end)

    describe("fails closed", function()
      it("when C_RestrictedActions does not exist", function()
        load({ without = { "C_RestrictedActions" } })
        locks({})
      end)

      it("when IsAddOnRestrictionActive does not exist", function()
        env.C_RestrictedActions = {}
        locks({})
      end)

      it("when Enum.AddOnRestrictionType does not exist", function()
        env.Enum.AddOnRestrictionType = nil
        locks({})
      end)

      it("when a restriction type is missing from the enum", function()
        env.Enum.AddOnRestrictionType.Map = nil
        locks({})
      end)

      it("when a query throws, recording nothing", function()
        fake.restrictions[T.Chat] = throw("query failed")
        locks({})
        assert.equals(0, #Guard.Errors())
      end)

      it("when a query returns an unreadable boolean, vetting it before any use", function()
        local s = secret.new("boolean")
        fake.restrictions[T.Map] = s
        locks({})
        -- `on == true` on a secret raises on the client but not in Lua 5.1, so the
        -- contract is checked directly: the result went through canaccessvalue.
        assert.is_true(fake.secretCalls.vetted(s))
      end)

      it("when a query returns something other than a boolean", function()
        fake.restrictions[T.Encounter] = 1
        locks({})
      end)
    end)

    it("does not lock chat on an unreadable Combat result alone", function()
      fake.restrictions[T.Combat] = secret.new("boolean")
      Guard.Start()
      assert.is_false(Guard.IsChatLocked())
    end)
  end)

  describe("Start and events", function()
    it("creates one frame for the three events, with a Safe OnEvent", function()
      Guard.Start()
      local f = guardFrame()
      assert.is_true(f:IsEventRegistered("ZONE_CHANGED_NEW_AREA"))
      assert.is_true(f:IsEventRegistered("ADDON_RESTRICTION_STATE_CHANGED"))
      assert.is_true(Guard.IsWrapped(f:GetScript("OnEvent")))
    end)

    it("creates its frame only once", function()
      Guard.Start()
      Guard.Start()
      assert.equals(1, #fake.findAll(isGuardFrame))
    end)

    it("refreshes immediately", function()
      Guard.Start()
      assert.equals(5, queries())
    end)

    for _, event in ipairs({ "PLAYER_ENTERING_WORLD", "ZONE_CHANGED_NEW_AREA" }) do
      it("refreshes synchronously on " .. event, function()
        Guard.Start()
        fake.restrictions[T.Encounter] = true
        fake.fire(event)
        assert.is_true(Guard.IsChatLocked())
        assert.equals(10, queries())
      end)
    end

    describe("ADDON_RESTRICTION_STATE_CHANGED", function()
      local State
      before_each(function() State = env.Enum.AddOnRestrictionState end)

      -- The client fires the event before a restriction becomes active, and every
      -- query reads false while it is dispatched (fake.changeRestriction).
      it("locks at once and re-checks one frame later, since the query reads false during dispatch", function()
        Guard.Start()
        local before = queries()
        fake.changeRestriction(T.PvPMatch, true)
        assert.equals(before, queries())
        assert.is_true(Guard.IsChatLocked())
        fake.flush()
        assert.equals(before + 5, queries())
        assert.is_true(Guard.IsChatLocked())
        assert.same({ "PvPMatch" }, Guard.ActiveRestrictions())
      end)

      it("unlocks on the re-check after the restriction ended", function()
        fake.restrictions[T.PvPMatch] = true
        Guard.Start()
        fake.changeRestriction(T.PvPMatch, false)
        assert.is_true(Guard.IsChatLocked())
        fake.flush()
        assert.is_false(Guard.IsChatLocked())
      end)

      it("re-checks once for several events in one frame", function()
        Guard.Start()
        local before = queries()
        fake.changeRestriction(T.Encounter, true)
        fake.changeRestriction(T.Map, true)
        fake.fire("ADDON_RESTRICTION_STATE_CHANGED", T.Map, State.Active)
        fake.flush()
        assert.equals(before + 5, queries())
        assert.same({ "Encounter", "Map" }, Guard.ActiveRestrictions())
      end)

      it("re-checks again on a later frame's events", function()
        Guard.Start()
        local before = queries()
        fake.changeRestriction(T.PvPMatch, true)
        fake.flush()
        assert.same({ "PvPMatch" }, Guard.ActiveRestrictions())
        fake.changeRestriction(T.PvPMatch, false)
        assert.is_true(Guard.IsChatLocked())
        fake.flush()
        assert.is_false(Guard.IsChatLocked())
        assert.equals(before + 10, queries())
      end)

      it("defers the re-check to the next frame, by a delay of 0", function()
        Guard.Start()
        fake.changeRestriction(T.Chat, true)
        assert.same({ 0 }, fake.timerDelays)
      end)

      it("stays locked when C_Timer has no After until the next refresh", function()
        Guard.Start()
        env.C_Timer = {}
        fake.fire("ADDON_RESTRICTION_STATE_CHANGED", T.Chat, State.Inactive)
        assert.is_true(Guard.IsChatLocked())
        assert.equals(0, #Guard.Errors())
        fake.fire("PLAYER_ENTERING_WORLD")
        assert.is_false(Guard.IsChatLocked())
      end)

      it("stays locked without C_Timer until the next refresh", function()
        Guard.Start()
        env.C_Timer = nil
        fake.fire("ADDON_RESTRICTION_STATE_CHANGED", T.Chat, State.Inactive)
        assert.is_true(Guard.IsChatLocked())
        assert.equals(0, #Guard.Errors())
        fake.fire("PLAYER_ENTERING_WORLD")
        assert.is_false(Guard.IsChatLocked())
      end)
    end)

    -- Each event is registered on its own: one the client rejects (an event a flavor
    -- lacks) must not cost the others.
    for _, failing in ipairs({ "PLAYER_ENTERING_WORLD", "ADDON_RESTRICTION_STATE_CHANGED" }) do
      it("registers the other events when RegisterEvent throws for " .. failing, function()
        local create = env.CreateFrame
        env.CreateFrame = function(...)
          local f = create(...)
          local register = f.RegisterEvent
          f.RegisterEvent = function(self, e)
            if e == failing then error("no such event: " .. e) end
            return register(self, e)
          end
          return f
        end
        assert.has_no.errors(function() Guard.Start() end)
        assert.is_false(Guard.IsChatLocked())
        fake.restrictions[T.Chat] = true
        fake.fire("ZONE_CHANGED_NEW_AREA")
        assert.is_true(Guard.IsChatLocked())
      end)
    end

    it("raises nothing under strict_safe through a full restriction cycle", function()
      load({ strict_safe = true })
      assert.has_no.errors(function()
        Guard.Start()
        fake.changeRestriction(T.Chat, true)
        fake.flush()
        fake.changeRestriction(T.Chat, false)
        fake.flush()
      end)
      assert.is_false(Guard.IsChatLocked())
    end)
  end)

  describe("OnChange", function()
    local calls
    local function subscriber(...) calls[#calls + 1] = pack(...) end
    before_each(function() calls = {} end)

    it("notifies subscribers of a change with the lock and the active list", function()
      Guard.Start()
      Guard.OnChange(subscriber)
      fake.restrictions[T.PvPMatch] = true
      fake.fire("PLAYER_ENTERING_WORLD")
      assert.same({ { n = 2, true, { "PvPMatch" } } }, calls)
    end)

    it("notifies when the active list changes while the lock stays on", function()
      fake.restrictions[T.PvPMatch] = true
      Guard.Start()
      Guard.OnChange(subscriber)
      fake.restrictions[T.Chat] = true
      fake.fire("PLAYER_ENTERING_WORLD")
      assert.same({ { n = 2, true, { "PvPMatch", "Chat" } } }, calls)
    end)

    it("does not notify when nothing changed", function()
      Guard.Start()
      Guard.OnChange(subscriber)
      fake.fire("ZONE_CHANGED_NEW_AREA")
      fake.changeRestriction(T.Combat, true)
      fake.flush()
      assert.same({}, calls)
    end)

    it("hands each subscriber its own copy of the active list", function()
      fake.restrictions[T.Map] = true
      Guard.Start()
      Guard.OnChange(function(_, active) active[1] = "changed"; active[2] = "Injected" end)
      Guard.OnChange(subscriber)
      fake.restrictions[T.Chat] = true
      fake.fire("PLAYER_ENTERING_WORLD")
      assert.same({ "Map", "Chat" }, calls[1][2])
      assert.same({ "Map", "Chat" }, Guard.ActiveRestrictions())
    end)

    it("calls a subscriber added during a notification from the next change on", function()
      Guard.Start()
      local added = false
      Guard.OnChange(function()
        if not added then
          added = true
          Guard.OnChange(subscriber)
        end
      end)
      fake.restrictions[T.Chat] = true
      fake.fire("PLAYER_ENTERING_WORLD")
      assert.same({}, calls)
      fake.restrictions[T.Chat] = false
      fake.fire("PLAYER_ENTERING_WORLD")
      assert.same({ { n = 2, false, {} } }, calls)
    end)

    it("keeps notifying and refreshing when a subscriber throws", function()
      Guard.Start()
      Guard.OnChange(throw("bad subscriber"))
      Guard.OnChange(subscriber)
      fake.restrictions[T.Chat] = true
      fake.fire("PLAYER_ENTERING_WORLD")
      assert.equals(1, #calls)
      assert.is_true(Guard.IsChatLocked())
      assert.matches("bad subscriber", expectErrors(1)[1].msg, 1, true)
    end)

    it("ignores a subscriber that is not a function", function()
      Guard.Start()
      Guard.OnChange("not a function")
      Guard.OnChange(nil)
      Guard.OnChange(subscriber)
      fake.restrictions[T.Chat] = true
      assert.has_no.errors(function() fake.fire("PLAYER_ENTERING_WORLD") end)
      assert.equals(1, #calls)
    end)
  end)

  describe("Record", function()
    it("shows a note in DebugReport without touching the error ring", function()
      Guard.Record("ElvUI adapter disabled: CH missing")
      assert.equals(0, #Guard.Errors())
      local lines = Guard.DebugReport()
      assert.is_truthy(table.concat(lines, "\n"):find("\n  - ElvUI adapter disabled: CH missing", 1, true))
    end)

    it("keeps the first 20 distinct notes", function()
      for i = 1, 21 do Guard.Record("note " .. i) end
      local lines = Guard.DebugReport()
      local notes = {}
      for _, line in ipairs(lines) do
        local n = line:match("^  %- note (%d+)$")
        if n then notes[#notes + 1] = tonumber(n) end
      end
      assert.equals(20, #notes)
      assert.equals(1, notes[1])
      assert.equals(20, notes[20])
    end)

    it("shows a repeated note once", function()
      Guard.Record("same note")
      Guard.Record("same note")
      local _, count = table.concat(Guard.DebugReport(), "\n"):gsub("same note", "")
      assert.equals(1, count)
    end)

    it("records an unreadable or non-string note as a placeholder, without raising", function()
      assert.has_no.errors(function()
        Guard.Record(secret.new("string"))
        Guard.Record({})
      end)
      local text = table.concat(Guard.DebugReport(), "\n")
      assert.is_truthy(text:find("  - (unreadable)", 1, true))
    end)
  end)

  describe("DebugReport", function()
    local function report() return table.concat(Guard.DebugReport(), "\n") end
    local function shows(text, s) assert.is_truthy((s or report()):find(text, 1, true), "missing: " .. text) end

    it("lists the client, restrictions, cached lock, adapters, notes and errors", function()
      fake.restrictions[T.PvPMatch] = true
      fake.restrictions[T.Combat] = true
      fake.secretRestrictions = true
      Guard.Start()
      Guard.Record("ElvUI adapter disabled: CH missing")
      Guard.Safe(throw("boom"))()
      expectErrors(1)
      local text = report()
      assert.equals("Player Codex debug", Guard.DebugReport()[1])
      for _, line in ipairs({
        "Client: 1.60.1 (build 71139, interface 16001)",
        "Secret restrictions: yes",
        "Combat=on", "PvPMatch=on", "Chat=off", "Encounter=off",
        "Chat locked (cached): yes",
        "Adapters: none",
        "Notes:\n  - ElvUI adapter disabled: CH missing",
        "Recent errors: 1",
        "  [1970-01-01 00:20:34] boom",
      }) do shows(line, text) end
    end)

    it("has no Notes section without notes", function()
      assert.is_nil(report():find("Notes:", 1, true))
      Guard.Record("a note")
      shows("Notes:\n  - a note")
    end)

    it("says when there are no errors", function()
      shows("Recent errors: none")
    end)

    it("lists the adapters from the adapter source", function()
      Guard.SetAdapterSource(function() return { "ElvUI", "Prat" } end)
      shows("Adapters: ElvUI, Prat")
    end)

    it("shows none when the adapter source returns an empty list", function()
      Guard.SetAdapterSource(function() return {} end)
      shows("Adapters: none")
    end)

    it("shows an unreadable adapter name as unknown, without raising", function()
      Guard.SetAdapterSource(function() return { "ElvUI", secret.new("string"), secret.new("number") } end)
      local text
      assert.has_no.errors(function() text = report() end)
      shows("Adapters: ElvUI, unknown, unknown", text)
    end)

    it("shows unknown adapters when the source throws", function()
      Guard.SetAdapterSource(throw("no adapters"))
      shows("Adapters: unknown")
      assert.equals(0, #Guard.Errors())
    end)

    it("shows unknown for missing client APIs, without raising", function()
      load({ without = { "C_RestrictedActions", "C_Secrets", "GetBuildInfo" } })
      local text
      assert.has_no.errors(function() text = report() end)
      shows("Client: unknown (build unknown, interface unknown)", text)
      shows("Secret restrictions: unknown", text)
      shows("Combat=unknown", text)
      shows("Chat=unknown", text)
    end)

    it("shows unknown for unreadable client values of their real types, without raising", function()
      local version, build, interface = secret.new("string"), secret.new("string"), secret.new("number")
      env.GetBuildInfo = function() return version, build, "Nov 1 2026", interface end
      local has = secret.new("boolean")
      fake.secretRestrictions = has
      fake.restrictions[T.Combat] = secret.new("boolean")
      local text
      assert.has_no.errors(function() text = report() end)
      shows("Client: unknown (build unknown, interface unknown)", text)
      shows("Secret restrictions: unknown", text)
      shows("Combat=unknown", text)
      -- `has == true` cannot raise in Lua 5.1, so check the value was vetted first.
      assert.is_true(fake.secretCalls.vetted(has))
    end)

    it("shows unknown for the whole client line when any build value is unreadable", function()
      env.GetBuildInfo = function() return "1.60.1", "71139", secret.new("string"), 16001 end
      shows("Client: unknown (build unknown, interface unknown)")
    end)

    it("shows the first stack line outside the C side", function()
      load({ globals = { debugstack = function()
        return "[C]: in function 'error'\nInterface/AddOns/PlayerCodex/Core/Store.lua:10: in function 'Save'\n..."
      end } })
      Guard.Safe(throw("boom"))()
      expectErrors(1)
      shows("\n    Interface/AddOns/PlayerCodex/Core/Store.lua:10: in function 'Save'")
    end)
  end)

  describe("containment", function()
    it("contains a failing C_Timer.After and does not stay pending", function()
      Guard.Start()
      contained.assert_contained(function() fake.changeRestriction(T.Chat, true) end,
        { ns = ns, env = env, fail = { { env.C_Timer, "After" } } })
      assert.is_true(Guard.IsChatLocked())
      fake.changeRestriction(T.Chat, false)
      fake.flush()
      assert.is_false(Guard.IsChatLocked())
    end)

    describe("a failing subscriber", function()
      local sub
      before_each(function()
        sub = { cb = function() end }
        Guard.Start()
        Guard.OnChange(function(...) return sub.cb(...) end)
        fake.restrictions[T.Chat] = true
      end)

      it("on a synchronous refresh", function()
        contained.assert_contained(function() fake.fire("PLAYER_ENTERING_WORLD") end,
          { ns = ns, env = env, fail = { { sub, "cb" } } })
        assert.is_true(Guard.IsChatLocked())
      end)

      it("on the deferred re-check", function()
        contained.assert_contained(function()
          fake.changeRestriction(T.Chat, true)
          fake.flush()
        end, { ns = ns, env = env, fail = { { sub, "cb" } } })
        assert.is_true(Guard.IsChatLocked())
      end)
    end)
  end)

  describe("under strict_safe", function()
    it("lets the fakes accept a Safe wrapper and reject a plain function", function()
      assert.has_no.errors(function() env.SlashCmdList.PLAYERCODEX = Guard.Safe(function() end) end)
      local ok, err = pcall(function() env.SlashCmdList.PLAYERCODEX = function() end end)
      assert.is_false(ok)
      assert.matches("not a Guard.Safe wrapper", tostring(err), 1, true)
    end)
  end)

  it("never mentions the error handler APIs in its code", function()
    local f = assert(io.open("PlayerCodex/Core/Guard.lua"))
    local code = rules.lex(f:read("*a"))
    f:close()
    for _, name in ipairs({ "geterrorhandler", "seterrorhandler", "CallErrorHandler" }) do
      assert.is_nil(code:find(name, 1, true), name)
    end
  end)
end)
