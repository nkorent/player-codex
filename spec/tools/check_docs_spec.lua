-- tools/check-docs.lua on inline fixtures (the checklist format, the cross-references, the
-- PRD trace and the text checks), then the release's real docs against the build (TASK-021): the
-- commands the addon's own help prints, the settings page's labels and defaults, the TOC's
-- interface list, the shipped locales, the chat adapters, the quoted UI strings, the frame
-- names, the note limit, the licence, the project id, links that resolve, and a CHANGELOG
-- section the release check accepts. Every fact is read from the code, the TOC, LICENSE or
-- tools/curseforge-upload.sh at run time. What no machine can check, such as the prose
-- around those facts, is listed under Limits in spec/MUTATION_LOG.md.
-- The PRD (specs/product_specs.md) is read only where it exists (the public mirror has no
-- planning docs): luajit tools/check-docs.lua --prd <the PRD>.
local shell = require("spec.helpers.shell")
local toc = require("spec.helpers.toc")
local ui = require("spec.helpers.ui")

local q = shell.q
local D = assert(loadfile(shell.ROOT .. "/tools/check-docs.lua"))("--lib")
local TOC = shell.ROOT .. "/PlayerCodex/PlayerCodex_Mainline.toc"

local function read(path)
  local f = assert(io.open(shell.ROOT .. "/" .. path, "rb"))
  local s = f:read("*a"); f:close(); return s
end
local function src(t) return table.concat(t, "\n") .. "\n" end
local function exists(path)
  local f = io.open(shell.ROOT .. "/" .. path, "rb")
  if f then f:close() end
  return f ~= nil
end
-- The "#… <title>" section's text, up to the next heading of the same or a higher level.
local function section(text, title)
  local level, body = nil, {}
  for line in (text .. "\n"):gmatch("([^\n]*)\n") do
    local hashes, h = line:match("^(#+)%s+(.-)%s*$")
    if hashes and level and #hashes <= level then break end
    if level then body[#body + 1] = line end
    if hashes and h == title then level = #hashes end
  end
  assert(level, "no section " .. title)
  return table.concat(body, "\n")
end
local function sorted(list) -- unique, sorted
  local seen, out = {}, {}
  for _, v in ipairs(list) do if not seen[v] then seen[v] = true; out[#out + 1] = v end end
  table.sort(out)
  return out
end

local DOCS = { "README.md", "docs/curseforge.md" } -- the ones with a Commands table
local PUBLIC = { "README.md", "docs/curseforge.md", "CHANGELOG.md" }
local ALL = { "README.md", "docs/curseforge.md", D.CHECKLIST, "CHANGELOG.md" } -- every shipped doc
-- The text without the "#… <title>" section (up to the next heading of the same or a higher level).
local function without(text, title)
  local level, keep = nil, {}
  for line in (text .. "\n"):gmatch("([^\n]*)\n") do
    local hashes, h = line:match("^(#+)%s+(.-)%s*$")
    if level and hashes and #hashes <= level then level = nil end
    if hashes and h == title then level = #hashes end
    if not level then keep[#keep + 1] = line end
  end
  return table.concat(keep, "\n")
end
local function lineAt(text, pattern) -- the first line that matches
  for line in (text .. "\n"):gmatch("([^\n]*)\n") do
    if line:find(pattern) then return line end
  end
end
-- What a sentence says about hovering a name: "none" (shows no note), "note" or "unknown".
local function hoverClaim(sentence)
  local s = sentence:lower()
  if not s:find("hover", 1, true) then return nil end
  if s:find("shows no note", 1, true) or s:find("shows no player codex tooltip", 1, true) then return "none" end
  if s:find("shows your note", 1, true) or s:find("shows the note", 1, true) then return "note" end
  return "unknown"
end
local function sentences(line)
  local out = {}
  for sentence in (line .. " "):gmatch("(.-%.)%s") do out[#out + 1] = sentence end
  return out
end
local function older(a, b) -- "0.1.0" is older than "0.2.0", compared part by part as numbers
  local x, y = { a:match("^(%d+)%.(%d+)%.(%d+)$") }, { b:match("^(%d+)%.(%d+)%.(%d+)$") }
  for i = 1, 3 do
    if tonumber(x[i]) ~= tonumber(y[i]) then return tonumber(x[i]) < tonumber(y[i]) end
  end
  return false
end
local function gameVersions() -- "1.60.1", "12.1.5", "12.1.7": the TOC's interface list
  local versions = {}
  for n in toc.parse(TOC).meta.Interface:gmatch("%d+") do
    n = tonumber(n)
    versions[#versions + 1] = ("%d.%d.%d"):format(math.floor(n / 10000), math.floor(n / 100) % 100, n % 100)
  end
  return versions
end

describe("tools/check-docs.lua", function()
  local GOOD = {
    "# Checklist", "", "## Before you start", "", "1. Setup, not an item.", "",
    "## Must-check: first", "", "### Group",
    "- [ ] **BG-01** [Both] Play a match.",
    "- [ ] **BG-02** [Forever] Note a teammate.", "",
    "## Nice-to-check", "",
    "- [ ] **NW-01** [Retail] Look at the window.",
  }

  describe("the checklist", function()
    it("reads each item's id, clients, tier, line and text (CK1)", function()
      local items, problems = D.checklist(src(GOOD))
      assert.same({}, problems)
      assert.same({
        { id = "BG-01", client = "Both", tier = "must", line = 10, text = "Play a match." },
        { id = "BG-02", client = "Forever", tier = "must", line = 11, text = "Note a teammate." },
        { id = "NW-01", client = "Retail", tier = "nice", line = 15, text = "Look at the window." },
      }, items)
    end)

    it("refuses a second item with the same id, naming both lines (CK2)", function()
      local t = { unpack(GOOD) }
      t[#t + 1] = "- [ ] **BG-01** [Both] Again."
      local items, problems = D.checklist(src(t))
      assert.same({ "checklist line 16: BG-01: also the id of line 10" }, problems)
      assert.equals(3, #items)
    end)

    for _, case in ipairs({
      { "- [ ] BG-03 [Both] No bold id.", "an item reads" },
      { "- [ ] **B-03** [Both] Short id.", "an item reads" },
      { "- [ ] **BG-3** [Both] One digit.", "an item reads" },
      { "- [ ] **BG-03** Both no brackets.", "an item reads" },
      { "- [x] **BG-03** [Both] Ticked in the file.", "an item reads" },
      { "  - [ ] **BG-03** [Both] Indented.", "an item reads" },
      { "* [ ] **BG-03** [Both] Star bullet.", "an item reads" },
      { "- [ ] **BG-03** [Classic] Unknown client.", "[Classic] is not Forever, Retail or Both" },
      { "- [ ] **BG-03** [both] Lower case.", "[both] is not Forever, Retail or Both" },
      { "- [ ] **BG-03** [Both]", "an item reads" },
      { "- [ ] **BG-03** [Both]   ", "an item reads" },
    }) do
      it("refuses the malformed item '" .. case[1] .. "' (CK3)", function()
        local t = { unpack(GOOD) }
        t[#t + 1] = case[1]
        local items, problems = D.checklist(src(t))
        assert.equals(1, #problems)
        assert.truthy(problems[1]:find("checklist line 16: ", 1, true), problems[1])
        assert.truthy(problems[1]:find(case[2], 1, true), problems[1])
        assert.equals(3, #items)
      end)
    end

    it("refuses an item outside the two tiers, before them or under another heading (CK4)", function()
      local t = { "- [ ] **AA-01** [Both] Too early." }
      for _, l in ipairs(GOOD) do t[#t + 1] = l end
      t[#t + 1] = "## Reporting"
      t[#t + 1] = "- [ ] **AA-02** [Both] Under another heading."
      local _, problems = D.checklist(src(t))
      assert.same({
        "checklist line 1: AA-01: outside the Must-check and Nice-to-check sections",
        "checklist line 18: AA-02: outside the Must-check and Nice-to-check sections",
      }, problems)
    end)

    it("keeps the tier through ### groups and needs an item in each tier (CK5)", function()
      local _, problems = D.checklist(src({ "## Nice-to-check", "### A", "- [ ] **AA-01** [Both] x." }))
      assert.same({ "checklist: no item under '## Must-check'" }, problems)
      _, problems = D.checklist(src({ "## Must-check", "- [ ] **AA-01** [Both] x." }))
      assert.same({ "checklist: no item under '## Nice-to-check'" }, problems)
    end)

    it("opens a tier only with a heading that starts with its name (CK18)", function()
      local t = { unpack(GOOD) }
      t[#t + 1] = "## What a Must-check failure needs"
      t[#t + 1] = "- [ ] **AA-01** [Both] Not in a tier."
      local _, problems = D.checklist(src(t))
      assert.same({ "checklist line 17: AA-01: outside the Must-check and Nice-to-check sections" }, problems)
    end)

    it("reads CRLF files as LF (CK6)", function()
      local items, problems = D.checklist((src(GOOD):gsub("\n", "\r\n")))
      assert.same({}, problems)
      assert.equals("Play a match.", items[1].text)
    end)
  end)

  describe("the PRD trace", function()
    local PRD = {
      "### 3.1 Storage (`DATA`)", "",
      "- `PRD-DATA-REQ-001` The system shall store all notes.", "",
      "**Acceptance criteria**",
      "- First criterion here.",
      "- Second criterion here.", "",
      "---", "",
      "### 3.2 Menu (`MENU`)", "",
      "**Acceptance criteria**",
      "- In a battleground, it works.", "",
      "**Out of scope**",
      "- Not a criterion.", "",
      "## 4) Traceability", "",
      "### In-game trace", "",
      "| Ref | Starts with | Covered by |",
      "|---|---|---|",
      "| DATA-AC1 | First criterion | spec/x_spec.lua |",
      "| DATA-AC2 | Second | BG-01, `spec/x_spec.lua` |",
      "| MENU-AC1 | In a battleground | BG-02 |",
      "| PRD-DATA-REQ-001 | The system shall store | NW-01 |", "",
      "## 5) Open questions",
      "| DATA-AC9 | outside the trace | BG-01 |",
    }
    local ROW -- the line of the first trace row (DATA-AC1)
    for i, l in ipairs(PRD) do
      if l:find("| DATA-AC1 ", 1, true) == 1 then ROW = ROW or i end
    end
    local function problems(t)
      local items = D.checklist(src(GOOD))
      return D.traceProblems(src(t), items, function(p) return p == "spec/x_spec.lua" end)
    end
    local function with(i, row)
      local t = { unpack(PRD) }
      t[i] = row
      return t
    end

    it("numbers the acceptance criteria per feature block and keeps the requirements (CK7)", function()
      assert.same({
        { ref = "DATA-AC1", text = "First criterion here.", line = 6 },
        { ref = "DATA-AC2", text = "Second criterion here.", line = 7 },
        { ref = "MENU-AC1", text = "In a battleground, it works.", line = 14 },
      }, (D.criteria(src(PRD))))
      assert.same({ ["PRD-DATA-REQ-001"] = "The system shall store all notes." }, D.requirements(src(PRD)))
    end)

    it("reads the rows of the In-game trace table only (CK8)", function()
      local rows = D.trace(src(PRD))
      assert.equals(4, #rows)
      assert.same({ "DATA-AC1", "DATA-AC2", "MENU-AC1", "PRD-DATA-REQ-001" },
        { rows[1].ref, rows[2].ref, rows[3].ref, rows[4].ref })
      assert.same({ "BG-01", "spec/x_spec.lua" }, rows[2].cover)
      assert.equals(ROW + 1, rows[2].line)
    end)

    it("passes a complete, true table (CK9)", function()
      assert.same({}, problems(PRD))
    end)

    it("names a criterion without a row (CK10)", function()
      local t = { unpack(PRD) }
      table.remove(t, ROW + 2) -- MENU-AC1's row
      assert.same({ "PRD line 14: MENU-AC1 has no trace row" }, problems(t))
    end)

    for _, case in ipairs({
      { "| DATA-AC3 | First | BG-01 |", "DATA-AC3: no such acceptance criterion or requirement" },
      { "| PRD-DATA-REQ-002 | The | BG-01 |", "PRD-DATA-REQ-002: no such acceptance criterion or requirement" },
      { "| DATA-AC1 | Second criterion | BG-01 |", "DATA-AC1: does not start with \"Second criterion\"" },
      { "| DATA-AC1 | first criterion | BG-01 |", "DATA-AC1: does not start with \"first criterion\"" },
      { "| DATA-AC1 | criterion here | BG-01 |", "DATA-AC1: does not start with \"criterion here\"" },
      { "| DATA-AC1 |  | BG-01 |", "DATA-AC1: does not start with \"\"" },
      { "| DATA-AC1 | First | BG-09 |", "DATA-AC1: BG-09 is not in the checklist" },
      { "| DATA-AC1 | First | spec/y_spec.lua |", "DATA-AC1: spec/y_spec.lua does not exist" },
      { "| DATA-AC1 | First | spec/x.lua |", "DATA-AC1: 'spec/x.lua' is neither a checklist id nor a spec file" },
      { "| DATA-AC1 | First | BG-01x |", "DATA-AC1: 'BG-01x' is neither a checklist id nor a spec file" },
      { "| DATA-AC1 | First |  |", "DATA-AC1: covered by nothing" },
      { "| DATA-AC1 | First | BG-01 | extra |", "a trace row has 3 cells, not 4" },
    }) do
      it("refuses the row '" .. case[1] .. "' (CK11)", function()
        local got, hit = problems(with(ROW, case[1])), false
        for _, p in ipairs(got) do
          if p:find("PRD line " .. ROW .. ": " .. case[2], 1, true) then hit = true end
        end
        assert.is_true(hit, table.concat(got, "\n"))
      end)
    end

    it("refuses a second row for one criterion (CK12)", function()
      local t = { unpack(PRD) }
      table.insert(t, ROW + 1, "| DATA-AC1 | First | BG-01 |")
      assert.same({ "PRD line " .. (ROW + 1) .. ": DATA-AC1: a second row" }, problems(t))
    end)

    it("refuses a PRD without trace rows (CK13)", function()
      local t = {}
      for i = 1, ROW - 5 do t[i] = PRD[i] end
      local got = problems(t)
      assert.equals("PRD: no rows under '### In-game trace'", got[1])
      assert.equals(4, #got)
    end)

    it("reads the table under the '### In-game trace' heading only, not under one that mentions it (CK19)", function()
      local rows = D.trace(src({ "### Notes on the In-game trace", "| DATA-AC1 | First | BG-01 |" }))
      assert.same({}, rows)
    end)

    it("ends a criteria list at a rule or a heading outside a feature block, and skips a blank bullet (CK20)", function()
      local list = D.criteria(src({
        "### 3.1 Storage (`DATA`)", "**Acceptance criteria**", "- One.", "- ", "-  Indented text.", "---",
        "- After the rule.", "## 4) Traceability", "**Acceptance criteria**", "- Outside a feature block.",
      }))
      assert.same({ { ref = "DATA-AC1", text = "One.", line = 3 } }, list)
    end)

    it("reads an indented requirement bullet (CK21)", function()
      assert.same({ ["PRD-DATA-REQ-002"] = "The system shall also store." },
        D.requirements(src({ "- Group:", "  - `PRD-DATA-REQ-002` The system shall also store." })))
    end)
  end)

  describe("the cross-references", function()
    local function items(...)
      local t = { unpack(GOOD) }
      for i, text in ipairs({ ... }) do t[#t + 1] = ("- [ ] **CC-0%d** [Both] %s"):format(i, text) end
      return (D.checklist(src(t)))
    end

    it("names an id an item's text gives that no item has (CK22)", function()
      assert.same({}, D.refProblems(items("As BG-01 and NW-01.", "No ids here.")))
      assert.same({
        "checklist line 16: CC-01 names BG-92, which is not an item",
        "checklist line 17: CC-02 names XX-02, which is not an item",
      }, D.refProblems(items("As BG-92 and BG-01.", "Like XX-02, but not ABC-03 or AB-1.")))
    end)

    it("reads an id as a whole word (CK23)", function()
      assert.same({ "XX-02" }, D.idRefs("BG-01, XX-02, ABC-03, AB-1, BG-02x, 7BG-03.", { ["BG-01"] = true, ["BG-02"] = true }))
    end)

    it("checks a pointer to a requirement or an open question against the PRD (CK24)", function()
      local prd = src({ "- `PRD-DATA-REQ-007` The system shall.", "- OQ-001 Which menu tag?" })
      local list = items("Per DATA-007 and OQ-001, as BG-01.", "Per DATA-008, OQ-009 and COMPAT-007.")
      assert.same({
        "checklist line 17: CC-02 points to DATA-008, which the PRD does not have",
        "checklist line 17: CC-02 points to OQ-009, which the PRD does not have",
        "checklist line 17: CC-02 points to COMPAT-007, which the PRD does not have",
      }, D.prdRefProblems(list, prd))
      assert.same({ ["OQ-001"] = true }, D.questions(prd))
    end)
  end)

  describe("the text checks", function()
    it("reads the straight-quoted strings outside code spans and attributes (CK25)", function()
      local got = D.quoted(src({
        'Say "one" and `"two"` and “three” and "four five".',
        '<img alt="six" src="x"> then "seven"',
        'one lone " quote',
      }))
      local list = {}
      for _, q in ipairs(got) do list[#list + 1] = q.line .. ":" .. q.text end
      assert.same({ "1:one", "1:four five", "2:seven" }, list)
    end)

    local SOURCES = { "Chat ratings paused: %s. Back when it ends.", "%d notes found in Character Notes",
      "Recent errors: %s", "%s adapter off: %s is missing", "edited %s@@when", "Player Codex",
      "Show status icons in chat", "100%% sure %d", "%s: open your codex", "%dd ago", "and %d more" }
    local function unknown(text)
      return D.unknownQuoted(src({ text }), SOURCES)
    end

    for _, quote in ipairs({ "Chat ratings paused: PvP match. Back when it ends.", "N notes found in Character Notes",
      "Recent errors", "Recent errors: none", "adapter off", "edited …", "edited today", "Player Codex:",
      "Show status icons in chat", "100% sure 5", "notes found in Character Notes", "open your codex",
      "and 3 more", "and N more", "1,250 notes found in Character Notes",
    }) do
      it("accepts the quote '" .. quote .. "' of the addon's strings (CK26)", function()
        assert.same({}, unknown('A "' .. quote .. '" quote.'))
      end)
    end

    for _, quote in ipairs({ "Chat paused.", "Show icons", "More Recent errors", "Type more.", "anything", "Nothing", "5",
      "recent errors" }) do
      it("refuses the quote '" .. quote .. "' that no string of the addon can show (CK27)", function()
        assert.same({ ('line 1: "%s" is not text the addon shows'):format(quote) }, unknown('A "' .. quote .. '" quote.'))
      end)
    end

    it("lists one problem per unknown quote with its line (CK28)", function()
      assert.same({ 'line 2: "Nope" is not text the addon shows', 'line 3: "No." is not text the addon shows' },
        D.unknownQuoted(src({ '"Player Codex"', '"Nope"', '"edited today" "No."' }), SOURCES))
    end)

    local CFG = { addon = { ["/playercodex"] = true }, other = { ["/reload"] = true, ["/who"] = true },
      subs = { debug = true } }
    for _, text in ipairs({ "`/playercodex`", "`/playercodex debug`", "`/playercodex Debug`",
      "`/playercodex <name>`", "`/PlayerCodex  Thrall   Doomhammer`", "`/playercodex thrall-doomhammer`",
      "`/reload`", "Type `/reload` or /who now.", "in Interface/AddOns/PlayerCodex and docs/curseforge.md",
      "(/who results), 1000 / 1000 and _forever_/WTF", "say \"/who\" or “/who”", "see https://example.com/who",
    }) do
      it("accepts the commands in '" .. text .. "' (CK29)", function()
        assert.same({}, D.commandProblems(text, CFG))
      end)
    end

    for _, case in ipairs({
      { "`/playercodex dbg`", "line 1: /playercodex takes no 'dbg': it is not a subcommand and does not look like a name" },
      { "`/playercodex status`", "takes no 'status'" },
      { "type /codex reload", "line 1: /codex is not a command of the addon or one of Blizzard's the docs may name" },
      { "`/foo bar`", "line 1: /foo is not a command" },
      { "x\nsee /nothing here", "line 2: /nothing is not a command" },
      { "`/Reload` and `/PLAYERCODEX dbg`", "/PLAYERCODEX takes no 'dbg'" },
    }) do
      it("names the problem in '" .. case[1]:gsub("\n", " | ") .. "' (CK30)", function()
        local got = D.commandProblems(case[1], CFG)
        assert.truthy(got[1], "no problem")
        assert.truthy(got[1]:find(case[2], 1, true), table.concat(got, "\n"))
      end)
    end

    it("reads commands in code spans with their arguments and in prose without (CK31)", function()
      local got = {}
      for _, c in ipairs(D.commands(src({ "Use `/a b c` or /d, then `x /e` (/f).", "`/g`" }))) do
        got[#got + 1] = ("%d %s [%s] %s"):format(c.line, c.cmd, c.args, tostring(c.span))
      end
      table.sort(got)
      assert.same({ "1 /a [b c] true", "1 /d [] false", "1 /f [] false", "2 /g [] true" }, got)
    end)

    for _, case in ipairs({ { "2026-11-29", true }, { "2028-02-29", true }, { "2000-02-29", true }, { "2026-12-31", true },
      { "2026-01-01", true }, { "1900-02-29", false }, { "2026-02-29", false }, { "2026-13-01", false },
      { "2026-00-10", false }, { "2026-04-31", false }, { "9999-99-99", false }, { "2026-1-1", false },
      { "2026-11-00", false }, { "", false } }) do
      it("rules '" .. case[1] .. "' " .. (case[2] and "a date" or "no date") .. " (CK32)", function()
        assert.equals(case[2], D.validDate(case[1]))
      end)
    end

    it("blanks code spans and keeps the lines (CK33)", function()
      assert.equals("a   b\nc  d", D.withoutCode("a `x` b\nc `y z`d"))
    end)
  end)

  describe("the command line", function()
    local tmp
    before_each(function() tmp = shell.tmpdir() end)
    after_each(function() shell.rm(tmp) end)
    -- The tool copied into a repo at tmp, run from / as a maintainer runs it: a bare luajit.
    local function cli(checklist, args)
      shell.write(tmp .. "/tools/check-docs.lua", read("tools/check-docs.lua"))
      if checklist then shell.write(tmp .. "/docs/testing/in-game-checklist.md", checklist) end
      return shell.run("cd / && env -u LUA_PATH -u LUA_CPATH luajit " .. q(tmp .. "/tools/check-docs.lua")
        .. (args and (" " .. args) or ""))
    end

    it("passes its repo's checklist silently, from any directory (CK14)", function()
      local code, out = cli(src(GOOD))
      assert.equals(0, code, out)
      assert.equals("", out)
    end)

    it("prints each problem and exits 1 (CK15)", function()
      local t = { unpack(GOOD) }
      t[#t + 1] = "- [ ] **BG-01** [Both] Again."
      local code, out = cli(src(t))
      assert.equals(1, code)
      assert.equals("checklist line 16: BG-01: also the id of line 10\n", out)
    end)

    it("checks the PRD named by --prd against the checklist and its repo's specs (CK16)", function()
      shell.write(tmp .. "/spec/real_spec.lua", "")
      shell.write(tmp .. "/prd.md", src({ "### 3.1 A (`DATA`)", "**Acceptance criteria**", "- One.", "",
        "### In-game trace", "| DATA-AC1 | One | BG-09, spec/real_spec.lua, spec/none_spec.lua |" }))
      local code, out = cli(src(GOOD), "--prd " .. q(tmp .. "/prd.md"))
      assert.equals(1, code)
      assert.equals("PRD line 6: DATA-AC1: BG-09 is not in the checklist\n"
        .. "PRD line 6: DATA-AC1: spec/none_spec.lua does not exist\n", out)
    end)

    it("fails on a reference to an item that does not exist (CK34)", function()
      local t = { unpack(GOOD) }
      t[#t + 1] = "- [ ] **BG-03** [Both] As BG-92."
      local code, out = cli(src(t))
      assert.equals(1, code)
      assert.equals("checklist line 16: BG-03 names BG-92, which is not an item\n", out)
    end)

    it("fails on a pointer the PRD does not have (CK35)", function()
      local t = { unpack(GOOD) }
      t[#t + 1] = "- [ ] **BG-03** [Both] As COMPAT-007 and OQ-001."
      shell.write(tmp .. "/prd.md", src({ "- `PRD-COMPAT-REQ-007` The system shall.", "### In-game trace", "| Ref | Starts with | Covered by |" }))
      local code, out = cli(src(t), "--prd " .. q(tmp .. "/prd.md"))
      assert.equals(1, code)
      assert.truthy(out:find("checklist line 16: BG-03 points to OQ-001, which the PRD does not have", 1, true), out)
      assert.is_nil(out:find("COMPAT-007", 1, true), out)
    end)

    it("runs from the repo root with the documented relative path (CK36)", function()
      shell.write(tmp .. "/tools/check-docs.lua", read("tools/check-docs.lua"))
      shell.write(tmp .. "/docs/testing/in-game-checklist.md", src(GOOD))
      local code, out = shell.run("cd " .. q(tmp) .. " && env -u LUA_PATH -u LUA_CPATH luajit tools/check-docs.lua")
      assert.equals(0, code, out)
      assert.equals("", out)
    end)

    it("exits 2 on bad usage or an unreadable file (CK17)", function()
      assert.equals(2, (cli(nil))) -- no checklist
      assert.equals(2, (cli(src(GOOD), "--prd")))
      assert.equals(2, (cli(src(GOOD), "extra")))
      shell.write(tmp .. "/prd.md", "x\n")
      assert.equals(2, (cli(src(GOOD), "--prd " .. q(tmp .. "/prd.md") .. " extra")))
      assert.equals(2, (cli(src(GOOD), "--prd " .. q(tmp .. "/missing.md"))))
    end)
  end)
end)

describe("the release's docs", function()
  -- What the release's gate needs in the checklist: the battleground run, the debug report and its
  -- forced failure, the Retail smoke test; Glass's hover limit is a nice-to-check.
  local REQUIRED = {
    must = { "BG-01", "BG-02", "BG-03", "BG-04", "BG-05", "BG-06", "BG-07", "BG-08", "BG-09", "BG-10", "BG-11",
      "DB-01", "DB-02", "RT-04",
      -- 0.2.0: how ratings look, the settings column, the Group Finder on each client, a long word
      "MK-01", "MK-02", "MK-03", "MK-04", "MK-05", "MK-06", "MK-07", "MK-08", "MK-09",
      "ST-09", "ST-10", "ST-11", "ST-12", "ST-13", "ST-14", "ST-15",
      "LF-01", "LF-02", "LF-03", "LF-04", "LF-05", "LF-06", "LF-07", "LF-08", "LF-09",
      "PG-01", "PG-02", "PG-03", "PG-04", "PG-05", "PG-06", "PG-07", "LO-17",
      -- 0.2.1: every plate edge one physical pixel at any UI scale (TASK-030)
      "PE-01",
      -- 0.3.0: the Group Finder's right-click entries and their taint log, the tour, the What's new
      -- card, the player lists and their taint log, the settings column's hidden word boxes
      "RC-01", "RC-02", "RC-03", "RC-04", "RC-05", "RC-06",
      "TU-01", "TU-02", "TU-03", "TU-04", "TU-05", "TU-06", "TU-07", "TU-08", "TU-09", "TU-10", "TU-11",
      "WN-01", "WN-02", "WN-03", "WN-04", "WN-05", "WN-06",
      "PL-01", "PL-02", "PL-03", "PL-04", "PL-05", "PL-06", "PL-07", "PL-08", "PL-09", "PL-10",
      "ST-16", "ST-17",
      -- 1.0.0 (TASK-043): a real import per new source, the dropdown, its look and its lock
      "IM-05", "IM-06", "IM-07", "IM-08", "IM-09", "IM-10", "IM-11", "IM-12", "IM-13" },
    nice = { "GL-02" },
  }
  -- The Group Finder groups each test one client's own UI.
  local CLIENT_OF_GROUP = { LF = "Forever", PG = "Retail" }
  -- 0.3.0 items whose client is their point: the taint logs run on both clients (OQ-015, OQ-017),
  -- each menu and list surface on the client that has it
  local CLIENT_OF_ITEM = { ["RC-06"] = "Both", ["PL-08"] = "Both", ["RC-01"] = "Forever", ["RC-02"] = "Forever",
    ["RC-03"] = "Retail", ["RC-04"] = "Retail", ["PL-02"] = "Retail", ["PL-03"] = "Forever", ["PL-04"] = "Retail",
    -- 1.0.0: iWillRemember runs on Forever only, and stays disabled on Retail; Personal Player
    -- Notes' own-realm note is a Forever case; the other sources run on both clients
    ["IM-05"] = "Forever", ["IM-06"] = "Both", ["IM-07"] = "Both", ["IM-08"] = "Both", ["IM-09"] = "Forever",
    ["IM-11"] = "Retail" }

  it("hold a checklist the tool passes, with the items the release depends on (DO1)", function()
    local items, problems = D.checklist(read(D.CHECKLIST))
    assert.same({}, problems)
    local tier = {}
    for _, item in ipairs(items) do tier[item.id] = item.tier end
    for kind, ids in pairs(REQUIRED) do
      for _, id in ipairs(ids) do assert.equals(kind, tier[id], id .. " is not a " .. kind .. "-check item") end
    end
    for _, item in ipairs(items) do
      local client = CLIENT_OF_GROUP[item.id:sub(1, 2)] or CLIENT_OF_ITEM[item.id]
      if client then assert.equals(client, item.client, item.id) end
    end
  end)

  it("name only checklist ids that exist, in the checklist and in the other docs (DO14)", function()
    local items = D.checklist(read(D.CHECKLIST))
    assert.same({}, D.refProblems(items))
    local ids = {}
    for _, item in ipairs(items) do ids[item.id] = true end
    for _, path in ipairs(PUBLIC) do assert.same({}, D.idRefs(read(path), ids), path) end
  end)

  it("pass the tool's own run from the repo root, and with the PRD where there is one (DO15)", function()
    local code, out = shell.run("cd " .. q(shell.ROOT) .. " && luajit tools/check-docs.lua")
    assert.equals(0, code, out)
    assert.equals("", out)
    -- The planning folder is named in two pieces: the public mirror lacks it, and no spec's code
    -- may name it (export_public_spec).
    local prd = "spec" .. "s/product_specs.md"
    if not exists(prd) then return pending("the public mirror has no PRD") end
    code, out = shell.run("cd " .. q(shell.ROOT) .. " && luajit tools/check-docs.lua --prd " .. prd)
    assert.equals(0, code, out)
    assert.equals("", out)
  end)

  it("list exactly the commands the addon's own help prints (DO2)", function()
    local _, env, _, out = ui.load()
    env.SlashCmdList.PLAYERCODEX(42) -- not text: the help (slash_spec SC2)
    local help = {}
    for _, line in ipairs(out) do help[#help + 1] = line:match("^%s+(/%S.-): ") end
    assert.is_true(#help >= 3) -- <name>, debug, and the list (TASK-013)
    for _, path in ipairs(DOCS) do
      local listed = {}
      for cmd in section(read(path), "Commands"):gmatch("`(/playercodex[^`]*)`") do listed[#listed + 1] = cmd end
      assert.same(sorted(help), sorted(listed), path)
    end
  end)

  it("name no slash command but the addon's own and Blizzard's, and no made-up subcommand (DO3)", function()
    local _, env, fake, out = ui.load()
    env.SlashCmdList.PLAYERCODEX(42)
    local cfg = { addon = {}, subs = {}, -- Blizzard's own commands the docs may name: the one hand list
      other = { ["/reload"] = true, ["/console"] = true, ["/run"] = true, ["/dump"] = true, ["/who"] = true,
        ["/say"] = true, ["/fstack"] = true, ["/kick"] = true } } -- 1.2.0: /kick (SlashCommands.lua:867-875)
    local i = 1 -- SLASH_PLAYERCODEX1, 2, ... up to the first nil, as the client reads them
    while fake.global("SLASH_PLAYERCODEX" .. i) do
      cfg.addon[fake.global("SLASH_PLAYERCODEX" .. i):lower()] = true
      i = i + 1
    end
    assert.is_true(next(cfg.addon) ~= nil)
    for _, line in ipairs(out) do -- "/playercodex debug: ..." names its subcommand
      local sub = line:match("^%s+/%S+ (%a+): ")
      if sub then cfg.subs[sub:lower()] = true end
    end
    assert.is_true(cfg.subs.debug)
    for _, path in ipairs(ALL) do
      local text = read(path)
      assert.is_true(#D.commands(text) >= 1, path .. " names no command")
      assert.same({}, D.commandProblems(text, cfg), path)
    end
  end)

  it("name exactly the settings page's checkboxes and its import button (DO4)", function()
    local _, _, fake = ui.load()
    fake.settings.open()
    fake.settings.select(fake.settings.added[1])
    local shown = {}
    -- the check boxes (UICheckButtonTemplate; the word radios are TASK-029's prose)
    for _, w in ipairs(fake.findAll(function(w) return w.template == "UICheckButtonTemplate" end)) do
      shown[#shown + 1] = w.Text:GetText()
    end
    shown[#shown + 1] = fake.named("PlayerCodexSettingsImport"):GetText()
    assert.equals(11, #shown) -- 1.1.0: "Show the minimap button"; 1.2.0: "Ask to rate players who leave your group"; 1.3.0: "Accept shared notes"; 1.5.0: "Guild sync"
    local named = {}
    for label in section(read("README.md"), "Settings"):gmatch("\n%- %*%*(.-)%*%*") do named[#named + 1] = label end
    assert.same(sorted(shown), sorted(named))
  end)

  it("state the checkboxes' defaults as the page shows them, and the path to the page (DO13)", function()
    local _, _, fake = ui.load()
    fake.settings.open()
    local category = fake.settings.added[1]
    fake.settings.select(category)
    local checked = {}
    for _, w in ipairs(fake.findAll(function(w) return w.template == "UICheckButtonTemplate" end)) do
      checked[w.Text:GetText()] = w:GetChecked()
    end
    local stated = 0
    for label, state in read("README.md"):gmatch("%*%*([^*\n]-)%*%*: (%a+) by default") do
      assert.is_true(state == "on" or state == "off", label)
      assert.equals(state == "on", checked[label], label .. " is not " .. state .. " by default")
      stated = stated + 1
    end
    assert.equals(10, stated) -- 1.1.0: the minimap button; 1.2.0: the rate line; 1.3.0: shared notes; 1.5.0: Guild sync
    -- "Options, AddOns, <page>" and "Options > AddOns > <page>" lead to the page registered (1.0.1:
    -- ">" for the arrow the game's fonts lack, the docs as the addon's own text; an arrow left over
    -- is caught too)
    local name, seen = category:GetName(), 0
    for _, path in ipairs(ALL) do
      local text = read(path)
      for _, form in ipairs({ { "()Options,", "Options, AddOns, " }, { "()Options >", "Options > AddOns > " },
        { "()Options →", "Options > AddOns > " } }) do
        for pos in text:gmatch(form[1]) do
          local want = form[2] .. name
          assert.equals(want, text:sub(pos, pos + #want - 1), path .. " names another path to the settings")
          seen = seen + 1
        end
      end
    end
    assert.is_true(seen >= 3, "seen " .. seen)
    -- CurseForge's import steps: the page's own button
    local steps = section(read("docs/curseforge.md"), "Switching from Character Notes")
    assert.equals(fake.named("PlayerCodexSettingsImport"):GetText(), steps:match("click %*%*(.-)%*%*"))
    -- TASK-043: and the dropdown's label, as the block shows it
    local label = fake.named("PlayerCodexSettingsImportSource"):GetParent().Label:GetText()
    local choose = steps:match("\n2%. ([^\n]*)") -- the step that picks the addon
    assert.truthy(choose and choose:find('under "' .. label .. '"', 1, true), "step 2 does not name the dropdown's label")
  end)

  it("claim exactly the game versions of the TOC's interface list, and no other version (DO5)", function()
    local versions = gameVersions()
    for _, path in ipairs(DOCS) do
      local claimed = {}
      for v in section(read(path), "Supported game versions"):gmatch("%d+%.%d+%.%d+") do claimed[#claimed + 1] = v end
      assert.same(sorted(versions), sorted(claimed), path)
    end
    -- every other x.y.z in a doc is a game version or the addon's own (not the tool versions
    -- of the Development section); the CHANGELOG also names its earlier releases' headings
    local version = toc.parse(TOC).meta.Version
    local own, released = { [version] = true }, {}
    for _, v in ipairs(versions) do own[v] = true end
    -- the What's new card shows its news' version (News.Current: the last entry), which a patch
    -- release without news leaves behind the TOC's (1.0.1 shows 1.0.0's news, TASK-046)
    -- (1.1.0: every listed release's version, as the checklist's upgrade items name them)
    for v in read("PlayerCodex/Core/News.lua"):gmatch('version = "(%d+%.%d+%.%d+)"') do own[v] = true end
    for v in read("CHANGELOG.md"):gmatch("\n## (%d+%.%d+%.%d+)") do released[v] = older(v, version) end
    for _, path in ipairs(ALL) do
      local n = 0
      for v in without(read(path), "Development"):gmatch("%d+%.%d+%.%d+") do
        assert.is_true(own[v] == true or (path == "CHANGELOG.md" and released[v] == true), path .. " names version " .. v)
        n = n + 1
      end
      assert.is_true(n >= 1, path .. " names no version")
    end
  end)

  it("name Classic only as not supported, as the client check says (DO12)", function()
    local forever, retail, classic = ui.load({ client = "forever" }), ui.load({ client = "retail" }),
      ui.load({ client = "classic" })
    assert.is_true(forever.Client.Supported() and retail.Client.Supported())
    assert.is_false(classic.Client.Supported())
    local seen = 0
    for _, path in ipairs(ALL) do
      for line in (read(path) .. "\n"):gmatch("([^\n]*)\n") do
        if line:find("Classic", 1, true) then
          seen = seen + 1
          assert.truthy(line:find("not supported", 1, true), path .. ": " .. line)
        end
      end
    end
    assert.is_true(seen >= 3, "seen " .. seen)
  end)

  it("name every shipped language, and the right count (DO6)", function()
    local NAMES = { enUS = "English", deDE = "German", frFR = "French", esES = "Spanish", esMX = "Latin America",
      ptBR = "Brazilian Portuguese", itIT = "Italian", ruRU = "Russian", koKR = "Korean", zhCN = "Simplified",
      zhTW = "Traditional" }
    local codes = { "enUS" }
    for _, f in ipairs(toc.parse(TOC).files) do codes[#codes + 1] = f:match("^Locales\\(%a%a%u%u)%.lua$") end
    for _, path in ipairs(DOCS) do
      local text = read(path)
      assert.equals(#codes, tonumber(text:match("(%d+) languages")), path)
      for _, code in ipairs(codes) do assert.truthy(text:find(assert(NAMES[code], code), 1, true), path .. " lacks " .. code) end
    end
  end)

  it("claim one language count in README, on CurseForge and in the CHANGELOG, wherever they say it (DO10)", function()
    local counts = {}
    for _, path in ipairs(PUBLIC) do
      for n in read(path):gmatch("(%d+) languages") do counts[#counts + 1] = path .. ": " .. n end
    end
    assert.is_true(#counts >= #PUBLIC, table.concat(counts, ", "))
    for _, c in ipairs(counts) do
      assert.equals(counts[1]:match("%d+$"), c:match("%d+$"), table.concat(counts, ", "))
    end
  end)

  it("name the chat addons the TOC loads and Blizzard's chat, with a hover note for each but Glass (DO7)", function()
    local NO_HOVER = "Glass" -- honours Blizzard's sender filter, gives addons no hover hook (COMPAT-007)
    local adapters = {}
    for _, f in ipairs(toc.parse(TOC).files) do
      local name = f:match("^Integrations\\Compat\\(%w+)%.lua$")
      if name and name ~= "Compat" then adapters[#adapters + 1] = name end
    end
    assert.is_true(#adapters >= 3) -- Chattynator, ElvUI, Prat
    local supported = { "Blizzard chat" }
    for _, name in ipairs(adapters) do
      assert.is_true(name ~= NO_HOVER, "Glass has an adapter now: it may have a hover")
      supported[#supported + 1] = name
    end
    local withGlass = { unpack(supported) }
    withGlass[#withGlass + 1] = NO_HOVER
    -- README: one bullet each, and what each says about hovering
    local named = {}
    for line in (section(read("README.md"), "Chat addons") .. "\n"):gmatch("([^\n]*)\n") do
      local name = line:match("^%- %*%*([^*]-):?%*%*")
      if name then
        named[#named + 1] = name
        local claim = hoverClaim(line)
        assert.equals(name == NO_HOVER and "none" or "note", claim, line)
      end
    end
    assert.same(sorted(withGlass), sorted(named))
    -- CHANGELOG: "Works with a, b and c."
    local list = read("CHANGELOG.md"):match("Works with (.-)%.\n")
    assert.truthy(list)
    local changelog = {}
    for name in (list:gsub(" and ", ", ") .. ","):gmatch("%s*(.-),") do changelog[#changelog + 1] = name end
    assert.same(sorted(withGlass), sorted(changelog))
    -- CurseForge: "It works with a, b (…), c and d. In Glass …"
    local chat = lineAt(read("docs/curseforge.md"), "%*%*Chat addons%.%*%*")
    local works = chat:match("works with (.-)%. "):gsub("%b()", ""):gsub("Blizzard's chat", "Blizzard chat")
    local curse = {}
    for name in (works:gsub(" and ", ", ") .. ","):gmatch("%s*(.-)%s*,") do curse[#curse + 1] = name end
    assert.same(sorted(supported), sorted(curse))
    assert.truthy(chat:find(NO_HOVER, 1, true))
  end)

  it("say in every doc that Glass shows no note on hover (DO16)", function()
    local seen = 0
    for _, path in ipairs(ALL) do
      for line in (read(path) .. "\n"):gmatch("([^\n]*)\n") do
        if line:find("Glass", 1, true) and line:lower():find("hover", 1, true) then
          local claims = {}
          for _, sentence in ipairs(sentences(line)) do claims[hoverClaim(sentence) or "-"] = true end
          assert.is_true(claims.none == true, path .. ": " .. line)
          assert.is_nil(claims.note, path .. ": " .. line)
          seen = seen + 1
        end
      end
    end
    assert.is_true(seen >= 4, "seen " .. seen) -- README, CurseForge, CHANGELOG, the checklist
  end)

  it("name the note limit, the counter and the settings as the code has them (DO17)", function()
    local ns = ui.load()
    local limit = tostring(ns.Store.MAX_COMMENT)
    local seen = 0
    for _, path in ipairs(PUBLIC) do
      for n in read(path):gmatch("[Uu]p to (%d+) characters") do
        assert.equals(limit, n, path)
        seen = seen + 1
      end
    end
    assert.equals(3, seen)
    local checklist = read(D.CHECKLIST)
    for n in checklist:gmatch("(%d+)%-character note") do assert.equals(limit, n) end
    for a, b in checklist:gmatch("(%d+) / (%d+)") do assert.same({ limit, limit }, { a, b }) end
    for n in checklist:gmatch("Type (%d+) ") do assert.equals(limit, n) end
    for n in checklist:gmatch("the field keeps (%d+)") do assert.equals(limit, n) end
    assert.truthy(checklist:find(limit .. " / " .. limit, 1, true))
    assert.truthy(checklist:find(limit .. "-character note", 1, true))
  end)

  it("name the licence of LICENSE and the project of the upload script (DO18)", function()
    local version = read("LICENSE"):match("^%s*GNU GENERAL PUBLIC LICENSE%s+Version (%d+),")
    assert.truthy(version, "LICENSE is not the GNU GPL")
    local spdx = "GPL-" .. version .. ".0"
    assert.truthy(section(read("README.md"), "License"):find("^%s*" .. spdx:gsub("%p", "%%%0") .. ","), "README's licence is not " .. spdx)
    local id = read("tools/curseforge-upload.sh"):match("CF_PROJECT_ID:%-(%d+)}")
    assert.truthy(id)
    assert.truthy(read("docs/curseforge.md"):find("CurseForge project " .. id, 1, true))
  end)

  it("quote only text the addon shows, in straight quotes (DO11)", function()
    local K = assert(loadfile(shell.ROOT .. "/tools/locale-keys.lua"))("--lib")
    local ns = ui.load()
    local sources = {}
    for _, k in ipairs(K.keys(shell.ROOT)) do
      local forms = k.plural and ns.Locale.ENGLISH_PLURALS[k.key]
      if forms then
        sources[#sources + 1] = forms.one
        sources[#sources + 1] = forms.other
      else
        sources[#sources + 1] = k.key
      end
    end
    assert.is_true(#sources >= 50)
    for _, path in ipairs(ALL) do assert.same({}, D.unknownQuoted(read(path), sources), path) end
    assert.is_true(#D.quoted(read(D.CHECKLIST)) >= 20)
  end)

  it("name only frames the addon creates (DO19)", function()
    local ns, env, fake = ui.load({ db = { version = 1, client = "forever", notes = {
      ["thrall doomhammer"] = { name = "Thrall Doomhammer", status = "positive", comment = "x", created = 1, updated = 1, source = "codex" } } } })
    env.SlashCmdList.PLAYERCODEX("") -- the list
    ns.NoteWindow.Open("thrall doomhammer")
    fake.settings.open()
    fake.settings.select(fake.settings.added[1])
    local saved = toc.parse(TOC).meta.SavedVariables
    local seen = 0
    for _, path in ipairs(ALL) do
      for frame in read(path):gmatch("PlayerCodex[A-Z]%w*") do
        assert.is_true(frame == saved or fake.named(frame) ~= nil, path .. " names " .. frame)
        seen = seen + 1
      end
    end
    assert.is_true(seen >= 3, "seen " .. seen)
  end)

  it("name as hover labels only controls that have one (DO20)", function()
    local ns, env, fake = ui.load({ db = { version = 1, client = "forever", notes = {
      ["thrall doomhammer"] = { name = "Thrall Doomhammer", status = "positive", comment = "x", created = 1, updated = 1, source = "codex" } } } })
    ns.ListWindow.Open()
    local list = env.PlayerCodexListWindow
    for _, b in ipairs(list.Toggles) do assert.is_function(b.scripts.OnEnter) end
    local rows = list.ScrollBox:GetFrames()
    assert.is_true(#rows >= 1)
    assert.is_function(rows[1].Delete.scripts.OnEnter)
    local function withHover() -- the standing buttons: list filters, then the note window's three
      return #fake.findAll(function(w) return w.status ~= nil and w.kind == "Button" and w.scripts.OnEnter ~= nil end)
    end
    assert.equals(3, withHover())
    ns.NoteWindow.Open("thrall doomhammer")
    assert.equals(6, withHover())
    -- the search box's clear button is Blizzard's template's: no tooltip of ours
    local hover = {}
    hover.clear = list.Search.clearButton.scripts.OnEnter ~= nil
    local item = lineAt(read(D.CHECKLIST), "%*%*AX%-03%*%*")
    assert.truthy(item:find("standing buttons", 1, true))
    assert.truthy(item:find("list filters", 1, true))
    assert.truthy(item:find("row's X", 1, true))
    assert.equals(hover.clear, item:find("clear button", 1, true) ~= nil)
  end)

  it("name the ways a rating shows, the word sources and the word limit as the settings page has them (DO21)", function()
    local ns, _, fake = ui.load()
    fake.settings.open()
    fake.settings.select(fake.settings.added[1])
    local labels = { -- the two check boxes, then the two word-source radios (UIRadioButtonTemplate's .text)
      fake.named("PlayerCodexSettingsShowIcon").Text:GetText(), fake.named("PlayerCodexSettingsShowWord").Text:GetText(),
      fake.named("PlayerCodexSettingsWordsDefault").text:GetText(), fake.named("PlayerCodexSettingsWordsCustom").text:GetText(),
    }
    local limit, seen = tostring(ns.Marker.MAX_WORD), 0
    for _, path in ipairs(DOCS) do
      local line = lineAt(read(path), "^%- %*%*How ratings look%.%*%*")
      assert.truthy(line, path .. " has no How ratings look bullet")
      for _, label in ipairs(labels) do assert.truthy(line:find('"' .. label .. '"', 1, true), path .. " lacks " .. label) end
      assert.truthy(line:find(" or both", 1, true), path .. ": icon, word or both")
    end
    for _, path in ipairs(PUBLIC) do
      for n in read(path):gmatch("up to (%d+) letters") do
        assert.equals(limit, n, path)
        seen = seen + 1
      end
    end
    assert.is_true(seen >= 3, "seen " .. seen) -- README, CurseForge, CHANGELOG
  end)

  it("name the Group Finder surfaces of each client the TOC hooks, its toggle and its pause (DO22)", function()
    -- what each Group Finder file decorates, in the docs' words (04-components/group-finder.md)
    local SURFACES = { Forever = { "Forever", "LFG browse list" }, Retail = { "Retail", "Premade Groups", "applicant" } }
    -- one line names a marker and every word, and is not about the right-click menus (their line
    -- names the marker of a noted player's entry too: RD06 survived on it, TASK-033)
    local function describes(text, words)
      for line in (text .. "\n"):gmatch("([^\n]*)\n") do
        local all = line:find("marker", 1, true) ~= nil and not line:lower():find("right-click", 1, true)
        for _, w in ipairs(words) do all = all and line:find(w, 1, true) ~= nil end
        if all then return true end
      end
      return false
    end
    -- the files that draw no marker: the shared core and the right-click menus (M8, TASK-033/034);
    -- any other Group Finder file is a marker surface the docs must describe
    local NO_MARKERS = { GroupFinder = true, GroupMenu = true, RetailMenu = true, ForeverMenu = true }
    local hooked, described = {}, {}
    for _, f in ipairs(toc.parse(TOC).files) do
      local name = f:match("^Integrations\\GroupFinder\\(%w+)%.lua$")
      if name and not NO_MARKERS[name] then hooked[#hooked + 1] = name end
    end
    for client in pairs(SURFACES) do described[#described + 1] = client end
    assert.same(sorted(described), sorted(hooked)) -- no claim without its file, no file without its docs
    local ns, env, fake = ui.load()
    fake.settings.open()
    fake.settings.select(fake.settings.added[1])
    local toggle = fake.named("PlayerCodexSettingsGroupFinder").Text:GetText()
    assert.is_false(ns.GroupFinder.Paused())
    fake.changeRestriction(env.Enum.AddOnRestrictionType.PvPMatch, true)
    assert.is_true(ns.GroupFinder.Paused()) -- so the docs may say it pauses with the rest
    for _, path in ipairs(PUBLIC) do
      local text = read(path)
      for _, client in ipairs(hooked) do
        assert.is_true(describes(text, SURFACES[client]), path .. ": no line puts a marker in " .. table.concat(SURFACES[client], ", "))
      end
      assert.truthy(text:find('"' .. toggle .. '"', 1, true) or text:find("**" .. toggle .. "**", 1, true), path .. " lacks the toggle")
      local pauses = false
      for line in (text .. "\n"):gmatch("([^\n]*)\n") do
        pauses = pauses or (line:find("Group Finder", 1, true) ~= nil and line:find("pause", 1, true) ~= nil)
      end
      assert.is_true(pauses, path .. " does not say the Group Finder pauses")
    end
  end)

  it("state the TOC's version wherever they name the addon's own (DO23)", function()
    local version = toc.parse(TOC).meta.Version
    local checklist = read(D.CHECKLIST)
    assert.truthy(checklist:find("`PlayerCodex-" .. version .. ".zip`", 1, true), "the checklist's install step")
    assert.truthy(lineAt(checklist, "^%- %[ %] %*%*RT%-01%*%*"):find("Player Codex " .. version, 1, true), "RT-01")
    assert.truthy(read("docs/curseforge.md"):find("Checked against the " .. version .. " build", 1, true))
  end)

  it("trace every rating-marker, Group Finder, onboarding, player-list and import requirement in the PRD's In-game trace table (DO24)", function()
    local prd = "spec" .. "s/product_specs.md" -- named in two pieces, as in DO15
    if not exists(prd) then return pending("the public mirror has no PRD") end
    local AREAS = { MARK = 25, LFG = 38, ONB = 36, SOC = 18, IMP = 29 } -- the requirements each area has at least
    local text, traced, seen = read(prd), {}, {}
    for _, row in ipairs((D.trace(text))) do traced[row.ref] = true end
    for id in pairs(D.requirements(text)) do
      local area = id:match("^PRD%-(%u+)%-")
      if AREAS[area] then
        seen[area] = (seen[area] or 0) + 1
        assert.is_true(traced[id] == true, id .. " has no In-game trace row")
      end
    end
    for area, least in pairs(AREAS) do
      assert.is_true((seen[area] or 0) >= least, area .. " requirements seen: " .. tostring(seen[area]))
    end
    -- none of them waits under a milestone label: "(M8) `PRD-…`" is read by neither the tool nor this check
    for area in text:gmatch("%(M%d+%) `PRD%-(%u+)%-") do
      assert.is_nil(AREAS[area], "a PRD-" .. area .. " requirement still carries a milestone label")
    end
  end)

  it("say in every public doc to hover a Retail applicant's name, not the role icons (DO25)", function()
    -- the note block is hooked on the applicant's member frame only; a role icon is a frame of its
    -- own with Blizzard's tooltip (groupfinder_retail_spec RA-tip), so hovering it shows no note
    local retail = false
    for _, f in ipairs(toc.parse(TOC).files) do retail = retail or f == "Integrations\\GroupFinder\\Retail.lua" end
    assert.is_true(retail)
    for _, path in ipairs(PUBLIC) do
      local said = false
      for line in (read(path) .. "\n"):gmatch("([^\n]*)\n") do
        said = said or (line:find("applicant's role icons", 1, true) and line:find("hover the", 1, true)) ~= nil
      end
      assert.is_true(said, path .. " does not say to hover the name, not the role icons")
    end
  end)

  -- One line of the text names a marker or entry (`kind`) and every word: the docs' own phrasing
  -- of a surface (DO22's rule, shared by the M8 checks).
  local function describes(text, kind, words)
    for line in (text .. "\n"):gmatch("([^\n]*)\n") do
      local all = line:find(kind, 1, true) ~= nil
      for _, w in ipairs(words) do all = all and line:find(w, 1, true) ~= nil end
      if all then return true end
    end
    return false
  end
  local function tocFiles(pattern) -- the TOC's file names under one folder, as "Who" for Lists\Who.lua
    local out = {}
    for _, f in ipairs(toc.parse(TOC).files) do out[#out + 1] = f:match(pattern) end
    return out
  end

  it("name the player lists the TOC marks, their toggle and their pause (DO26)", function()
    -- what each Lists surface file marks, in the docs' words (04-components/lists.md); Lists.lua
    -- is the shared core and draws nothing itself
    -- (both /who lists on one line, Forever's Who window and Retail's Who tab; Recent Allies with
    -- Retail's card view)
    local SURFACES = { Who = { "/who", "Who window", "Who tab" }, RecentAllies = { "Recent Allies", "card view" },
      Guild = { "guild's member list" } }
    local marked, described = {}, {}
    for _, name in ipairs(tocFiles("^Integrations\\Lists\\(%w+)%.lua$")) do
      if name ~= "Lists" then marked[#marked + 1] = name end
    end
    for name in pairs(SURFACES) do described[#described + 1] = name end
    assert.same(sorted(described), sorted(marked)) -- no claim without its file, no file without its docs
    local ns, env, fake = ui.load()
    fake.settings.open()
    fake.settings.select(fake.settings.added[1])
    local toggle = fake.named("PlayerCodexSettingsLists").Text:GetText()
    assert.is_false(ns.Lists.Paused())
    fake.changeRestriction(env.Enum.AddOnRestrictionType.PvPMatch, true)
    assert.is_true(ns.Lists.Paused()) -- so the docs may say the lists pause with the rest
    for _, path in ipairs(PUBLIC) do
      local text = read(path)
      for _, name in ipairs(marked) do
        assert.is_true(describes(text, "marker", SURFACES[name]), path .. ": no line puts a marker in " .. SURFACES[name][1])
      end
      assert.truthy(text:find('"' .. toggle .. '"', 1, true) or text:find("**" .. toggle .. "**", 1, true), path .. " lacks the toggle")
      assert.is_true(describes(text, "pause", { "player lists" }), path .. " does not say the player lists pause")
    end
  end)

  it("name the Group Finder's right-click entries on each client the TOC hooks (DO27)", function()
    -- the menu files that add the entries, in the docs' words (04-components/group-finder.md, M8);
    -- GroupMenu.lua is the shared core of both
    local MENUS = { RetailMenu = { "Retail", "Premade Groups", "an applicant to your own listing" },
      ForeverMenu = { "Forever", "LFG browse list" } }
    local hooked, described = {}, {}
    for _, name in ipairs(tocFiles("^Integrations\\GroupFinder\\(%w+Menu)%.lua$")) do
      if name ~= "GroupMenu" then hooked[#hooked + 1] = name end
    end
    for name in pairs(MENUS) do described[#described + 1] = name end
    assert.same(sorted(described), sorted(hooked))
    for _, path in ipairs(PUBLIC) do
      local text = read(path)
      for _, name in ipairs(hooked) do
        assert.is_true(describes(text, "Right-click", MENUS[name]) or describes(text, "right-click", MENUS[name]),
          path .. ": no line puts the right-click entry in " .. table.concat(MENUS[name], ", "))
      end
    end
  end)

  it("name the tour, how to start it again and the What's new card (DO28)", function()
    local _, _, fake = ui.load()
    fake.settings.open()
    fake.settings.select(fake.settings.added[1])
    local button = fake.named("PlayerCodexSettingsTour"):GetText()
    -- either command name the addon registers: /playercodex, and /charactercodex (the name until 1.5.0,
    -- still registered), so a release's older lines stay true
    local function either(kind, sub)
      return function(text)
        for _, cmd in ipairs({ "/playercodex", "/charactercodex" }) do
          if describes(text, kind, { "`" .. cmd .. " " .. sub .. "`" }) then return true end
        end
        return false
      end
    end
    for _, path in ipairs(PUBLIC) do
      local text = read(path)
      -- one line gives both ways to start the tour again, one names the card with its command
      assert.is_true(either('"' .. button .. '"', "tour")(text),
        path .. ' has no line with "' .. button .. '" and /playercodex tour')
      assert.is_true(either("What's new", "news")(text),
        path .. " has no line with the What's new card and /playercodex news")
    end
  end)

  it("say /who reaches chat only on Retail: on Forever it opens the Who window (DO29)", function()
    -- 0.1.0 to 0.2.1 said "also in /who results" in chat; on Forever /who opens the Who window
    -- (Blizzard_GroupFinder_VanillaStyle WhoList.lua:249-251 hands the answer to the window)
    for _, path in ipairs(DOCS) do
      for line in (read(path) .. "\n"):gmatch("([^\n]*)\n") do
        assert.is_nil(line:find("/who results", 1, true), path .. ": " .. line)
        if line:find("/who", 1, true) and line:find("chat", 1, true) then
          assert.truthy(line:find("Retail", 1, true), path .. " names /who in chat for both clients: " .. line)
        end
      end
    end
  end)

  it("hold no news ahead of the release, and name the release's news step (DO30)", function()
    local ns = ui.load()
    local version = toc.parse(TOC).meta.Version
    -- the card says "Version <News.Current()>": never a version this build is not
    assert.is_true(ns.News.Compare(ns.News.Current(), version) <= 0, ns.News.Current() .. " is ahead of " .. version)
    local releases = lineAt(read("README.md"), "^%- Releases:")
    assert.truthy(releases, "README has no Releases bullet")
    assert.truthy(releases:find("`PlayerCodex/Core/News.lua`", 1, true), "the release steps do not name the News entry")
    local step = section(read(D.CHECKLIST), "Before tagging a release")
    assert.truthy(step:find("News entry", 1, true) and step:find("`PlayerCodex/Core/News.lua`", 1, true),
      "the checklist's release steps do not name the News entry")
  end)

  -- TASK-043: 1.0.0 is a release, not a beta. The TOC version's CHANGELOG heading says which.
  local function releaseHeading()
    local version = toc.parse(TOC).meta.Version
    return read("CHANGELOG.md"):match("\n## (" .. version:gsub("%p", "%%%0") .. "[^\n]*)")
  end

  it("call a release a release: no beta outside code where the CHANGELOG heading is a release (DO31)", function()
    local heading = releaseHeading()
    assert.truthy(heading, "no CHANGELOG section for the TOC version")
    if heading:find("(beta)", 1, true) then return end -- a beta's docs may say so
    local changelog = read("CHANGELOG.md")
    local top = changelog:match("\n(## .-)\n## ") or changelog
    for _, doc in ipairs({ { "README.md", read("README.md") }, { "docs/curseforge.md", read("docs/curseforge.md") },
      { D.CHECKLIST, read(D.CHECKLIST) }, { "CHANGELOG.md's top section", top } }) do
      local n = 0
      for line in (D.withoutCode(doc[2]) .. "\n"):gmatch("([^\n]*)\n") do
        n = n + 1
        assert.is_nil(line:lower():find("beta", 1, true), doc[1] .. " line " .. n .. ": " .. line)
      end
    end
    -- the README's release step names the variable that sets the upload's release type
    local releases = lineAt(read("README.md"), "^%- Releases:")
    -- for the CurseForge upload and for the GitHub release, each in its own sentence (DQ06 survived
    -- the upload's mention dropped while the GitHub release's, added in 1.1.1, still named it)
    assert.truthy(releases and releases:find("CurseForge[^.;]*`CF_RELEASE_TYPE`"), "the CurseForge upload does not name CF_RELEASE_TYPE")
    assert.truthy(releases:find("GitHub release[^.;]*`CF_RELEASE_TYPE`"), "the GitHub release does not name CF_RELEASE_TYPE")
  end)

  it("name every addon the import dropdown lists, and that it must be loaded during the import (DO32)", function()
    local ns = ui.load()
    local labels = {}
    for i, s in ipairs(ns.Import.SOURCES) do labels[i] = s.label end
    assert.is_true(#labels >= 5, "sources: " .. #labels)
    for _, path in ipairs(PUBLIC) do
      local text = read(path)
      assert.is_true(describes(text, "mport", labels), path .. ": no import line names " .. table.concat(labels, ", "))
    end
    for _, path in ipairs(DOCS) do
      assert.is_true(describes(read(path), "loaded", { "AddOns list", "during the import" }),
        path .. ": no line says the addon must be loaded, enabled in the AddOns list, during the import")
    end
  end)

  it("link only to files that exist (DO8)", function()
    local total = 0
    for _, path in ipairs(ALL) do
      local dir, text, targets = path:match("^(.*)/") or "", read(path), {}
      for t in text:gmatch("%]%(([^)#%s]+)") do targets[#targets + 1] = t end
      for t in text:gmatch('src="([^"]+)"') do targets[#targets + 1] = t end
      for _, t in ipairs(targets) do
        total = total + 1
        if not t:match("^%a+:") then
          assert.is_true(exists((dir ~= "" and (dir .. "/") or "") .. t), path .. " links to " .. t)
        end
      end
    end
    assert.is_true(total >= 5, "linked " .. total)
  end)

  it("have a CHANGELOG section for the TOC version, first and dated, that the release check sends (DO9)", function()
    local version = toc.parse(TOC).meta.Version
    local changelog = read("CHANGELOG.md")
    assert.equals(version, changelog:match("\n## (%d+%.%d+%.%d+)"), "the top section is not the TOC's version")
    local heading = changelog:match("\n(## " .. version:gsub("%p", "%%%0") .. "[^\n]*)")
    assert.truthy(heading, "no ## " .. version)
    -- a beta's "## 0.2.1 (beta), <date>" or, from 1.0.0 (TASK-043), a release's "## 1.0.0, <date>"
    assert.truthy(heading:match("^## %d+%.%d+%.%d+ %(beta%), %d%d%d%d%-%d%d%-%d%d$")
      or heading:match("^## %d+%.%d+%.%d+, %d%d%d%d%-%d%d%-%d%d$"), heading)
    assert.is_true(D.validDate(heading:match("%d%d%d%d%-%d%d%-%d%d$")), heading)
    local code, out = shell.run(q(shell.ROOT .. "/tools/check-release.sh") .. " v" .. version .. " 2>/dev/null")
    assert.equals(0, code, out)
    assert.truthy(out:find("### Known issues", 1, true))
  end)

  -- DO9 and DO31 hold the top section; each section under it was held to them only while it was
  -- the top one (DK49, DK50, DK79, DQ01 and DQ05 survived once theirs was not). Every section:
  it("keep every CHANGELOG section a release's or a beta's: dated, newest first, with known issues, no beta in a release (DO33)", function()
    local sections, current = {}, nil
    for line in (read("CHANGELOG.md") .. "\n"):gmatch("([^\n]*)\n") do
      if line:find("^## ") then
        current = { heading = line, body = {} }
        sections[#sections + 1] = current
      elseif current then
        current.body[#current.body + 1] = line
      end
    end
    assert.is_true(#sections >= 8, "sections: " .. #sections)
    local last
    for _, sec in ipairs(sections) do
      local h = sec.heading
      local a, b, c, date = h:match("^## (%d+)%.(%d+)%.(%d+) %(beta%), (%d%d%d%d%-%d%d%-%d%d)$")
      local beta = a ~= nil
      if not beta then a, b, c, date = h:match("^## (%d+)%.(%d+)%.(%d+), (%d%d%d%d%-%d%d%-%d%d)$") end
      assert.truthy(a, "neither a release's nor a beta's heading: " .. h)
      assert.is_true(D.validDate(date), h)
      local v = { tonumber(a), tonumber(b), tonumber(c) }
      assert.equals(v[1] == 0, beta, "a beta below 1.0.0, a release from it: " .. h)
      if last then
        local newer = v[1] ~= last.v[1] and v[1] < last.v[1] or v[1] == last.v[1] and (v[2] ~= last.v[2] and v[2] < last.v[2]
          or v[2] == last.v[2] and v[3] < last.v[3])
        assert.is_true(newer, h .. " is not older than " .. last.h)
        assert.is_true(date <= last.date, h .. " is dated after " .. last.h)
      end
      last = { v = v, h = h, date = date }
      local issues = false
      for n, line in ipairs(sec.body) do
        issues = issues or line == "### Known issues"
        if not beta then
          assert.is_nil(D.withoutCode(line):lower():find("beta", 1, true), h .. " line " .. n .. ": " .. line)
        end
      end
      assert.is_true(issues, h .. " has no ### Known issues")
    end
  end)
end)
