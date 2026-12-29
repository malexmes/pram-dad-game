import Foundation

/// Something goes wrong. It is always funny, never dangerous, and there is always a way out.
public struct Choice: Codable, Equatable, Identifiable {
    public let id: String
    public let label: String
    public let game: Game?  // played straight after the choice
    public let minutes: Int
    public let gain: [Need: Double]
    public let mood: Double  // Dad's morale
    public let needs: Item?  // greyed out without it
    public let kind: Bool  // a kindness given or received
    public let good: String  // how it goes
    public let bad: String
    init(
        _ id: String, _ label: String, game: Game? = nil, min: Int, _ gain: [Need: Double] = [:], mood: Double = 0,
        needs: Item? = nil, kind: Bool = false, good: String, bad: String = ""
    ) {
        self.id = id
        self.label = label
        self.game = game
        minutes = min
        self.gain = gain
        self.mood = mood
        self.needs = needs
        self.kind = kind
        self.good = good
        self.bad = bad.isEmpty ? good : bad
    }
}

public struct Spanner: Codable, Equatable, Identifiable {
    public enum Place: String, Codable { case street, walk, train, steps, nap }
    public let id: String
    public let title: String
    public let text: String
    public let hint: String  // the warning that comes first
    public let hurt: [Need: Double]
    public let place: Place
    public let from: Int, to: Int  // episodes it can turn up in
    public let choices: [Choice]
}

public enum Trouble {
    /// The star of the show. It happens once every day, and never near a changing table.
    public static func poo(table: Int, episode: Int) -> Spanner {
        let scale = [
            "a warning shot", "a statement", "a landslide", "a great escape", "a two-shoe incident",
            "announced, in public, by name"
        ][max(0, min(5, episode - 1))]
        return Spanner(
            id: "poo", title: "POO EXPLOSION",
            text:
                "A rumble. A pause. A proud smile. This one is \(scale). The nearest known changing table is \(table) metres away.",
            hint: "Silence. Suspicious silence.", hurt: [.cleanliness: 60, .comfort: 25, .happiness: 12], place: .street, from: 1,
            to: 6,
            choices: [
                Choice(
                    "table", "Run for the changing table", game: .dash, min: 12, [.cleanliness: 75, .comfort: 30], mood: 4,
                    good: "Clean, dry, smug. The baby, too.", bad: "You made it. Most of it made it with you."),
                Choice(
                    "bench", "Improvise on a bench", game: .nappy, min: 7, [.cleanliness: 62, .comfort: 18], mood: 2,
                    needs: .nappies, good: "Four minutes flat. A jogger saluted.",
                    bad: "It is on the bench. It is on the tote bag. It is on the plan."),
                Choice(
                    "parent", "Ask another parent", game: .ask, min: 9, [.cleanliness: 66, .comfort: 24], mood: 9, kind: true,
                    good:
                        "\"Oh, you poor thing. We have all been there.\" A mat, a light and a second pair of hands. All you had to do was ask."
                )
            ])
    }

    public static let steps = Spanner(
        id: "steps", title: "Steps",
        text:
            "Lots of them. No ramp, and no lift on our map. People are walking past. They are not unkind. They just have not been asked.",
        hint: "The pavement appears to be ending.", hurt: [:], place: .steps, from: 1, to: 6,
        choices: [
            Choice(
                "bump", "Bump down gently, one at a time", game: .bump, min: 4, [.comfort: 4, .fun: 8], mood: 3,
                good: "Bump. Bump. Bump. Giggling from the pram.", bad: "Bump. Bump. BUMP. A look from the pram."),
            Choice("ask", "Ask somebody for a hand", game: .ask, min: 3, [.happiness: 4], mood: 7, kind: true, good: "ask"),
            Choice(
                "round", "Go the long way round", min: 9, [.rest: 6], mood: -1,
                good: "Eight minutes longer. Zero drama. Very grown up.")
        ])
    /// Nobody offers, because nobody can read minds. Everybody says yes, because people are nice.
    public static let strangers = [
        "\"Course I can.\" A man with a cello. You carry the pram. He carries the cello. Nobody planned this well.",
        "\"Oh, bless. Which end?\" A nurse coming off nights takes the front wheels without breaking stride.",
        "Two teenagers lift it like it weighs nothing. \"No worries, boss.\" You are boss.",
        "\"Been there, mate.\" Another dad. A nod at the bottom. You both know.",
        "\"Mind the third step.\" A station cleaner, ninth pram today. The third step was indeed bad.",
        "She was running for a train. She stopped anyway. \"There is always another train.\""
    ]
    /// What comes out while Dad finds his nerve.
    public static let asking = [
        "Er.", "Sorry. Hello. Sorry.", "I wonder, um, if it is not too much...", "Could you possibly give me a hand?"
    ]

    public static let all: [Spanner] = [
        Spanner(
            id: "dummy", title: "Dummy down", text: "The dummy has left the pram. It bounced twice and stopped against a pigeon.",
            hint: "Ptoo.", hurt: [.comfort: 18, .happiness: 8], place: .street, from: 1, to: 4,
            choices: [
                Choice(
                    "spare", "Produce the spare", min: 1, [.comfort: 24], mood: 5, needs: .dummy,
                    good: "From the pocket, without looking. Like a magician."),
                Choice(
                    "chase", "Chase the original", game: .grip, min: 3, [.comfort: 18], mood: 1,
                    good: "Retrieved, wiped, returned. The pigeon let go first.",
                    bad: "Retrieved. Eventually. You and the pigeon are not on terms."),
                Choice(
                    "sing", "Sing instead", game: .rock, min: 3, [.comfort: 14, .fun: 8], mood: 2,
                    good: "All five verses. Somebody dropped 20p in the hood.",
                    bad: "You know two words of this song. You sang them both.")
            ]),
        Spanner(
            id: "phone", title: "Eyes up, Dad",
            text: "You stopped to check the map. Busy pavement, one hand on the pram, and a nice phone held out like a tray.",
            hint: "Phone out. Eyes down. Hm.", hurt: [:], place: .street, from: 1, to: 6,
            choices: [
                Choice(
                    "grip", "Hold on tight", game: .grip, min: 1, [:], mood: 5,
                    good: "Pocketed, zipped, patted twice. Eyes up. Hello, London.",
                    bad: "Juggled it. Three catches, one gasp, no cracks. Pocket. Now."),
                Choice(
                    "away", "Put it away and look at London", min: 3, [.fun: 6], mood: 2,
                    good: "No map, no problem. That church is definitely a church.")
            ]),
        Spanner(
            id: "awake", title: "So close", text: "Asleep. Finally. Then a man starts a leaf blower.",
            hint: "It is quiet. Too quiet.", hurt: [.rest: 22, .happiness: 8], place: .street, from: 1, to: 5,
            choices: [
                Choice(
                    "rock", "Rock like you mean it", game: .rock, min: 6, [.rest: 30], mood: 2,
                    good: "Down again. You will never move from this spot.", bad: "One eye open. Watching. Judging."),
                Choice(
                    "walk", "Keep walking, look at nobody", min: 9, [.rest: 22, .comfort: 5], mood: 0,
                    good: "Motion is medicine. For both of you.")
            ]),
        Spanner(
            id: "toy", title: "Man overboard",
            text: "The beloved toy is gone. It was here at the last corner. The lip has begun to wobble.",
            hint: "Something small hit the pavement.", hurt: [.happiness: 26, .fun: 12], place: .street, from: 2, to: 6,
            choices: [
                Choice(
                    "back", "Go back for it", game: .dash, min: 8, [.happiness: 34, .fun: 10], mood: 4,
                    good: "Found it on a wall. Some kind soul had propped it up and given it a leaf.",
                    bad: "Found it. In a puddle. It has seen things."),
                Choice(
                    "other", "Offer the reserve toy", min: 2, [.happiness: 18], mood: 1, needs: .toy,
                    good: "Accepted, under protest."),
                Choice(
                    "spoon", "Offer a wooden spoon", game: .catching, min: 3, [.happiness: 26, .fun: 14], mood: 2,
                    good: "Best toy ever. Cost 80p. Nobody knows why it was in the bag.",
                    bad: "Best toy ever. Now thrown at a cyclist.")
            ]),
        Spanner(
            id: "shower", title: "It was not going to rain",
            text: "It is raining. The forecast is on your phone, being wrong at you.", hint: "One drop. Then its friends.",
            hurt: [.warmth: 24, .comfort: 10], place: .street, from: 1, to: 6,
            choices: [
                Choice(
                    "cover", "Fit the rain cover", min: 2, [.warmth: 24, .comfort: 8], mood: 4, needs: .rainCover,
                    good: "Eleven poppers. All of them. In the right order. Nobody saw."),
                Choice(
                    "brolly", "Fight the umbrella", game: .grip, min: 4, [.warmth: 18, .fun: 8], mood: 1,
                    good: "One hand on the pram, one on the brolly. A dance, basically.",
                    bad: "The umbrella has gone to live with the seagulls."),
                Choice(
                    "shelter", "Shelter in a doorway", min: 11, [.warmth: 20, .happiness: 4], mood: 3, kind: true,
                    good: "Two builders, a lawyer and a dog. Everybody met the baby. The dog is called Kevin.")
            ]),
        Spanner(
            id: "granny", title: "Expert advice",
            text: "A lady has stopped you. The baby needs a hat, she says. The baby is wearing a hat.",
            hint: "Somebody is about to have an opinion.", hurt: [.fun: -4], place: .street, from: 1, to: 6,
            choices: [
                Choice(
                    "nod", "Nod gratefully", min: 3, [.happiness: 6], mood: 3, kind: true,
                    good: "She had five. She presses a biscuit into your hand. You needed that more than she knows."),
                Choice(
                    "two", "Add a second hat", min: 2, [.warmth: 14, .comfort: -4], mood: -1,
                    good: "Two hats. She walks off satisfied. The baby removes both.")
            ]),
        Spanner(
            id: "pigeon", title: "Air raid", text: "The rice cake was in the hand. Then there were nine pigeons.",
            hint: "Flapping. Closer.", hurt: [.food: 10, .happiness: 8], place: .street, from: 3, to: 6,
            choices: [
                Choice(
                    "save", "Save the rice cake", game: .catching, min: 2, [.food: 14, .fun: 12], mood: 3,
                    good: "Dad 1, Pigeons 0. The crowd goes mild.", bad: "Dad 0, Pigeons 1. They have told their friends."),
                Choice(
                    "give", "Open the emergency snacks", min: 2, [.food: 18, .happiness: 6], mood: 1, needs: .snack,
                    good: "This is what the emergency was for.")
            ]),
        Spanner(
            id: "strap", title: "The escape artist",
            text: "The pram is empty. The baby is standing on the pavement, holding the strap, delighted.", hint: "Click.",
            hurt: [.comfort: 6], place: .street, from: 4, to: 6,
            choices: [
                Choice(
                    "catch", "The scoop", game: .dash, min: 3, [.fun: 18], mood: 2, good: "Scooped at full giggle.",
                    bad: "Twice round a bollard. You apologised to the bollard."),
                Choice(
                    "race", "\"Bet you can't get back in\"", min: 2, [.fun: 12, .happiness: 6], mood: 5,
                    good: "She can. She did. You are a genius, and will use this exactly once.")
            ]),
        Spanner(
            id: "no", title: "The word", text: "\"No.\" To what? To pavements. To sleeves. To you.",
            hint: "A deep breath is being taken.", hurt: [.happiness: 26, .comfort: 8], place: .street, from: 5, to: 6,
            choices: [
                Choice(
                    "two", "Offer two choices, both yours", min: 3, [.happiness: 26], mood: 4,
                    good: "\"Red cup or blue cup?\" She thinks she won. Everybody won."),
                Choice(
                    "wait", "Sit down and wait it out", game: .rock, min: 6, [.happiness: 30, .comfort: 8], mood: 1,
                    good: "It passed. Like weather. A stranger mouthed \"well done\".", bad: "It passed. So did four tour groups."
                ),
                Choice(
                    "bribe", "A bit of banana", min: 1, [.happiness: 20, .food: 6], mood: 0, needs: .snack,
                    good: "Diplomacy, one at a time.")
            ]),
        Spanner(
            id: "roadworks", title: "Pavement closed",
            text: "Use other footway, says the sign. The other footway is also closed. By the same sign.", hint: "Cones.",
            hurt: [.comfort: 6], place: .walk, from: 1, to: 6,
            choices: [
                Choice(
                    "squeeze", "Thread the needle", game: .bump, min: 3, [.fun: 8], mood: 3,
                    good: "A finger's width either side. The builders clapped.", bad: "You are now wearing a cone."),
                Choice("around", "Go round", min: 8, [.rest: 6], mood: 0, good: "A whole new street. It has a very good door.")
            ]),
        Spanner(
            id: "queue", title: "The queue", text: "There is a queue. Nobody knows what for. You joined it out of habit.",
            hint: "People, standing in a line.", hurt: [.fun: 8], place: .walk, from: 1, to: 6,
            choices: [
                Choice("leave", "Leave, with dignity", min: 3, [:], mood: 1, good: "It was for a different queue."),
                Choice(
                    "chat", "Show everybody the baby", min: 6, [.happiness: 14, .fun: 12], mood: 6, kind: true,
                    good: "Fourteen people waved. The baby waved at a bin.")
            ]),
        Spanner(
            id: "rider", title: "Lunch, at speed",
            text: "A delivery rider is on the pavement, apologising, at twenty miles an hour.",
            hint: "A bell. A long, sorry bell.", hurt: [.happiness: 6], place: .walk, from: 1, to: 6,
            choices: [
                Choice(
                    "tuck", "Tuck in and let them by", game: .grip, min: 1, [.fun: 8], mood: 3,
                    good: "Smooth. Somebody's noodles are safe.", bad: "You are holding a spring roll. No idea."),
                Choice("stop", "Stop dead, like a startled deer", min: 3, [:], mood: 0, good: "Works for deer, sometimes.")
            ]),
        Spanner(
            id: "delay", title: "Signal failure", text: "delay", hint: "The train sighs.", hurt: [.fun: 12, .comfort: 6],
            place: .train, from: 1, to: 6,
            choices: [
                Choice(
                    "peek", "Peekaboo, whole carriage", game: .catching, min: 8, [.fun: 24, .happiness: 12], mood: 5,
                    good: "A man in a suit did the voices. The carriage has a group chat now.",
                    bad: "You hid too long. The baby thinks you moved out."),
                Choice(
                    "nap", "Try for a nap", game: .rock, min: 12, [.rest: 26], mood: 1,
                    good: "She slept. You watched the window and thought of nothing. Bliss.",
                    bad: "Eyes wide open. She has never been less tired.")
            ]),
        Spanner(
            id: "coffee", title: "The lid", text: "This morning's coffee, long since cold, had no lid. You are now wearing it.",
            hint: "A cold feeling. In the lap.", hurt: [:], place: .train, from: 1, to: 6,
            choices: [
                Choice(
                    "wipe", "Wipes. All the wipes", min: 3, [:], mood: 2, needs: .wipes,
                    good: "The trousers are clean, damp and smell of baby."),
                Choice(
                    "own", "Style it out", min: 1, [.fun: 8], mood: -3, good: "The baby has never laughed like this. Worth it.")
            ]),
        Spanner(
            id: "smell", title: "Was that us?", text: "The carriage has gone quiet. Somebody opens a window that does not open.",
            hint: "A smell. An old enemy.", hurt: [.cleanliness: 24], place: .train, from: 2, to: 6,
            choices: [
                Choice(
                    "loo", "The train toilet. Be brave", game: .nappy, min: 6, [.cleanliness: 34], mood: 2, needs: .nappies,
                    good: "In a moving cupboard, one-handed. They should give medals. They do.",
                    bad: "The door opened. You waved."),
                Choice(
                    "look", "Look at the man opposite", min: 2, [.cleanliness: 6], mood: 3, good: "He nodded. It was him as well."
                )
            ])
    ]
    public static func pool(_ place: Spanner.Place, episode: Int) -> [Spanner] {
        all.filter { $0.place == place && episode >= $0.from && episode <= $0.to }
    }
}
