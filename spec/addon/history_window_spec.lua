-- HistoryWindow (UI/HistoryWindow.lua, TASK-058; guild-sync design "History and Ignore"): every guild change
-- that reached the player about one character, newest first, who wrote it and who brought it; Ignore a
-- change (by its checksum) or everything from a member, and Undo. A real GuildBook, with GuildSync reported on.
local ui = require("spec.helpers.ui")

local NOW, DAY = 1795953600, 86400
local KEY = "ninja boy"

describe("HistoryWindow", function()
  local ns, env, fake, book, clock

  local function entry(status, counter, comment)
    return { key = KEY, name = "Ninja Boy", status = status, comment = comment or "", counter = counter,
      edited = NOW - DAY, class = "WARRIOR", race = "Orc", level = 60 }
  end
  local function apply(author, name, from, to, e, via, viaName)
    return book:Apply("G", { author = author, name = name, lane = "open", from = from, to = to, notes = { e }, gone = {} },
      via, viaName)
  end

  before_each(function()
    clock = NOW
    ns, env, fake = ui.load({ db = { version = 4, client = "forever", notes = {} },
      globals = { time = function() return clock end } })
    book = ns.GuildBook.New({ guilds = {}, history = {}, ignored = ns.Store.Section("ignored") }, {
      now = function() return clock end, selfId = function() return nil end, isSelf = function() return false end,
      key = ns.Names.Key })
    book:Select("G")
    ui.spy(ns.GuildSync, "Enabled", function() return true end)
    ui.spy(ns.GuildSync, "Book", function() return book end)
    ns.Rating.SetGuild(book)
    clock = NOW - 3 * DAY
    apply("abcdefgh", "Mirela", 0, 1, entry("negative", 1, "ninja na Onyxiji"), "mirela", "Mirela")
    clock = NOW - 2 * DAY
    apply("qwertyui", "Ivan", 0, 1, entry("positive", 1, "ok tank"), "ivan", "Ivan")
    clock = NOW - DAY
    apply("abcdefgh", "Mirela", 1, 2, entry("negative", 2, "ninja na Onyxiji, opet"), "troll", "Troll")
    clock = NOW
  end)

  local function frame() return env.PlayerCodexHistoryWindow end
  local function lines() return frame().ScrollBox:GetFrames() end
  local function plain(t) return ((t or ""):gsub("|T[^|]*|t", ""):gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")) end
  local function popup()
    local shown = fake.shownPopups()
    return shown[#shown]
  end
  local function menuItems()
    local root = fake.contextMenus[#fake.contextMenus].root
    local out = {}
    for _, e in root:EnumerateElementDescriptions() do out[#out + 1] = e end
    return out
  end

  it("HW-open: the name, the details, the guild's rating and every change, newest first", function()
    ns.HistoryWindow.Open(KEY)
    local f = frame()
    assert.is_true(f:IsShown())
    assert.equals("PortraitFrameTemplate", f.template)
    assert.equals(340, f:GetWidth())
    assert.equals("Ninja Boy", f.Name:GetText())
    assert.truthy(f.Details:GetText():find("Orc", 1, true))
    assert.equals("Your guild: Neutral (they disagree)", plain(f.Rating:GetText()))
    local l = lines()
    assert.equals(3, #l)
    assert.truthy(plain(l[1].Head:GetText()):find("Mirela", 1, true))
    assert.truthy(plain(l[1].Head:GetText()):find("changed the note", 1, true))
    assert.truthy(plain(l[1].Body:GetText()):find("ninja na Onyxiji, opet", 1, true))
    assert.equals("· brought by Troll", l[1].Via:GetText())
    assert.truthy(plain(l[2].Head:GetText()):find("Ivan", 1, true))
    assert.truthy(plain(l[2].Head:GetText()):find("new note", 1, true))
    assert.equals("", l[2].Via:GetText())
    assert.truthy(plain(l[3].Body:GetText()):find("ninja na Onyxiji", 1, true))
  end)

  it("HW-agree: one rating when the guild agrees", function()
    apply("qwertyui", "Ivan", 1, 2, entry("negative", 2, "ok tank, ali ninja"), "ivan", "Ivan")
    ns.GuildSync.Changed(nil)
    ns.HistoryWindow.Open(KEY)
    assert.equals("Your guild: Negative", plain(frame().Rating:GetText()))
  end)

  it("HW-ignore: Ignore this change greys the line, says Ignored, and its button reads Undo", function()
    ns.HistoryWindow.Open(KEY)
    local line = lines()[1]
    fake.hover(line)
    assert.is_true(line.Ignore:IsShown())
    assert.equals("Ignore", line.Ignore:GetText())
    fake.click(line.Ignore)
    local items = menuItems()
    assert.equals("Ignore this change", items[1].text)
    assert.equals("Ignore everything from Troll", items[2].text)
    fake.clickMenu(items[1])
    fake.flush()
    line = lines()[1]
    assert.truthy(plain(line.Head:GetText()):find("Ignored", 1, true))
    fake.hover(line)
    assert.equals("Undo", line.Ignore:GetText())
    assert.equals("positive", book:Status(KEY)) -- Mirela's ignored, Ivan's left
    -- the same change, brought again by someone else, is dropped and never logged
    apply("abcdefgh", "Mirela", 2, 5, entry("negative", 5, "ninja na Onyxiji, opet"), "other", "Other")
    assert.equals(3, #book:History(KEY))
    fake.click(line.Ignore)
    fake.flush()
    assert.equals("neutral", book:Status(KEY))
    assert.is_nil(plain(lines()[1].Head:GetText()):find("Ignored", 1, true))
  end)

  it("HW-member: Ignore everything from the deliverer asks, then their changes go", function()
    ns.HistoryWindow.Open(KEY)
    fake.hover(lines()[1])
    fake.click(lines()[1].Ignore)
    fake.clickMenu(menuItems()[2])
    local p = popup()
    assert.equals("Ignore everything Troll writes or brings? You can undo this in Settings.", p.text1)
    fake.clickPopup(p, 1)
    fake.flush()
    assert.equals(2, #lines())
    assert.same({ { key = "troll", name = "Troll" } }, book:IgnoredMembers())
  end)

  it("HW-author: on a line its author brought, the member to ignore is the author", function()
    ns.HistoryWindow.Open(KEY)
    fake.hover(lines()[2])
    fake.click(lines()[2].Ignore)
    assert.equals("Ignore everything from Ivan", menuItems()[2].text)
  end)

  it("HW-note: the button writes your own note (details from the newest guild note), or opens it", function()
    ns.HistoryWindow.Open(KEY)
    local b = frame().NoteButton
    assert.equals("Write your own note", b:GetText())
    fake.click(b)
    assert.is_true(ns.NoteWindow.IsShown())
    assert.equals("Ninja Boy", env.PlayerCodexNoteWindow.Name:GetText())
    ns.NoteWindow.Close()
    ns.Store.Save(KEY, { name = "Ninja Boy", status = "negative" })
    ns.HistoryWindow.Open(KEY)
    assert.equals("Your note", b:GetText())
  end)

  it("HW-close: Esc closes it; it closes itself when its player has no history left", function()
    ns.HistoryWindow.Open(KEY)
    fake.escape()
    assert.is_false(frame():IsShown())
    ns.HistoryWindow.Open(KEY)
    book:Clear()
    ns.GuildSync.Changed(nil)
    fake.flush()
    assert.is_false(frame():IsShown())
  end)

  it("HW-quiet: nothing printed, no error", function()
    ns.HistoryWindow.Open(KEY)
    assert.same({}, ns.Guard.Errors())
  end)
end)
