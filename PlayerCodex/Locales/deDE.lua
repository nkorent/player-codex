local _, ns = ...
if not (ns.Locale and ns.Locale.code == "deDE") then return end

-- German (deDE). Terms follow Blizzard's German client (docs/localization/glossary.md).
-- Plural keys: { one = 1; other = 0, 2, 3, ... }. Form of address: "Ihr", "Euch", "Euer",
-- capitalised, as the client writes it; buttons and labels in the infinitive. Restriction
-- names fill "Pausiert: %s" mid-sentence (nouns keep their capital).
ns.Locale.register("deDE", {
  ["%d %s %d@@a date: day, short month name and year"] = "%d. %s %d",
  ["%d %s@@a date: day and short month name"] = "%d. %s",
  ["%d days ago"] = { one = "vor %d Tag", other = "vor %d Tagen" },
  ["%d duplicates will be skipped."] = {
    one = "%d Duplikat wird übersprungen.",
    other = "%d Duplikate werden übersprungen.",
  },
  ["%d from other players will be skipped."] = {
    one = "%d Notiz eines anderen Spielers wird übersprungen.",
    other = "%d Notizen anderer Spieler werden übersprungen.",
  },
  ["%d ignored players without a note will be skipped."] = {
    one = "%d ignorierter Spieler ohne Notiz wird übersprungen.",
    other = "%d ignorierte Spieler ohne Notiz werden übersprungen.",
  },
  ["%d notes"] = { one = "%d Notiz", other = "%d Notizen" },
  ["%d notes found in %s"] = { one = "%d Notiz in %s gefunden", other = "%d Notizen in %s gefunden" },
  ["%d unreadable entries will be skipped."] = {
    one = "%d nicht lesbarer Eintrag wird übersprungen.",
    other = "%d nicht lesbare Einträge werden übersprungen.",
  },
  ["%d weeks ago"] = { one = "vor %d Woche", other = "vor %d Wochen" },
  ["%d will be imported."] = { one = "%d Notiz wird importiert.", other = "%d Notizen werden importiert." },
  -- 1.3.0 (TASK-053): the conflict rule and its pages
  ["%d you rate better: you choose."] = { one = "%d, den Ihr besser bewertet: Ihr entscheidet.", other = "%d, die Ihr besser bewertet: Ihr entscheidet." },
  ["You:"] = "Ihr:",
  ["%s:"] = "%s:",
  ["Keep mine"] = "Meine behalten",
  ["Take theirs"] = "Ihre übernehmen",
  ["Rating"] = "Bewertung",
  ["Skip all"] = "Alle überspringen",
  -- 1.3.0 (TASK-053): the sender's share line
  ["%s declined."] = "%s hat abgelehnt.",
  ["No answer from %s."] = "Keine Antwort von %s.",
  ["No answer from your party."] = "Keine Antwort aus Eurer Gruppe.",
  ["Offered to %s."] = "Angebot an %s gesendet.",
  ["Offered to your party."] = "Angebot an Eure Gruppe gesendet.",
  ["Shared with %s."] = "Mit %s geteilt.",
  ["Sharing stopped: %s is offline."] = "Teilen gestoppt: %s ist nicht mehr online.",
  ["Sharing with %s: %d / %d"] = "Teile mit %s: %d / %d",
  -- 1.3.0 (TASK-053): the toggle and the news
  ["Accept shared notes"] =
    "Geteilte Notizen annehmen",
  ["Share your notes"] =
    "Teilt Eure Notizen",
  ["In the list of notes, Share… sends the notes shown to your party or a player. They choose to take them; a player they rate better is theirs to decide."] =
    "In der Notizliste schickt Teilen… die angezeigten Notizen an Eure Gruppe oder einen Spieler. Sie entscheiden, ob sie sie annehmen; über einen Spieler, den sie besser bewerten, entscheiden sie selbst.",
  ["Imports ask first"] =
    "Importieren fragt zuerst",
  ["When an import rates a player worse than you do, it asks you, one player at a time."] =
    "Bewertet ein importiertes Addon einen Spieler schlechter als Ihr, werdet Ihr gefragt, einen Spieler nach dem anderen.",
  -- 1.3.1 (TASK-054): the news
  ["See what comes in"] =
    "Seht, was hinzukommt",
  ["Before an import or a shared list saves anything, a window lists every note it brings, with Cancel and Import."] =
    "Bevor beim Importieren oder Teilen etwas gespeichert wird, zeigt ein Fenster jede Notiz, die hinzukommt, mit Abbrechen und Importieren.",
  ["Quiet for rated players"] =
    "Ruhe bei bewerteten Spielern",
  ["When a player you already have a note on leaves your party, no line in chat asks to rate them."] =
    "Verlässt ein Spieler, zu dem Ihr schon eine Notiz habt, Eure Gruppe, fragt keine Zeile im Chat nach einer Bewertung.",
  -- 1.3.1 (TASK-054): the party you leave, its line, card heading and news
  ["You left your party. Do you want to rate them?"] =
    "Ihr habt Eure Gruppe verlassen. Möchtet Ihr die Spieler bewerten?",
  ["Rate the players from your party?"] =
    "Möchtet Ihr die Spieler aus Eurer Gruppe bewerten?",
  ["Rate the whole party"] =
    "Die ganze Gruppe bewerten",
  ["When you leave a party, one line in chat asks to rate it, and [Rate] opens a card with everyone who was in it."] =
    "Verlasst Ihr eine Gruppe, fragt eine Zeile im Chat nach einer Bewertung, und [Bewerten] öffnet eine Karte mit allen, die dabei waren.",
  -- 1.3.0 (TASK-053): Share..., its popups and the received lists
  ["Share…"] = "Teilen…",
  ["Share"] = "Teilen",
  ["Party"] = "Gruppe",
  ["A player…"] = "Einem Spieler…",
  ["Not in a party."] = "Ihr seid in keiner Gruppe.",
  ["No notes to share."] = "Keine Notizen zum Teilen.",
  ["Only the first 500 are shared."] = "Nur die ersten 500 werden geteilt.",
  ["All notes"] = "Alle Notizen",
  ["Delete these"] = "Diese löschen",
  ["View"] = "Ansehen",
  ["Decline"] = "Ablehnen",
  ["Receiving notes from %s…"] = "Empfange Notizen von %s…",
  ["%s stopped sharing."] = "%s teilt nicht mehr.",
  ["Found %d notes from %s."] = { one = "%d Notiz von %s gefunden.", other = "%d Notizen von %s gefunden." },
  ["Share %d notes with which player?"] = { one = "Mit welchem Spieler wollt Ihr %d Notiz teilen?", other = "Mit welchem Spieler wollt Ihr %d Notizen teilen?" },
  ["%s shares %d notes with you."] = { one = "%s teilt %d Notiz mit Euch.", other = "%s teilt %d Notizen mit Euch." },
  ["Delete the %d notes you received from %s on %s?"] = { one = "Die %1$d Notiz löschen, die Ihr am %3$s von %2$s erhalten habt?", other = "Die %1$d Notizen löschen, die Ihr am %3$s von %2$s erhalten habt?" },
  ["Share %d notes with:"] = { one = "%d Notiz teilen mit:", other = "%d Notizen teilen mit:" },
  ["%s, %s: %d notes"] = { one = "%s, %s: %d Notiz", other = "%s, %s: %d Notizen" },
  ["%d you already have will be skipped."] = {
    one = "%d bereits vorhandene Notiz wird übersprungen.",
    other = "%d bereits vorhandene Notizen werden übersprungen.",
  },
  ["%dd ago"] = { one = "vor %d T.", other = "vor %d T." },
  ["%dw ago"] = { one = "vor %d Wo.", other = "vor %d Wo." },
  ["%s %s: print the addon's state for a bug report"] =
    "%s %s: gibt den Zustand des Addons für einen Fehlerbericht aus",
  ["%s %s: show the tour again"] = "%s %s: zeigt den Rundgang erneut",
  ["%s <name>: open your note on that character"] = "%s <Name>: öffnet Eure Notiz zu diesem Charakter",
  ["%s adapter off: %s is missing"] = "%s-Adapter aus: %s fehlt",
  ["%s isn't available on this version of the game."] = "%s ist in dieser Spielversion nicht verfügbar.",
  ["%s isn't loaded. Enable it in the AddOns list, type /reload, then import."] =
    "%s ist nicht geladen. Aktiviert es in der Addon-Liste, gebt /reload ein und importiert dann.",
  ["%s: open your codex"] = "%s: öffnet Euren Kodex",
  ["%s:@@a slash reply's prefix: the addon name, then a colon"] = "%s:",
  ["(no surname)"] = "(kein Nachname)",
  ["(unreadable)"] = "(nicht lesbar)",
  ["Active"] = "Aktiv",
  ["Adapters: %s"] = "Adapter: %s",
  ["Added %s"] = "Hinzugefügt: %s",
  ["Apr@@short month name"] = "Apr.",
  ["At least one of icon or word stays on."] = "Symbol oder Wort bleibt immer aktiv.",
  ["Aug@@short month name"] = "Aug.",
  ["Bad@@rating word"] = "Schlecht",
  ["Cancel"] = "Abbrechen",
  ["Chat locked (cached): %s"] = "Chat gesperrt (zwischengespeichert): %s",
  ["Chat ratings paused: %s. Back when it ends."] = "Chat-Bewertungen pausiert: %s. Danach wieder verfügbar.",
  ["Chattynator is loaded without its hyperlink frame: no note on hover there"] =
    "Chattynator ist ohne seinen Link-Rahmen geladen: dort erscheint beim Darüberfahren keine Notiz",
  ["Client: %s (build %s, interface %s)"] = "Client: %s (Build %s, Interface %s)",
  ["Codex Note"] = "Kodex-Notiz",
  ["Commands:"] = "Befehle:",
  ["Copy notes and ratings from another notes addon. A player you already have in Player Codex keeps your note, unless the addon rates them worse: then it asks you."] =
    "Übernehmt Notizen und Bewertungen aus einem anderen Notiz-Addon. Ein Spieler, den Ihr bereits in Player Codex habt, behält Eure Notiz, außer das Addon bewertet ihn schlechter: dann fragt es Euch.",
  ["Dec@@short month name"] = "Dez.",
  ["Delete"] = "Löschen",
  ["Delete note"] = "Notiz löschen",
  ["Delete your note on %s?"] = "Eure Notiz zu %s löschen?",
  ["Discard"] = "Verwerfen",
  ["Discard your unsaved changes to %s?"] = "Nicht gespeicherte Änderungen zu %s verwerfen?",
  ["Don't get fooled twice."] = "Lasst Euch nicht zweimal hereinlegen.",
  ["Edit Codex Note"] = "Kodex-Notiz bearbeiten",
  ["Feb@@short month name"] = "Feb.",
  ["Found %d notes in %s."] = { one = "%d Notiz in %s gefunden.", other = "%d Notizen in %s gefunden." },
  ["Full name unavailable here. Player Codex needs the full first and last name."] =
    "Vollständiger Name hier nicht verfügbar. Player Codex benötigt Vor- und Nachnamen.",
  ["Good / Neutral / Bad"] = "Gut / Neutral / Schlecht",
  ["Good@@rating word"] = "Gut",
  ["Hidden names"] = "Verborgene Namen",
  ["How ratings look"] = "Darstellung der Bewertungen",
  ["Import"] = "Importieren",
  ["Import from"] = "Importieren aus",
  ["Import from %s"] = "Aus %s importieren",
  ["Import from other addons"] = "Aus anderen Addons importieren",
  ["Imported %d notes."] = { one = "%d Notiz importiert.", other = "%d Notizen importiert." },
  ["Jan@@short month name"] = "Jan.",
  ["Jul@@short month name"] = "Juli",
  ["Jun@@short month name"] = "Juni",
  ["Keep editing"] = "Weiter bearbeiten",
  ["Level %d"] = "Stufe %d",
  ["Mar@@short month name"] = "März",
  ["May@@short month name"] = "Mai",
  ["My own words"] = "Eigene Wörter",
  ["Mythic+ dungeon"] = "Dungeon auf Mythisch+",
  ["Negative"] = "Negativ",
  ["Neutral"] = "Neutral",
  ["Neutral@@rating word"] = "Neutral",
  ["Next"] = "Weiter",
  ["Next time they whisper you “inv”, you'll already know."] =
    "Wenn sie Euch das nächste Mal „inv“ flüstern, wisst Ihr schon Bescheid.",
  ["No notes match your search."] = "Keine Notizen passen zu Eurer Suche.",
  ["Not available during this match. The player's name is hidden by Blizzard until the match ends."] =
    "Während dieser Schlacht nicht verfügbar. Blizzard verbirgt den Namen des Spielers bis zum Ende der " ..
      "Schlacht.",
  ["Note"] = "Notiz",
  ["Notes:"] = "Hinweise:",
  ["Nothing new to import."] = "Nichts Neues zu importieren.",
  ["Nothing new to import. All %d notes are already in your codex."] = {
    one = "Nichts Neues zu importieren. %d Notiz ist bereits in Eurem Kodex.",
    other = "Nichts Neues zu importieren. Alle %d Notizen sind bereits in Eurem Kodex.",
  },
  ["Nov@@short month name"] = "Nov.",
  ["Oct@@short month name"] = "Okt.",
  ["Okay"] = "OK",
  ["Options"] = "Optionen",
  ["Paused during combat. Back when it ends."] = "Im Kampf pausiert. Danach wieder verfügbar.",
  ["Paused while Blizzard restricts addons."] = "Pausiert, solange Blizzard Addons einschränkt.",
  ["Paused while Blizzard restricts addons. Back when it ends."] =
    "Pausiert, solange Blizzard Addons einschränkt. Danach wieder verfügbar.",
  ["Paused: %s"] = "Pausiert: %s",
  ["Player Codex"] = "Player Codex",
  ["Player Codex debug"] = "Player Codex – Debug",
  ["Positive"] = "Positiv",
  ["PvP match"] = "PvP-Schlacht",
  ["Recent errors: %s"] = "Letzte Fehler: %s",
  ["Restrictions: %s"] = "Einschränkungen: %s",
  ["Right-click any player, on their portrait or their name in chat, and choose %s."] =
    "Klickt mit der rechten Maustaste auf einen Spieler, auf sein Porträt oder seinen Namen im Chat, und " ..
      "wählt %s.",
  ["Save"] = "Speichern",
  ["Saved notes come from another client (%s); kept as they are"] =
    "Gespeicherte Notizen stammen von einem anderen Client (%s); unverändert behalten",
  ["Search notes"] = "Notizen durchsuchen",
  ["Secret restrictions: %s"] = "Geheime Einschränkungen: %s",
  ["Sep@@short month name"] = "Sept.",
  ["Show icon"] = "Symbol anzeigen",
  ["Show notes in player tooltips"] = "Notizen in Spieler-Tooltips anzeigen",
  ["Show notes in the Group Finder"] = "Notizen im Dungeonbrowser anzeigen",
  ["Show ratings in chat"] = "Bewertungen im Chat anzeigen",
  ["Show ratings in player lists"] = "Bewertungen in Spielerlisten anzeigen",
  ["Show the minimap button"] = "Schaltfläche an der Minikarte anzeigen",
  ["Click: settings"] = "Klick: Einstellungen",
  ["Right-click: all notes"] = "Rechtsklick: alle Notizen",
  ["Drag: move"] = "Ziehen: verschieben",
  -- 1.1.0 (TASK-047): the practice tour and the minimap button
  ["Write a note"] = "Notiz schreiben",
  ["Right-click any player and choose Codex Note. It works on names in chat, on portraits and in player lists. Try it here: click Codex Note."] =
    "Klickt mit der rechten Maustaste auf einen Spieler und wählt Kodex-Notiz. Das geht bei Namen im Chat, bei Porträts und in Spielerlisten. Probiert es hier: Klickt auf Kodex-Notiz.",
  ["Rate them"] = "Bewerten",
  ["Pick how you rate this player: positive, neutral or negative."] =
    "Wählt, wie Ihr diesen Spieler bewertet: positiv, neutral oder negativ.",
  ["Add your note"] = "Notiz ergänzen",
  ["Write what you want to remember about them."] =
    "Schreibt auf, was Ihr Euch über ihn merken wollt.",
  ["Save it"] = "Speichern",
  ["Click Save to keep the note. This one is practice, so nothing is kept."] =
    "Klickt auf Speichern, um die Notiz zu behalten. Das hier ist nur eine Übung, es wird nichts behalten.",
  ["See it later"] = "Später wiedererkennen",
  ["Your rating shows next to their name in chat, in tooltips, in the Group Finder and in player lists. Hover the name to read your note. In PvP matches, ratings pause until the match ends."] =
    "Eure Bewertung steht neben dem Namen im Chat, in Tooltips, im Dungeonbrowser und in Spielerlisten. Fahrt mit der Maus über den Namen, um Eure Notiz zu lesen. In PvP-Partien pausieren die Bewertungen bis zum Ende der Partie.",
  ["Minimap button"] = "Minikartensymbol",
  ["Click it to open the settings. Right-click it to see all your notes. Drag it to move it."] =
    "Klickt darauf, um die Einstellungen zu öffnen. Ein Rechtsklick zeigt alle Eure Notizen. Zieht es, um es zu verschieben.",
  ["All your notes"] = "Alle Eure Notizen",
  ["Every note in one place. Search by name and filter by rating. Type /charactercodex to open it any time."] =
    "Alle Notizen an einem Ort. Sucht nach Namen und filtert nach Bewertung. Mit /charactercodex öffnet Ihr sie jederzeit.",
  ["Settings"] = "Einstellungen",
  ["Choose how ratings look, show or hide the minimap button, and import notes from other addons. Find this page under Options > AddOns > Player Codex."] =
    "Legt fest, wie Bewertungen aussehen, blendet das Minikartensymbol ein oder aus und importiert Notizen aus anderen Addons. Diese Seite findet Ihr unter Optionen > Addons > Player Codex.",
  ["Close your note window to continue."] = "Schließt Euer Notizfenster, um fortzufahren.",
  ["Step %d of %d"] = "Schritt %d von %d",
  ["Back"] = "Zurück",
  ["Done"] = "Fertig",
  ["Not now"] = "Später",
  ["Whisper"] = "Flüstern",
  ["Invite"] = "Einladen",
  ["A clearer tour"] = "Ein klarerer Rundgang",
  ["Step by step, with Back and Next. It opens each window for you. Show the tour below, or in Options."] =
    "Schritt für Schritt, mit Zurück und Weiter. Er öffnet jedes Fenster für Euch. Startet ihn unten oder in den Optionen.",
  ["Click it for the settings, right-click it for all your notes. You can hide it in Options."] =
    "Klick öffnet die Einstellungen, Rechtsklick alle Eure Notizen. In den Optionen könnt Ihr es ausblenden.",
  ["Save on the right"] = "Speichern jetzt rechts",
  ["In the note window, Save is now on the far right and Cancel left of it. Cancel closes without saving."] =
    "Im Notizfenster steht Speichern jetzt ganz rechts, Abbrechen links daneben. Abbrechen schließt ohne zu speichern.",
  ["Addon list on the minimap"] = "Addonliste an der Minikarte",
  ["Player Codex is also listed behind the small button with a number at the minimap's top right. Addons that gather minimap buttons now take its button too."] =
    "Player Codex steht auch in der Liste hinter dem kleinen Knopf mit einer Zahl oben rechts an der Minikarte. Addons, die Minikartensymbole sammeln, nehmen jetzt auch sein Symbol auf.",
  ["No lost notes"] = "Keine verlorenen Notizen",
  ["Closing a note with unsaved changes now asks first, so a misclick on Cancel loses nothing."] =
    "Schließt Ihr eine Notiz mit nicht gespeicherten Änderungen, werdet Ihr jetzt erst gefragt. Ein Fehlklick auf Abbrechen kostet nichts mehr.",
  -- 1.2.0 (TASK-051): its news
  ["Rate your group"] = "Bewertet Eure Gruppe",
  ["When someone leaves your party after 5 minutes, or you remove them, a line in chat asks if you want to rate them. Turn it off in Options."] =
    "Verlässt jemand nach 5 Minuten Eure Gruppe oder entfernt Ihr ihn, fragt eine Zeile im Chat, ob Ihr ihn bewerten möchtet. In den Optionen könnt Ihr das abschalten.",
  -- 1.2.1 (TASK-052): its news
  ["Rate with Save"] = "Bewerten mit Speichern",
  ["[Rate] for one player opens the note window. For several, pick each rating, then click Save."] =
    "[Bewerten] bei einem einzelnen Spieler öffnet das Notizfenster. Bei mehreren wählt Ihr jede Bewertung und klickt dann auf Speichern.",
  -- 1.2.0 (TASK-051): the rate line in chat
  ["%s left your party. Do you want to rate them?"] =
    "%s hat Eure Gruppe verlassen. Möchtet Ihr diesen Charakter bewerten?",
  ["Rate"] = "Bewerten",
  -- the rate card
  ["Rate the players who left your group?"] =
    "Möchtet Ihr die Spieler bewerten, die Eure Gruppe verlassen haben?",
  -- the rate line's setting
  ["Ask to rate players who leave your group"] = "Bewertung anbieten, wenn Spieler Eure Gruppe verlassen",
  ["Show the tour"] = "Rundgang anzeigen",
  ["Show word"] = "Wort anzeigen",
  ["Skipped %d."] = { one = "%d übersprungen.", other = "%d übersprungen." },
  ["Standing"] = "Einstellung",
  ["Start tour"] = "Rundgang starten",
  ["Status"] = "Status",
  ["Stayed after the dungeon to help finish my quest."] =
    "Ist nach dem Dungeon geblieben, um mir bei meiner Quest zu helfen.",
  ["To import from other addons, they need to be active in the game during the import."] =
    "Damit Ihr aus anderen Addons importieren könnt, müssen sie während des Imports im Spiel aktiv sein.",
  ["Took the caster ring as a rogue. Never group again."] =
    "Hat als Schurke den Zaubererring genommen. Nie wieder in eine Gruppe.",
  ["Turn on Show word to choose the words."] = "Aktiviert „Wort anzeigen“, um die Wörter zu wählen.",
  ["Turn on a status filter to see notes."] = "Aktiviert einen Statusfilter, um Notizen zu sehen.",
  ["Use the full name, for example /charactercodex Thrall Doomhammer."] =
    "Gebt den vollständigen Namen ein, zum Beispiel /charactercodex Thrall Doomhammer.",
  ["What should you remember about them?"] = "Was möchtet Ihr Euch zu diesem Charakter merken?",
  ["%s %s: show what's new"] = "%s %s: zeigt die Neuerungen",
  ["A short tour"] = "Ein kurzer Rundgang",
  ["Group Finder"] = "Dungeonbrowser",
  ["Ratings during PvP"] = "Bewertungen im PvP",
  ["In PvP matches and while Blizzard restricts addons, ratings in chat and in the lists pause and come back when it ends. Your notes stay, and Codex Note still works."] =
    "In PvP-Schlachten und solange Blizzard Addons einschränkt, pausieren die Bewertungen im Chat und in den Listen und kehren danach zurück. Eure Notizen bleiben erhalten, und Kodex-Notiz funktioniert weiterhin.",
  -- TASK-043: 1.0.0's fifth news item (its title reuses "Import from other addons")
  ["iWillRemember, Global Ignore List, Blacklist Warden and Personal Player Notes: Options > AddOns > Player Codex > Import from."] =
    "iWillRemember, Global Ignore List, Blacklist Warden und Personal Player Notes: Optionen > Addons > Player Codex > Importieren aus.",
  ["Paused in battlegrounds and arenas. Back when you leave."] =
    "In Schlachtfeldern und Arenen pausiert. Danach wieder verfügbar.",
  ["New to Player Codex, or want a refresher? /charactercodex tour, or Show the tour in Options."] =
    "Neu bei Player Codex oder wollt Ihr Euer Wissen auffrischen? /charactercodex tour oder „Rundgang anzeigen“ in den Optionen.",
  ["Player lists"] = "Spielerlisten",
  ["Ratings now show in /who, Recent Allies and your guild's member list too. Hover a name to read your note."] =
    "Bewertungen stehen jetzt auch in /who, in „Kürzliche Verbündete“ und in der Mitgliederliste Eurer Gilde. Fahrt mit der Maus über einen Namen, um Eure Notiz zu lesen.",
  ["Version %s"] = "Version %s",
  ["What's new in Player Codex"] = "Neu in Player Codex",
  ["Your ratings show next to names in the Group Finder; hover a name for your note. Right-click a group or an applicant and choose Codex Note."] =
    "Eure Bewertungen stehen im Dungeonbrowser neben den Namen; fahrt mit der Maus über einen Namen, um Eure Notiz zu sehen. Klickt mit der rechten Maustaste auf eine Gruppe oder einen Bewerber und wählt Kodex-Notiz.",
  ["Your codex is empty"] = "Euer Kodex ist leer",
  ["and %d more"] = { one = "und %d weiterer", other = "und %d weitere" },
  ["boss encounter"] = "Bosskampf",
  ["chat lockdown"] = "Chat-Sperre",
  ["edited %s"] = "bearbeitet: %s",
  ["edited %s@@chat hover: when the note was last changed (today, 3 days ago, 21 Nov)"] = "bearbeitet: %s",
  ["leader"] = "Anführer",
  ["no"] = "nein",
  ["none"] = "keine",
  ["off"] = "aus",
  ["on"] = "an",
  ["restricted area"] = "eingeschränktes Gebiet",
  ["today"] = "heute",
  ["unknown"] = "unbekannt",
  ["yes"] = "ja",
})
