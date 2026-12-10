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
  ["Share your notes"] =
    "分享你的备注",
  ["In the list of notes, Share… sends the notes shown to your party or a player. They choose to take them; a player they rate better is theirs to decide."] =
    "在备注列表中，分享…会把显示的备注发给你的队伍或一位玩家。对方决定是否接收；对方评价更好的玩家由对方决定。",
  ["Imports ask first"] =
    "导入会先询问",
  ["When an import rates a player worse than you do, it asks you, one player at a time."] =
    "导入对某位玩家的评级比你的更差时，会逐个询问你。",
  -- 1.3.1 (TASK-054): the news
  ["See what comes in"] =
    "导入前先查看",
  ["Before an import or a shared list saves anything, a window lists every note it brings, with Cancel and Import."] =
    "导入或分享的列表保存任何内容之前，会有一个窗口列出它带来的每条备注，可选择取消或导入。",
  ["Quiet for rated players"] =
    "已评价的玩家不再提示",
  ["When a player you already have a note on leaves your party, no line in chat asks to rate them."] =
    "已有备注的玩家离开队伍时，聊天中不再出现询问评价的提示行。",
  -- 1.3.1 (TASK-054): the party you leave, its line, card heading and news
  ["You left your party. Do you want to rate them?"] =
    "你离开了队伍。要评价队伍中的玩家吗？",
  ["Rate the players from your party?"] =
    "要评价你队伍中的玩家吗？",
  ["Rate the whole party"] =
    "评价整个队伍",
  ["When you leave a party, one line in chat asks to rate it, and [Rate] opens a card with everyone who was in it."] =
    "你离开队伍时，聊天中会出现一行询问是否评价，点击[评价]会打开一张卡片，列出队伍中的所有人。",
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
  ["%s %s: print the addon's state for a bug report"] = "%s %s：输出插件状态，用于错误报告",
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
  ["Click: settings"] = "点击：设置",
  ["Right-click: all notes"] = "右键点击：所有备注",
  ["Drag: move"] = "拖动：移动",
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
  ["Click it to open the settings. Right-click it to see all your notes. Drag it to move it."] =
    "点击它打开设置。右键点击它查看所有备注。拖动它可以移动位置。",
  ["All your notes"] = "所有备注",
  ["Every note in one place. Search by name and filter by rating. Type /charactercodex to open it any time."] =
    "所有备注都在一处。可按名字搜索，按评价筛选。随时输入/charactercodex打开。",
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
  ["A clearer tour"] = "更清楚的导览",
  ["Step by step, with Back and Next. It opens each window for you. Show the tour below, or in Options."] =
    "一步一步，用返回和下一页前进。它会替你打开每个窗口。在下方或选项中开始。",
  ["Click it for the settings, right-click it for all your notes. You can hide it in Options."] =
    "点击打开设置，右键点击查看所有备注。可以在选项中隐藏。",
  ["Save on the right"] = "保存移到右边",
  ["In the note window, Save is now on the far right and Cancel left of it. Cancel closes without saving."] =
    "在备注窗口中，保存现在在最右边，取消在它的左边。取消会关闭窗口且不保存。",
  ["Addon list on the minimap"] = "小地图上的插件列表",
  ["Player Codex is also listed behind the small button with a number at the minimap's top right. Addons that gather minimap buttons now take its button too."] =
    "Player Codex也列在小地图右上角带数字的小按钮里。收纳小地图按钮的插件现在也会收纳它的按钮。",
  ["No lost notes"] = "备注不再丢失",
  ["Closing a note with unsaved changes now asks first, so a misclick on Cancel loses nothing."] =
    "关闭有未保存更改的备注时，现在会先询问。误点取消也不会丢失内容。",
  -- 1.2.0 (TASK-051): its news
  ["Rate your group"] = "评价你的队伍",
  ["When someone leaves your party after 5 minutes, or you remove them, a line in chat asks if you want to rate them. Turn it off in Options."] =
    "有人在队伍中待满5分钟后离开，或被你移出队伍时，聊天中会出现一行提示，询问你是否要评价对方。可以在选项中关闭。",
  -- 1.2.1 (TASK-052): its news
  ["Rate with Save"] = "评价后保存",
  ["[Rate] for one player opens the note window. For several, pick each rating, then click Save."] =
    "只有一名玩家时，点击[评价]会打开备注窗口。有多名玩家时，为每人选择评价，然后点击保存。",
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
  ["Use the full name, for example /charactercodex Thrall Doomhammer."] =
    "请输入完整姓名，例如 /charactercodex Thrall Doomhammer。",
  ["What should you remember about them?"] = "你想记住关于这名玩家的什么？",
  ["%s %s: show what's new"] = "%s %s：显示新内容",
  ["A short tour"] = "简短导览",
  ["Group Finder"] = "队伍查找器",
  ["Ratings during PvP"] = "PvP中的评价",
  ["In PvP matches and while Blizzard restricts addons, ratings in chat and in the lists pause and come back when it ends. Your notes stay, and Codex Note still works."] =
    "在PvP比赛中以及暴雪限制插件期间，聊天和列表中的评价会暂停，结束后恢复。你的备注不会丢失，手册备注依然可用。",
  -- TASK-043: 1.0.0's fifth news item (its title reuses "Import from other addons")
  ["iWillRemember, Global Ignore List, Blacklist Warden and Personal Player Notes: Options > AddOns > Player Codex > Import from."] =
    "iWillRemember、Global Ignore List、Blacklist Warden和Personal Player Notes：选项 > 插件 > Player Codex > 导入来源。",
  ["Paused in battlegrounds and arenas. Back when you leave."] = "在战场和竞技场中暂停。离开后恢复。",
  ["New to Player Codex, or want a refresher? /charactercodex tour, or Show the tour in Options."] =
    "初次使用Player Codex，或想重温一下？输入/charactercodex tour，或在选项中点击显示导览。",
  ["Player lists"] = "玩家列表",
  ["Ratings now show in /who, Recent Allies and your guild's member list too. Hover a name to read your note."] =
    "现在/who、近期往来和公会成员名单中也会显示评价。鼠标悬停在名字上即可阅读你的备注。",
  ["Version %s"] = "版本 %s",
  ["What's new in Player Codex"] = "Player Codex 新内容",
  ["Your ratings show next to names in the Group Finder; hover a name for your note. Right-click a group or an applicant and choose Codex Note."] =
    "你的评价会显示在队伍查找器中的名字旁；鼠标悬停在名字上即可查看备注。右键点击队伍或申请者，然后选择手册备注。",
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
