local _, ns = ...
if not (ns.Locale and ns.Locale.code == "itIT") then return end

-- Italian (itIT). Terms follow Blizzard's Italian client (docs/localization/glossary.md).
-- Plural keys: { one = 1; other = 0, 2, 3, ... }. Form of address: "tu"; the straight
-- apostrophe, as the client writes it ("Quest'azione").
ns.Locale.register("itIT", {
  ["%d %s %d@@a date: day, short month name and year"] = "%d %s %d",
  ["%d %s@@a date: day and short month name"] = "%d %s",
  ["%d days ago"] = { one = "%d giorno fa", other = "%d giorni fa" },
  ["%d duplicates will be skipped."] = {
    one = "Verrà saltato %d duplicato.",
    other = "Verranno saltati %d duplicati.",
  },
  ["%d from other players will be skipped."] = {
    one = "Verrà saltata %d nota di un altro giocatore.",
    other = "Verranno saltate %d note di altri giocatori.",
  },
  ["%d ignored players without a note will be skipped."] = {
    one = "Verrà saltato %d giocatore ignorato senza nota.",
    other = "Verranno saltati %d giocatori ignorati senza nota.",
  },
  ["%d notes"] = { one = "%d nota", other = "%d note" },
  ["%d notes found in %s"] = { one = "%d nota trovata in %s", other = "%d note trovate in %s" },
  ["%d unreadable entries will be skipped."] = {
    one = "Verrà saltata %d voce illeggibile.",
    other = "Verranno saltate %d voci illeggibili.",
  },
  ["%d weeks ago"] = { one = "%d settimana fa", other = "%d settimane fa" },
  ["%d will be imported."] = { one = "Verrà importata %d nota.", other = "Verranno importate %d note." },
  -- 1.3.0 (TASK-053): the conflict rule and its pages
  ["%d you rate better: you choose."] = { one = "%d che valuti meglio: scegli tu.", other = "%d che valuti meglio: scegli tu." },
  ["You:"] = "Tu:",
  ["%s:"] = "%s:",
  ["Keep mine"] = "Tieni la mia",
  ["Take theirs"] = "Prendi la sua",
  ["Rating"] = "Valutazione",
  ["Skip all"] = "Salta tutti",
  -- 1.3.0 (TASK-053): the sender's share line
  ["%s declined."] = "%s ha rifiutato.",
  ["No answer from %s."] = "Nessuna risposta da %s.",
  ["No answer from your party."] = "Nessuna risposta dal tuo gruppo.",
  ["Offered to %s."] = "Offerto a %s.",
  ["Offered to your party."] = "Offerto al tuo gruppo.",
  ["Shared with %s."] = "Condiviso con %s.",
  ["Sharing stopped: %s is offline."] = "Condivisione interrotta: %s si è disconnesso.",
  ["Sharing with %s: %d / %d"] = "Condivisione con %s: %d / %d",
  -- 1.3.0 (TASK-053): the toggle and the news
  ["Accept shared notes"] =
    "Accetta note condivise",
  ["Share your notes"] =
    "Condividi le tue note",
  ["In the list of notes, Share… sends the notes shown to your party or a player. They choose to take them; a player they rate better is theirs to decide."] =
    "Nell'elenco delle note, Condividi… invia le note mostrate al tuo gruppo o a un giocatore. Sono loro a scegliere se accettarle; su un giocatore che valutano meglio decidono loro.",
  ["Imports ask first"] =
    "Le importazioni chiedono prima",
  ["When an import rates a player worse than you do, it asks you, one player at a time."] =
    "Quando un'importazione valuta un giocatore peggio di te, ti chiede, un giocatore alla volta.",
  -- 1.3.1 (TASK-054): the news
  ["See what comes in"] =
    "Guarda cosa arriva",
  ["Before an import or a shared list saves anything, a window lists every note it brings, with Cancel and Import."] =
    "Prima che un'importazione o una lista condivisa salvi qualcosa, una finestra mostra ogni nota che porta, con Annulla e Importa.",
  ["Quiet for rated players"] =
    "Silenzio per i giocatori valutati",
  ["When a player you already have a note on leaves your party, no line in chat asks to rate them."] =
    "Quando un giocatore su cui hai già una nota lascia il tuo gruppo, nessuna riga in chat ti chiede di valutarlo.",
  -- 1.3.1 (TASK-054): the party you leave, its line, card heading and news
  ["You left your party. Do you want to rate them?"] =
    "Hai lasciato il tuo gruppo. Vuoi valutarne i giocatori?",
  ["Rate the players from your party?"] =
    "Valutare i giocatori del tuo gruppo?",
  ["Rate the whole party"] =
    "Valuta tutto il gruppo",
  ["When you leave a party, one line in chat asks to rate it, and [Rate] opens a card with everyone who was in it."] =
    "Quando lasci un gruppo, una riga in chat ti chiede di valutarlo, e [Valuta] apre una scheda con tutti quelli che ne facevano parte.",
  -- 1.3.0 (TASK-053): Share..., its popups and the received lists
  ["Share…"] = "Condividi…",
  ["Share"] = "Condividi",
  ["Party"] = "Gruppo",
  ["A player…"] = "Un giocatore…",
  ["Not in a party."] = "Non sei in un gruppo.",
  ["No notes to share."] = "Nessuna nota da condividere.",
  ["Only the first 500 are shared."] = "Vengono condivise solo le prime 500.",
  ["All notes"] = "Tutte le note",
  ["Delete these"] = "Elimina queste",
  ["View"] = "Mostra",
  ["Decline"] = "Rifiuta",
  ["Receiving notes from %s…"] = "Ricezione delle note di %s…",
  ["%s stopped sharing."] = "%s ha smesso di condividere.",
  ["Found %d notes from %s."] = { one = "%d nota trovata da %s.", other = "%d note trovate da %s." },
  ["Share %d notes with which player?"] = { one = "Con quale giocatore vuoi condividere %d nota?", other = "Con quale giocatore vuoi condividere %d note?" },
  ["%s shares %d notes with you."] = { one = "%s condivide %d nota con te.", other = "%s condivide %d note con te." },
  ["Delete the %d notes you received from %s on %s?"] = { one = "Eliminare la %1$d nota ricevuta da %2$s il %3$s?", other = "Eliminare le %1$d note ricevute da %2$s il %3$s?" },
  ["Share %d notes with:"] = { one = "Condividi %d nota con:", other = "Condividi %d note con:" },
  ["%s, %s: %d notes"] = { one = "%s, %s: %d nota", other = "%s, %s: %d note" },
  ["%d you already have will be skipped."] = {
    one = "Verrà saltata %d nota che hai già.",
    other = "Verranno saltate %d note che hai già.",
  },
  ["%dd ago"] = { one = "%d g fa", other = "%d g fa" },
  ["%dw ago"] = { one = "%d sett. fa", other = "%d sett. fa" },
  ["%s %s: print the addon's state for a bug report"] =
    "%s %s: mostra lo stato dell'add-on per una segnalazione di errore",
  ["%s %s: show the tour again"] = "%s %s: mostra di nuovo la visita guidata",
  ["%s <name>: open your note on that character"] = "%s <nome>: apre la tua nota su quel personaggio",
  ["%s adapter off: %s is missing"] = "Adattatore %s disattivato: %s mancante",
  ["%s isn't available on this version of the game."] = "%s non è disponibile in questa versione del gioco.",
  ["%s isn't loaded. Enable it in the AddOns list, type /reload, then import."] =
    "%s non è caricato. Attivalo nell'elenco add-on, digita /reload e poi importa.",
  ["%s: open your codex"] = "%s: apre il tuo diario",
  ["%s:@@a slash reply's prefix: the addon name, then a colon"] = "%s:",
  ["(no surname)"] = "(senza cognome)",
  ["(unreadable)"] = "(illeggibile)",
  ["Active"] = "Attivo",
  ["Adapters: %s"] = "Adattatori: %s",
  ["Added %s"] = "Aggiunta: %s",
  ["Apr@@short month name"] = "apr",
  ["At least one of icon or word stays on."] = "L'icona o la parola resta sempre attiva.",
  ["Aug@@short month name"] = "ago",
  ["Bad@@rating word"] = "Pessimo",
  ["Cancel"] = "Annulla",
  ["Chat locked (cached): %s"] = "Chat bloccata (in cache): %s",
  ["Chat ratings paused: %s. Back when it ends."] = "Valutazioni della chat in pausa: %s. Tornano al termine.",
  ["Chattynator is loaded without its hyperlink frame: no note on hover there"] =
    "Chattynator è caricato senza il suo riquadro dei collegamenti: lì nessuna nota al passaggio del cursore",
  ["Client: %s (build %s, interface %s)"] = "Client: %s (build %s, interfaccia %s)",
  ["Codex Note"] = "Nota del diario",
  ["Commands:"] = "Comandi:",
  ["Copy notes and ratings from another notes addon. A player you already have in Player Codex keeps your note, unless the addon rates them worse: then it asks you."] =
    "Copia note e valutazioni da un altro add-on di note. Un giocatore che hai già in Player Codex mantiene la tua nota, a meno che l'add-on non lo valuti peggio: allora ti chiede.",
  ["Dec@@short month name"] = "dic",
  ["Delete"] = "Elimina",
  ["Delete note"] = "Elimina nota",
  ["Delete your note on %s?"] = "Eliminare la tua nota su %s?",
  ["Discard"] = "Scarta",
  ["Discard your unsaved changes to %s?"] = "Scartare le modifiche non salvate per %s?",
  ["Don't get fooled twice."] = "Non farti fregare due volte.",
  ["Edit Codex Note"] = "Modifica nota del diario",
  ["Feb@@short month name"] = "feb",
  ["Found %d notes in %s."] = { one = "Trovata %d nota in %s.", other = "Trovate %d note in %s." },
  ["Full name unavailable here. Player Codex needs the full first and last name."] =
    "Nome completo non disponibile qui. Player Codex richiede nome e cognome.",
  ["Good / Neutral / Bad"] = "Buono / Neutrale / Pessimo",
  ["Good@@rating word"] = "Buono",
  ["Hidden names"] = "Nomi nascosti",
  ["How ratings look"] = "Aspetto delle valutazioni",
  ["Import"] = "Importa",
  ["Import from"] = "Importa da",
  ["Import from %s"] = "Importa da %s",
  ["Import from other addons"] = "Importa da altri add-on",
  ["Imported %d notes."] = { one = "%d nota importata.", other = "%d note importate." },
  ["Jan@@short month name"] = "gen",
  ["Jul@@short month name"] = "lug",
  ["Jun@@short month name"] = "giu",
  ["Keep editing"] = "Continua a modificare",
  ["Level %d"] = "Livello %d",
  ["Mar@@short month name"] = "mar",
  ["May@@short month name"] = "mag",
  ["My own words"] = "Parole mie",
  ["Mythic+ dungeon"] = "spedizione Mitica+",
  ["Negative"] = "Negativo",
  ["Neutral"] = "Neutrale",
  ["Neutral@@rating word"] = "Neutrale",
  ["Next"] = "Avanti",
  ["Next time they whisper you “inv”, you'll already know."] =
    "La prossima volta che ti sussurrano “inv”, saprai già con chi hai a che fare.",
  ["No notes match your search."] = "Nessuna nota corrisponde alla ricerca.",
  ["Not available during this match. The player's name is hidden by Blizzard until the match ends."] =
    "Non disponibile durante questo scontro. Blizzard nasconde il nome del giocatore fino alla fine dello " ..
      "scontro.",
  ["Note"] = "Nota",
  ["Notes:"] = "Osservazioni:",
  ["Nothing new to import."] = "Niente di nuovo da importare.",
  ["Nothing new to import. All %d notes are already in your codex."] = {
    one = "Niente di nuovo da importare. %d nota è già nel tuo diario.",
    other = "Niente di nuovo da importare. Tutte le %d note sono già nel tuo diario.",
  },
  ["Nov@@short month name"] = "nov",
  ["Oct@@short month name"] = "ott",
  ["Okay"] = "OK",
  ["Options"] = "Opzioni",
  ["Paused during combat. Back when it ends."] = "In pausa durante il combattimento. Torna disponibile al termine.",
  ["Paused while Blizzard restricts addons."] = "In pausa finché Blizzard limita gli add-on.",
  ["Paused while Blizzard restricts addons. Back when it ends."] =
    "In pausa finché Blizzard limita gli add-on. Torna disponibile al termine.",
  ["Paused: %s"] = "In pausa: %s",
  ["Player Codex"] = "Player Codex",
  ["Player Codex debug"] = "Player Codex – debug",
  ["Positive"] = "Positivo",
  ["PvP match"] = "scontro PvP",
  ["Recent errors: %s"] = "Errori recenti: %s",
  ["Restrictions: %s"] = "Restrizioni: %s",
  ["Right-click any player, on their portrait or their name in chat, and choose %s."] =
    "Clicca col pulsante destro su un giocatore, sul suo ritratto o sul suo nome in chat, e scegli %s.",
  ["Save"] = "Salva",
  ["Saved notes come from another client (%s); kept as they are"] =
    "Le note salvate provengono da un altro client (%s); mantenute invariate",
  ["Search notes"] = "Cerca note",
  ["Secret restrictions: %s"] = "Restrizioni segrete: %s",
  ["Sep@@short month name"] = "set",
  ["Show icon"] = "Mostra icona",
  ["Show notes in player tooltips"] = "Mostra note nelle descrizioni dei giocatori",
  ["Show notes in the Group Finder"] = "Mostra note nella ricerca gruppi",
  ["Show ratings in chat"] = "Mostra valutazioni in chat",
  ["Show ratings in player lists"] = "Mostra valutazioni negli elenchi dei giocatori",
  ["Show the minimap button"] = "Mostra il pulsante della minimappa",
  ["Click: settings"] = "Clic: impostazioni",
  ["Right-click: all notes"] = "Clic destro: tutte le note",
  ["Drag: move"] = "Trascina: sposta",
  -- 1.1.0 (TASK-047): the practice tour and the minimap button
  ["Write a note"] = "Scrivi una nota",
  ["Right-click any player and choose Codex Note. It works on names in chat, on portraits and in player lists. Try it here: click Codex Note."] =
    "Fai clic destro su un giocatore e scegli Nota del diario. Funziona sui nomi in chat, sui ritratti e negli elenchi dei giocatori. Prova qui: fai clic su Nota del diario.",
  ["Rate them"] = "Valutalo",
  ["Pick how you rate this player: positive, neutral or negative."] =
    "Scegli come valuti questo giocatore: positivo, neutrale o negativo.",
  ["Add your note"] = "Aggiungi la tua nota",
  ["Write what you want to remember about them."] = "Scrivi ciò che vuoi ricordare di lui.",
  ["Save it"] = "Salvala",
  ["Click Save to keep the note. This one is practice, so nothing is kept."] =
    "Fai clic su Salva per tenere la nota. Questa è solo una prova, quindi non viene tenuto nulla.",
  ["See it later"] = "Riconoscilo dopo",
  ["Your rating shows next to their name in chat, in tooltips, in the Group Finder and in player lists. Hover the name to read your note. In PvP matches, ratings pause until the match ends."] =
    "La tua valutazione appare accanto al suo nome in chat, nei suggerimenti, nella Ricerca gruppi e negli elenchi dei giocatori. Passa il cursore sul nome per leggere la tua nota. Nelle partite PvP le valutazioni sono in pausa fino alla fine della partita.",
  ["Minimap button"] = "Pulsante della minimappa",
  ["Click it to open the settings. Right-click it to see all your notes. Drag it to move it."] =
    "Fai clic per aprire le impostazioni. Fai clic destro per vedere tutte le tue note. Trascinalo per spostarlo.",
  ["All your notes"] = "Tutte le tue note",
  ["Every note in one place. Search by name and filter by rating. Type /charactercodex to open it any time."] =
    "Tutte le note in un unico posto. Cerca per nome e filtra per valutazione. Scrivi /charactercodex per aprirle quando vuoi.",
  ["Settings"] = "Impostazioni",
  ["Choose how ratings look, show or hide the minimap button, and import notes from other addons. Find this page under Options > AddOns > Player Codex."] =
    "Scegli l'aspetto delle valutazioni, mostra o nascondi il pulsante della minimappa e importa note da altri add-on. Trovi questa pagina in Opzioni > Add-on > Player Codex.",
  ["Close your note window to continue."] = "Chiudi la finestra della nota per continuare.",
  ["Step %d of %d"] = "Passo %d di %d",
  ["Back"] = "Indietro",
  ["Done"] = "Fatto",
  ["Not now"] = "Non ora",
  ["Whisper"] = "Sussurra",
  ["Invite"] = "Invita",
  ["A clearer tour"] = "Una visita guidata più chiara",
  ["Step by step, with Back and Next. It opens each window for you. Show the tour below, or in Options."] =
    "Passo dopo passo, con Indietro e Avanti. Apre ogni finestra per te. Avviala qui sotto o nelle Opzioni.",
  ["Click it for the settings, right-click it for all your notes. You can hide it in Options."] =
    "Clic per le impostazioni, clic destro per tutte le tue note. Puoi nasconderlo nelle Opzioni.",
  ["Save on the right"] = "Salva a destra",
  ["In the note window, Save is now on the far right and Cancel left of it. Cancel closes without saving."] =
    "Nella finestra della nota, Salva ora è all'estrema destra e Annulla alla sua sinistra. Annulla chiude senza salvare.",
  ["Addon list on the minimap"] = "Elenco degli add-on sulla minimappa",
  ["Player Codex is also listed behind the small button with a number at the minimap's top right. Addons that gather minimap buttons now take its button too."] =
    "Player Codex compare anche nell'elenco dietro il piccolo pulsante con un numero in alto a destra della minimappa. Gli add-on che raccolgono i pulsanti della minimappa ora prendono anche il suo.",
  ["No lost notes"] = "Nessuna nota persa",
  ["Closing a note with unsaved changes now asks first, so a misclick on Cancel loses nothing."] =
    "Chiudere una nota con modifiche non salvate ora chiede prima conferma. Un clic sbagliato su Annulla non fa più perdere nulla.",
  -- 1.2.0 (TASK-051): its news
  ["Rate your group"] = "Valuta il tuo gruppo",
  ["When someone leaves your party after 5 minutes, or you remove them, a line in chat asks if you want to rate them. Turn it off in Options."] =
    "Quando qualcuno lascia il tuo gruppo dopo 5 minuti, o lo rimuovi, una riga in chat ti chiede se vuoi valutarlo. Puoi disattivarla nelle Opzioni.",
  -- 1.2.1 (TASK-052): its news
  ["Rate with Save"] = "Valuta e salva",
  ["[Rate] for one player opens the note window. For several, pick each rating, then click Save."] =
    "[Valuta] per un solo giocatore apre la finestra della nota. Per più giocatori, scegli ogni valutazione, poi fai clic su Salva.",
  -- 1.2.0 (TASK-051): the rate line in chat
  ["%s left your party. Do you want to rate them?"] =
    "%s ha lasciato il tuo gruppo. Vuoi valutare questo personaggio?",
  ["Rate"] = "Valuta",
  -- the rate card
  ["Rate the players who left your group?"] =
    "Valutare i giocatori che hanno lasciato il tuo gruppo?",
  -- the rate line's setting
  ["Ask to rate players who leave your group"] = "Proponi di valutare i giocatori che lasciano il tuo gruppo",
  ["Show the tour"] = "Mostra la visita guidata",
  ["Show word"] = "Mostra parola",
  ["Skipped %d."] = { one = "%d saltata.", other = "%d saltate." },
  ["Standing"] = "Valutazione",
  ["Start tour"] = "Inizia la visita guidata",
  ["Status"] = "Stato",
  ["Stayed after the dungeon to help finish my quest."] =
    "È rimasto dopo la spedizione per aiutarmi a finire la mia missione.",
  ["To import from other addons, they need to be active in the game during the import."] =
    "Per importare da altri add-on, devono essere attivi nel gioco durante l'importazione.",
  ["Took the caster ring as a rogue. Never group again."] =
    "Ha preso l'anello da incantatore giocando da ladro. Mai più in gruppo.",
  ["Turn on Show word to choose the words."] = "Attiva «Mostra parola» per scegliere le parole.",
  ["Turn on a status filter to see notes."] = "Attiva un filtro di stato per vedere le note.",
  ["Use the full name, for example /charactercodex Thrall Doomhammer."] =
    "Usa il nome completo, ad esempio /charactercodex Thrall Doomhammer.",
  ["What should you remember about them?"] = "Cosa vuoi ricordare di questo giocatore?",
  ["%s %s: show what's new"] = "%s %s: mostra le novità",
  ["A short tour"] = "Una breve visita guidata",
  ["Group Finder"] = "Ricerca gruppi",
  ["Ratings during PvP"] = "Valutazioni nel PvP",
  ["In PvP matches and while Blizzard restricts addons, ratings in chat and in the lists pause and come back when it ends. Your notes stay, and Codex Note still works."] =
    "Negli scontri PvP e mentre Blizzard limita gli add-on, le valutazioni in chat e negli elenchi si fermano e tornano al termine. Le tue note restano e Nota del diario funziona ancora.",
  -- TASK-043: 1.0.0's fifth news item (its title reuses "Import from other addons")
  ["iWillRemember, Global Ignore List, Blacklist Warden and Personal Player Notes: Options > AddOns > Player Codex > Import from."] =
    "iWillRemember, Global Ignore List, Blacklist Warden e Personal Player Notes: Opzioni > Add-on > Player Codex > Importa da.",
  ["Paused in battlegrounds and arenas. Back when you leave."] =
    "In pausa nei campi di battaglia e nelle arene. Torna disponibile quando esci.",
  ["New to Player Codex, or want a refresher? /charactercodex tour, or Show the tour in Options."] =
    "Nuovo su Player Codex o vuoi un ripasso? /charactercodex tour, oppure Mostra la visita guidata in Opzioni.",
  ["Player lists"] = "Elenchi dei giocatori",
  ["Ratings now show in /who, Recent Allies and your guild's member list too. Hover a name to read your note."] =
    "Ora le valutazioni appaiono anche in /who, negli Alleati recenti e nell'elenco dei membri della tua gilda. Passa il cursore su un nome per leggere la tua nota.",
  ["Version %s"] = "Versione %s",
  ["What's new in Player Codex"] = "Novità di Player Codex",
  ["Your ratings show next to names in the Group Finder; hover a name for your note. Right-click a group or an applicant and choose Codex Note."] =
    "Le tue valutazioni appaiono accanto ai nomi nella ricerca gruppi; passa il cursore su un nome per vedere la tua nota. Clicca col pulsante destro su un gruppo o su un candidato e scegli Nota del diario.",
  ["Your codex is empty"] = "Il tuo diario è vuoto",
  ["and %d more"] = { one = "e %d altro", other = "e altri %d" },
  ["boss encounter"] = "scontro con un boss",
  ["chat lockdown"] = "blocco della chat",
  ["edited %s"] = "modificata: %s",
  ["edited %s@@chat hover: when the note was last changed (today, 3 days ago, 21 Nov)"] = "modificata: %s",
  ["leader"] = "capogruppo",
  ["no"] = "no",
  ["none"] = "nessuno",
  ["off"] = "inattiva",
  ["on"] = "attiva",
  ["restricted area"] = "zona limitata",
  ["today"] = "oggi",
  ["unknown"] = "sconosciuto",
  ["yes"] = "sì",
})
