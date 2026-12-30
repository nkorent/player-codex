# Changelog

## 1.5.2, 2026-12-30

No more [Rate] for a player you removed after a layer swap. For WoW Forever 1.60.1 and Retail 12.1.5 and 12.1.7.

**Upgrading from 1.5.1:** nothing to do. Your notes and settings carry over. At your first login the What's new card shows this change once.

### Fixed

- **Removing a player in the open world.**
  - Before: when you removed someone from your party, you were asked to rate them at once, however short their stay: also a player you invited for a layer swap and removed a minute later.
  - Now: a removal asks at once only in a dungeon or another instance, where a kick vote has a reason. In the open world a removed player is asked about like anyone who leaves: only after 5 minutes in your party.
- **A party member who did not leave.**
  - Before: when the game briefly showed no name for a party member (after they joined, or after a layer change), or hid the party's names, Player Codex could take the players for gone and ask you to rate someone still in your party.
  - Now: it waits until the names are back, and asks only about players who really left.

### Known issues

- A character of yours outside your guild is learned only when it logs in with 1.5.0 or later; until then, a guildmate's note about it can show on your characters in the guild. Characters on another account are never linked.
- Guild notes come from your guildmates, and Player Codex cannot prove who wrote them: a guildmate with a changed addon could pass a note off as someone else's. The history names who brought each change, and the true author's Player Codex puts their own notes right the next time they are online.
- Guild sync was not tried with several real players before this release: the size of a message the guild channel takes, the server's pace for it, and the tabs' exact look are for the in-game checklist (GS-01 to GS-11).
- Sharing needs Player Codex 1.3.0 or later on both sides; Guild sync needs 1.5.0 or later.
- Retail's Premade Groups may not name a group's members; such a search result then reflects its leader only, and its right-click menu may name nobody before you sign up.
- Retail: hovering an applicant's role icons shows no note; hover the name.
- Recent Allies: when an item in a row's tooltip loads late, the game redraws the tooltip without your note; hover the row again.
- Glass: hovering a name shows no note, because Glass gives addons no way to react to hovering.
- The standing buttons take no keyboard focus; pick them with the mouse.


## 1.5.1, 2026-12-29

Guild notes about your own characters stay off your other characters. For WoW Forever 1.60.1 and Retail 12.1.5 and 12.1.7.

**Upgrading from 1.5.0:** nothing to do. Your notes and settings carry over. At your first login the What's new card shows this change once.

### Changed

- **Guild notes about your own characters.**
  - Before: Player Codex learned your characters one by one, as each logged in with 1.5.0. A guildmate's note about a character you had not played since could still show on your other characters in the same guild.
  - Now: it also asks the game which members of your guild are your characters, and drops guildmates' notes about them, also the ones it kept before.

### Known issues

- A character of yours outside your guild is learned only when it logs in with 1.5.0 or later; until then, a guildmate's note about it can show on your characters in the guild. Characters on another account are never linked.
- Guild notes come from your guildmates, and Player Codex cannot prove who wrote them: a guildmate with a changed addon could pass a note off as someone else's. The history names who brought each change, and the true author's Player Codex puts their own notes right the next time they are online.
- Guild sync was not tried with several real players before this release: the size of a message the guild channel takes, the server's pace for it, and the tabs' exact look are for the in-game checklist (GS-01 to GS-11).
- Sharing needs Player Codex 1.3.0 or later on both sides; Guild sync needs 1.5.0 or later.
- Retail's Premade Groups may not name a group's members; such a search result then reflects its leader only, and its right-click menu may name nobody before you sign up.
- Retail: hovering an applicant's role icons shows no note; hover the name.
- Recent Allies: when an item in a row's tooltip loads late, the game redraws the tooltip without your note; hover the row again.
- Glass: hovering a name shows no note, because Glass gives addons no way to react to hovering.
- The standing buttons take no keyboard focus; pick them with the mouse.


## 1.5.0, 2026-12-28

Your guild can now share notes automatically, and the list of your notes has tabs. For WoW Forever 1.60.1 and Retail 12.1.5 and 12.1.7.

**Upgrading from 1.4.0:** nothing to do. Your notes and settings carry over, every note stays private until you share it, and Guild sync is off until you turn it on. At your first login the What's new card shows these changes once.

### New

- **Guild sync** in the settings (Options, AddOns, Player Codex), off by default. Turn it on in a guild and:
  - **Share with guild**, a tick under the note in the note window, marks a note for your guild. A new note is private.
  - Guildmates with Guild sync on get your shared notes by themselves, and you get theirs. Nobody sends anything: a change reaches everyone online within seconds, and everyone else the next time they are online with any member who has it, even when you are not.
  - Guild notes stay apart from yours. Your own note on a player always decides your rating; with none, the guild's rating shows, and **Neutral** when your guildmates disagree. Tooltips list the guild's notes under yours, with their authors.
  - A note about a member of your guild is not sent to that member (see Known issues for their alts).
  - Turning Guild sync off withdraws your notes from the guild and removes the guild's notes from your computer.
- **Guild notes in the note window.** While Guild sync is on and your guild has notes about a player, the note window has two tabs under it: **My note** (your note, as before) and **Guild notes (N)**, which lists each guildmate's note in full, newest first, with **History…**. It always opens on My note, and switching keeps what you typed.
- **Tabs** under the list of your notes: **My notes**, **Guild notes** (while Guild sync is on) and **Received** (the notes other players shared with you, with the received lists and Delete these, which used to sit above the list).
- **Report a bug…** in the settings (right of Show the tour) and in the minimap button's menu opens a window with the debug report already selected: copy it with Ctrl+C (Cmd+C on a Mac) and post it on the CurseForge page with what you were doing. WoW's chat can't be copied, so this replaces a screenshot.
- **Share…** in the list has two more entries while Guild sync is on: **Your guild** marks every note shown Share with guild, **Stop sharing with your guild** takes the mark off. Each asks first.
- **History.** Click a player in Guild notes to see every change that reached you: when, who wrote it, what changed, and **· brought by** whoever delivered it when that was not the author.
  - Hover a change for **Ignore**: **Ignore this change** hides it, and the same change is dropped whenever it comes again; **Ignore everything from** a member hides all they wrote or brought.
  - An ignored change stays in the history, greyed, with **Undo**. The settings list ignored guildmates (**Stop ignoring**) and ignored changes (**Undo**).

### Changed

- **The command is now `/playercodex`.**
  - Before: `/charactercodex`.
  - Now: `/playercodex` opens the list of your notes; `/charactercodex` still works, so macros and habits keep going.
  - Everything else is the same: "Show the tour" in the settings or `/playercodex tour` starts the tour again, and `/playercodex news` shows the What's new card.
- **Received notes have their own tab.** Before: notes other players shared with you sat among yours, with the received lists' dropdown above the list. Now: they are on the Received tab, the dropdown with them; My notes holds the rest.
- **The promise in the description.** Before: notes are sent only when you share them, only to the players you pick. Now: also, with Guild sync on, the notes you mark Share with guild to your guild.
- **[Rate] always opens the card.**
  - Before: [Rate] for one player opened the note window, which could look like an empty window with no one to rate.
  - Now: it opens the same card as for several players, headed "Rate the player who left your group?" or "Rate the player from your party?". Pick a rating and click Save, or click Note to write about them.
- **Older party lines still work.** Before: only the last three parties' [Rate] links worked, and an older one did nothing. Now: the last 20 work, and an older one says "Player Codex no longer keeps this party: it keeps your last 20." at the top of the screen.
- **`/playercodex debug` opens Report a bug and remembers errors.** Before: it printed the report in chat, with the errors Player Codex caught since the last /reload or login. Now: it opens the Report a bug window, the report selected to copy, with the version on its second line; and the last 20 errors are kept in Player Codex's saved variables, each with its date and the version that caught it, so a problem from before a /reload or a login still shows.

### Known issues

- Guild notes come from your guildmates, and Player Codex cannot prove who wrote them: a guildmate with a changed addon could pass a note off as someone else's. The history names who brought each change, and the true author's Player Codex puts their own notes right the next time they are online.
- Guild sync was not tried with several real players before this release: the size of a message the guild channel takes, the server's pace for it, and the tabs' exact look are for the in-game checklist (GS-01 to GS-10).
- Player Codex learns your characters as each one logs in. Until a character has logged in once with 1.5.0, your alts in the same guild can receive guild notes about it and show them. Characters on another account are never linked.
- Sharing needs Player Codex 1.3.0 or later on both sides; Guild sync needs 1.5.0 or later.
- Retail's Premade Groups may not name a group's members; such a search result then reflects its leader only, and its right-click menu may name nobody before you sign up.
- Retail: hovering an applicant's role icons shows no note; hover the name.
- Recent Allies: when an item in a row's tooltip loads late, the game redraws the tooltip without your note; hover the row again.
- Glass: hovering a name shows no note, because Glass gives addons no way to react to hovering.
- The standing buttons take no keyboard focus; pick them with the mouse.


## 1.4.0, 2026-12-26

You can now add a note for a player by typing their name, and Player Codex checks the name with /who. For WoW Forever 1.60.1 and Retail 12.1.5 and 12.1.7.

**Upgrading from 1.3.3:** nothing to do. Your notes and settings carry over. At your first login the What's new card shows this change once.

### New

- **Add note…** in the list of your notes (`/charactercodex`), at the top beside the search box. It opens the note window with an empty name field.
  - Type the character's full name: on Forever “First Surname”, on Retail “Name-Realm” (your own realm when you leave it out).
  - **Check**, or Enter, asks the server with /who. A character online now shows their level, race, class and guild, and the name takes the game's spelling.
  - **Save** checks the name first unless Check already found it. A found character is saved with their class, race, level and guild.
  - When /who finds no one (they are offline, on another faction or the name is misspelled) or the server does not answer within 5 seconds, you are asked: **Save anyway** keeps the name as you typed it, **Check again** asks again, **Cancel** goes back to the name.
  - A name you already have a note on opens that note; nothing is ever saved over it.
  - In battlegrounds, arenas, dungeons and Mythic+ keys, while Blizzard restricts addons, there is no /who: the name is saved as you typed it.
  - Nothing is printed to chat.

### Changed

- The search box in the list of your notes is narrower, to make room for Add note…. The empty list is 20 taller for the same reason.

### Known issues

- /who finds only characters online right now, and on Retail probably not the other faction or realms outside your realm group: "not online" never means the character does not exist.
- The exact /who query, the server's limit on a second /who, and what the open Who window shows while Player Codex checks a name were not tried in game before this release (in-game checklist AN-01 to AN-06).
- Sharing needs Player Codex 1.3.0 or later on both sides.
- Retail's Premade Groups may not name a group's members; such a search result then reflects its leader only, and its right-click menu may name nobody before you sign up.
- Retail: hovering an applicant's role icons shows no note; hover the name.
- Recent Allies: when an item in a row's tooltip loads late, the game redraws the tooltip without your note; hover the row again.
- Glass: hovering a name shows no note, because Glass gives addons no way to react to hovering.
- The standing buttons take no keyboard focus; pick them with the mouse.


## 1.3.3, 2026-12-14

One click on the minimap button now opens your notes, and a right-click opens a small menu. For WoW Forever 1.60.1 and Retail 12.1.5 and 12.1.7.

**Upgrading from 1.3.2:** nothing to do. Your notes and settings carry over. At your first login the What's new card shows this change once.

### Changed

- **The minimap button.**
  - Before: a click opened the settings, and a right-click opened the list of your notes.
  - Now: a click opens the list of your notes, and a second click closes it. A right-click opens a small menu with All your notes, Settings, Show the tour, What's new and Hide the minimap button.
  - In combat, Show the tour and What's new are greyed out; hover them to see why. In a battleground or an arena, What's new is greyed out too.
- **Player Codex in the game's addon menu** (the small button with a number at the top right of your minimap).
  - Before: a click on Player Codex opened the settings, and a right-click opened the list of your notes.
  - Now: it works like the button: a click opens your notes, and a right-click opens the same menu. If you hid the button, this menu offers Show the minimap button to bring it back.

### Known issues

- Sharing needs Player Codex 1.3.0 or later on both sides.
- Retail's Premade Groups may not name a group's members; such a search result then reflects its leader only, and its right-click menu may name nobody before you sign up.
- Retail: hovering an applicant's role icons shows no note; hover the name.
- Recent Allies: when an item in a row's tooltip loads late, the game redraws the tooltip without your note; hover the row again.
- Glass: hovering a name shows no note, because Glass gives addons no way to react to hovering.
- The standing buttons take no keyboard focus; pick them with the mouse.


## 1.3.2, 2026-12-13

Update notes you can read: every change is explained in full, and the What's new card scrolls when there is a lot of news. For WoW Forever 1.60.1 and Retail 12.1.5 and 12.1.7.

**Upgrading from 1.3.1:** nothing to do. Your notes and settings carry over. At your first login the What's new card shows this update once, followed by the last two updates again, now explained in full.

### Changed

- **Clearer update notes.**
  - Before: each change on the What's new card was a short title and one packed sentence, often hard to follow.
  - Now: every change, from 1.0.0 to today, is explained in plain words: what is new, where to find it and how it helps you. In all eleven languages.
- **The What's new card.**
  - Before: it was narrow and showed at most seven changes. If you skipped several updates, the older ones were left out.
  - Now: it is wider and grows up to a set height. When there is more news than fits, scroll it with the mouse wheel or the scroll bar. Every update you missed is listed, the newest first, each older one under its own version number.
  - In combat the mouse wheel over the card does not scroll it, so it never gets in your way.

### Known issues

- Sharing needs Player Codex 1.3.0 or later on both sides.
- Retail's Premade Groups may not name a group's members; such a search result then reflects its leader only, and its right-click menu may name nobody before you sign up.
- Retail: hovering an applicant's role icons shows no note; hover the name.
- Recent Allies: when an item in a row's tooltip loads late, the game redraws the tooltip without your note; hover the row again.
- Glass: hovering a name shows no note, because Glass gives addons no way to react to hovering.
- The standing buttons take no keyboard focus; pick them with the mouse.


## 1.3.1, 2026-12-10

See every note an import brings before you take it, one line to rate the whole party you leave, and no rate line for players you already rated. For WoW Forever 1.60.1 and Retail 12.1.5 and 12.1.7.

**Upgrading from 1.3.0:** nothing to do. Your notes and settings carry over. At your first login a What's new card shows these changes once.

### Changed

- **The import preview lists the notes.**
  - Before: View on a shared list, or Import in the settings, showed a small popup with numbers only ("Found 37 notes from Mirelle. 30 will be imported.").
  - Now: a window opens with the same numbers at the top and, under them, every note that will be imported: its standing, the name in its class colour and the start of the note. It scrolls through a long list. Cancel and Import are at the bottom, Import on the far right. Cancel, the close button and Esc import nothing.
  - With nothing new but players you rate better, the list says "Nothing new to import." and Import goes on to the conflict pages, as before.
- **No rate line for players you already rated.**
  - Before: anyone who left your party after 5 minutes, or whom you kicked, got the line "Thrall left your party. Do you want to rate them?" with its [Rate] link.
  - Now: a player you already have a note on gets no line, and is not on the rate card either. A player without a note still gets it. The note is checked when they leave.
- **One line for the party you leave.**
  - Before: when you left a party (or were removed, or it disbanded), each member got a line of their own, up to four at once.
  - Now: one line, "You left your party. Do you want to rate them?" with a [Rate] link. It opens the rate card with everyone who was in the party, sorted by name: players who joined a minute ago too, and players you rated, who show their rating so you can change it. With one other player it opens the note window. The line comes only when someone in the party is new to rate; the last three parties' links work.

### Known issues

- Sharing needs Player Codex 1.3.0 or later on both sides.
- Retail's Premade Groups may not name a group's members; such a search result then reflects its leader only, and its right-click menu may name nobody before you sign up.
- Retail: hovering an applicant's role icons shows no note; hover the name.
- Recent Allies: when an item in a row's tooltip loads late, the game redraws the tooltip without your note; hover the row again.
- Glass: hovering a name shows no note, because Glass gives addons no way to react to hovering.
- The standing buttons take no keyboard focus; pick them with the mouse.


## 1.3.0, 2026-12-09

Share your notes with your party or a player, and imports ask before they rate a player worse. For WoW Forever 1.60.1 and Retail 12.1.5 and 12.1.7.

**Upgrading from 1.2.1:** nothing to do. Your notes and settings carry over. At your first login a What's new card shows this once. Receiving offers is on at once; turn it off with "Accept shared notes" in the settings.

### New

- **Share your notes.** In the list of your notes, **Share…** (next to Options) sends the notes the list shows, your search and filters applied, 500 at most.
  - **Party:** one offer goes to your party (or your instance group), with no note in it. Each player who clicks View gets the notes by whisper, one after another, each without the note about themselves. The offer stands for 2 minutes.
  - **A player…:** type a name; the offer goes by whisper, and the notes only after they accept.
  - The line under the list says how it goes: "Sharing with Thrall: 120 / 340", "Shared with Thrall.", "Thrall declined.", "No answer from Thrall." It waits while Blizzard restricts addons and goes on after.
- **Receiving.** An offer from a party member, a friend or a guild member you don't ignore shows "Mirelle shares 37 notes with you." with View and Decline (Esc declines). In combat it waits for the combat's end. View brings the notes, then the import preview: how many will be imported, skipped, and rated better by you. Import saves them as your own notes, with the sender's rating, note, class, race, level and guild.
  - A player you already have keeps your note when the sender rates them the same or better. When the sender rates them worse, a page asks you, one player at a time: take their rating or keep yours, and apart from it, take their note or keep yours. "Next" goes on, "Skip all" keeps yours for the rest.
  - **Received lists.** Under the search box, a dropdown picks a list you received ("Mirelle, 9 Dec: 30 notes") to show only its notes, and **Delete these** deletes them at once, after asking. A note you change is yours and stays.
  - Offers from anyone else are dropped unseen. Turn receiving off with "Accept shared notes".

### Changed

- **Imports ask first.** Before, an import never touched a note you already had. Now a player you have stays as you rated them when the addon rates them the same or better, and when it rates them worse, the same pages ask you, one player at a time. This applies to Character Notes, iWillRemember, Global Ignore List, Blacklist Warden and Personal Player Notes.
- **Privacy.** Notes stay on your computer. Player Codex sends notes only when you share them, and only to the players you pick: no background traffic, nothing for players who did not accept.

### Known issues

- Sharing needs Player Codex 1.3.0 or later on both sides.
- Retail's Premade Groups may not name a group's members; such a search result then reflects its leader only, and its right-click menu may name nobody before you sign up.
- Retail: hovering an applicant's role icons shows no note; hover the name.
- Recent Allies: when an item in a row's tooltip loads late, the game redraws the tooltip without your note; hover the row again.
- Glass: hovering a name shows no note, because Glass gives addons no way to react to hovering.
- The standing buttons take no keyboard focus; pick them with the mouse.


## 1.2.1, 2026-12-09

Rating the players who left your group: the note window for one, Save for several. For WoW Forever 1.60.1 and Retail 12.1.5 and 12.1.7.

**Upgrading from 1.2.0:** nothing to do. Your notes and settings carry over. At your first login a What's new card shows this change once.

### Changed

What 1.2.0 did, and what 1.2.1 does instead.

- **[Rate] for one player.**
  - Before: it opened the card, with one row.
  - Now: it opens the note window for that player, with their class, race, level and guild. The card is for several players who left in the last hour.
- **Rating on the card.**
  - Before: one click on a standing saved it at once, and the card had only "Close".
  - Now: a click chooses the standing; "Save" (on the far right) stores the choices and closes. "Cancel", the close button and Esc keep nothing.

### Known issues

- Retail's Premade Groups may not name a group's members; such a search result then reflects its leader only, and its right-click menu may name nobody before you sign up.
- Retail: hovering an applicant's role icons shows no note; hover the name.
- Recent Allies: when an item in a row's tooltip loads late, the game redraws the tooltip without your note; hover the row again.
- Glass: hovering a name shows no note, because Glass gives addons no way to react to hovering.
- The standing buttons take no keyboard focus; pick them with the mouse.


## 1.2.0, 2026-12-09

Rate the players you grouped with: a line in chat asks when they leave your party. For WoW Forever 1.60.1 and Retail 12.1.5 and 12.1.7.

**Upgrading from 1.1.2:** nothing to do. Your notes and settings carry over. At your first login a What's new card shows this once. The line is on at once; turn it off with "Ask to rate players who leave your group" in the settings.

### New

- **Rate your group.** When a party member leaves after you have been grouped for 5 minutes, a line from Player Codex in chat asks "Thrall left your party. Do you want to rate them?" and ends in a [Rate] link.
  - Remove someone from your party, through the right-click menu, a Dungeon Finder kick vote or /kick, and you get the line at once, whatever the time. A kick vote counts only once they are gone; a vote that fails prints nothing.
  - When the group ends for you (you leave, you are removed or it disbands), each player who was with you 5 minutes or more gets a line.
  - Nothing pops up on its own. Click [Rate] for a card: that player first, then the others who left in the last hour, newest first, five at most. One click on a standing rates a player, with their class, race, level and guild, and keeps a note's text you already wrote. "Note" opens the note window. The card opens in combat too, and you can move it.
  - Not in raids, battlegrounds or arenas. At most one line per player an hour.
  - "Ask to rate players who leave your group" in the settings (on by default) turns it off.

### Good to know

- On Retail, while Blizzard hides names in dungeons and raids, a player who leaves gets the line once the names show again, and counts the time until you last saw them in the group.
- After a logout, a group that ended while you were away prints nothing; a /reload keeps the clocks.

### Known issues

- Retail's Premade Groups may not name a group's members; such a search result then reflects its leader only, and its right-click menu may name nobody before you sign up.
- Retail: hovering an applicant's role icons shows no note; hover the name.
- Recent Allies: when an item in a row's tooltip loads late, the game redraws the tooltip without your note; hover the row again.
- Glass: hovering a name shows no note, because Glass gives addons no way to react to hovering.
- The standing buttons take no keyboard focus; pick them with the mouse.


## 1.1.2, 2026-12-08

Closing a note with unsaved changes asks first. For WoW Forever 1.60.1 and Retail 12.1.5 and 12.1.7.

**Upgrading from 1.1.1:** nothing to do. Your notes and settings carry over. At your first login a What's new card shows this change once.

### Changed

What 1.1.1 did, and what 1.1.2 does instead.

- **Closing the note window with unsaved changes.**
  - Before: Cancel, the close button and Esc closed it at once, and what you had changed or typed was gone. Since 1.1.1 Cancel sits where Save used to be, so a click out of habit could lose a note.
  - Now: with unsaved changes they ask "Discard your unsaved changes to …?" first. Discard closes without saving; Keep editing leaves the window as it was. Without changes they close at once, as before. Save and Delete never ask, and the tour's practice note closes at once.

### Good to know

- Esc while the cursor is not in the note: the window disappears for a moment and comes back with the same question.

### Known issues

- Retail's Premade Groups may not name a group's members; such a search result then reflects its leader only, and its right-click menu may name nobody before you sign up.
- Retail: hovering an applicant's role icons shows no note; hover the name.
- Recent Allies: when an item in a row's tooltip loads late, the game redraws the tooltip without your note; hover the row again.
- Glass: hovering a name shows no note, because Glass gives addons no way to react to hovering.
- The standing buttons take no keyboard focus; pick them with the mouse.


## 1.1.1, 2026-12-06

The minimap button finds its place among your other addons' buttons, and the main button of a window sits on the right. For WoW Forever 1.60.1 and Retail 12.1.5 and 12.1.7.

**Upgrading from 1.1.0:** nothing to do. Your notes and settings carry over. At your first login a What's new card shows these changes once.

### New

- **Addon Compartment.** Player Codex is listed in the game's Addon Compartment, the small button with a number at the minimap's top right, under the calendar, with its logo, whether the minimap button shows or not. Click the entry for the settings, right-click it to open or close the list of your notes.

### Changed

What 1.1.0 did, and what 1.1.1 does instead.

- **The minimap button and addons that gather minimap buttons into a bar.**
  - Before: such an addon left the Player Codex button out, so it stayed on the minimap's edge, on top of the bar.
  - Now: the button sits in the bar with the others. Player Codex no longer moves it once the bar has it.
- **The note window's buttons.**
  - Before: Save, then Cancel, at the bottom right.
  - Now: Cancel, then Save on the far right.
- **The welcome card's buttons.**
  - Before: "Start tour", then "Not now".
  - Now: "Not now", then "Start tour" on the far right.
- **The What's new card.**
  - Before: it showed only when a version added something new, with the news of every version you had missed.
  - Now: every version shows its news once. When you missed several, the card lists the newest versions' news that fit on the screen.

### Known issues

- Retail's Premade Groups may not name a group's members; such a search result then reflects its leader only, and its right-click menu may name nobody before you sign up.
- Retail: hovering an applicant's role icons shows no note; hover the name.
- Recent Allies: when an item in a row's tooltip loads late, the game redraws the tooltip without your note; hover the row again.
- Glass: hovering a name shows no note, because Glass gives addons no way to react to hovering.
- The standing buttons take no keyboard focus; pick them with the mouse.


## 1.1.0, 2026-12-06

A clearer tour, step by step, and a minimap button. For WoW Forever 1.60.1 and Retail 12.1.5 and 12.1.7.

**Upgrading from 1.0.1:** nothing to do. Your notes and settings carry over. At your first login a What's new card shows the two new things once; its "Show the tour" button starts the new tour. The minimap button shows at once; turn it off with "Show the minimap button" in the settings.

### New

- **Minimap button.** A round Player Codex button on the minimap's edge.
  - Click it for the settings. Right-click it to open or close the list of all your notes.
  - Drag it round the minimap to move it. Hover it to see what each click does.
  - "Show the minimap button" in the settings (on by default) hides it.

### Changed

What 1.0.1 did, and what 1.1.0 does instead.

- **The tour.**
  - Before: six callouts that waited for you to do each step on a real player: right-click someone, choose Codex Note, pick a rating, write, save. With nobody around the tour could not go on, and most steps only offered a Skip button, which ended it.
  - Now: eight steps. Each is a card with a title, a short text, its number (Step 2 of 8), "Back" and "Next" ("Done" on the last), and a gold ring round what it is about.
  - Now: the tour opens each window for you: an example right-click menu, the note window for an example player (practice: nothing is saved), the list of your notes and the settings. It closes what it opened when you move on, and leaves your own windows open.
- **The welcome card's second button.**
  - Before: Skip.
  - Now: "Not now". It still closes the card and starts no tour; "Show the tour" in the settings or `/charactercodex tour` start the tour any time.

### Good to know

- The tour hides during combat and while Blizzard restricts addons, and comes back at the same step afterwards.
- The minimap button is Player Codex's own, without a library.

### Known issues

- Retail's Premade Groups may not name a group's members; such a search result then reflects its leader only, and its right-click menu may name nobody before you sign up.
- Retail: hovering an applicant's role icons shows no note; hover the name.
- Recent Allies: when an item in a row's tooltip loads late, the game redraws the tooltip without your note; hover the row again.
- Glass: hovering a name shows no note, because Glass gives addons no way to react to hovering.
- The standing buttons take no keyboard focus; pick them with the mouse.


## 1.0.1, 2026-12-05

The tour for everyone who has not taken it yet, and no more boxes in the settings path. For WoW Forever 1.60.1 and Retail 12.1.5 and 12.1.7.

**Upgrading from 1.0.0 or 0.2.1:** nothing to do. Your notes and settings carry over. At your first login the welcome card offers the tour once, even if you already have notes; Skip closes it for good. If there is news you have not seen, the What's new card follows the tour.

### Changed

What 1.0.0 did, and what 1.0.1 does instead.

- **The tour after an update.**
  - Before: only a player with no notes got the welcome card and the tour. A player who already had notes got the What's new card instead, and its "Okay" counted the tour as taken, so the tour never showed unless they pressed "Show the tour".
  - Now: everyone who has not taken or skipped the tour gets the welcome card, notes or not. Updating to 1.0.1 shows it once to every account, because 1.0.0 counted the What's new card's "Okay" as the tour; if you took the tour in 1.0.0, it offers it once more.
- **The What's new card comes after the tour.**
  - Before: a player with notes got the What's new card at login, instead of the tour.
  - Now: when the welcome card shows, the What's new card waits. It shows a moment after you finish or skip the tour, if there is news you have not seen; a new player with no notes gets no news card, since the tour covers it.

### Fixed

- The settings path in the tour's fifth step and in the What's new card's import line showed a box where an arrow should be: the game's fonts have no arrow. It now reads Options > AddOns > Player Codex, in every language.

### Good to know

- "Show the tour" in the settings (Options, AddOns, Player Codex) and `/charactercodex tour` start the tour again any time, as before.
- Neither card opens in combat, in a battleground or an arena, or while Blizzard restricts addons: it waits.

### Known issues

- Retail's Premade Groups may not name a group's members; such a search result then reflects its leader only, and its right-click menu may name nobody before you sign up.
- Retail: hovering an applicant's role icons shows no note; hover the name.
- Recent Allies: when an item in a row's tooltip loads late, the game redraws the tooltip without your note; hover the row again.
- Glass: hovering a name shows no note, because Glass gives addons no way to react to hovering.
- The standing buttons take no keyboard focus; pick them with the mouse.

## 1.0.0, 2026-12-05

Player Codex 1.0.0, the first release: a short tour, notes from the Group Finder's right-click menus, ratings in the game's player lists, and imports from four more notes addons. For WoW Forever 1.60.1 and Retail 12.1.5 and 12.1.7.

**Upgrading from 0.2.1:** nothing to do. Your notes and settings carry over, and the new "Show ratings in player lists" starts on. At your first login a What's new card lists what 1.0.0 adds, once; its "Show the tour" button takes you through the tour if you want it. If you have no notes yet, you get the welcome card and the tour instead.

### New

- **Import from other addons.** Besides Character Notes, the import now reads iWillRemember, Global Ignore List, Blacklist Warden and Personal Player Notes. Choose one under "Import from", then "Import": you see what will be imported and skipped before anything changes.
  - iWillRemember (WoW Forever only): every ruleset's notes; a rating below 0 is negative, 0 neutral, above 0 positive, and the note is the comment. Notes another player shared into iWillRemember are skipped.
  - Global Ignore List: a player note marked kill on sight is negative, any other player note neutral, with its note as the comment; an ignored player with a note is negative. Ignored players without a note are skipped.
  - Blacklist Warden: every listed player is negative, with “reason: notes” as the comment; its catch-all reason “All” counts as no reason.
  - Personal Player Notes: every listed player of every profile is neutral, with “label: description” as the comment, each character once. The addon's own example entry is left out.
  - The question mark next to the dropdown says what each import needs: "To import from other addons, they need to be active in the game during the import."
  - Colour codes are taken out of names and comments, and a comment is cut to 1000 characters. Notes you already have in Player Codex are never overwritten, whichever addon they came from.
- **A short tour.**
  - The first time you log in with no notes, a welcome card shows two example notes, with "Start tour" and Skip.
  - The tour has six steps, each a callout on the game's own interface: right-click a player and choose Codex Note, pick a rating, write your note, save, then where your ratings show. It moves on as you do each step. Closing the note window before you save takes you back to the first step.
  - It shows once. Start it again any time with "Show the tour" in the settings or `/charactercodex tour`. While Blizzard restricts addons, or in combat, the button is disabled and the command prints why.
  - The card never opens in combat, in a battleground or an arena: it waits. A restriction that starts hides the card or the tour's callout, and it comes back at the same step when the restriction ends.
- **What's new card.** After an update, if you already have notes, a card lists once what the new version adds, with "Okay" and "Show the tour". `/charactercodex news` shows it again. It never opens in combat, in a battleground or an arena, or while Blizzard restricts addons.
- **Codex Note in the Group Finder's right-click menus.**
  - Retail: right-click a Premade Groups search result, or an applicant to your own listing.
  - Forever: right-click a listing in the LFG browse list.
  - A solo player or an applicant gets one "Codex Note" entry, or "Edit Codex Note" with the marker when noted. A group gets "Codex Note" with a submenu of names: the leader first, marked "leader", then the members in the listing's order, each with its marker when noted.
  - Names the game hides become one disabled "Hidden names" entry, last. On Forever a name without a surname is disabled with its reason. Your own character gets no entry.
  - The entries work in battlegrounds too, as the player menus do, and whatever "Show notes in the Group Finder" says.
- **Ratings in player lists.**
  - Recent Allies, on both clients, and its card view on Retail: a marker in front of the name. The name, level and class move right by the marker; the line under them stays where it was. In the card view at a larger text size, the icon grows with the text.
  - The /who list: on Forever the Who window that `/who` opens, with the marker right after the name; on Retail the Who tab, with the marker in front of the name, which narrows so the columns after it stay put.
  - Your guild's member list (the roster view): the status icon alone as the marker, between the class icon and the name, whatever you chose under "How ratings look"; a little smaller for a member on the mobile app.
  - Hover a noted player's row to read your note: it is added to the game's tooltip for the row, or shown in a tooltip of Player Codex's own where the game shows none.
  - With "Show icon" on, a rating word too long for the room shows as the icon alone, so neither the word nor the name is cut. With the icon off, the word is cut with “…”.
  - "Show ratings in player lists" (on by default) turns them off. The player lists pause with the rest of Player Codex while Blizzard restricts addons, and come back when it ends.

### Changed

What 0.2.1 did, and what 1.0.0 does instead.

- **The import block.**
  - Before: the settings page had one button, “Import from Character Notes”, with the hint to enable Character Notes when it was not loaded. The empty codex offered the same button.
  - Now: the block is "Import from other addons": "Import from", a dropdown of the five supported addons in which only the loaded ones are enabled, a question mark with the hint, and "Import". A disabled entry's tooltip gives its reason, such as "Blacklist Warden isn't loaded. Enable it in the AddOns list, type /reload, then import.", or "iWillRemember isn't available on this version of the game." on Retail. The empty codex offers the import from the first loaded addon in that order, such as "Import from Global Ignore List".
- **The import preview and summary.**
  - Before: the preview counted everything not imported as “you already have”, duplicates and unreadable entries included, and the summary read “Skipped 3: already in your codex, duplicates or unreadable.”.
  - Now: the preview shows how many you already have, such as "3 you already have will be skipped.", then one line per other reason, each only when it has any: duplicates ("2 duplicates will be skipped."), unreadable entries, notes from other players and ignored players without a note. The summary reads, for example, "Imported 39 notes." and "Skipped 3.". When nothing is new, "Nothing new to import." lists the same reasons.

- **The word boxes hide until you choose "My own words".**
  - Before: the settings page always showed the three word boxes. With "Good / Neutral / Bad" chosen they were there but disabled, with a tooltip asking you to choose My own words.
  - Now: they show only while "My own words" is chosen. Choosing "Good / Neutral / Bad" hides them and the page closes up, with no gap. With "My own words" chosen and "Show word" off they stay, disabled, with "Turn on Show word to choose the words.". Tab moves only among the boxes you can see.
- **/who on WoW Forever.**
  - Before: the docs said ratings show “also in /who results”, meaning lines in chat. On Forever `/who` opens the Who window instead, so its answers showed no rating.
  - Now: on Forever `/who` opens the Who window, and the Who lists of both clients show the marker (see New). On Retail, a short /who answer the game prints in chat keeps its marker, as before.
- **The settings page.**
  - Before: three toggles, "How ratings look", the status and the import.
  - Now: a fourth toggle, "Show ratings in player lists", and the "Show the tour" button between the status and the import.
- **`/charactercodex` help.**
  - Before: it listed your codex, a note by name and the debug report.
  - Now: it also lists `/charactercodex tour` and `/charactercodex news`.

### Good to know

- The player lists show a changed note or setting on the list's next refresh: scroll it or open it again. Turning "Show ratings in player lists" off, or a restriction starting, hides their markers at once.
- In the guild list's compact view there is no room for a marker, nor on a roster row without a class icon; hovering the member still shows your note. In Recent Allies, a long name with a long class can leave no room either.
- The tour's first step points at your target frame, else your chat window. With addons that hide both, it sits in the middle of the screen.
- An account that already has notes gets the What's new card instead of the welcome card; its "Show the tour" button starts the tour.
- The addon you import from must be loaded (enabled in the AddOns list) during the import: Player Codex reads its saved notes when you press "Import". iWillRemember swaps in its notes a few seconds after login; import after that.
- Notes shared into iWillRemember by other players, and ignored players without a note in Global Ignore List, are skipped and counted in the preview: they are not your own notes on a player.

### Known issues

- Retail's Premade Groups may not name a group's members; such a search result then reflects its leader only, and its right-click menu may name nobody before you sign up.
- Retail: hovering an applicant's role icons shows no note; hover the name.
- Recent Allies: when an item in a row's tooltip loads late, the game redraws the tooltip without your note; hover the row again.
- Glass: hovering a name shows no note, because Glass gives addons no way to react to hovering.
- The standing buttons take no keyboard focus; pick them with the mouse.

## 0.2.1 (beta), 2026-12-03

Two fixes. For WoW Forever 1.60.1 and Retail 12.1.5 and 12.1.7.

**Upgrading from 0.2.0:** nothing to do. On Retail, read the note under Good to know about players from other realms.

### Fixed

- **Outline edges no longer go missing.**
  - Before: at some UI scales and window positions, one side of an outline was not drawn: the gold one around the selected standing in the note window, or one around a filter button or the pause strip in your codex.
  - Now: every outline edge is exactly one screen pixel wide at any UI scale and resolution, and is drawn again when you change the UI scale or the display.
- **Retail 12.1.7: notes on players from other realms keep their realm.**
  - Before: on Retail 12.1.7, a note added from the right-click menu in chat, the guild or communities list, recent allies, the friends list or the /who list, for a player from another realm, was saved under your own realm, so their marker did not show on their lines.
  - Now: the note is saved under that player's own realm, and their chat lines show the marker. Retail 12.1.5 was not affected.

### Good to know

- Retail 12.1.7 notes saved that way with 0.1.0 or 0.2.0 stay under your realm: Player Codex cannot tell them from notes on players of your own realm. If one of them marks nobody, open `/charactercodex`, delete it, and add it again from the player's menu.
- On high-resolution screens at a large UI scale the outlines are thinner than in 0.2.0: one screen pixel, as on every other screen.

### Known issues

- Retail: hovering an applicant's role icons shows no note; hover the name.
- Retail's Premade Groups may not name a group's members; such a search result then reflects its leader only.
- Glass: hovering a name shows no note, because Glass gives addons no way to react to hovering.
- The standing buttons take no keyboard focus; pick them with the mouse.

## 0.2.0 (beta), 2026-12-03

Ratings your way, and your notes in the Group Finder. For WoW Forever 1.60.1 and Retail 12.1.5 and 12.1.7.

**Upgrading from 0.1.0:** nothing to do. Your notes and settings carry over. The new options start with the icon on, the word off and Group Finder notes on, so chat, tooltips, the right-click entry and your codex look as they did in 0.1.0 until you change them.

### New

- **Choose how ratings look: icon, word or both.**
  - "Show icon" is on by default and "Show word" is off. At least one of them always stays on.
  - The words are "Good / Neutral / Bad", in green, amber and red and translated into all 11 languages, or "My own words": one word per standing, up to 12 letters, shown exactly as typed. A word you leave empty shows the standard one.
  - The choice applies everywhere a rating shows: chat, both tooltips, your codex, the right-click entry and the Group Finder. A word too long for a tooltip line is shortened, so the tooltip keeps its width.
- **Group Finder on WoW Forever.** The LFG browse list shows a marker for the noted players in a listing:
  - in front of the leader's or solo player's name, when they are noted;
  - “+” and a marker when someone else in the group is noted, with the most severe rating when there are several (negative, then neutral, then positive);
  - hovering such a listing adds a Player Codex tooltip beside Blizzard's: up to five noted players, the leader first, each with their rating and your note, and how many more there are. Raid members beyond the ten Blizzard lists are included.
- **Group Finder on Retail.** Premade Groups search results and applicants to your own listing show a marker for noted players:
  - a search result shows a marker after the group's title when its leader, or a member the game names, is noted, with the most severe rating when there are several;
  - its tooltip ends with the same list of noted players, their ratings and your notes;
  - in your own listing, a noted applicant gets a marker in front of the name, and hovering the name adds your note.
- **Group Finder on both clients.** Player Codex only shows: it never hides, sorts or declines anyone. Turn it off with "Show notes in the Group Finder" (on by default). Group Finder markers pause with the rest of Player Codex while Blizzard restricts addons, and come back on the list's next refresh after it ends.

### Changed

What 0.1.0 did, and what 0.2.0 does instead.

- **"Show ratings in chat" replaces “Show status icons in chat”.**
  - Before: the checkbox turned the status icon in chat on or off.
  - Now: it turns the whole rating in chat on or off: icon, word or both, as you set them. It is the same setting, so your choice is kept.
  - The pause line in your codex now says “Chat ratings paused” instead of “Chat icons paused”.
- **The settings page scrolls.**
  - Before: one fixed page with two checkboxes, whether Player Codex is active or paused, your note count and the import button.
  - Now: one column that scrolls inside the Options window when it does not fit: "Show ratings in chat", "Show notes in player tooltips", "Show notes in the Group Finder", how ratings look, the status and the import.
- **Rating names follow your words.**
  - Before: tooltips, the codex list's filter buttons and the note window's standing buttons always named a rating Positive, Neutral or Negative.
  - Now: the same while "Show word" is off, as it is by default. With the word on, they use the words you chose.
- **The right-click entry follows how ratings look.**
  - Before: "Edit Codex Note" showed the status icon of a noted player.
  - Now: it shows the icon while "Show icon" is on, and the coloured word after its text while "Show word" is on.
- **Rows in your codex.**
  - Before: every row showed the status icon.
  - Now: the icon, the word in front of the name, or both. With the word alone, the icon column closes up.

### Good to know

- Lines already in chat keep their old rating when you change a note or how ratings look; new lines show the change.
- Group Finder rows show a changed note or setting on the game's next refresh of the list.

### Known issues

- Retail: hovering an applicant's role icons shows no note; hover the name.
- Retail's Premade Groups may not name a group's members; such a search result then reflects its leader only.
- Glass: hovering a name shows no note, because Glass gives addons no way to react to hovering.
- The standing buttons take no keyboard focus; pick them with the mouse.

## 0.1.0 (beta), 2026-11-29

First public beta. For WoW Forever 1.60.1 and Retail 12.1.5 and 12.1.7.

### New

- **Notes on players.** Right-click any player and choose **Codex Note**: pick a standing (positive, neutral or negative) and write a note of up to 1000 characters.
- **Ratings in chat.** A status icon before noted players' names in chat, also in /who results and online notices. Hover the name to read the note.
- **Notes in unit tooltips.** A noted player's tooltip ends with their standing and your note, shortened to a few lines.
- **Your codex.** `/charactercodex` lists every note with search and standing filters, `/charactercodex <name>` opens one note, and `/charactercodex debug` prints a report for bug reports.
- **Import from Character Notes.** A preview shows how many notes will be imported and skipped before anything changes. Notes you already have are never overwritten.
- **Settings.** Options, AddOns, Player Codex: chat icons and tooltip notes on or off, and the import.
- **Safe in PvP.** Pauses while Blizzard restricts addons (PvP matches, dungeons, raids, boss encounters) and resumes on its own.
- **Chat addons.** Works with Blizzard chat, ElvUI, Prat, Chattynator and Glass.
- **11 languages:** English, German, French, Spanish (Spain and Latin America), Brazilian Portuguese, Italian, Russian, Korean, and Simplified and Traditional Chinese.

### Known issues

- Glass: hovering a name shows no note, because Glass gives addons no way to react to hovering.
- The standing buttons take no keyboard focus; pick them with the mouse.
