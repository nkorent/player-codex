-- The slash command and print fakes against the client's own code (Forever 1.60.1;
-- live 12.1.5 has the same code, its lines in brackets), facts only:
--   Blizzard_ChatFrameBase/Shared/SlashCommandsRegistry.lua:16-17  SlashCmdList and
--     hash_SlashCmdList are globals
--   ChatFrameSetup.lua:3-11  SlashCmdList's metatable has a proxy table as __index
--   ChatFrameUtil.lua:809-834 [794-818]  ImportAllListsToHash: every SLASH_<k>i up to
--     the first nil, upper-cased, into the hash; the entry moves to the proxy; the list
--     is wiped
--   ChatFrameEditBox.lua:218-293 [208-283]  ParseText(1): the command up to the first
--     whitespace, upper-cased; the lists imported; hash_SlashCmdList[command](strtrim(msg),
--     editBox) called directly; an unknown command shows the help text
--   Blizzard_PrintHandler.lua:66-95  print joins tostring of its arguments with " " and
--     runs its handler under securecall(pcall): an error goes to the error handler
local secret = require("spec.helpers.secret")
local ui = require("spec.helpers.ui")

local CORE = ui.filesBefore("Core/Init.lua")
CORE[#CORE + 1] = "Core/Init.lua"

describe("slash dispatch fake", function()
  local ns, env, fake, out
  local function load(opts)
    opts = opts or {}
    opts.files = CORE
    if opts.strict_safe == nil then opts.strict_safe = false end
    ns, env, fake, out = ui.load(opts)
  end
  -- A handler that keeps each call's arguments, with their count.
  local function recorder()
    local calls = {}
    return function(...) calls[#calls + 1] = { n = select("#", ...), ... } end, calls
  end

  before_each(function() load() end)

  it("dispatches once its SLASH_ global names it, in any case (SD1)", function()
    local fn, calls = recorder()
    env.SLASH_SPECCMD1 = "/SpecCmd"
    env.SlashCmdList.SPECCMD = fn
    assert.is_true(fake.slashCommand("/speccmd hello"))
    assert.is_true(fake.slashCommand("/SPECCMD"))
    assert.equals(2, #calls)
    assert.equals("hello", calls[1][1])
    assert.equals("", calls[2][1])
  end)

  it("hands msg without its surrounding whitespace, then the edit box (SD2)", function()
    local fn, calls = recorder()
    env.SLASH_SPECCMD1 = "/speccmd"
    env.SlashCmdList.SPECCMD = fn
    assert.is_true(fake.slashCommand("/speccmd    Thrall   Doomhammer \t "))
    assert.is_true(fake.slashCommand("/speccmd\tdebug"))
    assert.equals("Thrall   Doomhammer", calls[1][1])
    assert.equals(2, calls[1].n)
    assert.is_true(rawequal(fake.chatEditBox, calls[1][2]))
    assert.equals("debug", calls[2][1])
  end)

  it("imports the list into the hash on a dispatch, aliases too, and wipes it (SD3)", function()
    local fn, calls = recorder()
    env.SLASH_SPECCMD1 = "/speccmd"
    env.SLASH_SPECCMD2 = "/sc"
    env.SlashCmdList.SPECCMD = fn
    assert.equals(fn, fake.slashCmds.SPECCMD)
    assert.is_nil(next(env.hash_SlashCmdList))
    assert.is_false(fake.slashCommand("/other"))
    assert.is_nil(fake.slashCmds.SPECCMD)
    assert.equals(fn, fake.slashImported.SPECCMD)
    assert.equals(fn, env.SlashCmdList.SPECCMD)
    assert.equals(fn, env.hash_SlashCmdList["/SPECCMD"])
    assert.equals(fn, env.hash_SlashCmdList["/SC"])
    assert.is_true(fake.slashCommand("/sc x"))
    assert.equals("x", calls[1][1])
  end)

  it("never sees a SLASH_ global set after its entry was imported, until the entry is set again (SD4)", function()
    local fn, calls = recorder()
    env.SlashCmdList.SPECCMD = fn
    env.ChatFrameUtil.ImportAllListsToHash()
    env.SLASH_SPECCMD1 = "/speccmd"
    assert.is_false(fake.slashCommand("/speccmd"))
    assert.equals(0, #calls)
    assert.equals(fn, env.SlashCmdList.SPECCMD)
    env.SlashCmdList.SPECCMD = fn
    assert.is_true(fake.slashCommand("/speccmd"))
    assert.equals(1, #calls)
  end)

  it("counts the client's help for an unknown command, and ignores text that is no command (SD5)", function()
    assert.is_false(fake.slashCommand("/nosuchcommand x"))
    assert.equals(1, fake.slashHelp)
    env.SLASH_SPECCMD1 = "/speccmd"
    env.SlashCmdList.SPECCMD = function() end
    assert.is_false(fake.slashCommand("hello /speccmd"))
    assert.is_false(fake.slashCommand(""))
    assert.equals(1, fake.slashHelp)
  end)

  it("sends a handler's error to the error handler, not to the caller (SD6)", function()
    env.SLASH_SPECCMD1 = "/speccmd"
    env.SlashCmdList.SPECCMD = function() error("spec boom", 0) end
    local ok, ran = pcall(fake.slashCommand, "/speccmd")
    assert.is_true(ok)
    assert.is_true(ran)
    assert.same({ "spec boom" }, env.errors)
  end)

  it("unregisters nothing with nil after the import; a new handler replaces the old (SD7)", function()
    local old, oldCalls = recorder()
    local new, newCalls = recorder()
    env.SLASH_SPECCMD1 = "/speccmd"
    env.SlashCmdList.SPECCMD = old
    assert.is_true(fake.slashCommand("/speccmd"))
    env.SlashCmdList.SPECCMD = nil
    assert.is_true(fake.slashCommand("/speccmd"))
    assert.equals(2, #oldCalls)
    env.SlashCmdList.SPECCMD = new
    assert.is_true(fake.slashCommand("/speccmd"))
    assert.equals(2, #oldCalls)
    assert.equals(1, #newCalls)
  end)

  it("refuses an unwrapped handler under strict_safe and stores a Guard.Safe one (SD8)", function()
    load({ strict_safe = true })
    local ok, err = pcall(function() env.SlashCmdList.SPECCMD = function() end end)
    assert.is_false(ok)
    assert.matches("SlashCmdList.SPECCMD: handler is not a Guard.Safe wrapper", err, 1, true)
    assert.is_nil(env.SlashCmdList.SPECCMD)
    local safe = ns.Guard.Safe(function() end)
    env.SlashCmdList.SPECCMD = safe
    assert.equals(safe, fake.slashCmds.SPECCMD)
  end)

  it("print joins tostring of every argument with a space and returns nothing (SD9)", function()
    assert.equals(0, select("#", env.print("a", 1, nil, true)))
    assert.same({ "a 1 nil true" }, out)
  end)

  it("print sends a failing handler's error to the error handler and raises nothing (SD10)", function()
    assert.has_no.errors(function() env.print("x", secret.new("string")) end)
    assert.same({}, out)
    assert.equals(1, #env.errors)
    assert.matches("attempt to use a secret value", env.errors[1], 1, true)
  end)
end)
