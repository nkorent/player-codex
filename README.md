<img src="assets/source/codex-icon.png" alt="Player Codex" width="96" align="right">

# Player Codex

Remember every player you meet: rate them, write a note, see it in chat and in the Group Finder.

Right-click any player and choose **Codex Note**. Pick their standing (positive, neutral or negative) and write a few lines. From then on their rating sits next to their name in chat, as an icon, a word or both, and shows in the Group Finder too; hovering the name shows your note. Built for Blizzard's addon restrictions: no Lua errors in battlegrounds, arenas, dungeons or raids.

## Supported game versions

- **WoW Forever** (1.60.1)
- **Retail** (12.1.5 and 12.1.7)
- **Classic** (Classic Era, Anniversary, Season of Discovery, Classic progression servers) is not supported.

## Features

- **Right-click from anywhere.** The Codex Note entry is added at the end of player menus: target and focus portraits, party and raid frames, names in chat, the friends, guild and community lists, recent allies and the PvP scoreboard. Blizzard's own entries, such as Copy Character Name, keep working.
- **A quick note window.** Three standings and a note of up to 1000 characters. Enter starts a new line.
- **Ratings in chat.** A green check, an amber bar or a red warning sign in front of a noted player's name, or the rating word, or both, in say, whisper, guild, party, raid, channels, /who results and online notices. Hover the name to read your note.
- **Notes in tooltips.** Mouse over a noted player to see their standing and note.
- **How ratings look.** Show the icon, the word or both: "Show icon" (on by default) and "Show word". The words are "Good / Neutral / Bad", in green, amber and red and translated into every language, or "My own words": one word per standing, up to 12 letters. The choice applies everywhere a rating shows: chat, both tooltips, the codex list, the right-click entry and the Group Finder.
- **Group Finder.** On WoW Forever, the LFG browse list shows a marker in front of a noted leader or solo player, and “+” with the marker of a noted member of the group. Hovering a listing with a noted player adds a Player Codex tooltip beside Blizzard's: each noted player (up to five, members of a raid beyond the ten Blizzard lists included), their rating and your note. On Retail, a Premade Groups search result shows a marker after the group's title when its leader, or a member the game names, is noted, and its tooltip ends with the same list. In your own listing, a noted applicant gets a marker in front of the name, and hovering the name adds your note. Player Codex only shows: it never hides, sorts or declines anyone.
- **Your whole codex.** `/charactercodex` lists every note, newest first, with search and standing filters.
- **Import from Character Notes.** Your notes and ratings come over after a preview. Notes you already wrote in Player Codex are never overwritten.
- **Safe in PvP.** While Blizzard hides chat from addons (PvP matches, dungeons, raids, boss encounters), Player Codex pauses in chat, tooltips and the Group Finder, and resumes on its own. You can still note a teammate from their portrait in the middle of a battleground.
- **Looks like the game.** Blizzard's own windows, buttons and tooltips, so it matches Forever and Retail alike.
- **Color-blind friendly.** A rating is never color alone: each standing's icon has its own shape, and the word names it.
- **11 languages:** English, German, French, Spanish (EU and Latin America), Brazilian Portuguese, Italian, Russian, Korean, and Simplified and Traditional Chinese, all the languages of the WoW client. It follows your game client's language. The translations were drafted with Blizzard's own terms; corrections from native speakers are welcome (the terms are listed in `docs/localization/glossary.md` of the source).
- **Private.** Notes stay on your computer, account-wide, shared by all your characters on that client. Nothing is ever sent to chat or to other players.

## Install

- **CurseForge app:** search for Player Codex and install it for WoW Forever or Retail. The first releases are betas: set this addon's release type to Beta.
- **By hand:** download the zip from CurseForge and unpack it into `Interface/AddOns/` of your `_forever_` or `_retail_` folder, so that `Interface/AddOns/PlayerCodex/PlayerCodex_Mainline.toc` exists. Restart the game or type `/reload`.

## Commands

| Command | What it does |
|---|---|
| `/charactercodex` | Open your codex: every note, with search and filters |
| `/charactercodex <name>` | Open your note on that character. Forever: “First Surname”; Retail: “Name-Realm”, or “Name” for your own realm |
| `/charactercodex debug` | Print the addon's state, for a bug report |

## Settings

Options, AddOns, Player Codex:

- **Show ratings in chat**: on by default.
- **Show notes in player tooltips**: on by default.
- **Show notes in the Group Finder**: on by default.
- **Show icon**: on by default.
- **Show word**: off by default. With the word on, choose "Good / Neutral / Bad" or "My own words", up to 12 letters each. At least one of icon or word stays on.
- **Import from Character Notes**: enable Character Notes in the AddOns list, type `/reload`, then import. You see how many notes will be imported and skipped before anything changes.

The page is one column; it scrolls inside the Options window when it does not fit. It also shows whether Player Codex is active or paused, and how many notes you have.

## Chat addons

- **Blizzard chat:** ratings, and hovering a name shows your note.
- **ElvUI** (with its chat module on): ratings, through ElvUI's own chat hook, before the name's brackets, and hovering a name shows your note.
- **Prat:** ratings, through Prat's own chat hook, and hovering a name shows your note.
- **Chattynator:** ratings, and hovering a name shows your note.
- **Glass:** ratings show, but hovering a name shows no note, because Glass gives addons no way to react to hovering.

Other chat addons are not supported.

## Known limitations

- During PvP matches, dungeons, raids and boss encounters chat ratings, hover notes, tooltip notes and Group Finder markers pause until it ends: Blizzard hides chat and unit details from addons there. The right-click entry, the note window and `/charactercodex` keep working.
- In a match Blizzard may hide a player's name. The menu entry is then disabled and says why.
- On WoW Forever a note needs the full “First Surname”. Where a menu gives only a first name, the entry is disabled.
- Lines already in chat keep their old rating when you change a note or how ratings look; new lines show the change. Group Finder rows show it on the game's next refresh of the list.
- Retail's Premade Groups may not name a group's members; such a search result reflects its leader only.
- On Retail, hovering an applicant's role icons shows Blizzard's tooltip only; hover the applicant's name for your note.
- The standing buttons are picked with the mouse; they take no keyboard focus.
- With Chattynator's level or class-colour name options on, a noted name may lose its level or colour.
- Import reads Character Notes while it is loaded in the same session; its CSV export is not supported.
- WoW Forever and Retail keep separate notes: each client saves its own.

## Bug reports

Include the output of `/charactercodex debug`. It lists the client, Blizzard's active restrictions and the last errors Player Codex caught.

## Development

The addon needs nothing but the game. To work on it you need LuaJIT, LuaRocks for Lua 5.1 and busted (`luarocks --lua-version=5.1 install busted 2.3.0-1`).

| Task | Command |
|---|---|
| Syntax check | `tools/check-lua-syntax.sh PlayerCodex` |
| Tests (fake WoW client, typed secret values) | `busted` |
| Mutation gate (every catalog mutant must be killed) | `tools/mutate.sh --catalog spec/mutants.lua` |
| Locale keys used by the code | `luajit tools/locale-keys.lua` |
| Docs and checklist check | `luajit tools/check-docs.lua` |
| Release zip in `dist/` | `tools/build.sh` |
| Copy into your game folders | `tools/deploy.sh PlayerCodex` |

- [DESIGN.md](DESIGN.md) is the visual system; [spec/MUTATION_LOG.md](spec/MUTATION_LOG.md) records the mutation results; [docs/testing/in-game-checklist.md](docs/testing/in-game-checklist.md) is what is tested by hand in game.
- Releases: put the version in the TOC's `## Version:` (`spec/helpers/toc.lua` and `spec/sanity_spec.lua` pin it too) and a `## <version>` section in [CHANGELOG.md](CHANGELOG.md), then push the tag `v<version>`. The release workflow checks, tests, builds and uploads the beta to CurseForge.

## License

GPL-3.0, see [LICENSE](LICENSE).
