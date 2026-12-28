# Store fixtures

One `PlayerCodexDB` per file, as the client would hand it back from
`WTF/Account/<account>/SavedVariables/PlayerCodex.lua` (TASK-005, DR-007). Each file
`return`s a new table every time it is run (`dofile`), so a spec may change it freely.

| File | What it is |
| --- | --- |
| `v0.lua` | unversioned (before the schema had a version): notes, part of the settings, no stamp |
| `v1.lua` | version 1 (0.1.0 to 1.0.0), complete and well formed, stamped `forever`; Migrate's step 2 makes it `v2.lua` |
| `v2.lua` | version 2 (1.0.1 to 1.2.1, TASK-046): `v1.lua` after step 2 (introSeen false once); Migrate's step 3 makes it `v3.lua` |
| `v3.lua` | version 3 (1.3.0 to 1.4.x, TASK-053): `v2.lua` after step 3 (additive: the received lists' mark); Migrate's step 4 makes it `v4.lua` |
| `v4.lua` | version 4 (1.5.0 on, TASK-058): `v3.lua` after step 4 (additive: the guild sync's sections, empty, and guildSync off); Migrate leaves it as it is |
| `malformed.lua` | version 1 with one fault per note (DATA-011) and entries that are not notes |
| `newer.lua` | version 99, written by a later Player Codex, with fields this version does not know |
| `corrupt.lua` | version 1 whose top-level fields have the wrong types |

A later schema version adds `v<n>.lua` (the last shape before it) and a spec that
migrates it, and leaves the older files in place (DATA-010).

`malformed.lua` holds NaN: never `assert.same` it before Migrate (NaN is not equal to
itself).
