-- Rule menu: Menu.ModifyMenu only on DR-014's tags, in their files. Never loaded.
local _, ns = ...
Menu.ModifyMenu("MENU_UNIT_TARGET", ns.OnMenu) -- flagged
Menu.ModifyMenu("MENU_UNIT_" .. ns.tag, ns.OnMenu) -- flagged
Menu.ModifyMenu("MENU_LFG_FRAME_SEARCH_ENTRY", ns.OnMenu) -- flagged
local modify = Menu.ModifyMenu -- flagged
Menu["ModifyMenu"](ns.tag, ns.OnMenu) -- flagged
return modify
