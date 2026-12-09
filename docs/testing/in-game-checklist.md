# In-game checklist

What no automated test can prove. Install Player Codex from CurseForge, then work through **Must-check** first and **Nice-to-check** when you have the setup at hand.

- **Must-check items block the release.** Any failure there is fixed in a 1.0.x release.
- **Nice-to-check items** are worth a look; a failure there becomes a follow-up, not a blocker.
- Quotes: text in straight double quotes is what the addon shows, and `tools/check-docs.lua` and its spec check it against the addon's strings; text from Blizzard, what you type, counters and other languages sit in curly quotes (“like this”).
- Each item has an id to quote in a report (`BG-01`) and the clients it applies to: **[Forever]**, **[Retail]** or **[Both]** (run it on each client).
- `luajit tools/check-docs.lua` checks this file's format. A later task adds its items with the next free id of a group and never renumbers.

## Before you start

1. Install the release: in the CurseForge app install Player Codex, or unpack `PlayerCodex-1.3.0.zip` into `Interface/AddOns/` of `_forever_` and of `_retail_`.
2. In game, type `/console scriptErrors 1` (Lua errors show in a window) and `/console taintLog 1` (the client writes `Logs/taint.log` in its folder, flushed on `/reload` or logout). Turn the log off at the end with `/console taintLog 0`.
3. Note three players you will meet again, one with each standing: positive, neutral and negative.
4. For the Group Finder items, note a few players you see listed there with `/charactercodex <their name>`: a leader, a solo player and a member of someone's group.
5. Report a failure with: the id, the client, what you did, what you saw, a screenshot for anything visual, and the output of `/charactercodex debug`.

## Must-check: test these first on the CurseForge release

### Battleground run

- [ ] **BG-01** [Forever] Play a full battleground: enter, note a teammate and an enemy from their portraits, fight, finish and leave. No Lua error window appears at any point.
- [ ] **BG-02** [Forever] In the match, right-click a teammate on the party or raid frames, choose **Codex Note**, pick a standing, type a line and Save: the window opens and saves with no error. If the entry is disabled instead, write down its tooltip.
- [ ] **BG-03** [Forever] Target a teammate, then right-click the portrait on your target frame: the same as BG-02.
- [ ] **BG-04** [Forever] Target an enemy player and right-click the target portrait. Either the entry is enabled and saves a note, or it is disabled with "Not available during this match. The player's name is hidden by Blizzard until the match ends." Write down which. No error either way.
- [ ] **BG-05** [Forever] In the match, `/charactercodex debug` shows `PvPMatch=on` on the Restrictions line, "Chat locked (cached): yes" and "Recent errors: none".
- [ ] **BG-12** [Forever] With `introSeen` false (`/run PlayerCodexDB.settings.introSeen = false`, then log in or `/reload` inside a battleground or arena, including the preparation room before the gates open): the welcome card does not appear at any point. After you leave and the next loading screen ends, it does.
- [ ] **BG-06** [Forever] During the match nothing in chat changes: no status icons, hovering a name shows no Player Codex tooltip, and unit tooltips show no note lines. No error.
- [ ] **BG-07** [Forever] After you leave, new chat lines from noted players get their icon again, hover shows the note and unit tooltips show it, all without `/reload`.
- [ ] **BG-08** [Forever] `/reload` inside a match, then finish it and leave: icons, hover and tooltip notes come back.
- [ ] **BG-09** [Forever] During the match, `/charactercodex` opens your codex with the amber strip "Chat ratings paused: PvP match. Back when it ends."; search, the standing filters, opening a note and deleting one all work, and Options is disabled with its tooltip. `/charactercodex <teammate's full name>` opens their note. After the match the strip goes away and Options works.
- [ ] **BG-10** [Forever] On the scoreboard, during and after the match, right-click a player far away from you: write down whether **Codex Note** appears.
- [ ] **BG-11** [Forever] After the run, `/reload` and open `Logs/taint.log`: no line names PlayerCodex. No “Interface action blocked” message appeared in chat during the run.

### Right-click menus

- [ ] **MN-01** [Both] The entry is the last line, after a divider, on each of these menus. Write down any that lacks it: target, focus, party frame, raid frame, the Raid tab roster, a name in chat, the friends list (online and offline friend), the guild roster (online and offline member), a community roster, recent allies, a chat channel roster.
- [ ] **MN-02** [Both] Blizzard's own entries keep their order. After using **Codex Note**, Copy Character Name, Whisper and Invite still work.
- [ ] **MN-03** [Both] Your own portrait, your own name in chat and any NPC show no entry.
- [ ] **MN-04** [Both] For a noted player the entry reads **Edit Codex Note** with the status icon on its left, level with the text and not clipped.
- [ ] **MN-05** [Forever] Write down which menus disable the entry with "Full name unavailable here. Player Codex needs the full first and last name." (recent allies especially).
- [ ] **MN-06** [Both] Timed: right-click a player, choose **Codex Note**, click a standing, type a short note and Save, in under 10 seconds.
- [ ] **MN-07** [Retail] Find a player from another realm in chat (a name shown with its realm, or with (*) after it). Right-click the name in chat, choose **Codex Note**, pick a standing and Save. The window's name shows their realm, not yours, and their next chat line shows the marker. If the window shows your realm instead, report it with `/charactercodex debug`.

### Blizzard chat

- [ ] **CH-01** [Both] Your three noted players in say, yell, whisper, guild, party, raid and a channel: one status icon, inside the brackets, right before the class-coloured name.
- [ ] **CH-02** [Both] Every line from a noted player gets the icon, however the client writes the name. Forever: a “First Surname” player. Retail: a player of your realm and one from another realm. If a line has no icon, report the full name as the right-click menu shows it. To see the raw sender, `/run ChatFrameUtil.AddMessageEventFilter("CHAT_MSG_SAY", function(_, _, _, sender) print("sender:", sender) end)` prints it for every /say line until the next `/reload` (outside instances only).
- [ ] **CH-03** [Both] At chat font sizes 12, 14 and 18 (right-click the chat tab, Font Size) the icon is as tall as the text.
- [ ] **CH-04** [Both] Left-click on a decorated name starts a whisper, right-click opens the menu, shift-click puts the name into the edit box.
- [ ] **CH-05** [Both] A noted friend coming online, and on Retail `/who` with up to three results (on Forever `/who` opens the Who window instead: PL-03): the icon starts each noted name's link text, the link still works, an unnoted name is unchanged.
- [ ] **CH-06** [Both] Hover a noted name: the tooltip shows the status icon and the name in class colour, the standing in its colour with "edited …", the details line, the note in white and "Player Codex" at the bottom. It sits above the chat window, on screen.
- [ ] **CH-07** [Both] Moving off the name hides the tooltip. An unnoted name and an item link show no Player Codex tooltip.

### Unit tooltips

- [ ] **TT-01** [Both] Mouse over a noted player in the world, on the target frame, on a party frame and on a nameplate: Blizzard's lines are unchanged, then the status icon, the standing and "Player Codex", then the note. Unnoted players' tooltips are unchanged.
- [ ] **TT-02** [Both] With a 1000-character note the tooltip shows about four lines of it, ending in “…”. If it is far off (more than five lines, or under three), write down how many characters fit a line.
- [ ] **TT-03** [Both] Your own character, pets and NPCs show no Player Codex lines.

### Debug report and safety net

- [ ] **DB-01** [Both] Outside instances, `/charactercodex debug` prints the client line with its build and interface number, "Secret restrictions", a Restrictions line with every restriction `off`, "Chat locked (cached): no", "Adapters" with no chat addon on Blizzard chat: only the parts of the game Player Codex has attached to, in any order. On Retail `GroupFinder Retail`, `ListsWho` and `ListsRecentAllies`, `ListsRecentAlliesCard` where the card view exists, and `ListsGuild` once the guild window has loaded. On Forever `ListsRecentAllies`, `GroupFinder`, `GroupMenuForever` and `ListsWho` once the Group Finder has been opened, and `ListsGuild` once the guild window has loaded. Write down the line. Then "Recent errors: none". After a long session it still reads "Recent errors: none".
- [ ] **DB-02** [Both] A forced failure is caught. Outside instances, paste `/run local s=PlayerCodexDB.settings PlayerCodexDB.settings=setmetatable({},{__index=function() error("Player Codex checklist probe") end}) C_Timer.After(10,function() PlayerCodexDB.settings=s end)`, then within 10 seconds `/say` one line and do nothing else. The line shows as usual and no Lua error window appears. After the 10 seconds `/charactercodex debug` lists the probe's message with a file and line under "Recent errors"; `/reload` clears it. (At worst the probe resets the two settings and the window position, never your notes.)

### Retail smoke test and stock art

- [ ] **RT-01** [Both] The AddOns list shows Player Codex 1.3.0 with its icon, not out of date. On Retail, `/charactercodex debug` shows the 12.x client line.
- [ ] **RT-02** [Both] The note window, the codex list, the settings page and the popups use the client's own art: Forever's bronze frames on Forever, Retail's frames on Retail, with stock buttons, close button and tooltips.
- [ ] **RT-03** [Retail] `/charactercodex <name>` opens the note of a player on your realm, `/charactercodex <name>-<OtherRealm>` another player's.
- [ ] **RT-04** [Retail] A battleground or arena on Retail, with `/console scriptErrors 1` and `/console taintLog 1`: no Lua error (BG-01), the note window from a teammate's portrait (BG-02), the debug report in the match (BG-05), chat untouched during it and decorated again after it (BG-06, BG-07), and no PlayerCodex line in `taint.log` (BG-11).

### Plate edges

- [ ] **PE-01** [Both] Every edge is drawn at any UI scale. In the game's System settings (Graphics), turn on Use UI Scale and set the UI Scale to the smallest (0.64), then to the largest (1.15), then to 0.71. Each time, open a note window and the codex list: the selected standing's gold plate shows all four edges (top, bottom, left and right), and so does each filter toggle of the list; in a battleground or an instance the list's amber strip shows all four too. Drag each window a little at a time across the screen: no edge disappears anywhere and none turns into a double line. Change the UI scale with both windows open: the edges stay. Report any missing or doubled edge with a screenshot and the scale.

### Import from other addons

- [ ] **IM-01** [Forever] With your real Character Notes data loaded: Options, AddOns, Player Codex shows "N notes found in Character Notes" in green (N also counts players with a rating and no note, which Character Notes' own window hides); Import shows found, imported and skipped counts; after confirming, the codex list, chat icons and tooltips show the imported notes with the right standings, and names without a surname are marked "(no surname)" in the list. Write down the output of `/dump CharacterNotesDB.realm` (how Character Notes stores Forever names, one bucket per ruleset).
- [ ] **IM-02** [Both] Before importing, give one player a different standing in Player Codex than in Character Notes. After the import, Player Codex keeps its own note.
- [ ] **IM-03** [Both] Import again: "Nothing new to import. All N notes are already in your codex." with one Okay button.
- [ ] **IM-04** [Retail] Character Notes data from two realms (log in on each first): same-realm and cross-realm names import, and right-clicking an imported player shows **Edit Codex Note** with the Character Notes text.
- [ ] **IM-05** [Forever] iWillRemember, with your real data: log in with iWillRemember enabled, wait some seconds (it swaps in the active ruleset's notes after login), then choose iWillRemember under "Import from". The line under the row reads "N notes found in iWillRemember"; Import shows the counts, "N from other players will be skipped." when notes were shared into it, and the other skip lines only when they apply. After confirming: a rating below 0 is negative, 0 neutral, above 0 positive, the note text is the comment, and the codex list, chat and tooltips show them. Import again: "Nothing new to import. All N notes are already in your codex." (OQ-020, IMP-018, IMP-019).
- [ ] **IM-06** [Both] Global Ignore List, with your real data: a kill-on-sight player note imports as negative, another player note as neutral, an ignored player with a note as negative, each with its note; ignored players without a note show as "N ignored players without a note will be skipped."; on Forever the names have no server attached. A second run imports 0 (OQ-020, IMP-020, IMP-024).
- [ ] **IM-07** [Both] Blacklist Warden, with your real data: every listed player imports as negative, the comment “reason: notes” (or either part alone), and an entry with the catch-all reason “All” gets the notes alone. A second run imports 0 (OQ-020, IMP-021).
- [ ] **IM-08** [Both] Personal Player Notes, with your real data and two profiles: every listed player imports as neutral with “label: description” as the comment, a character listed in both profiles once (the second counted in "N duplicates will be skipped."), and the addon's own example entry not at all. A second run imports 0 (OQ-020, IMP-022, IMP-008).
- [ ] **IM-09** [Forever] Personal Player Notes: add a note in it for a player on your own realm (from their unit or by name), `/reload`, import: that note comes over under the name as the client shows it, with the right comment. Write down the realm or surname Personal Player Notes saved for it (`/dump PersonalPlayerNotesDB.profiles`) (IMP-025).
- [ ] **IM-10** [Both] The dropdown with none, one and several of the five addons loaded: they are listed in the order Character Notes, iWillRemember, Global Ignore List, Blacklist Warden, Personal Player Notes, as written; only the loaded ones are enabled and the first enabled one is chosen; with none, the dropdown shows Character Notes in grey, "Import" is disabled and the line under it reads "To import from other addons, they need to be active in the game during the import.". A disabled entry's tooltip reads "%s isn't loaded. Enable it in the AddOns list, type /reload, then import." with that addon's name. The question mark's tooltip shows "Import from other addons" over the same sentence, in English and in one other language (IMP-014, IMP-015, IMP-016).
- [ ] **IM-11** [Retail] With iWillRemember loaded on Retail (if it loads there at all): its entry stays disabled, and its tooltip reads "iWillRemember isn't available on this version of the game." (IMP-015).
- [ ] **IM-12** [Both] In German or Russian and in Simplified Chinese or Korean, at the smallest and at the largest UI scale: the import block (heading, description, the "Import from" row, the reason line) stays inside the column and clear of the scroll bar, the "Import" button moves under the dropdown when the row has no room, and the preview popup fits its lines. With an empty codex, the list window offers "Import from %s" for the first loaded addon, and with none loaded shows the hint instead of a button (IMP-028).
- [ ] **IM-13** [Both] In a battleground or a dungeon: every dropdown entry is disabled with "Paused while Blizzard restricts addons. Back when it ends." in its tooltip, "Import" is disabled with the same line in amber under it, and the empty codex offers no import; after the match all come back without a reload (IMP-003, IMP-015).

### Text measurements

- [ ] **LO-04** [Both] The layout tests measure text with a model; check it against the client once. Paste `/run for _,t in ipairs({{"GameFontNormal","Delete"},{"GameFontHighlightSmall","Positive"}}) do local f=UIParent:CreateFontString(nil,"ARTWORK",t[1]) f:SetText(t[2]) print(t[1],f:GetStringWidth(),f:GetStringHeight(),f:GetLineHeight()) end` and write down the six numbers. The model says 39.6, 12, 12 and 44, 10, 10. Then `/run local f=UIParent:CreateFontString(nil,"ARTWORK","GameFontNormal") f:SetWidth(50) f:SetText("Delete Delete") print(f:GetStringHeight(),f:GetLineHeight())`: the model says 24 and 12 (two lines). A width more than 10% off, or a two-line height that is not twice the line height, means the model needs a tune (a 1.0.x follow-up for the layout tests).
- [ ] **LO-17** [Both] A comment without spaces. The client may draw a long unbroken word on one line, which would make a tooltip wider than 268. Give one noted player the comment `ABCDEFGHIJABCDEFGHIJABCDEFGHIJABCDEFGHIJABCDEFGHIJABCDEFGHIJABCDEFGHIJABCDEFGHIJABCDEFGHIJABCDEFGHIJ` (the letters A to J ten times: paste it) and another a comment of ordinary words. Paste `/run C_Timer.After(5,function() print(GameTooltip:GetWidth(),GameTooltipTextLeft1:CanNonSpaceWrap()) end)`, then within 5 seconds hover the first player's name in chat; repeat for the second player, then for both players' unit tooltips. On Retail repeat on a search result or an applicant of theirs; on Forever compare their listing's Player Codex tooltip with Blizzard's beside it. The same width for both players means the long word wraps. A larger width, or text past the tooltip's edge, means it does not: report the numbers with a screenshot (a 1.0.x fix).

### How ratings look

- [ ] **MK-01** [Both] Every surface in each look. In Settings, with "Good / Neutral / Bad": icon only (the default), then both ("Show word" on), then word only ("Show icon" off). Each time, your three noted players in say, whisper, guild and, on Retail, a `/who` result in chat, the chat hover, the unit tooltip, the codex list's rows and its filters' tooltips, the note window's standing labels, the right-click entry, the Group Finder (LF-02, PG-01) and the player lists (PL-01, PL-03, PL-04; the guild list keeps the icon, PL-05) show the icon, the word or both: one marker per name, the words in green, amber and red. The note window's standing buttons and the list's filters keep their icons in every look.
- [ ] **MK-02** [Both] The same three looks with "My own words" and a word in each box (for example “Ninja” for negative): every surface of MK-01 shows your words. An emptied box shows its default word again, and so do the surfaces.
- [ ] **MK-03** [Both] Chat addons, in each look and with your own words. ElvUI (chat module on) shows the marker before the name's brackets, word only as “Bad [Thrallica]:”. Prat and Chattynator show exactly one marker inside the name link. Hovering a noted name in each of the three shows the note with the rating word.
- [ ] **MK-04** [Both] Glass, in each look: one marker in the name. Hovering a name in Glass shows no note, as before (Glass gives addons no hover).
- [ ] **MK-05** [Both] Word only: the rating word in chat has exactly the colour of an ordinary colour code. Player Codex marks its words with the alpha byte `fe` instead of `ff` (OQ-011): `/run print("|cffff6e5cBad|r |cfeff6e5cBad|r")` must print two identical red words. The decorated name still whispers on left-click and opens the menu on right-click.
- [ ] **MK-06** [Both] Own words that look like codes: `|cffNinja`, `|Hx|h`, a single `|` and 12 CJK letters (“忍者忍者忍者忍者忍者忍者”) show as typed, never as a colour, link or icon, in chat, the chat hover, the unit tooltip, the list, the right-click entry and the Group Finder. A word of only spaces shows the default word. After you close Options and open it again, the word box itself still shows `|cffNinja` as typed (write down if it shows a colour instead).
- [ ] **MK-07** [Both] The 12 CJK letters as the negative word, both shown: the chat hover's rating line and the unit tooltip's status line cut the word with “…”, and neither tooltip is wider than with “Bad”. Paste `/run C_Timer.After(5,function() print(GameTooltip:GetWidth()) end)`, then hover within 5 seconds, once with each word, and write down the widths.
- [ ] **MK-08** [Both] On a German or Russian client, with "Show word" on and "Good / Neutral / Bad": chat, the chat hover, the unit tooltip, the list, the right-click entry and the Group Finder show the client's words (German “Gut”, “Neutral”, “Schlecht”; Russian “Хорошо”, “Нейтрально”, “Плохо”), each inside its line and its frame.
- [ ] **MK-09** [Both] With the codex list and a note window open, switch the look and edit a word: both windows relabel at once. Chat lines printed before keep the marker they were printed with; new lines show the new one.

### Settings column

- [ ] **ST-09** [Both] A disabled control still explains itself. With "Show word" off, hover "Show icon" (disabled, checked): the tooltip reads "At least one of icon or word stays on."; hover the two radios: "Turn on Show word to choose the words.". Turn "Show word" on, choose "My own words", then turn "Show word" off: the three word boxes stay, disabled, and each says "Turn on Show word to choose the words.". The disabled word box shows its tooltip too (the client may skip a disabled box's hover: write down if it does) and a click in it takes no focus and no caret; the tooltip goes when the cursor leaves.
- [ ] **ST-10** [Both] Escape over the settings. In a focused word box one Esc only leaves the box (the Options window stays open); with no box focused, Esc closes Options. With a Player Codex popup up (an import preview, "Nothing new" or the summary), the first Esc closes the popup only. Write down where Esc ranks among the game's own Esc handlers if anything else closes first.
- [ ] **ST-11** [Both] The canvas is the size the column assumes. `/run local c=PlayerCodexSettingsScroll:GetParent() print(c:GetWidth(),c:GetHeight())` prints 665 and 601; write down any other numbers. The column's right edge, the divider and the scroll bar sit inside the canvas, with no sideways scroll, with the Options window at its default size and at the smallest one.
- [ ] **ST-12** [Both] The scroll bar shows only when the column is taller than the canvas (a long language, or the import block with a long reason), the mouse wheel over any part of the column scrolls it, and the bar hides again when the column fits. In English with the import block hidden there is no bar.
- [ ] **ST-13** [Both] Tab in a word box moves to the next box (Good, Neutral, Bad, then Good again), Shift+Tab back; Enter leaves the box and Options stays open. Typing keeps inner spaces: with "My own words" and "Show word" on, type `Ninja looter` in the negative box. The space stays in the box after Tab and after closing and reopening Options. The chat line, the chat hover and the unit tooltip show `Ninja looter` with the space. Clicking a label ("Show icon", "My own words", a toggle's text) toggles its control. Typing a 13th letter is refused, and an emptied box shows its default word in grey again.
- [ ] **ST-14** [Both] At the smallest and at the largest UI scale (OQ-012): the page scrolls only when its column is taller than the canvas, the mouse wheel scrolls it, and no label, box, preview or import line crosses the canvas's right edge or runs under the scroll bar.
- [ ] **ST-15** [Both] On a German or Russian client: LO-10 blocks this release too. The "Good / Neutral / Bad" radio's preview shows the client's three words beside it, inside the column.
- [ ] **ST-16** [Both] The word boxes show only while they can be used, at the smallest and at the largest UI scale (OQ-012). Choose "My own words": the three word boxes appear under it. Choose "Good / Neutral / Bad": they hide, and the status, the "Show the tour" button and the import block move up by their room, with no gap and nothing overlapping; the scroll bar shows or hides with the new height. Click into a box, then choose "Good / Neutral / Bad": the box loses its focus and typing reaches nothing. With the boxes shown, Tab and Shift+Tab move among them only; with them hidden, Tab never lands in one.
- [ ] **ST-17** [Both] The "Show the tour" button sits at the labels' inset, under the status and the note count and above the import block, and moves with the word boxes (ST-16). A click starts the tour at step 1, also after you finished or skipped it. In combat, and in a battleground or a dungeon, it is disabled and its tooltip gives the reason (TU-07).

### Group Finder on Forever

- [ ] **LF-01** [Forever] The first open of a session: `/reload`, then open the Group Finder's browse list. Noted players' listings show their markers at once, without another `/reload`, and `/charactercodex debug` now lists `GroupFinder` on the Adapters line.
- [ ] **LF-02** [Forever] Browse rows, in each look of MK-01 and with your own words: a noted solo player (the marker where the name starts), a noted leader (the marker right after the crown), a group where only a member is noted (“+” and that member's marker), a noted leader with noted members (the leader's marker, then “+” and the most severe member's), several noted players. The name moves right once and never runs into the role counts. The line under the name stays exactly where it is on a row without a marker.
- [ ] **LF-03** [Forever] A raid listing of more than 10 members with a noted member after the tenth: the row shows “+” and that member's marker, and the Player Codex tooltip names that member, though Blizzard's tooltip lists only ten.
- [ ] **LF-04** [Forever] The Player Codex tooltip, at the smallest and at the largest UI scale. It opens with the codex icon and "Player Codex", then each noted player with "leader" after the leader's name, the rating and the comment, at most two lines of it. It sits under Blizzard's group tooltip at the same left edge; with the list near the bottom of the screen, to its right; near the right edge, to its left; it covers Blizzard's only when none of the three fits. It hides when you leave the row and follows a refresh. Write down if, on a first hover, it shows for a moment in another spot before it moves (it is placed one frame after Blizzard's), and if a long comment with a long word takes three lines.
- [ ] **LF-05** [Forever] The longest name you can find, ideally with the Discord or new-player icon, and the 12 CJK letters as your word, word only and both, at the smallest and at the largest UI scale: the marker, “+” and the name overlap nothing, not the role counts, the line under the name or the right-hand column (`DataDisplay`). A listing with a long activity line keeps that line exactly where it is without our marker.
- [ ] **LF-06** [Forever] With `/console taintLog 1` and markers shown: sign up for a listing, invite a listed player and whisper one from the list. No “Interface action failed” and no blocked message appear; after `/reload`, `taint.log` has no PlayerCodex line (OQ-010).
- [ ] **LF-07** [Forever] With markers showing in the open list, enter a battleground (or let the match start): no marker, no Player Codex tooltip and no Lua error. A row that had a marker may keep a blank gap in front of the name, and the line under it may move right with the name, until the list refreshes; write down how long it lasts. Opening the Group Finder inside the match shows no marker either. After the match the markers come back on the list's next refresh, without `/reload`.
- [ ] **LF-08** [Forever] "Show notes in the Group Finder" off with the list open: on the next refresh the markers and the Player Codex tooltip are gone, and the names and their second lines are where Blizzard puts them. On again: the markers are back on the next refresh.
- [ ] **LF-09** [Forever] Outside instances (OQ-008): write down any noted player's listing without a marker (a name the game hides gets none). After browsing, `/charactercodex debug` shows "Recent errors: none".

### Group Finder on Retail

- [ ] **PG-01** [Retail] Premade Groups search results, in each look of MK-01 and with your own words: a group whose leader is noted shows the marker right after its title; a group with a noted member, if the game names that member (OQ-009: write down whether players who are not your friends are named); a long title, which narrows only when it must; a voice-chat listing, where the marker follows the voice icon; a listing you applied to. The lines under the title never move, and nothing touches the role counts.
- [ ] **PG-02** [Retail] A search result's tooltip: Blizzard's lines unchanged, then a gap and the Player Codex list (the codex icon and "Player Codex", each noted player, the rating and the comment). The tooltip grows to fit and refreshes under the cursor.
- [ ] **PG-03** [Retail] Applicants (list a group and have a friend apply, ideally one with a leaver or friend icon): the marker sits in front of the name and never reaches the role icons. Hovering the name adds the note block, the rating with "Player Codex" and then the note; a new applicant arriving while you hover still shows one block. Hovering a role icon shows Blizzard's lines only (a known limit).
- [ ] **PG-04** [Retail] With `/console taintLog 1` and markers shown: sign up for a group, then in your own listing invite an applicant, decline one and whisper one. No “Interface action failed” and no blocked message appear; after `/reload`, `taint.log` has no PlayerCodex line (OQ-010).
- [ ] **PG-05** [Retail] In a battleground and in an arena, open Premade Groups: no marker, no Player Codex line and no Lua error. The markers return on the first refresh after the match.
- [ ] **PG-06** [Retail] "Show notes in the Group Finder" off: on the next refresh the markers are gone and no tooltip gets a Player Codex line. On again: back on the next refresh.
- [ ] **PG-07** [Retail] The longest title you can find and the 12 CJK letters as your word, word only and both, and an applicant with that word: the marker overlaps nothing, not the role counts, the right-hand column (`DataDisplay`) or the applicant's role icons. Outside instances, write down any noted group without a marker (a title the game hides gets none).

### Group Finder right-click entries

- [ ] **RC-01** [Forever] The browse list's right-click menu (OQ-013). `/dump LFGBrowseFrame.SearchEntryDropDown` shows an empty result (1.60.1 has no such frame, and the entries follow the menu the game builds without it); write down if it shows a frame. Then right-click in the LFG browse list: a solo player's row ends with a divider and one "Codex Note" entry ("Edit Codex Note" with the marker when noted); a group's row ends with a divider and "Codex Note" opening a submenu of names, the leader first, marked "leader", then the members, each once, with its marker when noted; a delisted row and your own listing open no menu, so no entry. Choosing a name opens its note window; a name without a surname is disabled with "Full name unavailable here. Player Codex needs the full first and last name.". Blizzard's own entries keep their order and work.
- [ ] **RC-02** [Forever] Right after RC-01, without `/reload`: right-click your target's portrait, a name in chat and a chat tab. The two player menus show the one entry of MN-01 and nothing more, the chat tab's menu none, and no menu shows a Group Finder name. Then right-click a browse row again: its entries are back.
- [ ] **RC-03** [Retail] A Premade Groups search result's right-click menu, before and after you sign up for it (OQ-016, OQ-009). Write down whether the menu names the leader, and any member, before you sign up; a menu without names gets no entry. After you sign up: one "Codex Note" entry for a single name, or "Codex Note" with a submenu, the leader first, marked "leader", each name with its marker when noted. Choosing a name opens its note window. Blizzard's entries keep their order.
- [ ] **RC-04** [Retail] An applicant to your own listing (have a friend apply): its right-click menu ends with a divider and one "Codex Note", or "Edit Codex Note" with the marker when the applicant is noted; choosing it opens the note window. Invite, decline and whisper from the same menu still work.
- [ ] **RC-05** [Both] In a battleground (on Retail also in an arena), open the Group Finder and right-click a listing (on Retail a search result or an applicant): the entries still open the note window and save; a name the game hides shows as one disabled "Hidden names" entry, last, whose tooltip reads "Not available during this match. The player's name is hidden by Blizzard until the match ends."; no Lua error. With "Show notes in the Group Finder" off the entries are there too.
- [ ] **RC-06** [Both] A taint log over the menus (OQ-015). `/console taintLog 1`, then use the right-click entries on a few listings (open a note window from them, save once, close once). Then, from the Group Finder: whisper a listed player, invite one, sign up for a group, report a listing and, on Forever, ignore a player, on Retail decline an applicant. No “Interface action failed” and no blocked message appear; after `/reload`, `taint.log` has no PlayerCodex line.

### Welcome card and tour

- [ ] **TU-01** [Both] The tour end to end on a fresh account. With the game closed, move `WTF/Account/<account name>/SavedVariables/PlayerCodex.lua` aside (keep it to put back), then log in. Once, at the centre of the screen, the welcome card with "Not now" and, on the far right, "Start tour". "Start tour": a card beside an example right-click menu (the name Mirelle, then "Whisper", "Invite" and "Codex Note"), a gold ring round "Codex Note", the counter Step 1 of 8 and "Next". Click "Codex Note" in the example: the note window opens for Mirelle, the ring round the rating buttons. Pick a rating: the ring moves to the note box; "Next": to "Save"; "Save": the note window closes and `/charactercodex` lists no Mirelle. "Next" through the ring round the chat window, the ring round the minimap button, the list of notes (opened and ringed) and the settings (opened on Player Codex, "How ratings look" ringed), then "Done": the settings close and nothing else shows; `/reload`: no card.
- [ ] **TU-02** [Both] Back. In the tour, "Back" on each step from the last to the first shows the step before, opens again what that step is about (the note window, the example menu) and closes what the later step opened (the settings, the list).
- [ ] **TU-03** [Both] Not now and closing. On a fresh account (TU-01): "Not now" on the welcome card, then `/reload`: no card and no tour. Again with the card's close button and with Esc: the same. In the tour, the close button on any card ends it, and so does Esc while no note box has the cursor: no card after `/reload`.
- [ ] **TU-04** [Both] Your own windows. With your own note window open (right-click a player, "Codex Note"), start the tour and click "Next": the card reads "Close your note window to continue." and your note stays as it was; close it: the practice note window opens. With the list of notes open before the list step, it stays open after it; with the settings open before the settings step, they stay open after it.
- [ ] **TU-05** [Both] Waiting. On a fresh account, `/reload` while in combat (a target dummy): no card until combat ends, then it shows. In the tour with the practice note window open, start combat: the card, the ring and the window go away; when combat ends the same step comes back with its window. Log in inside a battleground or an arena: no welcome card until you leave. No Lua error.
- [ ] **TU-06** [Both] The ring. On every step the gold ring sits round what the card names, the card beside it, never over it. Move the chat window while its step shows, and drag the minimap button while its step shows: the ring follows within a moment. With "Show the minimap button" off, that step shows no ring and the card in the centre of the screen.
- [ ] **TU-07** [Both] Starting it again. After the tour was seen, "Show the tour" and `/charactercodex tour` each start it at step 1. In combat the button is disabled with "Paused during combat. Back when it ends." in its tooltip, and the command prints that line and starts nothing. During a battleground match or in a dungeon both give "Paused while Blizzard restricts addons. Back when it ends.". When it ends the button works again without reopening Options.
- [ ] **TU-08** [Both] Keys. With the practice note window open, typing reaches its note box, never the card; the card never takes the keyboard. The card and the ring never block a click outside them.
- [ ] **TU-09** [Both] On Korean, Simplified Chinese, Traditional Chinese and Russian clients: the greater-than signs (>) of the settings step's path and of the What's new card's import line, and the quotes around “inv” on the welcome card, render as glyphs, not boxes. A translation may use the client's own quote marks.
- [ ] **TU-10** [Both] On a German or Russian client and on a Simplified Chinese or Korean client, at the smallest and at the largest UI scale: the welcome card, the What's new card, each tour card, the example menu and the "Show the tour" button keep their text inside their frames, and the cards' buttons stay inside the card.
- [ ] **TU-11** [Both] In every language you can run (all 11 if at hand): every tour card's title and text, the counter, "Back", "Next" and "Done", and the example menu's "Whisper" and "Invite" read in that language, whole and inside their frames; the fifth card names the PvP pause.

### Minimap button

- [ ] **MB-01** [Both] On the minimap's edge, the round Player Codex button. Hover: "Player Codex", "Click: settings", "Right-click: all notes", "Drag: move". Click: Options open on Player Codex. Right-click: the list of notes opens; again: it closes. Drag it round the minimap: it follows the edge, and after `/reload` it is where you left it.
- [ ] **MB-02** [Both] "Show the minimap button" off: the button goes at once; on: it comes back. During a battleground match a click shows no settings, a right-click still opens the list. With a minimap addon that reshapes the minimap (a square one), note where the button sits.
- [ ] **MB-03** [Both] With an addon that gathers the minimap's buttons into a bar (the one in your UI that holds the other addons' buttons): the Player Codex button sits in that bar like the others, not on the minimap's edge. Its click and right-click work there. Dragging it, if the bar allows it, does not pull it back onto the minimap.
- [ ] **MB-04** [Both] The Addon Compartment, the small button with a number at the minimap's top right, under the calendar: click it, Player Codex is listed with its logo. Hover the entry: "Player Codex", "Click: settings", "Right-click: all notes". Click the entry: Options open on Player Codex; right-click it: the list of notes opens, again: it closes. With "Show the minimap button" off, Player Codex is still listed there.

### What's new card

- [ ] **WN-01** [Both] An upgrade from a version before 1.0.0. On an account with notes that ran a 0.2 version (or, with notes: `/run PlayerCodexDB.settings.newsSeen = nil PlayerCodexDB.settings.introSeen = false`, then `/reload`): once, at the centre of the screen, the welcome card, not the What's new card. "Not now": a moment later the What's new card: "Player Codex", "What's new in Player Codex", "Version 1.3.0", then "Share your notes" and "Imports ask first", then 1.2.1's "Rate with Save", then 1.2.0's "Rate your group", then 1.1.2's "No lost notes", then 1.1.1's "Save on the right" and "Addon list on the minimap", each with its line, then "Okay" and "Show the tour"; 1.1.0's two and 1.0.0's five items do not show, as the card lists only the newest releases whole that fit in seven items (1.1.1), and it stays on the screen. "Okay", then `/reload`: no card, and no welcome card at any later login.
- [ ] **WN-02** [Both] The card's other ways out. Repeat WN-01's setup and skip the welcome card: on the What's new card the close button, and another time Esc, closes it and it does not come back after `/reload`. Again: "Show the tour" closes it and starts the tour at step 1; after the tour, `/reload` shows no card.
- [ ] **WN-03** [Both] A new player never gets it. On a fresh account (TU-01) the welcome card shows, never the What's new card. Finish the tour with "Done", `/reload`: no card. Again on a fresh account with "Not now": no card after `/reload`.
- [ ] **WN-04** [Both] Never at the wrong time. With WN-01's setup: `/reload` in combat: the card waits until combat ends. Log in inside a battleground or an arena (the preparation room too): it waits until you leave. With the card open, let a match or a dungeon start: it hides, and shows again as it was when that ends and you are out of combat. No Lua error.
- [ ] **WN-05** [Both] `/charactercodex news` shows the card with the 1.3.0 news, whatever you saw before, and closing it changes nothing else (the tour stays as seen). In combat it prints "Paused during combat. Back when it ends."; in a battleground's or an arena's preparation room "Paused in battlegrounds and arenas. Back when you leave."; during a match or in a dungeon "Paused while Blizzard restricts addons. Back when it ends.". It opens nothing in those cases.
- [ ] **WN-07** [Both] An update from the previous version. On an account that took the old tour and read its news: after the update, once, the What's new card with "Share your notes" and "Imports ask first" only. On an account that ran 1.0.0 and closed its What's new card with "Okay" (`/run PlayerCodexDB.version = 1`, `/reload` to stage it): the welcome card once; after the tour, the What's new card with the 1.3.0, 1.2.1, 1.2.0, 1.1.2 and 1.1.1 news.
- [ ] **WN-06** [Both] In every language you can run (all 11 if at hand): the card's fourth item, "Ratings during PvP", and its line (the ratings pause in PvP matches and while Blizzard restricts addons, your notes stay, and Codex Note still works) read in that language, whole and inside the card; so do the other four items. The fifth item's line keeps the four addons' names as written and names the client's own Options and AddOns menus and the block's "Import from" label.

### Rate your group (1.2.0)

Two characters on two accounts (or a friend) make a party; a third helps for the group's end. Have chat on the General tab.

- [ ] **GR-01** [Both] Leave after 5 minutes. Invite a player, wait 5 minutes, let them leave: one line in the system colour, Player Codex: then "<name> left your party. Do you want to rate them?" and a [Rate] link, the name in its class colour, [Rate] in blue. Nothing pops up.
- [ ] **GR-02** [Both] Leave under 5 minutes. Invite, let them leave after a minute: no line.
- [ ] **GR-03** [Both] Kick. Invite, right-click their portrait, Remove from group at once: the line. The same with `/kick <name>`. The kick itself works as before, with no “Interface action failed” (`/console taintLog 1`, then check Logs/taint.log).
- [ ] **GR-04** [Retail] A Dungeon Finder kick vote. Start a vote to kick: no line while it runs; the vote passes and they leave: the line. A vote that fails: no line, ever.
- [ ] **GR-05** [Both] The group ends. In a party of three for 5 minutes, leave it yourself: one line for each of the other two. Their [Rate]: the card, the clicked player first, the other below. Click a standing for each: it shows chosen, nothing is saved yet; change it with a second click. Save: the card closes and the names in chat show those ratings. Again, choose and then Cancel, the X or Esc: nothing changes. Note opens the note window for that player with their level, race, class and guild. Drag the card, close it, click [Rate] again: it opens where you left it. With only one player who left in the last hour, their [Rate] opens the note window instead (1.2.1).
- [ ] **GR-06** [Retail] In a dungeon (names hidden in combat or an encounter): when someone leaves mid-fight, no error; their line shows once the names show again, or not at all if they were with you under 5 minutes before you last saw them.
- [ ] **GR-07** [Both] A click on [Rate] in combat opens the note window or the card; rating and Save work.
- [ ] **GR-08** [Both] "Ask to rate players who leave your group" off: no line for leaves or kicks; on again: counting starts from then. In a raid, a battleground or an arena: no line ever. The same player leaving twice within an hour: one line.

### Share your notes (1.3.0)

Two accounts (or two players with Player Codex 1.3.0), A the sender and B the receiver. **First test, before the release** (DR-018; handoff §4.3: these four were never checked in game): SH-05's other realm, SH-06's instance chat, SH-07's pace and SH-09's Forever whisper. If one fails, tell the developer before anything else.

- [ ] **SH-01** [Both] A party share. A and B in a party. A: `/charactercodex`, **Share…** (8 left of Options), "Party". B sees "A shares N notes with you." with View and Decline. View: "Receiving notes from A…", then the preview "Found N notes from A." with the counts; Import saves them. A's line under the list: "Offered to your party.", "Sharing with B: n / N", then "Shared with B.", and the count again 10 s later. B never gets the note about B.
- [ ] **SH-02** [Both] A player share. A, not in a party with B but B's friend: Share…, "A player…", type B's name, Share. Only B gets the offer. Decline on B: A's line "B declined.". Esc on B's offer declines too.
- [ ] **SH-03** [Both] A stranger. C, neither in B's party nor a friend nor in B's guild, shares with B by name: B sees nothing; after 2 minutes C's line reads "No answer from B.". B puts A on the ignore list: A's offers no longer show. "Accept shared notes" off on B: no offer shows.
- [ ] **SH-04** [Both] Conflicts. B rates Thrall positive with a note; A rates Thrall negative. After A's share, B's preview says "1 you rate better: you choose."; Import opens the conflict page, its counter at the top right: Thrall, B's line and A's line, Rating and Note each "Keep mine" / "Take theirs". Take theirs for the rating only, Done: Thrall is negative with B's own note.
- [ ] **SH-05** [Retail] A cross-realm member. In a party with a member from another realm: the party share reaches them and the notes arrive (the whisper goes back to their name with its realm). Not verified before 1.3.0.
- [ ] **SH-06** [Both] An instance group (Dungeon Finder): the offer goes on the instance channel and arrives. Not verified before 1.3.0.
- [ ] **SH-07** [Both] 500 notes. Share 500 long notes: no error and no disconnect; it takes a few minutes and the line counts up. Note how long it took. Not verified before 1.3.0 (the pace is 4 messages a second, 2 s back-off).
- [ ] **SH-08** [Retail] A lockdown mid-share. Start a big share, then enter a boss encounter or a Mythic+ key: the sending waits, and goes on after; B's transfer is not dropped when it resumes within a minute.
- [ ] **SH-09** [Forever] Names with a surname. Share with a player by their “First Surname”: the offer and the notes arrive. Not verified before 1.3.0.
- [ ] **SH-10** [Both] Received lists. On B after a share: the dropdown under the search box lists "A, <day>: N notes"; picking it shows only those notes; Delete these asks "Delete the N notes you received from A on <day>?", Delete removes them; a note B edited meanwhile stays. With no list left, the row goes. An addon import with a worse rating (Character Notes −1 for a player B rated positive) opens the same conflict page, with Character Notes in place of the sender.

### Player lists

- [ ] **PL-01** [Both] Recent Allies (the friends window's Recent Allies tab). A noted ally gets a marker in front of the name; the name, level and class move right; the line under the name stays where it was. In each look of MK-01 and with your own words, the 12 CJK letters included: with "Show icon" on, a word that does not fit whole shows the icon alone, never a cut word; with the word only, it is cut with “…”; the class text is never cut by the marker. Hovering the row shows the game's tooltip, then the rating, "Player Codex" and your note. Scroll a long list up and down: no row shows another player's marker, and an unnoted row looks as without Player Codex. On Forever, write down any ally shown without a surname (it gets no marker).
- [ ] **PL-02** [Retail] Recent Allies' card view in the social window, on 12.1.5 and on 12.1.7 (OQ-019): write down on each build whether the card view exists. A noted ally's card shows the marker in front of the name, the level and class after it, and the interaction line where it was. Raise the game's text size until the card puts the level and class on a row under the name: the icon grows with the text, that row moves with the name, the interaction line and the location stay. At the largest size the icon is at most twice its default size and overlaps nothing.
- [ ] **PL-03** [Forever] `/who` with a few names opens the Who window and writes no lines in chat. A noted player's marker sits right after the name, clear of the invite button (your own row has none); nothing of the game's moves. Hover the row: where the game shows its tooltip (a name, level or zone cut short), your note follows its lines; elsewhere a tooltip of Player Codex's own shows the name in its class colour, the rating, "Player Codex" and your note. An unnoted name shows no tooltip of ours, and moving off the row hides ours.
- [ ] **PL-04** [Retail] The Who tab of the friends window (`/who` with more than three results opens it): a noted player's marker sits in front of the name; the name narrows, and the zone or guild, level and class columns stay where they were. Hover as in PL-03.
- [ ] **PL-05** [Both] Your guild's member list (the guild window's roster view). A noted member gets the status icon alone between the class icon and the name, at least 2 units clear of each, in every look (never the word). A member on the mobile app (the phone icon): the icon a little smaller, still centred. In the compact view, and on a row without a class icon, there is no marker, but hovering adds your note. Right after login, `/run print(C_AddOns.IsAddOnLoaded("Blizzard_Communities"))`: write down whether the guild window loads at login or on first open, and whether hovering a roster row shows the game's tooltip or ours.
- [ ] **PL-06** [Both] Guild names during a restriction (OQ-018). In a battleground and in a dungeon, open the guild window: no marker, hovering a member adds nothing, and no Lua error. After you leave, the markers are back on the list's next refresh without `/reload`, and `/charactercodex debug` shows "Recent errors: none".
- [ ] **PL-07** [Both] "Show ratings in player lists" off with each list open (Recent Allies, the Who list, the guild roster): the markers go at once, and the names are back where the game puts them; hovering a noted row adds nothing and shows no tooltip of ours. On again: the markers are back on the list's next refresh (scroll it or open it again). The setting survives `/reload`.
- [ ] **PL-08** [Both] A taint log over the lists (OQ-017). `/console taintLog 1`, then with markers shown, from Recent Allies, the Who list and the guild roster each: invite a player, whisper one, open the player menu and use Codex Note and Copy Character Name. In Recent Allies, hover a noted ally, save a note from its menu, then use the game's own note entry on that row. No “Interface action failed”, no blocked message and no error that names Blizzard appear; after `/reload`, `taint.log` has no PlayerCodex line.
- [ ] **PL-09** [Both] In a battleground (on Retail also in an arena), open Recent Allies, the Who list and the guild roster: no marker, hovering adds no note, and no Lua error. After you leave, the markers are back on each list's next refresh without `/reload`.
- [ ] **PL-10** [Both] The longest name you can find and the 12 CJK letters as your word, word only and both, at the smallest and at the largest UI scale, in Recent Allies (and the card view on Retail), the Who list and the guild roster: the marker, the name and the columns after it overlap nothing. Where a long name leaves no room, there is no marker and hovering still shows your note.

## Nice-to-check

### Note window

- [ ] **NW-01** [Both] The window is Blizzard's: the codex icon in the portrait ring, the title "Codex Note", the red close button, red buttons with gold text, the inset note field.
- [ ] **NW-02** [Both] Five lines of text fit the field; the sixth scrolls, the scroll bar appears only then and the text never runs under it. Enter starts a new line.
- [ ] **NW-03** [Both] The placeholder shows with the cursor in the empty field, goes on the first letter and comes back when the field is emptied.
- [ ] **NW-04** [Both] Type 1000 “é”: accepted, the 1001st refused, the counter reads “1000 / 1000” in amber; Save, reopen: all 1000 are kept. Paste a 1200-character text: the field keeps 1000.
- [ ] **NW-05** [Both] Type `|cffff0000red|r`, `|Tinterface\icons\inv_misc_questionmark:0|t` and a single `|` into the field: shown as typed, never as colour or icon, before and after Save, and in the chat hover and the unit tooltip too.
- [ ] **NW-06** [Both] With the field focused and nothing changed, one Esc closes the window. With a Delete or Discard popup up, the first Esc closes the popup only, the second the window.
- [ ] **NW-15** [Both] Unsaved changes (1.1.2): change the standing or type, then Cancel: "Discard your unsaved changes to <name>?" with Discard and Keep editing, the window stays. Keep editing: the window, the standing and the text as they were, nothing saved. Discard: the window closes, the note unchanged. The same with the close button and with Esc in the field. Click into chat so the field loses the cursor, then Esc: the window flickers and comes back with the same popup. Without changes, Cancel, the close button and Esc close at once. Save and Delete never ask. In the tour's practice note, Cancel closes at once.
- [ ] **NW-07** [Both] In combat (a target dummy): open from the target's portrait, type, change the standing, Save; open again, Delete and confirm; open and close with the X; drag the window. No “Interface action blocked” message.
- [ ] **NW-08** [Both] Dead or a ghost: the Delete and Discard popups still show.
- [ ] **NW-09** [Both] Drag the window, `/reload`, open it: same place. Another character of the account: same place. A smaller UI scale keeps it on screen.
- [ ] **NW-10** [Both] Each standing button shows its name when you hover it. The standing is picked with the mouse only (no keyboard focus): a known limitation.
- [ ] **NW-11** [Both] The selected standing's gold plate reads as Blizzard's checked plate. Its corners are square; report if that looks wrong.

### Codex list

- [ ] **LS-01** [Both] `/charactercodex`: the window has the portrait ring, title and close button; the search box shows its magnifier and "Search notes"; the three standing filters sit level with it; rows show icon, coloured name, age and a one-line preview ending in “…”; hovering a row shows the gold wash and its small X. `/fstack` names `PlayerCodexListWindow`.
- [ ] **LS-02** [Both] Each standing filter shows its name when you hover it, and turning one off hides that standing's notes.
- [ ] **LS-03** [Both] Search “rend” finds notes that mention “Rend” in the comment. The clear button empties the search.
- [ ] **LS-04** [Both] With a few thousand notes (a big Character Notes import, or a generated SavedVariables file): the import shows no “script ran too long”, and typing fast in the search box has no hitch you can feel; the list follows one frame later. A busy channel at the same time changes nothing.
- [ ] **LS-05** [Both] Hover a row and move onto its X: no flicker, the tooltip "Delete note"; confirming deletes, Esc cancels.
- [ ] **LS-06** [Both] At the default positions, clicking a row opens the note window to the right of the list; Save updates the row.
- [ ] **LS-07** [Both] With the search focused, Esc leaves the search; the next Esc closes the list (and the note window when it is open).
- [ ] **LS-08** [Both] Outside a restriction but in combat, click Options: write down whether the settings open and whether an “Interface action failed” or blocked message appears. If it is refused, Options needs disabling in combat too (a follow-up).
- [ ] **LS-09** [Both] On a character with no notes (or a fresh SavedVariables): the empty state with "Your codex is empty", its hint with "Codex Note" in gold, and, while no supported addon is loaded, no import button but the hint "To import from other addons, they need to be active in the game during the import.".
- [ ] **LS-10** [Both] With the cursor resting on a row, save a note in the note window: the row under the cursor is lit at once, or within a frame.

### Settings

- [ ] **ST-01** [Both] Options, AddOns, Player Codex shows the title where Blizzard's own category titles sit, with the divider under it (on Forever, if the divider is missing nothing errors, only the rule is gone), then one column: four gold toggles ("Show ratings in chat", "Show notes in player tooltips", "Show notes in the Group Finder", "Show ratings in player lists"); "How ratings look" with the checkboxes "Show icon" (the three status icons beside it) and "Show word", the radios "Good / Neutral / Bad" (the three words beside it) and "My own words", and, only while "My own words" is chosen, three word boxes named after the standings; then "Status" with "Active" and the note count under it, the "Show the tour" button, and the import block. Nothing runs past the right edge or under the scroll bar. `/fstack` names `PlayerCodexSettingsChatIconsText`.
- [ ] **ST-02** [Both] "Show ratings in chat" off: new chat lines are plain at once; on: ratings again. "Show notes in player tooltips" off: no note lines. "Show notes in the Group Finder" off and on: the box follows (what it does in the Group Finder: LF-08, PG-06). "Show ratings in player lists" off and on: the box follows (what it does in the lists: PL-07). All four survive `/reload` and a relog.
- [ ] **ST-03** [Both] In a battleground the status reads "Paused: PvP match" in amber and "Active" after, without reopening; the toggles and checkboxes still work; the import button is disabled during the match and enabled again after it without a reload; `/charactercodex debug` lists no recent error.
- [ ] **ST-04** [Both] Switching to another category and back, closing and reopening, always shows fresh values, never doubled.
- [ ] **ST-05** [Both] Blizzard's Defaults button changes none of the toggles, checkboxes, radios or words. Decide whether it should turn them back to their defaults (a follow-up if so).
- [ ] **ST-06** [Both] With Character Notes disabled and `/reload`: its entry in the "Import from" dropdown is disabled, and its tooltip gives the hint to enable it and reload.
- [ ] **ST-07** [Both] The import preview, the "Nothing new" popup and the summary are legible on the popup background (the green and muted lines too), and Esc closes each.
- [ ] **ST-08** [Both] Open the import preview, then enter a battleground and confirm it inside the match: nothing is imported and no error appears.

### Taint

- [ ] **TN-01** [Both] With `/console taintLog 1`: open the codex list and the settings page in and out of combat, toggle all four toggles, Show icon and Show word, switch the radios and type in a word box, close the settings with Esc and reopen them, search, delete a note and run an import (once while dead too), then `/reload`. `taint.log` has no PlayerCodex line, and Blizzard's own Options (key bindings, Apply) still work.

### Slash command

- [ ] **SL-01** [Forever] `/charactercodex Thrall Doomhammer`, `/charactercodex thrall-doomhammer` and `/CharacterCodex  Thrall   Doomhammer` open the same note. `/charactercodex Thrall` prints "Use the full name, for example /charactercodex Thrall Doomhammer." and opens nothing.
- [ ] **SL-02** [Both] A macro with `/charactercodex debug` prints the report, also in combat.
- [ ] **SL-03** [Both] With another addon that adds slash commands, `/charactercodex` still works.
- [ ] **SL-04** [Both] Replies print in the main chat window, "Player Codex:" in gold and the text in white, also with a chat addon installed.

### Instances and other restrictions

- [ ] **RS-01** [Both] In a dungeon, a raid, an arena and a boss encounter: icons, hover and tooltip notes pause, with no error; they come back after you leave (or the encounter ends).
- [ ] **RS-02** [Retail] Under a live restriction on 12.x, if `/charactercodex debug` says "Secret restrictions: yes", chat with a noted player present: no error appears and nothing is decorated.

### Chattynator

- [ ] **CY-01** [Both] A noted player's line shows exactly one status icon in the name (Chattynator runs Blizzard's sender name filters).
- [ ] **CY-02** [Both] Hovering a noted name shows the Player Codex note, above the chat window's message area, on screen. Compare it with the same name in Blizzard chat: the same parts, about eight lines of note at most, no wider. If it shows somewhere else, write down which window and where. If no tooltip shows at all, report it with the window's tab.
- [ ] **CY-03** [Both] An item link still shows Chattynator's own tooltip, unchanged. An unnoted name shows no tooltip.
- [ ] **CY-04** [Both] Moving off the name hides the tooltip. Left-click, right-click and shift-click on a name work as before.
- [ ] **CY-05** [Both] Battleground: hovering shows nothing and no error appears; after the match the hover works without `/reload`; `/reload` inside the match, then leave: the hover works.
- [ ] **CY-06** [Both] `/charactercodex debug` shows no error and no Chattynator note. With `/console taintLog 1`, `taint.log` has no PlayerCodex line after hovering in Chattynator.
- [ ] **CY-07** [Both] With Chattynator's level and class-colour options on, a noted name still has exactly one icon. Its level or colour may be missing: Chattynator skips a name that starts with an icon.

### Glass

- [ ] **GL-01** [Both] A noted player's name shows one status icon.
- [ ] **GL-02** [Both] Hovering a name shows no Player Codex tooltip and no error. Glass gives addons no way to react to hovering, so this is expected (COMPAT-007).

### ElvUI and Prat

- [ ] **EP-01** [Both] **ElvUI, chat module on.** Your noted players in say, guild, party and a channel: exactly one icon, before the `[Name]` link and after ElvUI's own flags, at chat font height. Left-click whispers, right-click opens the menu. `/charactercodex debug` shows "Adapters: ElvUI" (with Chattynator also loaded, it is listed too).
- [ ] **EP-02** [Both] **ElvUI, chat module off**, then `/reload`: the icon is inside the brackets (Blizzard's own path), still one; the Adapters line no longer lists ElvUI.
- [ ] **EP-03** [Both] **ElvUI** a friend coming online, and on Retail `/who` with up to three results: one icon per noted link. Hovering a noted name shows the note.
- [ ] **EP-04** [Both] **Prat.** Say, whisper, guild, a channel: one icon inside the link, before the coloured name, still one with Prat's ServerNames, AltNames and PlayerNames modules on. `/who`: one icon on the first link. Hovering shows the note. The Adapters line lists Prat.
- [ ] **EP-05** [Retail] **Prat in an instance with secret chat (12.x):** if lines take Prat's secret path, note whether the icon shows while unlocked, and that there is only one.
- [ ] **EP-06** [Both] **Battleground, once with ElvUI, once with Prat:** no Lua error and no icons during the match; icons after it without `/reload`; `/reload` inside the match, then leave: icons back.
- [ ] **EP-07** [Both] **Taint, each addon** (`/console taintLog 1`): whisper, right-click a decorated name, chat in a battleground; `taint.log` has no PlayerCodex line.
- [ ] **EP-08** [Both] **An older or changed ElvUI or Prat**, if at hand: no error; `/charactercodex debug` lists no adapter for it, or shows an "adapter off" note.

### Languages

- [ ] **LO-01** [Both] On a German client (Battle.net launcher, game language Deutsch): the AddOns list shows the German description; the menu entry reads “Kodex-Notiz” (“Kodex-Notiz bearbeiten” for a noted player) and Blizzard's own entries are in German too; the window title, “Einstellung”, the three standings and the buttons fit; the Delete and Discard popups, the list, the settings page and the tooltips are translated; the `/charactercodex` help and `/charactercodex debug` read German. No text runs outside its frame and no Lua error appears.
- [ ] **LO-02** [Both] On a Korean or Simplified Chinese client (recommended), and on a Russian one if at hand: the same surfaces as LO-01 plus the import popups. No missing-glyph boxes: look at «», the dash in the debug report's title, the “·” of the settings status and the full-width “：（）”. Standing labels stay inside their tile, on at most two lines.
- [ ] **LO-03** [Both] `/charactercodex` and `/charactercodex debug` work the same in every language.
- [ ] **LO-05** [Both] On a Simplified Chinese or Korean client, LO-04's two commands: write down the numbers (the model uses 12 and 15-unit lines there, one character as wide as the line is tall).
- [ ] **LO-06** [Both] Note window on a German or Russian client: each standing label under its icon, a two-line label inside the selected plate; the header, the details, the dates and the gold labels end in “...” when cut; Delete on the left, Cancel and, on the far right, Save sit apart, each wide enough for its text.
- [ ] **LO-07** [Both] Note window on a Simplified Chinese or Korean client: "Standing" clears the status row, the standing labels stay on one line, and the counter, the field and the dates sit apart.
- [ ] **LO-08** [Both] Chat hover in a long language: with a short name the tooltip is 268 wide plus Blizzard's padding (write the width down); a long cross-realm name wraps instead of widening it; a Chinese or Korean note of 400 characters shows about 8 lines ending in “…”.
- [ ] **LO-09** [Both] Unit tooltip: a long note, Latin and Chinese or Korean, fits the tooltip's width and shows about 4 lines.
- [ ] **LO-10** [Both] Settings page in a long language: the toggle, checkbox, radio and word labels wrap inside the column; the paused line wraps with the note count under it, clear of the import block; nothing runs under the scroll bar; the import button is wide enough for its text. Shrink the Options window: the status still clears the import block.
- [ ] **LO-11** [Both] Codex list while paused, in a long language: the strip wraps to two lines and the rows start under it. The empty list in Chinese or Korean with Character Notes loaded grows instead of overlapping Options.
- [ ] **LO-12** [Both] Popups and menu in a long language: the Delete, Discard and import popups fit their text; the disabled entry's tooltip wraps at a normal width (write down how wide).
- [ ] **LO-13** [Both] In every language the player's name in the note window sits at the top of the header.
- [ ] **LO-14** [Both] On a French client: “Supprimer votre note sur Thrall ?” shows a space before the “?”, not a box, and “aujourd’hui” shows its apostrophe.
- [ ] **LO-15** [Both] On a Spanish (Mexico) client: “calabozo mítico+” in the codex list's strip during a Mythic+ run, “Accesorios” in the import hint. On a Spanish (Spain) client: “mazmorra mítica+” and “lista de addons”.
- [ ] **LO-16** [Forever] A battleground on a German client: the strip and the settings status read “Pausiert: PvP-Schlacht” naturally. Write down any line that runs over.

### Accessibility

- [ ] **AX-01** [Both] Take a screenshot of chat and the list with all three standings and view it in greyscale: the check, the bar and the triangle are told apart by shape alone.
- [ ] **AX-02** [Both] At chat font size 12 the chat icon is legible.
- [ ] **AX-03** [Both] Every icon-only control names itself on hover: the standing buttons, the list filters and a row's X.

### Saved data

- [ ] **SV-01** [Both] Notes survive `/reload`, a relog and a client restart, and are the same on every character of the account.
- [ ] **SV-02** [Forever] Exit the game and back up `_forever_/WTF/Account/<account name>/SavedVariables/PlayerCodex.lua`. Copy the `_retail_` file of the same name over it and log in on Forever: every note is there, and `/charactercodex debug` shows "Saved notes come from another client (retail); kept as they are". Exit the game and put the backup back.
- [ ] **SV-03** [Retail] A note on a player from a realm with a space, hyphen or apostrophe in its name (“Argent Dawn”, “Azjol-Nerub”, “Kael'thas”) shows in chat, tooltips and `/charactercodex <name>-<realm>`.
- [ ] **SV-04** [Both] Dates read in your local time (a note saved just now reads "edited today").

### Client behaviour the tests assume

- [ ] **FK-01** [Both] Hover a noted name in chat, then an NPC: the NPC's tooltip has its usual width.
- [ ] **FK-02** [Both] Move the mouse straight from one noted name to the noted name on the next line: the tooltip switches and stays up.
- [ ] **FK-03** [Both] With a 1000-character note, the chat hover shows 7 to 9 lines of it ending in “…”. A long guild name wraps instead of widening the tooltip.
- [ ] **FK-04** [Both] With ElvUI or Prat and Chattynator both installed (two addons listening to the same hover), the hover still shows one Player Codex tooltip.
- [ ] **FK-05** [Both] On every menu of MN-01: no Blizzard section title sits right above the Player Codex divider. Report the menu if one does.
- [ ] **FK-06** [Both] With two popups up at once (Delete in the note window, then a row's Delete in the codex list): each one works, and Esc closes them newest first.

### Other clients and patches

- [ ] **VP-01** [Both] The CurseForge file page lists the release for WoW Forever and Retail, and the CurseForge app offers it on both clients.
- [ ] **VP-02** [Both] On a Classic client, if one is available: Player Codex is not offered or does not load (Classic is not supported).
- [ ] **VP-03** [Retail] When Retail 12.1.7 goes live: CH-01, CH-02, CH-06, IM-04 and SV-03 again (chat name masking and region-unique names change there). If Character Notes then files names under a ruleset instead of a realm, report how `/dump CharacterNotesDB.realm` looks.
- [ ] **VP-04** [Retail] After each Retail patch: if the AddOns list marks Player Codex out of date, the TOC's interface list and the CurseForge game versions need the new patch (a 1.0.x release).

## Before tagging a release

1. Every Must-check item passes on the CurseForge build, on each client it names.
2. Add this version's News entry (version, items, locale keys in all 11 locales) before tagging any release (from 1.1.1 every release shows its news in game; `spec/addon/news_spec.lua` fails while the last entry is not the TOC's version): one entry at the end of `News.RELEASES` in `PlayerCodex/Core/News.lua`, with the same keys in every file under `PlayerCodex/Locales/`. Then check the What's new card in game (WN-01, WN-06).
3. Put the version in the TOC's `## Version:` and a `## <version>, <date>` section first in `CHANGELOG.md` (`## <version> (beta), <date>` for a pre-release), as the README's Development section says; the release type the workflow uploads is the repository variable `CF_RELEASE_TYPE`.
