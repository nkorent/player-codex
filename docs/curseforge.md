# CurseForge listing — Player Codex

> The text of CurseForge project 1837735. Paste the summary into the project's summary field and everything under “Description” into its description. Checked against the 0.1.0 build; spec/tools/check_docs_spec.lua keeps the commands, languages and chat addons in line with the code.

## Summary (short description field)

Remember every player you meet: rate them, write a note, see it next to their name in chat.

## Description

**Player Codex** is your personal notebook on other players.

Right-click any player and choose **Codex Note**. Pick their standing (**positive**, **neutral** or **negative**) and write a few lines about them. From then on, a small status icon sits next to their name in chat. Hover the name to read your note.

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
- **Status icons in chat.** Every noted player gets an icon in front of their name: a green check, an amber bar or a red warning sign. It shows in say, whisper, guild, party, raid, channels, /who results and online notices. Hover the name and your note appears.
- **Notes in tooltips.** Mouse over a noted player to see their standing and note in the unit tooltip.
- **Your whole codex at a glance.** Type `/charactercodex` to search and filter all your notes, then edit or delete them.
- **Import from Character Notes.** Your existing notes and ratings come over after a preview. Notes you already wrote in Player Codex are never overwritten.
- **PvP-safe by design.** During PvP matches, dungeons, raids and boss encounters, Blizzard hides chat from all addons. Player Codex pauses quietly and resumes on its own afterwards. You can still note a teammate from their portrait in the middle of a battleground.
- **Looks like it belongs.** It uses Blizzard's own windows, buttons and tooltips, so it matches the game's look in both Forever and Retail.
- **Color-blind friendly.** Every standing has its own shape as well as its own color.
- **11 languages.** It follows your game client's language: English, German, French, Spanish (EU and Latin America), Brazilian Portuguese, Italian, Russian, Korean, and Simplified and Traditional Chinese.
- **Private.** Notes are saved account-wide on your own PC, shared by all your characters on that client. Nothing is ever sent to chat or to other players.
- **Chat addons.** It works with Blizzard's chat, ElvUI (with its chat module on), Prat and Chattynator. In Glass the status icons show, but hovering a name shows no note, because Glass gives addons no way to react to hovering.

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

- During PvP matches, dungeons, raids and boss encounters, chat icons, hover notes and tooltip notes pause until it ends. The right-click entry, the note window and `/charactercodex` keep working.
- On WoW Forever a note needs the player's full “First Surname”.
- The standing buttons are picked with the mouse; they take no keyboard focus.
- WoW Forever and Retail keep separate notes.

### Bugs and translations

Found a problem? Post it on this project page with the output of `/charactercodex debug`. Translations were drafted for all 11 languages, and corrections from native speakers are very welcome.
