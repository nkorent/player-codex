-- tools/curseforge-upload.sh against a stub curl on PATH (spec/helpers/curseforge.lua):
-- never the network. Every run passes a unique CF_API_KEY and checks that no output and
-- no curl argument ever holds it.
local shell = require("spec.helpers.shell")
local cf = require("spec.helpers.curseforge")

local q = shell.q
local KEY = "cf-key-7f3a9c41-never-print"
local CHANGELOG = "First beta; rate players.\n\n- `code` \"quoted\" $(touch pwned) & more"

describe("tools/curseforge-upload.sh", function()
  local template, tmp, bin, zip

  -- The stub curl and the zip, made once and copied into each test's folder.
  setup(function()
    template = shell.tmpdir()
    cf.install(template)
    shell.write(template .. "/dist/PlayerCodex-0.1.0.zip", "zip bytes")
  end)
  teardown(function() shell.rm(template) end)

  before_each(function()
    tmp = shell.tmpdir()
    assert.equals(0, (shell.run("cp -R " .. q(template) .. "/. " .. q(tmp))))
    bin = tmp .. "/bin"
    zip = tmp .. "/dist/PlayerCodex-0.1.0.zip"
  end)
  after_each(function() shell.rm(tmp) end)

  -- Runs the script with the stub first on PATH. env overrides the defaults below
  -- (false unsets one). Returns the exit code, stdout, stderr and what the stub saw.
  local function upload(args, env)
    local vars = cf.env(tmp, { CF_API_KEY = KEY, CF_GAME_VERSION = "1.60.1,12.1.5,12.1.7",
      CF_CHANGELOG = CHANGELOG })
    for _, k in ipairs({ "CF_PROJECT_ID", "CF_RELEASE_TYPE" }) do vars[k] = false end
    for k, v in pairs(env or {}) do vars[k] = v end
    local parts, unset = {}, {}
    for k, v in pairs(vars) do
      if v then parts[#parts + 1] = k .. "=" .. q(v) else unset[#unset + 1] = "-u " .. k end
    end
    local cmd = ("cd %s && env %s PATH=%s %s %s %s 2>%s"):format(q(tmp), table.concat(unset, " "),
      q(bin .. ":" .. os.getenv("PATH")), table.concat(parts, " "), q(shell.ROOT .. "/tools/curseforge-upload.sh"),
      args, q(tmp .. "/stderr"))
    local code, out = shell.run(cmd)
    local f = assert(io.open(tmp .. "/stderr", "rb"))
    local err = f:read("*a")
    f:close()
    local seen = cf.seen(tmp)
    assert.is_nil(out:find(KEY, 1, true), "the key is on stdout")
    assert.is_nil(err:find(KEY, 1, true), "the key is on stderr")
    assert.is_nil(seen.argv:find(KEY, 1, true), "the key is on curl's command line")
    return code, out, err, seen
  end

  local function uploadCall(seen)
    for _, args in ipairs(seen.calls) do
      if args[#args]:find("/upload%-file$") then return args end
    end
  end

  describe("--help", function()
    for _, flag in ipairs({ "--help", "-h" }) do
      it("documents every variable and the defaults with " .. flag .. ", without the key or curl", function()
        local code, out, err, seen = upload(flag)
        assert.equals(0, code, err)
        for _, word in ipairs({ "CF_API_KEY", "CF_PROJECT_ID", "CF_GAME_VERSION", "CF_RELEASE_TYPE",
          "CF_CHANGELOG", "1837735", "default beta", "--list-versions" }) do
          assert.matches(word, out, 1, true)
        end
        assert.equals("", err)
        assert.same({}, seen.calls)
      end)
    end

    it("needs no CF_API_KEY", function()
      local code, out = upload("--help", { CF_API_KEY = false })
      assert.equals(0, code)
      assert.matches("CF_API_KEY", out, 1, true)
    end)
  end)

  describe("usage", function()
    for _, args in ipairs({ "", q(zip) .. " extra", "--list", "--list-versions extra" }) do
      it("exits 2 with the usage for arguments '" .. args .. "', calling nothing", function()
        local code, out, err, seen = upload(args)
        assert.equals(2, code, out)
        assert.matches("Usage: tools/curseforge-upload.sh", err, 1, true)
        assert.equals("", out)
        assert.same({}, seen.calls)
      end)
    end
  end)

  describe("an upload", function()
    it("posts the zip with beta, every game version id and the changelog as metadata", function()
      local code, out, err, seen = upload(q(zip))
      assert.equals(0, code, err)
      local args = assert(uploadCall(seen), "no upload request")
      assert.equals("https://wow.curseforge.com/api/projects/1837735/upload-file", args[#args])
      local meta = assert(seen.form.metadata, "no metadata field")
      assert.equals("beta", cf.json(meta, ".releaseType"))
      assert.equals("[17053,16984,17314]", cf.json(meta, ".gameVersions | tojson"))
      assert.equals(CHANGELOG, cf.json(meta, ".changelog"))
      assert.equals("markdown", cf.json(meta, ".changelogType"))
      assert.equals("PlayerCodex-0.1.0", cf.json(meta, ".displayName"))
      assert.equals("changelog,changelogType,displayName,gameVersions,releaseType", cf.json(meta, "keys | join(\",\")"))
      assert.equals(zip, seen.files.file)
      assert.matches("CurseForge file id 4242", out, 1, true)
      assert.matches("upload: PlayerCodex-0.1.0 -> CurseForge project 1837735, game versions 1.60.1,12.1.5,12.1.7"
        .. " (17053,16984,17314), beta\n", out, 1, true)
      assert.matches('{"id":4242}\n', out, 1, true) -- CurseForge's answer is shown on success too
      assert.is_false(shell.run("test -e " .. q(tmp .. "/pwned")) == 0)
    end)

    it("sends the metadata with --form-string, so a ';' in the changelog arrives whole", function()
      local code, _, err, seen = upload(q(zip), { CF_CHANGELOG = "a; type=text/plain; b" })
      assert.equals(0, code, err)
      assert.equals("a; type=text/plain; b", cf.json(seen.form.metadata, ".changelog"))
    end)

    it("hands the key to curl on stdin as the X-Api-Token header of both requests", function()
      local code, _, err, seen = upload(q(zip))
      assert.equals(0, code, err)
      assert.equals(2, #seen.calls)
      assert.equals(("X-Api-Token: %s\n"):format(KEY):rep(2), seen.headers)
      for _, args in ipairs(seen.calls) do
        local at
        for i, a in ipairs(args) do if a == "-H" then at = i end end
        assert.equals("@-", args[at + 1])
      end
    end)

    it("reads the game versions first, failing on an HTTP error (-f)", function()
      local code, _, err, seen = upload(q(zip))
      assert.equals(0, code, err)
      local first = seen.calls[1]
      assert.equals("https://wow.curseforge.com/api/game/versions", first[#first])
      assert.same({ "-H", "@-", "-fsS", "https://wow.curseforge.com/api/game/versions" }, first)
    end)

    it("uses CF_PROJECT_ID, CF_RELEASE_TYPE and the default changelog when set or unset", function()
      local code, _, err, seen = upload(q(zip), { CF_PROJECT_ID = "1833339", CF_RELEASE_TYPE = "alpha",
        CF_CHANGELOG = false })
      assert.equals(0, code, err)
      assert.equals("https://wow.curseforge.com/api/projects/1833339/upload-file", uploadCall(seen)[#uploadCall(seen)])
      assert.equals("alpha", cf.json(seen.form.metadata, ".releaseType"))
      assert.equals("Release PlayerCodex-0.1.0", cf.json(seen.form.metadata, ".changelog"))
    end)

    it("takes the defaults for empty variables (an unset repository variable)", function()
      local code, _, err, seen = upload(q(zip), { CF_PROJECT_ID = "", CF_RELEASE_TYPE = "", CF_CHANGELOG = "" })
      assert.equals(0, code, err)
      assert.matches("/projects/1837735/upload%-file$", uploadCall(seen)[#uploadCall(seen)])
      assert.equals("beta", cf.json(seen.form.metadata, ".releaseType"))
      assert.equals("Release PlayerCodex-0.1.0", cf.json(seen.form.metadata, ".changelog"))
    end)

    it("passes release through", function()
      local code, _, err, seen = upload(q(zip), { CF_RELEASE_TYPE = "release" })
      assert.equals(0, code, err)
      assert.equals("release", cf.json(seen.form.metadata, ".releaseType"))
    end)

    it("takes ids as well as names, trims spaces and skips empty entries, in the given order", function()
      local code, _, err, seen = upload(q(zip), { CF_GAME_VERSION = " 12.1.7 ,, 17053 ," })
      assert.equals(0, code, err)
      assert.equals("[17314,17053]", cf.json(seen.form.metadata, ".gameVersions | tojson"))
    end)

    it("drops tabs, CRs and newlines from the game versions, a newline after a comma included", function()
      local code, _, err, seen = upload(q(zip), { CF_GAME_VERSION = "\t1.60.1\r,\n12.1.5\n,\t12.1.7 \r\n" })
      assert.equals(0, code, err)
      assert.equals("[17053,16984,17314]", cf.json(seen.form.metadata, ".gameVersions | tojson"))
    end)

    for _, status in ipairs({ "200", "201", "299" }) do
      it("succeeds on HTTP " .. status, function()
        local code, out, err = upload(q(zip), { STUB_STATUS = status, STUB_BODY = '{"id":77}' })
        assert.equals(0, code, err)
        assert.matches("CurseForge file id 77", out, 1, true)
      end)
    end

    for _, body in ipairs({ "{}", '{"id":null}', "not json" }) do
      it("is done, without a file id, for an answer of " .. body, function()
        local code, out, err = upload(q(zip), { STUB_BODY = body })
        assert.equals(0, code, err)
        assert.matches("upload: done\n$", out)
        assert.is_nil(out:find("file id", 1, true))
      end)
    end
  end)

  describe("refuses before any request", function()
    local cases = {
      { "a missing zip", function() return q(tmp .. "/nope.zip"), {} end, "nope.zip not found" },
      { "a folder as the zip", function() return q(tmp .. "/dist"), {} end, "dist not found" },
      { "an unset CF_API_KEY", function() return q(zip), { CF_API_KEY = false } end, "CF_API_KEY is not set" },
      { "an empty CF_API_KEY", function() return q(zip), { CF_API_KEY = "" } end, "CF_API_KEY is not set" },
      { "an unset CF_GAME_VERSION", function() return q(zip), { CF_GAME_VERSION = false } end, "CF_GAME_VERSION is not set" },
      { "a project id with a path", function() return q(zip), { CF_PROJECT_ID = "1837735/../1" } end, "CF_PROJECT_ID must be a number" },
      { "a project id that is a word", function() return q(zip), { CF_PROJECT_ID = "abc" } end, "CF_PROJECT_ID must be a number" },
      { "a release type in capitals", function() return q(zip), { CF_RELEASE_TYPE = "Beta" } end, "CF_RELEASE_TYPE must be alpha, beta or release" },
      { "an unknown release type", function() return q(zip), { CF_RELEASE_TYPE = "stable" } end, "CF_RELEASE_TYPE must be alpha, beta or release" },
      { "listing without CF_API_KEY", function() return "--list-versions", { CF_API_KEY = false } end, "CF_API_KEY is not set" },
    }
    for _, c in ipairs(cases) do
      it(c[1], function()
        local args, env = c[2]()
        local code, _, err, seen = upload(args, env)
        assert.equals(1, code, err)
        assert.matches(c[3], err, 1, true)
        assert.same({}, seen.calls)
      end)
    end
  end)

  describe("refuses without uploading", function()
    local function noUpload(seen) assert.is_nil(uploadCall(seen)) end

    it("an unknown game version, listing the close matches", function()
      local code, _, err, seen = upload(q(zip), { CF_GAME_VERSION = "1.60.1,12.1.9" })
      assert.equals(1, code, err)
      assert.matches('no game version "12.1.9"', err, 1, true)
      for _, line in ipairs({ "15855\t12.0.5", "16519\t12.1.0", "16984\t12.1.5", "17314\t12.1.7" }) do
        assert.matches(line, err, 1, true) -- every 12.x version, not only 12.1.x
      end
      assert.is_nil(err:find("1.60.1", 1, true))
      assert.is_nil(err:find("11.2.0", 1, true))
      noUpload(seen)
    end)

    it("an unknown game version, listing at most 30 close matches", function()
      local list = {}
      for n = 1, 35 do list[#list + 1] = ('{"id": %d, "name": "12.0.%d"}'):format(100 + n, n) end
      shell.write(tmp .. "/many.json", "[" .. table.concat(list, ",") .. "]")
      local code, _, err = upload(q(zip), { STUB_VERSIONS = tmp .. "/many.json", CF_GAME_VERSION = "12.9" })
      assert.equals(1, code, err)
      local n = 0
      for _ in err:gmatch("\n  %d+\t12%.0%.%d+") do n = n + 1 end
      assert.equals(30, n)
    end)

    it("an unknown Forever version, listing only the 1.x versions as close matches", function()
      local code, _, err, seen = upload(q(zip), { CF_GAME_VERSION = "1.60.2" })
      assert.equals(1, code, err)
      assert.matches("17053\t1.60.1", err, 1, true)
      assert.is_nil(err:find("11.2.0", 1, true))
      assert.is_nil(err:find("12.1.5", 1, true))
      noUpload(seen)
    end)

    it("a prefix of a version name", function()
      local code, _, err, seen = upload(q(zip), { CF_GAME_VERSION = "12.1" })
      assert.equals(1, code, err)
      assert.matches('no game version "12.1"', err, 1, true)
      noUpload(seen)
    end)

    it("a name CurseForge lists twice", function()
      shell.write(tmp .. "/dup.json", '[{"id": 1, "name": "1.60.1"}, {"id": 2, "name": "1.60.1"}]')
      local code, _, err, seen = upload(q(zip), { STUB_VERSIONS = tmp .. "/dup.json", CF_GAME_VERSION = "1.60.1" })
      assert.equals(1, code, err)
      assert.matches('"1.60.1" names several CurseForge game versions (1 2): use the id', err, 1, true)
      noUpload(seen)
    end)

    for _, value in ipairs({ " , ,", "  ", ",,\n" }) do
      it("a CF_GAME_VERSION of only commas and white space", function()
        local code, _, err, seen = upload(q(zip), { CF_GAME_VERSION = value })
        assert.equals(1, code, err)
        assert.matches("CF_GAME_VERSION names no game version", err, 1, true)
        noUpload(seen)
      end)
    end

    it("an HTTP error on the version list (a bad key)", function()
      local code, _, err, seen = upload(q(zip), { STUB_VERSIONS_STATUS = "403" })
      assert.equals(1, code, err)
      assert.matches("could not read CurseForge's game versions (check CF_API_KEY)", err, 1, true)
      noUpload(seen)
    end)

    it("a version list that is not a JSON list", function()
      shell.write(tmp .. "/obj.json", '{"errorMessage": "maintenance"}')
      local code, _, err, seen = upload(q(zip), { STUB_VERSIONS = tmp .. "/obj.json" })
      assert.equals(1, code, err)
      assert.matches("not a JSON list", err, 1, true)
      noUpload(seen)
    end)
  end)

  describe("a failed upload", function()
    for _, status in ipairs({ "199", "301", "302", "304", "400", "500" }) do
      it("exits 1 on HTTP " .. status .. ", showing CurseForge's answer", function()
        local code, out, err = upload(q(zip), { STUB_STATUS = status, STUB_BODY = '{"errorMessage":"bad"}' })
        assert.equals(1, code, out)
        assert.matches('{"errorMessage":"bad"}', out, 1, true)
        assert.matches("CurseForge answered HTTP " .. status, err, 1, true)
        assert.is_nil(out:find("done", 1, true))
      end)
    end

    it("exits 1 when CurseForge cannot be reached", function()
      local code, out, err = upload(q(zip), { STUB_UPLOAD_EXIT = "7" })
      assert.equals(1, code, out)
      assert.matches("the upload request failed", err, 1, true)
      assert.matches("curl: (7) Failed to connect", err, 1, true) -- curl's own text is not hidden (-S)
    end)

    it("leaves no temp file behind", function()
      shell.write(tmp .. "/scratch/.keep", "")
      local code, _, err = upload(q(zip), { TMPDIR = tmp .. "/scratch" })
      assert.equals(0, code, err)
      local _, listing = shell.run("ls -A " .. q(tmp .. "/scratch"))
      assert.equals(".keep\n", listing)
    end)
  end)

  describe("the key in the script text", function()
    -- upload() proves the key is on no output and not on curl's command line; the other
    -- commands the script runs (jq, sort, tr ...) are not stubbed, so their command lines
    -- are covered by reading the script: it expands the key twice, to test it is set and
    -- to pipe it to curl's stdin.
    it("is expanded only to check that it is set and to pipe it to curl's stdin", function()
      local uses = {}
      for line in io.lines(shell.ROOT .. "/tools/curseforge-upload.sh") do
        if line:find("$CF_API_KEY", 1, true) or line:find("${CF_API_KEY", 1, true) then uses[#uses + 1] = line end
      end
      assert.same({
        [[[ -n "${CF_API_KEY:-}" ] || fail "CF_API_KEY is not set"]],
        [[cf() { printf 'X-Api-Token: %s\n' "$CF_API_KEY" | curl -H @- "$@"; }]],
      }, uses)
    end)
  end)

  describe("--list-versions", function()
    it("prints id and name, sorted by version, and uploads nothing", function()
      local code, out, err, seen = upload("--list-versions", { CF_GAME_VERSION = false })
      assert.equals(0, code, err)
      assert.equals(table.concat({
        "6\t1.9.0", "5\t1.10.0", "7350\t1.13.2", "17053\t1.60.1", "13433\t11.2.0",
        "15855\t12.0.5", "16519\t12.1.0", "16984\t12.1.5", "17314\t12.1.7", "",
      }, "\n"), out)
      assert.equals(1, #seen.calls)
      assert.equals(("X-Api-Token: %s\n"):format(KEY), seen.headers)
    end)
  end)
end)
