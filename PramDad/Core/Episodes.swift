import Foundation

public struct Stop: Codable, Equatable {
    public let id: String  // the key in places-osm.json
    public let name: String
    public let job: String  // what to do there
    public let game: Game
    public let care: Care?  // what the job counts as
    public let done: String  // what Dad says afterwards
    public let km: Double  // walk to it from the last place, the scenic way
}

public struct Episode: Codable, Equatable, Identifiable {
    public let id: Int
    public let title: String
    public let age: String
    public let months: Double
    public let blurb: String
    public let change: String  // what is new about the baby
    public let pram: String
    public let arrival: String
    public let stops: [Stop]
    public let start: Int, bath: Int  // minutes after midnight
    public let decay: [Need: Double]  // lost a minute
    public let weather: [Weather]
    public let outfit: String
    public let finale: String
    public let slots: Int  // room in the bag
}

public enum Story {
    public static let episodes: [Episode] = [
        Episode(
            id: 1, title: "The Fourth Trimester", age: "0 to 3 months", months: 2,
            blurb: "First day out, just the two of them. Dad has laminated a plan. The baby cannot read.",
            change: "Smiles back when you smile. Coos. Holds one finger very tightly.",
            pram: "Carrycot", arrival: "London Blackfriars",
            stops: [
                Stop(
                    id: "bankside", name: "Bankside", job: "Give the baby a feed by the river", game: .bottle, care: .feed,
                    done: "Fed under the big brick chimney. She did not look away from him once.", km: 2.4),
                Stop(
                    id: "borough", name: "Borough", job: "Get one photo with everybody's eyes open", game: .photo, care: nil,
                    done: "Forty-one photos. Eyes open in one. His.", km: 2.4),
                Stop(
                    id: "londonbridge", name: "the river by London Bridge", job: "Rock the baby to sleep by the water",
                    game: .rock, care: .rock, done: "Asleep. Nobody breathe. Not even you, seagull.", km: 2.5)
            ], start: 645, bath: 1050,
            decay: [.food: 0.36, .happiness: 0.10, .comfort: 0.10, .rest: 0.24, .cleanliness: 0.20, .warmth: 0.05, .fun: 0.05],
            weather: [.sun, .cloud], outfit: "Ironed shirt, smart gilet. Innocence.",
            finale: "She slept through the best view in London. He watched her instead.", slots: 6),
        Episode(
            id: 2, title: "What's That?", age: "3 to 6 months", months: 5,
            blurb: "The baby has discovered hands, animals and gravity. Mostly gravity. Today there are stairs, too.",
            change: "Laughs out loud. Reaches for everything. Drops it to see what happens.",
            pram: "Carrycot, nearly too small", arrival: "West Hampstead",
            stops: [
                Stop(
                    id: "stjohnswood", name: "St John's Wood", job: "Rescue the toys the baby is throwing", game: .catching,
                    care: .play, done: "A very smart lady returned the giraffe. Twice.", km: 2.4),
                Stop(
                    id: "zoogates", name: "the zoo gates", job: "Introduce the baby to a pigeon", game: .photo, care: nil,
                    done: "All those lions, and she wanted the pigeon. A respectful draw.", km: 2.4),
                Stop(
                    id: "regents", name: "Regent's Park", job: "Feed a baby who would rather look at a dog", game: .bottle,
                    care: .feed, done: "Three sips, one dog, four sips. That is a meal.", km: 2.5)
            ], start: 660, bath: 1050,
            decay: [.food: 0.30, .happiness: 0.12, .comfort: 0.09, .rest: 0.21, .cleanliness: 0.18, .warmth: 0.05, .fun: 0.18],
            weather: [.cloud, .wind, .sun], outfit: "Second-best shirt. One mystery stain.",
            finale: "First real laugh. At a pigeon. He did pigeon noises all the way home.", slots: 6),
        Episode(
            id: 3, title: "Carrots Everywhere", age: "6 to 9 months", months: 8,
            blurb: "Solid food. Dad has chosen today to wear a white shirt.",
            change: "Sits up by herself. Feeds herself, roughly. Says da-da-da to a lamp post.",
            pram: "Seat up. A bigger view", arrival: "St Pancras International",
            stops: [
                Stop(
                    id: "stpancras", name: "St Pancras", job: "One dignified photo under the red brick towers", game: .photo,
                    care: nil, done: "All that architecture, and a baby licking a pushchair.", km: 2.2),
                Stop(
                    id: "kingscross", name: "King's Cross", job: "Change the baby. Anywhere at all", game: .nappy, care: .change,
                    done: "Behind a bench, in under five minutes. A busker played something triumphant.", km: 2.4),
                Stop(
                    id: "exmouth", name: "Exmouth Market", job: "Lunch. Catch the carrots", game: .catching, care: .feed,
                    done: "The shirt is orange now. It was always orange.", km: 2.7)
            ], start: 660, bath: 1050,
            decay: [.food: 0.27, .happiness: 0.11, .comfort: 0.15, .rest: 0.18, .cleanliness: 0.24, .warmth: 0.05, .fun: 0.15],
            weather: [.cloud, .rain, .cold], outfit: "White shirt. Why.",
            finale: "He ate the baby's leftovers standing up. It was the best meal of the week.", slots: 6),
        Episode(
            id: 4, title: "On the Move", age: "9 to 12 months", months: 11,
            blurb: "It is nearly her birthday. The guest of honour has learned to crawl.",
            change: "Crawls. Pulls herself up on anything. Says dada, and means him.",
            pram: "Lighter pushchair, tighter straps", arrival: "West Hampstead",
            stops: [
                Stop(
                    id: "primrose", name: "Primrose Hill", job: "Catch the crawler", game: .dash, care: .play,
                    done: "Top speed on grass: alarming.", km: 2.5),
                Stop(
                    id: "russell", name: "Russell Square", job: "Picnic for the birthday person", game: .bottle, care: .feed,
                    done: "Happy nearly birthday. There is banana in the hood.", km: 2.8),
                Stop(
                    id: "museum", name: "the museum steps", job: "Settle the baby before the echo does", game: .rock, care: .rock,
                    done: "Two million years of history. Slept through all of it. So did he, for a minute.", km: 2.3)
            ], start: 675, bath: 1050,
            decay: [.food: 0.24, .happiness: 0.14, .comfort: 0.17, .rest: 0.16, .cleanliness: 0.18, .warmth: 0.06, .fun: 0.24],
            weather: [.sun, .wind, .cloud], outfit: "Whatever was on the radiator.",
            finale: "Nearly a year. He cried a bit. She offered him a rusk she had already eaten.", slots: 7),
        Episode(
            id: 5, title: "Shoes", age: "12 to 18 months", months: 16,
            blurb: "The baby can walk. In London. In any direction except yours.",
            change: "Walks. About ten words, and one of them is no. Waves at every bus.",
            pram: "Folding buggy, mostly carrying coats", arrival: "Farringdon",
            stops: [
                Stop(
                    id: "covent", name: "Covent Garden", job: "Walk across it. On very small feet", game: .dash, care: .play,
                    done: "Eleven stops. Nine leaves. The street performer waved first.", km: 2.5),
                Stop(
                    id: "trafalgar", name: "Trafalgar Square", job: "Hold on to the hat. And the child", game: .grip, care: nil,
                    done: "One hat. One child. Both present. A good day by any measure.", km: 2.2),
                Stop(
                    id: "stjames", name: "St James's Park", job: "A nappy change for somebody who can now run", game: .nappy,
                    care: .change, done: "Done on the move. She waved to the ducks. He let her.", km: 2.5)
            ], start: 665, bath: 1050,
            decay: [.food: 0.24, .happiness: 0.16, .comfort: 0.13, .rest: 0.15, .cleanliness: 0.14, .warmth: 0.06, .fun: 0.24],
            weather: [.wind, .rain, .cloud], outfit: "The good gilet. There is a raisin in it.",
            finale:
                "She held his finger the whole way round the lake. He has never walked so slowly. He would not mind doing it again.",
            slots: 7),
        Episode(
            id: 6, title: "No", age: "18 to 24 months", months: 23,
            blurb: "Nearly two. She knows exactly what she wants. It has changed since you started reading this.",
            change: "Runs. Puts two words together. Has very big feelings, and nowhere to put them.",
            pram: "Buggy. She will not sit in it", arrival: "West Hampstead",
            stops: [
                Stop(
                    id: "hampstead", name: "Hampstead", job: "Offer a snack. Any snack. Please", game: .catching, care: .feed,
                    done: "No. No. No. Yes. She meant the wrapper.", km: 2.5),
                Stop(
                    id: "ponds", name: "the Heath ponds", job: "Big feelings. Stay close until they pass", game: .rock,
                    care: .rock, done: "He did not fix it. He just stayed. That was the whole job.", km: 2.5),
                Stop(
                    id: "hilltop", name: "the top of the Heath", job: "One last photo, all by herself", game: .photo, care: nil,
                    done: "All of London behind her. She looked at the camera. Then she held out her hand.", km: 2.6)
            ], start: 675, bath: 1050,
            decay: [.food: 0.24, .happiness: 0.20, .comfort: 0.12, .rest: 0.14, .cleanliness: 0.12, .warmth: 0.06, .fun: 0.24],
            weather: [.sun, .cold, .cloud], outfit: "The gilet has retired. The gilet has un-retired.",
            finale: "She walked the last bit home. He pushed an empty pram, and did not say anything for a while.", slots: 7)
    ]
    /// Small errands for the days with no plan. Each is one place and one little game.
    public static let errands: [Stop] = [
        Stop(
            id: "southbank", name: "the South Bank", job: "A riverside feed", game: .bottle, care: .feed,
            done: "Fed, burped, admired by a busker.", km: 0),
        Stop(
            id: "parliament", name: "Parliament Square", job: "One photo with the big clock in it", game: .photo, care: nil,
            done: "It is a very good clock. It was right, too.", km: 0),
        Stop(
            id: "soho", name: "Soho Square", job: "Rock her to sleep. In Soho", game: .rock, care: .rock,
            done: "The quietest anybody has ever been here.", km: 0),
        Stop(
            id: "stpauls", name: "the great dome", job: "Rescue the toys from the steps", game: .catching, care: .play,
            done: "Bounce, bounce, bounce. A choir would have been less echoey.", km: 0),
        Stop(
            id: "lincolns", name: "Lincoln's Inn Fields", job: "Find your nerve and ask for a hand on the steps", game: .ask,
            care: nil,
            done: "A barrister took the front end. There is precedent.", km: 0),
        Stop(
            id: "tower", name: "Tower Hill", job: "Hold on to the umbrella", game: .grip, care: nil,
            done: "Nine hundred years old, that fortress. The umbrella is eleven.", km: 0),
        Stop(
            id: "towerbridge", name: "the bridge that opens", job: "Mind the puddles, both sides", game: .dash, care: .play,
            done: "Across, dry, triumphant. Now back again.", km: 0),
        Stop(
            id: "potters", name: "Potters Fields", job: "The fastest nappy in the south", game: .nappy, care: .change,
            done: "A personal best. Nobody to tell. You told a jogger.", km: 0),
        Stop(
            id: "serpentine", name: "the Serpentine", job: "Down to the water, one bump at a time", game: .bump, care: nil,
            done: "The ducks turned out to watch.", km: 0),
        Stop(
            id: "palace", name: "the palace gates", job: "A very formal photo", game: .photo, care: nil,
            done: "Nobody waved from the balcony. She waved anyway.", km: 0),
        Stop(
            id: "embankment", name: "Embankment Gardens", job: "A quiet feed among the tulips", game: .bottle, care: .feed,
            done: "Ten whole minutes sitting down. You could get used to this.", km: 0)
    ]
    public static func episode(_ n: Int) -> Episode { episodes[max(0, min(episodes.count - 1, n - 1))] }
}
