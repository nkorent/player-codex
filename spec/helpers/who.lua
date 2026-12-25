-- Fakes of the two /who lists (TASK-035, DR-016, DR-010). Facts only, from Blizzard's UI source
-- (Forever 1.60.1 and live 12.1.7); no Blizzard code is copied. Each part names the lines it
-- models.
-- Forever, Blizzard_GroupFinder_VanillaStyle (LoadOnDemand: its TOC :6; WhoList for every client
-- but classic :23-24), Mainline/WhoList.xml and WhoList.lua:
--   LFGWhoListButtonTemplate  WhoList.xml:4-86: a Button 269 x 69; Background and Selected
--     (BACKGROUND); Name (GameFontNormalMed1, maxLines 1, TOPLEFT 10, -8 and RIGHT: it spans the
--     row, :12-17); Level under Name's BOTTOMLEFT 0, -6 (:18-24); Race after Level +10 (:25-31);
--     Class after Race +10 to the row's RIGHT (:32-38); Variable under Level 0, -6 (:39-45);
--     GuildName after Variable +10 to the row's RIGHT (:46-52); InviteButton 36 x 36 at RIGHT -20
--     (:56-60); OnEnter the mixin's, OnLeave GameTooltip_Hide (:81-84)
--   OnEnter  WhoList.lua:31-39: only with tooltip1..3 set, GameTooltip:SetOwner(row,
--     "ANCHOR_LEFT"), SetText(tooltip1), AddLine(tooltip2, 1, 1, 1), AddLine(tooltip3, 1, 1, 1), Show
--   InitButton  WhoList.lua:49-97: the texts from elementData.info (fullName :63-69, "Level n"
--     :71-72, raceStr, classStr, the zone as the variable column :77-79, fullGuildName :81-82); the
--     tooltip fields only when Variable, Level or Name is truncated (:84-92); the invite button
--     hidden on the player's own row (:94-95)
--   LFGWhoListFrame  WhoList.xml:89-210, its ScrollBox :190-196; the update :257-276 gives
--     { index, info, fontObject } elements and keeps the scroll position
-- Retail, Blizzard_FriendsFrame (no LoadOnDemand in its TOC), Mainline/FriendsFrame.xml and .lua:
--   WhoListButtonTemplate  FriendsFrame.xml:384-423: a Button 298 wide; Name
--     (UserScaledFontGameNormalSmall, maxLines 1) LEFT 6, 106 wide (:388-393); Variable 98 wide at
--     Name's RIGHT +5 (:394-400); Level 34 wide at Variable's RIGHT +4, centred (:401-407); Class at
--     Level's RIGHT +15 to the row's RIGHT (:408-414); OnEnter the mixin's, OnLeave
--     GameTooltip_Hide (:417-421)
--   OnEnter  FriendsFrame.lua:2191-2199, as Forever's (ANCHOR_LEFT, only with tooltip1..3)
--   WhoList_InitButton  FriendsFrame.lua:1019-1058: the texts, the level as given; the tooltip
--     fields only when a text is truncated (:1038-1046); Name is never re-anchored
--   WhoFrame  FriendsFrame.xml:909, its ScrollBox 302 x 272 (:1063-1070); the row extent is the
--     font's height twice plus 2 (FriendsFrame.lua:393-398); the update :1092-1112
--   WhoInfo  FriendListDocumentation.lua:685-699: fullName, fullGuildName, level, raceStr,
--     classStr, area, filename (the class file, nilable), gender, timerunningSeasonID (nilable)
--   who.install(fake, env) -> W
--     W.results = { info, ... }, W.update(), W.build(opts), W.load(opts) (build, then
--     ADDON_LOADED of the list's addon: who.ADDONS), W.rows(), W.row(index), W.scroll(p),
--     W.callbacks() (the box's OnInitializedFrame registrations), W.player (the player's own name)
--     opts.noScrollBox: the frame without its ScrollBox
--     Retail: Blizzard_FriendsFrame also makes RecentAlliesFrame (FriendsFrame.xml:863-870), so
--     W.build builds the Recent Allies list too (W.allies, spec/helpers/recent_allies.lua) unless
--     opts.noRecentAllies (TASK-036)
--   who.REGIONS[client]  the regions a row's template makes; ours follow them
--   who.hook(row, script[, n]), who.hooks(row, script)  the n-th function HookScript(script, fn)
--     handed the row, and how many such calls it got (row.scriptHooks records each)
-- Stand-ins (not in the source; assertions are relative): the frame at UIParent's TOPLEFT 100,
-- -100; Forever's frame 350 x 456, so its ScrollBox's anchors give 302 x 302; Retail's box at its
-- Size (its anchors hang from FriendsFrame.Inset); "Level n" for LFG_WHO_LEVEL and
-- WHO_LIST_LEVEL_TOOLTIP; the player's own name "Arthas Menethil". Forever's Name and InviteButton
-- answer GetLeft / GetRight from fake.rect (laid out before the initializer: ScrollUtil.lua:17-19).
-- A secret fullName is kept by SetText, Name's widths read secret (SimpleFontStringAPIDocumentation
-- .lua:339-341, 398-400) and no truncation test runs (secure code compares secrets; this fake
-- cannot); a secret info leaves the texts empty.
local addon = require("spec.helpers.addon")
local scrollbox = require("spec.helpers.scrollbox")
local secret = require("spec.helpers.secret")
local text = require("spec.helpers.text")
local ui = require("spec.helpers.ui")

local M = {
  ADDONS = { forever = "Blizzard_GroupFinder_VanillaStyle", retail = "Blizzard_FriendsFrame" },
  REGIONS = { forever = 8, retail = 4 },
}

local function font(row, fontObject, justify)
  local fs = row:CreateFontString(nil, "ARTWORK", fontObject)
  fs:SetMaxLines(1)
  fs:SetJustifyH(justify or "LEFT")
  return fs
end

local function secretWidths(fs)
  local width = fs.GetStringWidth
  function fs:GetStringWidth()
    if secret.is(self.text) then return secret.new("number") end
    return width(self)
  end
  fs.GetUnboundedStringWidth = fs.GetStringWidth
end

local function drawn(r, fake)
  function r:GetLeft() return (fake.rect(self)) end
  function r:GetRight() return (select(3, fake.rect(self))) end
end

local function onEnter(self)
  if self.tooltip1 and self.tooltip2 and self.tooltip3 then
    local tip = self._client.tooltip
    tip:SetOwner(self, "ANCHOR_LEFT")
    tip:SetText(self.tooltip1)
    tip:AddLine(self.tooltip2, 1, 1, 1)
    tip:AddLine(self.tooltip3, 1, 1, 1)
    tip:Show()
  end
end

local function onLeave(self) self._client.tooltip:Hide() end -- GameTooltip_Hide

-- row.scriptHooks: every HookScript call on the row, { script, fn } in order (who.hook finds one).
local function recordHooks(row)
  row.scriptHooks = {}
  local hookScript = row.HookScript
  function row:HookScript(script, fn)
    self.scriptHooks[#self.scriptHooks + 1] = { script, fn }
    return hookScript(self, script, fn)
  end
end

-- The function the n-th HookScript(script, fn) call on row handed over (n default 1), or nil.
function M.hook(row, script, n)
  local seen = 0
  for _, h in ipairs(row.scriptHooks or {}) do
    if h[1] == script then
      seen = seen + 1
      if seen == (n or 1) then return h[2] end
    end
  end
end

-- How many HookScript(script, fn) calls row got.
function M.hooks(row, script)
  local n = 0
  for _, h in ipairs(row.scriptHooks or {}) do
    if h[1] == script then n = n + 1 end
  end
  return n
end

ui.TEMPLATES.LFGWhoListButtonTemplate = function(row, fake)
  row:SetSize(269, 69)
  local bg = row:CreateTexture(nil, "BACKGROUND")
  local sel = row:CreateTexture(nil, "BACKGROUND")
  bg:SetAllPoints(row)
  sel:SetAllPoints(row)
  sel:Hide()
  local name = font(row, "GameFontNormalMed1")
  name:SetPoint("TOPLEFT", 10, -8)
  name:SetPoint("RIGHT")
  local level = font(row, "GameFontNormalMed1")
  level:SetPoint("TOPLEFT", name, "BOTTOMLEFT", 0, -6)
  local race = font(row, "GameFontNormalMed1")
  race:SetPoint("LEFT", level, "RIGHT", 10, 0)
  local class = font(row, "GameFontNormalMed1")
  class:SetPoint("LEFT", race, "RIGHT", 10, 0)
  class:SetPoint("RIGHT")
  local variable = font(row, "GameFontNormalMed1")
  variable:SetPoint("TOPLEFT", level, "BOTTOMLEFT", 0, -6)
  local guild = font(row, "GameFontNormalMed1")
  guild:SetPoint("LEFT", variable, "RIGHT", 10, 0)
  guild:SetPoint("RIGHT")
  local invite = fake.newFrame("Button", nil, row)
  invite:SetSize(36, 36)
  invite:SetPoint("RIGHT", -20, 0)
  secretWidths(name)
  drawn(name, fake)
  drawn(invite, fake)
  function name:IsTruncated() return fake.textLayout(self).truncated end
  row.Background, row.Selected, row.Name, row.Level, row.Race, row.Class = bg, sel, name, level, race, class
  row.Variable, row.GuildName, row.InviteButton = variable, guild, invite
  row.scripts.OnEnter, row.scripts.OnLeave = onEnter, onLeave
  recordHooks(row)
end
scrollbox.TEMPLATE_TYPES.LFGWhoListButtonTemplate = "Button"

ui.TEMPLATES.WhoListButtonTemplate = function(row)
  row:SetWidth(298)
  local name = font(row, "UserScaledFontGameNormalSmall")
  name:SetWidth(106)
  name:SetPoint("LEFT", 6, 0)
  local variable = font(row, "UserScaledFontGameNormalSmall")
  variable:SetWidth(98)
  variable:SetPoint("LEFT", name, "RIGHT", 5, 0)
  local level = font(row, "UserScaledFontGameNormalSmall", "CENTER")
  level:SetWidth(34)
  level:SetPoint("LEFT", variable, "RIGHT", 4, 0)
  local class = font(row, "UserScaledFontGameNormalSmall")
  class:SetPoint("LEFT", level, "RIGHT", 15, 0)
  class:SetPoint("RIGHT")
  secretWidths(name)
  row.Name, row.Variable, row.Level, row.Class = name, variable, level, class
  row.scripts.OnEnter, row.scripts.OnLeave = onEnter, onLeave
  recordHooks(row)
end
scrollbox.TEMPLATE_TYPES.WhoListButtonTemplate = "Button"

function M.install(fake, env)
  local client = fake.client == "forever" and "forever" or "retail"
  local W = { results = {}, player = "Arthas Menethil" }

  local function str(v)
    if v == nil then return "" end
    return v
  end

  local function init(row, elementData)
    row.index = elementData.index
    local info = elementData.info
    if secret.is(info) then
      for _, k in ipairs({ "Name", "Level", "Class", "Variable" }) do row[k]:SetText("") end
      row.tooltip1, row.tooltip2, row.tooltip3 = nil, nil, nil
      return
    end
    local fullName = info.fullName
    if type(fullName) == "number" then fullName = tostring(fullName) end -- SetText takes a number as its text
    row.Name:SetText(fullName)
    if client == "forever" then
      row.Level:SetText("Level " .. tostring(info.level))
    else
      row.Level:SetText(tostring(info.level))
    end
    row.Class:SetText(str(info.classStr))
    row.Variable:SetText(str(info.area)) -- whoSortValue 1: the zone
    if client == "forever" then
      row.Race:SetText(str(info.raceStr))
      row.GuildName:SetText(str(info.fullGuildName))
    end
    local truncated = not secret.is(info.fullName)
      and (row.Variable:IsTruncated() or row.Level:IsTruncated() or row.Name:IsTruncated())
    if truncated then
      row.tooltip1, row.tooltip2, row.tooltip3 = info.fullName, "Level " .. tostring(info.level), str(info.area)
    else
      row.tooltip1, row.tooltip2, row.tooltip3 = nil, nil, nil
    end
    if client == "forever" then
      row.InviteButton:SetShown(info.fullName ~= W.player)
    end
  end

  function W.build(opts)
    opts = opts or {}
    local frame = fake.newFrame("Frame", nil, env.UIParent)
    frame:SetPoint("TOPLEFT", env.UIParent, "TOPLEFT", 100, -100)
    W.frame = frame
    if not opts.noScrollBox then
      local box = fake.newFrame("Frame", nil, frame, "WowScrollBoxList")
      local view = env.CreateScrollBoxListLinearView()
      if client == "forever" then
        frame:SetSize(350, 456)
        box:SetPoint("TOPLEFT", 16, -106)
        box:SetPoint("BOTTOMRIGHT", -32, 48)
        box:SetSize(302, 302)
        view:SetElementExtent(69) -- the template's height (WhoList.xml:5; ScrollBoxListView.lua:501-506)
        scrollbox.setInitializer(view, "LFGWhoListButtonTemplate", init)
      else
        box:SetPoint("TOPLEFT", frame, "TOPLEFT", 4, -4)
        box:SetSize(302, 272)
        local h = text.size("UserScaledFontGameNormalSmall", fake.locale)
        view:SetElementExtent(h + h + 2) -- FriendsFrame.lua:393-398
        scrollbox.setInitializer(view, "WhoListButtonTemplate", init)
      end
      env.ScrollUtil.InitScrollBoxListWithScrollBar(box, fake.newFrame("EventFrame", nil, frame), view)
      frame.ScrollBox, W.box = box, box
    end
    -- TASK-057: the list routes /who answers to the UI while it shows (Forever WhoList.lua:249-255
    -- LFGWhoListMixin OnShow / OnHide; Retail FriendsFrame.xml:1088-1094 WhoFrame's OnShow / OnHide)
    frame.scripts.OnShow = function() env.C_FriendList.SetWhoToUi(true) end
    frame.scripts.OnHide = function() env.C_FriendList.SetWhoToUi(false) end
    addon.assign(env, client == "forever" and "LFGWhoListFrame" or "WhoFrame", frame)
    if client == "retail" and not opts.noRecentAllies then
      W.allies = require("spec.helpers.recent_allies").install(fake, env)
      W.allies.buildList()
    end
    return frame
  end

  function W.load(opts)
    W.build(opts)
    fake.addons[M.ADDONS[client]] = true
    fake.fire("ADDON_LOADED", M.ADDONS[client], false)
  end

  function W.update()
    local elements = {}
    for i, info in ipairs(W.results) do
      elements[i] = { index = i, info = info, fontObject = "UserScaledFontGameNormalSmall" }
    end
    W.box:SetDataProvider(scrollbox.list(elements), true)
  end

  function W.rows()
    local out = {}
    for i, r in ipairs(W.box:GetFrames()) do out[i] = r end
    return out
  end

  function W.row(i)
    for _, r in ipairs(W.box:GetFrames()) do
      if r:GetElementData().index == i then return r end
    end
  end

  function W.scroll(p) W.box:SetScrollPercentage(p) end

  function W.callbacks() return W.box.callbacks.OnInitializedFrame or {} end

  return W
end

return M
