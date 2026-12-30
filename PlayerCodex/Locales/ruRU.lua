local _, ns = ...
if not (ns.Locale and ns.Locale.code == "ruRU") then return end

-- Russian (ruRU). Terms follow Blizzard's Russian client (docs/localization/glossary.md).
-- Plural keys: { one = 1, 21, 31, ...; few = 2-4, 22-24, ...; many = 0, 5-20, 25-30, ... }.
-- Form of address: "вы", lower case; «» around a term; "е" for "ё", as the client writes
-- it. A name in a slot stays nominative after a noun in apposition ("о персонаже %s").
ns.Locale.register("ruRU", {
  ["%d %s %d@@a date: day, short month name and year"] = "%d %s %d г.",
  ["%d %s@@a date: day and short month name"] = "%d %s",
  ["%d days ago"] = { one = "%d день назад", few = "%d дня назад", many = "%d дней назад" },
  ["%d duplicates will be skipped."] = {
    one = "Будет пропущен %d дубликат.",
    few = "Будут пропущены %d дубликата.",
    many = "Будет пропущено %d дубликатов.",
  },
  ["%d from other players will be skipped."] = {
    one = "Будет пропущена %d заметка другого игрока.",
    few = "Будут пропущены %d заметки других игроков.",
    many = "Будет пропущено %d заметок других игроков.",
  },
  ["%d ignored players without a note will be skipped."] = {
    one = "Будет пропущен %d игнорируемый игрок без заметки.",
    few = "Будут пропущены %d игнорируемых игрока без заметки.",
    many = "Будет пропущено %d игнорируемых игроков без заметки.",
  },
  ["%d notes"] = { one = "%d заметка", few = "%d заметки", many = "%d заметок" },
  ["%d notes found in %s"] = {
    one = "В %2$s найдена %1$d заметка",
    few = "В %2$s найдено %1$d заметки",
    many = "В %2$s найдено %1$d заметок",
  },
  ["%d unreadable entries will be skipped."] = {
    one = "Будет пропущена %d нечитаемая запись.",
    few = "Будут пропущены %d нечитаемые записи.",
    many = "Будет пропущено %d нечитаемых записей.",
  },
  ["%d weeks ago"] = { one = "%d неделю назад", few = "%d недели назад", many = "%d недель назад" },
  ["%d will be imported."] = {
    one = "Будет импортирована %d заметка.",
    few = "Будут импортированы %d заметки.",
    many = "Будет импортировано %d заметок.",
  },
  -- 1.3.0 (TASK-053): the conflict rule and its pages
  ["%d you rate better: you choose."] = { one = "%d, которого вы оцениваете выше: решать вам.", few = "%d, которых вы оцениваете выше: решать вам.", many = "%d, которых вы оцениваете выше: решать вам." },
  ["You:"] = "Вы:",
  ["%s:"] = "%s:",
  ["Keep mine"] = "Оставить мою",
  ["Take theirs"] = "Взять чужую",
  ["Rating"] = "Оценка",
  ["Skip all"] = "Пропустить все",
  -- 1.3.0 (TASK-053): the sender's share line
  ["%s declined."] = "Отказ: %s.",
  ["No answer from %s."] = "Нет ответа: %s.",
  ["No answer from your party."] = "Нет ответа от группы.",
  ["Offered to %s."] = "Предложено: %s.",
  ["Offered to your party."] = "Предложено группе.",
  ["Shared with %s."] = "Передано: %s.",
  ["Sharing stopped: %s is offline."] = "Передача прервана: %s не в сети.",
  ["Sharing with %s: %d / %d"] = "Передача: %s, %d / %d",
  -- 1.3.0 (TASK-053): the toggle and the news
  ["Accept shared notes"] =
    "Принимать чужие заметки",
  ["Share your notes with other players"] =
    "Делитесь заметками с другими игроками",
  ["Open the list of your notes and click Share… to send the notes it shows to your party or to one player. They get an offer and decide whether to take your notes. If you rate a player worse than they do, they are asked which rating to keep."] =
    "Откройте список заметок и нажмите «Поделиться…», чтобы отправить показанные заметки вашей группе или одному игроку. Они получат предложение и сами решат, принять ли ваши заметки. Если вы оцениваете игрока хуже, чем они, их спросят, какую оценку оставить.",
  ["Imports ask before changing a rating"] =
    "Импорт спрашивает, прежде чем менять оценку",
  ["When an import would give a player a worse rating than yours, Player Codex now asks you first, one player at a time. You decide whether to keep your rating or take the new one. If the import rates a player the same as you or better, your note stays as it is."] =
    "Если импорт поставил бы игроку оценку хуже вашей, Player Codex теперь сначала спросит вас, по одному игроку. Вы решаете, оставить свою оценку или взять новую. Если импорт оценивает игрока так же, как вы, или лучше, ваша заметка остается как есть.",
  -- 1.3.1 (TASK-054): the news
  ["Check notes before you import them"] =
    "Проверьте заметки перед импортом",
  ["When you import notes from another addon, or someone shares their notes with you, Player Codex now shows you a list first: every player, their rating and the start of their note. Look it over, then click Import to save them, or Cancel if you don't want them. Nothing is saved until you click Import."] =
    "Когда вы импортируете заметки из другой модификации или кто-то делится с вами своими заметками, Player Codex теперь сначала показывает список: каждого игрока, его оценку и начало заметки. Просмотрите его, затем нажмите «Импорт», чтобы сохранить, или «Отмена», если они вам не нужны. Ничего не сохраняется, пока вы не нажмете «Импорт».",
  ["No questions about players you already rated"] =
    "Никаких вопросов об уже оцененных игроках",
  ["When someone leaves your party, Player Codex asks in chat if you want to rate them. It now skips players you already have a note on, so you only get asked about people who are new to you."] =
    "Когда кто-то покидает группу, Player Codex спрашивает в чате, хотите ли вы его оценить. Теперь он пропускает игроков, о которых у вас уже есть заметка, так что вас спрашивают только о новых для вас людях.",
  -- 1.3.2 (TASK-055): its news
  ["Clearer update notes"] =
    "Понятные описания обновлений",
  ["This window now explains each change in full: what is new, where to find it and how it helps you. Below you'll find the last two updates again, explained in more detail."] =
    "Теперь это окно подробно объясняет каждое изменение: что нового, где это найти и чем это вам поможет. Ниже снова описаны два последних обновления, подробнее, чем раньше.",
  -- 1.3.3 (TASK-056): its news
  ["One-click notes and a right-click menu"] =
    "Ваши заметки в один щелчок и меню",
  ["Clicking the Player Codex button on your minimap now opens the list of all your notes. Right-click it for a small menu where you can open the settings, start the tour, see what's new or hide the button. Player Codex in the game's addon menu, at the top right of your minimap, works the same way, so you can bring the button back from there."] =
    "Щелчок по кнопке Player Codex у миникарты теперь открывает список всех ваших заметок. Правый щелчок открывает небольшое меню, где можно открыть настройки, начать обзор, посмотреть, что нового, или скрыть кнопку. Player Codex в меню модификаций игры, в правом верхнем углу миникарты, работает так же, поэтому оттуда кнопку можно вернуть.",
  -- 1.3.1 (TASK-054): the party you leave, its line, card heading and news
  ["You left your party. Do you want to rate them?"] =
    "Вы покинули группу. Хотите оценить её игроков?",
  ["Rate the players from your party?"] =
    "Оценить игроков вашей группы?",
  ["Rate the player from your party?"] = "Оценить игрока вашей группы?",
  ["Rate the player who left your group?"] = "Оценить игрока, покинувшего вашу группу?",
  ["Player Codex no longer keeps this party: it keeps your last %d."] =
    "Player Codex больше не хранит эту группу: он хранит последние %d.",
  ["Rate your whole party at once"] =
    "Оцените всю группу сразу",
  ["When you leave a party, you now get one message in chat instead of one per player. Click [Rate] in it and a window opens with everyone from that party. Pick a rating for each player and click Save. Players you rated before show their current rating, so you can change it."] =
    "Когда вы покидаете группу, теперь в чате появляется одно сообщение вместо отдельного для каждого игрока. Нажмите в нем [Оценить], и откроется окно со всеми из этой группы. Выберите оценку для каждого игрока и нажмите «Сохранить». У игроков, которых вы уже оценили, видна их текущая оценка, и ее можно изменить.",
  -- 1.3.0 (TASK-053): Share..., its popups and the received lists
  ["Share…"] = "Поделиться…",
  ["Share"] = "Поделиться",
  ["Party"] = "Группа",
  ["A player…"] = "Игроку…",
  ["Not in a party."] = "Вы не в группе.",
  ["No notes to share."] = "Нет заметок для отправки.",
  ["Only the first 500 are shared."] = "Отправляются только первые 500.",
  ["All notes"] = "Все заметки",
  ["Delete these"] = "Удалить эти",
  ["View"] = "Посмотреть",
  ["Decline"] = "Отказаться",
  ["Receiving notes from %s…"] = "Получение заметок от игрока %s…",
  ["%s stopped sharing."] = "Передача от игрока %s прервана.",
  ["Found %d notes from %s."] = { one = "Найдена %1$d заметка от игрока %2$s.", few = "Найдены %1$d заметки от игрока %2$s.", many = "Найдено %1$d заметок от игрока %2$s." },
  ["Share %d notes with which player?"] = { one = "С каким игроком поделиться %d заметкой?", few = "С каким игроком поделиться %d заметками?", many = "С каким игроком поделиться %d заметками?" },
  ["%s shares %d notes with you."] = { one = "Игрок %s делится с вами %d заметкой.", few = "Игрок %s делится с вами %d заметками.", many = "Игрок %s делится с вами %d заметками." },
  ["Delete the %d notes you received from %s on %s?"] = { one = "Удалить %1$d заметку, полученную от игрока %2$s %3$s?", few = "Удалить %1$d заметки, полученные от игрока %2$s %3$s?", many = "Удалить %1$d заметок, полученных от игрока %2$s %3$s?" },
  ["Share %d notes with:"] = { one = "Поделиться %d заметкой:", few = "Поделиться %d заметками:", many = "Поделиться %d заметками:" },
  ["%s, %s: %d notes"] = { one = "%s, %s: %d заметка", few = "%s, %s: %d заметки", many = "%s, %s: %d заметок" },
  ["%d you already have will be skipped."] = {
    one = "Будет пропущена %d заметка, которая у вас уже есть.",
    few = "Будут пропущены %d заметки, которые у вас уже есть.",
    many = "Будет пропущено %d заметок, которые у вас уже есть.",
  },
  ["%dd ago"] = { one = "%d д. назад", few = "%d д. назад", many = "%d д. назад" },
  ["%dw ago"] = { one = "%d нед. назад", few = "%d нед. назад", many = "%d нед. назад" },
  ["%s %s: open a bug report to copy"] = "%s %s: открывает отчет об ошибке для копирования",
  ["%s %s: show the tour again"] = "%s %s: снова показывает обзор",
  ["%s <name>: open your note on that character"] = "%s <имя>: открывает вашу заметку об этом персонаже",
  ["%s adapter off: %s is missing"] = "Адаптер %s отключен: отсутствует %s",
  ["%s isn't available on this version of the game."] = "%s недоступен в этой версии игры.",
  ["%s isn't loaded. Enable it in the AddOns list, type /reload, then import."] =
    "%s не загружен. Включите его в списке модификаций, введите /reload, затем импортируйте.",
  ["%s: open your codex"] = "%s: открывает ваш атлас",
  ["%s:@@a slash reply's prefix: the addon name, then a colon"] = "%s:",
  ["(no surname)"] = "(без фамилии)",
  ["(unreadable)"] = "(нечитаемо)",
  ["Active"] = "Активно",
  ["Adapters: %s"] = "Адаптеры: %s",
  ["Added %s"] = "Добавлено: %s",
  ["Apr@@short month name"] = "апр.",
  ["At least one of icon or word stays on."] =
    "Значок или слово всегда остается включенным.",
  ["Aug@@short month name"] = "авг.",
  ["Bad@@rating word"] = "Плохо",
  ["Cancel"] = "Отмена",
  ["Chat locked (cached): %s"] = "Чат заблокирован (кэш): %s",
  ["Chat ratings paused: %s. Back when it ends."] = "Оценки в чате приостановлены: %s. Вернутся после окончания.",
  ["Chattynator is loaded without its hyperlink frame: no note on hover there"] =
    "Chattynator загружен без своей рамки ссылок: там заметка при наведении не показывается",
  ["Client: %s (build %s, interface %s)"] = "Клиент: %s (сборка %s, интерфейс %s)",
  ["Guild notes about your own characters"] = "Заметки гильдии о ваших персонажах",
  ["Player Codex now asks the game which members of your guild are your own characters. A guildmate's note about one of them is no longer kept on your other characters, and one kept before is removed."] =
    "Теперь Player Codex узнает у игры, какие члены вашей гильдии – ваши собственные персонажи. Заметка согильдийца об одном из них больше не сохраняется на других ваших персонажах, а уже сохраненная удаляется.",
  ["No rating request after a layer swap"] = "Без вопроса об оценке после смены слоя",
  ["When you remove a player from your party in the open world, for example after a layer swap, Player Codex now asks you to rate them only if they were in your party for 5 minutes. In a dungeon, removing a player still asks at once. Players still in your party are also no longer taken for gone when the game briefly cannot show their names."] =
    "Если вы исключаете игрока из группы в открытом мире, например после смены слоя, Player Codex теперь предлагает его оценить, только если он пробыл в группе 5 минут. В подземелье исключение игрока по-прежнему сразу вызывает вопрос. Кроме того, игроки, которые всё ещё в группе, больше не считаются ушедшими, когда игра на миг не может показать их имена.",
  ["Report a bug in one click"] = "Сообщить об ошибке в один клик",
  ["Something not working? Click Report a bug… in the settings or in the minimap button's menu. The report is already selected: copy it with Ctrl+C and post it on Player Codex's CurseForge page."] =
    "Что-то не работает? Нажмите «Сообщить об ошибке…» в настройках или в меню кнопки у мини-карты. Отчет уже выделен: скопируйте его (Ctrl+C) и опубликуйте на странице Player Codex на CurseForge.",
  ["Guild notes in the note window"] = "Заметки гильдии в окне заметки",
  ["When your guildmates wrote about a player, the note window now has two tabs: My note and Guild notes. Guild notes shows each of their notes in full, and History… shows every change."] =
    "Если согильдийцы писали об игроке, в окне заметки теперь две вкладки: «Моя заметка» и «Заметки гильдии». «Заметки гильдии» показывает каждую их заметку целиком, а «История…» – каждое изменение.",
  ["[Rate] always opens the rating window"] = "[Оценить] всегда открывает окно оценки",
  ["Clicking [Rate] in chat now always opens the window with the players to rate, also when there is only one. Player Codex also remembers your last 20 parties, so an older [Rate] still works."] =
    "Нажатие [Оценить] в чате теперь всегда открывает окно с игроками для оценки, даже если игрок один. Кроме того, Player Codex помнит ваши последние 20 групп, так что и более старая ссылка [Оценить] работает.",
  ["My note"] = "Моя заметка",
  ["Guild notes (%d)"] = "Заметки гильдии (%d)",
  ["History…"] = "История…",
  ["Close"] = "Закрыть",
  ["Give this to the developer"] = "Передайте это разработчику",
  ["Copy it with Ctrl+C (Cmd+C on a Mac) and post it on Player Codex's CurseForge page, with what you were doing."] =
    "Скопируйте это (Ctrl+C, на Mac – Cmd+C) и опубликуйте на странице Player Codex на CurseForge, написав, что вы делали.",
  ["Report a bug"] = "Сообщить об ошибке",
  ["Report a bug…"] = "Сообщить об ошибке…",
  ["Version: %s"] = "Версия: %s",
  ["Codex Note"] = "Заметка в атласе",
  ["Commands:"] = "Команды:",
  ["Copy notes and ratings from another notes addon. A player you already have in Player Codex keeps your note, unless the addon rates them worse: then it asks you."] =
    "Перенесите заметки и оценки из другой модификации заметок. У игрока, который уже есть в Player Codex, остается ваша заметка, если только модификация не оценивает его хуже: тогда она спросит вас.",
  ["Dec@@short month name"] = "дек.",
  ["Delete"] = "Удалить",
  ["Delete note"] = "Удалить заметку",
  ["Delete your note on %s?"] = "Удалить вашу заметку о персонаже %s?",
  ["Discard"] = "Сбросить",
  ["Discard your unsaved changes to %s?"] = "Сбросить несохраненные изменения в заметке о персонаже %s?",
  ["Don't get fooled twice."] = "Не дайте обмануть себя дважды.",
  ["Edit Codex Note"] = "Изменить заметку в атласе",
  ["Feb@@short month name"] = "февр.",
  ["Found %d notes in %s."] = {
    one = "Найдена %d заметка в %s.",
    few = "Найдено %d заметки в %s.",
    many = "Найдено %d заметок в %s.",
  },
  ["Full name unavailable here. Player Codex needs the full first and last name."] =
    "Полное имя здесь недоступно. Player Codex нужны имя и фамилия.",
  ["Good / Neutral / Bad"] = "Хорошо / Нейтрально / Плохо",
  ["Good@@rating word"] = "Хорошо",
  ["Hidden names"] = "Скрытые имена",
  ["How ratings look"] = "Вид оценок",
  ["Import"] = "Импорт",
  ["Import from"] = "Импорт из",
  ["Import from %s"] = "Импорт из %s",
  ["Import from other addons"] = "Импорт из других модификаций",
  ["Bring your notes from other addons"] =
    "Перенесите заметки из других модификаций",
  ["Imported %d notes."] = {
    one = "Импортирована %d заметка.",
    few = "Импортированы %d заметки.",
    many = "Импортировано %d заметок.",
  },
  ["Jan@@short month name"] = "янв.",
  ["Jul@@short month name"] = "июл.",
  ["Jun@@short month name"] = "июн.",
  ["Keep editing"] = "Продолжить правку",
  ["Level %d"] = "%d-й уровень",
  ["Mar@@short month name"] = "мар.",
  ["May@@short month name"] = "мая",
  ["My own words"] = "Свои слова",
  ["Mythic+ dungeon"] = "подземелье с ключом «Эпохальный+»",
  ["Negative"] = "Плохое",
  ["Neutral"] = "Нейтральное",
  ["Neutral@@rating word"] = "Нейтрально",
  ["Next"] = "Далее",
  ["Next time they whisper you “inv”, you'll already know."] =
    "В следующий раз, когда вам шепнут «инв», вы уже будете знать.",
  ["No notes match your search."] = "Нет заметок, подходящих под ваш запрос.",
  ["Not available during this match. The player's name is hidden by Blizzard until the match ends."] =
    "Недоступно во время этого матча. Blizzard скрывает имя игрока до конца матча.",
  ["Note"] = "Заметка",
  ["Notes:"] = "Примечания:",
  ["Nothing new to import."] = "Нечего импортировать.",
  ["Nothing new to import. All %d notes are already in your codex."] = {
    one = "Нечего импортировать. %d заметка уже есть в вашем атласе.",
    few = "Нечего импортировать. Все %d заметки уже есть в вашем атласе.",
    many = "Нечего импортировать. Все %d заметок уже есть в вашем атласе.",
  },
  ["Nov@@short month name"] = "нояб.",
  ["Oct@@short month name"] = "окт.",
  ["Okay"] = "ОК",
  ["Options"] = "Параметры",
  ["Paused during combat. Back when it ends."] =
    "Приостановлено во время боя. Заработает снова после его окончания.",
  ["Paused while Blizzard restricts addons."] = "Приостановлено, пока Blizzard ограничивает модификации.",
  ["Paused while Blizzard restricts addons. Back when it ends."] =
    "Приостановлено, пока Blizzard ограничивает модификации. Заработает снова после снятия ограничений.",
  ["Paused: %s"] = "Приостановлено: %s",
  ["Player Codex"] = "Player Codex",
  ["Player Codex debug"] = "Player Codex – отладка",
  ["Positive"] = "Хорошее",
  ["PvP match"] = "PvP-матч",
  ["Recent errors: %s"] = "Последние ошибки: %s",
  ["Restrictions: %s"] = "Ограничения: %s",
  ["Right-click any player, on their portrait or their name in chat, and choose %s."] =
    "Щелкните правой кнопкой по игроку, по его портрету или имени в чате, и выберите %s.",
  ["Save"] = "Сохранить",
  ["Saved notes come from another client (%s); kept as they are"] =
    "Сохраненные заметки получены из другого клиента (%s); оставлены как есть",
  ["Search notes"] = "Поиск заметок",
  ["Secret restrictions: %s"] = "Секретные ограничения: %s",
  ["Sep@@short month name"] = "сент.",
  ["Show icon"] = "Показывать значок",
  ["Show notes in player tooltips"] = "Показывать заметки в подсказках игроков",
  ["Show notes in the Group Finder"] = "Показывать заметки в поиске группы",
  ["Show ratings in chat"] = "Показывать оценки в чате",
  ["Show ratings in player lists"] = "Показывать оценки в списках игроков",
  ["Show the minimap button"] = "Показывать кнопку у миникарты",
  ["Click: all notes"] = "Щелчок: все заметки",
  ["Right-click: menu"] = "Правый щелчок: меню",
  ["Drag: move"] = "Перетащить: переместить",
  -- 1.3.3 (TASK-056): the minimap button's menu
  ["What's new"] = "Что нового",
  ["Hide the minimap button"] = "Скрыть кнопку у миникарты",
  -- 1.5.0 (TASK-058): guild sync
  ["Share notes with your guild automatically"] =
    "Заметки для гильдии — автоматически",
  ["Turn on Guild sync in the settings, then tick Share with guild on a note. Guildmates who use Player Codex see it beside their own notes, and you see theirs. It keeps itself up to date: nobody has to send anything."] =
    "Включите синхронизацию с гильдией в настройках и отметьте «Делиться с гильдией» в заметке. Согильдийцы с Player Codex увидят её рядом со своими заметками, а вы — их заметки. Всё обновляется само: никому ничего не нужно отправлять.",
  ["Guild notes, their history, and Ignore"] =
    "Заметки гильдии, их история и игнорирование",
  ["Your list of notes now has tabs: My notes, Guild notes and Received. Click a player in Guild notes to see every change, who wrote it and who brought it to you. If something looks wrong, ignore that change or that guildmate, and undo it later in the settings."] =
    "В списке заметок теперь есть вкладки: «Мои заметки», «Заметки гильдии» и «Полученные». Нажмите на игрока в «Заметках гильдии», чтобы увидеть каждое изменение, кто его написал и кто его вам передал. Если что-то не так, игнорируйте это изменение или этого согильдийца, а отменить это можно позже в настройках.",
  ["The command is now /playercodex"] =
    "Теперь команда — /playercodex",
  ["Type /playercodex to open your notes. The old /charactercodex still works."] =
    "Введите /playercodex, чтобы открыть заметки. Старая команда /charactercodex тоже работает.",
  ["%s on %s: %s"] =
    "%s о %s: %s",
  ["Guild notes come from your guildmates; Player Codex cannot prove who wrote them."] =
    "Заметки гильдии приходят от согильдийцев; Player Codex не может доказать, кто их написал.",
  ["Guild sync"] =
    "Синхронизация с гильдией",
  ["Ignored changes"] =
    "Игнорируемые изменения",
  ["Ignored guildmates"] =
    "Игнорируемые согильдийцы",
  ["No changes ignored"] =
    "Нет игнорируемых изменений",
  ["No one ignored"] =
    "Никто не игнорируется",
  ["Shares the notes you mark Share with guild with guildmates who use Player Codex, and shows theirs."] =
    "Делится заметками с отметкой «Делиться с гильдией» с согильдийцами, у которых есть Player Codex, и показывает их заметки.",
  ["Stop ignoring"] =
    "Не игнорировать",
  ["You are not in a guild."] =
    "Вы не состоите в гильдии.",
  ["Ignore"] =
    "Игнорировать",
  ["Ignore everything %s writes or brings? You can undo this in Settings."] =
    "Игнорировать всё, что пишет или приносит %s? Это можно отменить в настройках.",
  ["Ignore everything from %s"] =
    "Игнорировать всё от %s",
  ["Ignore this change"] =
    "Игнорировать это изменение",
  ["Ignored@@history: a change the player chose to ignore"] =
    "Игнорируется",
  ["Undo"] =
    "Отменить",
  ["Write your own note"] =
    "Написать свою заметку",
  ["Your guild: %s"] =
    "Ваша гильдия: %s",
  ["Your guild: %s (they disagree)"] =
    "Ваша гильдия: %s (мнения расходятся)",
  ["Your note"] =
    "Ваша заметка",
  ["changed the note@@history"] =
    "изменил(а) заметку",
  ["changed the rating@@history"] =
    "изменил(а) оценку",
  ["new note@@history: a guildmate wrote a note"] =
    "новая заметка",
  ["removed the note@@history"] =
    "удалил(а) заметку",
  ["· brought by %s"] =
    "· передал(а) %s",
  ["%d from your guild"] =
    { one = "%d от вашей гильдии", few = "%d от вашей гильдии", many = "%d от вашей гильдии" },
  ["%s, %s"] =
    "%s, %s",
  ["Guild notes"] =
    "Заметки гильдии",
  ["My notes"] =
    "Мои заметки",
  ["No guild notes yet."] =
    "Заметок гильдии пока нет.",
  ["Received@@the list window's tab: notes other players shared with you"] =
    "Полученные",
  ["Share the %d notes shown with your guild?"] =
    { one = "Поделиться %d показанной заметкой с гильдией?", few = "Поделиться %d показанными заметками с гильдией?", many = "Поделиться %d показанными заметками с гильдией?" },
  ["Stop sharing the %d notes shown with your guild?"] =
    { one = "Перестать делиться %d показанной заметкой с гильдией?", few = "Перестать делиться %d показанными заметками с гильдией?", many = "Перестать делиться %d показанными заметками с гильдией?" },
  ["Share with guild"] =
    "Делиться с гильдией",
  ["Shared with your guild."] =
    "Доступна вашей гильдии.",
  ["Stop sharing"] =
    "Не делиться",
  ["Stop sharing with your guild"] =
    "Не делиться с гильдией",
  ["Your guild@@the Share… menu: mark the notes shown Share with guild"] =
    "Ваша гильдия",
  ["Your guild@@tooltip: the header over the notes your guildmates shared"] =
    "Ваша гильдия",
  -- 1.4.0 (TASK-057): add a note by typing a name
  ["Open it"] = "Открыть",
  ["Save anyway"] = "Сохранить все равно",
  ["Check again"] = "Проверить снова",
  ["You already have a note on %s. Open it? What you wrote here is discarded."] =
    "У вас уже есть заметка о персонаже %s. Открыть ее? Написанное здесь будет сброшено.",
  ["%s is not online right now, or the name is misspelled. Save the note anyway?"] =
    "Персонаж %s сейчас не в сети, или имя написано с ошибкой. Все равно сохранить заметку?",
  ["Player Codex couldn't check %s right now. Save the note anyway?"] =
    "Player Codex не смог сейчас проверить персонажа %s. Все равно сохранить заметку?",
  ["Check"] = "Проверить",
  ["Type the character's full name."] = "Введите полное имя персонажа.",
  ["Your own realm when you leave it out."] = "Без игрового мира подставится ваш.",
  ["Checking…"] = "Проверка…",
  ["Not online right now, or the name is misspelled."] = "Сейчас не в сети, или имя написано с ошибкой.",
  ["No answer from the server. Try again in a moment."] = "Сервер не отвечает. Попробуйте чуть позже.",
  ["Use the full name, for example Thrall Doomhammer."] = "Укажите полное имя, например Thrall Doomhammer.",
  ["That is not a character name."] = "Это не имя персонажа.",
  ["Checking paused: %s. The name is saved as you typed it."] =
    "Проверка приостановлена: %s. Имя сохранится так, как вы его ввели.",
  ["Checking paused while Blizzard restricts addons. The name is saved as you typed it."] =
    "Проверка приостановлена, пока Blizzard ограничивает модификации. Имя сохранится так, как вы его ввели.",
  ["Add note…"] = "Новая заметка…",
  ["Add a note by typing a name"] = "Заметка по имени персонажа",
  ["Click Add note… in your list of notes and type a character's name. Player Codex checks the name with /who and fills in their class, race, level and guild. If they are not online, you can still save the note."] =
    "Нажмите «Новая заметка…» в списке заметок и введите имя персонажа. Player Codex проверит имя через /who и заполнит класс, расу, уровень и гильдию. Если персонаж не в сети, заметку все равно можно сохранить.",
  -- 1.1.0 (TASK-047): the practice tour and the minimap button
  ["Write a note"] = "Напишите заметку",
  ["Right-click any player and choose Codex Note. It works on names in chat, on portraits and in player lists. Try it here: click Codex Note."] =
    "Щёлкните правой кнопкой мыши по любому игроку и выберите «Заметка в атласе». Это работает с именами в чате, с портретами и в списках игроков. Попробуйте здесь: нажмите «Заметка в атласе».",
  ["Rate them"] = "Оцените",
  ["Pick how you rate this player: positive, neutral or negative."] =
    "Выберите, как вы оцениваете этого игрока: хорошее, нейтральное или плохое.",
  ["Add your note"] = "Добавьте заметку",
  ["Write what you want to remember about them."] = "Напишите, что хотите о нём запомнить.",
  ["Save it"] = "Сохраните",
  ["Click Save to keep the note. This one is practice, so nothing is kept."] =
    "Нажмите «Сохранить», чтобы оставить заметку. Это лишь тренировка, поэтому ничего не сохранится.",
  ["See it later"] = "Узнавайте потом",
  ["Your rating shows next to their name in chat, in tooltips, in the Group Finder and in player lists. Hover the name to read your note. In PvP matches, ratings pause until the match ends."] =
    "Ваша оценка видна рядом с его именем в чате, в подсказках, в поиске группы и в списках игроков. Наведите курсор на имя, чтобы прочитать заметку. В PvP-матчах оценки приостановлены до конца матча.",
  ["Minimap button"] = "Кнопка у миникарты",
  ["A minimap button"] =
    "Кнопка у края миникарты",
  ["Click it to see all your notes. Right-click it for a menu with the settings, the tour and what's new. Drag it to move it."] =
    "Щелчок показывает все ваши заметки. Правый щелчок открывает меню с настройками, обзором и новостями. Перетащите её, чтобы переместить.",
  ["All your notes"] = "Все ваши заметки",
  ["Every note in one place. Search by name and filter by rating. Type /playercodex to open it any time."] =
    "Все заметки в одном месте. Ищите по имени и фильтруйте по оценке. Введите /playercodex, чтобы открыть их в любой момент.",
  ["Settings"] = "Настройки",
  ["Choose how ratings look, show or hide the minimap button, and import notes from other addons. Find this page under Options > AddOns > Player Codex."] =
    "Выберите, как выглядят оценки, покажите или скройте кнопку у миникарты и импортируйте заметки из других модификаций. Эта страница находится в разделе Параметры > Модификации > Player Codex.",
  ["Close your note window to continue."] = "Закройте окно заметки, чтобы продолжить.",
  ["Step %d of %d"] = "Шаг %d из %d",
  ["Back"] = "Назад",
  ["Done"] = "Готово",
  ["Not now"] = "Не сейчас",
  ["Whisper"] = "Шепнуть",
  ["Invite"] = "Пригласить",
  ["A clearer, step-by-step tour"] =
    "Понятный пошаговый обзор",
  ["The tour now walks you through Player Codex one step at a time, with Back and Next buttons. It opens each window for you, so you can see everything without another player around. Start it with Show the tour below, or from the settings."] =
    "Обзор теперь проводит вас по Player Codex шаг за шагом, с кнопками «Назад» и «Далее». Он сам открывает каждое окно, так что вы увидите все, даже если рядом нет других игроков. Запустите его кнопкой «Показать обзор» ниже или в настройках.",
  ["A Player Codex button now sits on the edge of your minimap. Click it to see all your notes, or right-click it for a menu with the settings and more. You can drag it around the minimap, or hide it in the settings."] =
    "Теперь у края миникарты есть кнопка Player Codex. Щелкните по ней, чтобы увидеть все ваши заметки, или щелкните правой кнопкой, чтобы открыть меню с настройками и не только. Ее можно перетащить вдоль миникарты или скрыть в настройках.",
  ["Save is now on the right"] =
    "Кнопка «Сохранить» теперь справа",
  ["In the note window, Save is now the button on the far right, with Cancel to its left. Cancel closes the window without saving anything."] =
    "В окне заметки кнопка «Сохранить» теперь крайняя справа, а «Отмена» — слева от нее. «Отмена» закрывает окно, ничего не сохраняя.",
  ["Player Codex in the addon menu"] =
    "Player Codex в меню модификаций",
  ["Player Codex now also appears in the game's addon menu, behind the small button with a number at the top right of your minimap. If an addon of yours gathers minimap buttons into one bar, the Player Codex button now joins that bar too."] =
    "Player Codex теперь есть и в меню модификаций игры, за маленькой кнопкой с числом в правом верхнем углу миникарты. Если одна из ваших модификаций собирает кнопки миникарты в одну панель, кнопка Player Codex теперь тоже попадает туда.",
  ["No more lost notes"] =
    "Больше никаких потерянных заметок",
  ["If you close a note with changes you haven't saved, Player Codex now asks first. Choose Discard to close without saving, or Keep editing to go back to your note. A click on Cancel by mistake no longer loses what you wrote."] =
    "Если вы закрываете заметку с несохраненными изменениями, Player Codex теперь сначала спросит. Выберите «Сбросить», чтобы закрыть без сохранения, или «Продолжить правку», чтобы вернуться к заметке. Случайное нажатие «Отмена» больше не сотрет то, что вы написали.",
  -- 1.2.0 (TASK-051): its news
  ["Rate the players you grouped with"] =
    "Оцените игроков из вашей группы",
  ["When someone leaves your party after you've played together for 5 minutes, or you remove them, Player Codex asks in chat if you want to rate them. Click [Rate] in that message to give them a rating. Nothing pops up on its own, and you can turn this off in the settings."] =
    "Когда кто-то покидает группу после 5 минут совместной игры или вы его исключаете, Player Codex спрашивает в чате, хотите ли вы его оценить. Нажмите [Оценить] в этом сообщении, чтобы поставить оценку. Ничего не открывается само, а отключить это можно в настройках.",
  -- 1.2.1 (TASK-052): its news
  ["Rating made simpler"] =
    "Оценивать стало проще",
  ["Clicking [Rate] for one player now opens the note window, where you pick a rating and can write a note. When several players left, a window lists all of them: pick a rating for each, then click Save."] =
    "Нажатие [Оценить] для одного игрока теперь открывает окно заметки, где вы выбираете оценку и можете написать заметку. Если ушли несколько игроков, окно покажет их всех: выберите оценку для каждого, затем нажмите «Сохранить».",
  -- 1.2.0 (TASK-051): the rate line in chat
  ["%s left your party. Do you want to rate them?"] =
    "%s покидает вашу группу. Хотите оценить этого персонажа?",
  ["Rate"] = "Оценить",
  -- the rate card
  ["Rate the players who left your group?"] =
    "Оценить игроков, покинувших вашу группу?",
  -- the rate line's setting
  ["Ask to rate players who leave your group"] = "Предлагать оценить игроков, покинувших группу",
  ["Show the tour"] = "Показать обзор",
  ["Show word"] = "Показывать слово",
  ["Skipped %d."] = { one = "Пропущена %d.", few = "Пропущены %d.", many = "Пропущено %d." },
  ["Standing"] = "Отношение",
  ["Start tour"] = "Начать обзор",
  ["Status"] = "Статус",
  ["Stayed after the dungeon to help finish my quest."] =
    "Остался после подземелья, чтобы помочь мне закончить задание.",
  ["To import from other addons, they need to be active in the game during the import."] =
    "Чтобы импортировать из других модификаций, они должны быть включены в игре во время импорта.",
  ["Took the caster ring as a rogue. Never group again."] =
    "Взял кольцо для заклинателей, играя разбойником. Больше никаких групп.",
  ["Turn on Show word to choose the words."] =
    "Включите «Показывать слово», чтобы выбрать слова.",
  ["Turn on a status filter to see notes."] = "Включите фильтр статуса, чтобы увидеть заметки.",
  ["Use the full name, for example /playercodex Thrall Doomhammer."] =
    "Укажите полное имя, например /playercodex Thrall Doomhammer.",
  ["What should you remember about them?"] = "Что вы хотите запомнить об этом игроке?",
  ["%s %s: show what's new"] = "%s %s: показывает, что нового",
  ["A short tour of Player Codex"] =
    "Краткий обзор Player Codex",
  ["Your ratings in the Group Finder"] =
    "Ваши оценки в поиске группы",
  ["Ratings pause during PvP"] =
    "Оценки в PvP приостанавливаются",
  ["In PvP matches, and whenever Blizzard restricts addons, ratings in chat and in player lists pause. They come back as soon as it ends. Your notes are never lost, and Codex Note keeps working the whole time."] =
    "В PvP-матчах и всякий раз, когда Blizzard ограничивает модификации, оценки в чате и в списках игроков приостанавливаются. Они возвращаются, как только это закончится. Ваши заметки никогда не теряются, а «Заметка в атласе» работает все это время.",
  -- TASK-043: 1.0.0's fifth news item (its title reuses "Import from other addons")
  ["Used iWillRemember, Global Ignore List, Blacklist Warden or Personal Player Notes before? You can copy their notes into Player Codex. Go to Options > AddOns > Player Codex and pick the addon under Import from."] =
    "Пользовались iWillRemember, Global Ignore List, Blacklist Warden или Personal Player Notes? Вы можете скопировать их заметки в Player Codex. Откройте Параметры > Модификации > Player Codex и выберите модификацию в поле «Импорт из».",
  ["Paused in battlegrounds and arenas. Back when you leave."] =
    "Приостановлено на полях боя и аренах. Заработает снова, когда вы выйдете.",
  ["New to Player Codex, or want a refresher? The tour shows you around in a few steps. Start it any time by typing /playercodex tour, or with Show the tour in the Player Codex settings."] =
    "Впервые пользуетесь Player Codex или хотите освежить память? Обзор за несколько шагов покажет вам самое главное. Запустите его в любой момент командой /playercodex tour или кнопкой «Показать обзор» в настройках Player Codex.",
  ["Your ratings in player lists"] =
    "Ваши оценки в списках игроков",
  ["Your ratings now also show in the /who list, in Recent Allies and in your guild's member list. Hover a name in any of them to read your note about that player."] =
    "Теперь ваши оценки видны и в списке /who, в списке «Недавние союзники» и в списке членов вашей гильдии. Наведите курсор на имя в любом из них, чтобы прочитать заметку об этом игроке.",
  ["Version %s"] = "Версия %s",
  ["What's new in Player Codex"] = "Что нового в Player Codex",
  ["When you look for a group, or players sign up to yours, your rating now shows next to the names of players you have a note on. Hover a name to read your note. To write a note, right-click a group or an applicant and choose Codex Note."] =
    "Когда вы ищете группу или игроки подают заявку в вашу, ваша оценка теперь видна рядом с именами игроков, о которых у вас есть заметка. Наведите курсор на имя, чтобы прочитать заметку. Чтобы написать заметку, щелкните правой кнопкой по группе или кандидату и выберите «Заметка в атласе».",
  ["Your codex is empty"] = "Ваш атлас пуст",
  ["and %d more"] = { one = "и еще %d", few = "и еще %d", many = "и еще %d" },
  ["boss encounter"] = "бой с боссом",
  ["chat lockdown"] = "блокировка чата",
  ["edited %s"] = "изменено: %s",
  ["edited %s@@chat hover: when the note was last changed (today, 3 days ago, 21 Nov)"] = "изменено: %s",
  ["leader"] = "лидер",
  ["no"] = "нет",
  ["none"] = "нет",
  ["off"] = "выкл.",
  ["on"] = "вкл.",
  ["restricted area"] = "зона с ограничениями",
  ["today"] = "сегодня",
  ["unknown"] = "неизвестно",
  ["yes"] = "да",
})
