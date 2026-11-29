-- Rule secure: no secure templates or handlers (NFR-003). Never loaded.
local f = CreateFrame("Button", nil, UIParent, "SecureActionButtonTemplate") -- flagged
local h = CreateFrame("Frame", nil, UIParent, "SecureHandlerStateTemplate") -- flagged
local u = CreateFrame("Button", nil, UIParent, "UIPanelButtonTemplate, SecureUnitButtonTemplate") -- flagged
local wrap = SecureHandlerWrapScript -- flagged
return f, h, u, wrap
