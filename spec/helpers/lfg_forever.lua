-- A fake of Blizzard_GroupFinder_VanillaStyle (Forever's Group Finder) and of the C_LFGList search
-- API (TASK-027, DR-010, DR-014). Facts only, from Blizzard's UI source (forever ref):
-- Blizzard_GroupFinder_VanillaStyle.toc (TOC), Blizzard_LFGVanilla_Browse.lua (Browse.lua),
-- Mainline/Blizzard_LFGVanilla_Browse.xml (Browse.xml) and LFGListInfoDocumentation.lua (Doc).
-- No Blizzard code is copied; each part names the lines it models.
--   lfg.ADDON  LoadOnDemand (TOC:6): nothing of it exists until F.load()
--   lfg.install(fake, env) -> F
--     env.C_LFGList  the engine API (there before the addon): GetSearchResultInfo (Doc:394-409,
--       leaderName nilable :984, numMembers :994), GetSearchResultPlayerInfo, GetSearchResultLeaderInfo
--       (Doc:411-443, name nilable :1021, isLeader :1029), from F.results, as new tables. A secret
--       argument raises (Doc:398). F.calls / F.callLog count the calls made through env.C_LFGList:
--       the fake's Blizzard code reads the same data uncounted, so they are the addon's reads
--     F.results[id] = { leaderName, numMembers, members = { { name, classFilename, level, isLeader } },
--       discord, newPlayerFriendly, activity }: values may be secrets (activity: the ActivityName text); members holds the leader, flagged
--     F.load(opts)  the addon's globals and LFGBrowseSearchEntryTooltip, set as the client sets them,
--       then ADDON_LOADED(ADDON); opts.retail: Retail's three globals instead; opts.without: names left out
--     F.row(id[, x, y])  a row (Browse.xml:139-209) under UIParent, TOPLEFT at x, y (100, 600), set up as
--       LFGBrowseSearchEntry_Init does (Browse.lua:357-362); its 7 regions come first among its regions
--     F.update(row)  the update by name (OnEvent, Browse.lua:511-517); F.hover(row), F.leave()
--     F.tooltip, F.listed (the names its last UpdateAndShow listed), F.scriptHooks (HookScript calls)
--     F.clamped(w) -> l, b, r, t  w's rect kept on the 1024 x 768 screen when w is clamped
--   ui.TEMPLATES.GameTooltipTemplate  the GameTooltip line API, hidden until shown; Show lays it out
--     (C side, a stated model): layout.tooltip's content width, lines wrapped at it, 2 between
--     lines, PADDING around
-- Stand-ins (not in the source; assertions are relative): the crown is CROWN square (useAtlasSize,
-- Browse.xml:150), the level "Lvl <n>" (LEVEL_ABBR), the tooltip's rows TIP_ROW high. With a secret
-- leaderName the update skips the cap (secure code compares secrets; this fake cannot), and the
-- name's widths read as secret (SimpleFontStringAPIDocumentation.lua:339-341, 398-400).
local addon = require("spec.helpers.addon")
local layout = require("spec.helpers.layout")
local secret = require("spec.helpers.secret")
local text = require("spec.helpers.text")
local ui = require("spec.helpers.ui")

local M = { ADDON = "Blizzard_GroupFinder_VanillaStyle", CROWN = 16, TIP_ROW = 14, PADDING = 10, SCREEN = { 1024, 768 } }

local function copy(t)
  if type(t) ~= "table" then return t end
  local out = {}
  for k, v in pairs(t) do out[k] = v end
  return out
end

ui.TEMPLATES.GameTooltipTemplate = function(w, fake)
  w.shown, w.lines, w.minWidth = false, {}, 0
  function w:SetOwner(owner, anchor) self.owner, self.anchor, self.lines, self.minWidth = owner, anchor, {}, 0 end
  function w:GetOwner() return self.owner end
  function w:NumLines() return #self.lines end
  function w:AddLine(t, r, g, b, wrap) self.lines[#self.lines + 1] = { t, r, g, b, wrap = wrap } end
  function w:SetMinimumWidth(v) self.minWidth = v end
  function w:GetMinimumWidth() return self.minWidth or 0 end
  local show = w.Show
  function w:Show()
    local width, height = layout.tooltip(fake, nil, self), 0
    for i, line in ipairs(self.lines) do
      local size = text.size(i == 1 and "GameTooltipHeaderText" or "GameTooltipText", fake.locale)
      height = height + (line.wrap and #text.lines(line[1] or "", size, width, true) or 1) * size + (i > 1 and 2 or 0)
    end
    self.width, self.height = width + 2 * M.PADDING, height + 2 * M.PADDING
    return show(self)
  end
end

function M.install(fake, env)
  local F = { results = {}, calls = 0, callLog = {}, listed = {}, scriptHooks = {} }

  local function info(id)
    local r = F.results[id]
    if not r then return nil end
    return { searchResultID = id, leaderName = r.leaderName, numMembers = r.numMembers,
      newPlayerFriendly = r.newPlayerFriendly, discord = r.discord, activity = r.activity }
  end
  local function player(id, i)
    local r = F.results[id]
    return r and r.members and copy(r.members[i]) or nil
  end
  local function leader(id)
    for _, m in ipairs(F.results[id] and F.results[id].members or {}) do
      if m.isLeader == true then return copy(m) end
    end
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
    GetSearchResultLeaderInfo = counted("GetSearchResultLeaderInfo", leader) })

  function F.clamped(w)
    local l, b, r, t = fake.rect(w)
    if w.clamped then
      if r > M.SCREEN[1] then l, r = l - (r - M.SCREEN[1]), M.SCREEN[1] end
      if l < 0 then l, r = 0, r - l end
      if b < 0 then b, t = 0, t - b end
      if t > M.SCREEN[2] then b, t = b - (t - M.SCREEN[2]), M.SCREEN[2] end
    end
    return l, b, r, t
  end

  -- LFGBrowseSearchEntry_Update (Browse.lua:364-504): the anchor (solo :388, group :398), the width
  -- reset and cap at NameMaxWidth less the shown icons (:456-491), OnEnter under the cursor (:497-503).
  local function update(self)
    local i = info(self.resultID)
    if not i then
      self:Hide()
      return
    end
    self:Show()
    if i.numMembers == 1 then
      self.PartyIcon:Hide()
      self.ClassIcon:Show()
      self.Level:Show()
      local m = player(self.resultID, 1)
      if m and m.classFilename and m.level then
        self.Level:SetText("Lvl " .. m.level)
      else
        self.Level:Hide()
        self.ClassIcon:Hide()
      end
      self.Name:SetPoint("TOPLEFT", self.PartyIcon, "TOPLEFT", self.NameSoloOffsetX, self.NameSoloOffsetY)
      self.NewPlayerFriendlyIcon:SetPoint("LEFT", self.ClassIcon, "RIGHT", 2, 0)
    else
      self.PartyIcon:Show()
      self.Level:Hide()
      self.ClassIcon:Hide()
      self.Name:SetPoint("TOPLEFT", self.PartyIcon, "TOPRIGHT", self.NameGroupOffsetX, self.NameGroupOffsetY)
      self.NewPlayerFriendlyIcon:SetPoint("LEFT", self.DiscordIcon or self.Name, "RIGHT", 2, 0)
    end
    self.Name:SetWidth(0)
    self.Name:SetText(i.leaderName)
    self.ActivityName:SetText(i.activity or "") -- :474 (the text itself: :415-431, a name or "N activities")
    local max = self.NameMaxWidth
    self.DiscordIcon:SetShown(i.discord == true)
    if i.discord then
      max = max - self.DiscordIcon:GetWidth() - 4
      self.Level:SetPoint("BOTTOMLEFT", self.DiscordIcon, "BOTTOMRIGHT", 4, 0)
    else
      self.Level:SetPoint("BOTTOMLEFT", self.Name, "BOTTOMRIGHT", 4, 0)
    end
    if i.newPlayerFriendly then
      self.NewPlayerFriendlyIcon:Show()
      max = max - self.NewPlayerFriendlyIcon:GetWidth() - 1
    else
      self.NewPlayerFriendlyIcon:Hide()
    end
    local w = self.Name:GetWidth()
    if not secret.is(w) and w > max then self.Name:SetWidth(max) end
    if fake.mouseFocus == self then env.LFGBrowseSearchEntry_OnEnter(self) end
  end

  -- LFGBrowseSearchEntryTooltip_UpdateAndShow (Browse.lua:578-875): the leader, the other members only
  -- for numMembers <= 10 (:646-666); Show (:837), then the width, at least 200 (:4, :840), and height.
  local function updateAndShow(self, resultID)
    local i, listed, l = info(resultID), {}, leader(resultID)
    if l and l.name then listed[1] = l.name end
    if i.numMembers <= 10 then
      for k = 1, i.numMembers do
        local m = player(resultID, k)
        if m and m.name and not m.isLeader then listed[#listed + 1] = m.name end
      end
    end
    F.listed = listed
    self:Show()
    self:SetWidth(200)
    self:SetHeight(F.tipHeight or 40 + M.TIP_ROW * (#listed + 2))
  end

  -- LFGBrowseSearchEntry_OnEnter / _OnLeave (Browse.lua:534-546): the tooltip global looked up at call
  -- time, then the tooltip anchored to the row.
  local function onEnter(self)
    env.LFGBrowseSearchEntryTooltip_UpdateAndShow(env.LFGBrowseSearchEntryTooltip, self.resultID)
    env.LFGBrowseSearchEntryTooltip:SetPoint("TOPLEFT", self, "TOPRIGHT", 8, 38)
  end
  local function onLeave() env.LFGBrowseSearchEntryTooltip:Hide() end

  -- A width-0 FontString is as wide as its text (Browse.lua:623, 652); a secret text, secret widths.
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
  -- collapsesLayout (Browse.xml:162): hidden, the icon takes no width.
  local function collapses(tex, w)
    local show, hide = tex.Show, tex.Hide
    function tex:Show() self.width = w; return show(self) end
    function tex:Hide() self.width = 0; return hide(self) end
  end
  local function region(row, kind, font, w, h, ...)
    local r = kind == "Texture" and row:CreateTexture(nil, "ARTWORK") or row:CreateFontString(nil, "ARTWORK", font)
    if kind == "FontString" then r:SetJustifyH("LEFT") end
    if w then r:SetSize(w, h) end
    r:SetPoint(...)
    return r
  end

  function F.row(id, x, y)
    local row = fake.newFrame("Button", nil, env.UIParent)
    row:SetSize(312, 52)
    row:SetPoint("TOPLEFT", env.UIParent, "BOTTOMLEFT", x or 100, y or 600)
    row.NameSoloOffsetX, row.NameSoloOffsetY, row.NameGroupOffsetX, row.NameGroupOffsetY, row.NameMaxWidth = 5, 0, 0, 0, 200
    local party = region(row, "Texture", nil, M.CROWN, M.CROWN, "TOPLEFT", 8, -14) -- Browse.xml:150-154
    local name = region(row, "FontString", "GameFontNormalLarge", 0, 14, "TOPLEFT", party, "TOPRIGHT", 0, -2) -- :155-161
    name:SetMaxLines(1)
    autoWidth(name)
    local discord = region(row, "Texture", nil, 16, 16, "LEFT", name, "RIGHT", 4, 0) -- :162-167
    collapses(discord, 16)
    discord:Hide()
    local level = region(row, "FontString", "GameFontDisable", 0, 14, "BOTTOMLEFT", discord, "BOTTOMRIGHT", 4, 0) -- :168-173
    local class = region(row, "Texture", nil, 24, 24, "BOTTOMLEFT", level, "BOTTOMRIGHT", 3, -5) -- :174-179
    class:Hide()
    local newPlayer = region(row, "Texture", nil, 20, 20, "LEFT", class, "RIGHT", 2, 0) -- :180-186
    -- ActivityName (:187-191): GameFontDisableLeft, Size 0 x 15 (as wide as its text, no cap of its own),
    -- TOPLEFT on the Name's BOTTOMLEFT, 0, -2; the update never re-anchors it (Browse.lua:364-504)
    local activity = region(row, "FontString", "GameFontDisable", 0, 15, "TOPLEFT", name, "BOTTOMLEFT", 0, -2)
    autoWidth(activity)
    local data = fake.newFrame("Frame", nil, row) -- :196-200 (LFGVanillaListGroupDataDisplayTemplate, :4-5)
    data:SetSize(200, 32)
    data:SetPoint("RIGHT", row, "RIGHT", -2, -1)
    row.PartyIcon, row.Name, row.DiscordIcon, row.Level, row.ClassIcon = party, name, discord, level, class
    row.NewPlayerFriendlyIcon, row.ActivityName, row.DataDisplay = newPlayer, activity, data
    row.scripts.OnEnter, row.scripts.OnLeave = onEnter, onLeave -- bound at creation (:202-208)
    row.resultID = id
    env.LFGBrowseSearchEntry_Update(row)
    return row
  end

  function F.update(row) env.LFGBrowseSearchEntry_Update(row) end
  function F.hover(row) fake.hover(row) end
  function F.leave() fake.hover(nil) end

  function F.load(opts)
    opts = opts or {}
    local skip = {}
    for _, n in ipairs(opts.without or {}) do skip[n] = true end
    local function set(n, v) if not skip[n] then addon.assign(env, n, v) end end
    if opts.retail then
      for _, n in ipairs({ "LFGListSearchEntry_Update", "LFGListUtil_SetSearchEntryTooltip",
        "LFGListApplicationViewer_UpdateApplicantMember" }) do set(n, function() end) end
    else
      local t = fake.newFrame("Frame", nil, env.UIParent) -- Browse.xml:361-366: 200 x 1, TOPLEFT, hidden
      t.name, t.shown = "LFGBrowseSearchEntryTooltip", false
      t:SetSize(200, 1)
      t:SetPoint("TOPLEFT")
      t:SetFrameStrata("TOOLTIP")
      t:SetClampedToScreen(true)
      local hookScript = t.HookScript
      function t:HookScript(script, fn)
        F.scriptHooks[#F.scriptHooks + 1] = { script, fn }
        return hookScript(self, script, fn)
      end
      for k, getter in pairs({ GetLeft = 1, GetBottom = 2, GetRight = 3, GetTop = 4 }) do
        t[k] = function(self) return (select(getter, F.clamped(self))) end
      end
      F.tooltip = t
      set("LFGBrowseSearchEntryTooltip", t)
      set("LFGBrowseSearchEntry_Update", update)
      set("LFGBrowseSearchEntry_OnEnter", onEnter)
      set("LFGBrowseSearchEntryTooltip_UpdateAndShow", updateAndShow)
    end
    fake.addons[M.ADDON] = true
    fake.fire("ADDON_LOADED", M.ADDON, false)
  end

  return F
end

return M
