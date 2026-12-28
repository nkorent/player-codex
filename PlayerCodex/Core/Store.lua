local _, ns = ...

-- Store (DR-007): notes and settings, account-wide in PlayerCodexDB (one store per
-- client flavor: the client keeps SavedVariables per flavor folder, DATA-013). Pure
-- (DR-003): no WoW API, no global. Init hands it the SavedVariables, the client's name,
-- the clock and the readability check. Schema and rules:
-- specs/architecture/04-components/store.md.
--   { version = 1, client = "forever" | "retail",
--     notes = { [key] = { name, status, comment, class, race, level, guild, created,
--                         updated, source = "codex" | "characternotes" | "iwillremember" |
--                         "globalignorelist" | "blacklistwarden" | "personalplayernotes",
--                         shared = true | absent (Share with guild, 1.5.0) } },
--     settings = { chatIcons = true, tooltipNotes = true, windows = {}, lfgNotes = true,
--                  markerShowIcon = true, markerShowWord = false, markerWordSource = "default",
--                  markerWords = { positive = "", neutral = "", negative = "" },
--                  introSeen = false, listMarkers = true, newsSeen = "0.3.0" | absent,
--                  askAfterGroup = true, rateWatch = {} (GroupWatch's state, 1.2.0),
--                  acceptShared = true (offers of shared notes taken, 1.3.0),
--                  minimapButton = true, minimapAngle = 200, guildSync = false (1.5.0) },
--     the guild sync's sections (1.5.0, TASK-058; GuildBook and SyncEngine own their contents):
--     sync = { id = 8 lower-case letters | absent, counter = whole >= 0, own = {}, gone = {} (the open
--              lane), closed = { counter, own = {}, gone = {} } (the closed lane: notes about guildmates),
--              chars = { [key] = true } (the account's characters, each recorded at its login: no guild
--              note about any of them is kept) },
--     guilds = {}, history = {}, ignored = { members = {}, ids = {}, changes = {} },
--     log = {} (Guard's last errors, 1.5.0: Guard.UseLog owns its contents) }
--
--   Store.VERSION, Store.STEPS[v](db)  the schema version, and the step that upgrades a
--                            version v - 1 store to v in place. Step 2 (1.0.1, TASK-046,
--                            PRD-ONB-REQ-037) sets introSeen back to false once: 1.0.0
--                            recorded the tour as seen when the What's new card closed
--   Store.MAX_COMMENT        1000 characters (UTF-8), as the note window counts them
--   Store.Migrate(db, client) -> db, mismatch  in place (a new table for a non-table):
--                            each step from the stored version up (a version that is no
--                            whole number from 0 up is unversioned, a larger one than
--                            VERSION a newer addon's: kept, no step), then the notes
--                            repaired (an unknown status is neutral, DATA-011; nothing
--                            is dropped), the setting defaults, the client stamp (a store
--                            stamped otherwise stays as it is; its stamp is the mismatch)
--   Store.Load(db, opts) -> db, mismatch  Migrate(db, opts.client), then bind the result;
--                            opts.now (time) and opts.canRead (Guard.CanRead) required,
--                            else db as it was and nothing bound
--   Store.Section(name) -> table | nil  the bound store's sync, guilds, history, ignored or log table
--                            itself (Migrate makes each a table, the tables inside them too); nil
--                            for any other name or while unbound
--   Store.Get(key)           the stored note (read only: change it through Save), or nil
--   Store.Save(key, fields) -> ok  merges the readable, valid fields; created and source
--                            on the first save, updated on every save; the comment cut to
--                            MAX_COMMENT characters (and 4 x MAX_COMMENT bytes), never
--                            inside one; shared true marks the note Share with guild, false
--                            clears the mark, anything else (or no field) leaves it
--   Store.Delete(key) -> ok, Store.All() -> a new { [key] = note }, Store.Count()
--   Store.WORD_SOURCES       the rating word sources, { "default", "custom" } (MARK-004)
--   Store.Setting(name), Store.SetSetting(name, v) -> ok  the settings of DEFAULTS; v must
--                            have the default's type (windows: the stored table itself).
--                            The marker choices (MARK-001..010): markerShowIcon or
--                            markerShowWord false is refused while the other is false too;
--                            markerWordSource only one of WORD_SOURCES; markerWords stores a
--                            new table of the three words, each readable one through
--                            Format.CleanWord, anything else "". Migrate repairs the same:
--                            both choices off loads icon on, an unknown source "default",
--                            each word cleaned. Identical words are kept (MARK-014)
--                            OPTIONAL settings have no default (TASK-044): newsSeen, the last
--                            version whose news the player saw, is a string or absent. Setting
--                            reads it or nil, SetSetting takes only a readable string, Migrate
--                            drops anything else (a malformed string stays: News reads it)
--   Store.OnChange(cb)       cb(kind, key) after a change: "save" / "delete" with the key,
--                            "setting" with the name; each subscriber under its own
--                            Guard.Safe
-- Readability: callers vet values from the game; Store checks the key and every field
-- again, first, with the injected canRead. The stored data (SavedVariables) is the
-- addon's own and is never vetted.
local Store = {}
ns.Store = Store

local Guard, Format = ns.Guard, ns.Format

Store.VERSION = 4
Store.STEPS = {}
Store.STEPS[2] = function(store)
  if type(store.settings) == "table" then store.settings.introSeen = false end
end
-- Step 3 (1.3.0, TASK-053): the received lists' mark (note fields from and list, source "shared");
-- additive, no older note has either field, and repair vets them.
Store.STEPS[3] = function() end
-- Step 4 (1.5.0, TASK-058): the guild sync's sections and the shared mark; additive, Migrate makes
-- the sections on every load (repair) and no older note is shared.
Store.STEPS[4] = function() end
Store.MAX_LIST, Store.MAX_FROM = 32, 64 -- bytes of a list's id and a sender's name
Store.MAX_COMMENT = 1000

local STATUSES = { positive = true, neutral = true, negative = true }
local SOURCES = { codex = true, characternotes = true, iwillremember = true, globalignorelist = true,
  blacklistwarden = true, personalplayernotes = true, shared = true }
local CLIENTS = { forever = true, retail = true }
local DEFAULTS = {
  chatIcons = true, tooltipNotes = true, windows = {}, lfgNotes = true,
  markerShowIcon = true, markerShowWord = false, markerWordSource = "default",
  markerWords = { positive = "", neutral = "", negative = "" },
  listMarkers = true,
  introSeen = false,
  minimapButton = true, minimapAngle = 200, -- 1.1.0 (TASK-047): the minimap button, shown, its place in degrees
  askAfterGroup = true, rateWatch = {}, -- 1.2.0 (TASK-051): the rate line on; GroupWatch's own state (it vets it)
  acceptShared = true, -- 1.3.0 (TASK-053): offers of shared notes are taken (from party, friends and guild)
  guildSync = false, -- 1.5.0 (TASK-058): Guild sync off
}
-- The guild sync's sections (TASK-058) and the tables each must hold.
local SECTIONS = { sync = { "own", "gone", "chars" }, guilds = {}, history = {}, ignored = { "members", "ids", "changes" },
  log = {} }
local OPTIONAL = { newsSeen = "string" } -- settings without a default: that type or absent
local WORDS = { "positive", "neutral", "negative" } -- the keys of markerWords
Store.WORD_SOURCES = { "default", "custom" }
local WORD_SOURCE = {}
for _, source in ipairs(Store.WORD_SOURCES) do WORD_SOURCE[source] = true end
local huge = math.huge

local function refuse() return false end

-- Unbound (before Load, or after a failed one): canRead refuses every key, so Get, Save
-- and Delete find and store nothing without looking at db.
local db, now, canRead = nil, nil, refuse
local subscribers = {}

---------------------------------------------------------------------------
-- Migration
---------------------------------------------------------------------------
local function text(v)
  if type(v) == "string" and v ~= "" then return v end
  return nil
end

local function finite(v)
  return type(v) == "number" and v > -huge and v < huge
end

-- A default as a store keeps it: a table is a new copy (each store its own windows and words).
local function copy(default)
  if type(default) ~= "table" then return default end
  local out = {}
  for k, v in pairs(default) do out[k] = v end
  return out
end

-- A received list's mark: both a list id and a sender, each readable text within its bound, or neither.
local function markOf(list, from)
  if type(list) == "string" and list ~= "" and #list <= Store.MAX_LIST
    and type(from) == "string" and from ~= "" and #from <= Store.MAX_FROM then
    return list, from
  end
  return nil, nil
end

local function repair(key, note)
  if not STATUSES[note.status] then note.status = "neutral" end
  if type(note.comment) ~= "string" then note.comment = "" end
  if not text(note.name) then note.name = key end
  if not SOURCES[note.source] then note.source = "codex" end
  if not finite(note.created) then note.created = 0 end
  if not finite(note.updated) then note.updated = 0 end
  note.list, note.from = markOf(note.list, note.from)
  if note.shared ~= true then note.shared = nil end
end

-- The guild sync's sections, each a table holding its tables; sync.id only as 8 lower-case letters, each
-- lane's counter only as a whole number from 0 up (else 0), the closed lane a table with its own tables.
local function repairSections(store)
  for name, inner in pairs(SECTIONS) do
    if type(store[name]) ~= "table" then store[name] = {} end
    for _, t in ipairs(inner) do
      if type(store[name][t]) ~= "table" then store[name][t] = {} end
    end
  end
  local sync = store.sync
  if not (type(sync.id) == "string" and #sync.id == 8 and sync.id:find("^%l+$")) then sync.id = nil end
  for k, v in pairs(sync.chars) do
    if type(k) ~= "string" or k == "" or v ~= true then sync.chars[k] = nil end
  end
  if type(sync.closed) ~= "table" then sync.closed = {} end
  for _, lane in ipairs({ sync, sync.closed }) do
    local c = lane.counter
    if not (finite(c) and c >= 0 and c % 1 == 0) then lane.counter = 0 end
    if type(lane.own) ~= "table" then lane.own = {} end
    if type(lane.gone) ~= "table" then lane.gone = {} end
  end
end

function Store.Migrate(store, client)
  if type(store) ~= "table" then store = {} end
  -- Anything that is not a whole number from 0 up (a string, a fraction, NaN, an
  -- infinity, a negative) is unversioned: the loop below counts from the stored version,
  -- so a huge negative one would never end. A larger one than VERSION is a newer
  -- addon's store, kept: no step runs for it.
  local from = store.version
  if type(from) ~= "number" or from % 1 ~= 0 or from < 0 then from = 0 end
  for v = from + 1, Store.VERSION do
    local step = Store.STEPS[v]
    if step then step(store) end
  end
  store.version = math.max(from, Store.VERSION)

  if type(store.notes) ~= "table" then store.notes = {} end
  for key, note in pairs(store.notes) do
    if type(key) == "string" and type(note) == "table" then repair(key, note) end
  end

  if type(store.settings) ~= "table" then store.settings = {} end
  local settings = store.settings
  for name, default in pairs(DEFAULTS) do
    if type(settings[name]) ~= type(default) then settings[name] = copy(default) end
  end
  for name, kind in pairs(OPTIONAL) do
    if type(settings[name]) ~= kind then settings[name] = nil end
  end
  if not settings.markerShowIcon and not settings.markerShowWord then settings.markerShowIcon = true end
  if not WORD_SOURCE[settings.markerWordSource] then settings.markerWordSource = "default" end
  local words = settings.markerWords
  for _, status in ipairs(WORDS) do words[status] = Format.CleanWord(words[status]) end
  repairSections(store)

  local mismatch
  if CLIENTS[client] then
    if store.client == nil then
      store.client = client
    elseif store.client ~= client then
      mismatch = store.client
    end
  end
  return store, mismatch
end

function Store.Load(store, opts)
  if type(opts) ~= "table" or type(opts.now) ~= "function" or type(opts.canRead) ~= "function" then
    return store
  end
  local migrated, mismatch = Store.Migrate(store, opts.client)
  db, now, canRead = migrated, opts.now, opts.canRead
  return migrated, mismatch
end

---------------------------------------------------------------------------
-- Notes
---------------------------------------------------------------------------
-- s cut to at most n UTF-8 characters: each byte that is not a continuation byte
-- (0x80-0xBF) starts one, so the cut is always before a starting byte. No character is
-- longer than 4 bytes, so a longer s is first cut to 4n bytes: malformed text (a lead byte
-- and a megabyte of continuation bytes) is bounded too, and valid text is cut as before.
local function capped(s, n)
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

-- What each field accepts (a vetted value): the value to store, or nil.
local FIELDS = {
  name = text, class = text, race = text, guild = text,
  status = function(v) if STATUSES[v] then return v end end,
  comment = function(v) if type(v) == "string" then return capped(v, Store.MAX_COMMENT) end end,
  level = function(v) if type(v) == "number" and v >= 1 and v % 1 == 0 then return v end end,
}

local function notify(kind, key)
  local snapshot = {}
  for i, cb in ipairs(subscribers) do snapshot[i] = cb end
  for _, cb in ipairs(snapshot) do cb(kind, key) end
end

-- The stored note of a readable string key, or nil.
local function noteOf(key)
  if not canRead(key) or type(key) ~= "string" then return nil end
  local note = db.notes[key]
  if type(note) ~= "table" then return nil end
  return note
end

function Store.Get(key)
  return noteOf(key)
end

function Store.Section(name)
  if not db or type(name) ~= "string" or SECTIONS[name] == nil then return nil end
  return db[name]
end

function Store.Save(key, fields)
  if not canRead(key) or type(key) ~= "string" or key == "" then return false end
  if type(fields) ~= "table" then fields = {} end
  local t = now()
  local note = db.notes[key]
  if type(note) ~= "table" then
    local source = fields.source
    if not canRead(source) or not SOURCES[source] then source = "codex" end
    note = { name = key, status = "neutral", comment = "", created = t, source = source }
    db.notes[key] = note
  end
  for field, accept in pairs(FIELDS) do
    local v = fields[field]
    if canRead(v) then
      local value = accept(v)
      if value ~= nil then note[field] = value end
    end
  end
  -- the mark only from a save that brings it (a received list); any other save makes the note yours
  local list, from = fields.list, fields.from
  if not canRead(list) or not canRead(from) then list, from = nil, nil end
  note.list, note.from = markOf(list, from)
  local shared = fields.shared
  if canRead(shared) then
    if shared == true then note.shared = true elseif shared == false then note.shared = nil end
  end
  note.updated = t
  notify("save", key)
  return true
end

-- The received lists still holding notes: { list, from, day (the earliest created), count },
-- newest day first (then by id).
function Store.Lists()
  local byList, out = {}, {}
  if db == nil then return out end
  for key, note in pairs(db.notes) do
    if type(key) == "string" and type(note) == "table" and type(note.list) == "string" then
      local l = byList[note.list]
      if not l then
        l = { list = note.list, from = note.from, day = note.created, count = 0 }
        byList[note.list] = l
        out[#out + 1] = l
      end
      l.count = l.count + 1
      if note.created < l.day then l.day = note.created end
    end
  end
  table.sort(out, function(a, b)
    if a.day ~= b.day then return a.day > b.day end
    return a.list < b.list
  end)
  return out
end

-- Deletes every note carrying list's mark; the number deleted.
function Store.DeleteList(list)
  if not db or not canRead(list) or type(list) ~= "string" or list == "" then return 0 end
  local keys = {}
  for key, note in pairs(db.notes) do
    if type(key) == "string" and type(note) == "table" and note.list == list then keys[#keys + 1] = key end
  end
  table.sort(keys)
  for _, key in ipairs(keys) do Store.Delete(key) end
  return #keys
end

function Store.Delete(key)
  if not noteOf(key) then return false end
  db.notes[key] = nil
  notify("delete", key)
  return true
end

function Store.All()
  local out = {}
  if not db then return out end
  for key, note in pairs(db.notes) do
    if type(key) == "string" and type(note) == "table" then out[key] = note end
  end
  return out
end

function Store.Count()
  local n = 0
  for _ in pairs(Store.All()) do n = n + 1 end
  return n
end

---------------------------------------------------------------------------
-- Settings and change callbacks
---------------------------------------------------------------------------
function Store.Setting(name)
  if not db or (DEFAULTS[name] == nil and OPTIONAL[name] == nil) then return nil end
  return db.settings[name]
end

-- A marker choice that would leave neither the icon nor the word on (MARK-002), or a word
-- source Store does not know (MARK-005).
local function refused(name, v, settings)
  if name == "markerShowIcon" then return not v and not settings.markerShowWord end
  if name == "markerShowWord" then return not v and not settings.markerShowIcon end
  if name == "markerWordSource" then return not WORD_SOURCE[v] end
  return false
end

-- A new table of the three words of t, each readable one cleaned (MARK-009), else "".
local function cleanWords(t)
  local out = {}
  for _, status in ipairs(WORDS) do
    local word = t[status]
    out[status] = canRead(word) and Format.CleanWord(word) or ""
  end
  return out
end

-- The type a setting takes: its default's, or an OPTIONAL one's (a readable value only).
local function settable(name, v)
  if OPTIONAL[name] then return canRead(v) and type(v) == OPTIONAL[name] end
  return DEFAULTS[name] ~= nil and type(v) == type(DEFAULTS[name])
end

function Store.SetSetting(name, v)
  if not db or not settable(name, v) then return false end
  local settings = db.settings
  if refused(name, v, settings) then return false end
  if name == "markerWords" then v = cleanWords(v) end
  if settings[name] == v then return true end
  settings[name] = v
  notify("setting", name)
  return true
end

function Store.OnChange(cb)
  if type(cb) == "function" then subscribers[#subscribers + 1] = Guard.Safe(cb) end
end
