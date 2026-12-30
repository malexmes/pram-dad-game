#!/usr/bin/env python3
"""Moves the start and finish of every stop on to ground a pram can reach, about 230 m apart on foot. Reads .build/walls.bin from tools/walls.py"""
import json, math, pathlib, struct, sys
from walls import outside
from collections import deque
ROOT = pathlib.Path(__file__).resolve().parent.parent; F = ROOT / "PramDad/Resources/places-osm.json"
C, N = 1.5, 560; H = 420
data = json.loads(F.read_text()); d = (ROOT / ".build/walls.bin").read_bytes(); o = 4
for _ in range(struct.unpack_from("<I", d)[0]):
    l, = struct.unpack_from("<I", d, o); name = d[o + 4:o + 4 + l].decode(); o += 4 + l
    sx, sz, gx, gz = struct.unpack_from("<4d", d, o); m, = struct.unpack_from("<I", d, o + 32); w = struct.unpack_from(f"<{m}f", d, o + 36); o += 36 + m * 4 + N * N   # the ground map is worked out again below
    v, = struct.unpack_from("<I", d, o); roads = struct.unpack_from(f"<{v}f", d, o + 4); o += 4 + v * 4
    if sys.argv[1:] and name not in sys.argv[1:]: continue   # only the stops asked for
    ox, oz = gx - H, gz - H
    def grid(r):
        shut = bytearray(N * N)
        for q in range(0, m, 4):
            x1, z1, x2, z2 = w[q:q + 4]
            if max(x1, x2) < ox or min(x1, x2) > ox + 2 * H or max(z1, z2) < oz or min(z1, z2) > oz + 2 * H: continue
            st = int(math.hypot(x2 - x1, z2 - z1) / .7) + 1
            for k in range(st + 1):
                x, z = x1 + (x2 - x1) * k / st - ox, z1 + (z2 - z1) * k / st - oz
                if min(x, z) < r + 2 or max(x, z) > 2 * H - r - 4: continue
                for b in range(math.ceil((z - r) / C), int((z + r) // C) + 1):
                    for a in range(math.ceil((x - r) / C), int((x + r) // C) + 1): shut[b * N + a] = 1
        return shut
    tar = bytearray(N * N)   # nobody stops for a snack in the road
    for q in range(0, v, 5):
        x1, z1, x2, z2, t = roads[q:q + 5]; r = t / 2 + 1; st = int(math.hypot(x2 - x1, z2 - z1) / 1.2) + 1
        for k in range(st + 1):
            x, z = x1 + (x2 - x1) * k / st - ox, z1 + (z2 - z1) * k / st - oz
            if min(x, z) < r + 2 or max(x, z) > 2 * H - r - 4: continue
            for b in range(math.ceil((z - r) / C), int((z + r) // C) + 1):
                for a in range(math.ceil((x - r) / C), int((x + r) // C) + 1):
                    if math.hypot(a * C - x, b * C - z) <= r: tar[b * N + a] = 1
    open_ = outside(gx, gz); shut = bytearray(a or b != 1 for a, b in zip(grid(1.3), open_))   # roomier than the game asks for, so nobody has to squeeze
    def flood(k):
        D = {k: 0}; q = deque([k])
        while q:
            k = q.popleft()
            if not (0 < k % N < N - 1 and 0 < k // N < N - 1): continue
            for s in (1, -1, N, -N):
                if not shut[k + s] and k + s not in D: D[k + s] = D[k] + 1; q.append(k + s)
        return D
    mid = N // 2 * (N + 1); near = sorted(((a * a + b * b, mid + a + b * N) for a in range(-70, 71) for b in range(-70, 71)))
    seen = set(); D = None
    for q, k in near:
        if shut[k] or k in seen: continue
        E = flood(k); seen |= E.keys()
        if len(E) > 12000: D = E; g = k; break
    if D is None: print("NO GROUND", name); continue
    pos = lambda k: (round(ox + k % N * C, 1), round(oz + k // N * C, 1))
    far = lambda k: math.hypot(pos(k)[0] - sx, pos(k)[1] - sz)
    wide = grid(4.5); snug = grid(3); g = next((k for w_ in (wide, snug) for _, k in near if k in D and not w_[k] and not tar[k]), g); q = g != mid   # room to come round to Dad's face
    D = flood(g)
    start = min((k for k, v in D.items() if 200 < v * C * .85 < 245), key=lambda k: far(k) + 60 * tar[k])
    x, z = pos(g) if q else (gx, gz); s = pos(start); walk = round(D[start] * C * .85)
    print(f"{name:14} finish moved {math.hypot(x - gx, z - gz):4.0f} m, start moved {far(start):4.0f} m, walk {walk} m", "IN THE ROAD" * tar[g])
    data["stops"][name] = {"x": x, "z": z, "sx": s[0], "sz": s[1], "walk": walk}
F.write_text(json.dumps(data, separators=(",", ":"), ensure_ascii=False))
