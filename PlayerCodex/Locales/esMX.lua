local _, ns = ...
if not (ns.Locale and ns.Locale.client == "esMX") then return end

-- Spanish (Mexico) (esMX): only overrides of the shared Spanish table (esES.lua), where the
-- esMX client's own term differs (docs/localization/glossary.md): ADDONS "Accesorios",
-- GUILD_CHALLENGE_TYPE5 "calabozo mítico+", "ícono", "agregar", "reporte",
-- TARGET_TOOLTIP_OPTION "descripciones emergentes", "encuentro contra un jefe",
-- RENOWN_LEVEL_UP_SKIP_BUTTON "Omitir".
-- Gated on the client code: esES.lua registers the shared table under "es" first.
ns.Locale.register("esMX", {
  ["%s %s: print the addon's state for a bug report"] =
    "%s %s: muestra el estado del accesorio para un reporte de errores",
  ["%s isn't loaded. Enable it in the AddOns list, type /reload, then import."] =
    "%s no está cargado. Actívalo en Accesorios, escribe /reload y luego importa.",
  ["Added %s"] = "Agregada: %s",
  ["At least one of icon or word stays on."] = "El ícono o la palabra siempre se muestra.",
  ["Copy notes and ratings from another notes addon. Notes you already have in Player Codex are never overwritten."] =
    "Copia notas y valoraciones de otro accesorio de notas. Las notas que ya tienes en Player Codex nunca se sobrescriben.",
  ["Import from other addons"] = "Importar de otros accesorios",
  ["Mythic+ dungeon"] = "calabozo mítico+",
  ["Paused while Blizzard restricts addons."] = "En pausa mientras Blizzard restringe los accesorios.",
  ["Paused while Blizzard restricts addons. Back when it ends."] =
    "En pausa mientras Blizzard restringe los accesorios. Vuelve cuando termine.",
  ["Show icon"] = "Mostrar ícono",
  ["Show notes in player tooltips"] = "Mostrar notas en las descripciones emergentes de jugadores",
  ["Skip"] = "Omitir",
  ["Their rating now shows next to their name in chat. Hover the name to read your note. All notes: /charactercodex. Settings: Options > AddOns > Player Codex."] =
    "Su valoración aparece ahora junto a su nombre en el chat. Pasa el cursor sobre el nombre para leer tu nota. Todas las notas: /charactercodex. Configuración: Opciones > Accesorios > Player Codex.",
  ["To import from other addons, they need to be active in the game during the import."] =
    "Para importar de otros accesorios, deben estar activos en el juego durante la importación.",
  ["It works in the Group Finder, /who, Recent Allies and your guild list too, and in every right-click menu. In PvP matches and while Blizzard restricts addons, ratings pause and come back when it ends."] =
    "También funciona en el buscador de grupos, /who, Aliados recientes y la lista de tu hermandad, y en cualquier menú del clic derecho. En las partidas JcJ y mientras Blizzard restringe los accesorios, las valoraciones se pausan y vuelven al terminar.",
  ["In PvP matches and while Blizzard restricts addons, ratings in chat and in the lists pause and come back when it ends. Your notes stay, and Codex Note still works."] =
    "En las partidas JcJ y mientras Blizzard restringe los accesorios, las valoraciones del chat y de las listas se pausan y vuelven al terminar. Tus notas se conservan y Nota del códice sigue funcionando.",
  -- TASK-043: 1.0.0's fifth news item (its title reuses "Import from other addons")
  ["iWillRemember, Global Ignore List, Blacklist Warden and Personal Player Notes: Options > AddOns > Player Codex > Import from."] =
    "iWillRemember, Global Ignore List, Blacklist Warden y Personal Player Notes: Opciones > Accesorios > Player Codex > Importar de.",
  ["boss encounter"] = "encuentro contra un jefe",
})
