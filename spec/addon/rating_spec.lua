-- Rating (Core/Rating.lua, TASK-058; guild-sync design "Guild notes on your side"): the one lookup every
-- marker and tooltip reads. The player's own note first; else the guild's (all alike: theirs; any
-- difference: neutral), as a cached view so the hot paths make no garbage.
local addon = require("spec.helpers.addon")
local alloc = require("spec.helpers.alloc")

local G = "Horde Elite@ArgentDawn"

describe("Rating", function()
  local ns, Rating, Store, book, clock

  local function lower(n) return type(n) == "string" and n:lower() or nil end
  local function entry(key, status, counter, comment, extra)
    local e = { key = key, name = key:gsub("^%l", string.upper), status = status, comment = comment or "", counter = counter,
      edited = counter * 100 }
    for k, v in pairs(extra or {}) do e[k] = v end
    return e
  end
  local function apply(author, name, notes)
    return book:Apply(G, { author = author, name = name, lane = "open", from = 0, to = 1000, notes = notes, gone = {} },
      lower(name))
  end

  before_each(function()
    ns = addon.load({ "Core/Util.lua", "Core/Guard.lua", "Core/Format.lua", "Core/Store.lua", "Core/GuildBook.lua",
      "Core/Rating.lua" })
    Rating, Store = ns.Rating, ns.Store
    clock = 1000
    Store.Load({}, { client = "retail", now = function() return clock end, canRead = ns.Guard.CanRead })
    book = ns.GuildBook.New({ guilds = Store.Section("guilds"), history = Store.Section("history"),
      ignored = Store.Section("ignored") }, { now = function() return clock end, selfId = function() return "selfidxx" end,
      isSelf = function(k) return k == "me" end, key = lower })
    book:Select(G)
  end)

  describe("RT-status", function()
    it("is nil with no note and no book", function()
      assert.is_nil(Rating.Status("ninjaboy"))
    end)

    it("the player's own note wins over the guild's", function()
      Rating.SetGuild(book)
      apply("abcdefgh", "Mirela", { entry("ninjaboy", "negative", 1) })
      Store.Save("ninjaboy", { status = "positive" })
      assert.equals("positive", Rating.Status("ninjaboy"))
    end)

    it("the guild's when alike, neutral when they differ", function()
      Rating.SetGuild(book)
      apply("abcdefgh", "Mirela", { entry("ninjaboy", "negative", 1), entry("goodguy", "positive", 2) })
      apply("qwertyui", "Ivan", { entry("ninjaboy", "positive", 3), entry("goodguy", "positive", 4) })
      assert.equals("neutral", Rating.Status("ninjaboy"))
      assert.equals("positive", Rating.Status("goodguy"))
    end)

    it("reads only the player's notes once the guild is unset", function()
      Rating.SetGuild(book)
      apply("abcdefgh", "Mirela", { entry("ninjaboy", "negative", 1) })
      Rating.SetGuild(nil)
      assert.is_nil(Rating.Status("ninjaboy"))
    end)
  end)

  describe("RT-note", function()
    it("gives the player's own note itself", function()
      Rating.SetGuild(book)
      Store.Save("ninjaboy", { status = "positive" })
      assert.is_true(rawequal(Store.Get("ninjaboy"), Rating.Note("ninjaboy")))
    end)

    it("gives a guild view: the rating, the newest note's details, its author and comment, flagged guildOnly", function()
      Rating.SetGuild(book)
      apply("abcdefgh", "Mirela", { entry("ninjaboy", "negative", 1, "ninja",
        { class = "WARRIOR", race = "Orc", level = 60, guild = "Horde Heroes" }) })
      apply("qwertyui", "Ivan", { entry("ninjaboy", "negative", 2, "rude") })
      local v = Rating.Note("ninjaboy")
      assert.is_true(v.guildOnly)
      assert.equals("negative", v.status)
      assert.equals("Ninjaboy", v.name)
      assert.equals("Ivan: rude", v.comment)
      assert.equals(200, v.updated)
      assert.equals(2, v.count)
      v = nil
      apply("qwertyui", "Ivan", { entry("ninjaboy", "negative", 3, "") })
      Rating.Invalidate({ ninjaboy = true })
      assert.equals("Ivan", Rating.Note("ninjaboy").comment)
    end)

    it("keeps one view per player until it is invalidated", function()
      Rating.SetGuild(book)
      apply("abcdefgh", "Mirela", { entry("ninjaboy", "negative", 1) })
      local v = Rating.Note("ninjaboy")
      assert.is_true(rawequal(v, Rating.Note("ninjaboy")))
      apply("abcdefgh", "Mirela", { entry("ninjaboy", "positive", 5) })
      assert.equals("negative", Rating.Note("ninjaboy").status)
      Rating.Invalidate(nil)
      assert.equals("positive", Rating.Note("ninjaboy").status)
      assert.is_nil(Rating.Note("nobody"))
    end)

    it("Guild gives the live entries, nil when none or no book", function()
      assert.is_nil(Rating.Guild("ninjaboy"))
      Rating.SetGuild(book)
      assert.is_nil(Rating.Guild("ninjaboy"))
      apply("abcdefgh", "Mirela", { entry("ninjaboy", "negative", 1) })
      assert.equals(1, #Rating.Guild("ninjaboy"))
    end)
  end)

  it("RT-alloc: Status and a cached Note allocate nothing with 20 000 guild entries loaded", function()
    Rating.SetGuild(book)
    for a = 1, 20 do
      local notes = {}
      for i = 1, 1000 do notes[i] = entry("p" .. i, a % 2 == 0 and "negative" or "positive", i) end
      apply(("%08d"):format(a):gsub("%d", function(c) return string.char(97 + c) end), "A" .. a, notes)
    end
    Store.Save("p7", { status = "neutral" })
    local keys = {}
    for i = 1, 1000 do keys[i] = "p" .. i end
    keys[#keys + 1] = "nobody"
    for _, k in ipairs(keys) do Rating.Note(k) end
    local grown = alloc.grown(function()
      for i = 1, #keys do
        Rating.Status(keys[i])
        Rating.Note(keys[i])
      end
    end, 50)
    assert.is_true(grown < alloc.NONE, grown .. " KB")
  end)
end)
