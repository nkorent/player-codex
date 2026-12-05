-- Look-alikes that must pass every static rule. Never loaded.
-- Banned names in comments are ignored: SendChatMessage("x") fs:SetFont( hooksecurefunc
-- LibStub Libs\AceDB SecureActionButtonTemplate SecureHandlerWrapScript Fonts\FRIZQT__.TTF
--[[ So are block comments:
GameTooltip = nil
SendChatMessage("x")
]]
--[==[ with levels ]] too
SendAddonMessage("x")
]==]
local addonName, ns = ...
local Foo = {}
local Guard, Store = {}, {}
local function Helper() end
Foo.bar = 1
function Foo.Baz() end
function Guard:Start() end
Store.items = {}
PlayerCodexDB = PlayerCodexDB or {}
PlayerCodexCharDB = {}
function PlayerCodex_OnAddonCompartmentClick() end
SLASH_PLAYERCODEX1 = "/charactercodex"
SLASH_PLAYERCODEX2 = "/codex"
SlashCmdList.PLAYERCODEX = function() end
SlashCmdList["PLAYERCODEX"] = Helper
function SlashCmdList.PLAYERCODEXDEBUG() end
UISpecialFrames[#UISpecialFrames + 1] = "PlayerCodexNoteWindow"
StaticPopupDialogs.PLAYERCODEX_DELETE = {
Text = "Delete?",
OnAccept = Helper,
Button1 = "Yes",
}
StaticPopupDialogs["PLAYERCODEX_CONFIRM"] = {
  text = "{ not a brace }",
}
if Foo == Helper then Foo.bar = 2 end
local A, B = 1, 2
if A == B then Foo.bar = 3 end
local fs = UIParent:CreateFontString(nil, "ARTWORK")
fs:SetFontObject(GameFontNormal)
local MyFont = GameFontNormal
local button = CreateFrame("Button", nil, UIParent, "InsecureActionButtonTemplate")
ns.text = "Fonts are fine in prose; so is a sentence ending in otf"
ns.escaped = "a \"quoted\" GameTooltip = nil"
ns.long = [[
GameTooltip = nil
]]
local function counter()
  local count = 0
  count = count + 1
  return count
end
local t = {}
rawset(t, "k", 1)
t["Send" .. "Chat"] = counter
local SlashTable = SlashCmdList
SlashTable.PLAYERCODEXALIAS = Helper
PlayerCodexDB.notes = {}
function ns.Later()
  PlayerCodexCharDB = PlayerCodexCharDB or {}
  UISpecialFrames[#UISpecialFrames + 1] = "PlayerCodexOther"
end
local AddInitializedFrameCallbacks = 1 -- a longer name, not the hook (TASK-035)
-- TASK-045: another addon's SavedVariables read raw, by a constant name, no metamethod
local foreign = rawget(_G, "SomeAddonDB")
local function readLater() return type(rawget(_G, "OtherAddonDB")) end
local function tail() return rawget(_G, "TailAddonDB") end
return addonName, MyFont, button
