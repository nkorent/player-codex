# Changelog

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
