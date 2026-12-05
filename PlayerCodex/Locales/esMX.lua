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
  ["Added %s"] = "Agregada: %s",
  ["At least one of icon or word stays on."] = "El ícono o la palabra siempre se muestra.",
  ["Character Notes isn't loaded. Enable it in the AddOns list, type /reload, then import."] =
    "Character Notes no está cargado. Actívalo en Accesorios, escribe /reload y luego importa.",
  ["Mythic+ dungeon"] = "calabozo mítico+",
  ["Paused while Blizzard restricts addons."] = "En pausa mientras Blizzard restringe los accesorios.",
  ["Paused while Blizzard restricts addons. Back when it ends."] =
    "En pausa mientras Blizzard restringe los accesorios. Vuelve cuando termine.",
  ["Show icon"] = "Mostrar ícono",
  ["Show notes in player tooltips"] = "Mostrar notas en las descripciones emergentes de jugadores",
  ["Skip"] = "Omitir",
  ["Their rating now shows next to their name in chat. Hover the name to read your note. All notes: /charactercodex. Settings: Options → AddOns → Player Codex."] =
    "Su valoración aparece ahora junto a su nombre en el chat. Pasa el cursor sobre el nombre para leer tu nota. Todas las notas: /charactercodex. Configuración: Opciones → Accesorios → Player Codex.",
  ["It works in the Group Finder, /who, Recent Allies and your guild list too, and in every right-click menu. In PvP matches and while Blizzard restricts addons, ratings pause and come back when it ends."] =
    "También funciona en el buscador de grupos, /who, Aliados recientes y la lista de tu hermandad, y en cualquier menú del clic derecho. En las partidas JcJ y mientras Blizzard restringe los accesorios, las valoraciones se pausan y vuelven al terminar.",
  ["In PvP matches and while Blizzard restricts addons, ratings in chat and in the lists pause and come back when it ends. Your notes stay, and Codex Note still works."] =
    "En las partidas JcJ y mientras Blizzard restringe los accesorios, las valoraciones del chat y de las listas se pausan y vuelven al terminar. Tus notas se conservan y Nota del códice sigue funcionando.",
  ["boss encounter"] = "encuentro contra un jefe",
})
