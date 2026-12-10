-- The import preview (TASK-054, 1.3.1): a window since 1.3.1 (UI/ImportPreview.lua), before it the
-- PLAYERCODEX_IMPORT popup. Specs written for the popup read the window as that popup.
--   preview.FILES  the files the window needs after UI/Dialogs.lua (a spec's own list adds them)
--   preview.shown(env) -> p | nil  the shown window as { which = "PLAYERCODEX_IMPORT", text = its
--       summary, frame = the window }
--   preview.last(env, fake) -> p | nil  the shown window, else the last shown popup
--   preview.click(fake, p, i)  i 1 Import, 2 Cancel on the window; a popup's button i on a popup
local preview = {}

preview.FILES = { "UI/WindowPosition.lua", "UI/ImportPreview.lua" }

function preview.shown(env)
  local f = env.PlayerCodexImportPreview
  if f and f:IsShown() then return { which = "PLAYERCODEX_IMPORT", text = f.Summary:GetText(), frame = f } end
  return nil
end

function preview.last(env, fake)
  local p = preview.shown(env)
  if p then return p end
  local shown = fake.shownPopups()
  return shown[#shown]
end

function preview.click(fake, p, i)
  if p.frame then
    fake.click(i == 1 and p.frame.ImportButton or p.frame.CancelButton)
  else
    fake.clickPopup(p, i)
  end
end

return preview
