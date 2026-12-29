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
            "a little surprise", "a proper one", "a big one", "a real whopper", "one for the family stories",
            "one she told everybody about"
        ][max(0, min(5, episode - 1))]
        return Spanner(
            id: "poo", title: "POO EXPLOSION",
            text:
                "A rumble. A pause. A very proud smile. It's \(scale). The nearest changing table on our map is \(table) metres away. You've practised for this!",
            hint: "She's gone very quiet.", hurt: [.cleanliness: 60, .comfort: 25, .happiness: 12], place: .street, from: 1,
            to: 6,
            choices: [
                Choice(
                    "table", "Head for the changing table", game: .dash, min: 12, [.cleanliness: 75, .comfort: 30], mood: 4,
                    good: "Clean, dry and smiling. That was really well done.",
                    bad: "You made it! A bit messy, but she's clean and happy."),
                Choice(
                    "bench", "Lay the mat somewhere flat", game: .nappy, min: 7, [.cleanliness: 62, .comfort: 18], mood: 2,
                    needs: .nappies, good: "One hand on her, all done in four minutes. You're getting good at this.",
                    bad: "It went everywhere, and you both got the giggles. She's clean now."),
                Choice(
                    "parent", "Ask another parent", game: .ask, min: 9, [.cleanliness: 66, .comfort: 24], mood: 9, kind: true,
                    good:
                        "\"Oh, we've all been there! Here, let me help.\" A clean mat and a second pair of hands. All you had to do was ask."
                )
            ])
    }

    public static let steps = Spanner(
        id: "steps", title: "Steps",
        text:
            "Lots of them, with no ramp or lift on our map. Brake on while we think. People will gladly help. They just need asking.",
        hint: "There are steps coming up.", hurt: [:], place: .steps, from: 1, to: 6,
        choices: [
            Choice(
                "bump", "One step at a time, with a helper", game: .bump, min: 4, [.comfort: 4, .fun: 8], mood: 3,
                good: "Straps checked, both hands on, a kind man steadying the front. She giggled at every step.",
                bad: "You took it slowly and stopped for a rest. That's the way to do it."),
            Choice("ask", "Ask somebody for a hand", game: .ask, min: 3, [.happiness: 4], mood: 7, kind: true, good: "ask"),
            Choice(
                "round", "Go the long way round", min: 9, [.rest: 6], mood: -1,
                good: "A few minutes longer, and nice and easy. Good call.")
        ])
    /// Nobody offers, because nobody can read minds. Everybody says yes, because people are nice.
    public static let strangers = [
        "\"Course I can!\" A man puts down his cello and takes the front. Straps checked, down you go together.",
        "\"Oh, bless. Which end?\" A nurse on the way home takes the front, as if it's nothing at all.",
        "Two teenagers take the front together. \"No worries, boss.\" What lovely lads.",
        "\"Been there, mate. You're doing great.\" Another dad, and just what you needed to hear.",
        "\"Mind the third step, it's a tall one.\" A station cleaner sees you safely down.",
        "She stopped to help on her way to a train. \"There's always another one,\" she said."
    ]
    /// What comes out while Dad finds his nerve.
    public static let asking = [
        "Er.", "Hello! Sorry to bother you.", "I'm still learning, and I wondered...", "Could you give me a hand, please?"
    ]

    public static let all: [Spanner] = [
        Spanner(
            id: "dummy", title: "Dummy overboard", text: "The dummy's on the pavement, next to a rather interested pigeon.",
            hint: "Ptoo.", hurt: [.comfort: 18, .happiness: 8], place: .street, from: 1, to: 4,
            choices: [
                Choice(
                    "spare", "Produce the spare", min: 1, [.comfort: 24], mood: 5, needs: .dummy,
                    good: "A clean one, straight from the pocket. You planned for this!"),
                Choice(
                    "chase", "Pick it up and find a clean one", game: .grip, min: 3, [.comfort: 18], mood: 1,
                    good: "That one's in the bag for a proper wash. You found a clean one in the side pocket!",
                    bad: "It took a bit of rummaging, but you found a clean one. Well done."),
                Choice(
                    "sing", "Sing instead", game: .rock, min: 3, [.comfort: 14, .fun: 8], mood: 2,
                    good: "All five verses, and a smile at the end. She loves your voice.",
                    bad: "You only knew two of the words. She loved both of them.")
            ]),
        Spanner(
            id: "phone", title: "Eyes up, Dad",
            text: "You've stopped to check the map. It's a busy pavement. Pull in by the wall, brake on, phone close.",
            hint: "Let's stop before we look at the map.", hurt: [:], place: .street, from: 1, to: 6,
            choices: [
                Choice(
                    "grip", "Hold on tight", game: .grip, min: 1, [:], mood: 5,
                    good: "Phone zipped away, both hands on the pram, eyes up. Hello, London!",
                    bad: "A bit of a fumble, but you caught it. Zipped away now, both hands on the pram."),
                Choice(
                    "away", "Put it away and look around", min: 3, [.fun: 6], mood: 2,
                    good: "You looked up and found the way. And what a view!")
            ]),
        Spanner(
            id: "awake", title: "So nearly",
            text: "She'd just dropped off when a leaf blower started up. Never mind. You know how to do this.",
            hint: "She's just dropping off.", hurt: [.rest: 22, .happiness: 8], place: .street, from: 1, to: 5,
            choices: [
                Choice(
                    "rock", "Rock her gently", game: .rock, min: 6, [.rest: 30], mood: 2,
                    good: "Fast asleep again. You're a natural.", bad: "One eye's still open, but she's calm. That counts."),
                Choice(
                    "walk", "Keep strolling, nice and steady", min: 9, [.rest: 22, .comfort: 5], mood: 0,
                    good: "A gentle walk settled her. It settled you, too.")
            ]),
        Spanner(
            id: "toy", title: "Teddy overboard",
            text: "Her favourite toy's gone. It was here at the last corner. She's looking at you, and you'll sort it.",
            hint: "Something small hit the pavement.", hurt: [.happiness: 26, .fun: 12], place: .street, from: 2, to: 6,
            choices: [
                Choice(
                    "back", "Go back for it", game: .dash, min: 8, [.happiness: 34, .fun: 10], mood: 4,
                    good: "Found it! Some kind person had sat it safely on a wall.",
                    bad: "Found it, in a puddle. It'll be good as new after a wash."),
                Choice(
                    "other", "Offer the reserve toy", min: 2, [.happiness: 18], mood: 1, needs: .toy,
                    good: "She thought about it, then gave it a big hug."),
                Choice(
                    "spoon", "Offer a wooden spoon", game: .catching, min: 3, [.happiness: 26, .fun: 14], mood: 2,
                    good: "Best toy ever! She laughed all the way down the road.",
                    bad: "Best toy ever! You've picked it up nine times, and she's delighted.")
            ]),
        Spanner(
            id: "shower", title: "Here comes the rain",
            text: "It's raining, and you're ready for it. Pull in, brake on, and let's keep her cosy.",
            hint: "Was that a drop of rain?",
            hurt: [.warmth: 24, .comfort: 10], place: .street, from: 1, to: 6,
            choices: [
                Choice(
                    "cover", "Fit the rain cover", min: 2, [.warmth: 24, .comfort: 8], mood: 4, needs: .rainCover,
                    good: "Cover on, air holes open, every popper done. You've been practising!"),
                Choice(
                    "brolly", "Brake on, umbrella up", game: .grip, min: 4, [.warmth: 18, .fun: 8], mood: 1,
                    good: "Brake on first, then the umbrella. You waited out the worst of it together.",
                    bad: "It turned inside out, and she thought it was the funniest thing ever. She's nice and dry."),
                Choice(
                    "shelter", "Shelter in a doorway", min: 11, [.warmth: 20, .happiness: 4], mood: 3, kind: true,
                    good: "Two builders, a lawyer and a dog called Kevin. Everybody said hello to her.")
            ]),
        Spanner(
            id: "granny", title: "A friendly word",
            text: "A lady stops to say hello. She wonders if the little one's warm enough.",
            hint: "Somebody's coming over to say hello.", hurt: [.fun: -4], place: .street, from: 1, to: 6,
            choices: [
                Choice(
                    "nod", "Say thank you and have a chat", min: 3, [.happiness: 6], mood: 3, kind: true,
                    good: "She raised five. \"You're doing a lovely job,\" she says, and gives you a biscuit. You needed that."),
                Choice(
                    "two", "Check that she's warm enough", min: 2, [.warmth: 14, .comfort: -4], mood: -1,
                    good: "You check the back of her neck, as the health visitor showed you. Lovely and warm.")
            ]),
        Spanner(
            id: "pigeon", title: "Nine pigeons", text: "She had a rice cake. Now she has nine new friends.",
            hint: "Somebody's spotted our snack.", hurt: [.food: 10, .happiness: 8], place: .street, from: 3, to: 6,
            choices: [
                Choice(
                    "save", "Save the rice cake", game: .catching, min: 2, [.food: 14, .fun: 12], mood: 3,
                    good: "Safe! She's still laughing at the flapping.",
                    bad: "The pigeons got that one. She thought it was wonderful."),
                Choice(
                    "give", "Open the spare snacks", min: 2, [.food: 18, .happiness: 6], mood: 1, needs: .snack,
                    good: "You packed a spare. That's a dad who plans ahead.")
            ]),
        Spanner(
            id: "strap", title: "Clever fingers",
            text: "She's worked out the buckle! She's standing beside you, holding your hand and beaming.", hint: "Click.",
            hurt: [.comfort: 6], place: .street, from: 4, to: 6,
            choices: [
                Choice(
                    "catch", "Brake on, straps back on", game: .dash, min: 3, [.fun: 18], mood: 2,
                    good: "Straps clicked and checked twice. She giggled the whole time.",
                    bad: "It took a few goes. She's very wriggly and very proud. All clicked in now."),
                Choice(
                    "race", "\"Can you help Daddy do the click?\"", min: 2, [.fun: 12, .happiness: 6], mood: 5,
                    good: "She did it herself! You checked it, too. What a team.")
            ]),
        Spanner(
            id: "no", title: "A very big no",
            text: "\"No.\" It's a big word for a little person. She's working out how to use it.",
            hint: "Somebody's got big feelings.", hurt: [.happiness: 26, .comfort: 8], place: .street, from: 5, to: 6,
            choices: [
                Choice(
                    "two", "Offer two choices, both yours", min: 3, [.happiness: 26], mood: 4,
                    good: "\"Red cup or blue cup?\" She chose blue. She felt heard, and off you went."),
                Choice(
                    "wait", "Sit down and wait it out", game: .rock, min: 6, [.happiness: 30, .comfort: 8], mood: 1,
                    good: "You sat with her until it passed. A passer-by smiled. \"Well done, you.\"",
                    bad: "It took a while. You stayed calm and close, and that's what helped."
                ),
                Choice(
                    "bribe", "A bit of banana", min: 1, [.happiness: 20, .food: 6], mood: 0, needs: .snack,
                    good: "She was hungry! Now you know for next time.")
            ]),
        Spanner(
            id: "roadworks", title: "Pavement closed",
            text: "There are works ahead, and the pavement's narrow. No rush. Let's take the safe way through.", hint: "Cones.",
            hurt: [.comfort: 6], place: .walk, from: 1, to: 6,
            choices: [
                Choice(
                    "squeeze", "Follow the marked path slowly", game: .dash, min: 3, [.fun: 8], mood: 3,
                    good: "Slow and steady. The builders held the gate and gave you a wave.",
                    bad: "You bumped a cone and said sorry to it. The builders loved that."),
                Choice(
                    "around", "Go round", min: 8, [.rest: 6], mood: 0,
                    good: "A whole new street, and a proper crossing. She waited for the green man with you.")
            ]),
        Spanner(
            id: "queue", title: "The queue",
            text: "There's a queue, so you joined it. You're not sure what it's for. How very British.",
            hint: "People, standing in a line.", hurt: [.fun: 8], place: .walk, from: 1, to: 6,
            choices: [
                Choice("leave", "Slip away politely", min: 3, [:], mood: 1, good: "\"Excuse me, sorry, thank you.\" Off you go."),
                Choice(
                    "chat", "Show everybody the baby", min: 6, [.happiness: 14, .fun: 12], mood: 6, kind: true,
                    good: "Fourteen people waved. She waved to every one of them.")
            ]),
        Spanner(
            id: "rider", title: "Bicycle coming",
            text: "Somebody's wheeling a delivery bike along a narrow bit of pavement.",
            hint: "Ding ding! Somebody's coming.", hurt: [.happiness: 6], place: .walk, from: 1, to: 6,
            choices: [
                Choice(
                    "tuck", "Tuck in and let them by", game: .grip, min: 1, [.fun: 8], mood: 3,
                    good: "In by the wall, brake on. They said thank you, and she waved.",
                    bad: "A bit of a squeeze, but everybody's fine. She got a wave."),
                Choice(
                    "stop", "Stop, brake on, let them pass", min: 3, [:], mood: 0, good: "Stop and wait. It works every time.")
            ]),
        Spanner(
            id: "delay", title: "Signal failure", text: "delay", hint: "The train sighs.", hurt: [.fun: 12, .comfort: 6],
            place: .train, from: 1, to: 6,
            choices: [
                Choice(
                    "peek", "Peekaboo, whole carriage", game: .catching, min: 8, [.fun: 24, .happiness: 12], mood: 5,
                    good: "A man in a suit joined in. The whole carriage was laughing.",
                    bad: "You hid a bit too long, but what a smile when you came back!"),
                Choice(
                    "nap", "Try for a nap", game: .rock, min: 12, [.rest: 26], mood: 1,
                    good: "She slept in your arms, and you watched the world go by. Bliss.",
                    bad: "Wide awake, and very happy about it. There's so much to see.")
            ]),
        Spanner(
            id: "coffee", title: "The lid",
            text: "This morning's coffee, long since cold, has gone all over you. She's completely dry. Phew.",
            hint: "Is that your coffee?", hurt: [:], place: .train, from: 1, to: 6,
            choices: [
                Choice(
                    "wipe", "Wipes. All the wipes", min: 3, [:], mood: 2, needs: .wipes,
                    good: "Mopped up. You'll always bring the cup with the lid now."),
                Choice(
                    "own", "Style it out", min: 1, [.fun: 8], mood: -3, good: "She's never laughed so much. Worth it!")
            ]),
        Spanner(
            id: "smell", title: "Was that us?",
            text: "There's a bit of a whiff. It might be you two. It happens to every family.",
            hint: "Is that a whiff?", hurt: [.cleanliness: 24], place: .train, from: 2, to: 6,
            choices: [
                Choice(
                    "loo", "Find the changing table on board", game: .nappy, min: 6, [.cleanliness: 34], mood: 2, needs: .nappies,
                    good: "On a moving train, one hand on her the whole time. You deserve a medal!",
                    bad: "A bit of a wobble, but you did it. She's clean and comfy."),
                Choice(
                    "look", "Smile at the man opposite", min: 2, [.cleanliness: 6], mood: 3,
                    good: "He smiled back. \"I've got three,\" he said. \"You're doing fine.\""
                )
            ])
    ]
    public static func pool(_ place: Spanner.Place, episode: Int) -> [Spanner] {
        all.filter { $0.place == place && episode >= $0.from && episode <= $0.to }
    }
}
