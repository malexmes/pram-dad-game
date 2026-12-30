import SceneKit
import UIKit

/// One body from tools/people/native.mjs: shape, pictures and movements. Shared by everybody who wears it, so a crowd costs little.
final class Body {
    struct Clip { let frames: Int, length: Float, m: [simd_float4x4] }  // frames x 28 bones
    static let bones = 28, head = 5
    let id: String, count: Int, height: Float, neck: SIMD3<Float>
    private(set) var clips: [String: Clip] = [:]
    private let sources: [SCNGeometrySource], weights: SCNGeometrySource, indices: SCNGeometrySource, full: [UInt16], cut: [Int],
        top: [UInt16], colour: [UInt8], mask: [UInt8], side: Int, relief: UIImage?
    let chest: [SIMD2<Float>]  // five places on the front of a shirt where a day can land
    private static var kept: [String: Body] = [:], order: [String] = []
    private static let lock = NSLock()

    /// Safe from any thread. The last forty are kept; the rest go when nobody wears them.
    static func get(_ id: String) -> Body? {
        lock.lock()
        if let b = kept[id] {
            lock.unlock()
            return b
        }
        lock.unlock()
        guard let b = Body(id) else { return nil }
        lock.lock()
        defer { lock.unlock() }
        if let first = kept[id] { return first }
        kept[id] = b
        order.append(id)
        if order.count > 40 { kept[order.removeFirst()] = nil }
        return b
    }
    static func forget() {
        lock.lock()
        kept = [:]
        order = []
        lock.unlock()
    }

    private init?(_ id: String) {
        guard let d = Packed.open(id, "pdb"), d.count > 60 else { return nil }
        let n = d.u32(4)
        let lod = [d.u32(8), d.u32(12), d.u32(16)]
        let lo = SIMD3<Float>(d.f32(24), d.f32(28), d.f32(32))
        let span = d.f32(36)
        let nc = d.u32(40)
        let m = lod.reduce(0, +)
        guard n > 0, d.count >= 60 + n * 28 + m * 2 else { return nil }
        var p = [Float]()
        var w = [Float]()
        var b = [UInt8]()
        var ix = [UInt16]()
        var low = [Float]()
        var slot = [UInt8]()
        p.reserveCapacity(n * 12)
        w.reserveCapacity(n * 4)
        b.reserveCapacity(n * 4)
        ix.reserveCapacity(m)
        var spots = [SIMD2<Float>]()
        var H = d.f32(20)
        if H < 0.5 { H = 1.75 }
        var got: [String: Clip] = [:]
        d.withUnsafeBytes { r in
            func u16(_ o: Int) -> Float { Float(r.loadUnaligned(fromByteOffset: o, as: UInt16.self)) / 65535 }
            func i8(_ o: Int) -> Float { Float(r.loadUnaligned(fromByteOffset: o, as: Int8.self)) / 127 }
            for k in 0..<n {
                let o = 60 + k * 28
                let y = lo.y + u16(o + 2) * span
                p.append(lo.x + u16(o) * span)
                p.append(y)
                p.append(lo.z + u16(o + 4) * span)
                p.append(i8(o + 10))
                p.append(i8(o + 11))
                p.append(i8(o + 12))
                p.append(u16(o + 6))
                p.append(u16(o + 8))
                for q in 13..<17 { p.append(i8(o + q)) }
                low.append(y)
                slot.append(r[o + 17])
                var s: Float = 0
                for q in 20..<24 { s += Float(r[o + q]) }
                for q in 20..<24 { w.append(s > 0 ? Float(r[o + q]) / s : (q == 20 ? 1 : 0)) }
                for q in 24..<28 { b.append(min(27, r[o + q])) }
            }
            var o = 60 + n * 28
            for k in 0..<m { ix.append(r.loadUnaligned(fromByteOffset: o + k * 2, as: UInt16.self)) }
            o += m * 2
            for _ in 0..<nc {
                guard o + 16 <= d.count else { break }
                let name = String(decoding: r[o..<(o + 8)].prefix { $0 != 0 }, as: UTF8.self)
                let fr = Int(r.loadUnaligned(fromByteOffset: o + 8, as: UInt32.self))
                let len = r.loadUnaligned(fromByteOffset: o + 12, as: Float.self)
                o += 16
                guard fr > 0, o + fr * 28 * 24 <= d.count else { break }
                var t = [simd_float4x4]()
                t.reserveCapacity(fr * 28)
                for k in 0..<(fr * 28) {
                    let q = o + k * 24
                    func g(_ i: Int) -> Float {
                        Float(r.loadUnaligned(fromByteOffset: q + i * 2, as: Int16.self)) / (i % 4 == 3 ? 8192 : 16384)
                    }
                    t.append(
                        simd_float4x4(
                            SIMD4(g(0), g(4), g(8), 0), SIMD4(g(1), g(5), g(9), 0), SIMD4(g(2), g(6), g(10), 0),
                            SIMD4(g(3), g(7), g(11), 1)))
                }
                got[name] = Clip(frames: fr, length: max(0.05, len), m: t)
                o += fr * 28 * 24
            }
            for want in [SIMD2<Float>(0.06, 0.74), [-0.05, 0.70], [0.03, 0.655], [-0.08, 0.76], [0.085, 0.69]] {
                var best = Float(9)
                var uv = SIMD2<Float>(0.5, 0.5)
                for k in 0..<n where p[k * 12 + 5] < -0.55 && (slot[k] == 3 || slot[k] == 4) {
                    let e = hypotf(p[k * 12] / H - want.x, p[k * 12 + 1] / H - want.y)
                    if e < best {
                        best = e
                        uv = [p[k * 12 + 6], p[k * 12 + 7]]
                    }
                }
                spots.append(uv)
            }
        }
        self.id = id
        count = n
        height = H
        neck = [d.f32(44), d.f32(48), d.f32(52)]
        // another face of the same man brings no movements of its own (tools/people/native.mjs)
        clips = got.isEmpty && id.count > 5 ? Body.get(String(id.prefix(5)))?.clips ?? [:] : got
        chest = spots
        full = ix
        cut = lod
        // what is left of a baby under a blanket: no trousers, no shoes, nothing below the lap
        var t = [UInt16]()
        for k in stride(from: 0, to: lod[0] - 2, by: 3) {
            let a = Int(ix[k])
            let e = Int(ix[k + 1])
            let f = Int(ix[k + 2])
            if min(low[a], low[e], low[f]) > 0.52 * H && slot[a] != 5 && slot[a] != 6 { t += [ix[k], ix[k + 1], ix[k + 2]] }
        }
        top = t
        let v = p.withUnsafeBufferPointer { Data(buffer: $0) }
        func s(_ sem: SCNGeometrySource.Semantic, _ c: Int, _ at: Int) -> SCNGeometrySource {
            SCNGeometrySource(
                data: v, semantic: sem, vectorCount: n, usesFloatComponents: true, componentsPerVector: c, bytesPerComponent: 4,
                dataOffset: at * 4, dataStride: 48)
        }
        sources = [s(.vertex, 3, 0), s(.normal, 3, 3), s(.texcoord, 2, 6), s(.tangent, 4, 8)]
        weights = SCNGeometrySource(
            data: w.withUnsafeBufferPointer { Data(buffer: $0) }, semantic: .boneWeights, vectorCount: n,
            usesFloatComponents: true, componentsPerVector: 4, bytesPerComponent: 4, dataOffset: 0, dataStride: 16)
        indices = SCNGeometrySource(
            data: Data(b), semantic: .boneIndices, vectorCount: n, usesFloatComponents: false, componentsPerVector: 4,
            bytesPerComponent: 1, dataOffset: 0, dataStride: 4)
        let hero = id.hasPrefix("dad_") || id.hasPrefix("baby_") || id.hasPrefix("tot_")
        side = hero ? 512 : 256
        relief = UIImage(named: id + "-n.jpg")
        colour = Body.pixels(id + ".jpg", side)
        mask = Body.pixels(id + "-k.png", side)
        if colour.isEmpty || mask.isEmpty { return nil }
    }
    private static func pixels(_ name: String, _ s: Int) -> [UInt8] {
        guard let i = UIImage(named: name)?.cgImage else { return [] }
        var a = [UInt8](repeating: 0, count: s * s * 4)
        let ok = a.withUnsafeMutableBytes { b -> Bool in
            guard
                let c = CGContext(
                    data: b.baseAddress, width: s, height: s, bitsPerComponent: 8, bytesPerRow: s * 4,
                    space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)
            else { return false }
            c.interpolationQuality = name.hasSuffix("k.png") ? .none : .high
            c.draw(i, in: CGRect(x: 0, y: 0, width: s, height: s))
            return true
        }
        return ok ? a : []
    }
    /// The clothes in the colours asked for, with whatever has been spilt on them. Colours are linear, one for each of nine pieces.
    func painted(_ dyes: [SIMD3<Float>], stains: [(Int, Int)] = []) -> UIImage? {
        var a = colour
        let n = side * side
        var table = [[UInt8]](repeating: [], count: 9)  // out = colour x dye, by piece, for each of 256 values and 3 channels
        for s in 0..<9 {
            let c = s < dyes.count ? dyes[s] : [1, 1, 1]
            var t = [UInt8](repeating: 0, count: 768)
            for q in 0..<3 {
                for v in 0..<256 {
                    let l = linear[v] * c[q]
                    t[q * 256 + v] = UInt8(
                        max(0, min(255, 255 * (l <= 0.0031308 ? l * 12.92 : 1.055 * powf(min(1, l), 1 / 2.4) - 0.055))))
                }
            }
            table[s] = t
        }
        a.withUnsafeMutableBufferPointer { a in
            mask.withUnsafeBufferPointer { m in
                for i in 0..<n {
                    let o = i * 4
                    let k = Int(m[o])
                    let s = min(8, (Int(m[o + 1]) + 10) / 20)
                    if k > 3 {
                        table[s].withUnsafeBufferPointer { t in
                            for q in 0..<3 {
                                let v = Int(a[o + q])
                                a[o + q] = UInt8((v * (255 - k) + Int(t[q * 256 + v]) * k) / 255)
                            }
                        }
                    }
                    a[o + 3] = m[o + 2] < 128 ? 0 : 255
                }
            }
        }
        for (k, c) in stains.enumerated() where k < 5 {
            let u = chest[k % chest.count]
            let (what, seed) = c
            let r = Float(side) * 0.022
            let cx = u.x * Float(side)
            let cy = u.y * Float(side)
            let col = [Float(what >> 16 & 255), Float(what >> 8 & 255), Float(what & 255)]
            for y in max(0, Int(cy - r * 1.6))..<min(side, max(1, Int(cy + r * 1.6))) {
                for x in max(0, Int(cx - r * 1.6))..<min(side, max(1, Int(cx + r * 1.6))) {
                    let dx = Float(x) - cx
                    let dy = Float(y) - cy
                    let an = atan2f(dy, dx)
                    let rr = r * (0.85 + 0.22 * sinf(an * 3 + Float(seed)) + 0.12 * sinf(an * 7 + Float(seed) * 2))
                    let e = max(0, min(1, (rr - hypotf(dx, dy)) / (r * 0.3))) * 0.8
                    if e > 0 {
                        let o = (y * side + x) * 4
                        for q in 0..<3 { a[o + q] = UInt8(Float(a[o + q]) * (1 - e) + col[q] * e) }
                    }
                }
            }
        }
        for i in 0..<n where a[i * 4 + 3] == 0 {
            a[i * 4] = 0
            a[i * 4 + 1] = 0
            a[i * 4 + 2] = 0
        }
        return a.withUnsafeMutableBytes { b -> UIImage? in
            guard
                let c = CGContext(
                    data: b.baseAddress, width: side, height: side, bitsPerComponent: 8, bytesPerRow: side * 4,
                    space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue),
                let i = c.makeImage()
            else { return nil }
            return UIImage(cgImage: i)
        }
    }
    enum Part { case whole, half, above }
    /// A node that can be moved by its bones.
    func node(_ part: Part, _ bones: [SCNNode], _ picture: UIImage?) -> SCNNode {
        let use: [UInt16]
        switch part {
        case .whole: use = Array(full[0..<cut[0]])
        case .half: use = Array(full[cut[0]..<(cut[0] + cut[1])])
        case .above: use = top
        }
        let e = SCNGeometryElement(
            data: use.withUnsafeBufferPointer { Data(buffer: $0) }, primitiveType: .triangles, primitiveCount: use.count / 3,
            bytesPerIndex: 2)
        let g = SCNGeometry(sources: sources, elements: [e])
        let m = SCNMaterial()
        m.lightingModel = .physicallyBased
        m.diffuse.contents = picture ?? UIColor.gray
        m.diffuse.mipFilter = .linear
        m.diffuse.maxAnisotropy = 4
        if let relief {
            m.normal.contents = relief
            m.normal.mipFilter = .linear
            m.normal.intensity = 0.8
        }
        m.roughness.contents = NSNumber(value: 0.78)
        m.metalness.contents = NSNumber(value: 0)
        m.isDoubleSided = true
        m.transparencyMode = .aOne
        m.blendMode = .replace
        m.shaderModifiers = [.fragment: "if (_surface.diffuse.a < 0.5) { discard_fragment(); }\n_output.color.a = 1.0;"]
        g.materials = [m]
        let n = SCNNode(geometry: g)
        let k = SCNSkinner(
            baseGeometry: g, bones: bones,
            boneInverseBindTransforms: [NSValue](repeating: NSValue(scnMatrix4: SCNMatrix4Identity), count: bones.count),
            boneWeights: weights, boneIndices: indices)
        n.skinner = k
        return n
    }
}
