-- Fakes of Recent Allies on both clients and Retail's social window card view (TASK-036, DR-016,
-- DR-010). Facts only; no Blizzard code is copied. Blizzard_RecentAllies' Templates.xml,
-- Templates.lua and Util.lua are byte-identical in Forever 1.60.1 and live 12.1.x; RA below is
-- Blizzard_RecentAllies/Blizzard_RecentAlliesTemplates.
--   RecentAlliesEntryTemplate  RA.xml:86-205: a Button 53 high (:87); OnlineStatusIcon 16 x 16 at
--     TOPLEFT 2, -4 (:90-95); PartyButton 24 x 32 at RIGHT (:99-103, :79-80); StateIconContainer
--     32 x 20 at TOPRIGHT -24 (:104-108); CharacterData 44 high from the icon's TOPRIGHT +2, -2 to
--     the container's LEFT -2 (:122-127). CharacterData's children: Name (GameFontNormal, maxLines
--     1, 14 high, KeyValue maxWidth 150, TOPLEFT: :130-139); NameDivider from Name's TOPRIGHT +6, -2
--     to its BOTTOMRIGHT +7, +2 (:140-146); Level (14 high) at the divider's RIGHT +3 (:147-152);
--     LevelDivider at Level's +3 (:153-159); Class (14 high) at LevelDivider's RIGHT +3 to
--     CharacterData's RIGHT (:160-166); MostRecentInteraction (Game11Font, 14 high) TOPLEFT on
--     Name's BOTTOMLEFT 0, -1 and TOPRIGHT on Class's BOTTOMRIGHT 0, -1 (:167-174); Location
--     (Game11Font, 14 high) under it (:175-182); OnEnter / OnLeave the mixin's (:201-203)
--   RecentAlliesDividerTemplate  RA.xml:35-42: a Frame 16 high, no initializer
--   the list view  RA.lua:11-42: CreateScrollBoxListLinearView(0, 0, 0, 0, 1); its factory gives a
--     divider for an { isDivider = true } element or an entry row whose initializer calls
--     Initialize (and sets OnClick, not modelled); the provider is the allies with a divider before
--     the first unpinned one (:65-110; here R.dividerAt)
--   Initialize  RA.lua:130-137: row.elementData = elementData, then the texts: SetCharacterName
--     (:310-313: the display name in a colour code, then Name:SetWidth(math.min(
--     GetUnboundedStringWidth(), maxWidth)); a secret name's width reads secret, so that math.min
--     raises), SetCharacterLevel (:315-318: width = its text), SetCharacterClass (:320-329,
--     C_CreatureInfo.GetClassInfo; "" for an unknown class), the interaction (:265-268); Name and
--     the line are never re-anchored
--   the display name  Util.lua:40-42: RegionalUniqueNamesEnabled() and fullName or name (the 12.1.5
--     fake has no RegionalUniqueNamesEnabled: name)
--   OnEnter  RA.lua:139-157: always GameTooltip:SetOwner(self, "ANCHOR_RIGHT"), the lines (fullName
--     first), Show; OnLeave GameTooltip:Hide() (:143-145)
--   RecentAlliesSocialCardTemplate  RA.xml:283-368 (KeyValues :284-302): baseHeight 70; Background
--     (all points); PresenceHolder (19 x 19, SocialUISharedTemplates.xml:200-207); PartyButton
--     34 x 34 at RIGHT -4 (:311-315); TextHolder and StateDisplay (hidden) anchored by the layout;
--     Name, Level, Class UserScaledFontHeader, Name TOPLEFT on TextHolder (:330-334); Level after
--     Name +6 (:335-340); Class after Level +6 to TextHolder's RIGHT (:341-347);
--     MostRecentInteraction and Location UserScaledFontBody, the line first on Name's BOTTOMLEFT
--     +1, -4 (:348-353), Location under it -4 (:354-359); OnEnter / OnLeave (:363-367)
--   the card view  RA.lua:539-619: CreateScrollBoxListTreeListView(0, 10, 10, 10, 7, 3); factory:
--     spacer node (no initializer), header node, card node (Initialize); the extent calculator per
--     template (card 70 at the default text size: :1030-1032); the provider: a header node, then
--     the allies (:704-726; R.updateCards)
--   card Initialize  RA.lua:739-746: card.elementData = node:GetData(); InitializeCardDisplayText
--     (:773-783): the texts, the state display (:848-850, :1206-1237: shown with a pin or a sent
--     request, 18 per icon and 3 between), LayoutScaledContent (:854-863): presence CENTER at
--     TOPLEFT 3, -4 (:865-874); TextHolder from presence's BOTTOMRIGHT -4, 3 to PartyButton's LEFT
--     -5 and the card's BOTTOM +5 (:876-888); compact (:903-970) or expanded (:973-1021, a text
--     size above the default: :1025-1028, R.expanded); the line: ClearAllPoints, TOPLEFT on the
--     given text's BOTTOMLEFT +1, -4, RIGHT on TextHolder, Location under it (:890-900)
--   card OnEnter  RA.lua:1054-1064: GetAppropriateTooltip() (GameTooltip in game: FrameUtil.lua:
--     318-320), SetOwner(self, "ANCHOR_RIGHT"), SetMinimumWidth(250), the lines (fullName first),
--     Show; OnLeave hides it (:1192-1198)
--   SocialUIFrame  SocialUI.xml:3-4 (410 x 675); its RecentAlliesList exists only when
--     C_RecentAllies.IsSystemSupported (SocialUI.lua:296-303; opts.unsupported), its ScrollBox
--     from TopDivider -5 to BOTTOMRIGHT -23 (SocialUISharedTemplates.xml:121-198)
--   RecentAllyData  RecentAlliesDocumentation.lua:261-330 (R.ally)
--   C_CreatureInfo  the shared fake (spec/helpers/creature_info.lua, its facts cited there: the
--     client's class ids, a strict number argument, a secret one raises); allies.CLASSES is only
--     the row's class text (Blizzard's SetCharacterClass), which specs may grow
-- API: allies.install(fake, env) -> R
--   R.ally(o), R.allies, R.dividerAt (the divider's place in the list: nil for none), R.buildList(),
--   R.buildCard(opts), R.load(opts) (both frames, the card on Retail unless opts.noCard, then
--   ADDON_LOADED for each addon, FriendsFrame first), R.update(), R.updateCards(opts)
--   (opts.headers: a header and a spacer node first), R.rows(), R.cards() (shown entry frames in
--   order), R.callbacks(box), R.expanded
--   allies.ROW_REGIONS / CARD_REGIONS: the regions a row / card makes on itself before ours
-- Stand-ins (not in the sources; assertions are relative): FriendsFrame 385 x 424 at UIParent's
-- TOPLEFT 100, -100 (FriendsFrame.xml:479), its Inset at 4, -60 / -6, 26, the list at the Inset
-- +3, -4 / -3, +2 (FriendsFrame.xml:863-870), the ScrollBox 350 x 332; SocialUIFrame at 500, -50,
-- its list content at -1.5, -72 / -2, 2 and a ScrollBox 381.5 x 469; the divider atlas
-- allies.DIVIDER (1) wide; allies.CLASSES for C_CreatureInfo.GetClassInfo; "Level %d" for
-- SOCIAL_UI_RECENT_ALLIES_CARD_LEVEL_DISPLAY_FORMAT; a fixed gold colour code; the default text
-- scale (1; R.scale and fake.userFontScale change it: the user-scaled fonts' heights and the card's
-- secondary line spacing follow, the other card offsets do not); every list row 53 high and every card-view row 70 high (the scrollbox fake's one
-- extent); selection, presence and pin icons, OnClick and the item-load re-show are not modelled.
-- GetLeft / GetRight come from fake.rect on the regions the surface reads (Class; the card's
-- TextHolder, Name, Class and StateDisplay).
local addon = require("spec.helpers.addon")
local scrollbox = require("spec.helpers.scrollbox")
local secret = require("spec.helpers.secret")
local ui = require("spec.helpers.ui")

local M = {
  ADDONS = { list = "Blizzard_FriendsFrame", card = "Blizzard_SocialUI" },
  ROW_REGIONS = 1, CARD_REGIONS = 6,
  CLASSES = { [1] = "Warrior", [2] = "Paladin", [6] = "Death Knight", [12] = "Demon Hunter" },
  LEVEL = "Level %d",
  DIVIDER = 1,
}

local function font(parent, fontObject)
  local fs = parent:CreateFontString(nil, "BORDER", fontObject)
  fs:SetJustifyH("LEFT")
  fs:SetMaxLines(1)
  return fs
end

-- A secret text's widths read secret (SimpleFontStringAPIDocumentation.lua).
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

local function wrap(text) return "|cffffd200" .. text .. "|r" end

local function onEnter(self) -- RA.lua:139-157
  local tip, data = self._client.tooltip, self.elementData
  local c = data.characterData
  tip:SetOwner(self, "ANCHOR_RIGHT")
  tip:AddLine(c.fullName)
  tip:AddLine(tostring(c.level), 1, 1, 1)
  tip:AddLine(M.CLASSES[c.classID] or "", 1, 1, 1)
  if data.stateData.currentLocation then tip:AddLine(data.stateData.currentLocation, 1, 1, 1) end
  tip:Show()
end

local function onEnterCard(self) -- RA.lua:1054-1064
  local tip, c = self._client.tooltip, self.elementData.characterData
  tip:SetOwner(self, "ANCHOR_RIGHT")
  tip:SetMinimumWidth(250)
  tip:AddLine(c.fullName)
  tip:AddLine(M.LEVEL:format(c.level) .. " " .. (M.CLASSES[c.classID] or ""), 1, 1, 1)
  tip:Show()
end

local function onLeave(self) self._client.tooltip:Hide() end

ui.TEMPLATES.RecentAlliesEntryTemplate = function(row, fake)
  row:SetHeight(53)
  local status = row:CreateTexture(nil, "BORDER")
  status:SetSize(16, 16)
  status:SetPoint("TOPLEFT", 2, -4)
  local party = fake.newFrame("Button", nil, row)
  party:SetSize(24, 32)
  party:SetPoint("RIGHT")
  local icons = fake.newFrame("Frame", nil, row)
  icons:SetSize(32, 20)
  icons:SetPoint("TOPRIGHT", -24, 0)
  local data = fake.newFrame("Frame", nil, row)
  data:SetHeight(44)
  data:SetPoint("TOPLEFT", status, "TOPRIGHT", 2, -2)
  data:SetPoint("RIGHT", icons, "LEFT", -2, 0)
  local name = font(data, "GameFontNormal")
  name:SetHeight(14)
  name.maxWidth = 150
  name:SetPoint("TOPLEFT")
  local nameDivider = data:CreateTexture(nil, "BORDER")
  nameDivider:SetWidth(M.DIVIDER)
  nameDivider:SetPoint("TOPLEFT", name, "TOPRIGHT", 6, -2)
  nameDivider:SetPoint("BOTTOMLEFT", name, "BOTTOMRIGHT", 7, 2)
  local level = font(data, "GameFontNormal")
  level:SetHeight(14)
  level:SetPoint("LEFT", nameDivider, "RIGHT", 3, 0)
  local levelDivider = data:CreateTexture(nil, "BORDER")
  levelDivider:SetWidth(M.DIVIDER)
  levelDivider:SetPoint("TOPLEFT", level, "TOPRIGHT", 3, -2)
  levelDivider:SetPoint("BOTTOMLEFT", level, "BOTTOMRIGHT", 3, 2)
  local class = font(data, "GameFontNormal")
  class:SetHeight(14)
  class:SetPoint("LEFT", levelDivider, "RIGHT", 3, 0)
  class:SetPoint("RIGHT")
  local line = font(data, "Game11Font")
  line:SetHeight(14)
  line:SetPoint("TOPLEFT", name, "BOTTOMLEFT", 0, -1)
  line:SetPoint("TOPRIGHT", class, "BOTTOMRIGHT", 0, -1)
  local location = font(data, "Game11Font")
  location:SetHeight(14)
  location:SetPoint("TOPLEFT", line, "BOTTOMLEFT")
  location:SetPoint("TOPRIGHT", line, "BOTTOMRIGHT")
  secretWidths(name)
  drawn(class, fake)
  row.OnlineStatusIcon, row.PartyButton, row.StateIconContainer, row.CharacterData = status, party, icons, data
  data.Name, data.NameDivider, data.Level, data.LevelDivider = name, nameDivider, level, levelDivider
  data.Class, data.MostRecentInteraction, data.Location = class, line, location
  data.Dividers = { nameDivider, levelDivider }
  row.scripts.OnEnter, row.scripts.OnLeave = onEnter, onLeave
end
scrollbox.TEMPLATE_TYPES.RecentAlliesEntryTemplate = "Button"

ui.TEMPLATES.RecentAlliesDividerTemplate = function(f) f:SetHeight(16) end
scrollbox.TEMPLATE_TYPES.RecentAlliesDividerTemplate = "Frame"

ui.TEMPLATES.RecentAlliesSocialCardTemplate = function(card, fake)
  card:SetHeight(70)
  local bg = card:CreateTexture(nil, "BACKGROUND")
  bg:SetAllPoints(card)
  local presence = fake.newFrame("Frame", nil, card)
  presence:SetSize(19, 19)
  local party = fake.newFrame("Button", nil, card)
  party:SetSize(34, 34)
  party:SetPoint("RIGHT", -4, 0)
  local holder = fake.newFrame("Frame", nil, card)
  local state = fake.newFrame("Frame", nil, card)
  state:SetSize(0, 18)
  state:Hide()
  local function header()
    local fs = card:CreateFontString(nil, "ARTWORK", "UserScaledFontHeader")
    fs:SetMaxLines(1)
    return fs
  end
  local name, level, class = header(), header(), header()
  name:SetPoint("TOPLEFT", holder)
  level:SetPoint("LEFT", name, "RIGHT", 6, 0)
  level:SetPoint("TOP", name)
  class:SetPoint("LEFT", level, "RIGHT", 6, 0)
  class:SetPoint("TOP", name)
  class:SetPoint("RIGHT", holder)
  local line = card:CreateFontString(nil, "ARTWORK", "UserScaledFontBody")
  line:SetMaxLines(1)
  line:SetPoint("TOPLEFT", name, "BOTTOMLEFT", 1, -4)
  local location = card:CreateFontString(nil, "ARTWORK", "UserScaledFontBody")
  location:SetMaxLines(1)
  location:SetPoint("TOPLEFT", line, "BOTTOMLEFT", 0, -4)
  secretWidths(name)
  drawn(holder, fake)
  drawn(name, fake)
  drawn(class, fake)
  drawn(state, fake)
  card.Background, card.PresenceHolder, card.PartyButton, card.TextHolder = bg, presence, party, holder
  card.StateDisplay, card.Name, card.Level, card.Class = state, name, level, class
  card.MostRecentInteraction, card.Location = line, location
  card.scripts.OnEnter, card.scripts.OnLeave = onEnterCard, onLeave
end
scrollbox.TEMPLATE_TYPES.RecentAlliesSocialCardTemplate = "Button"
ui.TEMPLATES.SocialUIScrollableHeaderTemplate = function(f) f:SetHeight(24) end -- SocialUISharedTemplates.xml:95-110
scrollbox.TEMPLATE_TYPES.SocialUIScrollableHeaderTemplate = "Button"
ui.TEMPLATES.SocialUIScrollableSpacerTemplate = function(f) f:SetHeight(2) end -- :112-118
scrollbox.TEMPLATE_TYPES.SocialUIScrollableSpacerTemplate = "Frame"

function M.install(fake, env)
  local R = { allies = {}, expanded = false, scale = 1 }

  require("spec.helpers.creature_info").install(env)

  local function display(c) -- Util.lua:40-42
    local f = env.RegionalUniqueNamesEnabled
    if type(f) == "function" and f() then return c.fullName end
    return c.name
  end

  local function initialize(row, data) -- RA.lua:130-137, :265-268, :310-333
    row.elementData = data
    local c, d = data.characterData, row.CharacterData
    local shown = display(c)
    d.Name:SetText(secret.is(shown) and shown or wrap(shown))
    d.Name:SetWidth(math.min(d.Name:GetUnboundedStringWidth(), d.Name.maxWidth))
    d.Level:SetText(wrap(tostring(c.level)))
    d.Level:SetWidth(d.Level:GetUnboundedStringWidth())
    d.Class:SetText(M.CLASSES[c.classID] or "")
    d.Location:SetText(data.stateData.currentLocation or "")
    local first = data.interactionData.interactions[1]
    d.MostRecentInteraction:SetText(first and first.description or "")
  end

  -- LayoutScaledContent (RA.lua:854-1021) at text scale R.scale: the secondary lines' spacing is
  -- TextSizeManager:GetScaledValue(4) (Templates.lua:891, :1008; TextSizeManager.lua:125-127); the other
  -- offsets stay as at scale 1 (their weighted scale is not modelled).
  local function layoutCard(card)
    local spacing = 4 * R.scale
    local presence, holder, state = card.PresenceHolder, card.TextHolder, card.StateDisplay
    presence:ClearAllPoints()
    presence:SetPoint("CENTER", card, "TOPLEFT", 3, -4)
    holder:ClearAllPoints()
    holder:SetPoint("TOPLEFT", presence, "BOTTOMRIGHT", -4, 3)
    holder:SetPoint("RIGHT", card.PartyButton, "LEFT", -5, 0)
    holder:SetPoint("BOTTOM", card, "BOTTOM", 0, 5)
    local l, _, r = fake.rect(holder)
    local total = r - l
    local stateWidth = state:GetWidth()
    local stateOffset = stateWidth > 0 and 2 or 0
    local follow
    if not R.expanded then
      local remaining = total - 12 - stateWidth - stateOffset
      local levelWidth = card.Level:GetUnboundedStringWidth()
      card.Level:SetWidth(levelWidth)
      remaining = remaining - levelWidth
      local classNeeded = card.Class:GetUnboundedStringWidth()
      local byRemaining = remaining - math.min(classNeeded, 30)
      local maxName = math.max(math.min(total * 0.5, byRemaining), remaining - classNeeded)
      local nameNeeded = card.Name:GetUnboundedStringWidth()
      if nameNeeded <= byRemaining then maxName = nameNeeded end
      local nameWidth = math.min(nameNeeded, math.max(maxName, 0))
      card.Name:SetWidth(nameWidth)
      remaining = remaining - nameWidth
      card.Class:SetWidth(math.min(classNeeded, math.max(remaining, 0)))
      card.Level:ClearAllPoints()
      card.Level:SetPoint("LEFT", card.Name, "RIGHT", 6, 0)
      card.Level:SetPoint("TOP", card.Name)
      card.Class:ClearAllPoints()
      card.Class:SetPoint("LEFT", card.Level, "RIGHT", 6, 0)
      card.Class:SetPoint("TOP", card.Level)
      state:ClearAllPoints()
      state:SetPoint("LEFT", card.Class, "RIGHT", stateOffset, 0)
      follow = card.Name
    else
      card.Name:SetWidth(math.min(card.Name:GetUnboundedStringWidth(), math.max(total - stateWidth - stateOffset, 0)))
      card.Level:SetWidth(math.min(card.Level:GetUnboundedStringWidth(), math.max(total - 6 - 30, 0)))
      state:ClearAllPoints()
      state:SetPoint("LEFT", card.Name, "RIGHT", stateOffset, 0)
      card.Level:ClearAllPoints()
      card.Level:SetPoint("TOPLEFT", card.Name, "BOTTOMLEFT", 0, -spacing)
      card.Class:ClearAllPoints()
      card.Class:SetPoint("LEFT", card.Level, "RIGHT", 6, 0)
      card.Class:SetPoint("TOP", card.Level)
      card.Class:SetPoint("RIGHT", holder)
      follow = card.Level
    end
    card.MostRecentInteraction:ClearAllPoints()
    card.MostRecentInteraction:SetPoint("TOPLEFT", follow, "BOTTOMLEFT", 1, -spacing)
    card.MostRecentInteraction:SetPoint("RIGHT", holder)
    card.Location:ClearAllPoints()
    card.Location:SetPoint("TOPLEFT", card.MostRecentInteraction, "BOTTOMLEFT", 0, -spacing)
    card.Location:SetPoint("RIGHT", holder)
  end

  local function initializeCard(card, node) -- RA.lua:739-783, :1206-1237
    fake.userFontScale = R.scale
    local data = node:GetData()
    card.elementData = data
    local c, st = data.characterData, data.stateData
    local shown = display(c)
    card.Name:SetText(secret.is(shown) and shown or wrap(shown))
    card.Level:SetText(M.LEVEL:format(c.level))
    card.Class:SetText(M.CLASSES[c.classID] or "")
    local first = data.interactionData.interactions[1]
    card.MostRecentInteraction:SetText(first and first.description or "")
    card.Location:SetText(st.currentLocation or "")
    local pinned, requested = st.pinExpirationDate ~= nil, st.friendRequestSentThisSession == true
    card.StateDisplay:SetShown(pinned or requested)
    local width = (pinned and 18 or 0) + (requested and 18 or 0) + ((pinned and requested) and 3 or 0)
    card.StateDisplay:SetWidth(width)
    layoutCard(card)
  end

  function R.ally(o) -- RecentAllyData (RecentAlliesDocumentation.lua:261-330)
    return {
      characterData = { guid = o.guid or "Player-1-0", name = o.name, fullName = o.fullName or o.name,
        realmName = o.realm or "", level = o.level or 60, classID = o.classID or 1, raceID = 2, sex = 2 },
      stateData = { isOnline = o.online ~= false, isDND = false, isAFK = false, isConvertedLegacyFriend = false,
        pinExpirationDate = o.pinned, friendRequestSentThisSession = o.requested == true,
        currentLocation = o.location },
      interactionData = { interactions = { { type = 1, description = o.interaction or "Grouped in Deadmines",
        timestamp = 0, contextData = {} } }, note = o.note },
    }
  end

  function R.buildList()
    local friends = fake.newFrame("Frame", nil, env.UIParent)
    friends:SetSize(385, 424)
    friends:SetPoint("TOPLEFT", env.UIParent, "TOPLEFT", 100, -100)
    local inset = fake.newFrame("Frame", nil, friends)
    inset:SetPoint("TOPLEFT", 4, -60)
    inset:SetPoint("BOTTOMRIGHT", -6, 26)
    local frame = fake.newFrame("Frame", nil, friends)
    frame:SetAllPoints(friends)
    local list = fake.newFrame("Frame", nil, frame)
    list:SetPoint("TOPLEFT", inset, "TOPLEFT", 3, -4)
    list:SetPoint("BOTTOMRIGHT", inset, "BOTTOMRIGHT", -3, 2)
    local box = fake.newFrame("Frame", nil, list, "WowScrollBoxList")
    box:SetPoint("TOPLEFT")
    box:SetSize(350, 332)
    local view = env.CreateScrollBoxListLinearView(0, 0, 0, 0, 1)
    view:SetElementExtent(53)
    view:SetElementFactory(function(factory, data)
      if data.isDivider then
        factory("RecentAlliesDividerTemplate")
      else
        factory("RecentAlliesEntryTemplate", initialize)
      end
    end)
    env.ScrollUtil.InitScrollBoxListWithScrollBar(box, fake.newFrame("EventFrame", nil, list), view)
    list.ScrollBox, frame.List, R.box = box, list, box
    addon.assign(env, "RecentAlliesFrame", frame)
    return frame
  end

  local function node(data) return { data = data, GetData = function(self) return self.data end } end

  function R.buildCard(opts)
    opts = opts or {}
    local social = fake.newFrame("Frame", nil, env.UIParent)
    social:SetSize(410, 675)
    social:SetPoint("TOPLEFT", env.UIParent, "TOPLEFT", 500, -50)
    if not opts.unsupported then
      local content = fake.newFrame("Frame", nil, social)
      content:SetPoint("TOPLEFT", social, "TOPLEFT", -1.5, -72)
      content:SetPoint("BOTTOMRIGHT", social, "BOTTOMRIGHT", -2, 2)
      local box = fake.newFrame("Frame", nil, content, "WowScrollBoxList")
      box:SetPoint("TOPLEFT", content, "TOPLEFT", 5, -58)
      box:SetSize(381.5, 469)
      local view = env.CreateScrollBoxListTreeListView(0, 10, 10, 10, 7, 3)
      view:SetElementFactory(function(factory, n)
        local d = n:GetData()
        if d.isSpacer then
          factory("SocialUIScrollableSpacerTemplate")
        elseif d.headerText then
          factory("SocialUIScrollableHeaderTemplate", function() end)
        else
          factory("RecentAlliesSocialCardTemplate", initializeCard)
        end
      end)
      view:SetElementExtentCalculator(function(_, n)
        local d = n:GetData()
        if d.isSpacer then return 2 elseif d.headerText then return 24 end
        return 70
      end)
      env.ScrollUtil.InitScrollBoxListWithScrollBar(box, fake.newFrame("EventFrame", nil, content), view)
      content.ScrollBox, social.RecentAlliesList, R.cardBox = box, content, box
    end
    addon.assign(env, "SocialUIFrame", social)
    return social
  end

  function R.load(opts)
    opts = opts or {}
    R.buildList()
    local names = { M.ADDONS.list }
    if fake.client ~= "forever" and not opts.noCard then
      R.buildCard()
      names[2] = M.ADDONS.card
    end
    for _, name in ipairs(names) do
      fake.addons[name] = true
      fake.fire("ADDON_LOADED", name, false)
    end
  end

  function R.update()
    local elements = {}
    for _, a in ipairs(R.allies) do
      if #elements + 1 == R.dividerAt then elements[#elements + 1] = { isDivider = true } end
      elements[#elements + 1] = a
    end
    if R.dividerAt and R.dividerAt > #elements then elements[#elements + 1] = { isDivider = true } end
    R.box:SetDataProvider(scrollbox.list(elements), true)
  end

  function R.updateCards(opts)
    opts = opts or {}
    local nodes = {}
    if opts.headers then
      nodes[#nodes + 1] = node({ headerText = "Recent allies" })
      nodes[#nodes + 1] = node({ isSpacer = true })
    end
    for _, a in ipairs(R.allies) do nodes[#nodes + 1] = node(a) end
    R.cardBox:SetDataProvider(scrollbox.list(nodes), true)
  end

  function R.rows()
    local out = {}
    for _, f in ipairs(R.box:GetFrames()) do
      if f.CharacterData then out[#out + 1] = f end
    end
    return out
  end

  function R.cards()
    local out = {}
    for _, f in ipairs(R.cardBox:GetFrames()) do
      if f.TextHolder then out[#out + 1] = f end
    end
    return out
  end

  function R.callbacks(box) return (box or R.box).callbacks.OnInitializedFrame or {} end

  return R
end

return M
