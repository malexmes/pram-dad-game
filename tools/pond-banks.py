#!/usr/bin/env python3
"""Gives a bank to every pond edge that the open map left without one, so that nobody strolls into the water. Safe to run twice."""
import collections, json, math, struct, zlib
from walls import RES, SOLID
T = [tuple(t) for t in json.loads((RES / "Map/tiles.json").read_text())]; raw, edges, segs = {}, collections.Counter(), collections.defaultdict(list); where = {}
def near(x, z): return math.floor(x / 4), math.floor(z / 4)
for i, j in T:
    d = zlib.decompress((RES / f"Map/t_{i}_{j}.pdt").read_bytes()[4:], -15); raw[i, j] = d; n, *g = struct.unpack_from("<6I", d, 4); ns, = struct.unpack_from("<I", d, 28); ox, oz = i * 256 + 128, j * 256 + 128
    o = 48 + n * 16 + sum(g[:4]) * 4; I = struct.unpack_from(f"<{g[4]}I", d, o); o += g[4] * 4; P = {}
    for k in set(I): x, y, z = struct.unpack_from("<3h", d, 48 + k * 16); P[k] = (round(x / 100 + ox, 1), round(z / 100 + oz, 1), y)
    for q in range(0, len(I), 3):
        t = [P[k] for k in I[q:q + 3]]
        if t[0][2] < -100: continue   # the river has its own banks
        for a, b in ((0, 1), (1, 2), (2, 0)):
            e = tuple(sorted((t[a][:2], t[b][:2])))
            if e[0] != e[1]: edges[e] += 1; where[e] = (i, j)
    q = struct.unpack_from(f"<{ns * 4}h", d, o)
    for k in range(0, ns * 4, 4):
        a, b, c, e = q[k] / 100 + ox, q[k + 1] / 100 + oz, q[k + 2] / 100 + ox, q[k + 3] / 100 + oz; m = int(math.hypot(c - a, e - b)) + 1
        for w in range(m + 1): p = (a + (c - a) * w / m, b + (e - b) * w / m); segs[near(*p)].append(p)
def banked(x, z):
    a, b = near(x, z); return any(math.hypot(p[0] - x, p[1] - z) < 1.6 for u in (-1, 0, 1) for v in (-1, 0, 1) for p in segs[a + u, b + v])
from PIL import Image, ImageDraw
def pictures(i, j, S=4):
    """The water and the dry ground of one tile, four dots to the metre."""
    W, G = (Image.new("1", (256 * S, 256 * S)) for _ in "ab"); w, g_ = ImageDraw.Draw(W), ImageDraw.Draw(G)
    for a in (i - 1, i, i + 1):
        for b in (j - 1, j, j + 1):
            if (a, b) not in raw: continue
            d = raw[a, b]; n, *g = struct.unpack_from("<6I", d, 4); o = 48 + n * 16; px, pz = (a - i) * 256 + 128, (b - j) * 256 + 128
            V = [((v[0] / 100 + px) * S, (v[2] / 100 + pz) * S, v[1], v[4]) for v in struct.iter_unpack("<3h3b3B2h", d[48:o])]
            for off, c, pen, low, top in ((0, g[0], g_, -3, 14), (sum(g[:4]), g[4], w, -700, 0)):
                I = struct.unpack_from(f"<{c}I", d, o + off * 4)
                for q in range(0, c, 3):
                    t = [V[k] for k in I[q:q + 3]]
                    if t[0][3] > 60 and all(low <= v[2] <= top for v in t): pen.polygon([v[:2] for v in t], fill=1)
    return W.load(), G.load()
seen = {}
def look(x, z):
    i, j = math.floor(x / 256), math.floor(z / 256)
    if (i, j) not in raw: return 0, 0
    if (i, j) not in seen: seen[i, j] = pictures(i, j)
    a, b = int((x - i * 256) * 4), int((z - j * 256) * 4); return seen[i, j][0][a, b] > 0, seen[i, j][1][a, b] > 0
new = collections.defaultdict(list); total = 0
for ((x1, z1), (x2, z2)), c in edges.items():
    if c != 1: continue
    l = math.hypot(x2 - x1, z2 - z1); m = math.ceil(l / 3); nx, nz = -(z2 - z1) / l, (x2 - x1) / l
    for k in range(m):
        a, b, c_, e = (x1 + (x2 - x1) * k / m, z1 + (z2 - z1) * k / m, x1 + (x2 - x1) * (k + 1) / m, z1 + (z2 - z1) * (k + 1) / m); x, z = (a + c_) / 2, (b + e) / 2
        if banked(x, z): continue
        (w1, g1), (w2, g2) = look(x + nx, z + nz), look(x - nx, z - nz)
        if (w1 and not g1 and g2 and not w2) or (w2 and not g2 and g1 and not w1):   # open water on one side, dry land on the other, no bridge above
            t = (math.floor(x / 256), math.floor(z / 256)); new[t].append((a, b, c_, e)); total += l / m
for (i, j), L in new.items():
    d = raw[i, j]; n, *g = struct.unpack_from("<6I", d, 4); ns, = struct.unpack_from("<I", d, 28); o = 48 + n * 16 + sum(g) * 4 + ns * 8; c = lambda v: max(-32767, min(32767, round(v * 100)))
    add = b"".join(struct.pack("<4h", c(a - i * 256 - 128), c(b - j * 256 - 128), c(e - i * 256 - 128), c(f - j * 256 - 128)) for a, b, e, f in L)
    d = d[:28] + struct.pack("<I", ns + len(L)) + d[32:o] + add + d[o:]; z = zlib.compressobj(9, zlib.DEFLATED, -15); (RES / f"Map/t_{i}_{j}.pdt").write_bytes(struct.pack("<I", len(d)) + z.compress(d) + z.flush())
    print((i, j), len(L), "edges", [round(v) for v in L[0]])
print(round(total), "metres of bank")
