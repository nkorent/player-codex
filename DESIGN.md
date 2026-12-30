---
name: Player Codex
description: Personal player notes for WoW Forever, drawn in Forever's own stock interface with one added system of three flat status icons.
colors:
  gold: "#ffd100"
  highlight-white: "#ffffff"
  title-ink: "#f2ead8"
  muted-warm: "#a39b8f"
  preview-ink: "#c9c1b2"
  placeholder-ink: "#8f887d"
  source-ink: "#8f877b"
  disabled-grey: "#7f7f7f"
  window-ground: "#171717"
  window-ground-deep: "#0f0f0f"
  title-strip: "#26150b"
  title-strip-deep: "#1f1108"
  metal-outline: "#080808"
  metal-bronze-dark: "#6e4c28"
  metal-bronze: "#8a6c48"
  metal-crest: "#a88c64"
  metal-shade: "#3c2712"
  metal-shade-deep: "#42290b"
  title-rule-crest: "#c8aa78"
  inset-well: "#0a0a0a"
  inset-edge: "#3a2c1a"
  tooltip-edge: "#a88a62"
  tooltip-ground: "rgba(18,18,29,.91)"
  copper: "#7a5232"
  copper-mid: "#604028"
  copper-outline: "#0e0a06"
  popup-ground: "rgba(6,10,13,.93)"
  popup-plate: "#1c1c1e"
  panel-red: "#680202"
  panel-red-deep: "#3e0202"
  panel-rim: "#363337"
  panel-outline: "#0b0e10"
  close-red: "#74170b"
  close-x: "#f0c602"
  selected-plate: "rgba(255,209,0,.08)"
  selected-outline: "rgba(255,209,0,.55)"
  icon-outline: "rgba(13,13,13,.8)"
  status-positive: "#3cb83a"
  status-positive-text: "#6fe064"
  status-neutral: "#eaab22"
  status-neutral-glyph: "#2b1c00"
  status-neutral-text: "#ffcf4a"
  status-negative: "#dc3b2c"
  status-negative-text: "#ff6e5c"
  class-warrior: "#c69b6d"
  class-paladin: "#f48cba"
  class-hunter: "#aad372"
  class-rogue: "#fff468"
  class-priest: "#ffffff"
  class-shaman: "#0070dd"
  class-mage: "#3fc7eb"
  class-warlock: "#8788ee"
  class-druid: "#ff7c0a"
typography:
  header-name:
    fontFamily: "Friz Quadrata (GameFontNormalLarge); board stand-in Marcellus"
    fontSize: "16px"
    fontWeight: 400
    lineHeight: 1.25
  tooltip-title:
    fontFamily: "Friz Quadrata (GameTooltipHeaderText); board stand-in Marcellus"
    fontSize: "14px"
    fontWeight: 400
    lineHeight: 1.25
  title:
    fontFamily: "Friz Quadrata (frame TitleText); board stand-in Marcellus"
    fontSize: "12px"
    fontWeight: 400
    lineHeight: 1.25
    letterSpacing: "0.01em"
  body:
    fontFamily: "Friz Quadrata (GameFontNormal / GameFontHighlight); board stand-in Marcellus"
    fontSize: "12px"
    fontWeight: 400
    lineHeight: "14px"
  label-small:
    fontFamily: "Friz Quadrata (GameFontNormalSmall / GameFontHighlightSmall); board stand-in Marcellus"
    fontSize: "11px"
    fontWeight: 400
    lineHeight: 1.25
  meta:
    fontFamily: "Friz Quadrata (GameFontDisableSmall); board stand-in Marcellus"
    fontSize: "10px"
    fontWeight: 400
    lineHeight: 1.25
  chat:
    fontFamily: "Arial Narrow (ChatFontNormal)"
    fontSize: "14px"
    fontWeight: 400
    lineHeight: 1.28
rounded:
  frame: "0px"
  tooltip: "2px"
  button: "4px"
  status-hit: "4px"
spacing:
  hairline: "1px"
  title-rule: "4px"
  status-gap: "6px"
  frame-edge: "7px"
  button-gap: "8px"
  button-edge: "12px"
  frame-gutter: "14px"
  label-x: "16px"
  titlebar: "20px"
  button-height: "22px"
  row-height: "38px"
components:
  button-panel:
    backgroundColor: "{colors.panel-red}"
    textColor: "{colors.gold}"
    typography: "{typography.body}"
    rounded: "{rounded.button}"
    padding: "0 9px"
    height: "22px"
    width: "84px"
  button-panel-disabled:
    textColor: "{colors.disabled-grey}"
  status-button:
    textColor: "{colors.muted-warm}"
    typography: "{typography.label-small}"
    rounded: "{rounded.status-hit}"
    padding: "6px 0 5px"
    width: "88px"
    size: "28px"
  status-button-selected:
    backgroundColor: "{colors.selected-plate}"
  status-button-selected-negative:
    backgroundColor: "{colors.selected-plate}"
    textColor: "{colors.status-negative-text}"
  note-field:
    backgroundColor: "{colors.inset-well}"
    textColor: "{colors.highlight-white}"
    typography: "{typography.body}"
    padding: "6px 8px"
    height: "80px"
  tooltip:
    backgroundColor: "{colors.tooltip-ground}"
    textColor: "{colors.highlight-white}"
    rounded: "{rounded.tooltip}"
    padding: "7px 10px 9px"
    width: "268px"
  menu-item:
    backgroundColor: "{colors.tooltip-ground}"
    textColor: "{colors.highlight-white}"
    padding: "0 8px"
    height: "18px"
  list-row:
    textColor: "{colors.preview-ink}"
    padding: "0 12px 0 34px"
    height: "38px"
  note-window:
    backgroundColor: "{colors.window-ground}"
    rounded: "{rounded.frame}"
    width: "340px"
    height: "326px"
  list-window:
    backgroundColor: "{colors.window-ground}"
    rounded: "{rounded.frame}"
    width: "420px"
    height: "466px"
  popup:
    backgroundColor: "{colors.popup-ground}"
    rounded: "{rounded.frame}"
    width: "340px"
    height: "164px"
---

# Design System: Player Codex

All sizes in this file are **UI units at UI scale 1.0**, the units the Lua build passes to `SetSize`, `SetPoint` and font objects. The reference board (`design/mockups/index.html`) draws them in CSS px and zooms the game area ×1.2.

Nearly every colour, face and frame part here is Blizzard stock art, inherited from a template or font object. The frame, popup, button, close-button and tooltip values are **observed stock values**, sampled from stock Forever screenshots by `design/mockups/tools/make-board-art.py` and baked into the board-only textures in `design/mockups/img/`. Those textures are a reference for the board only. The addon gets this art from Blizzard templates and ships none of it. The only art Player Codex ships is the codex icon and the three status icon TGAs.

**Clients.** Player Codex supports WoW Forever and Retail (modern mainline). Classic flavors are not supported. The board shows Forever's stock art. On Retail the same Blizzard templates draw Retail's own frame, button and tooltip art automatically. The addon never hard-codes Forever textures, so the observed stock values below describe Forever only. The status icons, layout, copy and localization rules apply identically on both clients.

**M6 visual reference.** The reference board has no M6 art. For M6 (Rating Words, Group Finder, Settings Column) the visual reference is the ASCII sketches in this file, taken from the M6 design (`docs/superpowers/specs/2026-12-02-group-finder-and-marker-style-design.md`), together with the tokens named here.

**M8 and M9 visual reference.** The same holds for M8 (Welcome Card, Callouts, Player Lists, the Group Finder's menu entries, the hidden word boxes) and M9 (Import Block): the ASCII sketches below, from the 2026-12-03 design (`docs/superpowers/specs/2026-12-03-onboarding-lfg-menus-social-lists-design.md`), with the tokens named here.

## Overview

**Creative North Star: "A Page of Forever's Own Interface"**

Player Codex should read as a frame Blizzard shipped. Its windows are stock Forever frames: the metal window frame (a thin bronze bar with chamfered corners), a dark-brown title strip over a bronze rule, a red close button with a yellow X, and a near-black ground. Popups use the copper frame with faceted diamond rivets. Buttons are matte dark red inside a grey metal rim, with gold text. Insets are near-black with a thin bronze edge. Labels are gold Friz over white body text, names are class-coloured, and the GameTooltip is a blue-violet charcoal inside a 2-unit bronze edge. Density is in-game density: 12-unit body text, 22-unit buttons, 38-unit rows. Everything sits close and stays legible over a busy 3D scene.

The system adds one thing: three flat status icons. A green circle with a white check, an amber circle with a dark bar, and a red danger triangle with a white exclamation mark. Each is one solid fill, a thin dark outline and a glyph. The same art appears in the note window, before the name in chat, in both tooltips, on the right-click entry, on each list row and in the Group Finder. Shape carries the meaning and colour confirms it. Since 0.2 the player may also show a rating as a coloured word (Good, Neutral, Bad, or their own), instead of the icon or after it (Rating Words); the word carries the meaning by its text, in the status's lifted hue.

Confirmed rejections: grey AceGUI panels, 2004-era dialog borders, a clickable "[note]" text link in chat (direction contract), and glossy, gradient, ringed or glowing status icons (owner direction).

**Key Characteristics:**
- Stock Blizzard templates provide every frame, button, field, tooltip and menu. Nothing is skinned by hand.
- One codebase for Forever and Retail: each client's templates supply its own frame art, while the status icons, layout, copy and localization stay identical.
- One added asset family: three flat 64×64 status icons, drawn at 12 to 28 units. One added copy family: the rating words, shown in the lifted hues when the player turns words on.
- Gold labels, white body text, warm grey for secondary lines, class colour for player names.
- Status shows where the player already looks (chat, tooltip, menu, Group Finder and, from M8, the player lists), not in popups.
- Selection is Blizzard's checked-button plate, never a glow or a scale-up.
- Order: Cancel then Save on the right, the main action on the far right (1.1.1); Delete on the left; the menu entry appended after a divider. Copy follows Blizzard conventions.

## Colors

The palette is Forever's own: near-black grounds, bronze and copper metal, matte red buttons, a cool translucent tooltip, Blizzard's gold and white for text, plus three flat status hues that never stand alone.

### Primary
- **Blizzard Gold** (`gold`): `NORMAL_FONT_COLOR`. Field labels ("Standing", "Note"), menu headers, panel button text, settings checkbox labels and inline references to the "Codex Note" entry. It is the voice of the interface, not a highlight colour. At low alpha it also forms the selected plate (`selected-plate`, `selected-outline`) and the hover washes.

### Secondary (status system)
- **Status Green** (`status-positive`) with **Lifted Green** (`status-positive-text`): positive. White check.
- **Status Amber** (`status-neutral`) with **Lifted Amber** (`status-neutral-text`): neutral, and the system's caution colour. Its bar glyph is dark (`status-neutral-glyph`), because white would not hold contrast on amber.
- **Status Red** (`status-negative`) with **Lifted Red** (`status-negative-text`): negative. White exclamation mark.
- **Icon Outline** (`icon-outline`): the shared thin dark outline around every icon, so it holds on any chat background.

Icon geometry on a 64 grid (sources `assets/source/status-*.svg`):
- Positive: outline circle r30, fill circle r26.5, check `M19 33 L28 42 L45 23`, stroke 8, round caps and joins.
- Neutral: outline circle r30, fill circle r26.5, bar `M19.5 32 L44.5 32`, stroke 8, round caps.
- Negative: triangle `M32 6 L59 54 L5 54 Z` as outline (stroke 9, round joins), fill triangle `M32 9.5 L56 51.5 L8 51.5 Z` (stroke 4.5 in the fill colour, round joins), exclamation stem 6.5×18 at (28.75, 21) with radius 3.25, and a dot r3.8 at (32, 45.5).

### Tertiary (class colours)
- `RAID_CLASS_COLORS` for player names in the note header, chat, tooltips and list rows (`class-warrior` … `class-druid`). The build reads them from the game API and never hard-codes them. The values match Forever's table and are recorded so the board and any later mockups agree with the game.

### Neutral (observed stock values)
- **Window Ground** (`window-ground` → `window-ground-deep`): the near-black body of `PortraitFrameTemplate` / `ButtonFrameTemplate`. The board adds a faint white bloom at the top left (3.5%).
- **Metal Frame Bar** (`PortraitFrameTemplate` / `ButtonFrameTemplate` NineSlice): a 7-unit bar with chamfered corners (chamfer 5), whose profile runs from the outer edge inward as `metal-outline` (8,8,8) → `metal-bronze-dark` (110,76,40) → `metal-bronze` (138,108,72) → `metal-crest` (168,140,100) → `metal-shade` (60,39,18) → `metal-shade-deep` (66,41,11) → (1,1,1).
- **Title Strip** (`title-strip` → `title-strip-deep`), 20 high, carrying **Title Ink** (`title-ink`), over a 4-unit bronze rule (`#a37b47` → `title-rule-crest` at 35% → `#4b2f10` at 70% → `#020202`).
- **Inset Well** (`inset-well`) with **Inset Edge** (`inset-edge`): `InsetFrameTemplate`, for the note field, list rows, search boxes and the empty state.
- **Tooltip** (`GameTooltip`): a dark outline, a 2-unit bronze edge (`tooltip-edge` on top, (156,120,76) on the sides), a dark gutter fading over 4 units from (2,2,3) to (15,15,25), then **Tooltip Ground** (`tooltip-ground`). The context menu uses the same edge and ground; that value is unverified, because no stock menu capture exists.
- **Copper Popup Frame** (`StaticPopup`): a 6-unit square bar, from the outer edge inward `copper-outline` (14,10,6) → `copper` (122,82,50) → `copper-mid` (96,64,40) → (78,52,32) → (118,79,48) → (21,15,9), on **Popup Ground** (`popup-ground`). Each corner carries an 11-unit faceted diamond rivet: top-left (226,178,128), top-right (160,110,68), bottom-right (86,55,30), bottom-left (122,82,50), outlined in (16,10,5). The title plate is `popup-plate` inside the same copper bar, overlapping the top edge.
- **Panel Red** (`UIPanelButtonTemplate`): a dark outline (`panel-outline`), a 3-unit grey metal rim (top (88,87,90) → (80,79,81) → (68,66,70); sides (62,59,63) → `panel-rim` → (44,41,45); bottom (56,55,56) → (40,36,38) → (26,19,20)), a 1-unit (16,0,0) inner line, then a matte red interior that runs about `panel-red-deep` → `panel-red` → `panel-red-deep` top to bottom, with fine grain.
- **Close Button** (`UIPanelCloseButton`): a chamfered square (chamfer 4) with a (14,8,4) outline, a 2-unit bronze rim (lit top and left (150,120,80) → (110,78,44); shaded bottom and right (110,84,54) → (70,48,24)), a (40,12,6) inner line, a dark-red ground (`close-red` above, (80,17,10) below) and a yellow X (`close-x`) with a (47,20,4) shadow.
- **Highlight White** (`highlight-white`): `HIGHLIGHT_FONT_COLOR`, for body text, note text, menu items and tooltip lines.
- **Warm Muted** (`muted-warm`): secondary lines such as the level · race · class · guild line, unselected status labels, "Added 21 Nov · edited 3 days ago" and the note count.
- **Preview Ink** (`preview-ink`): the one-line note preview in list rows.
- **Placeholder Ink** (`placeholder-ink`) and **Source Ink** (`source-ink`): the empty field's prompt and the "Player Codex" source line in tooltips.
- **Disabled Grey** (`disabled-grey`): `DISABLED_FONT_COLOR`, for the disabled menu entry, search prompts and disabled button text.
- **Link Blue** (`link-blue`, `#66bbff`): the one link Player Codex prints, **[Rate]** at the end of the rate line in chat (1.2.0, TASK-051), the blue the owner's model line (LFG Forever's "[Rate them]") uses.

Chat channel colours are the client's defaults (General/Trade `#ffc0c0`, Guild `#40ff40`, Whisper `#ff80ff`, Say `#ffffff`, System `#ffff00`). Player Codex never changes them.

### Named Rules
**The Shape-First Rule.** Status shows through shape or a word as well as colour: a check in a circle, a bar in a circle, or an exclamation mark in a triangle, or the rating word (Rating Words), or both, as the player chooses. Colour only confirms it. No surface may show status as colour alone, as a plain dot, as an empty marker, or with a glyph from outside these three. Identical custom words for two statuses are the player's own choice and are allowed.

**The Flat Icon Rule.** Every status icon is one solid fill, a thin dark outline and a glyph. No gradient, gloss highlight, metal ring, bevel or glow, at any size or state.

**The Two-Tone Status Rule.** Each status has an icon fill hue and a lifted hue for text. Status text on a dark ground, rating words included, always uses the lifted hue. The icon fill hue is never used for text.

**The Amber Means Caution Rule.** Neutral amber also marks caution states: the counter near its limit and restriction pauses. No other warning colour exists.

## Typography

**Display / Body Font:** Friz Quadrata, through the game's font objects. The board uses Marcellus as a stand-in, with Palatino for digits. The build ships no font.
**Chat Font:** Arial Narrow, through the client's `ChatFontNormal`. Player Codex never sets the chat font.

**Character:** Friz is the game's own engraved, slightly flared humanist face. With the client's 1-unit black shadow it stays legible over any scene. It is the reason the windows read as Blizzard's.

### Hierarchy
- **Header Name** (16, class colour): the player's name at the top of the note window. Nearest object: `GameFontNormalLarge`, recoloured.
- **Tooltip Title** (14): the first tooltip line, the player's name with their status icon. `GameTooltipHeaderText`.
- **Title** (12, Title Ink, 0.01em): the frame title strip ("Codex Note", "Player Codex", "Options"). This is the template's own TitleText.
- **Body** (12, line 14): note text, menu items and button labels. `GameFontHighlight` for white text and `GameFontNormal` for gold. The note field's 14-unit line gives exactly five visible lines in an 80-unit inset.
- **Label Small** (11): status labels, the level · race · class · guild subline, the list preview and settings descriptions. `GameFontHighlightSmall` / `GameFontNormalSmall`.
- **Meta** (10): the character counter, added/edited dates and row dates. `GameFontDisableSmall` or a small object recoloured to Warm Muted.
- **Chat** (14, line 1.28): the client's chat lines. Status icons inside them use `|T…:0|t`, so they follow the chat font height (12 at 14 pt).

The board also uses 13 for list row names and 17 for the settings canvas heading. In the build both come from the nearest stock object, not new sizes.

### Named Rules
**The Gold Label, White Body Rule.** Labels and headers are gold. What the player wrote, and anything they act on in a menu, is white. Secondary facts are Warm Muted. Player names are class colour.

**The No Shipped Font Rule.** Every string uses a Blizzard font object. Never ship or `SetFont` a custom face. Marcellus exists only on the board.

## Layout

Frames are fixed-size and anchored, as in-game windows are. They are movable, remember their position and close on Esc. Nothing in the game reflows.

- **Note window** 340×326. Portrait ring 64 at (−10, −10), overlapping the top-left corner. Close button 22 at (−6, −6) from the top right. Title strip 20. Header text starts at x62, y30. "Standing" label at (16, 76). Status row at (24, 93): three 88-wide hit areas, 6 apart, with 28-unit icons and labels beneath. "Note" label at (16, 154) with the counter right-aligned at 16 from the edge. Inset field from y171, 80 high, 14 from each side. Dates line at y260. Buttons 10 from the bottom, 12 from the edges, Cancel 8 left of Save (1.1.1; Save left of Cancel until 1.1.0). With unsaved changes, Cancel, the close button and Esc show the Discard popup first (1.1.2). A new note by name (1.4.0, TASK-057): the header's name line becomes a name field 20 high from x67 (its art from x62) at y28, ending 8 before Check, which sits 14 from the right at y27; a result line of up to two lines at (62, 50), 264 wide; the body below (Standing to the dates) moves 10 down and the window is 340×336. Share with guild (1.5.0, TASK-058): while Guild sync runs, a `UICheckButtonTemplate` (32) at (12, 251), under the note field, left-aligned with it, labelled "Share with guild"; the dates line and the window move 28 down (340×354, or 340×364 for a new note by name).
- **Note window tabs (1.5.0, TASK-058; the owner, 2026-12-28: "kao tabovi kod lika? 'my notes' i 'guild notes'"):** while Guild sync runs and the guild has notes about the player (never a new note by name nor the tour's practice), `PanelTabButtonTemplate` tabs under the window as the list window's (the first at the window's BOTTOMLEFT +11, +2, the next 3 right of it): "My note" and "Guild notes (N)". Every open starts on My note. Guild notes hides the body (Standing, the status row, Note, the field, Share with guild, the dates, Delete, Save, Cancel) and shows an `InsetFrameTemplate` from (14, 72) to 14 / 40 from the bottom right, holding a `ScrollFrameTemplate` list (the bar only when it scrolls): each guild note, newest first, the head on one line (`GameFontNormalSmall`: the marker label in its lifted hue, two spaces, the author, " · " and the date in Warm Muted), then the whole comment (`GameFontHighlightSmall`, white, wrapping, none when blank), 10 between notes; "History…" bottom right (12, 10) opens the History window. Switching keeps what was typed; My note focuses the field again. Accordions were not chosen: no Blizzard pattern, and the window would jump while the player types.
- **List window** 420×466. Search box at (62, 31), 20 high, in the width Add note… leaves it (1.4.0, TASK-057; 212 wide before, 149 in English now, at least 115 with its art). Add note… ends 8 before the first filter, 102 from the right, at y30. Three 18-unit filter icons top right, 4 apart. Optional restriction strip, 20 high, at y60. Row inset from y86 to 38 above the bottom. Rows are 38 high with the icon 16 at (10, 6), name at x34, date right-aligned, preview at y21. The note count sits bottom left and Options bottom right.
- **Empty list** 420×316 (296 until 1.4.0: the inset now starts under Add note…'s row, at y60, as the list's does), with the empty state centred in the inset (max width 280 for the copy).
- **Settings canvas**: the Blizzard Options frame. Category tree 180 wide on the left; on the right, one column that scrolls inside the canvas (M6, TASK-026; 0.1 used two columns 28 apart), 12 between checkbox rows, labels inset 16, a right gutter of the scroll bar's width (8) plus its gap. The scroll bar shows only when the column is taller than the canvas; nothing crosses the canvas's right edge less the bar's gutter, in any locale.
- **Import confirmation**: a StaticPopup 340 wide, 164 high with three lines (since M9 its height grows with the skip lines, up to the five reasons and the longest addon name: the addon sets no height), with a 30-high title plate overlapping the top edge by 20 and the buttons centred, 10 apart, 14 from the bottom.
- Rhythm: frame edge 7, frame gutter 14, label inset 16, button edge 12, status gap 6, button gap 8.

### Named Rules
**The Button Order Rule.** Destructive actions sit on the left (Delete). In our own windows and cards the main action sits on the far right, with the button that dismisses left of it: Cancel then Save, "Not now" then "Start tour", "Back" then "Next" (1.1.1; until 1.1.0 Save came before Cancel, as in Blizzard's popups). Blizzard's popups keep Blizzard Order: the confirming action first, Cancel second. Our menu entry goes after a divider at the very end, so Blizzard's own entries never move.

## Elevation & Depth

Depth comes from Blizzard's material, not from a shadow scale. Frames lift off the world through the metal bar's own light-to-dark profile and one soft drop. Insets sink with an inner shadow. Tooltips and menus float on their bronze edge and dark gutter. Text carries the client's 1-unit black shadow everywhere. Nothing glows, with one exception from M8: the tour's callouts use Blizzard's own help-tip frame, whose gold glow edge is the game's art for pointing at its interface (Callouts). Player Codex adds no glow of its own, and never to a status icon.

### Shadow Vocabulary
- **Frame drop** (`box-shadow: 0 10px 28px rgba(0,0,0,.6)`): windows and the popup, under the metal or copper bar.
- **Inset sink** (`box-shadow: inset 0 1px 5px rgba(0,0,0,.9)`): `InsetFrameTemplate` wells.
- **Tooltip drop** (`box-shadow: 0 4px 14px rgba(0,0,0,.55)`): GameTooltip. Menus use `0 6px 16px rgba(0,0,0,.55)`.
- **Text shadow** (1-unit black, both diagonals): the font object default.

### Named Rules
**The Stock Art Rule.** Every frame, border, button, field, tooltip and menu must be reproducible from Forever's stock templates and textures. The status icons and the codex icon are the only art Player Codex ships. The board's textures in `design/mockups/img/` are reference only and never ship.

**The Checked-Plate Rule.** Selection is shown the way Blizzard shows a checked button: full colour on a faint gold plate with a gold outline one physical pixel wide (`hairline`). Never a glow, a halo, a drop-shadow or a scale-up.

**The Hairline Rule.** Every outline Player Codex draws itself (the standing plates, the filter toggles' plates and the restriction strip) is one physical pixel wide, not 1 unit, at every UI scale and resolution. A 1-unit line is under one pixel when the UI draws fewer pixels than units (1080 high at UI scale 0.68), and the client then drops a whole side of the plate. The outlines are sized through Blizzard's `PixelUtil` and sized again when the window shows and when the UI scale or the display changes.

## Shapes

Square frames whose metal bar has chamfered corners (5). The copper popup is square-cornered, with faceted diamond rivets at the corners. The only circles are the portrait ring (64, overlapping the top-left corner), the positive and neutral icons, and the round scrollbar thumb. The negative icon is a round-jointed triangle. Buttons have rounded ends (4). Tooltips and menus round to 2. The status hit areas round to 4. The close button is a 22-unit chamfered square (chamfer 4).

## Components

### Buttons (`UIPanelButtonTemplate`)
- **Shape:** rounded ends (4), 22 high, at least 84 wide, padding 9 each side; Delete follows the same 84 minimum. Import buttons: the empty list's at least 200, wider only when its text needs it (its rule stayed when M9 changed its label to "Import from %s"); the settings page's was 200 to 210 until M9 and is now the "Import" button beside the dropdown, `FitToText`, at least 84, 12 after the "?" (TASK-040).
- **Default:** the matte Panel Red interior inside the grey metal rim and dark outline, gold label text.
- **Hover / Active:** brighten (board ×1.28). Pressed darkens (×0.88) and the label drops 1 unit. In the build the template's own highlight and pushed states apply.
- **Disabled:** desaturated and dimmed, with grey text. A disabled button always has a one-line reason: beneath it for the import button (since M9 the reason line under the import row: the paused line, or "To import from other addons, they need to be active in the game during the import." when no supported addon is loaded, each disabled dropdown entry giving its own reason in its tooltip), in its tooltip for the settings page's other controls, the "Show the tour" button included.

### Close Button (`UIPanelCloseButton`)
- 22 units, overlapping the frame's top-right corner at (−6, −6). Hover brightens. On list rows a 16-unit copy is the reveal-on-hover delete.

### Status Icon Button (signature)
- **What:** a 28-unit status icon over its label ("Positive", "Neutral", "Negative", or the rating words while the word shows) in an 88-wide hit area: two lines of Label Small at most, one in zhCN and zhTW. Three of them form a radio group under the gold label "Standing".
- **Idle:** greyed out (`SetDesaturated(true)`, `SetVertexColor(.55,.55,.55)`), label Warm Muted.
- **Hover:** partly lifted (board: 40% grey, 0.85 brightness), label light warm grey (`#d8d0c2`). The build also shows a hover label tooltip.
- **Selected:** full colour on the checked plate (`selected-plate` fill, an inset `selected-outline` one physical pixel wide, radius 4). The label takes the status's lifted hue. No glow and no scale. Exactly one icon is selected, and new notes default to Neutral.
- **Sizes:** 64 source art. 28 in the note window, 22 in the empty state, 18 for list filters, 16 on list rows and in Forever's Group Finder row slots (`Icons.SIZES.row`), 13 in tooltips and menus and in Retail's Group Finder title and applicant slots (`Icons.SIZES.tooltip`), 12 in chat (`|T…:0|t`). From M8: 16 in Recent Allies rows (on the expanded card 16 x the text scale, up to 32), Forever's /who rows and the welcome card's examples (`Icons.SIZES.row`); 13 in Retail's /who rows and in the guild roster's gap (`Icons.SIZES.tooltip`), 12 in that gap for a member on the mobile app.
- **Assets:** `assets/source/status-{positive,neutral,negative}.svg`, shipped as 64×64 TGA: `Media/Status-Positive.tga`, `Media/Status-Neutral.tga`, `Media/Status-Negative.tga`.

### Rating Words (M6)
- **What shows:** two choices in Settings, "Show icon" (on by default) and "Show word" (off by default): icon only (the 0.1 look), word only, or both. At least one stays on: the last checked box is disabled, with the reason "At least one of icon or word stays on." The choice applies to every surface at once; there is no per-surface choice.
- **Which words:** only while the word shows, "Good / Neutral / Bad" (the default) or "My own words".
- **Default words:** Good, Neutral and Bad for positive, neutral and negative, in all 11 locales. Their keys carry the context "rating word" (`Good@@rating word`), so "Neutral" can be translated apart from the status label. While the word is off, text that names a status keeps the status labels ("Positive", "Neutral", "Negative").
- **Own words:** one word per status, at most 12 letters (UTF-8 characters, so 12 CJK glyphs too), with control characters removed and the edges trimmed. An empty word, or one of only spaces, shows the default word. The word is always shown escaped, so a typed `|c`, `|H` or `|T` code shows as text. The same word for two statuses is allowed.
- **Colour:** a rating word shown as a marker (chat, both tooltips, the Group Finder tooltip, frame slots, the right-click entry) is always the status's lifted hue: Lifted Green `6fe064`, Lifted Amber `ffcf4a`, Lifted Red `ff6e5c` (`status-*-text`). Never the fill hue, never gold or white.
- **Chat:** inside the name link, before the name, with one space after the word. ElvUI puts the marker before the link instead (`Bad [Thrallica]:`).

```
icon only:            [●Thrallica]: lfm deadmines
word only:            [Bad Thrallica]: lfm deadmines        "Bad" in ff6e5c
both:                 [●Bad Thrallica]: lfm deadmines
both, own words:      [●Ninja Thrallica]: lfm deadmines     "Ninja" in ff6e5c
```

- **Frame slots** (list rows, Group Finder rows and applicants; the player lists add the whole-word rule of Player Lists, Width): the icon while it shows, and the word right of it (gap 2) while the word shows, in a stock small font object (no `SetFont`). Where a slot has a width budget, a word that does not fit is cut at a whole letter and ends in "…". When the word cannot show at least one letter and "…" within its budget, the slot shows the status icon at its size instead, whatever "Show icon" says: a slot is never colour alone and never empty (Shape-First).
- **Controls keep their icons and colours:** the note window's status buttons and the list's filter toggles show their icons in every mode. Their labels and hover tooltips use the rating word while it shows, else the status labels, in the colours those controls use today: a status button's label is Warm Muted when idle, light warm grey on hover and its lifted hue when selected, on the unchanged checked plate, with idle icons desaturated at vertex 0.55 (Checked-Plate). The word changes only the text. Markers (chat, tooltips, slots) are always in the lifted hue.
- **Fit on every surface:** in every locale, with the widest own word (12 CJK letters), a status button's label wraps within its 88-unit hit area as today and is cut with "…" at a whole letter; the chat hover's second line never runs into its right-hand "edited …" text; the chat hover and the unit tooltip stay at most 268 wide; the right-click entry's text is never cut inside a letter.
- **Old lines:** chat lines already printed keep the marker they were printed with.

### Note Field (`ScrollingEditBoxTemplate` in `InsetFrameTemplate`)
- **Style:** an Inset Well with its bronze edge. White Body text on a 14-unit line, five lines visible, then a `MinimalScrollBar` (8 wide, bronze thumb).
- **Placeholder:** "What should you remember about them?" in Placeholder Ink, with the caret already in the field.
- **Counter:** "104 / 1000" in Meta, Warm Muted. It turns Lifted Amber from 900 and typing stops at 1000. Enter adds a new line.

### Tooltips (`GameTooltip`)
- **Chat hover:** status icon and name in class colour (14). Then the status in its lifted hue with "edited 3 days ago" on the right, the level · race · class · guild line, a 7-unit gap, the note in white, and the source line (codex icon at 12, "Player Codex" in Source Ink). The tooltip is at most 268 wide and the note wraps to about 8 lines with "…".
- **Unit tooltip:** Blizzard's lines unchanged, then a gap, then the status icon (13) and status in its lifted hue on the left with "Player Codex" in Source Ink on the right, then the note truncated to about 4 lines with "…" (shorter than the chat hover, because the unit tooltip already carries Blizzard's lines). With words on, the left shows the rating word, after the icon when both show.
- **Chat hover with words on:** line 1 carries the icon only while the icon shows; line 2 shows the rating word instead of the status label.
- **A word too wide for its line:** a tooltip's status line does not wrap, so a rating word that does not fit beside the line's right text ("edited …", "Player Codex") is cut at a whole letter and ends in "…". Both tooltips stay at most 268 wide; the default words and own words of up to 12 Latin letters are never cut in English.
- **Group Finder tooltip** (M6): see Group Finder below. At most 268 wide, in the chat hover's style.
- **Guild block (1.5.0, TASK-058):** while Guild sync runs, the chat hover and the unit tooltip add the guild's notes after the player's own note (before the chat hover's source line): a gap, "Your guild" in Source Ink, then at most three notes, newest first, each in white and wrapping at the tooltip's edge: the 13-unit icon and the rating word in its lifted hue, the author, ": " and the comment, cut with "…" where the whole would pass three lines of 34 columns (the owner, 2026-12-28: it wraps; a longer note reads in full in its History); "and %d more" in Warm Muted past three. A player only the guild noted gets the guild's rating as the status line (no comment), then the block. In the Group Finder tooltip such a player's line reads the rating and "<author>: <comment>" of the newest guild note.

### Context Menu Entry (`Menu.ModifyMenu`)
- Appended after `CreateDivider()` as a single `CreateButton()`. The entry reads "Codex Note" when no note exists, or "Edit Codex Note" with the player's 13-unit status icon when one does. With words on, the coloured rating word follows the entry's text, and the icon shows only while the icon is on.
- During a match where the name is hidden it is **disabled, not hidden**, and its tooltip explains: "Not available during this match. The player's name is hidden by Blizzard until the match ends."
- Item rows are 18 high, inset 8, with a gold-to-transparent hover wash. The menu frame shares the tooltip edge (unverified, see Colors).
- **Group Finder menus (M8).** The same divider and entry go at the end of Blizzard's Group Finder menus: Retail's search result and applicant menus, Forever's browse row menu. With one character the entry is the single "Codex Note" or "Edit Codex Note" above. With several, "Codex Note" opens a submenu (Blizzard's own submenu arrow and frame) with one entry per character: the escaped name in Highlight White, " · leader" after the leader's name, and the marker as on the single entry (the 13-unit icon before the name while the icon shows, the coloured word after it while the word shows). The leader comes first, then the listing order. Unreadable names collapse into one disabled "Hidden names" entry, last, whose tooltip gives the hidden-name reason above; a Forever name without a surname is a disabled entry with the no-surname reason. Nothing of Blizzard's moves.

```
… Blizzard's entries …
────────────────────────
Codex Note            ▸ ┌───────────────────────────────────┐
                        │ ▲ Thrallica Doomhammer · leader Bad│
                        │   Garrosh Hellscream               │
                        │   Hidden names            (grey)   │
                        └───────────────────────────────────┘
```

### List Window (`ButtonFrameTemplate`, `SearchBoxTemplate`, `ScrollBox`)
- **Search:** an inset 20 high with a magnifier and the prompt "Search notes". It filters names and note text.
- **Filters:** three status icon toggles. All are on by default. They keep their icons whatever the marker choices; with words on, their hover tooltips name the rating words.
- **Rows:** status icon, class-coloured name, compact relative date ("3d ago", "1w ago", "today"), one-line preview in Preview Ink. With words on, the coloured rating word starts the name line, after the icon when both show. With the word only, the word sits at the row's left edge where the icon was, the name follows it on the name line, and the preview starts at the word's left edge: the word and the preview share one left edge. Rows are sorted newest first. Hover adds a gold wash and reveals the 16-unit close-button delete, which asks for confirmation.
- **Restriction strip:** amber-tinted inside an amber outline one physical pixel wide (Hairline Rule), with a pause mark in Lifted Amber: "Chat ratings paused: PvP match. Back when it ends." (M6; it was "Chat icons paused") (the restriction's short name from `Format.RestrictionName`; "Paused while Blizzard restricts addons. Back when it ends." when no restriction is named) It shows only while a restriction is active.
- **Add note… (1.4.0, TASK-057):** `UIPanelButtonTemplate`, `FitToText`, 84 to 133 wide, in the top row 8 before the first filter, in every state (with notes, empty, while Blizzard restricts addons). It opens the note window for a typed name (New Note by Name below). The search box takes the width left, 8 short of it, and keeps at least 110.
- **Footer:** "128 notes" on the left and Options on the right. From 1.3.0, **Share…** (`UIPanelButtonTemplate`, at least 84) 8 left of Options; the count line stops 8 short of it, on one line, and shows the share's line while a share runs and 10 s after (Share and Conflicts below).
- **Tabs (1.5.0, TASK-058; the owner's "odvojeni tab ... guild notes i 'my notes'", and "Received" for notes from others):** Blizzard's `PanelTabButtonTemplate` under the window's bottom edge, the first at TOPLEFT of the window's BOTTOMLEFT (11, 2), each next 3 to the right: **My notes**, **Guild notes** (while Guild sync runs), **Received** (while a received note exists); none while neither. My notes lists notes without a received-list mark, Received the marked ones (with the received lists' row), Guild notes the players the guild noted: the guild's marker, the name in class colour, "<author>, <age>" of the newest guild note in the date column, its comment as the preview, no delete; a click opens the History window. Search and the standing filters narrow every tab; the count line reads "%d notes" for the tab, "%d from your guild" on Guild notes, where Share… hides.
- **Shared mark (1.5.0):** a shared note's row shows Blizzard's guild icon (`achievement_guildperk_havegroup willtravel`, texcoords 0.08 to 0.92) at 12, left of the date, its tooltip "Shared with your guild.".
- **Received lists (1.3.0):** while any received list holds notes, a row under the search box: a `WowStyle1DropdownTemplate` dropdown, 180 wide ("All notes", then each list newest first, "%s, %s: %d notes": the sender, the day, the count), and "Delete these" (`UIPanelButtonTemplate`) 8 after its art. The row takes 40 (the dropdown's art reaches 7 above and 9 under its 25), so the strip and the list start 40 lower. Picking a list shows only its notes; Delete these (enabled only with a list picked) asks first.

### Group Finder (M6)
Markers are regions of Player Codex's own laid over Blizzard's Group Finder rows; Blizzard's text is never edited, and Blizzard's own tooltip rows never get a marker. While Blizzard restricts addons, or with "Show notes in the Group Finder" off, the Group Finder shows no marker and no Player Codex tooltip. A row that had a marker keeps the gap in front of its name until the game next updates that row; on Forever the activity line under the name moves with the name meanwhile.
- **Forever, browse list rows:** a marker slot directly in front of the name: right after the leader crown on group rows, where the name starts on solo rows. Left to right it holds the leader's or solo player's marker, then the member part: a small "+" and the marker of the most severe noted member (negative, then neutral, then positive), as the icon at 16 (`Icons.SIZES.row`) or as the word. The name moves right by the slot and a gap; it narrows only when name and slot do not fit, so a short name stays whole. The activity line under the name stays exactly where Blizzard puts it (it is re-anchored back by the same amount, and put back whenever our slot is not drawn), so nothing reaches the role counts on the right. The slot takes at most 40% of the name's room. A word that does not fit is cut with "…"; the leader part is allotted first, keeping room for the gap, "+", a gap and one row icon while a member is noted (so the member part always shows at least its icon), and the member part gets what is left. The member part is a small "+" (a font string from the same stock small font object as the word, in the member's lifted hue) followed by a marker slot; when its word cannot show one letter and "…", the slot shows the member's status icon (Frame slots, above), so the member part is never "+" alone. Nothing reaches the role counts on the right.

```
group, leader noted:            [crown][▲] Thrallica Doomhammer         role counts
group, leader + member noted:   [crown][▲][+●] Thrallica Doo…           role counts
group, only a member noted:     [crown][+▲] Thrallica Doomhammer        role counts
solo, word only:                Bad Thrallica Doomhammer  Lvl 60 [cls]  solo roles
```

- **Forever, the Player Codex tooltip:** a tooltip of our own (GameTooltip art, made on the first noted listing), placed where it fits fully on screen: directly under Blizzard's group tooltip at the same left edge; else to its right; else to its left. If none of the three fits, it goes under Blizzard's, clamped to the screen; only then may it cover part of Blizzard's. It is placed one frame after Blizzard's tooltip shows, because Blizzard anchors its own only then; on a first hover it can show under Blizzard's for that one frame. It shows only when someone in the listing is noted. The codex icon and "Player Codex" (Source Ink) open it; then, per noted player, the icon (while it shows) and the class-coloured name (Highlight White when the class is unknown or unreadable), with " · leader" after the leader's name, and under it the rating word in its lifted hue, the " · " separator in Warm Muted and the note in Highlight White, cut to 2 lines of about 40 columns with "…". Leader first, then by severity, then by name; at most 5 players, then "and N more". At most 268 wide.

```
┌ Blizzard's group tooltip ──────────────┐
│ Deadmines · 3 members …                │
└────────────────────────────────────────┘
┌────────────────────────────────────────┐
│ [logo] Player Codex                    │
│ ▲ Thrallica Doomhammer · leader        │
│   Bad · "ninja looted the BoE, left…"  │
│ ● Garrosh Hellscream                   │
│   Good · "great healer"                │
└────────────────────────────────────────┘
```

- **Retail, search rows:** the row shows the group's title, not a player, so its marker means "a noted player is in this group": the most severe noted player's marker, right after the title, or right after the voice-chat icon when the listing shows one (that icon follows the title), its icon at 13 (`Icons.SIZES.tooltip`). The title narrows only when title and marker do not fit its room; the lines under it never move.

```
Chill M+ keys, no leavers… ▲         [role counts]  12m
Ara-Kara, City of Echoes
```

- **Retail, search tooltip:** Blizzard's lines unchanged, then a gap and the same Player Codex list.
- **Retail, applicants:** the marker slot in front of the applicant's name, its icon at 13 (`Icons.SIZES.tooltip`); nothing reaches the role icons. Hovering adds the unit tooltip's note block after Blizzard's lines: a gap, the rating | "Player Codex", and the note cut to about 4 lines.

### Player Lists (M8)
Markers are regions of Player Codex's own laid over Blizzard's list rows, drawn through `MarkerSlot` as in Frame slots above; Blizzard's text is never edited. While Blizzard restricts addons, or with "Show ratings in player lists" off, the lists show no marker and no note, and every row is as Blizzard draws it. A row that shows nobody noted keeps Blizzard's own layout, so a pooled row never keeps a stale marker.
- **Recent Allies** (both clients; on Retail also the card view in the social window): a slot directly in front of the name, its icon at 16 (`Icons.SIZES.row`), the word to its right while the word shows. The name moves right by the slot and a 4-unit gap; the level and class after it move with it, and the interaction line under the name stays where Blizzard put it (re-anchored back by the same amount). With a larger text size the card puts the level and class on a row under the name; that row moves with the name too, and the interaction line still stays. On that expanded card the icon scales with the card's text (owner, 2026-12-05): 16 at the default size, 16 x the text scale above it (about 19 at 1.2, never more than twice the default), read from the height of the card's header font as Blizzard sets it, and the shift of the name and of the level and class row grows by the same amount. Both changes are put back the moment the row shows no marker.
- **/who on Forever** (the Who window that `/who` opens): the slot right after the name text, 4 units on, its icon at 16, clear of the invite button. Nothing of Blizzard's moves.
- **/who on Retail** (the Who tab): a slot in front of the name, where the name started, its icon at 13 (`Icons.SIZES.tooltip`). The name moves right and narrows by the slot and a 4-unit gap, so its right edge, and the zone or guild, level and class columns after it, stay where Blizzard put them.
- **Guild member list, roster view:** the status icon alone at 13 (`Icons.SIZES.tooltip`), centred in the 18-unit gap between the class icon and the name, so at least 2 units stay clear on each side. For a member on the mobile app Blizzard moves the presence icon 2 units left, into the gap, which leaves 16: the icon is then 12, still centred and 2 clear on each side (owner, 2026-12-04); every other member keeps 13. It never shows the word, whatever the marker choices: the gap holds no word, and the icon keeps the shape (Shape-First). Two cases show no marker, only the hover note: the compact view (a 4-unit gap), and a roster row without a class icon (a Battle.net club's member or an unknown class), whose name frame starts at the row's left edge with no gap to fill. Hovering a member there adds the note after Blizzard's tooltip, as on every list.
- **Width:** where the slot shares the name's room (Recent Allies, /who), it takes at most 40% of the room Blizzard allows the name, as in the Group Finder, and the name keeps the rest; on Forever's /who the budget is also bounded by the room before the invite button, and in Recent Allies by the row's free room to its right edge (the smaller of the two). With "Show icon" on, a rating word that cannot show whole within the slot's budget is not cut: the status icon shows alone and the room goes back to the name, so a cut word never sits beside a cut name (owner, 2026-12-05). With "Show icon" off the word is cut with "…" to its budget as before, and a word that cannot show one letter and "…" shows the status icon at the slot's size instead (Frame slots, Shape-First): a slot is never empty. This holds for the player lists only; the Group Finder's slots (M6) keep cutting the word beside the icon.
- **Hover:** hovering a noted player's row always shows the note (owner, 2026-12-04). When Blizzard shows its own tooltip for the row, the unit tooltip's note block follows Blizzard's lines: a gap, the rating | "Player Codex", and the note cut to about 4 lines. When Blizzard shows none (as on most /who rows), Player Codex shows the GameTooltip itself, anchored as Blizzard anchors that list's tooltips (else to the row's right, as in the guild list, whose rows name no anchor): a first line with the player's name in Tooltip Title style, escaped, in its class colour when the row gives a readable class and Highlight White otherwise, then the same note block; at most 268 wide, its lines wrapping. An unnoted player never gets a tooltip of ours, and leaving the row hides only a tooltip Player Codex showed. While the lists are paused (restricted, or "Show ratings in player lists" off) hovering adds nothing, even on a row that showed a marker before.

```
Recent Allies:   (●) [▲] Thrallica Doomhammer | 60 | Warrior
                         Grouped in Deadmines · 2 h ago        (stays put)
/who, Forever:   Thrallica Doomhammer [▲]                      [invite]
/who, Retail:    [▲] Thrallica Doom…  Orgrimmar   60  Warrior
guild roster:    60 [cls] ▲ Thrallica Doomhammer      Orgrimmar
```

### Welcome Card (M8)
- **What:** a window of Player Codex's own on the stock frame (`PortraitFrameTemplate` with the codex icon as portrait, as the note window), titled "Player Codex", shown once at the centre of the screen. It is not movable and keeps no position; it is listed in `UISpecialFrames`, so Esc closes it, and Esc and the close button count as Skip.
- **Size:** 360 wide; its texts wrap in a 320-unit column, and the card grows in height for a long translation, never in width.
- **Content, top to bottom:** "Don't get fooled twice." in Header Name style (`GameFontNormalLarge`, gold); two example rows in two columns, as the sketch shows: the first column holds the marker slot (`MarkerSlot`, icon at 16, the word per the player's marker choices) and the name in its class colour from `RAID_CLASS_COLORS` (Kaelthorn a rogue, Mirelle a priest); the second, beside it, holds the example note in Highlight White (`GameFontHighlight`), wrapping in its column. Both rows share one marker column width; the marker slot takes at most 40% of the first column, and a word that cannot show one letter and "…" shows the status icon instead. Then the closing line in Highlight White across the 320-unit column; then the buttons.
- **Buttons:** bottom right, "Not now" then "Start tour" (1.1.1; "Start tour" came first until 1.1.0, and "Not now" was "Skip" until 1.0.1), 8 apart (`UIPanelButtonTemplate`, `FitToText`, at least 84): the main action on the far right (Button Order Rule).
- **Copy:** the examples are translated; the two names are invented and stay as written.

```
┌ Player Codex ───────────────────────────────┐
│ Don't get fooled twice.                     │
│ [▲] Kaelthorn   Took the caster ring as a   │
│                 rogue. Never group again.   │
│ [●] Mirelle     Stayed after the dungeon to │
│                 help finish my quest.       │
│ Next time they whisper you “inv”,           │
│ you'll already know.                        │
│                       [Start tour]   [Skip] │
└─────────────────────────────────────────────┘
```

### What's New Card (M8, TASK-044; 1.3.2, TASK-055)
- **What:** the card that tells a player who already uses Player Codex what a new version added, once, at the first login after the update (and on `/playercodex news`). It is the welcome card's frame (`PortraitFrameTemplate`, the codex portrait, titled "Player Codex", centred, not movable, no position kept, in `UISpecialFrames`), built from the same code, 420 wide from 1.3.2 (360 before); a new player gets the welcome card and the tour instead, never both.
- **Content, top to bottom:** "What's new in Player Codex" in Header Name style (`GameFontNormalLarge`, gold) beside the portrait ring, as the welcome card's line; under it, 4 below, "Version 1.3.2" in Meta (`GameFontDisableSmall`); then from the welcome card's row top (84 under the top, or 14 under the version when a long heading wraps lower) the news in a 366-unit column (`ScrollFrameTemplate`, 20 in; its 8-wide bar hangs 6 right of the column, inside the 20 edge): each item's title in gold Body (`GameFontNormal`), 2 above its text in Highlight White (`GameFontHighlight`), 10 between items. When the card lists several releases (the newest first), each release after the first starts with its "Version 1.3.1" in Meta, 14 under the text above, its first title 4 under it. The card grows in height only, up to 600 (on a 768-high screen); past that the news scrolls, the bar shows, and the mouse wheel over the news scrolls it; each Show starts at the top. No item cap from 1.3.2 (from 1.1.1 to 1.3.1 the login's card held whole releases within seven items).
- **The news itself (1.3.2, the owner):** a title that says what the player gets, in 2 to 7 plain words; then two to four short sentences: what is new, where to find it or what to click (the names the game shows), and what it means for the player. "You", everyday words, no semicolons, none of the code's words for the UI (card, line). 1.3.2's own item recaps: its entry names `recap = "1.2.1"`, so 1.3.1's and 1.3.0's items show again, in their new words, under their versions.
- **Buttons:** bottom right, "Okay" then "Show the tour" on the far right, 8 apart, 12 from the edges (`UIPanelButtonTemplate`, `FitToText`, at least 84): the action that leads on, on the right (the Button Order Rule, as "Start tour" on the welcome card since 1.1.1). Okay, the close button and Esc record the news as seen; Show the tour records it and starts the tour at step 1.
- **Never** in combat, in a battleground or arena, or while Blizzard restricts addons: it waits, and a card a restriction hid comes back when the restriction ends, as the welcome card. While combat is on, its body takes no mouse and its news no wheel.

```
┌ Player Codex ─────────────────────────────────────┐
│ What's new in Player Codex                        │
│ Version 1.3.2                                     │
│ Clearer update notes                            ▲ │
│ This window now explains each change in full:   █ │
│ what is new, where to find it and how it helps  █ │
│ you. Below you'll find the last two updates …   │ │
│ Version 1.3.1                                   │ │
│ Check notes before you import them              │ │
│ When you import notes from another addon, or    │ │
│ someone shares their notes with you, …          ▼ │
│                           [Okay]  [Show the tour] │
└───────────────────────────────────────────────────┘
```

### Tour Card (1.1.0, TASK-047)
- **Look:** each of the eight tour steps is one card built on Blizzard's help-tip frames, `GlowBoxTemplate` with a `GlowBoxArrowTemplate` arrow; where the client lacks either template, a `TooltipBackdropTemplate` box with no arrow. Strata DIALOG, above the note window, the list window and the Options window; it never takes the keyboard.
- **Text, top to bottom, in a 220-unit column of the 268-unit card:** the title (`GameFontNormal`, gold), 4 under it the text (`GameFontHighlight`, white), 6 under that the counter "Step 2 of 8" (`GameFontDisableSmall`), 12 above the buttons; the card grows in height only.
- **Buttons:** bottom right, 12 from the edges: "Next" (on step 8 "Done"), with "Back" 8 to its left from step 2 (`UIPanelButtonTemplate`, `FitToText`, at least 84); the close button (`UIPanelCloseButton`) top right. No step offers Skip.
- **Ring:** a second `GlowBoxTemplate` frame with its background hidden (Blizzard's gold glow border), 6 round what the step is about, strata DIALOG under the card, taking no mouse; it follows a target that moves (read again every 0.2 s). Fallback: a `TooltipBackdropTemplate` box.
- **Placement:** the card goes beside the ring on the first side that fits on screen (right, left, above, below), 8 from it, its arrow at the ring's middle; slid along a side when none fits whole; at the screen's centre with no arrow when there is no ring (the target hidden, such as the minimap button turned off).
- **Example menu (step 1):** a `TooltipBackdropTemplate` frame 160 wide beside the chat frame: the example name (`GameFontNormalSmall`, gold), then "Whisper" and "Invite" (`GameFontDisableSmall`, inert) and "Codex Note" (`GameFontHighlightSmall`, a quest-title highlight on hover), 18-unit rows under the title as tall as it is drawn.

```
                 ┌──────────────────────────────────┐
  ╔══════════╗   │ Rate them                     [x]│
  ║ ◆ ● ▼    ║◄──│ Pick how you rate this player:   │
  ╚══════════╝   │ positive, neutral or negative.   │
                 │ Step 2 of 8                      │
                 │                  [Back]  [Next]  │
                 └──────────────────────────────────┘
```

### Minimap Button (1.1.0, TASK-047)
- **Look:** Blizzard's minimap button art, as LevelingAdvisor's: 31 units, the codex logo (18, round through `TempPortraitAlphaMask`) on `UI-Minimap-Background`, the `MiniMap-TrackingBorder` ring, the zoom button's highlight; on the Minimap's edge, its centre 10 outside it, at the stored angle (default 200 degrees).
- **Behaviour (1.3.3, TASK-056; the owner, 2026-12-13: "lijevi klik mora otvorit codex popis. a desni izbornik", "mislio sam na padajuci izbornik"):** left-click opens or closes the list of notes (also while Blizzard restricts addons), right-click opens the Player Codex menu (not while Blizzard restricts addons), drag moves it round the edge. Tooltip (`ANCHOR_LEFT`): "Player Codex", then "Click: all notes", "Right-click: menu", "Drag: move" in white. Until 1.3.3 a left-click opened the settings and a right-click the list.
- **Menu (1.3.3):** Blizzard's context menu (`MenuUtil.CreateContextMenu`, at the cursor), the items the owner picked: the title "Player Codex"; "All your notes" (opens the list); "Settings" (the settings on Player Codex's page); "Show the tour" (the tour at step 1); "What's new" (the What's new card with the current version's news, as `/playercodex news`); "Report a bug…" (1.5.0: the Report a bug window, never greyed); a divider; "Hide the minimap button" (the switch off), or "Show the minimap button" while the button is hidden (the compartment's menu reaches it then). Player Codex prints only for a slash command, so an item that cannot run now is greyed (disabled-grey) with the reason as its tooltip, in the slash words' text: "Show the tour" in combat ("Paused during combat. Back when it ends."), "What's new" in combat and in a battleground or an arena ("Paused in battlegrounds and arenas. Back when you leave."). Each item checks again when picked.
```
  ┌───────────────────────────┐
  │ Player Codex              │  (title)
  │ All your notes            │
  │ Settings                  │
  │ Show the tour             │
  │ What's new                │
  │ Report a bug…             │
  │ ───────────────────────── │
  │ Hide the minimap button   │
  └───────────────────────────┘
```
- **Switch:** "Show the minimap button" (a fifth toggle under "Show ratings in player lists", on by default; from 1.2.0 under "Ask to rate players who leave your group").
- **Collectors (1.1.1):** the button is named `PlayerCodexMinimapButton`, as LevelingAdvisor's is named, so that addons gathering the minimap's buttons into a bar of their own take it and draw it their way; once one has, Player Codex no longer moves it.
- **Addon Compartment (1.1.1):** Player Codex is also an entry in Blizzard's Addon Compartment (the small button with the count at the minimap's top right, under the calendar button, both clients), with the codex logo, button shown or not. Click and right-click as the button; its tooltip has the same lines without "Drag: move". The menu opens one frame after the right-click, at the cursor, because the compartment's own menu closes every open menu once the entry's click returns (1.3.3).

### Rate Line and Rate Card (1.2.0, TASK-051)
- **The line:** when a party member leaves after 5 minutes together, or you remove them in an instance (from 1.5.2, TASK-060, the owner after a layer swap: "dodaj tih 5 min"; a kick in the open world counts only after the 5 minutes), and the codex has no note on them when they leave (1.3.1, TASK-054, the owner: a rated player gets no line, and no row on the card), one line per player in the default chat frame, in the system colour (`ChatTypeInfo.SYSTEM`, the client's yellow): "Player Codex: " then "%s left your party. Do you want to rate them?" with the name in its class colour (white when unknown), then the link **[Rate]** in Link Blue. It is the owner's model, LFG Forever's "[Rate them]" line; nothing pops up on its own. It is the one line Player Codex prints without a slash command (PRD-NFR-REQ-006 amended), and the one chat link it makes: the rejection of a "[note]" link beside names stands.
- **One player (1.5.0, TASK-058; the owner, 2026-12-28: "ajde napravi da i za jednog igraca otvori popis. nek je same experience"):** one player shows the card too, under "Rate the player who left your group?" (a party's: "Rate the player from your party?"); Note opens the note window. From 1.2.1 to 1.4.x one player opened the note window itself, which a player read as an empty window with no one to rate.
- **The party you leave (1.3.1, TASK-054, the owner: "kada izades iz partija ti, da ti se pojavi poruka s linkom u chatu da rateas party"):** the group ending for you (you leave, are removed, or it disbands) prints one line in place of a line per member, when one member would have had their own: "Player Codex: " then "You left your party. Do you want to rate them?" and **[Rate]** (`|Haddon:PlayerCodex:rateparty:<id>|h`, Link Blue). Its [Rate] opens the same card with every member of that party, sorted by name: the newcomer under 5 minutes too, and a rated player, whose row shows their standing. The heading reads "Rate the players from your party?" ("Rate the player from your party?" for one). The last 20 parties' links work (three until 1.5.0); an older one opens nothing and says "Player Codex no longer keeps this party: it keeps your last 20." in Blizzard's yellow message at the top of the screen (`UIErrorsFrame:AddExternalWarningMessage`), in sight while chat is scrolled up.
- **The card:** opened only by the link, for several players. The welcome card's frame (`PortraitFrameTemplate`, "Player Codex", the codex portrait), 420 wide, movable, its place kept (Store windows `RateCard`), first at the top centre (TOP 0, −250). The heading "Rate the players who left your group?" (gold `GameFontNormal`) beside the portrait ring; then up to five rows, the clicked player first, then the others who got a line in the last hour, newest first. A row: the name (`GameFontHighlight`, class colour) over the note window's details line (`GameFontHighlightSmall`, Warm Muted), each cut on one line; the three status icons at 20 in 28-unit buttons, 4 apart (idle desaturated at .55, hover .85, the chosen one on the gold plate and outline of the Status Icon Button, the rating word as tooltip); then "Note" (`UIPanelButtonTemplate`, at least 84), 8 after them, at the row's right edge. The footer buttons "Cancel" then "Save" at the bottom right, Save the far right (the main action), 8 apart, 12 from the edges (1.2.1; 1.2.0 had one "Close" and saved each click at once). A click on a status chooses it; Save stores each row whose choice differs from its note and closes; Cancel, the close button and Esc store nothing.

```
┌ Player Codex ─────────────────────────────────── x ┐
│ (portrait)  Rate the players who left your group?   │
│ Kaelthorn                     [✓] [▬] [!]   [ Note ] │
│ Level 60 Orc Rogue · <Iron Horde>                    │
│ Mirelle                       [✓] [▬] [!]   [ Note ] │
│ Level 58 Human Priest                                │
│                                            [ Close ] │
└──────────────────────────────────────────────────────┘
```

### Share and Conflicts (1.3.0, TASK-053)
- **Share… menu:** a context menu (`MenuUtil.CreateContextMenu`) on the button: the title "Share %d notes with:" (the notes shown, 500 at most; above 500 a second title "Only the first 500 are shared."), "Party" (disabled outside a party, its tooltip "Not in a party."), "A player…". The button is disabled while Blizzard restricts addons (the paused line as its tooltip), while a share runs (the share's line) and with no note shown ("No notes to share.").
- **The share's line** on the list's count line, in its tone: Warm Muted for "Offered to %s." / "Offered to your party." and "Sharing with %s: %d / %d"; Lifted Green "Shared with %s."; Lifted Amber "%s declined.", "No answer from %s.", "No answer from your party."; Lifted Red "Sharing stopped: %s is offline.".
- **Popups (copper `StaticPopup`):** "Share %d notes with which player?" with an edit box (Share, Cancel; Enter shares, Esc closes); "%s shares %d notes with you." (View, Decline; Esc declines); "Receiving notes from %s…" (Cancel; it shows no running count: a shown popup's text is set once, and the preview follows as soon as the notes are in); "%s stopped sharing." (Okay); the import preview from a player (a window since 1.3.1: Import Preview below) opens "Found %d notes from %s."; "Delete the %d notes you received from %s on %s?" (Delete, Cancel).
- **Conflict page:** the welcome card's frame, 420 wide, movable, its place kept (Store windows `Conflicts`), first at TOP 0, −250. "%d / %d" in the title strip left of the close button; the name in class colour (`GameFontNormalLarge`, white when unknown) beside the portrait ring; then "You:" and "<source>:" lines (gold `GameFontNormal` label, the 16-unit status icon and the rating word in its lifted hue, the comment cut at two lines); then "Rating" and "Note", each with the `UIRadioButtonTemplate` pair "Keep mine" (chosen on every page) and "Take theirs"; at the bottom right "Skip all" then "Next" ("Done" on the last page), 8 apart. Next saves only what was taken.

```
┌ Player Codex ─────────────────────────── 2 / 5 x ┐
│ (portrait)  Thrall-ArgentDawn                     │
│ You:                                              │
│ [✓] Positive  Healed us well.                     │
│ Mirelle:                                          │
│ [!] Negative  Ninja-looted.                       │
│ Rating   (•) Keep mine     ( ) Take theirs        │
│ Note     (•) Keep mine     ( ) Take theirs        │
│                              [ Skip all ] [ Next ]│
└───────────────────────────────────────────────────┘
```

- **Share… for the guild (1.5.0, TASK-058):** while Guild sync runs the Share… menu ends with "Your guild" and "Stop sharing with your guild". Each asks (copper popup, Blizzard's order): "Share the %d notes shown with your guild?" (Share, Cancel) or "Stop sharing the %d notes shown with your guild?" (Stop sharing, Cancel), then marks or unmarks the notes shown.

### History Window (1.5.0, TASK-058)
- **What:** every guild change that reached the player about one character, newest first; opened from a Guild notes row.
- **Frame:** `PortraitFrameTemplate` 340×420, movable, position kept (Store windows `HistoryWindow`), Esc closes. The name in class colour (`GameFontNormalLarge`) at (62, 30), the details under it in Warm Muted, then at (16, 70) "Your guild: %s" or "Your guild: %s (they disagree)", the rating word in its lifted hue.
- **Rows:** an `InsetFrameTemplate` from y92 to 40 above the bottom holds a `ScrollBox` of 68-high rows: the head (`GameFontNormalSmall`, gold) "<date> <time>  <author>  <what>" ("new note", "changed the rating", "changed the note", "removed the note"), "· brought by %s" at the right in Warm Muted (at most 130 wide, cut with "…") when someone other than the author delivered it; under it the icon and word and the comment, at most three lines, ending left of the row's button. Hover adds a gold wash and a `UIPanelButtonTemplate` "Ignore" at the bottom right: a context menu with "Ignore this change" and "Ignore everything from %s" (the deliverer, or the author who brought it), the second asking "Ignore everything %s writes or brings? You can undo this in Settings." (Ignore, Cancel). An ignored change stays once, its head and body in Disabled Grey, "· Ignored" after the head, its button "Undo".
- **Button:** "Your note" or "Write your own note" at the bottom right (12, 10) opens the note window, its details from the newest guild note.

### Report a Bug (1.5.0, TASK-058)
- **What:** the owner, 2026-12-28: a button that reports a bug opens a window with the text to copy, saying to give it to the developer; WoW's chat can't be copied. Opened by "Report a bug…" in the settings (right of "Show the tour", 8 apart, under it 12 down when the row would pass the column) and in the minimap button's menu (under "What's new"), and by `/playercodex debug`; never disabled, in combat and restrictions too.
- **Frame:** `PortraitFrameTemplate` 420×380, the logo portrait, the title "Report a bug", movable, position kept (Store windows `ReportWindow`), first at the centre, Esc closes. "Give this to the developer" (`GameFontNormalLarge`) at (62, 30); at (16, 70) the hint "Copy it with Ctrl+C (Cmd+C on a Mac) and post it on Player Codex's CurseForge page, with what you were doing." (`GameFontHighlightSmall`, Warm Muted, wrapping at 388).
- **Report:** an `InsetFrameTemplate` 8 under the hint to 40 above the bottom holds a `ScrollingEditBoxTemplate` box with a `MinimalScrollBar` (the note window's field): the debug report, its second line "Version: %s". The box takes the focus with the whole text selected; a click or a refocus selects it all again; typing changes nothing.
- **Button:** "Close" at the bottom right (12, 10), `FitToText`, at least 84.

### Import Preview (1.3.1, TASK-054)
- **What:** the owner (2026-12-10) asked that View, and Import, show the notes that will come in, with Import or Cancel. One window serves a shared list (after the notes arrive) and an import from another addon.
- **Frame:** `ButtonFrameTemplate`, 420 × 466 like the list window, the title "Player Codex" and the logo portrait, movable and clamped, its place kept (Store windows `ImportPreview`), first at TOP 0, −120. Esc and the close button close it, as Cancel does.
- **Summary:** the preview's lines (Preview and summary above) in `GameFontHighlight` at 67, −31 beside the portrait, wrapping in the 339 to the edge.
- **List:** the inset from under the summary (at 60 at least) to 38 above the bottom; one 38-high row per note to import, as the list window's rows: the status icon and the rating word as the marker settings say, the name in its class colour (white when unknown) with "(no surname)" where the list marks it, and the note's first line in Preview Ink, cut with "…". No date, no delete, no click: the notes are not saved yet. With nothing new (only conflicts), "Nothing new to import." in Warm Muted at the inset's centre.
- **Buttons:** "Cancel", then "Import" on the far right (our own window: the main action on the right), `UIPanelButtonTemplate`, `FitToText`, at least 84, 8 apart, Import 12 from the right edge and 9 from the bottom.

```
┌ Player Codex ─────────────────────────────── x ┐
│ (portrait)  Found 37 notes from Mirelle.       │
│             30 will be imported.               │
│             5 you already have will be skipped.│
│ ┌────────────────────────────────────────────┐ │
│ │ [✓] Thrall-Kazzak                          │ │
│ │     Great tank                             │ │
│ │ [!] Jaina-Kazzak                           │ │
│ │     Ninja-looted…                          │ │
│ └────────────────────────────────────────────┘ │
│                           [ Cancel ] [ Import ]│
└────────────────────────────────────────────────┘
```

### New Note by Name (1.4.0, TASK-057)
- **What:** the owner (2026-12-22) asked for a way to add a note from the list by typing a character's full name, checked with /who ("igra moze sama prilikom spremanja to provjeriti i onda dodati sama ili izjaviti upozorenje pa se moze opet recheck"); layout A, the name typed into the note window itself.
- **Header:** the name line becomes a name field (`InputBoxTemplate`, at most 64 letters) with **Check** (`UIPanelButtonTemplate`, at least 84) at its right. Its grey prompt (Placeholder Ink) is an example name, Thrall Doomhammer on Forever and Thrall-Draenor on Retail, never translated: a longer prompt did not fit. Under it the result line, Warm Muted, up to two lines; amber (Lifted Amber) for a problem. No Delete: it is a new note.
- **Result line:** before a check the hint ("Type the character's full name." on Forever, "Your own realm when you leave it out." on Retail); "Checking…" while the /who is out, Check and Save disabled; the found character's details line, the name in the field in the game's spelling and class colour; "Not online right now, or the name is misspelled."; "No answer from the server. Try again in a moment." (5 s); "Use the full name, for example Thrall Doomhammer." (Forever without a surname) or "That is not a character name."; while Blizzard restricts addons "Checking paused: PvP match. The name is saved as you typed it." (no /who; the restriction's short name, or "Checking paused while Blizzard restricts addons. The name is saved as you typed it." when none is named). Typing clears it.
- **Save:** checks first unless Check found the name; found saves the class, race, level and guild; not found or no answer asks (popup, Blizzard's order): "Thrall is not online right now, or the name is misspelled. Save the note anyway?" or "Player Codex couldn't check Thrall right now. Save the note anyway?", **Save anyway**, **Check again**, **Cancel**. A name that already has a note opens that note instead, first asking "You already have a note on Thrall. Open it? What you wrote here is discarded." (**Open it**, **Keep editing**) when a standing or a comment was entered. Nothing prints to chat.

### Empty State
- The three status icons at 22, then "Your codex is empty" (14, white), then "Right-click any player, on their portrait or their name in chat, and choose **Codex Note**." (11.5, Warm Muted, "Codex Note" in gold).
- **Import (M9, TASK-040):** the import comes from the first loaded addon in the import dropdown's order: the button "Import from %s" ("Import from Character Notes") and the line "%d notes found in %s" ("42 notes found in Character Notes") in Warm Muted, the addon's name as written; when that addon holds no note, both are absent. With no supported addon loaded there is no button, and the hint "To import from other addons, they need to be active in the game during the import." shows in Warm Muted. While Blizzard restricts addons there is no button either, and the amber paused line shows (no addon is asked, so none is named).

### Settings and Import (Settings canvas, `StaticPopup`)
- One scrolling column (Settings Column below). From 1.3.0 seven toggles: the four below, then "Ask to rate players who leave your group" (1.2.0), "Accept shared notes" (1.3.0) and "Show the minimap button" (1.1.0). Four gold-labelled checkboxes ("Show ratings in chat", "Show notes in player tooltips", "Show notes in the Group Finder" and, from M8, "Show ratings in player lists"), the "How ratings look" section, a status line ("Status Active", amber "Paused: PvP match" while restricted) with the note count ("128 notes") on the line under it, from M8 the "Show the tour" button, and an Import block (from M9, Import Block below).
- The confirmation is the copper StaticPopup with its title plate. It reports before acting, naming the addon: "Found 42 notes in Character Notes." / "39 will be imported." in Lifted Green / "3 you already have will be skipped." in Warm Muted, then a Warm Muted line per further skip reason that has any (Import Block). Buttons: Import, Cancel.

### Settings Column (M6)
- One column inside the Settings canvas, scrolling when it is taller than the canvas: title, rule, the toggles (four from M8), "How ratings look", the status line, the "Show the tour" button (M8) with "Report a bug…" right of it (1.5.0; under it when the row would pass the column), then the Import block. Long translations wrap across the full width; nothing crosses the canvas's right edge less the scroll bar's gutter.
- **Spacing:** checkbox rows 12 apart, the label inset 16, and a right gutter as wide as the scroll bar (8) plus its gap, so nothing runs under the bar. The toggles', checkboxes' and radios' labels are gold `GameFontNormal`, and a disabled checkbox's or radio's label is Disabled Grey; "How ratings look" is a heading in the same style as the import block's "Import from other addons" heading (`GameFontHighlight`); the word boxes' labels (the status labels) are gold `GameFontNormal`.
- **Disabled reasons:** a disabled settings control (checkbox, radio, word box) gives its reason in its tooltip; the import button keeps its reason line beneath it, as before.
- **How ratings look:** "Show icon" previews the three status icons; "Show word" sits under it. The last checked of the two is disabled, with the reason "At least one of icon or word stays on." in its tooltip. The radio pair "Good / Neutral / Bad" (previewing the three words in their lifted hues) and "My own words" is enabled only while the word shows; while the word is off both radios carry the reason "Turn on Show word to choose the words."
- **Word boxes** (`InputBoxTemplate`, 12 letters, stock focus highlight): labelled with the status labels; shown, with their labels, only while "My own words" is selected (M8), and enabled only while the word shows too. Choosing "Good / Neutral / Bad" hides them and the column closes up: everything below moves up by their three rows (96: 12 + 20 each), with no gap, and the scroll range follows, the bar hiding when the column fits again; choosing "My own words" opens the room again. Each box's text is in its status's lifted hue; an empty box shows the default word as a placeholder, in Placeholder Ink (`placeholder-ink`) while the box is enabled and in Disabled Grey while it is disabled. With "My own words" selected and the word off, the boxes stay shown, disabled: a disabled box shows its text in Disabled Grey, cannot take focus, and carries the reason "Turn on Show word to choose the words.". A box that hides while focused loses its focus, and Tab and Shift+Tab move only among shown boxes.
- **Show the tour (M8, TASK-038):** a `UIPanelButtonTemplate` button, "Show the tour" (`FitToText`, at least 84, never wider than the column less the bar's gutter), placed by the column's `relayout()` at label inset 16, 16 under the last status line and 16 above the Import block, so it moves with the word boxes. It starts the tour at step 1, also after it was seen. While Blizzard restricts addons it is disabled with the reason "Paused while Blizzard restricts addons. Back when it ends." in its tooltip, and in combat with "Paused during combat. Back when it ends."; the disabled label is Disabled Grey (Settings Column, Disabled reasons).
- **Typing:** a box never takes focus by itself. Every change is saved at once, cleaned, but the box never rewrites its text while it has focus: it shows the stored, cleaned word when it loses focus, on Enter, or when the word changes elsewhere (typing "Ninja", a space, "looter" keeps the space and saves "Ninja looter"). Enter and Esc clear the box's focus, and Esc in a box never closes the Options window. Tab moves Positive → Neutral → Negative and wraps from Negative to Positive; Shift+Tab moves back.

```
Player Codex
────────────────────────────────────────────────────────
[x] Show ratings in chat
[x] Show notes in player tooltips
[x] Show notes in the Group Finder
[x] Show ratings in player lists
[x] Ask to rate players who leave your group
[x] Show the minimap button

How ratings look
[x] Show icon          ●  ●  ▲
[ ] Show word
      (•) Good / Neutral / Bad     Good  Neutral  Bad
      ( ) My own words
            Positive  [Good guy    ]
            Neutral   [            ]   (grey "Neutral" until typed)
            Negative  [Ninja       ]

Status   Active
         12 notes

[ Show the tour ]

Import from other addons
Copy notes and ratings from another notes addon. Notes you …
Import from [ Character Notes        ▼ ] (?)  [ Import ]
30 notes found in Character Notes                      ▕▒▏ scroll bar only when needed
```

The boxes' three rows are there only while "My own words" is selected; with "Good / Neutral / Bad" the status line sits 16 under "My own words". From M8 the "Show the tour" button sits between the status and the Import block. Since M9 the Import block is the Import Block below.

- **Guild sync (1.5.0, TASK-058):** a toggle between "Accept shared notes" and "Show the minimap button", off by default. Its tooltip (title "Guild sync") says what it does, "You are not in a guild." while so, and "Guild notes come from your guildmates; Player Codex cannot prove who wrote them.".
- **Ignores (1.5.0):** at the column's end, under the import block, shown only while a guildmate or a change is ignored: "Ignored guildmates" (`GameFontNormal`), its dropdown (180×25, its art 8 past each side) and "Stop ignoring" 8 after the art; then 12 lower "Ignored changes", its dropdown ("%s on %s: %s": the author, the player, the rating word) and "Undo". An empty list's dropdown reads "No one ignored" or "No changes ignored" in Disabled Grey; each picks its first entry by itself.

### Import Block (M9)
- **What:** the settings page's import block becomes "Import from other addons": a heading in the style of "How ratings look" (`GameFontHighlight`), a description that wraps across the column, then one row: the label "Import from" (gold `GameFontNormal`), the dropdown, the "?" icon and the "Import" button; and a reason line under the row.
- **Dropdown:** the client's own dropdown template, `WowStyle1DropdownTemplate` (both clients have it; `MenuTemplates.xml`), 180 wide, 16 after the label (the dropdown's background art reaches 8 past each side of the frame and 9 under it; every gap of the row is measured from the art, so the label is 8 clear of it). It lists Character Notes, iWillRemember, Global Ignore List, Blacklist Warden and Personal Player Notes, always in that order and as written, never translated. An entry is enabled only while its addon is loaded on a client it supports; a disabled entry is in Disabled Grey, and its tooltip gives the one reason that applies, with the addon's name: "Paused while Blizzard restricts addons. Back when it ends." while restricted; "%s isn't available on this version of the game." on a client the addon does not support (iWillRemember on Retail); otherwise "%s isn't loaded. Enable it in the AddOns list, type /reload, then import.". The first enabled entry is selected (the player's own pick is kept while it stays enabled); with none enabled, the dropdown shows the first entry in Disabled Grey, never a blank. The dropdown itself is never disabled, so each entry's reason can always be read, also while Blizzard restricts addons.
- **"?" icon:** a 16-unit button, 6 after the dropdown's background art (14 after its frame, so the button never overlaps the art), whose face is the character "?" in gold `GameFontNormal` with the stock button highlight: no texture of our own. Its tooltip (`ANCHOR_RIGHT`, at most 268 wide) is Blizzard's title-plus-body idiom (`GameTooltip_SetTitle`, `SharedTooltipTemplates.lua:128-131`): the title is the block's heading "Import from other addons" in the header font, white, and under it the owner's sentence as one wrapping white body line: "To import from other addons, they need to be active in the game during the import." Being an icon-only control, it always has that tooltip (Accessible controls).
- **Import button:** `UIPanelButtonTemplate`, "Import", `FitToText`, at least 84, 12 after the "?". Wrapped under the dropdown, it sits 8 under the dropdown's art with its left edge on the art's (8 before the frame).
- **Reason line:** "42 notes found in iWillRemember" ("%d notes found in %s") in Lifted Green when above 0, else Warm Muted; the amber "Paused while Blizzard restricts addons. Back when it ends." while restricted; and with no supported addon loaded, the "?" sentence in Warm Muted under a disabled Import button.
- **Tokens:** the label "Import from" gold `GameFontNormal`; the heading `GameFontHighlight`; the reason line and the preview's lines as below; every colour from the tokens above (specs compare through `spec/helpers/design.lua`).
- **Preview and summary:** the preview is a window since 1.3.1 (Import Preview, below), its summary's first line naming the addon ("Found %d notes in %s."), then "%d will be imported." in Lifted Green, then "%d you already have will be skipped." in Warm Muted always (PRD-IMP-REQ-004 lists it unconditionally), and one Warm Muted line per further reason that has any: duplicates, unreadable entries, other players, ignored players without a note (Fixed strings). With nothing new, the report reads "Nothing new to import. All %d notes are already in your codex." when every skipped note is one the codex has, else "Nothing new to import." with the same reason lines, each only above 0. The summary reads "Imported %d notes." and "Skipped %d.".
- **Long text:** in every locale the row fits the 619-unit column; the row's width counts the dropdown's art (label, 16, the 180 frame with 8 of art each side, 6, the "?", 12, the button); if it does not fit on one line, the button moves under the dropdown's art, at the art's left edge, never past the column's edge.

```
Import from other addons
Copy notes and ratings from another notes addon. Notes you …
Import from [ iWillRemember         ▼ ] (?)  [ Import ]
42 notes found in iWillRemember
```

### Copy Conventions
- The window title is "Codex Note" and the list title is "Player Codex". The menu entry is "Codex Note", or "Edit Codex Note" when a note exists.
- The status group is labelled "Standing" and the states are "Positive", "Neutral", "Negative". The field label is "Note". The icons are "status icons" in all copy. The words are "rating words"; settings copy speaks of ratings ("Show ratings in chat", "How ratings look").
- Dates are relative and lower-case: "edited 3 days ago", "Added 21 Nov · edited today". Rows use the compact form ("3d ago").
- Copy explains Blizzard restrictions plainly and promises recovery ("Back when it ends."). It never blames the player.
- **Fixed strings** (enUS source; all go through `L`):
  - **Disabled menu entry, name hidden:** "Not available during this match. The player's name is hidden by Blizzard until the match ends."
  - **Disabled menu entry, no surname (Forever):** "Full name unavailable here. Player Codex needs the full first and last name."
  - **Delete confirmation:** "Delete your note on %s?". Buttons: Delete, Cancel.
  - **Discard confirmation:** "Discard your unsaved changes to %s?". Buttons: Discard, Keep editing.
  - **Row delete tooltip:** "Delete note".
  - **No search results:** "No notes match your search." (Warm Muted, no Import button). When every status filter is off: "Turn on a status filter to see notes."
  - **Import block (M9):** "Import from other addons" (the heading), "Copy notes and ratings from another notes addon. A player you already have in Player Codex keeps your note, unless the addon rates them worse: then it asks you." (1.3.0: before the conflict rule its second sentence promised that notes you have are never overwritten), "Import from" (before the dropdown); the button keeps "Import". The addons' names in the dropdown (Character Notes, iWillRemember, Global Ignore List, Blacklist Warden, Personal Player Notes) are proper names: they are never keys and never translated.
  - **The question-mark hint (M9):** "To import from other addons, they need to be active in the game during the import." (the owner's sentence; also the reason under a disabled Import button and the empty list's hint when no supported addon is loaded).
  - **Import, not loaded (M9):** "%s isn't loaded. Enable it in the AddOns list, type /reload, then import." (a disabled entry's tooltip).
  - **Import, not on this client (M9):** "%s isn't available on this version of the game." (a disabled entry's tooltip, such as iWillRemember on Retail).
  - **Import, found (M9):** "%d notes found in %s" and, in the preview, "Found %d notes in %s." (counted phrases). The empty list's button: "Import from %s".
  - **Preview, more reasons (M9)** (counted phrases, each line only when its count is above 0): "%d duplicates will be skipped.", "%d unreadable entries will be skipped.", "%d from other players will be skipped.", "%d ignored players without a note will be skipped."
  - **Import, restricted:** "Paused while Blizzard restricts addons. Back when it ends." (amber)
  - **Import, nothing new:** "Nothing new to import. All %d notes are already in your codex." when every skipped note is one the codex has, else "Nothing new to import." and the reason lines (M9). Button: Okay.
  - **Import summary:** "Imported %d notes." plus "Skipped %d." Button: Okay.
  - **Slash, no surname (Forever):** "Use the full name, for example /playercodex Thrall Doomhammer."
  - **A note by name (1.4.0, TASK-057):** "Add note…", "Check", "Type the character's full name.", "Your own realm when you leave it out.", "Checking…", "Not online right now, or the name is misspelled.", "No answer from the server. Try again in a moment.", "Use the full name, for example Thrall Doomhammer.", "That is not a character name.", "Checking paused: %s. The name is saved as you typed it.", "Checking paused while Blizzard restricts addons. The name is saved as you typed it.", "You already have a note on %s. Open it? What you wrote here is discarded.", "%s is not online right now, or the name is misspelled. Save the note anyway?", "Player Codex couldn't check %s right now. Save the note anyway?". Buttons: Open it, Keep editing, Save anyway, Check again, Cancel. The prompt's example names are names, not keys.
  - **Slash help:** "Commands:", then "/playercodex <name>: open your note on that character", "/playercodex debug: open a bug report to copy" (1.5.0: the Report a bug window; before, it printed the report), and "/playercodex: open your codex" once the list exists.
  - **Slash replies:** one-line replies start with "Player Codex:" in Blizzard Gold, the text after it in white.
  - **Group Finder tooltip:** "leader", after the leader's name, and "and %d more" for the noted players beyond five (a counted phrase).
  - **Group Finder menus (M8):** "Hidden names", the disabled entry that stands for the unreadable names. The entries reuse "Codex Note", "Edit Codex Note", "leader" and the two disabled-entry reasons above.
  - **Settings toggles (M6, M8):** "Show ratings in chat", "Show notes in the Group Finder", "Show ratings in player lists".
  - **How ratings look (M6):** "How ratings look", "Show icon", "Show word", "Good / Neutral / Bad", "My own words".
  - **Settings disabled reasons (M6):** "At least one of icon or word stays on.", "Turn on Show word to choose the words."
  - **Welcome card (M8):** "Don't get fooled twice.", "Took the caster ring as a rogue. Never group again.", "Stayed after the dungeon to help finish my quest.", "Next time they whisper you “inv”, you'll already know." Buttons: Start tour, Not now. The title reuses "Player Codex"; the example names, Kaelthorn and Mirelle, are invented and are not keys.
  - **Tour (1.1.0, TASK-047):** the titles "Write a note", "Rate them", "Add your note", "Save it", "See it later", "Minimap button", "All your notes", "Settings"; the texts "Right-click any player and choose Codex Note. It works on names in chat, on portraits and in player lists. Try it here: click Codex Note.", "Pick how you rate this player: positive, neutral or negative.", "Write what you want to remember about them.", "Click Save to keep the note. This one is practice, so nothing is kept.", "Your rating shows next to their name in chat, in tooltips, in the Group Finder and in player lists. Hover the name to read your note. In PvP matches, ratings pause until the match ends.", "Click it to see all your notes. Right-click it for a menu with the settings, the tour and what's new. Drag it to move it." (1.3.3), "Every note in one place. Search by name and filter by rating. Type /playercodex to open it any time.", "Choose how ratings look, show or hide the minimap button, and import notes from other addons. Find this page under Options > AddOns > Player Codex.", "Close your note window to continue."; the counter "Step %d of %d"; the buttons "Back", "Next" and "Done". The example menu: "Whisper", "Invite" (and "Codex Note"; the example name Mirelle is not a key). The minimap button: "Show the minimap button" (the settings box), its tooltip "Player Codex", "Click: all notes", "Right-click: menu", "Drag: move" (1.3.3); its menu (1.3.3, TASK-056) "What's new" and "Hide the minimap button", reusing "Player Codex", "All your notes", "Settings", "Show the tour" and "Show the minimap button".
  - **Restart (M8):** "Show the tour" (the settings button) and "/playercodex tour: show the tour again" (the slash help); in combat the button's reason and the command's reply are "Paused during combat. Back when it ends.", while restricted "Paused while Blizzard restricts addons. Back when it ends.".
  - **Share (1.3.0, TASK-053):** "Share…", "Party", "A player…", "Not in a party.", "No notes to share.", "Only the first 500 are shared.", "Share %d notes with:", "All notes", "Delete these", "%s, %s: %d notes", "Share %d notes with which player?", "Share", "%s shares %d notes with you.", "View", "Decline", "Receiving notes from %s…", "%s stopped sharing.", "Found %d notes from %s.", "Delete the %d notes you received from %s on %s?", "Offered to %s.", "Offered to your party.", "Sharing with %s: %d / %d", "Shared with %s.", "%s declined.", "No answer from %s.", "No answer from your party.", "Sharing stopped: %s is offline.", and the setting "Accept shared notes".
  - **Conflict page (1.3.0, TASK-053):** "You:", "%s:", "Rating", "Keep mine", "Take theirs", "Skip all", and in the preview "%d you rate better: you choose."; the page reuses "Note", "Next" and "Done".
  - **Rate line and card (1.2.0, TASK-051):** "%s left your party. Do you want to rate them?", "Rate" (the link), "Rate the players who left your group?" (the card's footer reuses the note window's "Cancel" and "Save", and its rows "Note"), and the setting "Ask to rate players who leave your group". From 1.3.1 (TASK-054) the party's line "You left your party. Do you want to rate them?" and its card's heading "Rate the players from your party?".
  - **What's new card (M8, TASK-044):** "What's new in Player Codex", "Version %s"; the news, rewritten in 1.3.2 (TASK-055; the owner, 2026-12-13, found the old notes too short and unclear; the style the owner approved: a title that says what the player gets, then two to four plain sentences on what is new, where to find it and what it means), each release's titles and texts: 1.0.0: "Your ratings in the Group Finder", "When you look for a group, or players sign up to yours, your rating now shows next to the names of players you have a note on. Hover a name to read your note. To write a note, right-click a group or an applicant and choose Codex Note.", "Your ratings in player lists", "Your ratings now also show in the /who list, in Recent Allies and in your guild's member list. Hover a name in any of them to read your note about that player.", "A short tour of Player Codex", "New to Player Codex, or want a refresher? The tour shows you around in a few steps. Start it any time by typing /playercodex tour, or with Show the tour in the Player Codex settings.", "Ratings pause during PvP", "In PvP matches, and whenever Blizzard restricts addons, ratings in chat and in player lists pause. They come back as soon as it ends. Your notes are never lost, and Codex Note keeps working the whole time.", "Bring your notes from other addons", "Used iWillRemember, Global Ignore List, Blacklist Warden or Personal Player Notes before? You can copy their notes into Player Codex. Go to Options > AddOns > Player Codex and pick the addon under Import from."; 1.1.0: "A clearer, step-by-step tour", "The tour now walks you through Player Codex one step at a time, with Back and Next buttons. It opens each window for you, so you can see everything without another player around. Start it with Show the tour below, or from the settings.", "A minimap button", "A Player Codex button now sits on the edge of your minimap. Click it to see all your notes, or right-click it for a menu with the settings and more. You can drag it around the minimap, or hide it in the settings." (its clicks as they are from 1.3.3); 1.1.1: "Save is now on the right", "In the note window, Save is now the button on the far right, with Cancel to its left. Cancel closes the window without saving anything.", "Player Codex in the addon menu", "Player Codex now also appears in the game's addon menu, behind the small button with a number at the top right of your minimap. If an addon of yours gathers minimap buttons into one bar, the Player Codex button now joins that bar too."; 1.1.2: "No more lost notes", "If you close a note with changes you haven't saved, Player Codex now asks first. Choose Discard to close without saving, or Keep editing to go back to your note. A click on Cancel by mistake no longer loses what you wrote."; 1.2.0: "Rate the players you grouped with", "When someone leaves your party after you've played together for 5 minutes, or you remove them, Player Codex asks in chat if you want to rate them. Click [Rate] in that message to give them a rating. Nothing pops up on its own, and you can turn this off in the settings."; 1.2.1: "Rating made simpler", "Clicking [Rate] for one player now opens the note window, where you pick a rating and can write a note. When several players left, a window lists all of them: pick a rating for each, then click Save."; 1.3.0: "Share your notes with other players", "Open the list of your notes and click Share… to send the notes it shows to your party or to one player. They get an offer and decide whether to take your notes. If you rate a player worse than they do, they are asked which rating to keep.", "Imports ask before changing a rating", "When an import would give a player a worse rating than yours, Player Codex now asks you first, one player at a time. You decide whether to keep your rating or take the new one. If the import rates a player the same as you or better, your note stays as it is."; 1.3.1: "Check notes before you import them", "When you import notes from another addon, or someone shares their notes with you, Player Codex now shows you a list first: every player, their rating and the start of their note. Look it over, then click Import to save them, or Cancel if you don't want them. Nothing is saved until you click Import.", "No questions about players you already rated", "When someone leaves your party, Player Codex asks in chat if you want to rate them. It now skips players you already have a note on, so you only get asked about people who are new to you.", "Rate your whole party at once", "When you leave a party, you now get one message in chat instead of one per player. Click [Rate] in it and a window opens with everyone from that party. Pick a rating for each player and click Save. Players you rated before show their current rating, so you can change it."; 1.3.2: "Clearer update notes", "This window now explains each change in full: what is new, where to find it and how it helps you. Below you'll find the last two updates again, explained in more detail."; 1.3.3 (TASK-056): "One-click notes and a right-click menu", "Clicking the Player Codex button on your minimap now opens the list of all your notes. Right-click it for a small menu where you can open the settings, start the tour, see what's new or hide the button. Player Codex in the game's addon menu, at the top right of your minimap, works the same way, so you can bring the button back from there."; 1.4.0 (TASK-057): "Add a note by typing a name", "Click Add note… in your list of notes and type a character's name. Player Codex checks the name with /who and fills in their class, race, level and guild. If they are not online, you can still save the note."; 1.5.0 (TASK-058): "Share notes with your guild automatically", "Turn on Guild sync in the settings, then tick Share with guild on a note. Guildmates who use Player Codex see it beside their own notes, and you see theirs. It keeps itself up to date: nobody has to send anything.", "Guild notes, their history, and Ignore", "Your list of notes now has tabs: My notes, Guild notes and Received. Click a player in Guild notes to see every change, who wrote it and who brought it to you. If something looks wrong, ignore that change or that guildmate, and undo it later in the settings.", "The command is now /playercodex", "Type /playercodex to open your notes. The old /charactercodex still works.", and (the owner, 2026-12-28) "Guild notes in the note window", "When your guildmates wrote about a player, the note window now has two tabs: My note and Guild notes. Guild notes shows each of their notes in full, and History… shows every change.", "Report a bug in one click", "Something not working? Click Report a bug… in the settings or in the minimap button's menu. The report is already selected: copy it with Ctrl+C and post it on Player Codex's CurseForge page.", "[Rate] always opens the rating window", "Clicking [Rate] in chat now always opens the window with the players to rate, also when there is only one. Player Codex also remembers your last 20 parties, so an older [Rate] still works."; 1.5.1 (TASK-059): "Guild notes about your own characters", "Player Codex now asks the game which members of your guild are your own characters. A guildmate's note about one of them is no longer kept on your other characters, and one kept before is removed.". The names keep their form in every locale (the addons' names as written; Options, AddOns and Import from as the client's menus and the Import block name them; "Import from other addons" and "Minimap button", the Import block's heading and the tour's title, stay keys of their own); the slash help "/playercodex news: show what's new", and the command's replies are the restart's two reasons and, in a battleground or an arena, "Paused in battlegrounds and arenas. Back when you leave." Its buttons reuse "Okay" and "Show the tour"; the title reuses "Player Codex". Every later release's news joins this list with its keys (from 1.1.1 every release has news).
- Popups put the confirming action first (button1) and Cancel second, and close on Esc (`hideOnEscape`).
- Strings are sentence case with no exclamation marks. English (`enUS`) is the source text; every string is localized (see Localization below).

### Localization
- The addon follows the game client's locale (`GetLocale()`, which is the language set in the Battle.net launcher). It ships all 11 WoW client locales: enUS, deDE, frFR, esES, esMX, ptBR, itIT, ruRU, koKR, zhCN, zhTW. A missing key falls back to enUS.
- Text grows up to about 40% in German, French and Russian, and needs a taller line in koKR/zhCN/zhTW. Buttons size to their text (`FitToText`, min width 84). Status labels may wrap to two lines within their 88-unit hit area. Header and body lines truncate with an ellipsis, never overflow a frame.
- A status label wraps to two lines of Label Small: its icon sits 4 from the top of the 56-unit hit area and the label 2 under it. In zhCN and zhTW (a 15-unit line) a label stays on one line, five glyphs at most.
- The gold labels ("Standing", "Note"), the header, the details and the dates line stay on one line and are cut with "..." at the window's right gutter.
- Tooltip notes are cut by columns: a CJK character counts as two, so a CJK line is as long on screen as a Latin one. The chat hover's name line wraps at 268 instead of widening the tooltip.
- In Settings (one scrolling column, M6) the status line wraps across the column, two lines at most, with the note count under it; a check box or radio label wraps to two lines, stopping 16 short of a preview beside it or of the column's edge; the import button widened past 210 for a long label until M9; since M9 the settings "Import" button is `FitToText`, at least 84, and the empty list's at least 200.
- Rating words fit their slot: in Group Finder rows a word is cut with "…" to the slot's budget (12 CJK letters are the widest case); in list rows the word and name share the name line and nothing reaches the date.
- The list's restriction strip wraps to two lines and grows; the empty list grows only when a long translation needs it.
- The settings path in step 5 and in the import news line is written with ">" ("Options > AddOns > Player Codex"), plain ASCII in every locale: the game's fonts have no "→" and drew a box (1.0.1, seen by the owner). The card's curly quotes around “inv” follow each locale's quote style (glossary); where a client font lacks a glyph, the translation uses the client's own quote marks instead.
- From M8: the welcome card's texts wrap in its 320-unit column and a callout's at 220, and both grow in height, never in width; their buttons fit their text. In the player lists, with the icon on, a word that does not fit its slot's room gives way to the icon alone; with the icon off it is cut with "…" to the room (the Group Finder's slots cut it beside the icon); the guild roster shows the icon alone. From M9 the import row keeps inside the column, its button moving under the dropdown when a translation needs the room.
- Line heights are the font's own (`GetLineHeight`, Fonts.xml per alphabet), as Blizzard's own layouts count them; the long and CJK pseudo-locales carry the extra room instead of a taller line.
- Fonts come from the game's font objects, which already switch to the right CJK/Cyrillic faces per locale. Never set a font file.
- Blizzard's own strings (menu entries such as "Copy Character Name", class and race names) come from the client, already localized. Never re-translate them.

## Do's and Don'ts

### Do:
- **Do** build every frame from Blizzard templates (`PortraitFrameTemplate`, `ButtonFrameTemplate`, `UIPanelButtonTemplate`, `UIPanelCloseButton`, `InsetFrameTemplate`, `ScrollingEditBoxTemplate`, `SearchBoxTemplate`, `GameTooltip`, `StaticPopup`, the Settings canvas) so Forever's art arrives on its own.
- **Do** use the same flat status icon art at every size and on every surface where the icon shows: window, chat, tooltips, menu, list, Group Finder, player lists, welcome card.
- **Do** draw rating words in the lifted hues only, escaped, and keep the controls' icons in every mode.
- **Do** show the selected status as full colour on the gold checked plate (`selected-plate` fill, a `selected-outline` one physical pixel wide), with idle icons desaturated at vertex 0.55.
- **Do** write status text in the lifted hue (`status-*-text`), never the icon fill hue.
- **Do** keep the Button Order Rule: Delete on the left, Cancel then Save on the right, the menu entry after a divider at the end; Blizzard Order in popups.
- **Do** disable rather than hide an entry Blizzard's restrictions block, and say why in one line.
- **Do** use amber for every caution state (counter at 900, restriction pauses) and show the restriction strip only while a restriction is active.

### Don't:
- **Don't** use grey AceGUI panels, 2004-era dialog borders, or a "[note]" text link in chat.
- **Don't** give a status icon a gradient, gloss, metal ring, bevel or glow, and don't mark selection with a glow or a scale-up.
- **Don't** show status as colour alone, as a plain dot, or as an empty marker. It is always a check, a bar or an exclamation-mark triangle, or the rating word, or both.
- **Don't** edit Blizzard's Group Finder text or put markers inside Blizzard's own tooltip rows; Player Codex lays its own regions over the rows and adds its own tooltip lines.
- **Don't** edit Blizzard's list rows beyond the allowed re-anchors (Player Lists), and don't move, resize, show or hide a frame a callout points at. Don't call `HelpTip:Show` or reuse Blizzard's tutorial frames.
- **Don't** ship, embed or `SetFont` a custom font. Marcellus is a board stand-in for Friz Quadrata.
- **Don't** hand-skin a frame, button or tooltip that a stock template already draws, don't ship the board's reference textures, and don't hard-code Forever textures (Retail must get its own art from the same templates).
- **Don't** add a second accent colour or a separate warning red. Gold, the three statuses and class colours are the whole palette beyond Forever's neutrals.
