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
            blurb:
                "Your first day out, just the two of you. You've made a plan. You've laminated it. She's been sick on it. That's why you laminated it.",
            change: "Smiles back when you smile. Coos. Holds one finger very tightly.",
            pram: "Carrycot", arrival: "London Blackfriars",
            stops: [
                Stop(
                    id: "bankside", name: "Bankside", job: "Give the baby a feed by the river", game: .bottle, care: .feed,
                    done:
                        "Fed under the big brick chimney. She didn't look away from you once. Nor did a seagull, but that was about your sandwich.",
                    km: 2.4),
                Stop(
                    id: "borough", name: "Borough", job: "Get one photo with everybody's eyes open", game: .photo, care: nil,
                    done: "Forty-one photos. One has everybody's eyes open. In that one, you're facing the wrong way.", km: 2.4),
                Stop(
                    id: "londonbridge", name: "the river by London Bridge", job: "Rock the baby to sleep by the water",
                    game: .rock, care: .rock, done: "Fast asleep. You did that! You tried to tell a seagull, but in a whisper.",
                    km: 2.5)
            ], start: 645, bath: 1050,
            decay: [.food: 0.36, .happiness: 0.10, .comfort: 0.10, .rest: 0.24, .cleanliness: 0.20, .warmth: 0.05, .fun: 0.05],
            weather: [.sun, .cloud], outfit: "Ironed shirt, smart gilet. This is the last time we'll see them together.",
            finale: "She slept through the best view in London. You watched her instead.", slots: 6),
        Episode(
            id: 2, title: "What's That?", age: "3 to 6 months", months: 5,
            blurb:
                "She's discovered her hands. She's very pleased with them. Today there are stairs, too, so we'll be asking to borrow somebody else's.",
            change: "Laughs out loud. Reaches for everything. Drops it to see what happens.",
            pram: "Carrycot, nearly too small", arrival: "West Hampstead",
            stops: [
                Stop(
                    id: "stjohnswood", name: "St John's Wood", job: "Rescue the toys the baby is throwing", game: .catching,
                    care: .play, done: "A lovely lady brought the giraffe back. Twice. The third time, she just stayed.", km: 2.4),
                Stop(
                    id: "zoogates", name: "the zoo gates", job: "Introduce the baby to a pigeon", game: .photo, care: nil,
                    done: "All those lions next door, and she fell for a pigeon. You've promised to write to it.", km: 2.4),
                Stop(
                    id: "regents", name: "Regent's Park", job: "Feed a baby who would rather look at a dog", game: .bottle,
                    care: .feed, done: "Three sips, one dog, four sips. The dog had a lovely time as well.", km: 2.5)
            ], start: 660, bath: 1050,
            decay: [.food: 0.30, .happiness: 0.12, .comfort: 0.09, .rest: 0.21, .cleanliness: 0.18, .warmth: 0.05, .fun: 0.18],
            weather: [.cloud, .wind, .sun], outfit: "Second-best shirt. One mystery stain. It's shaped a bit like Wales.",
            finale: "Her first real laugh, at a pigeon. You did pigeon noises all the way home. A pigeon got on at Kentish Town.",
            slots: 6),
        Episode(
            id: 3, title: "Carrots Everywhere", age: "6 to 9 months", months: 8,
            blurb: "She's trying real food! You're wearing a white shirt. One of these was a mistake.",
            change: "Sits up by herself. Feeds herself, roughly. Says da-da-da to a lamp post.",
            pram: "Seat up. A bigger view", arrival: "St Pancras International",
            stops: [
                Stop(
                    id: "stpancras", name: "St Pancras", job: "One dignified photo under the red brick towers", game: .photo,
                    care: nil, done: "All that grand architecture, and she's licking the pushchair. Best thing in the picture.",
                    km: 2.2),
                Stop(
                    id: "kingscross", name: "King's Cross", job: "Change the baby. Anywhere at all", game: .nappy, care: .change,
                    done:
                        "Mat down, one hand on her, done in five minutes. A busker played you a fanfare. You bowed. You shouldn't have bowed.",
                    km: 2.4),
                Stop(
                    id: "exmouth", name: "Exmouth Market", job: "Lunch. Catch the carrots", game: .catching, care: .feed,
                    done:
                        "She loved it. She got nearly one whole carrot in. The shirt had the rest, and it's never looked better.",
                    km: 2.7)
            ], start: 660, bath: 1050,
            decay: [.food: 0.27, .happiness: 0.11, .comfort: 0.15, .rest: 0.18, .cleanliness: 0.24, .warmth: 0.05, .fun: 0.15],
            weather: [.cloud, .rain, .cold], outfit: "White shirt. A brave man.",
            finale: "You finished her leftovers on a bench. Cold carrot, one bite taken. Five stars.", slots: 6),
        Episode(
            id: 4, title: "On the Move", age: "9 to 12 months", months: 11,
            blurb: "It's nearly her birthday. The guest of honour has learned to crawl, and she'd like to leave.",
            change: "Crawls. Pulls herself up on anything. Says dada, and means him.",
            pram: "Lighter pushchair, tighter straps", arrival: "West Hampstead",
            stops: [
                Stop(
                    id: "primrose", name: "Primrose Hill", job: "Catch the crawler", game: .dash, care: .play,
                    done: "She's quick! You crawled beside her the whole way. She won. You've asked for a rematch.", km: 2.5),
                Stop(
                    id: "russell", name: "Russell Square", job: "Picnic for the birthday person", game: .bottle, care: .feed,
                    done: "Happy nearly birthday. There's banana in the hood.", km: 2.8),
                Stop(
                    id: "museum", name: "the museum steps", job: "Settle the baby before the echo does", game: .rock, care: .rock,
                    done: "Two million years of history, and she slept through every one of them.", km: 2.3)
            ], start: 675, bath: 1050,
            decay: [.food: 0.24, .happiness: 0.14, .comfort: 0.17, .rest: 0.16, .cleanliness: 0.18, .warmth: 0.06, .fun: 0.24],
            weather: [.sun, .wind, .cloud], outfit: "Whatever was clean. It wasn't clean. It was nearest.",
            finale:
                "Nearly a year. You had a little cry. She gave you her rusk. It had already been eaten, but it's the thought that counts.",
            slots: 7),
        Episode(
            id: 5, title: "Shoes", age: "12 to 18 months", months: 16,
            blurb: "She can walk! Hold hands, and see London at her speed. You'll be spending twenty minutes with a drain.",
            change: "Walks. About ten words, and one of them is no. Waves at every bus.",
            pram: "Folding buggy, mostly carrying coats", arrival: "Farringdon",
            stops: [
                Stop(
                    id: "covent", name: "Covent Garden", job: "Walk across it. On very small feet", game: .dash, care: .play,
                    done:
                        "Hand in hand all the way. Eleven stops, nine leaves and a stick she'd like you to carry until you're old.",
                    km: 2.5),
                Stop(
                    id: "trafalgar", name: "Trafalgar Square", job: "Hold on to that hat", game: .grip, care: nil,
                    done: "One hat, one happy child. You held on to both. Your own hat's in Kent.", km: 2.2),
                Stop(
                    id: "stjames", name: "St James's Park", job: "A nappy change for somebody who can now run", game: .nappy,
                    care: .change,
                    done: "Mat down on the grass, and all done. The ducks gave you some privacy. Most of the ducks.", km: 2.5)
            ], start: 665, bath: 1050,
            decay: [.food: 0.24, .happiness: 0.16, .comfort: 0.13, .rest: 0.15, .cleanliness: 0.14, .warmth: 0.06, .fun: 0.24],
            weather: [.wind, .rain, .cloud], outfit: "The good gilet. There's a raisin in the pocket. Nobody knows since when.",
            finale:
                "She held your finger the whole way. Three snails overtook you. You'd do it all again.",
            slots: 7),
        Episode(
            id: 6, title: "No", age: "18 to 24 months", months: 23,
            blurb: "Nearly two, and she knows her own mind. It's no. The answer's no.",
            change: "Runs. Puts two words together. Has very big feelings, and nowhere to put them.",
            pram: "Buggy. She won't sit in it", arrival: "West Hampstead",
            stops: [
                Stop(
                    id: "hampstead", name: "Hampstead", job: "Find a snack she fancies", game: .catching, care: .feed,
                    done: "No. No. No. Yes! She wanted the one you're eating.", km: 2.5),
                Stop(
                    id: "ponds", name: "the Heath ponds", job: "Big feelings. Stay close until they pass", game: .rock,
                    care: .rock,
                    done: "You didn't have to fix it. You stayed. It was about a sock, in the end. It's often a sock.", km: 2.5),
                Stop(
                    id: "hilltop", name: "the top of the Heath", job: "One last photo, standing all by herself", game: .photo,
                    care: nil,
                    done: "All of London behind her. She looked at you, and held out her hand.", km: 2.6)
            ], start: 675, bath: 1050,
            decay: [.food: 0.24, .happiness: 0.20, .comfort: 0.12, .rest: 0.14, .cleanliness: 0.12, .warmth: 0.06, .fun: 0.24],
            weather: [.sun, .cold, .cloud], outfit: "The trusty gilet. It's mostly snacks now.",
            finale: "She walked the last bit home, holding your hand. Look how far you've both come.", slots: 7),
        Episode(
            id: 7, title: "Teapot Green", age: "Two and a bit", months: 30,
            blurb:
                "One last day out. There's a playground she's heard about from a boy called Rufus. It isn't on any map. Rufus is two.",
            change: "Runs everywhere. Asks why. Isn't listening to the answer.",
            pram: "Buggy. It carries the coats now", arrival: "London Blackfriars",
            stops: [
                Stop(
                    id: "southken", name: "South Kensington", job: "Lunch on a bench, cut the right way", game: .catching,
                    care: .feed,
                    done: "She wanted squares. You cut squares. She wanted triangles. You cut triangles. She wanted it whole.",
                    km: 2.4),
                Stop(
                    id: "roundhall", name: "the big round hall", job: "The potty. Now. Right now", game: .dash, care: .change,
                    done: "She did it! On the potty! You cheered. A coach party cheered. Somebody inside played a trumpet.",
                    km: 2.5),
                Stop(
                    id: "green", name: "Teapot Green", job: "Let her run. Stay close. Bring rice cakes", game: .catching,
                    care: nil,
                    done:
                        "She fell asleep on your shoulder before the gate had shut. You carried her, and pushed an empty pram. You'd forgotten how light it is.",
                    km: 2.5)
            ], start: 665, bath: 1050,
            decay: [.food: 0.24, .happiness: 0.16, .comfort: 0.12, .rest: 0.13, .cleanliness: 0.11, .warmth: 0.06, .fun: 0.24],
            weather: [.sun, .cloud], outfit: "A clean shirt! It lasted until the front door.",
            finale:
                "She doesn't need the pram much now. You still packed eleven muslins. She's asked to go again tomorrow. So have you.",
            slots: 7)
    ]
    /// Small errands for the days with no plan. Each is one place and one little game.
    public static let errands: [Stop] = [
        Stop(
            id: "southbank", name: "the South Bank", job: "A riverside feed", game: .bottle, care: .feed,
            done: "Fed and burped, to a round of applause. The applause was for a juggler. You took it anyway.", km: 0),
        Stop(
            id: "parliament", name: "Parliament Square", job: "One photo with the big clock in it", game: .photo, care: nil,
            done: "What a clock! It's enormous, it's right behind you, and you still asked somebody the time.", km: 0),
        Stop(
            id: "soho", name: "Soho Square", job: "Rock her to sleep. In Soho", game: .rock, care: .rock,
            done: "Asleep, in Soho, at two in the afternoon. She's not the first.", km: 0),
        Stop(
            id: "stpauls", name: "the great dome", job: "Rescue the toys from the steps", game: .catching, care: .play,
            done: "Bounce. Bounce. Bounce. She'd like it noted that the echo was her best work.", km: 0),
        Stop(
            id: "lincolns", name: "Lincoln's Inn Fields", job: "Ask somebody for a hand on the steps", game: .ask,
            care: nil,
            done: "A barrister took the front. She had no objection.", km: 0),
        Stop(
            id: "tower", name: "Tower Hill", job: "Hold on to the umbrella", game: .grip, care: nil,
            done: "That fortress has stood for nine hundred years. Your umbrella managed nine minutes. You held on beautifully.",
            km: 0),
        Stop(
            id: "towerbridge", name: "the bridge that opens", job: "Mind the puddles, both sides", game: .dash, care: .play,
            done: "Safely across! It opens in the middle, you know. You told her quite a lot about it.", km: 0),
        Stop(
            id: "potters", name: "Potters Fields", job: "The fastest nappy in the south", game: .nappy, care: .change,
            done: "A personal best! You told a jogger. The jogger told you theirs. Yours was better.", km: 0),
        Stop(
            id: "serpentine", name: "the Serpentine", job: "Down to the water, one bump at a time", game: .bump, care: nil,
            done: "Slow and steady, straps on. Nine ducks watched. You could feel them scoring it.", km: 0),
        Stop(
            id: "palace", name: "the palace gates", job: "A very formal photo", game: .photo, care: nil,
            done: "She did the wave. The slow one. Forty tourists took her picture.", km: 0),
        Stop(
            id: "embankment", name: "Embankment Gardens", job: "A quiet feed among the tulips", game: .bottle, care: .feed,
            done: "Ten whole minutes sitting down. You'd forgotten chairs could do that.", km: 0)
    ]
    public static func episode(_ n: Int) -> Episode { episodes[max(0, min(episodes.count - 1, n - 1))] }
}
