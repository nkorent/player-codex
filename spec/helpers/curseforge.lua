-- A stand-in for curl as tools/curseforge-upload.sh calls it, and a reader for what it saw.
--   cf.install(dir)      writes <dir>/bin/curl (the stub) and returns the bin dir
--   cf.env(dir, extra)   the STUB_* variables for a run, as a table (extra overrides)
--   cf.seen(dir)         what the stub recorded: { calls = { {args...}, ... },
--                        headers = "<lines read for -H @->", form = { name = value },
--                        files = { name = path }, argv = "<every argument, one per line>" }
--   cf.VERSIONS          spec/fixtures/curseforge/versions.json: ids and names copied from
--                        CurseForge's list on 2026-11-26 (LevelingAdvisor's release workflow,
--                        run 45887775556), shuffled; the real entries also carry
--                        gameVersionTypeID and slug, which the script does not read
--   cf.json(text, filter) jq -r <filter> on text (the metadata JSON), as a string
-- The stub keeps curl 8's contract for the options the script uses and refuses any other
-- (exit 2), so a change in how the script calls curl shows up here:
--   -f, -s, -S and the bundles -fsS, -sS (an error message is shown unless -s is given
--   without -S); -o FILE; -w FORMAT (only %{http_code}; no -w, no status);
--   -H VALUE, where -H @- reads header lines from stdin (curl >= 7.55);
--   --form-string NAME=VALUE: the value as is;
--   -F NAME=VALUE: the value is cut at the first ";" (curl reads field options such as
--   ";type=" from there) and "@path" sends that file (exit 26 when it cannot be read);
--   one URL.
-- Answers: GET https://wow.curseforge.com/api/game/versions with $STUB_VERSIONS (with -f,
-- STUB_VERSIONS_STATUS=403 exits 22 as curl does on an HTTP error); POST
-- .../api/projects/<id>/upload-file writes $STUB_BODY to -o and prints $STUB_STATUS for
-- -w (default 200 and {"id":4242}); STUB_UPLOAD_EXIT=7 fails the upload as a refused
-- connection does. Any other URL exits 2.
local shell = require("spec.helpers.shell")

local M = {}

M.VERSIONS = shell.ROOT .. "/spec/fixtures/curseforge/versions.json"

M.STUB = [=[#!/usr/bin/env bash
set -eu
d="$STUB_DIR"
{ echo "--call--"; printf '%s\n' "$@"; } >> "$d/calls"
fail=0; silent=0; showerr=0; out=""; wfmt=""; url=""
# curl's error message: shown unless -s hides it and -S brings it back.
err() { if [ "$silent" = 0 ] || [ "$showerr" = 1 ]; then echo "$1" >&2; fi; }
while [ $# -gt 0 ]; do
  case "$1" in
    -f) fail=1; shift ;;
    -fsS) fail=1; silent=1; showerr=1; shift ;;
    -s) silent=1; shift ;;
    -S) showerr=1; shift ;;
    -sS) silent=1; showerr=1; shift ;;
    -o) out="$2"; shift 2 ;;
    -w) wfmt="$2"; shift 2 ;;
    -H)
      if [ "$2" = "@-" ]; then cat >> "$d/headers"; else printf '%s\n' "$2" >> "$d/headers"; fi
      shift 2 ;;
    --form-string) printf '%s' "${2#*=}" > "$d/form-${2%%=*}"; shift 2 ;;
    -F)
      name="${2%%=*}"; value="${2#*=}"; value="${value%%;*}"
      case "$value" in
        @*)
          [ -r "${value#@}" ] || { err "curl: (26) Failed to open/read local data from file/application"; exit 26; }
          printf '%s' "${value#@}" > "$d/file-$name" ;;
        *) printf '%s' "$value" > "$d/form-$name" ;;
      esac
      shift 2 ;;
    -*) echo "stub curl: unsupported option $1" >&2; exit 2 ;;
    *)
      [ -z "$url" ] || { echo "stub curl: a second URL $1" >&2; exit 2; }
      url="$1"; shift ;;
  esac
done
case "$url" in
  https://wow.curseforge.com/api/game/versions)
    status="${STUB_VERSIONS_STATUS:-200}"
    if [ "$status" != 200 ] && [ "$fail" = 1 ]; then
      err "curl: (22) The requested URL returned error: $status"; exit 22
    fi
    cat "$STUB_VERSIONS" ;;
  https://wow.curseforge.com/api/projects/*/upload-file)
    if [ -n "${STUB_UPLOAD_EXIT:-}" ]; then
      err "curl: (7) Failed to connect to wow.curseforge.com port 443"; exit "$STUB_UPLOAD_EXIT"
    fi
    body='{"id":4242}'
    printf '%s' "${STUB_BODY:-$body}" > "${out:-/dev/stdout}"
    if [ "$wfmt" = '%{http_code}' ]; then printf '%s' "${STUB_STATUS:-200}"; fi ;;
  *) echo "stub curl: unexpected URL $url" >&2; exit 2 ;;
esac
]=]

function M.install(dir)
  local bin = dir .. "/bin"
  shell.write(bin .. "/curl", M.STUB)
  assert(shell.run("chmod +x " .. shell.q(bin .. "/curl")) == 0)
  return bin
end

function M.env(dir, extra)
  local env = { STUB_DIR = dir, STUB_VERSIONS = M.VERSIONS }
  for k, v in pairs(extra or {}) do env[k] = v end
  return env
end

local function read(path)
  local f = io.open(path, "rb")
  if not f then return nil end
  local s = f:read("*a")
  f:close()
  return s
end

function M.seen(dir)
  local argv = read(dir .. "/calls") or ""
  local calls = {}
  for line in argv:gmatch("([^\n]*)\n") do
    if line == "--call--" then calls[#calls + 1] = {} else table.insert(calls[#calls], line) end
  end
  local form, files = {}, {}
  local _, names = shell.run("cd " .. shell.q(dir) .. " && ls")
  for name in names:gmatch("[^\n]+") do
    local f = name:match("^form%-(.+)$")
    if f then form[f] = read(dir .. "/" .. name) end
    local p = name:match("^file%-(.+)$")
    if p then files[p] = read(dir .. "/" .. name) end
  end
  return { calls = calls, argv = argv, headers = read(dir .. "/headers") or "", form = form, files = files }
end

function M.json(text, filter)
  local code, out = shell.run("printf '%s' " .. shell.q(text) .. " | jq -r " .. shell.q(filter))
  assert(code == 0, "jq failed: " .. out)
  return (out:gsub("\n$", ""))
end

return M
