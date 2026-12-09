-- ShareWire (Core/ShareWire.lua, TASK-053; share-notes design "The wire"): the messages of a share,
-- pure. A message is "1\t<TYPE>\t<6-letter id>\t<fields>", at most 255 bytes (an addon message's
-- limit). Fields are escaped (\ -> \\, tab -> \t, newline -> \n). A note too long for one NOTE goes
-- as PART pieces of its escaped fields, cut on UTF-8 character bounds, reassembled by the receiver.
-- Loaded with the TOC files up to it: no client, no frame.
local ui = require("spec.helpers.ui")

local FILES = ui.filesBefore("Core/ShareWire.lua")
FILES[#FILES + 1] = "Core/ShareWire.lua"

local NOTE = { name = "Thrall-ArgentDawn", status = "negative", class = "SHAMAN", race = "Orc", level = 60,
  guild = "Horde Elite", comment = "Ninja-looted\tthe chest.\nTwice." }

-- s is whole UTF-8 characters: each lead byte with all its continuation bytes, none left over.
local function wholeChars(s)
  local i = 1
  while i <= #s do
    local b = s:byte(i)
    local n = b < 0x80 and 1 or b >= 0xF0 and 4 or b >= 0xE0 and 3 or b >= 0xC0 and 2 or 0
    if n == 0 or i + n - 1 > #s then return false end
    for j = i + 1, i + n - 1 do
      local c = s:byte(j)
      if c < 0x80 or c > 0xBF then return false end
    end
    i = i + n
  end
  return true
end

describe("ShareWire", function()
  local W
  before_each(function() W = ui.load({ files = FILES }).ShareWire end)

  local function decodeAll(texts)
    local out = {}
    for i, t in ipairs(texts) do out[i] = W.Decode(t) end
    return out
  end

  describe("SW-escape", function()
    it("round-trips tabs, newlines and backslashes", function()
      local s = "a\tb\nc\\d\\t\\\\e"
      assert.equals("a\\tb\\nc\\\\d\\\\t\\\\\\\\e", W.Escape(s))
      assert.equals(s, W.Unescape(W.Escape(s)))
      assert.equals("plain", W.Escape("plain"))
    end)
  end)

  describe("SW-encode", function()
    it("writes an OFFER exactly", function()
      assert.equals("1\tOFFER\tabcdef\t37", W.Encode("OFFER", "abcdef", 37))
      assert.equals("1\tACCEPT\tabcdef", W.Encode("ACCEPT", "abcdef"))
    end)

    it("gives nil for a message over 255 bytes", function()
      assert.is_nil(W.Encode("OFFER", "abcdef", ("9"):rep(250)))
      assert.equals(255, #W.Encode("OFFER", "abcdef", ("9"):rep(255 - #"1\tOFFER\tabcdef\t")))
    end)
  end)

  describe("SW-decode", function()
    it("reads each type's fields", function()
      assert.same({ type = "OFFER", id = "abcdef", fields = { "37" } }, W.Decode("1\tOFFER\tabcdef\t37"))
      assert.same({ type = "ACCEPT", id = "abcdef", fields = {} }, W.Decode("1\tACCEPT\tabcdef"))
      assert.same({ type = "DECLINE", id = "abcdef", fields = {} }, W.Decode("1\tDECLINE\tabcdef"))
      assert.same({ type = "CANCEL", id = "abcdef", fields = {} }, W.Decode("1\tCANCEL\tabcdef"))
      assert.same({ type = "END", id = "abcdef", fields = { "3" } }, W.Decode("1\tEND\tabcdef\t3"))
      local msg = W.Decode(W.NoteMessages("abcdef", 1, 2, NOTE)[1])
      assert.equals("NOTE", msg.type)
      assert.same({ "1", "2", "Thrall-ArgentDawn", "negative", "SHAMAN", "Orc", "60", "Horde Elite", NOTE.comment }, msg.fields)
    end)

    it("refuses another version, an unknown type, a bad id and a wrong field count", function()
      for _, bad in ipairs({ "2\tOFFER\tabcdef\t37", "1\tXYZ\tabcdef\t1", "1\tOFFER\tabcde\t37", "1\tOFFER\tABCDEF\t37",
        "1\tOFFER\tabcdef", "1\tOFFER\tabcdef\t1\t2", "1\tNOTE\tabcdef\t1\t2\tA\tnegative\t\t\t\t", "", "x" }) do
        assert.is_nil(W.Decode(bad), bad)
      end
      assert.is_nil(W.Decode(nil))
      assert.is_nil(W.Decode(42))
    end)
  end)

  describe("SW-note", function()
    it("sends a short note as one NOTE", function()
      local texts = W.NoteMessages("abcdef", 3, 9, NOTE)
      assert.equals(1, #texts)
      assert.is_true(#texts[1] <= 255)
      assert.equals("NOTE", W.Decode(texts[1]).type)
    end)

    it("cuts a long Cyrillic comment into PARTs of at most 255 bytes, on character bounds, that reassemble", function()
      local note = { name = "Jaina-Stormrage", status = "negative", comment = ("Ж"):rep(1000) }
      local texts = W.NoteMessages("abcdef", 1, 1, note)
      assert.is_true(#texts > 1)
      for _, t in ipairs(texts) do
        assert.is_true(#t <= 255, #t)
        local msg = W.Decode(t)
        assert.equals("PART", msg.type)
        local slice = msg.fields[4]
        assert.is_true(wholeChars(slice), "a slice cuts a character")
      end
      local a = W.Assembler("abcdef", 1)
      local got
      for _, msg in ipairs(decodeAll(texts)) do got = a:Add(msg) or got end
      assert.same({ name = "Jaina-Stormrage", status = "negative", comment = ("Ж"):rep(1000) }, got)
      assert.is_true(a:Done())
    end)
  end)

  describe("SW-assemble", function()
    local function parts()
      return decodeAll(W.NoteMessages("abcdef", 1, 2, { name = "Jaina-Stormrage", status = "neutral", comment = ("x"):rep(600) }))
    end

    it("reassembles parts out of order and ignores a duplicate", function()
      local p = parts()
      local a = W.Assembler("abcdef", 2)
      assert.is_nil(a:Add(p[3]))
      assert.is_nil(a:Add(p[1]))
      assert.is_nil(a:Add(p[1])) -- the duplicate: still waiting
      local note = a:Add(p[2])
      assert.equals(("x"):rep(600), note.comment)
      assert.is_false(a:Done())
      assert.equals("Thrall-ArgentDawn", a:Add(decodeAll(W.NoteMessages("abcdef", 2, 2, NOTE))[1]).name)
      assert.is_true(a:Done())
    end)

    it("breaks on a part index past its count, a note past the total, a second note n, or another id", function()
      local a = W.Assembler("abcdef", 2)
      assert.is_false(a:Add({ type = "PART", id = "abcdef", fields = { "1", "4", "3", "x" } }))
      a = W.Assembler("abcdef", 2)
      assert.is_false(a:Add(decodeAll(W.NoteMessages("abcdef", 3, 3, NOTE))[1]))
      a = W.Assembler("abcdef", 2)
      assert.is_false(a:Add(decodeAll(W.NoteMessages("abcdef", 3, 2, NOTE))[1])) -- n past the right total
      a = W.Assembler("abcdef", 2)
      a:Add(decodeAll(W.NoteMessages("abcdef", 1, 2, NOTE))[1])
      assert.is_false(a:Add(decodeAll(W.NoteMessages("abcdef", 1, 2, NOTE))[1]))
      a = W.Assembler("abcdef", 2)
      assert.is_false(a:Add(decodeAll(W.NoteMessages("zzzzzz", 1, 2, NOTE))[1]))
    end)

    -- The offer's count is an upper bound: a recipient's copy leaves out the note about them, so the
    -- notes say the copy's own total, the same in every note, at most the offer's count.
    it("takes a total under the offer's count, the same in every note, and is done after it", function()
      local a = W.Assembler("abcdef", 3)
      assert.equals("Thrall-ArgentDawn", a:Add(decodeAll(W.NoteMessages("abcdef", 1, 2, NOTE))[1]).name)
      assert.is_false(a:Done())
      assert.equals(2, a:Total())
      a:Add(decodeAll(W.NoteMessages("abcdef", 2, 2, NOTE))[1])
      assert.is_true(a:Done())
      a = W.Assembler("abcdef", 3)
      a:Add(decodeAll(W.NoteMessages("abcdef", 1, 2, NOTE))[1])
      assert.is_false(a:Add(decodeAll(W.NoteMessages("abcdef", 2, 3, NOTE))[1])) -- another total
      assert.is_nil(W.Assembler("abcdef", 3):Total())
    end)

    it("is done only once every note of the total has arrived", function()
      local a = W.Assembler("abcdef", 1)
      assert.is_false(a:Done())
      a:Add(decodeAll(W.NoteMessages("abcdef", 1, 1, NOTE))[1])
      assert.is_true(a:Done())
    end)
  end)

  describe("SW-bad-note", function()
    for _, case in ipairs({ { "a status that is none", { status = "evil" } }, { "a level that is no number", { level = "x" } },
      { "a 2000-byte name", { name = ("N"):rep(2000) } }, { "no name", { name = "" } } }) do
      it("breaks on " .. case[1], function()
        local note = {}
        for k, v in pairs(NOTE) do note[k] = v end
        for k, v in pairs(case[2]) do note[k] = v end
        local a = W.Assembler("abcdef", 1)
        local msgs = decodeAll(W.NoteMessages("abcdef", 1, 1, note))
        local result
        for _, m in ipairs(msgs) do
          if m then result = a:Add(m) end
        end
        assert.is_false(result)
      end)
    end
  end)

  describe("SW-id", function()
    it("makes 6 lower-case letters", function()
      for _ = 1, 20 do assert.matches("^%l%l%l%l%l%l$", W.NewId()) end
    end)
  end)
end)
