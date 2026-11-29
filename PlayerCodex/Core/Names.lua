local _, ns = ...

-- Names (DR-004): a character's name key, the one identity that menu, chat, hover,
-- slash and import use. Pure (DR-003): no WoW API. Init injects the client's form, the
-- player's realm and the readability check; TASK-005's Init passes
-- Client.UsesSurnames(), Client.PlayerRealm and Guard.CanRead.
--
--   Names.Init(opts) -> ok
--       opts.canRead      function(v) -> bool, required (Guard.CanRead)
--       opts.surnames     true: the Forever form (Client.UsesSurnames()). Anything else:
--                         the realm form (Retail; Forever without regional names)
--       opts.playerRealm  function() -> realm | nil, required by the realm form
--                         (Client.PlayerRealm)
--     Clears the memo. Bad opts give false and leave Names keying nothing, as before
--     the first Init (an unsupported client never calls it).
--   Names.Key(s) -> key, hasSecondPart
--     Forever form: lower-cased "first surname". Each run of whitespace and hyphens is
--       one separator, so "First-Surname", "First Surname" and extra spaces give one key
--       (DATA-003); every part is kept. hasSecondPart is false without a surname, so
--       callers can refuse it (MENU-007, CMD-004).
--     Realm form: lower-cased "name-realm". The realm follows the first hyphen, without
--       spaces, hyphens or periods, as GetNormalizedRealmName gives it; a missing realm
--       is the player's (DATA-012). hasSecondPart is always true: a realm-less name is
--       never refused (MENU-010). A name with whitespace in it is no name.
--     Case is folded with Util.fold (ASCII, Latin-1, Cyrillic); nothing else changes:
--     no accent stripping, no partial match (DATA-004). nil, false for anything that is
--     not a name, before Init, and in the realm form while the player's realm is unknown.
--   Names.FromParts(name, second)  Key(name .. "-" .. second) (the hyphen separates on
--     both clients), Key(name) when second is nil; nil, false for a blank name. second is
--     UnitName's second result: the surname on Forever, the realm on Retail (nil: own)
--   Names.FromChatSender(sender)   Key(sender), for a chat event's sender argument
--   Names.FromLink(linkData)       Key of <name> in "player:<name>[:<lineID>:...]"
--     (LinkUtil.lua GetPlayerLink); nil, false for every other link type
--   Names.Display(nameOrFull[, second])  the name as Key reads it, case kept ("Thrall
--     Doomhammer", "Thrall-ArgentDawn" with the player's realm when missing); nil where
--     Key has no key
--   Names.MemoCount()              how many Key results the memo holds
--
-- Readability: every value from the game reaches Names only after the caller checked it
-- with Guard.CanRead. Names checks again, first: an argument (or player realm) that
-- opts.canRead refuses is never compared, concatenated, indexed or used as a table key;
-- it gets nil (nil, false from the key functions).
-- Memo (NFR-008): Key results by input string, at most 512, all dropped when one more
-- would be stored (weak tables keep string keys). A no-key result is not kept, so a
-- realm-less name keys as soon as the player's realm is known.

local Names = {}
ns.Names = Names

local trim, fold = ns.Util.trim, ns.Util.fold

local MEMO_SIZE = 512

local parts, playerRealm, canRead
local memoKey, memoHas, memoCount = {}, {}, 0

local function clearMemo()
  memoKey, memoHas, memoCount = {}, {}, 0
end

-- Forever form: the name with each separator run made one space, trimmed; and whether
-- it has a surname.
local function surnameParts(s)
  local tidy = trim((s:gsub("[%s%-]+", " ")))
  if tidy == "" then return nil end
  return tidy, tidy:find(" ", 1, true) ~= nil
end

local function bareRealm(r)
  return (r:gsub("[%s%-%.]", ""))
end

-- Realm form: "name-realm", the realm bare, the player's when missing.
local function realmParts(s)
  local name, realm = s:match("^([^%-]*)%-(.*)$")
  name = trim(name or s)
  if name == "" or name:find("%s") then return nil end
  realm = bareRealm(realm or "")
  if realm == "" then
    local own = playerRealm()
    if not canRead(own) or type(own) ~= "string" then return nil end
    realm = bareRealm(own)
    if realm == "" then return nil end
  end
  return name .. "-" .. realm, true
end

function Names.Init(opts)
  parts, playerRealm, canRead = nil, nil, nil
  clearMemo()
  if type(opts) ~= "table" or type(opts.canRead) ~= "function" then return false end
  if opts.surnames == true then
    parts = surnameParts
  elseif type(opts.playerRealm) == "function" then
    parts, playerRealm = realmParts, opts.playerRealm
  else
    return false
  end
  canRead = opts.canRead
  return true
end

-- Configured, readable (asked first) and a string.
local function readable(s)
  return parts ~= nil and canRead(s) and type(s) == "string"
end

function Names.Key(s)
  if not readable(s) then return nil, false end
  local key = memoKey[s]
  if key ~= nil then return key, memoHas[s] end
  local shown, has = parts(s)
  if shown == nil then return nil, false end
  key = fold(shown)
  if memoCount >= MEMO_SIZE then clearMemo() end
  memoKey[s], memoHas[s], memoCount = key, has, memoCount + 1
  return key, has
end

-- name .. "-" .. second, or name when second is nil; nil when either is unreadable,
-- second is not a string, or name is blank.
local function joined(name, second)
  if not readable(name) or not canRead(second) or trim(name) == "" then return nil end
  if second == nil then return name end
  if type(second) ~= "string" then return nil end
  return name .. "-" .. second
end

function Names.FromParts(name, second)
  return Names.Key(joined(name, second))
end

function Names.FromChatSender(sender)
  return Names.Key(sender)
end

function Names.FromLink(linkData)
  if not readable(linkData) then return nil, false end
  return Names.Key(linkData:match("^player:([^:]*)"))
end

function Names.Display(nameOrFull, second)
  local s = joined(nameOrFull, second)
  if s == nil then return nil end
  return (parts(s))
end

function Names.MemoCount()
  return memoCount
end
