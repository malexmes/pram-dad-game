import Foundation

/// Real places, read from the open map. Facts only: what the map does not say is "unknown".
struct Places: Decodable {
    struct Stop: Decodable { let x: Double, z: Double, sx: Double, sz: Double, walk: Double }
    struct Halt: Decodable { let name: String, x: Double, z: Double, stepFree: String }
    struct Loo: Decodable { let x: Double, z: Double, change: String, access: String, checked: String }
    struct Loos: Decodable { let toilets: [Loo] }
    struct Mark: Decodable {
        let id: String, name: String, at: [Double]
        var spot: Spot { Spot((at[1] + 0.1281) * cos(51.508 * .pi / 180) * 111320, -(at[0] - 51.508) * 111260) }
    }

    let stops: [String: Stop], stations: [Halt], playgrounds: [[Double]], steps: [[Double]], lifts: [[Double]]

    static let all = read("places-osm", Places.self) ?? Places(stops: [:], stations: [], playgrounds: [], steps: [], lifts: [])
    static let changing = (read("toilets-ccby", Loos.self)?.toilets ?? []).filter { $0.change == "yes" }.map { Spot($0.x, $0.z) }
    static let marks = read("landmarks", [Mark].self) ?? []

    static func read<T: Decodable>(_ name: String, _ type: T.Type) -> T? {
        guard let url = Bundle.main.url(forResource: name, withExtension: "json"), let data = try? Data(contentsOf: url) else {
            return nil
        }
        return try? JSONDecoder().decode(type, from: data)
    }

    static func table(from p: Spot) -> Spot? { changing.min { $0.far(p) < $1.far(p) } }

    static func station(_ p: Spot) -> Halt? { all.stations.min { Spot($0.x, $0.z).far(p) < Spot($1.x, $1.z).far(p) } }

    /// Steps on the map near the straight line between two places.
    static func steps(_ a: Spot, _ b: Spot) -> Int {
        let dx = b.x - a.x
        let dz = b.z - a.z
        let length = max(1, dx * dx + dz * dz)
        return all.steps.filter { s in
            let t = min(1, max(0, ((s[0] - a.x) * dx + (s[1] - a.z) * dz) / length))
            return Spot(a.x + dx * t, a.z + dz * t).far(Spot(s[0], s[1])) < 25
        }.reduce(0) { $0 + max(3, Int($1[4])) }
    }
}
