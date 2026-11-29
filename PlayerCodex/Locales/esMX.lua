local _, ns = ...
if not (ns.Locale and ns.Locale.client == "esMX") then return end

-- Spanish (Mexico) (esMX): only overrides of the shared Spanish table (esES.lua), where the
-- esMX client's own term differs (docs/localization/glossary.md): ADDONS "Accesorios",
-- GUILD_CHALLENGE_TYPE5 "calabozo mítico+", "ícono", "agregar", "reporte",
-- TARGET_TOOLTIP_OPTION "descripciones emergentes", "encuentro contra un jefe".
-- Gated on the client code: esES.lua registers the shared table under "es" first.
ns.Locale.register("esMX", {
  ["%s %s: print the addon's state for a bug report"] =
    "%s %s: muestra el estado del accesorio para un reporte de errores",
  ["Added %s"] = "Agregada: %s",
  ["Character Notes isn't loaded. Enable it in the AddOns list, type /reload, then import."] =
    "Character Notes no está cargado. Actívalo en Accesorios, escribe /reload y luego importa.",
  ["Chat icons paused: %s. Back when it ends."] = "Íconos del chat en pausa: %s. Vuelven cuando termine.",
  ["Mythic+ dungeon"] = "calabozo mítico+",
  ["Paused while Blizzard restricts addons."] = "En pausa mientras Blizzard restringe los accesorios.",
  ["Paused while Blizzard restricts addons. Back when it ends."] =
    "En pausa mientras Blizzard restringe los accesorios. Vuelve cuando termine.",
  ["Show notes in player tooltips"] = "Mostrar notas en las descripciones emergentes de jugadores",
  ["Show status icons in chat"] = "Mostrar íconos de estado en el chat",
  ["boss encounter"] = "encuentro contra un jefe",
})
