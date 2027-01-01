import Foundation

/// A small scene in 3D for a stop that has a joke of its own. An act says where everybody is and what happens; World/ActScene.swift draws it
/// and App/ActScreen.swift passes on the thumb. Every act ends by itself in the end, however little the player does.
public protocol Act {
    var set: Backdrop { get }
    var frame: Frame { get }
    var panel: Panel { get }
    var over: Bool { get }
    var quality: Double { get }
    /// What a good player would do now. The test player does it.
    var best: Move? { get }
    mutating func tick(_ dt: Float, _ hand: Hand) -> [Acts.Event]
    mutating func tap(_ i: Int) -> [Acts.Event]
}
extension Act {
    public mutating func tap(_ i: Int) -> [Acts.Event] { [] }
}

public enum Move: Equatable {
    case tap(Int)
    case slide(Double)
    case hold(Bool)
}
/// The thumb: how far across the screen it is, and whether it is down.
public struct Hand: Equatable {
    public var x = 0.5, down = false
    public init() {}
}
/// What is on the glass in front of the scene.
public struct Panel {
    public var hint: String, buttons: [String] = [], hold: String?, slide = false, meter: Double?, note: String?, white = false,
        targets: [SIMD3<Float>] = [], lens = false, still = false
    /// Which of the targets want ringing, when it isn't all of them. The rest can still be tapped, and nobody has a ring on their face.
    public var asking: Set<Int>?
    public init(_ hint: String) { self.hint = hint }
}
/// The place: what is underfoot and what is behind.
public struct Backdrop {
    public enum Ground: String { case grass, pave, stone }
    public struct Piece {
        public let id: String, at: SIMD3<Float>, way: Float, size: Float
        init(_ id: String, _ x: Float, _ y: Float, _ z: Float, way: Float = 0, size: Float = 1) {
            (self.id, at, self.way, self.size) = (id, [x, y, z], way, size)
        }
    }
    public var ground = Ground.grass, pieces: [Piece] = [], trees: [(kind: Int, x: Float, z: Float, size: Float)] = [],
        late = false
}
/// One moment of it.
public struct Frame {
    public typealias Pose = Green.Pose
    public enum Place: String { case free, mouth, crown, dad }  // her mouth, the top of her head, the top of his
    public struct Prop {
        public var name: String, x: Float, y: Float, z: Float, way: Float = 0, tip: Float = 0, roll: Float = 0, size: Float = 1
        public var on = Place.free  // for her mouth, z is how far off it is, and way is how far round her head
        init(
            _ name: String, _ x: Float, _ y: Float, _ z: Float, way: Float = 0, tip: Float = 0, roll: Float = 0, size: Float = 1,
            on: Place = .free
        ) {
            self.on = on
            (self.name, self.x, self.y, self.z, self.way, self.tip, self.roll, self.size) = (name, x, y, z, way, tip, roll, size)
        }
    }
    public var dad = Pose(0, 0, -0.95, 0, "idle"), bea = Pose(0, 0, 0, 0, "stand"), mood = "happy"
    public var gaze: Float = 0, spin: Float = 0  // how far round her head is, and how far she has rolled over
    public var pram: Pose?, riding = false  // she is in the pram, so only her movement and her tip are used
    public var folk: [(seed: Int, pose: Pose)] = [], props: [Prop] = []
    public var eye: SIMD3<Float> = [0.4, 1.4, 3.9], aim: SIMD3<Float> = [0, 0.8, 0], lens: Float = 44, stains = 0
    public var face = ""  // Dad's: "glad", "wow", or nothing in particular, when it goes by what has just happened
    public init() {}
}

public enum Acts {
    public enum Sound: String { case pop, giggle, good, poor, coo, cry, honk, shutter, prr, woof, fanfare, note, step, cheer }
    public enum Event: Equatable {
        case say(String, String)  // "baby" is her
        case play(Sound)
    }
    /// The acted scene for a stop, if it has one.
    public static func at(_ stop: String, months: Double, easy: Bool, seed: UInt64) -> (any Act)? {
        switch stop {
        case "bankside", "southbank", "embankment": Feed(guest: .gull, easy: easy)
        case "regents": Feed(guest: .dog, easy: easy)
        case "borough", "parliament", "palace", "stpancras", "hilltop": Snaps(stop, easy: easy)
        case "londonbridge", "museum", "soho": Rock(stop, easy: easy)
        case "stjohnswood", "stpauls": Toss(.toys, easy: easy, seed: seed)
        case "exmouth": Toss(.carrots, easy: easy, seed: seed)
        case "zoogates": Pigeon(easy: easy, seed: seed)
        case "primrose": Crawl(easy: easy)
        case "russell": Party(easy: easy, seed: seed)
        case "covent": Amble(easy: easy)
        case "trafalgar": Hat(easy: easy)
        case "kingscross": Fanfare(easy: easy, seed: seed)
        case "stjames": Laps(easy: easy)
        case "hampstead": Snack()
        case "ponds": Sock()
        case "southken": Sandwich()
        case "roundhall": Potty(easy: easy)
        default:
            stop.hasPrefix("end")
                ? Finale(Int(stop.dropFirst(3)) ?? 1) : trouble(stop, months: months, easy: easy, seed: seed)
        }
    }
    /// Where the camera stands on a phone: a little further back than an act asks for, and looking a little higher, so that nobody's face is
    /// ever behind what somebody is saying, or anybody's feet behind the buttons.
    public static func view(_ f: Frame, _ p: Panel, last: Bool) -> (aim: SIMD3<Float>, lens: Float) {
        guard !p.lens else { return (f.aim, f.lens) }
        let d = f.aim - f.eye
        let far = (d.x * d.x + d.y * d.y + d.z * d.z).squareRoot()
        // at the end of a day the words are along the bottom instead
        if last { return (f.aim - [0, far * 0.075, 0], f.lens * 1.06) }
        return (f.aim + [0, far * 0.045, 0], f.lens * 1.06)
    }
    /// What Dad's face does when something happens, and for how long.
    public static func face(_ e: Event) -> (String, Float)? {
        guard case .play(let s) = e else { return nil }
        switch s {
        case .good, .fanfare, .cheer: return ("glad", 4)
        case .giggle: return ("glad", 2)
        case .poor, .cry: return ("wow", 1.7)
        case .honk, .woof: return ("wow", 1.1)
        default: return nil
        }
    }
    static func ease(_ x: Float) -> Float {
        let u = max(0, min(1, x))
        return u * u * (3 - 2 * u)
    }
    static func mix(_ a: Float, _ b: Float, _ k: Float) -> Float { a + (b - a) * k }
    /// A row of trees along the back of a park, thickest at the sides.
    static func park(_ back: Float = -13) -> [(kind: Int, x: Float, z: Float, size: Float)] {
        (0..<9).map { i in
            let x = Float(i - 4) * 4.6
            return ([1, 2, 0][i % 3], x + (x < 0 ? -1.5 : 1.5), back - Float(i * 5 % 3) * 2.4, 0.55 + Float(i * 7 % 4) * 0.08)
        }
    }
}

/// The last few seconds of an act, when nothing more is asked of anybody.
struct Curtain {
    private(set) var left: Float?
    var over: Bool { left.map { $0 <= 0 } ?? false }
    var on: Bool { left != nil }
    mutating func start(_ seconds: Float) { if left == nil { left = seconds } }
    mutating func tick(_ dt: Float) { if let l = left { left = l - dt } }
}
