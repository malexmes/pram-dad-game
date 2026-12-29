import Foundation

/// The railway from St Albans to the Thames. Order of stations is a fact; the minutes are typical figures made for the game and always shown as simulated.
public struct Station: Codable, Hashable, Identifiable {
    public let name: String
    public let minutes: Int      // simulated minutes to London Blackfriars
    public let quip: String
    public var id: String { name }
}

public enum Railway {
    public static let homes: [Station] = [
        .init(name: "St Albans City", minutes: 32, quip: "A cathedral, a market and a waiting list for everything."),
        .init(name: "Radlett", minutes: 38, quip: "Quiet. The baby will fix that."),
        .init(name: "Elstree & Borehamwood", minutes: 34, quip: "They make films here. Yours is a disaster comedy."),
        .init(name: "Mill Hill Broadway", minutes: 29, quip: "All the hills of the countryside, all the buses of London."),
        .init(name: "Hendon", minutes: 25, quip: "You can see the motorway. So can the baby."),
        .init(name: "Brent Cross West", minutes: 22, quip: "So new it still has that station smell."),
        .init(name: "Cricklewood", minutes: 20, quip: "Two stops from smug, one from sleep."),
        .init(name: "West Hampstead Thameslink", minutes: 17, quip: "Three stations, forty buggies, one pavement."),
        .init(name: "Kentish Town", minutes: 14, quip: "Practically there. No excuse for being late. You will be late."),
    ]
    public static func home(_ name: String) -> Station { homes.first { $0.name == name } ?? homes[0] }
    /// minutes to take off for stations before Blackfriars (simulated)
    static let earlier: [String: Int] = ["St Pancras International": 10, "Farringdon": 5, "City Thameslink": 2, "London Blackfriars": 0]
    public static func ride(from home: String, to arrival: String) -> Int { max(5, self.home(home).minutes - (earlier[arrival] ?? 0)) }

    public static let hiccups = [
        "Held outside West Hampstead for a train that has more important things to do.",
        "Eight carriages have become four. Everybody breathes in.",
        "Delayed by a swan. The swan has not commented.",
        "The driver is on another train. That train is also late.",
        "Leaves on the line. In December. Somebody saved them up.",
    ]
}

/// How each day gets from its last stop back to the Thameslink line. The lines and stations are facts; the minutes are not promised.
public struct WayBack { public let line: String, from: String, to: String, note: String
    public static func of(_ episode: Int) -> WayBack { [
        WayBack(line: "District or Circle line", from: "St James's Park", to: "Blackfriars", note: "Four stops. The baby will wake at three."),
        WayBack(line: "Elizabeth line", from: "Tottenham Court Road", to: "Farringdon", note: "One stop, step-free and very purple."),
        WayBack(line: "On foot", from: "Borough Market", to: "London Bridge", note: "Round the corner. The train home goes from here."),
        WayBack(line: "On foot", from: "Lincoln's Inn Fields", to: "City Thameslink", note: "Downhill, for once."),
        WayBack(line: "On foot", from: "Potters Fields", to: "London Bridge", note: "Along the river. Hold hands."),
        WayBack(line: "Elizabeth line", from: "Paddington", to: "Farringdon", note: "Across the park, then step-free under all of it."),
    ][max(0, min(5, episode - 1))] }
}

/// The ways to get from one place to the next. Four on foot, and public transport.
public enum Way: String, Codable, CaseIterable, Identifiable {
    case fastest, stepFree, smooth, facilities, bus, tube
    public var id: String { rawValue }
    public var title: String {
        switch self {
        case .fastest: "The fast way"
        case .stepFree: "The step-free way"
        case .smooth: "The smooth way"
        case .facilities: "The changing-table way"
        case .bus: "The bus"
        case .tube: "The Tube"
        }
    }
    public var symbol: String {
        switch self {
        case .fastest: "hare.fill"
        case .stepFree: "figure.roll"
        case .smooth: "moon.zzz.fill"
        case .facilities: "house.fill"
        case .bus: "bus.fill"
        case .tube: "tram.fill"
        }
    }
    public var walks: Bool { self != .bus && self != .tube }
}

public struct Route: Codable, Equatable, Identifiable {
    public let way: Way
    public let walked: Double    // km on foot, which count
    public let ridden: Double    // km by bus or Tube, which never count
    public let minutes: Int
    public let steps: Int        // steps met on the way, 0 if none are mapped
    public let stepFree: String  // yes, no or unknown, never a guess
    public let note: String
    public var id: String { way.rawValue }
}
