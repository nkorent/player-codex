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
  ["Share your notes with other players"] =
    "Teilt Eure Notizen mit anderen Spielern",
  ["Open the list of your notes and click Share… to send the notes it shows to your party or to one player. They get an offer and decide whether to take your notes. If you rate a player worse than they do, they are asked which rating to keep."] =
    "Öffnet die Liste Eurer Notizen und klickt auf Teilen…, um die angezeigten Notizen an Eure Gruppe oder an einen Spieler zu senden. Dieser erhält ein Angebot und entscheidet, ob er Eure Notizen annimmt. Bewertet Ihr einen Spieler schlechter als er, wird er gefragt, welche Bewertung bleiben soll.",
  ["Imports ask before changing a rating"] =
    "Importieren fragt, bevor es eine Bewertung ändert",
  ["When an import would give a player a worse rating than yours, Player Codex now asks you first, one player at a time. You decide whether to keep your rating or take the new one. If the import rates a player the same as you or better, your note stays as it is."] =
    "Würde ein Spieler beim Importieren schlechter bewertet als von Euch, fragt Player Codex Euch jetzt zuerst, einen Spieler nach dem anderen. Ihr entscheidet, ob Ihr Eure Bewertung behaltet oder die neue übernehmt. Bewertet das importierte Addon einen Spieler gleich oder besser als Ihr, bleibt Eure Notiz, wie sie ist.",
  -- 1.3.1 (TASK-054): the news
  ["Check notes before you import them"] =
    "Prüft Notizen vor dem Importieren",
  ["When you import notes from another addon, or someone shares their notes with you, Player Codex now shows you a list first: every player, their rating and the start of their note. Look it over, then click Import to save them, or Cancel if you don't want them. Nothing is saved until you click Import."] =
    "Importiert Ihr Notizen aus einem anderen Addon oder teilt jemand seine Notizen mit Euch, zeigt Player Codex Euch jetzt zuerst eine Liste: jeden Spieler, seine Bewertung und den Anfang seiner Notiz. Seht sie durch und klickt dann auf Importieren, um sie zu speichern, oder auf Abbrechen, wenn Ihr sie nicht wollt. Gespeichert wird erst, wenn Ihr auf Importieren klickt.",
  ["No questions about players you already rated"] =
    "Keine Fragen zu Spielern, die Ihr schon bewertet habt",
  ["When someone leaves your party, Player Codex asks in chat if you want to rate them. It now skips players you already have a note on, so you only get asked about people who are new to you."] =
    "Verlässt jemand Eure Gruppe, fragt Player Codex im Chat, ob Ihr ihn bewerten möchtet. Spieler, zu denen Ihr schon eine Notiz habt, werden jetzt übersprungen, sodass Ihr nur zu Leuten gefragt werdet, die neu für Euch sind.",
  -- 1.3.2 (TASK-055): its news
  ["Clearer update notes"] =
    "Verständlichere Neuigkeiten",
  ["This window now explains each change in full: what is new, where to find it and how it helps you. Below you'll find the last two updates again, explained in more detail."] =
    "Dieses Fenster erklärt jetzt jede Änderung ausführlich: was neu ist, wo Ihr es findet und wie es Euch hilft. Darunter findet Ihr die letzten beiden Aktualisierungen noch einmal, genauer erklärt.",
  -- 1.3.3 (TASK-056): its news
  ["One-click notes and a right-click menu"] =
    "Eure Notizen mit einem Klick, dazu ein Menü",
  ["Clicking the Player Codex button on your minimap now opens the list of all your notes. Right-click it for a small menu where you can open the settings, start the tour, see what's new or hide the button. Player Codex in the game's addon menu, at the top right of your minimap, works the same way, so you can bring the button back from there."] =
    "Ein Klick auf das Symbol von Player Codex an Eurer Minikarte öffnet jetzt die Liste all Eurer Notizen. Ein Rechtsklick öffnet ein kleines Menü, in dem Ihr die Einstellungen öffnen, den Rundgang starten, die Neuigkeiten ansehen oder das Symbol ausblenden könnt. Player Codex im Addon-Menü des Spiels, oben rechts an Eurer Minikarte, funktioniert genauso, sodass Ihr das Symbol von dort zurückholen könnt.",
  -- 1.3.1 (TASK-054): the party you leave, its line, card heading and news
  ["You left your party. Do you want to rate them?"] =
    "Ihr habt Eure Gruppe verlassen. Möchtet Ihr die Spieler bewerten?",
  ["Rate the players from your party?"] =
    "Möchtet Ihr die Spieler aus Eurer Gruppe bewerten?",
  ["Rate the player from your party?"] = "Möchtet Ihr den Spieler aus Eurer Gruppe bewerten?",
  ["Rate the player who left your group?"] = "Möchtet Ihr den Spieler bewerten, der Eure Gruppe verlassen hat?",
  ["Player Codex no longer keeps this party: it keeps your last %d."] =
    "Player Codex speichert diese Gruppe nicht mehr: Es behält Eure letzten %d.",
  ["Rate your whole party at once"] =
    "Bewertet Eure ganze Gruppe auf einmal",
  ["When you leave a party, you now get one message in chat instead of one per player. Click [Rate] in it and a window opens with everyone from that party. Pick a rating for each player and click Save. Players you rated before show their current rating, so you can change it."] =
    "Verlasst Ihr eine Gruppe, bekommt Ihr jetzt eine einzige Nachricht im Chat statt einer pro Spieler. Klickt darin auf [Bewerten], und ein Fenster öffnet sich mit allen aus dieser Gruppe. Wählt für jeden Spieler eine Bewertung und klickt auf Speichern. Spieler, die Ihr schon bewertet habt, zeigen ihre aktuelle Bewertung, sodass Ihr sie ändern könnt.",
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
  ["%s %s: open a bug report to copy"] = "%s %s: öffnet einen Fehlerbericht zum Kopieren",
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
  ["Guild notes about your own characters"] = "Gildennotizen über Eure eigenen Charaktere",
  ["Player Codex now asks the game which members of your guild are your own characters. A guildmate's note about one of them is no longer kept on your other characters, and one kept before is removed."] =
    "Player Codex fragt jetzt das Spiel, welche Mitglieder Eurer Gilde Eure eigenen Charaktere sind. Die Notiz eines Gildenmitglieds über einen davon wird auf Euren anderen Charakteren nicht mehr behalten, und eine schon behaltene wird entfernt.",
  ["No rating request after a layer swap"] = "Keine Bewertungsfrage nach einem Ebenenwechsel",
  ["When you remove a player from your party in the open world, for example after a layer swap, Player Codex now asks you to rate them only if they were in your party for 5 minutes. In a dungeon, removing a player still asks at once. Players still in your party are also no longer taken for gone when the game briefly cannot show their names."] =
    "Entfernt Ihr in der offenen Welt einen Spieler aus Eurer Gruppe, etwa nach einem Ebenenwechsel, fragt Player Codex jetzt nur dann, ob Ihr ihn bewerten möchtet, wenn er 5 Minuten in Eurer Gruppe war. In einem Dungeon kommt die Frage weiterhin sofort. Spieler, die noch in Eurer Gruppe sind, gelten außerdem nicht mehr als gegangen, wenn das Spiel ihre Namen kurz nicht anzeigen kann.",
  ["Report a bug in one click"] = "Fehler mit einem Klick melden",
  ["Something not working? Click Report a bug… in the settings or in the minimap button's menu. The report is already selected: copy it with Ctrl+C and post it on Player Codex's CurseForge page."] =
    "Funktioniert etwas nicht? Klickt in den Einstellungen oder im Menü der Minikartenschaltfläche auf „Fehler melden…“. Der Bericht ist schon markiert: Kopiert ihn mit Strg+C und postet ihn auf der CurseForge-Seite von Player Codex.",
  ["Guild notes in the note window"] = "Gildennotizen im Notizfenster",
  ["When your guildmates wrote about a player, the note window now has two tabs: My note and Guild notes. Guild notes shows each of their notes in full, and History… shows every change."] =
    "Haben Eure Gildenmitglieder über einen Spieler geschrieben, hat das Notizfenster jetzt zwei Reiter: „Meine Notiz“ und „Gildennotizen“. Die Gildennotizen zeigen jede ihrer Notizen vollständig, „Verlauf…“ jede Änderung.",
  ["[Rate] always opens the rating window"] = "[Bewerten] öffnet immer das Bewertungsfenster",
  ["Clicking [Rate] in chat now always opens the window with the players to rate, also when there is only one. Player Codex also remembers your last 20 parties, so an older [Rate] still works."] =
    "Ein Klick auf [Bewerten] im Chat öffnet jetzt immer das Fenster mit den Spielern zum Bewerten, auch wenn es nur einer ist. Player Codex merkt sich außerdem Eure letzten 20 Gruppen, sodass auch ein älteres [Bewerten] noch funktioniert.",
  ["My note"] = "Meine Notiz",
  ["Guild notes (%d)"] = "Gildennotizen (%d)",
  ["History…"] = "Verlauf…",
  ["Close"] = "Schließen",
  ["Give this to the developer"] = "Gebt dies an den Entwickler weiter",
  ["Copy it with Ctrl+C (Cmd+C on a Mac) and post it on Player Codex's CurseForge page, with what you were doing."] =
    "Kopiert es mit Strg+C (Cmd+C auf dem Mac) und postet es auf der CurseForge-Seite von Player Codex, zusammen mit dem, was Ihr gerade getan habt.",
  ["Report a bug"] = "Fehler melden",
  ["Report a bug…"] = "Fehler melden…",
  ["Version: %s"] = "Version: %s",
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
  ["Bring your notes from other addons"] =
    "Holt Eure Notizen aus anderen Addons",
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
  ["Click: all notes"] = "Klick: alle Notizen",
  ["Right-click: menu"] = "Rechtsklick: Menü",
  ["Drag: move"] = "Ziehen: verschieben",
  -- 1.3.3 (TASK-056): the minimap button's menu
  ["What's new"] = "Neuigkeiten",
  ["Hide the minimap button"] = "Schaltfläche an der Minikarte ausblenden",
  -- 1.5.0 (TASK-058): guild sync
  ["Share notes with your guild automatically"] =
    "Notizen automatisch mit Eurer Gilde teilen",
  ["Turn on Guild sync in the settings, then tick Share with guild on a note. Guildmates who use Player Codex see it beside their own notes, and you see theirs. It keeps itself up to date: nobody has to send anything."] =
    "Schaltet in den Einstellungen den Gildenabgleich ein und hakt bei einer Notiz „Mit Gilde teilen“ an. Gildenmitglieder mit Player Codex sehen sie neben ihren eigenen Notizen, und Ihr seht ihre. Alles bleibt von selbst aktuell: Niemand muss etwas senden.",
  ["Guild notes, their history, and Ignore"] =
    "Gildennotizen, ihr Verlauf und Ignorieren",
  ["Your list of notes now has tabs: My notes, Guild notes and Received. Click a player in Guild notes to see every change, who wrote it and who brought it to you. If something looks wrong, ignore that change or that guildmate, and undo it later in the settings."] =
    "Eure Notizliste hat jetzt Reiter: Meine Notizen, Gildennotizen und Erhalten. Klickt in den Gildennotizen auf einen Spieler, um jede Änderung zu sehen, wer sie geschrieben und wer sie Euch gebracht hat. Wirkt etwas falsch, ignoriert diese Änderung oder dieses Gildenmitglied, und macht es später in den Einstellungen rückgängig.",
  ["The command is now /playercodex"] =
    "Der Befehl heißt jetzt /playercodex",
  ["Type /playercodex to open your notes. The old /charactercodex still works."] =
    "Gebt /playercodex ein, um Eure Notizen zu öffnen. Das alte /charactercodex funktioniert weiterhin.",
  ["%s on %s: %s"] =
    "%s über %s: %s",
  ["Guild notes come from your guildmates; Player Codex cannot prove who wrote them."] =
    "Gildennotizen kommen von Euren Gildenmitgliedern; Player Codex kann nicht beweisen, wer sie geschrieben hat.",
  ["Guild sync"] =
    "Gildenabgleich",
  ["Ignored changes"] =
    "Ignorierte Änderungen",
  ["Ignored guildmates"] =
    "Ignorierte Gildenmitglieder",
  ["No changes ignored"] =
    "Keine Änderungen ignoriert",
  ["No one ignored"] =
    "Niemand ignoriert",
  ["Shares the notes you mark Share with guild with guildmates who use Player Codex, and shows theirs."] =
    "Teilt die Notizen, die Ihr mit „Mit Gilde teilen“ markiert, mit Gildenmitgliedern, die Player Codex nutzen, und zeigt ihre.",
  ["Stop ignoring"] =
    "Nicht mehr ignorieren",
  ["You are not in a guild."] =
    "Ihr seid in keiner Gilde.",
  ["Ignore"] =
    "Ignorieren",
  ["Ignore everything %s writes or brings? You can undo this in Settings."] =
    "Alles ignorieren, was %s schreibt oder bringt? Ihr könnt das in den Einstellungen rückgängig machen.",
  ["Ignore everything from %s"] =
    "Alles von %s ignorieren",
  ["Ignore this change"] =
    "Diese Änderung ignorieren",
  ["Ignored@@history: a change the player chose to ignore"] =
    "Ignoriert",
  ["Undo"] =
    "Rückgängig",
  ["Write your own note"] =
    "Eigene Notiz schreiben",
  ["Your guild: %s"] =
    "Eure Gilde: %s",
  ["Your guild: %s (they disagree)"] =
    "Eure Gilde: %s (uneinig)",
  ["Your note"] =
    "Eure Notiz",
  ["changed the note@@history"] =
    "hat die Notiz geändert",
  ["changed the rating@@history"] =
    "hat die Bewertung geändert",
  ["new note@@history: a guildmate wrote a note"] =
    "neue Notiz",
  ["removed the note@@history"] =
    "hat die Notiz entfernt",
  ["· brought by %s"] =
    "· gebracht von %s",
  ["%d from your guild"] =
    { one = "%d aus Eurer Gilde", other = "%d aus Eurer Gilde" },
  ["%s, %s"] =
    "%s, %s",
  ["Guild notes"] =
    "Gildennotizen",
  ["My notes"] =
    "Meine Notizen",
  ["No guild notes yet."] =
    "Noch keine Gildennotizen.",
  ["Received@@the list window's tab: notes other players shared with you"] =
    "Erhalten",
  ["Share the %d notes shown with your guild?"] =
    { one = "Die %d angezeigte Notiz mit Eurer Gilde teilen?", other = "Die %d angezeigten Notizen mit Eurer Gilde teilen?" },
  ["Stop sharing the %d notes shown with your guild?"] =
    { one = "Die %d angezeigte Notiz nicht mehr mit Eurer Gilde teilen?", other = "Die %d angezeigten Notizen nicht mehr mit Eurer Gilde teilen?" },
  ["Share with guild"] =
    "Mit Gilde teilen",
  ["Shared with your guild."] =
    "Mit Eurer Gilde geteilt.",
  ["Stop sharing"] =
    "Nicht mehr teilen",
  ["Stop sharing with your guild"] =
    "Nicht mehr mit der Gilde teilen",
  ["Your guild@@the Share… menu: mark the notes shown Share with guild"] =
    "Eure Gilde",
  ["Your guild@@tooltip: the header over the notes your guildmates shared"] =
    "Eure Gilde",
  -- 1.4.0 (TASK-057): add a note by typing a name
  ["Open it"] = "Öffnen",
  ["Save anyway"] = "Trotzdem speichern",
  ["Check again"] = "Erneut prüfen",
  ["You already have a note on %s. Open it? What you wrote here is discarded."] =
    "Ihr habt schon eine Notiz zu %s. Wollt Ihr sie öffnen? Was Ihr hier geschrieben habt, wird verworfen.",
  ["%s is not online right now, or the name is misspelled. Save the note anyway?"] =
    "%s ist gerade nicht im Spiel, oder der Name ist falsch geschrieben. Die Notiz trotzdem speichern?",
  ["Player Codex couldn't check %s right now. Save the note anyway?"] =
    "Player Codex konnte %s gerade nicht prüfen. Die Notiz trotzdem speichern?",
  ["Check"] = "Prüfen",
  ["Type the character's full name."] = "Gebt den vollständigen Namen des Charakters ein.",
  ["Your own realm when you leave it out."] = "Ohne Servernamen gilt Euer eigener Server.",
  ["Checking…"] = "Wird geprüft…",
  ["Not online right now, or the name is misspelled."] =
    "Gerade nicht im Spiel, oder der Name ist falsch geschrieben.",
  ["No answer from the server. Try again in a moment."] =
    "Keine Antwort vom Spielserver. Versucht es gleich noch einmal.",
  ["Use the full name, for example Thrall Doomhammer."] =
    "Gebt den vollständigen Namen ein, zum Beispiel Thrall Doomhammer.",
  ["That is not a character name."] = "Das ist kein Charaktername.",
  ["Checking paused: %s. The name is saved as you typed it."] =
    "Prüfung pausiert: %s. Der Name wird so gespeichert, wie Ihr ihn eingegeben habt.",
  ["Checking paused while Blizzard restricts addons. The name is saved as you typed it."] =
    "Prüfung pausiert, solange Blizzard Addons einschränkt. Der Name wird so gespeichert, wie Ihr ihn eingegeben habt.",
  ["Add note…"] = "Neue Notiz…",
  ["Add a note by typing a name"] = "Eine Notiz per Namen anlegen",
  ["Click Add note… in your list of notes and type a character's name. Player Codex checks the name with /who and fills in their class, race, level and guild. If they are not online, you can still save the note."] =
    "Klickt in Eurer Notizliste auf Neue Notiz… und gebt den Namen eines Charakters ein. Player Codex prüft den Namen mit /who und trägt Klasse, Volk, Stufe und Gilde ein. Ist der Charakter gerade nicht im Spiel, könnt Ihr die Notiz trotzdem speichern.",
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
  ["A minimap button"] =
    "Ein Symbol an der Minikarte",
  ["Click it to see all your notes. Right-click it for a menu with the settings, the tour and what's new. Drag it to move it."] =
    "Klickt darauf, um alle Eure Notizen zu sehen. Ein Rechtsklick öffnet ein Menü mit den Einstellungen, dem Rundgang und den Neuigkeiten. Zieht es, um es zu verschieben.",
  ["All your notes"] = "Alle Eure Notizen",
  ["Every note in one place. Search by name and filter by rating. Type /playercodex to open it any time."] =
    "Alle Notizen an einem Ort. Sucht nach Namen und filtert nach Bewertung. Mit /playercodex öffnet Ihr sie jederzeit.",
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
  ["A clearer, step-by-step tour"] =
    "Ein klarerer Rundgang, Schritt für Schritt",
  ["The tour now walks you through Player Codex one step at a time, with Back and Next buttons. It opens each window for you, so you can see everything without another player around. Start it with Show the tour below, or from the settings."] =
    "Der Rundgang führt Euch jetzt Schritt für Schritt durch Player Codex, mit den Knöpfen Zurück und Weiter. Er öffnet jedes Fenster für Euch, sodass Ihr alles seht, auch ohne einen anderen Spieler in der Nähe. Startet ihn unten mit „Rundgang anzeigen“ oder in den Einstellungen.",
  ["A Player Codex button now sits on the edge of your minimap. Click it to see all your notes, or right-click it for a menu with the settings and more. You can drag it around the minimap, or hide it in the settings."] =
    "An Eurer Minikarte sitzt jetzt ein Symbol von Player Codex. Klickt darauf, um alle Eure Notizen zu sehen, oder klickt mit der rechten Maustaste für ein Menü mit den Einstellungen und mehr. Ihr könnt es um die Minikarte ziehen oder in den Einstellungen ausblenden.",
  ["Save is now on the right"] =
    "Speichern steht jetzt rechts",
  ["In the note window, Save is now the button on the far right, with Cancel to its left. Cancel closes the window without saving anything."] =
    "Im Notizfenster ist Speichern jetzt der Knopf ganz rechts, Abbrechen steht links daneben. Abbrechen schließt das Fenster, ohne etwas zu speichern.",
  ["Player Codex in the addon menu"] =
    "Player Codex im Addon-Menü",
  ["Player Codex now also appears in the game's addon menu, behind the small button with a number at the top right of your minimap. If an addon of yours gathers minimap buttons into one bar, the Player Codex button now joins that bar too."] =
    "Player Codex erscheint jetzt auch im Addon-Menü des Spiels, hinter dem kleinen Knopf mit einer Zahl oben rechts an Eurer Minikarte. Sammelt eines Eurer Addons die Symbole der Minikarte in einer Leiste, kommt jetzt auch das Symbol von Player Codex dorthin.",
  ["No more lost notes"] =
    "Keine verlorenen Notizen mehr",
  ["If you close a note with changes you haven't saved, Player Codex now asks first. Choose Discard to close without saving, or Keep editing to go back to your note. A click on Cancel by mistake no longer loses what you wrote."] =
    "Schließt Ihr eine Notiz mit Änderungen, die Ihr nicht gespeichert habt, fragt Player Codex jetzt zuerst. Wählt Verwerfen, um ohne Speichern zu schließen, oder Weiter bearbeiten, um zu Eurer Notiz zurückzukehren. Ein versehentlicher Klick auf Abbrechen kostet Euch nichts mehr von dem, was Ihr geschrieben habt.",
  -- 1.2.0 (TASK-051): its news
  ["Rate the players you grouped with"] =
    "Bewertet die Spieler aus Eurer Gruppe",
  ["When someone leaves your party after you've played together for 5 minutes, or you remove them, Player Codex asks in chat if you want to rate them. Click [Rate] in that message to give them a rating. Nothing pops up on its own, and you can turn this off in the settings."] =
    "Verlässt jemand Eure Gruppe, nachdem Ihr 5 Minuten zusammen gespielt habt, oder entfernt Ihr ihn, fragt Player Codex im Chat, ob Ihr ihn bewerten möchtet. Klickt in dieser Nachricht auf [Bewerten], um ihm eine Bewertung zu geben. Nichts öffnet sich von selbst, und Ihr könnt das in den Einstellungen abschalten.",
  -- 1.2.1 (TASK-052): its news
  ["Rating made simpler"] =
    "Einfacher bewerten",
  ["Clicking [Rate] for one player now opens the note window, where you pick a rating and can write a note. When several players left, a window lists all of them: pick a rating for each, then click Save."] =
    "Ein Klick auf [Bewerten] bei einem einzelnen Spieler öffnet jetzt das Notizfenster, in dem Ihr eine Bewertung wählt und eine Notiz schreiben könnt. Sind mehrere Spieler gegangen, listet ein Fenster alle auf: Wählt für jeden eine Bewertung und klickt dann auf Speichern.",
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
  ["Use the full name, for example /playercodex Thrall Doomhammer."] =
    "Gebt den vollständigen Namen ein, zum Beispiel /playercodex Thrall Doomhammer.",
  ["What should you remember about them?"] = "Was möchtet Ihr Euch zu diesem Charakter merken?",
  ["%s %s: show what's new"] = "%s %s: zeigt die Neuerungen",
  ["A short tour of Player Codex"] =
    "Ein kurzer Rundgang durch Player Codex",
  ["Your ratings in the Group Finder"] =
    "Eure Bewertungen im Dungeonbrowser",
  ["Ratings pause during PvP"] =
    "Bewertungen pausieren im PvP",
  ["In PvP matches, and whenever Blizzard restricts addons, ratings in chat and in player lists pause. They come back as soon as it ends. Your notes are never lost, and Codex Note keeps working the whole time."] =
    "In PvP-Schlachten und immer, wenn Blizzard Addons einschränkt, pausieren die Bewertungen im Chat und in Spielerlisten. Sobald es vorbei ist, sind sie wieder da. Eure Notizen gehen nie verloren, und Kodex-Notiz funktioniert die ganze Zeit.",
  -- TASK-043: 1.0.0's fifth news item (its title reuses "Import from other addons")
  ["Used iWillRemember, Global Ignore List, Blacklist Warden or Personal Player Notes before? You can copy their notes into Player Codex. Go to Options > AddOns > Player Codex and pick the addon under Import from."] =
    "Habt Ihr bisher iWillRemember, Global Ignore List, Blacklist Warden oder Personal Player Notes benutzt? Ihr könnt deren Notizen in Player Codex übernehmen. Geht zu Optionen > Addons > Player Codex und wählt das Addon unter „Importieren aus“.",
  ["Paused in battlegrounds and arenas. Back when you leave."] =
    "In Schlachtfeldern und Arenen pausiert. Danach wieder verfügbar.",
  ["New to Player Codex, or want a refresher? The tour shows you around in a few steps. Start it any time by typing /playercodex tour, or with Show the tour in the Player Codex settings."] =
    "Neu bei Player Codex oder wollt Ihr Euer Wissen auffrischen? Der Rundgang zeigt Euch alles in wenigen Schritten. Startet ihn jederzeit mit /playercodex tour oder mit „Rundgang anzeigen“ in den Einstellungen von Player Codex.",
  ["Your ratings in player lists"] =
    "Eure Bewertungen in Spielerlisten",
  ["Your ratings now also show in the /who list, in Recent Allies and in your guild's member list. Hover a name in any of them to read your note about that player."] =
    "Eure Bewertungen stehen jetzt auch in der /who-Liste, in „Kürzliche Verbündete“ und in der Mitgliederliste Eurer Gilde. Fahrt dort mit der Maus über einen Namen, um Eure Notiz zu diesem Spieler zu lesen.",
  ["Version %s"] = "Version %s",
  ["What's new in Player Codex"] = "Neu in Player Codex",
  ["When you look for a group, or players sign up to yours, your rating now shows next to the names of players you have a note on. Hover a name to read your note. To write a note, right-click a group or an applicant and choose Codex Note."] =
    "Sucht Ihr eine Gruppe oder bewerben sich Spieler bei Eurer, steht Eure Bewertung jetzt neben den Namen von Spielern, zu denen Ihr eine Notiz habt. Fahrt mit der Maus über einen Namen, um Eure Notiz zu lesen. Für eine neue Notiz klickt mit der rechten Maustaste auf eine Gruppe oder einen Bewerber und wählt Kodex-Notiz.",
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
