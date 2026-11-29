#!/usr/bin/env bash
# Release build: syntax check, busted, then dist/PlayerCodex-<version>.zip, verified.
# Usage: tools/build.sh
# Env: PC_ADDON_DIR overrides the addon directory (default PlayerCodex/);
#      PC_DIST_DIR overrides the output directory (default dist/; the build spec
#      builds into a temp dir so it never touches a real release zip);
#      PC_BUILD_SKIP_TESTS=1 skips busted (used by the build spec).
# The zip holds one folder, PlayerCodex/: the addon plus LICENSE and README.md. The
# build fails (exit 1, zip removed) if the zip holds anything that must not ship:
# design/ or mockup files, images other than the four Media TGAs, web or font
# files, any TOC but PlayerCodex_Mainline.toc, or .DS_Store.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ADDON="${PC_ADDON_DIR:-$ROOT/PlayerCodex}"
NAME="PlayerCodex"
TOC="${NAME}_Mainline.toc"

if [ $# -ne 0 ]; then
  echo "usage: $0" >&2
  exit 2
fi

cd "$ROOT"

command -v zip >/dev/null 2>&1 || { echo "error: zip not found" >&2; exit 1; }
command -v unzip >/dev/null 2>&1 || { echo "error: unzip not found" >&2; exit 1; }

# The output dir, made and resolved first. A DIST inside the addon source is
# refused: the build would otherwise write into the tree it packages.
DIST="${PC_DIST_DIR:-$ROOT/dist}"
ADDON_REAL="$(cd "$ADDON" 2>/dev/null && pwd -P)" || ADDON_REAL="$ADDON"
case "$DIST/" in
  "$ADDON/"*|"$ADDON_REAL/"*)
    echo "build: refusing PC_DIST_DIR=$DIST: it is inside the addon source $ADDON" >&2; exit 2 ;;
esac
mkdir -p "$DIST"
DIST="$(cd "$DIST" && pwd)"
case "$(cd "$DIST" && pwd -P)/" in
  "$ADDON_REAL/"*) echo "build: refusing PC_DIST_DIR=$DIST: it is inside the addon source $ADDON" >&2; exit 2 ;;
esac

# A symlink would ship its target: zip follows links, so a committed link to a
# local file (a key, a token) would land in the release. Refuse any.
links="$(find "$ADDON/." -type l 2>/dev/null || true)"
for f in LICENSE README.md; do
  if [ -L "$ROOT/$f" ]; then links="$links"$'\n'"$ROOT/$f"; fi
done
links="${links#$'\n'}"
if [ -n "$links" ]; then
  echo "build: refusing to package symlinks:" >&2
  echo "$links" >&2
  exit 2
fi

echo "== syntax check"
"$ROOT/tools/check-lua-syntax.sh" "$ADDON" || { echo "build: syntax check failed" >&2; exit 1; }

if [ "${PC_BUILD_SKIP_TESTS:-0}" != "1" ]; then
  echo "== tests"
  export PATH="$HOME/.luarocks/bin:/opt/homebrew/bin:$PATH"
  command -v luarocks >/dev/null 2>&1 || { echo "error: luarocks not found" >&2; exit 1; }
  eval "$(luarocks --lua-version=5.1 path)"
  busted || { echo "build: tests failed" >&2; exit 1; }
fi

VERSION="$(sed -n 's/^## Version:[[:space:]]*\(.*[^[:space:]]\)[[:space:]]*$/\1/p' "$ADDON/$TOC" 2>/dev/null | head -n 1)"
if [ -z "$VERSION" ]; then
  echo "build: no ## Version: in $TOC" >&2
  exit 1
fi

echo "== package"
# Stage in a fresh private dir: the build never deletes a folder it did not make.
STAGE_ROOT="$(mktemp -d "$DIST/.stage.XXXXXX")"
trap 'rm -rf "$STAGE_ROOT"' EXIT
STAGE="$STAGE_ROOT/$NAME"
mkdir -p "$STAGE"
cp -R "$ADDON/." "$STAGE/"
cp "$ROOT/LICENSE" "$ROOT/README.md" "$STAGE/"
find "$STAGE" -name '.DS_Store' -delete

ZIP="$DIST/$NAME-$VERSION.zip"
rm -f "$ZIP"
(cd "$STAGE_ROOT" && zip -rqy "$ZIP" "$NAME")

echo "== verify"
bad=0
reject() { echo "build: forbidden in zip: $1 ($2)" >&2; bad=1; }
seen=" "
shopt -s nocasematch
while IFS= read -r entry; do
  seen="$seen$entry "
  case "$entry" in
    "$NAME/"*) ;;
    *) reject "$entry" "outside $NAME/"; continue ;;
  esac
  case "$entry" in */) continue ;; esac
  base="${entry##*/}"
  case "$entry" in
    */design/*) reject "$entry" "design folder" ;;
    *mockup*) reject "$entry" "mockup" ;;
    *.png|*.jpg|*.jpeg|*.html|*.htm|*.svg|*.woff|*.woff2|*.ttf|*.otf) reject "$entry" "non-shipping file type" ;;
    *.DS_Store) reject "$entry" ".DS_Store" ;;
    *.toc) [ "$entry" = "$NAME/$TOC" ] || reject "$entry" "only $TOC may ship" ;;
    "$NAME/Media/"*)
      case "$base" in
        Logo.tga|Status-Positive.tga|Status-Neutral.tga|Status-Negative.tga) ;;
        *) reject "$entry" "only Logo and Status-{Positive,Neutral,Negative}.tga ship in Media/" ;;
      esac ;;
  esac
done < <(unzip -Z1 "$ZIP")
shopt -u nocasematch
for required in "$NAME/$TOC" "$NAME/LICENSE" "$NAME/README.md"; do
  case "$seen" in
    *" $required "*) ;;
    *) echo "build: missing from zip: $required" >&2; bad=1 ;;
  esac
done
if [ "$bad" = 1 ]; then
  rm -f "$ZIP"
  echo "build: zip verification failed; removed $ZIP" >&2
  exit 1
fi

echo "${ZIP#"$ROOT"/}"
