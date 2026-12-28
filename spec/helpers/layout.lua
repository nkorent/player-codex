-- Layout checks over the fake client (TASK-020, LOC-006, plan D4/D5). Each check returns a
-- list of problems naming the text, so a failing spec prints what does not fit.
--   layout.profiles([files]) -> { { name, locale, strings? } }  the long pseudo-locale
--       (+40%, deDE fonts), the CJK one (zhCN fonts), then one profile for every
--       Locales/<code>.lua in files (default the TOC): TASK-019's translations run every
--       layout spec with no extra code
--   layout.load(profile[, opts]) -> ui.load(...)  GetLocale and the fonts follow
--       profile.locale; a pseudo profile registers its strings right after Locale.lua and
--       loads no translation file, a real one loads the TOC as it is
--   layout.texts(root)  the shown FontStrings with text under root
--   layout.inside(fake, root)  every such text stays inside its holder (its parent; a check
--       button's label sits beside the box, so its holder is the button's parent) and inside
--       root, and is never lower than one of its lines (the AC: no FontString exceeds its
--       parent region); a DropdownButton's own text (WowStyle1DropdownTemplate: 10 high for a
--       GameFontHighlight line, MenuTemplates.xml:20-26) is Blizzard's sizing and only checked
--       for staying inside (TASK-040)
--   layout.drawn(fake, w)  the box w is drawn in: a frame's rect, a text's widest drawn line
--       placed by its justifyH (default centre) and justifyV (default middle)
--   layout.apart(fake, list | root)  no two drawn boxes overlap (touching is fine)
--   layout.tooltip(fake[, max[, tip]]) -> width, problems  GameTooltip's (or tip's: a tooltip
--       from GameTooltipTemplate, spec/helpers/lfg_forever.lua) content width:
--       max(minimum width, the widest non-wrapping line); line 1 is in the header font, a
--       double line is its two texts plus DOUBLE_GAP; a problem for each non-wrapping line
--       wider than max and for each wrapped line with a word (or wide character) wider
-- Not checked here (in game, TASK-021): the width wrapped lines take when every line wraps,
-- menu widths and StaticPopup geometry (the client sizes them), real glyph shapes.
local ui = require("spec.helpers.ui")
local text = require("spec.helpers.text")
local pseudo = require("spec.helpers.pseudo")
local K = assert(loadfile("tools/locale-keys.lua"))("--lib")
local layout = { EPS = 0.01, DOUBLE_GAP = 20 } -- DOUBLE_GAP: between a double line's texts (C side)

function layout.profiles(files)
  local out = {
    { name = "long (+40%, deDE fonts)", locale = "deDE", strings = pseudo.table("long", "deDE") },
    { name = "CJK (zhCN fonts)", locale = "zhCN", strings = pseudo.table("cjk", "zhCN") },
  }
  for _, f in ipairs(files or ui.FILES) do
    if K.isTranslation(f) then
      local code = f:match("([^/]+)%.lua$")
      out[#out + 1] = { name = code, locale = code }
    end
  end
  return out
end

function layout.load(profile, opts)
  opts = opts or {}
  opts.locale = profile.locale
  if profile.strings then
    opts.strings = profile.strings
    local files = {}
    for _, f in ipairs(opts.files or ui.FILES) do
      if not K.isTranslation(f) then files[#files + 1] = f end
    end
    opts.files = files
  end
  return ui.load(opts)
end

local function walk(w, out)
  for _, c in ipairs(w._children) do
    if c.kind == "FontString" then
      if c:IsVisible() and (c.text or "") ~= "" then out[#out + 1] = c end
    else
      walk(c, out)
    end
  end
  return out
end
function layout.texts(root) return walk(root, {}) end

local function label(w)
  if w.kind == "FontString" then return ("%q"):format(w.text) end
  return tostring(w.name or (w.fontString and ("button %q"):format(tostring(w.fontString.text))) or w.kind)
end

-- A check button's label sits beside the box (CheckButtonTemplates.xml:51-61): its holder is
-- the button's parent; any other text's is its parent.
local function holder(fs)
  local p = fs:GetParent()
  if p.kind == "CheckButton" then return p:GetParent() end
  return p
end

-- A text on one of Blizzard's panel tabs (PanelTabButtonTemplate): the tabs hang under the window's
-- bottom edge by design (1.5.0, TASK-058), so such a text is held to its tab, not to the window.
local function onTab(fs)
  local p = fs:GetParent()
  while p do
    if p.template == "PanelTabButtonTemplate" then return true end
    p = p:GetParent()
  end
  return false
end

function layout.inside(fake, root)
  local problems, cache = {}, {}
  for _, fs in ipairs(layout.texts(root)) do
    local l, b, r, t = fake.rect(fs, cache)
    for _, h in ipairs(onTab(fs) and { holder(fs) } or { holder(fs), root }) do
      local pl, pb, pr, pt = fake.rect(h, cache)
      local over = math.max(pl - l, r - pr, pb - b, t - pt)
      if over > layout.EPS then
        problems[#problems + 1] = ("%s is %.2f outside %s"):format(label(fs), over, h == root and "the window" or "its parent")
      end
    end
    if fs:GetParent().kind ~= "DropdownButton" and t - b + layout.EPS < fake.textLayout(fs, r - l).lineHeight then
      problems[#problems + 1] = ("%s is lower than one of its lines"):format(label(fs))
    end
  end
  return problems
end

function layout.drawn(fake, w, cache)
  local l, b, r, t = fake.rect(w, cache)
  if w.kind ~= "FontString" then return l, b, r, t end
  local lay, tw = fake.textLayout(w, r - l), 0
  for i = 1, lay.lines do tw = math.max(tw, lay.widths[i] or 0) end
  tw = math.min(tw, r - l)
  local x = w.justifyH == "LEFT" and l or w.justifyH == "RIGHT" and r - tw or (l + r - tw) / 2
  local y = w.justifyV == "TOP" and t - lay.height or w.justifyV == "BOTTOM" and b or (b + t - lay.height) / 2
  return x, y, x + tw, y + lay.height
end

function layout.apart(fake, regions)
  if regions._children then regions = layout.texts(regions) end
  local problems, cache, boxes = {}, {}, {}
  for i, w in ipairs(regions) do boxes[i] = { layout.drawn(fake, w, cache) } end
  for i = 1, #regions do
    for j = i + 1, #regions do
      local a, c = boxes[i], boxes[j]
      local dx = math.min(a[3], c[3]) - math.max(a[1], c[1])
      local dy = math.min(a[4], c[4]) - math.max(a[2], c[2])
      if dx > layout.EPS and dy > layout.EPS then
        problems[#problems + 1] = ("%s overlaps %s"):format(label(regions[i]), label(regions[j]))
      end
    end
  end
  return problems
end

function layout.tooltip(fake, maxWidth, tip)
  local widest, problems = 0, {}
  tip = tip or fake.tooltip
  for i, line in ipairs(tip.lines) do
    local size = text.size(i == 1 and "GameTooltipHeaderText" or "GameTooltipText", fake.locale)
    if not line.wrap then
      local w = text.width(line[1] or "", size) + (line.leftOffset or 0)
      if line.right then w = w + layout.DOUBLE_GAP + text.width(line.right, size) end
      widest = math.max(widest, w)
      if maxWidth and w > maxWidth + layout.EPS then
        problems[#problems + 1] = ("tooltip line %d %q is %.1f wide"):format(i, line[1] or "", w)
      end
    else
      -- a wrapped line breaks at spaces: only a word wider than the cap cannot fit
      local w = text.unbreakable(line[1] or "", size) + (line.leftOffset or 0)
      if maxWidth and w > maxWidth + layout.EPS then
        problems[#problems + 1] = ("tooltip line %d %q has a word %.1f wide"):format(i, line[1] or "", w)
      end
    end
  end
  return math.max(tip.minWidth or 0, widest), problems
end

return layout
