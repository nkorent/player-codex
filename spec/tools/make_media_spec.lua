-- tools/make-media.sh: renders assets/source with rsvg-convert and writes the four TGAs
-- through tools/png2tga.py. Every branch runs against a stub rsvg-convert that keeps
-- rsvg-convert 2.63.4's command-line contract (--width N --height N --format png
-- --output FILE INPUT), so this spec needs no librsvg. With the real rsvg-convert
-- installed it also checks that the media rebuild byte for byte (D14).
local shell = require("spec.helpers.shell")
local svg = require("spec.helpers.svg")

local q = shell.q
local NAMES = { "Logo.tga", "Status-Negative.tga", "Status-Neutral.tga", "Status-Positive.tga" }
local STUB_PNG = shell.ROOT .. "/spec/fixtures/media/rgb-paeth.png"

local STUB = [[#!/usr/bin/env bash
# Stand-in for rsvg-convert: logs its arguments, refuses a missing input, fails on purpose
# for an input whose name holds $STUB_FAIL, keeps the logo wrapper it was given, and writes
# the fixture PNG ($STUB_PNG) to --output.
set -eu
echo "$*" >> "$STUB_LOG"
out=""; in=""
while [ $# -gt 0 ]; do
  case "$1" in
    --output) out="$2"; shift 2 ;;
    --width|--height|--format) shift 2 ;;
    *) in="$1"; shift ;;
  esac
done
[ -f "$in" ] || { echo "stub: no input $in" >&2; exit 1; }
if [ -n "${STUB_FAIL:-}" ]; then case "$in" in *"$STUB_FAIL"*) echo "stub: failing on $in" >&2; exit 1 ;; esac; fi
if [ "$(basename "$in")" = logo.svg ]; then
  cp "$in" "$STUB_KEEP"
  [ -f "$(dirname "$in")/codex-icon.png" ] || { echo "stub: no codex-icon.png beside the wrapper" >&2; exit 1; }
fi
cp "$STUB_PNG" "$out"
]]

local function readBytes(path)
  local f = io.open(path, "rb")
  if not f then return nil end
  local s = f:read("*a")
  f:close()
  return s
end

local function listDir(dir)
  local code, out = shell.run("ls -A " .. q(dir))
  if code ~= 0 then return nil end
  local names = {}
  for name in out:gmatch("[^\n]+") do names[#names + 1] = name end
  table.sort(names)
  return names
end

local hasRsvg = shell.run("PATH=/opt/homebrew/bin:$PATH command -v rsvg-convert") == 0

describe("make-media.sh", function()
  local tmp
  before_each(function()
    tmp = shell.tmpdir()
    for _, f in ipairs({ "status-positive.svg", "status-neutral.svg", "status-negative.svg" }) do
      shell.write(tmp .. "/src/" .. f, "<svg/>")
    end
    shell.write(tmp .. "/src/codex-icon.png", "png bytes")
    shell.write(tmp .. "/bin/rsvg-convert", STUB)
    assert.equals(0, (shell.run("chmod +x " .. q(tmp .. "/bin/rsvg-convert"))))
  end)
  after_each(function() shell.rm(tmp) end)

  -- Runs the script with the stub rsvg-convert. env overrides the variables (false
  -- removes one from the environment); args is appended; script is another copy of it; after is shell text
  -- after the command (a redirect), as run through shell.run, which merges stderr.
  local function make(env, args, script, after)
    local vars = {
      STUB_LOG = tmp .. "/log", STUB_PNG = STUB_PNG, STUB_KEEP = tmp .. "/logo.svg",
      RSVG_CONVERT = tmp .. "/bin/rsvg-convert", PC_MEDIA_SRC = tmp .. "/src", PC_MEDIA_OUT = tmp .. "/out",
    }
    for k, v in pairs(env or {}) do vars[k] = v end
    local parts, unset = {}, {}
    for k, v in pairs(vars) do
      if v then parts[#parts + 1] = k .. "=" .. q(v) else unset[#unset + 1] = "-u " .. k end
    end
    return shell.run("env " .. table.concat(unset, " ") .. " " .. table.concat(parts, " ") .. " "
      .. (script or "tools/make-media.sh") .. (args or "") .. (after or ""))
  end

  -- the script and png2tga in a root of their own, with the sources in assets/source
  local function fakeRoot()
    local root = tmp .. "/root"
    for _, f in ipairs({ "tools/make-media.sh", "tools/png2tga.py" }) do
      shell.write(root .. "/" .. f, assert(readBytes(f)))
    end
    assert.equals(0, (shell.run("chmod +x " .. q(root .. "/tools/make-media.sh"))))
    for _, f in ipairs({ "status-positive.svg", "status-neutral.svg", "status-negative.svg" }) do
      shell.write(root .. "/assets/source/" .. f, "<svg/>")
    end
    shell.write(root .. "/assets/source/codex-icon.png", "png bytes")
    return root
  end

  local function prefill()
    for _, name in ipairs(NAMES) do shell.write(tmp .. "/out/" .. name, "old") end
  end

  local function unchanged()
    for _, name in ipairs(NAMES) do assert.equals("old", readBytes(tmp .. "/out/" .. name), name) end
    assert.same(NAMES, listDir(tmp .. "/out"))
  end

  it("writes exactly the four TGAs, each png2tga's output for rsvg's PNG", function()
    assert.is_nil(listDir(tmp .. "/out"))
    local code, out = make()
    assert.equals(0, code, out)
    assert.same(NAMES, listDir(tmp .. "/out"))
    local c2, o2 = shell.run("python3 -I tools/png2tga.py " .. q(STUB_PNG) .. " " .. q(tmp .. "/want.tga"))
    assert.equals(0, c2, o2)
    local want = readBytes(tmp .. "/want.tga")
    for _, name in ipairs(NAMES) do assert.equals(want, readBytes(tmp .. "/out/" .. name), name) end
  end)

  it("reads assets/source and writes PlayerCodex/Media of its own repo by default", function()
    local root = fakeRoot()
    shell.write(tmp .. "/scratch/.keep", "") -- TMPDIR elsewhere: only "inside the repo" allows this
    local code, out = make({ PC_MEDIA_SRC = false, PC_MEDIA_OUT = false, TMPDIR = tmp .. "/scratch" }, "",
      root .. "/tools/make-media.sh")
    assert.equals(0, code, out)
    assert.same(NAMES, listDir(root .. "/PlayerCodex/Media"))
    assert.matches(root .. "/PlayerCodex/Media/", out, 1, true)
    assert.is_nil(listDir(tmp .. "/out"))
  end)

  it("writes into nested output directories it has to create", function()
    local code, out = make({ PC_MEDIA_OUT = tmp .. "/out/a/b" })
    assert.equals(0, code, out)
    assert.same(NAMES, listDir(tmp .. "/out/a/b"))
  end)

  it("asks rsvg-convert for a 64x64 PNG of each source", function()
    local code, out = make()
    assert.equals(0, code, out)
    local lines = {}
    for line in readBytes(tmp .. "/log"):gmatch("[^\n]+") do lines[#lines + 1] = line end
    assert.equals(4, #lines)
    for _, line in ipairs(lines) do
      assert.matches("--width 64 --height 64 --format png --output ", line, 1, true)
    end
    local function last(line) return line:match("(%S+)$") end
    assert.equals(tmp .. "/src/status-positive.svg", last(lines[1]))
    assert.equals(tmp .. "/src/status-neutral.svg", last(lines[2]))
    assert.equals(tmp .. "/src/status-negative.svg", last(lines[3]))
    assert.matches("/logo%.svg$", last(lines[4]))
  end)

  it("shows the whole codex icon at 64x64 through the wrapper", function()
    local code, out = make()
    assert.equals(0, code, out) -- the stub found codex-icon.png beside the wrapper
    local els = svg.parse(assert(readBytes(tmp .. "/logo.svg")))
    assert.equals("svg", els[1].name)
    assert.equals("64", els[1].attrs.width)
    assert.equals("64", els[1].attrs.height)
    assert.equals("0 0 64 64", els[1].attrs.viewBox)
    local images = {}
    for _, e in ipairs(els) do if e.name == "image" then images[#images + 1] = e end end
    assert.equals(1, #images)
    assert.equals("64", images[1].attrs.width)
    assert.equals("64", images[1].attrs.height)
    assert.equals("codex-icon.png", images[1].attrs["xlink:href"])
    assert.is_nil(images[1].attrs.x)
    assert.is_nil(images[1].attrs.preserveAspectRatio)
  end)

  it("stops with exit 2 and changes nothing without rsvg-convert", function()
    local code, out = make({ RSVG_CONVERT = tmp .. "/missing" })
    assert.equals(2, code, out)
    assert.matches("rsvg-convert not found", out, 1, true)
    assert.matches("brew install librsvg", out, 1, true)
    assert.is_nil(listDir(tmp .. "/out"))
  end)

  it("stops with exit 2 and changes nothing without python3", function()
    prefill()
    local code, out = make({ PC_PYTHON = tmp .. "/missing" })
    assert.equals(2, code, out)
    assert.matches("python3 not found", out, 1, true)
    unchanged()
  end)

  it("runs png2tga with the interpreter it was given, isolated (-I)", function()
    shell.write(tmp .. "/bin/py", "#!/usr/bin/env bash\necho \"$*\" >> \"$PY_LOG\"\nexec python3 \"$@\"\n")
    assert.equals(0, (shell.run("chmod +x " .. q(tmp .. "/bin/py"))))
    local code, out = make({ PC_PYTHON = tmp .. "/bin/py", PY_LOG = tmp .. "/pylog" })
    assert.equals(0, code, out)
    local lines = {}
    for line in readBytes(tmp .. "/pylog"):gmatch("[^\n]+") do lines[#lines + 1] = line end
    assert.equals(4, #lines)
    for _, line in ipairs(lines) do
      assert.matches("^%-I %S+/tools/png2tga%.py %S+%.png %S+%.tga$", line)
    end
  end)

  describe("where it may write", function()
    -- PC_MEDIA_OUT must be inside the repo or inside TMPDIR (all of it resolved: no
    -- "..", no symlink out). The temp area here is tmp/scratch; tmp/outside is not in it.
    local function inScratch(env, after)
      shell.write(tmp .. "/scratch/.keep", "")
      env = env or {}
      env.TMPDIR = tmp .. "/scratch"
      return make(env, "", nil, after)
    end

    it("accepts a directory inside TMPDIR, and its parents not yet made", function()
      local code, out = inScratch({ PC_MEDIA_OUT = tmp .. "/scratch/media/new" })
      assert.equals(0, code, out)
      assert.same(NAMES, listDir(tmp .. "/scratch/media/new"))
    end)

    it("refuses a directory outside the repo and TMPDIR, and makes nothing", function()
      local code, out = inScratch({ PC_MEDIA_OUT = tmp .. "/outside" })
      assert.equals(2, code, out)
      assert.matches("PC_MEDIA_OUT", out, 1, true)
      assert.is_nil(listDir(tmp .. "/outside"))
    end)

    for _, dest in ipairs({ "/scratch/../outside/media", "/scratch/new/../../outside/media" }) do
      it("refuses a path that climbs out of TMPDIR with .. (" .. dest .. ")", function()
        local code, out = inScratch({ PC_MEDIA_OUT = tmp .. dest })
        assert.equals(2, code, out)
        assert.matches("PC_MEDIA_OUT", out, 1, true)
        assert.is_nil(listDir(tmp .. "/outside"))
      end)
    end

    it("refuses a sibling of TMPDIR that only starts with its name", function()
      local code, out = inScratch({ PC_MEDIA_OUT = tmp .. "/scratch-evil/media" })
      assert.equals(2, code, out)
      assert.is_nil(listDir(tmp .. "/scratch-evil"))
    end)

    it("refuses a sibling of the repo that only starts with its name", function()
      local root = fakeRoot()
      shell.write(tmp .. "/scratch/.keep", "")
      local code, out = make({ PC_MEDIA_OUT = root .. "-evil/media", TMPDIR = tmp .. "/scratch" }, "",
        root .. "/tools/make-media.sh")
      assert.equals(2, code, out)
      assert.is_nil(listDir(root .. "-evil"))
    end)

    it("takes /tmp as the temp area when TMPDIR is not set", function()
      local code, dir = shell.run("mktemp -d /tmp/pcm.XXXXXX")
      assert.equals(0, code, dir)
      dir = dir:gsub("%s+$", "")
      code, dir = make({ TMPDIR = false, PC_MEDIA_OUT = dir .. "/out" }), dir
      local made = listDir(dir .. "/out")
      shell.rm(dir)
      assert.equals(0, code)
      assert.same(NAMES, made)
    end)

    it("refuses what is outside the repo when TMPDIR is not set", function()
      local code, out = make({ TMPDIR = false, PC_MEDIA_OUT = "/usr/pc-media-nowhere" })
      shell.rm("/usr/pc-media-nowhere")
      assert.equals(2, code, out)
      assert.matches("PC_MEDIA_OUT", out, 1, true)
    end)

    it("refuses everything outside the repo when TMPDIR is not a directory", function()
      local code, out = make({ TMPDIR = tmp .. "/not-there" })
      assert.equals(2, code, out)
      assert.matches("PC_MEDIA_OUT", out, 1, true)
      assert.is_nil(listDir(tmp .. "/out"))
    end)

    it("does not take / for a temp area", function()
      local code, out = make({ TMPDIR = "/" })
      assert.equals(2, code, out)
      assert.matches("PC_MEDIA_OUT", out, 1, true)
      assert.is_nil(listDir(tmp .. "/out"))
    end)

    it("refuses a symlink in TMPDIR that leads out of it", function()
      shell.write(tmp .. "/outside/.keep", "")
      shell.write(tmp .. "/scratch/.keep", "")
      assert.equals(0, (shell.run("ln -s " .. q(tmp .. "/outside") .. " " .. q(tmp .. "/scratch/link"))))
      for _, dest in ipairs({ "/scratch/link", "/scratch/link/deeper" }) do
        local code, out = inScratch({ PC_MEDIA_OUT = tmp .. dest })
        assert.equals(2, code, out)
        assert.matches("PC_MEDIA_OUT", out, 1, true)
      end
      assert.same({ ".keep" }, listDir(tmp .. "/outside"))
    end)

    it("refuses a relative path out of the repo", function()
      local code, out = inScratch({ PC_MEDIA_OUT = "../../../../../../../../../../../../../../tmp/pc-media-nowhere" })
      local made = listDir("/tmp/pc-media-nowhere")
      shell.rm("/tmp/pc-media-nowhere")
      assert.equals(2, code, out)
      assert.is_nil(made)
    end)

    it("says so on stderr, not stdout", function()
      local code, out = inScratch({ PC_MEDIA_OUT = tmp .. "/outside" }, " >/dev/null")
      assert.equals(2, code, out)
      assert.matches("PC_MEDIA_OUT", out, 1, true)
    end)
  end)

  describe("what it leaves behind", function()
    it("removes its temp dir after a success", function()
      shell.write(tmp .. "/scratch/.keep", "")
      local code, out = make({ TMPDIR = tmp .. "/scratch", PC_MEDIA_OUT = tmp .. "/scratch/out" })
      assert.equals(0, code, out)
      assert.same({ ".keep", "out" }, listDir(tmp .. "/scratch"))
    end)

    it("removes its temp dir after a failure", function()
      shell.write(tmp .. "/scratch/.keep", "")
      local code, out = make({ TMPDIR = tmp .. "/scratch", PC_MEDIA_OUT = tmp .. "/scratch/out", STUB_FAIL = "status-negative" })
      assert.are_not.equal(0, code, out)
      assert.same({ ".keep" }, listDir(tmp .. "/scratch"))
    end)

    it("replaces a symlinked output file instead of writing through it", function()
      shell.write(tmp .. "/precious", "do not touch")
      shell.write(tmp .. "/out/.keep", "")
      assert.equals(0, (shell.run("ln -s " .. q(tmp .. "/precious") .. " " .. q(tmp .. "/out/Logo.tga"))))
      local code, out = make()
      assert.equals(0, code, out)
      assert.equals("do not touch", readBytes(tmp .. "/precious"))
      assert.equals(1, shell.run("test -L " .. q(tmp .. "/out/Logo.tga")))
      assert.same({ ".keep", table.unpack(NAMES) }, listDir(tmp .. "/out"))
    end)

    it("replaces nothing when it cannot copy one of the four: all or none", function()
      -- the shim fails the copy of Status-Positive into the output side (not the stub's own copies)
      prefill()
      shell.write(tmp .. "/shim/cp", "#!/bin/sh\ncase \"$*\" in */out/*Status-Positive*) exit 1 ;; esac\nexec /bin/cp \"$@\"\n")
      assert.equals(0, (shell.run("chmod +x " .. q(tmp .. "/shim/cp"))))
      local code, out = make({ PATH = tmp .. "/shim:" .. os.getenv("PATH") })
      assert.are_not.equal(0, code, out)
      unchanged()
    end)
  end)

  it("names a missing source and changes nothing", function()
    shell.rm(tmp .. "/src/status-neutral.svg")
    prefill()
    local code, out = make()
    assert.equals(1, code, out)
    assert.matches("missing source", out, 1, true)
    assert.matches("status-neutral.svg", out, 1, true)
    unchanged()
  end)

  it("changes nothing when a render fails", function()
    prefill()
    local code, out = make({ STUB_FAIL = "status-negative" })
    assert.are_not.equal(0, code, out)
    unchanged()
  end)

  it("refuses arguments", function()
    local code, out = make(nil, " extra")
    assert.equals(2, code, out)
    assert.matches("usage", out, 1, true)
    assert.is_nil(listDir(tmp .. "/out"))
  end)

  it("reports its refusals on stderr, so a pipe or redirect of stdout does not hide them", function()
    local code, out = make(nil, " extra", nil, " >/dev/null")
    assert.equals(2, code, out)
    assert.matches("usage", out, 1, true)
    code, out = make({ RSVG_CONVERT = tmp .. "/missing" }, "", nil, " >/dev/null")
    assert.equals(2, code, out)
    assert.matches("rsvg-convert not found", out, 1, true)
    code, out = make({ PC_PYTHON = tmp .. "/missing" }, "", nil, " >/dev/null")
    assert.equals(2, code, out)
    assert.matches("python3 not found", out, 1, true)
    shell.rm(tmp .. "/src/status-neutral.svg")
    code, out = make(nil, "", nil, " >/dev/null")
    assert.equals(1, code, out)
    assert.matches("missing source", out, 1, true)
  end)

  describe("with the real rsvg-convert", function()
    local function realMake(out)
      return shell.run("PC_MEDIA_OUT=" .. q(out) .. " tools/make-media.sh")
    end

    if hasRsvg then
      it("rebuilds byte-identical media", function()
        local code, out = realMake(tmp .. "/a")
        assert.equals(0, code, out)
        code, out = realMake(tmp .. "/b")
        assert.equals(0, code, out)
        for _, name in ipairs(NAMES) do
          local a = readBytes(tmp .. "/a/" .. name)
          assert.is_string(a)
          assert.equals(a, readBytes(tmp .. "/b/" .. name), name .. " differs between two rebuilds")
        end
      end)

      it("rebuilds the committed media byte for byte", function()
        local code, out = realMake(tmp .. "/a")
        assert.equals(0, code, out)
        for _, name in ipairs(NAMES) do
          local committed = readBytes("PlayerCodex/Media/" .. name)
          assert(committed ~= nil and readBytes(tmp .. "/a/" .. name) == committed,
            name .. " differs from the committed media: rerun tools/make-media.sh (committed with rsvg-convert 2.63.4)")
        end
      end)
    else
      pending("needs rsvg-convert (brew install librsvg): rebuild determinism and drift not checked")
    end
  end)
end)
