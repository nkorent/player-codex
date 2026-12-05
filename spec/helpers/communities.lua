-- Fake of Blizzard_Communities' member list (TASK-037, DR-010, DR-016) on both clients. The
-- Forever 1.60.1 and live 12.1.5 copies of Blizzard_Communities (research-social-lists/dl-forever
-- and dl-live) and of ClubDocumentation.lua are byte-identical, so one fake serves both. Facts
-- only, no Blizzard code. Lines are CommunitiesMemberList.lua (L) and .xml (X) unless named:
--   Blizzard_Communities.toc: no LoadOnDemand line (Blizzard_Calendar's and Blizzard_GuildControlUI's
--     have one); CommunitiesFrame.lua:343-350 waits for its own ADDON_LOADED. C.load fires it.
--   CommunitiesFrame (CommunitiesFrame.xml:303-304): 814 x 426, hidden; CommunitiesList
--     (:362-366) ends 170 right of the frame's left; MemberList (:467-472) TOPLEFT at the
--     frame's TOPRIGHT -165,-63 and BOTTOMRIGHT -26,28; in the roster view TOPLEFT moves to
--     CommunitiesList's TOPRIGHT +26,-60 (L:584-589). Its ScrollBox spans it (X:338-343).
--   The view: CreateScrollBoxListLinearView, the initializer calls Init(elementData,
--     expandedDisplay) (L:453-458); expandedDisplay starts false (L:465) and is true in the
--     roster display mode (L:473-476, :513-516). SetExpandedDisplay (L:554-572) re-lays the
--     rows (RefreshLayout: ForEachFrame SetExpanded, L:623-626), then RefreshListDisplay
--     (L:309-339): elements {memberInfo = m} for each member (:316-321), in the roster view
--     an invitation header and {invitationInfo} rows (:325-333), SetDataProvider(dp, retain),
--     then ForEachFrame SetExpanded again. Member changes reach the rows the same way (OnUpdate
--     :522-538 -> SortList :438-451 -> RefreshListDisplay); C.update() stands for that.
--   CommunitiesMemberListEntryTemplate (X:4-244), a Button 140 x 20: NameFrame 136 x 20 at LEFT 4
--     (X:10-14) holding PresenceIcon 16 x 16 at LEFT (X:17-22), Name GameFontHighlightSmall,
--     LEFT-justified, no wrap, 136 x 20 at LEFT (X:23-28) and RankIcon 12 x 12 at LEFT (X:29-34);
--     on the row Level 40 wide at LEFT 4 (X:188-193), Class 16 x 16 at Level's RIGHT +8
--     (X:194-199), Zone 90 and Rank 70 at NameFrame's RIGHT +8 (X:200-211), Note 93 at Rank's
--     RIGHT +8 (X:212-217); OnEnter / OnLeave (X:237-238).
--   Init (L:1114-1129): SetExpanded, then a header, a member or an invitee. SetMember
--     (L:1084-1112): the name into Name (a timerunner's tiny icon is in the text only:
--     :1093-1097, memberInfo.name stays raw), UpdateRank, UpdatePresence, RefreshExpandedColumns,
--     UpdateNameFrame. SetExpanded (L:1344-1354) shows Level, Class, Zone, Rank and Note in the
--     roster view only. RefreshExpandedColumns (L:1242-1309): nothing more in the compact view;
--     a Battle.net club hides Level, Class and Zone (:1268-1275); otherwise Class shows only
--     for a known classID (:1283-1290), the zone or presence text, Rank at Zone's RIGHT +7.
--     UpdatePresence (L:1004-1046): the presence icon at LEFT 0, LEFT -2 for OnlineMobile
--     (:1023-1030), shown for Away, Busy and OnlineMobile only. UpdateNameFrame (L:1375-1436):
--     the name frame 95 wide (roster, class shown), 140 (roster, none) or 130 (compact); Name
--     after the presence icon or at the frame's left, its width less the icons'; the frame LEFT
--     on Class's RIGHT +18 when Class shows, else LEFT 4; RankIcon after the name's text.
--   OnEnter (L:1169-1221): in the roster view nothing unless Name, Rank, Note or Zone is
--     truncated (:1170-1174); then SetOwner(row), the name, the guild rank (or ""), "Level n
--     race class", the zone, "Note: ..." and Show. OnLeave hides it (:1223-1225).
--   Presence values (ClubDocumentation.lua:1676-1689), club types (:1746-1757).
--   Chat-messaging lockdown: GetClubMembers and GetMemberInfo return secrets
--     (ClubDocumentation.lua:433-437, 611-615). While Enum.AddOnRestrictionType.Chat is active,
--     C.update() hands the rows copies whose name, zone, note and rank are secret sentinels.
-- Stand-ins: the voice buttons, the cancel-invitation button, the profession header, GuildInfo,
-- VoiceChatStatusIcon and FactionButton are not modelled (the row's right end, far from the
-- gap); the row's SetWidth(list width) (L:1346) is not (the box anchors rows across its width);
-- the box's size is set per view (its anchors give the same); C_CreatureInfo.GetClassInfo and
-- GetRaceInfo come from the shared fake (spec/helpers/creature_info.lua, its facts cited there;
-- M.CLASSES, M.CLASS_FILES and M.RACES are its tables), as Blizzard's row reads them for the name
-- colour and the tooltip's level line (L:1009-1011,
-- :1197-1198); the name colour itself is not modelled; the tooltip's rank line is the guild rank
-- (a community's role line, :1187-1194, and the cross-faction lines, :1212-1215, are not
-- modelled); the extra guild column (SetGuildColumnIndex) is not modelled; a secret name
-- keeps its text and reads as not truncated, with RankIcon at the name's width.
local addon, scrollbox = require("spec.helpers.addon"), require("spec.helpers.scrollbox")
local secret, ui = require("spec.helpers.secret"), require("spec.helpers.ui")
local creature = require("spec.helpers.creature_info")

local M = {
  ADDON = "Blizzard_Communities",
  REGIONS = 5, -- the regions the template makes on the row itself; ours follow them
  PRESENCE = { Unknown = 0, Online = 1, OnlineMobile = 2, Offline = 3, Away = 4, Busy = 5 },
  CLUB = { BattleNet = 0, Character = 1, Guild = 2, Other = 3 },
  CLASSES = creature.CLASSES, -- classID -> name: the shared C_CreatureInfo fake's
  CLASS_FILES = creature.CLASS_FILES, -- classID -> classFile
  RACES = creature.RACES,
}

local function font(parent, width)
  local fs = parent:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  fs:SetSize(width, 0)
  fs:SetJustifyH("LEFT")
  fs:SetWordWrap(false)
  return fs
end

local function plain(fs) return not secret.is(fs:GetText()) end

local function truncated(fs) return plain(fs) and fs:IsTruncated() end

local function updateRank(row) -- L:982-1002 (roles: ClubSharedDocumentation.lua:13-16)
  local m = row.memberInfo
  row.NameFrame.RankIcon:SetShown(m ~= nil and not row.isInvitation and (m.role == 1 or m.role == 2 or m.role == 3))
end

local function updatePresence(row) -- L:1004-1046
  local icon, m = row.NameFrame.PresenceIcon, row.memberInfo
  icon:Show()
  if m == nil then
    icon:Hide()
    return
  end
  icon:SetPoint("LEFT", 0, 0)
  if m.presence == M.PRESENCE.OnlineMobile then
    icon:SetPoint("LEFT", -2, 0)
  elseif m.presence ~= M.PRESENCE.Away and m.presence ~= M.PRESENCE.Busy then
    icon:Hide()
  end
end

local function refreshColumns(row, list) -- L:1242-1320
  if not row.expanded then return end
  local m = row.memberInfo
  for _, k in ipairs({ "Level", "Class", "Zone", "Rank", "Note" }) do row[k]:SetShown(m ~= nil) end
  if m == nil then return end
  if list.clubType == M.CLUB.BattleNet then
    row.Level:Hide()
    row.Class:Hide()
    row.Zone:Hide()
    row.Rank:ClearAllPoints()
    row.Rank:SetPoint("LEFT", row.NameFrame, "RIGHT", 10, 0)
  else
    row.Level:SetText(m.level and tostring(m.level) or "")
    row.Class:SetShown(M.CLASSES[m.classID] ~= nil)
    row.Zone:SetText(m.presence == M.PRESENCE.OnlineMobile and "Mobile" or m.zone or "")
    row.Rank:SetSize(75, 0)
    row.Rank:ClearAllPoints()
    row.Rank:SetPoint("LEFT", row.Zone, "RIGHT", 7, 0)
  end
  row.Rank:SetText(m.guildRank or "")
  row.Note:SetText(m.memberNote or "")
end

local function updateNameFrame(row) -- L:1375-1436
  local nf, icons, offset = row.NameFrame, 0, 0
  local width = 130
  if row.expanded then width = row.Class:IsShown() and 95 or 140 end
  local presence = nf.PresenceIcon:IsShown()
  nf.Name:ClearAllPoints()
  if presence then
    icons = icons + 20
    nf.Name:SetPoint("LEFT", nf.PresenceIcon, "RIGHT")
    offset = nf.PresenceIcon:GetWidth()
  else
    nf.Name:SetPoint("LEFT", nf, "LEFT", 0, 0)
  end
  if nf.RankIcon:IsShown() then icons = icons + (presence and 20 or 25) end
  local nameWidth = width - icons
  nf.Name:SetWidth(nameWidth)
  nf:ClearAllPoints()
  if row.Class:IsShown() then
    nf:SetPoint("LEFT", row.Class, "RIGHT", 18, 0)
  else
    nf:SetPoint("LEFT", 4, 0)
  end
  nf:SetWidth(width)
  local x = nameWidth
  if plain(nf.Name) and not nf.Name:IsTruncated() then x = nf.Name:GetStringWidth() end
  nf.RankIcon:ClearAllPoints()
  nf.RankIcon:SetPoint("LEFT", nf, "LEFT", x + offset, 0)
end

local function setExpanded(row, list, expanded) -- L:1344-1354
  row.expanded = expanded
  for _, k in ipairs({ "Level", "Class", "Zone", "Rank", "Note" }) do row[k]:SetShown(expanded) end
  refreshColumns(row, list)
  updateNameFrame(row)
end

local function setMember(row, list, m, isInvitation) -- L:1084-1112
  row.isInvitation = isInvitation
  row.memberInfo = m
  row.NameFrame.Name:SetText(m and m.name or nil)
  updateRank(row)
  updatePresence(row)
  refreshColumns(row, list)
  updateNameFrame(row)
end

local function onEnter(row) -- L:1169-1221
  if row.expanded and not (truncated(row.NameFrame.Name) or truncated(row.Rank) or truncated(row.Note)
    or truncated(row.Zone)) then
    return
  end
  local m = row.memberInfo
  if m == nil then return end
  local tip = row._client.tooltip
  tip:SetOwner(row)
  tip:AddLine(m.name)
  tip:AddLine(m.guildRank or "")
  local info = row._client.global("C_CreatureInfo")
  local race, class = m.race and info.GetRaceInfo(m.race), m.classID and info.GetClassInfo(m.classID)
  if m.level and race and class then
    tip:AddLine(("Level %d %s %s"):format(m.level, race.raceName, class.className), 1, 1, 1, true)
  end
  if m.zone then tip:AddLine(m.zone, 1, 1, 1, true) end
  if m.memberNote then tip:AddLine("Note: " .. m.memberNote, 1, 0.82, 0, true) end
  tip:Show()
end

local function onLeave(row) row._client.tooltip:Hide() end -- L:1223-1225

ui.TEMPLATES.CommunitiesMemberListEntryTemplate = function(row, fake) -- X:4-244
  row:SetSize(140, 20)
  local level = font(row, 40)
  level:SetPoint("LEFT", 4, 0)
  local class = row:CreateTexture(nil, "OVERLAY")
  class:SetSize(16, 16)
  class:SetPoint("LEFT", level, "RIGHT", 8, 0)
  local nf = fake.newFrame("Frame", nil, row)
  nf:SetSize(136, 20)
  nf:SetPoint("LEFT", 4, 0)
  local presence = nf:CreateTexture(nil, "OVERLAY")
  presence:SetSize(16, 16)
  presence:SetPoint("LEFT")
  local name = font(nf, 136)
  name:SetHeight(20)
  name:SetPoint("LEFT")
  local rank = nf:CreateTexture(nil, "OVERLAY")
  rank:SetSize(12, 12)
  rank:SetPoint("LEFT", 0, 0)
  local zone, rankText, note = font(row, 90), font(row, 70), font(row, 93)
  zone:SetPoint("LEFT", nf, "RIGHT", 8, 0)
  rankText:SetPoint("LEFT", nf, "RIGHT", 8, 0)
  note:SetPoint("LEFT", rankText, "RIGHT", 8, 0)
  nf.PresenceIcon, nf.Name, nf.RankIcon = presence, name, rank
  row.NameFrame, row.Level, row.Class, row.Zone, row.Rank, row.Note = nf, level, class, zone, rankText, note
  row.scripts.OnEnter, row.scripts.OnLeave = onEnter, onLeave
end
scrollbox.TEMPLATE_TYPES.CommunitiesMemberListEntryTemplate = "Button"

function M.install(fake, env)
  local C = { members = {}, invitations = {}, clubType = M.CLUB.Guild }
  creature.install(env)
  local function locked()
    local chat = env.Enum.AddOnRestrictionType.Chat
    return fake.restrictions[chat] == true
  end
  local function lockedCopy(m) -- ClubDocumentation.lua:433-437, 611-615
    local c = {}
    for k, v in pairs(m) do c[k] = v end
    c.name, c.zone, c.memberNote, c.guildRank = secret.new("string"), secret.new("string"), nil, secret.new("string")
    return c
  end
  local function init(row, elementData) -- L:1114-1129
    local list = C.list
    setExpanded(row, list, list.expandedDisplay)
    if elementData.invitationHeaderCount then
      setMember(row, list, nil)
      row.NameFrame.Name:SetText(("Pending invitations (%d)"):format(elementData.invitationHeaderCount))
    elseif elementData.memberInfo then
      setMember(row, list, elementData.memberInfo, false)
    elseif elementData.invitationInfo then
      setMember(row, list, elementData.invitationInfo.invitee, true)
    end
  end
  local function relayout() -- L:584-627
    local list = C.list
    list:ClearAllPoints()
    if list.expandedDisplay then
      list:SetPoint("TOPLEFT", C.frame, "TOPLEFT", 196, -83)
      list:SetSize(592, 315)
    else
      list:SetPoint("TOPLEFT", C.frame, "TOPRIGHT", -165, -63)
      list:SetSize(139, 335)
    end
    list:SetPoint("BOTTOMRIGHT", C.frame, "BOTTOMRIGHT", -26, 28)
    if C.box then
      C.box:SetSize(list:GetWidth(), list:GetHeight())
      C.box:ForEachFrame(function(row) setExpanded(row, list, list.expandedDisplay) end)
    end
  end
  function C.update() -- RefreshListDisplay, L:309-339
    if not C.box then return end
    local list, elements = C.list, {}
    for _, m in ipairs(C.members) do
      elements[#elements + 1] = { memberInfo = locked() and lockedCopy(m) or m }
    end
    if list.expandedDisplay and #C.invitations > 0 then
      elements[#elements + 1] = { invitationHeaderCount = #C.invitations }
      for _, inv in ipairs(C.invitations) do elements[#elements + 1] = { invitationInfo = inv } end
    end
    C.box:SetDataProvider(scrollbox.list(elements), true)
    C.box:ForEachFrame(function(row) setExpanded(row, list, list.expandedDisplay) end)
  end
  function C.mode(view) -- SetExpandedDisplay, L:554-572
    C.list.expandedDisplay = view == "roster"
    relayout()
    C.update()
  end
  function C.build(opts)
    opts = opts or {}
    if opts.noFrame then return nil end
    local frame = fake.newFrame("Frame", nil, env.UIParent)
    frame:SetSize(814, 426)
    frame:SetPoint("TOPLEFT", env.UIParent, "TOPLEFT", 100, -100)
    frame:Hide()
    C.frame = frame
    if not opts.noMemberList then
      local list = fake.newFrame("Frame", nil, frame)
      list.expandedDisplay = false
      list.clubType = C.clubType
      frame.MemberList, C.list = list, list
      if not opts.noScrollBox then
        local box, view = fake.newFrame("Frame", nil, list, "WowScrollBoxList"), env.CreateScrollBoxListLinearView()
        box:SetPoint("TOPLEFT", list, "TOPLEFT", 0, 0)
        box:SetPoint("BOTTOMRIGHT", list, "BOTTOMRIGHT", 0, 0)
        view:SetElementExtent(20) -- the template's height (X:5)
        scrollbox.setInitializer(view, "CommunitiesMemberListEntryTemplate", init)
        env.ScrollUtil.InitScrollBoxListWithScrollBar(box, fake.newFrame("EventFrame", nil, list), view)
        list.ScrollBox, C.box = box, box
      end
      relayout()
    end
    addon.assign(env, "CommunitiesFrame", frame)
    return frame
  end
  function C.load(opts)
    C.build(opts)
    fake.addons[M.ADDON] = true
    fake.fire("ADDON_LOADED", M.ADDON, false)
  end
  function C.open(view)
    C.frame:Show()
    C.list.clubType = C.clubType
    C.mode(view or "roster")
  end
  function C.row(i) for _, r in ipairs(C.box:GetFrames()) do if r:GetElementData().memberInfo == C.members[i] then return r end end end
  function C.rows() local out = {}; for i, r in ipairs(C.box:GetFrames()) do out[i] = r end; return out end
  function C.scroll(p) C.box:SetScrollPercentage(p) end
  function C.callbacks() return C.box.callbacks.OnInitializedFrame or {} end
  return C
end

return M
