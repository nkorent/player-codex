-- Rule font: no SetFont and no font files (No Shipped Font). Never loaded.
local _, ns = ...
function ns.Style(fs)
  fs:SetFont(STANDARD_TEXT_FONT, 12) -- flagged
  fs:SetFont ("x", 12) -- flagged
end
ns.path = "Interface\\AddOns\\PlayerCodex\\Media\\Codex.TTF" -- flagged
ns.other = "Interface/AddOns/PlayerCodex/Media/Codex.otf" -- flagged
ns.dir = "Fonts\\ARIALN" -- flagged
ns.dir2 = [[Fonts/FRIZQT__]] -- flagged
