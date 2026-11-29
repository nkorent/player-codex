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
  ["%d notes"] = { one = "%d note", other = "%d notes" },
  ["%d notes found in Character Notes"] = {
    one = "%d note trouvée dans Character Notes",
    other = "%d notes trouvées dans Character Notes",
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
  ["%s <name>: open your note on that character"] = "%s <nom>\194\160: ouvre votre note sur ce personnage",
  ["%s adapter off: %s is missing"] = "Adaptateur %s désactivé\194\160: %s est manquant",
  ["%s: open your codex"] = "%s\194\160: ouvre votre codex",
  ["%s:@@a slash reply's prefix: the addon name, then a colon"] = "%s\194\160:",
  ["(no surname)"] = "(sans nom de famille)",
  ["(unreadable)"] = "(illisible)",
  ["Active"] = "Actif",
  ["Adapters: %s"] = "Adaptateurs\194\160: %s",
  ["Added %s"] = "Ajoutée\194\160: %s",
  ["Apr@@short month name"] = "avr.",
  ["Aug@@short month name"] = "août",
  ["Cancel"] = "Annuler",
  ["Character Notes isn't loaded. Enable it in the AddOns list, type /reload, then import."] =
    "Character Notes n’est pas chargé. Activez-le dans la liste des add-ons, tapez /reload, puis importez.",
  ["Chat icons paused: %s. Back when it ends."] =
    "Icônes de discussion en pause\194\160: %s. Retour dès la fin.",
  ["Chat locked (cached): %s"] = "Discussion verrouillée (en cache)\194\160: %s",
  ["Chattynator is loaded without its hyperlink frame: no note on hover there"] =
    "Chattynator est chargé sans son cadre de liens\194\160: aucune note au survol dans ce chat",
  ["Client: %s (build %s, interface %s)"] = "Client\194\160: %s (build %s, interface %s)",
  ["Codex Note"] = "Note du codex",
  ["Commands:"] = "Commandes\194\160:",
  ["Copy notes and ratings from Character Notes. Notes you already have in Player Codex are never overwritten."] =
    "Copiez les notes et évaluations de Character Notes. Les notes déjà présentes dans Player Codex ne " ..
      "sont jamais écrasées.",
  ["Dec@@short month name"] = "déc.",
  ["Delete"] = "Supprimer",
  ["Delete note"] = "Supprimer la note",
  ["Delete your note on %s?"] = "Supprimer votre note sur %s\194\160?",
  ["Discard"] = "Abandonner",
  ["Discard your unsaved changes to %s?"] = "Abandonner vos modifications non enregistrées pour %s\194\160?",
  ["Edit Codex Note"] = "Modifier la note du codex",
  ["Feb@@short month name"] = "févr.",
  ["Found %d notes in Character Notes."] = {
    one = "%d note trouvée dans Character Notes.",
    other = "%d notes trouvées dans Character Notes.",
  },
  ["Full name unavailable here. Player Codex needs the full first and last name."] =
    "Nom complet indisponible ici. Player Codex a besoin du prénom et du nom de famille.",
  ["Import"] = "Importer",
  ["Import from Character Notes"] = "Importer depuis Character Notes",
  ["Imported %d notes."] = { one = "%d note importée.", other = "%d notes importées." },
  ["Jan@@short month name"] = "janv.",
  ["Jul@@short month name"] = "juil.",
  ["Jun@@short month name"] = "juin",
  ["Keep editing"] = "Continuer à modifier",
  ["Level %d"] = "Niveau %d",
  ["Mar@@short month name"] = "mars",
  ["May@@short month name"] = "mai",
  ["Mythic+ dungeon"] = "donjon mythique\194\160+",
  ["Negative"] = "Négatif",
  ["Neutral"] = "Neutre",
  ["No notes match your search."] = "Aucune note ne correspond à votre recherche.",
  ["Not available during this match. The player's name is hidden by Blizzard until the match ends."] =
    "Indisponible pendant ce combat. Blizzard masque le nom du joueur jusqu’à la fin du combat.",
  ["Note"] = "Note",
  ["Notes:"] = "Remarques\194\160:",
  ["Nothing new to import. All %d notes are already in your codex."] = {
    one = "Rien de nouveau à importer. %d note figure déjà dans votre codex.",
    other = "Rien de nouveau à importer. Les %d notes figurent déjà dans votre codex.",
  },
  ["Nov@@short month name"] = "nov.",
  ["Oct@@short month name"] = "oct.",
  ["Okay"] = "OK",
  ["Options"] = "Options",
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
  ["Show notes in player tooltips"] = "Afficher les notes dans les bulles d’aide des joueurs",
  ["Show status icons in chat"] = "Afficher les icônes d’état dans la discussion",
  ["Skipped %d: already in your codex, duplicates or unreadable."] = {
    one = "%d ignorée\194\160: déjà dans votre codex, en double ou illisible.",
    other = "%d ignorées\194\160: déjà dans votre codex, en double ou illisibles.",
  },
  ["Standing"] = "État",
  ["Status"] = "État",
  ["Turn on a status filter to see notes."] = "Activez un filtre d’état pour voir les notes.",
  ["Use the full name, for example /charactercodex Thrall Doomhammer."] =
    "Utilisez le nom complet, par exemple /charactercodex Thrall Doomhammer.",
  ["What should you remember about them?"] = "Que voulez-vous retenir sur ce joueur\194\160?",
  ["Your codex is empty"] = "Votre codex est vide",
  ["boss encounter"] = "combat de boss",
  ["chat lockdown"] = "verrouillage de la discussion",
  ["edited %s"] = "modifiée\194\160: %s",
  ["edited %s@@chat hover: when the note was last changed (today, 3 days ago, 21 Nov)"] =
    "modifiée\194\160: %s",
  ["no"] = "non",
  ["none"] = "aucun",
  ["off"] = "inactive",
  ["on"] = "active",
  ["restricted area"] = "zone restreinte",
  ["today"] = "aujourd’hui",
  ["unknown"] = "inconnu",
  ["yes"] = "oui",
})
