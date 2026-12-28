-- L-discipline over the real addon tree (PRD-LOC-REQ-002/005/007, DR-008): every
-- user-visible literal goes through L / Locale.format / Locale.plural, every
-- translation file has exactly the source keys with matching placeholders and plural
-- forms, valid escapes, no exclamation mark and no English left (beyond the KEEP list),
-- and the TOC's localized lines cover the 10 non-English locales.
-- The checks are spec/helpers/locale_check.lua, proven on fixture trees by
-- spec/harness/locale_check_spec.lua; the key list is `luajit tools/locale-keys.lua`.
local addon = require("spec.helpers.addon")
local LC = require("spec.helpers.locale_check")
local K = LC.K

local ROOT = "."
local Locale = addon.load({ "Locales/Locale.lua" }).Locale
local EN = Locale.ENGLISH_PLURALS
local ENGLISH_FORMS = {}
for _, en in pairs(EN) do
  for _, v in pairs(en) do ENGLISH_FORMS[v] = true end
end

-- The literals the lint lets through, each with its reason. An entry that matches
-- nothing fails, so the list is always exactly what the lint flags. Never widen it to
-- make a spec pass: wrap user-facing text in L / Locale.format / Locale.plural.
local ALLOW = {
  -- 1.5.0 (TASK-058): Blizzard's guild icon, a texture path (its file name has a space), never shown as text.
  { file = "UI/ListWindow.lua", value = "Interface\\Icons\\achievement_guildperk_havegroup willtravel",
    why = "a texture path" },
  -- Guard: Enum.AddOnRestrictionType keys (LOCKING / ALL). API identifiers; the debug
  -- report prints them as they are, in English, for bug reports.
  { file = "Core/Guard.lua", value = "Combat", why = "an Enum.AddOnRestrictionType key" },
  { file = "Core/Guard.lua", value = "Encounter", why = "an Enum.AddOnRestrictionType key" },
  { file = "Core/Guard.lua", value = "Map", why = "an Enum.AddOnRestrictionType key" },
  { file = "Core/Guard.lua", value = "Chat", why = "an Enum.AddOnRestrictionType key" },
  -- Compat (TASK-016): an addon name, which the debug report's "Adapters:" line prints
  -- as it is, like the ElvUI and Prat names Compat.Watch receives as call arguments.
  { file = "Integrations/Compat/Compat.lua", value = "Chattynator", why = "an addon name in the Adapters list" },
  -- GroupFinder Retail (TASK-028): the adapter's name, which Compat prints as it is in the
  -- Adapters line and the "adapter off" note, like the Forever adapter's "GroupFinder".
  { file = "Integrations/GroupFinder/Retail.lua", value = "GroupFinder Retail", why = "an adapter name in the Adapters list" },
  -- Importers (TASK-040): an addon's name, the label its source registers, shown as written in
  -- every locale (PRD-IMP-REQ-017).
  { file = "Core/Importers/CharacterNotes.lua", value = "Character Notes",
    why = "an addon's name, shown as written in every locale (PRD-IMP-REQ-017)" },
  -- Importers (TASK-041): the same, for iWillRemember and Global Ignore List.
  { file = "Core/Importers/iWillRemember.lua", value = "iWillRemember",
    why = "an addon's name, shown as written in every locale (PRD-IMP-REQ-017)" },
  { file = "Core/Importers/GlobalIgnoreList.lua", value = "Global Ignore List",
    why = "an addon's name, shown as written in every locale (PRD-IMP-REQ-017)" },
  -- TASK-042: the same for Blacklist Warden and Personal Player Notes.
  { file = "Core/Importers/BlacklistWarden.lua", value = "Blacklist Warden",
    why = "an addon's name, shown as written in every locale (PRD-IMP-REQ-017)" },
  { file = "Core/Importers/PersonalPlayerNotes.lua", value = "Personal Player Notes",
    why = "an addon's name, shown as written in every locale (PRD-IMP-REQ-017)" },
  -- TASK-057: the name field's prompt is an example character name, which no locale translates.
  { file = "UI/NoteWindow.lua", value = "Thrall Doomhammer", why = "an example character name (the Forever prompt)" },
  { file = "UI/NoteWindow.lua", value = "Thrall-Draenor", why = "an example character name (the Retail prompt)" },
  -- Locale core
  { file = "Locales/Locale.lua", set = ENGLISH_FORMS,
    why = "the English forms of plural keys (Locale.ENGLISH_PLURALS), checked below" },
  { file = "Locales/Locale.lua", value = "invalid conversion in format: ",
    why = "a developer error for a malformed format string, never UI text" },
  { file = "Locales/Locale.lua", dynamic = "L",
    why = "Locale.format translates the key its caller passed; the caller's literal is extracted" },
}

-- ENGLISH_PLURALS entries no call site uses yet, each with the task that will. An
-- entry that a call site uses (or that ENGLISH_PLURALS lacks) fails: remove it.
local UNUSED_PLURALS = {}

-- Words a translation may share with its English key (Latin-script locales: a lower-case
-- word of four letters or more, or a whole short text) and the Latin tokens the other
-- scripts write, each with its source. The GlobalStrings tags are Blizzard's own text for
-- that locale (docs/localization/glossary.md). An entry no translation needs fails, so the
-- list is always exactly what the translations use. Never add one to pass a spec: translate.
local ES = {
  addon = "ADDONS esES \"Addons\" (the singular in \"del addon\")",
  addons = "ADDONS esES \"Addons\"",
  chat = "CHAT esES \"Chat\"",
  neutral = "FACTION_STANDING_LABEL4 esES \"Neutral\"",
  no = "NO esES \"No\"",
}
local KEEP = {
  deDE = {
    adapter = "the German word (Adapter)", addons = "ADDONS deDE \"Addons\"",
    addon = "ADDONS deDE \"Addons\" (the singular in \"Notiz-Addon\", TASK-040)",
    build = "the German developer word, debug report only", chat = "CHAT deDE \"Chat\"",
    client = "the German developer word, debug report only", debug = "BINDING_HEADER_DEBUG deDE \"Debug\"",
    dungeon = "GUILD_CHALLENGE_TYPE5 deDE \"Dungeon auf Mythisch+\"",
    interface = "INTERFACE_OPTIONS deDE \"Interface-Optionen\"",
    name = "COMMUNITIES_ROSTER_COLUMN_TITLE_NAME deDE \"Name\"",
    neutral = "FACTION_STANDING_LABEL4 deDE \"Neutral\"", status = "STATUS deDE \"Status\"",
    quest = "TRACK_QUEST deDE \"Quest beobachten\" (TASK-038's welcome card)",
    tooltips = "HUD_EDIT_MODE_SETTING_COOLDOWN_VIEWER_SHOW_TOOLTIPS deDE \"Tooltips anzeigen\"",
    version = "VERSION deDE \"Version\" (TASK-044's What's new card)",
  },
  frFR = {
    boss = "BOSS frFR \"Boss\"", build = "the French developer word, debug report only",
    client = "the French word (client), debug report only",
    codex = "ENCOUNTER_JOURNAL frFR \"Codex des donjons\", PET_BATTLE_TRAP_ERR_5 \"votre codex\"",
    interface = "the French word (interface), debug report only", note = "NOTE_COLON frFR \"Note :\"",
    notes = "NOTE_COLON frFR \"Note :\" (plural)", options = "OPTIONS frFR \"Options\"",
    page = "the French word (page): Report a bug's hint, \"la page CurseForge\" (1.5.0)",
    portrait = "HELPFRAME_REPORT_PLAYER_TEXT1 frFR \"portrait du personnage\"",
    combat = "COMBAT frFR \"Combat\" (TASK-038's combat reason)",
    restrictions = "the French word (restrictions), debug report only",
    race = "the French word (race): 1.4.0's news names the race /who fills in (TASK-057)",
    version = "VERSION frFR \"Version\" (TASK-044's What's new card); ADDONS_OUT_OF_DATE frFR \"une nouvelle version du jeu\" (TASK-040's not-available reason)",
  },
  esES = ES,
  esMX = ES,
  ptBR = {
    addon = "ADDONS ptBR \"AddOns\" (singular)", addons = "ADDONS ptBR \"AddOns\"",
    interface = "INTERFACE_OPTIONS ptBR \"Opções de interface\"", status = "STATUS ptBR \"Status\"",
  },
  itIT = {
    boss = "BOSS itIT \"Boss\"", build = "the Italian developer word, debug report only", chat = "CHAT itIT \"Chat\"",
    client = "the Italian developer word, debug report only", debug = "BINDING_HEADER_DEBUG itIT \"Debug\"",
    no = "NO itIT \"No\"", note = "the Italian plural of nota (LABEL_NOTE itIT \"Nota\")",
  },
  ruRU = { PvP = "TALENT_TOOLTIP_ADD_REST_ERROR_PVP ruRU \"PvP-матча\"" },
  koKR = {},
  zhCN = { PvP = "TALENT_TOOLTIP_ADD_REST_ERROR_PVP zhCN \"PvP比赛\"" },
  zhTW = { PvP = "TALENT_TOOLTIP_ADD_REST_ERROR_PVP zhTW \"PvP比賽\"" },
}

local function keyLines()
  local out = {}
  for _, k in ipairs(K.keys(ROOT)) do out[K.line(k)] = true end
  return out
end

-- The sets of key texts the source uses as plural keys and as plain keys.
local function pluralAndPlainKeys()
  local plural, plain = {}, {}
  for _, k in ipairs(K.keys(ROOT)) do
    if k.plural then plural[k.key] = true else plain[k.key] = true end
  end
  return plural, plain
end

describe("Locale keys in the addon", function()
  it("are linted over the source files, the Locale core included", function()
    local files = {}
    for _, rel in ipairs(K.FILES(ROOT)) do
      files[rel] = true
      assert.is_false(K.isTranslation(rel), rel)
    end
    assert.is_true(files["Core/Guard.lua"])
    assert.is_true(files["Core/Util.lua"])
    assert.is_true(files["Locales/Locale.lua"])
  end)

  it("have a well-formed ALLOW list: a file, one matcher and a reason each", function()
    for i, a in ipairs(ALLOW) do
      assert.is_string(a.file, "entry " .. i)
      local matchers = 0
      for _, m in ipairs({ "value", "pattern", "set", "dynamic" }) do
        if a[m] ~= nil then matchers = matchers + 1 end
      end
      assert.equals(1, matchers, "entry " .. i .. " needs exactly one matcher")
      assert(type(a.why) == "string" and a.why ~= "", "entry " .. i .. " needs a reason")
    end
  end)

  it("show no user-visible literal outside L / Locale.format / Locale.plural", function()
    local hits, stale = LC.lint(ROOT, ALLOW)
    assert(#hits == 0, #hits .. " literal(s) to wrap in L / Locale.format / Locale.plural:\n"
      .. table.concat(hits, "\n"))
    assert(#stale == 0, "ALLOW entries that match nothing:\n" .. table.concat(stale, "\n"))
  end)

  it("include Guard's strings", function()
    local lines = keyLines()
    for _, want in ipairs({ "(unreadable)", "Player Codex debug", "Client: %s (build %s, interface %s)", "unknown" }) do
      assert(lines[want], "not an extracted key: " .. want)
    end
  end)

  it("include Format's strings", function()
    local lines = keyLines()
    for _, want in ipairs({ "today", "Level %d", "%d days ago [plural]", "%d weeks ago [plural]",
      "%dd ago [plural]", "%dw ago [plural]", "Jan@@short month name", "Dec@@short month name",
      "%d %s@@a date: day and short month name", "%d %s %d@@a date: day, short month name and year" }) do
      assert(lines[want], "not an extracted key: " .. want)
    end
  end)

  it("include Init's string", function()
    assert(keyLines()["Saved notes come from another client (%s); kept as they are"],
      "not an extracted key: the client-mismatch note")
  end)

  it("include the note window's and the popups' strings", function()
    local lines = keyLines()
    for _, want in ipairs({ "Codex Note", "Standing", "Note", "Positive", "Neutral", "Negative",
      "What should you remember about them?", "Added %s", "edited %s", "Delete", "Save", "Cancel",
      "Delete your note on %s?", "Discard your unsaved changes to %s?", "Discard", "Keep editing" }) do
      assert(lines[want], "not an extracted key: " .. want)
    end
  end)

  it("include the three rating words, translated in all 10 locales, the strip's ratings copy and not the old one (TASK-025)", function()
    local lines = keyLines()
    for _, key in ipairs({ "Good@@rating word", "Neutral@@rating word", "Bad@@rating word",
      "Chat ratings paused: %s. Back when it ends." }) do
      assert(lines[key], "not an extracted key: " .. key)
      for _, code in ipairs(LC.CODES) do
        local t = LC.load(ROOT, code)
        assert(type(t[key]) == "string" and t[key] ~= "", code .. ": " .. key)
      end
    end
    assert(not lines["Chat icons paused: %s. Back when it ends."], "the old strip key is still extracted")
  end)

  it("never use a key both as a plural and as a plain key", function()
    local plural, plain = pluralAndPlainKeys()
    for key in pairs(plural) do
      assert(not plain[key], "used both as a plural and a plain key: " .. key)
    end
  end)

  it("have an ENGLISH_PLURALS entry for every plural key", function()
    local plural = pluralAndPlainKeys()
    for key in pairs(plural) do
      assert(type(EN[key]) == "table", "no ENGLISH_PLURALS entry: " .. key)
    end
  end)

  it("have English forms with a singular, the bare key as other, and the key's placeholders", function()
    for key, en in pairs(EN) do
      local bare = Locale.bare(key)
      assert.equals(bare, en.other)
      assert(type(en.one) == "string" and en.one ~= "", "no English singular: " .. key)
      local positional = #assert(LC.conversions(bare)) > 1
      for _, form in ipairs({ "one", "other" }) do
        local why = LC.placeholderProblem(bare, en[form], positional)
        assert(why == nil, ("%s [%s]: %s"):format(key, form, tostring(why)))
        assert(not en[form]:find("@@", 1, true), "an English form keeps the @@ context: " .. key)
      end
    end
  end)

  it("use every ENGLISH_PLURALS entry, or list it as pending", function()
    local plural = pluralAndPlainKeys()
    for key in pairs(EN) do
      assert(plural[key] or UNUSED_PLURALS[key], "ENGLISH_PLURALS entry not used: " .. key)
    end
  end)

  it("list no pending plural that ENGLISH_PLURALS lacks or a call site uses now", function()
    local plural = pluralAndPlainKeys()
    for key in pairs(UNUSED_PLURALS) do
      assert(EN[key], "UNUSED_PLURALS entry not in ENGLISH_PLURALS: " .. key)
      assert(not plural[key], "UNUSED_PLURALS entry is used now, remove it: " .. key)
    end
  end)

  it("name the 10 client locales Locale translates", function()
    local distinct = {}
    for _, c in ipairs(LC.CODES) do
      distinct[c] = true
      assert.are_not.equal("enUS", Locale._resolve(c), c)
    end
    local n = 0
    for _ in pairs(distinct) do n = n + 1 end
    assert.equals(10, n)
    assert.equals("enUS", Locale._resolve("enUS"))
    assert.equals("enUS", Locale._resolve("enGB"))
  end)

  it("EX1 hold no exclamation mark in any enUS source text: keys, English plural forms and the TOC's Title and Notes", function()
    local texts = {}
    for _, k in ipairs(K.keys(ROOT)) do texts[#texts + 1] = Locale.bare(k.key) end
    for _, en in pairs(EN) do texts[#texts + 1] = en.one; texts[#texts + 1] = en.other end
    local meta = require("spec.helpers.toc").parse("PlayerCodex/PlayerCodex_Mainline.toc").meta
    texts[#texts + 1], texts[#texts + 2] = meta.Title, meta.Notes
    assert.is_true(#texts > 60)
    for _, t in ipairs(texts) do assert(not LC.exclaims(t), "an exclamation mark in: " .. t) end
  end)

  it("FS1 make every DESIGN.md fixed string a key, so every locale must translate it", function()
    local f = assert(io.open("DESIGN.md")); local text = f:read("*a"); f:close()
    local block = assert(text:match("%*%*Fixed strings%*%*(.-)\n%- Popups put"))
    local want = {}
    for q in block:gmatch('"([^"]+)"') do want[#want + 1] = q end
    for list in block:gmatch("Buttons?: ([^.\n]+)%.") do
      for b in list:gmatch("[^,]+") do want[#want + 1] = (b:gsub("^%s+", ""):gsub("%s+$", "")) end
    end
    assert.is_true(#want >= 24, #want .. " fixed strings found")
    local plural, plain = pluralAndPlainKeys()
    for _, s in ipairs(want) do
      local key = s:gsub("^/playercodex %a+:", "%%s %%s:"):gsub("^/playercodex", "%%s"):gsub("^(Player Codex):$", "%1")
      assert(plain[key] or plural[key], "a DESIGN.md fixed string that is no key: " .. s)
    end
  end)

  it("TN1 translate the TOC's Notes in every locale, keep the Title, and add no exclamation mark", function()
    local meta = require("spec.helpers.toc").parse("PlayerCodex/PlayerCodex_Mainline.toc").meta
    for _, code in ipairs(LC.CODES) do
      assert.equals(meta.Title, meta["Title-" .. code], code)
      local notes = assert(meta["Notes-" .. code], code)
      assert.same({}, LC.englishLeft(code, meta.Notes, notes, KEEP[code]), code)
      assert.same({}, LC.nameProblems(code, meta.Notes, notes), code)
      assert(not LC.exclaims(notes), code)
    end
  end)

  -- D3: the names stay as written inside longer texts, in every locale (koKR, zhCN and zhTW
  -- write Blizzard as their GlobalStrings do). A translated /playercodex or /reload
  -- tells the player to type a command that does not exist.
  it("NM1 keep every name (D3) inside the texts that hold it, in every translation", function()
    local texts = {} -- { key = key, en = text of one form, form = form|nil }
    for _, k in ipairs(K.keys(ROOT)) do
      if k.plural then
        texts[#texts + 1] = { key = k.key, en = EN[k.key].one, form = "one" }
        texts[#texts + 1] = { key = k.key, en = EN[k.key].other, form = "other" }
      else
        texts[#texts + 1] = { key = k.key, en = Locale.bare(k.key) }
      end
    end
    local seen = {}
    for _, t in ipairs(texts) do
      for _, name in ipairs(LC.NAMES) do
        if t.en:find(name, 1, true) then seen[name] = (seen[name] or 0) + 1 end
      end
    end
    for _, name in ipairs(LC.NAMES) do assert(seen[name], "no enUS text holds the name " .. name) end
    for _, client in ipairs(LC.CODES) do
      local T, held = LC.load(ROOT, client), 0
      for _, t in ipairs(texts) do
        local v = T[t.key]
        local text = t.form and (v[t.form] or v.other or v.many) or v
        for _, name in ipairs(LC.NAMES) do
          if t.en:find(name, 1, true) then
            held = held + 1
            local writes = (LC.NATIVE[client] or {})[name] or name
            assert(text:find(writes, 1, true), ("%s %q: lost the name %s"):format(client, text, writes))
          end
        end
      end
      -- 13 measured on TASK-040 (the Character Notes keys left, and with them that name)
      assert.is_true(held >= 13, client .. ": " .. held .. " names")
    end
  end)

  it("use the plural forms each language needs", function()
    local WANT = {
      enUS = { one = true, other = true }, deDE = { one = true, other = true },
      esES = { one = true, other = true }, esMX = { one = true, other = true },
      itIT = { one = true, other = true }, frFR = { one = true, other = true },
      ptBR = { one = true, other = true }, ruRU = { one = true, few = true, many = true },
      koKR = { other = true }, zhCN = { other = true }, zhTW = { other = true },
    }
    for client, forms in pairs(WANT) do
      assert.same(forms, LC.formsOf(client, ROOT), client)
    end
  end)
end)

describe("Locale files of the addon", function()
  it("have exactly the source keys, matching placeholders and plural forms, valid escapes, no exclamation mark and no English left", function()
    local translations = K.TRANSLATIONS(ROOT)
    assert.equals(10, #translations)
    for _, rel in ipairs(translations) do assert.are_not.equal("Locales/Locale.lua", rel) end
    local problems, stale = LC.checkLocales(ROOT, { keep = KEEP })
    assert(#problems == 0, table.concat(problems, "\n"))
    assert(#stale == 0, "KEEP entries no translation needs:\n" .. table.concat(stale, "\n"))
  end)

  -- French typography (D5): a no-break space before ":", "?" and ";", as the client writes
  -- it (NOTE_COLON frFR "Note\194\160:"); U+00A0, which the client's fonts carry. The slash
  -- reply prefix is a key of its own so that French can space its colon too.
  it("FR1 put a no-break space before every French colon, question mark and semicolon, the slash prefix included", function()
    local T = LC.load(ROOT, "frFR")
    local n = 0
    for _, k in ipairs(K.keys(ROOT)) do
      local v = T[k.key]
      for _, text in pairs(type(v) == "table" and v or { v }) do
        for at in text:gmatch("()[:?;]") do
          n = n + 1
          assert(text:sub(at - 2, at - 1) == "\194\160",
            ("frFR %q: no no-break space before %q"):format(text, text:sub(at, at)))
        end
      end
    end
    assert.is_true(n >= 20, n .. " marks")
    assert.equals("%s\194\160:", T["%s:@@a slash reply's prefix: the addon name, then a colon"])
  end)

  -- Chinese typography (D5): full-width punctuation, as the zhCN and zhTW clients write it
  -- (NOTE_COLON zhCN "备注："); the slash prefix's colon included.
  it("CJ1 write Chinese punctuation full-width: no ASCII colon, comma, question mark, semicolon or parenthesis", function()
    for _, client in ipairs({ "zhCN", "zhTW" }) do
      local T, n = LC.load(ROOT, client), 0
      for _, k in ipairs(K.keys(ROOT)) do
        local v = T[k.key]
        for _, text in pairs(type(v) == "table" and v or { v }) do
          n = n + select(2, text:gsub("\239\188[\154\140\159\155\136\137]", ""))
          assert(not text:find("[:,?;()]"), ("%s %q: ASCII punctuation"):format(client, text))
        end
      end
      assert.is_true(n >= 20, client .. ": " .. n .. " full-width marks")
      assert.equals("%s\239\188\154", T["%s:@@a slash reply's prefix: the addon name, then a colon"])
    end
  end)

  -- TR-class "swapped term": the checks above prove a text's form, not its meaning, so the
  -- terms the glossary takes from Blizzard's GlobalStrings are pinned to those values.
  -- Columns: LC.CODES order (deDE frFR esES esMX ptBR itIT ruRU koKR zhCN zhTW); esMX shares
  -- the Spanish table, so its column is the esES one.
  local TERMS = {
    { "Save", "SAVE", { "Speichern", "Enregistrer", "Guardar", "Guardar", "Salvar", "Salva", "Сохранить", "저장", "保存", "儲存" } },
    { "Cancel", "CANCEL", { "Abbrechen", "Annuler", "Cancelar", "Cancelar", "Cancelar", "Annulla", "Отмена", "취소", "取消", "取消" } },
    { "Delete", "DELETE", { "Löschen", "Supprimer", "Eliminar", "Eliminar", "Excluir", "Elimina", "Удалить", "삭제", "删除", "刪除" } },
    { "Okay", "OKAY", { "OK", "OK", "Aceptar", "Aceptar", "Ok", "OK", "ОК", "확인", "确定", "確定" } },
    { "Options", "OPTIONS, GAMEMENU_OPTIONS", { "Optionen", "Options", "Opciones", "Opciones", "Opções", "Opzioni", "Параметры", "설정", "选项", "選項" } },
    { "Status", "STATUS", { "Status", "État", "Estado", "Estado", "Status", "Stato", "Статус", "상태", "状态", "狀態" } },
    { "yes", "YES (lower-cased)", { "ja", "oui", "sí", "sí", "sim", "sì", "да", "예", "是", "是" } },
    { "no", "NO (lower-cased)", { "nein", "non", "no", "no", "não", "no", "нет", "아니요", "否", "否" } },
    { "none", "NONE (lower-cased)", { "keine", "aucun", "ninguno", "ninguno", "nenhum", "nessuno", "нет", "없음", "无", "無" } },
    { "unknown", "UNKNOWN (lower-cased)", { "unbekannt", "inconnu", "desconocido", "desconocido", "desconhecido", "sconosciuto", "неизвестно", "알 수 없음", "未知", "未知" } },
  }
  it("TM1 give the terms the glossary takes from Blizzard's GlobalStrings exactly that text, Delete never reading as Save", function()
    for i, client in ipairs(LC.CODES) do
      local T = LC.load(ROOT, client)
      for _, term in ipairs(TERMS) do
        assert.equals(term[3][i], T[term[1]] or LC.load(ROOT, "esES")[term[1]], client .. " " .. term[1] .. " (" .. term[2] .. ")")
      end
    end
  end)

  -- Which form is which: the singular and the other forms of "%d days ago" and "%d notes", in
  -- every language (ruRU: 1 one, 2-4 few, 5 and more many; koKR, zhCN and zhTW: one form).
  local PLURALS = {
    deDE = { ["%d days ago"] = { one = "vor %d Tag", other = "vor %d Tagen" }, ["%d notes"] = { one = "%d Notiz", other = "%d Notizen" } },
    frFR = { ["%d days ago"] = { one = "il y a %d jour", other = "il y a %d jours" }, ["%d notes"] = { one = "%d note", other = "%d notes" } },
    esES = { ["%d days ago"] = { one = "hace %d día", other = "hace %d días" }, ["%d notes"] = { one = "%d nota", other = "%d notas" } },
    esMX = { ["%d days ago"] = { one = "hace %d día", other = "hace %d días" }, ["%d notes"] = { one = "%d nota", other = "%d notas" } },
    ptBR = { ["%d days ago"] = { one = "%d dia atrás", other = "%d dias atrás" }, ["%d notes"] = { one = "%d nota", other = "%d notas" } },
    itIT = { ["%d days ago"] = { one = "%d giorno fa", other = "%d giorni fa" }, ["%d notes"] = { one = "%d nota", other = "%d note" } },
    ruRU = { ["%d days ago"] = { one = "%d день назад", few = "%d дня назад", many = "%d дней назад" },
      ["%d notes"] = { one = "%d заметка", few = "%d заметки", many = "%d заметок" } },
    koKR = { ["%d days ago"] = { other = "%d일 전" }, ["%d notes"] = { other = "쪽지 %d개" } },
    zhCN = { ["%d days ago"] = { other = "%d天前" }, ["%d notes"] = { other = "%d条备注" } },
    zhTW = { ["%d days ago"] = { other = "%d天以前" }, ["%d notes"] = { other = "%d則註記" } },
  }
  it("PL1 put each plural form's text under its own form: the singular, few and many are not swapped", function()
    for _, client in ipairs(LC.CODES) do
      local T = LC.load(ROOT, client)
      for key, forms in pairs(PLURALS[client]) do
        assert.same(forms, T[key], client .. " " .. key)
      end
    end
  end)

  it("are named in the TOC by Title-/Notes- lines for exactly the 10 non-English locales, once any exist", function()
    assert.same({}, LC.tocProblems("PlayerCodex/PlayerCodex_Mainline.toc"))
  end)
end)
