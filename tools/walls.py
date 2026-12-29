#!/usr/bin/env python3
"""Writes the walls round every stop to .build/walls.bin, so that the walking test can try each one: python3 tools/walls.py && swift test"""
import json, math, pathlib, struct, sys, zlib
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
    x, z = i * 256, j * 256; gone = lambda a, b: not (RES / f"Map/t_{a}_{b}.pdt").exists()
    if gone(i - 1, j): s += [x + 4, z, x + 4, z + 256]
    if gone(i + 1, j): s += [x + 252, z, x + 252, z + 256]
    if gone(i, j - 1): s += [x, z + 4, x + 256, z + 4]
    if gone(i, j + 1): s += [x, z + 252, x + 256, z + 252]
    return s
def roads(i, j):
    f = RES / f"Map/t_{i}_{j}.pdt"
    if not f.exists(): return []
    d = zlib.decompress(f.read_bytes()[4:], -15); n, *g = struct.unpack_from("<6I", d, 4); ns, np, ne = struct.unpack_from("<3I", d, 28); o = 48 + n * 16 + sum(g) * 4 + ns * 8 + np * 7; r = []
    for _ in range(ne):
        c, w = struct.unpack_from("<Hf", d, o + 10); o += 16; p = struct.unpack_from(f"<{c * 2}f", d, o); o += c * 8
        for k in range(0, c * 2 - 2, 2): r += [*p[k:k + 4], w]
    return r
RAIL = (141, 130, 115)
def outside(gx, gz, size=560, c=1.5, half=420):
    """1 is open ground and 2 is ground under an arch or a roof. 0 is water, rails or nothing at all. Squares match those in Core/Nav.swift."""
    from PIL import Image, ImageDraw
    ground, roof = Image.new("1", (size, size)), Image.new("1", (size, size)); G, R = ImageDraw.Draw(ground), ImageDraw.Draw(roof); rails = []
    for i in range(math.floor((gx - half) / 256), math.floor((gx + half) / 256) + 1):
        for j in range(math.floor((gz - half) / 256), math.floor((gz + half) / 256) + 1):
            f = RES / f"Map/t_{i}_{j}.pdt"
            if not f.exists(): continue
            d = zlib.decompress(f.read_bytes()[4:], -15); n, *g = struct.unpack_from("<6I", d, 4); o = 48 + n * 16; px, pz = i * 256 + 128 - gx + half, j * 256 + 128 - gz + half
            V = [((x / 100 + px) / c, (z / 100 + pz) / c, y, up, (r, gr, b)) for x, y, z, _, up, _, r, gr, b, _, _ in struct.iter_unpack("<3h3b3B2h", d[48:o])]
            I = struct.unpack_from(f"<{g[0]}I", d, o)   # layer 0 holds the ground and the roofs; water is in another
            for q in range(0, len(I), 3):
                t = [V[k] for k in I[q:q + 3]]; low, top = min(v[2] for v in t), max(v[2] for v in t)
                if t[0][3] < 60: continue
                p = [v[:2] for v in t]
                if low > 180: R.polygon(p, fill=1)
                elif 0 <= low and top <= 14: (rails.append(p) if t[0][4] == RAIL else G.polygon(p, fill=1))
    for p in rails: G.polygon(p, fill=0)
    return bytes(0 if not a else 2 if b else 1 for a, b in zip(ground.convert("L").tobytes(), roof.convert("L").tobytes()))
def standing(mask, x, z, gx, gz, size=560, c=1.5, half=420): return mask[round((z - gz + half) / c) * size + round((x - gx + half) / c)] == 1
if __name__ == "__main__":
  bad = []
  stops = json.loads((RES / "places-osm.json").read_text())["stops"]; out = (ROOT / ".build"); out.mkdir(exist_ok=True)
  with open(out / "walls.bin", "wb") as f:
    f.write(struct.pack("<I", len(stops)))
    for name, s in stops.items():
        ci, cj = math.floor(s["sx"] / 256), math.floor(s["sz"] / 256); w = [v for i in range(ci - 2, ci + 3) for j in range(cj - 2, cj + 3) for v in tile(i, j)]
        b = name.encode(); f.write(struct.pack("<I", len(b)) + b + struct.pack("<4d", s["sx"], s["sz"], s["x"], s["z"]) + struct.pack("<I", len(w)) + struct.pack(f"<{len(w)}f", *w)); r = [v for i in range(ci - 2, ci + 3) for j in range(cj - 2, cj + 3) for v in roads(i, j)]
        mask = outside(s["x"], s["z"]); f.write(mask + struct.pack("<I", len(r)) + struct.pack(f"<{len(r)}f", *r))
        for what, x, z in (("start", s["sx"], s["sz"]), ("finish", s["x"], s["z"])):
            if not standing(mask, x, z, s["x"], s["z"]): bad.append(f"{name}: the {what} is in a building, in water or on the rails")
  print(len(stops), "stops"); print("\n".join(bad)); sys.exit(bool(bad))
