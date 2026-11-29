-- The shipped media, pinned without rsvg-convert (so a machine without librsvg still
-- notices a changed icon, and the "rebuilds byte for byte" specs of make_media_spec are
-- not the only guard):
--   * golden SHA-256 hashes (spec/fixtures/media/golden.sha256) of the sources and of
--     the four TGAs. Changing either on purpose (editing a source, rerunning
--     tools/make-media.sh) means refreshing the file on purpose, from the repo root:
--       shasum -a 256 assets/source/codex-icon.png assets/source/status-*.svg \
--         PlayerCodex/Media/*.tga > spec/fixtures/media/golden.sha256
--     Look at the icons before you do (spec/addon/media_spec.lua checks their pixels).
--   * the logo's orientation and content: an 8 x 8 grid of block-mean colours of
--     Logo.tga against the same grid of the source icon, which png2tga decodes at its
--     own size. rsvg-convert scales 1254 pixels to 64, so the means differ by a few
--     levels; a mirrored, shifted or blanked logo differs by tens.
local shell = require("spec.helpers.shell")
local tga = require("spec.helpers.tga")

local q = shell.q
local GOLDEN = "spec/fixtures/media/golden.sha256"
local PINNED = {
  "PlayerCodex/Media/Logo.tga", "PlayerCodex/Media/Status-Negative.tga", "PlayerCodex/Media/Status-Neutral.tga",
  "PlayerCodex/Media/Status-Positive.tga", "assets/source/codex-icon.png", "assets/source/status-negative.svg",
  "assets/source/status-neutral.svg", "assets/source/status-positive.svg",
}
local REFRESH = "shasum -a 256 assets/source/codex-icon.png assets/source/status-*.svg PlayerCodex/Media/*.tga > " .. GOLDEN

local function readAll(path)
  local f = assert(io.open(path, "rb"))
  local s = f:read("*a")
  f:close()
  return s
end

-- path -> sha256 hex of the file's bytes, by Python's hashlib
local function hashes(paths)
  local cmd = "python3 -I -c " .. q([[
import hashlib, sys
for p in sys.argv[1:]:
    print(hashlib.sha256(open(p, "rb").read()).hexdigest(), p)
]])
  for _, p in ipairs(paths) do cmd = cmd .. " " .. q(p) end
  local code, out = shell.run(cmd)
  assert.equals(0, code, out)
  local map = {}
  for hex, path in out:gmatch("(%x+) ([^\n]+)") do map[path] = hex end
  return map
end

describe("pinned media", function()
  local golden = {}
  for hex, path in readAll(GOLDEN):gmatch("(%x+)  ([^\n]+)") do golden[path] = hex end

  it("lists exactly the four TGAs and the four sources", function()
    local listed = {}
    for path in pairs(golden) do listed[#listed + 1] = path end
    table.sort(listed)
    assert.same(PINNED, listed)
    for _, hex in pairs(golden) do assert.equals(64, #hex) end
  end)

  for _, path in ipairs(PINNED) do
    it(path .. " is the file the golden hash was taken of", function()
      local now = hashes({ path })[path]
      assert(now == golden[path], ("%s changed (sha256 %s, pinned %s). If it was meant to, refresh the pins: %s"):format(
        path, tostring(now), tostring(golden[path]), REFRESH))
    end)
  end

  -- an N x N grid of block means of a TGA: grid[by][bx] = { r, g, b }, 0-based blocks
  local N = 8
  local function grid(t)
    local sum, count = {}, {}
    for by = 0, N - 1 do
      sum[by], count[by] = {}, {}
      for bx = 0, N - 1 do sum[by][bx], count[by][bx] = { 0, 0, 0 }, 0 end
    end
    for y = 0, t.height - 1 do
      local by = math.floor(y * N / t.height)
      for x = 0, t.width - 1 do
        local bx = math.floor(x * N / t.width)
        local r, g, b = t.pixel(x, y)
        local acc = sum[by][bx]
        acc[1], acc[2], acc[3] = acc[1] + r, acc[2] + g, acc[3] + b
        count[by][bx] = count[by][bx] + 1
      end
    end
    for by = 0, N - 1 do
      for bx = 0, N - 1 do
        for c = 1, 3 do sum[by][bx][c] = sum[by][bx][c] / count[by][bx] end
      end
    end
    return sum
  end

  describe("the logo", function()
    local dir
    before_each(function() dir = shell.tmpdir() end)
    after_each(function() shell.rm(dir) end)

    it("has the block-mean colours of the source icon, in the same places", function()
      local code, msg = shell.run("python3 -I tools/png2tga.py assets/source/codex-icon.png " .. q(dir .. "/icon.tga"))
      assert.equals(0, code, msg)
      local want, got = grid(tga.read(dir .. "/icon.tga")), grid(tga.read("PlayerCodex/Media/Logo.tga"))
      for by = 0, N - 1 do
        for bx = 0, N - 1 do
          for c, name in ipairs({ "red", "green", "blue" }) do
            local diff = math.abs(want[by][bx][c] - got[by][bx][c])
            assert(diff <= 4, ("block (%d, %d) %s: source icon %.1f, Logo.tga %.1f"):format(
              bx, by, name, want[by][bx][c], got[by][bx][c]))
          end
        end
      end
    end)

    it("is not symmetric, so the comparison can tell a mirrored logo", function()
      local g = grid(tga.read("PlayerCodex/Media/Logo.tga"))
      local largest = 0
      for by = 0, N - 1 do
        for bx = 0, N - 1 do
          for c = 1, 3 do largest = math.max(largest, math.abs(g[by][bx][c] - g[by][N - 1 - bx][c])) end
        end
      end
      assert.is_true(largest > 20, "the logo's largest left-right block difference is only " .. largest)
    end)
  end)
end)
