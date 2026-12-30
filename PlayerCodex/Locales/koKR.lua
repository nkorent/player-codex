local _, ns = ...
if not (ns.Locale and ns.Locale.code == "koKR") then return end

-- Korean (koKR). Terms follow Blizzard's Korean client (docs/localization/glossary.md).
-- Plural keys have one form: { other = ... }. Polite "-습니다" / "-세요"; labels are nouns.
-- A noun follows a slot ("%s 항목을") so no particle depends on the name.
ns.Locale.register("koKR", {
  ["%d %s %d@@a date: day, short month name and year"] = "%3$d년 %2$s %1$d일",
  ["%d %s@@a date: day and short month name"] = "%2$s %1$d일",
  ["%d days ago"] = { other = "%d일 전" },
  ["%d duplicates will be skipped."] = { other = "중복된 쪽지 %d개는 건너뜁니다." },
  ["%d from other players will be skipped."] = { other = "다른 플레이어의 쪽지 %d개는 건너뜁니다." },
  ["%d ignored players without a note will be skipped."] = { other = "쪽지가 없는 차단한 플레이어 %d명은 건너뜁니다." },
  ["%d notes"] = { other = "쪽지 %d개" },
  ["%d notes found in %s"] = { other = "%2$s에서 쪽지 %1$d개를 찾았습니다" },
  ["%d unreadable entries will be skipped."] = { other = "읽을 수 없는 항목 %d개는 건너뜁니다." },
  ["%d weeks ago"] = { other = "%d주 전" },
  ["%d will be imported."] = { other = "쪽지 %d개를 가져옵니다." },
  -- 1.3.0 (TASK-053): the conflict rule and its pages
  ["%d you rate better: you choose."] = { other = "더 좋게 평가한 %d명: 직접 선택하세요." },
  ["You:"] = "나:",
  ["%s:"] = "%s:",
  ["Keep mine"] = "내 것 유지",
  ["Take theirs"] = "상대 것 사용",
  ["Rating"] = "평가",
  ["Skip all"] = "모두 건너뛰기",
  -- 1.3.0 (TASK-053): the sender's share line
  ["%s declined."] = "%s 님이 거절했습니다.",
  ["No answer from %s."] = "%s 님의 응답이 없습니다.",
  ["No answer from your party."] = "파티의 응답이 없습니다.",
  ["Offered to %s."] = "%s 님에게 제안했습니다.",
  ["Offered to your party."] = "파티에 제안했습니다.",
  ["Shared with %s."] = "%s 님과 공유했습니다.",
  ["Sharing stopped: %s is offline."] = "공유 중단: %s 님이 접속을 종료했습니다.",
  ["Sharing with %s: %d / %d"] = "%s 님과 공유 중: %d / %d",
  -- 1.3.0 (TASK-053): the toggle and the news
  ["Accept shared notes"] =
    "공유된 쪽지 받기",
  ["Share your notes with other players"] =
    "다른 플레이어와 쪽지 공유",
  ["Open the list of your notes and click Share… to send the notes it shows to your party or to one player. They get an offer and decide whether to take your notes. If you rate a player worse than they do, they are asked which rating to keep."] =
    "쪽지 목록을 열고 공유…를 클릭하면 표시된 쪽지를 파티나 한 플레이어에게 보냅니다. 받는 쪽은 제안을 받고 쪽지를 받을지 정합니다. 내가 어떤 플레이어를 받는 쪽보다 낮게 평가했다면, 어느 평가를 남길지 받는 쪽에 묻습니다.",
  ["Imports ask before changing a rating"] =
    "평가를 바꾸기 전에 묻는 가져오기",
  ["When an import would give a player a worse rating than yours, Player Codex now asks you first, one player at a time. You decide whether to keep your rating or take the new one. If the import rates a player the same as you or better, your note stays as it is."] =
    "가져오기가 플레이어를 내 평가보다 낮게 평가하려고 하면, Player Codex가 이제 플레이어마다 하나씩 먼저 묻습니다. 내 평가를 유지할지 새 평가를 받을지 직접 정합니다. 가져오기가 나와 같거나 더 좋게 평가하면 쪽지는 그대로 유지됩니다.",
  -- 1.3.1 (TASK-054): the news
  ["Check notes before you import them"] =
    "가져오기 전에 쪽지 확인",
  ["When you import notes from another addon, or someone shares their notes with you, Player Codex now shows you a list first: every player, their rating and the start of their note. Look it over, then click Import to save them, or Cancel if you don't want them. Nothing is saved until you click Import."] =
    "다른 애드온에서 쪽지를 가져오거나 누군가 쪽지를 공유하면, Player Codex가 이제 먼저 목록을 보여 줍니다. 각 플레이어와 평가, 쪽지의 첫 부분이 표시됩니다. 살펴본 뒤 가져오기를 클릭해 저장하거나, 원하지 않으면 취소를 클릭하세요. 가져오기를 클릭하기 전에는 아무것도 저장되지 않습니다.",
  ["No questions about players you already rated"] =
    "이미 평가한 플레이어는 묻지 않습니다",
  ["When someone leaves your party, Player Codex asks in chat if you want to rate them. It now skips players you already have a note on, so you only get asked about people who are new to you."] =
    "누군가 파티를 떠나면 Player Codex가 대화창에서 평가할지 묻습니다. 이제 이미 쪽지가 있는 플레이어는 건너뛰므로, 처음 만난 사람에 대해서만 묻습니다.",
  -- 1.3.2 (TASK-055): its news
  ["Clearer update notes"] =
    "더 알기 쉬운 업데이트 소식",
  ["This window now explains each change in full: what is new, where to find it and how it helps you. Below you'll find the last two updates again, explained in more detail."] =
    "이제 이 창에서 각 변경 사항을 자세히 설명합니다. 무엇이 새로워졌는지, 어디서 찾을 수 있는지, 어떻게 도움이 되는지 알려 드립니다. 아래에서 지난 두 번의 업데이트를 더 자세히 다시 확인할 수 있습니다.",
  -- 1.3.3 (TASK-056): its news
  ["One-click notes and a right-click menu"] =
    "클릭 한 번으로 쪽지를, 그리고 메뉴",
  ["Clicking the Player Codex button on your minimap now opens the list of all your notes. Right-click it for a small menu where you can open the settings, start the tour, see what's new or hide the button. Player Codex in the game's addon menu, at the top right of your minimap, works the same way, so you can bring the button back from there."] =
    "이제 미니맵의 Player Codex 버튼을 클릭하면 모든 쪽지 목록이 열립니다. 오른쪽 클릭하면 작은 메뉴가 열려 설정을 열거나, 둘러보기를 시작하거나, 새 소식을 보거나, 버튼을 숨길 수 있습니다. 미니맵 오른쪽 위에 있는 게임의 애드온 메뉴 속 Player Codex도 똑같이 작동하므로, 거기서 버튼을 다시 표시할 수 있습니다.",
  -- 1.3.1 (TASK-054): the party you leave, its line, card heading and news
  ["You left your party. Do you want to rate them?"] =
    "파티를 떠났습니다. 파티원을 평가하시겠습니까?",
  ["Rate the players from your party?"] =
    "파티원을 평가하시겠습니까?",
  ["Rate the player from your party?"] = "파티원을 평가하시겠습니까?",
  ["Rate the player who left your group?"] = "파티를 떠난 플레이어를 평가하시겠습니까?",
  ["Player Codex no longer keeps this party: it keeps your last %d."] =
    "Player Codex에 이 파티가 더 이상 없습니다. 최근 파티 %d개만 보관합니다.",
  ["Rate your whole party at once"] =
    "파티 전체를 한 번에 평가",
  ["When you leave a party, you now get one message in chat instead of one per player. Click [Rate] in it and a window opens with everyone from that party. Pick a rating for each player and click Save. Players you rated before show their current rating, so you can change it."] =
    "파티를 떠나면 이제 플레이어마다 메시지가 나오는 대신 대화창에 메시지가 하나만 나옵니다. 그 메시지의 [평가]를 클릭하면 그 파티의 모든 사람이 담긴 창이 열립니다. 플레이어마다 평가를 고르고 저장을 클릭하세요. 이미 평가한 플레이어는 현재 평가가 표시되므로 바꿀 수 있습니다.",
  -- 1.3.0 (TASK-053): Share..., its popups and the received lists
  ["Share…"] = "공유…",
  ["Share"] = "공유",
  ["Party"] = "파티",
  ["A player…"] = "플레이어…",
  ["Not in a party."] = "파티에 속해 있지 않습니다.",
  ["No notes to share."] = "공유할 쪽지가 없습니다.",
  ["Only the first 500 are shared."] = "처음 500개만 공유됩니다.",
  ["All notes"] = "모든 쪽지",
  ["Delete these"] = "이 쪽지 삭제",
  ["View"] = "보기",
  ["Decline"] = "거절",
  ["Receiving notes from %s…"] = "%s 님에게서 쪽지를 받는 중…",
  ["%s stopped sharing."] = "%s 님이 공유를 중단했습니다.",
  ["Found %d notes from %s."] = { other = "%2$s 님에게서 쪽지 %1$d개를 찾았습니다." },
  ["Share %d notes with which player?"] = { other = "쪽지 %d개를 어느 플레이어와 공유하시겠습니까?" },
  ["%s shares %d notes with you."] = { other = "%s 님이 쪽지 %d개를 공유합니다." },
  ["Delete the %d notes you received from %s on %s?"] = { other = "%3$s에 %2$s 님에게서 받은 쪽지 %1$d개를 삭제하시겠습니까?" },
  ["Share %d notes with:"] = { other = "쪽지 %d개 공유 대상:" },
  ["%s, %s: %d notes"] = { other = "%s, %s: 쪽지 %d개" },
  ["%d you already have will be skipped."] = { other = "이미 있는 쪽지 %d개는 건너뜁니다." },
  ["%dd ago"] = { other = "%d일 전" },
  ["%dw ago"] = { other = "%d주 전" },
  ["%s %s: open a bug report to copy"] = "%s %s: 복사할 오류 보고서를 엽니다",
  ["%s %s: show the tour again"] = "%s %s: 둘러보기를 다시 표시합니다",
  ["%s <name>: open your note on that character"] = "%s <이름>: 해당 캐릭터에 대한 쪽지를 엽니다",
  ["%s adapter off: %s is missing"] = "%s 어댑터 꺼짐: %s 없음",
  ["%s isn't available on this version of the game."] = "%s 애드온은 이 게임 버전에서 사용할 수 없습니다.",
  ["%s isn't loaded. Enable it in the AddOns list, type /reload, then import."] =
    "%s 애드온이 불러와지지 않았습니다. 애드온 목록에서 활성화하고 /reload를 입력한 뒤 가져오세요.",
  ["%s: open your codex"] = "%s: 도감을 엽니다",
  ["%s:@@a slash reply's prefix: the addon name, then a colon"] = "%s:",
  ["(no surname)"] = "(성 없음)",
  ["(unreadable)"] = "(읽을 수 없음)",
  ["Active"] = "활성화",
  ["Adapters: %s"] = "어댑터: %s",
  ["Added %s"] = "추가: %s",
  ["Apr@@short month name"] = "4월",
  ["At least one of icon or word stays on."] = "아이콘과 단어 중 하나는 항상 켜져 있습니다.",
  ["Aug@@short month name"] = "8월",
  ["Bad@@rating word"] = "나쁨",
  ["Cancel"] = "취소",
  ["Chat locked (cached): %s"] = "대화 잠김 (캐시): %s",
  ["Chat ratings paused: %s. Back when it ends."] = "대화 평가 일시 중지: %s. 끝나면 다시 표시됩니다.",
  ["Chattynator is loaded without its hyperlink frame: no note on hover there"] =
    "Chattynator가 하이퍼링크 프레임 없이 불러와졌습니다: 그곳에서는 마우스를 올려도 쪽지가 표시되지 않습니다",
  ["Client: %s (build %s, interface %s)"] = "클라이언트: %s (빌드 %s, 인터페이스 %s)",
  ["Guild notes about your own characters"] = "내 캐릭터에 대한 길드 쪽지",
  ["Player Codex now asks the game which members of your guild are your own characters. A guildmate's note about one of them is no longer kept on your other characters, and one kept before is removed."] =
    "이제 Player Codex가 길드원 중 누가 내 캐릭터인지 게임에 확인합니다. 그중 한 캐릭터에 대한 길드원의 쪽지는 내 다른 캐릭터에 더 이상 보관되지 않으며, 이미 보관된 쪽지는 삭제됩니다.",
  ["No rating request after a layer swap"] = "레이어 변경 후 평가 요청 없음",
  ["When you remove a player from your party in the open world, for example after a layer swap, Player Codex now asks you to rate them only if they were in your party for 5 minutes. In a dungeon, removing a player still asks at once. Players still in your party are also no longer taken for gone when the game briefly cannot show their names."] =
    "필드에서 파티원을 내보내면(예: 레이어 변경 후) 이제 Player Codex는 그 플레이어가 파티에 5분 이상 있었을 때만 평가할지 묻습니다. 던전에서 내보내면 지금처럼 바로 묻습니다. 또한 게임이 잠시 이름을 표시하지 못할 때 아직 파티에 있는 플레이어를 떠난 것으로 여기지 않습니다.",
  ["Report a bug in one click"] = "클릭 한 번으로 오류 보고",
  ["Something not working? Click Report a bug… in the settings or in the minimap button's menu. The report is already selected: copy it with Ctrl+C and post it on Player Codex's CurseForge page."] =
    "무언가 제대로 작동하지 않나요? 설정이나 미니맵 버튼 메뉴에서 오류 보고…를 클릭하세요. 보고서는 이미 선택되어 있습니다. Ctrl+C로 복사해 Player Codex의 CurseForge 페이지에 올려 주세요.",
  ["Guild notes in the note window"] = "쪽지 창의 길드 쪽지",
  ["When your guildmates wrote about a player, the note window now has two tabs: My note and Guild notes. Guild notes shows each of their notes in full, and History… shows every change."] =
    "길드원이 어떤 플레이어에 대해 쪽지를 남겼다면, 이제 쪽지 창에 내 쪽지와 길드 쪽지 두 개의 탭이 있습니다. 길드 쪽지에서는 각 쪽지를 전부 볼 수 있고, 기록…에서는 모든 변경 사항을 볼 수 있습니다.",
  ["[Rate] always opens the rating window"] = "[평가]는 항상 평가 창을 엽니다",
  ["Clicking [Rate] in chat now always opens the window with the players to rate, also when there is only one. Player Codex also remembers your last 20 parties, so an older [Rate] still works."] =
    "이제 대화창에서 [평가]를 클릭하면 평가할 플레이어가 한 명뿐이어도 항상 평가 창이 열립니다. 또한 Player Codex가 최근 파티 20개를 기억하므로 예전 [평가]도 계속 작동합니다.",
  ["My note"] = "내 쪽지",
  ["Guild notes (%d)"] = "길드 쪽지 (%d)",
  ["History…"] = "기록…",
  ["Close"] = "닫기",
  ["Give this to the developer"] = "개발자에게 전달해 주세요",
  ["Copy it with Ctrl+C (Cmd+C on a Mac) and post it on Player Codex's CurseForge page, with what you were doing."] =
    "Ctrl+C(Mac에서는 Cmd+C)로 복사해 Player Codex의 CurseForge 페이지에 올리고, 무엇을 하던 중이었는지도 적어 주세요.",
  ["Report a bug"] = "오류 보고",
  ["Report a bug…"] = "오류 보고…",
  ["Version: %s"] = "버전: %s",
  ["Codex Note"] = "도감 쪽지",
  ["Commands:"] = "명령어:",
  ["Copy notes and ratings from another notes addon. A player you already have in Player Codex keeps your note, unless the addon rates them worse: then it asks you."] =
    "다른 쪽지 애드온의 쪽지와 평가를 복사합니다. Player Codex에 이미 있는 플레이어는 쪽지를 유지하며, 애드온이 더 낮게 평가하면 확인을 요청합니다.",
  ["Dec@@short month name"] = "12월",
  ["Delete"] = "삭제",
  ["Delete note"] = "쪽지 삭제",
  ["Delete your note on %s?"] = "%s에 대한 쪽지를 삭제하시겠습니까?",
  ["Discard"] = "버리기",
  ["Discard your unsaved changes to %s?"] = "%s에 대한 저장하지 않은 변경 사항을 버리시겠습니까?",
  ["Don't get fooled twice."] = "두 번 속지 마세요.",
  ["Edit Codex Note"] = "도감 쪽지 편집",
  ["Feb@@short month name"] = "2월",
  ["Found %d notes in %s."] = { other = "%2$s에서 쪽지 %1$d개를 찾았습니다." },
  ["Full name unavailable here. Player Codex needs the full first and last name."] =
    "여기서는 전체 이름을 확인할 수 없습니다. Player Codex에는 이름과 성이 모두 필요합니다.",
  ["Good / Neutral / Bad"] = "좋음 / 중립 / 나쁨",
  ["Good@@rating word"] = "좋음",
  ["Hidden names"] = "숨겨진 이름",
  ["How ratings look"] = "평가 표시 방식",
  ["Import"] = "가져오기",
  ["Import from"] = "가져올 애드온",
  ["Import from %s"] = "%s에서 가져오기",
  ["Import from other addons"] = "다른 애드온에서 가져오기",
  ["Bring your notes from other addons"] =
    "다른 애드온의 쪽지 가져오기",
  ["Imported %d notes."] = { other = "쪽지 %d개를 가져왔습니다." },
  ["Jan@@short month name"] = "1월",
  ["Jul@@short month name"] = "7월",
  ["Jun@@short month name"] = "6월",
  ["Keep editing"] = "계속 편집",
  ["Level %d"] = "%d 레벨",
  ["Mar@@short month name"] = "3월",
  ["May@@short month name"] = "5월",
  ["My own words"] = "직접 입력한 단어",
  ["Mythic+ dungeon"] = "신화+ 던전",
  ["Negative"] = "부정적",
  ["Neutral"] = "중립적",
  ["Neutral@@rating word"] = "중립",
  ["Next"] = "다음",
  ["Next time they whisper you “inv”, you'll already know."] =
    "다음에 누가 “초대”라고 귓속말하면 이미 알고 있을 겁니다.",
  ["No notes match your search."] = "검색과 일치하는 쪽지가 없습니다.",
  ["Not available during this match. The player's name is hidden by Blizzard until the match ends."] =
    "이 전투 중에는 사용할 수 없습니다. 블리자드가 전투가 끝날 때까지 플레이어 이름을 숨깁니다.",
  ["Note"] = "쪽지",
  ["Notes:"] = "참고:",
  ["Nothing new to import."] = "가져올 새 쪽지가 없습니다.",
  ["Nothing new to import. All %d notes are already in your codex."] = {
    other = "가져올 새 쪽지가 없습니다. 쪽지 %d개가 모두 이미 도감에 있습니다.",
  },
  ["Nov@@short month name"] = "11월",
  ["Oct@@short month name"] = "10월",
  ["Okay"] = "확인",
  ["Options"] = "설정",
  ["Paused during combat. Back when it ends."] =
    "전투 중에는 일시 중지됩니다. 전투가 끝나면 다시 작동합니다.",
  ["Paused while Blizzard restricts addons."] = "블리자드가 애드온을 제한하는 동안 일시 중지됩니다.",
  ["Paused while Blizzard restricts addons. Back when it ends."] =
    "블리자드가 애드온을 제한하는 동안 일시 중지됩니다. 제한이 끝나면 다시 작동합니다.",
  ["Paused: %s"] = "일시 중지: %s",
  ["Player Codex"] = "Player Codex",
  ["Player Codex debug"] = "Player Codex 디버그",
  ["Positive"] = "긍정적",
  ["PvP match"] = "플레이어 간 전투",
  ["Recent errors: %s"] = "최근 오류: %s",
  ["Restrictions: %s"] = "제한: %s",
  ["Right-click any player, on their portrait or their name in chat, and choose %s."] =
    "플레이어의 초상화나 대화창의 이름을 마우스 오른쪽 클릭한 다음 %s 항목을 선택하세요.",
  ["Save"] = "저장",
  ["Saved notes come from another client (%s); kept as they are"] = "저장된 쪽지가 다른 클라이언트(%s)에서 왔습니다. 그대로 유지합니다",
  ["Search notes"] = "쪽지 검색",
  ["Secret restrictions: %s"] = "비밀 제한: %s",
  ["Sep@@short month name"] = "9월",
  ["Show icon"] = "아이콘 표시",
  ["Show notes in player tooltips"] = "플레이어 툴팁에 쪽지 표시",
  ["Show notes in the Group Finder"] = "파티 찾기에 쪽지 표시",
  ["Show ratings in chat"] = "대화창에 평가 표시",
  ["Show ratings in player lists"] = "플레이어 목록에 평가 표시",
  ["Show the minimap button"] = "미니맵 버튼 표시",
  ["Click: all notes"] = "클릭: 모든 쪽지",
  ["Right-click: menu"] = "오른쪽 클릭: 메뉴",
  ["Drag: move"] = "끌기: 이동",
  -- 1.3.3 (TASK-056): the minimap button's menu
  ["What's new"] = "새 소식",
  ["Hide the minimap button"] = "미니맵 버튼 숨기기",
  -- 1.5.0 (TASK-058): guild sync
  ["Share notes with your guild automatically"] =
    "길드와 쪽지를 자동으로 공유",
  ["Turn on Guild sync in the settings, then tick Share with guild on a note. Guildmates who use Player Codex see it beside their own notes, and you see theirs. It keeps itself up to date: nobody has to send anything."] =
    "설정에서 길드 동기화를 켜고 쪽지에 '길드와 공유'를 체크하세요. Player Codex를 쓰는 길드원은 자기 쪽지 옆에서 그 쪽지를 보고, 당신도 그들의 쪽지를 봅니다. 저절로 최신 상태가 유지되어 아무도 따로 보낼 필요가 없습니다.",
  ["Guild notes, their history, and Ignore"] =
    "길드 쪽지, 기록, 무시",
  ["Your list of notes now has tabs: My notes, Guild notes and Received. Click a player in Guild notes to see every change, who wrote it and who brought it to you. If something looks wrong, ignore that change or that guildmate, and undo it later in the settings."] =
    "쪽지 목록에 이제 탭이 있습니다: 내 쪽지, 길드 쪽지, 받은 쪽지. 길드 쪽지에서 플레이어를 클릭하면 모든 변경과 누가 썼는지, 누가 전달했는지 볼 수 있습니다. 이상해 보이면 그 변경이나 그 길드원을 무시하고, 나중에 설정에서 되돌릴 수 있습니다.",
  ["The command is now /playercodex"] =
    "명령어가 /playercodex로 바뀌었습니다",
  ["Type /playercodex to open your notes. The old /charactercodex still works."] =
    "/playercodex를 입력하면 쪽지가 열립니다. 예전 /charactercodex도 그대로 작동합니다.",
  ["%s on %s: %s"] =
    "%s 님이 %s에 대해: %s",
  ["Guild notes come from your guildmates; Player Codex cannot prove who wrote them."] =
    "길드 쪽지는 길드원에게서 옵니다. Player Codex는 누가 썼는지 증명할 수 없습니다.",
  ["Guild sync"] =
    "길드 동기화",
  ["Ignored changes"] =
    "무시한 변경",
  ["Ignored guildmates"] =
    "무시한 길드원",
  ["No changes ignored"] =
    "무시한 변경 없음",
  ["No one ignored"] =
    "무시한 사람 없음",
  ["Shares the notes you mark Share with guild with guildmates who use Player Codex, and shows theirs."] =
    "'길드와 공유'로 표시한 쪽지를 Player Codex를 쓰는 길드원과 공유하고, 그들의 쪽지를 보여 줍니다.",
  ["Stop ignoring"] =
    "무시 해제",
  ["You are not in a guild."] =
    "길드에 속해 있지 않습니다.",
  ["Ignore"] =
    "무시",
  ["Ignore everything %s writes or brings? You can undo this in Settings."] =
    "%s 님이 쓰거나 전달하는 모든 것을 무시할까요? 설정에서 되돌릴 수 있습니다.",
  ["Ignore everything from %s"] =
    "%s 님의 모든 것 무시",
  ["Ignore this change"] =
    "이 변경 무시",
  ["Ignored@@history: a change the player chose to ignore"] =
    "무시됨",
  ["Undo"] =
    "되돌리기",
  ["Write your own note"] =
    "내 쪽지 쓰기",
  ["Your guild: %s"] =
    "내 길드: %s",
  ["Your guild: %s (they disagree)"] =
    "내 길드: %s (의견이 다름)",
  ["Your note"] =
    "내 쪽지",
  ["changed the note@@history"] =
    "쪽지를 바꿈",
  ["changed the rating@@history"] =
    "평가를 바꿈",
  ["new note@@history: a guildmate wrote a note"] =
    "새 쪽지",
  ["removed the note@@history"] =
    "쪽지를 지움",
  ["· brought by %s"] =
    "· %s 님이 전달",
  ["%d from your guild"] =
    { other = "길드에서 %d명" },
  ["%s, %s"] =
    "%s, %s",
  ["Guild notes"] =
    "길드 쪽지",
  ["My notes"] =
    "내 쪽지",
  ["No guild notes yet."] =
    "아직 길드 쪽지가 없습니다.",
  ["Received@@the list window's tab: notes other players shared with you"] =
    "받은 쪽지",
  ["Share the %d notes shown with your guild?"] =
    { other = "표시된 쪽지 %d개를 길드와 공유할까요?" },
  ["Stop sharing the %d notes shown with your guild?"] =
    { other = "표시된 쪽지 %d개의 길드 공유를 중단할까요?" },
  ["Share with guild"] =
    "길드와 공유",
  ["Shared with your guild."] =
    "길드와 공유 중입니다.",
  ["Stop sharing"] =
    "공유 중단",
  ["Stop sharing with your guild"] =
    "길드 공유 중단",
  ["Your guild@@the Share… menu: mark the notes shown Share with guild"] =
    "내 길드",
  ["Your guild@@tooltip: the header over the notes your guildmates shared"] =
    "내 길드",
  -- 1.4.0 (TASK-057): add a note by typing a name
  ["Open it"] = "열기",
  ["Save anyway"] = "그래도 저장",
  ["Check again"] = "다시 확인",
  ["You already have a note on %s. Open it? What you wrote here is discarded."] =
    "%s에 대한 쪽지가 이미 있습니다. 열어 보시겠습니까? 여기에 쓴 내용은 버려집니다.",
  ["%s is not online right now, or the name is misspelled. Save the note anyway?"] =
    "%s 님은 지금 접속 중이 아니거나 이름이 잘못 입력되었습니다. 그래도 쪽지를 저장하시겠습니까?",
  ["Player Codex couldn't check %s right now. Save the note anyway?"] =
    "Player Codex가 지금 %s 님을 확인하지 못했습니다. 그래도 쪽지를 저장하시겠습니까?",
  ["Check"] = "확인",
  ["Type the character's full name."] = "캐릭터의 전체 이름을 입력하세요.",
  ["Your own realm when you leave it out."] = "서버를 생략하면 내 서버로 봅니다.",
  ["Checking…"] = "확인 중…",
  ["Not online right now, or the name is misspelled."] = "지금 접속 중이 아니거나 이름이 잘못 입력되었습니다.",
  ["No answer from the server. Try again in a moment."] = "서버가 응답하지 않습니다. 잠시 후 다시 시도하세요.",
  ["Use the full name, for example Thrall Doomhammer."] = "전체 이름을 입력하세요. 예: Thrall Doomhammer",
  ["That is not a character name."] = "캐릭터 이름이 아닙니다.",
  ["Checking paused: %s. The name is saved as you typed it."] = "확인 일시 중지: %s. 이름은 입력한 그대로 저장됩니다.",
  ["Checking paused while Blizzard restricts addons. The name is saved as you typed it."] =
    "블리자드가 애드온을 제한하는 동안 확인이 일시 중지됩니다. 이름은 입력한 그대로 저장됩니다.",
  ["Add note…"] = "쪽지 추가…",
  ["Add a note by typing a name"] = "이름을 입력해 쪽지 추가",
  ["Click Add note… in your list of notes and type a character's name. Player Codex checks the name with /who and fills in their class, race, level and guild. If they are not online, you can still save the note."] =
    "쪽지 목록에서 쪽지 추가…를 누르고 캐릭터 이름을 입력하세요. Player Codex가 /who로 이름을 확인하고 직업, 종족, 레벨, 길드를 채워 넣습니다. 접속 중이 아니어도 쪽지는 저장할 수 있습니다.",
  -- 1.1.0 (TASK-047): the practice tour and the minimap button
  ["Write a note"] = "쪽지 쓰기",
  ["Right-click any player and choose Codex Note. It works on names in chat, on portraits and in player lists. Try it here: click Codex Note."] =
    "아무 플레이어나 오른쪽 클릭하고 도감 쪽지를 선택하세요. 대화창의 이름, 초상화, 플레이어 목록에서 모두 됩니다. 여기서 해 보세요: 도감 쪽지를 클릭하세요.",
  ["Rate them"] = "평가하기",
  ["Pick how you rate this player: positive, neutral or negative."] =
    "이 플레이어를 어떻게 평가할지 고르세요: 긍정적, 중립적, 부정적.",
  ["Add your note"] = "쪽지 적기",
  ["Write what you want to remember about them."] = "이 플레이어에 대해 기억하고 싶은 것을 적으세요.",
  ["Save it"] = "저장하기",
  ["Click Save to keep the note. This one is practice, so nothing is kept."] =
    "저장을 클릭하면 쪽지가 남습니다. 지금은 연습이라 아무것도 남지 않습니다.",
  ["See it later"] = "나중에 알아보기",
  ["Your rating shows next to their name in chat, in tooltips, in the Group Finder and in player lists. Hover the name to read your note. In PvP matches, ratings pause until the match ends."] =
    "대화창, 툴팁, 파티 찾기, 플레이어 목록에서 이름 옆에 평가가 표시됩니다. 이름에 마우스를 올리면 쪽지를 읽을 수 있습니다. 플레이어 간 전투 경기 중에는 경기가 끝날 때까지 평가가 잠시 멈춥니다.",
  ["Minimap button"] = "미니맵 버튼",
  ["A minimap button"] =
    "미니맵의 새 버튼",
  ["Click it to see all your notes. Right-click it for a menu with the settings, the tour and what's new. Drag it to move it."] =
    "클릭하면 모든 쪽지를 봅니다. 오른쪽 클릭하면 애드온 설정, 둘러보기, 새 소식이 있는 메뉴가 열립니다. 끌어서 옮길 수 있습니다.",
  ["All your notes"] = "모든 쪽지",
  ["Every note in one place. Search by name and filter by rating. Type /playercodex to open it any time."] =
    "모든 쪽지를 한곳에서 봅니다. 이름으로 찾고 평가로 거를 수 있습니다. 언제든 /playercodex를 입력해 여세요.",
  ["Settings"] = "애드온 설정",
  ["Choose how ratings look, show or hide the minimap button, and import notes from other addons. Find this page under Options > AddOns > Player Codex."] =
    "평가가 보이는 방식을 고르고, 미니맵 버튼을 표시하거나 숨기고, 다른 애드온의 쪽지를 가져오세요. 이 페이지는 설정 > 애드온 > Player Codex에 있습니다.",
  ["Close your note window to continue."] = "계속하려면 쪽지 창을 닫으세요.",
  ["Step %d of %d"] = "%d/%d단계",
  ["Back"] = "뒤로",
  ["Done"] = "완료",
  ["Not now"] = "나중에",
  ["Whisper"] = "귓속말",
  ["Invite"] = "초대",
  ["A clearer, step-by-step tour"] =
    "한 단계씩 진행하는 더 알기 쉬운 둘러보기",
  ["The tour now walks you through Player Codex one step at a time, with Back and Next buttons. It opens each window for you, so you can see everything without another player around. Start it with Show the tour below, or from the settings."] =
    "이제 둘러보기가 뒤로와 다음 버튼으로 Player Codex를 한 단계씩 안내합니다. 필요한 창을 대신 열어 주므로 주변에 다른 플레이어가 없어도 모든 것을 볼 수 있습니다. 아래의 둘러보기 표시나 설정에서 시작하세요.",
  ["A Player Codex button now sits on the edge of your minimap. Click it to see all your notes, or right-click it for a menu with the settings and more. You can drag it around the minimap, or hide it in the settings."] =
    "이제 미니맵 가장자리에 Player Codex 버튼이 있습니다. 클릭하면 모든 쪽지를 볼 수 있고, 오른쪽 클릭하면 설정 등이 있는 메뉴가 열립니다. 미니맵 둘레로 끌어서 옮기거나 설정에서 숨길 수 있습니다.",
  ["Save is now on the right"] =
    "저장 버튼은 이제 오른쪽에",
  ["In the note window, Save is now the button on the far right, with Cancel to its left. Cancel closes the window without saving anything."] =
    "쪽지 창에서 저장 버튼이 이제 맨 오른쪽에 있고, 취소 버튼은 그 왼쪽에 있습니다. 취소는 아무것도 저장하지 않고 창을 닫습니다.",
  ["Player Codex in the addon menu"] =
    "애드온 메뉴의 Player Codex",
  ["Player Codex now also appears in the game's addon menu, behind the small button with a number at the top right of your minimap. If an addon of yours gathers minimap buttons into one bar, the Player Codex button now joins that bar too."] =
    "Player Codex가 이제 게임의 애드온 메뉴에도 나옵니다. 미니맵 오른쪽 위에 숫자가 표시된 작은 버튼 안에 있습니다. 미니맵 버튼을 한 줄로 모아 주는 애드온을 쓰신다면, Player Codex 버튼도 이제 그 줄에 들어갑니다.",
  ["No more lost notes"] =
    "쪽지를 더는 잃지 않습니다",
  ["If you close a note with changes you haven't saved, Player Codex now asks first. Choose Discard to close without saving, or Keep editing to go back to your note. A click on Cancel by mistake no longer loses what you wrote."] =
    "저장하지 않은 변경 사항이 있는 쪽지를 닫으면 Player Codex가 이제 먼저 확인합니다. 버리기를 고르면 저장하지 않고 닫고, 계속 편집을 고르면 쪽지로 돌아갑니다. 취소를 잘못 눌러도 쓴 내용이 더는 사라지지 않습니다.",
  -- 1.2.0 (TASK-051): its news
  ["Rate the players you grouped with"] =
    "함께한 플레이어 평가",
  ["When someone leaves your party after you've played together for 5 minutes, or you remove them, Player Codex asks in chat if you want to rate them. Click [Rate] in that message to give them a rating. Nothing pops up on its own, and you can turn this off in the settings."] =
    "5분 이상 함께 플레이한 누군가가 파티를 떠나거나 직접 내보내면, Player Codex가 대화창에서 평가할지 묻습니다. 그 메시지의 [평가]를 클릭해 평가하세요. 저절로 열리는 창은 없으며, 설정에서 끌 수 있습니다.",
  -- 1.2.1 (TASK-052): its news
  ["Rating made simpler"] =
    "더 간단해진 평가",
  ["Clicking [Rate] for one player now opens the note window, where you pick a rating and can write a note. When several players left, a window lists all of them: pick a rating for each, then click Save."] =
    "플레이어가 한 명일 때 [평가]를 클릭하면 이제 쪽지 창이 열려 평가를 고르고 쪽지도 쓸 수 있습니다. 여러 명이 떠났다면 창에 모두가 표시됩니다. 각자의 평가를 고른 뒤 저장을 클릭하세요.",
  -- 1.2.0 (TASK-051): the rate line in chat
  ["%s left your party. Do you want to rate them?"] =
    "%s님이 파티를 떠났습니다. 이 캐릭터를 평가하시겠습니까?",
  ["Rate"] = "평가",
  -- the rate card
  ["Rate the players who left your group?"] =
    "파티를 떠난 플레이어를 평가하시겠습니까?",
  -- the rate line's setting
  ["Ask to rate players who leave your group"] = "파티를 떠난 플레이어 평가 제안",
  ["Show the tour"] = "둘러보기 표시",
  ["Show word"] = "단어 표시",
  ["Skipped %d."] = { other = "%d개 건너뜀." },
  ["Standing"] = "관계",
  ["Start tour"] = "둘러보기 시작",
  ["Status"] = "상태",
  ["Stayed after the dungeon to help finish my quest."] =
    "던전이 끝난 뒤에도 남아서 내 퀘스트를 끝까지 도와줌.",
  ["To import from other addons, they need to be active in the game during the import."] =
    "다른 애드온에서 가져오려면 가져오는 동안 해당 애드온이 게임에서 활성화되어 있어야 합니다.",
  ["Took the caster ring as a rogue. Never group again."] =
    "도적인데 주문 시전자용 반지를 가져감. 다시는 파티 안 함.",
  ["Turn on Show word to choose the words."] = "단어를 고르려면 '단어 표시'를 켜세요.",
  ["Turn on a status filter to see notes."] = "쪽지를 보려면 상태 필터를 켜세요.",
  ["Use the full name, for example /playercodex Thrall Doomhammer."] =
    "전체 이름을 입력하세요. 예: /playercodex Thrall Doomhammer",
  ["What should you remember about them?"] = "이 플레이어에 대해 무엇을 기억하고 싶으신가요?",
  ["%s %s: show what's new"] = "%s %s: 새 소식을 표시합니다",
  ["A short tour of Player Codex"] =
    "Player Codex 짧은 둘러보기",
  ["Your ratings in the Group Finder"] =
    "파티 찾기에 표시되는 평가",
  ["Ratings pause during PvP"] =
    "플레이어 간 전투 중에는 평가가 멈춥니다",
  ["In PvP matches, and whenever Blizzard restricts addons, ratings in chat and in player lists pause. They come back as soon as it ends. Your notes are never lost, and Codex Note keeps working the whole time."] =
    "플레이어 간 전투 중이나 블리자드가 애드온을 제한할 때마다 대화창과 플레이어 목록의 평가가 잠시 멈춥니다. 끝나는 즉시 다시 표시됩니다. 쪽지는 절대 사라지지 않으며, 도감 쪽지는 그동안에도 계속 사용할 수 있습니다.",
  -- TASK-043: 1.0.0's fifth news item (its title reuses "Import from other addons")
  ["Used iWillRemember, Global Ignore List, Blacklist Warden or Personal Player Notes before? You can copy their notes into Player Codex. Go to Options > AddOns > Player Codex and pick the addon under Import from."] =
    "iWillRemember, Global Ignore List, Blacklist Warden 또는 Personal Player Notes를 사용하셨나요? 그 쪽지를 Player Codex로 복사할 수 있습니다. 설정 > 애드온 > Player Codex로 가서 가져올 애드온에서 애드온을 고르세요.",
  ["Paused in battlegrounds and arenas. Back when you leave."] = "전장과 투기장에서는 일시 중지됩니다. 나가면 다시 작동합니다.",
  ["New to Player Codex, or want a refresher? The tour shows you around in a few steps. Start it any time by typing /playercodex tour, or with Show the tour in the Player Codex settings."] =
    "Player Codex가 처음이거나 다시 살펴보고 싶으신가요? 둘러보기가 몇 단계로 모든 것을 보여 드립니다. 언제든 /playercodex tour를 입력하거나 Player Codex 설정에서 둘러보기 표시를 눌러 시작하세요.",
  ["Your ratings in player lists"] =
    "플레이어 목록에 표시되는 평가",
  ["Your ratings now also show in the /who list, in Recent Allies and in your guild's member list. Hover a name in any of them to read your note about that player."] =
    "이제 /who 목록, 최근 동료, 길드 명단에도 평가가 표시됩니다. 어느 목록에서든 이름에 마우스를 올리면 그 플레이어에 대한 쪽지를 읽을 수 있습니다.",
  ["Version %s"] = "버전 %s",
  ["What's new in Player Codex"] = "Player Codex 새 소식",
  ["When you look for a group, or players sign up to yours, your rating now shows next to the names of players you have a note on. Hover a name to read your note. To write a note, right-click a group or an applicant and choose Codex Note."] =
    "파티를 찾거나 다른 플레이어가 내 파티에 신청하면, 쪽지가 있는 플레이어의 이름 옆에 이제 평가가 표시됩니다. 이름에 마우스를 올리면 쪽지를 읽을 수 있습니다. 쪽지를 쓰려면 파티나 신청자를 마우스 오른쪽 클릭한 다음 도감 쪽지를 선택하세요.",
  ["Your codex is empty"] = "도감이 비어 있습니다",
  ["and %d more"] = { other = "외 %d명" },
  ["boss encounter"] = "우두머리 전투",
  ["chat lockdown"] = "대화 잠금",
  ["edited %s"] = "수정: %s",
  ["edited %s@@chat hover: when the note was last changed (today, 3 days ago, 21 Nov)"] = "수정: %s",
  ["leader"] = "파티장",
  ["no"] = "아니요",
  ["none"] = "없음",
  ["off"] = "꺼짐",
  ["on"] = "켜짐",
  ["restricted area"] = "제한 구역",
  ["today"] = "오늘",
  ["unknown"] = "알 수 없음",
  ["yes"] = "예",
})
