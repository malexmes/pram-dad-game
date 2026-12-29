#!/usr/bin/env python3
"""Finds house walls that stand in exactly the same place, which flicker, and sets the smaller one back by a hand's width.
The open map draws some houses twice: whole, and in parts. `flicker.py` counts them and fails. `flicker.py fix` puts them right. Safe to run twice."""
import collections, json, math, pathlib, sys, zlib
import numpy as np
MAP = pathlib.Path(__file__).resolve().parent.parent / "PramDad/Resources/Map"; STEP, SAME, LEAST = .07, .045, 1.5   # metres, metres, square metres
V = np.dtype([("p", "<i2", 3), ("n", "i1", 3), ("c", "u1", 3), ("uv", "<i2", 2)])
raw, walls, cells = {}, [], collections.defaultdict(list)
for i, j in map(tuple, json.loads((MAP / "tiles.json").read_text())):
    d = bytearray(zlib.decompress((MAP / f"t_{i}_{j}.pdt").read_bytes()[4:], -15)); raw[i, j] = d; n, *g = np.frombuffer(d, "<u4", 6, 4); n = int(n)
    v = np.frombuffer(d, V, n, 48); I = np.frombuffer(d, "<u4", int(sum(g[:4])), 48 + n * 16); at = 0
    for part in g[:4]:
        q = I[at:at + part]; at += int(part); k = 0
        while k + 5 < len(q):
            a, b, c, a2, c2, e = q[k:k + 6]
            if a != a2 or c != c2 or v["n"][a][1] or b != a + 1 or c != a + 2 or e != a + 3: k += 3; continue
            k += 6; A, B, C = (v["p"][s].astype(float) / 100 for s in (a, b, c)); w = math.hypot(B[0] - A[0], B[2] - A[2]); h = C[1] - A[1]
            if w * h < LEAST or w < .3: continue
            nx, nz = v["n"][a][0] / 127., v["n"][a][2] / 127.; l = math.hypot(nx, nz) or 1; ux, uz = (B[0] - A[0]) / w, (B[2] - A[2]) / w; nx, nz = (uz, -ux) if uz * nx - ux * nz > 0 else (-uz, ux)
            ox, oz = i * 256 + 128 + A[0], j * 256 + 128 + A[2]; walls.append((ox, oz, ux, uz, w, A[1], C[1], nx, nz, (i, j), int(a)))
for k, w in enumerate(walls):
    for s in range(int(w[4] / 4) + 2): t = min(w[4], s * 4); cells[math.floor((w[0] + w[2] * t) / 4), math.floor((w[1] + w[3] * t) / 4)].append(k)
def hides(a, b):
    """Whether wall b is in the same place as wall a, facing the same way."""
    if a[7] * b[7] + a[8] * b[8] < .9995: return False
    x, z = b[0] - a[0], b[1] - a[1]; m = x + b[2] * b[4], z + b[3] * b[4]
    if max(abs(x * a[7] + z * a[8]), abs(m[0] * a[7] + m[1] * a[8])) > SAME: return False
    s, e = sorted((x * a[2] + z * a[3], m[0] * a[2] + m[1] * a[3])); return max(0, min(a[4], e) - max(0, s)) * max(0, min(a[6], b[6]) - max(a[5], b[5])) > LEAST
order = sorted(range(len(walls)), key=lambda k: -walls[k][4] * (walls[k][6] - walls[k][5])); level = {}; area = 0
for k in order:
    w = walls[k]; near = {q for s in range(int(w[4] / 4) + 2) for t in [min(w[4], s * 4)] for u in (-1, 0, 1) for r in (-1, 0, 1) for q in cells.get((math.floor((w[0] + w[2] * t) / 4) + u, math.floor((w[1] + w[3] * t) / 4) + r), ()) if q in level and q != k}
    hit = [level[q] for q in near if hides(walls[q], w)]; level[k] = 1 + max(hit) if hit else 0; area += w[4] * (w[6] - w[5]) if hit else 0
bad = [k for k in level if level[k]]; print(f"{len(walls)} walls, {len(bad)} in the same place as another, {area:.0f} square metres, at most {max(level.values())} deep")
if "fix" in sys.argv:
    for k in bad:
        w = walls[k]; v = np.frombuffer(raw[w[9]], V, int(np.frombuffer(raw[w[9]], "<u4", 1, 4)[0]), 48)
        for q in range(4): v["p"][w[10] + q][0] -= round(w[7] * STEP * level[k] * 100); v["p"][w[10] + q][2] -= round(w[8] * STEP * level[k] * 100)
    for t in {walls[k][9] for k in bad}: z = zlib.compressobj(9, zlib.DEFLATED, -15); d = raw[t]; (MAP / f"t_{t[0]}_{t[1]}.pdt").write_bytes(len(d).to_bytes(4, "little") + z.compress(bytes(d)) + z.flush())
elif bad: print("for example", [tuple(round(x, 1) for x in walls[k][:2]) for k in bad[:5]]); sys.exit(1)
