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
  { title = "Group Finder",
    text = "Your ratings show next to names in the Group Finder; hover a name for your note. Right-click a group or an applicant and choose Codex Note." },
  { title = "Player lists",
    text = "Ratings now show in /who, Recent Allies and your guild's member list too. Hover a name to read your note." },
  { title = "A short tour",
    text = "New to Player Codex, or want a refresher? /charactercodex tour, or Show the tour in Options." },
  { title = "Ratings during PvP", -- the owner, 2026-12-05: notes never seem to vanish while ratings pause
    text = "In PvP matches and while Blizzard restricts addons, ratings in chat and in the lists pause and come back when it ends. Your notes stay, and Codex Note still works." },
  { title = "Import from other addons",
    text = "iWillRemember, Global Ignore List, Blacklist Warden and Personal Player Notes: Options > AddOns > Player Codex > Import from." },
}

-- The 1.1.0 news (TASK-047): the practice tour and the minimap button.
local NEWS_110 = {
  { title = "A clearer tour",
    text = "Step by step, with Back and Next. It opens each window for you. Show the tour below, or in Options." },
  { title = "Minimap button",
    text = "Click it for the settings, right-click it for all your notes. You can hide it in Options." },
}
-- The 1.1.1 news (TASK-048): the note window's buttons swapped, the Addon Compartment and button
-- collectors; from 1.1.1 every release has news (the owner, 2026-12-06).
local NEWS_111 = {
  { title = "Save on the right",
    text = "In the note window, Save is now on the far right and Cancel left of it. Cancel closes without saving." },
  { title = "Addon list on the minimap",
    text = "Player Codex is also listed behind the small button with a number at the minimap's top right. Addons that gather minimap buttons now take its button too." },
}
-- The 1.1.2 news (TASK-050): closing a note with unsaved changes asks first.
local NEWS_112 = {
  { title = "No lost notes",
    text = "Closing a note with unsaved changes now asks first, so a misclick on Cancel loses nothing." },
}
-- The 1.2.0 news (TASK-051): the rate line when someone leaves your party.
local NEWS_120 = {
  { title = "Rate your group",
    text = "When someone leaves your party after 5 minutes, or you remove them, a line in chat asks if you want to rate them. Turn it off in Options." },
}
-- The 1.2.1 news (TASK-052): one player's [Rate] opens the note window; the card saves on Save.
local NEWS_121 = {
  { title = "Rate with Save",
    text = "[Rate] for one player opens the note window. For several, pick each rating, then click Save." },
}
-- The 1.3.0 news (TASK-053): share notes; imports ask before rating a player worse.
local NEWS_130 = {
  { title = "Share your notes",
    text = "In the list of notes, Share… sends the notes shown to your party or a player. They choose to take them; a player they rate better is theirs to decide." },
  { title = "Imports ask first",
    text = "When an import rates a player worse than you do, it asks you, one player at a time." },
}
-- The 1.3.1 news (TASK-054): the import preview lists the notes; no rate line for a rated player.
local NEWS_131 = {
  { title = "See what comes in",
    text = "Before an import or a shared list saves anything, a window lists every note it brings, with Cancel and Import." },
  { title = "Quiet for rated players",
    text = "When a player you already have a note on leaves your party, no line in chat asks to rate them." },  { title = "Rate the whole party",
    text = "When you leave a party, one line in chat asks to rate it, and [Rate] opens a card with everyone who was in it." },
}
-- Every listed release's news, the newest release first.
local ALL = {}
for _, item in ipairs(NEWS_131) do ALL[#ALL + 1] = item end
for _, item in ipairs(NEWS_130) do ALL[#ALL + 1] = item end
for _, item in ipairs(NEWS_121) do ALL[#ALL + 1] = item end
for _, item in ipairs(NEWS_120) do ALL[#ALL + 1] = item end
for _, item in ipairs(NEWS_112) do ALL[#ALL + 1] = item end
for _, item in ipairs(NEWS_111) do ALL[#ALL + 1] = item end
for _, item in ipairs(NEWS_110) do ALL[#ALL + 1] = item end
for _, item in ipairs(NEWS_100) do ALL[#ALL + 1] = item end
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
    it("WN-core holds 1.3.1 as the current version, its three items, after 1.3.0's two, 1.2.1's one, 1.2.0's one, 1.1.2's one, 1.1.1's two, 1.1.0's two and 1.0.0's five", function()
      assert.equals("1.3.1", News.Current())
      assert.equals(8, #News.RELEASES)
      assert.equals("1.3.0", News.RELEASES[7].version)
      assert.equals("1.2.1", News.RELEASES[6].version)
      assert.equals("1.2.0", News.RELEASES[5].version)
      assert.equals("1.0.0", News.RELEASES[1].version)
      assert.equals("1.1.0", News.RELEASES[2].version)
      assert.equals("1.1.1", News.RELEASES[3].version)
      assert.equals("1.1.2", News.RELEASES[4].version)
      assert.same(NEWS_131, News.Latest())
      assert.same(ALL, News.Since(nil))
      local after100 = {}
      for _, list in ipairs({ NEWS_131, NEWS_130, NEWS_121, NEWS_120, NEWS_112, NEWS_111, NEWS_110 }) do
        for _, item in ipairs(list) do after100[#after100 + 1] = item end
      end
      assert.same(after100, News.Since("1.0.0"))
      local N131a, N131b, N131c, N130a, N130b = NEWS_131[1], NEWS_131[2], NEWS_131[3], NEWS_130[1], NEWS_130[2]
      local after110 = { N131a, N131b, N131c, N130a, N130b, NEWS_121[1], NEWS_120[1], NEWS_112[1], NEWS_111[1], NEWS_111[2] }
      assert.same(after110, News.Since("1.1.0"))
      assert.same({ N131a, N131b, N131c, N130a, N130b, NEWS_121[1], NEWS_120[1], NEWS_112[1] }, News.Since("1.1.1"))
      assert.same({ N131a, N131b, N131c, N130a, N130b, NEWS_121[1], NEWS_120[1] }, News.Since("1.1.2"))
      assert.same({ N131a, N131b, N131c, N130a, N130b, NEWS_121[1] }, News.Since("1.2.0"))
      assert.same({ N131a, N131b, N131c, N130a, N130b }, News.Since("1.2.1"))
      assert.same(NEWS_131, News.Since("1.3.0"))
    end)

    -- The owner, 2026-12-06: every release shows its news in game, so the last entry is the TOC's
    -- version (a release without news fails here, before it is built).
    it("WN-core every release has news: the last entry is the TOC's version", function()
      local toc = require("spec.helpers.toc")
      assert.equals(toc.parse("PlayerCodex/PlayerCodex_Mainline.toc").meta.Version, News.Current())
    end)

    it("WN-core the current version is the last entry's", function()
      News.RELEASES[#News.RELEASES + 1] = release("1.4.0")
      assert.equals("1.4.0", News.Current())
      assert.same({ "1.4.0" }, titles(News.Latest()))
    end)

    it("WN-core the texts come from L at call time, in the client's locale", function()
      boot({ locale = "deDE" })
      local items = News.Since("0.2.1")
      assert.equals(ns.L["See what comes in"], items[1].title)
      assert.equals("Seht, was hinzukommt", items[1].title)
      assert.equals("Ruhe bei bewerteten Spielern", items[2].title)
      assert.equals("Die ganze Gruppe bewerten", items[3].title)
      assert.equals("Teilt Eure Notizen", items[4].title)
      assert.equals("Importieren fragt zuerst", items[5].title)
      assert.equals("Bewerten mit Speichern", items[6].title)
      assert.equals("Bewertet Eure Gruppe", items[7].title)
      assert.equals("Keine verlorenen Notizen", items[8].title)
      assert.equals("Speichern jetzt rechts", items[9].title)
      assert.equals("Ein klarerer Rundgang", items[11].title)
      assert.equals("Dungeonbrowser", items[13].title)
      assert.are_not.equal(NEWS_111[2].text, items[10].text)
      assert.are_not.equal(NEWS_131[1].text, items[1].text)
    end)

    it("WN-core each call returns new tables: a caller's change never reaches the list", function()
      local a = News.Latest()
      a[1].title = "changed"
      a[3] = { title = "x", text = "y" }
      assert.same(NEWS_131, News.Latest())
      assert.same(ALL, News.Since("0.2.1"))
    end)
  end)

  describe("WN-core Since", function()
    before_each(function()
      News.RELEASES[#News.RELEASES + 1] = release("1.4.0")
      News.RELEASES[#News.RELEASES + 1] = release("1.10.0")
    end)

    it("WN-core nil gives every listed version's news, the newest release first, each release's items in order", function()
      local want = { "1.10.0", "1.4.0" }
      for _, item in ipairs(ALL) do want[#want + 1] = item.title end
      assert.same(want, titles(News.Since(nil)))
    end)

    it("WN-core a version gives only the releases after it", function()
      local N131a, N131b, N131c = NEWS_131[1].title, NEWS_131[2].title, NEWS_131[3].title
      local N130a, N130b = NEWS_130[1].title, NEWS_130[2].title
      local N121, N120, N112 = NEWS_121[1].title, NEWS_120[1].title, NEWS_112[1].title
      assert.same({ "1.10.0", "1.4.0", N131a, N131b, N131c, N130a, N130b, N121, N120, N112, NEWS_111[1].title, NEWS_111[2].title,
        NEWS_110[1].title, NEWS_110[2].title }, titles(News.Since("1.0.0")))
      assert.same({ "1.10.0", "1.4.0", N131a, N131b, N131c, N130a, N130b, N121, N120, N112, NEWS_111[1].title, NEWS_111[2].title },
        titles(News.Since("1.1.0")))
      assert.same({ "1.10.0", "1.4.0", N131a, N131b, N131c, N130a, N130b, N121, N120, N112 }, titles(News.Since("1.1.1")))
      assert.same({ "1.10.0", "1.4.0", N131a, N131b, N131c, N130a, N130b, N121, N120 }, titles(News.Since("1.1.2")))
      assert.same({ "1.10.0", "1.4.0", N131a, N131b, N131c, N130a, N130b, N121 }, titles(News.Since("1.2.0")))
      assert.same({ "1.10.0", "1.4.0", N131a, N131b, N131c, N130a, N130b }, titles(News.Since("1.2.1")))
      assert.same({ "1.10.0", "1.4.0", N131a, N131b, N131c }, titles(News.Since("1.3.0")))
      assert.same({ "1.10.0", "1.4.0" }, titles(News.Since("1.3.1")))
      assert.same({ "1.10.0" }, titles(News.Since("1.4.0")))
      assert.same({ "1.10.0" }, titles(News.Since("1.9.9")))
      assert.same({}, News.Since("1.10.0"))
      assert.same({}, News.Since("2.0.0")) -- a newer addon's mark (a downgrade): nothing
      assert.equals(19, #News.Since("0.2.1"))
    end)

    for _, bad in ipairs({ { "an empty string", "" }, { "a word", "soon" }, { "two parts", "0.3" },
      { "four parts", "0.3.0.1" }, { "a letter inside", "0.3a.0" }, { "a sign", "-0.3.0" },
      { "two dots", ".." }, { "an empty minor", "0..0" }, { "an empty patch", "1.2." }, { "an empty major", ".3.0" },
      { "a trailing dot", "0.3." },
      { "spaces", " 0.3.0" }, { "a boolean", true }, { "a number", 3 }, { "a table", { "0.3.0" } } }) do
      it("WN-core a malformed stored value (" .. bad[1] .. ") counts as never seen, without an error", function()
        local ok, items = pcall(News.Since, bad[2])
        assert(ok, tostring(items))
        assert.equals(19, #items) -- 1.10.0, 1.4.0, then 1.3.1's three, 1.3.0's two, 1.2.1's one, 1.2.0's one, 1.1.2's one, 1.1.1's two, 1.1.0's two and 1.0.0's five
      end)
    end
  end)

  -- 1.1.1 (TASK-048): every release has news, so the card's list is capped at whole releases.
  describe("WN-core Since with a cap", function()
    local function add(v, n)
      News.RELEASES[#News.RELEASES + 1] = { version = v, items = function()
        local out = {}
        for i = 1, n do out[i] = { title = v .. "#" .. i, text = "text" } end
        return out
      end }
    end

    it("WN-core the cap is 7 items", function()
      assert.equals(7, News.MAX_ITEMS)
    end)

    it("WN-core whole releases, the newest first, while their items total at most the cap", function()
      add("1.4.0", 3)
      add("1.5.0", 2)
      -- 1.5.0's two and 1.4.0's three are 5; 1.3.1's three make 8, 1.3.0's two 10; 1.2.1's one would
      -- be 11
      local FIVE = { "1.5.0#1", "1.5.0#2", "1.4.0#1", "1.4.0#2", "1.4.0#3" }
      local function plus(...)
        local out = {}
        for _, t in ipairs(FIVE) do out[#out + 1] = t end
        for _, t in ipairs({ ... }) do out[#out + 1] = t end
        return out
      end
      local N131 = { NEWS_131[1].title, NEWS_131[2].title, NEWS_131[3].title }
      assert.same(plus(N131[1], N131[2], N131[3], NEWS_130[1].title, NEWS_130[2].title), titles(News.Since(nil, 10)))
      assert.same(plus(N131[1], N131[2], N131[3]), titles(News.Since(nil, 9)))
      assert.same(plus(N131[1], N131[2], N131[3]), titles(News.Since(nil, 8)))
      assert.same(FIVE, titles(News.Since(nil, 7)))
    end)

    it("WN-core never part of a release: one that would pass the cap ends the list", function()
      add("1.4.0", 3)
      -- 3 + 1.3.1's three are 6; 1.3.0's two after them would be 8 at a cap of 7, and end the list
      -- (1.2.1's one would fit, but never past a release left out)
      assert.same({ "1.4.0#1", "1.4.0#2", "1.4.0#3", NEWS_131[1].title, NEWS_131[2].title, NEWS_131[3].title },
        titles(News.Since(nil, 7)))
    end)

    it("WN-core the newest release whole, even past the cap", function()
      add("1.4.0", 12)
      local items = News.Since(nil, 9)
      assert.equals(12, #items)
      assert.equals("1.4.0#12", items[12].title)
    end)

    it("WN-core a seen version still bounds the list", function()
      add("1.4.0", 1)
      assert.same({ "1.4.0#1", NEWS_131[1].title, NEWS_131[2].title, NEWS_131[3].title, NEWS_130[1].title, NEWS_130[2].title,
        NEWS_121[1].title, NEWS_120[1].title, NEWS_112[1].title }, titles(News.Since("1.1.1", 9)))
      assert.same({}, News.Since("1.4.0", 9))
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
