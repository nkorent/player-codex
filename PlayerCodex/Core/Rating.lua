local _, ns = ...

-- Rating (TASK-058, 1.5.0; docs/superpowers/specs/2026-12-28-guild-sync-design.md "Guild notes on your side"):
-- the one lookup the markers and tooltips read. Pure (DR-003): Store and the GuildBook GuildSync sets.
--   Rating.SetGuild(book | nil)  the guild's notes to read (GuildSync: set while sync runs, nil when off)
--   Rating.Status(key) -> status | nil  the player's own note's status, else book:Status(key); no allocation
--   Rating.Note(key) -> note | nil  the player's own note itself, else the guild's view of the player, kept
--       until Invalidate: { guildOnly = true, status (book:Status), count (live guild notes), name, class,
--       race, level, guild and updated (the newest guild note's edit time) from the newest guild note,
--       comment = "<its author>: <its comment>" (the author alone for an empty comment) }. Read only.
--       A cached view allocates nothing.
--   Rating.GuildView(key) -> view | nil  the guild's view (as Note gives it, plus author and text, the newest
--       note's author and comment), whatever the player's own note: the list's Guild notes tab
--   Rating.Guild(key) -> { entry } | nil  book:Entries(key), nil when none (tooltips only: it allocates)
--   Rating.Invalidate(keys | nil)  drops the views of keys ({ [key] = true }), or every view
local Rating = {}
ns.Rating = Rating

local Store = ns.Store

local book
local views = {}

function Rating.SetGuild(b)
  book = b
  views = {}
end

function Rating.Invalidate(keys)
  if keys == nil then
    views = {}
    return
  end
  for key in pairs(keys) do views[key] = nil end
end

function Rating.Status(key)
  local note = Store.Get(key)
  if note ~= nil then return note.status end
  if book == nil then return nil end
  return book:Status(key)
end

function Rating.Guild(key)
  if book == nil or book:Status(key) == nil then return nil end
  local entries = book:Entries(key)
  if entries[1] == nil then return nil end
  return entries
end

-- The guild's view of the player (cached until Invalidate), whatever the player's own note says.
function Rating.GuildView(key)
  if book == nil then return nil end
  local status = book:Status(key)
  if status == nil then return nil end
  local view = views[key]
  if view ~= nil then return view end
  local entries = book:Entries(key)
  local newest = entries[1]
  if newest == nil then return nil end
  local author = newest.authorName or "?"
  local text = newest.comment or ""
  view = { guildOnly = true, status = status, count = #entries, name = newest.name, class = newest.class,
    race = newest.race, level = newest.level, guild = newest.guild, updated = newest.edited or 0,
    author = author, text = text, comment = text ~= "" and (author .. ": " .. text) or author }
  views[key] = view
  return view
end

function Rating.Note(key)
  local note = Store.Get(key)
  if note ~= nil then return note end
  return Rating.GuildView(key)
end
