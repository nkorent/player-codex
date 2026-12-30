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
  ["Share your notes with other players"] =
    "與其他玩家分享你的註記",
  ["Open the list of your notes and click Share… to send the notes it shows to your party or to one player. They get an offer and decide whether to take your notes. If you rate a player worse than they do, they are asked which rating to keep."] =
    "開啟註記列表，點擊分享…即可把顯示的註記傳給你的隊伍或一位玩家。對方會收到邀請，並決定是否接收你的註記。如果你對某位玩家的評價比對方更差，對方會被詢問保留哪個評價。",
  ["Imports ask before changing a rating"] =
    "匯入在變更評價前會先詢問",
  ["When an import would give a player a worse rating than yours, Player Codex now asks you first, one player at a time. You decide whether to keep your rating or take the new one. If the import rates a player the same as you or better, your note stays as it is."] =
    "當匯入會讓某位玩家的評價比你的更差時，Player Codex現在會先逐一詢問你。由你決定保留自己的評價還是採用新的評價。如果匯入的評價與你相同或更好，你的註記保持不變。",
  -- 1.3.1 (TASK-054): the news
  ["Check notes before you import them"] =
    "匯入前先檢查註記",
  ["When you import notes from another addon, or someone shares their notes with you, Player Codex now shows you a list first: every player, their rating and the start of their note. Look it over, then click Import to save them, or Cancel if you don't want them. Nothing is saved until you click Import."] =
    "當你從其他插件匯入註記，或有人與你分享註記時，Player Codex現在會先顯示一個清單：每位玩家、其評價和註記的開頭。檢視之後，點擊匯入即可儲存，不想要的話點擊取消。在你點擊匯入之前，不會儲存任何內容。",
  ["No questions about players you already rated"] =
    "不再詢問已評價的玩家",
  ["When someone leaves your party, Player Codex asks in chat if you want to rate them. It now skips players you already have a note on, so you only get asked about people who are new to you."] =
    "有人離開你的隊伍時，Player Codex會在對話中詢問你是否要評價對方。現在它會略過你已有註記的玩家，只詢問你新遇到的人。",
  -- 1.3.2 (TASK-055): its news
  ["Clearer update notes"] =
    "更清楚的更新說明",
  ["This window now explains each change in full: what is new, where to find it and how it helps you. Below you'll find the last two updates again, explained in more detail."] =
    "此視窗現在會完整說明每項變更：新增了什麼、在哪裡找到，以及對你有什麼幫助。下方再次列出了最近兩次更新，並有更詳細的說明。",
  -- 1.3.3 (TASK-056): its news
  ["One-click notes and a right-click menu"] =
    "一鍵查看註記，另有選單",
  ["Clicking the Player Codex button on your minimap now opens the list of all your notes. Right-click it for a small menu where you can open the settings, start the tour, see what's new or hide the button. Player Codex in the game's addon menu, at the top right of your minimap, works the same way, so you can bring the button back from there."] =
    "現在點擊小地圖上的Player Codex按鈕會開啟你的所有註記列表。右鍵點擊它會開啟一個小選單，你可以在其中開啟設定、開始導覽、查看新功能或隱藏按鈕。小地圖右上方的遊戲插件選單中的Player Codex也是如此，所以你可以從那裡把按鈕找回來。",
  -- 1.3.1 (TASK-054): the party you leave, its line, card heading and news
  ["You left your party. Do you want to rate them?"] =
    "你離開了隊伍。要評價隊伍中的玩家嗎？",
  ["Rate the players from your party?"] =
    "要評價你隊伍中的玩家嗎？",
  ["Rate the player from your party?"] = "要評價你隊伍中的玩家嗎？",
  ["Rate the player who left your group?"] = "要評價離開你隊伍的玩家嗎？",
  ["Player Codex no longer keeps this party: it keeps your last %d."] = "Player Codex 已不再保存這個隊伍：只保存最近 %d 個。",
  ["Rate your whole party at once"] =
    "一次評價整個隊伍",
  ["When you leave a party, you now get one message in chat instead of one per player. Click [Rate] in it and a window opens with everyone from that party. Pick a rating for each player and click Save. Players you rated before show their current rating, so you can change it."] =
    "你離開隊伍時，對話中現在只會出現一則訊息，而不是每位玩家一則。點擊其中的[評價]，就會開啟一個視窗，列出該隊伍中的所有人。為每位玩家選擇評價，然後點擊儲存。你評價過的玩家會顯示目前的評價，方便你修改。",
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
  ["%s %s: open a bug report to copy"] = "%s %s：開啟可複製的錯誤回報",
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
  ["Guild notes about your own characters"] = "關於你自己角色的公會註記",
  ["Player Codex now asks the game which members of your guild are your own characters. A guildmate's note about one of them is no longer kept on your other characters, and one kept before is removed."] =
    "Player Codex 現在會向遊戲確認公會中哪些成員是你自己的角色。公會成員對其中某個角色寫的註記不會再保存在你的其他角色上，已經保存的也會被刪除。",
  ["No rating request after a layer swap"] = "切換位面後不再詢問評價",
  ["When you remove a player from your party in the open world, for example after a layer swap, Player Codex now asks you to rate them only if they were in your party for 5 minutes. In a dungeon, removing a player still asks at once. Players still in your party are also no longer taken for gone when the game briefly cannot show their names."] =
    "在野外將玩家移出隊伍時（例如切換位面後），Player Codex現在只會在對方已在隊伍中滿5分鐘時詢問你是否要評價。在地城中移出玩家，仍會立即詢問。此外，當遊戲短暫無法顯示隊友名字時，仍在隊伍中的玩家不會再被當作已離開。",
  ["Report a bug in one click"] = "一鍵回報問題",
  ["Something not working? Click Report a bug… in the settings or in the minimap button's menu. The report is already selected: copy it with Ctrl+C and post it on Player Codex's CurseForge page."] =
    "有功能不正常？在設定或小地圖按鈕的選單中點擊「回報問題…」。報告已經選取：用 Ctrl+C 複製，然後發到 Player Codex 的 CurseForge 頁面。",
  ["Guild notes in the note window"] = "註記視窗中的公會註記",
  ["When your guildmates wrote about a player, the note window now has two tabs: My note and Guild notes. Guild notes shows each of their notes in full, and History… shows every change."] =
    "如果公會成員寫過某位玩家的註記，註記視窗現在會有兩個標籤頁：「我的註記」和「公會註記」。「公會註記」完整顯示他們的每則註記，「歷史紀錄…」顯示每次修改。",
  ["[Rate] always opens the rating window"] = "[評價]總是開啟評價視窗",
  ["Clicking [Rate] in chat now always opens the window with the players to rate, also when there is only one. Player Codex also remembers your last 20 parties, so an older [Rate] still works."] =
    "現在點擊聊天中的[評價]總會開啟待評價玩家的視窗，即使只有一名玩家。Player Codex 也會記住你最近的 20 個隊伍，所以較早的[評價]依然有效。",
  ["My note"] = "我的註記",
  ["Guild notes (%d)"] = "公會註記（%d）",
  ["History…"] = "歷史紀錄…",
  ["Close"] = "關閉",
  ["Give this to the developer"] = "請把這些發給開發者",
  ["Copy it with Ctrl+C (Cmd+C on a Mac) and post it on Player Codex's CurseForge page, with what you were doing."] =
    "用 Ctrl+C（Mac 上為 Cmd+C）複製，發到 Player Codex 的 CurseForge 頁面，並說明你當時在做什麼。",
  ["Report a bug"] = "回報問題",
  ["Report a bug…"] = "回報問題…",
  ["Version: %s"] = "版本：%s",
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
  ["Bring your notes from other addons"] =
    "從其他插件帶來你的註記",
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
  ["Click: all notes"] = "點擊：所有註記",
  ["Right-click: menu"] = "右鍵點擊：選單",
  ["Drag: move"] = "拖曳：移動",
  -- 1.3.3 (TASK-056): the minimap button's menu
  ["What's new"] = "新功能",
  ["Hide the minimap button"] = "隱藏小地圖按鈕",
  -- 1.5.0 (TASK-058): guild sync
  ["Share notes with your guild automatically"] =
    "自動與公會共享註記",
  ["Turn on Guild sync in the settings, then tick Share with guild on a note. Guildmates who use Player Codex see it beside their own notes, and you see theirs. It keeps itself up to date: nobody has to send anything."] =
    "在設定中開啟公會同步，然後在註記上勾選「與公會共享」。使用 Player Codex 的公會成員會在自己的註記旁看到它，你也會看到他們的註記。一切自動保持最新，誰都不用手動傳送。",
  ["Guild notes, their history, and Ignore"] =
    "公會註記、歷史紀錄與忽略",
  ["Your list of notes now has tabs: My notes, Guild notes and Received. Click a player in Guild notes to see every change, who wrote it and who brought it to you. If something looks wrong, ignore that change or that guildmate, and undo it later in the settings."] =
    "註記列表現在有分頁：我的註記、公會註記和收到的。在公會註記中點擊一名玩家，就能看到每一次變更、誰寫的以及誰轉給你的。如果有不對勁的地方，可以忽略那次變更或那名公會成員，之後在設定中復原。",
  ["The command is now /playercodex"] =
    "指令現在是 /playercodex",
  ["Type /playercodex to open your notes. The old /charactercodex still works."] =
    "輸入 /playercodex 開啟你的註記。舊的 /charactercodex 依然可用。",
  ["%s on %s: %s"] =
    "%s 關於 %s：%s",
  ["Guild notes come from your guildmates; Player Codex cannot prove who wrote them."] =
    "公會註記來自你的公會成員；Player Codex 無法證明是誰寫的。",
  ["Guild sync"] =
    "公會同步",
  ["Ignored changes"] =
    "已忽略的變更",
  ["Ignored guildmates"] =
    "已忽略的公會成員",
  ["No changes ignored"] =
    "沒有忽略的變更",
  ["No one ignored"] =
    "沒有忽略任何人",
  ["Shares the notes you mark Share with guild with guildmates who use Player Codex, and shows theirs."] =
    "將你標記為「與公會共享」的註記分享給使用 Player Codex 的公會成員，並顯示他們的註記。",
  ["Stop ignoring"] =
    "取消忽略",
  ["You are not in a guild."] =
    "你不在公會中。",
  ["Ignore"] =
    "忽略",
  ["Ignore everything %s writes or brings? You can undo this in Settings."] =
    "忽略%s寫下或轉來的所有內容？可以在設定中復原。",
  ["Ignore everything from %s"] =
    "忽略來自%s的所有內容",
  ["Ignore this change"] =
    "忽略此變更",
  ["Ignored@@history: a change the player chose to ignore"] =
    "已忽略",
  ["Undo"] =
    "復原",
  ["Write your own note"] =
    "寫自己的註記",
  ["Your guild: %s"] =
    "你的公會：%s",
  ["Your guild: %s (they disagree)"] =
    "你的公會：%s（意見不一）",
  ["Your note"] =
    "你的註記",
  ["changed the note@@history"] =
    "修改了註記",
  ["changed the rating@@history"] =
    "修改了評價",
  ["new note@@history: a guildmate wrote a note"] =
    "新註記",
  ["removed the note@@history"] =
    "移除了註記",
  ["· brought by %s"] =
    "· 由%s轉來",
  ["%d from your guild"] =
    { other = "來自公會：%d" },
  ["%s, %s"] =
    "%s，%s",
  ["Guild notes"] =
    "公會註記",
  ["My notes"] =
    "我的註記",
  ["No guild notes yet."] =
    "還沒有公會註記。",
  ["Received@@the list window's tab: notes other players shared with you"] =
    "收到的",
  ["Share the %d notes shown with your guild?"] =
    { other = "與公會共享顯示的%d則註記？" },
  ["Stop sharing the %d notes shown with your guild?"] =
    { other = "停止與公會共享顯示的%d則註記？" },
  ["Share with guild"] =
    "與公會共享",
  ["Shared with your guild."] =
    "已與公會共享。",
  ["Stop sharing"] =
    "停止共享",
  ["Stop sharing with your guild"] =
    "停止與公會共享",
  ["Your guild@@the Share… menu: mark the notes shown Share with guild"] =
    "你的公會",
  ["Your guild@@tooltip: the header over the notes your guildmates shared"] =
    "你的公會",
  -- 1.4.0 (TASK-057): add a note by typing a name
  ["Open it"] = "開啟",
  ["Save anyway"] = "仍要儲存",
  ["Check again"] = "重新檢查",
  ["You already have a note on %s. Open it? What you wrote here is discarded."] = "你已經有對%s的註記。要開啟嗎？你在這裡寫的內容將會捨棄。",
  ["%s is not online right now, or the name is misspelled. Save the note anyway?"] = "%s目前不在線上，或名稱拼錯了。仍要儲存這則註記嗎？",
  ["Player Codex couldn't check %s right now. Save the note anyway?"] = "Player Codex目前無法檢查%s。仍要儲存這則註記嗎？",
  ["Check"] = "檢查",
  ["Type the character's full name."] = "請輸入角色的完整名稱。",
  ["Your own realm when you leave it out."] = "未寫伺服器時，預設為你所在的伺服器。",
  ["Checking…"] = "正在檢查…",
  ["Not online right now, or the name is misspelled."] = "目前不在線上，或名稱拼錯了。",
  ["No answer from the server. Try again in a moment."] = "伺服器沒有回應。請稍後再試。",
  ["Use the full name, for example Thrall Doomhammer."] = "請輸入完整名稱，例如 Thrall Doomhammer。",
  ["That is not a character name."] = "這不是角色名稱。",
  ["Checking paused: %s. The name is saved as you typed it."] = "檢查已暫停：%s。名稱會照你輸入的樣子儲存。",
  ["Checking paused while Blizzard restricts addons. The name is saved as you typed it."] =
    "暴雪限制插件期間檢查已暫停。名稱會照你輸入的樣子儲存。",
  ["Add note…"] = "新增註記…",
  ["Add a note by typing a name"] = "輸入名稱新增註記",
  ["Click Add note… in your list of notes and type a character's name. Player Codex checks the name with /who and fills in their class, race, level and guild. If they are not online, you can still save the note."] =
    "在註記清單中點選新增註記…，然後輸入角色名稱。Player Codex會用/who檢查名稱，並填入職業、種族、等級和公會。即使對方不在線上，你仍然可以儲存註記。",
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
  ["A minimap button"] =
    "小地圖上的新按鈕",
  ["Click it to see all your notes. Right-click it for a menu with the settings, the tour and what's new. Drag it to move it."] =
    "點擊它查看所有註記。右鍵點擊它開啟選單，其中有設定、導覽和新功能。拖曳它可以移動位置。",
  ["All your notes"] = "所有註記",
  ["Every note in one place. Search by name and filter by rating. Type /playercodex to open it any time."] =
    "所有註記都在一處。可依名字搜尋，依評價篩選。隨時輸入/playercodex開啟。",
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
  ["A clearer, step-by-step tour"] =
    "更清楚的分步導覽",
  ["The tour now walks you through Player Codex one step at a time, with Back and Next buttons. It opens each window for you, so you can see everything without another player around. Start it with Show the tour below, or from the settings."] =
    "導覽現在會用返回和下一步按鈕，一步一步帶你認識Player Codex。它會替你開啟每個視窗，即使附近沒有其他玩家也能看到全部內容。點擊下方的顯示導覽，或在設定中開始。",
  ["A Player Codex button now sits on the edge of your minimap. Click it to see all your notes, or right-click it for a menu with the settings and more. You can drag it around the minimap, or hide it in the settings."] =
    "小地圖邊緣現在有一個Player Codex按鈕。點擊它查看你的所有註記，右鍵點擊開啟包含設定等選項的選單。你可以把它拖到小地圖周圍的其他位置，或在設定中隱藏它。",
  ["Save is now on the right"] =
    "儲存現在在右邊",
  ["In the note window, Save is now the button on the far right, with Cancel to its left. Cancel closes the window without saving anything."] =
    "在註記視窗中，儲存現在是最右邊的按鈕，取消在它的左邊。取消會關閉視窗，不儲存任何內容。",
  ["Player Codex in the addon menu"] =
    "插件選單中的Player Codex",
  ["Player Codex now also appears in the game's addon menu, behind the small button with a number at the top right of your minimap. If an addon of yours gathers minimap buttons into one bar, the Player Codex button now joins that bar too."] =
    "Player Codex現在也會出現在遊戲的插件選單中，就在小地圖右上角帶數字的小按鈕裡。如果你的某個插件會把小地圖按鈕收進一個列裡，Player Codex的按鈕現在也會進入該列。",
  ["No more lost notes"] =
    "再也不會遺失註記",
  ["If you close a note with changes you haven't saved, Player Codex now asks first. Choose Discard to close without saving, or Keep editing to go back to your note. A click on Cancel by mistake no longer loses what you wrote."] =
    "關閉有未儲存變更的註記時，Player Codex現在會先詢問。選擇放棄即可不儲存並關閉，選擇繼續編輯則回到你的註記。誤點取消不會再讓你遺失寫好的內容。",
  -- 1.2.0 (TASK-051): its news
  ["Rate the players you grouped with"] =
    "評價與你組隊的玩家",
  ["When someone leaves your party after you've played together for 5 minutes, or you remove them, Player Codex asks in chat if you want to rate them. Click [Rate] in that message to give them a rating. Nothing pops up on its own, and you can turn this off in the settings."] =
    "有人在和你一起玩滿5分鐘後離開隊伍，或被你移出隊伍時，Player Codex會在對話中詢問你是否要評價對方。點擊該訊息中的[評價]即可給出評價。不會自動彈出任何視窗，你也可以在設定中關閉此功能。",
  -- 1.2.1 (TASK-052): its news
  ["Rating made simpler"] =
    "評價更簡單了",
  ["Clicking [Rate] for one player now opens the note window, where you pick a rating and can write a note. When several players left, a window lists all of them: pick a rating for each, then click Save."] =
    "只有一名玩家時，點擊[評價]現在會開啟註記視窗，你可以在其中選擇評價並寫下註記。有多名玩家離開時，會有一個視窗列出所有人：為每人選擇評價，然後點擊儲存。",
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
  ["Use the full name, for example /playercodex Thrall Doomhammer."] =
    "請輸入完整姓名，例如 /playercodex Thrall Doomhammer。",
  ["What should you remember about them?"] = "你想記住關於這名玩家的什麼？",
  ["%s %s: show what's new"] = "%s %s：顯示新功能",
  ["A short tour of Player Codex"] =
    "Player Codex簡短導覽",
  ["Your ratings in the Group Finder"] =
    "隊伍搜尋器中的評價",
  ["Ratings pause during PvP"] =
    "PvP期間評價會暫停",
  ["In PvP matches, and whenever Blizzard restricts addons, ratings in chat and in player lists pause. They come back as soon as it ends. Your notes are never lost, and Codex Note keeps working the whole time."] =
    "在PvP比賽中，以及暴雪限制插件的任何時候，對話和玩家列表中的評價會暫停，結束後立即恢復。你的註記永遠不會遺失，手冊註記在這段期間也一直可用。",
  -- TASK-043: 1.0.0's fifth news item (its title reuses "Import from other addons")
  ["Used iWillRemember, Global Ignore List, Blacklist Warden or Personal Player Notes before? You can copy their notes into Player Codex. Go to Options > AddOns > Player Codex and pick the addon under Import from."] =
    "用過iWillRemember、Global Ignore List、Blacklist Warden或Personal Player Notes？你可以把它們的註記複製到Player Codex中。前往選項 > 插件 > Player Codex，在匯入來源中選擇該插件。",
  ["Paused in battlegrounds and arenas. Back when you leave."] = "在戰場和競技場中暫停。離開後恢復。",
  ["New to Player Codex, or want a refresher? The tour shows you around in a few steps. Start it any time by typing /playercodex tour, or with Show the tour in the Player Codex settings."] =
    "初次使用Player Codex，或想複習一下？導覽會用幾個步驟帶你認識全部功能。隨時輸入/playercodex tour，或在Player Codex設定中點擊顯示導覽即可開始。",
  ["Your ratings in player lists"] =
    "玩家列表中的評價",
  ["Your ratings now also show in the /who list, in Recent Allies and in your guild's member list. Hover a name in any of them to read your note about that player."] =
    "現在/who列表、近期盟友和公會名冊中也會顯示你的評價。在任一列表中將滑鼠游標停在名稱上，即可閱讀你對該玩家的註記。",
  ["Version %s"] = "版本 %s",
  ["What's new in Player Codex"] = "Player Codex 新功能",
  ["When you look for a group, or players sign up to yours, your rating now shows next to the names of players you have a note on. Hover a name to read your note. To write a note, right-click a group or an applicant and choose Codex Note."] =
    "當你尋找隊伍，或有玩家申請加入你的隊伍時，你寫過註記的玩家名稱旁現在會顯示你的評價。滑鼠游標停在名稱上即可閱讀註記。要寫註記，以滑鼠右鍵點擊隊伍或申請者，然後選擇手冊註記。",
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
