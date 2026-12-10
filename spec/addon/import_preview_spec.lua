-- ImportPreview (UI/ImportPreview.lua, TASK-054, 1.3.1; design 2026-12-10-import-preview; the owner,
-- 2026-12-10: "molim te da kod importa - "view" button fakat prikaze listu novih zapisa koji ce ici. a
-- na tom ekranu sa svim zapisima da ima "import" ili "cancel""): the import preview, for a shared
-- list and an addon's import, is a window listing each note that will be imported, under the summary
-- the popup had, with Cancel then Import. Cancel, the close button and Esc import nothing; a second
-- Show replaces the first, whose plan is dropped unimported.
local ui = require("spec.helpers.ui")
local alloc = require("spec.helpers.alloc")
local design = require("spec.helpers.design")

local MEDIA = "Interface\\AddOns\\PlayerCodex\\Media\\Status-"
local NO_SURNAME = "|cffa39b8f(no surname)|r"
local function byte(x) return math.floor(x * 255 + 0.5) end
local function textColor(fs) local r, g, b = fs:GetTextColor() return { byte(r), byte(g), byte(b) } end
local function token(name) return { design.bytes(design.color(name)) } end

describe("ImportPreview", function()
  local ns, env, fake

  local function boot(client, notes, settings)
    client = client or "retail"
    local s = { introSeen = true, newsSeen = "9.9.9" }
    for k, v in pairs(settings or {}) do s[k] = v end
    ns, env, fake = ui.load({ client = client, globals = { time = function() return 1000 end },
      db = { version = 3, client = client, notes = notes or {}, settings = s } })
  end
  local function frame() return env.PlayerCodexImportPreview end
  local function rows() return frame().ScrollBox:GetFrames() end
  local function plan(list) return ns.Import.Plan(list, nil, ns.Store) end
  local function row(name, status, comment, class)
    return { name = name, status = status, comment = comment, details = class and { class = class } or nil }
  end
  local THREE = {
    row("Thrall-Kazzak", "positive", "Great tank", "SHAMAN"),
    row("Jaina-Kazzak", "negative", "line one\nline two"),
    row("Rexxar-Kazzak", "neutral", "|Hitem:1|h[x]|h"),
  }
  local function counter()
    local c = { n = 0 }
    c.fn = function() c.n = c.n + 1 end
    return c
  end

  describe("IP-show", function()
    it("IP-lines shows the popup's summary over the list: found, the counts, a line per reason", function()
      boot(nil, { ["anduin-kazzak"] = { name = "Anduin-Kazzak", status = "positive", comment = "", created = 1, updated = 1 } })
      local p = plan({ THREE[1], THREE[2], row("Anduin-Kazzak", "positive", "same") })
      assert.is_true(ns.ImportPreview.Show("Mirelle", p, function() end, true))
      local f = frame()
      assert.is_true(f:IsShown())
      assert.is_true(ns.ImportPreview.IsShown())
      assert.equals(ns.Dialogs.ImportSummary("Mirelle", p, true), f.Summary:GetText())
      local first, second = f.Summary:GetText():match("^([^\n]*)\n([^\n]*)")
      assert.equals("Found 3 notes from Mirelle.", first)
      assert.truthy(second:find("2 will be imported.", 1, true))
      assert.equals("Player Codex", f:GetTitleText():GetText())
      assert.equals(ns.Icons.LOGO, f:GetPortrait():GetTexture())
    end)

    it("names an addon as the popup did: Found %d notes in %s.", function()
      boot()
      ns.ImportPreview.Show("Character Notes", plan(THREE), function() end)
      assert.equals("Found 3 notes in Character Notes.", (frame().Summary:GetText():match("^[^\n]*")))
    end)

    it("IP-rows lists each note to import: icon, word, name in its class colour, the comment's first line", function()
      boot(nil, nil, { markerShowWord = true })
      ns.ImportPreview.Show("Mirelle", plan(THREE), function() end, true)
      local r = rows()
      assert.equals(3, #r)
      assert.equals(MEDIA .. "Positive", r[1].Icon:GetTexture())
      assert.equals(MEDIA .. "Negative", r[2].Icon:GetTexture())
      assert.equals(ns.Marker.Word("positive"), r[1].Word:GetText())
      assert.is_true(r[1].Word:IsShown())
      assert.equals("Thrall-Kazzak", r[1].Name:GetText())
      assert.same(token("class-shaman"), textColor(r[1].Name))
      assert.same({ 255, 255, 255 }, textColor(r[2].Name))
      assert.equals("Great tank", r[1].Preview:GetText())
      assert.equals("line one\226\128\166", r[2].Preview:GetText())
      assert.same(token("preview-ink"), textColor(r[1].Preview))
    end)

    it("IP-escape shows a comment's codes as text", function()
      boot()
      ns.ImportPreview.Show("Mirelle", plan(THREE), function() end, true)
      assert.equals("||Hitem:1||h[x]||h", rows()[3].Preview:GetText())
    end)

    it("follows the marker settings: no word by default, no icon when only the word shows", function()
      boot()
      ns.ImportPreview.Show("Mirelle", plan(THREE), function() end, true)
      assert.is_false(rows()[1].Word:IsShown())
      assert.is_true(rows()[1].Icon:IsShown())
      boot(nil, nil, { markerShowWord = true, markerShowIcon = false })
      ns.ImportPreview.Show("Mirelle", plan(THREE), function() end, true)
      assert.is_false(rows()[1].Icon:IsShown())
      assert.is_true(rows()[1].Word:IsShown())
    end)

    it("marks a Forever name without a surname as the list does", function()
      boot("forever")
      ns.ImportPreview.Show("Mirelle", plan({ row("Ysolde", "neutral", "Portals") }), function() end, true)
      assert.equals("Ysolde " .. NO_SURNAME, rows()[1].Name:GetText())
    end)

    it("shows nothing for a plan that is no table, or holds no list of notes", function()
      boot()
      assert.is_false(ns.ImportPreview.Show("Mirelle", nil, function() end, true))
      assert.is_false(ns.ImportPreview.Show("Mirelle", { found = 1 }, function() end, true))
      assert.is_false(ns.ImportPreview.Show("Mirelle", { found = 1, toImport = "x" }, function() end, true))
      assert.is_nil(frame())
      assert.is_false(ns.ImportPreview.IsShown())
    end)
  end)

  describe("IP-buttons", function()
    it("puts Cancel, then Import on the far right, 8 apart", function()
      boot()
      ns.ImportPreview.Show("Mirelle", plan(THREE), function() end, true)
      local f = frame()
      assert.equals("Cancel", f.CancelButton:GetText())
      assert.equals("Import", f.ImportButton:GetText())
      local point, rel, relPoint, x, y = f.ImportButton:GetPoint()
      assert.same({ "BOTTOMRIGHT", f, "BOTTOMRIGHT", -12, 9 }, { point, rel, relPoint, x, y })
      point, rel, relPoint, x, y = f.CancelButton:GetPoint()
      assert.same({ "BOTTOMRIGHT", f.ImportButton, "BOTTOMLEFT", -8, 0 }, { point, rel, relPoint, x, y })
    end)

    for _, way in ipairs({ "Cancel", "the close button", "Escape" }) do
      it("IP-cancel closes with " .. way .. " and imports nothing", function()
        boot()
        local c = counter()
        ns.ImportPreview.Show("Mirelle", plan(THREE), c.fn, true)
        if way == "Cancel" then fake.click(frame().CancelButton)
        elseif way == "the close button" then fake.click(frame().CloseButton)
        else assert.equals("window", fake.escape()) end
        assert.is_false(frame():IsShown())
        assert.equals(0, c.n)
      end)
    end

    it("IP-once Import closes the window and imports once", function()
      boot()
      local c = counter()
      ns.ImportPreview.Show("Mirelle", plan(THREE), c.fn, true)
      local import = frame().ImportButton
      fake.click(import)
      assert.is_false(frame():IsShown())
      assert.equals(1, c.n)
      import:GetScript("OnClick")(import)
      assert.equals(1, c.n)
    end)

    it("IP-replace a second preview replaces the first, whose plan is never imported", function()
      boot()
      local a, b = counter(), counter()
      ns.ImportPreview.Show("Mirelle", plan(THREE), a.fn, true)
      assert.is_true(ns.ImportPreview.Show("Character Notes", plan({ THREE[1] }), b.fn))
      assert.equals(1, #rows())
      fake.click(frame().ImportButton)
      assert.same({ 0, 1 }, { a.n, b.n })
    end)

    it("IP-conflicts with nothing new: an empty list says so, and Import goes on to the conflicts", function()
      boot(nil, { ["thrall-kazzak"] = { name = "Thrall-Kazzak", status = "positive", comment = "", created = 1, updated = 1 } })
      local p = plan({ row("Thrall-Kazzak", "negative", "Ninja") })
      assert.equals(0, #p.toImport)
      assert.equals(1, #p.conflicts)
      local c = counter()
      ns.ImportPreview.Show("Mirelle", p, c.fn, true)
      assert.equals(0, #rows())
      assert.is_true(frame().Hint:IsShown())
      assert.equals("Nothing new to import.", frame().Hint:GetText())
      fake.click(frame().ImportButton)
      assert.equals(1, c.n)
    end)

    it("hides the hint while the list has notes", function()
      boot()
      ns.ImportPreview.Show("Mirelle", plan(THREE), function() end, true)
      assert.is_false(frame().Hint:IsShown())
    end)
  end)

  describe("IP-window", function()
    it("opens at TOP 0, -120 first, then where it was dragged", function()
      boot()
      ns.ImportPreview.Show("Mirelle", plan(THREE), function() end, true)
      local f = frame()
      local point, rel, relPoint, x, y = f:GetPoint()
      assert.same({ "TOP", env.UIParent, "TOP", 0, -120 }, { point, rel, relPoint, x, y })
      f:ClearAllPoints()
      f:SetPoint("CENTER", env.UIParent, "CENTER", 40, 30)
      f:GetScript("OnDragStop")(f)
      assert.is_table(ns.Store.Setting("windows").ImportPreview)
    end)

    it("IP-safe every script is a Guard.Safe wrapper", function()
      boot()
      ns.ImportPreview.Show("Mirelle", plan(THREE), function() end, true)
      local f = frame()
      for _, s in ipairs({ { f.ImportButton, "OnClick" }, { f.CancelButton, "OnClick" }, { f.CloseButton, "OnClick" },
        { f, "OnHide" }, { f, "OnDragStart" }, { f, "OnDragStop" } }) do
        assert.is_true(ns.Guard.IsWrapped(s[1]:GetScript(s[2])), s[2])
      end
    end)

    -- Read from Show's upvalues, not by a collection: a weak probe flakes on LuaJIT, whose collector
    -- may still mark a dead register of the test's own frame.
    it("IP-release holds neither the plan nor the import once hidden", function()
      boot()
      local function upvalue(name)
        local i = 1
        while true do
          local n, v = debug.getupvalue(ns.ImportPreview.Show, i)
          if n == nil then error("no upvalue " .. name) end
          if n == name then return v end
          i = i + 1
        end
      end
      local p, fn = plan(THREE), function() end
      ns.ImportPreview.Show("Mirelle", p, fn, true)
      assert.equals(p.toImport, upvalue("entries"))
      assert.equals(fn, upvalue("onImport"))
      fake.click(frame().CancelButton)
      assert.is_nil(upvalue("entries"))
      assert.is_nil(upvalue("onImport"))
      assert.equals(0, #rows())
    end)

    -- The rows are recycled: a scroll creates no frame (NFR-009). The bytes a scroll makes are the
    -- ScrollBox's own (the fake's, as Blizzard's Lua ScrollBox) and the row's text, as the list
    -- window's rows make: no hot path (TASK-054 ruling).
    it("IP-frames scrolling 500 notes creates no frame; the last row is the last note", function()
      boot()
      local list = {}
      for i = 1, 500 do list[i] = row(("Player%03d-Kazzak"):format(i), "neutral", string.rep("abcdefghij", 10)) end
      ns.ImportPreview.Show("Mirelle", plan(list), function() end, true)
      local box = frame().ScrollBox
      local widgets = #fake.widgets
      box:ScrollToEnd()
      assert.equals("Player500-Kazzak", rows()[#rows()].Name:GetText())
      box:SetScrollPercentage(0.5)
      box:ScrollToBegin()
      assert.equals("Player001-Kazzak", rows()[1].Name:GetText())
      assert.equals(widgets, #fake.widgets)
    end)

    it("makes no garbage while hidden and nothing is shown", function()
      boot()
      ns.ImportPreview.Show("Mirelle", plan(THREE), function() end, true)
      fake.click(frame().CancelButton)
      fake.recordCalls = false
      assert.is_true(alloc.grown(function() ns.ImportPreview.IsShown() end) < alloc.NONE)
    end)
  end)
end)
