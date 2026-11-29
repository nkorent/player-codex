-- spec/helpers/workflow.lua: the YAML subset reader (checked against Ruby's YAML where
-- Ruby is installed), the GitHub expression evaluator and the job runner. All three raise
-- on what the release workflow does not use, so a new construct fails loudly.
local shell = require("spec.helpers.shell")
local workflow = require("spec.helpers.workflow")

local SAMPLE = table.concat({
  "# a comment",
  "name: Sample run # trailing comment",
  "on:",
  "  push:",
  '    tags: ["v*"]',
  "top:",
  '  double: "say # not a comment"',
  "  t: true",
  "  f: false",
  "  expr: ${{ secrets.KEY }}",
  "  ops: github.event_name == 'push' || inputs.x",
  "list:",
  "  - name: one",
  "    run: echo 1",
  "",
  "  -   name: two",
  "      env:",
  "        A: b",
  "  - plain item",
  "block:",
  "  text: |",
  "    line one",
  "      indented # not a comment",
  "",
  "    after a blank",
  "",
  "",
  "end: here",
  "",
}, "\n")

describe("workflow.parse", function()
  it("reads mappings, lists, scalars, a flow list and literal blocks", function()
    assert.same({
      name = "Sample run",
      on = { push = { tags = { "v*" } } },
      top = { double = "say # not a comment", t = true, f = false,
        expr = "${{ secrets.KEY }}", ops = "github.event_name == 'push' || inputs.x" },
      list = { { name = "one", run = "echo 1" }, { name = "two", env = { A = "b" } }, "plain item" },
      block = { text = "line one\n  indented # not a comment\n\nafter a blank\n" },
      ["end"] = "here",
    }, workflow.parse(SAMPLE))
  end)

  local bad = {
    { "a tab in the indentation", "a:\n\tb: c\n", "tab" },
    { "an anchor", "a: &x b\n", "unsupported YAML" },
    { "an alias", "a: *x\n", "unsupported YAML" },
    { "a folded block", "a: >\n  b\n", "unsupported YAML" },
    { "a flow mapping", "a: {b: c}\n", "unsupported YAML" },
    { "a single-quoted scalar", "a: 'b'\n", "unsupported YAML at ''" },
    { "a backslash in a double-quoted scalar", 'a: "b\\n"\n', "backslash" },
    { "an escaped quote", 'a: "say \\"hi\\""\n', "backslash" },
    { "a flow list of two items", 'a: ["b", "c"]\n', "unsupported flow list" },
    { "a flow list of a plain item", "a: [b]\n", "unsupported flow list" },
    { "a flow list item with a backslash", 'a: ["b\\n"]\n', "unsupported flow list" },
    { "a duplicate key", "a: 1\na: 2\n", "duplicate key a" },
    { "a key without a value", "a:\nb: c\n", "key a has no value" },
    { "a ~ value", "a: ~\n", "empty or null" },
    { "a null value", "a: null\n", "empty or null" },
    { "unexpected indentation", "a: b\n  c: d\n", "unexpected indentation" },
    { "a plain scalar with ': '", "a: b: c\n", "': '" },
    { "text after a quote", 'a: "b" c\n', "text after a quoted scalar" },
    { "an unclosed quote", 'a: "b\n', "unclosed double quote" },
    { "an empty block", "a: |\nb: c\n", "empty | block" },
    { "a chomping indicator", "a: |-\n  b\n", "unsupported YAML" },
    { "an indented top level", "  a: b\n", "top level is indented" },
    { "a document marker", "---\na: b\n", "expected '- item'" },
  }
  for _, c in ipairs(bad) do
    it("refuses " .. c[1] .. ", naming the line", function()
      local ok, msg = pcall(workflow.parse, c[2])
      assert.is_false(ok)
      assert.matches("workflow YAML line %d+: ", msg)
      assert.matches(c[3], msg, 1, true)
    end)
  end

  it("reads the sample as Ruby's YAML does", function()
    local tmp = shell.tmpdir()
    shell.write(tmp .. "/s.yml", SAMPLE)
    local diff = workflow.rubyDiff(tmp .. "/s.yml")
    shell.rm(tmp)
    if diff == "no ruby" then return pending("needs ruby (its YAML is the reference): the reader is not compared with a real parser") end
    assert.is_nil(diff)
  end)
end)

describe("workflow.eval", function()
  local push = { event = "push", ref_name = "v0.1.0" }
  local dispatch = { event = "workflow_dispatch", ref_name = "main", inputs = { list_versions = true, build_only = false } }

  local rows = {
    { "github.event_name == 'push'", push, true },
    { "github.event_name == 'push'", dispatch, false },
    { "github.event_name == 'PUSH'", push, true },
    { "github.ref_name", push, "v0.1.0" },
    { "inputs.build_only", push, nil },
    { "inputs.list_versions", dispatch, true },
    { "github.event_name == 'workflow_dispatch' && inputs.list_versions", dispatch, true },
    { "github.event_name == 'workflow_dispatch' && inputs.list_versions", push, false },
    { "github.event_name == 'push' || inputs.build_only", push, true },
    { "github.event_name == 'push' || inputs.build_only", dispatch, false },
    { "'' || 'x'", push, "x" },
    { "'a' && 'b'", push, "b" },
    { "'0' && 'b'", push, "b" },
    { "false || 'false'", push, "false" },
    { "'' && 'b'", push, "" },
    { "false || false || 'x'", push, "x" },
    { "true && true && 'x'", push, "x" },
    { "false && false || true", push, true },
    { "true || false && false", push, true },
    { "secrets.NOPE", push, nil },
    { "vars.X", { vars = { X = "1.60.1" } }, "1.60.1" },
  }
  for _, r in ipairs(rows) do
    it(("gives %s for %s"):format(tostring(r[3]), r[1]), function()
      assert.equals(r[3], workflow.eval(r[1], r[2]))
    end)
  end

  for _, expr in ipairs({ "always()", "success() && true", "github.sha == 'x'", "env.X", "matrix.os", "a.b.c",
    "'open", "true true", "github.event_name = 'push'", "!inputs.build_only", "github.event_name != 'push'",
    "(true)", "1", "null", "${{ github.ref_name }}", "'it''s'" }) do
    it("refuses " .. expr, function()
      assert.is_false((pcall(workflow.eval, expr, push)))
    end)
  end

  it("refuses == between values that are not two strings, since GitHub converts them", function()
    for _, expr in ipairs({ "inputs.list_versions == 'true'", "true == true", "inputs.nope == ''" }) do
      local ok, msg = pcall(workflow.eval, expr, dispatch)
      assert.is_false(ok, expr)
      assert.matches("== is supported between two strings only", msg, 1, true)
    end
  end)
end)

describe("workflow.run", function()
  local tmp
  before_each(function() tmp = shell.tmpdir() end)
  after_each(function() shell.rm(tmp) end)

  local function run(yaml, ctx)
    ctx = ctx or {}
    ctx.event = ctx.event or "push"
    ctx.ref_name = ctx.ref_name or "v1"
    ctx.cwd = tmp
    ctx.env = ctx.env or { PATH = os.getenv("PATH") }
    return workflow.run(workflow.parse(yaml), ctx)
  end

  local function job(steps, defaults)
    return "jobs:\n  j:\n    runs-on: ubuntu-latest\n" .. (defaults or "") .. "    steps:\n" .. steps
  end
  local BASH = "    defaults:\n      run:\n        shell: bash\n"

  it("runs the steps in order in the given directory and stops at the first failure", function()
    local r = run(job(table.concat({
      "      - name: a", "        run: echo a >> log", "",
      "      - name: b", "        run: |", "          echo b >> log", "          exit 3", "",
      "      - name: c", "        run: echo c >> log", "",
    }, "\n")))
    assert.is_false(r.ok)
    assert.same({ true, true, false }, { r.steps[1].ran, r.steps[2].ran, r.steps[3].ran })
    assert.equals(3, r.steps[2].code)
    local f = assert(io.open(tmp .. "/log"))
    assert.equals("a\nb\n", f:read("*a"))
    f:close()
  end)

  it("skips a step whose if is falsy and still runs the next", function()
    local r = run(job("      - name: a\n        if: github.event_name == 'workflow_dispatch'\n        run: exit 1\n"
      .. "      - name: b\n        run: echo ok\n"))
    assert.is_true(r.ok)
    assert.is_false(r.steps[1].ran)
    assert.is_true(r.steps[2].ran)
  end)

  it("runs bash -e by default and with pipefail under defaults.run.shell: bash", function()
    local steps = "      - name: p\n        run: |\n          false | true\n          echo after\n"
    local plain = run(job(steps))
    assert.is_true(plain.ok)
    assert.matches("after", plain.steps[1].out, 1, true)
    local strict = run(job(steps, BASH))
    assert.is_false(strict.ok)
    assert.is_nil(strict.steps[1].out:find("after", 1, true))
  end)

  it("gives each step a clean environment: ctx.env, GITHUB_*, the job's env, then its own", function()
    local r = run(job(table.concat({
      "      - name: a",
      "        env:",
      "          KEY: ${{ secrets.KEY }}",
      "          VER: ${{ vars.VER }}",
      "          NONE: ${{ secrets.NONE }}",
      "          SHARED: step",
      "        run: echo \"[$GITHUB_EVENT_NAME][$GITHUB_REF_NAME][$KEY][$VER][$NONE][$SHARED][${HOME:-}][${OUTER:-}]\"",
      "      - name: b",
      "        run: echo \"[${KEY:-}][$SHARED]\"",
    }, "\n"), "    env:\n      SHARED: job\n"), { secrets = { KEY = "s3" }, vars = { VER = "1.60.1" },
      env = { PATH = os.getenv("PATH") } })
    assert.is_true(r.ok, r.steps[1].out)
    assert.equals("[push][v1][s3][1.60.1][][step][][]\n", r.steps[1].out)
    assert.equals("[][job]\n", r.steps[2].out)
    assert.equals("s3", r.steps[1].env.KEY)
    assert.is_nil(r.steps[2].env.KEY)
  end)

  it("fills in ${{ }} in an env value, a boolean as true", function()
    local r = run(job("      - name: a\n        env:\n          REF: ${{ github.ref_name }}\n          FLAG: ${{ inputs.flag }}\n"
      .. "        run: echo $REF $FLAG\n"), { ref_name = "v9", inputs = { flag = true } })
    assert.equals("v9 true\n", r.steps[1].out)
  end)

  it("refuses ${{ }} in a run script: the values reach bash through env", function()
    local ok, msg = pcall(run, job("      - name: a\n        run: echo ${{ github.ref_name }}\n"))
    assert.is_false(ok)
    assert.matches("in a run script is not supported", msg, 1, true)
  end)

  it("refuses a step with neither uses nor run", function()
    assert.is_false((pcall(run, job("      - name: a\n        env:\n          A: b\n"))))
  end)

  -- Each row reaches its own guard: the run is a string, so a guard that lets the row
  -- through would run it (or fail on something else), never raise the message.
  it("stands in for actions/checkout and refuses other actions, keys and status functions", function()
    assert.is_true(run(job("      - name: c\n        uses: actions/checkout@abc\n")).steps[1].ran)
    for _, row in ipairs({
      { "      - name: x\n        uses: actions/setup-node@v4\n", "only actions/checkout is supported, not actions/setup-node@v4" },
      { "      - name: x\n        shell: sh\n        run: echo hi\n", "unsupported step key shell" },
      { "      - name: x\n        continue-on-error: true\n        run: echo hi\n", "unsupported step key continue-on-error" },
      { "      - name: x\n        working-directory: sub\n        run: echo hi\n", "unsupported step key working-directory" },
      { "      - name: x\n        if: always()\n        run: echo hi\n", "unsupported text in an expression: ()" },
    }) do
      local ok, msg = pcall(run, job(row[1]))
      assert.is_false(ok)
      assert.matches(row[2], tostring(msg), 1, true)
    end
  end)

  it("refuses a job key it does not model", function()
    for _, key in ipairs({ "services:\n      db:\n        image: x\n", "container: ubuntu\n", "timeout-minutes: 5\n" }) do
      local ok, msg = pcall(run, job("      - name: a\n        run: echo hi\n", "    " .. key))
      assert.is_false(ok)
      assert.matches("unsupported job key " .. key:match("^[%w-]+"), tostring(msg), 1, true)
    end
  end)

  it("refuses a shell default other than bash", function()
    for _, defaults in ipairs({
      "    defaults:\n      run:\n        shell: sh\n",
      "    defaults:\n      run:\n        shell: pwsh\n",
      "    defaults:\n      run:\n        working-directory: sub\n",
      "    defaults:\n      other: x\n",
    }) do
      local ok, msg = pcall(run, job("      - name: a\n        run: echo hi\n", defaults))
      assert.is_false(ok)
      assert.matches("only defaults.run.shell: bash is supported", tostring(msg), 1, true)
    end
  end)

  it("refuses a workflow that does not have exactly one job", function()
    local step = "    steps:\n      - name: a\n        run: echo hi\n"
    local two = "jobs:\n  j:\n    runs-on: ubuntu-latest\n" .. step .. "  k:\n    runs-on: ubuntu-latest\n" .. step
    local ok, msg = pcall(run, two)
    assert.is_false(ok)
    assert.matches("exactly one job", tostring(msg), 1, true)
    assert.is_true(run(job("      - name: a\n        run: echo hi\n")).ok)
  end)

  it("evaluates every if, even after a failure", function()
    local ok = pcall(run, job("      - name: a\n        run: exit 1\n      - name: b\n        if: failure()\n        run: true\n"))
    assert.is_false(ok)
  end)
end)
