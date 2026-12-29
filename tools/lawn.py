#!/usr/bin/env python3
"""The old fortress has a lawn of its own that rises to a metre, so shoes sank into it. This lays the lawn flat, just above the grass of the map. Safe to run twice."""
import pathlib, struct, zlib
F = pathlib.Path(__file__).resolve().parent.parent / "PramDad/Resources/Models/tower_of_london.pdm"
d = bytearray(zlib.decompress(F.read_bytes()[4:], -15)); n, _, unit = struct.unpack_from("<IIf", d, 4); flat = 0
for k in range(n):
    o = 16 + k * 12; r, g, b = d[o + 9:o + 12]; y, = struct.unpack_from("<h", d, o + 2)
    if g > r + 8 and g > b + 30 and y * unit < 1.2:
        struct.pack_into("<h", d, o + 2, round(.15 / unit)); struct.pack_into("<bbb", d, o + 6, 0, 127, 0); flat += 1
z = zlib.compressobj(9, zlib.DEFLATED, -15); F.write_bytes(len(d).to_bytes(4, "little") + z.compress(bytes(d)) + z.flush()); print(flat, "corners laid flat")
