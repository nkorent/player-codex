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
  ["Copy notes and ratings from another notes addon. Notes you already have in Player Codex are never overwritten."] =
    "Copiez les notes et évaluations d’un autre add-on de notes. Les notes déjà présentes dans Player Codex ne sont jamais écrasées.",
  ["Dec@@short month name"] = "déc.",
  ["Delete"] = "Supprimer",
  ["Delete note"] = "Supprimer la note",
  ["Delete your note on %s?"] = "Supprimer votre note sur %s\194\160?",
  ["Discard"] = "Abandonner",
  ["Discard your unsaved changes to %s?"] = "Abandonner vos modifications non enregistrées pour %s\194\160?",
  ["Don't get fooled twice."] = "Ne vous faites pas avoir deux fois.",
  ["Done? Save."] = "Terminé\194\160? Enregistrez.",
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
  ["Pick how you rate them."] = "Choisissez votre évaluation.",
  ["Player Codex"] = "Player Codex",
  ["Player Codex debug"] = "Player Codex – débogage",
  ["Positive"] = "Positif",
  ["PvP match"] = "combat en JcJ",
  ["Recent errors: %s"] = "Erreurs récentes\194\160: %s",
  ["Restrictions: %s"] = "Restrictions\194\160: %s",
  ["Right-click any player, a name in chat or their portrait, and choose Codex Note."] =
    "Faites un clic droit sur un joueur, un nom dans la discussion ou son portrait, puis sélectionnez Note du codex.",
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
  ["Show the tour"] = "Afficher la visite",
  ["Show word"] = "Afficher le mot",
  ["Skip"] = "Passer",
  ["Skipped %d."] = { one = "%d ignorée.", other = "%d ignorées." },
  ["Standing"] = "État",
  ["Start tour"] = "Commencer la visite",
  ["Status"] = "État",
  ["Stayed after the dungeon to help finish my quest."] =
    "Est resté après le donjon pour m’aider à finir ma quête.",
  ["Their rating now shows next to their name in chat. Hover the name to read your note. All notes: /charactercodex. Settings: Options > AddOns > Player Codex."] =
    "Son évaluation s’affiche désormais à côté de son nom dans la discussion. Survolez le nom pour lire votre note. Toutes les notes\194\160: /charactercodex. Paramètres\194\160: Options > Add-ons > Player Codex.",
  ["To import from other addons, they need to be active in the game during the import."] =
    "Pour importer depuis d’autres add-ons, ils doivent être actifs dans le jeu pendant l’importation.",
  ["Took the caster ring as a rogue. Never group again."] =
    "A pris l’anneau de lanceur de sorts en jouant voleur. Plus jamais en groupe.",
  ["Turn on Show word to choose the words."] = "Activez «\194\160Afficher le mot\194\160» pour choisir les mots.",
  ["Turn on a status filter to see notes."] = "Activez un filtre d’état pour voir les notes.",
  ["Use the full name, for example /charactercodex Thrall Doomhammer."] =
    "Utilisez le nom complet, par exemple /charactercodex Thrall Doomhammer.",
  ["What should you remember about them?"] = "Que voulez-vous retenir sur ce joueur\194\160?",
  ["Write what you want to remember."] = "Écrivez ce que vous voulez retenir.",
  ["%s %s: show what's new"] = "%s %s\194\160: affiche les nouveautés",
  ["A short tour"] = "Une courte visite",
  ["Group Finder"] = "Recherche de groupe",
  ["It works in the Group Finder, /who, Recent Allies and your guild list too, and in every right-click menu. In PvP matches and while Blizzard restricts addons, ratings pause and come back when it ends."] =
    "Il fonctionne aussi dans la recherche de groupe, /who, les alliances récentes et la liste de votre guilde, ainsi que dans tous les menus du clic droit. Pendant les combats en JcJ et tant que Blizzard restreint les add-ons, les évaluations sont suspendues puis reviennent.",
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
