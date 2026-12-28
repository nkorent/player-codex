-- ChatHover (TASK-011; CHAT-004..007, CHAT-012, SAFE-009, DR-005, DR-006): hovering a
-- noted player's name in chat shows the note tooltip from DESIGN.md. The hover is driven
-- the way the client drives it: fake.hyperlinkEnter / hyperlinkLeave trigger the
-- EventRegistry events exactly as ChatFrameMixin does (ChatFrame.lua:27-33).
local addon = require("spec.helpers.addon")
local contained = require("spec.helpers.contained")
local rules = require("spec.helpers.static_rules")
local secret = require("spec.helpers.secret")
local style = require("spec.helpers.marker_style")
local ui = require("spec.helpers.ui")

local DAY, NOW = 86400, 1795953600
local ENTER, LEAVE = "ChatFrame.OnHyperlinkEnter", "ChatFrame.OnHyperlinkLeave"
local ELLIPSIS = "\226\128\166"
local MEDIA = "Interface\\AddOns\\PlayerCodex\\Media\\"
local COMMENT = "Went AFK in the flag room for the whole Warsong game, then left at 0-2. Don't queue with him again."
local TITLE = "|T" .. MEDIA .. "Status-Negative:13|t Vexmora Ashgrave"
local SOURCE = "|T" .. MEDIA .. "Logo:12|t Player Codex"

-- DESIGN.md hexes: an oracle independent of Icons and Format.
local function hex(h)
  return tonumber(h:sub(1, 2), 16) / 255, tonumber(h:sub(3, 4), 16) / 255, tonumber(h:sub(5, 6), 16) / 255
end
local LIFTED = { positive = "6fe064", neutral = "ffcf4a", negative = "ff6e5c" }
local FILL = { positive = "3cb83a", neutral = "eaab22", negative = "dc3b2c" }
local MUTED, INK = { hex("a39b8f") }, { hex("8f877b") }

local CLIENTS = {
  forever = { key = "vexmora ashgrave", link = "player:Vexmora-Ashgrave:42:SAY", stamp = "forever" },
  retail = { key = "vexmora-argentdawn", link = "player:Vexmora-ArgentDawn:42:SAY", stamp = "retail" },
}

local CORE = ui.filesBefore("Core/Init.lua")
CORE[#CORE + 1] = "Core/Init.lua"

local function pack(...) return { n = select("#", ...), ... } end

-- Same count, and rawequal at every index (never assert.equals on a sentinel).
local function assertSame(args, results)
  assert.equals(args.n, results.n)
  for i = 1, args.n do
    assert.is_true(rawequal(args[i], results[i]), "result " .. i .. " is not the argument handed in")
  end
end

-- A stored note: Vexmora Ashgrave, negative, Undead Warlock 60 of <Deathless Choir>,
-- created 10 days ago, edited 3 days ago; fields override (false removes one).
local function note(fields)
  local n = {
    name = "Vexmora Ashgrave", status = "negative", class = "WARLOCK", race = "Undead", level = 60,
    guild = "Deathless Choir", comment = COMMENT, created = NOW - 10 * DAY, updated = NOW - 3 * DAY,
    source = "codex",
  }
  for k, v in pairs(fields or {}) do
    if v == false then n[k] = nil else n[k] = v end
  end
  return n
end

describe("ChatHover", function()
  local ns, env, fake, c, chat

  -- Loads the addon on opts.client (forever) with one note, for c.key, and makes an
  -- unnamed chat frame (a named fake frame is a global write).
  local function boot(opts)
    opts = opts or {}
    c = CLIENTS[opts.client or "forever"]
    ns, env, fake = ui.load({
      client = opts.client, files = opts.files, login = opts.login,
      db = { version = 1, client = c.stamp, notes = { [c.key] = note(opts.note) } },
      globals = { time = function() return NOW end },
    })
    chat = fake.newFrame("Frame", nil, env.UIParent)
    return ns, env, fake
  end

  local function hover(link, frame)
    fake.hyperlinkEnter(frame or chat, link or c.link, "|Hx|h[x]|h")
  end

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

  -- Spies on every GameTooltip method; total() is the calls made to them since.
  local function tooltipSpies()
    local spies = {}
    for name in pairs(ui.API.GameTooltip) do spies[#spies + 1] = ui.spy(fake.tooltip, name) end
    return function()
      local n = 0
      for _, s in ipairs(spies) do n = n + s.n end
      return n
    end
  end

  -- Another frame's tooltip, shown, with one line.
  local function theirs()
    local other = fake.newFrame("Frame", nil, env.UIParent)
    env.GameTooltip:SetOwner(other, "ANCHOR_RIGHT")
    env.GameTooltip:AddLine("theirs")
    env.GameTooltip:Show()
    return other
  end

  local function texts()
    local out = {}
    for i, line in ipairs(fake.tooltip.lines) do out[i] = line[1] end
    return out
  end

  local function enterCallback() return fake.callbacks[ENTER][1].fn end
  local function leaveCallback() return fake.callbacks[LEAVE][1].fn end

  describe("a noted player's link", function()
    for _, client in ipairs({ "forever", "retail" }) do
      it("shows the five parts in order, owned by the chat frame and 268 wide on " .. client, function()
        boot({ client = client })
        hover()
        local tip = fake.tooltip
        assert.is_true(tip.shown)
        assert.equals(chat, tip.owner)
        assert.equals("ANCHOR_TOPLEFT", tip.anchor)
        assert.same({ 0, 0 }, tip.offset)
        -- not forced: an unwrapped line wider than 268 may still widen it
        assert.same({ 268, false }, { env.GameTooltip:GetMinimumWidth() })
        local lr, lg, lb = hex(LIFTED.negative)
        local cr, cg, cb = env.RAID_CLASS_COLORS.WARLOCK:GetRGB()
        assert.same({
          { TITLE, cr, cg, cb, wrap = true }, -- TASK-020: a long name wraps at the tooltip's width
          { "Negative", lr, lg, lb, right = "edited 3 days ago", rr = MUTED[1], rg = MUTED[2], rb = MUTED[3] },
          { "Level 60 Undead Warlock \194\183 <Deathless Choir>", MUTED[1], MUTED[2], MUTED[3], wrap = true },
          { " " },
          { COMMENT, 1, 1, 1, wrap = true },
          { SOURCE, INK[1], INK[2], INK[3] },
        }, tip.lines)
      end)
    end

    for _, status in ipairs({ "positive", "neutral", "negative" }) do
      it("shows the " .. status .. " label in its lifted hue, never the fill hue", function()
        boot({ note = { status = status } })
        hover()
        local lines = fake.tooltip.lines
        local icon = ns.Icons.Texture(status, 13)
        assert.equals(icon, lines[1][1]:sub(1, #icon))
        assert.equals(status:sub(1, 1):upper() .. status:sub(2), lines[2][1])
        local got = { lines[2][2], lines[2][3], lines[2][4] }
        assert.same({ hex(LIFTED[status]) }, got)
        assert.same({ ns.Icons.TextColor(status) }, got)
        assert.are_not.same({ hex(FILL[status]) }, got)
      end)
    end

    -- 1.5.0 (TASK-058): the guild's notes, through Rating (a stand-in book: GuildBook has its own spec).
    local function guildOf(entries)
      return {
        Status = function(_, key)
          if key ~= c.key then return nil end
          for _, e in ipairs(entries) do if e.status ~= entries[1].status then return "neutral" end end
          return entries[1].status
        end,
        Entries = function(_, key) return key == c.key and entries or {} end,
      }
    end
    local function plain(text) return (text:gsub("|T[^|]*|t", ""):gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")) end

    it("RT-hover: a player only the guild noted shows their name, the guild's rating, the details and the guild block", function()
      boot()
      ns.Store.Delete(c.key)
      ns.Rating.SetGuild(guildOf({ { authorName = "Mirela", status = "negative", comment = "ninja", edited = NOW - 86400,
        name = "Vexmora Ashgrave", class = "WARRIOR", race = "Orc", level = 60 } }))
      hover()
      local texts = {}
      for i, l in ipairs(fake.tooltip.lines) do texts[i] = plain(l[1]) end
      assert.truthy(texts[1]:find("Vexmora Ashgrave", 1, true))
      assert.equals("Negative", texts[2])
      assert.truthy(texts[3]:find("Orc", 1, true))
      assert.equals(" ", texts[4])
      assert.equals("Your guild", texts[5])
      assert.truthy(texts[6]:find("Mirela: ninja", 1, true))
      assert.truthy(texts[7]:find("Player Codex", 1, true))
      assert.equals(7, #texts)
    end)

    it("RT-hover-own: the player's own note keeps its comment, then the guild block before the source line", function()
      boot()
      ns.Rating.SetGuild(guildOf({ { authorName = "Mirela", status = "negative", comment = "ninja", edited = 1 } }))
      hover()
      local lines = fake.tooltip.lines
      local n = #lines
      assert.truthy(plain(lines[n][1]):find("Player Codex", 1, true))
      assert.truthy(plain(lines[n - 1][1]):find("Mirela: ninja", 1, true))
      assert.equals("Your guild", plain(lines[n - 2][1]))
    end)

    it("reads the name colour from RAID_CLASS_COLORS when shown, white for an unknown class", function()
      boot()
      env.RAID_CLASS_COLORS.WARLOCK.r = 0.25
      hover()
      assert.equals(0.25, fake.tooltip.lines[1][2])
      boot({ note = { class = "TINKER" } })
      hover()
      local l = fake.tooltip.lines[1]
      assert.same({ 1, 1, 1 }, { l[2], l[3], l[4] })
    end)

    it("dates the edit relatively", function()
      for _, case in ipairs({ { NOW, "edited today" }, { NOW - DAY, "edited 1 day ago" },
        { NOW - 10 * DAY, "edited 1 week ago" } }) do
        boot({ note = { updated = case[1] } })
        hover()
        assert.equals(case[2], fake.tooltip.lines[2].right)
      end
    end)

    it("shows no date for a note without an edit time (migrated: 0)", function()
      boot({ note = { updated = 0 } })
      hover()
      assert.equals("", fake.tooltip.lines[2].right)
    end)

    it("leaves the details line out when nothing is known, and the comment line when it is blank", function()
      boot({ note = { class = false, race = false, level = false, guild = false, comment = "   " } })
      hover()
      assert.same({ "|T" .. MEDIA .. "Status-Negative:13|t Vexmora Ashgrave", "Negative", " ", SOURCE }, texts())
    end)

    it("cuts a 20-line comment to 8 lines ending in an ellipsis", function()
      local rows = {}
      for i = 1, 20 do rows[i] = "line " .. i end
      boot({ note = { comment = table.concat(rows, "\n") } })
      hover()
      local line = fake.tooltip.lines[5]
      assert.equals(table.concat(rows, "\n", 1, 8) .. ELLIPSIS, line[1])
      assert.is_true(line.wrap)
    end)

    it("wraps at 40 characters a line: eight lines of 40 fit, eight of 41 are cut", function()
      local a, b = ("a"):rep(19), ("b"):rep(20)
      local fit, over = {}, {}
      for i = 1, 8 do fit[i], over[i] = a .. " " .. b, b .. " " .. b end
      boot({ note = { comment = table.concat(fit, " ") } })
      hover()
      assert.equals(table.concat(fit, " "), fake.tooltip.lines[5][1])
      boot({ note = { comment = table.concat(over, " ") } })
      hover()
      -- At 40 each 20-character word takes its own line: four pairs fill eight lines.
      assert.equals(table.concat(over, " ", 1, 4) .. ELLIPSIS, fake.tooltip.lines[5][1])
    end)

    it("shows the name and comment as typed: pipes doubled after the cut", function()
      boot({ note = { name = "Bad|cffff0000Name", comment = ("|"):rep(400) } })
      hover()
      local title = fake.tooltip.lines[1][1]
      assert.equals("Bad||cffff0000Name", title:sub(-#"Bad||cffff0000Name"))
      -- eight lines of 40, the last one gives up a character for the ellipsis
      assert.equals(("||"):rep(319) .. ELLIPSIS, fake.tooltip.lines[5][1])
    end)
  end)

  -- CH-style (TASK-025; MARK-019, MARK-012/013): line 1's icon only while it shows, line 2 the
  -- escaped rating word in its lifted hue (DESIGN.md through spec/helpers/marker_style.lua).
  describe("CH-style the marker style", function()
    local function lines() return fake.tooltip.lines end

    it("word only: no icon on line 1, Bad in Lifted Red on line 2", function()
      boot()
      style.set(ns, false, true)
      hover()
      assert.equals("Vexmora Ashgrave", lines()[1][1])
      assert.is_nil(lines()[1][1]:find("|T", 1, true))
      assert.equals("Bad", lines()[2][1])
      assert.same(style.BYTES.negative, style.bytes(lines()[2][2], lines()[2][3], lines()[2][4]))
    end)

    it("both: the icon on line 1 and Bad on line 2; icon only: the 0.1 lines", function()
      boot()
      style.set(ns, true, true)
      hover()
      assert.equals(TITLE, lines()[1][1])
      assert.equals("Bad", lines()[2][1])
      ns.ChatHover.Hide()
      style.set(ns, true, false)
      hover()
      assert.equals(TITLE, lines()[1][1])
      assert.equals("Negative", lines()[2][1])
    end)

    it("a word too wide beside the date is cut with … so the line stays within 268", function()
      boot({ note = { updated = NOW - 400 * DAY } }) -- "edited 21 Nov 2025": 18 columns
      style.set(ns, false, true)
      style.custom(ns, { negative = ("\231\149\140"):rep(12) })
      hover()
      assert.equals(("\231\149\140"):rep(8) .. ELLIPSIS, lines()[2][1]) -- 40 - 4 - 18 = 18 columns
      ns.ChatHover.Hide()
      style.custom(ns, { negative = "Ninjalooters" })
      hover()
      assert.equals("Ninjalooters", lines()[2][1]) -- 12 columns fit
    end)

    it("a word is cut before it is escaped: twelve pipes fit as typed and show as 24, never cut mid-pair", function()
      boot({ note = { updated = NOW - 400 * DAY } }) -- the date takes 18 columns: 18 are left
      style.set(ns, false, true)
      style.custom(ns, { negative = ("|"):rep(12) })
      hover()
      assert.equals(("||"):rep(12), lines()[2][1]) -- escaped first, 24 columns would be cut to 17 pipes and a …
    end)

    it("a custom word shows escaped, in its hue, and a later change shows on the next hover", function()
      boot()
      style.set(ns, false, true)
      style.custom(ns, { negative = "|cffNinja" })
      hover()
      assert.equals("||cffNinja", lines()[2][1])
      assert.same(style.BYTES.negative, style.bytes(lines()[2][2], lines()[2][3], lines()[2][4]))
      ns.ChatHover.Hide()
      style.custom(ns, { negative = "Ninja" })
      hover()
      assert.equals("Ninja", lines()[2][1])
    end)
  end)

  describe("no note", function()
    it("shows nothing for an unnoted player, and leaves another tooltip as it is", function()
      boot()
      local other = theirs()
      local total = tooltipSpies()
      hover("player:Ulgra-Thistlefoot:7:SAY")
      assert.equals(0, total())
      assert.equals(other, fake.tooltip.owner)
      assert.same({ { "theirs" } }, fake.tooltip.lines)
    end)

    it("shows nothing once the note is deleted", function()
      boot()
      assert.is_true(ns.Store.Delete(c.key))
      local total = tooltipSpies()
      hover()
      assert.equals(0, total())
    end)

    for _, link in ipairs({ "item:19019:0:0:0", "BNplayer:Vexmora:1:2:BN_WHISPER:Vexmora", "playerCommunity:1:2",
      "playerGM:Vexmora-Ashgrave:1", "channel:1", "Vexmora-Ashgrave" }) do
      it("handles player links only: nothing for " .. link, function()
        boot()
        local get = ui.spy(ns.Store, "Get")
        local total = tooltipSpies()
        hover(link)
        assert.equals(0, get.n)
        assert.equals(0, total())
      end)
    end
  end)

  describe("leave", function()
    it("hides the Player Codex tooltip", function()
      boot()
      hover()
      assert.is_true(fake.tooltip.shown)
      fake.hyperlinkLeave(chat)
      assert.is_false(fake.tooltip.shown)
    end)

    it("leaves alone a tooltip it did not show, and one that another owner took over", function()
      boot()
      theirs()
      local total = tooltipSpies()
      fake.hyperlinkLeave(chat)
      assert.equals(0, total())
      assert.is_true(fake.tooltip.shown)
      hover()
      theirs()
      fake.hyperlinkLeave(chat)
      assert.is_true(fake.tooltip.shown)
      -- that leave forgot the hover too: the chat frame's own next tooltip is not ours
      env.GameTooltip:SetOwner(chat, "ANCHOR_CURSOR")
      env.GameTooltip:AddLine("the chat frame's own")
      env.GameTooltip:Show()
      fake.hyperlinkLeave(chat)
      assert.is_true(fake.tooltip.shown)
    end)

    -- A hover that shows nothing must not make the chat frame the owner of "our"
    -- tooltip: the leave after it would hide whatever the chat frame owns by then.
    local NOTHING_SHOWN = {
      { "an unnoted player", function() hover("player:Ulgra-Thistlefoot:7:SAY") end },
      { "an item link", function() hover("item:19019:0:0:0") end },
      { "a link the addon cannot read", function() hover(secret.new("string")) end },
      { "a hover while chat is locked", function() lock() hover() end },
    }
    for _, case in ipairs(NOTHING_SHOWN) do
      it("leaves another tooltip the chat frame owns after hovering " .. case[1], function()
        boot()
        env.GameTooltip:SetOwner(chat, "ANCHOR_CURSOR")
        env.GameTooltip:AddLine("the chat frame's own")
        env.GameTooltip:Show()
        case[2]()
        fake.hyperlinkLeave(chat)
        assert.is_true(fake.tooltip.shown)
        assert.same({ { "the chat frame's own" } }, fake.tooltip.lines)
      end)
    end

    it("forgets its tooltip once hidden", function()
      boot()
      hover()
      fake.hyperlinkLeave(chat)
      env.GameTooltip:SetOwner(chat, "ANCHOR_CURSOR")
      env.GameTooltip:AddLine("the chat frame's own")
      env.GameTooltip:Show()
      fake.hyperlinkLeave(chat)
      assert.is_true(fake.tooltip.shown)
    end)

    it("still hides a tooltip shown before a restriction began", function()
      boot()
      hover()
      lock()
      fake.hyperlinkLeave(chat)
      assert.is_false(fake.tooltip.shown)
    end)
  end)

  describe("while chat is locked (SAFE-009)", function()
    it("Show returns without touching GameTooltip, and hover resumes once unlocked", function()
      boot()
      lock()
      local total = tooltipSpies()
      local fromLink, get = ui.spy(ns.Names, "FromLink"), ui.spy(ns.Store, "Get")
      hover()
      ns.ChatHover.Show(chat, c.link)
      assert.equals(0, total())
      assert.equals(0, fromLink.n)
      assert.equals(0, get.n)
      unlock()
      hover()
      assert.is_true(fake.tooltip.shown)
      assert.equals(TITLE, fake.tooltip.lines[1][1])
    end)

    it("each entry point reads none of its secret arguments and hands them back", function()
      boot()
      local srcEnter, srcLeave
      assert.is_true(ns.ChatHover.RegisterSource(function(enter, leave) srcEnter, srcLeave = enter, leave end))
      local entries = { enterCallback(), leaveCallback(), srcEnter, srcLeave }
      lock()
      local spies = { ui.spy(ns.Guard, "CanRead"), ui.spy(ns.Guard, "CanReadAll"), ui.spy(ns.Store, "Get") }
      for name, v in pairs(ns.Names) do
        if type(v) == "function" then spies[#spies + 1] = ui.spy(ns.Names, name) end
      end
      local before = fake.secretCalls.canaccessvalue + fake.secretCalls.issecretvalue
      for _, fn in ipairs(entries) do
        local args = pack(secret.new("string"), secret.new("string"), secret.new("string"), secret.new("string"),
          secret.new("boolean"), secret.new("number"), secret.new("number"), secret.new("number"),
          secret.new("number"))
        assertSame(args, pack(fn(unpack(args, 1, args.n))))
      end
      assert.equals(0, select("#", ns.ChatHover.Show(secret.new("string"), secret.new("string"))))
      for _, s in ipairs(spies) do assert.equals(0, s.n) end
      assert.equals(before, fake.secretCalls.canaccessvalue + fake.secretCalls.issecretvalue)
      assert.same({}, env.errors)
    end)
  end)

  describe("containment (DR-005)", function()
    it("shows nothing for a secret link or chat frame, records no error and vets both", function()
      boot()
      local total = tooltipSpies()
      local fromLink = ui.spy(ns.Names, "FromLink")
      local secretLink, secretFrame = secret.new("string"), secret.new("string")
      hover(secretLink)
      fake.hyperlinkEnter(secretFrame, c.link, "x")
      assert.equals(0, total())
      assert.equals(0, fromLink.n)
      assert.is_true(fake.secretCalls.vetted(secretLink))
      assert.is_true(fake.secretCalls.vetted(secretFrame))
      assert.same({}, env.errors)
    end)

    for _, dep in ipairs({ { "Store", "Get" }, { "Names", "FromLink" }, { "Format", "Details" } }) do
      it("contains a failing hover (" .. dep[1] .. "." .. dep[2] .. ") and hands its arguments back", function()
        boot()
        local cb, r = enterCallback(), nil
        local args = pack(ns.ChatHover, chat, c.link, "text")
        contained.assert_contained(function() r = pack(cb(unpack(args, 1, args.n))) end,
          { ns = ns, env = env, fail = { { ns[dep[1]], dep[2] } } })
        assertSame(args, r)
      end)
    end

    it("contains a failing hover through a source's enter handler and hands its arguments back", function()
      boot()
      local enter
      ns.ChatHover.RegisterSource(function(e) enter = e end)
      local r
      local args = pack(chat, c.link, "text")
      contained.assert_contained(function() r = pack(enter(unpack(args, 1, args.n))) end,
        { ns = ns, env = env, fail = { { ns.Store, "Get" } } })
      assertSame(args, r)
    end)

    it("contains a failing leave and hands its arguments back", function()
      boot()
      hover()
      local cb, r = leaveCallback(), nil
      local args = pack(ns.ChatHover, chat)
      contained.assert_contained(function() r = pack(cb(unpack(args, 1, args.n))) end,
        { ns = ns, env = env, fail = { { fake.tooltip, "IsOwned" } } })
      assertSame(args, r)
    end)

    it("lets leave hide a tooltip whose filling failed", function()
      boot()
      local chat2 = fake.newFrame("Frame", nil, env.UIParent)
      hover()
      contained.assert_contained(function() hover(nil, chat2) end,
        { ns = ns, env = env, fail = { { fake.tooltip, "AddDoubleLine" } } })
      local hide = ui.spy(fake.tooltip, "Hide")
      fake.hyperlinkLeave(chat2)
      assert.equals(1, hide.n)
    end)
  end)

  describe("registration", function()
    it("registers one Safe callback per hover event at PLAYER_LOGIN, owned by ChatHover", function()
      boot({ login = false })
      assert.is_nil(fake.callbacks[ENTER])
      assert.is_nil(fake.callbacks[LEAVE])
      fake.fire("ADDON_LOADED", "PlayerCodex", false)
      fake.fire("PLAYER_LOGIN")
      for _, event in ipairs({ ENTER, LEAVE }) do
        assert.equals(1, #fake.callbacks[event])
        assert.equals(ns.ChatHover, fake.callbacks[event][1].owner)
        assert.is_true(ns.Guard.IsWrapped(fake.callbacks[event][1].fn))
      end
      assert.is_nil(fake.callbacks["ChatFrame.OnHyperlinkClick"])
    end)

    it("calls no client API but those two registrations", function()
      local function counts(files)
        boot({ files = files })
        local n = {}
        for _, call in ipairs(fake.apiCalls) do n[call[1]] = (n[call[1]] or 0) + 1 end
        return n
      end
      local with = { unpack(CORE) }
      with[#with + 1] = "Integrations/ChatHover.lua"
      with[#with + 1] = "UI/NoteTooltip.lua"
      local a, b = counts(CORE), counts(with)
      local diff = {}
      for name, k in pairs(b) do
        if k ~= (a[name] or 0) then diff[name] = k - (a[name] or 0) end
      end
      for name, k in pairs(a) do
        if b[name] == nil then diff[name] = -k end
      end
      assert.same({ ["EventRegistry:RegisterCallback"] = 2 }, diff)
    end)

    it("hands a registered source its Safe script handlers, which show and hide the note", function()
      boot()
      local frame = fake.newFrame("Frame", nil, env.UIParent)
      local installs = 0
      assert.is_true(ns.ChatHover.RegisterSource(function(enter, leave)
        installs = installs + 1
        frame:HookScript("OnHyperlinkEnter", enter)
        frame:HookScript("OnHyperlinkLeave", leave)
      end))
      assert.equals(1, installs)
      local args = pack(frame, c.link, "|Hx|h[x]|h")
      assertSame(args, pack(frame.scripts.OnHyperlinkEnter(unpack(args, 1, args.n))))
      assert.equals(frame, fake.tooltip.owner)
      assert.equals(TITLE, fake.tooltip.lines[1][1])
      frame.scripts.OnHyperlinkLeave(frame)
      assert.is_false(fake.tooltip.shown)
    end)

    it("refuses a source that is not a function, and one already registered", function()
      boot()
      local runs = 0
      local function src() runs = runs + 1 end
      assert.is_false(ns.ChatHover.RegisterSource("src"))
      assert.is_false(ns.ChatHover.RegisterSource(nil))
      assert.is_true(ns.ChatHover.RegisterSource(src))
      assert.is_false(ns.ChatHover.RegisterSource(src))
      assert.equals(1, runs)
    end)

    it("runs a source once even when its install registers it again", function()
      boot()
      local runs, inner = 0, nil
      local function src()
        runs = runs + 1
        inner = ns.ChatHover.RegisterSource(src)
      end
      assert.is_true(ns.ChatHover.RegisterSource(src))
      assert.equals(1, runs)
      assert.is_false(inner)
    end)

    it("contains a failing source", function()
      boot()
      local src = { install = function() end }
      local ok
      contained.assert_contained(function()
        ok = ns.ChatHover.RegisterSource(function(...) return src.install(...) end)
      end, { ns = ns, env = env, fail = { { src, "install" } } })
      assert.is_true(ok)
    end)

    it("leaves clicks to Blizzard: no click callback, no link of its own, no SetItemRef", function()
      boot()
      hover()
      assert.is_nil(fake.callbacks["ChatFrame.OnHyperlinkClick"])
      assert.is_nil(fake.tooltip.link)
      -- the whole TOC: Store's SavedVariables, Slash's command names (the second from 1.5.0) and the minimap button (1.1.1),
      -- nothing of ChatHover
      assert.same({ "PlayerCodexDB", "SLASH_PLAYERCODEX1", "SLASH_PLAYERCODEX2", "PlayerCodexMinimapButton" }, addon.writes(env))
      for _, path in ipairs({ "PlayerCodex/Integrations/ChatHover.lua", "PlayerCodex/UI/NoteTooltip.lua" }) do
        local f = assert(io.open(path, "rb"))
        local code = rules.lex(f:read("*a"))
        f:close()
        assert.is_nil(code:find("SetItemRef", 1, true), path)
        assert.is_nil(code:find("|H", 1, true), path)
      end
    end)
  end)
end)
