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
  ["Share your notes"] =
    "Partagez vos notes",
  ["In the list of notes, Share… sends the notes shown to your party or a player. They choose to take them; a player they rate better is theirs to decide."] =
    "Dans la liste des notes, Partager… envoie les notes affichées à votre groupe ou à un joueur. Il choisit de les prendre ou non, et décide lui-même pour un joueur qu’il évalue mieux.",
  ["Imports ask first"] =
    "Importer demande d’abord",
  ["When an import rates a player worse than you do, it asks you, one player at a time."] =
    "Quand une importation évalue un joueur moins bien que vous, elle vous demande, un joueur à la fois.",
  -- 1.3.1 (TASK-054): the news
  ["See what comes in"] =
    "Voyez ce qui arrive",
  ["Before an import or a shared list saves anything, a window lists every note it brings, with Cancel and Import."] =
    "Avant qu’une importation ou une liste partagée n’enregistre quoi que ce soit, une fenêtre affiche chaque note apportée, avec Annuler et Importer.",
  ["Quiet for rated players"] =
    "Silence pour les joueurs évalués",
  ["When a player you already have a note on leaves your party, no line in chat asks to rate them."] =
    "Quand un joueur sur qui vous avez déjà une note quitte votre groupe, aucune ligne de discussion ne vous propose de l’évaluer.",
  -- 1.3.1 (TASK-054): the party you leave, its line, card heading and news
  ["You left your party. Do you want to rate them?"] =
    "Vous avez quitté votre groupe. Voulez-vous évaluer ses joueurs\194\160?",
  ["Rate the players from your party?"] =
    "Évaluer les joueurs de votre groupe\194\160?",
  ["Rate the whole party"] =
    "Évaluez tout le groupe",
  ["When you leave a party, one line in chat asks to rate it, and [Rate] opens a card with everyone who was in it."] =
    "Quand vous quittez un groupe, une ligne de discussion vous propose de l’évaluer, et [Évaluer] ouvre une carte avec tous ceux qui en faisaient partie.",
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
  ["%s %s: print the addon's state for a bug report"] =
    "%s %s\194\160: affiche l’état de l’add-on pour un rapport de bug",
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
  ["Click: settings"] = "Clic\194\160: paramètres",
  ["Right-click: all notes"] = "Clic droit\194\160: toutes les notes",
  ["Drag: move"] = "Glisser\194\160: déplacer",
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
  ["Click it to open the settings. Right-click it to see all your notes. Drag it to move it."] =
    "Cliquez dessus pour ouvrir les paramètres. Clic droit pour voir toutes vos notes. Faites-le glisser pour le déplacer.",
  ["All your notes"] = "Toutes vos notes",
  ["Every note in one place. Search by name and filter by rating. Type /charactercodex to open it any time."] =
    "Toutes les notes au même endroit. Cherchez par nom et filtrez par évaluation. Tapez /charactercodex pour l’ouvrir à tout moment.",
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
  ["A clearer tour"] = "Une visite plus claire",
  ["Step by step, with Back and Next. It opens each window for you. Show the tour below, or in Options."] =
    "Pas à pas, avec Retour et Suivant. Elle ouvre chaque fenêtre pour vous. Lancez-la ci-dessous ou dans les Options.",
  ["Click it for the settings, right-click it for all your notes. You can hide it in Options."] =
    "Clic pour les paramètres, clic droit pour toutes vos notes. Vous pouvez le masquer dans les Options.",
  ["Save on the right"] = "Enregistrer à droite",
  ["In the note window, Save is now on the far right and Cancel left of it. Cancel closes without saving."] =
    "Dans la fenêtre de note, Enregistrer est désormais tout à droite et Annuler juste à sa gauche. Annuler ferme sans enregistrer.",
  ["Addon list on the minimap"] = "Liste des add-ons sur la minicarte",
  ["Player Codex is also listed behind the small button with a number at the minimap's top right. Addons that gather minimap buttons now take its button too."] =
    "Player Codex figure aussi dans la liste derrière le petit bouton numéroté en haut à droite de la minicarte. Les add-ons qui regroupent les boutons de la minicarte prennent désormais aussi le sien.",
  ["No lost notes"] = "Plus de notes perdues",
  ["Closing a note with unsaved changes now asks first, so a misclick on Cancel loses nothing."] =
    "Fermer une note aux modifications non enregistrées demande désormais une confirmation. Un clic de trop sur Annuler ne fait plus rien perdre.",
  -- 1.2.0 (TASK-051): its news
  ["Rate your group"] = "Évaluez votre groupe",
  ["When someone leaves your party after 5 minutes, or you remove them, a line in chat asks if you want to rate them. Turn it off in Options."] =
    "Quand quelqu’un quitte votre groupe après 5\194\160min, ou que vous le retirez, une ligne dans la discussion vous propose de l’évaluer. Vous pouvez la désactiver dans les Options.",
  -- 1.2.1 (TASK-052): its news
  ["Rate with Save"] = "Évaluer, puis enregistrer",
  ["[Rate] for one player opens the note window. For several, pick each rating, then click Save."] =
    "[Évaluer] pour un seul joueur ouvre la fenêtre de note. Pour plusieurs, choisissez chaque évaluation, puis cliquez sur Enregistrer.",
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
  ["Use the full name, for example /charactercodex Thrall Doomhammer."] =
    "Utilisez le nom complet, par exemple /charactercodex Thrall Doomhammer.",
  ["What should you remember about them?"] = "Que voulez-vous retenir sur ce joueur\194\160?",
  ["%s %s: show what's new"] = "%s %s\194\160: affiche les nouveautés",
  ["A short tour"] = "Une courte visite",
  ["Group Finder"] = "Recherche de groupe",
  ["Ratings during PvP"] = "Évaluations en JcJ",
  ["In PvP matches and while Blizzard restricts addons, ratings in chat and in the lists pause and come back when it ends. Your notes stay, and Codex Note still works."] =
    "Pendant les combats en JcJ et tant que Blizzard restreint les add-ons, les évaluations dans la discussion et les listes sont suspendues puis reviennent. Vos notes restent, et Note du codex fonctionne toujours.",
  -- TASK-043: 1.0.0's fifth news item (its title reuses "Import from other addons")
  ["iWillRemember, Global Ignore List, Blacklist Warden and Personal Player Notes: Options > AddOns > Player Codex > Import from."] =
    "iWillRemember, Global Ignore List, Blacklist Warden et Personal Player Notes\194\160: Options > Add-ons > Player Codex > Importer depuis.",
  ["Paused in battlegrounds and arenas. Back when you leave."] =
    "En pause dans les champs de bataille et les arènes. Retour dès la sortie.",
  ["New to Player Codex, or want a refresher? /charactercodex tour, or Show the tour in Options."] =
    "Nouveau sur Player Codex, ou besoin d’un rappel\194\160? /charactercodex tour, ou Afficher la visite dans les Options.",
  ["Player lists"] = "Listes de joueurs",
  ["Ratings now show in /who, Recent Allies and your guild's member list too. Hover a name to read your note."] =
    "Les évaluations s’affichent désormais aussi dans /who, les alliances récentes et la liste des membres de votre guilde. Survolez un nom pour lire votre note.",
  ["Version %s"] = "Version %s",
  ["What's new in Player Codex"] = "Nouveautés de Player Codex",
  ["Your ratings show next to names in the Group Finder; hover a name for your note. Right-click a group or an applicant and choose Codex Note."] =
    "Vos évaluations s’affichent à côté des noms dans la recherche de groupe\194\160; survolez un nom pour voir votre note. Faites un clic droit sur un groupe ou un postulant, puis sélectionnez Note du codex.",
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
