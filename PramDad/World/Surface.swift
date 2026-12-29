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
        let water = plain()
        water.roughness.contents = NSNumber(value: 0.12)
        return [ground(), wall(.window), wall(.glass), wall(.shop), water]
            + Tree.names.map { cutout($0 + ".png", far: Tree.near) }
    }

    // MARK: ground

    /// The map only knows colours: grey roads, pale pavements, green parks. This lays asphalt, paving and grass over them.
    private static func ground() -> SCNMaterial {
        let m = plain()
        for (k, n) in [("paveMap", "pave.jpg"), ("roadMap", "road.jpg"), ("grassMap", "grass.jpg"), ("brickMap", "brick.jpg")] {
            m.setValue(SCNMaterialProperty(contents: UIImage(named: n) ?? UIImage()), forKey: k)
        }
        m.shaderModifiers = [
            .geometry: tint,
            .surface: """
            #pragma arguments
            texture2d<float> paveMap;
            texture2d<float> roadMap;
            texture2d<float> grassMap;
            texture2d<float> brickMap;
            #pragma body
            constexpr sampler tiled(address::repeat, filter::linear, mip_filter::linear, max_anisotropy(4));
            float3 wp = (scn_frame.inverseViewTransform * float4(_surface.position, 1.0)).xyz;
            float3 wn = normalize((scn_frame.inverseViewTransform * float4(_surface.normal, 0.0)).xyz);
            float3 c = in.tint;
            if (abs(wn.y) > 0.85 && wp.y < 0.6) {
                float big = roadMap.sample(tiled, wp.xz / 37.0).r / 0.115;
                float3 t;
                if (c.g > c.r * 1.1 && c.g > c.b * 1.1) {
                    t = grassMap.sample(tiled, wp.xz / 3.1).rgb / float3(0.064, 0.091, 0.030) * float3(0.76, 0.62, 0.66);
                }
                else if (max(c.r, c.g) < 0.27) { t = roadMap.sample(tiled, wp.xz / 4.0).rgb / 0.115; }
                else { t = paveMap.sample(tiled, wp.xz / 2.4).rgb / 0.205; }
                _surface.diffuse.rgb *= clamp(t, 0.2, 2.2) * mix(1.0, big, 0.22);
            } else if (abs(wn.y) < 0.5 && wp.y > 0.3) {
                float2 u = float2(dot(wp.xz, normalize(float2(-wn.z, wn.x) + 1e-4)), -wp.y) / 3.2;
                _surface.diffuse.rgb *= mix(1.0, clamp(brickMap.sample(tiled, u).r / 0.178, 0.4, 1.8), 0.35);
            }
            """
        ]
        return m
    }

    private static let tint = """
        #pragma varyings
        float3 tint;
        #pragma body
        out.tint = _geometry.color.rgb;
        """

    // MARK: walls

    private enum Front { case window, glass, shop }

    /// One repeat of the picture is one bay and one floor. A second picture says what is glass, so that panes catch the sky.
    private static func wall(_ f: Front) -> SCNMaterial {
        let m = plain(double: true)
        let (look, shine) = draw(f)
        m.diffuse.contents = look
        m.roughness.contents = shine
        tile(m.diffuse)
        tile(m.roughness)
        guard f != .glass else { return m }
        m.setValue(SCNMaterialProperty(contents: UIImage(named: "brick.jpg") ?? UIImage()), forKey: "brickMap")
        m.setValue(SCNMaterialProperty(contents: UIImage(named: "stone.jpg") ?? UIImage()), forKey: "stoneMap")
        m.shaderModifiers = [
            .geometry: tint,
            .surface: """
            #pragma arguments
            texture2d<float> brickMap;
            texture2d<float> stoneMap;
            #pragma body
            constexpr sampler tiled(address::repeat, filter::linear, mip_filter::linear, max_anisotropy(4));
            float3 wp = (scn_frame.inverseViewTransform * float4(_surface.position, 1.0)).xyz;
            float3 wn = normalize((scn_frame.inverseViewTransform * float4(_surface.normal, 0.0)).xyz);
            float2 u = float2(dot(wp.xz, normalize(float2(-wn.z, wn.x) + 1e-4)), -wp.y);
            float red = smoothstep(1.25, 1.7, in.tint.r / max(in.tint.b, 0.02));
            float k = mix(stoneMap.sample(tiled, u / 5.0).r / 0.211, brickMap.sample(tiled, u / 3.2).r / 0.178, red);
            float solid = smoothstep(0.45, 0.7, _surface.roughness);
            _surface.diffuse.rgb *= mix(1.0, clamp(k, 0.35, 1.8), 0.62 * solid);
            _surface.diffuse.rgb *= mix(0.62, 1.0, smoothstep(0.0, 3.5, wp.y));
            """
        ]
        return m
    }

    private static func draw(_ f: Front) -> (UIImage, UIImage) {
        func image(_ paint: (Painter) -> Void) -> UIImage {
            let k = UIGraphicsImageRendererFormat()
            k.scale = 1
            k.opaque = true
            return UIGraphicsImageRenderer(size: CGSize(width: 256, height: 256), format: k).image {
                paint(Painter(g: $0.cgContext))
            }
        }
        let art: (Painter, Bool) -> Void
        switch f {
        case .window: art = window
        case .glass: art = office
        case .shop: art = shop
        }
        return (image { art($0, false) }, image { art($0, true) })
    }

    private struct Painter {
        let g: CGContext
        func box(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat, _ c: UIColor) {
            g.setFillColor(c.cgColor)
            g.fill(CGRect(x: x, y: y, width: w, height: h))
        }
        /// Darker at the top, the way a room is behind glass.
        func pane(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat, rough: Bool) {
            guard !rough else { return box(x, y, w, h, UIColor(white: 0.10, alpha: 1)) }
            let c = [
                UIColor(red: 0.09, green: 0.11, blue: 0.13, alpha: 1).cgColor,
                UIColor(red: 0.24, green: 0.28, blue: 0.31, alpha: 1).cgColor
            ]
            guard let r = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: c as CFArray, locations: [0, 1]) else {
                return
            }
            g.saveGState()
            g.clip(to: CGRect(x: x, y: y, width: w, height: h))
            g.drawLinearGradient(r, start: CGPoint(x: x, y: y), end: CGPoint(x: x, y: y + h), options: [])
            g.restoreGState()
        }
    }

    private static func grey(_ w: CGFloat) -> UIColor { UIColor(white: w, alpha: 1) }

    /// A tall sash window with glazing bars, a stone lintel and a sill.
    private static func window(_ p: Painter, rough: Bool) {
        let wall = rough ? grey(0.92) : grey(0.94)
        let frame = rough ? grey(0.55) : UIColor(red: 0.93, green: 0.92, blue: 0.88, alpha: 1)
        p.box(0, 0, 256, 256, wall)
        p.box(0, 246, 256, 10, rough ? grey(0.9) : grey(0.80))
        p.box(66, 30, 124, 16, rough ? grey(0.9) : UIColor(red: 0.98, green: 0.96, blue: 0.91, alpha: 1))
        p.box(74, 46, 108, 158, rough ? grey(0.9) : grey(0.34))
        p.box(79, 50, 98, 152, frame)
        for y in [CGFloat(56), 130] {
            p.pane(85, y, 86, 66, rough: rough)
            p.box(112, y, 3, 66, frame)
            p.box(141, y, 3, 66, frame)
            p.box(85, y + 32, 86, 3, frame)
        }
        if !rough {
            p.box(85, 130, 12, 66, UIColor(red: 0.75, green: 0.70, blue: 0.62, alpha: 0.55))
            p.box(159, 130, 12, 66, UIColor(red: 0.75, green: 0.70, blue: 0.62, alpha: 0.55))
        }
        p.box(66, 204, 124, 9, rough ? grey(0.9) : UIColor(red: 0.96, green: 0.94, blue: 0.89, alpha: 1))
        p.box(66, 213, 124, 5, rough ? grey(0.9) : grey(0.55))
    }

    private static func office(_ p: Painter, rough: Bool) {
        p.pane(0, 0, 256, 256, rough: rough)
        for x in [CGFloat(0), 64, 128, 192] { p.box(x, 0, 5, 256, rough ? grey(0.4) : grey(0.62)) }
        p.box(0, 214, 256, 42, rough ? grey(0.5) : grey(0.55))
        p.box(0, 210, 256, 4, rough ? grey(0.4) : grey(0.75))
    }

    /// A shop with a blank board over the window. No name, on purpose.
    private static func shop(_ p: Painter, rough: Bool) {
        p.box(0, 0, 256, 256, rough ? grey(0.8) : grey(0.86))
        p.box(12, 20, 232, 34, rough ? grey(0.6) : UIColor(red: 0.20, green: 0.24, blue: 0.25, alpha: 1))
        p.box(12, 54, 232, 5, rough ? grey(0.6) : grey(0.95))
        p.pane(20, 68, 140, 142, rough: rough)
        if !rough {
            p.box(20, 150, 140, 60, UIColor(red: 0.62, green: 0.46, blue: 0.29, alpha: 0.55))
            for x in stride(from: CGFloat(30), to: 150, by: 24) {
                p.box(
                    x, 170 - x.truncatingRemainder(dividingBy: 7) * 3, 15, 40,
                    UIColor(red: 0.78, green: 0.62, blue: 0.42, alpha: 0.65))
            }
        }
        p.box(88, 68, 4, 142, rough ? grey(0.5) : UIColor(red: 0.20, green: 0.24, blue: 0.25, alpha: 1))
        p.box(172, 64, 66, 182, rough ? grey(0.5) : UIColor(red: 0.20, green: 0.24, blue: 0.25, alpha: 1))
        p.pane(180, 72, 50, 120, rough: rough)
        p.box(20, 210, 140, 36, rough ? grey(0.6) : UIColor(red: 0.20, green: 0.24, blue: 0.25, alpha: 1))
    }
}
