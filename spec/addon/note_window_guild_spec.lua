-- NoteWindow's guild tab (UI/NoteWindow.lua; 1.5.0, TASK-058; docs/superpowers/specs/2026-12-28-report-rate-guild-tab-
-- design.md "3. Guild notes in Codex Note"; the owner, 2026-12-28: "mozes li dodati to pls kao tabovi kod lika? 'my notes'
-- i 'guild notes'", then "oke moze" to tabs). While Guild sync runs and the guild has notes about the player, the note
-- window has Blizzard's tabs under it: My note (the note as before) and Guild notes (N), which lists every guild note,
-- whole, and opens the History window. A real GuildBook, with GuildSync reported on.
local layout = require("spec.helpers.layout")
local ui = require("spec.helpers.ui")

local NOW, DAY = 1795953600, 86400
local KEY = "ninja boy"

describe("NoteWindow guild tab", function()
  local ns, env, fake, book, clock, enabled, Names

  local function entry(status, counter, comment, key)
    return { key = key or KEY, name = "Ninja Boy", status = status, comment = comment or "", counter = counter,
      edited = clock, class = "WARRIOR", race = "Orc", level = 60 }
  end
  local function apply(author, name, from, to, e)
    return book:Apply("G", { author = author, name = name, lane = "open", from = from, to = to, notes = { e }, gone = {} },
      Names.Key(name), name)
  end

  before_each(function()
    clock = NOW
    enabled = true
    ns, env, fake = ui.load({ db = { version = 4, client = "forever", notes = {} },
      globals = { time = function() return clock end } })
    Names = ns.Names
    book = ns.GuildBook.New({ guilds = {}, history = {}, ignored = ns.Store.Section("ignored") }, {
      now = function() return clock end, selfId = function() return nil end, isSelf = function() return false end,
      key = ns.Names.Key })
    book:Select("G")
    ui.spy(ns.GuildSync, "Enabled", function() return enabled end)
    ui.spy(ns.GuildSync, "Book", function() return book end)
    ns.Rating.SetGuild(book)
    clock = NOW - 2 * DAY
    apply("qwertyui", "Ivan Kovac", 0, 1, entry("positive", 1, "ok tank"))
    clock = NOW - DAY
    apply("abcdefgh", "Mirela Dawnmist", 0, 1, entry("negative", 1, "ninja na Onyxiji"))
    clock = NOW
  end)

  local function win() return env.PlayerCodexNoteWindow end
  local function tabs() return win().Tabs end
  local function plain(t) return ((t or ""):gsub("|T[^|]*|t", ""):gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")) end
  local function rows()
    local out = {}
    for _, r in ipairs(win().GuildRows) do if r:IsShown() then out[#out + 1] = r end end
    return out
  end
  local function onMine()
    assert.equals(1, env.PanelTemplates_GetSelectedTab(win()))
    for _, w in ipairs({ win().SaveButton, win().CancelButton, win().Inset, win().Statuses[1] }) do
      assert.is_true(w:IsShown())
    end
    assert.is_false(win().GuildPanel:IsShown())
    assert.is_false(win().HistoryButton:IsShown())
  end
  local function onGuild()
    assert.equals(2, env.PanelTemplates_GetSelectedTab(win()))
    for _, w in ipairs({ win().SaveButton, win().CancelButton, win().DeleteButton, win().Inset, win().ShareTick,
      win().Statuses[1], win().Dates }) do
      assert.is_false(w:IsShown())
    end
    assert.is_true(win().GuildPanel:IsShown())
    assert.is_true(win().HistoryButton:IsShown())
  end
  local function guildTab() fake.click(tabs()[2]) end

  it("NG-tabs: My note and Guild notes (2) under the window, My note chosen", function()
    assert.is_true(ns.NoteWindow.Open(KEY))
    assert.is_true(tabs()[1]:IsShown())
    assert.is_true(tabs()[2]:IsShown())
    assert.equals("PanelTabButtonTemplate", tabs()[1].template)
    assert.equals("My note", tabs()[1]:GetText())
    assert.equals("Guild notes (2)", tabs()[2]:GetText())
    local p, rel, rp, x, y = tabs()[1]:GetPoint(1)
    assert.same({ "TOPLEFT", win(), "BOTTOMLEFT", 11, 2 }, { p, rel, rp, x, y })
    p, rel, rp, x, y = tabs()[2]:GetPoint(1)
    assert.same({ "TOPLEFT", tabs()[1], "TOPRIGHT", 3, 0 }, { p, rel, rp, x, y })
    onMine()
  end)

  it("NG-none: no tabs while Guild sync is off, for a player the guild has no note on, a new note by name, the tour", function()
    enabled = false
    ns.NoteWindow.Open(KEY)
    assert.is_false(tabs()[1]:IsShown())
    assert.is_false(tabs()[2]:IsShown())
    assert.is_false(win().GuildPanel:IsShown())
    enabled = true
    ns.NoteWindow.Close()
    ns.NoteWindow.Open("someone else")
    assert.is_false(tabs()[1]:IsShown())
    ns.NoteWindow.Close()
    ns.NoteWindow.OpenNew()
    assert.is_false(tabs()[1]:IsShown())
    ns.NoteWindow.Close()
    ns.NoteWindow.Open(KEY, { practice = true })
    assert.is_false(tabs()[1]:IsShown())
    ns.NoteWindow.Close()
    ns.NoteWindow.Open(KEY)
    assert.is_true(tabs()[2]:IsShown())
  end)

  it("NG-guild: the Guild notes tab lists every guild note, newest first, and hides the note's controls", function()
    ns.NoteWindow.Open(KEY)
    guildTab()
    onGuild()
    local r = rows()
    assert.equals(2, #r)
    assert.equals(plain(ns.Marker.TooltipLabel("negative")) .. "  Mirela Dawnmist \194\183 " .. ns.Format.Date(NOW - DAY, NOW),
      plain(r[1].Head:GetText()))
    assert.equals("ninja na Onyxiji", r[1].Body:GetText())
    assert.truthy(plain(r[2].Head:GetText()):find("Ivan Kovac", 1, true))
    assert.equals("ok tank", r[2].Body:GetText())
    assert.is_false(win().Field:GetEditBox():HasFocus())
    assert.same({}, layout.apart(fake, { r[1].Head, r[1].Body, r[2].Head, r[2].Body }))
  end)

  it("NG-whole: a long comment shows whole, wrapping, the next note under it", function()
    local long = ("rolled need on every BoE in UBRS and left "):rep(12)
    apply("qwertyui", "Ivan Kovac", 1, 2, entry("positive", 2, long))
    ns.NoteWindow.Open(KEY)
    guildTab()
    local r = rows()
    local body = r[1].Body
    assert.equals(ns.Util.trim(long), body:GetText())
    local lay = fake.textLayout(body)
    assert.is_true(lay.lines > 3)
    assert.is_false(lay.truncated)
    assert.same({}, layout.apart(fake, { r[1].Body, r[2].Head }))
    assert.is_true(win().GuildChild:GetHeight() >= body:GetStringHeight())
  end)

  it("NG-layout: the list inside the window, the rows in the scroll frame's column, History… apart from the list", function()
    apply("qwertyui", "Ivan Kovac", 1, 2, entry("positive", 2, ("a very long comment "):rep(40)))
    ns.NoteWindow.Open(KEY)
    guildTab()
    assert.same({}, layout.inside(fake, win()))
    local sl, _, sr = fake.rect(win().GuildScroll)
    for _, r in ipairs(rows()) do
      local l, _, rr = fake.rect(r.Head)
      assert.is_true(l >= sl - 1e-6 and rr <= sr + 1e-6)
    end
    assert.same({}, layout.apart(fake, { win().GuildPanel, win().HistoryButton }))
  end)

  it("NG-blank: a note with no comment shows its head alone", function()
    apply("zxcvbnma", "Ana Lis", 0, 1, entry("neutral", 1, ""))
    ns.NoteWindow.Open(KEY)
    assert.equals("Guild notes (3)", tabs()[2]:GetText())
    guildTab()
    local r = rows()
    assert.equals(3, #r)
    assert.truthy(plain(r[1].Head:GetText()):find("Ana Lis", 1, true))
    assert.is_false(r[1].Body:IsShown())
  end)

  it("NG-history: History… opens the History window for the player", function()
    ns.NoteWindow.Open(KEY)
    guildTab()
    assert.equals("History…", win().HistoryButton:GetText())
    local p, rel, rp, x, y = win().HistoryButton:GetPoint(1)
    assert.same({ "BOTTOMRIGHT", win(), "BOTTOMRIGHT", -12, 10 }, { p, rel, rp, x, y })
    fake.click(win().HistoryButton)
    assert.is_true(env.PlayerCodexHistoryWindow:IsShown())
    assert.equals("Ninja Boy", env.PlayerCodexHistoryWindow.Name:GetText())
  end)

  it("NG-back: My note comes back with what was typed, focused, and saves it", function()
    ns.NoteWindow.Open(KEY)
    fake.type(win().Field:GetEditBox(), "good healer")
    guildTab()
    fake.click(tabs()[1])
    onMine()
    assert.equals("good healer", win().Field:GetText())
    assert.is_true(win().Field:GetEditBox():HasFocus())
    fake.click(win().SaveButton)
    assert.equals("good healer", ns.Store.Get(KEY).comment)
  end)

  it("NG-unsaved: with unsaved changes, the close button on the Guild tab asks first", function()
    ns.NoteWindow.Open(KEY)
    fake.type(win().Field:GetEditBox(), "good healer")
    guildTab()
    fake.click(win().CloseButton)
    assert.is_true(win():IsShown())
    assert.equals(1, #fake.shownPopups())
  end)

  it("NG-reopen: each Open starts on My note", function()
    ns.NoteWindow.Open(KEY)
    guildTab()
    ns.NoteWindow.Close()
    ns.NoteWindow.Open(KEY)
    onMine()
  end)

  it("NG-live: a guild change redraws the count and the list; with none left the tabs go, back on My note", function()
    ns.NoteWindow.Open(KEY)
    guildTab()
    apply("zxcvbnma", "Ana Lis", 0, 1, entry("neutral", 1, "ok"))
    ns.GuildSync.Changed({ [KEY] = true })
    fake.flush()
    assert.equals("Guild notes (3)", tabs()[2]:GetText())
    assert.equals(3, #rows())
    book:IgnoreMember("ivan kovac", "Ivan Kovac")
    book:IgnoreMember("mirela dawnmist", "Mirela Dawnmist")
    book:IgnoreMember("ana lis", "Ana Lis")
    ns.Rating.Invalidate(nil)
    ns.GuildSync.Changed(nil)
    fake.flush()
    assert.is_false(tabs()[1]:IsShown())
    assert.is_false(tabs()[2]:IsShown())
    assert.is_false(win().GuildPanel:IsShown())
    assert.is_true(win().SaveButton:IsShown())
  end)

  it("NG-other: a change about another player leaves the window as it is", function()
    ns.NoteWindow.Open(KEY)
    guildTab()
    apply("zxcvbnma", "Ana Lis", 0, 1, entry("neutral", 1, "ok", "someone else"))
    ns.GuildSync.Changed({ ["someone else"] = true })
    fake.flush()
    assert.equals("Guild notes (2)", tabs()[2]:GetText())
    onGuild()
  end)
end)
