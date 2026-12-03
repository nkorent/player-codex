# Changelog

## 0.2.0 (beta), 2026-12-03

Ratings your way, and your notes in the Group Finder, on WoW Forever and Retail.

- **How ratings look.** Show the status icon, the rating word or both; icon only stays the default. The words are "Good / Neutral / Bad", translated into all 11 languages, or "My own words": one word per standing, up to 12 letters, shown exactly as typed. The choice applies to chat, both tooltips, the codex list, the right-click entry and the Group Finder.
- **Group Finder on WoW Forever.** The LFG browse list shows a marker in front of a noted leader or solo player, and “+” with the marker of a noted member. Hovering a listing with a noted player adds a Player Codex tooltip beside Blizzard's with each noted player, their rating and your note, raid members beyond the first ten included.
- **Group Finder on Retail.** A Premade Groups search result shows a marker after its title when its leader, or a member the game names, is noted, and its tooltip ends with the same list. In your own listing, a noted applicant gets a marker in front of the name, and hovering the name adds your note.
- **Settings.** The page is one column that scrolls inside the Options window. New: "Show notes in the Group Finder" (on by default), "Show icon", "Show word" and the choice of words. “Show status icons in chat” is now "Show ratings in chat".
- Group Finder markers pause with the rest of Player Codex while Blizzard restricts addons and come back on the list's next refresh after it ends.

### Known issues

- Retail: hovering an applicant's role icons shows no note; hover the name.
- Retail's Premade Groups may not name a group's members; such a search result then reflects its leader only.
- Glass: hovering a name shows no note, because Glass gives addons no way to react to hovering.
- The standing buttons take no keyboard focus; pick them with the mouse.

## 0.1.0 (beta), 2026-11-29

First public beta, for WoW Forever and Retail.

- Right-click any player and choose **Codex Note**: pick a standing (positive, neutral or negative) and write a note of up to 1000 characters.
- A status icon before noted players' names in chat, also in /who results and online notices. Hover the name to read the note.
- Notes in unit tooltips.
- `/charactercodex` lists every note with search and standing filters, `/charactercodex <name>` opens one note, and `/charactercodex debug` prints a report for bug reports.
- Options, AddOns, Player Codex: chat icons and tooltip notes on or off, and the import.
- Import from Character Notes, with a preview. Notes you already have are never overwritten.
- Pauses while Blizzard restricts addons (PvP matches, dungeons, raids, boss encounters) and resumes on its own.
- Works with Blizzard chat, ElvUI, Prat, Chattynator and Glass.
- 11 languages.

### Known issues

- Glass: hovering a name shows no note, because Glass gives addons no way to react to hovering.
- The standing buttons take no keyboard focus; pick them with the mouse.
