-- tools/png2tga.py: the stdlib PNG decoder and TGA writer of the media pipeline. The PNG
-- fixtures were written by ffmpeg's encoder (spec/fixtures/media/make-fixtures.sh), which
-- is independent of png2tga; the pixel patterns below restate that script's comment.
local shell = require("spec.helpers.shell")
local tga = require("spec.helpers.tga")

local q = shell.q
local FIX = "spec/fixtures/media/"

local function readBytes(path)
  local f = assert(io.open(path, "rb"))
  local s = f:read("*a")
  f:close()
  return s
end

local function exists(path)
  local f = io.open(path, "rb")
  if f then f:close() end
  return f ~= nil
end

-- The RGBA pattern of make-fixtures.sh, with its six overrides.
local OVER = { ["0,0,1"] = 10, ["1,0,1"] = 15, ["0,1,1"] = 0, ["2,0,2"] = 1, ["3,0,2"] = 3, ["2,1,2"] = 0 }
local function rgbaPattern(x, y)
  local px = { (37 * x + 11 * y) % 256, (5 * x * x + 29 * y) % 256, (255 - 13 * x - 7 * y) % 256, (9 * x * y + 40) % 256 }
  for k = 1, 4 do px[k] = OVER[x .. "," .. y .. "," .. k] or px[k] end
  return px
end
local function rgbPattern(x, y)
  return { (53 * x + 17 * y) % 256, (31 * x + 71 * y) % 256, (7 * x * x + 3 * y + 200) % 256, 255 }
end

local function u32be(s, at)
  local a, b, c, d = s:byte(at, at + 3)
  return ((a * 256 + b) * 256 + c) * 256 + d
end
local function be32(n)
  return string.char(math.floor(n / 16777216) % 256, math.floor(n / 65536) % 256, math.floor(n / 256) % 256, n % 256)
end

-- The chunks of a PNG, as { type, data }, and back to bytes (CRCs zeroed: png2tga
-- does not check them, zlib's own checksum covers the data).
local function chunks(png)
  local out, pos = {}, 9
  while pos + 8 <= #png + 1 do
    local len = u32be(png, pos)
    out[#out + 1] = { type = png:sub(pos + 4, pos + 7), data = png:sub(pos + 8, pos + 7 + len) }
    pos = pos + 12 + len
  end
  return out
end
local function build(list)
  local parts = { "\137PNG\r\n\26\n" }
  for _, c in ipairs(list) do parts[#parts + 1] = be32(#c.data) .. c.type .. c.data .. "\0\0\0\0" end
  return table.concat(parts)
end

-- Writes a PNG of w x h zero pixels (colour type 6, or 2 for RGB; filter None) to path.
local function zeroPng(path, w, h, ctype)
  local code, msg = shell.run("python3 -I -c " .. q([[
import struct, sys, zlib
w, h, ct = int(sys.argv[2]), int(sys.argv[3]), int(sys.argv[4])
def chunk(k, b): return struct.pack(">I", len(b)) + k + b + b"\0\0\0\0"
raw = (b"\0" + bytes(w * (4 if ct == 6 else 3))) * h
png = b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", struct.pack(">IIBBBBB", w, h, 8, ct, 0, 0, 0)) \
    + chunk(b"IDAT", zlib.compress(raw)) + chunk(b"IEND", b"")
open(sys.argv[1], "wb").write(png)
]]) .. " " .. q(path) .. " " .. w .. " " .. h .. " " .. (ctype or 6))
  assert.equals(0, code, msg)
end

describe("png2tga", function()
  local dir
  before_each(function() dir = shell.tmpdir() end)
  after_each(function() shell.rm(dir) end)

  local function run(input, output)
    return shell.run("python3 -I tools/png2tga.py " .. q(input) .. " " .. q(output))
  end

  local function convert(input)
    local out = dir .. "/out.tga"
    local code, msg = run(input, out)
    assert.equals(0, code, msg)
    return readBytes(out)
  end

  describe("decoding", function()
    it("uses fixtures with the filters they are named for", function()
      local code, out = shell.run([[python3 -I -c '
import struct, sys, zlib
for f in sys.argv[1:]:
    d = open(f, "rb").read(); pos = 8; idat = b""
    while pos < len(d):
        n, = struct.unpack(">I", d[pos:pos + 4]); k = d[pos + 4:pos + 8]; b = d[pos + 8:pos + 8 + n]; pos += 12 + n
        if k == b"IHDR": w, h, _, ct = struct.unpack(">IIBB", b[:10])
        if k == b"IDAT": idat += b
    raw = zlib.decompress(idat); stride = w * (4 if ct == 6 else 3) + 1
    print(f.split("/")[-1], ct, ",".join(str(x) for x in sorted(set(raw[y * stride] for y in range(h)))))
' ]] .. FIX .. "rgba-none.png " .. FIX .. "rgba-sub.png " .. FIX .. "rgba-up.png " .. FIX .. "rgba-avg.png "
        .. FIX .. "rgba-paeth.png " .. FIX .. "rgb-paeth.png")
      assert.equals(0, code, out)
      assert.equals(table.concat({ "rgba-none.png 6 0", "rgba-sub.png 6 1", "rgba-up.png 6 1,2",
        "rgba-avg.png 6 1,3", "rgba-paeth.png 6 1,4", "rgb-paeth.png 2 1,4" }, "\n") .. "\n", out)
    end)

    for _, filter in ipairs({ "none", "sub", "up", "avg", "paeth" }) do
      it("decodes the RGBA " .. filter .. " filter exactly", function()
        local t = tga.parse(convert(FIX .. "rgba-" .. filter .. ".png"))
        assert.equals(0, t.idLength)
        assert.equals(0, t.colorMapType)
        assert.equals(2, t.imageType)
        assert.same({ 0, 0, 0 }, { t.colorMapFirst, t.colorMapLength, t.colorMapDepth })
        assert.same({ 0, 0 }, { t.xOrigin, t.yOrigin })
        assert.equals(8, t.width)
        assert.equals(6, t.height)
        assert.equals(32, t.bpp)
        assert.equals(0x28, t.descriptor)
        assert.equals(18 + 8 * 6 * 4, t.size)
        for y = 0, 5 do
          for x = 0, 7 do
            assert.same(rgbaPattern(x, y), { t.pixel(x, y) }, ("pixel %d,%d"):format(x, y))
          end
        end
      end)
    end

    it("decodes RGB with alpha 255", function()
      local t = tga.parse(convert(FIX .. "rgb-paeth.png"))
      assert.equals(5, t.width)
      assert.equals(3, t.height)
      assert.equals(18 + 5 * 3 * 4, t.size)
      for y = 0, 2 do
        for x = 0, 4 do
          assert.same(rgbPattern(x, y), { t.pixel(x, y) }, ("pixel %d,%d"):format(x, y))
        end
      end
    end)

    it("reads image data split over several IDAT chunks", function()
      local want = convert(FIX .. "rgba-paeth.png")
      local list, split = chunks(readBytes(FIX .. "rgba-paeth.png")), {}
      for _, c in ipairs(list) do
        if c.type == "IDAT" then
          local half = math.floor(#c.data / 2)
          split[#split + 1] = { type = "IDAT", data = c.data:sub(1, half) }
          split[#split + 1] = { type = "IDAT", data = c.data:sub(half + 1) }
        else
          split[#split + 1] = c
        end
      end
      local n = 0
      for _, c in ipairs(split) do if c.type == "IDAT" then n = n + 1 end end
      assert.equals(2, n)
      shell.write(dir .. "/split.png", build(split))
      assert.equals(want, convert(dir .. "/split.png"))
    end)

    it("skips other chunks", function()
      local want = convert(FIX .. "rgba-paeth.png")
      local list, out = chunks(readBytes(FIX .. "rgba-paeth.png")), {}
      for _, c in ipairs(list) do
        if c.type == "IDAT" then out[#out + 1] = { type = "tEXt", data = "Comment\0x" } end
        out[#out + 1] = c
      end
      shell.write(dir .. "/text.png", build(out))
      assert.equals(want, convert(dir .. "/text.png"))
    end)

    it("stops at IEND: chunks after it are ignored", function()
      local want = convert(FIX .. "rgba-paeth.png")
      local list = chunks(readBytes(FIX .. "rgba-paeth.png"))
      -- a second IHDR of another size after IEND would change the result if it were read
      list[#list + 1] = { type = "IHDR", data = list[1].data:sub(1, 7) .. "\9" .. list[1].data:sub(9) }
      shell.write(dir .. "/after.png", build(list))
      assert.equals(want, convert(dir .. "/after.png"))
    end)

    it("converts the largest size it takes, 4096 pixels a side", function()
      zeroPng(dir .. "/wide.png", 4096, 1, 6)
      local t = tga.parse(convert(dir .. "/wide.png"))
      assert.same({ 4096, 1 }, { t.width, t.height })
      zeroPng(dir .. "/tall.png", 1, 4096, 2)
      t = tga.parse(convert(dir .. "/tall.png"))
      assert.same({ 1, 4096 }, { t.width, t.height })
      assert.equals(255, t.alpha(0, 4095))
    end)

    it("is deterministic", function()
      assert.equals(convert(FIX .. "rgba-avg.png"), convert(FIX .. "rgba-avg.png"))
    end)
  end)

  describe("refusals", function()
    -- png2tga exits 1, says why on a "png2tga: " line and writes no output file.
    local function refuses(input, reason)
      local out = dir .. "/out.tga"
      local code, msg = run(input, out)
      assert.equals(1, code, msg)
      assert.matches("png2tga: ", msg, 1, true)
      assert.is_nil(msg:find("Traceback", 1, true), msg)
      if reason then assert.matches(reason, msg, 1, true) end
      assert.is_false(exists(out))
    end

    -- rgba-sub.png with byte `at` (1-based) replaced. IHDR data: width 17-20, height
    -- 21-24, bit depth 25, colour type 26, interlace 29.
    local function patched(at, value)
      local png = readBytes(FIX .. "rgba-sub.png")
      local path = dir .. "/patched.png"
      shell.write(path, png:sub(1, at - 1) .. string.char(value) .. png:sub(at + 1))
      return path
    end

    it("refuses a file that is not a PNG", function()
      refuses(patched(1, 0x88), "not a PNG")
    end)

    it("refuses a 16-bit image", function()
      refuses(patched(25, 16), "8-bit RGB or RGBA")
    end)

    it("refuses a palette image and a grey image", function()
      refuses(patched(26, 3), "8-bit RGB or RGBA")
      refuses(patched(26, 0), "8-bit RGB or RGBA")
    end)

    it("refuses an interlaced image", function()
      refuses(patched(29, 1), "interlaced")
    end)

    it("refuses a PNG without IDAT", function()
      local out = {}
      for _, c in ipairs(chunks(readBytes(FIX .. "rgba-sub.png"))) do
        if c.type ~= "IDAT" then out[#out + 1] = c end
      end
      shell.write(dir .. "/noidat.png", build(out))
      refuses(dir .. "/noidat.png", "no IDAT")
    end)

    it("refuses image data with more rows than the header says", function()
      refuses(patched(24, 5), "wrong size")
    end)

    it("refuses a bad filter type", function()
      local code, msg = shell.run("python3 -I -c " .. q([[
import struct, sys, zlib
def chunk(k, b): return struct.pack(">I", len(b)) + k + b + b"\0\0\0\0"
row = bytes([5, 1, 2, 3, 4, 5, 6, 7, 8])
png = b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", struct.pack(">IIBBBBB", 2, 1, 8, 6, 0, 0, 0)) \
    + chunk(b"IDAT", zlib.compress(row)) + chunk(b"IEND", b"")
open(sys.argv[1], "wb").write(png)
]]) .. " " .. q(dir .. "/filter5.png"))
      assert.equals(0, code, msg)
      refuses(dir .. "/filter5.png", "bad filter type 5")
    end)

    it("refuses image data with fewer rows than the header says", function()
      refuses(patched(24, 7), "wrong size")
    end)

    -- rgba-sub.png with the chunk list changed by fn
    local function rebuilt(name, fn)
      local list = chunks(readBytes(FIX .. "rgba-sub.png"))
      shell.write(dir .. "/" .. name, build(fn(list) or list))
      return dir .. "/" .. name
    end
    local function idat(list)
      for _, c in ipairs(list) do if c.type == "IDAT" then return c end end
    end

    it("refuses a PNG without IHDR", function()
      refuses(rebuilt("noihdr.png", function(list) table.remove(list, 1) end), "no IHDR")
    end)

    it("refuses an IHDR shorter or longer than 13 bytes, with a reason and no traceback", function()
      refuses(rebuilt("shortihdr.png", function(list) list[1].data = list[1].data:sub(1, 12) end), "bad IHDR")
      refuses(rebuilt("longihdr.png", function(list) list[1].data = list[1].data .. "\0" end), "bad IHDR")
    end)

    it("refuses a side of 0 and a side over 4096", function()
      refuses(patched(20, 0), "unsupported size") -- width 8 -> 0
      refuses(patched(24, 0), "unsupported size") -- height 6 -> 0
      zeroPng(dir .. "/wide.png", 4097, 1, 6)
      refuses(dir .. "/wide.png", "unsupported size")
      zeroPng(dir .. "/tall.png", 1, 4097, 6)
      refuses(dir .. "/tall.png", "unsupported size")
    end)

    it("refuses damaged image data: a wrong zlib checksum", function()
      local path = rebuilt("adler.png", function(list)
        local c = idat(list)
        c.data = c.data:sub(1, -2) .. string.char((c.data:byte(-1) + 1) % 256)
      end)
      refuses(path, "damaged image data")
    end)

    it("refuses damaged image data: a zlib stream cut short", function()
      local path = rebuilt("cut.png", function(list)
        local c = idat(list)
        c.data = c.data:sub(1, -5) -- without the checksum
      end)
      refuses(path, "damaged image data")
    end)

    it("refuses data that inflates past what the header says, without inflating it", function()
      -- 200 MB of zeros in a 2x1 image: a bomb; the decoder may hold only the header's size
      local code, out = shell.run("python3 -I -c " .. q([[
import struct, sys, tracemalloc, zlib
sys.dont_write_bytecode = True  # no tools/__pycache__
sys.path.insert(0, sys.argv[1])
import png2tga
def chunk(k, b): return struct.pack(">I", len(b)) + k + b + b"\0\0\0\0"
c, z = zlib.compressobj(), b""
for _ in range(200): z += c.compress(bytes(1 << 20))
z += c.flush()
png = b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", struct.pack(">IIBBBBB", 2, 1, 8, 6, 0, 0, 0)) \
    + chunk(b"IDAT", z) + chunk(b"IEND", b"")
tracemalloc.start()
try:
    png2tga.decode(png)
    print("decoded")
except png2tga.Bad as e:
    print("refused: %s" % e)
print("peak", tracemalloc.get_traced_memory()[1])
]]) .. " " .. q(shell.ROOT .. "/tools"))
      assert.equals(0, code, out)
      assert.matches("refused: image data has the wrong size", out, 1, true)
      assert.is_true(tonumber(out:match("peak (%d+)")) < 1000000, out)
    end)

    it("refuses a file cut inside a chunk's data", function()
      shell.write(dir .. "/short.png", readBytes(FIX .. "rgba-sub.png"):sub(1, 45))
      refuses(dir .. "/short.png", "truncated chunk")
    end)

    it("refuses a file cut inside a chunk header", function()
      shell.write(dir .. "/short.png", readBytes(FIX .. "rgba-sub.png"):sub(1, 40))
      refuses(dir .. "/short.png", "no IDAT")
    end)

    it("refuses a missing input file", function()
      refuses(dir .. "/missing.png")
    end)

    it("exits 2 with its usage for bad arguments", function()
      local code, msg = shell.run("python3 -I tools/png2tga.py")
      assert.equals(2, code, msg)
      assert.matches("usage", msg, 1, true)
      code, msg = shell.run("python3 -I tools/png2tga.py " .. q(FIX .. "rgba-sub.png"))
      assert.equals(2, code, msg)
      assert.matches("usage", msg, 1, true)
      code, msg = shell.run("python3 -I tools/png2tga.py " .. q(FIX .. "rgba-sub.png") .. " " .. q(dir .. "/out.tga") .. " extra")
      assert.equals(2, code, msg)
      assert.matches("usage", msg, 1, true)
      assert.is_false(exists(dir .. "/out.tga"))
    end)
  end)

  describe("writing the output", function()
    local IN = FIX .. "rgba-sub.png"
    local function names(d)
      local code, out = shell.run("ls -A " .. q(d))
      assert.equals(0, code, out)
      local list = {}
      for n in out:gmatch("[^\n]+") do list[#list + 1] = n end
      table.sort(list)
      return list
    end

    it("leaves only the output file in its directory", function()
      convert(IN)
      assert.same({ "out.tga" }, names(dir))
    end)

    it("replaces an existing output file", function()
      shell.write(dir .. "/out.tga", "old")
      assert.equals(18 + 8 * 6 * 4, #convert(IN))
    end)

    it("says why it cannot write, without a traceback, when the directory is missing", function()
      local code, msg = run(IN, dir .. "/nope/out.tga")
      assert.equals(1, code, msg)
      assert.matches("png2tga: ", msg, 1, true)
      assert.matches("No such file or directory", msg, 1, true)
      assert.is_nil(msg:find("Traceback", 1, true), msg)
    end)

    it("says why it cannot write, and leaves nothing behind, when the output is a directory", function()
      assert.equals(0, (shell.run("mkdir " .. q(dir .. "/out.tga"))))
      local code, msg = run(IN, dir .. "/out.tga")
      assert.equals(1, code, msg)
      assert.matches("png2tga: ", msg, 1, true)
      assert.is_nil(msg:find("Traceback", 1, true), msg)
      assert.same({ "out.tga" }, names(dir))
      assert.same({}, names(dir .. "/out.tga"))
    end)

    it("replaces a symlink at the output path instead of writing through it", function()
      shell.write(dir .. "/precious", "do not touch")
      assert.equals(0, (shell.run("ln -s precious " .. q(dir .. "/out.tga"))))
      assert.equals(18 + 8 * 6 * 4, #convert(IN))
      assert.equals("do not touch", readBytes(dir .. "/precious"))
      assert.equals(1, shell.run("test -L " .. q(dir .. "/out.tga")))
    end)

    it("refuses to write through a symlink planted at its temp name", function()
      shell.write(dir .. "/precious", "do not touch")
      assert.equals(0, (shell.run("ln -s precious " .. q(dir .. "/out.tga.tmp4242"))))
      local code, msg = shell.run("python3 -I -c " .. q([==[
import os, sys
sys.dont_write_bytecode = True  # no tools/__pycache__
sys.path.insert(0, sys.argv[1])
import png2tga
os.getpid = lambda: 4242
sys.exit(png2tga.main(["png2tga", sys.argv[2], sys.argv[3]]))
]==]) .. " " .. q(shell.ROOT .. "/tools") .. " " .. q(IN) .. " " .. q(dir .. "/out.tga"))
      assert.equals(1, code, msg)
      assert.matches("File exists", msg, 1, true)
      assert.equals("do not touch", readBytes(dir .. "/precious"))
      assert.is_false(exists(dir .. "/out.tga"))
      assert.equals(0, shell.run("test -L " .. q(dir .. "/out.tga.tmp4242")))
    end)

    it("writes the file with the default permissions, not a private temp file's", function()
      local code, msg = shell.run("umask 022; python3 -I tools/png2tga.py " .. q(IN) .. " " .. q(dir .. "/out.tga")
        .. " && python3 -I -c 'import os, sys; print(oct(os.stat(sys.argv[1]).st_mode & 0o777))' " .. q(dir .. "/out.tga"))
      assert.equals(0, code, msg)
      assert.matches("0o644", msg, 1, true)
    end)
  end)
end)
