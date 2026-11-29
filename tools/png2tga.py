#!/usr/bin/env python3
"""Convert a PNG from rsvg-convert into a TGA texture for WoW (standard library only).

Usage: tools/png2tga.py <in.png> <out.tga>

Reads an 8-bit RGB or RGBA, non-interlaced PNG (every row filter: None, Sub, Up, Average,
Paeth; IDAT data split over several chunks; other chunks skipped) and writes an
uncompressed 32-bit TGA: no ID, no colour map, image type 2, the PNG's width and height,
32 bits per pixel, descriptor 0x28 (8 alpha bits, top-left origin), BGRA pixels, no
footer. RGB input gets alpha 255. Deterministic: the same PNG gives the same bytes.
Exit 1 with "png2tga: <reason>" and no output file for anything else (not a PNG, no
IHDR or IDAT, a short IHDR, a side of 0 or over 4096, another bit depth, a palette or grey
image, interlacing, a bad filter, damaged or oversized data, a file that cannot be read or
written); exit 2 for bad usage. The inflated data is never held beyond the size the
header gives (a decompression bomb is refused at that size), and the output is written to
a temporary file beside it and renamed, so a failure leaves any earlier file as it was and
a symlink at the path is replaced, not written through.
"""
import os
import struct
import sys
import zlib

SIGNATURE = b"\x89PNG\r\n\x1a\n"
MAX_SIDE = 4096  # far above the 64x64 media; keeps the expected size, and so memory, small


class Bad(Exception):
    pass


def chunks(data):
    if data[:8] != SIGNATURE:
        raise Bad("not a PNG")
    pos = 8
    while pos + 8 <= len(data):
        (length,) = struct.unpack(">I", data[pos:pos + 4])
        kind = data[pos + 4:pos + 8]
        body = data[pos + 8:pos + 8 + length]
        if len(body) != length:
            raise Bad("truncated chunk")
        yield kind, body
        pos += 12 + length


def decode(data):
    """(width, height, bpp, rows): rows of bytes, RGB or RGBA per the PNG."""
    header, idat = None, []
    for kind, body in chunks(data):
        if kind == b"IHDR":
            if len(body) != 13:
                raise Bad("bad IHDR")
            header = struct.unpack(">IIBBBBB", body)
        elif kind == b"IDAT":
            idat.append(body)
        elif kind == b"IEND":
            break
    if header is None:
        raise Bad("no IHDR")
    if not idat:
        raise Bad("no IDAT")
    width, height, depth, ctype, _, _, interlace = header
    if depth != 8 or ctype not in (2, 6):
        raise Bad("needs 8-bit RGB or RGBA (bit depth %d, colour type %d)" % (depth, ctype))
    if interlace != 0:
        raise Bad("interlaced")
    if not (1 <= width <= MAX_SIDE and 1 <= height <= MAX_SIDE):
        raise Bad("unsupported size %dx%d (1 to %d each way)" % (width, height, MAX_SIDE))
    bpp = 4 if ctype == 6 else 3
    stride = width * bpp
    want = height * (stride + 1)
    inflater = zlib.decompressobj()
    try:
        raw = inflater.decompress(b"".join(idat), want + 1)
    except zlib.error as e:
        raise Bad("damaged image data: %s" % e)
    if len(raw) != want:
        raise Bad("image data has the wrong size")
    if not inflater.eof:
        raise Bad("damaged image data: the zlib stream is cut short")
    rows, prev = [], bytearray(stride)
    for y in range(height):
        at = y * (stride + 1)
        kind, line = raw[at], bytearray(raw[at + 1:at + 1 + stride])
        if kind > 4:
            raise Bad("bad filter type %d" % kind)
        for x in range(stride):
            a = line[x - bpp] if x >= bpp else 0
            b = prev[x]
            c = prev[x - bpp] if x >= bpp else 0
            if kind == 1:
                line[x] = (line[x] + a) & 0xFF
            elif kind == 2:
                line[x] = (line[x] + b) & 0xFF
            elif kind == 3:
                line[x] = (line[x] + ((a + b) >> 1)) & 0xFF
            elif kind == 4:
                p = a + b - c
                pa, pb, pc = abs(p - a), abs(p - b), abs(p - c)
                if pa <= pb and pa <= pc:
                    pred = a
                elif pb <= pc:
                    pred = b
                else:
                    pred = c
                line[x] = (line[x] + pred) & 0xFF
        rows.append(bytes(line))
        prev = line
    return width, height, bpp, rows


def tga(width, height, bpp, rows):
    # no ID, no colour map, type 2 (true colour), origin 0,0, 32 bpp, descriptor 0x28
    header = struct.pack("<BBBHHBHHHHBB", 0, 0, 2, 0, 0, 0, 0, 0, width, height, 32, 0x28)
    body = bytearray()
    for row in rows:
        for x in range(width):
            p = row[x * bpp:(x + 1) * bpp]
            body += bytes((p[2], p[1], p[0], p[3] if bpp == 4 else 0xFF))
    return header + bytes(body)


def main(argv):
    if len(argv) != 3:
        sys.stderr.write("usage: tools/png2tga.py <in.png> <out.tga>\n")
        return 2
    try:
        with open(argv[1], "rb") as f:
            out = tga(*decode(f.read()))
    except (Bad, OSError) as e:
        sys.stderr.write("png2tga: %s: %s\n" % (argv[1], e))
        return 1
    temp = "%s.tmp%d" % (argv[2], os.getpid())
    try:
        # exclusive: never writes through a symlink planted at the temp name
        f = open(temp, "xb")
    except OSError as e:
        sys.stderr.write("png2tga: %s: %s\n" % (argv[2], e))
        return 1
    try:
        with f:
            f.write(out)
        os.replace(temp, argv[2])
    except OSError as e:
        sys.stderr.write("png2tga: %s: %s\n" % (argv[2], e))
        os.unlink(temp)
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
