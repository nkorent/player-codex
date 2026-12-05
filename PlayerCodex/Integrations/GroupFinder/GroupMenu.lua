local _, ns = ...

-- GroupMenu (TASK-033; group-finder.md M8; LFG-026..037; DR-014 amended): the Codex Note entries
-- of the Group Finder's right-click menus, shared by RetailMenu and ForeverMenu (TASK-034). No hook,
-- frame or registration of its own; one client global, C_LFGList, read in Names.
--   GroupMenu.MAX_NAMES (40): the members read, at most (a raid)
--   GroupMenu.Names(resultID) -> names  { { name = <raw>, leader = bool } }: the leader
--       (GetSearchResultInfo(resultID).leaderName, leader = true), then GetSearchResultPlayerInfo
--       (resultID, i).name for i = 1 .. min(numMembers, MAX_NAMES) (leader = false; the leader's own
--       row is a repeat Add merges). Every value passes Guard.CanRead and a type check first: a
--       resultID that is no readable number, or a result that is no readable table, gives {} before
--       any further call; an unreadable or odd numMembers gives the leader alone. A readable nil name
--       is dropped; an unreadable one is kept as it is (never compared), so it gives its reason entry
--   GroupMenu.Add(root, names) -> count  the entries for names on root (a menu description):
--       MenuEntry.FromName for each, nils dropped; one entry per key (a name without a key: one per
--       name), the leader flag kept; every unreadable name collapsed into one disabled entry, last;
--       the leader first, then listing order. 0: nothing is added. 1: a divider, then one button,
--       "Codex Note" or "Edit Codex Note" (a reason entry: "Codex Note", disabled). 2 or more: a
--       divider, a "Codex Note" button and under it one button per entry, the escaped name (" · "
--       .. L["leader"] after the leader's) or "Hidden names". MenuEntry.AddButton makes each button,
--       so a noted name carries its marker and a reason its tooltip. Every name, key and label is
--       worked out before the first Create call: a failure leaves no stray divider (NFR-004)
-- Part of the note flow (SAFE-009, LFG-035): nothing here asks the lock or lfgNotes (LFG-036).
local GroupMenu = {}
ns.GroupMenu = GroupMenu

local Guard, MenuEntry, Format, L = ns.Guard, ns.MenuEntry, ns.Format, ns.L

GroupMenu.MAX_NAMES = 40

local DOT = " \194\183 " -- " · ", U+00B7

-- name on the list, unless it is a readable nil (an unreadable name is kept, never compared).
local function add(names, name, leader)
  if not Guard.CanRead(name) or name ~= nil then names[#names + 1] = { name = name, leader = leader } end
end

function GroupMenu.Names(resultID)
  local names = {}
  if not Guard.CanRead(resultID) or type(resultID) ~= "number" then return names end
  local api = C_LFGList
  local info = api.GetSearchResultInfo(resultID)
  if not Guard.CanRead(info) or type(info) ~= "table" then return names end
  add(names, info.leaderName, true)
  local count = info.numMembers
  if not Guard.CanRead(count) or type(count) ~= "number" then return names end
  for i = 1, math.min(count, GroupMenu.MAX_NAMES) do
    local player = api.GetSearchResultPlayerInfo(resultID, i)
    if Guard.CanRead(player) and type(player) == "table" then add(names, player.name, false) end
  end
  return names
end

-- The entries for names, in menu order: the leaders, then the others (each in listing order), then
-- the one entry that stands for every unreadable name (FromName's { reason } without a display).
local function entries(names)
  local list, seen, hidden = {}, {}, nil
  for _, n in ipairs(names) do
    local e = MenuEntry.FromName(n.name)
    if e ~= nil and e.display == nil then
      hidden = hidden or e
    elseif e ~= nil then
      local id = e.key or "\0" .. e.display -- a name without a key stands for itself
      local had = seen[id]
      if had then
        had.leader = had.leader or n.leader == true
      else
        e.leader = n.leader == true
        seen[id] = e
        list[#list + 1] = e
      end
    end
  end
  local out = {}
  for _, e in ipairs(list) do if e.leader then out[#out + 1] = e end end
  for _, e in ipairs(list) do if not e.leader then out[#out + 1] = e end end
  if hidden then out[#out + 1] = hidden end
  return out
end

-- A submenu entry's label: the escaped name, " · leader" after the leader's; "Hidden names".
local function labelOf(e)
  if e.display == nil then return L["Hidden names"] end
  local label = Format.Escape(e.display)
  if e.leader then label = label .. DOT .. L["leader"] end
  return label
end

function GroupMenu.Add(root, names)
  local list = entries(names)
  local count = #list
  if count == 0 then return 0 end
  if count == 1 then
    local e = list[1]
    local label = e.noted and L["Edit Codex Note"] or L["Codex Note"]
    root:CreateDivider()
    MenuEntry.AddButton(root, e, label)
    return 1
  end
  local labels = {}
  for i, e in ipairs(list) do labels[i] = labelOf(e) end
  local parentLabel = L["Codex Note"]
  root:CreateDivider()
  local parent = root:CreateButton(parentLabel)
  for i, e in ipairs(list) do MenuEntry.AddButton(parent, e, labels[i]) end
  return count
end
