local _, ns = ...
if not (ns.Locale and ns.Locale.code == "frFR") then return end

-- French (frFR). Terms follow Blizzard's French client (docs/localization/glossary.md).
-- Plural keys: { one = 0, 1; other = 2, 3, ... }. Form of address: "vous". A no-break space
-- (written \194\160, U+00A0, as the client's NOTE_COLON "Note\194\160:") before ":", "?"
-- and ";" and in "mythique\194\160+"; the typographic apostrophe ’. "Note" is feminine.
ns.Locale.register("frFR", {
  ["%d %s %d@@a date: day, short month name and year"] = "%d %s %d",
  ["%d %s@@a date: day and short month name"] = "%d %s",
  ["%d days ago"] = { one = "il y a %d jour", other = "il y a %d jours" },
  ["%d duplicates will be skipped."] = { one = "%d doublon sera ignoré.", other = "%d doublons seront ignorés." },
  ["%d from other players will be skipped."] = {
    one = "%d note d’un autre joueur sera ignorée.",
    other = "%d notes d’autres joueurs seront ignorées.",
  },
  ["%d ignored players without a note will be skipped."] = {
    one = "%d joueur ignoré sans note sera écarté.",
    other = "%d joueurs ignorés sans note seront écartés.",
  },
  ["%d notes"] = { one = "%d note", other = "%d notes" },
  ["%d notes found in %s"] = { one = "%d note trouvée dans %s", other = "%d notes trouvées dans %s" },
  ["%d unreadable entries will be skipped."] = {
    one = "%d entrée illisible sera ignorée.",
    other = "%d entrées illisibles seront ignorées.",
  },
  ["%d weeks ago"] = { one = "il y a %d semaine", other = "il y a %d semaines" },
  ["%d will be imported."] = { one = "%d note sera importée.", other = "%d notes seront importées." },
  -- 1.3.0 (TASK-053): the conflict rule and its pages
  ["%d you rate better: you choose."] = { one = "%d que vous évaluez mieux\194\160: à vous de choisir.", other = "%d que vous évaluez mieux\194\160: à vous de choisir." },
  ["You:"] = "Vous\194\160:",
  ["%s:"] = "%s\194\160:",
  ["Keep mine"] = "Garder la mienne",
  ["Take theirs"] = "Prendre la sienne",
  ["Rating"] = "Évaluation",
  ["Skip all"] = "Tout passer",
  -- 1.3.0 (TASK-053): the sender's share line
  ["%s declined."] = "%s a refusé.",
  ["No answer from %s."] = "Pas de réponse de %s.",
  ["No answer from your party."] = "Pas de réponse de votre groupe.",
  ["Offered to %s."] = "Proposé à %s.",
  ["Offered to your party."] = "Proposé à votre groupe.",
  ["Shared with %s."] = "Partagé avec %s.",
  ["Sharing stopped: %s is offline."] = "Partage arrêté\194\160: %s s’est déconnecté.",
  ["Sharing with %s: %d / %d"] = "Partage avec %s\194\160: %d / %d",
  -- 1.3.0 (TASK-053): the toggle and the news
  ["Accept shared notes"] =
    "Accepter les notes partagées",
  ["Share your notes with other players"] =
    "Partagez vos notes avec d’autres joueurs",
  ["Open the list of your notes and click Share… to send the notes it shows to your party or to one player. They get an offer and decide whether to take your notes. If you rate a player worse than they do, they are asked which rating to keep."] =
    "Ouvrez la liste de vos notes et cliquez sur Partager… pour envoyer les notes affichées à votre groupe ou à un joueur. Il reçoit une offre et décide s’il prend vos notes. Si vous évaluez un joueur moins bien que lui, il choisit quelle évaluation garder.",
  ["Imports ask before changing a rating"] =
    "Les importations demandent avant de changer une évaluation",
  ["When an import would give a player a worse rating than yours, Player Codex now asks you first, one player at a time. You decide whether to keep your rating or take the new one. If the import rates a player the same as you or better, your note stays as it is."] =
    "Quand une importation donnerait à un joueur une évaluation moins bonne que la vôtre, Player Codex vous demande désormais d’abord, un joueur à la fois. Vous décidez de garder votre évaluation ou de prendre la nouvelle. Si l’importation évalue un joueur comme vous ou mieux, votre note reste telle quelle.",
  -- 1.3.1 (TASK-054): the news
  ["Check notes before you import them"] =
    "Vérifiez les notes avant de les importer",
  ["When you import notes from another addon, or someone shares their notes with you, Player Codex now shows you a list first: every player, their rating and the start of their note. Look it over, then click Import to save them, or Cancel if you don't want them. Nothing is saved until you click Import."] =
    "Quand vous importez des notes depuis un autre add-on, ou que quelqu’un partage ses notes avec vous, Player Codex vous montre désormais d’abord une liste\194\160: chaque joueur, son évaluation et le début de sa note. Parcourez-la, puis cliquez sur Importer pour les enregistrer, ou sur Annuler si vous n’en voulez pas. Rien n’est enregistré avant que vous cliquiez sur Importer.",
  ["No questions about players you already rated"] =
    "Plus aucune demande pour les joueurs déjà évalués",
  ["When someone leaves your party, Player Codex asks in chat if you want to rate them. It now skips players you already have a note on, so you only get asked about people who are new to you."] =
    "Quand quelqu’un quitte votre groupe, Player Codex vous demande dans la discussion si vous voulez l’évaluer. Il ignore désormais les joueurs sur qui vous avez déjà une note, et ne vous interroge que sur ceux qui sont nouveaux pour vous.",
  -- 1.3.2 (TASK-055): its news
  ["Clearer update notes"] =
    "Des notes de mise à jour plus claires",
  ["This window now explains each change in full: what is new, where to find it and how it helps you. Below you'll find the last two updates again, explained in more detail."] =
    "Cette fenêtre explique désormais chaque changement en détail\194\160: ce qui est nouveau, où le trouver et en quoi il vous aide. Plus bas, vous retrouverez les deux dernières mises à jour, expliquées plus en détail.",
  -- 1.3.3 (TASK-056): its news
  ["One-click notes and a right-click menu"] =
    "Vos notes en un clic, et plus d’options",
  ["Clicking the Player Codex button on your minimap now opens the list of all your notes. Right-click it for a small menu where you can open the settings, start the tour, see what's new or hide the button. Player Codex in the game's addon menu, at the top right of your minimap, works the same way, so you can bring the button back from there."] =
    "Un clic sur le bouton Player Codex de votre minicarte ouvre désormais la liste de toutes vos notes. Un clic droit ouvre une petite liste d’options pour ouvrir les paramètres, lancer la visite, voir les nouveautés ou masquer le bouton. Player Codex dans la liste des add-ons du jeu, en haut à droite de votre minicarte, fonctionne de la même façon, vous pouvez donc y faire réapparaître le bouton.",
  -- 1.3.1 (TASK-054): the party you leave, its line, card heading and news
  ["You left your party. Do you want to rate them?"] =
    "Vous avez quitté votre groupe. Voulez-vous évaluer ses joueurs\194\160?",
  ["Rate the players from your party?"] =
    "Évaluer les joueurs de votre groupe\194\160?",
  ["Rate the player from your party?"] = "Évaluer le joueur de votre groupe\194\160?",
  ["Rate the player who left your group?"] = "Évaluer le joueur qui a quitté votre groupe\194\160?",
  ["Player Codex no longer keeps this party: it keeps your last %d."] =
    "Player Codex ne garde plus ce groupe\194\160: il garde vos %d derniers.",
  ["Rate your whole party at once"] =
    "Évaluez tout votre groupe d’un coup",
  ["When you leave a party, you now get one message in chat instead of one per player. Click [Rate] in it and a window opens with everyone from that party. Pick a rating for each player and click Save. Players you rated before show their current rating, so you can change it."] =
    "Quand vous quittez un groupe, vous ne recevez plus qu’une seule demande dans la discussion, au lieu d’une par joueur. Cliquez sur [Évaluer] dedans et une fenêtre s’ouvre avec tous les membres de ce groupe. Choisissez une évaluation pour chaque joueur et cliquez sur Enregistrer. Les joueurs déjà évalués affichent leur évaluation actuelle, que vous pouvez changer.",
  -- 1.3.0 (TASK-053): Share..., its popups and the received lists
  ["Share…"] = "Partager…",
  ["Share"] = "Partager",
  ["Party"] = "Groupe",
  ["A player…"] = "Un joueur…",
  ["Not in a party."] = "Vous n’êtes pas dans un groupe.",
  ["No notes to share."] = "Aucune note à partager.",
  ["Only the first 500 are shared."] = "Seules les 500 premières sont partagées.",
  ["All notes"] = "Toutes les notes",
  ["Delete these"] = "Supprimer celles-ci",
  ["View"] = "Voir",
  ["Decline"] = "Refuser",
  ["Receiving notes from %s…"] = "Réception des notes de %s…",
  ["%s stopped sharing."] = "%s a arrêté le partage.",
  ["Found %d notes from %s."] = { one = "%d note reçue de %s.", other = "%d notes reçues de %s." },
  ["Share %d notes with which player?"] = { one = "Partager %d note avec quel joueur\194\160?", other = "Partager %d notes avec quel joueur\194\160?" },
  ["%s shares %d notes with you."] = { one = "%s partage %d note avec vous.", other = "%s partage %d notes avec vous." },
  ["Delete the %d notes you received from %s on %s?"] = { one = "Supprimer %1$d note reçue de %2$s le %3$s\194\160?", other = "Supprimer les %1$d notes reçues de %2$s le %3$s\194\160?" },
  ["Share %d notes with:"] = { one = "Partager %d note avec\194\160:", other = "Partager %d notes avec\194\160:" },
  ["%s, %s: %d notes"] = { one = "%s, %s\194\160: %d note", other = "%s, %s\194\160: %d notes" },
  ["%d you already have will be skipped."] = {
    one = "%d note que vous avez déjà sera ignorée.",
    other = "%d notes que vous avez déjà seront ignorées.",
  },
  ["%dd ago"] = { one = "il y a %d j", other = "il y a %d j" },
  ["%dw ago"] = { one = "il y a %d sem.", other = "il y a %d sem." },
  ["%s %s: open a bug report to copy"] = "%s %s\194\160: ouvre un rapport de bug à copier",
  ["%s %s: show the tour again"] = "%s %s\194\160: affiche de nouveau la visite",
  ["%s <name>: open your note on that character"] = "%s <nom>\194\160: ouvre votre note sur ce personnage",
  ["%s adapter off: %s is missing"] = "Adaptateur %s désactivé\194\160: %s est manquant",
  ["%s isn't available on this version of the game."] = "%s n’est pas disponible sur cette version du jeu.",
  ["%s isn't loaded. Enable it in the AddOns list, type /reload, then import."] =
    "%s n’est pas chargé. Activez-le dans la liste des add-ons, tapez /reload, puis importez.",
  ["%s: open your codex"] = "%s\194\160: ouvre votre codex",
  ["%s:@@a slash reply's prefix: the addon name, then a colon"] = "%s\194\160:",
  ["(no surname)"] = "(sans nom de famille)",
  ["(unreadable)"] = "(illisible)",
  ["Active"] = "Actif",
  ["Adapters: %s"] = "Adaptateurs\194\160: %s",
  ["Added %s"] = "Ajoutée\194\160: %s",
  ["Apr@@short month name"] = "avr.",
  ["At least one of icon or word stays on."] = "L’icône ou le mot reste toujours affiché.",
  ["Aug@@short month name"] = "août",
  ["Bad@@rating word"] = "Mauvais",
  ["Cancel"] = "Annuler",
  ["Chat locked (cached): %s"] = "Discussion verrouillée (en cache)\194\160: %s",
  ["Chat ratings paused: %s. Back when it ends."] = "Évaluations de discussion en pause\194\160: %s. Retour dès la fin.",
  ["Chattynator is loaded without its hyperlink frame: no note on hover there"] =
    "Chattynator est chargé sans son cadre de liens\194\160: aucune note au survol dans ce chat",
  ["Client: %s (build %s, interface %s)"] = "Client\194\160: %s (build %s, interface %s)",
  ["Guild notes about your own characters"] = "Notes de guilde sur vos propres personnages",
  ["Player Codex now asks the game which members of your guild are your own characters. A guildmate's note about one of them is no longer kept on your other characters, and one kept before is removed."] =
    "Player Codex demande désormais au jeu quels membres de votre guilde sont vos propres personnages. La note d’un membre de la guilde sur l’un d’eux n’est plus gardée sur vos autres personnages, et celle déjà gardée est supprimée.",
  ["No rating request after a layer swap"] = "Plus de demande d’évaluation après un changement de couche",
  ["When you remove a player from your party in the open world, for example after a layer swap, Player Codex now asks you to rate them only if they were in your party for 5 minutes. In a dungeon, removing a player still asks at once. Players still in your party are also no longer taken for gone when the game briefly cannot show their names."] =
    "Quand vous retirez un joueur de votre groupe en monde ouvert, par exemple après un changement de couche, Player Codex vous demande désormais de l’évaluer seulement s’il est resté 5 min dans votre groupe. Dans un donjon, retirer un joueur vous le demande toujours tout de suite. Les joueurs encore dans votre groupe ne sont plus non plus considérés comme partis quand le jeu ne peut pas afficher leur nom un instant.",
  ["Report a bug in one click"] = "Signaler un bug en un clic",
  ["Something not working? Click Report a bug… in the settings or in the minimap button's menu. The report is already selected: copy it with Ctrl+C and post it on Player Codex's CurseForge page."] =
    "Quelque chose ne marche pas\194\160? Cliquez sur Signaler un bug… dans les paramètres ou dans la liste d’options du bouton de la minicarte. Le rapport est déjà sélectionné\194\160: copiez-le avec Ctrl+C et publiez-le sur la page CurseForge de Player Codex.",
  ["Guild notes in the note window"] = "Les notes de guilde dans la fenêtre de note",
  ["When your guildmates wrote about a player, the note window now has two tabs: My note and Guild notes. Guild notes shows each of their notes in full, and History… shows every change."] =
    "Quand des membres de votre guilde ont écrit sur un joueur, la fenêtre de note a désormais deux onglets\194\160: Ma note et Notes de guilde. Notes de guilde affiche chacune de leurs notes en entier, et Historique… chaque changement.",
  ["[Rate] always opens the rating window"] = "[Évaluer] ouvre toujours la fenêtre d’évaluation",
  ["Clicking [Rate] in chat now always opens the window with the players to rate, also when there is only one. Player Codex also remembers your last 20 parties, so an older [Rate] still works."] =
    "Un clic sur [Évaluer] dans la discussion ouvre désormais toujours la fenêtre des joueurs à évaluer, même s’il n’y en a qu’un. Player Codex retient aussi vos 20 derniers groupes, si bien qu’un [Évaluer] plus ancien fonctionne encore.",
  ["My note"] = "Ma note",
  ["Guild notes (%d)"] = "Notes de guilde (%d)",
  ["History…"] = "Historique…",
  ["Close"] = "Fermer",
  ["Give this to the developer"] = "À transmettre au développeur",
  ["Copy it with Ctrl+C (Cmd+C on a Mac) and post it on Player Codex's CurseForge page, with what you were doing."] =
    "Copiez-le avec Ctrl+C (Cmd+C sur Mac) et publiez-le sur la page CurseForge de Player Codex, avec ce que vous faisiez.",
  ["Report a bug"] = "Signaler un bug",
  ["Report a bug…"] = "Signaler un bug…",
  ["Version: %s"] = "Version\194\160: %s",
  ["Codex Note"] = "Note du codex",
  ["Commands:"] = "Commandes\194\160:",
  ["Copy notes and ratings from another notes addon. A player you already have in Player Codex keeps your note, unless the addon rates them worse: then it asks you."] =
    "Copiez les notes et évaluations d’un autre add-on de notes. Un joueur déjà présent dans Player Codex garde votre note, sauf si l’add-on l’évalue moins bien\194\160: il vous demande alors.",
  ["Dec@@short month name"] = "déc.",
  ["Delete"] = "Supprimer",
  ["Delete note"] = "Supprimer la note",
  ["Delete your note on %s?"] = "Supprimer votre note sur %s\194\160?",
  ["Discard"] = "Abandonner",
  ["Discard your unsaved changes to %s?"] = "Abandonner vos modifications non enregistrées pour %s\194\160?",
  ["Don't get fooled twice."] = "Ne vous faites pas avoir deux fois.",
  ["Edit Codex Note"] = "Modifier la note du codex",
  ["Feb@@short month name"] = "févr.",
  ["Found %d notes in %s."] = { one = "%d note trouvée dans %s.", other = "%d notes trouvées dans %s." },
  ["Full name unavailable here. Player Codex needs the full first and last name."] =
    "Nom complet indisponible ici. Player Codex a besoin du prénom et du nom de famille.",
  ["Good / Neutral / Bad"] = "Bon / Neutre / Mauvais",
  ["Good@@rating word"] = "Bon",
  ["Hidden names"] = "Noms masqués",
  ["How ratings look"] = "Apparence des évaluations",
  ["Import"] = "Importer",
  ["Import from"] = "Importer depuis",
  ["Import from %s"] = "Importer depuis %s",
  ["Import from other addons"] = "Importer depuis d’autres add-ons",
  ["Bring your notes from other addons"] =
    "Récupérez vos notes d’autres add-ons",
  ["Imported %d notes."] = { one = "%d note importée.", other = "%d notes importées." },
  ["Jan@@short month name"] = "janv.",
  ["Jul@@short month name"] = "juil.",
  ["Jun@@short month name"] = "juin",
  ["Keep editing"] = "Continuer à modifier",
  ["Level %d"] = "Niveau %d",
  ["Mar@@short month name"] = "mars",
  ["May@@short month name"] = "mai",
  ["My own words"] = "Mes propres mots",
  ["Mythic+ dungeon"] = "donjon mythique\194\160+",
  ["Negative"] = "Négatif",
  ["Neutral"] = "Neutre",
  ["Neutral@@rating word"] = "Neutre",
  ["Next"] = "Suivant",
  ["Next time they whisper you “inv”, you'll already know."] =
    "La prochaine fois qu’on vous chuchotera «\194\160inv\194\160», vous saurez déjà.",
  ["No notes match your search."] = "Aucune note ne correspond à votre recherche.",
  ["Not available during this match. The player's name is hidden by Blizzard until the match ends."] =
    "Indisponible pendant ce combat. Blizzard masque le nom du joueur jusqu’à la fin du combat.",
  ["Note"] = "Note",
  ["Notes:"] = "Remarques\194\160:",
  ["Nothing new to import."] = "Rien de nouveau à importer.",
  ["Nothing new to import. All %d notes are already in your codex."] = {
    one = "Rien de nouveau à importer. %d note figure déjà dans votre codex.",
    other = "Rien de nouveau à importer. Les %d notes figurent déjà dans votre codex.",
  },
  ["Nov@@short month name"] = "nov.",
  ["Oct@@short month name"] = "oct.",
  ["Okay"] = "OK",
  ["Options"] = "Options",
  ["Paused during combat. Back when it ends."] = "En pause pendant le combat. Retour dès la fin.",
  ["Paused while Blizzard restricts addons."] = "En pause tant que Blizzard restreint les add-ons.",
  ["Paused while Blizzard restricts addons. Back when it ends."] =
    "En pause tant que Blizzard restreint les add-ons. Retour dès la fin.",
  ["Paused: %s"] = "En pause\194\160: %s",
  ["Player Codex"] = "Player Codex",
  ["Player Codex debug"] = "Player Codex – débogage",
  ["Positive"] = "Positif",
  ["PvP match"] = "combat en JcJ",
  ["Recent errors: %s"] = "Erreurs récentes\194\160: %s",
  ["Restrictions: %s"] = "Restrictions\194\160: %s",
  ["Right-click any player, on their portrait or their name in chat, and choose %s."] =
    "Faites un clic droit sur un joueur, sur son portrait ou sur son nom dans la discussion, puis " ..
      "sélectionnez %s.",
  ["Save"] = "Enregistrer",
  ["Saved notes come from another client (%s); kept as they are"] =
    "Les notes enregistrées viennent d’un autre client (%s)\194\160; conservées telles quelles",
  ["Search notes"] = "Rechercher des notes",
  ["Secret restrictions: %s"] = "Restrictions secrètes\194\160: %s",
  ["Sep@@short month name"] = "sept.",
  ["Show icon"] = "Afficher l’icône",
  ["Show notes in player tooltips"] = "Afficher les notes dans les bulles d’aide des joueurs",
  ["Show notes in the Group Finder"] = "Afficher les notes dans la recherche de groupe",
  ["Show ratings in chat"] = "Afficher les évaluations dans la discussion",
  ["Show ratings in player lists"] = "Afficher les évaluations dans les listes de joueurs",
  ["Show the minimap button"] = "Afficher le bouton de la minicarte",
  ["Click: all notes"] = "Clic\194\160: toutes les notes",
  ["Right-click: menu"] = "Clic droit\194\160: options",
  ["Drag: move"] = "Glisser\194\160: déplacer",
  -- 1.3.3 (TASK-056): the minimap button's menu
  ["What's new"] = "Nouveautés",
  ["Hide the minimap button"] = "Masquer le bouton de la minicarte",
  -- 1.5.0 (TASK-058): guild sync
  ["Share notes with your guild automatically"] =
    "Partagez vos notes avec votre guilde, automatiquement",
  ["Turn on Guild sync in the settings, then tick Share with guild on a note. Guildmates who use Player Codex see it beside their own notes, and you see theirs. It keeps itself up to date: nobody has to send anything."] =
    "Activez la synchro de guilde dans les paramètres, puis cochez «\194\160Partager avec la guilde\194\160» sur une note. Les membres de votre guilde qui utilisent Player Codex la voient à côté de leurs propres notes, et vous voyez les leurs. Tout reste à jour tout seul\194\160: personne n'a rien à envoyer.",
  ["Guild notes, their history, and Ignore"] =
    "Notes de guilde, leur historique et Ignorer",
  ["Your list of notes now has tabs: My notes, Guild notes and Received. Click a player in Guild notes to see every change, who wrote it and who brought it to you. If something looks wrong, ignore that change or that guildmate, and undo it later in the settings."] =
    "Votre liste de notes a maintenant des onglets\194\160: Mes notes, Notes de guilde et Reçues. Cliquez sur un joueur dans Notes de guilde pour voir chaque modification, qui l'a écrite et qui vous l'a apportée. Si quelque chose semble faux, ignorez cette modification ou ce membre, et annulez-le plus tard dans les paramètres.",
  ["The command is now /playercodex"] =
    "La commande est désormais /playercodex",
  ["Type /playercodex to open your notes. The old /charactercodex still works."] =
    "Tapez /playercodex pour ouvrir vos notes. L'ancien /charactercodex fonctionne toujours.",
  ["%s on %s: %s"] =
    "%s sur %s\194\160: %s",
  ["Guild notes come from your guildmates; Player Codex cannot prove who wrote them."] =
    "Les notes de guilde viennent de vos membres de guilde\194\160; Player Codex ne peut pas prouver qui les a écrites.",
  ["Guild sync"] =
    "Synchro de guilde",
  ["Ignored changes"] =
    "Modifications ignorées",
  ["Ignored guildmates"] =
    "Membres de guilde ignorés",
  ["No changes ignored"] =
    "Aucune modification ignorée",
  ["No one ignored"] =
    "Personne n'est ignoré",
  ["Shares the notes you mark Share with guild with guildmates who use Player Codex, and shows theirs."] =
    "Partage les notes marquées «\194\160Partager avec la guilde\194\160» avec les membres de guilde qui utilisent Player Codex, et affiche les leurs.",
  ["Stop ignoring"] =
    "Ne plus ignorer",
  ["You are not in a guild."] =
    "Vous n'êtes pas dans une guilde.",
  ["Ignore"] =
    "Ignorer",
  ["Ignore everything %s writes or brings? You can undo this in Settings."] =
    "Ignorer tout ce que %s écrit ou apporte\194\160? Vous pourrez l'annuler dans les paramètres.",
  ["Ignore everything from %s"] =
    "Ignorer tout de %s",
  ["Ignore this change"] =
    "Ignorer cette modification",
  ["Ignored@@history: a change the player chose to ignore"] =
    "Ignorée",
  ["Undo"] =
    "Annuler",
  ["Write your own note"] =
    "Écrire votre propre note",
  ["Your guild: %s"] =
    "Votre guilde\194\160: %s",
  ["Your guild: %s (they disagree)"] =
    "Votre guilde\194\160: %s (avis partagés)",
  ["Your note"] =
    "Votre note",
  ["changed the note@@history"] =
    "a modifié la note",
  ["changed the rating@@history"] =
    "a modifié l'évaluation",
  ["new note@@history: a guildmate wrote a note"] =
    "nouvelle note",
  ["removed the note@@history"] =
    "a retiré la note",
  ["· brought by %s"] =
    "· apportée par %s",
  ["%d from your guild"] =
    { one = "%d de votre guilde", other = "%d de votre guilde" },
  ["%s, %s"] =
    "%s, %s",
  ["Guild notes"] =
    "Notes de guilde",
  ["My notes"] =
    "Mes notes",
  ["No guild notes yet."] =
    "Pas encore de notes de guilde.",
  ["Received@@the list window's tab: notes other players shared with you"] =
    "Reçues",
  ["Share the %d notes shown with your guild?"] =
    { one = "Partager la %d note affichée avec votre guilde\194\160?", other = "Partager les %d notes affichées avec votre guilde\194\160?" },
  ["Stop sharing the %d notes shown with your guild?"] =
    { one = "Ne plus partager la %d note affichée avec votre guilde\194\160?", other = "Ne plus partager les %d notes affichées avec votre guilde\194\160?" },
  ["Share with guild"] =
    "Partager avec la guilde",
  ["Shared with your guild."] =
    "Partagée avec votre guilde.",
  ["Stop sharing"] =
    "Ne plus partager",
  ["Stop sharing with your guild"] =
    "Ne plus partager avec votre guilde",
  ["Your guild@@the Share… menu: mark the notes shown Share with guild"] =
    "Votre guilde",
  ["Your guild@@tooltip: the header over the notes your guildmates shared"] =
    "Votre guilde",
  -- 1.4.0 (TASK-057): add a note by typing a name
  ["Open it"] = "Ouvrir",
  ["Save anyway"] = "Enregistrer quand même",
  ["Check again"] = "Vérifier à nouveau",
  ["You already have a note on %s. Open it? What you wrote here is discarded."] =
    "Vous avez déjà une note sur %s. L’ouvrir\194\160? Ce que vous avez écrit ici sera abandonné.",
  ["%s is not online right now, or the name is misspelled. Save the note anyway?"] =
    "%s n’est pas en ligne pour le moment, ou le nom est mal orthographié. Enregistrer la note quand même\194\160?",
  ["Player Codex couldn't check %s right now. Save the note anyway?"] =
    "Player Codex n’a pas pu vérifier %s pour le moment. Enregistrer la note quand même\194\160?",
  ["Check"] = "Vérifier",
  ["Type the character's full name."] = "Saisissez le nom complet du personnage.",
  ["Your own realm when you leave it out."] = "Sans royaume, c’est le vôtre.",
  ["Checking…"] = "Vérification…",
  ["Not online right now, or the name is misspelled."] =
    "Pas en ligne pour le moment, ou le nom est mal orthographié.",
  ["No answer from the server. Try again in a moment."] = "Pas de réponse du serveur. Réessayez dans un instant.",
  ["Use the full name, for example Thrall Doomhammer."] = "Utilisez le nom complet, par exemple Thrall Doomhammer.",
  ["That is not a character name."] = "Ce n’est pas un nom de personnage.",
  ["Checking paused: %s. The name is saved as you typed it."] =
    "Vérification en pause\194\160: %s. Le nom est enregistré tel que vous l’avez saisi.",
  ["Checking paused while Blizzard restricts addons. The name is saved as you typed it."] =
    "Vérification en pause tant que Blizzard restreint les add-ons. Le nom est enregistré tel que vous l’avez saisi.",
  ["Add note…"] = "Nouvelle note…",
  ["Add a note by typing a name"] = "Ajoutez une note en tapant un nom",
  ["Click Add note… in your list of notes and type a character's name. Player Codex checks the name with /who and fills in their class, race, level and guild. If they are not online, you can still save the note."] =
    "Cliquez sur Nouvelle note… dans la liste de vos notes et tapez le nom d’un personnage. Player Codex vérifie le nom avec /who et remplit sa classe, sa race, son niveau et sa guilde. S’il n’est pas en ligne, vous pouvez quand même enregistrer la note.",
  -- 1.1.0 (TASK-047): the practice tour and the minimap button
  ["Write a note"] = "Écrire une note",
  ["Right-click any player and choose Codex Note. It works on names in chat, on portraits and in player lists. Try it here: click Codex Note."] =
    "Faites un clic droit sur un joueur et choisissez Note du codex. Cela fonctionne sur les noms dans la discussion, sur le portrait d’un joueur et dans les listes de joueurs. Essayez ici\194\160: cliquez sur Note du codex.",
  ["Rate them"] = "Évaluer",
  ["Pick how you rate this player: positive, neutral or negative."] =
    "Choisissez comment vous évaluez ce joueur\194\160: positif, neutre ou négatif.",
  ["Add your note"] = "Ajouter votre note",
  ["Write what you want to remember about them."] =
    "Écrivez ce dont vous voulez vous souvenir à son sujet.",
  ["Save it"] = "Enregistrer",
  ["Click Save to keep the note. This one is practice, so nothing is kept."] =
    "Cliquez sur Enregistrer pour garder la note. Ceci n’est qu’un exercice, rien n’est gardé.",
  ["See it later"] = "Le reconnaître plus tard",
  ["Your rating shows next to their name in chat, in tooltips, in the Group Finder and in player lists. Hover the name to read your note. In PvP matches, ratings pause until the match ends."] =
    "Votre évaluation s’affiche à côté de son nom dans la discussion, dans les infobulles, dans la Recherche de groupe et dans les listes de joueurs. Survolez le nom pour lire votre note. En partie JcJ, les évaluations sont suspendues jusqu’à la fin de la partie.",
  ["Minimap button"] = "Bouton de la minicarte",
  ["A minimap button"] =
    "Un bouton sur la minicarte",
  ["Click it to see all your notes. Right-click it for a menu with the settings, the tour and what's new. Drag it to move it."] =
    "Cliquez dessus pour voir toutes vos notes. Clic droit pour les options\194\160: les paramètres, la visite et les nouveautés. Faites-le glisser pour le déplacer.",
  ["All your notes"] = "Toutes vos notes",
  ["Every note in one place. Search by name and filter by rating. Type /playercodex to open it any time."] =
    "Toutes les notes au même endroit. Cherchez par nom et filtrez par évaluation. Tapez /playercodex pour l’ouvrir à tout moment.",
  ["Settings"] = "Paramètres",
  ["Choose how ratings look, show or hide the minimap button, and import notes from other addons. Find this page under Options > AddOns > Player Codex."] =
    "Choisissez l’apparence des évaluations, affichez ou masquez le bouton de la minicarte et importez des notes d’autres add-ons. Vous trouverez ces paramètres dans Options > Add-ons > Player Codex.",
  ["Close your note window to continue."] = "Fermez votre fenêtre de note pour continuer.",
  ["Step %d of %d"] = "Étape %d sur %d",
  ["Back"] = "Retour",
  ["Done"] = "Terminer",
  ["Not now"] = "Plus tard",
  ["Whisper"] = "Chuchoter",
  ["Invite"] = "Inviter",
  ["A clearer, step-by-step tour"] =
    "Une visite plus claire, pas à pas",
  ["The tour now walks you through Player Codex one step at a time, with Back and Next buttons. It opens each window for you, so you can see everything without another player around. Start it with Show the tour below, or from the settings."] =
    "La visite vous guide désormais dans Player Codex une étape à la fois, avec les boutons Retour et Suivant. Elle ouvre chaque fenêtre pour vous, pour que vous voyiez tout sans autre joueur à proximité. Lancez-la avec Afficher la visite ci-dessous, ou depuis les paramètres.",
  ["A Player Codex button now sits on the edge of your minimap. Click it to see all your notes, or right-click it for a menu with the settings and more. You can drag it around the minimap, or hide it in the settings."] =
    "Un bouton Player Codex se trouve désormais au bord de votre minicarte. Cliquez dessus pour voir toutes vos notes, ou faites un clic droit pour les paramètres et d’autres options. Vous pouvez le déplacer autour de la minicarte, ou le masquer dans les paramètres.",
  ["Save is now on the right"] =
    "Enregistrer est désormais à droite",
  ["In the note window, Save is now the button on the far right, with Cancel to its left. Cancel closes the window without saving anything."] =
    "Dans la fenêtre de note, Enregistrer est désormais le bouton tout à droite, avec Annuler juste à sa gauche. Annuler ferme la fenêtre sans rien enregistrer.",
  ["Player Codex in the addon menu"] =
    "Player Codex dans la liste des add-ons",
  ["Player Codex now also appears in the game's addon menu, behind the small button with a number at the top right of your minimap. If an addon of yours gathers minimap buttons into one bar, the Player Codex button now joins that bar too."] =
    "Player Codex figure désormais aussi dans la liste des add-ons du jeu, derrière le petit bouton numéroté en haut à droite de votre minicarte. Si l’un de vos add-ons regroupe les boutons de la minicarte dans une barre, le bouton de Player Codex la rejoint désormais aussi.",
  ["No more lost notes"] =
    "Plus de notes perdues",
  ["If you close a note with changes you haven't saved, Player Codex now asks first. Choose Discard to close without saving, or Keep editing to go back to your note. A click on Cancel by mistake no longer loses what you wrote."] =
    "Si vous fermez une note dont les modifications ne sont pas enregistrées, Player Codex vous demande désormais d’abord. Choisissez Abandonner pour fermer sans enregistrer, ou Continuer à modifier pour revenir à votre note. Un clic sur Annuler par erreur ne vous fait plus perdre ce que vous avez écrit.",
  -- 1.2.0 (TASK-051): its news
  ["Rate the players you grouped with"] =
    "Évaluez les joueurs de votre groupe",
  ["When someone leaves your party after you've played together for 5 minutes, or you remove them, Player Codex asks in chat if you want to rate them. Click [Rate] in that message to give them a rating. Nothing pops up on its own, and you can turn this off in the settings."] =
    "Quand quelqu’un quitte votre groupe après 5 min de jeu ensemble, ou que vous le retirez, Player Codex vous demande dans la discussion si vous voulez l’évaluer. Cliquez sur [Évaluer] dans la discussion pour lui donner une évaluation. Rien ne s’ouvre tout seul, et vous pouvez désactiver cette option dans les paramètres.",
  -- 1.2.1 (TASK-052): its news
  ["Rating made simpler"] =
    "Évaluer plus simplement",
  ["Clicking [Rate] for one player now opens the note window, where you pick a rating and can write a note. When several players left, a window lists all of them: pick a rating for each, then click Save."] =
    "Cliquer sur [Évaluer] pour un seul joueur ouvre désormais la fenêtre de note, où vous choisissez une évaluation et pouvez écrire une note. Quand plusieurs joueurs sont partis, une fenêtre les liste tous\194\160: choisissez une évaluation pour chacun, puis cliquez sur Enregistrer.",
  -- 1.2.0 (TASK-051): the rate line in chat
  ["%s left your party. Do you want to rate them?"] =
    "%s a quitté votre groupe. Voulez-vous évaluer ce personnage\194\160?",
  ["Rate"] = "Évaluer",
  -- the rate card
  ["Rate the players who left your group?"] =
    "Évaluer les joueurs qui ont quitté votre groupe\194\160?",
  -- the rate line's setting
  ["Ask to rate players who leave your group"] = "Proposer d’évaluer les joueurs qui quittent votre groupe",
  ["Show the tour"] = "Afficher la visite",
  ["Show word"] = "Afficher le mot",
  ["Skipped %d."] = { one = "%d ignorée.", other = "%d ignorées." },
  ["Standing"] = "État",
  ["Start tour"] = "Commencer la visite",
  ["Status"] = "État",
  ["Stayed after the dungeon to help finish my quest."] =
    "Est resté après le donjon pour m’aider à finir ma quête.",
  ["To import from other addons, they need to be active in the game during the import."] =
    "Pour importer depuis d’autres add-ons, ils doivent être actifs dans le jeu pendant l’importation.",
  ["Took the caster ring as a rogue. Never group again."] =
    "A pris l’anneau de lanceur de sorts en jouant voleur. Plus jamais en groupe.",
  ["Turn on Show word to choose the words."] = "Activez «\194\160Afficher le mot\194\160» pour choisir les mots.",
  ["Turn on a status filter to see notes."] = "Activez un filtre d’état pour voir les notes.",
  ["Use the full name, for example /playercodex Thrall Doomhammer."] =
    "Utilisez le nom complet, par exemple /playercodex Thrall Doomhammer.",
  ["What should you remember about them?"] = "Que voulez-vous retenir sur ce joueur\194\160?",
  ["%s %s: show what's new"] = "%s %s\194\160: affiche les nouveautés",
  ["A short tour of Player Codex"] =
    "Une courte visite de Player Codex",
  ["Your ratings in the Group Finder"] =
    "Vos évaluations dans la recherche de groupe",
  ["Ratings pause during PvP"] =
    "Les évaluations suspendues en JcJ",
  ["In PvP matches, and whenever Blizzard restricts addons, ratings in chat and in player lists pause. They come back as soon as it ends. Your notes are never lost, and Codex Note keeps working the whole time."] =
    "Pendant les combats en JcJ, et chaque fois que Blizzard restreint les add-ons, les évaluations dans la discussion et les listes de joueurs sont suspendues. Elles reviennent dès que c’est fini. Vos notes ne sont jamais perdues, et Note du codex fonctionne tout du long.",
  -- TASK-043: 1.0.0's fifth news item (its title reuses "Import from other addons")
  ["Used iWillRemember, Global Ignore List, Blacklist Warden or Personal Player Notes before? You can copy their notes into Player Codex. Go to Options > AddOns > Player Codex and pick the addon under Import from."] =
    "Vous utilisiez iWillRemember, Global Ignore List, Blacklist Warden ou Personal Player Notes\194\160? Vous pouvez copier leurs notes dans Player Codex. Allez dans Options > Add-ons > Player Codex et choisissez l’add-on sous Importer depuis.",
  ["Paused in battlegrounds and arenas. Back when you leave."] =
    "En pause dans les champs de bataille et les arènes. Retour dès la sortie.",
  ["New to Player Codex, or want a refresher? The tour shows you around in a few steps. Start it any time by typing /playercodex tour, or with Show the tour in the Player Codex settings."] =
    "Nouveau sur Player Codex, ou besoin d’un rappel\194\160? La visite vous présente l’essentiel en quelques étapes. Lancez-la à tout moment en tapant /playercodex tour, ou avec Afficher la visite dans les paramètres de Player Codex.",
  ["Your ratings in player lists"] =
    "Vos évaluations dans les listes de joueurs",
  ["Your ratings now also show in the /who list, in Recent Allies and in your guild's member list. Hover a name in any of them to read your note about that player."] =
    "Vos évaluations s’affichent désormais aussi dans la liste /who, dans les alliances récentes et dans la liste des membres de votre guilde. Survolez un nom dans l’une d’elles pour lire votre note sur ce joueur.",
  ["Version %s"] = "Version %s",
  ["What's new in Player Codex"] = "Nouveautés de Player Codex",
  ["When you look for a group, or players sign up to yours, your rating now shows next to the names of players you have a note on. Hover a name to read your note. To write a note, right-click a group or an applicant and choose Codex Note."] =
    "Quand vous cherchez un groupe, ou que des joueurs postulent au vôtre, votre évaluation s’affiche désormais à côté du nom des joueurs sur qui vous avez une note. Survolez un nom pour lire votre note. Pour écrire une note, faites un clic droit sur un groupe ou un postulant, puis sélectionnez Note du codex.",
  ["Your codex is empty"] = "Votre codex est vide",
  ["and %d more"] = { one = "et %d autre", other = "et %d autres" },
  ["boss encounter"] = "combat de boss",
  ["chat lockdown"] = "verrouillage de la discussion",
  ["edited %s"] = "modifiée\194\160: %s",
  ["edited %s@@chat hover: when the note was last changed (today, 3 days ago, 21 Nov)"] =
    "modifiée\194\160: %s",
  ["leader"] = "responsable",
  ["no"] = "non",
  ["none"] = "aucun",
  ["off"] = "inactive",
  ["on"] = "active",
  ["restricted area"] = "zone restreinte",
  ["today"] = "aujourd’hui",
  ["unknown"] = "inconnu",
  ["yes"] = "oui",
})
