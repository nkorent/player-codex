-- News (Core/News.lua, TASK-044; DR-003; PRD-ONB-REQ-028..030): the ordered list of releases
-- and their news, the current version, the news after a stored version and the version
-- compare. Pure: loaded with the TOC files up to it, no client, no frame. Expected texts are
-- written out here, never read from News.
local ui = require("spec.helpers.ui")

local FILES = ui.filesBefore("Core/News.lua")
FILES[#FILES + 1] = "Core/News.lua"

-- The 1.0.0 news (enUS), as the design writes them (TASK-044; TASK-043: 0.3.0 never shipped and
-- became 1.0.0, with the importers as a fifth item).
local NEWS_100 = {
  { title = "Your ratings in the Group Finder",
    text = "When you look for a group, or players sign up to yours, your rating now shows next to the names of players you have a note on. Hover a name to read your note. To write a note, right-click a group or an applicant and choose Codex Note." },
  { title = "Your ratings in player lists",
    text = "Your ratings now also show in the /who list, in Recent Allies and in your guild's member list. Hover a name in any of them to read your note about that player." },
  { title = "A short tour of Player Codex",
    text = "New to Player Codex, or want a refresher? The tour shows you around in a few steps. Start it any time by typing /playercodex tour, or with Show the tour in the Player Codex settings." },
  { title = "Ratings pause during PvP", -- the owner, 2026-12-05: notes never seem to vanish while ratings pause
    text = "In PvP matches, and whenever Blizzard restricts addons, ratings in chat and in player lists pause. They come back as soon as it ends. Your notes are never lost, and Codex Note keeps working the whole time." },
  { title = "Bring your notes from other addons",
    text = "Used iWillRemember, Global Ignore List, Blacklist Warden or Personal Player Notes before? You can copy their notes into Player Codex. Go to Options > AddOns > Player Codex and pick the addon under Import from." },
}

-- The 1.1.0 news (TASK-047): the practice tour and the minimap button (its clicks as they are from
-- 1.3.3, TASK-056: a click the list, a right-click the menu).
local NEWS_110 = {
  { title = "A clearer, step-by-step tour",
    text = "The tour now walks you through Player Codex one step at a time, with Back and Next buttons. It opens each window for you, so you can see everything without another player around. Start it with Show the tour below, or from the settings." },
  { title = "A minimap button",
    text = "A Player Codex button now sits on the edge of your minimap. Click it to see all your notes, or right-click it for a menu with the settings and more. You can drag it around the minimap, or hide it in the settings." },
}
-- The 1.1.1 news (TASK-048): the note window's buttons swapped, the Addon Compartment and button
-- collectors; from 1.1.1 every release has news (the owner, 2026-12-06).
local NEWS_111 = {
  { title = "Save is now on the right",
    text = "In the note window, Save is now the button on the far right, with Cancel to its left. Cancel closes the window without saving anything." },
  { title = "Player Codex in the addon menu",
    text = "Player Codex now also appears in the game's addon menu, behind the small button with a number at the top right of your minimap. If an addon of yours gathers minimap buttons into one bar, the Player Codex button now joins that bar too." },
}
-- The 1.1.2 news (TASK-050): closing a note with unsaved changes asks first.
local NEWS_112 = {
  { title = "No more lost notes",
    text = "If you close a note with changes you haven't saved, Player Codex now asks first. Choose Discard to close without saving, or Keep editing to go back to your note. A click on Cancel by mistake no longer loses what you wrote." },
}
-- The 1.2.0 news (TASK-051): the rate line when someone leaves your party.
local NEWS_120 = {
  { title = "Rate the players you grouped with",
    text = "When someone leaves your party after you've played together for 5 minutes, or you remove them, Player Codex asks in chat if you want to rate them. Click [Rate] in that message to give them a rating. Nothing pops up on its own, and you can turn this off in the settings." },
}
-- The 1.2.1 news (TASK-052): one player's [Rate] opens the note window; the card saves on Save.
local NEWS_121 = {
  { title = "Rating made simpler",
    text = "Clicking [Rate] for one player now opens the note window, where you pick a rating and can write a note. When several players left, a window lists all of them: pick a rating for each, then click Save." },
}
-- The 1.3.0 news (TASK-053): share notes; imports ask before rating a player worse.
local NEWS_130 = {
  { title = "Share your notes with other players",
    text = "Open the list of your notes and click Share… to send the notes it shows to your party or to one player. They get an offer and decide whether to take your notes. If you rate a player worse than they do, they are asked which rating to keep." },
  { title = "Imports ask before changing a rating",
    text = "When an import would give a player a worse rating than yours, Player Codex now asks you first, one player at a time. You decide whether to keep your rating or take the new one. If the import rates a player the same as you or better, your note stays as it is." },
}
-- The 1.3.1 news (TASK-054): the import preview lists the notes; no rate line for a rated player.
local NEWS_131 = {
  { title = "Check notes before you import them",
    text = "When you import notes from another addon, or someone shares their notes with you, Player Codex now shows you a list first: every player, their rating and the start of their note. Look it over, then click Import to save them, or Cancel if you don't want them. Nothing is saved until you click Import." },
  { title = "No questions about players you already rated",
    text = "When someone leaves your party, Player Codex asks in chat if you want to rate them. It now skips players you already have a note on, so you only get asked about people who are new to you." },  { title = "Rate your whole party at once",
    text = "When you leave a party, you now get one message in chat instead of one per player. Click [Rate] in it and a window opens with everyone from that party. Pick a rating for each player and click Save. Players you rated before show their current rating, so you can change it." },
}
-- The 1.3.2 news (TASK-055): the clearer notes, with a recap of 1.3.1 and 1.3.0 (recap = "1.2.1").
local NEWS_132 = {
  { title = "Clearer update notes",
    text = "This window now explains each change in full: what is new, where to find it and how it helps you. Below you'll find the last two updates again, explained in more detail." },
}
-- The 1.3.3 news (TASK-056): a click on the minimap button the list, a right-click its menu; no recap.
local NEWS_133 = {
  { title = "One-click notes and a right-click menu",
    text = "Clicking the Player Codex button on your minimap now opens the list of all your notes. Right-click it for a small menu where you can open the settings, start the tour, see what's new or hide the button. Player Codex in the game's addon menu, at the top right of your minimap, works the same way, so you can bring the button back from there." },
}
-- The 1.4.0 news (TASK-057): a note by typing a name; no recap.
local NEWS_140 = {
  { title = "Add a note by typing a name",
    text = "Click Add note… in your list of notes and type a character's name. Player Codex checks the name with /who and fills in their class, race, level and guild. If they are not online, you can still save the note." },
}
-- The 1.5.2 news (TASK-060): a kick in the open world counts after 5 minutes; no recap.
local NEWS_152 = {
  { title = "No rating request after a layer swap",
    text = "When you remove a player from your party in the open world, for example after a layer swap, Player Codex now asks you to rate them only if they were in your party for 5 minutes. In a dungeon, removing a player still asks at once. Players still in your party are also no longer taken for gone when the game briefly cannot show their names." },
}
-- The 1.5.1 news (TASK-059): guild notes about the player's own characters; no recap.
local NEWS_151 = {
  { title = "Guild notes about your own characters",
    text = "Player Codex now asks the game which members of your guild are your own characters. A guildmate's note about one of them is no longer kept on your other characters, and one kept before is removed." },
}
-- The 1.5.0 news (TASK-058): guild sync, the tabs and history, the command's new name; no recap. The tests'
-- made-up releases are 1.6.0 and later.
local NEWS_150 = {
  { title = "Share notes with your guild automatically",
    text = "Turn on Guild sync in the settings, then tick Share with guild on a note. Guildmates who use Player Codex see it beside their own notes, and you see theirs. It keeps itself up to date: nobody has to send anything." },
  { title = "Guild notes, their history, and Ignore",
    text = "Your list of notes now has tabs: My notes, Guild notes and Received. Click a player in Guild notes to see every change, who wrote it and who brought it to you. If something looks wrong, ignore that change or that guildmate, and undo it later in the settings." },
  { title = "The command is now /playercodex",
    text = "Type /playercodex to open your notes. The old /charactercodex still works." },
  -- the owner, 2026-12-28: guild notes in the note window, Report a bug, [Rate] for one player
  { title = "Guild notes in the note window",
    text = "When your guildmates wrote about a player, the note window now has two tabs: My note and Guild notes. Guild notes shows each of their notes in full, and History… shows every change." },
  { title = "Report a bug in one click",
    text = "Something not working? Click Report a bug… in the settings or in the minimap button's menu. The report is already selected: copy it with Ctrl+C and post it on Player Codex's CurseForge page." },
  { title = "[Rate] always opens the rating window",
    text = "Clicking [Rate] in chat now always opens the window with the players to rate, also when there is only one. Player Codex also remembers your last 20 parties, so an older [Rate] still works." },
}
-- 1.3.2 (TASK-055): each item Since returns carries its release's version. A list's items tagged
-- with v (new tables), and the lists of several releases, in the order given.
local function tag(list, v)
  local out = {}
  for i, item in ipairs(list) do out[i] = { title = item.title, text = item.text, version = v } end
  return out
end
local T152, T151 = tag(NEWS_152, "1.5.2"), tag(NEWS_151, "1.5.1")
local T150, T140, T133 = tag(NEWS_150, "1.5.0"), tag(NEWS_140, "1.4.0"), tag(NEWS_133, "1.3.3")
local T132, T131, T130 = tag(NEWS_132, "1.3.2"), tag(NEWS_131, "1.3.1"), tag(NEWS_130, "1.3.0")
local T121, T120, T112 = tag(NEWS_121, "1.2.1"), tag(NEWS_120, "1.2.0"), tag(NEWS_112, "1.1.2")
local T111, T110, T100 = tag(NEWS_111, "1.1.1"), tag(NEWS_110, "1.1.0"), tag(NEWS_100, "1.0.0")
local function cat(...)
  local out = {}
  for _, list in ipairs({ ... }) do
    for _, item in ipairs(list) do out[#out + 1] = item end
  end
  return out
end
-- Every listed release's news, the newest release first.
local ALL = cat(T152, T151, T150, T140, T133, T132, T131, T130, T121, T120, T112, T111, T110, T100)
-- 1.3.2 and its recap: 1.3.1's three and 1.3.0's two, after 1.5.2's one, 1.5.1's one, 1.5.0's six, 1.4.0's one and 1.3.3's one.
local RECAP = cat(T152, T151, T150, T140, T133, T132, T131, T130)
describe("News", function()
  local ns, News

  local function boot(opts)
    opts = opts or {}
    opts.files = FILES
    ns = ui.load(opts)
    News = ns.News
  end
  before_each(function() boot() end)

  -- A release added for the test: version v, one item titled v.
  local function release(v)
    return { version = v, items = function() return { { title = v, text = "text " .. v } } end }
  end
  local function titles(items)
    local out = {}
    for i, item in ipairs(items) do out[i] = item.title end
    return out
  end

  describe("WN-core the release list", function()
    it("WN-core holds 1.5.2 as the current version, its one item and no recap, after 1.5.1's one, 1.5.0's six, 1.4.0's one, 1.3.3's one, 1.3.2's one with a recap from 1.2.1, 1.3.1's three, 1.3.0's two, 1.2.1's one, 1.2.0's one, 1.1.2's one, 1.1.1's two, 1.1.0's two and 1.0.0's five", function()
      assert.equals("1.5.2", News.Current())
      assert.equals(14, #News.RELEASES)
      assert.equals("1.5.2", News.RELEASES[14].version)
      assert.is_nil(News.RELEASES[14].recap)
      assert.equals("1.5.1", News.RELEASES[13].version)
      assert.is_nil(News.RELEASES[13].recap)
      assert.equals("1.5.0", News.RELEASES[12].version)
      assert.is_nil(News.RELEASES[12].recap)
      assert.equals("1.4.0", News.RELEASES[11].version)
      assert.is_nil(News.RELEASES[11].recap)
      assert.equals("1.3.3", News.RELEASES[10].version)
      assert.is_nil(News.RELEASES[10].recap)
      assert.equals("1.3.2", News.RELEASES[9].version)
      assert.equals("1.2.1", News.RELEASES[9].recap)
      for i = 1, 8 do assert.is_nil(News.RELEASES[i].recap, News.RELEASES[i].version) end
      assert.equals("1.3.1", News.RELEASES[8].version)
      assert.equals("1.3.0", News.RELEASES[7].version)
      assert.equals("1.2.1", News.RELEASES[6].version)
      assert.equals("1.2.0", News.RELEASES[5].version)
      assert.equals("1.0.0", News.RELEASES[1].version)
      assert.equals("1.1.0", News.RELEASES[2].version)
      assert.equals("1.1.1", News.RELEASES[3].version)
      assert.equals("1.1.2", News.RELEASES[4].version)
      assert.same(T152, News.Latest()) -- 1.5.2's own: no recap
      assert.same(ALL, News.Since(nil))
      assert.same(cat(T152, T151, T150, T140, T133, T132, T131, T130, T121, T120, T112, T111, T110), News.Since("1.0.0"))
      assert.same(cat(T152, T151, T150, T140, T133, T132, T131, T130, T121, T120, T112, T111), News.Since("1.1.0"))
      assert.same(cat(T152, T151, T150, T140, T133, T132, T131, T130, T121, T120, T112), News.Since("1.1.1"))
      assert.same(cat(T152, T151, T150, T140, T133, T132, T131, T130, T121, T120), News.Since("1.1.2"))
      assert.same(cat(T152, T151, T150, T140, T133, T132, T131, T130, T121), News.Since("1.2.0"))
      assert.same(RECAP, News.Since("1.2.1"))
      assert.same(RECAP, News.Since("1.3.0")) -- 1.3.2's recap: 1.3.0 again
      assert.same(RECAP, News.Since("1.3.1")) -- 1.3.2's recap: 1.3.1 and 1.3.0 again
      assert.same(cat(T152, T151, T150, T140, T133), News.Since("1.3.2"))
      assert.same(cat(T152, T151, T150, T140), News.Since("1.3.3"))
      assert.same(cat(T152, T151, T150), News.Since("1.4.0"))
      assert.same(cat(T152, T151), News.Since("1.5.0"))
      assert.same(T152, News.Since("1.5.1"))
      assert.same({}, News.Since("1.5.2"))
    end)

    it("WN-version every item carries its release's version, the newest release first", function()
      local items, want = News.Since(nil), {}
      for _, r in ipairs({ { "1.5.2", 1 }, { "1.5.1", 1 }, { "1.5.0", 6 }, { "1.4.0", 1 }, { "1.3.3", 1 }, { "1.3.2", 1 }, { "1.3.1", 3 }, { "1.3.0", 2 }, { "1.2.1", 1 }, { "1.2.0", 1 }, { "1.1.2", 1 },
        { "1.1.1", 2 }, { "1.1.0", 2 }, { "1.0.0", 5 } }) do
        for _ = 1, r[2] do want[#want + 1] = r[1] end
      end
      local got = {}
      for i, item in ipairs(items) do got[i] = item.version end
      assert.same(want, got)
      assert.equals(28, #items)
    end)

    -- The owner, 2026-12-06: every release shows its news in game, so the last entry is the TOC's
    -- version (a release without news fails here, before it is built).
    it("WN-core every release has news: the last entry is the TOC's version", function()
      local toc = require("spec.helpers.toc")
      assert.equals(toc.parse("PlayerCodex/PlayerCodex_Mainline.toc").meta.Version, News.Current())
    end)

    it("WN-core the current version is the last entry's", function()
      News.RELEASES[#News.RELEASES + 1] = release("1.6.0")
      assert.equals("1.6.0", News.Current())
      assert.same({ "1.6.0" }, titles(News.Latest()))
    end)

    it("WN-core the texts come from L at call time, in the client's locale", function()
      boot({ locale = "deDE" })
      local items = News.Since("0.2.1")
      assert.equals(ns.L["No rating request after a layer swap"], items[1].title)
      assert.equals("Keine Bewertungsfrage nach einem Ebenenwechsel", items[1].title)
      assert.equals("Gildennotizen über Eure eigenen Charaktere", items[2].title)
      assert.equals("Notizen automatisch mit Eurer Gilde teilen", items[3].title)
      assert.equals("Gildennotizen, ihr Verlauf und Ignorieren", items[4].title)
      assert.equals("Der Befehl heißt jetzt /playercodex", items[5].title)
      assert.equals("Gildennotizen im Notizfenster", items[6].title)
      assert.equals("Fehler mit einem Klick melden", items[7].title)
      assert.equals("[Bewerten] öffnet immer das Bewertungsfenster", items[8].title)
      assert.equals("Eine Notiz per Namen anlegen", items[9].title)
      assert.equals("Eure Notizen mit einem Klick, dazu ein Menü", items[10].title)
      assert.equals("Verständlichere Neuigkeiten", items[11].title)
      assert.equals("Prüft Notizen vor dem Importieren", items[12].title)
      assert.equals("Keine Fragen zu Spielern, die Ihr schon bewertet habt", items[13].title)
      assert.equals("Bewertet Eure ganze Gruppe auf einmal", items[14].title)
      assert.equals("Teilt Eure Notizen mit anderen Spielern", items[15].title)
      assert.equals("Importieren fragt, bevor es eine Bewertung ändert", items[16].title)
      assert.equals("Einfacher bewerten", items[17].title)
      assert.equals("Bewertet die Spieler aus Eurer Gruppe", items[18].title)
      assert.equals("Keine verlorenen Notizen mehr", items[19].title)
      assert.equals("Speichern steht jetzt rechts", items[20].title)
      assert.equals("Ein klarerer Rundgang, Schritt für Schritt", items[22].title)
      assert.equals("Eure Bewertungen im Dungeonbrowser", items[24].title)
      assert.are_not.equal(NEWS_111[2].text, items[21].text)
      assert.are_not.equal(NEWS_150[1].text, items[6].text)
      assert.are_not.equal(NEWS_140[1].text, items[9].text)
      assert.are_not.equal(NEWS_133[1].text, items[10].text)
      assert.are_not.equal(NEWS_132[1].text, items[11].text)
      assert.are_not.equal(NEWS_131[1].text, items[12].text)
      assert.are_not.equal(NEWS_110[2].text, items[23].text)
    end)

    it("WN-core each call returns new tables: a caller's change never reaches the list", function()
      local a = News.Latest()
      a[1].title = "changed"
      a[1].version = "9.9.9"
      a[4] = { title = "x", text = "y" }
      assert.same(T152, News.Latest())
      assert.same(ALL, News.Since("0.2.1"))
    end)
  end)

  describe("WN-core Since", function()
    before_each(function()
      News.RELEASES[#News.RELEASES + 1] = release("1.6.0")
      News.RELEASES[#News.RELEASES + 1] = release("1.10.0")
    end)

    it("WN-core nil gives every listed version's news, the newest release first, each release's items in order", function()
      local want = { "1.10.0", "1.6.0" }
      for _, item in ipairs(ALL) do want[#want + 1] = item.title end
      assert.same(want, titles(News.Since(nil)))
    end)

    it("WN-core a version gives only the releases after it, 1.3.2's recap included while 1.3.2 is", function()
      local N152, N151 = NEWS_152[1].title, NEWS_151[1].title
      local N150a, N150b, N150c = NEWS_150[1].title, NEWS_150[2].title, NEWS_150[3].title
      local N150d, N150e, N150f = NEWS_150[4].title, NEWS_150[5].title, NEWS_150[6].title
      local N140, N133, N132 = NEWS_140[1].title, NEWS_133[1].title, NEWS_132[1].title
      local N131a, N131b, N131c = NEWS_131[1].title, NEWS_131[2].title, NEWS_131[3].title
      local N130a, N130b = NEWS_130[1].title, NEWS_130[2].title
      local N121, N120, N112 = NEWS_121[1].title, NEWS_120[1].title, NEWS_112[1].title
      assert.same({ "1.10.0", "1.6.0", N152, N151, N150a, N150b, N150c, N150d, N150e, N150f, N140, N133, N132, N131a, N131b, N131c, N130a, N130b, N121, N120, N112, NEWS_111[1].title,
        NEWS_111[2].title, NEWS_110[1].title, NEWS_110[2].title }, titles(News.Since("1.0.0")))
      assert.same({ "1.10.0", "1.6.0", N152, N151, N150a, N150b, N150c, N150d, N150e, N150f, N140, N133, N132, N131a, N131b, N131c, N130a, N130b, N121, N120, N112, NEWS_111[1].title,
        NEWS_111[2].title }, titles(News.Since("1.1.0")))
      assert.same({ "1.10.0", "1.6.0", N152, N151, N150a, N150b, N150c, N150d, N150e, N150f, N140, N133, N132, N131a, N131b, N131c, N130a, N130b, N121, N120, N112 }, titles(News.Since("1.1.1")))
      assert.same({ "1.10.0", "1.6.0", N152, N151, N150a, N150b, N150c, N150d, N150e, N150f, N140, N133, N132, N131a, N131b, N131c, N130a, N130b, N121, N120 }, titles(News.Since("1.1.2")))
      assert.same({ "1.10.0", "1.6.0", N152, N151, N150a, N150b, N150c, N150d, N150e, N150f, N140, N133, N132, N131a, N131b, N131c, N130a, N130b, N121 }, titles(News.Since("1.2.0")))
      local recap = { "1.10.0", "1.6.0", N152, N151, N150a, N150b, N150c, N150d, N150e, N150f, N140, N133, N132, N131a, N131b, N131c, N130a, N130b }
      assert.same(recap, titles(News.Since("1.2.1")))
      assert.same(recap, titles(News.Since("1.3.0")))
      assert.same(recap, titles(News.Since("1.3.1")))
      assert.same({ "1.10.0", "1.6.0", N152, N151, N150a, N150b, N150c, N150d, N150e, N150f, N140, N133 }, titles(News.Since("1.3.2")))
      assert.same({ "1.10.0", "1.6.0", N152, N151, N150a, N150b, N150c, N150d, N150e, N150f, N140 }, titles(News.Since("1.3.3")))
      assert.same({ "1.10.0", "1.6.0", N152, N151, N150a, N150b, N150c, N150d, N150e, N150f }, titles(News.Since("1.4.0")))
      assert.same({ "1.10.0", "1.6.0", N152, N151 }, titles(News.Since("1.5.0")))
      assert.same({ "1.10.0", "1.6.0", N152 }, titles(News.Since("1.5.1")))
      assert.same({ "1.10.0", "1.6.0" }, titles(News.Since("1.5.2")))
      assert.same({ "1.10.0" }, titles(News.Since("1.6.0")))
      assert.same({ "1.10.0" }, titles(News.Since("1.9.9")))
      assert.same({}, News.Since("1.10.0"))
      assert.same({}, News.Since("2.0.0")) -- a newer addon's mark (a downgrade): nothing
      assert.equals(30, #News.Since("0.2.1"))
    end)

    for _, bad in ipairs({ { "an empty string", "" }, { "a word", "soon" }, { "two parts", "0.3" },
      { "four parts", "0.3.0.1" }, { "a letter inside", "0.3a.0" }, { "a sign", "-0.3.0" },
      { "two dots", ".." }, { "an empty minor", "0..0" }, { "an empty patch", "1.2." }, { "an empty major", ".3.0" },
      { "a trailing dot", "0.3." },
      { "spaces", " 0.3.0" }, { "a boolean", true }, { "a number", 3 }, { "a table", { "0.3.0" } } }) do
      it("WN-core a malformed stored value (" .. bad[1] .. ") counts as never seen, without an error", function()
        local ok, items = pcall(News.Since, bad[2])
        assert(ok, tostring(items))
        assert.equals(30, #items) -- 1.10.0, 1.6.0, then 1.5.2's one, 1.5.1's one, 1.5.0's six, 1.4.0's one, 1.3.3's one, 1.3.2's one, 1.3.1's three, 1.3.0's two, 1.2.1's one, 1.2.0's one, 1.1.2's one, 1.1.1's two, 1.1.0's two and 1.0.0's five
      end)
    end
  end)

  -- 1.3.2 (TASK-055): a release's recap = "x.y.z" lowers the floor Since reads from to x.y.z while
  -- that release is listed, so its card shows the releases after x.y.z again; no item cap (the card
  -- scrolls). From 1.1.1 to 1.3.1 the login's card was capped at seven items (News.MAX_ITEMS).
  describe("WN-recap", function()
    local function add(v, n, recap)
      News.RELEASES[#News.RELEASES + 1] = { version = v, recap = recap, items = function()
        local out = {}
        for i = 1, n do out[i] = { title = v .. "#" .. i, text = "text" } end
        return out
      end }
    end
    local function noRepeat(items)
      local seen = {}
      for _, item in ipairs(items) do
        assert.is_nil(seen[item.title], item.title .. " twice")
        seen[item.title] = true
      end
    end

    it("WN-recap no title repeats, from any stored version", function()
      for _, v in ipairs({ "0.2.1", "1.0.0", "1.1.0", "1.1.1", "1.1.2", "1.2.0", "1.2.1", "1.3.0", "1.3.1", "1.3.2", "1.3.3", "1.4.0", "1.5.0", "1.5.1", "1.5.2" }) do
        noRepeat(News.Since(v))
      end
      noRepeat(News.Since(nil))
      noRepeat(News.Latest())
    end)

    it("WN-recap a later release without a recap: Latest is its own news, an account at 1.3.1 still gets 1.3.2's recap", function()
      add("1.6.0", 1)
      assert.same({ "1.6.0#1" }, titles(News.Latest()))
      assert.same({ "1.6.0#1", NEWS_152[1].title, NEWS_151[1].title, NEWS_150[1].title, NEWS_150[2].title, NEWS_150[3].title, NEWS_150[4].title, NEWS_150[5].title, NEWS_150[6].title, NEWS_140[1].title, NEWS_133[1].title, NEWS_132[1].title, NEWS_131[1].title, NEWS_131[2].title, NEWS_131[3].title, NEWS_130[1].title,
        NEWS_130[2].title }, titles(News.Since("1.3.1")))
      assert.same({ "1.6.0#1", NEWS_152[1].title, NEWS_151[1].title, NEWS_150[1].title, NEWS_150[2].title, NEWS_150[3].title, NEWS_150[4].title, NEWS_150[5].title, NEWS_150[6].title, NEWS_140[1].title, NEWS_133[1].title }, titles(News.Since("1.3.2")))
      assert.same({ "1.6.0#1", NEWS_152[1].title, NEWS_151[1].title, NEWS_150[1].title, NEWS_150[2].title, NEWS_150[3].title, NEWS_150[4].title, NEWS_150[5].title, NEWS_150[6].title, NEWS_140[1].title }, titles(News.Since("1.3.3")))
      assert.same({ "1.6.0#1", NEWS_152[1].title, NEWS_151[1].title, NEWS_150[1].title, NEWS_150[2].title, NEWS_150[3].title, NEWS_150[4].title, NEWS_150[5].title, NEWS_150[6].title }, titles(News.Since("1.4.0")))
      assert.same({ "1.6.0#1", NEWS_152[1].title, NEWS_151[1].title }, titles(News.Since("1.5.0")))
      assert.same({ "1.6.0#1", NEWS_152[1].title }, titles(News.Since("1.5.1")))
      assert.same({ "1.6.0#1" }, titles(News.Since("1.5.2")))
    end)

    it("WN-recap a recap never raises the floor: an account older than it keeps every release after its own", function()
      add("1.6.0", 1, "1.3.1")
      assert.same({ "1.6.0#1", NEWS_152[1].title, NEWS_151[1].title, NEWS_150[1].title, NEWS_150[2].title, NEWS_150[3].title, NEWS_150[4].title, NEWS_150[5].title, NEWS_150[6].title, NEWS_140[1].title, NEWS_133[1].title, NEWS_132[1].title, NEWS_131[1].title, NEWS_131[2].title,
        NEWS_131[3].title, NEWS_130[1].title, NEWS_130[2].title, NEWS_121[1].title, NEWS_120[1].title },
        titles(News.Since("1.1.2")))
    end)

    it("WN-recap a recap reaches back only as far as it names", function()
      add("1.6.0", 1, "1.3.1") -- recaps 1.5.2, 1.5.1, 1.5.0, 1.4.0, 1.3.3 and 1.3.2; 1.3.2's own recap then reaches 1.3.1 and 1.3.0
      assert.same({ "1.6.0#1", NEWS_152[1].title, NEWS_151[1].title, NEWS_150[1].title, NEWS_150[2].title, NEWS_150[3].title, NEWS_150[4].title, NEWS_150[5].title, NEWS_150[6].title, NEWS_140[1].title, NEWS_133[1].title, NEWS_132[1].title, NEWS_131[1].title, NEWS_131[2].title, NEWS_131[3].title,
        NEWS_130[1].title, NEWS_130[2].title }, titles(News.Latest()))
      assert.same(titles(News.Latest()), titles(News.Since("1.5.2"))) -- Latest is the news after the release before
      assert.same({}, News.Since("1.6.0"))
    end)

    it("WN-recap a malformed recap counts as none", function()
      for _, bad in ipairs({ "soon", "1.2", 3, true }) do
        boot()
        add("1.6.0", 1, bad)
        local ok, items = pcall(News.Since, "1.5.2")
        assert(ok, tostring(items))
        assert.same({ "1.6.0#1" }, titles(items), tostring(bad))
      end
    end)

    it("WN-recap Latest with one release listed is all of it", function()
      News.RELEASES = { release("1.0.0") }
      assert.same({ { title = "1.0.0", text = "text 1.0.0", version = "1.0.0" } }, News.Latest())
    end)

    it("WN-recap no item cap: every release's news, a second argument changing nothing", function()
      add("1.6.0", 12)
      assert.is_nil(News.MAX_ITEMS)
      assert.equals(40, #News.Since(nil))
      assert.equals(40, #News.Since(nil, 7))
      assert.equals(12, #News.Latest())
    end)
  end)

  -- WN-style (TASK-055, the owner, 2026-12-13: the notes were "jako kratki i nerazumni"; the style the
  -- owner approved, "ma moze tako"): a title says what the player gets in 2 to 7 words; a text says
  -- in 2 to 4 sentences what is new, where to find it and what it means; plain words, no
  -- semicolons, none of the code's words for the UI ("card", "line"), under 450 characters.
  describe("WN-style", function()
    local function words(s)
      local n = 0
      for _ in s:gmatch("%S+") do n = n + 1 end
      return n
    end
    local function sentences(s)
      local n = 0
      for _ in (s .. " "):gmatch("[%.%?]%s") do n = n + 1 end
      return n
    end

    it("WN-style every title 2 to 7 words, every text 2 to 4 sentences under 450 characters, no semicolon, no card or line", function()
      local items = News.Since(nil)
      assert.equals(28, #items)
      for _, item in ipairs(items) do
        local t, x = item.title, item.text
        assert.is_true(words(t) >= 2 and words(t) <= 7, t)
        assert.is_true(#x < 450, x)
        assert.is_true(sentences(x) >= 2 and sentences(x) <= 4, x)
        for _, s in ipairs({ t, x }) do
          assert.is_nil(s:find(";", 1, true), s)
          assert.is_nil(s:lower():find("%f[%a]card%f[%A]"), s)
          assert.is_nil(s:lower():find("%f[%a]line%f[%A]"), s)
        end
      end
    end)
  end)

  describe("WN-core Compare", function()
    it("WN-core compares major, minor and patch as numbers", function()
      assert.equals(0, News.Compare("0.3.0", "0.3.0"))
      assert.equals(-1, News.Compare("0.3.0", "0.4.0"))
      assert.equals(1, News.Compare("0.4.0", "0.3.0"))
      assert.equals(1, News.Compare("0.10.0", "0.9.0"))
      assert.equals(-1, News.Compare("0.3.9", "0.3.10"))
      assert.equals(1, News.Compare("1.0.0", "0.99.99"))
      assert.equals(-1, News.Compare("0.99.99", "1.0.0"))
      assert.equals(0, News.Compare("0.03.0", "0.3.0"))
      assert.equals(1, News.Compare("0.3.1", "0.3.0"))
    end)

    it("WN-core a malformed side gives nil", function()
      for _, bad in ipairs({ "", "0.3", "x.y.z", "0.3.0 ", "..", "0..0", "1.2.", ".3.0", false, 3, {} }) do
        local ok, a = pcall(News.Compare, bad, "0.3.0")
        assert(ok, tostring(a))
        assert.is_nil(a, tostring(bad))
        assert.is_nil(News.Compare("0.3.0", bad), tostring(bad))
      end
      assert.is_nil(News.Compare(nil, "0.3.0"))
      assert.is_nil(News.Compare("0.3.0", nil))
    end)
  end)
end)
