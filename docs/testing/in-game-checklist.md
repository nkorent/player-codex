# In-game checklist

What no automated test can prove. Install the Player Codex beta from CurseForge, then work through **Must-check** first and **Nice-to-check** when you have the setup at hand.

- **Must-check items block the beta.** Any failure there is fixed in a 0.2.x beta.
- **Nice-to-check items** are worth a look; a failure there becomes a follow-up, not a blocker.
- Quotes: text in straight double quotes is what the addon shows, and `tools/check-docs.lua` and its spec check it against the addon's strings; text from Blizzard, what you type, counters and other languages sit in curly quotes (“like this”).
- Each item has an id to quote in a report (`BG-01`) and the clients it applies to: **[Forever]**, **[Retail]** or **[Both]** (run it on each client).
- `luajit tools/check-docs.lua` checks this file's format. A later task adds its items with the next free id of a group and never renumbers.

## Before you start

1. Install the beta: in the CurseForge app pick the beta file, or unpack `PlayerCodex-0.2.1.zip` into `Interface/AddOns/` of `_forever_` and of `_retail_`.
2. In game, type `/console scriptErrors 1` (Lua errors show in a window) and `/console taintLog 1` (the client writes `Logs/taint.log` in its folder, flushed on `/reload` or logout). Turn the log off at the end with `/console taintLog 0`.
3. Note three players you will meet again, one with each standing: positive, neutral and negative.
4. For the Group Finder items, note a few players you see listed there with `/charactercodex <their name>`: a leader, a solo player and a member of someone's group.
5. Report a failure with: the id, the client, what you did, what you saw, a screenshot for anything visual, and the output of `/charactercodex debug`.

## Must-check: test these first on the CurseForge beta

### Battleground run

- [ ] **BG-01** [Forever] Play a full battleground: enter, note a teammate and an enemy from their portraits, fight, finish and leave. No Lua error window appears at any point.
- [ ] **BG-02** [Forever] In the match, right-click a teammate on the party or raid frames, choose **Codex Note**, pick a standing, type a line and Save: the window opens and saves with no error. If the entry is disabled instead, write down its tooltip.
- [ ] **BG-03** [Forever] Target a teammate, then right-click the portrait on your target frame: the same as BG-02.
- [ ] **BG-04** [Forever] Target an enemy player and right-click the target portrait. Either the entry is enabled and saves a note, or it is disabled with "Not available during this match. The player's name is hidden by Blizzard until the match ends." Write down which. No error either way.
- [ ] **BG-05** [Forever] In the match, `/charactercodex debug` shows `PvPMatch=on` on the Restrictions line, "Chat locked (cached): yes" and "Recent errors: none".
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
- [ ] **CH-05** [Both] `/who` with up to three results, and a noted friend coming online: the icon starts each noted name's link text, the link still works, an unnoted name is unchanged.
- [ ] **CH-06** [Both] Hover a noted name: the tooltip shows the status icon and the name in class colour, the standing in its colour with "edited …", the details line, the note in white and "Player Codex" at the bottom. It sits above the chat window, on screen.
- [ ] **CH-07** [Both] Moving off the name hides the tooltip. An unnoted name and an item link show no Player Codex tooltip.

### Unit tooltips

- [ ] **TT-01** [Both] Mouse over a noted player in the world, on the target frame, on a party frame and on a nameplate: Blizzard's lines are unchanged, then the status icon, the standing and "Player Codex", then the note. Unnoted players' tooltips are unchanged.
- [ ] **TT-02** [Both] With a 1000-character note the tooltip shows about four lines of it, ending in “…”. If it is far off (more than five lines, or under three), write down how many characters fit a line.
- [ ] **TT-03** [Both] Your own character, pets and NPCs show no Player Codex lines.

### Debug report and safety net

- [ ] **DB-01** [Both] Outside instances, `/charactercodex debug` prints the client line with its build and interface number, "Secret restrictions", a Restrictions line with every restriction `off`, "Chat locked (cached): no", "Adapters: none" (Blizzard chat; it lists `GroupFinder` on Forever once the Group Finder has been opened, and `GroupFinder Retail` on Retail), "Recent errors: none". After a long session it still reads "Recent errors: none".
- [ ] **DB-02** [Both] A forced failure is caught. Outside instances, paste `/run local s=PlayerCodexDB.settings PlayerCodexDB.settings=setmetatable({},{__index=function() error("Player Codex checklist probe") end}) C_Timer.After(10,function() PlayerCodexDB.settings=s end)`, then within 10 seconds `/say` one line and do nothing else. The line shows as usual and no Lua error window appears. After the 10 seconds `/charactercodex debug` lists the probe's message with a file and line under "Recent errors"; `/reload` clears it. (At worst the probe resets the two settings and the window position, never your notes.)

### Retail smoke test and stock art

- [ ] **RT-01** [Both] The AddOns list shows Player Codex 0.2.1 with its icon, not out of date. On Retail, `/charactercodex debug` shows the 12.x client line.
- [ ] **RT-02** [Both] The note window, the codex list, the settings page and the popups use the client's own art: Forever's bronze frames on Forever, Retail's frames on Retail, with stock buttons, close button and tooltips.
- [ ] **RT-03** [Retail] `/charactercodex <name>` opens the note of a player on your realm, `/charactercodex <name>-<OtherRealm>` another player's.
- [ ] **RT-04** [Retail] A battleground or arena on Retail, with `/console scriptErrors 1` and `/console taintLog 1`: no Lua error (BG-01), the note window from a teammate's portrait (BG-02), the debug report in the match (BG-05), chat untouched during it and decorated again after it (BG-06, BG-07), and no PlayerCodex line in `taint.log` (BG-11).

### Plate edges

- [ ] **PE-01** [Both] Every edge is drawn at any UI scale. In the game's System settings (Graphics), turn on Use UI Scale and set the UI Scale to the smallest (0.64), then to the largest (1.15), then to 0.71. Each time, open a note window and the codex list: the selected standing's gold plate shows all four edges (top, bottom, left and right), and so does each filter toggle of the list; in a battleground or an instance the list's amber strip shows all four too. Drag each window a little at a time across the screen: no edge disappears anywhere and none turns into a double line. Change the UI scale with both windows open: the edges stay. Report any missing or doubled edge with a screenshot and the scale.

### Import from Character Notes

- [ ] **IM-01** [Forever] With your real Character Notes data loaded: Options, AddOns, Player Codex shows "N notes found in Character Notes" in green (N also counts players with a rating and no note, which Character Notes' own window hides); Import shows found, imported and skipped counts; after confirming, the codex list, chat icons and tooltips show the imported notes with the right standings, and names without a surname are marked "(no surname)" in the list. Write down the output of `/dump CharacterNotesDB.realm` (how Character Notes stores Forever names, one bucket per ruleset).
- [ ] **IM-02** [Both] Before importing, give one player a different standing in Player Codex than in Character Notes. After the import, Player Codex keeps its own note.
- [ ] **IM-03** [Both] Import again: "Nothing new to import. All N notes are already in your codex." with one Okay button.
- [ ] **IM-04** [Retail] Character Notes data from two realms (log in on each first): same-realm and cross-realm names import, and right-clicking an imported player shows **Edit Codex Note** with the Character Notes text.

### Text measurements

- [ ] **LO-04** [Both] The layout tests measure text with a model; check it against the client once. Paste `/run for _,t in ipairs({{"GameFontNormal","Delete"},{"GameFontHighlightSmall","Positive"}}) do local f=UIParent:CreateFontString(nil,"ARTWORK",t[1]) f:SetText(t[2]) print(t[1],f:GetStringWidth(),f:GetStringHeight(),f:GetLineHeight()) end` and write down the six numbers. The model says 39.6, 12, 12 and 44, 10, 10. Then `/run local f=UIParent:CreateFontString(nil,"ARTWORK","GameFontNormal") f:SetWidth(50) f:SetText("Delete Delete") print(f:GetStringHeight(),f:GetLineHeight())`: the model says 24 and 12 (two lines). A width more than 10% off, or a two-line height that is not twice the line height, means the model needs a tune (a 0.2.x follow-up for the layout tests).
- [ ] **LO-17** [Both] A comment without spaces. The client may draw a long unbroken word on one line, which would make a tooltip wider than 268. Give one noted player the comment `ABCDEFGHIJABCDEFGHIJABCDEFGHIJABCDEFGHIJABCDEFGHIJABCDEFGHIJABCDEFGHIJABCDEFGHIJABCDEFGHIJABCDEFGHIJ` (the letters A to J ten times: paste it) and another a comment of ordinary words. Paste `/run C_Timer.After(5,function() print(GameTooltip:GetWidth(),GameTooltipTextLeft1:CanNonSpaceWrap()) end)`, then within 5 seconds hover the first player's name in chat; repeat for the second player, then for both players' unit tooltips. On Retail repeat on a search result or an applicant of theirs; on Forever compare their listing's Player Codex tooltip with Blizzard's beside it. The same width for both players means the long word wraps. A larger width, or text past the tooltip's edge, means it does not: report the numbers with a screenshot (a 0.2.x fix).

### How ratings look

- [ ] **MK-01** [Both] Every surface in each look. In Settings, with "Good / Neutral / Bad": icon only (the default), then both ("Show word" on), then word only ("Show icon" off). Each time, your three noted players in say, whisper, guild and a `/who` result, the chat hover, the unit tooltip, the codex list's rows and its filters' tooltips, the note window's standing labels, the right-click entry and the Group Finder (LF-02, PG-01) show the icon, the word or both: one marker per name, the words in green, amber and red. The note window's standing buttons and the list's filters keep their icons in every look.
- [ ] **MK-02** [Both] The same three looks with "My own words" and a word in each box (for example “Ninja” for negative): every surface of MK-01 shows your words. An emptied box shows its default word again, and so do the surfaces.
- [ ] **MK-03** [Both] Chat addons, in each look and with your own words. ElvUI (chat module on) shows the marker before the name's brackets, word only as “Bad [Thrallica]:”. Prat and Chattynator show exactly one marker inside the name link. Hovering a noted name in each of the three shows the note with the rating word.
- [ ] **MK-04** [Both] Glass, in each look: one marker in the name. Hovering a name in Glass shows no note, as in the previous beta (Glass gives addons no hover).
- [ ] **MK-05** [Both] Word only: the rating word in chat has exactly the colour of an ordinary colour code. Player Codex marks its words with the alpha byte `fe` instead of `ff` (OQ-011): `/run print("|cffff6e5cBad|r |cfeff6e5cBad|r")` must print two identical red words. The decorated name still whispers on left-click and opens the menu on right-click.
- [ ] **MK-06** [Both] Own words that look like codes: `|cffNinja`, `|Hx|h`, a single `|` and 12 CJK letters (“忍者忍者忍者忍者忍者忍者”) show as typed, never as a colour, link or icon, in chat, the chat hover, the unit tooltip, the list, the right-click entry and the Group Finder. A word of only spaces shows the default word. After you close Options and open it again, the word box itself still shows `|cffNinja` as typed (write down if it shows a colour instead).
- [ ] **MK-07** [Both] The 12 CJK letters as the negative word, both shown: the chat hover's rating line and the unit tooltip's status line cut the word with “…”, and neither tooltip is wider than with “Bad”. Paste `/run C_Timer.After(5,function() print(GameTooltip:GetWidth()) end)`, then hover within 5 seconds, once with each word, and write down the widths.
- [ ] **MK-08** [Both] On a German or Russian client, with "Show word" on and "Good / Neutral / Bad": chat, the chat hover, the unit tooltip, the list, the right-click entry and the Group Finder show the client's words (German “Gut”, “Neutral”, “Schlecht”; Russian “Хорошо”, “Нейтрально”, “Плохо”), each inside its line and its frame.
- [ ] **MK-09** [Both] With the codex list and a note window open, switch the look and edit a word: both windows relabel at once. Chat lines printed before keep the marker they were printed with; new lines show the new one.

### Settings column

- [ ] **ST-09** [Both] A disabled control still explains itself. With "Show word" off, hover "Show icon" (disabled, checked): the tooltip reads "At least one of icon or word stays on."; hover the two radios and a word box: "Turn on Show word to choose the words.". Turn "Show word" on with "Good / Neutral / Bad" chosen and hover a word box: "Choose My own words to type your own.". The disabled word box shows its tooltip too (the client may skip a disabled box's hover: write down if it does) and a click in it takes no focus and no caret; the tooltip goes when the cursor leaves.
- [ ] **ST-10** [Both] Escape over the settings. In a focused word box one Esc only leaves the box (the Options window stays open); with no box focused, Esc closes Options. With a Player Codex popup up (an import preview, "Nothing new" or the summary), the first Esc closes the popup only. Write down where Esc ranks among the game's own Esc handlers if anything else closes first.
- [ ] **ST-11** [Both] The canvas is the size the column assumes. `/run local c=PlayerCodexSettingsScroll:GetParent() print(c:GetWidth(),c:GetHeight())` prints 665 and 601; write down any other numbers. The column's right edge, the divider and the scroll bar sit inside the canvas, with no sideways scroll, with the Options window at its default size and at the smallest one.
- [ ] **ST-12** [Both] The scroll bar shows only when the column is taller than the canvas (a long language, or the import block with a long reason), the mouse wheel over any part of the column scrolls it, and the bar hides again when the column fits. In English with the import block hidden there is no bar.
- [ ] **ST-13** [Both] Tab in a word box moves to the next box (Good, Neutral, Bad, then Good again), Shift+Tab back; Enter leaves the box and Options stays open. Typing keeps inner spaces: with "My own words" and "Show word" on, type `Ninja looter` in the negative box. The space stays in the box after Tab and after closing and reopening Options. The chat line, the chat hover and the unit tooltip show `Ninja looter` with the space. Clicking a label ("Show icon", "My own words", a toggle's text) toggles its control. Typing a 13th letter is refused, and an emptied box shows its default word in grey again.
- [ ] **ST-14** [Both] At the smallest and at the largest UI scale (OQ-012): the page scrolls only when its column is taller than the canvas, the mouse wheel scrolls it, and no label, box, preview or import line crosses the canvas's right edge or runs under the scroll bar.
- [ ] **ST-15** [Both] On a German or Russian client: LO-10 blocks this beta too. The "Good / Neutral / Bad" radio's preview shows the client's three words beside it, inside the column.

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

## Nice-to-check

### Note window

- [ ] **NW-01** [Both] The window is Blizzard's: the codex icon in the portrait ring, the title "Codex Note", the red close button, red buttons with gold text, the inset note field.
- [ ] **NW-02** [Both] Five lines of text fit the field; the sixth scrolls, the scroll bar appears only then and the text never runs under it. Enter starts a new line.
- [ ] **NW-03** [Both] The placeholder shows with the cursor in the empty field, goes on the first letter and comes back when the field is emptied.
- [ ] **NW-04** [Both] Type 1000 “é”: accepted, the 1001st refused, the counter reads “1000 / 1000” in amber; Save, reopen: all 1000 are kept. Paste a 1200-character text: the field keeps 1000.
- [ ] **NW-05** [Both] Type `|cffff0000red|r`, `|Tinterface\icons\inv_misc_questionmark:0|t` and a single `|` into the field: shown as typed, never as colour or icon, before and after Save, and in the chat hover and the unit tooltip too.
- [ ] **NW-06** [Both] With the field focused, one Esc closes the window without saving. With a Delete or Discard popup up, the first Esc closes the popup only, the second the window.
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
- [ ] **LS-09** [Both] On a character with no notes (or a fresh SavedVariables): the empty state with "Your codex is empty", its hint with "Codex Note" in gold, and no import offer while Character Notes is not loaded.
- [ ] **LS-10** [Both] With the cursor resting on a row, save a note in the note window: the row under the cursor is lit at once, or within a frame.

### Settings

- [ ] **ST-01** [Both] Options, AddOns, Player Codex shows the title where Blizzard's own category titles sit, with the divider under it (on Forever, if the divider is missing nothing errors, only the rule is gone), then one column: three gold toggles ("Show ratings in chat", "Show notes in player tooltips", "Show notes in the Group Finder"); "How ratings look" with the checkboxes "Show icon" (the three status icons beside it) and "Show word", the radios "Good / Neutral / Bad" (the three words beside it) and "My own words", and three word boxes named after the standings; then "Status" with "Active" and the note count under it, and the import block. Nothing runs past the right edge or under the scroll bar. `/fstack` names `PlayerCodexSettingsChatIconsText`.
- [ ] **ST-02** [Both] "Show ratings in chat" off: new chat lines are plain at once; on: ratings again. "Show notes in player tooltips" off: no note lines. "Show notes in the Group Finder" off and on: the box follows (what it does in the Group Finder: LF-08, PG-06). All three survive `/reload` and a relog.
- [ ] **ST-03** [Both] In a battleground the status reads "Paused: PvP match" in amber and "Active" after, without reopening; the toggles and checkboxes still work; the import button is disabled during the match and enabled again after it without a reload; `/charactercodex debug` lists no recent error.
- [ ] **ST-04** [Both] Switching to another category and back, closing and reopening, always shows fresh values, never doubled.
- [ ] **ST-05** [Both] Blizzard's Defaults button changes none of the toggles, checkboxes, radios or words. Decide whether it should turn them back to their defaults (a follow-up if so).
- [ ] **ST-06** [Both] With Character Notes disabled and `/reload`: the import button is disabled with the hint to enable it and reload.
- [ ] **ST-07** [Both] The import preview, the "Nothing new" popup and the summary are legible on the popup background (the green and muted lines too), and Esc closes each.
- [ ] **ST-08** [Both] Open the import preview, then enter a battleground and confirm it inside the match: nothing is imported and no error appears.

### Taint

- [ ] **TN-01** [Both] With `/console taintLog 1`: open the codex list and the settings page in and out of combat, toggle all three toggles, Show icon and Show word, switch the radios and type in a word box, close the settings with Esc and reopen them, search, delete a note and run an import (once while dead too), then `/reload`. `taint.log` has no PlayerCodex line, and Blizzard's own Options (key bindings, Apply) still work.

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
- [ ] **EP-03** [Both] **ElvUI** `/who` and a friend coming online: one icon per noted link. Hovering a noted name shows the note.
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
- [ ] **LO-06** [Both] Note window on a German or Russian client: each standing label under its icon, a two-line label inside the selected plate; the header, the details, the dates and the gold labels end in “...” when cut; Delete, Save and Cancel sit apart, each wide enough for its text.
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

- [ ] **VP-01** [Both] The CurseForge file page lists the beta for WoW Forever and Retail, and the CurseForge app offers it on both clients.
- [ ] **VP-02** [Both] On a Classic client, if one is available: Player Codex is not offered or does not load (Classic is not supported).
- [ ] **VP-03** [Retail] When Retail 12.1.7 goes live: CH-01, CH-02, CH-06, IM-04 and SV-03 again (chat name masking and region-unique names change there). If Character Notes then files names under a ruleset instead of a realm, report how `/dump CharacterNotesDB.realm` looks.
- [ ] **VP-04** [Retail] After each Retail patch: if the AddOns list marks Player Codex out of date, the TOC's interface list and the CurseForge game versions need the new patch (a 0.2.x beta).
