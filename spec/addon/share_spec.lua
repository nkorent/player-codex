-- Share (Integrations/Share.lua, TASK-053; docs/superpowers/specs/2026-12-08-share-notes-design.md "The
-- flow", "The wire", "Restrictions and safety"): two clients, each its own addon, with the messages one
-- sends delivered to the other as the server would (a whisper to its target, a party message to every
-- member and back to its sender).
--   Sender: Share.Offer(target, keys) -> id | nil, why; one OFFER (no note content) to the party (or
--   instance) channel or by whisper; each ACCEPT within OFFER_TTL (120 s) from a member (or the named
--   player) gets the notes by whisper, the acceptor's own left out, paced at PACE (4) a second,
--   resent after BACKOFF (2 s) when throttled, paused while chat is locked; Share.Status() the line.
--   Receiver: an OFFER from a party member, friend or guild member, not ignored, with acceptShared on,
--   waits in line (3 at most, out of combat, OFFER_TTL) for Dialogs.ShareOffer; View sends ACCEPT,
--   the notes go to ShareWire's Assembler, then the import preview (ImportPreview.Show since 1.3.1, with the
--   sender's name), Import.Apply with the list's mark and the conflict pages. Anything wrong drops
--   the transfer without an error; 60 s of silence stops it (Dialogs.ShareStopped).
-- Task 6 builds the popups: here Dialogs' share functions are spies.
local ui = require("spec.helpers.ui")
local contained = require("spec.helpers.contained")

describe("Share", function()
  local clock
  local clients

  local function settings(t)
    local s = { introSeen = true, newsSeen = "9.9.9" }
    for k, v in pairs(t or {}) do s[k] = v end
    return s
  end

  -- A client: name (and second, the surname on Forever) as its player; full is the sender string
  -- the others see in CHAT_MSG_ADDON.
  local function client(name, opts)
    opts = opts or {}
    local kind = opts.client or "retail"
    local c = { name = name, second = opts.second }
    c.ns, c.env, c.fake = ui.load({ client = kind, globals = { time = function() return clock end },
      db = { version = 3, client = kind, notes = opts.notes or {}, settings = settings(opts.settings) } })
    c.fake.units.player.name, c.fake.units.player.second = name, opts.second
    c.full = opts.full or (kind == "retail" and name .. "-ArgentDawn" or name .. " " .. opts.second)
    c.sent = 0
    c.offers = ui.spy(c.ns.Dialogs, "ShareOffer", function() return true end)
    c.receiving = ui.spy(c.ns.Dialogs, "ShareReceiving", function() return true end)
    c.hidden = ui.spy(c.ns.Dialogs, "HideShareReceiving", function() end)
    c.stopped = ui.spy(c.ns.Dialogs, "ShareStopped", function() return true end)
    c.confirm = ui.spy(c.ns.ImportPreview, "Show", function() return true end)
    c.conflicts = ui.spy(c.ns.Conflicts, "Show", function() return true end)
    clients[#clients + 1] = c
    return c
  end

  -- a and b in one party (each the other's party1).
  local function party(a, b, instance)
    for _, pair in ipairs({ { a, b }, { b, a } }) do
      local me, other = pair[1], pair[2]
      me.fake.units.party1 = { name = other.name, second = other.second, player = true }
      me.fake.group = { kind = "party", units = { "party1" }, instance = instance }
    end
  end

  local function whispered(c, target)
    return target == c.full or target == c.name
  end

  -- Delivers what each client sent since the last call.
  local function deliver()
    for _, from in ipairs(clients) do
      while from.sent < #from.fake.addonSent do
        from.sent = from.sent + 1
        local m = from.fake.addonSent[from.sent]
        for _, to in ipairs(clients) do
          if m[3] == "WHISPER" then
            if to ~= from and whispered(to, m[4]) then to.fake.receiveAddon(m[1], m[2], "WHISPER", from.full) end
          elseif to == from or to.fake.group then
            to.fake.receiveAddon(m[1], m[2], m[3], from.full)
          end
        end
      end
    end
  end

  -- Time moves on for every client by seconds, in steps, delivering after each.
  local function run(seconds, step)
    step = step or 0.05
    local t = 0
    deliver()
    while t < seconds - 1e-9 do
      local d = math.min(step, seconds - t)
      for _, c in ipairs(clients) do c.fake.advance(d) end
      t = t + d
      deliver()
    end
  end

  local function texts(c, from)
    local out = {}
    for i = from or 1, #c.fake.addonSent do out[#out + 1] = c.fake.addonSent[i] end
    return out
  end

  local function typeOf(m) return m[2]:match("^1\t(%u+)\t") end

  local function note(status, comment, extra)
    local n = { name = "?", status = status, comment = comment or "", created = 5, updated = 6, source = "codex" }
    for k, v in pairs(extra or {}) do n[k] = v end
    return n
  end

  -- Mirelle shares Jaina, Anduin and Thrall's notes; Thrall receives (he has Anduin, rated better).
  local KEYS = { "jaina-argentdawn", "anduin-argentdawn", "thrall-argentdawn" }
  local function pair(opts)
    opts = opts or {}
    local a = client("Mirelle", { notes = {
      ["jaina-argentdawn"] = note("negative", "Left early.", { name = "Jaina-ArgentDawn", class = "MAGE", race = "Human",
        level = 60, guild = "Kirin Tor" }),
      ["anduin-argentdawn"] = note("negative", "Rude.", { name = "Anduin-ArgentDawn" }),
      ["thrall-argentdawn"] = note("negative", "About Thrall himself.", { name = "Thrall-ArgentDawn" }),
    } })
    local b = client("Thrall", { notes = { ["anduin-argentdawn"] = note("positive", "Great healer.",
      { name = "Anduin-ArgentDawn" }) }, settings = opts.settings })
    party(a, b, opts.instance)
    return a, b
  end

  before_each(function()
    clock = 5000
    clients = {}
  end)

  describe("SH-offer", function()
    it("sends one OFFER to the party with the count and no note content", function()
      local a = pair()
      local id = a.ns.Share.Offer("party", KEYS)
      assert.matches("^%l%l%l%l%l%l$", id)
      assert.is_true(a.fake.prefixes.PlayerCodex)
      assert.same({ { "PlayerCodex", "1\tOFFER\t" .. id .. "\t3", "PARTY" } }, texts(a))
      assert.same({ text = "Offered to your party." }, a.ns.Share.Status())
    end)

    it("uses the instance channel in an instance group, and whispers a named player", function()
      local a = pair({ instance = true })
      local id = a.ns.Share.Offer("party", KEYS)
      assert.same({ "PlayerCodex", "1\tOFFER\t" .. id .. "\t3", "INSTANCE_CHAT" }, a.fake.addonSent[1])
      local c = client("Garrosh")
      local id2 = c.ns.Share.Offer("Thrall", { "nobody" })
      assert.is_nil(id2)
      c.ns.Store.Save("jaina-argentdawn", { name = "Jaina-ArgentDawn", status = "neutral" })
      id2 = c.ns.Share.Offer("Thrall", { "jaina-argentdawn" })
      assert.same({ { "PlayerCodex", "1\tOFFER\t" .. id2 .. "\t1", "WHISPER", "Thrall" } }, texts(c))
      assert.same({ text = "Offered to Thrall-ArgentDawn." }, c.ns.Share.Status())
    end)

    it("refuses while locked, with no notes, out of a party, a bad name, or while a share runs", function()
      local a = pair()
      a.fake.chatLockdown = true
      assert.same({ nil, "locked" }, { a.ns.Share.Offer("party", KEYS) })
      a.fake.chatLockdown = false
      assert.same({ nil, "none" }, { a.ns.Share.Offer("party", { "nobody-argentdawn" }) })
      assert.same({ nil, "name" }, { a.ns.Share.Offer("Two Words", KEYS) })
      a.fake.group = nil
      assert.same({ nil, "noparty" }, { a.ns.Share.Offer("party", KEYS) })
      assert.is_string(a.ns.Share.Offer("Thrall", KEYS))
      assert.same({ nil, "busy" }, { a.ns.Share.Offer("Jaina", KEYS) })
      assert.equals(1, #a.fake.addonSent)
    end)

    it("offers 500 notes at most", function()
      local a = client("Mirelle")
      local keys = {}
      for i = 1, 600 do
        keys[i] = "p" .. i .. "-argentdawn"
        a.ns.Store.Save(keys[i], { name = "P" .. i .. "-ArgentDawn", status = "neutral" })
      end
      local id = a.ns.Share.Offer("Thrall", keys)
      assert.equals("1\tOFFER\t" .. id .. "\t500", a.fake.addonSent[1][2])
    end)
  end)

  describe("SH-accept", function()
    it("sends the notes to the acceptor alone, by whisper, at 4 a second, END last", function()
      local a, b = pair()
      local id = a.ns.Share.Offer("party", KEYS)
      deliver()
      assert.equals(1, b.offers.n)
      assert.same({ "Mirelle-ArgentDawn", 3 }, { b.offers.calls[1][1], b.offers.calls[1][2] })
      b.offers.calls[1][3]() -- View
      assert.same({ "PlayerCodex", "1\tACCEPT\t" .. id, "WHISPER", "Mirelle-ArgentDawn" }, b.fake.addonSent[1])
      a.fake.advance(1) -- the player read the popup: the pace allows a message at once
      deliver()
      local first = #a.fake.addonSent
      assert.equals(2, first) -- the OFFER, then the first note at once
      a.fake.advance(0.24)
      assert.equals(2, #a.fake.addonSent)
      a.fake.advance(0.01)
      assert.equals(3, #a.fake.addonSent)
      a.fake.advance(0.25)
      local sent = texts(a, 2)
      assert.same({ "NOTE", "NOTE", "END" }, { typeOf(sent[1]), typeOf(sent[2]), typeOf(sent[3]) })
      for _, m in ipairs(sent) do assert.same({ "WHISPER", "Thrall-ArgentDawn" }, { m[3], m[4] }) end
      assert.equals("1\tEND\t" .. id .. "\t2", sent[3][2])
      assert.same({ text = "Shared with Thrall-ArgentDawn.", tone = "positive" }, a.ns.Share.Status())
    end)

    it("keeps the pace after the offer: an ACCEPT at once waits a quarter second", function()
      local a, b = pair()
      local id = a.ns.Share.Offer("party", KEYS)
      a.fake.receiveAddon("PlayerCodex", "1\tACCEPT\t" .. id, "WHISPER", b.full)
      assert.equals(1, #a.fake.addonSent)
      a.fake.advance(0.24)
      assert.equals(1, #a.fake.addonSent)
      a.fake.advance(0.01)
      assert.equals(2, #a.fake.addonSent)
    end)

    it("shows the progress while it sends", function()
      local a, b = pair()
      a.ns.Share.Offer("party", KEYS)
      deliver()
      b.offers.calls[1][3]()
      a.fake.advance(1)
      deliver()
      assert.same({ text = "Sharing with Thrall-ArgentDawn: 1 / 2" }, a.ns.Share.Status())
    end)

    it("serves one acceptor once, and takes no ACCEPT from outside the party", function()
      local a, b = pair()
      local id = a.ns.Share.Offer("party", KEYS)
      a.fake.receiveAddon("PlayerCodex", "1\tACCEPT\t" .. id, "WHISPER", "Garrosh-ArgentDawn")
      assert.equals(1, #a.fake.addonSent)
      a.fake.receiveAddon("PlayerCodex", "1\tACCEPT\t" .. id, "WHISPER", "Thrall-ArgentDawn")
      a.fake.receiveAddon("PlayerCodex", "1\tACCEPT\t" .. id, "WHISPER", "Thrall-ArgentDawn")
      a.fake.advance(5)
      assert.equals(4, #a.fake.addonSent) -- OFFER, two notes, END: once
      a.fake.receiveAddon("PlayerCodex", "1\tACCEPT\tzzzzzz", "WHISPER", "Thrall-ArgentDawn")
      a.fake.advance(5)
      assert.equals(4, #a.fake.addonSent)
    end)
  end)

  describe("SH-self", function()
    it("never sends the acceptor their own note, whatever form their name comes in (Retail)", function()
      for _, sender in ipairs({ "Thrall-ArgentDawn", "Thrall" }) do
        clients = {}
        local a = pair()
        local id = a.ns.Share.Offer("party", KEYS)
        a.fake.receiveAddon("PlayerCodex", "1\tACCEPT\t" .. id, "WHISPER", sender)
        a.fake.advance(5)
        for _, m in ipairs(texts(a, 2)) do assert.is_nil(m[2]:find("Thrall", 1, true), m[2]) end
        assert.equals("1\tEND\t" .. id .. "\t2", a.fake.addonSent[#a.fake.addonSent][2])
      end
    end)

    it("never sends a Forever acceptor their own note", function()
      local a = client("Mirelle", { client = "forever", second = "Starwind", notes = {
        ["thrall doomhammer"] = note("negative", "x", { name = "Thrall Doomhammer" }),
        ["jaina proudmoore"] = note("neutral", "y", { name = "Jaina Proudmoore" }) } })
      local b = client("Thrall", { client = "forever", second = "Doomhammer" })
      party(a, b)
      local id = a.ns.Share.Offer("party", { "thrall doomhammer", "jaina proudmoore" })
      a.fake.receiveAddon("PlayerCodex", "1\tACCEPT\t" .. id, "WHISPER", "Thrall Doomhammer")
      a.fake.advance(5)
      local sent = texts(a, 2)
      assert.equals(2, #sent)
      assert.truthy(sent[1][2]:find("Jaina Proudmoore", 1, true))
      assert.equals("1\tEND\t" .. id .. "\t1", sent[2][2])
    end)
  end)

  describe("SH-throttle", function()
    it("resends a throttled message after 2 s, once, and goes on", function()
      local a, b = pair()
      local id = a.ns.Share.Offer("party", KEYS)
      local R = a.env.Enum.SendAddonMessageResult
      local refused = 0
      a.fake.addonResult = function(_, text)
        if text:find("^1\tNOTE\t" .. id .. "\t2\t") and refused == 0 then
          refused = 1
          return R.AddonMessageThrottle
        end
        return R.Success
      end
      a.fake.advance(1)
      a.fake.receiveAddon("PlayerCodex", "1\tACCEPT\t" .. id, "WHISPER", b.full)
      assert.equals(2, #a.fake.addonSent) -- the first note at once
      a.fake.advance(0.25)
      assert.equals(2, #a.fake.addonSent) -- the second note refused
      a.fake.advance(1.9)
      assert.equals(2, #a.fake.addonSent)
      a.fake.advance(0.1)
      assert.equals(3, #a.fake.addonSent)
      a.fake.advance(1)
      local sent = texts(a, 2)
      assert.same({ "NOTE", "NOTE", "END" }, { typeOf(sent[1]), typeOf(sent[2]), typeOf(sent[3]) })
      assert.truthy(sent[2][2]:find("^1\tNOTE\t" .. id .. "\t2\t"))
    end)
  end)

  describe("SH-lock", function()
    it("pauses while chat messaging is locked down and resumes after", function()
      local a, b = pair()
      local id = a.ns.Share.Offer("party", KEYS)
      a.fake.advance(1)
      a.fake.receiveAddon("PlayerCodex", "1\tACCEPT\t" .. id, "WHISPER", b.full)
      a.fake.chatLockdown = true
      a.fake.advance(30)
      assert.equals(2, #a.fake.addonSent)
      a.fake.chatLockdown = false
      a.fake.advance(3)
      assert.equals(4, #a.fake.addonSent)
    end)

    it("pauses on the client's restriction and resumes when it ends", function()
      local a, b = pair()
      local id = a.ns.Share.Offer("party", KEYS)
      a.fake.advance(1)
      a.fake.receiveAddon("PlayerCodex", "1\tACCEPT\t" .. id, "WHISPER", b.full)
      local E = a.env.Enum.AddOnRestrictionType
      a.fake.changeRestriction(E.Encounter, true)
      a.fake.advance(31) -- off the 2 s poll: the end of the restriction resumes at once
      assert.equals(2, #a.fake.addonSent)
      a.fake.changeRestriction(E.Encounter, false)
      a.fake.advance(0.5)
      assert.equals(4, #a.fake.addonSent)
    end)
  end)

  describe("SH-offline", function()
    it("stops on TargetOffline with its line", function()
      local a, b = pair()
      local id = a.ns.Share.Offer("party", KEYS)
      local R = a.env.Enum.SendAddonMessageResult
      a.fake.addonResult = function(_, text) return text:find("^1\tNOTE") and R.TargetOffline or R.Success end
      a.fake.receiveAddon("PlayerCodex", "1\tACCEPT\t" .. id, "WHISPER", b.full)
      a.fake.advance(5)
      assert.equals(1, #a.fake.addonSent)
      assert.same({ text = "Sharing stopped: Thrall-ArgentDawn is offline.", tone = "negative" }, a.ns.Share.Status())
    end)
  end)

  describe("SH-ttl", function()
    it("ends an offer no one answers after 120 s, then takes no ACCEPT and is free again", function()
      local a, b = pair()
      local id = a.ns.Share.Offer("party", KEYS)
      a.fake.advance(119)
      assert.same({ nil, "busy" }, { a.ns.Share.Offer("party", KEYS) })
      a.fake.advance(1)
      assert.same({ text = "No answer from your party.", tone = "neutral" }, a.ns.Share.Status())
      a.fake.receiveAddon("PlayerCodex", "1\tACCEPT\t" .. id, "WHISPER", b.full)
      a.fake.advance(5)
      assert.equals(1, #a.fake.addonSent)
      assert.is_string(a.ns.Share.Offer("party", KEYS))
    end)

    it("takes no ACCEPT after 120 s while it still serves an earlier one", function()
      local a, b = pair()
      a.fake.units.party2 = { name = "Garrosh", player = true }
      a.fake.group.units = { "party1", "party2" }
      local id = a.ns.Share.Offer("party", KEYS)
      a.fake.advance(119.9)
      a.fake.receiveAddon("PlayerCodex", "1\tACCEPT\t" .. id, "WHISPER", b.full)
      a.fake.advance(0.2) -- 120.1: the offer closed, Thrall still served
      a.fake.receiveAddon("PlayerCodex", "1\tACCEPT\t" .. id, "WHISPER", "Garrosh-ArgentDawn")
      a.fake.advance(5)
      for _, m in ipairs(texts(a, 2)) do assert.equals("Thrall-ArgentDawn", m[4]) end
    end)

    it("names the player a whispered offer went to", function()
      local a = pair()
      a.ns.Share.Offer("Thrall", KEYS)
      a.fake.advance(120)
      assert.same({ text = "No answer from Thrall-ArgentDawn.", tone = "neutral" }, a.ns.Share.Status())
    end)

    it("shows a decline", function()
      local a, b = pair()
      a.ns.Share.Offer("Thrall", KEYS)
      deliver()
      b.offers.calls[1][4]() -- Decline
      deliver()
      assert.same({ text = "Thrall-ArgentDawn declined.", tone = "neutral" }, a.ns.Share.Status())
      assert.is_string(a.ns.Share.Offer("party", KEYS))
    end)
  end)

  describe("SH-busy", function()
    it("is busy from the offer to its end, and keeps the last line 10 s before clearing it", function()
      local a, b = pair()
      local changes = 0
      a.ns.Share.OnChange(function() changes = changes + 1 end)
      assert.is_false(a.ns.Share.Busy())
      a.ns.Share.Offer("Thrall", KEYS)
      assert.is_true(a.ns.Share.Busy())
      a.fake.advance(1)
      a.fake.receiveAddon("PlayerCodex", "1\tACCEPT\t" .. a.fake.addonSent[1][2]:match("OFFER\t(%l+)"), "WHISPER", b.full)
      a.fake.advance(1)
      assert.is_false(a.ns.Share.Busy())
      assert.same({ text = "Shared with Thrall-ArgentDawn.", tone = "positive" }, a.ns.Share.Status())
      local before = changes
      a.fake.advance(9.4) -- the END went at +0.5 after the ACCEPT: 10 s from then
      assert.is_table(a.ns.Share.Status())
      a.fake.advance(0.1)
      assert.is_nil(a.ns.Share.Status())
      assert.equals(before + 1, changes)
    end)

    it("keeps a new share's line when an old one's 10 s run out", function()
      local a = pair()
      a.ns.Share.Offer("Thrall", KEYS)
      a.fake.advance(120) -- no answer: the share ends, its line held 10 s
      a.fake.advance(5)
      a.ns.Share.Offer("party", KEYS)
      a.fake.advance(5)
      assert.same({ text = "Offered to your party." }, a.ns.Share.Status())
    end)

    it("keeps a newer ended share's line when an older one's 10 s run out", function()
      local a, b = pair()
      a.ns.Share.Offer("Garrosh", KEYS) -- a whisper Thrall never sees
      a.fake.advance(120) -- no answer: ended, its line held until 130
      a.fake.advance(5)
      a.ns.Share.Offer("Thrall", KEYS)
      deliver()
      b.offers.calls[1][4]() -- Thrall declines at once (125): ended, held until 135
      deliver()
      a.fake.advance(5.5) -- 130.5: the first hold is over, the second not
      assert.same({ text = "Thrall-ArgentDawn declined.", tone = "neutral" }, a.ns.Share.Status())
    end)

    it("sends no ACCEPT for an offer that expired while its popup showed", function()
      local _, b = pair()
      b.fake.receiveAddon("PlayerCodex", "1\tOFFER\tabcdef\t1", "WHISPER", "Mirelle-ArgentDawn")
      b.fake.advance(121)
      b.offers.calls[1][3]()
      assert.same({}, b.fake.addonSent)
      assert.equals(0, b.receiving.n)
    end)
  end)

  describe("SH-trust", function()
    local function offerFrom(b, sender)
      b.fake.receiveAddon("PlayerCodex", "1\tOFFER\tabcdef\t3", "WHISPER", sender)
    end

    it("drops an offer from a stranger, an ignored member, or with Accept shared notes off", function()
      local _, b = pair()
      offerFrom(b, "Garrosh-ArgentDawn")
      b.fake.ignored = { ["Mirelle-ArgentDawn"] = true }
      offerFrom(b, "Mirelle-ArgentDawn")
      b.fake.ignored = { Mirelle = true }
      offerFrom(b, "Mirelle-ArgentDawn")
      b.fake.ignored = {}
      b.ns.Store.SetSetting("acceptShared", false)
      offerFrom(b, "Mirelle-ArgentDawn")
      assert.equals(0, b.offers.n)
      b.ns.Store.SetSetting("acceptShared", true)
      offerFrom(b, "Mirelle-ArgentDawn")
      assert.equals(1, b.offers.n)
    end)

    it("asks the bare name only when the realm is the player's own", function()
      local b = client("Thrall")
      b.fake.friends = { Jaina = true } -- Jaina of Argent Dawn
      offerFrom(b, "Jaina-Kazzak")
      assert.equals(0, b.offers.n)
    end)

    it("takes an offer from a friend or a guild member outside the party", function()
      local b = client("Thrall")
      b.fake.friends = { Jaina = true }
      offerFrom(b, "Jaina-ArgentDawn")
      assert.equals(1, b.offers.n)
      b.offers.calls[1][4]()
      b.fake.guildMembers = { ["Anduin-Kazzak"] = true }
      offerFrom(b, "Anduin-Kazzak")
      assert.equals(2, b.offers.n)
    end)

    it("ignores its own offer coming back on the party channel, even as a member of its own guild", function()
      local a = pair()
      a.fake.guildMembers = { ["Mirelle-ArgentDawn"] = true, Mirelle = true }
      a.ns.Share.Offer("party", KEYS)
      deliver()
      assert.equals(0, a.offers.n)
    end)
  end)

  describe("SH-queue", function()
    it("keeps 3 offers waiting behind the shown one and drops a fourth", function()
      local b = client("Thrall")
      b.fake.friends = { A = true, B = true, C = true, D = true, E = true }
      for _, who in ipairs({ "A", "B", "C", "D", "E" }) do
        b.fake.receiveAddon("PlayerCodex", "1\tOFFER\t" .. ("abcde" .. who:lower()) .. "\t1", "WHISPER", who .. "-ArgentDawn")
      end
      assert.equals(1, b.offers.n)
      for i = 1, 4 do b.offers.calls[i][4]() end
      assert.equals(4, b.offers.n)
      assert.same({ "A-ArgentDawn", "B-ArgentDawn", "C-ArgentDawn", "D-ArgentDawn" },
        { b.offers.calls[1][1], b.offers.calls[2][1], b.offers.calls[3][1], b.offers.calls[4][1] })
    end)

    it("waits for the end of combat, and drops an offer older than 120 s by then", function()
      local b = client("Thrall")
      b.fake.friends = { A = true, B = true }
      b.fake.enterCombat()
      b.fake.receiveAddon("PlayerCodex", "1\tOFFER\taaaaaa\t1", "WHISPER", "A-ArgentDawn")
      assert.equals(0, b.offers.n)
      b.fake.leaveCombat()
      assert.equals(1, b.offers.n)
      b.offers.calls[1][4]()
      b.fake.enterCombat()
      b.fake.receiveAddon("PlayerCodex", "1\tOFFER\tbbbbbb\t1", "WHISPER", "B-ArgentDawn")
      b.fake.advance(121)
      b.fake.leaveCombat()
      assert.equals(1, b.offers.n)
    end)
  end)

  describe("SH-receive", function()
    it("View, the notes, the preview with the sender's name, then Import saves them marked and opens the conflicts", function()
      local a, b = pair()
      local id = a.ns.Share.Offer("party", KEYS)
      run(0.1)
      b.offers.calls[1][3]()
      assert.equals(1, b.receiving.n)
      assert.equals("Mirelle-ArgentDawn", b.receiving.calls[1][1])
      run(2)
      assert.equals(1, b.hidden.n)
      assert.equals(1, b.confirm.n)
      local call = b.confirm.calls[1]
      assert.equals("Mirelle-ArgentDawn", call[1])
      assert.is_true(call[4])
      local plan = call[2]
      assert.same({ 1, 1, 2 }, { #plan.toImport, #plan.conflicts, plan.found })
      assert.is_nil(b.ns.Store.Get("jaina-argentdawn"))
      clock = 6000
      call[3]() -- Import
      local j = b.ns.Store.Get("jaina-argentdawn")
      assert.same({ "negative", "Left early.", "MAGE", "Human", 60, "Kirin Tor", "shared", "Mirelle-ArgentDawn", id .. "-6000" },
        { j.status, j.comment, j.class, j.race, j.level, j.guild, j.source, j.from, j.list })
      assert.equals(1, b.conflicts.n)
      assert.same({ "anduin-argentdawn", "Mirelle-ArgentDawn" }, { b.conflicts.calls[1][1][1].key, b.conflicts.calls[1][2] })
      assert.equals("positive", b.ns.Store.Get("anduin-argentdawn").status)
    end)

    it("reassembles a long note sent in parts", function()
      local a, b = pair()
      a.ns.Store.Save("jaina-argentdawn", { comment = ("Ж"):rep(1000) }) -- Store.MAX_COMMENT characters
      a.ns.Share.Offer("party", { "jaina-argentdawn" })
      run(0.1)
      b.offers.calls[1][3]()
      run(10)
      assert.equals(1, b.confirm.n)
      b.confirm.calls[1][3]()
      assert.equals(("Ж"):rep(1000), b.ns.Store.Get("jaina-argentdawn").comment)
    end)

    it("lets the receiver cancel: CANCEL to the sender, who stops", function()
      local a, b = pair()
      a.ns.Share.Offer("party", KEYS)
      run(0.1)
      b.offers.calls[1][3]()
      deliver()
      b.receiving.calls[1][2]() -- Cancel
      assert.equals("CANCEL", typeOf(b.fake.addonSent[#b.fake.addonSent]))
      local before = #a.fake.addonSent
      run(5)
      assert.equals(before, #a.fake.addonSent)
      assert.equals(0, b.confirm.n)
      assert.same({ text = "Thrall-ArgentDawn declined.", tone = "neutral" }, a.ns.Share.Status())
    end)
  end)

  describe("SH-lies", function()
    local function fresh()
      local a, b = pair()
      return a, b
    end

    it("drops a NOTE for an offer never accepted", function()
      local _, b = fresh()
      b.fake.receiveAddon("PlayerCodex", "1\tOFFER\tabcdef\t1", "WHISPER", "Mirelle-ArgentDawn")
      b.fake.receiveAddon("PlayerCodex", "1\tNOTE\tabcdef\t1\t1\tJaina\tnegative\t\t\t\t\tx", "WHISPER", "Mirelle-ArgentDawn")
      b.fake.receiveAddon("PlayerCodex", "1\tEND\tabcdef\t1", "WHISPER", "Mirelle-ArgentDawn")
      assert.equals(0, b.confirm.n)
      assert.is_nil(b.ns.Store.Get("jaina-argentdawn"))
    end)

    local function accepted(b)
      b.fake.receiveAddon("PlayerCodex", "1\tOFFER\tabcdef\t1", "WHISPER", "Mirelle-ArgentDawn")
      b.offers.calls[b.offers.n][3]()
    end

    it("ignores a second OFFER from the sender mid-transfer", function()
      local _, b = fresh()
      accepted(b)
      b.fake.receiveAddon("PlayerCodex", "1\tOFFER\tzzzzzz\t9", "WHISPER", "Mirelle-ArgentDawn")
      assert.equals(1, b.offers.n)
      b.fake.receiveAddon("PlayerCodex", "1\tNOTE\tabcdef\t1\t1\tJaina\tnegative\t\t\t\t\tx", "WHISPER", "Mirelle-ArgentDawn")
      assert.equals(1, b.confirm.n)
      assert.equals(1, b.offers.n) -- nothing kept to show after it
    end)

    it("leaves out a note about the receiver, whatever the sender sent", function()
      local _, b = fresh()
      accepted(b)
      b.fake.receiveAddon("PlayerCodex", "1\tNOTE\tabcdef\t1\t1\tThrall-ArgentDawn\tnegative\t\t\t\t\tx", "WHISPER",
        "Mirelle-ArgentDawn")
      assert.equals(0, b.confirm.n)
      assert.is_nil(b.ns.Store.Get("thrall-argentdawn"))
    end)

    for _, case in ipairs({
      { "more notes than offered", "1\tNOTE\tabcdef\t1\t2\tJaina\tnegative\t\t\t\t\tx", nil, 1 },
      { "a bad status", "1\tNOTE\tabcdef\t1\t1\tJaina\tevil\t\t\t\t\tx", nil, 1 },
      { "another sender's note for the id", "1\tNOTE\tabcdef\t1\t1\tJaina\tnegative\t\t\t\t\tx", "Garrosh-ArgentDawn", 0 },
    }) do
      it("saves nothing for " .. case[1], function()
        local _, b = fresh()
        accepted(b)
        b.fake.receiveAddon("PlayerCodex", case[2], "WHISPER", case[3] or "Mirelle-ArgentDawn")
        assert.equals(case[4], b.stopped.n) -- a broken copy stops at once; another sender's message is only dropped
        b.fake.receiveAddon("PlayerCodex", "1\tEND\tabcdef\t1", "WHISPER", case[3] or "Mirelle-ArgentDawn")
        assert.equals(0, b.confirm.n)
        assert.is_nil(b.ns.Store.Get("jaina-argentdawn"))
        assert.same({}, b.ns.Guard.Errors())
        assert.same({}, b.env.errors)
      end)
    end

    it("drops a share over 600 KB", function()
      local _, b = fresh()
      b.fake.receiveAddon("PlayerCodex", "1\tOFFER\tabcdef\t500", "WHISPER", "Mirelle-ArgentDawn")
      b.offers.calls[1][3]()
      local part = ("x"):rep(230)
      for i = 1, 2800 do
        b.fake.receiveAddon("PlayerCodex", "1\tPART\tabcdef\t" .. (1 + i % 500) .. "\t1\t64\t" .. part, "WHISPER",
          "Mirelle-ArgentDawn")
      end
      assert.equals(1, b.hidden.n)
      assert.same({ "Mirelle-ArgentDawn" }, { b.stopped.calls[1][1] })
    end)
  end)

  describe("SH-idle", function()
    it("drops a transfer after 60 s of silence, and says so", function()
      local b = client("Thrall")
      b.fake.friends = { Mirelle = true }
      b.fake.receiveAddon("PlayerCodex", "1\tOFFER\tabcdef\t2", "WHISPER", "Mirelle-ArgentDawn")
      b.offers.calls[1][3]()
      b.fake.advance(30)
      b.fake.receiveAddon("PlayerCodex", "1\tNOTE\tabcdef\t1\t2\tJaina\tnegative\t\t\t\t\tx", "WHISPER", "Mirelle-ArgentDawn")
      b.fake.advance(59)
      assert.equals(0, b.hidden.n)
      b.fake.advance(1)
      assert.equals(1, b.hidden.n)
      assert.equals(1, b.stopped.n)
      assert.equals("Mirelle-ArgentDawn", b.stopped.calls[1][1])
      assert.same({}, b.fake.chat)
      b.fake.receiveAddon("PlayerCodex", "1\tNOTE\tabcdef\t2\t2\tAnduin\tnegative\t\t\t\t\tx", "WHISPER", "Mirelle-ArgentDawn")
      assert.equals(0, b.confirm.n)
    end)
  end)

  describe("SH-errors", function()
    it("contains a failing popup", function()
      local b = client("Thrall")
      b.fake.friends = { Mirelle = true }
      contained.assert_contained(function()
        b.fake.receiveAddon("PlayerCodex", "1\tOFFER\tabcdef\t2", "WHISPER", "Mirelle-ArgentDawn")
      end, { ns = b.ns, env = b.env, fail = { { b.ns.Dialogs, "ShareOffer" } } })
    end)

    it("reads nothing from an unreadable message", function()
      local b = client("Thrall")
      b.fake.friends = { Mirelle = true }
      local secret = require("spec.helpers.secret")
      b.fake.fire("CHAT_MSG_ADDON", secret.new("string"), "1\tOFFER\tabcdef\t2", "WHISPER", "Mirelle-ArgentDawn")
      b.fake.fire("CHAT_MSG_ADDON", "PlayerCodex", secret.new("string"), "WHISPER", "Mirelle-ArgentDawn")
      b.fake.fire("CHAT_MSG_ADDON", "PlayerCodex", "1\tOFFER\tabcdef\t2", "WHISPER", secret.new("string"))
      assert.equals(0, b.offers.n)
      assert.same({}, b.ns.Guard.Errors())
    end)
  end)

  describe("SH-alloc", function()
    -- CHAT_MSG_ADDON comes for every addon's messages: another addon's must cost nothing.
    it("allocates nothing for another addon's messages", function()
      local b = client("Thrall")
      local alloc = require("spec.helpers.alloc")
      b.fake.recordCalls = false
      local function growth(event)
        return alloc.grown(function() b.fake.fire(event, "OtherAddon", "hello", "PARTY", "Mirelle-ArgentDawn") end)
      end
      -- the fake's dispatch to one handler, measured on a frame that does nothing
      local idle = b.env.CreateFrame("Frame")
      idle:RegisterEvent("PLAYERCODEX_TEST")
      idle:SetScript("OnEvent", b.ns.Guard.Safe(function() end))
      local base = growth("PLAYERCODEX_TEST")
      local grown = growth("CHAT_MSG_ADDON")
      assert.is_true(grown - base < alloc.NONE, "grew " .. (grown - base) .. " KB more than a handler doing nothing")
    end)
  end)
end)
