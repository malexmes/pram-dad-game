/// What Dad walks on, and what is over his head: paving stones one by one, tarmac with its patches, lawns with daisies, slates and lead.
enum Paving {
    static let sums = """
        // a leaf or two that nobody has swept up
        float4 fallen(float2 m, float often) {
            float2 i = floor(m / 0.42);
            float h = hash2(i + 31.0);
            float2 c = (i + 0.25 + 0.5 * float2(hash2(i + 32.0), hash2(i + 33.0))) * 0.42;
            float turn = 6.2832 * hash2(i + 34.0);
            float2 d = m - c;
            d = float2(d.x * cos(turn) - d.y * sin(turn), d.x * sin(turn) + d.y * cos(turn));
            float size = 0.040 + 0.034 * hash2(i + 35.0);
            float t = clamp(d.x / size * 0.5 + 0.5, 0.0, 1.0);
            float side = size * 0.62 * sqrt(t) * (1.0 - t * t) * (0.85 + 0.15 * cos(t * 26.0));
            float on = step(h, often) * step(abs(d.y), side);
            float3 c2 = mix(float3(0.34, 0.15, 0.030), float3(0.40, 0.25, 0.045), hash2(i + 36.0));
            c2 *= 0.62 + 0.45 * smoothstep(0.0, 0.004, abs(d.y));
            return float4(c2, on);
        }
        // m: metres across the ground. grain: a fine picture of stone or tar, 1 on average. wet: 0 dry, 1 raining. water: 1 where it has pooled.
        Front stones(float2 m, float grain, float near, float wet, float3 tint) {
            Front o;
            float row = floor(m.y / 0.62);
            float wide = 0.72 + 0.34 * hash2(float2(row, 3.0));
            float2 q = float2(m.x / wide + hash2(float2(row, 9.0)), m.y / 0.62);
            float2 id = float2(floor(q.x), row);
            float2 f = fract(q);
            float2 e = min(f, 1.0 - f) * float2(wide, 0.62);
            float gap = min(e.x, e.y);
            float a = hash2(id);
            float b = hash2(id + 5.0);
            float3 c = mix(float3(0.300, 0.272, 0.226), float3(0.256, 0.250, 0.236), b);
            c = mix(c, float3(0.330, 0.270, 0.190), step(0.84, hash2(id + 8.0)) * 0.7);
            c *= 1.00 + 0.40 * a;
            float cloud = soft2(m * 0.28) * 0.6 + soft2(m * 1.9 + 7.0) * 0.4;
            c *= 0.84 + 0.30 * cloud;
            c *= mix(1.0, grain, 0.55);
            c *= mix(float3(1.0, 1.0, 1.0), tint / max(max(tint.r, tint.g), 0.05), 0.35);
            float joint = 1.0 - smoothstep(0.004, 0.012, gap);
            float moss = smoothstep(0.55, 0.8, soft2(m * 0.7 + 20.0));
            c = mix(c, mix(float3(0.060, 0.055, 0.045), float3(0.055, 0.075, 0.025), moss), joint * (0.35 + 0.5 * near));
            c *= 1.0 - 0.16 * (1.0 - smoothstep(0.0, 0.06, gap)) * near;
            // chewing gum, as in life
            float2 g = floor(m / 0.7);
            float2 spot = (g + 0.2 + 0.6 * float2(hash2(g + 2.0), hash2(g + 4.0))) * 0.7;
            c *= 1.0 - 0.30 * step(length(m - spot), 0.018) * step(0.55, hash2(g + 6.0)) * near;
            float2 tip = float2(f.x < 0.5 ? -1.0 : 1.0, f.y < 0.5 ? -1.0 : 1.0) * (1.0 - smoothstep(float2(0.0, 0.0),
                float2(0.014, 0.014), e));
            float2 lean = float2(hash2(id + 11.0) - 0.5, hash2(id + 12.0) - 0.5) * 0.035;
            o.c = c;
            o.n = float3(tip * 0.35 * near + lean + (grain - 1.0) * 0.10 * near, 1.0);
            o.rough = 0.80 - 0.12 * a;
            o.metal = 0.0;
            o.glow = float3(0.0, 0.0, 0.0);
            float4 l = fallen(m, 0.055);
            o.c = mix(o.c, l.rgb, l.a * near);
            return o;
        }
        Front tarmac(float2 m, float grain, float near, float3 tint) {
            Front o;
            float big = soft2(m * 0.16) * 0.55 + soft2(m * 0.9 + 3.0) * 0.45;
            float3 c = float3(0.078, 0.079, 0.083) * (0.78 + 0.44 * big) * mix(1.0, grain, 0.9);
            // squares where somebody dug it up and put it back
            float2 i = floor(m / float2(7.0, 11.0));
            float2 p = m - (i + 0.2 + 0.4 * float2(hash2(i + 1.0), hash2(i + 2.0))) * float2(7.0, 11.0);
            float2 w = float2(0.9 + 1.2 * hash2(i + 3.0), 1.2 + 3.0 * hash2(i + 4.0));
            float there = step(0.45, hash2(i + 5.0));
            float2 e = w - abs(p);
            float in2 = step(0.0, min(e.x, e.y)) * there;
            float seam = (1.0 - smoothstep(0.0, 0.035, abs(min(e.x, e.y)))) * there * step(-0.05, min(e.x, e.y));
            c = mix(c, c * 0.68, in2);
            c = mix(c, float3(0.022, 0.022, 0.024), seam * 0.75);
            float drip = smoothstep(0.72, 0.9, soft2(m * 0.55 + 40.0)) * soft2(m * 3.0);
            c *= 1.0 - 0.35 * drip;
            float4 l = fallen(m, 0.02);
            o.c = mix(c, l.rgb * 0.8, l.a * near);
            o.n = float3((grain - 1.0) * 0.22 * near, (fract(grain * 7.0) - 0.5) * 0.10 * near, 1.0);
            o.rough = 0.84 - 0.25 * drip;
            o.metal = 0.0;
            o.glow = float3(0.0, 0.0, 0.0);
            return o;
        }
        Front lawn(float2 m, float3 blades, float near) {
            Front o;
            float big = soft2(m * 0.12) * 0.5 + soft2(m * 0.6 + 2.0) * 0.5;
            float stripe = 0.5 + 0.5 * sin((m.x * 0.8 + m.y * 0.6) * 3.1416 / 2.4);
            stripe = smoothstep(0.35, 0.65, stripe);
            float3 c = mix(float3(0.090, 0.150, 0.030), float3(0.145, 0.190, 0.048), big) * (0.92 + 0.14 * stripe);
            c = mix(c, float3(0.210, 0.190, 0.080), smoothstep(0.66, 0.92, soft2(m * 0.33 + 50.0)) * 0.55);
            c *= clamp(blades, 0.25, 2.4);
            float2 i = floor(m / 0.30);
            float2 s = (i + 0.2 + 0.6 * float2(hash2(i + 1.0), hash2(i + 2.0))) * 0.30;
            float blotch = smoothstep(0.50, 0.68, soft2(m * 0.22 + 11.0));
            float d = length(m - s);
            float daisy = step(hash2(i + 3.0), 0.42 * blotch) * near;
            c = mix(c, float3(0.80, 0.80, 0.76), daisy * step(d, 0.021));
            c = mix(c, float3(0.80, 0.52, 0.06), daisy * step(d, 0.008));
            float4 l = fallen(m, 0.05);
            o.c = mix(c, l.rgb, l.a * near);
            o.n = float3((blades.g - 1.0) * 0.22 * near, (blades.r - 1.0) * 0.22 * near, 1.0);
            o.rough = 0.92;
            o.metal = 0.0;
            o.glow = float3(0.0, 0.0, 0.0);
            return o;
        }
        // rain: everything darker and shinier, and puddles that show the sky
        Front rained(Front o, float2 m, float wet) {
            float pool = smoothstep(0.56, 0.66, soft2(m * 0.36 + 5.0) * 0.75 + soft2(m * 1.7) * 0.25) * wet;
            o.c *= 1.0 - 0.38 * wet - 0.25 * pool;
            o.rough = mix(mix(o.rough, 0.42, wet), 0.04, pool);
            o.n.xy *= 1.0 - pool;
            return o;
        }
        // slates on a slope, lead and gravel on a flat roof
        Front roofs(float2 m, float slope, float3 tint, float near) {
            Front o;
            float row = floor(m.y / 0.24);
            float2 f = fract(float2(m.x / 0.30 + 0.5 * fract(row * 0.5) * 2.0, m.y / 0.24));
            float one = hash2(float2(floor(m.x / 0.30 + 0.5 * fract(row * 0.5) * 2.0), row));
            float cut = 1.0 - 0.5 * near * max(1.0 - smoothstep(0.0, 0.10, f.y), 1.0 - smoothstep(0.0, 0.05, min(f.x, 1.0 - f.x)));
            float3 slate = tint * (0.72 + 0.5 * mix(0.5, one, near)) * cut;
            float3 flat2 = tint * (0.70 + 0.5 * soft2(m * 0.5)) * (1.0 - 0.3 * step(abs(fract(m.x / 2.2) - 0.5) * 2.2, 0.05)
                * near);
            o.c = mix(flat2, slate, slope);
            o.n = float3(0.0, slope * (f.y - 0.5) * 0.25 * near, 1.0);
            o.rough = 0.72;
            o.metal = 0.0;
            o.glow = float3(0.0, 0.0, 0.0);
            return o;
        }
        // which way is "along" on a surface that faces N. Down the surface is then cross(N, along).
        float3 along(float3 N) { return abs(N.y) > 0.9 ? float3(1.0, 0.0, 0.0) : normalize(float3(-N.z, 0.0, N.x)); }
        // everything that is not a wall with windows. m: metres along and down. mark: see Trim.Stuff.
        Front street(float3 w, float3 N, float2 m, float3 tint, float2 mark, float near, float wet, float grain, float3 blades) {
            Front o;
            o.c = tint * (0.90 + 0.14 * grain);
            o.n = float3(0.0, 0.0, 1.0);
            o.rough = 0.80;
            o.metal = 0.0;
            o.glow = float3(0.0, 0.0, 0.0);
            float fine = near;
            if (mark.y > 1.5) {
                if (mark.y < 2.5) {
                    float cut = abs(fract(mark.x / 0.92) - 0.5) * 0.92;
                    o.c = tint * (0.70 + 0.34 * grain + 0.16 * hash2(float2(floor(mark.x / 0.92 + 0.5), 3.0)));
                    o.c *= 1.0 - 0.6 * step(cut, 0.010) * fine;
                    o.rough = 0.66;
                } else if (mark.y < 3.5) {
                    float band = step(0.5, fract(mark.x / 0.44));
                    float crease = 0.92 + 0.08 * sin(mark.x * 11.0);
                    o.c = mix(tint * 1.25, float3(0.78, 0.74, 0.64), band) * crease * (0.92 + 0.10 * grain);
                    o.rough = 0.92;
                } else if (mark.y < 4.5) {
                    float4 k = bricks(m, 1.0 - fine);
                    o.c = mix(tint * k.x, float3(0.42, 0.39, 0.34), k.y * 0.6);
                    o.n = float3(k.z, k.w, 3.0);
                } else if (mark.y < 5.5) {
                    o.c = tint * (0.78 + 0.16 * grain + 0.14 * soft2(m * float2(3.0, 0.7)));
                } else if (mark.y < 6.5) {
                    o.c = mix(tint, float3(0.10, 0.10, 0.10), smoothstep(0.62, 0.85, soft2(m * 3.0) * 0.6 + grain * 0.3) * 0.8);
                    o.rough = 0.6;
                } else { o.rough = 0.4; }
            } else if (N.y > 0.85 && w.y < 0.6) {
                if (tint.g > tint.r * 1.1 && tint.g > tint.b * 1.1) { o = lawn(m, blades, near); }
                else if (max(tint.r, tint.g) < 0.27) { o = tarmac(m, grain, near, tint); }
                else if (min(tint.r, tint.b) > 0.75) {
                    o = tarmac(m, grain, near, tint);
                    o.c = mix(float3(0.66, 0.65, 0.62), o.c, smoothstep(0.60, 0.80, soft2(m * 4.0) * 0.55 + grain * 0.35));
                }
                else { o = stones(m, grain, near, wet, tint); }
                o = rained(o, m, wet);
            } else if (N.y > 0.3 && w.y > 2.5) {
                o = roofs(m, N.y > 0.9 ? 0.0 : 1.0, tint, near);
            } else if (abs(N.y) < 0.5 && w.y > 0.3) {
                float red = smoothstep(1.25, 1.65, tint.r / max(tint.b, 0.02));
                float4 k = bricks(m, 1.0 - fine);
                o.c = tint * mix(0.86 + 0.16 * grain, k.x * (1.0 - 0.25 * k.y), red) * (0.84 + 0.28 * soft2(m * 0.5));
                o.n = float3(k.z * 0.3 * red, k.w * 0.3 * red, 1.0);
                o.rough = 0.88;
            }
            return o;
        }
        """
}
