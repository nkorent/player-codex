-- Personal Player Notes' SavedVariables, in the shape the addon saves them (TASK-042). Facts
-- only, from its source (research-importers/src/Limmek_PersonalPlayerNotes/repo, read for the
-- shape, never copied; no line of it is here):
--   AceDB-3.0 with the shared "Default" profile (PersonalPlayerNotes.lua:47: New(..., true);
--   AceDB-3.0.lua:270-271); more profiles through AceDBOptions (:91), or copied in from
--   Shitlist (:295-297):
--     PersonalPlayerNotesDB = { profileKeys = { [char] = "Default" }, profiles = { [name] = profile } }
--   profile.listedPlayers[i] = { id, name, realm, reason, description, color = { r, g, b },
--     alert, sound, icon } (NewListedPlayer, PersonalPlayerNotesConfig.lua:1676-1697: reason
--     1 and description "" unless given; tremove on removal, :1603)
--   profile.reasons[id] = { id, reason, color, alert, sound, icon } (Config.lua:212-214; a new
--     label is a new reason, SetReason :1336-1355; reason 1 cannot be removed, :840-846)
--   the defaults (Config.lua:167-243), in the addon's two locales (Locales/enUS.lua:132,
--     157-158; zhCN.lua:138, 163-164): reasons[1] = "None" / "默认"; listedPlayers[1], the
--     example = { id = 1, name = "Example" / "变异骷髅", realm = "Silvermoon" / "灰烬使者",
--     reason = 1, description = "None" / "默认", color = white, alert = true }; the
--     listedPlayer and reason mirrors (:215-231)
--   AceDB and those defaults: while the addon runs, the active profile has every default it
--   lacks copied in (AceDB-3.0.lua:88-131, :181-197), so the example sits at listedPlayers[1]
--   when nothing else does; at logout each value equal to its default is removed and emptied
--   tables dropped (:134-177), so a profile not loaded this session may lack listedPlayers[1]
--   (an untouched example), or keep only the fields of [1] that differ from the example's.
--   M.running and M.saved rebuild those two rules for plain tables (our code, from the facts).
--
--   M.TEXT[locale] -> { none, name, realm }: the defaults' strings
--   M.player(id, name, realm, reason, description) -> a listedPlayers row
--   M.reason(id, label) -> a reasons row
--   M.defaults(locale) -> the profile defaults that shape the saved table
--   M.running(profile[, locale]) -> profile with the defaults it lacks copied in
--   M.saved(profile[, locale]) -> profile without the values equal to the defaults
--   M.db(profiles) -> PersonalPlayerNotesDB
--   M.retail(), M.forever() -> the realistic sets the groups share
local M = {}

M.TEXT = {
  enUS = { none = "None", name = "Example", realm = "Silvermoon" },
  zhCN = { none = "默认", name = "变异骷髅", realm = "灰烬使者" },
}

local function white() return { r = 1, g = 1, b = 1 } end

function M.player(id, name, realm, reason, description)
  return { id = id, name = name, realm = realm, reason = reason or 1, description = description or "",
    color = white(), alert = true }
end

function M.reason(id, label)
  return { id = id, reason = label, color = white(), alert = true }
end

function M.defaults(locale)
  local t = M.TEXT[locale or "enUS"]
  return {
    schemaVersion = 3,
    minimap = { hide = false, minimapPos = 240 },
    reasons = { { id = 1, reason = t.none, color = white(), alert = false } },
    reason = { id = 1, reason = t.none, color = white(), alert = false },
    listedPlayer = { id = 1, name = t.name, realm = t.realm, reason = 1, description = t.none, color = white(), alert = true },
    listedPlayers = { { id = 1, name = t.name, realm = t.realm, reason = 1, description = t.none, color = white(), alert = true } },
  }
end

local function fill(dest, defaults)
  for k, v in pairs(defaults) do
    if type(v) == "table" then
      if dest[k] == nil then dest[k] = {} end
      if type(dest[k]) == "table" then fill(dest[k], v) end
    elseif dest[k] == nil then
      dest[k] = v
    end
  end
  return dest
end

local function strip(dest, defaults)
  for k, v in pairs(defaults) do
    if type(v) == "table" and type(dest[k]) == "table" then
      strip(dest[k], v)
      if next(dest[k]) == nil then dest[k] = nil end
    elseif dest[k] == v then
      dest[k] = nil
    end
  end
  return dest
end

function M.running(profile, locale) return fill(profile, M.defaults(locale)) end
function M.saved(profile, locale) return strip(profile, M.defaults(locale)) end

function M.db(profiles)
  return { profileKeys = { ["Arthas - Argent Dawn"] = "Default", ["Jaina - Argent Dawn"] = "Alt" }, profiles = profiles }
end

-- Default: loaded this session (the example back at [1]); Alt: not loaded (saved shape).
function M.retail()
  return M.db({
    Default = M.running({
      reasons = { [2] = M.reason(2, "Healer"), [3] = M.reason(3, "Ninja") },
      listedPlayers = {
        [2] = M.player(2, "Thrall", "Argent Dawn", 2, "Great heals in Mythic+"),
        [3] = M.player(3, "Garrosh", "Kazzak", 3, "Rolled need on everything"),
        [4] = M.player(4, "Sylvanas", "Draenor", 1, "Met in Stormwind"),
        [5] = M.player(5, "Jaina", "Proudmoore", 2, ""),
      },
    }),
    Alt = M.saved({
      reasons = { M.reason(1, "None"), M.reason(2, "Tank") },
      listedPlayers = {
        M.player(1, "Example", "Silvermoon", 1, "None"),
        M.player(2, "Thrall", "ArgentDawn", 2, "Alt view"),
      },
    }),
  })
end

function M.forever()
  return M.db({
    Default = M.running({
      reasons = { [2] = M.reason(2, "Kind") },
      listedPlayers = {
        [2] = M.player(2, "Arthas", "Menethil", 2, "Helped with the quest"),
        [3] = M.player(3, "Ysolde", "", 1, "No surname yet"),
      },
    }),
  })
end

return M
