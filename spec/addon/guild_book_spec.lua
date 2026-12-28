-- GuildBook (Core/GuildBook.lua, TASK-058; guild-sync design "Guild notes on your side", "History and
-- Ignore", "Storage"): the guild notes other members share, per guild, author and lane, with the index
-- the markers read, the history of every change and who brought it, and the ignores. Pure: the Store
-- sections come in as plain tables, the clock and the keys through opts.
local addon = require("spec.helpers.addon")
local alloc = require("spec.helpers.alloc")

local G, H = "Horde Elite@ArgentDawn", "Other Guild@ArgentDawn"
local MIRELA, IVAN, TROLL = "abcdefgh", "qwertyui", "zzzzzzzz"

local function entry(key, status, counter, comment, extra)
  local e = { key = key, name = key:gsub("^%l", string.upper), status = status, comment = comment or "",
    counter = counter, edited = counter * 10 }
  for k, v in pairs(extra or {}) do e[k] = v end
  return e
end

local function data(author, name, from, to, notes, gone, lane)
  return { author = author, name = name, lane = lane or "open", from = from, to = to, notes = notes or {},
    gone = gone or {} }
end

local function count(t)
  local n = 0
  for _ in pairs(t) do n = n + 1 end
  return n
end

describe("GuildBook", function()
  local GB, book, sections, clock, self
  local function newBook()
    sections = { guilds = {}, history = {}, ignored = { members = {}, ids = {}, changes = {} } }
    clock = 1000
    book = GB.New(sections, {
      now = function() return clock end,
      selfId = function() return self.id end,
      isSelf = function(key) return key == self.key or self.alts[key] == true end,
      key = function(name) return type(name) == "string" and name:lower() or nil end,
    })
    book:Select(G)
    return book
  end

  before_each(function()
    local ns = addon.load({ "Core/GuildBook.lua" })
    GB = ns.GuildBook
    self = { id = "selfidxx", key = "me", alts = {} }
    newBook()
  end)

  describe("GB-checksum", function()
    it("matches fixed vectors (two FNV-1a passes, computed independently)", function()
      assert.equals("caeb6f4a0b9b82dd", GB.Checksum(MIRELA, "ninjaboy",
        { status = "negative", comment = "ninja na Onyxiji", class = "WARRIOR", race = "Orc", level = 60, guild = "Horde Heroes" }))
      assert.equals("bdecf26fd69931b0", GB.Checksum(MIRELA, "ninjaboy", { status = "negative" }))
      assert.equals("32f5ca8efaac35ff", GB.Checksum(IVAN, "thrall-argentdawn", { status = "positive", comment = "ok tank é" }))
    end)

    it("leaves out the counter, the edit time and the deliverer, and includes every other field", function()
      local base = { status = "negative", comment = "c", class = "WARRIOR", race = "Orc", level = 60, guild = "G" }
      local sum = GB.Checksum(MIRELA, "k", base)
      local same = {}
      for k, v in pairs(base) do same[k] = v end
      same.counter, same.edited, same.via = 99, 12345, "ivan"
      assert.equals(sum, GB.Checksum(MIRELA, "k", same))
      local changes = { status = "positive", comment = "d", class = "MAGE", race = "Troll", level = 59, guild = "H" }
      for field, other in pairs(changes) do
        local e = {}
        for k, v in pairs(base) do e[k] = v end
        e[field] = other
        assert.are_not.equal(sum, GB.Checksum(MIRELA, "k", e), field)
      end
      assert.are_not.equal(sum, GB.Checksum(IVAN, "k", base))
      assert.are_not.equal(sum, GB.Checksum(MIRELA, "j", base))
    end)
  end)

  describe("Apply", function()
    it("GB-order: notes in order are stored, indexed and counted", function()
      local changed = book:Apply(G, data(MIRELA, "Mirela", 0, 2, { entry("ninjaboy", "negative", 1, "ninja"),
        entry("goodguy", "positive", 2) }), "mirela")
      assert.same({ ninjaboy = true, goodguy = true }, changed)
      assert.equals("negative", book:Status("ninjaboy"))
      assert.equals("positive", book:Status("goodguy"))
      assert.equals(2, book:Count())
      assert.same({ [MIRELA] = { open = 2, closed = 0 } }, book:Digest(G))
      local e = book:Entries("ninjaboy")[1]
      assert.equals("ninja", e.comment)
      assert.equals(MIRELA, e.author)
      assert.equals("Mirela", e.authorName)
      assert.equals("mirela", e.via)
    end)

    it("GB-gap: a DATA that starts past the known counter is applied but the counter stays", function()
      book:Apply(G, data(MIRELA, "Mirela", 5, 7, { entry("ninjaboy", "negative", 7) }), "ivan")
      assert.equals("negative", book:Status("ninjaboy"))
      assert.same({ [MIRELA] = { open = 0, closed = 0 } }, book:Digest(G))
      book:Apply(G, data(MIRELA, "Mirela", 0, 5, { entry("goodguy", "positive", 3) }), "ivan")
      assert.same({ [MIRELA] = { open = 5, closed = 0 } }, book:Digest(G))
      book:Apply(G, data(MIRELA, "Mirela", 5, 7, { entry("ninjaboy", "negative", 7) }), "ivan")
      assert.same({ [MIRELA] = { open = 7, closed = 0 } }, book:Digest(G))
    end)

    it("GB-order-any: out of order, an older entry never replaces a newer one", function()
      book:Apply(G, data(MIRELA, "Mirela", 2, 3, { entry("ninjaboy", "negative", 3, "new") }), "ivan")
      local changed = book:Apply(G, data(MIRELA, "Mirela", 0, 2, { entry("ninjaboy", "positive", 2, "old") }), "ivan")
      assert.same({}, changed)
      assert.equals("negative", book:Status("ninjaboy"))
      assert.equals("new", book:Entries("ninjaboy")[1].comment)
    end)

    it("GB-dup: the same DATA twice changes nothing and logs once", function()
      local d = data(MIRELA, "Mirela", 0, 1, { entry("ninjaboy", "negative", 1) })
      book:Apply(G, d, "mirela")
      assert.same({}, book:Apply(G, d, "ivan"))
      assert.equals(1, #book:History("ninjaboy"))
    end)

    it("GB-self: nothing under the player's own id, and no entry about the player's own character", function()
      assert.is_nil(book:Apply(G, data(self.id, "Me", 0, 1, { entry("ninjaboy", "negative", 1) }), "me"))
      assert.is_nil(book:Status("ninjaboy"))
      assert.same({ ninjaboy = true }, book:Apply(G, data(MIRELA, "Mirela", 0, 2,
        { entry("me", "negative", 1), entry("ninjaboy", "negative", 2) }), "mirela"))
      assert.is_nil(book:Status("me"))
      assert.same({}, book:History("me"))
    end)

    it("GB-alts: nothing about any character of the player's account is kept, in either lane (review: alts)", function()
      self.alts = { myalt = true }
      assert.same({ ninjaboy = true }, book:Apply(G, data(MIRELA, "Mirela", 0, 3,
        { entry("myalt", "negative", 1), entry("ninjaboy", "negative", 2) }, { myalt = 3 }, "closed"), "mirela"))
      assert.is_nil(book:Status("myalt"))
      assert.same({}, book:Entries("myalt"))
      assert.same({}, book:History("myalt"))
      assert.equals(1, #book:Delta(G, MIRELA, "closed", 0).notes)
    end)

    it("GB-forget: Forget drops every entry, tombstone, line and ignored change about a key, in every guild", function()
      book:Apply(G, data(MIRELA, "Mirela", 0, 2, { entry("ninjaboy", "negative", 1), entry("other", "positive", 2) }), "mirela")
      book:Apply(G, data(IVAN, "Ivan", 0, 1, {}, { ninjaboy = 1 }, "closed"), "ivan")
      book:Apply(H, data(MIRELA, "Mirela", 0, 1, { entry("ninjaboy", "neutral", 1) }), "mirela")
      book:IgnoreChange("ninjaboy", book:History("ninjaboy")[1].sum)
      assert.equals(1, #book:IgnoredChanges())
      book:Forget("ninjaboy")
      assert.is_nil(book:Status("ninjaboy"))
      assert.same({}, book:History("ninjaboy"))
      assert.same({}, book:IgnoredChanges())
      assert.equals("positive", book:Status("other"))
      assert.equals(1, book:Count())
      local d = book:Delta(G, MIRELA, "open", 0)
      assert.equals(1, #d.notes)
      assert.equals("other", d.notes[1].key)
      assert.is_nil(book:Delta(G, IVAN, "closed", 0))
      -- one entry is left in all: a cap of 2 evicts nobody when one more comes
      GB.MAX_ENTRIES = 2
      book:Apply(G, data(TROLL, "Troll", 0, 1, { entry("third", "neutral", 1) }), "troll")
      assert.truthy(book:Authors(G)[MIRELA])
      book:Select(H)
      assert.same({}, book:History("ninjaboy"))
      assert.equals(0, book:Count())
    end)

    it("GB-member: a note about a guild member is kept (the closed lane carries it)", function()
      book:Apply(G, data(MIRELA, "Mirela", 0, 1, { entry("guildmate", "negative", 1) }, {}, "closed"), "mirela")
      assert.equals("negative", book:Status("guildmate"))
      assert.same({ [MIRELA] = { open = 0, closed = 1 } }, book:Digest(G))
    end)

    it("GB-chars: the deliverer joins the author's characters only when it is the named character", function()
      book:Apply(G, data(MIRELA, "Mirela", 0, 1, { entry("a", "negative", 1) }), "ivan")
      assert.same({}, book:Authors(G)[MIRELA].chars)
      book:Apply(G, data(MIRELA, "Mirela", 1, 2, { entry("b", "negative", 2) }), "mirela")
      assert.same({ mirela = true }, book:Authors(G)[MIRELA].chars)
      assert.equals("Mirela", book:Authors(G)[MIRELA].name)
    end)
  end)

  describe("Status and the index", function()
    it("agree gives that rating, a difference gives neutral, tombstones only give nil", function()
      book:Apply(G, data(MIRELA, "Mirela", 0, 1, { entry("ninjaboy", "negative", 1) }), "mirela")
      book:Apply(G, data(IVAN, "Ivan", 0, 1, { entry("ninjaboy", "negative", 1) }), "ivan")
      assert.equals("negative", book:Status("ninjaboy"))
      book:Apply(G, data(IVAN, "Ivan", 1, 2, { entry("ninjaboy", "positive", 2) }), "ivan")
      assert.equals("neutral", book:Status("ninjaboy"))
      book:Apply(G, data(IVAN, "Ivan", 2, 3, {}, { ninjaboy = 3 }), "ivan")
      assert.equals("negative", book:Status("ninjaboy"))
      book:Apply(G, data(MIRELA, "Mirela", 1, 2, {}, { ninjaboy = 2 }), "mirela")
      assert.is_nil(book:Status("ninjaboy"))
      assert.equals(0, book:Count())
      assert.same({}, book:Keys())
    end)

    it("reads only the selected guild, and Select rebuilds it", function()
      book:Apply(H, data(MIRELA, "Mirela", 0, 1, { entry("ninjaboy", "negative", 1) }), "mirela")
      assert.is_nil(book:Status("ninjaboy"))
      book:Select(H)
      assert.equals("negative", book:Status("ninjaboy"))
      assert.same({ "ninjaboy" }, book:Keys())
      book:Select(nil)
      assert.is_nil(book:Status("ninjaboy"))
      assert.equals(0, book:Count())
    end)

    it("Entries lists live entries newest first, with their authors", function()
      book:Apply(G, data(MIRELA, "Mirela", 0, 1, { entry("ninjaboy", "negative", 1) }), "mirela")
      book:Apply(G, data(IVAN, "Ivan", 0, 5, { entry("ninjaboy", "positive", 5) }), "ivan")
      local list = book:Entries("ninjaboy")
      assert.equals(2, #list)
      assert.equals(IVAN, list[1].author)
      assert.equals(MIRELA, list[2].author)
    end)

    it("GB-alloc: Status allocates nothing", function()
      for i = 1, 200 do
        book:Apply(G, data(MIRELA, "Mirela", i - 1, i, { entry("p" .. i, "negative", i) }), "mirela")
      end
      local keys = { "p1", "p100", "nobody", "p200" }
      local grown = alloc.grown(function()
        for _, k in ipairs(keys) do book:Status(k) end
      end)
      assert.is_true(grown < alloc.NONE, grown .. " KB")
    end)
  end)

  describe("lanes", function()
    it("GB-move: a note moving from the open lane to the closed one stays one live note, with no history", function()
      local e = entry("ninjaboy", "negative", 1, "ninja")
      book:Apply(G, data(MIRELA, "Mirela", 0, 1, { e }), "mirela")
      local moved = entry("ninjaboy", "negative", 1, "ninja")
      book:Apply(G, data(MIRELA, "Mirela", 0, 1, { moved }, {}, "closed"), "mirela")
      book:Apply(G, data(MIRELA, "Mirela", 1, 2, {}, { ninjaboy = 2 }), "mirela")
      assert.equals("negative", book:Status("ninjaboy"))
      assert.equals(1, #book:Entries("ninjaboy"))
      assert.equals(1, #book:History("ninjaboy"))
      assert.same({ [MIRELA] = { open = 2, closed = 1 } }, book:Digest(G))
    end)

    it("GB-delta: Delta gives one lane's entries and tombstones past from, without the excepted key", function()
      book:Apply(G, data(MIRELA, "Mirela", 0, 4, { entry("a", "negative", 1), entry("b", "positive", 3),
        entry("c", "neutral", 4) }, { d = 2 }), "mirela")
      book:Apply(G, data(MIRELA, "Mirela", 0, 1, { entry("m", "negative", 1) }, {}, "closed"), "mirela")
      local d = book:Delta(G, MIRELA, "open", 1)
      assert.equals(1, d.from)
      assert.equals(4, d.to)
      assert.equals("open", d.lane)
      assert.equals("Mirela", d.name)
      local keys = {}
      for _, e in ipairs(d.notes) do keys[#keys + 1] = e.key end
      table.sort(keys)
      assert.same({ "b", "c" }, keys)
      assert.same({ d = 2 }, d.gone)
      local x = book:Delta(G, MIRELA, "open", 0, "b")
      local xk = {}
      for _, e in ipairs(x.notes) do xk[#xk + 1] = e.key end
      table.sort(xk)
      assert.same({ "a", "c" }, xk)
      assert.equals(1, #book:Delta(G, MIRELA, "closed", 0).notes)
      assert.is_nil(book:Delta(G, MIRELA, "open", 4))
      assert.is_nil(book:Delta(G, IVAN, "open", 0))
    end)
  end)

  describe("history", function()
    it("GB-kinds: new, rating, note and removed, newest first, with the deliverer", function()
      book:Apply(G, data(MIRELA, "Mirela", 0, 1, { entry("ninjaboy", "negative", 1, "a") }), "mirela")
      clock = 1001
      book:Apply(G, data(MIRELA, "Mirela", 1, 2, { entry("ninjaboy", "positive", 2, "a") }), "ivan", "Ivan")
      clock = 1002
      book:Apply(G, data(MIRELA, "Mirela", 2, 3, { entry("ninjaboy", "positive", 3, "b") }), "ivan")
      clock = 1003
      book:Apply(G, data(MIRELA, "Mirela", 3, 4, {}, { ninjaboy = 4 }), "mirela")
      local lines = book:History("ninjaboy")
      local kinds, vias = {}, {}
      for i, l in ipairs(lines) do kinds[i], vias[i] = l.kind, l.via end
      assert.same({ "removed", "note", "rating", "new" }, kinds)
      assert.same({ "mirela", "ivan", "ivan", "mirela" }, vias)
      assert.equals(1003, lines[1].at)
      assert.equals("Ivan", lines[3].viaName)
      assert.equals(MIRELA, lines[2].author)
      assert.equals("Mirela", lines[2].name)
      assert.equals("b", lines[2].comment)
      assert.equals("positive", lines[2].status)
      assert.is_string(lines[2].sum)
    end)

    it("GB-cap-history: 50 lines per player, the newest kept", function()
      for i = 1, 55 do
        clock = 1000 + i
        book:Apply(G, data(MIRELA, "Mirela", i - 1, i, { entry("ninjaboy", "negative", i, "c" .. i) }), "mirela")
      end
      local lines = book:History("ninjaboy")
      assert.equals(50, #lines)
      assert.equals("c55", lines[1].comment)
      assert.equals("c6", lines[50].comment)
    end)
  end)

  describe("ignores", function()
    local function apply(author, name, from, to, e, via, gone)
      return book:Apply(G, data(author, name, from, to, e and { e } or {}, gone), via)
    end

    it("GB-ignore: an ignored change leaves the marker, stays once as a greyed line, and its copies are dropped", function()
      apply(MIRELA, "Mirela", 0, 1, entry("ninjaboy", "positive", 1, "forged"), "troll")
      local sum = book:History("ninjaboy")[1].sum
      book:IgnoreChange("ninjaboy", sum)
      assert.is_nil(book:Status("ninjaboy"))
      assert.same({}, book:Entries("ninjaboy"))
      local lines = book:History("ninjaboy")
      assert.equals(1, #lines)
      assert.is_true(lines[1].ignored)
      assert.same({}, apply(MIRELA, "Mirela", 1, 5, entry("ninjaboy", "positive", 5, "forged"), "other"))
      assert.equals(1, #book:History("ninjaboy"))
      assert.is_nil(book:Status("ninjaboy"))
    end)

    it("GB-heal: after an ignored change, different content from the true author passes and is logged", function()
      apply(MIRELA, "Mirela", 0, 1, entry("ninjaboy", "positive", 1, "forged"), "troll")
      book:IgnoreChange("ninjaboy", book:History("ninjaboy")[1].sum)
      apply(MIRELA, "Mirela", 1, 9, entry("ninjaboy", "negative", 9, "ninja"), "mirela")
      assert.equals("negative", book:Status("ninjaboy"))
      assert.equals(2, #book:History("ninjaboy"))
      apply(MIRELA, "Mirela", 9, 12, entry("ninjaboy", "positive", 12, "forged"), "troll")
      assert.equals("negative", book:Status("ninjaboy"))
      assert.equals(2, #book:History("ninjaboy"))
    end)

    it("GB-hidden-relay: an ignored change is still relayed by Delta (ignoring hides it only for you)", function()
      apply(MIRELA, "Mirela", 0, 1, entry("ninjaboy", "positive", 1, "x"), "troll")
      book:IgnoreChange("ninjaboy", book:History("ninjaboy")[1].sum)
      local d = book:Delta(G, MIRELA, "open", 0)
      assert.equals(1, #d.notes)
      assert.is_nil(d.notes[1].hidden)
    end)

    it("GB-undo: Undo brings the change back, but never over a newer entry", function()
      apply(MIRELA, "Mirela", 0, 1, entry("ninjaboy", "positive", 1, "x"), "troll")
      local sum = book:History("ninjaboy")[1].sum
      book:IgnoreChange("ninjaboy", sum)
      book:UndoChange(sum)
      assert.equals("positive", book:Status("ninjaboy"))
      assert.is_nil(book:History("ninjaboy")[1].ignored)
      assert.same({}, book:IgnoredChanges())
      book:IgnoreChange("ninjaboy", sum)
      apply(MIRELA, "Mirela", 1, 2, entry("ninjaboy", "negative", 2, "y"), "mirela")
      book:UndoChange(sum)
      assert.equals("negative", book:Status("ninjaboy"))
      assert.equals("y", book:Entries("ninjaboy")[1].comment)
    end)

    it("GB-undo-copy: Undo restores the kept copy when the entry is gone from the book", function()
      apply(MIRELA, "Mirela", 0, 1, entry("ninjaboy", "positive", 1, "x", { class = "WARRIOR" }), "troll")
      local sum = book:History("ninjaboy")[1].sum
      book:IgnoreChange("ninjaboy", sum)
      book:DropAuthor(G, MIRELA)
      book:UndoChange(sum)
      assert.equals("positive", book:Status("ninjaboy"))
      assert.equals("WARRIOR", book:Entries("ninjaboy")[1].class)
    end)

    it("GB-ignored-list: ignored changes are listed newest first, with author, player and rating", function()
      apply(MIRELA, "Mirela", 0, 1, entry("ninjaboy", "positive", 1), "troll")
      apply(IVAN, "Ivan", 0, 1, entry("goodguy", "negative", 1), "ivan")
      clock = 1010
      book:IgnoreChange("ninjaboy", book:History("ninjaboy")[1].sum)
      clock = 1020
      book:IgnoreChange("goodguy", book:History("goodguy")[1].sum)
      local list = book:IgnoredChanges()
      assert.equals(2, #list)
      assert.equals("goodguy", list[1].key)
      assert.equals("Ivan", list[1].name)
      assert.equals("Goodguy", list[1].player)
      assert.equals("negative", list[1].status)
      assert.equals(1020, list[1].at)
      assert.equals("ninjaboy", list[2].key)
    end)

    it("GB-ignore-cap: 5000 ignored changes at most, the oldest lapse", function()
      for i = 1, 5001 do
        clock = 2000 + i
        book:IgnoreChange("k", ("%016x"):format(i))
      end
      assert.equals(5000, count(sections.ignored.changes))
      assert.is_nil(sections.ignored.changes[("%016x"):format(1)])
    end)

    it("GB-member-author: ignoring a member drops what they wrote and takes nothing new from them", function()
      apply(MIRELA, "Mirela", 0, 1, entry("ninjaboy", "negative", 1), "mirela")
      apply(IVAN, "Ivan", 0, 1, entry("goodguy", "positive", 1), "ivan")
      book:IgnoreMember("mirela", "Mirela")
      assert.is_nil(book:Status("ninjaboy"))
      assert.same({}, book:History("ninjaboy"))
      assert.is_nil(apply(MIRELA, "Mirela", 0, 2, entry("x", "negative", 2), "ivan"))
      assert.is_nil(apply(TROLL, "Mirela", 0, 1, entry("y", "negative", 1), "troll"))
      assert.is_nil(apply(TROLL, "Troll", 0, 1, entry("y", "negative", 1), "mirela"))
      assert.equals("positive", book:Status("goodguy"))
      assert.same({ { key = "mirela", name = "Mirela" } }, book:IgnoredMembers())
    end)

    it("GB-member-via: ignoring a deliverer drops what they brought and lowers the counter so it is asked again", function()
      apply(MIRELA, "Mirela", 0, 3, entry("a", "negative", 1), "mirela")
      apply(MIRELA, "Mirela", 3, 4, entry("b", "negative", 4), "troll")
      apply(MIRELA, "Mirela", 4, 6, entry("c", "negative", 6), "mirela")
      book:IgnoreMember("troll", "Troll")
      assert.is_nil(book:Status("b"))
      assert.equals("negative", book:Status("a"))
      assert.equals("negative", book:Status("c"))
      assert.same({ [MIRELA] = { open = 3, closed = 0 } }, book:Digest(G))
      assert.is_nil(apply(IVAN, "Ivan", 0, 1, entry("d", "negative", 1), "troll"))
    end)

    it("GB-unignore: Stop ignoring takes the member's notes again", function()
      apply(MIRELA, "Mirela", 0, 1, entry("ninjaboy", "negative", 1), "mirela")
      book:IgnoreMember("mirela", "Mirela")
      book:Unignore("mirela")
      assert.same({}, book:IgnoredMembers())
      assert.same({}, sections.ignored.ids)
      apply(MIRELA, "Mirela", 0, 1, entry("ninjaboy", "negative", 1), "ivan")
      assert.equals("negative", book:Status("ninjaboy"))
    end)
  end)

  describe("authors, caps, clearing", function()
    it("DropAuthor removes an author's notes from the index", function()
      book:Apply(G, data(MIRELA, "Mirela", 0, 1, { entry("ninjaboy", "negative", 1) }), "mirela")
      book:DropAuthor(G, MIRELA)
      assert.is_nil(book:Status("ninjaboy"))
      assert.same({}, book:Digest(G))
    end)

    it("GB-cap-authors: a 61st author evicts the one seen longest ago", function()
      for i = 1, 61 do
        clock = 1000 + i
        book:Apply(G, data(("a%07d"):format(i):gsub("%d", function(d) return string.char(97 + d) end), "A" .. i, 0, 1,
          { entry("p" .. i, "negative", 1) }), "x" .. i)
      end
      assert.equals(60, count(book:Authors(G)))
      assert.is_nil(book:Status("p1"))
      assert.equals("negative", book:Status("p61"))
    end)

    it("GB-cap-entries: past 20 000 entries in all, the author seen longest ago goes whole", function()
      local notes = {}
      for i = 1, 10000 do notes[i] = entry("p" .. i, "negative", i) end
      clock = 1001
      book:Apply(G, data(MIRELA, "Mirela", 0, 10000, notes), "mirela")
      local more = {}
      for i = 1, 10000 do more[i] = entry("q" .. i, "positive", i) end
      clock = 1002
      book:Apply(H, data(IVAN, "Ivan", 0, 10000, more), "ivan")
      assert.equals("negative", book:Status("p1"))
      clock = 1003
      book:Apply(G, data(TROLL, "Troll", 0, 1, { entry("r1", "neutral", 1) }), "troll")
      assert.is_nil(book:Status("p1"))
      assert.is_nil(book:Authors(G)[MIRELA])
      assert.equals("neutral", book:Status("r1"))
    end)

    it("Clear empties the guilds and history, in place, and keeps the ignores", function()
      local guilds, history = sections.guilds, sections.history
      book:Apply(G, data(MIRELA, "Mirela", 0, 1, { entry("ninjaboy", "negative", 1) }), "mirela")
      book:IgnoreMember("troll", "Troll")
      book:Clear()
      assert.is_true(rawequal(guilds, sections.guilds))
      assert.same({}, sections.guilds)
      assert.same({}, history)
      assert.is_nil(book:Status("ninjaboy"))
      assert.same({ { key = "troll", name = "Troll" } }, book:IgnoredMembers())
    end)

    it("a new book over stored sections indexes them", function()
      book:Apply(G, data(MIRELA, "Mirela", 0, 1, { entry("ninjaboy", "negative", 1) }), "mirela")
      local again = GB.New(sections, { now = function() return clock end, selfId = function() return nil end,
        isSelf = function() return false end, key = function(n) return n:lower() end })
      again:Select(G)
      assert.equals("negative", again:Status("ninjaboy"))
    end)
  end)
end)
