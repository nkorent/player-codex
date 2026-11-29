#!/usr/bin/env bash
# Rebuilds the PNG fixtures of spec/tools/png2tga_spec.lua with ffmpeg's PNG encoder, which
# is independent of tools/png2tga.py: one row filter per file (-pred; ffmpeg writes the
# first row of up, avg and paeth with Sub, as there is no row above). Not run by the
# specs: the PNGs are committed. Needs ffmpeg and python3.
#   rgba-{none,sub,up,avg,paeth}.png  8x6 RGBA
#   rgb-paeth.png                     5x3 RGB
# The pixels (x across, y down, from 0), restated independently in png2tga_spec.lua:
#   RGBA: R = (37x + 11y) % 256, G = (5x^2 + 29y) % 256, B = (255 - 13x - 7y) % 256,
#         A = (9xy + 40) % 256, then R(0,0) = 10, R(1,0) = 15, R(0,1) = 0 (at R(1,1) the
#         Paeth distances to left and upper-left tie) and G(2,0) = 1, G(3,0) = 3,
#         G(2,1) = 0 (at G(3,1) the distances to above and upper-left tie)
#   RGB:  R = (53x + 17y) % 256, G = (31x + 71y) % 256, B = (7x^2 + 3y + 200) % 256
set -euo pipefail
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
python3 -I - "$TMP" <<'PY'
import sys
out, tmp = bytearray(), sys.argv[1]
over = {(0, 0, 0): 10, (1, 0, 0): 15, (0, 1, 0): 0, (2, 0, 1): 1, (3, 0, 1): 3, (2, 1, 1): 0}
for y in range(6):
    for x in range(8):
        px = [(37*x + 11*y) % 256, (5*x*x + 29*y) % 256, (255 - 13*x - 7*y) % 256, (9*x*y + 40) % 256]
        for k in range(4):
            px[k] = over.get((x, y, k), px[k])
        out += bytes(px)
open(tmp + "/pattern.rgba", "wb").write(out)
rgb = bytearray()
for y in range(3):
    for x in range(5):
        rgb += bytes(((53*x + 17*y) % 256, (31*x + 71*y) % 256, (7*x*x + 3*y + 200) % 256))
open(tmp + "/pattern.rgb", "wb").write(rgb)
PY
for p in none sub up avg paeth; do
  ffmpeg -v error -y -f rawvideo -pix_fmt rgba -s 8x6 -i "$TMP/pattern.rgba" -pred "$p" -f image2 "$DIR/rgba-$p.png"
done
ffmpeg -v error -y -f rawvideo -pix_fmt rgb24 -s 5x3 -i "$TMP/pattern.rgb" -pred paeth -f image2 "$DIR/rgb-paeth.png"
