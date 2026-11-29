local _, ns = ...

-- Client (DR-004): which game this is, and the player's realm. The one file that
-- reads the project constants and the name APIs (spec/addon/purity_spec.lua).
--   Client.IS_FOREVER      WOW_PROJECT_CAMELOT exists and is WOW_PROJECT_ID (Forever sets
--                          both: Blizzard_ProjectConstants/Camelot/ProjectConstants.lua)
--   Client.IS_RETAIL       WOW_PROJECT_MAINLINE exists and is WOW_PROJECT_ID
--   Client.Supported()     Forever or Retail. Classic flavors and Plunderstorm are not,
--                          and Init then does nothing at all (NFR-013)
--   Client.UsesSurnames()  Forever and RegionalUniqueNamesEnabled() is readably true,
--                          asked on every call. Never on Retail, even where 12.1.7 adds
--                          the API (DR-004). A missing or failing API means false
--   Client.PlayerRealm()   GetNormalizedRealmName() once it is a readable, non-empty
--                          string, then cached for the session (a character switch
--                          reloads the UI). nil until then (the client returns nil before
--                          PLAYER_LOGIN), asked again on the next call
-- The constants are plain globals Blizzard sets before any addon loads; every API
-- result passes Guard.CanRead before it is compared. Nothing runs at load but reading
-- the constants: no frame, no event, no API call.
local Client = {}
ns.Client = Client

local Guard = ns.Guard

Client.IS_FOREVER = WOW_PROJECT_CAMELOT ~= nil and WOW_PROJECT_ID == WOW_PROJECT_CAMELOT
Client.IS_RETAIL = WOW_PROJECT_MAINLINE ~= nil and WOW_PROJECT_ID == WOW_PROJECT_MAINLINE

function Client.Supported()
  return Client.IS_FOREVER or Client.IS_RETAIL
end

-- pcall also covers a missing API: calling nil raises.
function Client.UsesSurnames()
  if not Client.IS_FOREVER then return false end
  local ok, on = pcall(RegionalUniqueNamesEnabled)
  return ok and Guard.CanRead(on) and on == true
end

local realm

function Client.PlayerRealm()
  if realm == nil then
    local ok, r = pcall(GetNormalizedRealmName)
    if ok and Guard.CanRead(r) and type(r) == "string" and r ~= "" then realm = r end
  end
  return realm
end
