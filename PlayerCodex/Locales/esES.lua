local _, ns = ...
if not (ns.Locale and ns.Locale.code == "es") then return end

-- Spanish (es): one table for esES and esMX, registered under the shared code "es".
-- Terms follow Blizzard's Spanish client (docs/localization/glossary.md); esMX.lua overrides
-- the entries where the Mexican client's own term differs. Plural keys: { one = 1;
-- other = 0, 2, 3, ... }. Form of address: "tú"; questions open with "¿".
ns.Locale.register("es", {
  ["%d %s %d@@a date: day, short month name and year"] = "%d %s %d",
  ["%d %s@@a date: day and short month name"] = "%d %s",
  ["%d days ago"] = { one = "hace %d día", other = "hace %d días" },
  ["%d duplicates will be skipped."] = { one = "Se omitirá %d duplicado.", other = "Se omitirán %d duplicados." },
  ["%d from other players will be skipped."] = {
    one = "Se omitirá %d nota de otro jugador.",
    other = "Se omitirán %d notas de otros jugadores.",
  },
  ["%d ignored players without a note will be skipped."] = {
    one = "Se omitirá %d jugador ignorado sin nota.",
    other = "Se omitirán %d jugadores ignorados sin nota.",
  },
  ["%d notes"] = { one = "%d nota", other = "%d notas" },
  ["%d notes found in %s"] = { one = "%d nota encontrada en %s", other = "%d notas encontradas en %s" },
  ["%d unreadable entries will be skipped."] = {
    one = "Se omitirá %d entrada ilegible.",
    other = "Se omitirán %d entradas ilegibles.",
  },
  ["%d weeks ago"] = { one = "hace %d semana", other = "hace %d semanas" },
  ["%d will be imported."] = { one = "Se importará %d nota.", other = "Se importarán %d notas." },
  -- 1.3.0 (TASK-053): the conflict rule and its pages
  ["%d you rate better: you choose."] = { one = "%d que valoras mejor: tú eliges.", other = "%d que valoras mejor: tú eliges." },
  ["You:"] = "Tú:",
  ["%s:"] = "%s:",
  ["Keep mine"] = "Mantener la mía",
  ["Take theirs"] = "Tomar la suya",
  ["Rating"] = "Valoración",
  ["Skip all"] = "Saltar todos",
  -- 1.3.0 (TASK-053): the sender's share line
  ["%s declined."] = "%s ha rechazado la oferta.",
  ["No answer from %s."] = "Sin respuesta de %s.",
  ["No answer from your party."] = "Sin respuesta de tu grupo.",
  ["Offered to %s."] = "Ofrecido a %s.",
  ["Offered to your party."] = "Ofrecido a tu grupo.",
  ["Shared with %s."] = "Compartido con %s.",
  ["Sharing stopped: %s is offline."] = "Se dejó de compartir: %s se ha desconectado.",
  ["Sharing with %s: %d / %d"] = "Compartiendo con %s: %d / %d",
  -- 1.3.0 (TASK-053): the toggle and the news
  ["Accept shared notes"] =
    "Aceptar notas compartidas",
  ["Share your notes with other players"] =
    "Comparte tus notas con otros jugadores",
  ["Open the list of your notes and click Share… to send the notes it shows to your party or to one player. They get an offer and decide whether to take your notes. If you rate a player worse than they do, they are asked which rating to keep."] =
    "Abre la lista de tus notas y haz clic en Compartir… para enviar las notas que muestra a tu grupo o a un jugador. Reciben una oferta y deciden si aceptan tus notas. Si valoras a un jugador peor que ellos, se les pregunta qué valoración conservar.",
  ["Imports ask before changing a rating"] =
    "Las importaciones preguntan antes de cambiar una valoración",
  ["When an import would give a player a worse rating than yours, Player Codex now asks you first, one player at a time. You decide whether to keep your rating or take the new one. If the import rates a player the same as you or better, your note stays as it is."] =
    "Cuando una importación daría a un jugador una valoración peor que la tuya, Player Codex ahora te pregunta antes, de jugador en jugador. Tú decides si conservas tu valoración o tomas la nueva. Si la importación valora a un jugador igual que tú o mejor, tu nota se queda como está.",
  -- 1.3.1 (TASK-054): the news
  ["Check notes before you import them"] =
    "Revisa las notas antes de importarlas",
  ["When you import notes from another addon, or someone shares their notes with you, Player Codex now shows you a list first: every player, their rating and the start of their note. Look it over, then click Import to save them, or Cancel if you don't want them. Nothing is saved until you click Import."] =
    "Cuando importas notas de otro addon, o alguien comparte sus notas contigo, Player Codex ahora te muestra primero una lista: cada jugador, su valoración y el comienzo de su nota. Revísala y luego haz clic en Importar para guardarlas, o en Cancelar si no las quieres. No se guarda nada hasta que haces clic en Importar.",
  ["No questions about players you already rated"] =
    "Sin preguntas sobre jugadores que ya valoraste",
  ["When someone leaves your party, Player Codex asks in chat if you want to rate them. It now skips players you already have a note on, so you only get asked about people who are new to you."] =
    "Cuando alguien deja tu grupo, Player Codex te pregunta en el chat si quieres valorarlo. Ahora se salta a los jugadores de los que ya tienes una nota, así que solo te pregunta por gente nueva para ti.",
  -- 1.3.2 (TASK-055): its news
  ["Clearer update notes"] =
    "Notas de actualización más claras",
  ["This window now explains each change in full: what is new, where to find it and how it helps you. Below you'll find the last two updates again, explained in more detail."] =
    "Esta ventana ahora explica cada cambio con detalle: qué hay de nuevo, dónde encontrarlo y cómo te ayuda. Más abajo verás de nuevo las dos últimas actualizaciones, explicadas con más detalle.",
  -- 1.3.3 (TASK-056): its news
  ["One-click notes and a right-click menu"] =
    "Tus notas en un clic, y un menú",
  ["Clicking the Player Codex button on your minimap now opens the list of all your notes. Right-click it for a small menu where you can open the settings, start the tour, see what's new or hide the button. Player Codex in the game's addon menu, at the top right of your minimap, works the same way, so you can bring the button back from there."] =
    "Al hacer clic en el botón de Player Codex de tu minimapa ahora se abre la lista de todas tus notas. Haz clic derecho para abrir un pequeño menú donde puedes abrir la configuración, empezar el recorrido, ver las novedades u ocultar el botón. Player Codex en el menú de addons del juego, arriba a la derecha de tu minimapa, funciona igual, así que puedes recuperar el botón desde allí.",
  -- 1.3.1 (TASK-054): the party you leave, its line, card heading and news
  ["You left your party. Do you want to rate them?"] =
    "Has dejado tu grupo. ¿Quieres valorar a sus jugadores?",
  ["Rate the players from your party?"] =
    "¿Valorar a los jugadores de tu grupo?",
  ["Rate the player from your party?"] = "¿Valorar al jugador de tu grupo?",
  ["Rate the player who left your group?"] = "¿Valorar al jugador que ha dejado tu grupo?",
  ["Player Codex no longer keeps this party: it keeps your last %d."] =
    "Player Codex ya no guarda este grupo: guarda tus últimos %d.",
  ["Rate your whole party at once"] =
    "Valora a todo tu grupo de una vez",
  ["When you leave a party, you now get one message in chat instead of one per player. Click [Rate] in it and a window opens with everyone from that party. Pick a rating for each player and click Save. Players you rated before show their current rating, so you can change it."] =
    "Cuando dejas un grupo, ahora recibes un solo mensaje en el chat en lugar de uno por jugador. Haz clic en [Valorar] en él y se abre una ventana con todos los de ese grupo. Elige una valoración para cada jugador y haz clic en Guardar. Los jugadores que ya valoraste muestran su valoración actual, así que puedes cambiarla.",
  -- 1.3.0 (TASK-053): Share..., its popups and the received lists
  ["Share…"] = "Compartir…",
  ["Share"] = "Compartir",
  ["Party"] = "Grupo",
  ["A player…"] = "Un jugador…",
  ["Not in a party."] = "No estás en un grupo.",
  ["No notes to share."] = "No hay notas que compartir.",
  ["Only the first 500 are shared."] = "Solo se comparten las 500 primeras.",
  ["All notes"] = "Todas las notas",
  ["Delete these"] = "Borrar estas",
  ["View"] = "Ver",
  ["Decline"] = "Rechazar",
  ["Receiving notes from %s…"] = "Recibiendo notas de %s…",
  ["%s stopped sharing."] = "%s ha dejado de compartir.",
  ["Found %d notes from %s."] = { one = "%d nota encontrada de %s.", other = "%d notas encontradas de %s." },
  ["Share %d notes with which player?"] = { one = "¿Con qué jugador quieres compartir %d nota?", other = "¿Con qué jugador quieres compartir %d notas?" },
  ["%s shares %d notes with you."] = { one = "%s comparte %d nota contigo.", other = "%s comparte %d notas contigo." },
  ["Delete the %d notes you received from %s on %s?"] = { one = "¿Borrar la %1$d nota que recibiste de %2$s el %3$s?", other = "¿Borrar las %1$d notas que recibiste de %2$s el %3$s?" },
  ["Share %d notes with:"] = { one = "Compartir %d nota con:", other = "Compartir %d notas con:" },
  ["%s, %s: %d notes"] = { one = "%s, %s: %d nota", other = "%s, %s: %d notas" },
  ["%d you already have will be skipped."] = {
    one = "Se omitirá %d nota que ya tienes.",
    other = "Se omitirán %d notas que ya tienes.",
  },
  ["%dd ago"] = { one = "hace %d d", other = "hace %d d" },
  ["%dw ago"] = { one = "hace %d sem.", other = "hace %d sem." },
  ["%s %s: open a bug report to copy"] = "%s %s: abre un informe de errores para copiar",
  ["%s %s: show the tour again"] = "%s %s: muestra el recorrido de nuevo",
  ["%s <name>: open your note on that character"] = "%s <nombre>: abre tu nota sobre ese personaje",
  ["%s adapter off: %s is missing"] = "Adaptador de %s desactivado: falta %s",
  ["%s isn't available on this version of the game."] = "%s no está disponible en esta versión del juego.",
  ["%s isn't loaded. Enable it in the AddOns list, type /reload, then import."] =
    "%s no está cargado. Actívalo en la lista de addons, escribe /reload y luego importa.",
  ["%s: open your codex"] = "%s: abre tu códice",
  ["%s:@@a slash reply's prefix: the addon name, then a colon"] = "%s:",
  ["(no surname)"] = "(sin apellido)",
  ["(unreadable)"] = "(ilegible)",
  ["Active"] = "Activo",
  ["Adapters: %s"] = "Adaptadores: %s",
  ["Added %s"] = "Añadida: %s",
  ["Apr@@short month name"] = "abr",
  ["At least one of icon or word stays on."] = "El icono o la palabra siempre se muestra.",
  ["Aug@@short month name"] = "ago",
  ["Bad@@rating word"] = "Malo",
  ["Cancel"] = "Cancelar",
  ["Chat locked (cached): %s"] = "Chat bloqueado (en caché): %s",
  ["Chat ratings paused: %s. Back when it ends."] = "Valoraciones del chat en pausa: %s. Vuelven cuando termine.",
  ["Chattynator is loaded without its hyperlink frame: no note on hover there"] =
    "Chattynator está cargado sin su marco de hipervínculos: ahí no aparece la nota al pasar el cursor",
  ["Client: %s (build %s, interface %s)"] = "Cliente: %s (compilación %s, interfaz %s)",
  ["Guild notes about your own characters"] = "Notas de hermandad sobre tus propios personajes",
  ["Player Codex now asks the game which members of your guild are your own characters. A guildmate's note about one of them is no longer kept on your other characters, and one kept before is removed."] =
    "Player Codex ahora pregunta al juego qué miembros de tu hermandad son tus propios personajes. La nota de un compañero de hermandad sobre uno de ellos ya no se guarda en tus otros personajes, y la que ya se había guardado se elimina.",
  ["No rating request after a layer swap"] = "Sin petición de valoración tras un cambio de capa",
  ["When you remove a player from your party in the open world, for example after a layer swap, Player Codex now asks you to rate them only if they were in your party for 5 minutes. In a dungeon, removing a player still asks at once. Players still in your party are also no longer taken for gone when the game briefly cannot show their names."] =
    "Cuando expulsas a un jugador de tu grupo en el mundo abierto, por ejemplo tras un cambio de capa, Player Codex ahora solo te pregunta si quieres valorarlo si estuvo 5 minutos en tu grupo. En una mazmorra, expulsar a un jugador sigue preguntando al momento. Además, los jugadores que siguen en tu grupo ya no se dan por idos cuando el juego no puede mostrar sus nombres por un momento.",
  ["Report a bug in one click"] = "Informa de un error con un clic",
  ["Something not working? Click Report a bug… in the settings or in the minimap button's menu. The report is already selected: copy it with Ctrl+C and post it on Player Codex's CurseForge page."] =
    "¿Algo no funciona? Haz clic en Informar de un error… en la configuración o en el menú del botón del minimapa. El informe ya está seleccionado: cópialo con Ctrl+C y publícalo en la página de Player Codex en CurseForge.",
  ["Guild notes in the note window"] = "Notas de hermandad en la ventana de nota",
  ["When your guildmates wrote about a player, the note window now has two tabs: My note and Guild notes. Guild notes shows each of their notes in full, and History… shows every change."] =
    "Cuando tus compañeros de hermandad han escrito sobre un jugador, la ventana de nota tiene ahora dos pestañas: Mi nota y Notas de hermandad. Notas de hermandad muestra cada una de sus notas completa, e Historial… muestra cada cambio.",
  ["[Rate] always opens the rating window"] = "[Valorar] siempre abre la ventana de valoración",
  ["Clicking [Rate] in chat now always opens the window with the players to rate, also when there is only one. Player Codex also remembers your last 20 parties, so an older [Rate] still works."] =
    "Hacer clic en [Valorar] en el chat ahora siempre abre la ventana con los jugadores que valorar, también cuando solo hay uno. Player Codex además recuerda tus últimos 20 grupos, así que un [Valorar] más antiguo sigue funcionando.",
  ["My note"] = "Mi nota",
  ["Guild notes (%d)"] = "Notas de hermandad (%d)",
  ["History…"] = "Historial…",
  ["Close"] = "Cerrar",
  ["Give this to the developer"] = "Envía esto al desarrollador",
  ["Copy it with Ctrl+C (Cmd+C on a Mac) and post it on Player Codex's CurseForge page, with what you were doing."] =
    "Cópialo con Ctrl+C (Cmd+C en un Mac) y publícalo en la página de Player Codex en CurseForge, junto con lo que estabas haciendo.",
  ["Report a bug"] = "Informar de un error",
  ["Report a bug…"] = "Informar de un error…",
  ["Version: %s"] = "Versión: %s",
  ["Codex Note"] = "Nota del códice",
  ["Commands:"] = "Comandos:",
  ["Copy notes and ratings from another notes addon. A player you already have in Player Codex keeps your note, unless the addon rates them worse: then it asks you."] =
    "Copia notas y valoraciones de otro addon de notas. Un jugador que ya tienes en Player Codex conserva tu nota, salvo que el addon lo valore peor: entonces te pregunta.",
  ["Dec@@short month name"] = "dic",
  ["Delete"] = "Eliminar",
  ["Delete note"] = "Eliminar nota",
  ["Delete your note on %s?"] = "¿Eliminar tu nota sobre %s?",
  ["Discard"] = "Descartar",
  ["Discard your unsaved changes to %s?"] = "¿Descartar tus cambios sin guardar de %s?",
  ["Don't get fooled twice."] = "Que no te engañen dos veces.",
  ["Edit Codex Note"] = "Editar nota del códice",
  ["Feb@@short month name"] = "feb",
  ["Found %d notes in %s."] = { one = "Se encontró %d nota en %s.", other = "Se encontraron %d notas en %s." },
  ["Full name unavailable here. Player Codex needs the full first and last name."] =
    "Nombre completo no disponible aquí. Player Codex necesita el nombre y el apellido.",
  ["Good / Neutral / Bad"] = "Bueno / Neutral / Malo",
  ["Good@@rating word"] = "Bueno",
  ["Hidden names"] = "Nombres ocultos",
  ["How ratings look"] = "Aspecto de las valoraciones",
  ["Import"] = "Importar",
  ["Import from"] = "Importar de",
  ["Import from %s"] = "Importar de %s",
  ["Import from other addons"] = "Importar de otros addons",
  ["Bring your notes from other addons"] =
    "Trae tus notas de otros addons",
  ["Imported %d notes."] = { one = "%d nota importada.", other = "%d notas importadas." },
  ["Jan@@short month name"] = "ene",
  ["Jul@@short month name"] = "jul",
  ["Jun@@short month name"] = "jun",
  ["Keep editing"] = "Seguir editando",
  ["Level %d"] = "Nivel %d",
  ["Mar@@short month name"] = "mar",
  ["May@@short month name"] = "may",
  ["My own words"] = "Mis propias palabras",
  ["Mythic+ dungeon"] = "mazmorra mítica+",
  ["Negative"] = "Negativo",
  ["Neutral"] = "Neutral",
  ["Neutral@@rating word"] = "Neutral",
  ["Next"] = "Siguiente",
  ["Next time they whisper you “inv”, you'll already know."] =
    "La próxima vez que te susurren «inv», ya lo sabrás.",
  ["No notes match your search."] = "Ninguna nota coincide con tu búsqueda.",
  ["Not available during this match. The player's name is hidden by Blizzard until the match ends."] =
    "No disponible durante esta partida. Blizzard oculta el nombre del jugador hasta que termine la partida.",
  ["Note"] = "Nota",
  ["Notes:"] = "Observaciones:",
  ["Nothing new to import."] = "Nada nuevo que importar.",
  ["Nothing new to import. All %d notes are already in your codex."] = {
    one = "Nada nuevo que importar. %d nota ya está en tu códice.",
    other = "Nada nuevo que importar. Las %d notas ya están en tu códice.",
  },
  ["Nov@@short month name"] = "nov",
  ["Oct@@short month name"] = "oct",
  ["Okay"] = "Aceptar",
  ["Options"] = "Opciones",
  ["Paused during combat. Back when it ends."] = "En pausa durante el combate. Vuelve cuando termine.",
  ["Paused while Blizzard restricts addons."] = "En pausa mientras Blizzard restringe los addons.",
  ["Paused while Blizzard restricts addons. Back when it ends."] =
    "En pausa mientras Blizzard restringe los addons. Vuelve cuando termine.",
  ["Paused: %s"] = "En pausa: %s",
  ["Player Codex"] = "Player Codex",
  ["Player Codex debug"] = "Player Codex – depuración",
  ["Positive"] = "Positivo",
  ["PvP match"] = "partida JcJ",
  ["Recent errors: %s"] = "Errores recientes: %s",
  ["Restrictions: %s"] = "Restricciones: %s",
  ["Right-click any player, on their portrait or their name in chat, and choose %s."] =
    "Haz clic derecho en un jugador, en su retrato o en su nombre en el chat, y elige %s.",
  ["Save"] = "Guardar",
  ["Saved notes come from another client (%s); kept as they are"] =
    "Las notas guardadas proceden de otro cliente (%s); se conservan tal cual",
  ["Search notes"] = "Buscar notas",
  ["Secret restrictions: %s"] = "Restricciones secretas: %s",
  ["Sep@@short month name"] = "sept",
  ["Show icon"] = "Mostrar icono",
  ["Show notes in player tooltips"] = "Mostrar notas en las descripciones de jugadores",
  ["Show notes in the Group Finder"] = "Mostrar notas en el buscador de grupos",
  ["Show ratings in chat"] = "Mostrar valoraciones en el chat",
  ["Show ratings in player lists"] = "Mostrar valoraciones en las listas de jugadores",
  ["Show the minimap button"] = "Mostrar el botón del minimapa",
  ["Click: all notes"] = "Clic: todas las notas",
  ["Right-click: menu"] = "Clic derecho: menú",
  ["Drag: move"] = "Arrastrar: mover",
  -- 1.3.3 (TASK-056): the minimap button's menu
  ["What's new"] = "Novedades",
  ["Hide the minimap button"] = "Ocultar el botón del minimapa",
  -- 1.5.0 (TASK-058): guild sync
  ["Share notes with your guild automatically"] =
    "Comparte notas con tu hermandad automáticamente",
  ["Turn on Guild sync in the settings, then tick Share with guild on a note. Guildmates who use Player Codex see it beside their own notes, and you see theirs. It keeps itself up to date: nobody has to send anything."] =
    "Activa la sincronización de hermandad en la configuración y marca «Compartir con la hermandad» en una nota. Tus compañeros que usan Player Codex la ven junto a sus propias notas, y tú ves las suyas. Se mantiene al día solo: nadie tiene que enviar nada.",
  ["Guild notes, their history, and Ignore"] =
    "Notas de hermandad, su historial e Ignorar",
  ["Your list of notes now has tabs: My notes, Guild notes and Received. Click a player in Guild notes to see every change, who wrote it and who brought it to you. If something looks wrong, ignore that change or that guildmate, and undo it later in the settings."] =
    "Tu lista de notas ahora tiene pestañas: Mis notas, Notas de hermandad y Recibidas. Haz clic en un jugador de Notas de hermandad para ver cada cambio, quién lo escribió y quién te lo trajo. Si algo parece mal, ignora ese cambio o a ese compañero, y deshazlo luego en la configuración.",
  ["The command is now /playercodex"] =
    "El comando ahora es /playercodex",
  ["Type /playercodex to open your notes. The old /charactercodex still works."] =
    "Escribe /playercodex para abrir tus notas. El antiguo /charactercodex sigue funcionando.",
  ["%s on %s: %s"] =
    "%s sobre %s: %s",
  ["Guild notes come from your guildmates; Player Codex cannot prove who wrote them."] =
    "Las notas de hermandad vienen de tus compañeros; Player Codex no puede demostrar quién las escribió.",
  ["Guild sync"] =
    "Sincronización de hermandad",
  ["Ignored changes"] =
    "Cambios ignorados",
  ["Ignored guildmates"] =
    "Compañeros ignorados",
  ["No changes ignored"] =
    "Ningún cambio ignorado",
  ["No one ignored"] =
    "Nadie ignorado",
  ["Shares the notes you mark Share with guild with guildmates who use Player Codex, and shows theirs."] =
    "Comparte las notas que marques con «Compartir con la hermandad» con los compañeros que usan Player Codex, y muestra las suyas.",
  ["Stop ignoring"] =
    "Dejar de ignorar",
  ["You are not in a guild."] =
    "No estás en una hermandad.",
  ["Ignore"] =
    "Ignorar",
  ["Ignore everything %s writes or brings? You can undo this in Settings."] =
    "¿Ignorar todo lo que %s escriba o traiga? Puedes deshacerlo en la configuración.",
  ["Ignore everything from %s"] =
    "Ignorar todo de %s",
  ["Ignore this change"] =
    "Ignorar este cambio",
  ["Ignored@@history: a change the player chose to ignore"] =
    "Ignorado",
  ["Undo"] =
    "Deshacer",
  ["Write your own note"] =
    "Escribir tu propia nota",
  ["Your guild: %s"] =
    "Tu hermandad: %s",
  ["Your guild: %s (they disagree)"] =
    "Tu hermandad: %s (no coinciden)",
  ["Your note"] =
    "Tu nota",
  ["changed the note@@history"] =
    "cambió la nota",
  ["changed the rating@@history"] =
    "cambió la valoración",
  ["new note@@history: a guildmate wrote a note"] =
    "nota nueva",
  ["removed the note@@history"] =
    "quitó la nota",
  ["· brought by %s"] =
    "· traída por %s",
  ["%d from your guild"] =
    { one = "%d de tu hermandad", other = "%d de tu hermandad" },
  ["%s, %s"] =
    "%s, %s",
  ["Guild notes"] =
    "Notas de hermandad",
  ["My notes"] =
    "Mis notas",
  ["No guild notes yet."] =
    "Aún no hay notas de hermandad.",
  ["Received@@the list window's tab: notes other players shared with you"] =
    "Recibidas",
  ["Share the %d notes shown with your guild?"] =
    { one = "¿Compartir la %d nota mostrada con tu hermandad?", other = "¿Compartir las %d notas mostradas con tu hermandad?" },
  ["Stop sharing the %d notes shown with your guild?"] =
    { one = "¿Dejar de compartir la %d nota mostrada con tu hermandad?", other = "¿Dejar de compartir las %d notas mostradas con tu hermandad?" },
  ["Share with guild"] =
    "Compartir con la hermandad",
  ["Shared with your guild."] =
    "Compartida con tu hermandad.",
  ["Stop sharing"] =
    "Dejar de compartir",
  ["Stop sharing with your guild"] =
    "Dejar de compartir con tu hermandad",
  ["Your guild@@the Share… menu: mark the notes shown Share with guild"] =
    "Tu hermandad",
  ["Your guild@@tooltip: the header over the notes your guildmates shared"] =
    "Tu hermandad",
  -- 1.4.0 (TASK-057): add a note by typing a name
  ["Open it"] = "Abrirla",
  ["Save anyway"] = "Guardar de todos modos",
  ["Check again"] = "Volver a comprobar",
  ["You already have a note on %s. Open it? What you wrote here is discarded."] =
    "Ya tienes una nota sobre %s. ¿Abrirla? Lo que has escrito aquí se descartará.",
  ["%s is not online right now, or the name is misspelled. Save the note anyway?"] =
    "%s no está conectado ahora mismo, o el nombre está mal escrito. ¿Guardar la nota de todos modos?",
  ["Player Codex couldn't check %s right now. Save the note anyway?"] =
    "Player Codex no ha podido comprobar a %s ahora mismo. ¿Guardar la nota de todos modos?",
  ["Check"] = "Comprobar",
  ["Type the character's full name."] = "Escribe el nombre completo del personaje.",
  ["Your own realm when you leave it out."] = "Si no pones el reino, se usa el tuyo.",
  ["Checking…"] = "Comprobando…",
  ["Not online right now, or the name is misspelled."] =
    "No está conectado ahora mismo, o el nombre está mal escrito.",
  ["No answer from the server. Try again in a moment."] = "El servidor no responde. Inténtalo de nuevo en un momento.",
  ["Use the full name, for example Thrall Doomhammer."] = "Usa el nombre completo, por ejemplo Thrall Doomhammer.",
  ["That is not a character name."] = "Eso no es un nombre de personaje.",
  ["Checking paused: %s. The name is saved as you typed it."] =
    "Comprobación en pausa: %s. El nombre se guarda tal como lo escribiste.",
  ["Checking paused while Blizzard restricts addons. The name is saved as you typed it."] =
    "Comprobación en pausa mientras Blizzard restringe los addons. El nombre se guarda tal como lo escribiste.",
  ["Add note…"] = "Añadir nota…",
  ["Add a note by typing a name"] = "Añade una nota escribiendo un nombre",
  ["Click Add note… in your list of notes and type a character's name. Player Codex checks the name with /who and fills in their class, race, level and guild. If they are not online, you can still save the note."] =
    "Haz clic en Añadir nota… en tu lista de notas y escribe el nombre de un personaje. Player Codex comprueba el nombre con /who y rellena su clase, raza, nivel y hermandad. Si no está conectado, puedes guardar la nota de todos modos.",
  -- 1.1.0 (TASK-047): the practice tour and the minimap button
  ["Write a note"] = "Escribe una nota",
  ["Right-click any player and choose Codex Note. It works on names in chat, on portraits and in player lists. Try it here: click Codex Note."] =
    "Haz clic derecho en cualquier jugador y elige Nota del códice. Funciona en los nombres del chat, en los retratos y en las listas de jugadores. Pruébalo aquí: haz clic en Nota del códice.",
  ["Rate them"] = "Valóralo",
  ["Pick how you rate this player: positive, neutral or negative."] =
    "Elige cómo valoras a este jugador: positivo, neutral o negativo.",
  ["Add your note"] = "Añade tu nota",
  ["Write what you want to remember about them."] = "Escribe lo que quieras recordar de él.",
  ["Save it"] = "Guárdala",
  ["Click Save to keep the note. This one is practice, so nothing is kept."] =
    "Haz clic en Guardar para conservar la nota. Esto es una práctica, así que no se guarda nada.",
  ["See it later"] = "Reconócelo después",
  ["Your rating shows next to their name in chat, in tooltips, in the Group Finder and in player lists. Hover the name to read your note. In PvP matches, ratings pause until the match ends."] =
    "Tu valoración aparece junto a su nombre en el chat, en las descripciones, en el Buscador de grupos y en las listas de jugadores. Pasa el cursor sobre el nombre para leer tu nota. En las partidas JcJ, las valoraciones se pausan hasta que termina la partida.",
  ["Minimap button"] = "Botón del minimapa",
  ["A minimap button"] =
    "Un botón en el minimapa",
  ["Click it to see all your notes. Right-click it for a menu with the settings, the tour and what's new. Drag it to move it."] =
    "Haz clic para ver todas tus notas. Haz clic derecho para abrir un menú con la configuración, el recorrido y las novedades. Arrástralo para moverlo.",
  ["All your notes"] = "Todas tus notas",
  ["Every note in one place. Search by name and filter by rating. Type /playercodex to open it any time."] =
    "Todas las notas en un solo lugar. Busca por nombre y filtra por valoración. Escribe /playercodex para abrirlas cuando quieras.",
  ["Settings"] = "Configuración",
  ["Choose how ratings look, show or hide the minimap button, and import notes from other addons. Find this page under Options > AddOns > Player Codex."] =
    "Elige cómo se ven las valoraciones, muestra u oculta el botón del minimapa e importa notas de otros addons. Encontrarás esta página en Opciones > Addons > Player Codex.",
  ["Close your note window to continue."] = "Cierra tu ventana de nota para continuar.",
  ["Step %d of %d"] = "Paso %d de %d",
  ["Back"] = "Atrás",
  ["Done"] = "Listo",
  ["Not now"] = "Ahora no",
  ["Whisper"] = "Susurrar",
  ["Invite"] = "Invitar",
  ["A clearer, step-by-step tour"] =
    "Un recorrido más claro, paso a paso",
  ["The tour now walks you through Player Codex one step at a time, with Back and Next buttons. It opens each window for you, so you can see everything without another player around. Start it with Show the tour below, or from the settings."] =
    "El recorrido ahora te guía por Player Codex paso a paso, con los botones Atrás y Siguiente. Abre cada ventana por ti, así puedes verlo todo sin tener a otro jugador cerca. Empiézalo con Mostrar el recorrido aquí abajo, o desde la configuración.",
  ["A Player Codex button now sits on the edge of your minimap. Click it to see all your notes, or right-click it for a menu with the settings and more. You can drag it around the minimap, or hide it in the settings."] =
    "Ahora hay un botón de Player Codex en el borde de tu minimapa. Haz clic en él para ver todas tus notas, o clic derecho para abrir un menú con la configuración y más. Puedes arrastrarlo alrededor del minimapa u ocultarlo en la configuración.",
  ["Save is now on the right"] =
    "Guardar está ahora a la derecha",
  ["In the note window, Save is now the button on the far right, with Cancel to its left. Cancel closes the window without saving anything."] =
    "En la ventana de nota, Guardar es ahora el botón de la derecha del todo, con Cancelar a su izquierda. Cancelar cierra la ventana sin guardar nada.",
  ["Player Codex in the addon menu"] =
    "Player Codex en el menú de addons",
  ["Player Codex now also appears in the game's addon menu, behind the small button with a number at the top right of your minimap. If an addon of yours gathers minimap buttons into one bar, the Player Codex button now joins that bar too."] =
    "Player Codex ahora también aparece en el menú de addons del juego, detrás del pequeño botón con un número arriba a la derecha de tu minimapa. Si uno de tus addons reúne los botones del minimapa en una barra, el botón de Player Codex ahora también se une a ella.",
  ["No more lost notes"] =
    "Se acabaron las notas perdidas",
  ["If you close a note with changes you haven't saved, Player Codex now asks first. Choose Discard to close without saving, or Keep editing to go back to your note. A click on Cancel by mistake no longer loses what you wrote."] =
    "Si cierras una nota con cambios que no has guardado, Player Codex ahora te pregunta antes. Elige Descartar para cerrar sin guardar, o Seguir editando para volver a tu nota. Un clic sin querer en Cancelar ya no te hace perder lo que escribiste.",
  -- 1.2.0 (TASK-051): its news
  ["Rate the players you grouped with"] =
    "Valora a los jugadores de tu grupo",
  ["When someone leaves your party after you've played together for 5 minutes, or you remove them, Player Codex asks in chat if you want to rate them. Click [Rate] in that message to give them a rating. Nothing pops up on its own, and you can turn this off in the settings."] =
    "Cuando alguien deja tu grupo después de jugar juntos 5 minutos, o lo expulsas, Player Codex te pregunta en el chat si quieres valorarlo. Haz clic en [Valorar] en ese mensaje para darle una valoración. Nada se abre solo, y puedes desactivarlo en la configuración.",
  -- 1.2.1 (TASK-052): its news
  ["Rating made simpler"] =
    "Valorar es más fácil",
  ["Clicking [Rate] for one player now opens the note window, where you pick a rating and can write a note. When several players left, a window lists all of them: pick a rating for each, then click Save."] =
    "Al hacer clic en [Valorar] para un solo jugador ahora se abre la ventana de nota, donde eliges una valoración y puedes escribir una nota. Cuando se han ido varios jugadores, una ventana los muestra a todos: elige una valoración para cada uno y luego haz clic en Guardar.",
  -- 1.2.0 (TASK-051): the rate line in chat
  ["%s left your party. Do you want to rate them?"] =
    "%s ha dejado tu grupo. ¿Quieres valorar a este personaje?",
  ["Rate"] = "Valorar",
  -- the rate card
  ["Rate the players who left your group?"] =
    "¿Valorar a los jugadores que han dejado tu grupo?",
  -- the rate line's setting
  ["Ask to rate players who leave your group"] = "Ofrecer valorar a los jugadores que dejan tu grupo",
  ["Show the tour"] = "Mostrar el recorrido",
  ["Show word"] = "Mostrar palabra",
  ["Skipped %d."] = { one = "%d omitida.", other = "%d omitidas." },
  ["Standing"] = "Valoración",
  ["Start tour"] = "Empezar el recorrido",
  ["Status"] = "Estado",
  ["Stayed after the dungeon to help finish my quest."] =
    "Se quedó después de la mazmorra para ayudarme a terminar mi misión.",
  ["To import from other addons, they need to be active in the game during the import."] =
    "Para importar de otros addons, deben estar activos en el juego durante la importación.",
  ["Took the caster ring as a rogue. Never group again."] =
    "Se llevó el anillo de lanzador de hechizos siendo pícaro. Nunca más en grupo.",
  ["Turn on Show word to choose the words."] = "Activa «Mostrar palabra» para elegir las palabras.",
  ["Turn on a status filter to see notes."] = "Activa un filtro de estado para ver notas.",
  ["Use the full name, for example /playercodex Thrall Doomhammer."] =
    "Usa el nombre completo, por ejemplo /playercodex Thrall Doomhammer.",
  ["What should you remember about them?"] = "¿Qué quieres recordar de este jugador?",
  ["%s %s: show what's new"] = "%s %s: muestra las novedades",
  ["A short tour of Player Codex"] =
    "Un recorrido breve por Player Codex",
  ["Your ratings in the Group Finder"] =
    "Tus valoraciones en el buscador de grupos",
  ["Ratings pause during PvP"] =
    "Las valoraciones se pausan en JcJ",
  ["In PvP matches, and whenever Blizzard restricts addons, ratings in chat and in player lists pause. They come back as soon as it ends. Your notes are never lost, and Codex Note keeps working the whole time."] =
    "En las partidas JcJ, y siempre que Blizzard restringe los addons, las valoraciones del chat y de las listas de jugadores se pausan. Vuelven en cuanto termina. Tus notas nunca se pierden, y Nota del códice sigue funcionando todo el tiempo.",
  -- TASK-043: 1.0.0's fifth news item (its title reuses "Import from other addons")
  ["Used iWillRemember, Global Ignore List, Blacklist Warden or Personal Player Notes before? You can copy their notes into Player Codex. Go to Options > AddOns > Player Codex and pick the addon under Import from."] =
    "¿Usabas iWillRemember, Global Ignore List, Blacklist Warden o Personal Player Notes? Puedes copiar sus notas en Player Codex. Ve a Opciones > Addons > Player Codex y elige el addon en Importar de.",
  ["Paused in battlegrounds and arenas. Back when you leave."] =
    "En pausa en campos de batalla y en la arena. Vuelve al salir.",
  ["New to Player Codex, or want a refresher? The tour shows you around in a few steps. Start it any time by typing /playercodex tour, or with Show the tour in the Player Codex settings."] =
    "¿Eres nuevo en Player Codex o quieres repasar? El recorrido te lo enseña todo en unos pocos pasos. Empiézalo cuando quieras escribiendo /playercodex tour, o con Mostrar el recorrido en la configuración de Player Codex.",
  ["Your ratings in player lists"] =
    "Tus valoraciones en las listas de jugadores",
  ["Your ratings now also show in the /who list, in Recent Allies and in your guild's member list. Hover a name in any of them to read your note about that player."] =
    "Tus valoraciones ahora aparecen también en la lista de /who, en Aliados recientes y en la lista de miembros de tu hermandad. Pasa el cursor sobre un nombre en cualquiera de ellas para leer tu nota sobre ese jugador.",
  ["Version %s"] = "Versión %s",
  ["What's new in Player Codex"] = "Novedades de Player Codex",
  ["When you look for a group, or players sign up to yours, your rating now shows next to the names of players you have a note on. Hover a name to read your note. To write a note, right-click a group or an applicant and choose Codex Note."] =
    "Cuando buscas un grupo, o hay jugadores que se apuntan al tuyo, tu valoración aparece ahora junto al nombre de los jugadores de los que tienes una nota. Pasa el cursor sobre un nombre para leer tu nota. Para escribir una nota, haz clic derecho en un grupo o en un solicitante y elige Nota del códice.",
  ["Your codex is empty"] = "Tu códice está vacío",
  ["and %d more"] = { one = "y %d más", other = "y %d más" },
  ["boss encounter"] = "encuentro con jefe",
  ["chat lockdown"] = "bloqueo del chat",
  ["edited %s"] = "editada: %s",
  ["edited %s@@chat hover: when the note was last changed (today, 3 days ago, 21 Nov)"] = "editada: %s",
  ["leader"] = "líder",
  ["no"] = "no",
  ["none"] = "ninguno",
  ["off"] = "inactiva",
  ["on"] = "activa",
  ["restricted area"] = "zona restringida",
  ["today"] = "hoy",
  ["unknown"] = "desconocido",
  ["yes"] = "sí",
})
