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
  ["Share your notes"] =
    "Делитесь заметками",
  ["In the list of notes, Share… sends the notes shown to your party or a player. They choose to take them; a player they rate better is theirs to decide."] =
    "В списке заметок кнопка «Поделиться…» отправляет показанные заметки вашей группе или игроку. Они сами решают, принять ли их; об игроке, которого они оценивают выше, решают они.",
  ["Imports ask first"] =
    "Импорт сначала спрашивает",
  ["When an import rates a player worse than you do, it asks you, one player at a time."] =
    "Если импорт оценивает игрока хуже, чем вы, он спрашивает вас, по одному игроку.",
  -- 1.3.1 (TASK-054): the news
  ["See what comes in"] =
    "Смотрите, что приходит",
  ["Before an import or a shared list saves anything, a window lists every note it brings, with Cancel and Import."] =
    "Прежде чем импорт или общий список что-то сохранит, окно покажет каждую заметку, с кнопками «Отмена» и «Импорт».",
  ["Quiet for rated players"] =
    "Тишина для оценённых игроков",
  ["When a player you already have a note on leaves your party, no line in chat asks to rate them."] =
    "Когда игрок, о котором у вас уже есть заметка, покидает группу, строка в чате не предлагает его оценить.",
  -- 1.3.1 (TASK-054): the party you leave, its line, card heading and news
  ["You left your party. Do you want to rate them?"] =
    "Вы покинули группу. Хотите оценить её игроков?",
  ["Rate the players from your party?"] =
    "Оценить игроков вашей группы?",
  ["Rate the whole party"] =
    "Оцените всю группу",
  ["When you leave a party, one line in chat asks to rate it, and [Rate] opens a card with everyone who was in it."] =
    "Когда вы покидаете группу, строка в чате предлагает её оценить, а [Оценить] открывает карточку со всеми, кто в ней был.",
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
  ["%s %s: print the addon's state for a bug report"] =
    "%s %s: выводит состояние модификации для отчета об ошибке",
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
  ["Click: settings"] = "Щелчок: настройки",
  ["Right-click: all notes"] = "Правый щелчок: все заметки",
  ["Drag: move"] = "Перетащить: переместить",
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
  ["Click it to open the settings. Right-click it to see all your notes. Drag it to move it."] =
    "Щелчок открывает настройки. Правый щелчок показывает все ваши заметки. Перетащите её, чтобы переместить.",
  ["All your notes"] = "Все ваши заметки",
  ["Every note in one place. Search by name and filter by rating. Type /charactercodex to open it any time."] =
    "Все заметки в одном месте. Ищите по имени и фильтруйте по оценке. Введите /charactercodex, чтобы открыть их в любой момент.",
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
  ["A clearer tour"] = "Понятный обзор",
  ["Step by step, with Back and Next. It opens each window for you. Show the tour below, or in Options."] =
    "Шаг за шагом, с кнопками «Назад» и «Далее». Он сам открывает каждое окно. Запустите его ниже или в параметрах.",
  ["Click it for the settings, right-click it for all your notes. You can hide it in Options."] =
    "Щелчок — настройки, правый щелчок — все ваши заметки. Скрыть её можно в параметрах.",
  ["Save on the right"] = "«Сохранить» теперь справа",
  ["In the note window, Save is now on the far right and Cancel left of it. Cancel closes without saving."] =
    "В окне заметки кнопка «Сохранить» теперь крайняя справа, а «Отмена» — слева от нее. «Отмена» закрывает окно без сохранения.",
  ["Addon list on the minimap"] = "Список модификаций у миникарты",
  ["Player Codex is also listed behind the small button with a number at the minimap's top right. Addons that gather minimap buttons now take its button too."] =
    "Player Codex теперь есть и в списке за маленькой кнопкой с числом в правом верхнем углу миникарты. Модификации, собирающие кнопки миникарты, теперь забирают и его кнопку.",
  ["No lost notes"] = "Заметки не теряются",
  ["Closing a note with unsaved changes now asks first, so a misclick on Cancel loses nothing."] =
    "При закрытии заметки с несохраненными изменениями теперь появляется вопрос. Случайное нажатие «Отмена» больше ничего не сотрет.",
  -- 1.2.0 (TASK-051): its news
  ["Rate your group"] = "Оцените группу",
  ["When someone leaves your party after 5 minutes, or you remove them, a line in chat asks if you want to rate them. Turn it off in Options."] =
    "Когда кто-то покидает группу через 5 минут или вы его исключаете, строка в чате предложит его оценить. Отключить это можно в параметрах.",
  -- 1.2.1 (TASK-052): its news
  ["Rate with Save"] = "Оценка с сохранением",
  ["[Rate] for one player opens the note window. For several, pick each rating, then click Save."] =
    "[Оценить] для одного игрока открывает окно заметки. Для нескольких выберите каждую оценку, затем нажмите «Сохранить».",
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
  ["Use the full name, for example /charactercodex Thrall Doomhammer."] =
    "Укажите полное имя, например /charactercodex Thrall Doomhammer.",
  ["What should you remember about them?"] = "Что вы хотите запомнить об этом игроке?",
  ["%s %s: show what's new"] = "%s %s: показывает, что нового",
  ["A short tour"] = "Краткий обзор",
  ["Group Finder"] = "Поиск группы",
  ["Ratings during PvP"] = "Оценки в PvP",
  ["In PvP matches and while Blizzard restricts addons, ratings in chat and in the lists pause and come back when it ends. Your notes stay, and Codex Note still works."] =
    "В PvP-матчах и пока Blizzard ограничивает модификации оценки в чате и списках приостанавливаются, а после снова видны. Ваши заметки сохраняются, а «Заметка в атласе» по-прежнему работает.",
  -- TASK-043: 1.0.0's fifth news item (its title reuses "Import from other addons")
  ["iWillRemember, Global Ignore List, Blacklist Warden and Personal Player Notes: Options > AddOns > Player Codex > Import from."] =
    "iWillRemember, Global Ignore List, Blacklist Warden и Personal Player Notes: Параметры > Модификации > Player Codex > Импорт из.",
  ["Paused in battlegrounds and arenas. Back when you leave."] =
    "Приостановлено на полях боя и аренах. Заработает снова, когда вы выйдете.",
  ["New to Player Codex, or want a refresher? /charactercodex tour, or Show the tour in Options."] =
    "Впервые пользуетесь Player Codex или хотите освежить память? /charactercodex tour или «Показать обзор» в разделе «Параметры».",
  ["Player lists"] = "Списки игроков",
  ["Ratings now show in /who, Recent Allies and your guild's member list too. Hover a name to read your note."] =
    "Теперь оценки видны и в /who, в списке «Недавние союзники» и в списке членов вашей гильдии. Наведите курсор на имя, чтобы прочитать заметку.",
  ["Version %s"] = "Версия %s",
  ["What's new in Player Codex"] = "Что нового в Player Codex",
  ["Your ratings show next to names in the Group Finder; hover a name for your note. Right-click a group or an applicant and choose Codex Note."] =
    "Ваши оценки видны рядом с именами в поиске группы; наведите курсор на имя, чтобы увидеть заметку. Щелкните правой кнопкой по группе или кандидату и выберите «Заметка в атласе».",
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
