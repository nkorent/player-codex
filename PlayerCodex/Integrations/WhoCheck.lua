local _, ns = ...

-- WhoCheck (1.4.0, TASK-057; docs/superpowers/specs/2026-12-22-add-note-by-name-design.md "The /who
-- check"): whether a typed name is a character online now, and their details, through one /who.
--   WhoCheck.TIMEOUT  5: seconds to wait for the answer
--   WhoCheck.Query(display) -> filter | nil  'n-"<first part>"': the name before its first space
--       (Forever's "First Surname") or hyphen (Retail's "Name-Realm"); nil for nothing readable. The
--       exact form the server needs is checked in game (in-game checklist AN-03)
--   WhoCheck.Start(key, display, onDone) -> started
--       key      the typed name's key (Names.Key); display the name as typed or shown
--       false (onDone never runs) for a key or display that is no readable text, a Query of nil,
--       while Guard.IsChatLocked() (no /who under a restriction), or without C_FriendList.SendWho.
--       Otherwise any wait in progress ends without its callback, whoToUi goes on
--       (C_FriendList.SetWhoToUi(true): the answer comes as WHO_LIST_UPDATE, never as chat lines) and
--       C_FriendList.SendWho(Query(display), Enum.SocialWhoOrigin.Social) is sent at once. SendWho is
--       restricted to a hardware event (FriendListDocumentation.lua:330-342 HasRestrictions): Start
--       is called from the player's click or Enter itself, never from a timer.
--       The timeout is set before SendWho: if SendWho throws, the error goes on to the caller (its
--       Guard.Safe keeps it for the debug report) and the wait still ends as "timeout".
--     onDone(result, info), once, under its own Guard.Safe:
--       "found"     a result whose fullName keys as key (Names.Key); info { name, class, race, level,
--                   guild } from its fullName (Names.Display), filename, raceStr, level (a whole number
--                   from 1) and fullGuildName, each only when readable (Guard.CanRead) and non-empty
--       "notfound"  the first WHO_LIST_UPDATE has no such result (/who finds only characters online
--                   now; a /who someone else sent in the meantime counts as this one's answer)
--       "timeout"   no WHO_LIST_UPDATE within TIMEOUT seconds; a later one is ignored
--       "restricted"  Guard turned locked during the wait
--   WhoCheck.Cancel()  ends a wait in progress without its callback
--   WhoCheck.Busy() -> waiting
-- Whenever a wait ends, WHO_LIST_UPDATE is unregistered and whoToUi goes back to what Blizzard's own
-- who lists set: on while one shows (Retail WhoFrame, FriendsFrame.xml:1083-1094; Forever
-- LFGWhoListFrame, WhoList.lua:249-255), else off. Every value read from the game is vetted first
-- (DR-005); nothing is printed (PRD-NFR-REQ-006).
local WhoCheck = {}
ns.WhoCheck = WhoCheck

local Guard, Names, Util = ns.Guard, ns.Names, ns.Util

WhoCheck.TIMEOUT = 5

local frame
local serial = 0 -- the wait in progress; each Start and every end moves it on
local waiting -- { key, onDone } while a /who is out
local subscribed = false

local function readableString(v)
  if Guard.CanRead(v) and type(v) == "string" and v ~= "" then return v end
  return nil
end

function WhoCheck.Query(display)
  local s = readableString(display)
  s = s and Util.trim(s)
  if not s or s == "" then return nil end
  local first = s:match("^[^%s%-]+")
  if not first then return nil end
  return ('n-"%s"'):format(first)
end

-- A Blizzard who list's frame (its global, read at call time) shows.
local function listShown(f)
  if not Guard.CanRead(f) or type(f) ~= "table" or type(f.IsShown) ~= "function" then return false end
  local shown = f:IsShown()
  return Guard.CanRead(shown) and shown == true
end

local function restoreToUi()
  if not (C_FriendList and C_FriendList.SetWhoToUi) then return end
  C_FriendList.SetWhoToUi(listShown(WhoFrame) or listShown(LFGWhoListFrame))
end

-- Ends the wait in progress (if any) and gives its callback, or nil.
local function finish()
  local w = waiting
  if not w then return nil end
  waiting = nil
  serial = serial + 1
  if frame then frame:UnregisterEvent("WHO_LIST_UPDATE") end
  restoreToUi()
  return w.onDone
end

local function level(v)
  if Guard.CanRead(v) and type(v) == "number" and v >= 1 and v % 1 == 0 then return v end
  return nil
end

-- The result whose name keys as key, read as the note's details; nil when none does.
local function match(key)
  local n = C_FriendList.GetNumWhoResults()
  if not Guard.CanRead(n) or type(n) ~= "number" then return nil end
  for i = 1, n do
    local info = C_FriendList.GetWhoInfo(i)
    if Guard.CanRead(info) and type(info) == "table" then
      local fullName = readableString(info.fullName)
      if fullName and Names.Key(fullName) == key then
        return {
          name = Names.Display(fullName),
          class = readableString(info.filename),
          race = readableString(info.raceStr),
          level = level(info.level),
          guild = readableString(info.fullGuildName),
        }
      end
    end
  end
  return nil
end

local onEvent = Guard.Safe(function()
  local w = waiting
  if not w then return end
  local found = match(w.key)
  local onDone = finish()
  if found then return onDone("found", found) end
  onDone("notfound")
end)

local onGuard = Guard.Safe(function()
  if waiting and Guard.IsChatLocked() then finish()("restricted") end
end)

function WhoCheck.Start(key, display, onDone)
  if not readableString(key) or not readableString(display) or type(onDone) ~= "function" then return false end
  local query = WhoCheck.Query(display)
  if not query or Guard.IsChatLocked() then return false end
  if not (C_FriendList and C_FriendList.SendWho and C_FriendList.SetWhoToUi) then return false end
  finish() -- the one in progress ends without its callback
  if not frame then
    frame = CreateFrame("Frame")
    frame:SetScript("OnEvent", onEvent)
  end
  if not subscribed then
    Guard.OnChange(onGuard)
    subscribed = true
  end
  waiting = { key = key, onDone = Guard.Safe(onDone) }
  local mine = serial
  frame:RegisterEvent("WHO_LIST_UPDATE")
  C_FriendList.SetWhoToUi(true)
  -- the timer first: a SendWho that throws (the error reaching the caller's Guard.Safe) still ends the
  -- wait, as no answer
  C_Timer.After(WhoCheck.TIMEOUT, Guard.Safe(function()
    if serial == mine and waiting then finish()("timeout") end
  end))
  local origin = Enum and Enum.SocialWhoOrigin and Enum.SocialWhoOrigin.Social
  C_FriendList.SendWho(query, origin)
  return true
end

function WhoCheck.Cancel()
  finish()
end

function WhoCheck.Busy()
  return waiting ~= nil
end
