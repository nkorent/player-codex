-- The ElvUI and Prat chat adapters (DR-006, TASK-016, COMPAT-002..006) and the Compat
-- core that turns them on. The chat addons are spec/helpers/chat_addons.lua's fakes of
-- their hook points (ElvUI's CH:AddPluginIcons / GetPluginIcon and MessageFormatter,
-- Prat's CallbackHandler registry and its line building); the client is
-- spec/helpers/apis.lua (C_AddOns.IsAddOnLoaded, the chat filters, the restrictions).
-- Loads the core, ChatDecor and the three Compat files only, so other integrations
-- cannot change a result; the debug report group adds TASK-017's Chattynator adapter
-- (spec/helpers/chattynator.lua) and boots the whole TOC for the real slash command.
local addon = require("spec.helpers.addon")
local CA = require("spec.helpers.chat_addons")
local chattynator = require("spec.helpers.chattynator")
local contained = require("spec.helpers.contained")
local secret = require("spec.helpers.secret")
local style = require("spec.helpers.marker_style")
local ui = require("spec.helpers.ui")

local FILES = ui.filesBefore("Core/Init.lua")
for _, f in ipairs({ "Core/Init.lua", "Integrations/ChatDecor.lua", "Integrations/Compat/Compat.lua",
  "Integrations/Compat/ElvUI.lua", "Integrations/Compat/Prat.lua" }) do
  FILES[#FILES + 1] = f
end

local MEDIA = "Interface\\AddOns\\PlayerCodex\\Media\\Status-"
local ICON = {
  positive = "|T" .. MEDIA .. "Positive:0|t",
  neutral = "|T" .. MEDIA .. "Neutral:0|t",
  negative = "|T" .. MEDIA .. "Negative:0|t",
}
local STATUSES = { "positive", "neutral", "negative" }
local function note(status)
  return { name = "x", status = status, comment = "", created = 1, updated = 1, source = "codex" }
end
local NOTES = { ["thrall doomhammer"] = note("positive"), ["jaina proudmoore"] = note("negative"),
  ["rexxar misha"] = note("neutral"), ["playerone misha"] = note("neutral") }
local SENDER = { positive = "Thrall-Doomhammer", negative = "Jaina-Proudmoore", neutral = "Rexxar-Misha",
  none = "Garrosh-Hellscream" }
local FIRST = { positive = "Thrall", negative = "Jaina", neutral = "Rexxar", none = "Garrosh" }
local SECOND = { positive = "Doomhammer", negative = "Proudmoore", neutral = "Misha", none = "Hellscream" }
local GUID = "Player-1-00000001"
local CHAT_TYPES = { "CHAT_MSG_SAY", "CHAT_MSG_YELL", "CHAT_MSG_WHISPER", "CHAT_MSG_GUILD", "CHAT_MSG_PARTY",
  "CHAT_MSG_RAID", "CHAT_MSG_CHANNEL" }
local WHO = "|Hplayer:Thrall-Doomhammer|h[Thrall-Doomhammer]|h: Level 60 Orc Shaman <Horde Elite> - Orgrimmar"

local function pack(...) return { n = select("#", ...), ... } end
local function count(s, sub)
  local n, at = 0, 1
  while true do
    local _, e = s:find(sub, at, true)
    if not e then return n end
    n, at = n + 1, e + 1
  end
end
-- The line Prat builds for a noted or plain sender of a player line (the fake's PlayerNames colour).
local function pratLine(kind, status, icon)
  return "[|Hplayer:" .. SENDER[status] .. ":7:" .. kind .. "|h" .. (icon or "") .. "|cffc79c6e" .. FIRST[status]
    .. "|r-" .. SECOND[status] .. "|h]: hi"
end

describe("Compat", function()
  local ns, env, fake, elv, prat

  local out -- the printed lines
  -- The core, ChatDecor and Compat (opts.files instead) on Forever with NOTES saved and
  -- chat icons on, then the chat addon fakes opts.elvui / opts.prat (true or the fake's
  -- opts) and, with opts.chattynator, Chattynator loaded, then the login events unless
  -- opts.login == false.
  local function load(opts)
    opts = opts or {}
    ns, env, fake, out = ui.load({ files = opts.files or FILES, login = false, without = opts.without,
      db = { version = 1, client = "forever", notes = NOTES,
        settings = { chatIcons = true, tooltipNotes = true, windows = {} } } })
    elv, prat = nil, nil
    if opts.elvui then elv = CA.elvui(env, fake, opts.elvui ~= true and opts.elvui or nil) end
    if opts.prat then prat = CA.prat(env, fake, opts.prat ~= true and opts.prat or nil) end
    if opts.chattynator then chattynator.install(fake, env).load() end
    if opts.login ~= false then
      fake.fire("ADDON_LOADED", "PlayerCodex", false)
      fake.fire("PLAYER_LOGIN")
    end
  end
  local function T() return env.Enum.AddOnRestrictionType end
  local function lock() fake.changeRestriction(T().PvPMatch, true) end
  local function unlock()
    fake.changeRestriction(T().PvPMatch, false)
    fake.flush()
  end
  local function report(prefix)
    for _, line in ipairs(ns.Guard.DebugReport()) do
      if line:sub(1, #prefix) == prefix then return line end
    end
  end
  local function notes()
    local out, inside = {}, false
    for _, line in ipairs(ns.Guard.DebugReport()) do
      if line == "Notes:" then
        inside = true
      elseif inside and line:sub(1, 4) == "  - " then
        out[#out + 1] = line:sub(5)
      else
        inside = false
      end
    end
    return out
  end
  local function pratEntry() return prat.entries("Prat_PreAddMessage").PlayerCodex end
  -- A Prat message table as SplitChatMessage returns it: sections read through the original.
  local function message(sections)
    return setmetatable({}, { __index = setmetatable(sections, { __index = { PLAYER = "", PLAYERLINK = "" } }) })
  end

  ---------------------------------------------------------------------------
  describe("activation (COMPAT-005)", function()
    it("does nothing at file load; at login, with neither addon loaded, waits for their ADDON_LOADED", function()
      load({ login = false })
      assert.is_nil(fake.find(function(w) return w.events and next(w.events) and w.events.ADDON_LOADED
        and not w.events.PLAYER_LOGIN end))
      assert.same({}, fake.apiCalls)
      local names = ns.Init.Registered()
      assert.same({ "ChatDecor", "Compat.ElvUI", "Compat.Prat" }, names)
      fake.fire("ADDON_LOADED", "PlayerCodex", false)
      fake.fire("PLAYER_LOGIN")
      local frames = fake.findAll(function(w) return w.events and w.events.ADDON_LOADED and not w.events.PLAYER_LOGIN end)
      assert.equals(1, #frames)
      assert.same({ ADDON_LOADED = true }, frames[1].events)
      assert.is_true(ns.Guard.IsWrapped(frames[1].scripts.OnEvent))
      assert.same({}, ns.Compat.Active())
      assert.equals("Adapters: none", report("Adapters:"))
      assert.same({}, notes())
    end)

    it("turns both on at login when both are loaded, listed in the debug report", function()
      load({ elvui = true, prat = true })
      assert.same({ "ElvUI", "Prat" }, ns.Compat.Active())
      assert.equals("Adapters: ElvUI, Prat", report("Adapters:"))
      assert.equals(1, #elv.plugins)
      assert.is_function(pratEntry())
      assert.is_nil(fake.find(function(w) return w.events and w.events.ADDON_LOADED and not w.events.PLAYER_LOGIN end))
    end)

    it("turns an adapter on one frame after its addon's ADDON_LOADED, once", function()
      load({ elvui = { loaded = false, initialized = false }, prat = { loaded = false, initialized = false } })
      assert.same({}, ns.Compat.Active())
      fake.addons.ElvUI, fake.addons["Prat-3.0"] = true, true
      fake.fire("ADDON_LOADED", "ElvUI", false)
      fake.fire("ADDON_LOADED", "Prat-3.0", false)
      assert.same({ 0, 0 }, fake.timerDelays) -- the next frame, no later
      -- their own ADDON_LOADED work (AceAddon's OnInitialize) runs after ours
      elv.initialize()
      prat.initialize()
      assert.same({}, ns.Compat.Active())
      assert.same({}, elv.plugins)
      fake.flush()
      assert.same({ "ElvUI", "Prat" }, ns.Compat.Active())
      assert.equals(1, #elv.plugins)
      assert.is_function(pratEntry())
      fake.fire("ADDON_LOADED", "ElvUI", false)
      fake.flush()
      assert.equals(1, #elv.plugins)
      assert.same({ "ElvUI", "Prat" }, ns.Compat.Active())
    end)

    it("without C_AddOns, waits for the addon's ADDON_LOADED", function()
      load({ elvui = true, without = { "C_AddOns" } })
      assert.same({}, ns.Compat.Active())
      fake.fire("ADDON_LOADED", "ElvUI", false)
      fake.flush()
      assert.same({ "ElvUI" }, ns.Compat.Active())
    end)

    it("takes a raising IsAddOnLoaded for not loaded, whatever it throws", function()
      load({ elvui = true, login = false })
      env.C_AddOns = { IsAddOnLoaded = function() error(true) end }
      fake.fire("ADDON_LOADED", "PlayerCodex", false)
      fake.fire("PLAYER_LOGIN")
      assert.same({}, ns.Compat.Active())
      fake.fire("ADDON_LOADED", "ElvUI", false)
      fake.flush()
      assert.same({ "ElvUI" }, ns.Compat.Active())
    end)

    it("ignores another addon's ADDON_LOADED and an unreadable one", function()
      load({ elvui = { loaded = false } })
      fake.fire("ADDON_LOADED", "Blizzard_Communities", false)
      local s = secret.new("string")
      fake.fire("ADDON_LOADED", s, false)
      fake.flush()
      assert.is_true(fake.secretCalls.vetted(s))
      assert.same({}, elv.plugins)
      assert.same({}, ns.Compat.Active())
    end)

    it("turns on during a restriction, and the icons come once it ends", function()
      load({ elvui = true, prat = true, login = false })
      fake.restrictions[T().PvPMatch] = true
      fake.fire("ADDON_LOADED", "PlayerCodex", false)
      fake.fire("PLAYER_LOGIN")
      assert.is_true(ns.Guard.IsChatLocked())
      assert.same({ "ElvUI", "Prat" }, ns.Compat.Active())
      assert.is_nil(elv.CH:GetPluginIcon(GUID, SENDER.positive))
      assert.equals(pratLine("SAY", "positive"), prat.line("CHAT_MSG_SAY", "hi", SENDER.positive))
      unlock()
      assert.equals(ICON.positive, elv.CH:GetPluginIcon(GUID, SENDER.positive))
      assert.equals(pratLine("SAY", "positive", ICON.positive), prat.line("CHAT_MSG_SAY", "hi", SENDER.positive))
    end)

    it("an activation that throws is contained and lists nothing", function()
      load({ elvui = true, login = false })
      contained.assert_contained(function()
        fake.fire("ADDON_LOADED", "PlayerCodex", false)
        fake.fire("PLAYER_LOGIN")
      end, { ns = ns, env = env, fail = { { elv.CH, "AddPluginIcons" } } })
      assert.same({}, ns.Compat.Active())
    end)

    it("Active hands out a copy", function()
      load({ elvui = true })
      local list = ns.Compat.Active()
      list[1] = "Changed"
      list[2] = "More"
      assert.same({ "ElvUI" }, ns.Compat.Active())
    end)

    -- GM-watch (TASK-033): several watchers share one addon (the M6 Forever markers, the Forever
    -- menu and the Forever /who list all watch Blizzard_GroupFinder_VanillaStyle).
    describe("GM-watch several watchers of one addon", function()
      local ADDON = "Blizzard_GroupFinder_VanillaStyle"
      local dep = { run = function() end } -- B's own work, which a spec can make throw
      local function watchers(log)
        for _, name in ipairs({ "A", "B", "C" }) do
          ns.Compat.Watch(name, ADDON, function()
            log[#log + 1] = name
            if name == "B" then dep.run() end
            return true
          end)
        end
      end

      it("all activate once, in registration order, one frame after a later ADDON_LOADED", function()
        load()
        local log = {}
        watchers(log)
        assert.same({}, log)
        fake.addons[ADDON] = true
        fake.fire("ADDON_LOADED", ADDON, false)
        assert.same({}, log)
        assert.same({ 0 }, fake.timerDelays) -- one timer runs the list in order
        fake.flush()
        assert.same({ "A", "B", "C" }, log)
        assert.same({ "A", "B", "C" }, ns.Compat.Active())
        fake.fire("ADDON_LOADED", ADDON, false)
        fake.flush()
        assert.same({ "A", "B", "C" }, log)
        assert.same({ 0 }, fake.timerDelays)
      end)

      it("an addon loaded at the watch activates each watcher at once, in order", function()
        load()
        fake.addons[ADDON] = true
        local log = {}
        watchers(log)
        assert.same({ "A", "B", "C" }, log)
        assert.same({}, fake.timerDelays)
        fake.fire("ADDON_LOADED", ADDON, false)
        fake.flush()
        assert.same({ "A", "B", "C" }, log)
      end)

      it("a failing activation stops none of the others: one ring entry, the rest on", function()
        load()
        local log = {}
        watchers(log)
        fake.addons[ADDON] = true
        contained.assert_contained(function()
          fake.fire("ADDON_LOADED", ADDON, false)
          fake.flush()
        end, { ns = ns, env = env, fail = { { dep, "run" } } })
        assert.same({ "A", "B", "C" }, log)
        assert.same({ "A", "C" }, ns.Compat.Active())
      end)

      it("a watcher of another addon is not run by this one's ADDON_LOADED", function()
        load()
        local log = {}
        watchers(log)
        ns.Compat.Watch("D", "Blizzard_Communities", function() log[#log + 1] = "D"; return true end)
        fake.fire("ADDON_LOADED", ADDON, false)
        fake.flush()
        assert.same({ "A", "B", "C" }, log)
        fake.fire("ADDON_LOADED", "Blizzard_Communities", false)
        fake.flush()
        assert.same({ "A", "B", "C", "D" }, log)
      end)
    end)

    it("the TOC loads the three Compat files after ChatDecor", function()
      local at = {}
      for i, f in ipairs(ui.FILES) do at[f] = i end
      assert.is_true(at["Integrations/ChatDecor.lua"] < at["Integrations/Compat/Compat.lua"])
      assert.is_true(at["Integrations/Compat/Compat.lua"] < at["Integrations/Compat/ElvUI.lua"])
      assert.is_true(at["Integrations/Compat/Compat.lua"] < at["Integrations/Compat/Prat.lua"])
    end)
  end)

  ---------------------------------------------------------------------------
  describe("ElvUI (COMPAT-002/003)", function()
    it("CH receives one wrapped plugin icon function: the status icon of a noted sender (AC1)", function()
      load({ elvui = true })
      assert.equals(1, #elv.plugins)
      assert.is_true(ns.Guard.IsWrapped(elv.plugins[1]))
      for _, status in ipairs(STATUSES) do
        assert.equals(ICON[status], elv.CH:GetPluginIcon(GUID, SENDER[status]))
        assert.equals(ICON[status], elv.plugins[1](SENDER[status]))
      end
      assert.is_nil(elv.CH:GetPluginIcon(GUID, SENDER.none))
      assert.is_nil(elv.plugins[1](SENDER.none))
    end)

    it("one icon on ElvUI's line, before the player link; ElvUI never runs the sender filter", function()
      load({ elvui = true })
      assert.equals(1, #fake.senderNameFilters)
      local out = elv.line(GUID, SENDER.positive, "hi")
      assert.equals(ICON.positive .. "|Hplayer:Thrall-Doomhammer|h[Thrall-Doomhammer]|h: hi", out)
      assert.equals(1, count(out, MEDIA))
      assert.equals("|Hplayer:Garrosh-Hellscream|h[Garrosh-Hellscream]|h: hi", elv.line(GUID, SENDER.none, "hi"))
    end)

    it("EV-style word only and both: the marker before ElvUI's player link (MARK-016)", function()
      load({ elvui = true })
      style.set(ns, false, true)
      assert.equals("|cfe" .. style.HEX.positive .. "Good|r |Hplayer:Thrall-Doomhammer|h[Thrall-Doomhammer]|h: hi",
        elv.line(GUID, SENDER.positive, "hi"))
      style.set(ns, true, true)
      assert.equals(ICON.positive .. "|cfe" .. style.HEX.positive .. "Good|r |Hplayer:Thrall-Doomhammer|h[Thrall-Doomhammer]|h: hi",
        elv.line(GUID, SENDER.positive, "hi"))
    end)

    it("answers nil, never \"\", to the GUID, so ElvUI asks again with the sender; one Store.Get", function()
      load({ elvui = true })
      local get = ui.spy(ns.Store, "Get")
      local icon = ui.spy(ns.ChatDecor, "SenderIcon")
      assert.is_nil(elv.plugins[1](GUID))
      assert.equals(0, get.n)
      assert.equals(ICON.negative, elv.CH:GetPluginIcon(GUID, SENDER.negative))
      assert.equals(3, icon.n)
      assert.equals(GUID, icon.calls[2][1])
      assert.equals(SENDER.negative, icon.calls[3][1])
      assert.equals(1, get.n)
      assert.equals(ICON.positive, elv.CH:GetPluginIcon(nil, SENDER.positive))
      assert.equals(2, get.n)
    end)

    it("a noted name that starts like a GUID still gets its icon", function()
      load({ elvui = true })
      assert.equals(ICON.neutral, elv.CH:GetPluginIcon(GUID, "Playerone-Misha"))
    end)

    it("anything but a string sender gets nil", function()
      load({ elvui = true })
      for _, v in ipairs({ 42, true, {} }) do assert.is_nil(elv.plugins[1](v)) end
      assert.is_nil(elv.plugins[1](nil))
    end)

    it("the chat module off: nothing registered, not listed, no note", function()
      load({ elvui = { chat = false } })
      assert.same({}, elv.plugins)
      assert.same({}, ns.Compat.Active())
      assert.same({}, notes())
    end)

    for _, case in ipairs({
      { "no AddPluginIcons", { addPluginIcons = false }, "ElvUI adapter off: CH:AddPluginIcons is missing" },
      { "no Chat module", { module = false }, "ElvUI adapter off: CH:AddPluginIcons is missing" },
      { "no E.private.chat", { private = false }, "ElvUI adapter off: E.private.chat is missing" },
      { "no GetModule", { getModule = false }, "ElvUI adapter off: ElvUI[1]:GetModule is missing" },
    }) do
      it("turns itself off and says why when ElvUI has " .. case[1] .. " (COMPAT-004)", function()
        load({ elvui = case[2] })
        assert.same({}, elv.plugins)
        assert.same({}, ns.Compat.Active())
        assert.same({ case[3] }, notes())
        assert.equals("Adapters: none", report("Adapters:"))
      end)
    end

    it("turns itself off and says why when ElvUI counts as loaded but has no engine", function()
      load({ login = false })
      fake.addons.ElvUI = true
      fake.fire("ADDON_LOADED", "PlayerCodex", false)
      fake.fire("PLAYER_LOGIN")
      assert.same({ "ElvUI adapter off: ElvUI[1]:GetModule is missing" }, notes())
      assert.same({}, ns.Compat.Active())
    end)

    -- AceAddon raises for a missing module (silent aside); a raise is never the module,
    -- whatever value it throws.
    it("turns itself off and says why when GetModule raises, even with a table", function()
      load({ elvui = true, login = false })
      elv.E.GetModule = function() error({ AddPluginIcons = function() end }) end
      fake.fire("ADDON_LOADED", "PlayerCodex", false)
      fake.fire("PLAYER_LOGIN")
      assert.same({ "ElvUI adapter off: CH:AddPluginIcons is missing" }, notes())
      assert.same({}, ns.Compat.Active())
    end)

    it("turns itself off and says why when E.private is no table", function()
      load({ elvui = true, login = false })
      elv.E.private = true
      fake.fire("ADDON_LOADED", "PlayerCodex", false)
      fake.fire("PLAYER_LOGIN")
      assert.same({ "ElvUI adapter off: E.private.chat is missing" }, notes())
      assert.same({}, elv.plugins)
    end)

    it("takes only a chat module flag of true as on (AceDB stores a boolean)", function()
      load({ elvui = true, login = false })
      elv.E.private.chat.enable = 1
      fake.fire("ADDON_LOADED", "PlayerCodex", false)
      fake.fire("PLAYER_LOGIN")
      assert.same({}, elv.plugins)
      assert.same({}, ns.Compat.Active())
      assert.same({}, notes())
    end)

    it("returns nil for a secret value, vetted, with no error; ElvUI does not ask for one", function()
      load({ elvui = true })
      for _, kind in ipairs({ "string", "number", "boolean" }) do
        local s = secret.new(kind)
        local r = pack(elv.plugins[1](s))
        assert.is_nil(r[1])
        assert.is_true(fake.secretCalls.vetted(s))
      end
      local g = secret.new("string")
      assert.equals("|Hplayer:Thrall-Doomhammer|h[Thrall-Doomhammer]|h: hi", elv.line(g, SENDER.positive, "hi"))
      assert.is_false(fake.secretCalls.vetted(g))
      assert.same({}, ns.Guard.Errors())
      assert.same({}, env.errors)
    end)

    it("a throwing icon function is contained and gives no icon", function()
      load({ elvui = true })
      local got
      contained.assert_contained(function() got = pack(elv.plugins[1](SENDER.positive)) end,
        { ns = ns, env = env, fail = { { ns.ChatDecor, "SenderIcon" } } })
      assert.equals(0, got.n)
    end)
  end)

  ---------------------------------------------------------------------------
  describe("Prat (COMPAT-002/003)", function()
    it("registers one wrapped Prat_PreAddMessage callback", function()
      load({ prat = true })
      local n = 0
      for _ in pairs(prat.entries("Prat_PreAddMessage")) do n = n + 1 end
      assert.equals(1, n)
      assert.is_true(ns.Guard.IsWrapped(pratEntry()))
      assert.same({ "Prat" }, ns.Compat.Active())
    end)

    for _, event in ipairs(CHAT_TYPES) do
      it(event .. ": one icon before the noted sender's name, inside the link; none for others", function()
        load({ prat = true })
        local kind = event:sub(10)
        for _, status in ipairs(STATUSES) do
          assert.equals(pratLine(kind, status, ICON[status]), prat.line(event, "hi", SENDER[status]))
        end
        assert.equals(pratLine(kind, "none"), prat.line(event, "hi", SENDER.none))
      end)
    end

    -- PR-style (TASK-025; MARK-015..017, COMPAT-001/003): the word only and both on Prat's lines.
    for _, mode in ipairs({ style.MODES[2], style.MODES[3] }) do
      it("PR-style " .. mode[1] .. ": one marker on the name and on a system line's player link, twice still one", function()
        load({ prat = true })
        style.set(ns, mode[2], mode[3])
        for _, status in ipairs(STATUSES) do
          local marker = (mode[2] and ICON[status] or "") .. style.chatWord(status, ({ positive = "Good",
            neutral = "Neutral", negative = "Bad" })[status])
          local out = prat.line("CHAT_MSG_SAY", "hi", SENDER[status])
          assert.equals(pratLine("SAY", status, marker), out)
          assert.equals(out, prat.line("CHAT_MSG_SAY", "hi", SENDER[status]))
          assert.equals(1, count(out, "|cfe"))
        end
        assert.equals(pratLine("SAY", "none"), prat.line("CHAT_MSG_SAY", "hi", SENDER.none))
        local sys = prat.line("CHAT_MSG_SYSTEM", WHO, "")
        assert.equals(1, count(sys, "|cfe" .. style.HEX.positive .. "Good|r "))
      end)
    end

    it("the sender filter's icon, which Prat drops, does not come back twice (AC2)", function()
      load({ prat = true })
      local filter = ui.spy(ns.ChatDecor, "DecorateSender")
      local out = prat.line("CHAT_MSG_SAY", "hi", SENDER.positive)
      assert.equals(1, count(out, MEDIA))
      -- Prat ran the sender filter (its result was decorated) before the adapter ran
      assert.equals(2, filter.n)
      local out2 = prat.line("CHAT_MSG_SAY", "hi", SENDER.positive)
      assert.equals(out, out2)
    end)

    it("the secret path: the name the sender filter decorated keeps exactly one icon (AC2)", function()
      load({ prat = true })
      local msg = secret.new("string")
      local _, m = prat.line("CHAT_MSG_SAY", msg, SENDER.positive)
      assert.equals("|Hplayer:Thrall-Doomhammer:7:SAY|h[" .. ICON.positive .. "Thrall-Doomhammer]|h", m.PLAYER)
      assert.equals(1, count(m.PLAYER, MEDIA))
      assert.same({}, ns.Guard.Errors())
    end)

    it("a name that already carries an icon keeps one, the sender noted or not", function()
      load({ prat = true })
      for _, status in ipairs({ "positive", "negative" }) do
        local name = ICON.neutral .. "|cffc79c6eThrall|r"
        local m = message({ PLAYER = name, PLAYERLINK = SENDER[status] })
        prat.fire("Prat_PreAddMessage", m, {}, "CHAT_MSG_SAY", "", 1, 1, 1, 1)
        assert.equals(name, m.PLAYER)
      end
    end)

    it("system lines: the icon on the first player link Prat splits out, one per link", function()
      load({ prat = true })
      local out = prat.line("CHAT_MSG_SYSTEM", WHO, "")
      assert.equals("[|Hplayer:Thrall-Doomhammer:7|h" .. ICON.positive
        .. "|cffc79c6eThrall|r-Doomhammer|h]: Level 60 Orc Shaman <Horde Elite> - Orgrimmar", out)
      local two = "|Hplayer:Jaina-Proudmoore:12:SYSTEM|h[Jaina]|h and |Hplayer:Thrall-Doomhammer|h[Thrall]|h joined."
      out = prat.line("CHAT_MSG_SYSTEM", two, "")
      assert.equals("[|Hplayer:Jaina-Proudmoore:12:SYSTEM:7|h" .. ICON.negative .. "|cffc79c6eJaina|r-Proudmoore:12:SYSTEM|h]"
        .. " and |Hplayer:Thrall-Doomhammer|h[" .. ICON.positive .. "Thrall]|h joined.", out)
      assert.equals(2, count(out, MEDIA))
    end)

    it("an emote: the icon before the name inside the link", function()
      load({ prat = true })
      assert.equals("|Hplayer:Thrall-Doomhammer|h" .. ICON.positive .. "Thrall|hwaves.",
        prat.line("CHAT_MSG_EMOTE", "waves.", SENDER.positive))
    end)

    for _, case in ipairs({
      { "has no RegisterChatEvent", { prat = { register = false } } },
      { "has no Prat global", { login = false } },
    }) do
      it("turns itself off and /playercodex debug says why when Prat " .. case[1] .. " (AC3)", function()
        load(case[2])
        if case[2].login == false then
          fake.addons["Prat-3.0"] = true
          fake.fire("ADDON_LOADED", "PlayerCodex", false)
          fake.fire("PLAYER_LOGIN")
        end
        assert.same({ "Prat adapter off: Prat.RegisterChatEvent is missing" }, notes())
        assert.same({}, ns.Compat.Active())
        assert.equals("Adapters: none", report("Adapters:"))
      end)
    end

    it("leaves a secret name or a secret sender untouched, vetted, with no error", function()
      load({ prat = true })
      local name = secret.new("string")
      local m = message({ PLAYER = name, PLAYERLINK = SENDER.positive })
      prat.fire("Prat_PreAddMessage", m, {}, "CHAT_MSG_SAY", "", 1, 1, 1, 1)
      assert.is_nil(rawget(m, "PLAYER"))
      assert.is_true(fake.secretCalls.vetted(name))
      local link = secret.new("string")
      m = message({ PLAYER = "Thrall", PLAYERLINK = link })
      pratEntry()("Prat_PreAddMessage", m)
      assert.equals("Thrall", m.PLAYER)
      assert.is_nil(rawget(m, "PLAYER"))
      assert.is_true(fake.secretCalls.vetted(link))
      local _, m2 = prat.line("CHAT_MSG_SAY", secret.new("string"), secret.new("string"))
      assert.is_true(secret.is(m2.PLAYER))
      assert.same({}, ns.Guard.Errors())
      assert.same({}, env.errors)
    end)

    it("ignores a message that is no table and one without a sender", function()
      load({ prat = true })
      pratEntry()("Prat_PreAddMessage", nil)
      pratEntry()("Prat_PreAddMessage", "CHAT_MSG_SAY")
      local m = message({ PLAYER = "Thrall", PLAYERLINK = false })
      pratEntry()("Prat_PreAddMessage", m)
      assert.equals("Thrall", m.PLAYER)
      assert.same({}, ns.Guard.Errors())
    end)

    it("a throwing callback is contained and the name stays as it was", function()
      load({ prat = true })
      local m = message({ PLAYER = "Thrall", PLAYERLINK = SENDER.positive })
      contained.assert_contained(function() prat.fire("Prat_PreAddMessage", m, {}, "CHAT_MSG_SAY", "", 1, 1, 1, 1) end,
        { ns = ns, env = env, fail = { { ns.ChatDecor, "DecorateSender" } } })
      assert.equals("Thrall", m.PLAYER)
      assert.is_nil(rawget(m, "PLAYER"))
    end)
  end)

  ---------------------------------------------------------------------------
  -- The top requirement: never a Lua error when ElvUI, Prat or the client's C_AddOns changes
  -- shape (COMPAT-004). Each row hands the adapter one wrong-typed piece (a boolean, a string,
  -- a number, a function returning one): no hook, no error (the global ring check and
  -- env.errors stay empty), and the one debug note where the adapter gives one.
  describe("a changed addon shape (COMPAT-004)", function()
    local WRONG = { true, "x", 1 }

    local function login()
      fake.fire("ADDON_LOADED", "PlayerCodex", false)
      fake.fire("PLAYER_LOGIN")
    end
    local function assertOff(note)
      assert.same({}, ns.Compat.Active())
      assert.same({ note }, notes())
      assert.same({}, ns.Guard.Errors())
      assert.same({}, env.errors)
    end

    local ELVUI = {
      { "the ElvUI global", "ElvUI[1]:GetModule", function(v) addon.assign(env, "ElvUI", v) end },
      { "ElvUI[1]", "ElvUI[1]:GetModule", function(v) addon.assign(env, "ElvUI", { v }) end },
      { "E.GetModule", "ElvUI[1]:GetModule", function(v) elv.E.GetModule = v end },
      { "the module GetModule returns", "CH:AddPluginIcons",
        function(v) elv.E.GetModule = function() return v end end },
      { "CH.AddPluginIcons", "CH:AddPluginIcons", function(v) elv.CH.AddPluginIcons = v end },
      { "E.private.chat", "E.private.chat", function(v) elv.E.private = { chat = v } end },
    }
    for _, case in ipairs(ELVUI) do
      for _, v in ipairs(WRONG) do
        it(("ElvUI: %s is %s (%s): off with one note, no hook, no error"):format(case[1], type(v), tostring(v)), function()
          load({ elvui = true, login = false })
          case[3](v)
          login()
          assert.same({}, elv.plugins)
          assertOff("ElvUI adapter off: " .. case[2] .. " is missing")
        end)
      end
    end

    for _, case in ipairs({
      { "the Prat global", function(v) addon.assign(env, "Prat", v) end },
      { "Prat.RegisterChatEvent", function(v) prat.Prat.RegisterChatEvent = v end },
    }) do
      for _, v in ipairs(WRONG) do
        it(("Prat: %s is %s (%s): off with one note, nothing registered, no error"):format(case[1], type(v), tostring(v)),
          function()
            load({ prat = true, login = false })
            case[2](v)
            login()
            assert.same({}, prat.entries("Prat_PreAddMessage"))
            assertOff("Prat adapter off: Prat.RegisterChatEvent is missing")
          end)
      end
    end

    -- Without a usable IsAddOnLoaded Compat cannot tell, so it waits for ADDON_LOADED like for
    -- an addon that is not loaded yet, with no note and no error.
    for _, v in ipairs(WRONG) do
      it(("C_AddOns is %s (%s): waits for ADDON_LOADED, no note, no error"):format(type(v), tostring(v)), function()
        load({ elvui = true, login = false })
        addon.assign(env, "C_AddOns", v)
        login()
        assert.same({}, ns.Compat.Active())
        assert.same({}, notes())
        assert.same({}, ns.Guard.Errors())
        assert.same({}, env.errors)
        fake.fire("ADDON_LOADED", "ElvUI", false)
        fake.flush()
        assert.same({ "ElvUI" }, ns.Compat.Active())
        assert.equals(1, #elv.plugins)
      end)
    end
  end)

  ---------------------------------------------------------------------------
  describe("the setting", function()
    it("chat icons off: no ElvUI icon, Prat lines plain; on again: back, no reload", function()
      load({ elvui = true, prat = true })
      ns.Store.SetSetting("chatIcons", false)
      assert.is_nil(elv.CH:GetPluginIcon(GUID, SENDER.positive))
      assert.equals(pratLine("SAY", "positive"), prat.line("CHAT_MSG_SAY", "hi", SENDER.positive))
      ns.Store.SetSetting("chatIcons", true)
      assert.equals(ICON.positive, elv.CH:GetPluginIcon(GUID, SENDER.positive))
      assert.equals(pratLine("SAY", "positive", ICON.positive), prat.line("CHAT_MSG_SAY", "hi", SENDER.positive))
    end)
  end)

  ---------------------------------------------------------------------------
  describe("while chat is locked (SAFE-009, COMPAT-006)", function()
    local function spies()
      local s = { CanRead = ui.spy(ns.Guard, "CanRead"), CanReadAll = ui.spy(ns.Guard, "CanReadAll") }
      for _, mod in ipairs({ { "Names", ns.Names }, { "Store", ns.Store } }) do
        local names = {}
        for k, v in pairs(mod[2]) do
          if type(v) == "function" then names[#names + 1] = k end
        end
        for _, k in ipairs(names) do s[mod[1] .. "." .. k] = ui.spy(mod[2], k) end
      end
      return s
    end
    local function total(s)
      local n = 0
      for _, spy in pairs(s) do n = n + spy.n end
      return n
    end
    local function vets() return fake.secretCalls.canaccessvalue + fake.secretCalls.issecretvalue end

    before_each(function() load({ elvui = true, prat = true }) end)

    it("the adapter callbacks return before reading anything they are given", function()
      lock()
      assert.is_true(ns.Guard.IsChatLocked())
      local s, before = spies(), vets()
      local reads, writes = 0, 0
      local m = setmetatable({}, {
        __index = function() reads = reads + 1 end,
        __newindex = function() writes = writes + 1 end,
      })
      for _, kind in ipairs({ "string", "number", "boolean" }) do
        local v = secret.new(kind)
        assert.equals(1, pack(elv.plugins[1](v)).n)
        assert.is_nil(elv.plugins[1](v))
        assert.is_nil(ns.ChatDecor.SenderIcon(v))
      end
      pratEntry()("Prat_PreAddMessage", m, {}, "CHAT_MSG_SAY")
      pratEntry()(secret.new("string"), secret.new("string"))
      assert.equals(0, reads)
      assert.equals(0, writes)
      assert.equals(0, total(s))
      assert.equals(before, vets())
      assert.same({}, ns.Guard.Errors())
      assert.same({}, env.errors)
    end)

    it("positive control: the same spies and the message proxy see the unlocked path", function()
      local s = spies()
      local reads = 0
      local m = setmetatable({}, { __index = function(_, k)
        reads = reads + 1
        if k == "PLAYER" then return "Thrall" end
        if k == "PLAYERLINK" then return SENDER.positive end
      end })
      pratEntry()("Prat_PreAddMessage", m, {}, "CHAT_MSG_SAY")
      assert.equals(2, reads)
      assert.equals(ICON.positive .. "Thrall", rawget(m, "PLAYER"))
      assert.equals(ICON.positive, elv.plugins[1](SENDER.positive))
      assert.is_true(s.CanRead.n >= 4)
      assert.equals(2, s["Names.FromChatSender"].n)
      assert.equals(2, s["Store.Get"].n)
    end)

    it("a restriction pauses both, and its end resumes both", function()
      lock()
      assert.is_nil(elv.CH:GetPluginIcon(GUID, SENDER.positive))
      assert.equals(pratLine("SAY", "positive"), prat.line("CHAT_MSG_SAY", "hi", SENDER.positive))
      unlock()
      assert.equals(ICON.positive, elv.CH:GetPluginIcon(GUID, SENDER.positive))
      assert.equals(pratLine("SAY", "positive", ICON.positive), prat.line("CHAT_MSG_SAY", "hi", SENDER.positive))
    end)
  end)

  ---------------------------------------------------------------------------
  -- TASK-017's Chattynator adapter turns itself on; Compat lists it too.
  describe("the debug report's adapters (COMPAT-005)", function()
    local WITH_CHATTYNATOR = ui.filesBefore("Core/Init.lua")
    for _, f in ipairs({ "Core/Init.lua", "Integrations/ChatDecor.lua", "Integrations/ChatHover.lua",
      "Integrations/Compat/Chattynator.lua", "Integrations/Compat/Compat.lua", "Integrations/Compat/ElvUI.lua",
      "Integrations/Compat/Prat.lua" }) do
      WITH_CHATTYNATOR[#WITH_CHATTYNATOR + 1] = f
    end

    it("lists the Chattynator adapter once it is on, after Compat's own", function()
      load({ files = WITH_CHATTYNATOR, chattynator = true })
      assert.is_true(ns.CompatChattynator.Active())
      assert.same({ "Chattynator" }, ns.Compat.Active())
      assert.equals("Adapters: Chattynator", report("Adapters:"))
      load({ files = WITH_CHATTYNATOR, chattynator = true, elvui = true })
      assert.equals("Adapters: ElvUI, Chattynator", report("Adapters:"))
    end)

    it("does not list Chattynator while it is not loaded", function()
      load({ files = WITH_CHATTYNATOR })
      assert.is_false(ns.CompatChattynator.Active())
      assert.same({}, ns.Compat.Active())
      assert.equals("Adapters: none", report("Adapters:"))
    end)

    -- 1.5.0 (TASK-058): with every file loaded the word opens Report a bug, the report in its box
    it("/playercodex debug shows the adapters that are on and why one is off", function()
      load({ files = ui.FILES, elvui = true, prat = { register = false }, chattynator = true })
      assert.is_true(fake.slashCommand("/playercodex debug"))
      local printed = {}
      for line in ns.ReportWindow.Text():gmatch("[^\n]+") do printed[line] = true end
      assert.is_true(printed["Adapters: ElvUI, Chattynator"])
      assert.is_true(printed["  - Prat adapter off: Prat.RegisterChatEvent is missing"])
      assert.same({}, env.errors)
    end)
  end)
end)
