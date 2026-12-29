#!/usr/bin/env python3
"""Writes the walls round every stop to .build/walls.bin, so that the walking test can try each one: python3 tools/walls.py && swift test"""
import json, math, pathlib, struct, zlib
ROOT = pathlib.Path(__file__).resolve().parent.parent; RES = ROOT / "PramDad/Resources"
SOLID = {0: 0.3, 1: 0.18, 2: 0.45, 6: 0.18, 7: 0.18, 8: 0.18, 9: 0.18}   # as in TileReader: trees, lamps, benches, bins, beacons, bollards, lights
def tile(i, j):
    f = RES / f"Map/t_{i}_{j}.pdt"
    if not f.exists(): return []
    d = zlib.decompress(f.read_bytes()[4:], -15); n, *g = struct.unpack_from("<6I", d, 4); ns, np = struct.unpack_from("<2I", d, 28)
    ox, oz, o = i * 256 + 128, j * 256 + 128, 48 + n * 16 + sum(g) * 4
    q = struct.unpack_from(f"<{ns * 4}h", d, o); s = [v / 100 + (oz if k % 2 else ox) for k, v in enumerate(q)]; o += ns * 8
    for k in range(np):
        kind = d[o + k * 7]; x, z = struct.unpack_from("<2h", d, o + k * 7 + 1)
        if kind in SOLID: h = SOLID[kind]; s += [x / 100 + ox - h, z / 100 + oz, x / 100 + ox + h, z / 100 + oz]
    return s
stops = json.loads((RES / "places-osm.json").read_text())["stops"]; out = (ROOT / ".build"); out.mkdir(exist_ok=True)
with open(out / "walls.bin", "wb") as f:
    f.write(struct.pack("<I", len(stops)))
    for name, s in stops.items():
        ci, cj = math.floor(s["sx"] / 256), math.floor(s["sz"] / 256); w = [v for i in range(ci - 2, ci + 3) for j in range(cj - 2, cj + 3) for v in tile(i, j)]
        b = name.encode(); f.write(struct.pack("<I", len(b)) + b + struct.pack("<4d", s["sx"], s["sz"], s["x"], s["z"]) + struct.pack("<I", len(w)) + struct.pack(f"<{len(w)}f", *w))
print(len(stops), "stops")
