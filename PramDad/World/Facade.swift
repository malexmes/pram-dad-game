import SceneKit
import UIKit

/// The fronts of London, worked out for every point on the screen: windows set back into the brick, rooms behind the glass, curtains,
/// railings, window boxes and shop windows. It is all sums and no pictures, so it costs next to no memory.
/// The words in `sums` are plain enough to be run by the preview on a computer as well (tools/look).
enum Facade {
    static let sums = """
        float unused2(float x) { return x; }

        struct Front
        {
            float3 c;
            float3 n;
            float3 glow;
            float rough;
            float metal;
        };

        float hash2(float2 p) {
            float3 q = fract(float3(p.x, p.y, p.x) * 0.1031);
            q += dot(q, q.yzx + 33.33);
            return fract((q.x + q.y) * q.z);
        }
        float soft2(float2 p) {
            float2 i = floor(p);
            float2 f = fract(p);
            f = f * f * (3.0 - 2.0 * f);
            return mix(mix(hash2(i), hash2(i + float2(1.0, 0.0)), f.x),
                mix(hash2(i + float2(0.0, 1.0)), hash2(i + float2(1.0, 1.0)), f.x), f.y);
        }
        float inside(float2 p, float2 a, float2 b) {
            float2 k = step(a, p) * step(p, b);
            return k.x * k.y;
        }
        // brick by brick: a colour, a mortar line and a slope for the light to catch. `far` melts it away before it can shimmer.
        float4 bricks(float2 m, float far) {
            float row = floor(m.y / 0.075);
            float2 q = float2(m.x / 0.225 + 0.5 * fract(row * 0.5) * 2.0, m.y / 0.075);
            float2 f = fract(q);
            float one = hash2(float2(floor(q.x), row));
            float2 e = min(f, 1.0 - f) * float2(0.225, 0.075);
            float line = 1.0 - smoothstep(0.003, 0.010, min(e.x, e.y));
            float keep = 1.0 - far;
            float shade = mix(1.0, 0.72 + 0.50 * one, keep);
            float2 tip = float2(f.x < 0.5 ? -1.0 : 1.0, f.y < 0.5 ? -1.0 : 1.0) * step(e, float2(0.012, 0.012));
            return float4(shade, line * keep, tip.x * keep, tip.y * keep);
        }
        // what is seen through a pane: a room with a back wall, a ceiling, a lamp and something against the wall
        float3 room(float2 p, float3 d, float2 size, float deep, float2 id, float lit, float shop) {
            float a = hash2(id + 3.7);
            float b = hash2(id + 9.1);
            float3 wall = mix(float3(0.42, 0.36, 0.28), float3(0.30, 0.37, 0.38), a);
            wall = mix(wall, float3(0.50, 0.28, 0.22), step(0.8, b));
            float tx = (d.x > 0.0 ? size.x - p.x : -p.x) / (abs(d.x) < 0.001 ? 0.001 : d.x);
            float ty = (d.y > 0.0 ? size.y - p.y : -p.y) / (abs(d.y) < 0.001 ? 0.001 : d.y);
            float tz = deep / max(d.z, 0.001);
            float t = min(min(abs(tx), abs(ty)), tz);
            float3 h = float3(p, 0.0) + d * t;
            float3 c = wall;
            if (t == tz) {
                float2 s = h.xy / size;
                float frame = inside(s, float2(0.18 + 0.3 * a, 0.22), float2(0.46 + 0.3 * a, 0.50));
                c = mix(c, mix(float3(0.62, 0.50, 0.28), float3(0.22, 0.36, 0.44), b), frame);
                float shelf = step(0.56, s.y) * step(0.45, a + shop);
                float2 k = floor(h.xy / float2(0.13, 0.42));
                float book = hash2(k + id * 7.0);
                c = mix(c, float3(0.20 + 0.45 * book, 0.18 + 0.30 * hash2(k + 4.0), 0.16 + 0.25 * hash2(k + 8.0)), shelf * 0.8);
                c *= 0.8 + 0.2 * step(0.06, fract(h.y / 0.42) * shelf + 1.0 - shelf);
            } else if (t == abs(ty)) {
                c = d.y > 0.0 ? float3(0.24, 0.16, 0.10) : float3(0.62, 0.60, 0.55);
            } else { c = wall * 0.75; }
            float3 lamp = float3(size.x * (0.3 + 0.4 * b), size.y * 0.30, deep * 0.55);
            float near = 1.0 / (0.55 + dot(h - lamp, h - lamp) * 0.55);
            float day = exp(-h.z * 0.75);
            float3 warm = float3(1.0, 0.70, 0.38);
            return c * (day * 0.55 + 0.05) + c * warm * near * lit;
        }
        // m: metres along and down the wall. id: which bay, which floor. r: the look, along, down and into the wall. near: 1 close by, 0 far.
        Front homes(float2 f, float2 id, float2 m, float3 r, float3 tint, float up, float evening, float near, float grit) {
            Front o;
            float red = smoothstep(1.25, 1.65, tint.r / max(tint.b, 0.02));
            tint = mix(tint, float3(dot(tint, float3(0.4, 0.4, 0.2))) * float3(1.15, 0.98, 0.84), 0.34 * red);
            float pale = 1.0 - red;
            float a = hash2(id + 1.3);
            float b = hash2(id + 17.9);
            float2 p = f * float2(3.0, 3.4);
            float ground = step(-0.5, id.y) * step(up, 3.6);
            float noble = step(-1.5, id.y) * step(id.y, -0.5);
            float2 lo = float2(0.90, 0.78 - 0.22 * noble);
            float2 hi = float2(2.10, 2.74);
            float4 k = bricks(m, 1.0 - near);
            float3 mortar = mix(tint, float3(0.60, 0.56, 0.49), 0.55);
            float blotch = soft2(m * float2(0.55, 0.35)) * 0.6 + grit * 0.4;
            float3 brick = mix(tint * k.x, mortar, k.y * 0.75) * (0.80 + 0.34 * blotch);
            float3 stone = mix(float3(0.80, 0.76, 0.66), tint, 0.35 * pale) * (0.86 + 0.20 * grit);
            float3 render = tint * (0.90 + 0.14 * blotch);
            float slot = 1.0 - smoothstep(0.010, 0.030, abs(fract(m.y / 0.42) - 0.5) * 0.42);
            slot = max(slot, (1.0 - smoothstep(0.008, 0.024, abs(fract(m.x / 0.9 + 0.5 * step(0.5, fract(m.y / 0.84))) - 0.5)
                * 0.9)));
            render *= 1.0 - 0.34 * slot * ground * near;
            o.c = mix(render, brick, red);
            o.n = float3(k.z * 0.30 * red, k.w * 0.30 * red, 1.0);
            o.rough = 0.90;
            o.metal = 0.0;
            o.glow = float3(0.0, 0.0, 0.0);
            // soot and rain, under every sill and up from the pavement
            float run = soft2(float2(m.x * 7.0, m.y * 0.6));
            float under = inside(p, float2(lo.x - 0.1, hi.y), float2(hi.x + 0.1, 3.4));
            o.c *= 1.0 - under * 0.28 * run;
            o.c *= mix(0.66, 1.0, smoothstep(0.0, 1.1 + 0.5 * run, up));
            // a band of stone at every floor, with its own small shadow
            float band = step(3.26, p.y);
            o.c = mix(o.c, stone, band);
            o.c *= 1.0 - 0.45 * (1.0 - smoothstep(0.0, 0.16, p.y)) * (1.0 - band);
            o.n.y += band * (p.y > 3.34 ? 0.5 : -0.5);
            // the stone round the window
            float2 wide = float2(mix(0.16, 0.06, red), 0.26);
            float edge = inside(p, lo - wide, float2(hi.x + wide.x, hi.y));
            float arch = abs(p.x - 1.5) / 0.6;
            float fan = step(0.5, red) * step(p.y, lo.y) * step(lo.y - 0.26, p.y);
            o.c = mix(o.c, mix(stone, tint * float3(1.25, 1.02, 0.92) * (0.8 + 0.3 * hash2(float2(floor(arch * 8.0
                * sign(p.x - 1.5)), 5.0))), fan * 0.7),
                edge);
            o.n.xy = mix(o.n.xy, float2(0.0, 0.0), edge);
            float key = inside(p, float2(1.40, lo.y - 0.34), float2(1.60, lo.y));
            o.c = mix(o.c, stone * 1.06, key * pale);
            float sill = inside(p, float2(lo.x - 0.14, hi.y), float2(hi.x + 0.14, hi.y + 0.11));
            o.c = mix(o.c, stone * 1.12, sill);
            o.c *= 1.0 - 0.50 * inside(p, float2(lo.x - 0.14, hi.y + 0.11), float2(hi.x + 0.14, hi.y + 0.30))
                * (1.0 - (p.y - hi.y - 0.11) / 0.19);
            // into the wall
            if (inside(p, lo, hi) > 0.5) {
                float deep = 0.19;
                float2 q = p + r.xy / max(r.z, 0.06) * deep;
                if (inside(q, lo, hi) < 0.5) {
                    float top = step(q.y, lo.y);
                    float foot = step(hi.y, q.y);
                    o.c = mix(mix(stone, o.c, 0.3) * 0.62, stone * 0.22, top);
                    o.c = mix(o.c, stone * 0.95, foot);
                    o.n = float3(q.x < lo.x ? 0.9 : q.x > hi.x ? -0.9 : 0.0, top > 0.5 ? 0.9 : foot > 0.5 ? -0.9 : 0.0, 0.45);
                } else {
                    float2 w = hi - lo;
                    float2 s = (q - lo);
                    float2 edge2 = min(s, w - s);
                    float rail = abs(s.y - w.y * 0.5);
                    float bar = min(abs(s.x - w.x / 3.0), abs(s.x - w.x * 2.0 / 3.0));
                    float cross2 = min(abs(s.y - w.y * 0.25), abs(s.y - w.y * 0.75));
                    float solid = max(step(min(edge2.x, edge2.y), 0.065), step(rail, 0.030));
                    solid = max(solid, max(step(bar, 0.013), step(cross2, 0.013)) * smoothstep(0.1, 0.5, near));
                    float shade = smoothstep(0.0, 0.42, s.y) * (0.72 + 0.28 * smoothstep(0.0, 0.2, edge2.x));
                    if (solid > 0.5) {
                        o.c = mix(float3(0.86, 0.85, 0.80), float3(0.10, 0.13, 0.13), step(0.86,
                            hash2(float2(floor(id.x / 3.0), 2.0)))) * (0.45 + 0.55 * shade);
                        o.n = float3(0.0, 0.0, 1.0);
                        o.rough = 0.5;
                    } else {
                        float lit = step(1.0 - mix(0.10, 0.62, evening), b) * mix(0.9, 1.5, evening);
                        float3 in2 = float3(0.085, 0.078, 0.066) + float3(0.50, 0.34, 0.17) * lit * (0.6 + 0.4 * b);
                        if (near > 0.01) { in2 = mix(in2, room(q + float2(0.0, -0.2), r, float2(3.0, 2.9), 3.4, id, lit, 0.0),
                            near); }
                        // curtains one side or both, or a blind somebody has pulled halfway
                        float drape = mix(0.10, 0.34, hash2(id + 41.0)) * step(0.30, a);
                        float fold = 0.74 + 0.26 * sin(s.x * 62.0 + 3.0 * sin(s.y * 2.0));
                        float cloth = step(min(s.x, w.x - s.x), w.x * drape);
                        float3 dye = mix(float3(0.62, 0.56, 0.46), float3(0.44, 0.24, 0.20), step(0.72, hash2(id + 23.0)));
                        dye = mix(dye, float3(0.26, 0.36, 0.40), step(0.86, hash2(id + 29.0)));
                        in2 = mix(in2, dye * fold * (0.40 + 0.45 * lit * float3(1.0, 0.8, 0.55)), cloth);
                        float blind = step(0.72, hash2(id + 51.0)) * step(s.y, w.y * (0.25 + 0.5 * hash2(id + 53.0)));
                        in2 = mix(in2, float3(0.66, 0.63, 0.55) * (0.44 + 0.5 * lit * float3(1.0, 0.8, 0.55)), blind);
                        o.c = in2 * 0.55 * (0.5 + 0.5 * shade);
                        o.glow = in2 * (0.16 + 0.62 * min(lit, 1.6));
                        float wob = soft2(m * 1.3) - 0.5;
                        o.n = float3(wob * 0.05, (soft2(m * 1.1 + 9.0) - 0.5) * 0.05, 1.0);
                        o.rough = 0.07;
                        o.metal = 0.30;
                    }
                }
            }
            // black railings on the grand floor, and flowers where somebody cares
            float iron = noble * pale * step(0.25, hash2(float2(floor(id.x / 4.0), 7.0)));
            if (iron > 0.5 && p.y > hi.y - 0.92 && p.y < hi.y + 0.02) {
                float2 g = p + r.xy / max(r.z, 0.06) * -0.10;
                float pole = step(abs(fract(g.x / 0.13) - 0.5) * 0.13, 0.011);
                float top = step(abs(p.y - (hi.y - 0.90)), 0.022) + step(abs(p.y - (hi.y - 0.03)), 0.022);
                float on = clamp(pole * smoothstep(0.15, 0.6, near) + top, 0.0, 1.0) * inside(p, float2(lo.x - 0.16, 0.0),
                    float2(hi.x + 0.16, 3.4));
                o.c = mix(o.c, float3(0.022, 0.024, 0.028), on);
                o.glow *= 1.0 - on;
                o.rough = mix(o.rough, 0.45, on);
                o.metal = mix(o.metal, 0.0, on);
            }
            float care = step(0.80, hash2(id + 61.0)) * (1.0 - iron);
            if (care > 0.5) {
                float leafy = 0.13 + 0.16 * soft2(float2(m.x * 9.0, id.y * 3.0));
                float box = inside(p, float2(lo.x - 0.02, hi.y - 0.14), float2(hi.x + 0.02, hi.y + 0.05));
                float bush = inside(p, float2(lo.x - 0.04, hi.y - 0.14 - leafy), float2(hi.x + 0.04, hi.y - 0.06 + leafy * 0.7));
                float2 dots = floor(m / 0.045);
                float h = hash2(dots + 3.0);
                float3 bloom = mix(float3(0.72, 0.10, 0.12), float3(0.86, 0.42, 0.58), step(0.5, hash2(id + 71.0)));
                bloom = mix(bloom, float3(0.88, 0.84, 0.76), step(0.8, hash2(id + 73.0)));
                float3 leaf = mix(float3(0.035, 0.085, 0.022), float3(0.10, 0.20, 0.05), h);
                o.c = mix(o.c, float3(0.10, 0.12, 0.11), box);
                float petal = step(length(fract(m / 0.045) - 0.5), 0.46) * step(0.66, h);
                o.c = mix(o.c, mix(leaf, bloom, petal), bush);
                float any = max(box, bush);
                o.glow *= 1.0 - any;
                o.rough = mix(o.rough, 0.9, any);
                o.metal = mix(o.metal, 0.0, any);
                o.n = mix(o.n, float3(h - 0.5, h - 0.7, 1.0), bush);
            }
            // a front door for some of the houses, painted, with a fanlight over it and a step
            float doors = step(-0.5, id.y) * step(abs(up - 3.4 + p.y), 0.75) * step(0.62, hash2(id + 83.0));
            if (doors > 0.5 && inside(p, float2(0.66, 0.20), float2(2.34, 3.40)) > 0.5) {
                float d = abs(p.x - 1.5);
                o.metal = 0.0;
                o.rough = 0.8;
                o.glow = float3(0.0, 0.0, 0.0);
                o.n = float3(0.0, 0.0, 1.0);
                float3 trim = mix(stone, float3(0.84, 0.82, 0.76), 0.6);
                o.c = trim * (1.0 - 0.18 * step(0.62, d) * step(d, 0.66));
                o.c *= 1.0 - 0.45 * inside(float2(p.y, 0.5), float2(0.42, 0.0), float2(0.50, 1.0));
                if (d < 0.56 && p.y > 0.56) {
                    float2 q = p + r.xy / max(r.z, 0.06) * 0.24;
                    float e = abs(q.x - 1.5);
                    o.c = trim * (q.y < 0.56 ? 0.25 : 0.6);
                    if (e < 0.56 && q.y > 0.56) {
                        float c5 = hash2(id + 87.0) * 5.0;
                        float3 dye = c5 < 1.0 ? float3(0.030, 0.105, 0.085) : c5 < 2.0 ? float3(0.230, 0.028, 0.030) :
                            c5 < 3.0 ? float3(0.030, 0.075, 0.180) : c5 < 4.0 ? float3(0.480, 0.250, 0.030) : float3(0.022,
                                0.024, 0.030);
                        float arc = length(float2(q.x - 1.5, q.y - 1.12));
                        if (q.y < 1.06) {
                            float ribs = step(abs(fract(atan((q.x - 1.5) / max(1.14 - q.y, 0.01)) * 1.6 + 0.5) - 0.5), 0.045);
                            float glass = step(arc, 0.49) * step(0.13, arc) * (1.0 - ribs);
                            float lamp = mix(0.10, 0.85, max(evening, step(0.7, b) * 0.6));
                            o.c = mix(trim * 0.8, float3(0.16, 0.13, 0.09), glass);
                            o.glow = float3(1.0, 0.72, 0.40) * lamp * glass;
                            o.rough = mix(0.8, 0.1, glass);
                        } else if (q.y > 3.24) { o.c = stone * 0.8; } else {
                            float2 g = float2(e - 0.25, fract((q.y - 1.14) / 0.70) - 0.5);
                            float2 h = float2(0.155, 0.37) - abs(g);
                            float rim = (1.0 - smoothstep(0.0, 0.03, abs(min(h.x, h.y * 0.7)))) * near;
                            o.c = dye * (1.0 - 0.45 * rim) * (0.95 + 0.05 * grit);
                            o.c *= 0.55 + 0.45 * smoothstep(1.06, 1.5, q.y);
                            o.rough = 0.22;
                            float brass = step(length(float2(q.x - 1.95, q.y - 2.22)), 0.035) + inside(q, float2(1.38, 2.10),
                                float2(1.62, 2.16))
                                + step(abs(length(float2(q.x - 1.5, q.y - 1.72)) - 0.05), 0.014);
                            o.c = mix(o.c, float3(0.62, 0.43, 0.15), clamp(brass, 0.0, 1.0));
                            o.metal = clamp(brass, 0.0, 1.0) * 0.8;
                        }
                    }
                }
                o.c *= mix(0.72, 1.0, smoothstep(0.0, 0.8, up));
            }
            return o;
        }
        // where in the picture of shop signs to look for this shop. Two columns of eight.
        float2 board2(float2 f, float2 id) {
            float2 p = f * float2(4.0, 3.6);
            float k = floor(hash2(id + 12.0) * 15.99);
            float2 s = clamp(float2(1.0 - (p.x - 0.34) / 3.32, (p.y - 0.36) / 0.46), 0.0, 1.0);
            return float2((floor(k / 8.0) + s.x) * 0.5, (k - 8.0 * floor(k / 8.0) + 0.06 + s.y * 0.88) / 8.0);
        }
        // one shop: painted timber, a sign, a lit window with things in it and a door set back
        Front shops(float2 f, float2 id, float2 m, float3 r, float3 tint, float up, float evening, float near, float grit,
            float3 sign) {
            Front o;
            float2 p = f * float2(4.0, 3.6);
            float a = hash2(id + 5.0);
            float flip = step(0.5, hash2(id + 6.0));
            float x = mix(p.x, 4.0 - p.x, flip);
            float3 paint = tint * (0.92 + 0.12 * grit);
            o.c = paint;
            o.n = float3(0.0, 0.0, 1.0);
            o.rough = 0.42;
            o.metal = 0.0;
            o.glow = float3(0.0, 0.0, 0.0);
            // the ledge over the sign, the sign itself, and the posts at each side with a panel in them
            float ledge = step(p.y, 0.20);
            o.c = mix(o.c, mix(tint, float3(0.75, 0.72, 0.64), 0.3) * 1.15, ledge);
            o.n.y += p.y < 0.10 ? -0.5 : p.y < 0.20 ? 0.5 : 0.0;
            o.c *= 1.0 - 0.55 * step(0.20, p.y) * (1.0 - smoothstep(0.20, 0.36, p.y));
            float board = inside(p, float2(0.30, 0.34), float2(3.70, 0.84));
            o.c = mix(o.c, tint * 0.80, board);
            o.c = mix(o.c, float3(0.86, 0.74, 0.44), sign.r * board);
            o.c = mix(o.c, float3(0.72, 0.60, 0.34), board * (1.0 - inside(p, float2(0.33, 0.37), float2(3.67, 0.81))));
            float side = min(p.x, 4.0 - p.x);
            float post = step(side, 0.24);
            float panel = post * step(0.06, side) * step(side, 0.18) * inside(float2(p.y, 0.5), float2(1.05, 0.0), float2(2.85,
                1.0));
            o.c *= 1.0 - 0.22 * panel;
            // below the glass
            float2 glo = float2(0.28, 1.00);
            float2 ghi = float2(2.62, 2.98);
            float2 dlo = float2(2.82, 1.00);
            float2 dhi = float2(3.74, 3.56);
            float2 q0 = float2(x, p.y);
            float riser = inside(q0, float2(0.28, 3.06), float2(2.62, 3.50));
            float2 pan = abs(fract((q0.x - 0.28) / 0.78) - float2(0.5, 0.5));
            o.c *= 1.0 - 0.20 * riser * step(pan.x, 0.42) * inside(float2(0.5, p.y), float2(0.0, 3.14), float2(1.0, 3.42));
            o.c *= mix(0.60, 1.0, smoothstep(0.0, 0.5, up));
            float3 look = float3(mix(r.x, -r.x, flip), r.y, r.z);
            float door = inside(q0, dlo, dhi);
            float pane = inside(q0, glo, ghi);
            if (door + pane > 0.5) {
                float deep = door > 0.5 ? 0.62 : 0.10;
                float2 lo = door > 0.5 ? dlo : glo;
                float2 hi = door > 0.5 ? dhi : ghi;
                float2 q = q0 + look.xy / max(look.z, 0.06) * deep;
                if (inside(q, lo, hi) < 0.5) {
                    o.c = paint * (q.y < lo.y ? 0.25 : 0.55);
                    if (door > 0.5 && q.y > hi.y) {
                        float z = (hi.y - q0.y) * max(look.z, 0.06) / max(look.y, 0.01);
                        float2 tile2 = floor(float2(q0.x + look.x / max(look.z, 0.06) * z, z) / 0.155);
                        o.c = mix(float3(0.50, 0.48, 0.44), float3(0.09, 0.09, 0.10), step(0.5, fract((tile2.x + tile2.y)
                            * 0.5) * 2.0));
                        o.c *= 1.0 - z * 0.8;
                    }
                    o.n = float3(0.0, 0.0, 1.0);
                } else {
                    float2 s = q - lo;
                    float2 w = hi - lo;
                    float2 e = min(s, w - s);
                    float solid = step(min(e.x, e.y), 0.055);
                    if (door > 0.5) { solid = max(solid, step(w.y - 0.95, s.y)); solid = max(solid, step(abs(s.y - 0.42), 0.035)); }
                    else { solid = max(solid, step(abs(s.y - 0.46), 0.022)); solid = max(solid, step(abs(fract(s.x / w.x
                        * 3.0 + 0.5) - 0.5) * w.x / 3.0, 0.020)); }
                    if (solid > 0.5) {
                        o.c = paint * 1.05;
                        o.rough = 0.4;
                    } else {
                        float lit = mix(0.95, 1.5, evening) * step(0.10, a);
                        float3 in2 = float3(0.30, 0.22, 0.14) * lit;
                        if (near > 0.01) { in2 = mix(in2, room(q, look, float2(4.0, 3.4), 3.8, id + 90.0, lit, 1.0), near); }
                        // things for sale, on two steps close behind the glass
                        float2 g = q + look.xy / max(look.z, 0.10) * 0.30;
                        float stepy = g.y > 2.42 ? 2.98 : 2.42;
                        float2 cell = float2(floor(g.x / 0.27), stepy);
                        float tall = 0.16 + 0.26 * hash2(cell + id);
                        float fat = 0.07 + 0.05 * hash2(cell + id + 2.0);
                        float cx = (cell.x + 0.5) * 0.27;
                        float h = (stepy - g.y) / tall;
                        float round2 = fat * sqrt(clamp(1.0 - pow(abs(h * 2.0 - 1.0), 2.0 + 6.0 * hash2(cell + 8.0)), 0.0, 1.0));
                        float thing = step(abs(g.x - cx), round2) * step(0.0, h) * step(h, 1.0) * (1.0 - door);
                        float hue = hash2(cell + id + 4.0);
                        float3 dye = 0.5 + 0.45 * cos(6.2832 * (hue + float3(0.02, 0.28, 0.52)));
                        dye = mix(dye, float3(0.70, 0.48, 0.24), 0.45);
                        float plank = step(abs(g.y - 2.435), 0.018) * (1.0 - door);
                        in2 = mix(in2, dye * (0.25 + 0.42 * lit * float3(1.0, 0.84, 0.62)) * (1.0 - 0.5
                            * abs(g.x - cx) / max(round2, 0.01)), thing);
                        in2 = mix(in2, float3(0.34, 0.22, 0.12) * (0.3 + 0.4 * lit), plank);
                        o.c = in2 * 0.5;
                        o.glow = in2 * (0.20 + 0.50 * min(lit, 1.8));
                        o.rough = 0.05;
                        o.metal = 0.16;
                        o.n = float3((soft2(m * 0.9) - 0.5) * 0.03, 0.0, 1.0);
                    }
                }
            }
            return o;
        }
        // offices: a deep grid, blinds at different heights and lights left on
        Front offices(float2 f, float2 id, float2 m, float3 r, float3 tint, float up, float evening, float near, float grit) {
            Front o;
            float2 p = float2(fract(f.x * 2.0) * 1.5, f.y * 3.4);
            float2 cell = float2(floor(f.x * 2.0) + id.x * 2.0, id.y);
            float2 lo = float2(0.07, 0.10);
            float2 hi = float2(1.43, 2.86);
            float2 q = p + r.xy / max(r.z, 0.06) * 0.12;
            o.n = float3(0.0, 0.0, 1.0);
            o.glow = float3(0.0, 0.0, 0.0);
            o.c = mix(float3(0.34, 0.36, 0.38), tint, 0.25) * (0.9 + 0.2 * grit);
            o.rough = 0.38;
            o.metal = 0.5;
            o.n.x = p.x < 0.035 ? -0.4 : p.x > 1.465 ? 0.4 : 0.0;
            if (inside(p, lo, hi) > 0.5) {
                if (inside(q, lo, hi) < 0.5) { o.c *= 0.35; }
                else {
                    float lit = step(1.0 - mix(0.16, 0.66, evening), hash2(float2(floor(cell.x / 2.0), cell.y) + 2.0))
                        * mix(0.7, 1.4, evening);
                    float3 in2 = float3(0.07, 0.075, 0.08) + float3(0.36, 0.33, 0.28) * lit;
                    if (near > 0.01) { in2 = mix(in2, room(p, r, float2(3.0, 2.9), 5.0, float2(floor(cell.x / 2.0), cell.y),
                        lit, 0.0), near); }
                    in2 = mix(in2, in2.ggg * float3(0.95, 1.0, 1.05), 0.5);
                    float blind = step(q.y, 0.10 + 2.3 * hash2(cell + 5.0) * step(0.45, hash2(cell + 7.0)));
                    in2 = mix(in2, float3(0.52, 0.54, 0.54) * (0.34 + 0.3 * lit) * (0.85 + 0.15 * step(0.3,
                        fract(q.y / 0.07))), blind);
                    o.c = in2 * 0.45 + tint * 0.03;
                    o.glow = in2 * (0.12 + 0.55 * min(lit, 1.5));
                    o.n = float3((hash2(cell) - 0.5) * 0.035, (hash2(cell + 1.0) - 0.5) * 0.035, 1.0);
                    o.rough = 0.05;
                    o.metal = 0.45;
                }
            }
            return o;
        }
        """
}
