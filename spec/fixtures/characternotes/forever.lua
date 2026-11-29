-- CharacterNotesDB on Forever 1.60.1 once Character Notes has loaded (Talryn/CharacterNotes
-- 9d5af32 NotesDB.lua, CharacterNotes.lua; AceDB-3.0 minor 40): buckets are AceDB's ruleset keys, names
-- are kept as given ("First Surname" from units, a typed one-word "First-Surname" or "First"),
-- ratings -1/0/1 or any number in -1..1 from /setrating, no removedSpacesFromRealm, and a
-- bucket saved without ratings has no ratings table (Hardcore), and one saved with only a
-- rating has no notes table (PvP). Expected (import_spec FX1): found 10, 7 to import,
-- 2 duplicates, 1 invalid.
return {
  profileKeys = { ["Nino Brightwater"] = "Default", ["Mara Quickstep"] = "Default" },
  profiles = { Default = { minimap = { hide = false }, multilineNotes = true } },
  global = { data = {} },
  realm = {
    PvE = {
      notes = {
        ["Thrall Doomhammer"] = "Tanked Ragefire for us. Patient with new players.",
        ["thrall doomhammer"] = "typed by hand", -- a case variant: duplicate
        ["Jaina-Proudmoore"] = "Sells portals in Ironforge.\nReplies fast.",
        ["Garrosh Hellscream"] = "Ninja-looted the Felheart helm.",
        ["Ysolde"] = "Sells portals", -- /setnote Ysolde Sells portals: no surname
      },
      ratings = {
        ["Thrall Doomhammer"] = 1,
        ["Jaina-Proudmoore"] = 1,
        ["Garrosh Hellscream"] = -1,
        ["Rexxar Misha"] = 0, -- a rating without a note
        ["Valeera Sanguinar"] = 0.5, -- /setrating %t 0.5, and no note: nothing to import
      },
    },
    Hardcore = {
      notes = {
        ["Thrall Doomhammer"] = "Also levels on Hardcore.", -- "Hardcore" sorts first: this one wins
        ["Anduin Wrynn"] = "Healer, solid.",
      },
    },
    PvP = {
      ratings = { ["Illidan Stormrage"] = -1 }, -- /setrating %t -1 alone: no notes table
    },
  },
}
