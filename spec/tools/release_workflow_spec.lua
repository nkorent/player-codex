-- .github/workflows/release.yml, run step by step through spec/helpers/workflow.lua in a
-- fixture repo: the real tools/check-release.sh and tools/curseforge-upload.sh, the
-- fixture TOC and CHANGELOG, a stub tools/build.sh (the real one runs busted), a stub
-- sudo (no apt-get) and the stub curl (no network).
local shell = require("spec.helpers.shell")
local workflow = require("spec.helpers.workflow")
local cf = require("spec.helpers.curseforge")

local q = shell.q
local WORKFLOW = ".github/workflows/release.yml"
local KEY = "cf-key-1b2c3d4e-never-print"

local STEPS = { "Check out", "List CurseForge game versions", "Check the tag, the TOC and the changelog",
  "Install the build tools", "Build and test", "Upload to CurseForge" }

-- Stands in for tools/build.sh: logs that it ran (and whether it saw CF_API_KEY), then
-- writes dist/PlayerCodex-<TOC version>.zip; STUB_BUILD_FAIL=1 fails instead.
local BUILD = [=[#!/usr/bin/env bash
set -eu
echo "build key=${CF_API_KEY:-unset}" >> "$STUB_DIR/build"
[ -z "${STUB_BUILD_FAIL:-}" ] || { echo "build: tests failed" >&2; exit 1; }
v="$(sed -n 's/^## Version:[[:space:]]*\(.*[^[:space:]]\)[[:space:]]*$/\1/p' PlayerCodex/PlayerCodex_Mainline.toc)"
mkdir -p dist && printf 'zip' > "dist/PlayerCodex-$v.zip"
]=]
local SUDO = "#!/usr/bin/env bash\necho \"$*\" >> \"$STUB_DIR/sudo\"\n"

local function read(path)
  local f = io.open(path, "rb")
  if not f then return nil end
  local s = f:read("*a")
  f:close()
  return s
end

describe("the release workflow", function()
  local wf = workflow.load(WORKFLOW)
  local template, tmp, root

  -- The fixture repo and the stub tools, built once and copied for each test.
  setup(function()
    template = shell.tmpdir()
    local r = template .. "/repo"
    for _, f in ipairs({ "tools/check-release.sh", "tools/curseforge-upload.sh" }) do
      shell.write(r .. "/" .. f, read(f))
    end
    shell.write(r .. "/tools/build.sh", BUILD)
    shell.write(r .. "/PlayerCodex/PlayerCodex_Mainline.toc", read("spec/fixtures/release/PlayerCodex_Mainline.toc"))
    shell.write(r .. "/CHANGELOG.md", read("spec/fixtures/release/CHANGELOG.md"))
    cf.install(template)
    shell.write(template .. "/bin/sudo", SUDO)
    assert.equals(0, (shell.run("chmod +x " .. q(r) .. "/tools/*.sh " .. q(template .. "/bin/sudo"))))
  end)
  teardown(function() shell.rm(template) end)

  before_each(function()
    tmp = shell.tmpdir()
    root = tmp .. "/repo"
    assert.equals(0, (shell.run("cp -R " .. q(template) .. "/. " .. q(tmp))))
  end)
  after_each(function() shell.rm(tmp) end)

  -- Runs the job for an event: "push" with a tag, or "dispatch" with inputs.
  local function run(event, opts)
    opts = opts or {}
    local ctx = {
      event = event == "dispatch" and "workflow_dispatch" or "push",
      ref_name = opts.ref or (event == "dispatch" and "main" or "v0.1.0"),
      inputs = event == "dispatch" and opts.inputs or {},
      secrets = { CF_API_KEY = KEY },
      vars = opts.vars or { CF_GAME_VERSION = "1.60.1,12.1.5,12.1.7" },
      cwd = root,
      env = cf.env(tmp, { PATH = tmp .. "/bin:" .. os.getenv("PATH"), HOME = tmp, STUB_BUILD_FAIL = opts.buildFail }),
    }
    local r = workflow.run(wf, ctx)
    for _, s in ipairs(r.steps) do
      assert.is_nil((s.out or ""):find(KEY, 1, true), "the key is in the output of " .. s.name)
    end
    r.ran = {}
    for _, s in ipairs(r.steps) do if s.ran then r.ran[#r.ran + 1] = s.name end end
    r.seen = cf.seen(tmp)
    assert.is_nil(r.seen.argv:find(KEY, 1, true), "the key is on curl's command line")
    return r
  end

  local function step(r, name)
    for _, s in ipairs(r.steps) do if s.name == name then return s end end
  end

  it("has the six steps in order", function()
    local names = {}
    for _, s in ipairs(wf.jobs.release.steps) do names[#names + 1] = s.name end
    assert.same(STEPS, names)
  end)

  describe("a pushed tag", function()
    it("checks, installs, builds and uploads the zip for every game version, as beta", function()
      local r = run("push")
      assert.is_true(r.ok, step(r, "Upload to CurseForge").out)
      assert.same({ "Check out", "Check the tag, the TOC and the changelog", "Install the build tools",
        "Build and test", "Upload to CurseForge" }, r.ran)
      local meta = assert(r.seen.form.metadata, "no upload")
      assert.equals("[17053,16984,17314]", cf.json(meta, ".gameVersions | tojson"))
      assert.equals("beta", cf.json(meta, ".releaseType"))
      assert.equals("PlayerCodex-0.1.0", cf.json(meta, ".displayName"))
      assert.equals("dist/PlayerCodex-0.1.0.zip", r.seen.files.file)
      local last = r.seen.calls[#r.seen.calls]
      assert.equals("https://wow.curseforge.com/api/projects/1837735/upload-file", last[#last])
    end)

    -- TASK-043: 1.0.0, the first release, goes up with the variable CF_RELEASE_TYPE=release and a
    -- "## <version>, <date>" heading (DR-013 amended)
    it("uploads a release, with a release's CHANGELOG heading, when CF_RELEASE_TYPE is release", function()
      shell.write(root .. "/CHANGELOG.md", "# Changelog\n\n## 0.1.0, 2026-11-30\n\nThe release.\n\n### Known issues\n\n- None.\n")
      local r = run("push", { vars = { CF_GAME_VERSION = "1.60.1,12.1.5,12.1.7", CF_RELEASE_TYPE = "release" } })
      assert.is_true(r.ok, step(r, "Upload to CurseForge").out)
      local meta = assert(r.seen.form.metadata, "no upload")
      assert.equals("release", cf.json(meta, ".releaseType"))
      assert.equals("The release.\n\n### Known issues\n\n- None.", cf.json(meta, ".changelog"))
    end)

    it("sends the tag's CHANGELOG section as the changelog", function()
      local r = run("push")
      assert.is_true(r.ok)
      assert.equals(table.concat({
        "First public beta: rate players; see their status in chat.", "",
        "- Right-click a player, choose **Codex Note**; pick a status and write a note.",
        "- The status icon sits next to their name in chat; hover the name to read the note.", "",
        "### Known issues", "", "- Status buttons are mouse-selected.",
      }, "\n"), cf.json(r.seen.form.metadata, ".changelog"))
    end)

    it("fails at the check, building and uploading nothing, when the tag differs from the TOC version", function()
      local r = run("push", { ref = "v0.2.0" })
      assert.is_false(r.ok)
      assert.same({ "Check out", "Check the tag, the TOC and the changelog" }, r.ran)
      local check = step(r, "Check the tag, the TOC and the changelog")
      assert.equals(1, check.code)
      assert.matches("the tag v0.2.0 does not match the TOC version 0.1.0", check.out, 1, true)
      assert.same({}, r.seen.calls)
      assert.is_nil(read(tmp .. "/build"))
      assert.is_nil(read(tmp .. "/sudo"))
    end)

    it("fails at the check when the CHANGELOG has no section for the tag", function()
      shell.write(root .. "/CHANGELOG.md", "# Changelog\n\n## 0.0.9\n\n- Internal build.\n")
      local r = run("push")
      assert.is_false(r.ok)
      assert.same({ "Check out", "Check the tag, the TOC and the changelog" }, r.ran)
      assert.same({}, r.seen.calls)
    end)

    it("uploads nothing when the build fails", function()
      local r = run("push", { buildFail = "1" })
      assert.is_false(r.ok)
      assert.equals("Build and test", r.ran[#r.ran])
      assert.same({}, r.seen.calls)
    end)

    it("takes the project and release type from the repository variables", function()
      local r = run("push", { vars = { CF_GAME_VERSION = "1.60.1,12.1.5", CF_PROJECT_ID = "1833339", CF_RELEASE_TYPE = "alpha" } })
      assert.is_true(r.ok, step(r, "Upload to CurseForge").out)
      assert.equals("alpha", cf.json(r.seen.form.metadata, ".releaseType"))
      assert.equals("[17053,16984]", cf.json(r.seen.form.metadata, ".gameVersions | tojson"))
      local last = r.seen.calls[#r.seen.calls]
      assert.equals("https://wow.curseforge.com/api/projects/1833339/upload-file", last[#last])
    end)

    it("installs LuaJIT, LuaRocks, busted and the tools the suite and scripts use", function()
      local r = run("push")
      assert.is_true(r.ok)
      local log = assert(read(tmp .. "/sudo"))
      assert.equals("apt-get update -qq", log:match("^[^\n]+"))
      local words = {}
      for w in assert(log:match("apt%-get install ([^\n]+)")):gmatch("%S+") do words[w] = true end
      assert.is_true(words["-y"], "apt-get would wait for an answer on the runner") -- no tty there
      for _, pkg in ipairs({ "luajit", "lua5.1", "liblua5.1-0-dev", "luarocks", "zip", "unzip", "jq", "python3", "rsync" }) do
        assert.is_true(words[pkg], pkg)
      end
      assert.matches("luarocks --lua-version=5.1 install busted 2.3.0-1", log, 1, true)
    end)
  end)

  describe("a manual run", function()
    it("only lists the game versions with list_versions", function()
      local r = run("dispatch", { inputs = { list_versions = true, build_only = false } })
      assert.is_true(r.ok)
      assert.same({ "Check out", "List CurseForge game versions" }, r.ran)
      assert.matches("17053\t1.60.1\n", step(r, "List CurseForge game versions").out, 1, true)
      assert.equals(1, #r.seen.calls)
      assert.is_nil(read(tmp .. "/build"))
    end)

    it("checks the TOC version's changelog, installs and builds with build_only, uploading nothing", function()
      local r = run("dispatch", { inputs = { list_versions = false, build_only = true } })
      assert.is_true(r.ok)
      assert.same({ "Check out", "Check the tag, the TOC and the changelog", "Install the build tools", "Build and test" }, r.ran)
      assert.same({}, r.seen.calls)
    end)

    it("fails a build_only run whose TOC version has no CHANGELOG section, before building", function()
      shell.write(root .. "/CHANGELOG.md", "# Changelog\n\n## 0.0.9\n\n- Internal build.\n")
      local r = run("dispatch", { inputs = { list_versions = false, build_only = true } })
      assert.is_false(r.ok)
      assert.same({ "Check out", "Check the tag, the TOC and the changelog" }, r.ran)
    end)

    it("does nothing but check out with neither input", function()
      local r = run("dispatch", { inputs = { list_versions = false, build_only = false } })
      assert.is_true(r.ok)
      assert.same({ "Check out" }, r.ran)
    end)
  end)

  describe("the API key", function()
    it("reaches only the steps that call CurseForge", function()
      local listed = run("dispatch", { inputs = { list_versions = true, build_only = true } })
      assert.is_true(listed.ok)
      local pushed = run("push")
      for _, r in ipairs({ listed, pushed }) do
        for _, s in ipairs(r.steps) do
          if s.env then
            local wants = s.name == "List CurseForge game versions" or s.name == "Upload to CurseForge"
            assert.equals(wants, s.env.CF_API_KEY == KEY, s.name)
          end
        end
      end
      assert.equals("build key=unset\nbuild key=unset\n", read(tmp .. "/build"))
    end)
  end)

  describe("the file", function()
    it("runs on v* tags and by hand, with list_versions (default true) and build_only (default false)", function()
      assert.same({ tags = { "v*" } }, wf.on.push)
      assert.same({
        list_versions = { description = "Only list CurseForge game versions (no build, no upload)", type = "boolean", default = true },
        build_only = { description = "Check, test and build the TOC version without uploading", type = "boolean", default = false },
      }, wf.on.workflow_dispatch.inputs)
    end)

    it("may only read the repository, and checks out without keeping the token", function()
      assert.same({ contents = "read" }, wf.permissions)
      local checkout = wf.jobs.release.steps[1]
      assert.matches("^actions/checkout@%x+$", checkout.uses)
      assert.equals(40, #checkout.uses:match("@(%x+)$"))
      assert.same({ ["persist-credentials"] = false }, checkout.with)
    end)

    it("puts no ${{ }} into a run script: the tag reaches bash through env, never as script text", function()
      for _, s in ipairs(wf.jobs.release.steps) do
        if s.run then assert.is_nil(s.run:find("${{", 1, true), s.name) end
      end
    end)

    it("runs on ubuntu-latest with bash -eo pipefail", function()
      assert.equals("ubuntu-latest", wf.jobs.release["runs-on"])
      assert.same({ run = { shell = "bash" } }, wf.jobs.release.defaults)
    end)

    it("reads as Ruby's YAML reads it", function()
      local diff = workflow.rubyDiff(WORKFLOW)
      if diff == "no ruby" then return pending("needs ruby (its YAML is the reference): the workflow is not compared with a real parser") end
      assert.is_nil(diff)
    end)

    it("runs only scripts that are executable in the repository: they are run by path, not through bash", function()
      local scripts, n = {}, 0
      for _, st in ipairs(wf.jobs.release.steps) do
        for script in (st.run or ""):gmatch("tools/[%w%-]+%.sh") do
          if not scripts[script] then n = n + 1 end
          scripts[script] = true
        end
      end
      assert.is_true(n >= 3, "the workflow runs fewer scripts than expected")
      for script in pairs(scripts) do
        assert.equals(0, (shell.run("test -x " .. q(script))), script .. " is not executable")
        -- A checkout (the mirror's CI and the repo; the mutation runner's copy has no .git)
        -- records the mode too: a script committed as 100644 fails with exit 126 on a runner.
        local code, mode = shell.run("git ls-files -s " .. q(script))
        if code == 0 and mode ~= "" then assert.is_true(mode:find("^100755 ") ~= nil, script .. " is not committed as 100755") end
      end
    end)
  end)
end)
