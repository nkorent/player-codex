# CurseForge listing — Player Codex

> The text of CurseForge project 1837735. Paste the summary into the project's summary field and everything under “Description” into its description. Checked against the 0.2.1 build; spec/tools/check_docs_spec.lua keeps the commands, languages and chat addons in line with the code.

## Summary (short description field)

Remember every player you meet: rate them, write a note, see it in chat and in the Group Finder.

## Description

**Player Codex** is your personal notebook on other players.

Right-click any player and choose **Codex Note**. Pick their standing (**positive**, **neutral** or **negative**) and write a few lines about them. From then on, their rating sits next to their name in chat (a small status icon, a word, or both) and shows in the Group Finder too. Hover the name to read your note.

Built from the ground up for Blizzard's new addon restrictions. **No Lua errors in battlegrounds, arenas, dungeons or raids.**

### Supported game versions

- ✅ **WoW Forever** (1.60.1)
- ✅ **Retail** (12.1.5 and 12.1.7)
- ❌ **Classic** (Classic Era, Anniversary, Season of Discovery, Classic progression servers): not supported

### Features

- **Right-click from anywhere.** The Codex Note entry appears on:
  - your target and focus portraits, party and raid frames
  - player names in chat, friends, guild and communities lists, recent allies
  - the PvP scoreboard

  It is added at the end of the menu and never breaks Blizzard's own entries, so *Copy Character Name* keeps working.
- **A quick note window.** Three status icons and a multi-line note. Enter starts a new line. Up to 1000 characters.
- **Ratings in chat.** Every noted player gets a marker in front of their name: a green check, an amber bar or a red warning sign, the rating word, or both. It shows in say, whisper, guild, party, raid, channels, /who results and online notices. Hover the name and your note appears.
- **Notes in tooltips.** Mouse over a noted player to see their standing and note in the unit tooltip.
- **How ratings look.** Show the icon, the word or both: tick "Show icon" (on by default), "Show word", or both. The words are "Good / Neutral / Bad", in green, amber and red and translated into every language, or "My own words": one word per standing, up to 12 letters. The choice applies everywhere a rating shows: chat, tooltips, your codex, the right-click entry and the Group Finder.
- **Notes in the Group Finder.**
  - **WoW Forever:** in the LFG browse list, a marker in front of a noted leader or solo player, and “+” with the marker of a noted group member. Hover a listing with a noted player for a Player Codex tooltip beside Blizzard's: who is noted, their rating and your note, raid members beyond the first ten included.
  - **Retail:** a marker after the title of a Premade Groups search result whose leader, or a member the game names, is noted, and the same list at the end of its tooltip. In your own listing, noted applicants get a marker before their name, and hovering the name shows your note.

  Turn it off with "Show notes in the Group Finder". Player Codex never hides, sorts or declines anyone.
- **Settings in one scrolling column.** Options → AddOns → Player Codex: "Show ratings in chat", "Show notes in player tooltips", "Show notes in the Group Finder", how ratings look, the status and the import. The page scrolls inside the Options window when it does not fit.
- **Your whole codex at a glance.** Type `/charactercodex` to search and filter all your notes, then edit or delete them.
- **Import from Character Notes.** Your existing notes and ratings come over after a preview. Notes you already wrote in Player Codex are never overwritten.
- **PvP-safe by design.** During PvP matches, dungeons, raids and boss encounters, Blizzard hides chat from all addons. Player Codex pauses quietly in chat, tooltips and the Group Finder, and resumes on its own afterwards. You can still note a teammate from their portrait in the middle of a battleground.
- **Looks like it belongs.** It uses Blizzard's own windows, buttons and tooltips, so it matches the game's look in both Forever and Retail.
- **Color-blind friendly.** A rating is never color alone: each standing's icon has its own shape, and the word names it.
- **11 languages.** It follows your game client's language: English, German, French, Spanish (EU and Latin America), Brazilian Portuguese, Italian, Russian, Korean, and Simplified and Traditional Chinese.
- **Private.** Notes are saved account-wide on your own PC, shared by all your characters on that client. Nothing is ever sent to chat or to other players.
- **Chat addons.** It works with Blizzard's chat, ElvUI (with its chat module on), Prat and Chattynator. In Glass the ratings show, but hovering a name shows no note, because Glass gives addons no way to react to hovering.

### Commands

| Command | What it does |
|---|---|
| `/charactercodex` | Open your codex (all notes, search, filters) |
| `/charactercodex <name>` | Open the note for a player |
| `/charactercodex debug` | Show the addon's status, for bug reports |

### Switching from Character Notes

1. Enable both **Character Notes** and **Player Codex** and log in.
2. Open **Options → AddOns → Player Codex** and click **Import from Character Notes**.
3. Check the preview and confirm. You can then disable Character Notes.

### Known limitations

- During PvP matches, dungeons, raids and boss encounters, chat ratings, hover notes, tooltip notes and Group Finder markers pause until it ends. The right-click entry, the note window and `/charactercodex` keep working.
- On WoW Forever a note needs the player's full “First Surname”.
- The standing buttons are picked with the mouse; they take no keyboard focus.
- Group Finder rows show a changed setting or note on the game's next refresh of the list.
- Retail's Premade Groups may not name a group's members; such a search result reflects its leader only. Hovering an applicant's role icons shows no note; hover the name.
- WoW Forever and Retail keep separate notes.

### Bugs and translations

Found a problem? Post it on this project page with the output of `/charactercodex debug`. Translations were drafted for all 11 languages, and corrections from native speakers are very welcome.
