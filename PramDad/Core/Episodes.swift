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
            blurb: "Your first day out, just the two of you. You've made a plan. You've even laminated it.",
            change: "Smiles back when you smile. Coos. Holds one finger very tightly.",
            pram: "Carrycot", arrival: "London Blackfriars",
            stops: [
                Stop(
                    id: "bankside", name: "Bankside", job: "Give the baby a feed by the river", game: .bottle, care: .feed,
                    done: "Fed under the big brick chimney. She didn't look away from you once.", km: 2.4),
                Stop(
                    id: "borough", name: "Borough", job: "Get one photo with everybody's eyes open", game: .photo, care: nil,
                    done: "Forty-one photos, and one with everybody's eyes open. It's a keeper.", km: 2.4),
                Stop(
                    id: "londonbridge", name: "the river by London Bridge", job: "Rock the baby to sleep by the water",
                    game: .rock, care: .rock, done: "Fast asleep. You worked it out, all on your own.", km: 2.5)
            ], start: 645, bath: 1050,
            decay: [.food: 0.36, .happiness: 0.10, .comfort: 0.10, .rest: 0.24, .cleanliness: 0.20, .warmth: 0.05, .fun: 0.05],
            weather: [.sun, .cloud], outfit: "Ironed shirt, smart gilet, a few butterflies.",
            finale: "She slept through the best view in London. You watched her instead.", slots: 6),
        Episode(
            id: 2, title: "What's That?", age: "3 to 6 months", months: 5,
            blurb: "She's discovered hands, animals and dropping things. Today there are stairs, too. We'll ask for help.",
            change: "Laughs out loud. Reaches for everything. Drops it to see what happens.",
            pram: "Carrycot, nearly too small", arrival: "West Hampstead",
            stops: [
                Stop(
                    id: "stjohnswood", name: "St John's Wood", job: "Rescue the toys the baby is throwing", game: .catching,
                    care: .play, done: "A lovely lady brought the giraffe back. Twice.", km: 2.4),
                Stop(
                    id: "zoogates", name: "the zoo gates", job: "Introduce the baby to a pigeon", game: .photo, care: nil,
                    done: "All those lions, and she fell for a pigeon.", km: 2.4),
                Stop(
                    id: "regents", name: "Regent's Park", job: "Feed a baby who would rather look at a dog", game: .bottle,
                    care: .feed, done: "Three sips, one dog, four sips. She got there, and so did you.", km: 2.5)
            ], start: 660, bath: 1050,
            decay: [.food: 0.30, .happiness: 0.12, .comfort: 0.09, .rest: 0.21, .cleanliness: 0.18, .warmth: 0.05, .fun: 0.18],
            weather: [.cloud, .wind, .sun], outfit: "Second-best shirt. One mystery stain, worn with pride.",
            finale: "Her first real laugh, at a pigeon. You did pigeon noises all the way home.", slots: 6),
        Episode(
            id: 3, title: "Carrots Everywhere", age: "6 to 9 months", months: 8,
            blurb: "She's trying real food! You're wearing a white shirt. We all learn somehow.",
            change: "Sits up by herself. Feeds herself, roughly. Says da-da-da to a lamp post.",
            pram: "Seat up. A bigger view", arrival: "St Pancras International",
            stops: [
                Stop(
                    id: "stpancras", name: "St Pancras", job: "One dignified photo under the red brick towers", game: .photo,
                    care: nil, done: "All that grand architecture, and she's the best thing in the picture.", km: 2.2),
                Stop(
                    id: "kingscross", name: "King's Cross", job: "Change the baby. Anywhere at all", game: .nappy, care: .change,
                    done: "Mat down, one hand on her, done in five minutes. A busker played you a fanfare.", km: 2.4),
                Stop(
                    id: "exmouth", name: "Exmouth Market", job: "Lunch. Catch the carrots", game: .catching, care: .feed,
                    done: "She loved it. The shirt's orange now, and it suits you.", km: 2.7)
            ], start: 660, bath: 1050,
            decay: [.food: 0.27, .happiness: 0.11, .comfort: 0.15, .rest: 0.18, .cleanliness: 0.24, .warmth: 0.05, .fun: 0.15],
            weather: [.cloud, .rain, .cold], outfit: "White shirt. Brave choice.",
            finale: "You shared her leftovers on a bench. Best lunch of the week.", slots: 6),
        Episode(
            id: 4, title: "On the Move", age: "9 to 12 months", months: 11,
            blurb: "It's nearly her birthday, and the guest of honour has learned to crawl.",
            change: "Crawls. Pulls herself up on anything. Says dada, and means him.",
            pram: "Lighter pushchair, tighter straps", arrival: "West Hampstead",
            stops: [
                Stop(
                    id: "primrose", name: "Primrose Hill", job: "Catch the crawler", game: .dash, care: .play,
                    done: "She's quick! You stayed right beside her all the way.", km: 2.5),
                Stop(
                    id: "russell", name: "Russell Square", job: "Picnic for the birthday person", game: .bottle, care: .feed,
                    done: "Happy nearly birthday. There's banana in the hood.", km: 2.8),
                Stop(
                    id: "museum", name: "the museum steps", job: "Settle the baby before the echo does", game: .rock, care: .rock,
                    done: "Two million years of history, and one very peaceful baby.", km: 2.3)
            ], start: 675, bath: 1050,
            decay: [.food: 0.24, .happiness: 0.14, .comfort: 0.17, .rest: 0.16, .cleanliness: 0.18, .warmth: 0.06, .fun: 0.24],
            weather: [.sun, .wind, .cloud], outfit: "Whatever was clean. Good enough is good enough.",
            finale: "Nearly a year. You had a little cry. She shared her rusk with you.", slots: 7),
        Episode(
            id: 5, title: "Shoes", age: "12 to 18 months", months: 16,
            blurb: "She can walk! Hold hands, take your time and see London at her speed.",
            change: "Walks. About ten words, and one of them is no. Waves at every bus.",
            pram: "Folding buggy, mostly carrying coats", arrival: "Farringdon",
            stops: [
                Stop(
                    id: "covent", name: "Covent Garden", job: "Walk across it. On very small feet", game: .dash, care: .play,
                    done: "Hand in hand all the way. Eleven stops, nine leaves and a wave from a juggler.", km: 2.5),
                Stop(
                    id: "trafalgar", name: "Trafalgar Square", job: "Hold on to that hat", game: .grip, care: nil,
                    done: "One hat and one happy child. You held on to both.", km: 2.2),
                Stop(
                    id: "stjames", name: "St James's Park", job: "A nappy change for somebody who can now run", game: .nappy,
                    care: .change, done: "Mat down on the grass, and all done. She waved to the ducks.", km: 2.5)
            ], start: 665, bath: 1050,
            decay: [.food: 0.24, .happiness: 0.16, .comfort: 0.13, .rest: 0.15, .cleanliness: 0.14, .warmth: 0.06, .fun: 0.24],
            weather: [.wind, .rain, .cloud], outfit: "The good gilet. There's a raisin in the pocket, just in case.",
            finale:
                "She held your finger the whole way. You've never walked so slowly, and you'd do it all again.",
            slots: 7),
        Episode(
            id: 6, title: "No", age: "18 to 24 months", months: 23,
            blurb: "Nearly two, and she knows her own mind. You're learning to listen.",
            change: "Runs. Puts two words together. Has very big feelings, and nowhere to put them.",
            pram: "Buggy. She won't sit in it", arrival: "West Hampstead",
            stops: [
                Stop(
                    id: "hampstead", name: "Hampstead", job: "Find a snack she fancies", game: .catching, care: .feed,
                    done: "No. No. No. Yes! You waited, and she came round.", km: 2.5),
                Stop(
                    id: "ponds", name: "the Heath ponds", job: "Big feelings. Stay close until they pass", game: .rock,
                    care: .rock, done: "You didn't have to fix it. You stayed. That's what she needed.", km: 2.5),
                Stop(
                    id: "hilltop", name: "the top of the Heath", job: "One last photo, standing all by herself", game: .photo,
                    care: nil,
                    done: "All of London behind her. She looked at you, and held out her hand.", km: 2.6)
            ], start: 675, bath: 1050,
            decay: [.food: 0.24, .happiness: 0.20, .comfort: 0.12, .rest: 0.14, .cleanliness: 0.12, .warmth: 0.06, .fun: 0.24],
            weather: [.sun, .cold, .cloud], outfit: "The trusty gilet. It's been there for all of it.",
            finale: "She walked the last bit home, holding your hand. Look how far you've both come.", slots: 7)
    ]
    /// Small errands for the days with no plan. Each is one place and one little game.
    public static let errands: [Stop] = [
        Stop(
            id: "southbank", name: "the South Bank", job: "A riverside feed", game: .bottle, care: .feed,
            done: "Fed, burped and serenaded by a busker.", km: 0),
        Stop(
            id: "parliament", name: "Parliament Square", job: "One photo with the big clock in it", game: .photo, care: nil,
            done: "What a clock! And what a smile.", km: 0),
        Stop(
            id: "soho", name: "Soho Square", job: "Rock her to sleep. In Soho", game: .rock, care: .rock,
            done: "She drifted off, right in the middle of it all. Well done, you.", km: 0),
        Stop(
            id: "stpauls", name: "the great dome", job: "Rescue the toys from the steps", game: .catching, care: .play,
            done: "Bounce, bounce, bounce. All back in the bag, safe and sound.", km: 0),
        Stop(
            id: "lincolns", name: "Lincoln's Inn Fields", job: "Ask somebody for a hand on the steps", game: .ask,
            care: nil,
            done: "A barrister took the front. All you had to do was ask.", km: 0),
        Stop(
            id: "tower", name: "Tower Hill", job: "Hold on to the umbrella", game: .grip, care: nil,
            done: "Nine hundred years of history, and one dad who held on tight.", km: 0),
        Stop(
            id: "towerbridge", name: "the bridge that opens", job: "Mind the puddles, both sides", game: .dash, care: .play,
            done: "Safely across, both of you. What a view!", km: 0),
        Stop(
            id: "potters", name: "Potters Fields", job: "The fastest nappy in the south", game: .nappy, care: .change,
            done: "A personal best! You told a jogger. They were thrilled for you.", km: 0),
        Stop(
            id: "serpentine", name: "the Serpentine", job: "Down to the water, one bump at a time", game: .bump, care: nil,
            done: "Slow and steady, straps on. The ducks came to say hello.", km: 0),
        Stop(
            id: "palace", name: "the palace gates", job: "A very formal photo", game: .photo, care: nil,
            done: "She waved at everybody. Lots of people waved back.", km: 0),
        Stop(
            id: "embankment", name: "Embankment Gardens", job: "A quiet feed among the tulips", game: .bottle, care: .feed,
            done: "Ten whole minutes sitting down together. Bliss.", km: 0)
    ]
    public static func episode(_ n: Int) -> Episode { episodes[max(0, min(episodes.count - 1, n - 1))] }
}
