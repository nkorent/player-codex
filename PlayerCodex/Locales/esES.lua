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
  ["Share your notes"] =
    "Comparte tus notas",
  ["In the list of notes, Share… sends the notes shown to your party or a player. They choose to take them; a player they rate better is theirs to decide."] =
    "En la lista de notas, Compartir… envía las notas mostradas a tu grupo o a un jugador. Ellos eligen si las aceptan; sobre un jugador que valoran mejor deciden ellos.",
  ["Imports ask first"] =
    "Las importaciones preguntan antes",
  ["When an import rates a player worse than you do, it asks you, one player at a time."] =
    "Cuando una importación valora a un jugador peor que tú, te pregunta, de jugador en jugador.",
  -- 1.3.1 (TASK-054): the news
  ["See what comes in"] =
    "Mira lo que llega",
  ["Before an import or a shared list saves anything, a window lists every note it brings, with Cancel and Import."] =
    "Antes de que una importación o una lista compartida guarde nada, una ventana muestra cada nota que trae, con Cancelar e Importar.",
  ["Quiet for rated players"] =
    "Silencio para jugadores valorados",
  ["When a player you already have a note on leaves your party, no line in chat asks to rate them."] =
    "Cuando un jugador del que ya tienes una nota deja tu grupo, ninguna línea del chat te pide valorarlo.",
  -- 1.3.1 (TASK-054): the party you leave, its line, card heading and news
  ["You left your party. Do you want to rate them?"] =
    "Has dejado tu grupo. ¿Quieres valorar a sus jugadores?",
  ["Rate the players from your party?"] =
    "¿Valorar a los jugadores de tu grupo?",
  ["Rate the whole party"] =
    "Valora a todo el grupo",
  ["When you leave a party, one line in chat asks to rate it, and [Rate] opens a card with everyone who was in it."] =
    "Cuando dejas un grupo, una línea del chat te pide valorarlo, y [Valorar] abre una tarjeta con todos los que estaban en él.",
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
  ["%s %s: print the addon's state for a bug report"] =
    "%s %s: muestra el estado del addon para un informe de errores",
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
  ["Click: settings"] = "Clic: configuración",
  ["Right-click: all notes"] = "Clic derecho: todas las notas",
  ["Drag: move"] = "Arrastrar: mover",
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
  ["Click it to open the settings. Right-click it to see all your notes. Drag it to move it."] =
    "Haz clic para abrir la configuración. Haz clic derecho para ver todas tus notas. Arrástralo para moverlo.",
  ["All your notes"] = "Todas tus notas",
  ["Every note in one place. Search by name and filter by rating. Type /charactercodex to open it any time."] =
    "Todas las notas en un solo lugar. Busca por nombre y filtra por valoración. Escribe /charactercodex para abrirlas cuando quieras.",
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
  ["A clearer tour"] = "Un recorrido más claro",
  ["Step by step, with Back and Next. It opens each window for you. Show the tour below, or in Options."] =
    "Paso a paso, con Atrás y Siguiente. Abre cada ventana por ti. Empiézalo abajo o en Opciones.",
  ["Click it for the settings, right-click it for all your notes. You can hide it in Options."] =
    "Haz clic para la configuración y clic derecho para todas tus notas. Puedes ocultarlo en Opciones.",
  ["Save on the right"] = "Guardar, a la derecha",
  ["In the note window, Save is now on the far right and Cancel left of it. Cancel closes without saving."] =
    "En la ventana de nota, Guardar está ahora a la derecha del todo y Cancelar a su izquierda. Cancelar cierra sin guardar.",
  ["Addon list on the minimap"] = "Lista de addons en el minimapa",
  ["Player Codex is also listed behind the small button with a number at the minimap's top right. Addons that gather minimap buttons now take its button too."] =
    "Player Codex también aparece en la lista del pequeño botón con un número arriba a la derecha del minimapa. Los addons que reúnen los botones del minimapa ahora también recogen el suyo.",
  ["No lost notes"] = "Ninguna nota perdida",
  ["Closing a note with unsaved changes now asks first, so a misclick on Cancel loses nothing."] =
    "Al cerrar una nota con cambios sin guardar, ahora se te pregunta antes. Un clic sin querer en Cancelar ya no borra nada.",
  -- 1.2.0 (TASK-051): its news
  ["Rate your group"] = "Valora a tu grupo",
  ["When someone leaves your party after 5 minutes, or you remove them, a line in chat asks if you want to rate them. Turn it off in Options."] =
    "Cuando alguien deja tu grupo tras 5 minutos, o lo expulsas, una línea en el chat te pregunta si quieres valorarlo. Puedes desactivarlo en Opciones.",
  -- 1.2.1 (TASK-052): its news
  ["Rate with Save"] = "Valorar y guardar",
  ["[Rate] for one player opens the note window. For several, pick each rating, then click Save."] =
    "[Valorar] para un solo jugador abre la ventana de nota. Para varios, elige cada valoración y luego haz clic en Guardar.",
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
  ["Use the full name, for example /charactercodex Thrall Doomhammer."] =
    "Usa el nombre completo, por ejemplo /charactercodex Thrall Doomhammer.",
  ["What should you remember about them?"] = "¿Qué quieres recordar de este jugador?",
  ["%s %s: show what's new"] = "%s %s: muestra las novedades",
  ["A short tour"] = "Un recorrido breve",
  ["Group Finder"] = "Buscador de grupos",
  ["Ratings during PvP"] = "Valoraciones en JcJ",
  ["In PvP matches and while Blizzard restricts addons, ratings in chat and in the lists pause and come back when it ends. Your notes stay, and Codex Note still works."] =
    "En las partidas JcJ y mientras Blizzard restringe los addons, las valoraciones del chat y de las listas se pausan y vuelven al terminar. Tus notas se conservan y Nota del códice sigue funcionando.",
  -- TASK-043: 1.0.0's fifth news item (its title reuses "Import from other addons")
  ["iWillRemember, Global Ignore List, Blacklist Warden and Personal Player Notes: Options > AddOns > Player Codex > Import from."] =
    "iWillRemember, Global Ignore List, Blacklist Warden y Personal Player Notes: Opciones > Addons > Player Codex > Importar de.",
  ["Paused in battlegrounds and arenas. Back when you leave."] =
    "En pausa en campos de batalla y en la arena. Vuelve al salir.",
  ["New to Player Codex, or want a refresher? /charactercodex tour, or Show the tour in Options."] =
    "¿Eres nuevo en Player Codex o quieres repasar? /charactercodex tour, o Mostrar el recorrido en Opciones.",
  ["Player lists"] = "Listas de jugadores",
  ["Ratings now show in /who, Recent Allies and your guild's member list too. Hover a name to read your note."] =
    "Las valoraciones ahora aparecen también en /who, en Aliados recientes y en la lista de miembros de tu hermandad. Pasa el cursor sobre un nombre para leer tu nota.",
  ["Version %s"] = "Versión %s",
  ["What's new in Player Codex"] = "Novedades de Player Codex",
  ["Your ratings show next to names in the Group Finder; hover a name for your note. Right-click a group or an applicant and choose Codex Note."] =
    "Tus valoraciones aparecen junto a los nombres en el buscador de grupos; pasa el cursor sobre un nombre para ver tu nota. Haz clic derecho en un grupo o en un solicitante y elige Nota del códice.",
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
