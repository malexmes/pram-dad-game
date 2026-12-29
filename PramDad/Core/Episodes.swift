import Foundation

public struct Stop: Codable, Equatable {
    public let id: String        // the key in places-osm.json
    public let name: String
    public let job: String       // what to do there
    public let game: Game
    public let care: Care?       // what the job counts as
    public let done: String      // what Dad says afterwards
    public let km: Double        // walk to it from the last place, the scenic way
}

public struct Episode: Codable, Equatable, Identifiable {
    public let id: Int
    public let title: String
    public let age: String
    public let months: Double
    public let blurb: String
    public let change: String    // what is new about the baby
    public let pram: String
    public let arrival: String
    public let stops: [Stop]
    public let start: Int, bath: Int   // minutes after midnight
    public let decay: [Need: Double]   // lost a minute
    public let weather: [Weather]
    public let outfit: String
    public let finale: String
    public let slots: Int        // room in the bag
}

public enum Story {
    public static let episodes: [Episode] = [
        Episode(id: 1, title: "The Fourth Trimester", age: "0 to 3 months", months: 2,
            blurb: "First solo day out. Dad has laminated a plan. The baby cannot read.",
            change: "Eats, sleeps and explodes. Wakes the moment the wheels stop.",
            pram: "Carrycot", arrival: "London Blackfriars",
            stops: [
                Stop(id: "southbank", name: "the South Bank", job: "Give the baby a riverside feed", game: .bottle, care: .feed, done: "Fed by the Thames. Like a tiny, furious gull.", km: 2.4),
                Stop(id: "parliament", name: "Parliament Square", job: "Get one photo with Big Ben in it", game: .photo, care: nil, done: "Forty-one photos. Eyes open in one. His.", km: 2.6),
                Stop(id: "stjames", name: "St James's Park", job: "Rock the baby to sleep by the lake", game: .rock, care: .rock, done: "Asleep. Nobody breathe. Not even you, pelican.", km: 2.3),
            ], start: 645, bath: 1050,
            decay: [.food: 0.36, .happiness: 0.10, .comfort: 0.10, .rest: 0.24, .cleanliness: 0.20, .warmth: 0.05, .fun: 0.05],
            weather: [.sun, .cloud], outfit: "Ironed shirt, smart gilet. Innocence.",
            finale: "She slept through the best view in London. He watched her instead.", slots: 6),
        Episode(id: 2, title: "What's That?", age: "3 to 6 months", months: 5,
            blurb: "The baby has discovered hands, pigeons and gravity. Mostly gravity.",
            change: "Too interested in London to eat. Throws everything, watches it land.",
            pram: "Carrycot, with a bar of toys to lose", arrival: "Farringdon",
            stops: [
                Stop(id: "covent", name: "Covent Garden", job: "Rescue the toys the baby is throwing", game: .catching, care: .play, done: "The street performer got less applause than the giraffe.", km: 2.5),
                Stop(id: "trafalgar", name: "Trafalgar Square", job: "Introduce the baby to a pigeon", game: .photo, care: nil, done: "Neither of them blinked. A respectful draw.", km: 2.3),
                Stop(id: "soho", name: "Soho Square", job: "Feed a baby who would rather look at a dog", game: .bottle, care: .feed, done: "Three sips, one dog, four sips. That is a meal.", km: 2.5),
            ], start: 660, bath: 1050,
            decay: [.food: 0.30, .happiness: 0.12, .comfort: 0.09, .rest: 0.21, .cleanliness: 0.18, .warmth: 0.05, .fun: 0.18],
            weather: [.cloud, .wind, .sun], outfit: "Second-best shirt. One mystery stain.",
            finale: "First real laugh. At a man slipping on a chip. She has his sense of humour.", slots: 6),
        Episode(id: 3, title: "Carrots Everywhere", age: "6 to 9 months", months: 8,
            blurb: "Solid food. Dad has chosen today to wear a white shirt.",
            change: "Eats real food, wears most of it. The nappies have entered a new era.",
            pram: "Pushchair seat, facing the world", arrival: "City Thameslink",
            stops: [
                Stop(id: "stpauls", name: "St Paul's Cathedral", job: "One dignified photo on the steps", game: .photo, care: nil, done: "Three hundred years of architecture and a baby licking a pushchair.", km: 2.2),
                Stop(id: "bankside", name: "Bankside", job: "Change the baby, with an audience", game: .nappy, care: .change, done: "A school party applauded. Year 4. Tough crowd.", km: 2.5),
                Stop(id: "borough", name: "Borough Market", job: "Lunch. Catch the carrots", game: .catching, care: .feed, done: "The shirt is orange now. It was always orange.", km: 2.6),
            ], start: 660, bath: 1050,
            decay: [.food: 0.27, .happiness: 0.11, .comfort: 0.15, .rest: 0.18, .cleanliness: 0.24, .warmth: 0.05, .fun: 0.15],
            weather: [.cloud, .rain, .cold], outfit: "White shirt. Why.",
            finale: "He ate the baby's leftovers standing up. It was the best meal of the week.", slots: 6),
        Episode(id: 4, title: "The Great Escape", age: "9 to 12 months", months: 11,
            blurb: "It is the birthday picnic. The guest of honour has learned to crawl.",
            change: "Will not be strapped in. Can undo a buckle. Cannot be reasoned with.",
            pram: "Lighter pushchair, tighter straps", arrival: "St Pancras International",
            stops: [
                Stop(id: "russell", name: "Russell Square", job: "Catch the crawler", game: .dash, care: .play, done: "Top speed on grass: alarming.", km: 2.3),
                Stop(id: "museum", name: "the British Museum", job: "Settle the baby before the guards do", game: .rock, care: .rock, done: "Two million years of history. Slept through all of it.", km: 2.4),
                Stop(id: "lincolns", name: "Lincoln's Inn Fields", job: "Get cake into the birthday person", game: .bottle, care: .feed, done: "Happy birthday. There is icing in the hood.", km: 2.6),
            ], start: 675, bath: 1050,
            decay: [.food: 0.24, .happiness: 0.14, .comfort: 0.17, .rest: 0.16, .cleanliness: 0.18, .warmth: 0.06, .fun: 0.24],
            weather: [.sun, .wind, .rain], outfit: "Whatever was on the radiator.",
            finale: "One year. He cried. She offered him a rusk she had already eaten.", slots: 7),
        Episode(id: 5, title: "Shoes", age: "12 to 18 months", months: 16,
            blurb: "The baby can walk. In London. In any direction except yours.",
            change: "Wants to walk. Slowly. The other way. Every leaf must be inspected.",
            pram: "Folding buggy, mostly carrying coats", arrival: "London Blackfriars",
            stops: [
                Stop(id: "tower", name: "the Tower of London", job: "Hold on to the hat. And the child", game: .grip, care: nil, done: "The ravens looked at us with professional interest.", km: 2.6),
                Stop(id: "towerbridge", name: "Tower Bridge", job: "Cross it on foot. On very small feet", game: .dash, care: .play, done: "244 metres. Eleven stops. Nine leaves.", km: 2.2),
                Stop(id: "potters", name: "Potters Fields", job: "A nappy change for somebody who can now run", game: .nappy, care: .change, done: "Done on the move, like a pit stop with screaming.", km: 2.4),
            ], start: 665, bath: 1050,
            decay: [.food: 0.24, .happiness: 0.16, .comfort: 0.13, .rest: 0.15, .cleanliness: 0.14, .warmth: 0.06, .fun: 0.24],
            weather: [.wind, .rain, .cloud], outfit: "Gilet, no shirt under it that he will discuss.",
            finale: "She held his finger the whole way across. He has never walked so slowly. He would not mind doing it again.", slots: 7),
        Episode(id: 6, title: "No", age: "18 to 24 months", months: 23,
            blurb: "The baby has learned a word. It is the only one that matters.",
            change: "Has opinions, a potty and a favourite cup, which is at home.",
            pram: "Buggy. She will not sit in it", arrival: "Farringdon",
            stops: [
                Stop(id: "embankment", name: "Embankment Gardens", job: "Offer a snack. Any snack. Please", game: .catching, care: .feed, done: "No. No. No. Yes. She meant the wrapper.", km: 2.5),
                Stop(id: "palace", name: "Buckingham Palace", job: "Ride out a tantrum with dignity", game: .rock, care: .rock, done: "A guard moved one eyebrow. In solidarity.", km: 2.6),
                Stop(id: "serpentine", name: "the Serpentine", job: "One last photo, all by herself", game: .photo, care: nil, done: "She looked at the camera. Then she held out her hand.", km: 2.6),
            ], start: 675, bath: 1050,
            decay: [.food: 0.24, .happiness: 0.20, .comfort: 0.12, .rest: 0.14, .cleanliness: 0.12, .warmth: 0.06, .fun: 0.24],
            weather: [.sun, .cold, .rain], outfit: "The gilet has retired. The gilet has un-retired.",
            finale: "She walked the last bit home. He pushed an empty pram, and did not say anything for a while.", slots: 7),
    ]
    public static func episode(_ n: Int) -> Episode { episodes[max(0, min(episodes.count - 1, n - 1))] }
}
