-- GuildSync (Integrations/GuildSync.lua, TASK-058; guild-sync design; DR-019): the guild sync in the game,
-- end to end between whole clients (each the full TOC with its own fakes), their addon messages carried
-- by a bus: the guild channel to every other client in the guild, a whisper to its target.
local ui = require("spec.helpers.ui")
local secret = require("spec.helpers.secret")

local GUILD = { "Horde Elite", "Member", 3 }
local PREFIX = "PlayerCodexSync"

describe("GuildSync", function()
  local clock, clients

  local function client(name, opts)
    opts = opts or {}
    local c = { name = name, full = name .. "-ArgentDawn", sent = 0, changes = {} }
    local settings = { introSeen = true, newsSeen = "9.9.9", guildSync = opts.sync ~= false }
    for k, v in pairs(opts.settings or {}) do settings[k] = v end
    c.ns, c.env, c.fake, c.out = ui.load({ client = "retail", globals = { time = function() return clock end },
      login = opts.login, db = opts.db or { version = 4, client = "retail", notes = opts.notes or {},
        settings = settings, sync = opts.syncState } })
    c.fake.units.player.name = name
    c.ns.GuildSync.OnChange(function(keys) c.changes[#c.changes + 1] = keys or "all" end)
    clients[#clients + 1] = c
    return c
  end

  local function join(c)
    c.fake.inGuild = true
    c.fake.units.player.guild = GUILD
    for _, other in ipairs(clients) do
      for _, member in ipairs(clients) do
        if member.fake.inGuild then other.fake.guildMembers[member.full] = true end
      end
    end
    c.fake.fire("PLAYER_GUILD_UPDATE", "player")
    c.fake.fire("GUILD_ROSTER_UPDATE") -- the roster known: Guild sync publishes the player's notes only then
  end

  local function deliver()
    for _, from in ipairs(clients) do
      while from.sent < #from.fake.addonSent do
        from.sent = from.sent + 1
        local m = from.fake.addonSent[from.sent]
        for _, to in ipairs(clients) do
          if to ~= from then
            if m[3] == "WHISPER" then
              if m[4] == to.full or m[4] == to.name then to.fake.receiveAddon(m[1], m[2], "WHISPER", from.full) end
            elseif m[3] == "GUILD" and to.fake.inGuild and from.fake.inGuild then
              to.fake.receiveAddon(m[1], m[2], "GUILD", from.full)
            end
          end
        end
      end
    end
  end

  local function run(seconds, step)
    step = step or 0.1
    local t = 0
    deliver()
    while t < seconds - 1e-9 do
      local d = math.min(step, seconds - t)
      clock = clock + d
      for _, c in ipairs(clients) do c.fake.advance(d) end
      t = t + d
      deliver()
    end
  end

  local function kinds(c, from)
    local out = {}
    for i = from or 1, #c.fake.addonSent do
      local m = c.fake.addonSent[i]
      if m[1] == PREFIX and m[2]:byte(7) == 33 then out[#out + 1] = m[2]:sub(2, 2) .. ":" .. m[3] end
    end
    return out
  end

  local function has(list, item)
    for _, v in ipairs(list) do if v == item then return true end end
    return false
  end

  local function share(c, key, name, status, extra)
    local fields = { name = name, status = status, comment = "", shared = true }
    for k, v in pairs(extra or {}) do fields[k] = v end
    return c.ns.Store.Save(key, fields)
  end

  local function wireOf(c)
    local E, method = c.env.C_EncodingUtil, c.env.Enum.CompressionMethod.Deflate
    return c.ns.SyncWire.New({ serialize = E.SerializeCBOR, deserialize = E.DeserializeCBOR,
      compress = function(s) return E.CompressString(s, method) end,
      decompress = function(s) return E.DecompressString(s, method) end }, math.random, c.ns.Names.Key)
  end

  local function data(lane, notes, extra)
    local d = { author = "zzzzzzzz", name = "Ivan-ArgentDawn", lane = lane, from = 0, to = #notes, notes = notes, gone = {} }
    for k, v in pairs(extra or {}) do d[k] = v end
    return d
  end
  local function entry(key, name, status, counter)
    return { key = key, name = name, status = status, counter = counter }
  end

  local function receive(c, kind, payload, channel, sender)
    for _, text in ipairs(wireOf(c):Encode(kind, payload)) do
      c.fake.receiveAddon(PREFIX, text, channel, sender or "Ivan-ArgentDawn")
    end
  end

  local function status(c, key) return c.ns.GuildSync.Book():Status(key) end

  before_each(function()
    clock = 5000
    clients = {}
  end)

  it("GS-hello: on, in a guild, it says HELLO on the guild channel 10 to 20 s later", function()
    local a = client("Mirela")
    join(a)
    run(9.9)
    assert.same({}, kinds(a))
    run(10.2)
    assert.same({ "H:GUILD" }, kinds(a))
  end)

  it("GS-off-at-login: nothing is registered for the guild while the setting is off", function()
    local a = client("Mirela", { sync = false })
    join(a)
    share(a, "ninjaboy-argentdawn", "Ninjaboy-ArgentDawn", "negative")
    run(30)
    assert.same({}, kinds(a))
  end)

  it("GS-data: a shared note reaches a guildmate, whose book and subscribers hear it", function()
    local a, b = client("Mirela"), client("Ivan")
    join(a)
    join(b)
    run(25)
    b.changes = {}
    share(a, "ninjaboy-argentdawn", "Ninjaboy-ArgentDawn", "negative")
    run(3)
    assert.equals("negative", status(b, "ninjaboy-argentdawn"))
    local heard = false
    for _, keys in ipairs(b.changes) do
      if keys == "all" or keys["ninjaboy-argentdawn"] then heard = true end
    end
    assert.is_true(heard)
    local e = b.ns.GuildSync.Book():Entries("ninjaboy-argentdawn")[1]
    assert.equals("Mirela-ArgentDawn", e.authorName)
    assert.equals("mirela-argentdawn", e.via)
  end)

  it("GS-rating: Rating reads the guild's notes while sync runs, a change shows at once, and nothing once it is off", function()
    local a, b = client("Mirela"), client("Ivan")
    join(a)
    join(b)
    run(25)
    share(a, "ninjaboy-argentdawn", "Ninjaboy-ArgentDawn", "negative")
    run(3)
    assert.equals("negative", b.ns.Rating.Status("ninjaboy-argentdawn"))
    assert.equals("negative", b.ns.Rating.Note("ninjaboy-argentdawn").status)
    share(a, "ninjaboy-argentdawn", "Ninjaboy-ArgentDawn", "positive")
    run(3)
    assert.equals("positive", b.ns.Rating.Note("ninjaboy-argentdawn").status)
    b.ns.GuildSync.SetEnabled(false)
    assert.is_nil(b.ns.Rating.Status("ninjaboy-argentdawn"))
  end)

  it("GS-private: a private note sends nothing", function()
    local a = client("Mirela")
    join(a)
    run(25)
    local before = #a.fake.addonSent
    a.ns.Store.Save("ninjaboy-argentdawn", { name = "Ninjaboy-ArgentDawn", status = "negative" })
    run(5)
    assert.same({}, kinds(a, before + 1))
  end)

  it("GS-filter: another prefix, our own sender and unreadable arguments change nothing", function()
    local b = client("Ivan")
    join(b)
    run(1)
    local d = data("open", { entry("x-argentdawn", "X-ArgentDawn", "negative", 1) })
    for _, text in ipairs(wireOf(b):Encode("D", d)) do b.fake.receiveAddon("PlayerCodex", text, "GUILD", "Ivan2-ArgentDawn") end
    for _, text in ipairs(wireOf(b):Encode("D", d)) do b.fake.receiveAddon(PREFIX, text, "GUILD", "Ivan-ArgentDawn") end
    local s = secret.new("string")
    for _, text in ipairs(wireOf(b):Encode("D", d)) do b.fake.receiveAddon(PREFIX, text, "GUILD", s) end
    assert.is_nil(status(b, "x-argentdawn"))
    receive(b, "D", d, "GUILD", "Other-ArgentDawn")
    assert.equals("negative", status(b, "x-argentdawn"))
  end)

  it("GS-whisper: a closed DATA by whisper from a guildmate is taken; from a stranger, open by whisper or closed on the guild channel it is not", function()
    local b = client("Ivan")
    join(b)
    b.fake.guildMembers["Mate-ArgentDawn"] = true
    run(1)
    receive(b, "D", data("closed", { entry("a-argentdawn", "A-ArgentDawn", "negative", 1) }), "WHISPER", "Stranger-ArgentDawn")
    receive(b, "D", data("open", { entry("b-argentdawn", "B-ArgentDawn", "negative", 1) }), "WHISPER", "Mate-ArgentDawn")
    receive(b, "D", data("closed", { entry("c-argentdawn", "C-ArgentDawn", "negative", 1) }), "GUILD", "Mate-ArgentDawn")
    assert.is_nil(status(b, "a-argentdawn"))
    assert.is_nil(status(b, "b-argentdawn"))
    assert.is_nil(status(b, "c-argentdawn"))
    receive(b, "D", data("closed", { entry("d-argentdawn", "D-ArgentDawn", "negative", 1) }), "WHISPER", "Mate-ArgentDawn")
    assert.equals("negative", status(b, "d-argentdawn"))
  end)

  it("GS-member: a note about a guildmate is whispered to the others, never to them and never on the guild channel", function()
    local a, b, n = client("Mirela"), client("Ivan"), client("Ninja")
    join(a)
    join(b)
    join(n)
    run(40)
    share(a, "ninja-argentdawn", "Ninja-ArgentDawn", "negative")
    run(5)
    assert.equals("negative", status(b, "ninja-argentdawn"))
    assert.is_nil(status(n, "ninja-argentdawn"))
    -- every DATA a sent, decoded: the note on ninja goes only by whisper, never to ninja
    local w = wireOf(a)
    for _, m in ipairs(a.fake.addonSent) do
      if m[1] == PREFIX then
        local kind, payload = w:Receive(m[3] .. (m[4] or ""), m[2], clock)
        if kind == "D" then
          for _, e in ipairs(payload.notes) do
            if e.key == "ninja-argentdawn" then
              assert.equals("WHISPER", m[3])
              assert.are_not.equal("Ninja-ArgentDawn", m[4])
            end
          end
        end
      end
    end
  end)

  it("GS-off: turning sync off empties the queue, sends one WITHDRAW, and clears the guild's notes at once", function()
    local a, b = client("Mirela"), client("Ivan")
    join(a)
    join(b)
    run(25)
    share(b, "ninjaboy-argentdawn", "Ninjaboy-ArgentDawn", "negative")
    run(3)
    assert.equals("negative", status(a, "ninjaboy-argentdawn"))
    for i = 1, 30 do share(a, "p" .. i .. "-argentdawn", "P" .. i .. "-ArgentDawn", "negative") end
    run(2.1, 0.7)
    local before = #a.fake.addonSent
    a.ns.GuildSync.SetEnabled(false)
    assert.is_false(a.ns.Store.Setting("guildSync"))
    assert.is_nil(status(a, "ninjaboy-argentdawn"))
    run(10)
    assert.same({ "W:GUILD" }, kinds(a, before + 1))
    assert.is_nil(a.ns.Store.Section("sync").withdraw)
  end)

  it("GS-off-locked: the WITHDRAW waits out a lock, and one that never went is sent at the next login", function()
    local a = client("Mirela")
    join(a)
    run(25)
    a.fake.chatLockdown = true
    local before = #a.fake.addonSent
    a.ns.GuildSync.SetEnabled(false)
    run(5)
    assert.same({}, kinds(a, before + 1))
    local sync = a.ns.Store.Section("sync")
    assert.is_true(sync.withdraw)
    -- the player logs out before the lock ends; at the next login, in the guild, with sync off
    clients = {}
    local again = client("Mirela", { sync = false, login = false, syncState = { id = sync.id, withdraw = true } })
    again.fake.inGuild, again.fake.units.player.guild = true, GUILD
    again.fake.fire("ADDON_LOADED", "PlayerCodex", false)
    again.fake.fire("PLAYER_LOGIN")
    run(1)
    assert.same({ "W:GUILD" }, kinds(again))
    assert.is_nil(again.ns.Store.Section("sync").withdraw)
  end)

  it("GS-lock: a change made while chat is locked is sent when the lock ends", function()
    local a = client("Mirela")
    join(a)
    run(25)
    a.fake.chatLockdown = true
    local before = #a.fake.addonSent
    share(a, "ninjaboy-argentdawn", "Ninjaboy-ArgentDawn", "negative")
    run(10)
    assert.same({}, kinds(a, before + 1))
    a.fake.chatLockdown = false
    run(3)
    assert.is_true(has(kinds(a, before + 1), "D:GUILD"))
  end)

  it("GS-throttle: a throttled text goes again, the same, 2 s later", function()
    local a = client("Mirela")
    join(a)
    run(25)
    local R = a.env.Enum.SendAddonMessageResult
    local refused, tries = 0, {}
    a.fake.addonResult = function(prefix, text)
      if prefix ~= PREFIX then return nil end
      tries[#tries + 1] = { text = text, at = clock }
      if refused == 0 then
        refused = 1
        return R.AddonMessageThrottle
      end
      return nil
    end
    share(a, "ninjaboy-argentdawn", "Ninjaboy-ArgentDawn", "negative")
    run(6, 0.05)
    assert.is_true(#tries >= 2)
    assert.equals(tries[1].text, tries[2].text)
    assert.is_true(math.abs(tries[2].at - tries[1].at - 2) < 0.11)
  end)

  it("GS-leave: out of the guild nothing more is sent", function()
    local a = client("Mirela")
    join(a)
    run(25)
    a.fake.inGuild = false
    a.fake.units.player.guild = nil
    a.fake.fire("PLAYER_GUILD_UPDATE", "player")
    local before = #a.fake.addonSent
    share(a, "ninjaboy-argentdawn", "Ninjaboy-ArgentDawn", "negative")
    run(10)
    assert.same({}, kinds(a, before + 1))
    assert.is_false(a.ns.GuildSync.Enabled())
  end)

  it("GS-roster: before the guild roster is known, nothing of the player's own goes out (Final review)", function()
    local a = client("Mirela")
    a.fake.inGuild = true
    a.fake.units.player.guild = GUILD
    a.fake.fire("PLAYER_GUILD_UPDATE", "player")
    share(a, "dina-argentdawn", "Dina-ArgentDawn", "negative")
    run(5)
    assert.same({}, kinds(a))
    assert.equals(1, a.fake.rosterAsked) -- sync asked for the roster when it started
    a.fake.fire("GUILD_ROSTER_UPDATE")
    run(3)
    assert.same({ "D:GUILD" }, kinds(a))
  end)

  it("GS-alts: a guild note about any character of the account is never kept, and one kept before is forgotten when that character logs in (review: alts)", function()
    local function login(name, db)
      local c = client(name, { login = false, db = db })
      c.fake.inGuild, c.fake.units.player.guild = true, GUILD
      c.fake.fire("ADDON_LOADED", "PlayerCodex", false)
      c.fake.fire("PLAYER_LOGIN")
      return c
    end
    local alt = login("Ninjaalt")
    local main = alt.ns.Names.Key("Ninjaboy-ArgentDawn")
    receive(alt, "D", data("open", { entry(main, "Ninjaboy-ArgentDawn", "negative", 1) }), "GUILD")
    run(1)
    assert.equals("negative", alt.ns.Rating.Status(main)) -- the main has not logged in since: unknown yet
    local again = login("Ninjaboy", alt.env.PlayerCodexDB) -- the same account, the main logs in
    assert.is_nil(again.ns.Rating.Status(main))
    assert.same({}, again.ns.GuildSync.Book():History(main))
    local back = login("Ninjaalt", again.env.PlayerCodexDB) -- back on the alt: a newer note about the main
    receive(back, "D", data("open", { entry(main, "Ninjaboy-ArgentDawn", "negative", 2) }, { from = 1, to = 2 }), "GUILD")
    run(1)
    assert.is_nil(back.ns.Rating.Status(main))
    assert.same({}, back.ns.GuildSync.Book():History(main))
  end)

  -- 1.5.1 (TASK-059; the owner, 2026-12-29: "moze tu provjeru u 1.5.1"): the game names the guild members that are
  -- characters of the player's account (C_Club's guild roster, C_AccountInfo.IsGUIDRelatedToLocalAccount: the owner's
  -- in-game /run of 2026-12-29 read them without an error). A guild note about one of them goes and never comes
  -- back, though that character never logged in with 1.5.x. ClubDocumentation.lua: GetGuildClubId (nilable),
  -- GetClubMembers(clubId) -> member ids and GetMemberInfo(clubId, id) -> { name, guid }, both secret in a chat
  -- lockdown; AccountInfoDocumentation.lua: IsGUIDRelatedToLocalAccount(guid) -> bool, a secret guid refused.
  local function account(c, members, mine, opts)
    opts = opts or {}
    local ids, info, calls = {}, {}, { members = 0, asked = {} }
    for i, m in ipairs(members) do
      ids[i] = "member" .. i
      info[ids[i]] = { name = m[1], guid = m[2] }
    end
    c.env.C_Club = {
      GetGuildClubId = function() if opts.noClub then return nil end return "7" end,
      GetClubMembers = function(club)
        assert(club == "7")
        calls.members = calls.members + 1
        local out = {}
        for i, id in ipairs(ids) do out[i] = id end
        return out
      end,
      GetMemberInfo = function(club, id)
        assert(club == "7")
        return info[id]
      end,
    }
    c.env.C_AccountInfo = { IsGUIDRelatedToLocalAccount = function(guid)
      assert(not secret.is(guid), "a secret guid reached IsGUIDRelatedToLocalAccount")
      calls.asked[#calls.asked + 1] = guid
      return mine[guid] == true
    end }
    return calls, ids, info
  end
  local function inGuild(c)
    c.fake.inGuild, c.fake.units.player.guild = true, GUILD
    c.fake.guildMembers["Ivan-ArgentDawn"] = true -- the author of the notes received below stays a member
    c.fake.fire("PLAYER_GUILD_UPDATE", "player")
  end

  it("GS-account: a guild member the game names as the player's own: its guild notes go at the roster, and later ones are dropped", function()
    local alt = client("Ninjaalt")
    inGuild(alt)
    local main, dina = alt.ns.Names.Key("Ninjaboy-ArgentDawn"), alt.ns.Names.Key("Dina-ArgentDawn")
    receive(alt, "D", data("open", { entry(main, "Ninjaboy-ArgentDawn", "negative", 1),
      entry(dina, "Dina-ArgentDawn", "positive", 2) }), "GUILD")
    run(1)
    assert.equals("negative", alt.ns.Rating.Status(main)) -- not known as the account's yet
    local calls = account(alt, { { "Ninjaalt", "Player-1-A" }, { "Ninjaboy", "Player-1-B" }, { "Dina", "Player-1-D" } },
      { ["Player-1-A"] = true, ["Player-1-B"] = true })
    alt.changes = {}
    alt.fake.fire("GUILD_ROSTER_UPDATE")
    run(1)
    assert.is_nil(alt.ns.Rating.Status(main))
    assert.same({}, alt.ns.GuildSync.Book():History(main))
    assert.equals("positive", alt.ns.Rating.Status(dina))
    assert.is_true(alt.env.PlayerCodexDB.sync.chars[main])
    assert.is_nil(alt.env.PlayerCodexDB.sync.chars[dina])
    local heard = false
    for _, keys in ipairs(alt.changes) do if keys == "all" or keys[main] then heard = true end end
    assert.is_true(heard, "the subscribers hear the change")
    receive(alt, "D", data("open", { entry(main, "Ninjaboy-ArgentDawn", "negative", 3) }, { from = 2, to = 3 }), "GUILD")
    run(1)
    assert.is_nil(alt.ns.Rating.Status(main))
    alt.fake.fire("GUILD_ROSTER_UPDATE")
    assert.equals(1, calls.members) -- read once a guild and session
    assert.same({ "Player-1-A", "Player-1-B", "Player-1-D" }, calls.asked)
  end)

  it("GS-account-wait: no guild club yet, an empty member list or a chat lockdown: read at a later roster update", function()
    local a = client("Ninjaalt")
    inGuild(a)
    local main = a.ns.Names.Key("Ninjaboy-ArgentDawn")
    local calls = account(a, { { "Ninjaboy", "Player-1-B" } }, { ["Player-1-B"] = true }, { noClub = true })
    a.fake.fire("GUILD_ROSTER_UPDATE")
    assert.equals(0, calls.members)
    local ids = select(2, account(a, {}, {}))
    a.fake.fire("GUILD_ROSTER_UPDATE")
    assert.is_nil(a.env.PlayerCodexDB.sync.chars[main])
    calls = account(a, { { "Ninjaboy", "Player-1-B" } }, { ["Player-1-B"] = true })
    a.fake.changeRestriction(a.env.Enum.AddOnRestrictionType.Chat, true)
    run(0.1) -- fake.flush would never end here: the sync's timers queue again
    assert.is_true(a.ns.Guard.IsChatLocked())
    a.fake.fire("GUILD_ROSTER_UPDATE")
    assert.equals(0, calls.members)
    a.fake.changeRestriction(a.env.Enum.AddOnRestrictionType.Chat, false)
    run(0.1)
    assert.is_false(a.ns.Guard.IsChatLocked())
    a.fake.fire("GUILD_ROSTER_UPDATE")
    assert.equals(1, calls.members)
    assert.is_true(a.env.PlayerCodexDB.sync.chars[main])
    assert.same({}, ids)
  end)

  it("GS-account-safe: a secret or missing name or guid is passed over; a client without the calls learns nothing, raising nothing", function()
    local a = client("Ninjaalt")
    inGuild(a)
    local calls, _, info = account(a, { { "Ninjaboy", "Player-1-B" }, { "Dina", "Player-1-D" }, { "Ivan", "Player-1-I" } },
      { ["Player-1-B"] = true, ["Player-1-D"] = true, ["Player-1-I"] = true })
    info.member1.guid = secret.new("string")
    info.member2.name = secret.new("string")
    info.member3 = nil
    a.fake.fire("GUILD_ROSTER_UPDATE")
    assert.equals(1, calls.members)
    assert.same({}, calls.asked)
    assert.is_nil(a.env.PlayerCodexDB.sync.chars[a.ns.Names.Key("Ninjaboy-ArgentDawn")])
    assert.is_nil(a.env.PlayerCodexDB.sync.chars[a.ns.Names.Key("Dina-ArgentDawn")])
    local b = client("Mirela")
    b.env.C_AccountInfo = nil
    inGuild(b)
    b.fake.fire("GUILD_ROSTER_UPDATE")
    assert.same({}, b.ns.Guard.Errors())
    assert.same({}, b.env.errors)
  end)

  it("GS-account-guild: another guild is read again", function()
    local a = client("Ninjaalt")
    inGuild(a)
    local calls = account(a, { { "Ninjaboy", "Player-1-B" } }, { ["Player-1-B"] = true })
    a.fake.fire("GUILD_ROSTER_UPDATE")
    assert.equals(1, calls.members)
    a.fake.units.player.guild = { "Other Guild", "Member", 3 }
    a.fake.fire("PLAYER_GUILD_UPDATE", "player")
    a.fake.fire("GUILD_ROSTER_UPDATE")
    assert.equals(2, calls.members)
  end)

  it("GS-join: with sync on, joining a guild later says HELLO to it at once (Final review)", function()
    local a = client("Mirela")
    join(a)
    run(25)
    a.fake.inGuild = false
    a.fake.units.player.guild = nil
    a.fake.fire("PLAYER_GUILD_UPDATE", "player")
    run(1)
    local before = #a.fake.addonSent
    a.fake.inGuild = true
    a.fake.units.player.guild = { "Other Guild", "Member", 3 }
    a.fake.fire("PLAYER_GUILD_UPDATE", "player")
    run(1)
    assert.same({ "H:GUILD" }, kinds(a, before + 1))
  end)

  it("GS-withdraw-later: a withdrawal still owed goes once the player is back in a guild (Final review)", function()
    local a = client("Mirela", { sync = false, login = false, syncState = { id = "abcdefgh", withdraw = true } })
    a.fake.fire("ADDON_LOADED", "PlayerCodex", false)
    a.fake.fire("PLAYER_LOGIN")
    run(1)
    assert.same({}, kinds(a))
    a.fake.chatLockdown = true -- the queue waits: further guild events must not queue it again
    a.fake.inGuild, a.fake.units.player.guild = true, GUILD
    a.fake.fire("PLAYER_GUILD_UPDATE", "player")
    a.fake.fire("GUILD_ROSTER_UPDATE")
    run(3)
    assert.same({}, kinds(a))
    a.fake.chatLockdown = false
    run(5)
    assert.same({ "W:GUILD" }, kinds(a))
    a.fake.fire("GUILD_ROSTER_UPDATE")
    run(1)
    assert.same({ "W:GUILD" }, kinds(a))
  end)

  it("GS-slice: a large DATA is applied 50 notes a frame", function()
    local b = client("Ivan")
    join(b)
    run(1)
    local notes = {}
    for i = 1, 120 do notes[i] = entry("p" .. i .. "-argentdawn", "P" .. i .. "-ArgentDawn", "negative", i) end
    receive(b, "D", data("open", notes), "GUILD", "Other-ArgentDawn")
    local function count()
      local n = 0
      for i = 1, 120 do if status(b, "p" .. i .. "-argentdawn") then n = n + 1 end end
      return n
    end
    assert.equals(50, count()) -- the rest after this frame (C_Timer.After(0), one slice each)
    b.fake.advance(0.01)
    assert.equals(120, count())
    assert.same({ zzzzzzzz = { open = 120, closed = 0 } }, b.ns.GuildSync.Book():Digest(b.ns.GuildSync.GuildKey()))
  end)

  it("GS-unignore: Stop ignoring sends a HELLO at once", function()
    local a = client("Mirela")
    join(a)
    run(25)
    local before = #a.fake.addonSent
    a.ns.GuildSync.Book():IgnoreMember("troll-argentdawn", "Troll-ArgentDawn")
    a.ns.GuildSync.Unignore("troll-argentdawn")
    run(0.1)
    assert.same({ "H:GUILD" }, kinds(a, before + 1))
  end)

  it("GS-quiet: nothing printed, no popup, no frame shown by the traffic", function()
    local a, b = client("Mirela"), client("Ivan")
    join(a)
    join(b)
    run(25)
    share(a, "ninjaboy-argentdawn", "Ninjaboy-ArgentDawn", "negative")
    run(5)
    assert.same({}, b.out)
    assert.same({}, b.fake.shownPopups())
    assert.same({}, b.env.errors or {})
    assert.same({}, b.ns.Guard.Errors())
  end)
end)
