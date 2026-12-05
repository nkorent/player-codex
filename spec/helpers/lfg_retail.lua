-- Fake of Retail's Blizzard_GroupFinder LFGList (TASK-028, DR-010, DR-014): the search row, its
-- GameTooltip flow and the applicant member row, and C_LFGList's search and applicant reads.
-- Built from facts of Blizzard's UI source only (live 12.1.5 LFGList.lua and LFGList.xml); no
-- Blizzard code. Each modelled fact cites its lines:
--   GroupFinder.toc: no LoadOnDemand line (loaded with the UI; ExcludeLoadGameType camelot)
--   LFGListSearchEntryTemplate (LFGList.xml:800-918): 312 x 54; Name GameFontNormal, one line,
--     0 x 14 at TOPLEFT 10,-6 (:819-824); ActivityName from Name's BOTTOMLEFT (:825-830);
--     DataDisplay (125 x 24, :76) at RIGHT 0,-1 (:861-865); VoiceChat (16 x 16, :509-510) at
--     LEFT of Name's RIGHT +5,-1 (:866-869); OnEnter / OnLeave bound at creation (:914-917)
--   LFGListSearchPanel_InitButton sets button.resultID, then calls the update by name (:2902-2905)
--   LFGListSearchEntry_Update (LFGList.lua:3300-3482): no resultID or no result: return before
--     anything (:3301-3305); isApplication = appStatus ~= "none" or pendingStatus (:3316);
--     DataDisplay shown only when not (:3322); Name:SetWidth(0) (:3433), the title (:3442);
--     VoiceChat shown for Discord (:3448, :1714-1718); the cap 176, 165 for an application,
--     22 less with voice, when wider (:3455-3461); the anchor never set; OnEnter called by name
--     when the row is in GetMouseFoci's list, walking the whole list: the voice icon first ends
--     the walk (its own OnEnter is not modelled) (:3464-3473)
--   LFGListSearchEntry_OnEnter owns GameTooltip ANCHOR_RIGHT 25,0 and calls
--     LFGListUtil_SetSearchEntryTooltip(GameTooltip, resultID) by name (:3547-3550); OnLeave
--     hides it (:3562-3566)
--   LFGListUtil_SetSearchEntryTooltip (:4428-4604): the title, wrapping (:4441), the activity
--     (:4442), the comment, wrapping (:4455-4466), a blank (:4468), the leader's name when
--     there is one (:4498-4524), a blank (:4529-4531), the members as counts (:4566-4568), then
--     tooltip:Show() (:4603); no member names
--   LFGListApplicantTemplate 309 x 20, Member1 at TOPLEFT 0,-3 (:300-301, :322-326); InitButton sets
--     applicantID (:1928); UpdateApplicant makes members 2.. below the one before and calls
--     LFGListApplicationViewer_UpdateApplicantMember(member, id, i, status, pending) by name
--     (:1958-1975)
--   LFGListApplicantMemberTemplate (:177-298): 250 x 20; LeaverIcon 14 x 12 at LEFT 7 (:180-184);
--     FriendIcon 16 x 19 right of it (:196-200); RoleIcon1..3, 18 x 18, at LEFT 104, then +1
--     apart (:211-260), each OnEnter calls the member's OnEnter function for its parent
--     (:219-221); Name GameFontNormalSmall, LEFT-justified, LEFT of FriendIcon's RIGHT and RIGHT
--     at the row's LEFT +95 (:268-274); OnEnter LFGListApplicantMember_OnEnter, bound at creation
--     (:296, the last OnEnter of the block)
--   LFGListApplicationViewer_UpdateApplicantMember (LFGList.lua:2068-2149): reads
--     GetApplicantMemberInfo (:2072); member.memberIdx (:2073); Name:SetWidth(0) (:2075); the
--     name without its realm (Ambiguate short), two spaces before it for members after the first,
--     "" without a name (:2076-2089); LeaverIcon and FriendIcon shown by isLeaver and relationship
--     (:2091, :2095); Name re-anchored LEFT to FriendIcon, LeaverIcon or x 7, FriendIcon to
--     LeaverIcon or x 7 (:2100-2110); OnEnter called by name when the member has the mouse
--     (:2139-2148), walking the whole GetMouseFoci list: the friend icon first ends the walk (its
--     own OnEnter is not modelled)
--   LFGListApplicantMember_OnEnter (:2235-2390): applicantID from the parent, memberIdx from the
--     member (:2236-2237); no listing or activity: return (:2239-2247); SetOwner(member, "ANCHOR_NONE")
--     (:2254), BOTTOMLEFT at the member's TOPLEFT +105 (:2255); the name, or " " (:2257-2274);
--     the item level (:2277-2281); the application's comment after a blank, wrapping
--     (:2312-2315); GameTooltip:Show() (:2390)
--   The right-click menus (TASK-033), each MenuUtil.CreateContextMenu(self, generator)
--     (MenuUtil.lua:151-169), whose Menu.PopulateDescription runs Blizzard's generator, then the
--     tag's ModifyMenu callbacks with (owner, root, root.contextData) (Menu.lua:2622-2637,
--     2639-2660); the generator tags the root with no contextData (SetTag, :595-598), so the
--     callbacks get nil and read the owner frame:
--     - the search row: LFGListSearchEntry_OnClick's right button calls
--       LFGListSearchEntry_CreateContextMenu(self) (:3537-3540): tag MENU_LFG_FRAME_SEARCH_ENTRY
--       (:3496-3498), the owner is the row and its resultID the one its update set (:3421); the
--       listing's name as the title (:3501-3508); Whisper, disabled while leaderName is nil (the
--       API gives none before the player signs up), with the must-sign-up tooltip unless applied
--       or invited (:3510-3522); Report group (:3527-3529); Report advertisement (:3530-3532)
--     - the applicant member: OnMouseDown (LFGList.xml:292-295) calls
--       LFGListApplicantMember_OnMouseDown(self) (:2204-2233): tag MENU_LFG_FRAME_MEMBER_APPLY
--       (:2206), the owner is the member frame; applicantID from its parent, memberIdx from it
--       (:2208-2209), the name from GetApplicantMemberInfo (:2210); the name (or "") as the title
--       (:2213); Whisper, Report, Ignore; Whisper and Ignore disabled without a name (:2215-2231)
--       (GetApplicantInfo, :2211, is not modelled: the report is never picked here)
--   LFGListInfoDocumentation.lua: LfgSearchResultData.leaderName and LfgSearchResultPlayerInfo.name
--     are Nilable strings (:978-986, :1017-1022); GetSearchResultInfo / GetSearchResultPlayerInfo /
--     GetApplicantInfo MayReturnNothing, SecretInChatMessagingLockdown, SecretArguments
--     AllowedWhenUntainted (:246-260, :394-445). GetApplicantMemberInfo has no entry there: it
--     is modelled as GetApplicantInfo (a secret argument from tainted code raises)
-- Interface:
--   M.ADDON, M.ROW_REGIONS (2: Name, ActivityName), M.MEMBER_REGIONS (1: Name): the regions the
--     fake makes before any addon region, in order
--   M.install(fake, env) -> F
--     F.results[id] = { name, leaderName, numMembers, members = { { name, classFilename,
--       isLeader } }, voice, appStatus, pendingStatus, comment }
--     F.applicants[id] = { comment, members = { { name, class, level, itemLevel, isLeaver,
--       relationship } } }
--     F.entry  false: no active listing (the member's OnEnter returns at once)
--     F.load([{ without = { names } }])  the addon's globals (less without), loaded, ADDON_LOADED
--     F.row(id[, x, y]) -> row, F.update(row)  a search row and Blizzard's update of it
--     F.applicant(id[, x, y]) -> button, F.updateApplicant(button)  an applicant and its members
--     F.calls / F.callLog  the addon's C_LFGList reads only (Blizzard's own reads go around them)
--     F.searchMenu(row) -> root  the right-click menu of a search row, Blizzard's entries first
--     F.applicantMenu(member) -> root  the right-click menu of an applicant member frame
--     F.scriptHooks  each HookScript on a member frame: { member, script, fn }
--     F.onNewMember  nil, or a function(member) called when a member frame is made, before the
--       first update of it: lets a test watch a frame from its creation
-- Stand-ins (not in the source; every assertion is relative to them): the activity, item level
-- and member-count texts.
local addon = require("spec.helpers.addon")
local secret = require("spec.helpers.secret")

local M = { ADDON = "Blizzard_GroupFinder", ROW_REGIONS = 2, MEMBER_REGIONS = 1 }

local ACTIVITY = "Ara-Kara, City of Echoes"

local function copy(t)
  if type(t) ~= "table" then return t end
  local out = {}
  for k, v in pairs(t) do out[k] = v end
  return out
end

function M.install(fake, env)
  local F = { results = {}, applicants = {}, calls = 0, callLog = {}, entry = true, scriptHooks = {} }

  -- Blizzard's own reads of the cursor go around the global an addon (or a test) may replace.
  local getFoci = env.GetMouseFoci

  local function result(id)
    if id == nil or secret.is(id) then return nil end
    return F.results[id]
  end
  local function info(id)
    local r = result(id)
    if not r then return nil end
    if secret.is(r) then return r end -- a restricted client hands the whole table back secret
    return { searchResultID = id, name = r.name, leaderName = r.leaderName, numMembers = r.numMembers,
      voiceMode = r.voice and 1 or 0, comment = r.comment or "" }
  end
  local function player(id, i)
    local r = result(id)
    local m = r and r.members and r.members[i]
    if secret.is(m) then return m end -- a secret member table comes back as it is
    return m and copy(m) or nil
  end
  local function applicantMember(appID, i)
    if appID == nil or secret.is(appID) or i == nil or secret.is(i) then return nil end
    local a = F.applicants[appID]
    return a and a.members[i] or nil
  end
  local function memberInfo(appID, i)
    local m = applicantMember(appID, i)
    if not m then return nil end
    return m.name, m.class, m.class, m.level or 80, m.itemLevel or 600, 0, true, false, false, "TANK",
      m.relationship, 0, 0, 0, 1, 0, m.isLeaver == true
  end
  local function counted(name, fn)
    return function(...)
      for i = 1, select("#", ...) do
        if secret.is((select(i, ...))) then error("C_LFGList." .. name .. ": secret argument from tainted code", 2) end
      end
      F.calls = F.calls + 1
      F.callLog[#F.callLog + 1] = name
      return fn(...)
    end
  end
  addon.assign(env, "C_LFGList", { GetSearchResultInfo = counted("GetSearchResultInfo", info),
    GetSearchResultPlayerInfo = counted("GetSearchResultPlayerInfo", player),
    GetApplicantMemberInfo = counted("GetApplicantMemberInfo", memberInfo) })

  -- A width-0 FontString is as wide as its text; a secret text, secret widths.
  local function autoWidth(fs)
    local base = fs.GetStringWidth
    function fs:GetStringWidth()
      if secret.is(self.text) then return secret.new("number") end
      return base(self)
    end
    fs.GetUnboundedStringWidth = fs.GetStringWidth
    function fs:GetWidth()
      if (self.width or 0) > 0 then return self.width end
      return self:GetStringWidth()
    end
  end

  -- LFGListSearchEntry_Update (LFGList.lua:3300-3482).
  local function update(self)
    local r = result(self.resultID)
    if not r then return end
    local isApplication = (r.appStatus or "none") ~= "none" or r.pendingStatus ~= nil
    self.DataDisplay:SetShown(not isApplication)
    self.Name:SetWidth(0)
    self.Name:SetText(r.name)
    self.ActivityName:SetText(ACTIVITY)
    self.VoiceChat:SetShown(r.voice == true)
    local cap = isApplication and 165 or 176
    if r.voice then cap = cap - 22 end
    local w = self.Name:GetWidth()
    if not secret.is(w) and w > cap then self.Name:SetWidth(cap) end
    for _, focus in ipairs(getFoci()) do
      if focus == self then
        env.LFGListSearchEntry_OnEnter(self)
        break
      end
      if focus == self.VoiceChat then break end -- the client calls the voice icon's own OnEnter here: not modelled
    end
  end

  -- LFGListUtil_SetSearchEntryTooltip (:4428-4604): Blizzard's lines, then Show.
  local function setTooltip(tooltip, resultID)
    local r = result(resultID)
    tooltip:AddLine(r.name, 1, 1, 1, true)
    tooltip:AddLine(ACTIVITY)
    if (r.comment or "") ~= "" then tooltip:AddLine(r.comment, 0.6, 0.6, 0.6, true) end
    tooltip:AddLine(" ")
    if r.leaderName then tooltip:AddLine(r.leaderName) end
    tooltip:AddLine(" ")
    tooltip:AddLine(("Members: %d (0/0/%d)"):format(r.numMembers, r.numMembers))
    tooltip:Show()
  end

  local function onEnter(self)
    env.GameTooltip:SetOwner(self, "ANCHOR_RIGHT", 25, 0)
    env.LFGListUtil_SetSearchEntryTooltip(env.GameTooltip, self.resultID)
  end
  local function onLeave() env.GameTooltip:Hide() end

  function F.row(id, x, y)
    local row = fake.newFrame("Button", nil, env.UIParent)
    row:SetSize(312, 54)
    row:SetPoint("TOPLEFT", env.UIParent, "BOTTOMLEFT", x or 100, y or 600)
    local name = row:CreateFontString(nil, "ARTWORK", "GameFontNormal")
    name:SetJustifyH("LEFT")
    name:SetMaxLines(1)
    name:SetSize(0, 14)
    name:SetPoint("TOPLEFT", row, "TOPLEFT", 10, -6)
    autoWidth(name)
    local activity = row:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
    activity:SetSize(176, 15) -- the update sets 176 (:3462)
    activity:SetPoint("TOPLEFT", name, "BOTTOMLEFT", 0, 0)
    local data = fake.newFrame("Frame", nil, row)
    data:SetSize(125, 24)
    data:SetPoint("RIGHT", row, "RIGHT", 0, -1)
    local voice = fake.newFrame("Button", nil, row)
    voice:SetSize(16, 16)
    voice:SetPoint("LEFT", name, "RIGHT", 5, -1)
    voice:Hide()
    row.Name, row.ActivityName, row.DataDisplay, row.VoiceChat = name, activity, data, voice
    row.scripts.OnEnter, row.scripts.OnLeave = onEnter, onLeave
    row.resultID = id
    env.LFGListSearchEntry_Update(row)
    return row
  end
  function F.update(row) env.LFGListSearchEntry_Update(row) end

  -- LFGListApplicantMember_OnEnter (:2235-2390).
  local function memberEnter(self)
    local applicantID, memberIdx = self:GetParent().applicantID, self.memberIdx
    if not F.entry then return end
    local a = F.applicants[applicantID] or {}
    local m = applicantMember(applicantID, memberIdx) or {}
    local tip = env.GameTooltip
    tip:SetOwner(self, "ANCHOR_NONE")
    tip:SetPoint("BOTTOMLEFT", self, "TOPLEFT", 105, 0)
    if m.name then
      tip:SetText(m.name, 1, 1, 1)
      tip:AddLine(("Level %d"):format(m.level or 80), 1, 1, 1)
    else
      tip:SetText(" ")
    end
    tip:AddLine(("Item Level %d"):format(m.itemLevel or 600))
    if (a.comment or "") ~= "" then
      tip:AddLine(" ")
      tip:AddLine(a.comment, 0.6, 0.6, 0.6, true)
    end
    tip:Show()
  end

  -- LFGListApplicationViewer_UpdateApplicantMember (:2068-2149).
  local function updateMember(member, appID, memberIdx)
    local m = applicantMember(appID, memberIdx) or {}
    member.memberIdx = memberIdx
    member.Name:SetWidth(0)
    if secret.is(m.name) then
      member.Name:SetText(m.name) -- secure code may join a secret; the fake keeps it whole
    elseif m.name then
      local short = m.name:gsub("%-.*$", "")
      member.Name:SetText(memberIdx > 1 and "  " .. short or short)
    else
      member.Name:SetText("")
    end
    local leaver, friend = m.isLeaver == true, m.relationship ~= nil
    member.LeaverIcon:SetShown(leaver)
    member.FriendIcon:SetShown(friend)
    if leaver and friend then
      member.FriendIcon:SetPoint("LEFT", member.LeaverIcon, "RIGHT")
      member.Name:SetPoint("LEFT", member.FriendIcon, "RIGHT")
    elseif leaver then
      member.Name:SetPoint("LEFT", member.LeaverIcon, "RIGHT")
    elseif friend then
      member.FriendIcon:SetPoint("LEFT", 7, 0)
      member.Name:SetPoint("LEFT", member.FriendIcon, "RIGHT")
    else
      member.Name:SetPoint("LEFT", 7, 0)
    end
    for _, focus in ipairs(getFoci()) do
      if focus == member then
        env.LFGListApplicantMember_OnEnter(member)
        break
      end
      if focus == member.FriendIcon then break end -- the client calls the friend icon's own OnEnter here: not modelled
    end
  end

  local function newMember(button, i)
    local m = fake.newFrame("Button", nil, button)
    m:SetSize(250, 20)
    if i == 1 then
      m:SetPoint("TOPLEFT", button, "TOPLEFT", 0, -3)
    else
      m:SetPoint("TOPLEFT", button.Members[i - 1], "BOTTOMLEFT", 0, 0)
    end
    local name = m:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
    local leaver = fake.newFrame("Frame", nil, m)
    leaver:SetSize(14, 12)
    leaver:SetPoint("LEFT", 7, 0)
    local friend = fake.newFrame("Frame", nil, m)
    friend:SetSize(16, 19)
    friend:SetPoint("LEFT", leaver, "RIGHT", 0, 0)
    local roles = {}
    for r = 1, 3 do
      local b = fake.newFrame("Button", nil, m)
      b:SetSize(18, 18)
      if r == 1 then b:SetPoint("LEFT", 104, 0) else b:SetPoint("LEFT", roles[r - 1], "RIGHT", 1, 0) end
      b.scripts.OnEnter = function(self) env.LFGListApplicantMember_OnEnter(self:GetParent()) end
      b.scripts.OnLeave = onLeave
      roles[r] = b
    end
    name:SetJustifyH("LEFT")
    name:SetSize(100, 10)
    name:SetPoint("LEFT", friend, "RIGHT", 0, 0)
    name:SetPoint("RIGHT", m, "LEFT", 95, 0)
    autoWidth(name)
    m.Name, m.LeaverIcon, m.FriendIcon = name, leaver, friend
    m.RoleIcon1, m.RoleIcon2, m.RoleIcon3 = roles[1], roles[2], roles[3]
    m.scripts.OnEnter, m.scripts.OnLeave = memberEnter, onLeave
    local hookScript = m.HookScript
    function m:HookScript(script, fn)
      F.scriptHooks[#F.scriptHooks + 1] = { self, script, fn }
      return hookScript(self, script, fn)
    end
    return m
  end

  function F.updateApplicant(button)
    local a = F.applicants[button.applicantID]
    for i = 1, #a.members do
      local member = button.Members[i]
      if not member then
        member = newMember(button, i)
        button.Members[i] = member
        if F.onNewMember then F.onNewMember(member) end
      end
      env.LFGListApplicationViewer_UpdateApplicantMember(member, button.applicantID, i, "applied", nil)
      member:Show()
    end
    for i = #a.members + 1, #button.Members do button.Members[i]:Hide() end
  end

  function F.applicant(id, x, y)
    local button = fake.newFrame("Button", nil, env.UIParent)
    button:SetSize(309, 20)
    button:SetPoint("TOPLEFT", env.UIParent, "BOTTOMLEFT", x or 100, y or 400)
    button.Members = {}
    button.applicantID = id
    F.updateApplicant(button)
    return button
  end

  -- LFGListSearchEntry_CreateContextMenu (:3496-3534): Blizzard's generator reads the result
  -- around the counted API (its own reads are not the addon's).
  function F.searchMenu(row)
    return fake.openMenu("MENU_LFG_FRAME_SEARCH_ENTRY", row, nil, function(_, root)
      local r = result(row.resultID)
      root:CreateTitle(r.name)
      local whisper = root:CreateButton("Whisper to Leader", function() end)
      if not r.leaderName then
        whisper:SetEnabled(false)
        local applied = r.appStatus == "applied" or r.appStatus == "invited"
        if not applied then
          whisper:SetTooltip(function(tooltip)
            tooltip:AddLine("Whisper")
            tooltip:AddLine("You must sign up to whisper this group's leader.")
          end)
        end
      end
      root:CreateButton("Report Group For", function() end)
      root:CreateButton("Report Advertisement", function() end)
    end)
  end

  -- LFGListApplicantMember_OnMouseDown (:2204-2233).
  function F.applicantMenu(member)
    return fake.openMenu("MENU_LFG_FRAME_MEMBER_APPLY", member, nil, function(_, root)
      local name = memberInfo(member:GetParent().applicantID, member.memberIdx)
      root:CreateTitle(name or "")
      local whisper = root:CreateButton("Whisper", function() end)
      root:CreateButton("Report Player", function() end)
      local ignore = root:CreateButton("Ignore", function() end)
      if not name then
        whisper:SetEnabled(false)
        ignore:SetEnabled(false)
      end
    end)
  end

  function F.load(opts)
    opts = opts or {}
    local skip = {}
    for _, n in ipairs(opts.without or {}) do skip[n] = true end
    local function set(n, v) if not skip[n] then addon.assign(env, n, v) end end
    set("LFGListSearchEntry_Update", update)
    set("LFGListSearchEntry_OnEnter", onEnter)
    set("LFGListUtil_SetSearchEntryTooltip", setTooltip)
    set("LFGListApplicationViewer_UpdateApplicantMember", updateMember)
    set("LFGListApplicantMember_OnEnter", memberEnter)
    fake.addons[M.ADDON] = true
    fake.fire("ADDON_LOADED", M.ADDON, false)
  end

  return F
end

return M
