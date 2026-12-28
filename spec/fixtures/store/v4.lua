-- Version 4 (1.5.0 on, TASK-058), complete and well formed, stamped forever: v3.lua after Migrate's step 4
-- (additive: the guild sync sections, empty, and guildSync off; no note is shared).
return {
  version = 4,
  client = "forever",
  notes = {
    ["thrall doomhammer"] = {
      name = "Thrall Doomhammer", status = "positive", comment = "Healed us through Warsong.",
      class = "SHAMAN", race = "Orc", level = 60, guild = "Horde Elite",
      created = 1764337200, updated = 1764423600, source = "codex",
    },
    ["jaina proudmoore"] = {
      name = "Jaina Proudmoore", status = "negative", comment = "Ninja-looted\nthe chest.",
      created = 1764000000, updated = 1764000000, source = "characternotes",
    },
    ["élune dupré"] = {
      name = "Élune Dupré", status = "neutral", comment = "",
      class = "PRIEST", level = 1, created = 1764500000, updated = 1764500000, source = "codex",
    },
  },
  settings = {
    chatIcons = true, tooltipNotes = false,
    windows = { NoteWindow = { "CENTER", 12, -40 } },
    lfgNotes = true, markerShowIcon = true, markerShowWord = false, markerWordSource = "default",
    markerWords = { positive = "", neutral = "", negative = "" },
    listMarkers = true,
    introSeen = false,
    minimapButton = true, -- 1.1.0 (TASK-047)
    minimapAngle = 200,
    askAfterGroup = true, -- 1.2.0 (TASK-051)
    rateWatch = {},
    acceptShared = true, -- 1.3.0 (TASK-053)
    guildSync = false, -- 1.5.0 (TASK-058)
  },
  sync = { counter = 0, own = {}, gone = {}, chars = {}, closed = { counter = 0, own = {}, gone = {} } },
  guilds = {},
  history = {},
  ignored = { members = {}, ids = {}, changes = {} },
  log = {}, -- 1.5.0: Guard's last errors
}
