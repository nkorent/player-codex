local _, ns = ...

-- MarkerSlot (DR-015, marker.md): a rating drawn into a frame slot (MARK-023): the status
-- icon while it shows, and the rating word to its right while the word shows. Widget methods
-- on the regions it made on the parent it was handed; no frame, script or global of its own.
--   MarkerSlot.New(parent) -> slot  { tex = Texture, text = FontString (GameFontNormalSmall) },
--       both on parent and hidden. The caller anchors slot.tex: the slot starts at its left
--       edge, shown or not
--   MarkerSlot.Set(slot, status, opts) -> width  opts = { size, budget, iconOnly, wholeWord }: the texture is
--       size x size (always, so a word alone is centred on the slot's line) and shown while the
--       icon shows; the word, escaped (Format.Escape) in its lifted hue (Icons.TextColor), sits
--       GAP right of the icon, or at the slot's start without it. With a budget, a wider word
--       is cut at whole UTF-8 letters and ends in "…" until its GetStringWidth() <= budget;
--       when not even one letter and "…" fit, the slot shows the icon instead, whatever the
--       icon choice: never an empty slot, never colour alone. wholeWord (the player lists, owner
--       2026-12-05; not the Group Finder): with the icon on, a word wider than the budget is
--       not cut: the icon shows alone and the room goes back to the caller (no "Neu…" beside a
--       cut name); with the icon off the cut rule above stays. Returns the width drawn: the
--       icon, GAP and the word. For anything not a status: both hidden, 0.
--       iconOnly (M8, the guild list's gap: lists.md): the texture at size and no word, whatever
--       the marker choices, so never an empty slot; budget is not used and the width is size
--   MarkerSlot.Hide(slot)  both hidden
--   MarkerSlot.GAP (2)  the icon-to-word gap, for callers that budget a word's room
local MarkerSlot = {}
ns.MarkerSlot = MarkerSlot

local Marker, Format, Icons = ns.Marker, ns.Format, ns.Icons

local GAP = 2 -- DESIGN.md Rating Words: the word 2 right of the icon
MarkerSlot.GAP = GAP -- read by the Group Finder integrations, which lay slots out around it
local ELLIPSIS = "\226\128\166" -- "…", U+2026

function MarkerSlot.New(parent)
  local slot = {
    tex = parent:CreateTexture(nil, "ARTWORK"),
    text = parent:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall"),
  }
  MarkerSlot.Hide(slot)
  return slot
end

function MarkerSlot.Hide(slot)
  slot.tex:Hide()
  slot.text:Hide()
end

-- The UTF-8 characters of s.
local function letters(s)
  local out = {}
  for ch in s:gmatch("[%z\1-\127\192-\255][\128-\191]*") do out[#out + 1] = ch end
  return out
end

-- word in fs, escaped, cut with "…" at a whole letter until it fits budget (nil: no limit);
-- false when not even its first letter and "…" fit, or when whole is set and the word is wider than
-- budget (it is then never cut).
local function fit(fs, word, budget, whole)
  fs:SetText(Format.Escape(word))
  if budget == nil or fs:GetStringWidth() <= budget then return true end
  if whole then return false end
  local chars = letters(word)
  for n = #chars - 1, 1, -1 do
    local cut = (table.concat(chars, "", 1, n):gsub(" +$", ""))
    fs:SetText(Format.Escape(cut) .. ELLIPSIS)
    if fs:GetStringWidth() <= budget then return true end
  end
  return false
end

function MarkerSlot.Set(slot, status, opts)
  local word = Marker.Word(status)
  if word == nil then
    MarkerSlot.Hide(slot)
    return 0
  end
  local tex, text, size = slot.tex, slot.text, opts.size
  local showWord = false
  if not opts.iconOnly and Marker.ShowWord() then
    showWord = fit(text, word, opts.budget, opts.wholeWord and Marker.ShowIcon())
  end
  local showIcon = Marker.ShowIcon() or not showWord
  tex:SetSize(size, size)
  tex:SetTexture(Icons.Path(status))
  tex:SetShown(showIcon)
  text:SetShown(showWord)
  local width = showIcon and size or 0
  if showWord then
    text:SetTextColor(Icons.TextColor(status))
    if showIcon then
      text:SetPoint("LEFT", tex, "RIGHT", GAP, 0)
      width = width + GAP
    else
      text:SetPoint("LEFT", tex, "LEFT", 0, 0)
    end
    width = width + text:GetStringWidth()
  end
  return width
end
