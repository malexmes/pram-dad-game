// Cuts the open map of central London into small tiles that the app can stream.
//   node tools/bake-map.mjs <folder with the packed map data> [folder of another piece ...]
// Afterwards run: python3 tools/flicker.py fix
// Input: OpenStreetMap and Overture data already packed there (ODbL). Output: PramDad/Resources/Map/*.pdt
import fs from 'node:fs'; import path from 'node:path'; import zlib from 'node:zlib'; import { pathToFileURL, fileURLToPath } from 'node:url';
const SRC = path.resolve(process.argv[2]), OUT = path.join(path.dirname(fileURLToPath(import.meta.url)), '../PramDad/Resources/Map');
const { readPack, project, hash } = await import(pathToFileURL(SRC + '/src/data.js'));
const { ShapeUtils, Vector2 } = await import(pathToFileURL(SRC + '/node_modules/three/build/three.module.js'));
const T = 256, pack = (dir, n) => { const b = Buffer.from(JSON.parse(fs.readFileSync(`${dir}/${n}.json`)).join(''), 'base64'), u = new Uint8Array(b.length); u.set(b); return readPack(u, n); };
// The centre, the north-west, and any other piece named on the command line.
const DIRS = [`${SRC}/public/data`, `${SRC}/public/data/north`, ...process.argv.slice(3).map(d => path.resolve(d))];
const LM = JSON.parse(fs.readFileSync(path.join(OUT, '../Models/landmarks.json')));   // landmarks that stand in for map buildings, all in the centre

// ---- one tile being filled. Groups: 0 plain colour, 1 masonry, 2 glass, 3 shop front, 4 water
class Tile {
  constructor(i, j) { this.i = i; this.j = j; this.p = []; this.n = []; this.c = []; this.uv = []; this.g = [[], [], [], [], []]; this.seg = []; this.props = []; this.edges = []; }
  v(x, y, z, nx, ny, nz, c, u = 0, w = 0) { this.p.push(x - this.i * T - T / 2, y, z - this.j * T - T / 2); this.n.push(nx, ny, nz); this.c.push(c >> 16, c >> 8 & 255, c & 255); this.uv.push(u, w); return this.p.length / 3 - 1; }
  quad(g, a, b, c, d) { this.g[g].push(a, b, c, a, c, d); }
}
const tiles = new Map(), at = (x, z) => tiles.get(Math.floor(x / T) + ',' + Math.floor(z / T));
const mul = (c, k) => [16, 8, 0].reduce((o, s) => o | Math.max(0, Math.min(255, Math.round((c >> s & 255) * k))) << s, 0);
const mix = (a, b, t) => [16, 8, 0].reduce((o, s) => o | Math.round((a >> s & 255) * (1 - t) + (b >> s & 255) * t) << s, 0);

// ---- one piece of the map after another
let hips = 0;
for (const d of DIRS) for (const t of pack(d, 'ground').head.tiles) if (!tiles.has(t[0] + ',' + t[1])) tiles.set(t[0] + ',' + t[1], new Tile(t[0], t[1]));   // a house may stand on a neighbour's tile
DIRS.forEach((dir, piece) => {
const G = pack(dir, 'ground'), B = pack(dir, 'buildings'), S = pack(dir, 'streets'), replaced = new Set(piece ? [] : LM.flatMap(l => l.replaces || []));
// Corners shared with a neighbour carry the neighbour's number, so that traffic can cross over.
const same = new Map(); ['centre', 'north'].forEach((n, q) => { const l = S.head.joins?.[n] || []; for (let i = 0; i + 1 < l.length; i += 2) same.set(l[i], l[i + 1] + q * 1e6); }); const corner = v => same.get(v) ?? v + piece * 1e6;

// ---- ground
const V = G.get('v'), I = G.get('i'), LAYER = [[0, 0x6f7278], [.12, 0xcfc6b8], [.135, 0x86b85a], [.125, 0xdcc79a]];
for (const h of G.head.tiles) {
  const t = tiles.get(h[0] + ',' + h[1]);
  LAYER.forEach(([y, col], k) => {
    const [vo, vn, io, ii] = h.slice(2 + k * 4, 6 + k * 4); if (!ii) return; const base = t.p.length / 3;
    for (let i = 0; i < vn; i++) { const x = (V[(vo + i) * 2] - 2000) / 100 + t.i * T, z = (V[(vo + i) * 2 + 1] - 2000) / 100 + t.j * T; t.v(x, y, z, 0, 1, 0, mul(col, .96 + .08 * hash(Math.round(x / 7), Math.round(z / 7)))); }
    for (let i = 0; i < ii; i++) t.g[0].push(base + I[io + i]);
  });
  const K = G.lines('kerb'); for (let q = h[18]; q < h[18] + h[19]; q++) { const l = K.of(q); let a, b; for (let k = 0; k < l.length / 2; k++) { const x = l[k * 2], z = l[k * 2 + 1], a2 = t.v(x, .125, z, 0, 1, 0, 0xe9e3d8), b2 = t.v(x, -.02, z, 0, 1, 0, 0xb9b2a6); if (k) t.quad(0, a, b, b2, a2); a = a2; b = b2; } }
}
// a flat mesh in world coordinates, dealt to the tiles by the middle of each triangle
const flat = (name, y, col, g = 0) => { const v = G.get(name + '.v'), ix = G.get(name + '.i'); for (let i = 0; i < ix.length; i += 3) { const q = [0, 1, 2].map(k => [v[ix[i + k] * 2], v[ix[i + k] * 2 + 1]]), t = at((q[0][0] + q[1][0] + q[2][0]) / 3, (q[0][1] + q[1][1] + q[2][1]) / 3); if (t) t.g[g].push(...q.map(p => t.v(p[0], y, p[1], 0, 1, 0, col))); } };
flat('river', -5.2, 0x5b9fb5, 4); flat('pond', -.45, 0x62aebd, 4); flat('bridge', -1.4, 0x8a857b); flat('rail', .02, 0x8d8273);
const wall = (name, top, foot, col, thick) => { const L = G.lines(name); for (let i = 0; i < L.n; i++) { const l = L.of(i); for (let k = 0; k + 3 < l.length; k += 2) { const [x1, z1, x2, z2] = l.subarray(k, k + 4), len = Math.hypot(x2 - x1, z2 - z1); if (len < .01) continue; const t = at((x1 + x2) / 2, (z1 + z2) / 2); if (!t) continue; const nx = -(z2 - z1) / len, nz = (x2 - x1) / len;
  for (const s of [-1, 1]) { const o = s * thick, a = [[x1, z1], [x2, z2]].map(p => [p[0] + nx * o, p[1] + nz * o]); const v = [[a[0], top], [a[1], top], [a[1], foot], [a[0], foot]].map(([p, y]) => t.v(p[0], y, p[1], nx * s, 0, nz * s, mul(col, y === foot ? .8 : 1))); t.quad(0, ...v); }
  const v = [[x1, z1, -1], [x2, z2, -1], [x2, z2, 1], [x1, z1, 1]].map(([x, z, s]) => t.v(x + nx * thick * s, top, z + nz * thick * s, 0, 1, 0, mul(col, 1.08))); t.quad(0, ...v); t.seg.push(x1, z1, x2, z2); } } };
wall('bank', 1.05, -6, 0xc9bfae, .25); wall('parapet', 1.08, -1.5, 0xd3cabb, .2); wall('pondedge', .3, -.7, 0xbdb4a4, .15);

// ---- zebra crossings and centre lines
const paint = (x, z, yaw, l, w, col = 0xf7f4ec) => { const t = at(x, z); if (!t) return; const c = Math.cos(yaw), s = Math.sin(yaw); t.quad(0, ...[[-l / 2, -w / 2], [l / 2, -w / 2], [l / 2, w / 2], [-l / 2, w / 2]].map(([a, d]) => t.v(x + c * a - s * d, .02, z + s * a + c * d, 0, 1, 0, col))); };
const X = G.get('cross'); for (let i = 0; i < X.length; i += 5) { const [x, z, yaw, w, kind] = X.subarray(i, i + 5), c = Math.cos(yaw), s = Math.sin(yaw), n = Math.floor(w / 1.1); for (let k = 0; k < n; k++) { const o = (k - (n - 1) / 2) * 1.1; if (kind === 1) paint(x - s * o, z + c * o, yaw, 2.8, .55); else { paint(x + c * 1.5 - s * o, z + s * 1.5 + c * o, yaw, .12, .6); paint(x - c * 1.5 - s * o, z - s * 1.5 + c * o, yaw, .12, .6); } } }
const C = G.lines('centre'); for (let i = 0; i < C.n; i++) { const l = C.of(i); let s = 0; for (let k = 0; k + 3 < l.length; k += 2) { const dx = l[k + 2] - l[k], dz = l[k + 3] - l[k + 1], L = Math.hypot(dx, dz); for (let q = (6 - s % 6) % 6; q < L; q += 6) paint(l[k] + dx * q / L, l[k + 1] + dz * q / L, Math.atan2(dz, dx), 2.4, .14); s += L; } }

// ---- buildings: walls with whole bays of windows, simple roofs
const PAL = [[0xc79a6b, 0xb98a5e, 0xd4ad7e, 0xbf9468], [0xb5573f, 0xc26a4c, 0xa84c3a, 0xc97a5a], [0xf4ece0, 0xf1e2cc, 0xf3dcd2, 0xe3ebe8, 0xf6edc9], [0xe2d5bb, 0xd9ccb2, 0xe8dfca], [0x9fc4d4, 0x8fb4cc, 0xb4d3d8], [0xb9b4aa, 0xc6c0b4], [0xdccfb4, 0xd3c3a2], [0x9fa9ad, 0xb1b8ba]], ROOF = [0x7c8088, 0x8a7466, 0x9b5e4a, 0x6f7a83, 0xa09a90];
const ring = B.lines('ring'), at0 = B.get('rings'), f = Object.fromEntries(['h', 'mh', 'mat', 'col', 'rcol', 'roof', 'use', 'seed', 'rh'].map(k => [k, B.get(k)]));
for (let b = 0; b < f.h.length; b++) {
  const outer = ring.of(at0[b]), h = f.h[b], y0 = f.mh[b], m = f.mat[b], r = hash(f.seed[b], 3); let cx = 0, cz = 0; const n = outer.length / 2; for (let k = 0; k < n; k++) { cx += outer[k * 2] / n; cz += outer[k * 2 + 1] / n; }
  const t = at(cx, cz); if (!t || n < 3) continue; const rings = []; for (let q = at0[b]; q < at0[b + 1]; q++) rings.push(ring.of(q));
  if (y0 < 2.4) for (const l of rings) for (let k = 0; k < l.length / 2; k++) { const j = (k + 1) % (l.length / 2); t.seg.push(l[k * 2], l[k * 2 + 1], l[j * 2], l[j * 2 + 1]); }
  if (replaced.has(b)) continue;
  let col = f.col[b] >= 0 ? mix(f.col[b], 0xf0e2c8, .3) : PAL[m][Math.floor(r * PAL[m].length)]; col = mul(col, .95 + .1 * hash(f.seed[b], 5)); const rc = f.rcol[b] >= 0 ? mix(f.rcol[b], 0x9a8f86, .3) : ROOF[Math.floor(hash(f.seed[b], 7) * ROOF.length)];
  // corners that really turn
  const P = []; for (let k = 0; k < n; k++) { const a = [outer[(k + n - 1) % n * 2], outer[(k + n - 1) % n * 2 + 1]], p = [outer[k * 2], outer[k * 2 + 1]], c = [outer[(k + 1) % n * 2], outer[(k + 1) % n * 2 + 1]]; const x = (p[0] - a[0]) * (c[1] - p[1]) - (p[1] - a[1]) * (c[0] - p[0]); if (Math.abs(x) > .12 * Math.hypot(p[0] - a[0], p[1] - a[1]) * Math.hypot(c[0] - p[0], c[1] - p[1])) P.push(p); }
  const hip = P.length === 4 && y0 < 3 && h > 5 && h < 26 && [1, 5, 7].includes(f.roof[b]) && m !== 4, rise = hip ? Math.min(3.2, h * .3) : 0, H = h - rise, masonry = m === 4 ? 2 : 1, floors = Math.max(1, Math.round((H - Math.max(0, y0)) / 3.4)), shop = f.use[b] >= 1 && y0 < 1 && H > 5 ? 3.6 : 0, up = Math.max(1, Math.round((H - shop) / 3.4)), tint = [0x2f5d50, 0x8c2f39, 0x24476b, 0xd08a2c, 0x5a3b63, 0x37474f][Math.floor(hash(f.seed[b], 9) * 6)];
  rings.forEach((l, q) => { const N = l.length / 2; for (let k = 0; k < N; k++) { const j = (k + 1) % N, x1 = l[k * 2], z1 = l[k * 2 + 1], x2 = l[j * 2], z2 = l[j * 2 + 1], L = Math.hypot(x2 - x1, z2 - z1); if (L < .05) continue; const nx = (z2 - z1) / L, nz = -(x2 - x1) / L, bays = L < 1.8 ? 0 : Math.max(1, Math.round(L / 3)), low = Math.max(y0, shop);
    const put = (g, a, c, k0, k1, u0, u1, v0, v1) => { const v = [t.v(x1, a, z1, nx, 0, nz, k0, u0, v0), t.v(x2, a, z2, nx, 0, nz, k0, u1, v0), t.v(x2, c, z2, nx, 0, nz, k1, u1, v1), t.v(x1, c, z1, nx, 0, nz, k1, u0, v1)]; t.quad(g, ...v); };
    if (shop) { const sb = L < 2 ? 0 : Math.max(1, Math.round(L / 4)); if (sb) put(3, 0, shop, tint, tint, 0, sb, 0, 1); else put(0, 0, shop, col, col); }
    if (!bays || H - low < 2) put(0, low, H, mul(col, .92), col); else put(masonry, low, H, mul(col, .9), col, 0, bays, 0, shop ? up : floors); } });
  if (hip) { // two long slopes and two hips
    hips++; let A = P; const d = (p, q) => Math.hypot(p[0] - q[0], p[1] - q[1]); if (d(P[0], P[1]) < d(P[1], P[2])) A = [P[1], P[2], P[3], P[0]]; const mid = (p, q, s) => [p[0] + (q[0] - p[0]) * s, p[1] + (q[1] - p[1]) * s], e1 = mid(A[1], A[2], .5), e0 = mid(A[3], A[0], .5), sh = Math.min(.4, d(A[1], A[2]) / 2 / Math.max(.1, d(A[0], A[1]))), r1 = mid(e1, e0, sh), r0 = mid(e0, e1, sh), c3 = [cx, cz];
    const face = pts => { const e = pts[1], w = pts[0], ux = e[0] - w[0], uz = e[1] - w[1], ul = Math.hypot(ux, uz) || 1; let ax = uz / ul, az = -ux / ul; if ((w[0] - c3[0]) * ax + (w[1] - c3[1]) * az < 0) { ax = -ax; az = -az; } const vs = pts.map(p => t.v(p[0], p[2] ? h : H, p[1], ax * .6, .8, az * .6, rc)); for (let k = 1; k < vs.length - 1; k++) t.g[0].push(vs[0], vs[k], vs[k + 1]); };
    face([A[0], A[1], [...r1, 1], [...r0, 1]]); face([A[2], A[3], [...r0, 1], [...r1, 1]]); face([A[1], A[2], [...r1, 1]]); face([A[3], A[0], [...r0, 1]]);
  } else { const pts = rings.map(l => { const o = []; for (let k = 0; k < l.length / 2; k++) o.push(new Vector2(l[k * 2], l[k * 2 + 1])); return o; }); let fs2 = []; try { fs2 = ShapeUtils.triangulateShape(pts[0], pts.slice(1)); } catch { } const ids = pts.flat().map(p => t.v(p.x, H, p.y, 0, 1, 0, rc)); for (const tri of fs2) t.g[0].push(...tri.map(k => ids[k])); }
}

// ---- things on the pavement, and streets for the traffic
const KIND = { tree: 0, lamp: 1, bench: 2, phone: 3, post: 4, busstop: 5, bin: 6, belisha: 7, bollard: 8, signal: 9 }, kinds = S.head.kinds, pts = S.get('pts');
for (let i = 0; i < pts.length; i += 6) { const k = KIND[kinds[pts[i]]]; if (k === undefined) continue; const [x, z, raw] = pts.subarray(i + 1, i + 4), t = at(x, z); if (t) t.props.push([k, x - t.i * T - T / 2, z - t.j * T - T / 2, (raw % 6.2832 + 6.2832) % 6.2832, hash(i, 4)]); }
let E = S.get('edges'), EL = S.lines('edge'); for (let e = 0; e < EL.n; e++) { const [a, b, , rank, one, w] = E.subarray(e * 8, e * 8 + 6); if (rank > 5) continue; const l = EL.of(e), k = Math.floor(l.length / 4) * 2, t = at(l[k], l[k + 1]); if (t) t.edges.push({ a: corner(a), b: corner(b), one, w: w / 10, l }); }

});

// ---- write
fs.mkdirSync(OUT, { recursive: true }); for (const q of fs.readdirSync(OUT)) if (q.endsWith('.pdt')) fs.unlinkSync(path.join(OUT, q));
let raw = 0, zip = 0, most = 0, nv = 0; const index = [];
for (const t of tiles.values()) {
  const n = t.p.length / 3, ni = t.g.reduce((s, g) => s + g.length, 0), ne = t.edges.reduce((s, e) => s + 16 + e.l.length * 4, 0), b = Buffer.alloc(48 + n * 16 + ni * 4 + t.seg.length * 2 + t.props.length * 7 + ne); let o = 0; const c16 = v => { b.writeInt16LE(Math.max(-32767, Math.min(32767, Math.round(v))), o); o += 2; };
  b.write('PDT1', 0); o = 4; for (const v of [n, ...t.g.map(g => g.length), t.seg.length / 4, t.props.length, t.edges.length, 0, 0]) { b.writeUInt32LE(v, o); o += 4; }
  for (let i = 0; i < n; i++) { for (let k = 0; k < 3; k++) c16(t.p[i * 3 + k] * 100); for (let k = 0; k < 3; k++) b.writeInt8(Math.round(t.n[i * 3 + k] * 127), o++); for (let k = 0; k < 3; k++) b.writeUInt8(t.c[i * 3 + k], o++); c16(t.uv[i * 2]); c16(t.uv[i * 2 + 1]); }
  for (const g of t.g) for (const v of g) { b.writeUInt32LE(v, o); o += 4; }
  for (let i = 0; i < t.seg.length; i++) c16((t.seg[i] - (i % 2 ? t.j : t.i) * T - T / 2) * 100);
  for (const [k, x, z, yaw, r] of t.props) { b.writeUInt8(k, o++); c16(x * 100); c16(z * 100); b.writeUInt8(Math.floor(yaw / 6.2832 * 255), o++); b.writeUInt8(Math.floor(r * 255), o++); }
  for (const e of t.edges) { b.writeInt32LE(e.a, o); b.writeInt32LE(e.b, o + 4); b.writeUInt16LE(e.one, o + 8); b.writeUInt16LE(e.l.length / 2, o + 10); b.writeFloatLE(e.w, o + 12); o += 16; for (const v of e.l) { b.writeFloatLE(v, o); o += 4; } }
  if (o !== b.length) throw new Error('length ' + o + ' ' + b.length); const z = zlib.deflateRawSync(b, { level: 9 }), head = Buffer.alloc(4); head.writeUInt32LE(b.length); fs.writeFileSync(`${OUT}/t_${t.i}_${t.j}.pdt`, Buffer.concat([head, z])); raw += b.length; zip += z.length; most = Math.max(most, n); nv += n; index.push([t.i, t.j]);
}
fs.writeFileSync(`${OUT}/tiles.json`, JSON.stringify(index)); console.log(`${index.length} tiles, ${nv} vertices (most in one: ${most}), ${hips} pitched roofs, ${(raw / 1e6).toFixed(1)} MB raw, ${(zip / 1e6).toFixed(1)} MB packed`);
