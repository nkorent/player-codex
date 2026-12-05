-- tools/check-release.sh on the fixture TOC and CHANGELOG of spec/fixtures/release, and
-- on copies of them with one thing broken.
local shell = require("spec.helpers.shell")

local q = shell.q
local FIXTURES = shell.ROOT .. "/spec/fixtures/release"
local SCRIPT = shell.ROOT .. "/tools/check-release.sh"

-- The fixture's 0.1.0 section: no heading, no blank lines around it, its ### subsection kept.
local SECTION_010 = table.concat({
  "First public beta: rate players; see their status in chat.",
  "",
  "- Right-click a player, choose **Codex Note**; pick a status and write a note.",
  "- The status icon sits next to their name in chat; hover the name to read the note.",
  "",
  "### Known issues",
  "",
  "- Status buttons are mouse-selected.",
  "",
}, "\n")

local function read(path)
  local f = assert(io.open(path, "rb"))
  local s = f:read("*a")
  f:close()
  return s
end

local function plain(s) return (s:gsub("%p", "%%%0")) end

describe("tools/check-release.sh", function()
  local tmp, toc, changelog
  before_each(function()
    tmp = shell.tmpdir()
    toc = read(FIXTURES .. "/PlayerCodex_Mainline.toc")
    changelog = read(FIXTURES .. "/CHANGELOG.md")
  end)
  after_each(function() shell.rm(tmp) end)

  -- Writes the (edited) fixtures to tmp and runs the script on them; returns the exit
  -- code, stdout and stderr.
  local function check(args, edits)
    edits = edits or {}
    local t, c = toc, changelog
    if edits.toc then t = edits.toc(t) end
    if edits.changelog then c = edits.changelog(c) end
    shell.write(tmp .. "/PlayerCodex_Mainline.toc", t)
    if c then shell.write(tmp .. "/CHANGELOG.md", c) end
    local code, out = shell.run(("PC_ADDON_DIR=%s PC_CHANGELOG=%s %s %s 2>%s"):format(
      q(tmp), q(tmp .. "/CHANGELOG.md"), q(SCRIPT), args or "", q(tmp .. "/stderr")))
    return code, out, read(tmp .. "/stderr")
  end

  local function sub(old, new)
    return function(s)
      local r, n = s:gsub(plain(old), (new:gsub("%%", "%%%%")))
      assert(n == 1, "fixture edit did not apply: " .. old)
      return r
    end
  end

  describe("a release that is ready", function()
    it("prints the tag's CHANGELOG section for the matching tag", function()
      local code, out, err = check("v0.1.0")
      assert.equals(0, code, err)
      assert.equals(SECTION_010, out)
      assert.equals("", err)
    end)

    it("checks the TOC's own version without a tag", function()
      local code, out, err = check("")
      assert.equals(0, code, err)
      assert.equals(SECTION_010, out)
    end)

    it("finds the section of a version that prefixes another heading (0.1.1, not 0.1.10)", function()
      local code, out, err = check("v0.1.1", { toc = sub("## Version: 0.1.0", "## Version: 0.1.1") })
      assert.equals(0, code, err)
      assert.equals("- Fixes the note window on Retail.\n\n### Known issues\n\n- The hover tooltip is unavailable in Glass.\n", out)
    end)

    it("finds a bare '## <version>' heading and stops at the next '## ' heading", function()
      local code, out, err = check("v0.1.0", { changelog = sub("## 0.1.0 (beta), 2026-11-30", "## 0.1.0") })
      assert.equals(0, code, err)
      assert.equals(SECTION_010, out)
    end)

    -- TASK-043: a release's heading has no "(beta)": "## 1.0.0, 2026-12-05" (08-infrastructure.md)
    it("finds a release's '## <version>, <date>' heading", function()
      local code, out, err = check("v0.1.0", { changelog = sub("## 0.1.0 (beta), 2026-11-30", "## 0.1.0, 2026-11-30") })
      assert.equals(0, code, err)
      assert.equals(SECTION_010, out)
    end)

    it("reads the first ## Version: line, trimmed, and accepts any spacing in the interface list", function()
      local code, _, err = check("v0.1.0", { toc = function(s)
        return (s:gsub("## Version: 0.1.0", "## Version:   0.1.0   \n## Version: 9.9.9")
          :gsub("## Interface: 120105, 120107, 16001", "## Interface:120105 ,120107,16001  "))
      end })
      assert.equals(0, code, err)
    end)
  end)

  describe("the tag", function()
    local bad = {
      { "v0.2.0", "the tag v0.2.0 does not match the TOC version 0.1.0" },
      { "v0.1", "the tag v0.1 does not match the TOC version 0.1.0" },
      { "v0.1.0.1", "the tag v0.1.0.1 does not match the TOC version 0.1.0" },
      { "0.1.0", "the tag 0.1.0 is not v<version> (v0.1.0 for this TOC)" },
      { "v", "the tag v is not v<version>" },
    }
    for _, c in ipairs(bad) do
      it("fails for " .. c[1] .. " against TOC version 0.1.0, printing nothing on stdout", function()
        local code, out, err = check(q(c[1]))
        assert.equals(1, code, err)
        assert.equals("", out)
        assert.matches(c[2], err, 1, true)
      end)
    end

    it("exits 2 for two arguments", function()
      local code, out, err = check("v0.1.0 v0.1.0")
      assert.equals(2, code, out)
      assert.matches("usage", err, 1, true)
    end)
  end)

  describe("the TOC", function()
    it("fails without an ## Interface: line", function()
      local code, out, err = check("v0.1.0", { toc = sub("## Interface: 120105, 120107, 16001\n", "") })
      assert.equals(1, code, err)
      assert.equals("", out)
      assert.matches("no ## Interface: line", err, 1, true)
    end)

    for _, line in ipairs({ "## Interface:", "## Interface: 12.1.5", "## Interface: 120105,", "## Interface: retail",
      "## Interface: 120105 16001", "# Interface: 120105", "## Interface: ,120105", "## Interface: 120105,,16001" }) do
      it("fails for '" .. line .. "'", function()
        local code, out, err = check("v0.1.0", { toc = sub("## Interface: 120105, 120107, 16001", line) })
        assert.equals(1, code, err)
        assert.equals("", out)
        assert.matches("Interface", err, 1, true)
      end)
    end

    it("fails without a ## Version: line", function()
      local code, _, err = check("", { toc = sub("## Version: 0.1.0\n", "") })
      assert.equals(1, code, err)
      assert.matches("no ## Version: line", err, 1, true)
    end)

    it("does not read '##Version:' (as tools/build.sh does not)", function()
      local code, _, err = check("", { toc = sub("## Version: 0.1.0\n", "##Version: 0.1.0\n") })
      assert.equals(1, code, err)
      assert.matches("no ## Version: line", err, 1, true)
    end)

    it("fails without a TOC", function()
      local code, out = shell.run(("PC_ADDON_DIR=%s %s v0.1.0"):format(q(tmp .. "/none"), q(SCRIPT)))
      assert.equals(1, code, out)
      assert.matches("no TOC at", out, 1, true)
    end)
  end)

  describe("the CHANGELOG", function()
    it("fails without a section for the version", function()
      local code, out, err = check("v0.1.0", { changelog = sub("## 0.1.0 (beta), 2026-11-30", "## 0.0.8") })
      assert.equals(1, code, err)
      assert.equals("", out)
      assert.matches('has no "## 0.1.0" section with text', err, 1, true)
    end)

    for _, heading in ipairs({ "## 0.1.0.1", "## 0.1.00 (beta)", "## 0.1.0-rc1", "### 0.1.0", "##0.1.0", "## 0.1.0.1, 2026-11-30",
      "## 0.1.00, 2026-11-30" }) do
      it("does not take '" .. heading .. "' for the 0.1.0 section", function()
        local code, _, err = check("v0.1.0", { changelog = sub("## 0.1.0 (beta), 2026-11-30", heading) })
        assert.equals(1, code, err)
        assert.matches('"## 0.1.0"', err, 1, true)
      end)
    end

    it("fails for an empty section", function()
      local code, _, err = check("v0.1.0", { changelog = function(c)
        return (c:gsub("## 0%.1%.0 %(beta%), 2026%-11%-30.-\n## 0%.0%.9", "## 0.1.0\n\n  \n\t\n## 0.0.9"))
      end })
      assert.equals(1, code, err)
      assert.matches('has no "## 0.1.0" section with text', err, 1, true)
    end)

    it("fails without a CHANGELOG", function()
      local code, _, err = check("v0.1.0", { changelog = function() return nil end })
      assert.equals(1, code, err)
      assert.matches("no changelog at", err, 1, true)
    end)

    it("keeps every blank line inside the section, and drops those around it", function()
      local code, out, err = check("v0.1.0", { changelog = sub("read the note.\n\n###", "read the note.\n\n\n###") })
      assert.equals(0, code, err)
      assert.equals((SECTION_010:gsub("read the note%.\n\n###", "read the note.\n\n\n###")), out)
    end)

    it("takes the first section of a version whose heading appears twice", function()
      local code, out, err = check("v0.1.0", { changelog = function(c) return c .. "\n## 0.1.0 (again)\n\n- A second section.\n" end })
      assert.equals(0, code, err)
      assert.equals(SECTION_010, out)
    end)

    it("starts a section at a heading, not at '## 0.1.0 ' inside a line of another section", function()
      local code, out, err = check("v0.1.0", { changelog = sub("A later version whose heading starts with \"## 0.1.1\".", "see ## 0.1.0 notes") })
      assert.equals(0, code, err)
      assert.equals(SECTION_010, out)
    end)

    it("ends the last section at the end of the file", function()
      local code, out, err = check("v0.0.9", { toc = sub("## Version: 0.1.0", "## Version: 0.0.9") })
      assert.equals(0, code, err)
      assert.equals("- Internal build.\n", out)
    end)
  end)

  describe("defaults", function()
    it("reads PlayerCodex/PlayerCodex_Mainline.toc and CHANGELOG.md of its own repo", function()
      local root = tmp .. "/root"
      shell.write(root .. "/tools/check-release.sh", read(SCRIPT))
      assert.equals(0, (shell.run("chmod +x " .. q(root .. "/tools/check-release.sh"))))
      shell.write(root .. "/PlayerCodex/PlayerCodex_Mainline.toc", toc)
      shell.write(root .. "/CHANGELOG.md", changelog)
      local code, out = shell.run("cd / && " .. q(root .. "/tools/check-release.sh") .. " v0.1.0 2>/dev/null")
      assert.equals(0, code, out)
      assert.equals(SECTION_010, out)
    end)

    it("passes the real TOC with a section for its version", function()
      local version = read(shell.ROOT .. "/PlayerCodex/PlayerCodex_Mainline.toc"):match("\n## Version:%s*(%S+)")
      shell.write(tmp .. "/CHANGELOG.md", "# Changelog\n\n## " .. version .. "\n\n- Text.\n")
      local code, out = shell.run(("PC_CHANGELOG=%s %s v%s 2>&1"):format(q(tmp .. "/CHANGELOG.md"), q(SCRIPT), version))
      assert.equals(0, code, out)
      assert.equals("- Text.\n", out)
    end)
  end)
end)
