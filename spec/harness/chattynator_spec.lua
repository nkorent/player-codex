-- The C_AddOns and Chattynator fakes (TASK-017, DR-010): each part behaves as the client
-- and Chattynator 241 do (spec/helpers/chattynator.lua cites the files). No Player Codex
-- file is loaded.
local chattynator = require("spec.helpers.chattynator")
local secret = require("spec.helpers.secret")
local ui = require("spec.helpers.ui")

local function pack(...) return { n = select("#", ...), ... } end

describe("the Chattynator fake", function()
  local env, fake, c
  before_each(function()
    local _
    _, env, fake = ui.load({ files = {}, strict_safe = false })
    c = chattynator.install(fake, env)
  end)

  it("hands out an anchorless hyperlink frame under UIParent through its API", function() -- HF1
    assert.equals(c.handler, env.Chattynator.API.GetHyperlinkHandler())
    assert.equals(env.UIParent, c.handler:GetParent())
    assert.equals(0, c.handler:GetNumPoints())
  end)

  it("puts a line's font string in a message area inside a window under the handler", function() -- HF2
    assert.equals(c.messages, c.line:GetParent())
    assert.equals(c.handler, c.window:GetParent())
    assert.equals(c.window, c.messages:GetParent():GetParent())
    assert.is_true(c.messages:GetNumPoints() > 0)
  end)

  it("keeps ChatFrameTemplate's hover scripts until Chattynator initializes", function() -- HF3
    local seen = {}
    env.EventRegistry:RegisterCallback("ChatFrame.OnHyperlinkEnter", function(_, ...)
      seen[#seen + 1] = pack(...)
    end, seen)
    local left = {}
    env.EventRegistry:RegisterCallback("ChatFrame.OnHyperlinkLeave", function(_, ...)
      left[#left + 1] = pack(...)
    end, left)
    c.hover("player:Bob:1:SAY", "t")
    assert.equals(1, #seen)
    assert.equals(c.handler, seen[1][1])
    assert.equals("player:Bob:1:SAY", seen[1][2])
    assert.equals("t", seen[1][3])
    assert.equals(c.line, seen[1][4])
    assert.equals(0, #left)
    c.leave()
    assert.equals(1, #left)
    assert.equals(c.handler, left[1][1])
    assert.equals(1, left[1].n)
    assert.is_false(c.initialized)
  end)

  it("replaces a hook made before its ADDON_LOADED (SetScript)", function() -- HF4
    local n = 0
    c.handler:HookScript("OnHyperlinkEnter", function() n = n + 1 end)
    c.load()
    assert.is_true(c.initialized)
    assert.is_true(fake.addons.Chattynator)
    c.hover("player:Bob:1:SAY")
    assert.equals(0, n)
  end)

  it("runs a hook made after load after its own script, with the client's arguments", function() -- HF5
    c.load()
    local got
    c.handler:HookScript("OnHyperlinkEnter", function(...) got = pack(...) end)
    c.hover("item:19019:0:0:0", "t")
    assert.equals(env.UIParent, fake.tooltip.owner)
    assert.equals("ANCHOR_CURSOR_RIGHT", fake.tooltip.anchor)
    assert.equals("item:19019:0:0:0", fake.tooltip.link)
    assert.same({ n = 8, c.handler, "item:19019:0:0:0", "t", c.line, 0, 0, 40, 12 }, got)
  end)

  it("after load shows its own tooltip for an item link, none for a player link, and hides it on leave", function() -- HF6
    c.load()
    c.hover("player:Bob:1:SAY")
    assert.is_false(fake.tooltip.shown)
    c.hover("item:19019:0:0:0")
    assert.is_true(fake.tooltip.shown)
    c.leave()
    assert.is_false(fake.tooltip.shown)
  end)

  it("records modifiers and filters in order, and can come without an API", function() -- HF7
    env.Chattynator.API.AddModifier(print)
    env.Chattynator.API.AddFilter(print, 1, 1)
    assert.same({ { "AddModifier", print }, { "AddFilter", print, 1, 1 } }, c.modifiers)
    chattynator.install(fake, env, { api = false })
    assert.is_table(env.Chattynator)
    assert.is_nil(env.Chattynator.API)
  end)
end)

describe("the C_AddOns fake", function()
  it("reports fake.addons through both returns, records the call and refuses nil or a secret", function() -- HF8
    local _, env, fake = ui.load({ files = {}, strict_safe = false })
    assert.same({ false, false }, { env.C_AddOns.IsAddOnLoaded("Chattynator") })
    fake.addons.Chattynator = true
    assert.same({ true, true }, { env.C_AddOns.IsAddOnLoaded("Chattynator") })
    assert.same({ "C_AddOns.IsAddOnLoaded", "Chattynator" }, fake.apiCalls[#fake.apiCalls])
    assert.has_error(function() env.C_AddOns.IsAddOnLoaded() end)
    assert.has_error(function() env.C_AddOns.IsAddOnLoaded(secret.new("string")) end)
  end)
end)
