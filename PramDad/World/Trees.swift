import SceneKit
import UIKit

/// A street tree. Close by it is a real one with every leaf; from further off a picture of it stands in.
struct Tree {
    let spot: SIMD2<Float>, kind: Int, size: Float, turn: Float
    static let names = ["plane", "park", "cherry"], tall: [Float] = [22.0, 16.3, 8.0], near: Float = 44

    /// Two crossed pictures, in the tile's own group for this kind of tree.
    func card(into m: inout MeshData, _ x: Float, _ z: Float, _ first: Int) {
        let h = Tree.tall[kind] * scale
        let w = h / 2
        for a in [turn, turn + .pi / 2] {
            let c = cosf(a) * w
            let s = sinf(a) * w
            let base = UInt32(m.v.count / 11)
            for (k, y, u, v) in [(Float(-1), Float(0), Float(0), Float(1)), (1, 0, 1, 1), (1, h, 1, 0), (-1, h, 0, 0)] {
                m.v += [x + c * k, y + 0.12, z + s * k, 0, 1, 0, 1, 1, 1, u, v]
            }
            m.groups[first + kind] += [base, base + 1, base + 2, base, base + 2, base + 3]
        }
    }
    var scale: Float { kind == 0 ? size * 0.72 : size }

    /// The real thing. All trees of a kind share one shape.
    private static var kept: [Int: SCNGeometry] = [:]
    static func real(_ kind: Int) -> SCNNode {
        if let g = kept[kind] { return SCNNode(geometry: g) }
        guard let d = Packed.open(names[kind], "trt") else { return SCNNode() }
        let n = d.u32(4)
        let leaf = d.u32(8)
        let bark = d.u32(12)
        let v = d.subdata(in: 16..<(16 + n * 36))
        var colours = [Float]()
        colours.reserveCapacity(n * 3)
        v.withUnsafeBytes { b in for k in 0..<n { for q in 0..<3 { colours.append(Float(b[k * 36 + 32 + q]) / 255) } } }
        func s(_ sem: SCNGeometrySource.Semantic, _ c: Int, _ o: Int) -> SCNGeometrySource {
            SCNGeometrySource(
                data: v, semantic: sem, vectorCount: n, usesFloatComponents: true, componentsPerVector: c, bytesPerComponent: 4,
                dataOffset: o, dataStride: 36)
        }
        let paint = SCNGeometrySource(
            data: colours.withUnsafeBufferPointer { Data(buffer: $0) }, semantic: .color, vectorCount: n,
            usesFloatComponents: true, componentsPerVector: 3, bytesPerComponent: 4, dataOffset: 0, dataStride: 12)
        let at = 16 + n * 36
        func e(_ from: Int, _ count: Int) -> SCNGeometryElement {
            SCNGeometryElement(
                data: d.subdata(in: (at + from * 4)..<(at + (from + count) * 4)), primitiveType: .triangles,
                primitiveCount: count / 3, bytesPerIndex: 4)
        }
        let g = SCNGeometry(
            sources: [s(.vertex, 3, 0), s(.normal, 3, 12), s(.texcoord, 2, 24), paint], elements: [e(0, leaf), e(leaf, bark)])
        g.materials = [Surface.cutout("leaf.png", far: nil), Surface.picture(names[kind] + "-bark.jpg", rough: 0.95)]
        kept[kind] = g
        return SCNNode(geometry: g)
    }
}

extension Tree {
    /// The same tree for a walk. Leaves closer to the camera than Dad are not drawn, so that he is never lost behind them.
    private static var street: [Int: SCNGeometry] = [:]
    static func walked(_ kind: Int) -> SCNNode {
        if let g = street[kind] { return SCNNode(geometry: g) }
        let n = real(kind)
        guard let g = n.geometry?.copy() as? SCNGeometry, let bark = g.materials.last else { return n }
        g.materials = [Surface.cutout("leaf.png", far: 5.4), bark]
        street[kind] = g
        return SCNNode(geometry: g)
    }
}

/// The trees round Dad that are close enough to be real. A fixed number, moved about as he walks.
final class Grove {
    private let root: SCNNode
    private var up: [String: SCNNode] = [:]
    init(_ root: SCNNode) { self.root = root }
    func update(_ me: SIMD2<Float>, _ trees: [Tree], most: Int) {
        let close = trees.filter { simd_distance($0.spot, me) < Tree.near + 6 }.sorted {
            simd_distance_squared($0.spot, me) < simd_distance_squared($1.spot, me)
        }.prefix(most)
        let names = Set(close.map(key))
        for (k, n) in up where !names.contains(k) {
            n.removeFromParentNode()
            up[k] = nil
        }
        for t in close where up[key(t)] == nil {
            let n = Tree.walked(t.kind)
            n.simdPosition = [t.spot.x, 0.12, t.spot.y]
            n.simdEulerAngles.y = t.turn
            n.simdScale = SIMD3(repeating: t.scale)
            root.addChildNode(n)
            up[key(t)] = n
        }
    }
    func clear() {
        up.values.forEach { $0.removeFromParentNode() }
        up = [:]
    }
    private func key(_ t: Tree) -> String { "\(Int(t.spot.x * 10)),\(Int(t.spot.y * 10))" }
}
