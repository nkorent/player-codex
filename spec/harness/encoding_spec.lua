-- The C_EncodingUtil fake (spec/helpers/encoding.lua, wired by spec/helpers/apis.lua; TASK-058): real CBOR
-- against RFC 8949 Appendix A's vectors, a compression that round-trips, expands repeated bytes and fails
-- on garbage, and the env's knobs.
local enc = require("spec.helpers.encoding")
local ui = require("spec.helpers.ui")

local function hex(s) return (s:gsub(".", function(c) return ("%02x"):format(c:byte()) end)) end
local function unhex(h) return (h:gsub("%x%x", function(x) return string.char(tonumber(x, 16)) end)) end

describe("the C_EncodingUtil fake", function()
  describe("CB-cbor", function()
    local ENCODE = {
      { 0, "00" }, { 1, "01" }, { 10, "0a" }, { 23, "17" }, { 24, "1818" }, { 25, "1819" }, { 100, "1864" },
      { 1000, "1903e8" }, { 1000000, "1a000f4240" }, { 1000000000000, "1b000000e8d4a51000" },
      { -1, "20" }, { -10, "29" }, { -100, "3863" }, { -1000, "3903e7" },
      { 1.1, "fb3ff199999999999a" }, { 1.0e+300, "fb7e37e43c8800759c" }, { -4.1, "fbc010666666666666" },
      { false, "f4" }, { true, "f5" },
      { "", "60" }, { "a", "6161" }, { "IETF", "6449455446" }, { "\195\188", "62c3bc" },
      { { 1, 2, 3 }, "83010203" }, { { 1, { 2, 3 }, { 4, 5 } }, "8301820203820405" }, { {}, "a0" },
    }
    for _, case in ipairs(ENCODE) do
      it("encodes " .. tostring(case[1]) .. " as " .. case[2], function()
        assert.equals(case[2], hex(enc.SerializeCBOR(case[1])))
      end)
    end

    it("encodes nil as null", function() assert.equals("f6", hex(enc.SerializeCBOR(nil))) end)

    local DECODE = {
      { "f90000", 0.0 }, { "f93c00", 1.0 }, { "f97bff", 65504.0 }, { "fa47c35000", 100000.0 },
      { "fb3ff199999999999a", 1.1 }, { "80", {} }, { "a0", {} }, { "4401020304", "\1\2\3\4" },
      { "a26161016162820203", { a = 1, b = { 2, 3 } } }, { "f6", nil }, { "3903e7", -1000 },
    }
    for _, case in ipairs(DECODE) do
      it("decodes " .. case[1], function()
        assert.same(case[2], enc.DeserializeCBOR(unhex(case[1])))
      end)
    end

    it("round-trips a DATA-shaped table", function()
      local t = { author = "abcdefgh", name = "Mirela", lane = "open", from = 0, to = 3,
        notes = { { key = "ninjaboy", name = "Ninjaboy", status = "negative", comment = "ninja\0na\1Onyxiji é", level = 60,
          counter = 3, edited = 1766900000.5 } }, gone = { goodguy = 2 } }
      assert.same(t, enc.DeserializeCBOR(enc.SerializeCBOR(t)))
    end)

    for _, bad in ipairs({ "", "ff", "83 01", "01 02", "62 61", "1b 00 00", "a1 01", "c1 00", "fc",
      ("81"):rep(70) .. "00" }) do
      it("raises on the malformed " .. bad, function()
        local ok, err = pcall(enc.DeserializeCBOR, unhex(bad:gsub(" ", "")))
        assert.is_false(ok)
        assert.equals("Failed to deserialize CBOR", err)
      end)
    end

    for _, case in ipairs({ { "a function", function() end }, { "NaN", 0 / 0 }, { "an infinity", 1 / 0 },
      { "a coroutine", coroutine.create(function() end) } }) do
      it("raises on " .. case[1], function()
        assert.is_false((pcall(enc.SerializeCBOR, { x = case[2] })))
      end)
    end

    it("raises on a table that holds itself, and encodes a table shared twice", function()
      local t = {}
      t.self = t
      assert.is_false((pcall(enc.SerializeCBOR, t)))
      local u = { 1 }
      assert.same({ { 1 }, { 1 } }, enc.DeserializeCBOR(enc.SerializeCBOR({ u, u })))
    end)
  end)

  describe("CB-compress", function()
    it("round-trips any bytes", function()
      for _, s in ipairs({ "x", "abcc", ("ab"):rep(300), "\0\1\2\255" .. ("z"):rep(500) .. "q", string.rep("\0", 1000) }) do
        assert.equals(s, enc.DecompressString(enc.CompressString(s)))
      end
    end)

    it("shrinks repeated bytes a lot: 600 KB of one letter is under 10 KB", function()
      local c = enc.CompressString(("a"):rep(600 * 1024))
      assert.is_true(#c < 10 * 1024, #c)
    end)

    it("grows other text by at most 1/128 and the 10-byte frame", function()
      local s = {}
      for i = 1, 3000 do s[i] = string.char(i % 251) end
      s = table.concat(s)
      assert.is_true(#enc.CompressString(s) <= #s + math.ceil(#s / 128) + 10)
    end)

    for _, case in ipairs({ { "garbage", "hello world" }, { "a short frame", "PB" } }) do
      it("raises on " .. case[1], function()
        local ok, err = pcall(enc.DecompressString, case[2])
        assert.is_false(ok)
        assert.equals("Decompression failed", err)
      end)
    end

    it("raises on one changed byte", function()
      local c = enc.CompressString(("hello"):rep(20))
      local bad = c:sub(1, 8) .. string.char((c:byte(9) + 1) % 256) .. c:sub(10)
      assert.is_false((pcall(enc.DecompressString, bad)))
    end)
  end)

  describe("CB-env", function()
    local env, fake
    before_each(function()
      local _
      _, env, fake = ui.load({ files = {}, strict_safe = false })
    end)

    it("installs the four calls and the enums", function()
      local E = env.C_EncodingUtil
      local s = E.CompressString(E.SerializeCBOR({ 1, "a" }), env.Enum.CompressionMethod.Deflate)
      assert.same({ 1, "a" }, E.DeserializeCBOR(E.DecompressString(s, env.Enum.CompressionMethod.Deflate)))
    end)

    it("encodingErrors makes every call raise; decompressNil makes a bad DecompressString return nil", function()
      fake.encodingErrors = true
      assert.is_false((pcall(env.C_EncodingUtil.SerializeCBOR, 1)))
      fake.encodingErrors = false
      assert.is_false((pcall(env.C_EncodingUtil.DecompressString, "garbage")))
      fake.decompressNil = true
      assert.is_nil(env.C_EncodingUtil.DecompressString("garbage"))
      assert.equals("x", env.C_EncodingUtil.DecompressString(env.C_EncodingUtil.CompressString("x")))
    end)
  end)
end)
