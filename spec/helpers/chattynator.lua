-- A fake of the parts of Chattynator the adapter touches. Facts only, read from the
-- CurseForge release 241 (2026-11-22, TOC 120100, 120105, 16001, ...); release 235 and
-- tag 226 have the same lines. Each part cites the file of release 241 it models.
--   chattynator.install(fake, env, opts) -> c   what Chattynator's files make:
--     c.handler   ChattynatorHyperlinkHandler, under UIParent, no anchors and no size
--                 (Core/HyperlinkHandler.xml:3-19; a ScrollingMessageFrame inheriting
--                 ChatFrameTemplate there, a Frame here with the same script and parent
--                 API). Until Chattynator initializes it keeps ChatFrameTemplate's hover
--                 scripts (ChatFrame.xml:17-18, ChatFrame.lua:27-33)
--     c.window, c.messages, c.line  a window from the pool parented to the handler
--                 (Core/Initialize.lua:164), its message area inside a wrapper
--                 (Display/Main.lua:30-32) and one font string of the message area's pool
--                 (Display/ScrollingMessages.lua:22)
--     Chattynator.API  GetHyperlinkHandler (API/Main.lua:4-10); AddModifier,
--                 RemoveModifier and AddFilter record into c.modifiers (:18, :35, :66)
--     its event frame: at ADDON_LOADED("Chattynator") it assigns the handler's hover
--                 scripts, replacing whatever was there (Core/Initialize.lua:142-153,
--                 245-250)
--     opts.api = false: a global without API (opts.global = false too: no global);
--     opts.handler = fn: GetHyperlinkHandler calls fn
--   c.load()   fake.addons.Chattynator, then ADDON_LOADED("Chattynator")
--   c.hover(link, text) / c.leave()  the client hands the line's hyperlink event up to the
--     handler (Display/Main.lua:8, 31; Display/ScrollingMessages.lua:8;
--     SimpleFrameAPIDocumentation.lua:1329) with ChatFrame.lua:27's arguments: link, text,
--     region = the font string, bounds
--   c.initialized  true once Chattynator's ADDON_LOADED handler ran
-- Chattynator's scripts are its own, not Player Codex's: they go straight into w.scripts,
-- as a template's do, so strict_safe judges only the addon's handlers.
local addon = require("spec.helpers.addon")

local M = {}

-- Core/Initialize.lua:95-140: the link types Chattynator shows a tooltip for (player is
-- not one of them: false there).
M.TOOLTIP_LINKS = { achievement = true, conduit = true, currency = true, dungeonScore = true, instancelock = true, item = true, keystone = true, mawpower = true, quest = true, spell = true, talent = true, unit = true }

function M.install(fake, env, opts)
  opts = opts or {}
  local c = { modifiers = {}, initialized = false }
  local tip = env.GameTooltip

  local handler = fake.newFrame("Frame", nil, env.UIParent)
  -- Inherited from ChatFrameTemplate until Chattynator initializes.
  handler.scripts.OnHyperlinkEnter = function(self, link, text, region, l, b, w, h)
    env.EventRegistry:TriggerEvent("ChatFrame.OnHyperlinkEnter", self, link, text, region, l, b, w, h)
  end
  handler.scripts.OnHyperlinkLeave = function(self)
    env.EventRegistry:TriggerEvent("ChatFrame.OnHyperlinkLeave", self)
  end
  c.handler = handler

  c.window = fake.newFrame("Frame", nil, handler)
  local wrapper = fake.newFrame("Frame", nil, c.window)
  c.messages = fake.newFrame("Frame", nil, wrapper)
  c.messages:SetPoint("TOPLEFT")
  c.messages:SetPoint("BOTTOMRIGHT", -5, 0)
  c.line = c.messages:CreateFontString(nil, "BACKGROUND")

  local function record(name)
    return function(...) c.modifiers[#c.modifiers + 1] = { name, ... } end
  end
  if opts.api ~= false then
    local get = opts.handler or function() return handler end
    -- Another addon's global: set as the client sets it, not logged as Player Codex's.
    addon.assign(env, "Chattynator", { API = {
      GetHyperlinkHandler = function(...) return get(...) end,
      AddModifier = record("AddModifier"),
      RemoveModifier = record("RemoveModifier"),
      AddFilter = record("AddFilter"),
    } })
  elseif opts.global ~= false then
    addon.assign(env, "Chattynator", {})
  end

  local function initialize()
    c.initialized = true
    handler.scripts.OnHyperlinkEnter = function(_, hyperlink)
      local kind = hyperlink:match("^(.-):")
      if M.TOOLTIP_LINKS[kind] then
        tip:SetOwner(handler:GetParent(), "ANCHOR_CURSOR_RIGHT")
        tip:SetHyperlink(hyperlink)
        tip:Show()
      end
    end
    handler.scripts.OnHyperlinkLeave = function() tip:Hide() end
  end
  local events = fake.newFrame("Frame")
  events:RegisterEvent("ADDON_LOADED")
  events.scripts.OnEvent = function(_, event, name)
    if event == "ADDON_LOADED" and name == "Chattynator" then initialize() end
  end

  function c.load()
    fake.addons.Chattynator = true
    fake.fire("ADDON_LOADED", "Chattynator", false)
  end
  function c.hover(link, text)
    local fn = handler.scripts.OnHyperlinkEnter
    if fn then return fn(handler, link, text or "|Hx|h[x]|h", c.line, 0, 0, 40, 12) end
  end
  function c.leave()
    local fn = handler.scripts.OnHyperlinkLeave
    if fn then return fn(handler) end
  end
  return c
end

return M
