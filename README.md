<img src="assets/source/codex-icon.png" alt="Player Codex" width="96" align="right">

# Player Codex

Remember every player you meet: rate them, write a note, see it in chat, in the Group Finder and in the game's player lists.

Right-click any player and choose **Codex Note**. Pick their standing (positive, neutral or negative) and write a few lines. From then on their rating sits next to their name in chat, as an icon, a word or both, and shows in the Group Finder, the Who list, Recent Allies and your guild's member list too; hovering the name shows your note. The first time you log in, a short tour shows you how. Built for Blizzard's addon restrictions: no Lua errors in battlegrounds, arenas, dungeons or raids.

## Supported game versions

- **WoW Forever** (1.60.1)
- **Retail** (12.1.5 and 12.1.7)
- **Classic** (Classic Era, Anniversary, Season of Discovery, Classic progression servers) is not supported.

## Features

- **Right-click from anywhere.** The Codex Note entry is added at the end of player menus: target and focus portraits, party and raid frames, names in chat, the friends, guild and community lists, recent allies and the PvP scoreboard, and the Group Finder (below). Blizzard's own entries, such as Copy Character Name, keep working.
- **Right-click in the Group Finder.** On WoW Forever, right-click a listing in the LFG browse list; on Retail, right-click a Premade Groups search result or an applicant to your own listing. A solo player or an applicant gets one "Codex Note" entry, or "Edit Codex Note" with the marker once noted. A group gets "Codex Note" with a submenu of names: the leader first, marked "leader", then the members in the listing's order, each with its marker when noted. Names the game hides show as one disabled "Hidden names" entry. The entries work in battlegrounds too, as the player menus do.
- **A quick note window.** Three standings and a note of up to 1000 characters. Enter starts a new line. Save is on the far right; closing with unsaved changes (Cancel, the close button or Esc) asks before it discards them.
- **Ratings in chat.** A green check, an amber bar or a red warning sign in front of a noted player's name, or the rating word, or both, in say, whisper, guild, party, raid, channels and online notices, and on Retail in a short /who answer the game prints in chat. Hover the name to read your note.
- **Ratings in player lists.** A noted player's marker shows in Recent Allies (on Retail also in its card view), in the /who list (on Forever the Who window that `/who` opens, on Retail the Who tab) and, as the status icon alone, in your guild's member list. Hover the row to read your note: it is added to the game's tooltip, or shown in a tooltip of Player Codex's own where the game shows none. Turn it off with "Show ratings in player lists".
- **Notes in tooltips.** Mouse over a noted player to see their standing and note.
- **How ratings look.** Show the icon, the word or both: "Show icon" (on by default) and "Show word". The words are "Good / Neutral / Bad", in green, amber and red and translated into every language, or "My own words": one word per standing, up to 12 letters. The choice applies everywhere a rating shows: chat, both tooltips, the codex list, the right-click entry, the Group Finder and the player lists (the guild list shows the icon alone).
- **Group Finder.** On WoW Forever, the LFG browse list shows a marker in front of a noted leader or solo player, and “+” with the marker of a noted member of the group. Hovering a listing with a noted player adds a Player Codex tooltip beside Blizzard's: each noted player (up to five, members of a raid beyond the ten Blizzard lists included), their rating and your note. On Retail, a Premade Groups search result shows a marker after the group's title when its leader, or a member the game names, is noted, and its tooltip ends with the same list. In your own listing, a noted applicant gets a marker in front of the name, and hovering the name adds your note. Player Codex only shows: it never hides, sorts or declines anyone.
- **Rate your group.** When a party member you have no note on leaves after you have been grouped for 5 minutes, or when you remove such a player from your party in a dungeon (a kick vote counts once they are gone; in the open world, say after a layer swap, a kick counts only after the same 5 minutes), a line from Player Codex in chat asks "Thrall left your party. Do you want to rate them?" and ends in a [Rate] link. Nothing pops up on its own. Click [Rate]: a card lists that player, then the others who left in the last hour: pick a standing for each, then "Save" ("Note" opens the note window, "Cancel" keeps nothing). When you leave a party yourself, one line asks "You left your party. Do you want to rate them?" instead, and its [Rate] opens the card with everyone who was in it, sorted by name, the players you rated showing their rating. The links of your last 20 parties work; an older one says so at the top of the screen. Not in raids, battlegrounds or arenas, and at most one line per player an hour. Turn it off with "Ask to rate players who leave your group".
- **Share your notes.** In the list of your notes, **Share…** (next to Options) sends the notes the list shows, your search and filters applied, 500 at most, to your party or to one player ("A player…"). The party gets only an offer; each player who clicks **View** gets the notes by whisper, without the note about themselves. Offers come only from party members, friends and guild members you don't ignore: "Mirelle shares 37 notes with you." with View and Decline, then the import preview. A player you already have keeps your note, unless the sender rates them worse: then a page asks you, one player at a time, whether to take their rating and, apart from it, their note. Received notes become your own: you can share them on. Under the search box, a dropdown picks a received list ("Mirelle, 9 Dec: 30 notes") and **Delete these** deletes its notes at once; a note you change is yours and stays. Both sides need Player Codex 1.3.0 or later. Turn receiving off with "Accept shared notes".
- **Your whole codex.** `/playercodex` lists every note, newest first, with search and standing filters. With Guild sync on, or once other players shared notes with you, tabs under the list split it: **My notes**, **Guild notes** and **Received**.
- **Share with your guild (1.5.0).** Turn on **Guild sync** in the settings, then tick **Share with guild** under a note (or, in the list, Share…, **Your guild** for every note shown). Guildmates with Guild sync on get your shared notes by themselves, and you get theirs: a change reaches everyone online within seconds, and the others later through any member who has it, even while you are offline. Guild notes stay apart from yours: your own note always decides your rating; with none, the guild's shows, Neutral when guildmates disagree, and tooltips list the guild's notes under yours. A note about a guild member is not sent to that member, and Player Codex drops guildmates' notes about any of your characters in your guild (1.5.1: it asks the game which members are yours); an alt outside the guild is known once it has logged in with 1.5.0 or later. Right-click a player for the note window: while your guild has notes about them, its tabs **My note** and **Guild notes** show each guildmate's note in full, with **History…**. Click a player under **Guild notes** for the history of every change, who wrote it and who brought it; **Ignore** a change or everything from a guildmate, and **Undo** it there or in the settings. Turning Guild sync off withdraws your notes and removes the guild's from your computer. Guild notes come from your guildmates; Player Codex cannot prove who wrote them.
- **Add a note by name (1.4.0).** In the list of your notes, **Add note…** opens the note window with a name field: type the character's full name (Forever “First Surname”, Retail “Name-Realm”, or “Name” for your own realm). **Check**, or Enter, asks the server with /who: a character online now shows their level, race, class and guild. **Save** checks first unless Check found the name, and keeps those details. When /who finds no one or the server gives no answer within 5 seconds, a question offers **Save anyway** (the name as you typed it), **Check again** and **Cancel**. A name you already have a note on opens that note instead. While Blizzard restricts addons there is no /who and the name is saved as typed. Nothing is printed to chat.
- **A short tour.** The first time you log in, and after an update until you have taken it or skipped it, a welcome card shows two example notes and offers a tour of eight steps. Each step is a card with "Back" and "Next" and a gold ring round what it is about, and the tour opens each window for you: an example right-click menu, a practice note (nothing is saved), the list of your notes and the settings. It shows once; start it again with "Show the tour" in the settings or `/playercodex tour`.
- **What's new.** After an update, a card tells you once what the new version adds, if you already have notes (after the tour, when the tour shows too). Each change is explained in full: what is new, where to find it and how it helps you. Missed several updates? The card lists them all, the newest first, and scrolls. `/playercodex news` shows it again. Neither card opens in combat, in a battleground or an arena, or while Blizzard restricts addons: it waits.
- **Import from other addons.** Bring your notes and ratings over from Character Notes, iWillRemember (WoW Forever only), Global Ignore List, Blacklist Warden or Personal Player Notes: choose the addon under "Import from" in the settings, then "Import", and check the preview before anything changes: a window lists every note that will be imported under the counts, with Cancel and Import. The addon must be loaded (enabled in the AddOns list) during the import. How ratings map: Character Notes' −1, 0 and +1 become negative, neutral and positive, and so do iWillRemember's ratings below 0, 0 and above 0; Global Ignore List's kill-on-sight notes and ignored players with a note are negative, its other notes neutral; Blacklist Warden's players are negative; Personal Player Notes' are neutral. A player you already have keeps your note, unless the addon rates them worse: then a page asks you, one player at a time, whether to take its rating and, apart from it, its note. Notes other players shared into iWillRemember, and ignored players without a note, are skipped.
- **Safe in PvP.** While Blizzard hides chat from addons (PvP matches, dungeons, raids, boss encounters), Player Codex pauses in chat, tooltips, the Group Finder and the player lists, and resumes on its own. You can still note a teammate from their portrait in the middle of a battleground.
- **Looks like the game.** Blizzard's own windows, buttons and tooltips, so it matches Forever and Retail alike.
- **Color-blind friendly.** A rating is never color alone: each standing's icon has its own shape, and the word names it.
- **11 languages:** English, German, French, Spanish (EU and Latin America), Brazilian Portuguese, Italian, Russian, Korean, and Simplified and Traditional Chinese, all the languages of the WoW client. It follows your game client's language. The translations were drafted with Blizzard's own terms; corrections from native speakers are welcome (the terms are listed in `docs/localization/glossary.md` of the source).
- **Private.** Notes stay on your computer, account-wide, shared by all your characters on that client. Player Codex sends notes only when you share them, and only to the players you pick, or, with Guild sync on, the notes you mark Share with guild to your guild.

## Install

- **CurseForge app:** search for Player Codex and install it for WoW Forever or Retail.
- **By hand:** download the zip from CurseForge and unpack it into `Interface/AddOns/` of your `_forever_` or `_retail_` folder, so that `Interface/AddOns/PlayerCodex/PlayerCodex_Mainline.toc` exists. Restart the game or type `/reload`.

## Commands

| Command | What it does |
|---|---|
| `/playercodex` | Open your codex: every note, with search and filters |
| `/playercodex <name>` | Open your note on that character. Forever: “First Surname”; Retail: “Name-Realm”, or “Name” for your own realm |
| `/playercodex debug` | Open a bug report to copy (also "Report a bug…" in the settings and the minimap button's menu) |
| `/playercodex news` | Show what's new in this version |
| `/playercodex tour` | Show the tour again |

`/charactercodex`, the command's name before 1.5.0, still works the same way.

## Settings

Options, AddOns, Player Codex:

- **Show ratings in chat**: on by default.
- **Show notes in player tooltips**: on by default.
- **Show notes in the Group Finder**: on by default.
- **Show ratings in player lists**: on by default.
- **Ask to rate players who leave your group**: on by default. The line in chat when a party member leaves after 5 minutes together or you remove them in a dungeon; off, no line, and what it remembered of your group is forgotten.
- **Accept shared notes**: on by default. Offers of notes from party members, friends and guild members; off, every offer is dropped unseen.
- **Guild sync**: off by default. Shares the notes you mark Share with guild with guildmates who use Player Codex, and shows theirs; its tooltip says when you are not in a guild. Off again, your notes are withdrawn from the guild and the guild's notes leave your computer. Members and changes you ignored are listed under the column, each with a button to take it back.
- **Show the minimap button**: on by default. Click the button for all your notes, right-click it for a small menu (All your notes, Settings, Show the tour, What's new, Hide the minimap button), drag it round the minimap. Addons that gather minimap buttons into a bar take it too. Player Codex is also listed, button or not, in the game's Addon Compartment, the small button with a number at the minimap's top right, under the calendar: click the entry for all your notes, right-click it for the same menu, which offers Show the minimap button while the button is hidden.
- **Show icon**: on by default.
- **Show word**: off by default. With the word on, choose "Good / Neutral / Bad" or "My own words", up to 12 letters each; the three word boxes show only while "My own words" is chosen. At least one of icon or word stays on.
- **Import**: choose the addon under "Import from" (the other addon must be enabled in the AddOns list during the import), then import. You see how many notes will be imported and skipped, and why, before anything changes.

The page is one column; it scrolls inside the Options window when it does not fit. It also shows whether Player Codex is active or paused, how many notes you have, and the "Show the tour" button, which starts the tour again.

## Chat addons

- **Blizzard chat:** ratings, and hovering a name shows your note.
- **ElvUI** (with its chat module on): ratings, through ElvUI's own chat hook, before the name's brackets, and hovering a name shows your note.
- **Prat:** ratings, through Prat's own chat hook, and hovering a name shows your note.
- **Chattynator:** ratings, and hovering a name shows your note.
- **Glass:** ratings show, but hovering a name shows no note, because Glass gives addons no way to react to hovering.

Other chat addons are not supported.

## Known limitations

- During PvP matches, dungeons, raids and boss encounters chat ratings, hover notes, tooltip notes, Group Finder markers and the player lists' markers pause until it ends: Blizzard hides chat and unit details from addons there. The right-click entries, the note window and `/playercodex` keep working.
- In a match Blizzard may hide a player's name. The menu entry is then disabled and says why.
- On WoW Forever a note needs the full “First Surname”. Where a menu gives only a first name, the entry is disabled.
- Lines already in chat keep their old rating when you change a note or how ratings look; new lines show the change. Group Finder rows and the player lists show it on the game's next refresh of the list.
- Retail's Premade Groups may not name a group's members; such a search result reflects its leader only, and its right-click menu may name nobody before you sign up.
- The guild list's compact view has no room for a marker, nor does a roster row without a class icon; hovering the member still shows your note. In Recent Allies a long name with a long class can leave no room either.
- On Retail, hovering an applicant's role icons shows Blizzard's tooltip only; hover the applicant's name for your note.
- The standing buttons are picked with the mouse; they take no keyboard focus.
- With Chattynator's level or class-colour name options on, a noted name may lose its level or colour.
- Import reads another addon's notes only while that addon is loaded in the same session; Character Notes' CSV export is not supported.
- WoW Forever and Retail keep separate notes: each client saves its own.

## Bug reports

Open an issue in this repository and choose **Bug report**; translation fixes and feature ideas have forms of their own. Include the text of **Report a bug…** (in the settings, in the minimap button's menu, or `/playercodex debug`): the window shows it selected, so Ctrl+C (Cmd+C on a Mac) copies it. It lists the version, the client, Blizzard's active restrictions and the last 20 errors Player Codex caught, with their dates and versions, kept across /reload and logins.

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
- Releases: put the version in the TOC's `## Version:` (`spec/helpers/toc.lua` and `spec/sanity_spec.lua` pin it too); add the release's News entry to `PlayerCodex/Core/News.lua` (the version, its items, and their locale keys in all 11 locales) for the What's new card, which every release shows once in game; add a `## <version>, <date>` section first in [CHANGELOG.md](CHANGELOG.md) (`## <version> (beta), <date>` for a pre-release); then push the tag `v<version>`. The release workflow checks, tests, builds, keeps the zip as the tag's GitHub release on this repository (a pre-release unless `CF_RELEASE_TYPE` is `release`) and uploads it to CurseForge as the release type set in the repository variable `CF_RELEASE_TYPE` (`release` since 1.0.0; `beta` for a pre-release). Run the workflow by hand with `upload_tag` set to a released tag to upload that release's zip to CurseForge again, without a build.

## License

GPL-3.0, see [LICENSE](LICENSE).
