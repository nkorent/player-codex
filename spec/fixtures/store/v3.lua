-- Version 3 (1.3.0 on, TASK-053), complete and well formed, stamped forever: v2.lua after Migrate's step 3
-- (additive: the received lists' mark is on no note here).
return {
  version = 3,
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
  },
}
