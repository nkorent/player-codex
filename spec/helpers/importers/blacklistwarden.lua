-- Blacklist Warden's SavedVariables, in the shape the addon saves them (TASK-042). Facts
-- only, from its source (research-importers/src/Diuxtros_BlacklistWarden/repo, read for the
-- shape, never copied; no line of it is here):
--   AceDB-3.0 (Core.lua:184: AceDB:New("BlacklistWardenDB", defaults), no default profile, so
--   one profile per character "Name - Realm"). The list is account-wide, in global:
--     BlacklistWardenDB = { profileKeys = { [char] = char }, profiles = { [char] = {...} },
--       global = { blacklistedPlayers = { [key] = entry }, dataCleanupV1 = true, ... } }
--   entry (WritePlayerToDisk, Core.lua:578-595) = { name, server, class, reason, notes,
--     date = date("%m/%d/%Y %H:%M:%S"), muted }
--   key (MakeKey, Core.lua:510-521): lower-cased "name-server" on Retail; "name server", or
--     "name" without a surname, on Forever (RekeyForForever, :218-231). ConverTableToLower
--     (:191-211) lower-cased the keys of older versions.
--   server: on Retail the realm as UnitName or GetRealmName gives it ("ArgentDawn" or "Argent
--     Dawn"), the player's own when the unit had none (ResolveRealm, :493-509); on Forever the
--     surname or "" (:480-484).
--   reason: one of global.blacklistPopupWindowOptions, as shown (:117-126), the first, its
--     catch-all "All" (L["All"]: "全部" in a Chinese client, local.lua:12-13, :37), when the
--     player picks none (:626, :633); notes: the edit box's text, at most 140 letters
--     (Widgets.lua:787, 938), "" by default (Core.lua:634).
--   While the addon runs AceDB has copied its defaults into global (AceDB-3.0.lua:88-131,
--   :221-226); at logout it strips them (:134-177, :355-401). Only blacklistedPlayers is
--   read, so both give the same rows; M.db gives the running one.
--
--   M.entry(name, server, reason, notes) -> one entry (class, date and muted filled in)
--   M.key(name, server, forever) -> the addon's key for it
--   M.db(entries[, forever]) -> BlacklistWardenDB, each entry under its key
--   M.retail(), M.forever() -> the realistic sets the map and names groups share
local M = {}

function M.entry(name, server, reason, notes)
  return { name = name, server = server, class = "WARRIOR", reason = reason, notes = notes,
    date = "11/02/2026 21:14:05", muted = true }
end

function M.key(name, server, forever)
  server = server or ""
  if forever then
    return (server ~= "" and (name .. " " .. server) or name):lower()
  end
  return (name .. "-" .. server):lower()
end

function M.db(entries, forever)
  local players = {}
  for _, e in ipairs(entries) do players[M.key(e.name, e.server, forever)] = e end
  local char = forever and "Arthas - " or "Arthas - Argent Dawn"
  return {
    profileKeys = { [char] = char },
    profiles = { [char] = { minimap = { hide = false }, showPopup = true } },
    global = {
      blacklistedPlayers = players,
      dataCleanupV1 = true,
      previousGroupSize = 0,
      blacklistPopupWindowOptions = { "All", "Bad player", "Quitter", "AFKer", "Toxic", "Scammer", "Bigot", "Other" },
    },
  }
end

function M.retail()
  return M.db({
    M.entry("Thrall", "Argent Dawn", "Toxic", "Ninja-looted the chest."),
    M.entry("Garrosh", "Kazzak", "Quitter", ""),
    M.entry("Sylvanas", "Draenor", nil, "Spams trade chat."),
    M.entry("Jaina", "Proudmoore", "All", "Left before the last boss."),
    M.entry("Anduin", "Silvermoon", "All", ""), -- blacklisted without the popup (Core.lua:631-635)
  })
end

function M.forever()
  return M.db({
    M.entry("Arthas", "Menethil", "Bad player", "Pulled the whole room."),
    M.entry("Jaina", "", "AFKer", ""),
  }, true)
end

return M
