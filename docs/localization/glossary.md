# Player Codex localization glossary

Player Codex ships in all 11 WoW client locales: enUS (the source text) and the 10 tables in
`PlayerCodex/Locales/` (deDE, frFR, esES/esMX, ptBR, itIT, ruRU, koKR, zhCN, zhTW). enGB and
ptPT clients get English.

## Source

Every term below is Blizzard's own text for that locale where one exists: the GlobalStrings
table, one CSV per locale from `https://wago.tools/db2/GlobalStrings/csv?locale=<code>`
(retail 12.1.x, the engine WoW Forever runs on). Each row names the GlobalStrings tag, and
where the client's UI source uses it, the file:line under `Interface/AddOns`. Only single
terms are taken; no Blizzard file is part of this repository. Where no tag holds the term,
the row says "no Blizzard term" and the choice is explained below.

## Per-locale conventions

All locales: sentence case; no exclamation mark (`!`, `¡`, `！`; the checker fails on them);
restrictions are explained plainly with the recovery promise and never blame the player;
placeholders are kept, positional `%N$` only where word order needs it (CJK dates).

| Locale | Address | Typography | Plural forms |
|---|---|---|---|
| deDE | "Ihr/Euch/Euer", capitalised, as the client writes it (CONFIRM_DELETE_EQUIPMENT_SET); infinitive buttons and labels | nouns capitalised mid-sentence; dates "21. Nov. 2026" | one, other |
| frFR | "vous" | U+00A0 before `:` `?` `;` and in "mythique +" (NOTE_COLON "Note :"); apostrophe `’`; "note" is feminine | one (0 and 1), other |
| esES (shared) | "tú" | `¿…?` | one, other |
| esMX | as esES | overrides only where the esMX client's term differs: Accesorios, calabozo mítico+, ícono, agregar, reporte, descripciones emergentes, encuentro contra un jefe | one, other |
| ptBR | "você" | "%s atrás" (RECENT_ALLY_INTERACTION_TIME_FORMAT), "Exibir" for Show | one (0 and 1), other |
| itIT | "tu" | straight apostrophe ("Quest'azione") | one, other |
| ruRU | "вы", lower case | «…» around a term; "е" for "ё" (the client writes "несохраненные"); a name stays nominative after a noun in apposition ("о персонаже %s") | one, few, many |
| koKR | polite "-습니다/-세요" | labels are nouns; a noun after a slot ("%s 항목을") so no particle depends on the name | other |
| zhCN, zhTW | — | full-width `：，。？（）`; measure words 条 / 則; no space between Chinese characters | other |

The whisper “inv” on the welcome card (TASK-038) is the player's own word, quoted the way each
locale quotes: de „inv“, fr «\194\160inv\194\160» (no-break spaces inside), es «inv», pt and it
“inv”; ruRU «инв», the word Russian players type; koKR “초대” and zhCN “组我” / zhTW 「組我」, the
invite request players of those clients whisper (no Latin letters there).

The French no-break space is written `\194\160` in the Lua files, so it shows in review. The
slash reply prefix is a key of its own (`%s:@@a slash reply's prefix: …`) so French writes
"Player Codex :".

## Names that stay as written

Player Codex (the addon: list title, chat prefix, tooltip source line, `## Title-<code>`),
Character Notes and Chattynator (other addons), Thrall Doomhammer (the example name),
`/charactercodex`, `/reload` (SLASH_RELOAD1 or 2 is `/reload` in all 11 locales), and
Blizzard in the Latin locales and ruRU (koKR and zh write 블리자드 / 暴雪, as their
GlobalStrings do). Never translated: player names, comments, class and race names, stock
menu entries; the debug report's restriction identifiers (Combat, Encounter, Map, Chat).
The welcome card's example names, Kaelthorn and Mirelle (TASK-038), are invented and stay as
written in every locale; they are not keys.
The import sources (TASK-040): Character Notes, iWillRemember, Global Ignore List, Blacklist
Warden and Personal Player Notes are addons' names, shown as written in every locale and never
keys: they reach a text only as its `%s` ("Import from %s", "%d notes found in %s", "Found %d
notes in %s.", "%s isn't loaded. …", "%s isn't available on this version of the game."), so a
translation keeps the `%s` and builds its grammar around it (ko writes "%s 애드온이" where a
particle would depend on the name; pt "O %s"). The one exception (TASK-043): 1.0.0's news line
"iWillRemember, Global Ignore List, Blacklist Warden and Personal Player Notes: Options > AddOns >
Player Codex > Import from." names the four new sources in its key; every locale keeps the names as
written (`LC.NAMES`), lists them with its own "and" (ko 및, zh 、 and 和), and writes the path with
the client's Options and AddOns menus and the block's own "Import from" label.

## Terms

| Term | deDE | frFR | es [esMX] | ptBR | itIT | ruRU | koKR | zhCN | zhTW | Source |
|---|---|---|---|---|---|---|---|---|---|---|
| Save / Cancel | Speichern / Abbrechen | Enregistrer / Annuler | Guardar / Cancelar | Salvar / Cancelar | Salva / Annulla | Сохранить / Отмена | 저장 / 취소 | 保存 / 取消 | 儲存 / 取消 | SAVE (Blizzard_UIPanels_Game/Mainline/PaperDollFrame.xml:599), CANCEL (Blizzard_Communities/CommunitiesStreams.xml:166) |
| Delete | Löschen | Supprimer (DELETE "Suppr." in full) | Eliminar | Excluir | Elimina | Удалить | 삭제 | 删除 | 刪除 | DELETE (CommunitiesStreams.xml:160) |
| Okay | OK | OK | Aceptar | Ok | OK | ОК | 확인 | 确定 | 確定 | OKAY (Blizzard_Settings_Shared/Blizzard_Dialogs.lua:72) |
| yes / no / none / unknown | ja/nein/keine/unbekannt | oui/non/aucun/inconnu | sí/no/ninguno/desconocido | sim/não/nenhum/desconhecido | sì/no/nessuno/sconosciuto | да/нет/нет/неизвестно | 예/아니요/없음/알 수 없음 | 是/否/无/未知 | 是/否/無/未知 | YES (Blizzard_UIPanels_Game/Mainline/BankFrame.lua:138), NO, NONE, UNKNOWN (Blizzard_Communities/GuildInfo.lua:172); lower-cased |
| Note (field) | Notiz | Note | Nota | Nota | Nota | Заметка | 쪽지 | 备注 | 註記 | LABEL_NOTE, NOTE_COLON (Blizzard_Communities/GuildRoster.xml:51), SET_NOTE (Blizzard_UnitPopupShared/UnitPopupSharedButtonMixins.lua:586) |
| codex (the addon's book) | Kodex | codex | códice | códice | diario | атлас | 도감 | 手册 | 手冊 | ENCOUNTER_JOURNAL / PET_JOURNAL / PET_BATTLE_TRAP_ERR_5 (fr, it, ru, ko, zh); de SOCIAL_CONTRACT_TITLE_BAR "Verhaltenskodex" (spelling); es/pt: no Blizzard term (see below) |
| Standing | Einstellung | État | Valoración | Avaliação | Valutazione | Отношение | 관계 | 关系 | 關係 | STANDING (Blizzard_UIPanels_Game/Mainline/ReputationFrame.xml:100); es/pt/it: no fitting term (see below) |
| Positive / Neutral / Negative | Positiv / Neutral / Negativ | Positif / Neutre / Négatif | Positivo / Neutral / Negativo | Positivo / Neutro / Negativo | Positivo / Neutrale / Negativo | Хорошее / Нейтральное / Плохое | 긍정적 / 중립적 / 부정적 | 正面 / 中立 / 负面 | 正面 / 中立 / 負面 | FACTION_STANDING_LABEL4 (built in Blizzard_FrameXMLUtil/Mainline/ReputationUtil.lua:26), COLORBLIND_NEUTRAL (pt, ko); ru Positive/Negative: GMSURVEYRATING4 / GMSURVEYRATING1 (see Layout shortenings); other locales: Positive/Negative have no Blizzard term |
| Good / Neutral / Bad (rating word, `@@rating word`) | Gut / Neutral / Schlecht | Bon / Neutre / Mauvais | Bueno / Neutral / Malo | Bom / Neutro / Ruim | Buono / Neutrale / Pessimo | Хорошо / Нейтрально / Плохо | 좋음 / 중립 / 나쁨 | 优秀 / 中立 / 较差 | 良好 / 中立 / 差 | GMSURVEYRATING4 (Good), GMSURVEYRATING2 (de, zh Bad), GMSURVEYRATING1 (fr, pt, it, ru Bad), FACTION_STANDING_LABEL4 (Neutral; ko 중립 from 중립적), COLORBLIND_NEUTRAL (pt); es and it in the masculine, as the status labels; ru the gender-free adverb roots of GMSURVEYRATING4/1. A short word, kept apart from the status label by its context (TASK-025) |
| ratings ("Chat ratings paused") | Chat-Bewertungen | Évaluations de discussion | Valoraciones del chat | Avaliações do bate-papo | Valutazioni della chat | Оценки в чате | 대화 평가 | 聊天评价 | 對話評價 | the restriction strip since TASK-025: the marker may be an icon or a word, so the strip names ratings, not icons; no Blizzard term |
| Status / Active / Options | Status / Aktiv / Optionen | État / Actif / Options | Estado / Activo / Opciones | Status / Ativo / Opções | Stato / Attivo / Opzioni | Статус / Активно / Параметры | 상태 / 활성화 / 설정 | 状态 / 激活 / 选项 | 狀態 / 已啟動 / 選項 | STATUS, CONTRIBUTION_ACTIVE, OPTIONS, GAMEMENU_OPTIONS |
| Search / Import | durchsuchen / Importieren | Rechercher / Importer | Buscar / Importar | Procurar / Importar | Cerca / Importa | Поиск / Импорт | 검색 / 가져오기 | 搜索 / 导入 | 搜尋 / 匯入 | SEARCH (Blizzard_Communities/ClubFinder.xml:1155), HOUSING_BLUEPRINT_COLLECTION_IMPORT |
| Level %d | Stufe %d | Niveau %d | Nivel %d | Nível %d | Livello %d | %d-й уровень | %d 레벨 | 等级 %d | 等級%d | LEVEL_GAINED; ru TOOLTIP_UNIT_LEVEL "%s-й уровень" |
| today / %s ago | heute / vor %s | aujourd’hui / il y a %s | hoy / hace %s | hoje / %s atrás | oggi / %s fa | сегодня / %s назад | 오늘 / %s 전 | 今日 / %s前 | 今天 / %s以前 | COMMUNITIES_CALENDAR_TODAY (Blizzard_FrameXMLUtil/CalendarUtil.lua:20), RECENT_ALLY_INTERACTION_TIME_FORMAT (Blizzard_RecentAllies/Blizzard_RecentAlliesTemplates.lua:205) |
| day forms, compact | Tag:Tagen, T. | jour(s), j | día(s), d | dia(s), d | giorno/i, g | день:дня:дней, д. | 일 | 天 | 天 | LASTONLINE_DAYS (Blizzard_FriendsFrame/Mainline/FriendsListUtil.lua:288), DAY_ONELETTER_ABBR |
| PvP match | PvP-Schlacht | combat en JcJ | partida JcJ | partida JxJ | scontro PvP | PvP-матч | 플레이어 간 전투 | PvP比赛 | PvP比賽 | TALENT_TOOLTIP_ADD_REST_ERROR_PVP |
| Mythic+ dungeon | Dungeon auf Mythisch+ | donjon mythique\194\160+ | mazmorra mítica+ [calabozo mítico+] | masmorra Mítica+ | spedizione Mitica+ | подземелье с ключом «Эпохальный+» | 신화+ 던전 | 史诗钥石地下城 | 傳奇鑰石難度地城 | GUILD_CHALLENGE_TYPE5; PLAYER_DIFFICULTY_MYTHIC_PLUS (Blizzard_FrameXMLUtil/Mainline/DifficultyUtil_Base.lua:34) |
| boss encounter | Bosskampf | combat de boss | encuentro con jefe [encuentro contra un jefe] | luta com o chefão | scontro con un boss | бой с боссом | 우두머리 전투 | 首领战 | 首領遭遇戰 | HUD_EDIT_MODE_ENCOUNTER_EVENTS_DISABLED_TOOLTIP, BOSS |
| chat | Chat | discussion | chat | bate-papo | chat | чат | 대화 | 聊天 | 對話 | CHAT |
| restricted | eingeschränkt | restreint | restringido | restrito | limitato | ограничения | 제한 | 受限 | 管制 | CHAT_MSG_RESTRICTED (Blizzard_ChatFrameBase/Shared/ChatTypeInfoConstants.lua:183), ERR_HAS_RESTRICTION |
| AddOns list / addons | Addon-Liste / Addons | liste des add-ons / add-ons | lista de addons / addons [Accesorios] | lista de AddOns / AddOns | elenco add-on / add-on | список модификаций / модификации | 애드온 목록 / 애드온 | 插件列表 / 插件 | 插件列表 / 插件 | ADDON_LIST, ADDONS |
| tooltips / icons | Tooltips / Symbole | bulles d’aide / icônes | descripciones [descripciones emergentes] / iconos [íconos] | dicas / ícones | descrizioni / icone | подсказки / значки | 툴팁 / 아이콘 | 提示信息 / 图标 | 提示資訊 / 圖示 | HUD_EDIT_MODE_SETTING_COOLDOWN_VIEWER_SHOW_TOOLTIPS, TARGET_TOOLTIP_OPTION, HUD_EDIT_MODE_SETTING_DAMAGE_METER_SHOW_SPEC_ICON |
| right-click … portrait … name in chat | mit der rechten Maustaste … Porträt | clic droit … portrait | haz clic derecho … retrato | clique com o botão direito … retrato | clicca col pulsante destro … ritratto | щелкните правой кнопкой … портрету | 마우스 오른쪽 클릭 … 초상화 | 右键点击 … 头像 | 右鍵點擊 … 頭像 | HELPFRAME_REPORT_PLAYER_TEXT1 |
| unsaved changes | nicht gespeicherte Änderungen | modifications non enregistrées | cambios sin guardar | alterações não salvas | modifiche non salvate | несохраненные изменения | 저장하지 않은 변경 사항 | 未保存的改动 | 尚未儲存的變更 | HUD_EDIT_MODE_UNSAVED_CHANGES |
| "Delete X %s?" shape | … löschen? | Supprimer … %s ? | ¿Eliminar … %s? | Excluir … %s? | Eliminare … %s? | Удалить … "%s"? | %s … 삭제하시겠습니까? | 删除…%s吗？ | 刪除…%s嗎？ | CONFIRM_DELETE_EQUIPMENT_SET (shown at PaperDollFrame.xml:309) |
| missing / Debug | fehlt / Debug | manquant / débogage | falta / depuración | ausente / depuração | mancante / debug | отсутствует / отладка | 없음 / 디버그 | 缺少 / 调试 | 缺少 / 偵錯 | ADDON_MISSING, BINDING_HEADER_DEBUG (Blizzard_FrameXML/Bindings_Standard.xml:1443), DEBUG_BUILD |
| character / player | Charakter / Spieler | personnage / joueur | personaje / jugador | personagem / jogador | personaggio / giocatore | персонаж / игрок | 캐릭터 / 플레이어 | 角色 / 玩家 | 角色 / 玩家 | CHARACTER, PLAYER |
| /reload, Blizzard | kept | kept | kept | kept | kept | kept | /reload, 블리자드 | /reload, 暴雪 | /reload, 暴雪 | SLASH_RELOAD1/2; GlobalStrings counts (D3) |
| leader (Group Finder tooltip, after the leader's name) | Anführer | responsable | líder | líder | capogruppo | лидер | 파티장 | 队长 | 隊長 | LFG_LIST_TOOLTIP_LEADER; lower-cased mid-line, German keeps its capital (TASK-027) |
| and %d more (noted players beyond five) | und %d weiterer / und %d weitere | et %d autre / et %d autres | y %d más | e mais %d | e %d altro / e altri %d | и еще %d | 외 %d명 | 还有%d人 | 還有%d人 | LFG_LIST_AND_MORE without its trailing dots (de, fr, es, pt, it, ru); ko "%d명 더 대기 중…" means waiting and zh "更多%d……" / "還有%d個…" count things, so ko and zh say "and %d people" (TASK-027) |
| Hidden names (Group Finder menu: the disabled entry for unreadable names) | Verborgene Namen | Noms masqués | Nombres ocultos | Nomes ocultos | Nomi nascosti | Скрытые имена | 숨겨진 이름 | 隐藏的名字 | 隱藏的名稱 | no Blizzard term; "hidden" and "name" as the hidden-name reason translates them (verbirgt den Namen, masque le nom, oculta el nombre, oculta o nome, nasconde il nome, скрывает имя, 이름을 숨깁니다, 隐藏…名字, 隱藏…名稱) (TASK-033) |
| Group Finder | Dungeonbrowser | recherche de groupe | buscador de grupos | Localizador de Grupos | ricerca gruppi | поиск группы | 파티 찾기 | 队伍查找器 | 隊伍搜尋器 | DUNGEONS_BUTTON, HUD_EDIT_MODE_GROUP_FINDER_LABEL (zhTW's 尋求組隊 is the edit-mode label; the button's 隊伍搜尋器 is used) |
| Show (a setting) | anzeigen | Afficher | Mostrar | Exibir | Mostra | Показывать | 표시 | 显示 | 顯示 | SHOW |
| My own words (rating words) | Eigene Wörter | Mes propres mots | Mis propias palabras | Minhas próprias palavras | Parole mie | Свои слова | 직접 입력한 단어 | 自定义文字 | 自訂文字 | CUSTOM (zh); no Blizzard term elsewhere |
| player lists (Recent Allies, /who, the guild roster) | Spielerlisten | listes de joueurs | listas de jugadores | listas de jogadores | elenchi dei giocatori | списки игроков | 플레이어 목록 | 玩家列表 | 玩家列表 | no single tag: PLAYER with the list word of WHO_LIST ("Lista de jogadores", "Список игроков", 名单列表/名單列表) and FRIENDS_LIST ("Kontaktliste", "Liste de contacts", "Elenco amici", 친구 목록) |
| Skip | Überspringen | Passer | Saltar [Omitir] | Pular | Salta | Пропустить | 건너뛰기 | 跳过 | 跳過 | RENOWN_LEVEL_UP_SKIP_BUTTON (SKIP is "Hold to Skip": a hold prompt, not a button) (TASK-038) |
| Next | Weiter | Suivant | Siguiente | Próximo | Avanti | Далее | 다음 | 下一页 | 下一步 | NEXT (de, it, ru, ko), HOUSING_BLUEPRINT_IMPORT_INPUT_NEXT_BUTTON (fr, es, pt, zh: NEXT is cut short there, "Suiv.") (TASK-038) |
| tour (the guided tour) | Rundgang | visite | recorrido | guia | visita guidata | обзор | 둘러보기 | 导览 | 導覽 | no Blizzard term: SHOW_TUTORIALS names Blizzard's own tutorials; "tour" itself would be English left in the Latin locales (TASK-038) |
| Start tour | Rundgang starten | Commencer la visite | Empezar el recorrido | Iniciar o guia | Inizia la visita guidata | Начать обзор | 둘러보기 시작 | 开始导览 | 開始導覽 | the tour row with the locale's start verb (TASK-038) |
| Show the tour | Rundgang anzeigen | Afficher la visite | Mostrar el recorrido | Exibir o guia | Mostra la visita guidata | Показать обзор | 둘러보기 표시 | 显示导览 | 顯示導覽 | SHOW with the tour row (TASK-038) |
| Import from (the label before the import dropdown) | Importieren aus | Importer depuis | Importar de | Importar de | Importa da | Импорт из | 가져올 애드온 | 导入来源 | 匯入來源 | Import (HOUSING_BLUEPRINT_COLLECTION_IMPORT) with the locale's "from"; ko and zh name the source ("the addon to import from", "import source"), their word order puts "from" after the name (TASK-040) |
| addons (the import block: "Import from other addons", "another notes addon") | Addons / Notiz-Addon | add-ons | addons [accesorios] | AddOns | add-on | модификации | 애드온 | 插件 | 插件 | ADDONS, as the AddOns list row; esMX "Accesorios" lower-cased mid-sentence (TASK-040) |
| active in the game (the "?" hint: other addons must be active during the import) | im Spiel aktiv | actifs dans le jeu | activos en el juego | ativos no jogo | attivi nel gioco | включены в игре | 게임에서 활성화되어 | 在游戏中处于启用状态 | 在遊戲中處於啟用狀態 | no Blizzard term; ru "включены" and zh "启用/啟用" are the AddOns list's enable verb (ADDON_LIST "Включить", 启用) (TASK-040) |
| duplicates (preview: "%d duplicates will be skipped.") | Duplikat / Duplikate | doublon(s) | duplicado(s) | duplicata(s) | duplicato / duplicati | дубликат | 중복된 쪽지 | 重复项 | 重複項目 | no Blizzard term; each locale's existing "skipped" verb from "%d you already have will be skipped." (übersprungen, ignoré(e)(s), omitir, ignorada(s), saltare, пропустить, 건너뜁니다, 跳过 / 略過) (TASK-040) |
| unreadable entries | nicht lesbare Einträge | entrées illisibles | entradas ilegibles | entradas ilegíveis | voci illeggibili | нечитаемые записи | 읽을 수 없는 항목 | 无法读取的条目 | 無法讀取的項目 | no Blizzard term; "unreadable" as the old summary's "nicht lesbar", "illisible", "ilegible", "ilegível", "illeggibile", "не читается", "읽을 수 없", "无法读取", "無法讀取" (TASK-040) |
| from other players (notes another player wrote) | Notizen anderer Spieler | notes d’autres joueurs | notas de otros jugadores | notas de outros jogadores | note di altri giocatori | заметки других игроков | 다른 플레이어의 쪽지 | 来自其他玩家的备注 | 來自其他玩家的註記 | PLAYER as in "character / player" (TASK-040) |
| ignored players without a note | ignorierte Spieler ohne Notiz | joueurs ignorés sans note | jugadores ignorados sin nota | jogadores ignorados sem nota | giocatori ignorati senza nota | игнорируемые игроки без заметки | 쪽지가 없는 차단한 플레이어 | 没有备注的已屏蔽玩家 | 沒有註記的已忽略玩家 | IGNORED ("Ignoriert", "Ignoré", "Ignorado", "Ignorado", "Ignorato", "Игнорируются", 차단, 已屏蔽, 已忽略) and IGNORE (차단, 屏蔽, 忽略); fr says "écarté" for skipped here, so the line never reads "ignoré … ignoré" (TASK-040) |
| Show ratings in player lists | Bewertungen in Spielerlisten anzeigen | Afficher les évaluations dans les listes de joueurs | Mostrar valoraciones en las listas de jugadores | Exibir avaliações nas listas de jogadores | Mostra valutazioni negli elenchi dei giocatori | Показывать оценки в списках игроков | 플레이어 목록에 평가 표시 | 在玩家列表中显示评价 | 在玩家列表中顯示評價 | SHOW and "ratings" as in "Show ratings in chat", with the row above |
| Recent Allies (Retail's list) | Kürzliche Verbündete | alliances récentes | Aliados recientes | Aliados recentes | Alleati recenti | Недавние союзники | 최근 동료 | 近期往来 | 近期盟友 | SOCIAL_UI_RECENT_ALLIES_TAB_NAME, CONTACTS_RECENT_ALLIES_TITLE; fr lower-case mid-line as SOCIAL_LOCATION_VISIBILITY_FRIEND_GUILD_ALLIES (TASK-044) |
| guild member list | Mitgliederliste Eurer Gilde / Gildenliste | liste des membres de votre guilde | lista de miembros de tu hermandad | lista de integrantes da sua guilda | elenco dei membri della tua gilda | список членов вашей гильдии | 길드 명단 | 公会成员名单 | 公會名冊 | GUILD_ROSTER (ko, zh as written; the others GUILD with the list word) (TASK-044) |
| /who | /who | /who | /who | /who | /who | /who | /who | /who | /who | SLASH_WHO2 "/who" in every client (SLASH_WHO1 is the localized alias: /кто, /누구, /查询); kept as a name (LC.NAMES) (TASK-044) |
| What's new / Version | Neu in … / Version | Nouveautés de … / Version | Novedades de … / Versión | Novidades do … / Versão | Novità di … / Versione | Что нового в … / Версия | … 새 소식 / 버전 | … 新内容 / 版本 | … 新功能 / 版本 | SPLASH_NEW_HEADER (es, fr, it, ru, zhCN), VERSION; de and fr keep "Version" (KEEP) (TASK-044) |
| ratings pause in PvP (What's new item, step 6) | PvP-Schlachten / pausieren | combats en JcJ / suspendues | partidas JcJ / se pausan | partidas JxJ / pausam | scontri PvP / si fermano | PvP-матчах / приостанавливаются | 플레이어 간 전투 / 잠시 멈추고 | PvP比赛 / 暂停 | PvP比賽 / 暫停 | the "PvP match" row of each table (restriction names); fr avoids "pause" (English left) (TASK-044, the owner's 2026-12-05 sentence) |
| battlegrounds and arenas | Schlachtfeldern und Arenen | champs de bataille et arènes | campos de batalla y la arena | campos de batalha e a arena | campi di battaglia e arene | поля боя и арены | 전장과 투기장 | 战场和竞技场 | 戰場和競技場 | BATTLEGROUNDS, ARENA; es and pt the singular "la arena"/"a arena" (the plural is English left) (TASK-044) |

Short month names (no GlobalStrings term; CLDR abbreviated format):
- de: Jan. Feb. März Apr. Mai Juni Juli Aug. Sept. Okt. Nov. Dez.
- fr: janv. févr. mars avr. mai juin juil. août sept. oct. nov. déc.
- es: ene feb mar abr may jun jul ago sept oct nov dic
- pt: jan. fev. mar. abr. mai. jun. jul. ago. set. out. nov. dez.
- it: gen feb mar apr mag giu lug ago set ott nov dic
- ru (genitive): янв. февр. мар. апр. мая июн. июл. авг. сент. окт. нояб. дек.
- ko: 1월…12월
- zh: 1月…12月

## Choices without a Blizzard term

- **codex** (the addon's book): fr, it, ru, ko and zh use Blizzard's own word for a journal
  (ENCOUNTER_JOURNAL "Codex des donjons", PET_BATTLE_TRAP_ERR_5 "votre codex" / "il tuo
  diario" / "ваш атлас", "애완동물 도감", "宠物手册"); de "Kodex" follows the spelling of
  SOCIAL_CONTRACT_TITLE_BAR "Verhaltenskodex". es "guía" and pt "almanaque" do not read as a
  book of notes, so es and pt use the standard word "códice".
- **Standing**: es and it STANDING "Prestigio" and pt "Situação atual" mean prestige and
  situation, so those use rating words: "Valoración", "Valutazione", "Avaliação".
- **Positive / Negative**: no Blizzard term; plain adjectives. Neutral is
  FACTION_STANDING_LABEL4, except ptBR (reputation-only "Tolerado"; COLORBLIND_NEUTRAL
  "Neutro" instead) and ruRU (adjectives agreeing with "Отношение").
- **chat lockdown** and **restricted area**: no tag; built from CHAT and CHAT_MSG_RESTRICTED.
- Two phrasings avoid an English look-alike: it "mantenute invariate" (not "così come
  sono": "come"), de "Link-Rahmen" (not "Hyperlink-Rahmen").
- **"%s isn't available on this version of the game."** (TASK-040, a disabled import entry such
  as iWillRemember on Retail): "version of the game" has no tag of its own; fr keeps "version du
  jeu" as ADDONS_OUT_OF_DATE writes it ("une nouvelle version du jeu", a KEEP entry), de
  "Spielversion", the others their plain word. The addon's name stays as written in the `%s`.
- **"Nothing new to import."** (TASK-040) is the first sentence of the existing "Nothing new to
  import. All %d notes are already in your codex." in each locale, cut where it ends.

## Layout shortenings (TASK-020's layout specs, run with every real table)

TASK-020's `layout.profiles()` runs `spec/addon/layout_spec.lua` with each `Locales/<code>.lua`.
A failure is fixed in the translation, never in the layout.

- **ruRU Positive / Negative**: "Положительное" / "Отрицательное" (13 letters each) made the
  chat hover's second line (status label, 20 units of gap, "изменено: <date>") 270.8 wide
  against the tooltip's 268 (LH1, a note edited 400 days ago). Now "Хорошее" / "Плохое":
  Blizzard's own rating words, GMSURVEYRATING4 "Хорошая" (Good) and GMSURVEYRATING1
  "Плохое" (Bad), "Хорошее" being the neuter of the first so that the three labels agree
  with "Отношение" and with "Нейтральное" as before. Same plain meaning (a good or bad
  opinion of the player), 7 letters each, about 40 units narrower, which also leaves the
  88-unit status button of the note window and the list rows more room. Negative did not fail
  in a spec (the specs hover a positive note) but had the same width, so it changed with it.

## Words a translation shares with English

The checker fails on any English word of four letters or more left in a Latin-script
translation, and on any Latin letter in ruRU, koKR, zhCN and zhTW, unless the `KEEP` list in
`spec/addon/locale_keys_spec.lua` names it with its source (a Blizzard tag such as STATUS
deDE "Status", or a native word of the same spelling). An entry no translation needs fails,
so the list is always exactly what the tables use.

## Corrections

Native-speaker fixes are welcome. Change this glossary first, then the locale file; the
checker (`busted spec/addon/locale_keys_spec.lua spec/addon/locale_wiring_spec.lua`) guards
both: every key present, placeholders and plural forms intact, no English left, no
exclamation mark.
