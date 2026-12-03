-- tools/build.sh, always with PC_BUILD_SKIP_TESTS=1 (running busted from inside
-- busted would recurse) and a temp PC_DIST_DIR (never the real dist/).
local shell = require("spec.helpers.shell")

local SCRIPT = shell.ROOT .. "/tools/build.sh"
-- the real addon's zip is named from its TOC (a release bumps it)
local REAL_VERSION = require("spec.helpers.toc").parse(shell.ROOT .. "/PlayerCodex/PlayerCodex_Mainline.toc").meta.Version

local TOC = table.concat({
  "## Interface: 120105, 120107, 16001",
  "## Title: Player Codex",
  "## Version: %s",
  "",
  "# Core",
  "Core\\A.lua",
  "",
}, "\n")

describe("tools/build.sh", function()
  local root, addonDir, dist
  before_each(function()
    root = shell.tmpdir()
    addonDir = root .. "/PlayerCodex"
    dist = root .. "/dist"
  end)
  after_each(function() shell.rm(root) end)

  local function addon(files, version)
    shell.write(addonDir .. "/PlayerCodex_Mainline.toc", TOC:format(version or "0.1.0"))
    shell.write(addonDir .. "/Core/A.lua", "local x = 1\nreturn x\n")
    shell.write(addonDir .. "/Media/Logo.tga", "tga")
    shell.write(addonDir .. "/Media/Status-Positive.tga", "tga")
    for name, content in pairs(files or {}) do shell.write(addonDir .. "/" .. name, content) end
  end

  local function build(envAddon, envDist)
    return shell.run(("PC_BUILD_SKIP_TESTS=1 PC_ADDON_DIR=%s PC_DIST_DIR=%s %s"):format(
      shell.q(envAddon or addonDir), shell.q(envDist or dist), shell.q(SCRIPT)))
  end

  local function entries(zip)
    local code, out = shell.run("unzip -Z1 " .. shell.q(zip))
    assert.equals(0, code, out)
    local set = {}
    for line in out:gmatch("[^\n]+") do set[line] = true end
    return set
  end

  local function exists(path) return (shell.run("test -e " .. shell.q(path))) == 0 end

  it("packages the real addon with LICENSE and README under PlayerCodex/", function()
    local code, out = build(shell.ROOT .. "/PlayerCodex")
    assert.equals(0, code, out)
    local zip = dist .. "/PlayerCodex-" .. REAL_VERSION .. ".zip"
    local set = entries(zip)
    assert.is_true(set["PlayerCodex/PlayerCodex_Mainline.toc"])
    assert.is_true(set["PlayerCodex/LICENSE"])
    assert.is_true(set["PlayerCodex/README.md"])
    for name in pairs(set) do assert.matches("^PlayerCodex/", name) end
  end)

  it("ships exactly the four media files of the real addon", function()
    local code, out = build(shell.ROOT .. "/PlayerCodex")
    assert.equals(0, code, out)
    local media = {}
    for name in pairs(entries(dist .. "/PlayerCodex-" .. REAL_VERSION .. ".zip")) do
      if name:find("^PlayerCodex/Media/.") then media[#media + 1] = name end
    end
    table.sort(media)
    assert.same({ "PlayerCodex/Media/Logo.tga", "PlayerCodex/Media/Status-Negative.tga",
      "PlayerCodex/Media/Status-Neutral.tga", "PlayerCodex/Media/Status-Positive.tga" }, media)
  end)

  it("names the zip from the TOC version and keeps the addon files and shipped media", function()
    addon({}, "0.2.0")
    local code, out = build()
    assert.equals(0, code, out)
    local set = entries(dist .. "/PlayerCodex-0.2.0.zip")
    assert.is_true(set["PlayerCodex/Core/A.lua"])
    assert.is_true(set["PlayerCodex/Media/Status-Positive.tga"])
  end)

  it("leaves .DS_Store files out of the zip", function()
    addon({ [".DS_Store"] = "x", ["Core/.DS_Store"] = "x" })
    local code, out = build()
    assert.equals(0, code, out)
    for name in pairs(entries(dist .. "/PlayerCodex-0.1.0.zip")) do
      assert.is_nil(name:find(".DS_Store", 1, true))
    end
  end)

  -- Outside Media/ too: the Media/ allowlist alone would hide a missing type rule.
  local forbidden = {
    "design/notes.txt", "Media/mockup-window.tga", "Media/Logo.png", "Media/shot.JPG",
    "index.html", "Media/icon.svg", "Media/Font.woff", "Media/Font.ttf", "Media/Font.otf",
    "PlayerCodex.toc", "PlayerCodex_Vanilla.toc", "Media/Extra.tga",
    "UI/bg.png", "UI/photo.jpg", "Fonts/x.ttf", "UI/x.otf", "UI/x.woff", "UI/mockup.lua",
    "UI/Shot.PNG", "UI/Page.HTML",
  }
  for _, f in ipairs(forbidden) do
    it("fails and removes the zip when it would ship " .. f, function()
      addon({ [f] = f:match("%.lua$") and "return 1\n" or "x" })
      local code, out = build()
      assert.equals(1, code, out)
      assert.matches("forbidden", out)
      assert.is_false(exists(dist .. "/PlayerCodex-0.1.0.zip"))
    end)
  end

  it("fails without a ## Version: line", function()
    addon()
    shell.write(addonDir .. "/PlayerCodex_Mainline.toc", "## Title: Player Codex\nCore\\A.lua\n")
    local code, out = build()
    assert.equals(1, code, out)
    assert.matches("Version", out)
  end)

  it("fails when the syntax check fails", function()
    addon({ ["Core/Bad.lua"] = "local = 1\n" })
    local code, out = build()
    assert.equals(1, code, out)
    assert.matches("syntax", out)
  end)

  it("refuses a dist dir inside the addon (exit 2) before creating it", function()
    addon()
    local code, out = build(addonDir, addonDir .. "/dist")
    assert.equals(2, code, out)
    assert.matches("refusing", out)
    assert.is_false(exists(addonDir .. "/dist"))
  end)

  it("refuses a symlink inside the addon instead of zipping its target", function()
    addon()
    shell.write(root .. "/outside.txt", "secret")
    assert.equals(0, (shell.run("ln -s " .. shell.q(root .. "/outside.txt") .. " " .. shell.q(addonDir .. "/Core/B.lua"))))
    local code, out = build()
    assert.equals(2, code, out)
    assert.matches("symlink", out)
    assert.is_false(exists(dist .. "/PlayerCodex-0.1.0.zip"))
  end)

  it("never deletes a PlayerCodex folder that already sits in the dist dir", function()
    addon()
    shell.write(dist .. "/PlayerCodex/keep.txt", "mine")
    local code, out = build()
    assert.equals(0, code, out)
    assert.is_true(exists(dist .. "/PlayerCodex/keep.txt"))
    assert.is_true(exists(dist .. "/PlayerCodex-0.1.0.zip"))
  end)

  it("leaves no staging folder behind in the dist dir", function()
    addon()
    local code, out = build()
    assert.equals(0, code, out)
    local _, listing = shell.run("ls -A " .. shell.q(dist))
    assert.equals("PlayerCodex-0.1.0.zip\n", listing)
  end)
end)
