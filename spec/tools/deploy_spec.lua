-- tools/deploy.sh against temp flavor roots only (never the real WoW folder).
local shell = require("spec.helpers.shell")

local SCRIPT = shell.ROOT .. "/tools/deploy.sh"

describe("tools/deploy.sh", function()
  local root, src
  before_each(function()
    root = shell.tmpdir()
    src = root .. "/src/PlayerCodex"
  end)
  after_each(function() shell.rm(root) end)

  local function addon(files)
    shell.write(src .. "/PlayerCodex_Mainline.toc", "## Title: Player Codex\n")
    for name, content in pairs(files or {}) do shell.write(src .. "/" .. name, content) end
  end

  local function deploy(args, env)
    return shell.run((env or "") .. " " .. shell.q(SCRIPT) .. " " .. args)
  end

  -- Every path under dir, relative to it, sorted.
  local function tree(dir)
    local _, out = shell.run("cd " .. shell.q(dir) .. " && find . -mindepth 1 | sed 's|^\\./||' | sort")
    return out
  end

  describe("--dry-run", function()
    it("lists the real addon's files under <root>/Interface/AddOns/PlayerCodex and writes nothing", function()
      local flavor = root .. "/flavor"
      shell.run("mkdir -p " .. shell.q(flavor))
      local code, out = deploy("--dry-run " .. shell.q(shell.ROOT .. "/PlayerCodex") .. " " .. shell.q(flavor))
      assert.equals(0, code, out)
      assert.matches(flavor .. "/Interface/AddOns/PlayerCodex/PlayerCodex_Mainline.toc", out, 1, true)
      assert.equals("", tree(flavor))
    end)

    it("lists every file, sorted, without .DS_Store", function()
      addon({ ["Core/B.lua"] = "", ["Core/A.lua"] = "", [".DS_Store"] = "" })
      local flavor = root .. "/flavor"
      local code, out = deploy("--dry-run " .. shell.q(src) .. " " .. shell.q(flavor))
      assert.equals(0, code, out)
      local base = flavor .. "/Interface/AddOns/PlayerCodex/"
      local listed = {}
      for line in out:gmatch("[^\n]+") do
        if line:sub(1, #base) == base then listed[#listed + 1] = line:sub(#base + 1) end
      end
      assert.same({ "Core/A.lua", "Core/B.lua", "PlayerCodex_Mainline.toc" }, listed)
    end)

    it("defaults to _forever_ and, if present, _retail_ under PC_WOW_DIR", function()
      addon()
      local wow = root .. "/wow"
      shell.run("mkdir -p " .. shell.q(wow .. "/_forever_") .. " " .. shell.q(wow .. "/_retail_"))
      local code, out = deploy("--dry-run " .. shell.q(src), "PC_WOW_DIR=" .. shell.q(wow))
      assert.equals(0, code, out)
      assert.matches(wow .. "/_forever_/Interface/AddOns/PlayerCodex/PlayerCodex_Mainline.toc", out, 1, true)
      assert.matches(wow .. "/_retail_/Interface/AddOns/PlayerCodex/PlayerCodex_Mainline.toc", out, 1, true)
    end)

    it("skips a missing _retail_", function()
      addon()
      local wow = root .. "/wow"
      shell.run("mkdir -p " .. shell.q(wow .. "/_forever_"))
      local code, out = deploy("--dry-run " .. shell.q(src), "PC_WOW_DIR=" .. shell.q(wow))
      assert.equals(0, code, out)
      assert.is_nil(out:find("_retail_", 1, true))
    end)

    it("fails when _forever_ is missing", function()
      addon()
      local code, out = deploy("--dry-run " .. shell.q(src), "PC_WOW_DIR=" .. shell.q(root .. "/nowow"))
      assert.equals(1, code, out)
      assert.matches("_forever_", out)
    end)
  end)

  describe("refuses (exit 2, nothing written)", function()
    local flavor
    before_each(function() flavor = root .. "/flavor" end)

    local function refused(args)
      shell.run("mkdir -p " .. shell.q(flavor))
      local code, out = deploy(args)
      assert.equals(2, code, out)
      assert.equals("", tree(flavor))
    end

    it("a symlinked source", function()
      addon()
      shell.run("ln -s " .. shell.q(src) .. " " .. shell.q(root .. "/PlayerCodex"))
      refused("--dry-run " .. shell.q(root .. "/PlayerCodex") .. " " .. shell.q(flavor))
      refused(shell.q(root .. "/PlayerCodex/") .. " " .. shell.q(flavor))
    end)

    it("a symlink inside the source", function()
      addon()
      shell.run("ln -s /etc/hosts " .. shell.q(src .. "/hosts"))
      refused(shell.q(src) .. " " .. shell.q(flavor))
    end)

    it("a source without PlayerCodex_Mainline.toc", function()
      shell.write(src .. "/Core/A.lua", "")
      refused(shell.q(src) .. " " .. shell.q(flavor))
    end)

    it("a source with a plain PlayerCodex.toc", function()
      addon({ ["PlayerCodex.toc"] = "## Title: x\n" })
      refused(shell.q(src) .. " " .. shell.q(flavor))
    end)

    it("a symlinked target", function()
      addon()
      local elsewhere = root .. "/elsewhere"
      shell.run("mkdir -p " .. shell.q(elsewhere) .. " " .. shell.q(flavor .. "/Interface/AddOns"))
      shell.run("ln -s " .. shell.q(elsewhere) .. " " .. shell.q(flavor .. "/Interface/AddOns/PlayerCodex"))
      for _, args in ipairs({ "--dry-run ", "" }) do
        local code, out = deploy(args .. shell.q(src) .. " " .. shell.q(flavor))
        assert.equals(2, code, out)
        assert.equals("", tree(elsewhere))
      end
    end)
  end)

  it("checks every flavor before writing to any: a symlinked _retail_ target leaves _forever_ untouched", function()
    addon({ ["Core/A.lua"] = "-- a\n" })
    local wow = root .. "/wow"
    local elsewhere = root .. "/elsewhere"
    shell.run("mkdir -p " .. shell.q(wow .. "/_forever_") .. " " .. shell.q(wow .. "/_retail_/Interface/AddOns")
      .. " " .. shell.q(elsewhere))
    shell.run("ln -s " .. shell.q(elsewhere) .. " " .. shell.q(wow .. "/_retail_/Interface/AddOns/PlayerCodex"))
    local code, out = deploy(shell.q(src), "PC_WOW_DIR=" .. shell.q(wow))
    assert.equals(2, code, out)
    assert.equals("", tree(wow .. "/_forever_"))
    assert.equals("", tree(elsewhere))
  end)

  it("deploys with rsync --delete, leaving out .DS_Store", function()
    addon({ ["Core/A.lua"] = "-- a\n", [".DS_Store"] = "" })
    local flavor = root .. "/flavor"
    shell.write(flavor .. "/Interface/AddOns/PlayerCodex/Stale.lua", "")
    local code, out = deploy(shell.q(src) .. " " .. shell.q(flavor))
    assert.equals(0, code, out)
    assert.equals("Core\nCore/A.lua\nPlayerCodex_Mainline.toc\n", tree(flavor .. "/Interface/AddOns/PlayerCodex"))
  end)

  it("exits 2 on bad usage", function()
    assert.equals(2, (deploy("")))
    assert.equals(2, (deploy("--force x")))
    assert.equals(2, (deploy("a b c")))
  end)
end)
