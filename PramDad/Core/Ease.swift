import Foundation

/// How much London to draw, so that every phone stays cool, quick and well inside its memory. 0 is everything. 3 is the lightest.
public struct Ease: Equatable {
    public let level: Int, frames: Int
    /// Tiles of map each way, people on the pavement, cars, trees close up, and the size of the shadow picture.
    public var reach: Int { level < 2 ? 2 : 1 }
    public var people: Int { [22, 16, 11, 7][level] }
    public var cars: Int { [9, 7, 5, 3][level] }
    public var trees: Int { [26, 20, 14, 8][level] }
    public var shadow: Int { [2048, 1024, 1024, 512][level] }
    /// Dots drawn for each point of the 3D picture. A new phone has three, which is twice the work of this and hard to tell apart.
    /// The words and buttons are always drawn at the full three.
    public var sharp: Double { [2.25, 2, 1.75, 1.5][level] }

    public init(level: Int, saving: Bool = false) {
        self.level = max(0, min(3, level))
        frames = saving || level >= 2 ? 30 : 60
    }

    /// - Parameters:
    ///   - gigabytes: the memory the phone has
    ///   - free: megabytes this app may still use before iOS closes it, or nil when iOS does not say
    ///   - heat: 0 cool, 1 warm, 2 hot, 3 very hot, as iOS reports it
    ///   - warned: iOS has just asked every app to use less
    ///   - cut: the game was closed without warning last time
    public static func level(gigabytes: Double, free: Double?, heat: Int, warned: Bool, cut: Bool) -> Int {
        var n = gigabytes < 3.6 ? 1 : 0
        if cut { n += 1 }
        if heat >= 2 { n = max(n, heat) }
        if let free { n = max(n, free < 150 ? 3 : free < 300 ? 2 : free < 450 ? 1 : 0) }
        if warned { n = max(n, 2) }
        return min(3, n)
    }
}

/// Gets lighter at once, and heavier again only one step at a time after a calm minute, so that nothing flickers between the two.
public struct Easing {
    public private(set) var level = 0
    private var calm = 0.0
    public init() {}
    public mutating func feel(_ need: Int, after seconds: Double) {
        if need >= level {
            level = need
            calm = 0
            return
        }
        calm += seconds
        if calm >= 60 {
            level -= 1
            calm = 0
        }
    }
}

/// Watches how many pictures a second the phone manages. Three poor spells in a row and the street gets plainer, and stays so until the
/// game is next opened, so that a phone that struggles is never asked twice.
public struct Strain {
    public private(set) var level = 0
    private var poor = 0
    public init() {}
    /// - Parameter drawn: pictures a second over the last two seconds
    /// - Parameter wanted: how many were asked for
    public mutating func feel(drawn: Double, wanted: Int) {
        poor = drawn < Double(wanted) * 0.62 ? poor + 1 : 0
        guard poor >= 3 else { return }
        level = min(2, level + 1)
        poor = 0
    }
}
