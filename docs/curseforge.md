# CurseForge listing — Player Codex

> The text of CurseForge project 1837735. Paste the summary into the project's summary field and everything under “Description” into its description, with the editor set to Markdown. Checked against the 1.5.2 build; spec/tools/check_docs_spec.lua keeps the commands, languages and chat addons in line with the code.
>
> The pictures are `docs/images/*.png`, nine of them, each used once below, linked from the project's Images tab on CurseForge (media.forgecdn.net). A new picture is uploaded there and its link put in its place. Check Preview before saving: every picture must show.

## Summary (short description field)

Remember every player you meet: rate them, write a note, see it in chat, in the Group Finder and in the game's player lists.

## Description

![Player Codex](https://media.forgecdn.net/attachments/2374/101/banner-png.png)

**Player Codex** is your personal notebook on other players.

Right-click any player and choose **Codex Note**. Pick their standing (**positive**, **neutral** or **negative**) and write a few lines about them. From then on, their rating sits next to their name in chat (a small status icon, a word, or both) and shows in the Group Finder, the Who list, Recent Allies and your guild's member list too. Hover the name to read your note. New to it? A short tour shows you the way the first time you log in.

Built from the ground up for Blizzard's new addon restrictions. **No Lua errors in battlegrounds, arenas, dungeons or raids.**

![Ratings in chat, and your note when you hover a name](https://media.forgecdn.net/attachments/2374/99/chat-png.png)

### Supported game versions

- ✅ **WoW Forever** (1.60.1)
- ✅ **Retail** (12.1.5 and 12.1.7)
- ❌ **Classic** (Classic Era, Anniversary, Season of Discovery, Classic progression servers): not supported

### Features

- **Right-click from anywhere.** The Codex Note entry appears on:
  - your target and focus portraits, party and raid frames
  - player names in chat, friends, guild and communities lists, recent allies
  - the PvP scoreboard
  - the Group Finder (below)

  It is added at the end of the menu and never breaks Blizzard's own entries, so *Copy Character Name* keeps working.
- **A quick note window.** Three status icons and a multi-line note. Enter starts a new line. Up to 1000 characters. Close it with unsaved changes and it asks before discarding them.

![Right-click a player, choose Codex Note, pick a standing and write a note](https://media.forgecdn.net/attachments/2374/100/codex-note-png.png)

- **Codex Note in the Group Finder's right-click menus.**
  - **WoW Forever:** right-click a listing in the LFG browse list.
  - **Retail:** right-click a Premade Groups search result, or an applicant to your own listing.

  A solo player or an applicant gets one "Codex Note" entry ("Edit Codex Note" with the marker once noted). A group gets "Codex Note" with a submenu of names, the leader first, marked "leader", so you pick the right character. Names the game hides show as one disabled "Hidden names" entry. It works in battlegrounds too.
- **Ratings in chat.** Every noted player gets a marker in front of their name: a green check, an amber bar or a red warning sign, the rating word, or both. It shows in say, whisper, guild, party, raid, channels and online notices, and on Retail in a short /who answer the game prints in chat. Hover the name and your note appears.
- **Ratings in player lists.**
  - **Recent Allies** on both clients, and its card view on Retail: a marker in front of the name.
  - **The /who list:** on WoW Forever the Who window that `/who` opens, with the marker after the name; on Retail the Who tab, with the marker in front of the name.
  - **Your guild's member list:** the status icon alone as the marker, between the class icon and the name.

  Hover a noted player's row to read your note. Turn it off with "Show ratings in player lists".

![Ratings in the Who list on WoW Forever and on Retail](https://media.forgecdn.net/attachments/2374/95/player-lists-png.png)

- **Notes in tooltips.** Mouse over a noted player to see their standing and note in the unit tooltip.
- **How ratings look.** Show the icon, the word or both: tick "Show icon" (on by default), "Show word", or both. The words are "Good / Neutral / Bad", in green, amber and red and translated into every language, or "My own words": one word per standing, up to 12 letters. The choice applies everywhere a rating shows: chat, tooltips, your codex, the right-click entry, the Group Finder and the player lists (the guild list shows the icon alone). The three word boxes show only while "My own words" is chosen.
- **Notes in the Group Finder.**
  - **WoW Forever:** in the LFG browse list, a marker in front of a noted leader or solo player, and “+” with the marker of a noted group member. Hover a listing with a noted player for a Player Codex tooltip beside Blizzard's: who is noted, their rating and your note, raid members beyond the first ten included.
  - **Retail:** a marker after the title of a Premade Groups search result whose leader, or a member the game names, is noted, and the same list at the end of its tooltip. In your own listing, noted applicants get a marker before their name, and hovering the name shows your note.

  Turn it off with "Show notes in the Group Finder". Player Codex never hides, sorts or declines anyone.
- **A short tour.** The first time you log in, and after an update until you have taken it or skipped it, a welcome card with two example notes offers an eight-step tour with "Back" and "Next": it opens each window for you, rings what to click and lets you practise a note without saving it. Start it again any time with "Show the tour" in the settings or `/playercodex tour`.
- **What's new.** After an update, players who already have notes see once what the new version adds, after the tour when the tour shows too. Each change is explained in plain words: what is new, where to find it and how it helps you. Missed several updates? It lists them all, the newest first, and scrolls. `/playercodex news` shows it again. Neither card opens in combat, in a battleground or an arena: it waits.
- **Rate your group.** When a party member you have no note on leaves after 5 minutes together, or you remove such a player from your party in a dungeon (in the open world, say after a layer swap, a kick counts only after the same 5 minutes), a line in chat asks "Do you want to rate them?" with a [Rate] link. When you leave the party yourself, one line asks "You left your party. Do you want to rate them?", and its [Rate] opens a card with everyone who was in the party; players you already rated show their rating, so you can change it. Nothing pops up on its own: the link opens the card, for one player too, where you pick each rating and click "Save" ("Note" opens the note window). The links of your last 20 parties work; an older one says so at the top of the screen. Not in raids, battlegrounds or arenas.

![Leave a party: one line in chat, and its [Rate] opens a card with everyone who was in it](https://media.forgecdn.net/attachments/2374/97/rate-party-png.png)

- **Share your notes.** In the list of your notes, **Share…** sends the notes it shows to your party or to one player. Your party gets only an offer; each player who clicks View gets the notes by whisper, without the note about themselves. Offers come only from party members, friends and guild members. A player the receiver already has keeps their note, unless the sender rates them worse: then a page asks, one player at a time. A received list can be deleted at once. Both sides need Player Codex 1.3.0 or later.

  Before a shared list or an import saves anything, a window lists every note it brings, with "Cancel" and "Import".

![The import preview: every note that comes in, with Cancel and Import](https://media.forgecdn.net/attachments/2374/96/import-preview-png.png)

- **Settings in one scrolling column.** Options > AddOns > Player Codex: "Show ratings in chat", "Show notes in player tooltips", "Show notes in the Group Finder", "Show ratings in player lists", "Ask to rate players who leave your group", "Accept shared notes", "Show the minimap button" (click the button for all your notes, right-click it for a small menu with the settings, the tour and what's new; Player Codex is also listed in the game's Addon Compartment at the minimap's top right, and minimap button collectors take its button), how ratings look, the status, "Show the tour" and the import. The page scrolls inside the Options window when it does not fit.
- **Your whole codex at a glance.** Type `/playercodex` to search and filter all your notes, then edit or delete them.
- **Add a note by name.** In the list of your notes, click **Add note…** and type a character's full name. Player Codex checks it with /who and fills in their class, race, level and guild; if they are not online, you can still save the note.

![Your codex: search and filter every note](https://media.forgecdn.net/attachments/2374/98/codex-list-png.png)

- **Share notes with your guild, automatically (new in 1.5.0).** Turn on **Guild sync** in the settings and tick **Share with guild** on the notes your guild should see.
  - Guildmates with Guild sync on get them by themselves, and you get theirs. Nobody has to send anything, and a note reaches a guildmate even while its author is offline.
  - Guild notes stay apart from yours. Your own note decides your rating; with none, the guild's rating shows, Neutral when guildmates disagree, and tooltips list every guild note with its author.
  - A note about a member of your guild is not sent to that member, and Player Codex drops guildmates' notes about any of your characters in your guild (1.5.1). An alt outside the guild is known once it has logged in with 1.5.0 or later.
  - The note window gets two tabs when your guild wrote about that player: **My note** and **Guild notes**, which shows each guildmate's note in full, with **History…**.
  - The list of your notes gets tabs: **My notes**, **Guild notes** and **Received**. Click a player under Guild notes for the history of every change: who wrote it and who brought it to you. **Ignore** a change or a guildmate, and **Undo** it any time.

![Your guild's notes in the tooltip, under your own](images/guild-tooltip.png)
![Every change to a player's guild notes, who wrote it and who brought it](images/guild-history.png)

- **Import from other addons.** Bring your notes and ratings over from Character Notes, iWillRemember (WoW Forever only), Global Ignore List, Blacklist Warden or Personal Player Notes, after a preview that lists every note that will be imported and counts what will be skipped. The addon must be loaded (enabled in the AddOns list) during the import.
  - **Character Notes:** ratings −1, 0 and +1 become negative, neutral and positive.
  - **iWillRemember:** a rating below 0 is negative, 0 neutral, above 0 positive; notes other players shared into it are skipped.
  - **Global Ignore List:** kill-on-sight notes and ignored players with a note are negative, other notes neutral; ignored players without a note are skipped.
  - **Blacklist Warden:** every listed player is negative, with the reason and notes as the comment.
  - **Personal Player Notes:** every listed player is neutral, with the label and description as the comment.

  A player you already have keeps your note, unless the addon rates them worse: then a page asks you, one player at a time.
- **PvP-safe by design.** During PvP matches, dungeons, raids and boss encounters, Blizzard hides chat from all addons. Player Codex pauses quietly in chat, tooltips, the Group Finder and the player lists, and resumes on its own afterwards. You can still note a teammate from their portrait in the middle of a battleground.
- **Looks like it belongs.** It uses Blizzard's own windows, buttons and tooltips, so it matches the game's look in both Forever and Retail.
- **Color-blind friendly.** A rating is never color alone: each standing's icon has its own shape, and the word names it.
- **11 languages.** It follows your game client's language: English, German, French, Spanish (EU and Latin America), Brazilian Portuguese, Italian, Russian, Korean, and Simplified and Traditional Chinese.
- **Private.** Notes stay on your computer, saved account-wide and shared by all your characters on that client. Player Codex sends notes only when you share them, and only to the players you pick, or, with Guild sync on, the notes you mark Share with guild to your guild.
- **Chat addons.** It works with Blizzard's chat, ElvUI (with its chat module on), Prat and Chattynator. In Glass the ratings show, but hovering a name shows no note, because Glass gives addons no way to react to hovering.

### Commands

| Command | What it does |
|---|---|
| `/playercodex` | Open your codex (all notes, search, filters) |
| `/playercodex <name>` | Open the note for a player |
| `/playercodex debug` | Open a bug report to copy (also "Report a bug…" in the settings and the minimap button's menu) |
| `/playercodex news` | Show what's new in this version |
| `/playercodex tour` | Show the tour again |

`/charactercodex`, the command's name before 1.5.0, still works.

### Switching from Character Notes

1. Enable both **Character Notes** and **Player Codex** and log in.
2. Open **Options > AddOns > Player Codex**, choose Character Notes under "Import from" and click **Import**.
3. Check the preview and confirm. You can then disable Character Notes.

The same steps import from iWillRemember, Global Ignore List, Blacklist Warden or Personal Player Notes: choose it under "Import from" instead.

### Known limitations

- During PvP matches, dungeons, raids and boss encounters, chat ratings, hover notes, tooltip notes, Group Finder markers and the player lists' markers pause until it ends. The right-click entries, the note window and `/playercodex` keep working.
- On WoW Forever a note needs the player's full “First Surname”.
- Add note… checks a name with /who, which finds only characters online right now (on Retail probably not the other faction or realms outside your realm group). A name it cannot find can still be saved as you typed it.
- The standing buttons are picked with the mouse; they take no keyboard focus.
- Group Finder rows and the player lists show a changed setting or note on the game's next refresh of the list.
- Retail's Premade Groups may not name a group's members; such a search result reflects its leader only, and its right-click menu may name nobody before you sign up. Hovering an applicant's role icons shows no note; hover the name.
- The guild list's compact view has no room for a marker; hovering the member still shows your note.
- The import reads another addon's notes only while that addon is loaded; Character Notes' CSV export is not supported.
- WoW Forever and Retail keep separate notes.
- Sharing needs Player Codex 1.3.0 or later on both sides, and an offer reaches only players who take offers from you (party members, friends, guild members).
- Guild sync needs Player Codex 1.5.0 or later on each guildmate's side. Guild notes come from your guildmates, and Player Codex cannot prove who wrote them; the history shows who brought each change.

### Bugs and translations

Found a problem? Click **Report a bug…** in the settings or the minimap button's menu (or type `/playercodex debug`), copy the text with Ctrl+C and post it on this project page with what you were doing: it shows the last errors Player Codex caught, even from before a /reload or a login. Translations were drafted for all 11 languages, and corrections from native speakers are very welcome.
