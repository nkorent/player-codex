-- Locale wiring (TASK-019; DR-008, PRD-LOC-REQ-001/002/004/005): the 10 translation files
-- load through the TOC right after Locale.lua, every key reaches L and Locale.plural on
-- every client, esMX overrides the shared Spanish table, and on each client every surface
-- the player sees (the note window, the list window, the settings panel, the menu entry,
-- every popup and the slash replies) shows that client's text and no English piece.
-- The expected text always comes from LC.load, the recording registry around
-- Locale.register, never through L: a lookup that falls back to English cannot pass.
-- Groups: WT wiring through the TOC and Locale, CL each client booted through the TOC.
local addon = require("spec.helpers.addon")
local load_addon = require("spec.helpers.load_addon")
local LC = require("spec.helpers.locale_check")
local toc = require("spec.helpers.toc")
local ui = require("spec.helpers.ui")
local K = LC.K

local ROOT = "."
local KEYS = K.keys(ROOT)
local EN = addon.load({ "Locales/Locale.lua" }).Locale.ENGLISH_PLURALS
local COUNTS = { 0, 1, 2, 3, 5, 11, 12, 21, 22, 25, 101, 1000 }
local KEY, NAME = "thrall doomhammer", "Thrall Doomhammer"
local GOLD = "|cffffd100"
local PREFIX_KEY = "%s:@@a slash reply's prefix: the addon name, then a colon"
local CN = "spec/fixtures/characternotes/forever.lua"

local function bare(key)
  local at = key:find("@@", 1, true)
  return at and key:sub(1, at - 1) or key
end

-- ns after an enUS load, switched to client with Locale._use and every translation file
-- run again.
local function switched(client)
  local env = addon.env()
  local ns = load_addon(addon.ADDON_DIR, { "Locales/Locale.lua" }, env)
  ns.Locale._use(client)
  for _, rel in ipairs(K.TRANSLATIONS(ROOT)) do load_addon(addon.ADDON_DIR, { rel }, env, ns) end
  return ns
end

-- The forms of plural value v with n written in, as Locale.plural writes it.
local function filled(v, n, number)
  local out = {}
  for _, text in pairs(v) do out[(text:gsub("%%d", (number(n):gsub("%%", "%%%%")), 1))] = true end
  return out
end

-- The import sources' names (TASK-040): shown as written in every locale, through a %s.
local ADDONS = { "Personal Player Notes", "Global Ignore List", "Blacklist Warden", "Character Notes", "iWillRemember" }
-- s without LC.NAMES and the sources' names (they read the same in every locale).
local function unnamed(s)
  for _, name in ipairs(LC.NAMES) do s = s:gsub((name:gsub("%p", "%%%0")), " ") end
  for _, name in ipairs(ADDONS) do s = s:gsub((name:gsub("%p", "%%%0")), " ") end
  return s
end

-- Whether piece p occurs in s as whole words (no ASCII letter right before or after it).
local function holds(s, p)
  local from = 1
  while from <= #s do
    local a, b = s:find(p, from, true)
    if not a then return false end
    if not s:sub(a - 1, a - 1):find("%a") and not s:sub(b + 1, b + 1):find("%a") then return true end
    from = a + 1
  end
  return false
end

-- Every key's English cut at its conversions and trimmed, keeping the pieces with a
-- 4-letter word once LC.NAMES are gone, unless one of the client's own texts holds the
-- piece (a cognate such as frFR "Note", itIT "note.").
local function englishPieces(T)
  local own = {}
  for _, v in pairs(T) do
    for _, text in pairs(type(v) == "table" and v or { v }) do
      own[#own + 1] = text:gsub("%%%d*%$?[%-%+ #0]*%d*%.?%d*%a", " ") -- a conversion is no letter
    end
  end
  local pieces = {}
  for _, k in ipairs(KEYS) do
    local en = (k.plural and EN[k.key]) and { EN[k.key].one, EN[k.key].other } or { bare(k.key) }
    for _, e in ipairs(en) do
      for piece in (e .. "%s"):gmatch("(.-)%%%d*%$?[%-%+ #0]*%d*%.?%d*%a") do
        local p = piece:gsub("^%s+", ""):gsub("%s+$", "")
        if unnamed(p):find("%a%a%a%a") then
          local mine = false
          for _, text in ipairs(own) do mine = mine or holds(text, p) end
          if not mine then pieces[p] = true end
        end
      end
    end
  end
  return pieces
end

local function assertNoEnglish(pieces, texts, client)
  assert.is_true(#texts > 20, client .. ": " .. #texts .. " texts collected")
  for _, text in ipairs(texts) do
    local seen = unnamed(text)
    for p in pairs(pieces) do
      assert(not holds(seen, p), ("%s shows English %q in %q"):format(client, p, text))
    end
  end
end

-- Locale.plural's text for n in table T (the client's registered forms).
local function plural(T, client, n, key)
  local ns = switched(client)
  local text = ns.Locale.plural(n, key)
  assert(filled(T[key], n, ns.Locale.number)[text], client .. ": " .. key)
  return text
end

describe("Locale wiring", function()
  it("WT1 are the 10 translation files, listed in the TOC right after Locale.lua (Spanish before Mexican)", function()
    local locales = {}
    for _, entry in ipairs(toc.parse("PlayerCodex/PlayerCodex_Mainline.toc").files) do
      local file = entry:match("^Locales\\(.+)$")
      if file then locales[#locales + 1] = file end
    end
    assert.same({ "Locale.lua", "deDE.lua", "frFR.lua", "esES.lua", "esMX.lua", "ptBR.lua", "itIT.lua", "ruRU.lua",
      "koKR.lua", "zhCN.lua", "zhTW.lua" }, locales)
    assert.equals(10, #K.TRANSLATIONS(ROOT))
    assert.equals("Locales/Locale.lua", ui.FILES[1])
    for i = 2, 11 do assert.matches("^Locales/", ui.FILES[i]) end
    assert.not_matches("^Locales/", ui.FILES[12])
  end)

  for _, client in ipairs(LC.CODES) do
    it("WT2 gives every key its registered " .. client .. " text through L and Locale.plural", function()
      local T = LC.load(ROOT, client)
      local ns = switched(client)
      local L, Locale = ns.L, ns.Locale
      local plurals = 0
      for _, k in ipairs(KEYS) do
        local v = T[k.key]
        if k.plural then
          plurals = plurals + 1
          assert.is_table(v, k.key)
          for _, n in ipairs(COUNTS) do
            assert(filled(v, n, Locale.number)[Locale.plural(n, k.key)], ("%s %d: %s"):format(client, n, k.key))
          end
          if v.one then assert.equals((v.one:gsub("%%d", "1", 1)), Locale.plural(1, k.key)) end
          if client == "ruRU" then
            assert.equals((v.few:gsub("%%d", "2", 1)), Locale.plural(2, k.key))
            assert.equals((v.many:gsub("%%d", "5", 1)), Locale.plural(5, k.key))
          end
        else
          assert.is_string(v, k.key)
          assert.equals(v, L[k.key])
        end
      end
      assert.is_true(plurals >= 12)
    end)
  end

  it("WT3 lets esMX override the shared Spanish table and leaves esES on it", function()
    local es, mx = LC.load(ROOT, "esES"), LC.load(ROOT, "esMX")
    assert.are_not.equal(es["Mythic+ dungeon"], mx["Mythic+ dungeon"])
    assert.equals(mx["Mythic+ dungeon"], switched("esMX").L["Mythic+ dungeon"])
    assert.equals(es["Mythic+ dungeon"], switched("esES").L["Mythic+ dungeon"])
    assert.equals(es["Save"], switched("esMX").L["Save"]) -- the shared table reaches esMX
  end)

  -- The esMX file's regional terms (glossary.md; the header of esMX.lua): each key with the
  -- word the esMX client uses there. Adding or dropping one is a deliberate edit of this list.
  local REGIONAL = {
    ["%s %s: open a bug report to copy"] = "reporte",
    ["Report a bug"] = "Reportar", -- 1.5.0 (TASK-058)
    ["Report a bug…"] = "Reportar",
    ["Added %s"] = "Agregada",
    -- TASK-040: the import block's addons (ADDONS esMX "Accesorios")
    ["%s isn't loaded. Enable it in the AddOns list, type /reload, then import."] = "Accesorios",
    ["Import from other addons"] = "accesorios",
    ["Copy notes and ratings from another notes addon. A player you already have in Player Codex keeps your note, unless the addon rates them worse: then it asks you."] = "accesorio",
    ["To import from other addons, they need to be active in the game during the import."] = "accesorios",
    ["Mythic+ dungeon"] = "calabozo mítico+",
    ["Paused while Blizzard restricts addons."] = "accesorios",
    ["Paused while Blizzard restricts addons. Back when it ends."] = "accesorios",
    -- TASK-057: the paused line of a new note by name
    ["Checking paused while Blizzard restricts addons. The name is saved as you typed it."] = "accesorios",
    ["Show notes in player tooltips"] = "descripciones emergentes",
    ["At least one of icon or word stays on."] = "ícono",
    ["Show icon"] = "ícono",
    ["boss encounter"] = "encuentro contra un jefe",
    -- TASK-047 (1.1.0): the tour's step 5 names the tooltips, step 8 the AddOns menu and other addons
    ["Your rating shows next to their name in chat, in tooltips, in the Group Finder and in player lists. Hover the name to read your note. In PvP matches, ratings pause until the match ends."] = "descripciones emergentes",
    ["Choose how ratings look, show or hide the minimap button, and import notes from other addons. Find this page under Options > AddOns > Player Codex."] = "Accesorios",
    -- TASK-055 (1.3.2): the rewritten news that name addons
    ["In PvP matches, and whenever Blizzard restricts addons, ratings in chat and in player lists pause. They come back as soon as it ends. Your notes are never lost, and Codex Note keeps working the whole time."] = "accesorios",
    ["Bring your notes from other addons"] = "accesorios",
    ["Used iWillRemember, Global Ignore List, Blacklist Warden or Personal Player Notes before? You can copy their notes into Player Codex. Go to Options > AddOns > Player Codex and pick the addon under Import from."] = "Accesorios",
    ["Player Codex in the addon menu"] = "accesorios",
    ["Player Codex now also appears in the game's addon menu, behind the small button with a number at the top right of your minimap. If an addon of yours gathers minimap buttons into one bar, the Player Codex button now joins that bar too."] = "accesorios",
    ["When you import notes from another addon, or someone shares their notes with you, Player Codex now shows you a list first: every player, their rating and the start of their note. Look it over, then click Import to save them, or Cancel if you don't want them. Nothing is saved until you click Import."] = "accesorio",
    -- TASK-056 (1.3.3): its news names the addon menu
    ["Clicking the Player Codex button on your minimap now opens the list of all your notes. Right-click it for a small menu where you can open the settings, start the tour, see what's new or hide the button. Player Codex in the game's addon menu, at the top right of your minimap, works the same way, so you can bring the button back from there."] = "accesorios",
  }

  -- What esMX.lua registers, and under which codes, for a client.
  local function registrations(client)
    local env = addon.env({ GetLocale = function() return client end })
    local ns = load_addon(addon.ADDON_DIR, { "Locales/Locale.lua" }, env)
    local calls = {}
    ns.Locale.register = function(code, t) calls[#calls + 1] = { code = code, t = t } end
    load_addon(addon.ADDON_DIR, { "Locales/esMX.lua" }, env, ns)
    return calls
  end

  it("WT3b lets esMX register exactly the regional overrides, each different from the shared Spanish table", function()
    local calls = registrations("esMX")
    assert.equals(1, #calls)
    assert.equals("esMX", calls[1].code)
    local es = LC.load(ROOT, "esES")
    local keys, want = {}, {}
    for key, v in pairs(calls[1].t) do
      keys[#keys + 1] = key
      assert(es[key] ~= nil, "an esMX override that is no key: " .. key)
      assert(es[key] ~= v, "an esMX override equal to the shared table: " .. key)
      local term = REGIONAL[key]
      assert(term and v:find(term, 1, true), ("esMX %q lacks its regional term %q"):format(key, tostring(term)))
    end
    for key in pairs(REGIONAL) do want[#want + 1] = key end
    table.sort(keys)
    table.sort(want)
    assert.same(want, keys)
    assert.equals(25, #keys) -- 1.5.0 (TASK-058): Report a bug and its menu entry; TASK-057: the new note's paused line names the addons; TASK-056: the 1.3.3 news names the addon menu; TASK-055: the rewritten news, six naming addons, four old ones out; TASK-040: three import lines; TASK-044: the What's new PvP sentence; TASK-043: the import news; TASK-047: tour steps 5 and 8 (1.0.x's Skip, step 5 and step 6 retired); TASK-048: 1.1.1's compartment news
  end)

  it("WT3c registers the esMX overrides for the esMX client alone", function()
    for _, client in ipairs({ "enUS", "deDE", "frFR", "esES", "ptBR", "itIT", "ruRU", "koKR", "zhCN", "zhTW" }) do
      assert.same({}, registrations(client), client)
    end
  end)

  -- No cascade: when Locale.lua failed to load, each translation file returns quietly
  -- instead of adding one Lua error per locale file.
  it("WT5 load every translation file without error into a namespace that has no Locale", function()
    for _, client in ipairs(LC.CODES) do
      local env = addon.env({ GetLocale = function() return client end })
      for _, rel in ipairs(K.TRANSLATIONS(ROOT)) do
        local ns = {}
        local ok, err = pcall(load_addon, addon.ADDON_DIR, { rel }, env, ns)
        assert(ok, tostring(err))
        assert.is_nil(ns.Locale)
      end
    end
  end)

  it("WT4 titles the note window in German with Locale._use(\"deDE\")", function()
    local ns, env = ui.load({ client = "forever" })
    ns.Locale._use("deDE")
    for _, rel in ipairs(K.TRANSLATIONS(ROOT)) do load_addon(addon.ADDON_DIR, { rel }, env, ns) end
    assert.is_true(ns.NoteWindow.Open(KEY, { name = NAME }))
    local title = LC.load(ROOT, "deDE")["Codex Note"]
    assert.are_not.equal("Codex Note", title)
    assert.equals(title, env.PlayerCodexNoteWindow:GetTitleText():GetText())
  end)
end)

describe("Locale on each client", function()
  for _, client in ipairs(LC.CODES) do
    describe("(" .. client .. ")", function()
      local T, ns, env, fake, out, texts

      -- The client booted through the TOC: GetLocale reports it, every file loads.
      local function boot(globals)
        T = LC.load(ROOT, client)
        globals = globals or {}
        globals.GetLocale = function() return client end
        ns, env, fake, out = ui.load({ client = "forever", globals = globals,
          db = { version = 1, client = "forever", notes = {} } })
        assert.equals(client, ns.Locale.client)
        texts = {}
      end
      local function add(s)
        if type(s) == "string" and s ~= "" then texts[#texts + 1] = s end
      end
      -- Every text a widget holds now, and every popup shown so far.
      local function collect()
        for _, w in ipairs(fake.widgets) do add(w.text) end
        for _, p in ipairs(fake.popups) do
          add(p.text); add(p.button1); add(p.button2)
        end
        for _, line in ipairs(fake.tooltip.lines or {}) do add(line[1]) end
      end
      local function lock()
        fake.changeRestriction(env.Enum.AddOnRestrictionType.PvPMatch, true)
        fake.flush()
      end
      local function popup()
        local shown = fake.shownPopups()
        return shown[#shown]
      end

      it("CL1 sees " .. client .. " text and no English in the note window, its popups, the menu and the slash replies", function()
        boot()
        local window = env.PlayerCodexNoteWindow
        assert.is_true(ns.Store.Save(KEY, { name = NAME, status = "positive", comment = "" }))
        assert.is_true(ns.NoteWindow.Open(KEY))
        window = env.PlayerCodexNoteWindow
        assert.equals(T["Codex Note"], window:GetTitleText():GetText())
        assert.equals(T["Positive"], window.Statuses[1].Label:GetText()) -- read at file load
        assert.equals(T["Neutral"], window.Statuses[2].Label:GetText())
        assert.equals(T["Negative"], window.Statuses[3].Label:GetText())
        assert.equals(T["Save"], window.SaveButton:GetText())
        assert.equals(T["Cancel"], window.CancelButton:GetText())
        assert.equals(T["Delete"], window.DeleteButton:GetText())
        assert.equals(T["What should you remember about them?"], window.Placeholder:GetText())
        collect()

        assert.is_true(ns.Dialogs.ConfirmDelete(NAME, function() end))
        assert.equals(T["Delete"], popup().button1)
        assert.equals(T["Cancel"], popup().button2)
        assert.is_true(ns.Dialogs.ConfirmDiscard(NAME, function() end))
        assert.equals(T["Keep editing"], popup().button2)

        -- The menu entry on a chat name (Edit: the note exists).
        local root = fake.openUnitPopup("FRIEND", { name = "Thrall-Doomhammer" })
        assert.equals(T["Edit Codex Note"], root.elements[#root.elements].text)
        add(root.elements[#root.elements].text)

        -- 1.5.0 (TASK-058): the word opens Report a bug, the report selected in it
        assert.is_true(fake.slashCommand("/playercodex debug"))
        local report = env.PlayerCodexReportWindow
        assert.equals(T["Report a bug"], report:GetTitleText():GetText())
        assert.equals(T["Give this to the developer"], report.Heading:GetText())
        assert.equals(T["Close"], report.CloseReport:GetText())
        assert.equals(T["Player Codex debug"], ns.ReportWindow.Text():match("^[^\n]*"))
        for _, s in ipairs({ report:GetTitleText():GetText(), report.Heading:GetText(), report.Hint:GetText(),
          report.CloseReport:GetText() }) do add(s) end
        for line in ns.ReportWindow.Text():gmatch("[^\n]+") do add(line) end
        report:Hide()
        local n = #out
        assert.is_true(fake.slashCommand("/playercodex Thrall"))
        assert.equals(GOLD .. T[PREFIX_KEY]:format(T["Player Codex"]) .. "|r "
          .. T["Use the full name, for example /playercodex Thrall Doomhammer."], out[n + 1])
        for _, line in ipairs(out) do add(line) end
        collect()
        assertNoEnglish(englishPieces(T), texts, client)
      end)

      it("CL2 sees " .. client .. " text and no English in the list window, the settings panel and the paused strip", function()
        boot()
        assert.is_true(fake.slashCommand("/playercodex")) -- the empty list
        local list = env.PlayerCodexListWindow
        assert.equals(T["Player Codex"], list:GetTitleText():GetText())
        assert.equals(T["Your codex is empty"], list.Empty.Title:GetText())
        assert.equals(T["Right-click any player, on their portrait or their name in chat, and choose %s."]
          :format(GOLD .. T["Codex Note"] .. "|r"), list.Empty.Text:GetText())
        collect()

        assert.is_true(ns.Store.Save(KEY, { name = NAME, status = "neutral", comment = "" }))
        fake.flush()
        assert.equals(plural(T, client, 1, "%d notes"), list.Count:GetText())
        assert.equals(T["Search notes"], list.Search.Instructions:GetText())
        assert.equals(T["Options"], list.Options:GetText())
        collect()

        fake.settings.open()
        fake.settings.select(fake.settings.added[1])
        assert.equals(T["Player Codex"], fake.settings.added[1].name)
        assert.equals(T["Import"], fake.named("PlayerCodexSettingsImport"):GetText())
        local block = fake.named("PlayerCodexSettingsImport"):GetParent()
        assert.equals(T["Import from other addons"], block.Heading:GetText())
        assert.equals(T["Import from"], block.Label:GetText())
        assert.equals(T["To import from other addons, they need to be active in the game during the import."], block.Reason:GetText())
        fake.hover(fake.named("PlayerCodexSettingsImportHelp"))
        collect()
        fake.hover(nil)

        lock()
        assert.equals(T["Chat ratings paused: %s. Back when it ends."]:format(T["PvP match"]), list.Strip.Text:GetText())
        collect()
        assertNoEnglish(englishPieces(T), texts, client)
      end)

      it("CL3 sees " .. client .. " text and no English in the import flow, both plural forms of each line", function()
        boot({ CharacterNotesDB = dofile(CN) })
        fake.addons.CharacterNotes = true
        fake.settings.open()
        fake.settings.select(fake.settings.added[1])
        collect()
        fake.click(fake.named("PlayerCodexSettingsImport"))
        -- 1.3.1 (TASK-054): the preview is a window listing the notes
        local confirm = env.PlayerCodexImportPreview
        assert.is_true(confirm:IsShown())
        assert.equals(T["Import"], confirm.ImportButton:GetText())
        assert.equals(T["Cancel"], confirm.CancelButton:GetText())
        assert.matches(ns.Locale.plural(10, "Found %d notes in %s.", ns.Locale.number(10), "Character Notes"),
          confirm.Summary:GetText(), 1, true)
        collect()
        fake.click(confirm.ImportButton)
        local done = popup()
        assert.equals(T["Okay"], done.button1)
        assert.matches(plural(T, client, 7, "Imported %d notes."), done.text, 1, true)
        for _, n in ipairs({ 1, 5 }) do
          local p = { found = n, toImport = { {} }, skippedExisting = n, skippedDuplicates = n, skippedInvalid = n,
            skippedShared = n, skippedIgnored = n }
          add(ns.Dialogs.ImportSummary("Character Notes", p))
          ns.Dialogs.ImportNothing(p)
          ns.Dialogs.ImportNothing({ found = n, toImport = {}, skippedExisting = n, skippedDuplicates = 0,
            skippedInvalid = 0, skippedShared = 0, skippedIgnored = 0 })
          ns.Dialogs.ImportDone(n, n)
        end
        -- the reasons of a disabled source, and the empty list's button
        add(ns.Locale.format("%s isn't available on this version of the game.", "iWillRemember"))
        add(ns.Locale.format("%s isn't loaded. Enable it in the AddOns list, type /reload, then import.", "Character Notes"))
        add(ns.Locale.format("Import from %s", "Character Notes"))
        add(ns.Locale.plural(3, "%d notes found in %s", "3", "Character Notes"))
        collect()
        assertNoEnglish(englishPieces(T), texts, client)
      end)
    end)
  end
end)

-- 1.0.1 (TASK-046): the game's fonts have no "→" (U+2192) and draw a box, as the owner saw in step 5
-- and on the What's new card; the settings path is written with ">" in every locale.
describe("glyphs the game's fonts lack", function()
  it("no locale file's key or text has the arrow →", function()
    for _, code in ipairs({ "deDE", "esES", "esMX", "frFR", "itIT", "koKR", "ptBR", "ruRU", "zhCN", "zhTW" }) do
      local h = assert(io.open("PlayerCodex/Locales/" .. code .. ".lua", "rb"))
      local text = h:read("*a")
      h:close()
      assert.is_nil(text:find("\226\134\146", 1, true), code)
    end
    for _, path in ipairs({ "PlayerCodex/UI/Tour.lua", "PlayerCodex/Core/News.lua" }) do
      local h = assert(io.open(path, "rb"))
      local text = h:read("*a")
      h:close()
      assert.is_nil(text:find("\226\134\146", 1, true), path)
    end
  end)
end)

