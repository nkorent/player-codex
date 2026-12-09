local _, ns = ...
if not (ns.Locale and ns.Locale.client == "esMX") then return end

-- Spanish (Mexico) (esMX): only overrides of the shared Spanish table (esES.lua), where the
-- esMX client's own term differs (docs/localization/glossary.md): ADDONS "Accesorios",
-- GUILD_CHALLENGE_TYPE5 "calabozo mítico+", "ícono", "agregar", "reporte",
-- TARGET_TOOLTIP_OPTION "descripciones emergentes", "encuentro contra un jefe",
-- RENOWN_LEVEL_UP_SKIP_BUTTON "Omitir".
-- Gated on the client code: esES.lua registers the shared table under "es" first.
ns.Locale.register("esMX", {
  ["Your rating shows next to their name in chat, in tooltips, in the Group Finder and in player lists. Hover the name to read your note. In PvP matches, ratings pause until the match ends."] =
    "Tu valoración aparece junto a su nombre en el chat, en las descripciones emergentes, en el Buscador de grupos y en las listas de jugadores. Pasa el cursor sobre el nombre para leer tu nota. En las partidas JcJ, las valoraciones se pausan hasta que termina la partida.",
  ["Choose how ratings look, show or hide the minimap button, and import notes from other addons. Find this page under Options > AddOns > Player Codex."] =
    "Elige cómo se ven las valoraciones, muestra u oculta el botón del minimapa e importa notas de otros accesorios. Encontrarás esta página en Opciones > Accesorios > Player Codex.",
  ["%s %s: print the addon's state for a bug report"] =
    "%s %s: muestra el estado del accesorio para un reporte de errores",
  ["%s isn't loaded. Enable it in the AddOns list, type /reload, then import."] =
    "%s no está cargado. Actívalo en Accesorios, escribe /reload y luego importa.",
  ["Added %s"] = "Agregada: %s",
  ["At least one of icon or word stays on."] = "El ícono o la palabra siempre se muestra.",
  ["Copy notes and ratings from another notes addon. A player you already have in Player Codex keeps your note, unless the addon rates them worse: then it asks you."] =
    "Copia notas y valoraciones de otro accesorio de notas. Un jugador que ya tienes en Player Codex conserva tu nota, salvo que el accesorio lo valore peor: entonces te pregunta.",
  ["Import from other addons"] = "Importar de otros accesorios",
  ["Addon list on the minimap"] = "Lista de accesorios en el minimapa",
  ["Player Codex is also listed behind the small button with a number at the minimap's top right. Addons that gather minimap buttons now take its button too."] =
    "Player Codex también aparece en la lista del pequeño botón con un número arriba a la derecha del minimapa. Los accesorios que reúnen los botones del minimapa ahora también recogen el suyo.",
  ["Mythic+ dungeon"] = "calabozo mítico+",
  ["Paused while Blizzard restricts addons."] = "En pausa mientras Blizzard restringe los accesorios.",
  ["Paused while Blizzard restricts addons. Back when it ends."] =
    "En pausa mientras Blizzard restringe los accesorios. Vuelve cuando termine.",
  ["Show icon"] = "Mostrar ícono",
  ["Show notes in player tooltips"] = "Mostrar notas en las descripciones emergentes de jugadores",
  ["To import from other addons, they need to be active in the game during the import."] =
    "Para importar de otros accesorios, deben estar activos en el juego durante la importación.",
  ["In PvP matches and while Blizzard restricts addons, ratings in chat and in the lists pause and come back when it ends. Your notes stay, and Codex Note still works."] =
    "En las partidas JcJ y mientras Blizzard restringe los accesorios, las valoraciones del chat y de las listas se pausan y vuelven al terminar. Tus notas se conservan y Nota del códice sigue funcionando.",
  -- TASK-043: 1.0.0's fifth news item (its title reuses "Import from other addons")
  ["iWillRemember, Global Ignore List, Blacklist Warden and Personal Player Notes: Options > AddOns > Player Codex > Import from."] =
    "iWillRemember, Global Ignore List, Blacklist Warden y Personal Player Notes: Opciones > Accesorios > Player Codex > Importar de.",
  ["boss encounter"] = "encuentro contra un jefe",
})
