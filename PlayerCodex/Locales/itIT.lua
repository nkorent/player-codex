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
  ["Share your notes with other players"] =
    "Condividi le tue note con altri giocatori",
  ["Open the list of your notes and click Share… to send the notes it shows to your party or to one player. They get an offer and decide whether to take your notes. If you rate a player worse than they do, they are asked which rating to keep."] =
    "Apri l'elenco delle tue note e clicca su Condividi… per inviare le note mostrate al tuo gruppo o a un giocatore. Ricevono un'offerta e decidono se prendere le tue note. Se valuti un giocatore peggio di loro, viene chiesto a loro quale valutazione tenere.",
  ["Imports ask before changing a rating"] =
    "Le importazioni chiedono prima di cambiare una valutazione",
  ["When an import would give a player a worse rating than yours, Player Codex now asks you first, one player at a time. You decide whether to keep your rating or take the new one. If the import rates a player the same as you or better, your note stays as it is."] =
    "Quando un'importazione darebbe a un giocatore una valutazione peggiore della tua, Player Codex ora ti chiede prima, un giocatore alla volta. Decidi tu se tenere la tua valutazione o prendere quella nuova. Se l'importazione valuta un giocatore come te o meglio, la tua nota resta com'è.",
  -- 1.3.1 (TASK-054): the news
  ["Check notes before you import them"] =
    "Controlla le note prima di importarle",
  ["When you import notes from another addon, or someone shares their notes with you, Player Codex now shows you a list first: every player, their rating and the start of their note. Look it over, then click Import to save them, or Cancel if you don't want them. Nothing is saved until you click Import."] =
    "Quando importi note da un altro add-on, o qualcuno condivide le sue note con te, Player Codex ora ti mostra prima un elenco: ogni giocatore, la sua valutazione e l'inizio della sua nota. Dagli un'occhiata, poi clicca su Importa per salvarle, o su Annulla se non le vuoi. Non viene salvato nulla finché non clicchi su Importa.",
  ["No questions about players you already rated"] =
    "Nessuna domanda sui giocatori già valutati",
  ["When someone leaves your party, Player Codex asks in chat if you want to rate them. It now skips players you already have a note on, so you only get asked about people who are new to you."] =
    "Quando qualcuno lascia il tuo gruppo, Player Codex ti chiede in chat se vuoi valutarlo. Ora salta i giocatori su cui hai già una nota, così ti chiede solo delle persone nuove per te.",
  -- 1.3.2 (TASK-055): its news
  ["Clearer update notes"] =
    "Note di aggiornamento più chiare",
  ["This window now explains each change in full: what is new, where to find it and how it helps you. Below you'll find the last two updates again, explained in more detail."] =
    "Questa finestra ora spiega ogni modifica per intero: cosa c'è di nuovo, dove trovarlo e come ti aiuta. Qui sotto trovi di nuovo gli ultimi due aggiornamenti, spiegati più nel dettaglio.",
  -- 1.3.3 (TASK-056): its news
  ["One-click notes and a right-click menu"] =
    "Le tue note in un clic, e più opzioni",
  ["Clicking the Player Codex button on your minimap now opens the list of all your notes. Right-click it for a small menu where you can open the settings, start the tour, see what's new or hide the button. Player Codex in the game's addon menu, at the top right of your minimap, works the same way, so you can bring the button back from there."] =
    "Un clic sul pulsante di Player Codex sulla tua minimappa ora apre l'elenco di tutte le tue note. Con il clic destro si apre un piccolo elenco di opzioni per aprire le impostazioni, avviare la visita guidata, vedere le novità o nascondere il pulsante. Player Codex nell'elenco degli add-on del gioco, in alto a destra della tua minimappa, funziona allo stesso modo, così puoi far tornare il pulsante da lì.",
  -- 1.3.1 (TASK-054): the party you leave, its line, card heading and news
  ["You left your party. Do you want to rate them?"] =
    "Hai lasciato il tuo gruppo. Vuoi valutarne i giocatori?",
  ["Rate the players from your party?"] =
    "Valutare i giocatori del tuo gruppo?",
  ["Rate the player from your party?"] = "Valutare il giocatore del tuo gruppo?",
  ["Rate the player who left your group?"] = "Valutare il giocatore che ha lasciato il tuo gruppo?",
  ["Player Codex no longer keeps this party: it keeps your last %d."] =
    "Player Codex non conserva più questo gruppo: conserva i tuoi ultimi %d.",
  ["Rate your whole party at once"] =
    "Valuta tutto il tuo gruppo in una volta",
  ["When you leave a party, you now get one message in chat instead of one per player. Click [Rate] in it and a window opens with everyone from that party. Pick a rating for each player and click Save. Players you rated before show their current rating, so you can change it."] =
    "Quando lasci un gruppo, ora ricevi un solo messaggio in chat invece di uno per giocatore. Clicca su [Valuta] nel messaggio e si apre una finestra con tutti quelli di quel gruppo. Scegli una valutazione per ogni giocatore e clicca su Salva. I giocatori che hai già valutato mostrano la loro valutazione attuale, così puoi cambiarla.",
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
  ["%s %s: open a bug report to copy"] = "%s %s: apre una segnalazione di errore da copiare",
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
  ["Guild notes about your own characters"] = "Note di gilda sui tuoi personaggi",
  ["Player Codex now asks the game which members of your guild are your own characters. A guildmate's note about one of them is no longer kept on your other characters, and one kept before is removed."] =
    "Player Codex ora chiede al gioco quali membri della tua gilda sono tuoi personaggi. La nota di un compagno di gilda su uno di loro non viene più conservata sugli altri tuoi personaggi, e quella già conservata viene rimossa.",
  ["No rating request after a layer swap"] = "Nessuna richiesta di valutazione dopo un cambio di strato",
  ["When you remove a player from your party in the open world, for example after a layer swap, Player Codex now asks you to rate them only if they were in your party for 5 minutes. In a dungeon, removing a player still asks at once. Players still in your party are also no longer taken for gone when the game briefly cannot show their names."] =
    "Quando rimuovi un giocatore dal tuo gruppo nel mondo aperto, per esempio dopo un cambio di strato, Player Codex ora ti chiede di valutarlo solo se è rimasto 5 minuti nel tuo gruppo. In una spedizione, rimuovere un giocatore lo chiede ancora subito. Inoltre, i giocatori ancora nel tuo gruppo non vengono più considerati usciti quando il gioco non riesce a mostrare i loro nomi per un attimo.",
  ["Report a bug in one click"] = "Segnala un errore con un clic",
  ["Something not working? Click Report a bug… in the settings or in the minimap button's menu. The report is already selected: copy it with Ctrl+C and post it on Player Codex's CurseForge page."] =
    "Qualcosa non funziona? Fai clic su Segnala un errore… nelle impostazioni o nell'elenco di opzioni del pulsante della minimappa. Il rapporto è già selezionato: copialo con Ctrl+C e pubblicalo sulla pagina CurseForge di Player Codex.",
  ["Guild notes in the note window"] = "Le note di gilda nella finestra della nota",
  ["When your guildmates wrote about a player, the note window now has two tabs: My note and Guild notes. Guild notes shows each of their notes in full, and History… shows every change."] =
    "Quando i tuoi compagni di gilda hanno scritto su un giocatore, la finestra della nota ora ha due schede: La mia nota e Note di gilda. Note di gilda mostra ogni loro nota per intero, e Cronologia… ogni modifica.",
  ["[Rate] always opens the rating window"] = "[Valuta] apre sempre la finestra di valutazione",
  ["Clicking [Rate] in chat now always opens the window with the players to rate, also when there is only one. Player Codex also remembers your last 20 parties, so an older [Rate] still works."] =
    "Un clic su [Valuta] in chat ora apre sempre la finestra con i giocatori da valutare, anche quando ce n'è solo uno. Player Codex inoltre ricorda i tuoi ultimi 20 gruppi, così anche un [Valuta] più vecchio funziona ancora.",
  ["My note"] = "La mia nota",
  ["Guild notes (%d)"] = "Note di gilda (%d)",
  ["History…"] = "Cronologia…",
  ["Close"] = "Chiudi",
  ["Give this to the developer"] = "Invia questo allo sviluppatore",
  ["Copy it with Ctrl+C (Cmd+C on a Mac) and post it on Player Codex's CurseForge page, with what you were doing."] =
    "Copialo con Ctrl+C (Cmd+C su Mac) e pubblicalo sulla pagina CurseForge di Player Codex, insieme a ciò che stavi facendo.",
  ["Report a bug"] = "Segnala un errore",
  ["Report a bug…"] = "Segnala un errore…",
  ["Version: %s"] = "Versione: %s",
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
  ["Bring your notes from other addons"] =
    "Porta le tue note da altri add-on",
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
  ["Click: all notes"] = "Clic: tutte le note",
  ["Right-click: menu"] = "Clic destro: opzioni",
  ["Drag: move"] = "Trascina: sposta",
  -- 1.3.3 (TASK-056): the minimap button's menu
  ["What's new"] = "Novità",
  ["Hide the minimap button"] = "Nascondi il pulsante della minimappa",
  -- 1.5.0 (TASK-058): guild sync
  ["Share notes with your guild automatically"] =
    "Condividi le note con la tua gilda in automatico",
  ["Turn on Guild sync in the settings, then tick Share with guild on a note. Guildmates who use Player Codex see it beside their own notes, and you see theirs. It keeps itself up to date: nobody has to send anything."] =
    "Attiva la sincronizzazione gilda nelle impostazioni, poi spunta «Condividi con la gilda» su una nota. I compagni di gilda che usano Player Codex la vedono accanto alle proprie note, e tu vedi le loro. Si aggiorna da sola: nessuno deve inviare niente.",
  ["Guild notes, their history, and Ignore"] =
    "Note di gilda, la loro cronologia e Ignora",
  ["Your list of notes now has tabs: My notes, Guild notes and Received. Click a player in Guild notes to see every change, who wrote it and who brought it to you. If something looks wrong, ignore that change or that guildmate, and undo it later in the settings."] =
    "L'elenco delle note ora ha delle schede: Le mie note, Note di gilda e Ricevute. Fai clic su un giocatore in Note di gilda per vedere ogni modifica, chi l'ha scritta e chi te l'ha portata. Se qualcosa non torna, ignora quella modifica o quel compagno, e annullalo più tardi nelle impostazioni.",
  ["The command is now /playercodex"] =
    "Il comando ora è /playercodex",
  ["Type /playercodex to open your notes. The old /charactercodex still works."] =
    "Scrivi /playercodex per aprire le tue note. Il vecchio /charactercodex funziona ancora.",
  ["%s on %s: %s"] =
    "%s su %s: %s",
  ["Guild notes come from your guildmates; Player Codex cannot prove who wrote them."] =
    "Le note di gilda arrivano dai tuoi compagni di gilda; Player Codex non può dimostrare chi le ha scritte.",
  ["Guild sync"] =
    "Sincronizzazione gilda",
  ["Ignored changes"] =
    "Modifiche ignorate",
  ["Ignored guildmates"] =
    "Compagni di gilda ignorati",
  ["No changes ignored"] =
    "Nessuna modifica ignorata",
  ["No one ignored"] =
    "Nessuno ignorato",
  ["Shares the notes you mark Share with guild with guildmates who use Player Codex, and shows theirs."] =
    "Condivide le note segnate con «Condividi con la gilda» con i compagni di gilda che usano Player Codex, e mostra le loro.",
  ["Stop ignoring"] =
    "Smetti di ignorare",
  ["You are not in a guild."] =
    "Non sei in una gilda.",
  ["Ignore"] =
    "Ignora",
  ["Ignore everything %s writes or brings? You can undo this in Settings."] =
    "Ignorare tutto ciò che %s scrive o porta? Puoi annullarlo nelle impostazioni.",
  ["Ignore everything from %s"] =
    "Ignora tutto da %s",
  ["Ignore this change"] =
    "Ignora questa modifica",
  ["Ignored@@history: a change the player chose to ignore"] =
    "Ignorata",
  ["Undo"] =
    "Annulla",
  ["Write your own note"] =
    "Scrivi la tua nota",
  ["Your guild: %s"] =
    "La tua gilda: %s",
  ["Your guild: %s (they disagree)"] =
    "La tua gilda: %s (pareri diversi)",
  ["Your note"] =
    "La tua nota",
  ["changed the note@@history"] =
    "ha modificato la nota",
  ["changed the rating@@history"] =
    "ha modificato la valutazione",
  ["new note@@history: a guildmate wrote a note"] =
    "nuova nota",
  ["removed the note@@history"] =
    "ha rimosso la nota",
  ["· brought by %s"] =
    "· portata da %s",
  ["%d from your guild"] =
    { one = "%d dalla tua gilda", other = "%d dalla tua gilda" },
  ["%s, %s"] =
    "%s, %s",
  ["Guild notes"] =
    "Note di gilda",
  ["My notes"] =
    "Le mie note",
  ["No guild notes yet."] =
    "Ancora nessuna nota di gilda.",
  ["Received@@the list window's tab: notes other players shared with you"] =
    "Ricevute",
  ["Share the %d notes shown with your guild?"] =
    { one = "Condividere la %d nota mostrata con la tua gilda?", other = "Condividere le %d note mostrate con la tua gilda?" },
  ["Stop sharing the %d notes shown with your guild?"] =
    { one = "Smettere di condividere la %d nota mostrata con la tua gilda?", other = "Smettere di condividere le %d note mostrate con la tua gilda?" },
  ["Share with guild"] =
    "Condividi con la gilda",
  ["Shared with your guild."] =
    "Condivisa con la tua gilda.",
  ["Stop sharing"] =
    "Smetti di condividere",
  ["Stop sharing with your guild"] =
    "Smetti di condividere con la gilda",
  ["Your guild@@the Share… menu: mark the notes shown Share with guild"] =
    "La tua gilda",
  ["Your guild@@tooltip: the header over the notes your guildmates shared"] =
    "La tua gilda",
  -- 1.4.0 (TASK-057): add a note by typing a name
  ["Open it"] = "Aprila",
  ["Save anyway"] = "Salva comunque",
  ["Check again"] = "Controlla di nuovo",
  ["You already have a note on %s. Open it? What you wrote here is discarded."] =
    "Hai già una nota su %s. Vuoi aprirla? Quello che hai scritto qui verrà scartato.",
  ["%s is not online right now, or the name is misspelled. Save the note anyway?"] =
    "%s non è connesso al momento, oppure il nome è scritto male. Salvare comunque la nota?",
  ["Player Codex couldn't check %s right now. Save the note anyway?"] =
    "Player Codex non è riuscito a controllare %s al momento. Salvare comunque la nota?",
  ["Check"] = "Controlla",
  ["Type the character's full name."] = "Scrivi il nome completo del personaggio.",
  ["Your own realm when you leave it out."] = "Senza reame, vale il tuo.",
  ["Checking…"] = "Controllo in corso…",
  ["Not online right now, or the name is misspelled."] = "Non connesso al momento, oppure il nome è scritto male.",
  ["No answer from the server. Try again in a moment."] = "Nessuna risposta. Riprova tra un momento.",
  ["Use the full name, for example Thrall Doomhammer."] = "Usa il nome completo, per esempio Thrall Doomhammer.",
  ["That is not a character name."] = "Questo non è un nome di personaggio.",
  ["Checking paused: %s. The name is saved as you typed it."] =
    "Controllo in pausa: %s. Il nome viene salvato come l’hai scritto.",
  ["Checking paused while Blizzard restricts addons. The name is saved as you typed it."] =
    "Controllo in pausa finché Blizzard limita gli add-on. Il nome viene salvato come l’hai scritto.",
  ["Add note…"] = "Nuova nota…",
  ["Add a note by typing a name"] = "Aggiungi una nota scrivendo un nome",
  ["Click Add note… in your list of notes and type a character's name. Player Codex checks the name with /who and fills in their class, race, level and guild. If they are not online, you can still save the note."] =
    "Clicca su Nuova nota… nel tuo elenco di note e scrivi il nome di un personaggio. Player Codex controlla il nome con /who e compila classe, razza, livello e gilda. Se non è connesso, puoi comunque salvare la nota.",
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
  ["A minimap button"] =
    "Un pulsante sulla minimappa",
  ["Click it to see all your notes. Right-click it for a menu with the settings, the tour and what's new. Drag it to move it."] =
    "Fai clic per vedere tutte le tue note. Fai clic destro per le opzioni: impostazioni, visita guidata e novità. Trascinalo per spostarlo.",
  ["All your notes"] = "Tutte le tue note",
  ["Every note in one place. Search by name and filter by rating. Type /playercodex to open it any time."] =
    "Tutte le note in un unico posto. Cerca per nome e filtra per valutazione. Scrivi /playercodex per aprirle quando vuoi.",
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
  ["A clearer, step-by-step tour"] =
    "Una visita guidata più chiara, passo dopo passo",
  ["The tour now walks you through Player Codex one step at a time, with Back and Next buttons. It opens each window for you, so you can see everything without another player around. Start it with Show the tour below, or from the settings."] =
    "La visita guidata ora ti accompagna in Player Codex un passo alla volta, con i pulsanti Indietro e Avanti. Apre ogni finestra per te, così puoi vedere tutto senza un altro giocatore vicino. Avviala con Mostra la visita guidata qui sotto, o dalle impostazioni.",
  ["A Player Codex button now sits on the edge of your minimap. Click it to see all your notes, or right-click it for a menu with the settings and more. You can drag it around the minimap, or hide it in the settings."] =
    "Ora c'è un pulsante di Player Codex sul bordo della tua minimappa. Cliccalo per vedere tutte le tue note, o fai clic destro per le impostazioni e altre opzioni. Puoi trascinarlo intorno alla minimappa o nasconderlo nelle impostazioni.",
  ["Save is now on the right"] =
    "Salva ora è a destra",
  ["In the note window, Save is now the button on the far right, with Cancel to its left. Cancel closes the window without saving anything."] =
    "Nella finestra della nota, Salva ora è il pulsante all'estrema destra, con Annulla alla sua sinistra. Annulla chiude la finestra senza salvare nulla.",
  ["Player Codex in the addon menu"] =
    "Player Codex nell'elenco degli add-on",
  ["Player Codex now also appears in the game's addon menu, behind the small button with a number at the top right of your minimap. If an addon of yours gathers minimap buttons into one bar, the Player Codex button now joins that bar too."] =
    "Player Codex ora compare anche nell'elenco degli add-on del gioco, dietro il piccolo pulsante con un numero in alto a destra della tua minimappa. Se uno dei tuoi add-on raccoglie i pulsanti della minimappa in una barra, ora anche il pulsante di Player Codex si unisce a quella barra.",
  ["No more lost notes"] =
    "Basta note perse",
  ["If you close a note with changes you haven't saved, Player Codex now asks first. Choose Discard to close without saving, or Keep editing to go back to your note. A click on Cancel by mistake no longer loses what you wrote."] =
    "Se chiudi una nota con modifiche non salvate, Player Codex ora chiede prima. Scegli Scarta per chiudere senza salvare, o Continua a modificare per tornare alla tua nota. Un clic sbagliato su Annulla non ti fa più perdere quello che hai scritto.",
  -- 1.2.0 (TASK-051): its news
  ["Rate the players you grouped with"] =
    "Valuta i giocatori del tuo gruppo",
  ["When someone leaves your party after you've played together for 5 minutes, or you remove them, Player Codex asks in chat if you want to rate them. Click [Rate] in that message to give them a rating. Nothing pops up on its own, and you can turn this off in the settings."] =
    "Quando qualcuno lascia il tuo gruppo dopo che avete giocato insieme per 5 minuti, o lo rimuovi, Player Codex ti chiede in chat se vuoi valutarlo. Clicca su [Valuta] in quel messaggio per dargli una valutazione. Non si apre nulla da solo, e puoi disattivarlo nelle impostazioni.",
  -- 1.2.1 (TASK-052): its news
  ["Rating made simpler"] =
    "Valutare è più semplice",
  ["Clicking [Rate] for one player now opens the note window, where you pick a rating and can write a note. When several players left, a window lists all of them: pick a rating for each, then click Save."] =
    "Cliccare su [Valuta] per un solo giocatore ora apre la finestra della nota, dove scegli una valutazione e puoi scrivere una nota. Quando sono andati via più giocatori, una finestra li elenca tutti: scegli una valutazione per ciascuno, poi clicca su Salva.",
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
  ["Use the full name, for example /playercodex Thrall Doomhammer."] =
    "Usa il nome completo, ad esempio /playercodex Thrall Doomhammer.",
  ["What should you remember about them?"] = "Cosa vuoi ricordare di questo giocatore?",
  ["%s %s: show what's new"] = "%s %s: mostra le novità",
  ["A short tour of Player Codex"] =
    "Una breve visita guidata di Player Codex",
  ["Your ratings in the Group Finder"] =
    "Le tue valutazioni nella ricerca gruppi",
  ["Ratings pause during PvP"] =
    "Le valutazioni si fermano nel PvP",
  ["In PvP matches, and whenever Blizzard restricts addons, ratings in chat and in player lists pause. They come back as soon as it ends. Your notes are never lost, and Codex Note keeps working the whole time."] =
    "Negli scontri PvP, e ogni volta che Blizzard limita gli add-on, le valutazioni in chat e negli elenchi dei giocatori si fermano. Tornano non appena finisce. Le tue note non vanno mai perse, e Nota del diario continua a funzionare per tutto il tempo.",
  -- TASK-043: 1.0.0's fifth news item (its title reuses "Import from other addons")
  ["Used iWillRemember, Global Ignore List, Blacklist Warden or Personal Player Notes before? You can copy their notes into Player Codex. Go to Options > AddOns > Player Codex and pick the addon under Import from."] =
    "Usavi iWillRemember, Global Ignore List, Blacklist Warden o Personal Player Notes? Puoi copiare le loro note in Player Codex. Vai in Opzioni > Add-on > Player Codex e scegli l'add-on sotto Importa da.",
  ["Paused in battlegrounds and arenas. Back when you leave."] =
    "In pausa nei campi di battaglia e nelle arene. Torna disponibile quando esci.",
  ["New to Player Codex, or want a refresher? The tour shows you around in a few steps. Start it any time by typing /playercodex tour, or with Show the tour in the Player Codex settings."] =
    "Nuovo su Player Codex o vuoi un ripasso? La visita guidata ti mostra tutto in pochi passaggi. Avviala quando vuoi digitando /playercodex tour, oppure con Mostra la visita guidata nelle impostazioni di Player Codex.",
  ["Your ratings in player lists"] =
    "Le tue valutazioni negli elenchi dei giocatori",
  ["Your ratings now also show in the /who list, in Recent Allies and in your guild's member list. Hover a name in any of them to read your note about that player."] =
    "Le tue valutazioni ora appaiono anche nell'elenco di /who, negli Alleati recenti e nell'elenco dei membri della tua gilda. Passa il cursore su un nome in uno di questi elenchi per leggere la tua nota su quel giocatore.",
  ["Version %s"] = "Versione %s",
  ["What's new in Player Codex"] = "Novità di Player Codex",
  ["When you look for a group, or players sign up to yours, your rating now shows next to the names of players you have a note on. Hover a name to read your note. To write a note, right-click a group or an applicant and choose Codex Note."] =
    "Quando cerchi un gruppo, o quando dei giocatori si candidano al tuo, la tua valutazione ora appare accanto al nome dei giocatori su cui hai una nota. Passa il cursore su un nome per leggere la tua nota. Per scrivere una nota, clicca col pulsante destro su un gruppo o su un candidato e scegli Nota del diario.",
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
