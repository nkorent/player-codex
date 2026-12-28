-- ChatDecor (DR-006, TASK-010): the status icon before a noted sender's name, inside
-- the player link, and at the start of each noted player link in a system line. The
-- specs drive the client's own dispatch (spec/helpers/apis.lua, following
-- Blizzard_ChatFrameBase/Shared/ChatFrameFilters.lua), with the client's argument lists:
--   the sender name filter: ProcessSenderNameFilters(event, decoratedName, text, sender,
--     language, channelName, playerName2, specialFlags, zoneChannelID, channelIndex,
--     channelBaseName, languageID, lineID, senderGUID, bnSenderID, isMobile, discordInfo)
--     (ChatFrameUtil.lua:1076-1077, 1127: GetDecoratedSenderName hands on its varargs)
--   the message filter: ProcessMessageEventFilters(chatFrame, event, arg1..arg14)
--     (ChatFrameOverrides.lua:323-324)
-- The client skips a sender filter for an inaccessible name (ChatFrameFilters.lua:36-42)
-- and a message filter when canaccessvalue(...) fails (:115-119), so the secret, locked
-- and failure specs call the registered wrappers directly as well (D9): through the
-- dispatch they would prove nothing.
-- Loads the core plus ChatDecor only, so no other integration's hooks change a result.
local contained = require("spec.helpers.contained")
local rules = require("spec.helpers.static_rules")
local secret = require("spec.helpers.secret")
local style = require("spec.helpers.marker_style")
local ui = require("spec.helpers.ui")

local FILES = ui.filesBefore("Core/Init.lua")
FILES[#FILES + 1] = "Core/Init.lua"
FILES[#FILES + 1] = "Integrations/ChatDecor.lua"

-- Spelled out, not read from Icons.MARKER: the specs pin the art path.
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
local NOTES = {
  forever = { ["thrall doomhammer"] = note("positive"), ["jaina proudmoore"] = note("negative"),
    ["rexxar misha"] = note("neutral") },
  retail = { ["thrall-argentdawn"] = note("positive"), ["jaina-stormrage"] = note("negative"),
    ["rexxar-argentdawn"] = note("neutral") },
}
-- The client's sender argument (arg2); the retail fake's realm is "Argent Dawn".
local SENDER = {
  forever = { positive = "Thrall-Doomhammer", negative = "Jaina-Proudmoore", neutral = "Rexxar-Misha",
    none = "Garrosh-Hellscream" },
  retail = { positive = "Thrall", negative = "Jaina-Stormrage", neutral = "Rexxar-ArgentDawn",
    none = "Garrosh-ArgentDawn" },
}
local CHAT_TYPES = { "CHAT_MSG_SAY", "CHAT_MSG_YELL", "CHAT_MSG_WHISPER", "CHAT_MSG_GUILD", "CHAT_MSG_PARTY",
  "CHAT_MSG_RAID", "CHAT_MSG_CHANNEL" }

-- The /who result line (WHO_LIST_FORMAT, "|Hplayer:%s|h[%s]|h: Level %d %s %s - %s").
local WHO = "|Hplayer:Thrall-Doomhammer|h[Thrall-Doomhammer]|h: Level 60 Orc Shaman <Horde Elite> - Orgrimmar"
local NOTED_LINK = "|Hplayer:Jaina-Proudmoore|h[Jaina]|h has come online."
local NOTED_LINK_DECORATED = "|Hplayer:Jaina-Proudmoore|h[" .. ICON.negative .. "Jaina]|h has come online."

local function pack(...) return { n = select("#", ...), ... } end

-- How often the plain substring sub occurs in s.
local function count(s, sub)
  local n, at = 0, 1
  while true do
    local _, e = s:find(sub, at, true)
    if not e then return n end
    n, at = n + 1, e + 1
  end
end

describe("ChatDecor", function()
  local ns, env, fake

  -- The core and ChatDecor on client c, with NOTES[c] saved and chat icons on.
  -- opts.login = false leaves ADDON_LOADED / PLAYER_LOGIN to the spec.
  local function load(c, opts)
    opts = opts or {}
    ns, env, fake = ui.load({ client = c, files = FILES, login = opts.login,
      db = { version = 1, client = c, notes = NOTES[c],
        settings = { chatIcons = true, tooltipNotes = true, windows = {} } } })
    return ns, env, fake
  end
  local function loginNow()
    fake.fire("ADDON_LOADED", "PlayerCodex", false)
    fake.fire("PLAYER_LOGIN")
  end
  -- A chat line from sender, as GetDecoratedSenderName hands it to the filters.
  local function line(event, decorated, sender)
    return env.ChatFrameUtil.ProcessSenderNameFilters(event, decorated, "hello", sender, "", "", "", "",
      0, 0, "", 0, 7, "Player-1-00000001", 0, false, {})
  end
  -- A system line through the message filters: discard, then the 14 arguments.
  local function system(msg, ...)
    if select("#", ...) > 0 then
      return env.ChatFrameUtil.ProcessMessageEventFilters({}, "CHAT_MSG_SYSTEM", msg, ...)
    end
    return env.ChatFrameUtil.ProcessMessageEventFilters({}, "CHAT_MSG_SYSTEM", msg, "", "", "", "", "",
      0, 0, "", 0, 0, nil, 0, false)
  end
  local function T() return env.Enum.AddOnRestrictionType end
  local function lock() fake.changeRestriction(T().PvPMatch, true) end
  local function unlock()
    fake.changeRestriction(T().PvPMatch, false)
    fake.flush()
  end
  -- The registered wrappers.
  local function senderFilter() return fake.senderNameFilters[1] end
  local function systemFilter() return fake.messageEventFilters.CHAT_MSG_SYSTEM[1] end
  local function chatCalls()
    local out = {}
    for _, c in ipairs(fake.apiCalls) do
      if c[1]:find("^ChatFrameUtil%.") then out[#out + 1] = c end
    end
    return out
  end
  local function keys(t)
    local out = {}
    for k in pairs(t) do out[#out + 1] = k end
    table.sort(out)
    return out
  end

  ---------------------------------------------------------------------------
  describe("registration (D1, D10)", function()
    it("does nothing at file load and registers both filters at PLAYER_LOGIN", function()
      load("forever", { login = false })
      assert.same({}, fake.senderNameFilters)
      assert.same({}, fake.messageEventFilters)
      assert.same({}, chatCalls())
      local registered = ns.Init.Registered()
      assert.same({ "ChatDecor" }, registered)
      loginNow()
      assert.equals(1, #fake.senderNameFilters)
      assert.equals(1, #fake.messageEventFilters.CHAT_MSG_SYSTEM)
    end)

    it("registers one wrapped sender filter and one wrapped CHAT_MSG_SYSTEM filter, nothing else", function()
      load("forever")
      assert.equals(1, #fake.senderNameFilters)
      assert.same({ "CHAT_MSG_SYSTEM" }, keys(fake.messageEventFilters))
      assert.equals(1, #fake.messageEventFilters.CHAT_MSG_SYSTEM)
      assert.is_true(ns.Guard.IsWrapped(senderFilter()))
      assert.is_true(ns.Guard.IsWrapped(systemFilter()))
      local calls = chatCalls()
      assert.equals(2, #calls)
      assert.equals("ChatFrameUtil.AddSenderNameFilter", calls[1][1])
      assert.is_true(rawequal(senderFilter(), calls[1][2]))
      assert.equals("ChatFrameUtil.AddMessageEventFilter", calls[2][1])
      assert.equals("CHAT_MSG_SYSTEM", calls[2][2])
      assert.is_true(rawequal(systemFilter(), calls[2][3]))
      assert.same({}, fake.menuCallbacks)
      assert.same({}, fake.tooltipPostCalls)
      assert.same({}, fake.callbacks)
      assert.same({}, keys(fake.slashCmds))
      assert.same({}, fake.settings.added)
    end)

    it("registers during a restriction and decorates once it ends, with nothing else done (CHAT-009)", function()
      load("forever", { login = false })
      fake.restrictions[T().PvPMatch] = true
      loginNow()
      assert.is_true(ns.Guard.IsChatLocked())
      assert.equals(1, #fake.senderNameFilters)
      assert.equals("Thrall", line("CHAT_MSG_SAY", "Thrall", SENDER.forever.positive))
      fake.changeRestriction(T().PvPMatch, false)
      fake.flush()
      assert.is_false(ns.Guard.IsChatLocked())
      assert.equals(ICON.positive .. "Thrall", line("CHAT_MSG_SAY", "Thrall", SENDER.forever.positive))
    end)

    it("a failing registration is contained by Init", function()
      load("forever", { login = false })
      contained.assert_contained(loginNow, { ns = ns, env = env,
        fail = { { env.ChatFrameUtil, "AddSenderNameFilter" } } })
      assert.same({}, fake.senderNameFilters)
    end)
  end)

  ---------------------------------------------------------------------------
  for _, c in ipairs({ "forever", "retail" }) do
    describe("sender names on " .. c .. " (CHAT-001/011, COMPAT-001)", function()
      before_each(function() load(c) end)

      for _, event in ipairs(CHAT_TYPES) do
        it(event .. ": the status icon before a noted sender's name, none for others", function()
          local name = "|cffc79c6eName|r"
          for _, status in ipairs(STATUSES) do
            assert.equals(ICON[status] .. name, line(event, name, SENDER[c][status]))
          end
          assert.equals(name, line(event, name, SENDER[c].none))
        end)
      end

      it("prefixes exactly the icon, at chat font height, and changes nothing else (AC1, AC6)", function()
        local input = "|cffc79c6eThrall|r"
        local out = line("CHAT_MSG_SAY", input, SENDER[c].positive)
        assert.equals("|TInterface\\AddOns\\PlayerCodex\\Media\\Status-Positive:0|t|cffc79c6eThrall|r", out)
        assert.equals(ICON.positive, out:sub(1, #ICON.positive))
        assert.equals(input, out:sub(#ICON.positive + 1))
        assert.is_truthy(out:find("^|T[^|]+:0|t"))
      end)

      it("keys by the sender argument, never the name text (CHAT-011)", function()
        assert.equals(ICON.positive .. "Garrosh", line("CHAT_MSG_SAY", "Garrosh", SENDER[c].positive))
        assert.equals(SENDER[c].positive, line("CHAT_MSG_SAY", SENDER[c].positive, SENDER[c].none))
      end)

      it("run twice on its own output, adds no second icon (AC2, COMPAT-003)", function()
        local once = line("CHAT_MSG_SAY", "Thrall", SENDER[c].positive)
        local twice = line("CHAT_MSG_SAY", once, SENDER[c].positive)
        assert.equals(once, twice)
        assert.equals(1, count(twice, MEDIA))
        assert.equals(once, ns.ChatDecor.DecorateSender(once, SENDER[c].negative))
      end)

      it("makes no lookup for an empty sender and finds no note for a Battle.net one", function()
        local get = ui.spy(ns.Store, "Get")
        assert.equals("Thrall", line("CHAT_MSG_SYSTEM", "Thrall", ""))
        assert.equals(0, get.n)
        assert.equals("T", line("CHAT_MSG_BN_WHISPER", "T", "|Kq1|k"))
        assert.equals(1, get.n)
      end)

      it("RT-chat: a sender only the guild noted gets the guild's marker", function()
        local key = ns.Names.FromChatSender(SENDER[c].none)
        ns.Rating.SetGuild({ Status = function(_, k) return k == key and "negative" or nil end,
          Entries = function() return {} end })
        assert.equals(ICON.negative .. "Thrall", line("CHAT_MSG_SAY", "Thrall", SENDER[c].none))
        ns.Rating.SetGuild(nil)
        assert.equals("Thrall", line("CHAT_MSG_SAY", "Thrall", SENDER[c].none))
      end)

      it("returns a name that is no string as it is", function()
        assert.is_nil(ns.ChatDecor.DecorateSender(nil, SENDER[c].positive))
        assert.equals(42, ns.ChatDecor.DecorateSender(42, SENDER[c].positive))
        local t = {}
        assert.is_true(rawequal(t, ns.ChatDecor.DecorateSender(t, SENDER[c].positive)))
        assert.same({}, ns.Guard.Errors())
      end)
    end)
  end

  it("keys every spelling of a sender alike on forever", function()
    load("forever")
    for _, s in ipairs({ "Thrall-Doomhammer", "Thrall Doomhammer", "thrall-doomhammer", "THRALL  DOOMHAMMER" }) do
      assert.equals(ICON.positive .. "T", line("CHAT_MSG_SAY", "T", s), s)
    end
  end)

  it("keys every spelling of a sender alike on retail, and another realm apart", function()
    load("retail")
    for _, s in ipairs({ "Thrall", "Thrall-ArgentDawn", "thrall-argent dawn" }) do
      assert.equals(ICON.positive .. "T", line("CHAT_MSG_SAY", "T", s), s)
    end
    assert.equals("T", line("CHAT_MSG_SAY", "T", "Thrall-Stormrage"))
  end)

  ---------------------------------------------------------------------------
  describe("the setting and the store", function()
    before_each(function() load("forever") end)

    it("chat icons off: sender and system lines stay plain; on again: decorated, no reload", function()
      assert.is_true(ns.Store.SetSetting("chatIcons", false))
      assert.equals("Thrall", line("CHAT_MSG_SAY", "Thrall", SENDER.forever.positive))
      assert.equals(NOTED_LINK, select(2, system(NOTED_LINK)))
      assert.is_true(ns.Store.SetSetting("chatIcons", true))
      assert.equals(ICON.positive .. "Thrall", line("CHAT_MSG_SAY", "Thrall", SENDER.forever.positive))
      assert.equals(NOTED_LINK_DECORATED, select(2, system(NOTED_LINK)))
    end)

    it("a setting that is not there (the store never loaded) counts as off", function()
      ui.spy(ns.Store, "Setting", function() return nil end)
      assert.equals("Thrall", line("CHAT_MSG_SAY", "Thrall", SENDER.forever.positive))
      assert.equals(NOTED_LINK, ns.ChatDecor.RewriteSystem(NOTED_LINK))
    end)

    it("follows the store on the next line: saved, changed, deleted", function()
      local name, from = "|cffc79c6eGarrosh|r", SENDER.forever.none
      assert.equals(name, line("CHAT_MSG_SAY", name, from))
      assert.is_true(ns.Store.Save("garrosh hellscream", { status = "negative" }))
      assert.equals(ICON.negative .. name, line("CHAT_MSG_SAY", name, from))
      assert.is_true(ns.Store.Save("garrosh hellscream", { status = "positive" }))
      assert.equals(ICON.positive .. name, line("CHAT_MSG_SAY", name, from))
      assert.is_true(ns.Store.Delete("garrosh hellscream"))
      assert.equals(name, line("CHAT_MSG_SAY", name, from))
    end)
  end)

  ---------------------------------------------------------------------------
  -- CD-style: the marker in the chosen style (TASK-025; MARK-015..017, MARK-024)
  describe("the marker style (MARK-015..017)", function()
    local WORD = { positive = "Good", neutral = "Neutral", negative = "Bad" }
    local function marker(mode, status)
      return (mode[2] and ICON[status] or "") .. (mode[3] and style.chatWord(status, WORD[status]) or "")
    end

    for _, mode in ipairs(style.MODES) do
      it("CD-style " .. mode[1] .. ": one marker before the name, decorated once or twice, sender and system lines", function()
        load("forever")
        style.set(ns, mode[2], mode[3])
        for _, status in ipairs(STATUSES) do
          local once = line("CHAT_MSG_SAY", "|cffc79c6eThrall|r", SENDER.forever[status])
          assert.equals(marker(mode, status) .. "|cffc79c6eThrall|r", once)
          assert.equals(once, line("CHAT_MSG_SAY", once, SENDER.forever[status]))
          assert.equals(once, ns.ChatDecor.DecorateSender(once, SENDER.forever.negative)) -- another status adds nothing
          assert.equals(once, ns.ChatDecor.Decorate(once, status))
        end
        local want = "|Hplayer:Jaina-Proudmoore|h[" .. marker(mode, "negative") .. "Jaina]|h has come online."
        assert.equals(want, select(2, system(NOTED_LINK)))
        assert.equals(want, ns.ChatDecor.RewriteSystem(want))
        assert.equals(SENDER.forever.none, line("CHAT_MSG_SAY", SENDER.forever.none, SENDER.forever.none))
      end)
    end

    it("CD-style word only: [Bad Thrallica] in the link, with the word in Lifted Red", function()
      load("forever")
      style.set(ns, false, true)
      assert.equals("|cfeff6e5cBad|r Thrallica", line("CHAT_MSG_SAY", "Thrallica", SENDER.forever.negative))
    end)

    it("CD-style a custom word shows escaped, so it forms no code", function()
      load("forever")
      style.set(ns, true, true)
      style.custom(ns, { negative = "|cffNinja|r" })
      local out = line("CHAT_MSG_SAY", "Jaina", SENDER.forever.negative)
      assert.equals(ICON.negative .. "|cfeff6e5c||cffNinja||r|r Jaina", out)
      assert.equals(out, line("CHAT_MSG_SAY", out, SENDER.forever.negative))
    end)

    it("CD-elvui the ElvUI plugin string is the same marker: the word only gives |cfe6fe064Good|r ", function()
      load("forever")
      assert.equals(ICON.positive, ns.ChatDecor.SenderIcon(SENDER.forever.positive))
      style.set(ns, false, true)
      assert.equals("|cfe6fe064Good|r ", ns.ChatDecor.SenderIcon(SENDER.forever.positive))
      style.set(ns, true, true)
      assert.equals(ICON.positive .. "|cfe6fe064Good|r ", ns.ChatDecor.SenderIcon(SENDER.forever.positive))
      assert.is_nil(ns.ChatDecor.SenderIcon(SENDER.forever.none)) -- nil, never ""
      assert.is_nil(ns.ChatDecor.SenderIcon("Player-1-00000001"))
    end)

    it("CD-switch a change mid-session shows on the next line; a line already decorated keeps its marker", function()
      load("forever")
      local old = line("CHAT_MSG_SAY", "Jaina", SENDER.forever.negative)
      assert.equals(ICON.negative .. "Jaina", old)
      style.set(ns, false, true)
      assert.equals(style.chatWord("negative", "Bad") .. "Jaina", line("CHAT_MSG_SAY", "Jaina", SENDER.forever.negative))
      assert.equals(old, line("CHAT_MSG_SAY", old, SENDER.forever.negative)) -- one marker, the old look kept
      style.custom(ns, { negative = "Ninja" })
      assert.equals(style.chatWord("negative", "Ninja") .. "Jaina", line("CHAT_MSG_SAY", "Jaina", SENDER.forever.negative))
      style.set(ns, true, false)
      assert.equals(ICON.negative .. "Jaina", line("CHAT_MSG_SAY", "Jaina", SENDER.forever.negative))
    end)

    it("CD-style while locked nothing is decorated in any mode, and no Store setting is read", function()
      load("forever")
      style.set(ns, true, true)
      lock()
      local setting = ui.spy(ns.Store, "Setting")
      assert.equals("Jaina", line("CHAT_MSG_SAY", "Jaina", SENDER.forever.negative))
      assert.equals(0, setting.n)
    end)
  end)

  describe("system lines (CHAT-002)", function()
    local TWO = "|Hplayer:Thrall-Doomhammer|h[Thrall-Doomhammer]|h, |Hplayer:Garrosh-Hellscream|h[Garrosh]|h and "
      .. "|Hplayer:Jaina-Proudmoore:12:SYSTEM|h[|cff3fc7ebJaina|r]|h: Jaina-Proudmoore"
    local TWO_DECORATED = "|Hplayer:Thrall-Doomhammer|h[" .. ICON.positive .. "Thrall-Doomhammer]|h, "
      .. "|Hplayer:Garrosh-Hellscream|h[Garrosh]|h and "
      .. "|Hplayer:Jaina-Proudmoore:12:SYSTEM|h[" .. ICON.negative .. "|cff3fc7ebJaina|r]|h: Jaina-Proudmoore"
    local WHO_DECORATED = "|Hplayer:Thrall-Doomhammer|h[" .. ICON.positive
      .. "Thrall-Doomhammer]|h: Level 60 Orc Shaman <Horde Elite> - Orgrimmar"

    before_each(function() load("forever") end)

    it("puts the icon at the start of a /who result's link text", function()
      local r = pack(system(WHO))
      assert.is_false(r[1])
      assert.equals(WHO_DECORATED, r[2])
    end)

    it("decorates each noted link once, leaves an unnoted link and plain text alone (AC5)", function()
      local r = pack(system(TWO))
      assert.is_false(r[1])
      assert.equals(TWO_DECORATED, r[2])
    end)

    it("is stateless: a second run adds nothing", function()
      assert.equals(TWO_DECORATED, select(2, system(TWO_DECORATED)))
      assert.equals(TWO_DECORATED, ns.ChatDecor.RewriteSystem(TWO_DECORATED))
      assert.equals(WHO_DECORATED, ns.ChatDecor.RewriteSystem(WHO_DECORATED))
    end)

    it("only adds icons: every link of the input is in the output as it was (AC6)", function()
      for _, msg in ipairs({ WHO, TWO }) do
        local out = select(2, system(msg))
        assert.equals(msg, (out:gsub("|T[^|]+:0|t", "")))
        for link in msg:gmatch("|Hplayer:[^|]*|h") do
          assert.is_truthy(out:find(link, 1, true), link)
        end
      end
    end)

    it("leaves other link types, unbracketed links and plain names alone", function()
      for _, msg in ipairs({
        "|HBNplayer:Thrall-Doomhammer:1|h[Thrall-Doomhammer]|h",
        "|HplayerCommunity:Thrall-Doomhammer:1|h[Thrall-Doomhammer]|h",
        "|Hitem:19019|h[Thrall-Doomhammer]|h",
        "|Hplayer:Thrall-Doomhammer|hThrall-Doomhammer|h",
        "Thrall-Doomhammer has come online.",
      }) do
        assert.equals(msg, select(2, system(msg)))
      end
      assert.equals("|Hplayer:Garrosh-Hellscream|hG|h, |Hplayer:Thrall-Doomhammer|h[" .. ICON.positive .. "T]|h",
        ns.ChatDecor.RewriteSystem("|Hplayer:Garrosh-Hellscream|hG|h, |Hplayer:Thrall-Doomhammer|h[T]|h"))
    end)

    it("returns one value, and a message that is no string as it is", function()
      assert.equals(1, pack(ns.ChatDecor.RewriteSystem(WHO)).n)
      assert.is_nil(ns.ChatDecor.RewriteSystem(nil))
      assert.equals(42, ns.ChatDecor.RewriteSystem(42))
    end)

    it("passes the other arguments through, nil holes kept", function()
      local args = pack(WHO, "a", nil, 3, nil)
      local r = pack(system(unpack(args, 1, args.n)))
      assert.is_false(r[1])
      assert.equals(WHO_DECORATED, r[2])
      r = pack(systemFilter()({}, "CHAT_MSG_SYSTEM", unpack(args, 1, args.n)))
      assert.equals(args.n + 1, r.n)
      assert.is_false(r[1])
      assert.equals(WHO_DECORATED, r[2])
      for i = 2, args.n do assert.is_true(rawequal(args[i], r[i + 1]), "argument " .. i) end
    end)

    it("makes one Store.Get per player link, none for a line without one", function()
      local get = ui.spy(ns.Store, "Get")
      system(TWO)
      assert.equals(3, get.n)
      system("Thrall-Doomhammer has come online.")
      assert.equals(3, get.n)
    end)
  end)

  ---------------------------------------------------------------------------
  -- The owner (2026-12-09): as little memory as it can. The filters run for every chat line: a line
  -- from a noted sender, from a stranger, and a system line make no garbage (the decorated name is
  -- the same string each time, which Lua keeps once).
  describe("memory per line", function()
    local alloc = require("spec.helpers.alloc")
    local function growth(f)
      fake.recordCalls = false
      return alloc.grown(f)
    end
    local EXTRA, FRAME = {}, {}

    for _, c in ipairs({ "forever", "retail" }) do
      it("makes no garbage for a sender line, noted or not, on " .. c, function()
        load(c)
        local f = senderFilter()
        for _, who in ipairs({ SENDER[c].positive, SENDER[c].none }) do
          local grown = growth(function()
            f("CHAT_MSG_SAY", who, "hello", who, "", "", "", "", 0, 0, "", 0, 7, "Player-1-00000001", 0, false, EXTRA)
          end)
          assert.is_true(grown < alloc.NONE, who .. " grew " .. grown .. " KB")
        end
      end)
    end

    it("makes no garbage for a system line it leaves alone", function()
      load("forever")
      local f = systemFilter()
      local grown = growth(function()
        f(FRAME, "CHAT_MSG_SYSTEM", "You are now Away: AFK", "", "", "", "", "", 0, 0, "", 0, 0, nil, 0, false)
      end)
      assert.is_true(grown < alloc.NONE, "grew " .. grown .. " KB")
    end)
  end)

  describe("Decorate (D5)", function()
    before_each(function() load("forever") end)

    it("prefixes the icon of each status, and refuses anything else", function()
      for _, s in ipairs(STATUSES) do assert.equals(ICON[s] .. "x", ns.ChatDecor.Decorate("x", s)) end
      assert.equals("x", ns.ChatDecor.Decorate("x", nil))
      assert.equals("x", ns.ChatDecor.Decorate("x", "weird"))
      assert.equals("x", ns.ChatDecor.Decorate("x", 1))
      assert.is_nil(ns.ChatDecor.Decorate(nil, "positive"))
      assert.equals(42, ns.ChatDecor.Decorate(42, "positive"))
      local t = {}
      assert.is_true(rawequal(t, ns.ChatDecor.Decorate(t, "positive")))
    end)

    it("an icon anywhere in the text counts, a colour-wrapped one too", function()
      assert.equals(ICON.neutral .. "x", ns.ChatDecor.Decorate(ICON.neutral .. "x", "positive"))
      local wrapped = "|cffff0000" .. ICON.neutral .. "x|r"
      assert.equals(wrapped, ns.ChatDecor.Decorate(wrapped, "positive"))
    end)

    it("has no gates: the callers check the lock and the setting (TASK-016)", function()
      lock()
      assert.is_true(ns.Guard.IsChatLocked())
      assert.equals(ICON.positive .. "x", ns.ChatDecor.Decorate("x", "positive"))
      unlock()
      assert.is_true(ns.Store.SetSetting("chatIcons", false))
      assert.equals(ICON.positive .. "x", ns.ChatDecor.Decorate("x", "positive"))
    end)
  end)

  ---------------------------------------------------------------------------
  describe("unreadable values (CHAT-010, SAFE-005/006)", function()
    before_each(function() load("forever") end)

    it("returns a secret decorated name unchanged, vetted, with no error (AC3)", function()
      local name = secret.new("string")
      assert.is_true(rawequal(name, senderFilter()("CHAT_MSG_SAY", name, "hi", SENDER.forever.positive)))
      assert.is_true(fake.secretCalls.vetted(name))
      assert.is_true(rawequal(name, line("CHAT_MSG_SAY", name, SENDER.forever.positive)))
      assert.same({}, ns.Guard.Errors())
      assert.same({}, env.errors)
    end)

    for _, kind in ipairs({ "string", "number", "boolean" }) do
      it("returns the name unchanged for a secret " .. kind .. " sender, vetted, with no error", function()
        local s = secret.new(kind)
        assert.equals("Thrall", senderFilter()("CHAT_MSG_SAY", "Thrall", "hi", s))
        assert.is_true(fake.secretCalls.vetted(s))
        assert.same({}, ns.Guard.Errors())
        assert.same({}, env.errors)
      end)
    end

    it("returns a secret message unchanged; a secret later argument passes through unread (D9)", function()
      local msg = secret.new("string")
      local r = pack(systemFilter()({}, "CHAT_MSG_SYSTEM", msg, "x"))
      assert.is_false(r[1])
      assert.is_true(rawequal(msg, r[2]))
      assert.equals("x", r[3])
      assert.is_true(fake.secretCalls.vetted(msg))
      local s = secret.new("string")
      r = pack(systemFilter()({}, "CHAT_MSG_SYSTEM", NOTED_LINK, s))
      assert.is_false(r[1])
      assert.equals(NOTED_LINK_DECORATED, r[2])
      assert.is_true(rawequal(s, r[3]))
      assert.is_false(fake.secretCalls.vetted(s))
      assert.same({}, ns.Guard.Errors())
      assert.same({}, env.errors)
    end)

    it("Decorate returns a secret text unchanged and vetted", function()
      local t = secret.new("string")
      assert.is_true(rawequal(t, ns.ChatDecor.Decorate(t, "positive")))
      assert.is_true(fake.secretCalls.vetted(t))
    end)
  end)

  ---------------------------------------------------------------------------
  describe("while chat is locked (SAFE-009, CHAT-008/009)", function()
    -- Every Names and Store function, and Guard.CanRead / CanReadAll.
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
    local KINDS = { "string", "string", "string", "string", "number", "boolean" }

    before_each(function() load("forever") end)

    it("the entry points return every argument untouched before reading any of them (AC4)", function()
      lock()
      assert.is_true(ns.Guard.IsChatLocked())
      local s, before = spies(), vets()
      local args = { n = 17 }
      for i = 1, 17 do args[i] = secret.new(KINDS[(i - 1) % #KINDS + 1]) end

      local r = pack(senderFilter()(unpack(args, 1, 17)))
      assert.equals(1, r.n)
      assert.is_true(rawequal(args[2], r[1]))

      r = pack(systemFilter()(unpack(args, 1, 16)))
      assert.equals(15, r.n)
      assert.is_false(r[1])
      for i = 2, 15 do assert.is_true(rawequal(args[i + 1], r[i]), "argument " .. i) end

      assert.is_true(rawequal(args[1], ns.ChatDecor.DecorateSender(args[1], args[2])))
      assert.is_true(rawequal(args[3], ns.ChatDecor.RewriteSystem(args[3])))

      assert.equals(0, total(s))
      assert.equals(before, vets())
      assert.same({}, ns.Guard.Errors())
      assert.same({}, env.errors)
    end)

    it("positive control: the same spies see the unlocked path", function()
      local s = spies()
      assert.equals(ICON.positive .. "T", line("CHAT_MSG_SAY", "T", SENDER.forever.positive))
      assert.is_true(s.CanRead.n >= 2)
      assert.equals(1, s["Names.FromChatSender"].n)
      assert.equals(1, s["Store.Get"].n)
      local read = {}
      for i, call in ipairs(s["Store.Setting"].calls) do read[i] = call[1] end
      assert.same({ "chatIcons", "markerShowIcon", "markerShowWord" }, read) -- the gate, then Marker.Chat
      assert.equals(NOTED_LINK_DECORATED, ns.ChatDecor.RewriteSystem(NOTED_LINK))
      assert.equals(1, s["Names.FromLink"].n)
    end)

    it("a restriction pauses sender and system lines, and its end resumes both", function()
      lock()
      assert.equals("T", line("CHAT_MSG_SAY", "T", SENDER.forever.positive))
      assert.equals(NOTED_LINK, select(2, system(NOTED_LINK)))
      unlock()
      assert.equals(ICON.positive .. "T", line("CHAT_MSG_SAY", "T", SENDER.forever.positive))
      assert.equals(NOTED_LINK_DECORATED, select(2, system(NOTED_LINK)))
    end)

    it("pauses on the provisional lock, before the re-check", function()
      local State = env.Enum.AddOnRestrictionState
      fake.fire("ADDON_RESTRICTION_STATE_CHANGED", T().Chat, State.Activating)
      assert.equals("T", line("CHAT_MSG_SAY", "T", SENDER.forever.positive))
      fake.flush()
      assert.equals(ICON.positive .. "T", line("CHAT_MSG_SAY", "T", SENDER.forever.positive))
    end)
  end)

  ---------------------------------------------------------------------------
  describe("failures (DR-005)", function()
    before_each(function() load("forever") end)

    it("a throwing sender filter returns the name, through the client and called directly", function()
      local name, got = "|cffc79c6eThrall|r", nil
      contained.assert_contained(function() got = line("CHAT_MSG_SAY", name, SENDER.forever.positive) end,
        { ns = ns, env = env, fail = { { ns.Store, "Get" } } })
      assert.equals(name, got)
      contained.assert_contained(function()
        got = pack(senderFilter()("CHAT_MSG_SAY", name, "hi", SENDER.forever.positive))
      end, { ns = ns, env = env, fail = { { ns.Store, "Get" } } })
      assert.equals(1, got.n)
      assert.equals(name, got[1])
    end)

    it("a throwing system filter returns false and every argument", function()
      local args, r = pack(WHO, "a", nil, 3), nil
      contained.assert_contained(function()
        r = pack(systemFilter()({}, "CHAT_MSG_SYSTEM", unpack(args, 1, args.n)))
      end, { ns = ns, env = env, fail = { { ns.Names, "FromLink" } } })
      assert.equals(args.n + 1, r.n)
      assert.is_false(r[1])
      for i = 1, args.n do assert.is_true(rawequal(args[i], r[i + 1]), "argument " .. i) end
    end)
  end)

  ---------------------------------------------------------------------------
  describe("cost (NFR-008)", function()
    before_each(function() load("forever") end)

    it("one Store.Get per line, no walk over the notes", function()
      local get, all, cnt = ui.spy(ns.Store, "Get"), ui.spy(ns.Store, "All"), ui.spy(ns.Store, "Count")
      local pairsSpy, nextSpy = ui.spy(env, "pairs"), ui.spy(env, "next")
      line("CHAT_MSG_SAY", "T", SENDER.forever.positive)
      assert.equals(1, get.n)
      line("CHAT_MSG_SAY", "T", SENDER.forever.none)
      assert.equals(2, get.n)
      assert.equals(0, all.n + cnt.n + pairsSpy.n + nextSpy.n)
      -- The pairs spy does see a walk over the notes.
      ns.Store.All()
      assert.is_true(pairsSpy.n > 0)
    end)

    it("registers no OnUpdate handler and starts no timer", function()
      line("CHAT_MSG_SAY", "T", SENDER.forever.positive)
      system(WHO)
      assert.is_nil(fake.find(function(w) return w.scripts ~= nil and w.scripts.OnUpdate ~= nil end))
      assert.same({}, fake.timerDelays)
    end)

    it("reads exactly ChatFrameUtil, select and type as globals (no pairs, frame or timer)", function()
      assert.same({ "ChatFrameUtil", "select", "type" }, rules.globalReads("PlayerCodex/Integrations/ChatDecor.lua"))
    end)
  end)
end)
