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
-- Every listed release's news, the newest release first.
local ALL = {}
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
    it("WN-core holds 1.1.0 as the current version, its two items in order, after 1.0.0's five", function()
      assert.equals("1.1.0", News.Current())
      assert.equals(2, #News.RELEASES)
      assert.equals("1.0.0", News.RELEASES[1].version)
      assert.same(NEWS_110, News.Latest())
      assert.same(ALL, News.Since(nil))
      assert.same(NEWS_110, News.Since("1.0.0"))
    end)

    it("WN-core the current version is the last entry's", function()
      News.RELEASES[#News.RELEASES + 1] = release("1.2.0")
      assert.equals("1.2.0", News.Current())
      assert.same({ "1.2.0" }, titles(News.Latest()))
    end)

    it("WN-core the texts come from L at call time, in the client's locale", function()
      boot({ locale = "deDE" })
      local items = News.Since("0.2.1")
      assert.equals(ns.L["A clearer tour"], items[1].title)
      assert.equals("Ein klarerer Rundgang", items[1].title)
      assert.equals("Dungeonbrowser", items[3].title)
      assert.are_not.equal(NEWS_110[2].text, items[2].text)
    end)

    it("WN-core each call returns new tables: a caller's change never reaches the list", function()
      local a = News.Latest()
      a[1].title = "changed"
      a[3] = { title = "x", text = "y" }
      assert.same(NEWS_110, News.Latest())
      assert.same(ALL, News.Since("0.2.1"))
    end)
  end)

  describe("WN-core Since", function()
    before_each(function()
      News.RELEASES[#News.RELEASES + 1] = release("1.2.0")
      News.RELEASES[#News.RELEASES + 1] = release("1.10.0")
    end)

    it("WN-core nil gives every listed version's news, the newest release first, each release's items in order", function()
      local want = { "1.10.0", "1.2.0" }
      for _, item in ipairs(ALL) do want[#want + 1] = item.title end
      assert.same(want, titles(News.Since(nil)))
    end)

    it("WN-core a version gives only the releases after it", function()
      assert.same({ "1.10.0", "1.2.0", NEWS_110[1].title, NEWS_110[2].title }, titles(News.Since("1.0.0")))
      assert.same({ "1.10.0", "1.2.0" }, titles(News.Since("1.1.0")))
      assert.same({ "1.10.0" }, titles(News.Since("1.2.0")))
      assert.same({ "1.10.0" }, titles(News.Since("1.9.9")))
      assert.same({}, News.Since("1.10.0"))
      assert.same({}, News.Since("2.0.0")) -- a newer addon's mark (a downgrade): nothing
      assert.equals(9, #News.Since("0.2.1"))
    end)

    for _, bad in ipairs({ { "an empty string", "" }, { "a word", "soon" }, { "two parts", "0.3" },
      { "four parts", "0.3.0.1" }, { "a letter inside", "0.3a.0" }, { "a sign", "-0.3.0" },
      { "two dots", ".." }, { "an empty minor", "0..0" }, { "an empty patch", "1.2." }, { "an empty major", ".3.0" },
      { "a trailing dot", "0.3." },
      { "spaces", " 0.3.0" }, { "a boolean", true }, { "a number", 3 }, { "a table", { "0.3.0" } } }) do
      it("WN-core a malformed stored value (" .. bad[1] .. ") counts as never seen, without an error", function()
        local ok, items = pcall(News.Since, bad[2])
        assert(ok, tostring(items))
        assert.equals(9, #items) -- 1.10.0, 1.2.0, then 1.1.0's two and 1.0.0's five
      end)
    end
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
