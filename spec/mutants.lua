-- The mutation catalog, run by tools/mutate.sh --catalog spec/mutants.lua [ID ...]:
-- the 103 mutants of the independent audit (G, L, U, B, D), then the harness mutants
-- added by TASK-024 (H, F, S), which prove the fakes and rules the specs rely on, and the
-- 18 that the test-quality review added (M, N, Y: Locale, Guard, Util edge branches), and
-- the locale key checker's of TASK-018 (K: tools/locale-keys.lua, C:
-- spec/helpers/locale_check.lua, A: a literal outside L in the addon), plus the 27 fresh
-- mutants of its test-quality review (K12-K23, C22-C36), then K24-K35 for K.scan's structure,
-- and K36-K42 from its second review (the scan helpers' own branches), and TASK-004's
-- Client (CL), Names (NM), their client fakes (F15-F21), the global-read listing (S03) and,
-- from its test-quality review, the vet-order rule (S04-S11), and TASK-006's Util.rgb
-- (U10-U13), Format (FM), Icons (IC), English plural forms (LP), media tools (MD) and spec
-- helpers (FX01-FX08), then those of its review: Truncate and Escape (FM85-FM96), Util.trim
-- (U14-U16), png2tga and make-media.sh hardening (MD28-MD71), the SVG sources (MD72-MD73) and
-- the SVG reader (FX09, FX11). MD68 and FX10 are retired (equivalent, see MUTATION_LOG.md).
-- Then TASK-005's Store (ST), Init (IN) and the start-up fakes and helpers (F22-F31), and
-- those of its validation review: ST96-ST105 and IN50-IN54 (the test-quality survivors and
-- the hostile stored version), F32-F41 (the time bound helper, ui.load's name option).
-- Then TASK-010's ChatDecor (CD), CD43-CD48 being the lock-first survivors of its test-quality review, and LF01-LF06 for the rule that kills them (rules.lockFirst).
-- Then TASK-011's chat hover, NoteTooltip and their fakes (CH).
-- Then TASK-022's check-release.sh (RC), curseforge-upload.sh (RU), release workflow (RW),
-- export-public.sh (RE) and the helpers its specs rely on (RH).
-- Then TASK-007's NoteWindow (NW01-NW205), Dialogs (DL01-DL26), Format.Unescape (FM98-FM100)
-- and the note window fakes (F42-F92: templates, letters, focus, Escape, drag, StaticPopup).
-- Then TASK-012's unit tooltip and its GameTooltip and unit API fakes (UT).
-- Then TASK-009's Slash and its slash/print fakes (SL).
-- Then TASK-017's Chattynator adapter, its fakes and ChatHover's shared source handlers (CY).
-- Then TASK-008's menu entry and its menu, unit popup and unit API fakes (ME).
-- Then TASK-016's ElvUI and Prat adapters, ChatDecor.SenderIcon and the Compat core (CA).
-- Then TASK-014's SettingsPanel, Format.RestrictionName and the Settings/checkbox fakes (SP).
-- Then TASK-013's ListWindow and its ScrollBox, search box, button frame and mouse fakes (LW).
-- Then TASK-015's Import, its popups, plural forms and the Store byte ceiling (CI).
-- Then TASK-020's layouts that hold localized text and the text model in the fakes (LY).
-- Then TASK-019's translations and their checks (TR); SL16 and SL35 re-anchored on its
-- slash prefix key.
-- Then TASK-021's docs check (DK): tools/check-docs.lua and the docs it checks.
-- Then TASK-025's marker renderer, its settings and surfaces (MR); 32 entries of earlier
-- families re-anchored (DK87 on the new strip copy), 15 retired (spec/MUTATION_LOG.md).
-- Then TASK-027's Group Finder core, Forever rows and tooltip, hook rule and fakes (GR).
-- Then TASK-026's settings column, its fakes, strings and docs (SC); 21 entries of earlier
-- families re-anchored on the column, 13 retired (spec/MUTATION_LOG.md).
-- Then TASK-028's Retail Group Finder, its fake and the note block's word room (RP); MR93
-- re-anchored on the word room (spec/MUTATION_LOG.md).
-- Its validation iteration 1 added RP102-RP130 (the voice-plus-application room, the whole
-- GetMouseFoci list, the non-interference rule for Blizzard's frames, the shared WordBudget,
-- NAME_GAP, Vetted and MarkerSlot.GAP) and re-anchored GR59, RP01, RP02, RP08, RP09, RP38 on
-- the shared code and RP75, RP80, RP90 on the fake's list walk.
-- Then TASK-030's hairlines, their screen, scale and PixelUtil fakes and the pixel model (PX);
-- NW39, NW40, NW45, NW178, LW114-LW116 and LW143 re-anchored on UI/Hairline.lua and the TOC.
-- Then TASK-032's listMarkers, fourth toggle and own-word boxes (SW); SC47, SC48, SC49,
-- SC71 and SC126 re-anchored on the shown-only boxes.
-- Then TASK-038's onboarding (OB): Welcome, Tour, the NoteWindow feed, the settings button, the
-- slash word and their fakes; NW87, NW88 and NW124 re-anchored on the feed's save and OnHide.
-- Then TASK-040's import registry (IR): Register and the shared planner, the Character Notes
-- source (its CI entries moved with the code), the settings dropdown block, the empty list, the
-- preview lines and the dropdown fakes; stale CI/SP/LW/LY/SC/TR/DK entries re-anchored or retired
-- (spec/MUTATION_LOG.md).
-- Then TASK-041's iWillRemember and Global Ignore List sources and their SavedVariables fakes (IW).
-- Then TASK-042's Blacklist Warden and Personal Player Notes sources (IB).
-- Then TASK-035's list core, MarkerSlot iconOnly, the frame-callback hook rule and the ScrollBox
-- and lfg fakes (LC), and the /who surface and its fake (WH); MR75 re-anchored on iconOnly, LW78 on
-- the frame callbacks, GR92 and GR94 on the hook rule's DR-016 form.
-- Then TASK-037's guild member list surface, two probes on the Lists core (GU29, GU30) and the
-- member list and C_CreatureInfo fakes (GU).
-- Then TASK-036's Recent Allies (RA): the surfaces on both clients and Retail's card view, their
-- fake and the ScrollBox factories; RA59-RA69 are the executor's fresh probes, promoted; RA70-RA110
-- the change request (the expanded card's marker, the class for our own tooltip; RA90 dropped).
-- Every entry must be KILLED: an equivalent mutant (no observable change) is not listed
-- but explained in spec/MUTATION_LOG.md.
-- Add a mutant for every new rule a spec depends on. Each entry replaces the one
-- occurrence of `old` in `file` with `new` (plain text, not a pattern); the suite must
-- then fail (KILLED). A mutant whose `old` no longer occurs exactly once is BADPATCH:
-- update the entry with the code it was written against. Results: spec/MUTATION_LOG.md.
return {
  { id = "G01", file = "PlayerCodex/Core/Guard.lua", desc = "unknown state no longer locks (fail-open)",
    old = [[    if on ~= false then locked = true end]],
    new = [[    if on == true then locked = true end]] },
  { id = "G02", file = "PlayerCodex/Core/Guard.lua", desc = "missing API reads as inactive",
    old = [[  if type(api) ~= "table" or type(enum) ~= "table" then return nil end]],
    new = [[  if type(api) ~= "table" or type(enum) ~= "table" then return false end]] },
  { id = "G03", file = "PlayerCodex/Core/Guard.lua", desc = "query error reads as inactive",
    old = [[  if not ok or not Guard.CanRead(r) or type(r) ~= "boolean" then return nil end]],
    new = [[  if not ok then return false end
  if not Guard.CanRead(r) or type(r) ~= "boolean" then return nil end]] },
  { id = "G04", file = "PlayerCodex/Core/Guard.lua", desc = "drop CanRead on restriction result",
    old = [[  if not ok or not Guard.CanRead(r) or type(r) ~= "boolean" then return nil end]],
    new = [[  if not ok or type(r) ~= "boolean" then return nil end]] },
  { id = "G05", file = "PlayerCodex/Core/Guard.lua", desc = "Combat locks chat",
    old = [[local LOCKING = { "Encounter",]],
    new = [[local LOCKING = { "Combat", "Encounter",]] },
  { id = "G06", file = "PlayerCodex/Core/Guard.lua", desc = "no deferral: sync refresh during dispatch",
    old = [[  if event ~= "ADDON_RESTRICTION_STATE_CHANGED" then return refresh() end]],
    new = [[  if true then return refresh() end]] },
  { id = "G07", file = "PlayerCodex/Core/Guard.lua", desc = "no provisional lock on state-changed",
    old = [[  state.locked = true
  if pending then return end]],
    new = [[  if pending then return end]] },
  { id = "G08", file = "PlayerCodex/Core/Guard.lua", desc = "deferred re-check never clears pending",
    old = [[local deferred = Guard.Safe(function()
  pending = false
]],
    new = [[local deferred = Guard.Safe(function()
]] },
  { id = "G09", file = "PlayerCodex/Core/Guard.lua", desc = "pending set before After (stuck if After throws)",
    old = [[  timer.After(0, deferred)
  pending = true]],
    new = [[  pending = true
  timer.After(0, deferred)]] },
  { id = "G10", file = "PlayerCodex/Core/Guard.lua", desc = "no coalescing of re-checks",
    old = [[  state.locked = true
  if pending then return end
]],
    new = [[  state.locked = true
]] },
  { id = "G11", file = "PlayerCodex/Core/Guard.lua", desc = "ring cap 21",
    old = [[local RING_SIZE = 20]],
    new = [[local RING_SIZE = 21]] },
  { id = "G12", file = "PlayerCodex/Core/Guard.lua", desc = "ring evicts newest",
    old = [[    if #ring >= RING_SIZE then table.remove(ring, 1) end]],
    new = [[    if #ring >= RING_SIZE then table.remove(ring) end]] },
  { id = "G13", file = "PlayerCodex/Core/Guard.lua", desc = "CanRead asks issecretvalue first",
    old = [[  if type(canaccessvalue) == "function" then
    local ok, r = pcall(canaccessvalue, v)
    return ok and r == true
  end
  if type(issecretvalue) == "function" then
    local ok, r = pcall(issecretvalue, v)
    return ok and r == false
  end]],
    new = [[  if type(issecretvalue) == "function" then
    local ok, r = pcall(issecretvalue, v)
    return ok and r == false
  end
  if type(canaccessvalue) == "function" then
    local ok, r = pcall(canaccessvalue, v)
    return ok and r == true
  end]] },
  { id = "G14", file = "PlayerCodex/Core/Guard.lua", desc = "canaccessvalue raising => readable",
    old = [[    return ok and r == true]],
    new = [[    return not ok or r == true]] },
  { id = "G15", file = "PlayerCodex/Core/Guard.lua", desc = "no-API CanRead => unreadable",
    old = [[    return ok and r == false
  end
  return true
end]],
    new = [[    return ok and r == false
  end
  return false
end]] },
  { id = "G16", file = "PlayerCodex/Core/Guard.lua", desc = "CanReadAll skips first arg",
    old = [[  for i = 1, select("#", ...) do
    if not Guard.CanRead]],
    new = [[  for i = 2, select("#", ...) do
    if not Guard.CanRead]] },
  { id = "G17", file = "PlayerCodex/Core/Guard.lua", desc = "function fallback gets no args",
    old = [[      return finishFallback(pcall(fallback, release(count, unpack(slot, 1, count))))]],
    new = [[      release(count)
      return finishFallback(pcall(fallback))]] },
  { id = "G18", file = "PlayerCodex/Core/Guard.lua", desc = "value fallback returns only first value",
    old = [[    return unpack(fixed, 1, fixed.n)
  end

  local function wrapper]],
    new = [[    return fixed[1]
  end

  local function wrapper]] },
  { id = "G19", file = "PlayerCodex/Core/Guard.lua", desc = "value fallback drops n (trailing nils)",
    old = [[    return unpack(fixed, 1, fixed.n)
  end

  local function wrapper]],
    new = [[    return unpack(fixed)
  end

  local function wrapper]] },
  { id = "G20", file = "PlayerCodex/Core/Guard.lua", desc = "busy flag never set (re-entry clobbers slot)",
    old = [[    busy = true
    count = select("#", ...)]],
    new = [[    count = select("#", ...)]] },
  { id = "G21", file = "PlayerCodex/Core/Guard.lua", desc = "busy stuck after fn-fallback failure (allocates forever)",
    old = [[    for i = 1, n do slot[i] = nil end
    busy = false
    return ...]],
    new = [[    for i = 1, n do slot[i] = nil end
    return ...]] },
  { id = "G22", file = "PlayerCodex/Core/Guard.lua", desc = "busy stuck after value-fallback failure",
    old = [[    for i = 1, count do slot[i] = nil end
    busy = false
    return unpack(fixed, 1, fixed.n)]],
    new = [[    for i = 1, count do slot[i] = nil end
    return unpack(fixed, 1, fixed.n)]] },
  { id = "G23", file = "PlayerCodex/Core/Guard.lua", desc = "re-entrant path: fallback gets no args",
    old = [[    return finishFallback(pcall(fallback, unpack(args, 1, args.n)))]],
    new = [[    return finishFallback(pcall(fallback))]] },
  { id = "G24", file = "PlayerCodex/Core/Guard.lua", desc = "re-entrant path: value fallback dropped",
    old = [[  record((...))
  if type(fallback) == "function" then
    return finishFallback(pcall(fallback, unpack(args, 1, args.n)))
  end
  return unpack(fixed, 1, fixed.n)]],
    new = [[  record((...))
  if type(fallback) == "function" then
    return finishFallback(pcall(fallback, unpack(args, 1, args.n)))
  end
  return]] },
  { id = "G25", file = "PlayerCodex/Core/Guard.lua", desc = "OnChange notifies on every refresh",
    old = [[  if sig ~= notified then]],
    new = [[  if true then]] },
  { id = "G26", file = "PlayerCodex/Core/Guard.lua", desc = "OnChange ignores active-list changes",
    old = [[  return (locked and "1" or "0") .. table.concat(active, ",")]],
    new = [[  return (locked and "1" or "0")]] },
  { id = "G27", file = "PlayerCodex/Core/Guard.lua", desc = "notified never updated",
    old = [[    notified = sig
]],
    new = [[]] },
  { id = "G28", file = "PlayerCodex/Core/Guard.lua", desc = "subscriber not wrapped in Safe",
    old = [[subscribers[#subscribers + 1] = Guard.Safe(cb)]],
    new = [[subscribers[#subscribers + 1] = cb]] },
  { id = "G29", file = "PlayerCodex/Core/Guard.lua", desc = "subscriber gets internal list (no copy)",
    old = [[cb(state.locked, Guard.ActiveRestrictions())]],
    new = [[cb(state.locked, state.active)]] },
  { id = "G30", file = "PlayerCodex/Core/Guard.lua", desc = "OnChange accepts non-functions",
    old = [[  if type(cb) == "function" then subscribers]],
    new = [[  if true then subscribers]] },
  { id = "G31", file = "PlayerCodex/Core/Guard.lua", desc = "Start does not refresh",
    old = [[  frame:SetScript("OnEvent", Guard.Safe(onEvent))
  refresh()]],
    new = [[  frame:SetScript("OnEvent", Guard.Safe(onEvent))]] },
  { id = "G32", file = "PlayerCodex/Core/Guard.lua", desc = "unlocked before first refresh",
    old = [[local state = { locked = true, active = {} }]],
    new = [[local state = { locked = false, active = {} }]] },
  { id = "G33", file = "PlayerCodex/Core/Guard.lua", desc = "Start not idempotent",
    old = [[  if frame then return end
]],
    new = [[]] },
  { id = "G34", file = "PlayerCodex/Core/Guard.lua", desc = "RegisterEvent unprotected",
    old = [[pcall(frame.RegisterEvent, frame, e)]],
    new = [[frame:RegisterEvent(e)]] },
  { id = "G35", file = "PlayerCodex/Core/Guard.lua", desc = "ZONE_CHANGED_NEW_AREA not registered",
    old = [["ZONE_CHANGED_NEW_AREA", ]],
    new = [[]] },
  { id = "G36", file = "PlayerCodex/Core/Guard.lua", desc = "notes uncapped",
    old = [[  if #notes < NOTES_SIZE then notes[#notes + 1] = text end]],
    new = [[  notes[#notes + 1] = text]] },
  { id = "G37", file = "PlayerCodex/Core/Guard.lua", desc = "error message: drop CanRead",
    old = [[  if not Guard.CanRead(err) then return L["(unreadable)"] end
]],
    new = [[]] },
  { id = "G38", file = "PlayerCodex/Core/Guard.lua", desc = "DebugReport shown(): drop CanRead",
    old = [[(type(v) == "string" or type(v) == "number") and Guard.CanRead(v)]],
    new = [[(type(v) == "string" or type(v) == "number")]] },
  { id = "G39", file = "PlayerCodex/Core/Guard.lua", desc = "DebugReport readable(): drop CanReadAll",
    old = [[  if not results[1] or not Guard.CanReadAll(unpack(results, 2, results.n)) then return nil end]],
    new = [[  if not results[1] then return nil end]] },
  { id = "G40", file = "PlayerCodex/Core/Guard.lua", desc = "report omits Combat",
    old = [[  for i, name in ipairs(ALL) do]],
    new = [[  for i, name in ipairs(LOCKING) do]] },
  { id = "G41", file = "PlayerCodex/Core/Guard.lua", desc = "report clock format broken",
    old = [[pcall(date, "%H:%M:%S", t)]],
    new = [[pcall(date, "%Y", t)]] },
  { id = "G42", file = "PlayerCodex/Core/Guard.lua", desc = "report shows [C] stack line",
    old = [[    if line:sub(1, 3) ~= "[C]" then return line end]],
    new = [[    return line]] },
  { id = "G43", file = "PlayerCodex/Core/Guard.lua", desc = "Record dedupe removed",
    old = [[  for _, n in ipairs(notes) do
    if n == text then return end
  end
]],
    new = [[]] },
  { id = "L01", file = "PlayerCodex/Locales/Locale.lua", desc = "ru few includes 5",
    old = [[m10 >= 2 and m10 <= 4 and]],
    new = [[m10 >= 2 and m10 <= 5 and]] },
  { id = "L02", file = "PlayerCodex/Locales/Locale.lua", desc = "ru few includes 14",
    old = [[(m100 < 12 or m100 > 14)]],
    new = [[(m100 < 12 or m100 > 13)]] },
  { id = "L03", file = "PlayerCodex/Locales/Locale.lua", desc = "ru 11 is one",
    old = [[    if m10 == 1 and m100 ~= 11 then return "one" end]],
    new = [[    if m10 == 1 then return "one" end]] },
  { id = "L04", file = "PlayerCodex/Locales/Locale.lua", desc = "fr/pt 0 is other",
    old = [[    return (n == 0 or n == 1) and "one" or "other"]],
    new = [[    return n == 1 and "one" or "other"]] },
  { id = "L05", file = "PlayerCodex/Locales/Locale.lua", desc = "ptBR uses English rule",
    old = [[  elseif code == "frFR" or code == "ptBR" then]],
    new = [[  elseif code == "frFR" then]] },
  { id = "L06", file = "PlayerCodex/Locales/Locale.lua", desc = "koKR uses one/other rule",
    old = [[  elseif code == "koKR" or code == "zhTW" or code == "zhCN" then]],
    new = [[  elseif code == "zhTW" or code == "zhCN" then]] },
  { id = "L07", file = "PlayerCodex/Locales/Locale.lua", desc = "default rule: 0 is one",
    old = [[  return n == 1 and "one" or "other"
end]],
    new = [[  return n <= 1 and "one" or "other"
end]] },
  { id = "L08", file = "PlayerCodex/Locales/Locale.lua", desc = "plural prefers other",
    old = [[    local text = forms[rule(Locale.code, n)] or forms.other or forms.many or forms.one]],
    new = [=[    local text = forms.other or forms[rule(Locale.code, n)]]=] },
  { id = "L09", file = "PlayerCodex/Locales/Locale.lua", desc = "English fallback always other",
    old = [[  return en and en[n == 1 and "one" or "other"] or bare(key)]],
    new = [[  return en and en.other or bare(key)]] },
  { id = "L10", file = "PlayerCodex/Locales/Locale.lua", desc = "plural fallback shows @@ context",
    old = [[  return en and en[n == 1 and "one" or "other"] or bare(key)]],
    new = [[  return en and en[n == 1 and "one" or "other"] or key]] },
  { id = "L11", file = "PlayerCodex/Locales/Locale.lua", desc = "L[] shows @@ context",
    old = [[    return bare(key)
  end,]],
    new = [[    return key
  end,]] },
  { id = "L12", file = "PlayerCodex/Locales/Locale.lua", desc = "empty translation used",
    old = [[    if type(v) == "string" and v ~= "" then return v end]],
    new = [[    if type(v) == "string" then return v end]] },
  { id = "L13", file = "PlayerCodex/Locales/Locale.lua", desc = "positional index ignored",
    old = [[      if stop then
        idx = tonumber(idx)
]],
    new = [[      if stop then
        idx, nextArg = nextArg, nextArg + 1
]] },
  { id = "L14", file = "PlayerCodex/Locales/Locale.lua", desc = "positional path never taken",
    old = [[  if not fmt:find("%%%d+%$") then return string.format(fmt, ...) end]],
    new = [[  if true then return string.format(fmt, ...) end]] },
  { id = "L15", file = "PlayerCodex/Locales/Locale.lua", desc = "%d with grouped string count",
    old = [[      if conv == "d" and type(arg) == "string" then conv = "s" end
]],
    new = [[]] },
  { id = "L16", file = "PlayerCodex/Locales/Locale.lua", desc = "%% emitted twice on positional path",
    old = [[      out[#out + 1] = "%"
]],
    new = [[      out[#out + 1] = "%%"
]] },
  { id = "L17", file = "PlayerCodex/Locales/Locale.lua", desc = "register ignores client code (esMX)",
    old = [[  if (code ~= Locale.code and code ~= Locale.client) or type(tbl) ~= "table" then return end]],
    new = [[  if code ~= Locale.code or type(tbl) ~= "table" then return end]] },
  { id = "L18", file = "PlayerCodex/Locales/Locale.lua", desc = "esMX not mapped to es",
    old = [[esES = "es", esMX = "es",]],
    new = [[esES = "es",]] },
  { id = "L19", file = "PlayerCodex/Locales/Locale.lua", desc = "number truncates",
    old = [[  n = math.floor((tonumber(n) or 0) + 0.5)]],
    new = [[  n = math.floor(tonumber(n) or 0)]] },
  { id = "L20", file = "PlayerCodex/Locales/Locale.lua", desc = "positional drops width/precision",
    old = [[      out[#out + 1] = string.format("%" .. spec .. conv, arg)]],
    new = [[      out[#out + 1] = string.format("%" .. conv, arg)]] },
  { id = "L21", file = "PlayerCodex/Locales/Locale.lua", desc = "plural count not grouped",
    old = [[  return (text:gsub("%%d", (Locale.number(n):gsub("%%", "%%%%")), 1))]],
    new = [[  return (text:gsub("%%d", tostring(n), 1))]] },
  { id = "L22", file = "PlayerCodex/Locales/Locale.lua", desc = "GetLocale error string kept as client code",
    old = [[  return ok and v or nil]],
    new = [[  return v]] },
  { id = "L23", file = "PlayerCodex/Locales/Locale.lua", desc = "number drops sign",
    old = [[  local sign = n < 0 and "-" or ""]],
    new = [[  local sign = ""]] },
  { id = "U01", file = "PlayerCodex/Core/Util.lua", desc = "fold: sharp s folded",
    old = [[if y <= 0x9E and y ~= 0x97 then]],
    new = [[if y <= 0x9F and y ~= 0x97 then]] },
  { id = "U02", file = "PlayerCodex/Core/Util.lua", desc = "fold: multiplication sign folded",
    old = [[if y <= 0x9E and y ~= 0x97 then]],
    new = [[if y <= 0x9E then]] },
  { id = "U03", file = "PlayerCodex/Core/Util.lua", desc = "fold: Cyrillic Џ boundary",
    old = [[  elseif y <= 0x8F then]],
    new = [[  elseif y <= 0x8E then]] },
  { id = "U04", file = "PlayerCodex/Core/Util.lua", desc = "fold: Cyrillic П boundary",
    old = [[  elseif y <= 0x9F then]],
    new = [[  elseif y <= 0x9E then]] },
  { id = "U05", file = "PlayerCodex/Core/Util.lua", desc = "fold: Р–Я offset",
    old = [[    return string.char(0xD1, y - 0x20)]],
    new = [[    return string.char(0xD1, y - 0x1F)]] },
  { id = "U06", file = "PlayerCodex/Core/Util.lua", desc = "fold: lowercase а–п corrupted",
    old = [[  elseif y <= 0xAF then]],
    new = [[  elseif y <= 0xBF then]] },
  { id = "U07", file = "PlayerCodex/Core/Util.lua", desc = "fold: Cyrillic lead byte skipped",
    old = [["([\195\208])([\128-\191])"]],
    new = [["([\195])([\128-\191])"]] },
  { id = "U08", file = "PlayerCodex/Core/Util.lua", desc = "fold: Ѐ–Џ offset",
    old = [[    return string.char(0xD1, y + 0x10)]],
    new = [[    return string.char(0xD1, y + 0x0F)]] },
  { id = "U09", file = "PlayerCodex/Core/Util.lua", desc = "trim keeps trailing space",
    old = [[(s:match("^%s*(.*%S)"))]],
    new = [[(s:match("^%s*(.*)"))]] },
  { id = "B01", file = "tools/build.sh", desc = "zip check: png/jpg allowed",
    old = [[*.png|*.jpg|*.jpeg|]],
    new = [[]] },
  { id = "B02", file = "tools/build.sh", desc = "zip check: ttf/otf/woff allowed",
    old = [[*.woff|*.woff2|*.ttf|*.otf]],
    new = [[*.woff2]] },
  { id = "B03", file = "tools/build.sh", desc = "zip check: design/ allowed",
    old = [[    */design/*) reject "$entry" "design folder" ;;
]],
    new = [[]] },
  { id = "B04", file = "tools/build.sh", desc = "zip check: mockups allowed",
    old = [[    *mockup*) reject "$entry" "mockup" ;;
]],
    new = [[]] },
  { id = "B05", file = "tools/build.sh", desc = "zip check: extra TOCs allowed",
    old = [[    *.toc) [ "$entry" = "$NAME/$TOC" ] || reject "$entry" "only $TOC may ship" ;;
]],
    new = [[]] },
  { id = "B06", file = "tools/build.sh", desc = "zip check: case-sensitive",
    old = [[shopt -s nocasematch
]],
    new = [[]] },
  { id = "B07", file = "tools/build.sh", desc = "bad zip not removed",
    old = [[  rm -f "$ZIP"
  echo "build: zip verification failed]],
    new = [[  echo "build: zip verification failed]] },
  { id = "B08", file = "tools/build.sh", desc = ".DS_Store not stripped",
    old = [[find "$STAGE" -name '.DS_Store' -delete
]],
    new = [[]] },
  { id = "B09", file = "tools/build.sh", desc = "symlinks packaged",
    old = [[if [ -n "$links" ]; then
  echo "build: refusing to package symlinks:" >&2
  echo "$links" >&2
  exit 2
fi]],
    new = [[]] },
  { id = "B10", file = "tools/build.sh", desc = "pre-mkdir dist-in-addon check removed",
    old = [[case "$DIST/" in
  "$ADDON/"*|"$ADDON_REAL/"*)
    echo "build: refusing PC_DIST_DIR=$DIST: it is inside the addon source $ADDON" >&2; exit 2 ;;
esac
]],
    new = [[]] },
  { id = "B11", file = "tools/build.sh", desc = "staging dir left behind",
    old = [[trap 'rm -rf "$STAGE_ROOT"' EXIT
]],
    new = [[]] },
  { id = "B12", file = "tools/build.sh", desc = "missing Version accepted",
    old = [[if [ -z "$VERSION" ]; then
  echo "build: no ## Version: in $TOC" >&2
  exit 1
fi]],
    new = [[]] },
  { id = "B13", file = "tools/build.sh", desc = "verification never fails",
    old = [[reject() { echo "build: forbidden in zip: $1 ($2)" >&2; bad=1; }]],
    new = [[reject() { echo "build: forbidden in zip: $1 ($2)" >&2; }]] },
  { id = "D01", file = "tools/deploy.sh", desc = "symlinked source accepted",
    old = [[if [ -L "$arg" ]; then
  echo "error: $arg is a symlink; refusing to deploy from it" >&2
  exit 2
fi]],
    new = [[]] },
  { id = "D02", file = "tools/deploy.sh", desc = "symlink inside source accepted",
    old = [[if [ -n "$link" ]; then
  echo "error: $link is a symlink; refusing to deploy a tree with symlinks" >&2
  exit 2
fi]],
    new = [[]] },
  { id = "D03", file = "tools/deploy.sh", desc = "non-addon folder accepted",
    old = [[if [ ! -f "$src/${name}_Mainline.toc" ]; then
  echo "error: $src has no ${name}_Mainline.toc; not an addon folder, refusing to deploy" >&2
  exit 2
fi]],
    new = [[]] },
  { id = "D04", file = "tools/deploy.sh", desc = "plain TOC accepted",
    old = [[if [ -e "$src/$name.toc" ]; then
  echo "error: $src has a plain $name.toc, which Classic clients would load (DR-001); refusing" >&2
  exit 2
fi]],
    new = [[]] },
  { id = "D05", file = "tools/deploy.sh", desc = "symlinked target accepted",
    old = [[  if [ -L "$target" ]; then
    echo "error: $target is a symlink; refusing to deploy through it" >&2
    exit 2
  fi
]],
    new = [[]] },
  { id = "D06", file = "tools/deploy.sh", desc = "rsync ships .DS_Store",
    old = [[rsync -a --delete --exclude='.DS_Store']],
    new = [[rsync -a --delete]] },
  { id = "D07", file = "tools/deploy.sh", desc = "rsync without --delete",
    old = [[rsync -a --delete --exclude]],
    new = [[rsync -a --exclude]] },
  { id = "D08", file = "tools/deploy.sh", desc = "dry-run writes",
    old = [[    echo "Would deploy to: $target/"
]],
    new = [[    echo "Would deploy to: $target/"
    mkdir -p "$target"
]] },
  { id = "D09", file = "tools/deploy.sh", desc = "targets validated per-root while writing (partial deploy)",
    old = [[# Check every target before writing to any.
for root in "${roots[@]}"; do
  target="$root/Interface/AddOns/$name"
  if [ -L "$target" ]; then
    echo "error: $target is a symlink; refusing to deploy through it" >&2
    exit 2
  fi
  if [ "$dry" = 0 ] && [ ! -d "$root" ]; then
    echo "error: game folder does not exist: $root" >&2
    exit 1
  fi
done

for root in "${roots[@]}"; do
  target="$root/Interface/AddOns/$name"
]],
    new = [[for root in "${roots[@]}"; do
  target="$root/Interface/AddOns/$name"
  if [ -L "$target" ]; then
    echo "error: $target is a symlink; refusing to deploy through it" >&2
    exit 2
  fi
  if [ "$dry" = 0 ] && [ ! -d "$root" ]; then
    echo "error: game folder does not exist: $root" >&2
    exit 1
  fi
]] },
  { id = "D10", file = "tools/deploy.sh", desc = "extra args accepted",
    old = [[[ $# -le 2 ] || usage
]],
    new = [[]] },
  { id = "D11", file = "tools/deploy.sh", desc = "dry-run lists .DS_Store",
    old = [[find . -type f ! -name '.DS_Store']],
    new = [[find . -type f]] },
  { id = "D12", file = "tools/deploy.sh", desc = "_retail_ never deployed",
    old = [[  [ -d "$wow/_retail_" ] && roots+=("$wow/_retail_")
]],
    new = [[]] },
  { id = "G44", file = "PlayerCodex/Core/Guard.lua", desc = "Guard frame leaks as a global",
    old = [[local pending = false
local frame
]],
    new = [[local pending = false
]] },
  { id = "G45", file = "PlayerCodex/Core/Guard.lua", desc = "one failing RegisterEvent aborts the rest",
    old = [[  for _, e in ipairs(EVENTS) do pcall(frame.RegisterEvent, frame, e) end]],
    new = [[  pcall(function() for _, e in ipairs(EVENTS) do frame:RegisterEvent(e) end end)]] },
  { id = "G46", file = "PlayerCodex/Core/Guard.lua", desc = "Map restriction ignored",
    old = [[  if not ok or not Guard.CanRead(r) or type(r) ~= "boolean" then return nil end
  return r]],
    new = [[  if not ok or not Guard.CanRead(r) or type(r) ~= "boolean" then return nil end
  if name == "Map" then return false end
  return r]] },
  -- Harness mutants (TASK-024): each proves a fake or rule the suite now relies on.
  { id = "H01", file = "spec/helpers/guard_ring.lua", desc = "the ring check never resets between tests",
    old = [[  local namespaces, expected, skip = tracked, acked, optedOut
  reset()
]],
    new = [[  local namespaces, expected, skip = tracked, acked, optedOut
]] },
  { id = "H02", file = "spec/helpers/busted_helper.lua", desc = "the global empty-ring hook is not installed",
    old = [[busted.after_each(function() guard_ring.check(current) end)]],
    new = [[]] },
  { id = "F01", file = "spec/helpers/apis.lua", desc = "restriction queries answer during the state-changed dispatch",
    old = [[      if fake.inRestrictionDispatch then return false end
]],
    new = [[]] },
  { id = "F02", file = "spec/helpers/apis.lua", desc = "sender name filters run on an unreadable name",
    old = [[    if not secret.is(name) then return fn(event, name, ...) end]],
    new = [[    if true then return fn(event, name, ...) end]] },
  { id = "F03", file = "spec/helpers/apis.lua", desc = "EventRegistry keeps several callbacks per owner",
    old = [[      self:UnregisterCallback(event, owner)
      local list = bucket(entries, event)]],
    new = [[      local list = bucket(entries, event)]] },
  { id = "F04", file = "spec/helpers/addon.lua", desc = "the fake env falls through to the host Lua",
    old = [[  local store = {}
]],
    new = [[  local store = setmetatable({}, { __index = _G })
]] },
  { id = "F05", file = "spec/helpers/secret.lua", desc = "type() reports a secret as userdata",
    old = [[  if t == "userdata" and kinds[v] then return kinds[v] end
]],
    new = [[]] },
  { id = "F06", file = "spec/helpers/addon.lua", desc = "the fake env does not log global writes",
    old = [[      log[#log + 1] = k
]],
    new = [[]] },
  { id = "F07", file = "spec/helpers/ui.lua", desc = "SetScript accepts any script name",
    old = [[  if not ui.SCRIPTS[self.kind][name] then]],
    new = [[  if false then]] },
  { id = "F08", file = "spec/helpers/apis.lua", desc = "StaticPopup_Show shows an undefined dialog",
    old = [[    if dialog == nil then error("Dialog " .. tostring(which) .. " does not exist.", 2) end
]],
    new = [[]] },
  { id = "F09", file = "spec/helpers/apis.lua", desc = "message filters cannot replace the arguments",
    old = [[        if results[2] then args = pack(unpack(results, 2, results.n)) end
]],
    new = [[]] },
  { id = "F10", file = "spec/helpers/apis.lua", desc = "client code lets an addon callback's error escape",
    old = [[    fake.reportError((...))]],
    new = [[    error((...), 0)]] },
  { id = "F11", file = "spec/helpers/apis.lua", desc = "Settings category IDs are names",
    old = [[      local cat = { frame = frame, name = name, ID = nextCategory }]],
    new = [[      local cat = { frame = frame, name = name, ID = name }]] },
  { id = "F12", file = "spec/helpers/apis.lua", desc = "Menu.ModifyMenu ignores an already generated menu",
    old = [[      if made then callback(made[2], made[1], made[1].contextData) end
]],
    new = [[]] },
  { id = "F13", file = "spec/helpers/apis.lua", desc = "tooltip post-calls for AllTypes never run",
    old = [[    for _, key in ipairs({ g.TooltipDataProcessor.AllTypes, kind }) do]],
    new = [[    for _, key in ipairs({ kind }) do]] },
  { id = "F14", file = "spec/helpers/ui.lua", desc = "CreateFrame is case-sensitive",
    old = [=[    local canonical = type(kind) == "string" and FRAME_TYPES[kind:lower()]]=],
    new = [=[    local canonical = type(kind) == "string" and kind:match("^%u%l") and FRAME_TYPES[kind:lower()]]=] },
  { id = "S01", file = "spec/helpers/bcglobals.lua", desc = "the global rule skips nested functions",
    old = [[      if type(k) == "proto" then scan(k) end]],
    new = [[]] },
  { id = "S02", file = "spec/helpers/bcglobals.lua", desc = "the global rule loses a global copied to a local",
    old = [=[    elseif op == "MOV" then
      held = global[d]]=],
    new = [[    elseif op == "MOV" then
      held = nil]] },
  { id = "G47", file = "PlayerCodex/Core/Guard.lua", desc = "recorded stack starts in Guard's own handler (the defect TASK-024 fixed)",
    old = [[pcall(debugstack, 3)]],
    new = [[pcall(debugstack, 2)]] },
  { id = "M01", file = "PlayerCodex/Locales/Locale.lua", desc = "Locale.number rounds x.5 down",
    old = [==[math.floor((tonumber(n) or 0) + 0.5)]==],
    new = [==[math.floor((tonumber(n) or 0) + 0.45)]==] },
  { id = "M03", file = "PlayerCodex/Locales/Locale.lua", desc = [==[BreakUpLargeNumbers returning nil prints "nil"]==],
    old = [==[if ok and s ~= nil then return sign .. tostring(s) end]==],
    new = [==[if ok then return sign .. tostring(s) end]==] },
  { id = "M05", file = "PlayerCodex/Locales/Locale.lua", desc = "positional detection only sees %1$",
    old = [==[if not fmt:find("%%%d+%$") then]==],
    new = [==[if not fmt:find("%%1%$") then]==] },
  { id = "M06", file = "PlayerCodex/Locales/Locale.lua", desc = "plural skips the format step for exactly one extra argument",
    old = [==[if select("#", ...) > 0 then return expand]==],
    new = [==[if select("#", ...) > 1 then return expand]==] },
  { id = "M07", file = "PlayerCodex/Locales/Locale.lua", desc = "plural form fallback drops the one form",
    old = [==[forms[rule(Locale.code, n)] or forms.other or forms.many or forms.one]==],
    new = [==[forms[rule(Locale.code, n)] or forms.other or forms.many]==] },
  { id = "M08", file = "PlayerCodex/Locales/Locale.lua", desc = "an empty plural translation is accepted",
    old = [==[elseif type(forms) == "string" and forms ~= "" then]==],
    new = [==[elseif type(forms) == "string" then]==] },
  { id = "M09", file = "PlayerCodex/Locales/Locale.lua", desc = "register accepts a non-table",
    old = [==[) or type(tbl) ~= "table" then return end]==],
    new = [==[) then return end]==] },
  { id = "M11", file = "PlayerCodex/Locales/Locale.lua", desc = "plural does not coerce its count",
    old = [==[  n = tonumber(n) or 0
  local text]==],
    new = [==[  local text]==] },
  { id = "Y01", file = "PlayerCodex/Core/Util.lua", desc = "trim strips leading spaces only",
    old = [==[s:match("^%s*(.*%S)")]==],
    new = [==[s:match("^ *(.*%S)")]==] },
  { id = "Y02", file = "PlayerCodex/Core/Util.lua", desc = "trim raises on a non-string that is not nil",
    old = [==[function Util.trim(s)
  if type(s) ~= "string" then return nil end]==],
    new = [==[function Util.trim(s)
  if s == nil then return nil end]==] },
  { id = "Y07", file = "PlayerCodex/Core/Util.lua", desc = "method calls a callable table as if it were a function",
    old = [==[if not ok or type(fn) ~= "function" then return nil end]==],
    new = [==[if not ok or fn == nil then return nil end]==] },
  { id = "Y08", file = "PlayerCodex/Core/Util.lua", desc = "call calls a callable table as if it were a function",
    old = [==[  if type(fn) ~= "function" then return nil end
  return unwrap(pcall(fn, ...))]==],
    new = [==[  if fn == nil then return nil end
  return unwrap(pcall(fn, ...))]==] },
  { id = "N14", file = "PlayerCodex/Core/Guard.lua", desc = "a non-string debugstack result is kept as the stack",
    old = [==[if ok and type(s) == "string" then stack = s end]==],
    new = [==[if ok then stack = s end]==] },
  { id = "N18", file = "PlayerCodex/Core/Guard.lua", desc = "the re-check is deferred by a second, not a frame",
    old = [==[timer.After(0, deferred)]==],
    new = [==[timer.After(1, deferred)]==] },
  { id = "N32", file = "PlayerCodex/Core/Guard.lua", desc = "a non-boolean canaccessvalue result reads as readable",
    old = [==[    return ok and r == true]==],
    new = [==[    return ok and r ~= false]==] },
  { id = "N33", file = "PlayerCodex/Core/Guard.lua", desc = "a non-boolean issecretvalue result reads as readable",
    old = [==[    return ok and r == false]==],
    new = [==[    return ok and r ~= true]==] },
  { id = "N35", file = "PlayerCodex/Core/Guard.lua", desc = "DebugReport always shows the Notes header",
    old = [==[if #notes > 0 then]==],
    new = [==[if #notes >= 0 then]==] },
  { id = "N38", file = "PlayerCodex/Core/Guard.lua", desc = "no check that C_Timer has an After function",
    old = [==[if type(timer) ~= "table" or type(timer.After) ~= "function" then return end]==],
    new = [==[if type(timer) ~= "table" then return end]==] },
  { id = "N39", file = "PlayerCodex/Core/Guard.lua", desc = "DebugReport shows an empty adapter list as blank, not none",
    old = [==[elseif #list > 0 then]==],
    new = [==[elseif #list >= 0 then]==] },
  { id = "N40", file = "PlayerCodex/Core/Guard.lua", desc = "a non-number time() result is stamped on the error",
    old = [==[if ok and type(t) == "number" then return t end]==],
    new = [==[if ok then return t end]==] },
  -- TASK-018: the locale key extractor (K), the locale checker (C) and the L-discipline
  -- over the addon (A). Killed by spec/tools/locale_keys_tool_spec.lua,
  -- spec/harness/locale_check_spec.lua and spec/addon/locale_keys_spec.lua.
  { id = "K01", file = "tools/locale-keys.lua", desc = "ns.L is not the locale table",
    old = [==[if isOp(toks[i - 1], ".") then return isName(toks[i - 2], "ns") end]==],
    new = [==[if isOp(toks[i - 1], ".") then return false end]==] },
  { id = "K02", file = "tools/locale-keys.lua", desc = "any obj.L is the locale table",
    old = [==[if isOp(toks[i - 1], ".") then return isName(toks[i - 2], "ns") end]==],
    new = [==[if isOp(toks[i - 1], ".") then return true end]==] },
  { id = "K03", file = "tools/locale-keys.lua", desc = "a function definition's parameter list reads as a call",
    old = [==[ and not isDefinition(toks, idx) then]==],
    new = [==[ then]==] },
  { id = "K04", file = "tools/locale-keys.lua", desc = "dotted L access is not reported",
    old = [==[out.dotted[#out.dotted + 1] = { line = tok.line, name = tok.v }]==],
    new = [==[local _ = tok]==] },
  { id = "K05", file = "tools/locale-keys.lua", desc = "the plural key is read from the first argument",
    old = [==[fr.locale == "plural" and (fr.args == 2 and isOp(toks[idx - 1], ","))]==],
    new = [==[fr.locale == "plural" and (fr.args == 1)]==] },
  { id = "K06", file = "tools/locale-keys.lua", desc = "a key need not be a lone literal (L[\"a\" .. b])",
    old = [==[return (alone and at) and true or false]==],
    new = [==[return at and true or false]==] },
  { id = "K07", file = "tools/locale-keys.lua", desc = "Locale.lua counts as a translation file",
    old = [==[ and rel ~= "Locales/Locale.lua"]==],
    new = [==[]==] },
  { id = "K08", file = "tools/locale-keys.lua", desc = "a plural and a plain key of the same text are one key",
    old = [==[local id = k.key .. (k.plural and "\0p" or "")]==],
    new = [==[local id = k.key]==] },
  { id = "K09", file = "tools/locale-keys.lua", desc = "the command succeeds on a tree with no Lua files",
    old = [==[  os.exit(1)]==],
    new = [==[  os.exit(0)]==] },
  { id = "K10", file = "tools/locale-keys.lua", desc = "a long string keeps its first newline",
    old = [==[local body = src:sub(after, e - 1):gsub("^\r?\n", "")]==],
    new = [==[local body = src:sub(after, e - 1)]==] },
  { id = "K11", file = "tools/locale-keys.lua", desc = "a long comment's lines are not counted",
    old = [==[        for _ in src:sub(i, e):gmatch("\n") do line = line + 1 end
        i = e + #close
      else]==],
    new = [==[        i = e + #close
      else]==] },
  { id = "C01", file = "spec/helpers/locale_check.lua", desc = "a translation may drop a conversion (missing %d)",
    old = [==[  if #got ~= #want then return #got .. " conversions, the key has " .. #want end
]==],
    new = [==[]==] },
  { id = "C02", file = "spec/helpers/locale_check.lua", desc = "plain conversions may change type or order",
    old = [==[      if c.spec ~= want[i].spec then]==],
    new = [==[      if false then]==] },
  { id = "C03", file = "spec/helpers/locale_check.lua", desc = "a positional conversion may be used twice",
    old = [==[    if seen[c.pos] then return "%" .. c.pos .. "$ used twice" end
]==],
    new = [==[]==] },
  { id = "C04", file = "spec/helpers/locale_check.lua", desc = "positional conversions accepted in a one-conversion plural",
    old = [==[local allowPositional = #LC.conversions(k.key) > 1]==],
    new = [==[local allowPositional = true]==] },
  { id = "C05", file = "spec/helpers/locale_check.lua", desc = "a plural form the language does not use is accepted",
    old = [==[    if not forms[f] then]==],
    new = [==[    if false then]==] },
  { id = "C06", file = "spec/helpers/locale_check.lua", desc = "a missing plural form is accepted",
    old = [==[    if v[f] == nil then report("plural form " .. f .. " missing: " .. k.key) end
]==],
    new = [==[]==] },
  { id = "C07", file = "spec/helpers/locale_check.lua", desc = "a missing key is accepted",
    old = [==[      report("missing: " .. K.line(k))]==],
    new = [==[      local _ = k]==] },
  { id = "C08", file = "spec/helpers/locale_check.lua", desc = "an extra key is accepted",
    old = [==[    if not want[key] then report("not a key: " .. tostring(key)) end
]==],
    new = [==[]==] },
  { id = "C09", file = "spec/helpers/locale_check.lua", desc = "text calls (SINKS) are not linted",
    old = [==[  if s.call and LC.SINKS[s.call] then return "shown by " .. s.call end
]==],
    new = [==[]==] },
  { id = "C10", file = "spec/helpers/locale_check.lua", desc = "stale ALLOW entries are not reported",
    old = [==[    if not used[a] then stale[#stale + 1] = describeEntry(a) end
]==],
    new = [==[]==] },
  { id = "C11", file = "spec/helpers/locale_check.lua", desc = "an ALLOW entry applies to every file",
    old = [==[if (a.file == "*" or a.file == rel) and matches(a) then]==],
    new = [==[if matches(a) then]==] },
  { id = "C12", file = "spec/helpers/locale_check.lua", desc = "an L key with a % is accepted",
    old = [==[    if k.key:find("%", 1, true) then return "an L key with a % (L shows it as it is: use Locale.format)" end
]==],
    new = [==[]==] },
  { id = "C13", file = "spec/helpers/locale_check.lua", desc = "a translation may keep the @@ context",
    old = [==[  if v:find("@@", 1, true) then report("keeps the @@ context: " .. k.key) end
]==],
    new = [==[]==] },
  { id = "C14", file = "spec/helpers/locale_check.lua", desc = "a stray % ends the scan instead of failing",
    old = [==[if not spec then return nil, "a stray % at " .. at end]==],
    new = [==[if not spec then return out end]==] },
  { id = "C15", file = "spec/helpers/locale_check.lua", desc = "a TOC line for a code outside the 10 is accepted",
    old = [==[      if not IS_CODE[code] then]==],
    new = [==[      if false then]==] },
  { id = "C16", file = "spec/helpers/locale_check.lua", desc = "the TOC needs no Notes- lines",
    old = [==[for _, kind in ipairs({ "Title", "Notes" }) do]==],
    new = [==[for _, kind in ipairs({ "Title" }) do]==] },
  { id = "C17", file = "spec/helpers/locale_check.lua", desc = "a file that registers no table is not named",
    old = [==[  if not registered then return report("registers no table for " .. client) end
]==],
    new = [==[]==] },
  { id = "C18", file = "spec/helpers/locale_check.lua", desc = "a % in the text of an L key is accepted",
    old = [==[    if v:find("%", 1, true) then report("a % in the text of a key without one (L shows it as it is): " .. k.key) end]==],
    new = [==[    local _ = v]==] },
  { id = "C19", file = "spec/helpers/locale_check.lua", desc = "a dynamic ALLOW entry covers every kind of dynamic key",
    old = [==[return function(a) return a.dynamic == what end]==],
    new = [==[return function(a) return a.dynamic ~= nil end]==] },
  { id = "C20", file = "spec/helpers/locale_check.lua", desc = "a table registered under the client's own code (esMX) is not seen",
    old = [==[if (c == ns.Locale.code or c == ns.Locale.client) and type(t) == "table" then]==],
    new = [==[if c == ns.Locale.code and type(t) == "table" then]==] },
  { id = "C21", file = "spec/helpers/locale_check.lua", desc = "a Locale.plural key with any conversion but %d is accepted",
    old = [==[      if c.spec == "d" then return nil end]==],
    new = [==[      if true then return nil end]==] },
  -- The test-quality review's fresh mutants of the extractor and the checker (survivors
  -- of the first catalog, killed by the specs added with them).
  { id = "K12", file = "tools/locale-keys.lua", desc = "the tokenizer reads no hex numbers (0x1F is 0 and a name)",
    old = [==[src:match("^0[xX]%x+", i) or ]==],
    new = [==[]==] },
  { id = "K13", file = "tools/locale-keys.lua", desc = "the tokenizer reads .. as two dots (a key after a concatenation is lost)",
    old = [==[src:match("^%.%.", i) or ]==],
    new = [==[]==] },
  { id = "K14", file = "tools/locale-keys.lua", desc = "the tokenizer reads ... as three dots",
    old = [==[local op = src:match("^%.%.%.", i) or ]==],
    new = [==[local op = ]==] },
  { id = "K15", file = "tools/locale-keys.lua", desc = "a plural key may follow anything but a comma (p .. \"%d x\" is a key)",
    old = [==[(fr.args == 2 and isOp(toks[idx - 1], ","))]==],
    new = [==[(fr.args == 2)]==] },
  { id = "K16", file = "tools/locale-keys.lua", desc = "keys sort by their raw text, not by their printed line",
    old = [==[return K.line(a) < K.line(b)]==],
    new = [==[return a.key < b.key]==] },
  { id = "K17", file = "tools/locale-keys.lua", desc = "table.concat is not looked through",
    old = [==[{ format = true, tostring = true, concat = true, gsub = true }]==],
    new = [==[{ format = true, tostring = true, gsub = true }]==] },
  { id = "K18", file = "tools/locale-keys.lua", desc = "tostring is not looked through",
    old = [==[{ format = true, tostring = true, concat = true, gsub = true }]==],
    new = [==[{ format = true, concat = true, gsub = true }]==] },
  { id = "K19", file = "tools/locale-keys.lua", desc = "gsub is not looked through",
    old = [==[{ format = true, tostring = true, concat = true, gsub = true }]==],
    new = [==[{ format = true, tostring = true, concat = true }]==] },
  { id = "K20", file = "tools/locale-keys.lua", desc = "string.format is not looked through",
    old = [==[{ format = true, tostring = true, concat = true, gsub = true }]==],
    new = [==[{ tostring = true, concat = true, gsub = true }]==] },
  { id = "K21", file = "tools/locale-keys.lua", desc = "a long string with CRLF keeps its carriage return",
    old = [==[gsub("^\r?\n", "")]==],
    new = [==[gsub("^\n", "")]==] },
  { id = "K22", file = "tools/locale-keys.lua", desc = "a backslash-newline in a short string is not counted as a line",
    old = [==[          if src:sub(j + 1, j + 1) == "\n" then line = line + 1 end
]==],
    new = [==[]==] },
  { id = "K23", file = "tools/locale-keys.lua", desc = "a literal in a call has the field the call is assigned to",
    old = [==[field = (field and not call) and field.name or nil,]==],
    new = [==[field = field and field.name,]==] },
  { id = "C22", file = "spec/helpers/locale_check.lua", desc = "a literal next to a [ or a ] alone is an index key",
    old = [==[if s.prev == "[" and s.after == "]" then return nil end]==],
    new = [==[if s.prev == "[" or s.after == "]" then return nil end]==] },
  { id = "C23", file = "spec/helpers/locale_check.lua", desc = "a single capital letter is a capitalised word",
    old = [==[s.value:match("^%u%l+$")]==],
    new = [==[s.value:match("^%u%l*$")]==] },
  { id = "C24", file = "spec/helpers/locale_check.lua", desc = "hits sort by line as text (10 before 2)",
    old = [==[if a.line ~= b.line then return a.line < b.line end]==],
    new = [==[if a.line ~= b.line then return tostring(a.line) < tostring(b.line) end]==] },
  { id = "C25", file = "spec/helpers/locale_check.lua", desc = "|n is not a separator in a literal",
    old = [==[:gsub("|A.-|a", "")
    :gsub("|n", " "))]==],
    new = [==[:gsub("|A.-|a", ""))]==] },
  { id = "C26", file = "spec/helpers/locale_check.lua", desc = "a texture escape (|T..|t) stays in the text",
    old = [==[:gsub("|T.-|t", "")]==],
    new = [==[]==] },
  { id = "C27", file = "spec/helpers/locale_check.lua", desc = "an atlas escape (|A..|a) stays in the text",
    old = [==[:gsub("|A.-|a", "")]==],
    new = [==[]==] },
  { id = "C28", file = "spec/helpers/locale_check.lua", desc = "a %% stays in the text",
    old = [==[s:gsub("%%%%", ""):]==],
    new = [==[s:]==] },
  { id = "C29", file = "spec/helpers/locale_check.lua", desc = "a colour start (|cAARRGGBB) stays in the text",
    old = [==[:gsub("|c%x%x%x%x%x%x%x%x", "")]==],
    new = [==[]==] },
  { id = "C30", file = "spec/helpers/locale_check.lua", desc = "a colour end (|r) stays in the text",
    old = [==[:gsub("|r", "")]==],
    new = [==[]==] },
  { id = "C31", file = "spec/helpers/locale_check.lua", desc = "a literal in a comparison is text",
    old = [==[  if s.prev == "==" or s.prev == "~=" or s.after == "==" or s.after == "~=" then return nil end
]==],
    new = [==[]==] },
  { id = "C32", file = "spec/helpers/locale_check.lua", desc = "the text fields (FIELDS) are not linted",
    old = [==[  if s.field and LC.FIELDS[s.field] then return "the " .. s.field .. " field" end
]==],
    new = [==[]==] },
  { id = "C33", file = "spec/helpers/locale_check.lua", desc = "a multi-word literal is not a phrase",
    old = [==[  if p:find("%s") then return "a phrase" end
]==],
    new = [==[]==] },
  { id = "C34", file = "spec/helpers/locale_check.lua", desc = "a capitalised word is not text",
    old = [==[  if not s.call and s.value:match("^%u%l+$") then return "a capitalised word" end
]==],
    new = [==[]==] },
  { id = "C35", file = "spec/helpers/locale_check.lua", desc = "a capitalised word in a call is text (CreateFrame(\"Frame\"))",
    old = [==[if not s.call and s.value]==],
    new = [==[if s.value]==] },
  { id = "C36", file = "spec/helpers/locale_check.lua", desc = "the key of L is text",
    old = [==[if s.wrapped or not p:find("%a") then return nil end]==],
    new = [==[if not p:find("%a") then return nil end]==] },
  -- Safety net for K.scan's structure (the mutants the refactor into helpers must keep killed).
  { id = "K24", file = "tools/locale-keys.lua", desc = "call(obj.Name, ...) takes the name after the first comma",
    old = [==[elseif f.name == "call" and commas == 0 and tj.t == "name" then]==],
    new = [==[elseif f.name == "call" and commas == 1 and tj.t == "name" then]==] },
  { id = "K25", file = "tools/locale-keys.lua", desc = "the argument position of a method call is not shifted past the object and the name",
    old = [==[if nameTok then return nameTok.v, f.args - shift end]==],
    new = [==[if nameTok then return nameTok.v, f.args end]==] },
  { id = "K26", file = "tools/locale-keys.lua", desc = "a table inside a call does not end the search for the call",
    old = [==[if f.open ~= "(" then break end]==],
    new = [==[if false then break end]==] },
  { id = "K27", file = "tools/locale-keys.lua", desc = "a field outlives the table that holds it",
    old = [==[if depth < field.depth then return true end]==],
    new = [==[]==] },
  { id = "K28", file = "tools/locale-keys.lua", desc = "a semicolon does not end a field",
    old = [==[(tok.v == "," or tok.v == ";") then return true end]==],
    new = [==[(tok.v == ",") then return true end]==] },
  { id = "K29", file = "tools/locale-keys.lua", desc = "a statement keyword does not end a field",
    old = [==[  if tok.t == "name" and KEYWORDS[tok.v] and not EXPR_WORDS[tok.v] then return true end
]==],
    new = [==[]==] },
  { id = "K30", file = "tools/locale-keys.lua", desc = "the end of a value does not end a field (the next statement's literals keep the field)",
    old = [==[  return tok.t ~= "op" and not EXPR_WORDS[tok.v] and prev ~= nil and valueEnd(prev)
    and not CONTINUE[prev.v]]==],
    new = [==[  return false]==] },
  { id = "K31", file = "tools/locale-keys.lua", desc = "a, b = x, y sets a field for each value",
    old = [==[if (not fr or fr.open ~= "{") and isOp(toks[j - 1], ",") then return nil end]==],
    new = [==[]==] },
  { id = "K32", file = "tools/locale-keys.lua", desc = "the target of x.y.z = ... is read as the last name only",
    old = [==[while isName(toks[j]) and (isOp(toks[j - 1], ".") or isOp(toks[j - 1], ":")) and isName(toks[j - 2]) do]==],
    new = [==[while false do]==] },
  { id = "K33", file = "tools/locale-keys.lua", desc = "the parenthesis after a keyword (if (...), return (...)) is a call of the keyword",
    old = [==[isName(prev) and not KEYWORDS[prev.v] and not isDefinition(toks, idx)]==],
    new = [==[isName(prev) and not isDefinition(toks, idx)]==] },
  { id = "K34", file = "tools/locale-keys.lua", desc = "a method call's name is read before the second comma, not after the first",
    old = [==[if commas >= shift then break end]==],
    new = [==[if commas >= 1 then break end]==] },
  { id = "K35", file = "tools/locale-keys.lua", desc = "argument numbering starts at 0",
    old = [==[local f = { open = tok.v, start = idx, args = 1 }]==],
    new = [==[local f = { open = tok.v, start = idx, args = 0 }]==] },
  -- Second test-quality review of TASK-018 (iteration 2): the helpers' own branches.
  { id = "K36", file = "tools/locale-keys.lua", desc = "a field does not continue after `and`",
    old = [==[local CONTINUE = { ["and"] = true, ["or"] = true, ["not"] = true }]==],
    new = [==[local CONTINUE = { ["or"] = true, ["not"] = true }]==] },
  { id = "K37", file = "tools/locale-keys.lua", desc = "a field does not continue after `or`",
    old = [==[local CONTINUE = { ["and"] = true, ["or"] = true, ["not"] = true }]==],
    new = [==[local CONTINUE = { ["and"] = true, ["not"] = true }]==] },
  { id = "K38", file = "tools/locale-keys.lua", desc = "a field does not continue after `not`",
    old = [==[local CONTINUE = { ["and"] = true, ["or"] = true, ["not"] = true }]==],
    new = [==[local CONTINUE = { ["and"] = true, ["or"] = true }]==] },
  { id = "K39", file = "tools/locale-keys.lua", desc = "a field after a positional entry of its table is lost (only a parenthesis frame exempts)",
    old = [==[fr.open ~= "{") and isOp(toks[j - 1], ",")]==],
    new = [==[fr.open ~= "(") and isOp(toks[j - 1], ",")]==] },
  { id = "K40", file = "tools/locale-keys.lua", desc = "a plural key may sit at any argument from the second on",
    old = [==[(fr.args == 2 and isOp(toks[idx - 1], ","))]==],
    new = [==[(fr.args >= 2 and isOp(toks[idx - 1], ","))]==] },
  { id = "K41", file = "tools/locale-keys.lua", desc = "a method call with no readable name has no call name",
    old = [==[return f.name, f.args -- the name itself, or no name to read]==],
    new = [==[return nil, nil -- the name itself, or no name to read]==] },
  { id = "K42", file = "tools/locale-keys.lua", desc = "an L after a colon (the end of a label) is not the locale table",
    old = [==[  if isOp(toks[i - 1], ".") then return isName(toks[i - 2], "ns") end]==],
    new = [==[  if isOp(toks[i - 1], ":") then return false end
  if isOp(toks[i - 1], ".") then return isName(toks[i - 2], "ns") end]==] },
  { id = "A01", file = "PlayerCodex/Core/Guard.lua", desc = "a user-facing literal outside L (the client line)",
    old = [==[return Locale.format("Client: %s (build %s, interface %s)"]==],
    new = [==[return string.format("Client: %s (build %s, interface %s)"]==] },
  -- TASK-004: Client (CL), Names (NM), the client fakes (F15-F21), the read listing (S03).
  { id = "CL01", file = "PlayerCodex/Core/Client.lua", desc = "Forever detection without the nil guard (nil == nil is Forever)",
    old = [==[Client.IS_FOREVER = WOW_PROJECT_CAMELOT ~= nil and WOW_PROJECT_ID == WOW_PROJECT_CAMELOT]==],
    new = [==[Client.IS_FOREVER = WOW_PROJECT_ID == WOW_PROJECT_CAMELOT]==] },
  { id = "CL02", file = "PlayerCodex/Core/Client.lua", desc = "Retail detection without the nil guard",
    old = [==[Client.IS_RETAIL = WOW_PROJECT_MAINLINE ~= nil and WOW_PROJECT_ID == WOW_PROJECT_MAINLINE]==],
    new = [==[Client.IS_RETAIL = WOW_PROJECT_ID == WOW_PROJECT_MAINLINE]==] },
  { id = "CL03", file = "PlayerCodex/Core/Client.lua", desc = "every client that is not Retail is Forever",
    old = [==[Client.IS_FOREVER = WOW_PROJECT_CAMELOT ~= nil and WOW_PROJECT_ID == WOW_PROJECT_CAMELOT]==],
    new = [==[Client.IS_FOREVER = WOW_PROJECT_ID ~= WOW_PROJECT_MAINLINE]==] },
  { id = "CL04", file = "PlayerCodex/Core/Client.lua", desc = "Forever wherever WOW_PROJECT_CAMELOT exists",
    old = [==[Client.IS_FOREVER = WOW_PROJECT_CAMELOT ~= nil and WOW_PROJECT_ID == WOW_PROJECT_CAMELOT]==],
    new = [==[Client.IS_FOREVER = WOW_PROJECT_CAMELOT ~= nil]==] },
  { id = "CL05", file = "PlayerCodex/Core/Client.lua", desc = "Retail is every client that is not Forever",
    old = [==[Client.IS_RETAIL = WOW_PROJECT_MAINLINE ~= nil and WOW_PROJECT_ID == WOW_PROJECT_MAINLINE]==],
    new = [==[Client.IS_RETAIL = not Client.IS_FOREVER]==] },
  { id = "CL06", file = "PlayerCodex/Core/Client.lua", desc = "Supported ignores Retail",
    old = [==[  return Client.IS_FOREVER or Client.IS_RETAIL]==], new = [==[  return Client.IS_FOREVER]==] },
  { id = "CL07", file = "PlayerCodex/Core/Client.lua", desc = "Supported ignores Forever",
    old = [==[  return Client.IS_FOREVER or Client.IS_RETAIL]==], new = [==[  return Client.IS_RETAIL]==] },
  { id = "CL08", file = "PlayerCodex/Core/Client.lua", desc = "every client is supported (Classic included)",
    old = [==[  return Client.IS_FOREVER or Client.IS_RETAIL]==], new = [==[  return true]==] },
  { id = "CL09", file = "PlayerCodex/Core/Client.lua", desc = "surnames on Retail when RegionalUniqueNamesEnabled says so",
    old = [==[  if not Client.IS_FOREVER then return false end
]==], new = [==[]==] },
  { id = "CL10", file = "PlayerCodex/Core/Client.lua", desc = "a failing or missing RegionalUniqueNamesEnabled raises",
    old = [==[  local ok, on = pcall(RegionalUniqueNamesEnabled)]==],
    new = [==[  local ok, on = true, RegionalUniqueNamesEnabled()]==] },
  { id = "CL11", file = "PlayerCodex/Core/Client.lua", desc = "RegionalUniqueNamesEnabled's result is compared unvetted",
    old = [==[  return ok and Guard.CanRead(on) and on == true]==], new = [==[  return ok and on == true]==] },
  { id = "CL12", file = "PlayerCodex/Core/Client.lua", desc = "any truthy RegionalUniqueNamesEnabled result means surnames",
    old = [==[  return ok and Guard.CanRead(on) and on == true]==],
    new = [==[  return ok and Guard.CanRead(on) and not not on]==] },
  { id = "CL13", file = "PlayerCodex/Core/Client.lua", desc = "the player's realm is never cached",
    old = [==[  if realm == nil then]==], new = [==[  if true then]==] },
  { id = "CL14", file = "PlayerCodex/Core/Client.lua", desc = "an empty realm is cached",
    old = [==[    if ok and Guard.CanRead(r) and type(r) == "string" and r ~= "" then realm = r end]==],
    new = [==[    if ok and Guard.CanRead(r) and type(r) == "string" then realm = r end]==] },
  { id = "CL15", file = "PlayerCodex/Core/Client.lua", desc = "the realm is kept unvetted",
    old = [==[    if ok and Guard.CanRead(r) and type(r) == "string" and r ~= "" then realm = r end]==],
    new = [==[    if ok and type(r) == "string" and r ~= "" then realm = r end]==] },
  { id = "CL16", file = "PlayerCodex/Core/Client.lua", desc = "a failing or missing GetNormalizedRealmName raises",
    old = [==[    local ok, r = pcall(GetNormalizedRealmName)]==],
    new = [==[    local ok, r = true, GetNormalizedRealmName()]==] },
  { id = "CL17", file = "PlayerCodex/Core/Client.lua", desc = "a non-string realm is kept",
    old = [==[    if ok and Guard.CanRead(r) and type(r) == "string" and r ~= "" then realm = r end]==],
    new = [==[    if ok and Guard.CanRead(r) and r ~= "" then realm = r end]==] },
  { id = "CL18", file = "PlayerCodex/Core/Client.lua", desc = "the realm is asked once only (nil before PLAYER_LOGIN sticks)",
    old = [==[  if realm == nil then]==], new = [==[  if realm == nil and not Client.asked then Client.asked = true]==] },
  { id = "CL19", file = "PlayerCodex/Core/Client.lua", desc = "a missing RegionalUniqueNamesEnabled means surnames",
    old = [==[  local ok, on = pcall(RegionalUniqueNamesEnabled)]==],
    new = [==[  local ok, on = pcall(RegionalUniqueNamesEnabled or function() return true end)]==] },

  { id = "NM01", file = "PlayerCodex/Core/Names.lua", desc = "Forever: the hyphen does not separate",
    old = [==[  local tidy = trim((s:gsub("[%s%-]+", " ")))]==], new = [==[  local tidy = trim((s:gsub("%s+", " ")))]==] },
  { id = "NM02", file = "PlayerCodex/Core/Names.lua", desc = "Forever: only the space separates (no tab or newline)",
    old = [==[  local tidy = trim((s:gsub("[%s%-]+", " ")))]==], new = [==[  local tidy = trim((s:gsub("[ %-]+", " ")))]==] },
  { id = "NM03", file = "PlayerCodex/Core/Names.lua", desc = "Forever: separator runs are not collapsed",
    old = [==[  local tidy = trim((s:gsub("[%s%-]+", " ")))]==], new = [==[  local tidy = trim((s:gsub("[%s%-]", " ")))]==] },
  { id = "NM04", file = "PlayerCodex/Core/Names.lua", desc = "Forever: not trimmed",
    old = [==[  local tidy = trim((s:gsub("[%s%-]+", " ")))]==], new = [==[  local tidy = (s:gsub("[%s%-]+", " "))]==] },
  { id = "NM05", file = "PlayerCodex/Core/Names.lua", desc = "Forever: a blank name keys as the empty string",
    old = [==[  if tidy == "" then return nil end
]==], new = [==[]==] },
  { id = "NM06", file = "PlayerCodex/Core/Names.lua", desc = "Forever: every name has a surname",
    old = [==[  return tidy, tidy:find(" ", 1, true) ~= nil]==], new = [==[  return tidy, true]==] },
  { id = "NM07", file = "PlayerCodex/Core/Names.lua", desc = "Forever: hasSecondPart is a position or nil, not a boolean",
    old = [==[  return tidy, tidy:find(" ", 1, true) ~= nil]==], new = [==[  return tidy, tidy:find(" ", 1, true)]==] },
  { id = "NM08", file = "PlayerCodex/Core/Names.lua", desc = "Forever: the key is the first name only",
    old = [==[  return tidy, tidy:find(" ", 1, true) ~= nil]==],
    new = [==[  return tidy:match("^%S+"), tidy:find(" ", 1, true) ~= nil]==] },
  { id = "NM09", file = "PlayerCodex/Core/Names.lua", desc = "realm form: split at the last hyphen",
    old = [==[  local name, realm = s:match("^([^%-]*)%-(.*)$")]==], new = [==[  local name, realm = s:match("^(.*)%-(.-)$")]==] },
  { id = "NM10", file = "PlayerCodex/Core/Names.lua", desc = "realm form: spaces kept in the realm",
    old = [==[  return (r:gsub("[%s%-%.]", ""))]==], new = [==[  return (r:gsub("[%-%.]", ""))]==] },
  { id = "NM11", file = "PlayerCodex/Core/Names.lua", desc = "realm form: hyphens kept in the realm",
    old = [==[  return (r:gsub("[%s%-%.]", ""))]==], new = [==[  return (r:gsub("[%s%.]", ""))]==] },
  { id = "NM12", file = "PlayerCodex/Core/Names.lua", desc = "realm form: periods kept in the realm",
    old = [==[  return (r:gsub("[%s%-%.]", ""))]==], new = [==[  return (r:gsub("[%s%-]", ""))]==] },
  { id = "NM13", file = "PlayerCodex/Core/Names.lua", desc = "realm form: apostrophes stripped too",
    old = [==[  return (r:gsub("[%s%-%.]", ""))]==], new = [==[  return (r:gsub("[%s%-%.']", ""))]==] },
  { id = "NM14", file = "PlayerCodex/Core/Names.lua", desc = "realm form: the name is not trimmed",
    old = [==[  name = trim(name or s)]==], new = [==[  name = name or s]==] },
  { id = "NM15", file = "PlayerCodex/Core/Names.lua", desc = "realm form: a name with whitespace keys",
    old = [==[  if name == "" or name:find("%s") then return nil end]==], new = [==[  if name == "" then return nil end]==] },
  { id = "NM16", file = "PlayerCodex/Core/Names.lua", desc = "realm form: an empty name keys",
    old = [==[  if name == "" or name:find("%s") then return nil end]==], new = [==[  if name:find("%s") then return nil end]==] },
  { id = "NM17", file = "PlayerCodex/Core/Names.lua", desc = "realm form: a missing realm is not the player's",
    old = [==[  if realm == "" then
    local own = playerRealm()]==], new = [==[  if false then
    local own = playerRealm()]==] },
  { id = "NM18", file = "PlayerCodex/Core/Names.lua", desc = "realm form: the player's realm is not made bare",
    old = [==[    realm = bareRealm(own)]==], new = [==[    realm = own]==] },
  { id = "NM19", file = "PlayerCodex/Core/Names.lua", desc = "realm form: the player's realm is used unvetted",
    old = [==[    if not canRead(own) or type(own) ~= "string" then return nil end]==],
    new = [==[    if type(own) ~= "string" then return nil end]==] },
  { id = "NM20", file = "PlayerCodex/Core/Names.lua", desc = "realm form: a non-string player realm is used",
    old = [==[    if not canRead(own) or type(own) ~= "string" then return nil end]==],
    new = [==[    if not canRead(own) then return nil end]==] },
  { id = "NM21", file = "PlayerCodex/Core/Names.lua", desc = "realm form: a player realm that is empty once bare gives a half key",
    old = [==[    if realm == "" then return nil end
]==], new = [==[]==] },
  { id = "NM22", file = "PlayerCodex/Core/Names.lua", desc = "realm form: hasSecondPart is false",
    old = [==[  return name .. "-" .. realm, true]==], new = [==[  return name .. "-" .. realm, false]==] },
  { id = "NM23", file = "PlayerCodex/Core/Names.lua", desc = "realm form: the realm is dropped from the key",
    old = [==[  return name .. "-" .. realm, true]==], new = [==[  return name, true]==] },
  { id = "NM24", file = "PlayerCodex/Core/Names.lua", desc = "memo cap 511",
    old = [==[local MEMO_SIZE = 512]==], new = [==[local MEMO_SIZE = 511]==] },
  { id = "NM25", file = "PlayerCodex/Core/Names.lua", desc = "memo cap 513",
    old = [==[local MEMO_SIZE = 512]==], new = [==[local MEMO_SIZE = 513]==] },
  { id = "NM26", file = "PlayerCodex/Core/Names.lua", desc = "memo cleared one entry late",
    old = [==[  if memoCount >= MEMO_SIZE then clearMemo() end]==], new = [==[  if memoCount > MEMO_SIZE then clearMemo() end]==] },
  { id = "NM27", file = "PlayerCodex/Core/Names.lua", desc = "memo never cleared (unbounded)",
    old = [==[  if memoCount >= MEMO_SIZE then clearMemo() end
]==], new = [==[]==] },
  { id = "NM28", file = "PlayerCodex/Core/Names.lua", desc = "clearing the memo keeps its entries",
    old = [==[local function clearMemo()
  memoKey, memoHas, memoCount = {}, {}, 0]==], new = [==[local function clearMemo()
  memoCount = 0]==] },
  { id = "NM29", file = "PlayerCodex/Core/Names.lua", desc = "clearing the memo keeps its count",
    old = [==[local function clearMemo()
  memoKey, memoHas, memoCount = {}, {}, 0]==], new = [==[local function clearMemo()
  memoKey, memoHas = {}, {}]==] },
  { id = "NM30", file = "PlayerCodex/Core/Names.lua", desc = "the memo stores nothing",
    old = [==[  memoKey[s], memoHas[s], memoCount = key, has, memoCount + 1]==], new = [==[  memoCount = memoCount + 1]==] },
  { id = "NM31", file = "PlayerCodex/Core/Names.lua", desc = "the memo count never grows",
    old = [==[  memoKey[s], memoHas[s], memoCount = key, has, memoCount + 1]==], new = [==[  memoKey[s], memoHas[s] = key, has]==] },
  { id = "NM32", file = "PlayerCodex/Core/Names.lua", desc = "a memo hit loses hasSecondPart",
    old = [==[  if key ~= nil then return key, memoHas[s] end]==], new = [==[  if key ~= nil then return key, true end]==] },
  { id = "NM33", file = "PlayerCodex/Core/Names.lua", desc = "the memo is never hit",
    old = [==[  if key ~= nil then return key, memoHas[s] end]==], new = [==[  if false then return key, memoHas[s] end]==] },
  { id = "NM34", file = "PlayerCodex/Core/Names.lua", desc = "no readability check",
    old = [==[  return parts ~= nil and canRead(s) and type(s) == "string"]==], new = [==[  return parts ~= nil and type(s) == "string"]==] },
  { id = "NM35", file = "PlayerCodex/Core/Names.lua", desc = "any type is taken for a name",
    old = [==[  return parts ~= nil and canRead(s) and type(s) == "string"]==], new = [==[  return parts ~= nil and canRead(s) and s ~= nil]==] },
  { id = "NM36", file = "PlayerCodex/Core/Names.lua", desc = "used before Init (raises)",
    old = [==[  return parts ~= nil and canRead(s) and type(s) == "string"]==], new = [==[  return canRead(s) and type(s) == "string"]==] },
  { id = "NM37", file = "PlayerCodex/Core/Names.lua", desc = "an unreadable or non-string input gives nil, nil",
    old = [==[  if not readable(s) then return nil, false end]==], new = [==[  if not readable(s) then return nil end]==] },
  { id = "NM38", file = "PlayerCodex/Core/Names.lua", desc = "a string that is no name gives nil, nil",
    old = [==[  if shown == nil then return nil, false end]==], new = [==[  if shown == nil then return nil end]==] },
  { id = "NM39", file = "PlayerCodex/Core/Names.lua", desc = "the key is not case-folded",
    old = [==[  key = fold(shown)]==], new = [==[  key = shown]==] },
  { id = "NM40", file = "PlayerCodex/Core/Names.lua", desc = "the key is lower-cased in ASCII only",
    old = [==[  key = fold(shown)]==], new = [==[  key = shown:lower()]==] },
  { id = "NM41", file = "PlayerCodex/Core/Names.lua", desc = "Init: any truthy surnames picks the Forever form",
    old = [==[  if opts.surnames == true then]==], new = [==[  if opts.surnames then]==] },
  { id = "NM42", file = "PlayerCodex/Core/Names.lua", desc = "Init: canRead is optional",
    old = [==[  if type(opts) ~= "table" or type(opts.canRead) ~= "function" then return false end]==],
    new = [==[  if type(opts) ~= "table" then return false end]==] },
  { id = "NM43", file = "PlayerCodex/Core/Names.lua", desc = "Init: the realm form without a playerRealm function",
    old = [==[  elseif type(opts.playerRealm) == "function" then]==], new = [==[  elseif true then]==] },
  { id = "NM44", file = "PlayerCodex/Core/Names.lua", desc = "Init: a failed Init keeps the previous configuration",
    old = [==[  parts, playerRealm, canRead = nil, nil, nil
  clearMemo()]==], new = [==[  clearMemo()]==] },
  { id = "NM45", file = "PlayerCodex/Core/Names.lua", desc = "Init: the memo survives a new Init",
    old = [==[  parts, playerRealm, canRead = nil, nil, nil
  clearMemo()]==], new = [==[  parts, playerRealm, canRead = nil, nil, nil]==] },
  { id = "NM46", file = "PlayerCodex/Core/Names.lua", desc = "FromParts: the second part is used unvetted",
    old = [==[  if not readable(name) or not canRead(second) or trim(name) == "" then return nil end]==],
    new = [==[  if not readable(name) or trim(name) == "" then return nil end]==] },
  { id = "NM47", file = "PlayerCodex/Core/Names.lua", desc = "FromParts: a blank name keys the second part alone",
    old = [==[  if not readable(name) or not canRead(second) or trim(name) == "" then return nil end]==],
    new = [==[  if not readable(name) or not canRead(second) then return nil end]==] },
  { id = "NM48", file = "PlayerCodex/Core/Names.lua", desc = "FromParts: the second part is ignored",
    old = [==[  return name .. "-" .. second]==], new = [==[  return name]==] },
  { id = "NM49", file = "PlayerCodex/Core/Names.lua", desc = "FromParts: a nil second part gives no key",
    old = [==[  if second == nil then return name end]==], new = [==[  if second == nil then return nil end]==] },
  { id = "NM50", file = "PlayerCodex/Core/Names.lua", desc = "FromParts: a second part that is not a string is joined",
    old = [==[  if type(second) ~= "string" then return nil end
]==], new = [==[]==] },
  { id = "NM51", file = "PlayerCodex/Core/Names.lua", desc = "FromParts: the parts are joined with a space",
    old = [==[  return name .. "-" .. second]==], new = [==[  return name .. " " .. second]==] },
  { id = "NM52", file = "PlayerCodex/Core/Names.lua", desc = "FromChatSender keys nothing",
    old = [==[  return Names.Key(sender)]==], new = [==[  return nil, false]==] },
  { id = "NM53", file = "PlayerCodex/Core/Names.lua", desc = "FromLink: the link type is not anchored (BNplayer, leading text)",
    old = [==[  return Names.Key(linkData:match("^player:([^:]*)"))]==], new = [==[  return Names.Key(linkData:match("player:([^:]*)"))]==] },
  { id = "NM54", file = "PlayerCodex/Core/Names.lua", desc = "FromLink: the lineID and later fields stay in the name",
    old = [==[  return Names.Key(linkData:match("^player:([^:]*)"))]==], new = [==[  return Names.Key(linkData:match("^player:(.*)"))]==] },
  { id = "NM55", file = "PlayerCodex/Core/Names.lua", desc = "FromLink: playerCommunity and playerGM links key too",
    old = [==[  return Names.Key(linkData:match("^player:([^:]*)"))]==], new = [==[  return Names.Key(linkData:match("^player%a*:([^:]*)"))]==] },
  { id = "NM56", file = "PlayerCodex/Core/Names.lua", desc = "FromLink: the link data is used unvetted",
    old = [==[  if not readable(linkData) then return nil, false end]==], new = [==[  if type(linkData) ~= "string" then return nil, false end]==] },
  { id = "NM57", file = "PlayerCodex/Core/Names.lua", desc = "Display folds the case",
    old = [==[  return (parts(s))]==], new = [==[  return fold((parts(s)))]==] },
  { id = "NM58", file = "PlayerCodex/Core/Names.lua", desc = "Display also returns hasSecondPart",
    old = [==[  return (parts(s))]==], new = [==[  return parts(s)]==] },
  { id = "NM59", file = "PlayerCodex/Core/Names.lua", desc = "Display without its no-name guard (raises)",
    old = [==[  if s == nil then return nil end
]==], new = [==[]==] },
  { id = "NM60", file = "PlayerCodex/Core/Names.lua", desc = "the memo state leaks as globals (NFR-003)",
    old = [==[local memoKey, memoHas, memoCount = {}, {}, 0]==], new = [==[memoKey, memoHas, memoCount = {}, {}, 0]==] },
  { id = "NM61", file = "PlayerCodex/Core/Names.lua", desc = "Names reads the client's realm itself (not pure, DR-003)",
    old = [==[    local own = playerRealm()]==],
    new = [==[    local own = GetNormalizedRealmName and GetNormalizedRealmName() or playerRealm()]==] },

  { id = "F15", file = "spec/helpers/apis.lua", desc = "GetNormalizedRealmName answers before PLAYER_LOGIN",
    old = [==[    if not fake.loggedIn then return nil end
]==], new = [==[]==] },
  { id = "F16", file = "spec/helpers/apis.lua", desc = "GetNormalizedRealmName keeps the spaces",
    old = [==[    return (realm:gsub("[%s%-%.]", ""))]==], new = [==[    return (realm:gsub("[%-%.]", ""))]==] },
  { id = "F17", file = "spec/helpers/apis.lua", desc = "live Retail has RegionalUniqueNamesEnabled",
    old = [==[  retail = { project = 1, build]==], new = [==[  retail = { project = 1, regionalNames = true, build]==] },
  { id = "F18", file = "spec/helpers/apis.lua", desc = "Forever runs the Mainline project id",
    old = [==[  forever = { project = 18,]==], new = [==[  forever = { project = 1,]==] },
  { id = "F19", file = "spec/helpers/ui.lua", desc = "PLAYER_LOGIN does not mark the login",
    old = [==[    if event == "PLAYER_LOGIN" then fake.loggedIn = true end
]==], new = [==[]==] },
  { id = "F20", file = "spec/helpers/apis.lua", desc = "Forever has no WOW_PROJECT_CAMELOT",
    old = [==[camelot = true, ]==], new = [==[]==] },
  { id = "F21", file = "spec/helpers/apis.lua", desc = "RegionalUniqueNamesEnabled ignores fake.regionalNames",
    old = [==[      local v = fake.regionalNames]==], new = [==[      local v = true]==] },
  { id = "S03", file = "spec/helpers/bcreads.lua", desc = "the read listing skips nested functions",
    old = [==[  if funcinfo(fn).children then]==], new = [==[  if false then]==] },
  -- TASK-004 fresh probes (spec/MUTATION_LOG.md, "Fresh probes"), kept in the catalog.
  { id = "CL20", file = "PlayerCodex/Core/Client.lua", desc = "anything but false from RegionalUniqueNamesEnabled means surnames",
    old = [==[  return ok and Guard.CanRead(on) and on == true]==], new = [==[  return ok and Guard.CanRead(on) and on ~= false]==] },
  { id = "CL21", file = "PlayerCodex/Core/Client.lua", desc = "UsesSurnames ignores whether the call failed (error(true) means surnames)",
    old = [==[  return ok and Guard.CanRead(on) and on == true]==], new = [==[  return Guard.CanRead(on) and on == true]==] },
  { id = "CL22", file = "PlayerCodex/Core/Client.lua", desc = "PlayerRealm keeps the error message of a failing client",
    old = [==[    if ok and Guard.CanRead(r) and type(r) == "string" and r ~= "" then realm = r end]==],
    new = [==[    if Guard.CanRead(r) and type(r) == "string" and r ~= "" then realm = r end]==] },
  { id = "CL23", file = "PlayerCodex/Core/Client.lua", desc = "UsesSurnames is nil, not false, off Forever",
    old = [==[  if not Client.IS_FOREVER then return false end]==], new = [==[  if not Client.IS_FOREVER then return nil end]==] },
  { id = "NM62", file = "PlayerCodex/Core/Names.lua", desc = "realm form: an empty name before the hyphen does not match the split",
    old = [==[  local name, realm = s:match("^([^%-]*)%-(.*)$")]==], new = [==[  local name, realm = s:match("^([^%-]+)%-(.*)$")]==] },
  { id = "NM63", file = "PlayerCodex/Core/Names.lua", desc = "realm form: the whole input is the name",
    old = [==[  name = trim(name or s)]==], new = [==[  name = trim(s)]==] },
  { id = "NM64", file = "PlayerCodex/Core/Names.lua", desc = "realm form: the given realm is not made bare",
    old = [==[  realm = bareRealm(realm or "")]==], new = [==[  realm = realm or ""]==] },
  { id = "NM65", file = "PlayerCodex/Core/Names.lua", desc = "FromParts: a whitespace-only name is not blank",
    old = [==[  if not readable(name) or not canRead(second) or trim(name) == "" then return nil end]==],
    new = [==[  if not readable(name) or not canRead(second) or name == "" then return nil end]==] },
  { id = "NM66", file = "PlayerCodex/Core/Names.lua", desc = "Display folds the input before reading it",
    old = [==[  return (parts(s))]==], new = [==[  return (parts(fold(s)))]==] },
  { id = "NM68", file = "PlayerCodex/Core/Names.lua", desc = "realm form: whitespace from the third byte on only",
    old = [==[  if name == "" or name:find("%s") then return nil end]==], new = [==[  if name == "" or name:find("%s", 3) then return nil end]==] },
  { id = "NM69", file = "PlayerCodex/Core/Names.lua", desc = "the memo keeps the shown name, not the folded key",
    old = [==[  memoKey[s], memoHas[s], memoCount = key, has, memoCount + 1]==],
    new = [==[  memoKey[s], memoHas[s], memoCount = shown, has, memoCount + 1]==] },
  { id = "NM70", file = "PlayerCodex/Core/Names.lua", desc = "FromLink: the colon after the link type is not required",
    old = [==[  return Names.Key(linkData:match("^player:([^:]*)"))]==], new = [==[  return Names.Key(linkData:match("^player:?([^:]*)"))]==] },
  { id = "NM71", file = "PlayerCodex/Core/Names.lua", desc = "Init: the realm form also takes a non-function playerRealm",
    old = [==[  elseif type(opts.playerRealm) == "function" then]==], new = [==[  elseif opts.playerRealm ~= nil then]==] },
  { id = "NM72", file = "PlayerCodex/Core/Names.lua", desc = "Forever: only space, tab and newline separate (not CR, FF or VT)",
    old = [==[  local tidy = trim((s:gsub("[%s%-]+", " ")))]==], new = [==[  local tidy = trim((s:gsub("[ \t\n%-]+", " ")))]==] },
  { id = "NM73", file = "PlayerCodex/Core/Names.lua", desc = "realm form: only space, tab and newline make a name invalid",
    old = [==[  if name == "" or name:find("%s") then return nil end]==], new = [==[  if name == "" or name:find("[ \t\n]") then return nil end]==] },
  { id = "NM74", file = "PlayerCodex/Core/Names.lua", desc = "realm form: only space, tab and newline are stripped from the realm",
    old = [==[  return (r:gsub("[%s%-%.]", ""))]==], new = [==[  return (r:gsub("[ \t\n%-%.]", ""))]==] },
  -- The second test-quality review's fresh probes (the vet-before-use ordering, the
  -- link type's case, the separator class, one-letter names).
  { id = "NM75", file = "PlayerCodex/Core/Names.lua", desc = "FromLink: the link type is case-insensitive in its first letter",
    old = [==[  return Names.Key(linkData:match("^player:([^:]*)"))]==], new = [==[  return Names.Key(linkData:match("^[pP]layer:([^:]*)"))]==] },
  { id = "NM76", file = "PlayerCodex/Core/Names.lua", desc = "Forever: an underscore separates the parts",
    old = [==[  local tidy = trim((s:gsub("[%s%-]+", " ")))]==], new = [==[  local tidy = trim((s:gsub("[%s%-_]+", " ")))]==] },
  { id = "NM77", file = "PlayerCodex/Core/Names.lua", desc = "Forever: a one-character name gives no key",
    old = [==[  if tidy == "" then return nil end]==], new = [==[  if #tidy < 2 then return nil end]==] },
  { id = "NM78", file = "PlayerCodex/Core/Names.lua", desc = "readable: the type is checked before the value is vetted (a non-string secret is never vetted)",
    old = [==[  return parts ~= nil and canRead(s) and type(s) == "string"]==],
    new = [==[  return parts ~= nil and type(s) == "string" and canRead(s)]==] },
  { id = "NM79", file = "PlayerCodex/Core/Names.lua", desc = "realm form: the player's realm type is checked before it is vetted",
    old = [==[    if not canRead(own) or type(own) ~= "string" then return nil end]==],
    new = [==[    if type(own) ~= "string" or not canRead(own) then return nil end]==] },
  { id = "NM80", file = "PlayerCodex/Core/Names.lua", desc = "realm form: the player's realm is compared before it is vetted",
    old = [==[    if not canRead(own) or type(own) ~= "string" then return nil end]==],
    new = [==[    if own == nil or not canRead(own) or type(own) ~= "string" then return nil end]==] },
  { id = "NM81", file = "PlayerCodex/Core/Names.lua", desc = "FromParts: the second part is compared before it is vetted",
    old = [==[  if not readable(name) or not canRead(second) or trim(name) == "" then return nil end]==],
    new = [==[  if not readable(name) or second == false or not canRead(second) or trim(name) == "" then return nil end]==] },
  { id = "NM82", file = "PlayerCodex/Core/Names.lua", desc = "Key: the memo is read (the string used as a table key) before the readability check",
    old = [==[
  if not readable(s) then return nil, false end
  local key = memoKey[s]
]==], new = [==[
  local key = memoKey[s]
  if not readable(s) then return nil, false end
]==] },
  { id = "CL24", file = "PlayerCodex/Core/Client.lua", desc = "PlayerRealm compares the realm before vetting it",
    old = [==[    if ok and Guard.CanRead(r) and type(r) == "string" and r ~= "" then realm = r end]==],
    new = [==[    if ok and r ~= "" and Guard.CanRead(r) and type(r) == "string" then realm = r end]==] },
  { id = "CL25", file = "PlayerCodex/Core/Client.lua", desc = "PlayerRealm checks the type before vetting the realm (a non-string secret is never vetted)",
    old = [==[    if ok and Guard.CanRead(r) and type(r) == "string" and r ~= "" then realm = r end]==],
    new = [==[    if ok and type(r) == "string" and Guard.CanRead(r) and r ~= "" then realm = r end]==] },
  { id = "CL26", file = "PlayerCodex/Core/Client.lua", desc = "UsesSurnames compares the API result before vetting it",
    old = [==[  return ok and Guard.CanRead(on) and on == true]==],
    new = [==[  local isTrue = on == true
  return ok and Guard.CanRead(on) and isTrue]==] },
  -- The vet-order rule (rules.vetOrder), which alone kills the pure compare-before-vet
  -- mutants above (CL24, CL26, NM80, NM81).
  { id = "S04", file = "spec/helpers/static_rules.lua", desc = "vetOrder: the vetted value may be followed by more than its closing parenthesis (canRead(s.name))",
    old = [==[
    and code:sub(at + #spec.var, at + #spec.var) == ")"
]==], new = "\n" },
  { id = "S05", file = "spec/helpers/static_rules.lua", desc = "vetOrder: the vetter may be the tail of a longer name (mycanRead(s))",
    old = [==[
    and not code:sub(callAt - 1, callAt - 1):find("[%w_.]")
]==], new = "\n" },
  { id = "S06", file = "spec/helpers/static_rules.lua", desc = "vetOrder: a field of the same name (t.s) counts as the variable",
    old = [==[    if code:sub(at - 1, at - 1) ~= "." then break end]==], new = [==[    if true then break end]==] },
  { id = "S07", file = "spec/helpers/static_rules.lua", desc = "vetOrder: the variable's name matches inside a longer name (ss, s2)",
    old = [==[  local var = "%f[%w_]" .. spec.var .. "%f[^%w_]"]==], new = [==[  local var = spec.var]==] },
  { id = "S08", file = "spec/helpers/static_rules.lua", desc = "vetOrder: a mention past the function's end counts as a use in it",
    old = [==[    if not at or at > bodyEnd then]==], new = [==[    if not at then]==] },
  { id = "S09", file = "spec/helpers/static_rules.lua", desc = "vetOrder: the variable is live from the start of the body, not from the `from` text",
    old = [==[    live = e + 1]==], new = [==[    live = bodyStart]==] },
  { id = "S10", file = "spec/helpers/static_rules.lua", desc = "vetOrder: a first mention that is not the vetted argument passes",
    old = [==[== ")"
  if ok then return {} end]==], new = [==[== ")"
  if true then return {} end]==] },
  { id = "S11", file = "spec/helpers/static_rules.lua", desc = "vetOrder: reports the function's header, not the offending use",
    old = [==[  return violation(at, ("%s is used before it reaches %s(%s)"):format(spec.var, spec.vetter, spec.var))]==],
    new = [==[  return violation(headerAt, ("%s is used before it reaches %s(%s)"):format(spec.var, spec.vetter, spec.var))]==] },

  -- TASK-006: Util.rgb (U10-U13), Format (FM), Icons (IC), the English plural forms (LP),
  -- the media tools (MD) and the spec helpers it adds (FX).
  { id = "U10", file = "PlayerCodex/Core/Util.lua", desc = "rgb: a string that is not six hex digits is converted (raises)",
    old = [==[  if type(hex) ~= "string" or not hex:match("^%x%x%x%x%x%x$") then return nil end]==],
    new = [==[  if type(hex) ~= "string" then return nil end]==] },
  { id = "U11", file = "PlayerCodex/Core/Util.lua", desc = "rgb: the hex check is not anchored (eight digits pass)",
    old = [==[not hex:match("^%x%x%x%x%x%x$")]==], new = [==[not hex:match("%x%x%x%x%x%x")]==] },
  { id = "U12", file = "PlayerCodex/Core/Util.lua", desc = "rgb: red divided by 256",
    old = [==[tonumber(hex:sub(1, 2), 16) / 255]==], new = [==[tonumber(hex:sub(1, 2), 16) / 256]==] },
  { id = "U13", file = "PlayerCodex/Core/Util.lua", desc = "rgb: green read from the wrong digits",
    old = [==[tonumber(hex:sub(3, 4), 16) / 255]==], new = [==[tonumber(hex:sub(2, 3), 16) / 255]==] },

  { id = "FM01", file = "PlayerCodex/Core/Format.lua", desc = "Init: canRead is optional",
    old = [==[  if type(opts) ~= "table" or type(opts.canRead) ~= "function" then return false end]==],
    new = [==[  if type(opts) ~= "table" then return false end]==] },
  { id = "FM02", file = "PlayerCodex/Core/Format.lua", desc = "Init: a failed Init keeps the previous configuration",
    old = [==[  canRead, classColors, classNames, dateFn = refuse, nil, nil, nil
  if type(opts)]==], new = [==[  if type(opts)]==] },
  { id = "FM03", file = "PlayerCodex/Core/Format.lua", desc = "Init: a classColors that is not a table is kept (raises)",
    old = [==[  if type(opts.classColors) == "table" then classColors = opts.classColors end]==],
    new = [==[  classColors = opts.classColors]==] },
  { id = "FM04", file = "PlayerCodex/Core/Format.lua", desc = "Init: a classNames that is not a table is kept (raises)",
    old = [==[  if type(opts.classNames) == "table" then classNames = opts.classNames end]==],
    new = [==[  classNames = opts.classNames]==] },
  { id = "FM05", file = "PlayerCodex/Core/Format.lua", desc = "Init: class colours are copied (later changes to RAID_CLASS_COLORS are missed)",
    old = [==[  if type(opts.classColors) == "table" then classColors = opts.classColors end]==],
    new = [==[  if type(opts.classColors) == "table" then classColors = {} for k, v in pairs(opts.classColors) do classColors[k] = v end end]==] },
  { id = "FM06", file = "PlayerCodex/Core/Format.lua", desc = "Init: the date function is not kept",
    old = [==[  canRead, dateFn = opts.canRead, opts.date]==], new = [==[  canRead = opts.canRead]==] },
  { id = "FM07", file = "PlayerCodex/Core/Format.lua", desc = "a day is 86401 seconds",
    old = [==[local DAY = 86400]==], new = [==[local DAY = 86401]==] },
  { id = "FM08", file = "PlayerCodex/Core/Format.lua", desc = "a day is 86399 seconds",
    old = [==[local DAY = 86400]==], new = [==[local DAY = 86399]==] },
  { id = "FM09", file = "PlayerCodex/Core/Format.lua", desc = "a week is 8 days",
    old = [==[local WEEK_DAYS = 7]==], new = [==[local WEEK_DAYS = 8]==] },
  { id = "FM10", file = "PlayerCodex/Core/Format.lua", desc = "the date from five weeks",
    old = [==[local DATE_DAYS = 28]==], new = [==[local DATE_DAYS = 35]==] },
  { id = "FM11", file = "PlayerCodex/Core/Format.lua", desc = "infinity is a time",
    old = [==[  return type(n) == "number" and n > -huge and n < huge]==], new = [==[  return type(n) == "number" and n > -huge]==] },
  { id = "FM12", file = "PlayerCodex/Core/Format.lua", desc = "minus infinity is a time",
    old = [==[  return type(n) == "number" and n > -huge and n < huge]==], new = [==[  return type(n) == "number" and n < huge]==] },
  { id = "FM13", file = "PlayerCodex/Core/Format.lua", desc = "elapsed days rounded up",
    old = [==[  local days = floor((now - ts) / DAY)]==], new = [==[  local days = math.ceil((now - ts) / DAY)]==] },
  { id = "FM14", file = "PlayerCodex/Core/Format.lua", desc = "today lasts two days",
    old = [==[  if days < 1 then return "today" end]==], new = [==[  if days <= 1 then return "today" end]==] },
  { id = "FM15", file = "PlayerCodex/Core/Format.lua", desc = "seven days still count in days",
    old = [==[  if days < WEEK_DAYS then return "days", days end]==], new = [==[  if days <= WEEK_DAYS then return "days", days end]==] },
  { id = "FM16", file = "PlayerCodex/Core/Format.lua", desc = "the date only after four weeks",
    old = [==[  local date = days >= DATE_DAYS and Format.Date(ts, now)]==], new = [==[  local date = days > DATE_DAYS and Format.Date(ts, now)]==] },
  { id = "FM17", file = "PlayerCodex/Core/Format.lua", desc = "never the date: weeks forever",
    old = [==[  if date then return "date", date end]==], new = [==[]==] },
  { id = "FM18", file = "PlayerCodex/Core/Format.lua", desc = "weeks not rounded down",
    old = [==[  return "weeks", floor(days / WEEK_DAYS)]==], new = [==[  return "weeks", days / WEEK_DAYS]==] },
  { id = "FM19", file = "PlayerCodex/Core/Format.lua", desc = "RelativeDate: today not localized",
    old = [==[  if kind == "today" then return L["today"] end
  if kind == "days" then return Locale.plural(v, "%d days ago") end]==],
    new = [==[  if kind == "today" then return "today" end
  if kind == "days" then return Locale.plural(v, "%d days ago") end]==] },
  { id = "FM20", file = "PlayerCodex/Core/Format.lua", desc = "RelativeDate: days not plural-aware",
    old = [==[Locale.plural(v, "%d days ago")]==], new = [==[Locale.format("%d days ago", v)]==] },
  { id = "FM21", file = "PlayerCodex/Core/Format.lua", desc = "RelativeDate: weeks not plural-aware",
    old = [==[Locale.plural(v, "%d weeks ago")]==], new = [==[Locale.format("%d weeks ago", v)]==] },
  { id = "FM22", file = "PlayerCodex/Core/Format.lua", desc = "CompactAge: days not plural-aware",
    old = [==[Locale.plural(v, "%dd ago")]==], new = [==[Locale.format("%dd ago", v)]==] },
  { id = "FM23", file = "PlayerCodex/Core/Format.lua", desc = "CompactAge: weeks not plural-aware",
    old = [==[Locale.plural(v, "%dw ago")]==], new = [==[Locale.format("%dw ago", v)]==] },
  { id = "FM24", file = "PlayerCodex/Core/Format.lua", desc = "CompactAge: days in the long form",
    old = [==[Locale.plural(v, "%dd ago")]==], new = [==[Locale.plural(v, "%d days ago")]==] },
  { id = "FM25", file = "PlayerCodex/Core/Format.lua", desc = "CompactAge: today not localized",
    old = [==[  if kind == "today" then return L["today"] end
  if kind == "days" then return Locale.plural(v, "%dd ago") end]==],
    new = [==[  if kind == "today" then return "today" end
  if kind == "days" then return Locale.plural(v, "%dd ago") end]==] },
  { id = "FM26", file = "PlayerCodex/Core/Format.lua", desc = "Date: a bad timestamp reaches date (date(nil) is now)",
    old = [==[  if not finite(t) then return nil end]==], new = [==[]==] },
  { id = "FM27", file = "PlayerCodex/Core/Format.lua", desc = "Date: date is called unprotected",
    old = [==[  local ok, c = pcall(dateFn, "*t", t)]==], new = [==[  local ok, c = true, dateFn("*t", t)]==] },
  { id = "FM28", file = "PlayerCodex/Core/Format.lua", desc = "Date: a result that is not a table is indexed",
    old = [==[  if ok and type(c) == "table" then return c end]==], new = [==[  if ok and c then return c end]==] },
  { id = "FM29", file = "PlayerCodex/Core/Format.lua", desc = "Date: month off by one",
    old = [==[  local month = t and shortMonth(t.month)]==], new = [==[  local month = t and shortMonth(t.month + 1)]==] },
  { id = "FM30", file = "PlayerCodex/Core/Format.lua", desc = "Date: May and June swapped",
    old = [==[L["May@@short month name"], L["Jun@@short month name"]]==], new = [==[L["Jun@@short month name"], L["May@@short month name"]]==] },
  { id = "FM31", file = "PlayerCodex/Core/Format.lua", desc = "Date: the year is always shown",
    old = [==[  if n and n.year == t.year then]==], new = [==[  if false then]==] },
  { id = "FM32", file = "PlayerCodex/Core/Format.lua", desc = "Date: the year is never shown",
    old = [==[  if n and n.year == t.year then]==], new = [==[  if true then]==] },
  { id = "FM33", file = "PlayerCodex/Core/Format.lua", desc = "Date: any known now hides the year",
    old = [==[  if n and n.year == t.year then]==], new = [==[  if n then]==] },
  { id = "FM34", file = "PlayerCodex/Core/Format.lua", desc = "Details: level 0 is a level",
    old = [==[and level >= 1 and level % 1 == 0 then]==], new = [==[and level >= 0 and level % 1 == 0 then]==] },
  { id = "FM35", file = "PlayerCodex/Core/Format.lua", desc = "Details: a fractional level is a level",
    old = [==[and level >= 1 and level % 1 == 0 then]==], new = [==[and level >= 1 then]==] },
  { id = "FM36", file = "PlayerCodex/Core/Format.lua", desc = "Details: the level's type is not checked (raises)",
    old = [==[  if canRead(level) and type(level) == "number" and]==], new = [==[  if canRead(level) and]==] },
  { id = "FM37", file = "PlayerCodex/Core/Format.lua", desc = "Details: the level is used unvetted",
    old = [==[  if canRead(level) and type(level) == "number" and]==], new = [==[  if type(level) == "number" and]==] },
  { id = "FM38", file = "PlayerCodex/Core/Format.lua", desc = "Details: the level label is not localized",
    old = [==[    add(head, Locale.format("Level %d", level))]==], new = [==[    add(head, "Level " .. level)]==] },
  { id = "FM39", file = "PlayerCodex/Core/Format.lua", desc = "Details: the race is left out",
    old = [==[  add(head, escape(known(note.race)))
]==], new = [==[]==] },
  { id = "FM40", file = "PlayerCodex/Core/Format.lua", desc = "Details: the class token instead of its name",
    old = [==[  add(head, escape(file and classNames and known(classNames[file])))]==], new = [==[  add(head, file)]==] },
  { id = "FM41", file = "PlayerCodex/Core/Format.lua", desc = "Details: a blank class name is shown",
    old = [==[  add(head, escape(file and classNames and known(classNames[file])))]==], new = [==[  add(head, escape(file and classNames and classNames[file]))]==] },
  { id = "FM42", file = "PlayerCodex/Core/Format.lua", desc = "Details: no class names injected (raises)",
    old = [==[  add(head, escape(file and classNames and known(classNames[file])))]==], new = [==[  add(head, escape(file and known(classNames[file])))]==] },
  { id = "FM43", file = "PlayerCodex/Core/Format.lua", desc = "Details: class before race",
    old = [==[  add(head, escape(known(note.race)))
  local file = known(note.class)
  add(head, escape(file and classNames and known(classNames[file])))]==],
    new = [==[  local file = known(note.class)
  add(head, escape(file and classNames and known(classNames[file])))
  add(head, escape(known(note.race)))]==] },
  { id = "FM44", file = "PlayerCodex/Core/Format.lua", desc = "Details: the guild without angle brackets",
    old = [==[parts[#parts + 1] = "<" .. escape(guild) .. ">"]==], new = [==[parts[#parts + 1] = escape(guild)]==] },
  { id = "FM45", file = "PlayerCodex/Core/Format.lua", desc = "Details: a hyphen instead of the middle dot",
    old = [==[local DOT = " \194\183 "]==], new = [==[local DOT = " - "]==] },
  { id = "FM46", file = "PlayerCodex/Core/Format.lua", desc = "Details: level, race and class split by dots",
    old = [==[table.concat(head, " ")]==], new = [==[table.concat(head, DOT)]==] },
  { id = "FM47", file = "PlayerCodex/Core/Format.lua", desc = "Details: an empty head still takes a part",
    old = [==[  if #head > 0 then parts[1] = table.concat(head, " ") end]==], new = [==[  parts[1] = table.concat(head, " ")]==] },
  { id = "FM48", file = "PlayerCodex/Core/Format.lua", desc = "Details: the guild is left out",
    old = [==[  if guild then parts[#parts + 1]]==], new = [==[  if false then parts[#parts + 1]]==] },
  { id = "FM49", file = "PlayerCodex/Core/Format.lua", desc = "known: an unreadable field is used",
    old = [==[  local s = canRead(v) and Util.trim(v)]==], new = [==[  local s = Util.trim(v)]==] },
  { id = "FM50", file = "PlayerCodex/Core/Format.lua", desc = "known: not trimmed, any type kept",
    old = [==[  local s = canRead(v) and Util.trim(v)]==], new = [==[  local s = canRead(v) and v]==] },
  { id = "FM51", file = "PlayerCodex/Core/Format.lua", desc = "known: a blank field is known",
    old = [==[  if s and s ~= "" then return s end]==], new = [==[  if s then return s end]==] },
  { id = "FM52", file = "PlayerCodex/Core/Format.lua", desc = "Details: a note that is not a table is indexed (raises)",
    old = [==[  if type(note) ~= "table" then return "" end]==], new = [==[]==] },
  { id = "FM53", file = "PlayerCodex/Core/Format.lua", desc = "ClassColor: the class file is used unvetted",
    old = [==[  local c = canRead(classFile) and classColors and classColors[classFile]]==],
    new = [==[  local c = classColors and classColors[classFile]]==] },
  { id = "FM54", file = "PlayerCodex/Core/Format.lua", desc = "ClassColor: any number is a channel",
    old = [==[  return type(v) == "number" and v >= 0 and v <= 1]==], new = [==[  return type(v) == "number"]==] },
  { id = "FM55", file = "PlayerCodex/Core/Format.lua", desc = "ClassColor: only red is checked",
    old = [==[unit(c.r) and unit(c.g) and unit(c.b)]==], new = [==[unit(c.r)]==] },
  { id = "FM56", file = "PlayerCodex/Core/Format.lua", desc = "ClassColor: gold instead of white for an unknown class",
    old = [==[  return 1, 1, 1]==], new = [==[  return 1, 0.82, 0]==] },
  { id = "FM57", file = "PlayerCodex/Core/Format.lua", desc = "ClassColor: no colours injected (raises)",
    old = [==[canRead(classFile) and classColors and classColors[classFile]]==], new = [==[canRead(classFile) and classColors[classFile]]==] },
  { id = "FM58", file = "PlayerCodex/Core/Format.lua", desc = "Colors: Source Ink takes Placeholder Ink's value",
    old = [==[  SourceInk = color("8f877b")]==], new = [==[  SourceInk = color("8f887d")]==] },
  { id = "FM59", file = "PlayerCodex/Core/Format.lua", desc = "Colors: Warm Muted one unit off",
    old = [==[  WarmMuted = color("a39b8f")]==], new = [==[  WarmMuted = color("a39b8e")]==] },
  { id = "FM60", file = "PlayerCodex/Core/Format.lua", desc = "Colors: Preview Ink is Warm Muted",
    old = [==[  PreviewInk = color("c9c1b2")]==], new = [==[  PreviewInk = color("a39b8f")]==] },
  { id = "FM61", file = "PlayerCodex/Core/Format.lua", desc = "Colors: green and blue swapped",
    old = [==[  return { r = r, g = g, b = b }]==], new = [==[  return { r = r, g = b, b = g }]==] },
  { id = "FM62", file = "PlayerCodex/Core/Format.lua", desc = "Truncate: zero lines or width accepted",
    old = [==[  return type(n) == "number" and n >= 1 and n % 1 == 0]==], new = [==[  return type(n) == "number" and n >= 0 and n % 1 == 0]==] },
  { id = "FM63", file = "PlayerCodex/Core/Format.lua", desc = "Truncate: a fractional count accepted",
    old = [==[  return type(n) == "number" and n >= 1 and n % 1 == 0]==], new = [==[  return type(n) == "number" and n >= 1]==] },
  { id = "FM64", file = "PlayerCodex/Core/Format.lua", desc = "Truncate: the text is not trimmed",
    old = [==[  local s = Util.trim(text)]==], new = [==[  local s = text]==] },
  { id = "FM65", file = "PlayerCodex/Core/Format.lua", desc = "Truncate: a newline never ends the kept lines",
    old = [==[      if line == maxLines then return cutAt(s, cut, col, width, lineStart) end
      line, col, cut, lineStart = line + 1, 0, parStart - 1, parStart]==],
    new = [==[      line, col, cut, lineStart = line + 1, 0, parStart - 1, parStart]==] },
  { id = "FM66", file = "PlayerCodex/Core/Format.lua", desc = "Truncate: an empty kept line loses its newline",
    old = [==[line + 1, 0, parStart - 1, parStart]==], new = [==[line + 1, 0, parStart - 2, parStart]==] },
  { id = "FM67", file = "PlayerCodex/Core/Format.lua", desc = "Truncate: an exact fit wraps",
    old = [==[      if col + gap + len <= width then]==], new = [==[      if col + gap + len < width then]==] },
  { id = "FM68", file = "PlayerCodex/Core/Format.lua", desc = "Truncate: the spaces between words take no room",
    old = [==[        col = col + gap + len]==], new = [==[        col = col + len]==] },
  { id = "FM69", file = "PlayerCodex/Core/Format.lua", desc = "Truncate: a moved word starts no new line",
    old = [==[          line = line + 1
]==], new = [==[]==] },
  { id = "FM70", file = "PlayerCodex/Core/Format.lua", desc = "Truncate: a moved word past the last line is kept",
    old = [==[        if col > 0 then
          if line == maxLines then return cutAt(s, cut, col, width, lineStart) end]==],
    new = [==[        if col > 0 then]==] },
  { id = "FM71", file = "PlayerCodex/Core/Format.lua", desc = "Truncate: a long word is never split",
    old = [==[        while len > width do]==], new = [==[        while false do]==] },
  { id = "FM72", file = "PlayerCodex/Core/Format.lua", desc = "Truncate: a split piece one column short (re-anchored TASK-020: colsEnd)",
    old = [==[          cut, taken = colsEnd(s, lineStart, width, true)]==], new = [==[          cut, taken = colsEnd(s, lineStart, width - 1, true)]==] },
  { id = "FM73", file = "PlayerCodex/Core/Format.lua", desc = "Truncate: a split piece past the last line is kept",
    old = [==[          if line == maxLines then return cutAt(s, cut, width, width, lineStart) end
]==], new = [==[]==] },
  { id = "FM74", file = "PlayerCodex/Core/Format.lua", desc = "Truncate: a moved word keeps the old line start",
    old = [==[        lineStart = parStart + at - 1
]==], new = [==[]==] },
  { id = "FM75", file = "PlayerCodex/Core/Format.lua", desc = "Truncate: a full last line keeps all its columns (the ellipsis wraps) (re-anchored TASK-020)",
    old = [==[  if col >= width then cut = colsEnd(s, lineStart, width - 1) end
]==], new = [==[]==] },
  { id = "FM76", file = "PlayerCodex/Core/Format.lua", desc = "Truncate: three dots instead of the ellipsis character",
    old = [==[local ELLIPSIS = "\226\128\166"]==], new = [==[local ELLIPSIS = "..."]==] },
  { id = "FM77", file = "PlayerCodex/Core/Format.lua", desc = "Truncate: a cut text reports false",
    old = [==[  return s:sub(1, cut) .. ELLIPSIS, true]==],
    new = [==[  return s:sub(1, cut) .. ELLIPSIS, false]==] },
  { id = "FM78", file = "PlayerCodex/Core/Format.lua", desc = "Truncate: a fitting text reports nil, not false",
    old = [==[  return s, false]==], new = [==[  return s]==] },
  { id = "FM79", file = "PlayerCodex/Core/Format.lua", desc = "Truncate: width in bytes, not columns (re-anchored TASK-020)",
    old = [==[      local gap, len = at - gapAt, colLen(par:sub(at, stop - 1))]==], new = [==[      local gap, len = at - gapAt, stop - at]==] },
  { id = "FM80", file = "PlayerCodex/Core/Format.lua", desc = "Truncate: a cut splits a UTF-8 character (re-anchored TASK-020: step)",
    old = [==[  while j <= #s and s:byte(j) >= 128 and s:byte(j) < 192 do j = j + 1 end
]==], new = [==[]==] },
  { id = "FM81", file = "PlayerCodex/Core/Format.lua", desc = "Truncate: the last paragraph is never counted",
    old = [==[(s .. "\n"):gmatch("([^\n]*)()\n")]==], new = [==[s:gmatch("([^\n]*)()\n")]==] },
  { id = "FM82", file = "PlayerCodex/Core/Format.lua", desc = "Truncate: runs of spaces are not counted",
    old = [==[    local gapAt = pos
]==], new = [==[    local gapAt = at
]==] },
  { id = "FM83", file = "PlayerCodex/Core/Format.lua", desc = "Truncate: spaces left before the ellipsis",
    old = [==[  while s:byte(cut) == 32 do cut = cut - 1 end
]==], new = [==[]==] },

  { id = "IC01", file = "PlayerCodex/Core/Icons.lua", desc = "MARKER without its hyphen",
    old = [==[Icons.MARKER = "Interface\\AddOns\\PlayerCodex\\Media\\Status-"]==],
    new = [==[Icons.MARKER = "Interface\\AddOns\\PlayerCodex\\Media\\Status"]==] },
  { id = "IC02", file = "PlayerCodex/Core/Icons.lua", desc = "MARKER is the Media folder (the logo matches too)",
    old = [==[Icons.MARKER = "Interface\\AddOns\\PlayerCodex\\Media\\Status-"]==],
    new = [==[Icons.MARKER = "Interface\\AddOns\\PlayerCodex\\Media\\"]==] },
  { id = "IC03", file = "PlayerCodex/Core/Icons.lua", desc = "the positive path names no shipped file",
    old = [==[  positive = "Interface\\AddOns\\PlayerCodex\\Media\\Status-Positive",]==],
    new = [==[  positive = "Interface\\AddOns\\PlayerCodex\\Media\\Status-Positiv",]==] },
  { id = "IC04", file = "PlayerCodex/Core/Icons.lua", desc = "neutral and negative paths swapped",
    old = [==[  neutral = "Interface\\AddOns\\PlayerCodex\\Media\\Status-Neutral",
  negative = "Interface\\AddOns\\PlayerCodex\\Media\\Status-Negative",]==],
    new = [==[  neutral = "Interface\\AddOns\\PlayerCodex\\Media\\Status-Negative",
  negative = "Interface\\AddOns\\PlayerCodex\\Media\\Status-Neutral",]==] },
  { id = "IC05", file = "PlayerCodex/Core/Icons.lua", desc = "LOGO names no shipped file",
    old = [==[Icons.LOGO = "Interface\\AddOns\\PlayerCodex\\Media\\Logo"]==],
    new = [==[Icons.LOGO = "Interface\\AddOns\\PlayerCodex\\Media\\Codex"]==] },
  { id = "IC06", file = "PlayerCodex/Core/Icons.lua", desc = "STATUSES out of display order",
    old = [==[Icons.STATUSES = { "positive", "neutral", "negative" }]==], new = [==[Icons.STATUSES = { "positive", "negative", "neutral" }]==] },
  { id = "IC07", file = "PlayerCodex/Core/Icons.lua", desc = "tooltip size 12",
    old = [==[tooltip = 13]==], new = [==[tooltip = 12]==] },
  { id = "IC08", file = "PlayerCodex/Core/Icons.lua", desc = "chat size follows no font (12)",
    old = [==[chat = 0 }]==], new = [==[chat = 12 }]==] },
  { id = "IC09", file = "PlayerCodex/Core/Icons.lua", desc = "Texture takes any size",
    old = [==[  if not path or not ALLOWED[size] then return nil end]==], new = [==[  if not path then return nil end]==] },
  { id = "IC10", file = "PlayerCodex/Core/Icons.lua", desc = "Texture takes no size (empty whitelist)",
    old = [==[for _, size in pairs(Icons.SIZES) do ALLOWED[size] = true end]==], new = [==[]==] },
  { id = "IC11", file = "PlayerCodex/Core/Icons.lua", desc = "Texture formats an unknown status (raises)",
    old = [==[  if not path or not ALLOWED[size] then return nil end]==], new = [==[  if not ALLOWED[size] then return nil end]==] },
  { id = "IC12", file = "PlayerCodex/Core/Icons.lua", desc = "Texture writes height and width",
    old = [==[("|T%s:%d|t"):format(path, size)]==], new = [==[("|T%s:%d:%d|t"):format(path, size, size)]==] },
  { id = "IC13", file = "PlayerCodex/Core/Icons.lua", desc = "ChatString at the row size",
    old = [==[  return Icons.Texture(status, Icons.SIZES.chat)]==], new = [==[  return Icons.Texture(status, Icons.SIZES.row)]==] },
  { id = "IC14", file = "PlayerCodex/Core/Icons.lua", desc = "negative text in the fill hue (Two-Tone Status)",
    old = [==[negative = { rgb("ff6e5c") }]==], new = [==[negative = { rgb("dc3b2c") }]==] },
  { id = "IC15", file = "PlayerCodex/Core/Icons.lua", desc = "neutral text one unit off",
    old = [==[neutral = { rgb("ffcf4a") }]==], new = [==[neutral = { rgb("ffcf4b") }]==] },
  { id = "IC16", file = "PlayerCodex/Core/Icons.lua", desc = "positive fill is the lifted hue",
    old = [==[positive = { rgb("3cb83a") }]==], new = [==[positive = { rgb("6fe064") }]==] },
  { id = "IC17", file = "PlayerCodex/Core/Icons.lua", desc = "FillColor gives the text hues",
    old = [==[  return colorOf(FILL, status)]==], new = [==[  return colorOf(TEXT, status)]==] },
  { id = "IC18", file = "PlayerCodex/Core/Icons.lua", desc = "colours: green and blue swapped",
    old = [==[  return c[1], c[2], c[3]]==], new = [==[  return c[1], c[3], c[2]]==] },
  { id = "IC19", file = "PlayerCodex/Core/Icons.lua", desc = "colours of an unknown status (raises)",
    old = [==[  if not c then return nil end
]==], new = [==[]==] },
  { id = "IC20", file = "PlayerCodex/Core/Icons.lua", desc = "Path: an unknown status gets the neutral icon",
    old = [==[  return PATHS[status]
]==], new = [==[  return PATHS[status] or PATHS.neutral
]==] },

  { id = "LP01", file = "PlayerCodex/Locales/Locale.lua", desc = "English: one day reads \"1 days ago\"",
    old = [==[one = "%d day ago"]==], new = [==[one = "%d days ago"]==] },
  { id = "LP02", file = "PlayerCodex/Locales/Locale.lua", desc = "English: one week reads \"1 weeks ago\"",
    old = [==[one = "%d week ago"]==], new = [==[one = "%d weeks ago"]==] },
  { id = "LP03", file = "PlayerCodex/Locales/Locale.lua", desc = "no English forms for the compact days",
    old = [==[  ["%dd ago"] = { one = "%dd ago", other = "%dd ago" },
]==], new = [==[]==] },
  { id = "LP04", file = "PlayerCodex/Locales/Locale.lua", desc = "no English forms for the compact weeks",
    old = [==[  ["%dw ago"] = { one = "%dw ago", other = "%dw ago" },
]==], new = [==[]==] },

  { id = "MD01", file = "tools/png2tga.py", desc = "Sub filter adds the pixel above",
    old = [==[line[x] = (line[x] + a) & 0xFF]==], new = [==[line[x] = (line[x] + b) & 0xFF]==] },
  { id = "MD02", file = "tools/png2tga.py", desc = "Up filter adds the upper-left byte",
    old = [==[line[x] = (line[x] + b) & 0xFF]==], new = [==[line[x] = (line[x] + c) & 0xFF]==] },
  { id = "MD03", file = "tools/png2tga.py", desc = "Average filter rounds up",
    old = [==[((a + b) >> 1)]==], new = [==[((a + b + 1) >> 1)]==] },
  { id = "MD04", file = "tools/png2tga.py", desc = "Paeth: a tie of left and upper-left goes to upper-left",
    old = [==[                if pa <= pb and pa <= pc:]==], new = [==[                if pa < pb and pa < pc:]==] },
  { id = "MD05", file = "tools/png2tga.py", desc = "Paeth: a tie of above and upper-left goes to upper-left",
    old = [==[                elif pb <= pc:]==], new = [==[                elif pb < pc:]==] },
  { id = "MD06", file = "tools/png2tga.py", desc = "the upper-left byte is always 0",
    old = [==[            c = prev[x - bpp] if x >= bpp else 0]==], new = [==[            c = 0]==] },
  { id = "MD07", file = "tools/png2tga.py", desc = "the previous row is never updated",
    old = [==[        prev = line
]==], new = [==[]==] },
  { id = "MD08", file = "tools/png2tga.py", desc = "RGB input gets alpha 0",
    old = [==[p[3] if bpp == 4 else 0xFF]==], new = [==[p[3] if bpp == 4 else 0]==] },
  { id = "MD09", file = "tools/png2tga.py", desc = "pixels written RGBA, not BGRA",
    old = [==[bytes((p[2], p[1], p[0],]==], new = [==[bytes((p[0], p[1], p[2],]==] },
  { id = "MD10", file = "tools/png2tga.py", desc = "bottom-left origin in the descriptor",
    old = [==[width, height, 32, 0x28)]==], new = [==[width, height, 32, 0x08)]==] },
  { id = "MD11", file = "tools/png2tga.py", desc = "width and height swapped in the header",
    old = [==[0, 0, width, height, 32, 0x28)]==], new = [==[0, 0, height, width, 32, 0x28)]==] },
  { id = "MD12", file = "tools/png2tga.py", desc = "only the first IDAT chunk is read",
    old = [==[            idat.append(body)]==], new = [==[            idat.append(body) if not idat else None]==] },
  { id = "MD13", file = "tools/png2tga.py", desc = "an interlaced PNG is decoded as plain rows",
    old = [==[    if interlace != 0:
        raise Bad("interlaced")
]==], new = [==[]==] },
  { id = "MD14", file = "tools/png2tga.py", desc = "the bit depth is not checked",
    old = [==[    if depth != 8 or ctype not in (2, 6):]==], new = [==[    if ctype not in (2, 6):]==] },
  { id = "MD15", file = "tools/png2tga.py", desc = "filter type 5 is accepted (as None)",
    old = [==[        if kind > 4:]==], new = [==[        if kind > 5:]==] },
  { id = "MD16", file = "tools/png2tga.py", desc = "the PNG signature is not checked",
    old = [==[    if data[:8] != SIGNATURE:
        raise Bad("not a PNG")
]==], new = [==[]==] },
  { id = "MD17", file = "tools/png2tga.py", desc = "bad usage exits 1",
    old = [==[        return 2]==], new = [==[        return 1]==] },
  { id = "MD18", file = "tools/png2tga.py", desc = "the decoded size is not checked",
    old = [==[    if len(raw) != want:
        raise Bad("image data has the wrong size")
]==], new = [==[]==] },
  { id = "MD19", file = "tools/make-media.sh", desc = "rendered at 32x32",
    old = [==["$RSVG" --width 64 --height 64]==], new = [==["$RSVG" --width 32 --height 32]==] },
  { id = "MD20", file = "tools/make-media.sh", desc = "no rsvg-convert check (exit 127, not 2)",
    old = [==[command -v "$RSVG" >/dev/null 2>&1 || {]==], new = [==[true || {]==] },
  { id = "MD21", file = "tools/make-media.sh", desc = "a missing source is not reported",
    old = [==[  [ -f "$SRC/$f" ] || { echo "make-media: missing source $SRC/$f" >&2; exit 1; }]==], new = [==[  :]==] },
  { id = "MD22", file = "tools/make-media.sh", desc = "the logo is not copied",
    old = [==[for name in Logo Status-Positive Status-Neutral Status-Negative; do
  cp]==],
    new = [==[for name in Status-Positive Status-Neutral Status-Negative; do
  cp]==] },
  { id = "MD23", file = "tools/make-media.sh", desc = "the logo wrapper shows no image",
    old = [==[<image width="64" height="64" xlink:href="codex-icon.png"/>]==], new = [==[]==] },
  { id = "MD24", file = "tools/make-media.sh", desc = "a failing step does not stop the script",
    old = [==[set -euo pipefail]==], new = [==[set -uo pipefail]==] },
  { id = "MD25", file = "tools/make-media.sh", desc = "the staging dir (and so the output dir) is not created",
    old = [==[mkdir -p "$STAGE"
]==], new = [==[]==] },
  { id = "MD26", file = "tools/make-media.sh", desc = "the PNG format is not asked for",
    old = [==[ --format png ]==], new = [==[ ]==] },

  { id = "MD27", file = "PlayerCodex/PlayerCodex_Mainline.toc", desc = "the TOC icon is the stock book again",
    old = [==[## IconTexture: Interface\AddOns\PlayerCodex\Media\Logo]==], new = [==[## IconTexture: Interface\Icons\INV_Misc_Book_09]==] },

  { id = "FX01", file = "spec/helpers/tga.lua", desc = "tga: pixels read without skipping the ID field",
    old = [==[  local base = 18 + t.idLength]==], new = [==[  local base = 18]==] },
  { id = "FX02", file = "spec/helpers/tga.lua", desc = "tga: pixel channels read as RGBA",
    old = [==[    local b, g, r, a = s:byte(at + 1, at + 4)]==], new = [==[    local r, g, b, a = s:byte(at + 1, at + 4)]==] },
  { id = "FX03", file = "spec/helpers/tga.lua", desc = "tga: width read big-endian",
    old = [==[local function u16(s, at) return s:byte(at) + 256 * s:byte(at + 1) end]==],
    new = [==[local function u16(s, at) return 256 * s:byte(at) + s:byte(at + 1) end]==] },
  { id = "FX04", file = "spec/helpers/classes.lua", desc = "classes: the warrior colour is off",
    old = [==[WARRIOR = "c69b6d"]==], new = [==[WARRIOR = "c79c6e"]==] },
  { id = "FX05", file = "spec/helpers/classes.lua", desc = "classes: colorStr without its alpha byte",
    old = [==[colorStr = "ff" .. hex]==], new = [==[colorStr = hex]==] },
  { id = "FX06", file = "spec/helpers/design.lua", desc = "design: a missing token reads as nil",
    old = [==[  assert(hex, "DESIGN.md has no colour token " .. name)
]==], new = [==[]==] },
  { id = "FX07", file = "spec/helpers/svg.lua", desc = "svg: comments are not stripped",
    old = [==[  return (text:gsub("<!%-%-.-%-%->", ""))]==], new = [==[  return text]==] },
  { id = "FX08", file = "spec/helpers/svg.lua", desc = "svg: namespaced attribute names are not read",
    old = [==[rest:gmatch('([%w%-:]+)="([^"]*)"')]==], new = [==[rest:gmatch('([%w%-]+)="([^"]*)"')]==] },
  { id = "FM84", file = "PlayerCodex/Core/Format.lua", desc = "ClassColor: the colour table is indexed before the class file is vetted",
    old = [==[  local c = canRead(classFile) and classColors and classColors[classFile]]==],
    new = [==[  local c = classColors and classColors[classFile]
  c = canRead(classFile) and c]==] },

  -- TASK-006, review iteration 1: the UTF-8 continuation bytes of Truncate (FM85-FM88), Format.Escape and
  -- the escaped Details fields (FM89-FM93), the linear scans (FM94-FM96, U14-U16), png2tga's refusals and
  -- hardening (MD28-MD49), make-media.sh (MD50-MD71), the SVG reader and sources (FX09-FX11, MD72-MD73).
  { id = "FM85", file = "PlayerCodex/Core/Format.lua", desc = "Truncate: byte 0x80 is no longer a continuation byte (re-anchored TASK-020: step)",
    old = [==[s:byte(j) >= 128 and]==], new = [==[s:byte(j) > 128 and]==] },
  { id = "FM86", file = "PlayerCodex/Core/Format.lua", desc = "Truncate: byte 0xBF is no longer a continuation byte (re-anchored TASK-020: step)",
    old = [==[s:byte(j) < 192 do]==], new = [==[s:byte(j) < 191 do]==] },
  { id = "FM87", file = "PlayerCodex/Core/Format.lua", desc = "Truncate: a word counts one column a character (re-anchored TASK-020: charLen became colLen over step)",
    old = [==[    n = n + c
]==], new = [==[    n = n + 1
]==] },
  { id = "FM88", file = "PlayerCodex/Core/Format.lua", desc = "Truncate: a cut counts one column a character (re-anchored TASK-020: charsEnd became colsEnd over step)",
    old = [==[    used, i = used + c, j]==], new = [==[    used, i = used + 1, j]==] },
  { id = "FM89", file = "PlayerCodex/Core/Format.lua", desc = "Escape: pipes are not doubled",
    old = [==[return (text:gsub("|", "||"))]==],
    new = [==[return (text:gsub("|", "|"))]==] },
  { id = "FM90", file = "PlayerCodex/Core/Format.lua", desc = "Escape: a non-string is not refused",
    old = [==[function Format.Escape(text)
  if type(text) ~= "string" then return nil end
]==],
    new = [==[function Format.Escape(text)
]==] },
  { id = "FM91", file = "PlayerCodex/Core/Format.lua", desc = "Details: the race is not escaped",
    old = [==[add(head, escape(known(note.race)))]==],
    new = [==[add(head, known(note.race))]==] },
  { id = "FM92", file = "PlayerCodex/Core/Format.lua", desc = "Details: the class name is not escaped",
    old = [==[add(head, escape(file and classNames and known(classNames[file])))]==],
    new = [==[add(head, file and classNames and known(classNames[file]))]==] },
  { id = "FM93", file = "PlayerCodex/Core/Format.lua", desc = "Details: the guild is not escaped",
    old = [==["<" .. escape(guild) .. ">"]==],
    new = [==["<" .. guild .. ">"]==] },
  { id = "FM94", file = "PlayerCodex/Core/Format.lua", desc = "Truncate: a word's end is one byte short (words)",
    old = [==[    return gapAt, at, pos
]==],
    new = [==[    return gapAt, at, last
]==] },
  { id = "FM95", file = "PlayerCodex/Core/Format.lua", desc = "Truncate: words are single characters (words)",
    old = [==[par:find("[^ ]+", pos)]==],
    new = [==[par:find("[^ ]", pos)]==] },
  { id = "FM96", file = "PlayerCodex/Core/Format.lua", desc = "Truncate: the spaces before the ellipsis are dropped two bytes at a time",
    old = [==[do cut = cut - 1 end]==],
    new = [==[do cut = cut - 2 end]==] },
  { id = "FM97", file = "PlayerCodex/Core/Format.lua", desc = "Truncate: only one of the spaces before the ellipsis is dropped (review A11)",
    old = [==[  while s:byte(cut) == 32 do cut = cut - 1 end]==],
    new = [==[  if s:byte(cut) == 32 then cut = cut - 1 end]==] },
  { id = "U14", file = "PlayerCodex/Core/Util.lua", desc = "trim: whitespace-only text is not emptied (nil)",
    old = [==[  if not s:find("%S") then return "" end
]==],
    new = [==[]==] },
  { id = "U15", file = "PlayerCodex/Core/Util.lua", desc = "trim: leading whitespace is kept",
    old = [==[(s:match("^%s*(.*%S)"))]==],
    new = [==[(s:match("^(.*%S)"))]==] },
  { id = "U16", file = "PlayerCodex/Core/Util.lua", desc = "trim: a one-character text is whitespace-only",
    old = [==[s:find("%S")]==],
    new = [==[s:find("%S", 2)]==] },
  { id = "MD28", file = "tools/png2tga.py", desc = "png2tga: the IHDR length is not checked",
    old = [==[            if len(body) != 13:
                raise Bad("bad IHDR")
]==],
    new = [==[]==] },
  { id = "MD29", file = "tools/png2tga.py", desc = "png2tga: extra arguments are accepted",
    old = [==[if len(argv) != 3:]==],
    new = [==[if len(argv) < 3:]==] },
  { id = "MD30", file = "tools/png2tga.py", desc = "png2tga: a missing IHDR is not reported",
    old = [==[    if header is None:
        raise Bad("no IHDR")
]==],
    new = [==[]==] },
  { id = "MD31", file = "tools/png2tga.py", desc = "png2tga: short image data is accepted",
    old = [==[if len(raw) != want:]==],
    new = [==[if len(raw) > want:]==] },
  { id = "MD32", file = "tools/png2tga.py", desc = "png2tga: zlib errors are not caught",
    old = [==[    except zlib.error as e:]==],
    new = [==[    except KeyError as e:]==] },
  { id = "MD33", file = "tools/png2tga.py", desc = "png2tga: a truncated chunk is not detected",
    old = [==[        if len(body) != length:
            raise Bad("truncated chunk")
]==],
    new = [==[]==] },
  { id = "MD34", file = "tools/png2tga.py", desc = "png2tga: TGA y origin 1",
    old = [==[0, 0, 2, 0, 0, 0, 0, 0, width, height, 32, 0x28]==],
    new = [==[0, 0, 2, 0, 0, 0, 0, 1, width, height, 32, 0x28]==] },
  { id = "MD35", file = "tools/png2tga.py", desc = "png2tga: TGA colour-map first entry 1",
    old = [==[0, 0, 2, 0, 0, 0, 0, 0, width, height, 32, 0x28]==],
    new = [==[0, 0, 2, 1, 0, 0, 0, 0, width, height, 32, 0x28]==] },
  { id = "MD36", file = "tools/png2tga.py", desc = "png2tga: IEND does not stop the chunk loop",
    old = [==[        elif kind == b"IEND":
            break
]==],
    new = [==[]==] },
  { id = "MD37", file = "tools/png2tga.py", desc = "png2tga: a width of 4096 is refused",
    old = [==[1 <= width <= MAX_SIDE]==],
    new = [==[1 <= width < MAX_SIDE]==] },
  { id = "MD38", file = "tools/png2tga.py", desc = "png2tga: a height of 4096 is refused",
    old = [==[1 <= height <= MAX_SIDE]==],
    new = [==[1 <= height < MAX_SIDE]==] },
  { id = "MD39", file = "tools/png2tga.py", desc = "png2tga: a width of 0 is not refused as a size",
    old = [==[1 <= width <=]==],
    new = [==[0 <= width <=]==] },
  { id = "MD40", file = "tools/png2tga.py", desc = "png2tga: a height of 0 is not refused as a size",
    old = [==[1 <= height <=]==],
    new = [==[0 <= height <=]==] },
  { id = "MD41", file = "tools/png2tga.py", desc = "png2tga: the inflated data is not bounded",
    old = [==[inflater.decompress(b"".join(idat), want + 1)]==],
    new = [==[inflater.decompress(b"".join(idat))]==] },
  { id = "MD42", file = "tools/png2tga.py", desc = "png2tga: the inflated data is bounded at the exact size",
    old = [==[inflater.decompress(b"".join(idat), want + 1)]==],
    new = [==[inflater.decompress(b"".join(idat), want)]==] },
  { id = "MD43", file = "tools/png2tga.py", desc = "png2tga: a zlib stream cut short is accepted",
    old = [==[    if not inflater.eof:
        raise Bad("damaged image data: the zlib stream is cut short")
]==],
    new = [==[]==] },
  { id = "MD44", file = "tools/png2tga.py", desc = "png2tga: the output is not written beside the destination first",
    old = [==[    temp = "%s.tmp%d" % (argv[2], os.getpid())
]==],
    new = [==[    temp = argv[2]
]==] },
  { id = "MD45", file = "tools/png2tga.py", desc = "png2tga: the temp file is opened through a symlink",
    old = [==[open(temp, "xb")]==],
    new = [==[open(temp, "wb")]==] },
  { id = "MD46", file = "tools/png2tga.py", desc = "png2tga: a failed write leaves the temp file",
    old = [==[        os.unlink(temp)
]==],
    new = [==[        pass
]==] },
  { id = "MD47", file = "tools/png2tga.py", desc = "png2tga: a failed write or rename is not reported",
    old = [==[    except OSError as e:
        sys.stderr.write("png2tga: %s: %s\n" % (argv[2], e))
        os.unlink(temp)]==],
    new = [==[    except KeyError as e:
        sys.stderr.write("png2tga: %s: %s\n" % (argv[2], e))
        os.unlink(temp)]==] },
  { id = "MD48", file = "tools/png2tga.py", desc = "png2tga: a failed temp file creation is not reported",
    old = [==[    except OSError as e:
        sys.stderr.write("png2tga: %s: %s\n" % (argv[2], e))
        return 1
    try:
        with f:]==],
    new = [==[    except KeyError as e:
        sys.stderr.write("png2tga: %s: %s\n" % (argv[2], e))
        return 1
    try:
        with f:]==] },
  { id = "MD49", file = "tools/png2tga.py", desc = "png2tga: an IHDR longer than 13 bytes is accepted",
    old = [==[if len(body) != 13:]==],
    new = [==[if len(body) < 13:]==] },
  { id = "MD50", file = "tools/make-media.sh", desc = "make-media: the temp dir is not removed",
    old = [==[trap 'rm -rf "$TMP" "$STAGE"' EXIT
]==],
    new = [==[]==] },
  { id = "MD51", file = "tools/make-media.sh", desc = "make-media: the staging dir is not removed on failure",
    old = [==[trap 'rm -rf "$TMP" "$STAGE"' EXIT]==],
    new = [==[trap 'rm -rf "$TMP"' EXIT]==] },
  { id = "MD52", file = "tools/make-media.sh", desc = "make-media: the python3 check is removed",
    old = [==[command -v "$PY" >/dev/null 2>&1 || { echo "make-media: python3 not found ($PY)" >&2; exit 2; }
]==],
    new = [==[]==] },
  { id = "MD53", file = "tools/make-media.sh", desc = "make-media: PC_PYTHON is ignored when running png2tga",
    old = [==["$PY" -I "$ROOT/tools/png2tga.py"]==],
    new = [==[python3 -I "$ROOT/tools/png2tga.py"]==] },
  { id = "MD54", file = "tools/make-media.sh", desc = "make-media: the default output dir is misspelled",
    old = [==[$ROOT/PlayerCodex/Media}]==],
    new = [==[$ROOT/PlayerCodex/Media2}]==] },
  { id = "MD55", file = "tools/make-media.sh", desc = "make-media: the default source dir is misspelled",
    old = [==[$ROOT/assets/source}]==],
    new = [==[$ROOT/assets/sources}]==] },
  { id = "MD56", file = "tools/make-media.sh", desc = "make-media: the staging dir is made without -p (no nested output)",
    old = [==[mkdir -p "$STAGE"]==],
    new = [==[mkdir "$STAGE"]==] },
  { id = "MD57", file = "tools/make-media.sh", desc = "make-media: the missing-rsvg message goes to stdout",
    old = [==[brew install librsvg" >&2; exit 2; }]==],
    new = [==[brew install librsvg"; exit 2; }]==] },
  { id = "MD58", file = "tools/make-media.sh", desc = "make-media: the missing-python message goes to stdout",
    old = [==[python3 not found ($PY)" >&2;]==],
    new = [==[python3 not found ($PY)";]==] },
  { id = "MD59", file = "tools/make-media.sh", desc = "make-media: the usage message goes to stdout",
    old = [==[echo "usage: $0" >&2]==],
    new = [==[echo "usage: $0"]==] },
  { id = "MD60", file = "tools/make-media.sh", desc = "make-media: the missing-source message goes to stdout",
    old = [==[missing source $SRC/$f" >&2;]==],
    new = [==[missing source $SRC/$f";]==] },
  { id = "MD61", file = "tools/make-media.sh", desc = "make-media: the refused-output message goes to stdout",
    old = [==[nothing written" >&2; exit 2; }]==],
    new = [==[nothing written"; exit 2; }]==] },
  { id = "MD62", file = "tools/make-media.sh", desc = "make-media: a .. in the output path is not refused",
    old = [==[case "$OUT/" in */../*) refuse_out ;; esac
]==],
    new = [==[]==] },
  { id = "MD63", file = "tools/make-media.sh", desc = "make-media: the output path is not resolved through symlinks",
    old = [==[echo "$(cd "$dir" && pwd -P)$rest"]==],
    new = [==[echo "$(cd "$dir" && pwd)$rest"]==] },
  { id = "MD64", file = "tools/make-media.sh", desc = "make-media: the repo no longer allows its output",
    old = [==[case "$REAL_OUT/" in "$REAL_ROOT"/*) ;; *)]==],
    new = [==[case "$REAL_OUT/" in "$REAL_ROOT.none"/*) ;; *)]==] },
  { id = "MD65", file = "tools/make-media.sh", desc = "make-media: TMPDIR no longer allows its output",
    old = [==[case "$REAL_OUT/" in "$REAL_TMP"/*) ;; *) refuse_out ;; esac]==],
    new = [==[case "$REAL_OUT/" in "$REAL_TMP.none"/*) ;; *) refuse_out ;; esac]==] },
  { id = "MD66", file = "tools/make-media.sh", desc = "make-media: the temp area defaults to a missing dir",
    old = [==[REAL_TMP="$(cd "${TMPDIR:-/tmp}"]==],
    new = [==[REAL_TMP="$(cd "${TMPDIR:-/nonexistent}"]==] },
  { id = "MD67", file = "tools/make-media.sh", desc = "make-media: a missing TMPDIR allows everything",
    old = [==[if [ -z "$REAL_TMP" ]; then refuse_out; fi]==],
    new = [==[if false; then refuse_out; fi]==] },
  { id = "MD69", file = "tools/make-media.sh", desc = "make-media: a sibling of the repo (same prefix) is allowed",
    old = [==[case "$REAL_OUT/" in "$REAL_ROOT"/*) ;; *)]==],
    new = [==[case "$REAL_OUT/" in "$REAL_ROOT"*) ;; *)]==] },
  { id = "MD70", file = "tools/make-media.sh", desc = "make-media: a sibling of TMPDIR (same prefix) is allowed",
    old = [==[case "$REAL_OUT/" in "$REAL_TMP"/*) ;; *) refuse_out ;; esac]==],
    new = [==[case "$REAL_OUT/" in "$REAL_TMP"*) ;; *) refuse_out ;; esac]==] },
  { id = "MD71", file = "tools/make-media.sh", desc = "make-media: the files are renamed into place one by one as they are copied",
    old = [==[for name in Logo Status-Positive Status-Neutral Status-Negative; do
  cp "$TMP/$name.tga" "$STAGE/$name.tga"
done
]==],
    new = [==[for name in Logo Status-Positive Status-Neutral Status-Negative; do
  cp "$TMP/$name.tga" "$STAGE/$name.tga"
  mv -f "$STAGE/$name.tga" "$OUT/$name.tga"
done
]==] },
  { id = "MD72", file = "assets/source/status-positive.svg", desc = "SVG: a single-quoted opacity on the fill circle",
    old = [==[r="26.5" fill="#3cb83a"/>]==],
    new = [==[r="26.5" fill="#3cb83a" opacity='0.5'/>]==] },
  { id = "MD73", file = "assets/source/status-neutral.svg", desc = "SVG: a transform on the dash",
    old = [==[<path ]==],
    new = [==[<path transform="translate(1 0)" ]==] },
  { id = "FX09", file = "spec/helpers/svg.lua", desc = "svg: text that is not an attribute is not refused",
    old = [==[if unread ~= "" then]==],
    new = [==[if false then]==] },
  { id = "FX11", file = "spec/helpers/svg.lua", desc = "svg: a namespaced attribute leaves its prefix unread",
    old = [==[rest:gsub('[%w%-:]+="[^"]*"', "")]==],
    new = [==[rest:gsub('[%w%-]+="[^"]*"', "")]==] },

  -- TASK-005: Store (ST), Init (IN) and the fakes and helpers it changes (F22-F31).
  { id = "ST01", file = "PlayerCodex/Core/Store.lua", desc = "Migrate: a store that is not a table is used as it is",
    old = [==[  if type(store) ~= "table" then store = {} end]==], new = [==[]==] },
  { id = "ST02", file = "PlayerCodex/Core/Store.lua", desc = "Migrate: a version that is not a number is used as one",
    old = [==[  if type(from) ~= "number" or from % 1 ~= 0 or from < 0 then from = 0 end]==],
    new = [==[  if from == nil or from % 1 ~= 0 or from < 0 then from = 0 end]==] },
  { id = "ST03", file = "PlayerCodex/Core/Store.lua", desc = "Migrate: a fractional version is kept (NaN and infinities still refused)",
    old = [==[  if type(from) ~= "number" or from % 1 ~= 0 or from < 0 then from = 0 end]==],
    new = [==[  if type(from) ~= "number" or from ~= from or from == 1 / 0 or from == -1 / 0 or from < 0 then from = 0 end]==] },
  { id = "ST04", file = "PlayerCodex/Core/Store.lua", desc = "Migrate: a newer version is lowered to VERSION",
    old = [==[  store.version = math.max(from, Store.VERSION)]==], new = [==[  store.version = Store.VERSION]==] },
  { id = "ST05", file = "PlayerCodex/Core/Store.lua", desc = "Migrate: the step of the stored version runs again",
    old = [==[  for v = from + 1, Store.VERSION do]==], new = [==[  for v = math.max(from, 1), Store.VERSION do]==] },
  { id = "ST06", file = "PlayerCodex/Core/Store.lua", desc = "Migrate: the last step never runs",
    old = [==[  for v = from + 1, Store.VERSION do]==], new = [==[  for v = from + 1, Store.VERSION - 1 do]==] },
  { id = "ST07", file = "PlayerCodex/Core/Store.lua", desc = "Migrate: a version without a step calls nil",
    old = [==[    if step then step(store) end]==], new = [==[    step(store)]==] },
  { id = "ST08", file = "PlayerCodex/Core/Store.lua", desc = "Migrate: notes are made a table before the steps run",
    old = [==[  local from = store.version
]==], new = [==[  if type(store.notes) ~= "table" then store.notes = {} end
  local from = store.version
]==] },
  { id = "ST09", file = "PlayerCodex/Core/Store.lua", desc = "Migrate: notes of the wrong type are kept (pairs raises)",
    old = [==[  if type(store.notes) ~= "table" then store.notes = {} end]==], new = [==[]==] },
  { id = "ST10", file = "PlayerCodex/Core/Store.lua", desc = "Migrate: a note under a key that is no string is repaired",
    old = [==[    if type(key) == "string" and type(note) == "table" then repair(key, note) end]==],
    new = [==[    if type(note) == "table" then repair(key, note) end]==] },
  { id = "ST11", file = "PlayerCodex/Core/Store.lua", desc = "Migrate: an entry that is no table is repaired (raises)",
    old = [==[    if type(key) == "string" and type(note) == "table" then repair(key, note) end]==],
    new = [==[    if type(key) == "string" then repair(key, note) end]==] },
  { id = "ST12", file = "PlayerCodex/Core/Store.lua", desc = "Migrate: an unknown status is kept (DATA-011)",
    old = [==[  if not STATUSES[note.status] then note.status = "neutral" end]==], new = [==[]==] },
  { id = "ST13", file = "PlayerCodex/Core/Store.lua", desc = "Migrate: a status in another case counts as known",
    old = [==[  if not STATUSES[note.status] then note.status = "neutral" end]==],
    new = [==[  if not STATUSES[type(note.status) == "string" and note.status:lower() or note.status] then note.status = "neutral" end]==] },
  { id = "ST14", file = "PlayerCodex/Core/Store.lua", desc = "Migrate: a comment that is not a string is kept",
    old = [==[  if type(note.comment) ~= "string" then note.comment = "" end]==], new = [==[]==] },
  { id = "ST15", file = "PlayerCodex/Core/Store.lua", desc = "Migrate: a missing name is not replaced by the key",
    old = [==[  if not text(note.name) then note.name = key end]==], new = [==[]==] },
  { id = "ST16", file = "PlayerCodex/Core/Store.lua", desc = "Migrate: a blank name is kept",
    old = [==[  if not text(note.name) then note.name = key end]==],
    new = [==[  if type(note.name) ~= "string" then note.name = key end]==] },
  { id = "ST17", file = "PlayerCodex/Core/Store.lua", desc = "Migrate: an unknown source is kept",
    old = [==[  if not SOURCES[note.source] then note.source = "codex" end]==], new = [==[]==] },
  { id = "ST18", file = "PlayerCodex/Core/Store.lua", desc = "Migrate: a missing created is kept",
    old = [==[  if not finite(note.created) then note.created = 0 end]==], new = [==[]==] },
  { id = "ST19", file = "PlayerCodex/Core/Store.lua", desc = "Migrate: a missing updated is kept",
    old = [==[  if not finite(note.updated) then note.updated = 0 end]==], new = [==[]==] },
  { id = "ST20", file = "PlayerCodex/Core/Store.lua", desc = "finite: NaN and infinities pass",
    old = [==[  return type(v) == "number" and v > -huge and v < huge]==], new = [==[  return type(v) == "number"]==] },
  { id = "ST21", file = "PlayerCodex/Core/Store.lua", desc = "finite: +infinity passes",
    old = [==[  return type(v) == "number" and v > -huge and v < huge]==],
    new = [==[  return type(v) == "number" and v > -huge and v <= huge]==] },
  { id = "ST22", file = "PlayerCodex/Core/Store.lua", desc = "Migrate: settings of the wrong type are kept (raises)",
    old = [==[  if type(store.settings) ~= "table" then store.settings = {} end]==], new = [==[]==] },
  { id = "ST23", file = "PlayerCodex/Core/Store.lua", desc = "Migrate: a setting of the wrong type is kept",
    old = [==[    if type(settings[name]) ~= type(default) then]==], new = [==[    if settings[name] == nil then]==] },
  { id = "ST24", file = "PlayerCodex/Core/Store.lua", desc = "Migrate: every store shares the default windows table",
    old = [==[    if type(settings[name]) ~= type(default) then settings[name] = copy(default) end]==], new = [==[    if type(settings[name]) ~= type(default) then settings[name] = default end]==] },
  { id = "ST25", file = "PlayerCodex/Core/Store.lua", desc = "Migrate: an unstamped store is not stamped",
    old = [==[      store.client = client
]==], new = [==[]==] },
  { id = "ST26", file = "PlayerCodex/Core/Store.lua", desc = "Migrate: a mismatched stamp is overwritten (destructive)",
    old = [==[      mismatch = store.client
]==], new = [==[      mismatch = store.client
      store.client = client
]==] },
  { id = "ST27", file = "PlayerCodex/Core/Store.lua", desc = "Migrate: a mismatched stamp is not reported",
    old = [==[      mismatch = store.client
]==], new = [==[      mismatch = nil
]==] },
  { id = "ST28", file = "PlayerCodex/Core/Store.lua", desc = "Migrate: any client value stamps",
    old = [==[  if CLIENTS[client] then]==], new = [==[  if client ~= nil then]==] },
  { id = "ST29", file = "PlayerCodex/Core/Store.lua", desc = "Migrate: a store stamped with the client is reported",
    old = [==[    elseif store.client ~= client then]==], new = [==[    else]==] },
  { id = "ST30", file = "PlayerCodex/Core/Store.lua", desc = "Load: binds without a clock",
    old = [==[  if type(opts) ~= "table" or type(opts.now) ~= "function" or type(opts.canRead) ~= "function" then]==],
    new = [==[  if type(opts) ~= "table" or type(opts.canRead) ~= "function" then]==] },
  { id = "ST31", file = "PlayerCodex/Core/Store.lua", desc = "Load: binds without canRead",
    old = [==[  if type(opts) ~= "table" or type(opts.now) ~= "function" or type(opts.canRead) ~= "function" then]==],
    new = [==[  if type(opts) ~= "table" or type(opts.now) ~= "function" then]==] },
  { id = "ST32", file = "PlayerCodex/Core/Store.lua", desc = "Load: opts that are not a table are indexed (raises)",
    old = [==[  if type(opts) ~= "table" or type(opts.now) ~= "function" or type(opts.canRead) ~= "function" then]==],
    new = [==[  if type(opts.now) ~= "function" or type(opts.canRead) ~= "function" then]==] },
  { id = "ST33", file = "PlayerCodex/Core/Store.lua", desc = "Load: bad opts still migrate the store",
    old = [==[    return store
  end]==], new = [==[    return (Store.Migrate(store, "forever"))
  end]==] },
  { id = "ST34", file = "PlayerCodex/Core/Store.lua", desc = "Load: the mismatch is not returned",
    old = [==[  return migrated, mismatch]==], new = [==[  return migrated]==] },
  { id = "ST35", file = "PlayerCodex/Core/Store.lua", desc = "Load: binds the store as given, not the migrated one",
    old = [==[  db, now, canRead = migrated, opts.now, opts.canRead]==], new = [==[  db, now, canRead = store, opts.now, opts.canRead]==] },
  { id = "ST36", file = "PlayerCodex/Core/Store.lua", desc = "capped: counts bytes, not characters",
    old = [==[    if b < 128 or b > 191 then]==], new = [==[    if true then]==] },
  { id = "ST37", file = "PlayerCodex/Core/Store.lua", desc = "capped: 0xBF (last continuation byte) starts a character",
    old = [==[    if b < 128 or b > 191 then]==], new = [==[    if b < 128 or b >= 191 then]==] },
  { id = "ST38", file = "PlayerCodex/Core/Store.lua", desc = "capped: 0x80 (first continuation byte) starts a character",
    old = [==[    if b < 128 or b > 191 then]==], new = [==[    if b <= 128 or b > 191 then]==] },
  { id = "ST39", file = "PlayerCodex/Core/Store.lua", desc = "capped: DEL (0x7F) counts as no character",
    old = [==[    if b < 128 or b > 191 then]==], new = [==[    if b < 127 or b > 191 then]==] },
  { id = "ST40", file = "PlayerCodex/Core/Store.lua", desc = "capped: keeps one character fewer than the limit",
    old = [==[      if count > n then return s:sub(1, i - 1) end]==], new = [==[      if count >= n then return s:sub(1, i - 1) end]==] },
  { id = "ST41", file = "PlayerCodex/Core/Store.lua", desc = "capped: cuts after the starting byte (splits a character)",
    old = [==[      if count > n then return s:sub(1, i - 1) end]==], new = [==[      if count > n then return s:sub(1, i) end]==] },
  { id = "ST42", file = "PlayerCodex/Core/Store.lua", desc = "the comment limit is 1001",
    old = [==[Store.MAX_COMMENT = 1000]==], new = [==[Store.MAX_COMMENT = 1001]==] },
  { id = "ST43", file = "PlayerCodex/Core/Store.lua", desc = "Save: the comment is not capped",
    old = [==[  comment = function(v) if type(v) == "string" then return capped(v, Store.MAX_COMMENT) end end,]==],
    new = [==[  comment = function(v) if type(v) == "string" then return v end end,]==] },
  { id = "ST44", file = "PlayerCodex/Core/Store.lua", desc = "Save: a comment that is not a string is capped (raises)",
    old = [==[  comment = function(v) if type(v) == "string" then return capped(v, Store.MAX_COMMENT) end end,]==],
    new = [==[  comment = function(v) if v ~= nil then return capped(v, Store.MAX_COMMENT) end end,]==] },
  { id = "ST45", file = "PlayerCodex/Core/Store.lua", desc = "Save: any status is stored",
    old = [==[  status = function(v) if STATUSES[v] then return v end end,]==], new = [==[  status = function(v) return v end,]==] },
  { id = "ST46", file = "PlayerCodex/Core/Store.lua", desc = "Save: level 0 is stored",
    old = [==[  level = function(v) if type(v) == "number" and v >= 1 and v % 1 == 0 then return v end end,]==],
    new = [==[  level = function(v) if type(v) == "number" and v >= 0 and v % 1 == 0 then return v end end,]==] },
  { id = "ST47", file = "PlayerCodex/Core/Store.lua", desc = "Save: a fractional level is stored",
    old = [==[  level = function(v) if type(v) == "number" and v >= 1 and v % 1 == 0 then return v end end,]==],
    new = [==[  level = function(v) if type(v) == "number" and v >= 1 then return v end end,]==] },
  { id = "ST48", file = "PlayerCodex/Core/Store.lua", desc = "Save: a level that is no number is compared (raises)",
    old = [==[  level = function(v) if type(v) == "number" and v >= 1 and v % 1 == 0 then return v end end,]==],
    new = [==[  level = function(v) if v >= 1 and v % 1 == 0 then return v end end,]==] },
  { id = "ST49", file = "PlayerCodex/Core/Store.lua", desc = "text: a blank string is a value",
    old = [==[  if type(v) == "string" and v ~= "" then return v end]==], new = [==[  if type(v) == "string" then return v end]==] },
  { id = "ST50", file = "PlayerCodex/Core/Store.lua", desc = "text: any non-blank value is text",
    old = [==[  if type(v) == "string" and v ~= "" then return v end]==], new = [==[  if v ~= nil and v ~= "" then return v end]==] },
  { id = "ST51", file = "PlayerCodex/Core/Store.lua", desc = "Save: the empty key is accepted",
    old = [==[  if not canRead(key) or type(key) ~= "string" or key == "" then return false end]==],
    new = [==[  if not canRead(key) or type(key) ~= "string" then return false end]==] },
  { id = "ST52", file = "PlayerCodex/Core/Store.lua", desc = "Save: a key that is no string is accepted",
    old = [==[  if not canRead(key) or type(key) ~= "string" or key == "" then return false end]==],
    new = [==[  if not canRead(key) or key == nil or key == "" then return false end]==] },
  { id = "ST53", file = "PlayerCodex/Core/Store.lua", desc = "Save: the key is used unvetted",
    old = [==[  if not canRead(key) or type(key) ~= "string" or key == "" then return false end]==],
    new = [==[  if type(key) ~= "string" or key == "" then return false end]==] },
  { id = "ST54", file = "PlayerCodex/Core/Store.lua", desc = "unbound Store reads every key (Get, Save and Delete raise before Load)",
    old = [==[local db, now, canRead = nil, nil, refuse]==], new = [==[local db, now, canRead = nil, nil, function() return true end]==] },
  { id = "ST55", file = "PlayerCodex/Core/Store.lua", desc = "Save: created is stamped on every save",
    old = [==[  note.updated = t
]==], new = [==[  note.updated, note.created = t, t
]==] },
  { id = "ST56", file = "PlayerCodex/Core/Store.lua", desc = "Save: updated is never stamped",
    old = [==[  note.updated = t
]==], new = [==[]==] },
  { id = "ST57", file = "PlayerCodex/Core/Store.lua", desc = "Save: the source changes on later saves",
    old = [==[  note.updated = t
]==], new = [==[  note.updated = t
  if SOURCES[fields.source] then note.source = fields.source end
]==] },
  { id = "ST58", file = "PlayerCodex/Core/Store.lua", desc = "Save: an unknown source is stored on creation",
    old = [==[    if not canRead(source) or not SOURCES[source] then source = "codex" end]==],
    new = [==[    if not canRead(source) or source == nil then source = "codex" end]==] },
  { id = "ST59", file = "PlayerCodex/Core/Store.lua", desc = "Save: the source is used unvetted",
    old = [==[    if not canRead(source) or not SOURCES[source] then source = "codex" end]==],
    new = [==[    if not SOURCES[source] then source = "codex" end]==] },
  { id = "ST60", file = "PlayerCodex/Core/Store.lua", desc = "Save: field values are used unvetted",
    old = [==[    if canRead(v) then]==], new = [==[    if true then]==] },
  { id = "ST61", file = "PlayerCodex/Core/Store.lua", desc = "Save: an entry that is no note is updated as one (raises)",
    old = [==[  local note = db.notes[key]
  if type(note) ~= "table" then
    local source]==], new = [==[  local note = db.notes[key]
  if note == nil then
    local source]==] },
  { id = "ST62", file = "PlayerCodex/Core/Store.lua", desc = "Save: every save starts a new note (no merge)",
    old = [==[  local note = db.notes[key]
  if type(note) ~= "table" then
    local source]==], new = [==[  local note = db.notes[key]
  if true then
    local source]==] },
  { id = "ST63", file = "PlayerCodex/Core/Store.lua", desc = "Save: a new note starts positive",
    old = [==[    note = { name = key, status = "neutral", comment = "", created = t, source = source }]==],
    new = [==[    note = { name = key, status = "positive", comment = "", created = t, source = source }]==] },
  { id = "ST64", file = "PlayerCodex/Core/Store.lua", desc = "Save: a new note has no comment",
    old = [==[    note = { name = key, status = "neutral", comment = "", created = t, source = source }]==],
    new = [==[    note = { name = key, status = "neutral", created = t, source = source }]==] },
  { id = "ST65", file = "PlayerCodex/Core/Store.lua", desc = "Save: a new note has no name",
    old = [==[    note = { name = key, status = "neutral", comment = "", created = t, source = source }]==],
    new = [==[    note = { status = "neutral", comment = "", created = t, source = source }]==] },
  { id = "ST66", file = "PlayerCodex/Core/Store.lua", desc = "Save: nobody is told",
    old = [==[  notify("save", key)]==], new = [==[]==] },
  { id = "ST67", file = "PlayerCodex/Core/Store.lua", desc = "Save: subscribers are told before the note is stored",
    old = [==[  local t = now()
  local note = db.notes[key]]==], new = [==[  local t = now()
  notify("save", key)
  local note = db.notes[key]]==] },
  { id = "ST68", file = "PlayerCodex/Core/Store.lua", desc = "Save: reports failure",
    old = [==[  notify("save", key)
  return true]==], new = [==[  notify("save", key)
  return false]==] },
  { id = "ST69", file = "PlayerCodex/Core/Store.lua", desc = "Delete: removes and reports what is not a note",
    old = [==[  if not noteOf(key) then return false end]==], new = [==[  if not db then return false end]==] },
  { id = "ST70", file = "PlayerCodex/Core/Store.lua", desc = "Delete: nobody is told",
    old = [==[  notify("delete", key)]==], new = [==[]==] },
  { id = "ST71", file = "PlayerCodex/Core/Store.lua", desc = "Delete: tells about a save",
    old = [==[  notify("delete", key)]==], new = [==[  notify("save", key)]==] },
  { id = "ST72", file = "PlayerCodex/Core/Store.lua", desc = "Delete: the note stays",
    old = [==[  db.notes[key] = nil]==], new = [==[]==] },
  { id = "ST73", file = "PlayerCodex/Core/Store.lua", desc = "noteOf: an entry that is no note is handed out",
    old = [==[  if type(note) ~= "table" then return nil end]==], new = [==[]==] },
  { id = "ST74", file = "PlayerCodex/Core/Store.lua", desc = "noteOf: the key is used unvetted",
    old = [==[  if not canRead(key) or type(key) ~= "string" then return nil end]==],
    new = [==[  if type(key) ~= "string" then return nil end]==] },
  { id = "ST75", file = "PlayerCodex/Core/Store.lua", desc = "noteOf: keys match in any letter case (DATA-004: exact keys only)",
    old = [==[  local note = db.notes[key]
  if type(note) ~= "table" then return nil end]==], new = [==[  local note = db.notes[key] or db.notes[key:lower()]
  if type(note) ~= "table" then return nil end]==] },
  { id = "ST76", file = "PlayerCodex/Core/Store.lua", desc = "All: lists entries that are not notes",
    old = [==[    if type(key) == "string" and type(note) == "table" then out[key] = note end]==],
    new = [==[    out[key] = note]==] },
  { id = "ST77", file = "PlayerCodex/Core/Store.lua", desc = "All: hands out the store's own notes table",
    old = [==[  local out = {}
  if not db then return out end]==], new = [==[  if not db then return {} end
  do return db.notes end
  local out = {}]==] },
  { id = "ST78", file = "PlayerCodex/Core/Store.lua", desc = "All: before Load (raises)",
    old = [==[  if not db then return out end]==], new = [==[]==] },
  { id = "ST79", file = "PlayerCodex/Core/Store.lua", desc = "Count: counts entries that are not notes",
    old = [==[  for _ in pairs(Store.All()) do n = n + 1 end]==],
    new = [==[  for _ in pairs(db and db.notes or {}) do n = n + 1 end]==] },
  { id = "ST80", file = "PlayerCodex/Core/Store.lua", desc = "Setting: reads any stored name",
    old = [==[  if not db or (DEFAULTS[name] == nil and OPTIONAL[name] == nil) then return nil end]==], new = [==[  if not db then return nil end]==] },
  { id = "ST81", file = "PlayerCodex/Core/Store.lua", desc = "Setting: before Load (raises)",
    old = [==[  if not db or (DEFAULTS[name] == nil and OPTIONAL[name] == nil) then return nil end]==], new = [==[  if (DEFAULTS[name] == nil and OPTIONAL[name] == nil) then return nil end]==] },
  { id = "ST82", file = "PlayerCodex/Core/Store.lua", desc = "SetSetting: a value of the wrong type is stored",
    old = [==[  return DEFAULTS[name] ~= nil and type(v) == type(DEFAULTS[name])]==],
    new = [==[  return DEFAULTS[name] ~= nil]==] },
  { id = "ST83", file = "PlayerCodex/Core/Store.lua", desc = "SetSetting: an unknown name is stored",
    old = [==[  return DEFAULTS[name] ~= nil and type(v) == type(DEFAULTS[name])]==],
    new = [==[  return DEFAULTS[name] == nil or type(v) == type(DEFAULTS[name])]==] },
  { id = "ST84", file = "PlayerCodex/Core/Store.lua", desc = "SetSetting: before Load (raises)",
    old = [==[  if not db or not settable(name, v) then return false end]==],
    new = [==[  if not settable(name, v) then return false end]==] },
  { id = "ST85", file = "PlayerCodex/Core/Store.lua", desc = "SetSetting: tells about a value that did not change",
    old = [==[  if settings[name] == v then return true end
]==], new = [==[]==] },
  { id = "ST86", file = "PlayerCodex/Core/Store.lua", desc = "SetSetting: an unchanged value reports failure",
    old = [==[  if settings[name] == v then return true end]==], new = [==[  if settings[name] == v then return false end]==] },
  { id = "ST87", file = "PlayerCodex/Core/Store.lua", desc = "SetSetting: nobody is told",
    old = [==[  notify("setting", name)]==], new = [==[]==] },
  { id = "ST88", file = "PlayerCodex/Core/Store.lua", desc = "SetSetting: the value is not stored",
    old = [==[  settings[name] = v
]==], new = [==[]==] },
  { id = "ST89", file = "PlayerCodex/Core/Store.lua", desc = "OnChange: a subscriber runs unwrapped",
    old = [==[  if type(cb) == "function" then subscribers[#subscribers + 1] = Guard.Safe(cb) end]==],
    new = [==[  if type(cb) == "function" then subscribers[#subscribers + 1] = cb end]==] },
  { id = "ST90", file = "PlayerCodex/Core/Store.lua", desc = "OnChange: a non-function is subscribed",
    old = [==[  if type(cb) == "function" then subscribers[#subscribers + 1] = Guard.Safe(cb) end]==],
    new = [==[  if cb ~= nil then subscribers[#subscribers + 1] = Guard.Safe(cb) end]==] },
  { id = "ST91", file = "PlayerCodex/Core/Store.lua", desc = "notify: a subscriber added during a change hears it",
    old = [==[  for _, cb in ipairs(snapshot) do cb(kind, key) end]==], new = [==[  for _, cb in ipairs(subscribers) do cb(kind, key) end]==] },
  { id = "ST92", file = "PlayerCodex/Core/Store.lua", desc = "Get: hands out a copy, not the stored note",
    old = [==[function Store.Get(key)
  return noteOf(key)]==], new = [==[function Store.Get(key)
  local n = noteOf(key)
  if not n then return nil end
  local c = {}
  for k, v in pairs(n) do c[k] = v end
  return c]==] },
  { id = "ST93", file = "PlayerCodex/Core/Store.lua", desc = "Save: a new note reads the clock twice",
    old = [==[    note = { name = key, status = "neutral", comment = "", created = t, source = source }]==],
    new = [==[    note = { name = key, status = "neutral", comment = "", created = now(), source = source }]==] },
  { id = "ST94", file = "PlayerCodex/Core/Store.lua", desc = "Load: binds the store before it is migrated (a failed migration leaves it bound)",
    old = [==[  local migrated, mismatch = Store.Migrate(store, opts.client)
  db, now, canRead = migrated, opts.now, opts.canRead]==], new = [==[  db, now, canRead = store, opts.now, opts.canRead
  local migrated, mismatch = Store.Migrate(store, opts.client)
  db = migrated]==] },
  { id = "ST95", file = "PlayerCodex/Core/Store.lua", desc = "capped: 0xC0 counts as a continuation byte",
    old = [==[    if b < 128 or b > 191 then]==], new = [==[    if b < 128 or b > 192 then]==] },

  -- TASK-005 validation, iteration 1: the test-quality review's survivors (A06, A07, A12,
  -- A25, A29, D07 of its catalogs) and the freeze on a hostile stored version.
  { id = "ST96", file = "PlayerCodex/Core/Store.lua", desc = "finite: -infinity is a valid stamp",
    old = [==[return type(v) == "number" and v > -huge and v < huge]==],
    new = [==[return type(v) == "number" and v >= -huge and v < huge]==] },
  { id = "ST97", file = "PlayerCodex/Core/Store.lua", desc = "repair: a broken updated becomes the created stamp, not 0",
    old = [==[if not finite(note.updated) then note.updated = 0 end]==],
    new = [==[if not finite(note.updated) then note.updated = note.created end]==] },
  { id = "ST98", file = "PlayerCodex/Core/Store.lua", desc = "Migrate: a client stamp of false counts as unstamped",
    old = [==[if store.client == nil then]==], new = [==[if not store.client then]==] },
  { id = "ST99", file = "PlayerCodex/Core/Store.lua", desc = "Save: subscribers are told before the updated stamp is set",
    old = [==[  note.updated = t
  notify("save", key)]==], new = [==[  notify("save", key)
  note.updated = t]==] },
  { id = "ST100", file = "PlayerCodex/Core/Store.lua", desc = "SetSetting: a name that is not a setting is accepted with a nil value",
    old = [==[  return DEFAULTS[name] ~= nil and type(v) == type(DEFAULTS[name])]==],
    new = [==[  return type(v) == type(DEFAULTS[name])]==] },
  { id = "ST101", file = "PlayerCodex/Core/Store.lua", desc = "comment: the empty string is refused (a comment cannot be cleared)",
    old = [==[comment = function(v) if type(v) == "string" then return capped(v, Store.MAX_COMMENT) end end,]==],
    new = [==[comment = function(v) if type(v) == "string" and v ~= "" then return capped(v, Store.MAX_COMMENT) end end,]==] },
  { id = "ST102", file = "PlayerCodex/Core/Store.lua", desc = "Migrate: a negative stored version is kept (the step loop runs for billions of rounds, or for ever)",
    old = [==[or from % 1 ~= 0 or from < 0 then from = 0 end]==], new = [==[or from % 1 ~= 0 then from = 0 end]==] },
  { id = "ST103", file = "PlayerCodex/Core/Store.lua", desc = "Migrate: a fractional, NaN or infinite stored version is kept",
    old = [==[if type(from) ~= "number" or from % 1 ~= 0 or from < 0 then from = 0 end]==],
    new = [==[if type(from) ~= "number" or from < 0 then from = 0 end]==] },
  { id = "ST104", file = "PlayerCodex/Core/Store.lua", desc = "Migrate: only a version below -1e9 is unversioned (a million rounds for -1e6)",
    old = [==[or from % 1 ~= 0 or from < 0 then from = 0 end]==], new = [==[or from % 1 ~= 0 or from < -1e9 then from = 0 end]==] },
  { id = "ST105", file = "PlayerCodex/Core/Store.lua", desc = "Migrate: a negative stored version skips every step (as a current one)",
    old = [==[if type(from) ~= "number" or from % 1 ~= 0 or from < 0 then from = 0 end]==],
    new = [==[if type(from) ~= "number" or from % 1 ~= 0 then from = 0 elseif from < 0 then from = Store.VERSION end]==] },

  { id = "IN01", file = "PlayerCodex/Core/Init.lua", desc = "the frame is made on unsupported clients",
    old = [==[if Client.Supported() then]==], new = [==[if true then]==] },
  { id = "IN02", file = "PlayerCodex/Core/Init.lua", desc = "no frame is ever made",
    old = [==[if Client.Supported() then]==], new = [==[if false then]==] },
  { id = "IN03", file = "PlayerCodex/Core/Init.lua", desc = "ADDON_LOADED is not registered",
    old = [==[  frame:RegisterEvent("ADDON_LOADED")
]==], new = [==[]==] },
  { id = "IN04", file = "PlayerCodex/Core/Init.lua", desc = "PLAYER_LOGIN is not registered",
    old = [==[  frame:RegisterEvent("PLAYER_LOGIN")
]==], new = [==[]==] },
  { id = "IN05", file = "PlayerCodex/Core/Init.lua", desc = "OnEvent runs unwrapped",
    old = [==[  frame:SetScript("OnEvent", Guard.Safe(onEvent))]==], new = [==[  frame:SetScript("OnEvent", onEvent)]==] },
  { id = "IN06", file = "PlayerCodex/Core/Init.lua", desc = "another addon's ADDON_LOADED loads the store",
    old = [==[    if name ~= addonName or loaded then return end]==], new = [==[    if loaded then return end]==] },
  { id = "IN07", file = "PlayerCodex/Core/Init.lua", desc = "every ADDON_LOADED of its own loads the store again",
    old = [==[    if name ~= addonName or loaded then return end]==], new = [==[    if name ~= addonName then return end]==] },
  { id = "IN08", file = "PlayerCodex/Core/Init.lua", desc = "the store is never marked loaded",
    old = [==[    loaded = true
]==], new = [==[]==] },
  { id = "IN09", file = "PlayerCodex/Core/Init.lua", desc = "the migrated store is not put back in PlayerCodexDB",
    old = [==[  PlayerCodexDB = db
]==], new = [==[]==] },
  { id = "IN10", file = "PlayerCodex/Core/Init.lua", desc = "a client mismatch is not noted",
    old = [==[  if mismatch ~= nil then]==], new = [==[  if false then]==] },
  { id = "IN11", file = "PlayerCodex/Core/Init.lua", desc = "a client mismatch is noted for every store",
    old = [==[  if mismatch ~= nil then]==], new = [==[  if true then]==] },
  { id = "IN12", file = "PlayerCodex/Core/Init.lua", desc = "a stamp that names no client is shown raw",
    old = [==[    local shown = (mismatch == "forever" or mismatch == "retail") and mismatch or L["unknown"]]==],
    new = [==[    local shown = tostring(mismatch)]==] },
  { id = "IN13", file = "PlayerCodex/Core/Init.lua", desc = "the client names are swapped",
    old = [==[local CLIENT = (Client.IS_FOREVER and "forever") or (Client.IS_RETAIL and "retail") or nil]==],
    new = [==[local CLIENT = (Client.IS_FOREVER and "retail") or (Client.IS_RETAIL and "forever") or nil]==] },
  { id = "IN14", file = "PlayerCodex/Core/Init.lua", desc = "Store gets no clock",
    old = [==[{ client = CLIENT, now = time, canRead = Guard.CanRead }]==], new = [==[{ client = CLIENT, canRead = Guard.CanRead }]==] },
  { id = "IN15", file = "PlayerCodex/Core/Init.lua", desc = "Store gets a canRead that reads everything",
    old = [==[{ client = CLIENT, now = time, canRead = Guard.CanRead }]==],
    new = [==[{ client = CLIENT, now = time, canRead = function() return true end }]==] },
  { id = "IN16", file = "PlayerCodex/Core/Init.lua", desc = "a second PLAYER_LOGIN runs everything again",
    old = [==[  elseif event == "PLAYER_LOGIN" and not started then]==], new = [==[  elseif event == "PLAYER_LOGIN" then]==] },
  { id = "IN17", file = "PlayerCodex/Core/Init.lua", desc = "the registrations run before the core is configured",
    old = [==[  for _, step in ipairs(STEPS) do step() end
  local list = {}
  for i, e in ipairs(entries) do list[i] = e end
  for _, e in ipairs(list) do e.run() end]==], new = [==[  local list = {}
  for i, e in ipairs(entries) do list[i] = e end
  for _, e in ipairs(list) do e.run() end
  for _, step in ipairs(STEPS) do step() end]==] },
  { id = "IN18", file = "PlayerCodex/Core/Init.lua", desc = "the registrations never run",
    old = [==[  for _, e in ipairs(list) do e.run() end]==], new = [==[]==] },
  { id = "IN19", file = "PlayerCodex/Core/Init.lua", desc = "a registration made during login runs twice (no snapshot)",
    old = [==[  for _, e in ipairs(list) do e.run() end]==], new = [==[  for _, e in ipairs(entries) do e.run() end]==] },
  { id = "IN20", file = "PlayerCodex/Core/Init.lua", desc = "started is set after the registrations (one made during login never runs)",
    old = [==[  started = true
  for _, step in ipairs(STEPS) do step() end
  local list = {}
  for i, e in ipairs(entries) do list[i] = e end
  for _, e in ipairs(list) do e.run() end]==], new = [==[  for _, step in ipairs(STEPS) do step() end
  local list = {}
  for i, e in ipairs(entries) do list[i] = e end
  for _, e in ipairs(list) do e.run() end
  started = true]==] },
  { id = "IN21", file = "PlayerCodex/Core/Init.lua", desc = "a registration after login never runs",
    old = [==[  if started then run() end]==], new = [==[]==] },
  { id = "IN22", file = "PlayerCodex/Core/Init.lua", desc = "a registration runs unwrapped",
    old = [==[  local run = Guard.Safe(fn)]==], new = [==[  local run = fn]==] },
  { id = "IN23", file = "PlayerCodex/Core/Init.lua", desc = "Register accepts a taken name",
    old = [==[  if type(name) ~= "string" or name == "" or taken[name] or type(fn) ~= "function" then return false end]==],
    new = [==[  if type(name) ~= "string" or name == "" or type(fn) ~= "function" then return false end]==] },
  { id = "IN24", file = "PlayerCodex/Core/Init.lua", desc = "Register never marks a name taken",
    old = [==[  taken[name] = true
]==], new = [==[]==] },
  { id = "IN25", file = "PlayerCodex/Core/Init.lua", desc = "Register accepts the empty name",
    old = [==[  if type(name) ~= "string" or name == "" or taken[name] or type(fn) ~= "function" then return false end]==],
    new = [==[  if type(name) ~= "string" or taken[name] or type(fn) ~= "function" then return false end]==] },
  { id = "IN26", file = "PlayerCodex/Core/Init.lua", desc = "Register accepts a name that is no string",
    old = [==[  if type(name) ~= "string" or name == "" or taken[name] or type(fn) ~= "function" then return false end]==],
    new = [==[  if name == nil or name == "" or taken[name] or type(fn) ~= "function" then return false end]==] },
  { id = "IN27", file = "PlayerCodex/Core/Init.lua", desc = "Register accepts a non-function",
    old = [==[  if type(name) ~= "string" or name == "" or taken[name] or type(fn) ~= "function" then return false end]==],
    new = [==[  if type(name) ~= "string" or name == "" or taken[name] or fn == nil then return false end]==] },
  { id = "IN28", file = "PlayerCodex/Core/Init.lua", desc = "Register reports failure",
    old = [==[  if started then run() end
  return true]==], new = [==[  if started then run() end
  return false]==] },
  { id = "IN29", file = "PlayerCodex/Core/Init.lua", desc = "Registered hands out its own list",
    old = [==[  local out = {}
  for i, e in ipairs(entries) do out[i] = e.name end
  return out]==], new = [==[  Init.names = Init.names or {}
  for i, e in ipairs(entries) do Init.names[i] = e.name end
  return Init.names]==] },
  { id = "IN30", file = "PlayerCodex/Core/Init.lua", desc = "the realm is not read at login",
    old = [==[  Guard.Safe(function() Client.PlayerRealm() end),]==], new = [==[  Guard.Safe(function() end),]==] },
  { id = "IN31", file = "PlayerCodex/Core/Init.lua", desc = "Names is not configured",
    old = [==[    Names.Init({ surnames = Client.UsesSurnames(), playerRealm = Client.PlayerRealm, canRead = Guard.CanRead })]==],
    new = [==[]==] },
  { id = "IN32", file = "PlayerCodex/Core/Init.lua", desc = "Names always gets the Forever form",
    old = [==[surnames = Client.UsesSurnames(),]==], new = [==[surnames = true,]==] },
  { id = "IN33", file = "PlayerCodex/Core/Init.lua", desc = "Names gets no player realm",
    old = [==[playerRealm = Client.PlayerRealm, canRead = Guard.CanRead })]==], new = [==[canRead = Guard.CanRead })]==] },
  { id = "IN34", file = "PlayerCodex/Core/Init.lua", desc = "Names gets a canRead that reads everything",
    old = [==[playerRealm = Client.PlayerRealm, canRead = Guard.CanRead })]==],
    new = [==[playerRealm = Client.PlayerRealm, canRead = function() return true end })]==] },
  { id = "IN35", file = "PlayerCodex/Core/Init.lua", desc = "Format is not configured",
    old = [==[    Format.Init({ canRead = Guard.CanRead, classColors = RAID_CLASS_COLORS,]==],
    new = [==[    local _ = ({ canRead = Guard.CanRead, classColors = RAID_CLASS_COLORS,]==] },
  { id = "IN36", file = "PlayerCodex/Core/Init.lua", desc = "Format gets no class colours",
    old = [==[classColors = RAID_CLASS_COLORS,]==], new = [==[classColors = nil,]==] },
  { id = "IN37", file = "PlayerCodex/Core/Init.lua", desc = "Format gets no class names",
    old = [==[      classNames = LOCALIZED_CLASS_NAMES_MALE, date = date })]==], new = [==[      date = date })]==] },
  { id = "IN38", file = "PlayerCodex/Core/Init.lua", desc = "Format gets no date",
    old = [==[      classNames = LOCALIZED_CLASS_NAMES_MALE, date = date })]==], new = [==[      classNames = LOCALIZED_CLASS_NAMES_MALE })]==] },
  { id = "IN39", file = "PlayerCodex/Core/Init.lua", desc = "Format gets a canRead that reads everything",
    old = [==[    Format.Init({ canRead = Guard.CanRead, classColors = RAID_CLASS_COLORS,]==],
    new = [==[    Format.Init({ canRead = function() return true end, classColors = RAID_CLASS_COLORS,]==] },
  { id = "IN40", file = "PlayerCodex/Core/Init.lua", desc = "Guard is not started",
    old = [==[  Guard.Safe(function() Guard.Start() end),]==], new = [==[  Guard.Safe(function() end),]==] },
  { id = "IN41", file = "PlayerCodex/Core/Init.lua", desc = "the realm step is not wrapped on its own",
    old = [==[  Guard.Safe(function() Client.PlayerRealm() end),]==], new = [==[  function() Client.PlayerRealm() end,]==] },
  { id = "IN42", file = "PlayerCodex/Core/Init.lua", desc = "the Names step is not wrapped on its own",
    old = [==[  Guard.Safe(function()
    Names.Init(]==], new = [==[  (function(f) return f end)(function()
    Names.Init(]==] },
  { id = "IN43", file = "PlayerCodex/Core/Init.lua", desc = "the Format step is not wrapped on its own",
    old = [==[  Guard.Safe(function()
    Format.Init(]==], new = [==[  (function(f) return f end)(function()
    Format.Init(]==] },
  { id = "IN44", file = "PlayerCodex/Core/Init.lua", desc = "the Guard step is not wrapped on its own",
    old = [==[  Guard.Safe(function() Guard.Start() end),]==], new = [==[  function() Guard.Start() end,]==] },
  { id = "IN45", file = "PlayerCodex/Core/Init.lua", desc = "Guard starts before Names and Format",
    old = [==[local STEPS = {
  Guard.Safe(function() Client.PlayerRealm() end),]==], new = [==[local STEPS = {
  Guard.Safe(function() Guard.Start() end),
  Guard.Safe(function() Client.PlayerRealm() end),]==] },
  { id = "IN46", file = "PlayerCodex/Core/Init.lua", desc = "a failed load is retried by a repeated ADDON_LOADED",
    old = [==[    loaded = true
    loadStore()]==], new = [==[    loadStore()
    loaded = true]==] },

  { id = "IN47", file = "PlayerCodex/Core/Init.lua", desc = "Format gets no canRead (Format.Init refuses, silently)",
    old = [==[    Format.Init({ canRead = Guard.CanRead, classColors = RAID_CLASS_COLORS,]==],
    new = [==[    Format.Init({ classColors = RAID_CLASS_COLORS,]==] },
  { id = "IN48", file = "PlayerCodex/Core/Init.lua", desc = "Names gets no canRead (Names.Init refuses, silently)",
    old = [==[playerRealm = Client.PlayerRealm, canRead = Guard.CanRead })]==], new = [==[playerRealm = Client.PlayerRealm })]==] },
  { id = "IN49", file = "PlayerCodex/Core/Init.lua", desc = "Names gets no surname form (Forever keys by realm)",
    old = [==[surnames = Client.UsesSurnames(),]==], new = [==[]==] },

  -- TASK-005 validation, iteration 1 (B10, B11, B26, B27, D02 of the test-quality review).
  { id = "IN50", file = "PlayerCodex/Core/Init.lua", desc = "the mismatch note shows any string stamp as it is",
    old = [==[local shown = (mismatch == "forever" or mismatch == "retail") and mismatch or L["unknown"]]==],
    new = [==[local shown = type(mismatch) == "string" and mismatch or L["unknown"]]==] },
  { id = "IN51", file = "PlayerCodex/Core/Init.lua", desc = "a client stamp of false is no mismatch (truthy test)",
    old = [==[if mismatch ~= nil then]==], new = [==[if mismatch then]==] },
  { id = "IN52", file = "PlayerCodex/Core/Init.lua", desc = "ADDON_LOADED's name is compared without case",
    old = [==[if name ~= addonName or loaded then return end]==],
    new = [==[if tostring(name):lower() ~= addonName:lower() or loaded then return end]==] },
  { id = "IN53", file = "PlayerCodex/Core/Init.lua", desc = "the SavedVariables are replaced only when there is none (a non-table stays)",
    old = [==[PlayerCodexDB = db
  if mismatch]==], new = [==[PlayerCodexDB = PlayerCodexDB or db
  if mismatch]==] },
  { id = "IN54", file = "PlayerCodex/Core/Init.lua", desc = "the addon name is hard-coded, not the one the client reports",
    old = [==[if name ~= addonName or loaded then return end]==], new = [==[if name ~= "PlayerCodex" or loaded then return end]==] },

  { id = "F22", file = "spec/helpers/ui.lua", desc = "the SavedVariables are assigned before the files run (re-anchored TASK-020)",
    old = [==[  load_addon(dir, { unpack(files, 1, split) }, env, ns, name)
]==], new = [==[  if opts.db ~= nil then addon.assign(env, "PlayerCodexDB", deepcopy(opts.db)) end
  load_addon(dir, { unpack(files, 1, split) }, env, ns, name)
]==] },
  { id = "F23", file = "spec/helpers/ui.lua", desc = "the SavedVariables are the spec's own table, not a copy",
    old = [==[  if opts.db ~= nil then addon.assign(env, "PlayerCodexDB", deepcopy(opts.db)) end]==],
    new = [==[  if opts.db ~= nil then addon.assign(env, "PlayerCodexDB", opts.db) end]==] },
  { id = "F24", file = "spec/helpers/ui.lua", desc = "ADDON_LOADED carries no containsBindings",
    old = [==[    fake.fire("ADDON_LOADED", name, false)]==], new = [==[    fake.fire("ADDON_LOADED", name)]==] },
  { id = "F25", file = "spec/helpers/ui.lua", desc = "login = false still fires the login events",
    old = [==[  if opts.login ~= false then]==], new = [==[  if true then]==] },
  { id = "F26", file = "spec/helpers/ui.lua", desc = "the SavedVariables are logged as the addon's write",
    old = [==[  if opts.db ~= nil then addon.assign(env, "PlayerCodexDB", deepcopy(opts.db)) end]==],
    new = [==[  if opts.db ~= nil then env.PlayerCodexDB = deepcopy(opts.db) end]==] },
  { id = "F27", file = "spec/helpers/ui.lua", desc = "a saved false is not assigned",
    old = [==[  if opts.db ~= nil then addon.assign(env, "PlayerCodexDB", deepcopy(opts.db)) end]==],
    new = [==[  if opts.db then addon.assign(env, "PlayerCodexDB", deepcopy(opts.db)) end]==] },
  { id = "F28", file = "spec/helpers/ui.lua", desc = "filesBefore includes the entry itself",
    old = [==[    if f == entry then return out end]==], new = [==[    out[#out + 1] = f
    if f == entry then return out end]==] },
  { id = "F29", file = "spec/helpers/ui.lua", desc = "filesBefore returns every file for an entry not in the TOC",
    old = [==[  error("ui.filesBefore: " .. tostring(entry) .. " is not in the TOC", 2)]==], new = [==[  return out]==] },
  { id = "F30", file = "spec/helpers/apis.lua", desc = "Menu.ModifyMenu's registrations are not exposed",
    old = [==[  fake.menuCallbacks = menuCallbacks]==], new = [==[  fake.menuCallbacks = {}]==] },
  { id = "F31", file = "spec/helpers/apis.lua", desc = "the client has no RAID_CLASS_COLORS",
    old = [==[  g.RAID_CLASS_COLORS = classes.raidClassColors()]==], new = [==[]==] },

  -- TASK-005 validation, iteration 1: the time bound (spec/helpers/budget.lua) and ui.load's name option.
  { id = "F32", file = "spec/helpers/budget.lua", desc = "the compiler stays on (a compiled loop runs to its end, no hook sees it)",
    old = [==[    jit.off()
]==], new = [==[]==] },
  { id = "F33", file = "spec/helpers/budget.lua", desc = "the hook is left set after the call",
    old = [==[  debug.sethook(hook, mask, count)
]==], new = [==[]==] },
  { id = "F34", file = "spec/helpers/budget.lua", desc = "an error the function raises reads as running out of budget",
    old = [==[  error(r[2], 0)
end]==], new = [==[  return false
end]==] },
  { id = "F35", file = "spec/helpers/budget.lua", desc = "the compiler is left off after the call",
    old = [==[  if compiling then jit.on() end
]==], new = [==[]==] },
  { id = "F36", file = "spec/helpers/budget.lua", desc = "the budget argument is ignored",
    old = [==[instructions or budget.DEFAULT]==], new = [==[budget.DEFAULT]==] },
  { id = "F37", file = "spec/helpers/budget.lua", desc = "trailing nil results are lost",
    old = [==[return true, unpack(r, 2, r.n)]==], new = [==[return true, unpack(r, 2)]==] },
  { id = "F38", file = "spec/helpers/budget.lua", desc = "the default budget is two billion instructions",
    old = [==[budget.DEFAULT = 200000]==], new = [==[budget.DEFAULT = 2e9]==] },
  { id = "F39", file = "spec/helpers/ui.lua", desc = "ui.load does not pass the name to the files (re-anchored TASK-020)",
    old = [==[  load_addon(dir, { unpack(files, split + 1) }, env, ns, name)]==], new = [==[  load_addon(dir, { unpack(files, split + 1) }, env, ns)]==] },
  { id = "F40", file = "spec/helpers/ui.lua", desc = "ADDON_LOADED always names PlayerCodex",
    old = [==[    fake.fire("ADDON_LOADED", name, false)]==], new = [==[    fake.fire("ADDON_LOADED", ADDON_NAME, false)]==] },
  { id = "F41", file = "spec/helpers/load_addon.lua", desc = "load_addon ignores the name it is given",
    old = [==[local addonName = name or dir:match("([^/]+)/*$")]==], new = [==[local addonName = dir:match("([^/]+)/*$")]==] },
  -- TASK-010: ChatDecor (CD).
  { id = "CD01", file = "PlayerCodex/Integrations/ChatDecor.lua", desc = "paused: the chat lock is ignored (CHAT-008)",
    old = [==[  return Guard.IsChatLocked() or Store.Setting("chatIcons") ~= true]==],
    new = [==[  return Store.Setting("chatIcons") ~= true]==] },
  { id = "CD02", file = "PlayerCodex/Integrations/ChatDecor.lua", desc = "paused: the chatIcons setting is ignored",
    old = [==[  return Guard.IsChatLocked() or Store.Setting("chatIcons") ~= true]==],
    new = [==[  return Guard.IsChatLocked()]==] },
  { id = "CD03", file = "PlayerCodex/Integrations/ChatDecor.lua", desc = "paused: locked and icons off must both hold",
    old = [==[  return Guard.IsChatLocked() or Store.Setting("chatIcons") ~= true]==],
    new = [==[  return Guard.IsChatLocked() and Store.Setting("chatIcons") ~= true]==] },
  { id = "CD04", file = "PlayerCodex/Integrations/ChatDecor.lua", desc = "paused: a setting that is not there counts as on",
    old = [==[  return Guard.IsChatLocked() or Store.Setting("chatIcons") ~= true]==],
    new = [==[  return Guard.IsChatLocked() or Store.Setting("chatIcons") == false]==] },
  { id = "CD05", file = "PlayerCodex/Integrations/ChatDecor.lua", desc = "statusOf: a nil key is looked up",
    old = [==[  if key == nil then return nil end
]==], new = [==[]==] },
  { id = "CD06", file = "PlayerCodex/Integrations/ChatDecor.lua", desc = "statusOf: an unnoted key indexes nil",
    old = [==[  if note == nil then return nil end
]==], new = [==[]==] },
  { id = "CD07", file = "PlayerCodex/Integrations/ChatDecor.lua", desc = "statusOf: the note itself instead of its status",
    old = [==[  return note.status]==], new = [==[  return note]==] },
  { id = "CD08", file = "PlayerCodex/Integrations/ChatDecor.lua", desc = "Decorate: text is not vetted",
    old = [==[  if not Guard.CanRead(text) or type(text) ~= "string" then return text end]==],
    new = [==[  if type(text) ~= "string" then return text end]==] },
  { id = "CD09", file = "PlayerCodex/Integrations/ChatDecor.lua", desc = "Decorate: text that is no string is searched",
    old = [==[  if not Guard.CanRead(text) or type(text) ~= "string" then return text end]==],
    new = [==[  if not Guard.CanRead(text) then return text end]==] },
  { id = "CD10", file = "PlayerCodex/Integrations/ChatDecor.lua", desc = "Decorate: an unknown status is concatenated",
    old = [==[  if marker == nil or Marker.IsDecorated(text) then return text end]==], new = [==[  if Marker.IsDecorated(text) then return text end]==] },
  { id = "CD11", file = "PlayerCodex/Integrations/ChatDecor.lua", desc = "Decorate: not idempotent (COMPAT-003)",
    old = [==[  if marker == nil or Marker.IsDecorated(text) then return text end]==], new = [==[  if marker == nil then return text end]==] },
  { id = "CD13", file = "PlayerCodex/Integrations/ChatDecor.lua", desc = "Decorate: the icon after the name",
    old = [==[  return marker .. text]==], new = [==[  return text .. marker]==] },
  { id = "CD14", file = "PlayerCodex/Integrations/ChatDecor.lua", desc = "Decorate: always the positive icon",
    old = [==[  local marker = Marker.Chat(status)]==], new = [==[  local marker = Marker.Chat("positive")]==] },
  { id = "CD16", file = "PlayerCodex/Integrations/ChatDecor.lua", desc = "DecorateSender: the lock check moved below the first argument read (SAFE-009)",
    old = [==[  if paused() then return nameText end
  if not Guard.CanRead(sender) or not Guard.CanRead(nameText) then return nameText end]==],
    new = [==[  if not Guard.CanRead(sender) or not Guard.CanRead(nameText) then return nameText end
  if paused() then return nameText end]==] },
  { id = "CD17", file = "PlayerCodex/Integrations/ChatDecor.lua", desc = "DecorateSender: never paused",
    old = [==[  if paused() then return nameText end
]==], new = [==[]==] },
  { id = "CD18", file = "PlayerCodex/Integrations/ChatDecor.lua", desc = "DecorateSender: the sender is not vetted",
    old = [==[  if not Guard.CanRead(sender) or not Guard.CanRead(nameText) then return nameText end]==],
    new = [==[  if not Guard.CanRead(nameText) then return nameText end]==] },
  { id = "CD19", file = "PlayerCodex/Integrations/ChatDecor.lua", desc = "DecorateSender: the name is not vetted",
    old = [==[  if not Guard.CanRead(sender) or not Guard.CanRead(nameText) then return nameText end]==],
    new = [==[  if not Guard.CanRead(sender) then return nameText end]==] },
  { id = "CD20", file = "PlayerCodex/Integrations/ChatDecor.lua", desc = "DecorateSender: the key from the name text (CHAT-011)",
    old = [==[  return ChatDecor.Decorate(nameText, statusOf((Names.FromChatSender(sender))))]==],
    new = [==[  return ChatDecor.Decorate(nameText, statusOf((Names.FromChatSender(nameText))))]==] },
  { id = "CD21", file = "PlayerCodex/Integrations/ChatDecor.lua", desc = "RewriteSystem: the lock check moved below the first argument read (SAFE-009)",
    old = [==[  if paused() then return msg end
  if not Guard.CanRead(msg) or type(msg) ~= "string" then return msg end]==],
    new = [==[  if not Guard.CanRead(msg) or type(msg) ~= "string" then return msg end
  if paused() then return msg end]==] },
  { id = "CD22", file = "PlayerCodex/Integrations/ChatDecor.lua", desc = "RewriteSystem: never paused",
    old = [==[  if paused() then return msg end
]==], new = [==[]==] },
  { id = "CD23", file = "PlayerCodex/Integrations/ChatDecor.lua", desc = "RewriteSystem: msg is not vetted",
    old = [==[  if not Guard.CanRead(msg) or type(msg) ~= "string" then return msg end]==],
    new = [==[  if type(msg) ~= "string" then return msg end]==] },
  { id = "CD24", file = "PlayerCodex/Integrations/ChatDecor.lua", desc = "RewriteSystem: msg that is no string is rewritten",
    old = [==[  if not Guard.CanRead(msg) or type(msg) ~= "string" then return msg end]==],
    new = [==[  if not Guard.CanRead(msg) then return msg end]==] },
  { id = "CD25", file = "PlayerCodex/Integrations/ChatDecor.lua", desc = "RewriteSystem: returns the substitution count too",
    old = [==[  return (msg:gsub(LINK, relink))]==], new = [==[  return msg:gsub(LINK, relink)]==] },
  { id = "CD26", file = "PlayerCodex/Integrations/ChatDecor.lua", desc = "LINK: the icon before the bracket, unbracketed links too",
    old = [==[local LINK = "(|H(player:[^|]*)|h%[)(.-)%]|h"]==], new = [==[local LINK = "(|H(player:[^|]*)|h)(.-)|h"]==] },
  { id = "CD27", file = "PlayerCodex/Integrations/ChatDecor.lua", desc = "LINK: the text runs to the last link's end (greedy)",
    old = [==[local LINK = "(|H(player:[^|]*)|h%[)(.-)%]|h"]==], new = [==[local LINK = "(|H(player:[^|]*)|h%[)(.*)%]|h"]==] },
  { id = "CD28", file = "PlayerCodex/Integrations/ChatDecor.lua", desc = "relink: the key from the link text (CHAT-011)",
    old = [==[  return open .. ChatDecor.Decorate(text, statusOf((Names.FromLink(data)))) .. "]|h"]==],
    new = [==[  return open .. ChatDecor.Decorate(text, statusOf((Names.FromChatSender(text)))) .. "]|h"]==] },
  { id = "CD29", file = "PlayerCodex/Integrations/ChatDecor.lua", desc = "sender filter: the sender is the text argument",
    old = [==[  return ChatDecor.DecorateSender(decoratedName, (select(2, ...)))]==],
    new = [==[  return ChatDecor.DecorateSender(decoratedName, (select(1, ...)))]==] },
  { id = "CD30", file = "PlayerCodex/Integrations/ChatDecor.lua", desc = "sender filter: the fallback returns the event (PassThrough)",
    old = [==[end, function(_, name) return name end)]==], new = [==[end, Guard.PassThrough)]==] },
  { id = "CD31", file = "PlayerCodex/Integrations/ChatDecor.lua", desc = "system filter: drops the arguments after msg",
    old = [==[  return false, ChatDecor.RewriteSystem(msg), ...]==], new = [==[  return false, ChatDecor.RewriteSystem(msg)]==] },
  { id = "CD32", file = "PlayerCodex/Integrations/ChatDecor.lua", desc = "system filter: the fallback drops the arguments after msg",
    old = [==[end, function(_, _, msg, ...) return false, msg, ... end)]==], new = [==[end, function(_, _, msg) return false, msg end)]==] },
  { id = "CD33", file = "PlayerCodex/Integrations/ChatDecor.lua", desc = "system filter: the fallback discards the line",
    old = [==[end, function(_, _, msg, ...) return false, msg, ... end)]==], new = [==[end, function(_, _, msg, ...) return true, msg, ... end)]==] },
  { id = "CD34", file = "PlayerCodex/Integrations/ChatDecor.lua", desc = "registers at file load instead of through Init",
    old = [==[ns.Init.Register("ChatDecor", function()
  ChatFrameUtil.AddSenderNameFilter(senderFilter)
  ChatFrameUtil.AddMessageEventFilter("CHAT_MSG_SYSTEM", systemFilter)
end)]==], new = [==[ChatFrameUtil.AddSenderNameFilter(senderFilter)
ChatFrameUtil.AddMessageEventFilter("CHAT_MSG_SYSTEM", systemFilter)]==] },
  { id = "CD35", file = "PlayerCodex/Integrations/ChatDecor.lua", desc = "the sender filter is never registered",
    old = [==[  ChatFrameUtil.AddSenderNameFilter(senderFilter)
]==], new = [==[]==] },
  { id = "CD36", file = "PlayerCodex/Integrations/ChatDecor.lua", desc = "the system filter listens to another event",
    old = [==[  ChatFrameUtil.AddMessageEventFilter("CHAT_MSG_SYSTEM", systemFilter)]==],
    new = [==[  ChatFrameUtil.AddMessageEventFilter("CHAT_MSG_SAY", systemFilter)]==] },
  { id = "CD37", file = "PlayerCodex/Integrations/ChatDecor.lua", desc = "the sender filter is registered unwrapped",
    old = [==[  ChatFrameUtil.AddSenderNameFilter(senderFilter)]==],
    new = [==[  ChatFrameUtil.AddSenderNameFilter(function(...) return senderFilter(...) end)]==] },
  { id = "CD38", file = "PlayerCodex/PlayerCodex_Mainline.toc", desc = "ChatDecor is not in the TOC",
    old = [==[Integrations\ChatDecor.lua
]==], new = [==[]==] },
  { id = "CD39", file = "PlayerCodex/Integrations/ChatDecor.lua", desc = "LINK: the link data may run past its own |h",
    old = [==[local LINK = "(|H(player:[^|]*)|h%[)(.-)%]|h"]==], new = [==[local LINK = "(|H(player:.-)|h%[)(.-)%]|h"]==] },
  { id = "CD40", file = "PlayerCodex/Integrations/ChatDecor.lua", desc = "paused: the setting is read before the lock (SAFE-009: nothing but the lock while locked)",
    old = [==[  return Guard.IsChatLocked() or Store.Setting("chatIcons") ~= true]==],
    new = [==[  return Store.Setting("chatIcons") ~= true or Guard.IsChatLocked()]==] },
  { id = "CD41", file = "PlayerCodex/Integrations/ChatDecor.lua", desc = "sender filter: the fallback returns nil",
    old = [==[end, function(_, name) return name end)]==], new = [==[end, function() return nil end)]==] },
  { id = "CD42", file = "PlayerCodex/Integrations/ChatDecor.lua", desc = "relink: the closing bracket is lost",
    old = [==[  return open .. ChatDecor.Decorate(text, statusOf((Names.FromLink(data)))) .. "]|h"]==],
    new = [==[  return open .. ChatDecor.Decorate(text, statusOf((Names.FromLink(data)))) .. "|h"]==] },
  { id = "CD43", file = "PlayerCodex/Integrations/ChatDecor.lua", desc = "RewriteSystem: msg is typed before the lock check (SAFE-009: no read while locked)",
    old = [==[  if paused() then return msg end]==],
    new = [==[  if type(msg) ~= "string" then return msg end
  if paused() then return msg end]==] },
  { id = "CD44", file = "PlayerCodex/Integrations/ChatDecor.lua", desc = "DecorateSender: sender and nameText are compared to nil before the lock check",
    old = [==[  if paused() then return nameText end]==],
    new = [==[  if sender == nil or nameText == nil then return nameText end
  if paused() then return nameText end]==] },
  { id = "CD45", file = "PlayerCodex/Integrations/ChatDecor.lua", desc = "DecorateSender: nameText is typed before the lock check",
    old = [==[  if paused() then return nameText end]==],
    new = [==[  if type(nameText) ~= "string" then return nameText end
  if paused() then return nameText end]==] },
  { id = "CD46", file = "PlayerCodex/Integrations/ChatDecor.lua", desc = "sender filter: the name gets a truth test before the call (and so before the lock check)",
    old = [==[  return ChatDecor.DecorateSender(decoratedName, (select(2, ...)))]==],
    new = [==[  if not decoratedName then return decoratedName end
  return ChatDecor.DecorateSender(decoratedName, (select(2, ...)))]==] },
  { id = "CD47", file = "PlayerCodex/Integrations/ChatDecor.lua", desc = "system filter: the line is used as a table key before the call",
    old = [==[  return false, ChatDecor.RewriteSystem(msg), ...]==],
    new = [==[  local _ = ({})[msg]
  return false, ChatDecor.RewriteSystem(msg), ...]==] },
  { id = "CD48", file = "PlayerCodex/Integrations/ChatDecor.lua", desc = "system filter: the argument after the line is typed before the call",
    old = [==[  return false, ChatDecor.RewriteSystem(msg), ...]==],
    new = [==[  local _ = type((...))
  return false, ChatDecor.RewriteSystem(msg), ...]==] },
  { id = "LF01", file = "spec/helpers/static_rules.lua", desc = "lockFirst: `only` is ignored (anything may follow)",
    old = [==[  if spec.only then
    ok = have == want
  else]==],
    new = [==[  if false then
    ok = have == want
  else]==] },
  { id = "LF02", file = "spec/helpers/static_rules.lua", desc = "lockFirst: reads the raw source, comments count as statements",
    old = [==[  local body = code:sub(bodyStart, bodyEnd - 4)]==],
    new = [==[  local body = src:sub(bodyStart, bodyEnd - 4)]==] },
  { id = "LF03", file = "spec/helpers/static_rules.lua", desc = "lockFirst: the spacing between words matters",
    old = [==[local function squash(s) return (s:gsub("%s+", " "):gsub("^ ", ""):gsub(" $", "")) end]==],
    new = [==[local function squash(s) return (s:gsub("^%s+", ""):gsub("%s+$", "")) end]==] },
  { id = "LF04", file = "spec/helpers/static_rules.lua", desc = "lockFirst: reports the function's header, not the first statement",
    old = [==[  local n = lineOf(code, first and bodyStart + first - 1 or headerAt)]==],
    new = [==[  local n = lineOf(code, headerAt)]==] },
  { id = "LF05", file = "spec/helpers/static_rules.lua", desc = "lockFirst: the first statement may be anywhere in the body",
    old = [==[    ok = have == want or have:sub(1, #want + 1) == want .. " "]==],
    new = [==[    ok = have:find(want, 1, true) ~= nil]==] },
  { id = "LF06", file = "spec/helpers/static_rules.lua", desc = "lockFirst: an empty body passes",
    old = [==[  if ok then return {} end
  local first]==],
    new = [==[  if ok or have == "" then return {} end
  local first]==] },
  -- TASK-011: ChatHover (CH01-CH56, CH89-CH97), NoteTooltip (CH60-CH70), fakes (CH80-CH87).
  { id = "CH01", file = "PlayerCodex/Integrations/ChatHover.lua", desc = "Show: no lock check (hover runs while restricted)",
    old = [==[  if Guard.IsChatLocked() then return end
]==], new = [==[]==] },
  { id = "CH02", file = "PlayerCodex/Integrations/ChatHover.lua", desc = "Show: the lock check moved below the first argument read (SAFE-009 probe)",
    old = [==[  if Guard.IsChatLocked() then return end
  if not Guard.CanRead(linkData) or not Guard.CanRead(owner) then return end
]==], new = [==[  if not Guard.CanRead(linkData) or not Guard.CanRead(owner) then return end
  if Guard.IsChatLocked() then return end
]==] },
  { id = "CH03", file = "PlayerCodex/Integrations/ChatHover.lua", desc = "Show: the link data is not vetted (a secret reaches Names)",
    old = [==[  if not Guard.CanRead(linkData) or not Guard.CanRead(owner) then return end]==],
    new = [==[  if not Guard.CanRead(owner) then return end]==] },
  { id = "CH04", file = "PlayerCodex/Integrations/ChatHover.lua", desc = "Show: the owner is not vetted (a secret chat frame owns the tooltip)",
    old = [==[  if not Guard.CanRead(linkData) or not Guard.CanRead(owner) then return end]==],
    new = [==[  if not Guard.CanRead(linkData) then return end]==] },
  { id = "CH05", file = "PlayerCodex/Integrations/ChatHover.lua", desc = "Show: a link Names cannot key is still looked up",
    old = [==[  if key == nil then return end
]==], new = [==[]==] },
  { id = "CH06", file = "PlayerCodex/Integrations/ChatHover.lua", desc = "Show: no note is no reason to stop (indexes nil)",
    old = [==[  if note == nil then return end
]==], new = [==[]==] },
  { id = "CH07", file = "PlayerCodex/Integrations/ChatHover.lua", desc = "Show: anchored to the cursor, not the chat frame",
    old = [==[  tip:SetOwner(owner, "ANCHOR_TOPLEFT")]==], new = [==[  tip:SetOwner(owner, "ANCHOR_CURSOR")]==] },
  { id = "CH08", file = "PlayerCodex/Integrations/ChatHover.lua", desc = "Show: owned by UIParent, not the chat frame",
    old = [==[  tip:SetOwner(owner, "ANCHOR_TOPLEFT")]==], new = [==[  tip:SetOwner(UIParent, "ANCHOR_TOPLEFT")]==] },
  { id = "CH09", file = "PlayerCodex/Integrations/ChatHover.lua", desc = "Show: never records its tooltip (leave hides nothing)",
    old = [==[  active = owner
]==], new = [==[]==] },
  { id = "CH10", file = "PlayerCodex/Integrations/ChatHover.lua", desc = "Show: no minimum width",
    old = [==[  tip:SetMinimumWidth(ChatHover.WIDTH)
]==], new = [==[]==] },
  { id = "CH11", file = "PlayerCodex/Integrations/ChatHover.lua", desc = "WIDTH is 250",
    old = [==[ChatHover.WIDTH = 268]==], new = [==[ChatHover.WIDTH = 250]==] },
  { id = "CH13", file = "PlayerCodex/Integrations/ChatHover.lua", desc = "Show: the name is not escaped",
    old = [==[Format.Escape(note.name)]==], new = [==[note.name]==] },
  { id = "CH14", file = "PlayerCodex/Integrations/ChatHover.lua", desc = "Show: the name in white, not the class colour (re-anchored TASK-020)",
    old = [==[  local cr, cg, cb = Format.ClassColor(note.class)]==], new = [==[  local cr, cg, cb = 1, 1, 1]==] },
  { id = "CH15", file = "PlayerCodex/Integrations/ChatHover.lua", desc = "Show: the status label in the fill hue (Two-Tone Status)",
    old = [==[  local r, g, b = Icons.TextColor(status)]==], new = [==[  local r, g, b = Icons.FillColor(status)]==] },
  { id = "CH16", file = "PlayerCodex/Integrations/ChatHover.lua", desc = "Show: the raw status token, not its label",
    old = [==[Marker.Word(status), 1, NoteTooltip.WordRoom(date, 0)]==], new = [==[status, 1, NoteTooltip.WordRoom(date, 0)]==] },
  { id = "CH17", file = "PlayerCodex/Integrations/ChatHover.lua", desc = "Show: the edited date in Source Ink",
    old = [==[date, r, g, b, muted.r, muted.g, muted.b)]==], new = [==[date, r, g, b, ink.r, ink.g, ink.b)]==] },
  { id = "CH18", file = "PlayerCodex/Integrations/ChatHover.lua", desc = "edited: a note without an edit time gets a 1970 date",
    old = [==[  if note.updated <= 0 then return "" end
]==], new = [==[]==] },
  { id = "CH19", file = "PlayerCodex/Integrations/ChatHover.lua", desc = "edited: updated = 0 is dated",
    old = [==[  if note.updated <= 0 then return "" end]==], new = [==[  if note.updated < 0 then return "" end]==] },
  { id = "CH20", file = "PlayerCodex/Integrations/ChatHover.lua", desc = "edited: dates the creation, not the last edit",
    old = [==[Format.RelativeDate(note.updated, time())]==], new = [==[Format.RelativeDate(note.created, time())]==] },
  { id = "CH21", file = "PlayerCodex/Integrations/ChatHover.lua", desc = "edited: measured against the edit time itself (always today)",
    old = [==[Format.RelativeDate(note.updated, time())]==], new = [==[Format.RelativeDate(note.updated, note.updated)]==] },
  { id = "CH22", file = "PlayerCodex/Integrations/ChatHover.lua", desc = "Show: an empty details line is added",
    old = [==[  if details ~= "" then tip:AddLine]==], new = [==[  if true then tip:AddLine]==] },
  { id = "CH23", file = "PlayerCodex/Integrations/ChatHover.lua", desc = "Show: the details line in white",
    old = [==[tip:AddLine(details, muted.r, muted.g, muted.b, true)]==], new = [==[tip:AddLine(details, 1, 1, 1, true)]==] },
  { id = "CH24", file = "PlayerCodex/Integrations/ChatHover.lua", desc = "Show: the details line does not wrap (a long guild widens the tooltip)",
    old = [==[tip:AddLine(details, muted.r, muted.g, muted.b, true)]==], new = [==[tip:AddLine(details, muted.r, muted.g, muted.b)]==] },
  { id = "CH25", file = "PlayerCodex/Integrations/ChatHover.lua", desc = "Show: no gap before the comment",
    old = [==[  NoteTooltip.AddGap(tip)
]==], new = [==[]==] },
  { id = "CH26", file = "PlayerCodex/Integrations/ChatHover.lua", desc = "MAX_LINES is 9",
    old = [==[ChatHover.MAX_LINES = 8]==], new = [==[ChatHover.MAX_LINES = 9]==] },
  { id = "CH27", file = "PlayerCodex/Integrations/ChatHover.lua", desc = "MAX_LINES is 7",
    old = [==[ChatHover.MAX_LINES = 8]==], new = [==[ChatHover.MAX_LINES = 7]==] },
  { id = "CH28", file = "PlayerCodex/Integrations/ChatHover.lua", desc = "LINE_CHARS is 41",
    old = [==[ChatHover.LINE_CHARS = 40]==], new = [==[ChatHover.LINE_CHARS = 41]==] },
  { id = "CH29", file = "PlayerCodex/Integrations/ChatHover.lua", desc = "LINE_CHARS is 39",
    old = [==[ChatHover.LINE_CHARS = 40]==], new = [==[ChatHover.LINE_CHARS = 39]==] },
  { id = "CH30", file = "PlayerCodex/Integrations/ChatHover.lua", desc = "Show: the name in the comment's place",
    old = [==[NoteTooltip.AddComment(tip, note.comment,]==], new = [==[NoteTooltip.AddComment(tip, note.name,]==] },
  { id = "CH31", file = "PlayerCodex/Integrations/ChatHover.lua", desc = "Show: no source line",
    old = [==[  tip:AddLine(("|T%s:%d|t %s"):format(Icons.LOGO, LOGO_SIZE, L["Player Codex"]), ink.r, ink.g, ink.b)
]==], new = [==[]==] },
  { id = "CH32", file = "PlayerCodex/Integrations/ChatHover.lua", desc = "the codex icon at 13",
    old = [==[local LOGO_SIZE = 12]==], new = [==[local LOGO_SIZE = 13]==] },
  { id = "CH33", file = "PlayerCodex/Integrations/ChatHover.lua", desc = "Show: the source line in Warm Muted",
    old = [==[L["Player Codex"]), ink.r, ink.g, ink.b)]==], new = [==[L["Player Codex"]), muted.r, muted.g, muted.b)]==] },
  { id = "CH34", file = "PlayerCodex/Integrations/ChatHover.lua", desc = "Show: the tooltip is filled but never shown",
    old = [==[  tip:Show()
]==], new = [==[]==] },
  { id = "CH35", file = "PlayerCodex/Integrations/ChatHover.lua", desc = "Hide: hides a tooltip another owner took over",
    old = [==[  if active and GameTooltip:IsOwned(active) then GameTooltip:Hide() end]==],
    new = [==[  if active then GameTooltip:Hide() end]==] },
  { id = "CH36", file = "PlayerCodex/Integrations/ChatHover.lua", desc = "Hide: asks GameTooltip even when nothing of ours is up",
    old = [==[  if active and GameTooltip:IsOwned(active) then GameTooltip:Hide() end]==],
    new = [==[  if GameTooltip:IsOwned(active) then GameTooltip:Hide() end]==] },
  { id = "CH37", file = "PlayerCodex/Integrations/ChatHover.lua", desc = "Hide: never forgets its tooltip",
    old = [==[  active = nil
]==], new = [==[]==] },
  { id = "CH38", file = "PlayerCodex/Integrations/ChatHover.lua", desc = "enter (EventRegistry): the registry owner taken for the chat frame",
    old = [==[  ChatHover.Show(chatFrame, link)]==], new = [==[  ChatHover.Show(owner, link)]==] },
  { id = "CH39", file = "PlayerCodex/Integrations/ChatHover.lua", desc = "enter (EventRegistry): hands nothing back",
    old = [==[  return owner, chatFrame, link, ...
]==], new = [==[]==] },
  { id = "CH40", file = "PlayerCodex/Integrations/ChatHover.lua", desc = "enter (script): hands nothing back",
    old = [==[  return frame, link, ...
]==], new = [==[]==] },
  { id = "CH41", file = "PlayerCodex/Integrations/ChatHover.lua", desc = "leave: hands nothing back",
    old = [==[  return ...
]==], new = [==[]==] },
  { id = "CH42", file = "PlayerCodex/Integrations/ChatHover.lua", desc = "enter (EventRegistry): a failure hands nothing back",
    old = [==[  return owner, chatFrame, link, ...
end, Guard.PassThrough)]==], new = [==[  return owner, chatFrame, link, ...
end)]==] },
  { id = "CH43", file = "PlayerCodex/Integrations/ChatHover.lua", desc = "enter (script): a failure hands nothing back",
    old = [==[  return frame, link, ...
end, Guard.PassThrough)]==], new = [==[  return frame, link, ...
end)]==] },
  { id = "CH44", file = "PlayerCodex/Integrations/ChatHover.lua", desc = "leave: a failure hands nothing back",
    old = [==[  return ...
end, Guard.PassThrough)]==], new = [==[  return ...
end)]==] },
  { id = "CH45", file = "PlayerCodex/Integrations/ChatHover.lua", desc = "enter (script): frame and link swapped",
    old = [==[  ChatHover.Show(frame, link)]==], new = [==[  ChatHover.Show(link, frame)]==] },
  { id = "CH46", file = "PlayerCodex/Integrations/ChatHover.lua", desc = "RegisterSource: accepts a non-function",
    old = [==[  if type(src) ~= "function" or sources[src] then return false end]==],
    new = [==[  if sources[src] then return false end]==] },
  { id = "CH47", file = "PlayerCodex/Integrations/ChatHover.lua", desc = "RegisterSource: accepts a source twice",
    old = [==[  if type(src) ~= "function" or sources[src] then return false end]==],
    new = [==[  if type(src) ~= "function" then return false end]==] },
  { id = "CH48", file = "PlayerCodex/Integrations/ChatHover.lua", desc = "RegisterSource: never marks a source registered",
    old = [==[  sources[src] = true
]==], new = [==[]==] },
  { id = "CH49", file = "PlayerCodex/Integrations/ChatHover.lua", desc = "RegisterSource: runs the source unguarded",
    old = [==[  Guard.Safe(src)(enterScript, leave)]==], new = [==[  src(enterScript, leave)]==] },
  { id = "CH50", file = "PlayerCodex/Integrations/ChatHover.lua", desc = "RegisterSource: hands the EventRegistry-shaped enter to a script source",
    old = [==[  Guard.Safe(src)(enterScript, leave)]==], new = [==[  Guard.Safe(src)(enterEvent, leave)]==] },
  { id = "CH51", file = "PlayerCodex/Integrations/ChatHover.lua", desc = "registers the enter handler for clicks",
    old = [==[  EventRegistry:RegisterCallback("ChatFrame.OnHyperlinkEnter", enterEvent, ChatHover)]==],
    new = [==[  EventRegistry:RegisterCallback("ChatFrame.OnHyperlinkClick", enterEvent, ChatHover)]==] },
  { id = "CH52", file = "PlayerCodex/Integrations/ChatHover.lua", desc = "no leave callback",
    old = [==[  EventRegistry:RegisterCallback("ChatFrame.OnHyperlinkLeave", leave, ChatHover)
]==], new = [==[]==] },
  { id = "CH53", file = "PlayerCodex/Integrations/ChatHover.lua", desc = "the enter callback without an owner (a generated number)",
    old = [==[enterEvent, ChatHover)]==], new = [==[enterEvent)]==] },
  { id = "CH54", file = "PlayerCodex/Integrations/ChatHover.lua", desc = "the enter callback is not a Guard wrapper",
    old = [==[  EventRegistry:RegisterCallback("ChatFrame.OnHyperlinkEnter", enterEvent, ChatHover)]==],
    new = [==[  EventRegistry:RegisterCallback("ChatFrame.OnHyperlinkEnter", function(...) return enterEvent(...) end, ChatHover)]==] },
  { id = "CH55", file = "PlayerCodex/Integrations/ChatHover.lua", desc = "registers at file load, not through Init at PLAYER_LOGIN",
    old = [==[Init.Register("ChatHover", function()]==], new = [==[(function(f) f() end)(function()]==] },
  { id = "CH56", file = "PlayerCodex/Integrations/ChatHover.lua", desc = "RegisterSource: marks a source only after running it (a re-entrant register runs it again)",
    old = [==[  sources[src] = true
  Guard.Safe(src)(enterScript, leave)
]==], new = [==[  Guard.Safe(src)(enterScript, leave)
  sources[src] = true
]==] },
  { id = "CH64", file = "PlayerCodex/UI/NoteTooltip.lua", desc = "Comment: escaped before the cut (a || pair can be cut in two)",
    old = [==[  local cut = Format.Truncate(text, maxLines, lineChars)
  if cut == "" then return nil end
  return Format.Escape(cut)]==], new = [==[  local cut = Format.Truncate(Format.Escape(text), maxLines, lineChars)
  if cut == "" then return nil end
  return cut]==] },
  { id = "CH65", file = "PlayerCodex/UI/NoteTooltip.lua", desc = "Comment: not escaped",
    old = [==[  return Format.Escape(cut)]==], new = [==[  return cut]==] },
  { id = "CH66", file = "PlayerCodex/UI/NoteTooltip.lua", desc = "Comment: a blank comment is an empty line",
    old = [==[  if cut == "" then return nil end
]==], new = [==[]==] },
  { id = "CH67", file = "PlayerCodex/UI/NoteTooltip.lua", desc = "AddComment: the comment in gold",
    old = [==[  if comment then tip:AddLine(comment, 1, 1, 1, true) end]==], new = [==[  if comment then tip:AddLine(comment, 1, 0.82, 0, true) end]==] },
  { id = "CH68", file = "PlayerCodex/UI/NoteTooltip.lua", desc = "AddComment: the comment does not wrap",
    old = [==[  if comment then tip:AddLine(comment, 1, 1, 1, true) end]==], new = [==[  if comment then tip:AddLine(comment, 1, 1, 1) end]==] },
  { id = "CH69", file = "PlayerCodex/UI/NoteTooltip.lua", desc = "AddComment: a line even for no comment",
    old = [==[  if comment then tip:AddLine(comment, 1, 1, 1, true) end]==], new = [==[  tip:AddLine(comment, 1, 1, 1, true)]==] },
  { id = "CH70", file = "PlayerCodex/UI/NoteTooltip.lua", desc = "AddGap: an empty line, not a blank one",
    old = [==[  tip:AddLine(" ")]==], new = [==[  tip:AddLine("")]==] },
  { id = "CH80", file = "spec/helpers/ui.lua", desc = "GameTooltip fake: SetOwner keeps the old lines",
    old = [==[    self.lines, self.link, self.unit, self.minWidth = {}, nil, nil, 0]==],
    new = [==[    self.link, self.unit, self.minWidth = nil, nil, 0]==] },
  { id = "CH81", file = "spec/helpers/ui.lua", desc = "GameTooltip fake: SetOwner keeps the minimum width",
    old = [==[    self.lines, self.link, self.unit, self.minWidth = {}, nil, nil, 0]==],
    new = [==[    self.lines, self.link, self.unit = {}, nil, nil]==] },
  { id = "CH82", file = "spec/helpers/ui.lua", desc = "GameTooltip fake: SetOwner drops the offsets",
    old = [==[self.offset = owner, anchor, { x or 0, y or 0 }]==], new = [==[self.offset = owner, anchor, { 0, 0 }]==] },
  { id = "CH83", file = "spec/helpers/ui.lua", desc = "GameTooltip fake: AddLine drops wrap",
    old = [==[{ t, r, g_, b, wrap = wrap, leftOffset = leftOffset }]==], new = [==[{ t, r, g_, b, leftOffset = leftOffset }]==] },
  { id = "CH84", file = "spec/helpers/ui.lua", desc = "GameTooltip fake: AddDoubleLine keeps the left colour for the right text",
    old = [==[rr = rr, rg = rg, rb = rb]==], new = [==[rr = lr, rg = lg, rb = lb]==] },
  { id = "CH85", file = "spec/helpers/ui.lua", desc = "GameTooltip fake: SetMinimumWidth ignores force",
    old = [==[self.minWidthForced = w, force == true end]==], new = [==[self.minWidthForced = w, false end]==] },
  { id = "CH86", file = "spec/helpers/apis.lua", desc = "hyperlinkEnter: the chat frame is not passed",
    old = [==[eventRegistry:TriggerEvent("ChatFrame.OnHyperlinkEnter", chatFrame, link,]==],
    new = [==[eventRegistry:TriggerEvent("ChatFrame.OnHyperlinkEnter", link,]==] },
  { id = "CH87", file = "spec/helpers/apis.lua", desc = "hyperlinkLeave: the chat frame is not passed",
    old = [==[eventRegistry:TriggerEvent("ChatFrame.OnHyperlinkLeave", chatFrame)]==],
    new = [==[eventRegistry:TriggerEvent("ChatFrame.OnHyperlinkLeave")]==] },
  { id = "CH89", file = "PlayerCodex/Integrations/ChatHover.lua", desc = "Hide: forgets its tooltip only when it hid it (a later tooltip of the same frame is hidden)",
    old = [==[  if active and GameTooltip:IsOwned(active) then GameTooltip:Hide() end
  active = nil]==], new = [==[  if active and GameTooltip:IsOwned(active) then GameTooltip:Hide(); active = nil end]==] },
  { id = "CH90", file = "PlayerCodex/Integrations/ChatHover.lua", desc = "Show: an offset on the anchor",
    old = [==[  tip:SetOwner(owner, "ANCHOR_TOPLEFT")]==], new = [==[  tip:SetOwner(owner, "ANCHOR_TOPLEFT", 0, 4)]==] },
  { id = "CH91", file = "PlayerCodex/Integrations/ChatHover.lua", desc = "Show: the minimum width forced",
    old = [==[  tip:SetMinimumWidth(ChatHover.WIDTH)]==], new = [==[  tip:SetMinimumWidth(ChatHover.WIDTH, true)]==] },
  -- Its test-quality review (iteration 1): CH92-CH94 read a game argument in a handler
  -- before Show's lock check (a read no spy can see: type, == nil, a truth test), killed by
  -- the ChatHover lock-first rows of spec/static_spec.lua; CH95 records the hover's owner
  -- before there is a note; CH96-CH97 read Show's arguments before the lock check.
  { id = "CH92", file = "PlayerCodex/Integrations/ChatHover.lua", desc = "enterEvent: compares the chat frame to nil before Show (a read ahead of the lock check)",
    old = [==[local enterEvent = Guard.Safe(function(owner, chatFrame, link, ...)
  ChatHover.Show(chatFrame, link)]==], new = [==[local enterEvent = Guard.Safe(function(owner, chatFrame, link, ...)
  if chatFrame == nil then return owner, chatFrame, link, ... end
  ChatHover.Show(chatFrame, link)]==] },
  { id = "CH93", file = "PlayerCodex/Integrations/ChatHover.lua", desc = "enterScript: types the link before Show (a read ahead of the lock check)",
    old = [==[local enterScript = Guard.Safe(function(frame, link, ...)
  ChatHover.Show(frame, link)]==], new = [==[local enterScript = Guard.Safe(function(frame, link, ...)
  if type(link) ~= "string" then return frame, link, ... end
  ChatHover.Show(frame, link)]==] },
  { id = "CH94", file = "PlayerCodex/Integrations/ChatHover.lua", desc = "leave: tests the first argument for truth before Hide (a read ahead of the lock check)",
    old = [==[local leave = Guard.Safe(function(...)
  ChatHover.Hide()]==], new = [==[local leave = Guard.Safe(function(...)
  local first = ...
  if first then end
  ChatHover.Hide()]==] },
  { id = "CH95", file = "PlayerCodex/Integrations/ChatHover.lua", desc = "Show: records the hover's owner before it knows there is a note to show",
    old = [==[  local key = Names.FromLink(linkData)]==], new = [==[  active = owner
  local key = Names.FromLink(linkData)]==] },
  { id = "CH96", file = "PlayerCodex/Integrations/ChatHover.lua", desc = "Show: compares linkData to nil before the lock check",
    old = [==[  if Guard.IsChatLocked() then return end
  if not Guard.CanRead(linkData)]==], new = [==[  if linkData == nil then return end
  if Guard.IsChatLocked() then return end
  if not Guard.CanRead(linkData)]==] },
  { id = "CH97", file = "PlayerCodex/Integrations/ChatHover.lua", desc = "Show: tests owner for truth before the lock check",
    old = [==[  if Guard.IsChatLocked() then return end
  if not Guard.CanRead(linkData)]==], new = [==[  if not owner then return end
  if Guard.IsChatLocked() then return end
  if not Guard.CanRead(linkData)]==] },
  -- TASK-022: tools/check-release.sh (RC), tools/curseforge-upload.sh (RU), the release
  -- workflow (RW), tools/export-public.sh (RE) and the helpers its specs rely on (RH).
  { id = "RC01", file = "tools/check-release.sh", desc = "two arguments accepted",
    old = [==[if [ $# -gt 1 ]; then]==],
    new = [==[if [ $# -gt 2 ]; then]==] },
  { id = "RC02", file = "tools/check-release.sh", desc = "a missing TOC is not reported",
    old = [==[[ -f "$TOC" ] || fail "no TOC at $TOC"]==],
    new = [==[:]==] },
  { id = "RC03", file = "tools/check-release.sh", desc = "the last ## Version: line wins",
    old = [==["$TOC" | head -n 1; }]==],
    new = [==["$TOC" | tail -n 1; }]==] },
  { id = "RC04", file = "tools/check-release.sh", desc = "trailing spaces kept in the TOC fields",
    old = [==[s/^## $1:[[:space:]]*\(.*[^[:space:]]\)[[:space:]]*\$/\1/p]==],
    new = [==[s/^## $1:[[:space:]]*\(.*\)\$/\1/p]==] },
  { id = "RC05", file = "tools/check-release.sh", desc = "a missing ## Version: line is not reported",
    old = [==[[ -n "$version" ] || fail "no ## Version: line in $TOC"]==],
    new = [==[:]==] },
  { id = "RC06", file = "tools/check-release.sh", desc = "a missing ## Interface: line is not reported",
    old = [==[[ -n "$interface" ] || fail "no ## Interface: line in $TOC"]==],
    new = [==[:]==] },
  { id = "RC07", file = "tools/check-release.sh", desc = "the interface list is not checked",
    old = [==[if ! printf '%s\n' "$interface" | grep -Eq '^[0-9]+([[:space:]]*,[[:space:]]*[0-9]+)*$'; then]==],
    new = [==[if false; then]==] },
  { id = "RC08", file = "tools/check-release.sh", desc = "the interface check is not anchored at the end",
    old = [==[[0-9]+)*$'; then]==],
    new = [==[[0-9]+)*'; then]==] },
  { id = "RC09", file = "tools/check-release.sh", desc = "the interface check is not anchored at the start",
    old = [==[grep -Eq '^[0-9]+(]==],
    new = [==[grep -Eq '[0-9]+(]==] },
  { id = "RC10", file = "tools/check-release.sh", desc = "a tag without v is accepted",
    old = [==[    v?*) ;;]==],
    new = [==[    ?*) ;;]==] },
  { id = "RC11", file = "tools/check-release.sh", desc = "the tag v alone passes the form check",
    old = [==[    v?*) ;;]==],
    new = [==[    v*) ;;]==] },
  { id = "RC12", file = "tools/check-release.sh", desc = "the tag is not compared with the TOC version",
    old = [==[[ "${1#v}" = "$version" ] || fail]==],
    new = [==[true || fail]==] },
  { id = "RC13", file = "tools/check-release.sh", desc = "a tag that prefixes the TOC version matches",
    old = [==[[ "${1#v}" = "$version" ]]==],
    new = [==[[[ "$version" == ${1#v}* ]]]==] },
  { id = "RC14", file = "tools/check-release.sh", desc = "a missing CHANGELOG is not reported",
    old = [==[[ -f "$CHANGELOG" ] || fail "no changelog at $CHANGELOG"]==],
    new = [==[:]==] },
  { id = "RC15", file = "tools/check-release.sh", desc = "a heading that starts with the version is its section (0.1.10 for 0.1.1)",
    old = [==[$0 == h || index($0, h " ") == 1 || index($0, h ",") == 1 { on = 1 }]==],
    new = [==[index($0, h) == 1 { on = 1 }]==] },
  { id = "RC16", file = "tools/check-release.sh", desc = "a bare ## <version> heading is not found",
    old = [==[$0 == h || index($0, h " ") == 1 || index($0, h ",") == 1 { on = 1 }]==],
    new = [==[index($0, h " ") == 1 || index($0, h ",") == 1 { on = 1 }]==] },
  { id = "RC17", file = "tools/check-release.sh", desc = "the section runs past the next ## heading",
    old = [==[  on && /^## / { exit }
]==],
    new = [==[]==] },
  { id = "RC18", file = "tools/check-release.sh", desc = "the section stops at a ### subsection",
    old = [==[  on && /^## / { exit }]==],
    new = [==[  on && /^##/ { exit }]==] },
  { id = "RC19", file = "tools/check-release.sh", desc = "leading blank lines kept",
    old = [==[{ if (text) blank++; next }]==],
    new = [==[{ blank++; next }]==] },
  { id = "RC20", file = "tools/check-release.sh", desc = "blank lines inside the section dropped",
    old = [==[  on { while (blank > 0) { print ""; blank-- } print; text = 1; next }]==],
    new = [==[  on { print; text = 1; next }]==] },
  { id = "RC21", file = "tools/check-release.sh", desc = "a line of spaces counts as text",
    old = [==[  on && /^[ \t]*$/ {]==],
    new = [==[  on && /^$/ {]==] },
  { id = "RC22", file = "tools/check-release.sh", desc = "an empty section is accepted",
    old = [==[[ -n "$section" ] || fail]==],
    new = [==[true || fail]==] },
  { id = "RC23", file = "tools/check-release.sh", desc = "the section goes to stderr",
    old = [==[printf '%s\n' "$section"]==],
    new = [==[printf '%s\n' "$section" >&2]==] },
  { id = "RC24", file = "tools/check-release.sh", desc = "messages go to stdout",
    old = [==[  echo "check-release: $*" >&2]==],
    new = [==[  echo "check-release: $*"]==] },
  { id = "RC25", file = "tools/check-release.sh", desc = "the default addon dir is the repo root",
    old = [==[ADDON="${PC_ADDON_DIR:-$ROOT/PlayerCodex}"]==],
    new = [==[ADDON="${PC_ADDON_DIR:-$ROOT}"]==] },
  { id = "RC26", file = "tools/check-release.sh", desc = "PC_CHANGELOG is ignored",
    old = [==[CHANGELOG="${PC_CHANGELOG:-$ROOT/CHANGELOG.md}"]==],
    new = [==[CHANGELOG="$ROOT/CHANGELOG.md"]==] },

  { id = "RU01", file = "tools/curseforge-upload.sh", desc = "--help prints the key",
    old = [==[usage() {
  cat <<'EOF']==],
    new = [==[usage() {
  echo "key: ${CF_API_KEY:-}"
  cat <<'EOF']==] },
  { id = "RU02", file = "tools/curseforge-upload.sh", desc = "--help goes to stderr with exit 2",
    old = [==[  -h|--help) usage; exit 0 ;;]==],
    new = [==[  -h|--help) usage >&2; exit 2 ;;]==] },
  { id = "RU03", file = "tools/curseforge-upload.sh", desc = "--help does not give the default project",
    old = [==[  CF_PROJECT_ID    CurseForge project id (default 1837735, Player Codex)]==],
    new = [==[  CF_PROJECT_ID    CurseForge project id]==] },
  { id = "RU04", file = "tools/curseforge-upload.sh", desc = "extra arguments accepted",
    old = [==[if [ $# -ne 1 ]; then]==],
    new = [==[if [ $# -lt 1 ]; then]==] },
  { id = "RU05", file = "tools/curseforge-upload.sh", desc = "an unknown option is taken for a zip",
    old = [==[  -*) usage >&2; exit 2 ;;
]==],
    new = [==[]==] },
  { id = "RU06", file = "tools/curseforge-upload.sh", desc = "the key goes on curl's command line",
    old = [==[cf() { printf 'X-Api-Token: %s\n' "$CF_API_KEY" | curl -H @- "$@"; }]==],
    new = [==[cf() { curl -H "X-Api-Token: $CF_API_KEY" "$@"; }]==] },
  { id = "RU07", file = "tools/curseforge-upload.sh", desc = "the wrong header name",
    old = [==['X-Api-Token: %s\n']==],
    new = [==['X-Api-Key: %s\n']==] },
  { id = "RU08", file = "tools/curseforge-upload.sh", desc = "the default project is another one",
    old = [==[project="${CF_PROJECT_ID:-1837735}"]==],
    new = [==[project="${CF_PROJECT_ID:-1833339}"]==] },
  { id = "RU09", file = "tools/curseforge-upload.sh", desc = "an empty CF_PROJECT_ID is not defaulted",
    old = [==[${CF_PROJECT_ID:-1837735}]==],
    new = [==[${CF_PROJECT_ID-1837735}]==] },
  { id = "RU10", file = "tools/curseforge-upload.sh", desc = "the project id is not checked",
    old = [==[    ''|*[!0-9]*) fail]==],
    new = [==[    '') fail]==] },
  { id = "RU11", file = "tools/curseforge-upload.sh", desc = "the default release type is release",
    old = [==[release_type="${CF_RELEASE_TYPE:-beta}"]==],
    new = [==[release_type="${CF_RELEASE_TYPE:-release}"]==] },
  { id = "RU12", file = "tools/curseforge-upload.sh", desc = "an empty CF_RELEASE_TYPE is not defaulted",
    old = [==[${CF_RELEASE_TYPE:-beta}]==],
    new = [==[${CF_RELEASE_TYPE-beta}]==] },
  { id = "RU13", file = "tools/curseforge-upload.sh", desc = "the release type is not checked",
    old = [==[    alpha|beta|release) ;;]==],
    new = [==[    *) ;;]==] },
  { id = "RU14", file = "tools/curseforge-upload.sh", desc = "a missing CF_GAME_VERSION is found only after a request",
    old = [==[  [ -n "${CF_GAME_VERSION:-}" ] || fail "CF_GAME_VERSION is not set (see --list-versions)"]==],
    new = [==[  :]==] },
  { id = "RU15", file = "tools/curseforge-upload.sh", desc = "a missing key is not reported",
    old = [==[[ -n "${CF_API_KEY:-}" ] || fail "CF_API_KEY is not set"]==],
    new = [==[:]==] },
  { id = "RU16", file = "tools/curseforge-upload.sh", desc = "a missing zip is found only by curl",
    old = [==[  [ -f "$zip" ] || fail "$zip not found"]==],
    new = [==[  :]==] },
  { id = "RU17", file = "tools/curseforge-upload.sh", desc = "an HTTP error on the version list is not an error (no -f)",
    old = [==[cf -fsS "$API/game/versions"]==],
    new = [==[cf -sS "$API/game/versions"]==] },
  { id = "RU18", file = "tools/curseforge-upload.sh", desc = "a failed version request is not reported",
    old = [==[versions="$(cf -fsS "$API/game/versions")" ||]==],
    new = [==[versions="$(cf -fsS "$API/game/versions" || true)" ||]==] },
  { id = "RU19", file = "tools/curseforge-upload.sh", desc = "the version list is not checked to be a list",
    old = [==[printf '%s' "$versions" | jq -e 'type == "array"' >/dev/null 2>&1 ||
  fail "CurseForge's game versions are not a JSON list"
]==],
    new = [==[]==] },
  { id = "RU20", file = "tools/curseforge-upload.sh", desc = "the version list is not sorted",
    old = [==[ | sort -t $'\t' -k2 -V]==],
    new = [==[]==] },
  { id = "RU21", file = "tools/curseforge-upload.sh", desc = "the version list is sorted as text",
    old = [==[sort -t $'\t' -k2 -V]==],
    new = [==[sort -t $'\t' -k2]==] },
  { id = "RU22", file = "tools/curseforge-upload.sh", desc = "the version list prints names only",
    old = [==[jq -r '.[] | "\(.id)\t\(.name)"' | sort]==],
    new = [==[jq -r '.[] | "\(.name)"' | sort]==] },
  { id = "RU23", file = "tools/curseforge-upload.sh", desc = "a name matches by prefix",
    old = [==[select(.name == $w or (.id | tostring) == $w)]==],
    new = [==[select((.name | startswith($w)) or (.id | tostring) == $w)]==] },
  { id = "RU24", file = "tools/curseforge-upload.sh", desc = "ids are not accepted",
    old = [==[select(.name == $w or (.id | tostring) == $w)]==],
    new = [==[select(.name == $w)]==] },
  { id = "RU25", file = "tools/curseforge-upload.sh", desc = "a name listed twice is not refused",
    old = [==[    *" "*) fail "\"$w\" names several CurseForge game versions ($found): use the id" ;;
]==],
    new = [==[]==] },
  { id = "RU26", file = "tools/curseforge-upload.sh", desc = "an unknown game version is skipped",
    old = [==[      exit 1 ;;]==],
    new = [==[      continue ;;]==] },
  { id = "RU27", file = "tools/curseforge-upload.sh", desc = "close matches by major version without the dot (11.x and 12.x for 1.60.2)",
    old = [==[--arg p "${w%%.*}."]==],
    new = [==[--arg p "${w%%.*}"]==] },
  { id = "RU28", file = "tools/curseforge-upload.sh", desc = "spaces around names are kept",
    old = [==[list="$(printf '%s' "$CF_GAME_VERSION" | tr -d '[:space:]')"]==],
    new = [==[list="$CF_GAME_VERSION"]==] },
  { id = "RU29", file = "tools/curseforge-upload.sh", desc = "empty entries are looked up",
    old = [==[  [ -n "$w" ] || continue
]==],
    new = [==[]==] },
  { id = "RU30", file = "tools/curseforge-upload.sh", desc = "no game version at all is accepted",
    old = [==[[ -n "$ids" ] || fail "CF_GAME_VERSION names no game version"]==],
    new = [==[:]==] },
  { id = "RU31", file = "tools/curseforge-upload.sh", desc = "only the last game version is sent",
    old = [==[ids="${ids:+$ids,}$found"]==],
    new = [==[ids="$found"]==] },
  { id = "RU32", file = "tools/curseforge-upload.sh", desc = "the release type is always beta",
    old = [==[releaseType: $r}]==],
    new = [==[releaseType: "beta"}]==] },
  { id = "RU33", file = "tools/curseforge-upload.sh", desc = "the changelog is plain text",
    old = [==[changelogType: "markdown"]==],
    new = [==[changelogType: "text"]==] },
  { id = "RU34", file = "tools/curseforge-upload.sh", desc = "the display name keeps .zip",
    old = [==[display="$(basename "$zip" .zip)"]==],
    new = [==[display="$(basename "$zip")"]==] },
  { id = "RU35", file = "tools/curseforge-upload.sh", desc = "an empty CF_CHANGELOG is not defaulted",
    old = [==[changelog="${CF_CHANGELOG:-Release $display}"]==],
    new = [==[changelog="${CF_CHANGELOG-Release $display}"]==] },
  { id = "RU36", file = "tools/curseforge-upload.sh", desc = "the metadata is sent with -F (cut at ';')",
    old = [==[--form-string "metadata=$metadata"]==],
    new = [==[-F "metadata=$metadata"]==] },
  { id = "RU37", file = "tools/curseforge-upload.sh", desc = "the file field has another name",
    old = [==[-F "file=@$zip"]==],
    new = [==[-F "upload=@$zip"]==] },
  { id = "RU38", file = "tools/curseforge-upload.sh", desc = "the project id is ignored in the URL",
    old = [==["$API/projects/$project/upload-file"]==],
    new = [==["$API/projects/1837735/upload-file"]==] },
  { id = "RU39", file = "tools/curseforge-upload.sh", desc = "an HTTP error is a success",
    old = [==[  2??) ;;]==],
    new = [==[  [2-5]??) ;;]==] },
  { id = "RU40", file = "tools/curseforge-upload.sh", desc = "a failed upload request is not named",
    old = [==["$API/projects/$project/upload-file")" || fail "the upload request failed (no answer from CurseForge)"]==],
    new = [==["$API/projects/$project/upload-file")" || true]==] },
  { id = "RU41", file = "tools/curseforge-upload.sh", desc = "CurseForge's answer is not shown",
    old = [==[cat "$response"
]==],
    new = [==[]==] },
  { id = "RU42", file = "tools/curseforge-upload.sh", desc = "the temp file stays",
    old = [==[trap 'rm -f "$response"' EXIT
]==],
    new = [==[]==] },
  { id = "RU43", file = "tools/curseforge-upload.sh", desc = "another API host",
    old = [==[API="https://wow.curseforge.com/api"]==],
    new = [==[API="https://api.curseforge.com/api"]==] },
  { id = "RU44", file = "tools/curseforge-upload.sh", desc = "the file id is not reported",
    old = [==[echo "upload: done${file_id:+, CurseForge file id $file_id}"]==],
    new = [==[echo "upload: done"]==] },

  { id = "RW01", file = ".github/workflows/release.yml", desc = "runs on every tag",
    old = [==[tags: ["v*"]]==],
    new = [==[tags: ["*"]]==] },
  { id = "RW02", file = ".github/workflows/release.yml", desc = "list_versions defaults to false",
    old = [==[        default: true]==],
    new = [==[        default: false]==] },
  { id = "RW03", file = ".github/workflows/release.yml", desc = "build_only defaults to true",
    old = [==[        default: false]==],
    new = [==[        default: true]==] },
  { id = "RW04", file = ".github/workflows/release.yml", desc = "may write to the repository",
    old = [==[  contents: read]==],
    new = [==[  contents: write]==] },
  { id = "RW05", file = ".github/workflows/release.yml", desc = "checkout keeps the token",
    old = [==[          persist-credentials: false]==],
    new = [==[          persist-credentials: true]==] },
  { id = "RW06", file = ".github/workflows/release.yml", desc = "checkout by a moving tag",
    old = [==[actions/checkout@3d3c42e5aac5ba805825da76410c181273ba90b1 # v7.0.1]==],
    new = [==[actions/checkout@v7]==] },
  { id = "RW07", file = ".github/workflows/release.yml", desc = "no pipefail (bash -e only)",
    old = [==[    defaults:
      run:
        shell: bash
]==],
    new = [==[]==] },
  { id = "RW08", file = ".github/workflows/release.yml", desc = "lists versions on any manual run",
    old = [==[if: github.event_name == 'workflow_dispatch' && inputs.list_versions]==],
    new = [==[if: github.event_name == 'workflow_dispatch']==] },
  { id = "RW09", file = ".github/workflows/release.yml", desc = "lists versions on a manual run without list_versions",
    old = [==[if: github.event_name == 'workflow_dispatch' && inputs.list_versions]==],
    new = [==[if: github.event_name == 'workflow_dispatch' || inputs.list_versions]==] },
  { id = "RW10", file = ".github/workflows/release.yml", desc = "the check is skipped on a tag",
    old = [==[name: Check the tag, the TOC and the changelog
        if: github.event_name == 'push' || inputs.build_only]==],
    new = [==[name: Check the tag, the TOC and the changelog
        if: inputs.build_only]==] },
  { id = "RW11", file = ".github/workflows/release.yml", desc = "the check ignores the tag",
    old = [==[tools/check-release.sh "$GITHUB_REF_NAME"
          else]==],
    new = [==[tools/check-release.sh
          else]==] },
  { id = "RW12", file = ".github/workflows/release.yml", desc = "the check passes the tag on a manual run",
    old = [==[if [ "$GITHUB_EVENT_NAME" = push ]; then]==],
    new = [==[if [ "$GITHUB_EVENT_NAME" != push ]; then]==] },
  { id = "RW13", file = ".github/workflows/release.yml", desc = "busted is not installed",
    old = [==[

          sudo luarocks --lua-version=5.1 install busted 2.3.0-1]==],
    new = [==[]==] },
  { id = "RW14", file = ".github/workflows/release.yml", desc = "LuaJIT is not installed",
    old = [==[install -y -qq luajit lua5.1]==],
    new = [==[install -y -qq lua5.1]==] },
  { id = "RW15", file = ".github/workflows/release.yml", desc = "the build is skipped on a tag",
    old = [==[name: Build and test
        if: github.event_name == 'push' || inputs.build_only]==],
    new = [==[name: Build and test
        if: inputs.build_only]==] },
  { id = "RW16", file = ".github/workflows/release.yml", desc = "uploads on a build_only run",
    old = [==[        if: github.event_name == 'push'
        env:]==],
    new = [==[        if: github.event_name == 'push' || inputs.build_only
        env:]==] },
  { id = "RW17", file = ".github/workflows/release.yml", desc = "the key reaches every step (job env)",
    old = [==[    runs-on: ubuntu-latest
]==],
    new = [==[    runs-on: ubuntu-latest
    env:
      CF_API_KEY: ${{ secrets.CF_API_KEY }}
]==] },
  { id = "RW18", file = ".github/workflows/release.yml", desc = "the upload step has no key",
    old = [==[          CF_API_KEY: ${{ secrets.CF_API_KEY }}
          CF_PROJECT_ID]==],
    new = [==[          CF_PROJECT_ID]==] },
  { id = "RW19", file = ".github/workflows/release.yml", desc = "the game versions are not passed",
    old = [==[          CF_GAME_VERSION: ${{ vars.CF_GAME_VERSION }}
]==],
    new = [==[]==] },
  { id = "RW20", file = ".github/workflows/release.yml", desc = "the project variable is not passed",
    old = [==[          CF_PROJECT_ID: ${{ vars.CF_PROJECT_ID }}
]==],
    new = [==[]==] },
  { id = "RW21", file = ".github/workflows/release.yml", desc = "the release type variable is not passed",
    old = [==[          CF_RELEASE_TYPE: ${{ vars.CF_RELEASE_TYPE }}
]==],
    new = [==[]==] },
  { id = "RW22", file = ".github/workflows/release.yml", desc = "the changelog is not passed",
    old = [==[          export CF_CHANGELOG
]==],
    new = [==[]==] },
  { id = "RW23", file = ".github/workflows/release.yml", desc = "uploads a zip named after the whole tag",
    old = [==["dist/PlayerCodex-${GITHUB_REF_NAME#v}.zip"]==],
    new = [==["dist/PlayerCodex-${GITHUB_REF_NAME}.zip"]==] },
  { id = "RW24", file = ".github/workflows/release.yml", desc = "the list step has no key",
    old = [==[        env:
          CF_API_KEY: ${{ secrets.CF_API_KEY }}
        run: tools/curseforge-upload.sh --list-versions]==],
    new = [==[        run: tools/curseforge-upload.sh --list-versions]==] },
  { id = "RW25", file = ".github/workflows/release.yml", desc = "the upload step puts the tag into the script text",
    old = [==[CF_CHANGELOG="$(tools/check-release.sh "$GITHUB_REF_NAME")"]==],
    new = [==[CF_CHANGELOG="$(tools/check-release.sh "${{ github.ref_name }}")"]==] },
  { id = "RW26", file = ".github/workflows/release.yml", desc = "the package index is not updated",
    old = [==[          sudo apt-get update -qq
]==],
    new = [==[]==] },


  { id = "RH01", file = "spec/helpers/shell.lua", desc = "shell.write checks os.execute's result again (0 on Homebrew's LuaJIT, true on Ubuntu's)",
    old = [==[    if dir then assert(M.run("mkdir -p " .. q(dir)) == 0, "mkdir failed: " .. dir) end]==],
    new = [==[    if dir then assert(os.execute("mkdir -p " .. q(dir)) == 0, "mkdir failed: " .. dir) end]==] },
  { id = "RH02", file = "spec/helpers/curseforge.lua", desc = "stub curl: -F keeps the text after ';'",
    old = [==[value="${2#*=}"; value="${value%%;*}"]==],
    new = [==[value="${2#*=}"]==] },
  { id = "RH03", file = "spec/helpers/curseforge.lua", desc = "stub curl: -H @- does not read stdin",
    old = [==[if [ "$2" = "@-" ]; then cat >> "$d/headers"; else]==],
    new = [==[if false; then cat >> "$d/headers"; else]==] },
  { id = "RH04", file = "spec/helpers/curseforge.lua", desc = "stub curl: -f is ignored",
    old = [==[if [ "$status" != 200 ] && [ "$fail" = 1 ]; then]==],
    new = [==[if false; then]==] },
  { id = "RH05", file = "spec/helpers/curseforge.lua", desc = "stub curl: unknown options are skipped",
    old = [==[    -*) echo "stub curl: unsupported option $1" >&2; exit 2 ;;]==],
    new = [==[    -*) shift ;;]==] },
  { id = "RH06", file = "spec/helpers/workflow.lua", desc = "eval: strings compare with case",
    old = [==[  return a:lower() == b:lower()]==],
    new = [==[  return a == b]==] },
  { id = "RH07", file = "spec/helpers/workflow.lua", desc = "eval: && always gives its right operand",
    old = [==[      if truthy(a) then a = b end]==],
    new = [==[      a = b]==] },
  { id = "RH08", file = "spec/helpers/workflow.lua", desc = "eval: || gives a boolean",
    old = [==[    if not truthy(a) then a = b end]==],
    new = [==[    a = truthy(a) or truthy(b)]==] },
  { id = "RH11", file = "spec/helpers/workflow.lua", desc = "run: steps after a failure still run",
    old = [==[    if wanted and not failed then]==],
    new = [==[    if wanted then]==] },
  { id = "RH12", file = "spec/helpers/workflow.lua", desc = "run: the environment is inherited",
    old = [==[env -i %s bash]==],
    new = [==[env %s bash]==] },
  { id = "RH13", file = "spec/helpers/workflow.lua", desc = "run: no pipefail under shell: bash",
    old = [==[bashArgs = "--noprofile --norc -eo pipefail"]==],
    new = [==[bashArgs = "--noprofile --norc -e"]==] },
  { id = "RH14", file = "spec/helpers/workflow.lua", desc = "run: the job's env is ignored",
    old = [==[for _, layer in ipairs({ job.env or {}, step.env or {} }) do]==],
    new = [==[for _, layer in ipairs({ step.env or {} }) do]==] },
  { id = "RH15", file = "spec/helpers/workflow.lua", desc = "fill: an unset secret is 'nil'",
    old = [==[    if v == nil then return "" end
]==],
    new = [==[]==] },
  { id = "RH16", file = "spec/helpers/workflow.lua", desc = "parse: trailing blank lines kept in a | block",
    old = [==[    while body[#body] == "" do body[#body] = nil end
]==],
    new = [==[]==] },
  { id = "RH17", file = "spec/helpers/workflow.lua", desc = "parse: a trailing comment stays in a plain scalar",
    old = [==[local v = (s:gsub("%s+#.*$", "")):match("^(.-)%s*$")]==],
    new = [==[local v = s:match("^(.-)%s*$")]==] },
  { id = "RH19", file = "spec/helpers/workflow.lua", desc = "parse: a duplicate key is allowed",
    old = [==[      if map[key] ~= nil then err("duplicate key " .. key) end
]==],
    new = [==[]==] },
  { id = "RH20", file = "spec/helpers/workflow.lua", desc = "parse: a | block's indentation from its last line",
    old = [==[        ind = ind or n]==],
    new = [==[        ind = n]==] },
  { id = "RH21", file = "spec/helpers/workflow.lua", desc = "fill: a boolean is not turned into text (gsub raises)",
    old = [==[    return tostring(v)
]==],
    new = [==[    return v
]==] },
  -- TASK-022, test-quality review (iteration 1): the fresh mutants that survived.
  { id = "RC27", file = "tools/check-release.sh", desc = "an interface list may start with an empty number (',120105')",
    old = [==['^[0-9]+([[:space:]]*,[[:space:]]*[0-9]+)*$']==],
    new = [==['^[0-9]*([[:space:]]*,[[:space:]]*[0-9]+)*$']==] },
  { id = "RC28", file = "tools/check-release.sh", desc = "'##Version:' without a space is read",
    old = [==[s/^## $1:[[:space:]]*]==],
    new = [==[s/^##[[:space:]]*$1:[[:space:]]*]==] },
  { id = "RC29", file = "tools/check-release.sh", desc = "a second '## <version>' heading re-opens the section",
    old = [==[on && /^## / { exit }]==],
    new = [==[on && /^## / { on = 0; next }]==] },
  { id = "RC30", file = "tools/check-release.sh", desc = "consecutive blank lines collapse to one",
    old = [==[while (blank > 0) { print ""; blank-- }]==],
    new = [==[if (blank > 0) { print ""; blank = 0 }]==] },
  { id = "RC31", file = "tools/check-release.sh", desc = "a heading is found anywhere in a line",
    old = [==[index($0, h " ") == 1]==],
    new = [==[index($0, h " ") > 0]==] },
  { id = "RU45", file = "tools/curseforge-upload.sh", desc = "a folder is taken for the zip",
    old = [==[[ -f "$zip" ]]==],
    new = [==[[ -e "$zip" ]]==] },
  { id = "RU46", file = "tools/curseforge-upload.sh", desc = "the upload hides curl's own error text (-s, not -sS)",
    old = [==[cf -sS -o "$response"]==],
    new = [==[cf -s -o "$response"]==] },
  { id = "RU47", file = "tools/curseforge-upload.sh", desc = "the summary line says nothing",
    old = [==[echo "upload: $display -> CurseForge project $project, game versions $CF_GAME_VERSION ($ids), $release_type"]==],
    new = [==[echo "upload: x"]==] },
  { id = "RU48", file = "tools/curseforge-upload.sh", desc = "the game versions are trimmed of spaces only",
    old = [==[tr -d '[:space:]']==],
    new = [==[tr -d ' ']==] },
  { id = "RU49", file = "tools/curseforge-upload.sh", desc = "the close matches share major.minor, not just the major",
    old = [==[${w%%.*}.]==],
    new = [==[${w%.*}.]==] },
  { id = "RU50", file = "tools/curseforge-upload.sh", desc = "the close matches are cut at 3",
    old = [==[head -n 30]==],
    new = [==[head -n 3]==] },
  { id = "RU51", file = "tools/curseforge-upload.sh", desc = "an HTTP 3xx answer counts as uploaded",
    old = [==[  2??) ;;]==],
    new = [==[  [23]??) ;;]==] },
  { id = "RU52", file = "tools/curseforge-upload.sh", desc = "a 2xx answer without an id prints 'null'",
    old = [==[jq -r '.id // empty']==],
    new = [==[jq -r '.id']==] },
  { id = "RU53", file = "tools/curseforge-upload.sh", desc = "a 2xx answer that is not JSON fails the script after the upload",
    old = [==[2>/dev/null || true)"]==],
    new = [==[2>/dev/null)"]==] },
  { id = "RU54", file = "tools/curseforge-upload.sh", desc = "the key is also on jq's command line",
    old = [==[cf() { printf 'X-Api-Token: %s\n' "$CF_API_KEY" | curl -H @- "$@"; }]==],
    new = [==[cf() { jq -n --arg k "$CF_API_KEY" '$k' >/dev/null; printf 'X-Api-Token: %s\n' "$CF_API_KEY" | curl -H @- "$@"; }]==] },
  { id = "RU55", file = "tools/curseforge-upload.sh", desc = "the answer of a successful upload is not shown",
    old = [==[cat "$response"
echo
case "$status" in
  2??) ;;
  *) fail]==],
    new = [==[case "$status" in
  2??) ;;
  *) cat "$response"; echo; fail]==] },
  { id = "RW27", file = ".github/workflows/release.yml", desc = "apt-get install without -y (waits for an answer)",
    old = [==[sudo apt-get install -y -qq luajit]==],
    new = [==[sudo apt-get install -qq luajit]==] },
  -- TASK-029 validation iteration 1: the export drops the catalog entries of the files it removes (RE34-RE40).
  { id = "RH22", file = "spec/helpers/curseforge.lua", desc = "stub curl: the status is printed without -w",
    old = [==[if [ "$wfmt" = '%{http_code}' ]; then printf]==],
    new = [==[if true; then printf]==] },
  { id = "RH23", file = "spec/helpers/curseforge.lua", desc = "stub curl: a literal -H value is not recorded",
    old = [==[else printf '%s\n' "$2" >> "$d/headers"; fi]==],
    new = [==[else :; fi]==] },
  { id = "RH24", file = "spec/helpers/workflow.lua", desc = "eval: == between values that are not two strings is not refused",
    old = [==[  if type(a) ~= "string" or type(b) ~= "string" then error("== is supported between two strings only", 0) end
]==],
    new = [==[]==] },
  { id = "RH25", file = "spec/helpers/workflow.lua", desc = "truthy: the empty string is truthy",
    old = [==[return v ~= nil and v ~= false and v ~= ""
end]==],
    new = [==[return v ~= nil and v ~= false
end]==] },
  { id = "RH26", file = "spec/helpers/workflow.lua", desc = "parse: a single-quoted scalar is read as plain text",
    old = [==[if first:match("[{&*!|>%%@`']") then]==],
    new = [==[if first:match("[{&*!|>%%@`]") then]==] },
  { id = "RH27", file = "spec/helpers/workflow.lua", desc = "parse: a backslash in a double-quoted scalar is kept",
    old = [==[if body:find("\\", 1, true) then]==],
    new = [==[if false then]==] },
  { id = "RH28", file = "spec/helpers/workflow.lua", desc = "parse: 'null' is a valid plain scalar",
    old = [==[ or v == "null" then err]==],
    new = [==[ then err]==] },
  { id = "RH29", file = "spec/helpers/workflow.lua", desc = "run: ${{ }} in a run script is not refused",
    old = [==[assert(not step.run:find("${{", 1, true),]==],
    new = [==[assert(true or not step.run:find("${{", 1, true),]==] },
  { id = "RH30", file = "spec/helpers/workflow.lua", desc = "eval: only one || is read",
    old = [==[  while take("||") do]==],
    new = [==[  if take("||") then]==] },
  { id = "RH31", file = "spec/helpers/workflow.lua", desc = "eval: only one && is read",
    old = [==[    while take("&&") do]==],
    new = [==[    if take("&&") then]==] },
  { id = "RH32", file = "spec/helpers/workflow.lua", desc = "eval: an empty string literal runs on to the next quote",
    old = [==[local close = s:find("'", j + 1, true)]==],
    new = [==[local close = s:find("'", j + 2, true)]==] },
  { id = "RH33", file = "spec/helpers/workflow.lua", desc = "parse: a flow list may hold a backslash",
    old = [==[s:match('^%[%s*"([^"\\]*)"%s*%](.*)$')]==],
    new = [==[s:match('^%[%s*"([^"]*)"%s*%](.*)$')]==] },
  { id = "RH34", file = "spec/helpers/workflow.lua", desc = "run: a step key `shell` is accepted",
    old = [==[local STEP_KEYS = { name = true, ["if"] = true, uses = true, with = true, run = true, env = true }]==],
    new = [==[local STEP_KEYS = { name = true, ["if"] = true, uses = true, with = true, run = true, env = true, shell = true }]==] },
  { id = "RH35", file = "spec/helpers/workflow.lua", desc = "run: a step key `continue-on-error` is accepted",
    old = [==[local STEP_KEYS = { name = true, ["if"] = true, uses = true, with = true, run = true, env = true }]==],
    new = [==[local STEP_KEYS = { name = true, ["if"] = true, uses = true, with = true, run = true, env = true, ["continue-on-error"] = true }]==] },
  { id = "RH36", file = "spec/helpers/workflow.lua", desc = "run: a job key `services` is accepted",
    old = [==[local JOB_KEYS = { ["runs-on"] = true, defaults = true, steps = true, env = true }]==],
    new = [==[local JOB_KEYS = { ["runs-on"] = true, defaults = true, steps = true, env = true, services = true }]==] },
  { id = "RH37", file = "spec/helpers/workflow.lua", desc = "run: any defaults.run.shell is accepted",
    old = [==[assert(job.defaults.run and job.defaults.run.shell == "bash",]==],
    new = [==[assert(job.defaults.run and job.defaults.run.shell,]==] },
  { id = "RH38", file = "spec/helpers/workflow.lua", desc = "run: a workflow with two jobs is accepted",
    old = [==[assert(count == 1,]==],
    new = [==[assert(count >= 1,]==] },
  { id = "RH39", file = "spec/helpers/workflow.lua", desc = "run: defaults without a run mapping are accepted",
    old = [==[assert(job.defaults.run and job.defaults.run.shell == "bash",]==],
    new = [==[assert(not job.defaults.run or job.defaults.run.shell == "bash",]==] },

  -- TASK-007: NoteWindow (NW), Dialogs (DL), Format.Unescape (FM98-FM100), the fakes (F42-F82; the plan's FM97-FM99 and F32-F72, renumbered: TASK-006 and TASK-005 took those ids).
  { id = "NW01", file = "PlayerCodex/UI/NoteWindow.lua", desc = "the frame has another global name",
    old = [==[local NAME = "PlayerCodexNoteWindow"]==], new = [==[local NAME = "PlayerCodexNoteFrame"]==] },
  { id = "NW02", file = "PlayerCodex/UI/NoteWindow.lua", desc = "the window is 340x300",
    old = [==[local WIDTH, HEIGHT = 340, 326]==], new = [==[local WIDTH, HEIGHT = 340, 300]==] },
  { id = "NW03", file = "PlayerCodex/UI/NoteWindow.lua", desc = "the counter turns amber from 901",
    old = [==[local CAUTION = 900]==], new = [==[local CAUTION = 901]==] },
  { id = "NW04", file = "PlayerCodex/UI/NoteWindow.lua", desc = "the counter turns amber only above 900",
    old = [==[  if n >= CAUTION then]==], new = [==[  if n > CAUTION then]==] },
  { id = "NW05", file = "PlayerCodex/UI/NoteWindow.lua", desc = "buttons at least 80 wide",
    old = [==[local MIN_BUTTON = 84]==], new = [==[local MIN_BUTTON = 80]==] },
  { id = "NW06", file = "PlayerCodex/UI/NoteWindow.lua", desc = "a 15-unit line (the field shows 75 units)",
    old = [==[local LINE = 14]==], new = [==[local LINE = 15]==] },
  { id = "NW07", file = "PlayerCodex/UI/NoteWindow.lua", desc = "dates joined by a hyphen",
    old = [==[local DOT = " \194\183 "]==], new = [==[local DOT = " - "]==] },
  { id = "NW09", file = "PlayerCodex/UI/WindowPosition.lua", desc = "a saved TOPLEFT point is not restored",
    old = [==[  TOPLEFT = true, TOPRIGHT = true,]==], new = [==[  TOPRIGHT = true,]==] },
  { id = "NW10", file = "PlayerCodex/UI/NoteWindow.lua", desc = "the plate is not Blizzard Gold",
    old = [==[Util.rgb("ffd100")]==], new = [==[Util.rgb("ffd200")]==] },
  { id = "NW11", file = "PlayerCodex/UI/NoteWindow.lua", desc = "the hover label stays Warm Muted",
    old = [==[Util.rgb("d8d0c2")]==], new = [==[Util.rgb("a39b8f")]==] },
  { id = "NW12", file = "PlayerCodex/UI/NoteWindow.lua", desc = "idle icons at vertex 0.5",
    old = [==[local IDLE, HOVER, HOVER_GREY = 0.55, 0.85, 0.4]==], new = [==[local IDLE, HOVER, HOVER_GREY = 0.5, 0.85, 0.4]==] },
  { id = "NW13", file = "PlayerCodex/UI/NoteWindow.lua", desc = "hover does not lift the brightness",
    old = [==[local IDLE, HOVER, HOVER_GREY = 0.55, 0.85, 0.4]==], new = [==[local IDLE, HOVER, HOVER_GREY = 0.55, 0.55, 0.4]==] },
  { id = "NW14", file = "PlayerCodex/UI/NoteWindow.lua", desc = "hover keeps the icon fully grey",
    old = [==[local IDLE, HOVER, HOVER_GREY = 0.55, 0.85, 0.4]==], new = [==[local IDLE, HOVER, HOVER_GREY = 0.55, 0.85, 1]==] },
  { id = "NW15", file = "PlayerCodex/UI/NoteWindow.lua", desc = "readableText: the name is not vetted",
    old = [==[  if Guard.CanRead(v) and type(v) == "string" and v ~= "" then return v end]==],
    new = [==[  if type(v) == "string" and v ~= "" then return v end]==] },
  { id = "NW16", file = "PlayerCodex/UI/NoteWindow.lua", desc = "readableText: an empty name is used",
    old = [==[  if Guard.CanRead(v) and type(v) == "string" and v ~= "" then return v end]==],
    new = [==[  if Guard.CanRead(v) and type(v) == "string" then return v end]==] },
  { id = "NW17", file = "PlayerCodex/UI/NoteWindow.lua", desc = "the box's escaped text is stored as it is",
    old = [==[  return Format.Unescape(field:GetText())]==], new = [==[  return field:GetText()]==] },
  { id = "NW18", file = "PlayerCodex/UI/NoteWindow.lua", desc = "a changed status is not unsaved",
    old = [==[  return selected ~= state.status or typed() ~= state.comment]==], new = [==[  return typed() ~= state.comment]==] },
  { id = "NW19", file = "PlayerCodex/UI/NoteWindow.lua", desc = "a changed comment is not unsaved",
    old = [==[  return selected ~= state.status or typed() ~= state.comment]==], new = [==[  return selected ~= state.status]==] },
  { id = "NW20", file = "PlayerCodex/UI/NoteWindow.lua", desc = "the plate shows on every button",
    old = [==[  for _, t in ipairs(b.Plate) do t:SetShown(on) end]==], new = [==[  for _, t in ipairs(b.Plate) do t:SetShown(true) end]==] },
  { id = "NW21", file = "PlayerCodex/UI/NoteWindow.lua", desc = "the selected icon stays desaturated",
    old = [==[    icon:SetDesaturated(false)]==], new = [==[    icon:SetDesaturated(true)]==] },
  { id = "NW22", file = "PlayerCodex/UI/NoteWindow.lua", desc = "the selected icon is tinted",
    old = [==[    icon:SetVertexColor(1, 1, 1)]==], new = [==[    icon:SetVertexColor(0.9, 1, 1)]==] },
  { id = "NW23", file = "PlayerCodex/UI/NoteWindow.lua", desc = "the selected label takes the fill hue (Two-Tone Status)",
    old = [==[    label:SetTextColor(Icons.TextColor(b.status))]==], new = [==[    label:SetTextColor(Icons.FillColor(b.status))]==] },
  { id = "NW24", file = "PlayerCodex/UI/NoteWindow.lua", desc = "hover is never shown",
    old = [==[  elseif b.hover then]==], new = [==[  elseif false then]==] },
  { id = "NW25", file = "PlayerCodex/UI/NoteWindow.lua", desc = "hover greys the icon fully",
    old = [==[    icon:SetDesaturation(HOVER_GREY)]==], new = [==[    icon:SetDesaturated(true)]==] },
  { id = "NW26", file = "PlayerCodex/UI/NoteWindow.lua", desc = "hover keeps the idle brightness",
    old = [==[    icon:SetVertexColor(HOVER, HOVER, HOVER)]==], new = [==[    icon:SetVertexColor(IDLE, IDLE, IDLE)]==] },
  { id = "NW27", file = "PlayerCodex/UI/NoteWindow.lua", desc = "hover keeps the label Warm Muted",
    old = [==[    label:SetTextColor(HOVER_R, HOVER_G, HOVER_B)]==], new = [==[    label:SetTextColor(warmMuted())]==] },
  { id = "NW28", file = "PlayerCodex/UI/NoteWindow.lua", desc = "idle icons are not desaturated",
    old = [==[    icon:SetDesaturated(true)
    icon:SetVertexColor(IDLE, IDLE, IDLE)]==], new = [==[    icon:SetDesaturated(false)
    icon:SetVertexColor(IDLE, IDLE, IDLE)]==] },
  { id = "NW29", file = "PlayerCodex/UI/NoteWindow.lua", desc = "idle icons at full brightness",
    old = [==[    icon:SetDesaturated(true)
    icon:SetVertexColor(IDLE, IDLE, IDLE)]==], new = [==[    icon:SetDesaturated(true)
    icon:SetVertexColor(1, 1, 1)]==] },
  { id = "NW30", file = "PlayerCodex/UI/NoteWindow.lua", desc = "idle labels white",
    old = [==[    label:SetTextColor(warmMuted())
  end]==], new = [==[    label:SetTextColor(1, 1, 1)
  end]==] },
  { id = "NW31", file = "PlayerCodex/UI/NoteWindow.lua", desc = "a click selects nothing",
    old = [==[  selected = status
]==], new = [==[]==] },
  { id = "NW32", file = "PlayerCodex/UI/NoteWindow.lua", desc = "hover is not remembered on enter",
    old = [==[  b.hover = true]==], new = [==[  b.hover = false]==] },
  { id = "NW33", file = "PlayerCodex/UI/NoteWindow.lua", desc = "the tooltip anchors left",
    old = [==[  GameTooltip:SetOwner(b, "ANCHOR_RIGHT")]==], new = [==[  GameTooltip:SetOwner(b, "ANCHOR_LEFT")]==] },
  { id = "NW34", file = "PlayerCodex/UI/NoteWindow.lua", desc = "the tooltip shows the status id, not its label",
    old = [==[  GameTooltip:SetText(label(b.status))]==], new = [==[  GameTooltip:SetText(b.status)]==] },
  { id = "NW35", file = "PlayerCodex/UI/NoteWindow.lua", desc = "the tooltip is never shown",
    old = [==[  GameTooltip:SetText(label(b.status))
  GameTooltip:Show()
]==], new = [==[  GameTooltip:SetText(label(b.status))
]==] },
  { id = "NW36", file = "PlayerCodex/UI/NoteWindow.lua", desc = "hover is not cleared on leave",
    old = [==[  b.hover = false]==], new = [==[  b.hover = true]==] },
  { id = "NW37", file = "PlayerCodex/UI/NoteWindow.lua", desc = "leave hides another owner's tooltip",
    old = [==[  if GameTooltip:IsOwned(b) then GameTooltip:Hide() end]==], new = [==[  GameTooltip:Hide()]==] },
  { id = "NW38", file = "PlayerCodex/UI/NoteWindow.lua", desc = "leave keeps the tooltip",
    old = [==[  if GameTooltip:IsOwned(b) then GameTooltip:Hide() end]==], new = [==[]==] },
  { id = "NW39", file = "PlayerCodex/UI/NoteWindow.lua", desc = "the outline at alpha 0.5 (re-anchored TASK-030)",
    old = [==[  b.Plate = { fill, unpack(Hairline.Outline(frame, b, GOLD_R, GOLD_G, GOLD_B, 0.55)) }]==], new = [==[  b.Plate = { fill, unpack(Hairline.Outline(frame, b, GOLD_R, GOLD_G, GOLD_B, 0.5)) }]==] },
  { id = "NW40", file = "PlayerCodex/UI/Hairline.lua", desc = "every edge is a horizontal one (re-anchored TASK-030: Hairline)",
    old = [==[  if line[2] then line[1]:SetHeight(size) else line[1]:SetWidth(size) end]==], new = [==[  line[1]:SetHeight(size)]==] },
  { id = "NW41", file = "PlayerCodex/UI/NoteWindow.lua", desc = "status hit areas 80 wide",
    old = [==[  b:SetSize(88, 56)]==], new = [==[  b:SetSize(80, 56)]==] },
  { id = "NW42", file = "PlayerCodex/UI/NoteWindow.lua", desc = "no gap between the status buttons",
    old = [==[  b:SetPoint("TOPLEFT", 24 + (i - 1) * 94, -93)]==], new = [==[  b:SetPoint("TOPLEFT", 24 + (i - 1) * 88, -93)]==] },
  { id = "NW43", file = "PlayerCodex/UI/NoteWindow.lua", desc = "the plate fill at alpha 0.2",
    old = [==[  fill:SetColorTexture(GOLD_R, GOLD_G, GOLD_B, 0.08)]==], new = [==[  fill:SetColorTexture(GOLD_R, GOLD_G, GOLD_B, 0.2)]==] },
  { id = "NW44", file = "PlayerCodex/UI/NoteWindow.lua", desc = "the plate fill is not stretched over the button",
    old = [==[  fill:SetAllPoints()
]==], new = [==[]==] },
  { id = "NW45", file = "PlayerCodex/UI/Hairline.lua", desc = "the top edge is vertical (re-anchored TASK-030: Hairline)",
    old = [==[    edge(window, parent, "TOPLEFT", "TOPRIGHT", true, r, g, b, a),]==], new = [==[    edge(window, parent, "TOPLEFT", "TOPRIGHT", false, r, g, b, a),]==] },
  { id = "NW46", file = "PlayerCodex/UI/NoteWindow.lua", desc = "the status icon at 22",
    old = [==[  b.Icon:SetSize(Icons.SIZES.window, Icons.SIZES.window)]==], new = [==[  b.Icon:SetSize(Icons.SIZES.empty, Icons.SIZES.empty)]==] },
  { id = "NW47", file = "PlayerCodex/UI/NoteWindow.lua", desc = "every button shows the neutral icon",
    old = [==[  b.Icon:SetTexture(Icons.Path(status))]==], new = [==[  b.Icon:SetTexture(Icons.Path("neutral"))]==] },
  { id = "NW48", file = "PlayerCodex/UI/NoteWindow.lua", desc = "the label 3 below the icon, not 2 (re-anchored TASK-020)",
    old = [==[  b.Label:SetPoint("TOP", b.Icon, "BOTTOM", 0, -2)]==], new = [==[  b.Label:SetPoint("TOP", b.Icon, "BOTTOM", 0, -3)]==] },
  { id = "NW49", file = "PlayerCodex/UI/NoteWindow.lua", desc = "status labels in gold",
    old = [==[  b.Label = b:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")]==],
    new = [==[  b.Label = b:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")]==] },
  { id = "NW50", file = "PlayerCodex/UI/NoteWindow.lua", desc = "a status button takes no click",
    old = [==[  b:SetScript("OnClick", onStatusClick)
]==], new = [==[]==] },
  { id = "NW51", file = "PlayerCodex/UI/NoteWindow.lua", desc = "a status button has no hover",
    old = [==[  b:SetScript("OnEnter", onStatusEnter)
]==], new = [==[]==] },
  { id = "NW52", file = "PlayerCodex/UI/NoteWindow.lua", desc = "a status button never leaves",
    old = [==[  b:SetScript("OnLeave", onStatusLeave)
]==], new = [==[]==] },
  { id = "NW53", file = "PlayerCodex/UI/NoteWindow.lua", desc = "the counter counts bytes",
    old = [==[  local letters = editBox:GetNumLetters()
  local n = letters and letters - escapedPipes(editBox:GetText()) or 0]==], new = [==[  local n = #(editBox:GetText() or "") - escapedPipes(editBox:GetText())]==] },
  { id = "NW54", file = "PlayerCodex/UI/NoteWindow.lua", desc = "no letter count raises",
    old = [==[  local n = letters and letters - escapedPipes(editBox:GetText()) or 0]==], new = [==[  local n = letters - escapedPipes(editBox:GetText())]==] },
  { id = "NW55", file = "PlayerCodex/UI/NoteWindow.lua", desc = "the counter reads 104/1000",
    old = [==[("%d / %d"):format(n, Store.MAX_COMMENT)]==], new = [==[("%d/%d"):format(n, Store.MAX_COMMENT)]==] },
  { id = "NW56", file = "PlayerCodex/UI/NoteWindow.lua", desc = "the counter turns the amber fill hue",
    old = [==[    frame.Counter:SetTextColor(Icons.TextColor("neutral"))]==], new = [==[    frame.Counter:SetTextColor(Icons.FillColor("neutral"))]==] },
  { id = "NW57", file = "PlayerCodex/UI/NoteWindow.lua", desc = "the counter never returns to Warm Muted",
    old = [==[    frame.Counter:SetTextColor(warmMuted())]==], new = [==[    frame.Counter:SetTextColor(1, 1, 1)]==] },
  { id = "NW58", file = "PlayerCodex/UI/NoteWindow.lua", desc = "typing does not update the counter",
    old = [==[  updateCounter()
  frame.Placeholder]==], new = [==[  frame.Placeholder]==] },
  { id = "NW59", file = "PlayerCodex/UI/NoteWindow.lua", desc = "the placeholder always shows",
    old = [==[  frame.Placeholder:SetShown(field:GetText() == "")]==], new = [==[  frame.Placeholder:SetShown(true)]==] },
  { id = "NW60", file = "PlayerCodex/UI/NoteWindow.lua", desc = "datesText: a new note has dates",
    old = [==[  if not note then return "" end
]==], new = [==[]==] },
  { id = "NW61", file = "PlayerCodex/UI/NoteWindow.lua", desc = "an unknown (0) added time is shown",
    old = [==[  local added = note.created > 0 and]==], new = [==[  local added = note.created >= 0 and]==] },
  { id = "NW62", file = "PlayerCodex/UI/NoteWindow.lua", desc = "an added part without a date",
    old = [==[  if added then parts]==], new = [==[  if true then parts]==] },
  { id = "NW63", file = "PlayerCodex/UI/NoteWindow.lua", desc = "the added date reads Added: ...",
    old = [==[Locale.format("Added %s", added)]==], new = [==[Locale.format("Added: %s", added)]==] },
  { id = "NW64", file = "PlayerCodex/UI/NoteWindow.lua", desc = "an unknown (0) edited time is shown",
    old = [==[  local edited = note.updated > 0 and]==], new = [==[  local edited = note.updated >= 0 and]==] },
  { id = "NW65", file = "PlayerCodex/UI/NoteWindow.lua", desc = "an edited part without a time",
    old = [==[  if edited then parts]==], new = [==[  if true then parts]==] },
  { id = "NW66", file = "PlayerCodex/UI/WindowPosition.lua", desc = "place: no store raises",
    old = [==[  local p = w and w[key]]==], new = [==[  local p = w[key]]==] },
  { id = "NW67", file = "PlayerCodex/UI/WindowPosition.lua", desc = "place: a saved position that is not a table is indexed",
    old = [==[  if type(p) == "table" and POINTS[p.point]]==], new = [==[  if p and POINTS[p.point]]==] },
  { id = "NW68", file = "PlayerCodex/UI/WindowPosition.lua", desc = "place: any point is restored",
    old = [==[POINTS[p.point] and POINTS[p.relativePoint]]==], new = [==[POINTS[p.relativePoint]]==] },
  { id = "NW69", file = "PlayerCodex/UI/WindowPosition.lua", desc = "place: any relative point is restored",
    old = [==[POINTS[p.point] and POINTS[p.relativePoint]]==], new = [==[POINTS[p.point]]==] },
  { id = "NW70", file = "PlayerCodex/UI/WindowPosition.lua", desc = "place: x is not checked",
    old = [==[ and finite(p.x) and finite(p.y) then]==], new = [==[ and finite(p.y) then]==] },
  { id = "NW71", file = "PlayerCodex/UI/WindowPosition.lua", desc = "place: y is not checked",
    old = [==[ and finite(p.x) and finite(p.y) then]==], new = [==[ and finite(p.x) then]==] },
  { id = "NW72", file = "PlayerCodex/UI/WindowPosition.lua", desc = "finite: -inf passes",
    old = [==[  return type(n) == "number" and n > -math.huge and n < math.huge]==], new = [==[  return type(n) == "number" and n < math.huge]==] },
  { id = "NW73", file = "PlayerCodex/UI/WindowPosition.lua", desc = "finite: +inf passes",
    old = [==[  return type(n) == "number" and n > -math.huge and n < math.huge]==], new = [==[  return type(n) == "number" and n > -math.huge]==] },
  { id = "NW74", file = "PlayerCodex/UI/NoteWindow.lua", desc = "the default position is TOP",
    old = [==[  WindowPosition.Restore(frame, "NoteWindow", "CENTER")]==], new = [==[  WindowPosition.Restore(frame, "NoteWindow", "TOP")]==] },
  { id = "NW75", file = "PlayerCodex/UI/WindowPosition.lua", desc = "the saved x and y are restored swapped",
    old = [==[    frame:SetPoint(p.point, UIParent, p.relativePoint, p.x, p.y)]==], new = [==[    frame:SetPoint(p.point, UIParent, p.relativePoint, p.y, p.x)]==] },
  { id = "NW76", file = "PlayerCodex/UI/WindowPosition.lua", desc = "savePosition: no store raises",
    old = [==[  if not w then return end
]==], new = [==[]==] },
  { id = "NW77", file = "PlayerCodex/UI/WindowPosition.lua", desc = "the position is saved swapped",
    old = [==[x = x, y = y }]==], new = [==[x = y, y = x }]==] },
  { id = "NW78", file = "PlayerCodex/UI/WindowPosition.lua", desc = "the second anchor is saved",
    old = [==[relativePoint, x, y = frame:GetPoint(1)]==], new = [==[relativePoint, x, y = frame:GetPoint(2)]==] },
  { id = "NW79", file = "PlayerCodex/UI/NoteWindow.lua", desc = "the frame keeps moving after the drag",
    old = [==[    self:StopMovingOrSizing()
]==], new = [==[]==] },
  { id = "NW80", file = "PlayerCodex/UI/NoteWindow.lua", desc = "the dragged position is not saved",
    old = [==[    WindowPosition.Save(frame, "NoteWindow") -- NOTE-014
  end))]==], new = [==[  end))]==] },
  { id = "NW81", file = "PlayerCodex/UI/NoteWindow.lua", desc = "a drag does not move the frame",
    old = [==[Guard.Safe(function(self) self:StartMoving() end)]==], new = [==[Guard.Safe(function(self) end)]==] },
  { id = "NW82", file = "PlayerCodex/UI/NoteWindow.lua", desc = "Close before any Open raises",
    old = [==[  if frame then frame:Hide() end]==], new = [==[  frame:Hide()]==] },
  { id = "NW83", file = "PlayerCodex/UI/NoteWindow.lua", desc = "Save does not store the name",
    old = [==[  local fields = { name = state.name, status = selected, comment = typed() }]==],
    new = [==[  local fields = { status = selected, comment = typed() }]==] },
  { id = "NW84", file = "PlayerCodex/UI/NoteWindow.lua", desc = "Save stores the loaded status",
    old = [==[  local fields = { name = state.name, status = selected, comment = typed() }]==],
    new = [==[  local fields = { name = state.name, status = state.status, comment = typed() }]==] },
  { id = "NW85", file = "PlayerCodex/UI/NoteWindow.lua", desc = "Save stores none of the context's details",
    old = [==[  for _, k in ipairs(DETAILS) do fields[k] = state.context[k] end
]==], new = [==[]==] },
  { id = "NW86", file = "PlayerCodex/UI/NoteWindow.lua", desc = "the guild is not a detail",
    old = [==[local DETAILS = { "level", "race", "class", "guild" }]==], new = [==[local DETAILS = { "level", "race", "class" }]==] },
  { id = "NW87", file = "PlayerCodex/UI/NoteWindow.lua", desc = "Save closes when Store refuses",
    old = [==[  if Store.Save(state.key, fields) then
    emit("save")
    frame:Hide()
  end]==], new = [==[  Store.Save(state.key, fields)
  do
    emit("save")
    frame:Hide()
  end]==] },
  { id = "NW88", file = "PlayerCodex/UI/NoteWindow.lua", desc = "Save does not close",
    old = [==[    emit("save")
    frame:Hide()
  end]==], new = [==[    emit("save")
  end]==] },
  { id = "NW89", file = "PlayerCodex/UI/NoteWindow.lua", desc = "Delete keeps the focus (Esc closes the window, not the popup)",
    old = [==[  local key = state.key
  field:ClearFocus()]==], new = [==[  local key = state.key]==] },
  { id = "NW90", file = "PlayerCodex/UI/NoteWindow.lua", desc = "Delete closes even when nothing was deleted",
    old = [==[    if Store.Delete(key) and state.key == key then frame:Hide() end]==], new = [==[    Store.Delete(key)
    if state.key == key then frame:Hide() end]==] },
  { id = "NW91", file = "PlayerCodex/UI/NoteWindow.lua", desc = "Delete closes the window on another key",
    old = [==[    if Store.Delete(key) and state.key == key then frame:Hide() end]==], new = [==[    if Store.Delete(key) then frame:Hide() end]==] },
  { id = "NW92", file = "PlayerCodex/UI/NoteWindow.lua", desc = "the Delete popup names the key",
    old = [==[  Dialogs.ConfirmDelete(state.name, function()]==], new = [==[  Dialogs.ConfirmDelete(state.key, function()]==] },
  { id = "NW93", file = "PlayerCodex/UI/NoteWindow.lua", desc = "detail: an unreadable context value wins over the note",
    old = [==[  if Guard.CanRead(v) and v ~= nil then return v end]==], new = [==[  if v ~= nil then return v end]==] },
  { id = "NW94", file = "PlayerCodex/UI/NoteWindow.lua", desc = "detail: a missing context value hides the note's",
    old = [==[  if Guard.CanRead(v) and v ~= nil then return v end]==], new = [==[  if Guard.CanRead(v) then return v end]==] },
  { id = "NW95", file = "PlayerCodex/UI/NoteWindow.lua", desc = "detail: the note's value is never used",
    old = [==[  return note and note[k]]==], new = [==[  return nil]==] },
  { id = "NW96", file = "PlayerCodex/UI/NoteWindow.lua", desc = "the name skips the stored name",
    old = [==[readableText(context.name) or (note and note.name) or key]==], new = [==[readableText(context.name) or key]==] },
  { id = "NW97", file = "PlayerCodex/UI/NoteWindow.lua", desc = "the name has no last fallback",
    old = [==[readableText(context.name) or (note and note.name) or key]==], new = [==[readableText(context.name) or (note and note.name)]==] },
  { id = "NW98", file = "PlayerCodex/UI/NoteWindow.lua", desc = "a stored status is not shown",
    old = [==[status = note and note.status or "neutral"]==], new = [==[status = "neutral"]==] },
  { id = "NW99", file = "PlayerCodex/UI/NoteWindow.lua", desc = "a stored comment is not shown",
    old = [==[comment = note and note.comment or ""]==], new = [==[comment = ""]==] },
  { id = "NW100", file = "PlayerCodex/UI/NoteWindow.lua", desc = "every note counts as existing",
    old = [==[exists = note ~= nil]==], new = [==[exists = true]==] },
  { id = "NW101", file = "PlayerCodex/UI/NoteWindow.lua", desc = "the loaded status is not selected",
    old = [==[  selected = state.status
]==], new = [==[]==] },
  { id = "NW102", file = "PlayerCodex/UI/NoteWindow.lua", desc = "the header name is not escaped",
    old = [==[  frame.Name:SetText(Format.Escape(name))]==], new = [==[  frame.Name:SetText(name)]==] },
  { id = "NW103", file = "PlayerCodex/UI/NoteWindow.lua", desc = "the header name has no class colour",
    old = [==[  frame.Name:SetTextColor(Format.ClassColor(details.class))
]==], new = [==[]==] },
  { id = "NW104", file = "PlayerCodex/UI/NoteWindow.lua", desc = "no details line",
    old = [==[  frame.Details:SetText(Format.Details(details))]==], new = [==[  frame.Details:SetText("")]==] },
  { id = "NW105", file = "PlayerCodex/UI/NoteWindow.lua", desc = "the dates are relative to time 0",
    old = [==[datesText(note, time())]==], new = [==[datesText(note, 0)]==] },
  { id = "NW106", file = "PlayerCodex/UI/NoteWindow.lua", desc = "Delete shows for a new note",
    old = [==[  frame.DeleteButton:SetShown(state.exists)]==], new = [==[  frame.DeleteButton:SetShown(true)]==] },
  { id = "NW107", file = "PlayerCodex/UI/NoteWindow.lua", desc = "the comment is not escaped in the box",
    old = [==[  local text = Format.Escape(state.comment)]==], new = [==[  local text = state.comment]==] },
  { id = "NW108", file = "PlayerCodex/UI/NoteWindow.lua", desc = "opening does not paint the status buttons",
    old = [==[  paintAll()
  frame:Show()]==], new = [==[  frame:Show()]==] },
  { id = "NW109", file = "PlayerCodex/UI/NoteWindow.lua", desc = "opening does not show the window",
    old = [==[  paintAll()
  frame:Show()]==], new = [==[  paintAll()]==] },
  { id = "NW110", file = "PlayerCodex/UI/NoteWindow.lua", desc = "opening does not focus the field",
    old = [==[  frame:Show()
  field:SetFocus()]==], new = [==[  frame:Show()]==] },
  { id = "NW111", file = "PlayerCodex/UI/NoteWindow.lua", desc = "labels 2 lower",
    old = [==[  fs:SetPoint("TOPLEFT", x, y)]==], new = [==[  fs:SetPoint("TOPLEFT", x, y - 2)]==] },
  { id = "NW112", file = "PlayerCodex/UI/NoteWindow.lua", desc = "labels in white (Gold Label rule)",
    old = [==[  local fs = frame:CreateFontString(nil, "ARTWORK", "GameFontNormal")]==], new = [==[  local fs = frame:CreateFontString(nil, "ARTWORK", "GameFontHighlight")]==] },
  { id = "NW113", file = "PlayerCodex/UI/NoteWindow.lua", desc = "buttons do not fit their text",
    old = [==[  b:FitToText()
]==], new = [==[]==] },
  { id = "NW114", file = "PlayerCodex/UI/NoteWindow.lua", desc = "buttons have no minimum width",
    old = [==[  b:SetWidth(math.max(MIN_BUTTON, b:GetWidth()))
]==], new = [==[]==] },
  { id = "NW115", file = "PlayerCodex/UI/NoteWindow.lua", desc = "the window keeps the template's size",
    old = [==[  frame:SetSize(WIDTH, HEIGHT)
]==], new = [==[]==] },
  { id = "NW116", file = "PlayerCodex/UI/NoteWindow.lua", desc = "the title is not localized",
    old = [==[  frame:SetTitle(L["Codex Note"])]==], new = [==[  frame:SetTitle("Codex Note")]==] },
  { id = "NW117", file = "PlayerCodex/UI/NoteWindow.lua", desc = "no portrait",
    old = [==[  frame:SetPortraitToAsset(Icons.LOGO)
]==], new = [==[]==] },
  { id = "NW118", file = "PlayerCodex/UI/NoteWindow.lua", desc = "not toplevel",
    old = [==[  frame:SetToplevel(true)
]==], new = [==[]==] },
  { id = "NW119", file = "PlayerCodex/UI/NoteWindow.lua", desc = "not movable",
    old = [==[  frame:SetMovable(true)
]==], new = [==[]==] },
  { id = "NW120", file = "PlayerCodex/UI/NoteWindow.lua", desc = "no mouse",
    old = [==[  frame:EnableMouse(true)
]==], new = [==[]==] },
  { id = "NW121", file = "PlayerCodex/UI/NoteWindow.lua", desc = "not clamped to the screen",
    old = [==[  frame:SetClampedToScreen(true)
]==], new = [==[]==] },
  { id = "NW122", file = "PlayerCodex/UI/NoteWindow.lua", desc = "the client saves the position too",
    old = [==[  frame:SetDontSavePosition(true)]==], new = [==[  frame:SetDontSavePosition(false)]==] },
  { id = "NW123", file = "PlayerCodex/UI/NoteWindow.lua", desc = "not draggable",
    old = [==[  frame:RegisterForDrag("LeftButton")
]==], new = [==[]==] },
  { id = "NW124", file = "PlayerCodex/UI/NoteWindow.lua", desc = "closing keeps the field's focus",
    old = [==[Guard.Safe(function()
    field:ClearFocus()]==], new = [==[Guard.Safe(function()]==] },
  { id = "NW125", file = "PlayerCodex/UI/NoteWindow.lua", desc = "the close button keeps the template's HideUIPanel",
    old = [==[  frame.CloseButton:SetScript("OnClick", close)
]==], new = [==[]==] },
  { id = "NW126", file = "PlayerCodex/UI/NoteWindow.lua", desc = "not in UISpecialFrames",
    old = [==[  table.insert(UISpecialFrames, NAME)
]==], new = [==[]==] },
  { id = "NW127", file = "PlayerCodex/UI/NoteWindow.lua", desc = "the header name at 12",
    old = [==[frame:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")]==], new = [==[frame:CreateFontString(nil, "ARTWORK", "GameFontNormal")]==] },
  { id = "NW128", file = "PlayerCodex/UI/NoteWindow.lua", desc = "the header at x60",
    old = [==[  frame.Name:SetPoint("TOPLEFT", 62, -30)]==], new = [==[  frame.Name:SetPoint("TOPLEFT", 60, -30)]==] },
  { id = "NW129", file = "PlayerCodex/UI/NoteWindow.lua", desc = "the header name wraps",
    old = [==[  frame.Name:SetWordWrap(false)
]==], new = [==[]==] },
  { id = "NW130", file = "PlayerCodex/UI/NoteWindow.lua", desc = "the header name runs to 4 from the edge",
    old = [==[  frame.Name:SetPoint("RIGHT", -14, 0)]==], new = [==[  frame.Name:SetPoint("RIGHT", -4, 0)]==] },
  { id = "NW131", file = "PlayerCodex/UI/NoteWindow.lua", desc = "the details line in a white font",
    old = [==[  frame.Details = frame:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")]==],
    new = [==[  frame.Details = frame:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")]==] },
  { id = "NW132", file = "PlayerCodex/UI/NoteWindow.lua", desc = "the details line keeps the font's colour",
    old = [==[  frame.Details:SetTextColor(warmMuted())
]==], new = [==[]==] },
  { id = "NW133", file = "PlayerCodex/UI/NoteWindow.lua", desc = "the details line wraps",
    old = [==[  frame.Details:SetWordWrap(false)
]==], new = [==[]==] },
  { id = "NW134", file = "PlayerCodex/UI/NoteWindow.lua", desc = "the details line 4 below the name",
    old = [==[  frame.Details:SetPoint("TOPLEFT", frame.Name, "BOTTOMLEFT", 0, -2)]==], new = [==[  frame.Details:SetPoint("TOPLEFT", frame.Name, "BOTTOMLEFT", 0, -4)]==] },
  { id = "NW135", file = "PlayerCodex/UI/NoteWindow.lua", desc = "Standing at y80",
    old = [==[  label(L["Standing"], 16, -76)]==], new = [==[  label(L["Standing"], 16, -80)]==] },
  { id = "NW136", file = "PlayerCodex/UI/NoteWindow.lua", desc = "the status buttons in reverse order",
    old = [==[frame.Statuses[i] = statusButton(status, i)]==], new = [==[frame.Statuses[i] = statusButton(status, 4 - i)]==] },
  { id = "NW137", file = "PlayerCodex/UI/NoteWindow.lua", desc = "Note at y150 (re-anchored TASK-020)",
    old = [==[  local noteLabel = label(L["Note"], 16, -154)]==], new = [==[  local noteLabel = label(L["Note"], 16, -150)]==] },
  { id = "NW138", file = "PlayerCodex/UI/NoteWindow.lua", desc = "the counter 14 from the edge",
    old = [==[  frame.Counter:SetPoint("TOPRIGHT", -16, -156)]==], new = [==[  frame.Counter:SetPoint("TOPRIGHT", -14, -156)]==] },
  { id = "NW139", file = "PlayerCodex/UI/NoteWindow.lua", desc = "the counter in gold",
    old = [==[  frame.Counter = frame:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")]==],
    new = [==[  frame.Counter = frame:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")]==] },
  { id = "NW140", file = "PlayerCodex/UI/NoteWindow.lua", desc = "the field in a plain frame (no inset)",
    old = [==[  local inset = CreateFrame("Frame", nil, frame, "InsetFrameTemplate")]==], new = [==[  local inset = CreateFrame("Frame", nil, frame)]==] },
  { id = "NW141", file = "PlayerCodex/UI/NoteWindow.lua", desc = "the inset from y170",
    old = [==[  inset:SetPoint("TOPLEFT", 14, -171)]==], new = [==[  inset:SetPoint("TOPLEFT", 14, -170)]==] },
  { id = "NW142", file = "PlayerCodex/UI/NoteWindow.lua", desc = "the inset 90 high",
    old = [==[  inset:SetSize(WIDTH - 28, 80)]==], new = [==[  inset:SetSize(WIDTH - 28, 90)]==] },
  { id = "NW143", file = "PlayerCodex/UI/NoteWindow.lua", desc = "the field 6 from the inset's edge",
    old = [==[  field:SetPoint("TOPLEFT", 8, -5)]==], new = [==[  field:SetPoint("TOPLEFT", 6, -5)]==] },
  { id = "NW144", file = "PlayerCodex/UI/NoteWindow.lua", desc = "the field shows six lines",
    old = [==[  field:SetSize(WIDTH - 44, 5 * LINE)]==], new = [==[  field:SetSize(WIDTH - 44, 6 * LINE)]==] },
  { id = "NW145", file = "PlayerCodex/UI/NoteWindow.lua", desc = "the field takes 1001 characters",
    old = [==[  editBox:SetMaxLetters(Store.MAX_COMMENT + escapedPipes(text))]==], new = [==[  editBox:SetMaxLetters(Store.MAX_COMMENT + 1 + escapedPipes(text))]==] },
  { id = "NW146", file = "PlayerCodex/UI/NoteWindow.lua", desc = "the field reports no change",
    old = [==[  field:RegisterCallback("OnTextChanged", onTextChanged, frame)
]==], new = [==[]==] },
  { id = "NW147", file = "PlayerCodex/UI/NoteWindow.lua", desc = "Esc in the field only clears its focus",
    old = [==[  field:RegisterCallback("OnEscapePressed", close, frame)]==], new = [==[]==] },
  { id = "NW148", file = "PlayerCodex/UI/NoteWindow.lua", desc = "the scroll bar is bound to nothing",
    old = [==[  ScrollUtil.RegisterScrollBoxWithScrollBar(scrollBox, bar)
]==], new = [==[]==] },
  { id = "NW149", file = "PlayerCodex/UI/NoteWindow.lua", desc = "the scroll bar is always shown",
    old = [==[  ScrollUtil.AddManagedScrollBarVisibilityBehavior(scrollBox, bar,]==], new = [==[  (function() end)(scrollBox, bar,]==] },
  { id = "NW150", file = "PlayerCodex/UI/NoteWindow.lua", desc = "the bar takes 18 units of the field",
    old = [==[CreateAnchor("BOTTOMRIGHT", field, "BOTTOMRIGHT", -10, 0)]==], new = [==[CreateAnchor("BOTTOMRIGHT", field, "BOTTOMRIGHT", -18, 0)]==] },
  { id = "NW151", file = "PlayerCodex/UI/NoteWindow.lua", desc = "the scroll bar is a plain frame",
    old = [==[  local bar = CreateFrame("EventFrame", nil, inset, "MinimalScrollBar")]==], new = [==[  local bar = CreateFrame("Frame", nil, inset, "MinimalScrollBar")]==] },
  { id = "NW152", file = "PlayerCodex/UI/NoteWindow.lua", desc = "the bar 6 from the inset's edge",
    old = [==[  bar:SetPoint("TOPRIGHT", -4, -5)]==], new = [==[  bar:SetPoint("TOPRIGHT", -6, -5)]==] },
  { id = "NW153", file = "PlayerCodex/UI/NoteWindow.lua", desc = "the placeholder keeps the font's colour",
    old = [==[  frame.Placeholder:SetTextColor(ink.r, ink.g, ink.b)
]==], new = [==[]==] },
  { id = "NW154", file = "PlayerCodex/UI/NoteWindow.lua", desc = "the dates line at y256",
    old = [==[  frame.Dates:SetPoint("TOPLEFT", 16, -260)]==], new = [==[  frame.Dates:SetPoint("TOPLEFT", 16, -256)]==] },
  { id = "NW155", file = "PlayerCodex/UI/NoteWindow.lua", desc = "the dates line keeps the font's colour",
    old = [==[  frame.Dates:SetTextColor(warmMuted())
]==], new = [==[]==] },
  { id = "NW156", file = "PlayerCodex/UI/NoteWindow.lua", desc = "Delete 12 from the bottom",
    old = [==[  frame.DeleteButton:SetPoint("BOTTOMLEFT", 12, 10)]==], new = [==[  frame.DeleteButton:SetPoint("BOTTOMLEFT", 12, 12)]==] },
  { id = "NW157", file = "PlayerCodex/UI/NoteWindow.lua", desc = "Delete takes no click",
    old = [==[  frame.DeleteButton:SetScript("OnClick", delete)
]==], new = [==[]==] },
  { id = "NW158", file = "PlayerCodex/UI/NoteWindow.lua", desc = "Cancel 10 from the edge",
    old = [==[  frame.CancelButton:SetPoint("BOTTOMRIGHT", -12, 10)]==], new = [==[  frame.CancelButton:SetPoint("BOTTOMRIGHT", -10, 10)]==] },
  { id = "NW159", file = "PlayerCodex/UI/NoteWindow.lua", desc = "Cancel takes no click",
    old = [==[  frame.CancelButton:SetScript("OnClick", close)
]==], new = [==[]==] },
  { id = "NW160", file = "PlayerCodex/UI/NoteWindow.lua", desc = "Save 6 left of Cancel",
    old = [==["BOTTOMLEFT", -8, 0)]==], new = [==["BOTTOMLEFT", -6, 0)]==] },
  { id = "NW161", file = "PlayerCodex/UI/NoteWindow.lua", desc = "Save takes no click",
    old = [==[  frame.SaveButton:SetScript("OnClick", save)
]==], new = [==[]==] },
  { id = "NW162", file = "PlayerCodex/UI/NoteWindow.lua", desc = "the window is never placed",
    old = [==[  WindowPosition.Restore(frame, "NoteWindow", "CENTER") -- NOTE-014
  frame:Hide()]==], new = [==[  frame:Hide()]==] },
  { id = "NW163", file = "PlayerCodex/UI/NoteWindow.lua", desc = "the window is built shown",
    old = [==[  WindowPosition.Restore(frame, "NoteWindow", "CENTER") -- NOTE-014
  frame:Hide()]==], new = [==[  WindowPosition.Restore(frame, "NoteWindow", "CENTER") -- NOTE-014]==] },
  { id = "NW164", file = "PlayerCodex/UI/NoteWindow.lua", desc = "Open: an empty key opens",
    old = [==[ or type(key) ~= "string" or key == "" then return false end]==], new = [==[ or type(key) ~= "string" then return false end]==] },
  { id = "NW165", file = "PlayerCodex/UI/NoteWindow.lua", desc = "Open: a non-string key opens",
    old = [==[ or type(key) ~= "string" or key == "" then return false end]==], new = [==[ or key == "" then return false end]==] },
  { id = "NW166", file = "PlayerCodex/UI/NoteWindow.lua", desc = "Open: the key is not vetted",
    old = [==[  if not Guard.CanRead(key) or type(key)]==], new = [==[  if type(key)]==] },
  { id = "NW167", file = "PlayerCodex/UI/NoteWindow.lua", desc = "Open: a missing context is indexed",
    old = [==[  if type(context) ~= "table" then context = {} end
]==], new = [==[]==] },
  { id = "NW168", file = "PlayerCodex/UI/NoteWindow.lua", desc = "Open builds every time",
    old = [==[  if not frame then build() end]==], new = [==[  build()]==] },
  { id = "NW169", file = "PlayerCodex/UI/NoteWindow.lua", desc = "the same key reloads (asking when dirty)",
    old = [==[    if state.key == key then]==], new = [==[    if false then]==] },
  { id = "NW170", file = "PlayerCodex/UI/NoteWindow.lua", desc = "the same key is not raised",
    old = [==[      frame:Raise()
]==], new = [==[]==] },
  { id = "NW171", file = "PlayerCodex/UI/NoteWindow.lua", desc = "the same key does not focus the field",
    old = [==[      frame:Raise()
      field:SetFocus()]==], new = [==[      frame:Raise()]==] },
  { id = "NW172", file = "PlayerCodex/UI/NoteWindow.lua", desc = "unsaved changes are discarded without asking",
    old = [==[    if dirty() then]==], new = [==[    if false then]==] },
  { id = "NW173", file = "PlayerCodex/UI/NoteWindow.lua", desc = "the discard question keeps the focus",
    old = [==[    if dirty() then
      field:ClearFocus()]==], new = [==[    if dirty() then]==] },
  { id = "NW174", file = "PlayerCodex/UI/NoteWindow.lua", desc = "the Discard popup names the key",
    old = [==[      Dialogs.ConfirmDiscard(state.name, function()]==], new = [==[      Dialogs.ConfirmDiscard(state.key, function()]==] },
  { id = "NW175", file = "PlayerCodex/UI/NoteWindow.lua", desc = "Discard opens nothing",
    old = [==[function() show(key, context) end)]==], new = [==[function() end)]==] },
  { id = "NW176", file = "PlayerCodex/UI/NoteWindow.lua", desc = "a pending question reports the key open",
    old = [==[      return false
    end
  end]==], new = [==[      return true
    end
  end]==] },
  { id = "NW177", file = "PlayerCodex/UI/NoteWindow.lua", desc = "Open reports a shown key as not open",
    old = [==[  show(key, context)
  return true]==], new = [==[  show(key, context)
  return false]==] },
  { id = "NW178", file = "PlayerCodex/PlayerCodex_Mainline.toc", desc = "the TOC loads NoteWindow before Dialogs (re-anchored TASK-030)",
    old = [==[UI\Dialogs.lua
UI\WindowPosition.lua
UI\Hairline.lua
UI\NoteWindow.lua]==], new = [==[UI\WindowPosition.lua
UI\Hairline.lua
UI\NoteWindow.lua
UI\Dialogs.lua]==] },
  { id = "LW143", file = "PlayerCodex/PlayerCodex_Mainline.toc", desc = "the TOC loads NoteWindow before WindowPosition (re-anchored TASK-030)",
    old = [==[UI\WindowPosition.lua
UI\Hairline.lua
UI\NoteWindow.lua]==], new = [==[UI\Hairline.lua
UI\NoteWindow.lua
UI\WindowPosition.lua]==] },

  { id = "NW179", file = "PlayerCodex/UI/NoteWindow.lua", desc = "the header name centred",
    old = [==[  frame.Name:SetJustifyH("LEFT")]==], new = [==[  frame.Name:SetJustifyH("CENTER")]==] },
  { id = "NW180", file = "PlayerCodex/UI/NoteWindow.lua", desc = "the details line centred",
    old = [==[  frame.Details:SetJustifyH("LEFT")]==], new = [==[  frame.Details:SetJustifyH("CENTER")]==] },
  { id = "NW181", file = "PlayerCodex/UI/NoteWindow.lua", desc = "the counter left-aligned",
    old = [==[  frame.Counter:SetJustifyH("RIGHT")]==], new = [==[  frame.Counter:SetJustifyH("LEFT")]==] },
  { id = "NW182", file = "PlayerCodex/UI/NoteWindow.lua", desc = "the placeholder 4 in from the caret",
    old = [==[  frame.Placeholder:SetPoint("TOPLEFT", 0, 0)]==], new = [==[  frame.Placeholder:SetPoint("TOPLEFT", 4, 0)]==] },
  { id = "NW183", file = "PlayerCodex/UI/NoteWindow.lua", desc = "the placeholder centred",
    old = [==[  frame.Placeholder:SetJustifyH("LEFT")]==], new = [==[  frame.Placeholder:SetJustifyH("CENTER")]==] },
  { id = "NW184", file = "PlayerCodex/UI/NoteWindow.lua", desc = "the placeholder in the disabled font",
    old = [==[field:CreateFontString(nil, "OVERLAY", "GameFontHighlight")]==], new = [==[field:CreateFontString(nil, "OVERLAY", "GameFontDisable")]==] },
  { id = "NW185", file = "PlayerCodex/UI/NoteWindow.lua", desc = "the details line runs to 4 from the edge",
    old = [==[  frame.Details:SetPoint("RIGHT", -14, 0)]==], new = [==[  frame.Details:SetPoint("RIGHT", -4, 0)]==] },
  { id = "NW186", file = "PlayerCodex/UI/NoteWindow.lua", desc = "the placeholder stops 4 short of the field's right edge",
    old = [==[  frame.Placeholder:SetPoint("RIGHT", 0, 0)]==], new = [==[  frame.Placeholder:SetPoint("RIGHT", -4, 0)]==] },
  { id = "NW187", file = "PlayerCodex/UI/NoteWindow.lua", desc = "the counter's limit is a literal 1000, not Store's",
    old = [==[("%d / %d"):format(n, Store.MAX_COMMENT)]==], new = [==[("%d / %d"):format(n, 1000)]==] },
  { id = "NW188", file = "PlayerCodex/UI/NoteWindow.lua", desc = "the field's limit is a literal 1000, not Store's",
    old = [==[  editBox:SetMaxLetters(Store.MAX_COMMENT + escapedPipes(text))]==], new = [==[  editBox:SetMaxLetters(1000 + escapedPipes(text))]==] },

  { id = "DL01", file = "PlayerCodex/UI/Dialogs.lua", desc = "accept: data is not checked",
    old = [==[  if type(data) == "table" and type(data.confirm) == "function" then data.confirm() end]==], new = [==[  data.confirm()]==] },
  { id = "DL02", file = "PlayerCodex/UI/Dialogs.lua", desc = "accept: confirm is not checked",
    old = [==[  if type(data) == "table" and type(data.confirm) == "function" then data.confirm() end]==],
    new = [==[  if type(data) == "table" then data.confirm() end]==] },
  { id = "DL03", file = "PlayerCodex/UI/Dialogs.lua", desc = "the popups are defined again on every show",
    old = [==[  if defined then return end
]==], new = [==[]==] },
  { id = "DL04", file = "PlayerCodex/UI/Dialogs.lua", desc = "the popups are never marked defined",
    old = [==[  defined = true
]==], new = [==[]==] },
  { id = "DL05", file = "PlayerCodex/UI/Dialogs.lua", desc = "the Delete popup has its own text (the message is not shown as it is)",
    old = [==[    text = "",
    button1 = L["Delete"],]==], new = [==[    text = "Delete?",
    button1 = L["Delete"],]==] },
  { id = "DL06", file = "PlayerCodex/UI/Dialogs.lua", desc = "Delete's confirm reads Cancel",
    old = [==[    button1 = L["Delete"],]==], new = [==[    button1 = L["Cancel"],]==] },
  { id = "DL07", file = "PlayerCodex/UI/Dialogs.lua", desc = "Delete's second button reads Delete",
    old = [==[    button1 = L["Delete"],
    button2 = L["Cancel"],]==], new = [==[    button1 = L["Delete"],
    button2 = L["Delete"],]==] },
  { id = "DL08", file = "PlayerCodex/UI/Dialogs.lua", desc = "the Delete popup has no OnAccept",
    old = [==[    button1 = L["Delete"],
    button2 = L["Cancel"],
    OnAccept = accept,]==], new = [==[    button1 = L["Delete"],
    button2 = L["Cancel"],]==] },
  { id = "DL09", file = "PlayerCodex/UI/Dialogs.lua", desc = "the Delete popup stays on Esc",
    old = [==[    hideOnEscape = true,
    whileDead = true,
  }
  StaticPopupDialogs.PLAYERCODEX_DISCARD_CHANGES]==], new = [==[    hideOnEscape = false,
    whileDead = true,
  }
  StaticPopupDialogs.PLAYERCODEX_DISCARD_CHANGES]==] },
  { id = "DL10", file = "PlayerCodex/UI/Dialogs.lua", desc = "the Delete popup is refused while dead",
    old = [==[    whileDead = true,
  }
  StaticPopupDialogs.PLAYERCODEX_DISCARD_CHANGES]==], new = [==[    whileDead = false,
  }
  StaticPopupDialogs.PLAYERCODEX_DISCARD_CHANGES]==] },
  { id = "DL11", file = "PlayerCodex/UI/Dialogs.lua", desc = "the Discard popup has its own text",
    old = [==[    text = "",
    button1 = L["Discard"],]==], new = [==[    text = "Discard?",
    button1 = L["Discard"],]==] },
  { id = "DL12", file = "PlayerCodex/UI/Dialogs.lua", desc = "Discard's confirm reads Keep editing",
    old = [==[    button1 = L["Discard"],]==], new = [==[    button1 = L["Keep editing"],]==] },
  { id = "DL13", file = "PlayerCodex/UI/Dialogs.lua", desc = "Discard's second button reads Cancel",
    old = [==[    button2 = L["Keep editing"],]==], new = [==[    button2 = L["Cancel"],]==] },
  { id = "DL14", file = "PlayerCodex/UI/Dialogs.lua", desc = "the Discard popup has no OnAccept",
    old = [==[    button2 = L["Keep editing"],
    OnAccept = accept,]==], new = [==[    button2 = L["Keep editing"],]==] },
  { id = "DL15", file = "PlayerCodex/UI/Dialogs.lua", desc = "the Discard popup stays on Esc",
    old = [==[    hideOnEscape = true,
    whileDead = true,
  }
  defined = true]==], new = [==[    hideOnEscape = false,
    whileDead = true,
  }
  defined = true]==] },
  { id = "DL16", file = "PlayerCodex/UI/Dialogs.lua", desc = "the Discard popup is refused while dead",
    old = [==[    whileDead = true,
  }
  defined = true]==], new = [==[    whileDead = false,
  }
  defined = true]==] },
  { id = "DL17", file = "PlayerCodex/UI/Dialogs.lua", desc = "shownName: the name is not vetted",
    old = [==[  if Guard.CanRead(name) and type(name) == "string" then]==], new = [==[  if type(name) == "string" then]==] },
  { id = "DL18", file = "PlayerCodex/UI/Dialogs.lua", desc = "shownName: a non-string name is escaped",
    old = [==[  if Guard.CanRead(name) and type(name) == "string" then]==], new = [==[  if Guard.CanRead(name) then]==] },
  { id = "DL19", file = "PlayerCodex/UI/Dialogs.lua", desc = "shownName: the name is not escaped",
    old = [==[then return Format.Escape(name) end]==], new = [==[then return name end]==] },
  { id = "DL20", file = "PlayerCodex/UI/Dialogs.lua", desc = "shownName: another word than unknown",
    old = [==[  return L["unknown"]
end]==], new = [==[  return "?"
end]==] },
  { id = "DL21", file = "PlayerCodex/UI/Dialogs.lua", desc = "the callback is passed as the data itself",
    old = [==[{ confirm = onConfirm }]==], new = [==[onConfirm]==] },
  { id = "DL22", file = "PlayerCodex/UI/Dialogs.lua", desc = "shown is inverted",
    old = [==[{ confirm = onConfirm }) ~= nil]==], new = [==[{ confirm = onConfirm }) == nil]==] },
  { id = "DL23", file = "PlayerCodex/UI/Dialogs.lua", desc = "the Delete message is not localized",
    old = [==[Locale.format("Delete your note on %s?", shownName(name))]==], new = [==[("Delete your note on %s?"):format(shownName(name))]==] },
  { id = "DL24", file = "PlayerCodex/UI/Dialogs.lua", desc = "the Discard message is not localized",
    old = [==[Locale.format("Discard your unsaved changes to %s?", shownName(name))]==], new = [==[("Discard your unsaved changes to %s?"):format(shownName(name))]==] },
  { id = "DL25", file = "PlayerCodex/UI/Dialogs.lua", desc = "ConfirmDelete shows the Discard popup",
    old = [==[  return show("PLAYERCODEX_DELETE_NOTE",]==], new = [==[  return show("PLAYERCODEX_DISCARD_CHANGES",]==] },

  { id = "FM98", file = "PlayerCodex/Core/Format.lua", desc = "Unescape returns the text as it is",
    old = [==[  return (text:gsub("||", "|"))]==], new = [==[  return text]==] },
  { id = "FM99", file = "PlayerCodex/Core/Format.lua", desc = "Unescape drops every pipe",
    old = [==[  return (text:gsub("||", "|"))]==], new = [==[  return (text:gsub("|", ""))]==] },
  { id = "FM100", file = "PlayerCodex/Core/Format.lua", desc = "Unescape indexes a non-string",
    old = [==[function Format.Unescape(text)
  if type(text) ~= "string" then return nil end]==], new = [==[function Format.Unescape(text)]==] },

  { id = "F42", file = "spec/helpers/ui.lua", desc = "capLetters: keeps one letter too few",
    old = [==[      if count > n then return s:sub(1, i - 1) end]==], new = [==[      if count >= n then return s:sub(1, i - 1) end]==] },
  { id = "F43", file = "spec/helpers/ui.lua", desc = "capLetters: counts bytes",
    old = [==[    if b < 128 or b > 191 then
      count = count + 1]==], new = [==[    if true then
      count = count + 1]==] },
  { id = "F44", file = "spec/helpers/ui.lua", desc = "capLetters: a 0 limit refuses everything",
    old = [==[  if not n or n <= 0 then return s end]==], new = [==[  if not n then return s end]==] },
  { id = "F45", file = "spec/helpers/ui.lua", desc = "letters: counts bytes",
    old = [==[  return select(2, (s or ""):gsub("[^\128-\191]", ""))]==], new = [==[  return #(s or "")]==] },
  { id = "F46", file = "spec/helpers/ui.lua", desc = "Insert ignores the letter limit",
    old = [==[  self.text = ui.capLetters((self.text or "") .. t, self.maxLetters)]==], new = [==[  self.text = (self.text or "") .. t]==] },
  { id = "F47", file = "spec/helpers/ui.lua", desc = "Insert reports no change",
    old = [==[  self.text = ui.capLetters((self.text or "") .. t, self.maxLetters)
  run(self, "OnTextChanged", false)]==], new = [==[  self.text = ui.capLetters((self.text or "") .. t, self.maxLetters)]==] },
  { id = "F48", file = "spec/helpers/ui.lua", desc = "SetFocus leaves another box focused",
    old = [==[    if w.focused then
      w.focused = false]==], new = [==[    if false then
      w.focused = false]==] },
  { id = "F49", file = "spec/helpers/ui.lua", desc = "typing ignores the letter limit",
    old = [==[    box.text = ui.capLetters(s, box.maxLetters)]==], new = [==[    box.text = s]==] },
  { id = "F50", file = "spec/helpers/ui.lua", desc = "SetDesaturated(true) desaturates half way",
    old = [==[function W:SetDesaturated(v) self.desaturation = v and 1 or 0 end]==], new = [==[function W:SetDesaturated(v) self.desaturation = v and 0.5 or 0 end]==] },
  { id = "F51", file = "spec/helpers/ui.lua", desc = "IsDesaturated only when fully grey",
    old = [==[function W:IsDesaturated() return (self.desaturation or 0) > 0 end]==], new = [==[function W:IsDesaturated() return (self.desaturation or 0) >= 1 end]==] },
  { id = "F52", file = "spec/helpers/ui.lua", desc = "GetTextWidth is 0",
    old = [==[  return fs and fs:GetStringWidth() or 0]==], new = [==[  return 0]==] },
  { id = "F53", file = "spec/helpers/ui.lua", desc = "FitToText adds no padding",
    old = [==[self:GetTextWidth() + (self.fitTextWidthPadding or 0)]==], new = [==[self:GetTextWidth()]==] },
  { id = "F54", file = "spec/helpers/ui.lua", desc = "UIPanelButtonTemplate never shrinks",
    old = [==[    w.fitTextCanWidthDecrease, w.fitTextWidthPadding = true, 40]==], new = [==[    w.fitTextCanWidthDecrease, w.fitTextWidthPadding = false, 40]==] },
  { id = "F55", file = "spec/helpers/ui.lua", desc = "UIPanelCloseButton hides its parent in combat too",
    old = [==[    w.scripts.OnClick = function(self) fake.hideUIPanel(self:GetParent()) end]==], new = [==[    w.scripts.OnClick = function(self) self:GetParent():Hide() end]==] },
  { id = "F56", file = "spec/helpers/ui.lua", desc = "HideUIPanel never refuses",
    old = [==[    if combat then fake.blocked = fake.blocked + 1; return end]==], new = [==[]==] },
  { id = "F57", file = "spec/helpers/ui.lua", desc = "PortraitFrameTemplate's close button has no name",
    old = [==[fake.newFrame("Button", w.name and (w.name .. "CloseButton"), w, "UIPanelCloseButton")]==], new = [==[fake.newFrame("Button", nil, w, "UIPanelCloseButton")]==] },
  { id = "F58", file = "spec/helpers/ui.lua", desc = "PortraitFrameTemplate:SetTitle does nothing",
    old = [==[  function w:SetTitle(title) self:GetTitleText():SetText(title) end]==], new = [==[  function w:SetTitle(title) end]==] },
  { id = "F59", file = "spec/helpers/ui.lua", desc = "Enter inserts a newline into a single-line box",
    old = [==[      if editBox:IsMultiLine() then w:Insert("\n") end]==], new = [==[      w:Insert("\n")]==] },
  { id = "F60", file = "spec/helpers/ui.lua", desc = "Escape keeps the template box's focus",
    old = [==[    add("OnEscapePressed", function() w:ClearFocus() end)
]==], new = [==[]==] },
  { id = "F61", file = "spec/helpers/ui.lua", desc = "RegisterCallback is not checked under strict_safe",
    old = [==[    fake.requireWrapped(where .. ":RegisterCallback(" .. tostring(event) .. ")", fn)
]==], new = [==[]==] },
  { id = "F62", file = "spec/helpers/ui.lua", desc = "an owner can register twice",
    old = [==[      if list[i].owner == owner then table.remove(list, i) end]==], new = [==[]==] },
  { id = "F63", file = "spec/helpers/ui.lua", desc = "a failing callback escapes TriggerEvent",
    old = [==[    for _, e in ipairs(snapshot) do fake.securecall(e.fn, e.owner, ...) end]==], new = [==[    for _, e in ipairs(snapshot) do e.fn(e.owner, ...) end]==] },
  { id = "F64", file = "spec/helpers/ui.lua", desc = "HasScrollableExtent at exactly the height",
    old = [==[      return (lines + 1) * ui.LINE_HEIGHT > self:GetHeight()]==], new = [==[      return (lines + 1) * ui.LINE_HEIGHT >= self:GetHeight()]==] },
  { id = "F65", file = "spec/helpers/ui.lua", desc = "OnTextChanged never says the player typed",
    old = [==[w:TriggerEvent("OnTextChanged", self, userChanged) end]==], new = [==[w:TriggerEvent("OnTextChanged", self, false) end]==] },
  { id = "F66", file = "spec/helpers/ui.lua", desc = "a scroll bar binds to a second box",
    old = [==[      if scrollBar.registeredScrollBox and scrollBar.registeredScrollBox ~= scrollBox then]==], new = [==[      if false then]==] },
  { id = "F67", file = "spec/helpers/ui.lua", desc = "Escape skips a focused edit box",
    old = [==[    if box then
      run(box, "OnEscapePressed")
      return "editbox"
    end
]==], new = [==[]==] },
  { id = "F68", file = "spec/helpers/ui.lua", desc = "Escape skips the popups",
    old = [==[    if fake.escapePopups() then return "dialog" end
]==], new = [==[]==] },
  { id = "F69", file = "spec/helpers/ui.lua", desc = "Escape counts a hidden special frame as closed",
    old = [==[      if f and f:IsShown() then]==], new = [==[      if f then]==] },
  { id = "F70", file = "spec/helpers/ui.lua", desc = "drag does not move the frame",
    old = [==[    if w.moving then w.moveBy = { dx, dy } end]==], new = [==[]==] },
  { id = "F71", file = "spec/helpers/ui.lua", desc = "a hidden button takes clicks",
    old = [==[    if w.enabled == false or not w:IsVisible() then return end]==], new = [==[    if w.enabled == false then return end]==] },
  { id = "F72", file = "spec/helpers/apis.lua", desc = "StaticPopup_Show returns nil for an undefined dialog",
    old = [==[    if dialog == nil then error("Dialog " .. tostring(which) .. " does not exist.", 2) end]==], new = [==[    if dialog == nil then return nil end]==] },
  { id = "F73", file = "spec/helpers/apis.lua", desc = "a dead player gets every popup",
    old = [==[    if fake.dead and not dialog.whileDead then]==], new = [==[    if false then]==] },
  { id = "F74", file = "spec/helpers/apis.lua", desc = "a popup of the same kind is not replaced",
    old = [==[      if shown.shown and shown.which == which then cancelAndHide(shown, "override") end]==], new = [==[]==] },
  { id = "F75", file = "spec/helpers/apis.lua", desc = "an empty text is formatted",
    old = [==[      text = dialog.text == "" and text1 or dialog.text:format(text1, text2),]==], new = [==[      text = dialog.text:format(text1, text2),]==] },
  { id = "F76", file = "spec/helpers/apis.lua", desc = "OnAccept's result never keeps the popup open",
    old = [==[      if dialog.OnAccept then hide = not dialog.OnAccept(popup, popup.data, popup.data2) end]==],
    new = [==[      if dialog.OnAccept then dialog.OnAccept(popup, popup.data, popup.data2) end]==] },
  { id = "F77", file = "spec/helpers/apis.lua", desc = "a closed popup takes clicks",
    old = [==[    if not popup.shown then return end]==], new = [==[]==] },
  { id = "F78", file = "spec/helpers/apis.lua", desc = "a failing button handler escapes",
    old = [==[  function fake.clickPopup(popup, index) securecall(onClick, popup, index) end]==], new = [==[  function fake.clickPopup(popup, index) onClick(popup, index) end]==] },
  { id = "F79", file = "spec/helpers/apis.lua", desc = "Esc closes a popup without hideOnEscape",
    old = [==[      if popup.shown and popup.hideOnEscape then]==], new = [==[      if popup.shown then]==] },
  { id = "F80", file = "spec/helpers/apis.lua", desc = "Esc cancels with another reason",
    old = [==[          dialog.OnCancel(popup, popup.data, "clicked")]==], new = [==[          dialog.OnCancel(popup, popup.data, "escape")]==] },
  { id = "F81", file = "spec/helpers/apis.lua", desc = "a replaced popup is not cancelled",
    old = [==[    if dialog and dialog.OnCancel then dialog.OnCancel(popup, popup.data, reason) end]==], new = [==[]==] },
  { id = "F82", file = "spec/helpers/apis.lua", desc = "a refused popup is not cancelled",
    old = [==[      if dialog.OnCancel then dialog.OnCancel(nil, data) end]==], new = [==[]==] },
  -- TASK-007 executor probes that SURVIVED the first spec set (killed by NK9 and NP7).
  { id = "NW189", file = "PlayerCodex/UI/NoteWindow.lua", desc = "unsaved changes compare the box's escaped text with the stored comment",
    old = [==[  return selected ~= state.status or typed() ~= state.comment]==], new = [==[  return selected ~= state.status or field:GetText() ~= state.comment]==] },
  { id = "NW190", file = "PlayerCodex/UI/WindowPosition.lua", desc = "the saved relative point is the point",
    old = [==[  w[key] = { point = point, relativePoint = relativePoint, x = x, y = y }]==], new = [==[  w[key] = { point = point, relativePoint = point, x = x, y = y }]==] },
  -- TASK-007 executor probes that SURVIVED (killed by DG14, HF30, HF31, HF32, HF33).
  { id = "DL26", file = "PlayerCodex/UI/Dialogs.lua", desc = "the confirm data is shared between popups (a Delete confirm runs the Discard callback)",
    old = [==[local function show(which, text, onConfirm)]==], new = [==[local shared = {}
local function show(which, text, onConfirm)
  shared.confirm = onConfirm
  define()
  return StaticPopup_Show(which, text, nil, shared) ~= nil
end
local function unused(which, text, onConfirm)]==] },
  { id = "F83", file = "spec/helpers/apis.lua", desc = "a popup's text drops its second argument",
    old = [==[dialog.text:format(text1, text2)]==], new = [==[dialog.text:format(text1)]==] },
  { id = "F84", file = "spec/helpers/ui.lua", desc = "capLetters counts the last continuation byte (0xBF) as a letter",
    old = [==[    if b < 128 or b > 191 then]==], new = [==[    if b < 128 or b >= 191 then]==] },
  { id = "F85", file = "spec/helpers/ui.lua", desc = "Escape reaches a focused edit box in a hidden frame",
    old = [==[w.kind == "EditBox" and w.focused and w:IsVisible()]==], new = [==[w.kind == "EditBox" and w.focused]==] },
  { id = "F86", file = "spec/helpers/apis.lua", desc = "Esc cancels the popups oldest first",
    old = [==[    for i = #fake.popups, 1, -1 do]==], new = [==[    for i = 1, #fake.popups do]==] },
  -- TASK-007 validation (test-quality review, iteration 1): the four survivors of its fresh
  -- mutants. NW191-NW197 are unpinned behaviour (specs added: NK10-NK14, NV6, NV7, NP2/NP7);
  -- NW198-NW203 guard the fix for the escaped-length defect (NC10-NC15); F87-F92 prove the
  -- fakes' new move-at-stop and SetText-cap behaviour (HF23, HF34, HF36-HF38).
  { id = "NW191", file = "PlayerCodex/UI/NoteWindow.lua", desc = "a new note's changes are not unsaved changes",
    old = [==[    if dirty() then]==], new = [==[    if state.exists and dirty() then]==] },
  { id = "NW192", file = "PlayerCodex/UI/NoteWindow.lua", desc = "Save flattens new lines to spaces",
    old = [==[status = selected, comment = typed() }]==], new = [==[status = selected, comment = (typed():gsub("\n", " ")) }]==] },
  { id = "NW193", file = "PlayerCodex/UI/NoteWindow.lua", desc = "Save strips leading whitespace",
    old = [==[status = selected, comment = typed() }]==], new = [==[status = selected, comment = (typed():gsub("^%s+", "")) }]==] },
  { id = "NW194", file = "PlayerCodex/UI/NoteWindow.lua", desc = "Save strips a trailing new line",
    old = [==[status = selected, comment = typed() }]==], new = [==[status = selected, comment = (typed():gsub("\n$", "")) }]==] },
  { id = "NW195", file = "PlayerCodex/UI/NoteWindow.lua", desc = "the typed comment is trimmed of trailing whitespace",
    old = [==[  return Format.Unescape(field:GetText())]==], new = [==[  return (Format.Unescape(field:GetText()):gsub("%s+$", ""))]==] },
  { id = "NW196", file = "PlayerCodex/UI/NoteWindow.lua", desc = "the unsaved-changes baseline flattens a stored comment's new lines",
    old = [==[comment = note and note.comment or "",]==], new = [==[comment = note and note.comment and (note.comment:gsub("\n", " ")) or "",]==] },
  { id = "NW197", file = "PlayerCodex/UI/NoteWindow.lua", desc = "the position is saved before the move stops",
    old = [==[    self:StopMovingOrSizing()
    WindowPosition.Save(frame, "NoteWindow") -- NOTE-014]==], new = [==[    WindowPosition.Save(frame, "NoteWindow") -- NOTE-014
    self:StopMovingOrSizing()]==] },
  { id = "NW198", file = "PlayerCodex/UI/NoteWindow.lua", desc = "the box's limit ignores the doubled pipes",
    old = [==[  editBox:SetMaxLetters(Store.MAX_COMMENT + escapedPipes(text))]==], new = [==[  editBox:SetMaxLetters(Store.MAX_COMMENT)]==] },
  { id = "NW199", file = "PlayerCodex/UI/NoteWindow.lua", desc = "the counter counts the box's escaped letters",
    old = [==[  local n = letters and letters - escapedPipes(editBox:GetText()) or 0]==], new = [==[  local n = letters or 0]==] },
  { id = "NW200", file = "PlayerCodex/UI/NoteWindow.lua", desc = "the box's limit never falls back once raised",
    old = [==[  editBox:SetMaxLetters(Store.MAX_COMMENT + escapedPipes(text))]==], new = [==[  editBox:SetMaxLetters(math.max(editBox:GetMaxLetters(), Store.MAX_COMMENT + escapedPipes(text)))]==] },
  { id = "NW201", file = "PlayerCodex/UI/NoteWindow.lua", desc = "opening raises the box's limit after setting the text",
    old = [==[  fit(text)
  field:SetText(text)]==], new = [==[  field:SetText(text)
  fit(text)]==] },
  { id = "NW202", file = "PlayerCodex/UI/NoteWindow.lua", desc = "typing does not refit the box's limit",
    old = [==[  fit(field:GetText())
  updateCounter()]==], new = [==[  updateCounter()]==] },
  { id = "NW203", file = "PlayerCodex/UI/NoteWindow.lua", desc = "every pipe, not every doubled pair, is taken for escaping",
    old = [==[(text or ""):gsub("||", "")]==], new = [==[(text or ""):gsub("|", "")]==] },
  -- Fresh mutants of the second validation review (NC16/NC17: stored comments at the limit).
  { id = "NW204", file = "PlayerCodex/UI/NoteWindow.lua", desc = "opening sizes the box's limit from the raw comment, not the escaped text",
    old = [==[  local text = Format.Escape(state.comment)
  fit(text)]==], new = [==[  local text = Format.Escape(state.comment)
  fit(state.comment)]==] },
  { id = "NW205", file = "PlayerCodex/UI/NoteWindow.lua", desc = "opening sizes the box's limit from the text the box held before",
    old = [==[  local text = Format.Escape(state.comment)
  fit(text)]==], new = [==[  local text = Format.Escape(state.comment)
  fit(field:GetText())]==] },
  { id = "F87", file = "spec/helpers/ui.lua", desc = "StopMovingOrSizing does not commit the move",
    old = [==[  if by and p then p[4], p[5] = p[4] + by[1], p[5] + by[2] end]==], new = [==[]==] },
  { id = "F88", file = "spec/helpers/ui.lua", desc = "a drag moves a frame that never started moving",
    old = [==[    if w.moving then w.moveBy = { dx, dy } end]==], new = [==[    w.moveBy = { dx, dy }]==] },
  { id = "F89", file = "spec/helpers/ui.lua", desc = "a committed move is applied again at the next stop",
    old = [==[  self.moveBy, self.moving = nil, false]==], new = [==[  self.moving = false]==] },
  { id = "F90", file = "spec/helpers/ui.lua", desc = "the move commits swapped",
    old = [==[p[4], p[5] = p[4] + by[1], p[5] + by[2] end]==], new = [==[p[4], p[5] = p[4] + by[2], p[5] + by[1] end]==] },
  { id = "F91", file = "spec/helpers/ui.lua", desc = "StopMovingOrSizing leaves the frame moving",
    old = [==[  self.moveBy, self.moving = nil, false]==], new = [==[  self.moveBy = nil]==] },
  { id = "F92", file = "spec/helpers/ui.lua", desc = "an edit box's SetText keeps every letter",
    old = [==[  if self.kind == "EditBox" then t = ui.capLetters(t, self.maxLetters) end]==], new = [==[]==] },
  -- TASK-012: Tooltip (UT01-UT37, UT52, UT53, UT55, UT56; UT62 from a fresh probe), the fakes
  -- it changes (UT38-UT44, UT47-UT51, UT57-UT61). UT45, UT46 and UT54 are not used: CH83, CH84
  -- and CH70 cover the same lines.
  { id = "UT01", file = "PlayerCodex/Integrations/Tooltip.lua", desc = "no lock check: the unit is read while restricted",
    old = [==[  if Guard.IsChatLocked() then return end
]==], new = [==[]==] },
  { id = "UT02", file = "PlayerCodex/Integrations/Tooltip.lua", desc = "SAFE-009 probe: the lock check below the first GetUnit call",
    old = [==[  if Guard.IsChatLocked() then return end
  if not Store.Setting("tooltipNotes") then return end
  if type(tooltip.GetUnit) ~= "function" then return end
  local _, unit = tooltip:GetUnit()
]==], new = [==[  if not Store.Setting("tooltipNotes") then return end
  if type(tooltip.GetUnit) ~= "function" then return end
  local _, unit = tooltip:GetUnit()
  if Guard.IsChatLocked() then return end
]==] },
  { id = "UT03", file = "PlayerCodex/Integrations/Tooltip.lua", desc = "SAFE-009 probe: the lock check below the first argument read (tooltip.GetUnit)",
    old = [==[  if Guard.IsChatLocked() then return end
  if not Store.Setting("tooltipNotes") then return end
  if type(tooltip.GetUnit) ~= "function" then return end
]==], new = [==[  if not Store.Setting("tooltipNotes") then return end
  if type(tooltip.GetUnit) ~= "function" then return end
  if Guard.IsChatLocked() then return end
]==] },
  { id = "UT04", file = "PlayerCodex/Integrations/Tooltip.lua", desc = "the lock check inverted",
    old = [==[  if Guard.IsChatLocked() then return end]==], new = [==[  if not Guard.IsChatLocked() then return end]==] },
  { id = "UT05", file = "PlayerCodex/Integrations/Tooltip.lua", desc = "tooltip notes off is ignored",
    old = [==[  if not Store.Setting("tooltipNotes") then return end
]==], new = [==[]==] },
  { id = "UT06", file = "PlayerCodex/Integrations/Tooltip.lua", desc = "the setting is checked after the unit is read",
    old = [==[  if not Store.Setting("tooltipNotes") then return end
  if type(tooltip.GetUnit) ~= "function" then return end
  local _, unit = tooltip:GetUnit()
]==], new = [==[  if type(tooltip.GetUnit) ~= "function" then return end
  local _, unit = tooltip:GetUnit()
  if not Store.Setting("tooltipNotes") then return end
]==] },
  { id = "UT07", file = "PlayerCodex/Integrations/Tooltip.lua", desc = "a tooltip without GetUnit is called anyway (raises)",
    old = [==[  if type(tooltip.GetUnit) ~= "function" then return end
]==], new = [==[]==] },
  { id = "UT08", file = "PlayerCodex/Integrations/Tooltip.lua", desc = "the unit token is not vetted",
    old = [==[  if not Guard.CanRead(unit) then return end
]==], new = [==[]==] },
  { id = "UT09", file = "PlayerCodex/Integrations/Tooltip.lua", desc = "the player flag is not vetted",
    old = [==[  if not Guard.CanRead(isPlayer) or isPlayer ~= true then return end]==],
    new = [==[  if isPlayer ~= true then return end]==] },
  { id = "UT10", file = "PlayerCodex/Integrations/Tooltip.lua", desc = "NPCs pass (no player check)",
    old = [==[  if not Guard.CanRead(isPlayer) or isPlayer ~= true then return end]==],
    new = [==[  if not Guard.CanRead(isPlayer) then return end]==] },
  { id = "UT11", file = "PlayerCodex/Integrations/Tooltip.lua", desc = "the name is not vetted",
    old = [==[  if not Guard.CanRead(name) or not Guard.CanRead(second) then return end]==],
    new = [==[  if not Guard.CanRead(second) then return end]==] },
  { id = "UT12", file = "PlayerCodex/Integrations/Tooltip.lua", desc = "the surname or realm is not vetted",
    old = [==[  if not Guard.CanRead(name) or not Guard.CanRead(second) then return end]==],
    new = [==[  if not Guard.CanRead(name) then return end]==] },
  { id = "UT13", file = "PlayerCodex/Integrations/Tooltip.lua", desc = "the key drops the surname or realm",
    old = [==[  local key = Names.FromParts(name, second)]==], new = [==[  local key = Names.FromParts(name)]==] },
  { id = "UT14", file = "PlayerCodex/Integrations/Tooltip.lua", desc = "the note is looked up by the bare name, not the key",
    old = [==[  local note = Store.Get(key)]==], new = [==[  local note = Store.Get(name)]==] },
  { id = "UT15", file = "PlayerCodex/UI/NoteTooltip.lua", desc = "no gap line",
    old = [==[  NoteTooltip.AddGap(tip)
  tip:AddDoubleLine(]==], new = [==[  tip:AddDoubleLine(]==] },
  { id = "UT16", file = "PlayerCodex/UI/NoteTooltip.lua", desc = "the gap after the status line",
    old = [==[  NoteTooltip.AddGap(tip)
  tip:AddDoubleLine(left, source, r, g, b, ink.r, ink.g, ink.b)
]==], new = [==[  tip:AddDoubleLine(left, source, r, g, b, ink.r, ink.g, ink.b)
  NoteTooltip.AddGap(tip)
]==] },
  { id = "UT17", file = "PlayerCodex/UI/NoteTooltip.lua", desc = "status text in the icon fill hue (Two-Tone Status)",
    old = [==[  local r, g, b = Icons.TextColor(status)]==], new = [==[  local r, g, b = Icons.FillColor(status)]==] },
  { id = "UT20", file = "PlayerCodex/UI/NoteTooltip.lua", desc = "every status shows the neutral label",
    old = [==[  local left = Marker.TooltipLabel(status, ]==], new = [==[  local left = Marker.TooltipLabel("neutral", ]==] },
  { id = "UT22", file = "PlayerCodex/UI/NoteTooltip.lua", desc = "the source label in the status hue, not Source Ink",
    old = [==[left, source, r, g, b, ink.r, ink.g, ink.b)]==], new = [==[left, source, r, g, b, r, g, b)]==] },
  { id = "UT23", file = "PlayerCodex/UI/NoteTooltip.lua", desc = "no source label",
    old = [==[  tip:AddDoubleLine(left, source, r, g, b, ink.r, ink.g, ink.b)]==], new = [==[  tip:AddLine(left, r, g, b)]==] },
  { id = "UT24", file = "PlayerCodex/Integrations/Tooltip.lua", desc = "five comment lines",
    old = [==[local COMMENT_LINES = 4]==], new = [==[local COMMENT_LINES = 5]==] },
  { id = "UT25", file = "PlayerCodex/Integrations/Tooltip.lua", desc = "three comment lines",
    old = [==[local COMMENT_LINES = 4]==], new = [==[local COMMENT_LINES = 3]==] },
  { id = "UT26", file = "PlayerCodex/Integrations/Tooltip.lua", desc = "35 characters a line",
    old = [==[local COMMENT_WIDTH = 34]==], new = [==[local COMMENT_WIDTH = 35]==] },
  { id = "UT27", file = "PlayerCodex/Integrations/Tooltip.lua", desc = "33 characters a line",
    old = [==[local COMMENT_WIDTH = 34]==], new = [==[local COMMENT_WIDTH = 33]==] },
  { id = "UT28", file = "PlayerCodex/UI/NoteTooltip.lua", desc = "the comment is not escaped (|c, |H, |T run)",
    old = [==[  local comment = NoteTooltip.Comment(note.comment, lines, columns)]==], new = [==[  local comment = Format.Truncate(note.comment, lines, columns)]==] },
  { id = "UT29", file = "PlayerCodex/UI/NoteTooltip.lua", desc = "escaped before the cut (a pipe pair can be cut to |…)",
    old = [==[  local comment = NoteTooltip.Comment(note.comment, lines, columns)]==], new = [==[  local comment = NoteTooltip.Comment(Format.Escape(note.comment), lines, columns)]==] },
  { id = "UT33", file = "PlayerCodex/UI/NoteTooltip.lua", desc = "lines added before the comment is worked out (a failure leaves half a note)",
    old = [==[  local comment = NoteTooltip.Comment(note.comment, lines, columns)
  NoteTooltip.AddGap(tip)
  tip:AddDoubleLine(left, source, r, g, b, ink.r, ink.g, ink.b)
]==], new = [==[  NoteTooltip.AddGap(tip)
  tip:AddDoubleLine(left, source, r, g, b, ink.r, ink.g, ink.b)
  local comment = NoteTooltip.Comment(note.comment, lines, columns)
]==] },
  { id = "UT34", file = "PlayerCodex/Integrations/Tooltip.lua", desc = "the post-call is registered unwrapped",
    old = [==[  TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Unit, postCall)]==],
    new = [==[  TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Unit, onUnitTooltip)]==] },
  { id = "UT35", file = "PlayerCodex/Integrations/Tooltip.lua", desc = "the post-call is registered for every tooltip type",
    old = [==[  TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Unit, postCall)]==],
    new = [==[  TooltipDataProcessor.AddTooltipPostCall(TooltipDataProcessor.AllTypes, postCall)]==] },
  { id = "UT36", file = "PlayerCodex/Integrations/Tooltip.lua", desc = "registered at file load, not through Init",
    old = [==[ns.Init.Register("Tooltip", function()
  TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Unit, postCall)
end)]==], new = [==[TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Unit, postCall)]==] },
  { id = "UT37", file = "PlayerCodex/Integrations/Tooltip.lua", desc = "a note is never shown",
    old = [==[  if note then ns.NoteTooltip.AddNoteBlock(tooltip, note, COMMENT_LINES, COMMENT_WIDTH) end]==], new = [==[  if note and false then ns.NoteTooltip.AddNoteBlock(tooltip, note, COMMENT_LINES, COMMENT_WIDTH) end]==] },
  { id = "UT38", file = "spec/helpers/ui.lua", desc = "fake SetUnit: post-calls run before Blizzard's lines",
    old = [==[    for _, text in ipairs(u.lines or {}) do self:AddLine(text) end
    fake.processTooltip(Unit, self, self.data)
]==], new = [==[    fake.processTooltip(Unit, self, self.data)
    for _, text in ipairs(u.lines or {}) do self:AddLine(text) end
]==] },
  { id = "UT39", file = "spec/helpers/ui.lua", desc = "fake SetUnit: shows before the post-calls",
    old = [==[    fake.processTooltip(Unit, self, self.data)
    self:Show()
]==], new = [==[    self:Show()
    fake.processTooltip(Unit, self, self.data)
]==] },
  { id = "UT40", file = "spec/helpers/ui.lua", desc = "fake SetUnit: keeps the old lines",
    old = [==[    self.lines = {}
    for _, text]==], new = [==[    for _, text]==] },
  { id = "UT41", file = "spec/helpers/ui.lua", desc = "fake SetUnit: an unknown unit leaves the tooltip shown",
    old = [==[    if not u then
      self:Hide()
      return false]==], new = [==[    if not u then
      return false]==] },
  { id = "UT42", file = "spec/helpers/ui.lua", desc = "fake GetUnit: answers for any primary data",
    old = [==[    if data and data.type == env.Enum.TooltipDataType.Unit then]==], new = [==[    if data then]==] },
  { id = "UT43", file = "spec/helpers/ui.lua", desc = "fake GetUnit: the token is the unit table's key, not UnitTokenFromGUID's",
    old = [==[      local unit = guid and env.UnitTokenFromGUID(guid)]==], new = [==[      local unit = guid and self.unit]==] },
  { id = "UT44", file = "spec/helpers/ui.lua", desc = "fake SetOwner: the old unit data stays",
    old = [==[    self.data = nil -- no primary tooltip data (GetUnit reads nothing)
]==], new = [==[]==] },
  { id = "UT47", file = "spec/helpers/apis.lua", desc = "fake unit APIs: a secret argument from the addon is accepted where only untainted code may pass one",
    old = [==[    if secret.is(v) then error(name .. ": a secret argument from tainted code", 3) end
]==], new = [==[]==] },
  { id = "UT48", file = "spec/helpers/apis.lua", desc = "fake UnitName: no surname or realm",
    old = [==[    return u.name, u.second]==], new = [==[    return u.name]==] },
  { id = "UT49", file = "spec/helpers/apis.lua", desc = "fake UnitTokenFromGUID: ignores the token override",
    old = [==[        if u.token == nil then return token end
        return u.token or nil]==], new = [==[        return token]==] },
  { id = "UT50", file = "spec/helpers/apis.lua", desc = "fake UnitIsPlayer: an unknown unit is a player",
    old = [==[    if not u then return false end]==], new = [==[    if not u then return true end]==] },
  { id = "UT51", file = "spec/helpers/apis.lua", desc = "fake UnitName: a secret unit gives a readable name",
    old = [==[    if secret.is(token) then return secret.new("string") end]==], new = [==[    if secret.is(token) then return "Thrall" end]==] },
  { id = "UT52", file = "PlayerCodex/Integrations/Tooltip.lua", desc = "the setting is read before the lock check (SAFE-009: the lock comes first)",
    old = [==[  if Guard.IsChatLocked() then return end
  if not Store.Setting("tooltipNotes") then return end
]==], new = [==[  if not Store.Setting("tooltipNotes") then return end
  if Guard.IsChatLocked() then return end
]==] },
  { id = "UT53", file = "PlayerCodex/Integrations/Tooltip.lua", desc = "the tooltipNotes setting is not the one read",
    old = [==[Store.Setting("tooltipNotes")]==], new = [==[Store.Setting("chatIcons")]==] },
  { id = "UT55", file = "PlayerCodex/Integrations/Tooltip.lua", desc = "SAFE-009 probe: an untrappable read of the argument (a truth test) before the lock check",
    old = [==[  if Guard.IsChatLocked() then return end
  if not Store.Setting]==], new = [==[  if not tooltip then return end
  if Guard.IsChatLocked() then return end
  if not Store.Setting]==] },
  { id = "UT56", file = "PlayerCodex/Integrations/Tooltip.lua", desc = "SAFE-009 probe: a closure wrapper reads the argument before the post-call runs",
    old = [==[local postCall = Guard.Safe(onUnitTooltip)]==], new = [==[local postCall = Guard.Safe(function(tooltip, ...) if tooltip == nil then return end return onUnitTooltip(tooltip, ...) end)]==] },
  { id = "UT57", file = "spec/helpers/apis.lua", desc = "fake UnitIsUnit: any two known units are the same",
    old = [==[    return ua.guid == ub.guid]==], new = [==[    return true]==] },
  { id = "UT58", file = "spec/helpers/apis.lua", desc = "fake UnitIsUnit: a restricted identity compares readably",
    old = [==[    if secret.is(ua.guid) or secret.is(ub.guid) then return secret.new("boolean") end
]==], new = [==[]==] },
  { id = "UT59", file = "spec/helpers/apis.lua", desc = "fake UnitLevel: nil, not 0, for no unit",
    old = [==[    return u and u.level or 0]==], new = [==[    return u and u.level]==] },
  { id = "UT60", file = "spec/helpers/apis.lua", desc = "fake UnitClass: answers the race",
    old = [==[    return unpacked(u and u.class)]==], new = [==[    return unpacked(u and u.race)]==] },
  { id = "UT61", file = "spec/helpers/apis.lua", desc = "fake GetGuildInfo: the record table, not its values",
    old = [==[    return unpacked(u and u.guild)]==], new = [==[    return u and u.guild]==] },
  { id = "UT62", file = "PlayerCodex/Integrations/Tooltip.lua", desc = "a nil tooltipNotes setting (store unbound) counts as on",
    old = [==[  if not Store.Setting("tooltipNotes") then return end]==], new = [==[  if Store.Setting("tooltipNotes") == false then return end]==] },
  -- TASK-009: Slash and the slash/print fakes (SL).
  { id = "SL01", file = "PlayerCodex/Integrations/Slash.lua", desc = "handle: msg is not vetted (SAFE-005)",
    old = [==[  if not Guard.CanRead(msg) or type(msg) ~= "string" then return help() end]==],
    new = [==[  if type(msg) ~= "string" then return help() end]==] },
  { id = "SL02", file = "PlayerCodex/Integrations/Slash.lua", desc = "handle: an unreadable msg gets silence, not the help",
    old = [==[  if not Guard.CanRead(msg) or type(msg) ~= "string" then return help() end]==],
    new = [==[  if not Guard.CanRead(msg) or type(msg) ~= "string" then return end]==] },
  { id = "SL03", file = "PlayerCodex/Integrations/Slash.lua", desc = "handle: the list opener is never called",
    old = [==[    if listOpener then return listOpener() end
]==], new = [==[]==] },
  { id = "SL04", file = "PlayerCodex/Integrations/Slash.lua", desc = "handle: no argument goes down the name path",
    old = [==[  if text == "" then
    if listOpener then return listOpener() end
    return help()
  end
]==], new = [==[]==] },
  { id = "SL05", file = "PlayerCodex/Integrations/Slash.lua", desc = "handle: the debug word is case-sensitive",
    old = [==[  if Util.fold(text) == DEBUG then return printReport() end]==],
    new = [==[  if text == DEBUG then return printReport() end]==] },
  { id = "SL06", file = "PlayerCodex/Integrations/Slash.lua", desc = "handle: no debug subcommand",
    old = [==[  if Util.fold(text) == DEBUG then return printReport() end
]==], new = [==[]==] },
  { id = "SL07", file = "PlayerCodex/Integrations/Slash.lua", desc = "handle: a name wins over the debug word",
    old = [==[  if Util.fold(text) == DEBUG then return printReport() end]==],
    new = [==[  if Util.fold(text) == DEBUG and Names.Key(text) == nil then return printReport() end]==] },
  { id = "SL08", file = "PlayerCodex/Integrations/Slash.lua", desc = "openNote: text that keys to nothing gets the full-name line",
    old = [==[  if key == nil then return help() end
]==], new = [==[]==] },
  { id = "SL09", file = "PlayerCodex/Integrations/Slash.lua", desc = "openNote: a name without a surname opens (CMD-004)",
    old = [==[  if not full then return say(L["Use the full name, for example /charactercodex Thrall Doomhammer."]) end
]==], new = [==[]==] },
  { id = "SL10", file = "PlayerCodex/Integrations/Slash.lua", desc = "openNote: the surname test inverted",
    old = [==[  if not full then return say(]==], new = [==[  if full then return say(]==] },
  { id = "SL11", file = "PlayerCodex/Integrations/Slash.lua", desc = "openNote: explains the full name, then opens anyway",
    old = [==[  if not full then return say(L["Use the full name, for example /charactercodex Thrall Doomhammer."]) end]==],
    new = [==[  if not full then say(L["Use the full name, for example /charactercodex Thrall Doomhammer."]) end]==] },
  { id = "SL12", file = "PlayerCodex/Integrations/Slash.lua", desc = "openNote: the typed name replaces an existing note's name",
    old = [==[  if Store.Get(key) == nil then context = { name = Names.Display(text) } end]==],
    new = [==[  context = { name = Names.Display(text) }]==] },
  { id = "SL13", file = "PlayerCodex/Integrations/Slash.lua", desc = "openNote: a new note gets no name",
    old = [==[  if Store.Get(key) == nil then context = { name = Names.Display(text) } end
]==], new = [==[]==] },
  { id = "SL14", file = "PlayerCodex/Integrations/Slash.lua", desc = "openNote: a new note is headed by its key",
    old = [==[context = { name = Names.Display(text) }]==], new = [==[context = { name = key }]==] },
  { id = "SL15", file = "PlayerCodex/Integrations/Slash.lua", desc = "openNote: the window gets the typed text, not the key",
    old = [==[  ns.NoteWindow.Open(key, context)]==], new = [==[  ns.NoteWindow.Open(text, context)]==] },
  { id = "SL16", file = "PlayerCodex/Integrations/Slash.lua", desc = "say: no addon prefix",
    old = [==[  print("|cffffd100" .. Locale.format("%s:@@a slash reply's prefix: the addon name, then a colon", L["Player Codex"])
    .. "|r " .. text)]==], new = [==[  print(text)]==] },
  { id = "SL17", file = "PlayerCodex/Integrations/Slash.lua", desc = "help: the list line without a list",
    old = [==[  if listOpener then print("  " .. Locale.format("%s: open your codex", Slash.COMMAND)) end]==],
    new = [==[  print("  " .. Locale.format("%s: open your codex", Slash.COMMAND))]==] },
  { id = "SL18", file = "PlayerCodex/Integrations/Slash.lua", desc = "help: the name line is missing",
    old = [==[  print("  " .. Locale.format("%s <name>: open your note on that character", Slash.COMMAND))
]==], new = [==[]==] },
  { id = "SL19", file = "PlayerCodex/Integrations/Slash.lua", desc = "help: the debug word printed capitalised",
    old = [==[Slash.COMMAND, DEBUG))]==], new = [==[Slash.COMMAND, "Debug"))]==] },
  { id = "SL20", file = "PlayerCodex/Integrations/Slash.lua", desc = "report fallback: the errors not indented",
    old = [==[lines[#lines + 1] = "  " .. e.msg end]==], new = [==[lines[#lines + 1] = e.msg end]==] },
  { id = "SL21", file = "PlayerCodex/Integrations/Slash.lua", desc = "report fallback: no title",
    old = [==[  local lines = { L["Player Codex debug"] }]==], new = [==[  local lines = {}]==] },
  { id = "SL22", file = "PlayerCodex/Integrations/Slash.lua", desc = "the report is built outside its own Safe (a failure prints nothing)",
    old = [==[  for _, line in ipairs(report()) do print(line) end]==],
    new = [==[  for _, line in ipairs(Guard.DebugReport()) do print(line) end]==] },
  { id = "SL23", file = "PlayerCodex/Integrations/Slash.lua", desc = "report fallback: the recorded errors left out",
    old = [==[  for _, e in ipairs(Guard.Errors()) do lines[#lines + 1] = "  " .. e.msg end
]==], new = [==[]==] },
  { id = "SL24", file = "PlayerCodex/Integrations/Slash.lua", desc = "printReport: only the title line",
    old = [==[  for _, line in ipairs(report()) do print(line) end]==], new = [==[  print(report()[1])]==] },
  { id = "SL25", file = "PlayerCodex/Integrations/Slash.lua", desc = "the handler is registered unwrapped (DR-005)",
    old = [==[  SlashCmdList.PLAYERCODEX = handler]==], new = [==[  SlashCmdList.PLAYERCODEX = function(msg) handle(msg) end]==] },
  { id = "SL26", file = "PlayerCodex/Integrations/Slash.lua", desc = "registers at file load instead of through Init",
    old = [==[ns.Init.Register("Slash", function()
  SLASH_PLAYERCODEX1 = Slash.COMMAND
  SlashCmdList.PLAYERCODEX = handler
end)]==], new = [==[SLASH_PLAYERCODEX1 = Slash.COMMAND
SlashCmdList.PLAYERCODEX = handler]==] },
  { id = "SL27", file = "PlayerCodex/Integrations/Slash.lua", desc = "the command is never named (no SLASH_PLAYERCODEX1)",
    old = [==[  SLASH_PLAYERCODEX1 = Slash.COMMAND
]==], new = [==[]==] },
  { id = "SL28", file = "PlayerCodex/Integrations/Slash.lua", desc = "another command word",
    old = [==[Slash.COMMAND = "/charactercodex"]==], new = [==[Slash.COMMAND = "/codex"]==] },
  { id = "SL29", file = "PlayerCodex/Integrations/Slash.lua", desc = "not registered while chat is locked (SAFE-009)",
    old = [==[ns.Init.Register("Slash", function()
]==], new = [==[ns.Init.Register("Slash", function()
  if Guard.IsChatLocked() then return end
]==] },
  { id = "SL30", file = "PlayerCodex/Integrations/Slash.lua", desc = "the handler does nothing while chat is locked (SAFE-009)",
    old = [==[local function handle(msg)
]==], new = [==[local function handle(msg)
  if Guard.IsChatLocked() then return end
]==] },
  { id = "SL31", file = "PlayerCodex/Integrations/Slash.lua", desc = "the handler reads the edit box as msg",
    old = [==[local handler = Guard.Safe(function(msg) handle(msg) end)]==],
    new = [==[local handler = Guard.Safe(function(_, box) handle(box) end)]==] },
  { id = "SL32", file = "PlayerCodex/Integrations/Slash.lua", desc = "SetListOpener takes anything",
    old = [==[  if type(fn) ~= "function" then return false end
]==], new = [==[]==] },
  { id = "SL33", file = "PlayerCodex/Integrations/Slash.lua", desc = "SetListOpener reports nothing",
    old = [==[  listOpener = fn
  return true]==], new = [==[  listOpener = fn]==] },
  { id = "SL34", file = "PlayerCodex/Integrations/Slash.lua", desc = "handle: a direct caller's text is not trimmed",
    old = [==[  local text = Util.trim(msg)]==], new = [==[  local text = msg]==] },
  { id = "SL35", file = "PlayerCodex/Integrations/Slash.lua", desc = "the prefix is not Blizzard Gold",
    old = [==[  print("|cffffd100"]==], new = [==[  print("|cffffffff"]==] },
  { id = "SL36", file = "PlayerCodex/Integrations/Slash.lua", desc = "openNote: the stored note is looked up by the typed text",
    old = [==[  if Store.Get(key) == nil then]==], new = [==[  if Store.Get(text) == nil then]==] },
  { id = "SL37", file = "PlayerCodex/PlayerCodex_Mainline.toc", desc = "Slash is not in the TOC",
    old = [==[Integrations\Slash.lua
]==], new = [==[]==] },
  { id = "SL38", file = "PlayerCodex/Integrations/Slash.lua", desc = "the full-name explanation is not localized",
    old = [==[return say(L["Use the full name, for example /charactercodex Thrall Doomhammer."])]==],
    new = [==[return say("Use the full name, for example /charactercodex Thrall Doomhammer.")]==] },
  { id = "SL39", file = "PlayerCodex/Integrations/Slash.lua", desc = "report fallback: only the newest recorded error",
    old = [==[  for _, e in ipairs(Guard.Errors()) do]==], new = [==[  local all = Guard.Errors()
  for _, e in ipairs({ all[#all] }) do]==] },
  { id = "SL40", file = "PlayerCodex/Integrations/Slash.lua", desc = "the debug word matches as a suffix",
    old = [==[  if Util.fold(text) == DEBUG then]==], new = [==[  if Util.fold(text):sub(-#DEBUG) == DEBUG then]==] },
  { id = "SL50", file = "spec/helpers/apis.lua", desc = "slash import: only SLASH_<k>1 is read",
    old = [==[        i = i + 1
        tag = fake.global("SLASH_" .. k .. i)]==], new = [==[        tag = nil]==] },
  { id = "SL51", file = "spec/helpers/apis.lua", desc = "slash dispatch: the command is not upper-cased",
    old = [==[      command = command:upper()
]==], new = [==[]==] },
  { id = "SL52", file = "spec/helpers/apis.lua", desc = "slash import: the tags are not upper-cased",
    old = [==[        slashHash[string.upper(tag)] = v]==], new = [==[        slashHash[tag] = v]==] },
  { id = "SL53", file = "spec/helpers/apis.lua", desc = "slash dispatch: msg is not trimmed",
    old = [==[      handler(strtrim(msg), editBox)]==], new = [==[      handler(msg, editBox)]==] },
  { id = "SL54", file = "spec/helpers/apis.lua", desc = "slash import: the list is not wiped",
    old = [==[    for _, k in ipairs(keys) do pendingSlash[k] = nil end
]==], new = [==[]==] },
  { id = "SL55", file = "spec/helpers/apis.lua", desc = "slash import: the entry does not move to the proxy",
    old = [==[      importedSlash[k] = v
]==], new = [==[]==] },
  { id = "SL56", file = "spec/helpers/apis.lua", desc = "slash dispatch: the handler runs under pcall (securecall)",
    old = [==[      handler(strtrim(msg), editBox)]==], new = [==[      pcall(handler, strtrim(msg), editBox)]==] },
  { id = "SL57", file = "spec/helpers/apis.lua", desc = "slash dispatch: a handler's error raises to the caller",
    old = [==[    if not ok then fake.reportError(err) end
    return ran]==], new = [==[    if not ok then error(err, 0) end
    return ran]==] },
  { id = "SL58", file = "spec/helpers/apis.lua", desc = "slash dispatch: no import before the lookup",
    old = [==[      importSlashCommands()
      local handler]==], new = [==[      local handler]==] },
  { id = "SL59", file = "spec/helpers/apis.lua", desc = "SlashCmdList: strict_safe not checked",
    old = [==[      fake.requireWrapped("SlashCmdList." .. tostring(k), fn)
]==], new = [==[]==] },
  { id = "SL60", file = "spec/helpers/apis.lua", desc = "slash dispatch: the client's help is not counted",
    old = [==[        fake.slashHelp = fake.slashHelp + 1
]==], new = [==[]==] },
  { id = "SL61", file = "spec/helpers/apis.lua", desc = "slash dispatch: text without the slash is a command",
    old = [==[      if text == "" or text:sub(1, 1) ~= "/" then return end]==],
    new = [==[      if text == "" then return end]==] },
  { id = "SL62", file = "spec/helpers/apis.lua", desc = "slash dispatch: no edit box argument",
    old = [==[      handler(strtrim(msg), editBox)]==], new = [==[      handler(strtrim(msg))]==] },
  { id = "SL63", file = "spec/helpers/addon.lua", desc = "print raises a failing handler's error",
    old = [==[    if not ok then store.geterrorhandler()(err) end]==], new = [==[    if not ok then error(err, 0) end]==] },
  { id = "SL64", file = "spec/helpers/addon.lua", desc = "print keeps only its first argument",
    old = [==[    for i = 1, select("#", ...) do parts[i] = tostring((select(i, ...))) end
    out[#out + 1] = table.concat(parts, " ")]==],
    new = [==[    parts[1] = tostring((...))
    out[#out + 1] = table.concat(parts, " ")]==] },
  { id = "SL65", file = "spec/helpers/ui.lua", desc = "the fake cannot read the addon's globals",
    old = [==[  fake.global = function(name) return env and env[name] end]==],
    new = [==[  fake.global = function() return nil end]==] },
  { id = "SL66", file = "spec/helpers/apis.lua", desc = "SlashCmdList: an imported entry no longer reads",
    old = [==[      return importedSlash[k]]==], new = [==[      return nil]==] },
  -- TASK-017: the Chattynator adapter (CY).
  { id = "CY01", file = "PlayerCodex/Integrations/Compat/Chattynator.lua", desc = "Active: always true", old = [==[  return active
end]==], new = [==[  return true
end]==] },
  { id = "CY02", file = "PlayerCodex/Integrations/Compat/Chattynator.lua", desc = "loaded: C_AddOns is not checked for",
    old = [==[  if type(api) ~= "table" or type(api.IsAddOnLoaded) ~= "function" then return false end
]==], new = [==[]==] },
  { id = "CY03", file = "PlayerCodex/Integrations/Compat/Chattynator.lua", desc = "loaded: asks for another addon name",
    old = [==[pcall(api.IsAddOnLoaded, "Chattynator")]==], new = [==[pcall(api.IsAddOnLoaded, "chattynator")]==] },
  { id = "CY04", file = "PlayerCodex/Integrations/Compat/Chattynator.lua", desc = "loaded: the answer is not vetted",
    old = [==[  return ok and Guard.CanRead(on) and on == true]==], new = [==[  return ok and on == true]==] },
  { id = "CY05", file = "PlayerCodex/Integrations/Compat/Chattynator.lua", desc = "hyperlinkFrame: the global is indexed whatever it is",
    old = [==[  local api = type(Chattynator) == "table" and Chattynator.API]==], new = [==[  local api = Chattynator.API]==] },
  { id = "CY06", file = "PlayerCodex/Integrations/Compat/Chattynator.lua", desc = "hyperlinkFrame: the API is indexed whatever it is",
    old = [==[  local get = type(api) == "table" and api.GetHyperlinkHandler]==], new = [==[  local get = api.GetHyperlinkHandler]==] },
  { id = "CY07", file = "PlayerCodex/Integrations/Compat/Chattynator.lua", desc = "hyperlinkFrame: GetHyperlinkHandler is called unprotected",
    old = [==[  local ok, frame = pcall(get)]==], new = [==[  local ok, frame = true, get()]==] },
  { id = "CY08", file = "PlayerCodex/Integrations/Compat/Chattynator.lua", desc = "hyperlinkFrame: the frame is not vetted",
    old = [==[  if not ok or not Guard.CanRead(frame) or type(frame) ~= "table" or type(frame.HookScript) ~= "function" then]==], new = [==[  if not ok or type(frame) ~= "table" or type(frame.HookScript) ~= "function" then]==] },
  { id = "CY09", file = "PlayerCodex/Integrations/Compat/Chattynator.lua", desc = "hyperlinkFrame: a frame that is not a table is indexed",
    old = [==[  if not ok or not Guard.CanRead(frame) or type(frame) ~= "table" or type(frame.HookScript) ~= "function" then]==], new = [==[  if not ok or not Guard.CanRead(frame) or type(frame.HookScript) ~= "function" then]==] },
  { id = "CY10", file = "PlayerCodex/Integrations/Compat/Chattynator.lua", desc = "hyperlinkFrame: a frame without HookScript is taken",
    old = [==[  if not ok or not Guard.CanRead(frame) or type(frame) ~= "table" or type(frame.HookScript) ~= "function" then]==], new = [==[  if not ok or not Guard.CanRead(frame) or type(frame) ~= "table" then]==] },
  { id = "CY11", file = "PlayerCodex/Integrations/Compat/Chattynator.lua", desc = "ownerOf: the region is not vetted",
    old = [==[  if not Guard.CanRead(region) or type(region) ~= "table" or type(region.GetParent) ~= "function" then]==], new = [==[  if type(region) ~= "table" or type(region.GetParent) ~= "function" then]==] },
  { id = "CY12", file = "PlayerCodex/Integrations/Compat/Chattynator.lua", desc = "ownerOf: a region that is not a table is indexed",
    old = [==[  if not Guard.CanRead(region) or type(region) ~= "table" or type(region.GetParent) ~= "function" then]==], new = [==[  if not Guard.CanRead(region) or type(region.GetParent) ~= "function" then]==] },
  { id = "CY13", file = "PlayerCodex/Integrations/Compat/Chattynator.lua", desc = "ownerOf: GetParent is called whatever it is",
    old = [==[  if not Guard.CanRead(region) or type(region) ~= "table" or type(region.GetParent) ~= "function" then]==], new = [==[  if not Guard.CanRead(region) or type(region) ~= "table" then]==] },
  { id = "CY14", file = "PlayerCodex/Integrations/Compat/Chattynator.lua", desc = "ownerOf: the font string itself owns the tooltip",
    old = [==[  local parent = region:GetParent()]==], new = [==[  local parent = region]==] },
  { id = "CY15", file = "PlayerCodex/Integrations/Compat/Chattynator.lua", desc = "ownerOf: the parent is not vetted",
    old = [==[  if not Guard.CanRead(parent) or type(parent) ~= "table" then return handler end]==], new = [==[  if type(parent) ~= "table" then return handler end]==] },
  { id = "CY16", file = "PlayerCodex/Integrations/Compat/Chattynator.lua", desc = "ownerOf: a parent that is not a frame owns the tooltip",
    old = [==[  if not Guard.CanRead(parent) or type(parent) ~= "table" then return handler end]==], new = [==[  if not Guard.CanRead(parent) then return handler end]==] },
  { id = "CY17", file = "PlayerCodex/Integrations/Compat/Chattynator.lua", desc = "ownerOf: always the handler frame (no place on screen)", old = [==[  return parent
end]==], new = [==[  return handler
end]==] },
  { id = "CY18", file = "PlayerCodex/Integrations/Compat/Chattynator.lua", desc = "enter: no lock check (SAFE-009)",
    old = [==[  if Guard.IsChatLocked() then return frame, link, text, region, ... end
]==], new = [==[]==] },
  { id = "CY19", file = "PlayerCodex/Integrations/Compat/Chattynator.lua", desc = "enter: the region is read before the lock check (SAFE-009)",
    old = [==[  if Guard.IsChatLocked() then return frame, link, text, region, ... end
  showNote(ownerOf(region), link, text, region, ...)]==],
    new = [==[  local owner = ownerOf(region)
  if Guard.IsChatLocked() then return frame, link, text, region, ... end
  showNote(owner, link, text, region, ...)]==] },
  { id = "CY20", file = "PlayerCodex/Integrations/Compat/Chattynator.lua", desc = "enter: returns nothing while locked",
    old = [==[  if Guard.IsChatLocked() then return frame, link, text, region, ... end]==], new = [==[  if Guard.IsChatLocked() then return end]==] },
  { id = "CY21", file = "PlayerCodex/Integrations/Compat/Chattynator.lua", desc = "enter: returns nothing after a hover",
    old = [==[  return frame, link, text, region, ...
end, Guard.PassThrough)]==], new = [==[end, Guard.PassThrough)]==] },
  { id = "CY22", file = "PlayerCodex/Integrations/Compat/Chattynator.lua", desc = "enter: a failure returns nothing (no fallback)",
    old = [==[end, Guard.PassThrough)]==], new = [==[end)]==] },
  { id = "CY23", file = "PlayerCodex/Integrations/Compat/Chattynator.lua", desc = "enter: the hyperlink frame owns the tooltip",
    old = [==[  showNote(ownerOf(region), link, text, region, ...)]==], new = [==[  showNote(frame, link, text, region, ...)]==] },
  { id = "CY24", file = "PlayerCodex/Integrations/Compat/Chattynator.lua", desc = "install: ChatHover's own enter handler is hooked (owner without a place)",
    old = [==[  handler:HookScript("OnHyperlinkEnter", enter)]==], new = [==[  handler:HookScript("OnHyperlinkEnter", enterScript)]==] },
  { id = "CY25", file = "PlayerCodex/Integrations/Compat/Chattynator.lua", desc = "install: no leave hook",
    old = [==[  handler:HookScript("OnHyperlinkLeave", leave)
]==], new = [==[]==] },
  { id = "CY26", file = "PlayerCodex/Integrations/Compat/Chattynator.lua", desc = "install: SetScript replaces Chattynator's own enter script",
    old = [==[  handler:HookScript("OnHyperlinkEnter", enter)]==], new = [==[  handler:SetScript("OnHyperlinkEnter", enter)]==] },
  { id = "CY27", file = "PlayerCodex/Integrations/Compat/Chattynator.lua", desc = "install: never marks the adapter active", old = [==[  active = true
]==], new = [==[]==] },
  { id = "CY28", file = "PlayerCodex/Integrations/Compat/Chattynator.lua", desc = "activate: activates again once active", old = [==[  if active then return true end
]==], new = [==[]==] },
  { id = "CY29", file = "PlayerCodex/Integrations/Compat/Chattynator.lua", desc = "activate: hooks without Chattynator loaded (COMPAT-005)",
    old = [==[  if not loaded() then return false end
]==], new = [==[]==] },
  { id = "CY30", file = "PlayerCodex/Integrations/Compat/Chattynator.lua", desc = "activate: stops waiting before Chattynator loads",
    old = [==[  if not loaded() then return false end]==], new = [==[  if not loaded() then return true end]==] },
  { id = "CY31", file = "PlayerCodex/Integrations/Compat/Chattynator.lua", desc = "activate: no debug note for a missing frame (COMPAT-004)",
    old = [==[    Guard.Record(L["Chattynator is loaded without its hyperlink frame: no note on hover there"])
]==], new = [==[]==] },
  { id = "CY32", file = "PlayerCodex/Integrations/Compat/Chattynator.lua", desc = "activate: keeps waiting after a missing frame",
    old = [==[    Guard.Record(L["Chattynator is loaded without its hyperlink frame: no note on hover there"])
    return true]==], new = [==[    Guard.Record(L["Chattynator is loaded without its hyperlink frame: no note on hover there"])
    return false]==] },
  { id = "CY33", file = "PlayerCodex/Integrations/Compat/Chattynator.lua", desc = "activate: no hover source is registered", old = [==[  ns.ChatHover.RegisterSource(install)
]==], new = [==[]==] },
  { id = "CY34", file = "PlayerCodex/Integrations/Compat/Chattynator.lua", desc = "later: never stops waiting",
    old = [==[  if activate() then listener:UnregisterEvent("ADDON_LOADED") end]==], new = [==[  activate()]==] },
  { id = "CY35", file = "PlayerCodex/Integrations/Compat/Chattynator.lua", desc = "onAddOnLoaded: hooks during the event, before Chattynator sets its scripts",
    old = [==[  C_Timer.After(0, later)]==], new = [==[  later()]==] },
  { id = "CY36", file = "PlayerCodex/Integrations/Compat/Chattynator.lua", desc = "onAddOnLoaded: reads the event's addon name (SAFE-009 pin)",
    old = [==[local onAddOnLoaded = Guard.Safe(function()
  C_Timer.After(0, later)]==], new = [==[local onAddOnLoaded = Guard.Safe(function(_, _, name)
  if name == nil then return end
  C_Timer.After(0, later)]==] },
  { id = "CY37", file = "PlayerCodex/Integrations/Compat/Chattynator.lua", desc = "Init fn: waits even when Chattynator is already hooked",
    old = [==[  if activate() then return end]==], new = [==[  activate()]==] },
  { id = "CY38", file = "PlayerCodex/Integrations/Compat/Chattynator.lua", desc = "Init fn: waits for another event",
    old = [==[  listener:RegisterEvent("ADDON_LOADED")]==], new = [==[  listener:RegisterEvent("PLAYER_ENTERING_WORLD")]==] },
  { id = "CY39", file = "PlayerCodex/Integrations/Compat/Chattynator.lua", desc = "never registers with Init",
    old = [==[ns.Init.Register("CompatChattynator", function()]==], new = [==[local _ = Guard.Safe(function()]==] },
  { id = "CY40", file = "PlayerCodex/PlayerCodex_Mainline.toc", desc = "the adapter is not in the TOC",
    old = [==[Integrations\Compat\Chattynator.lua
]==], new = [==[]==] },
  { id = "CY41", file = "PlayerCodex/Integrations/Compat/Chattynator.lua", desc = "onAddOnLoaded: looks a second later, not on the next frame",
    old = [==[  C_Timer.After(0, later)]==], new = [==[  C_Timer.After(1, later)]==] },
  { id = "CY42", file = "spec/helpers/apis.lua", desc = "C_AddOns fake: every addon is loaded",
    old = [==[      local on = fake.addons[name] == true]==], new = [==[      local on = true]==] },
  { id = "CY43", file = "spec/helpers/apis.lua", desc = "C_AddOns fake: one return value",
    old = [==[      return on, on]==], new = [==[      return on]==] },
  { id = "CY44", file = "spec/helpers/apis.lua", desc = "C_AddOns fake: accepts nil",
    old = [==[      if name == nil then error("Usage: local loadedOrLoading, loaded = C_AddOns.IsAddOnLoaded(name)", 2) end
]==], new = [==[]==] },
  { id = "CY45", file = "spec/helpers/chattynator.lua", desc = "Chattynator fake: the hover hands no region",
    old = [==[    if fn then return fn(handler, link, text or "|Hx|h[x]|h", c.line, 0, 0, 40, 12) end]==], new = [==[    if fn then return fn(handler, link, text or "|Hx|h[x]|h", nil, 0, 0, 40, 12) end]==] },
  { id = "CY46", file = "spec/helpers/chattynator.lua", desc = "Chattynator fake: initializing keeps an earlier hook (no SetScript)",
    old = [==[    c.initialized = true
    handler.scripts.OnHyperlinkEnter = function(_, hyperlink)]==],
    new = [==[    c.initialized = true
    local earlier = handler.scripts.OnHyperlinkEnter
    handler.scripts.OnHyperlinkEnter = function(self, hyperlink, ...)
      if earlier then earlier(self, hyperlink, ...) end]==] },
  { id = "CY47", file = "spec/helpers/chattynator.lua", desc = "Chattynator fake: its own tooltip for player links",
    old = [==[unit = true }]==], new = [==[unit = true, player = true }]==] },
  { id = "CY48", file = "spec/helpers/chattynator.lua", desc = "Chattynator fake: its leave hides nothing",
    old = [==[    handler.scripts.OnHyperlinkLeave = function() tip:Hide() end]==], new = [==[    handler.scripts.OnHyperlinkLeave = function() end]==] },
  { id = "CY49", file = "spec/helpers/chattynator.lua", desc = "Chattynator fake: no Blizzard hover events before it initializes",
    old = [==[    env.EventRegistry:TriggerEvent("ChatFrame.OnHyperlinkEnter", self, link, text, region, l, b, w, h)]==], new = [==[    local _ = self]==] },
  { id = "CY50", file = "spec/helpers/chattynator.lua", desc = "Chattynator fake: the line sits straight in the window",
    old = [==[  c.line = c.messages:CreateFontString(nil, "BACKGROUND")]==], new = [==[  c.line = c.window:CreateFontString(nil, "BACKGROUND")]==] },
  { id = "CY51", file = "spec/helpers/chattynator.lua", desc = "Chattynator fake: modifiers are not recorded",
    old = [==[    return function(...) c.modifiers[#c.modifiers + 1] = { name, ... } end]==], new = [==[    return function() end]==] },
  { id = "CY52", file = "PlayerCodex/Integrations/ChatHover.lua", desc = "RegisterSource: a fresh enter wrapper per source reads the link first (TASK-011 W4)",
    old = [==[  Guard.Safe(src)(enterScript, leave)]==], new = [==[  Guard.Safe(src)(Guard.Safe(function(frame, link, ...) if link == nil then end return enterScript(frame, link, ...) end, Guard.PassThrough), leave)]==] },
  { id = "CY53", file = "PlayerCodex/Integrations/ChatHover.lua", desc = "RegisterSource: a fresh leave wrapper per source reads an argument (TASK-011 W5)",
    old = [==[  Guard.Safe(src)(enterScript, leave)]==], new = [==[  Guard.Safe(src)(enterScript, Guard.Safe(function(a, ...) if a then end return leave(a, ...) end, Guard.PassThrough))]==] },
  { id = "CY54", file = "spec/helpers/apis.lua", desc = "C_AddOns fake: accepts a secret name (AllowedWhenUntainted)",
    old = [==[      if secret.is(name) then error("C_AddOns.IsAddOnLoaded: secret argument from tainted code", 2) end
]==], new = [==[]==] },
  { id = "CY55", file = "PlayerCodex/Integrations/Compat/Chattynator.lua", desc = "a frame is made at file load (probe P07)",
    old = [==[local listener -- the ADDON_LOADED frame, made only while Chattynator is not loaded]==], new = [==[local listener = CreateFrame("Frame")]==] },
  { id = "CY56", file = "PlayerCodex/Integrations/Compat/Chattynator.lua", desc = "loaded: `ok` not checked (probe P12; a stub that throws true)",
    old = [==[  return ok and Guard.CanRead(on) and on == true]==], new = [==[  return Guard.CanRead(on) and on == true]==] },
  { id = "CY57", file = "PlayerCodex/Integrations/Compat/Chattynator.lua", desc = "loaded: any truthy answer counts as loaded (probe P14; a stub that answers 1)",
    old = [==[  return ok and Guard.CanRead(on) and on == true]==], new = [==[  return ok and Guard.CanRead(on) and on]==] },
  { id = "CY58", file = "PlayerCodex/Integrations/Compat/Chattynator.lua", desc = "hyperlinkFrame: pcall's `ok` not checked (probe P21; a handler that throws a frame-like table)",
    old = [==[  if not ok or not Guard.CanRead(frame)]==], new = [==[  if not Guard.CanRead(frame)]==] },
  { id = "CY59", file = "PlayerCodex/Integrations/Compat/Chattynator.lua", desc = "loaded: anything but false counts as loaded (a stub that answers 1)",
    old = [==[  return ok and Guard.CanRead(on) and on == true]==], new = [==[  return ok and Guard.CanRead(on) and on ~= false]==] },
  { id = "CY60", file = "PlayerCodex/Integrations/Compat/Chattynator.lua", desc = "hyperlinkFrame: a HookScript that is not a function is taken (only nil refused)",
    old = [==[type(frame.HookScript) ~= "function"]==], new = [==[frame.HookScript == nil]==] },
  { id = "CY61", file = "PlayerCodex/Integrations/Compat/Chattynator.lua", desc = "hyperlinkFrame: any truthy global is indexed for its API",
    old = [==[  local api = type(Chattynator) == "table" and Chattynator.API]==], new = [==[  local api = Chattynator and Chattynator.API]==] },
  { id = "CY62", file = "PlayerCodex/Integrations/Compat/Chattynator.lua", desc = "hyperlinkFrame: any truthy API is indexed for GetHyperlinkHandler",
    old = [==[  local get = type(api) == "table" and api.GetHyperlinkHandler]==], new = [==[  local get = api and api.GetHyperlinkHandler]==] },
  { id = "CY63", file = "spec/helpers/chattynator.lua", desc = "Chattynator fake: no Blizzard hover-leave event before it initializes",
    old = [==[    env.EventRegistry:TriggerEvent("ChatFrame.OnHyperlinkLeave", self)]==], new = [==[    local _ = self]==] },
  -- TASK-008: the menu entry (ME).
  { id = "ME01", file = "PlayerCodex/Integrations/Menu.lua", desc = "the second name part from the other client's field", old = [==[local SECOND = Client.IS_FOREVER and { "surname" } or { "surname", "server" }]==], new = [==[local SECOND = Client.IS_FOREVER and { "surname", "server" } or { "surname" }]==] },
  { id = "ME02", file = "PlayerCodex/Integrations/Menu.lua", desc = "Forever reads contextData.server too (a realm from RecentAllies)", old = [==[local SECOND = Client.IS_FOREVER and { "surname" } or { "surname", "server" }]==], new = [==[local SECOND = { "surname", "server" }]==] },
  { id = "ME03", file = "PlayerCodex/Integrations/Menu.lua", desc = "isMe: the player's second part is not vetted", old = [==[  if not Guard.CanRead(name) or not Guard.CanRead(second) then return false end]==], new = [==[  if not Guard.CanRead(name) then return false end]==] },
  { id = "ME04", file = "PlayerCodex/Integrations/Menu.lua", desc = "isMe: never the player (MENU-008 by name)", old = [==[  return Names.FromParts(name, second) == key]==], new = [==[  return false]==] },
  { id = "ME05", file = "PlayerCodex/Integrations/Menu.lua", desc = "Resolve: contextData is not vetted", old = [==[  if not Guard.CanRead(contextData) or type(contextData) ~= "table" then return nil end]==], new = [==[  if type(contextData) ~= "table" then return nil end]==] },
  { id = "ME06", file = "PlayerCodex/Integrations/Menu.lua", desc = "Resolve: a contextData that is not a table is indexed", old = [==[  if not Guard.CanRead(contextData) or type(contextData) ~= "table" then return nil end]==], new = [==[  if not Guard.CanRead(contextData) then return nil end]==] },
  { id = "ME07", file = "PlayerCodex/Integrations/Menu.lua", desc = "Resolve: the unit token is not vetted", old = [==[  if not Guard.CanRead(unit) or type(unit) ~= "string" then unit = nil end]==], new = [==[  if type(unit) ~= "string" then unit = nil end]==] },
  { id = "ME08", file = "PlayerCodex/Integrations/Menu.lua", desc = "Resolve: a unit that is not a string is used", old = [==[  if not Guard.CanRead(unit) or type(unit) ~= "string" then unit = nil end]==], new = [==[  if not Guard.CanRead(unit) then unit = nil end]==] },
  { id = "ME09", file = "PlayerCodex/Integrations/Menu.lua", desc = "Resolve: UnitIsPlayer's answer is not vetted", old = [==[    if Guard.CanRead(isPlayer) then]==], new = [==[    if true then]==] },
  { id = "ME10", file = "PlayerCodex/Integrations/Menu.lua", desc = "Resolve: an NPC gets an entry (MENU-001)", old = [==[      if isPlayer ~= true then return nil end
]==], new = [==[]==] },
  { id = "ME11", file = "PlayerCodex/Integrations/Menu.lua", desc = "Resolve: the player's own unit is not skipped (MENU-008)", old = [==[      if Guard.CanRead(me) and me == true then return nil end
]==], new = [==[]==] },
  { id = "ME12", file = "PlayerCodex/Integrations/Menu.lua", desc = "Resolve: UnitIsUnit's answer is not vetted", old = [==[      if Guard.CanRead(me) and me == true then return nil end]==], new = [==[      if me == true then return nil end]==] },
  { id = "ME13", file = "PlayerCodex/Integrations/Menu.lua", desc = "Resolve: the unit's second part is not vetted", old = [==[      if not Guard.CanRead(name) or not Guard.CanRead(second) then name, second = nil, nil end]==], new = [==[      if not Guard.CanRead(name) then name, second = nil, nil end]==] },
  { id = "ME14", file = "PlayerCodex/Integrations/Menu.lua", desc = "Resolve: an unreadable unit name is kept, no fallback", old = [==[      if not Guard.CanRead(name) or not Guard.CanRead(second) then name, second = nil, nil end
]==], new = [==[]==] },
  { id = "ME15", file = "PlayerCodex/Integrations/Menu.lua", desc = "Resolve: the menu's name always wins over the unit (MENU-005)", old = [==[  if name == nil then]==], new = [==[  if true then]==] },
  { id = "ME16", file = "PlayerCodex/Integrations/Menu.lua", desc = "Resolve: an unreadable menu name gets no disabled entry (MENU-006)", old = [==[    if not Guard.CanRead(name) or not Guard.CanRead(second) then
      return]==], new = [==[    if false then
      return]==] },
  { id = "ME17", file = "PlayerCodex/Integrations/Menu.lua", desc = "Resolve: the menu's second part is not vetted", old = [==[    if not Guard.CanRead(name) or not Guard.CanRead(second) then
      return]==], new = [==[    if not Guard.CanRead(name) then
      return]==] },
  { id = "ME18", file = "PlayerCodex/Integrations/Menu.lua", desc = "Resolve: the menu's second part is ignored", old = [==[    name, second = contextData.name, secondPart(contextData)]==], new = [==[    name, second = contextData.name, nil]==] },
  { id = "ME19", file = "PlayerCodex/Integrations/Menu.lua", desc = "Resolve: a name with no key gets an entry", old = [==[  if key == nil or isMe(key) then return nil end]==], new = [==[  if isMe(key) then return nil end]==] },
  { id = "ME20", file = "PlayerCodex/Integrations/Menu.lua", desc = "Resolve: a Forever name without a surname is enabled (MENU-007)", old = [==[  if not full then]==], new = [==[  if false then]==] },
  { id = "ME21", file = "PlayerCodex/Integrations/Menu.lua", desc = "Resolve: the hidden-name tooltip for a surname-less name", old = [==[    return { reason = L["Full name unavailable here. Player Codex needs the full first and last name."] }]==], new = [==[    return { reason = L["Not available during this match. The player's name is hidden by Blizzard until the match ends."] }]==] },
  { id = "ME22", file = "PlayerCodex/Integrations/Menu.lua", desc = "Resolve: every player counts as noted", old = [==[noted = note ~= nil,]==], new = [==[noted = true,]==] },
  { id = "ME23", file = "PlayerCodex/Integrations/Menu.lua", desc = "Resolve: always the neutral icon", old = [==[    icon = note and Marker.ShowIcon() and Icons.Path(status) or nil,]==], new = [==[    icon = note and Marker.ShowIcon() and Icons.Path("neutral") or nil,]==] },
  { id = "ME24", file = "PlayerCodex/Integrations/Menu.lua", desc = "Resolve: the window gets the key as the name", old = [==[return enabled(key, Names.Display(name, second), unit)]==], new = [==[return enabled(key, key, unit)]==] },
  { id = "ME25", file = "PlayerCodex/Integrations/Menu.lua", desc = "Resolve: the unit is not kept for the click", old = [==[unit = unit, noted]==], new = [==[unit = nil, noted]==] },
  { id = "ME26", file = "PlayerCodex/Integrations/Menu.lua", desc = "details: a unit that is now someone else gives its details", old = [==[ or Names.FromParts(name, second) ~= key then return end]==], new = [==[ then return end]==] },
  { id = "ME27", file = "PlayerCodex/Integrations/Menu.lua", desc = "details: the class is not vetted", old = [==[  if okClass and Guard.CanRead(classFile) then]==], new = [==[  if okClass then]==] },
  { id = "ME28", file = "PlayerCodex/Integrations/Menu.lua", desc = "details: the localized class name instead of the file name", old = [==[  local okClass, _, classFile = pcall(UnitClass, unit)]==], new = [==[  local okClass, classFile = pcall(UnitClass, unit)]==] },
  { id = "ME29", file = "PlayerCodex/Integrations/Menu.lua", desc = "details: the race file name instead of the localized race", old = [==[  local okRace, race = pcall(UnitRace, unit)]==], new = [==[  local okRace, _, race = pcall(UnitRace, unit)]==] },
  { id = "ME30", file = "PlayerCodex/Integrations/Menu.lua", desc = "details: the level is not vetted", old = [==[  if okLevel and Guard.CanRead(level) then]==], new = [==[  if okLevel then]==] },
  { id = "ME31", file = "PlayerCodex/Integrations/Menu.lua", desc = "details: a throwing guild API is not contained", old = [==[  local okGuild, guild = pcall(GetGuildInfo, unit)]==], new = [==[  local okGuild, guild = true, GetGuildInfo(unit)]==] },
  { id = "ME32", file = "PlayerCodex/Integrations/Menu.lua", desc = "details: the guild is not vetted", old = [==[  if okGuild and Guard.CanRead(guild) then]==], new = [==[  if okGuild then]==] },
  { id = "ME33", file = "PlayerCodex/Integrations/Menu.lua", desc = "click: no name for the window", old = [==[  local context = { name = entry.display }]==], new = [==[  local context = {}]==] },
  { id = "ME34", file = "PlayerCodex/Integrations/Menu.lua", desc = "click: the details are never captured (DATA-006)", old = [==[  if entry.unit then details(entry.unit, entry.key, context) end
]==], new = [==[]==] },
  { id = "ME35", file = "PlayerCodex/Integrations/Menu.lua", desc = "click: the window opens on the display name", old = [==[  ns.NoteWindow.Open(entry.key, context)]==], new = [==[  ns.NoteWindow.Open(entry.display, context)]==] },
  { id = "ME36", file = "PlayerCodex/Integrations/Menu.lua", desc = "decorate: the icon at row size, not 13", old = [==[  icon:SetSize(Icons.SIZES.tooltip, Icons.SIZES.tooltip)]==], new = [==[  icon:SetSize(Icons.SIZES.row, Icons.SIZES.row)]==] },
  { id = "ME37", file = "PlayerCodex/Integrations/Menu.lua", desc = "decorate: the icon after the label", old = [==[  icon:SetPoint("LEFT")]==], new = [==[  icon:SetPoint("RIGHT")]==] },
  { id = "ME38", file = "PlayerCodex/Integrations/Menu.lua", desc = "decorate: the label stays under the icon", old = [==[  button.fontString:SetPoint("LEFT", icon, "RIGHT", 6, 0)
]==], new = [==[]==] },
  { id = "ME39", file = "PlayerCodex/Integrations/Menu.lua", desc = "the divider is added before resolving (a failure leaves it)", old = [==[  local entry = MenuEntry.Resolve(contextData)
  if entry == nil then return end]==], new = [==[  root:CreateDivider()
  local entry = MenuEntry.Resolve(contextData)
  if entry == nil then return end]==] },
  { id = "ME40", file = "PlayerCodex/Integrations/Menu.lua", desc = "no divider (MENU-001)", old = [==[  root:CreateDivider()
  MenuEntry.AddButton(root, entry, label)]==], new = [==[  MenuEntry.AddButton(root, entry, label)]==] },
  { id = "ME41", file = "PlayerCodex/Integrations/Menu.lua", desc = "the disabled entry is enabled", old = [==[    button:SetEnabled(false)
]==], new = [==[]==] },
  { id = "ME42", file = "PlayerCodex/Integrations/Menu.lua", desc = "the disabled entry has no tooltip", old = [==[    button:SetTitleAndTextTooltip(label, entry.reason)
]==], new = [==[]==] },
  { id = "ME43", file = "PlayerCodex/Integrations/Menu.lua", desc = "the disabled entry gets the click", old = [==[    local button = description:CreateButton(label)]==], new = [==[    local button = description:CreateButton(label, click, entry)]==] },
  { id = "ME44", file = "PlayerCodex/Integrations/Menu.lua", desc = "the disabled entry is omitted (only its divider stays)", old = [==[  if entry.reason then
    local button]==], new = [==[  if entry.reason then return end
  if false then
    local button]==] },
  { id = "ME45", file = "PlayerCodex/Integrations/Menu.lua", desc = "every enabled entry gets the icon initializer", old = [==[  if entry.icon then button:AddInitializer(decorate) end]==], new = [==[  button:AddInitializer(decorate)]==] },
  { id = "ME46", file = "PlayerCodex/Integrations/Menu.lua", desc = "a noted player's entry reads Codex Note (MENU-003)", old = [==[  local label = entry.noted and L["Edit Codex Note"] or L["Codex Note"]]==], new = [==[  local label = L["Codex Note"]]==] },
  { id = "ME47", file = "PlayerCodex/Integrations/Menu.lua", desc = "registers at file load instead of through Init", old = [==[ns.Init.Register("Menu", function()
  for _, tag in ipairs(MenuEntry.TAGS) do Menu.ModifyMenu("MENU_UNIT_" .. tag, onMenu) end
end)]==], new = [==[for _, tag in ipairs(MenuEntry.TAGS) do Menu.ModifyMenu("MENU_UNIT_" .. tag, onMenu) end]==] },
  { id = "ME48", file = "PlayerCodex/Integrations/Menu.lua", desc = "the scoreboard tag is dropped", old = [==["PVP_SCOREBOARD", "WORLD_STATE_SCORE",]==], new = [==["WORLD_STATE_SCORE",]==] },
  { id = "ME49", file = "PlayerCodex/Integrations/Menu.lua", desc = "the menu callback is registered unwrapped", old = [==[Menu.ModifyMenu("MENU_UNIT_" .. tag, onMenu)]==], new = [==[Menu.ModifyMenu("MENU_UNIT_" .. tag, function(...) return onMenu(...) end)]==] },
  { id = "ME50", file = "PlayerCodex/Integrations/Menu.lua", desc = "the click is not a Guard.Safe wrapper", old = [==[local click = Guard.Safe(function(entry)]==], new = [==[local click = (function(entry)]==] },
  { id = "ME51", file = "PlayerCodex/Integrations/Menu.lua", desc = "the icon initializer is not a Guard.Safe wrapper", old = [==[local decorate = Guard.Safe(function(button, description)]==], new = [==[local decorate = (function(button, description)]==] },
  { id = "ME52", file = "PlayerCodex/PlayerCodex_Mainline.toc", desc = "Menu is not in the TOC", old = [==[Integrations\Menu.lua
]==], new = [==[]==] },
  { id = "ME53", file = "PlayerCodex/Integrations/Menu.lua", desc = "details: a throwing UnitLevel's message becomes the level", old = [==[  if okLevel and Guard.CanRead(level) then]==], new = [==[  if Guard.CanRead(level) then]==] },
  { id = "ME54", file = "PlayerCodex/Integrations/Menu.lua", desc = "click: the unit is asked even for a menu without one", old = [==[  if entry.unit then details(entry.unit, entry.key, context) end]==], new = [==[  details(entry.unit, entry.key, context)]==] },
  { id = "ME55", file = "PlayerCodex/Integrations/Menu.lua", desc = "Resolve: the click gets the unvetted unit token", old = [==[return enabled(key, Names.Display(name, second), unit)]==], new = [==[return enabled(key, Names.Display(name, second), contextData.unit)]==] },
  -- TASK-008's fakes (spec/helpers/apis.lua).
  { id = "ME60", file = "spec/helpers/apis.lua", desc = "fake Insert: queued descriptions are not flushed", old = [==[      for _, q in ipairs(queued or {}) do self.elements[#self.elements + 1] = q end
]==], new = [==[]==] },
  { id = "ME61", file = "spec/helpers/apis.lua", desc = "fake UnitName ignores the name restriction", old = [==[  secretWhen("UnitName", "nameRestricted")
]==], new = [==[]==] },
  { id = "ME62", file = "spec/helpers/apis.lua", desc = "fake UnitNameUnmodified ignores the identity restriction", old = [==[    return hide(u.identityRestricted, u.name, u.second)]==], new = [==[    return u.name, u.second]==] },
  { id = "ME63", file = "spec/helpers/apis.lua", desc = "fake unit popup: Retail does not split Name-Realm", old = [==[    elseif contextData.name and (serverPopup or not g.RegionalUniqueNamesEnabled()) then]==], new = [==[    elseif contextData.name and not serverPopup and not g.RegionalUniqueNamesEnabled() then]==] },
  { id = "ME64", file = "spec/helpers/apis.lua", desc = "fake Pick: a disabled element still responds", old = [==[      if not self:IsEnabled() or self.responder == nil then return false end]==], new = [==[      if self.responder == nil then return false end]==] },
  { id = "ME65", file = "spec/helpers/apis.lua", desc = "fake CreateButton: the addon's callback is not checked (strict_safe)", old = [==[      handed("description:CreateButton", callback)
]==], new = [==[]==] },
  { id = "ME66", file = "spec/helpers/apis.lua", desc = "fake UnitIsUnit compares tokens, not units", old = [==[    return ua.guid == ub.guid]==], new = [==[    return a == b]==] },
  { id = "ME68", file = "spec/helpers/apis.lua", desc = "fake render: the addon's initializers run before the text", old = [==[    if element.kind == "button" then
      local text = frame:AttachFontString()]==], new = [==[    for _, init in ipairs(copy(element.initializers)) do securecall(init, frame, element, element) end
    if element.kind == "button" then
      local text = frame:AttachFontString()]==] },
  { id = "ME69", file = "spec/helpers/apis.lua", desc = "fake: the generator's functions are checked as the addon's", old = [==[    if blizzard == 0 then fake.requireWrapped(where, fn) end]==], new = [==[    fake.requireWrapped(where, fn)]==] },
  { id = "ME70", file = "spec/helpers/apis.lua", desc = "fake: the stock copy is taken after the callbacks", old = [==[    description.stock = {}
    for i, e in ipairs(description.elements) do description.stock[i] = { e, fieldsOf(e) } end
    local tag = description.tag
    if not tag then return end
    generated[tag] = { description, owner }
    menuRegistry:TriggerEvent(tag, owner, description)]==], new = [==[    local tag = description.tag
    if tag then
      generated[tag] = { description, owner }
      menuRegistry:TriggerEvent(tag, owner, description)
    end
    description.stock = {}
    for i, e in ipairs(description.elements) do description.stock[i] = { e, fieldsOf(e) } end]==] },
  { id = "ME71", file = "spec/helpers/apis.lua", desc = "fake title-and-text tooltip: the body line is lost", old = [==[          tooltip:AddLine(body, NORMAL[1], NORMAL[2], NORMAL[3], true)
]==], new = [==[]==] },
  { id = "ME72", file = "spec/helpers/apis.lua", desc = "fake UnitClass ignores the identity restriction", old = [==[  secretWhen("UnitClass", "identityRestricted")
]==], new = [==[]==] },
  { id = "ME73", file = "spec/helpers/apis.lua", desc = "fake UnitRace ignores the identity restriction", old = [==[  secretWhen("UnitRace", "identityRestricted")
]==], new = [==[]==] },
  { id = "ME74", file = "spec/helpers/apis.lua", desc = "fake restriction: a nil result becomes a secret", old = [==[      if out[i] ~= nil and not secret.is(out[i]) then out[i] = secret.new(type(out[i])) end]==], new = [==[      if not secret.is(out[i]) then out[i] = secret.new(type(out[i]) == "nil" and "string" or type(out[i])) end]==] },
  { id = "ME75", file = "spec/helpers/apis.lua", desc = "fake player: a realm on Retail (UnitName gives nil for the own realm)", old = [==[second = profile.camelot and "Menethil" or nil,]==], new = [==[second = "Menethil",]==] },
  { id = "ME76", file = "spec/helpers/apis.lua", desc = "fake UnitNameUnmodified accepts a secret from the addon", old = [==[    local u = unitOf("UnitNameUnmodified", token)]==], new = [==[    local u = fake.units[token]]==] },
  -- TASK-008 review: the disabled entry while the chat lock is on (a PvP match).
  { id = "ME77", file = "PlayerCodex/Integrations/Menu.lua", desc = "a disabled entry is omitted while the chat lock is on (MENU-006 in a match)", old = [==[  if entry == nil then return end]==], new = [==[  if entry == nil or (entry.reason and Guard.IsChatLocked()) then return end]==] },
  { id = "ME78", file = "PlayerCodex/Integrations/Menu.lua", desc = "the reason is ignored while the chat lock is on: an enabled, unexplained entry", old = [==[  if entry.reason then]==], new = [==[  if entry.reason and not Guard.IsChatLocked() then]==] },
  { id = "ME79", file = "PlayerCodex/Integrations/Menu.lua", desc = "a Forever name without a surname gets no entry while the chat lock is on (MENU-007 in a match)", old = [==[  if not full then]==], new = [==[  if not full and Guard.IsChatLocked() then return nil end
  if not full then]==] },
  -- TASK-016: the ElvUI and Prat adapters, ChatDecor.SenderIcon and the Compat core (CA).
  { id = "CA01", file = "PlayerCodex/Integrations/ChatDecor.lua", desc = "SenderIcon: the lock check moved below the first argument read (SAFE-009)",
    old = [==[  if paused() then return nil end
  if not Guard.CanRead(sender) or type(sender) ~= "string" or sender:find(GUID) then return nil end]==],
    new = [==[  if not Guard.CanRead(sender) or type(sender) ~= "string" or sender:find(GUID) then return nil end
  if paused() then return nil end]==] },
  { id = "CA02", file = "PlayerCodex/Integrations/ChatDecor.lua", desc = "SenderIcon: never paused (lock and setting ignored)",
    old = [==[  if paused() then return nil end
]==], new = [==[]==] },
  { id = "CA03", file = "PlayerCodex/Integrations/ChatDecor.lua", desc = "SenderIcon: the sender is not vetted",
    old = [==[  if not Guard.CanRead(sender) or type(sender) ~= "string" or sender:find(GUID) then return nil end]==],
    new = [==[  if type(sender) ~= "string" or sender:find(GUID) then return nil end]==] },
  { id = "CA04", file = "PlayerCodex/Integrations/ChatDecor.lua", desc = "SenderIcon: a sender that is no string is searched",
    old = [==[  if not Guard.CanRead(sender) or type(sender) ~= "string" or sender:find(GUID) then return nil end]==],
    new = [==[  if not Guard.CanRead(sender) or sender:find(GUID) then return nil end]==] },
  { id = "CA05", file = "PlayerCodex/Integrations/ChatDecor.lua", desc = "SenderIcon: a GUID is looked up (two Store.Get per ElvUI line)",
    old = [==[  if not Guard.CanRead(sender) or type(sender) ~= "string" or sender:find(GUID) then return nil end]==],
    new = [==[  if not Guard.CanRead(sender) or type(sender) ~= "string" then return nil end]==] },
  { id = "CA06", file = "PlayerCodex/Integrations/ChatDecor.lua", desc = "SenderIcon: \"\" for nobody (ElvUI then never asks with the sender)",
    old = [==[  return Marker.Chat(statusOf((Names.FromChatSender(sender))))]==], new = [==[  return Marker.Chat(statusOf((Names.FromChatSender(sender)))) or ""]==] },
  { id = "CA07", file = "PlayerCodex/Integrations/ChatDecor.lua", desc = "SenderIcon: keyed as link data, not as a sender",
    old = [==[  return Marker.Chat(statusOf((Names.FromChatSender(sender))))]==], new = [==[  return Marker.Chat(statusOf((Names.FromLink(sender))))]==] },
  { id = "CA09", file = "PlayerCodex/Integrations/ChatDecor.lua", desc = "GUID: any sender whose name starts with Player is taken for a GUID",
    old = [==[local GUID = "^Player%-%d+%-%x+$"]==], new = [==[local GUID = "^Player"]==] },
  { id = "CA10", file = "PlayerCodex/Integrations/Compat/ElvUI.lua", desc = "the icon function is handed over unwrapped",
    old = [==[  chat:AddPluginIcons(icon)]==], new = [==[  chat:AddPluginIcons(function(v) return icon(v) end)]==] },
  { id = "CA11", file = "PlayerCodex/Integrations/Compat/ElvUI.lua", desc = "the chat module flag is ignored (COMPAT-005)",
    old = [==[  if settings.enable ~= true then return false end
]==], new = [==[]==] },
  { id = "CA12", file = "PlayerCodex/Integrations/Compat/ElvUI.lua", desc = "a missing AddPluginIcons is not detected",
    old = [==[  if not ok or type(chat) ~= "table" or type(chat.AddPluginIcons) ~= "function" then]==],
    new = [==[  if not ok or type(chat) ~= "table" then]==] },
  { id = "CA13", file = "PlayerCodex/Integrations/Compat/ElvUI.lua", desc = "a missing E.private.chat counts as the module off (no note)",
    old = [==[  if type(settings) ~= "table" then return false, "E.private.chat" end]==],
    new = [==[  if type(settings) ~= "table" then return false end]==] },
  { id = "CA14", file = "PlayerCodex/Integrations/Compat/ElvUI.lua", desc = "a missing engine is not detected",
    old = [==[  if type(E) ~= "table" or type(E.GetModule) ~= "function" then return false, "ElvUI[1]:GetModule" end]==],
    new = [==[]==] },
  { id = "CA15", file = "PlayerCodex/Integrations/Compat/ElvUI.lua", desc = "the icon function is never handed over",
    old = [==[  chat:AddPluginIcons(icon)
]==], new = [==[]==] },
  { id = "CA16", file = "PlayerCodex/Integrations/Compat/ElvUI.lua", desc = "on, but reported off",
    old = [==[  chat:AddPluginIcons(icon)
  return true]==], new = [==[  chat:AddPluginIcons(icon)
  return false]==] },
  { id = "CA17", file = "PlayerCodex/Integrations/Compat/ElvUI.lua", desc = "the icon function asks with nothing",
    old = [==[  return ChatDecor.SenderIcon(guidOrSender)]==], new = [==[  return ChatDecor.SenderIcon()]==] },
  { id = "CA18", file = "PlayerCodex/Integrations/Compat/ElvUI.lua", desc = "watches another addon name",
    old = [==[  ns.Compat.Watch("ElvUI", "ElvUI", activate)]==], new = [==[  ns.Compat.Watch("ElvUI", "ElvUI_Libraries", activate)]==] },
  { id = "CA19", file = "PlayerCodex/Integrations/Compat/Prat.lua", desc = "decorate: the lock check moved below the first read of the message (SAFE-009)",
    old = [==[  if Guard.IsChatLocked() then return end
  if type(m) ~= "table" then return end
  local name, link = m.PLAYER, m.PLAYERLINK]==],
    new = [==[  if type(m) ~= "table" then return end
  local name, link = m.PLAYER, m.PLAYERLINK
  if Guard.IsChatLocked() then return end]==] },
  { id = "CA20", file = "PlayerCodex/Integrations/Compat/Prat.lua", desc = "decorate: no lock check of its own (DecorateSender's comes after the reads)",
    old = [==[  if Guard.IsChatLocked() then return end
]==], new = [==[]==] },
  { id = "CA21", file = "PlayerCodex/Integrations/Compat/Prat.lua", desc = "decorate: the name is not vetted (a secret is written back)",
    old = [==[  if not Guard.CanRead(name) or not Guard.CanRead(link) or type(link) ~= "string" then return end]==],
    new = [==[  if not Guard.CanRead(link) or type(link) ~= "string" then return end]==] },
  { id = "CA22", file = "PlayerCodex/Integrations/Compat/Prat.lua", desc = "decorate: the sender is not vetted",
    old = [==[  if not Guard.CanRead(name) or not Guard.CanRead(link) or type(link) ~= "string" then return end]==],
    new = [==[  if not Guard.CanRead(name) or type(link) ~= "string" then return end]==] },
  { id = "CA23", file = "PlayerCodex/Integrations/Compat/Prat.lua", desc = "decorate: a sender that is no string is matched",
    old = [==[  if not Guard.CanRead(name) or not Guard.CanRead(link) or type(link) ~= "string" then return end]==],
    new = [==[  if not Guard.CanRead(name) or not Guard.CanRead(link) then return end]==] },
  { id = "CA24", file = "PlayerCodex/Integrations/Compat/Prat.lua", desc = "decorate: link data keeps its :lineID:type tail",
    old = [==[  m.PLAYER = ChatDecor.DecorateSender(name, (link:match("^[^:]*")))]==],
    new = [==[  m.PLAYER = ChatDecor.DecorateSender(name, link)]==] },
  { id = "CA25", file = "PlayerCodex/Integrations/Compat/Prat.lua", desc = "decorate: keyed by the name section, not the sender (CHAT-011)",
    old = [==[  m.PLAYER = ChatDecor.DecorateSender(name, (link:match("^[^:]*")))]==],
    new = [==[  m.PLAYER = ChatDecor.DecorateSender(name, name)]==] },
  { id = "CA26", file = "PlayerCodex/Integrations/Compat/Prat.lua", desc = "decorate: no idempotence (Decorate's marker check bypassed)",
    old = [==[  m.PLAYER = ChatDecor.DecorateSender(name, (link:match("^[^:]*")))]==],
    new = [==[  local d = ChatDecor.DecorateSender("", (link:match("^[^:]*")))
  m.PLAYER = d .. name]==] },
  { id = "CA27", file = "PlayerCodex/Integrations/Compat/Prat.lua", desc = "decorate: a message that is no table is indexed",
    old = [==[  if type(m) ~= "table" then return end
]==], new = [==[]==] },
  { id = "CA28", file = "PlayerCodex/Integrations/Compat/Prat.lua", desc = "the callback decorates its first argument (the event name)",
    old = [==[local onPreAddMessage = Guard.Safe(function(_, m)]==], new = [==[local onPreAddMessage = Guard.Safe(function(m)]==] },
  { id = "CA29", file = "PlayerCodex/Integrations/Compat/Prat.lua", desc = "a missing RegisterChatEvent is not detected",
    old = [==[  if type(prat) ~= "table" or type(prat.RegisterChatEvent) ~= "function" then]==],
    new = [==[  if type(prat) ~= "table" then]==] },
  { id = "CA30", file = "PlayerCodex/Integrations/Compat/Prat.lua", desc = "registers for Prat_PostAddMessage (after the line is built)",
    old = [==[  prat.RegisterChatEvent("PlayerCodex", "Prat_PreAddMessage", onPreAddMessage)]==],
    new = [==[  prat.RegisterChatEvent("PlayerCodex", "Prat_PostAddMessage", onPreAddMessage)]==] },
  { id = "CA31", file = "PlayerCodex/Integrations/Compat/Prat.lua", desc = "the callback is registered unwrapped",
    old = [==[  prat.RegisterChatEvent("PlayerCodex", "Prat_PreAddMessage", onPreAddMessage)]==],
    new = [==[  prat.RegisterChatEvent("PlayerCodex", "Prat_PreAddMessage", function(...) return onPreAddMessage(...) end)]==] },
  { id = "CA32", file = "PlayerCodex/Integrations/Compat/Prat.lua", desc = "watches the folder name Prat instead of Prat-3.0",
    old = [==[  ns.Compat.Watch("Prat", "Prat-3.0", activate)]==], new = [==[  ns.Compat.Watch("Prat", "Prat", activate)]==] },
  { id = "CA33", file = "PlayerCodex/Integrations/Compat/Compat.lua", desc = "Watch: an addon loaded at login is not turned on at once",
    old = [==[  if loaded(addon) then return run() end
]==], new = [==[]==] },
  { id = "CA34", file = "PlayerCodex/Integrations/Compat/Compat.lua", desc = "Watch: an addon not loaded yet is never waited for",
    old = [==[  if loaded(addon) then return run() end]==], new = [==[  if true then return loaded(addon) and run() end]==] },
  { id = "CA35", file = "PlayerCodex/Integrations/Compat/Compat.lua", desc = "ADDON_LOADED: turned on at once, before the addon's own ADDON_LOADED work",
    old = [==[  C_Timer.After(0, Guard.Safe(function()]==], new = [==[  (function(_, f) f() end)(0, Guard.Safe(function()]==] },
  { id = "CA36", file = "PlayerCodex/Integrations/Compat/Compat.lua", desc = "ADDON_LOADED: the wait is not cleared (a second event turns it on again)",
    old = [==[  waiting[addon] = nil
]==], new = [==[]==] },
  { id = "CA37", file = "PlayerCodex/Integrations/Compat/Compat.lua", desc = "ADDON_LOADED: the payload is not vetted",
    old = [==[  if not Guard.CanRead(addon) then return end
]==], new = [==[]==] },
  { id = "CA38", file = "PlayerCodex/Integrations/Compat/Compat.lua", desc = "Watch: a plain false (nothing to adapt) is noted too",
    old = [==[    elseif missing ~= nil then]==], new = [==[    else]==] },
  { id = "CA39", file = "PlayerCodex/Integrations/Compat/Compat.lua", desc = "Watch: an adapter that is off is listed",
    old = [==[    if on == true then]==], new = [==[    if true then]==] },
  { id = "CA40", file = "PlayerCodex/Integrations/Compat/Compat.lua", desc = "the debug report is not given the adapter list",
    old = [==[Guard.SetAdapterSource(Compat.Active)]==], new = [==[]==] },
  { id = "CA41", file = "PlayerCodex/Integrations/Compat/Compat.lua", desc = "Active hands out the list itself",
    old = [==[  local out = {}
  for i, name in ipairs(active) do out[i] = name end]==], new = [==[  local out = active]==] },
  { id = "CA42", file = "PlayerCodex/Integrations/Compat/Compat.lua", desc = "loaded: the result is not vetted",
    old = [==[  return ok and Guard.CanRead(on) and on == true]==], new = [==[  return ok and on == true]==] },
  { id = "CA43", file = "PlayerCodex/Integrations/Compat/Compat.lua", desc = "the ADDON_LOADED handler is unwrapped",
    old = [==[    frame:SetScript("OnEvent", Guard.Safe(onAddonLoaded))]==], new = [==[    frame:SetScript("OnEvent", onAddonLoaded)]==] },
  { id = "CA44", file = "PlayerCodex/Integrations/Compat/Compat.lua", desc = "the activation runs unwrapped (a throw escapes into Init's Safe, the rest of Watch is skipped)",
    old = [==[  local run = Guard.Safe(function()]==], new = [==[  local run = (function(f) return f end)(function()]==] },
  { id = "CA45", file = "PlayerCodex/PlayerCodex_Mainline.toc", desc = "the Prat adapter is not in the TOC",
    old = [==[Integrations\Compat\Prat.lua
]==], new = [==[]==] },
  { id = "CA46", file = "PlayerCodex/Integrations/Compat/Compat.lua", desc = "ADDON_LOADED: an addon nobody waits for schedules a nil activation",
    old = [==[  if runs == nil then return end
]==], new = [==[]==] },
  { id = "CA47", file = "PlayerCodex/Integrations/Compat/Compat.lua", desc = "loaded: C_AddOns is not feature-detected",
    old = [==[  if type(api) ~= "table" or type(api.IsAddOnLoaded) ~= "function" then return false end
]==], new = [==[]==] },
  { id = "CA48", file = "spec/helpers/ui.lua", desc = "fake C_Timer.After takes a callback that is no function",
    old = [==[    if type(fn) ~= "function" then error("C_Timer.After: callback must be a function", 2) end
]==], new = [==[]==] },
  { id = "CA50", file = "PlayerCodex/Integrations/Compat/ElvUI.lua", desc = "an engine without GetModule is reported as a missing AddPluginIcons",
    old = [==[  if type(E) ~= "table" or type(E.GetModule) ~= "function" then return false, "ElvUI[1]:GetModule" end]==],
    new = [==[  if type(E) ~= "table" then return false, "ElvUI[1]:GetModule" end]==] },
  { id = "CA51", file = "PlayerCodex/Integrations/Compat/Compat.lua", desc = "Active: TASK-017's Chattynator adapter is not listed",
    old = [==[  if chattynatorOn() then out[#out + 1] = "Chattynator" end
]==], new = [==[]==] },
  { id = "CA52", file = "PlayerCodex/Integrations/Compat/Compat.lua", desc = "Active: a missing Chattynator adapter is indexed",
    old = [==[  return c ~= nil and c.Active()]==], new = [==[  return c.Active()]==] },
  { id = "CA53", file = "PlayerCodex/Integrations/Compat/Compat.lua", desc = "ADDON_LOADED: the activation waits a second, not one frame",
    old = [==[  C_Timer.After(0, Guard.Safe(function()]==], new = [==[  C_Timer.After(1, Guard.Safe(function()]==] },
  { id = "CA54", file = "PlayerCodex/Integrations/Compat/ElvUI.lua", desc = "a truthy chat module flag counts as on",
    old = [==[  if settings.enable ~= true then return false end]==], new = [==[  if not settings.enable then return false end]==] },
  { id = "CA55", file = "PlayerCodex/Integrations/Compat/Compat.lua", desc = "loaded: a raising IsAddOnLoaded that throws true counts as loaded",
    old = [==[  return ok and Guard.CanRead(on) and on == true]==], new = [==[  return Guard.CanRead(on) and on == true]==] },
  { id = "CA56", file = "PlayerCodex/Integrations/Compat/ElvUI.lua", desc = "a table GetModule throws is taken for the chat module",
    old = [==[  if not ok or type(chat) ~= "table"]==], new = [==[  if type(chat) ~= "table"]==] },
  { id = "CA57", file = "PlayerCodex/Integrations/Compat/ElvUI.lua", desc = "E.private is indexed whatever it is",
    old = [==[type(private) == "table" and private.chat or nil]==], new = [==[private and private.chat or nil]==] },
  { id = "CA58", file = "PlayerCodex/Integrations/Compat/ElvUI.lua", desc = "ElvUI global indexed whatever it is",
    old = [==[local E = type(engine) == "table" and engine[1] or nil]==], new = [==[local E = engine and engine[1] or nil]==] },
  { id = "CA59", file = "PlayerCodex/Integrations/Compat/ElvUI.lua", desc = "ElvUI[1] only checked for nil",
    old = [==[if type(E) ~= "table" or type(E.GetModule) ~= "function" then]==], new = [==[if E == nil or type(E.GetModule) ~= "function" then]==] },
  { id = "CA60", file = "PlayerCodex/Integrations/Compat/ElvUI.lua", desc = "E.GetModule only checked for nil",
    old = [==[type(E.GetModule) ~= "function" then return false, "ElvUI[1]:GetModule"]==], new = [==[E.GetModule == nil then return false, "ElvUI[1]:GetModule"]==] },
  { id = "CA61", file = "PlayerCodex/Integrations/Compat/ElvUI.lua", desc = "the chat module only checked for nil",
    old = [==[if not ok or type(chat) ~= "table" or type(chat.AddPluginIcons) ~= "function" then]==], new = [==[if not ok or chat == nil or type(chat.AddPluginIcons) ~= "function" then]==] },
  { id = "CA62", file = "PlayerCodex/Integrations/Compat/ElvUI.lua", desc = "CH.AddPluginIcons only checked for nil",
    old = [==[type(chat) ~= "table" or type(chat.AddPluginIcons) ~= "function" then]==], new = [==[type(chat) ~= "table" or chat.AddPluginIcons == nil then]==] },
  { id = "CA63", file = "PlayerCodex/Integrations/Compat/ElvUI.lua", desc = "E.private.chat only checked for nil",
    old = [==[if type(settings) ~= "table" then return false, "E.private.chat" end]==], new = [==[if settings == nil then return false, "E.private.chat" end]==] },
  { id = "CA64", file = "PlayerCodex/Integrations/Compat/Prat.lua", desc = "the Prat global only checked for nil",
    old = [==[if type(prat) ~= "table" or type(prat.RegisterChatEvent) ~= "function" then]==], new = [==[if prat == nil or type(prat.RegisterChatEvent) ~= "function" then]==] },
  { id = "CA65", file = "PlayerCodex/Integrations/Compat/Prat.lua", desc = "Prat.RegisterChatEvent only checked for nil",
    old = [==[if type(prat) ~= "table" or type(prat.RegisterChatEvent) ~= "function" then]==], new = [==[if type(prat) ~= "table" or prat.RegisterChatEvent == nil then]==] },
  { id = "CA66", file = "PlayerCodex/Integrations/Compat/Compat.lua", desc = "C_AddOns only checked for nil",
    old = [==[if type(api) ~= "table" or type(api.IsAddOnLoaded) ~= "function" then return false end]==], new = [==[if api == nil or type(api.IsAddOnLoaded) ~= "function" then return false end]==] },
  -- TASK-014: SettingsPanel (SP01-SP54, SP78-SP84), Format.RestrictionName (SP55-SP58), the Settings and checkbox fakes (SP59-SP77).
  { id = "SP01", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "status: never paused (SET-004)",
    old = [==[  if not Guard.IsChatLocked() then return L["Active"], 1, 1, 1 end]==], new = [==[  if true then return L["Active"], 1, 1, 1 end]==] },
  { id = "SP02", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "status: Active keeps the last colour (amber after a pause)",
    old = [==[  if not Guard.IsChatLocked() then return L["Active"], 1, 1, 1 end]==], new = [==[  if not Guard.IsChatLocked() then return L["Active"], Icons.TextColor("neutral") end]==] },
  { id = "SP03", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "status: names the second active restriction",
    old = [==[  local name = Format.RestrictionName(Guard.ActiveRestrictions()[1])]==], new = [==[  local name = Format.RestrictionName(Guard.ActiveRestrictions()[2])]==] },
  { id = "SP04", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "status: Paused in the icon fill hue (Two-Tone)",
    old = [==[  local r, g, b = Icons.TextColor("neutral")
  if name then]==], new = [==[  local r, g, b = Icons.FillColor("neutral")
  if name then]==] },
  { id = "SP05", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "status: never names the restriction",
    old = [==[  if name then return Locale.format("Paused: %s", name), r, g, b end]==], new = [==[  if false then return Locale.format("Paused: %s", name), r, g, b end]==] },
  { id = "SP06", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "status: the generic pause in white",
    old = [==[  return L["Paused while Blizzard restricts addons."], r, g, b]==], new = [==[  return L["Paused while Blizzard restricts addons."], 1, 1, 1]==] },
  { id = "SP07", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "askSource: a failing State enables the button",
    old = [==[local askSource = Guard.Safe(function() return source.State(chosen) end, false)]==], new = [==[local askSource = Guard.Safe(function() return source.State(chosen) end, true)]==] },
  { id = "SP08", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "refreshImport: the block never shows",
    old = [==[  block:Show()
  for i = #isPicked + 1, #list do buildEntry(i) end]==], new = [==[  for i = #isPicked + 1, #list do buildEntry(i) end]==] },
  { id = "SP09", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "refreshImport: shown without a source (raises later)",
    old = [==[  if not source then return end
  local list = askList()]==], new = [==[  local list = askList()]==] },
  { id = "SP10", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "refreshImport: the lock is ignored (source asked, button live: SAFE-009)",
    old = [==[  if Guard.IsChatLocked() then
    button:Disable()]==], new = [==[  if false then
    button:Disable()]==] },
  { id = "SP11", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "refreshImport: locked leaves the button enabled",
    old = [==[    button:Disable()
    reason:SetText(L["Paused while Blizzard restricts addons. Back when it ends."])]==], new = [==[    reason:SetText(L["Paused while Blizzard restricts addons. Back when it ends."])]==] },
  { id = "SP12", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "refreshImport: the locked line in the fill hue",
    old = [==[    reason:SetTextColor(Icons.TextColor("neutral"))]==], new = [==[    reason:SetTextColor(Icons.FillColor("neutral"))]==] },
  { id = "SP13", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "refreshImport: locked still asks the source",
    old = [==[    reason:SetTextColor(Icons.TextColor("neutral"))
  elseif chosen == nil then]==], new = [==[    reason:SetTextColor(Icons.TextColor("neutral"))
    askSource()
  elseif chosen == nil then]==] },
  { id = "SP14", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "refreshImport: any truthy State enables",
    old = [==[  button:SetEnabled(enabled == true)]==], new = [==[  button:SetEnabled(enabled)]==] },
  { id = "SP15", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "refreshImport: the button ignores State",
    old = [==[  button:SetEnabled(enabled == true)]==], new = [==[  button:SetEnabled(true)]==] },
  { id = "SP16", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "refreshImport: a line that is not a string is shown",
    old = [==[  reason:SetText(type(line) == "string" and line or "")]==], new = [==[  reason:SetText(line or "")]==] },
  { id = "SP17", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "refreshImport: the tones swapped",
    old = [==[  if tone == "positive" then]==], new = [==[  if tone ~= "positive" then]==] },
  { id = "SP18", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "refreshImport: the positive tone in the fill hue",
    old = [==[if tone == "positive" then reason:SetTextColor(Icons.TextColor("positive"))]==], new = [==[if tone == "positive" then reason:SetTextColor(Icons.FillColor("positive"))]==] },
  { id = "SP19", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "refresh: the chat box shows tooltipNotes",
    old = [==[  chat:SetChecked(Store.Setting("chatIcons") == true)]==], new = [==[  chat:SetChecked(Store.Setting("tooltipNotes") == true)]==] },
  { id = "SP20", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "refresh: the tooltip box shows chatIcons",
    old = [==[  tips:SetChecked(Store.Setting("tooltipNotes") == true)]==], new = [==[  tips:SetChecked(Store.Setting("chatIcons") == true)]==] },
  { id = "SP21", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "refresh: the state colour is not set",
    old = [==[  state:SetTextColor(r, g, b)
]==], new = [==[]==] },
  { id = "SP22", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "refresh: the count keeps its old leading separator on its own line (re-anchored TASK-020: the separator went)",
    old = [==[  count:SetText(Locale.plural(Store.Count(), "%d notes"))]==], new = [==[  count:SetText("\194\183 " .. Locale.plural(Store.Count(), "%d notes"))]==] },
  { id = "SP23", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "refresh: the import block is never refreshed", old = [==[  refreshImport()
  relayout()]==], new = [==[  relayout()]==] },
  { id = "SP24", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "flush: pending never clears (one refresh ever)",
    old = [==[  pending = false
  refresh()]==], new = [==[  refresh()]==] },
  { id = "SP25", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "changed: no coalescing (a timer per change)",
    old = [==[  if pending or not frame or not frame:IsVisible() then return end]==], new = [==[  if not frame or not frame:IsVisible() then return end]==] },
  { id = "SP26", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "changed: works while hidden",
    old = [==[  if pending or not frame or not frame:IsVisible() then return end]==], new = [==[  if pending or not frame then return end]==] },
  { id = "SP27", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "changed: pending set before the timer call (a failed call stops every later refresh)",
    old = [==[  C_Timer.After(0, flush)
  pending = true]==], new = [==[  pending = true
  C_Timer.After(0, flush)]==] },
  { id = "SP28", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "changed: refreshes at once, per change",
    old = [==[  C_Timer.After(0, flush)
  pending = true]==], new = [==[  refresh()]==] },
  { id = "SP29", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "toggle: the box keeps the click's state, not the store's",
    old = [==[  box:SetChecked(Store.Setting(name) == true)
]==], new = [==[]==] },
  { id = "SP30", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "toggle: always writes false",
    old = [==[  Store.SetSetting(name, Store.Setting(name) ~= true)]==], new = [==[  Store.SetSetting(name, false)]==] },
  { id = "SP31", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "toggle: the chat box writes tooltipNotes",
    old = [==[local toggleChat = Guard.Safe(function() toggle("chatIcons", chat) end)]==], new = [==[local toggleChat = Guard.Safe(function() toggle("tooltipNotes", chat) end)]==] },
  { id = "SP32", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "toggle: the tooltip box writes chatIcons",
    old = [==[local toggleTips = Guard.Safe(function() toggle("tooltipNotes", tips) end)]==], new = [==[local toggleTips = Guard.Safe(function() toggle("chatIcons", tips) end)]==] },
  { id = "SP33", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "startImport: starts under a lock no refresh has shown (SAFE-009)",
    old = [==[  if Guard.IsChatLocked() or not source then return end]==], new = [==[  if not source then return end]==] },
  { id = "SP34", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "startImport: never starts",
    old = [==[  source.Start(chosen)
end)]==], new = [==[end)]==] },
  { id = "SP35", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "check box and radio labels keep the templates' small font (Gold Label)", old = [==[  fs:SetFontObject("GameFontNormal")
]==], new = [==[]==] },
  { id = "SP36", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "checkbox: OnClick unwrapped (DR-005)",
    old = [==[  box:SetScript("OnClick", onClick)]==], new = [==[  box:SetScript("OnClick", function(...) return onClick(...) end)]==] },
  { id = "SP38", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "import button enabled before any state",
    old = [==[  button:Disable()
  button:SetScript("OnClick", startImport)]==], new = [==[  button:SetScript("OnClick", startImport)]==] },
  { id = "SP39", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "reason line does not wrap",
    old = [==[  reason:SetJustifyH("LEFT")
  reason:SetWordWrap(true)]==], new = [==[  reason:SetJustifyH("LEFT")]==] },
  { id = "SP40", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "reason line under the description, not the button",
    old = [==[  reason:SetPoint("TOPLEFT", block, "TOPLEFT", 0, -(below + 6))]==], new = [==[  reason:SetPoint("TOPLEFT", block, "TOPLEFT", 0, -(rowTop + 6))]==] },
  { id = "SP41", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "the block is shown before a source exists",
    old = [==[  layoutImport(width) -- every region placed, also while the block waits for a source
  block:Hide()]==], new = [==[  layoutImport(width) -- every region placed, also while the block waits for a source]==] },
  { id = "SP42", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "the title in a body font", old = [==[  local title = fontString(child, "GameFontHighlightHuge")]==], new = [==[  local title = fontString(child, "GameFontNormal")]==] },
  { id = "SP44", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "onShow builds on every display",
    old = [==[  if not started then
    started = true
    build()
  end]==], new = [==[  build()]==] },
  { id = "SP45", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "the canvas starts shown (its first display fires no OnShow)",
    old = [==[  frame:Hide()
  frame:SetScript("OnShow", onShow)]==], new = [==[  frame:SetScript("OnShow", onShow)]==] },
  { id = "SP46", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "the category is never listed under AddOns (SET-001)",
    old = [==[  Settings.RegisterAddOnCategory(category)
]==], new = [==[]==] },
  { id = "SP47", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "CategoryID is never kept",
    old = [==[  categoryID = category:GetID()
]==], new = [==[]==] },
  { id = "SP48", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "no Guard.OnChange subscription (the status line goes stale)",
    old = [==[  Guard.OnChange(changed)
]==], new = [==[]==] },
  { id = "SP49", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "no Store.OnChange subscription (the count goes stale)",
    old = [==[  Store.OnChange(changed)
]==], new = [==[]==] },
  { id = "SP50", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "registers at file load instead of through Init",
    old = [==[ns.Init.Register("Settings", function()
  frame = CreateFrame("Frame")]==], new = [==[(function(f) f() end)(function()
  frame = CreateFrame("Frame")]==] },
  { id = "SP51", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "SetImportSource: a second source replaces the first",
    old = [==[  if source ~= nil or type(src) ~= "table" or]==], new = [==[  if type(src) ~= "table" or]==] },
  { id = "SP52", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "SetImportSource: a source without Start is taken",
    old = [==[ or type(src.Start) ~= "function" then]==], new = [==[ then]==] },
  { id = "SP53", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "SetImportSource: a source set while shown waits for the next display",
    old = [==[  source = src
  changed()]==], new = [==[  source = src]==] },
  { id = "SP54", file = "PlayerCodex/PlayerCodex_Mainline.toc", desc = "SettingsPanel is not in the TOC",
    old = [==[UI\SettingsPanel.lua
]==], new = [==[]==] },
  { id = "SP55", file = "PlayerCodex/Core/Format.lua", desc = "RestrictionName: PvPMatch unnamed",
    old = [==[  PvPMatch = function() return L["PvP match"] end,]==], new = [==[]==] },
  { id = "SP56", file = "PlayerCodex/Core/Format.lua", desc = "RestrictionName: Map and Chat swapped",
    old = [==[  Map = function() return L["restricted area"] end,]==], new = [==[  Map = function() return L["chat lockdown"] end,]==] },
  { id = "SP57", file = "PlayerCodex/Core/Format.lua", desc = "RestrictionName: translated once at load",
    old = [==[  PvPMatch = function() return L["PvP match"] end,]==], new = [==[  PvPMatch = (function(v) return function() return v end end)(L["PvP match"]),]==] },
  { id = "SP58", file = "PlayerCodex/Core/Format.lua", desc = "RestrictionName: any other value echoed",
    old = [==[  if get then return get() end
  return nil]==], new = [==[  if get then return get() end
  return name]==] },
  { id = "SP59", file = "spec/helpers/apis.lua", desc = "Settings fake: the canvas is never shown on display",
    old = [==[    frame:Show()
    refreshCanvas(frame, securecall)]==], new = [==[    refreshCanvas(frame, securecall)]==] },
  { id = "SP60", file = "spec/helpers/apis.lua", desc = "Settings fake: the canvas stays outside the panel",
    old = [==[    frame:SetParent(settings.canvas)
]==], new = [==[]==] },
  { id = "SP61", file = "spec/helpers/apis.lua", desc = "Settings fake: the last canvas is not hidden",
    old = [==[    cat.frame:Hide()
]==], new = [==[]==] },
  { id = "SP62", file = "spec/helpers/apis.lua", desc = "Settings fake: the last canvas keeps its parent",
    old = [==[    cat.frame:SetParent(nil)
]==], new = [==[]==] },
  { id = "SP63", file = "spec/helpers/apis.lua", desc = "Settings fake: display keeps old anchors",
    old = [==[    frame:ClearAllPoints()
    if #cat.layout.anchors > 0 then]==], new = [==[    if #cat.layout.anchors > 0 then]==] },
  { id = "SP64", file = "spec/helpers/apis.lua", desc = "Settings fake: anchor points ignored",
    old = [==[    if #cat.layout.anchors > 0 then]==], new = [==[    if false then]==] },
  { id = "SP65", file = "spec/helpers/apis.lua", desc = "Settings fake: reopening keeps the canvas on display",
    old = [==[    settings.panel:Show()
    clearCanvas()]==], new = [==[    settings.panel:Show()]==] },
  { id = "SP66", file = "spec/helpers/apis.lua", desc = "Settings fake: open refreshes again when already open",
    old = [==[    if settings.panel:IsShown() then return end
]==], new = [==[]==] },
  { id = "SP67", file = "spec/helpers/apis.lua", desc = "Settings fake: OnRefresh errors escape the panel",
    old = [==[      refreshCanvas(cat.frame, securecall)]==], new = [==[      refreshCanvas(cat.frame, function(fn, ...) return fn(...) end)]==] },
  { id = "SP68", file = "spec/helpers/apis.lua", desc = "Settings fake: select works on a closed panel",
    old = [==[    assert(settings.panel:IsShown(), "fake.settings.select: the settings panel is closed")
]==], new = [==[]==] },
  { id = "SP69", file = "spec/helpers/apis.lua", desc = "Settings fake: OpenToCategory displays a category never listed",
    old = [==[      for _, cat in ipairs(settings.added) do
        if cat.ID == id then]==], new = [==[      for _, cat in ipairs(settings.categories) do
        if cat.ID == id then]==] },
  { id = "SP70", file = "spec/helpers/apis.lua", desc = "Settings fake: OpenToCategory refuses a nil ID",
    old = [==[      if id ~= nil and type(id) ~= "number" then]==], new = [==[      if type(id) ~= "number" then]==] },
  { id = "SP71", file = "spec/helpers/apis.lua", desc = "Settings fake: function arguments accepted",
    old = [==[      noFunctions(frame, name)
]==], new = [==[]==] },
  { id = "SP72", file = "spec/helpers/apis.lua", desc = "Settings fake: canvas scripts unchecked at registration",
    old = [==[      if type(frame) == "table" then checkCanvas(frame) end
]==], new = [==[]==] },
  { id = "SP73", file = "spec/helpers/apis.lua", desc = "Settings fake: canvas scripts unchecked when the panel calls them",
    old = [==[    checkCanvas(frame)
    if frame.OnRefresh then call(frame.OnRefresh, frame) end]==], new = [==[    if frame.OnRefresh then call(frame.OnRefresh, frame) end]==] },
  { id = "SP74", file = "spec/helpers/ui.lua", desc = "UICheckButtonTemplate: Text has no $parentText name",
    old = [==[    w.Text = w:CreateFontString(w.name and (w.name .. "Text"), "ARTWORK", "GameFontNormalSmall")]==], new = [==[    w.Text = w:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")]==] },
  { id = "SP75", file = "spec/helpers/ui.lua", desc = "UICheckButtonTemplate: no .text alias",
    old = [==[    w.text = w.Text
]==], new = [==[]==] },
  { id = "SP76", file = "spec/helpers/ui.lua", desc = "UICheckButtonTemplate: no size",
    old = [==[    w:SetSize(32, 32)
    w.Text = ]==], new = [==[    w.Text = ]==] },
  { id = "SP77", file = "spec/helpers/ui.lua", desc = "UICheckButtonTemplate: Text not on the button's right",
    old = [==[    w.Text:SetPoint("LEFT", w, "RIGHT", -2, 0)]==], new = [==[    w.Text:SetPoint("LEFT", w, "LEFT", -2, 0)]==] },
  { id = "SP78", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "a click wrapper takes the game's arguments (SAFE-009: a read before any lock check becomes possible)",
    old = [==[local toggleChat = Guard.Safe(function() toggle("chatIcons", chat) end)]==], new = [==[local toggleChat = Guard.Safe(function(self) toggle("chatIcons", chat) end)]==] },
  { id = "SP79", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "startImport asks the source before the lock check (SAFE-009 order)",
    old = [==[  if Guard.IsChatLocked() or not source then return end]==], new = [==[  if not source or Guard.IsChatLocked() then return end]==] },
  { id = "SP80", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "changed: no frame guard (SetImportSource from an earlier Init fn raises)",
    old = [==[  if pending or not frame or not frame:IsVisible() then return end]==], new = [==[  if pending or not frame:IsVisible() then return end]==] },
  { id = "SP81", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "refreshImport: any tone shows Lifted Green",
    old = [==[  if tone == "positive" then]==], new = [==[  if tone then]==] },
  { id = "SP82", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "the import description not in Warm Muted",
    old = [==[  about:SetTextColor(warmMuted())
]==], new = [==[]==] },
  { id = "SP83", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "the import description does not wrap",
    old = [==[  about:SetWordWrap(true)
]==], new = [==[]==] },
  { id = "SP84", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "the status state in the gold label font (Gold Label White Body)", old = [==[  state = fontString(child, "GameFontHighlightSmall")]==], new = [==[  state = fontString(child, "GameFontNormalSmall")]==] },
  -- TASK-014 validation, iteration 1: the DESIGN.md layout numbers (SP85-SP108), widget parenting (SP109-SP113), the toggle clicks (SP114-SP116)
  -- and the refreshed boxes (SP117-SP119) while restricted, a failed partial build (SP120-SP121) and the SetAtlas fake (SP122-SP123).
  { id = "SP90", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "layout: the title 70 from the left edge, not 7",
    old = [==[title:SetPoint("TOPLEFT", 7, -22)]==], new = [==[title:SetPoint("TOPLEFT", 70, -22)]==] },
  { id = "SP91", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "layout: the title 2 down, not 22",
    old = [==[title:SetPoint("TOPLEFT", 7, -22)]==], new = [==[title:SetPoint("TOPLEFT", 7, -2)]==] },
  { id = "SP92", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "layout: the rule keeps the atlas's own size no more (SetAtlas without useAtlasSize)",
    old = [==[rule:SetAtlas("Options_HorizontalDivider", true)]==], new = [==[rule:SetAtlas("Options_HorizontalDivider", false)]==] },
  { id = "SP93", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "layout: the rule 5 down, not 50 (through the title)", old = [==[  rule:SetPoint("TOPLEFT", 0, -50)]==], new = [==[  rule:SetPoint("TOPLEFT", 0, -5)]==] },
  { id = "SP95", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "layout: the count touches the state's last line (gap 0, not 4) (re-anchored TASK-020)",
    old = [==[count:SetPoint("TOPLEFT", state, "BOTTOMLEFT", 0, -4)]==], new = [==[count:SetPoint("TOPLEFT", state, "BOTTOMLEFT", 0, 0)]==] },
  { id = "SP96", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "layout: the state touches the Status label (gap 0, not 10)", old = [==[  state:SetPoint("TOPLEFT", statusName, "TOPRIGHT", 10, 0)]==], new = [==[  state:SetPoint("TOPLEFT", statusName, "TOPRIGHT", 0, 0)]==] },
  { id = "SP98", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "layout: the description has no width (it runs out of the block on one line)", old = [==[  about:SetWidth(width)
]==], new = [==[]==] },
  { id = "SP103", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "layout: the count in the gold label font", old = [==[  count = fontString(child, "GameFontHighlightSmall")]==], new = [==[  count = fontString(child, "GameFontNormalSmall")]==] },
  { id = "SP104", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "layout: the import button 40 high, not 22",
    old = [==[local UNDER_GAP, BUTTON_H = 8, 22]==], new = [==[local UNDER_GAP, BUTTON_H = 8, 2]==] },
  { id = "SP105", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "layout: the heading 30 from the block's left",
    old = [==[heading:SetPoint("TOPLEFT")]==], new = [==[heading:SetPoint("TOPLEFT", 30, 0)]==] },
  { id = "SP106", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "layout: the description 40 under the heading, not 4",
    old = [==[about:SetPoint("TOPLEFT", heading, "BOTTOMLEFT", 0, -4)]==], new = [==[about:SetPoint("TOPLEFT", heading, "BOTTOMLEFT", 0, -40)]==] },
  { id = "SP107", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "layout: the import button 100 under the description, not 10",
    old = [==[  local rowTop = heading:GetStringHeight() + 4 + about:GetStringHeight() + 10]==], new = [==[  local rowTop = heading:GetStringHeight() + 4 + about:GetStringHeight() + 100]==] },
  { id = "SP108", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "layout: the reason line 60 under the button, not 6",
    old = [==[  reason:SetPoint("TOPLEFT", block, "TOPLEFT", 0, -(below + 6))]==], new = [==[  reason:SetPoint("TOPLEFT", block, "TOPLEFT", 0, -(below + 60))]==] },
  { id = "SP109", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "parenting: the check boxes created with no parent (orphans on the player's screen)", old = [==[CreateFrame("CheckButton", name, child, "UICheckButtonTemplate")]==], new = [==[CreateFrame("CheckButton", name, nil, "UICheckButtonTemplate")]==] },
  { id = "SP110", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "parenting: the import block created with no parent", old = [==[  block = CreateFrame("Frame", nil, child)]==], new = [==[  block = CreateFrame("Frame", nil, nil)]==] },
  { id = "SP111", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "parenting: the import button created under the canvas, not the block",
    old = [==[CreateFrame("Button", "PlayerCodexSettingsImport", block, "UIPanelButtonTemplate")]==], new = [==[CreateFrame("Button", "PlayerCodexSettingsImport", frame, "UIPanelButtonTemplate")]==] },
  { id = "SP112", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "parenting: every font string created on the canvas (the import texts show without a source)",
    old = [==[  return parent:CreateFontString(nil, "ARTWORK", font)]==], new = [==[  return frame:CreateFontString(nil, "ARTWORK", font)]==] },
  { id = "SP113", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "parenting: the rule created on a throwaway frame", old = [==[  local rule = child:CreateTexture(nil, "ARTWORK")]==], new = [==[  local rule = CreateFrame("Frame"):CreateTexture(nil, "ARTWORK")]==] },
  { id = "SP114", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "toggles: a click does nothing while the chat lock is on",
    old = [==[local function toggle(name, box)
]==], new = [==[local function toggle(name, box)
  if Guard.IsChatLocked() then return end
]==] },
  { id = "SP115", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "toggles: only the chat icons click does nothing while the chat lock is on",
    old = [==[local toggleChat = Guard.Safe(function() toggle("chatIcons", chat) end)]==], new = [==[local toggleChat = Guard.Safe(function() if Guard.IsChatLocked() then return end toggle("chatIcons", chat) end)]==] },
  { id = "SP116", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "toggles: only the tooltip notes click does nothing while the chat lock is on",
    old = [==[local toggleTips = Guard.Safe(function() toggle("tooltipNotes", tips) end)]==], new = [==[local toggleTips = Guard.Safe(function() if Guard.IsChatLocked() then return end toggle("tooltipNotes", tips) end)]==] },
  { id = "SP117", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "refresh: both boxes stay stale while the chat lock is on",
    old = [==[  chat:SetChecked(Store.Setting("chatIcons") == true)
  tips:SetChecked(Store.Setting("tooltipNotes") == true)
]==], new = [==[  if not Guard.IsChatLocked() then
    chat:SetChecked(Store.Setting("chatIcons") == true)
    tips:SetChecked(Store.Setting("tooltipNotes") == true)
  end
]==] },
  { id = "SP118", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "refresh: the chat icons box stays stale while the chat lock is on",
    old = [==[  chat:SetChecked(Store.Setting("chatIcons") == true)
]==], new = [==[  if not Guard.IsChatLocked() then chat:SetChecked(Store.Setting("chatIcons") == true) end
]==] },
  { id = "SP119", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "refresh: the tooltip notes box stays stale while the chat lock is on", old = [==[  tips:SetChecked(Store.Setting("tooltipNotes") == true)
  lfg:SetChecked]==], new = [==[  if not Guard.IsChatLocked() then tips:SetChecked(Store.Setting("tooltipNotes") == true) end
  lfg:SetChecked]==] },
  { id = "SP120", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "build: a failed build is retried on the next display (duplicate title and rule)",
    old = [==[  if not started then
    started = true
    build()
  end]==], new = [==[  if not ready then
    build()
  end]==] },
  { id = "SP121", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "build: refresh runs over a half-built panel (no ready check)",
    old = [==[  if not ready then return end -- a build that failed partway leaves no widgets to fill
]==], new = [==[]==] },
  { id = "SP122", file = "spec/helpers/ui.lua", desc = "fake: SetAtlas never takes the atlas size",
    old = [==[self.useAtlasSize = useAtlasSize == true;]==], new = [==[self.useAtlasSize = false;]==] },
  { id = "SP123", file = "spec/helpers/ui.lua", desc = "fake: SetTexture keeps the atlas size flag",
    old = [==[self.atlas = nil; self.useAtlasSize = nil end]==], new = [==[self.atlas = nil end]==] },
  -- TASK-013: ListWindow (LW01-LW75), the fakes (LW76-LW90), the probes its specs then killed (LW91-LW100).
  { id = "LW01", file = "PlayerCodex/UI/ListWindow.lua", desc = "sort: oldest first", old = [==[  if x ~= y then return x > y end]==], new = [==[  if x ~= y then return x < y end]==] },
  { id = "LW02", file = "PlayerCodex/UI/ListWindow.lua", desc = "sort: by key only", old = [==[  if x ~= y then return x > y end
]==], new = [==[]==] },
  { id = "LW03", file = "PlayerCodex/UI/ListWindow.lua", desc = "snapshot: never marked fresh", old = [==[  stale = false
]==], new = [==[]==] },
  { id = "LW04", file = "PlayerCodex/UI/ListWindow.lua", desc = "render: re-reads the store every pass", old = [==[  if stale then snapshot() end]==], new = [==[  snapshot()]==] },
  { id = "LW05", file = "PlayerCodex/UI/ListWindow.lua", desc = "needle: the box text is not vetted", old = [==[  if not Guard.CanRead(text) or type(text) ~= "string" then return "" end]==], new = [==[  if type(text) ~= "string" then return "" end]==] },
  { id = "LW06", file = "PlayerCodex/UI/ListWindow.lua", desc = "needle: not folded", old = [==[  return Util.fold(Util.trim(text))]==], new = [==[  return Util.trim(text)]==] },
  { id = "LW07", file = "PlayerCodex/UI/ListWindow.lua", desc = "needle: not trimmed", old = [==[  return Util.fold(Util.trim(text))]==], new = [==[  return Util.fold(text)]==] },
  { id = "LW08", file = "PlayerCodex/UI/ListWindow.lua", desc = "filter: status toggles ignored", old = [==[    if on[notes[key].status] then]==], new = [==[    if true then]==] },
  { id = "LW09", file = "PlayerCodex/UI/ListWindow.lua", desc = "filter: names not searched", old = [==[        if text.name:find(find, 1, true) or text.comment:find(find, 1, true) then]==], new = [==[        if text.comment:find(find, 1, true) then]==] },
  { id = "LW10", file = "PlayerCodex/UI/ListWindow.lua", desc = "filter: comments not searched", old = [==[        if text.name:find(find, 1, true) or text.comment:find(find, 1, true) then]==], new = [==[        if text.name:find(find, 1, true) then]==] },
  { id = "LW11", file = "PlayerCodex/UI/ListWindow.lua", desc = "filter: the comment search is a pattern", old = [==[text.comment:find(find, 1, true)]==], new = [==[text.comment:find(find)]==] },
  { id = "LW12", file = "PlayerCodex/UI/ListWindow.lua", desc = "hover: the delete control always shows", old = [==[  row.Delete:SetShown(over)]==], new = [==[  row.Delete:SetShown(true)]==] },
  { id = "LW13", file = "PlayerCodex/UI/ListWindow.lua", desc = "hover: no gold wash", old = [==[  row.Wash:SetShown(over)]==], new = [==[  row.Wash:SetShown(false)]==] },
  { id = "LW14", file = "PlayerCodex/UI/ListWindow.lua", desc = "hover: date and preview never make room", old = [==[  local right = over and -30 or -12]==], new = [==[  local right = -12]==] },
  { id = "LW15", file = "PlayerCodex/UI/ListWindow.lua", desc = "row leave: hides the delete while the cursor is on it", old = [==[local onRowLeave = Guard.Safe(function(row)
  if not row:IsMouseOver() then hover(row, false) end]==], new = [==[local onRowLeave = Guard.Safe(function(row)
  hover(row, false)]==] },
  { id = "LW16", file = "PlayerCodex/UI/ListWindow.lua", desc = "row click: opens the first row's note", old = [==[ns.NoteWindow.Open(row.key)]==], new = [==[ns.NoteWindow.Open(shown[1])]==] },
  { id = "LW17", file = "PlayerCodex/UI/ListWindow.lua", desc = "delete: no confirmation", old = [==[  ns.Dialogs.ConfirmDelete(notes[key] and notes[key].name, function() Store.Delete(key) end)]==], new = [==[  Store.Delete(key)]==] },
  { id = "LW18", file = "PlayerCodex/UI/ListWindow.lua", desc = "delete: the confirm deletes the row's key at confirm time", old = [==[function() Store.Delete(key) end)]==], new = [==[function() Store.Delete(button:GetParent().key) end)]==] },
  { id = "LW19", file = "PlayerCodex/UI/ListWindow.lua", desc = "delete tooltip: no text", old = [==[tip(button, L["Delete note"])]==], new = [==[tip(button, "")]==] },
  { id = "LW20", file = "PlayerCodex/UI/ListWindow.lua", desc = "delete tooltip: never hidden", old = [==[  untip(button)
  local row = button:GetParent()]==], new = [==[  local row = button:GetParent()]==] },
  { id = "LW21", file = "PlayerCodex/UI/ListWindow.lua", desc = "row icon: tooltip size", old = [==[  row.Icon:SetSize(Icons.SIZES.row, Icons.SIZES.row)]==], new = [==[  row.Icon:SetSize(Icons.SIZES.tooltip, Icons.SIZES.tooltip)]==] },
  { id = "LW22", file = "PlayerCodex/UI/ListWindow.lua", desc = "row name: gold font", old = [==[row:CreateFontString(nil, "ARTWORK", "GameFontHighlight")]==], new = [==[row:CreateFontString(nil, "ARTWORK", "GameFontNormal")]==] },
  { id = "LW23", file = "PlayerCodex/UI/ListWindow.lua", desc = "row preview: not Preview Ink", old = [==[  row.Preview:SetTextColor(color(Format.Colors.PreviewInk))]==], new = [==[  row.Preview:SetTextColor(color(Format.Colors.WarmMuted))]==] },
  { id = "LW24", file = "PlayerCodex/UI/ListWindow.lua", desc = "row delete: 22 units", old = [==[  row.Delete:SetSize(Icons.SIZES.row, Icons.SIZES.row)]==], new = [==[  row.Delete:SetSize(22, 22)]==] },
  { id = "LW25", file = "PlayerCodex/UI/ListWindow.lua", desc = "no surname: also when Names has no key (Retail)", old = [==[  if k and not full then name]==], new = [==[  if not full then name]==] },
  { id = "LW26", file = "PlayerCodex/UI/ListWindow.lua", desc = "row name: not escaped", old = [==[  local name = Format.Escape(note.name)]==], new = [==[  local name = note.name]==] },
  { id = "LW27", file = "PlayerCodex/UI/ListWindow.lua", desc = "row preview: not escaped", old = [==[  row.Preview:SetText(Format.Escape((Format.Truncate(note.comment, 1, PREVIEW))))]==], new = [==[  row.Preview:SetText((Format.Truncate(note.comment, 1, PREVIEW)))]==] },
  { id = "LW28", file = "PlayerCodex/UI/ListWindow.lua", desc = "row preview: not cut to one line", old = [==[Format.Truncate(note.comment, 1, PREVIEW)]==], new = [==[Format.Truncate(note.comment, 3, PREVIEW)]==] },
  { id = "LW29", file = "PlayerCodex/UI/ListWindow.lua", desc = "row name: no class colour", old = [==[  row.Name:SetTextColor(Format.ClassColor(note.class))]==], new = [==[  row.Name:SetTextColor(1, 1, 1)]==] },
  { id = "LW30", file = "PlayerCodex/UI/ListWindow.lua", desc = "row date: the creation time", old = [==[Format.CompactAge(note.updated, time())]==], new = [==[Format.CompactAge(note.created, time())]==] },
  { id = "LW31", file = "PlayerCodex/UI/ListWindow.lua", desc = "row date: an unknown time shows a 1970 date", old = [==[note.updated > 0 and Format.CompactAge]==], new = [==[Format.CompactAge]==] },
  { id = "LW32", file = "PlayerCodex/UI/ListWindow.lua", desc = "row init: the hover state is lost", old = [==[  hover(row, row:IsMouseOver())]==], new = [==[  hover(row, false)]==] },
  { id = "LW33", file = "PlayerCodex/UI/ListWindow.lua", desc = "toggle: off is not dimmed", old = [==[  if lit then b.Icon:SetVertexColor(1, 1, 1) else b.Icon:SetVertexColor(IDLE, IDLE, IDLE) end]==], new = [==[  b.Icon:SetVertexColor(1, 1, 1)]==] },
  { id = "LW34", file = "PlayerCodex/UI/ListWindow.lua", desc = "toggle: off is not desaturated", old = [==[  b.Icon:SetDesaturated(not lit)]==], new = [==[  b.Icon:SetDesaturated(false)]==] },
  { id = "LW35", file = "PlayerCodex/UI/ListWindow.lua", desc = "toggle: the plate always shows", old = [==[  for _, t in ipairs(b.Plate) do t:SetShown(lit) end]==], new = [==[  for _, t in ipairs(b.Plate) do t:SetShown(true) end]==] },
  { id = "LW36", file = "PlayerCodex/UI/ListWindow.lua", desc = "toggle: keeps the scroll position", old = [==[  paintToggle(b)
  schedule(true)]==], new = [==[  paintToggle(b)
  schedule()]==] },
  { id = "LW37", file = "PlayerCodex/UI/ListWindow.lua", desc = "toggle tooltip: the raw status", old = [==[tip(b, Format.Escape(Marker.Word(b.status)))]==], new = [==[tip(b, b.status)]==] },
  { id = "LW38", file = "PlayerCodex/UI/ListWindow.lua", desc = "strip: no generic copy", old = [==[  return L["Paused while Blizzard restricts addons. Back when it ends."]
end]==], new = [==[  return ""
end]==] },
  { id = "LW39", file = "PlayerCodex/UI/ListWindow.lua", desc = "strip: names the second restriction", old = [==[Guard.ActiveRestrictions()[1]]==], new = [==[Guard.ActiveRestrictions()[2]]==] },
  { id = "LW40", file = "PlayerCodex/UI/ListWindow.lua", desc = "import: the source is asked while locked", old = [==[  local first = not paused and firstEnabled() or nil]==], new = [==[  local first = firstEnabled()]==] },
  { id = "LW41", file = "PlayerCodex/UI/ListWindow.lua", desc = "import: shown though the source says no", old = [==[  if enabled ~= true then area:Hide(); return end
]==], new = [==[]==] },
  { id = "LW42", file = "PlayerCodex/UI/ListWindow.lua", desc = "layout: the strip does not push the rows down (re-anchored TASK-020)",
    old = [==[    top = top + h + STRIP_GAP
]==], new = [==[]==] },
  { id = "LW43", file = "PlayerCodex/UI/ListWindow.lua", desc = "layout: the empty state keeps the list's height (re-anchored TASK-020)",
    old = [==[  local height = empty and math.max(EMPTY_HEIGHT, top + emptyContent() + BOTTOM) or HEIGHT]==], new = [==[  local height = HEIGHT]==] },
  { id = "LW44", file = "PlayerCodex/UI/ListWindow.lua", desc = "layout: search shown on the empty state", old = [==[  search:SetShown(not empty)]==], new = [==[  search:Show()]==] },
  { id = "LW45", file = "PlayerCodex/UI/ListWindow.lua", desc = "render: Options enabled while paused", old = [==[  frame.Options:SetEnabled(not paused)]==], new = [==[  frame.Options:SetEnabled(true)]==] },
  { id = "LW46", file = "PlayerCodex/UI/ListWindow.lua", desc = "count: the filtered rows", old = [==[  frame.Count:SetText(Locale.plural(#keys, "%d notes"))]==], new = [==[  frame.Count:SetText(Locale.plural(#shown, "%d notes"))]==] },
  { id = "LW47", file = "PlayerCodex/UI/ListWindow.lua", desc = "count: no plural form", old = [==[Locale.plural(#keys, "%d notes")]==], new = [==[#keys .. " notes"]==] },
  { id = "LW48", file = "PlayerCodex/UI/ListWindow.lua", desc = "hint: the two copies swapped", old = [==[anyOn() and L["No notes match your search."] or L["Turn on a status filter to see notes."]]==], new = [==[anyOn() and L["Turn on a status filter to see notes."] or L["No notes match your search."]]==] },
  { id = "LW49", file = "PlayerCodex/UI/ListWindow.lua", desc = "render: a filter change keeps the scroll position", old = [==[  local retain = not refilter]==], new = [==[  local retain = true]==] },
  { id = "LW50", file = "PlayerCodex/UI/ListWindow.lua", desc = "schedule: one timer per change", old = [==[  if pending or not frame or not frame:IsShown() then return end]==], new = [==[  if not frame or not frame:IsShown() then return end]==] },
  { id = "LW51", file = "PlayerCodex/UI/ListWindow.lua", desc = "schedule: works while hidden", old = [==[  if pending or not frame or not frame:IsShown() then return end]==], new = [==[  if pending or not frame then return end]==] },
  { id = "LW52", file = "PlayerCodex/UI/ListWindow.lua", desc = "flush: never clears pending", old = [==[  pending = false
  if frame:IsShown() then render() end]==], new = [==[  if frame:IsShown() then render() end]==] },
  { id = "LW53", file = "PlayerCodex/UI/ListWindow.lua", desc = "store: a setting change re-renders", old = [==[  else
    return
  end
  schedule()]==], new = [==[  end
  schedule()]==] },
  { id = "LW54", file = "PlayerCodex/UI/ListWindow.lua", desc = "store: a save does not rebuild", old = [==[  if kind ~= "setting" then
    stale = true
]==], new = [==[  if kind ~= "setting" then
]==] },
  { id = "LW55", file = "PlayerCodex/UI/ListWindow.lua", desc = "Options: no lock check at click", old = [==[  if Guard.IsChatLocked() then return end -- the provisional lock flips without a pass
]==], new = [==[]==] },
  { id = "LW56", file = "PlayerCodex/UI/ListWindow.lua", desc = "Options: opens the panel without a category", old = [==[  if id ~= nil then Settings.OpenToCategory(id) end]==], new = [==[  Settings.OpenToCategory(id)]==] },
  { id = "LW57", file = "PlayerCodex/UI/ListWindow.lua", desc = "import click: no lock check", old = [==[  if Guard.IsChatLocked() or not source then return end
  source.Start(firstId)]==], new = [==[  if not source then return end
  source.Start(firstId)]==] },
  { id = "LW58", file = "PlayerCodex/UI/ListWindow.lua", desc = "import hook: a second source replaces the first", old = [==[  if source or type(s) ~= "table"]==], new = [==[  if type(s) ~= "table"]==] },
  { id = "LW59", file = "PlayerCodex/UI/WindowPosition.lua", desc = "position: the saved point is ignored", old = [==[  local p = w and w[key]]==], new = [==[  local p = nil]==] },
  { id = "LW60", file = "PlayerCodex/UI/ListWindow.lua", desc = "position: centred by default", old = [==[  WindowPosition.Restore(frame, "ListWindow", "RIGHT", UIParent, "CENTER", -180, 0)]==], new = [==[  WindowPosition.Restore(frame, "ListWindow", "CENTER")]==] },
  { id = "LW61", file = "PlayerCodex/UI/ListWindow.lua", desc = "position: never saved", old = [==[    self:StopMovingOrSizing()
    WindowPosition.Save(frame, "ListWindow")]==], new = [==[    self:StopMovingOrSizing()]==] },
  { id = "LW62", file = "PlayerCodex/UI/ListWindow.lua", desc = "close: the template's HideUIPanel (refused in combat)", old = [==[  frame.CloseButton:SetScript("OnClick", close) -- the template's HideUIPanel refuses in combat
]==], new = [==[]==] },
  { id = "LW63", file = "PlayerCodex/UI/ListWindow.lua", desc = "Esc does not close", old = [==[  table.insert(UISpecialFrames, NAME)
]==], new = [==[]==] },
  { id = "LW64", file = "PlayerCodex/UI/ListWindow.lua", desc = "search: replaces the template's handler", old = [==[  search:HookScript("OnTextChanged", onSearch)]==], new = [==[  search:SetScript("OnTextChanged", onSearch)]==] },
  { id = "LW65", file = "PlayerCodex/UI/ListWindow.lua", desc = "rows one unit high (every row gets a frame)", old = [==[  view:SetElementExtent(ROW)]==], new = [==[  view:SetElementExtent(1)]==] },
  { id = "LW66", file = "PlayerCodex/UI/ListWindow.lua", desc = "no Store subscription", old = [==[  Store.OnChange(onStore)
]==], new = [==[]==] },
  { id = "LW67", file = "PlayerCodex/UI/ListWindow.lua", desc = "no Guard subscription", old = [==[  Guard.OnChange(onGuard)
]==], new = [==[]==] },
  { id = "LW68", file = "PlayerCodex/UI/ListWindow.lua", desc = "Open does not render", old = [==[  frame:Raise()
  render()]==], new = [==[  frame:Raise()]==] },
  { id = "LW69", file = "PlayerCodex/UI/ListWindow.lua", desc = "Open does not raise", old = [==[  frame:Raise()
]==], new = [==[]==] },
  { id = "LW70", file = "PlayerCodex/UI/ListWindow.lua", desc = "no slash opener", old = [==[ns.Slash.SetListOpener(ListWindow.Open)]==], new = [==[]==] },
  { id = "LW71", file = "PlayerCodex/PlayerCodex_Mainline.toc", desc = "ListWindow is not in the TOC", old = [==[UI\ListWindow.lua
]==], new = [==[]==] },
  { id = "LW72", file = "PlayerCodex/UI/ListWindow.lua", desc = "strip: a strong tint", old = [==[  tint:SetColorTexture(AMBER_R, AMBER_G, AMBER_B, 0.08)]==], new = [==[  tint:SetColorTexture(AMBER_R, AMBER_G, AMBER_B, 0.8)]==] },
  { id = "LW73", file = "PlayerCodex/UI/ListWindow.lua", desc = "strip: text in the fill hue", old = [==[  strip.Text:SetTextColor(r, g, b)]==], new = [==[  strip.Text:SetTextColor(AMBER_R, AMBER_G, AMBER_B)]==] },
  { id = "LW74", file = "PlayerCodex/UI/ListWindow.lua", desc = "empty: Codex Note not gold", old = [==[    GOLD .. L["Codex Note"] .. "|r"))]==], new = [==[    L["Codex Note"]))]==] },
  { id = "LW75", file = "PlayerCodex/UI/ListWindow.lua", desc = "search: the template's prompt", old = [==[  search.Instructions:SetText(L["Search notes"])
]==], new = [==[]==] },
  { id = "LW76", file = "spec/helpers/scrollbox.lua", desc = "fake range: one row too many", old = [==[  while last < n and reach < visible + offset do]==], new = [==[  while last < n and reach <= visible + offset + step do]==] },
  { id = "LW77", file = "spec/helpers/scrollbox.lua", desc = "fake pool: released frames never reused", old = [==[  local frame = table.remove(pool)]==], new = [==[  local frame = nil]==] },
  { id = "LW78", file = "spec/helpers/scrollbox.lua", desc = "fake: the initializer is called unprotected", old = [==[      box._client.securecall(invoke, box, frame, p.init)]==], new = [==[      invoke(box, frame, p.init)]==] },
  { id = "LW79", file = "spec/helpers/scrollbox.lua", desc = "fake: a nil data provider is taken", old = [==[    if dp == nil then error(]==], new = [==[    if false then error(]==] },
  { id = "LW80", file = "spec/helpers/scrollbox.lua", desc = "fake: the scroll position is always kept", old = [==[    if not retainScrollPosition then self:ScrollToBegin() end
]==], new = [==[]==] },
  { id = "LW81", file = "spec/helpers/scrollbox.lua", desc = "fake: a full update keeps the percentage, not the offset", old = [==[  box.percentage = scrollRange > 0 and clamp(oldOffset / scrollRange) or 0]==], new = [==[  box.percentage = scrollRange > 0 and box.percentage or 0]==] },
  { id = "LW82", file = "spec/helpers/scrollbox.lua", desc = "fake: a released frame stays shown", old = [==[  frame:Hide()
  frame:ClearAllPoints()]==], new = [==[  frame:ClearAllPoints()]==] },
  { id = "LW83", file = "spec/helpers/scrollbox.lua", desc = "fake: the element initializer is not checked (strict_safe)", old = [==[      fake.requireWrapped("ScrollBoxListView:SetElementInitializer", initializer)
]==], new = [==[]==] },
  { id = "LW84", file = "spec/helpers/ui.lua", desc = "fake search box: the prompt stays over typed text", old = [==[      self.Instructions:SetShown(empty)]==], new = [==[      self.Instructions:Show()]==] },
  { id = "LW85", file = "spec/helpers/ui.lua", desc = "fake search box: the clear button keeps the text", old = [==[      box:SetText("")
      box:ClearFocus()]==], new = [==[      box:ClearFocus()]==] },
  { id = "LW86", file = "spec/helpers/ui.lua", desc = "fake hover: parents are not under the cursor", old = [==[    while p do p.mouseOver = true; p = p.parent end]==], new = [==[    if p then p.mouseOver = true end]==] },
  { id = "LW87", file = "spec/helpers/ui.lua", desc = "fake hover: a disabled button gets motion scripts", old = [==[    return w.enabled ~= false or w.motionWhileDisabled == true]==], new = [==[    return true or w.motionWhileDisabled == true]==] },
  { id = "LW88", file = "spec/helpers/ui.lua", desc = "fake ButtonFrameTemplate: inset at the frame's corner", old = [==[    w.Inset:SetPoint("TOPLEFT", 4, -60)]==], new = [==[    w.Inset:SetPoint("TOPLEFT", 0, 0)]==] },
  { id = "LW89", file = "spec/helpers/scrollbox.lua", desc = "fake: no row is under a resting cursor after an update", old = [==[    if cursorY and cursorY >= y and cursorY < y + view.extent then]==], new = [==[    if false then]==] },
  { id = "LW90", file = "spec/helpers/scrollbox.lua", desc = "fake: the cursor rests on the row below", old = [==[cursorY >= y and cursorY < y + view.extent]==], new = [==[cursorY >= y + view.extent and cursorY < y + 2 * view.extent]==] },
  { id = "LW91", file = "PlayerCodex/UI/ListWindow.lua", desc = "closing keeps the search focus", old = [==[  frame:SetScript("OnHide", Guard.Safe(function() search:ClearFocus() end))
]==], new = [==[]==] },
  { id = "LW92", file = "PlayerCodex/UI/ListWindow.lua", desc = "untip hides whoever owns the tooltip", old = [==[  if GameTooltip:IsOwned(owner) then GameTooltip:Hide() end]==], new = [==[  GameTooltip:Hide()]==] },
  { id = "LW93", file = "PlayerCodex/UI/ListWindow.lua", desc = "import line not type-checked", old = [==[  line:SetText(type(found) == "string" and found or "")]==], new = [==[  line:SetText(found)]==] },
  { id = "LW94", file = "PlayerCodex/UI/ListWindow.lua", desc = "scroll bar shown on the empty state", old = [==[  frame.Bar:SetShown(not empty)
]==], new = [==[]==] },
  { id = "LW95", file = "PlayerCodex/UI/ListWindow.lua", desc = "tooltip anchor", old = [==[  GameTooltip:SetOwner(owner, "ANCHOR_RIGHT")]==], new = [==[  GameTooltip:SetOwner(owner, "ANCHOR_LEFT")]==] },
  { id = "LW96", file = "PlayerCodex/UI/ListWindow.lua", desc = "preview at the name's line", old = [==[  row.Preview:SetPoint("TOPLEFT", x, -PREVIEW_TOP)]==], new = [==[  row.Preview:SetPoint("TOPLEFT", x, -4)]==] },
  { id = "LW97", file = "PlayerCodex/UI/ListWindow.lua", desc = "name at x 10", old = [==[  row.Name:SetPoint("TOPLEFT", nameX, -4)]==], new = [==[  row.Name:SetPoint("TOPLEFT", ICON_X, -4)]==] },
  { id = "LW98", file = "PlayerCodex/UI/WindowPosition.lua", desc = "position: x not checked", old = [==[POINTS[p.relativePoint] and finite(p.x) and finite(p.y)]==], new = [==[POINTS[p.relativePoint] and finite(p.y)]==] },
  { id = "LW99", file = "PlayerCodex/UI/WindowPosition.lua", desc = "savePosition without the windows table", old = [==[  if not w then return end
  local point]==], new = [==[  local point]==] },
  { id = "LW100", file = "PlayerCodex/UI/ListWindow.lua", desc = "flush renders while hidden", old = [==[  if frame:IsShown() then render() end]==], new = [==[  render()]==] },
  { id = "LW101", file = "PlayerCodex/UI/ListWindow.lua", desc = "render: the empty state falls through to the filter (no-match hint over it) (re-anchored TASK-020)",
    old = [==[  frame.Hint:Hide()
  if empty then return end
]==], new = [==[  frame.Hint:Hide()
]==] },
  { id = "LW102", file = "PlayerCodex/UI/ListWindow.lua", desc = "search: every note folded again on every keystroke (no cache)", old = [==[  local text = folded[key]
  if not text then]==], new = [==[  local text = nil
  if not text then]==] },
  { id = "LW103", file = "PlayerCodex/UI/ListWindow.lua", desc = "search: the folded text outlives the snapshot (stale after a save)", old = [==[  notes, keys, folded = Store.All(), {}, {}]==], new = [==[  notes, keys = Store.All(), {}]==] },
  { id = "LW104", file = "PlayerCodex/UI/ListWindow.lua", desc = "search: the cached comment is the folded name", old = [==[comment = Util.fold(note.comment) }]==], new = [==[comment = Util.fold(note.name) }]==] },
  { id = "LW105", file = "PlayerCodex/UI/ListWindow.lua", desc = "preview: right edge at the row's vertical centre (negative height)", old = [==[  row.Preview:SetPoint("TOPRIGHT", right, -PREVIEW_TOP)]==], new = [==[  row.Preview:SetPoint("RIGHT", right, 0)]==] },
  { id = "LW106", file = "PlayerCodex/UI/ListWindow.lua", desc = "preview: right edge one unit below the left edge's top", old = [==[  row.Preview:SetPoint("TOPRIGHT", right, -PREVIEW_TOP)]==], new = [==[  row.Preview:SetPoint("TOPRIGHT", right, -PREVIEW_TOP - 1)]==] },
  { id = "LW107", file = "PlayerCodex/UI/ListWindow.lua", desc = "row date one unit lower", old = [==[  row.Date:SetPoint("TOPRIGHT", right, -6)]==], new = [==[  row.Date:SetPoint("TOPRIGHT", right, -5)]==] },
  { id = "LW108", file = "PlayerCodex/UI/ListWindow.lua", desc = "row name wraps onto a second line", old = [==[  row.Name:SetWordWrap(false)
]==], new = [==[]==] },
  { id = "LW109", file = "PlayerCodex/UI/ListWindow.lua", desc = "row preview wraps onto a second line", old = [==[  row.Preview:SetWordWrap(false)
]==], new = [==[]==] },
  { id = "LW110", file = "PlayerCodex/UI/ListWindow.lua", desc = "row date left-aligned", old = [==[  row.Date:SetJustifyH("RIGHT")]==], new = [==[  row.Date:SetJustifyH("LEFT")]==] },
  { id = "LW111", file = "PlayerCodex/UI/ListWindow.lua", desc = "row name right-aligned", old = [==[  row.Name:SetJustifyH("LEFT")]==], new = [==[  row.Name:SetJustifyH("RIGHT")]==] },
  { id = "LW112", file = "PlayerCodex/UI/ListWindow.lua", desc = "row preview right-aligned", old = [==[  row.Preview:SetJustifyH("LEFT")]==], new = [==[  row.Preview:SetJustifyH("RIGHT")]==] },
  { id = "LW113", file = "PlayerCodex/UI/ListWindow.lua", desc = "placement: row.Wash:SetAllPoints() dropped", old = [==[  row.Wash:SetAllPoints()
]==], new = [==[]==] },
  { id = "LW114", file = "PlayerCodex/UI/Hairline.lua", desc = "placement: t:SetPoint(a1) dropped (re-anchored TASK-030: Hairline)", old = [==[  t:SetPoint(a1)
]==], new = [==[]==] },
  { id = "LW115", file = "PlayerCodex/UI/Hairline.lua", desc = "placement: t:SetPoint(a2) dropped (re-anchored TASK-030: Hairline)", old = [==[  t:SetPoint(a2)
]==], new = [==[]==] },
  { id = "LW116", file = "PlayerCodex/UI/Hairline.lua", desc = "placement: an edge is not sized when it is made (re-anchored TASK-030: Hairline)", old = [==[  fit(line)
]==], new = [==[]==] },
  { id = "LW117", file = "PlayerCodex/UI/ListWindow.lua", desc = "placement: fill:SetAllPoints() dropped", old = [==[  fill:SetAllPoints()
]==], new = [==[]==] },
  { id = "LW118", file = "PlayerCodex/UI/ListWindow.lua", desc = "placement: b.Icon:SetPoint('CENTER') dropped", old = [==[  b.Icon:SetPoint("CENTER")
]==], new = [==[]==] },
  { id = "LW119", file = "PlayerCodex/UI/ListWindow.lua", desc = "placement: tint:SetAllPoints() dropped", old = [==[  tint:SetAllPoints()
]==], new = [==[]==] },
  { id = "LW120", file = "PlayerCodex/UI/ListWindow.lua", desc = "placement: bar:SetPoint('LEFT', 8 + (i - 1) * 5, 0) dropped", old = [==[    bar:SetPoint("LEFT", 8 + (i - 1) * 5, 0)
]==], new = [==[]==] },
  { id = "LW121", file = "PlayerCodex/UI/ListWindow.lua", desc = "placement: strip.Text:SetPoint('LEFT', 22, 0) dropped", old = [==[  strip.Text:SetPoint("LEFT", 22, 0)
]==], new = [==[]==] },
  { id = "LW122", file = "PlayerCodex/UI/ListWindow.lua", desc = "placement: strip.Text:SetWidth(STRIP_TEXT) dropped (re-anchored TASK-020: was its RIGHT point)",
    old = [==[  strip.Text:SetWidth(STRIP_TEXT) -- a SetWidth, so its wrapped height reads at once
]==], new = [==[]==] },
  { id = "LW123", file = "PlayerCodex/UI/ListWindow.lua", desc = "placement: strip.Text:SetJustifyH('LEFT') dropped", old = [==[  strip.Text:SetJustifyH("LEFT")
]==], new = [==[]==] },
  { id = "LW124", file = "PlayerCodex/UI/ListWindow.lua", desc = "placement: strip.Text:SetMaxLines(2) dropped (re-anchored TASK-020: was SetWordWrap(false))",
    old = [==[  strip.Text:SetMaxLines(2) -- a long translation wraps (LOC-006)
]==], new = [==[]==] },
  { id = "LW125", file = "PlayerCodex/UI/ListWindow.lua", desc = "placement: empty:SetAllPoints() dropped", old = [==[  empty:SetAllPoints()
]==], new = [==[]==] },
  { id = "LW126", file = "PlayerCodex/UI/ListWindow.lua", desc = "placement: t:SetPoint('TOP', (i - 2) * (Icons.SIZES.empty + 8), -36) dropped", old = [==[    t:SetPoint("TOP", (i - 2) * (Icons.SIZES.empty + 8), -36)
]==], new = [==[]==] },
  { id = "LW127", file = "PlayerCodex/UI/ListWindow.lua", desc = "placement: empty.Title:SetPoint('TOP', 0, -70) dropped", old = [==[  empty.Title:SetPoint("TOP", 0, -70)
]==], new = [==[]==] },
  { id = "LW128", file = "PlayerCodex/UI/ListWindow.lua", desc = "placement: empty.Text:SetPoint('TOP', empty.Title, 'BOTTOM', 0, -6) dropped", old = [==[  empty.Text:SetPoint("TOP", empty.Title, "BOTTOM", 0, -6)
]==], new = [==[]==] },
  { id = "LW129", file = "PlayerCodex/UI/ListWindow.lua", desc = "placement: empty.Text:SetWidth(AREA_LINE) dropped (re-anchored TASK-020)",
    old = [==[  empty.Text:SetWidth(AREA_LINE)
]==], new = [==[]==] },
  { id = "LW130", file = "PlayerCodex/UI/ListWindow.lua", desc = "placement: area:SetPoint('TOP', empty.Text, 'BOTTOM', 0, -12) dropped", old = [==[  area:SetPoint("TOP", empty.Text, "BOTTOM", 0, -12)
]==], new = [==[]==] },
  { id = "LW131", file = "PlayerCodex/UI/ListWindow.lua", desc = "placement: the import area's SetSize dropped (re-anchored TASK-020: was 280 x 40)",
    old = [==[  area:SetSize(WIDTH - 2 * EDGE - 28, 26) -- the button may be wider than the copy; refreshImport sets the height
]==], new = [==[]==] },
  { id = "LW132", file = "PlayerCodex/UI/ListWindow.lua", desc = "placement: area.Button:SetPoint('TOP') dropped", old = [==[  area.Button:SetPoint("TOP")
]==], new = [==[]==] },
  { id = "LW133", file = "PlayerCodex/UI/ListWindow.lua", desc = "placement: area.Line:SetPoint('TOP', area.Button, 'BOTTOM', 0, -4) dropped", old = [==[  line:SetPoint("TOP", b, "BOTTOM", 0, -4)
]==], new = [==[]==] },
  { id = "LW134", file = "PlayerCodex/UI/ListWindow.lua", desc = "placement: scrollBox:SetPoint('TOPLEFT') dropped", old = [==[  scrollBox:SetPoint("TOPLEFT")
]==], new = [==[]==] },
  { id = "LW135", file = "PlayerCodex/UI/ListWindow.lua", desc = "placement: frame.Bar:SetPoint('TOPLEFT', scrollBox, 'TOPRIGHT', 3, -6) dropped", old = [==[  frame.Bar:SetPoint("TOPLEFT", scrollBox, "TOPRIGHT", 3, -6)
]==], new = [==[]==] },
  { id = "LW136", file = "PlayerCodex/UI/ListWindow.lua", desc = "placement: frame.Bar:SetPoint('BOTTOMLEFT', scrollBox, 'BOTTOMRIGHT', 3, 6) dropped", old = [==[  frame.Bar:SetPoint("BOTTOMLEFT", scrollBox, "BOTTOMRIGHT", 3, 6)
]==], new = [==[]==] },
  { id = "LW137", file = "PlayerCodex/UI/ListWindow.lua", desc = "placement: frame.Hint:SetPoint('CENTER') dropped", old = [==[  frame.Hint:SetPoint("CENTER")
]==], new = [==[]==] },
  { id = "LW138", file = "PlayerCodex/UI/WindowPosition.lua", desc = "restore: the frame keeps the anchors it had", old = [==[  frame:ClearAllPoints()
]==], new = [==[]==] },
  { id = "LW139", file = "PlayerCodex/UI/ListWindow.lua", desc = "placement: empty title one unit lower", old = [==[  empty.Title:SetPoint("TOP", 0, -70)]==], new = [==[  empty.Title:SetPoint("TOP", 0, -71)]==] },
  { id = "LW140", file = "PlayerCodex/UI/ListWindow.lua", desc = "placement: empty icons 9 apart instead of 8", old = [==[(Icons.SIZES.empty + 8)]==], new = [==[(Icons.SIZES.empty + 9)]==] },
  { id = "LW141", file = "PlayerCodex/UI/ListWindow.lua", desc = "placement: scroll bar 4 from the list", old = [==["TOPRIGHT", 3, -6)]==], new = [==["TOPRIGHT", 4, -6)]==] },
  { id = "LW142", file = "PlayerCodex/UI/ListWindow.lua", desc = "placement: strip pause bars 6 apart", old = [==[8 + (i - 1) * 5, 0)]==], new = [==[8 + (i - 1) * 6, 0)]==] },
  { id = "F93", file = "spec/helpers/ui.lua", desc = "fake SetFocus: OnEditFocusGained is not run", old = [==[  self.focused = true
  run(self, "OnEditFocusGained")]==], new = [==[  self.focused = true]==] },
  { id = "F94", file = "spec/helpers/ui.lua", desc = "fake SetFocus: the box that had the focus is not told it lost it", old = [==[      w.focused = false
      run(w, "OnEditFocusLost")]==], new = [==[      w.focused = false]==] },
  { id = "F95", file = "spec/helpers/ui.lua", desc = "fake SetFocus: the box that had the focus keeps it", old = [==[    if w.focused then
      w.focused = false]==], new = [==[    if false then
      w.focused = false]==] },
  { id = "F96", file = "spec/helpers/ui.lua", desc = "fake ClearFocus: OnEditFocusLost is not run", old = [==[  self.focused = false
  run(self, "OnEditFocusLost")]==], new = [==[  self.focused = false]==] },
  { id = "F97", file = "spec/helpers/ui.lua", desc = "fake ClearFocus: OnEditFocusLost runs on a box without the focus", old = [==[function W:ClearFocus()
  if not self.focused then return end
]==], new = [==[function W:ClearFocus()
]==] },
  { id = "F98", file = "spec/helpers/ui.lua", desc = "fake SetFocus: OnEditFocusGained runs again on a box that has the focus", old = [==[  if self.focused then return end
  for _, w in ipairs(self._client.widgets) do]==], new = [==[  for _, w in ipairs(self._client.widgets) do]==] },
  { id = "F99", file = "spec/helpers/ui.lua", desc = "fake search box: the clear button needs focus and text", old = [==[self.clearButton:SetShown(self:HasFocus() or not empty)]==], new = [==[self.clearButton:SetShown(self:HasFocus() and not empty)]==] },
  { id = "F100", file = "spec/helpers/ui.lua", desc = "fake search box: the clear button follows the text only", old = [==[self.clearButton:SetShown(self:HasFocus() or not empty)]==], new = [==[self.clearButton:SetShown(not empty)]==] },
  { id = "F101", file = "spec/helpers/ui.lua", desc = "fake search box: the clear button follows the focus only", old = [==[self.clearButton:SetShown(self:HasFocus() or not empty)]==], new = [==[self.clearButton:SetShown(self:HasFocus())]==] },
  { id = "F102", file = "spec/helpers/ui.lua", desc = "fake hover: the frame under the cursor is left again when hovered again", old = [==[if last and last ~= w and motion(last) then]==], new = [==[if last and motion(last) then]==] },
  { id = "F103", file = "spec/helpers/ui.lua", desc = "fake hover: the frame under the cursor is entered again when hovered again", old = [==[if w and last ~= w and motion(w) then]==], new = [==[if w and motion(w) then]==] },
  { id = "F104", file = "spec/helpers/scrollbox.lua", desc = "fake pool: the first released frame is reused first", old = [==[  local frame = table.remove(pool)]==], new = [==[  local frame = table.remove(pool, 1)]==] },
  { id = "F105", file = "spec/helpers/scrollbox.lua", desc = "fake: the row under a resting cursor does not take the mouse focus", old = [==[      box._client.mouseFocus = frame
]==], new = [==[      box._client.mouseFocus = box._client.mouseFocus
]==] },
  { id = "F106", file = "spec/helpers/ui.lua", desc = "fake Hide: a frame hidden under the cursor keeps the mouse focus", old = [==[    if self._client.mouseFocus == self then self._client.mouseFocus = nil end
]==], new = [==[]==] },
  -- TASK-015: Import (CI01-CI67 and CI89-CI104; CI83 is the list window's hand-off), its popups (CI68-CI76), English plural forms (CI77-CI80), Store byte ceiling (CI81-CI82).
  { id = "CI03", file = "PlayerCodex/Core/Import.lua", desc = "the read limit is a billion keys",
    old = [==[Import.MAX_READS = 20000]==], new = [==[Import.MAX_READS = 1e9]==] },
  { id = "CI04", file = "PlayerCodex/Core/Importers/CharacterNotes.lua", desc = "collect: no read limit",
    old = [==[    if left <= 0 then return 0 end
]==], new = [==[]==] },
  { id = "CI05", file = "PlayerCodex/Core/Importers/CharacterNotes.lua", desc = "collect: a read is not counted",
    old = [==[    left = left - 1
]==], new = [==[]==] },
  { id = "CI06", file = "PlayerCodex/Core/Importers/CharacterNotes.lua", desc = "collect: a key is not vetted (DR-010)",
    old = [==[    if Guard.CanRead(k) and not (skip and rawget(skip, k) ~= nil) then]==], new = [==[    if not (skip and rawget(skip, k) ~= nil) then]==] },
  { id = "CI07", file = "PlayerCodex/Core/Importers/CharacterNotes.lua", desc = "collect: a rated name with a note counts twice (no union)",
    old = [==[    if Guard.CanRead(k) and not (skip and rawget(skip, k) ~= nil) then]==], new = [==[    if Guard.CanRead(k) then]==] },
  { id = "CI08", file = "PlayerCodex/Core/Importers/CharacterNotes.lua", desc = "collect: a key that is no string is not an entry",
    old = [==[      if type(k) == "string" then strings[#strings + 1] = k else others[#others + 1] = k end]==], new = [==[      if type(k) == "string" then strings[#strings + 1] = k end]==] },
  { id = "CI09", file = "PlayerCodex/Core/Importers/CharacterNotes.lua", desc = "ordered: not sorted (first-wins follows the table's order)",
    old = [==[  table.sort(strings)
]==], new = [==[]==] },
  { id = "CI10", file = "PlayerCodex/Core/Importers/CharacterNotes.lua", desc = "ordered: the keys that are no strings are dropped",
    old = [==[  for _, k in ipairs(others) do strings[#strings + 1] = k end
]==], new = [==[]==] },
  { id = "CI11", file = "PlayerCodex/Core/Importers/CharacterNotes.lua", desc = "walk: reads the wrong section",
    old = [==[tableOf(rawget(cnDB, "realm"))]==], new = [==[tableOf(rawget(cnDB, "realms"))]==] },
  { id = "CI12", file = "PlayerCodex/Core/Importers/CharacterNotes.lua", desc = "walk: ratings without a note are not entries",
    old = [==[      left = collect(ratings, notes, names, odd, left)
]==], new = [==[]==] },
  { id = "CI13", file = "PlayerCodex/Core/Importers/CharacterNotes.lua", desc = "walk: note and rating swapped",
    old = [==[        visit(bucket, name, notes and rawget(notes, name), ratings and rawget(ratings, name))]==], new = [==[        visit(bucket, name, ratings and rawget(ratings, name), notes and rawget(notes, name))]==] },
  { id = "CI14", file = "PlayerCodex/Core/Importers/CharacterNotes.lua", desc = "walk: indexes a bucket (runs its __index)",
    old = [==[      local notes, ratings = tableOf(rawget(b, "notes")), tableOf(rawget(b, "ratings"))]==], new = [==[      local notes, ratings = tableOf(b.notes), tableOf(b.ratings)]==] },
  { id = "CI15", file = "PlayerCodex/Core/Importers/CharacterNotes.lua", desc = "walk: indexes the Character Notes table (runs its __index)",
    old = [==[tableOf(rawget(cnDB, "realm"))]==], new = [==[tableOf(cnDB.realm)]==] },
  { id = "CI16", file = "PlayerCodex/Core/Importers/CharacterNotes.lua", desc = "walk: indexes the notes for a rating-only name (runs its __index)",
    old = [==[notes and rawget(notes, name), ratings]==], new = [==[notes and notes[name], ratings]==] },
  { id = "CI17", file = "PlayerCodex/Core/Importers/CharacterNotes.lua", desc = "collect: indexes the notes to skip (runs its __index)",
    old = [==[(skip and rawget(skip, k) ~= nil)]==], new = [==[(skip and skip[k] ~= nil)]==] },
  { id = "CI18", file = "PlayerCodex/Core/Importers/CharacterNotes.lua", desc = "tableOf: not vetted (DR-010)",
    old = [==[  if Guard.CanRead(v) and type(v) == "table" then return v end]==], new = [==[  if type(v) == "table" then return v end]==] },
  { id = "CI20", file = "PlayerCodex/Core/Import.lua", desc = "short: a 128-byte name is refused",
    old = [==[  if #v > LONGEST then return false end]==], new = [==[  if #v >= LONGEST then return false end]==] },
  { id = "CI22", file = "PlayerCodex/Core/Importers/CharacterNotes.lua", desc = "textOf: an empty note is text",
    old = [==[  if Guard.CanRead(note) and type(note) == "string" and note ~= "" then return note end]==], new = [==[  if Guard.CanRead(note) and type(note) == "string" then return note end]==] },
  { id = "CI23", file = "PlayerCodex/Core/Importers/CharacterNotes.lua", desc = "textOf: not vetted (DR-010)",
    old = [==[  if Guard.CanRead(note) and type(note) == "string" and note ~= "" then return note end]==], new = [==[  if type(note) == "string" and note ~= "" then return note end]==] },
  { id = "CI24", file = "PlayerCodex/Core/Importers/CharacterNotes.lua", desc = "statusOf: not vetted (DR-010)",
    old = [==[  if not Guard.CanRead(rating) then return nil end
]==], new = [==[]==] },
  { id = "CI25", file = "PlayerCodex/Core/Importers/CharacterNotes.lua", desc = "ratings: -1 and 1 swapped (IMP-006)",
    old = [==[local STATUSES = { [-1] = "negative", [0] = "neutral", [1] = "positive" }]==], new = [==[local STATUSES = { [-1] = "positive", [0] = "neutral", [1] = "negative" }]==] },
  { id = "CI26", file = "PlayerCodex/Core/Importers/CharacterNotes.lua", desc = "ratings: 0 is no rating",
    old = [==[[0] = "neutral", ]==], new = [==[]==] },
  { id = "CI30", file = "PlayerCodex/Core/Importers/CharacterNotes.lua", desc = "keyOf: the bucket's realm even after a written one",
    old = [==[  if surnames or type(name) ~= "string" or hasRealm(name) then return nil end]==], new = [==[  if surnames or type(name) ~= "string" then return nil end]==] },
  { id = "CI31", file = "PlayerCodex/Core/Import.lua", desc = "keyOf: a bucket that is no realm falls back to the player's realm",
    old = [==[  if not name or second == false then return nil end]==], new = [==[  if not name then return nil end
  if second == false then second = nil end]==] },
  { id = "CI32", file = "PlayerCodex/Core/Import.lua", desc = "keyOf: a realm-less name takes the player's realm (IMP-013)",
    old = [==[  local key, has = Names.FromParts(name, second)]==], new = [==[  local key, has = Names.Key(name)]==] },
  { id = "CI33", file = "PlayerCodex/Core/Import.lua", desc = "keyOf: shown without the bucket's realm",
    old = [==[  return key, Names.Display(name, second), has]==], new = [==[  return key, Names.Display(name), has]==] },
  { id = "CI36", file = "PlayerCodex/Core/Import.lua", desc = "Plan: found not counted",
    old = [==[  plan.found = #plan.toImport + plan.skippedExisting + plan.skippedDuplicates + plan.skippedInvalid]==], new = [==[  plan.found = #plan.toImport]==] },
  { id = "CI37", file = "PlayerCodex/Core/Importers/CharacterNotes.lua", desc = "Plan: a note needs both text and a rating",
    old = [==[    if comment == nil and status == nil then]==], new = [==[    if comment == nil or status == nil then]==] },
  { id = "CI40", file = "PlayerCodex/Core/Import.lua", desc = "Plan: duplicates are not detected (IMP-008)",
    old = [==[    elseif seen[key] then]==], new = [==[    elseif false then]==] },
  { id = "CI41", file = "PlayerCodex/Core/Import.lua", desc = "Plan: asks the bound Store, not the store it is given",
    old = [==[      if store.Get(key) ~= nil then]==], new = [==[      if Store.Get(key) ~= nil then]==] },
  { id = "CI42", file = "PlayerCodex/Core/Import.lua", desc = "Plan: existing notes are planned (IMP-007)",
    old = [==[      if store.Get(key) ~= nil then]==], new = [==[      if false then]==] },
  { id = "CI43", file = "PlayerCodex/Core/Importers/CharacterNotes.lua", desc = "Plan: a note without a rating is positive (IMP-006)",
    old = [==[status = status or "neutral",]==], new = [==[status = status or "positive",]==] },
  { id = "CI44", file = "PlayerCodex/Core/Import.lua", desc = "Plan: a rating alone has no comment string",
    old = [==[    comment = ""
  elseif type(comment) == "string" then]==], new = [==[    comment = nil
  elseif type(comment) == "string" then]==] },
  { id = "CI45", file = "PlayerCodex/Core/Import.lua", desc = "Plan: surnameless inverted",
    old = [==[surnameless = not has }]==], new = [==[surnameless = has }]==] },
  { id = "CI46", file = "PlayerCodex/Core/Import.lua", desc = "Apply: the lock is ignored (IMP-003)",
    old = [==[  if Guard.IsChatLocked() then return nil end
]==], new = [==[]==] },
  { id = "CI47", file = "PlayerCodex/Core/Import.lua", desc = "Apply: overwrites a note saved since the preview (IMP-007)",
    old = [==[    if Store.Get(e.key) == nil
      and Store.Save(]==], new = [==[    if Store.Save(]==] },
  { id = "CI48", file = "PlayerCodex/Core/Import.lua", desc = "Apply: stored as the codex's own (DATA-008)",
    old = [==[comment = e.comment, source = sourceId }) then]==], new = [==[comment = e.comment, source = "codex" }) then]==] },
  { id = "CI49", file = "PlayerCodex/Core/Import.lua", desc = "Apply: the name is not stored",
    old = [==[{ name = e.name, status = e.status,]==], new = [==[{ status = e.status,]==] },
  { id = "CI50", file = "PlayerCodex/Core/Import.lua", desc = "Apply: imported notes are not counted",
    old = [==[      imported = imported + 1
]==], new = [==[]==] },
  { id = "CI52", file = "PlayerCodex/Core/Import.lua", desc = "state: enabled with nothing found",
    old = [==[  return found > 0, Locale.plural(]==], new = [==[  return true, Locale.plural(]==] },
  { id = "CI53", file = "PlayerCodex/Core/Import.lua", desc = "state: green even with nothing found",
    old = [==[found > 0 and "positive" or nil]==], new = [==["positive"]==] },
  { id = "CI54", file = "PlayerCodex/Core/Import.lua", desc = "state: no reload hint when not loaded",
    old = [==[    return false, Locale.format("%s isn't loaded. Enable it in the AddOns list, type /reload, then import.", s.label)]==], new = [==[    return false]==] },
  { id = "CI55", file = "PlayerCodex/Core/Import.lua", desc = "start: no lock or loaded check (SAFE-009)",
    old = [==[local function start(id)
  if Guard.IsChatLocked() then return end
]==], new = [==[local function start(id)
]==] },
  { id = "CI56", file = "PlayerCodex/Core/Import.lua", desc = "start: plans in the realm form on Forever",
    old = [==[surnames = Client.UsesSurnames() }]==], new = [==[surnames = false }]==] },
  { id = "CI60", file = "PlayerCodex/Core/Import.lua", desc = "confirm: the summary's skipped count from the plan, not the import",
    old = [==[ns.Dialogs.ImportDone(imported, plan.found - imported)]==], new = [==[ns.Dialogs.ImportDone(imported, plan.found - count)]==] },
  { id = "CI61", file = "PlayerCodex/Core/Import.lua", desc = "confirm: a summary while locked",
    old = [==[    if imported then ns.Dialogs.ImportDone(]==], new = [==[    if true then ns.Dialogs.ImportDone(]==] },
  { id = "CI62", file = "PlayerCodex/Core/Import.lua", desc = "Source: a failing State enables the button",
    old = [==[State = Guard.Safe(state, false)]==], new = [==[State = Guard.Safe(state, true)]==] },
  { id = "CI63", file = "PlayerCodex/Core/Import.lua", desc = "Source: Start unwrapped (DR-005)",
    old = [==[Start = Guard.Safe(start) }]==], new = [==[Start = start }]==] },
  { id = "CI64", file = "PlayerCodex/Core/Import.lua", desc = "the Settings panel never gets the source",
    old = [==[  if ns.SettingsPanel then ns.SettingsPanel.SetImportSource(Import.Source) end
]==], new = [==[]==] },
  { id = "CI65", file = "PlayerCodex/Core/Import.lua", desc = "a missing list window raises at login",
    old = [==[  if ns.ListWindow then ns.ListWindow.SetImportSource(Import.Source) end]==], new = [==[  ns.ListWindow.SetImportSource(Import.Source)]==] },
  { id = "CI66", file = "PlayerCodex/Core/Import.lua", desc = "hands the source over at file load instead of through Init",
    old = [==[ns.Init.Register("Import", function()]==], new = [==[(function(f) f() end)(function()]==] },
  { id = "CI67", file = "PlayerCodex/PlayerCodex_Mainline.toc", desc = "Import is not in the TOC",
    old = [==[Core\Import.lua
]==], new = [==[]==] },
  { id = "CI68", file = "PlayerCodex/UI/Dialogs.lua", desc = "preview: the count to import in the fill hue (Two-Tone)",
    old = [==[Icons.TextColor("positive")]==], new = [==[Icons.FillColor("positive")]==] },
  { id = "CI69", file = "PlayerCodex/UI/Dialogs.lua", desc = "preview: the skipped line in white",
    old = [==[colored(existingLine(plan), muted.r, muted.g, muted.b)]==], new = [==[colored(existingLine(plan), 1, 1, 1)]==] },
  { id = "CI70", file = "PlayerCodex/UI/Dialogs.lua", desc = "preview: the skipped line shows the count to import",
    old = [==[  return Locale.plural(plan.skippedExisting, "%d you already have will be skipped.")]==], new = [==[  return Locale.plural(#plan.toImport, "%d you already have will be skipped.")]==] },
  { id = "CI71", file = "PlayerCodex/UI/Dialogs.lua", desc = "import popup: Cancel first (Blizzard Order)",
    old = [==[    button1 = L["Import"],
    button2 = L["Cancel"],]==], new = [==[    button1 = L["Cancel"],
    button2 = L["Import"],]==] },
  { id = "CI72", file = "PlayerCodex/UI/Dialogs.lua", desc = "import popup: no OnAccept (nothing imports)",
    old = [==[    button2 = L["Cancel"],
    OnAccept = accept,
    hideOnEscape = true,
    whileDead = true,
  }
  -- One button]==], new = [==[    button2 = L["Cancel"],
    hideOnEscape = true,
    whileDead = true,
  }
  -- One button]==] },
  { id = "CI73", file = "PlayerCodex/UI/Dialogs.lua", desc = "import popup: refused while dead",
    old = [==[    OnAccept = accept,
    hideOnEscape = true,
    whileDead = true,
  }
  -- One button]==], new = [==[    OnAccept = accept,
    hideOnEscape = true,
  }
  -- One button]==] },
  { id = "CI74", file = "PlayerCodex/UI/Dialogs.lua", desc = "result popup: a Cancel button too",
    old = [==[    button1 = L["Okay"],
]==], new = [==[    button1 = L["Okay"],
    button2 = L["Cancel"],
]==] },
  { id = "CI75", file = "PlayerCodex/UI/Dialogs.lua", desc = "result popup: Esc does not close it",
    old = [==[    button1 = L["Okay"],
    hideOnEscape = true,]==], new = [==[    button1 = L["Okay"],]==] },
  { id = "CI76", file = "PlayerCodex/UI/Dialogs.lua", desc = "summary: one line, no break",
    old = [==[Locale.plural(imported, "Imported %d notes.") .. "\n"]==], new = [==[Locale.plural(imported, "Imported %d notes.") .. " "]==] },
  { id = "CI77", file = "PlayerCodex/Locales/Locale.lua", desc = "English: 'Imported 1 notes.'",
    old = [==[{ one = "Imported %d note.", other]==], new = [==[{ one = "Imported %d notes.", other]==] },
  { id = "CI78", file = "PlayerCodex/Locales/Locale.lua", desc = "English: '1 notes found in Character Notes'",
    old = [==[{ one = "%d note found in %s",]==], new = [==[{ one = "%d notes found in %s",]==] },
  { id = "CI79", file = "PlayerCodex/Locales/Locale.lua", desc = "English: 'All 1 notes are already in your codex.'",
    old = [==[    one = "Nothing new to import. Your %d note is already in your codex.",]==], new = [==[    one = "Nothing new to import. All %d notes are already in your codex.",]==] },
  { id = "CI80", file = "PlayerCodex/Locales/Locale.lua", desc = "English: 'Found 1 notes in Character Notes.'",
    old = [==[{ one = "Found %d note in %s.",]==], new = [==[{ one = "Found %d notes in %s.",]==] },
  { id = "CI81", file = "PlayerCodex/Core/Store.lua", desc = "capped: a 3-byte ceiling cuts 4-byte characters",
    old = [==[  if #s > 4 * n then s = s:sub(1, 4 * n) end]==], new = [==[  if #s > 3 * n then s = s:sub(1, 3 * n) end]==] },
  { id = "CI82", file = "PlayerCodex/Core/Store.lua", desc = "capped: no byte ceiling (malformed text stored whole, O(bytes))",
    old = [==[  if #s > 4 * n then s = s:sub(1, 4 * n) end
]==], new = [==[]==] },
  -- TASK-015 executor probes that first SURVIVED, killed by PL11, PL12, RT2 ("Anduin-."), NO3 and PL13.
  { id = "CI83", file = "PlayerCodex/Core/Import.lua", desc = "the list window never gets the source (LIST-011)",
    old = [==[  if ns.ListWindow then ns.ListWindow.SetImportSource(Import.Source) end
]==], new = [==[]==] },
  { id = "CI84", file = "PlayerCodex/Core/Importers/CharacterNotes.lua", desc = "ordered: the keys that are no strings come first (a stray bucket wins on Forever)",
    old = [==[  table.sort(strings)
  for _, k in ipairs(others) do strings[#strings + 1] = k end
  return strings]==], new = [==[  table.sort(strings)
  for _, k in ipairs(strings) do others[#others + 1] = k end
  return others]==] },
  { id = "CI85", file = "PlayerCodex/Core/Import.lua", desc = "Apply: counts a save the store refused",
    old = [==[    if Store.Get(e.key) == nil
      and Store.Save(e.key, { name = e.name, status = e.status, comment = e.comment, source = sourceId }) then
      imported = imported + 1
    end]==], new = [==[    if Store.Get(e.key) == nil then
      Store.Save(e.key, { name = e.name, status = e.status, comment = e.comment, source = sourceId })
      imported = imported + 1
    end]==] },
  { id = "CI86", file = "PlayerCodex/Core/Importers/CharacterNotes.lua", desc = "keyOf: a written realm of periods counts as a realm (the player's, not the bucket's)",
    old = [==[realm:find("[^%s%-%.]") ~= nil]==], new = [==[realm:find("[^%s%-]") ~= nil]==] },
  { id = "CI87", file = "PlayerCodex/UI/Dialogs.lua", desc = "result popup: refused while dead",
    old = [==[    button1 = L["Okay"],
    hideOnEscape = true,
    whileDead = true,]==], new = [==[    button1 = L["Okay"],
    hideOnEscape = true,]==] },
  { id = "CI88", file = "PlayerCodex/Core/Import.lua", desc = "start: the Forever form on any Forever client, not Names' form",
    old = [==[surnames = Client.UsesSurnames() }]==], new = [==[surnames = Client.IS_FOREVER }]==] },
  -- TASK-015 validation (test-quality review, iteration 1): the fresh mutants that SURVIVED the whole
  -- suite. CI89-CI93 the read budget across buckets and tables, CI94-CI96 the shapes a saved
  -- bucket really has (ratings only, an empty note with a rating, a note of false), CI97-CI99 the
  -- popups' `shown`, CI100-CI101 the store's byte ceiling, CI102-CI103 Apply's contract, CI104 Available.
  { id = "CI89", file = "PlayerCodex/Core/Importers/CharacterNotes.lua", desc = "walk: a ratings table's reads are not charged to the budget (the next bucket restarts with the notes-only remainder)",
    old = [==[      left = collect(ratings, notes, names, odd, left)]==], new = [==[      collect(ratings, notes, names, odd, left)]==] },
  { id = "CI90", file = "PlayerCodex/Core/Importers/CharacterNotes.lua", desc = "walk: a notes table's reads are not charged to the budget",
    old = [==[      left = collect(notes, nil, names, odd, left)]==], new = [==[      collect(notes, nil, names, odd, left)]==] },
  { id = "CI91", file = "PlayerCodex/Core/Importers/CharacterNotes.lua", desc = "walk: every bucket's notes start with the full budget",
    old = [==[      left = collect(notes, nil, names, odd, left)]==], new = [==[      left = collect(notes, nil, names, odd, Import.MAX_READS)]==] },
  { id = "CI92", file = "PlayerCodex/Core/Importers/CharacterNotes.lua", desc = "collect: only a readable key is charged, so a flood of unreadable keys is free",
    old = [==[    left = left - 1
    if Guard.CanRead(k) and not (skip and rawget(skip, k) ~= nil) then]==], new = [==[    if Guard.CanRead(k) then left = left - 1 end
    if Guard.CanRead(k) and not (skip and rawget(skip, k) ~= nil) then]==] },
  { id = "CI93", file = "PlayerCodex/Core/Importers/CharacterNotes.lua", desc = "collect: a ratings key its notes table has is not charged",
    old = [==[    left = left - 1
    if Guard.CanRead(k) and not (skip and rawget(skip, k) ~= nil) then]==], new = [==[    if not (skip and rawget(skip, k) ~= nil) then left = left - 1 end
    if Guard.CanRead(k) and not (skip and rawget(skip, k) ~= nil) then]==] },
  { id = "CI94", file = "PlayerCodex/Core/Importers/CharacterNotes.lua", desc = "collect: a name whose note is false is no longer skipped as the notes' own (counted twice)",
    old = [==[not (skip and rawget(skip, k) ~= nil)]==], new = [==[not (skip and rawget(skip, k))]==] },
  { id = "CI95", file = "PlayerCodex/Core/Importers/CharacterNotes.lua", desc = "walk: a bucket without a notes table loses its ratings (IMP-006)",
    old = [==[notes and rawget(notes, name), ratings and rawget(ratings, name))]==], new = [==[notes and rawget(notes, name), notes and ratings and rawget(ratings, name))]==] },
  { id = "CI96", file = "PlayerCodex/Core/Importers/CharacterNotes.lua", desc = "Plan: a note that is no usable text (empty, false, a number) hides its rating (IMP-006)",
    old = [==[    local comment, status = textOf(note), statusOf(rating)]==], new = [==[    local comment = textOf(note)
    local status = (note == nil or comment ~= nil) and statusOf(rating) or nil]==] },
  { id = "CI97", file = "PlayerCodex/UI/Dialogs.lua", desc = "ConfirmImport: returns nothing, not whether the popup showed",
    old = [==[  return show("PLAYERCODEX_IMPORT", Locale.plural(plan.found,]==], new = [==[  show("PLAYERCODEX_IMPORT", Locale.plural(plan.found,]==] },
  { id = "CI98", file = "PlayerCodex/UI/Dialogs.lua", desc = "ImportNothing: returns nothing, not whether the popup showed",
    old = [==[    return show("PLAYERCODEX_IMPORT_RESULT",
      Locale.plural(plan.found, "Nothing new]==], new = [==[    show("PLAYERCODEX_IMPORT_RESULT",
      Locale.plural(plan.found, "Nothing new]==] },
  { id = "CI99", file = "PlayerCodex/UI/Dialogs.lua", desc = "ImportDone: returns nothing, not whether the popup showed",
    old = [==[  return show("PLAYERCODEX_IMPORT_RESULT", Locale.plural(imported,]==], new = [==[  show("PLAYERCODEX_IMPORT_RESULT", Locale.plural(imported,]==] },
  { id = "CI100", file = "PlayerCodex/Core/Store.lua", desc = "capped: the byte ceiling is 8 x the limit (a malformed 4001 to 8000 bytes is stored whole)",
    old = [==[  if #s > 4 * n then s = s:sub(1, 4 * n) end]==], new = [==[  if #s > 8 * n then s = s:sub(1, 4 * n) end]==] },
  { id = "CI101", file = "PlayerCodex/Core/Store.lua", desc = "capped: a malformed text of exactly 4001 bytes is stored whole",
    old = [==[  if #s > 4 * n then s = s:sub(1, 4 * n) end]==], new = [==[  if #s > 4 * n + 1 then s = s:sub(1, 4 * n) end]==] },
  { id = "CI102", file = "PlayerCodex/Core/Import.lua", desc = "Apply: stops at the first entry the store refuses and skips the rest",
    old = [==[      imported = imported + 1
    end]==], new = [==[      imported = imported + 1
    else
      break
    end]==] },
  { id = "CI103", file = "PlayerCodex/Core/Import.lua", desc = "Apply: an empty plan answers nil, the 'restricted' answer, not 0",
    old = [==[  local imported = 0
]==], new = [==[  if #plan.toImport == 0 then return nil end
  local imported = 0
]==] },
  -- CI39 retired (TASK-040 moved the validity checks into entryOf, so its added line never ran):
  -- an invalid entry has no key to hide a later one with. CI105 keeps the property where
  -- invalid rows are met now: eachRow walking past them.
  { id = "CI105", file = "PlayerCodex/Core/Import.lua", desc = "eachRow: an invalid (false) row ends the list and hides every later valid one",
    old = [==[    if Guard.CanRead(row) and row == nil then return end]==], new = [==[    if Guard.CanRead(row) and not row then return end]==] },
  -- TASK-020: layouts that hold localized text (LOC-006): the note window, chat hover, Truncate's
  -- columns, settings, list, popups (LY01-LY30, LY51-LY56) and the text model, anchor resolver,
  -- pseudo-locales and layout checks in the fakes (LY31-LY50, LY57-LY65); LY66-LY73 are executor probes
  -- that drove new pins (empty-window margins, strip padding, gutters, vertical justify).
  { id = "LY01", file = "PlayerCodex/UI/NoteWindow.lua", desc = "status icon 6 from the top again",
    old = [==[  b.Icon:SetPoint("TOP", 0, -4)]==], new = [==[  b.Icon:SetPoint("TOP", 0, -6)]==] },
  { id = "LY02", file = "PlayerCodex/UI/NoteWindow.lua", desc = "status label 5 under the icon again",
    old = [==[  b.Label:SetPoint("TOP", b.Icon, "BOTTOM", 0, -2)]==], new = [==[  b.Label:SetPoint("TOP", b.Icon, "BOTTOM", 0, -5)]==] },
  { id = "LY03", file = "PlayerCodex/UI/NoteWindow.lua", desc = "status label: no two-line cap",
    old = [==[  b.Label:SetMaxLines(math.max(1, math.floor(LABEL_ROOM / b.Label:GetLineHeight())))
]==], new = [==[]==] },
  { id = "LY04", file = "PlayerCodex/UI/NoteWindow.lua", desc = "dates: no right bound",
    old = [==[  frame.Dates:SetPoint("RIGHT", -16, 0)
]==], new = [==[]==] },
  { id = "LY05", file = "PlayerCodex/UI/NoteWindow.lua", desc = "dates: wraps",
    old = [==[  frame.Dates:SetWordWrap(false)
]==], new = [==[]==] },
  { id = "LY06", file = "PlayerCodex/UI/NoteWindow.lua", desc = "gold labels: no right bound",
    old = [==[  fs:SetPoint("RIGHT", -16, 0)
]==], new = [==[]==] },
  { id = "LY07", file = "PlayerCodex/UI/NoteWindow.lua", desc = "gold labels: wrap",
    old = [==[  fs:SetWordWrap(false)
  fs:SetText(text)]==], new = [==[  fs:SetText(text)]==] },
  { id = "LY08", file = "PlayerCodex/UI/NoteWindow.lua", desc = "the Note label runs under the counter",
    old = [==[  noteLabel:SetPoint("RIGHT", frame.Counter, "LEFT", -8, 0)
]==], new = [==[]==] },
  { id = "LY09", file = "PlayerCodex/Integrations/ChatHover.lua", desc = "chat hover: the name line does not wrap",
    old = [==[Format.Escape(note.name), cr, cg, cb, true)]==], new = [==[Format.Escape(note.name), cr, cg, cb)]==] },
  { id = "LY10", file = "PlayerCodex/Core/Format.lua", desc = "Truncate: no wide character (every one a column)",
    old = [==[  return wide(cp) and 2 or 1, j]==], new = [==[  return 1, j]==] },
  { id = "LY11", file = "PlayerCodex/Core/Format.lua", desc = "Truncate: Hangul syllables are narrow",
    old = [==[    or (cp >= 0xAC00 and cp <= 0xD7A3)]==], new = [==[    or (cp >= 0xAC00 and cp <= 0xABFF)]==] },
  { id = "LY12", file = "PlayerCodex/Core/Format.lua", desc = "Truncate: fullwidth forms are narrow",
    old = [==[    or (cp >= 0xFF00 and cp <= 0xFF60)]==], new = [==[    or (cp >= 0xFF00 and cp <= 0xFEFF)]==] },
  { id = "LY13", file = "PlayerCodex/Core/Format.lua", desc = "Truncate: the cut keeps no column for the ellipsis",
    old = [==[  if col >= width then cut = colsEnd(s, lineStart, width - 1) end]==], new = [==[  if col >= width then cut = colsEnd(s, lineStart, width) end]==] },
  { id = "LY14", file = "PlayerCodex/Core/Format.lua", desc = "Truncate: a split line always takes width columns",
    old = [==[          line, lineStart, len = line + 1, cut + 1, len - taken]==], new = [==[          line, lineStart, len = line + 1, cut + 1, len - width]==] },
  { id = "LY15", file = "PlayerCodex/Core/Format.lua", desc = "Truncate: CJK extension B is narrow",
    old = [==[or (cp >= 0x20000 and cp <= 0x3FFFD)]==], new = [==[or (cp >= 0x20000 and cp <= 0x1FFFF)]==] },
  { id = "LY16", file = "PlayerCodex/UI/Dialogs.lua", desc = "the discard popup gets a fixed height (a long translation is clipped)",
    old = [==[    whileDead = true,
  }
  StaticPopupDialogs.PLAYERCODEX_IMPORT = {]==], new = [==[    whileDead = true,
    height = 100,
  }
  StaticPopupDialogs.PLAYERCODEX_IMPORT = {]==] },
  { id = "LY17", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "settings: a check box or radio label is not bounded", old = [==[  fs:SetWidth(width)
]==], new = [==[]==] },
  { id = "LY18", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "settings: a check box or radio label takes any number of lines", old = [==[  fs:SetMaxLines(2)
]==], new = [==[]==] },
  { id = "LY19", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "settings: the state has no width (it never wraps)", old = [==[  state:SetWidth(width)
]==], new = [==[]==] },
  { id = "LY20", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "settings: the count follows the state on its line",
    old = [==[  count:SetPoint("TOPLEFT", state, "BOTTOMLEFT", 0, -4)]==], new = [==[  count:SetPoint("LEFT", state, "RIGHT", 10, 0)]==] },
  { id = "LY21", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "settings: the import button keeps 210 whatever its text",
    old = [==[  button:SetWidth(math.max(MIN_BUTTON, button:GetWidth()))]==], new = [==[  button:SetWidth(MIN_BUTTON)]==] },
  { id = "LY23", file = "PlayerCodex/UI/ListWindow.lua", desc = "list: the strip text is one line again",
    old = [==[  strip.Text:SetMaxLines(2) -- a long translation wraps (LOC-006)]==], new = [==[  strip.Text:SetWordWrap(false)]==] },
  { id = "LY24", file = "PlayerCodex/UI/ListWindow.lua", desc = "list: the strip keeps 20 whatever its text",
    old = [==[    local h = math.max(STRIP, frame.Strip.Text:GetStringHeight() + 8)]==], new = [==[    local h = STRIP]==] },
  { id = "LY25", file = "PlayerCodex/UI/ListWindow.lua", desc = "list: the rows start 20 under the strip's top whatever its height",
    old = [==[    top = top + h + STRIP_GAP]==], new = [==[    top = top + STRIP + STRIP_GAP]==] },
  { id = "LY26", file = "PlayerCodex/UI/ListWindow.lua", desc = "list: the empty window never grows",
    old = [==[math.max(EMPTY_HEIGHT, top + emptyContent() + BOTTOM)]==], new = [==[EMPTY_HEIGHT]==] },
  { id = "LY27", file = "PlayerCodex/UI/ListWindow.lua", desc = "list: the import line is not bounded",
    old = [==[  area.Line:SetWidth(AREA_LINE)
]==], new = [==[]==] },
  { id = "LY28", file = "PlayerCodex/UI/ListWindow.lua", desc = "list: the import area only as wide as the copy",
    old = [==[  area:SetSize(WIDTH - 2 * EDGE - 28, 26)]==], new = [==[  area:SetSize(280, 26)]==] },
  { id = "LY29", file = "PlayerCodex/UI/ListWindow.lua", desc = "list: the disabled Options tooltip does not wrap",
    old = [==[tip(b, L["Paused while Blizzard restricts addons. Back when it ends."], true)]==], new = [==[tip(b, L["Paused while Blizzard restricts addons. Back when it ends."])]==] },
  { id = "LY30", file = "PlayerCodex/UI/ListWindow.lua", desc = "list: the import area refreshed after the layout (the window does not count its line)",
    old = [==[  if empty then refreshImport(paused) end -- the window's height counts the import line
  layout(empty, paused)
]==], new = [==[  layout(empty, paused)
  if empty then refreshImport(paused) end
]==] },
  { id = "LY31", file = "spec/helpers/text.lua", desc = "text model: no character is wide",
    old = [==[function M.isWide(cp)
  return (cp >= 0x1100]==], new = [==[function M.isWide(cp)
  do return false end
  return (cp >= 0x1100]==] },
  { id = "LY32", file = "spec/helpers/text.lua", desc = "text model: Latin advance 0.5",
    old = [==[local M = { ADVANCE = 0.55, WIDE_ADVANCE = 1.0 }]==], new = [==[local M = { ADVANCE = 0.5, WIDE_ADVANCE = 1.0 }]==] },
  { id = "LY33", file = "spec/helpers/text.lua", desc = "text model: the small font 10 in zhCN, not 15",
    old = [==[local SMALL, MED1, MED3, HUGE = heights(10, 11, 15, 10)]==], new = [==[local SMALL, MED1, MED3, HUGE = heights(10, 11, 10, 10)]==] },
  { id = "LY34", file = "spec/helpers/ui.lua", desc = "fake.rect: a centre counts as an edge",
    old = [==[    if lo and hi then return lo, hi - lo, true end]==], new = [==[    if (lo or mid) and hi then return lo or mid, hi - (lo or mid), true end]==] },
  { id = "LY35", file = "spec/helpers/ui.lua", desc = "fake.rect: a FontString's width ignores SetWidth",
    old = [==[      if (w.width or 0) > 0 or not isText then return w.width or 0 end
      return w:GetStringWidth()]==], new = [==[      if not isText then return w.width or 0 end
      return w:GetStringWidth()]==] },
  { id = "LY36", file = "spec/helpers/ui.lua", desc = "FontString: SetMaxLines ignored",
    old = [==[  if (self.maxLines or 0) > 0 then cap = math.min(cap, self.maxLines) end
]==], new = [==[]==] },
  { id = "LY37", file = "spec/helpers/ui.lua", desc = "FontString: a cut no-wrap line is not truncated",
    old = [==[      if w > width + 1e-6 then lines[i] = width; truncated = true end]==], new = [==[      if w > width + 1e-6 then lines[i] = width end]==] },
  { id = "LY38", file = "spec/helpers/ui.lua", desc = "FontString: an explicit height does not cap the lines",
    old = [==[  if h then cap = math.min(cap, math.max(1, math.floor((h + spacing) / (size + spacing) + 1e-6))) end
]==], new = [==[]==] },
  { id = "LY39", file = "spec/helpers/ui.lua", desc = "FontString: GetStringHeight wraps at the anchored width",
    old = [==[function W:GetStringHeight() return shownLines(self, setWidth(self)).height end]==], new = [==[function W:GetStringHeight() return self._client.textLayout(self).height end]==] },
  { id = "LY40", file = "spec/helpers/layout.lua", desc = "layout.inside: the window is not checked",
    old = [==[    for _, h in ipairs({ holder(fs), root }) do]==], new = [==[    for _, h in ipairs({ holder(fs) }) do]==] },
  { id = "LY41", file = "spec/helpers/layout.lua", desc = "layout.inside: a check box label held by its button",
    old = [==[  if p.kind == "CheckButton" then return p:GetParent() end
]==], new = [==[]==] },
  { id = "LY42", file = "spec/helpers/layout.lua", desc = "layout.apart: rects, not drawn boxes",
    old = [==[  for i, w in ipairs(regions) do boxes[i] = { layout.drawn(fake, w, cache) } end]==], new = [==[  for i, w in ipairs(regions) do boxes[i] = { fake.rect(w, cache) } end]==] },
  { id = "LY43", file = "spec/helpers/layout.lua", desc = "layout.tooltip: no gap in a double line",
    old = [==[      if line.right then w = w + layout.DOUBLE_GAP + text.width(line.right, size) end]==], new = [==[      if line.right then w = w + text.width(line.right, size) end]==] },
  { id = "LY44", file = "spec/helpers/layout.lua", desc = "layout.tooltip: line 1 in the body font",
    old = [==[    local size = text.size(i == 1 and "GameTooltipHeaderText" or "GameTooltipText", fake.locale)]==], new = [==[    local size = text.size("GameTooltipText", fake.locale)]==] },
  { id = "LY45", file = "spec/helpers/pseudo.lua", desc = "pseudo long: +30%, not +40%",
    old = [==[function M.long(s) return rewrite(s, 0.4,]==], new = [==[function M.long(s) return rewrite(s, 0.3,]==] },
  { id = "LY46", file = "spec/helpers/pseudo.lua", desc = "pseudo: plain conversions (%s, %d) are rewritten as words",
    old = [==["^%%%d+%$[-+ #0]*%d*%.?%d*%a", "^%%[-+ #0]*%d*%.?%d*%a", ]==], new = [==["^%%%d+%$[-+ #0]*%d*%.?%d*%a", ]==] },
  { id = "LY47", file = "spec/helpers/pseudo.lua", desc = "pseudo cjk: a short word may vanish",
    old = [==[GLYPH:rep(math.max(1, share))]==], new = [==[GLYPH:rep(share)]==] },
  { id = "LY48", file = "spec/helpers/ui.lua", desc = "ui.load registers the strings after every file",
    old = [==[    for i, f in ipairs(files) do if f == "Locales/Locale.lua" then split = i end end]==], new = [==[    split = #files]==] },
  { id = "LY49", file = "spec/helpers/ui.lua", desc = "ui.load does not set fake.locale",
    old = [==[    fake.locale = opts.locale
]==], new = [==[]==] },
  { id = "LY50", file = "spec/helpers/ui.lua", desc = "tooltip SetText drops wrap",
    old = [==[  function tip:SetText(t, r, g_, b, _, wrap) self.lines = { { t, r, g_, b, wrap = wrap } } end]==], new = [==[  function tip:SetText(t, r, g_, b) self.lines = { { t, r, g_, b } } end]==] },
  { id = "LY51", file = "PlayerCodex/UI/Dialogs.lua", desc = "the import result popup gets a fixed height",
    old = [==[    whileDead = true,
  }
  defined = true]==], new = [==[    whileDead = true,
    height = 100,
  }
  defined = true]==] },
  { id = "LY52", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "settings: the state takes any number of lines",
    old = [==[  state:SetMaxLines(2)
]==], new = [==[]==] },
  { id = "LY53", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "settings: the count wraps",
    old = [==[  count:SetWordWrap(false)
]==], new = [==[]==] },
  { id = "LY54", file = "PlayerCodex/UI/ListWindow.lua", desc = "list: the import area keeps 26 whatever its line",
    old = [==[  area:SetHeight(22 + 4 + line:GetStringHeight()) -- the button, 4, then the line's wrapped lines
]==], new = [==[]==] },
  { id = "LY55", file = "PlayerCodex/UI/ListWindow.lua", desc = "list: the empty heading is not bounded",
    old = [==[  empty.Title:SetWidth(AREA_LINE)
]==], new = [==[]==] },
  { id = "LY56", file = "PlayerCodex/UI/ListWindow.lua", desc = "list: the import line takes any number of lines",
    old = [==[  area.Line:SetMaxLines(3)
]==], new = [==[]==] },
  { id = "LY57", file = "spec/helpers/text.lua", desc = "text model: no slack (an anchored width wraps its own text)",
    old = [==[local SLACK = 1e-6]==], new = [==[local SLACK = 0]==] },
  { id = "LY58", file = "spec/helpers/scrollbox.lua", desc = "ScrollBox fake: the scroll target has no points",
    old = [==[  w.ScrollTarget:SetPoint("TOPLEFT", w, "TOPLEFT", 0, 0)
  w.ScrollTarget:SetPoint("TOPRIGHT", w, "TOPRIGHT", 0, 0)
]==], new = [==[]==] },
  { id = "LY59", file = "spec/helpers/apis.lua", desc = "Settings fake: the canvas 22 short of the panel's right is 2",
    old = [==[  settings.canvas:SetPoint("BOTTOMRIGHT", -22, 47)]==], new = [==[  settings.canvas:SetPoint("BOTTOMRIGHT", -2, 47)]==] },
  { id = "LY60", file = "spec/helpers/ui.lua", desc = "UIPanelButtonTemplate: its Text on the button's left edge",
    old = [==[    w.Text:SetPoint("CENTER") -- a ButtonText without anchors is centred (C side)]==], new = [==[    w.Text:SetPoint("LEFT") -- a ButtonText without anchors is centred (C side)]==] },
  { id = "LY61", file = "spec/helpers/ui.lua", desc = "PortraitFrameTemplate: TitleText 15 under its container's top",
    old = [==[  title:SetPoint("TOP", 0, -5)]==], new = [==[  title:SetPoint("TOP", 0, -15)]==] },
  { id = "LY62", file = "spec/helpers/layout.lua", desc = "layout.inside: a text lower than its lines passes",
    old = [==[    if fs:GetParent().kind ~= "DropdownButton" and t - b + layout.EPS < fake.textLayout(fs, r - l).lineHeight then]==], new = [==[    if false then]==] },
  { id = "LY63", file = "spec/helpers/layout.lua", desc = "layout.profiles: no translation file joins",
    old = [==[    if K.isTranslation(f) then
      local code]==], new = [==[    if false then
      local code]==] },
  { id = "LY64", file = "spec/helpers/pseudo.lua", desc = "pseudo: Russian gets English plural forms",
    old = [==[local FORMS = { ruRU = { "one", "few", "many" },]==], new = [==[local FORMS = { ruRU = { "one", "other" },]==] },
  { id = "LY65", file = "spec/helpers/layout.lua", desc = "layout.drawn: every text drawn from its left edge",
    old = [==[  local x = w.justifyH == "LEFT" and l or w.justifyH == "RIGHT" and r - tw or (l + r - tw) / 2]==], new = [==[  local x = l]==] },
  { id = "LY66", file = "PlayerCodex/UI/ListWindow.lua", desc = "empty content: the heading 60 down, not 70 (executor probe Q01)",
    old = [==[  local h = 70 + e.Title]==], new = [==[  local h = 60 + e.Title]==] },
  { id = "LY67", file = "PlayerCodex/UI/ListWindow.lua", desc = "empty content: no gap over the import area (executor probe Q02)",
    old = [==[then h = h + 12 + area:GetHeight() end]==], new = [==[then h = h + area:GetHeight() end]==] },
  { id = "LY68", file = "PlayerCodex/UI/ListWindow.lua", desc = "empty content: no margin under the last part (executor probe Q03)",
    old = [==[  return h + 12
]==], new = [==[  return h
]==] },
  { id = "LY69", file = "PlayerCodex/UI/ListWindow.lua", desc = "strip: no padding round its text (executor probe Q06)",
    old = [==[frame.Strip.Text:GetStringHeight() + 8)]==], new = [==[frame.Strip.Text:GetStringHeight())]==] },
  { id = "LY70", file = "PlayerCodex/UI/NoteWindow.lua", desc = "gold labels end 6 from the edge (executor probe Q09)",
    old = [==[  fs:SetPoint("RIGHT", -16, 0)]==], new = [==[  fs:SetPoint("RIGHT", -6, 0)]==] },
  { id = "LY71", file = "PlayerCodex/UI/NoteWindow.lua", desc = "dates end 6 from the edge (executor probe Q10)",
    old = [==[  frame.Dates:SetPoint("RIGHT", -16, 0)]==], new = [==[  frame.Dates:SetPoint("RIGHT", -6, 0)]==] },
  { id = "LY72", file = "PlayerCodex/UI/NoteWindow.lua", desc = "Note label touches the counter (executor probe Q11)",
    old = [==[  noteLabel:SetPoint("RIGHT", frame.Counter, "LEFT", -8, 0)]==], new = [==[  noteLabel:SetPoint("RIGHT", frame.Counter, "LEFT", 0, 0)]==] },
  { id = "LY73", file = "spec/helpers/layout.lua", desc = "drawn: vertical justify ignored (middle) (executor probe Q19)",
    old = [==[  local y = w.justifyV == "TOP" and t - lay.height or w.justifyV == "BOTTOM" and b or (b + t - lay.height) / 2]==], new = [==[  local y = (b + t - lay.height) / 2]==] },
  -- Validation iteration 1 (test-quality-reviewer): alignment of the TASK-020 regions, layout.inside's
  -- vertical and left terms, the wrapped tooltip line (LY74-LY91)
  { id = "LY74", file = "PlayerCodex/UI/NoteWindow.lua", desc = "gold labels: no SetJustifyH (centred, reviewer A03)",
    old = [==[  fs:SetJustifyH("LEFT")
]==], new = [==[]==] },
  { id = "LY75", file = "PlayerCodex/UI/NoteWindow.lua", desc = "gold labels: right-justified (reviewer A02)",
    old = [==[  fs:SetJustifyH("LEFT")]==], new = [==[  fs:SetJustifyH("RIGHT")]==] },
  { id = "LY76", file = "PlayerCodex/UI/NoteWindow.lua", desc = "dates line: no SetJustifyH (centred, reviewer A06)",
    old = [==[  frame.Dates:SetJustifyH("LEFT")
]==], new = [==[]==] },
  { id = "LY77", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "check box label: no SetJustifyH (centred, reviewer A52)", old = [==[  fs:SetJustifyH("LEFT")
]==], new = [==[]==] },
  { id = "LY78", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "check box label: right-justified", old = [==[  fs:SetJustifyH("LEFT")]==], new = [==[  fs:SetJustifyH("RIGHT")]==] },
  { id = "LY79", file = "PlayerCodex/UI/ListWindow.lua", desc = "empty state heading: left-justified, not centred",
    old = [==[  empty.Title:SetMaxLines(2)]==], new = [==[  empty.Title:SetMaxLines(2)
  empty.Title:SetJustifyH("LEFT")]==] },
  { id = "LY80", file = "PlayerCodex/UI/ListWindow.lua", desc = "empty state copy: left-justified, not centred",
    old = [==[  empty.Text:SetWidth(AREA_LINE)]==], new = [==[  empty.Text:SetWidth(AREA_LINE)
  empty.Text:SetJustifyH("LEFT")]==] },
  { id = "LY81", file = "PlayerCodex/UI/ListWindow.lua", desc = "empty state import line: left-justified, not centred",
    old = [==[  area.Line:SetMaxLines(3)]==], new = [==[  area.Line:SetMaxLines(3)
  area.Line:SetJustifyH("LEFT")]==] },
  { id = "LY82", file = "spec/helpers/layout.lua", desc = "layout.inside: nothing below the parent's bottom is reported (reviewer B40)",
    old = [==[math.max(pl - l, r - pr, pb - b, t - pt)]==], new = [==[math.max(pl - l, r - pr, t - pt)]==] },
  { id = "LY83", file = "spec/helpers/layout.lua", desc = "layout.inside: nothing above the parent's top is reported (reviewer B41)",
    old = [==[math.max(pl - l, r - pr, pb - b, t - pt)]==], new = [==[math.max(pl - l, r - pr, pb - b)]==] },
  { id = "LY84", file = "spec/helpers/layout.lua", desc = "layout.inside: nothing left of the parent's left is reported (reviewer B42)",
    old = [==[math.max(pl - l, r - pr, pb - b, t - pt)]==], new = [==[math.max(r - pr, pb - b, t - pt)]==] },
  { id = "LY85", file = "spec/helpers/layout.lua", desc = "layout.inside: only the horizontal terms (reviewer D01)",
    old = [==[math.max(pl - l, r - pr, pb - b, t - pt)]==], new = [==[math.max(pl - l, r - pr)]==] },
  { id = "LY86", file = "spec/helpers/layout.lua", desc = "layout.inside: a 1-unit overflow passes (tolerance 1)",
    old = [==[if over > layout.EPS then]==], new = [==[if over > 1 then]==] },
  { id = "LY87", file = "PlayerCodex/UI/ListWindow.lua", desc = "empty window: grows for the heading and copy, not for the import area",
    old = [==[if area:IsShown() then h = h + 12 + area:GetHeight() end]==], new = [==[if area:IsShown() then h = h + 12 end]==] },
  { id = "LY88", file = "PlayerCodex/UI/NoteWindow.lua", desc = "Note counter ends 10 in from the window's left edge, not the right",
    old = [==[  frame.Counter:SetPoint("TOPRIGHT", -16, -156)]==], new = [==[  frame.Counter:SetPoint("TOPRIGHT", frame, "TOPLEFT", 10, -156)]==] },
  { id = "LY89", file = "spec/helpers/layout.lua", desc = "layout.tooltip: a wrapped line's unbreakable word is never measured",
    old = [==[local w = text.unbreakable(line[1] or "", size) + (line.leftOffset or 0)]==], new = [==[local w = 0]==] },
  { id = "LY90", file = "spec/helpers/layout.lua", desc = "layout.tooltip: the left offset leaves the width",
    old = [==[local w = text.width(line[1] or "", size) + (line.leftOffset or 0)]==], new = [==[local w = text.width(line[1] or "", size)]==] },
  { id = "LY91", file = "spec/helpers/layout.lua", desc = "layout.tooltip: a wrapped line's left offset leaves its word's width",
    old = [==[text.unbreakable(line[1] or "", size) + (line.leftOffset or 0)]==], new = [==[text.unbreakable(line[1] or "", size)]==] },
  { id = "LY92", file = "spec/helpers/layout.lua", desc = "layout.tooltip: a non-wrapping line may be 30 over the cap (reviewer B45)",
    old = [==[      if maxWidth and w > maxWidth + layout.EPS then
        problems[#problems + 1] = ("tooltip line %d %q is %.1f wide")]==], new = [==[      if maxWidth and w > maxWidth + 30 then
        problems[#problems + 1] = ("tooltip line %d %q is %.1f wide")]==] },
  { id = "LY93", file = "spec/helpers/layout.lua", desc = "layout.tooltip: a wrapped line's word may be 30 over the cap",
    old = [==[      if maxWidth and w > maxWidth + layout.EPS then
        problems[#problems + 1] = ("tooltip line %d %q has a word %.1f wide")]==], new = [==[      if maxWidth and w > maxWidth + 30 then
        problems[#problems + 1] = ("tooltip line %d %q has a word %.1f wide")]==] },
  { id = "LY94", file = "spec/helpers/text.lua", desc = "text.unbreakable: a wide character joins the word before it",
    old = [==[    elseif p.wide then widest, word = math.max(widest, word, p.w), 0
]==], new = [==[]==] },
  { id = "LY95", file = "spec/helpers/text.lua", desc = "text.unbreakable: a space does not end the word",
    old = [==[    if p.newline or p.space then widest, word = math.max(widest, word), 0]==], new = [==[    if p.newline then widest, word = math.max(widest, word), 0]==] },
  { id = "LY96", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "settings: the state text starts 300 left of its label (a leftward overflow only inside() sees)", old = [==[  state:SetPoint("TOPLEFT", statusName, "TOPRIGHT", 10, 0)]==], new = [==[  state:SetPoint("TOPLEFT", statusName, "TOPLEFT", -300, 0)]==] },
  -- TASK-019: translations and their checks (TR).
  { id = "TR01", file = "PlayerCodex/Locales/deDE.lua", desc = "deDE: a translation left in English", old = [==[["Save"] = "Speichern"]==], new = [==[["Save"] = "Save"]==] },
  { id = "TR02", file = "PlayerCodex/Locales/ruRU.lua", desc = "ruRU: Latin letters in a translation", old = [==[["Note"] = "Заметка"]==], new = [==[["Note"] = "Note"]==] },
  { id = "TR03", file = "PlayerCodex/Locales/koKR.lua", desc = "koKR: a key missing", old = [==[  ["Cancel"] = "취소",
]==], new = [==[]==] },
  { id = "TR04", file = "PlayerCodex/Locales/zhCN.lua", desc = "zhCN: a stale key", old = [==[  ["Cancel"] = "取消",
]==], new = [==[  ["Cancel"] = "取消",
  ["Cancel@@old"] = "取消",
]==] },
  { id = "TR05", file = "PlayerCodex/Locales/frFR.lua", desc = "frFR: the name placeholder dropped", old = [==["Supprimer votre note sur %s\194\160?"]==], new = [==["Supprimer votre note\194\160?"]==] },
  { id = "TR06", file = "PlayerCodex/Locales/koKR.lua", desc = "koKR: a position used twice", old = [==["%3$d년 %2$s %1$d일"]==], new = [==["%3$d년 %2$s %3$d일"]==] },
  { id = "TR07", file = "PlayerCodex/Locales/ruRU.lua", desc = "ruRU: other instead of few", old = [==[{ one = "%d заметка", few = "%d заметки", many = "%d заметок" }]==], new = [==[{ one = "%d заметка", other = "%d заметки", many = "%d заметок" }]==] },
  { id = "TR08", file = "PlayerCodex/Locales/itIT.lua", desc = "itIT: an exclamation mark", old = [==[["Save"] = "Salva"]==], new = [==[["Save"] = "Salva!"]==] },
  { id = "TR09", file = "PlayerCodex/Locales/ptBR.lua", desc = "ptBR: a colour code the key lacks", old = [==[["Save"] = "Salvar"]==], new = [==[["Save"] = "|cffffd100Salvar|r"]==] },
  { id = "TR10", file = "PlayerCodex/Locales/esMX.lua", desc = "esMX: gated on the table code, so the overrides never register", old = [==[ns.Locale.client == "esMX"]==], new = [==[ns.Locale.code == "esMX"]==] },
  { id = "TR11", file = "PlayerCodex/Locales/esES.lua", desc = "esES: registered under esES, so esMX lacks the shared table", old = [==[ns.Locale.register("es", {]==], new = [==[ns.Locale.register("esES", {]==] },
  { id = "TR12", file = "PlayerCodex/Locales/deDE.lua", desc = "deDE: gated on another locale", old = [==[ns.Locale.code == "deDE"]==], new = [==[ns.Locale.code == "frFR"]==] },
  { id = "TR13", file = "PlayerCodex/PlayerCodex_Mainline.toc", desc = "zhTW is not in the TOC", old = [==[Locales\zhTW.lua
]==], new = [==[]==] },
  { id = "TR14", file = "PlayerCodex/PlayerCodex_Mainline.toc", desc = "esMX loads before esES (the shared table wins)", old = [==[Locales\esES.lua
Locales\esMX.lua
]==], new = [==[Locales\esMX.lua
Locales\esES.lua
]==] },
  { id = "TR15", file = "PlayerCodex/PlayerCodex_Mainline.toc", desc = "deDE's Notes left in English", old = [==[## Notes-deDE: Bewertet Spieler und haltet Notizen zu ihnen fest. Seht ihren Status neben ihrem Namen im Chat.]==], new = [==[## Notes-deDE: Rate players and keep notes on them. See their status next to their name in chat.]==] },
  { id = "TR16", file = "PlayerCodex/PlayerCodex_Mainline.toc", desc = "frFR's Title translated", old = [==[## Title-frFR: Player Codex]==], new = [==[## Title-frFR: Codex des joueurs]==] },
  { id = "TR17", file = "PlayerCodex/PlayerCodex_Mainline.toc", desc = "an exclamation mark in the enUS Notes", old = [==[## Notes: Rate players and keep notes on them.]==], new = [==[## Notes: Rate players and keep notes on them!]==] },
  { id = "TR18", file = "PlayerCodex/UI/Dialogs.lua", desc = "a DESIGN.md fixed string reworded in code", old = [==[Locale.format("Delete your note on %s?"]==], new = [==[Locale.format("Remove your note on %s?"]==] },
  { id = "TR19", file = "PlayerCodex/Locales/esMX.lua", desc = "esMX: an override equal to the shared table", old = [==[ns.Locale.register("esMX", {
]==], new = [==[ns.Locale.register("esMX", {
  ["Cancel"] = "Cancelar",
]==] },
  { id = "TR20", file = "spec/helpers/locale_check.lua", desc = "englishLeft: words of five letters or more only", old = [==[    if #w >= 4 then out[w:lower()] = true end]==], new = [==[    if #w >= 5 then out[w:lower()] = true end]==] },
  { id = "TR21", file = "spec/helpers/locale_check.lua", desc = "englishLeft: case-sensitive words", old = [==[    if #w >= 4 then out[w:lower()] = true end]==], new = [==[    if #w >= 4 then out[w] = true end]==] },
  { id = "TR22", file = "spec/helpers/locale_check.lua", desc = "englishLeft: the names are not removed", old = [==[  for _, name in ipairs(LC.NAMES) do s = s:gsub((name:gsub("%p", "%%%0")), " ") end
  return s]==], new = [==[  return s]==] },
  { id = "TR23", file = "spec/helpers/locale_check.lua", desc = "englishLeft: every locale judged as Latin script", old = [==[  if not LC.LATIN[client] then]==], new = [==[  if false then]==] },
  { id = "TR24", file = "spec/helpers/locale_check.lua", desc = "englishLeft: KEEP ignored for other scripts", old = [==[      if keep[w] then used[w] = true else out[#out + 1] = "Latin letters: " .. w end]==], new = [==[      out[#out + 1] = "Latin letters: " .. w]==] },
  { id = "TR25", file = "spec/helpers/locale_check.lua", desc = "englishLeft: a short English text is never judged", old = [==[  if next(E) == nil then]==], new = [==[  if next(E) == nil then do return out end]==] },
  { id = "TR26", file = "spec/helpers/locale_check.lua", desc = "englishLeft: a KEEP word is not marked used", old = [==[      if keep[w] then used[w] = true else out[#out + 1] = "an English word: " .. w end]==], new = [==[      if keep[w] then else out[#out + 1] = "an English word: " .. w end]==] },
  { id = "TR27", file = "spec/helpers/locale_check.lua", desc = "escapes: a doubled pipe is not an escape", old = [==[  local rest = s:gsub("||", take)]==], new = [==[  local rest = s]==] },
  { id = "TR28", file = "spec/helpers/locale_check.lua", desc = "escapeProblem: line breaks not compared", old = [==[  if select(2, text:gsub("\n", "")) ~= select(2, key:gsub("\n", "")) then return "line breaks differ from the key's" end]==], new = [==[]==] },
  { id = "TR29", file = "spec/helpers/locale_check.lua", desc = "exclaims: the full-width form missed", old = [==[ or s:find("\239\188\129", 1, true) ~= nil]==], new = [==[]==] },
  { id = "TR30", file = "spec/helpers/locale_check.lua", desc = "exclaims: the Spanish form missed", old = [==[ or s:find("\194\161", 1, true) ~= nil]==], new = [==[]==] },
  { id = "TR31", file = "spec/helpers/locale_check.lua", desc = "textProblems: exclamation marks not checked", old = [==[  if LC.exclaims(text) then report("an exclamation mark: " .. where) end]==], new = [==[]==] },
  { id = "TR32", file = "spec/helpers/locale_check.lua", desc = "textProblems: escapes not checked", old = [==[  local why = LC.escapeProblem(key, text)
  if why then report(why .. ": " .. where) end]==], new = [==[]==] },
  { id = "TR33", file = "spec/helpers/locale_check.lua", desc = "checkLocales: stale KEEP entries never reported", old = [==[then stale[#stale + 1] = client .. " " .. word end]==], new = [==[then end]==] },
  { id = "TR34", file = "spec/helpers/locale_check.lua", desc = "plural forms judged against the key, not the English forms", old = [==[  local en = forEn and (forEn.one .. " " .. forEn.other) or bareKey(k.key)]==], new = [==[  local en = bareKey(k.key)]==] },
  { id = "TR35", file = "spec/helpers/locale_check.lua", desc = "NAMES: Blizzard counts as English", old = [==["Chattynator", "Blizzard", "/reload", "/who" }]==], new = [==["Chattynator", "/reload", "/who" }]==] },
  { id = "TR36", file = "spec/helpers/locale_check.lua", desc = "LATIN: ptBR judged as another script", old = [==[ptBR = true, itIT = true }]==], new = [==[itIT = true }]==] },
  { id = "TR37", file = "PlayerCodex/Locales/frFR.lua", desc = "frFR: the slash prefix without the no-break space before its colon", old = [==[["%s:@@a slash reply's prefix: the addon name, then a colon"] = "%s\194\160:"]==], new = [==[["%s:@@a slash reply's prefix: the addon name, then a colon"] = "%s :"]==] },
  { id = "TR38", file = "PlayerCodex/Integrations/Slash.lua", desc = "say: the prefix built once at file load (a later locale switch never reaches it)", old = [==[local function say(text)
  print("|cffffd100" .. Locale.format("%s:@@a slash reply's prefix: the addon name, then a colon", L["Player Codex"])
    .. "|r " .. text)
end]==], new = [==[local PREFIX = "|cffffd100" .. Locale.format("%s:@@a slash reply's prefix: the addon name, then a colon", L["Player Codex"])
  .. "|r "
local function say(text)
  print(PREFIX .. text)
end]==] },
  { id = "TR39", file = "PlayerCodex/Locales/frFR.lua", desc = "frFR: a plain space before a question mark", old = [==["Supprimer votre note sur %s\194\160?"]==], new = [==["Supprimer votre note sur %s ?"]==] },
  { id = "TR40", file = "PlayerCodex/Integrations/Slash.lua", desc = "say: the untranslated prefix (English colon on every client)", old = [==[Locale.format("%s:@@a slash reply's prefix: the addon name, then a colon", L["Player Codex"])]==], new = [==[(L["Player Codex"] .. ":")]==] },
  { id = "TR41", file = "PlayerCodex/Locales/zhCN.lua", desc = "zhCN: the slash prefix with an ASCII colon", old = [==[["%s:@@a slash reply's prefix: the addon name, then a colon"] = "%s："]==], new = [==[["%s:@@a slash reply's prefix: the addon name, then a colon"] = "%s:"]==] },
  { id = "TR42", file = "PlayerCodex/Locales/deDE.lua", desc = "deDE: the gate reads ns.Locale.code without checking ns.Locale (an error when Locale.lua failed)", old = [==[if not (ns.Locale and ns.Locale.code == "deDE") then return end]==], new = [==[if not (ns.Locale.code == "deDE") then return end]==] },
  { id = "TR43", file = "spec/helpers/locale_check.lua", desc = "escapes: the list is not sorted (two colour codes in swapped order differ)", old = [==[  table.sort(list)
  return list]==], new = [==[  return list]==] },
  { id = "TR44", file = "spec/helpers/locale_check.lua", desc = "escapes: compared by count only (a colour code swapped for another passes)", old = [==[if table.concat(got, " ") ~= table.concat(want, " ") then return "escape sequences differ from the key's" end]==], new = [==[if #got ~= #want then return "escape sequences differ from the key's" end]==] },
  { id = "TR45", file = "spec/helpers/locale_check.lua", desc = "escapes: the |H...|h hyperlink pattern removed (a hyperlink reads as a stray pipe)", old = [==["|H[^|]*|h", ]==], new = [==[]==] },
  { id = "TR46", file = "spec/helpers/locale_check.lua", desc = "stringProblems: positional conversions allowed only for a key with two or more", old = [==[local why = LC.placeholderProblem(k.key, v, true)]==], new = [==[local why = LC.placeholderProblem(k.key, v, #LC.conversions(k.key) > 1)]==] },
  { id = "TR47", file = "PlayerCodex/Locales/esMX.lua", desc = "esMX: the boss encounter override dropped", old = [==[  ["boss encounter"] = "encuentro contra un jefe",
]==], new = [==[]==] },
  { id = "TR48", file = "PlayerCodex/Locales/esMX.lua", desc = "esMX: the ícono override of Show icon dropped", old = [==[  ["Show icon"] = "Mostrar ícono",
]==], new = [==[]==] },
  { id = "TR49", file = "PlayerCodex/Locales/esMX.lua", desc = "esMX: gated on any client that has a Locale (registers for every client)", old = [==[ns.Locale.client == "esMX"]==], new = [==[ns.Locale.client ~= nil]==] },
  { id = "TR50", file = "PlayerCodex/Locales/deDE.lua", desc = "deDE: Delete reads Speichern (the same text as Save)", old = [==[["Delete"] = "Löschen"]==], new = [==[["Delete"] = "Speichern"]==] },
  { id = "TR51", file = "PlayerCodex/Locales/deDE.lua", desc = "deDE: the Character Notes name translated in the import label", old = [==[["Import from %s"] = "Aus %s importieren"]==], new = [==[["Import from %s"] = "Aus Charakternotizen importieren"]==] },
  { id = "TR52", file = "PlayerCodex/Locales/deDE.lua", desc = "deDE: the example command translated", old = [==["Gebt den vollständigen Namen ein, zum Beispiel /charactercodex Thrall Doomhammer."]==], new = [==["Gebt den vollständigen Namen ein, zum Beispiel /kodex Thrall Doomhammer."]==] },
  { id = "TR53", file = "PlayerCodex/Locales/deDE.lua", desc = "deDE: /reload translated", old = [==[gebt /reload ein]==], new = [==[gebt /neuladen ein]==] },
  { id = "TR54", file = "PlayerCodex/Locales/zhCN.lua", desc = "zhCN: the example name translated", old = [==[例如 /charactercodex Thrall Doomhammer。]==], new = [==[例如 /charactercodex 萨尔。]==] },
  { id = "TR55", file = "PlayerCodex/Locales/ruRU.lua", desc = "ruRU: the few and many texts of %d notes swapped", old = [==[one = "%d заметка", few = "%d заметки", many = "%d заметок" }]==], new = [==[one = "%d заметка", few = "%d заметок", many = "%d заметки" }]==] },
  { id = "TR56", file = "PlayerCodex/Locales/deDE.lua", desc = "deDE: the one and other texts of %d days ago swapped", old = [==[one = "vor %d Tag", other = "vor %d Tagen"]==], new = [==[one = "vor %d Tagen", other = "vor %d Tag"]==] },
  { id = "TR57", file = "spec/helpers/locale_check.lua", desc = "nameProblems: a name one too many is no problem (only a lost name counts)", old = [==[if got ~= want then out[#out + 1] = "a name not kept as written: " .. name end]==], new = [==[if got < want then out[#out + 1] = "a name not kept as written: " .. name end]==] },
  { id = "TR58", file = "spec/helpers/locale_check.lua", desc = "nameProblems: only whether a name is present, not how many times", old = [==[if got ~= want then out[#out + 1] = "a name not kept as written: " .. name end]==], new = [==[if (got == 0) ~= (want == 0) then out[#out + 1] = "a name not kept as written: " .. name end]==] },
  { id = "TR59", file = "spec/helpers/locale_check.lua", desc = "nameProblems: Blizzard has no native writing in koKR, zhCN and zhTW", old = [==[got, text = consume(text, native[name] or name)]==], new = [==[got, text = consume(text, name)]==] },
  { id = "TR60", file = "spec/helpers/locale_check.lua", desc = "textProblems: names are not checked", old = [==[  for _, r in ipairs(LC.nameProblems(client, enForm or en, text)) do report(r .. ": " .. where) end
]==], new = [==[]==] },
  { id = "TR61", file = "spec/helpers/locale_check.lua", desc = "pluralProblems: a form is judged against both English forms joined (a name counts twice)", old = [==[local enForm = forEn and (f == "one" and forEn.one or forEn.other) or en]==], new = [==[local enForm = en]==] },
  { id = "TR62", file = "spec/helpers/locale_check.lua", desc = "LC.NAMES: /reload is not a name", old = [==["Blizzard", "/reload", "/who" }]==], new = [==["Blizzard", "/who" }]==] },
  { id = "TR63", file = "spec/helpers/locale_check.lua", desc = "nameProblems: Blizzard has the wrong native writing in Korean", old = [==[koKR = { Blizzard = "블리자드" }]==], new = [==[koKR = { Blizzard = "블리쟈드" }]==] },
  { id = "TR64", file = "PlayerCodex/Locales/deDE.lua", desc = "deDE: the addon name translated (the list title key)", old = [==[["Player Codex"] = "Player Codex"]==], new = [==[["Player Codex"] = "Spielerkodex"]==] },
  -- TASK-020's equivalent mutant, observable once the translation files exist (TASK-019).
  { id = "TR65", file = "spec/helpers/layout.lua", desc = "layout.load: a pseudo profile keeps the translation files (its strings are overwritten by the real table)",
    old = [==[      if not K.isTranslation(f) then files[#files + 1] = f end]==], new = [==[      files[#files + 1] = f]==] },
  -- TASK-021: the docs check (DK): tools/check-docs.lua, then the docs it guards.
  { id = "DK01", file = "tools/check-docs.lua", desc = "lines: CRLF is not read as LF", old = [==[  for l in (text:gsub("\r\n", "\n") .. "\n"):gmatch("([^\n]*)\n") do out[#out + 1] = l end]==], new = [==[  for l in (text .. "\n"):gmatch("([^\n]*)\n") do out[#out + 1] = l end]==] },
  { id = "DK02", file = "tools/check-docs.lua", desc = "tierOf: every tier heading counts as must-check", old = [==[    if heading:sub(1, #t[1]) == t[1] then return t[2] end]==], new = [==[    if heading:sub(1, #t[1]) == t[1] then return "must" end]==] },
  { id = "DK03", file = "tools/check-docs.lua", desc = "checklist: the tier survives another ## heading", old = [==[    if h then tier = tierOf(h) end]==], new = [==[    if h and tierOf(h) then tier = tierOf(h) end]==] },
  { id = "DK04", file = "tools/check-docs.lua", desc = "checklist: indented and star task items are not looked at", old = [==[    if line:match("^%s*[-*+]%s+%[.%]") then]==], new = [==[    if line:match("^%- %[.%]") then]==] },
  { id = "DK05", file = "tools/check-docs.lua", desc = "checklist: an id may have one digit", old = [==[(%u%u%-%d%d)%*%*]==], new = [==[(%u%u%-%d+)%*%*]==] },
  { id = "DK06", file = "tools/check-docs.lua", desc = "checklist: an id may have one capital", old = [==[(%u%u%-%d%d)%*%*]==], new = [==[(%u+%-%d%d)%*%*]==] },
  { id = "DK07", file = "tools/check-docs.lua", desc = "checklist: a ticked item is accepted", old = [==[line:match("^%- %[ %] %*%*]==], new = [==[line:match("^%- %[.%] %*%*]==] },
  { id = "DK08", file = "tools/check-docs.lua", desc = "checklist: any client name is accepted", old = [==[      elseif not D.CLIENTS[client] then]==], new = [==[      elseif false then]==] },
  { id = "DK09", file = "tools/check-docs.lua", desc = "checklist: a lower-case client is accepted", old = [==[D.CLIENTS = { Forever = true, Retail = true, Both = true }]==], new = [==[D.CLIENTS = { Forever = true, Retail = true, Both = true, both = true }]==] },
  { id = "DK10", file = "tools/check-docs.lua", desc = "checklist: a second item with an id already used is accepted", old = [==[        seen[id] = n
]==], new = [==[]==] },
  { id = "DK11", file = "tools/check-docs.lua", desc = "checklist: an item outside both tiers is accepted", old = [==[      elseif not tier then]==], new = [==[      elseif false then]==] },
  { id = "DK12", file = "tools/check-docs.lua", desc = "checklist: items are not counted per tier", old = [==[        count[tier] = count[tier] + 1
]==], new = [==[]==] },
  { id = "DK13", file = "tools/check-docs.lua", desc = "checklist: an empty tier is accepted", old = [==[    if count[t[2]] == 0 then]==], new = [==[    if false then]==] },
  { id = "DK14", file = "tools/check-docs.lua", desc = "criteria: the numbering runs on across feature blocks", old = [==[      if a then area, k = a, 0 elseif]==], new = [==[      if a then area = a elseif]==] },
  { id = "DK15", file = "tools/check-docs.lua", desc = "criteria: the bullets of any bold block count", old = [==[      if area and line:match("^%*%*Acceptance criteria%*%*") then on = true end]==], new = [==[      if area and line:match("^%*%*") then on = true end]==] },
  { id = "DK16", file = "tools/check-docs.lua", desc = "criteria: the list runs on past the next bold line", old = [==[      on = false
      local a]==], new = [==[      local a]==] },
  { id = "DK17", file = "tools/check-docs.lua", desc = "requirements: the id's number is cut to one digit", old = [==[`(PRD%-%u+%-REQ%-%d+)` (.+)$")]==], new = [==[`(PRD%-%u+%-REQ%-%d)%d*` (.+)$")]==] },
  { id = "DK18", file = "tools/check-docs.lua", desc = "trace: the table runs on past the next heading", old = [==[then on = line:match("^###%s+In%-game trace%s*$") ~= nil]==], new = [==[then on = on or line:match("^###%s+In%-game trace%s*$") ~= nil]==] },
  { id = "DK19", file = "tools/check-docs.lua", desc = "trace: the separator row is read as a row", old = [==[    elseif on and line:match("^|") and not line:match("^|%s*:?%-") then]==], new = [==[    elseif on and line:match("^|") then]==] },
  { id = "DK20", file = "tools/check-docs.lua", desc = "trace: the empty cell after the last pipe is kept", old = [==[      if cells[#cells] == "" then cells[#cells] = nil end
]==], new = [==[]==] },
  { id = "DK21", file = "tools/check-docs.lua", desc = "trace: the header row is read as a row", old = [==[      elseif cells[1] ~= "Ref" then]==], new = [==[      else]==] },
  { id = "DK22", file = "tools/check-docs.lua", desc = "trace: a backticked spec file keeps its backticks", old = [==[cover[#cover + 1] = (trim(token):gsub("^`(.*)`$", "%1")) end]==], new = [==[cover[#cover + 1] = trim(token) end]==] },
  { id = "DK23", file = "tools/check-docs.lua", desc = "trace: a PRD without rows passes", old = [==[  if #rows == 0 then problems[#problems + 1] = "PRD: no rows under '### In-game trace'" end
]==], new = [==[]==] },
  { id = "DK24", file = "tools/check-docs.lua", desc = "traceProblems: a requirement row is unknown", old = [==[    local target = byRef[row.ref] and byRef[row.ref].text or reqs[row.ref]]==], new = [==[    local target = byRef[row.ref] and byRef[row.ref].text]==] },
  { id = "DK25", file = "tools/check-docs.lua", desc = "traceProblems: a second row for one criterion passes", old = [==[    elseif done[row.ref] then
      bad(row, "a second row")
]==], new = [==[]==] },
  { id = "DK26", file = "tools/check-docs.lua", desc = "traceProblems: empty opening words pass", old = [==[    elseif row.starts == "" or target:sub(1, #row.starts) ~= row.starts then]==], new = [==[    elseif target:sub(1, #row.starts) ~= row.starts then]==] },
  { id = "DK27", file = "tools/check-docs.lua", desc = "traceProblems: the opening words may sit anywhere", old = [==[    elseif row.starts == "" or target:sub(1, #row.starts) ~= row.starts then]==], new = [==[    elseif row.starts == "" or not target:find(row.starts, 1, true) then]==] },
  { id = "DK28", file = "tools/check-docs.lua", desc = "traceProblems: the opening words ignore case", old = [==[    elseif row.starts == "" or target:sub(1, #row.starts) ~= row.starts then]==], new = [==[    elseif row.starts == "" or target:sub(1, #row.starts):lower() ~= row.starts:lower() then]==] },
  { id = "DK29", file = "tools/check-docs.lua", desc = "traceProblems: a row covered by nothing passes", old = [==[    if #row.cover == 0 then bad(row, "covered by nothing") end
]==], new = [==[]==] },
  { id = "DK30", file = "tools/check-docs.lua", desc = "traceProblems: a checklist id is matched unanchored", old = [==[      if token:match("^%u%u%-%d%d$") then]==], new = [==[      if token:match("%u%u%-%d%d") then]==] },
  { id = "DK31", file = "tools/check-docs.lua", desc = "traceProblems: an id missing from the checklist passes", old = [==[        if not ids[token] then]==], new = [==[        if false then]==] },
  { id = "DK32", file = "tools/check-docs.lua", desc = "traceProblems: any .lua file counts as a spec", old = [==[      elseif token:match("^spec/.+_spec%.lua$") then]==], new = [==[      elseif token:match("^spec/.+%.lua$") then]==] },
  { id = "DK33", file = "tools/check-docs.lua", desc = "traceProblems: a missing spec file passes", old = [==[        if not exists(token) then]==], new = [==[        if false then]==] },
  { id = "DK34", file = "tools/check-docs.lua", desc = "traceProblems: a criterion without a row passes", old = [==[    if not done[c.ref] then]==], new = [==[    if false then]==] },
  { id = "DK35", file = "tools/check-docs.lua", desc = "cli: the checklist is read from the current directory", old = [==[local root = (arg and arg[0] or ""):match("^(.*)/tools/[^/]+$") or "."]==], new = [==[local root = "."]==] },
  { id = "DK36", file = "tools/check-docs.lua", desc = "cli: spec files are looked up from the current directory", old = [==[    local f = io.open(root .. "/" .. p, "rb")]==], new = [==[    local f = io.open(p, "rb")]==] },
  { id = "DK37", file = "tools/check-docs.lua", desc = "cli: exits 0 with problems", old = [==[os.exit(#problems == 0 and 0 or 1)]==], new = [==[os.exit(0)]==] },
  { id = "DK38", file = "tools/check-docs.lua", desc = "cli: an argument after --prd <file> is accepted", old = [==[  if not prd or args[3] then]==], new = [==[  if not prd then]==] },
  { id = "DK39", file = "tools/check-docs.lua", desc = "cli: an unknown argument is accepted", old = [==[elseif #args > 0 then]==], new = [==[elseif false then]==] },
  { id = "DK40", file = "README.md", desc = "README: the debug command is not listed", old = [==[| `/charactercodex debug` | Print the addon's state, for a bug report |
]==], new = [==[]==] },
  { id = "DK41", file = "README.md", desc = "README: a command the addon does not have", old = [==[and `/charactercodex` keep working]==], new = [==[and `/codex` keep working]==] },
  { id = "DK42", file = "README.md", desc = "README: a settings label the page does not show", old = [==[- **Show notes in player tooltips**: on by default.]==], new = [==[- **Show notes in tooltips**: on by default.]==] },
  { id = "DK43", file = "README.md", desc = "README: a Retail version of the TOC is missing", old = [==[- **Retail** (12.1.5 and 12.1.7)]==], new = [==[- **Retail** (12.1.5)]==] },
  { id = "DK44", file = "README.md", desc = "README: Chattynator is not named", old = [==[- **Chattynator:** ratings, and hovering a name shows your note.
]==], new = [==[]==] },
  { id = "DK45", file = "README.md", desc = "README: Glass is claimed to show the note on hover", old = [==[- **Glass:** ratings show, but hovering a name shows no note, because Glass gives addons no way to react to hovering.]==], new = [==[- **Glass:** ratings, and hovering a name shows your note.]==] },
  { id = "DK46", file = "README.md", desc = "README: a link to a file that does not exist", old = [==[[DESIGN.md](DESIGN.md)]==], new = [==[[DESIGN.md](docs/DESIGN.md)]==] },
  { id = "DK47", file = "docs/curseforge.md", desc = "curseforge.md: the wrong language count", old = [==[- **11 languages.**]==], new = [==[- **12 languages.**]==] },
  { id = "DK48", file = "docs/testing/in-game-checklist.md", desc = "checklist: two items with one id", old = [==[- [ ] **BG-02** [Forever]]==], new = [==[- [ ] **BG-01** [Forever]]==] },
  { id = "DK49", file = "CHANGELOG.md", desc = "CHANGELOG: the heading lacks the beta marker and the date", old = [==[## 0.1.0 (beta), 2026-11-29]==], new = [==[## 0.1.0]==] },
  { id = "DK50", file = "CHANGELOG.md", desc = "CHANGELOG: no known issues (the top section's, by its first line)", old = [==[or while Blizzard restricts addons: it waits.

### Known issues

- Retail]==], new = [==[or while Blizzard restricts addons: it waits.

### Notes

- Retail]==] },
  -- TASK-021: probes promoted after CK18-CK21 (DK51-DK62).
  { id = "DK51", file = "tools/check-docs.lua", desc = "tierOf: a tier name anywhere in the heading opens the tier", old = [==[    if heading:sub(1, #t[1]) == t[1] then return t[2] end]==], new = [==[    if heading:find(t[1], 1, true) then return t[2] end]==] },
  { id = "DK52", file = "tools/check-docs.lua", desc = "checklist: an item whose text is only spaces is accepted", old = [==[%[(%a+)%] (%S.*)$")]==], new = [==[%[(%a+)%] (.*)$")]==] },
  { id = "DK53", file = "tools/check-docs.lua", desc = "trace: any heading that mentions In-game trace opens the table", old = [==[line:match("^###%s+In%-game trace%s*$")]==], new = [==[line:match("In%-game trace")]==] },
  { id = "DK54", file = "tools/check-docs.lua", desc = "criteria: a blank or indented bullet counts as a criterion", old = [==[local text = line:match("^%- (%S.*)$")]==], new = [==[local text = line:match("^%- (.*)$")]==] },
  { id = "DK55", file = "tools/check-docs.lua", desc = "requirements: an indented requirement bullet is not read", old = [==[line:match("^%s*%- `(PRD]==], new = [==[line:match("^%- `(PRD]==] },
  { id = "DK56", file = "tools/check-docs.lua", desc = "criteria: the feature block runs on past a heading outside it", old = [==[      if a then area, k = a, 0 elseif line:match("^#") then area = nil end]==], new = [==[      if a then area, k = a, 0 end]==] },
  { id = "DK57", file = "tools/check-docs.lua", desc = "criteria: a rule line does not end the list", old = [==[line:match("^%-%-%-") or ]==], new = [==[]==] },
  { id = "DK58", file = "tools/check-docs.lua", desc = "traceProblems: a row does not mark its criterion done", old = [==[    done[row.ref] = true
]==], new = [==[]==] },
  { id = "DK59", file = "tools/check-docs.lua", desc = "cli: an unreadable file exits 1, not 2", old = [==[    io.stderr:write("check-docs: cannot read " .. path .. "\n")
    os.exit(2)]==], new = [==[    io.stderr:write("check-docs: cannot read " .. path .. "\n")
    os.exit(1)]==] },
  { id = "DK60", file = "tools/check-docs.lua", desc = "trace: cells keep their trailing spaces", old = [==[local function trim(s) return (s:gsub("^%s+", ""):gsub("%s+$", "")) end]==], new = [==[local function trim(s) return (s:gsub("^%s+", "")) end]==] },
  { id = "DK61", file = "tools/check-docs.lua", desc = "checklist: a ### group heading resets the tier", old = [==[    local h = line:match("^##%s+(.-)%s*$")]==], new = [==[    local h = line:match("^#+%s+(.-)%s*$")]==] },
  { id = "DK62", file = "tools/check-docs.lua", desc = "trace: a row with 4 cells is accepted", old = [==[      if #cells ~= 3 then]==], new = [==[      if #cells < 3 then]==] },
  -- TASK-021 validation round 1: the docs' claims tied to the code, the TOC and the locale
  -- table (DK63-DK100) and the new text checks of tools/check-docs.lua (DK101-DK122).
  { id = "DK63", file = "docs/curseforge.md", desc = "curseforge.md: Glass is claimed to show the note on hover", old = [==[In Glass the ratings show, but hovering a name shows no note,]==], new = [==[In Glass the ratings show, and hovering a name shows your note,]==] },
  { id = "DK64", file = "docs/curseforge.md", desc = "curseforge.md: Retail's second version is missing", old = [==[**Retail** (12.1.5 and 12.1.7)]==], new = [==[**Retail** (12.1.5)]==] },
  { id = "DK65", file = "docs/curseforge.md", desc = "curseforge.md: a Forever version the TOC does not list", old = [==[**WoW Forever** (1.60.1)]==], new = [==[**WoW Forever** (1.60.2)]==] },
  { id = "DK66", file = "docs/curseforge.md", desc = "curseforge.md: Classic is listed as supported", old = [==[- ❌ **Classic** (Classic Era, Anniversary, Season of Discovery, Classic progression servers): not supported]==], new = [==[- ✅ **Classic** (Classic Era, Anniversary, Season of Discovery, Classic progression servers)]==] },
  { id = "DK67", file = "README.md", desc = "README: Classic is supported", old = [==[Classic progression servers) is not supported.]==], new = [==[Classic progression servers) is supported.]==] },
  { id = "DK68", file = "README.md", desc = "README: Chattynator's hover is not supported", old = [==[- **Chattynator:** ratings, and hovering a name shows your note.]==], new = [==[- **Chattynator:** ratings only; hovering a name is not supported.]==] },
  { id = "DK69", file = "README.md", desc = "README: ElvUI's hover is not supported", old = [==[through ElvUI's own chat hook, before the name's brackets, and hovering a name shows your note.]==], new = [==[through ElvUI's own chat hook, before the name's brackets; hovering a name is not supported.]==] },
  { id = "DK70", file = "CHANGELOG.md", desc = "CHANGELOG: a chat addon the addon does not support", old = [==[Works with Blizzard chat, ElvUI, Prat, Chattynator and Glass.]==], new = [==[Works with Blizzard chat, ElvUI, Prat, Chattynator, Glass and WIM.]==] },
  { id = "DK71", file = "CHANGELOG.md", desc = "CHANGELOG: the wrong language count", old = [==[**11 languages:**]==], new = [==[**12 languages:**]==] },
  { id = "DK72", file = "CHANGELOG.md", desc = "CHANGELOG: Classic is a supported client", old = [==[First public beta. For WoW Forever 1.60.1 and Retail 12.1.5 and 12.1.7.]==], new = [==[First public beta. For WoW Forever 1.60.1, Retail 12.1.5 and 12.1.7, and Classic.]==] },
  { id = "DK73", file = "CHANGELOG.md", desc = "CHANGELOG: a note limit the addon does not have", old = [==[a note of up to 1000 characters.]==], new = [==[a note of up to 5000 characters.]==] },
  { id = "DK74", file = "README.md", desc = "README: a note limit the addon does not have", old = [==[a note of up to 1000 characters.]==], new = [==[a note of up to 2000 characters.]==] },
  { id = "DK75", file = "docs/curseforge.md", desc = "curseforge.md: a note limit the addon does not have", old = [==[Up to 1000 characters.]==], new = [==[Up to 500 characters.]==] },
  { id = "DK76", file = "README.md", desc = "README: ratings in chat are off by default", old = [==[- **Show ratings in chat**: on by default.]==], new = [==[- **Show ratings in chat**: off by default.]==] },
  { id = "DK77", file = "README.md", desc = "README: the licence is MIT", old = [==[GPL-3.0, see [LICENSE](LICENSE).]==], new = [==[MIT, see [LICENSE](LICENSE).]==] },
  { id = "DK78", file = "docs/curseforge.md", desc = "curseforge.md: another CurseForge project id", old = [==[CurseForge project 1837735]==], new = [==[CurseForge project 1837736]==] },
  { id = "DK79", file = "CHANGELOG.md", desc = "CHANGELOG: a date that does not exist", old = [==[## 0.1.0 (beta), 2026-11-29]==], new = [==[## 0.1.0 (beta), 9999-99-99]==] },
  { id = "DK80", file = "docs/curseforge.md", desc = "curseforge.md: the settings page is under Interface", old = [==[Open **Options > AddOns > Player Codex**]==], new = [==[Open **Options > Interface > Player Codex**]==] },
  { id = "DK81", file = "docs/curseforge.md", desc = "curseforge.md: the import button has another label", old = [==[click **Import**]==], new = [==[click **Import notes**]==] },
  { id = "DK82", file = "README.md", desc = "README: the bug report asks for a subcommand that does not exist", old = [==[Include the output of `/charactercodex debug`.]==], new = [==[Include the output of `/charactercodex dbg`.]==] },
  { id = "DK83", file = "CHANGELOG.md", desc = "CHANGELOG: a subcommand that does not exist", old = [==[`/charactercodex debug` prints a report for bug reports.]==], new = [==[`/charactercodex status` prints a report for bug reports.]==] },
  { id = "DK84", file = "docs/testing/in-game-checklist.md", desc = "checklist SL-02: the macro uses a subcommand that does not exist", old = [==[A macro with `/charactercodex debug` prints the report]==], new = [==[A macro with `/charactercodex dbg` prints the report]==] },
  { id = "DK85", file = "README.md", desc = "README: a command outside backticks that the addon does not have", old = [==[Restart the game or type `/reload`.]==], new = [==[Restart the game or type /codex reload.]==] },
  { id = "DK86", file = "docs/testing/in-game-checklist.md", desc = "checklist BG-05: a debug line the addon does not print", old = [==["Chat locked (cached): yes"]==], new = [==["Chat blocked: yes"]==] },
  { id = "DK87", file = "docs/testing/in-game-checklist.md", desc = "checklist BG-09: a strip text the addon does not show", old = [==["Chat ratings paused: PvP match. Back when it ends."]==], new = [==["Chat paused."]==] },
  { id = "DK88", file = "docs/testing/in-game-checklist.md", desc = "checklist SL-01: a hint the addon does not print", old = [==["Use the full name, for example /charactercodex Thrall Doomhammer."]==], new = [==["Type more."]==] },
  { id = "DK89", file = "docs/testing/in-game-checklist.md", desc = "checklist ST-02: a checkbox label the page does not show", old = [==["Show ratings in chat" off]==], new = [==["Show chat ratings" off]==] },
  { id = "DK90", file = "docs/testing/in-game-checklist.md", desc = "checklist BG-03: a reference to an item that does not exist", old = [==[the same as BG-02.]==], new = [==[the same as BG-92.]==] },
  { id = "DK91", file = "docs/testing/in-game-checklist.md", desc = "checklist: a zip of another version", old = [==[unpack `PlayerCodex-]==], new = [==[unpack `PlayerCodex-9]==] },
  { id = "DK92", file = "docs/testing/in-game-checklist.md", desc = "checklist RT-01: another addon version", old = [==[shows Player Codex ]==], new = [==[shows Player Codex 9]==] },
  { id = "DK93", file = "docs/testing/in-game-checklist.md", desc = "checklist: the forced-failure item DB-02 is gone", old = [==[**DB-02**]==], new = [==[**DB-92**]==] },
  { id = "DK94", file = "docs/testing/in-game-checklist.md", desc = "checklist: the Retail battleground smoke test RT-04 is gone", old = [==[**RT-04**]==], new = [==[**RT-94**]==] },
  { id = "DK95", file = "docs/testing/in-game-checklist.md", desc = "checklist: BG-11, which the PRD trace and RT-04 cite, is renamed", old = [==[**BG-11**]==], new = [==[**BG-91**]==] },
  { id = "DK96", file = "docs/testing/in-game-checklist.md", desc = "checklist AX-03: the search clear button is claimed to name itself on hover", old = [==[the standing buttons, the list filters and a row's X.]==], new = [==[the standing buttons, the list filters, a row's X and the search clear button.]==] },
  { id = "DK97", file = "docs/testing/in-game-checklist.md", desc = "checklist: an unknown frame name", old = [==[`PlayerCodexListWindow`]==], new = [==[`PlayerCodexListWindows`]==] },
  { id = "DK98", file = "docs/testing/in-game-checklist.md", desc = "checklist NW-04: a counter that is not the limit", old = [==[the counter reads “1000 / 1000” in amber]==], new = [==[the counter reads “500 / 500” in amber]==] },
  { id = "DK99", file = "docs/testing/in-game-checklist.md", desc = "checklist TT-02: a note length that is not the limit", old = [==[With a 1000-character note the tooltip shows about four lines]==], new = [==[With a 500-character note the tooltip shows about four lines]==] },
  { id = "DK100", file = "README.md", desc = "README: a link to the licence that does not exist", old = [==[[LICENSE](LICENSE)]==], new = [==[[LICENCE](LICENCE)]==] },
  { id = "DK101", file = "tools/check-docs.lua", desc = "quoted: an attribute's quote counts as a quoted string", old = [==[      if line:sub(a - 1, a - 1) ~= "=" then out[#out + 1]]==], new = [==[      if true then out[#out + 1]]==] },
  { id = "DK102", file = "tools/check-docs.lua", desc = "sourcePatterns: a run of placeholders and no letters is a pattern", old = [==[      if #literal:gsub("[^%a\128-\255]", "") >= 3 then out[#out + 1] = toPattern(run) end]==], new = [==[      if true then out[#out + 1] = toPattern(run) end]==] },
  { id = "DK103", file = "tools/check-docs.lua", desc = "sourcePatterns: only runs from the first word", old = [==[  for i = 1, #words do
    for j = i, #words do]==], new = [==[  for i = 1, 1 do
    for j = i, #words do]==] },
  { id = "DK104", file = "tools/check-docs.lua", desc = "sourcePatterns: only single words", old = [==[    for j = i, #words do
      local run]==], new = [==[    for j = i, i do
      local run]==] },
  { id = "DK105", file = "tools/check-docs.lua", desc = "trimEnd: trailing punctuation and ellipses stay", old = [==[    local t = s:gsub("…$", ""):gsub("[%s:;,%.!%?]$", "")]==], new = [==[    local t = s]==] },
  { id = "DK106", file = "tools/check-docs.lua", desc = "toPattern: a placeholder matches nothing", old = [==[  return "^" .. s:gsub("\1", "%%%%"):gsub("\2", ".+") .. "$"]==], new = [==[  return "^" .. s:gsub("\1", "%%%%"):gsub("\2", "") .. "$"]==] },
  { id = "DK107", file = "tools/check-docs.lua", desc = "unknownQuoted: a quote anywhere inside a source passes", old = [==[      if s:find(p) then known = true; break end]==], new = [==[      if s:find(p:sub(2, -2), 1, true) then known = true; break end]==] },
  { id = "DK108", file = "tools/check-docs.lua", desc = "commands: a command in prose is not looked at", old = [==[      if (a == 1 or before:match("[%s%(\"“]")) and not after:match("[/_%.%-%w]") then]==], new = [==[      if false then]==] },
  { id = "DK109", file = "tools/check-docs.lua", desc = "commands: a command in a code span is not looked at", old = [==[      local cmd = span:match("^(/%a+)")]==], new = [==[      local cmd = nil]==] },
  { id = "DK110", file = "tools/check-docs.lua", desc = "commands: a path is read as a command", old = [==[      if (a == 1 or before:match("[%s%(\"“]")) and not after:match("[/_%.%-%w]") then]==], new = [==[      if true then]==] },
  { id = "DK111", file = "tools/check-docs.lua", desc = "commandProblems: what follows the addon command is never checked", old = [==[      if c.span and a ~= "" and not cfg.subs[a] and not nameish then]==], new = [==[      if false then]==] },
  { id = "DK112", file = "tools/check-docs.lua", desc = "commandProblems: any word after the addon command is a name", old = [==[      local nameish = c.args:match("^[<%u]") or c.args:find("-", 1, true)]==], new = [==[      local nameish = c.args:match("^%a")]==] },
  { id = "DK113", file = "tools/check-docs.lua", desc = "commandProblems: the addon command is case-sensitive", old = [==[    local lower = c.cmd:lower()]==], new = [==[    local lower = c.cmd]==] },
  { id = "DK114", file = "tools/check-docs.lua", desc = "commandProblems: an unknown command passes", old = [==[    elseif not cfg.other[lower] then]==], new = [==[    elseif false then]==] },
  { id = "DK115", file = "tools/check-docs.lua", desc = "refProblems: the command line does not check the references", old = [==[for _, p in ipairs(D.refProblems(items)) do problems[#problems + 1] = p end
]==], new = [==[
]==] },
  { id = "DK116", file = "tools/check-docs.lua", desc = "prdRefProblems: an open question that is not there passes", old = [==[      if area == "OQ" then ok = questions["OQ-" .. n] else]==], new = [==[      if area == "OQ" then ok = true else]==] },
  { id = "DK117", file = "tools/check-docs.lua", desc = "prdRefProblems: a requirement that is not there passes", old = [==[reqs[("PRD-%s-REQ-%s"):format(area, n)] ~= nil end]==], new = [==[true end]==] },
  { id = "DK118", file = "tools/check-docs.lua", desc = "the command line does not check the PRD pointers", old = [==[  for _, p in ipairs(D.prdRefProblems(items, text)) do problems[#problems + 1] = p end
]==], new = [==[
]==] },
  { id = "DK119", file = "tools/check-docs.lua", desc = "validDate: every year divisible by 4 is a leap year", old = [==[(y % 4 == 0 and (y % 100 ~= 0 or y % 400 == 0))]==], new = [==[(y % 4 == 0)]==] },
  { id = "DK120", file = "tools/check-docs.lua", desc = "validDate: a day up to 31 in any month", old = [==[  return d <= days]==], new = [==[  return d <= 31]==] },
  { id = "DK121", file = "tools/check-docs.lua", desc = "withoutCode: a code span is read as text", old = [==[  return (text:gsub("`[^`\n]*`", " "))]==], new = [==[  return text]==] },
  { id = "DK122", file = "tools/check-docs.lua", desc = "idRefs: any id passes", old = [==[    if not ids[id] then bad[#bad + 1] = id end]==], new = [==[    if false then bad[#bad + 1] = id end]==] },
  { id = "DK123", file = "tools/check-docs.lua", desc = "sourcePatterns: a run with a letter or two of its own is a pattern (\"%dd\" accepts any text ending in d)", old = [==[      if #literal:gsub("[^%a\128-\255]", "") >= 3 then out[#out + 1] = toPattern(run) end]==], new = [==[      if #literal:gsub("[^%a\128-\255]", "") >= 1 then out[#out + 1] = toPattern(run) end]==] },
  { id = "DK124", file = "docs/curseforge.md", desc = "curseforge.md: Prat is not named in the chat addons", old = [==[ElvUI (with its chat module on), Prat and Chattynator.]==], new = [==[ElvUI (with its chat module on) and Chattynator.]==] },
  { id = "DK125", file = "docs/testing/in-game-checklist.md", desc = "checklist VP-03: a Retail patch the TOC does not list", old = [==[When Retail 12.1.7 goes live]==], new = [==[When Retail 12.1.9 goes live]==] },
  { id = "DK126", file = "README.md", desc = "README: tooltip notes are off by default", old = [==[- **Show notes in player tooltips**: on by default.]==], new = [==[- **Show notes in player tooltips**: off by default.]==] },
  { id = "DK127", file = "docs/testing/in-game-checklist.md", desc = "checklist ST-01: a settings page the addon does not register", old = [==[Options, AddOns, Player Codex shows the title]==], new = [==[Options, AddOns, Codex shows the title]==] },
  { id = "DK128", file = "docs/testing/in-game-checklist.md", desc = "checklist GL-02: Glass is claimed to show a tooltip", old = [==[Hovering a name shows no Player Codex tooltip and no error.]==], new = [==[Hovering a name shows the note and no error.]==] },
  { id = "DK129", file = "docs/testing/in-game-checklist.md", desc = "checklist GL-02: a requirement pointer the PRD does not have", old = [==[(COMPAT-007)]==], new = [==[(COMPAT-070)]==] },
  -- TASK-025: the marker renderer, its settings and every surface (MR).
  { id = "MR01", file = "PlayerCodex/Core/Format.lua", desc = "CleanWord: control characters are kept", old = [==[  if lead >= 32 and lead < 127 then return 0 end]==], new = [==[  if lead < 127 then return 0 end]==] },
  { id = "MR02", file = "PlayerCodex/Core/Format.lua", desc = "CleanWord: DEL (127) is kept", old = [==[  if lead >= 32 and lead < 127 then return 0 end]==], new = [==[  if lead >= 32 and lead <= 127 then return 0 end]==] },
  { id = "MR03", file = "PlayerCodex/Core/Format.lua", desc = "CleanWord: the trailing edge is not trimmed", old = [==[  return Util.trim(table.concat(out))]==], new = [==[  return table.concat(out)]==] },
  { id = "MR04", file = "PlayerCodex/Core/Format.lua", desc = "CleanWord: a non-string is returned as it is", old = [==[  if type(s) ~= "string" then return "" end
  local out, i = {}, 1]==], new = [==[  if type(s) ~= "string" then return s end
  local out, i = {}, 1]==] },
  { id = "MR05", file = "PlayerCodex/Core/Format.lua", desc = "CleanWord: 13 letters kept", old = [==[  while i <= #s and #out < Format.MAX_WORD do]==], new = [==[  while i <= #s and #out < Format.MAX_WORD + 1 do]==] },
  { id = "MR06", file = "PlayerCodex/Core/Format.lua", desc = "CleanWord: a letter cut short by the end of the string is kept (a dangling lead)", old = [==[    if not b or b < 128 or b > 191 then return nil end]==], new = [==[    if b and (b < 128 or b > 191) then return nil end]==] },
  { id = "MR07", file = "PlayerCodex/Core/Format.lua", desc = "CleanWord: leading spaces take a letter's place", old = [==[      if letter ~= " " or #out > 0 then out[#out + 1] = letter end -- no leading spaces]==], new = [==[      out[#out + 1] = letter]==] },
  { id = "MR08", file = "PlayerCodex/Core/Format.lua", desc = "MAX_WORD is 13", old = [==[Format.MAX_WORD = 12]==], new = [==[Format.MAX_WORD = 13]==] },
  { id = "MR09", file = "PlayerCodex/Core/Format.lua", desc = "Columns: a non-string counts as 1", old = [==[  if type(text) ~= "string" then return 0 end
  return colLen(text)]==], new = [==[  if type(text) ~= "string" then return 1 end
  return colLen(text)]==] },
  { id = "MR10", file = "PlayerCodex/Core/Format.lua", desc = "Columns: bytes, not columns", old = [==[  return colLen(text)]==], new = [==[  return #text]==] },
  { id = "MR11", file = "PlayerCodex/Core/Store.lua", desc = "DEFAULTS: the word shows by default", old = [==[  markerShowIcon = true, markerShowWord = false, markerWordSource = "default",
  markerWords]==], new = [==[  markerShowIcon = true, markerShowWord = true, markerWordSource = "default",
  markerWords]==] },
  { id = "MR12", file = "PlayerCodex/Core/Store.lua", desc = "DEFAULTS: Group Finder notes off", old = [==[  chatIcons = true, tooltipNotes = true, windows = {}, lfgNotes = true,]==], new = [==[  chatIcons = true, tooltipNotes = true, windows = {}, lfgNotes = false,]==] },
  { id = "MR13", file = "PlayerCodex/Core/Store.lua", desc = "DEFAULTS: the custom source by default", old = [==[markerWordSource = "default",
  markerWords]==], new = [==[markerWordSource = "custom",
  markerWords]==] },
  { id = "MR14", file = "PlayerCodex/Core/Store.lua", desc = "WORD_SOURCES: custom is not a source", old = [==[Store.WORD_SOURCES = { "default", "custom" }]==], new = [==[Store.WORD_SOURCES = { "default" }]==] },
  { id = "MR15", file = "PlayerCodex/Core/Store.lua", desc = "Migrate: both choices off is kept (MARK-003)", old = [==[  if not settings.markerShowIcon and not settings.markerShowWord then settings.markerShowIcon = true end
]==], new = [==[]==] },
  { id = "MR16", file = "PlayerCodex/Core/Store.lua", desc = "Migrate: both off turns the word on instead", old = [==[not settings.markerShowWord then settings.markerShowIcon = true end]==], new = [==[not settings.markerShowWord then settings.markerShowWord = true end]==] },
  { id = "MR17", file = "PlayerCodex/Core/Store.lua", desc = "Migrate: an unknown source is kept (MARK-005)", old = [==[  if not WORD_SOURCE[settings.markerWordSource] then settings.markerWordSource = "default" end
]==], new = [==[]==] },
  { id = "MR18", file = "PlayerCodex/Core/Store.lua", desc = "Migrate: the stored words are not cleaned (MARK-010)", old = [==[  for _, status in ipairs(WORDS) do words[status] = Format.CleanWord(words[status]) end
]==], new = [==[]==] },
  { id = "MR19", file = "PlayerCodex/Core/Store.lua", desc = "Migrate: a table default is shared between stores", old = [==[  if type(default) ~= "table" then return default end
  local out = {}]==], new = [==[  if true then return default end
  local out = {}]==] },
  { id = "MR20", file = "PlayerCodex/Core/Store.lua", desc = "SetSetting: the icon may go off while the word is off (MARK-002)", old = [==[  if name == "markerShowIcon" then return not v and not settings.markerShowWord end]==], new = [==[  if name == "markerShowIcon" then return false end]==] },
  { id = "MR21", file = "PlayerCodex/Core/Store.lua", desc = "SetSetting: the word may go off while the icon is off (MARK-002)", old = [==[  if name == "markerShowWord" then return not v and not settings.markerShowIcon end]==], new = [==[  if name == "markerShowWord" then return false end]==] },
  { id = "MR22", file = "PlayerCodex/Core/Store.lua", desc = "SetSetting: turning the icon on is refused while the word is off", old = [==[  if name == "markerShowIcon" then return not v and not settings.markerShowWord end]==], new = [==[  if name == "markerShowIcon" then return not settings.markerShowWord end]==] },
  { id = "MR23", file = "PlayerCodex/Core/Store.lua", desc = "SetSetting: the icon checks itself, not the word", old = [==[  if name == "markerShowIcon" then return not v and not settings.markerShowWord end]==], new = [==[  if name == "markerShowIcon" then return not v and not settings.markerShowIcon end]==] },
  { id = "MR24", file = "PlayerCodex/Core/Store.lua", desc = "SetSetting: any word source is stored (MARK-005)", old = [==[  if name == "markerWordSource" then return not WORD_SOURCE[v] end]==], new = [==[  if name == "markerWordSource" then return false end]==] },
  { id = "MR25", file = "PlayerCodex/Core/Store.lua", desc = "SetSetting: the words are stored as given (MARK-009)", old = [==[  if name == "markerWords" then v = cleanWords(v) end
]==], new = [==[]==] },
  { id = "MR26", file = "PlayerCodex/Core/Store.lua", desc = "SetSetting: a refused marker choice still reports success", old = [==[  if refused(name, v, settings) then return false end]==], new = [==[  if refused(name, v, settings) then return true end]==] },
  { id = "MR27", file = "PlayerCodex/Core/Store.lua", desc = "cleanWords: a secret word is cleaned unvetted (raises)", old = [==[    out[status] = canRead(word) and Format.CleanWord(word) or ""]==], new = [==[    out[status] = Format.CleanWord(word)]==] },
  { id = "MR28", file = "PlayerCodex/Core/Store.lua", desc = "cleanWords: the caller's table is cleaned in place and kept", old = [==[  local out = {}
  for _, status in ipairs(WORDS) do
    local word = t[status]]==], new = [==[  local out = t
  for _, status in ipairs(WORDS) do
    local word = t[status]]==] },
  { id = "MR29", file = "PlayerCodex/Core/Marker.lua", desc = "ShowWord: on whenever the store is not loaded", old = [==[  return Store.Setting("markerShowWord") == true]==], new = [==[  return Store.Setting("markerShowWord") ~= false]==] },
  { id = "MR30", file = "PlayerCodex/Core/Marker.lua", desc = "ShowIcon: both off reads as nothing (never-empty broken)", old = [==[  return Store.Setting("markerShowIcon") == true or not Marker.ShowWord()]==], new = [==[  return Store.Setting("markerShowIcon") == true]==] },
  { id = "MR31", file = "PlayerCodex/Core/Marker.lua", desc = "ShowIcon: the icon shows whatever is stored", old = [==[  return Store.Setting("markerShowIcon") == true or not Marker.ShowWord()]==], new = [==[  return true]==] },
  { id = "MR32", file = "PlayerCodex/Core/Marker.lua", desc = "WordSource: any stored value is the source", old = [==[  if Store.Setting("markerWordSource") == "custom" then return "custom" end
  return "default"]==], new = [==[  return Store.Setting("markerWordSource") or "default"]==] },
  { id = "MR33", file = "PlayerCodex/Core/Marker.lua", desc = "Word: the word shows even while it is off (MARK-008)", old = [==[  if not Marker.ShowWord() then return statusLabel(status) end
]==], new = [==[]==] },
  { id = "MR34", file = "PlayerCodex/Core/Marker.lua", desc = "Word: the custom source is ignored (MARK-007)", old = [==[  if Marker.WordSource() == "custom" then]==], new = [==[  if false then]==] },
  { id = "MR35", file = "PlayerCodex/Core/Marker.lua", desc = "Word: a blank custom word shows as blank (MARK-011)", old = [==[    if word ~= "" then return word end]==], new = [==[    return word]==] },
  { id = "MR36", file = "PlayerCodex/Core/Marker.lua", desc = "Word: a stored word is shown uncleaned", old = [==[    local word = Format.CleanWord(type(words) == "table" and words[status] or nil)]==], new = [==[    local word = type(words) == "table" and words[status] or ""]==] },
  { id = "MR37", file = "PlayerCodex/Core/Marker.lua", desc = "Word: a non-status gets a word", old = [==[  if not HEX[status] then return nil end
  if not Marker.ShowWord()]==], new = [==[  if not Marker.ShowWord()]==] },
  { id = "MR38", file = "PlayerCodex/Core/Marker.lua", desc = "defaultWord: positive reads Neutral", old = [==[  if status == "positive" then return L["Good@@rating word"] end]==], new = [==[  if status == "positive" then return L["Neutral@@rating word"] end]==] },
  { id = "MR39", file = "PlayerCodex/Core/Marker.lua", desc = "defaultWord: neutral reads Bad", old = [==[  if status == "neutral" then return L["Neutral@@rating word"] end]==], new = [==[  if status == "neutral" then return L["Bad@@rating word"] end]==] },
  { id = "MR40", file = "PlayerCodex/Core/Marker.lua", desc = "defaultWord: the status label key, not the rating word's", old = [==[  if status == "neutral" then return L["Neutral@@rating word"] end]==], new = [==[  if status == "neutral" then return L["Neutral"] end]==] },
  { id = "MR41", file = "PlayerCodex/Core/Marker.lua", desc = "statusLabel: positive reads Neutral", old = [==[  if status == "positive" then return L["Positive"] end]==], new = [==[  if status == "positive" then return L["Neutral"] end]==] },
  { id = "MR42", file = "PlayerCodex/Core/Marker.lua", desc = "statusLabel: neutral reads Negative", old = [==[  if status == "neutral" then return L["Neutral"] end
  return L["Negative"]]==], new = [==[  if status == "neutral" then return L["Negative"] end
  return L["Negative"]]==] },
  { id = "MR43", file = "PlayerCodex/Core/Marker.lua", desc = "statusLabel: negative reads Positive", old = [==[  return L["Negative"]]==], new = [==[  return L["Positive"]]==] },
  { id = "MR44", file = "PlayerCodex/Core/Marker.lua", desc = "HEX: negative in the fill hue (Two-Tone Status)", old = [==[negative = "ff6e5c" }]==], new = [==[negative = "dc3b2c" }]==] },
  { id = "MR45", file = "PlayerCodex/Core/Marker.lua", desc = "HEX: positive in neutral's hue", old = [==[local HEX = { positive = "6fe064",]==], new = [==[local HEX = { positive = "ffcf4a",]==] },
  { id = "MR46", file = "PlayerCodex/Core/Marker.lua", desc = "NamePrefix: the icon while it is off", old = [==[  if not HEX[status] or not Marker.ShowIcon() then return "" end]==], new = [==[  if not HEX[status] then return "" end]==] },
  { id = "MR47", file = "PlayerCodex/Core/Marker.lua", desc = "NamePrefix: the icon at the row size (16), not 13", old = [==[  return Icons.Texture(status, Icons.SIZES.tooltip) .. " "]==], new = [==[  return Icons.Texture(status, Icons.SIZES.row) .. " "]==] },
  { id = "MR48", file = "PlayerCodex/Core/Marker.lua", desc = "NamePrefix: no space after the icon", old = [==[  return Icons.Texture(status, Icons.SIZES.tooltip) .. " "]==], new = [==[  return Icons.Texture(status, Icons.SIZES.tooltip)]==] },
  { id = "MR49", file = "PlayerCodex/Core/Marker.lua", desc = "TooltipLabel: the word unescaped (MARK-012)", old = [==[  return Marker.NamePrefix(status) .. Format.Escape(word)]==], new = [==[  return Marker.NamePrefix(status) .. word]==] },
  { id = "MR50", file = "PlayerCodex/Core/Marker.lua", desc = "TooltipLabel: no icon", old = [==[  return Marker.NamePrefix(status) .. Format.Escape(word)]==], new = [==[  return Format.Escape(word)]==] },
  { id = "MR51", file = "PlayerCodex/Core/Marker.lua", desc = "TooltipLabel: the columns are ignored (the tooltip widens past 268)", old = [==[  if columns ~= nil then word = (Format.Truncate(word, 1, columns)) end
]==], new = [==[]==] },
  { id = "MR52", file = "PlayerCodex/Core/Marker.lua", desc = "Chat: the icon while it is off", old = [==[  local out = Marker.ShowIcon() and Icons.ChatString(status) or ""]==], new = [==[  local out = Icons.ChatString(status)]==] },
  { id = "MR53", file = "PlayerCodex/Core/Marker.lua", desc = "Chat: the icon at 13, not the chat font height (CHAT-003)", old = [==[  local out = Marker.ShowIcon() and Icons.ChatString(status) or ""]==], new = [==[  local out = Marker.ShowIcon() and Icons.Texture(status, Icons.SIZES.tooltip) or ""]==] },
  { id = "MR54", file = "PlayerCodex/Core/Marker.lua", desc = "Chat: no word while it shows", old = [==[  if Marker.ShowWord() then
    out = out .. Marker.SIGNATURE]==], new = [==[  if false then
    out = out .. Marker.SIGNATURE]==] },
  { id = "MR55", file = "PlayerCodex/Core/Marker.lua", desc = "Chat: the word unescaped (MARK-012)", old = [==[hex .. Format.Escape(Marker.Word(status)) .. "|r "]==], new = [==[hex .. Marker.Word(status) .. "|r "]==] },
  { id = "MR56", file = "PlayerCodex/Core/Marker.lua", desc = "Chat: no space after the word ([BadThrallica])", old = [==[hex .. Format.Escape(Marker.Word(status)) .. "|r "]==], new = [==[hex .. Format.Escape(Marker.Word(status)) .. "|r"]==] },
  { id = "MR57", file = "PlayerCodex/Core/Marker.lua", desc = "Chat: the word before the icon", old = [==[    out = out .. Marker.SIGNATURE .. hex]==], new = [==[    out = Marker.SIGNATURE .. hex .. Format.Escape(Marker.Word(status)) .. "|r " .. out
    out = out .. Marker.SIGNATURE .. hex]==] },
  { id = "MR58", file = "PlayerCodex/Core/Marker.lua", desc = "SIGNATURE: the alpha ff every colour code has (a coloured name reads decorated)", old = [==[Marker.SIGNATURE = "|cfe"]==], new = [==[Marker.SIGNATURE = "|cff"]==] },
  { id = "MR59", file = "PlayerCodex/Core/Marker.lua", desc = "Chat: a non-status gives \"\" (ElvUI stops asking)", old = [==[  local hex = HEX[status]
  if not hex then return nil end]==], new = [==[  local hex = HEX[status]
  if not hex then return "" end]==] },
  { id = "MR60", file = "PlayerCodex/Core/Marker.lua", desc = "IsDecorated: the word's signature is not looked for (twice decorated, two words)", old = [==[  return text:find(Icons.MARKER, 1, true) ~= nil or text:find(Marker.SIGNATURE, 1, true) ~= nil]==], new = [==[  return text:find(Icons.MARKER, 1, true) ~= nil]==] },
  { id = "MR61", file = "PlayerCodex/Core/Marker.lua", desc = "IsDecorated: the icon is not looked for", old = [==[  return text:find(Icons.MARKER, 1, true) ~= nil or text:find(Marker.SIGNATURE, 1, true) ~= nil]==], new = [==[  return text:find(Marker.SIGNATURE, 1, true) ~= nil]==] },
  { id = "MR62", file = "PlayerCodex/Core/Marker.lua", desc = "IsDecorated: a pattern find (|c.e matches any colour)", old = [==[text:find(Marker.SIGNATURE, 1, true) ~= nil]==], new = [==[text:find("|c.e") ~= nil]==] },
  { id = "MR63", file = "PlayerCodex/Core/Marker.lua", desc = "IsDecorated: only a marker at the very start counts", old = [==[  return text:find(Icons.MARKER, 1, true) ~= nil or text:find(Marker.SIGNATURE, 1, true) ~= nil]==], new = [==[  return text:find(Icons.MARKER, 1, true) == 3 or text:find(Marker.SIGNATURE, 1, true) == 1]==] },
  { id = "MR64", file = "PlayerCodex/Core/Marker.lua", desc = "IsDecorated: a non-string is searched (raises)", old = [==[  if type(text) ~= "string" then return false end
  return text:find]==], new = [==[  return text:find]==] },
  { id = "MR65", file = "PlayerCodex/UI/MarkerSlot.lua", desc = "New: the regions start shown", old = [==[  MarkerSlot.Hide(slot)
  return slot]==], new = [==[  return slot]==] },
  { id = "MR66", file = "PlayerCodex/UI/MarkerSlot.lua", desc = "New: the word in another font object", old = [==[parent:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")]==], new = [==[parent:CreateFontString(nil, "ARTWORK", "GameFontHighlight")]==] },
  { id = "MR67", file = "PlayerCodex/UI/MarkerSlot.lua", desc = "fit: the budget is ignored", old = [==[  if budget == nil or fs:GetStringWidth() <= budget then return true end]==], new = [==[  if true then return true end]==] },
  { id = "MR68", file = "PlayerCodex/UI/MarkerSlot.lua", desc = "fit: no ellipsis after a cut", old = [==[    fs:SetText(Format.Escape(cut) .. ELLIPSIS)]==], new = [==[    fs:SetText(Format.Escape(cut))]==] },
  { id = "MR69", file = "PlayerCodex/UI/MarkerSlot.lua", desc = "fit: escaped before the cut (a || pair can be split)", old = [==[  local chars = letters(word)]==], new = [==[  local chars = letters(Format.Escape(word))]==] },
  { id = "MR70", file = "PlayerCodex/UI/MarkerSlot.lua", desc = "fit: the cut keeps a trailing space before …", old = [==[    local cut = (table.concat(chars, "", 1, n):gsub(" +$", ""))]==], new = [==[    local cut = table.concat(chars, "", 1, n)]==] },
  { id = "MR71", file = "PlayerCodex/UI/MarkerSlot.lua", desc = "fit: the word unescaped (MARK-012)", old = [==[  fs:SetText(Format.Escape(word))
  if budget]==], new = [==[  fs:SetText(word)
  if budget]==] },
  { id = "MR72", file = "PlayerCodex/UI/MarkerSlot.lua", desc = "fit: a cut that does not fit counts as fitting (no icon fallback)", old = [==[  return false
end]==], new = [==[  return true
end]==] },
  { id = "MR73", file = "PlayerCodex/UI/MarkerSlot.lua", desc = "letters: bytes, not UTF-8 letters (a CJK letter split)", old = [==[  for ch in s:gmatch("[%z\1-\127\192-\255][\128-\191]*") do out[#out + 1] = ch end]==], new = [==[  for ch in s:gmatch(".") do out[#out + 1] = ch end]==] },
  { id = "MR74", file = "PlayerCodex/UI/MarkerSlot.lua", desc = "Set: no icon fallback when the word cannot show (an empty slot)", old = [==[  local showIcon = Marker.ShowIcon() or not showWord]==], new = [==[  local showIcon = Marker.ShowIcon()]==] },
  { id = "MR75", file = "PlayerCodex/UI/MarkerSlot.lua", desc = "Set: the word while it is off", old = [==[  if not opts.iconOnly and Marker.ShowWord() then]==], new = [==[  if not opts.iconOnly then]==] },
  { id = "MR76", file = "PlayerCodex/UI/MarkerSlot.lua", desc = "Set: the word in white, not its lifted hue", old = [==[    text:SetTextColor(Icons.TextColor(status))]==], new = [==[    text:SetTextColor(1, 1, 1)]==] },
  { id = "MR77", file = "PlayerCodex/UI/MarkerSlot.lua", desc = "Set: no gap between icon and word", old = [==[      text:SetPoint("LEFT", tex, "RIGHT", GAP, 0)]==], new = [==[      text:SetPoint("LEFT", tex, "RIGHT", 0, 0)]==] },
  { id = "MR78", file = "PlayerCodex/UI/MarkerSlot.lua", desc = "Set: the gap is not counted in the width", old = [==[      width = width + GAP]==], new = [==[      width = width + 0]==] },
  { id = "MR79", file = "PlayerCodex/UI/MarkerSlot.lua", desc = "Set: the word alone over the hidden icon's right edge, not the slot's start", old = [==[      text:SetPoint("LEFT", tex, "LEFT", 0, 0)]==], new = [==[      text:SetPoint("LEFT", tex, "RIGHT", GAP, 0)]==] },
  { id = "MR80", file = "PlayerCodex/UI/MarkerSlot.lua", desc = "Set: the word's width is not counted", old = [==[    width = width + text:GetStringWidth()]==], new = [==[    width = width]==] },
  { id = "MR82", file = "PlayerCodex/UI/MarkerSlot.lua", desc = "Set: the icon's texture is not set", old = [==[  tex:SetTexture(Icons.Path(status))]==], new = [==[  tex:SetTexture(nil)]==] },
  { id = "MR83", file = "PlayerCodex/UI/MarkerSlot.lua", desc = "Set: a non-status leaves the slot as it was", old = [==[  if word == nil then
    MarkerSlot.Hide(slot)
    return 0]==], new = [==[  if word == nil then
    return 0]==] },
  { id = "MR84", file = "PlayerCodex/UI/MarkerSlot.lua", desc = "Hide: the word stays shown", old = [==[  slot.tex:Hide()
  slot.text:Hide()]==], new = [==[  slot.tex:Hide()]==] },
  { id = "MR85", file = "PlayerCodex/Integrations/ChatDecor.lua", desc = "SenderIcon: the icon string whatever the choices (MARK-016)", old = [==[  return Marker.Chat(statusOf((Names.FromChatSender(sender))))]==], new = [==[  return ns.Icons.ChatString(statusOf((Names.FromChatSender(sender))))]==] },
  { id = "MR86", file = "PlayerCodex/Integrations/ChatDecor.lua", desc = "Decorate: only the icon counts as decorated (a word doubles)", old = [==[  if marker == nil or Marker.IsDecorated(text) then return text end]==], new = [==[  if marker == nil or text:find(ns.Icons.MARKER, 1, true) then return text end]==] },
  { id = "MR87", file = "PlayerCodex/Integrations/ChatHover.lua", desc = "line 1: the icon whatever the choices (MARK-019)", old = [==[  tip:AddLine(Marker.NamePrefix(status) .. Format.Escape(note.name), cr, cg, cb, true)]==], new = [==[  tip:AddLine(Icons.Texture(status, Icons.SIZES.tooltip) .. " " .. Format.Escape(note.name), cr, cg, cb, true)]==] },
  { id = "MR88", file = "PlayerCodex/Integrations/ChatHover.lua", desc = "line 2: the word unescaped (MARK-012)", old = [==[  local word = Format.Escape((Format.Truncate(Marker.Word(status), 1, NoteTooltip.WordRoom(date, 0))))]==], new = [==[  local word = (Format.Truncate(Marker.Word(status), 1, NoteTooltip.WordRoom(date, 0)))]==] },
  { id = "MR89", file = "PlayerCodex/Integrations/ChatHover.lua", desc = "line 2: the word not cut beside the date (the tooltip widens past 268)", old = [==[  local word = Format.Escape((Format.Truncate(Marker.Word(status), 1, NoteTooltip.WordRoom(date, 0))))]==], new = [==[  local word = Format.Escape(Marker.Word(status))]==] },
  { id = "MR90", file = "PlayerCodex/UI/NoteTooltip.lua", desc = "WordRoom: the right text is not counted", old = [==[NoteTooltip.LINE_COLUMNS - GAP_COLUMNS - lead - Format.Columns(right))]==], new = [==[NoteTooltip.LINE_COLUMNS - GAP_COLUMNS - lead)]==] },
  { id = "MR91", file = "PlayerCodex/UI/NoteTooltip.lua", desc = "WordRoom: no minimum (an empty marker \"…\")", old = [==[  return math.max(WORD_MIN, NoteTooltip.LINE_COLUMNS]==], new = [==[  return math.max(1, NoteTooltip.LINE_COLUMNS]==] },
  { id = "MR92", file = "PlayerCodex/UI/NoteTooltip.lua", desc = "WordRoom: the client's gap is not counted", old = [==[local GAP_COLUMNS = 4]==], new = [==[local GAP_COLUMNS = 0]==] },
  { id = "MR93", file = "PlayerCodex/UI/NoteTooltip.lua", desc = "AddNoteBlock: the marker uncut, whatever its width", old = [==[  local left = Marker.TooltipLabel(status, NoteTooltip.WordRoom(source, Marker.ShowIcon() and ICON_COLUMNS or 0))]==], new = [==[  local left = Marker.TooltipLabel(status)]==] },
  { id = "MR94", file = "PlayerCodex/UI/NoteTooltip.lua", desc = "AddNoteBlock: the icon's columns are not counted", old = [==[local ICON_COLUMNS = 3]==], new = [==[local ICON_COLUMNS = 0]==] },
  { id = "MR95", file = "PlayerCodex/Integrations/Menu.lua", desc = "Resolve: the icon initializer while the icon is off (MARK-021)", old = [==[    icon = note and Marker.ShowIcon() and Icons.Path(status) or nil,]==], new = [==[    icon = note and Icons.Path(status) or nil,]==] },
  { id = "MR96", file = "PlayerCodex/Integrations/Menu.lua", desc = "Resolve: no word while it shows (MARK-021)", old = [==[    word = note and Marker.ShowWord() and colored(]==], new = [==[    word = note and false and colored(]==] },
  { id = "MR97", file = "PlayerCodex/Integrations/Menu.lua", desc = "Resolve: the word unescaped (MARK-012)", old = [==[colored(status, Format.Escape(Marker.Word(status)))]==], new = [==[colored(status, Marker.Word(status))]==] },
  { id = "MR98", file = "PlayerCodex/Integrations/Menu.lua", desc = "colored: the word in the fill hue", old = [==[  local r, g, b = Icons.TextColor(status)
  local floor]==], new = [==[  local r, g, b = Icons.FillColor(status)
  local floor]==] },
  { id = "MR100", file = "PlayerCodex/Integrations/Menu.lua", desc = "the word is not added to the label", old = [==[  if entry.word then label = label .. " " .. entry.word end
]==], new = [==[]==] },
  { id = "MR101", file = "PlayerCodex/Integrations/Menu.lua", desc = "the word runs into the label", old = [==[  if entry.word then label = label .. " " .. entry.word end]==], new = [==[  if entry.word then label = label .. entry.word end]==] },
  { id = "MR102", file = "PlayerCodex/UI/ListWindow.lua", desc = "row: the icon while it is off", old = [==[  row.Icon:SetShown(icon)]==], new = [==[  row.Icon:SetShown(true)]==] },
  { id = "MR103", file = "PlayerCodex/UI/ListWindow.lua", desc = "row: the icon column never closes up (MARK-020)", old = [==[  local x = icon and TEXT_X or ICON_X]==], new = [==[  local x = TEXT_X]==] },
  { id = "MR104", file = "PlayerCodex/UI/ListWindow.lua", desc = "row: the word is never shown", old = [==[  row.Word:SetShown(word)]==], new = [==[  row.Word:SetShown(false)]==] },
  { id = "MR105", file = "PlayerCodex/UI/ListWindow.lua", desc = "row: the word unescaped (MARK-012)", old = [==[    row.Word:SetText(Format.Escape(Marker.Word(status)))]==], new = [==[    row.Word:SetText(Marker.Word(status))]==] },
  { id = "MR106", file = "PlayerCodex/UI/ListWindow.lua", desc = "row: the word in white, not its lifted hue", old = [==[    row.Word:SetTextColor(Icons.TextColor(status))]==], new = [==[    row.Word:SetTextColor(1, 1, 1)]==] },
  { id = "MR107", file = "PlayerCodex/UI/ListWindow.lua", desc = "row: the name does not move past the word (they overlap)", old = [==[    nameX = x + row.Word:GetStringWidth() + WORD_GAP]==], new = [==[    nameX = x]==] },
  { id = "MR108", file = "PlayerCodex/UI/ListWindow.lua", desc = "row: the word in the name's font", old = [==[  row.Word = row:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")]==], new = [==[  row.Word = row:CreateFontString(nil, "ARTWORK", "GameFontHighlight")]==] },
  { id = "MR109", file = "PlayerCodex/UI/ListWindow.lua", desc = "row: the preview stays at 34 with the word only", old = [==[  row.Preview:SetPoint("TOPLEFT", x, -PREVIEW_TOP)]==], new = [==[  row.Preview:SetPoint("TOPLEFT", TEXT_X, -PREVIEW_TOP)]==] },
  { id = "MR110", file = "PlayerCodex/UI/ListWindow.lua", desc = "row: the word over the name, not before it", old = [==[  row.Word:SetPoint("RIGHT", row.Name, "LEFT", -WORD_GAP, 0)]==], new = [==[  row.Word:SetPoint("LEFT", row.Name, "LEFT", 0, 0)]==] },
  { id = "MR111", file = "PlayerCodex/UI/ListWindow.lua", desc = "toggles: the tooltip names the status label, not the word (MARK-022)", old = [==[local function toggleTip(b) tip(b, Format.Escape(Marker.Word(b.status))) end]==], new = [==[local function toggleTip(b) tip(b, L[({ positive = "Positive", neutral = "Neutral", negative = "Negative" })[b.status]]) end]==] },
  { id = "MR112", file = "PlayerCodex/UI/ListWindow.lua", desc = "store: a marker setting schedules no pass (LIST-015)", old = [==[  elseif MARKER_KEYS[key] then]==], new = [==[  elseif false then]==] },
  { id = "MR113", file = "PlayerCodex/UI/ListWindow.lua", desc = "store: a marker setting rebuilds the snapshot", old = [==[  elseif MARKER_KEYS[key] then
    for]==], new = [==[  elseif MARKER_KEYS[key] then
    stale = true
    for]==] },
  { id = "MR114", file = "PlayerCodex/UI/ListWindow.lua", desc = "store: an open toggle tooltip keeps the old word", old = [==[      if GameTooltip:IsShown() and GameTooltip:IsOwned(b) then toggleTip(b) end]==], new = [==[      if false then toggleTip(b) end]==] },
  { id = "MR115", file = "PlayerCodex/UI/ListWindow.lua", desc = "store: every toggle takes the tooltip (owned or not)", old = [==[      if GameTooltip:IsShown() and GameTooltip:IsOwned(b) then toggleTip(b) end]==], new = [==[      toggleTip(b)]==] },
  { id = "MR116", file = "PlayerCodex/UI/ListWindow.lua", desc = "MARKER_KEYS: the custom words are not one", old = [==[markerWordSource = true, markerWords = true }
local GOLD_R]==], new = [==[markerWordSource = true }
local GOLD_R]==] },
  { id = "MR117", file = "PlayerCodex/UI/ListWindow.lua", desc = "strip: the 0.1 copy", old = [==[Locale.format("Chat ratings paused: %s. Back when it ends.", name)]==], new = [==[Locale.format("Chat icons paused: %s. Back when it ends.", name)]==] },
  { id = "MR118", file = "PlayerCodex/UI/NoteWindow.lua", desc = "labels: the status labels whatever the choices (MARK-022)", old = [==[local function label(status) return Format.Escape(Marker.Word(status)) end]==], new = [==[local function label(status) return L[({ positive = "Positive", neutral = "Neutral", negative = "Negative" })[status]] end]==] },
  { id = "MR119", file = "PlayerCodex/UI/NoteWindow.lua", desc = "labels: the word unescaped (MARK-012)", old = [==[local function label(status) return Format.Escape(Marker.Word(status)) end]==], new = [==[local function label(status) return Marker.Word(status) end]==] },
  { id = "MR120", file = "PlayerCodex/UI/NoteWindow.lua", desc = "relabel: an open tooltip keeps the old word", old = [==[    if GameTooltip:IsShown() and GameTooltip:IsOwned(b) then statusTip(b) end]==], new = [==[    if false then statusTip(b) end]==] },
  { id = "MR121", file = "PlayerCodex/UI/NoteWindow.lua", desc = "show: no relabel (a change while hidden shows old labels)", old = [==[  frame.DeleteButton:SetShown(state.exists)
  relabel()]==], new = [==[  frame.DeleteButton:SetShown(state.exists)]==] },
  { id = "MR122", file = "PlayerCodex/UI/NoteWindow.lua", desc = "OnChange: a marker setting does not relabel the open window (NOTE-017)", old = [==[    if kind == "setting" and MARKER_KEYS[name] and frame:IsShown() then relabel() end]==], new = [==[    if false then relabel() end]==] },
  { id = "MR123", file = "PlayerCodex/UI/NoteWindow.lua", desc = "OnChange: any setting relabels", old = [==[    if kind == "setting" and MARKER_KEYS[name] and frame:IsShown() then relabel() end]==], new = [==[    if kind == "setting" and frame:IsShown() then relabel() end]==] },
  { id = "MR124", file = "PlayerCodex/UI/NoteWindow.lua", desc = "OnChange: a hidden window relabels too", old = [==[    if kind == "setting" and MARKER_KEYS[name] and frame:IsShown() then relabel() end]==], new = [==[    if kind == "setting" and MARKER_KEYS[name] then relabel() end]==] },
  { id = "MR125", file = "PlayerCodex/UI/NoteWindow.lua", desc = "labels: two lines in zhCN fonts too (the label leaves its button)", old = [==[  b.Label:SetMaxLines(math.max(1, math.floor(LABEL_ROOM / b.Label:GetLineHeight())))]==], new = [==[  b.Label:SetMaxLines(2)]==] },
  { id = "MR126", file = "PlayerCodex/PlayerCodex_Mainline.toc", desc = "Marker is not in the TOC", old = [==[Core\Marker.lua
]==], new = [==[]==] },
  { id = "MR127", file = "PlayerCodex/PlayerCodex_Mainline.toc", desc = "MarkerSlot is not in the TOC", old = [==[UI\MarkerSlot.lua
]==], new = [==[]==] },
  { id = "MR128", file = "PlayerCodex/Locales/deDE.lua", desc = "deDE: the rating word Bad left in English", old = [==[  ["Bad@@rating word"] = "Schlecht",]==], new = [==[  ["Bad@@rating word"] = "Bad",]==] },
  { id = "MR129", file = "PlayerCodex/Locales/zhCN.lua", desc = "zhCN: no Good rating word", old = [==[  ["Good@@rating word"] = "优秀",
]==], new = [==[]==] },
  { id = "MR131", file = "PlayerCodex/UI/NoteWindow.lua", desc = "MARKER_KEYS: the custom words are not one (a new word leaves the old label)", old = [==[markerWordSource = true, markerWords = true }

-- DESIGN.md: selected-plate]==], new = [==[markerWordSource = true }

-- DESIGN.md: selected-plate]==] },
  { id = "MR132", file = "PlayerCodex/UI/ListWindow.lua", desc = "store: a hidden tooltip's last owner shows it again", old = [==[      if GameTooltip:IsShown() and GameTooltip:IsOwned(b) then toggleTip(b) end]==], new = [==[      if GameTooltip:IsOwned(b) then toggleTip(b) end]==] },
  { id = "MR133", file = "PlayerCodex/UI/NoteWindow.lua", desc = "relabel: a hidden tooltip's last owner shows it again", old = [==[    if GameTooltip:IsShown() and GameTooltip:IsOwned(b) then statusTip(b) end]==], new = [==[    if GameTooltip:IsOwned(b) then statusTip(b) end]==] },
  { id = "MR130", file = "PlayerCodex/Locales/frFR.lua", desc = "frFR: the strip keeps the old key", old = [==[  ["Chat ratings paused: %s. Back when it ends."] =]==], new = [==[  ["Chat icons paused: %s. Back when it ends."] =]==] },
  { id = "MR134", file = "PlayerCodex/Core/Marker.lua", desc = "ShowIcon: any stored value but false shows the icon (a forced non-boolean beside the word)", old = [==[  return Store.Setting("markerShowIcon") == true or not Marker.ShowWord()]==], new = [==[  return Store.Setting("markerShowIcon") ~= false or not Marker.ShowWord()]==] },
  { id = "MR135", file = "PlayerCodex/UI/ListWindow.lua", desc = "store: every setting but chatIcons redraws the rows", old = [==[  elseif MARKER_KEYS[key] then]==], new = [==[  elseif key ~= "chatIcons" then]==] },
  -- TASK-025 validation iteration 1: the security and test-quality findings (MR136-MR146).
  { id = "MR136", file = "PlayerCodex/UI/ListWindow.lua", desc = "MARKER_KEYS: the word source is not one (switching source alone leaves stale rows)", old = [==[markerShowWord = true, markerWordSource = true, markerWords = true }]==], new = [==[markerShowWord = true, markerWords = true }]==] },
  { id = "MR137", file = "PlayerCodex/UI/ListWindow.lua", desc = "MARKER_KEYS: the icon choice is not one (toggling the icon alone leaves stale rows)", old = [==[MARKER_KEYS = { markerShowIcon = true, markerShowWord = true,]==], new = [==[MARKER_KEYS = { markerShowWord = true,]==] },
  { id = "MR138", file = "PlayerCodex/UI/NoteWindow.lua", desc = "MARKER_KEYS: the word source is not one (switching source alone leaves old labels)", old = [==[local MARKER_KEYS = { markerShowIcon = true, markerShowWord = true, markerWordSource = true, markerWords = true }]==], new = [==[local MARKER_KEYS = { markerShowIcon = true, markerShowWord = true, markerWords = true }]==] },
  { id = "MR139", file = "PlayerCodex/Integrations/ChatHover.lua", desc = "hover word: escaped before it is cut (a cut can land inside a doubled pipe)", old = [==[Format.Escape((Format.Truncate(Marker.Word(status), 1, NoteTooltip.WordRoom(date, 0))))]==], new = [==[(Format.Truncate(Format.Escape(Marker.Word(status)), 1, NoteTooltip.WordRoom(date, 0)))]==] },
  { id = "MR140", file = "PlayerCodex/UI/MarkerSlot.lua", desc = "letters: a 4-byte letter is not one (it vanishes from the cut)", old = [==[[%z\1-\127\192-\255][\128-\191]*]==], new = [==[[%z\1-\127\192-\239][\128-\191]*]==] },
  { id = "MR141", file = "PlayerCodex/Core/Format.lua", desc = "CleanWord: a 4-byte letter is dropped", old = [==[  if lead >= 240 and lead <= 244 then return 3 end]==], new = [==[  if lead >= 240 and lead <= 244 then return nil end]==] },
  { id = "MR142", file = "PlayerCodex/Core/Format.lua", desc = "CleanWord: the bytes after a lead are not checked to be continuation bytes", old = [==[    if not b or b < 128 or b > 191 then return nil end]==], new = [==[    if not b then return nil end]==] },
  { id = "MR143", file = "PlayerCodex/Core/Format.lua", desc = "CleanWord: a stray continuation byte starts a letter (a megabyte of them passes)", old = [==[  if lead >= 194 and lead <= 223 then return 1 end]==], new = [==[  if lead >= 128 and lead <= 223 then return 1 end]==] },
  { id = "MR144", file = "PlayerCodex/Core/Format.lua", desc = "CleanWord: no cap on the letters kept", old = [==[  while i <= #s and #out < Format.MAX_WORD do]==], new = [==[  while i <= #s do]==] },
  { id = "MR145", file = "PlayerCodex/Core/Format.lua", desc = "CleanWord: 192 and 193 (overlong) lead a 2-byte letter", old = [==[  if lead >= 194 and lead <= 223 then return 1 end]==], new = [==[  if lead >= 192 and lead <= 223 then return 1 end]==] },
  { id = "MR146", file = "PlayerCodex/Core/Format.lua", desc = "CleanWord: 245-247 lead a 4-byte letter", old = [==[  if lead >= 240 and lead <= 244 then return 3 end]==], new = [==[  if lead >= 240 and lead <= 247 then return 3 end]==] },
  -- TASK-025 validation iteration 2: CleanWord's byte-class edges (MR147-MR156).
  { id = "MR147", file = "PlayerCodex/Core/Format.lua", desc = "CleanWord: 194 does not lead a 2-byte letter (NBSP, the inverted marks)", old = [==[  if lead >= 194 and lead <= 223 then return 1 end]==], new = [==[  if lead >= 195 and lead <= 223 then return 1 end]==] },
  { id = "MR148", file = "PlayerCodex/Core/Format.lua", desc = "CleanWord: 223 does not lead a 2-byte letter", old = [==[  if lead >= 194 and lead <= 223 then return 1 end]==], new = [==[  if lead >= 194 and lead <= 222 then return 1 end]==] },
  { id = "MR149", file = "PlayerCodex/Core/Format.lua", desc = "CleanWord: 224 does not lead a 3-byte letter (Thai, Devanagari, Bengali)", old = [==[  if lead >= 224 and lead <= 239 then return 2 end]==], new = [==[  if lead >= 225 and lead <= 239 then return 2 end]==] },
  { id = "MR150", file = "PlayerCodex/Core/Format.lua", desc = "CleanWord: 239 does not lead a 3-byte letter (fullwidth forms)", old = [==[  if lead >= 224 and lead <= 239 then return 2 end]==], new = [==[  if lead >= 224 and lead <= 238 then return 2 end]==] },
  { id = "MR151", file = "PlayerCodex/Core/Format.lua", desc = "CleanWord: 244 does not lead a 4-byte letter", old = [==[  if lead >= 240 and lead <= 244 then return 3 end]==], new = [==[  if lead >= 240 and lead <= 243 then return 3 end]==] },
  { id = "MR152", file = "PlayerCodex/Core/Format.lua", desc = "CleanWord: the tilde (126) is dropped", old = [==[  if lead >= 32 and lead < 127 then return 0 end]==], new = [==[  if lead >= 32 and lead < 126 then return 0 end]==] },
  { id = "MR153", file = "PlayerCodex/Core/Format.lua", desc = "CleanWord: 192 is accepted as a continuation byte", old = [==[    if not b or b < 128 or b > 191 then return nil end]==], new = [==[    if not b or b < 128 or b > 192 then return nil end]==] },
  { id = "MR154", file = "PlayerCodex/Core/Format.lua", desc = "CleanWord: DEL (127) is accepted as a continuation byte", old = [==[    if not b or b < 128 or b > 191 then return nil end]==], new = [==[    if not b or b < 127 or b > 191 then return nil end]==] },
  { id = "MR155", file = "PlayerCodex/Core/Format.lua", desc = "CleanWord: 224 leads a 2-byte letter", old = [==[  if lead >= 194 and lead <= 223 then return 1 end]==], new = [==[  if lead >= 194 and lead <= 224 then return 1 end]==] },
  { id = "MR156", file = "PlayerCodex/Core/Format.lua", desc = "CleanWord: 240 leads a 3-byte letter", old = [==[  if lead >= 224 and lead <= 239 then return 2 end]==], new = [==[  if lead >= 224 and lead <= 240 then return 2 end]==] },
  -- TASK-027: Group Finder core and Forever browse list (GR).
  { id = "GR01", file = "PlayerCodex/Integrations/GroupFinder/GroupFinder.lua", desc = "Paused: the lock is ignored (LFG-003)", old = [==[  return Guard.IsChatLocked() or Store.Setting("lfgNotes") ~= true]==], new = [==[  return Store.Setting("lfgNotes") ~= true]==] },
  { id = "GR02", file = "PlayerCodex/Integrations/GroupFinder/GroupFinder.lua", desc = "Paused: the setting is read before the lock (SAFE-009)", old = [==[  return Guard.IsChatLocked() or Store.Setting("lfgNotes") ~= true]==], new = [==[  return Store.Setting("lfgNotes") ~= true or Guard.IsChatLocked()]==] },
  { id = "GR03", file = "PlayerCodex/Integrations/GroupFinder/GroupFinder.lua", desc = "Paused: a missing setting counts as on", old = [==[  return Guard.IsChatLocked() or Store.Setting("lfgNotes") ~= true]==], new = [==[  return Guard.IsChatLocked() or Store.Setting("lfgNotes") == false]==] },
  { id = "GR04", file = "PlayerCodex/Integrations/GroupFinder/GroupFinder.lua", desc = "Paused: lfgNotes is ignored (LFG-001)", old = [==[  return Guard.IsChatLocked() or Store.Setting("lfgNotes") ~= true]==], new = [==[  return Guard.IsChatLocked()]==] },
  { id = "GR05", file = "PlayerCodex/Integrations/GroupFinder/GroupFinder.lua", desc = "vetted: the type is asked before Guard.CanRead", old = [==[  if not Guard.CanRead(v) or type(v) ~= kind then return nil end]==], new = [==[  if type(v) ~= kind or not Guard.CanRead(v) then return nil end]==] },
  { id = "GR06", file = "PlayerCodex/Integrations/GroupFinder/GroupFinder.lua", desc = "vetted: a secret of the right kind passes (LFG-005)", old = [==[  if not Guard.CanRead(v) or type(v) ~= kind then return nil end]==], new = [==[  if type(v) ~= kind then return nil end]==] },
  { id = "GR07", file = "PlayerCodex/Integrations/GroupFinder/GroupFinder.lua", desc = "Noted: the result id is not vetted", old = [==[  local id = vetted(resultID, "number")]==], new = [==[  local id = resultID]==] },
  { id = "GR08", file = "PlayerCodex/Integrations/GroupFinder/GroupFinder.lua", desc = "Noted: numMembers is not vetted", old = [==[  local members = vetted(info.numMembers, "number")]==], new = [==[  local members = info.numMembers]==] },
  { id = "GR09", file = "PlayerCodex/Integrations/GroupFinder/GroupFinder.lua", desc = "Noted: the leader is never read", old = "  add(list, seen, vetted(info.leaderName, \"string\"), true)\n", new = [==[]==] },
  { id = "GR10", file = "PlayerCodex/Integrations/GroupFinder/GroupFinder.lua", desc = "Noted: 41 members scanned (LFG-019)", old = [==[local MAX_MEMBERS = 40]==], new = [==[local MAX_MEMBERS = 41]==] },
  { id = "GR11", file = "PlayerCodex/Integrations/GroupFinder/GroupFinder.lua", desc = "Noted: the member flagged isLeader is listed as a member", old = [==[    if player and vetted(player.isLeader, "boolean") ~= true then]==], new = [==[    if player then]==] },
  { id = "GR12", file = "PlayerCodex/Integrations/GroupFinder/GroupFinder.lua", desc = "Noted: isLeader is not vetted", old = [==[    if player and vetted(player.isLeader, "boolean") ~= true then]==], new = [==[    if player and player.isLeader ~= true then]==] },
  { id = "GR13", file = "PlayerCodex/Integrations/GroupFinder/GroupFinder.lua", desc = "add: a first name alone keys a note (LFG-006)", old = [==[  if key == nil or not full or seen[key] then return end]==], new = [==[  if key == nil or seen[key] then return end]==] },
  { id = "GR14", file = "PlayerCodex/Integrations/GroupFinder/GroupFinder.lua", desc = "add: a key listed twice (the leader once)", old = "  seen[key] = true\n", new = [==[]==] },
  { id = "GR15", file = "PlayerCodex/Integrations/GroupFinder/GroupFinder.lua", desc = "add: no entry is the leader", old = [==[  list[#list + 1] = { key = key, note = note, name = name, isLeader = isLeader }]==], new = [==[  list[#list + 1] = { key = key, note = note, name = name, isLeader = false }]==] },
  { id = "GR16", file = "PlayerCodex/Integrations/GroupFinder/GroupFinder.lua", desc = "add: an unnoted name is listed", old = "  if note == nil then return end\n", new = [==[]==] },
  { id = "GR17", file = "PlayerCodex/Integrations/GroupFinder/GroupFinder.lua", desc = "sort: the leader last", old = [==[  if a.isLeader ~= b.isLeader then return a.isLeader end]==], new = [==[  if a.isLeader ~= b.isLeader then return b.isLeader end]==] },
  { id = "GR18", file = "PlayerCodex/Integrations/GroupFinder/GroupFinder.lua", desc = "sort: the least severe first", old = [==[  if sa ~= sb then return sa < sb end]==], new = [==[  if sa ~= sb then return sa > sb end]==] },
  { id = "GR19", file = "PlayerCodex/Integrations/GroupFinder/GroupFinder.lua", desc = "sort: names in reverse", old = [==[  return a.name < b.name]==], new = [==[  return a.name > b.name]==] },
  { id = "GR20", file = "PlayerCodex/Integrations/GroupFinder/GroupFinder.lua", desc = "Noted: not sorted", old = "  table.sort(list, before)\n", new = [==[]==] },
  { id = "GR21", file = "PlayerCodex/Integrations/GroupFinder/GroupFinder.lua", desc = "Noted: the total stops at MAX_PLAYERS (no and N more)", old = [==[  return list, #list]==], new = [==[  return list, math.min(#list, GroupFinder.MAX_PLAYERS)]==] },
  { id = "GR22", file = "PlayerCodex/Integrations/GroupFinder/GroupFinder.lua", desc = "Worst: the leader is never skipped", old = [==[    if not (skipLeader and e.isLeader) then]==], new = [==[    if true then]==] },
  { id = "GR23", file = "PlayerCodex/Integrations/GroupFinder/GroupFinder.lua", desc = "Worst: the least severe (LFG-009)", old = [==[      if worst == nil or GroupFinder.SEVERITY[status] < GroupFinder.SEVERITY[worst] then worst = status end]==], new = [==[      if worst == nil or GroupFinder.SEVERITY[status] > GroupFinder.SEVERITY[worst] then worst = status end]==] },
  { id = "GR24", file = "PlayerCodex/Integrations/GroupFinder/GroupFinder.lua", desc = "FillTooltip: no logo line", old = "  tip:AddLine((\"|T%s:%d|t %s\"):format(Icons.LOGO, LOGO_SIZE, L[\"Player Codex\"]), ink.r, ink.g, ink.b)\n", new = [==[]==] },
  { id = "GR25", file = "PlayerCodex/Integrations/GroupFinder/GroupFinder.lua", desc = "FillTooltip: every noted player listed", old = [==[  for i = 1, math.min(#list, GroupFinder.MAX_PLAYERS) do]==], new = [==[  for i = 1, #list do]==] },
  { id = "GR26", file = "PlayerCodex/Integrations/GroupFinder/GroupFinder.lua", desc = "FillTooltip: the leader tag on every name", old = [==[    if e.isLeader then name = name .. DOT .. L["leader"] end]==], new = [==[    name = name .. DOT .. L["leader"]]==] },
  { id = "GR27", file = "PlayerCodex/Integrations/GroupFinder/GroupFinder.lua", desc = "FillTooltip: the name unescaped", old = [==[    local name = Marker.NamePrefix(status) .. Format.Escape(e.name)]==], new = [==[    local name = Marker.NamePrefix(status) .. e.name]==] },
  { id = "GR28", file = "PlayerCodex/Integrations/GroupFinder/GroupFinder.lua", desc = "FillTooltip: the word unescaped (MARK-012)", old = [==[    local line = Format.Escape(Marker.Word(status))]==], new = [==[    local line = Marker.Word(status)]==] },
  { id = "GR29", file = "PlayerCodex/Integrations/GroupFinder/GroupFinder.lua", desc = "FillTooltip: the comment cut to 3 lines", old = [==[local COMMENT_LINES, COMMENT_COLUMNS = 2, 40]==], new = [==[local COMMENT_LINES, COMMENT_COLUMNS = 3, 40]==] },
  { id = "GR30", file = "PlayerCodex/Integrations/GroupFinder/GroupFinder.lua", desc = "FillTooltip: the separator in white", old = [==[    if comment then line = line .. colored(DOT, muted) .. colored(comment, WHITE) end]==], new = [==[    if comment then line = line .. colored(DOT, WHITE) .. colored(comment, WHITE) end]==] },
  { id = "GR31", file = "PlayerCodex/Integrations/GroupFinder/GroupFinder.lua", desc = "FillTooltip: the word in the fill hue", old = [==[    local r, g, b = Icons.TextColor(status)]==], new = [==[    local r, g, b = Icons.FillColor(status)]==] },
  { id = "GR32", file = "PlayerCodex/Integrations/GroupFinder/GroupFinder.lua", desc = "FillTooltip: names in white, not class colour", old = [==[    local cr, cg, cb = Format.ClassColor(e.note.class)]==], new = [==[    local cr, cg, cb = 1, 1, 1]==] },
  { id = "GR33", file = "PlayerCodex/Integrations/GroupFinder/GroupFinder.lua", desc = "FillTooltip: and N more counts every noted player", old = [==[    tip:AddLine(Locale.plural(total - GroupFinder.MAX_PLAYERS, "and %d more"), muted.r, muted.g, muted.b, true)]==], new = [==[    tip:AddLine(Locale.plural(total, "and %d more"), muted.r, muted.g, muted.b, true)]==] },
  { id = "GR34", file = "PlayerCodex/Integrations/GroupFinder/GroupFinder.lua", desc = "FillTooltip: and 0 more after exactly 5", old = [==[  if total > GroupFinder.MAX_PLAYERS then]==], new = [==[  if total >= GroupFinder.MAX_PLAYERS then]==] },
  { id = "GR35", file = "PlayerCodex/Integrations/GroupFinder/GroupFinder.lua", desc = "FillTooltip: the name line does not wrap", old = [==[    tip:AddLine(name, cr, cg, cb, true)]==], new = [==[    tip:AddLine(name, cr, cg, cb)]==] },
  { id = "GR36", file = "PlayerCodex/Integrations/GroupFinder/GroupFinder.lua", desc = "FitName: a short name gets a fixed width too", old = [==[  if width < text then nameRegion:SetWidth(width) end]==], new = [==[  nameRegion:SetWidth(width)]==] },
  { id = "GR37", file = "PlayerCodex/Integrations/GroupFinder/GroupFinder.lua", desc = "FitName: no floor (a negative width)", old = [==[  local width = math.max(1, math.min(text, room - slotWidth))]==], new = [==[  local width = math.min(text, room - slotWidth)]==] },
  { id = "GR38", file = "PlayerCodex/Integrations/GroupFinder/GroupFinder.lua", desc = "FitName: the slot is not taken from the room (LFG-012)", old = [==[  local width = math.max(1, math.min(text, room - slotWidth))]==], new = [==[  local width = math.max(1, math.min(text, room))]==] },
  { id = "GR39", file = "PlayerCodex/Integrations/GroupFinder/GroupFinder.lua", desc = "FitName: the text width is not vetted", old = [==[  local text = vetted(nameRegion:GetUnboundedStringWidth(), "number")]==], new = [==[  local text = nameRegion:GetUnboundedStringWidth()]==] },
  { id = "GR40", file = "PlayerCodex/Integrations/GroupFinder/GroupFinder.lua", desc = "FillTooltip: a blank comment still adds the separator", old = [==[    if comment then line = line .. colored(DOT, muted) .. colored(comment, WHITE) end]==], new = [==[    line = line .. colored(DOT, muted) .. colored(comment or "", WHITE)]==] },
  { id = "GR41", file = "PlayerCodex/Integrations/GroupFinder/Forever.lua", desc = "number: the type is asked before Guard.CanRead", old = [==[  if not Guard.CanRead(v) or type(v) ~= "number" then return nil end]==], new = [==[  if type(v) ~= "number" or not Guard.CanRead(v) then return nil end]==] },
  { id = "GR42", file = "PlayerCodex/Integrations/GroupFinder/Forever.lua", desc = "frame: a secret row is indexed", old = [==[  if not Guard.CanRead(v) or type(v) ~= "table" then return nil end]==], new = [==[  if type(v) ~= "table" then return nil end]==] },
  { id = "GR43", file = "PlayerCodex/Integrations/GroupFinder/Forever.lua", desc = "shown: IsShown is truth-tested unvetted", old = [==[  return Guard.CanRead(v) and v == true]==], new = [==[  return v == true]==] },
  { id = "GR44", file = "PlayerCodex/Integrations/GroupFinder/Forever.lua", desc = "hideAll: the tooltip stays (LFG-004)", old = "  for _, s in pairs(slots) do hideSlot(s) end\n  hideTip()", new = [==[  for _, s in pairs(slots) do hideSlot(s) end]==] },
  { id = "GR45", file = "PlayerCodex/Integrations/GroupFinder/Forever.lua", desc = "hideAll: the slots stay (LFG-003)", old = "  for _, s in pairs(slots) do hideSlot(s) end\n", new = [==[]==] },
  { id = "GR46", file = "PlayerCodex/Integrations/GroupFinder/Forever.lua", desc = "hideSlot: the + stays", old = "  MarkerSlot.Hide(s.lead)\n  s.plus:Hide()", new = [==[  MarkerSlot.Hide(s.lead)]==] },
  { id = "GR47", file = "PlayerCodex/Integrations/GroupFinder/Forever.lua", desc = "drawRow: the row is not vetted", old = "  if frame(row) == nil then return end\n", new = [==[]==] },
  { id = "GR48", file = "PlayerCodex/Integrations/GroupFinder/Forever.lua", desc = "drawRow: a pooled row keeps its slot (LFG-008)", old = "  if not g then\n    if s then hideSlot(s) end\n    return", new = "  if not g then\n    return" },
  { id = "GR49", file = "PlayerCodex/Integrations/GroupFinder/Forever.lua", desc = "drawRow: a member shown as the leader", old = [==[  local lead = first and first.isLeader and first.note.status or nil]==], new = [==[  local lead = first and first.note.status or nil]==] },
  { id = "GR50", file = "PlayerCodex/Integrations/GroupFinder/Forever.lua", desc = "drawRow: the member part counts the leader", old = [==[  local member = GroupFinder.Worst(list, true)]==], new = [==[  local member = GroupFinder.Worst(list, false)]==] },
  { id = "GR51", file = "PlayerCodex/Integrations/GroupFinder/Forever.lua", desc = "drawRow: an unreadable name width still moves the name", old = [==[  if GroupFinder.FitName(g.name, width, g.room) == nil then return hideSlot(s) end]==], new = [==[  GroupFinder.FitName(g.name, width, g.room)]==] },
  { id = "GR52", file = "PlayerCodex/Integrations/GroupFinder/Forever.lua", desc = "drawRow: the name is not moved (LFG-018)", old = "  g.name:SetPoint(\"TOPLEFT\", g.icon, g.point, g.x + width, g.y)\n", new = [==[]==] },
  { id = "GR53", file = "PlayerCodex/Integrations/GroupFinder/Forever.lua", desc = "drawRow: the shift is added to the current offset (twice moves twice)", old = [==[  g.name:SetPoint("TOPLEFT", g.icon, g.point, g.x + width, g.y)]==], new = [==[  g.name:SetPoint("TOPLEFT", g.icon, g.point, select(4, g.name:GetPoint(1)) + width, g.y)]==] },
  { id = "GR54", file = "PlayerCodex/Integrations/GroupFinder/Forever.lua", desc = "drawRow: no gap between slot and name", old = [==[  local width = fill(s, g, lead, member) + NAME_GAP]==], new = [==[  local width = fill(s, g, lead, member)]==] },
  { id = "GR55", file = "PlayerCodex/Integrations/GroupFinder/Forever.lua", desc = "geometry: solo and group anchors swapped", old = [==[  if shown(icon) then]==], new = [==[  if not shown(icon) then]==] },
  { id = "GR56", file = "PlayerCodex/Integrations/GroupFinder/Forever.lua", desc = "geometry: the icons' widths are not taken from the room", old = [==[      room = room - w - side[2]]==], new = [==[      room = room - side[2]]==] },
  { id = "GR57", file = "PlayerCodex/Integrations/GroupFinder/Forever.lua", desc = "geometry: an unreadable icon width counts as 0", old = [==[      if w == nil then return nil end]==], new = [==[      w = w or 0]==] },
  { id = "GR58", file = "PlayerCodex/Integrations/GroupFinder/Forever.lua", desc = "fill: no room kept for the member part (the slot passes 40%)", old = [==[    local reserve = member and GAP + plus + GAP + ROW_ICON or 0 -- "+" and an icon at the least]==], new = [==[    local reserve = 0]==] },
  { id = "GR59", file = "PlayerCodex/Integrations/GroupFinder/GroupFinder.lua", desc = "WordBudget: the icon is not taken from the word's budget (re-anchored in the shared core by validation iteration 1; Retail's RP08 was this line too)", old = "  if Marker.ShowIcon() then return part - iconSize - ns.MarkerSlot.GAP end -- UI/ loads after Integrations/\n", new = [==[]==] },
  { id = "GR60", file = "PlayerCodex/Integrations/GroupFinder/Forever.lua", desc = "fill: the + keeps its font's colour", old = "    s.plus:SetTextColor(Icons.TextColor(member))\n", new = [==[]==] },
  { id = "GR61", file = "PlayerCodex/Integrations/GroupFinder/Forever.lua", desc = "fill: the + touches the leader's part", old = "    if lead then width = width + GAP end\n", new = [==[]==] },
  { id = "GR62", file = "PlayerCodex/Integrations/GroupFinder/Forever.lua", desc = "fill: the member's marker over the +", old = [==[    width = width + plus + GAP]==], new = [==[    width = width + GAP]==] },
  { id = "GR63", file = "PlayerCodex/Integrations/GroupFinder/Forever.lua", desc = "row icons at 13, not Icons.SIZES.row", old = [==[local ROW_ICON = Icons.SIZES.row]==], new = [==[local ROW_ICON = Icons.SIZES.tooltip]==] },
  { id = "GR64", file = "PlayerCodex/Integrations/GroupFinder/Forever.lua", desc = "place: the slot above the name line's middle", old = [==[  r:SetPoint("LEFT", g.icon, g.point, x, g.y - NAME_HALF)]==], new = [==[  r:SetPoint("LEFT", g.icon, g.point, x, g.y)]==] },
  { id = "GR65", file = "PlayerCodex/Integrations/GroupFinder/Forever.lua", desc = "slotFor: the + in another font than the word", old = [==[    s = { lead = MarkerSlot.New(row), plus = row:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall"),]==], new = [==[    s = { lead = MarkerSlot.New(row), plus = row:CreateFontString(nil, "ARTWORK", "GameFontNormal"),]==] },
  { id = "GR66", file = "PlayerCodex/Integrations/GroupFinder/Forever.lua", desc = "showTip: one noted player is not enough", old = [==[  if #list == 0 then return hideTip() end]==], new = [==[  if #list < 2 then return hideTip() end]==] },
  { id = "GR67", file = "PlayerCodex/Integrations/GroupFinder/Forever.lua", desc = "showTip: owned by UIParent, not Blizzard's tooltip", old = [==[  tip:SetOwner(blizzard, "ANCHOR_NONE")]==], new = [==[  tip:SetOwner(UIParent, "ANCHOR_NONE")]==] },
  { id = "GR68", file = "PlayerCodex/Integrations/GroupFinder/Forever.lua", desc = "showTip: no 268 width", old = "  tip:SetMinimumWidth(WIDTH)\n", new = [==[]==] },
  { id = "GR69", file = "PlayerCodex/Integrations/GroupFinder/Forever.lua", desc = "showTip: the placement is never queued (LFG-020)", old = "    C_Timer.After(0, placeHook)\n", new = [==[]==] },
  { id = "GR70", file = "PlayerCodex/Integrations/GroupFinder/Forever.lua", desc = "showTip: a timer for every refresh", old = "  if not pending then\n    pending = true", new = "  if true then\n    pending = true" },
  { id = "GR71", file = "PlayerCodex/Integrations/GroupFinder/Forever.lua", desc = "showTip: a refresh drops the spot", old = [==[  if not tip:IsShown() then where = "below" end -- a refresh keeps the spot it has]==], new = [==[  where = "below"]==] },
  { id = "GR72", file = "PlayerCodex/Integrations/GroupFinder/Forever.lua", desc = "spot: below fits without our height", old = [==[  if b - TIP_GAP - h >= 0 and l + w <= sw then return "below" end]==], new = [==[  if b - TIP_GAP >= 0 and l + w <= sw then return "below" end]==] },
  { id = "GR73", file = "PlayerCodex/Integrations/GroupFinder/Forever.lua", desc = "spot: right fits without our width", old = [==[  if t - h >= 0 and r + TIP_GAP + w <= sw then return "right" end]==], new = [==[  if t - h >= 0 and r + TIP_GAP <= sw then return "right" end]==] },
  { id = "GR74", file = "PlayerCodex/Integrations/GroupFinder/Forever.lua", desc = "spot: left where right fits (order)", old = [==[  if t - h >= 0 and r + TIP_GAP + w <= sw then return "right" end]==], new = [==[  if t - h >= 0 and r + TIP_GAP + w <= sw then return "left" end]==] },
  { id = "GR75", file = "PlayerCodex/Integrations/GroupFinder/Forever.lua", desc = "spot: none fits goes right, not below clamped", old = "  return \"below\"\nend", new = "  return \"right\"\nend" },
  { id = "GR76", file = "PlayerCodex/Integrations/GroupFinder/Forever.lua", desc = "spot: below ignores the screen's right edge", old = [==[  if b - TIP_GAP - h >= 0 and l + w <= sw then return "below" end]==], new = [==[  if b - TIP_GAP - h >= 0 then return "below" end]==] },
  { id = "GR77", file = "PlayerCodex/Integrations/GroupFinder/Forever.lua", desc = "placeTip: the spot is not applied", old = "  where = spot()\n  anchor()", new = [==[  where = spot()]==] },
  { id = "GR78", file = "PlayerCodex/Integrations/GroupFinder/Forever.lua", desc = "anchor: right of Blizzard's with no gap", old = [==[    tip:SetPoint("TOPLEFT", blizzard, "TOPRIGHT", TIP_GAP, 0)]==], new = [==[    tip:SetPoint("TOPLEFT", blizzard, "TOPRIGHT", 0, 0)]==] },
  { id = "GR79", file = "PlayerCodex/Integrations/GroupFinder/Forever.lua", desc = "rowHook: the lock check moved below the first read (SAFE-009)", old = "  if GroupFinder.Paused() then return hideAll() end\n  drawRow(row)", new = "  drawRow(row)\n  if GroupFinder.Paused() then return hideAll() end" },
  { id = "GR80", file = "PlayerCodex/Integrations/GroupFinder/Forever.lua", desc = "tipHook: the lock check moved below the first read (SAFE-009)", old = "  if GroupFinder.Paused() then return hideAll() end\n  showTip(resultID)", new = "  showTip(resultID)\n  if GroupFinder.Paused() then return hideAll() end" },
  { id = "GR81", file = "PlayerCodex/Integrations/GroupFinder/Forever.lua", desc = "hideHook: hides only when paused", old = "  if GroupFinder.Paused() then return hideAll() end\n  hideTip()", new = [==[  if GroupFinder.Paused() then return hideAll() end]==] },
  { id = "GR82", file = "PlayerCodex/Integrations/GroupFinder/Forever.lua", desc = "placeHook: the lock check moved below the placement (SAFE-009)", old = "  if GroupFinder.Paused() then return hideAll() end\n  placeTip()", new = "  placeTip()\n  if GroupFinder.Paused() then return hideAll() end" },
  { id = "GR83", file = "PlayerCodex/Integrations/GroupFinder/Forever.lua", desc = "rowHook: never paused", old = "  if GroupFinder.Paused() then return hideAll() end\n  drawRow(row)", new = [==[  drawRow(row)]==] },
  { id = "GR84", file = "PlayerCodex/Integrations/GroupFinder/Forever.lua", desc = "activate: hooks without a tooltip frame", old = [==[  if type(frameTip) ~= "table" or type(frameTip.HookScript) ~= "function" then]==], new = [==[  if false then]==] },
  { id = "GR85", file = "PlayerCodex/Integrations/GroupFinder/Forever.lua", desc = "activate: the tooltip update gets the row hook", old = "  hooksecurefunc(\"LFGBrowseSearchEntryTooltip_UpdateAndShow\", tipHook)\n  frameTip", new = "  hooksecurefunc(\"LFGBrowseSearchEntryTooltip_UpdateAndShow\", rowHook)\n  frameTip" },
  { id = "GR86", file = "PlayerCodex/Integrations/GroupFinder/Forever.lua", desc = "activate: OnHide is not hooked (LFG-021)", old = "  frameTip:HookScript(\"OnHide\", hideHook)\n", new = [==[]==] },
  { id = "GR87", file = "PlayerCodex/Integrations/GroupFinder/Forever.lua", desc = "activate: reports itself off", old = "  frameTip:HookScript(\"OnHide\", hideHook)\n  return true", new = "  frameTip:HookScript(\"OnHide\", hideHook)\n  return false" },
  { id = "GR88", file = "PlayerCodex/Integrations/GroupFinder/Forever.lua", desc = "watches Blizzard_GroupFinder (Retail's) instead", old = [==[  ns.Compat.Watch("GroupFinder", "Blizzard_GroupFinder_VanillaStyle", activate)]==], new = [==[  ns.Compat.Watch("GroupFinder", "Blizzard_GroupFinder", activate)]==] },
  { id = "GR89", file = "PlayerCodex/Integrations/GroupFinder/Forever.lua", desc = "activates at file load, not through Init (LFG-002)", old = "ns.Init.Register(\"GroupFinderForever\", function()\n  ns.Compat.Watch(\"GroupFinder\", \"Blizzard_GroupFinder_VanillaStyle\", activate)\nend)", new = [==[ns.Compat.Watch("GroupFinder", "Blizzard_GroupFinder_VanillaStyle", activate)]==] },
  { id = "GR90", file = "PlayerCodex/PlayerCodex_Mainline.toc", desc = "Forever.lua is not in the TOC", old = "Integrations\\GroupFinder\\Forever.lua\n", new = [==[]==] },
  { id = "GR91", file = "PlayerCodex/PlayerCodex_Mainline.toc", desc = "GroupFinder.lua is not in the TOC", old = "Integrations\\GroupFinder\\GroupFinder.lua\n", new = [==[]==] },
  { id = "GR92", file = "spec/helpers/static_rules.lua", desc = "hook rule: the allowlist applies anywhere", old = [==[  if file:find(HOOK_FILES) then
    rest = rest:gsub(]==], new = [==[  if true then
    rest = rest:gsub(]==] },
  { id = "GR93", file = "spec/helpers/static_rules.lua", desc = "hook rule: any string-named global passes", old = [==[    if M.HOOK_ALLOWED[target] then return "" end]==], new = [==[    return ""]==] },
  { id = "GR94", file = "spec/helpers/static_rules.lua", desc = "hook rule: a line with one allowed hook passes whole", old = [==[  return not matchesRule(TEXT_RULES.hook, rest)]==], new = [==[  return rest ~= line]==] },
  { id = "GR95", file = "spec/helpers/static_rules.lua", desc = "hook rule: a sixth global allowed", old = "  LFGListApplicationViewer_UpdateApplicantMember = true,\n}", new = "  LFGListApplicationViewer_UpdateApplicantMember = true, ChatFrame_OnHyperlinkShow = true,\n}" },
  { id = "GR96", file = "spec/helpers/static_rules.lua", desc = "hook rule: sub-folders and XML allowed", old = [==[local HOOK_FILES = "PlayerCodex/Integrations/GroupFinder/[^/]+%.lua$"]==], new = [==[local HOOK_FILES = "PlayerCodex/Integrations/GroupFinder/.+$"]==] },
  { id = "GR97", file = "spec/helpers/lfg_forever.lua", desc = "fake: the solo name at the crown's TOPRIGHT", old = [==[      self.Name:SetPoint("TOPLEFT", self.PartyIcon, "TOPLEFT", self.NameSoloOffsetX, self.NameSoloOffsetY)]==], new = [==[      self.Name:SetPoint("TOPLEFT", self.PartyIcon, "TOPRIGHT", self.NameSoloOffsetX, self.NameSoloOffsetY)]==] },
  { id = "GR98", file = "spec/helpers/lfg_forever.lua", desc = "fake: the name's width is not reset", old = "    self.Name:SetWidth(0)\n", new = [==[]==] },
  { id = "GR99", file = "spec/helpers/lfg_forever.lua", desc = "fake: the cap ignores the Discord icon", old = [==[      max = max - self.DiscordIcon:GetWidth() - 4]==], new = [==[      max = max - 0]==] },
  { id = "GR100", file = "spec/helpers/lfg_forever.lua", desc = "fake: OnEnter calls the tooltip function it saw at load", old = [==[    env.LFGBrowseSearchEntryTooltip_UpdateAndShow(env.LFGBrowseSearchEntryTooltip, self.resultID)]==], new = [==[    updateAndShow(env.LFGBrowseSearchEntryTooltip, self.resultID)]==] },
  { id = "GR101", file = "spec/helpers/lfg_forever.lua", desc = "fake: the tooltip lists members past 10", old = [==[    if i.numMembers <= 10 then]==], new = [==[    if true then]==] },
  { id = "GR102", file = "spec/helpers/lfg_forever.lua", desc = "fake: Blizzard's own reads are counted as the addon's", old = "    local i = info(self.resultID)\n    if not i then", new = "    local i = env.C_LFGList.GetSearchResultInfo(self.resultID)\n    if not i then" },
  { id = "GR103", file = "spec/helpers/lfg_forever.lua", desc = "fake: loading fires no ADDON_LOADED", old = "    fake.fire(\"ADDON_LOADED\", M.ADDON, false)\n", new = [==[]==] },
  { id = "GR104", file = "spec/helpers/lfg_forever.lua", desc = "fake: the tooltip is not clamped", old = [==[    if w.clamped then]==], new = [==[    if false then]==] },
  { id = "GR105", file = "spec/helpers/lfg_forever.lua", desc = "fake: a secret argument is accepted", old = "        if secret.is((select(i, ...))) then error(\"C_LFGList.\" .. name .. \": secret argument from tainted code\", 2) end\n", new = [==[]==] },
  { id = "GR106", file = "spec/helpers/lfg_forever.lua", desc = "fake: a hidden Discord icon keeps its width", old = [==[    function tex:Hide() self.width = 0; return hide(self) end]==], new = [==[    function tex:Hide() return hide(self) end]==] },
  { id = "GR107", file = "spec/helpers/lfg_forever.lua", desc = "fake: Show does not lay a template tooltip out", old = "    self.width, self.height = width + 2 * M.PADDING, height + 2 * M.PADDING\n", new = [==[]==] },
  { id = "GR108", file = "spec/helpers/lfg_forever.lua", desc = "fake: an update under the cursor does not end in OnEnter", old = "    if fake.mouseFocus == self then env.LFGBrowseSearchEntry_OnEnter(self) end\n", new = [==[]==] },
  { id = "GR109", file = "spec/helpers/ui.lua", desc = "hooksecurefunc: the hook runs before the original", old = "      local results = packArgs(original(...))\n      local ok, err = pcall(hook, ...)", new = "      local ok, err = pcall(hook, ...)\n      local results = packArgs(original(...))" },
  { id = "GR110", file = "spec/helpers/ui.lua", desc = "hooksecurefunc: the original's results are lost", old = [==[      return unpack(results, 1, results.n)]==], new = [==[      return]==] },
  { id = "GR111", file = "spec/helpers/ui.lua", desc = "hooksecurefunc: the global counts as the addon's write", old = [==[    if tbl then tbl[name] = hooked else addon.assign(env, name, hooked) end]==], new = [==[    if tbl then tbl[name] = hooked else env[name] = hooked end]==] },
  { id = "GR112", file = "spec/helpers/ui.lua", desc = "hooksecurefunc: strict_safe does not check the hook", old = "    fake.requireWrapped(\"hooksecurefunc(\" .. tostring(name) .. \")\", hook)\n", new = [==[]==] },
  { id = "GR113", file = "spec/helpers/ui.lua", desc = "hooksecurefunc: a missing target is accepted", old = "    if type(original) ~= \"function\" then error(\"hooksecurefunc(): \" .. tostring(name) .. \" is not a function\", 2) end\n", new = [==[]==] },
  { id = "GR114", file = "PlayerCodex/Locales/deDE.lua", desc = "deDE: leader left in English", old = [==[  ["leader"] = "Anführer",]==], new = [==[  ["leader"] = "Leader",]==] },
  { id = "GR115", file = "PlayerCodex/Locales/zhCN.lua", desc = "zhCN: no and %d more", old = "  [\"and %d more\"] = { other = \"还有%d人\" },\n", new = [==[]==] },
  { id = "GR116", file = "PlayerCodex/Locales/Locale.lua", desc = "and %d more has no English forms", old = "  [\"and %d more\"] = { one = \"and %d more\", other = \"and %d more\" },\n", new = [==[]==] },
  { id = "GR117", file = "PlayerCodex/Integrations/GroupFinder/Forever.lua", desc = "rowHook: paused, it returns with our regions shown (LFG-003)", old = "  if GroupFinder.Paused() then return hideAll() end\n  drawRow(row)", new = "  if GroupFinder.Paused() then return end\n  drawRow(row)" },
  { id = "GR118", file = "PlayerCodex/Integrations/GroupFinder/Forever.lua", desc = "tipHook: paused, it returns with ours shown (LFG-004)", old = "  if GroupFinder.Paused() then return hideAll() end\n  showTip(resultID)", new = "  if GroupFinder.Paused() then return end\n  showTip(resultID)" },
  { id = "GR119", file = "PlayerCodex/Integrations/GroupFinder/Forever.lua", desc = "hideHook: paused, it hides nothing", old = "  if GroupFinder.Paused() then return hideAll() end\n  hideTip()", new = "  if GroupFinder.Paused() then return end\n  hideTip()" },
  { id = "GR120", file = "PlayerCodex/Integrations/GroupFinder/Forever.lua", desc = "placeHook: paused, it returns with ours shown", old = "  if GroupFinder.Paused() then return hideAll() end\n  placeTip()", new = "  if GroupFinder.Paused() then return end\n  placeTip()" },
  { id = "GR121", file = "PlayerCodex/Integrations/GroupFinder/Forever.lua", desc = "showTip: a new show starts at the last spot", old = "  if not tip:IsShown() then where = \"below\" end -- a refresh keeps the spot it has\n", new = [==[]==] },
  { id = "GR122", file = "PlayerCodex/Integrations/GroupFinder/Forever.lua", desc = "the tooltip is not clamped to the screen", old = "    tip:SetClampedToScreen(true)\n", new = [==[]==] },
  { id = "GR123", file = "PlayerCodex/Integrations/GroupFinder/Forever.lua", desc = "the tooltip in the default strata, under the Group Finder", old = "    tip:SetFrameStrata(\"TOOLTIP\")\n", new = [==[]==] },

  { id = "GR124", file = "PlayerCodex/Integrations/GroupFinder/GroupFinder.lua", desc = "Noted: a member with an unreadable leader flag is skipped (probe P6)", old = [==[    if player and vetted(player.isLeader, "boolean") ~= true then]==], new = [==[    if player and vetted(player.isLeader, "boolean") == false then]==] },
  { id = "GR125", file = "PlayerCodex/Integrations/GroupFinder/Forever.lua", desc = "geometry: an unreadable offset key is used (probe P7)", old = "  if g.x == nil or g.y == nil then return nil end\n", new = [==[]==] },
  { id = "GR126", file = "PlayerCodex/Integrations/GroupFinder/Forever.lua", desc = "spot: an unreadable position is compared (probe P8)", old = "  if not (l and r and t and b and w and h and sw) then return \"below\" end\n", new = [==[]==] },

  { id = "GR127", file = "PlayerCodex/Integrations/GroupFinder/Forever.lua", desc = "placeTip: the pending flag stays set after a placement (validation: code-quality-1)", old = "  if not pending then return end\n  pending = false\n  where = spot()", new = "  if not pending then return end\n  where = spot()" },
  { id = "GR128", file = "PlayerCodex/Integrations/GroupFinder/Forever.lua", desc = "hideTip: pending is not reset (validation: test-quality-1, was E1)", old = "local function hideTip()\n  pending = false\n  if tip", new = "local function hideTip()\n  if tip" },
  { id = "GR129", file = "PlayerCodex/Integrations/GroupFinder/Forever.lua", desc = "showTip: a listing with nobody noted leaves the shown tooltip up (validation: test-quality-2, P7)", old = [==[  if #list == 0 then return hideTip() end]==], new = [==[  if #list == 0 then return end]==] },
  { id = "GR130", file = "PlayerCodex/Integrations/GroupFinder/Forever.lua", desc = "showTip: SetOwner only when not shown, a refresh appends (validation: test-quality-2, Q35)", old = "  tip:SetOwner(blizzard, \"ANCHOR_NONE\")\n  tip:SetMinimumWidth(WIDTH)", new = "  if not tip:IsShown() then tip:SetOwner(blizzard, \"ANCHOR_NONE\") end\n  tip:SetMinimumWidth(WIDTH)" },
  { id = "GR131", file = "PlayerCodex/Integrations/GroupFinder/Forever.lua", desc = "spot: left fits without its width (validation: test-quality-4, P3)", old = [==[  if t - h >= 0 and l - TIP_GAP - w >= 0 then return "left" end]==], new = [==[  if t - h >= 0 then return "left" end]==] },
  { id = "GR132", file = "PlayerCodex/Integrations/GroupFinder/Forever.lua", desc = "spot: right needs a pixel more than the screen has (validation: test-quality-4, P4)", old = [==[  if t - h >= 0 and r + TIP_GAP + w <= sw then return "right" end]==], new = [==[  if t - h >= 0 and r + TIP_GAP + w < sw then return "right" end]==] },
  { id = "GR133", file = "PlayerCodex/Integrations/GroupFinder/Forever.lua", desc = "placeTip: a stale placement runs after the tooltip hid (validation: test-quality-1, P6)", old = "  if not pending then return end\n  pending = false\n  where = spot()", new = "  pending = false\n  where = spot()" },
  { id = "GR134", file = "PlayerCodex/Integrations/GroupFinder/Forever.lua", desc = "geometry: NameMaxWidth is not vetted (validation: test-quality-3, P10)", old = [==[local icon, name, room = frame(row.PartyIcon), frame(row.Name), number(row.NameMaxWidth)]==], new = [==[local icon, name, room = frame(row.PartyIcon), frame(row.Name), row.NameMaxWidth]==] },
  { id = "GR135", file = "PlayerCodex/Integrations/GroupFinder/Forever.lua", desc = "geometry: PartyIcon is not vetted (validation: security-1)", old = [==[local icon, name, room = frame(row.PartyIcon), frame(row.Name), number(row.NameMaxWidth)]==], new = [==[local icon, name, room = row.PartyIcon, frame(row.Name), number(row.NameMaxWidth)]==] },
  { id = "GR136", file = "PlayerCodex/Integrations/GroupFinder/Forever.lua", desc = "geometry: Name is not vetted (validation: security-1)", old = [==[local icon, name, room = frame(row.PartyIcon), frame(row.Name), number(row.NameMaxWidth)]==], new = [==[local icon, name, room = frame(row.PartyIcon), row.Name, number(row.NameMaxWidth)]==] },
  { id = "GR137", file = "PlayerCodex/Integrations/GroupFinder/Forever.lua", desc = "geometry: ActivityName is not vetted (validation: design-consistency-1)", old = "  local activity = frame(row.ActivityName)\n", new = "  local activity = row.ActivityName\n" },
  { id = "GR138", file = "PlayerCodex/Integrations/GroupFinder/Forever.lua", desc = "geometry: a side icon is not vetted (validation: security-1, P11)", old = "    local r = frame(side[1])\n", new = "    local r = side[1]\n" },
  { id = "GR139", file = "PlayerCodex/Integrations/GroupFinder/Forever.lua", desc = "spot: Blizzard's left is not checked for readability (validation: test-quality-3, per operand)", old = "  if not (l and r and t and b and w and h and sw) then return \"below\" end\n", new = "  if not (r and t and b and w and h and sw) then return \"below\" end\n" },
  { id = "GR140", file = "PlayerCodex/Integrations/GroupFinder/Forever.lua", desc = "spot: Blizzard's right is not checked for readability (validation: test-quality-3, per operand)", old = "  if not (l and r and t and b and w and h and sw) then return \"below\" end\n", new = "  if not (l and t and b and w and h and sw) then return \"below\" end\n" },
  { id = "GR141", file = "PlayerCodex/Integrations/GroupFinder/Forever.lua", desc = "spot: Blizzard's top is not checked for readability (validation: test-quality-3, per operand)", old = "  if not (l and r and t and b and w and h and sw) then return \"below\" end\n", new = "  if not (l and r and b and w and h and sw) then return \"below\" end\n" },
  { id = "GR142", file = "PlayerCodex/Integrations/GroupFinder/Forever.lua", desc = "spot: Blizzard's bottom is not checked for readability (validation: test-quality-3, P12)", old = "  if not (l and r and t and b and w and h and sw) then return \"below\" end\n", new = "  if not (l and r and t and w and h and sw) then return \"below\" end\n" },
  { id = "GR143", file = "PlayerCodex/Integrations/GroupFinder/Forever.lua", desc = "spot: our width is not checked for readability (validation: test-quality-3, per operand)", old = "  if not (l and r and t and b and w and h and sw) then return \"below\" end\n", new = "  if not (l and r and t and b and h and sw) then return \"below\" end\n" },
  { id = "GR144", file = "PlayerCodex/Integrations/GroupFinder/Forever.lua", desc = "spot: our height is not checked for readability (validation: test-quality-3, per operand)", old = "  if not (l and r and t and b and w and h and sw) then return \"below\" end\n", new = "  if not (l and r and t and b and w and sw) then return \"below\" end\n" },
  { id = "GR145", file = "PlayerCodex/Integrations/GroupFinder/Forever.lua", desc = "spot: the screen's width is not checked for readability (validation: test-quality-3, P13)", old = "  if not (l and r and t and b and w and h and sw) then return \"below\" end\n", new = "  if not (l and r and t and b and w and h) then return \"below\" end\n" },
  { id = "GR146", file = "PlayerCodex/Integrations/GroupFinder/GroupFinder.lua", desc = "Noted: GetSearchResultInfo's answer is not vetted (validation: test-quality-3, P8)", old = [==[  local info = vetted(api.GetSearchResultInfo(id), "table")]==], new = [==[  local info = api.GetSearchResultInfo(id)]==] },
  { id = "GR147", file = "PlayerCodex/Integrations/GroupFinder/GroupFinder.lua", desc = "Noted: GetSearchResultPlayerInfo's answer is not vetted (validation: test-quality-3, P9)", old = [==[    local player = vetted(api.GetSearchResultPlayerInfo(id, i), "table")]==], new = [==[    local player = api.GetSearchResultPlayerInfo(id, i)]==] },
  { id = "GR148", file = "PlayerCodex/Integrations/GroupFinder/Forever.lua", desc = "frame: a readable non-table passes (validation: test-quality-3, P14)", old = [==[  if not Guard.CanRead(v) or type(v) ~= "table" then return nil end]==], new = [==[  if not Guard.CanRead(v) then return nil end]==] },
  { id = "GR149", file = "PlayerCodex/Integrations/GroupFinder/Forever.lua", desc = "number: a readable non-number passes (validation: test-quality-3)", old = [==[  if not Guard.CanRead(v) or type(v) ~= "number" then return nil end]==], new = [==[  if not Guard.CanRead(v) then return nil end]==] },
  { id = "GR150", file = "PlayerCodex/Integrations/GroupFinder/GroupFinder.lua", desc = "vetted: a readable value of the wrong type passes (validation: test-quality-3)", old = [==[  if not Guard.CanRead(v) or type(v) ~= kind then return nil end]==], new = [==[  if not Guard.CanRead(v) then return nil end]==] },
  { id = "GR151", file = "PlayerCodex/Integrations/GroupFinder/Forever.lua", desc = "hideSlot: ActivityName is not put back (validation: design-consistency-1)", old = "  if s.shift ~= 0 then anchorActivity(s, 0) end\n", new = [==[]==] },
  { id = "GR152", file = "PlayerCodex/Integrations/GroupFinder/Forever.lua", desc = "drawRow: ActivityName is not counter-anchored (validation: design-consistency-1)", old = "  anchorActivity(s, width)\nend", new = [==[end]==] },
  { id = "GR153", file = "PlayerCodex/Integrations/GroupFinder/Forever.lua", desc = "anchorActivity: the counter-offset points the wrong way (validation: design-consistency-1)", old = [==[BOTTOMLEFT", -shift, ACTIVITY_GAP)]==], new = [==[BOTTOMLEFT", shift, ACTIVITY_GAP)]==] },
  { id = "GR154", file = "PlayerCodex/Integrations/GroupFinder/Forever.lua", desc = "anchorActivity: ActivityName loses its 2 units under the name (validation: design-consistency-1)", old = [==[BOTTOMLEFT", -shift, ACTIVITY_GAP)]==], new = [==[BOTTOMLEFT", -shift, 0)]==] },
  { id = "GR155", file = "PlayerCodex/Integrations/GroupFinder/Forever.lua", desc = "anchorActivity: the counter-offset is half the shift (validation: design-consistency-1)", old = [==[BOTTOMLEFT", -shift, ACTIVITY_GAP)]==], new = [==[BOTTOMLEFT", -shift / 2, ACTIVITY_GAP)]==] },
  { id = "GR156", file = "PlayerCodex/Integrations/GroupFinder/GroupFinder.lua", desc = "Noted: does not ask Paused() itself (validation: security-2)", old = "  if GroupFinder.Paused() then return {}, 0 end\n  local list, seen", new = [==[  local list, seen]==] },
  { id = "GR157", file = "PlayerCodex/Integrations/GroupFinder/GroupFinder.lua", desc = "FitName: does not ask Paused() itself (validation: security-2)", old = "  if GroupFinder.Paused() then return nil end\n  local text", new = [==[  local text]==] },
  { id = "GR158", file = "PlayerCodex/Integrations/GroupFinder/GroupFinder.lua", desc = "FitName: the floor is 0, as wide as the text (validation: test-quality-6, Q20)", old = [==[  local width = math.max(1, math.min(text, room - slotWidth))]==], new = [==[  local width = math.max(0, math.min(text, room - slotWidth))]==] },
  { id = "GR159", file = "PlayerCodex/Integrations/GroupFinder/Forever.lua", desc = "showTip: Blizzard's tooltip is dimmed (validation: test-quality-5, Q16)", old = "  tip:SetOwner(blizzard, \"ANCHOR_NONE\")\n  tip:SetMinimumWidth(WIDTH)", new = "  blizzard:SetAlpha(0.5)\n  tip:SetOwner(blizzard, \"ANCHOR_NONE\")\n  tip:SetMinimumWidth(WIDTH)" },
  { id = "GR160", file = "PlayerCodex/Integrations/GroupFinder/Forever.lua", desc = "drawRow: Blizzard's row is dimmed (validation: test-quality-5, Q17)", old = "  s = s or slotFor(row)\n", new = "  s = s or slotFor(row)\n  row:SetAlpha(0.5)\n" },
  -- TASK-026: the settings column, its fakes, strings and docs (SC).
  { id = "SC01", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "the gutter leaves out the bar's 6-unit gap (the bar runs past the canvas)", old = [==[local GUTTER = 8 + 6]==], new = [==[local GUTTER = 8]==] },
  { id = "SC02", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "the column as wide as the canvas: it scrolls sideways under the bar", old = [==[local COLUMN = 665 - GUTTER]==], new = [==[local COLUMN = 665]==] },
  { id = "SC03", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "rows inset 12, not DESIGN's label-x 16", old = [==[local LABEL_X = 16 -- DESIGN.md label-x]==], new = [==[local LABEL_X = 12 -- DESIGN.md label-x]==] },
  { id = "SC04", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "the first toggle at 50, on the rule", old = [==[local TOP = 62]==], new = [==[local TOP = 50]==] },
  { id = "SC05", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "rows 8 apart, not 12", old = [==[local ROW_GAP = 12]==], new = [==[local ROW_GAP = 8]==] },
  { id = "SC06", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "sections 12 apart, not 16", old = [==[local SECTION_GAP = 16]==], new = [==[local SECTION_GAP = 12]==] },
  { id = "SC07", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "check rows counted 28 high: they overlap", old = [==[local CHECK_ROW, RADIO_ROW, BOX_ROW = 32, 16, 20]==], new = [==[local CHECK_ROW, RADIO_ROW, BOX_ROW = 28, 16, 20]==] },
  { id = "SC08", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "radio rows counted 20 high", old = [==[local CHECK_ROW, RADIO_ROW, BOX_ROW = 32, 16, 20]==], new = [==[local CHECK_ROW, RADIO_ROW, BOX_ROW = 32, 20, 20]==] },
  { id = "SC09", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "the boxes 16 high, under their template's 20-unit art", old = [==[local CHECK_ROW, RADIO_ROW, BOX_ROW = 32, 16, 20]==], new = [==[local CHECK_ROW, RADIO_ROW, BOX_ROW = 32, 16, 16]==] },
  { id = "SC10", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "the previews at 300, over the labels", old = [==[local PREVIEW_X = 346]==], new = [==[local PREVIEW_X = 300]==] },
  { id = "SC11", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "the word boxes touch their labels", old = [==[local LABEL_GAP = 12]==], new = [==[local LABEL_GAP = 0]==] },
  { id = "SC12", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "boxes 120 wide: 12 CJK letters overflow", old = [==[local BOX_WIDTH = 180]==], new = [==[local BOX_WIDTH = 120]==] },
  { id = "SC13", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "the previewed icons touch", old = [==[local ICON_GAP, WORD_GAP = 4, 8]==], new = [==[local ICON_GAP, WORD_GAP = 0, 8]==] },
  { id = "SC14", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "the previewed words 2 apart", old = [==[local ICON_GAP, WORD_GAP = 4, 8]==], new = [==[local ICON_GAP, WORD_GAP = 4, 2]==] },
  { id = "SC15", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "enabled labels in white, not gold (Gold Label)", old = [==[local GOLD = { Util.rgb("ffd100") }]==], new = [==[local GOLD = { Util.rgb("ffffff") }]==] },
  { id = "SC16", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "disabled text in Warm Muted, not Disabled Grey", old = [==[local GREY = { Util.rgb("7f7f7f") }]==], new = [==[local GREY = { Util.rgb("a39b8f") }]==] },
  { id = "SC17", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "defaultWord: positive reads Neutral", old = [==[  if status == "positive" then return L["Good@@rating word"] end]==], new = [==[  if status == "positive" then return L["Neutral@@rating word"] end]==] },
  { id = "SC18", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "defaultWord: neutral reads Bad", old = [==[  if status == "neutral" then return L["Neutral@@rating word"] end]==], new = [==[  if status == "neutral" then return L["Bad@@rating word"] end]==] },
  { id = "SC19", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "statusLabel: positive reads Neutral", old = [==[  if status == "positive" then return L["Positive"] end]==], new = [==[  if status == "positive" then return L["Neutral"] end]==] },
  { id = "SC20", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "statusLabel: neutral reads Negative", old = [==[  if status == "neutral" then return L["Neutral"] end]==], new = [==[  if status == "neutral" then return L["Negative"] end]==] },
  { id = "SC21", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "tip: the reason does not wrap (wider than 268 in long locales)", old = [==[    GameTooltip:SetText(control.reason, 1, 1, 1, 1, true)]==], new = [==[    GameTooltip:SetText(control.reason, 1, 1, 1, 1)]==] },
  { id = "SC22", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "tip: a tooltip on an enabled control too", old = [==[  if control.reason then
    GameTooltip:SetOwner]==], new = [==[  if true then
    GameTooltip:SetOwner]==] },
  { id = "SC23", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "untip: hides a tooltip it does not own", old = [==[local function untip(control)
  if GameTooltip:IsOwned(control) then GameTooltip:Hide() end]==], new = [==[local function untip(control)
  GameTooltip:Hide()]==] },
  { id = "SC24", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "setReason: a shown reason never follows the state", old = [==[  if control:IsMouseOver() then tip(control) end]==], new = [==[  if false then tip(control) end]==] },
  { id = "SC25", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "setReason: a reason pops up with the cursor elsewhere", old = [==[  if control:IsMouseOver() then tip(control) end]==], new = [==[  tip(control)]==] },
  { id = "SC26", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "storedWord: a stored non-string goes into the box", old = [==[  return type(word) == "string" and word or ""]==], new = [==[  return word or ""]==] },
  { id = "SC27", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "boxText: the box's text is not vetted (DR-010)", old = [==[  if not Guard.CanRead(text) or type(text) ~= "string" then return nil end]==], new = [==[  if type(text) ~= "string" then return nil end]==] },
  { id = "SC28", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "save: every text change saves, a refresh's own too", old = [==[  if Format.CleanWord(text) == storedWord(words, status) then return end]==], new = [==[  if false then return end]==] },
  { id = "SC29", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "save: the raw text is compared, so a trailing space saves", old = [==[  if Format.CleanWord(text) == storedWord(words, status) then return end]==], new = [==[  if text == storedWord(words, status) then return end]==] },
  { id = "SC30", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "save: the other two words are dropped", old = [==[  for _, s in ipairs(STATUSES) do new[s] = storedWord(words, s) end]==], new = [==[  for _, s in ipairs(STATUSES) do new[s] = "" end]==] },
  { id = "SC31", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "save: the word goes to the positive slot", old = [==[  new[status] = text]==], new = [==[  new.positive = text]==] },
  { id = "SC32", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "paintBox: a refresh rewrites the focused box", old = [==[  if not box:HasFocus() then show(status) end]==], new = [==[  show(status)]==] },
  { id = "SC33", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "paintBox: a box being disabled keeps the focus", old = [==[  if not enabled then box:ClearFocus() end]==], new = [==[  if false then box:ClearFocus() end]==] },
  { id = "SC34", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "paintBox: the boxes are always enabled", old = [==[  box:SetEnabled(enabled)]==], new = [==[  box:SetEnabled(true)]==] },
  { id = "SC35", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "paintBox: the text in the icon fill hue (Two-Tone Status)", old = [==[    box:SetTextColor(Icons.TextColor(status))]==], new = [==[    box:SetTextColor(Icons.FillColor(status))]==] },
  { id = "SC36", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "paintBox: a disabled box keeps its lifted hue", old = [==[    box:SetTextColor(unpack(GREY))]==], new = [==[    box:SetTextColor(Icons.TextColor(status))]==] },
  { id = "SC37", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "paintBox: a disabled placeholder in Placeholder Ink", old = [==[    hint:SetTextColor(unpack(GREY))]==], new = [==[    hint:SetTextColor(Format.Colors.PlaceholderInk.r, Format.Colors.PlaceholderInk.g, Format.Colors.PlaceholderInk.b)]==] },
  { id = "SC38", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "paintBox: an enabled placeholder in Warm Muted", old = [==[    local ink = Format.Colors.PlaceholderInk]==], new = [==[    local ink = Format.Colors.WarmMuted]==] },
  { id = "SC39", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "paintBox: the placeholder shows over a word", old = [==[  hint:SetShown(boxText(box) == "")
  setReason(box, why)]==], new = [==[  hint:SetShown(true)
  setReason(box, why)]==] },
  { id = "SC40", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "paintCheck: a disabled label stays gold", old = [==[  control.text:SetTextColor(unpack(enabled and GOLD or GREY))]==], new = [==[  control.text:SetTextColor(unpack(GOLD))]==] },
  { id = "SC41", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "paintCheck: an enabled control keeps a reason", old = [==[  setReason(control, not enabled and why or nil)]==], new = [==[  setReason(control, why)]==] },
  { id = "SC42", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "paintControls: Show notes in the Group Finder shows tooltipNotes", old = [==[  lfg:SetChecked(Store.Setting("lfgNotes") == true)]==], new = [==[  lfg:SetChecked(Store.Setting("tooltipNotes") == true)]==] },
  { id = "SC43", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "paintControls: Show icon never disabled (MARK-002)", old = [==[  paintCheck(showIcon, icon, word, last)]==], new = [==[  paintCheck(showIcon, icon, true, last)]==] },
  { id = "SC44", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "paintControls: Show word never disabled (MARK-002)", old = [==[  paintCheck(showWord, word, icon, last)]==], new = [==[  paintCheck(showWord, word, true, last)]==] },
  { id = "SC45", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "paintControls: the radios enabled while the word is off", old = [==[  paintCheck(wordsDefault, not custom, word, off)]==], new = [==[  paintCheck(wordsDefault, not custom, true, off)]==] },
  { id = "SC46", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "paintControls: My own words checked for the default source", old = [==[  paintCheck(wordsCustom, custom, word, off)]==], new = [==[  paintCheck(wordsCustom, not custom, word, off)]==] },
  { id = "SC47", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "paintControls: a box's reason is always the word-off one", old = [==[  local why = not word and off or nil]==], new = [==[  local why = off]==] },
  { id = "SC48", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "paintControls: the boxes enabled with the default words", old = [==[    paintBox(status, word and custom, why)]==], new = [==[    paintBox(status, word, why)]==] },
  { id = "SC49", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "relayout: the count line is not counted", old = [==[  local bottom = top - math.max(statusName:GetStringHeight(), state:GetStringHeight()) - 4
    - count:GetStringHeight()]==], new = [==[  local bottom = top - math.max(statusName:GetStringHeight(), state:GetStringHeight()) - 4]==] },
  { id = "SC50", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "relayout: the reason line is not counted", old = [==[  return math.max(below + 6 + reason:GetStringHeight(), rowTop + DROPDOWN_H + ART_BELOW)]==], new = [==[  return math.max(below + 6, rowTop + DROPDOWN_H + ART_BELOW)]==] },
  { id = "SC51", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "relayout: the gap above the import block is not counted", old = [==[    bottom = bottom - SECTION_GAP - h]==], new = [==[    bottom = bottom - h]==] },
  { id = "SC52", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "relayout: the scroll child keeps no height", old = [==[  child:SetHeight(-bottom)]==], new = [==[  child:SetHeight(0)]==] },
  { id = "SC53", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "refresh: no relayout (the height never follows)", old = [==[  refreshImport()
  relayout()]==], new = [==[  refreshImport()]==] },
  { id = "SC54", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "toggles: Group Finder writes chatIcons", old = [==[local toggleLfg = Guard.Safe(function() toggle("lfgNotes", lfg) end)]==], new = [==[local toggleLfg = Guard.Safe(function() toggle("chatIcons", lfg) end)]==] },
  { id = "SC55", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "Show icon writes the word's setting", old = [==[local clickIcon = Guard.Safe(function() choose("markerShowIcon", not Marker.ShowIcon()) end)]==], new = [==[local clickIcon = Guard.Safe(function() choose("markerShowWord", not Marker.ShowIcon()) end)]==] },
  { id = "SC56", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "Show word stores its current state", old = [==[choose("markerShowWord", not Marker.ShowWord())]==], new = [==[choose("markerShowWord", Marker.ShowWord())]==] },
  { id = "SC57", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "My own words stores default", old = [==[local clickCustom = Guard.Safe(function() choose("markerWordSource", "custom") end)]==], new = [==[local clickCustom = Guard.Safe(function() choose("markerWordSource", "default") end)]==] },
  { id = "SC58", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "choose: the section is not repainted until the next frame", old = [==[  Store.SetSetting(name, v)
  paintControls()]==], new = [==[  Store.SetSetting(name, v)]==] },
  { id = "SC59", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "label: the click target stops at the control (the label does not click)", old = [==[  control:SetHitRectInsets(0, -(beside + width), 0, 0)]==], new = [==[  control:SetHitRectInsets(0, 0, 0, 0)]==] },
  { id = "SC60", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "label: a label beside a preview runs under it", old = [==[  local width = (preview and PREVIEW_X - 16 or COLUMN - LABEL_X) - left]==], new = [==[  local width = COLUMN - LABEL_X - left]==] },
  { id = "SC61", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "checkbox: the label measured from the box's right edge, not 2 inside it", old = [==[  label(box, box.Text, x + 30, -2, preview)]==], new = [==[  label(box, box.Text, x + 32, -2, preview)]==] },
  { id = "SC62", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "radio: the label measured without the template's 5-unit gap", old = [==[  label(b, b.text, x + 21, 5, preview)]==], new = [==[  label(b, b.text, x + 16, 5, preview)]==] },
  { id = "SC63", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "explained: a disabled control gets no hover, so no reason", old = [==[  control:SetMotionScriptsWhileDisabled(true)]==], new = [==[  control:SetMotionScriptsWhileDisabled(false)]==] },
  { id = "SC64", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "Show icon gives no reason (not explained)", old = [==[  showIcon = explained(row(]==], new = [==[  showIcon = (row(]==] },
  { id = "SC65", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "the icon preview at 13, not the row size 16", old = [==[  local size, middle = Icons.SIZES.row, y + CHECK_ROW / 2]==], new = [==[  local size, middle = Icons.SIZES.tooltip, y + CHECK_ROW / 2]==] },
  { id = "SC66", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "the icon preview on the row's bottom edge, not its middle", old = [==[  local size, middle = Icons.SIZES.row, y + CHECK_ROW / 2]==], new = [==[  local size, middle = Icons.SIZES.row, y]==] },
  { id = "SC67", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "the previewed words in gold, not their lifted hues", old = [==[    w:SetTextColor(Icons.TextColor(s))]==], new = [==[    w:SetTextColor(unpack(GOLD))]==] },
  { id = "SC68", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "a box keeps 13 letters", old = [==[    box:SetMaxLetters(Marker.MAX_WORD)]==], new = [==[    box:SetMaxLetters(Marker.MAX_WORD + 1)]==] },
  { id = "SC69", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "a box takes the focus by itself (autoFocus left on)", old = [==[    box:SetAutoFocus(false)
]==], new = [==[]==] },
  { id = "SC70", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "the boxes start after the label inset, whatever the labels' width", old = [==[    row(box, x + room + LABEL_GAP, ROW_GAP, BOX_ROW)]==], new = [==[    row(box, x + LABEL_GAP, ROW_GAP, BOX_ROW)]==] },
  { id = "SC71", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "a box's label on its row's bottom edge, not its middle", old = [==[    labels[status]:SetPoint("LEFT", child, "TOPLEFT", x, y + BOX_ROW / 2)]==], new = [==[    labels[status]:SetPoint("LEFT", child, "TOPLEFT", x, y)]==] },
  { id = "SC72", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "the placeholder in a small font, not the box's ChatFontNormal", old = [==[    local hint = fontString(box, "ChatFontNormal")]==], new = [==[    local hint = fontString(box, "GameFontHighlightSmall")]==] },
  { id = "SC73", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "typing never hides the placeholder", old = [==[      hint:SetShown(boxText(box) == "")
      save(status)]==], new = [==[      save(status)]==] },
  { id = "SC74", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "typing saves nothing", old = [==[      hint:SetShown(boxText(box) == "")
      save(status)]==], new = [==[      hint:SetShown(boxText(box) == "")]==] },
  { id = "SC75", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "a disabled box keeps a focus it was given", old = [==[      if not box:IsEnabled() then box:ClearFocus() end]==], new = [==[      if false then box:ClearFocus() end]==] },
  { id = "SC76", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "losing the focus leaves the typed text (no cleaned word)", old = [==[    box:HookScript("OnEditFocusLost", Guard.Safe(function() show(status) end))]==], new = [==[    box:HookScript("OnEditFocusLost", Guard.Safe(function() end))]==] },
  { id = "SC77", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "the focus-lost handler replaces the template's (the highlight stays)", old = [==[    box:HookScript("OnEditFocusLost", Guard.Safe(]==], new = [==[    box:SetScript("OnEditFocusLost", Guard.Safe(]==] },
  { id = "SC78", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "Enter keeps the focus", old = [==[    box:SetScript("OnEnterPressed", Guard.Safe(function() box:ClearFocus() end))]==], new = [==[    box:SetScript("OnEnterPressed", Guard.Safe(function() end))]==] },
  { id = "SC79", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "Escape keeps the focus (so it never leaves the box)", old = [==[    box:SetScript("OnEscapePressed", Guard.Safe(function() box:ClearFocus() end))]==], new = [==[    box:SetScript("OnEscapePressed", Guard.Safe(function() end))]==] },
  { id = "SC80", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "Shift+Tab moves forward too", old = [==[      boxes[IsShiftKeyDown() and prevStatus or nextStatus]:SetFocus()]==], new = [==[      boxes[nextStatus]:SetFocus()]==] },
  { id = "SC81", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "Tab from Negative stops there (no wrap) and the order is off by one", old = [==[    local nextStatus, prevStatus = STATUSES[i % 3 + 1], STATUSES[(i + 1) % 3 + 1]]==], new = [==[    local nextStatus, prevStatus = STATUSES[math.min(i + 1, 3)], STATUSES[(i + 1) % 3 + 1]]==] },
  { id = "SC82", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "Shift+Tab moves forward (the previous box is the next one)", old = [==[    local nextStatus, prevStatus = STATUSES[i % 3 + 1], STATUSES[(i + 1) % 3 + 1]]==], new = [==[    local nextStatus, prevStatus = STATUSES[i % 3 + 1], STATUSES[i % 3 + 1]]==] },
  { id = "SC83", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "a box gives no reason on hover", old = [==[    box:SetScript("OnEnter", Guard.Safe(function() tip(box) end))]==], new = [==[    box:SetScript("OnEnter", Guard.Safe(function() end))]==] },
  { id = "SC84", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "the import block as wide as the column (it runs under the bar)", old = [==[  local width = COLUMN - 2 * LABEL_X
  block = CreateFrame]==], new = [==[  local width = COLUMN
  block = CreateFrame]==] },
  { id = "SC85", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "the reason line has no width (a long reason never wraps)", old = [==[  reason:SetWidth(width)
]==], new = [==[]==] },
  { id = "SC86", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "the bar always shows (not hidden while nothing scrolls)", old = [==[  scroll.ScrollBar:SetHideIfUnscrollable(true)
]==], new = [==[]==] },
  { id = "SC87", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "the scroll frame over the whole canvas: the bar outside it", old = [==[  scroll:SetPoint("BOTTOMRIGHT", -GUTTER, 0)]==], new = [==[  scroll:SetPoint("BOTTOMRIGHT", 0, 0)]==] },
  { id = "SC88", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "the scroll child's width unset", old = [==[  child:SetWidth(COLUMN)
]==], new = [==[]==] },
  { id = "SC89", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "the rule anchored at the top centre only (its own size, under the bar)", old = [==[  rule:SetPoint("TOPRIGHT", 0, -50)
]==], new = [==[]==] },
  { id = "SC90", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "the state runs to the column's edge, into the gutter's margin", old = [==[  local width = COLUMN - 2 * LABEL_X - statusName:GetStringWidth() - 10]==], new = [==[  local width = COLUMN - LABEL_X - statusName:GetStringWidth() - 10]==] },
  { id = "SC91", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "the status line right under the boxes (no section gap)", old = [==[  statusTop = y - SECTION_GAP]==], new = [==[  statusTop = y]==] },
  { id = "SC92", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "the radios one inset, level with the check boxes", old = [==[  wordsDefault = row(radio("PlayerCodexSettingsWordsDefault", L["Good / Neutral / Bad"], LABEL_X * 2, clickDefault, true),
    LABEL_X * 2, ROW_GAP, RADIO_ROW)]==], new = [==[  wordsDefault = row(radio("PlayerCodexSettingsWordsDefault", L["Good / Neutral / Bad"], LABEL_X * 2, clickDefault, true),
    LABEL_X, ROW_GAP, RADIO_ROW)]==] },
  -- the fakes (spec/helpers/ui.lua, text.lua)
  { id = "SC93", file = "spec/helpers/ui.lua", desc = "fake ScrollFrameTemplate: the bar inside the frame's right edge", old = [==[    bar:SetPoint("TOPLEFT", w, "TOPRIGHT", 6, 2)]==], new = [==[    bar:SetPoint("TOPLEFT", w, "TOPRIGHT", -8, 2)]==] },
  { id = "SC94", file = "spec/helpers/ui.lua", desc = "fake scroll bar: hideIfUnscrollable ignored", old = [==[    if self.hideIfUnscrollable then self:SetShown(self:HasScrollableExtent()) end]==], new = [==[    if false then self:SetShown(self:HasScrollableExtent()) end]==] },
  { id = "SC95", file = "spec/helpers/ui.lua", desc = "fake scroll bar: a visible extent of 1 counts as scrollable", old = [==[    return p > EPSILON and p < 1 - EPSILON]==], new = [==[    return p > EPSILON and p <= 1]==] },
  { id = "SC96", file = "spec/helpers/ui.lua", desc = "fake rect: the scroll child does not move with the scroll", old = [==[      local x, y = l - (sf.horizontalScroll or 0), t + (sf.verticalScroll or 0)]==], new = [==[      local x, y = l - (sf.horizontalScroll or 0), t]==] },
  { id = "SC97", file = "spec/helpers/ui.lua", desc = "fake ScrollFrame: a range below 0 when the child fits", old = [==[  return math.max(0, (c.width or 0) - w), math.max(0, (c.height or 0) - h)]==], new = [==[  return (c.width or 0) - w, (c.height or 0) - h]==] },
  { id = "SC98", file = "spec/helpers/ui.lua", desc = "fake ScrollFrame: OnScrollRangeChanged without a change", old = [==[  if x == sf.xrange and y == sf.yrange then return end
]==], new = [==[]==] },
  { id = "SC99", file = "spec/helpers/ui.lua", desc = "fake ScrollFrameTemplate: a wheel notch is 60 units", old = [==[    w.panExtent = 30]==], new = [==[    w.panExtent = 60]==] },
  { id = "SC100", file = "spec/helpers/ui.lua", desc = "fake ScrollFrameTemplate: the wheel scrolls the wrong way", old = [==[    w.scripts.OnMouseWheel = function(_, value) bar:ScrollStepInDirection(-value) end]==], new = [==[    w.scripts.OnMouseWheel = function(_, value) bar:ScrollStepInDirection(value) end]==] },
  { id = "SC101", file = "spec/helpers/ui.lua", desc = "fake UIRadioButtonTemplate: the label 2 inside the button (the check box's offset)", old = [==[    w.text:SetPoint("LEFT", w, "RIGHT", 5, 0)]==], new = [==[    w.text:SetPoint("LEFT", w, "RIGHT", -2, 0)]==] },
  { id = "SC102", file = "spec/helpers/ui.lua", desc = "fake UIRadioButtonTemplate: a .Text alias it does not have", old = [==[    w.text = w:CreateFontString(w.name and (w.name .. "Text"), "BACKGROUND", "GameFontNormalSmall")]==], new = [==[    w.text = w:CreateFontString(w.name and (w.name .. "Text"), "BACKGROUND", "GameFontNormalSmall")
    w.Text = w.text]==] },
  { id = "SC103", file = "spec/helpers/ui.lua", desc = "fake InputBoxTemplate: the highlight stays after the focus goes", old = [==[    w.scripts.OnEditFocusLost = function(self) self:HighlightText(0, 0) end]==], new = [==[    w.scripts.OnEditFocusLost = function() end]==] },
  { id = "SC104", file = "spec/helpers/ui.lua", desc = "fake InputBoxTemplate: Tab ignores Shift", old = [==[      if self.previousEditBox and fake.globals.IsShiftKeyDown() then]==], new = [==[      if false then]==] },
  { id = "SC105", file = "spec/helpers/ui.lua", desc = "fake InputBoxTemplate: the border starts at the box's left edge", old = [==[    w.Left:SetPoint("LEFT", -5, 0)]==], new = [==[    w.Left:SetPoint("LEFT", 0, 0)]==] },
  { id = "SC106", file = "spec/helpers/ui.lua", desc = "fake click: a disabled or hidden edit box takes the focus", old = [==[    if w.enabled == false or not w:IsVisible() then return end
    -- a click in an edit box]==], new = [==[    if w.kind == "EditBox" then return w:SetFocus() end
    if w.enabled == false or not w:IsVisible() then return end
    -- a click in an edit box]==] },
  { id = "SC107", file = "spec/helpers/ui.lua", desc = "fake Escape: the Settings panel never closes", old = [==[    if fake.settings.panel:IsShown() then
      fake.settings.close()]==], new = [==[    if false then
      fake.settings.close()]==] },
  { id = "SC108", file = "spec/helpers/ui.lua", desc = "fake EditBox: autoFocus off by default", old = [==[function W:IsAutoFocus() return self.autoFocus ~= false end]==], new = [==[function W:IsAutoFocus() return self.autoFocus == true end]==] },
  { id = "SC109", file = "spec/helpers/ui.lua", desc = "fake HighlightText: nothing selected by default", old = [==[function W:HighlightText(start, stop) self.highlightRange = { start or 0, stop or -1 } end]==], new = [==[function W:HighlightText(start, stop) self.highlightRange = { start or 0, stop or 0 } end]==] },
  { id = "SC110", file = "spec/helpers/text.lua", desc = "text model: ChatFontNormal 14 in koKR too", old = [==[  ChatFontNormal = heights(14, 13, 14, 14),]==], new = [==[  ChatFontNormal = heights(14, 14, 14, 14),]==] },
  { id = "SC111", file = "spec/helpers/ui.lua", desc = "fake SetHitRectInsets: not kept", old = [==[function W:SetHitRectInsets(l, r, t, b) self.hitRect = { l, r, t, b } end]==], new = [==[function W:SetHitRectInsets() end]==] },
  -- strings and docs
  { id = "SC112", file = "PlayerCodex/Locales/deDE.lua", desc = "deDE: Show word left in English", old = [==[  ["Show word"] = "Wort anzeigen",]==], new = [==[  ["Show word"] = "Show word",]==] },
  { id = "SC113", file = "PlayerCodex/Locales/zhCN.lua", desc = "zhCN: no How ratings look", old = [==[  ["How ratings look"] = "评价的显示方式",
]==], new = [==[]==] },
  { id = "SC114", file = "PlayerCodex/Locales/frFR.lua", desc = "frFR: an exclamation mark in a reason", old = [==[  ["At least one of icon or word stays on."] = "L’icône ou le mot reste toujours affiché.",]==], new = [==[  ["At least one of icon or word stays on."] = "L’icône ou le mot reste toujours affiché !",]==] },
  { id = "SC115", file = "PlayerCodex/Locales/ruRU.lua", desc = "ruRU: the 0.1 chat toggle key kept", old = [==[  ["Show ratings in chat"] = "Показывать оценки в чате",]==], new = [==[  ["Show ratings in chat"] = "Показывать оценки в чате",
  ["Show status icons in chat"] = "Показывать значки статуса в чате",]==] },
  { id = "SC116", file = "DESIGN.md", desc = "DESIGN: a fixed string the code does not have", old = [==["How ratings look", "Show icon", "Show word",]==], new = [==["How ratings look", "Show icon", "Show words",]==] },
  { id = "SC117", file = "README.md", desc = "README: the Group Finder toggle off by default", old = [==[- **Show notes in the Group Finder**: on by default.]==], new = [==[- **Show notes in the Group Finder**: off by default.]==] },
  { id = "SC118", file = "README.md", desc = "README: Show icon not named", old = [==[- **Show icon**: on by default.
]==], new = [==[]==] },
  -- TASK-026 executor probes PR01, PR02, PR04, PR13, promoted once a spec pinned each.
  { id = "SC119", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "tip: the reason tooltip anchored left of the control", old = [==[    GameTooltip:SetOwner(control, "ANCHOR_RIGHT")]==], new = [==[    GameTooltip:SetOwner(control, "ANCHOR_LEFT")]==] },
  { id = "SC120", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "a word box's OnLeave leaves its reason tooltip up", old = [==[    box:SetScript("OnLeave", Guard.Safe(function() untip(box) end))]==], new = [==[    box:SetScript("OnLeave", Guard.Safe(function() end))]==] },
  { id = "SC121", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "save: an unreadable box text is saved anyway, wiping the stored word", old = [==[  if text == nil then return end
  local words]==], new = [==[  local words]==] },
  { id = "SC122", file = "spec/helpers/ui.lua", desc = "fake scroll bar: SetScrollPercentage not clamped to 0..1", old = [==[    self.scrollPercentage = saturate(p)]==], new = [==[    self.scrollPercentage = p]==] },
  { id = "SC123", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "show: the stored-word comparison reads the box's text raw (GetText, not the vetted boxText)", old = [==[  if boxText(box) ~= word then box:SetText(word) end]==], new = [==[  if box:GetText() ~= word then box:SetText(word) end]==] },
  { id = "SC124", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "paintBox: the placeholder reads the box's text raw", old = [==[  hint:SetShown(boxText(box) == "")
  setReason(box, why)]==], new = [==[  hint:SetShown(box:GetText() == "")
  setReason(box, why)]==] },
  { id = "SC125", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "boxText: a text that is not a string is handed on (a number would wipe the stored word)", old = [==[  if not Guard.CanRead(text) or type(text) ~= "string" then return nil end]==], new = [==[  if not Guard.CanRead(text) then return nil end]==] },
  { id = "SC126", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "paintControls: the word boxes also need Show icon (disabled, no reason, in word-only mode)", old = [==[    paintBox(status, word and custom, why)]==], new = [==[    paintBox(status, word and custom and icon, why)]==] },
  { id = "SC127", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "paintControls: My own words also needs Show icon (disabled in word-only mode)", old = [==[  paintCheck(wordsCustom, custom, word, off)]==], new = [==[  paintCheck(wordsCustom, custom, word and icon, off)]==] },
  { id = "SC128", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "relayout: the import block's height over-counts in every non-English locale (the heading gap)", old = [==[  local rowTop = heading:GetStringHeight() + 4 + about:GetStringHeight() + 10]==], new = [==[  local rowTop = heading:GetStringHeight() + (L["Import"] ~= "Import" and 64 or 4) + about:GetStringHeight() + 10]==] },
  { id = "SC129", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "save: an emptied box is not saved (the old word stays stored)", old = [==[  if text == nil then return end]==], new = [==[  if text == nil or text == "" then return end]==] },
  -- TASK-028: Retail Premade Groups and applicants (RP).
  { id = "RP01", file = "PlayerCodex/Integrations/GroupFinder/GroupFinder.lua", desc = "vetted: the type is asked before Guard.CanRead", old = [==[  if not Guard.CanRead(v) or type(v) ~= kind then return nil end]==], new = [==[  if type(v) ~= kind or not Guard.CanRead(v) then return nil end]==] },
  { id = "RP02", file = "PlayerCodex/Integrations/GroupFinder/GroupFinder.lua", desc = "vetted: a secret of the right kind passes (LFG-005)", old = [==[  if not Guard.CanRead(v) or type(v) ~= kind then return nil end]==], new = [==[  if type(v) ~= kind then return nil end]==] },
  { id = "RP03", file = "PlayerCodex/Integrations/GroupFinder/Retail.lua", desc = "yes: a boolean is compared unvetted", old = [==[  return Guard.CanRead(v) and v == true]==], new = [==[  return v == true]==] },
  { id = "RP04", file = "PlayerCodex/Integrations/GroupFinder/Retail.lua", desc = "hideAll: the title slots stay (LFG-003)", old = "  for _, s in pairs(rows) do MarkerSlot.Hide(s) end\n", new = [==[]==] },
  { id = "RP05", file = "PlayerCodex/Integrations/GroupFinder/Retail.lua", desc = "hideAll: the applicant slots stay (LFG-003)", old = "  for _, s in pairs(applicants) do MarkerSlot.Hide(s) end\n", new = [==[]==] },
  { id = "RP06", file = "PlayerCodex/Integrations/GroupFinder/Retail.lua", desc = "hide: a shown slot is never hidden (LFG-008)", old = [==[  if s then ns.MarkerSlot.Hide(s) end]==], new = [==[  if false then ns.MarkerSlot.Hide(s) end]==] },
  { id = "RP07", file = "PlayerCodex/Integrations/GroupFinder/Retail.lua", desc = "slotFor: a new slot on every update", old = "  if s == nil then\n    s = ns.MarkerSlot.New(frame)", new = "  if true then\n    s = ns.MarkerSlot.New(frame)" },
  { id = "RP08", file = "PlayerCodex/Integrations/GroupFinder/Retail.lua", desc = "fill: the word's budget is worked out for an icon of no size (re-anchored: the budget rule is shared now, GR59)", old = [==[GroupFinder.WordBudget(GroupFinder.BUDGET * room, ICON)]==], new = [==[GroupFinder.WordBudget(GroupFinder.BUDGET * room, 0)]==] },
  { id = "RP09", file = "PlayerCodex/Integrations/GroupFinder/Retail.lua", desc = "fill: the slot gets the whole room, not 40% (LFG-010)", old = [==[GroupFinder.WordBudget(GroupFinder.BUDGET * room, ICON)]==], new = [==[GroupFinder.WordBudget(room, ICON)]==] },
  { id = "RP10", file = "PlayerCodex/Integrations/GroupFinder/Retail.lua", desc = "slot icons at 16, not Icons.SIZES.tooltip (13)", old = [==[local ICON = Icons.SIZES.tooltip]==], new = [==[local ICON = Icons.SIZES.row]==] },
  { id = "RP11", file = "PlayerCodex/Integrations/GroupFinder/Retail.lua", desc = "titleGeometry: an application's room is 176", old = [==[room = listed and TITLE_ROOM or APPLIED_ROOM }]==], new = [==[room = TITLE_ROOM }]==] },
  { id = "RP12", file = "PlayerCodex/Integrations/GroupFinder/Retail.lua", desc = "titleGeometry: the voice icon is ignored", old = "  if voiced then g.after, g.y, g.room = voice, VOICE_Y, g.room - VOICE_ROOM end\n", new = [==[]==] },
  { id = "RP13", file = "PlayerCodex/Integrations/GroupFinder/Retail.lua", desc = "titleGeometry: voice takes nothing from the room", old = [==[g.room = voice, VOICE_Y, g.room - VOICE_ROOM end]==], new = [==[g.room = voice, VOICE_Y, g.room end]==] },
  { id = "RP14", file = "PlayerCodex/Integrations/GroupFinder/Retail.lua", desc = "titleGeometry: the slot under the voice icon's line", old = [==[local VOICE_Y = 1]==], new = [==[local VOICE_Y = 0]==] },
  { id = "RP15", file = "PlayerCodex/Integrations/GroupFinder/Retail.lua", desc = "titleGeometry: the slot under the voice icon (it follows the title)", old = [==[then g.after, g.y, g.room = voice, VOICE_Y,]==], new = [==[then g.after, g.y, g.room = name, VOICE_Y,]==] },
  { id = "RP16", file = "PlayerCodex/Integrations/GroupFinder/Retail.lua", desc = "drawRow: the row is not vetted", old = "  if vetted(row, \"table\") == nil then return end\n  local list", new = [==[  local list]==] },
  { id = "RP17", file = "PlayerCodex/Integrations/GroupFinder/Retail.lua", desc = "drawRow: the leader is skipped (LFG-022)", old = [==[  local worst = GroupFinder.Worst(list, false)]==], new = [==[  local worst = GroupFinder.Worst(list, true)]==] },
  { id = "RP18", file = "PlayerCodex/Integrations/GroupFinder/Retail.lua", desc = "drawRow: the slot is not anchored", old = "  s.tex:SetPoint(\"LEFT\", g.after, \"RIGHT\", NAME_GAP, g.y)\n", new = [==[]==] },
  { id = "RP19", file = "PlayerCodex/Integrations/GroupFinder/Retail.lua", desc = "drawRow: the slot touches the title", old = [==[  s.tex:SetPoint("LEFT", g.after, "RIGHT", NAME_GAP, g.y)]==], new = [==[  s.tex:SetPoint("LEFT", g.after, "RIGHT", 0, g.y)]==] },
  { id = "RP20", file = "PlayerCodex/Integrations/GroupFinder/Retail.lua", desc = "drawRow: FitName counts no gap (title + slot past the cap)", old = [==[  if GroupFinder.FitName(g.name, width + NAME_GAP, g.room) == nil then]==], new = [==[  if GroupFinder.FitName(g.name, width, g.room) == nil then]==] },
  { id = "RP21", file = "PlayerCodex/Integrations/GroupFinder/Retail.lua", desc = "drawRow: an unreadable title width keeps the slot", old = [==[  if GroupFinder.FitName(g.name, width + NAME_GAP, g.room) == nil then ns.MarkerSlot.Hide(s) end]==], new = [==[  GroupFinder.FitName(g.name, width + NAME_GAP, g.room)]==] },
  { id = "RP22", file = "PlayerCodex/Integrations/GroupFinder/Retail.lua", desc = "TITLE_ROOM 186: the slot past Blizzard's cap", old = [==[local TITLE_ROOM, APPLIED_ROOM, VOICE_ROOM = 176, 165, 22]==], new = [==[local TITLE_ROOM, APPLIED_ROOM, VOICE_ROOM = 186, 165, 22]==] },
  { id = "RP23", file = "PlayerCodex/Integrations/GroupFinder/Retail.lua", desc = "addList: the tooltip is not vetted", old = "  local tip = vetted(tooltip, \"table\")\n  if tip == nil then return end\n", new = "  local tip = tooltip\n" },
  { id = "RP24", file = "PlayerCodex/Integrations/GroupFinder/Retail.lua", desc = "addList: a listing with nobody noted gets the list's header", old = "  if #list == 0 then return end\n  ns.NoteTooltip.AddGap(tip)", new = [==[  ns.NoteTooltip.AddGap(tip)]==] },
  { id = "RP25", file = "PlayerCodex/Integrations/GroupFinder/Retail.lua", desc = "addList: no gap before our lines (LFG-023)", old = "  ns.NoteTooltip.AddGap(tip)\n", new = [==[]==] },
  { id = "RP26", file = "PlayerCodex/Integrations/GroupFinder/Retail.lua", desc = "addList: no Show after our lines (LFG-023)", old = "  GroupFinder.FillTooltip(tip, list, total)\n  tip:Show()", new = [==[  GroupFinder.FillTooltip(tip, list, total)]==] },
  { id = "RP27", file = "PlayerCodex/Integrations/GroupFinder/Retail.lua", desc = "noteFor: the applicant ID and member index are not vetted", old = [==[  local id, index = vetted(appID, "number"), vetted(memberIdx, "number")]==], new = [==[  local id, index = appID, memberIdx]==] },
  { id = "RP28", file = "PlayerCodex/Integrations/GroupFinder/Retail.lua", desc = "noteFor: a first name alone keys a note (LFG-006)", old = [==[  if key == nil or not full then return nil end]==], new = [==[  if key == nil then return nil end]==] },
  { id = "RP29", file = "PlayerCodex/Integrations/GroupFinder/Retail.lua", desc = "applicantGeometry: the friend icon is ignored", old = [==[  for _, icon in ipairs({ leaver, friend }) do]==], new = [==[  for _, icon in ipairs({ leaver }) do]==] },
  { id = "RP30", file = "PlayerCodex/Integrations/GroupFinder/Retail.lua", desc = "applicantGeometry: the leaver icon wins over the friend icon", old = [==[  for _, icon in ipairs({ leaver, friend }) do]==], new = [==[  for _, icon in ipairs({ friend, leaver }) do]==] },
  { id = "RP31", file = "PlayerCodex/Integrations/GroupFinder/Retail.lua", desc = "applicantGeometry: the icons' widths are not taken from the room", old = [==[g.rel, g.point, g.x, g.start = icon, "RIGHT", 0, g.start + w]==], new = [==[g.rel, g.point, g.x, g.start = icon, "RIGHT", 0, g.start]==] },
  { id = "RP32", file = "PlayerCodex/Integrations/GroupFinder/Retail.lua", desc = "applicantGeometry: an unreadable icon width counts as 0", old = [==[      if w == nil then return nil end]==], new = [==[      w = w or 0]==] },
  { id = "RP33", file = "PlayerCodex/Integrations/GroupFinder/Retail.lua", desc = "applicantGeometry: the room runs to the role icons at 104", old = [==[local NAME_X, NAME_RIGHT = 7, 95]==], new = [==[local NAME_X, NAME_RIGHT = 7, 104]==] },
  { id = "RP34", file = "PlayerCodex/Integrations/GroupFinder/Retail.lua", desc = "applicantGeometry: the name starts at x 0", old = [==[local NAME_X, NAME_RIGHT = 7, 95]==], new = [==[local NAME_X, NAME_RIGHT = 0, 95]==] },
  { id = "RP35", file = "PlayerCodex/Integrations/GroupFinder/Retail.lua", desc = "drawApplicant: the name is not shifted (LFG-024)", old = "  g.name:SetPoint(\"LEFT\", g.rel, g.point, g.x + width + NAME_GAP, 0)\n", new = [==[]==] },
  { id = "RP36", file = "PlayerCodex/Integrations/GroupFinder/Retail.lua", desc = "drawApplicant: the shift is added to the current offset (twice moves twice)", old = [==[  g.name:SetPoint("LEFT", g.rel, g.point, g.x + width + NAME_GAP, 0)]==], new = [==[  g.name:SetPoint("LEFT", g.rel, g.point, select(4, g.name:GetPoint(1)) + width + NAME_GAP, 0)]==] },
  { id = "RP37", file = "PlayerCodex/Integrations/GroupFinder/Retail.lua", desc = "drawApplicant: the slot is not anchored", old = "  s.tex:SetPoint(\"LEFT\", g.rel, g.point, g.x, 0)\n", new = [==[]==] },
  { id = "RP38", file = "PlayerCodex/Integrations/GroupFinder/GroupFinder.lua", desc = "NAME_GAP 0: slot and name touch (re-anchored on the shared constant, which Forever uses too)", old = [==[GroupFinder.NAME_GAP = 4]==], new = [==[GroupFinder.NAME_GAP = 0]==] },
  { id = "RP39", file = "PlayerCodex/Integrations/GroupFinder/Retail.lua", desc = "drawApplicant: OnEnter hooked on every update", old = [==[  if not entered[member] then]==], new = [==[  if true then]==] },
  { id = "RP40", file = "PlayerCodex/Integrations/GroupFinder/Retail.lua", desc = "drawApplicant: OnEnter never hooked (LFG-025)", old = "    member:HookScript(\"OnEnter\", enterHook)\n", new = [==[]==] },
  { id = "RP41", file = "PlayerCodex/Integrations/GroupFinder/Retail.lua", desc = "drawApplicant: the hooked frame is not recorded", old = "    entered[member] = true\n", new = [==[]==] },
  { id = "RP42", file = "PlayerCodex/Integrations/GroupFinder/Retail.lua", desc = "drawApplicant: the member frame is not vetted", old = "  if vetted(member, \"table\") == nil then return end\n  if not entered[member] then", new = [==[  if not entered[member] then]==] },
  { id = "RP43", file = "PlayerCodex/Integrations/GroupFinder/Retail.lua", desc = "drawApplicant: a refresh under the cursor drops the block", old = "  if focused(member) then addNote(member, note) end\n", new = [==[]==] },
  { id = "RP44", file = "PlayerCodex/Integrations/GroupFinder/Retail.lua", desc = "drawApplicant: every update adds a block (a role icon's tooltip gets two)", old = [==[  if focused(member) then addNote(member, note) end]==], new = [==[  addNote(member, note)]==] },
  { id = "RP45", file = "PlayerCodex/Integrations/GroupFinder/Retail.lua", desc = "focused: a focus is compared unvetted", old = [==[    if Guard.CanRead(f) and f == member then return true end]==], new = [==[    if f == member then return true end]==] },
  { id = "RP46", file = "PlayerCodex/Integrations/GroupFinder/Retail.lua", desc = "focused: any frame under the cursor counts", old = [==[    if Guard.CanRead(f) and f == member then return true end]==], new = [==[    if Guard.CanRead(f) and f ~= nil then return true end]==] },
  { id = "RP47", file = "PlayerCodex/Integrations/GroupFinder/Retail.lua", desc = "addNote: the owner and shown state are not checked", old = "  if not (yes(tip:IsOwned(member)) and yes(tip:IsShown())) then return end\n", new = [==[]==] },
  { id = "RP48", file = "PlayerCodex/Integrations/GroupFinder/Retail.lua", desc = "addNote: a hidden tooltip still gets the block", old = [==[  if not (yes(tip:IsOwned(member)) and yes(tip:IsShown())) then return end]==], new = [==[  if not yes(tip:IsOwned(member)) then return end]==] },
  { id = "RP49", file = "PlayerCodex/Integrations/GroupFinder/Retail.lua", desc = "addNote: no Show after the block", old = "  ns.NoteTooltip.AddNoteBlock(tip, note, NOTE_LINES, NOTE_COLUMNS)\n  tip:Show()", new = [==[  ns.NoteTooltip.AddNoteBlock(tip, note, NOTE_LINES, NOTE_COLUMNS)]==] },
  { id = "RP50", file = "PlayerCodex/Integrations/GroupFinder/Retail.lua", desc = "the note block's comment cut to 3 lines", old = [==[local NOTE_LINES, NOTE_COLUMNS = 4, 34]==], new = [==[local NOTE_LINES, NOTE_COLUMNS = 3, 34]==] },
  { id = "RP51", file = "PlayerCodex/Integrations/GroupFinder/Retail.lua", desc = "enterHook: the member frame is not vetted", old = "  if vetted(member, \"table\") == nil then return end\n  local parent", new = [==[  local parent]==] },
  { id = "RP52", file = "PlayerCodex/Integrations/GroupFinder/Retail.lua", desc = "enterHook: applicant ID and member index swapped", old = [==[noteFor(parent.applicantID, member.memberIdx)]==], new = [==[noteFor(member.memberIdx, parent.applicantID)]==] },
  { id = "RP53", file = "PlayerCodex/Integrations/GroupFinder/Retail.lua", desc = "rowHook: the lock check moved below the first read (SAFE-009)", old = "  if GroupFinder.Paused() then return hideAll() end\n  drawRow(row)", new = "  drawRow(row)\n  if GroupFinder.Paused() then return hideAll() end" },
  { id = "RP54", file = "PlayerCodex/Integrations/GroupFinder/Retail.lua", desc = "tipHook: the lock check moved below the first read (SAFE-009)", old = "  if GroupFinder.Paused() then return hideAll() end\n  addList(tooltip, resultID)", new = "  addList(tooltip, resultID)\n  if GroupFinder.Paused() then return hideAll() end" },
  { id = "RP55", file = "PlayerCodex/Integrations/GroupFinder/Retail.lua", desc = "applicantHook: the lock check moved below the first read (SAFE-009)", old = "  if GroupFinder.Paused() then return hideAll() end\n  drawApplicant(member, appID, memberIdx)", new = "  drawApplicant(member, appID, memberIdx)\n  if GroupFinder.Paused() then return hideAll() end" },
  { id = "RP56", file = "PlayerCodex/Integrations/GroupFinder/Retail.lua", desc = "enterHook: the lock check moved below the first read (SAFE-009)", old = "  if GroupFinder.Paused() then return hideAll() end\n  if vetted(member, \"table\") == nil then return end\n  local parent", new = "  if vetted(member, \"table\") == nil then return end\n  if GroupFinder.Paused() then return hideAll() end\n  local parent" },
  { id = "RP57", file = "PlayerCodex/Integrations/GroupFinder/Retail.lua", desc = "rowHook: paused, it returns with our slots shown (LFG-003)", old = "  if GroupFinder.Paused() then return hideAll() end\n  drawRow(row)", new = "  if GroupFinder.Paused() then return end\n  drawRow(row)" },
  { id = "RP58", file = "PlayerCodex/Integrations/GroupFinder/Retail.lua", desc = "tipHook: paused, it returns with our slots shown", old = "  if GroupFinder.Paused() then return hideAll() end\n  addList(tooltip, resultID)", new = "  if GroupFinder.Paused() then return end\n  addList(tooltip, resultID)" },
  { id = "RP59", file = "PlayerCodex/Integrations/GroupFinder/Retail.lua", desc = "applicantHook: paused, it returns with our slots shown", old = "  if GroupFinder.Paused() then return hideAll() end\n  drawApplicant(member, appID, memberIdx)", new = "  if GroupFinder.Paused() then return end\n  drawApplicant(member, appID, memberIdx)" },
  { id = "RP60", file = "PlayerCodex/Integrations/GroupFinder/Retail.lua", desc = "enterHook: paused, it returns with our slots shown", old = "  if GroupFinder.Paused() then return hideAll() end\n  if vetted(member, \"table\") == nil then return end\n  local parent", new = "  if GroupFinder.Paused() then return end\n  if vetted(member, \"table\") == nil then return end\n  local parent" },
  { id = "RP61", file = "PlayerCodex/Integrations/GroupFinder/Retail.lua", desc = "activate: hooks without the row update", old = "  if type(LFGListSearchEntry_Update) ~= \"function\" then return false, \"LFGListSearchEntry_Update\" end\n", new = [==[]==] },
  { id = "RP62", file = "PlayerCodex/Integrations/GroupFinder/Retail.lua", desc = "activate: hooks without the tooltip function", old = "  if type(LFGListUtil_SetSearchEntryTooltip) ~= \"function\" then return false, \"LFGListUtil_SetSearchEntryTooltip\" end\n", new = [==[]==] },
  { id = "RP63", file = "PlayerCodex/Integrations/GroupFinder/Retail.lua", desc = "activate: hooks without the applicant update", old = [==[  if type(LFGListApplicationViewer_UpdateApplicantMember) ~= "function" then]==], new = [==[  if false then]==] },
  { id = "RP64", file = "PlayerCodex/Integrations/GroupFinder/Retail.lua", desc = "activate: the tooltip function gets the row hook", old = [==[  hooksecurefunc("LFGListUtil_SetSearchEntryTooltip", tipHook)]==], new = [==[  hooksecurefunc("LFGListUtil_SetSearchEntryTooltip", rowHook)]==] },
  { id = "RP65", file = "PlayerCodex/Integrations/GroupFinder/Retail.lua", desc = "activate: the applicant update gets the row hook", old = [==[  hooksecurefunc("LFGListApplicationViewer_UpdateApplicantMember", applicantHook)]==], new = [==[  hooksecurefunc("LFGListApplicationViewer_UpdateApplicantMember", rowHook)]==] },
  { id = "RP66", file = "PlayerCodex/Integrations/GroupFinder/Retail.lua", desc = "activate: reports itself off", old = "  return true\nend\n\nns.Init", new = "  return false\nend\n\nns.Init" },
  { id = "RP67", file = "PlayerCodex/Integrations/GroupFinder/Retail.lua", desc = "watches VanillaStyle (Forever's) instead", old = [==[  ns.Compat.Watch("GroupFinder Retail", "Blizzard_GroupFinder", activate)]==], new = [==[  ns.Compat.Watch("GroupFinder Retail", "Blizzard_GroupFinder_VanillaStyle", activate)]==] },
  { id = "RP68", file = "PlayerCodex/Integrations/GroupFinder/Retail.lua", desc = "activates at file load, not through Init (LFG-002)", old = "ns.Init.Register(\"GroupFinderRetail\", function()\n  ns.Compat.Watch(\"GroupFinder Retail\", \"Blizzard_GroupFinder\", activate)\nend)", new = [==[ns.Compat.Watch("GroupFinder Retail", "Blizzard_GroupFinder", activate)]==] },
  { id = "RP69", file = "PlayerCodex/PlayerCodex_Mainline.toc", desc = "Retail.lua is not in the TOC", old = "Integrations\\GroupFinder\\Retail.lua\n", new = [==[]==] },
  { id = "RP70", file = "spec/helpers/lfg_retail.lua", desc = "fake: an application's cap is 176", old = [==[    local cap = isApplication and 165 or 176]==], new = [==[    local cap = 176]==] },
  { id = "RP71", file = "spec/helpers/lfg_retail.lua", desc = "fake: voice takes nothing from the cap", old = "    if r.voice then cap = cap - 22 end\n", new = [==[]==] },
  { id = "RP72", file = "spec/helpers/lfg_retail.lua", desc = "fake: the title's width is not reset", old = "    self.Name:SetWidth(0)\n    self.Name:SetText(r.name)", new = [==[    self.Name:SetText(r.name)]==] },
  { id = "RP73", file = "spec/helpers/lfg_retail.lua", desc = "fake: the update re-anchors the title", old = "    self.Name:SetWidth(0)\n    self.Name:SetText(r.name)", new = "    self.Name:SetWidth(0)\n    self.Name:SetPoint(\"TOPLEFT\", self, \"TOPLEFT\", 10, -6)\n    self.Name:SetText(r.name)" },
  { id = "RP74", file = "spec/helpers/lfg_retail.lua", desc = "fake: DataDisplay stays shown for an application", old = "    self.DataDisplay:SetShown(not isApplication)\n", new = [==[]==] },
  { id = "RP75", file = "spec/helpers/lfg_retail.lua", desc = "fake: an update under the cursor does not end in OnEnter", old = "        env.LFGListSearchEntry_OnEnter(self)\n", new = [==[]==] },
  { id = "RP76", file = "spec/helpers/lfg_retail.lua", desc = "fake: OnEnter calls the tooltip function it saw at load", old = [==[    env.LFGListUtil_SetSearchEntryTooltip(env.GameTooltip, self.resultID)]==], new = [==[    setTooltip(env.GameTooltip, self.resultID)]==] },
  { id = "RP77", file = "spec/helpers/lfg_retail.lua", desc = "fake: the search tooltip is not shown at its end", old = "    tooltip:AddLine((\"Members: %d (0/0/%d)\"):format(r.numMembers, r.numMembers))\n    tooltip:Show()", new = [==[    tooltip:AddLine(("Members: %d (0/0/%d)"):format(r.numMembers, r.numMembers))]==] },
  { id = "RP78", file = "spec/helpers/lfg_retail.lua", desc = "fake: a leaver's name stays at x 7", old = "      member.Name:SetPoint(\"LEFT\", member.LeaverIcon, \"RIGHT\")\n    elseif friend then", new = "      member.Name:SetPoint(\"LEFT\", 7, 0)\n    elseif friend then" },
  { id = "RP79", file = "spec/helpers/lfg_retail.lua", desc = "fake: a friend icon alone stays after the hidden leaver icon", old = "      member.FriendIcon:SetPoint(\"LEFT\", 7, 0)\n", new = [==[]==] },
  { id = "RP80", file = "spec/helpers/lfg_retail.lua", desc = "fake: a member update under the cursor does not end in OnEnter", old = "        env.LFGListApplicantMember_OnEnter(member)\n", new = [==[]==] },
  { id = "RP81", file = "spec/helpers/lfg_retail.lua", desc = "fake: the applicant's realm is shown", old = [==[      local short = m.name:gsub("%-.*$", "")]==], new = [==[      local short = m.name]==] },
  { id = "RP82", file = "spec/helpers/lfg_retail.lua", desc = "fake: later members are not indented", old = [==[      member.Name:SetText(memberIdx > 1 and "  " .. short or short)]==], new = [==[      member.Name:SetText(short)]==] },
  { id = "RP83", file = "spec/helpers/lfg_retail.lua", desc = "fake: the member's OnEnter fills without a listing", old = "    if not F.entry then return end\n", new = [==[]==] },
  { id = "RP84", file = "spec/helpers/lfg_retail.lua", desc = "fake: a secret argument is accepted", old = "        if secret.is((select(i, ...))) then error(\"C_LFGList.\" .. name .. \": secret argument from tainted code\", 2) end\n", new = [==[]==] },
  { id = "RP85", file = "spec/helpers/lfg_retail.lua", desc = "fake: Blizzard's own reads are counted as the addon's", old = "    local r = result(self.resultID)\n    if not r then return end\n    local isApplication", new = "    local r = env.C_LFGList.GetSearchResultInfo(self.resultID) and result(self.resultID)\n    if not r then return end\n    local isApplication" },
  { id = "RP86", file = "spec/helpers/lfg_retail.lua", desc = "fake: the role icons at 100", old = [==[      if r == 1 then b:SetPoint("LEFT", 104, 0)]==], new = [==[      if r == 1 then b:SetPoint("LEFT", 100, 0)]==] },
  { id = "RP87", file = "spec/helpers/lfg_retail.lua", desc = "fake: the applicant name has no right anchor", old = "    name:SetPoint(\"RIGHT\", m, \"LEFT\", 95, 0)\n", new = [==[]==] },
  { id = "RP88", file = "spec/helpers/lfg_retail.lua", desc = "fake: loading fires no ADDON_LOADED", old = "    fake.fire(\"ADDON_LOADED\", M.ADDON, false)\n", new = [==[]==] },
  { id = "RP89", file = "spec/helpers/lfg_retail.lua", desc = "fake: a width-0 title reports width 0", old = "    function fs:GetWidth()\n      if (self.width or 0) > 0 then return self.width end\n      return self:GetStringWidth()\n    end\n", new = [==[]==] },
  { id = "RP90", file = "spec/helpers/ui.lua", desc = "GetMouseFoci: the frame under the cursor is never listed (re-anchored on the list walk)", old = "    if fake.mouseFocus then out[#out + 1] = fake.mouseFocus end\n", new = [==[]==] },
  { id = "RP91", file = "PlayerCodex/UI/NoteTooltip.lua", desc = "AddNoteBlock: the icon's columns kept with the icon off (a fitting word cut)", old = [==[NoteTooltip.WordRoom(source, Marker.ShowIcon() and ICON_COLUMNS or 0)]==], new = [==[NoteTooltip.WordRoom(source, ICON_COLUMNS)]==] },
  { id = "RP92", file = "PlayerCodex/Integrations/GroupFinder/Retail.lua", desc = "drawRow: the title re-anchored where it already is (the anchor touched; no rect moves)", old = "  local s = slotFor(rows, row)\n", new = "  local s = slotFor(rows, row)\n  g.name:SetPoint(\"TOPLEFT\", row, \"TOPLEFT\", 10, -6)\n" },
  { id = "RP93", file = "PlayerCodex/Integrations/GroupFinder/Retail.lua", desc = "drawRow: the line under the title re-anchored where it already is (no rect moves)", old = "  local s = slotFor(rows, row)\n", new = "  local s = slotFor(rows, row)\n  row.ActivityName:SetPoint(\"TOPLEFT\", g.name, \"BOTTOMLEFT\", 0, 0)\n" },
  { id = "RP94", file = "PlayerCodex/Integrations/GroupFinder/Retail.lua", desc = "titleGeometry: an unreadable shown state is read as hidden (the slot on the voice icon)", old = "  if listed == nil or voiced == nil then return nil end\n", new = [==[]==] },
  { id = "RP95", file = "PlayerCodex/Integrations/GroupFinder/Retail.lua", desc = "titleGeometry: the shown states are not vetted (a secret is truthy)", old = [==[  local listed, voiced = vetted(data:IsShown(), "boolean"), vetted(voice:IsShown(), "boolean")]==], new = [==[  local listed, voiced = data:IsShown(), voice:IsShown()]==] },
  { id = "RP96", file = "PlayerCodex/Integrations/GroupFinder/Retail.lua", desc = "applicantGeometry: an unreadable icon state is read as hidden (the slot on the icon)", old = "    if on == nil then return nil end\n", new = [==[]==] },
  { id = "RP97", file = "PlayerCodex/Integrations/GroupFinder/Retail.lua", desc = "applicantGeometry: an icon's shown state is not vetted (a secret is truthy)", old = [==[    local on = vetted(icon:IsShown(), "boolean")]==], new = [==[    local on = icon:IsShown()]==] },
  { id = "RP98", file = "PlayerCodex/Integrations/GroupFinder/Retail.lua", desc = "addNote: a tooltip another frame owns gets the block (Blizzard's OnEnter returned at once)", old = [==[  if not (yes(tip:IsOwned(member)) and yes(tip:IsShown())) then return end]==], new = [==[  if not yes(tip:IsShown()) then return end]==] },
  { id = "RP99", file = "PlayerCodex/Integrations/GroupFinder/Retail.lua", desc = "focused: GetMouseFoci's result is not vetted", old = [==[  local foci = vetted(GetMouseFoci(), "table")]==], new = [==[  local foci = GetMouseFoci()]==] },
  { id = "RP100", file = "PlayerCodex/Integrations/GroupFinder/Retail.lua", desc = "enterHook: the member's parent is not vetted", old = [==[  local parent = vetted(member:GetParent(), "table")]==], new = [==[  local parent = member:GetParent()]==] },
  { id = "RP101", file = "PlayerCodex/Integrations/GroupFinder/Retail.lua", desc = "drawApplicant: OnEnter hooked only once a frame shows a noted applicant", old = "  if not entered[member] then\n    entered[member] = true\n    member:HookScript(\"OnEnter\", enterHook)\n  end\n  local note = noteFor(appID, memberIdx)\n  local g = note and applicantGeometry(member)\n  if not g then return hide(applicants, member) end\n", new = "  local note = noteFor(appID, memberIdx)\n  local g = note and applicantGeometry(member)\n  if not g then return hide(applicants, member) end\n  if not entered[member] then\n    entered[member] = true\n    member:HookScript(\"OnEnter\", enterHook)\n  end\n" },
  -- TASK-029: the 0.2.0 docs (RD): DO1, DO5, DO15, DO16, DO21, DO22 and DO23 against the docs and the code.
  { id = "RD01", file = "README.md", desc = "README: the own words are not named", old = [==[, or "My own words": one word per standing, up to 12 letters. The choice applies everywhere]==], new = [==[: one word per standing, up to 12 letters. The choice applies everywhere]==] },
  { id = "RD02", file = "docs/curseforge.md", desc = "curseforge.md: a marker label the page does not show", old = [==[tick "Show icon" (on by default), "Show word", or both]==], new = [==[tick "Show icon" (on by default), "Show words", or both]==] },
  { id = "RD03", file = "README.md", desc = "README: the wrong word limit", old = [==[one word per standing, up to 12 letters. The choice applies everywhere]==], new = [==[one word per standing, up to 16 letters. The choice applies everywhere]==] },
  { id = "RD04", file = "CHANGELOG.md", desc = "CHANGELOG: the wrong word limit", old = [==[one word per standing, up to 12 letters, shown exactly as typed]==], new = [==[one word per standing, up to 20 letters, shown exactly as typed]==] },
  { id = "RD05", file = "README.md", desc = "README: icon or word, never both", old = [==[Show the icon, the word or both: "Show icon"]==], new = [==[Show the icon or the word: "Show icon"]==] },
  { id = "RD06", file = "README.md", desc = "README: Forever's browse list is not named", old = [==[On WoW Forever, the LFG browse list shows]==], new = [==[On WoW Forever, the group list shows]==] },
  { id = "RD07", file = "docs/curseforge.md", desc = "curseforge.md: Retail's Premade Groups are not named", old = [==[a marker after the title of a Premade Groups search result]==], new = [==[a marker after the title of a group search result]==] },
  { id = "RD08", file = "CHANGELOG.md", desc = "CHANGELOG: the applicants are not named", old = [==[Premade Groups search results and applicants to your own listing show a marker for noted players:]==], new = [==[Premade Groups search results show a marker for noted players:]==] },
  { id = "RD09", file = "CHANGELOG.md", desc = "CHANGELOG: the Group Finder's pause is not said", old = [==[Group Finder markers pause with the rest of Player Codex]==], new = [==[Group Finder markers stop with the rest of Player Codex]==] },
  { id = "RD11", file = "PlayerCodex/Integrations/GroupFinder/GroupFinder.lua", desc = "Paused: the lock does not pause the Group Finder (the docs say it does)", old = [==[  return Guard.IsChatLocked() or Store.Setting("lfgNotes") ~= true]==], new = [==[  return Store.Setting("lfgNotes") ~= true]==] },
  { id = "RD12", file = "PlayerCodex/PlayerCodex_Mainline.toc", desc = "TOC: no Retail Group Finder, but the docs claim it", old = [==[Integrations\GroupFinder\Retail.lua
]==], new = [==[]==] },
  { id = "RD13", file = "docs/testing/in-game-checklist.md", desc = "checklist: the |cfe item MK-05 is gone", old = [==[**MK-05**]==], new = [==[**MK-95**]==] },
  { id = "RD14", file = "docs/testing/in-game-checklist.md", desc = "checklist: the Forever taint item LF-06 is gone", old = [==[**LF-06**]==], new = [==[**LF-96**]==] },
  { id = "RD15", file = "docs/testing/in-game-checklist.md", desc = "checklist: two Retail items with one id", old = [==[- [ ] **PG-07** [Retail]]==], new = [==[- [ ] **PG-06** [Retail]]==] },
  { id = "RD16", file = "docs/testing/in-game-checklist.md", desc = "checklist: the long-word item LO-17 is a nice-to-check", old = [==[- [ ] **LO-17**]==], new = [==[- [ ] **LO-97**]==] },
  { id = "RD17", file = "CHANGELOG.md", desc = "CHANGELOG: an older section with a newer version", old = [==[## 0.1.0 (beta), 2026-11-29]==], new = [==[## 0.3.0 (beta), 2026-11-29]==] },
  { id = "RD18", file = "CHANGELOG.md", desc = "CHANGELOG: a version that was never released", old = [==[Ratings your way, and your notes in the Group Finder]==], new = [==[Ratings your way since 0.1.5, and your notes in the Group Finder]==] },
  { id = "RD21", file = "docs/curseforge.md", desc = "curseforge.md: no build version", old = [==[Checked against the ]==], new = [==[Checked against the current build, not the ]==] },
  { id = "RD25", file = "docs/testing/in-game-checklist.md", desc = "checklist MK-04: Glass is claimed to show the note", old = [==[Hovering a name in Glass shows no note, as before]==], new = [==[Hovering a name in Glass shows the note, as before]==] },
  -- TASK-029 probes promoted (RD26-RD30): DO1's client per Group Finder group, DO24, DO25.
  { id = "RD27", file = "docs/testing/in-game-checklist.md", desc = "checklist: a Forever Group Finder item tagged Retail", old = [==[- [ ] **LF-02** [Forever]]==], new = [==[- [ ] **LF-02** [Retail]]==] },
  { id = "RD29", file = "docs/curseforge.md", desc = "curseforge.md: the Retail role-icon limit is gone", old = [==[ Hovering an applicant's role icons shows no note; hover the name.]==], new = [==[]==] },
  { id = "RD30", file = "README.md", desc = "README: the Retail role-icon limit is gone", old = [==[- On Retail, hovering an applicant's role icons shows Blizzard's tooltip only; hover the applicant's name for your note.
]==], new = [==[]==] },
  { id = "RP102", file = "PlayerCodex/Integrations/GroupFinder/Retail.lua", desc = "titleGeometry: a voice icon on an application takes 22 off the listed room (154), not off the application's (validation: test-quality-1)", old = [==[  if voiced then g.after, g.y, g.room = voice, VOICE_Y, g.room - VOICE_ROOM end]==], new = [==[  if voiced then g.after, g.y, g.room = voice, VOICE_Y, (listed and TITLE_ROOM or TITLE_ROOM) - VOICE_ROOM end]==] },
  { id = "RP103", file = "PlayerCodex/Integrations/GroupFinder/Retail.lua", desc = "focused: only the first frame under the cursor counts (validation: test-quality-2)", old = [==[  for _, f in ipairs(foci) do]==], new = [==[  for _, f in ipairs({ foci[1] }) do]==] },
  { id = "RP104", file = "PlayerCodex/Integrations/GroupFinder/Retail.lua", desc = "focused: an unreadable entry in the list is compared unvetted (validation: test-quality-2)", old = [==[    if Guard.CanRead(f) and f == member then return true end]==], new = [==[    if f == member then return true end]==] },
  { id = "RP105", file = "PlayerCodex/Integrations/GroupFinder/Retail.lua", desc = "drawApplicant: a field written on the member frame (taint) (validation: security-1a)", old = "  if vetted(member, \"table\") == nil then return end\n  if not entered[member] then\n", new = "  if vetted(member, \"table\") == nil then return end\n  member.pcHooked = true\n  if not entered[member] then\n" },
  { id = "RP106", file = "PlayerCodex/Integrations/GroupFinder/Retail.lua", desc = "drawApplicant: the member frame's OnLeave script replaced (validation: security-1b)", old = "  if vetted(member, \"table\") == nil then return end\n  if not entered[member] then\n", new = "  if vetted(member, \"table\") == nil then return end\n  member:SetScript(\"OnLeave\", nil)\n  if not entered[member] then\n" },
  { id = "RP107", file = "PlayerCodex/Integrations/GroupFinder/Retail.lua", desc = "drawApplicant: Blizzard's name text rewritten (validation: security-1c)", old = "  local note = noteFor(appID, memberIdx)\n", new = "  local note = noteFor(appID, memberIdx)\n  member.Name:SetText(\"x\")\n" },
  { id = "RP108", file = "PlayerCodex/Integrations/GroupFinder/Retail.lua", desc = "drawApplicant: a field written on the member frame on its first sight only (validation: security-1)", old = "    entered[member] = true\n", new = "    entered[member] = true\n    member.pcHooked = true\n" },
  { id = "RP109", file = "PlayerCodex/Integrations/GroupFinder/Retail.lua", desc = "drawApplicant: the member frame's OnLeave script replaced on its first sight only (validation: security-1)", old = "    entered[member] = true\n", new = "    entered[member] = true\n    member:SetScript(\"OnLeave\", nil)\n" },
  { id = "RP110", file = "PlayerCodex/Integrations/GroupFinder/Retail.lua", desc = "drawApplicant: the friend icon hidden (validation: security-1)", old = "  local note = noteFor(appID, memberIdx)\n", new = "  local note = noteFor(appID, memberIdx)\n  member.FriendIcon:Hide()\n" },
  { id = "RP111", file = "PlayerCodex/Integrations/GroupFinder/Retail.lua", desc = "drawRow: Blizzard's title text rewritten (validation: security-1c)", old = "  local list = GroupFinder.Noted(row.resultID)\n", new = "  local list = GroupFinder.Noted(row.resultID)\n  row.Name:SetText(\"x\")\n" },
  { id = "RP112", file = "PlayerCodex/Integrations/GroupFinder/Retail.lua", desc = "drawRow: a field written on the search row (taint) (validation: security-1a)", old = "  local list = GroupFinder.Noted(row.resultID)\n", new = "  local list = GroupFinder.Noted(row.resultID)\n  row.pcSeen = true\n" },
  { id = "RP113", file = "PlayerCodex/Integrations/GroupFinder/Retail.lua", desc = "addList: GameTooltip's strata set (validation: security-1)", old = "  GroupFinder.FillTooltip(tip, list, total)\n  tip:Show()", new = "  GroupFinder.FillTooltip(tip, list, total)\n  tip:SetFrameStrata(\"TOOLTIP\")\n  tip:Show()" },
  { id = "RP114", file = "PlayerCodex/Integrations/GroupFinder/Retail.lua", desc = "addNote: a field written on the member frame by its OnEnter hook (validation: security-1)", old = "  ns.NoteTooltip.AddNoteBlock(tip, note, NOTE_LINES, NOTE_COLUMNS)\n  tip:Show()", new = "  ns.NoteTooltip.AddNoteBlock(tip, note, NOTE_LINES, NOTE_COLUMNS)\n  member.pcNoted = true\n  tip:Show()" },
  { id = "RP115", file = "PlayerCodex/Integrations/GroupFinder/Retail.lua", desc = "drawApplicant: the member's OnEnter replaced, not hooked (validation: security-1)", old = [==[    member:HookScript("OnEnter", enterHook)]==], new = [==[    member:SetScript("OnEnter", enterHook)]==] },
  { id = "RP116", file = "PlayerCodex/Integrations/GroupFinder/Retail.lua", desc = "drawApplicant: the leaver icon moved (validation: security-1)", old = "  local note = noteFor(appID, memberIdx)\n", new = "  local note = noteFor(appID, memberIdx)\n  member.LeaverIcon:SetPoint(\"LEFT\", member, \"LEFT\", 8, 0)\n" },
  { id = "RP117", file = "spec/helpers/ui.lua", desc = "GetMouseFoci: the frames above the hovered one are not listed (validation: test-quality-2)", old = [==[    for _, f in ipairs(fake.mouseAbove or {}) do out[#out + 1] = f end]==], new = [==[    for _, f in ipairs({}) do out[#out + 1] = f end]==] },
  { id = "RP118", file = "spec/helpers/ui.lua", desc = "GetMouseFoci: the frames above come after the hovered one (validation: test-quality-2)", old = "    for _, f in ipairs(fake.mouseAbove or {}) do out[#out + 1] = f end\n    if fake.mouseFocus then out[#out + 1] = fake.mouseFocus end\n", new = "    if fake.mouseFocus then out[#out + 1] = fake.mouseFocus end\n    for _, f in ipairs(fake.mouseAbove or {}) do out[#out + 1] = f end\n" },
  { id = "RP119", file = "spec/helpers/ui.lua", desc = "hover: the frames above are kept from the last hover (validation: test-quality-2)", old = "    fake.mouseAbove = above\n", new = "    fake.mouseAbove = above or fake.mouseAbove\n" },
  { id = "RP120", file = "spec/helpers/lfg_retail.lua", desc = "fake member update: only the first frame in the list can be the member (validation: test-quality-2)", old = "    for _, focus in ipairs(getFoci()) do\n      if focus == member then", new = "    for _, focus in ipairs({ getFoci()[1] }) do\n      if focus == member then" },
  { id = "RP121", file = "spec/helpers/lfg_retail.lua", desc = "fake member update: a friend icon above the member does not end the walk (validation: test-quality-2)", old = "      if focus == member.FriendIcon then break end -- the client calls the friend icon's own OnEnter here: not modelled\n", new = [==[]==] },
  { id = "RP122", file = "spec/helpers/lfg_retail.lua", desc = "fake row update: only the first frame in the list can be the row (validation: test-quality-2)", old = "    for _, focus in ipairs(getFoci()) do\n      if focus == self then", new = "    for _, focus in ipairs({ getFoci()[1] }) do\n      if focus == self then" },
  { id = "RP123", file = "spec/helpers/lfg_retail.lua", desc = "fake row update: a voice icon above the row does not end the walk (validation: test-quality-2)", old = "      if focus == self.VoiceChat then break end -- the client calls the voice icon's own OnEnter here: not modelled\n", new = [==[]==] },
  { id = "RP124", file = "spec/helpers/lfg_retail.lua", desc = "fake updates read the cursor through the global a test or an addon replaced (validation: test-quality-4)", old = "  local getFoci = env.GetMouseFoci\n", new = "  local function getFoci() return env.GetMouseFoci() end\n" },
  { id = "RP125", file = "spec/helpers/lfg_retail.lua", desc = "fake: a member frame's creation is not announced (validation: security-1)", old = "        if F.onNewMember then F.onNewMember(member) end\n", new = [==[]==] },
  { id = "RP126", file = "PlayerCodex/Integrations/GroupFinder/GroupFinder.lua", desc = "WordBudget: the icon's size is not taken off, only the gap (validation: simplifier-1)", old = [==[  if Marker.ShowIcon() then return part - iconSize - ns.MarkerSlot.GAP end -- UI/ loads after Integrations/]==], new = [==[  if Marker.ShowIcon() then return part - ns.MarkerSlot.GAP end -- UI/ loads after Integrations/]==] },
  { id = "RP127", file = "PlayerCodex/Integrations/GroupFinder/GroupFinder.lua", desc = "WordBudget: the gap is not taken off, only the icon's size (validation: simplifier-1)", old = [==[  if Marker.ShowIcon() then return part - iconSize - ns.MarkerSlot.GAP end -- UI/ loads after Integrations/]==], new = [==[  if Marker.ShowIcon() then return part - iconSize end -- UI/ loads after Integrations/]==] },
  { id = "RP128", file = "PlayerCodex/Integrations/GroupFinder/GroupFinder.lua", desc = "WordBudget: the icon is taken off even when it is not shown (word only) (validation: simplifier-1)", old = [==[  if Marker.ShowIcon() then return part - iconSize - ns.MarkerSlot.GAP end -- UI/ loads after Integrations/]==], new = [==[  if true then return part - iconSize - ns.MarkerSlot.GAP end -- UI/ loads after Integrations/]==] },
  { id = "RP129", file = "PlayerCodex/UI/MarkerSlot.lua", desc = "MarkerSlot.GAP exported as 0 while Set keeps its own 2 (validation: simplifier-1)", old = [==[MarkerSlot.GAP = GAP -- read by]==], new = [==[MarkerSlot.GAP = 0 -- read by]==] },
  { id = "RP130", file = "PlayerCodex/Integrations/GroupFinder/GroupFinder.lua", desc = "Vetted: the helper Retail uses is not the vetting one (validation: simplifier-1)", old = "GroupFinder.Vetted = vetted\n", new = "GroupFinder.Vetted = function(v) return v end\n" },
  { id = "PX01", file = "PlayerCodex/UI/Hairline.lua", desc = "fit: the helper call removed, every edge 1 unit (the 0.2.0 edges)", old = [==[  local size = Hairline.Size(line[1])]==], new = [==[  local size = 1]==] },
  { id = "PX02", file = "PlayerCodex/UI/Hairline.lua", desc = "Size: minPixels dropped (0 units round to no pixel)", old = [==[  local ok, size = pcall(nearest, 0, scale, 1)]==], new = [==[  local ok, size = pcall(nearest, 0, scale)]==] },
  { id = "PX03", file = "PlayerCodex/UI/Hairline.lua", desc = "Size: 1 unit rounded to the nearest pixel count (2 or 3 pixels from 1.5 a unit)", old = [==[  local ok, size = pcall(nearest, 0, scale, 1)]==], new = [==[  local ok, size = pcall(nearest, 1, scale, 1)]==] },
  { id = "PX04", file = "PlayerCodex/UI/Hairline.lua", desc = "watch: no re-size when the window shows", old = [==[  window:HookScript("OnShow", onShow)
]==], new = [==[]==] },
  { id = "PX05", file = "PlayerCodex/UI/Hairline.lua", desc = "watch: no re-size on UI_SCALE_CHANGED", old = [==[  events:RegisterEvent("UI_SCALE_CHANGED")
]==], new = [==[]==] },
  { id = "PX06", file = "PlayerCodex/UI/Hairline.lua", desc = "watch: no re-size on DISPLAY_SIZE_CHANGED", old = [==[  events:RegisterEvent("DISPLAY_SIZE_CHANGED")
]==], new = [==[]==] },
  { id = "PX07", file = "PlayerCodex/UI/Hairline.lua", desc = "onScale: hidden windows re-sized too", old = [==[    if window:IsShown() then fitWindow(window) end]==], new = [==[    fitWindow(window)]==] },
  { id = "PX08", file = "PlayerCodex/UI/Hairline.lua", desc = "onScale: no window re-sized, shown or not", old = [==[    if window:IsShown() then fitWindow(window) end]==], new = [==[    if false then fitWindow(window) end]==] },
  { id = "PX09", file = "PlayerCodex/UI/Hairline.lua", desc = "the OnShow handler is not a Guard.Safe wrapper", old = [==[local onShow = Guard.Safe(fitWindow)]==], new = [==[local onShow = fitWindow]==] },
  { id = "PX10", file = "PlayerCodex/UI/Hairline.lua", desc = "the event handler is not a Guard.Safe wrapper", old = [==[local onScale = Guard.Safe(function()]==], new = [==[local onScale = (function()]==] },
  { id = "PX11", file = "PlayerCodex/UI/Hairline.lua", desc = "positive: an unreadable value is compared unvetted", old = [==[  return Guard.CanRead(v) and type(v) == "number" and v > 0 and v < math.huge]==], new = [==[  return type(v) == "number" and v > 0 and v < math.huge]==] },
  { id = "PX12", file = "PlayerCodex/UI/Hairline.lua", desc = "positive: a value that is no number is compared", old = [==[  return Guard.CanRead(v) and type(v) == "number" and v > 0 and v < math.huge]==], new = [==[  return Guard.CanRead(v) and v > 0 and v < math.huge]==] },
  { id = "PX13", file = "PlayerCodex/UI/Hairline.lua", desc = "positive: zero and negative values pass", old = [==[  return Guard.CanRead(v) and type(v) == "number" and v > 0 and v < math.huge]==], new = [==[  return Guard.CanRead(v) and type(v) == "number" and v < math.huge]==] },
  { id = "PX14", file = "PlayerCodex/UI/Hairline.lua", desc = "positive: an infinite value passes", old = [==[  return Guard.CanRead(v) and type(v) == "number" and v > 0 and v < math.huge]==], new = [==[  return Guard.CanRead(v) and type(v) == "number" and v > 0]==] },
  { id = "PX15", file = "PlayerCodex/UI/Hairline.lua", desc = "Size: the scale is not vetted", old = [==[  if not positive(scale) then return 1 end
]==], new = [==[]==] },
  { id = "PX16", file = "PlayerCodex/UI/Hairline.lua", desc = "Size: PixelUtil called unprotected", old = [==[  local ok, size = pcall(nearest, 0, scale, 1)]==], new = [==[  local ok, size = true, nearest(0, scale, 1)]==] },
  { id = "PX17", file = "PlayerCodex/UI/Hairline.lua", desc = "Size: a failed call's thrown value taken as the size", old = [==[  if ok and positive(size) then return size end]==], new = [==[  if positive(size) then return size end]==] },
  { id = "PX18", file = "PlayerCodex/UI/Hairline.lua", desc = "Size: the size PixelUtil returns is not vetted", old = [==[  if ok and positive(size) then return size end]==], new = [==[  if ok then return size end]==] },
  { id = "PX19", file = "PlayerCodex/UI/Hairline.lua", desc = "Size: PixelUtil indexed without checking it is a table", old = [==[  local nearest = type(PixelUtil) == "table" and PixelUtil.GetNearestPixelSize]==], new = [==[  local nearest = PixelUtil.GetNearestPixelSize]==] },
  { id = "PX20", file = "PlayerCodex/UI/Hairline.lua", desc = "Size: the fallback is 0, not 1 unit", old = [==[  if ok and positive(size) then return size end
  return 1
]==], new = [==[  if ok and positive(size) then return size end
  return 0
]==] },
  { id = "PX21", file = "PlayerCodex/UI/Hairline.lua", desc = "fit: the sides sized in height, the top and bottom in width", old = [==[  if line[2] then line[1]:SetHeight(size) else line[1]:SetWidth(size) end]==], new = [==[  if line[2] then line[1]:SetWidth(size) else line[1]:SetHeight(size) end]==] },
  { id = "PX22", file = "PlayerCodex/UI/Hairline.lua", desc = "watch: a second outline in a window forgets the first's edges", old = [==[  if lines[window] then return end
]==], new = [==[]==] },
  { id = "PX23", file = "PlayerCodex/UI/Hairline.lua", desc = "watch: one event frame per window", old = [==[  if events then return end
]==], new = [==[]==] },
  { id = "PX24", file = "PlayerCodex/UI/Hairline.lua", desc = "edge: the edge is never re-sized", old = [==[  table.insert(lines[window], line)
]==], new = [==[]==] },
  { id = "PX25", file = "PlayerCodex/UI/Hairline.lua", desc = "edge: drawn in the ARTWORK layer", old = [==[  local t = parent:CreateTexture(nil, "BORDER")]==], new = [==[  local t = parent:CreateTexture(nil, "ARTWORK")]==] },
  { id = "PX26", file = "PlayerCodex/UI/Hairline.lua", desc = "edge: the colour's alpha dropped", old = [==[  t:SetColorTexture(r, g, b, a)]==], new = [==[  t:SetColorTexture(r, g, b)]==] },
  { id = "PX27", file = "PlayerCodex/UI/ListWindow.lua", desc = "the strip's outline at the toggles' gold", old = [==[  Hairline.Outline(frame, strip, AMBER_R, AMBER_G, AMBER_B, 0.28)]==], new = [==[  Hairline.Outline(frame, strip, GOLD_R, GOLD_G, GOLD_B, 0.28)]==] },
  { id = "PX28", file = "PlayerCodex/UI/ListWindow.lua", desc = "the strip has no outline", old = [==[  Hairline.Outline(frame, strip, AMBER_R, AMBER_G, AMBER_B, 0.28)
]==], new = [==[]==] },
  { id = "PX29", file = "PlayerCodex/UI/ListWindow.lua", desc = "the toggles' outline at alpha 0.5", old = [==[  b.Plate = Hairline.Outline(frame, b, GOLD_R, GOLD_G, GOLD_B, 0.55) -- one physical pixel each]==], new = [==[  b.Plate = Hairline.Outline(frame, b, GOLD_R, GOLD_G, GOLD_B, 0.5) -- one physical pixel each]==] },
  { id = "PX30", file = "PlayerCodex/PlayerCodex_Mainline.toc", desc = "the TOC does not load Hairline", old = [==[UI\Hairline.lua
]==], new = [==[]==] },
  { id = "PX31", file = "spec/helpers/ui.lua", desc = "fake GetEffectiveScale: the parents' scale ignored", old = [==[  if self.parent then return s * self.parent:GetEffectiveScale() end
]==], new = [==[]==] },
  { id = "PX32", file = "spec/helpers/ui.lua", desc = "fake UIParent: as high at every UI scale", old = [==[    local high = 768 / g.UIParent:GetScale()]==], new = [==[    local high = 768]==] },
  { id = "PX33", file = "spec/helpers/ui.lua", desc = "fake UIParent: always 4:3", old = [==[    return fake.physical[1] / fake.physical[2] * high, high]==], new = [==[    return 1024 / 768 * high, high]==] },
  { id = "PX34", file = "spec/helpers/ui.lua", desc = "fake setUIScale: UIParent keeps its size", old = [==[    g.UIParent:SetScale(s)
    fitUIParent()
]==], new = [==[    g.UIParent:SetScale(s)
]==] },
  { id = "PX35", file = "spec/helpers/ui.lua", desc = "fake setDisplay: no DISPLAY_SIZE_CHANGED", old = [==[    fake.fire("DISPLAY_SIZE_CHANGED")
]==], new = [==[]==] },
  { id = "PX36", file = "spec/helpers/ui.lua", desc = "fake setUIScale: the event fires before the scale changes", old = [==[    g.UIParent:SetScale(s)
    fitUIParent()
    fake.fire("UI_SCALE_CHANGED")
]==], new = [==[    fake.fire("UI_SCALE_CHANGED")
    g.UIParent:SetScale(s)
    fitUIParent()
]==] },
  { id = "PX37", file = "spec/helpers/ui.lua", desc = "fake setDisplay: the physical size not kept", old = [==[    fake.physical = { w, h }
]==], new = [==[]==] },
  { id = "PX38", file = "spec/helpers/ui.lua", desc = "fake Round: a negative half rounds up", old = [==[    if v < 0 then return math.ceil(v - 0.5) end]==], new = [==[    if v < 0 then return math.floor(v + 0.5) end]==] },
  { id = "PX39", file = "spec/helpers/ui.lua", desc = "fake Round: a half rounds down", old = [==[    return math.floor(v + 0.5)
  end
  -- PixelUtil]==], new = [==[    return math.ceil(v - 0.5)
  end
  -- PixelUtil]==] },
  { id = "PX40", file = "spec/helpers/ui.lua", desc = "fake PixelUtil: the factor from a fixed 1080 height", old = [==[    return 768.0 / high]==], new = [==[    return 768.0 / 1080]==] },
  { id = "PX41", file = "spec/helpers/ui.lua", desc = "fake PixelUtil: 0 with minPixels is 0", old = [==[    if size == 0 and (not minPixels or minPixels == 0) then return 0 end]==], new = [==[    if size == 0 then return 0 end]==] },
  { id = "PX42", file = "spec/helpers/ui.lua", desc = "fake PixelUtil: a negative size not clamped to -minPixels", old = [==[        if pixels > -minPixels then pixels = -minPixels end
]==], new = [==[]==] },
  { id = "PX43", file = "spec/helpers/ui.lua", desc = "fake PixelUtil: a positive size not clamped to minPixels", old = [==[        pixels = minPixels
]==], new = [==[]==] },
  { id = "PX44", file = "spec/helpers/ui.lua", desc = "fake PixelUtil: Round read when the fake was made, not at the call", old = [==[    local pixels = env.Round((size * layoutScale) / factor)]==], new = [==[    local pixels = g.Round((size * layoutScale) / factor)]==] },
  { id = "PX45", file = "spec/helpers/ui.lua", desc = "fake PixelUtil: the screen size read from the fake, not the global", old = [==[    local _, high = env.GetPhysicalScreenSize()]==], new = [==[    local high = fake.physical[2]]==] },
  { id = "PX46", file = "spec/helpers/ui.lua", desc = "fake PixelUtil: pixels not turned back into units at the scale", old = [==[    return pixels * factor / layoutScale]==], new = [==[    return pixels * factor]==] },
  { id = "PX47", file = "spec/helpers/pixels.lua", desc = "pixels: no float noise strip", old = [==[  return round(math.floor(v * ppu * 1e6 + 0.5) / 1e6)]==], new = [==[  return round(v * ppu)]==] },
  { id = "PX48", file = "spec/helpers/pixels.lua", desc = "pixels: ppu without the effective scale", old = [==[  return high / 768 * region:GetEffectiveScale()]==], new = [==[  return high / 768]==] },
  { id = "PX49", file = "spec/helpers/pixels.lua", desc = "pixels: a region under a scaled frame is counted", old = [==[  if region:GetEffectiveScale() ~= fake.globals.UIParent:GetScale() then
    error("pixels: a frame between the region and UIParent has its own scale", 2)
  end
]==], new = [==[]==] },
  { id = "PX50", file = "spec/helpers/pixels.lua", desc = "pixels: sides snapped down, not to the nearest line", old = [==[  return math.floor(v + 0.5)
end

local function line]==], new = [==[  return math.floor(v)
end

local function line]==] },
  { id = "PX51", file = "spec/helpers/pixels.lua", desc = "pixels: the height counted from the left and right sides", old = [==[  return line(r, ppu) - line(l, ppu), line(t, ppu) - line(b, ppu)]==], new = [==[  return line(r, ppu) - line(l, ppu), line(r, ppu) - line(l, ppu)]==] },
  { id = "PX52", file = "PlayerCodex/UI/Hairline.lua", desc = "onScale: a window under a hidden UI (Alt-Z) is skipped (fresh probe P01)", old = [==[    if window:IsShown() then fitWindow(window) end]==], new = [==[    if window:IsVisible() then fitWindow(window) end]==] },
  { id = "PX53", file = "PlayerCodex/UI/Hairline.lua", desc = "watch: the window's own OnShow replaced, not hooked (fresh probe P06)", old = [==[  window:HookScript("OnShow", onShow)]==], new = [==[  window:SetScript("OnShow", onShow)]==] },
  { id = "PX54", file = "spec/helpers/ui.lua", desc = "fake setDisplay: UIParent keeps its size (fresh probe P12)", old = [==[    fake.physical = { w, h }
    fitUIParent()
]==], new = [==[    fake.physical = { w, h }
]==] },
  { id = "PX55", file = "PlayerCodex/UI/Hairline.lua", desc = "onScale: only the first shown window is re-sized on a scale or display change", old = [==[    if window:IsShown() then fitWindow(window) end]==], new = [==[    if window:IsShown() then fitWindow(window) break end]==] },
  -- TASK-031: Retail 12.1.7 menus write contextData.surname (Menu.lua secondPart; the unit popup fake).
  { id = "RS01", file = "PlayerCodex/Integrations/Menu.lua", desc = "Retail reads server before surname (a 12.1.7 surname loses to a stale server)", old = [==[or { "surname", "server" }]==], new = [==[or { "server", "surname" }]==] },
  { id = "RS02", file = "PlayerCodex/Integrations/Menu.lua", desc = "Retail reads only server (the 0.2.0 bug: 12.1.7's surname is never read)", old = [==[local SECOND = Client.IS_FOREVER and { "surname" } or { "surname", "server" }]==], new = [==[local SECOND = Client.IS_FOREVER and { "surname" } or { "server" }]==] },
  { id = "RS03", file = "PlayerCodex/Integrations/Menu.lua", desc = "Retail reads only surname (12.1.5's server is never read)", old = [==[local SECOND = Client.IS_FOREVER and { "surname" } or { "surname", "server" }]==], new = [==[local SECOND = Client.IS_FOREVER and { "surname" } or { "surname" }]==] },
  { id = "RS04", file = "PlayerCodex/Integrations/Menu.lua", desc = "secondPart: no fallback, the first field only", old = [==[    if not Guard.CanRead(v) or v ~= nil then return v end]==], new = [==[    do return v end]==] },
  { id = "RS05", file = "PlayerCodex/Integrations/Menu.lua", desc = "secondPart: a secret surname falls through to server", old = [==[    if not Guard.CanRead(v) or v ~= nil then return v end]==], new = [==[    if Guard.CanRead(v) and v ~= nil then return v end]==] },
  { id = "RS06", file = "PlayerCodex/Integrations/Menu.lua", desc = "secondPart: a value is compared before it is vetted", old = [==[    if not Guard.CanRead(v) or v ~= nil then return v end]==], new = [==[    if v ~= nil or not Guard.CanRead(v) then return v end]==] },
  { id = "RS07", file = "PlayerCodex/Integrations/Menu.lua", desc = "secondPart: a surname that is no text falls through to server", old = [==[    if not Guard.CanRead(v) or v ~= nil then return v end]==], new = [==[    if not Guard.CanRead(v) or type(v) == "string" then return v end]==] },
  { id = "RS08", file = "PlayerCodex/Integrations/Menu.lua", desc = "Resolve: a hyphenated name with no second part loses its realm", old = [==[  local key, full = Names.FromParts(name, second)]==], new = [==[  local key, full = Names.FromParts(second == nil and name:match("^[^-]*") or name, second)]==] },
  { id = "RS09", file = "spec/helpers/apis.lua", desc = "fake unit popup: 12.1.7 writes server", old = [==[    local field = serverPopup and "server" or "surname"]==], new = [==[    local field = "server"]==] },
  { id = "RS10", file = "spec/helpers/apis.lua", desc = "fake unit popup: 12.1.5 writes surname", old = [==[    local field = serverPopup and "server" or "surname"]==], new = [==[    local field = "surname"]==] },
  { id = "RS11", file = "spec/helpers/apis.lua", desc = "fake unit popup: 12.1.7 splits with regional names on", old = [==[    elseif contextData.name and (serverPopup or not g.RegionalUniqueNamesEnabled()) then]==], new = [==[    elseif contextData.name then]==] },
  { id = "RS12", file = "spec/helpers/apis.lua", desc = "fake unit popup: 12.1.7 never splits", old = [==[    elseif contextData.name and (serverPopup or not g.RegionalUniqueNamesEnabled()) then]==], new = [==[    elseif contextData.name and serverPopup then]==] },
  { id = "RS13", file = "spec/helpers/apis.lua", desc = "fake unit popup: split at the last hyphen", old = [==[      local name, second = string.match(contextData.name, "^([^-]+)-(.*)")]==], new = [==[      local name, second = string.match(contextData.name, "^(.+)-(.*)")]==] },
  { id = "RS14", file = "spec/helpers/apis.lua", desc = "fake profile: retail (12.1.5) gets the 12.1.7 popup", old = [==[120105 }, serverPopup = true },]==], new = [==[120105 } },]==] },
  { id = "RS15", file = "PlayerCodex/Integrations/Menu.lua", desc = "secondPart: a false surname falls through to server (probe P01)", old = [==[    if not Guard.CanRead(v) or v ~= nil then return v end]==], new = [==[    if not Guard.CanRead(v) or v then return v end]==] },
  { id = "RS16", file = "PlayerCodex/Integrations/Menu.lua", desc = "secondPart: the field is read again after vetting (probe P06)", old = [==[    if not Guard.CanRead(v) or v ~= nil then return v end]==], new = [==[    if not Guard.CanRead(v) or v ~= nil then return contextData[field] end]==] },
  -- TASK-032: listMarkers, the fourth toggle and the word boxes shown only for own words (SW).
  { id = "SW01", file = "PlayerCodex/Core/Store.lua", desc = "DEFAULTS: listMarkers off by default (SET-002)",
    old = [==[  listMarkers = true,]==], new = [==[  listMarkers = false,]==] },
  { id = "SW02", file = "PlayerCodex/Core/Store.lua", desc = "DEFAULTS: the setting misspelt, so listMarkers is no setting",
    old = [==[  listMarkers = true,]==], new = [==[  listMarker = true,]==] },
  { id = "SW03", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "the lists toggle writes lfgNotes",
    old = [==[local toggleLists = Guard.Safe(function() toggle("listMarkers", lists) end)]==],
    new = [==[local toggleLists = Guard.Safe(function() toggle("lfgNotes", lists) end)]==] },
  { id = "SW04", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "the lists toggle shows its state on the Group Finder box",
    old = [==[local toggleLists = Guard.Safe(function() toggle("listMarkers", lists) end)]==],
    new = [==[local toggleLists = Guard.Safe(function() toggle("listMarkers", lfg) end)]==] },
  { id = "SW05", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "paintControls: the lists box never shows the store",
    old = [==[  lists:SetChecked(Store.Setting("listMarkers") == true)
]==], new = [==[]==] },
  { id = "SW06", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "paintControls: the lists box shows lfgNotes",
    old = [==[  lists:SetChecked(Store.Setting("listMarkers") == true)]==],
    new = [==[  lists:SetChecked(Store.Setting("lfgNotes") == true)]==] },
  { id = "SW07", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "the lists toggle carries the Group Finder's label",
    old = [==[L["Show ratings in player lists"], LABEL_X, toggleLists)]==],
    new = [==[L["Show notes in the Group Finder"], LABEL_X, toggleLists)]==] },
  { id = "SW08", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "the lists toggle a row gap under the Group Finder's (check rows touch)",
    old = [==[L["Show ratings in player lists"], LABEL_X, toggleLists),
    LABEL_X, 0, CHECK_ROW)]==], new = [==[L["Show ratings in player lists"], LABEL_X, toggleLists),
    LABEL_X, ROW_GAP, CHECK_ROW)]==] },
  { id = "SW09", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "the lists toggle does nothing while restricted (SET-012)",
    old = [==[local toggleLists = Guard.Safe(function() toggle("listMarkers", lists) end)]==],
    new = [==[local toggleLists = Guard.Safe(function() if Guard.IsChatLocked() then return end toggle("listMarkers", lists) end)]==] },
  { id = "SW10", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "paintControls: the boxes always shown (SET-015)",
    old = [==[    boxes[status]:SetShown(custom)]==], new = [==[    boxes[status]:SetShown(true)]==] },
  { id = "SW11", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "paintControls: the boxes' labels always shown",
    old = [==[    labels[status]:SetShown(custom)]==], new = [==[    labels[status]:SetShown(true)]==] },
  { id = "SW12", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "paintControls: the boxes follow Show word, not the word source",
    old = [==[    boxes[status]:SetShown(custom)]==], new = [==[    boxes[status]:SetShown(word)]==] },
  { id = "SW13", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "paintControls: the labels hide with the word off while the boxes stay",
    old = [==[    labels[status]:SetShown(custom)]==], new = [==[    labels[status]:SetShown(word and custom)]==] },
  { id = "SW14", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "relayout: the column never closes up (SET-016)",
    old = [==[  if not boxes.positive:IsShown() then top = top + boxesRoom end
]==], new = [==[]==] },
  { id = "SW15", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "relayout: closes up while the boxes show (the status line over them)",
    old = [==[  if not boxes.positive:IsShown() then top = top + boxesRoom end]==],
    new = [==[  if boxes.positive:IsShown() then top = top + boxesRoom end]==] },
  { id = "SW16", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "relayout: the status line stays where the build put it, the block moves",
    old = [==[  statusName:SetPoint("TOPLEFT", LABEL_X, top)
]==], new = [==[]==] },
  { id = "SW17", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "build: the boxes' room without their row gaps (a gap left behind)",
    old = [==[  boxesRoom = radioBottom - y]==], new = [==[  boxesRoom = 3 * BOX_ROW]==] },
  { id = "SW18", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "choose: no relayout, the column moves only on the next frame",
    old = [==[  paintControls()
  relayout()
end]==], new = [==[  paintControls()
end]==] },
  { id = "SW19", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "paintControls: a hidden box is never painted (enabled, keeps its focus, Tab lands in it)",
    old = [==[    paintBox(status, word and custom, why)]==], new = [==[    if custom then paintBox(status, word and custom, why) end]==] },
  { id = "SW20", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "paintControls: boxes that appear take the focus",
    old = [==[    boxes[status]:SetShown(custom)]==],
    new = [==[    if custom and not boxes[status]:IsShown() then boxes[status]:Show(); boxes[status]:SetFocus() end
    boxes[status]:SetShown(custom)]==] },
  { id = "SW21", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "paintControls: the retired reason comes back for the default words",
    old = [==[  local why = not word and off or nil]==],
    new = [==[  local why = not word and off or not custom and L["Choose My own words to type your own."] or nil]==] },
  { id = "SW22", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "build: the boxes' room counts the radio's row too (the status line over My own words)",
    old = [==[  boxesRoom = radioBottom - y]==], new = [==[  boxesRoom = radioBottom - y + RADIO_ROW]==] },
  { id = "SW23", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "paintControls: the lists box checked unless stored false (an unbound store shows it on)",
    old = [==[  lists:SetChecked(Store.Setting("listMarkers") == true)]==],
    new = [==[  lists:SetChecked(Store.Setting("listMarkers") ~= false)]==] },
  { id = "SW24", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "choose: relayout before the repaint (it reads the boxes' old shown state)",
    old = [==[  paintControls()
  relayout()
end]==], new = [==[  relayout()
  paintControls()
end]==] },
  { id = "SW25", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "the lists toggle stores the click's checked state and never shows the store",
    old = [==[local toggleLists = Guard.Safe(function() toggle("listMarkers", lists) end)]==],
    new = [==[local toggleLists = Guard.Safe(function() Store.SetSetting("listMarkers", lists:GetChecked() == true) end)]==] },
  -- TASK-033: the Group Finder menus (GM): MenuEntry.FromName / AddButton, GroupMenu, RetailMenu,
  -- Compat.Watch's list, the menu rule, the fakes, the locale and DO22.
  { id = "GM01", file = "PlayerCodex/Integrations/Menu.lua", desc = "FromName: the name is not vetted",
    old = [==[  if not Guard.CanRead(name) then
    return { reason]==], new = [==[  if false then
    return { reason]==] },
  { id = "GM02", file = "PlayerCodex/Integrations/Menu.lua", desc = "FromName: the vetting moved below the type check (AC probe)",
    old = [==[  if not Guard.CanRead(name) then
    return { reason = L["Not available during this match. The player's name is hidden by Blizzard until the match ends."] }
  end
  if type(name) ~= "string" or name == "" then return nil end]==],
    new = [==[  if type(name) ~= "string" or name == "" then return nil end
  if not Guard.CanRead(name) then
    return { reason = L["Not available during this match. The player's name is hidden by Blizzard until the match ends."] }
  end]==] },
  { id = "GM03", file = "PlayerCodex/Integrations/Menu.lua", desc = "FromName: an empty name gets a reason entry",
    old = [==[  if type(name) ~= "string" or name == "" then return nil end]==], new = [==[  if type(name) ~= "string" then return nil end]==] },
  { id = "GM04", file = "PlayerCodex/Integrations/Menu.lua", desc = "FromName: a name that is no string is keyed",
    old = [==[  if type(name) ~= "string" or name == "" then return nil end]==], new = [==[  if name == "" then return nil end]==] },
  { id = "GM05", file = "PlayerCodex/Integrations/Menu.lua", desc = "FromName: a Forever name without a surname is enabled (MENU-007)",
    old = [==[  if key == nil or not has then]==], new = [==[  if key == nil then]==] },
  { id = "GM06", file = "PlayerCodex/Integrations/Menu.lua", desc = "FromName: a name with no key gets nothing instead of the reason",
    old = [==[  if key == nil or not has then]==], new = [==[  if key == nil then return nil end
  if not has then]==] },
  { id = "GM07", file = "PlayerCodex/Integrations/Menu.lua", desc = "FromName: the full-name reason loses its name",
    old = [==[, display = name }]==], new = [==[ }]==] },
  { id = "GM08", file = "PlayerCodex/Integrations/Menu.lua", desc = "FromName: the hidden-name reason for a name without a surname",
    old = [==[    return { reason = L["Full name unavailable here. Player Codex needs the full first and last name."], display = name }]==],
    new = [==[    return { reason = L["Not available during this match. The player's name is hidden by Blizzard until the match ends."], display = name }]==] },
  { id = "GM09", file = "PlayerCodex/Integrations/Menu.lua", desc = "FromName: the player's own name gets an entry (MENU-008)",
    old = [==[  if isMe(key) then return nil end
]==], new = [==[]==] },
  { id = "GM10", file = "PlayerCodex/Integrations/Menu.lua", desc = "FromName: the window gets the raw name, not the codex's",
    old = [==[  return enabled(key, Names.Display(name))]==], new = [==[  return enabled(key, name)]==] },
  { id = "GM11", file = "PlayerCodex/Integrations/Menu.lua", desc = "AddButton: a reason entry's button is not returned",
    old = [==[    return button
  end
  if entry.word]==], new = [==[    return
  end
  if entry.word]==] },
  { id = "GM12", file = "PlayerCodex/Integrations/Menu.lua", desc = "AddButton: an enabled entry's button is not returned",
    old = [==[  if entry.icon then button:AddInitializer(decorate) end
  return button]==], new = [==[  if entry.icon then button:AddInitializer(decorate) end]==] },
  { id = "GM13", file = "PlayerCodex/Integrations/Menu.lua", desc = "onMenu: the divider after the entry",
    old = [==[  root:CreateDivider()
  MenuEntry.AddButton(root, entry, label)]==], new = [==[  MenuEntry.AddButton(root, entry, label)
  root:CreateDivider()]==] },
  { id = "GM14", file = "PlayerCodex/Integrations/GroupFinder/GroupMenu.lua", desc = "add: an unreadable name is dropped",
    old = [==[  if not Guard.CanRead(name) or name ~= nil then]==], new = [==[  if Guard.CanRead(name) and name ~= nil then]==] },
  { id = "GM15", file = "PlayerCodex/Integrations/GroupFinder/GroupMenu.lua", desc = "add: a nil name is kept",
    old = [==[  if not Guard.CanRead(name) or name ~= nil then]==], new = [==[  if true then]==] },
  { id = "GM16", file = "PlayerCodex/Integrations/GroupFinder/GroupMenu.lua", desc = "add: the name is compared before it is vetted",
    old = [==[  if not Guard.CanRead(name) or name ~= nil then]==], new = [==[  if name ~= nil or not Guard.CanRead(name) then]==] },
  { id = "GM17", file = "PlayerCodex/Integrations/GroupFinder/GroupMenu.lua", desc = "Names: the resultID is not vetted",
    old = [==[  if not Guard.CanRead(resultID) or type(resultID) ~= "number" then return names end]==],
    new = [==[  if type(resultID) ~= "number" then return names end]==] },
  { id = "GM18", file = "PlayerCodex/Integrations/GroupFinder/GroupMenu.lua", desc = "Names: a resultID that is no number is asked for",
    old = [==[  if not Guard.CanRead(resultID) or type(resultID) ~= "number" then return names end]==],
    new = [==[  if not Guard.CanRead(resultID) then return names end]==] },
  { id = "GM19", file = "PlayerCodex/Integrations/GroupFinder/GroupMenu.lua", desc = "Names: the result is not vetted",
    old = [==[  if not Guard.CanRead(info) or type(info) ~= "table" then return names end]==],
    new = [==[  if type(info) ~= "table" then return names end]==] },
  { id = "GM20", file = "PlayerCodex/Integrations/GroupFinder/GroupMenu.lua", desc = "Names: a missing result is indexed",
    old = [==[  if not Guard.CanRead(info) or type(info) ~= "table" then return names end]==],
    new = [==[  if not Guard.CanRead(info) then return names end]==] },
  { id = "GM21", file = "PlayerCodex/Integrations/GroupFinder/GroupMenu.lua", desc = "Names: the leader is not listed",
    old = [==[  add(names, info.leaderName, true)
]==], new = [==[]==] },
  { id = "GM22", file = "PlayerCodex/Integrations/GroupFinder/GroupMenu.lua", desc = "Names: the leader is not flagged",
    old = [==[  add(names, info.leaderName, true)]==], new = [==[  add(names, info.leaderName, false)]==] },
  { id = "GM23", file = "PlayerCodex/Integrations/GroupFinder/GroupMenu.lua", desc = "Names: every member is flagged leader",
    old = [==[add(names, player.name, false)]==], new = [==[add(names, player.name, true)]==] },
  { id = "GM24", file = "PlayerCodex/Integrations/GroupFinder/GroupMenu.lua", desc = "Names: numMembers is not vetted",
    old = [==[  if not Guard.CanRead(count) or type(count) ~= "number" then return names end]==],
    new = [==[  if type(count) ~= "number" then return names end]==] },
  { id = "GM25", file = "PlayerCodex/Integrations/GroupFinder/GroupMenu.lua", desc = "Names: a numMembers that is no number is counted",
    old = [==[  if not Guard.CanRead(count) or type(count) ~= "number" then return names end]==],
    new = [==[  if not Guard.CanRead(count) then return names end]==] },
  { id = "GM26", file = "PlayerCodex/Integrations/GroupFinder/GroupMenu.lua", desc = "Names: no cap of 40 members",
    old = [==[math.min(count, GroupMenu.MAX_NAMES)]==], new = [==[count]==] },
  { id = "GM27", file = "PlayerCodex/Integrations/GroupFinder/GroupMenu.lua", desc = "MAX_NAMES is 41",
    old = [==[GroupMenu.MAX_NAMES = 40]==], new = [==[GroupMenu.MAX_NAMES = 41]==] },
  { id = "GM28", file = "PlayerCodex/Integrations/GroupFinder/GroupMenu.lua", desc = "Names: a member is not vetted",
    old = [==[    if Guard.CanRead(player) and type(player) == "table" then]==], new = [==[    if type(player) == "table" then]==] },
  { id = "GM29", file = "PlayerCodex/Integrations/GroupFinder/GroupMenu.lua", desc = "Names: a member the API does not return is indexed",
    old = [==[    if Guard.CanRead(player) and type(player) == "table" then]==], new = [==[    if Guard.CanRead(player) then]==] },
  { id = "GM30", file = "PlayerCodex/Integrations/GroupFinder/GroupMenu.lua", desc = "entries: unreadable names are never collapsed (a nil display joined)",
    old = [==[    if e ~= nil and e.display == nil then]==], new = [==[    if false then]==] },
  { id = "GM31", file = "PlayerCodex/Integrations/GroupFinder/GroupMenu.lua", desc = "entries: the collapsed entry is lost",
    old = [==[  if hidden then out[#out + 1] = hidden end
]==], new = [==[]==] },
  { id = "GM32", file = "PlayerCodex/Integrations/GroupFinder/GroupMenu.lua", desc = "entries: the collapsed entry first",
    old = [==[  local out = {}
]==], new = [==[  local out = { hidden }
  hidden = nil
]==] },
  { id = "GM33", file = "PlayerCodex/Integrations/GroupFinder/GroupMenu.lua", desc = "entries: a repeated key is kept twice",
    old = [==[      if had then]==], new = [==[      if false then]==] },
  { id = "GM34", file = "PlayerCodex/Integrations/GroupFinder/GroupMenu.lua", desc = "entries: a repeat's leader flag is lost",
    old = [==[        had.leader = had.leader or n.leader == true]==], new = [==[        had.leader = had.leader]==] },
  { id = "GM35", file = "PlayerCodex/Integrations/GroupFinder/GroupMenu.lua", desc = "entries: every name without a key is one entry",
    old = [==[local id = e.key or "\0" .. e.display]==], new = [==[local id = e.key or "\0"]==] },
  { id = "GM36", file = "PlayerCodex/Integrations/GroupFinder/GroupMenu.lua", desc = "entries: a name without a key is never de-duplicated",
    old = [==[local id = e.key or "\0" .. e.display]==], new = [==[local id = e.key or {}]==] },
  { id = "GM37", file = "PlayerCodex/Integrations/GroupFinder/GroupMenu.lua", desc = "entries: the leader is not first (listing order only)",
    old = [==[  for _, e in ipairs(list) do if e.leader then out[#out + 1] = e end end
  for _, e in ipairs(list) do if not e.leader then out[#out + 1] = e end end]==],
    new = [==[  for _, e in ipairs(list) do out[#out + 1] = e end]==] },
  { id = "GM38", file = "PlayerCodex/Integrations/GroupFinder/GroupMenu.lua", desc = "entries: a nil entry (the player's own name) is used",
    old = [==[    elseif e ~= nil then]==], new = [==[    else]==] },
  { id = "GM39", file = "PlayerCodex/Integrations/GroupFinder/GroupMenu.lua", desc = "labelOf: no leader mark",
    old = [==[  if e.leader then label = label .. DOT .. L["leader"] end
]==], new = [==[]==] },
  { id = "GM40", file = "PlayerCodex/Integrations/GroupFinder/GroupMenu.lua", desc = "labelOf: the name unescaped",
    old = [==[  local label = Format.Escape(e.display)]==], new = [==[  local label = e.display]==] },
  { id = "GM41", file = "PlayerCodex/Integrations/GroupFinder/GroupMenu.lua", desc = "labelOf: the leader mark without its dot",
    old = [==[label .. DOT .. L["leader"]]==], new = [==[label .. " " .. L["leader"]]==] },
  { id = "GM42", file = "PlayerCodex/Integrations/GroupFinder/GroupMenu.lua", desc = "labelOf: the collapsed entry reads Codex Note",
    old = [==[  if e.display == nil then return L["Hidden names"] end]==], new = [==[  if e.display == nil then return L["Codex Note"] end]==] },
  { id = "GM43", file = "PlayerCodex/Integrations/GroupFinder/GroupMenu.lua", desc = "Add: no name left still adds (LFG-034: not even the divider)",
    old = [==[  if count == 0 then return 0 end
]==], new = [==[]==] },
  { id = "GM44", file = "PlayerCodex/Integrations/GroupFinder/GroupMenu.lua", desc = "Add: one name gets a submenu (LFG-029)",
    old = [==[  if count == 1 then]==], new = [==[  if false then]==] },
  { id = "GM45", file = "PlayerCodex/Integrations/GroupFinder/GroupMenu.lua", desc = "Add: one noted name reads Codex Note (MENU-003)",
    old = [==[    local label = e.noted and L["Edit Codex Note"] or L["Codex Note"]]==], new = [==[    local label = L["Codex Note"]]==] },
  { id = "GM46", file = "PlayerCodex/Integrations/GroupFinder/GroupMenu.lua", desc = "Add: one name, no divider",
    old = [==[    root:CreateDivider()
    MenuEntry.AddButton(root, e, label)]==], new = [==[    MenuEntry.AddButton(root, e, label)]==] },
  { id = "GM47", file = "PlayerCodex/Integrations/GroupFinder/GroupMenu.lua", desc = "Add: one name returns nothing",
    old = [==[    return 1
]==], new = [==[    return
]==] },
  { id = "GM48", file = "PlayerCodex/Integrations/GroupFinder/GroupMenu.lua", desc = "Add: the submenu without its divider",
    old = [==[  root:CreateDivider()
  local parent]==], new = [==[  local parent]==] },
  { id = "GM49", file = "PlayerCodex/Integrations/GroupFinder/GroupMenu.lua", desc = "Add: the names on the root, not in the submenu",
    old = [==[MenuEntry.AddButton(parent, e, labels[i])]==], new = [==[MenuEntry.AddButton(root, e, labels[i])]==] },
  { id = "GM50", file = "PlayerCodex/Integrations/GroupFinder/GroupMenu.lua", desc = "Add: the parent reads Edit Codex Note",
    old = [==[  local parentLabel = L["Codex Note"]]==], new = [==[  local parentLabel = L["Edit Codex Note"]]==] },
  { id = "GM51", file = "PlayerCodex/Integrations/GroupFinder/GroupMenu.lua", desc = "Add: returns the names given, not the entries added",
    old = [==[  return count
end]==], new = [==[  return #names
end]==] },
  { id = "GM52", file = "PlayerCodex/Integrations/GroupFinder/GroupMenu.lua", desc = "Add: the labels are worked out after the divider (a failure leaves it, NFR-004)",
    old = [==[  for i, e in ipairs(list) do labels[i] = labelOf(e) end
  local parentLabel = L["Codex Note"]
  root:CreateDivider()]==], new = [==[  local parentLabel = L["Codex Note"]
  root:CreateDivider()
  for i, e in ipairs(list) do labels[i] = labelOf(e) end]==] },
  { id = "GM53", file = "PlayerCodex/Integrations/GroupFinder/RetailMenu.lua", desc = "onSearch: the owner is not vetted",
    old = [==[  if not Guard.CanRead(owner) or type(owner) ~= "table" then return end
  local resultID]==], new = [==[  if type(owner) ~= "table" then return end
  local resultID]==] },
  { id = "GM54", file = "PlayerCodex/Integrations/GroupFinder/RetailMenu.lua", desc = "onSearch: an owner that is no table is indexed",
    old = [==[  if not Guard.CanRead(owner) or type(owner) ~= "table" then return end
  local resultID]==], new = [==[  if not Guard.CanRead(owner) then return end
  local resultID]==] },
  { id = "GM55", file = "PlayerCodex/Integrations/GroupFinder/RetailMenu.lua", desc = "onSearch: the resultID is not vetted (Names re-vets: the vet-order row)",
    old = [==[  if not Guard.CanRead(resultID) or type(resultID) ~= "number" then return end]==],
    new = [==[  if type(resultID) ~= "number" then return end]==] },
  { id = "GM56", file = "PlayerCodex/Integrations/GroupFinder/RetailMenu.lua", desc = "onSearch: never adds the entries (LFG-026)",
    old = [==[  GroupMenu.Add(root, GroupMenu.Names(resultID))
]==], new = [==[]==] },
  { id = "GM57", file = "PlayerCodex/Integrations/GroupFinder/RetailMenu.lua", desc = "onSearch: paused while chat is locked (SAFE-009: the note flow)",
    old = [==[local function onSearch(owner, root)
]==], new = [==[local function onSearch(owner, root)
  if Guard.IsChatLocked() then return end
]==] },
  { id = "GM58", file = "PlayerCodex/Integrations/GroupFinder/RetailMenu.lua", desc = "onSearch: governed by lfgNotes (LFG-036)",
    old = [==[local function onSearch(owner, root)
]==], new = [==[local function onSearch(owner, root)
  if ns.Store.Setting("lfgNotes") ~= true then return end
]==] },
  { id = "GM59", file = "PlayerCodex/Integrations/GroupFinder/RetailMenu.lua", desc = "onApplicant: paused while chat is locked (SAFE-009)",
    old = [==[local function onApplicant(owner, root)
]==], new = [==[local function onApplicant(owner, root)
  if Guard.IsChatLocked() then return end
]==] },
  { id = "GM60", file = "PlayerCodex/Integrations/GroupFinder/RetailMenu.lua", desc = "onApplicant: the parent is not vetted",
    old = [==[  if not Guard.CanRead(parent) or type(parent) ~= "table" then return end]==], new = [==[  if type(parent) ~= "table" then return end]==] },
  { id = "GM61", file = "PlayerCodex/Integrations/GroupFinder/RetailMenu.lua", desc = "onApplicant: the applicantID is not vetted",
    old = [==[  if not Guard.CanRead(applicantID) or type(applicantID) ~= "number" then return end]==],
    new = [==[  if type(applicantID) ~= "number" then return end]==] },
  { id = "GM62", file = "PlayerCodex/Integrations/GroupFinder/RetailMenu.lua", desc = "onApplicant: an applicantID that is no number is asked for",
    old = [==[  if not Guard.CanRead(applicantID) or type(applicantID) ~= "number" then return end]==],
    new = [==[  if not Guard.CanRead(applicantID) then return end]==] },
  { id = "GM63", file = "PlayerCodex/Integrations/GroupFinder/RetailMenu.lua", desc = "onApplicant: memberIdx vetted only after the call (AC probe)",
    old = [==[  if not Guard.CanRead(memberIdx) or type(memberIdx) ~= "number" then return end
  local name = C_LFGList.GetApplicantMemberInfo(applicantID, memberIdx)]==],
    new = [==[  local name = C_LFGList.GetApplicantMemberInfo(applicantID, memberIdx)
  if not Guard.CanRead(memberIdx) or type(memberIdx) ~= "number" then return end]==] },
  { id = "GM64", file = "PlayerCodex/Integrations/GroupFinder/RetailMenu.lua", desc = "onApplicant: memberIdx from the parent",
    old = [==[parent.applicantID, owner.memberIdx]==], new = [==[parent.applicantID, parent.memberIdx]==] },
  { id = "GM65", file = "PlayerCodex/Integrations/GroupFinder/RetailMenu.lua", desc = "onApplicant: applicantID from the member",
    old = [==[parent.applicantID, owner.memberIdx]==], new = [==[owner.applicantID, owner.memberIdx]==] },
  { id = "GM66", file = "PlayerCodex/Integrations/GroupFinder/RetailMenu.lua", desc = "registers at file load instead of through Init",
    old = [==[ns.Init.Register("GroupMenuRetail", function()
  Menu.ModifyMenu("MENU_LFG_FRAME_SEARCH_ENTRY", onSearch)
  Menu.ModifyMenu("MENU_LFG_FRAME_MEMBER_APPLY", onApplicant)
end)]==], new = [==[Menu.ModifyMenu("MENU_LFG_FRAME_SEARCH_ENTRY", onSearch)
Menu.ModifyMenu("MENU_LFG_FRAME_MEMBER_APPLY", onApplicant)]==] },
  { id = "GM67", file = "PlayerCodex/Integrations/GroupFinder/RetailMenu.lua", desc = "the search tag is never registered",
    old = [==[  Menu.ModifyMenu("MENU_LFG_FRAME_SEARCH_ENTRY", onSearch)
]==], new = [==[]==] },
  { id = "GM68", file = "PlayerCodex/Integrations/GroupFinder/RetailMenu.lua", desc = "the applicant callback is registered unwrapped",
    old = [==[  Menu.ModifyMenu("MENU_LFG_FRAME_MEMBER_APPLY", onApplicant)]==],
    new = [==[  Menu.ModifyMenu("MENU_LFG_FRAME_MEMBER_APPLY", function(...) return onApplicant(...) end)]==] },
  { id = "GM69", file = "PlayerCodex/Integrations/GroupFinder/RetailMenu.lua", desc = "onSearch is never wrapped",
    old = [==[onSearch = Guard.Safe(onSearch)
]==], new = [==[]==] },
  { id = "GM70", file = "PlayerCodex/PlayerCodex_Mainline.toc", desc = "RetailMenu is not in the TOC",
    old = [==[Integrations\GroupFinder\RetailMenu.lua
]==], new = [==[]==] },
  { id = "GM71", file = "PlayerCodex/PlayerCodex_Mainline.toc", desc = "RetailMenu loads before GroupMenu",
    old = [==[Integrations\GroupFinder\GroupMenu.lua
Integrations\GroupFinder\RetailMenu.lua
]==], new = [==[Integrations\GroupFinder\RetailMenu.lua
Integrations\GroupFinder\GroupMenu.lua
]==] },
  { id = "GM72", file = "PlayerCodex/Integrations/Compat/Compat.lua", desc = "Watch: a later watch replaces an earlier one (the pre-M8 bug)",
    old = [==[  local runs = waiting[addon]
  if runs == nil then
    runs = {}
    waiting[addon] = runs
  end]==], new = [==[  local runs = {}
  waiting[addon] = runs]==] },
  { id = "GM73", file = "PlayerCodex/Integrations/Compat/Compat.lua", desc = "Watch: only the first watch is kept",
    old = [==[  runs[#runs + 1] = run]==], new = [==[  if #runs == 0 then runs[1] = run end]==] },
  { id = "GM74", file = "PlayerCodex/Integrations/Compat/Compat.lua", desc = "ADDON_LOADED: the activations in reverse order",
    old = [==[    for _, run in ipairs(runs) do run() end]==], new = [==[    for i = #runs, 1, -1 do runs[i]() end]==] },
  { id = "GM75", file = "PlayerCodex/Integrations/Compat/Compat.lua", desc = "ADDON_LOADED: only the first activation runs",
    old = [==[    for _, run in ipairs(runs) do run() end]==], new = [==[    runs[1]()]==] },
  { id = "GM90", file = "PlayerCodex/Integrations/Compat/Compat.lua", desc = "ADDON_LOADED: the list's timer callback is not a Guard.Safe wrapper",
    old = [==[  C_Timer.After(0, Guard.Safe(function()]==], new = [==[  C_Timer.After(0, (function(f) return f end)(function()]==] },
  { id = "GM76", file = "spec/helpers/static_rules.lua", desc = "menu rule: any MENU_UNIT_ tag passes in Menu.lua, not only the concatenation",
    old = [==[MENU_UNIT_%1%s*%.%.]==], new = [==[MENU_UNIT_]==] },
  { id = "GM77", file = "spec/helpers/static_rules.lua", desc = "menu rule: ModifyMenu passes in every file",
    old = [==[  if not forms then return false end]==], new = [==[  if not forms then return true end]==] },
  { id = "GM78", file = "spec/helpers/static_rules.lua", desc = "menu rule: any MENU_LFG_FRAME_ tag passes in RetailMenu.lua",
    old = [==[MENU_LFG_FRAME_SEARCH_ENTRY%1%s*,]==], new = [==[MENU_LFG_FRAME_]==] },
  { id = "GM79", file = "spec/helpers/static_rules.lua", desc = "menu rule: a file is matched by its folder, not its path",
    old = [==[    if file == rel or file:sub(-(#rel + 1)) == "/" .. rel then return forms end]==],
    new = [==[    if file:find("PlayerCodex/Integrations/", 1, true) then return forms end]==] },
  { id = "GM80", file = "spec/helpers/static_rules.lua", desc = "menu rule: Lua files are not checked",
    old = [==[local LUA_TEXT_RULES = { "send", "font", "hook", "secure", "lib", "menu" }]==],
    new = [==[local LUA_TEXT_RULES = { "send", "font", "hook", "secure", "lib" }]==] },
  { id = "GM81", file = "spec/helpers/static_rules.lua", desc = "menu rule: a longer name (ModifyMenus) counts",
    old = [==[  menu = { word("ModifyMenu") },]==], new = [==[  menu = { "ModifyMenu" },]==] },
  { id = "GM82", file = "spec/helpers/lfg_retail.lua", desc = "fake: the search menu carries a contextData",
    old = [==[fake.openMenu("MENU_LFG_FRAME_SEARCH_ENTRY", row, nil, function]==], new = [==[fake.openMenu("MENU_LFG_FRAME_SEARCH_ENTRY", row, {}, function]==] },
  { id = "GM83", file = "spec/helpers/lfg_retail.lua", desc = "fake: Whisper stays enabled without a leader",
    old = [==[      if not r.leaderName then
        whisper:SetEnabled(false)]==], new = [==[      if false then
        whisper:SetEnabled(false)]==] },
  { id = "GM84", file = "spec/helpers/lfg_retail.lua", desc = "fake: the applicant menu reads the member's own applicantID",
    old = [==[memberInfo(member:GetParent().applicantID, member.memberIdx)]==], new = [==[memberInfo(member.applicantID, member.memberIdx)]==] },
  { id = "GM85", file = "spec/helpers/lfg_retail.lua", desc = "fake: Blizzard's menu read counted as the addon's",
    old = [==[      local r = result(row.resultID)]==], new = [==[      local r = env.C_LFGList.GetSearchResultInfo(row.resultID)]==] },
  { id = "GM86", file = "spec/helpers/apis.lua", desc = "fake: a disabled menu entry keeps its colour",
    old = [==[      if not enabled then
        for _, r in ipairs({ frame:GetRegions() }) do]==], new = [==[      if false then
        for _, r in ipairs({ frame:GetRegions() }) do]==] },
  { id = "GM87", file = "spec/helpers/apis.lua", desc = "fake: every element opens a submenu",
    old = [==[    function d:CanOpenSubmenu() return self:HasElements() end]==], new = [==[    function d:CanOpenSubmenu() return true end]==] },
  { id = "GM88", file = "PlayerCodex/Locales/deDE.lua", desc = "Hidden names is missing in German",
    old = [==[  ["Hidden names"] = "Verborgene Namen",
]==], new = [==[]==] },
  { id = "GM89", file = "spec/tools/check_docs_spec.lua", desc = "DO22: RetailMenu counts as a marker surface",
    old = [==[GroupMenu = true, RetailMenu = true, ForeverMenu = true }]==], new = [==[GroupMenu = true, ForeverMenu = true }]==] },
  -- TASK-033 fresh probes that survived the first pass, each pinned by a new spec, then promoted.
  { id = "GM91", file = "PlayerCodex/Integrations/GroupFinder/RetailMenu.lua", desc = "onApplicant: an owner that is no table is indexed",
    old = [==[  if not Guard.CanRead(owner) or type(owner) ~= "table" then return end
  local parent]==], new = [==[  if not Guard.CanRead(owner) then return end
  local parent]==] },
  { id = "GM92", file = "PlayerCodex/Integrations/GroupFinder/RetailMenu.lua", desc = "onApplicant: a parent that is no table is indexed",
    old = [==[  if not Guard.CanRead(parent) or type(parent) ~= "table" then return end]==], new = [==[  if not Guard.CanRead(parent) then return end]==] },
  { id = "GM93", file = "spec/helpers/static_rules.lua", desc = "menu rule: a path ending in the allowed one's characters passes (no segment boundary)",
    old = [==[file:sub(-(#rel + 1)) == "/" .. rel]==], new = [==[file:sub(-#rel) == rel]==] },
  { id = "GM94", file = "PlayerCodex/Integrations/Menu.lua", desc = "FromName: the own-name check before the no-surname reason",
    old = [==[  if key == nil or not has then
    return { reason = L["Full name unavailable here. Player Codex needs the full first and last name."], display = name }
  end
  if isMe(key) then return nil end]==], new = [==[  if key ~= nil and isMe(key) then return nil end
  if key == nil or not has then
    return { reason = L["Full name unavailable here. Player Codex needs the full first and last name."], display = name }
  end]==] },
  -- TASK-034: the Forever Group Finder menu (FV).
  { id = "FV01", file = "PlayerCodex/Integrations/GroupFinder/ForeverMenu.lua", desc = "populated: the owner check dropped (Review Focus 1 probe)", old = [==[  if row == nil or not rawequal(owner, menuOwner()) then return end]==], new = [==[  if row == nil then return end]==] },
  { id = "FV02", file = "PlayerCodex/Integrations/GroupFinder/ForeverMenu.lua", desc = "populated: runs with no row recorded", old = [==[  if row == nil or not rawequal(owner, menuOwner()) then return end]==], new = [==[  if not rawequal(owner, menuOwner()) then return end]==] },
  { id = "FV03", file = "PlayerCodex/Integrations/GroupFinder/ForeverMenu.lua", desc = "populated: the record not taken (two menus in one click)", old = [==[  recorded = nil
  local isShown = row:IsShown()]==], new = [==[  local isShown = row:IsShown()]==] },
  { id = "FV04", file = "PlayerCodex/Integrations/GroupFinder/ForeverMenu.lua", desc = "populated: a hidden row not refused", old = [==[  if not Guard.CanRead(isShown) or isShown ~= true then return end
]==], new = [==[]==] },
  { id = "FV05", file = "PlayerCodex/Integrations/GroupFinder/ForeverMenu.lua", desc = "populated: IsShown's answer not vetted", old = [==[  if not Guard.CanRead(isShown) or isShown ~= true then return end]==], new = [==[  if isShown ~= true then return end]==] },
  { id = "FV06", file = "PlayerCodex/Integrations/GroupFinder/ForeverMenu.lua", desc = "populated: resultID not vetted (CanRead below its first use)", old = [==[  if not Guard.CanRead(resultID) or type(resultID) ~= "number" then return end]==], new = [==[  if type(resultID) ~= "number" then return end]==] },
  { id = "FV07", file = "PlayerCodex/Integrations/GroupFinder/ForeverMenu.lua", desc = "populated: lock-gated (the note flow broken)", old = [==[  local row = recorded
]==], new = [==[  if ns.Guard.IsChatLocked() then return end
  local row = recorded
]==] },
  { id = "FV08", file = "PlayerCodex/Integrations/GroupFinder/ForeverMenu.lua", desc = "populated: governed by lfgNotes (LFG-036)", old = [==[  local row = recorded
]==], new = [==[  if ns.Store.Setting("lfgNotes") ~= true then return end
  local row = recorded
]==] },
  { id = "FV09", file = "PlayerCodex/Integrations/GroupFinder/ForeverMenu.lua", desc = "menuOwner: SearchEntryDropDown ignored", old = [==[  return browse.SearchEntryDropDown or GetAppropriateTopLevelParent()]==], new = [==[  return GetAppropriateTopLevelParent()]==] },
  { id = "FV10", file = "PlayerCodex/Integrations/GroupFinder/ForeverMenu.lua", desc = "menuOwner: no top-level fallback (the task text's owner)", old = [==[  return browse.SearchEntryDropDown or GetAppropriateTopLevelParent()]==], new = [==[  return browse.SearchEntryDropDown]==] },
  { id = "FV11", file = "PlayerCodex/Integrations/GroupFinder/ForeverMenu.lua", desc = "pre: records every button", old = [==[  if Guard.CanRead(button) and button == "RightButton" then recorded = row end]==], new = [==[  recorded = row]==] },
  { id = "FV12", file = "PlayerCodex/Integrations/GroupFinder/ForeverMenu.lua", desc = "pre: the left button", old = [==[  if Guard.CanRead(button) and button == "RightButton" then recorded = row end]==], new = [==[  if Guard.CanRead(button) and button == "LeftButton" then recorded = row end]==] },
  { id = "FV13", file = "PlayerCodex/Integrations/GroupFinder/ForeverMenu.lua", desc = "pre: the button not vetted", old = [==[  if Guard.CanRead(button) and button == "RightButton" then recorded = row end]==], new = [==[  if button == "RightButton" then recorded = row end]==] },
  { id = "FV14", file = "PlayerCodex/Integrations/GroupFinder/ForeverMenu.lua", desc = "post: the record not cleared", old = [==[local function post()
  recorded = nil
end]==], new = [==[local function post()
end]==] },
  { id = "FV15", file = "PlayerCodex/Integrations/GroupFinder/ForeverMenu.lua", desc = "track: a row hooked again on every update", old = [==[  if hooked[row] then return end
]==], new = [==[]==] },
  { id = "FV16", file = "PlayerCodex/Integrations/GroupFinder/ForeverMenu.lua", desc = "track: the row not vetted", old = [==[  if not Guard.CanRead(row) or type(row) ~= "table" or type(row.HookScript) ~= "function" then return end]==], new = [==[  if type(row) ~= "table" or type(row.HookScript) ~= "function" then return end]==] },
  { id = "FV17", file = "PlayerCodex/Integrations/GroupFinder/ForeverMenu.lua", desc = "track: a non-table row indexed", old = [==[  if not Guard.CanRead(row) or type(row) ~= "table" or type(row.HookScript) ~= "function" then return end]==], new = [==[  if not Guard.CanRead(row) or type(row.HookScript) ~= "function" then return end]==] },
  { id = "FV18", file = "PlayerCodex/Integrations/GroupFinder/ForeverMenu.lua", desc = "track: a row without HookScript called", old = [==[  if not Guard.CanRead(row) or type(row) ~= "table" or type(row.HookScript) ~= "function" then return end]==], new = [==[  if not Guard.CanRead(row) or type(row) ~= "table" then return end]==] },
  { id = "FV19", file = "PlayerCodex/Integrations/GroupFinder/ForeverMenu.lua", desc = "track: records in OnClick, after Blizzard built the menu", old = [==[  row:HookScript("PreClick", pre)]==], new = [==[  row:HookScript("OnClick", pre)]==] },
  { id = "FV20", file = "PlayerCodex/Integrations/GroupFinder/ForeverMenu.lua", desc = "track: no PostClick hook", old = [==[  row:HookScript("PostClick", post)
]==], new = [==[]==] },
  { id = "FV21", file = "PlayerCodex/Integrations/GroupFinder/ForeverMenu.lua", desc = "activate: LFGBrowseFrame not checked", old = [==[  if type(LFGBrowseFrame) ~= "table" then return false, "LFGBrowseFrame" end
]==], new = [==[]==] },
  { id = "FV22", file = "PlayerCodex/Integrations/GroupFinder/ForeverMenu.lua", desc = "activate: the row update not checked", old = [==[  if type(LFGBrowseSearchEntry_Update) ~= "function" then return false, "LFGBrowseSearchEntry_Update" end
]==], new = [==[]==] },
  { id = "FV23", file = "PlayerCodex/Integrations/GroupFinder/ForeverMenu.lua", desc = "activate: Menu.PopulateDescription not checked", old = [==[  if type(Menu) ~= "table" or type(Menu.PopulateDescription) ~= "function" then
    return false, "Menu.PopulateDescription"
  end
]==], new = [==[]==] },
  { id = "FV24", file = "PlayerCodex/Integrations/GroupFinder/ForeverMenu.lua", desc = "activate: GetAppropriateTopLevelParent not checked", old = [==[  if type(GetAppropriateTopLevelParent) ~= "function" then return false, "GetAppropriateTopLevelParent" end
]==], new = [==[]==] },
  { id = "FV25", file = "PlayerCodex/Integrations/GroupFinder/ForeverMenu.lua", desc = "activate: no PopulateDescription hook", old = [==[  hooksecurefunc("LFGBrowseSearchEntry_Update", track)
  hooksecurefunc(Menu, "PopulateDescription", populated)
]==], new = [==[  hooksecurefunc("LFGBrowseSearchEntry_Update", track)
]==] },
  { id = "FV26", file = "PlayerCodex/Integrations/GroupFinder/ForeverMenu.lua", desc = "activate: no row update hook", old = [==[  hooksecurefunc("LFGBrowseSearchEntry_Update", track)
]==], new = [==[]==] },
  { id = "FV27", file = "PlayerCodex/Integrations/GroupFinder/ForeverMenu.lua", desc = "activate: does not report itself on", old = [==[  return true
end]==], new = [==[end]==] },
  { id = "FV28", file = "PlayerCodex/Integrations/GroupFinder/ForeverMenu.lua", desc = "watches another addon", old = [==["Blizzard_GroupFinder_VanillaStyle", activate)]==], new = [==["Blizzard_LookingForGroup", activate)]==] },
  { id = "FV29", file = "PlayerCodex/PlayerCodex_Mainline.toc", desc = "ForeverMenu is not in the TOC", old = [==[Integrations\GroupFinder\ForeverMenu.lua
]==], new = [==[]==] },
  { id = "FV30", file = "PlayerCodex/Integrations/GroupFinder/ForeverMenu.lua", desc = "the row set holds rows strongly", old = [==[local hooked = setmetatable({}, { __mode = "k" })]==], new = [==[local hooked = {}]==] },
  { id = "FV31", file = "PlayerCodex/Integrations/GroupFinder/ForeverMenu.lua", desc = "pre handed to HookScript unwrapped", old = [==[pre = Guard.Safe(pre)]==], new = [==[]==] },
  { id = "FV32", file = "PlayerCodex/Integrations/GroupFinder/ForeverMenu.lua", desc = "populated handed to hooksecurefunc unwrapped", old = [==[populated = Guard.Safe(populated)]==], new = [==[]==] },
  { id = "FV33", file = "spec/helpers/static_rules.lua", desc = "hook rule: the table form in any GroupFinder file", old = [==[  if file:find(TABLE_HOOK_FILE) then rest = rest:gsub(TABLE_HOOK, "") end]==], new = [==[  rest = rest:gsub(TABLE_HOOK, "")]==] },
  { id = "FV34", file = "spec/helpers/static_rules.lua", desc = "hook rule: the table form on any table", old = [==[%(%s*Menu%s*,%s*([\"'])PopulateDescription%1]==], new = [==[%(%s*[%w_]+%s*,%s*([\"'])PopulateDescription%1]==] },
  { id = "FV35", file = "spec/helpers/static_rules.lua", desc = "hook rule: the table form on any method", old = [==[%(%s*Menu%s*,%s*([\"'])PopulateDescription%1]==], new = [==[%(%s*Menu%s*,%s*([\"'])[%w_]+%1]==] },
  { id = "FV36", file = "spec/helpers/static_rules.lua", desc = "HookScript rule: OnShow allowed", old = [==[OnLeave = true, OnHide = true }]==], new = [==[OnLeave = true, OnHide = true, OnShow = true }]==] },
  { id = "FV37", file = "spec/helpers/static_rules.lua", desc = "HookScript rule: the Lists folder not checked", old = [==[, "PlayerCodex/Integrations/Lists/.+%.lua$" }]==], new = [==[ }]==] },
  { id = "FV38", file = "spec/helpers/static_rules.lua", desc = "HookScript rule: the GroupFinder folder not checked", old = [==[{ "PlayerCodex/Integrations/GroupFinder/.+%.lua$", ]==], new = [==[{ ]==] },
  { id = "FV39", file = "spec/helpers/static_rules.lua", desc = "HookScript rule: any literal passes", old = [==[      if M.HOOKSCRIPT_ALLOWED[script] then return "" end]==], new = [==[      return ""]==] },
  { id = "FV40", file = "spec/helpers/static_rules.lua", desc = "HookScript rule: any field mention passes (aliases, dot calls)", old = [==[    rest = rest:gsub("%f[%w_]type%s*%(%s*[%w_]+%.HookScript%s*%)", "")]==], new = [==[    rest = rest:gsub("[%w_]+%.HookScript", "")]==] },
  { id = "FV41", file = "spec/helpers/static_rules.lua", desc = "HookScript rule: every folder checked", old = [==[  if not checked then return {} end
]==], new = [==[]==] },
  { id = "FV42", file = "spec/helpers/lfg_forever.lua", desc = "fake OnClick: a delisted result or the own listing opens the menu", old = [==[    if self.isDelisted or self.hasSelf then return end]==], new = [==[]==] },
  { id = "FV43", file = "spec/helpers/lfg_forever.lua", desc = "fake update: isDelisted and hasSelf not set", old = [==[    self.isDelisted, self.hasSelf = i.isDelisted, i.hasSelf -- :402-403
]==], new = [==[]==] },
  { id = "FV44", file = "spec/helpers/lfg_forever.lua", desc = "fake menu: built for a result that is gone", old = [==[        if r == nil then return end]==], new = [==[]==] },
  { id = "FV45", file = "spec/helpers/lfg_forever.lua", desc = "fake: SearchEntryDropDown defined on 1.60.1", old = [==[      if opts.dropDown then browse.SearchEntryDropDown = fake.newFrame("Frame", nil, browse) end]==], new = [==[      browse.SearchEntryDropDown = fake.newFrame("Frame", nil, browse)]==] },
  { id = "FV46", file = "spec/helpers/lfg_forever.lua", desc = "fake row: OnClick not bound", old = [==[    row.scripts.OnClick = onClick -- :205; no PreClick or PostClick (:202-208)
]==], new = [==[]==] },
  { id = "FV47", file = "spec/helpers/lfg_forever.lua", desc = "fake row: clicks not registered", old = [==[    row:RegisterForClicks("LeftButtonUp", "RightButtonUp") -- OnLoad (Browse.lua:506-509)
]==], new = [==[]==] },
  { id = "FV48", file = "spec/helpers/apis.lua", desc = "fake MenuUtil: a nil owner stays nil", old = [==[      if not owner then owner = g.GetAppropriateTopLevelParent() end
]==], new = [==[]==] },
  { id = "FV49", file = "spec/helpers/apis.lua", desc = "fake MenuUtil: PopulateDescription called directly, not through the table field", old = [==[      g.Menu.PopulateDescription(generator, owner, root, ...)]==], new = [==[      populate(generator, owner, root, ...)]==] },
  { id = "FV50", file = "spec/helpers/apis.lua", desc = "fake PopulateDescription: callbacks for an untagged menu", old = [==[    if not tag then return end
    generated[tag] = { description, owner }]==], new = [==[    generated[tag or "?"] = { description, owner }]==] },
  { id = "FV51", file = "spec/helpers/ui.lua", desc = "fake click: PostClick before OnClick", old = [==[    run(w, "OnClick", button, false)
    run(w, "PostClick", button, false)]==], new = [==[    run(w, "PostClick", button, false)
    run(w, "OnClick", button, false)]==] },
  -- TASK-034 fresh probes that were KILLED (FV52-FV60; FV52 pinned by a new FV-stale spec), promoted.
  { id = "FV52", file = "PlayerCodex/Integrations/GroupFinder/ForeverMenu.lua", desc = "populated: the record taken only after the shown check",
    old = [==[  recorded = nil
  local isShown = row:IsShown()
  if not Guard.CanRead(isShown) or isShown ~= true then return end
]==], new = [==[  local isShown = row:IsShown()
  if not Guard.CanRead(isShown) or isShown ~= true then return end
  recorded = nil
]==] },
  { id = "FV53", file = "PlayerCodex/Integrations/GroupFinder/ForeverMenu.lua", desc = "track: the row never marked hooked",
    old = [==[  hooked[row] = true
]==], new = [==[]==] },
  { id = "FV54", file = "PlayerCodex/Integrations/GroupFinder/ForeverMenu.lua", desc = "track: PostClick runs pre",
    old = [==[  row:HookScript("PostClick", post)]==], new = [==[  row:HookScript("PostClick", pre)]==] },
  { id = "FV55", file = "PlayerCodex/Integrations/GroupFinder/ForeverMenu.lua", desc = "activate: browse not kept",
    old = [==[  browse = LFGBrowseFrame
]==], new = [==[]==] },
  { id = "FV56", file = "PlayerCodex/Integrations/GroupFinder/ForeverMenu.lua", desc = "track handed to hooksecurefunc unwrapped",
    old = [==[track = Guard.Safe(track)]==], new = [==[]==] },
  { id = "FV57", file = "PlayerCodex/Integrations/GroupFinder/ForeverMenu.lua", desc = "post handed to HookScript unwrapped",
    old = [==[post = Guard.Safe(post)]==], new = [==[]==] },
  { id = "FV58", file = "PlayerCodex/Integrations/GroupFinder/ForeverMenu.lua", desc = "menuOwner: UIParent instead of GetAppropriateTopLevelParent()",
    old = [==[  return browse.SearchEntryDropDown or GetAppropriateTopLevelParent()]==],
    new = [==[  return browse.SearchEntryDropDown or UIParent]==] },
  { id = "FV59", file = "PlayerCodex/Integrations/GroupFinder/ForeverMenu.lua", desc = "activate: hooks before the last check",
    old = [==[  if type(GetAppropriateTopLevelParent) ~= "function" then return false, "GetAppropriateTopLevelParent" end
  browse = LFGBrowseFrame
  hooksecurefunc("LFGBrowseSearchEntry_Update", track)
  hooksecurefunc(Menu, "PopulateDescription", populated)
]==], new = [==[  browse = LFGBrowseFrame
  hooksecurefunc("LFGBrowseSearchEntry_Update", track)
  hooksecurefunc(Menu, "PopulateDescription", populated)
  if type(GetAppropriateTopLevelParent) ~= "function" then return false, "GetAppropriateTopLevelParent" end
]==] },
  { id = "FV60", file = "PlayerCodex/Integrations/GroupFinder/ForeverMenu.lua", desc = "track: the row vetted after the hooked lookup",
    old = [==[  if not Guard.CanRead(row) or type(row) ~= "table" or type(row.HookScript) ~= "function" then return end
  if hooked[row] then return end]==],
    new = [==[  if hooked[row] then return end
  if not Guard.CanRead(row) or type(row) ~= "table" or type(row.HookScript) ~= "function" then return end]==] },
  { id = "FV61", file = "PlayerCodex/Integrations/GroupFinder/ForeverMenu.lua", desc = "menuOwner: the top-level parent asked once, in activate",
    old = [==[  browse = LFGBrowseFrame
  hooksecurefunc("LFGBrowseSearchEntry_Update", track)]==],
    new = [==[  browse = LFGBrowseFrame
  local top = GetAppropriateTopLevelParent()
  menuOwner = function() return browse.SearchEntryDropDown or top end
  hooksecurefunc("LFGBrowseSearchEntry_Update", track)]==] },
  { id = "FV62", file = "spec/helpers/apis.lua", desc = "fake GetAppropriateTopLevelParent: always UIParent",
    old = [==[  g.GetAppropriateTopLevelParent = function() return fake.topLevel or g.UIParent end]==],
    new = [==[  g.GetAppropriateTopLevelParent = function() return g.UIParent end]==] },
  -- TASK-038: onboarding (OB).
  { id = "OB01", file = "PlayerCodex/Core/Store.lua", desc = "introSeen defaults to true: nobody sees the card", old = [==[  introSeen = false,
  minimapButton]==], new = [==[  introSeen = true,
  minimapButton]==] },
  { id = "OB02", file = "PlayerCodex/UI/NoteWindow.lua", desc = "feed: no status event", old = [==[  choose(b.status)
  emit("status")]==], new = [==[  choose(b.status)]==] },
  { id = "OB03", file = "PlayerCodex/UI/NoteWindow.lua", desc = "feed: SetText counts as typing", old = [==[  if typedByPlayer(userChanged) then emit("type") end]==], new = [==[  emit("type")]==] },
  { id = "OB04", file = "PlayerCodex/UI/NoteWindow.lua", desc = "feed: userChanged compared unvetted", old = [==[  return Guard.CanRead(userChanged) and userChanged == true]==], new = [==[  return userChanged == true]==] },
  { id = "OB05", file = "PlayerCodex/UI/NoteWindow.lua", desc = "feed: save sent after the close it causes", old = [==[    emit("save")
    frame:Hide()]==], new = [==[    frame:Hide()
    emit("save")]==] },
  { id = "OB06", file = "PlayerCodex/UI/NoteWindow.lua", desc = "feed: no open event from show", old = [==[  field:SetFocus()
  emit("open")
end]==], new = [==[  field:SetFocus()
end]==] },
  { id = "OB07", file = "PlayerCodex/UI/NoteWindow.lua", desc = "feed: reopening the shown key sends no open", old = [==[      field:SetFocus()
      emit("open")
      return true]==], new = [==[      field:SetFocus()
      return true]==] },
  { id = "OB08", file = "PlayerCodex/UI/NoteWindow.lua", desc = "feed: close sent while the window is still shown (Alt+Z)", old = [==[    if state and not frame:IsShown() then emit("close") end]==], new = [==[    if state then emit("close") end]==] },
  { id = "OB09", file = "PlayerCodex/UI/NoteWindow.lua", desc = "feed: close sent by the hide that ends the build", old = [==[    if state and not frame:IsShown() then emit("close") end]==], new = [==[    if not frame:IsShown() then emit("close") end]==] },
  { id = "OB10", file = "PlayerCodex/UI/NoteWindow.lua", desc = "feed: a subscriber is kept unwrapped", old = [==[  if type(cb) == "function" then subscribers[#subscribers + 1] = Guard.Safe(cb) end]==], new = [==[  if type(cb) == "function" then subscribers[#subscribers + 1] = cb end]==] },
  { id = "OB11", file = "PlayerCodex/UI/NoteWindow.lua", desc = "Anchors: the statuses are the first button only", old = [==[  return { statuses = frame.StatusRow, comment = frame.Inset, save = frame.SaveButton }]==], new = [==[  return { statuses = frame.Statuses[1], comment = frame.Inset, save = frame.SaveButton }]==] },
  { id = "OB12", file = "PlayerCodex/UI/Welcome.lua", desc = "card: not in UISpecialFrames", old = [==[  table.insert(UISpecialFrames, name)]==], new = [==[]==] },
  { id = "OB13", file = "PlayerCodex/UI/Welcome.lua", desc = "card: movable", old = [==[  card:SetMovable(false)]==], new = [==[  card:SetMovable(true)]==] },
  { id = "OB14", file = "PlayerCodex/UI/Welcome.lua", desc = "card: a quiet hide (Start tour) records the tour as seen", old = [==[  if quiet or frame:IsShown() then return end]==], new = [==[  if frame:IsShown() then return end]==] },
  { id = "OB15", file = "PlayerCodex/UI/Welcome.lua", desc = "card: the UI hidden around it (Alt+Z) records the tour as seen", old = [==[  if quiet or frame:IsShown() then return end]==], new = [==[  if quiet then return end]==] },
  { id = "OB16", file = "PlayerCodex/UI/Welcome.lua", desc = "card: OnHide reads and writes before the lock check (SAFE-009)", old = [==[  if Guard.IsChatLocked() then return end
  if quiet or frame:IsShown() then return end
  wanted = false
  ns.Tour.Stop(true)]==], new = [==[  if quiet or frame:IsShown() then return end
  wanted = false
  ns.Tour.Stop(true)
  if Guard.IsChatLocked() then return end]==] },
  { id = "OB17", file = "PlayerCodex/UI/Welcome.lua", desc = "card: not restored when the restriction ends", old = [==[  if wanted and ns.Tour.CanShowCard() then show() end]==], new = [==[]==] },
  { id = "OB18", file = "PlayerCodex/UI/Welcome.lua", desc = "card: a restriction does not hide it", old = [==[  if Guard.IsChatLocked() then
    hideQuietly()
    return
  end]==], new = [==[  if Guard.IsChatLocked() then
    return
  end]==] },
  { id = "OB19", file = "PlayerCodex/UI/Welcome.lua", desc = "card: Show draws it while restricted", old = [==[function Welcome.Show()
  if Guard.IsChatLocked() then return end]==], new = [==[function Welcome.Show()]==] },
  { id = "OB20", file = "PlayerCodex/UI/Welcome.lua", desc = "card: the word's budget ignores the icon, the slot passes 40%", old = [==[  local budget = SLOT_MAX - (Marker.ShowIcon() and Icons.SIZES.row + MarkerSlot.GAP or 0)]==], new = [==[  local budget = SLOT_MAX]==] },
  { id = "OB21", file = "PlayerCodex/UI/Welcome.lua", desc = "card: each row its own marker column", old = [==[    row.name:SetPoint("TOPLEFT", EDGE + markerColumn + NAME_GAP, y - 1)]==], new = [==[    row.name:SetPoint("TOPLEFT", EDGE + (row.slot.tex:IsShown() and Icons.SIZES.row or 0) + NAME_GAP, y - 1)]==] },
  { id = "OB22", file = "PlayerCodex/UI/Welcome.lua", desc = "card: the names in a fixed colour, not RAID_CLASS_COLORS", old = [==[    row.name:SetTextColor(Format.ClassColor(row.class))]==], new = [==[    row.name:SetTextColor(1, 0.96, 0.41)]==] },
  { id = "OB23", file = "PlayerCodex/UI/Welcome.lua", desc = "card: the heading in GameFontNormal", old = [==[  heading = text("GameFontNormalLarge", WIDTH - HEADING_X - EDGE)]==], new = [==[  heading = text("GameFontNormal", WIDTH - HEADING_X - EDGE)]==] },
  { id = "OB24", file = "PlayerCodex/UI/Welcome.lua", desc = "card: the notes in gold GameFontNormal", old = [==[  r.note = text("GameFontHighlight", COLUMN - COL1 - COL_GAP)]==], new = [==[  r.note = text("GameFontNormal", COLUMN - COL1 - COL_GAP)]==] },
  { id = "OB25", file = "PlayerCodex/UI/Welcome.lua", desc = "card: Skip left of Start tour", old = [==[  skip:SetPoint("BOTTOMRIGHT", -BUTTON_EDGE, BUTTON_EDGE)
  local start = button(L["Start tour"], onStart)
  start:SetPoint("BOTTOMRIGHT", skip, "BOTTOMLEFT", -BUTTON_GAP, 0)]==], new = [==[  local start = button(L["Start tour"], onStart)
  start:SetPoint("BOTTOMRIGHT", -BUTTON_EDGE, BUTTON_EDGE)
  skip:SetPoint("BOTTOMRIGHT", start, "BOTTOMLEFT", -BUTTON_GAP, 0)]==] },
  { id = "OB26", file = "PlayerCodex/UI/Welcome.lua", desc = "card: the rows start beside the portrait ring", old = [==[local TOP = -84]==], new = [==[local TOP = -40]==] },
  { id = "OB27", file = "PlayerCodex/UI/Welcome.lua", desc = "card: the close button keeps the template's HideUIPanel (refused in combat)", old = [==[  card.CloseButton:SetScript("OnClick", onClose)]==], new = [==[]==] },
  { id = "OB38", file = "PlayerCodex/UI/Tour.lua", desc = "buttons: 4 apart", old = [==[local MIN_BUTTON, BUTTON_GAP, BUTTON_EDGE, BUTTON_H, TEXT_GAP = 84, 8, 12, 22, 12]==], new = [==[local MIN_BUTTON, BUTTON_GAP, BUTTON_EDGE, BUTTON_H, TEXT_GAP = 84, 4, 12, 22, 12]==] },
  { id = "OB39", file = "PlayerCodex/UI/Tour.lua", desc = "Okay, Skip and close end the tour unrecorded", old = [==[local function onClose()
  if Guard.IsChatLocked() then return end
  Tour.Stop(true)]==], new = [==[local function onClose()
  if Guard.IsChatLocked() then return end
  Tour.Stop()]==] },
  { id = "OB40", file = "PlayerCodex/UI/Tour.lua", desc = "Stop(true) records nothing", old = [==[  if seen == true then
    Store.SetSetting("introSeen", true)]==], new = [==[  if seen == false then
    Store.SetSetting("introSeen", true)]==] },
  { id = "OB41", file = "PlayerCodex/UI/Tour.lua", desc = "probe: Start tour records the tour as seen (a /reload mid-tour would not show the card)", old = [==[  Welcome.Hide()
  WhatsNew.Hide()
  cardDue = false]==], new = [==[  Welcome.Hide()
  WhatsNew.Hide()
  Store.SetSetting("introSeen", true)
  cardDue = false]==] },
  { id = "OB42", file = "PlayerCodex/UI/Tour.lua", desc = "probe: Start from the card in combat shows step 1 at once (no combat wait)", old = [==[  if inCombat() then
    waiting = true
    hideCard()]==], new = [==[  if false then
    waiting = true
    hideCard()]==] },
  { id = "OB43", file = "PlayerCodex/UI/Tour.lua", desc = "Start leaves the welcome card shown", old = [==[  if Guard.IsChatLocked() then return end
  Welcome.Hide()]==], new = [==[  if Guard.IsChatLocked() then return end]==] },
  { id = "OB44", file = "PlayerCodex/UI/Tour.lua", desc = "auto-show: combat is not waited out", old = [==[  if Guard.IsChatLocked() then return end
  if inCombat() then return end
  if step and waiting then]==], new = [==[  if Guard.IsChatLocked() then return end
  if step and waiting then]==] },
  { id = "OB45", file = "PlayerCodex/UI/Tour.lua", desc = "auto-show: before the world was entered", old = [==[  if not (cardDue and entered) then return end]==], new = [==[  if not cardDue then return end]==] },
  { id = "OB46", file = "PlayerCodex/UI/Tour.lua", desc = "auto-show: due again after showing", old = [==[  cardDue = false
  if Store.Setting("introSeen") == false then]==], new = [==[  if Store.Setting("introSeen") == false then]==] },
  { id = "OB47", file = "PlayerCodex/UI/Tour.lua", desc = "auto-show: introSeen not asked", old = [==[  if Store.Setting("introSeen") == false then
]==], new = [==[  if Store.Count() == 0 then
]==] },
  { id = "OB48", file = "PlayerCodex/UI/Tour.lua", desc = "auto-show: a locked world entry is forgotten", old = [==[  if Guard.IsChatLocked() then
    entered = true
    return
  end]==], new = [==[  if Guard.IsChatLocked() then
    return
  end]==] },
  { id = "OB49", file = "PlayerCodex/UI/Tour.lua", desc = "auto-show: the combat check before the lock check (SAFE-009)", old = [==[  if Guard.IsChatLocked() then return end
  if inCombat() then return end]==], new = [==[  if inCombat() then return end
  if Guard.IsChatLocked() then return end]==] },
  { id = "OB50", file = "PlayerCodex/UI/Tour.lua", desc = "auto-show: scheduled while locked", old = [==[    entered = true
    return
  end
  entered = true]==], new = [==[    entered = true
  end
  entered = true]==] },
  { id = "OB51", file = "PlayerCodex/UI/Tour.lua", desc = "lock: the callout stays shown", old = [==[    hideCard()
    if opened.menu then ExampleMenu.Hide() end]==], new = [==[    if opened.menu then ExampleMenu.Hide() end]==] },
  { id = "OB53", file = "PlayerCodex/UI/Tour.lua", desc = "unlock: the callout is not shown again", old = [==[  if not inCombat() then
    if step and waiting then
      waiting = false
      showStep()]==], new = [==[  if not inCombat() then
    if false then
      waiting = false
      showStep()]==] },
  { id = "OB55", file = "PlayerCodex/UI/Tour.lua", desc = "feed heard while locked", old = [==[local function onNote(event)
  if Guard.IsChatLocked() then return end]==], new = [==[local function onNote(event)]==] },
  { id = "OB57", file = "PlayerCodex/UI/Tour.lua", desc = "anchor: a hidden frame is used", old = [==[  if not okShown or not Guard.CanRead(shown) or shown ~= true then return nil end]==], new = [==[  if not okShown or not Guard.CanRead(shown) then return nil end]==] },
  { id = "OB58", file = "PlayerCodex/UI/Tour.lua", desc = "anchor: an unreadable shown state is used", old = [==[  if not okShown or not Guard.CanRead(shown) or shown ~= true then return nil end]==], new = [==[  if not okShown then return nil end]==] },
  { id = "OB59", file = "PlayerCodex/UI/Tour.lua", desc = "anchor: an off-screen frame is used", old = [==[  if a.r <= 0 or a.l >= sw or a.t <= 0 or a.b >= sh then return nil end]==], new = [==[]==] },
  { id = "OB60", file = "PlayerCodex/UI/Tour.lua", desc = "anchor: GetRect taken in UIParent units (the frame's scale ignored)", old = [==[  local s = scale / base -- GetRect is in f's own scale]==], new = [==[  local s = 1]==] },
  { id = "OB62", file = "PlayerCodex/UI/Tour.lua", desc = "placement: left tried before right", old = [==[local SIDES = { "right", "left", "above", "below" }]==], new = [==[local SIDES = { "left", "right", "above", "below" }]==] },
  { id = "OB63", file = "PlayerCodex/UI/Tour.lua", desc = "placement: the callout over the anchor's edge", old = [==[  local midX, midY, off = (a.l + a.r) / 2, (a.b + a.t) / 2, GAP + depth]==], new = [==[  local midX, midY, off = (a.l + a.r) / 2, (a.b + a.t) / 2, -GAP]==] },
  { id = "OB64", file = "PlayerCodex/UI/Tour.lua", desc = "placement: no slide, straight to the centre", old = [==[    if side == "right" or side == "left" then y = clamp(y, 0, sh - h) else x = clamp(x, 0, sw - w) end]==], new = [==[]==] },
  { id = "OB65", file = "PlayerCodex/UI/Tour.lua", desc = "placement: a slide along the wrong axis", old = [==[    if side == "right" or side == "left" then y = clamp(y, 0, sh - h) else x = clamp(x, 0, sw - w) end]==], new = [==[    if side == "right" or side == "left" then x = clamp(x, 0, sw - w) else y = clamp(y, 0, sh - h) end]==] },
  { id = "OB66", file = "PlayerCodex/UI/Tour.lua", desc = "arrow: shown wherever there is a side", old = [==[  if not side or mid < from + ARROW_HALF or mid > to - ARROW_HALF then]==], new = [==[  if not side then]==] },
  { id = "OB67", file = "PlayerCodex/UI/Tour.lua", desc = "arrow: no half-width margin at the edge's ends", old = [==[local ARROW_HALF = ARROW_LONG / 2]==], new = [==[local ARROW_HALF = 0]==] },
  { id = "OB68", file = "PlayerCodex/UI/Tour.lua", desc = "arrow: pointing away on the right side", old = [==[  right = { degrees = 90, x = -4, y = 0 }, left = { degrees = 270, x = 4, y = 0 },]==], new = [==[  right = { degrees = 270, x = -4, y = 0 }, left = { degrees = 90, x = 4, y = 0 },]==] },
  { id = "OB69", file = "PlayerCodex/UI/Tour.lua", desc = "layer: MEDIUM strata, under the Options window", old = [==[  callout:SetFrameStrata("DIALOG")]==], new = [==[  callout:SetFrameStrata("MEDIUM")]==] },
  { id = "OB70", file = "PlayerCodex/UI/Tour.lua", desc = "layer: the callout takes the keyboard (Esc)", old = [==[  callout:EnableKeyboard(false)]==], new = [==[  callout:EnableKeyboard(true)]==] },
  { id = "OB71", file = "PlayerCodex/UI/Tour.lua", desc = "templates: the switch inverted", old = [==[  callout = CreateFrame("Frame", NAME, UIParent, glowBox and "GlowBoxTemplate" or "TooltipBackdropTemplate")]==], new = [==[  callout = CreateFrame("Frame", NAME, UIParent, glowBox and "TooltipBackdropTemplate" or "GlowBoxTemplate")]==] },
  { id = "OB72", file = "PlayerCodex/UI/Tour.lua", desc = "templates: the arrow's template not asked", old = [==[  glowBox = defined("GlowBoxTemplate") and defined("GlowBoxArrowTemplate")]==], new = [==[  glowBox = defined("GlowBoxTemplate")]==] },
  { id = "OB73", file = "PlayerCodex/UI/Tour.lua", desc = "callout text wraps at 240", old = [==[local TEXT_WIDTH, PAD, PAD_RIGHT, PAD_TOP = 220, 16, 32, 14]==], new = [==[local TEXT_WIDTH, PAD, PAD_RIGHT, PAD_TOP = 240, 16, 32, 14]==] },
  { id = "OB74", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "settings: the tour button 12 under the status lines", old = [==[  tour:SetPoint("TOPLEFT", child, "TOPLEFT", LABEL_X, bottom - SECTION_GAP)]==], new = [==[  tour:SetPoint("TOPLEFT", child, "TOPLEFT", LABEL_X, bottom - 12)]==] },
  { id = "OB75", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "settings: the import block keeps its place over the button", old = [==[  bottom = bottom - SECTION_GAP - tour:GetHeight()]==], new = [==[]==] },
  { id = "OB76", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "settings: the button starts the tour in combat", old = [==[  if Guard.IsChatLocked() or inCombat() then return end
  ns.Tour.Start()]==], new = [==[  if Guard.IsChatLocked() then return end
  ns.Tour.Start()]==] },
  { id = "OB77", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "settings: the button stays enabled in combat", old = [==[  elseif inCombat() then]==], new = [==[  elseif false then]==] },
  { id = "OB78", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "settings: no refresh on entering combat", old = [==[  frame:RegisterEvent("PLAYER_REGEN_DISABLED")]==], new = [==[]==] },
  { id = "OB79", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "settings: the button wider than the column", old = [==[  tour:SetWidth(math.min(COLUMN - 2 * LABEL_X, math.max(MIN_BUTTON, tour:GetWidth())))]==], new = [==[  tour:SetWidth(math.max(MIN_BUTTON, tour:GetWidth()))]==] },
  { id = "OB80", file = "PlayerCodex/Integrations/Slash.lua", desc = "slash: tour only in lower case", old = [==[  if Util.fold(text) == TOUR then return startTour() end]==], new = [==[  if text == TOUR then return startTour() end]==] },
  { id = "OB81", file = "PlayerCodex/Integrations/Slash.lua", desc = "slash: tour starts in combat", old = [==[  if inCombat() then return say(L["Paused during combat. Back when it ends."]) end
  ns.Tour.Start()]==], new = [==[  ns.Tour.Start()]==] },
  { id = "OB82", file = "PlayerCodex/Integrations/Slash.lua", desc = "slash: tour starts while restricted", old = [==[local function startTour()
  if Guard.IsChatLocked() then return say(L["Paused while Blizzard restricts addons. Back when it ends."]) end]==], new = [==[local function startTour()]==] },
  { id = "OB83", file = "PlayerCodex/Integrations/Slash.lua", desc = "slash: the help lacks the tour line", old = [==[  print("  " .. Locale.format("%s %s: show the tour again", Slash.COMMAND, TOUR))]==], new = [==[]==] },
  { id = "OB84", file = "spec/helpers/ui.lua", desc = "fake: InCombatLockdown reads true during PLAYER_REGEN_DISABLED", old = [==[    fake.fire("PLAYER_REGEN_DISABLED")
    combat = true]==], new = [==[    combat = true
    fake.fire("PLAYER_REGEN_DISABLED")]==] },
  { id = "OB85", file = "spec/helpers/ui.lua", desc = "fake: GetRect ignores the region's scale", old = [==[  return l / s, b / s, (r - l) / s, (t - b) / s]==], new = [==[  return l, b, r - l, t - b]==] },
  { id = "OB86", file = "spec/helpers/ui.lua", desc = "fake: a keyboard frame does not keep Escape", old = [==[    local keys = fake.find(function(w) return w.keyboard == true and w:IsVisible() end)]==], new = [==[    local keys = nil]==] },
  { id = "OB87", file = "spec/helpers/ui.lua", desc = "fake: GetTemplateInfo ignores withoutTemplates", old = [==[      if fake.missingTemplates[name] or not ui.TEMPLATES[name] then return end]==], new = [==[      if not ui.TEMPLATES[name] then return end]==] },
  { id = "OB88", file = "spec/helpers/ui.lua", desc = "fake: SetClampedTextureRotation keeps the size", old = [==[    if degrees == 0 or degrees == 180 then t:SetSize(t.origWidth, t.origHeight) else t:SetSize(t.origHeight, t.origWidth) end]==], new = [==[    t:SetSize(t.origWidth, t.origHeight)]==] },
  { id = "OB89", file = "spec/helpers/ui.lua", desc = "fake: a disabled button keeps its normal font", old = [==[function W:Disable() self.enabled = false; buttonFont(self) end]==], new = [==[function W:Disable() self.enabled = false end]==] },
  { id = "OB90", file = "spec/helpers/ui.lua", desc = "fake: the target frame shown with no target", old = [==[  g.TargetFrame.shown = false]==], new = [==[]==] },
  -- TASK-038 probes promoted (MUTATION_LOG): the restore redraws; the anchor's rect in UIParent units.
  { id = "OB91", file = "PlayerCodex/UI/Welcome.lua", desc = "the restore after a restriction shows the card without redrawing it", old = [==[  if wanted and ns.Tour.CanShowCard() then show() end]==], new = [==[  if wanted and ns.Tour.CanShowCard() then frame:Show() end]==] },
  { id = "OB92", file = "PlayerCodex/UI/Tour.lua", desc = "anchor: UIParent's effective scale ignored (a UI scale other than 1 misplaces the callout)", old = [==[  local base = number(UIParent:GetEffectiveScale())]==], new = [==[  local base = 1]==] },
  -- TASK-038 validation fixes (MUTATION_LOG): two survivors pinned, the PvP instance guard, the combat restore and mouse.
  { id = "OB93", file = "PlayerCodex/UI/Welcome.lua", desc = "Welcome.Hide keeps the card wanted (a restriction cycle after Start tour redraws it over the tour)", old = [==[function Welcome.Hide()
  wanted = false
]==], new = [==[function Welcome.Hide()
]==] },
  { id = "OB95", file = "PlayerCodex/UI/Tour.lua", desc = "auto-show: opens in a battleground or an arena", old = [==[  if inPvP() then return end -- stays due
]==], new = [==[]==] },
  { id = "OB96", file = "PlayerCodex/UI/Tour.lua", desc = "pvp guard: only battlegrounds, not arenas", old = [==[  return kind == "pvp" or kind == "arena"]==], new = [==[  return kind == "pvp"]==] },
  { id = "OB97", file = "PlayerCodex/UI/Tour.lua", desc = "pvp guard: only arenas, not battlegrounds", old = [==[  return kind == "pvp" or kind == "arena"]==], new = [==[  return kind == "arena"]==] },
  { id = "OB98", file = "PlayerCodex/UI/Tour.lua", desc = "pvp guard: the card is no longer due after the skipped try", old = [==[  if inPvP() then return end -- stays due
  cardDue = false]==], new = [==[  cardDue = false
  if inPvP() then return end]==] },
  { id = "OB99", file = "PlayerCodex/UI/Tour.lua", desc = "pvp guard: an unreadable or missing instance type counts as open ground", old = [==[or type(kind) ~= "string" then return true end]==], new = [==[or type(kind) ~= "string" then return false end]==] },
  { id = "OB100", file = "PlayerCodex/UI/Tour.lua", desc = "pvp guard: IsInInstance not called under pcall", old = [==[  local ok, _, kind = pcall(IsInInstance)]==], new = [==[  local ok, _, kind = true, IsInInstance()]==] },
  { id = "OB101", file = "PlayerCodex/UI/Welcome.lua", desc = "card restore after a restriction ignores combat and battlegrounds", old = [==[  if wanted and ns.Tour.CanShowCard() then show() end]==], new = [==[  if wanted then show() end]==] },
  { id = "OB102", file = "PlayerCodex/UI/Tour.lua", desc = "combat end: the card a restriction hid is not restored", old = [==[  Welcome.Restore() -- a card a restriction hid while combat was on
]==], new = [==[]==] },
  { id = "OB103", file = "PlayerCodex/UI/Welcome.lua", desc = "Welcome.Restore ignores combat and battlegrounds", old = [==[  if wanted and not frame:IsShown() and ns.Tour.CanShowCard() then show() end]==], new = [==[  if wanted and not frame:IsShown() then show() end]==] },
  { id = "OB107", file = "PlayerCodex/UI/Welcome.lua", desc = "card drawn in combat takes the mouse", old = [==[  frame:EnableMouse(not ns.Tour.InCombat())]==], new = [==[  frame:EnableMouse(true)]==] },
  { id = "OB109", file = "PlayerCodex/UI/Welcome.lua", desc = "Welcome.SetMouse does nothing", old = [==[  if frame then frame:EnableMouse(on) end]==], new = [==[]==] },
  { id = "OB110", file = "PlayerCodex/UI/Tour.lua", desc = "CanShowCard ignores combat", old = [==[  return not inCombat() and not inPvP()]==], new = [==[  return not inPvP()]==] },
  { id = "OB111", file = "PlayerCodex/UI/Tour.lua", desc = "CanShowCard ignores battlegrounds", old = [==[  return not inCombat() and not inPvP()]==], new = [==[  return not inCombat()]==] },
  { id = "OB112", file = "PlayerCodex/UI/Welcome.lua", desc = "Welcome.Restore shows a card that was not wanted (skipped)", old = [==[  if wanted and not frame:IsShown() and]==], new = [==[  if not frame:IsShown() and]==] },
  { id = "OB113", file = "PlayerCodex/UI/Welcome.lua", desc = "Welcome.Restore reads before the lock check (SAFE-009)", old = [==[function Welcome.Restore()
  if Guard.IsChatLocked() then return end
]==], new = [==[function Welcome.Restore()
]==] },
  { id = "OB114", file = "PlayerCodex/UI/Tour.lua", desc = "auto-show: IsInInstance read before the lock check on a world entry (SAFE-009)", old = [==[local function onEvent(_, event)
  if Guard.IsChatLocked() then]==], new = [==[local function onEvent(_, event)
  inPvP()
  if Guard.IsChatLocked() then]==] },
  -- TASK-040: import registry (IR), its dropdown block, empty state and dropdown fakes.
  { id = "IR01", file = "PlayerCodex/Core/Import.lua", desc = "Register: a second source with the same id is kept", old = [==[    or type(source.clients) ~= "table" or type(source.Read) ~= "function" or byId[source.id] ~= nil then]==], new = [==[    or type(source.clients) ~= "table" or type(source.Read) ~= "function" then]==] },
  { id = "IR02", file = "PlayerCodex/Core/Import.lua", desc = "Register: a source without Read is kept", old = [==[    or type(source.clients) ~= "table" or type(source.Read) ~= "function" or byId[source.id] ~= nil then]==], new = [==[    or type(source.clients) ~= "table" or byId[source.id] ~= nil then]==] },
  { id = "IR03", file = "PlayerCodex/Core/Import.lua", desc = "Register: a source without a folder is kept", old = [==[  if type(source) ~= "table" or not named(source.id) or not named(source.folder) or not named(source.label)]==], new = [==[  if type(source) ~= "table" or not named(source.id) or not named(source.label)]==] },
  { id = "IR04", file = "PlayerCodex/Core/Import.lua", desc = "SOURCES: newest first, not the TOC order", old = [==[  Import.SOURCES[#Import.SOURCES + 1] = s]==], new = [==[  table.insert(Import.SOURCES, 1, s)]==] },
  { id = "IR05", file = "PlayerCodex/Core/Import.lua", desc = "Register: every source counts as on both clients", old = [==[    clients = { forever = source.clients.forever == true, retail = source.clients.retail == true } }]==], new = [==[    clients = { forever = true, retail = true } }]==] },
  { id = "IR06", file = "PlayerCodex/Core/Import.lua", desc = "uncolor: colour codes kept (IMP-025)", old = [==[  if s:find("^c%x%x%x%x%x%x%x%x", at) then return 9 end]==], new = [==[  if false then return 9 end]==] },
  { id = "IR07", file = "PlayerCodex/Core/Import.lua", desc = "uncolor: an escaped pipe is stripped too", old = [==[      if (b - a + 1) % 2 == 0 then -- even: the pipes are escaped text, the code stays]==], new = [==[      if false then -- even: the pipes are escaped text, the code stays]==] },
  { id = "IR08", file = "PlayerCodex/Core/Import.lua", desc = "Plan: comments not cut to 1000", old = [==[    comment = cut(uncolor(comment:sub(1, COMMENT_RAW)), Store.MAX_COMMENT)]==], new = [==[    comment = uncolor(comment:sub(1, COMMENT_RAW))]==] },
  { id = "IR09", file = "PlayerCodex/Core/Import.lua", desc = "cut: one character short", old = [==[      if count > n then return s:sub(1, i - 1) end]==], new = [==[      if count >= n then return s:sub(1, i - 1) end]==] },
  { id = "IR10", file = "PlayerCodex/Core/Import.lua", desc = "cut: multi-byte text under 4n bytes is not cut", old = [==[  if #s <= n then return s end -- no more characters than bytes]==], new = [==[  if #s <= 4 * n then return s end -- no more characters than bytes]==] },
  { id = "IR11", file = "PlayerCodex/Core/Import.lua", desc = "part: no length limit (a megabyte name reaches Names)", old = [==[  if #v > LONGEST then return false end]==], new = [==[]==] },
  { id = "IR12", file = "PlayerCodex/Core/Import.lua", desc = "part: not vetted (DR-010)", old = [==[  if not Guard.CanRead(v) then return false end]==], new = [==[]==] },
  { id = "IR13", file = "PlayerCodex/Core/Import.lua", desc = "part: a name that is no string is used", old = [==[  if type(v) ~= "string" or #v > LONGEST_RAW then return false end]==], new = [==[  if #v > LONGEST_RAW then return false end]==] },
  { id = "IR14", file = "PlayerCodex/Core/Import.lua", desc = "entryOf: a refused second reaches Names", old = [==[  if not name or second == false then return nil end]==], new = [==[  if not name then return nil end]==] },
  { id = "IR15", file = "PlayerCodex/Core/Import.lua", desc = "entryOf: an unknown status is imported", old = [==[  if not Guard.CanRead(status) or STATUSES[status] == nil or not Guard.CanRead(comment) then return nil end]==], new = [==[  if not Guard.CanRead(status) or not Guard.CanRead(comment) then return nil end]==] },
  { id = "IR16", file = "PlayerCodex/Core/Import.lua", desc = "entryOf: a comment that is no string becomes empty", old = [==[    comment = cut(uncolor(comment:sub(1, COMMENT_RAW)), Store.MAX_COMMENT)
  else
    return nil]==], new = [==[    comment = cut(uncolor(comment:sub(1, COMMENT_RAW)), Store.MAX_COMMENT)
  else
    comment = ""]==] },
  { id = "IR17", file = "PlayerCodex/Core/Import.lua", desc = "Plan: a duplicate key is imported again (IMP-008)", old = [==[    elseif seen[key] then]==], new = [==[    elseif false then]==] },
  { id = "IR18", file = "PlayerCodex/Core/Import.lua", desc = "Plan: an existing note is planned over (IMP-007)", old = [==[      if store.Get(key) ~= nil then]==], new = [==[      if false then]==] },
  { id = "IR19", file = "PlayerCodex/Core/Import.lua", desc = "Plan: found leaves out the shared count", old = [==[    + plan.skippedShared + plan.skippedIgnored]==], new = [==[    + plan.skippedIgnored]==] },
  { id = "IR20", file = "PlayerCodex/Core/Import.lua", desc = "Plan: the source's shared count is dropped", old = [==[skippedShared = counted(counts, "shared"),]==], new = [==[skippedShared = 0,]==] },
  { id = "IR21", file = "PlayerCodex/Core/Import.lua", desc = "Plan: the source's ignored count is dropped", old = [==[    skippedIgnored = counted(counts, "ignored") }]==], new = [==[    skippedIgnored = 0 }]==] },
  { id = "IR22", file = "PlayerCodex/Core/Import.lua", desc = "counted: no upper bound", old = [==[n % 1 == 0 and n >= 0 and n <= Import.MAX_READS then]==], new = [==[n % 1 == 0 and n >= 0 then]==] },
  { id = "IR23", file = "PlayerCodex/Core/Import.lua", desc = "counted: a negative count is kept", old = [==[n % 1 == 0 and n >= 0 and n <= Import.MAX_READS then]==], new = [==[n % 1 == 0 and n <= Import.MAX_READS then]==] },
  { id = "IR24", file = "PlayerCodex/Core/Import.lua", desc = "counted: a fraction is kept", old = [==[type(n) == "number" and n % 1 == 0 and n >= 0]==], new = [==[type(n) == "number" and n >= 0]==] },
  { id = "IR25", file = "PlayerCodex/Core/Import.lua", desc = "eachRow: no read bound", old = [==[  for i = 1, Import.MAX_READS do
    local row = rawget(rows, i)]==], new = [==[  for i = 1, math.huge do
    local row = rawget(rows, i)]==] },
  { id = "IR26", file = "PlayerCodex/Core/Import.lua", desc = "eachRow: rows read by a plain index (a metamethod runs)", old = [==[    local row = rawget(rows, i)]==], new = [==[    local row = rows[i]]==] },
  { id = "IR27", file = "PlayerCodex/Core/Import.lua", desc = "eachRow: an unreadable row ends the list", old = [==[    if Guard.CanRead(row) and row == nil then return end]==], new = [==[    if not Guard.CanRead(row) or row == nil then return end]==] },
  { id = "IR28", file = "PlayerCodex/Core/Import.lua", desc = "Apply: writes while restricted (IMP-003)", old = [==[  if Guard.IsChatLocked() then return nil end]==], new = [==[]==] },
  { id = "IR29", file = "PlayerCodex/Core/Import.lua", desc = "Apply: every note saved as Character Notes' (IMP-027)", old = [==[comment = e.comment, source = sourceId }) then]==], new = [==[comment = e.comment, source = "characternotes" }) then]==] },
  { id = "IR30", file = "PlayerCodex/Core/Import.lua", desc = "loaded: the answer is not vetted (DR-010)", old = [==[  return ok and Guard.CanRead(on) and on == true]==], new = [==[  return ok and on == true]==] },
  { id = "IR31", file = "PlayerCodex/Core/Import.lua", desc = "loaded: any truthy answer counts", old = [==[  return ok and Guard.CanRead(on) and on == true]==], new = [==[  return ok and Guard.CanRead(on) and on ~= nil and on ~= false]==] },
  { id = "IR32", file = "PlayerCodex/Core/Import.lua", desc = "availability: the lock is not a reason", old = [==[  if locked then return false, L["Paused while Blizzard restricts addons. Back when it ends."] end]==], new = [==[]==] },
  { id = "IR33", file = "PlayerCodex/Core/Import.lua", desc = "availability: the client is not checked (iWillRemember on Retail)", old = [==[  if s.clients[clientOf().id] ~= true then]==], new = [==[  if false then]==] },
  { id = "IR34", file = "PlayerCodex/Core/Import.lua", desc = "availability: an addon that is not loaded is enabled", old = [==[  if not loaded(s.folder) then]==], new = [==[  if false then]==] },
  { id = "IR35", file = "PlayerCodex/Core/Import.lua", desc = "list: the lock is never asked", old = [==[  local locked = Guard.IsChatLocked()]==], new = [==[  local locked = false]==] },
  { id = "IR36", file = "PlayerCodex/Core/Import.lua", desc = "read: a raising Read errors", old = [==[  local ok, rows, counts = pcall(s.Read, client)]==], new = [==[  local ok, rows, counts = true, s.Read(client)]==] },
  { id = "IR37", file = "PlayerCodex/Core/Import.lua", desc = "state: enabled with nothing found", old = [==[  return found > 0, Locale.plural(found, "%d notes found in %s", Locale.number(found), s.label),]==], new = [==[  return true, Locale.plural(found, "%d notes found in %s", Locale.number(found), s.label),]==] },
  { id = "IR38", file = "PlayerCodex/Core/Import.lua", desc = "state: the found line always green", old = [==[    found > 0 and "positive" or nil]==], new = [==[    "positive"]==] },
  { id = "IR39", file = "PlayerCodex/Core/Import.lua", desc = "state: reads while restricted (SAFE-009)", old = [==[  if Guard.IsChatLocked() then return false end
  local s = byId[id]]==], new = [==[  local s = byId[id]]==] },
  { id = "IR40", file = "PlayerCodex/Core/Import.lua", desc = "start: a disabled source is read and previewed", old = [==[  if s == nil or not availability(s, false) then return end]==], new = [==[  if s == nil then return end]==] },
  { id = "IR41", file = "PlayerCodex/Core/Import.lua", desc = "start: previews with nothing new", old = [==[  if #plan.toImport == 0 then]==], new = [==[  if false then]==] },
  { id = "IR42", file = "PlayerCodex/Core/Import.lua", desc = "foundOf: the source's counts left out (State disagrees with Plan)", old = [==[  for _, field in ipairs(COUNTS) do found = found + counted(counts, field) end]==], new = [==[]==] },
  { id = "IR43", file = "PlayerCodex/Core/Import.lua", desc = "clientOf: Forever taken for Retail", old = [==[  return { id = Client.IS_FOREVER and "forever" or "retail", surnames = Client.UsesSurnames() }]==], new = [==[  return { id = "retail", surnames = Client.UsesSurnames() }]==] },
  { id = "IR44", file = "PlayerCodex/Core/Importers/CharacterNotes.lua", desc = "secondOf: a Forever bucket becomes a surname (IMP-009)", old = [==[  if surnames or type(name) ~= "string" or hasRealm(name) then return nil end]==], new = [==[  if type(name) ~= "string" or hasRealm(name) then return nil end]==] },
  { id = "IR45", file = "PlayerCodex/Core/Importers/CharacterNotes.lua", desc = "hasRealm: a blank realm counts as written (IMP-013)", old = [==[  return realm ~= nil and realm:find("[^%s%-%.]") ~= nil]==], new = [==[  return realm ~= nil]==] },
  { id = "IR46", file = "PlayerCodex/Core/Importers/CharacterNotes.lua", desc = "read: an entry with nothing readable becomes a row (IMP-012)", old = [==[    if comment == nil and status == nil then]==], new = [==[    if false then]==] },
  { id = "IR47", file = "PlayerCodex/Core/Importers/CharacterNotes.lua", desc = "read: an invalid entry is not counted", old = [==[      invalid = invalid + 1]==], new = [==[      invalid = invalid]==] },
  { id = "IR48", file = "PlayerCodex/Core/Importers/CharacterNotes.lua", desc = "registered under another folder than the addon's", old = [==[Import.Register({ id = "characternotes", folder = "CharacterNotes", label = "Character Notes",]==], new = [==[Import.Register({ id = "characternotes", folder = "Character Notes", label = "Character Notes",]==] },
  { id = "IR49", file = "PlayerCodex/Core/Importers/CharacterNotes.lua", desc = "read: the client's form is ignored", old = [==[  local surnames = type(client) == "table" and client.surnames == true]==], new = [==[  local surnames = false]==] },
  { id = "IR50", file = "PlayerCodex/Core/Importers/CharacterNotes.lua", desc = "probe: rawget replaced by a plain index (realm)", old = [==[  local realms = tableOf(cnDB) and tableOf(rawget(cnDB, "realm"))]==], new = [==[  local realms = tableOf(cnDB) and tableOf(cnDB.realm)]==] },
  { id = "IR51", file = "PlayerCodex/Core/Importers/CharacterNotes.lua", desc = "probe: rawget replaced by a plain index (a ratings-only name)", old = [==[        visit(bucket, name, notes and rawget(notes, name), ratings and rawget(ratings, name))]==], new = [==[        visit(bucket, name, notes and notes[name], ratings and rawget(ratings, name))]==] },
  { id = "IR52", file = "PlayerCodex/UI/Dialogs.lua", desc = "preview: a reason line for a 0", old = [==[  if type(n) ~= "number" or n <= 0 then return "" end]==], new = [==[  if type(n) ~= "number" then return "" end]==] },
  { id = "IR53", file = "PlayerCodex/UI/Dialogs.lua", desc = "preview: the reason lines in white", old = [==[  return "\n" .. colored(text, muted.r, muted.g, muted.b)]==], new = [==[  return "\n" .. text]==] },
  { id = "IR54", file = "PlayerCodex/UI/Dialogs.lua", desc = "preview: Character Notes named whatever the source", old = [==["Found %d notes in %s.", Locale.number(plan.found), addon)]==], new = [==["Found %d notes in %s.", Locale.number(plan.found), "Character Notes")]==] },
  { id = "IR55", file = "PlayerCodex/UI/Dialogs.lua", desc = "preview: the duplicates line shows the unreadable count", old = [==[skipLine(plan.skippedDuplicates, Locale.plural(plan.skippedDuplicates,]==], new = [==[skipLine(plan.skippedDuplicates, Locale.plural(plan.skippedInvalid,]==] },
  { id = "IR56", file = "PlayerCodex/UI/Dialogs.lua", desc = "preview: the existing line counts every skip", old = [==[Locale.plural(plan.skippedExisting, "%d you already have will be skipped.")]==], new = [==[Locale.plural(plan.found - #plan.toImport, "%d you already have will be skipped.")]==] },
  { id = "IR57", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "dropdown: a disabled entry has no reason", old = [==[    if e.enabled ~= true then radio:SetTooltip(onWhy[i]) end]==], new = [==[]==] },
  { id = "IR58", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "dropdown: every entry enabled", old = [==[    radio:SetEnabled(e.enabled == true)]==], new = [==[    radio:SetEnabled(true)]==] },
  { id = "IR59", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "dropdown: the face is not grey when nothing is enabled", old = [==[  dropdown:SetDefaultText(GREY_TEXT .. entries[1].label .. "|r")]==], new = [==[  dropdown:SetDefaultText(entries[1].label)]==] },
  { id = "IR60", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "chosen: the player's pick is forgotten on refresh", old = [==[      if e.id == picked then chosen = e.id end]==], new = [==[]==] },
  { id = "IR61", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "pick: works while restricted (SAFE-009)", old = [==[    if Guard.IsChatLocked() or not (entries[i] and entries[i].enabled == true) then return end]==], new = [==[    if not (entries[i] and entries[i].enabled == true) then return end]==] },
  { id = "IR62", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "import: nothing enabled gives no reason", old = [==[    reason:SetText(L["To import from other addons, they need to be active in the game during the import."])]==], new = [==[    reason:SetText("")]==] },
  { id = "IR63", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "the \"?\" 8 after the dropdown, not 6", old = [==[local SOURCE_GAP, HELP_SIZE, HELP_GAP, IMPORT_GAP = 16, 16, 6, 12]==], new = [==[local SOURCE_GAP, HELP_SIZE, HELP_GAP, IMPORT_GAP = 16, 16, 8, 12]==] },
  { id = "IR64", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "Import: no 84 minimum", old = [==[  button:SetWidth(math.max(MIN_BUTTON, button:GetWidth()))
]==], new = [==[]==] },
  { id = "IR65", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "Import never moves under the dropdown", old = [==[  if row + IMPORT_GAP + button:GetWidth() <= width then]==], new = [==[  if true then]==] },
  { id = "IR66", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "the reason overlaps an Import moved under the dropdown", old = [==[    below = below + ART_BELOW + UNDER_GAP + BUTTON_H
]==], new = [==[]==] },
  { id = "IR67", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "the \"?\" has no tooltip", old = [==[  help.reason = L["To import from other addons, they need to be active in the game during the import."]
]==], new = [==[]==] },
  { id = "IR68", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "pick: the button and reason not repainted", old = [==[    paintImport()
    relayout()
  end)]==], new = [==[    relayout()
  end)]==] },
  { id = "IR69", file = "PlayerCodex/UI/ListWindow.lua", desc = "empty list: the first entry, enabled or not", old = [==[    if e.enabled == true then return e end]==], new = [==[    return e]==] },
  { id = "IR70", file = "PlayerCodex/UI/ListWindow.lua", desc = "empty list: Start without the source id", old = [==[  source.Start(firstId)]==], new = [==[  source.Start()]==] },
  { id = "IR71", file = "PlayerCodex/UI/ListWindow.lua", desc = "empty list: the hint with a button", old = [==[    b:Hide()
]==], new = [==[]==] },
  { id = "IR72", file = "PlayerCodex/UI/ListWindow.lua", desc = "empty list: the button does not name the source", old = [==[  b:SetText(Locale.format("Import from %s", first.label))]==], new = [==[  b:SetText(L["Import"])]==] },
  { id = "IR73", file = "PlayerCodex/Core/Store.lua", desc = "Store: iwillremember not a source id (DATA-008)", old = [==[characternotes = true, iwillremember = true,]==], new = [==[characternotes = true,]==] },
  { id = "IR74", file = "PlayerCodex/PlayerCodex_Mainline.toc", desc = "TOC: the Character Notes source not loaded", old = [==[Core\Importers\CharacterNotes.lua
]==], new = [==[]==] },
  { id = "IR75", file = "PlayerCodex/Core/Import.lua", desc = "start: a popup with nothing found", old = [==[    if plan.found > 0 then ns.Dialogs.ImportNothing(plan) end]==], new = [==[    ns.Dialogs.ImportNothing(plan)]==] },
  { id = "IR76", file = "PlayerCodex/UI/Dialogs.lua", desc = "nothing new: the codex-only sentence whatever the reasons", old = [==[  if plan.skippedExisting == plan.found then]==], new = [==[  if true then]==] },
  { id = "IR77", file = "PlayerCodex/UI/Dialogs.lua", desc = "nothing new: the existing line left out of the reasons", old = [==[  return show("PLAYERCODEX_IMPORT_RESULT", L["Nothing new to import."]
    .. skipLine(plan.skippedExisting, existingLine(plan)) .. reasons(plan))]==], new = [==[  return show("PLAYERCODEX_IMPORT_RESULT", L["Nothing new to import."]
    .. reasons(plan))]==] },
  { id = "IR78", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "the column ends above the dropdown's art when the reason is empty", old = [==[local ART_SIDE, ART_BELOW = 8, 9]==], new = [==[local ART_SIDE, ART_BELOW = 8, 0]==] },
  { id = "IR79", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "the hidden block has no anchors (measured unplaced)", old = [==[  layoutImport(width) -- every region placed, also while the block waits for a source
]==], new = [==[]==] },
  { id = "IR80", file = "PlayerCodex/UI/ListWindow.lua", desc = "empty list: locked shows the hint, not the paused line", old = [==[    if paused then
      line:SetText(]==], new = [==[    if false then
      line:SetText(]==] },
  { id = "IR81", file = "PlayerCodex/UI/Dialogs.lua", desc = "nothing new: returns nothing, not whether the popup showed (reasons)", old = [==[  return show("PLAYERCODEX_IMPORT_RESULT", L["Nothing new to import."]]==], new = [==[  show("PLAYERCODEX_IMPORT_RESULT", L["Nothing new to import."]]==] },
  { id = "IR82", file = "spec/helpers/apis.lua", desc = "fake: a disabled dropdown opens (DropdownButton.lua:108-111)", old = [==[    if not dropdown:IsEnabled() then return nil end
]==], new = [==[]==] },
  { id = "IR83", file = "spec/helpers/ui.lua", desc = "fake: the dropdown text stays white while disabled (MenuTemplates.lua:990-998)", old = [==[    if self:IsEnabled() then self.Text:SetTextColor(1, 1, 1) else self.Text:SetTextColor(127 / 255, 127 / 255, 127 / 255) end]==], new = [==[    self.Text:SetTextColor(1, 1, 1)]==] },
  { id = "IR84", file = "spec/helpers/apis.lua", desc = "fake: no response callback after a pick (Menu.lua:2373)", old = [==[      for _, fn in ipairs(copy(root.responseCallbacks or {})) do fn(root, self) end
]==], new = [==[]==] },
  { id = "IR85", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "the menu not registered: the face never shows the choice", old = [==[  dropdown:RegisterMenu(root)
]==], new = [==[]==] },
  { id = "IR86", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "Start of nothing: the chosen id not handed over", old = [==[  source.Start(chosen)]==], new = [==[  source.Start()]==] },
  { id = "IR87", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "an empty List shows the block (registerMenu reads entries[1]: an error)", old = [==[  if type(list) ~= "table" or list[1] == nil then]==], new = [==[  if type(list) ~= "table" then]==] },
  -- TASK-040 validation iteration 1: the shared planner's reads, the colour stripper, the "?"
  { id = "IR88", file = "PlayerCodex/Core/Import.lua", desc = "probe: rawget replaced by a plain index (a row's status)", old = [==[  local status, comment = rawget(row, "status"), rawget(row, "comment")]==], new = [==[  local status, comment = row.status, rawget(row, "comment")]==] },
  { id = "IR89", file = "PlayerCodex/Core/Import.lua", desc = "probe: rawget replaced by a plain index (a row's comment)", old = [==[  local status, comment = rawget(row, "status"), rawget(row, "comment")]==], new = [==[  local status, comment = rawget(row, "status"), row.comment]==] },
  { id = "IR90", file = "PlayerCodex/Core/Importers/CharacterNotes.lua", desc = "probe: rawget replaced by a plain index (a note-only name beside a ratings table)", old = [==[        visit(bucket, name, notes and rawget(notes, name), ratings and rawget(ratings, name))]==], new = [==[        visit(bucket, name, notes and rawget(notes, name), ratings and ratings[name])]==] },
  { id = "IR91", file = "PlayerCodex/Core/Import.lua", desc = "uncolor: the quadratic gsub patterns again (a run of pipes freezes the client)", old = [==[  return stripped(stripped(s, colourLength), resetLength)]==], new = [==[  local out = s:gsub("(|+)c%x%x%x%x%x%x%x%x", function(pipes) if #pipes % 2 == 1 then return pipes:sub(2) end end)
  return (out:gsub("(|+)r", function(pipes) if #pipes % 2 == 1 then return pipes:sub(2) end end))]==] },
  { id = "IR92", file = "PlayerCodex/Core/Import.lua", desc = "part: no limit before the colour codes are stripped", old = [==[  if type(v) ~= "string" or #v > LONGEST_RAW then return false end]==], new = [==[  if type(v) ~= "string" then return false end]==] },
  { id = "IR93", file = "PlayerCodex/Core/Import.lua", desc = "uncolor: an odd run keeps its first pipe", old = [==[        out[n] = s:sub(a + 1, b)]==], new = [==[        out[n] = s:sub(a, b)]==] },
  { id = "IR94", file = "PlayerCodex/Core/Import.lua", desc = "uncolor: any byte after a run counts as |r", old = [==[  if s:byte(at) == 114 then return 1 end]==], new = [==[  if s:byte(at) then return 1 end]==] },
  { id = "IR95", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "the \"?\" 6 after the dropdown's frame, not its art (overlaps the art by 2)", old = [==[  help:SetPoint("LEFT", dropdown, "RIGHT", ART_SIDE + HELP_GAP, 0) -- HELP_GAP after the dropdown's art]==], new = [==[  help:SetPoint("LEFT", dropdown, "RIGHT", HELP_GAP, 0)]==] },
  { id = "IR96", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "layoutImport: the row's width leaves out the dropdown's art", old = [==[DROPDOWN_W + ART_SIDE + HELP_GAP + HELP_SIZE]==], new = [==[DROPDOWN_W + HELP_GAP + HELP_SIZE]==] },
  -- IR97-IR101 retired (the owner's tooltip decision: Blizzard's title-plus-body idiom replaced our
  -- own 268-wide wrapping; the code they patched is gone). IR102-IR111 guard the new tooltip and the
  -- row's gaps measured from the dropdown's art.
  { id = "IR102", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "the label touches the dropdown's art (8 after the label, not 16)", old = [==[local SOURCE_GAP, HELP_SIZE, HELP_GAP, IMPORT_GAP = 16, 16, 6, 12]==], new = [==[local SOURCE_GAP, HELP_SIZE, HELP_GAP, IMPORT_GAP = 8, 16, 6, 12]==] },
  { id = "IR103", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "Import 14 after the \"?\", not 12", old = [==[local SOURCE_GAP, HELP_SIZE, HELP_GAP, IMPORT_GAP = 16, 16, 6, 12]==], new = [==[local SOURCE_GAP, HELP_SIZE, HELP_GAP, IMPORT_GAP = 16, 16, 6, 14]==] },
  { id = "IR104", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "the wrapped Import at the dropdown's frame edge, not the art's", old = [==[dropdown, "BOTTOMLEFT", -ART_SIDE, -(ART_BELOW + UNDER_GAP))]==], new = [==[dropdown, "BOTTOMLEFT", 0, -(ART_BELOW + UNDER_GAP))]==] },
  { id = "IR105", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "the wrapped Import 8 under the dropdown's frame, overlapping its art", old = [==[dropdown, "BOTTOMLEFT", -ART_SIDE, -(ART_BELOW + UNDER_GAP))]==], new = [==[dropdown, "BOTTOMLEFT", -ART_SIDE, -UNDER_GAP)]==] },
  { id = "IR106", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "the row's width leaves out the label's 16 to the frame", old = [==[importLabel:GetStringWidth() + SOURCE_GAP + DROPDOWN_W]==], new = [==[importLabel:GetStringWidth() + DROPDOWN_W]==] },
  { id = "IR107", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "the \"?\" tooltip has no title line", old = [==[      GameTooltip:SetText(control.tipTitle, 1, 1, 1, 1, false)]==], new = [==[      GameTooltip:SetText("", 1, 1, 1, 1, false)]==] },
  { id = "IR108", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "the \"?\" tooltip's body does not wrap", old = [==[      GameTooltip:AddLine(control.reason, 1, 1, 1, true)]==], new = [==[      GameTooltip:AddLine(control.reason, 1, 1, 1, false)]==] },
  { id = "IR109", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "the \"?\" tooltip's body is gold, not white", old = [==[      GameTooltip:AddLine(control.reason, 1, 1, 1, true)]==], new = [==[      GameTooltip:AddLine(control.reason, 1, 0.82, 0, true)]==] },
  { id = "IR110", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "the \"?\" has no tooltip title (one plain sentence again)", old = [==[  help.tipTitle = L["Import from other addons"]
]==], new = [==[]==] },
  { id = "IR111", file = "PlayerCodex/UI/SettingsPanel.lua", desc = "the \"?\" tooltip's title is in the body's place: the sentence first, the heading under it", old = [==[      GameTooltip:SetText(control.tipTitle, 1, 1, 1, 1, false)
      GameTooltip:AddLine(control.reason, 1, 1, 1, true)]==], new = [==[      GameTooltip:SetText(control.reason, 1, 1, 1, 1, false)
      GameTooltip:AddLine(control.tipTitle, 1, 1, 1, true)]==] },
  -- TASK-041: iWillRemember and Global Ignore List sources (IW)
  -- iWillRemember.lua
  { id = "IW01", file = "PlayerCodex/Core/Importers/iWillRemember.lua", desc = "tableOf: not vetted (DR-010)", old = [==[  if Guard.CanRead(v) and type(v) == "table" then return v end]==], new = [==[  if type(v) == "table" then return v end]==] },
  { id = "IW02", file = "PlayerCodex/Core/Importers/iWillRemember.lua", desc = "textOf: a secret note is handed on", old = [==[  if Guard.CanRead(note) and type(note) == "string" then return note end]==], new = [==[  if type(note) == "string" then return note end]==] },
  { id = "IW03", file = "PlayerCodex/Core/Importers/iWillRemember.lua", desc = "textOf: a note that is no string is handed on", old = [==[  if Guard.CanRead(note) and type(note) == "string" then return note end]==], new = [==[  if Guard.CanRead(note) then return note end]==] },
  { id = "IW04", file = "PlayerCodex/Core/Importers/iWillRemember.lua", desc = "statusOf: the rating is not vetted", old = [==[  if not Guard.CanRead(rating) or type(rating) ~= "number" or rating ~= rating]==], new = [==[  if type(rating) ~= "number" or rating ~= rating]==] },
  { id = "IW05", file = "PlayerCodex/Core/Importers/iWillRemember.lua", desc = "statusOf: a rating that is no number is compared", old = [==[  if not Guard.CanRead(rating) or type(rating) ~= "number" or rating ~= rating]==], new = [==[  if not Guard.CanRead(rating) or rating ~= rating]==] },
  { id = "IW06", file = "PlayerCodex/Core/Importers/iWillRemember.lua", desc = "statusOf: NaN is neutral", old = [==[  if not Guard.CanRead(rating) or type(rating) ~= "number" or rating ~= rating]==], new = [==[  if not Guard.CanRead(rating) or type(rating) ~= "number"]==] },
  { id = "IW07", file = "PlayerCodex/Core/Importers/iWillRemember.lua", desc = "statusOf: infinity is a rating", old = [==[    or rating == math.huge or rating == -math.huge then]==], new = [==[    then]==] },
  { id = "IW08", file = "PlayerCodex/Core/Importers/iWillRemember.lua", desc = "statusOf: 0 is negative", old = [==[  if rating < 0 then return "negative" end]==], new = [==[  if rating <= 0 then return "negative" end]==] },
  { id = "IW09", file = "PlayerCodex/Core/Importers/iWillRemember.lua", desc = "statusOf: -1 is neutral", old = [==[  if rating < 0 then return "negative" end]==], new = [==[  if rating < -1 then return "negative" end]==] },
  { id = "IW10", file = "PlayerCodex/Core/Importers/iWillRemember.lua", desc = "statusOf: 0 is positive", old = [==[  if rating > 0 then return "positive" end]==], new = [==[  if rating >= 0 then return "positive" end]==] },
  { id = "IW11", file = "PlayerCodex/Core/Importers/iWillRemember.lua", desc = "statusOf: 1 is neutral", old = [==[  if rating > 0 then return "positive" end]==], new = [==[  if rating > 1 then return "positive" end]==] },
  { id = "IW12", file = "PlayerCodex/Core/Importers/iWillRemember.lua", desc = "mine: a character's name is not vetted", old = [==[      if Guard.CanRead(name) and Guard.CanRead(on) and on and type(name) == "string" and #name <= LONGEST then]==], new = [==[      if Guard.CanRead(on) and on and type(name) == "string" and #name <= LONGEST then]==] },
  { id = "IW13", file = "PlayerCodex/Core/Importers/iWillRemember.lua", desc = "mine: an unreadable flag counts as true", old = [==[      if Guard.CanRead(name) and Guard.CanRead(on) and on and type(name) == "string" and #name <= LONGEST then]==], new = [==[      if Guard.CanRead(name) and type(name) == "string" and #name <= LONGEST then]==] },
  { id = "IW14", file = "PlayerCodex/Core/Importers/iWillRemember.lua", desc = "mine: a character set false still counts", old = [==[      if Guard.CanRead(name) and Guard.CanRead(on) and on and type(name) == "string" and #name <= LONGEST then]==], new = [==[      if Guard.CanRead(name) and Guard.CanRead(on) and type(name) == "string" and #name <= LONGEST then]==] },
  { id = "IW15", file = "PlayerCodex/Core/Importers/iWillRemember.lua", desc = "mine: no read bound", old = [==[    for name, on in next, chars or {} do
      if left <= 0 then break end]==], new = [==[    for name, on in next, chars or {} do]==] },
  { id = "IW16", file = "PlayerCodex/Core/Importers/iWillRemember.lua", desc = "mine: its reads are not charged", old = [==[    for name, on in next, chars or {} do
      if left <= 0 then break end
      left = left - 1]==], new = [==[    for name, on in next, chars or {} do
      if left <= 0 then break end]==] },
  { id = "IW17", file = "PlayerCodex/Core/Importers/iWillRemember.lua", desc = "mine: characters kept as written, not keyed", old = [==[        if key then own[key] = true end]==], new = [==[        if key then own[name] = true end]==] },
  { id = "IW18", file = "PlayerCodex/Core/Importers/iWillRemember.lua", desc = "probe: rawget replaced by a plain index (MyCharacters)", old = [==[local chars = store.settings and tableOf(rawget(store.settings, "MyCharacters"))]==], new = [==[local chars = store.settings and tableOf(store.settings.MyCharacters)]==] },
  { id = "IW19", file = "PlayerCodex/Core/Importers/iWillRemember.lua", desc = "authorship: the author is not vetted", old = [==[  if not Guard.CanRead(author) then return nil end]==], new = [==[]==] },
  { id = "IW20", file = "PlayerCodex/Core/Importers/iWillRemember.lua", desc = "authorship: no author counts as another player", old = [==[  if author == nil then return "own" end]==], new = [==[  if author == nil then return "shared" end]==] },
  { id = "IW21", file = "PlayerCodex/Core/Importers/iWillRemember.lua", desc = "authorship: an overlong author is a name", old = [==[  if type(author) ~= "string" or #author > LONGEST then return nil end]==], new = [==[  if type(author) ~= "string" then return nil end]==] },
  { id = "IW22", file = "PlayerCodex/Core/Importers/iWillRemember.lua", desc = "authorship: colour codes kept (every own note looks shared)", old = [==[  author = author:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")]==], new = [==[]==] },
  { id = "IW23", file = "PlayerCodex/Core/Importers/iWillRemember.lua", desc = "authorship: a blank author counts as another player", old = [==[  if not author:find("%S") then return "own" end]==], new = [==[]==] },
  { id = "IW24", file = "PlayerCodex/Core/Importers/iWillRemember.lua", desc = "authorship: every author is the player's own (IMP-023)", old = [==[  return "shared"
end]==], new = [==[  return "own"
end]==] },
  { id = "IW25", file = "PlayerCodex/Core/Importers/iWillRemember.lua", desc = "read: no read bound", old = [==[  for key, value in next, t do
    if left <= 0 then break end]==], new = [==[  for key, value in next, t do]==] },
  { id = "IW26", file = "PlayerCodex/Core/Importers/iWillRemember.lua", desc = "read: database keys are not charged", old = [==[  for key, value in next, t do
    if left <= 0 then break end
    left = left - 1]==], new = [==[  for key, value in next, t do
    if left <= 0 then break end]==] },
  { id = "IW27", file = "PlayerCodex/Core/Importers/iWillRemember.lua", desc = "read: a key is not vetted", old = [==[    if Guard.CanRead(key) and type(key) == "string" then]==], new = [==[    if type(key) == "string" then]==] },
  { id = "IW28", file = "PlayerCodex/Core/Importers/iWillRemember.lua", desc = "read: a key that is no string is kept", old = [==[    if Guard.CanRead(key) and type(key) == "string" then]==], new = [==[    if Guard.CanRead(key) then]==] },
  { id = "IW29", file = "PlayerCodex/Core/Importers/iWillRemember.lua", desc = "read: a bad key is not counted", old = [==[      bad = bad + 1
]==], new = [==[]==] },
  { id = "IW30", file = "PlayerCodex/Core/Importers/iWillRemember.lua", desc = "read: next's order, not byte order (the first occurrence varies)", old = [==[  table.sort(keys)]==], new = [==[]==] },
  { id = "IW31", file = "PlayerCodex/Core/Importers/iWillRemember.lua", desc = "probe: rawget replaced by a plain index (the author)", old = [==[local whose = status and authorship(rawget(entry, 6), own)]==], new = [==[local whose = status and authorship(entry[6], own)]==] },
  { id = "IW32", file = "PlayerCodex/Core/Importers/iWillRemember.lua", desc = "probe: rawget replaced by a plain index (the note)", old = [==[comment = textOf(rawget(entry, 1)) }]==], new = [==[comment = textOf(entry[1]) }]==] },
  { id = "IW33", file = "PlayerCodex/Core/Importers/iWillRemember.lua", desc = "read: a shared note counted invalid", old = [==[        counts.shared = counts.shared + 1]==], new = [==[        counts.invalid = counts.invalid + 1]==] },
  { id = "IW34", file = "PlayerCodex/Core/Importers/iWillRemember.lua", desc = "read: a shared note imported (IMP-023)", old = [==[      elseif whose == "shared" then]==], new = [==[      elseif false then]==] },
  { id = "IW35", file = "PlayerCodex/Core/Importers/iWillRemember.lua", desc = "read: the -Forever suffix kept (IMP-025)", old = [==[rows[#rows + 1] = { name = (key:gsub("%-Forever$", "")), status = status,]==], new = [==[rows[#rows + 1] = { name = key, status = status,]==] },
  { id = "IW36", file = "PlayerCodex/Core/Importers/iWillRemember.lua", desc = "read: -Forever dropped anywhere in the key", old = [==[rows[#rows + 1] = { name = (key:gsub("%-Forever$", "")), status = status,]==], new = [==[rows[#rows + 1] = { name = (key:gsub("%-Forever", "")), status = status,]==] },
  { id = "IW37", file = "PlayerCodex/Core/Importers/iWillRemember.lua", desc = "read at load, not at the press (IMP-018)", old = [==[local LONGEST = 128 -- bytes: longer than any character's name]==], new = [==[local LONGEST = 128 -- bytes: longer than any character's name
local _G = { iWRDatabase = rawget(_G, "iWRDatabase"), iWRSettings = rawget(_G, "iWRSettings"), iWRRulesetStores = rawget(_G, "iWRRulesetStores") }]==] },
  { id = "IW38", file = "PlayerCodex/Core/Importers/iWillRemember.lua", desc = "registered for Retail too", old = [==[  clients = { forever = true }, Read = read })]==], new = [==[  clients = { forever = true, retail = true }, Read = read })]==] },
  { id = "IW39", file = "PlayerCodex/Core/Importers/iWillRemember.lua", desc = "registered under another folder than the addon's", old = [==[Import.Register({ id = "iwillremember", folder = "iWillRemember", label = "iWillRemember",]==], new = [==[Import.Register({ id = "iwillremember", folder = "iwillremember", label = "iWillRemember",]==] },
  -- GlobalIgnoreList.lua
  { id = "IW40", file = "PlayerCodex/Core/Importers/GlobalIgnoreList.lua", desc = "tableOf: not vetted (DR-010)", old = [==[  if Guard.CanRead(v) and type(v) == "table" then return v end]==], new = [==[  if type(v) == "table" then return v end]==] },
  { id = "IW41", file = "PlayerCodex/Core/Importers/GlobalIgnoreList.lua", desc = "stringOf: a secret is handed on", old = [==[  if Guard.CanRead(v) and type(v) == "string" then return v end]==], new = [==[  if type(v) == "string" then return v end]==] },
  { id = "IW42", file = "PlayerCodex/Core/Importers/GlobalIgnoreList.lua", desc = "stringOf: a value that is no string is handed on", old = [==[  if Guard.CanRead(v) and type(v) == "string" then return v end]==], new = [==[  if Guard.CanRead(v) then return v end]==] },
  { id = "IW43", file = "PlayerCodex/Core/Importers/GlobalIgnoreList.lua", desc = "partsOf: the server kept on Forever (IMP-025)", old = [==[  name = name:match("^[^%-]*")]==], new = [==[]==] },
  { id = "IW44", file = "PlayerCodex/Core/Importers/GlobalIgnoreList.lua", desc = "partsOf: the realm dropped on Retail too", old = [==[  if not forever then return name end]==], new = [==[]==] },
  { id = "IW45", file = "PlayerCodex/Core/Importers/GlobalIgnoreList.lua", desc = "read: Forever taken from surnames (Forever without regional names keeps the server)", old = [==[  local forever = type(client) == "table" and client.id == "forever"]==], new = [==[  local forever = type(client) == "table" and client.surnames == true]==] },
  { id = "IW46", file = "PlayerCodex/Core/Importers/GlobalIgnoreList.lua", desc = "each: an entry is compared before it is vetted", old = [==[    if Guard.CanRead(v) and v == nil then return left - i + 1 end]==], new = [==[    if v == nil then return left - i + 1 end]==] },
  { id = "IW47", file = "PlayerCodex/Core/Importers/GlobalIgnoreList.lua", desc = "each: an unreadable entry ends the list", old = [==[    if Guard.CanRead(v) and v == nil then return left - i + 1 end]==], new = [==[    if not Guard.CanRead(v) or v == nil then return left - i + 1 end]==] },
  { id = "IW48", file = "PlayerCodex/Core/Importers/GlobalIgnoreList.lua", desc = "each: no read bound", old = [==[  for i = 1, left do
    local v = rawget(list, i)]==], new = [==[  for i = 1, math.huge do
    local v = rawget(list, i)]==] },
  { id = "IW49", file = "PlayerCodex/Core/Importers/GlobalIgnoreList.lua", desc = "each: one read too many charged at the end of a list", old = [==[    if Guard.CanRead(v) and v == nil then return left - i + 1 end]==], new = [==[    if Guard.CanRead(v) and v == nil then return left - i end]==] },
  { id = "IW50", file = "PlayerCodex/Core/Importers/GlobalIgnoreList.lua", desc = "each: a list that used every read leaves them all", old = [==[    fn(i, v)
  end
  return 0]==], new = [==[    fn(i, v)
  end
  return left]==] },
  { id = "IW51", file = "PlayerCodex/Core/Importers/GlobalIgnoreList.lua", desc = "probe: rawget replaced by a plain index (a list's end)", old = [==[    local v = rawget(list, i)]==], new = [==[    local v = list[i]]==] },
  { id = "IW52", file = "PlayerCodex/Core/Importers/GlobalIgnoreList.lua", desc = "noteRow: kos not vetted", old = [==[  if name == nil or not Guard.CanRead(kos) then]==], new = [==[  if name == nil then]==] },
  { id = "IW53", file = "PlayerCodex/Core/Importers/GlobalIgnoreList.lua", desc = "noteRow: kos ignored (every note neutral)", old = [==[row(name, forever, kos and "negative" or "neutral",]==], new = [==[row(name, forever, "neutral",]==] },
  { id = "IW54", file = "PlayerCodex/Core/Importers/GlobalIgnoreList.lua", desc = "noteRow: only kos == true is kill on sight", old = [==[row(name, forever, kos and "negative" or "neutral",]==], new = [==[row(name, forever, kos == true and "negative" or "neutral",]==] },
  { id = "IW55", file = "PlayerCodex/Core/Importers/GlobalIgnoreList.lua", desc = "noteRow: a bad note not counted", old = [==[  if name == nil or not Guard.CanRead(kos) then
    counts.invalid = counts.invalid + 1]==], new = [==[  if name == nil or not Guard.CanRead(kos) then]==] },
  { id = "IW56", file = "PlayerCodex/Core/Importers/GlobalIgnoreList.lua", desc = "probe: rawget replaced by a plain index (kos)", old = [==[  local kos = entry and rawget(entry, "kos")]==], new = [==[  local kos = entry and entry.kos]==] },
  { id = "IW57", file = "PlayerCodex/Core/Importers/GlobalIgnoreList.lua", desc = "probe: rawget replaced by a plain index (a note's text)", old = [==[stringOf(rawget(entry, "note"))]==], new = [==[stringOf(entry.note)]==] },
  { id = "IW58", file = "PlayerCodex/Core/Importers/GlobalIgnoreList.lua", desc = "ignoredRow: the type not vetted", old = [==[  if not Guard.CanRead(kind) then]==], new = [==[  if false then]==] },
  { id = "IW59", file = "PlayerCodex/Core/Importers/GlobalIgnoreList.lua", desc = "ignoredRow: a missing type is no player", old = [==[  elseif kind == nil or kind == "player" then]==], new = [==[  elseif kind == "player" then]==] },
  { id = "IW60", file = "PlayerCodex/Core/Importers/GlobalIgnoreList.lua", desc = "ignoredRow: npc and server entries are players", old = [==[  elseif kind == nil or kind == "player" then]==], new = [==[  elseif true then]==] },
  { id = "IW61", file = "PlayerCodex/Core/Importers/GlobalIgnoreList.lua", desc = "ignoredRow: the note not vetted", old = [==[    if name == nil or not Guard.CanRead(note) then]==], new = [==[    if name == nil then]==] },
  { id = "IW62", file = "PlayerCodex/Core/Importers/GlobalIgnoreList.lua", desc = "ignoredRow: an ignored player without a note imported (IMP-024)", old = [==[    elseif type(note) == "string" and note:find("%S") then]==], new = [==[    elseif true then]==] },
  { id = "IW63", file = "PlayerCodex/Core/Importers/GlobalIgnoreList.lua", desc = "ignoredRow: a blank note counts as a note", old = [==[    elseif type(note) == "string" and note:find("%S") then]==], new = [==[    elseif type(note) == "string" and note ~= "" then]==] },
  { id = "IW64", file = "PlayerCodex/Core/Importers/GlobalIgnoreList.lua", desc = "ignoredRow: without a note counted invalid, not ignored", old = [==[      counts.ignored = counts.ignored + 1]==], new = [==[      counts.invalid = counts.invalid + 1]==] },
  { id = "IW65", file = "PlayerCodex/Core/Importers/GlobalIgnoreList.lua", desc = "ignoredRow: an ignored player with a note is neutral (IMP-020)", old = [==[      rows[#rows + 1] = row(name, forever, "negative", note)]==], new = [==[      rows[#rows + 1] = row(name, forever, "neutral", note)]==] },
  { id = "IW66", file = "PlayerCodex/Core/Importers/GlobalIgnoreList.lua", desc = "probe: rawget replaced by a plain index (the parallel notes)", old = [==[ignoredRow(name, notes and rawget(notes, i), types and rawget(types, i), forever, rows, counts)]==], new = [==[ignoredRow(name, notes and notes[i], types and rawget(types, i), forever, rows, counts)]==] },
  { id = "IW67", file = "PlayerCodex/Core/Importers/GlobalIgnoreList.lua", desc = "probe: rawget replaced by a plain index (the parallel types)", old = [==[ignoredRow(name, notes and rawget(notes, i), types and rawget(types, i), forever, rows, counts)]==], new = [==[ignoredRow(name, notes and rawget(notes, i), types and types[i], forever, rows, counts)]==] },
  { id = "IW68", file = "PlayerCodex/Core/Importers/GlobalIgnoreList.lua", desc = "read: the ignore list gets every read, not what the notes left", old = [==[  each(tableOf(rawget(db, "ignoreList")), left, function(i, name)]==], new = [==[  each(tableOf(rawget(db, "ignoreList")), Import.MAX_READS, function(i, name)]==] },
  { id = "IW69", file = "PlayerCodex/Core/Importers/GlobalIgnoreList.lua", desc = "read at load, not at the press (the addon replaces its table)", old = [==[local Guard, Import = ns.Guard, ns.Import]==], new = [==[local Guard, Import = ns.Guard, ns.Import
local _G = { GlobalIgnoreDB = rawget(_G, "GlobalIgnoreDB") }]==] },
  { id = "IW70", file = "PlayerCodex/Core/Importers/GlobalIgnoreList.lua", desc = "registered for Forever only", old = [==[  clients = { forever = true, retail = true }, Read = read })]==], new = [==[  clients = { forever = true }, Read = read })]==] },
  -- TOC and fakes
  { id = "IW71", file = "PlayerCodex/PlayerCodex_Mainline.toc", desc = "TOC: iWillRemember not loaded", old = "Core\\Importers\\iWillRemember.lua\n", new = "" },
  { id = "IW72", file = "PlayerCodex/PlayerCodex_Mainline.toc", desc = "TOC: Global Ignore List before iWillRemember", old = "Core\\Importers\\iWillRemember.lua\nCore\\Importers\\GlobalIgnoreList.lua\n", new = "Core\\Importers\\GlobalIgnoreList.lua\nCore\\Importers\\iWillRemember.lua\n" },
  { id = "IW73", file = "spec/helpers/importers/iwillremember.lua", desc = "fake: the author saved without its class colour", old = [==[  return (colours[class] or "|cffff9716") .. name .. "|r"]==], new = [==[  return name]==] },
  { id = "IW74", file = "spec/helpers/importers/iwillremember.lua", desc = "fake: activate leaves MyCharacters as it was", old = [==[  env.iWRSettings.MyCharacters = b.settings.MyCharacters]==], new = [==[]==] },
  { id = "IW75", file = "spec/helpers/importers/globalignorelist.lua", desc = "fake: ignore leaves the type unset", old = [==[db.typeList[i], db.syncInfo[i] = note or "", 0, kind or "player", {}]==], new = [==[db.typeList[i], db.syncInfo[i] = note or "", 0, kind, {}]==] },
  { id = "IW76", file = "spec/helpers/importers/globalignorelist.lua", desc = "fake: playerNotes not sorted", old = [==[  table.sort(list, function(a, b) return a.name:lower() < b.name:lower() end)]==], new = [==[]==] },
  { id = "IW77", file = "PlayerCodex/Core/Importers/iWillRemember.lua", desc = "probe: rawget replaced by a plain index (the rating)", old = [==[    local status = entry and statusOf(rawget(entry, 2))]==], new = [==[    local status = entry and statusOf(entry[2])]==] },
  { id = "IW78", file = "PlayerCodex/Core/Importers/GlobalIgnoreList.lua", desc = "probe: rawget replaced by a plain index (a note's name)", old = [==[  local name = entry and stringOf(rawget(entry, "name"))]==], new = [==[  local name = entry and stringOf(entry.name)]==] },
  { id = "IW79", file = "PlayerCodex/Core/Importers/GlobalIgnoreList.lua", desc = "probe: rawget replaced by a plain index (playerNotes)", old = [==[  local left = each(tableOf(rawget(db, "playerNotes")), Import.MAX_READS, function(_, entry)]==], new = [==[  local left = each(tableOf(db.playerNotes), Import.MAX_READS, function(_, entry)]==] },
  { id = "IW80", file = "PlayerCodex/Core/Importers/GlobalIgnoreList.lua", desc = "probe: rawget replaced by a plain index (notes)", old = [==[  local notes, types = tableOf(rawget(db, "notes")), tableOf(rawget(db, "typeList"))]==], new = [==[  local notes, types = tableOf(db.notes), tableOf(rawget(db, "typeList"))]==] },
  { id = "IW81", file = "PlayerCodex/Core/Importers/GlobalIgnoreList.lua", desc = "probe: rawget replaced by a plain index (typeList)", old = [==[  local notes, types = tableOf(rawget(db, "notes")), tableOf(rawget(db, "typeList"))]==], new = [==[  local notes, types = tableOf(rawget(db, "notes")), tableOf(db.typeList)]==] },
  -- the ruleset stores (iWRRulesetStores)
  { id = "IW82", file = "PlayerCodex/Core/Importers/iWillRemember.lua", desc = "storesOf: the live table not read first (the active ruleset loses; pending notes lost)", old = [==[  add(list, seen, rawget(_G, "iWRDatabase"), rawget(_G, "iWRSettings"))]==], new = [==[]==] },
  { id = "IW83", file = "PlayerCodex/Core/Importers/iWillRemember.lua", desc = "storesOf: the other rulesets' buckets not read", old = [==[  if buckets then]==], new = [==[  if false then]==] },
  { id = "IW84", file = "PlayerCodex/Core/Importers/iWillRemember.lua", desc = "add: the live bucket read twice", old = [==[  if db == nil or seen[db] then return end]==], new = [==[  if db == nil then return end]==] },
  { id = "IW85", file = "PlayerCodex/Core/Importers/iWillRemember.lua", desc = "migrated: an unreadable migration counts as none", old = [==[  return not Guard.CanRead(to) or to ~= nil]==], new = [==[  return Guard.CanRead(to) and to ~= nil]==] },
  { id = "IW86", file = "PlayerCodex/Core/Importers/iWillRemember.lua", desc = "storesOf: a migrated store is read", old = [==[      local b = not migrated(migrations, key) and tableOf(values[key])]==], new = [==[      local b = tableOf(values[key])]==] },
  { id = "IW87", file = "PlayerCodex/Core/Importers/iWillRemember.lua", desc = "storesOf: the legacy copy read after a ruleset adopted it", old = [==[  local legacy = Guard.CanRead(assigned) and not assigned and tableOf(rawget(s, "legacy"))]==], new = [==[  local legacy = tableOf(rawget(s, "legacy"))]==] },
  { id = "IW88", file = "PlayerCodex/Core/Importers/iWillRemember.lua", desc = "storesOf: the legacy copy never read", old = [==[  local legacy = Guard.CanRead(assigned) and not assigned and tableOf(rawget(s, "legacy"))]==], new = [==[  local legacy = false]==] },
  { id = "IW89", file = "PlayerCodex/Core/Importers/iWillRemember.lua", desc = "storesOf: legacyAssignedTo compared before it is vetted", old = [==[  local legacy = Guard.CanRead(assigned) and not assigned and tableOf(rawget(s, "legacy"))]==], new = [==[  local legacy = not assigned and tableOf(rawget(s, "legacy"))]==] },
  { id = "IW90", file = "PlayerCodex/Core/Importers/iWillRemember.lua", desc = "mine: only the live store's characters", old = [==[  for _, store in ipairs(list) do
    local chars]==], new = [==[  for _, store in ipairs({ list[1] }) do
    local chars]==] },
  { id = "IW91", file = "PlayerCodex/Core/Importers/iWillRemember.lua", desc = "add: a store without a readable database table is kept", old = [==[  if db == nil or seen[db] then return end]==], new = [==[  if seen[db] then return end]==] },
  { id = "IW92", file = "PlayerCodex/Core/Importers/iWillRemember.lua", desc = "storesOf: bucket keys not charged", old = [==[    keys, values, left = sortedKeys(buckets, left)]==], new = [==[    keys, values = sortedKeys(buckets, left)]==] },
  { id = "IW93", file = "PlayerCodex/Core/Importers/iWillRemember.lua", desc = "read: unreadable or non-string note keys not counted", old = [==[    counts.invalid = counts.invalid + bad]==], new = [==[]==] },
  { id = "IW94", file = "PlayerCodex/Core/Importers/iWillRemember.lua", desc = "probe: rawget replaced by a plain index (buckets)", old = [==[tableOf(rawget(s, "buckets"))]==], new = [==[tableOf(s.buckets)]==] },
  { id = "IW95", file = "PlayerCodex/Core/Importers/iWillRemember.lua", desc = "probe: rawget replaced by a plain index (scopeMigrations)", old = [==[tableOf(rawget(s, "scopeMigrations"))]==], new = [==[tableOf(s.scopeMigrations)]==] },
  { id = "IW96", file = "PlayerCodex/Core/Importers/iWillRemember.lua", desc = "probe: rawget replaced by a plain index (legacyAssignedTo)", old = [==[  local assigned = rawget(s, "legacyAssignedTo")]==], new = [==[  local assigned = s.legacyAssignedTo]==] },
  { id = "IW97", file = "PlayerCodex/Core/Importers/iWillRemember.lua", desc = "probe: rawget replaced by a plain index (legacy)", old = [==[not assigned and tableOf(rawget(s, "legacy"))]==], new = [==[not assigned and tableOf(s.legacy)]==] },
  { id = "IW98", file = "PlayerCodex/Core/Importers/iWillRemember.lua", desc = "probe: rawget replaced by a plain index (a bucket's database)", old = [==[      if b then add(list, seen, rawget(b, "database"), rawget(b, "settings")) end]==], new = [==[      if b then add(list, seen, b.database, rawget(b, "settings")) end]==] },
  { id = "IW99", file = "PlayerCodex/Core/Importers/iWillRemember.lua", desc = "probe: rawget replaced by a plain index (a bucket's settings)", old = [==[      if b then add(list, seen, rawget(b, "database"), rawget(b, "settings")) end]==], new = [==[      if b then add(list, seen, rawget(b, "database"), b.settings) end]==] },
  { id = "IW100", file = "PlayerCodex/Core/Importers/iWillRemember.lua", desc = "probe: rawget replaced by a plain index (the legacy database)", old = [==[  if legacy then add(list, seen, rawget(legacy, "database"), rawget(legacy, "settings")) end]==], new = [==[  if legacy then add(list, seen, legacy.database, rawget(legacy, "settings")) end]==] },
  { id = "IW101", file = "PlayerCodex/Core/Importers/iWillRemember.lua", desc = "probe: rawget replaced by a plain index (the legacy settings)", old = [==[  if legacy then add(list, seen, rawget(legacy, "database"), rawget(legacy, "settings")) end]==], new = [==[  if legacy then add(list, seen, rawget(legacy, "database"), legacy.settings) end]==] },
  { id = "IW102", file = "PlayerCodex/Core/Importers/iWillRemember.lua", desc = "probe: rawget replaced by a plain index (a migration)", old = [==[  local to = migrations and rawget(migrations, key)]==], new = [==[  local to = migrations and migrations[key]]==] },
  -- TASK-041 executor: the read site TASK-041's plan left out, the values sortedKeys keeps, and the fake's legacy copy
  { id = "IW103", file = "PlayerCodex/Core/Importers/GlobalIgnoreList.lua", desc = "probe: rawget replaced by a plain index (ignoreList)", old = [==[  each(tableOf(rawget(db, "ignoreList")), left, function(i, name)]==], new = [==[  each(tableOf(db.ignoreList), left, function(i, name)]==] },
  { id = "IW104", file = "PlayerCodex/Core/Importers/iWillRemember.lua", desc = "sortedKeys: the values next gave are not kept (every entry and bucket lost)", old = [==[      values[key] = value
]==], new = [==[]==] },
  { id = "IW105", file = "spec/helpers/importers/iwillremember.lua", desc = "fake: activate does not keep the old saves as legacy", old = [==[function iwr.activate(env, stores, key)
  keepLegacy(env, stores)]==], new = [==[function iwr.activate(env, stores, key)]==] },
  { id = "IW106", file = "spec/helpers/importers/iwillremember.lua", desc = "fake: a new bucket does not adopt the legacy store", old = [==[      b, stores.legacyAssignedTo = copy(stores.legacy), key]==], new = [==[      b = { database = {}, backup = {}, memory = {}, settings = {} }]==] },
  { id = "IW107", file = "spec/helpers/importers/iwillremember.lua", desc = "fake: legacy keeps the saved table itself, not a copy", old = [==[  stores.legacy = copy({ database = env.iWRDatabase or {}, backup = {}, memory = {}, settings = { MyCharacters = chars } })]==], new = [==[  stores.legacy = { database = env.iWRDatabase or {}, backup = {}, memory = {}, settings = { MyCharacters = chars } }]==] },
  { id = "IW108", file = "spec/helpers/importers/iwillremember.lua", desc = "fake: pending does not keep the old saves as legacy", old = [==[function iwr.pending(env, stores)
  keepLegacy(env, stores)]==], new = [==[function iwr.pending(env, stores)]==] },
  { id = "IW109", file = "PlayerCodex/Core/Importers/iWillRemember.lua", desc = "mine: a character's name of any length goes to Names (no name is over 128 bytes)", old = [==[type(name) == "string" and #name <= LONGEST then]==], new = [==[type(name) == "string" then]==] },
  { id = "IW110", file = "PlayerCodex/Core/Importers/iWillRemember.lua", desc = "storesOf: a false legacyAssignedTo counts as adopted (the addon still adopts the legacy then)", old = [==[Guard.CanRead(assigned) and not assigned and]==], new = [==[Guard.CanRead(assigned) and assigned == nil and]==] },
  { id = "IW111", file = "PlayerCodex/Core/Importers/iWillRemember.lua", desc = "mine: a MyCharacters key that is no string is measured (a number or boolean key raises)", old = [==[and on and type(name) == "string" and #name <= LONGEST then]==], new = [==[and on and #name <= LONGEST then]==] },
  { id = "IW112", file = "PlayerCodex/Core/Importers/iWillRemember.lua", desc = "add: a store's settings of the wrong type are kept and indexed (iWRSettings or a bucket's settings = 42)", old = [==[list[#list + 1] = { db = db, settings = tableOf(settings) }]==], new = [==[list[#list + 1] = { db = db, settings = settings }]==] },
  -- TASK-042: Blacklist Warden and Personal Player Notes sources (IB).
  { id = "IB01", file = "PlayerCodex/Core/Importers/BlacklistWarden.lua", desc = "BLW keysOf: no read bound (IMP-029)", old = [==[    if left <= 0 then break end]==], new = [==[]==] },
  { id = "IB02", file = "PlayerCodex/Core/Importers/BlacklistWarden.lua", desc = "BLW keysOf: one key past the bound", old = [==[    if left <= 0 then break end]==], new = [==[    if left < 0 then break end]==] },
  { id = "IB03", file = "PlayerCodex/Core/Importers/BlacklistWarden.lua", desc = "BLW keysOf: an unreadable key is not counted invalid", old = [==[      unreadable = unreadable + 1]==], new = [==[      unreadable = unreadable]==] },
  { id = "IB04", file = "PlayerCodex/Core/Importers/BlacklistWarden.lua", desc = "BLW keysOf: keys in next order (the duplicate kept depends on the table)", old = [==[  table.sort(strings)]==], new = [==[]==] },
  { id = "IB05", file = "PlayerCodex/Core/Importers/BlacklistWarden.lua", desc = "BLW read: the bound fixed at load, not read per call", old = [==[keysOf(players, Import.MAX_READS)]==], new = [==[keysOf(players, 20000)]==] },
  { id = "IB06", file = "PlayerCodex/Core/Importers/BlacklistWarden.lua", desc = "BLW rowOf: the name is not vetted (DR-010)", old = [==[  if not Guard.CanRead(name) or type(name) ~= "string" then return nil end]==], new = [==[  if type(name) ~= "string" then return nil end]==] },
  { id = "IB07", file = "PlayerCodex/Core/Importers/BlacklistWarden.lua", desc = "BLW rowOf: a name that is no string becomes a row", old = [==[  if not Guard.CanRead(name) or type(name) ~= "string" then return nil end]==], new = [==[  if not Guard.CanRead(name) then return nil end]==] },
  { id = "IB08", file = "PlayerCodex/Core/Importers/BlacklistWarden.lua", desc = "BLW rowOf: a reason or notes of the wrong type is used", old = [==[  if not server or not reason or not notes then return nil end]==], new = [==[  if not server then return nil end]==] },
  { id = "IB09", file = "PlayerCodex/Core/Importers/BlacklistWarden.lua", desc = "BLW rowOf: rows neutral, not negative (IMP-021)", old = [==[status = "negative"]==], new = [==[status = "neutral"]==] },
  { id = "IB10", file = "PlayerCodex/Core/Importers/BlacklistWarden.lua", desc = "BLW joined: the parts joined by a space, not ': '", old = [==[  return a .. ": " .. b]==], new = [==[  return a .. " " .. b]==] },
  { id = "IB11", file = "PlayerCodex/Core/Importers/BlacklistWarden.lua", desc = "BLW joined: the reason alone keeps a trailing ': '", old = [==[  if b == "" then return a end]==], new = [==[]==] },
  { id = "IB12", file = "PlayerCodex/Core/Importers/BlacklistWarden.lua", desc = "BLW joined: the notes alone get a leading ': '", old = [==[  if a == "" then return b end]==], new = [==[]==] },
  { id = "IB13", file = "PlayerCodex/Core/Importers/BlacklistWarden.lua", desc = "BLW joined: blank parts are not trimmed", old = [==[  a, b = trim(a), trim(b)]==], new = [==[]==] },
  { id = "IB14", file = "PlayerCodex/Core/Importers/BlacklistWarden.lua", desc = "BLW textOf: an absent reason or notes makes the entry invalid", old = [==[  if v == nil then return "" end]==], new = [==[  if v == nil then return false end]==] },
  { id = "IB15", file = "PlayerCodex/Core/Importers/BlacklistWarden.lua", desc = "probe: rawget replaced by a plain index (an entry's notes)", old = [==[  local notes = textOf(rawget(entry, "notes"))]==], new = [==[  local notes = textOf(entry.notes)]==] },
  { id = "IB16", file = "PlayerCodex/Core/Importers/BlacklistWarden.lua", desc = "probe: rawget replaced by a plain index (global)", old = [==[  local global = db and tableOf(rawget(db, "global"))]==], new = [==[  local global = db and tableOf(db.global)]==] },
  { id = "IB17", file = "PlayerCodex/Core/Importers/BlacklistWarden.lua", desc = "BLW read: an invalid entry is not counted", old = [==[      if row then rows[#rows + 1] = row else invalid = invalid + 1 end]==], new = [==[      if row then rows[#rows + 1] = row end]==] },
  { id = "IB18", file = "PlayerCodex/Core/Importers/BlacklistWarden.lua", desc = "BLW registered under another folder than the addon's", old = [==[folder = "BlacklistWarden"]==], new = [==[folder = "Blacklist Warden"]==] },
  { id = "IB19", file = "PlayerCodex/Core/Importers/BlacklistWarden.lua", desc = "BLW registered for Retail only", old = [==[  clients = { forever = true, retail = true }, Read = read })]==], new = [==[  clients = { retail = true }, Read = read })]==] },
  { id = "IB20", file = "PlayerCodex/PlayerCodex_Mainline.toc", desc = "TOC: Blacklist Warden's source not loaded", old = "Core\\Importers\\BlacklistWarden.lua\n", new = "" },
  { id = "IB21", file = "PlayerCodex/Core/Importers/PersonalPlayerNotes.lua", desc = "PPN keysOf: no read bound (IMP-029)", old = [==[    if left <= 0 then break end]==], new = [==[]==] },
  { id = "IB22", file = "PlayerCodex/Core/Importers/PersonalPlayerNotes.lua", desc = "PPN keysOf: indexes in next order", old = [==[  table.sort(numbers)]==], new = [==[]==] },
  { id = "IB23", file = "PlayerCodex/Core/Importers/PersonalPlayerNotes.lua", desc = "PPN keysOf: profiles in next order (the duplicate kept depends on the table)", old = [==[  table.sort(strings)]==], new = [==[]==] },
  { id = "IB24", file = "PlayerCodex/Core/Importers/PersonalPlayerNotes.lua", desc = "PPN keysOf: an unreadable key is not counted invalid", old = [==[      unreadable = unreadable + 1]==], new = [==[      unreadable = unreadable]==] },
  { id = "IB25", file = "PlayerCodex/Core/Importers/PersonalPlayerNotes.lua", desc = "PPN read: only the first profile is read", old = [==[    for _, p in ipairs(names) do]==], new = [==[    for _, p in ipairs({ names[1] }) do]==] },
  { id = "IB26", file = "PlayerCodex/Core/Importers/PersonalPlayerNotes.lua", desc = "PPN read: each profile gets the whole bound", old = [==[        ids, left, unreadable = keysOf(players, left)]==], new = [==[        ids, left, unreadable = keysOf(players, Import.MAX_READS)]==] },
  { id = "IB27", file = "PlayerCodex/Core/Importers/PersonalPlayerNotes.lua", desc = "PPN read: the bound fixed at load, not read per call", old = [==[keysOf(profiles, Import.MAX_READS)]==], new = [==[keysOf(profiles, 20000)]==] },
  { id = "IB28", file = "PlayerCodex/Core/Importers/PersonalPlayerNotes.lua", desc = "PPN read: unreadable player keys are not counted", old = [==[        invalid = invalid + unreadable]==], new = [==[        invalid = invalid]==] },
  { id = "IB29", file = "PlayerCodex/Core/Importers/PersonalPlayerNotes.lua", desc = "PPN read: an invalid entry is not counted", old = [==[            invalid = invalid + 1
]==], new = [==[]==] },
  { id = "IB30", file = "PlayerCodex/Core/Importers/PersonalPlayerNotes.lua", desc = "PPN rowOf: rows positive, not neutral (IMP-022)", old = [==[status = "neutral"]==], new = [==[status = "positive"]==] },
  { id = "IB31", file = "PlayerCodex/Core/Importers/PersonalPlayerNotes.lua", desc = "PPN joined: the parts joined by a space, not ': '", old = [==[  return a .. ": " .. b]==], new = [==[  return a .. " " .. b]==] },
  { id = "IB32", file = "PlayerCodex/Core/Importers/PersonalPlayerNotes.lua", desc = "PPN joined: the label alone keeps a trailing ': '", old = [==[  if b == "" then return a end]==], new = [==[]==] },
  { id = "IB33", file = "PlayerCodex/Core/Importers/PersonalPlayerNotes.lua", desc = "PPN joined: the description alone gets a leading ': '", old = [==[  if a == "" then return b end]==], new = [==[]==] },
  { id = "IB34", file = "PlayerCodex/Core/Importers/PersonalPlayerNotes.lua", desc = "PPN joined: blank parts are not trimmed", old = [==[  a, b = trim(a), trim(b)]==], new = [==[]==] },
  { id = "IB35", file = "PlayerCodex/Core/Importers/PersonalPlayerNotes.lua", desc = "PPN labelOf: the built-in reason 1 is shown as a label ('None: ...')", old = [==[  if not reasons or id == nil or id == NONE then return "" end]==], new = [==[  if not reasons or id == nil then return "" end]==] },
  { id = "IB36", file = "PlayerCodex/Core/Importers/PersonalPlayerNotes.lua", desc = "PPN read: the profile's reasons never reach the row (no label)", old = [==[rowOf(tableOf(rawget(players, i)), reasons, surnames)]==], new = [==[rowOf(tableOf(rawget(players, i)), nil, surnames)]==] },
  { id = "IB37", file = "PlayerCodex/Core/Importers/PersonalPlayerNotes.lua", desc = "PPN labelOf: a label that is no string is used", old = [==[  if Guard.CanRead(label) and type(label) == "string" then return label end]==], new = [==[  if Guard.CanRead(label) and label ~= nil then return label end]==] },
  { id = "IB38", file = "PlayerCodex/Core/Importers/PersonalPlayerNotes.lua", desc = "PPN labelOf: the label is not vetted (DR-010)", old = [==[  if Guard.CanRead(label) and type(label) == "string" then return label end]==], new = [==[  if type(label) == "string" then return label end]==] },
  { id = "IB39", file = "PlayerCodex/Core/Importers/PersonalPlayerNotes.lua", desc = "PPN rowOf: the default example is imported", old = [==[  if isExample(name, realm) then return false end]==], new = [==[]==] },
  { id = "IB40", file = "PlayerCodex/Core/Importers/PersonalPlayerNotes.lua", desc = "PPN isExample: any realm (a real Example is dropped)", old = [==[  return realms ~= nil and realms[realm] == true]==], new = [==[  return realms ~= nil]==] },
  { id = "IB41", file = "PlayerCodex/Core/Importers/PersonalPlayerNotes.lua", desc = "PPN EXAMPLE: the zhCN example is not recognised", old = [==[, ["变异骷髅"] = { ["灰烬使者"] = true } }]==], new = [==[ }]==] },
  { id = "IB42", file = "PlayerCodex/Core/Importers/PersonalPlayerNotes.lua", desc = "PPN rowOf: a reason that is no number is accepted", old = [==[  if reason ~= nil and type(reason) ~= "number" then return nil end]==], new = [==[]==] },
  { id = "IB43", file = "PlayerCodex/Core/Importers/PersonalPlayerNotes.lua", desc = "PPN rowOf: the reason is not vetted (DR-010)", old = [==[  if not realm or not description or not Guard.CanRead(reason) then return nil end]==], new = [==[  if not realm or not description then return nil end]==] },
  { id = "IB44", file = "PlayerCodex/Core/Importers/PersonalPlayerNotes.lua", desc = "PPN surnameOf: 'Forever' kept as a surname (IMP-025)", old = [==[bare(realm) == "forever" or ]==], new = [==[]==] },
  { id = "IB45", file = "PlayerCodex/Core/Importers/PersonalPlayerNotes.lua", desc = "PPN surnameOf: the player's own realm kept as a surname", old = [==[  if bare(realm) == "forever" or (own ~= nil and bare(realm) == bare(own)) then return "" end]==], new = [==[  if bare(realm) == "forever" then return "" end]==] },
  { id = "IB46", file = "PlayerCodex/Core/Importers/PersonalPlayerNotes.lua", desc = "PPN rowOf: the realm dropped on Retail too", old = [==[  if surnames then realm = surnameOf(realm) end]==], new = [==[  realm = surnameOf(realm)]==] },
  { id = "IB47", file = "PlayerCodex/Core/Importers/PersonalPlayerNotes.lua", desc = "PPN bare: case kept ('Forever' is not 'forever')", old = [==[  return fold((realm:gsub("[%s%-%.]", "")))]==], new = [==[  return (realm:gsub("[%s%-%.]", ""))]==] },
  { id = "IB48", file = "PlayerCodex/Core/Importers/PersonalPlayerNotes.lua", desc = "PPN read: the client's form ignored (Forever never drops a realm)", old = [==[  local surnames = type(client) == "table" and client.surnames == true]==], new = [==[  local surnames = false]==] },
  { id = "IB49", file = "PlayerCodex/Core/Importers/PersonalPlayerNotes.lua", desc = "probe: rawget replaced by a plain index (a profile's listedPlayers)", old = [==[      local players = profile and tableOf(rawget(profile, "listedPlayers"))]==], new = [==[      local players = profile and tableOf(profile.listedPlayers)]==] },
  { id = "IB50", file = "PlayerCodex/Core/Importers/PersonalPlayerNotes.lua", desc = "probe: rawget replaced by a plain index (a row's description)", old = [==[textOf(rawget(entry, "description"))]==], new = [==[textOf(entry.description)]==] },
  { id = "IB51", file = "PlayerCodex/Core/Importers/PersonalPlayerNotes.lua", desc = "PPN textOf: an absent realm or description makes the row invalid", old = [==[  if v == nil then return "" end]==], new = [==[  if v == nil then return false end]==] },
  { id = "IB52", file = "PlayerCodex/Core/Importers/PersonalPlayerNotes.lua", desc = "PPN registered under another folder than the addon's", old = [==[folder = "PersonalPlayerNotes"]==], new = [==[folder = "Personal Player Notes"]==] },
  { id = "IB53", file = "PlayerCodex/Core/Importers/PersonalPlayerNotes.lua", desc = "PPN registered for Retail only", old = [==[  clients = { forever = true, retail = true }, Read = read })]==], new = [==[  clients = { retail = true }, Read = read })]==] },
  { id = "IB54", file = "PlayerCodex/PlayerCodex_Mainline.toc", desc = "TOC: Personal Player Notes' source not loaded", old = "Core\\Importers\\PersonalPlayerNotes.lua\n", new = "" },
  { id = "IB55", file = "PlayerCodex/Core/Importers/BlacklistWarden.lua", desc = "BLW rowOf: marks the addon's entry (a raw write, past any trap)", old = [==[  if not server or not reason or not notes then return nil end]==], new = [==[  if not server or not reason or not notes then return nil end
  rawset(entry, "imported", true)]==] },
  { id = "IB56", file = "PlayerCodex/Core/Importers/PersonalPlayerNotes.lua", desc = "PPN read: marks the addon's profile (a raw write, past any trap)", old = [==[        local reasons = tableOf(rawget(profile, "reasons"))]==], new = [==[        local reasons = tableOf(rawget(profile, "reasons"))
        rawset(profile, "imported", true)]==] },
  { id = "IB57", file = "PlayerCodex/Core/Importers/BlacklistWarden.lua", desc = "BLW rowOf: marks the addon's entry (a plain write: its __newindex runs)", old = [==[  if not server or not reason or not notes then return nil end]==], new = [==[  if not server or not reason or not notes then return nil end
  entry.imported = true]==] },
  { id = "IB58", file = "PlayerCodex/Core/Importers/BlacklistWarden.lua", desc = "BLW tableOf: not vetted (a secret table is indexed: DR-010)", old = [==[  if Guard.CanRead(v) and type(v) == "table" then return v end]==], new = [==[  if type(v) == "table" then return v end]==] },
  { id = "IB59", file = "PlayerCodex/Core/Importers/PersonalPlayerNotes.lua", desc = "PPN tableOf: not vetted (a secret table is indexed: DR-010)", old = [==[  if Guard.CanRead(v) and type(v) == "table" then return v end]==], new = [==[  if type(v) == "table" then return v end]==] },
  -- TASK-042 (executor): the orchestrator decisions and a plain-index probe at every lookup.
  { id = "IB60", file = "PlayerCodex/Core/Importers/BlacklistWarden.lua", desc = "BLW rowOf: the catch-all reason All is written into the comment", old = [==[  if CATCH_ALL[trim(reason)] then reason = "" end]==], new = [==[]==] },
  { id = "IB61", file = "PlayerCodex/Core/Importers/BlacklistWarden.lua", desc = "BLW CATCH_ALL: the Chinese catch-all is a reason", old = [==[, ["全部"] = true }]==], new = [==[ }]==] },
  { id = "IB62", file = "PlayerCodex/Core/Importers/BlacklistWarden.lua", desc = "BLW rowOf: the catch-all is checked untrimmed", old = [==[CATCH_ALL[trim(reason)]]==], new = [==[CATCH_ALL[reason]]==] },
  { id = "IB63", file = "PlayerCodex/Core/Importers/PersonalPlayerNotes.lua", desc = "PPN read: the dropped example is counted invalid", old = [==[          elseif row == nil then]==], new = [==[          else]==] },
  { id = "IB64", file = "PlayerCodex/Core/Importers/BlacklistWarden.lua", desc = "probe: rawget replaced by a plain index (blacklistedPlayers)", old = [==[tableOf(rawget(global, "blacklistedPlayers"))]==], new = [==[tableOf(global.blacklistedPlayers)]==] },
  { id = "IB65", file = "PlayerCodex/Core/Importers/BlacklistWarden.lua", desc = "probe: rawget replaced by a plain index (an entry's name)", old = [==[  local name = rawget(entry, "name")]==], new = [==[  local name = entry.name]==] },
  { id = "IB66", file = "PlayerCodex/Core/Importers/BlacklistWarden.lua", desc = "probe: rawget replaced by a plain index (an entry's server)", old = [==[textOf(rawget(entry, "server"))]==], new = [==[textOf(entry.server)]==] },
  { id = "IB67", file = "PlayerCodex/Core/Importers/BlacklistWarden.lua", desc = "probe: rawget replaced by a plain index (an entry's reason)", old = [==[textOf(rawget(entry, "reason"))]==], new = [==[textOf(entry.reason)]==] },
  { id = "IB68", file = "PlayerCodex/Core/Importers/PersonalPlayerNotes.lua", desc = "probe: rawget replaced by a plain index (profiles)", old = [==[tableOf(rawget(db, "profiles"))]==], new = [==[tableOf(db.profiles)]==] },
  { id = "IB69", file = "PlayerCodex/Core/Importers/PersonalPlayerNotes.lua", desc = "probe: rawget replaced by a plain index (a profile's reasons)", old = [==[tableOf(rawget(profile, "reasons"))]==], new = [==[tableOf(profile.reasons)]==] },
  { id = "IB70", file = "PlayerCodex/Core/Importers/PersonalPlayerNotes.lua", desc = "probe: rawget replaced by a plain index (a row's name)", old = [==[  local name = rawget(entry, "name")]==], new = [==[  local name = entry.name]==] },
  { id = "IB71", file = "PlayerCodex/Core/Importers/PersonalPlayerNotes.lua", desc = "probe: rawget replaced by a plain index (a row's realm)", old = [==[textOf(rawget(entry, "realm"))]==], new = [==[textOf(entry.realm)]==] },
  { id = "IB72", file = "PlayerCodex/Core/Importers/PersonalPlayerNotes.lua", desc = "probe: rawget replaced by a plain index (a row's reason)", old = [==[  local reason = rawget(entry, "reason")]==], new = [==[  local reason = entry.reason]==] },
  { id = "IB73", file = "PlayerCodex/Core/Importers/PersonalPlayerNotes.lua", desc = "probe: rawget replaced by a plain index (the reason id in reasons)", old = [==[tableOf(rawget(reasons, id))]==], new = [==[tableOf(reasons[id])]==] },
  { id = "IB74", file = "PlayerCodex/Core/Importers/PersonalPlayerNotes.lua", desc = "probe: rawget replaced by a plain index (a reason's label)", old = [==[r and rawget(r, "reason")]==], new = [==[r and r.reason]==] },
  { id = "IB75", file = "PlayerCodex/PlayerCodex_Mainline.toc", desc = "TOC: Personal Player Notes before Blacklist Warden (the pinned order)", old = "Core\\Importers\\BlacklistWarden.lua\nCore\\Importers\\PersonalPlayerNotes.lua\n", new = "Core\\Importers\\PersonalPlayerNotes.lua\nCore\\Importers\\BlacklistWarden.lua\n" },
  -- TASK-042 (executor): fresh probes that survived, pinned and promoted.
  { id = "IB76", file = "PlayerCodex/Core/Importers/PersonalPlayerNotes.lua", desc = "PPN surnameOf: the player's realm unknown (nil) is compared: an error, the whole read lost", old = [==[(own ~= nil and bare(realm) == bare(own))]==], new = [==[(bare(realm) == bare(own))]==] },
  { id = "IB77", file = "PlayerCodex/Core/Importers/PersonalPlayerNotes.lua", desc = "PPN read: a client that is no table is indexed (an error)", old = [==[  local surnames = type(client) == "table" and client.surnames == true]==], new = [==[  local surnames = client.surnames == true]==] },
  { id = "IB78", file = "PlayerCodex/Core/Importers/PersonalPlayerNotes.lua", desc = "PPN bare: periods kept (Names drops them from a realm)", old = [==[  return fold((realm:gsub("[%s%-%.]", "")))]==], new = [==[  return fold((realm:gsub("[%s%-]", "")))]==] },
  { id = "IB79", file = "PlayerCodex/Core/Importers/BlacklistWarden.lua", desc = "BLW keysOf: keys that are neither numbers nor strings dropped, uncounted", old = [==[  for _, k in ipairs(others) do numbers[#numbers + 1] = k end]==], new = [==[]==] },
  { id = "IB80", file = "PlayerCodex/Core/Importers/PersonalPlayerNotes.lua", desc = "PPN keysOf: keys that are neither numbers nor strings dropped, uncounted", old = [==[  for _, k in ipairs(others) do numbers[#numbers + 1] = k end]==], new = [==[]==] },
  -- TASK-040/041/042 validation iteration 1: the test-quality review's surviving probes.
  { id = "IB81", file = "PlayerCodex/Core/Importers/PersonalPlayerNotes.lua", desc = "PPN read: the surnames mode taken from the client's id, not from client.surnames (Forever without regional names)", old = [==[client.surnames == true]==], new = [==[client.id == "forever"]==] },
  { id = "IB82", file = "PlayerCodex/Core/Import.lua", desc = "clientOf: surnames from the client's id, not Client.UsesSurnames() (Forever without regional names)", old = [==[surnames = Client.UsesSurnames() }]==], new = [==[surnames = Client.IS_FOREVER }]==] },
  -- TASK-035: the list core, MarkerSlot iconOnly, the hook rule and the ScrollBox / lfg fakes (LC),
  -- then the /who surface and its fake (WH).
  { id = "LC01", file = "PlayerCodex/Integrations/Lists/Lists.lua", desc = "Paused: the lock is ignored (SOC-003)", old = [==[  return Guard.IsChatLocked() or Store.Setting("listMarkers") ~= true]==], new = [==[  return Store.Setting("listMarkers") ~= true]==] },
  { id = "LC02", file = "PlayerCodex/Integrations/Lists/Lists.lua", desc = "Paused: listMarkers is ignored (SOC-001)", old = [==[  return Guard.IsChatLocked() or Store.Setting("listMarkers") ~= true]==], new = [==[  return Guard.IsChatLocked()]==] },
  { id = "LC03", file = "PlayerCodex/Integrations/Lists/Lists.lua", desc = "Paused: the setting is read before the lock (SAFE-009)", old = [==[  return Guard.IsChatLocked() or Store.Setting("listMarkers") ~= true]==], new = [==[  return Store.Setting("listMarkers") ~= true or Guard.IsChatLocked()]==] },
  { id = "LC04", file = "PlayerCodex/Integrations/Lists/Lists.lua", desc = "Paused: a setting that is not there counts as on", old = [==[  return Guard.IsChatLocked() or Store.Setting("listMarkers") ~= true]==], new = [==[  return Guard.IsChatLocked() or Store.Setting("listMarkers") == false]==] },
  { id = "LC05", file = "PlayerCodex/Integrations/Lists/Lists.lua", desc = "hideAll: our slots stay shown", old = [==[    MarkerSlot.Hide(slot)
    surfaceOf[row].place(row, slot, false)]==], new = [==[    surfaceOf[row].place(row, slot, false)]==] },
  { id = "LC06", file = "PlayerCodex/Integrations/Lists/Lists.lua", desc = "hideAll: the writes are not put back (SOC-009)", old = [==[    MarkerSlot.Hide(slot)
    surfaceOf[row].place(row, slot, false)]==], new = [==[    MarkerSlot.Hide(slot)]==] },
  { id = "LC07", file = "PlayerCodex/Integrations/Lists/Lists.lua", desc = "hideAll: the rows' players stay (a stale hover after the pause)", old = [==[  for row in pairs(current) do current[row] = nil end
]==], new = [==[]==] },
  { id = "LC08", file = "PlayerCodex/Integrations/Lists/Lists.lua", desc = "Refresh: never hides", old = [==[  if Lists.Paused() then hideAll() end
end

local function onSetting]==], new = [==[end

local function onSetting]==] },
  { id = "LC09", file = "PlayerCodex/Integrations/Lists/Lists.lua", desc = "onSetting: listMarkers turning off does not refresh", old = [==[local SETTINGS = { listMarkers = true, markerShowIcon]==], new = [==[local SETTINGS = { markerShowIcon]==] },
  { id = "LC10", file = "PlayerCodex/Integrations/Lists/Lists.lua", desc = "no Store subscription", old = [==[    Store.OnChange(onSetting)
]==], new = [==[]==] },
  { id = "LC11", file = "PlayerCodex/Integrations/Lists/Lists.lua", desc = "no Guard subscription: a restriction starting hides nothing at once", old = [==[    Guard.OnChange(onLock)
]==], new = [==[]==] },
  { id = "LC12", file = "PlayerCodex/Integrations/Lists/Lists.lua", desc = "hover: the lock check moved below the first read (SAFE-009)", old = [==[  if Lists.Paused() then return end
  if not Guard.CanRead(row) then return end
  local who = current[row]]==], new = [==[  if not Guard.CanRead(row) then return end
  if Lists.Paused() then return end
  local who = current[row]]==] },
  { id = "LC13", file = "PlayerCodex/Integrations/Lists/Lists.lua", desc = "hover: a tooltip another frame shows gets the note", old = [==[  if visible and not yes(tip:IsOwned(row)) then
    shown[row] = nil -- another frame has it now: whatever ours was is gone
    return
  end
]==], new = [==[]==] },
  { id = "LC14", file = "PlayerCodex/Integrations/Lists/Lists.lua", desc = "hover: Blizzard's shown tooltip is replaced by ours", old = [==[  local visible = yes(tip:IsShown())]==], new = [==[  local visible = false]==] },
  { id = "LC15", file = "PlayerCodex/Integrations/Lists/Lists.lua", desc = "hover: the tooltip is not shown again (no resize)", old = [==[  ns.NoteTooltip.AddNoteBlock(tip, note, NOTE_LINES, NOTE_COLUMNS)
  tip:Show()]==], new = [==[  ns.NoteTooltip.AddNoteBlock(tip, note, NOTE_LINES, NOTE_COLUMNS)]==] },
  { id = "LC16", file = "PlayerCodex/Integrations/Lists/Lists.lua", desc = "hover: the comment cut to 2 lines, not the unit tooltip's 4 (SOC-007)", old = [==[local NOTE_LINES, NOTE_COLUMNS = 4, 34]==], new = [==[local NOTE_LINES, NOTE_COLUMNS = 2, 34]==] },
  { id = "LC17", file = "PlayerCodex/Integrations/Lists/Lists.lua", desc = "whoOf: elementData is not vetted", old = [==[  if not Guard.CanRead(elementData) or type(elementData) ~= "table" then return nil end
  local name, second = surface.name(row, elementData)]==], new = [==[  if type(elementData) ~= "table" then return nil end
  local name, second = surface.name(row, elementData)]==] },
  { id = "LC18", file = "PlayerCodex/Integrations/Lists/Lists.lua", desc = "whoOf: the name is not vetted (Names re-vets: the rule only)", old = [==[  if not Guard.CanRead(name) or not Guard.CanRead(second) then return nil end]==], new = [==[  if not Guard.CanRead(second) then return nil end]==] },
  { id = "LC19", file = "PlayerCodex/Integrations/Lists/Lists.lua", desc = "whoOf: a Forever first name alone is keyed (SOC-005)", old = [==[  if not full then return nil end
]==], new = [==[]==] },
  { id = "LC20", file = "PlayerCodex/Integrations/Lists/Lists.lua", desc = "whoOf: the realm given apart is dropped (SOC-005)", old = [==[  local key, full = Names.FromParts(name, second)]==], new = [==[  local key, full = Names.FromParts(name)]==] },
  { id = "LC21", file = "PlayerCodex/Integrations/Lists/Lists.lua", desc = "optsFor: a room smaller than the icon still draws", old = [==[  if room == nil or room < size then return nil end]==], new = [==[  if room == nil then return nil end]==] },
  { id = "LC22", file = "PlayerCodex/Integrations/Lists/Lists.lua", desc = "optsFor: the icon and its gap do not come off the word's budget", old = [==[  if Marker.ShowIcon() then budget = room - size - ns.MarkerSlot.GAP end
]==], new = [==[]==] },
  { id = "LC23", file = "PlayerCodex/Integrations/Lists/Lists.lua", desc = "optsFor: a surface without room never draws", old = [==[  if surface.room == nil then return { size = opts.size, iconOnly = opts.iconOnly } end]==], new = [==[  if surface.room == nil then return nil end]==] },
  { id = "LC24", file = "PlayerCodex/Integrations/Lists/Lists.lua", desc = "optsFor: iconOnly is not passed on with a room", old = [==[  return { size = size, budget = budget, iconOnly = opts.iconOnly, wholeWord = true }]==], new = [==[  return { size = size, budget = budget, wholeWord = true }]==] },
  { id = "LC25", file = "PlayerCodex/Integrations/Lists/Lists.lua", desc = "draw: the row is not vetted", old = [==[  if not Guard.CanRead(row) or type(row) ~= "table" or type(row.HookScript) ~= "function" then return end]==], new = [==[  if type(row) ~= "table" or type(row.HookScript) ~= "function" then return end]==] },
  { id = "LC26", file = "PlayerCodex/Integrations/Lists/Lists.lua", desc = "draw: OnEnter and OnLeave hooked on every initialize", old = [==[  if not hooked[row] then
    hooked[row] = true
    row:HookScript("OnEnter", hover)
    row:HookScript("OnLeave", leave)
  end]==], new = [==[  row:HookScript("OnEnter", hover)
  row:HookScript("OnLeave", leave)]==] },
  { id = "LC27", file = "PlayerCodex/Integrations/Lists/Lists.lua", desc = "draw: an unkeyed row keeps the previous player (SOC-008)", old = [==[  current[row] = who
]==], new = [==[  if who then current[row] = who end
]==] },
  { id = "LC28", file = "PlayerCodex/Integrations/Lists/Lists.lua", desc = "draw: a reused row's slot stays shown (SOC-006)", old = [==[    if slot then
      MarkerSlot.Hide(slot)
      surface.place(row, slot, false)]==], new = [==[    if slot then
      surface.place(row, slot, false)]==] },
  { id = "LC29", file = "PlayerCodex/Integrations/Lists/Lists.lua", desc = "draw: a reused row's writes are not put back (SOC-009)", old = [==[    if slot then
      MarkerSlot.Hide(slot)
      surface.place(row, slot, false)]==], new = [==[    if slot then
      MarkerSlot.Hide(slot)]==] },
  { id = "LC30", file = "PlayerCodex/Integrations/Lists/Lists.lua", desc = "draw: place does not learn the slot's width", old = [==[  surface.place(row, slot, true, MarkerSlot.Set(slot, note.status, opts))]==], new = [==[  MarkerSlot.Set(slot, note.status, opts)
  surface.place(row, slot, true, 0)]==] },
  { id = "LC31", file = "PlayerCodex/Integrations/Lists/Lists.lua", desc = "onInit: the lock check moved below the first read (the AC's probe, SAFE-009)", old = [==[  if Lists.Paused() then
    hideAll()
    return
  end
  if not Guard.CanRead(ownerOrRow) then return end]==], new = [==[  if not Guard.CanRead(ownerOrRow) then return end
  if Lists.Paused() then
    hideAll()
    return
  end]==] },
  { id = "LC32", file = "PlayerCodex/Integrations/Lists/Lists.lua", desc = "onInit: ForEachFrame's (row, elementData) shape is not shifted", old = [==[  if attaching ~= nil then return attaching, first, second end]==], new = [==[  if attaching ~= nil then return attaching, second, third end]==] },
  { id = "LC33", file = "PlayerCodex/Integrations/Lists/Lists.lua", desc = "Attach: a second Attach registers again", old = [==[  if attached[scrollBox] then return true end
]==], new = [==[]==] },
  { id = "LC34", file = "PlayerCodex/Integrations/Lists/Lists.lua", desc = "Attach: the rows already shown are not walked", old = [==[  ScrollUtil.AddInitializedFrameCallback(scrollBox, onInit, owner, true)]==], new = [==[  ScrollUtil.AddInitializedFrameCallback(scrollBox, onInit, owner, false)]==] },
  { id = "LC35", file = "PlayerCodex/Integrations/Lists/Lists.lua", desc = "Attach: a table without the ScrollBox methods is attached", old = [==[    or type(scrollBox.ForEachFrame) ~= "function" or type(scrollBox.RegisterCallback) ~= "function" then]==], new = [==[    then]==] },
  { id = "LC36", file = "PlayerCodex/Integrations/Lists/Lists.lua", desc = "Attach: an id that is no string is taken", old = [==[  if type(id) ~= "string" or not Guard.CanRead(scrollBox)]==], new = [==[  if not Guard.CanRead(scrollBox)]==] },
  { id = "LC37", file = "PlayerCodex/UI/MarkerSlot.lua", desc = "Set: iconOnly is ignored (the word shows in the guild gap)", old = [==[  if not opts.iconOnly and Marker.ShowWord() then]==], new = [==[  if Marker.ShowWord() then]==] },
  { id = "LC38", file = "spec/helpers/static_rules.lua", desc = "hook rule: AddInitializedFrameCallback is not checked", old = [==[word("hooksecurefunc"), word("AddInitializedFrameCallback"), ]==], new = [==[word("hooksecurefunc"), ]==] },
  { id = "LC39", file = "spec/helpers/static_rules.lua", desc = "hook rule: Lists.lua's form is not allowed", old = [==[  if file:find(LISTS_FILE) then rest = rest:gsub(SCROLL_FORM, "") end
]==], new = [==[]==] },
  { id = "LC40", file = "spec/helpers/static_rules.lua", desc = "hook rule: any fourth argument passes", old = [==[%s*,%s*true%s*%)"]==], new = [==[%s*,%s*[%w_]+%s*%)"]==] },
  { id = "LC41", file = "spec/helpers/scrollbox.lua", desc = "fake: iterateExisting passes the owner first (hides the shape)", old = [==[    if iterateExisting then box:ForEachFrame(callback) end]==], new = [==[    if iterateExisting then box:ForEachFrame(function(f, e) return callback(owner, f, e) end) end]==] },
  { id = "LC42", file = "spec/helpers/scrollbox.lua", desc = "fake: ForEachFrame does not stop at a true result", old = [==[      if result then return result end
]==], new = [==[]==] },
  { id = "LC43", file = "spec/helpers/scrollbox.lua", desc = "fake: OnInitializedFrame fires before the row's initializer", old = [==[  if init then init(frame, frame:GetElementData()) end
  box:TriggerEvent("OnInitializedFrame", frame, frame:GetElementData())
end]==], new = [==[  box:TriggerEvent("OnInitializedFrame", frame, frame:GetElementData())
  if init then init(frame, frame:GetElementData()) end
end]==] },
  { id = "LC44", file = "spec/helpers/scrollbox.lua", desc = "fake: a numeric owner is accepted", old = [==[    elseif type(owner) == "number" then]==], new = [==[    elseif false then]==] },
  { id = "LC45", file = "spec/helpers/scrollbox.lua", desc = "fake: an owner's second registration keeps the first", old = [==[    self:UnregisterCallback(event, owner)
    local list]==], new = [==[    local list]==] },
  { id = "LC46", file = "PlayerCodex/PlayerCodex_Mainline.toc", desc = "Lists.lua is not in the TOC", old = [==[Integrations\Lists\Lists.lua
]==], new = [==[]==] },
  { id = "LC47", file = "PlayerCodex/Integrations/Lists/Lists.lua", desc = "hover: our tooltip for an unnoted player (the owner's rule)", old = [==[  local note = Store.Get(who.key)
  if note == nil then return end]==], new = [==[  local note = Store.Get(who.key) or { status = "neutral", comment = "" }]==] },
  { id = "LC48", file = "PlayerCodex/Integrations/Lists/Lists.lua", desc = "leave: hides the tooltip though Blizzard showed it", old = [==[  if not Guard.CanRead(row) or not shown[row] then return end]==], new = [==[  if not Guard.CanRead(row) then return end]==] },
  { id = "LC49", file = "PlayerCodex/Integrations/Lists/Lists.lua", desc = "leave: hides a tooltip another frame owns now", old = [==[  if yes(GameTooltip:IsOwned(row)) then GameTooltip:Hide() end]==], new = [==[  GameTooltip:Hide()]==] },
  { id = "LC50", file = "PlayerCodex/Integrations/Lists/Lists.lua", desc = "hover: a stale claim of ours survives another frame taking GameTooltip", old = [==[    shown[row] = nil -- another frame has it now: whatever ours was is gone
]==], new = [==[]==] },
  { id = "LC51", file = "PlayerCodex/Integrations/Lists/Lists.lua", desc = "hideAll: the marks of our tooltip survive the pause", old = [==[    shown[row] = nil
    ours = true]==], new = [==[    ours = true]==] },
  { id = "LC52", file = "PlayerCodex/Integrations/Lists/Lists.lua", desc = "hover: our tooltip without the 268 width", old = [==[    tip:SetMinimumWidth(Lists.WIDTH)
]==], new = [==[]==] },
  { id = "LC53", file = "PlayerCodex/Integrations/Lists/Lists.lua", desc = "hover: the surface's anchor is ignored", old = [==[    tip:SetOwner(row, who.surface.anchor or ANCHOR)]==], new = [==[    tip:SetOwner(row, ANCHOR)]==] },
  { id = "LC54", file = "PlayerCodex/Integrations/Lists/Lists.lua", desc = "hover: the default anchor is not ANCHOR_RIGHT", old = [==[local ANCHOR = "ANCHOR_RIGHT"]==], new = [==[local ANCHOR = "ANCHOR_LEFT"]==] },
  { id = "LC55", file = "PlayerCodex/Integrations/Lists/Lists.lua", desc = "hover: the name is not escaped", old = [==[    tip:AddLine(Format.Escape(who.name), r, g, b, true)]==], new = [==[    tip:AddLine(who.name, r, g, b, true)]==] },
  { id = "LC56", file = "PlayerCodex/Integrations/Lists/Lists.lua", desc = "hover: the name line does not wrap", old = [==[    tip:AddLine(Format.Escape(who.name), r, g, b, true)]==], new = [==[    tip:AddLine(Format.Escape(who.name), r, g, b)]==] },
  { id = "LC57", file = "PlayerCodex/Integrations/Lists/Lists.lua", desc = "hover: the class colour is ignored", old = [==[    local r, g, b = Format.ClassColor(who.class)]==], new = [==[    local r, g, b = Format.ClassColor(nil)]==] },
  { id = "LC58", file = "PlayerCodex/Integrations/Lists/Lists.lua", desc = "hover: our tooltip is not marked as ours (leave never hides it)", old = [==[    shown[row] = true
]==], new = [==[]==] },
  { id = "LC59", file = "PlayerCodex/Integrations/Lists/Lists.lua", desc = "whoOf: the realm given apart is not shown", old = [==[  if type(second) == "string" then name = name .. "-" .. second end
]==], new = [==[]==] },
  { id = "LC60", file = "PlayerCodex/Integrations/Lists/Lists.lua", desc = "classOf: the class is not vetted", old = [==[  if not Guard.CanRead(class) or type(class) ~= "string" then return nil end]==], new = [==[  if type(class) ~= "string" then return nil end]==] },
  { id = "LC61", file = "PlayerCodex/Integrations/Lists/Lists.lua", desc = "classOf: a surface without class is called anyway", old = [==[  if surface.class == nil then return nil end
]==], new = [==[]==] },
  { id = "LC62", file = "PlayerCodex/Integrations/Lists/Lists.lua", desc = "draw: the class is never read", old = [==[  if note then who.class = classOf(surface, row, elementData) end
]==], new = [==[]==] },
  { id = "LC63", file = "PlayerCodex/Integrations/Lists/Lists.lua", desc = "Attach: a room that is no function is taken", old = [==[    or type(surface.opts) ~= "table" or not optional(surface.room, "function")]==], new = [==[    or type(surface.opts) ~= "table"]==] },
  { id = "LC64", file = "PlayerCodex/Integrations/Lists/Lists.lua", desc = "Attach: a class that is no function is taken", old = [==[    or not optional(surface.class, "function") or not optional(surface.anchor, "string") then]==], new = [==[    or not optional(surface.anchor, "string") then]==] },
  { id = "LC65", file = "PlayerCodex/Integrations/Lists/Lists.lua", desc = "Attach: an anchor that is no string is taken", old = [==[    or not optional(surface.class, "function") or not optional(surface.anchor, "string") then]==], new = [==[    or not optional(surface.class, "function") then]==] },
  { id = "LC66", file = "PlayerCodex/Integrations/Lists/Lists.lua", desc = "optional: anything passes", old = [==[  return v == nil or type(v) == kind]==], new = [==[  return true]==] },
  { id = "LC67", file = "PlayerCodex/Integrations/Lists/Lists.lua", desc = "leave: the lock is not asked first (SAFE-009)", old = [==[  if Guard.IsChatLocked() then return end
  if not Guard.CanRead(row) or not shown[row] then return end]==], new = [==[  if not Guard.CanRead(row) or not shown[row] then return end]==] },
  { id = "LC68", file = "PlayerCodex/Integrations/Lists/Lists.lua", desc = "Lists.WIDTH wider than DESIGN's 268", old = [==[Lists.WIDTH = 268]==], new = [==[Lists.WIDTH = 300]==] },
  { id = "LC70", file = "spec/helpers/scrollbox.lua", desc = "fake: template rows made without their template", old = [==[    if kind then
      frame = box._client.globals.CreateFrame(kind, nil, box.ScrollTarget, template)]==], new = [==[    if false then
      frame = box._client.globals.CreateFrame(kind, nil, box.ScrollTarget, template)]==] },
  { id = "LC71", file = "spec/helpers/static_rules.lua", desc = "hook rule: the Lists file pattern takes the whole folder", old = [==[local LISTS_FILE = "PlayerCodex/Integrations/Lists/Lists%.lua$"]==], new = [==[local LISTS_FILE = "PlayerCodex/Integrations/Lists/"]==] },
  { id = "LC72", file = "spec/helpers/lfg_forever.lua", desc = "fake: the Group Finder's load ignores without = { \"LFGWhoListFrame\" }", old = [==[    if not opts.retail and not skip.LFGWhoListFrame then]==], new = [==[    if not opts.retail then]==] },
  { id = "LC73", file = "spec/helpers/lfg_forever.lua", desc = "fake: the Group Finder's load builds no /who list", old = [==[    if not opts.retail and not skip.LFGWhoListFrame then]==], new = [==[    if false then]==] },
  { id = "WH01", file = "PlayerCodex/Integrations/Lists/Who.lua", desc = "infoOf: info is not vetted", old = [==[  if not Guard.CanRead(info) or type(info) ~= "table" then return nil end]==], new = [==[  if type(info) ~= "table" then return nil end]==] },
  { id = "WH02", file = "PlayerCodex/Integrations/Lists/Who.lua", desc = "name: fullName is not vetted (Names re-vets: the rule only)", old = [==[  if not Guard.CanRead(fullName) or type(fullName) ~= "string" then return nil end]==], new = [==[  if type(fullName) ~= "string" then return nil end]==] },
  { id = "WH03", file = "PlayerCodex/Integrations/Lists/Who.lua", desc = "Forever: the invite button does not bound the room", old = [==[  if shown then
    stop = vetted(invite:GetLeft(), "number")]==], new = [==[  if false then
    stop = vetted(invite:GetLeft(), "number")]==] },
  { id = "WH04", file = "PlayerCodex/Integrations/Lists/Who.lua", desc = "Forever: the slot may touch the invite button", old = [==[    stop = stop - GAP
]==], new = [==[]==] },
  { id = "WH05", file = "PlayerCodex/Integrations/Lists/Who.lua", desc = "Forever: no 40% bound", old = [==[  return math.min(Lists.BUDGET * (right - left), stop - left - x)]==], new = [==[  return stop - left - x]==] },
  { id = "WH06", file = "PlayerCodex/Integrations/Lists/Who.lua", desc = "Forever: the larger of the two bounds", old = [==[  return math.min(Lists.BUDGET * (right - left), stop - left - x)]==], new = [==[  return math.max(Lists.BUDGET * (right - left), stop - left - x)]==] },
  { id = "WH07", file = "PlayerCodex/Integrations/Lists/Who.lua", desc = "Forever: the slot touches the name's text", old = [==[  local x = text + GAP]==], new = [==[  local x = text]==] },
  { id = "WH08", file = "PlayerCodex/Integrations/Lists/Who.lua", desc = "Forever: a hidden invite button still bounds the room (own row)", old = [==[  local text, shown = vetted(fs:GetStringWidth(), "number"), vetted(invite:IsShown(), "boolean")]==], new = [==[  local text, shown = vetted(fs:GetStringWidth(), "number"), true]==] },
  { id = "WH09", file = "PlayerCodex/Integrations/Lists/Who.lua", desc = "Forever: the slot at the name region's right end (over the invite button)", old = [==[  slot.tex:SetPoint("LEFT", spot.name, "LEFT", spot.x, 0)]==], new = [==[  slot.tex:SetPoint("LEFT", spot.name, "RIGHT", GAP, 0)]==] },
  { id = "WH10", file = "PlayerCodex/Integrations/Lists/Who.lua", desc = "Retail: a Name with another anchor is shifted anyway", old = [==[  if fs == nil or vetted(fs:GetNumPoints(), "number") ~= 1 then return nil end]==], new = [==[  if fs == nil then return nil end]==] },
  { id = "WH11", file = "PlayerCodex/Integrations/Lists/Who.lua", desc = "Retail: a Name anchored at another point is shifted anyway", old = [==[  if vetted(point, "string") ~= "LEFT" or not vetted(rel, "table")]==], new = [==[  if not vetted(rel, "table")]==] },
  { id = "WH12", file = "PlayerCodex/Integrations/Lists/Who.lua", desc = "Retail: Blizzard's anchor is read again each time (shifts twice)", old = [==[  local r = records[row]
  if r ~= nil and intact(r)]==], new = [==[  local r = nil
  if r ~= nil and intact(r)]==] },
  { id = "WH13", file = "PlayerCodex/Integrations/Lists/Who.lua", desc = "Retail: no 40% bound", old = [==[  return Lists.BUDGET * r.width]==], new = [==[  return r.width]==] },
  { id = "WH14", file = "PlayerCodex/Integrations/Lists/Who.lua", desc = "Retail: the name is not narrowed (its right edge and Variable move)", old = [==[    r.name:SetWidth(r.width - r.shift)
]==], new = [==[]==] },
  { id = "WH15", file = "PlayerCodex/Integrations/Lists/Who.lua", desc = "Retail: the name shifted without the gap", old = [==[    r.name:SetPoint("LEFT", r.rel, r.relPoint, r.x + r.shift, r.y)]==], new = [==[    r.name:SetPoint("LEFT", r.rel, r.relPoint, r.x + width, r.y)]==] },
  { id = "WH16", file = "PlayerCodex/Integrations/Lists/Who.lua", desc = "Retail: the width is not put back", old = [==[    r.name:SetWidth(r.width)
]==], new = [==[]==] },
  { id = "WH17", file = "PlayerCodex/Integrations/Lists/Who.lua", desc = "Retail: the anchor is not put back", old = [==[    r.name:SetPoint("LEFT", r.rel, r.relPoint, r.x, r.y)
    r.name:SetWidth(r.width)]==], new = [==[    r.name:SetWidth(r.width)]==] },
  { id = "WH18", file = "PlayerCodex/Integrations/Lists/Who.lua", desc = "Forever: the icon at 13, not 16", old = [==[opts = { size = Icons.SIZES.row }]==], new = [==[opts = { size = Icons.SIZES.tooltip }]==] },
  { id = "WH19", file = "PlayerCodex/Integrations/Lists/Who.lua", desc = "Retail: the icon at 16, not 13", old = [==[opts = { size = Icons.SIZES.tooltip }]==], new = [==[opts = { size = Icons.SIZES.row }]==] },
  { id = "WH20", file = "PlayerCodex/Integrations/Lists/Who.lua", desc = "Forever: the wrong addon is watched", old = [==["Blizzard_GroupFinder_VanillaStyle", activateForever]==], new = [==["Blizzard_GroupFinder", activateForever]==] },
  { id = "WH21", file = "PlayerCodex/Integrations/Lists/Who.lua", desc = "Retail: the wrong addon is watched", old = [==["Blizzard_FriendsFrame", activateRetail]==], new = [==["Blizzard_Communities", activateRetail]==] },
  { id = "WH22", file = "PlayerCodex/Integrations/Lists/Who.lua", desc = "a missing list leaves no debug note (SOC-002)", old = [==[  return false, path]==], new = [==[  return false]==] },
  { id = "WH23", file = "PlayerCodex/Integrations/Lists/Who.lua", desc = "Forever attaches Retail's frame", old = [==[  return attach("LFGWhoListFrame.ScrollBox", LFGWhoListFrame, FOREVER)]==], new = [==[  return attach("LFGWhoListFrame.ScrollBox", WhoFrame, FOREVER)]==] },
  { id = "WH24", file = "spec/helpers/who.lua", desc = "fake: OnEnter shows a tooltip for every row", old = [==[  if self.tooltip1 and self.tooltip2 and self.tooltip3 then]==], new = [==[  if true then]==] },
  { id = "WH25", file = "spec/helpers/who.lua", desc = "fake: the invite button shows on the player's own row", old = [==[      row.InviteButton:SetShown(info.fullName ~= W.player)]==], new = [==[      row.InviteButton:SetShown(true)]==] },
  { id = "WH26", file = "spec/helpers/who.lua", desc = "fake: Retail's Name 120 wide", old = [==[  name:SetWidth(106)]==], new = [==[  name:SetWidth(120)]==] },
  { id = "WH27", file = "spec/helpers/who.lua", desc = "fake: Variable hangs from the row, not Name's right", old = [==[  variable:SetPoint("LEFT", name, "RIGHT", 5, 0)]==], new = [==[  variable:SetPoint("LEFT", 117, 0)]==] },
  { id = "WH28", file = "PlayerCodex/PlayerCodex_Mainline.toc", desc = "Who.lua is not in the TOC", old = [==[Integrations\Lists\Who.lua
]==], new = [==[]==] },
  { id = "WH29", file = "PlayerCodex/Integrations/Lists/Who.lua", desc = "our tooltip not at Blizzard's anchor", old = [==[local ANCHOR = "ANCHOR_LEFT"]==], new = [==[local ANCHOR = "ANCHOR_RIGHT"]==] },
  { id = "WH30", file = "PlayerCodex/Integrations/Lists/Who.lua", desc = "Forever's surface gives no class", old = [==[local FOREVER = { name = name, class = class, anchor = ANCHOR,]==], new = [==[local FOREVER = { name = name, anchor = ANCHOR,]==] },
  { id = "WH31", file = "PlayerCodex/Integrations/Lists/Who.lua", desc = "Retail's surface names no anchor", old = [==[local RETAIL = { name = name, class = class, anchor = ANCHOR,]==], new = [==[local RETAIL = { name = name, class = class,]==] },
  { id = "WH32", file = "PlayerCodex/Integrations/Lists/Who.lua", desc = "infoOf: elementData is not vetted (the core vets it first: the rule only)", old = [==[  if not Guard.CanRead(elementData) or type(elementData) ~= "table" then return nil end
  local info = elementData.info]==], new = [==[  if type(elementData) ~= "table" then return nil end
  local info = elementData.info]==] },
  { id = "WH33", file = "PlayerCodex/Integrations/Lists/Who.lua", desc = "class: the class file is not the row's", old = [==[  return vetted(info.filename, "string")]==], new = [==[  return vetted(info.classStr, "string")]==] },
  { id = "WH34", file = "PlayerCodex/Integrations/Lists/Who.lua", desc = "Retail's room read from a Name that is not a table", old = [==[  local fs = vetted(row.Name, "table")
  if fs == nil or]==], new = [==[  local fs = row.Name
  if fs == nil or]==] },
  { id = "WH35", file = "spec/helpers/who.lua", desc = "fake: Blizzard's row tooltip at another anchor", old = [==[    tip:SetOwner(self, "ANCHOR_LEFT")]==], new = [==[    tip:SetOwner(self, "ANCHOR_RIGHT")]==] },
  { id = "WH36", file = "spec/helpers/who.lua", desc = "fake: Forever's Name does not span the row", old = [==[  name:SetPoint("TOPLEFT", 10, -8)
  name:SetPoint("RIGHT")]==], new = [==[  name:SetPoint("TOPLEFT", 10, -8)]==] },
  { id = "WH37", file = "spec/helpers/who.lua", desc = "fake: Forever's invite button at the row's right edge", old = [==[  invite:SetPoint("RIGHT", -20, 0)]==], new = [==[  invite:SetPoint("RIGHT", 0, 0)]==] },
  { id = "WH38", file = "spec/helpers/who.lua", desc = "fake: a cut name alone gives no tooltip", old = [==[      and (row.Variable:IsTruncated() or row.Level:IsTruncated() or row.Name:IsTruncated())]==], new = [==[      and (row.Variable:IsTruncated() or row.Level:IsTruncated())]==] },
  { id = "WH39", file = "spec/helpers/who.lua", desc = "fake: Retail's row extent is one font height", old = [==[        view:SetElementExtent(h + h + 2) -- FriendsFrame.lua:393-398]==], new = [==[        view:SetElementExtent(h + 2) -- FriendsFrame.lua:393-398]==] },
  -- TASK-035 fresh probes that survived the first pass, each pinned by a new spec, then promoted.
  { id = "LC74", file = "PlayerCodex/Integrations/Lists/Lists.lua", desc = "Attach: attaching is not cleared after the walk", old = [==[  attaching = nil
]==], new = [==[]==] },
  { id = "LC76", file = "PlayerCodex/Integrations/Lists/Lists.lua", desc = "hover: Show called before the note block", old = [==[  ns.NoteTooltip.AddNoteBlock(tip, note, NOTE_LINES, NOTE_COLUMNS)
  tip:Show()]==], new = [==[  tip:Show()
  ns.NoteTooltip.AddNoteBlock(tip, note, NOTE_LINES, NOTE_COLUMNS)]==] },
  { id = "WH40", file = "PlayerCodex/Integrations/Lists/Who.lua", desc = "infoOf: an info that is no table is indexed", old = [==[  if not Guard.CanRead(info) or type(info) ~= "table" then return nil end]==], new = [==[  if not Guard.CanRead(info) then return nil end]==] },
  { id = "WH41", file = "PlayerCodex/Integrations/Lists/Who.lua", desc = "record: an unreadable width is taken", old = [==[    or not vetted(x, "number") or not vetted(y, "number") or width == nil then]==], new = [==[    or not vetted(x, "number") or not vetted(y, "number") then]==] },
  { id = "WH42", file = "PlayerCodex/Integrations/Lists/Who.lua", desc = "foreverRoom: an unreadable invite left is used", old = [==[    if stop == nil then return nil end
]==], new = [==[]==] },
  { id = "WH43", file = "PlayerCodex/Integrations/Lists/Who.lua", desc = "foreverRoom: an unreadable shown state counts as hidden", old = [==[  if not (left and right and text) or shown == nil then return nil end]==], new = [==[  if not (left and right and text) then return nil end]==] },
  { id = "WH44", file = "PlayerCodex/Integrations/Lists/Who.lua", desc = "record: a Name hung from a non-table", old = [==[  if vetted(point, "string") ~= "LEFT" or not vetted(rel, "table") or not vetted(relPoint, "string")]==], new = [==[  if vetted(point, "string") ~= "LEFT" or not vetted(relPoint, "string")]==] },
  -- TASK-035 iteration 1: validation-found guards.
  { id = "WH45", file = "PlayerCodex/Integrations/Lists/Who.lua", desc = "foreverPlace narrows Blizzard's Name (a write Forever never makes)", old = [==[  slot.tex:SetPoint("LEFT", spot.name, "LEFT", spot.x, 0)]==], new = [==[  slot.tex:SetPoint("LEFT", spot.name, "LEFT", spot.x, 0)
  spot.name:SetWidth(spot.name:GetWidth() - 1)]==] },
  { id = "WH46", file = "PlayerCodex/Integrations/Lists/Who.lua", desc = "foreverRoom resizes Blizzard's Name while measuring", old = [==[  spots[row] = { name = fs, x = x }]==], new = [==[  spots[row] = { name = fs, x = x }
  fs:SetWidth(right - left - x)]==] },
  { id = "WH47", file = "PlayerCodex/Integrations/Lists/Who.lua", desc = "foreverPlace re-anchors Blizzard's invite button", old = [==[  slot.tex:SetPoint("LEFT", spot.name, "LEFT", spot.x, 0)]==], new = [==[  slot.tex:SetPoint("LEFT", spot.name, "LEFT", spot.x, 0)
  row.InviteButton:ClearAllPoints()]==] },
  -- TASK-035 iteration 1: tooltip follows the row (test-quality-reviewer-iter1-2), the lock hides ours
  -- (security-reviewer-iter1-2), the stale Retail record (security-reviewer-iter1-4).
  { id = "LC77", file = "PlayerCodex/Integrations/Lists/Lists.lua", desc = "hideAll: our tooltip is not taken down when the lists pause", old = [==[  if ours then GameTooltip:Hide() end]==], new = [==[]==] },
  { id = "LC78", file = "PlayerCodex/Integrations/Lists/Lists.lua", desc = "hideAll: GameTooltip hides on every pause, ours or not", old = [==[  if ours then GameTooltip:Hide() end]==], new = [==[  GameTooltip:Hide()]==] },
  { id = "LC79", file = "PlayerCodex/Integrations/Lists/Lists.lua", desc = "leave: the row stays marked as ours after its tooltip went", old = [==[  shown[row] = nil
  if yes(GameTooltip:IsOwned(row)) then GameTooltip:Hide() end]==], new = [==[  if yes(GameTooltip:IsOwned(row)) then GameTooltip:Hide() end]==] },
  { id = "LC80", file = "PlayerCodex/Integrations/Lists/Lists.lua", desc = "draw: our tooltip of the row's previous player stays on an in-place initialize", old = [==[    leave(row)
    if yes(row:IsMouseOver()) then hover(row) end]==], new = [==[    if yes(row:IsMouseOver()) then hover(row) end]==] },
  { id = "LC81", file = "PlayerCodex/Integrations/Lists/Lists.lua", desc = "draw: the new player's tooltip is not shown on an in-place initialize", old = [==[    leave(row)
    if yes(row:IsMouseOver()) then hover(row) end]==], new = [==[    leave(row)]==] },
  { id = "LC82", file = "PlayerCodex/Integrations/Lists/Lists.lua", desc = "hover: a second enter with our tooltip up adds the note again", old = [==[  if visible and shown[row] then return end -- ours is already up for this row, with its player's note
]==], new = [==[]==] },
  { id = "LC83", file = "PlayerCodex/Integrations/Lists/Lists.lua", desc = "hover: a second enter drops the claim on our tooltip (no leave hides it)", old = [==[  if visible and shown[row] then return end -- ours is already up for this row, with its player's note]==], new = [==[  if visible and shown[row] then
    shown[row] = nil
    return
  end -- ours is already up for this row, with its player's note]==] },
  { id = "LC84", file = "PlayerCodex/Integrations/Lists/Lists.lua", desc = "onInit: the registry shape reads (row, elementData) one place early", old = [==[  if surface ~= nil then return surface, second, third end]==], new = [==[  if surface ~= nil then return surface, first, second end]==] },
  { id = "WH48", file = "PlayerCodex/Integrations/Lists/Who.lua", desc = "intact: our own shift counts as another addon's move", old = [==[near(vetted(x, "number"), r.x + shift)]==], new = [==[near(vetted(x, "number"), r.x)]==] },
  { id = "WH49", file = "PlayerCodex/Integrations/Lists/Who.lua", desc = "intact: a resized Name is still taken for ours", old = [==[
    and near(width, r.width - shift)]==], new = [==[]==] },
  { id = "WH50", file = "PlayerCodex/Integrations/Lists/Who.lua", desc = "intact: no tolerance for what the client keeps of our numbers", old = [==[local TOLERANCE = 0.001]==], new = [==[local TOLERANCE = 0]==] },
  { id = "WH51", file = "PlayerCodex/Integrations/Lists/Who.lua", desc = "retailPlace: restores over a Name another addon moved", old = [==[    if not Guard.IsChatLocked() and not intact(r) then]==], new = [==[    if false then]==] },
  { id = "WH52", file = "PlayerCodex/Integrations/Lists/Who.lua", desc = "retailPlace: the unmark reads Name even under the lock (the restriction)", old = [==[    if not Guard.IsChatLocked() and not intact(r) then]==], new = [==[    if not intact(r) then]==] },
  { id = "WH56", file = "PlayerCodex/Integrations/Lists/Who.lua", desc = "retailPlace: an unmark with only the setting off restores blindly over a Name another addon moved (DR-016)", old = [==[    if not Guard.IsChatLocked() and not intact(r) then]==], new = [==[    if not Lists.Paused() and not intact(r) then]==] },
  { id = "WH53", file = "PlayerCodex/Integrations/Lists/Who.lua", desc = "recordOf: a stale record is kept", old = [==[  if r ~= nil and intact(r) then return r end]==], new = [==[  if r ~= nil then return r end]==] },
  { id = "WH54", file = "PlayerCodex/Integrations/Lists/Who.lua", desc = "intact: a moved Name is compared with Blizzard's anchor, so our own write reads as foreign", old = [==[local fs, shift = r.name, r.moved and r.shift or 0]==], new = [==[local fs, shift = r.name, 0]==] },
  { id = "WH55", file = "PlayerCodex/Integrations/Lists/Who.lua", desc = "recordOf: a moved Name is dropped without taking the row as it is", old = [==[  r = record(row)
  records[row] = r
  return r]==], new = [==[  records[row] = nil
  return nil]==] },
  { id = "LC86", file = "spec/helpers/scrollbox.lua", desc = "fake: the row laid out under a resting cursor gets no OnEnter", old = [==[  if onEnter then onEnter(entered, false) end]==], new = [==[]==] },
  { id = "LC87", file = "spec/helpers/scrollbox.lua", desc = "fake: ReinitializeFrames does not run the initializer again", old = [==[      if view.initializer then view.initializer(frame, frame:GetElementData()) end
]==], new = [==[]==] },
  { id = "LC88", file = "spec/helpers/scrollbox.lua", desc = "fake: ReinitializeFrames signals no OnInitializedFrame", old = [==[      self:TriggerEvent("OnInitializedFrame", frame, frame:GetElementData())
    end
  end
  function w:ForEachFrame(func)]==], new = [==[    end
  end
  function w:ForEachFrame(func)]==] },
  -- TASK-037: the guild member list surface, two probes on the core and the member list fake (GU).
  { id = "GU01", file = "PlayerCodex/Integrations/Lists/Guild.lua", desc = "name: elementData is not vetted (the core vets it too: the vet row only)", old = [==[local function name(_, elementData)
  if not Guard.CanRead(elementData) or type(elementData) ~= "table" then return nil end]==], new = [==[local function name(_, elementData)
  if type(elementData) ~= "table" then return nil end]==] },
  { id = "GU02", file = "PlayerCodex/Integrations/Lists/Guild.lua", desc = "name: memberInfo is not vetted", old = [==[  local memberInfo = elementData.memberInfo
  if not Guard.CanRead(memberInfo) or type(memberInfo) ~= "table" then return nil end
  local memberName]==], new = [==[  local memberInfo = elementData.memberInfo
  if type(memberInfo) ~= "table" then return nil end
  local memberName]==] },
  { id = "GU03", file = "PlayerCodex/Integrations/Lists/Guild.lua", desc = "name: memberInfo.name read before memberInfo's Guard.CanRead (the task's probe)", old = [==[  local memberInfo = elementData.memberInfo
  if not Guard.CanRead(memberInfo) or type(memberInfo) ~= "table" then return nil end
  local memberName = memberInfo.name]==], new = [==[  local memberInfo = elementData.memberInfo
  local memberName = memberInfo.name
  if not Guard.CanRead(memberInfo) or type(memberInfo) ~= "table" then return nil end]==] },
  { id = "GU04", file = "PlayerCodex/Integrations/Lists/Guild.lua", desc = "name: the name is not vetted (the core re-vets it: the vet row only)", old = [==[  if not Guard.CanRead(memberName) or type(memberName) ~= "string" then return nil end]==], new = [==[  if type(memberName) ~= "string" then return nil end]==] },
  { id = "GU05", file = "PlayerCodex/Integrations/Lists/Guild.lua", desc = "name: an invitee's row is keyed too (D6: members only)", old = [==[  local memberInfo = elementData.memberInfo
  if not Guard.CanRead(memberInfo) or type(memberInfo) ~= "table" then return nil end
  local memberName]==], new = [==[  local memberInfo = elementData.memberInfo or elementData.invitationInfo and elementData.invitationInfo.invitee
  if not Guard.CanRead(memberInfo) or type(memberInfo) ~= "table" then return nil end
  local memberName]==] },
  { id = "GU06", file = "PlayerCodex/Integrations/Lists/Guild.lua", desc = "presence: an icon anchored at another point still sets the gap", old = [==[  if vetted(point, "string") ~= "LEFT" or not Guard.CanRead(rel) or not rawequal(rel, frame) then return nil end]==], new = [==[  if not Guard.CanRead(rel) or not rawequal(rel, frame) then return nil end]==] },
  { id = "GU07", file = "PlayerCodex/Integrations/Lists/Guild.lua", desc = "presence: an icon anchored on another frame still sets the gap", old = [==[  if vetted(point, "string") ~= "LEFT" or not Guard.CanRead(rel) or not rawequal(rel, frame) then return nil end]==], new = [==[  if vetted(point, "string") ~= "LEFT" or not Guard.CanRead(rel) then return nil end]==] },
  { id = "GU08", file = "PlayerCodex/Integrations/Lists/Guild.lua", desc = "presence: the icon's frame is not vetted", old = [==[  if vetted(point, "string") ~= "LEFT" or not Guard.CanRead(rel) or not rawequal(rel, frame) then return nil end]==], new = [==[  if vetted(point, "string") ~= "LEFT" or not rawequal(rel, frame) then return nil end]==] },
  { id = "GU09", file = "PlayerCodex/Integrations/Lists/Guild.lua", desc = "presence: an offset right of the frame widens the gap (not centred in 18)", old = [==[  return math.min(0, offset)]==], new = [==[  return offset]==] },
  { id = "GU10", file = "PlayerCodex/Integrations/Lists/Guild.lua", desc = "presence: the mobile icon's 2 units are ignored", old = [==[  return math.min(0, offset)]==], new = [==[  return 0]==] },
  { id = "GU11", file = "PlayerCodex/Integrations/Lists/Guild.lua", desc = "room: a name frame anchored at another point counts as the roster gap", old = [==[  if vetted(point, "string") ~= "LEFT" or not Guard.CanRead(rel) or not rawequal(rel, class)
]==], new = [==[  if not Guard.CanRead(rel) or not rawequal(rel, class)
]==] },
  { id = "GU12", file = "PlayerCodex/Integrations/Lists/Guild.lua", desc = "room: a name frame anchored on another region counts as the roster gap", old = [==[  if vetted(point, "string") ~= "LEFT" or not Guard.CanRead(rel) or not rawequal(rel, class)
]==], new = [==[  if vetted(point, "string") ~= "LEFT" or not Guard.CanRead(rel)
]==] },
  { id = "GU13", file = "PlayerCodex/Integrations/Lists/Guild.lua", desc = "room: the name frame's anchor region is not vetted", old = [==[  if vetted(point, "string") ~= "LEFT" or not Guard.CanRead(rel) or not rawequal(rel, class)
]==], new = [==[  if vetted(point, "string") ~= "LEFT" or not rawequal(rel, class)
]==] },
  { id = "GU14", file = "PlayerCodex/Integrations/Lists/Guild.lua", desc = "room: a name frame on the class icon's left edge counts as the gap", old = [==[    or vetted(relPoint, "string") ~= "RIGHT" then]==], new = [==[    then]==] },
  { id = "GU15", file = "PlayerCodex/Integrations/Lists/Guild.lua", desc = "room: the anchor's offset is not vetted", old = [==[  x = vetted(x, "number")
  if x == nil then return nil end]==], new = [==[  if x == nil then return nil end]==] },
  { id = "GU16", file = "PlayerCodex/Integrations/Lists/Guild.lua", desc = "room: no room kept clear (the icon may touch both neighbours)", old = [==[  local space = gap - 2 * CLEAR]==], new = [==[  local space = gap]==] },
  { id = "GU17", file = "PlayerCodex/Integrations/Lists/Guild.lua", desc = "room: CLEAR kept on one side only", old = [==[  local space = gap - 2 * CLEAR]==], new = [==[  local space = gap - CLEAR]==] },
  { id = "GU18", file = "PlayerCodex/Integrations/Lists/Guild.lua", desc = "CLEAR is 1, not 2", old = [==[local CLEAR = 2 -- at least 2]==], new = [==[local CLEAR = 1 -- at least 2]==] },
  { id = "GU19", file = "PlayerCodex/Integrations/Lists/Guild.lua", desc = "room: the icon centred at the gap's far end", old = [==[  spots[row] = { class = class, x = gap / 2 }]==], new = [==[  spots[row] = { class = class, x = gap }]==] },
  { id = "GU20", file = "PlayerCodex/Integrations/Lists/Guild.lua", desc = "place: the icon's left edge, not its centre, at the gap's middle", old = [==[  slot.tex:SetPoint("CENTER", spot.class, "RIGHT", spot.x, 0)]==], new = [==[  slot.tex:SetPoint("LEFT", spot.class, "RIGHT", spot.x, 0)]==] },
  { id = "GU21", file = "PlayerCodex/Integrations/Lists/Guild.lua", desc = "place: the icon centred on the class icon's top edge (not level with it)", old = [==[  slot.tex:SetPoint("CENTER", spot.class, "RIGHT", spot.x, 0)]==], new = [==[  slot.tex:SetPoint("CENTER", spot.class, "TOPRIGHT", spot.x, 0)]==] },
  { id = "GU22", file = "PlayerCodex/Integrations/Lists/Guild.lua", desc = "the icon at 16, not 13 (it no longer fits the gap)", old = [==[opts = { size = SIZE, iconOnly = true }]==], new = [==[opts = { size = Icons.SIZES.row, iconOnly = true }]==] },
  { id = "GU23", file = "PlayerCodex/Integrations/Lists/Guild.lua", desc = "iconOnly dropped: the word shows in the gap (the task's probe)", old = [==[opts = { size = SIZE, iconOnly = true }]==], new = [==[opts = { size = SIZE }]==] },
  { id = "GU24", file = "PlayerCodex/Integrations/Lists/Guild.lua", desc = "no room function: every row, the compact view too, gets the icon", old = [==[iconOnly = true }, room = room, place = place }]==], new = [==[iconOnly = true }, place = place }]==] },
  { id = "GU25", file = "PlayerCodex/Integrations/Lists/Guild.lua", desc = "the wrong addon is watched", old = [==[  ns.Compat.Watch("ListsGuild", "Blizzard_Communities", activate)]==], new = [==[  ns.Compat.Watch("ListsGuild", "Blizzard_GuildUI", activate)]==] },
  { id = "GU26", file = "PlayerCodex/Integrations/Lists/Guild.lua", desc = "a missing list leaves no debug note (SOC-002)", old = [==[  return false, "CommunitiesFrame.MemberList.ScrollBox"]==], new = [==[  return false]==] },
  { id = "GU27", file = "PlayerCodex/Integrations/Lists/Guild.lua", desc = "the member list frame itself is attached, not its ScrollBox", old = [==[  if list and Lists.Attach("Guild", list.ScrollBox, GUILD) then return true end]==], new = [==[  if list and Lists.Attach("Guild", list, GUILD) then return true end]==] },
  { id = "GU28", file = "PlayerCodex/PlayerCodex_Mainline.toc", desc = "Guild.lua is not in the TOC", old = [==[Integrations\Lists\Guild.lua
]==], new = [==[]==] },
  { id = "GU29", file = "PlayerCodex/Integrations/Lists/Lists.lua", desc = "onInit: the lock check below the owner read and the surface lookup (the AC's probe)", old = [==[  if Lists.Paused() then
    hideAll()
    return
  end
  if not Guard.CanRead(ownerOrRow) then return end
  local surface, row, elementData = shapeOf(ownerOrRow, second, third)
]==], new = [==[  if not Guard.CanRead(ownerOrRow) then return end
  local surface, row, elementData = shapeOf(ownerOrRow, second, third)
  if Lists.Paused() then
    hideAll()
    return
  end
]==] },
  { id = "GU30", file = "PlayerCodex/Integrations/Lists/Lists.lua", desc = "hover: the pause check dropped (a paused row that showed an icon adds its note)", old = [==[  if Lists.Paused() then return end
  if not Guard.CanRead(row) then return end
  local who = current[row]]==], new = [==[  if not Guard.CanRead(row) then return end
  local who = current[row]]==] },
  { id = "GU31", file = "spec/helpers/communities.lua", desc = "fake: the roster name frame 16, not 18, past the class icon", old = [==[    nf:SetPoint("LEFT", row.Class, "RIGHT", 18, 0)]==], new = [==[    nf:SetPoint("LEFT", row.Class, "RIGHT", 16, 0)]==] },
  { id = "GU32", file = "spec/helpers/communities.lua", desc = "fake: the compact view shows the class icon", old = [==[  for _, k in ipairs({ "Level", "Class", "Zone", "Rank", "Note" }) do row[k]:SetShown(expanded) end]==], new = [==[  for _, k in ipairs({ "Level", "Class", "Zone", "Rank", "Note" }) do row[k]:SetShown(true) end]==] },
  { id = "GU33", file = "spec/helpers/communities.lua", desc = "fake: the mobile presence icon stays at LEFT 0", old = [==[    icon:SetPoint("LEFT", -2, 0)
]==], new = [==[]==] },
  { id = "GU34", file = "spec/helpers/communities.lua", desc = "fake: the roster row shows its tooltip with every text fitting", old = [==[  if row.expanded and not (truncated(row.NameFrame.Name)]==], new = [==[  if false and not (truncated(row.NameFrame.Name)]==] },
  { id = "GU35", file = "spec/helpers/communities.lua", desc = "fake: chat lockdown leaves member data readable", old = [==[      elements[#elements + 1] = { memberInfo = locked() and lockedCopy(m) or m }]==], new = [==[      elements[#elements + 1] = { memberInfo = m }]==] },
  { id = "GU36", file = "spec/helpers/communities.lua", desc = "fake: a Battle.net club keeps the class icon", old = [==[    row.Level:Hide()
    row.Class:Hide()]==], new = [==[    row.Level:Hide()]==] },
  { id = "GU37", file = "spec/helpers/communities.lua", desc = "fake: Init does not lay the row out for the view", old = [==[    setExpanded(row, list, list.expandedDisplay)
    if elementData.invitationHeaderCount then]==], new = [==[    if elementData.invitationHeaderCount then]==] },
  { id = "GU38", file = "spec/helpers/communities.lua", desc = "fake: an unknown class still shows its icon", old = [==[    row.Class:SetShown(M.CLASSES[m.classID] ~= nil)]==], new = [==[    row.Class:Show()]==] },
  { id = "GU39", file = "PlayerCodex/Integrations/Lists/Guild.lua", desc = "class: elementData is not vetted (the vet row)", old = [==[local function class(_, elementData)
  if not Guard.CanRead(elementData) or type(elementData) ~= "table" then return nil end]==], new = [==[local function class(_, elementData)
  if type(elementData) ~= "table" then return nil end]==] },
  { id = "GU40", file = "PlayerCodex/Integrations/Lists/Guild.lua", desc = "class: the classID is not vetted (a secret one raises in GetClassInfo)", old = [==[  local classID = vetted(memberInfo.classID, "number")]==], new = [==[  local classID = memberInfo.classID]==] },
  { id = "GU41", file = "PlayerCodex/Integrations/Lists/Guild.lua", desc = "no class function: our tooltip's name loses the class colour", old = [==[local GUILD = { name = name, class = class, opts]==], new = [==[local GUILD = { name = name, opts]==] },
  { id = "GU42", file = "PlayerCodex/Integrations/Lists/Guild.lua", desc = "class: the race read as the class", old = [==[  local classID = vetted(memberInfo.classID, "number")]==], new = [==[  local classID = vetted(memberInfo.race, "number")]==] },
  { id = "GU43", file = "PlayerCodex/Integrations/Lists/Guild.lua", desc = "an anchor named that Blizzard's row tooltip does not use", old = [==[local GUILD = { name = name, class = class, opts]==], new = [==[local GUILD = { name = name, class = class, anchor = "ANCHOR_LEFT", opts]==] },
  { id = "GU44", file = "PlayerCodex/Integrations/Lists/Guild.lua", desc = "class: the class name (not the file) handed to the core", old = [==[  return info and vetted(info.classFile, "string")]==], new = [==[  return info and vetted(info.className, "string")]==] },
  { id = "GU45", file = "spec/helpers/creature_info.lua", desc = "fake: every class's file is WARRIOR", old = [==[        return { className = M.CLASSES[id], classFile = M.CLASS_FILES[id], classID = id }]==], new = [==[        return { className = M.CLASSES[id], classFile = "WARRIOR", classID = id }]==] },
  { id = "GU46", file = "spec/helpers/creature_info.lua", desc = "fake: a secret class id does not raise", old = [==[        untainted(id)
        if M.CLASSES[id] == nil then return nil end]==], new = [==[        if M.CLASSES[id] == nil then return nil end]==] },
  { id = "GU47", file = "spec/helpers/communities.lua", desc = "fake: the compact row's tooltip needs a cut text too", old = [==[  if row.expanded and not (truncated(row.NameFrame.Name)]==], new = [==[  if not (truncated(row.NameFrame.Name)]==] },
  { id = "GU48", file = "PlayerCodex/Integrations/Lists/Guild.lua", desc = "activate: CommunitiesFrame is not vetted (another addon's global raises) (probe P06)", old = [==[  local frame = vetted(CommunitiesFrame, "table")]==], new = [==[  local frame = CommunitiesFrame]==] },
  { id = "GU49", file = "PlayerCodex/Integrations/Lists/Guild.lua", desc = "activate: MemberList is not vetted (a field another addon set raises) (probe P07)", old = [==[  local list = frame and vetted(frame.MemberList, "table")]==], new = [==[  local list = frame and frame.MemberList]==] },
  { id = "GU50", file = "PlayerCodex/Integrations/Lists/Guild.lua", desc = "class: GetClassInfo is called without its function check (probe P08)", old = [==[ or type(creatureInfo.GetClassInfo) ~= "function" then return nil end]==], new = [==[ then return nil end]==] },
  { id = "GU51", file = "PlayerCodex/Integrations/Lists/Guild.lua", desc = "class: C_CreatureInfo is not vetted (probe P09)", old = [==[  local creatureInfo = vetted(C_CreatureInfo, "table")]==], new = [==[  local creatureInfo = C_CreatureInfo]==] },
  { id = "GU52", file = "PlayerCodex/Integrations/Lists/Guild.lua", desc = "class: GetClassInfo's result is not vetted (a secret one is indexed) (probe P12)", old = [==[  local info = vetted(creatureInfo.GetClassInfo(classID), "table")]==], new = [==[  local info = creatureInfo.GetClassInfo(classID)]==] },
  { id = "GU53", file = "PlayerCodex/Integrations/Lists/Guild.lua", desc = "class: the classID is read-vetted only, not type-vetted (GetClassInfo raises for a non-number) (test-quality-reviewer-iter1-1)", old = [==[  local classID = vetted(memberInfo.classID, "number")]==], new = [==[  local classID = Guard.CanRead(memberInfo.classID) and memberInfo.classID or nil]==] },
  { id = "GU54", file = "PlayerCodex/Integrations/Lists/Guild.lua", desc = "room: the narrow icon is 13 too (a member on the mobile app gets none: 13 + 2 + 2 > 16) (owner decision 2026-12-04)", old = [==[local NARROW = SIZE - 1]==], new = [==[local NARROW = SIZE]==] },
  { id = "GU55", file = "PlayerCodex/Integrations/Lists/Guild.lua", desc = "room: the narrow icon is 11, not 12", old = [==[local NARROW = SIZE - 1]==], new = [==[local NARROW = SIZE - 2]==] },
  { id = "GU56", file = "PlayerCodex/Integrations/Lists/Guild.lua", desc = "room: every row gets the narrow icon", old = [==[  return space, space < SIZE and NARROW or nil]==], new = [==[  return space, NARROW]==] },
  { id = "GU57", file = "PlayerCodex/Integrations/Lists/Guild.lua", desc = "room: the narrow icon already at a 13-unit room (the boundary: 17 gets 13)", old = [==[  return space, space < SIZE and NARROW or nil]==], new = [==[  return space, space <= SIZE and NARROW or nil]==] },
  { id = "GU58", file = "PlayerCodex/Integrations/Lists/Guild.lua", desc = "room: the row's icon size is not handed to the core (a mobile member gets none)", old = [==[  return space, space < SIZE and NARROW or nil]==], new = [==[  return space]==] },
  { id = "GU59", file = "PlayerCodex/Integrations/Lists/Guild.lua", desc = "place: the icon centred as in an 18-unit gap whatever the gap (a mobile member's is 16)", old = [==[  spots[row] = { class = class, x = gap / 2 }]==], new = [==[  spots[row] = { class = class, x = 9 }]==] },
  { id = "GU60", file = "PlayerCodex/Integrations/Lists/Guild.lua", desc = "room: the presence icon's reach is not taken off the gap (the mobile app's icon would touch ours)", old = [==[  local gap = x + shift]==], new = [==[  local gap = x]==] },
  { id = "GU61", file = "PlayerCodex/Integrations/Lists/Lists.lua", desc = "optsFor: the row's size from room is ignored (the surface's size is used)", old = [==[  size = size or opts.size]==], new = [==[  size = opts.size]==] },
  { id = "GU62", file = "PlayerCodex/Integrations/Lists/Lists.lua", desc = "optsFor: the word's budget takes the surface's size off, not the row's", old = [==[  if Marker.ShowIcon() then budget = room - size - ns.MarkerSlot.GAP end]==], new = [==[  if Marker.ShowIcon() then budget = room - opts.size - ns.MarkerSlot.GAP end]==] },
  { id = "GU63", file = "PlayerCodex/Integrations/Lists/Lists.lua", desc = "optsFor: room is compared with the surface's size, not the row's", old = [==[  if room == nil or room < size then return nil end]==], new = [==[  if room == nil or room < opts.size then return nil end]==] },
  { id = "GU64", file = "spec/helpers/creature_info.lua", desc = "fake: C_CreatureInfo takes an argument of any type (GetClassInfo, GetRaceInfo)", old = [==[  if type(v) ~= "number" then error("C_CreatureInfo: number expected, got " .. type(v), 3) end
]==], new = [==[]==] },
  -- TASK-036: Recent Allies surfaces, their fake and the ScrollBox factories (RA).
  { id = "RA01", file = "PlayerCodex/Integrations/Lists/RecentAllies.lua", desc = [==[foreverName: characterData is not vetted]==], old = [==[  if not Guard.CanRead(character) or type(character) ~= "table" then return nil end
  local fullName]==], new = [==[  if type(character) ~= "table" then return nil end
  local fullName]==] },
  { id = "RA02", file = "PlayerCodex/Integrations/Lists/RecentAllies.lua", desc = [==[foreverName: fullName is not vetted (Names re-vets: the rule only)]==], old = [==[  if not Guard.CanRead(fullName) or type(fullName) ~= "string" then return nil end]==], new = [==[  if type(fullName) ~= "string" then return nil end]==] },
  { id = "RA03", file = "PlayerCodex/Integrations/Lists/RecentAllies.lua", desc = [==[retailName: the realm is dropped (SOC-005)]==], old = [==[  return name, realm]==], new = [==[  return name]==] },
  { id = "RA04", file = "PlayerCodex/Integrations/Lists/RecentAllies.lua", desc = [==[retailName: characterData.name used before its Guard.CanRead (the AC's probe)]==], old = [==[  if not Guard.CanRead(name) or type(name) ~= "string" then return nil end]==], new = [==[  if type(name) ~= "string" or not Guard.CanRead(name) then return nil end]==] },
  { id = "RA05", file = "PlayerCodex/Integrations/Lists/RecentAllies.lua", desc = [==[retailName: elementData is not vetted]==], old = [==[local function retailName(_, elementData)
  if not Guard.CanRead(elementData) or type(elementData) ~= "table" then return nil end]==], new = [==[local function retailName(_, elementData)
  if type(elementData) ~= "table" then return nil end]==] },
  { id = "RA06", file = "PlayerCodex/Integrations/Lists/RecentAllies.lua", desc = [==[retailName: realmName is not vetted]==], old = [==[  if not Guard.CanRead(realm) or type(realm) ~= "string" then return nil end]==], new = [==[  if type(realm) ~= "string" then return nil end]==] },
  { id = "RA07", file = "PlayerCodex/Integrations/Lists/RecentAllies.lua", desc = [==[retailName: characterData is not vetted]==], old = [==[  if not Guard.CanRead(character) or type(character) ~= "table" then return nil end
  local name]==], new = [==[  if type(character) ~= "table" then return nil end
  local name]==] },
  { id = "RA08", file = "PlayerCodex/Integrations/Lists/RecentAllies.lua", desc = [==[cardName: the row is not vetted]==], old = [==[local function cardName(row)
  if not Guard.CanRead(row) or type(row) ~= "table" then return nil end]==], new = [==[local function cardName(row)
  if type(row) ~= "table" then return nil end]==] },
  { id = "RA09", file = "PlayerCodex/Integrations/Lists/RecentAllies.lua", desc = [==[cardName: row.elementData is not vetted]==], old = [==[  if not Guard.CanRead(data) or type(data) ~= "table" then return nil end
  return retailName(row, data)]==], new = [==[  if type(data) ~= "table" then return nil end
  return retailName(row, data)]==] },
  { id = "RA10", file = "PlayerCodex/Integrations/Lists/RecentAllies.lua", desc = [==[listRoom: no 40% bound]==], old = [==[  return math.min(Lists.BUDGET * maxWidth, right - left - text + r.shift - GAP)]==], new = [==[  return right - left - text + r.shift - GAP]==] },
  { id = "RA11", file = "PlayerCodex/Integrations/Lists/RecentAllies.lua", desc = [==[listRoom: the row's free room is ignored (the class is cut)]==], old = [==[  return math.min(Lists.BUDGET * maxWidth, right - left - text + r.shift - GAP)]==], new = [==[  return Lists.BUDGET * maxWidth]==] },
  { id = "RA12", file = "PlayerCodex/Integrations/Lists/RecentAllies.lua", desc = [==[listRoom: the shift already applied is not added back]==], old = [==[  return math.min(Lists.BUDGET * maxWidth, right - left - text + r.shift - GAP)]==], new = [==[  return math.min(Lists.BUDGET * maxWidth, right - left - text - GAP)]==] },
  { id = "RA13", file = "PlayerCodex/Integrations/Lists/RecentAllies.lua", desc = [==[listRoom: the gap the chain moves by is not counted (the class is cut by 4)]==], old = [==[  return math.min(Lists.BUDGET * maxWidth, right - left - text + r.shift - GAP)]==], new = [==[  return math.min(Lists.BUDGET * maxWidth, right - left - text + r.shift)]==] },
  { id = "RA14", file = "PlayerCodex/Integrations/Lists/RecentAllies.lua", desc = [==[cardRoom: the shift already applied is not added back]==], old = [==[  return math.min(Lists.BUDGET * CARD_NAME_SHARE * (right - left), right - last + r.shift - GAP)]==], new = [==[  return math.min(Lists.BUDGET * CARD_NAME_SHARE * (right - left), right - last - GAP)]==] },
  { id = "RA15", file = "PlayerCodex/Integrations/Lists/RecentAllies.lua", desc = [==[cardRoom: the state icons are ignored]==], old = [==[    last = math.max(last, stateRight)
]==], new = [==[]==] },
  { id = "RA16", file = "PlayerCodex/Integrations/Lists/RecentAllies.lua", desc = [==[cardRoom: no 40% bound]==], old = [==[  return math.min(Lists.BUDGET * CARD_NAME_SHARE * (right - left), right - last + r.shift - GAP)]==], new = [==[  return right - last + r.shift - GAP]==] },
  { id = "RA17", file = "PlayerCodex/Integrations/Lists/RecentAllies.lua", desc = [==[card: the whole text line counts as the name's room]==], old = [==[local CARD_NAME_SHARE = 0.5]==], new = [==[local CARD_NAME_SHARE = 1]==] },
  { id = "RA18", file = "PlayerCodex/Integrations/Lists/RecentAllies.lua", desc = [==[cardRoom: the gap the chain moves by is not counted]==], old = [==[  return math.min(Lists.BUDGET * CARD_NAME_SHARE * (right - left), right - last + r.shift - GAP)]==], new = [==[  return math.min(Lists.BUDGET * CARD_NAME_SHARE * (right - left), right - last + r.shift)]==] },
  { id = "RA19", file = "PlayerCodex/Integrations/Lists/RecentAllies.lua", desc = [==[place: the name moves without the gap]==], old = [==[    local shift = width + GAP]==], new = [==[    local shift = width]==] },
  { id = "RA20", file = "PlayerCodex/Integrations/Lists/RecentAllies.lua", desc = [==[place: the slot starts at the moved name, not where it started]==], old = [==[    slot.tex:SetPoint("LEFT", r.name, "LEFT", -shift, 0)]==], new = [==[    slot.tex:SetPoint("LEFT", r.name, "LEFT", 0, 0)]==] },
  { id = "RA21", file = "PlayerCodex/Integrations/Lists/RecentAllies.lua", desc = [==[place: no counter-anchor (the interaction line moves)]==], old = [==[    r.line:SetPoint("TOPLEFT", r.lineRel, "BOTTOMLEFT", r.ix - shift, r.iy)
]==], new = [==[]==] },
  { id = "RA22", file = "PlayerCodex/Integrations/Lists/RecentAllies.lua", desc = [==[place: the counter-anchor is not put back (the AC's probe)]==], old = [==[    if locked or lineIntact(r) then r.line:SetPoint("TOPLEFT", r.lineRel, "BOTTOMLEFT", r.ix, r.iy) end
]==], new = [==[]==] },
  { id = "RA23", file = "PlayerCodex/Integrations/Lists/RecentAllies.lua", desc = [==[place: the name's anchor is not put back]==], old = [==[    if locked or intact(r) then r.name:SetPoint("TOPLEFT", r.rel, r.relPoint, r.x, r.y) end
]==], new = [==[]==] },
  { id = "RA24", file = "PlayerCodex/Integrations/Lists/RecentAllies.lua", desc = [==[place: the line is put back over another addon's anchor]==], old = [==[    if locked or lineIntact(r) then r.line]==], new = [==[    if true then r.line]==] },
  { id = "RA25", file = "PlayerCodex/Integrations/Lists/RecentAllies.lua", desc = [==[place: the name is put back over another addon's move]==], old = [==[    if locked or intact(r) then r.name]==], new = [==[    if true then r.name]==] },
  { id = "RA26", file = "PlayerCodex/Integrations/Lists/RecentAllies.lua", desc = [==[place(false): reads Name under the lock (SAFE-009)]==], old = [==[    if locked or intact(r) then r.name]==], new = [==[    if intact(r) then r.name]==] },
  { id = "RA27", file = "PlayerCodex/Integrations/Lists/RecentAllies.lua", desc = [==[place(false): reads the line under the lock (SAFE-009)]==], old = [==[    if locked or lineIntact(r) then r.line]==], new = [==[    if lineIntact(r) then r.line]==] },
  { id = "RA28", file = "PlayerCodex/Integrations/Lists/RecentAllies.lua", desc = [==[nameAnchor: a name with two points is moved anyway]==], old = [==[  if vetted(name:GetNumPoints(), "number") ~= 1 then return nil end
]==], new = [==[]==] },
  { id = "RA29", file = "PlayerCodex/Integrations/Lists/RecentAllies.lua", desc = [==[listRoom: a line hung elsewhere is moved anyway]==], old = [==[  if not (r and r.hung and maxWidth) then return nil end]==], new = [==[  if not (r and maxWidth) then return nil end]==] },
  { id = "RA30", file = "PlayerCodex/Integrations/Lists/RecentAllies.lua", desc = [==[cardRoom: a card whose line hangs from nothing that moves with Name is drawn anyway]==], old = [==[  if not (r and r.hung) then return nil end]==], new = [==[  if not r then return nil end]==] },
  { id = "RA31", file = "PlayerCodex/Integrations/Lists/RecentAllies.lua", desc = [==[notice: our own counter-anchor is taken for Blizzard's (shifts twice)]==], old = [==[  if r.lineMoved and lineIntact(r) then
    r.hung = follows(r, r.lineRel)
    return
  end
]==], new = [==[]==] },
  { id = "RA32", file = "PlayerCodex/Integrations/Lists/RecentAllies.lua", desc = [==[no tolerance for what the client keeps of our numbers]==], old = [==[local TOLERANCE = 0.01]==], new = [==[local TOLERANCE = 0]==] },
  { id = "RA33", file = "PlayerCodex/Integrations/Lists/RecentAllies.lua", desc = [==[intact: our own shift reads as another addon's move]==], old = [==[near(x, r.x + r.shift)]==], new = [==[near(x, r.x)]==] },
  { id = "RA34", file = "PlayerCodex/Integrations/Lists/RecentAllies.lua", desc = [==[recordOf: a Name another addon moved is not taken as the new baseline]==], old = [==[  elseif not intact(r) and not rebase(r) then]==], new = [==[  elseif not intact(r) then]==] },
  { id = "RA35", file = "PlayerCodex/Integrations/Lists/RecentAllies.lua", desc = [==[recordOf: the interaction line is not read]==], old = [==[  notice(r)
  return r
end]==], new = [==[  return r
end]==] },
  { id = "RA36", file = "PlayerCodex/Integrations/Lists/RecentAllies.lua", desc = [==[rebase: the shift is kept over a new baseline]==], old = [==[  r.rel, r.relPoint, r.x, r.y, r.shift = rel, relPoint, x, y, 0]==], new = [==[  r.rel, r.relPoint, r.x, r.y = rel, relPoint, x, y]==] },
  { id = "RA37", file = "PlayerCodex/Integrations/Lists/RecentAllies.lua", desc = [==[notice: a line hung from anything counts as hung from the name]==], old = [==[  r.hung = rel ~= nil and relPoint == "BOTTOMLEFT" and follows(r, rel)]==], new = [==[  r.hung = rel ~= nil]==] },
  { id = "RA38", file = "PlayerCodex/Integrations/Lists/RecentAllies.lua", desc = [==[the card view is watched on Forever too (D9)]==], old = [==[  if Client.IS_RETAIL then ns.Compat.Watch(]==], new = [==[  if true then ns.Compat.Watch(]==] },
  { id = "RA39", file = "PlayerCodex/Integrations/Lists/RecentAllies.lua", desc = [==[the list waits for the wrong addon]==], old = [==["Blizzard_FriendsFrame", activateList)]==], new = [==["Blizzard_RecentAllies", activateList)]==] },
  { id = "RA40", file = "PlayerCodex/Integrations/Lists/RecentAllies.lua", desc = [==[the card view waits for the wrong addon]==], old = [==["Blizzard_SocialUI", activateCard)]==], new = [==["Blizzard_FriendsFrame", activateCard)]==] },
  { id = "RA41", file = "PlayerCodex/Integrations/Lists/RecentAllies.lua", desc = [==[a missing card view leaves no debug note (OQ-019)]==], old = [==[  return false, "SocialUIFrame.RecentAlliesList.ScrollBox"]==], new = [==[  return false]==] },
  { id = "RA42", file = "PlayerCodex/Integrations/Lists/RecentAllies.lua", desc = [==[a missing list leaves no debug note]==], old = [==[  return false, "RecentAlliesFrame.List.ScrollBox"]==], new = [==[  return false]==] },
  { id = "RA43", file = "PlayerCodex/Integrations/Lists/RecentAllies.lua", desc = [==[the clients' name reads swapped]==], old = [==[Client.IS_FOREVER and FOREVER or RETAIL]==], new = [==[Client.IS_FOREVER and RETAIL or FOREVER]==] },
  { id = "RA44", file = "PlayerCodex/Integrations/Lists/RecentAllies.lua", desc = [==[the icon at 13, not 16]==], old = [==[local OPTS = { size = Icons.SIZES.row }]==], new = [==[local OPTS = { size = Icons.SIZES.tooltip }]==] },
  { id = "RA45", file = "PlayerCodex/Integrations/Lists/RecentAllies.lua", desc = [==[our own tooltip at the wrong anchor]==], old = [==[local ANCHOR = "ANCHOR_RIGHT"]==], new = [==[local ANCHOR = "ANCHOR_LEFT"]==] },
  { id = "RA46", file = "PlayerCodex/PlayerCodex_Mainline.toc", desc = [==[RecentAllies.lua is not in the TOC]==], old = [==[Integrations\Lists\RecentAllies.lua
]==], new = [==[]==] },
  { id = "RA47", file = "PlayerCodex/Integrations/Lists/RecentAllies.lua", desc = [==[anchor: an unreadable or mistyped part is taken]==], old = [==[      if not (vetted(rel, "table") and vetted(relPoint, "string") and vetted(x, "number") and vetted(y, "number")) then
        return nil
      end
]==], new = [==[]==] },
  { id = "RA48", file = "spec/helpers/recent_allies.lua", desc = [==[fake: the list's line hangs from CharacterData, not Name]==], old = [==[  line:SetPoint("TOPLEFT", name, "BOTTOMLEFT", 0, -1)]==], new = [==[  line:SetPoint("TOPLEFT", data, "TOPLEFT", 0, -15)]==] },
  { id = "RA49", file = "spec/helpers/recent_allies.lua", desc = [==[fake: Name's width is not capped at maxWidth]==], old = [==[    d.Name:SetWidth(math.min(d.Name:GetUnboundedStringWidth(), d.Name.maxWidth))]==], new = [==[    d.Name:SetWidth(d.Name:GetUnboundedStringWidth())]==] },
  { id = "RA50", file = "spec/helpers/recent_allies.lua", desc = [==[fake: the card's line is not cleared on initialize]==], old = [==[    card.MostRecentInteraction:ClearAllPoints()
]==], new = [==[]==] },
  { id = "RA51", file = "spec/helpers/recent_allies.lua", desc = [==[fake: the expanded card hangs the line from Name]==], old = [==[      follow = card.Level]==], new = [==[      follow = card.Name]==] },
  { id = "RA52", file = "spec/helpers/recent_allies.lua", desc = [==[fake: the card's 50% name rule is dropped]==], old = [==[      local maxName = math.max(math.min(total * 0.5, byRemaining), remaining - classNeeded)]==], new = [==[      local maxName = math.max(byRemaining, remaining - classNeeded)]==] },
  { id = "RA53", file = "spec/helpers/scrollbox.lua", desc = [==[fake: a row without an initializer fires no OnInitializedFrame]==], old = [==[  box:TriggerEvent("OnInitializedFrame", frame, frame:GetElementData())
end]==], new = [==[  if init then box:TriggerEvent("OnInitializedFrame", frame, frame:GetElementData()) end
end]==] },
  { id = "RA54", file = "spec/helpers/scrollbox.lua", desc = [==[fake: an initializer that raises still lets its event fire]==], old = [==[  if init then init(frame, frame:GetElementData()) end]==], new = [==[  if init then pcall(init, frame, frame:GetElementData()) end]==] },
  { id = "RA55", file = "spec/helpers/scrollbox.lua", desc = [==[fake: one pool for every template]==], old = [==[  local pool = view.pools[template] or {} -- one pool per template (the view's frame factory, :21)
  view.pools[template] = pool]==], new = [==[  local pool = view.pools.all or {}
  view.pools.all = pool]==] },
  { id = "RA56", file = "spec/helpers/scrollbox.lua", desc = [==[fake: the right padding is ignored]==], old = [==[    frame:SetPoint("TOPRIGHT", box.ScrollTarget, "TOPRIGHT", -view.right, -y)]==], new = [==[    frame:SetPoint("TOPRIGHT", box.ScrollTarget, "TOPRIGHT", 0, -y)]==] },
  { id = "RA57", file = "spec/helpers/scrollbox.lua", desc = [==[fake: the extent calculator is ignored]==], old = [==[    view.extent = most
]==], new = [==[]==] },
  { id = "RA58", file = "spec/helpers/scrollbox.lua", desc = [==[fake: a view with a factory but no initializer is refused]==], old = [==[if view.initializer == nil and view.factory == nil then]==], new = [==[if view.initializer == nil then]==] },
  { id = "RA59", file = "PlayerCodex/Integrations/Lists/RecentAllies.lua", desc = [==[listRoom: Name's maxWidth not vetted (probe P01)]==], old = [==[  local maxWidth = vetted(name.maxWidth, "number")]==], new = [==[  local maxWidth = name.maxWidth]==] },
  { id = "RA60", file = "PlayerCodex/Integrations/Lists/RecentAllies.lua", desc = [==[retailName: an empty realm handed on as the second part (our tooltip names 'Thrallica-'; probe P02)]==], old = [==[  if realm == "" then return name end
]==], new = [==[]==] },
  { id = "RA61", file = "PlayerCodex/Integrations/Lists/RecentAllies.lua", desc = [==[lineIntact: the line's relPoint is not compared (probe P04)]==], old = [==[  return rel ~= nil and rawequal(rel, r.lineRel) and relPoint == "BOTTOMLEFT" and near(x, r.ix - r.lineShift)]==], new = [==[  return rel ~= nil and rawequal(rel, r.lineRel) and near(x, r.ix - r.lineShift)]==] },
  { id = "RA62", file = "PlayerCodex/Integrations/Lists/RecentAllies.lua", desc = [==[intact: the frame Name hangs from is not compared (probe P05)]==], old = [==[  return rel ~= nil and rawequal(rel, r.rel) and relPoint == r.relPoint]==], new = [==[  return rel ~= nil and relPoint == r.relPoint]==] },
  { id = "RA63", file = "PlayerCodex/Integrations/Lists/RecentAllies.lua", desc = [==[intact: Name's y offset is not compared (probe P06)]==], old = [==[near(x, r.x + r.shift) and near(y, r.y)]==], new = [==[near(x, r.x + r.shift)]==] },
  { id = "RA64", file = "PlayerCodex/Integrations/Lists/RecentAllies.lua", desc = [==[cardRoom: an unreadable shown flag of the state icons counts (probe P07)]==], old = [==[  if not (left and right and last) or shown == nil then return nil end]==], new = [==[  if not (left and right and last) then return nil end]==] },
  { id = "RA65", file = "PlayerCodex/Integrations/Lists/RecentAllies.lua", desc = [==[anchor: the first point is taken whatever its name (probe P12)]==], old = [==[    if Guard.CanRead(point) and point == want then]==], new = [==[    if Guard.CanRead(point) then]==] },
  { id = "RA66", file = "PlayerCodex/Integrations/Lists/RecentAllies.lua", desc = [==[listRoom: an unreadable class text width is taken as 0 (probe P13)]==], old = [==[  if not (left and right and text) then return nil end]==], new = [==[  text = text or 0
  if not (left and right) then return nil end]==] },
  { id = "RA67", file = "PlayerCodex/Integrations/Lists/RecentAllies.lua", desc = [==[place: the line's shift is not recorded (probe P03)]==], old = [==[    r.lineShift, r.lineMoved = shift, true]==], new = [==[    r.lineShift, r.lineMoved = 0, true]==] },
  { id = "RA68", file = "PlayerCodex/Integrations/Lists/RecentAllies.lua", desc = [==[place: unmarked, lineMoved stays set (probe P10)]==], old = [==[    r.lineMoved = false
  end
end]==], new = [==[  end
end]==] },
  { id = "RA69", file = "PlayerCodex/Integrations/Lists/RecentAllies.lua", desc = [==[notice: the y offset of Blizzard's line is not recorded (probe P11)]==], old = [==[  if r.hung then r.lineRel, r.ix, r.iy = rel, x, y end]==], new = [==[  if r.hung then r.lineRel, r.ix = rel, x end]==] },
  -- TASK-036 change request (owner, 2026-12-04): the expanded card's marker, the class for our own tooltip.
  { id = "RA70", file = "PlayerCodex/Integrations/Lists/RecentAllies.lua", desc = [==[expanded card: no 40% bound]==], old = [==[  return math.min(Lists.BUDGET * nameRoom, right - first + r.shift - GAP, classRight - classLeft - text + r.shift - GAP)]==], new = [==[  return math.min(right - first + r.shift - GAP, classRight - classLeft - text + r.shift - GAP)]==] },
  { id = "RA71", file = "PlayerCodex/Integrations/Lists/RecentAllies.lua", desc = [==[expanded card: the name's row (Name and the state icons) is ignored]==], old = [==[  return math.min(Lists.BUDGET * nameRoom, right - first + r.shift - GAP, classRight - classLeft - text + r.shift - GAP)]==], new = [==[  return math.min(Lists.BUDGET * nameRoom, classRight - classLeft - text + r.shift - GAP)]==] },
  { id = "RA72", file = "PlayerCodex/Integrations/Lists/RecentAllies.lua", desc = [==[expanded card: the Level and Class row is ignored (the class is cut)]==], old = [==[  return math.min(Lists.BUDGET * nameRoom, right - first + r.shift - GAP, classRight - classLeft - text + r.shift - GAP)]==], new = [==[  return math.min(Lists.BUDGET * nameRoom, right - first + r.shift - GAP)]==] },
  { id = "RA73", file = "PlayerCodex/Integrations/Lists/RecentAllies.lua", desc = [==[expanded card: row 2's shift already applied is not added back]==], old = [==[  return math.min(Lists.BUDGET * nameRoom, right - first + r.shift - GAP, classRight - classLeft - text + r.shift - GAP)]==], new = [==[  return math.min(Lists.BUDGET * nameRoom, right - first + r.shift - GAP, classRight - classLeft - text - GAP)]==] },
  { id = "RA74", file = "PlayerCodex/Integrations/Lists/RecentAllies.lua", desc = [==[expanded card: row 1's shift already applied is not added back]==], old = [==[  return math.min(Lists.BUDGET * nameRoom, right - first + r.shift - GAP, classRight - classLeft - text + r.shift - GAP)]==], new = [==[  return math.min(Lists.BUDGET * nameRoom, right - first - GAP, classRight - classLeft - text + r.shift - GAP)]==] },
  { id = "RA75", file = "PlayerCodex/Integrations/Lists/RecentAllies.lua", desc = [==[expanded card: row 2's gap is not counted]==], old = [==[  return math.min(Lists.BUDGET * nameRoom, right - first + r.shift - GAP, classRight - classLeft - text + r.shift - GAP)]==], new = [==[  return math.min(Lists.BUDGET * nameRoom, right - first + r.shift - GAP, classRight - classLeft - text + r.shift)]==] },
  { id = "RA76", file = "PlayerCodex/Integrations/Lists/RecentAllies.lua", desc = [==[expanded card: the state icons after the name are ignored]==], old = [==[    first = math.max(first, stateRight)
    nameRoom]==], new = [==[    nameRoom]==] },
  { id = "RA77", file = "PlayerCodex/Integrations/Lists/RecentAllies.lua", desc = [==[expanded card: the name's room keeps the state icons' share]==], old = [==[    nameRoom = nameRoom - (stateRight - nameRight)
]==], new = [==[]==] },
  { id = "RA78", file = "PlayerCodex/Integrations/Lists/RecentAllies.lua", desc = [==[expanded card: the compact formula is used (Class ends at TextHolder: no room)]==], old = [==[  if not rawequal(r.lineRel, name) then return expandedRoom(r, left, right, class, state, shown), expandedSize(name) end
]==], new = [==[]==] },
  { id = "RA79", file = "PlayerCodex/Integrations/Lists/RecentAllies.lua", desc = [==[follows: a Level hung anywhere counts as moving with Name]==], old = [==[  return levelRel ~= nil and rawequal(levelRel, r.name) and levelPoint == "BOTTOMLEFT"]==], new = [==[  return true]==] },
  { id = "RA80", file = "PlayerCodex/Integrations/Lists/RecentAllies.lua", desc = [==[follows: a Level hung from any point of Name counts]==], old = [==[  return levelRel ~= nil and rawequal(levelRel, r.name) and levelPoint == "BOTTOMLEFT"]==], new = [==[  return levelRel ~= nil and rawequal(levelRel, r.name)]==] },
  { id = "RA81", file = "PlayerCodex/Integrations/Lists/RecentAllies.lua", desc = [==[notice: a line still ours is kept though its Level left Name]==], old = [==[    r.hung = follows(r, r.lineRel)
]==], new = [==[]==] },
  { id = "RA82", file = "PlayerCodex/Integrations/Lists/RecentAllies.lua", desc = [==[follows: a line hung from any region counts once Level follows Name]==], old = [==[  if r.level == nil or not rawequal(rel, r.level) then return false end]==], new = [==[  if r.level == nil then return false end]==] },
  { id = "RA83", file = "PlayerCodex/Integrations/Lists/RecentAllies.lua", desc = [==[cardRoom: the card's Level is not recorded (the expanded card is never drawn)]==], old = [==[  local r = recordOf(row, name, line, level)]==], new = [==[  local r = recordOf(row, name, line)]==] },
  { id = "RA84", file = "PlayerCodex/Integrations/Lists/RecentAllies.lua", desc = [==[cardRoom: the card's Level is not vetted]==], old = [==[vetted(row.Level, "table")]==], new = [==[row.Level]==] },
  { id = "RA85", file = "PlayerCodex/Integrations/Lists/RecentAllies.lua", desc = [==[expandedRoom: an unreadable rect or text width is used]==], old = [==[  if not (nameRight and classLeft and classRight and text) then return nil end
]==], new = [==[]==] },
  { id = "RA86", file = "PlayerCodex/Integrations/Lists/RecentAllies.lua", desc = [==[listClass: classID not vetted (the client raises on a non-number)]==], old = [==[vetted(character.classID, "number")]==], new = [==[character.classID]==] },
  { id = "RA87", file = "PlayerCodex/Integrations/Lists/RecentAllies.lua", desc = [==[listClass: C_CreatureInfo not vetted]==], old = [==[vetted(C_CreatureInfo, "table")]==], new = [==[C_CreatureInfo]==] },
  { id = "RA88", file = "PlayerCodex/Integrations/Lists/RecentAllies.lua", desc = [==[listClass: GetClassInfo not vetted]==], old = [==[vetted(creatureInfo.GetClassInfo, "function")]==], new = [==[creatureInfo.GetClassInfo]==] },
  { id = "RA89", file = "PlayerCodex/Integrations/Lists/RecentAllies.lua", desc = [==[listClass: the ClassInfo not vetted]==], old = [==[vetted(getClassInfo(classID), "table")]==], new = [==[getClassInfo(classID)]==] },
  { id = "RA91", file = "PlayerCodex/Integrations/Lists/RecentAllies.lua", desc = [==[cardClass: the row is not vetted]==], old = [==[local function cardClass(row)
  if not Guard.CanRead(row) or type(row) ~= "table" then return nil end]==], new = [==[local function cardClass(row)
  if type(row) ~= "table" then return nil end]==] },
  { id = "RA92", file = "PlayerCodex/Integrations/Lists/RecentAllies.lua", desc = [==[cardClass: row.elementData is not vetted]==], old = [==[  if not Guard.CanRead(data) or type(data) ~= "table" then return nil end
  return listClass(row, data)]==], new = [==[  if type(data) ~= "table" then return nil end
  return listClass(row, data)]==] },
  { id = "RA93", file = "PlayerCodex/Integrations/Lists/RecentAllies.lua", desc = [==[the card reads its class from the node (the list's function)]==], old = [==[class = cardClass,]==], new = [==[class = listClass,]==] },
  { id = "RA94", file = "PlayerCodex/Integrations/Lists/RecentAllies.lua", desc = [==[Forever's list has no class]==], old = [==[local FOREVER = { name = foreverName, class = listClass,]==], new = [==[local FOREVER = { name = foreverName,]==] },
  { id = "RA95", file = "PlayerCodex/Integrations/Lists/RecentAllies.lua", desc = [==[Retail's list has no class]==], old = [==[local RETAIL = { name = retailName, class = listClass,]==], new = [==[local RETAIL = { name = retailName,]==] },
  { id = "RA98", file = "spec/helpers/recent_allies.lua", desc = [==[fake: the card's Name has no rect reads]==], old = [==[  drawn(name, fake)
]==], new = [==[]==] },







  -- TASK-044 (WN): News, newsSeen, the What's new card, the auto-show's choice, the news command, LC.NAMES
  { id = "WN01", file = "PlayerCodex/Core/News.lua", desc = [==[News: a version that is no string is parsed (raises on true, 3, a table)]==], old = [==[  if type(v) ~= "string" then return nil end
]==], new = [==[]==] },
  { id = "WN02", file = "PlayerCodex/Core/News.lua", desc = [==[News: the version pattern unanchored (four parts, spaces accepted)]==], old = [==[v:match("^(%d+)%.(%d+)%.(%d+)$")]==], new = [==[v:match("(%d+)%.(%d+)%.(%d+)")]==] },
  { id = "WN03", file = "PlayerCodex/Core/News.lua", desc = [==[News: versions compared as strings (0.10.0 before 0.9.0)]==], old = [==[  return { tonumber(major), tonumber(minor), tonumber(patch) }]==], new = [==[  return { major, minor, patch }]==] },
  { id = "WN04", file = "PlayerCodex/Core/News.lua", desc = [==[News: Compare's sign flipped]==], old = [==[return x[i] < y[i] and -1 or 1]==], new = [==[return x[i] < y[i] and 1 or -1]==] },
  { id = "WN05", file = "PlayerCodex/Core/News.lua", desc = [==[News: Compare of a malformed side gives 0]==], old = [==[  if not (x and y) then return nil end]==], new = [==[  if not (x and y) then return 0 end]==] },
  { id = "WN06", file = "PlayerCodex/Core/News.lua", desc = [==[News: Compare reads the major number only]==], old = [==[  for i = 1, 3 do]==], new = [==[  for i = 1, 1 do]==] },
  { id = "WN07", file = "PlayerCodex/Core/News.lua", desc = [==[News: Current is the first entry's version]==], old = [==[  return News.RELEASES[#News.RELEASES].version]==], new = [==[  return News.RELEASES[1].version]==] },
  { id = "WN08", file = "PlayerCodex/Core/News.lua", desc = [==[News: Latest is the first entry's news]==], old = [==[  return News.RELEASES[#News.RELEASES].items()]==], new = [==[  return News.RELEASES[1].items()]==] },
  { id = "WN09", file = "PlayerCodex/Core/News.lua", desc = [==[News: a malformed seen is not read as never seen (nothing shows)]==], old = [==[  if parse(seen) == nil then seen = nil end
]==], new = [==[]==] },
  { id = "WN10", file = "PlayerCodex/Core/News.lua", desc = [==[News: Since lists the oldest release first]==], old = [==[  for i = #News.RELEASES, 1, -1 do]==], new = [==[  for i = 1, #News.RELEASES do]==] },
  { id = "WN11", file = "PlayerCodex/Core/News.lua", desc = [==[News: Since includes the seen version itself]==], old = [==[News.Compare(release.version, seen) == 1]==], new = [==[News.Compare(release.version, seen) ~= -1]==] },
  { id = "WN12", file = "PlayerCodex/Core/News.lua", desc = [==[News: Since ignores seen]==], old = [==[    if seen == nil or News.Compare(release.version, seen) == 1 then]==], new = [==[    if true then]==] },
  { id = "WN13", file = "PlayerCodex/Core/News.lua", desc = [==[News: 0.3.0 without the tour item]==], old = [==[      { title = L["A short tour"],
        text = L["New to Player Codex, or want a refresher? /charactercodex tour, or Show the tour in Options."] },
]==], new = [==[]==] },
  { id = "WN14", file = "PlayerCodex/Core/Store.lua", desc = [==[Store: Migrate keeps a newsSeen that is no string]==], old = [==[    if type(settings[name]) ~= kind then settings[name] = nil end
]==], new = [==[]==] },
  { id = "WN15", file = "PlayerCodex/Core/Store.lua", desc = [==[Store: SetSetting stores an unreadable newsSeen]==], old = [==[  if OPTIONAL[name] then return canRead(v) and type(v) == OPTIONAL[name] end]==], new = [==[  if OPTIONAL[name] then return type(v) == OPTIONAL[name] end]==] },
  { id = "WN16", file = "PlayerCodex/Core/Store.lua", desc = [==[Store: SetSetting stores a newsSeen of any type]==], old = [==[  if OPTIONAL[name] then return canRead(v) and type(v) == OPTIONAL[name] end]==], new = [==[  if OPTIONAL[name] then return canRead(v) end]==] },
  { id = "WN17", file = "PlayerCodex/Core/Store.lua", desc = [==[Store: Setting does not read newsSeen]==], old = [==[  if not db or (DEFAULTS[name] == nil and OPTIONAL[name] == nil) then return nil end]==], new = [==[  if not db or DEFAULTS[name] == nil then return nil end]==] },
  { id = "WN22", file = "PlayerCodex/UI/Tour.lua", desc = [==[auto-show: an empty card when there is no news]==], old = [==[  if #news > 0 then WhatsNew.Show(news) end]==], new = [==[  WhatsNew.Show(news)]==] },
  { id = "WN23", file = "PlayerCodex/UI/Tour.lua", desc = [==[auto-show: newsSeen not read (every news every login)]==], old = [==[  local news = News.Since(Store.Setting("newsSeen"))]==], new = [==[  local news = News.Since(nil)]==] },
  { id = "WN25", file = "PlayerCodex/UI/Tour.lua", desc = [==[resume: the What's new card a restriction hid in combat never returns]==], old = [==[  WhatsNew.Restore()
]==], new = [==[]==] },
  { id = "WN26", file = "PlayerCodex/UI/Tour.lua", desc = [==[combat: the What's new card keeps the mouse]==], old = [==[    WhatsNew.SetMouse(false)
]==], new = [==[
]==] },
  { id = "WN27", file = "PlayerCodex/UI/Tour.lua", desc = [==[Tour.Start leaves the What's new card up]==], old = [==[  WhatsNew.Hide()
]==], new = [==[]==] },
  { id = "WN29", file = "PlayerCodex/UI/Tour.lua", desc = [==[auto-show: welcome for a seen tour with no notes (introSeen not asked)]==], old = [==[  if Store.Setting("introSeen") == false then
]==], new = [==[  if true then
]==] },
  { id = "WN30", file = "PlayerCodex/UI/WhatsNew.lua", desc = [==[WhatsNew onHide: the lock check below the first read]==], old = [==[  if Guard.IsChatLocked() then return end
  if quiet or frame:IsShown() then return end
  wanted = false
  record()
]==], new = [==[  if quiet or frame:IsShown() then return end
  wanted = false
  record()
  if Guard.IsChatLocked() then return end
]==] },
  { id = "WN31", file = "PlayerCodex/UI/WhatsNew.lua", desc = [==[WhatsNew.Show: the lock check below the first read (CanShowCard)]==], old = [==[  if Guard.IsChatLocked() then return end
  if not ns.Tour.CanShowCard() then return end -- never in combat, a battleground or an arena
]==], new = [==[  if not ns.Tour.CanShowCard() then return end -- never in combat, a battleground or an arena
  if Guard.IsChatLocked() then return end
]==] },
  { id = "WN32", file = "PlayerCodex/UI/WhatsNew.lua", desc = [==[WhatsNew.Restore: the lock check below the combat read]==], old = [==[  if Guard.IsChatLocked() then return end
  if wanted and not frame:IsShown() and ns.Tour.CanShowCard() then show() end
]==], new = [==[  if wanted and not frame:IsShown() and ns.Tour.CanShowCard() then show() end
  if Guard.IsChatLocked() then return end
]==] },
  { id = "WN33", file = "PlayerCodex/UI/WhatsNew.lua", desc = [==[WhatsNew onOkay: the lock check below the hide]==], old = [==[local function onOkay()
  if Guard.IsChatLocked() then return end
  frame:Hide()
]==], new = [==[local function onOkay()
  frame:Hide()
  if Guard.IsChatLocked() then return end
]==] },
  { id = "WN34", file = "PlayerCodex/UI/WhatsNew.lua", desc = [==[WhatsNew onTour: the lock check below the store write]==], old = [==[  if Guard.IsChatLocked() then return end
  Store.SetSetting("newsSeen", News.Current())
  ns.Tour.Start()
]==], new = [==[  Store.SetSetting("newsSeen", News.Current())
  if Guard.IsChatLocked() then return end
  ns.Tour.Start()
]==] },
  { id = "WN35", file = "PlayerCodex/UI/WhatsNew.lua", desc = [==[WhatsNew onGuardChange: the restore read before the lock check]==], old = [==[  if Guard.IsChatLocked() then
    hideQuietly()
    return
  end
  if wanted and ns.Tour.CanShowCard() then show() end
]==], new = [==[  if wanted and ns.Tour.CanShowCard() then show() end
  if Guard.IsChatLocked() then
    hideQuietly()
    return
  end
]==] },
  { id = "WN36", file = "PlayerCodex/Integrations/Slash.lua", desc = [==[Slash showNews: the lock check below the combat read]==], old = [==[local function showNews()
  if Guard.IsChatLocked() then return say(L["Paused while Blizzard restricts addons. Back when it ends."]) end
  if inCombat() then return say(L["Paused during combat. Back when it ends."]) end
]==], new = [==[local function showNews()
  if inCombat() then return say(L["Paused during combat. Back when it ends."]) end
  if Guard.IsChatLocked() then return say(L["Paused while Blizzard restricts addons. Back when it ends."]) end
]==] },
  { id = "WN37", file = "PlayerCodex/Integrations/Slash.lua", desc = [==[Slash showNews: no lock check (shows while restricted)]==], old = [==[local function showNews()
  if Guard.IsChatLocked() then return say(L["Paused while Blizzard restricts addons. Back when it ends."]) end
]==], new = [==[local function showNews()
]==] },
  { id = "WN38", file = "PlayerCodex/Integrations/Slash.lua", desc = [==[Slash showNews: no combat check of its own (the battleground reason in combat)]==], old = [==[  if inCombat() then return say(L["Paused during combat. Back when it ends."]) end
  if not ns.Tour.CanShowCard() then return say(L["Paused in battlegrounds and arenas. Back when you leave."]) end
]==], new = [==[  if not ns.Tour.CanShowCard() then return say(L["Paused in battlegrounds and arenas. Back when you leave."]) end
]==] },
  { id = "WN39", file = "PlayerCodex/UI/WhatsNew.lua", desc = [==[WhatsNew: Okay/close/Escape record nothing]==], old = [==[  wanted = false
  record()
]==], new = [==[  wanted = false
]==] },
  { id = "WN42", file = "PlayerCodex/UI/WhatsNew.lua", desc = [==[WhatsNew: a restriction's hide records the news as seen]==], old = [==[  if quiet or frame:IsShown() then return end]==], new = [==[  if frame:IsShown() then return end]==] },
  { id = "WN43", file = "PlayerCodex/UI/WhatsNew.lua", desc = [==[WhatsNew: the UI hidden around it (Alt+Z) records the news as seen]==], old = [==[  if quiet or frame:IsShown() then return end]==], new = [==[  if quiet then return end]==] },
  { id = "WN44", file = "PlayerCodex/UI/WhatsNew.lua", desc = [==[WhatsNew.Show leaves the welcome card up]==], old = [==[  Welcome.Hide()
  show()]==], new = [==[  show()]==] },
  { id = "WN45", file = "PlayerCodex/UI/WhatsNew.lua", desc = [==[WhatsNew.Hide keeps the card wanted (a restriction cycle brings it back)]==], old = [==[function WhatsNew.Hide()
  wanted = false
]==], new = [==[function WhatsNew.Hide()
]==] },
  { id = "WN46", file = "PlayerCodex/UI/WhatsNew.lua", desc = [==[WhatsNew Show the tour records nothing]==], old = [==[  Store.SetSetting("newsSeen", News.Current())
  ns.Tour.Start()]==], new = [==[  ns.Tour.Start()]==] },
  { id = "WN47", file = "PlayerCodex/UI/WhatsNew.lua", desc = [==[WhatsNew Show the tour starts no tour]==], old = [==[  Store.SetSetting("newsSeen", News.Current())
  ns.Tour.Start()]==], new = [==[  Store.SetSetting("newsSeen", News.Current())
  frame:Hide()]==] },
  { id = "WN48", file = "PlayerCodex/UI/WhatsNew.lua", desc = [==[WhatsNew.Restore ignores combat and battlegrounds]==], old = [==[  if wanted and not frame:IsShown() and ns.Tour.CanShowCard() then show() end]==], new = [==[  if wanted and not frame:IsShown() then show() end]==] },
  { id = "WN49", file = "PlayerCodex/UI/WhatsNew.lua", desc = [==[WhatsNew: the unlock restores it in combat]==], old = [==[  if wanted and ns.Tour.CanShowCard() then show() end]==], new = [==[  if wanted then show() end]==] },
  { id = "WN50", file = "PlayerCodex/UI/WhatsNew.lua", desc = [==[WhatsNew: not restored when the restriction ends]==], old = [==[  if wanted and ns.Tour.CanShowCard() then show() end]==], new = [==[]==] },
  { id = "WN52", file = "PlayerCodex/UI/WhatsNew.lua", desc = [==[WhatsNew: the spare items of a longer list stay shown]==], old = [==[    items[i].Title:Hide()
    items[i].Text:Hide()
]==], new = [==[]==] },
  { id = "WN53", file = "PlayerCodex/UI/WhatsNew.lua", desc = [==[WhatsNew: the version line is not the current version]==], old = [==[Locale.format("Version %s", News.Current())]==], new = [==[Locale.format("Version %s", "0.2.1")]==] },
  { id = "WN54", file = "PlayerCodex/UI/WhatsNew.lua", desc = [==[WhatsNew: a guide line over its title]==], old = [==[    y = y - fs.Title:GetStringHeight() - TITLE_GAP]==], new = [==[    y = y - TITLE_GAP]==] },
  { id = "WN55", file = "PlayerCodex/UI/WhatsNew.lua", desc = [==[WhatsNew: no room for the buttons]==], old = [==[  frame:SetHeight(-y + LAYOUT.BUTTON_H + LAYOUT.BUTTON_EDGE)]==], new = [==[  frame:SetHeight(-y)]==] },
  { id = "WN56", file = "PlayerCodex/UI/WhatsNew.lua", desc = [==[WhatsNew: the items start beside the portrait ring]==], old = [==[  local y = math.min(LAYOUT.TOP,]==], new = [==[  local y = math.max(LAYOUT.TOP,]==] },
  { id = "WN57", file = "PlayerCodex/UI/WhatsNew.lua", desc = [==[WhatsNew: a long heading's wrap is not counted (items over the version)]==], old = [==[    LAYOUT.HEADING_Y - heading:GetStringHeight() - VERSION_GAP - version:GetStringHeight() - LAYOUT.BLOCK_GAP)]==], new = [==[    LAYOUT.HEADING_Y - LAYOUT.BLOCK_GAP)]==] },
  { id = "WN58", file = "PlayerCodex/UI/WhatsNew.lua", desc = [==[WhatsNew: the heading in GameFontNormal]==], old = [==[  heading = Welcome.Text(frame, "GameFontNormalLarge",]==], new = [==[  heading = Welcome.Text(frame, "GameFontNormal",]==] },
  { id = "WN59", file = "PlayerCodex/UI/WhatsNew.lua", desc = [==[WhatsNew: the item titles in white]==], old = [==[    items[i] = { Title = Welcome.Text(frame, "GameFontNormal", LAYOUT.COLUMN),]==], new = [==[    items[i] = { Title = Welcome.Text(frame, "GameFontHighlight", LAYOUT.COLUMN),]==] },
  { id = "WN60", file = "PlayerCodex/UI/WhatsNew.lua", desc = [==[WhatsNew: Show the tour left of Okay]==], old = [==[  tour:SetPoint("BOTTOMRIGHT", -LAYOUT.BUTTON_EDGE, LAYOUT.BUTTON_EDGE)
  local okay = Welcome.Button(frame, L["Okay"], onOkay)
  okay:SetPoint("BOTTOMRIGHT", tour, "BOTTOMLEFT", -LAYOUT.BUTTON_GAP, 0)]==], new = [==[  local okay = Welcome.Button(frame, L["Okay"], onOkay)
  okay:SetPoint("BOTTOMRIGHT", -LAYOUT.BUTTON_EDGE, LAYOUT.BUTTON_EDGE)
  tour:SetPoint("BOTTOMRIGHT", okay, "BOTTOMLEFT", -LAYOUT.BUTTON_GAP, 0)]==] },
  { id = "WN61", file = "PlayerCodex/UI/WhatsNew.lua", desc = [==[WhatsNew: the close button does nothing]==], old = [==[  frame = Welcome.Card(NAME, onHide, onOkay)]==], new = [==[  frame = Welcome.Card(NAME, onHide, nil)]==] },
  { id = "WN62", file = "PlayerCodex/UI/WhatsNew.lua", desc = [==[WhatsNew: no Guard.OnChange subscriber]==], old = [==[  Guard.OnChange(onGuardChange)
]==], new = [==[]==] },
  { id = "WN64", file = "PlayerCodex/UI/WhatsNew.lua", desc = [==[WhatsNew: the version line in Highlight]==], old = [==[  version = Welcome.Text(frame, "GameFontDisableSmall",]==], new = [==[  version = Welcome.Text(frame, "GameFontHighlight",]==] },
  { id = "WN65", file = "PlayerCodex/Integrations/Slash.lua", desc = [==[Slash: news is not a word]==], old = [==[  if Util.fold(text) == NEWS then return showNews() end
]==], new = [==[]==] },
  { id = "WN66", file = "PlayerCodex/Integrations/Slash.lua", desc = [==[Slash: news only in lower case]==], old = [==[  if Util.fold(text) == NEWS then return showNews() end]==], new = [==[  if text == NEWS then return showNews() end]==] },
  { id = "WN67", file = "PlayerCodex/Integrations/Slash.lua", desc = [==[Slash: the help leaves out news]==], old = [==[  print("  " .. Locale.format("%s %s: show what's new", Slash.COMMAND, NEWS))
]==], new = [==[]==] },
  { id = "WN68", file = "PlayerCodex/Integrations/Slash.lua", desc = [==[Slash: news shows every version's news]==], old = [==[  ns.WhatsNew.Show(ns.News.Latest())]==], new = [==[  ns.WhatsNew.Show(ns.News.Since(nil))]==] },
  { id = "WN69", file = "PlayerCodex/Integrations/Slash.lua", desc = [==[Slash: news records introSeen too]==], old = [==[  ns.WhatsNew.Show(ns.News.Latest())]==], new = [==[  ns.WhatsNew.Show(ns.News.Latest(), true)]==] },
  { id = "WN70", file = "spec/helpers/locale_check.lua", desc = [==[LC.NAMES: /who is not a name (Latin letters in ru, ko, zh)]==], old = [==["/reload", "/who" }]==], new = [==["/reload" }]==] },
  { id = "WN71", file = "spec/helpers/locale_check.lua", desc = [==[LC.NAMES: /charactercodex tour is not a name]==], old = [==[LC.NAMES = { "Personal Player Notes", "/charactercodex tour", "Global Ignore List",]==], new = [==[LC.NAMES = { "Personal Player Notes", "Global Ignore List",]==] },
  { id = "WN72", file = "PlayerCodex/UI/Welcome.lua", desc = [==[Welcome.Card: the card's width not 360]==], old = [==[  card:SetWidth(WIDTH)]==], new = [==[  card:SetWidth(WIDTH + 40)]==] },
  { id = "WN73", file = "PlayerCodex/UI/Tour.lua", desc = [==[one note still counts as a new player (probe Q01)]==], old = [==[Store.Count() == 0]==], new = [==[Store.Count() <= 1]==] },
  { id = "WN74", file = "PlayerCodex/Core/Store.lua", desc = [==[Migrate drops a valid newsSeen (probe Q03)]==], old = [==[    if type(settings[name]) ~= kind then settings[name] = nil end]==], new = [==[    if type(settings[name]) == kind then settings[name] = nil end]==] },
  { id = "WN75", file = "PlayerCodex/UI/WhatsNew.lua", desc = [==[the guide line shows the title (probe Q04)]==], old = [==[    fs.Text:SetText(entry.text)]==], new = [==[    fs.Text:SetText(entry.title)]==] },
  { id = "WN76", file = "PlayerCodex/Integrations/Slash.lua", desc = [==[the word is new (probe Q05)]==], old = [==[local NEWS = "news"]==], new = [==[local NEWS = "new"]==] },
  { id = "WN80", file = "PlayerCodex/UI/WhatsNew.lua", desc = [==[Show the tour records a fixed version (probe Q10)]==], old = [==[  Store.SetSetting("newsSeen", News.Current())
  ns.Tour.Start()]==], new = [==[  Store.SetSetting("newsSeen", "0.3.0")
  ns.Tour.Start()]==] },
  { id = "WN81", file = "PlayerCodex/UI/WhatsNew.lua", desc = [==[the item gap dropped (items touch) (probe Q11)]==], old = [==[    y = y - fs.Text:GetStringHeight() - ITEM_GAP]==], new = [==[    y = y - fs.Text:GetStringHeight()]==] },
  { id = "WN82", file = "PlayerCodex/UI/WhatsNew.lua", desc = [==[the welcome card hidden, but the What's new card not drawn afresh on a second Show (probe Q12)]==], old = [==[  Welcome.Hide()
  show()]==], new = [==[  Welcome.Hide()
  if not frame:IsShown() then show() end]==] },
  { id = "WN83", file = "PlayerCodex/Core/Store.lua", desc = [==[SetSetting refuses an empty newsSeen (probe Q13)]==], old = [==[  if OPTIONAL[name] then return canRead(v) and type(v) == OPTIONAL[name] end]==], new = [==[  if OPTIONAL[name] then return canRead(v) and type(v) == OPTIONAL[name] and v ~= "" end]==] },
  { id = "WN84", file = "PlayerCodex/Core/News.lua", desc = [==[News: empty version numbers parsed ('0..0' raises in Compare) (review probe R1)]==], old = [==[v:match("^(%d+)%.(%d+)%.(%d+)$")]==], new = [==[v:match("^(%d*)%.(%d*)%.(%d*)$")]==] },
  { id = "WN85", file = "PlayerCodex/UI/Tour.lua", desc = [==[auto-show: a new player whose newsSeen is set loses the welcome card (review probe R2)]==], old = [==[  if Store.Setting("introSeen") == false then
]==], new = [==[  if Store.Setting("introSeen") == false and Store.Setting("newsSeen") == nil then
]==] },
  { id = "WN86", file = "PlayerCodex/UI/Tour.lua", desc = [==[auto-show: an upgrader who saw some news never sees newer news (review probe R4)]==], old = [==[  if #news > 0 then WhatsNew.Show(news) end]==], new = [==[  if #news > 0 and Store.Setting("newsSeen") == nil then WhatsNew.Show(news) end]==] },
  { id = "WN87", file = "PlayerCodex/UI/WhatsNew.lua", desc = [==[WhatsNew: the item gap counted into the bottom padding (review probe R3)]==], old = [==[  y = y + ITEM_GAP - LAYOUT.BLOCK_GAP]==], new = [==[  y = y - LAYOUT.BLOCK_GAP]==] },
  { id = "WN88", file = "PlayerCodex/UI/WhatsNew.lua", desc = [==[WhatsNew.Show draws in combat, a battleground or an arena]==], old = [==[  if not ns.Tour.CanShowCard() then return end -- never in combat, a battleground or an arena
]==], new = [==[]==] },
  { id = "WN89", file = "PlayerCodex/Integrations/Slash.lua", desc = [==[Slash news: no battleground reason (shows nothing, says nothing)]==], old = [==[  if not ns.Tour.CanShowCard() then return say(L["Paused in battlegrounds and arenas. Back when you leave."]) end
]==], new = [==[]==] },
  { id = "WN90", file = "PlayerCodex/Core/News.lua", desc = [==[News: 0.3.0 without the PvP item]==], old = [==[      { title = L["Ratings during PvP"],
        text = L["In PvP matches and while Blizzard restricts addons, ratings in chat and in the lists pause and come back when it ends. Your notes stay, and Codex Note still works."] },
]==], new = [==[]==] },
  { id = "WN91", file = "PlayerCodex/UI/WhatsNew.lua", desc = [==[WhatsNew: the heading wraps wider than the column (only a long translation shows it)]==], old = [==[  heading = Welcome.Text(frame, "GameFontNormalLarge", LAYOUT.WIDTH - LAYOUT.HEADING_X - LAYOUT.EDGE)]==], new = [==[  heading = Welcome.Text(frame, "GameFontNormalLarge", LAYOUT.WIDTH - LAYOUT.HEADING_X - LAYOUT.EDGE + 60)]==] },
  { id = "WN92", file = "PlayerCodex/UI/WhatsNew.lua", desc = [==[WhatsNew: the item titles wrap wider than the column (only a long translation shows it)]==], old = [==[    items[i] = { Title = Welcome.Text(frame, "GameFontNormal", LAYOUT.COLUMN),]==], new = [==[    items[i] = { Title = Welcome.Text(frame, "GameFontNormal", LAYOUT.COLUMN + 60),]==] },
  { id = "RA99", file = "PlayerCodex/Integrations/Lists/RecentAllies.lua", desc = [==[lineIntact: the line's x offset is not compared (an addon moved it sideways alone; fresh probe P5)]==], old = [==[relPoint == "BOTTOMLEFT" and near(x, r.ix - r.lineShift)
    and near(y, r.iy)]==], new = [==[relPoint == "BOTTOMLEFT"
    and near(y, r.iy)]==] },
  { id = "RA100", file = "PlayerCodex/Integrations/Lists/RecentAllies.lua", desc = [==[the float tolerance grows to a whole unit and swallows another addon's small move (fresh probe P4)]==], old = [==[local TOLERANCE = 0.01]==], new = [==[local TOLERANCE = 1]==] },
  { id = "RA101", file = "PlayerCodex/Integrations/Lists/RecentAllies.lua", desc = [==[place: an unmark with only the setting off writes Name back without checking it (DR-016)]==], old = [==[if locked or intact(r) then]==], new = [==[if true then]==] },
  { id = "RA102", file = "PlayerCodex/Integrations/Lists/RecentAllies.lua", desc = [==[place: an unmark with only the setting off writes the line back without checking it (DR-016)]==], old = [==[if locked or lineIntact(r) then]==], new = [==[if true then]==] },
  { id = "LC89", file = "PlayerCodex/UI/MarkerSlot.lua", desc = [==[fit: a word wider than the budget is cut beside the icon even with wholeWord (owner, 2026-12-05)]==], old = [==[  if whole then return false end
]==], new = [==[]==] },
  { id = "LC90", file = "PlayerCodex/UI/MarkerSlot.lua", desc = [==[Set: wholeWord applies with the icon off too (the cut-word rule is gone there)]==], old = [==[fit(text, word, opts.budget, opts.wholeWord and Marker.ShowIcon())]==], new = [==[fit(text, word, opts.budget, opts.wholeWord)]==] },
  { id = "LC91", file = "PlayerCodex/Integrations/Lists/Lists.lua", desc = [==[optsFor: the lists do not ask for wholeWord (a cut word beside the icon, a cut name)]==], old = [==[iconOnly = opts.iconOnly, wholeWord = true }]==], new = [==[iconOnly = opts.iconOnly }]==] },
  { id = "RA103", file = "PlayerCodex/Integrations/Lists/RecentAllies.lua", desc = [==[expandedSize: a height not above the default is taken as it is]==], old = [==[if height == nil or not (height > Icons.SIZES.row) then return Icons.SIZES.row end]==], new = [==[if height == nil then return Icons.SIZES.row end]==] },
  { id = "RA104", file = "PlayerCodex/Integrations/Lists/RecentAllies.lua", desc = [==[expandedSize: no cap at twice the default]==], old = [==[return math.min(height, 2 * Icons.SIZES.row)]==], new = [==[return height]==] },
  { id = "RA105", file = "PlayerCodex/Integrations/Lists/RecentAllies.lua", desc = [==[cardRoom: the expanded card gives no icon size (16 whatever its text)]==], old = [==[return expandedRoom(r, left, right, class, state, shown), expandedSize(name) end]==], new = [==[return expandedRoom(r, left, right, class, state, shown) end]==] },
  { id = "RA106", file = "PlayerCodex/Integrations/Lists/RecentAllies.lua", desc = [==[cardRoom: the compact card's icon grows with its text too]==], old = [==[return math.min(Lists.BUDGET * CARD_NAME_SHARE * (right - left), right - last + r.shift - GAP)
end]==], new = [==[return math.min(Lists.BUDGET * CARD_NAME_SHARE * (right - left), right - last + r.shift - GAP), expandedSize(name)
end]==] },
  { id = "RA107", file = "PlayerCodex/Integrations/Lists/RecentAllies.lua", desc = [==[expandedSize: the font height is not vetted (a secret one is compared)]==], old = [==[height = vetted(height, "number")]==], new = [==[height = height]==] },
  { id = "RA108", file = "spec/helpers/ui.lua", desc = [==[fake: the user text scale does not scale the user-scaled fonts]==], old = [==[size = size * (self._client.userFontScale or 1) end]==], new = [==[end]==] },
  { id = "RA109", file = "spec/helpers/recent_allies.lua", desc = [==[fake: the card's secondary line spacing is not scaled with the text]==], old = [==[local spacing = 4 * R.scale]==], new = [==[local spacing = 4]==] },
  { id = "RA110", file = "spec/helpers/recent_allies.lua", desc = [==[fake: the card's initialize does not apply the text scale]==], old = [==[    fake.userFontScale = R.scale
]==], new = [==[]==] },
  -- TASK-039: the 0.3.0 docs (DN): DO1, DO15, DO24 and DO26-DO30 against the docs, the PRD, the TOC and News.
  { id = "DN01", file = "README.md", desc = [==[README: Recent Allies is not named among the player lists]==], old = [==[A noted player's marker shows in Recent Allies (on Retail also in its card view), in the /who list]==], new = [==[A noted player's marker shows in the friends list, in the /who list]==] },
  { id = "DN02", file = "docs/curseforge.md", desc = [==[curseforge.md: the guild's member list is not named among the player lists]==], old = [==[  - **Your guild's member list:** the status icon alone as the marker, between the class icon and the name.
]==], new = [==[]==] },
  { id = "DN03", file = "CHANGELOG.md", desc = [==[CHANGELOG: the player lists' pause is not said]==], old = [==[The player lists pause with the rest of Player Codex]==], new = [==[The player lists stop with the rest of Player Codex]==] },
  { id = "DN04", file = "README.md", desc = [==[README: the Retail applicant's right-click entry is not named]==], old = [==[on Retail, right-click a Premade Groups search result or an applicant to your own listing.]==], new = [==[on Retail, right-click a Premade Groups search result.]==] },
  { id = "DN05", file = "docs/curseforge.md", desc = [==[curseforge.md: the Forever browse list's right-click entry is not named]==], old = [==[  - **WoW Forever:** right-click a listing in the LFG browse list.]==], new = [==[  - **WoW Forever:** right-click a listing.]==] },
  { id = "DN06", file = "README.md", desc = [==[README: the tour's restart names the button but not the command]==], old = [==[start it again with "Show the tour" in the settings or `/charactercodex tour`.]==], new = [==[start it again with "Show the tour" in the settings.]==] },
  { id = "DN07", file = "docs/curseforge.md", desc = [==[curseforge.md: the What's new card without its command]==], old = [==[after the tour when the tour shows too; `/charactercodex news` shows it again.]==], new = [==[after the tour when the tour shows too.]==] },
  { id = "DN08", file = "README.md", desc = [==[README: the old claim that /who results show ratings in chat]==], old = [==[channels and online notices, and on Retail in a short /who answer the game prints in chat.]==], new = [==[channels, /who results and online notices.]==] },
  { id = "DN09", file = "docs/curseforge.md", desc = [==[curseforge.md: /who in chat claimed for both clients]==], old = [==[and on Retail in a short /who answer the game prints in chat]==], new = [==[and in a short /who answer the game prints in chat]==] },
  { id = "DN12", file = "docs/testing/in-game-checklist.md", desc = [==[checklist: the list taint item PL-08 is gone]==], old = [==[**PL-08**]==], new = [==[**PL-98**]==] },
  { id = "DN13", file = "PlayerCodex/Core/News.lua", desc = [==[News: an entry for a version ahead of the TOC]==], old = [==[{ version = "1.0.0", items = function()]==], new = [==[{ version = "1.1.0", items = function()]==] },
  { id = "DN14", file = "README.md", desc = [==[README: the release steps do not name the News entry]==], old = [==[add its News entry to `PlayerCodex/Core/News.lua` (the version]==], new = [==[add its News entry (the version]==] },
  { id = "DN15", file = "docs/testing/in-game-checklist.md", desc = [==[checklist: the release step does not name the News file]==], old = [==[one entry at the end of `News.RELEASES` in `PlayerCodex/Core/News.lua`,]==], new = [==[one entry at the end of `News.RELEASES`,]==] },
  { id = "DN16", file = "PlayerCodex/PlayerCodex_Mainline.toc", desc = [==[TOC: the previous version]==], old = [==[## Version: 1.1.0]==], new = [==[## Version: 1.0.1]==] },
  { id = "DN17", file = "CHANGELOG.md", desc = [==[CHANGELOG: the Retail applicant's right-click entry is not named]==], old = [==[  - Retail: right-click a Premade Groups search result, or an applicant to your own listing.]==], new = [==[  - Retail: right-click a Premade Groups search result.]==] },
  { id = "DN18", file = "docs/curseforge.md", desc = [==[curseforge.md: Recent Allies without a marker]==], old = [==[  - **Recent Allies** on both clients, and its card view on Retail: a marker in front of the name.]==], new = [==[  - **Recent Allies** on both clients, and its card view on Retail.]==] },
  { id = "DN19", file = "CHANGELOG.md", desc = [==[CHANGELOG: the /who list names Forever's Who window only]==], old = [==[with the marker right after the name; on Retail the Who tab, with the marker in front of the name]==], new = [==[with the marker right after the name; on Retail its list, with the marker in front of the name]==] },
  { id = "DN20", file = "docs/testing/in-game-checklist.md", desc = [==[checklist: an item points to an open question the PRD does not have]==], old = [==[(OQ-019)]==], new = [==[(OQ-091)]==] },
  { id = "DN22", file = "docs/testing/in-game-checklist.md", desc = [==[checklist: the Group Finder taint log RC-06 runs on one client]==], old = [==[- [ ] **RC-06** [Both]]==], new = [==[- [ ] **RC-06** [Forever]]==] },
  { id = "DN23", file = "docs/testing/in-game-checklist.md", desc = [==[checklist: Forever's Who window item tagged Retail]==], old = [==[- [ ] **PL-03** [Forever]]==], new = [==[- [ ] **PL-03** [Retail]]==] },
  -- TASK-045 (small fixes before 1.0.0): PF01-PF33
  { id = "PF01", file = "PlayerCodex/Integrations/Lists/RecentAllies.lua", desc = [==[place: the records taken after all three writes (a refused counter-anchor leaves Name shifted for good)]==], old = [==[    r.shift = shift
    r.name:SetPoint("TOPLEFT", r.rel, r.relPoint, r.x + shift, r.y)
    r.lineShift, r.lineMoved = shift, true
    r.line:SetPoint("TOPLEFT", r.lineRel, "BOTTOMLEFT", r.ix - shift, r.iy)
]==], new = [==[    r.name:SetPoint("TOPLEFT", r.rel, r.relPoint, r.x + shift, r.y)
    r.line:SetPoint("TOPLEFT", r.lineRel, "BOTTOMLEFT", r.ix - shift, r.iy)
    r.shift, r.lineShift, r.lineMoved = shift, shift, true
]==] },
  { id = "PF02", file = "PlayerCodex/Integrations/Lists/RecentAllies.lua", desc = [==[place: Name's shift recorded after the line's write]==], old = [==[    r.shift = shift
    r.name:SetPoint("TOPLEFT", r.rel, r.relPoint, r.x + shift, r.y)
    r.lineShift, r.lineMoved = shift, true
    r.line:SetPoint("TOPLEFT", r.lineRel, "BOTTOMLEFT", r.ix - shift, r.iy)
]==], new = [==[    r.name:SetPoint("TOPLEFT", r.rel, r.relPoint, r.x + shift, r.y)
    r.lineShift, r.lineMoved = shift, true
    r.line:SetPoint("TOPLEFT", r.lineRel, "BOTTOMLEFT", r.ix - shift, r.iy)
    r.shift = shift
]==] },
  { id = "PF03", file = "PlayerCodex/Core/Importers/CharacterNotes.lua", desc = [==[read: CharacterNotesDB read plainly (an __index on _G runs)]==], old = [==[rawget(_G, "CharacterNotesDB")]==], new = [==[CharacterNotesDB]==] },
  { id = "PF04", file = "PlayerCodex/Core/Importers/iWillRemember.lua", desc = [==[storesOf: iWRDatabase read plainly]==], old = [==[rawget(_G, "iWRDatabase")]==], new = [==[iWRDatabase]==] },
  { id = "PF05", file = "PlayerCodex/Core/Importers/iWillRemember.lua", desc = [==[storesOf: iWRSettings read plainly]==], old = [==[rawget(_G, "iWRSettings")]==], new = [==[iWRSettings]==] },
  { id = "PF06", file = "PlayerCodex/Core/Importers/iWillRemember.lua", desc = [==[storesOf: iWRRulesetStores read plainly]==], old = [==[rawget(_G, "iWRRulesetStores")]==], new = [==[iWRRulesetStores]==] },
  { id = "PF07", file = "PlayerCodex/Core/Importers/GlobalIgnoreList.lua", desc = [==[read: GlobalIgnoreDB read plainly]==], old = [==[rawget(_G, "GlobalIgnoreDB")]==], new = [==[GlobalIgnoreDB]==] },
  { id = "PF08", file = "PlayerCodex/Core/Importers/BlacklistWarden.lua", desc = [==[read: BlacklistWardenDB read plainly]==], old = [==[rawget(_G, "BlacklistWardenDB")]==], new = [==[BlacklistWardenDB]==] },
  { id = "PF09", file = "PlayerCodex/Core/Importers/PersonalPlayerNotes.lua", desc = [==[read: PersonalPlayerNotesDB read plainly]==], old = [==[rawget(_G, "PersonalPlayerNotesDB")]==], new = [==[PersonalPlayerNotesDB]==] },
  { id = "PF10", file = "spec/helpers/addon.lua", desc = [==[fake env: rawget(_G, name) reads the empty proxy, not the globals]==], old = [==[    if t == env then t = store end
]==], new = [==[]==] },
  { id = "PF11", file = "spec/helpers/bcglobals.lua", desc = [==[global rule: rawget(_G, "<constant>") flagged like any _G]==], old = [==[ and not (name == "_G" and rawgetConstant(fn, pc, a))]==], new = [==[]==] },
  { id = "PF13", file = "spec/helpers/bcglobals.lua", desc = [==[global rule: rawget(_G, <computed key>) passes]==], old = [==[ or opname(key) ~= "KSTR" then return nil end]==], new = [==[ then return nil end]==] },
  { id = "PF14", file = "spec/helpers/bcglobals.lua", desc = [==[global rule: any call of _G and a constant passes, not only rawget's]==], old = [==[if funck(fn, -rshift(prev, 16) - 1) ~= "rawget" or not]==], new = [==[if not]==] },
  { id = "PF15", file = "spec/helpers/bcreads.lua", desc = [==[globalReads: rawget(_G, "K") listed as _G]==], old = [==[      if raw then name = ('rawget(_G, "%s")'):format(raw) end
]==], new = [==[]==] },
  { id = "PF16", file = "PlayerCodex/Core/Importers/GlobalIgnoreList.lua", desc = [==[partsOf: Forever's "Name Second" not split (a realm after the name is lost)]==], old = [==[  if first then return first, second end
]==], new = [==[]==] },
  { id = "PF17", file = "PlayerCodex/Core/Importers/GlobalIgnoreList.lua", desc = [==[partsOf: the second part is the last word, not all after the first]==], old = [==[name:match("^%s*(%S+)%s+(%S.*)$")]==], new = [==[name:match("^%s*(.-)%s+(%S+)$")]==] },
  { id = "PF18", file = "PlayerCodex/Core/Import.lua", desc = [==[entryOf: the raw comment not cut before uncolor (a megabyte of pipe runs is worked through)]==], old = [==[uncolor(comment:sub(1, COMMENT_RAW))]==], new = [==[uncolor(comment)]==] },
  { id = "PF19", file = "PlayerCodex/Core/Import.lua", desc = [==[COMMENT_RAW only 4 bytes a character (a coloured comment loses letters)]==], old = [==[local COMMENT_RAW = 8 * 4 * Store.MAX_COMMENT]==], new = [==[local COMMENT_RAW = 4 * Store.MAX_COMMENT]==] },
  { id = "PF20", file = "PlayerCodex/Core/Importers/PersonalPlayerNotes.lua", desc = [==[rowOf: a realm of any length goes to bare() and fold()]==], old = [==[  if #realm > Import.LONGEST_RAW then return nil end -- Plan would refuse it; never bare() it
]==], new = [==[]==] },
  { id = "PF21", file = "PlayerCodex/Core/Importers/PersonalPlayerNotes.lua", desc = [==[rowOf: a realm of exactly LONGEST_RAW bytes refused]==], old = [==[  if #realm > Import.LONGEST_RAW then return nil end]==], new = [==[  if #realm >= Import.LONGEST_RAW then return nil end]==] },
  { id = "PF22", file = "PlayerCodex/Core/Importers/PersonalPlayerNotes.lua", desc = [==[rowOf: a description of any length goes to trim()]==], old = [==[  description = description:sub(1, Import.COMMENT_RAW) -- before trim(); Plan cuts the comment
]==], new = [==[]==] },
  { id = "PF23", file = "PlayerCodex/Core/Importers/PersonalPlayerNotes.lua", desc = [==[bare: hyphens kept ("Azjol-Nerub" is no own realm; probe of the final review)]==], old = [==[realm:gsub("[%s%-%.]", "")]==], new = [==[realm:gsub("[%s%.]", "")]==] },
  { id = "PF24", file = "PlayerCodex/Core/Importers/PersonalPlayerNotes.lua", desc = [==[rowOf: the example checked after surnameOf (on the example's realm it imports; probe of the final review)]==], old = [==[  if isExample(name, realm) then return false end
  if surnames then realm = surnameOf(realm) end
]==], new = [==[  if surnames then realm = surnameOf(realm) end
  if isExample(name, realm) then return false end
]==] },
  { id = "PF25", file = "PlayerCodex/Core/Importers/iWillRemember.lua", desc = [==[authorship: an author of exactly 128 bytes is no name (probe of the final review)]==], old = [==[#author > LONGEST then return nil end]==], new = [==[#author >= LONGEST then return nil end]==] },
  { id = "PF26", file = "PlayerCodex/Core/Importers/iWillRemember.lua", desc = [==[mine: a character name of exactly 128 bytes is not the player's (probe of the final review)]==], old = [==[#name <= LONGEST then]==], new = [==[#name < LONGEST then]==] },
  { id = "PF27", file = "PlayerCodex/Core/Importers/BlacklistWarden.lua", desc = [==[keysOf: numeric keys in next's order (probe of the final review)]==], old = [==[  table.sort(numbers)
]==], new = [==[]==] },
  { id = "PF28", file = "PlayerCodex/Core/Importers/GlobalIgnoreList.lua", desc = [==[read: a client that is no table is indexed (probe of the final review)]==], old = [==[local forever = type(client) == "table" and client.id == "forever"]==], new = [==[local forever = client.id == "forever"]==] },
  { id = "PF29", file = "PlayerCodex/Core/Importers/BlacklistWarden.lua", desc = [==[read: Blacklist Warden's saved table written (marked as seen)]==], old = [==[  local players = global and tableOf(rawget(global, "blacklistedPlayers"))
]==], new = [==[  local players = global and tableOf(rawget(global, "blacklistedPlayers"))
  if global then rawset(global, "seenByCodex", true) end
]==] },
  { id = "PF30", file = "PlayerCodex/Core/Importers/PersonalPlayerNotes.lua", desc = [==[read: Personal Player Notes' saved table written (marked as seen)]==], old = [==[  local profiles = db and tableOf(rawget(db, "profiles"))
]==], new = [==[  local profiles = db and tableOf(rawget(db, "profiles"))
  if db then rawset(db, "seenByCodex", true) end
]==] },
  { id = "PF32", file = "PlayerCodex/UI/MarkerSlot.lua", desc = [==[Set: word only, no letter and the ellipsis fit: the slot stays empty (no icon fallback)]==], old = [==[  local showIcon = Marker.ShowIcon() or not showWord
]==], new = [==[  local showIcon = Marker.ShowIcon()
]==] },
  { id = "PF33", file = "PlayerCodex/UI/MarkerSlot.lua", desc = [==[fit: never cut to one letter (the icon takes over one letter early)]==], old = [==[  for n = #chars - 1, 1, -1 do]==], new = [==[  for n = #chars - 1, 2, -1 do]==] },
  -- TASK-043: the 1.0.0 docs, News and release heading (DQ)
  { id = "DQ01", file = "CHANGELOG.md", desc = [==[CHANGELOG: the 1.0.0 heading is neither a release's nor a beta's]==], old = [==[## 1.0.0, 2026-12-05]==], new = [==[## 1.0.0 (release), 2026-12-05]==] },
  { id = "DQ02", file = "tools/check-release.sh", desc = [==[check-release: a release's '## <version>, <date>' heading is not found]==], old = [==[ || index($0, h ",") == 1 { on = 1 }]==], new = [==[ { on = 1 }]==] },
  { id = "DQ03", file = "README.md", desc = [==[README: the install line still asks for the Beta release type]==], old = [==[install it for WoW Forever or Retail.
]==], new = [==[install it for WoW Forever or Retail. The first releases are betas: set this addon's release type to Beta.
]==] },
  { id = "DQ04", file = "docs/testing/in-game-checklist.md", desc = [==[checklist: must-check items block the beta]==], old = [==[- **Must-check items block the release.**]==], new = [==[- **Must-check items block the beta.**]==] },
  { id = "DQ05", file = "CHANGELOG.md", desc = [==[CHANGELOG: 1.0.0's summary calls it a beta]==], old = [==[Player Codex 1.0.0, the first release:]==], new = [==[Player Codex 1.0.0, the last beta:]==] },
  { id = "DQ06", file = "README.md", desc = [==[README: the release step does not name CF_RELEASE_TYPE]==], old = [==[as the release type set in the repository variable `CF_RELEASE_TYPE` (`release` since 1.0.0; `beta` for a pre-release).]==], new = [==[as a release.]==] },
  { id = "DQ07", file = "README.md", desc = [==[README: the import line leaves out Blacklist Warden, in its list and its ratings]==], old = [==[Global Ignore List, Blacklist Warden or Personal Player Notes: choose the addon under "Import from" in the settings, then "Import", and check the preview before anything changes. The addon must be loaded (enabled in the AddOns list) during the import. How ratings map: Character Notes' −1, 0 and +1 become negative, neutral and positive, and so do iWillRemember's ratings below 0, 0 and above 0; Global Ignore List's kill-on-sight notes and ignored players with a note are negative, its other notes neutral; Blacklist Warden's players are negative;]==], new = [==[Global Ignore List or Personal Player Notes: choose the addon under "Import from" in the settings, then "Import", and check the preview before anything changes. The addon must be loaded (enabled in the AddOns list) during the import. How ratings map: Character Notes' −1, 0 and +1 become negative, neutral and positive, and so do iWillRemember's ratings below 0, 0 and above 0; Global Ignore List's kill-on-sight notes and ignored players with a note are negative, its other notes neutral;]==] },
  { id = "DQ08", file = "docs/curseforge.md", desc = [==[curseforge.md: the import line leaves out iWillRemember]==], old = [==[from Character Notes, iWillRemember (WoW Forever only), Global Ignore List, Blacklist Warden or Personal Player Notes, after a preview]==], new = [==[from Character Notes, Global Ignore List, Blacklist Warden or Personal Player Notes, after a preview]==] },
  { id = "DQ09", file = "CHANGELOG.md", desc = [==[CHANGELOG: the import item leaves out Personal Player Notes]==], old = [==[Global Ignore List, Blacklist Warden and Personal Player Notes. Choose one]==], new = [==[Global Ignore List and Blacklist Warden. Choose one]==] },
  { id = "DQ10", file = "README.md", desc = [==[README: no line says the addon must be loaded during the import]==], old = [==[The addon must be loaded (enabled in the AddOns list) during the import. How ratings map]==], new = [==[The addon must be loaded (enabled in the AddOns list). How ratings map]==] },
  { id = "DQ11", file = "docs/curseforge.md", desc = [==[curseforge.md: no line says the addon must be loaded during the import]==], old = [==[The addon must be loaded (enabled in the AddOns list) during the import.
]==], new = [==[Enable it in the AddOns list first.
]==] },
  { id = "DQ12", file = "PlayerCodex/Locales/deDE.lua", desc = [==[deDE: the news line translates Global Ignore List]==], old = [==[iWillRemember, Global Ignore List, Blacklist Warden und Personal Player Notes:]==], new = [==[iWillRemember, Globale Ignorierliste, Blacklist Warden und Personal Player Notes:]==] },
  { id = "DQ13", file = "PlayerCodex/Core/News.lua", desc = [==[News: 1.0.0 without the import item]==], old = [==[      { title = L["Import from other addons"],
        text = L["iWillRemember, Global Ignore List, Blacklist Warden and Personal Player Notes: Options > AddOns > Player Codex > Import from."] },
]==], new = [==[]==] },
  { id = "DQ14", file = "PlayerCodex/Core/News.lua", desc = [==[News: the import item titled with the dropdown's label]==], old = [==[{ title = L["Import from other addons"],]==], new = [==[{ title = L["Import from"],]==] },
  { id = "DQ15", file = "docs/testing/in-game-checklist.md", desc = [==[checklist: the iWillRemember import IM-05 tagged Both]==], old = [==[- [ ] **IM-05** [Forever]]==], new = [==[- [ ] **IM-05** [Both]]==] },
  { id = "DQ16", file = "docs/testing/in-game-checklist.md", desc = [==[checklist: iWillRemember's disabled Retail entry IM-11 tagged Forever]==], old = [==[- [ ] **IM-11** [Retail]]==], new = [==[- [ ] **IM-11** [Forever]]==] },
  { id = "DQ17", file = "docs/testing/in-game-checklist.md", desc = [==[checklist: the restricted import IM-13 gone]==], old = [==[- [ ] **IM-13** [Both]]==], new = [==[- **IM-13** [Both]]==] },
  { id = "DQ20", file = "PlayerCodex/PlayerCodex_Mainline.toc", desc = [==[TOC: Blacklist Warden registers before Global Ignore List]==], old = [==[Core\Importers\GlobalIgnoreList.lua
Core\Importers\BlacklistWarden.lua
]==], new = [==[Core\Importers\BlacklistWarden.lua
Core\Importers\GlobalIgnoreList.lua
]==] },
  { id = "DQ21", file = "docs/curseforge.md", desc = [==[curseforge.md: the steps do not name the dropdown's label]==], old = [==[choose Character Notes under "Import from" and click]==], new = [==[choose Character Notes in the dropdown and click]==] },
  { id = "DQ22", file = "PlayerCodex/Locales/esMX.lua", desc = [==[esMX: the news line writes the shared Addons, not Accesorios]==], old = [==[Personal Player Notes: Opciones > Accesorios > Player Codex > Importar de.]==], new = [==[Personal Player Notes: Opciones > Addons > Player Codex > Importar de.]==] },
  { id = "DQ23", file = "spec/helpers/locale_check.lua", desc = [==[LC.NAMES: iWillRemember is not a name]==], old = [==["Blacklist Warden", "/charactercodex", "iWillRemember", "Player Codex",]==], new = [==["Blacklist Warden", "/charactercodex", "Player Codex",]==] },
  -- TASK-046 (1.0.1): the tour for everyone who has not taken it (TS)
  { id = "TS01", file = "PlayerCodex/Core/Store.lua", desc = [==[schema version stays 1 (step 2 never runs)]==], old = [==[Store.VERSION = 2]==], new = [==[Store.VERSION = 1]==] },
  { id = "TS02", file = "PlayerCodex/Core/Store.lua", desc = [==[step 2 keeps introSeen (1.0.0's Okay still counts as the tour)]==], old = [==[then store.settings.introSeen = false end]==], new = [==[then store.settings.introSeen = store.settings.introSeen end]==] },
  { id = "TS03", file = "PlayerCodex/Core/Store.lua", desc = [==[step 2 indexes settings that are no table]==], old = [==[  if type(store.settings) == "table" then store.settings.introSeen = false end]==], new = [==[  if true then store.settings.introSeen = false end]==] },
  { id = "TS04", file = "PlayerCodex/UI/Tour.lua", desc = [==[the welcome card again only without notes (1.0.0's choice)]==], old = [==[  if Store.Setting("introSeen") == false then
]==], new = [==[  if Store.Setting("introSeen") == false and Store.Count() == 0 then
]==] },
  { id = "TS05", file = "PlayerCodex/UI/Tour.lua", desc = [==[a new player's news not recorded when the welcome card shows]==], old = [==[    if Store.Count() == 0 then Store.SetSetting("newsSeen", News.Current()) end
]==], new = [==[]==] },
  { id = "TS06", file = "PlayerCodex/UI/Tour.lua", desc = [==[every account's news recorded when the welcome card shows (an upgrader loses it)]==], old = [==[    if Store.Count() == 0 then Store.SetSetting("newsSeen", News.Current()) end]==], new = [==[    Store.SetSetting("newsSeen", News.Current())]==] },
  { id = "TS07", file = "PlayerCodex/UI/Tour.lua", desc = [==[Tour.Stop(true) does not make the auto-show due again (no news after the tour)]==], old = [==[    cardDue = true -- the news the tour did not show, one frame later (resume: its guards)
]==], new = [==[]==] },
  { id = "TS08", file = "PlayerCodex/UI/Tour.lua", desc = [==[Tour.Stop(true) due again but not tried (the news waits for the next world entry)]==], old = [==[    C_Timer.After(0, resume)
  end]==], new = [==[  end]==] },
  { id = "TS09", file = "PlayerCodex/UI/Tour.lua", desc = [==[Tour.Stop(true) records the news as seen again (1.0.0's rule)]==], old = [==[    Store.SetSetting("introSeen", true)
    cardDue = true]==], new = [==[    Store.SetSetting("introSeen", true)
    Store.SetSetting("newsSeen", News.Current())
    cardDue = true]==] },
  { id = "TS10", file = "PlayerCodex/UI/Welcome.lua", desc = [==[the welcome card's Skip records introSeen but ends no tour (no news after it)]==], old = [==[  ns.Tour.Stop(true)]==], new = [==[  Store.SetSetting("introSeen", true)]==] },
  { id = "TS11", file = "PlayerCodex/UI/WhatsNew.lua", desc = [==[the What's new card's close records the tour as seen again]==], old = [==[local function record()
  Store.SetSetting("newsSeen", News.Current())]==], new = [==[local function record()
  Store.SetSetting("introSeen", true)
  Store.SetSetting("newsSeen", News.Current())]==] },
  { id = "TS12", file = "PlayerCodex/UI/Tour.lua", desc = [==[a new player's news recorded as a fixed version, not the newest]==], old = [==[then Store.SetSetting("newsSeen", News.Current()) end]==], new = [==[then Store.SetSetting("newsSeen", "1.0.0") end]==] },
  { id = "TS13", file = "PlayerCodex/Locales/deDE.lua", desc = [==[deDE: the import news line's path with the arrow the game's fonts lack]==], old = [==[Optionen > Addons > Player Codex > Importieren aus.]==], new = [==[Optionen → Addons → Player Codex → Importieren aus.]==] },
  { id = "TS14", file = "PlayerCodex/UI/Tour.lua", desc = [==[step 5's settings path with the arrow the game's fonts lack]==], old = [==[Find this page under Options > AddOns > Player Codex.]==], new = [==[Find this page under Options → AddOns → Player Codex.]==] },
  -- TASK-047 (1.1.0): the minimap button (MB)
  { id = "MB01", file = "PlayerCodex/UI/MinimapButton.lua", desc = [==[place: the stored angle ignored]==], old = [==[local x, y = MinimapButton.Position(Store.Setting("minimapAngle"))]==], new = [==[local x, y = MinimapButton.Position(200)]==] },
  { id = "MB02", file = "PlayerCodex/UI/MinimapButton.lua", desc = [==[Refresh: shown whatever the setting]==], old = [==[button:SetShown(Store.Setting("minimapButton") == true)]==], new = [==[button:SetShown(true)]==] },
  { id = "MB03", file = "PlayerCodex/UI/MinimapButton.lua", desc = [==[clicks: left and right swapped]==], old = [==[  if which == "RightButton" then]==], new = [==[  if which ~= "RightButton" then]==] },
  { id = "MB04", file = "PlayerCodex/UI/MinimapButton.lua", desc = [==[drag: the angle mirrored (y from the cursor down)]==], old = [==[math.atan2(cy / scale - my, cx / scale - mx)]==], new = [==[math.atan2(my - cy / scale, cx / scale - mx)]==] },
  { id = "MB05", file = "PlayerCodex/UI/MinimapButton.lua", desc = [==[Position: on the Minimap's edge, not MARGIN outside it]==], old = [==[  local r = w / 2 + MARGIN]==], new = [==[  local r = w / 2]==] },
  { id = "MB06", file = "PlayerCodex/UI/MinimapButton.lua", desc = [==[a left click opens the settings while Blizzard restricts addons]==], old = [==[  if Guard.IsChatLocked() then return end
  local id = ns.SettingsPanel.CategoryID()]==], new = [==[  local id = ns.SettingsPanel.CategoryID()]==] },
  { id = "MB07", file = "PlayerCodex/UI/MinimapButton.lua", desc = [==[drag: the button keeps following the cursor after the drag]==], old = [==[local onDragStop = Guard.Safe(function(self) self:SetScript("OnUpdate", nil) end)]==], new = [==[local onDragStop = Guard.Safe(function(self) end)]==] },
  { id = "MB08", file = "PlayerCodex/UI/MinimapButton.lua", desc = [==[drag: the cursor position used unvetted]==], old = [==[  cx, cy = number(cx), number(cy)
]==], new = [==[
]==] },
  { id = "MB09", file = "PlayerCodex/UI/SettingsPanel.lua", desc = [==[the minimap box toggles another setting]==], old = [==[local toggleMinimap = Guard.Safe(function() toggle("minimapButton", minimap) end)]==], new = [==[local toggleMinimap = Guard.Safe(function() toggle("listMarkers", minimap) end)]==] },
  { id = "MB10", file = "PlayerCodex/UI/MinimapButton.lua", desc = [==[a changed setting does not show or hide the button]==], old = [==[    if name == "minimapButton" then MinimapButton.Refresh() end
]==], new = [==[
]==] },
  { id = "MB11", file = "PlayerCodex/Core/Store.lua", desc = [==[the button off by default]==], old = [==[  minimapButton = true, minimapAngle = 200,]==], new = [==[  minimapButton = false, minimapAngle = 200,]==] },
  -- TASK-047 (1.1.0): the practice tour (TV)
  { id = "TV01", file = "PlayerCodex/UI/Tour.lua", desc = [==[step 1: the example menu never shown]==], old = [==[      ExampleMenu.Show(function() Tour.Next() end, "Mirelle") -- the welcome card's second example
]==], new = [==[]==] },
  { id = "TV02", file = "PlayerCodex/UI/Tour.lua", desc = [==[the practice window opened as a real note]==], old = [==[class = "PRIEST", practice = true })]==], new = [==[class = "PRIEST", practice = false })]==] },
  { id = "TV03", file = "PlayerCodex/UI/Tour.lua", desc = [==[the player's own note window replaced by the practice]==], old = [==[      if NoteWindow.IsShown() and not NoteWindow.IsPractice() then]==], new = [==[      if false then]==] },
  { id = "TV04", file = "PlayerCodex/UI/Tour.lua", desc = [==[the list the player had open marked as the tour's (closed on leave)]==], old = [==[    if not opened.list and not ListWindow.IsShown() then]==], new = [==[    if not opened.list then]==] },
  { id = "TV05", file = "PlayerCodex/UI/Tour.lua", desc = [==[the list the tour opened stays open after its step]==], old = [==[  elseif opened.list then
    ListWindow.Close()
]==], new = [==[  elseif opened.list then
]==] },
  { id = "TV07", file = "PlayerCodex/UI/Tour.lua", desc = [==[settings the player had open closed by the tour]==], old = [==[    if not opened.settings and not inCombat() and not settingsShown() then]==], new = [==[    if not opened.settings and not inCombat() then]==] },
  { id = "TV09", file = "PlayerCodex/UI/Tour.lua", desc = [==[Done ends the tour unrecorded]==], old = [==[  if step == COUNT then return Tour.Stop(true) end]==], new = [==[  if step == COUNT then return Tour.Stop() end]==] },
  { id = "TV10", file = "PlayerCodex/UI/Tour.lua", desc = [==[the counter counts six steps]==], old = [==[Locale.format("Step %d of %d", n, COUNT)]==], new = [==[Locale.format("Step %d of %d", n, 6)]==] },
  { id = "TV11", file = "PlayerCodex/UI/Tour.lua", desc = [==[the ring tight on its target]==], old = [==[local RING_PAD, FOLLOW = 6, 0.2]==], new = [==[local RING_PAD, FOLLOW = 0, 0.2]==] },
  { id = "TV12", file = "PlayerCodex/UI/Tour.lua", desc = [==[a rating picked on step 2 does not move on]==], old = [==[  if event == "status" and step == 2 and not blocked then return go(3) end
]==], new = [==[]==] },
  { id = "TV13", file = "PlayerCodex/UI/Tour.lua", desc = [==[Save on step 4 does not move on]==], old = [==[  if event == "save" and step == 4 then return go(5) end
]==], new = [==[]==] },
  { id = "TV14", file = "PlayerCodex/UI/Tour.lua", desc = [==[the practice window the player closed stays closed]==], old = [==[    opened.note = nil
    showStep()
  end
end
onNote]==], new = [==[    opened.note = nil
  end
end
onNote]==] },
  { id = "TV15", file = "PlayerCodex/UI/Tour.lua", desc = [==[combat leaves what the tour opened open]==], old = [==[      sync(nil) -- before the lockdown: the settings the tour opened still close
]==], new = [==[]==] },
  { id = "TV16", file = "PlayerCodex/UI/Tour.lua", desc = [==[a restriction leaves the practice window open]==], old = [==[    if opened.note then
      closingNote = true
      NoteWindow.Close()]==], new = [==[    if false then
      closingNote = true
      NoteWindow.Close()]==] },
  { id = "TV17", file = "PlayerCodex/UI/NoteWindow.lua", desc = [==[the practice Save writes the note]==], old = [==[  if state.context.practice == true then return emit("save") end -- the tour's practice: nothing kept
]==], new = [==[]==] },
  { id = "TV18", file = "PlayerCodex/UI/ExampleMenu.lua", desc = [==[the example's Codex Note click ignored]==], old = [==[  if onCodex then onCodex() end
]==], new = [==[]==] },
  { id = "TV19", file = "PlayerCodex/UI/Tour.lua", desc = [==[the ring takes the mouse]==], old = [==[  ring:EnableMouse(false)]==], new = [==[  ring:EnableMouse(true)]==] },
  { id = "TV20", file = "PlayerCodex/UI/Tour.lua", desc = [==[Escape does not end the tour (the card not in UISpecialFrames)]==], old = [==[  table.insert(UISpecialFrames, NAME)
]==], new = [==[]==] },
  { id = "TV21", file = "PlayerCodex/UI/Tour.lua", desc = [==[the tour's own quiet hides end the tour]==], old = [==[  if quiet or step == nil or waiting then return end
  Tour.Stop(true)]==], new = [==[  if step == nil or waiting then return end
  Tour.Stop(true)]==] },
  { id = "TV22", file = "PlayerCodex/UI/ExampleMenu.lua", desc = [==[the menu's rows laid out before the title has its text (they overlap it)]==], old = [==[  local y = -PAD - frame.Title:GetStringHeight() - TITLE_GAP]==], new = [==[  local y = -PAD - TITLE_GAP]==] },
  { id = "TV23", file = "PlayerCodex/UI/Welcome.lua", desc = [==[the welcome card's second button still reads Skip]==], old = [==[L["Not now"]]==], new = [==[L["Skip"]]==] },
}
