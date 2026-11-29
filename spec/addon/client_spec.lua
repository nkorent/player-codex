-- Client (DR-004): which game this is, whether names carry surnames, and the player's
-- realm; then Names wired to it as Init does at PLAYER_LOGIN (spec/addon/init_spec.lua
-- proves the real wiring).
local ui = require("spec.helpers.ui")
local secret = require("spec.helpers.secret")

local facts = dofile("spec/fixtures/blizzard/facts.lua")

local ns, env, fake, Client

-- Client on its own: every file before Init, so nothing reads the realm at login.
local function load(opts)
  opts = opts or {}
  if opts.files == nil then opts.files = ui.filesBefore("Core/Init.lua") end
  ns, env, fake = ui.load(opts)
  Client = ns.Client
end

-- How many fake.apiCalls entries called name.
local function count(name)
  local n = 0
  for _, call in ipairs(fake.apiCalls) do
    if call[1] == name then n = n + 1 end
  end
  return n
end

local function detection(isForever, isRetail, supported)
  assert.equals(isForever, Client.IS_FOREVER)
  assert.equals(isRetail, Client.IS_RETAIL)
  assert.equals(supported, Client.Supported())
end

describe("Client", function()
  describe("detection", function()
    for _, row in ipairs({
      { "forever", true, false, true },
      { "retail", false, true, true },
      { "retail_ptr", false, true, true },
      { "classic", false, false, false },
    }) do
      it(("on %s: IS_FOREVER %s, IS_RETAIL %s, Supported %s"):format(unpack(row, 1, 4)), function()
        load({ client = row[1] })
        detection(row[2], row[3], row[4])
      end)
    end

    it("is unsupported with no project constants at all", function()
      load({ without = { "WOW_PROJECT_ID", "WOW_PROJECT_MAINLINE", "WOW_PROJECT_CAMELOT", "WOW_PROJECT_CLASSIC" } })
      detection(false, false, false)
    end)

    for _, id in ipairs({ "WOW_PROJECT_CLASSIC", "WOW_PROJECT_WOWLABS", "WOW_PROJECT_BURNING_CRUSADE_CLASSIC",
      "WOW_PROJECT_WRATH_CLASSIC", "WOW_PROJECT_CATACLYSM_CLASSIC", "WOW_PROJECT_MISTS_CLASSIC" }) do
      it("does not support " .. id .. " (NFR-013)", function()
        load({ client = "classic", globals = { WOW_PROJECT_ID = facts[id] } })
        detection(false, false, false)
      end)
    end

    it("is not Forever on project 18 without WOW_PROJECT_CAMELOT", function()
      load({ client = "retail", globals = { WOW_PROJECT_ID = facts.WOW_PROJECT_CAMELOT } })
      detection(false, false, false)
    end)

    it("is Retail, not Forever, with WOW_PROJECT_CAMELOT on the Mainline project", function()
      load({ client = "retail", globals = { WOW_PROJECT_CAMELOT = facts.WOW_PROJECT_CAMELOT } })
      detection(false, true, true)
    end)

    it("is neither without WOW_PROJECT_ID", function()
      load({ client = "retail", without = { "WOW_PROJECT_ID" } })
      detection(false, false, false)
      load({ client = "forever", without = { "WOW_PROJECT_ID" } })
      detection(false, false, false)
    end)

    it("is not Retail on the Mainline id without WOW_PROJECT_MAINLINE", function()
      load({ client = "retail", without = { "WOW_PROJECT_MAINLINE" } })
      detection(false, false, false)
    end)

    it("makes no API call and creates no event frame when it loads", function()
      load({ client = "retail", files = { "Core/Util.lua", "Core/Guard.lua", "Core/Client.lua" } })
      assert.same({}, fake.apiCalls)
      assert.is_nil(fake.find(function(w) return w.events and next(w.events) ~= nil end))
      load({ client = "forever" })
      assert.same({}, fake.apiCalls)
      assert.is_nil(fake.find(function(w) return w.events and next(w.events) ~= nil end))
    end)
  end)

  describe("UsesSurnames", function()
    it("is true on Forever with regional names, asking the client once per call", function()
      load()
      assert.is_true(Client.UsesSurnames())
      assert.equals(1, count("RegionalUniqueNamesEnabled"))
    end)

    it("is false on Forever with regional names off", function()
      load()
      fake.regionalNames = false
      assert.is_false(Client.UsesSurnames())
    end)

    it("is false on Forever without the API, without error", function()
      load({ without = { "RegionalUniqueNamesEnabled" } })
      assert.is_false(Client.UsesSurnames())
    end)

    it("is false on Forever when the API throws", function()
      load()
      fake.regionalNames = function() error("boom") end
      assert.is_false(Client.UsesSurnames())
      assert.same({}, env.errors)
    end)

    it("is false on Forever when the API raises the value true", function()
      load()
      fake.regionalNames = function() error(true) end
      assert.is_false(Client.UsesSurnames())
      assert.same({}, env.errors)
    end)

    for _, kind in ipairs({ "boolean", "string", "number" }) do
      it(("is false on Forever when the API returns a secret %s, which it vets"):format(kind), function()
        load()
        local s = secret.new(kind)
        fake.regionalNames = function() return s end
        assert.is_false(Client.UsesSurnames())
        assert.is_true(fake.secretCalls.vetted(s))
      end)
    end

    for _, case in ipairs({ { "1", 1 }, { "\"true\"", "true" }, { "nil" }, { "false", false } }) do
      it("is false on Forever when the API returns " .. case[1], function()
        load()
        local v = case[2]
        fake.regionalNames = function() return v end
        assert.is_false(Client.UsesSurnames())
      end)
    end

    it("is false on Forever when RegionalUniqueNamesEnabled is a plain true, not a function", function()
      load({ globals = { RegionalUniqueNamesEnabled = true } })
      assert.is_false(Client.UsesSurnames())
      assert.same({}, env.errors)
    end)

    it("asks the client on every call", function()
      load()
      assert.is_true(Client.UsesSurnames())
      fake.regionalNames = false
      assert.is_false(Client.UsesSurnames())
      fake.regionalNames = true
      assert.is_true(Client.UsesSurnames())
      assert.equals(3, count("RegionalUniqueNamesEnabled"))
    end)

    it("is false on the 12.1.7 PTR, whose API says true, and never asks it (DR-004)", function()
      load({ client = "retail_ptr" })
      fake.regionalNames = true
      assert.is_false(Client.UsesSurnames())
      assert.equals(0, count("RegionalUniqueNamesEnabled"))
    end)

    it("is false on Retail and on Classic", function()
      load({ client = "retail" })
      assert.is_false(Client.UsesSurnames())
      load({ client = "classic", globals = { RegionalUniqueNamesEnabled = function() return true end } })
      assert.is_false(Client.UsesSurnames())
    end)
  end)

  describe("PlayerRealm", function()
    it("is the client's normalized realm", function()
      load({ client = "retail" })
      assert.equals("ArgentDawn", Client.PlayerRealm())
    end)

    it("is cached once known", function()
      load({ client = "retail" })
      assert.equals("ArgentDawn", Client.PlayerRealm())
      fake.realm = "Kazzak"
      assert.equals("ArgentDawn", Client.PlayerRealm())
      assert.equals(1, count("GetNormalizedRealmName"))
    end)

    it("is nil before PLAYER_LOGIN, asked again on each call, then cached", function()
      load({ client = "retail" })
      fake.loggedIn = false
      assert.is_nil(Client.PlayerRealm())
      assert.is_nil(Client.PlayerRealm())
      assert.equals(2, count("GetNormalizedRealmName"))
      fake.fire("PLAYER_LOGIN")
      assert.equals("ArgentDawn", Client.PlayerRealm())
      assert.equals("ArgentDawn", Client.PlayerRealm())
      assert.equals(3, count("GetNormalizedRealmName"))
    end)

    it("treats an empty realm as unknown and asks again", function()
      load({ client = "retail" })
      fake.realm = ""
      assert.is_nil(Client.PlayerRealm())
      fake.realm = "Kazzak"
      assert.equals("Kazzak", Client.PlayerRealm())
    end)

    -- A secret reports its declared kind through type(): a type check before the vetting
    -- would let a non-string secret through unvetted, so every kind must be vetted.
    for _, kind in ipairs({ "string", "number", "boolean" }) do
      it(("never keeps an unreadable %s realm, vetting it"):format(kind), function()
        load({ client = "retail" })
        local s = secret.new(kind)
        fake.realm = function() return s end
        assert.has_no.errors(function() assert.is_nil(Client.PlayerRealm()) end)
        assert.is_true(fake.secretCalls.vetted(s))
        fake.realm = "Kazzak"
        assert.equals("Kazzak", Client.PlayerRealm())
      end)
    end

    it("is nil when the client throws, and asks again", function()
      load({ client = "retail" })
      fake.realm = function() error("boom") end
      assert.is_nil(Client.PlayerRealm())
      assert.same({}, env.errors)
      fake.realm = "Kazzak"
      assert.equals("Kazzak", Client.PlayerRealm())
    end)

    it("never keeps the error a failing client raised", function()
      load({ client = "retail" })
      fake.realm = function() error("Kazzak", 0) end
      assert.is_nil(Client.PlayerRealm())
      fake.realm = "Draenor"
      assert.equals("Draenor", Client.PlayerRealm())
    end)

    it("is nil for a number or a table, and asks again", function()
      load({ client = "retail" })
      fake.realm = function() return 42 end
      assert.is_nil(Client.PlayerRealm())
      fake.realm = function() return {} end
      assert.is_nil(Client.PlayerRealm())
      fake.realm = "Kazzak"
      assert.equals("Kazzak", Client.PlayerRealm())
    end)

    it("is nil without GetNormalizedRealmName, without error", function()
      load({ client = "retail", without = { "GetNormalizedRealmName" } })
      assert.is_nil(Client.PlayerRealm())
      assert.same({}, env.errors)
    end)

    it("works on Forever too", function()
      load({ client = "forever" })
      fake.realm = "Azjol-Nerub"
      assert.equals("AzjolNerub", Client.PlayerRealm())
    end)
  end)

  describe("Names wired to Client, as Init does at PLAYER_LOGIN", function()
    local Names
    local function wire()
      Names = ns.Names
      return ns.Names.Init({ surnames = ns.Client.UsesSurnames(), playerRealm = ns.Client.PlayerRealm,
        canRead = ns.Guard.CanRead })
    end
    local function keyed(key, has, gotKey, gotHas)
      assert.equals(key, gotKey)
      assert.equals(has, gotHas)
    end

    it("acceptance, Forever: Key(\"Thrall-Doomhammer\") == Key(\"thrall doomhammer\")", function()
      load({ client = "forever" })
      assert.is_true(wire())
      keyed("thrall doomhammer", true, Names.Key("Thrall-Doomhammer"))
      assert.equals(Names.Key("thrall doomhammer"), Names.Key("Thrall-Doomhammer"))
    end)

    it("acceptance, Forever: Key(\"Thrall\") has hasSecondPart == false", function()
      load({ client = "forever" })
      assert.is_true(wire())
      local key, has = Names.Key("Thrall")
      assert.equals("thrall", key)
      assert.is_false(has)
    end)

    it("acceptance, Retail (realm Kazzak): Key(\"Thrall\") == Key(\"thrall-kazzak\")", function()
      load({ client = "retail" })
      fake.realm = "Kazzak"
      assert.is_true(wire())
      keyed("thrall-kazzak", true, Names.Key("Thrall"))
      assert.equals(Names.Key("thrall-kazzak"), Names.Key("Thrall"))
    end)

    it("acceptance, Retail with RegionalUniqueNamesEnabled true: Key(\"Thrall-Kazzak\") is the realm form", function()
      load({ client = "retail_ptr" })
      fake.regionalNames = true
      assert.is_true(wire())
      keyed("thrall-kazzak", true, Names.Key("Thrall-Kazzak"))
      keyed(nil, false, Names.Key("Thrall Doomhammer"))
      keyed("thrall-argentdawn", true, Names.Key("Thrall"))
    end)

    it("uses the realm form on Forever with regional names off", function()
      load({ client = "forever" })
      fake.regionalNames = false
      assert.is_true(wire())
      keyed("thrall-kazzak", true, Names.Key("Thrall-Kazzak"))
      keyed("thrall-argentdawn", true, Names.Key("Thrall"))
    end)

    it("keys with the client's normalized realm", function()
      load({ client = "retail" })
      fake.realm = "Azjol-Nerub"
      assert.is_true(wire())
      keyed("thrall-azjolnerub", true, Names.Key("Thrall"))
      keyed("thrall-azjolnerub", true, Names.Key("Thrall-Azjol-Nerub"))
      assert.equals("Thrall-AzjolNerub", Names.Display("Thrall"))
    end)

    it("keys a realm-less name on Retail once PLAYER_LOGIN has given the realm", function()
      load({ client = "retail" })
      fake.loggedIn = false
      assert.is_true(wire())
      keyed(nil, false, Names.Key("Thrall"))
      keyed("thrall-kazzak", true, Names.Key("Thrall-Kazzak"))
      fake.realm = "Kazzak"
      fake.fire("PLAYER_LOGIN")
      keyed("thrall-kazzak", true, Names.Key("Thrall"))
    end)

    it("never keys with an unreadable realm on Retail", function()
      load({ client = "retail" })
      local s = secret.new("string")
      fake.realm = function() return s end
      assert.is_true(wire())
      assert.has_no.errors(function() keyed(nil, false, Names.Key("Thrall")) end)
      assert.is_true(fake.secretCalls.vetted(s))
    end)

    for _, client in ipairs({ "forever", "retail" }) do
      it("refuses an unreadable sender on " .. client, function()
        load({ client = client })
        assert.is_true(wire())
        local s = secret.new("string")
        assert.has_no.errors(function() keyed(nil, false, Names.FromChatSender(s)) end)
        assert.is_true(fake.secretCalls.vetted(s))
      end)
    end

    it("keys nothing on an unsupported client, where Init never calls Names.Init", function()
      load({ client = "classic" })
      assert.is_false(Client.Supported())
      keyed(nil, false, ns.Names.Key("Thrall"))
      keyed(nil, false, ns.Names.Key("Thrall-Kazzak"))
    end)
  end)
end)
