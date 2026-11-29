-- CharacterNotesDB on Retail 12.1.5 once Character Notes has loaded (Talryn/CharacterNotes
-- 9d5af32 NotesDB.lua, CharacterNotes.lua; AceDB-3.0 minor 40): buckets are GetRealmName(), names are
-- "Name" (same realm) or "Name-Realm" (realm without spaces, RealmData case), visited buckets
-- carry removedSpacesFromRealm and the pre-5.4 oldNotes / oldRatings backups (never imported),
-- a bucket not visited since 5.4 keeps "Name - Realm", and a bucket where only /setrating was
-- used has no notes table (AceDB drops the empty one at logout). Expected (import_spec FX2):
-- found 10, 7 to import, 2 duplicates, 1 invalid.
return {
  profileKeys = { ["Nino - Kazzak"] = "Default", ["Mara - Argent Dawn"] = "Default" },
  profiles = { Default = { minimap = { hide = false } } },
  global = { data = {} },
  realm = {
    Kazzak = {
      removedSpacesFromRealm = true,
      notes = {
        Thrall = "Same-realm tank. Calm on progression.", -- realm-less: Kazzak (IMP-013)
        ["Thrall-Kazzak"] = "Typed with the realm.", -- the same character: duplicate
        ["Garrosh-Draenor"] = "Cross-realm, leaves after one wipe.",
        ["Jaina-ArgentDawn"] = "Portals.", -- "Argent Dawn" sorts first: a duplicate here
      },
      ratings = {
        Thrall = 1,
        ["Garrosh-Draenor"] = -1,
        ["Jaina-ArgentDawn"] = 0.5, -- no rating Player Codex knows: the note is neutral
        Valeera = 0, -- a rating without a note
        Uther = -0.5, -- neither a known rating nor a note: invalid
      },
      oldNotes = { ["Thrall - Kazzak"] = "pre-5.4 backup" },
      oldRatings = { ["Thrall - Kazzak"] = 1 },
    },
    ["Argent Dawn"] = {
      removedSpacesFromRealm = true,
      notes = { Anduin = "Guild healer.", Jaina = "Seen again in Dalaran." },
      ratings = { Anduin = 1, Jaina = -1 },
    },
    ["Aman'Thul"] = {
      notes = { ["Rexxar - Aman'Thul"] = "Never migrated: not visited since 5.4." },
    },
    ["Twisting Nether"] = {
      removedSpacesFromRealm = true,
      ratings = { Illidan = -1 }, -- a rating alone, in a bucket with no notes table
    },
  },
}
