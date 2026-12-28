local _, ns = ...

-- Slash (CMD-001..004, NFR-006): the /playercodex command. Registered through Init at
-- PLAYER_LOGIN: nothing touches the game at file load, and nothing at all on an
-- unsupported client. It registers and runs whatever the restriction state: SAFE-009
-- lets the command and the note window run during a PvP match, so only the tour and news words
-- ask Guard.IsChatLocked() (neither is part of the note flow).
--   /playercodex         the codex list once TASK-013 sets the opener; the help until then
--   /playercodex debug   the Report a bug window (ReportWindow.Open, read at call time; 1.5.0), else, when it
--                           can't open, Guard.DebugReport(), one printed line each. The literal word
--                           (any case) wins over a name: a Retail character named Debug
--                           is reached as Debug-Realm
--   /playercodex tour    Tour.Start() (read at call time), printing nothing; while Blizzard
--                           restricts addons or in combat the reason instead, and nothing
--                           starts (TASK-038, CMD-005, ONB-REQ-025). The literal word (any
--                           case), as debug: a Retail character named Tour is Tour-Realm
--   /playercodex news    the What's new card with the current version's news (TASK-044,
--                           CMD-006, ONB-REQ-035): WhatsNew.Show(News.Latest()), read at call
--                           time, printing nothing; while Blizzard restricts addons, in combat or
--                           in a battleground or an arena the reason instead. The literal word
--                           (any case), as debug
--   /playercodex <name>  the note window for Names.Key(name). The typed name heads a
--                           new note only: an existing note keeps its stored name. A name
--                           without a surname (the Forever form) gets the full-name
--                           explanation and opens nothing (CMD-004); text that keys to
--                           nothing gets the help
--   Slash.COMMAND            "/playercodex", the same in every locale (CMD-001; "/charactercodex" until 1.5.0)
--   Slash.ALIAS              "/charactercodex", the old command, registered second (SLASH_PLAYERCODEX2)
--   Slash.SetListOpener(fn) -> ok  fn() opens the codex list (TASK-013). false, and the
--                           opener kept, for anything that is not a function
-- The handler is one Guard.Safe wrapper, built at file load. The client calls it as
-- (msg, editBox), msg trimmed, directly and not through securecall
-- (ChatFrameEditBox.lua:269-271), so without the wrapper a throw would reach the error
-- UI. msg is vetted first; unreadable or not text, it gets the help and nothing of it is
-- used. Output goes through print, from the handler only (NFR-006); replies come from
-- L / Locale.format and never echo the typed text.
local Slash = {}
ns.Slash = Slash

local Guard, Names, Store, Util = ns.Guard, ns.Names, ns.Store, ns.Util
local L, Locale = ns.L, ns.Locale

Slash.COMMAND = "/playercodex"
Slash.ALIAS = "/charactercodex" -- the command until 1.5.0: old macros and habits keep working
local DEBUG = "debug"
local TOUR = "tour"
local NEWS = "news"

local listOpener

function Slash.SetListOpener(fn)
  if type(fn) ~= "function" then return false end
  listOpener = fn
  return true
end

-- A one-line reply: the gold "Player Codex:", then the text in white. The prefix is a key
-- of its own, built when the reply is printed, so a translation can space its colon
-- (French "Player Codex :").
local function say(text)
  print("|cffffd100" .. Locale.format("%s:@@a slash reply's prefix: the addon name, then a colon", L["Player Codex"])
    .. "|r " .. text)
end

local function help()
  say(L["Commands:"])
  if listOpener then print("  " .. Locale.format("%s: open your codex", Slash.COMMAND)) end
  print("  " .. Locale.format("%s <name>: open your note on that character", Slash.COMMAND))
  print("  " .. Locale.format("%s %s: open a bug report to copy", Slash.COMMAND, DEBUG))
  print("  " .. Locale.format("%s %s: show what's new", Slash.COMMAND, NEWS))
  print("  " .. Locale.format("%s %s: show the tour again", Slash.COMMAND, TOUR))
end

local function inCombat()
  local c = InCombatLockdown()
  return not Guard.CanRead(c) or c == true
end

-- The tour from step 1 (Tour.Start, read now); while Blizzard restricts addons or in combat the
-- reason instead, and nothing starts (ONB-REQ-025).
local function startTour()
  if Guard.IsChatLocked() then return say(L["Paused while Blizzard restricts addons. Back when it ends."]) end
  if inCombat() then return say(L["Paused during combat. Back when it ends."]) end
  ns.Tour.Start()
end

-- The What's new card with the current version's news (WhatsNew and News read now); while
-- Blizzard restricts addons or in combat the reason instead, and nothing shows.
local function showNews()
  if Guard.IsChatLocked() then return say(L["Paused while Blizzard restricts addons. Back when it ends."]) end
  if inCombat() then return say(L["Paused during combat. Back when it ends."]) end
  if not ns.Tour.CanShowCard() then return say(L["Paused in battlegrounds and arenas. Back when you leave."]) end
  ns.WhatsNew.Show(ns.News.Latest())
end

-- The report; when building it fails, its title and the recorded errors as they are
-- (the newest is the failure that broke it).
local report = Guard.Safe(function() return Guard.DebugReport() end, function()
  local lines = { L["Player Codex debug"] }
  for _, e in ipairs(Guard.Errors()) do lines[#lines + 1] = "  " .. e.msg end
  return lines
end)

local function printReport()
  for _, line in ipairs(report()) do print(line) end
end

-- 1.5.0 (TASK-058; the owner, 2026-12-28): the Report a bug window (read at call time), the report selected to
-- copy, since chat can't be copied; the printed lines when it can't open (not loaded, false, or a failure).
local openReport = Guard.Safe(function() return ns.ReportWindow ~= nil and ns.ReportWindow.Open() == true end)
local function debugReport()
  if openReport() ~= true then printReport() end
end

local function openNote(text)
  local key, full = Names.Key(text)
  if key == nil then return help() end
  if not full then return say(L["Use the full name, for example /playercodex Thrall Doomhammer."]) end
  local context
  if Store.Get(key) == nil then context = { name = Names.Display(text) } end
  ns.NoteWindow.Open(key, context)
end

local function handle(msg)
  if not Guard.CanRead(msg) or type(msg) ~= "string" then return help() end
  local text = Util.trim(msg)
  if text == "" then
    if listOpener then return listOpener() end
    return help()
  end
  if Util.fold(text) == DEBUG then return debugReport() end
  if Util.fold(text) == TOUR then return startTour() end
  if Util.fold(text) == NEWS then return showNews() end
  return openNote(text)
end

local handler = Guard.Safe(function(msg) handle(msg) end)

ns.Init.Register("Slash", function()
  SLASH_PLAYERCODEX1 = Slash.COMMAND
  SLASH_PLAYERCODEX2 = Slash.ALIAS
  SlashCmdList.PLAYERCODEX = handler
end)
