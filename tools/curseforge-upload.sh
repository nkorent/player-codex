#!/usr/bin/env bash
# Uploads a built zip to CurseForge through its upload API (DR-013), for one or more game
# versions at once (Player Codex: WoW Forever and Retail). Run with --help for the
# environment it reads. The API token goes to curl on stdin (-H @-): it is never on a
# command line, where other users could see it in the process list, and never printed.
# spec/tools/curseforge_upload_spec.lua runs it against a stub curl.
set -euo pipefail

API="https://wow.curseforge.com/api"

usage() {
  cat <<'EOF'
Usage: tools/curseforge-upload.sh <zip>             upload the zip to CurseForge
       tools/curseforge-upload.sh --list-versions   list CurseForge's game versions (id, name)
       tools/curseforge-upload.sh --help
Environment:
  CF_API_KEY       CurseForge API token (required). A secret: never printed, never put on
                   a command line.
  CF_PROJECT_ID    CurseForge project id (default 1837735, Player Codex)
  CF_GAME_VERSION  the game versions to upload for, comma-separated, each a name from
                   --list-versions or its id, e.g. "1.60.1,12.1.5,12.1.7" (WoW Forever
                   and Retail). Required for an upload.
  CF_RELEASE_TYPE  alpha, beta or release (default beta)
  CF_CHANGELOG     the changelog, markdown (default "Release <zip name>")
Needs curl and jq.
EOF
}

if [ $# -ne 1 ]; then
  usage >&2
  exit 2
fi
case "$1" in
  -h|--help) usage; exit 0 ;;
  --list-versions) mode=list ;;
  -*) usage >&2; exit 2 ;;
  *) mode=upload; zip="$1" ;;
esac

fail() {
  echo "upload: $*" >&2
  exit 1
}

# Everything that needs no network is checked first.
if [ "$mode" = upload ]; then
  [ -f "$zip" ] || fail "$zip not found"
  project="${CF_PROJECT_ID:-1837735}"
  case "$project" in
    ''|*[!0-9]*) fail "CF_PROJECT_ID must be a number, not \"$project\"" ;;
  esac
  release_type="${CF_RELEASE_TYPE:-beta}"
  case "$release_type" in
    alpha|beta|release) ;;
    *) fail "CF_RELEASE_TYPE must be alpha, beta or release, not \"$release_type\"" ;;
  esac
  [ -n "${CF_GAME_VERSION:-}" ] || fail "CF_GAME_VERSION is not set (see --list-versions)"
fi
[ -n "${CF_API_KEY:-}" ] || fail "CF_API_KEY is not set"

cf() { printf 'X-Api-Token: %s\n' "$CF_API_KEY" | curl -H @- "$@"; }

versions="$(cf -fsS "$API/game/versions")" || fail "could not read CurseForge's game versions (check CF_API_KEY)"
printf '%s' "$versions" | jq -e 'type == "array"' >/dev/null 2>&1 ||
  fail "CurseForge's game versions are not a JSON list"

if [ "$mode" = list ]; then
  printf '%s' "$versions" | jq -r '.[] | "\(.id)\t\(.name)"' | sort -t $'\t' -k2 -V
  exit 0
fi

# Each listed name (or id) must be exactly one CurseForge game version. White space is
# dropped first: a pasted variable may hold tabs, CRs or a newline after a comma, and
# "read" would stop at the first newline and silently upload for fewer game versions.
ids=""
list="$(printf '%s' "$CF_GAME_VERSION" | tr -d '[:space:]')"
[ -n "$list" ] || fail "CF_GAME_VERSION names no game version"
IFS=',' read -r -a wanted <<< "$list"
for w in "${wanted[@]}"; do
  [ -n "$w" ] || continue
  found="$(printf '%s' "$versions" | jq -r --arg w "$w" \
    '[.[] | select(.name == $w or (.id | tostring) == $w) | .id | tostring] | join(" ")')"
  case "$found" in
    "")
      echo "upload: CurseForge has no game version \"$w\". Close matches:" >&2
      printf '%s' "$versions" | jq -r --arg p "${w%%.*}." \
        '.[] | select(.name | startswith($p)) | "  \(.id)\t\(.name)"' | head -n 30 >&2
      exit 1 ;;
    *" "*) fail "\"$w\" names several CurseForge game versions ($found): use the id" ;;
  esac
  ids="${ids:+$ids,}$found"
done
[ -n "$ids" ] || fail "CF_GAME_VERSION names no game version"

display="$(basename "$zip" .zip)"
changelog="${CF_CHANGELOG:-Release $display}"
metadata="$(jq -cn --arg c "$changelog" --arg d "$display" --arg r "$release_type" --argjson v "[$ids]" \
  '{changelog: $c, changelogType: "markdown", displayName: $d, gameVersions: $v, releaseType: $r}')"

echo "upload: $display -> CurseForge project $project, game versions $CF_GAME_VERSION ($ids), $release_type"
response="$(mktemp "${TMPDIR:-/tmp}/curseforge-upload.XXXXXX")"
trap 'rm -f "$response"' EXIT
# --form-string sends the metadata as is: with -F, curl reads ";" in the value as the start
# of a field option and cuts the JSON there (CurseForge then answers 400).
status="$(cf -sS -o "$response" -w '%{http_code}' --form-string "metadata=$metadata" -F "file=@$zip" \
  "$API/projects/$project/upload-file")" || fail "the upload request failed (no answer from CurseForge)"
cat "$response"
echo
case "$status" in
  2??) ;;
  *) fail "CurseForge answered HTTP $status (body above)" ;;
esac
file_id="$(jq -r '.id // empty' "$response" 2>/dev/null || true)"
echo "upload: done${file_id:+, CurseForge file id $file_id}"
