-- Facts about the WoW client that the fakes must match, written down independently of
-- the fakes (spec/helpers/apis.lua), so a spec never compares a fake with its own
-- definition. Only numbers, version strings and presence flags are recorded here, not
-- Blizzard's files or text.
--
-- Source: Gethe/wow-ui-source (Blizzard's published UI code), files
--   Interface/AddOns/Blizzard_APIDocumentationGenerated/<file>
--   Interface/AddOns/Blizzard_ProjectConstants/<file>
--   Interface/AddOns/Blizzard_FrameXMLBase/Mists/Constants.lua
--   Interface/AddOns/Blizzard_SharedXML/TimeUtil.lua
--   version.txt (the build of each source)
-- Client build checked: Forever 1.60.1.71139 (live 12.1.5.70961 and PTR 12.1.7.71087
-- where marked). A line number is the line of the entry in that build's copy of the
-- file; recheck the values when the client changes.
return {
  -- RestrictedActionsConstantsDocumentation.lua, table "AddOnRestrictionState"
  AddOnRestrictionState = {
    Inactive = 0,   -- line 13
    Activating = 1, -- line 14
    Active = 2,     -- line 15
  },

  -- RestrictedActionsConstantsDocumentation.lua, table "AddOnRestrictionType"
  AddOnRestrictionType = {
    Combat = 0,        -- line 26
    Encounter = 1,     -- line 27
    ChallengeMode = 2, -- line 28
    PvPMatch = 3,      -- line 29
    Map = 4,           -- line 30
    Chat = 5,          -- line 31
  },

  -- TooltipInfoSharedDocumentation.lua, table "TooltipDataType" (28 values; the
  -- fakes define only the three the addon and its specs use)
  TooltipDataType = {
    Item = 0,  -- line 96
    Spell = 1, -- line 97
    Unit = 2,  -- line 98
  },

  -- SocialConstantsDocumentation.lua, table "SocialWhoOrigin" (Forever 1.60.1.71139 and live
  -- 12.1.5.70961; TASK-057)
  SocialWhoOrigin = {
    Unknown = 0, -- line 13
    Social = 1,  -- line 14
    Chat = 2,    -- line 15
    Item = 3,    -- line 16
  },

  -- Blizzard_ProjectConstants/ProjectConstants.lua, the same on Forever 1.60.1.71139 and
  -- live 12.1.5.70961
  WOW_PROJECT_MAINLINE = 1, -- line 1
  WOW_PROJECT_CLASSIC = 2,  -- line 2
  -- Blizzard_ProjectConstants/Camelot/ProjectConstants.lua (Forever; its TOC loads it only
  -- for the camelot game type): line 1 sets it, line 2 makes it WOW_PROJECT_ID
  WOW_PROJECT_CAMELOT = 18, -- line 1
  -- Blizzard_ProjectConstants/WoWLabs/ProjectConstants.lua (Plunderstorm)
  WOW_PROJECT_WOWLABS = 3, -- line 1
  -- Blizzard_FrameXMLBase/Mists/Constants.lua (Classic flavors), live 12.1.5.70961
  WOW_PROJECT_BURNING_CRUSADE_CLASSIC = 5, -- line 140
  WOW_PROJECT_WRATH_CLASSIC = 11,          -- line 141
  WOW_PROJECT_CATACLYSM_CLASSIC = 14,      -- line 142
  WOW_PROJECT_MISTS_CLASSIC = 19,          -- line 143

  -- version.txt of each source: GetBuildInfo's version, build and interface
  builds = {
    forever = { "1.60.1", "71139", 16001 },
    retail = { "12.1.5", "70961", 120105 },
    retail_ptr = { "12.1.7", "71087", 120107 },
  },

  -- Where the name APIs exist (Blizzard_APIDocumentationGenerated):
  --   RegionalUniqueNamesEnabled: UnitDocumentation.lua:536 on Forever and the 12.1.7 PTR,
  --     absent from live 12.1.5
  --   GetNormalizedRealmName: PlayerScriptDocumentation.lua:651 (Forever), :540 (live)
  --
  -- UNVERIFIED (in-game checklist, TASK-021): two behaviours of GetNormalizedRealmName that
  -- the fake in spec/helpers/apis.lua assumes and the UI source cannot show, being C-side:
  --   * it returns nil before PLAYER_LOGIN (the API documentation marks its result
  --     Nilable=false, so this contradicts the documentation; Client.PlayerRealm defends
  --     against it, which costs nothing if it never happens);
  --   * it strips spaces, hyphens and periods from the realm ("Argent Dawn" gives
  --     "ArgentDawn"; periods are the least certain).
  -- Check both on a live client (Forever and Retail) and record the result here.
  apis = {
    RegionalUniqueNamesEnabled = { forever = true, retail = false, retail_ptr = true },
    GetNormalizedRealmName = { forever = true, retail = true, retail_ptr = true },
  },

  -- Blizzard_SharedXML/TimeUtil.lua:6-8 (Forever 1.60.1.71139 and live 12.1.5.70961):
  -- SECONDS_PER_MIN = 60, SECONDS_PER_HOUR = 60 * SECONDS_PER_MIN, SECONDS_PER_DAY = 24 *
  -- SECONDS_PER_HOUR; FriendsFrame_GetLastOnline (Blizzard_FriendsFrame/Camelot/
  -- FriendsFrame.lua:1452-1470 on Forever) counts elapsed days with it
  SECONDS_PER_DAY = 86400, -- line 8
}
