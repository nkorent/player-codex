-- The stub curl of spec/helpers/curseforge.lua. Its option parsing is compared with the
-- real curl's, read from `curl --libcurl -` (the C code curl would run) on a file:/// URL
-- that does not exist: curl parses every option and writes the code, and nothing touches
-- the network.
local shell = require("spec.helpers.shell")
local cf = require("spec.helpers.curseforge")

local q = shell.q
local hasLibcurl = shell.run("curl --help all 2>/dev/null | grep -q -- --libcurl") == 0

describe("the stub curl", function()
  local template, tmp, bin
  setup(function()
    template = shell.tmpdir()
    cf.install(template)
    shell.write(template .. "/z.zip", "zip")
  end)
  teardown(function() shell.rm(template) end)

  before_each(function()
    tmp = shell.tmpdir()
    assert.equals(0, (shell.run("cp -R " .. q(template) .. "/. " .. q(tmp))))
    bin = tmp .. "/bin"
  end)
  after_each(function() shell.rm(tmp) end)

  local function stub(args, env, stdin)
    local vars = cf.env(tmp, env)
    local parts = {}
    for k, v in pairs(vars) do parts[#parts + 1] = k .. "=" .. q(v) end
    return shell.run(("printf '%%s' %s | env %s %s %s"):format(q(stdin or ""), table.concat(parts, " "),
      q(bin .. "/curl"), args))
  end

  local FORM = table.concat({
    "-H @-",
    q('--form-string'), q('metadata={"changelog":"a; type=text/plain; b"}'),
    "-F", q('cut={"changelog":"a; b"}'),
    "-F", q("plain=x"),
  }, " ")

  if hasLibcurl then
    it("parses -H @-, --form-string and -F as curl does", function()
      local file = "-F " .. q("file=@" .. tmp .. "/z.zip")
      local _, code = shell.run(("printf 'X-Api-Token: k1\\n' | curl -s --libcurl - -o /dev/null %s %s file:///nonexistent-pc-stub"):format(FORM, file))
      local real = { form = {} }
      local data
      for line in code:gmatch("[^\n]+") do
        local d = line:match('curl_mime_data%(part%d+, "(.*)", CURL_ZERO_TERMINATED%)')
        if d then data = d:gsub('\\"', '"'):gsub("\\\\", "\\") end
        local n = line:match('curl_mime_name%(part%d+, "(.-)"%)')
        if n and data then real.form[n], data = data, nil end
        real.file = real.file or line:match('curl_mime_filedata%(part%d+, "(.-)"%)')
        real.header = real.header or line:match('curl_slist_append%(slist%d+, "(.-)"%)')
      end
      assert.equals('{"changelog":"a', real.form.cut, code)
      local c, out = stub(FORM .. " " .. file .. " https://wow.curseforge.com/api/projects/1/upload-file",
        {}, "X-Api-Token: k1\n")
      assert.equals(0, c, out)
      local seen = cf.seen(tmp)
      assert.same(real.form, seen.form)
      assert.equals(real.file, seen.files.file)
      assert.equals(real.header .. "\n", seen.headers)
    end)
  else
    pending("needs a curl with --libcurl: the stub's parsing is not compared with curl's")
  end

  it("cuts a -F value at ';' and keeps a --form-string value whole", function()
    local c, out = stub(FORM .. " https://wow.curseforge.com/api/projects/1/upload-file")
    assert.equals(0, c, out)
    assert.same({ metadata = '{"changelog":"a; type=text/plain; b"}', cut = '{"changelog":"a', plain = "x" }, cf.seen(tmp).form)
  end)

  it("answers the version list, and exits 22 for an HTTP error only with -f", function()
    local c, out = stub("-fsS https://wow.curseforge.com/api/game/versions")
    assert.equals(0, c, out)
    assert.matches('"name": "1.60.1"', out, 1, true)
    c, out = stub("-fsS https://wow.curseforge.com/api/game/versions", { STUB_VERSIONS_STATUS = "403" })
    assert.equals(22, c, out)
    c = stub("-sS https://wow.curseforge.com/api/game/versions", { STUB_VERSIONS_STATUS = "403" })
    assert.equals(0, c)
  end)

  it("writes the upload answer to -o and the status for -w, or fails like a refused connection", function()
    local c, out = stub("-sS -o " .. q(tmp .. "/resp") .. " -w '%{http_code}' https://wow.curseforge.com/api/projects/1/upload-file",
      { STUB_STATUS = "400", STUB_BODY = "nope" })
    assert.equals(0, c, out)
    assert.equals("400", out)
    local f = assert(io.open(tmp .. "/resp"))
    assert.equals("nope", f:read("*a"))
    f:close()
    c = stub("-sS https://wow.curseforge.com/api/projects/1/upload-file", { STUB_UPLOAD_EXIT = "7" })
    assert.equals(7, c)
  end)

  it("shows curl's error text unless -s hides it, and -S shows it again", function()
    local url = " https://wow.curseforge.com/api/projects/1/upload-file"
    for flags, shown in pairs({ [""] = true, ["-S"] = true, ["-s"] = false, ["-sS"] = true }) do
      local c, out = stub(flags .. url, { STUB_UPLOAD_EXIT = "7" })
      assert.equals(7, c)
      assert.equals(shown, out:find("curl: (7) Failed to connect", 1, true) ~= nil, "flags '" .. flags .. "': " .. out)
    end
    local c, out = stub("-s -F " .. q("file=@" .. tmp .. "/missing.zip") .. url)
    assert.equals(26, c)
    assert.equals("", out)
    c, out = stub("-fsS https://wow.curseforge.com/api/game/versions", { STUB_VERSIONS_STATUS = "403" })
    assert.equals(22, c)
    assert.matches("curl: (22) The requested URL returned error: 403", out, 1, true)
  end)

  it("prints no status without -w, and records a literal -H value", function()
    local c, out = stub("-sS -o " .. q(tmp .. "/resp") .. " https://wow.curseforge.com/api/projects/1/upload-file")
    assert.equals(0, c, out)
    assert.equals("", out)
    c, out = stub("-H 'X-A: b' -sS https://wow.curseforge.com/api/game/versions")
    assert.equals(0, c, out)
    assert.equals("X-A: b\n", cf.seen(tmp).headers)
  end)

  it("refuses an unknown option, an unknown URL, a second URL and a missing -F file", function()
    assert.equals(2, (stub("--compressed https://wow.curseforge.com/api/game/versions")))
    assert.equals(2, (stub("https://example.invalid/")))
    assert.equals(2, (stub("https://wow.curseforge.com/api/game/versions https://wow.curseforge.com/api/game/versions")))
    assert.equals(26, (stub("-F " .. q("file=@" .. tmp .. "/missing.zip") .. " https://wow.curseforge.com/api/projects/1/upload-file")))
  end)
end)
