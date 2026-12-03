-- CompatChattynator (TASK-017; COMPAT-002..006, SAFE-005/006/009, DR-005, DR-006): the
-- note tooltip on hover in Chattynator's windows. Driven as the client and Chattynator
-- drive it: spec/helpers/chattynator.lua builds Chattynator 241's hyperlink frame, its
-- own hover scripts and the line's propagated hyperlink event.
local contained = require("spec.helpers.contained")
local addon = require("spec.helpers.addon")
local chattynator = require("spec.helpers.chattynator")
local secret = require("spec.helpers.secret")
local ui = require("spec.helpers.ui")

local NOW = 1795953600
local MEDIA = "Interface\\AddOns\\PlayerCodex\\Media\\"
local TITLE = "|T" .. MEDIA .. "Status-Negative:13|t Vexmora Ashgrave"
local SOURCE = "|T" .. MEDIA .. "Logo:12|t Player Codex"
local NOTE_KEY = "Chattynator is loaded without its hyperlink frame: no note on hover there"
local CLIENTS = {
  forever = { key = "vexmora ashgrave", link = "player:Vexmora-Ashgrave:42:SAY", sender = "Vexmora-Ashgrave",
    stamp = "forever" },
  retail = { key = "vexmora-argentdawn", link = "player:Vexmora-ArgentDawn:42:SAY", sender = "Vexmora",
    stamp = "retail" },
}
local ADAPTER = "Integrations/Compat/Chattynator.lua"
local ITEM = "item:19019:0:0:0"
local TEXT = "|Hx|h[x]|h"

local function pack(...) return { n = select("#", ...), ... } end

-- Same count, and rawequal at every index (never assert.equals on a sentinel).
local function assertSame(args, results)
  assert.equals(args.n, results.n)
  for i = 1, args.n do
    assert.is_true(rawequal(args[i], results[i]), "result " .. i .. " is not the argument handed in")
  end
end

local function note()
  return { name = "Vexmora Ashgrave", status = "negative", class = "WARLOCK", comment = "AFK in the flag room.",
    created = NOW - 86400, updated = NOW - 3600, source = "codex" }
end

local function without(list, entry)
  local out = {}
  for _, f in ipairs(list) do
    if f ~= entry then out[#out + 1] = f end
  end
  return out
end

describe("CompatChattynator", function()
  local ns, env, fake, c, cl, hooks

  local function dbFor(client)
    cl = CLIENTS[client or "forever"]
    return { version = 1, client = cl.stamp, notes = { [cl.key] = note() } }
  end

  -- Loads the addon without logging in.
  local function raw(opts)
    opts = opts or {}
    ns, env, fake = ui.load({ client = opts.client, login = false, files = opts.files, db = dbFor(opts.client),
      globals = { time = function() return NOW end } })
  end

  local function login()
    fake.fire("ADDON_LOADED", "PlayerCodex", false)
    fake.fire("PLAYER_LOGIN")
  end

  -- Chattynator's install and load, with the hooks the adapter makes on its frame kept in
  -- `hooks`, so a spec can call them as the client does after Chattynator's own script.
  local function installChattynator(opts)
    c = chattynator.install(fake, env, opts)
    hooks = {}
    local hookScript = c.handler.HookScript
    c.handler.HookScript = function(self, name, fn)
      hooks[name] = fn
      return hookScript(self, name, fn)
    end
    c.load()
  end

  -- opts.client (forever); opts.chattynator "before" (default: loaded before login, the
  -- usual order) or "never" (the spec may load it later); opts.locked: log in during a
  -- PvP match; opts.files; the rest goes to the Chattynator fake.
  local function boot(opts)
    opts = opts or {}
    raw(opts)
    if opts.locked then fake.restrictions[env.Enum.AddOnRestrictionType.PvPMatch] = true end
    if (opts.chattynator or "before") == "before" then installChattynator(opts) end
    login()
  end

  -- Chattynator loads after login (load on demand): its frames are made then.
  local function loadLater(opts) installChattynator(opts) end

  local function lock()
    fake.changeRestriction(env.Enum.AddOnRestrictionType.PvPMatch, true)
    fake.flush()
    assert.is_true(ns.Guard.IsChatLocked())
  end
  local function unlock()
    fake.changeRestriction(env.Enum.AddOnRestrictionType.PvPMatch, false)
    fake.flush()
    assert.is_false(ns.Guard.IsChatLocked())
  end

  local function vetted(v) return fake.secretCalls.vetted(v) end

  local function debugText() return table.concat(ns.Guard.DebugReport(), "\n") end

  describe("hover (COMPAT-002)", function()
    for _, client in ipairs({ "forever", "retail" }) do
      it("shows the note tooltip for a noted player's link, owned by the line's message area, on " .. client, function() -- HV1
        boot({ client = client })
        c.hover(cl.link)
        local tip = fake.tooltip
        assert.is_true(tip.shown)
        assert.equals(c.messages, tip.owner)
        assert.equals("ANCHOR_TOPLEFT", tip.anchor)
        assert.equals(TITLE, tip.lines[1][1])
        assert.equals(SOURCE, tip.lines[#tip.lines][1])
        assert.is_true(ns.CompatChattynator.Active())
      end)
    end

    it("hides the note on leave, through ChatHover's own leave handler", function() -- HV2
      boot()
      local hide = ui.spy(ns.ChatHover, "Hide")
      c.hover(cl.link)
      assert.is_true(fake.tooltip.shown)
      c.leave()
      assert.is_false(fake.tooltip.shown)
      assert.equals(1, hide.n)
    end)

    it("shows nothing for an unnoted player and leaves Chattynator's item tooltip alone", function() -- HV3
      boot()
      c.hover("player:Ulgra-Thistlefoot:7:SAY")
      assert.is_false(fake.tooltip.shown)
      assert.is_nil(fake.tooltip.owner)
      c.hover(ITEM)
      assert.is_true(fake.tooltip.shown)
      assert.equals(env.UIParent, fake.tooltip.owner)
      assert.equals(ITEM, fake.tooltip.link)
      assert.same({}, fake.tooltip.lines)
    end)

    it("falls back to the hyperlink frame as owner when the region gives no frame", function() -- HV4
      boot()
      local regions = { false, { GetParent = function() return "messages" end }, { GetParent = 1 } }
      for i, region in ipairs(regions) do
        hooks.OnHyperlinkEnter(c.handler, cl.link, TEXT, region or nil)
        assert.equals(c.handler, fake.tooltip.owner, "region " .. i)
        assert.equals(TITLE, fake.tooltip.lines[1][1], "region " .. i)
      end
    end)

    it("hands every source the same enter and leave handlers, and hooks that leave as given", function() -- HV5
      boot()
      local e1, l1, e2, l2
      ns.ChatHover.RegisterSource(function(e, l) e1, l1 = e, l end)
      ns.ChatHover.RegisterSource(function(e, l) e2, l2 = e, l end)
      assert.is_true(rawequal(e1, e2))
      assert.is_true(rawequal(l1, l2))
      assert.is_true(rawequal(l1, hooks.OnHyperlinkLeave))
    end)

    it("the enter hook hands the script's arguments back unchanged", function() -- HV6
      boot()
      local args = pack(c.handler, cl.link, TEXT, c.line, 0, 0, 40, 12)
      assertSame(args, pack(hooks.OnHyperlinkEnter(unpack(args, 1, args.n))))
      assert.is_true(fake.tooltip.shown)
    end)
  end)

  describe("icons (COMPAT-003)", function()
    it("registers no Chattynator modifier or filter", function() -- IC1
      boot()
      c.hover(cl.link)
      c.leave()
      assert.same({}, c.modifiers)
    end)

    it("leaves the icon to ChatDecor's sender filter, which Chattynator runs: one icon", function() -- IC2
      boot()
      -- Core/Messages.lua:950-951 (Chattynator 241)
      local name = env.ChatFrameUtil.ProcessSenderNameFilters("CHAT_MSG_SAY", "Vexmora", "hi", cl.sender, "", "",
        "", "", 0, 0, "", 0, 7, "Player-1-00000001", 0, false, {})
      local _, icons = name:gsub("Status%-Negative", "")
      assert.equals(1, icons)
      assert.equals(1, #fake.senderNameFilters)
    end)

    it("CY-style word only and both: one marker from the sender filter Chattynator runs (COMPAT-001)", function()
      local style = require("spec.helpers.marker_style")
      boot()
      local function line(name)
        return env.ChatFrameUtil.ProcessSenderNameFilters("CHAT_MSG_SAY", name, "hi", cl.sender, "", "", "", "", 0, 0,
          "", 0, 7, "Player-1-00000001", 0, false, {})
      end
      style.set(ns, false, true)
      assert.equals("|cfe" .. style.HEX.negative .. "Bad|r Vexmora", line("Vexmora"))
      style.set(ns, true, true)
      local out = line("Vexmora")
      assert.equals(1, select(2, out:gsub("Status%-Negative", "")))
      assert.equals(1, select(2, out:gsub("|cfe", "")))
      assert.equals(out, line(out))
    end)

    it("adds no client call but C_AddOns.IsAddOnLoaded", function() -- IC3
      local function counts(files)
        boot({ files = files })
        local n = {}
        for _, call in ipairs(fake.apiCalls) do n[call[1]] = (n[call[1]] or 0) + 1 end
        return n
      end
      local a, b = counts(without(ui.FILES, ADAPTER)), counts(ui.FILES)
      local diff = {}
      for name, k in pairs(b) do
        if k ~= (a[name] or 0) then diff[name] = k - (a[name] or 0) end
      end
      for name, k in pairs(a) do
        if b[name] == nil then diff[name] = -k end
      end
      assert.same({ ["C_AddOns.IsAddOnLoaded"] = 1 }, diff)
    end)
  end)

  describe("activation (COMPAT-005)", function()
    it("does nothing at file load but register with Init", function() -- AV1
      local _, _, before = ui.load({ login = false, files = without(ui.FILES, ADAPTER) })
      ns, env, fake = ui.load({ login = false, files = ui.FILES })
      assert.same({}, fake.apiCalls)
      assert.equals(#before.widgets, #fake.widgets) -- no frame made at load
      local names = {}
      for _, n in ipairs(ns.Init.Registered()) do names[n] = true end
      assert.is_true(names.CompatChattynator)
    end)

    it("hooks at once when Chattynator loaded before login, with no waiting frame", function() -- AV2
      raw()
      local register = ui.spy(ns.ChatHover, "RegisterSource")
      c = chattynator.install(fake, env)
      c.load()
      login()
      assert.equals(1, register.n)
      assert.is_true(ns.CompatChattynator.Active())
      fake.fire("ADDON_LOADED", "Other", false)
      assert.same({}, fake.timerDelays)
      c.hover(cl.link)
      assert.equals(TITLE, fake.tooltip.lines[1][1])
    end)

    it("registers no source without Chattynator, and exactly one when it loads later", function() -- AV3
      boot({ chattynator = "never" })
      local register, show = ui.spy(ns.ChatHover, "RegisterSource"), ui.spy(ns.ChatHover, "Show")
      assert.is_false(ns.CompatChattynator.Active())
      fake.fire("ADDON_LOADED", "SomethingElse", false)
      fake.flush()
      assert.equals(0, register.n)
      loadLater()
      fake.fire("ADDON_LOADED", "Other", false) -- two looks queued for the next frame
      assert.equals(0, register.n) -- not during the event: Chattynator sets its scripts in it
      fake.flush()
      assert.equals(1, register.n)
      assert.is_true(ns.CompatChattynator.Active())
      fake.fire("ADDON_LOADED", "SomethingElse", false)
      fake.flush()
      assert.equals(1, register.n)
      c.hover(cl.link)
      assert.equals(1, show.n)
      assert.equals(TITLE, fake.tooltip.lines[1][1])
    end)

    it("stops listening for ADDON_LOADED once hooked", function() -- AV4
      boot({ chattynator = "never" })
      local function listening(w) return w.events and w.events.ADDON_LOADED == true end
      local waiting = fake.findAll(listening)
      loadLater()
      fake.flush()
      local still = 0
      for _, w in ipairs(waiting) do
        if listening(w) then still = still + 1 end
      end
      assert.equals(#waiting - 1, still)
    end)

    it("hooks only once the client reports Chattynator loaded, not for its global alone", function() -- AV5
      boot({ chattynator = "never" })
      c = chattynator.install(fake, env)
      fake.fire("ADDON_LOADED", "Chattynator", false)
      fake.flush()
      assert.is_false(ns.CompatChattynator.Active())
      fake.addons.Chattynator = true
      fake.fire("ADDON_LOADED", "Other", false)
      fake.flush()
      assert.is_true(ns.CompatChattynator.Active())
    end)

    it("hooks at a login during a restriction, and shows the note once it ends (no reload)", function() -- AV6
      boot({ locked = true })
      assert.is_true(ns.Guard.IsChatLocked())
      assert.is_true(ns.CompatChattynator.Active())
      c.hover(cl.link)
      assert.is_false(fake.tooltip.shown)
      unlock()
      c.hover(cl.link)
      assert.equals(TITLE, fake.tooltip.lines[1][1])
    end)
  end)

  describe("an old or rewritten Chattynator (COMPAT-004)", function()
    -- { name, Chattynator fake options, optional: what the game does to the global once it is made }
    local CASES = {
      { "no global", { api = false, global = false } },
      { "a global that is not a table", { api = false },
        function() addon.assign(env, "Chattynator", true) end },
      { "an API that is not a table", { api = false },
        function() addon.assign(env, "Chattynator", { API = true }) end },
      { "a global without API", { api = false } },
      { "a GetHyperlinkHandler that throws", { handler = function() error("gone") end } },
      { "a GetHyperlinkHandler that returns nil", { handler = function() return nil end } },
      { "a GetHyperlinkHandler that throws a table with HookScript",
        { handler = function() error({ HookScript = function() end }) end } },
      { "a frame without HookScript", { handler = function() return { GetParent = function() end } end } },
      { "a frame whose HookScript is not a function", { handler = function() return { HookScript = true } end } },
      { "an unreadable frame", { handler = function() return secret.new("string") end } },
    }
    for _, case in ipairs(CASES) do
      it("hooks nothing, stops waiting and leaves one debug note for " .. case[1], function() -- OL1
        boot({ chattynator = "never" })
        local register = ui.spy(ns.ChatHover, "RegisterSource")
        loadLater(case[2])
        if case[3] then case[3]() end
        fake.flush()
        local timers = #fake.timerDelays
        fake.fire("ADDON_LOADED", "Other", false)
        assert.equals(timers, #fake.timerDelays)
        assert.equals(0, register.n)
        assert.is_false(ns.CompatChattynator.Active())
        local _, notes = debugText():gsub(NOTE_KEY, "", 1)
        assert.equals(1, notes)
        assert.same({}, env.errors)
        c.hover("player:Vexmora-Ashgrave:1:SAY")
        assert.is_false(fake.tooltip.shown)
      end)
    end

    it("vets the frame GetHyperlinkHandler returns", function() -- OL2
      boot({ chattynator = "never" })
      local s = secret.new("string")
      loadLater({ handler = function() return s end })
      fake.flush()
      assert.is_true(vetted(s))
    end)

    local UNANSWERED = {
      { "C_AddOns is missing", function() env.C_AddOns = nil end },
      { "IsAddOnLoaded throws", function() env.C_AddOns = { IsAddOnLoaded = function() error("no") end } end },
      { "IsAddOnLoaded throws true", function() env.C_AddOns = { IsAddOnLoaded = function() error(true) end } end },
      { "IsAddOnLoaded answers 1, not a boolean",
        function() env.C_AddOns = { IsAddOnLoaded = function() return 1 end } end },
      { "IsAddOnLoaded is unreadable",
        function() env.C_AddOns = { IsAddOnLoaded = function() return secret.new("boolean") end } end },
    }
    for _, case in ipairs(UNANSWERED) do
      it("counts Chattynator as not loaded when " .. case[1], function() -- OL3
        boot({ chattynator = "never" })
        case[2]()
        loadLater()
        fake.flush()
        assert.is_false(ns.CompatChattynator.Active())
        assert.same({}, env.errors)
      end)
    end

    it("vets IsAddOnLoaded's answer", function() -- OL4
      boot({ chattynator = "never" })
      local s = secret.new("boolean")
      env.C_AddOns = { IsAddOnLoaded = function() return s end }
      fake.fire("ADDON_LOADED", "Other", false)
      fake.flush()
      assert.is_true(vetted(s))
    end)
  end)

  describe("unreadable values (SAFE-005/006)", function()
    it("shows nothing for a secret link and records no error", function() -- SC1
      boot()
      local link = secret.new("string")
      hooks.OnHyperlinkEnter(c.handler, link, TEXT, c.line, 0, 0, 40, 12)
      assert.is_false(fake.tooltip.shown)
      assert.is_nil(fake.tooltip.owner)
      assert.is_true(vetted(link))
      assert.same({}, ns.Guard.Errors())
      assert.same({}, env.errors)
    end)

    for _, kind in ipairs({ "string", "number", "boolean" }) do
      it("vets a " .. kind .. " region and owns the tooltip by the hyperlink frame", function() -- SC2
        boot()
        local region = secret.new(kind)
        hooks.OnHyperlinkEnter(c.handler, cl.link, TEXT, region)
        assert.is_true(vetted(region))
        assert.equals(c.handler, fake.tooltip.owner)
      end)
    end

    it("vets the region's parent", function() -- SC3
      boot()
      local parent = secret.new("string")
      hooks.OnHyperlinkEnter(c.handler, cl.link, TEXT, { GetParent = function() return parent end })
      assert.is_true(vetted(parent))
      assert.equals(c.handler, fake.tooltip.owner)
    end)
  end)

  describe("while chat is locked (SAFE-009)", function()
    local function spies()
      local s = { ui.spy(ns.Guard, "CanRead"), ui.spy(ns.Guard, "CanReadAll"), ui.spy(ns.Store, "Get"),
        ui.spy(ns.ChatHover, "Show") }
      local keys = {}
      for k, v in pairs(ns.Names) do
        if type(v) == "function" then keys[#keys + 1] = k end
      end
      for _, k in ipairs(keys) do s[#s + 1] = ui.spy(ns.Names, k) end
      return s
    end

    it("the enter hook reads none of its arguments and hands them back", function() -- LK1
      boot()
      lock()
      local s = spies()
      local before = fake.secretCalls.canaccessvalue + fake.secretCalls.issecretvalue
      local args = pack(secret.new("string"), secret.new("string"), secret.new("string"), secret.new("string"),
        secret.new("number"), secret.new("number"), secret.new("number"), secret.new("boolean"))
      assertSame(args, pack(hooks.OnHyperlinkEnter(unpack(args, 1, args.n))))
      c.hover(cl.link)
      for i, spy in ipairs(s) do assert.equals(0, spy.n, "spy " .. i) end
      assert.equals(before, fake.secretCalls.canaccessvalue + fake.secretCalls.issecretvalue)
      assert.is_false(fake.tooltip.shown)
      assert.same({}, env.errors)
    end)

    it("unlocked, the same hover reads through the module tables (positive control)", function() -- LK2
      boot()
      local canRead, show = ui.spy(ns.Guard, "CanRead"), ui.spy(ns.ChatHover, "Show")
      local fromLink, get = ui.spy(ns.Names, "FromLink"), ui.spy(ns.Store, "Get")
      c.hover(cl.link)
      assert.is_true(canRead.n >= 2)
      assert.equals(1, show.n)
      assert.equals(1, fromLink.n)
      assert.equals(1, get.n)
    end)

    it("still hides a note shown before the lock", function() -- LK3
      boot()
      local hide = ui.spy(ns.ChatHover, "Hide")
      c.hover(cl.link)
      lock()
      c.leave()
      assert.is_false(fake.tooltip.shown)
      assert.equals(1, hide.n)
    end)
  end)

  describe("containment (DR-005)", function()
    it("contains a failing Store.Get during a hover and hands the arguments back", function() -- CT1
      boot()
      local args, results = pack(c.handler, cl.link, TEXT, c.line, 0, 0, 40, 12), nil
      contained.assert_contained(function()
        results = pack(hooks.OnHyperlinkEnter(unpack(args, 1, args.n)))
      end, { ns = ns, env = env, fail = { { ns.Store, "Get" } } })
      assertSame(args, results)
    end)

    it("contains a failing lock check in the enter hook and hands the arguments back", function() -- CT2
      boot()
      local args, results = pack(c.handler, cl.link, TEXT, c.line, 0, 0, 40, 12), nil
      contained.assert_contained(function()
        results = pack(hooks.OnHyperlinkEnter(unpack(args, 1, args.n)))
      end, { ns = ns, env = env, fail = { { ns.Guard, "IsChatLocked" } } })
      assertSame(args, results)
    end)

    it("contains a failing RegisterSource at login", function() -- CT3
      raw()
      c = chattynator.install(fake, env)
      c.load()
      contained.assert_contained(login, { ns = ns, env = env, fail = { { ns.ChatHover, "RegisterSource" } } })
      assert.is_false(ns.CompatChattynator.Active())
    end)

    it("contains a HookScript that refuses at login", function() -- CT4
      raw()
      c = chattynator.install(fake, env)
      c.load()
      contained.assert_contained(login, { ns = ns, env = env, fail = { { c.handler, "HookScript" } } })
      assert.is_false(ns.CompatChattynator.Active())
    end)

    it("contains a failing C_Timer.After while waiting", function() -- CT5
      boot({ chattynator = "never" })
      contained.assert_contained(function() fake.fire("ADDON_LOADED", "Other", false) end,
        { ns = ns, env = env, fail = { { env.C_Timer, "After" } } })
    end)
  end)

  describe("cost (NFR-008)", function()
    it("looks once per ADDON_LOADED while waiting, never polls, and stops once hooked", function() -- PF1
      boot({ chattynator = "never" })
      assert.same({}, fake.timerDelays)
      assert.is_nil(fake.find(function(w) return w.scripts.OnUpdate ~= nil end))
      fake.fire("ADDON_LOADED", "Other", false)
      assert.same({ 0 }, fake.timerDelays)
      fake.flush()
      loadLater()
      fake.flush()
      fake.fire("ADDON_LOADED", "Other", false)
      assert.equals(2, #fake.timerDelays)
    end)
  end)
end)
