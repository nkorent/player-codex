local _, ns = ...

-- RetailMenu (TASK-033; group-finder.md M8; LFG-026/027/035/036; DR-014 amended): the Codex Note
-- entries in Retail's Premade Groups menus. Init.Register("GroupMenuRetail"): at PLAYER_LOGIN two
-- Menu.ModifyMenu callbacks, each one Guard.Safe wrapper made here once, the only ModifyMenu tags
-- outside Menu.lua (the static menu rule):
--   MENU_LFG_FRAME_SEARCH_ENTRY (LFGList.lua:3496-3498)  onSearch(owner, root): Blizzard gives no
--       contextData; the owner is the search row, whose resultID the update set (:3421). A readable
--       table owner and a readable number id, else nothing; then GroupMenu.Add(root,
--       GroupMenu.Names(resultID))
--   MENU_LFG_FRAME_MEMBER_APPLY (LFGList.lua:2204-2206)  onApplicant(owner, root): the owner is the
--       applicant member frame; its parent's applicantID and its own memberIdx (:2208-2209), each a
--       readable number, else nothing; then one entry for GetApplicantMemberInfo's name (:2210)
-- Part of the note flow (SAFE-009, LFG-035): neither asks the lock or lfgNotes (LFG-036); every
-- value passes Guard.CanRead and a type check before any use. They are registered on every client:
-- Forever's menus never carry these tags, so nothing runs there.
local Guard, GroupMenu = ns.Guard, ns.GroupMenu

local function onSearch(owner, root)
  if not Guard.CanRead(owner) or type(owner) ~= "table" then return end
  local resultID = owner.resultID
  if not Guard.CanRead(resultID) or type(resultID) ~= "number" then return end
  GroupMenu.Add(root, GroupMenu.Names(resultID))
end
onSearch = Guard.Safe(onSearch)

local function onApplicant(owner, root)
  if not Guard.CanRead(owner) or type(owner) ~= "table" then return end
  local parent = owner:GetParent()
  if not Guard.CanRead(parent) or type(parent) ~= "table" then return end
  local applicantID, memberIdx = parent.applicantID, owner.memberIdx
  if not Guard.CanRead(applicantID) or type(applicantID) ~= "number" then return end
  if not Guard.CanRead(memberIdx) or type(memberIdx) ~= "number" then return end
  local name = C_LFGList.GetApplicantMemberInfo(applicantID, memberIdx)
  GroupMenu.Add(root, { { name = name, leader = false } })
end
onApplicant = Guard.Safe(onApplicant)

ns.Init.Register("GroupMenuRetail", function()
  Menu.ModifyMenu("MENU_LFG_FRAME_SEARCH_ENTRY", onSearch)
  Menu.ModifyMenu("MENU_LFG_FRAME_MEMBER_APPLY", onApplicant)
end)
