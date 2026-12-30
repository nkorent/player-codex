local _, ns = ...
if not (ns.Locale and ns.Locale.code == "zhCN") then return end

-- Simplified Chinese (zhCN). Terms follow Blizzard's zhCN client
-- (docs/localization/glossary.md). Plural keys have one form: { other = ... }. Full-width
-- punctuation (：，。？（）), the measure word 条, no space between Chinese characters.
ns.Locale.register("zhCN", {
  ["%d %s %d@@a date: day, short month name and year"] = "%3$d年%2$s%1$d日",
  ["%d %s@@a date: day and short month name"] = "%2$s%1$d日",
  ["%d days ago"] = { other = "%d天前" },
  ["%d duplicates will be skipped."] = { other = "将跳过%d条重复项。" },
  ["%d from other players will be skipped."] = { other = "将跳过%d条来自其他玩家的备注。" },
  ["%d ignored players without a note will be skipped."] = { other = "将跳过%d名没有备注的已屏蔽玩家。" },
  ["%d notes"] = { other = "%d条备注" },
  ["%d notes found in %s"] = { other = "在%2$s中找到%1$d条备注" },
  ["%d unreadable entries will be skipped."] = { other = "将跳过%d条无法读取的条目。" },
  ["%d weeks ago"] = { other = "%d周前" },
  ["%d will be imported."] = { other = "将导入%d条备注。" },
  -- 1.3.0 (TASK-053): the conflict rule and its pages
  ["%d you rate better: you choose."] = { other = "你评价更高的%d人：由你选择。" },
  ["You:"] = "你：",
  ["%s:"] = "%s：",
  ["Keep mine"] = "保留我的",
  ["Take theirs"] = "采用对方的",
  ["Rating"] = "评价",
  ["Skip all"] = "全部跳过",
  -- 1.3.0 (TASK-053): the sender's share line
  ["%s declined."] = "%s 拒绝了。",
  ["No answer from %s."] = "%s 没有回应。",
  ["No answer from your party."] = "队伍没有回应。",
  ["Offered to %s."] = "已向 %s 发出分享。",
  ["Offered to your party."] = "已向队伍发出分享。",
  ["Shared with %s."] = "已与 %s 分享。",
  ["Sharing stopped: %s is offline."] = "分享中止：%s 已离线。",
  ["Sharing with %s: %d / %d"] = "正在与 %s 分享：%d / %d",
  -- 1.3.0 (TASK-053): the toggle and the news
  ["Accept shared notes"] =
    "接受分享的备注",
  ["Share your notes with other players"] =
    "与其他玩家分享你的备注",
  ["Open the list of your notes and click Share… to send the notes it shows to your party or to one player. They get an offer and decide whether to take your notes. If you rate a player worse than they do, they are asked which rating to keep."] =
    "打开备注列表，点击分享…即可把显示的备注发给你的队伍或一位玩家。对方会收到邀请，并决定是否接收你的备注。如果你对某位玩家的评价比对方更差，对方会被询问保留哪个评价。",
  ["Imports ask before changing a rating"] =
    "导入在更改评价前会先询问",
  ["When an import would give a player a worse rating than yours, Player Codex now asks you first, one player at a time. You decide whether to keep your rating or take the new one. If the import rates a player the same as you or better, your note stays as it is."] =
    "当导入会让某位玩家的评价比你的更差时，Player Codex现在会先逐个询问你。由你决定保留自己的评价还是采用新的评价。如果导入的评价与你相同或更好，你的备注保持不变。",
  -- 1.3.1 (TASK-054): the news
  ["Check notes before you import them"] =
    "导入前先检查备注",
  ["When you import notes from another addon, or someone shares their notes with you, Player Codex now shows you a list first: every player, their rating and the start of their note. Look it over, then click Import to save them, or Cancel if you don't want them. Nothing is saved until you click Import."] =
    "当你从其他插件导入备注，或有人与你分享备注时，Player Codex现在会先显示一个列表：每位玩家、其评价和备注的开头。查看之后，点击导入即可保存，不想要的话点击取消。在你点击导入之前，不会保存任何内容。",
  ["No questions about players you already rated"] =
    "不再询问已评价的玩家",
  ["When someone leaves your party, Player Codex asks in chat if you want to rate them. It now skips players you already have a note on, so you only get asked about people who are new to you."] =
    "有人离开你的队伍时，Player Codex会在聊天中询问你是否要评价对方。现在它会跳过你已有备注的玩家，只询问你新遇到的人。",
  -- 1.3.2 (TASK-055): its news
  ["Clearer update notes"] =
    "更清楚的更新说明",
  ["This window now explains each change in full: what is new, where to find it and how it helps you. Below you'll find the last two updates again, explained in more detail."] =
    "此窗口现在会完整说明每项改动：新增了什么、在哪里找到，以及对你有什么帮助。下方再次列出了最近两次更新，并有更详细的说明。",
  -- 1.3.3 (TASK-056): its news
  ["One-click notes and a right-click menu"] =
    "一键查看备注，另有菜单",
  ["Clicking the Player Codex button on your minimap now opens the list of all your notes. Right-click it for a small menu where you can open the settings, start the tour, see what's new or hide the button. Player Codex in the game's addon menu, at the top right of your minimap, works the same way, so you can bring the button back from there."] =
    "现在点击小地图上的Player Codex按钮会打开你的所有备注列表。右键点击它会打开一个小菜单，你可以在其中打开设置、开始导览、查看新内容或隐藏按钮。小地图右上方的游戏插件菜单中的Player Codex也是如此，所以你可以从那里把按钮找回来。",
  -- 1.3.1 (TASK-054): the party you leave, its line, card heading and news
  ["You left your party. Do you want to rate them?"] =
    "你离开了队伍。要评价队伍中的玩家吗？",
  ["Rate the players from your party?"] =
    "要评价你队伍中的玩家吗？",
  ["Rate the player from your party?"] = "要评价你队伍中的玩家吗？",
  ["Rate the player who left your group?"] = "要评价离开你队伍的玩家吗？",
  ["Player Codex no longer keeps this party: it keeps your last %d."] = "Player Codex 已不再保存这个队伍：只保存最近 %d 个。",
  ["Rate your whole party at once"] =
    "一次评价整个队伍",
  ["When you leave a party, you now get one message in chat instead of one per player. Click [Rate] in it and a window opens with everyone from that party. Pick a rating for each player and click Save. Players you rated before show their current rating, so you can change it."] =
    "你离开队伍时，聊天中现在只会出现一条消息，而不是每位玩家一条。点击其中的[评价]，就会打开一个窗口，列出该队伍中的所有人。为每位玩家选择评价，然后点击保存。你评价过的玩家会显示当前评价，方便你修改。",
  -- 1.3.0 (TASK-053): Share..., its popups and the received lists
  ["Share…"] = "分享…",
  ["Share"] = "分享",
  ["Party"] = "队伍",
  ["A player…"] = "指定玩家…",
  ["Not in a party."] = "你不在队伍中。",
  ["No notes to share."] = "没有可分享的备注。",
  ["Only the first 500 are shared."] = "只会分享前500条。",
  ["All notes"] = "全部备注",
  ["Delete these"] = "删除这些",
  ["View"] = "查看",
  ["Decline"] = "拒绝",
  ["Receiving notes from %s…"] = "正在接收%s的备注…",
  ["%s stopped sharing."] = "%s已停止分享。",
  ["Found %d notes from %s."] = { other = "找到来自%2$s的%1$d条备注。" },
  ["Share %d notes with which player?"] = { other = "要与哪位玩家分享%d条备注？" },
  ["%s shares %d notes with you."] = { other = "%s要与你分享%d条备注。" },
  ["Delete the %d notes you received from %s on %s?"] = { other = "删除%3$s从%2$s收到的%1$d条备注吗？" },
  ["Share %d notes with:"] = { other = "分享%d条备注给：" },
  ["%s, %s: %d notes"] = { other = "%s，%s：%d条备注" },
  ["%d you already have will be skipped."] = { other = "将跳过%d条你已有的备注。" },
  ["%dd ago"] = { other = "%d天前" },
  ["%dw ago"] = { other = "%d周前" },
  ["%s %s: open a bug report to copy"] = "%s %s：打开可复制的错误报告",
  ["%s %s: show the tour again"] = "%s %s：再次显示导览",
  ["%s <name>: open your note on that character"] = "%s <名字>：打开你对该角色的备注",
  ["%s adapter off: %s is missing"] = "%s适配器已关闭：缺少%s",
  ["%s isn't available on this version of the game."] = "%s不适用于此游戏版本。",
  ["%s isn't loaded. Enable it in the AddOns list, type /reload, then import."] = "%s未加载。请在插件列表中启用它，输入 /reload，然后导入。",
  ["%s: open your codex"] = "%s：打开你的手册",
  ["%s:@@a slash reply's prefix: the addon name, then a colon"] = "%s：",
  ["(no surname)"] = "（无姓氏）",
  ["(unreadable)"] = "（无法读取）",
  ["Active"] = "激活",
  ["Adapters: %s"] = "适配器：%s",
  ["Added %s"] = "添加：%s",
  ["Apr@@short month name"] = "4月",
  ["At least one of icon or word stays on."] = "图标和文字至少保留一项。",
  ["Aug@@short month name"] = "8月",
  ["Bad@@rating word"] = "较差",
  ["Cancel"] = "取消",
  ["Chat locked (cached): %s"] = "聊天锁定（缓存）：%s",
  ["Chat ratings paused: %s. Back when it ends."] = "聊天评价已暂停：%s。结束后恢复。",
  ["Chattynator is loaded without its hyperlink frame: no note on hover there"] =
    "Chattynator已加载，但没有其超链接框体：在那里悬停不会显示备注",
  ["Client: %s (build %s, interface %s)"] = "客户端：%s（版本号 %s，界面 %s）",
  ["Guild notes about your own characters"] = "关于你自己角色的公会备注",
  ["Player Codex now asks the game which members of your guild are your own characters. A guildmate's note about one of them is no longer kept on your other characters, and one kept before is removed."] =
    "Player Codex 现在会向游戏确认公会中哪些成员是你自己的角色。公会成员对其中某个角色写的备注不会再保存在你的其他角色上，已经保存的也会被删除。",
  ["No rating request after a layer swap"] = "切换位面后不再询问评价",
  ["When you remove a player from your party in the open world, for example after a layer swap, Player Codex now asks you to rate them only if they were in your party for 5 minutes. In a dungeon, removing a player still asks at once. Players still in your party are also no longer taken for gone when the game briefly cannot show their names."] =
    "在野外将玩家移出队伍时（例如切换位面后），Player Codex现在只会在对方已在队伍中满5分钟时询问你是否要评价。在地下城中移出玩家，仍会立即询问。此外，当游戏短暂无法显示队友名字时，仍在队伍中的玩家不会再被当作已离开。",
  ["Report a bug in one click"] = "一键报告问题",
  ["Something not working? Click Report a bug… in the settings or in the minimap button's menu. The report is already selected: copy it with Ctrl+C and post it on Player Codex's CurseForge page."] =
    "有功能不正常？在设置或小地图按钮的菜单中点击“报告问题…”。报告已经选中：用 Ctrl+C 复制，然后发到 Player Codex 的 CurseForge 页面。",
  ["Guild notes in the note window"] = "备注窗口中的公会备注",
  ["When your guildmates wrote about a player, the note window now has two tabs: My note and Guild notes. Guild notes shows each of their notes in full, and History… shows every change."] =
    "如果公会成员写过某个玩家的备注，备注窗口现在会有两个标签页：“我的备注”和“公会备注”。“公会备注”完整显示他们的每条备注，“历史记录…”显示每次修改。",
  ["[Rate] always opens the rating window"] = "[评价]总是打开评价窗口",
  ["Clicking [Rate] in chat now always opens the window with the players to rate, also when there is only one. Player Codex also remembers your last 20 parties, so an older [Rate] still works."] =
    "现在点击聊天中的[评价]总会打开待评价玩家的窗口，即使只有一名玩家。Player Codex 还会记住你最近的 20 个队伍，所以较早的[评价]依然有效。",
  ["My note"] = "我的备注",
  ["Guild notes (%d)"] = "公会备注（%d）",
  ["History…"] = "历史记录…",
  ["Close"] = "关闭",
  ["Give this to the developer"] = "请把这些发给开发者",
  ["Copy it with Ctrl+C (Cmd+C on a Mac) and post it on Player Codex's CurseForge page, with what you were doing."] =
    "用 Ctrl+C（Mac 上为 Cmd+C）复制，发到 Player Codex 的 CurseForge 页面，并说明你当时在做什么。",
  ["Report a bug"] = "报告问题",
  ["Report a bug…"] = "报告问题…",
  ["Version: %s"] = "版本：%s",
  ["Codex Note"] = "手册备注",
  ["Commands:"] = "命令：",
  ["Copy notes and ratings from another notes addon. A player you already have in Player Codex keeps your note, unless the addon rates them worse: then it asks you."] =
    "从其他备注插件复制备注和评级。Player Codex中已有的玩家会保留你的备注，除非插件给的评级更差：这时会询问你。",
  ["Dec@@short month name"] = "12月",
  ["Delete"] = "删除",
  ["Delete note"] = "删除备注",
  ["Delete your note on %s?"] = "删除你对%s的备注吗？",
  ["Discard"] = "放弃",
  ["Discard your unsaved changes to %s?"] = "放弃对%s的未保存改动吗？",
  ["Don't get fooled twice."] = "别再被骗第二次。",
  ["Edit Codex Note"] = "编辑手册备注",
  ["Feb@@short month name"] = "2月",
  ["Found %d notes in %s."] = { other = "在%2$s中找到%1$d条备注。" },
  ["Full name unavailable here. Player Codex needs the full first and last name."] =
    "此处无法获取完整姓名。Player Codex需要完整的名字和姓氏。",
  ["Good / Neutral / Bad"] = "优秀 / 中立 / 较差",
  ["Good@@rating word"] = "优秀",
  ["Hidden names"] = "隐藏的名字",
  ["How ratings look"] = "评价的显示方式",
  ["Import"] = "导入",
  ["Import from"] = "导入来源",
  ["Import from %s"] = "从%s导入",
  ["Import from other addons"] = "从其他插件导入",
  ["Bring your notes from other addons"] =
    "从其他插件带来你的备注",
  ["Imported %d notes."] = { other = "已导入%d条备注。" },
  ["Jan@@short month name"] = "1月",
  ["Jul@@short month name"] = "7月",
  ["Jun@@short month name"] = "6月",
  ["Keep editing"] = "继续编辑",
  ["Level %d"] = "等级 %d",
  ["Mar@@short month name"] = "3月",
  ["May@@short month name"] = "5月",
  ["My own words"] = "自定义文字",
  ["Mythic+ dungeon"] = "史诗钥石地下城",
  ["Negative"] = "负面",
  ["Neutral"] = "中立",
  ["Neutral@@rating word"] = "中立",
  ["Next"] = "下一页",
  ["Next time they whisper you “inv”, you'll already know."] =
    "下次他们密你“组我”时，你早就心里有数了。",
  ["No notes match your search."] = "没有符合搜索条件的备注。",
  ["Not available during this match. The player's name is hidden by Blizzard until the match ends."] =
    "本场比赛中不可用。比赛结束前，暴雪会隐藏该玩家的名字。",
  ["Note"] = "备注",
  ["Notes:"] = "说明：",
  ["Nothing new to import."] = "没有可导入的新内容。",
  ["Nothing new to import. All %d notes are already in your codex."] = {
    other = "没有可导入的新内容。全部%d条备注都已在你的手册中。",
  },
  ["Nov@@short month name"] = "11月",
  ["Oct@@short month name"] = "10月",
  ["Okay"] = "确定",
  ["Options"] = "选项",
  ["Paused during combat. Back when it ends."] = "战斗中暂停。战斗结束后恢复。",
  ["Paused while Blizzard restricts addons."] = "暴雪限制插件期间暂停。",
  ["Paused while Blizzard restricts addons. Back when it ends."] = "暴雪限制插件期间暂停。限制结束后恢复。",
  ["Paused: %s"] = "已暂停：%s",
  ["Player Codex"] = "Player Codex",
  ["Player Codex debug"] = "Player Codex 调试",
  ["Positive"] = "正面",
  ["PvP match"] = "PvP比赛",
  ["Recent errors: %s"] = "最近的错误：%s",
  ["Restrictions: %s"] = "限制：%s",
  ["Right-click any player, on their portrait or their name in chat, and choose %s."] =
    "右键点击任意玩家的头像或聊天中的名字，然后选择%s。",
  ["Save"] = "保存",
  ["Saved notes come from another client (%s); kept as they are"] = "已保存的备注来自另一个客户端（%s）；已原样保留",
  ["Search notes"] = "搜索备注",
  ["Secret restrictions: %s"] = "秘密限制：%s",
  ["Sep@@short month name"] = "9月",
  ["Show icon"] = "显示图标",
  ["Show notes in player tooltips"] = "在玩家提示信息中显示备注",
  ["Show notes in the Group Finder"] = "在队伍查找器中显示备注",
  ["Show ratings in chat"] = "在聊天中显示评价",
  ["Show ratings in player lists"] = "在玩家列表中显示评价",
  ["Show the minimap button"] = "显示小地图按钮",
  ["Click: all notes"] = "点击：所有备注",
  ["Right-click: menu"] = "右键点击：菜单",
  ["Drag: move"] = "拖动：移动",
  -- 1.3.3 (TASK-056): the minimap button's menu
  ["What's new"] = "新内容",
  ["Hide the minimap button"] = "隐藏小地图按钮",
  -- 1.5.0 (TASK-058): guild sync
  ["Share notes with your guild automatically"] =
    "自动与公会共享备注",
  ["Turn on Guild sync in the settings, then tick Share with guild on a note. Guildmates who use Player Codex see it beside their own notes, and you see theirs. It keeps itself up to date: nobody has to send anything."] =
    "在设置中打开公会同步，然后在备注上勾选“与公会共享”。使用 Player Codex 的公会成员会在自己的备注旁看到它，你也会看到他们的备注。一切自动保持最新，谁都不用手动发送。",
  ["Guild notes, their history, and Ignore"] =
    "公会备注、历史记录与忽略",
  ["Your list of notes now has tabs: My notes, Guild notes and Received. Click a player in Guild notes to see every change, who wrote it and who brought it to you. If something looks wrong, ignore that change or that guildmate, and undo it later in the settings."] =
    "备注列表现在有标签页：我的备注、公会备注和收到的。在公会备注中点击一名玩家，就能看到每一次更改、谁写的以及谁转给你的。如果有不对劲的地方，可以忽略那次更改或那名公会成员，之后在设置中撤销。",
  ["The command is now /playercodex"] =
    "命令现在是 /playercodex",
  ["Type /playercodex to open your notes. The old /charactercodex still works."] =
    "输入 /playercodex 打开你的备注。旧的 /charactercodex 依然可用。",
  ["%s on %s: %s"] =
    "%s 关于 %s：%s",
  ["Guild notes come from your guildmates; Player Codex cannot prove who wrote them."] =
    "公会备注来自你的公会成员；Player Codex 无法证明是谁写的。",
  ["Guild sync"] =
    "公会同步",
  ["Ignored changes"] =
    "已忽略的更改",
  ["Ignored guildmates"] =
    "已忽略的公会成员",
  ["No changes ignored"] =
    "没有忽略的更改",
  ["No one ignored"] =
    "没有忽略任何人",
  ["Shares the notes you mark Share with guild with guildmates who use Player Codex, and shows theirs."] =
    "将你标记为“与公会共享”的备注分享给使用 Player Codex 的公会成员，并显示他们的备注。",
  ["Stop ignoring"] =
    "取消忽略",
  ["You are not in a guild."] =
    "你不在公会中。",
  ["Ignore"] =
    "忽略",
  ["Ignore everything %s writes or brings? You can undo this in Settings."] =
    "忽略%s写下或转来的所有内容？可以在设置中撤销。",
  ["Ignore everything from %s"] =
    "忽略来自%s的所有内容",
  ["Ignore this change"] =
    "忽略此更改",
  ["Ignored@@history: a change the player chose to ignore"] =
    "已忽略",
  ["Undo"] =
    "撤销",
  ["Write your own note"] =
    "写自己的备注",
  ["Your guild: %s"] =
    "你的公会：%s",
  ["Your guild: %s (they disagree)"] =
    "你的公会：%s（意见不一）",
  ["Your note"] =
    "你的备注",
  ["changed the note@@history"] =
    "修改了备注",
  ["changed the rating@@history"] =
    "修改了评价",
  ["new note@@history: a guildmate wrote a note"] =
    "新备注",
  ["removed the note@@history"] =
    "移除了备注",
  ["· brought by %s"] =
    "· 由%s转来",
  ["%d from your guild"] =
    { other = "来自公会：%d" },
  ["%s, %s"] =
    "%s，%s",
  ["Guild notes"] =
    "公会备注",
  ["My notes"] =
    "我的备注",
  ["No guild notes yet."] =
    "还没有公会备注。",
  ["Received@@the list window's tab: notes other players shared with you"] =
    "收到的",
  ["Share the %d notes shown with your guild?"] =
    { other = "与公会共享显示的%d条备注？" },
  ["Stop sharing the %d notes shown with your guild?"] =
    { other = "停止与公会共享显示的%d条备注？" },
  ["Share with guild"] =
    "与公会共享",
  ["Shared with your guild."] =
    "已与公会共享。",
  ["Stop sharing"] =
    "停止共享",
  ["Stop sharing with your guild"] =
    "停止与公会共享",
  ["Your guild@@the Share… menu: mark the notes shown Share with guild"] =
    "你的公会",
  ["Your guild@@tooltip: the header over the notes your guildmates shared"] =
    "你的公会",
  -- 1.4.0 (TASK-057): add a note by typing a name
  ["Open it"] = "打开",
  ["Save anyway"] = "仍然保存",
  ["Check again"] = "重新检查",
  ["You already have a note on %s. Open it? What you wrote here is discarded."] = "你已有对%s的备注。要打开吗？你在这里写的内容将被放弃。",
  ["%s is not online right now, or the name is misspelled. Save the note anyway?"] = "%s现在不在线，或者名字拼写有误。仍然保存这条备注吗？",
  ["Player Codex couldn't check %s right now. Save the note anyway?"] = "Player Codex现在无法检查%s。仍然保存这条备注吗？",
  ["Check"] = "检查",
  ["Type the character's full name."] = "请输入角色的完整姓名。",
  ["Your own realm when you leave it out."] = "不写服务器时，默认为你所在的服务器。",
  ["Checking…"] = "正在检查…",
  ["Not online right now, or the name is misspelled."] = "当前不在线，或者名字拼写有误。",
  ["No answer from the server. Try again in a moment."] = "服务器没有回应。请稍后再试。",
  ["Use the full name, for example Thrall Doomhammer."] = "请输入完整姓名，例如 Thrall Doomhammer。",
  ["That is not a character name."] = "这不是角色名。",
  ["Checking paused: %s. The name is saved as you typed it."] = "检查已暂停：%s。名字将按你输入的样子保存。",
  ["Checking paused while Blizzard restricts addons. The name is saved as you typed it."] =
    "暴雪限制插件期间检查已暂停。名字将按你输入的样子保存。",
  ["Add note…"] = "添加备注…",
  ["Add a note by typing a name"] = "输入名字添加备注",
  ["Click Add note… in your list of notes and type a character's name. Player Codex checks the name with /who and fills in their class, race, level and guild. If they are not online, you can still save the note."] =
    "在备注列表中点击添加备注…，然后输入角色名。Player Codex会用/who检查名字，并填入职业、种族、等级和公会。即使对方不在线，你仍然可以保存备注。",
  -- 1.1.0 (TASK-047): the practice tour and the minimap button
  ["Write a note"] = "写备注",
  ["Right-click any player and choose Codex Note. It works on names in chat, on portraits and in player lists. Try it here: click Codex Note."] =
    "右键点击任意玩家，然后选择手册备注。聊天中的名字、头像和玩家列表里都可以。在这里试试：点击手册备注。",
  ["Rate them"] = "评价",
  ["Pick how you rate this player: positive, neutral or negative."] = "选择你对这名玩家的评价：正面、中立或负面。",
  ["Add your note"] = "写下备注",
  ["Write what you want to remember about them."] = "写下你想记住的关于他的事。",
  ["Save it"] = "保存",
  ["Click Save to keep the note. This one is practice, so nothing is kept."] =
    "点击保存即可留下备注。这只是练习，所以什么都不会保留。",
  ["See it later"] = "以后认出他",
  ["Your rating shows next to their name in chat, in tooltips, in the Group Finder and in player lists. Hover the name to read your note. In PvP matches, ratings pause until the match ends."] =
    "你的评价会显示在聊天、鼠标提示、队伍查找器和玩家列表中他的名字旁边。鼠标悬停在名字上即可阅读你的备注。在PvP比赛中，评价会暂停到比赛结束。",
  ["Minimap button"] = "小地图按钮",
  ["A minimap button"] =
    "小地图上的新按钮",
  ["Click it to see all your notes. Right-click it for a menu with the settings, the tour and what's new. Drag it to move it."] =
    "点击它查看所有备注。右键点击它打开菜单，其中有设置、导览和新内容。拖动它可以移动位置。",
  ["All your notes"] = "所有备注",
  ["Every note in one place. Search by name and filter by rating. Type /playercodex to open it any time."] =
    "所有备注都在一处。可按名字搜索，按评价筛选。随时输入/playercodex打开。",
  ["Settings"] = "设置",
  ["Choose how ratings look, show or hide the minimap button, and import notes from other addons. Find this page under Options > AddOns > Player Codex."] =
    "选择评价的显示方式，显示或隐藏小地图按钮，并从其他插件导入备注。此页面位于选项 > 插件 > Player Codex。",
  ["Close your note window to continue."] = "请关闭备注窗口以继续。",
  ["Step %d of %d"] = "第%d步，共%d步",
  ["Back"] = "返回",
  ["Done"] = "完成",
  ["Not now"] = "以后再说",
  ["Whisper"] = "密语",
  ["Invite"] = "邀请",
  ["A clearer, step-by-step tour"] =
    "更清楚的分步导览",
  ["The tour now walks you through Player Codex one step at a time, with Back and Next buttons. It opens each window for you, so you can see everything without another player around. Start it with Show the tour below, or from the settings."] =
    "导览现在会用返回和下一页按钮，一步一步带你了解Player Codex。它会替你打开每个窗口，即使附近没有其他玩家也能看到全部内容。点击下方的显示导览，或在设置中开始。",
  ["A Player Codex button now sits on the edge of your minimap. Click it to see all your notes, or right-click it for a menu with the settings and more. You can drag it around the minimap, or hide it in the settings."] =
    "小地图边缘现在有一个Player Codex按钮。点击它查看你的所有备注，右键点击打开包含设置等选项的菜单。你可以把它拖到小地图周围的其他位置，或在设置中隐藏它。",
  ["Save is now on the right"] =
    "保存现在在右边",
  ["In the note window, Save is now the button on the far right, with Cancel to its left. Cancel closes the window without saving anything."] =
    "在备注窗口中，保存现在是最右边的按钮，取消在它的左边。取消会关闭窗口，不保存任何内容。",
  ["Player Codex in the addon menu"] =
    "插件菜单中的Player Codex",
  ["Player Codex now also appears in the game's addon menu, behind the small button with a number at the top right of your minimap. If an addon of yours gathers minimap buttons into one bar, the Player Codex button now joins that bar too."] =
    "Player Codex现在也会出现在游戏的插件菜单中，就在小地图右上角带数字的小按钮里。如果你的某个插件会把小地图按钮收进一个栏里，Player Codex的按钮现在也会进入该栏。",
  ["No more lost notes"] =
    "再也不会丢失备注",
  ["If you close a note with changes you haven't saved, Player Codex now asks first. Choose Discard to close without saving, or Keep editing to go back to your note. A click on Cancel by mistake no longer loses what you wrote."] =
    "关闭有未保存更改的备注时，Player Codex现在会先询问。选择放弃即可不保存并关闭，选择继续编辑则回到你的备注。误点取消不会再让你丢失写好的内容。",
  -- 1.2.0 (TASK-051): its news
  ["Rate the players you grouped with"] =
    "评价与你组队的玩家",
  ["When someone leaves your party after you've played together for 5 minutes, or you remove them, Player Codex asks in chat if you want to rate them. Click [Rate] in that message to give them a rating. Nothing pops up on its own, and you can turn this off in the settings."] =
    "有人在和你一起玩满5分钟后离开队伍，或被你移出队伍时，Player Codex会在聊天中询问你是否要评价对方。点击该消息中的[评价]即可给出评价。不会自动弹出任何窗口，你也可以在设置中关闭此功能。",
  -- 1.2.1 (TASK-052): its news
  ["Rating made simpler"] =
    "评价更简单了",
  ["Clicking [Rate] for one player now opens the note window, where you pick a rating and can write a note. When several players left, a window lists all of them: pick a rating for each, then click Save."] =
    "只有一名玩家时，点击[评价]现在会打开备注窗口，你可以在其中选择评价并写下备注。有多名玩家离开时，会有一个窗口列出所有人：为每人选择评价，然后点击保存。",
  -- 1.2.0 (TASK-051): the rate line in chat
  ["%s left your party. Do you want to rate them?"] =
    "%s离开了你的队伍。要评价这个角色吗？",
  ["Rate"] = "评价",
  -- the rate card
  ["Rate the players who left your group?"] =
    "要评价离开你队伍的玩家吗？",
  -- the rate line's setting
  ["Ask to rate players who leave your group"] = "玩家离开队伍时提示评价",
  ["Show the tour"] = "显示导览",
  ["Show word"] = "显示文字",
  ["Skipped %d."] = { other = "已跳过%d条。" },
  ["Standing"] = "关系",
  ["Start tour"] = "开始导览",
  ["Status"] = "状态",
  ["Stayed after the dungeon to help finish my quest."] = "地下城结束后留下来帮我完成了任务。",
  ["To import from other addons, they need to be active in the game during the import."] =
    "要从其他插件导入，导入时这些插件必须在游戏中处于启用状态。",
  ["Took the caster ring as a rogue. Never group again."] =
    "身为潜行者却拿走了法系戒指。再也不组了。",
  ["Turn on Show word to choose the words."] = "开启“显示文字”后可选择文字。",
  ["Turn on a status filter to see notes."] = "开启任一状态过滤即可查看备注。",
  ["Use the full name, for example /playercodex Thrall Doomhammer."] =
    "请输入完整姓名，例如 /playercodex Thrall Doomhammer。",
  ["What should you remember about them?"] = "你想记住关于这名玩家的什么？",
  ["%s %s: show what's new"] = "%s %s：显示新内容",
  ["A short tour of Player Codex"] =
    "Player Codex简短导览",
  ["Your ratings in the Group Finder"] =
    "队伍查找器中的评价",
  ["Ratings pause during PvP"] =
    "PvP期间评价会暂停",
  ["In PvP matches, and whenever Blizzard restricts addons, ratings in chat and in player lists pause. They come back as soon as it ends. Your notes are never lost, and Codex Note keeps working the whole time."] =
    "在PvP比赛中，以及暴雪限制插件的任何时候，聊天和玩家列表中的评价会暂停，结束后立即恢复。你的备注永远不会丢失，手册备注在此期间也一直可用。",
  -- TASK-043: 1.0.0's fifth news item (its title reuses "Import from other addons")
  ["Used iWillRemember, Global Ignore List, Blacklist Warden or Personal Player Notes before? You can copy their notes into Player Codex. Go to Options > AddOns > Player Codex and pick the addon under Import from."] =
    "用过iWillRemember、Global Ignore List、Blacklist Warden或Personal Player Notes？你可以把它们的备注复制到Player Codex中。前往选项 > 插件 > Player Codex，在导入来源中选择该插件。",
  ["Paused in battlegrounds and arenas. Back when you leave."] = "在战场和竞技场中暂停。离开后恢复。",
  ["New to Player Codex, or want a refresher? The tour shows you around in a few steps. Start it any time by typing /playercodex tour, or with Show the tour in the Player Codex settings."] =
    "初次使用Player Codex，或想重温一下？导览会用几个步骤带你了解全部功能。随时输入/playercodex tour，或在Player Codex设置中点击显示导览即可开始。",
  ["Your ratings in player lists"] =
    "玩家列表中的评价",
  ["Your ratings now also show in the /who list, in Recent Allies and in your guild's member list. Hover a name in any of them to read your note about that player."] =
    "现在/who列表、近期往来和公会成员名单中也会显示你的评价。在任意列表中将鼠标悬停在名字上，即可阅读你对该玩家的备注。",
  ["Version %s"] = "版本 %s",
  ["What's new in Player Codex"] = "Player Codex 新内容",
  ["When you look for a group, or players sign up to yours, your rating now shows next to the names of players you have a note on. Hover a name to read your note. To write a note, right-click a group or an applicant and choose Codex Note."] =
    "当你寻找队伍，或有玩家申请加入你的队伍时，你写过备注的玩家名字旁现在会显示你的评价。鼠标悬停在名字上即可阅读备注。要写备注，右键点击队伍或申请者，然后选择手册备注。",
  ["Your codex is empty"] = "你的手册是空的",
  ["and %d more"] = { other = "还有%d人" },
  ["boss encounter"] = "首领战",
  ["chat lockdown"] = "聊天锁定",
  ["edited %s"] = "编辑：%s",
  ["edited %s@@chat hover: when the note was last changed (today, 3 days ago, 21 Nov)"] = "编辑：%s",
  ["leader"] = "队长",
  ["no"] = "否",
  ["none"] = "无",
  ["off"] = "关",
  ["on"] = "开",
  ["restricted area"] = "受限区域",
  ["today"] = "今日",
  ["unknown"] = "未知",
  ["yes"] = "是",
})
