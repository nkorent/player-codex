local _, ns = ...

-- Import (DR-017; PRD IMP-001..029, LIST-011): a registry of sources, each one notes addon's
-- reader in Core/Importers/<Addon>.lua (TOC after this file), and the planner they share.
-- Previewed first, never over a note the codex has (IMP-007), saved with the source's id.
--   Import.MAX_READS  keys or rows one read looks at, at most (sources read it per call)
--   Import.LONGEST_RAW, Import.COMMENT_RAW  the bytes of a raw name part (1024) and of a raw
--       comment (32 x Store.MAX_COMMENT) Plan looks at: a source bounds a text by them before
--       any per-byte work of its own
--   Import.Register(source) -> ok  at file load. source = { id, folder, label,
--       clients = { forever = bool, retail = bool }, Read = function(client) -> rows, counts }.
--       false, nothing kept, unless id, folder and label are non-empty strings, clients is a
--       table, Read a function and id not registered yet
--   Import.SOURCES    the registered sources in registration (TOC) order: a copy of each
--       { id, folder, label, clients, Read }
--   Read(client) contract (every source): client = { id = "forever" | "retail", surnames };
--       rows = { { name =, second =, status =, comment = } }: second the surname or realm
--       (nil: the player's own on Retail), status "positive" | "neutral" | "negative",
--       comment text or nil. counts = { shared =, ignored =, invalid = }: entries the source
--       skipped itself. Read vets every key and value (Guard.CanRead, then a type check), reads
--       with rawget and next only (its addon's SavedVariables by rawget(_G, "<name>"), so no
--       __index another addon put on _G runs), stops at MAX_READS, never errors and never writes
--   Import.Plan(rows, counts, store, client) -> plan  pure: reads rows, counts and store.Get
--       only. plan = { found, toImport = { { key, name, status, comment, surnameless, and the
--       class, race, level and guild of a row's details table when readable (1.3.0: Share's) } },
--       conflicts = { { key, name, mine = { status, comment }, theirs = { status, comment } } },
--       skippedExisting, skippedDuplicates, skippedInvalid, skippedShared, skippedIgnored },
--       found their sum. rows[1], rows[2], ... to the first nil, MAX_READS at most: a row that
--       is no readable table, a name that is no readable string (colour codes out) of at most
--       128 bytes, a second that is neither nil nor such a string, an unknown status or a
--       comment that is neither nil nor a string is invalid, and so is a row Names keys
--       nothing (Names.FromParts: Retail adds the player's realm to a realm-less name);
--       then duplicate (an earlier row's key, IMP-008), then existing (store.Get): a row rating the
--       player lower than the stored note (Import.RANK) is a conflict, the player's to decide on a
--       page (1.3.0, TASK-053, the owner), any other is skipped (IMP-007).
--       A comment is cut to COMMENT_RAW bytes, loses its colour codes and is cut to
--       Store.MAX_COMMENT characters. A count
--       is a readable whole number from 0 to MAX_READS, else 0. client is the table Read got
--   Import.Apply(plan, sourceId[, mark]) -> imported | nil  Store.Save(key, { name, status, comment,
--       class, race, level, guild, source = sourceId, from = mark.from, list = mark.list }) of each
--       entry the codex still lacks (mark: a received list's, 1.3.0; the addons pass none); nil,
--       writing nothing, while restricted (IMP-003)
--   Import.Source = { List, State, Start }, Guard.Safe each, for SettingsPanel and
--       ListWindow.SetImportSource (handed over at PLAYER_LOGIN)
--     List() -> { { id, label, enabled, why } } in SOURCES order: enabled while not
--       restricted, the client is listed and C_AddOns.IsAddOnLoaded(folder) is readably true;
--       why, for a disabled entry, the first reason of: restricted (nothing else is asked),
--       client not listed, not loaded
--     State(id) -> enabled, line, tone  restricted: false; unknown id: false; disabled: false,
--       why; else the source read now: found > 0, "%d notes found in %s", "positive" when
--       found > 0
--     Start(id)  restricted, unknown or disabled: nothing. Else the source read now
--       (IMP-018) and planned: nothing found, nothing shown; nothing new, Dialogs.ImportNothing
--       (plan); else ImportPreview.Show(label, plan, onConfirm) (1.3.1: the notes listed; before, the
--       Dialogs.ConfirmImport popup), onConfirm Apply(plan, id),
--       then Dialogs.ImportDone(imported, found - imported)
local Import = {}
ns.Import = Import

local Guard, Names, Store, Client = ns.Guard, ns.Names, ns.Store, ns.Client
local L, Locale = ns.L, ns.Locale

Import.MAX_READS = 20000
Import.SOURCES = {}
local LONGEST = 128 -- bytes: longer than any name or realm the client makes
local LONGEST_RAW = 8 * LONGEST -- bytes: a longer name part is unreadable before its colour codes are looked at
-- bytes of a raw comment kept before its colour codes are looked at: 8 x the 4 bytes of each of its
-- Store.MAX_COMMENT characters, room for a colour code around every one of them
local COMMENT_RAW = 8 * 4 * Store.MAX_COMMENT
Import.LONGEST_RAW, Import.COMMENT_RAW = LONGEST_RAW, COMMENT_RAW
local STATUSES = { positive = true, neutral = true, negative = true }
-- 1.3.0 (TASK-053): a rating's rank; a row ranking lower than the stored note is a conflict.
Import.RANK = { negative = 1, neutral = 2, positive = 3 }
local COUNTS = { "invalid", "shared", "ignored" }
local byId = {}

---------------------------------------------------------------------------
-- The registry
---------------------------------------------------------------------------
local function named(v)
  return type(v) == "string" and v ~= ""
end

function Import.Register(source)
  if type(source) ~= "table" or not named(source.id) or not named(source.folder) or not named(source.label)
    or type(source.clients) ~= "table" or type(source.Read) ~= "function" or byId[source.id] ~= nil then
    return false
  end
  local s = { id = source.id, folder = source.folder, label = source.label, Read = source.Read,
    clients = { forever = source.clients.forever == true, retail = source.clients.retail == true } }
  byId[s.id] = s
  Import.SOURCES[#Import.SOURCES + 1] = s
  return true
end

---------------------------------------------------------------------------
-- The planner
---------------------------------------------------------------------------
-- Colour codes out (|cAARRGGBB and |r); an escaped pipe (||) is text and stays. One pass per
-- code, each over the maximal runs of pipes in turn: a run before a code of that kind loses
-- its first pipe and the code when its length is odd, and stays whole when it is even. Every
-- byte is looked at once, so a hostile run of pipes costs its length, not its square.
local function stripped(s, isCode)
  local out, n, from = {}, 0, 1
  while true do
    local a, b = s:find("|+", from)
    if not a then break end
    local after = isCode(s, b + 1) -- the code's length after the run, or nil
    if after then
      n = n + 1
      out[n] = s:sub(from, a - 1)
      if (b - a + 1) % 2 == 0 then -- even: the pipes are escaped text, the code stays
        n = n + 1
        out[n] = s:sub(a, b + after)
      else
        n = n + 1
        out[n] = s:sub(a + 1, b)
      end
      from = b + after + 1
    else
      n = n + 1
      out[n] = s:sub(from, b)
      from = b + 1
    end
  end
  out[n + 1] = s:sub(from)
  return table.concat(out)
end
local function colourLength(s, at) -- "cAARRGGBB" at at: 9
  if s:find("^c%x%x%x%x%x%x%x%x", at) then return 9 end
end
local function resetLength(s, at) -- "r" at at: 1
  if s:byte(at) == 114 then return 1 end
end
local function uncolor(s)
  if not s:find("|", 1, true) then return s end -- nearly every name and comment
  return stripped(stripped(s, colourLength), resetLength)
end

-- s cut to at most n UTF-8 characters, as Store cuts a comment (4n bytes first).
local function cut(s, n)
  if #s <= n then return s end -- no more characters than bytes
  if #s > 4 * n then s = s:sub(1, 4 * n) end
  local count = 0
  for i = 1, #s do
    local b = s:byte(i)
    if b < 128 or b > 191 then
      count = count + 1
      if count > n then return s:sub(1, i - 1) end
    end
  end
  return s
end

-- A name part: nil stays nil; a readable string of at most LONGEST_RAW bytes that is at most
-- LONGEST bytes with its colour codes out; anything else false.
local function part(v)
  if not Guard.CanRead(v) then return false end
  if v == nil then return nil end
  if type(v) ~= "string" or #v > LONGEST_RAW then return false end
  v = uncolor(v)
  if #v > LONGEST then return false end
  return v
end

-- A row's key, name as shown, whether it has its second part, status and comment; nil for
-- an invalid row (row is readable).
local function entryOf(row)
  if type(row) ~= "table" then return nil end
  local name, second = part(rawget(row, "name")), part(rawget(row, "second"))
  if not name or second == false then return nil end
  local status, comment = rawget(row, "status"), rawget(row, "comment")
  if not Guard.CanRead(status) or STATUSES[status] == nil or not Guard.CanRead(comment) then return nil end
  if comment == nil then
    comment = ""
  elseif type(comment) == "string" then
    comment = cut(uncolor(comment:sub(1, COMMENT_RAW)), Store.MAX_COMMENT)
  else
    return nil
  end
  local key, has = Names.FromParts(name, second)
  if key == nil then return nil end
  return key, Names.Display(name, second), has, status, comment
end

-- 1.3.0 (TASK-053): a shared note's row.details (a readable table, only Share's rows have one: one
-- rawget for the addons' rows): its class, race and guild (readable non-empty strings of at most
-- LONGEST bytes) and level (a readable whole number from 1 to 1000) onto e; anything else left out.
local DETAILS = { "class", "race", "guild" }
local function details(row, e)
  local d = rawget(row, "details")
  if d == nil or not Guard.CanRead(d) or type(d) ~= "table" then return end
  for _, field in ipairs(DETAILS) do
    local v = rawget(d, field)
    if Guard.CanRead(v) and type(v) == "string" and v ~= "" and #v <= LONGEST then e[field] = v end
  end
  local level = rawget(d, "level")
  if Guard.CanRead(level) and type(level) == "number" and level % 1 == 0 and level >= 1 and level <= 1000 then
    e.level = level
  end
end

-- A source's own count: a readable whole number from 0 to MAX_READS, else 0.
local function counted(counts, field)
  local n = Guard.CanRead(counts) and type(counts) == "table" and rawget(counts, field)
  if Guard.CanRead(n) and type(n) == "number" and n % 1 == 0 and n >= 0 and n <= Import.MAX_READS then
    return n
  end
  return 0
end

-- fn(row) for rows[1], rows[2], ... to the first nil, MAX_READS at most (rawget only: no
-- metamethod runs, and a table that holds itself ends); row may be unreadable.
local function eachRow(rows, fn)
  if not Guard.CanRead(rows) or type(rows) ~= "table" then return end
  for i = 1, Import.MAX_READS do
    local row = rawget(rows, i)
    if Guard.CanRead(row) and row == nil then return end
    fn(row)
  end
end

function Import.Plan(rows, counts, store, client)
  local plan = { found = 0, toImport = {}, conflicts = {}, skippedExisting = 0, skippedDuplicates = 0,
    skippedInvalid = counted(counts, "invalid"), skippedShared = counted(counts, "shared"),
    skippedIgnored = counted(counts, "ignored") }
  local seen = {}
  eachRow(rows, function(row)
    local key, shown, has, status, comment
    if Guard.CanRead(row) then key, shown, has, status, comment = entryOf(row) end
    if key == nil then
      plan.skippedInvalid = plan.skippedInvalid + 1
    elseif seen[key] then
      plan.skippedDuplicates = plan.skippedDuplicates + 1
    else
      seen[key] = true
      local mine = store.Get(key)
      if mine ~= nil then
        local rank = Import.RANK[mine.status]
        if rank and Import.RANK[status] < rank then
          plan.conflicts[#plan.conflicts + 1] = { key = key, name = shown,
            mine = { status = mine.status, comment = mine.comment }, theirs = { status = status, comment = comment } }
        else
          plan.skippedExisting = plan.skippedExisting + 1
        end
      else
        local e = { key = key, name = shown, status = status, comment = comment, surnameless = not has }
        details(row, e)
        plan.toImport[#plan.toImport + 1] = e
      end
    end
  end)
  plan.found = #plan.toImport + #plan.conflicts + plan.skippedExisting + plan.skippedDuplicates + plan.skippedInvalid
    + plan.skippedShared + plan.skippedIgnored
  return plan
end

function Import.Apply(plan, sourceId, mark)
  if Guard.IsChatLocked() then return nil end
  local from, list
  if type(mark) == "table" then from, list = mark.from, mark.list end
  local imported = 0
  for _, e in ipairs(plan.toImport) do
    if Store.Get(e.key) == nil
      and Store.Save(e.key, { name = e.name, status = e.status, comment = e.comment, class = e.class, race = e.race,
        level = e.level, guild = e.guild, source = sourceId, from = from, list = list }) then
      imported = imported + 1
    end
  end
  return imported
end

---------------------------------------------------------------------------
-- The hook (SettingsPanel and ListWindow.SetImportSource)
---------------------------------------------------------------------------
local function clientOf()
  return { id = Client.IS_FOREVER and "forever" or "retail", surnames = Client.UsesSurnames() }
end

-- C_AddOns.IsAddOnLoaded(folder) is readably true (pcall: a missing or failing API is false).
local function loaded(folder)
  local api = C_AddOns
  if type(api) ~= "table" or type(api.IsAddOnLoaded) ~= "function" then return false end
  local ok, on = pcall(api.IsAddOnLoaded, folder)
  return ok and Guard.CanRead(on) and on == true
end

-- Whether s can be imported now, and the one reason when not (IMP-015).
local function availability(s, locked)
  if locked then return false, L["Paused while Blizzard restricts addons. Back when it ends."] end
  if s.clients[clientOf().id] ~= true then
    return false, Locale.format("%s isn't available on this version of the game.", s.label)
  end
  if not loaded(s.folder) then
    return false, Locale.format("%s isn't loaded. Enable it in the AddOns list, type /reload, then import.", s.label)
  end
  return true
end

-- The source's rows and counts now; none when its Read raises (nothing errors, nothing imports).
local function read(s, client)
  local ok, rows, counts = pcall(s.Read, client)
  if not ok then return nil, nil end
  return rows, counts
end

local function foundOf(rows, counts)
  local found = 0
  for _, field in ipairs(COUNTS) do found = found + counted(counts, field) end
  eachRow(rows, function() found = found + 1 end)
  return found
end

local function list()
  local locked = Guard.IsChatLocked()
  local out = {}
  for i, s in ipairs(Import.SOURCES) do
    local enabled, why = availability(s, locked)
    out[i] = { id = s.id, label = s.label, enabled = enabled, why = why }
  end
  return out
end

local function state(id)
  if Guard.IsChatLocked() then return false end
  local s = byId[id]
  if s == nil then return false end
  local enabled, why = availability(s, false)
  if not enabled then return false, why end
  local found = foundOf(read(s, clientOf()))
  return found > 0, Locale.plural(found, "%d notes found in %s", Locale.number(found), s.label),
    found > 0 and "positive" or nil
end

local function start(id)
  if Guard.IsChatLocked() then return end
  local s = byId[id]
  if s == nil or not availability(s, false) then return end
  local client = clientOf()
  local rows, counts = read(s, client)
  local plan = Import.Plan(rows, counts, Store, client)
  if #plan.toImport == 0 and #plan.conflicts == 0 then
    if plan.found > 0 then ns.Dialogs.ImportNothing(plan) end
    return
  end
  ns.ImportPreview.Show(s.label, plan, function()
    local imported = Import.Apply(plan, s.id)
    if not imported then return end
    -- 1.3.0: the conflicts go to their pages (the preview gave the counts); else the summary
    if #plan.conflicts > 0 then ns.Conflicts.Show(plan.conflicts, s.label)
    else ns.Dialogs.ImportDone(imported, plan.found - imported) end
  end)
end

Import.Source = { List = Guard.Safe(list), State = Guard.Safe(state, false), Start = Guard.Safe(start) }

ns.Init.Register("Import", function()
  if ns.SettingsPanel then ns.SettingsPanel.SetImportSource(Import.Source) end
  if ns.ListWindow then ns.ListWindow.SetImportSource(Import.Source) end
end)
