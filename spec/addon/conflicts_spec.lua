-- Conflicts (UI/Conflicts.lua, TASK-053; share-notes design; the owner, 2026-12-09): a player the
-- codex has whom a source (an addon's import, or a shared list) rates worse is the player's to
-- decide, one page at a time. A page: the name, "You:" and the source's line (the status icon, the
-- rating word and the comment), the choices Rating and Note, each Keep mine (the default) or Take
-- theirs, then Next ("Done" on the last page) and Skip all. Next writes only what was taken.
local ui = require("spec.helpers.ui")

local SHAMAN = { 0, 0x70 / 255, 0xdd / 255 }

describe("Conflicts", function()
  local ns, env, fake, clock

  local function stored(status, comment, class)
    return { name = "Thrall-ArgentDawn", status = status, comment = comment, class = class, created = 5, updated = 6,
      source = "codex" }
  end
  local function boot(notes)
    clock = 1000
    ns, env, fake = ui.load({ client = "retail", globals = { time = function() return clock end },
      db = { version = 3, client = "retail", notes = notes or {}, settings = { introSeen = true, newsSeen = "9.9.9" } } })
  end
  local function conflict(key, name, mine, theirs)
    return { key = key, name = name, mine = mine, theirs = theirs }
  end
  local THREE = {
    conflict("thrall-argentdawn", "Thrall-ArgentDawn", { status = "positive", comment = "Healed us well." },
      { status = "negative", comment = "Ninja-looted." }),
    conflict("jaina-argentdawn", "Jaina-ArgentDawn", { status = "neutral", comment = "Ok." },
      { status = "negative", comment = "Left early." }),
    conflict("anduin-argentdawn", "Anduin-ArgentDawn", { status = "positive", comment = "Great." },
      { status = "neutral", comment = "Meh." }),
  }
  local function three()
    boot({
      ["thrall-argentdawn"] = stored("positive", "Healed us well.", "SHAMAN"),
      ["jaina-argentdawn"] = stored("neutral", "Ok."),
      ["anduin-argentdawn"] = stored("positive", "Great."),
    })
  end
  local function card() return env.PlayerCodexConflicts end
  local function rgb(fs) return { fs:GetTextColor() } end
  local function near(want, got) for i = 1, 3 do assert.is_true(math.abs(want[i] - got[i]) < 1e-6) end end

  describe("CF-page", function()
    it("shows the first conflict: counter, name, both lines and the choices on Keep mine", function()
      three()
      assert.is_true(ns.Conflicts.Show(THREE, "Mirelle"))
      local c = card()
      assert.is_true(c:IsShown())
      assert.equals("1 / 3", c.Counter:GetText())
      assert.equals("Thrall-ArgentDawn", c.Name:GetText())
      near(SHAMAN, rgb(c.Name))
      assert.equals("You:", c.Mine.Label:GetText())
      assert.equals("Positive", c.Mine.Word:GetText())
      assert.equals("Healed us well.", c.Mine.Comment:GetText())
      assert.equals("Mirelle:", c.Theirs.Label:GetText())
      assert.equals("Negative", c.Theirs.Word:GetText())
      assert.equals("Ninja-looted.", c.Theirs.Comment:GetText())
      assert.equals("Rating", c.RatingLabel:GetText())
      assert.equals("Note", c.NoteLabel:GetText())
      assert.is_true(c.RatingMine:GetChecked())
      assert.is_false(c.RatingTheirs:GetChecked())
      assert.is_true(c.NoteMine:GetChecked())
      assert.is_false(c.NoteTheirs:GetChecked())
      assert.equals("Keep mine", c.RatingMine.text:GetText())
      assert.equals("Take theirs", c.RatingTheirs.text:GetText())
      assert.equals("Next", c.NextButton:GetText())
      assert.equals("Skip all", c.SkipButton:GetText())
    end)

    it("names an unknown class in white, and cuts a long comment at two lines", function()
      three()
      local long = { conflict("jaina-argentdawn", "Jaina-ArgentDawn", { status = "neutral", comment = ("Word "):rep(200) },
        { status = "negative", comment = "x" }) }
      ns.Conflicts.Show(long, "Mirelle")
      near({ 1, 1, 1 }, rgb(card().Name))
      assert.equals(2, fake.textLayout(card().Mine.Comment).lines)
      assert.is_true(fake.textLayout(card().Mine.Comment).truncated)
    end)

    it("shows nothing for no conflicts", function()
      three()
      assert.is_false(ns.Conflicts.Show({}, "Mirelle"))
      assert.is_false(ns.Conflicts.Show(nil, "Mirelle"))
      assert.is_nil(card())
    end)
  end)

  describe("CF-next", function()
    it("writes only what was taken, page by page, and closes after Done", function()
      three()
      ns.Conflicts.Show(THREE, "Mirelle")
      local c = card()
      clock = 2000
      fake.click(c.RatingTheirs) -- page 1: take the rating, keep my note
      assert.is_true(c.RatingTheirs:GetChecked())
      assert.is_false(c.RatingMine:GetChecked())
      fake.click(c.NextButton)
      local thrall = ns.Store.Get("thrall-argentdawn")
      assert.equals("negative", thrall.status)
      assert.equals("Healed us well.", thrall.comment)
      assert.equals("2 / 3", c.Counter:GetText())
      assert.is_true(c.RatingMine:GetChecked()) -- each page starts on Keep mine
      fake.click(c.NextButton) -- page 2: keep both
      assert.equals(6, ns.Store.Get("jaina-argentdawn").updated)
      assert.equals("Done", c.NextButton:GetText())
      fake.click(c.NoteTheirs) -- page 3: take the note only
      fake.click(c.NextButton)
      local anduin = ns.Store.Get("anduin-argentdawn")
      assert.equals("positive", anduin.status)
      assert.equals("Meh.", anduin.comment)
      assert.is_false(c:IsShown())
    end)
  end)

  describe("CF-skip", function()
    for _, way in ipairs({ "Skip all", "the close button", "Escape" }) do
      it("closes with " .. way .. " and saves nothing more", function()
        three()
        ns.Conflicts.Show(THREE, "Mirelle")
        fake.click(card().RatingTheirs)
        if way == "Skip all" then fake.click(card().SkipButton)
        elseif way == "the close button" then fake.click(card().CloseButton)
        else assert.equals("window", fake.escape()) end
        assert.is_false(card():IsShown())
        assert.equals("positive", ns.Store.Get("thrall-argentdawn").status)
      end)
    end
  end)

  describe("CF-stale", function()
    it("never writes a page's old value back over a change made meanwhile", function()
      three()
      ns.Conflicts.Show(THREE, "Mirelle")
      ns.Store.Save("thrall-argentdawn", { comment = "Changed in the note window." })
      fake.click(card().RatingTheirs)
      fake.click(card().NextButton)
      local thrall = ns.Store.Get("thrall-argentdawn")
      assert.equals("negative", thrall.status)
      assert.equals("Changed in the note window.", thrall.comment)
    end)

    it("saves nothing for a player deleted meanwhile", function()
      three()
      ns.Conflicts.Show(THREE, "Mirelle")
      ns.Store.Delete("thrall-argentdawn")
      fake.click(card().RatingTheirs)
      fake.click(card().NextButton)
      assert.is_nil(ns.Store.Get("thrall-argentdawn"))
    end)
  end)

  describe("CF-move", function()
    it("opens at the top centre first, then where it was dragged", function()
      three()
      ns.Conflicts.Show(THREE, "Mirelle")
      assert.same({ "TOP", env.UIParent, "TOP", 0, -250 }, { card():GetPoint(1) })
      fake.drag(card(), 40, -10)
      assert.same({ point = "TOP", relativePoint = "TOP", x = 40, y = -260 }, ns.Store.Setting("windows").Conflicts)
    end)
  end)
end)
