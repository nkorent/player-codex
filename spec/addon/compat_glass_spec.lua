-- Glass (TASK-017; COMPAT-007, DR-006): no adapter. Glass shows Blizzard's finished chat
-- lines (Modules/MessageRouter.lua:136-180 in Glass 2.2.0), so ChatDecor's sender filter
-- already put the icon in; its hover runs through a private store with no public hook
-- (Components/MessageLine.lua:11-27, Modules/Hyperlinks.lua:58-84). These specs keep it so,
-- and check that the limit is documented.
local addon = require("spec.helpers.addon")
local rules = require("spec.helpers.static_rules")
local ui = require("spec.helpers.ui")

local ICON = "|TInterface\\AddOns\\PlayerCodex\\Media\\Status-Positive:0|t"

local function read(path)
  local fh = assert(io.open(path, "r"))
  local s = fh:read("*a")
  fh:close()
  return s
end

describe("Glass", function()
  it("has no adapter: no TOC entry and no addon code names it", function() -- GS1
    for _, file in ipairs(ui.FILES) do
      local path = "PlayerCodex/" .. file
      assert.is_nil(file:lower():find("glass", 1, true), file)
      assert.is_nil(rules.lex(read(path)):lower():find("glass", 1, true), path)
      for _, name in ipairs(rules.globalReads(path)) do
        assert.is_nil(name:lower():find("glass", 1, true), path .. " reads " .. name)
      end
    end
  end)

  it("with Glass loaded, ChatDecor's sender filter is the one icon path and nothing touches Glass", function() -- GS2
    local touched = {}
    local glass = setmetatable({}, {
      __index = function(_, k) touched[#touched + 1] = tostring(k) end,
      __newindex = function(_, k) touched[#touched + 1] = tostring(k) end,
    })
    local ns, env, fake = ui.load({ login = false, db = { version = 1, client = "forever", notes = {
      ["thrall doomhammer"] = { name = "Thrall Doomhammer", status = "positive", comment = "", created = 1,
        updated = 1, source = "codex" } } } })
    addon.assign(env, "Glass", glass)
    fake.addons.Glass = true
    fake.fire("ADDON_LOADED", "Glass", false)
    local register = ui.spy(ns.ChatHover, "RegisterSource")
    fake.fire("ADDON_LOADED", "PlayerCodex", false)
    fake.fire("PLAYER_LOGIN")
    fake.flush()
    assert.same({}, touched)
    for _, call in ipairs(fake.apiCalls) do
      assert.is_false(call[1] == "C_AddOns.IsAddOnLoaded" and call[2] == "Glass", "asked whether Glass is loaded")
    end
    assert.equals(0, register.n)
    assert.equals(1, #fake.senderNameFilters)
    assert.is_true(ns.Guard.IsWrapped(fake.senderNameFilters[1]))
    assert.equals(ICON .. "Thrall", env.ChatFrameUtil.ProcessSenderNameFilters("CHAT_MSG_SAY", "Thrall", "hi",
      "Thrall-Doomhammer", "", "", "", "", 0, 0, "", 0, 7, "Player-1-00000001", 0, false, {}))
  end)

  it("is documented as icons only, with no hover (README and the in-game checklist)", function() -- GS3
    assert.truthy(read("README.md"):find("**Glass:** status icons show, but hovering a name shows no note", 1, true))
    local checklist = read("docs/testing/in-game-checklist.md")
    assert.truthy(checklist:find("Glass", 1, true))
    assert.truthy(checklist:find("no Player Codex tooltip", 1, true))
  end)
end)
