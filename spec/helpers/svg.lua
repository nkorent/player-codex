-- A tiny reader for the flat SVGs of assets/source and the logo wrapper of
-- tools/make-media.sh: enough to check element names and attributes, not a full XML
-- parser (no CDATA, no entities, attribute values in double quotes).
--   svg.strip(text)   text without <!-- --> comments
--   svg.parse(text)   the elements in document order, comments stripped: each
--                     { name = "circle", attrs = { cx = "32", ... } }; closing tags and
--                     the <?xml?> declaration are skipped. Raises for any text in a tag
--                     that is not a name="value" attribute (single quotes, no quotes, a
--                     bare word): an attribute it cannot read must not pass unseen
local M = {}

function M.strip(text)
  return (text:gsub("<!%-%-.-%-%->", ""))
end

function M.parse(text)
  local out = {}
  for name, rest in M.strip(text):gmatch("<([%a][%w:]*)(.-)/?>") do
    local attrs = {}
    for k, v in rest:gmatch('([%w%-:]+)="([^"]*)"') do attrs[k] = v end
    local unread = rest:gsub('[%w%-:]+="[^"]*"', ""):gsub("%s", "")
    if unread ~= "" then error(("svg: <%s> has text that is not a name=\"value\" attribute: %s"):format(name, unread), 2) end
    out[#out + 1] = { name = name, attrs = attrs }
  end
  return out
end

return M
