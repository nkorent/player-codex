# Blizzard facts

`facts.lua` records the few client values the fakes must match, so no spec restates a
value the fake defines:
- the `AddOnRestrictionType` and `AddOnRestrictionState` enum values, and three
  `TooltipDataType` values;
- the project constants (`WOW_PROJECT_MAINLINE`, `WOW_PROJECT_CLASSIC`,
  `WOW_PROJECT_CAMELOT`, Plunderstorm's and the Classic flavors' ids);
- each client's build (`GetBuildInfo`'s version, build and interface): Forever, live
  Retail and the Retail PTR;
- presence flags: which client has `RegionalUniqueNamesEnabled` and
  `GetNormalizedRealmName`.
- `SECONDS_PER_DAY` (`Blizzard_SharedXML/TimeUtil.lua:8`), the day the client counts
  "last online" with and `Format.RelativeDate` counts elapsed days with.

Two behaviours of `GetNormalizedRealmName` (nil before PLAYER_LOGIN, spaces, hyphens and
periods stripped) are C-side, so the UI source cannot confirm them: `facts.lua` lists them as
UNVERIFIED, an in-game checklist item (TASK-021), and the fake in `spec/helpers/apis.lua`
follows that research until a live client confirms or corrects it.

It holds numbers, version strings and presence flags only, each with a comment naming
its source: a file of Gethe/wow-ui-source under `Interface/AddOns/`
(`Blizzard_APIDocumentationGenerated/`, `Blizzard_ProjectConstants/`,
`Blizzard_FrameXMLBase/`, `Blizzard_SharedXML/`) or the source's `version.txt`, its line and the client build
checked (Forever 1.60.1.71139; live 12.1.5.70961 and PTR 12.1.7.71087 where marked).
The repository is GPL and may be public, so it contains no copy of a Blizzard file: do
not add one. To check or extend a fact, read the file in Gethe/wow-ui-source or in the
client's extracted UI source and update the value, line and build in `facts.lua`.

`spec/harness/ui_spec.lua` loads `facts.lua` with `dofile` and compares the fakes with
it (enums, client profiles); `spec/addon/client_spec.lua` uses it for the project ids.
