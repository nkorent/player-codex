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
  ["%d notes"] = { one = "%d заметка", few = "%d заметки", many = "%d заметок" },
  ["%d notes found in Character Notes"] = {
    one = "В Character Notes найдена %d заметка",
    few = "В Character Notes найдено %d заметки",
    many = "В Character Notes найдено %d заметок",
  },
  ["%d weeks ago"] = { one = "%d неделю назад", few = "%d недели назад", many = "%d недель назад" },
  ["%d will be imported."] = {
    one = "Будет импортирована %d заметка.",
    few = "Будут импортированы %d заметки.",
    many = "Будет импортировано %d заметок.",
  },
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
  ["Character Notes isn't loaded. Enable it in the AddOns list, type /reload, then import."] =
    "Character Notes не загружен. Включите его в списке модификаций, введите /reload, затем импортируйте.",
  ["Chat locked (cached): %s"] = "Чат заблокирован (кэш): %s",
  ["Chat ratings paused: %s. Back when it ends."] = "Оценки в чате приостановлены: %s. Вернутся после окончания.",
  ["Chattynator is loaded without its hyperlink frame: no note on hover there"] =
    "Chattynator загружен без своей рамки ссылок: там заметка при наведении не показывается",
  ["Client: %s (build %s, interface %s)"] = "Клиент: %s (сборка %s, интерфейс %s)",
  ["Codex Note"] = "Заметка в атласе",
  ["Commands:"] = "Команды:",
  ["Copy notes and ratings from Character Notes. Notes you already have in Player Codex are never overwritten."] =
    "Перенесите заметки и оценки из Character Notes. Заметки, которые уже есть в Player Codex, никогда не " ..
      "перезаписываются.",
  ["Dec@@short month name"] = "дек.",
  ["Delete"] = "Удалить",
  ["Delete note"] = "Удалить заметку",
  ["Delete your note on %s?"] = "Удалить вашу заметку о персонаже %s?",
  ["Discard"] = "Сбросить",
  ["Discard your unsaved changes to %s?"] = "Сбросить несохраненные изменения в заметке о персонаже %s?",
  ["Don't get fooled twice."] = "Не дайте обмануть себя дважды.",
  ["Done? Save."] = "Готово? Сохраните.",
  ["Edit Codex Note"] = "Изменить заметку в атласе",
  ["Feb@@short month name"] = "февр.",
  ["Found %d notes in Character Notes."] = {
    one = "Найдена %d заметка в Character Notes.",
    few = "Найдено %d заметки в Character Notes.",
    many = "Найдено %d заметок в Character Notes.",
  },
  ["Full name unavailable here. Player Codex needs the full first and last name."] =
    "Полное имя здесь недоступно. Player Codex нужны имя и фамилия.",
  ["Good / Neutral / Bad"] = "Хорошо / Нейтрально / Плохо",
  ["Good@@rating word"] = "Хорошо",
  ["Hidden names"] = "Скрытые имена",
  ["How ratings look"] = "Вид оценок",
  ["Import"] = "Импорт",
  ["Import from Character Notes"] = "Импорт из Character Notes",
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
  ["Pick how you rate them."] = "Выберите, как вы его оцениваете.",
  ["Player Codex"] = "Player Codex",
  ["Player Codex debug"] = "Player Codex – отладка",
  ["Positive"] = "Хорошее",
  ["PvP match"] = "PvP-матч",
  ["Recent errors: %s"] = "Последние ошибки: %s",
  ["Restrictions: %s"] = "Ограничения: %s",
  ["Right-click any player, a name in chat or their portrait, and choose Codex Note."] =
    "Щелкните правой кнопкой по игроку, имени в чате или его портрету и выберите «Заметка в атласе».",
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
  ["Show the tour"] = "Показать обзор",
  ["Show word"] = "Показывать слово",
  ["Skip"] = "Пропустить",
  ["Skipped %d: already in your codex, duplicates or unreadable."] = {
    one = "Пропущена %d: уже в атласе, дубликат или не читается.",
    few = "Пропущены %d: уже в атласе, дубликаты или не читаются.",
    many = "Пропущено %d: уже в атласе, дубликаты или не читаются.",
  },
  ["Standing"] = "Отношение",
  ["Start tour"] = "Начать обзор",
  ["Status"] = "Статус",
  ["Stayed after the dungeon to help finish my quest."] =
    "Остался после подземелья, чтобы помочь мне закончить задание.",
  ["Their rating now shows next to their name in chat. Hover the name to read your note. All notes: /charactercodex. Settings: Options → AddOns → Player Codex."] =
    "Теперь его оценка видна в чате рядом с его именем. Наведите курсор на имя, чтобы прочитать заметку. Все заметки: /charactercodex. Настройки: Параметры → Модификации → Player Codex.",
  ["Took the caster ring as a rogue. Never group again."] =
    "Взял кольцо для заклинателей, играя разбойником. Больше никаких групп.",
  ["Turn on Show word to choose the words."] =
    "Включите «Показывать слово», чтобы выбрать слова.",
  ["Turn on a status filter to see notes."] = "Включите фильтр статуса, чтобы увидеть заметки.",
  ["Use the full name, for example /charactercodex Thrall Doomhammer."] =
    "Укажите полное имя, например /charactercodex Thrall Doomhammer.",
  ["What should you remember about them?"] = "Что вы хотите запомнить об этом игроке?",
  ["Write what you want to remember."] = "Напишите, что хотите запомнить.",
  ["%s %s: show what's new"] = "%s %s: показывает, что нового",
  ["A short tour"] = "Краткий обзор",
  ["Group Finder"] = "Поиск группы",
  ["It works in the Group Finder, /who, Recent Allies and your guild list too, and in every right-click menu. In PvP matches and while Blizzard restricts addons, ratings pause and come back when it ends."] =
    "Он работает и в поиске группы, /who, «Недавних союзниках» и списке вашей гильдии, а также в любом меню правой кнопки. В PvP-матчах и пока Blizzard ограничивает модификации оценки приостанавливаются, а после снова видны.",
  ["Ratings during PvP"] = "Оценки в PvP",
  ["In PvP matches and while Blizzard restricts addons, ratings in chat and in the lists pause and come back when it ends. Your notes stay, and Codex Note still works."] =
    "В PvP-матчах и пока Blizzard ограничивает модификации оценки в чате и списках приостанавливаются, а после снова видны. Ваши заметки сохраняются, а «Заметка в атласе» по-прежнему работает.",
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
