-- The globals the addon may create or write into (NFR-003), shared by the static
-- rule (spec/helpers/bcglobals.lua) and the fake env's leak check (addon.leaks).
--   names    patterns of the global names the addon may set
--   indexed  [Blizzard table] = what the addon may store in it: a pattern its
--            constant keys must match, or true for any key
-- Plain data: bcglobals.lua dofile()s it from a bare luajit.
return {
  names = { "^PlayerCodex", "^SLASH_PLAYERCODEX%d+$" },
  indexed = {
    SlashCmdList = "^PLAYERCODEX",
    StaticPopupDialogs = "^PLAYERCODEX",
    UISpecialFrames = true,
  },
}
