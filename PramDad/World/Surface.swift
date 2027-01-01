import SceneKit
import UIKit

/// Everything the city is made of. Pictures are CC0; windows and shop fronts are drawn here, with no names on them.
enum Surface {
    static func plain(double: Bool = true) -> SCNMaterial {
        let m = SCNMaterial()
        m.lightingModel = .physicallyBased
        m.diffuse.contents = UIColor.white
        m.roughness.contents = NSNumber(value: 0.88)
        m.metalness.contents = NSNumber(value: 0)
        m.isDoubleSided = double
        return m
    }

    static func picture(_ name: String, rough: Double) -> SCNMaterial {
        let m = plain()
        m.diffuse.contents = UIImage(named: name)
        m.roughness.contents = NSNumber(value: rough)
        tile(m.diffuse)
        return m
    }

    private static func tile(_ p: SCNMaterialProperty) {
        p.wrapS = .repeat
        p.wrapT = .repeat
        p.mipFilter = .linear
        p.maxAnisotropy = 4
    }

    /// Leaves, and pictures of trees. `far`: only drawn beyond this distance, where the real tree has stopped.
    static func cutout(_ name: String, far: Float?) -> SCNMaterial {
        let m = picture(name, rough: 0.8)
        let hide = far.map { "if (length(_surface.position) < \($0)) { discard_fragment(); }\n" } ?? ""
        m.shaderModifiers = [.fragment: hide + "if (_surface.diffuse.a < 0.42) { discard_fragment(); }\n_output.color.a = 1.0;"]
        m.transparencyMode = .aOne
        m.blendMode = .replace
        return m
    }

    /// In the order of the groups in a tile: ground and plain things, walls with windows, glass, shops, water, then three kinds of tree.
    static func city() -> [SCNMaterial] {
        let water = Surface.water(UIColor(red: 0.62, green: 0.70, blue: 0.70, alpha: 1))
        return [street(), front(.homes), front(.offices), front(.shops), water]
            + Tree.names.map { cutout($0 + ".png", far: Tree.near) }
    }

    static func water(_ colour: UIColor) -> SCNMaterial {
        let m = plain()
        m.diffuse.contents = colour
        m.roughness.contents = NSNumber(value: 0.06)
        m.shaderModifiers = [.surface: ripples]
        return m
    }

    /// Tells the whole street what the day is like. `evening` lights the lamps, `wet` makes puddles, `rich` is 0 on a phone that needs a rest.
    static func day(_ m: [SCNMaterial], evening: Float, wet: Float, rich: Float) {
        for (k, v) in [("evening", evening), ("wet", wet), ("rich", rich)] {
            for s in m.prefix(4) { s.setValue(NSNumber(value: v), forKey: k) }
        }
    }

    // MARK: the sums in Facade and Paving, for the graphics chip

    /// Passes the map's colours and marks along. An awning folds politely back to its wall as the camera gets near, or it would hide Dad.
    private static let mark = """
        #pragma varyings
        float3 tint;
        float2 mark;
        #pragma body
        out.tint = _geometry.color.rgb;
        out.mark = _geometry.texcoords[0];
        if (_geometry.texcoords[0].y > 3.2 && _geometry.texcoords[0].y < 3.3) {
            float3 eye = (scn_node.modelViewTransform * float4(_geometry.position.xyz, 1.0)).xyz;
            float shut = 1.0 - smoothstep(6.0, 9.0, length(eye));
            _geometry.position.xz -= normalize(_geometry.normal.xz + float2(0.00001, 0.0)) * shut;
        }
        """
    private static let start = """
        #pragma arguments
        float evening;
        float wet;
        float rich;
        texture2d<float> grainMap;
        texture2d<float> otherMap;
        #pragma declaration
        """
    /// Where this point is, which way it faces and how far away it is.
    private static let here = """

        #pragma body
        constexpr sampler tiled(address::repeat, filter::linear, mip_filter::linear, max_anisotropy(4));
        float3 w = (scn_frame.inverseViewTransform * float4(_surface.position, 1.0)).xyz;
        float3 N = normalize((scn_frame.inverseViewTransform * float4(_surface.normal, 0.0)).xyz);
        float3 look = normalize((scn_frame.inverseViewTransform * float4(_surface.position, 0.0)).xyz);
        if (dot(look, N) > 0.0) { N = -N; }  // the map does not say which side of a wall is the front. The side you can see is
        float3 T = along(N);
        float3 B = cross(N, T);
        float2 m = float2(dot(w, T), dot(w, B));
        float near = (1.0 - smoothstep(14.0, 46.0, length(_surface.position))) * rich;
        float grain = grainMap.sample(tiled, m / 3.1).r / 0.115;
        float3 tint = in.tint;
        Front o;

        """
    private static let finish = """

        _surface.diffuse = float4(max(o.c, float3(0.0)), 1.0);
        _surface.emission = float4(o.glow, 1.0);
        _surface.roughness = o.rough;
        _surface.metalness = o.metal;
        _surface.normal = normalize((scn_frame.viewTransform * float4(normalize(T * o.n.x + B * o.n.y + N * o.n.z), 0.0)).xyz);
        """
    private static func summed(_ body: String, other: UIImage?) -> SCNMaterial {
        let m = plain()
        m.shaderModifiers = [.geometry: mark, .surface: start + Facade.sums + Paving.sums + here + body + finish]
        let grain = SCNMaterialProperty(contents: UIImage(named: "road.jpg") ?? UIImage())
        tile(grain)
        m.setValue(grain, forKey: "grainMap")
        let more = SCNMaterialProperty(contents: other ?? UIImage(named: "road.jpg") ?? UIImage())
        tile(more)
        m.setValue(more, forKey: "otherMap")
        day([m], evening: 0, wet: 0, rich: 1)
        return m
    }

    /// The ground, and everything in the street that is not a wall with windows.
    static func street() -> SCNMaterial {
        summed(
            """
            float3 blades = otherMap.sample(tiled, m / 3.1).rgb / float3(0.064, 0.091, 0.030);
            o = street(w, N, m, tint, in.mark, near, wet, grain, blades);
            """, other: UIImage(named: "grass.jpg"))
    }

    /// Old stone with weather on it, for the landmarks. Their colours are in the models.
    static func stonework() -> SCNMaterial {
        summed(
            """
            float2 s = float2(w.x + w.z * 0.7, w.y * 0.8);
            o.c = tint * (0.74 + 0.34 * soft2(s * 0.35) + 0.14 * soft2(s * 2.2)) * mix(1.0, grain, 0.35);
            o.c *= mix(0.72, 1.0, smoothstep(0.0, 2.0, w.y));
            o.n = float3(0.0, 0.0, 1.0);
            o.rough = 0.86;
            o.metal = 0.0;
            o.glow = float3(0.0);
            """, other: nil)
    }

    enum Lay: String { case stones, lawn, brick }
    /// The same ground and brick for the small sets, where the picture belongs to the piece and not to the map. `size` in metres.
    static func laid(_ k: Lay, size: SIMD2<Float>, tint: Int = 0xffffff) -> SCNMaterial {
        let what: String
        switch k {
        case .stones: what = "o = stones(m, grain, near, wet, float3(0.62, 0.57, 0.48));"
        case .lawn: what = "o = lawn(m, otherMap.sample(tiled, m / 3.1).rgb / float3(0.064, 0.091, 0.030), near);"
        case .brick:
            what = """
                float4 k = bricks(m, 1.0 - near);
                o.c = mix(float3(0.34, 0.17, 0.11) * k.x, float3(0.40, 0.37, 0.32), k.y * 0.75) * (0.78 + 0.36 * soft2(m * 0.6));
                o.n = float3(k.z * 0.3, k.w * 0.3, 1.0);
                o.rough = 0.9;
                o.metal = 0.0;
                o.glow = float3(0.0);
                """
        }
        let m = summed(
            """
            m = in.mark * float2(\(size.x), \(size.y));
            grain = grainMap.sample(tiled, m / 3.1).r / 0.115;
            \(what)
            """, other: k == .lawn ? UIImage(named: "grass.jpg") : nil)
        m.multiply.contents = UIColor(tint)
        return m
    }
    /// What used to be a picture is now one of these, or still a picture.
    static func sheet(_ name: String, rough: Double, size: SIMD2<Float>, each: Float, tint: Int = 0xffffff) -> SCNMaterial {
        if let k = ["pave.jpg": Lay.stones, "grass.jpg": .lawn, "brick.jpg": .brick][name] {
            return laid(k, size: size, tint: tint)
        }
        let m = picture(name, rough: rough)
        m.diffuse.contentsTransform = SCNMatrix4MakeScale(size.x / each, size.y / each, 1)
        m.multiply.contents = UIColor(tint)
        return m
    }

    enum Kind: String { case homes, offices, shops }
    static func front(_ k: Kind) -> SCNMaterial {
        let shop = k == .shops
        return summed(
            """
            float2 f = fract(in.mark);
            float2 id = floor(in.mark);
            float3 r = float3(dot(look, T), dot(look, B), -dot(look, N));
            \(shop ? "float3 sign = otherMap.sample(tiled, board2(f, id), level(0.0)).rrr;" : "")
            o = \(k.rawValue)(f, id, m, r, tint, w.y, evening, near, grain\(shop ? ", sign" : ""));
            """, other: shop ? signs : nil)
    }

    private static let ripples = """
        #pragma body
        float3 w = (scn_frame.inverseViewTransform * float4(_surface.position, 1.0)).xyz;
        float t = scn_frame.time;
        float away = length(_surface.position);
        float2 p = w.xz;
        p += float2(sin(p.y * 0.31 + t * 0.21), sin(p.x * 0.27 - t * 0.17)) * 1.3;  // no wave runs straight for long
        float2 s = float2(0.0);
        float2 way = float2(1.0, 0.0);
        float size = 0.7;
        float tall = 1.0;
        for (int k = 0; k < 6; k++) {
            float seen = 1.0 / (1.0 + away * size * 0.022);  // small waves are gone before they could flicker
            float q = dot(p, way) * size + t * sqrt(size) * 1.25 + float(k) * 1.7;
            s += way * cos(q + 0.7 * sin(q)) * tall * seen;
            way = float2(way.x * -0.62 - way.y * 0.785, way.x * 0.785 - way.y * 0.62);
            size *= 1.63;
            tall *= 0.86;
        }
        float near = 1.0 / (1.0 + away * 0.012);
        float3 n = normalize(float3(s.x * 0.05 * near, 1.0, s.y * 0.05 * near));
        _surface.normal = normalize((scn_frame.viewTransform * float4(n, 0.0)).xyz);
        float broad = sin(p.x * 0.09 + sin(p.y * 0.07)) * sin(p.y * 0.11 + 1.0);  // patches of wind
        _surface.diffuse.rgb *= 0.94 + 0.09 * broad + 0.05 * (s.x + s.y) * near;
        """

    /// What the shops sell. Plain words for plain things, and nobody's name.
    static let wares = [
        "TEA AND A SIT DOWN", "BREAD", "CHEESE, MAINLY", "ODD SOCKS", "BOOKS", "FLOWERS", "KEYS CUT", "OLD CHAIRS", "HATS",
        "BUTTONS",
        "MOSTLY SCONES", "CLOCKS, ROUGHLY", "FRUIT AND VEG", "UMBRELLAS", "MORE TEA", "TOYS"
    ]
    private static let signs: UIImage = {
        Picture.draw(1024, 512) { c in
            c.setFillColor(red: 0, green: 0, blue: 0, alpha: 1)
            c.fill(CGRect(x: 0, y: 0, width: 1024, height: 512))
            for (i, word) in wares.enumerated() {
                var size: CGFloat = 46
                var text = NSAttributedString(string: "")
                repeat {
                    let font = UIFont(name: "CabinCondensed-Bold", size: size) ?? .boldSystemFont(ofSize: size)
                    text = NSAttributedString(string: word, attributes: [.font: font, .foregroundColor: UIColor.white, .kern: 2])
                    size -= 2
                } while text.size().width > 470 && size > 12
                let box = text.size()
                text.draw(
                    at: CGPoint(x: CGFloat(i / 8) * 512 + 256 - box.width / 2, y: CGFloat(i % 8) * 64 + 32 - box.height / 2))
            }
        }
    }()
}
