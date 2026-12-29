import Foundation

/// The railway from St Albans to the Thames. Order of stations is a fact; the minutes are typical figures made for the game and always shown as simulated.
public struct Station: Codable, Hashable, Identifiable {
    public let name: String
    public let minutes: Int  // simulated minutes to London Blackfriars
    public let quip: String
    public var id: String { name }
}

public enum Railway {
    public static let homes: [Station] = [
        .init(name: "St Albans City", minutes: 32, quip: "A cathedral, a market and lovely park walks."),
        .init(name: "Radlett", minutes: 38, quip: "Peaceful, with lots of friendly faces."),
        .init(name: "Elstree & Borehamwood", minutes: 34, quip: "They make films here. Today you're the star."),
        .init(name: "Mill Hill Broadway", minutes: 29, quip: "Green hills, and London on your doorstep."),
        .init(name: "Hendon", minutes: 25, quip: "Handy for everywhere. She loves the lorries."),
        .init(name: "Brent Cross West", minutes: 22, quip: "Shiny, new and nice and easy with a pram."),
        .init(name: "Cricklewood", minutes: 20, quip: "One stop from almost everywhere."),
        .init(name: "West Hampstead", minutes: 17, quip: "Three stations and plenty of fellow parents."),
        .init(name: "Kentish Town", minutes: 14, quip: "Practically there. A nice, gentle start.")
    ]
    public static func home(_ name: String) -> Station { homes.first { $0.name == name } ?? homes[0] }
    /// minutes to take off for stations before Blackfriars (simulated)
    static let earlier: [String: Int] = [
        "West Hampstead": 17, "St Pancras International": 10, "Farringdon": 5, "London Blackfriars": 0, "London Bridge": -4
    ]
    /// Where the player can get off, north to south.
    public static let arrivals = [
        "West Hampstead", "St Pancras International", "Farringdon", "London Blackfriars", "London Bridge"
    ]
    /// The best stop for a day out. Nobody takes a train to the station they live at.
    public static func arrival(_ e: Episode, from home: String) -> String {
        e.arrival == "West Hampstead" && ["West Hampstead", "Kentish Town"].contains(home)
            ? "St Pancras International" : e.arrival
    }
    public static func ride(from home: String, to arrival: String) -> Int {
        max(5, self.home(home).minutes - (earlier[arrival] ?? 0))
    }

    public static let hiccups = [
        "We're waiting outside West Hampstead for another train to pass.",
        "We've four carriages today, so it's a bit cosy.",
        "There's a swan on the line. We're giving it time. We love swans.",
        "Our driver's on the way. Won't be long.",
        "Leaves on the line, so we're taking it steady."
    ]
}

/// How each day gets from its last stop back to the line home. Stations are places on the map; no operator or line is named, and the minutes are not promised.
public struct WayBack {
    public let line: String, from: String, to: String, note: String
    public static func of(_ episode: Int, home: String) -> WayBack {
        let ways = [
            WayBack(
                line: "On foot", from: "The river", to: "London Bridge", note: "Round the corner. The train home goes from here."),
            WayBack(
                line: "The underground", from: "Baker Street", to: "West Hampstead",
                note: "Four stops, with some stairs. Somebody will gladly help."),
            WayBack(line: "On foot", from: "Exmouth Market", to: "Farringdon", note: "Downhill all the way. Lovely!"),
            WayBack(
                line: "The deep, step-free train", from: "Tottenham Court Road", to: "Farringdon",
                note: "One stop, and flat all the way. What a treat."),
            WayBack(
                line: "The underground", from: "St James's Park", to: "London Blackfriars",
                note: "Four stops. Time for a cuddle."),
            WayBack(
                line: "The little local train", from: "Gospel Oak", to: "West Hampstead",
                note: "Three stops, and a nice sit down.")
        ]
        let w = ways[max(0, min(5, episode - 1))]
        guard w.to == "West Hampstead", ["West Hampstead", "Kentish Town"].contains(home) else { return w }
        return WayBack(
            line: "The long way round", from: w.from, to: "St Pancras International",
            note: "A few changes, but you're nearly there.")
    }
}

/// The ways to get from one place to the next. Four on foot, and public transport.
public enum Way: String, Codable, CaseIterable, Identifiable {
    case fastest, stepFree, smooth, facilities, bus, under
    public var id: String { rawValue }
    public var title: String {
        switch self {
        case .fastest: "The fast way"
        case .stepFree: "The step-free way"
        case .smooth: "The smooth way"
        case .facilities: "The changing-table way"
        case .bus: "The bus"
        case .under: "The underground"
        }
    }
    public var symbol: String {
        switch self {
        case .fastest: "hare.fill"
        case .stepFree: "figure.roll"
        case .smooth: "moon.zzz.fill"
        case .facilities: "house.fill"
        case .bus: "bus.fill"
        case .under: "tram.fill"
        }
    }
    public var walks: Bool { self != .bus && self != .under }
}

public struct Route: Codable, Equatable, Identifiable {
    public let way: Way
    public let walked: Double  // km on foot, which count
    public let ridden: Double  // km by bus or train, which never count
    public let minutes: Int
    public let steps: Int  // steps met on the way, 0 if none are mapped
    public let stepFree: String  // yes, no or unknown, never a guess
    public let note: String
    public var id: String { way.rawValue }
}
