local _, ns = ...
if not (ns.Locale and ns.Locale.code == "zhTW") then return end

-- Traditional Chinese (zhTW). Terms follow Blizzard's zhTW client
-- (docs/localization/glossary.md). Plural keys have one form: { other = ... }. Full-width
-- punctuation (：，。？（）), the measure word 則, no space between Chinese characters.
ns.Locale.register("zhTW", {
  ["%d %s %d@@a date: day, short month name and year"] = "%3$d年%2$s%1$d日",
  ["%d %s@@a date: day and short month name"] = "%2$s%1$d日",
  ["%d days ago"] = { other = "%d天以前" },
  ["%d duplicates will be skipped."] = { other = "將略過%d則重複項目。" },
  ["%d from other players will be skipped."] = { other = "將略過%d則來自其他玩家的註記。" },
  ["%d ignored players without a note will be skipped."] = { other = "將略過%d名沒有註記的已忽略玩家。" },
  ["%d notes"] = { other = "%d則註記" },
  ["%d notes found in %s"] = { other = "在%2$s中找到%1$d則註記" },
  ["%d unreadable entries will be skipped."] = { other = "將略過%d則無法讀取的項目。" },
  ["%d weeks ago"] = { other = "%d週以前" },
  ["%d will be imported."] = { other = "將匯入%d則註記。" },
  -- 1.3.0 (TASK-053): the conflict rule and its pages
  ["%d you rate better: you choose."] = { other = "你評價更高的%d人：由你選擇。" },
  ["You:"] = "你：",
  ["%s:"] = "%s：",
  ["Keep mine"] = "保留我的",
  ["Take theirs"] = "採用對方的",
  ["Rating"] = "評價",
  ["Skip all"] = "全部跳過",
  -- 1.3.0 (TASK-053): the sender's share line
  ["%s declined."] = "%s 拒絕了。",
  ["No answer from %s."] = "%s 沒有回應。",
  ["No answer from your party."] = "隊伍沒有回應。",
  ["Offered to %s."] = "已向 %s 發出分享。",
  ["Offered to your party."] = "已向隊伍發出分享。",
  ["Shared with %s."] = "已與 %s 分享。",
  ["Sharing stopped: %s is offline."] = "分享中止：%s 已離線。",
  ["Sharing with %s: %d / %d"] = "正在與 %s 分享：%d / %d",
  -- 1.3.0 (TASK-053): the toggle and the news
  ["Accept shared notes"] =
    "接受分享的註記",
  ["Share your notes"] =
    "分享你的註記",
  ["In the list of notes, Share… sends the notes shown to your party or a player. They choose to take them; a player they rate better is theirs to decide."] =
    "在註記列表中，分享…會把顯示的註記傳給你的隊伍或一位玩家。對方決定是否接收；對方評價更好的玩家由對方決定。",
  ["Imports ask first"] =
    "匯入會先詢問",
  ["When an import rates a player worse than you do, it asks you, one player at a time."] =
    "匯入對某位玩家的評價比你的更差時，會逐一詢問你。",
  -- 1.3.1 (TASK-054): the news
  ["See what comes in"] =
    "匯入前先檢視",
  ["Before an import or a shared list saves anything, a window lists every note it brings, with Cancel and Import."] =
    "匯入或分享的清單儲存任何內容之前，會有一個視窗列出它帶來的每則註記，可選擇取消或匯入。",
  ["Quiet for rated players"] =
    "已評價的玩家不再提示",
  ["When a player you already have a note on leaves your party, no line in chat asks to rate them."] =
    "已有註記的玩家離開隊伍時，對話中不再出現詢問評價的提示行。",
  -- 1.3.1 (TASK-054): the party you leave, its line, card heading and news
  ["You left your party. Do you want to rate them?"] =
    "你離開了隊伍。要評價隊伍中的玩家嗎？",
  ["Rate the players from your party?"] =
    "要評價你隊伍中的玩家嗎？",
  ["Rate the whole party"] =
    "評價整個隊伍",
  ["When you leave a party, one line in chat asks to rate it, and [Rate] opens a card with everyone who was in it."] =
    "你離開隊伍時，對話中會出現一行詢問是否評價，點擊[評價]會開啟一張卡片，列出隊伍中的所有人。",
  -- 1.3.0 (TASK-053): Share..., its popups and the received lists
  ["Share…"] = "分享…",
  ["Share"] = "分享",
  ["Party"] = "隊伍",
  ["A player…"] = "指定玩家…",
  ["Not in a party."] = "你不在隊伍中。",
  ["No notes to share."] = "沒有可分享的註記。",
  ["Only the first 500 are shared."] = "只會分享前500則。",
  ["All notes"] = "全部註記",
  ["Delete these"] = "刪除這些",
  ["View"] = "查看",
  ["Decline"] = "拒絕",
  ["Receiving notes from %s…"] = "正在接收%s的註記…",
  ["%s stopped sharing."] = "%s已停止分享。",
  ["Found %d notes from %s."] = { other = "找到來自%2$s的%1$d則註記。" },
  ["Share %d notes with which player?"] = { other = "要與哪位玩家分享%d則註記？" },
  ["%s shares %d notes with you."] = { other = "%s要與你分享%d則註記。" },
  ["Delete the %d notes you received from %s on %s?"] = { other = "刪除%3$s從%2$s收到的%1$d則註記嗎？" },
  ["Share %d notes with:"] = { other = "分享%d則註記給：" },
  ["%s, %s: %d notes"] = { other = "%s，%s：%d則註記" },
  ["%d you already have will be skipped."] = { other = "將略過%d則你已有的註記。" },
  ["%dd ago"] = { other = "%d天前" },
  ["%dw ago"] = { other = "%d週前" },
  ["%s %s: print the addon's state for a bug report"] = "%s %s：輸出插件狀態，用於錯誤回報",
  ["%s %s: show the tour again"] = "%s %s：再次顯示導覽",
  ["%s <name>: open your note on that character"] = "%s <名稱>：開啟你對該角色的註記",
  ["%s adapter off: %s is missing"] = "%s適配器已關閉：缺少%s",
  ["%s isn't available on this version of the game."] = "%s不適用於此遊戲版本。",
  ["%s isn't loaded. Enable it in the AddOns list, type /reload, then import."] = "%s未載入。請在插件列表中啟用它，輸入 /reload，然後匯入。",
  ["%s: open your codex"] = "%s：開啟你的手冊",
  ["%s:@@a slash reply's prefix: the addon name, then a colon"] = "%s：",
  ["(no surname)"] = "（無姓氏）",
  ["(unreadable)"] = "（無法讀取）",
  ["Active"] = "已啟動",
  ["Adapters: %s"] = "適配器：%s",
  ["Added %s"] = "新增：%s",
  ["Apr@@short month name"] = "4月",
  ["At least one of icon or word stays on."] = "圖示和文字至少保留一項。",
  ["Aug@@short month name"] = "8月",
  ["Bad@@rating word"] = "差",
  ["Cancel"] = "取消",
  ["Chat locked (cached): %s"] = "對話鎖定（快取）：%s",
  ["Chat ratings paused: %s. Back when it ends."] = "對話評價已暫停：%s。結束後恢復。",
  ["Chattynator is loaded without its hyperlink frame: no note on hover there"] =
    "Chattynator已載入，但沒有其超連結框架：在那裡懸停不會顯示註記",
  ["Client: %s (build %s, interface %s)"] = "用戶端：%s（組建 %s，介面 %s）",
  ["Codex Note"] = "手冊註記",
  ["Commands:"] = "指令：",
  ["Copy notes and ratings from another notes addon. A player you already have in Player Codex keeps your note, unless the addon rates them worse: then it asks you."] =
    "從其他註記插件複製註記與評價。Player Codex中已有的玩家會保留你的註記，除非插件給的評價更差：這時會詢問你。",
  ["Dec@@short month name"] = "12月",
  ["Delete"] = "刪除",
  ["Delete note"] = "刪除註記",
  ["Delete your note on %s?"] = "刪除你對%s的註記嗎？",
  ["Discard"] = "放棄",
  ["Discard your unsaved changes to %s?"] = "放棄對%s尚未儲存的變更嗎？",
  ["Don't get fooled twice."] = "別再被騙第二次。",
  ["Edit Codex Note"] = "編輯手冊註記",
  ["Feb@@short month name"] = "2月",
  ["Found %d notes in %s."] = { other = "在%2$s中找到%1$d則註記。" },
  ["Full name unavailable here. Player Codex needs the full first and last name."] =
    "此處無法取得完整姓名。Player Codex需要完整的名字與姓氏。",
  ["Good / Neutral / Bad"] = "良好 / 中立 / 差",
  ["Good@@rating word"] = "良好",
  ["Hidden names"] = "隱藏的名稱",
  ["How ratings look"] = "評價的顯示方式",
  ["Import"] = "匯入",
  ["Import from"] = "匯入來源",
  ["Import from %s"] = "從%s匯入",
  ["Import from other addons"] = "從其他插件匯入",
  ["Imported %d notes."] = { other = "已匯入%d則註記。" },
  ["Jan@@short month name"] = "1月",
  ["Jul@@short month name"] = "7月",
  ["Jun@@short month name"] = "6月",
  ["Keep editing"] = "繼續編輯",
  ["Level %d"] = "等級%d",
  ["Mar@@short month name"] = "3月",
  ["May@@short month name"] = "5月",
  ["My own words"] = "自訂文字",
  ["Mythic+ dungeon"] = "傳奇鑰石難度地城",
  ["Negative"] = "負面",
  ["Neutral"] = "中立",
  ["Neutral@@rating word"] = "中立",
  ["Next"] = "下一步",
  ["Next time they whisper you “inv”, you'll already know."] =
    "下次他們密你「組我」時，你早就心裡有數了。",
  ["No notes match your search."] = "沒有符合搜尋條件的註記。",
  ["Not available during this match. The player's name is hidden by Blizzard until the match ends."] =
    "本場比賽中無法使用。比賽結束前，暴雪會隱藏該玩家的名稱。",
  ["Note"] = "註記",
  ["Notes:"] = "說明：",
  ["Nothing new to import."] = "沒有可匯入的新內容。",
  ["Nothing new to import. All %d notes are already in your codex."] = {
    other = "沒有可匯入的新內容。全部%d則註記都已在你的手冊中。",
  },
  ["Nov@@short month name"] = "11月",
  ["Oct@@short month name"] = "10月",
  ["Okay"] = "確定",
  ["Options"] = "選項",
  ["Paused during combat. Back when it ends."] = "戰鬥中暫停。戰鬥結束後恢復。",
  ["Paused while Blizzard restricts addons."] = "暴雪限制插件期間暫停。",
  ["Paused while Blizzard restricts addons. Back when it ends."] = "暴雪限制插件期間暫停。限制結束後恢復。",
  ["Paused: %s"] = "已暫停：%s",
  ["Player Codex"] = "Player Codex",
  ["Player Codex debug"] = "Player Codex 偵錯",
  ["Positive"] = "正面",
  ["PvP match"] = "PvP比賽",
  ["Recent errors: %s"] = "最近的錯誤：%s",
  ["Restrictions: %s"] = "限制：%s",
  ["Right-click any player, on their portrait or their name in chat, and choose %s."] =
    "以滑鼠右鍵點擊任一玩家的頭像或對話中的名稱，然後選擇%s。",
  ["Save"] = "儲存",
  ["Saved notes come from another client (%s); kept as they are"] = "已儲存的註記來自另一個用戶端（%s）；已原樣保留",
  ["Search notes"] = "搜尋註記",
  ["Secret restrictions: %s"] = "秘密限制：%s",
  ["Sep@@short month name"] = "9月",
  ["Show icon"] = "顯示圖示",
  ["Show notes in player tooltips"] = "在玩家提示資訊中顯示註記",
  ["Show notes in the Group Finder"] = "在隊伍搜尋器中顯示註記",
  ["Show ratings in chat"] = "在對話中顯示評價",
  ["Show ratings in player lists"] = "在玩家列表中顯示評價",
  ["Show the minimap button"] = "顯示小地圖按鈕",
  ["Click: settings"] = "點擊：設定",
  ["Right-click: all notes"] = "右鍵點擊：所有註記",
  ["Drag: move"] = "拖曳：移動",
  -- 1.1.0 (TASK-047): the practice tour and the minimap button
  ["Write a note"] = "寫註記",
  ["Right-click any player and choose Codex Note. It works on names in chat, on portraits and in player lists. Try it here: click Codex Note."] =
    "右鍵點擊任何玩家，然後選擇手冊註記。聊天中的名字、頭像和玩家列表都可以。在這裡試試：點擊手冊註記。",
  ["Rate them"] = "評價",
  ["Pick how you rate this player: positive, neutral or negative."] = "選擇你對這名玩家的評價：正面、中立或負面。",
  ["Add your note"] = "寫下註記",
  ["Write what you want to remember about them."] = "寫下你想記住的關於他的事。",
  ["Save it"] = "儲存",
  ["Click Save to keep the note. This one is practice, so nothing is kept."] =
    "點擊儲存即可留下註記。這只是練習，所以什麼都不會保留。",
  ["See it later"] = "之後認出他",
  ["Your rating shows next to their name in chat, in tooltips, in the Group Finder and in player lists. Hover the name to read your note. In PvP matches, ratings pause until the match ends."] =
    "你的評價會顯示在聊天、滑鼠提示、隊伍搜尋器和玩家列表中他的名字旁邊。滑鼠停在名字上即可閱讀你的註記。在PvP比賽中，評價會暫停到比賽結束。",
  ["Minimap button"] = "小地圖按鈕",
  ["Click it to open the settings. Right-click it to see all your notes. Drag it to move it."] =
    "點擊它開啟設定。右鍵點擊它查看所有註記。拖曳它可以移動位置。",
  ["All your notes"] = "所有註記",
  ["Every note in one place. Search by name and filter by rating. Type /charactercodex to open it any time."] =
    "所有註記都在一處。可依名字搜尋，依評價篩選。隨時輸入/charactercodex開啟。",
  ["Settings"] = "設定",
  ["Choose how ratings look, show or hide the minimap button, and import notes from other addons. Find this page under Options > AddOns > Player Codex."] =
    "選擇評價的顯示方式，顯示或隱藏小地圖按鈕，並從其他插件匯入註記。此頁面位於選項 > 插件 > Player Codex。",
  ["Close your note window to continue."] = "請關閉註記視窗以繼續。",
  ["Step %d of %d"] = "第%d步，共%d步",
  ["Back"] = "返回",
  ["Done"] = "完成",
  ["Not now"] = "以後再說",
  ["Whisper"] = "密語",
  ["Invite"] = "邀請",
  ["A clearer tour"] = "更清楚的導覽",
  ["Step by step, with Back and Next. It opens each window for you. Show the tour below, or in Options."] =
    "一步一步，用返回和下一步前進。它會替你開啟每個視窗。在下方或選項中開始。",
  ["Click it for the settings, right-click it for all your notes. You can hide it in Options."] =
    "點擊開啟設定，右鍵點擊查看所有註記。可以在選項中隱藏。",
  ["Save on the right"] = "儲存移到右邊",
  ["In the note window, Save is now on the far right and Cancel left of it. Cancel closes without saving."] =
    "在註記視窗中，儲存現在在最右邊，取消在它的左邊。取消會關閉視窗且不儲存。",
  ["Addon list on the minimap"] = "小地圖上的插件列表",
  ["Player Codex is also listed behind the small button with a number at the minimap's top right. Addons that gather minimap buttons now take its button too."] =
    "Player Codex也列在小地圖右上角帶數字的小按鈕裡。收納小地圖按鈕的插件現在也會收納它的按鈕。",
  ["No lost notes"] = "註記不再遺失",
  ["Closing a note with unsaved changes now asks first, so a misclick on Cancel loses nothing."] =
    "關閉有未儲存變更的註記時，現在會先詢問。誤點取消也不會遺失內容。",
  -- 1.2.0 (TASK-051): its news
  ["Rate your group"] = "評價你的隊伍",
  ["When someone leaves your party after 5 minutes, or you remove them, a line in chat asks if you want to rate them. Turn it off in Options."] =
    "有人在隊伍中待滿5分鐘後離開，或被你移出隊伍時，對話中會出現一行提示，詢問你是否要評價對方。可以在選項中關閉。",
  -- 1.2.1 (TASK-052): its news
  ["Rate with Save"] = "評價後儲存",
  ["[Rate] for one player opens the note window. For several, pick each rating, then click Save."] =
    "只有一名玩家時，點擊[評價]會開啟註記視窗。有多名玩家時，為每人選擇評價，然後點擊儲存。",
  -- 1.2.0 (TASK-051): the rate line in chat
  ["%s left your party. Do you want to rate them?"] =
    "%s離開了你的隊伍。要評價這個角色嗎？",
  ["Rate"] = "評價",
  -- the rate card
  ["Rate the players who left your group?"] =
    "要評價離開你隊伍的玩家嗎？",
  -- the rate line's setting
  ["Ask to rate players who leave your group"] = "玩家離開隊伍時提示評價",
  ["Show the tour"] = "顯示導覽",
  ["Show word"] = "顯示文字",
  ["Skipped %d."] = { other = "已略過%d則。" },
  ["Standing"] = "關係",
  ["Start tour"] = "開始導覽",
  ["Status"] = "狀態",
  ["Stayed after the dungeon to help finish my quest."] = "地城結束後留下來幫我完成了任務。",
  ["To import from other addons, they need to be active in the game during the import."] =
    "要從其他插件匯入，匯入時這些插件必須在遊戲中處於啟用狀態。",
  ["Took the caster ring as a rogue. Never group again."] = "身為盜賊卻拿走了法系戒指。再也不組了。",
  ["Turn on Show word to choose the words."] = "開啟「顯示文字」後可選擇文字。",
  ["Turn on a status filter to see notes."] = "開啟任一狀態過濾即可檢視註記。",
  ["Use the full name, for example /charactercodex Thrall Doomhammer."] =
    "請輸入完整姓名，例如 /charactercodex Thrall Doomhammer。",
  ["What should you remember about them?"] = "你想記住關於這名玩家的什麼？",
  ["%s %s: show what's new"] = "%s %s：顯示新功能",
  ["A short tour"] = "簡短導覽",
  ["Group Finder"] = "隊伍搜尋器",
  ["Ratings during PvP"] = "PvP中的評價",
  ["In PvP matches and while Blizzard restricts addons, ratings in chat and in the lists pause and come back when it ends. Your notes stay, and Codex Note still works."] =
    "在PvP比賽中以及暴雪限制插件期間，對話和列表中的評價會暫停，結束後恢復。你的註記不會遺失，手冊註記依然可用。",
  -- TASK-043: 1.0.0's fifth news item (its title reuses "Import from other addons")
  ["iWillRemember, Global Ignore List, Blacklist Warden and Personal Player Notes: Options > AddOns > Player Codex > Import from."] =
    "iWillRemember、Global Ignore List、Blacklist Warden和Personal Player Notes：選項 > 插件 > Player Codex > 匯入來源。",
  ["Paused in battlegrounds and arenas. Back when you leave."] = "在戰場和競技場中暫停。離開後恢復。",
  ["New to Player Codex, or want a refresher? /charactercodex tour, or Show the tour in Options."] =
    "初次使用Player Codex，或想複習一下？輸入/charactercodex tour，或在選項中點擊顯示導覽。",
  ["Player lists"] = "玩家列表",
  ["Ratings now show in /who, Recent Allies and your guild's member list too. Hover a name to read your note."] =
    "現在/who、近期盟友和公會名冊中也會顯示評價。滑鼠游標停在名稱上即可閱讀你的註記。",
  ["Version %s"] = "版本 %s",
  ["What's new in Player Codex"] = "Player Codex 新功能",
  ["Your ratings show next to names in the Group Finder; hover a name for your note. Right-click a group or an applicant and choose Codex Note."] =
    "你的評價會顯示在隊伍搜尋器中的名稱旁；滑鼠游標停在名稱上即可查看註記。以滑鼠右鍵點擊隊伍或申請者，然後選擇手冊註記。",
  ["Your codex is empty"] = "你的手冊是空的",
  ["and %d more"] = { other = "還有%d人" },
  ["boss encounter"] = "首領遭遇戰",
  ["chat lockdown"] = "對話鎖定",
  ["edited %s"] = "編輯：%s",
  ["edited %s@@chat hover: when the note was last changed (today, 3 days ago, 21 Nov)"] = "編輯：%s",
  ["leader"] = "隊長",
  ["no"] = "否",
  ["none"] = "無",
  ["off"] = "關",
  ["on"] = "開",
  ["restricted area"] = "管制區域",
  ["today"] = "今天",
  ["unknown"] = "未知",
  ["yes"] = "是",
})
