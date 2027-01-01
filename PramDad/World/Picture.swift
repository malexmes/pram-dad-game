import Metal
import SceneKit
import UIKit

/// Pictures that the game draws for itself. iOS is free to save a black and white drawing in grey, and SceneKit stops the whole game on
/// some phones when it meets one. These are always full colour. `tools/check.py` sees to it that nothing in World draws any other way.
enum Picture {
    static func draw(_ wide: Int, _ high: Int, clear: Bool = false, _ work: (CGContext) -> Void) -> UIImage {
        let kind = clear ? CGImageAlphaInfo.premultipliedLast : .noneSkipLast
        guard let space = CGColorSpace(name: CGColorSpace.sRGB),
            let c = CGContext(
                data: nil, width: wide, height: high, bitsPerComponent: 8, bytesPerRow: wide * 4, space: space,
                bitmapInfo: kind.rawValue)
        else { return UIImage() }
        c.translateBy(x: 0, y: CGFloat(high))
        c.scaleBy(x: 1, y: -1)
        UIGraphicsPushContext(c)
        work(c)
        UIGraphicsPopContext()
        return c.makeImage().map { UIImage(cgImage: $0) } ?? UIImage()
    }
}

/// The map goes straight into the graphics chip's own memory, once, in 32 bytes a corner. SceneKit's usual way keeps two copies of 44.
enum Packer {
    private static let chip = MTLCreateSystemDefaultDevice()

    static func geometry(_ m: MeshData, _ materials: [SCNMaterial]) -> SCNGeometry? {
        let n = m.v.count / 11
        guard n > 0, let chip, let b = chip.makeBuffer(length: n * 32, options: .storageModeShared) else { return nil }
        var low = SIMD3<Float>(repeating: .greatestFiniteMagnitude)
        var high = -low
        let p = b.contents()
        m.v.withUnsafeBufferPointer { v in
            for k in 0..<n {
                let (i, o) = (k * 11, k * 32)
                let at = SIMD3(v[i], v[i + 1], v[i + 2])
                low = simd_min(low, at)
                high = simd_max(high, at)
                for q in 0..<3 {
                    p.storeBytes(of: v[i + q], toByteOffset: o + q * 4, as: Float.self)
                    p.storeBytes(of: Int8(max(-127, min(127, v[i + 3 + q] * 127))), toByteOffset: o + 12 + q, as: Int8.self)
                    p.storeBytes(
                        of: UInt16(max(0, min(65535, v[i + 6 + q] * 65535))), toByteOffset: o + 16 + q * 2,
                        as: UInt16.self)
                }
                p.storeBytes(of: 0, toByteOffset: o + 15, as: Int8.self)
                p.storeBytes(of: .max, toByteOffset: o + 22, as: UInt16.self)
                p.storeBytes(of: v[i + 9], toByteOffset: o + 24, as: Float.self)
                p.storeBytes(of: v[i + 10], toByteOffset: o + 28, as: Float.self)
            }
        }
        func s(_ what: SCNGeometrySource.Semantic, _ form: MTLVertexFormat, _ offset: Int) -> SCNGeometrySource {
            SCNGeometrySource(buffer: b, vertexFormat: form, semantic: what, vertexCount: n, dataOffset: offset, dataStride: 32)
        }
        var parts: [SCNGeometryElement] = []
        var used: [SCNMaterial] = []
        for (k, g) in m.groups.enumerated() where g.count > 2 {
            guard let list = chip.makeBuffer(bytes: g, length: g.count * 4, options: .storageModeShared) else { continue }
            parts.append(
                SCNGeometryElement(buffer: list, primitiveType: .triangles, primitiveCount: g.count / 3, bytesPerIndex: 4))
            used.append(materials[k])
        }
        guard !parts.isEmpty else { return nil }
        let g = SCNGeometry(
            sources: [
                s(.vertex, .float3, 0), s(.normal, .char4Normalized, 12), s(.color, .ushort4Normalized, 16),
                s(
                    .texcoord,
                    .float2, 24)
            ], elements: parts)
        g.materials = used
        g.boundingBox = (SCNVector3(low.x, low.y, low.z), SCNVector3(high.x, high.y, high.z))  // it cannot look for itself
        return g
    }
}
