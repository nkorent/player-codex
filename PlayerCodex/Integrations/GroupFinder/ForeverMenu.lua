local _, ns = ...

-- ForeverMenu (TASK-034; group-finder.md M8; LFG-028..037; DR-014 amended): "Codex Note" in the
-- right-click menu of a row of Forever's LFG browse list. That menu has no tag (Blizzard_LFGVanilla_Browse
-- .lua:1008-1041), so Menu.ModifyMenu cannot reach it: a post-hook on Menu.PopulateDescription, through
-- which MenuUtil.CreateContextMenu builds every context menu (MenuUtil.lua:151-160, Menu.lua:2762-2765),
-- adds the entries only to the menu of the row being right-clicked.
-- Init.Register("GroupMenuForever"): at PLAYER_LOGIN Compat.Watch runs activate once that LoadOnDemand
-- addon is loaded. activate checks LFGBrowseFrame (a table), LFGBrowseSearchEntry_Update,
-- Menu.PopulateDescription and GetAppropriateTopLevelParent (functions); one missing gives
-- false, <its name> and no hook. Else exactly two hooks:
--   hooksecurefunc("LFGBrowseSearchEntry_Update", track)  track(row): a readable table with a HookScript
--       function, seen for the first time (a weak set), gets HookScript("PreClick", pre) and
--       HookScript("PostClick", post). It reads no other game value
--   hooksecurefunc(Menu, "PopulateDescription", populated)
-- One click runs the row's PreClick, its OnClick (which builds the menu: Browse.lua:521-532) and its
-- PostClick, in that order (C side). pre(row, button) records the row for a readable "RightButton";
-- post clears it. populated(_, owner, description) returns at once, reading nothing, while no row is
-- recorded, and when owner is not the region the row's menu is built for: LFGBrowseFrame.SearchEntryDropDown,
-- which Forever 1.60.1 never defines, else GetAppropriateTopLevelParent(), as MenuUtil.CreateContextMenu
-- picks it (MenuUtil.lua:152-154). Then it takes the recorded row (one menu per click), refuses a row
-- that is not shown, reads the row's resultID (a readable number) and calls
-- GroupMenu.Add(description, GroupMenu.Names(resultID)): the current result's names, after a divider.
-- The owner is a frame (never a secret value: DR-010), compared raw. Part of the note flow (SAFE-009,
-- LFG-035): nothing here asks the lock or lfgNotes (LFG-036). track, pre, post and populated are
-- Guard.Safe wrappers made here once.
local Guard, GroupMenu = ns.Guard, ns.GroupMenu

local hooked = setmetatable({}, { __mode = "k" }) -- [row] = true once its PreClick and PostClick are hooked
local recorded -- the row whose right-click is running, between its PreClick and its PostClick
local browse -- LFGBrowseFrame (activate)

-- The region the browse row's menu is built for (Browse.lua:1014, MenuUtil.lua:152-154).
local function menuOwner()
  return browse.SearchEntryDropDown or GetAppropriateTopLevelParent()
end

local function pre(row, button)
  if Guard.CanRead(button) and button == "RightButton" then recorded = row end
end
pre = Guard.Safe(pre)

local function post()
  recorded = nil
end
post = Guard.Safe(post)

local function track(row)
  if not Guard.CanRead(row) or type(row) ~= "table" or type(row.HookScript) ~= "function" then return end
  if hooked[row] then return end
  hooked[row] = true
  row:HookScript("PreClick", pre)
  row:HookScript("PostClick", post)
end
track = Guard.Safe(track)

local function populated(_, owner, description)
  local row = recorded
  if row == nil or not rawequal(owner, menuOwner()) then return end
  recorded = nil
  local isShown = row:IsShown()
  if not Guard.CanRead(isShown) or isShown ~= true then return end
  local resultID = row.resultID
  if not Guard.CanRead(resultID) or type(resultID) ~= "number" then return end
  GroupMenu.Add(description, GroupMenu.Names(resultID))
end
populated = Guard.Safe(populated)

local function activate()
  if type(LFGBrowseFrame) ~= "table" then return false, "LFGBrowseFrame" end
  if type(LFGBrowseSearchEntry_Update) ~= "function" then return false, "LFGBrowseSearchEntry_Update" end
  if type(Menu) ~= "table" or type(Menu.PopulateDescription) ~= "function" then
    return false, "Menu.PopulateDescription"
  end
  if type(GetAppropriateTopLevelParent) ~= "function" then return false, "GetAppropriateTopLevelParent" end
  browse = LFGBrowseFrame
  hooksecurefunc("LFGBrowseSearchEntry_Update", track)
  hooksecurefunc(Menu, "PopulateDescription", populated)
  return true
end

ns.Init.Register("GroupMenuForever", function()
  ns.Compat.Watch("GroupMenuForever", "Blizzard_GroupFinder_VanillaStyle", activate)
end)
