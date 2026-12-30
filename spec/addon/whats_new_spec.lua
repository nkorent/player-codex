-- What's new (TASK-044; PRD-ONB-REQ-028..036, DESIGN.md What's New Card): the card that tells a
-- player who already uses Player Codex what a new version added (UI/WhatsNew.lua), the choice at
-- login between the welcome card, the What's new card and nothing (UI/Tour.lua's auto-show), and
-- what each records (Core/Store.lua newsSeen, introSeen). The whole TOC loads.
-- Groups, one per task spec id: WN-auto, WN-card, WN-tour, WN-lock. WN-core is news_spec,
-- WN-store store_spec, WN-slash slash_spec, WN-widest layout_spec.
local contained = require("spec.helpers.contained")
local secret = require("spec.helpers.secret")
local ui = require("spec.helpers.ui")

-- The 1.0.0 news (enUS) as the design writes them; expected texts are never read from News.
local TITLES_100 = { "Your ratings in the Group Finder", "Your ratings in player lists", "A short tour of Player Codex", "Ratings pause during PvP", "Bring your notes from other addons" }
local TEXTS_100 = {
  "When you look for a group, or players sign up to yours, your rating now shows next to the names of players you have a note on. Hover a name to read your note. To write a note, right-click a group or an applicant and choose Codex Note.",
  "Your ratings now also show in the /who list, in Recent Allies and in your guild's member list. Hover a name in any of them to read your note about that player.",
  "New to Player Codex, or want a refresher? The tour shows you around in a few steps. Start it any time by typing /playercodex tour, or with Show the tour in the Player Codex settings.",
  "In PvP matches, and whenever Blizzard restricts addons, ratings in chat and in player lists pause. They come back as soon as it ends. Your notes are never lost, and Codex Note keeps working the whole time.",
  "Used iWillRemember, Global Ignore List, Blacklist Warden or Personal Player Notes before? You can copy their notes into Player Codex. Go to Options > AddOns > Player Codex and pick the addon under Import from.",
}
-- The 1.1.0 news (TASK-047; the minimap button's clicks as they are from 1.3.3, TASK-056).
local TITLES_110 = { "A clearer, step-by-step tour", "A minimap button" }
local TEXTS_110 = {
  "The tour now walks you through Player Codex one step at a time, with Back and Next buttons. It opens each window for you, so you can see everything without another player around. Start it with Show the tour below, or from the settings.",
  "A Player Codex button now sits on the edge of your minimap. Click it to see all your notes, or right-click it for a menu with the settings and more. You can drag it around the minimap, or hide it in the settings.",
}
-- The 1.1.1 news (TASK-048).
local TITLES_111 = { "Save is now on the right", "Player Codex in the addon menu" }
local TEXTS_111 = {
  "In the note window, Save is now the button on the far right, with Cancel to its left. Cancel closes the window without saving anything.",
  "Player Codex now also appears in the game's addon menu, behind the small button with a number at the top right of your minimap. If an addon of yours gathers minimap buttons into one bar, the Player Codex button now joins that bar too.",
}
-- The 1.1.2 news (TASK-050).
local TITLES_112 = { "No more lost notes" }
local TEXTS_112 = { "If you close a note with changes you haven't saved, Player Codex now asks first. Choose Discard to close without saving, or Keep editing to go back to your note. A click on Cancel by mistake no longer loses what you wrote." }
-- The 1.2.0 news (TASK-051).
local TITLES_120 = { "Rate the players you grouped with" }
local TEXTS_120 = { "When someone leaves your party after you've played together for 5 minutes, or you remove them, Player Codex asks in chat if you want to rate them. Click [Rate] in that message to give them a rating. Nothing pops up on its own, and you can turn this off in the settings." }
-- The 1.2.1 news (TASK-052).
local TITLES_121 = { "Rating made simpler" }
local TEXTS_121 = { "Clicking [Rate] for one player now opens the note window, where you pick a rating and can write a note. When several players left, a window lists all of them: pick a rating for each, then click Save." }
-- The 1.3.0 news (TASK-053).
local TITLES_130 = { "Share your notes with other players", "Imports ask before changing a rating" }
local TEXTS_130 = {
  "Open the list of your notes and click Share… to send the notes it shows to your party or to one player. They get an offer and decide whether to take your notes. If you rate a player worse than they do, they are asked which rating to keep.",
  "When an import would give a player a worse rating than yours, Player Codex now asks you first, one player at a time. You decide whether to keep your rating or take the new one. If the import rates a player the same as you or better, your note stays as it is.",
}
-- The 1.5.2 news (TASK-060): the newest release, the card's own (Latest: no recap) and first in every
-- list. The tests' made-up releases are 1.6.0 and later.
local TITLES_152 = { "No rating request after a layer swap" }
local TEXTS_152 = { "When you remove a player from your party in the open world, for example after a layer swap, Player Codex now asks you to rate them only if they were in your party for 5 minutes. In a dungeon, removing a player still asks at once. Players still in your party are also no longer taken for gone when the game briefly cannot show their names." }
-- The 1.5.1 news (TASK-059).
local TITLES_151 = { "Guild notes about your own characters" }
local TEXTS_151 = { "Player Codex now asks the game which members of your guild are your own characters. A guildmate's note about one of them is no longer kept on your other characters, and one kept before is removed." }
-- The 1.5.0 news (TASK-058).
local TITLES_150 = { "Share notes with your guild automatically", "Guild notes, their history, and Ignore",
  "The command is now /playercodex", "Guild notes in the note window", "Report a bug in one click",
  "[Rate] always opens the rating window" }
local TEXTS_150 = {
  "Turn on Guild sync in the settings, then tick Share with guild on a note. Guildmates who use Player Codex see it beside their own notes, and you see theirs. It keeps itself up to date: nobody has to send anything.",
  "Your list of notes now has tabs: My notes, Guild notes and Received. Click a player in Guild notes to see every change, who wrote it and who brought it to you. If something looks wrong, ignore that change or that guildmate, and undo it later in the settings.",
  "Type /playercodex to open your notes. The old /charactercodex still works.",
  "When your guildmates wrote about a player, the note window now has two tabs: My note and Guild notes. Guild notes shows each of their notes in full, and History… shows every change.",
  "Something not working? Click Report a bug… in the settings or in the minimap button's menu. The report is already selected: copy it with Ctrl+C and post it on Player Codex's CurseForge page.",
  "Clicking [Rate] in chat now always opens the window with the players to rate, also when there is only one. Player Codex also remembers your last 20 parties, so an older [Rate] still works.",
}
-- The 1.4.0 news (TASK-057).
local TITLES_140 = { "Add a note by typing a name" }
local TEXTS_140 = { "Click Add note… in your list of notes and type a character's name. Player Codex checks the name with /who and fills in their class, race, level and guild. If they are not online, you can still save the note." }
-- The 1.3.3 news (TASK-056).
local TITLES_133 = { "One-click notes and a right-click menu" }
local TEXTS_133 = { "Clicking the Player Codex button on your minimap now opens the list of all your notes. Right-click it for a small menu where you can open the settings, start the tour, see what's new or hide the button. Player Codex in the game's addon menu, at the top right of your minimap, works the same way, so you can bring the button back from there." }
-- The 1.3.2 news (TASK-055), with its recap of 1.3.1 and 1.3.0.
local TITLES_132 = { "Clearer update notes" }
local TEXTS_132 = { "This window now explains each change in full: what is new, where to find it and how it helps you. Below you'll find the last two updates again, explained in more detail." }
-- The 1.3.1 news (TASK-054).
local TITLES = { "Check notes before you import them", "No questions about players you already rated", "Rate your whole party at once" }
local TEXTS = {
  "When you import notes from another addon, or someone shares their notes with you, Player Codex now shows you a list first: every player, their rating and the start of their note. Look it over, then click Import to save them, or Cancel if you don't want them. Nothing is saved until you click Import.",
  "When someone leaves your party, Player Codex asks in chat if you want to rate them. It now skips players you already have a note on, so you only get asked about people who are new to you.",
  "When you leave a party, you now get one message in chat instead of one per player. Click [Rate] in it and a window opens with everyone from that party. Pick a rating for each player and click Save. Players you rated before show their current rating, so you can change it.",
}
-- Every listed release's titles, the newest release first.
local ALL = { TITLES_152[1], TITLES_151[1], TITLES_150[1], TITLES_150[2], TITLES_150[3], TITLES_150[4], TITLES_150[5], TITLES_150[6], TITLES_140[1], TITLES_133[1], TITLES_132[1], TITLES[1], TITLES[2], TITLES[3], TITLES_130[1], TITLES_130[2], TITLES_121[1], TITLES_120[1], TITLES_112[1],
  TITLES_111[1], TITLES_111[2], TITLES_110[1], TITLES_110[2] }
for _, t in ipairs(TITLES_100) do ALL[#ALL + 1] = t end
local ALL_TEXTS = { TEXTS_152[1], TEXTS_151[1], TEXTS_150[1], TEXTS_150[2], TEXTS_150[3], TEXTS_150[4], TEXTS_150[5], TEXTS_150[6], TEXTS_140[1], TEXTS_133[1], TEXTS_132[1], TEXTS[1], TEXTS[2], TEXTS[3], TEXTS_130[1], TEXTS_130[2], TEXTS_121[1], TEXTS_120[1], TEXTS_112[1],
  TEXTS_111[1], TEXTS_111[2], TEXTS_110[1], TEXTS_110[2] }
for _, t in ipairs(TEXTS_100) do ALL_TEXTS[#ALL_TEXTS + 1] = t end
-- What the login's card shows to an account that saw no news: every release's, the newest first (1.3.2,
-- TASK-055: the card scrolls; from 1.1.1 to 1.3.1 it held seven items, News.MAX_ITEMS).
local SHOWN, SHOWN_TEXTS = ALL, ALL_TEXTS
-- 1.5.2's, 1.5.1's, 1.5.0's, 1.4.0's and 1.3.3's news, then 1.3.2's and its recap: the login's card after 1.2.1 to 1.3.1.
local RECAP = { TITLES_152[1], TITLES_151[1], TITLES_150[1], TITLES_150[2], TITLES_150[3], TITLES_150[4], TITLES_150[5], TITLES_150[6], TITLES_140[1], TITLES_133[1], TITLES_132[1], TITLES[1], TITLES[2], TITLES[3], TITLES_130[1], TITLES_130[2] }
-- The release of each item in ALL (1.3.2, TASK-055: a label "Version x.y.z" starts each release after
-- the first).
local VERSIONS = {}
for _, r in ipairs({ { "1.5.2", 1 }, { "1.5.1", 1 }, { "1.5.0", 6 }, { "1.4.0", 1 }, { "1.3.3", 1 }, { "1.3.2", 1 }, { "1.3.1", 3 }, { "1.3.0", 2 }, { "1.2.1", 1 }, { "1.2.0", 1 }, { "1.1.2", 1 },
  { "1.1.1", 2 }, { "1.1.0", 2 }, { "1.0.0", 5 } }) do
  for _ = 1, r[2] do VERSIONS[#VERSIONS + 1] = r[1] end
end
-- A release's title, then every listed release's.
local function withAll(first)
  local out = { first }
  for _, t in ipairs(ALL) do out[#out + 1] = t end
  return out
end
local CURRENT = "1.5.2"
local KEY = "thrall doomhammer"
local NOTE = { name = "Thrall Doomhammer", status = "positive", comment = "Healed us.", created = 1, updated = 1,
  source = "codex" }

-- A store of 1.0.1 or later (schema 2): notes (true: one note), introSeen and newsSeen (nil: absent).
local function store(notes, introSeen, newsSeen)
  return { version = 2, client = "forever", notes = notes and { [KEY] = NOTE } or {},
    settings = { introSeen = introSeen, newsSeen = newsSeen } }
end
-- The same from before 1.0.1 (schema 1: 0.2.x, 1.0.0): its introSeen is set back to false once
-- (PRD-ONB-REQ-037), since 1.0.0 recorded the tour as seen when the What's new card closed.
local function store1(notes, introSeen, newsSeen)
  local db = store(notes, introSeen, newsSeen)
  db.version = 1
  return db
end

describe("What's new", function()
  local ns, env, fake, T

  local function boot(opts)
    ns, env, fake = ui.load(opts or {})
    T = env.Enum.AddOnRestrictionType
  end
  -- Loaded without logging in, so a spec can add a release before the login.
  local function bootWith(db, versions)
    boot({ db = db, login = false })
    for _, v in ipairs(versions) do
      ns.News.RELEASES[#ns.News.RELEASES + 1] = { version = v, items = function()
        return { { title = "Title " .. v, text = "Text " .. v } }
      end }
    end
    fake.fire("ADDON_LOADED", "PlayerCodex", false)
    fake.fire("PLAYER_LOGIN")
    fake.flush()
  end
  local function enterWorld()
    fake.fire("PLAYER_ENTERING_WORLD")
    fake.flush()
  end
  local function lock()
    fake.changeRestriction(T.PvPMatch, true)
    fake.flush()
  end
  local function unlock()
    fake.changeRestriction(T.PvPMatch, false)
    fake.flush()
  end
  local function card() return env.PlayerCodexWhatsNew end
  local function welcome() return env.PlayerCodexWelcome end
  local function callout() return env.PlayerCodexCallout end
  local function shown(f) return f ~= nil and f:IsShown() end
  local function introSeen() return ns.Store.Setting("introSeen") end
  local function newsSeen() return ns.Store.Setting("newsSeen") end
  local function rect(w) return { fake.rect(w) } end
  -- The titles and the texts the card shows, top to bottom.
  local function drawn()
    local titles, texts = {}, {}
    for _, item in ipairs(card().Items) do
      if item.Title:IsShown() then titles[#titles + 1] = item.Title:GetText() end
      if item.Text:IsShown() then texts[#texts + 1] = item.Text:GetText() end
    end
    return titles, texts
  end
  -- A login with db, the world entered: what shows.
  local function login(db)
    boot({ db = db })
    enterWorld()
  end
  -- The welcome card's Skip, then the frame after it (the auto-show tries again then).
  local function skip()
    fake.click(welcome().SkipButton)
    fake.flush()
  end
  -- The tour from the welcome card to its end (1.1.0: the practice tour, Done on step 8).
  local function tourToTheEnd()
    fake.click(welcome().StartButton)
    while ns.Tour.Step() < ns.Tour.COUNT do fake.click(callout().NextButton) end
    fake.click(callout().NextButton) -- Done
    fake.flush()
  end

  -----------------------------------------------------------------------------
  describe("WN-auto", function()
    it("WN-auto a new player (no tour seen, no notes): the welcome card, no What's new card; the news counts as seen", function()
      login(store(false, false))
      assert.is_true(shown(welcome()))
      assert.is_false(shown(card()))
      assert.equals(CURRENT, newsSeen())
    end)

    it("WN-auto a new player's news counts as seen up to the newest release listed", function()
      bootWith(store(false, false), { "1.6.0" })
      enterWorld()
      assert.is_true(shown(welcome()))
      assert.equals("1.6.0", newsSeen())
    end)

    it("WN-auto an upgrader from 0.2.x (no tour seen, notes, no newsSeen): the welcome card first, then after its Skip the What's new card with the newest releases' news that fit", function()
      bootWith(store1(true, nil), { "1.6.0" })
      enterWorld()
      assert.is_true(shown(welcome()))
      assert.is_nil(card())
      assert.is_nil(newsSeen())
      skip()
      assert.is_true(shown(card()))
      assert.same(withAll("Title 1.6.0"), (drawn())) -- no cap (1.3.2): every release's
    end)

    it("WN-auto an upgrader's welcome Skip records introSeen, the What's new card's Okay newsSeen; the next login shows nothing", function()
      login(store1(true, false))
      skip()
      assert.is_true(introSeen())
      assert.is_nil(newsSeen())
      fake.click(card().OkayButton)
      assert.is_true(introSeen())
      assert.equals(CURRENT, newsSeen())
      login(env.PlayerCodexDB)
      assert.is_nil(welcome())
      assert.is_nil(card())
    end)

    it("WN-auto the tour seen, no newsSeen: the newest releases' news that fit; Okay records newsSeen and leaves introSeen", function()
      login(store(false, true))
      assert.is_true(shown(card()))
      assert.same(SHOWN, (drawn()))
      fake.click(card().OkayButton)
      assert.equals(CURRENT, newsSeen())
      assert.is_true(introSeen())
      login(env.PlayerCodexDB)
      assert.is_nil(card())
    end)

    it("WN-auto the tour seen, newsSeen older than the current version: only the news after it", function()
      bootWith(store(true, true, "1.0.0"), { "1.6.0", "1.7.0" })
      enterWorld()
      local want = { "Title 1.7.0", "Title 1.6.0" } -- every release after 1.0.0, no cap (1.3.2)
      for i = 1, #ALL - #TITLES_100 do want[#want + 1] = ALL[i] end
      assert.same(want, (drawn()))
      assert.equals("1.7.0", ns.News.Current())
      fake.click(card().OkayButton)
      assert.equals("1.7.0", newsSeen())
    end)

    it("WN-auto a new player whose newsSeen is already set (Okay on the news command): still the welcome card, no What's new card", function()
      login(store(false, false, CURRENT))
      assert.is_true(shown(welcome()))
      assert.is_nil(card())
    end)

    it("WN-auto the news command's Okay before any login card, then a new login: the welcome card still shows", function()
      boot({ db = store(false, false) })
      env.SlashCmdList.PLAYERCODEX("news")
      fake.click(card().OkayButton)
      assert.equals(CURRENT, newsSeen())
      login(env.PlayerCodexDB)
      assert.is_true(shown(welcome()))
      assert.is_nil(card())
    end)

    it("WN-auto an account that never saw the tour but saw 1.0.0's news: the welcome card, then only the newer news; Okay records the new version", function()
      bootWith(store(true, false, CURRENT), { "1.6.0" })
      enterWorld()
      assert.is_true(shown(welcome()))
      assert.is_nil(card())
      skip()
      assert.same({ "Title 1.6.0" }, (drawn()))
      fake.click(card().OkayButton)
      assert.is_true(introSeen())
      assert.equals("1.6.0", newsSeen())
    end)

    it("WN-auto an account with notes that never saw the tour and saw the current news: the welcome card, and no news after it", function()
      login(store(true, false, CURRENT))
      assert.is_true(shown(welcome()))
      skip()
      assert.is_nil(card())
    end)

    it("WN-auto an upgrader who takes the tour to the end gets the What's new card after step 6's Okay", function()
      login(store1(true, false))
      tourToTheEnd()
      assert.is_true(introSeen())
      assert.is_true(shown(card()))
      assert.same(SHOWN, (drawn()))
      fake.click(card().OkayButton)
      assert.equals(CURRENT, newsSeen())
    end)

    it("WN-auto a new player who takes the tour to the end gets no What's new card", function()
      login(store(false, false))
      tourToTheEnd()
      assert.is_true(introSeen())
      assert.is_nil(card())
    end)

    it("WN-auto the What's new card after the tour waits while combat is on and shows when it ends", function()
      login(store1(true, false))
      fake.enterCombat()
      fake.click(welcome().CloseButton)
      fake.flush()
      assert.is_true(introSeen())
      assert.is_false(shown(card()))
      fake.leaveCombat()
      fake.flush()
      assert.is_true(shown(card()))
    end)

    it("WN-auto a 1.0.0 account that closed the What's new card (schema 1, introSeen true, the news seen): the welcome card once after the update, then nothing", function()
      login(store1(true, true, CURRENT))
      assert.equals(4, env.PlayerCodexDB.version) -- through step 2 (1.0.1), step 3 (1.3.0) and step 4 (1.5.0)
      assert.is_true(shown(welcome()))
      skip()
      assert.is_true(introSeen())
      assert.is_nil(card())
      login(env.PlayerCodexDB)
      assert.is_nil(welcome())
      assert.is_nil(card())
    end)

    it("WN-auto a 1.0.0 account that never saw its news (schema 1, introSeen true, no newsSeen): the welcome card, then the news", function()
      login(store1(true, true))
      assert.is_true(shown(welcome()))
      assert.is_nil(card())
      skip()
      assert.is_true(shown(card()))
    end)

    -- PRD-ONB-REQ-001, -017, -029 as amended in 1.0.1: a reload mid-tour shows the welcome card
    -- again, notes or not; the news was recorded when the card first showed to the new player.
    it("WN-auto a reload mid-tour after the tour's note was saved: the welcome card again, no What's new card", function()
      login(store(false, false))
      fake.click(welcome().StartButton)
      for _ = 2, 5 do fake.click(callout().NextButton) end
      assert.equals(5, ns.Tour.Step())
      login(env.PlayerCodexDB)
      assert.is_true(shown(welcome()))
      assert.is_nil(card())
      assert.is_false(introSeen())
      skip()
      assert.is_nil(card())
    end)

    it("WN-auto the tour seen, newsSeen current: nothing, through world entries, combat and restrictions", function()
      login(store(true, true, CURRENT))
      lock()
      unlock()
      fake.enterCombat()
      fake.leaveCombat()
      fake.flush()
      enterWorld()
      assert.is_nil(card())
      assert.is_nil(welcome())
    end)

    it("WN-auto newsSeen newer than the current version (a downgrade): nothing", function()
      login(store(true, true, "9.0.0"))
      assert.is_nil(card())
    end)

    it("WN-auto a malformed newsSeen counts as never seen: the newest releases' news that fit", function()
      login(store(true, true, "soon"))
      assert.same(SHOWN, (drawn()))
    end)

    it("WN-auto no card until the world is entered, then once: later world entries and combat ends show it no more", function()
      boot({ db = store(true, true), login = false })
      local shows = ui.spy(ns.WhatsNew, "Show")
      fake.fire("ADDON_LOADED", "PlayerCodex", false)
      fake.fire("PLAYER_LOGIN")
      fake.flush()
      assert.is_nil(card())
      enterWorld()
      assert.equals(1, shows.n)
      fake.click(card().OkayButton)
      enterWorld()
      fake.enterCombat()
      fake.leaveCombat()
      fake.flush()
      unlock()
      assert.equals(1, shows.n)
      assert.is_false(shown(card()))
    end)

    it("WN-auto a login in combat shows nothing until combat ends, then the card one frame later", function()
      boot({ db = store(true, true) })
      fake.combat(true)
      enterWorld()
      assert.is_nil(card())
      fake.leaveCombat()
      assert.is_nil(card())
      fake.flush()
      assert.is_true(shown(card()))
    end)

    it("WN-auto an unreadable InCombatLockdown counts as combat", function()
      boot({ db = store(true, true), globals = { InCombatLockdown = function() return secret.new("boolean") end } })
      enterWorld()
      assert.is_nil(card())
    end)

    for _, kind in ipairs({ "pvp", "arena" }) do
      it("WN-auto in " .. kind .. " nothing shows though no restriction is on; it stays due for the next world entry", function()
        boot({ db = store(true, true) })
        fake.instanceType = kind
        enterWorld()
        fake.enterCombat()
        fake.leaveCombat()
        fake.flush()
        assert.is_nil(card())
        fake.instanceType = "none"
        enterWorld()
        assert.is_true(shown(card()))
        assert.is_nil(newsSeen())
      end)
    end

    it("WN-auto a locked login shows nothing until the unlock, then the card", function()
      boot({ db = store(true, true), login = false })
      fake.restrictions[T.PvPMatch] = true
      fake.fire("ADDON_LOADED", "PlayerCodex", false)
      fake.fire("PLAYER_LOGIN")
      enterWorld()
      assert.is_nil(card())
      unlock()
      assert.is_true(shown(card()))
      assert.is_nil(newsSeen())
    end)

    it("WN-auto a restriction hides the card and the unlock brings it back, nothing recorded", function()
      login(store(true, true))
      lock()
      assert.is_false(shown(card()))
      unlock()
      assert.is_true(shown(card()))
      assert.same(SHOWN, (drawn()))
      assert.is_nil(newsSeen())
    end)

    it("WN-auto a card hidden by a restriction while combat is on comes back only when combat ends", function()
      login(store(true, true))
      lock()
      fake.enterCombat()
      unlock()
      assert.is_false(shown(card()))
      fake.leaveCombat()
      assert.is_false(shown(card()))
      fake.flush()
      assert.is_true(shown(card()))
      assert.is_nil(newsSeen())
    end)

    it("WN-auto a card hidden by a restriction is not restored inside a battleground; leaving it does", function()
      login(store(true, true))
      lock()
      fake.instanceType = "arena"
      unlock()
      enterWorld()
      assert.is_false(shown(card()))
      fake.instanceType = "none"
      enterWorld()
      assert.is_true(shown(card()))
    end)

    it("WN-auto a dismissed card stays hidden through a restriction cycle and the end of combat", function()
      login(store(true, true))
      fake.click(card().OkayButton)
      lock()
      fake.enterCombat()
      unlock()
      fake.leaveCombat()
      fake.flush()
      assert.is_false(shown(card()))
    end)

    it("WN-auto WhatsNew.Show itself refuses in combat (an unreadable state too): nothing built, nothing shown", function()
      boot({ db = store(true, true, CURRENT) })
      enterWorld()
      fake.combat(true)
      ns.WhatsNew.Show(ns.News.Latest())
      assert.is_nil(card())
      boot({ db = store(true, true, CURRENT), globals = { InCombatLockdown = function() return secret.new("boolean") end } })
      enterWorld()
      ns.WhatsNew.Show(ns.News.Latest())
      assert.is_nil(card())
    end)

    for _, kind in ipairs({ "pvp", "arena" }) do
      it("WN-auto WhatsNew.Show itself refuses in " .. kind .. "; outside it shows", function()
        login(store(true, true))
        fake.click(card().OkayButton)
        fake.instanceType = kind
        ns.WhatsNew.Show(ns.News.Latest())
        assert.is_false(shown(card()))
        fake.instanceType = "none"
        ns.WhatsNew.Show(ns.News.Latest())
        assert.is_true(shown(card()))
      end)
    end

    it("WN-auto a card shown when combat starts keeps showing, its body without the mouse", function()
      login(store(true, true))
      fake.enterCombat()
      assert.is_true(shown(card()))
      assert.is_false(card():IsMouseEnabled())
    end)

    it("WN-auto the card's body takes no mouse in combat, its buttons still work; on again after", function()
      login(store(true, true))
      assert.is_true(card():IsMouseEnabled())
      fake.enterCombat()
      assert.is_false(card():IsMouseEnabled())
      fake.leaveCombat()
      assert.is_true(card():IsMouseEnabled())
      fake.enterCombat()
      fake.click(card().OkayButton)
      assert.is_false(shown(card()))
      assert.equals(CURRENT, newsSeen())
    end)
  end)

  -----------------------------------------------------------------------------
  describe("WN-card", function()
    local function count(list, name)
      local n = 0
      for _, v in ipairs(list) do
        if v == name then n = n + 1 end
      end
      return n
    end

    it("WN-card the welcome card's frame: PortraitFrameTemplate titled Player Codex, 420 wide (1.3.2), centred", function()
      login(store(true, true))
      local c = card()
      assert.equals("PortraitFrameTemplate", c.template)
      assert.equals("Player Codex", c:GetTitleText():GetText())
      assert.equals(420, c:GetWidth())
      assert.same({ "CENTER", env.UIParent, "CENTER", 0, 0 }, { c:GetPoint(1) })
      assert.equals(1, c:GetNumPoints())
    end)

    it("WN-card not movable and keeping no position", function()
      login(store(true, true))
      local c = card()
      assert.is_false(c:IsMovable())
      local dont = false
      for _, call in ipairs(c.calls) do
        if call[1] == "SetDontSavePosition" and call[2] == true then dont = true end
      end
      assert.is_true(dont)
    end)

    it("WN-card listed in UISpecialFrames once, however often it shows", function()
      login(store(true, true))
      assert.equals(1, count(env.UISpecialFrames, "PlayerCodexWhatsNew"))
      env.SlashCmdList.PLAYERCODEX("news")
      env.SlashCmdList.PLAYERCODEX("news")
      assert.equals(1, count(env.UISpecialFrames, "PlayerCodexWhatsNew"))
    end)

    it("WN-card the heading and the version beside the portrait, then each item's gold title over its white line, in order, in a scrolling column", function()
      login(store(true, true))
      local c = card()
      assert.equals("What's new in Player Codex", c.Heading:GetText())
      assert.equals("GameFontNormalLarge", c.Heading:GetFontObject())
      assert.equals(338, c.Heading:GetWidth()) -- 420 less the portrait's 62 and the 20 edge
      assert.equals("Version 1.5.2", c.Version:GetText())
      assert.equals("GameFontDisableSmall", c.Version:GetFontObject())
      local titles, texts = drawn()
      assert.same(SHOWN, titles) -- no newsSeen: every release's news, the newest first
      assert.same(SHOWN_TEXTS, texts)
      local cr = rect(c)
      assert.near(cr[1] + 62, rect(c.Heading)[1], 1e-6)
      assert.near(cr[4] - 32, rect(c.Heading)[4], 1e-6)
      assert.is_true(rect(c.Version)[4] <= rect(c.Heading)[2] + 1e-6)
      -- the news: a ScrollFrameTemplate 20 in, 84 under the top (or 14 under the version), 366 wide
      assert.equals("ScrollFrameTemplate", c.Scroll.template)
      assert.equals(c.Content, c.Scroll:GetScrollChild())
      local sr = rect(c.Scroll)
      assert.near(cr[1] + 20, sr[1], 1e-6)
      assert.near(math.min(cr[4] - 84, rect(c.Version)[2] - 14), sr[4], 1e-6)
      assert.equals(366, c.Scroll:GetWidth())
      assert.equals(366, c.Content:GetWidth())
      local above, labels = rect(c.Content)[4], 0
      assert.near(sr[4], above, 1e-6) -- scrolled to the top
      for i, item in ipairs(c.Items) do
        if not item.Title:IsShown() then break end
        assert.equals(c.Content, item.Title.parent)
        assert.equals(c.Content, item.Text.parent)
        assert.equals("GameFontNormal", item.Title:GetFontObject(), i)
        assert.equals("GameFontHighlight", item.Text:GetFontObject(), i)
        assert.is_nil(item.Title.textColor)
        assert.is_nil(item.Text.textColor)
        assert.equals(366, item.Title:GetWidth())
        assert.equals(366, item.Text:GetWidth())
        local t, x = rect(item.Title), rect(item.Text)
        if i > 1 and VERSIONS[i] ~= VERSIONS[i - 1] then -- a new release: its label 14 under the line above
          labels = labels + 1
          local l = c.Labels[labels]
          assert.is_true(l:IsShown())
          assert.equals("Version " .. VERSIONS[i], l:GetText())
          assert.equals("GameFontDisableSmall", l:GetFontObject())
          assert.equals(c.Content, l.parent)
          local lr = rect(l)
          assert.near(above - 14, lr[4], 1e-6)
          assert.near(sr[1], lr[1], 1e-6)
          assert.near(lr[2] - 4, t[4], 1e-6) -- the title 4 under its label
        elseif i > 1 then
          assert.near(above - 10, t[4], 1e-6) -- 10 between items
        else
          assert.near(above, t[4], 1e-6) -- the first at the top
        end
        assert.near(sr[1], t[1], 1e-6)
        assert.near(sr[1], x[1], 1e-6)
        assert.near(t[2] - 2, x[4], 1e-6) -- the line 2 under its title
        above = x[2]
      end
      assert.equals(13, labels) -- fourteen releases: a label for each after the first
      assert.near(rect(c.Content)[4] - above, c.Content:GetHeight(), 1e-6) -- the column ends at the last line
      -- the buttons 14 under the scroll's bottom, as the welcome card's closing line
      assert.near(sr[2] - 14, rect(c.OkayButton)[4], 1e-6)
    end)

    it("WN-card an overlong heading wraps under the portrait ring: the version and the items move down with it", function()
      boot({ db = store(true, true), locale = "deDE" })
      ns.Locale.register("deDE", { ["What's new in Player Codex"] = ("Neuigkeiten in Player Codex "):rep(4) })
      enterWorld()
      local c = card()
      local heading, version = rect(c.Heading), rect(c.Version)
      assert.is_true(c.Heading:GetStringHeight() > 30, "the heading wraps")
      assert.near(heading[2] - 4, version[4], 1e-6)
      assert.near(version[2] - 14, rect(c.Scroll)[4], 1e-6)
      assert.near(version[2] - 14, rect(c.Items[1].Title)[4], 1e-6)
      assert.is_true(rect(c.Items[1].Title)[4] < rect(c)[4] - 84)
    end)

    it("WN-card Okay then Show the tour at the bottom right, 8 apart, 12 in; each at least 84 and fitted", function()
      login(store(true, true))
      local c = card()
      local cr, okay, tour = rect(c), rect(c.OkayButton), rect(c.TourButton)
      assert.equals("Okay", c.OkayButton:GetText())
      assert.equals("Show the tour", c.TourButton:GetText())
      assert.near(cr[3] - 12, tour[3], 1e-6)
      assert.near(cr[2] + 12, tour[2], 1e-6)
      assert.near(tour[1] - 8, okay[3], 1e-6)
      assert.near(tour[2], okay[2], 1e-6)
      for _, b in ipairs({ c.OkayButton, c.TourButton }) do
        assert.equals("UIPanelButtonTemplate", b.template)
        assert.near(math.max(84, b:GetTextWidth() + 40), b:GetWidth(), 1e-9)
      end
    end)

    it("WN-card the card grows with its news: one item less, a shorter card, the spare lines hidden", function()
      bootWith(store(true, true, CURRENT), { "1.6.0" })
      enterWorld()
      local one = card():GetHeight()
      assert.same({ "Title 1.6.0" }, (drawn()))
      env.SlashCmdList.PLAYERCODEX("news")
      assert.same({ "Title 1.6.0" }, (drawn()))
      fake.click(card().OkayButton)
      ns.WhatsNew.Show(ns.News.Since(nil))
      assert.same(withAll("Title 1.6.0"), (drawn()))
      assert.is_true(card():GetHeight() > one)
      ns.WhatsNew.Show(ns.News.Latest())
      assert.same({ "Title 1.6.0" }, (drawn()))
      assert.near(one, card():GetHeight(), 1e-6)
    end)

    it("WN-card the close button records newsSeen, also in combat (our own handler, not HideUIPanel)", function()
      login(store(true, true))
      fake.combat(true)
      fake.click(card().CloseButton)
      assert.is_false(shown(card()))
      assert.equals(CURRENT, newsSeen())
      assert.equals(0, fake.blocked)
    end)

    it("WN-card Escape hides the card and records newsSeen", function()
      login(store(true, true))
      assert.equals("window", fake.escape())
      assert.is_false(shown(card()))
      assert.equals(CURRENT, newsSeen())
      assert.is_nil(ns.Tour.Step())
    end)

    it("WN-card the card's OnHide while it is still shown (the UI hidden around it, Alt+Z) records nothing", function()
      login(store(true, true))
      card():GetScript("OnHide")(card())
      assert.is_true(shown(card()))
      assert.is_nil(newsSeen())
    end)

    it("WN-card a card shown by the command records only newsSeen, even when the tour was never seen", function()
      boot({ db = store(false, false) })
      env.SlashCmdList.PLAYERCODEX("news")
      fake.click(card().OkayButton)
      assert.equals(CURRENT, newsSeen())
      assert.is_false(introSeen())
    end)

    it("WN-card showing the card closes the welcome card, recording nothing", function()
      login(store(false, false))
      assert.is_true(shown(welcome()))
      env.SlashCmdList.PLAYERCODEX("news")
      assert.is_false(shown(welcome()))
      assert.is_true(shown(card()))
      assert.is_false(introSeen())
      lock()
      unlock()
      assert.is_false(shown(welcome()))
    end)

    it("WN-card newsSeen is written only by Okay, Show the tour, the close button, Escape and the end of the tour", function()
      login(store(true, true))
      local writes = {}
      local real = ns.Store.SetSetting
      ns.Store.SetSetting = function(name, v)
        if name == "newsSeen" then writes[#writes + 1] = v end
        return real(name, v)
      end
      lock()
      unlock()
      fake.enterCombat()
      fake.leaveCombat()
      fake.flush()
      ns.WhatsNew.Hide()
      ns.WhatsNew.Show(ns.News.Latest())
      assert.same({}, writes)
      fake.click(card().OkayButton)
      assert.same({ CURRENT }, writes)
    end)
  end)

  -----------------------------------------------------------------------------
  -- WN-scroll (TASK-055, 1.3.2; the owner, 2026-12-13: "a kartica, opcija 2"): the card grows with
  -- its news up to 600, then the news scrolls; each release after the first starts with its version.
  describe("WN-scroll", function()
    local function shownLabels()
      local out = {}
      for _, l in ipairs(card().Labels) do
        if l:IsShown() then out[#out + 1] = l:GetText() end
      end
      return out
    end

    it("WN-scroll every release's news: the card 600 high, the bar shown, the top of the news in view", function()
      login(store(false, true))
      local c = card()
      assert.near(600, c:GetHeight(), 1e-6)
      assert.is_true(c.Scroll.ScrollBar:IsShown())
      assert.is_true(c.Content:GetHeight() > c.Scroll:GetHeight())
      assert.equals(0, c.Scroll:GetVerticalScroll())
      assert.near(rect(c.Scroll)[4], rect(c.Content)[4], 1e-6)
      assert.near(rect(c.Scroll)[4], rect(c.Items[1].Title)[4], 1e-6)
      -- the bar right of the column, inside the card's 20 edge
      local br, cr = rect(c.Scroll.ScrollBar), rect(c)
      assert.is_true(br[1] >= rect(c.Scroll)[3] - 1e-6)
      assert.is_true(br[3] <= cr[3] - 20 + 1e-6)
      assert.same({ "Version 1.5.1", "Version 1.5.0", "Version 1.4.0", "Version 1.3.3", "Version 1.3.2", "Version 1.3.1", "Version 1.3.0", "Version 1.2.1",
        "Version 1.2.0", "Version 1.1.2", "Version 1.1.1", "Version 1.1.0", "Version 1.0.0" }, shownLabels())
    end)

    it("WN-scroll one release's news: a shorter card, no bar, the column as tall as the news", function()
      bootWith(store(true, true, CURRENT), { "1.6.0" })
      enterWorld()
      local c = card()
      assert.is_true(c:GetHeight() < 600)
      assert.is_false(c.Scroll.ScrollBar:IsShown())
      assert.near(c.Content:GetHeight(), c.Scroll:GetHeight(), 1e-6)
      assert.same({}, shownLabels())
    end)

    it("WN-scroll shown again: back at the top, the spare titles, lines and labels hidden", function()
      login(store(false, true))
      local c = card()
      c.Scroll:SetVerticalScroll(c.Scroll:GetVerticalScrollRange())
      assert.is_true(c.Scroll:GetVerticalScroll() > 0)
      ns.WhatsNew.Show(ns.News.Since(nil)) -- the same long news again: from its top, not where it was left
      assert.equals(0, c.Scroll:GetVerticalScroll())
      assert.is_true(c.Scroll:GetVerticalScrollRange() > 0)
      c.Scroll:SetVerticalScroll(c.Scroll:GetVerticalScrollRange())
      ns.WhatsNew.Show(ns.News.Since("1.3.1"))
      assert.equals(0, c.Scroll:GetVerticalScroll())
      assert.same(RECAP, (drawn()))
      assert.same({ "Version 1.5.1", "Version 1.5.0", "Version 1.4.0", "Version 1.3.3", "Version 1.3.2", "Version 1.3.1", "Version 1.3.0" }, shownLabels())
      c.Scroll:SetVerticalScroll(c.Scroll:GetVerticalScrollRange())
      ns.WhatsNew.Show({ { title = "A", text = "B" } })
      assert.equals(0, c.Scroll:GetVerticalScroll())
      assert.same({ "A" }, (drawn()))
      assert.same({}, shownLabels())
      assert.is_true(c:GetHeight() < 600)
    end)

    it("WN-scroll no label when every item shares one release, or names none", function()
      login(store(true, true))
      ns.WhatsNew.Show({ { title = "A", text = "a" }, { title = "B", text = "b" } })
      assert.same({}, shownLabels())
      ns.WhatsNew.Show({ { title = "A", text = "a", version = "1.6.0" }, { title = "B", text = "b", version = "1.6.0" } })
      assert.same({}, shownLabels())
      ns.WhatsNew.Show({ { title = "A", text = "a", version = "1.6.0" }, { title = "B", text = "b", version = "1.3.9" } })
      assert.same({ "Version 1.3.9" }, shownLabels())
    end)

    it("WN-scroll an empty list: no news, the column 0 high, the card no shorter than its heading and buttons", function()
      login(store(true, true))
      local c = card()
      ns.WhatsNew.Show({})
      assert.same({}, (drawn()))
      assert.equals(0, c.Content:GetHeight())
      assert.equals(0, c.Scroll:GetHeight())
      assert.near(rect(c.Scroll)[2] - 14, rect(c.OkayButton)[4], 1e-6)
    end)

    it("WN-scroll the mouse wheel scrolls the news", function()
      login(store(false, true))
      local c = card()
      assert.is_true(c.Scroll:IsMouseWheelEnabled())
      fake.wheel(c.Scroll, -1)
      assert.is_true(c.Scroll:GetVerticalScroll() > 0)
    end)

    it("WN-scroll combat that ends while a restriction hides the card: the card comes back with the mouse and the wheel", function()
      login(store(false, true))
      local c = card()
      fake.enterCombat()
      assert.is_false(c.Scroll:IsMouseWheelEnabled())
      lock() -- the card hides
      fake.leaveCombat() -- locked: the combat's end reaches no handler
      unlock() -- the card comes back
      assert.is_true(shown(c))
      assert.is_true(c:IsMouseEnabled())
      assert.is_true(c.Scroll:IsMouseWheelEnabled())
      fake.wheel(c.Scroll, -1)
      assert.is_true(c.Scroll:GetVerticalScroll() > 0)
    end)

    it("WN-scroll in combat the wheel scrolls nothing, as the body takes no mouse; on again after", function()
      login(store(false, true))
      local c = card()
      fake.enterCombat()
      assert.is_false(c.Scroll:IsMouseWheelEnabled())
      fake.wheel(c.Scroll, -1)
      assert.equals(0, c.Scroll:GetVerticalScroll())
      fake.leaveCombat()
      assert.is_true(c.Scroll:IsMouseWheelEnabled())
      fake.wheel(c.Scroll, -1)
      assert.is_true(c.Scroll:GetVerticalScroll() > 0)
    end)
  end)

  describe("WN-tour", function()
    it("WN-tour Show the tour records newsSeen, closes the card and starts the tour at step 1", function()
      boot({ db = store(true, false) }) -- the card from the news command, before any login card
      env.SlashCmdList.PLAYERCODEX("news")
      fake.click(card().TourButton)
      assert.is_false(shown(card()))
      assert.equals(CURRENT, newsSeen())
      assert.is_false(introSeen())
      assert.equals(1, ns.Tour.Step())
      assert.is_true(shown(callout()))
      lock()
      unlock()
      assert.is_false(shown(card()))
    end)

    it("WN-tour Show the tour in combat: the step waits for combat to end", function()
      login(store(true, true))
      fake.enterCombat()
      fake.click(card().TourButton)
      assert.is_false(shown(card()))
      assert.equals(1, ns.Tour.Step())
      assert.is_false(shown(callout()))
      fake.leaveCombat()
      fake.flush()
      assert.is_true(shown(callout()))
    end)

    it("WN-tour starting the tour another way while the card is shown hides it and records nothing", function()
      login(store(true, true))
      env.SlashCmdList.PLAYERCODEX("tour")
      assert.is_false(shown(card()))
      assert.is_nil(newsSeen())
      lock()
      unlock()
      assert.is_false(shown(card()))
    end)

    it("WN-tour a new player who skips the welcome card: no news after it, nor at the next login", function()
      login(store(false, false))
      skip()
      assert.is_true(introSeen())
      assert.equals(CURRENT, newsSeen())
      assert.is_nil(card())
      login(env.PlayerCodexDB)
      assert.is_nil(card())
    end)

    it("WN-tour a new player who finishes the tour gets no news card: newsSeen was recorded when the welcome card showed", function()
      login(store(false, false))
      assert.equals(CURRENT, newsSeen())
      tourToTheEnd()
      assert.is_nil(card())
      assert.is_true(introSeen())
      assert.equals(CURRENT, newsSeen())
      login(env.PlayerCodexDB)
      assert.is_nil(card())
      assert.is_nil(welcome())
    end)

    -- An upgrader on step 1: its news waits for the end of the tour.
    local function onStepOne()
      login(store1(true, false))
      fake.click(welcome().StartButton)
    end

    it("WN-tour a card's close button records introSeen, not newsSeen; the What's new card follows", function()
      onStepOne()
      fake.click(callout().CloseButton)
      assert.is_true(introSeen())
      assert.is_nil(newsSeen())
      fake.flush()
      assert.is_true(shown(card()))
    end)

    it("WN-tour a callout's close button records introSeen, not newsSeen; the What's new card follows", function()
      onStepOne()
      fake.click(callout().CloseButton)
      assert.is_true(introSeen())
      assert.is_nil(newsSeen())
      fake.flush()
      assert.is_true(shown(card()))
    end)

    it("WN-tour Tour.Stop() without true records neither and shows no card after it", function()
      onStepOne()
      ns.Tour.Stop()
      assert.is_false(introSeen())
      assert.is_nil(newsSeen())
      fake.flush()
      assert.is_nil(card())
    end)

    it("WN-tour step 5 names the Group Finder, the player lists and the PvP pause (1.1.0)", function()
      boot()
      enterWorld()
      fake.click(welcome().StartButton)
      for _ = 2, 5 do fake.click(callout().NextButton) end
      local text = callout().Text:GetText()
      assert.truthy(text:find("Group Finder", 1, true))
      assert.truthy(text:find("player lists", 1, true))
      assert.truthy(text:find("PvP", 1, true))
    end)
  end)

  -- Every record writes the version the list ends with, not a fixed one: with 1.1.0 listed,
  -- each route records 1.1.0.
  describe("WN-tour each record is the current version", function()
    local function newer(db)
      bootWith(db, { "1.6.0" })
      enterWorld()
    end
    it("WN-tour the welcome card's Skip records the current version", function()
      newer(store(false, false))
      fake.click(welcome().SkipButton)
      assert.equals("1.6.0", newsSeen())
    end)
    it("WN-tour the card's close button records the current version", function()
      newer(store(false, false))
      fake.click(welcome().StartButton)
      fake.click(callout().CloseButton)
      assert.equals("1.6.0", newsSeen())
    end)
    it("WN-tour Show the tour records the current version", function()
      newer(store(true, true))
      fake.click(card().TourButton)
      assert.equals("1.6.0", newsSeen())
    end)
  end)

  -----------------------------------------------------------------------------
  describe("WN-lock", function()
    it("WN-lock Show, Restore and the card's buttons do nothing while locked", function()
      login(store(true, true))
      lock()
      ns.WhatsNew.Show(ns.News.Latest())
      ns.WhatsNew.Restore()
      assert.is_false(shown(card()))
      fake.restrictions[T.PvPMatch] = false -- a provisional unlock the card has not heard yet
      card():Show()
      fake.restrictions[T.PvPMatch] = true
      fake.click(card().TourButton)
      fake.click(card().OkayButton)
      fake.click(card().CloseButton)
      assert.is_nil(ns.Tour.Step())
      assert.is_nil(newsSeen())
      assert.is_true(shown(card()))
    end)

    it("WN-lock a Show before the card was ever built does nothing while locked, and builds nothing", function()
      boot({ db = store(true, true, CURRENT) })
      lock()
      ns.WhatsNew.Show(ns.News.Latest())
      ns.WhatsNew.Restore()
      ns.WhatsNew.SetMouse(true)
      assert.is_nil(card())
      unlock()
      fake.enterCombat()
      fake.leaveCombat()
      fake.flush()
      assert.is_nil(card())
    end)

    -- SAFE-009 proof: with Guard.IsChatLocked() true, every entry point of the card and the
    -- auto-show, called with typed secret sentinels, reads no game value; the positive control
    -- shows the same spies see the reads when unlocked.
    describe("the locked short-circuit proof", function()
      local subscribers, spies

      local function prepare()
        boot({ db = store(true, true), login = false })
        local onChange = ui.spy(ns.Guard, "OnChange")
        fake.fire("ADDON_LOADED", "PlayerCodex", false)
        fake.fire("PLAYER_LOGIN")
        enterWorld()
        assert.is_true(shown(card()))
        subscribers = {}
        for _, call in ipairs(onChange.calls) do subscribers[#subscribers + 1] = call[1] end
      end

      local function spyAll()
        spies = {}
        local function add(tbl, name) spies[#spies + 1] = { name, ui.spy(tbl, name) } end
        add(ns.Guard, "CanRead")
        for _, mod in ipairs({ ns.Store, ns.News }) do
          for name, v in pairs(mod) do
            if type(v) == "function" then add(mod, name) end
          end
        end
        add(ns.Welcome, "Show")
        add(ns.Welcome, "Hide")
        add(env, "InCombatLockdown")
        add(env, "IsInInstance")
        add(env.C_Timer, "After")
      end

      local function counts()
        local out = {}
        for _, s in ipairs(spies) do out[s[1]] = (out[s[1]] or 0) + s[2].n end
        return out
      end

      local function events()
        return fake.find(function(w)
          return w.events and w.events.PLAYER_ENTERING_WORLD and w.events.PLAYER_REGEN_ENABLED
        end)
      end

      it("WN-lock locked: every entry point given sentinels reads nothing, the card hidden, nothing recorded", function()
        prepare()
        local show, restore = ns.WhatsNew.Show, ns.WhatsNew.Restore -- called below, not spied
        lock()
        assert.is_false(shown(card()))
        spyAll()
        local before = { fake.secretCalls.issecretvalue, fake.secretCalls.canaccessvalue }
        local s, b, n = secret.new("string"), secret.new("boolean"), secret.new("number")
        for _, cb in ipairs(subscribers) do cb(b, s) end
        local f = events()
        assert.is_truthy(f)
        for _, event in ipairs({ s, "PLAYER_ENTERING_WORLD", "PLAYER_REGEN_ENABLED" }) do
          f:GetScript("OnEvent")(f, event, n)
        end
        for _, button in ipairs({ card().OkayButton, card().TourButton, card().CloseButton }) do
          button:GetScript("OnClick")(button, s, b)
        end
        card():GetScript("OnHide")(card(), s)
        show({ { title = s, text = s } }, b)
        restore()
        local zero = {}
        for name in pairs(counts()) do zero[name] = 0 end
        assert.same(zero, counts())
        assert.same(before, { fake.secretCalls.issecretvalue, fake.secretCalls.canaccessvalue })
        -- the command vets the typed text (the note flow runs while locked: SAFE-009), then
        -- news reads nothing more and prints the reason
        env.SlashCmdList.PLAYERCODEX("news")
        zero.CanRead = 1
        assert.same(zero, counts())
        assert.matches("Paused while Blizzard restricts addons. Back when it ends.", fake.out[#fake.out], 1, true)
        assert.is_false(shown(card()))
        assert.is_nil(ns.Tour.Step())
        assert.same({}, env.errors)
        assert.same({}, ns.Guard.Errors())
      end)

      it("WN-lock positive control: unlocked, the same spies see the combat state, the instance, the store and the news", function()
        prepare()
        fake.click(card().OkayButton)
        spyAll()
        for _, cb in ipairs(subscribers) do cb(false, {}) end
        env.SlashCmdList.PLAYERCODEX("news")
        fake.click(card().TourButton)
        local c = counts()
        assert.is_true(c.InCombatLockdown > 0)
        assert.is_true(c.SetSetting > 0)
        assert.is_true(c.Current > 0)
        assert.is_true(c.Latest > 0)
        assert.is_true(c.Hide > 0)
        assert.equals(1, ns.Tour.Step())
      end)

      it("WN-lock positive control: the auto-show, unlocked, reads the instance, the store and the news", function()
        boot({ db = store(true, true), login = false })
        spyAll()
        fake.fire("ADDON_LOADED", "PlayerCodex", false)
        fake.fire("PLAYER_LOGIN")
        enterWorld()
        local c = counts()
        assert.is_true(c.IsInInstance > 0)
        assert.is_true(c.Setting > 0)
        assert.is_true(c.Since > 0)
        assert.is_true(shown(card()))
      end)
    end)

    it("WN-lock a throwing News stays contained: no card, no Lua error reaches the game", function()
      boot({ db = store(true, true) })
      fake.fire("PLAYER_ENTERING_WORLD")
      contained.assert_contained(function() fake.flush() end, { ns = ns, env = env, fail = { { ns.News, "Since" } } })
      assert.is_nil(card())
    end)
  end)
end)
