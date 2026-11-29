-- Rule lib: no embedded libraries (NFR-011). Never loaded.
local LibStub = LibStub -- flagged
local AceDB = LibStub("AceDB-3.0") -- flagged
local path = "Libs\\AceDB\\AceDB.lua" -- flagged
local path2 = "Libs/LibStub.lua" -- flagged
return AceDB, path, path2
