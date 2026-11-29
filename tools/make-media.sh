#!/usr/bin/env bash
# Builds the shipped media (DESIGN.md: Flat Icon, Stock Art) from assets/source:
#   status-positive.svg -> Media/Status-Positive.tga   (and neutral, negative)
#   codex-icon.png      -> Media/Logo.tga               (the whole image, no crop)
# rsvg-convert renders each at 64x64 (the logo through a wrapper SVG that shows the PNG),
# then tools/png2tga.py writes a 32-bit uncompressed TGA with a top-left origin. All four
# are built in a temp dir first, staged beside their destinations and renamed into place
# only when every one succeeded (a symlink at a destination is replaced, not written
# through). Deterministic: the same sources give the same bytes
# (spec/tools/make_media_spec.lua). Commit the results; the build ships them and never
# runs this script. After a rebuild, refresh the golden hashes the media specs pin the
# sources and the TGAs with (spec/tools/media_pin_spec.lua says how).
# Usage: tools/make-media.sh
# Env: PC_MEDIA_SRC  the source dir (default assets/source)
#      PC_MEDIA_OUT  the output dir (default PlayerCodex/Media). It must lie inside this
#                    repo or inside TMPDIR (/tmp when unset), after resolving symlinks,
#                    and may not contain "..": anything else exits 2 and makes nothing
#                    (the real AddOns folder is never a target). The spec uses a temp dir.
#      RSVG_CONVERT  the rsvg-convert to run (default: rsvg-convert on PATH, Homebrew's
#                    /opt/homebrew/bin first, as the committed bytes come from its version)
#      PC_PYTHON     the python3 to run (default: python3 on PATH)
# Needs rsvg-convert (brew install librsvg) and python3. Without either it exits 2 and
# changes nothing: the committed TGAs stay as they are. There is no fallback renderer,
# since another rasterizer would give other bytes.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SRC="${PC_MEDIA_SRC:-$ROOT/assets/source}"
OUT="${PC_MEDIA_OUT:-$ROOT/PlayerCodex/Media}"
export PATH="/opt/homebrew/bin:$PATH"
RSVG="${RSVG_CONVERT:-rsvg-convert}"
PY="${PC_PYTHON:-python3}"

if [ $# -ne 0 ]; then
  echo "usage: $0" >&2
  exit 2
fi

# The physical path of $1, resolved from its deepest directory that exists (nothing is made).
real_path() {
  local dir="$1" rest=""
  while [ ! -d "$dir" ]; do
    rest="/$(basename "$dir")$rest"
    dir="$(dirname "$dir")"
  done
  echo "$(cd "$dir" && pwd -P)$rest"
}
refuse_out() { echo "make-media: PC_MEDIA_OUT ($OUT) must be inside $ROOT or ${TMPDIR:-/tmp}; nothing written" >&2; exit 2; }
case "$OUT/" in */../*) refuse_out ;; esac
REAL_OUT="$(real_path "$OUT")"
REAL_ROOT="$(cd "$ROOT" && pwd -P)"
REAL_TMP="$(cd "${TMPDIR:-/tmp}" 2>/dev/null && pwd -P || true)"
case "$REAL_OUT/" in "$REAL_ROOT"/*) ;; *)
  if [ -z "$REAL_TMP" ]; then refuse_out; fi
  case "$REAL_OUT/" in "$REAL_TMP"/*) ;; *) refuse_out ;; esac
esac

command -v "$RSVG" >/dev/null 2>&1 || { echo "make-media: rsvg-convert not found ($RSVG); install it with: brew install librsvg" >&2; exit 2; }
command -v "$PY" >/dev/null 2>&1 || { echo "make-media: python3 not found ($PY)" >&2; exit 2; }
for f in status-positive.svg status-neutral.svg status-negative.svg codex-icon.png; do
  [ -f "$SRC/$f" ] || { echo "make-media: missing source $SRC/$f" >&2; exit 1; }
done

TMP="$(mktemp -d "${TMPDIR:-/tmp}/make-media.XXXXXX")" # in TMPDIR, as the output rule allows (BSD mktemp ignores TMPDIR without a template)
STAGE=""
trap 'rm -rf "$TMP" "$STAGE"' EXIT

render() { # <svg> <name>
  "$RSVG" --width 64 --height 64 --format png --output "$TMP/$2.png" "$1"
  "$PY" -I "$ROOT/tools/png2tga.py" "$TMP/$2.png" "$TMP/$2.tga"
}

render "$SRC/status-positive.svg" Status-Positive
render "$SRC/status-neutral.svg" Status-Neutral
render "$SRC/status-negative.svg" Status-Negative
cp "$SRC/codex-icon.png" "$TMP/codex-icon.png"
cat > "$TMP/logo.svg" <<'SVG'
<svg xmlns="http://www.w3.org/2000/svg" xmlns:xlink="http://www.w3.org/1999/xlink" width="64" height="64" viewBox="0 0 64 64"><image width="64" height="64" xlink:href="codex-icon.png"/></svg>
SVG
render "$TMP/logo.svg" Logo

STAGE="$OUT/.make-media.$$"
mkdir -p "$STAGE"
for name in Logo Status-Positive Status-Neutral Status-Negative; do
  cp "$TMP/$name.tga" "$STAGE/$name.tga"
done
for name in Logo Status-Positive Status-Neutral Status-Negative; do
  mv -f "$STAGE/$name.tga" "$OUT/$name.tga"
done
rmdir "$STAGE"
STAGE=""
echo "wrote $OUT/{Logo,Status-Positive,Status-Neutral,Status-Negative}.tga"
