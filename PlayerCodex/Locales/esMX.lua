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
  ["Report a bug"] = "Reportar un error",
  ["Report a bug…"] = "Reportar un error…",
  ["%s %s: open a bug report to copy"] = "%s %s: abre un reporte de errores para copiar",
  ["%s isn't loaded. Enable it in the AddOns list, type /reload, then import."] =
    "%s no está cargado. Actívalo en Accesorios, escribe /reload y luego importa.",
  ["Added %s"] = "Agregada: %s",
  ["At least one of icon or word stays on."] = "El ícono o la palabra siempre se muestra.",
  ["Copy notes and ratings from another notes addon. A player you already have in Player Codex keeps your note, unless the addon rates them worse: then it asks you."] =
    "Copia notas y valoraciones de otro accesorio de notas. Un jugador que ya tienes en Player Codex conserva tu nota, salvo que el accesorio lo valore peor: entonces te pregunta.",
  ["Import from other addons"] = "Importar de otros accesorios",
  ["Mythic+ dungeon"] = "calabozo mítico+",
  ["Paused while Blizzard restricts addons."] = "En pausa mientras Blizzard restringe los accesorios.",
  ["Paused while Blizzard restricts addons. Back when it ends."] =
    "En pausa mientras Blizzard restringe los accesorios. Vuelve cuando termine.",
  ["Show icon"] = "Mostrar ícono",
  ["Show notes in player tooltips"] = "Mostrar notas en las descripciones emergentes de jugadores",
  ["To import from other addons, they need to be active in the game during the import."] =
    "Para importar de otros accesorios, deben estar activos en el juego durante la importación.",
  ["boss encounter"] = "encuentro contra un jefe",
  -- TASK-055 (1.3.2): the rewritten news that name addons
  ["In PvP matches, and whenever Blizzard restricts addons, ratings in chat and in player lists pause. They come back as soon as it ends. Your notes are never lost, and Codex Note keeps working the whole time."] =
    "En las partidas JcJ, y siempre que Blizzard restringe los accesorios, las valoraciones del chat y de las listas de jugadores se pausan. Vuelven en cuanto termina. Tus notas nunca se pierden, y Nota del códice sigue funcionando todo el tiempo.",
  ["Bring your notes from other addons"] =
    "Trae tus notas de otros accesorios",
  ["Used iWillRemember, Global Ignore List, Blacklist Warden or Personal Player Notes before? You can copy their notes into Player Codex. Go to Options > AddOns > Player Codex and pick the addon under Import from."] =
    "¿Usabas iWillRemember, Global Ignore List, Blacklist Warden o Personal Player Notes? Puedes copiar sus notas en Player Codex. Ve a Opciones > Accesorios > Player Codex y elige el accesorio en Importar de.",
  ["Player Codex in the addon menu"] =
    "Player Codex en el menú de accesorios",
  ["Player Codex now also appears in the game's addon menu, behind the small button with a number at the top right of your minimap. If an addon of yours gathers minimap buttons into one bar, the Player Codex button now joins that bar too."] =
    "Player Codex ahora también aparece en el menú de accesorios del juego, detrás del pequeño botón con un número arriba a la derecha de tu minimapa. Si uno de tus accesorios reúne los botones del minimapa en una barra, el botón de Player Codex ahora también se une a ella.",
  ["When you import notes from another addon, or someone shares their notes with you, Player Codex now shows you a list first: every player, their rating and the start of their note. Look it over, then click Import to save them, or Cancel if you don't want them. Nothing is saved until you click Import."] =
    "Cuando importas notas de otro accesorio, o alguien comparte sus notas contigo, Player Codex ahora te muestra primero una lista: cada jugador, su valoración y el comienzo de su nota. Revísala y luego haz clic en Importar para guardarlas, o en Cancelar si no las quieres. No se guarda nada hasta que haces clic en Importar.",
  -- TASK-056 (1.3.3): its news names the addon menu
  ["Clicking the Player Codex button on your minimap now opens the list of all your notes. Right-click it for a small menu where you can open the settings, start the tour, see what's new or hide the button. Player Codex in the game's addon menu, at the top right of your minimap, works the same way, so you can bring the button back from there."] =
    "Al hacer clic en el botón de Player Codex de tu minimapa ahora se abre la lista de todas tus notas. Haz clic derecho para abrir un pequeño menú donde puedes abrir la configuración, empezar el recorrido, ver las novedades u ocultar el botón. Player Codex en el menú de accesorios del juego, arriba a la derecha de tu minimapa, funciona igual, así que puedes recuperar el botón desde allí.",
  -- 1.4.0 (TASK-057): add a note by typing a name
  ["Checking paused while Blizzard restricts addons. The name is saved as you typed it."] =
    "Comprobación en pausa mientras Blizzard restringe los accesorios. El nombre se guarda tal como lo escribiste.",
})
