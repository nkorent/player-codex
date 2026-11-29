-- Names (DR-004) on its own: pure, with the form, the player's realm and the
-- readability check injected through Names.Init. Every key result is checked as a
-- pair: assert.equals(false, nil) fails, so a no-key result must be exactly nil, false.
local addon = require("spec.helpers.addon")
local secret = require("spec.helpers.secret")

-- { input, key, hasSecondPart }: the Forever form
local FOREVER = {
  { "Thrall Doomhammer", "thrall doomhammer", true },
  { "Thrall-Doomhammer", "thrall doomhammer", true },
  { "thrall doomhammer", "thrall doomhammer", true },
  { "THRALL-DOOMHAMMER", "thrall doomhammer", true },
  { "  Thrall   Doomhammer  ", "thrall doomhammer", true },
  { "Thrall - Doomhammer", "thrall doomhammer", true },
  { "Thrall--Doomhammer", "thrall doomhammer", true },
  { "Thrall -- Doomhammer", "thrall doomhammer", true },
  { "Thrall\tDoomhammer", "thrall doomhammer", true },
  { "Thrall\nDoomhammer\n", "thrall doomhammer", true },
  { "\rThrall\r\fDoomhammer\v", "thrall doomhammer", true },
  { "-Thrall-Doomhammer-", "thrall doomhammer", true },
  { "Thrall", "thrall", false },
  { "A", "a", false },
  { "A B", "a b", true },
  { "Thrall_Doomhammer", "thrall_doomhammer", false },
  { "Thrall_Doomhammer Jr", "thrall_doomhammer jr", true },
  { "  Thrall  ", "thrall", false },
  { "Thrall-", "thrall", false },
  { "-Thrall", "thrall", false },
  { "Thrall - ", "thrall", false },
  { "\tThrall\t", "thrall", false },
  { "Thrall Doom-Hammer", "thrall doom hammer", true },
  { "Thrall Doom Hammer", "thrall doom hammer", true },
  { "O'Brien Smith", "o'brien smith", true },
  { "Dr. Who", "dr. who", true },
  { "Thrall2 Doomhammer", "thrall2 doomhammer", true },
  { "ÉLUNE DUPRÉ", "élune dupré", true },
  { "Élune Dupré", "élune dupré", true },
  { "Ästrid Øberg", "ästrid øberg", true },
  { "WEIß GROß", "weiß groß", true },
  { "ТРАЛЛ МОЛОТРОК", "тралл молотрок", true },
  { "Ёжик-Сидоров", "ёжик сидоров", true },
  { "Тралл-Doomhammer", "тралл doomhammer", true },
  { "玩家 名字", "玩家 名字", true },
}
local FOREVER_NONE = { "", "   ", "\t\n", "-", "- -", "--", " - " }
-- { input, key }: the realm form, player's realm "Kazzak"; hasSecondPart is always true
local REALM = {
  { "Thrall-Kazzak", "thrall-kazzak" },
  { "thrall-kazzak", "thrall-kazzak" },
  { "THRALL-KAZZAK", "thrall-kazzak" },
  { "Thrall", "thrall-kazzak" },
  { "  Thrall  ", "thrall-kazzak" },
  { "Thrall-", "thrall-kazzak" },
  { "Thrall - ", "thrall-kazzak" },
  { "Thrall - Kazzak", "thrall-kazzak" },
  { "Thrall--Kazzak", "thrall-kazzak" },
  { "Thrall-Kazzak-", "thrall-kazzak" },
  { "Thrall-Argent Dawn", "thrall-argentdawn" },
  { "Thrall-ArgentDawn", "thrall-argentdawn" },
  { "Thrall-argent  dawn", "thrall-argentdawn" },
  { "Thrall-Argent-Dawn", "thrall-argentdawn" },
  { "Thrall-Argent\tDawn", "thrall-argentdawn" },
  { "Thrall-Argent\r\f\vDawn", "thrall-argentdawn" },
  { "Thrall-Area 52", "thrall-area52" },
  { "Thrall-Azjol-Nerub", "thrall-azjolnerub" },
  { "Thrall-Azjol Nerub", "thrall-azjolnerub" },
  { "Thrall-Mal'Ganis", "thrall-mal'ganis" },
  { "Thrall-Dr. Boom", "thrall-drboom" },
  { "Thrall-Dr.Boom", "thrall-drboom" },
  { "Thrall-Chants Éternels", "thrall-chantséternels" },
  { "Thrall-Pozzo dell'Eternità", "thrall-pozzodell'eternità" },
  { "ТРАЛЛ-Гордунни", "тралл-гордунни" },
  { "Тралл-Свежеватель Душ", "тралл-свежевательдуш" },
  { "Ëlune-Kazzak", "ëlune-kazzak" },
  { "Weiß-Kazzak", "weiß-kazzak" },
  { "玩家-阿薩斯", "玩家-阿薩斯" },
}
local REALM_NONE = {
  "", "   ", "-", "--", "-Kazzak", " -Kazzak", "Thrall Doomhammer", "Thrall Doomhammer-Kazzak", "Thrall\tX-Kazzak",
  "A B", "A B-Kazzak", "A\nB", "A\rB", "A\fB-Kazzak", "A\vB",
}
-- { label, value }: nil gets its own explicit case
local NOT_STRINGS = { { "a number", 42 }, { "true", true }, { "a table", {} }, { "a function", function() end } }
-- { linkData, the name Key gets (nil: no key) }
local LINKS = {
  { "player:Thrall-Doomhammer", "Thrall-Doomhammer" },
  { "player:Thrall Doomhammer:1234:GUILD:", "Thrall Doomhammer" },
  { "player:Thrall-Kazzak:1234:WHISPER:THRALL-KAZZAK", "Thrall-Kazzak" },
  { "player:Thrall:0:0:", "Thrall" },
  { "player:Thrall", "Thrall" },
  { "player:Thrall:", "Thrall" },
  { "player::1234", nil }, { "player:", nil }, { "player", nil }, { "", nil },
  { "playerCommunity:Thrall:1:2:3:4", nil }, { "playerGM:Thrall", nil }, { "BNplayer:Thrall:5:0:0:", nil },
  { "Player:Thrall", nil }, { "PLAYER:Thrall", nil }, { "pLAYER:Thrall", nil }, { " player:Thrall", nil }, { "|Hplayer:Thrall|h[Thrall]|h", nil }, { "item:1234", nil },
}

local ns, env, calls, Names, Util
local realmCalls, ownRealm
local function playerRealm()
  realmCalls = realmCalls + 1
  return ownRealm
end
local function forever() assert.is_true(Names.Init({ surnames = true, canRead = ns.Guard.CanRead })) end
local function realmForm(realm)
  ownRealm = realm
  assert.is_true(Names.Init({ surnames = false, playerRealm = playerRealm, canRead = ns.Guard.CanRead }))
end
local function pack(...) return { n = select("#", ...), ... } end

-- The pair (key, hasSecondPart) is exactly (key, has).
local function keyed(key, has, gotKey, gotHas)
  assert.equals(key, gotKey)
  assert.equals(has, gotHas)
end
local function noKey(...)
  local r = pack(...)
  assert.is_nil(r[1])
  assert.is_false(r[2])
end
-- Runs fn(form) once in the Forever form and once in the realm form (own realm Kazzak).
local function bothForms(fn)
  forever()
  fn("forever")
  realmForm("Kazzak")
  fn("realm")
end

describe("Names", function()
  before_each(function()
    ns, env = addon.load({ "Core/Util.lua", "Core/Guard.lua", "Core/Names.lua" })
    calls = secret.install(env)
    Names, Util = ns.Names, ns.Util
    realmCalls, ownRealm = 0, "Kazzak"
  end)

  describe("before Init (an unsupported client)", function()
    it("keys nothing", function()
      noKey(Names.Key("Thrall Doomhammer"))
      noKey(Names.FromParts("Thrall", "Doomhammer"))
      noKey(Names.FromChatSender("Thrall"))
      noKey(Names.FromLink("player:Thrall"))
      assert.is_nil(Names.Display("Thrall"))
      assert.equals(0, Names.MemoCount())
    end)
  end)

  describe("Init", function()
    local f = function() return true end

    it("accepts the Forever form with canRead alone", function()
      assert.is_true(Names.Init({ surnames = true, canRead = f }))
      keyed("thrall doomhammer", true, Names.Key("Thrall-Doomhammer"))
    end)

    it("accepts the realm form with canRead and playerRealm, surnames false or absent", function()
      assert.is_true(Names.Init({ surnames = false, canRead = f, playerRealm = playerRealm }))
      keyed("thrall-kazzak", true, Names.Key("Thrall"))
      assert.is_true(Names.Init({ canRead = f, playerRealm = playerRealm }))
      keyed("thrall-draenor", true, Names.Key("Thrall-Draenor"))
    end)

    for _, case in ipairs({ { "a string", "x" }, { "a number", 42 }, { "true", true } }) do
      it("refuses opts that are " .. case[1] .. ", not a table", function()
        assert.is_false(Names.Init(case[2]))
      end)
    end

    it("refuses nil opts and no opts at all", function()
      assert.is_false(Names.Init(nil))
      assert.is_false(Names.Init())
    end)

    it("refuses opts without a canRead function, and then keys nothing", function()
      assert.is_false(Names.Init({ surnames = true }))
      noKey(Names.Key("Thrall"))
      assert.is_false(Names.Init({ surnames = true, canRead = "yes" }))
      noKey(Names.Key("Thrall"))
      assert.is_false(Names.Init({ playerRealm = playerRealm }))
      noKey(Names.Key("Thrall"))
    end)

    it("refuses the realm form without a playerRealm function", function()
      assert.is_false(Names.Init({ canRead = f }))
      assert.is_false(Names.Init({ canRead = f, surnames = false }))
      assert.is_false(Names.Init({ canRead = f, playerRealm = "Kazzak" }))
      noKey(Names.Key("Thrall-Kazzak"))
    end)

    it("picks the Forever form only for surnames == true", function()
      assert.is_true(Names.Init({ surnames = "yes", canRead = f, playerRealm = playerRealm }))
      keyed("thrall-kazzak", true, Names.Key("Thrall-Kazzak"))
      assert.is_false(Names.Init({ surnames = 1, canRead = f }))
      noKey(Names.Key("Thrall Doomhammer"))
    end)

    it("leaves Names keying nothing after a failed Init", function()
      forever()
      keyed("thrall doomhammer", true, Names.Key("Thrall Doomhammer"))
      assert.is_false(Names.Init({}))
      noKey(Names.Key("Thrall Doomhammer"))
      noKey(Names.Key("Jaina Proudmoore"))
      assert.is_nil(Names.Display("Thrall Doomhammer"))
      assert.equals(0, Names.MemoCount())
    end)

    it("clears the memo", function()
      forever()
      keyed("thrall kazzak", true, Names.Key("Thrall-Kazzak"))
      assert.equals(1, Names.MemoCount())
      realmForm("Kazzak")
      assert.equals(0, Names.MemoCount())
      keyed("thrall-kazzak", true, Names.Key("Thrall-Kazzak"))
    end)

    it("uses the playerRealm and canRead of the latest Init", function()
      realmForm("Kazzak")
      keyed("thrall-kazzak", true, Names.Key("Thrall"))
      assert.is_true(Names.Init({ playerRealm = function() return "Draenor" end, canRead = ns.Guard.CanRead }))
      keyed("thrall-draenor", true, Names.Key("Thrall"))
      assert.is_true(Names.Init({ surnames = true, canRead = function(v) return v ~= "Thrall" end }))
      noKey(Names.Key("Thrall"))
    end)
  end)

  describe("Key, Forever form", function()
    before_each(forever)

    for _, row in ipairs(FOREVER) do
      it(("keys %q as %q, hasSecondPart %s"):format(row[1], row[2], tostring(row[3])), function()
        keyed(row[2], row[3], Names.Key(row[1]))
      end)
    end

    for _, s in ipairs(FOREVER_NONE) do
      it(("gives no key for the blank or separator-only %q"):format(s), function()
        noKey(Names.Key(s))
      end)
    end

    it("gives no key for nil, without error", function()
      noKey(Names.Key(nil))
      noKey(Names.Key())
    end)

    for _, case in ipairs(NOT_STRINGS) do
      it("gives no key for " .. case[1] .. ", without error", function()
        assert.has_no.errors(function() noKey(Names.Key(case[2])) end)
      end)
    end

    it("acceptance: Key(\"Thrall-Doomhammer\") == Key(\"thrall doomhammer\")", function()
      assert.equals(Names.Key("thrall doomhammer"), Names.Key("Thrall-Doomhammer"))
      assert.is_string(Names.Key("Thrall-Doomhammer"))
    end)

    it("acceptance: Key(\"Thrall\") has hasSecondPart == false", function()
      local key, has = Names.Key("Thrall")
      assert.equals("thrall", key)
      assert.is_false(has)
    end)

    it("takes a realm-style name for a surname", function()
      keyed("thrall kazzak", true, Names.Key("Thrall-Kazzak"))
    end)

    it("never asks for a player realm", function()
      assert.is_true(Names.Init({ surnames = true, canRead = ns.Guard.CanRead, playerRealm = playerRealm }))
      keyed("thrall", false, Names.Key("Thrall"))
      assert.equals(0, realmCalls)
    end)
  end)

  describe("Key, realm form", function()
    before_each(function() realmForm("Kazzak") end)

    for _, row in ipairs(REALM) do
      it(("keys %q as %q"):format(row[1], row[2]), function()
        keyed(row[2], true, Names.Key(row[1]))
      end)
    end

    for _, s in ipairs(REALM_NONE) do
      it(("gives no key for the blank name or name with whitespace %q"):format(s), function()
        noKey(Names.Key(s))
      end)
    end

    it("gives no key for nil", function()
      noKey(Names.Key(nil))
    end)

    for _, case in ipairs(NOT_STRINGS) do
      it("gives no key for " .. case[1] .. ", without error", function()
        assert.has_no.errors(function() noKey(Names.Key(case[2])) end)
      end)
    end

    it("lets a given realm win over the player's, without asking for it", function()
      keyed("thrall-draenor", true, Names.Key("Thrall-Draenor"))
      assert.equals(0, realmCalls)
    end)

    for _, case in ipairs({
      { "Argent Dawn", "thrall-argentdawn" }, { "ArgentDawn", "thrall-argentdawn" },
      { "Azjol-Nerub", "thrall-azjolnerub" }, { "Dr. Boom", "thrall-drboom" }, { "KAZZAK", "thrall-kazzak" },
    }) do
      it(("uses the player's realm %q made bare, as %q"):format(case[1], case[2]), function()
        realmForm(case[1])
        keyed(case[2], true, Names.Key("Thrall"))
      end)
    end

    for _, case in ipairs({ { "nil" }, { "\"\"", "" }, { "\" - . \"", " - . " }, { "42", 42 }, { "a table", {} } }) do
      it("gives no key for a realm-less name while the player's realm is " .. case[1], function()
        realmForm(case[2])
        noKey(Names.Key("Thrall"))
        noKey(Names.FromParts("Thrall"))
        assert.is_nil(Names.Display("Thrall"))
        keyed("thrall-kazzak", true, Names.Key("Thrall-Kazzak"))
      end)
    end

    for _, kind in ipairs({ "string", "number", "boolean" }) do
      it(("never uses an unreadable %s as the player's realm, vetting it"):format(kind), function()
        local s = secret.new(kind)
        realmForm(s)
        assert.has_no.errors(function() noKey(Names.Key("Thrall")) end)
        assert.is_true(calls.vetted(s))
      end)
    end

    it("keys a realm-less name once the realm is known, with no stale memo", function()
      realmForm(nil)
      noKey(Names.Key("Thrall"))
      assert.equals(0, Names.MemoCount())
      ownRealm = "Kazzak"
      keyed("thrall-kazzak", true, Names.Key("Thrall"))
    end)

    it("acceptance (realm Kazzak): Key(\"Thrall\") == Key(\"thrall-kazzak\")", function()
      assert.equals(Names.Key("thrall-kazzak"), Names.Key("Thrall"))
      assert.is_string(Names.Key("Thrall"))
    end)
  end)

  describe("exact keys only (DATA-004)", function()
    local function differ(a, b)
      local ka, kb = Names.Key(a), Names.Key(b)
      assert.is_string(ka)
      assert.is_string(kb)
      assert.are_not.equals(ka, kb)
    end

    it("keeps distinct Forever names apart", function()
      forever()
      differ("Thrall", "Thrall Doomhammer")
      differ("Thrall Doomhammer", "Thrall Doomhammer Jr")
      differ("Élune Doe", "Elune Doe")
      differ("Thrall Doomhammer", "Thral Doomhammer")
      differ("Thrall Doomhammer", "Doomhammer Thrall")
      assert.are_not.equals(Names.FromParts("Thrall"), Names.FromParts("Thrall", "Doomhammer"))
    end)

    it("keeps distinct realm-form names apart", function()
      realmForm("Kazzak")
      differ("Thrall", "Thrall-Draenor")
      differ("Thrall-Kazzak", "Thrall-Kazzak2")
      differ("Élune-Kazzak", "Elune-Kazzak")
      differ("Thrall-Mal'Ganis", "Thrall-MalGanis")
    end)
  end)

  describe("key invariants", function()
    for _, row in ipairs(FOREVER) do
      it(("the Forever key of %q is folded, single-spaced, hyphen-free and stable"):format(row[1]), function()
        forever()
        local key, has = Names.Key(row[1])
        assert.is_nil(key:find("-", 1, true), key)
        assert.is_nil(key:find("  ", 1, true), key)
        assert.is_nil(key:find("^%s"), key)
        assert.is_nil(key:find("%s$"), key)
        assert.equals(key, Util.fold(key))
        keyed(key, has, Names.Key(key))
        assert.equals(key:find(" ", 1, true) ~= nil, has)
      end)
    end

    for _, row in ipairs(REALM) do
      it(("the realm-form key of %q is folded, has one hyphen, no whitespace or period, and is stable")
        :format(row[1]), function()
        realmForm("Kazzak")
        local key = Names.Key(row[1])
        assert.equals(1, select(2, key:gsub("%-", "")), key)
        assert.is_nil(key:find("%s"), key)
        assert.is_nil(key:find(".", 1, true), key)
        assert.equals(key, Util.fold(key))
        keyed(key, true, Names.Key(key))
      end)
    end
  end)

  describe("FromParts", function()
    -- { name, second, key, hasSecondPart }; the second part is the fixed `nil` where the
    -- row says so (a trailing nil is no argument at all, covered by the one-argument row)
    local FOREVER_PARTS = {
      { "Thrall", "Doomhammer", "thrall doomhammer", true },
      { "Thrall", nil, "thrall", false },
      { "Thrall", "", "thrall", false },
      { "Thrall", "  ", "thrall", false },
      { "Thrall Doomhammer", nil, "thrall doomhammer", true },
      { "thrall", "DOOMHAMMER", "thrall doomhammer", true },
      { "Тралл", "Молотрок", "тралл молотрок", true },
    }
    local REALM_PARTS = {
      { "Thrall", "Kazzak", "thrall-kazzak" },
      { "Thrall", nil, "thrall-kazzak" },
      { "Thrall", "", "thrall-kazzak" },
      { "Thrall", "Argent Dawn", "thrall-argentdawn" },
      { "Thrall", "Azjol-Nerub", "thrall-azjolnerub" },
      { "Thrall-Draenor", nil, "thrall-draenor" },
    }

    for _, row in ipairs(FOREVER_PARTS) do
      it(("keys the Forever parts (%q, %q) as %q, hasSecondPart %s"):format(row[1], tostring(row[2]), row[3],
        tostring(row[4])), function()
        forever()
        keyed(row[3], row[4], Names.FromParts(row[1], row[2]))
      end)
    end

    it("keys the Forever name given as one argument", function()
      forever()
      keyed("thrall", false, Names.FromParts("Thrall"))
    end)

    for _, row in ipairs(REALM_PARTS) do
      it(("keys the realm parts (%q, %q) as %q"):format(row[1], tostring(row[2]), row[3]), function()
        realmForm("Kazzak")
        keyed(row[3], true, Names.FromParts(row[1], row[2]))
      end)
    end

    it("keys the realm name given as one argument", function()
      realmForm("Kazzak")
      keyed("thrall-kazzak", true, Names.FromParts("Thrall"))
    end)

    for _, p in ipairs({ { "Thrall", "Doomhammer" }, { "Thrall", "Argent Dawn" }, { "Тралл", "Молотрок" } }) do
      it(("equals Key(%q .. \"-\" .. %q) in both forms"):format(p[1], p[2]), function()
        bothForms(function(form)
          local key, has = Names.Key(p[1] .. "-" .. p[2])
          assert.is_string(key, form)
          keyed(key, has, Names.FromParts(p[1], p[2]))
        end)
      end)
    end

    for _, case in ipairs({ { "nil", nil }, { "empty", "" }, { "blank", "  " }, { "a tab", "\t" },
      { "a number", 42 } }) do
      it("gives no key for a name that is " .. case[1] .. ", in both forms", function()
        bothForms(function()
          noKey(Names.FromParts(case[2], "Doomhammer"))
        end)
      end)
    end

    for _, case in ipairs({ { "a number", 42 }, { "a table", {} }, { "true", true }, { "false", false } }) do
      it("gives no key for a second part that is " .. case[1] .. ", in both forms", function()
        bothForms(function()
          assert.has_no.errors(function() noKey(Names.FromParts("Thrall", case[2])) end)
        end)
      end)
    end
  end)

  describe("FromChatSender", function()
    it("keys the sender as Key does", function()
      forever()
      keyed("thrall doomhammer", true, Names.FromChatSender("Thrall-Doomhammer"))
      keyed("thrall doomhammer", true, Names.FromChatSender("Thrall Doomhammer"))
      keyed("thrall", false, Names.FromChatSender("Thrall"))
      realmForm("Kazzak")
      keyed("thrall-draenor", true, Names.FromChatSender("Thrall-Draenor"))
      keyed("thrall-kazzak", true, Names.FromChatSender("Thrall"))
    end)

    it("gives no key for no sender", function()
      bothForms(function()
        noKey(Names.FromChatSender(nil))
        noKey(Names.FromChatSender(""))
        noKey(Names.FromChatSender(42))
      end)
    end)
  end)

  describe("FromLink", function()
    for _, row in ipairs(LINKS) do
      it(("keys the name of %q as Key does, in both forms"):format(row[1]), function()
        bothForms(function(form)
          if row[2] == nil then
            noKey(Names.FromLink(row[1]))
          else
            local key, has = Names.Key(row[2])
            if form == "forever" then assert.is_string(key) end
            keyed(key, has, Names.FromLink(row[1]))
          end
        end)
      end)
    end

    it("reads the name before the lineID and chat fields", function()
      realmForm("Kazzak")
      keyed("thrall-draenor", true, Names.FromLink("player:Thrall-Draenor:1234:WHISPER:THRALL-KAZZAK"))
      forever()
      keyed("thrall doomhammer", true, Names.FromLink("player:Thrall Doomhammer:1234:GUILD:"))
      keyed("thrall", false, Names.FromLink("player:Thrall:1234:GUILD:"))
    end)

    it("gives no key for nil", function()
      bothForms(function()
        noKey(Names.FromLink(nil))
      end)
    end)

    for _, case in ipairs(NOT_STRINGS) do
      it("gives no key for " .. case[1], function()
        bothForms(function()
          assert.has_no.errors(function() noKey(Names.FromLink(case[2])) end)
        end)
      end)
    end

    it("keys through the memo: a repeated link costs no work", function()
      realmForm("Kazzak")
      keyed("thrall-kazzak", true, Names.FromLink("player:Thrall:1:WHISPER:x"))
      keyed("thrall-kazzak", true, Names.FromLink("player:Thrall:2:WHISPER:y"))
      assert.equals(1, realmCalls)
      assert.equals(1, Names.MemoCount())
    end)
  end)

  describe("Display", function()
    it("shows the Forever name as Key reads it, case kept", function()
      forever()
      assert.equals("Thrall Doomhammer", Names.Display("Thrall Doomhammer"))
      assert.equals("thrall DOOMHAMMER", Names.Display("thrall-DOOMHAMMER"))
      assert.equals("Thrall Doomhammer", Names.Display("  Thrall  -  Doomhammer "))
      assert.equals("Thrall Doomhammer", Names.Display("Thrall", "Doomhammer"))
      assert.equals("Thrall", Names.Display("Thrall"))
      assert.equals("Thrall", Names.Display("Thrall", nil))
      assert.equals("Thrall", Names.Display("Thrall", ""))
      assert.equals("Тралл Молотрок", Names.Display("Тралл", "Молотрок"))
      assert.equals("ÉLUNE Dupré", Names.Display("ÉLUNE-Dupré"))
    end)

    it("shows the realm-form name with the realm made bare, the player's when missing", function()
      realmForm("ArgentDawn")
      assert.equals("Thrall-Kazzak", Names.Display("Thrall-Kazzak"))
      assert.equals("Thrall-ArgentDawn", Names.Display("Thrall-Argent Dawn"))
      assert.equals("Thrall-ArgentDawn", Names.Display("Thrall"))
      assert.equals("thrall-Area52", Names.Display("thrall", "Area 52"))
      assert.equals("Thrall-AzjolNerub", Names.Display(" Thrall - Azjol-Nerub "))
      assert.equals("ТРАЛЛ-Гордунни", Names.Display("ТРАЛЛ-Гордунни"))
      realmForm("Argent Dawn")
      assert.equals("Thrall-ArgentDawn", Names.Display("Thrall"))
    end)

    for _, case in ipairs({ { "nil", nil }, { "an empty name", "" }, { "a blank name", "  " }, { "a number", 42 },
      { "an empty name with a second part", "", "Doomhammer" }, { "a number as the second part", "Thrall", 42 } }) do
      it("is nil for " .. case[1] .. ", where Key gives no key", function()
        bothForms(function(form)
          assert.is_nil(Names.Display(case[2], case[3]), form)
        end)
      end)
    end

    it("is nil for a Forever name in the realm form", function()
      realmForm("Kazzak")
      assert.is_nil(Names.Display("Thrall Doomhammer"))
    end)

    it("is nil for a realm-less name while the player's realm is unknown", function()
      realmForm(nil)
      assert.is_nil(Names.Display("Thrall"))
    end)

    it("returns exactly one value", function()
      forever()
      assert.equals(1, pack(Names.Display("Thrall Doomhammer")).n)
      realmForm("Kazzak")
      assert.equals(1, pack(Names.Display("Thrall")).n)
    end)

    for _, row in ipairs(FOREVER) do
      it(("round-trips the Forever %q through Key"):format(row[1]), function()
        forever()
        local shown = Names.Display(row[1])
        keyed(row[2], row[3], Names.Key(shown))
        assert.equals(row[2], Util.fold(shown))
      end)
    end

    for _, row in ipairs(REALM) do
      it(("round-trips the realm-form %q through Key"):format(row[1]), function()
        realmForm("Kazzak")
        local shown = Names.Display(row[1])
        keyed(row[2], true, Names.Key(shown))
        assert.equals(row[2], Util.fold(shown))
      end)
    end

    it("does not fill the memo", function()
      forever()
      Names.Display("Thrall Doomhammer")
      assert.equals(0, Names.MemoCount())
    end)
  end)

  describe("memo", function()
    before_each(function() realmForm("Kazzak") end)

    it("starts empty after Init", function()
      assert.equals(0, Names.MemoCount())
    end)

    -- Realm-less inputs: each miss asks for the player's realm once, so realmCalls
    -- counts the misses.
    it("holds 512 entries, keeps them all, and drops them all for the 513th", function()
      for i = 1, 511 do Names.Key("N" .. i) end
      assert.equals(511, Names.MemoCount())
      keyed("n512-kazzak", true, Names.Key("N512"))
      assert.equals(512, Names.MemoCount())
      assert.equals(512, realmCalls)
      for _, i in ipairs({ 1, 256, 511, 512 }) do keyed("n" .. i .. "-kazzak", true, Names.Key("N" .. i)) end
      assert.equals(512, realmCalls)
      assert.equals(512, Names.MemoCount())
      keyed("n513-kazzak", true, Names.Key("N513"))
      assert.equals(1, Names.MemoCount())
      assert.equals(513, realmCalls)
      keyed("n513-kazzak", true, Names.Key("N513"))
      assert.equals(513, realmCalls)
      keyed("n1-kazzak", true, Names.Key("N1"))
      assert.equals(514, realmCalls)
      assert.equals(2, Names.MemoCount())
    end)

    it("does not grow for a repeated input", function()
      for _ = 1, 10 do keyed("thrall-kazzak", true, Names.Key("Thrall-Kazzak")) end
      assert.equals(1, Names.MemoCount())
    end)

    it("keeps one entry per input string, even when two inputs share a key", function()
      Names.Key("Thrall")
      Names.Key("Thrall-Kazzak")
      Names.Key("thrall-kazzak")
      assert.equals(3, Names.MemoCount())
    end)

    it("keeps no-key results out", function()
      Names.Key(nil)
      Names.Key("")
      Names.Key("-Kazzak")
      Names.Key("Thrall Doomhammer")
      Names.Key(secret.new("string"))
      realmForm(nil)
      Names.Key("Thrall")
      assert.equals(0, Names.MemoCount())
    end)

    it("returns the remembered second part on a hit", function()
      forever()
      for _ = 1, 2 do
        local key, has = Names.Key("Thrall")
        assert.equals("thrall", key)
        assert.is_false(has)
      end
      for _ = 1, 2 do
        local key, has = Names.Key("Thrall Doomhammer")
        assert.equals("thrall doomhammer", key)
        assert.is_true(has)
      end
      assert.equals(2, Names.MemoCount())
    end)
  end)

  describe("readability contract", function()
    local ENTRY_POINTS = {
      { "Key(s)", function(s) return Names.Key(s) end, true },
      { "FromChatSender(s)", function(s) return Names.FromChatSender(s) end, true },
      { "FromLink(s)", function(s) return Names.FromLink(s) end, true },
      { "FromParts(s, \"Doomhammer\")", function(s) return Names.FromParts(s, "Doomhammer") end, true },
      { "FromParts(\"Thrall\", s)", function(s) return Names.FromParts("Thrall", s) end, true },
      { "Display(s)", function(s) return Names.Display(s) end, false },
      { "Display(\"Thrall\", s)", function(s) return Names.Display("Thrall", s) end, false },
    }

    -- A secret reports its declared kind through type(), so a type check placed before the
    -- vetting would let a non-string secret through unvetted: every kind must be vetted.
    for _, entry in ipairs(ENTRY_POINTS) do
      for _, kind in ipairs({ "string", "number", "boolean" }) do
        it(("refuses an unreadable %s at %s, vetting it, in both forms"):format(kind, entry[1]), function()
          bothForms(function()
            local s = secret.new(kind)
            local r
            assert.has_no.errors(function() r = pack(entry[2](s)) end)
            assert.is_nil(r[1])
            if entry[3] then assert.is_false(r[2]) else assert.equals(1, r.n) end
            assert.is_true(calls.vetted(s))
          end)
        end)
      end
    end

    it("asks the injected canRead", function()
      assert.is_true(Names.Init({ surnames = true, canRead = function(v) return v ~= "Thrall Doomhammer" end }))
      noKey(Names.Key("Thrall Doomhammer"))
      keyed("jaina proudmoore", true, Names.Key("Jaina Proudmoore"))
      noKey(Names.FromParts("Jaina", "Thrall Doomhammer"))
      noKey(Names.FromParts("Thrall Doomhammer"))
      noKey(Names.FromLink("player:Thrall Doomhammer:1"))
      noKey(Names.FromChatSender("Thrall Doomhammer"))
      assert.is_nil(Names.Display("Thrall Doomhammer"))
      assert.is_nil(Names.Display("Jaina", "Thrall Doomhammer"))
    end)

    it("asks canRead about the player realm", function()
      assert.is_true(Names.Init({ playerRealm = playerRealm, canRead = function(v) return v ~= "Kazzak" end }))
      noKey(Names.Key("Thrall"))
      keyed("thrall-draenor", true, Names.Key("Thrall-Draenor"))
    end)

    it("asks canRead about the link data itself", function()
      local link = "player:Thrall:1"
      assert.is_true(Names.Init({ surnames = true, canRead = function(v) return v ~= link end }))
      noKey(Names.FromLink(link))
      keyed("thrall", false, Names.FromLink("player:Thrall:2"))
    end)
  end)

  describe("purity", function()
    it("loads and keys with no Guard and no WoW API in the env", function()
      local ns2 = addon.load({ "Core/Util.lua", "Core/Names.lua" })
      local allow = function() return true end
      assert.is_true(ns2.Names.Init({ surnames = true, canRead = allow }))
      keyed("thrall doomhammer", true, ns2.Names.Key("Thrall-Doomhammer"))
      assert.is_true(ns2.Names.Init({ playerRealm = function() return "Kazzak" end, canRead = allow }))
      keyed("thrall-kazzak", true, ns2.Names.Key("Thrall"))
    end)
  end)
end)
