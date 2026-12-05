#!/usr/bin/env bash
# Checks that the repo is ready to release (DR-013), for .github/workflows/release.yml:
#   - the TOC has an "## Interface:" line listing whole numbers ("120105, 120107, 16001");
#   - with a tag: the tag is "v" followed by the TOC's "## Version:";
#   - CHANGELOG.md has a "## <version>" section with text. Its heading is "## 0.1.0" or
#     starts with "## 0.1.0 " (a beta: "## 0.1.0 (beta), 2026-11-30") or "## 0.1.0," (a
#     release: "## 1.0.0, 2026-12-05"); "## 0.1.0.1" is another version. The section ends
#     at the next "## " heading ("### " subsections stay in).
# On success it prints that section, without its heading and the blank lines around it,
# to stdout: the workflow sends it to CurseForge as the changelog. Every message goes to
# stderr. Without a tag it checks the TOC's own version (the workflow's "build only" run).
# Usage: tools/check-release.sh [<tag>]
# Env: PC_ADDON_DIR  the addon directory (default PlayerCodex/, as tools/build.sh)
#      PC_CHANGELOG  the changelog (default CHANGELOG.md)
# Exit: 0 ready, 1 not ready (the message says why), 2 bad usage.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ADDON="${PC_ADDON_DIR:-$ROOT/PlayerCodex}"
CHANGELOG="${PC_CHANGELOG:-$ROOT/CHANGELOG.md}"
TOC="$ADDON/PlayerCodex_Mainline.toc"

if [ $# -gt 1 ]; then
  echo "usage: $0 [<tag>]" >&2
  exit 2
fi

fail() {
  echo "check-release: $*" >&2
  exit 1
}

[ -f "$TOC" ] || fail "no TOC at $TOC"

# Read as tools/build.sh reads it: the first such line, without surrounding spaces.
field() { sed -n "s/^## $1:[[:space:]]*\(.*[^[:space:]]\)[[:space:]]*\$/\1/p" "$TOC" | head -n 1; }

version="$(field Version)"
[ -n "$version" ] || fail "no ## Version: line in $TOC"

interface="$(field Interface)"
[ -n "$interface" ] || fail "no ## Interface: line in $TOC"
if ! printf '%s\n' "$interface" | grep -Eq '^[0-9]+([[:space:]]*,[[:space:]]*[0-9]+)*$'; then
  fail "## Interface: in $TOC must list whole numbers separated by commas, not \"$interface\""
fi

if [ $# -eq 1 ]; then
  case "$1" in
    v?*) ;;
    *) fail "the tag $1 is not v<version> (v$version for this TOC)" ;;
  esac
  [ "${1#v}" = "$version" ] || fail "the tag $1 does not match the TOC version $version (## Version: in $TOC)"
fi

[ -f "$CHANGELOG" ] || fail "no changelog at $CHANGELOG"
section="$(awk -v h="## $version" '
  on && /^## / { exit }
  on && /^[ \t]*$/ { if (text) blank++; next }
  on { while (blank > 0) { print ""; blank-- } print; text = 1; next }
  $0 == h || index($0, h " ") == 1 || index($0, h ",") == 1 { on = 1 }' "$CHANGELOG")"
[ -n "$section" ] || fail "$CHANGELOG has no \"## $version\" section with text"
printf '%s\n' "$section"
