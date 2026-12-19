#!/usr/bin/env python3
# Normalize TTF metrics so a downloaded font is treated as monospaced.
"""Normalize font metadata so fontconfig marks it as monospaced.

Why: kitty only offers `font_family` fonts that fontconfig marks with
spacing 100 (FC_MONO). NB Architekt Pro R is monospaced in practice (580 advance in
almost all glyphs), but some glyphs have a different advance and therefore
fontconfig treats it as proportional.

What the script does, without changing the outline:
  1. set every glyph advance to the most common advance;
  2. hhea.advanceWidthMax = common advance;
  3. post.isFixedPitch = 1;
  4. OS/2.panose.bProportion = 9 (monospaced).

Usage:
    python3 normalize-font.py INPUT.ttf OUTPUT.ttf

No external packages needed: standard library only. Works with TTF and OTF
(tables hmtx, hhea, post, OS/2 and cmap).
"""
import struct
import sys
from collections import Counter

def u16(d, o):
    return struct.unpack('>H', d[o:o + 2])[0]

def i16(d, o):
    return struct.unpack('>h', d[o:o + 2])[0]

def u32(d, o):
    return struct.unpack('>I', d[o:o + 4])[0]

def tables(d):
    n = u16(d, 4)
    out = {}
    for i in range(n):
        tag, _, off, ln = struct.unpack('>4sIII', d[12 + i * 16:28 + i * 16])
        out[tag.decode('latin-1')] = (off, ln)
    return out

def best_cmap(d, tabs):
    """Return (offset, format) of the best Unicode cmap subtable."""
    co = tabs['cmap'][0]
    best = None
    for i in range(u16(d, co + 2)):
        pid, eid, off = struct.unpack('>HHI', d[co + 4 + 8 * i:co + 12 + 8 * i])
        fmt = u16(d, co + off)
        if fmt not in (4, 12):
            continue
        if not (pid == 0 or (pid == 3 and eid in (1, 10))):
            continue
        if best is None or fmt > best[1]:
            best = (co + off, fmt)
    return best

def codepoints(d, tabs):
    """Map each codepoint to its glyph id."""
    o, fmt = best_cmap(d, tabs)
    cmap = {}
    if fmt == 4:
        sc = u16(d, o + 6) // 2
        ends = [u16(d, o + 14 + 2 * k) for k in range(sc)]
        starts = [u16(d, o + 16 + 2 * sc + 2 * k) for k in range(sc)]
        deltas = [i16(d, o + 16 + 4 * sc + 2 * k) for k in range(sc)]
        ros = [u16(d, o + 16 + 6 * sc + 2 * k) for k in range(sc)]
        for k in range(sc):
            for cp in range(starts[k], ends[k] + 1):
                if cp == 0xFFFF:
                    continue
                if ros[k] == 0:
                    g = (cp + deltas[k]) & 0xFFFF
                else:
                    g = u16(d, o + 16 + 6 * sc + 2 * k + ros[k] + 2 * (cp - starts[k]))
                    if g:
                        g = (g + deltas[k]) & 0xFFFF
                if g:
                    cmap[cp] = g
    else:
        ng = u32(d, o + 12)
        for i in range(ng):
            s, e, gs = struct.unpack('>III', d[o + 16 + 12 * i:o + 28 + 12 * i])
            for cp in range(s, e + 1):
                cmap[cp] = gs + (cp - s)
    return cmap

def checksum(d, off, ln):
    data = d[off:off + ln]
    data += b'\0' * (-len(data) % 4)
    return sum(struct.unpack('>%dI' % (len(data) // 4), data)) & 0xFFFFFFFF

def main(src, dst):
    d = bytearray(open(src, 'rb').read())
    tabs = tables(d)

    hm, _ = tabs['hmtx']
    hh, _ = tabs['hhea']
    nhm = u16(d, hh + 34)
    advances = [u16(d, hm + 4 * g) for g in range(nhm)]
    common = Counter(advances).most_common(1)[0][0]

    cmap = codepoints(d, tabs)
    by_glyph = {}
    for cp, g in cmap.items():
        by_glyph.setdefault(g, []).append(cp)

    changed = []
    for g in range(nhm):
        if advances[g] != common:
            changed.append((g, advances[g]))
            struct.pack_into('>H', d, hm + 4 * g, common)

    struct.pack_into('>H', d, hh + 10, common)          # hhea.advanceWidthMax

    if 'post' in tabs:
        p = tabs['post'][0]
        if u32(d, p) != 0x00030000:                       # format 3.0 lacks this field
            struct.pack_into('>I', d, p + 12, 1)          # post.isFixedPitch

    os2 = tabs['OS/2'][0]
    d[os2 + 32 + 3] = 9                                   # panose.bProportion

    # Recompute changed table checksums and head.checkSumAdjustment.
    for tag in ('hmtx', 'hhea', 'post', 'OS/2'):
        if tag in tabs:
            off, ln = tabs[tag]
            struct.pack_into('>I', d, 12 + list(tabs).index(tag) * 16 + 4, checksum(d, off, ln))
    head = tabs['head'][0]
    struct.pack_into('>I', d, head + 8, 0)
    total = checksum(d, 0, len(d))
    struct.pack_into('>I', d, head + 8, (0xB1B0AFBA - total) & 0xFFFFFFFF)

    open(dst, 'wb').write(d)

    print(f'common advance: {common}')
    print(f'adjusted glyphs: {len(changed)}')
    for g, a in changed:
        cps = ', '.join(f'U+{cp:04X}' for cp in sorted(by_glyph.get(g, []))[:6]) or 'no codepoint'
        print(f'  glyph {g}: {a} -> {common} ({cps})')

if __name__ == '__main__':
    if len(sys.argv) != 3:
        sys.exit(__doc__)
    main(sys.argv[1], sys.argv[2])
