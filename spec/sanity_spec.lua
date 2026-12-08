local toc = require("spec.helpers.toc")
local shell = require("spec.helpers.shell")

describe("toolchain", function()
  it("runs Lua 5.1 semantics like WoW", function()
    assert.equals("Lua 5.1", _VERSION)
    -- table.unpack is not asserted nil: busted's dependencies polyfill it at load time
    -- (bare `luajit` has none). tools/check-lua-syntax.sh greps for table.unpack/pack/goto
    -- instead. WoW code must use the global `unpack`.
    assert.is_function(unpack)
  end)
end)

describe("the addon TOC", function()
  it("parses and has the expected metadata", function()
    local t = toc.parse("PlayerCodex/PlayerCodex_Mainline.toc")
    assert.equals("1.1.2", t.meta.Version)
    assert.equals("PlayerCodexDB", t.meta.SavedVariables)
  end)

  it("reports no problems for the real addon tree", function()
    assert.same({}, toc.check("PlayerCodex"))
  end)

  it("names the shipped logo as its icon", function()
    local t = toc.parse("PlayerCodex/PlayerCodex_Mainline.toc")
    assert.equals("Interface\\AddOns\\PlayerCodex\\Media\\Logo", t.meta.IconTexture)
    local f = io.open("PlayerCodex/Media/Logo.tga", "rb")
    assert.is_not_nil(f)
    f:close()
  end)
end)

-- Each case builds a valid addon tree in a temp dir, breaks one thing and expects
-- toc.check to name the problem.
describe("toc.check on a broken tree", function()
  local GOOD_TOC = table.concat({
    "## Interface: 120105, 120107, 16001",
    "## Title: Player Codex",
    "## Notes: Rate players.",
    "## IconTexture: Interface\\Icons\\INV_Misc_Book_09",
    "## Version: 1.1.2",
    "## SavedVariables: PlayerCodexDB",
    "## OptionalDeps: CharacterNotes",
    "",
    "# Locales",
    "Locales\\enUS.lua",
    "# Core",
    "Core\\Guard.lua",
    "# Integrations",
    "Integrations\\Menu.lua",
    "# UI",
    "UI\\Window.xml",
    "",
  }, "\n")
  local FILES = { "Locales/enUS.lua", "Core/Guard.lua", "Integrations/Menu.lua", "UI/Window.xml" }

  local root
  local function tree(mutate)
    local dir = root .. "/PlayerCodex"
    local tocText = GOOD_TOC
    local files = {}
    for _, f in ipairs(FILES) do files[#files + 1] = f end
    if mutate then tocText = mutate(files, tocText, dir) or tocText end
    shell.write(dir .. "/PlayerCodex_Mainline.toc", tocText)
    for _, f in ipairs(files) do shell.write(dir .. "/" .. f, "-- stub\n") end
    return dir
  end
  local function problems(mutate)
    return table.concat(toc.check(tree(mutate)), "\n")
  end

  before_each(function() root = shell.tmpdir() end)
  after_each(function() shell.rm(root) end)

  it("accepts the valid base tree", function()
    assert.same({}, toc.check(tree()))
  end)

  local cases = {
    { "a plain PlayerCodex.toc", "PlayerCodex%.toc", function(_, _, dir)
      shell.write(dir .. "/PlayerCodex.toc", "## Interface: 16001\n")
    end },
    { "a Classic-suffixed TOC", "PlayerCodex_Vanilla%.toc", function(_, _, dir)
      shell.write(dir .. "/PlayerCodex_Vanilla.toc", "## Interface: 11507\n")
    end },
    { "a .lua file missing from the TOC", "Core/Extra%.lua.-not listed", function(files)
      files[#files + 1] = "Core/Extra.lua"
    end },
    { "a TOC entry with no file", "Core\\Gone%.lua.-missing", function(_, text)
      return (text:gsub("Core\\Guard%.lua", "Core\\Guard.lua\nCore\\Gone.lua"))
    end },
    { "a forward-slash entry", "Core/Guard%.lua.-backslash", function(_, text)
      return (text:gsub("Core\\Guard%.lua", "Core/Guard.lua"))
    end },
    { "a duplicated entry", "Core\\Guard%.lua.-twice", function(_, text)
      return (text:gsub("Core\\Guard%.lua", "Core\\Guard.lua\nCore\\Guard.lua"))
    end },
    { "sections out of order", "UI\\Window%.xml.-order", function(_, text)
      return (text:gsub("Locales\\enUS%.lua", "UI\\Window.xml\nLocales\\enUS.lua", 1)
        :gsub("# UI\nUI\\Window%.xml\n", "# UI\n"))
    end },
    { "an entry outside the known sections", "Init%.lua.-section", function(files, text)
      files[#files + 1] = "Init.lua"
      return text .. "Init.lua\n"
    end },
    { "a missing interface version", "Interface", function(_, text)
      return (text:gsub("120105, 120107, 16001", "120105, 120107"))
    end },
    { "a wrong version", "Version", function(_, text)
      return (text:gsub("1%.1%.2", "0.1.0"))
    end },
    { "a wrong SavedVariables", "SavedVariables", function(_, text)
      return (text:gsub("PlayerCodexDB", "CodexDB"))
    end },
    { "no CharacterNotes optional dep", "OptionalDeps", function(_, text)
      return (text:gsub("## OptionalDeps: CharacterNotes\n", ""))
    end },
    { "an empty Title", "Title", function(_, text)
      return (text:gsub("## Title: Player Codex", "## Title:"))
    end },
    { "no IconTexture", "IconTexture", function(_, text)
      return (text:gsub("## IconTexture: [^\n]*\n", ""))
    end },
  }
  for _, c in ipairs(cases) do
    it("reports " .. c[1], function()
      assert.matches(c[2], problems(c[3]))
    end)
  end

  it("reports a missing PlayerCodex_Mainline.toc", function()
    local dir = root .. "/PlayerCodex"
    shell.write(dir .. "/Core/Guard.lua", "-- stub\n")
    assert.matches("PlayerCodex_Mainline%.toc", table.concat(toc.check(dir), "\n"))
  end)
end)
