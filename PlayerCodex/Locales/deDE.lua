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
  ["%d notes"] = { one = "%d Notiz", other = "%d Notizen" },
  ["%d notes found in Character Notes"] = {
    one = "%d Notiz in Character Notes gefunden",
    other = "%d Notizen in Character Notes gefunden",
  },
  ["%d weeks ago"] = { one = "vor %d Woche", other = "vor %d Wochen" },
  ["%d will be imported."] = { one = "%d Notiz wird importiert.", other = "%d Notizen werden importiert." },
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
  ["Character Notes isn't loaded. Enable it in the AddOns list, type /reload, then import."] =
    "Character Notes ist nicht geladen. Aktiviert es in der Addon-Liste, gebt /reload ein und importiert " ..
      "dann.",
  ["Chat locked (cached): %s"] = "Chat gesperrt (zwischengespeichert): %s",
  ["Chat ratings paused: %s. Back when it ends."] = "Chat-Bewertungen pausiert: %s. Danach wieder verfügbar.",
  ["Chattynator is loaded without its hyperlink frame: no note on hover there"] =
    "Chattynator ist ohne seinen Link-Rahmen geladen: dort erscheint beim Darüberfahren keine Notiz",
  ["Client: %s (build %s, interface %s)"] = "Client: %s (Build %s, Interface %s)",
  ["Codex Note"] = "Kodex-Notiz",
  ["Commands:"] = "Befehle:",
  ["Copy notes and ratings from Character Notes. Notes you already have in Player Codex are never overwritten."] =
    "Übernehmt Notizen und Bewertungen aus Character Notes. Notizen, die Ihr bereits in Player Codex " ..
      "habt, werden nie überschrieben.",
  ["Dec@@short month name"] = "Dez.",
  ["Delete"] = "Löschen",
  ["Delete note"] = "Notiz löschen",
  ["Delete your note on %s?"] = "Eure Notiz zu %s löschen?",
  ["Discard"] = "Verwerfen",
  ["Discard your unsaved changes to %s?"] = "Nicht gespeicherte Änderungen zu %s verwerfen?",
  ["Don't get fooled twice."] = "Lasst Euch nicht zweimal hereinlegen.",
  ["Done? Save."] = "Fertig? Speichern.",
  ["Edit Codex Note"] = "Kodex-Notiz bearbeiten",
  ["Feb@@short month name"] = "Feb.",
  ["Found %d notes in Character Notes."] = {
    one = "%d Notiz in Character Notes gefunden.",
    other = "%d Notizen in Character Notes gefunden.",
  },
  ["Full name unavailable here. Player Codex needs the full first and last name."] =
    "Vollständiger Name hier nicht verfügbar. Player Codex benötigt Vor- und Nachnamen.",
  ["Good / Neutral / Bad"] = "Gut / Neutral / Schlecht",
  ["Good@@rating word"] = "Gut",
  ["Hidden names"] = "Verborgene Namen",
  ["How ratings look"] = "Darstellung der Bewertungen",
  ["Import"] = "Importieren",
  ["Import from Character Notes"] = "Aus Character Notes importieren",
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
  ["Pick how you rate them."] = "Wählt, wie Ihr ihn bewertet.",
  ["Player Codex"] = "Player Codex",
  ["Player Codex debug"] = "Player Codex – Debug",
  ["Positive"] = "Positiv",
  ["PvP match"] = "PvP-Schlacht",
  ["Recent errors: %s"] = "Letzte Fehler: %s",
  ["Restrictions: %s"] = "Einschränkungen: %s",
  ["Right-click any player, a name in chat or their portrait, and choose Codex Note."] =
    "Klickt mit der rechten Maustaste auf einen Spieler, einen Namen im Chat oder sein Porträt, und wählt Kodex-Notiz.",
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
  ["Show the tour"] = "Rundgang anzeigen",
  ["Show word"] = "Wort anzeigen",
  ["Skip"] = "Überspringen",
  ["Skipped %d: already in your codex, duplicates or unreadable."] = {
    one = "%d übersprungen: bereits in Eurem Kodex, doppelt oder nicht lesbar.",
    other = "%d übersprungen: bereits in Eurem Kodex, doppelt oder nicht lesbar.",
  },
  ["Standing"] = "Einstellung",
  ["Start tour"] = "Rundgang starten",
  ["Status"] = "Status",
  ["Stayed after the dungeon to help finish my quest."] =
    "Ist nach dem Dungeon geblieben, um mir bei meiner Quest zu helfen.",
  ["Their rating now shows next to their name in chat. Hover the name to read your note. All notes: /charactercodex. Settings: Options → AddOns → Player Codex."] =
    "Seine Bewertung steht jetzt im Chat neben seinem Namen. Fahrt mit der Maus über den Namen, um Eure Notiz zu lesen. Alle Notizen: /charactercodex. Einstellungen: Optionen → Addons → Player Codex.",
  ["Took the caster ring as a rogue. Never group again."] =
    "Hat als Schurke den Zaubererring genommen. Nie wieder in eine Gruppe.",
  ["Turn on Show word to choose the words."] = "Aktiviert „Wort anzeigen“, um die Wörter zu wählen.",
  ["Turn on a status filter to see notes."] = "Aktiviert einen Statusfilter, um Notizen zu sehen.",
  ["Use the full name, for example /charactercodex Thrall Doomhammer."] =
    "Gebt den vollständigen Namen ein, zum Beispiel /charactercodex Thrall Doomhammer.",
  ["What should you remember about them?"] = "Was möchtet Ihr Euch zu diesem Charakter merken?",
  ["Write what you want to remember."] = "Schreibt auf, was Ihr Euch merken wollt.",
  ["%s %s: show what's new"] = "%s %s: zeigt die Neuerungen",
  ["A short tour"] = "Ein kurzer Rundgang",
  ["Group Finder"] = "Dungeonbrowser",
  ["It works in the Group Finder, /who, Recent Allies and your guild list too, and in every right-click menu. In PvP matches and while Blizzard restricts addons, ratings pause and come back when it ends."] =
    "Es funktioniert auch im Dungeonbrowser, in /who, in „Kürzliche Verbündete“ und in Eurer Gildenliste sowie in jedem Rechtsklickmenü. In PvP-Schlachten und solange Blizzard Addons einschränkt, pausieren die Bewertungen und kehren danach zurück.",
  ["Ratings during PvP"] = "Bewertungen im PvP",
  ["In PvP matches and while Blizzard restricts addons, ratings in chat and in the lists pause and come back when it ends. Your notes stay, and Codex Note still works."] =
    "In PvP-Schlachten und solange Blizzard Addons einschränkt, pausieren die Bewertungen im Chat und in den Listen und kehren danach zurück. Eure Notizen bleiben erhalten, und Kodex-Notiz funktioniert weiterhin.",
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
