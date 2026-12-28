-- Fakes of the modern client APIs the addon hooks into, following the real client
-- code (Blizzard UI source, Forever 1.60.1 unless marked live). apis.install(g, fake,
-- client) puts the globals of that client (M.CLIENTS, default "forever") into g and
-- keeps their state on fake:
--   fake.client                 the client's name
--   fake.realm                  the realm as the client names it ("Argent Dawn"), or a
--                               function GetNormalizedRealmName calls instead
--   fake.regionalNames          what RegionalUniqueNamesEnabled returns (true), or a
--                               function it calls instead
--   fake.loggedIn               false until PLAYER_LOGIN fires (GetNormalizedRealmName
--                               is nil before it)
--   fake.apiCalls               every call, in order: { "Ns.Name", arg1, ... }
--   fake.restrictions           [Enum.AddOnRestrictionType value] = what
--                               C_RestrictedActions.IsAddOnRestrictionActive returns
--                               (nil reads as false; a function is called with the
--                               type, so a spec can make the query throw). During an
--                               ADDON_RESTRICTION_STATE_CHANGED dispatch
--                               (fake.inRestrictionDispatch) every query reads false
--   fake.secretRestrictions     what C_Secrets.HasSecretRestrictions returns (false)
--   fake.addons[name]           true: C_AddOns.IsAddOnLoaded(name) reports that addon
--                               loaded (TASK-017; the spec fires its ADDON_LOADED)
--   fake.senderNameFilters      the ChatFrameUtil sender name filters, in order
--   fake.messageEventFilters[event]  the ChatFrameUtil message event filters
--   fake.callbacks[event]       EventRegistry callbacks { owner, fn, args }
--   fake.tooltipPostCalls[type] the TooltipDataProcessor post-calls
--   fake.menuCallbacks[tag]     Menu.ModifyMenu's registrations ({ owner, fn })
--   fake.contextMenus           every menu MenuUtil.CreateContextMenu opened, in order:
--                               { owner, root } (TASK-034)
--   fake.units[token]           the units the unit APIs answer for (see Units below)
--   fake.group, fake.uninvited  the player's group and the kicks (see The group below)
--   fake.prefixes, fake.addonSent, fake.chatLockdown, fake.addonResult, fake.receiveAddon,
--   fake.ignored, fake.friends, fake.guildMembers  addon messages, friends and the guild (TASK-053)
--   fake.inGuild                IsInGuild() (TASK-058); GUILD addon messages give NotInGuild without it
--   fake.encodingErrors, fake.decompressNil  C_EncodingUtil (TASK-058; spec/helpers/encoding.lua): every
--                               call raises while encodingErrors is set; DecompressString returns nil
--                               instead of raising on bad input while decompressNil is set
--   fake.settings               { categories = { cat... }, added = { cat... },
--                                 opened = { cat... }, panel, canvas, current,
--                                 open(), select(cat), close() } (the Settings section)
--   fake.popups                 each StaticPopup shown so far: { which, text1, text2,
--                               data, text, button1, button2, hideOnEscape, shown };
--                               fake.shownPopups() the ones still shown, oldest first;
--                               fake.clickPopup(popup, index), fake.escapePopups(),
--                               fake.dead (see the StaticPopup section)
--   fake.popupDialogs           the backing store of StaticPopupDialogs (a proxy, so
--                               strict_safe sees every assignment; pairs() on it sees
--                               nothing)
--   fake.slashCmds              SlashCmdList's own entries: assigned, not imported yet
--                               (strict_safe sees every assignment; pairs() on
--                               SlashCmdList sees nothing)
--   fake.slashImported, fake.slashHash  the imported entries (the proxy behind
--                               SlashCmdList) and hash_SlashCmdList ([upper-cased
--                               command] = handler)
--   fake.slashHelp              how many times the client showed its unknown-command help
--   fake.chatEditBox            the edit box a slash handler gets as its second argument
-- Client-side dispatch, as the game does it:
--   fake.openMenu(tag, owner, contextData) -> description  a menu with that tag opens
--   fake.processTooltip(type, tooltip, data)   a tooltip of that data type is shown
--   ChatFrameUtil.ProcessSenderNameFilters / ProcessMessageEventFilters (real API)
--   EventRegistry:TriggerEvent (real API)
--   fake.hyperlinkEnter(frame, link, text, region, l, b, w, h) / fake.hyperlinkLeave(frame)
--                                              a chat frame's hyperlink scripts (ChatFrameMixin)
--   fake.slashCommand(text) -> ran             the player sends text from the chat edit box
--   ChatFrameUtil.ImportAllListsToHash (real API)
-- Client code calls addon callbacks through securecallfunction: an error goes to
-- fake.reportError (ui.load routes it to geterrorhandler, so env.errors sees it) and
-- the call yields nothing.
--
-- fake.requireWrapped(where, fn) is called with every handler the addon hands to
-- the client (see strict_safe in spec/helpers/ui.lua); it is a no-op unless set.
-- fake.global(name) reads a global of the addon's env (ui.lua binds it); nil unless set.
local secret = require("spec.helpers.secret")
local classes = require("spec.helpers.classes")

local M = {}

local function pack(...) return { n = select("#", ...), ... } end

local function bucket(t, k)
  t[k] = t[k] or {}
  return t[k]
end

local function indexOf(list, value)
  for i, v in ipairs(list) do
    if v == value then return i end
  end
  return nil
end

local function copy(list)
  local out = {}
  for i, v in ipairs(list) do out[i] = v end
  return out
end

local POPUP_SCRIPTS = { "OnAccept", "OnCancel", "OnShow", "OnHide", "EditBoxOnEnterPressed", "EditBoxOnEscapePressed",
  "OnButton1", "OnButton2", "OnButton3", "OnAlt", "OnEscape" } -- the last five: TASK-057

-- A table whose every assignment calls check(key, value) first; returns the proxy
-- and its backing store.
local function checked(check)
  local store = {}
  return setmetatable({}, {
    __index = store,
    __newindex = function(_, k, v)
      check(k, v)
      store[k] = v
    end,
  }), store
end

-- The clients ui.load can be (its `client` option, default "forever"). The build
-- dates are not recorded (the env's own date is used). classic is for the
-- unsupported path only: its constants differ, its build stays the env default (no
-- Classic source was read and nothing reads it). serverPopup marks 12.1.5's UnitPopup,
-- which writes contextData.server (fake.openUnitPopup).
M.CLIENTS = {
  forever = { project = 18, camelot = true, regionalNames = true, build = { "1.60.1", "71139", "Nov 1 2026", 16001 } },
  retail = { project = 1, build = { "12.1.5", "70961", "Nov 1 2026", 120105 }, serverPopup = true },
  retail_ptr = { project = 1, regionalNames = true, build = { "12.1.7", "71087", "Nov 1 2026", 120107 } },
  classic = { project = 2 },
}

function M.install(g, fake, client)
  fake.apiCalls = {}
  fake.restrictions = {}
  fake.inRestrictionDispatch = false
  fake.secretRestrictions = false
  fake.senderNameFilters, fake.messageEventFilters = {}, {}
  fake.tooltipPostCalls, fake.popups = {}, {}
  fake.settings = { categories = {}, added = {}, opened = {} }
  fake.requireWrapped = fake.requireWrapped or function() end
  fake.global = fake.global or function() return nil end
  fake.reportError = fake.reportError or function(e) error(e, 0) end

  -- fake.recordCalls = false stops the record (an allocation test measures the addon, not the fake).
  local function api(name, fn)
    return function(...)
      if fake.recordCalls ~= false then fake.apiCalls[#fake.apiCalls + 1] = { name, ... } end
      return fn(...)
    end
  end

  -- securecallfunction: fn's results, or nothing when it throws (the error goes to
  -- the error handler).
  local function finish(ok, ...)
    if ok then return ... end
    fake.reportError((...))
  end
  local function securecall(fn, ...)
    return finish(pcall(fn, ...))
  end

  -- Values checked against spec/fixtures/blizzard/facts.lua (spec/harness/ui_spec.lua).
  g.Enum = g.Enum or {}
  g.Enum.AddOnRestrictionType = { Combat = 0, Encounter = 1, ChallengeMode = 2, PvPMatch = 3, Map = 4, Chat = 5 }
  g.Enum.AddOnRestrictionState = { Inactive = 0, Activating = 1, Active = 2 }
  -- TASK-053: ChatConstantsDocumentation.lua:146-165 (Forever = live)
  g.Enum.SendAddonMessageResult = { Success = 0, InvalidPrefix = 1, InvalidMessage = 2, AddonMessageThrottle = 3,
    InvalidChatType = 4, NotInGroup = 5, TargetRequired = 6, InvalidChannel = 7, ChannelThrottle = 8, GeneralError = 9,
    NotInGuild = 10, AddOnMessageLockdown = 11, TargetOffline = 12 }
  g.Enum.TooltipDataType = { Item = 0, Spell = 1, Unit = 2 }
  -- TASK-057: SocialConstantsDocumentation.lua:6-18 (Forever = live)
  g.Enum.SocialWhoOrigin = { Unknown = 0, Social = 1, Chat = 2, Item = 3 }

  -- RestrictedActionsDocumentation.lua:58: false during the state-changed dispatch.
  g.C_RestrictedActions = {
    IsAddOnRestrictionActive = api("C_RestrictedActions.IsAddOnRestrictionActive", function(kind)
      if fake.inRestrictionDispatch then return false end
      local v = fake.restrictions[kind]
      if type(v) == "function" then return v(kind) end
      if v == nil then return false end
      return v
    end),
  }

  g.C_Secrets = {
    HasSecretRestrictions = api("C_Secrets.HasSecretRestrictions", function()
      return fake.secretRestrictions
    end),
  }

  -- TASK-017: C_AddOns.IsAddOnLoaded(name) -> loadedOrLoading, loaded
  -- (AddOnsDocumentation.lua:322-336, Forever and live): name is Nilable = false, so the
  -- C side refuses nil, and SecretArguments = "AllowedWhenUntainted" refuses a secret from
  -- tainted (addon) code. The fake has no addon mid-load: both returns are the same.
  fake.addons = {}
  g.C_AddOns = {
    IsAddOnLoaded = api("C_AddOns.IsAddOnLoaded", function(name)
      if name == nil then error("Usage: local loadedOrLoading, loaded = C_AddOns.IsAddOnLoaded(name)", 2) end
      if secret.is(name) then error("C_AddOns.IsAddOnLoaded: secret argument from tainted code", 2) end
      local on = fake.addons[name] == true
      return on, on
    end),
  }

  -------------------------------------------------------------------------
  -- CallbackRegistryMixin (Blizzard_SharedXMLBase/CallbackRegistry.lua): one
  -- callback per owner and event; a nil owner gets a generated number, a numeric
  -- owner is refused; extra registration arguments are closed over after the owner;
  -- TriggerEvent runs the closures, then the plain callbacks (registration order
  -- within each), each through securecallfunction. A callback registered during a
  -- dispatch waits for the next one; one unregistered during it is not called.
  -------------------------------------------------------------------------
  local nextOwner = 0
  local function newRegistry(name, where)
    local entries = {}
    local registry = {}

    function registry:UnregisterCallback(event, owner)
      if type(event) ~= "string" then error(name .. ":UnregisterCallback 'event' requires string type.", 2) end
      if owner == nil then error(name .. ":UnregisterCallback 'owner' is required.", 2) end
      local list = entries[event]
      for i = #(list or {}), 1, -1 do
        if list[i].owner == owner then table.remove(list, i) end
      end
    end

    function registry:RegisterCallback(event, fn, owner, ...)
      if where then fake.requireWrapped(where, fn) end
      if type(event) ~= "string" then error(name .. ":RegisterCallback 'event' requires string type.", 2) end
      if type(fn) ~= "function" then error(name .. ":RegisterCallback 'func' requires function type.", 2) end
      if owner == nil then
        nextOwner = nextOwner + 1
        owner = nextOwner
      elseif type(owner) == "number" then
        error(name .. ":RegisterCallback 'owner' as number is reserved internally.", 2)
      end
      self:UnregisterCallback(event, owner)
      local list = bucket(entries, event)
      list[#list + 1] = { owner = owner, fn = fn, args = select("#", ...) > 0 and pack(...) or nil }
      return owner
    end

    function registry:RegisterCallbackWithHandle(event, fn, owner, ...)
      owner = self:RegisterCallback(event, fn, owner, ...)
      return { Unregister = function() registry:UnregisterCallback(event, owner) end }
    end

    function registry:TriggerEvent(event, ...)
      if type(event) ~= "string" then error(name .. ":TriggerEvent 'event' requires string type.", 2) end
      local snapshot = copy(entries[event] or {})
      local function live(e) return indexOf(entries[event] or {}, e) ~= nil end
      for _, e in ipairs(snapshot) do
        if e.args and live(e) then
          local args = copy(e.args)
          for i = 1, select("#", ...) do args[e.args.n + i] = (select(i, ...)) end
          securecall(e.fn, e.owner, unpack(args, 1, e.args.n + select("#", ...)))
        end
      end
      for _, e in ipairs(snapshot) do
        if not e.args and live(e) then securecall(e.fn, e.owner, ...) end
      end
    end

    return registry, entries
  end

  local eventRegistry, eventCallbacks = newRegistry("CallbackRegistryMixin", "EventRegistry:RegisterCallback")
  fake.callbacks = eventCallbacks
  -- TASK-011 (chat hover) -------------------------------------------------
  -- A chat frame's hyperlink scripts (Blizzard_ChatFrameBase/Shared/ChatFrame.lua:27-33,
  -- Forever and live): OnHyperlinkEnter triggers "ChatFrame.OnHyperlinkEnter" with the
  -- frame and the script's arguments (link is the link data, "player:Bob:12:SAY"; text the
  -- whole hyperlink), OnHyperlinkLeave "ChatFrame.OnHyperlinkLeave" with the frame.
  function fake.hyperlinkEnter(chatFrame, link, text, region, left, bottom, width, height)
    eventRegistry:TriggerEvent("ChatFrame.OnHyperlinkEnter", chatFrame, link, text, region, left, bottom, width, height)
  end
  function fake.hyperlinkLeave(chatFrame)
    eventRegistry:TriggerEvent("ChatFrame.OnHyperlinkLeave", chatFrame)
  end
  -- end TASK-011 -----------------------------------------------------------
  g.EventRegistry = {
    RegisterCallback = api("EventRegistry:RegisterCallback", function(_, ...) return eventRegistry:RegisterCallback(...) end),
    RegisterCallbackWithHandle = api("EventRegistry:RegisterCallbackWithHandle", function(_, ...)
      return eventRegistry:RegisterCallbackWithHandle(...)
    end),
    UnregisterCallback = api("EventRegistry:UnregisterCallback", function(_, ...) return eventRegistry:UnregisterCallback(...) end),
    TriggerEvent = api("EventRegistry:TriggerEvent", function(_, ...) return eventRegistry:TriggerEvent(...) end),
  }

  -------------------------------------------------------------------------
  -- Menu (Blizzard_Menu, Forever 1.60.1; live 12.1.5 the same unless a line is given).
  -- Menu.ModifyMenu(tag, cb) (Menu.lua:2767-2786, live :2639-2658): a callback added
  --   after a menu with that tag was generated runs at once with it; each later
  --   generation calls cb(ownerRegion, description, description.contextData) through the
  --   registry (securecall). Returns a handle.
  -- Descriptions. CreateButton(text, cb, data) / CreateTitle(text) / CreateDivider() insert
  --   a new element at the end and return it (MenuUtil.lua:84-95, 209-214, 270); Insert
  --   first flushes the queued descriptions (Menu.lua:627-642); QueueDivider(clear) /
  --   QueueTitle(text, color, clear) / AddQueuedDescription / ClearQueuedDescriptions
  --   (Menu.lua:609-625, MenuUtil.lua:315-333); SetTag / GetTag (:588-601);
  --   EnumerateElementDescriptions (:649-671). Elements (:674-952): SetEnabled / IsEnabled
  --   (nil true, a function polled), SetData / GetData, SetResponder, SetOnEnter /
  --   SetOnLeave, AddInitializer (unique, appended; Menu.lua:443-445), SetTooltip(fn) and
  --   SetTitleAndTextTooltip(title, text) (MenuUtil.lua:295-313), Pick. e.kind is "button",
  --   "title" or "divider"; e.text is what MenuUtil.GetElementText reads (:176-178).
  -- Every function the addon hands over (a CreateButton callback, SetResponder,
  --   AddInitializer, SetOnEnter, SetOnLeave, SetTooltip, SetEnabled(fn)) goes through
  --   fake.requireWrapped, except while Blizzard's own generator runs.
  -- Menu.PopulateDescription(generator, owner, description, ...) (Menu.lua:2762-2765, live
  --   :2634-2637): generator(owner, description, ...) as Blizzard code, then SecureModifyMenu
  --   (:2751-2760): nothing more for a description without a tag, else the tag's callbacks.
  --   description.stock lists what the generator made, each element with a copy of its fields
  --   taken before the callbacks ran ({ element, fields }); description.queued what is queued.
  -- MenuUtil.CreateContextMenu(owner, generator, ...) -> root (MenuUtil.lua:151-165, live the same):
  --   a nil owner becomes GetAppropriateTopLevelParent() (:152-154); a new root description;
  --   Menu.PopulateDescription looked up through the table field at call time (:159), so a
  --   hooksecurefunc on it runs; then the menu opens, every other open menu closed first
  --   (OpenMenuInternal, Menu.lua:2596-2598): fake.contextMenus gets { owner, root }.
  -- fake.closeMenus(): MenuManagerMixin:CloseMenus (Menu.lua:2038-2042), every open context menu
  --   closed (root.closed, root.onClosed).
  -- GetAppropriateTopLevelParent() -> fake.topLevel, UIParent while that is nil: a stated model (its
  --   definition is not in the local tree; MenuUtil.lua:153 and Menu.lua:1390, 2243 call it), settable so
  --   a spec can vary the answer.
  -- fake.openMenu(tag, owner, contextData[, generator]) -> root: a menu opened as UnitPopup opens
  --   one, through MenuUtil.CreateContextMenu(owner, ...) (UnitPopupShared.lua:108-110): its
  --   generator sets the tag first, then runs generator(owner, root).
  -- fake.openUnitPopup(which, contextData[, generator]) -> root: UnitPopupManager:OpenMenu
  --   (Blizzard_UnitPopupShared/UnitPopupShared.lua:22-66, 108-145): contextData.which;
  --   the build's own code (TASK-031):
  --   - Forever and Retail 12.1.7 (Gethe live, build 71263, :33-50; Forever :33-50 is the
  --     same code): with a unit, name and surname from UnitNameUnmodified; without one,
  --     "Name-Realm" is split into name and surname only while RegionalUniqueNamesEnabled()
  --     is false, by NameUtil.SplitPlayerNameIntoParts at the first hyphen (Retail
  --     Blizzard_FrameXMLUtil/NameUtil.lua:38-41, loaded outside Camelot by
  --     Blizzard_FrameXMLUtil.toc:59; Forever Camelot/NameUtil.lua:31-33; the separator
  --     constant is C-side, "-": the "^([^-]+)" class only stops there).
  --   - Retail 12.1.5 (the `retail` profile, serverPopup; older live copy :33-46): server
  --     instead of surname, and a unit-less name is always split ("^([^-]+)-(.*)").
  --   Then tag "MENU_UNIT_" .. which and the generator (default fake.stockPopup).
  -- fake.renderMenu(element) -> frame: the Button the menu shows (MenuTemplates.lua:
  --   155-197, 305-316): fontString at LEFT, height 20, the text; then the element's
  --   initializers in order, each through securecall with (frame, element, menu)
  --   (Menu.lua:1016-1038); then SetEnabled(IsEnabled()) (ButtonFinalInitializer, :109-121).
  --   The frame has the compositor's AttachTexture / AttachFontString and refuses
  --   CreateTexture / CreateFontString (Compositor.lua:150-184, 384-390).
  -- fake.hoverMenu(element, frame): HandleOnEnter (Menu.lua:781-789), disabled or not
  --   (SetMotionScriptsWhileDisabled, MenuTemplates.lua:193). A tooltip set through
  --   SetTooltip / SetTitleAndTextTooltip shows on GameTooltip (MenuUtil.ShowTooltipEx,
  --   :98-106; GameTooltip_SetTitle / AddNormalLine, SharedTooltipTemplates.lua:128-172).
  -- fake.clickMenu(element) -> picked: OnButtonClick (MenuTemplates.lua:131-139) is Pick
  --   (Menu.lua:903-952): false for a disabled element (CanSelect, :706-720); else the
  --   responder through securecall with (data, { context, buttonName }, menu); a nil or
  --   CloseAll response closes the menu (root.closed; Menu.lua:2325-2352).
  -- TASK-040, radio menus for a DropdownButton (Gethe forever = live, byte-identical files):
  --   d:CreateRadio(text, isSelected, setSelected, data) (MenuUtil.lua:224-230, MenuTemplates.lua:
  --   384-395): a "button" element with radio = true, isSelected and responder = setSelected (both
  --   through fake.requireWrapped), inserted and returned (Menu.lua:638-642); no default response,
  --   so a pick closes the menu (Menu.lua:2325-2352). e:IsSelected() is isSelected(data), false
  --   without one (Menu.lua:694-700); IsRadio, IsSelectionIgnored (false unless set) and CanSelect
  --   (false while disabled, :706-720). The root keeps SetMinimumWidth / GetMinimumWidth (:324-335)
  --   and AddMenuResponseCallback / AddMenuChangedCallback (shared by the whole menu, :160-175,
  --   479-485); after a pick's responder each response callback runs as fn(menu, element), in the
  --   order added (ExecuteMenuReponseCallbacks, :2289-2295). A closing pick runs root.onClosed
  --   (the dropdown's onMenuClosedCallback, DropdownButton.lua:85-88).
  -- fake.newMenuRoot() -> root: MenuUtil.CreateRootMenuDescription (MenuUtil.lua:133-137).
  -- fake.openDropdown(dropdown) -> root | nil: a left press on a DropdownButton
  --   (OnMouseDown_Intrinsic, SetMenuOpen(not IsMenuOpen()), OpenMenu: DropdownButton.lua:100-131):
  --   an open menu closes (nil); a disabled one or one without a description opens nothing (nil);
  --   else the generator (when set) regenerates it and the registered root opens.
  -------------------------------------------------------------------------
  local menuRegistry, menuCallbacks = newRegistry("ModifyMenuRegistry")
  fake.menuCallbacks = menuCallbacks
  local generated = {} -- [tag] = { description, owner }
  local blizzard = 0   -- > 0 while Blizzard's own generator runs

  local function handed(where, fn)
    if blizzard == 0 then fake.requireWrapped(where, fn) end
  end

  local HIGHLIGHT, NORMAL = { 1, 1, 1 }, { 1, 0.82, 0 }   -- HIGHLIGHT_FONT_COLOR, NORMAL_FONT_COLOR
  local DISABLED = { 127 / 255, 127 / 255, 127 / 255 }     -- DISABLED_FONT_COLOR (DESIGN.md disabled-grey)

  local newElement
  local function describe(root, d)
    d.elements = {}
    function d:Insert(e)
      local queued = self.queued
      self.queued = nil
      for _, q in ipairs(queued or {}) do self.elements[#self.elements + 1] = q end
      self.elements[#self.elements + 1] = e
      return e
    end
    function d:CreateButton(text, callback, data)
      handed("description:CreateButton", callback)
      local e = newElement(root, "button", text, data)
      e.responder = callback
      return self:Insert(e)
    end
    function d:CreateRadio(text, isSelected, setSelected, data)
      handed("description:CreateRadio", isSelected)
      handed("description:CreateRadio", setSelected)
      local e = newElement(root, "button", text, data)
      e.radio, e.isSelected, e.responder = true, isSelected, setSelected
      return self:Insert(e)
    end
    function d:CreateTitle(text) return self:Insert(newElement(root, "title", text)) end
    function d:CreateDivider() return self:Insert(newElement(root, "divider")) end
    function d:AddQueuedDescription(e)
      self.queued = self.queued or {}
      self.queued[#self.queued + 1] = e
    end
    function d:ClearQueuedDescriptions() self.queued = nil end
    function d:QueueDivider(clear)
      if clear then self:ClearQueuedDescriptions() end
      self:AddQueuedDescription(newElement(root, "divider"))
    end
    function d:QueueTitle(text, _, clear)
      if clear then self:ClearQueuedDescriptions() end
      self:AddQueuedDescription(newElement(root, "title", text))
    end
    function d:EnumerateElementDescriptions() return ipairs(self.elements) end
    -- A description with elements opens them as a submenu (Menu.lua:409-415).
    function d:HasElements() return #self.elements > 0 end
    function d:CanOpenSubmenu() return self:HasElements() end
    function d:SetTag(tag, contextData) self.tag, self.contextData = tag, contextData end
    function d:GetTag() return self.tag, self.contextData end
    function d:AddInitializer(fn)
      handed("description:AddInitializer", fn)
      for _, f in ipairs(self.initializers) do
        if f == fn then return end
      end
      self.initializers[#self.initializers + 1] = fn
    end
    d.initializers = {}
    return d
  end

  newElement = function(root, kind, text, data)
    local e = describe(root, { kind = kind, text = text, data = data })
    function e:SetEnabled(v)
      if type(v) == "function" then handed("description:SetEnabled", v) end
      self.isEnabled = v
    end
    function e:IsEnabled()
      if self.isEnabled == nil then return true end
      if type(self.isEnabled) == "boolean" then return self.isEnabled end
      return self.isEnabled(self)
    end
    function e:IsSelected()
      if self.isSelected == nil then return false end
      return self.isSelected(self:GetData())
    end
    function e:IsRadio() return self.radio == true end
    function e:IsSelectionIgnored() return self.selectionIgnored == true end
    function e:CanSelect() return self:IsEnabled() end
    function e:SetData(v) self.data = v end
    function e:GetData() return self.data end
    function e:SetResponder(fn)
      handed("description:SetResponder", fn)
      self.responder = fn
    end
    function e:SetOnEnter(fn)
      handed("description:SetOnEnter", fn)
      self.onEnter = fn
    end
    function e:SetOnLeave(fn)
      handed("description:SetOnLeave", fn)
      self.onLeave = fn
    end
    function e:SetTooltip(fn)
      handed("description:SetTooltip", fn)
      self.onEnter = function(frame) fake.showTooltip(frame, fn, self) end
    end
    function e:SetTitleAndTextTooltip(title, body)
      self.onEnter = function(frame)
        fake.showTooltip(frame, function(tooltip)
          tooltip:ClearLines()
          tooltip:AddLine(title, HIGHLIGHT[1], HIGHLIGHT[2], HIGHLIGHT[3], true)
          tooltip:AddLine(body, NORMAL[1], NORMAL[2], NORMAL[3], true)
        end)
      end
    end
    function e:Pick(context, buttonName)
      assert(context, "MenuElementDescriptionProxyMixin:Pick() called without an input context.")
      if not self:IsEnabled() or self.responder == nil then return false end
      local response = securecall(self.responder, self.data, { context = context, buttonName = buttonName }, root)
      if response == nil or response == 4 then
        root.closed = true
        if root.onClosed then root.onClosed() end
      end
      for _, fn in ipairs(copy(root.responseCallbacks or {})) do fn(root, self) end
      return true, response
    end
    return e
  end

  -- MenuUtil.ShowTooltipEx: owner, the initializer, Show.
  function fake.showTooltip(frame, fn, ...)
    local tooltip = g.GameTooltip
    tooltip:SetOwner(frame, "ANCHOR_RIGHT")
    securecall(fn, tooltip, ...)
    tooltip:Show()
  end

  local FIELDS = { "kind", "text", "data", "responder", "isEnabled", "onEnter", "onLeave" }
  local function fieldsOf(e)
    local out = { initializers = copy(e.initializers) }
    for _, k in ipairs(FIELDS) do out[k] = e[k] end
    return out
  end

  local function newRoot()
    local root = { responseCallbacks = {}, changedCallbacks = {} }
    describe(root, root)
    function root:SetMinimumWidth(w) self.minimumWidth = w end
    function root:GetMinimumWidth() return self.minimumWidth end
    function root:AddMenuResponseCallback(fn) self.responseCallbacks[#self.responseCallbacks + 1] = fn end
    function root:AddMenuChangedCallback(fn) self.changedCallbacks[#self.changedCallbacks + 1] = fn end
    return root
  end
  fake.newMenuRoot = newRoot

  function fake.openDropdown(dropdown)
    if dropdown:IsMenuOpen() then
      dropdown:CloseMenu()
      return nil
    end
    if not dropdown:IsEnabled() then return nil end
    dropdown:GenerateMenu()
    local root = dropdown:GetMenuDescription()
    if not root then return nil end
    root.closed = nil
    root.onClosed = function() dropdown.menu = nil end
    dropdown.menu = root
    return root
  end

  local function populate(generator, owner, description, ...)
    blizzard = blizzard + 1
    local ok, err = pcall(generator, owner, description, ...)
    blizzard = blizzard - 1
    if not ok then error(err, 0) end
    description.stock = {}
    for i, e in ipairs(description.elements) do description.stock[i] = { e, fieldsOf(e) } end
    local tag = description.tag
    if not tag then return end
    generated[tag] = { description, owner }
    menuRegistry:TriggerEvent(tag, owner, description)
  end

  g.Menu = {
    PopulateDescription = populate,
    ModifyMenu = api("Menu.ModifyMenu", function(tag, callback)
      assert(type(tag) == "string")
      fake.requireWrapped("Menu.ModifyMenu", callback)
      local made = generated[tag]
      if made then callback(made[2], made[1], made[1].contextData) end
      return menuRegistry:RegisterCallbackWithHandle(tag, function(_, owner, description)
        callback(owner, description, description.contextData)
      end)
    end),
  }

  -- fake.topLevel: the frame it answers, UIParent while nil (a spec sets it to model a client that answers another).
  g.GetAppropriateTopLevelParent = function() return fake.topLevel or g.UIParent end
  fake.contextMenus = {}
  -- MenuManagerMixin:CloseMenus (Menu.lua:2038-2042): every open menu closes. Opening a menu runs it
  -- first (OpenMenuInternal, :2596-2598), and so does a pick whose response is nil or CloseAll
  -- (AttributeRespond, :2339-2348) (TASK-056).
  function fake.closeMenus()
    for _, m in ipairs(fake.contextMenus) do
      if not m.root.closed then
        m.root.closed = true
        if m.root.onClosed then m.root.onClosed() end
      end
    end
  end
  g.MenuUtil = {
    CreateContextMenu = function(owner, generator, ...)
      if not owner then owner = g.GetAppropriateTopLevelParent() end
      local root = newRoot()
      g.Menu.PopulateDescription(generator, owner, root, ...)
      fake.closeMenus()
      fake.contextMenus[#fake.contextMenus + 1] = { owner = owner, root = root }
      return root
    end,
  }

  function fake.openMenu(tag, owner, contextData, generator)
    return g.MenuUtil.CreateContextMenu(owner, function(o, root)
      root:SetTag(tag, contextData)
      if generator then generator(o, root) end
    end)
  end

  -- A unit menu as UnitPopup builds one: the title, entries polled for their enabled
  -- state, a queued section divider and title, and Copy Character Name last.
  function fake.stockPopup(_, root)
    root:CreateTitle()
    root:CreateButton("Whisper", function() end):SetEnabled(function() return true end)
    root:QueueDivider(true)
    root:QueueTitle("Other Options")
    root:CreateButton("Copy Character Name", function() end):SetEnabled(function() return true end)
  end

  function fake.openUnitPopup(which, contextData, generator)
    contextData = contextData or {}
    contextData.which = which
    local serverPopup = M.CLIENTS[fake.client].serverPopup
    local field = serverPopup and "server" or "surname"
    local unit = contextData.unit
    if unit then
      contextData.name, contextData[field] = g.UnitNameUnmodified(unit)
    elseif contextData.name and (serverPopup or not g.RegionalUniqueNamesEnabled()) then
      local name, second = string.match(contextData.name, "^([^-]+)-(.*)")
      if name then contextData.name, contextData[field] = name, second end
    end
    return fake.openMenu("MENU_UNIT_" .. which, contextData.ownerFrame, contextData, generator or fake.stockPopup)
  end

  function fake.renderMenu(element)
    local frame = fake.newFrame(element.kind == "button" and "Button" or "Frame", nil, g.UIParent)
    local methods = getmetatable(frame).__index
    local createTexture, createFontString = methods.CreateTexture, methods.CreateFontString
    function frame.AttachTexture(self) return createTexture(self, nil, "ARTWORK") end
    function frame.AttachFontString(self)
      local fs = createFontString(self, nil, "ARTWORK", "GameFontHighlight")
      fs:SetTextColor(HIGHLIGHT[1], HIGHLIGHT[2], HIGHLIGHT[3], 1) -- the font object's colour
      return fs
    end
    function frame.CreateTexture() error("Use of function 'CreateTexture' is disallowed (Call).", 2) end
    function frame.CreateFontString() error("Use of function 'CreateFontString' is disallowed (Call).", 2) end
    if element.kind == "button" then
      local text = frame:AttachFontString()
      text:SetPoint("LEFT")
      text:SetHeight(20)
      text:SetText(element.text)
      frame.fontString = text
    end
    for _, init in ipairs(copy(element.initializers)) do securecall(init, frame, element, element) end
    if element.kind == "button" then
      -- ButtonFinalInitializer (MenuTemplates.lua:109-121): SetEnabled, then the hierarchy's
      -- colours: a font string keeps its colour while enabled and takes DISABLED_FONT_COLOR
      -- while disabled (RecurseSetupFontString, SetHierarchyEnabled: :197-243, :245-273).
      local enabled = element:IsEnabled()
      frame:SetEnabled(enabled)
      if not enabled then
        for _, r in ipairs({ frame:GetRegions() }) do
          if r:GetObjectType() == "FontString" then r:SetTextColor(DISABLED[1], DISABLED[2], DISABLED[3], 1) end
        end
      end
    end
    return frame
  end

  function fake.hoverMenu(element, frame)
    if element.onEnter then securecall(element.onEnter, frame or fake.renderMenu(element), element) end
  end

  function fake.clickMenu(element)
    return element:Pick(2, "LeftButton")
  end

  -------------------------------------------------------------------------
  -- ChatFrameUtil (Blizzard_ChatFrameBase/Shared/ChatFrameFilters.lua). Each filter
  -- is added once; the client skips a filter when the name (or the message, the
  -- first argument) is not accessible.
  -------------------------------------------------------------------------
  local function addOnce(list, fn)
    if not indexOf(list, fn) then list[#list + 1] = fn end
  end
  local function removeFrom(list, fn)
    local i = indexOf(list, fn)
    if i then table.remove(list, i) end
  end

  local function applySenderFilter(fn, event, name, ...)
    if not secret.is(name) then return fn(event, name, ...) end
    return name
  end
  local function applyMessageFilter(fn, chatFrame, event, ...)
    if not secret.is((...)) then return fn(chatFrame, event, ...) end
  end

  g.ChatFrameUtil = {
    AddSenderNameFilter = api("ChatFrameUtil.AddSenderNameFilter", function(fn)
      fake.requireWrapped("ChatFrameUtil.AddSenderNameFilter", fn)
      addOnce(fake.senderNameFilters, fn)
    end),
    RemoveSenderNameFilter = api("ChatFrameUtil.RemoveSenderNameFilter", function(fn)
      removeFrom(fake.senderNameFilters, fn)
    end),
    ProcessSenderNameFilters = api("ChatFrameUtil.ProcessSenderNameFilters", function(event, name, ...)
      for _, fn in ipairs(copy(fake.senderNameFilters)) do
        local new = securecall(applySenderFilter, fn, event, name, ...)
        if new ~= nil then name = new end
      end
      return name
    end),
    AddMessageEventFilter = api("ChatFrameUtil.AddMessageEventFilter", function(event, fn)
      fake.requireWrapped("ChatFrameUtil.AddMessageEventFilter", fn)
      addOnce(bucket(fake.messageEventFilters, event), fn)
    end),
    RemoveMessageEventFilter = api("ChatFrameUtil.RemoveMessageEventFilter", function(event, fn)
      removeFrom(bucket(fake.messageEventFilters, event), fn)
    end),
    ProcessMessageEventFilters = api("ChatFrameUtil.ProcessMessageEventFilters", function(chatFrame, event, ...)
      local filters = fake.messageEventFilters[event]
      if not filters or #filters == 0 then return false, ... end
      local args, discard = pack(...), false
      for _, fn in ipairs(copy(filters)) do
        local results = pack(securecall(applyMessageFilter, fn, chatFrame, event, unpack(args, 1, args.n)))
        discard = results[1]
        if discard then break end
        if results[2] then args = pack(unpack(results, 2, results.n)) end
      end
      return discard, unpack(args, 1, args.n)
    end),
  }

  -------------------------------------------------------------------------
  -- TooltipDataProcessor (Blizzard_SharedXMLGame/Tooltip/TooltipDataHandler.lua):
  -- post-calls for AllTypes run first, then the data type's, each through
  -- securecallfunction, with (tooltip, tooltipData).
  -------------------------------------------------------------------------
  g.TooltipDataProcessor = {
    AllTypes = "ALL",
    AddTooltipPostCall = api("TooltipDataProcessor.AddTooltipPostCall", function(kind, fn)
      fake.requireWrapped("TooltipDataProcessor.AddTooltipPostCall", fn)
      if kind == nil then return end
      local list = bucket(fake.tooltipPostCalls, kind)
      list[#list + 1] = fn
    end),
  }

  function fake.processTooltip(kind, tooltip, data)
    for _, key in ipairs({ g.TooltipDataProcessor.AllTypes, kind }) do
      for _, fn in ipairs(copy(fake.tooltipPostCalls[key] or {})) do securecall(fn, tooltip, data) end
    end
  end

  -------------------------------------------------------------------------
  -- Units (Blizzard_APIDocumentationGenerated/UnitDocumentation.lua, Forever line / live
  -- line). fake.units[token] describes the unit a token names; any field may be a secret
  -- sentinel, handed out as it is:
  --   { guid, name, second, player, token, class, race, level, guild, lines }
  -- SecretArguments: AllowedWhenTainted takes a secret argument from the addon (tainted
  -- code) and answers with a secret; AllowedWhenUntainted raises for it.
  -- UnitGUID(unit) (:1241 / :1213, AllowedWhenUntainted): u.guid; nil for no unit.
  -- UnitTokenFromGUID(guid) (:3296 / :3186, AllowedWhenTainted): the token of the unit
  --   whose guid it is (rawequal; nil for none), or u.token when set: a secret sentinel
  --   (SecretWhenUnitIdentityRestricted) or false (the client has no token for it).
  -- UnitIsPlayer(unit) (:2271 / :2182, AllowedWhenUntainted; unit Nilable): u.player;
  --   false for an unknown or nil unit.
  -- UnitName(unit) (:2489 / :2400, AllowedWhenTainted): u.name, u.second (the surname on
  --   Forever, the realm on Retail, nil for the player's own realm); nothing for no unit.
  -- UnitIsUnit(a, b) (:2410 / :2321, AllowedWhenUntainted): both tokens name a unit with
  --   the same guid; a secret boolean when either guid is a sentinel
  --   (SecretWhenUnitComparisonRestricted).
  -- UnitClass(unit) (:911 / :900) and UnitRace(unit) (:2925 / :2836), both
  --   AllowedWhenUntainted and MayReturnNothing: u.class = { className, classFilename,
  --   classID } and u.race = { localizedRaceName, englishRaceName, raceID } unpacked;
  --   nothing when not set.
  -- UnitLevel(unit) (:2474 / :2385, AllowedWhenUntainted; Nilable false): u.level (-1:
  --   too high to show); 0 for no unit.
  -- GetGuildInfo(unit) (not in the generated docs; TabardFrame.lua:91 reads guildName,
  --   rankName, rank): u.guild = { guildName, rankName, rankIndex, realm } unpacked;
  --   nothing when not set.
  -- u.lines: the lines Blizzard puts on the unit's tooltip (GameTooltip:SetUnit, ui.lua).
  -------------------------------------------------------------------------
  fake.units = {}
  local function untainted(name, v)
    if secret.is(v) then error(name .. ": a secret argument from tainted code", 3) end
  end
  local function unitOf(name, token)
    untainted(name, token)
    return fake.units[token]
  end
  local function unpacked(t)
    if t then return unpack(t, 1, table.maxn(t)) end
  end
  g.UnitGUID = api("UnitGUID", function(token)
    local u = unitOf("UnitGUID", token)
    return u and u.guid
  end)
  g.UnitTokenFromGUID = api("UnitTokenFromGUID", function(guid)
    for token, u in pairs(fake.units) do
      if rawequal(u.guid, guid) then
        if u.token == nil then return token end
        return u.token or nil
      end
    end
    return nil
  end)
  g.UnitIsPlayer = api("UnitIsPlayer", function(token)
    local u = unitOf("UnitIsPlayer", token)
    if not u then return false end
    return u.player
  end)
  g.UnitName = api("UnitName", function(token)
    if secret.is(token) then return secret.new("string") end
    local u = fake.units[token]
    if not u then return end
    return u.name, u.second
  end)
  g.UnitIsUnit = api("UnitIsUnit", function(a, b)
    local ua, ub = unitOf("UnitIsUnit", a), unitOf("UnitIsUnit", b)
    if not ua or not ub then return false end
    if secret.is(ua.guid) or secret.is(ub.guid) then return secret.new("boolean") end
    return ua.guid == ub.guid
  end)
  g.UnitClass = api("UnitClass", function(token)
    local u = unitOf("UnitClass", token)
    return unpacked(u and u.class)
  end)
  g.UnitRace = api("UnitRace", function(token)
    local u = unitOf("UnitRace", token)
    return unpacked(u and u.race)
  end)
  g.UnitLevel = api("UnitLevel", function(token)
    local u = unitOf("UnitLevel", token)
    return u and u.level or 0
  end)
  g.GetGuildInfo = api("GetGuildInfo", function(token)
    local u = fake.units[token]
    return unpacked(u and u.guild)
  end)

  -------------------------------------------------------------------------
  -- The group (TASK-051). IsInGroup(), IsInRaid() and GetNumGroupMembers() are C globals
  -- Blizzard reads bare (LFGFrame.lua:294, Blizzard_RaidUI.lua:282, Blizzard_PVPUI.lua:740);
  -- the party's members are "party"..i (LFGFrame.lua:317-318), answered by fake.units.
  --   fake.group = { kind = "party" | "raid" | nil, units = { token, ... } }  (nil: no group);
  --   GetNumGroupMembers counts the player too, 0 out of a group.
  -- C_PartyInfo.UninviteUnit(name, reason, exactNameMatch) (PartyInfoDocumentation.lua:596-607,
  -- the same in live :605-616): what the menu's Remove from group and kick vote and /kick call
  -- (UnitPopupSharedButtonMixins.lua:620-624, 896; SlashCommands.lua:875). Here it records
  -- { name, reason, exactNameMatch } in fake.uninvited; hooksecurefunc can wrap it (ui.lua).
  -------------------------------------------------------------------------
  fake.group = nil
  fake.uninvited = {}
  -- IsInGroup(category): LE_PARTY_CATEGORY_INSTANCE (2) asks for an instance group (fake.group.instance),
  -- LE_PARTY_CATEGORY_HOME (1) or none for any group (TASK-053)
  g.LE_PARTY_CATEGORY_HOME, g.LE_PARTY_CATEGORY_INSTANCE = 1, 2
  g.IsInGroup = api("IsInGroup", function(category)
    if not (fake.group and fake.group.kind) then return false end
    if category == 2 then return fake.group.instance == true end
    return true
  end)
  g.IsInRaid = api("IsInRaid", function() return fake.group ~= nil and fake.group.kind == "raid" end)
  g.GetNumGroupMembers = api("GetNumGroupMembers", function()
    if not (fake.group and fake.group.kind) then return 0 end
    return #(fake.group.units or {}) + 1
  end)
  -- UnitInParty(unit): a party token in the group, or a member's name ("Name" or "Name-Second").
  g.UnitInParty = api("UnitInParty", function(unit)
    if not (fake.group and fake.group.kind) or type(unit) ~= "string" then return false end
    for _, token in ipairs(fake.group.units or {}) do
      local u = fake.units[token]
      if token == unit then return u ~= nil end
      if u and (unit == u.name or (u.second and unit == u.name .. "-" .. u.second)) then return true end
    end
    return false
  end)

  -------------------------------------------------------------------------
  -- Addon messages, friends and the guild (TASK-053; Forever = live).
  --   C_ChatInfo.RegisterAddonMessagePrefix(p) (ChatInfoDocumentation.lua:469-482): fake.prefixes[p] =
  --     true, 0 (success)
  --   C_ChatInfo.SendAddonMessage(prefix, text, chatType, target) (:516-533) -> Enum.SendAddonMessageResult:
  --     AddOnMessageLockdown while fake.chatLockdown (InChatMessagingLockdown, :293-301); InvalidMessage
  --     over 255 bytes; TargetRequired for a WHISPER without a target; NotInGroup for PARTY,
  --     INSTANCE_CHAT or RAID out of a group; else fake.addonResult (a value, or a function of the
  --     arguments) or Success. Only a Success is sent: { prefix, text, chatType, target } in fake.addonSent
  --   fake.receiveAddon(prefix, text, channel, sender)  fires CHAT_MSG_ADDON(prefix, text, channel,
  --     sender, target, zoneChannelID, localID, name, instanceID) for a registered prefix only
  --   C_FriendList.IsIgnored(name) and GetFriendInfo(name) (FriendListDocumentation.lua) from
  --     fake.ignored and fake.friends; C_GuildInfo.MemberExistsByName(name) (GuildInfoDocumentation.lua:
  --     236-244) from fake.guildMembers
  -------------------------------------------------------------------------
  fake.prefixes, fake.addonSent, fake.chatLockdown, fake.addonResult = {}, {}, false, nil
  fake.ignored, fake.friends, fake.guildMembers = {}, {}, {}
  local GROUP_CHATS = { PARTY = true, INSTANCE_CHAT = true, RAID = true }
  g.C_ChatInfo = g.C_ChatInfo or {}
  g.C_ChatInfo.RegisterAddonMessagePrefix = api("C_ChatInfo.RegisterAddonMessagePrefix", function(prefix)
    fake.prefixes[prefix] = true
    return 0
  end)
  g.C_ChatInfo.InChatMessagingLockdown = api("C_ChatInfo.InChatMessagingLockdown", function()
    return fake.chatLockdown == true
  end)
  g.C_ChatInfo.SendAddonMessage = api("C_ChatInfo.SendAddonMessage", function(prefix, text, chatType, target)
    local R = g.Enum.SendAddonMessageResult
    if fake.chatLockdown then return R.AddOnMessageLockdown end
    if type(text) ~= "string" or #text > 255 then return R.InvalidMessage end
    if chatType == "WHISPER" and (type(target) ~= "string" or target == "") then return R.TargetRequired end
    if GROUP_CHATS[chatType] and not (fake.group and fake.group.kind) then return R.NotInGroup end
    if chatType == "GUILD" and not fake.inGuild then return R.NotInGuild end
    local result = fake.addonResult
    if type(result) == "function" then result = result(prefix, text, chatType, target) end
    if result == nil then result = R.Success end
    if result == R.Success then fake.addonSent[#fake.addonSent + 1] = { prefix, text, chatType, target } end
    return result
  end)
  function fake.receiveAddon(prefix, text, channel, sender)
    if not fake.prefixes[prefix] then return end
    fake.fire("CHAT_MSG_ADDON", prefix, text, channel, sender, "", 0, 0, "", 0)
  end
  g.C_FriendList = g.C_FriendList or {}
  g.C_FriendList.IsIgnored = api("C_FriendList.IsIgnored", function(name) return fake.ignored[name] == true end)
  g.C_FriendList.GetFriendInfo = api("C_FriendList.GetFriendInfo", function(name)
    if fake.friends[name] then return { name = name, connected = true } end
    return nil
  end)
  -------------------------------------------------------------------------
  -- /who (1.4.0, TASK-057; FriendListDocumentation.lua, Forever = live):
  --   C_FriendList.SendWho(filter, origin, filters) (:330-342) has restrictions: outside a hardware
  --     event (fake.hardware, spec/helpers/ui.lua) the call is refused: "C_FriendList.SendWho" goes
  --     to fake.forbidden and nothing is sent; else { filter, origin } goes to fake.whoSent
  --   SetWhoToUi(whoToUi) (:395-404): fake.whoToUi (false at login). Blizzard's who lists turn it on
  --     while they show (Retail FriendsFrame.xml:1083-1094 WhoFrame; Forever WhoList.lua:249-255)
  --   GetNumWhoResults() -> n, n (:171-180); GetWhoInfo(i) -> info, nothing outside 1..n (:202-217)
  --   fake.answerWho(results)  the server answers with a list of WhoInfo tables (:685-699):
  --     fake.whoResults; with whoToUi on, WHO_LIST_UPDATE (:639-643); off, up to three results each
  --     a CHAT_MSG_SYSTEM line (fake.whoPrinted counts them) and more WHO_LIST_UPDATE (the client's
  --     rule, C side: in-game checklist PL-03, PL-04)
  -------------------------------------------------------------------------
  fake.whoToUi, fake.whoSent, fake.whoResults, fake.whoPrinted = false, {}, {}, 0
  g.C_FriendList.SendWho = api("C_FriendList.SendWho", function(filter, origin)
    if not fake.hardware then
      fake.forbidden[#fake.forbidden + 1] = "C_FriendList.SendWho"
      return
    end
    fake.whoSent[#fake.whoSent + 1] = { filter, origin }
  end)
  g.C_FriendList.SetWhoToUi = api("C_FriendList.SetWhoToUi", function(on) fake.whoToUi = on == true end)
  g.C_FriendList.GetNumWhoResults = api("C_FriendList.GetNumWhoResults", function()
    return #fake.whoResults, #fake.whoResults
  end)
  g.C_FriendList.GetWhoInfo = api("C_FriendList.GetWhoInfo", function(i)
    local info = fake.whoResults[i]
    if info then return info end
  end)
  local WHO_TO_CHAT = 3
  function fake.answerWho(results)
    fake.whoResults = results
    if not fake.whoToUi and #results <= WHO_TO_CHAT then
      for _, info in ipairs(results) do
        fake.whoPrinted = fake.whoPrinted + 1
        fake.fire("CHAT_MSG_SYSTEM", ("%s: Level %s %s %s - %s"):format(tostring(info.fullName),
          tostring(info.level), tostring(info.raceStr), tostring(info.classStr), tostring(info.area)))
      end
      return
    end
    fake.fire("WHO_LIST_UPDATE")
  end
  -- IsInGuild() (TASK-058; a global on both clients, GuildUtil): fake.inGuild. A GUILD addon message out of
  -- a guild gives NotInGuild (SendAddonMessage above).
  fake.inGuild = false
  g.IsInGuild = api("IsInGuild", function() return fake.inGuild == true end)
  -- C_GuildInfo.GuildRoster() (GuildInfoDocumentation.lua:166, Forever = live): asks the server for the roster;
  -- GUILD_ROSTER_UPDATE follows when it comes (a spec fires it). fake.rosterAsked counts the asks.
  fake.rosterAsked = 0
  g.C_GuildInfo = g.C_GuildInfo or {}
  g.C_GuildInfo.GuildRoster = api("C_GuildInfo.GuildRoster", function() fake.rosterAsked = fake.rosterAsked + 1 end)
  g.C_GuildInfo.MemberExistsByName = api("C_GuildInfo.MemberExistsByName", function(name)
    return fake.guildMembers[name] == true
  end)

  -------------------------------------------------------------------------
  -- C_EncodingUtil (TASK-058; EncodingUtilDocumentation.lua, Forever 1.60.1 = live): CBOR and Deflate's
  -- stand-in from spec/helpers/encoding.lua (real CBOR, PackBits with a checksum), Base64 not used.
  --   Enum.CompressionMethod { Deflate = 0, Zlib = 1, Gzip = 2 }, Enum.CompressionLevel { Default = 0,
  --   OptimizeForSpeed = 1, OptimizeForSize = 2 }
  -------------------------------------------------------------------------
  local encoding = require("spec.helpers.encoding")
  fake.encodingErrors, fake.decompressNil = false, false
  g.Enum.CompressionMethod = { Deflate = 0, Zlib = 1, Gzip = 2 }
  g.Enum.CompressionLevel = { Default = 0, OptimizeForSpeed = 1, OptimizeForSize = 2 }
  local function encodingCall(name, fn)
    return api("C_EncodingUtil." .. name, function(...)
      if fake.encodingErrors then error("C_EncodingUtil." .. name .. " failed", 0) end
      return fn(...)
    end)
  end
  g.C_EncodingUtil = {
    SerializeCBOR = encodingCall("SerializeCBOR", function(v) return encoding.SerializeCBOR(v) end),
    DeserializeCBOR = encodingCall("DeserializeCBOR", function(s) return encoding.DeserializeCBOR(s) end),
    CompressString = encodingCall("CompressString", function(s, method)
      if method ~= nil and method ~= 0 then error("only Deflate is faked", 0) end
      return encoding.CompressString(s)
    end),
    DecompressString = encodingCall("DecompressString", function(s, method)
      if method ~= nil and method ~= 0 then error("only Deflate is faked", 0) end
      if fake.decompressNil then
        local ok, out = pcall(encoding.DecompressString, s)
        return ok and out or nil
      end
      return encoding.DecompressString(s)
    end),
  }

  g.C_PartyInfo = g.C_PartyInfo or {}
  g.C_PartyInfo.UninviteUnit = api("C_PartyInfo.UninviteUnit", function(name, reason, exact)
    fake.uninvited[#fake.uninvited + 1] = { name, reason, exact }
  end)

  -------------------------------------------------------------------------
  -- Settings (live 12.1.5 Blizzard_Settings_Shared. Forever 1.60.1 lists the same files,
  -- ui-code-list.txt:3325-3348, and documents the same C_SettingsUtil,
  -- SettingsUtilDocumentation.lua:15-24; its Lua is not in the local copy: in-game check).
  --   RegisterCanvasLayoutCategory(frame, name) -> category, layout (Blizzard_Settings.lua:
  --     161-163, SettingsInbound.lua:94-97, 189-194): a function argument raises
  --     (SettingsInbound.lua:18-31); IDs come from a counter (Blizzard_Category.lua:3-10);
  --     layout:AddAnchorPoint(p, x, y) (SettingsLayouts.lua:61-83)
  --   RegisterAddOnCategory(category) (Blizzard_Settings.lua:133-137): listed under AddOns
  --   OpenToCategory(id) (:143-145): C_SettingsUtil.OpenSettingsPanel takes a number or nil
  --     (the C side refuses anything else), opens the panel and displays the category when
  --     it is listed (SettingsPanel.lua:280-300)
  -- fake.settings.open()   SettingsPanel:Open -> OnShow (SettingsPanel.lua:153-190):
  --                        SelectFirstCategory(force) clears the canvas on display (a Game
  --                        category comes first), then every listed canvas's OnRefresh runs
  --                        (CallRefreshOnCanvases :569-573, ForEachCanvas :530-541, xpcall:
  --                        an error goes to the handler). Nothing when already open
  -- fake.settings.select(category)  the player clicks a listed category: SelectCategory
  --                        (:799-809) clears the last canvas (ClearCurrentCategoryCanvas
  --                        :853-866: SetParent(nil), ClearAllPoints, Hide), then DisplayLayout
  --                        (:890-918): SetParent(canvas), ClearAllPoints, the anchor points
  --                        or SetAllPoints(canvas), Show, then OnRefresh (securecallfunction)
  -- fake.settings.close()  HideUIPanel(SettingsPanel): the canvas on display stays shown
  -- fake.settings.panel, .canvas, .current  SettingsPanel, its Container.SettingsCanvas and
  --                        the category on display (nil when none)
  -- strict_safe: a canvas frame's OnRefresh, OnCommit and OnDefault (SettingsPanel.lua:1-11,
  -- 555-567) must be Guard wrappers, at registration and whenever the panel calls one.
  -------------------------------------------------------------------------
  local CANVAS_SCRIPTS = { "OnRefresh", "OnCommit", "OnDefault" }
  local settings = fake.settings
  settings.panel = fake.newFrame("Frame", nil, g.UIParent)
  settings.panel.shown = false
  settings.canvas = fake.newFrame("Frame", nil, settings.panel)
  -- TASK-020: SettingsPanel 920 x 724 at CENTER; the canvas is its Container: from
  -- CategoryList's TOPRIGHT +16 (233, -76) to RIGHT -22 and 47 from the bottom, 665 x 601
  -- (live Blizzard_SettingsPanel.xml:4-73)
  settings.panel:SetSize(920, 724)
  settings.panel:SetPoint("CENTER")
  settings.panel:SetFrameStrata("HIGH") -- Blizzard_SettingsPanel.xml:4 (Forever and live; TASK-038)
  -- 1.1.0 (the tour's last step): the global SettingsPanel, and HideUIPanel, which closes it as
  -- settings.close() does and any other frame as fake.hideUIPanel (refused in combat)
  g.SettingsPanel = settings.panel
  g.HideUIPanel = function(frame)
    if rawequal(frame, settings.panel) then
      if g.InCombatLockdown() then fake.blocked = (fake.blocked or 0) + 1; return end
      return settings.close()
    end
    return fake.hideUIPanel(frame)
  end
  settings.canvas:SetPoint("TOPLEFT", 233, -76)
  settings.canvas:SetPoint("BOTTOMRIGHT", -22, 47)

  local function checkCanvas(frame)
    for _, script in ipairs(CANVAS_SCRIPTS) do
      fake.requireWrapped("Settings canvas " .. script, frame[script])
    end
  end
  local function refreshCanvas(frame, call)
    checkCanvas(frame)
    if frame.OnRefresh then call(frame.OnRefresh, frame) end
  end
  local function clearCanvas()
    local cat = settings.current
    settings.current = nil
    if not cat then return end
    cat.frame:SetParent(nil)
    cat.frame:ClearAllPoints()
    cat.frame:Hide()
  end

  function settings.open()
    if settings.panel:IsShown() then return end
    settings.panel:Show()
    clearCanvas()
    for _, cat in ipairs(copy(settings.added)) do
      refreshCanvas(cat.frame, securecall)
    end
  end
  function settings.select(cat)
    assert(settings.panel:IsShown(), "fake.settings.select: the settings panel is closed")
    assert(indexOf(settings.added, cat), "fake.settings.select: not a listed category")
    clearCanvas()
    settings.current = cat
    local frame = cat.frame
    frame:SetParent(settings.canvas)
    frame:ClearAllPoints()
    if #cat.layout.anchors > 0 then
      for _, a in ipairs(cat.layout.anchors) do frame:SetPoint(a.p, a.x, a.y) end
    else
      frame:SetAllPoints(settings.canvas)
    end
    frame:Show()
    refreshCanvas(frame, securecall)
  end
  function settings.close() settings.panel:Hide() end

  local function noFunctions(...)
    for i = 1, select("#", ...) do
      if type((select(i, ...))) == "function" then error("Function values are not allowed for settings APIs", 3) end
    end
  end

  local nextCategory = 0
  g.Settings = {
    RegisterCanvasLayoutCategory = api("Settings.RegisterCanvasLayoutCategory", function(frame, name)
      noFunctions(frame, name)
      if type(frame) == "table" then checkCanvas(frame) end
      nextCategory = nextCategory + 1
      local cat = { frame = frame, name = name, ID = nextCategory }
      function cat:GetID() return self.ID end
      function cat:GetName() return self.name end
      local layout = { frame = frame, anchors = {} }
      function layout:GetFrame() return self.frame end
      function layout:AddAnchorPoint(p, x, y) self.anchors[#self.anchors + 1] = { p = p, x = x, y = y } end
      function layout:GetAnchorPoints() return self.anchors end
      cat.layout = layout
      settings.categories[#settings.categories + 1] = cat
      return cat, layout
    end),
    RegisterAddOnCategory = api("Settings.RegisterAddOnCategory", function(cat)
      settings.added[#settings.added + 1] = cat
    end),
    OpenToCategory = api("Settings.OpenToCategory", function(id)
      if id ~= nil and type(id) ~= "number" then
        error("bad argument #1 to 'OpenSettingsPanel' (number expected, got " .. type(id) .. ")", 2)
      end
      settings.open()
      for _, cat in ipairs(settings.added) do
        if cat.ID == id then
          settings.opened[#settings.opened + 1] = cat
          settings.select(cat)
          return
        end
      end
    end),
  }

  -------------------------------------------------------------------------
  -- StaticPopup (Forever Blizzard_StaticPopup/StaticPopup.lua and
  -- Blizzard_StaticPopup_Game/GameDialog.lua, 1.60.1; live 12.1.5 the same). Assignments
  -- go through __newindex so strict_safe sees every handler; StaticPopup_Show re-checks
  -- handlers set later. Each shown popup is { which, text1, text2, data, text, button1,
  -- button2, hideOnEscape, shown } in fake.popups (the dialog frame StaticPopup_Show
  -- returns):
  --   StaticPopup_Show(which, text1, text2, data) raises for an undefined dialog
  --     (StaticPopup.lua:309-313); while fake.dead, a dialog without whileDead is refused:
  --     its OnCancel(nil, data) runs and nil is returned (GameDialog.lua:907-912,
  --     StaticPopup.lua:330-337); a shown popup of the same which is replaced: hidden, then
  --     its OnCancel(popup, data, "override") (:293-307, :379-388); text is text1 when
  --     dialog.text is "", else dialog.text formatted with text1, text2 (GameDialog.lua:120-129).
  --   fake.clickPopup(popup, index)  StaticPopup_OnClick (:695-759): button 1 runs
  --     OnAccept(popup, data, data2), button 2 OnCancel(popup, data, "clicked"), button 3
  --     OnAlt(popup, data, "clicked") (hiding unless noCloseOnAlt); a true result keeps the popup
  --     open. With selectCallbackByIndex (:705-725) button 1 runs OnAccept or OnButton1, 2 OnCancel
  --     or OnButton2, 3 OnButton3, each (popup, data, "clicked"), and a falsy result hides it (no
  --     function: nothing happens). GameDialog lays the buttons out left to right by index
  --     (GameDialog.lua:554-562). Through securecallfunction, as the button's script, and a
  --     hardware event (TASK-057).
  --   Esc (StaticPopup_CallEscapeHandler :793-799) runs OnEscape when the dialog has one, else
  --     OnCancel unless noCancelOnEscape.
  --   fake.escapePopups() -> closed  StaticPopup_EscapePressed (:846-863): each shown
  --     hideOnEscape popup, newest first, runs OnCancel(popup, data, "clicked") (unless
  --     noCancelOnEscape) and hides (:793-799). The client walks its shown dialog frames
  --     with ipairs_reverse, sorted by frame ID; the fake takes show order for frame order
  --     (the client fills its four frames in order: no gaps modelled)
  --   fake.dead                       the player is dead or a ghost (UnitIsDeadOrGhost)
  -------------------------------------------------------------------------
  local function checkDialog(which, dialog)
    if type(dialog) ~= "table" then return end
    for _, script in ipairs(POPUP_SCRIPTS) do
      fake.requireWrapped("StaticPopupDialogs." .. tostring(which) .. "." .. script, dialog[script])
    end
  end
  g.StaticPopupDialogs, fake.popupDialogs = checked(checkDialog)
  fake.dead = false

  local function cancelAndHide(popup, reason)
    popup.shown = false
    local dialog = fake.popupDialogs[popup.which]
    if dialog and dialog.OnCancel then dialog.OnCancel(popup, popup.data, reason) end
  end

  g.StaticPopup_Show = api("StaticPopup_Show", function(which, text1, text2, data)
    local dialog = fake.popupDialogs[which]
    if dialog == nil then error("Dialog " .. tostring(which) .. " does not exist.", 2) end
    checkDialog(which, dialog)
    if fake.dead and not dialog.whileDead then
      if dialog.OnCancel then dialog.OnCancel(nil, data) end
      return nil
    end
    for _, shown in ipairs(fake.popups) do
      if shown.shown and shown.which == which then cancelAndHide(shown, "override") end
    end
    local popup = {
      which = which, text1 = text1, text2 = text2, data = data, shown = true,
      text = dialog.text == "" and text1 or dialog.text:format(text1, text2), button1 = dialog.button1,
      button2 = dialog.button2, button3 = dialog.button3, hideOnEscape = dialog.hideOnEscape,
    }
    -- TASK-053: a dialog with hasEditBox has an edit box (GameDialog.lua:574-576 GetEditBox, :243);
    -- fake.typePopup(popup, s) types s into it
    if dialog.hasEditBox then
      local box = { text = "" }
      function box:GetText() return self.text end
      function box:SetText(t) self.text = t end
      function box:GetParent() return popup end
      popup.EditBox = box
      function popup:GetEditBox() return self.EditBox end
    end
    -- dialog:Hide() (StaticPopup_OnHide: the dialog's OnHide, no OnCancel)
    function popup:Hide()
      if not self.shown then return end
      self.shown = false
      local d = fake.popupDialogs[self.which]
      if d and d.OnHide then d.OnHide(self, self.data) end
    end
    function popup:IsShown() return self.shown end
    fake.popups[#fake.popups + 1] = popup
    return popup
  end)

  -- The shown popups, oldest first.
  function fake.shownPopups()
    local out = {}
    for _, p in ipairs(fake.popups) do
      if p.shown then out[#out + 1] = p end
    end
    return out
  end

  local BY_INDEX = { { "OnAccept", "OnButton1" }, { "OnCancel", "OnButton2" }, { "OnButton3" } }
  local function onClick(popup, index)
    if not popup.shown then return end
    local dialog = fake.popupDialogs[popup.which]
    if not dialog then return end
    if dialog.selectCallbackByIndex then
      local names = BY_INDEX[index] or {}
      local fn = dialog[names[1] or ""] or dialog[names[2] or ""]
      if fn and not fn(popup, popup.data, "clicked") then popup:Hide() end
      return
    end
    local hide = true
    if index == 1 then
      if dialog.OnAccept then hide = not dialog.OnAccept(popup, popup.data, popup.data2) end
    elseif index == 3 then
      if dialog.OnAlt then dialog.OnAlt(popup, popup.data, "clicked") end
      hide = not dialog.noCloseOnAlt
    elseif dialog.OnCancel then
      hide = not dialog.OnCancel(popup, popup.data, "clicked")
    end
    if hide then popup.shown = false end
  end
  function fake.clickPopup(popup, index) fake.withHardware(securecall, onClick, popup, index) end
  function fake.typePopup(popup, text)
    assert(popup.EditBox, "fake.typePopup: the popup has no edit box")
    popup.EditBox:SetText(text)
  end
  -- Enter in the edit box: StaticPopupEditBoxMixin:OnEnterPressed (SharedTemplates.lua:44-56):
  -- the dialog's EditBoxOnEnterPressed(editBox, data), as the edit box's script.
  function fake.enterPopup(popup)
    assert(popup.EditBox, "fake.enterPopup: the popup has no edit box")
    local d = fake.popupDialogs[popup.which]
    if popup.shown and d and d.EditBoxOnEnterPressed then
      fake.withHardware(securecall, d.EditBoxOnEnterPressed, popup.EditBox, popup.data)
    end
  end
  -- StaticPopup_Hide(which, data) (StaticPopup.lua:450-462): each shown popup of which (and data,
  -- when given), newest first, hides.
  g.StaticPopup_Hide = api("StaticPopup_Hide", function(which, data)
    for i = #fake.popups, 1, -1 do
      local p = fake.popups[i]
      if p.shown and p.which == which and (data == nil or data == p.data) then p:Hide() end
    end
  end)

  -- The whole handler runs through securecallfunction (Blizzard_GameMenuEsc.lua:99-107):
  -- an OnCancel that throws stops it there and closes nothing more.
  local function escapePressed()
    local closed = false
    for i = #fake.popups, 1, -1 do
      local popup = fake.popups[i]
      if popup.shown and popup.hideOnEscape then
        local dialog = fake.popupDialogs[popup.which]
        if dialog and dialog.OnEscape then
          dialog.OnEscape(popup, popup.data, "clicked")
        elseif dialog and dialog.OnCancel and not dialog.noCancelOnEscape then
          dialog.OnCancel(popup, popup.data, "clicked")
        end
        popup.shown = false
        closed = true
      end
    end
    return closed
  end
  function fake.escapePopups() return fake.withHardware(securecall, escapePressed) == true end

  -------------------------------------------------------------------------
  -- Slash commands (Blizzard_ChatFrameBase/Shared, Forever 1.60.1; live 12.1.5 has the
  -- same code, its lines in brackets):
  --   SlashCommandsRegistry.lua:16-17: SlashCmdList and hash_SlashCmdList are globals.
  --   ChatFrameSetup.lua:3-11: SlashCmdList's metatable has a proxy table as __index;
  --     an addon's assignment lands in the list itself.
  --   ChatFrameUtil.lua:809-834 [794-818] ImportAllListsToHash: for each list entry
  --     k, v, every global SLASH_<k>1, SLASH_<k>2, ... up to the first nil is upper-cased
  --     and hash_SlashCmdList[tag] = v; v moves to the proxy (SlashCmdList[k] still reads
  --     it) and the list is wiped. A SLASH_ global set after its entry was imported is
  --     not seen until the entry is assigned again; nil assigned after the import
  --     unregisters nothing.
  --   ChatFrameEditBox.lua:218-293 [208-283] ParseText(1), run on Enter in a chat edit
  --     box (:425-456) and for a macro line (MacroExecutionManager.lua:13-27): the
  --     command is the text up to the first whitespace, upper-cased; msg is the rest
  --     after one character, without its leading whitespace; the lists are imported;
  --     then hash_SlashCmdList[command](strtrim(msg), editBox) is called directly, not
  --     through securecall, so an error goes up the edit box's OnEnterPressed to the
  --     error handler. An unknown command shows the client's help text
  --     (ChatFrameUtil.DisplayHelpTextSimple). strtrim trims " \t\r\n" (C side,
  --     warcraft.wiki.gg API strtrim).
  -- Not modelled: the secure commands checked first (/cast, /use, ...: hash_SecureCmdList),
  -- chat-type commands (/s, /1, ...: ChatTypeInfo) and emotes.
  -------------------------------------------------------------------------
  local pendingSlash, importedSlash, slashHash = {}, {}, {}
  fake.slashCmds, fake.slashImported, fake.slashHash, fake.slashHelp = pendingSlash, importedSlash, slashHash, 0
  g.SlashCmdList = setmetatable({}, {
    __index = function(_, k)
      local v = pendingSlash[k]
      if v ~= nil then return v end
      return importedSlash[k]
    end,
    __newindex = function(_, k, fn)
      fake.requireWrapped("SlashCmdList." .. tostring(k), fn)
      pendingSlash[k] = fn
    end,
  })
  g.hash_SlashCmdList = slashHash

  local function importSlashCommands()
    local keys = {}
    for k in pairs(pendingSlash) do keys[#keys + 1] = k end
    for _, k in ipairs(keys) do
      local v, i = pendingSlash[k], 1
      local tag = fake.global("SLASH_" .. k .. i)
      while tag do
        slashHash[string.upper(tag)] = v
        i = i + 1
        tag = fake.global("SLASH_" .. k .. i)
      end
      importedSlash[k] = v
    end
    for _, k in ipairs(keys) do pendingSlash[k] = nil end
  end
  g.ChatFrameUtil.ImportAllListsToHash = api("ChatFrameUtil.ImportAllListsToHash", importSlashCommands)

  local editBox = {} -- the chat edit box, the handler's second argument (opaque here)
  fake.chatEditBox = editBox
  local function strtrim(s)
    return (s:gsub("^[ \t\r\n]+", ""):gsub("[ \t\r\n]+$", ""))
  end

  -- fake.slashCommand(text) -> ran: the player sends text from the chat edit box.
  -- true when a registered handler was called (its error, if any, went to the error
  -- handler); false for text that is no command and for an unknown command
  -- (fake.slashHelp counts the client's help text).
  function fake.slashCommand(text)
    local ran = false
    local ok, err = pcall(function()
      if text == "" or text:sub(1, 1) ~= "/" then return end
      local command = text:match("^(/[^%s]+)") or ""
      local msg = ""
      if command ~= text then
        msg = text:sub(#command + 2)
        msg = msg:match("^%s*(.*)$") or msg
      end
      command = command:upper()
      importSlashCommands()
      local handler = slashHash[command]
      if handler == nil then
        fake.slashHelp = fake.slashHelp + 1
        return
      end
      ran = true
      handler(strtrim(msg), editBox)
    end)
    if not ok then fake.reportError(err) end
    return ran
  end

  -------------------------------------------------------------------------
  -- The client (M.CLIENTS[client]). Project constants: Blizzard_ProjectConstants/
  -- ProjectConstants.lua:1-2 on every client; Forever also loads Camelot/
  -- ProjectConstants.lua:1-2 (WOW_PROJECT_CAMELOT = 18, made WOW_PROJECT_ID); Retail's
  -- WOW_PROJECT_ID comes from the client itself. Name APIs:
  --   GetNormalizedRealmName (PlayerScriptDocumentation.lua:651, live :540): fake.realm
  --     without spaces, hyphens and periods, nil before PLAYER_LOGIN (fake.loggedIn).
  --     Both are C-side behaviour, not in the UI source (research; in-game checklist).
  --     A function in fake.realm is called instead (a spec makes it throw or return a
  --     secret); any other non-string is returned as it is.
  --   RegionalUniqueNamesEnabled (UnitDocumentation.lua:536, Forever and the 12.1.7 PTR;
  --     absent on live 12.1.5): fake.regionalNames, or the result of calling it.
  -- RAID_CLASS_COLORS (Blizzard_SharedXML/ClassColors.lua:1) and
  -- LOCALIZED_CLASS_NAMES_MALE (Blizzard_FrameXMLBase/Constants.lua:37): globals on every
  -- client, spec/helpers/classes.lua's tables, fresh per load (C-side colours and names;
  -- Forever's nine classes).
  -------------------------------------------------------------------------
  client = client or "forever"
  local profile = M.CLIENTS[client]
  if not profile then error("unknown client " .. tostring(client), 3) end
  fake.client, fake.realm, fake.regionalNames, fake.loggedIn = client, "Argent Dawn", true, false
  g.WOW_PROJECT_MAINLINE, g.WOW_PROJECT_CLASSIC = 1, 2
  g.WOW_PROJECT_CAMELOT = profile.camelot and 18 or nil
  g.WOW_PROJECT_ID = profile.project
  if profile.build then g.GetBuildInfo = function() return unpack(profile.build) end end
  g.GetNormalizedRealmName = api("GetNormalizedRealmName", function()
    if not fake.loggedIn then return nil end
    local realm = fake.realm
    if type(realm) == "function" then return realm() end
    if type(realm) ~= "string" then return realm end
    return (realm:gsub("[%s%-%.]", ""))
  end)
  g.RAID_CLASS_COLORS = classes.raidClassColors()
  g.LOCALIZED_CLASS_NAMES_MALE = classes.localizedNames()
  if profile.regionalNames then
    g.RegionalUniqueNamesEnabled = api("RegionalUniqueNamesEnabled", function()
      local v = fake.regionalNames
      if type(v) == "function" then return v() end
      return v
    end)
  end

  -------------------------------------------------------------------------
  -- TASK-008 (menu entry): the logged-in character, UnitNameUnmodified and the unit
  -- restrictions, on top of the Units block above (same UnitDocumentation.lua lines).
  -- fake.units.player is the logged-in character: Arthas, with the surname Menethil on
  --   Forever and no realm on Retail (UnitName's second result is nil for the player's
  --   own realm).
  -- UnitNameUnmodified(unit) (:2523 / :2434, AllowedWhenUntainted): u.name, u.second;
  --   nothing for no unit. UnitPopup reads the menu's name from it (UnitPopupShared.lua:37).
  -- Restriction flags on a unit (each makes the APIs carrying that attribute answer
  --   secretly, a nil result staying nil):
  --   u.identityRestricted  SecretWhenUnitIdentityRestricted: UnitNameUnmodified,
  --                         UnitClass, UnitRace (UnitName stays readable)
  --   u.nameRestricted      SecretWhenUnitNameIdentityRestricted: UnitName
  --   (SecretWhenUnitComparisonRestricted is the Units block's secret guid.)
  -------------------------------------------------------------------------
  local function hide(on, ...)
    if not on then return ... end
    local out = pack(...)
    for i = 1, out.n do
      if out[i] ~= nil and not secret.is(out[i]) then out[i] = secret.new(type(out[i])) end
    end
    return unpack(out, 1, out.n)
  end
  local function secretWhen(apiName, flag)
    local answer = g[apiName]
    g[apiName] = function(token, ...)
      local u = not secret.is(token) and fake.units[token]
      return hide(u and u[flag], answer(token, ...))
    end
  end
  secretWhen("UnitName", "nameRestricted")
  secretWhen("UnitClass", "identityRestricted")
  secretWhen("UnitRace", "identityRestricted")
  g.UnitNameUnmodified = api("UnitNameUnmodified", function(token)
    local u = unitOf("UnitNameUnmodified", token)
    if not u then return end
    return hide(u.identityRestricted, u.name, u.second)
  end)
  fake.units.player = { guid = "Player-1-00000000", name = "Arthas", second = profile.camelot and "Menethil" or nil,
    player = true }
  -- end TASK-008 -----------------------------------------------------------
end

return M
