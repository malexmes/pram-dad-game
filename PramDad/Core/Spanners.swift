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
            "a taster", "a proper one, with a second verse", "a sleeper hit", "a double album",
            "one we'll mention at her wedding",
            "one she announced herself, on the bus", "a farewell tour. It's played every venue"
        ][max(0, min(6, episode - 1))]
        return Spanner(
            id: "poo", title: "POO EXPLOSION",
            text:
                "A rumble. A pause. A very proud smile. It's \(scale). The nearest changing table on our map is \(table) metres away. She'd like to thank everybody who believed in her.",
            hint: "She's gone very quiet. She's concentrating.", hurt: [.cleanliness: 60, .comfort: 25, .happiness: 12],
            place: .street, from: 1,
            to: 7,
            choices: [
                Choice(
                    "table", "Head for the changing table", game: .dash, min: 12, [.cleanliness: 75, .comfort: 30], mood: 4,
                    good: "Clean, dry and very pleased with herself. You'd think she'd done the changing.",
                    bad: "You made it! So did most of it. She's clean and happy, and you've got a spare shirt. Somewhere."),
                Choice(
                    "bench", "Lay the mat somewhere flat", game: .nappy, min: 7, [.cleanliness: 62, .comfort: 18], mood: 2,
                    needs: .nappies, good: "One wipe. Then thirteen more. A pigeon had to lie down. A jogger saluted.",
                    bad: "It went everywhere. You both got the giggles. You've found some behind your ear."),
                Choice(
                    "parent", "Ask another parent", game: .ask, min: 9, [.cleanliness: 66, .comfort: 24], mood: 9, kind: true,
                    good:
                        "\"Oh, we've all been there! Mine did it at a wedding. Mine.\" A clean mat and a second pair of hands. All you had to do was ask."
                )
            ])
    }

    public static let steps = Spanner(
        id: "steps", title: "Steps",
        text:
            "Lots of them, with no ramp or lift on our map. Brake on. You're British, so you'll have to do something truly frightening. You'll have to ask.",
        hint: "Steps ahead. Who puts steps in a city?", hurt: [:], place: .steps, from: 1, to: 7,
        choices: [
            Choice(
                "bump", "One step at a time, with a helper", game: .bump, min: 4, [.comfort: 4, .fun: 8], mood: 3,
                good: "Straps checked, a kind man steadying the front. She giggled at every step. So did he.",
                bad: "You took it slowly, and stopped halfway to admire the view. It was a wall. You admired it."),
            Choice("ask", "Ask somebody for a hand", game: .ask, min: 3, [.happiness: 4], mood: 7, kind: true, good: "ask"),
            Choice(
                "round", "Go the long way round", min: 9, [.rest: 6], mood: -1,
                good: "A few minutes longer, and no steps at all. You feel like you've beaten the system.")
        ])
    /// The builders. She has to ride over the steps, strapped in, and walks again on the other side. They turn up three times.
    public static func works(episode: Int, walk: Int) -> Spanner {
        let n = episode == 6 ? 2 : walk == 0 ? 0 : 1
        return Spanner(
            id: "works", title: ["No step-free way", "The same builders", "The builders know her name"][n],
            text: [
                "There's a hole in the pavement and some lovely wooden steps over the top. Into the pram, please, straps on. She's just learnt to walk, so she'd like to see the manager.",
                "A different hole. The same builders. They wave. She waves. One of them has saved her a hard hat, and it's a bowl. Into the pram, straps on, over we go.",
                "Seven months on, a brand new hole. The builders shout her name. She says \"no\". They ask if she'd like a go in the digger. She says \"no\", and holds her arms up. Into the pram first, straps on."
            ][n],
            hint: ["Steps! Up you come, little legs.", "Oh. It's them again.", "She can hear a digger."][n], hurt: [:],
            place: .steps, from: 5, to: 6,
            choices: [
                Choice(
                    "ask", "In the pram, and ask for a hand", game: .ask, min: 3, [.happiness: 4], mood: 7, kind: true,
                    good: "ask"),
                Choice(
                    "bump", "In the pram, one step at a time", game: .bump, min: 4, [.comfort: 4, .fun: 10], mood: 4,
                    good: [
                        "Straps on, a builder on the front, and over you all went. She said \"again\". The builder said \"again\", too.",
                        "Over in perfect time. They held up a piece of card with a nine on it. The tenth point was for your shoes.",
                        "Over you went. She pointed at a crack they'd missed. They've written it down."
                    ][n],
                    bad:
                        "You took it slowly. A builder steadied the front, and made you a cup of tea at the top. There are four steps."
                ),
                Choice(
                    "round", "Go round, and let her walk", min: 8, [.fun: 14, .rest: -5], mood: 2,
                    good: [
                        "Step-free, all the way round. She walked it herself, and shook hands with a bollard. Eight minutes. Forty metres.",
                        "Step-free, all the way round. She found a stick, and then a better stick. You're carrying both.",
                        "Step-free, all the way round. She led. You were told off for being in front."
                    ][n])
            ])
    }
    /// Nobody offers, because nobody can read minds. Everybody says yes, because people are nice.
    public static let strangers = [
        "\"Course I can!\" says a man with a cello. \"This is the light one.\" Straps checked, and down you go together.",
        "\"Oh, bless. Which end?\" says a nurse on the way home. You're not sure if they mean the pram.",
        "Two teenagers take the front. \"No worries, boss.\" You've been called boss. You'll be telling people.",
        "\"Been there, mate.\" Another dad. He's got a sock on his shoulder. You don't mention it. Nor does he. You've got one, too.",
        "\"Mind the third step, it's a tall one.\" A station cleaner sees you safely down. The third step was, in fact, a tall one.",
        "She stopped to help on her way to a train. \"There's always another one,\" she said. She meant trains. You thought about babies."
    ]
    /// What comes out while Dad finds his nerve.
    public static let asking = [
        "Er.", "Hello! Sorry. Hello. Sorry.", "I wonder if, um, it's a lovely pram, isn't it?",
        "Could you give me a hand, please?"
    ]

    public static let all: [Spanner] = everyday + calls + nigel
    static let everyday: [Spanner] = [
        Spanner(
            id: "dummy", title: "Dummy overboard",
            text: "The dummy's on the pavement. A pigeon's looking at it. The pigeon hasn't slept much either.",
            hint: "Ptoo.", hurt: [.comfort: 18, .happiness: 8], place: .street, from: 1, to: 4,
            choices: [
                Choice(
                    "spare", "Produce the spare", min: 1, [.comfort: 24], mood: 5, needs: .dummy,
                    good:
                        "A clean one, straight from the pocket, without even looking. It's the coolest thing you'll do this year."
                ),
                Choice(
                    "chase", "Pick it up and find a clean one", game: .grip, min: 3, [.comfort: 18], mood: 1,
                    good:
                        "You found a clean one, and your passport. The pigeon's keeping the other one. He's sleeping much better.",
                    bad:
                        "It took some rummaging, but you found a clean one. You also found last year's sun cream. You said hello to it."
                ),
                Choice(
                    "sing", "Sing instead", min: 3, [.comfort: 14, .fun: 8], mood: 2,
                    good: "All five verses, with actions. Somebody dropped 20p in the hood.",
                    bad: "You only know two words of this song. She loved both of them. You sang them nineteen times.")
            ]),
        Spanner(
            id: "phone", title: "Eyes up, Dad",
            text:
                "You've stopped to check the map, holding a nice phone out like a tray of cakes. Pull in by the wall, brake on, phone close.",
            hint: "Which way's north? Let's stop and look.", hurt: [:], place: .street, from: 1, to: 7,
            choices: [
                Choice(
                    "grip", "Hold on tight", game: .grip, min: 1, [:], mood: 5,
                    good: "Pocketed, zipped and patted twice. Then once more, for luck. Hello, London!",
                    bad: "You juggled it, caught it and said a word that wasn't a word. Zipped away now, both hands on the pram."),
                Choice(
                    "away", "Put it away and look around", min: 3, [.fun: 6], mood: 2,
                    good: "You looked up, and there it was. London had been behind the phone the whole time.")
            ]),
        Spanner(
            id: "awake", title: "So nearly",
            text: "Asleep! At last! And then a man starts a leaf blower. There's one leaf.",
            hint: "She's asleep. It's quiet. It's a bit too quiet.", hurt: [.rest: 22, .happiness: 8], place: .street, from: 1,
            to: 5,
            choices: [
                Choice(
                    "rock", "Catch the leaf", game: .rock, min: 6, [.rest: 30], mood: 2,
                    good: "Fast asleep again. The leaf's in your pocket. You're going to keep it for ever.",
                    bad: "One eye's closed. The other one's on patrol. That counts as half asleep."),
                Choice(
                    "walk", "Keep strolling, nice and steady", min: 9, [.rest: 22, .comfort: 5], mood: 0,
                    good: "Twice round the block, and she's off. Lap three was just for you.")
            ]),
        Spanner(
            id: "toy", title: "Teddy overboard",
            text: "Teddy's gone. He was here at the last corner. Her lip's starting to go. So's yours.",
            hint: "Something small hit the pavement.", hurt: [.happiness: 26, .fun: 12], place: .street, from: 2, to: 7,
            choices: [
                Choice(
                    "back", "Look for him", game: .dash, min: 8, [.happiness: 34, .fun: 10], mood: 4,
                    good:
                        "Found him! He'd been sitting on a wall, looking out over London. He's made more friends today than you have.",
                    bad: "Found him, in the end. You've also met a loaf, a pear and a hat. They were all very nice about it."),
                Choice(
                    "other", "Offer the reserve toy", min: 2, [.happiness: 18], mood: 1, needs: .toy,
                    good: "She looked at the understudy for a long time. Then she gave him the part."),
                Choice(
                    "spoon", "Offer a wooden spoon", min: 3, [.happiness: 26, .fun: 14], mood: 2,
                    good: "Best toy ever! You've spent hundreds on toys. The spoon was 80p.",
                    bad: "Best toy ever! She drops it, you pick it up. She's training you, and you're doing very well.")
            ]),
        Spanner(
            id: "shower", title: "Here comes the rain",
            text: "It's raining. Your phone says it isn't. Pull in, brake on, and don't argue with your phone.",
            hint: "Was that a drop of rain?",
            hurt: [.warmth: 24, .comfort: 10], place: .street, from: 1, to: 7,
            choices: [
                Choice(
                    "cover", "Fit the rain cover", min: 2, [.warmth: 24, .comfort: 8], mood: 4, needs: .rainCover,
                    good:
                        "Cover on, air holes open, all eleven poppers done. One's left over. You've decided not to think about it."
                ),
                Choice(
                    "brolly", "Brake on, umbrella up", game: .grip, min: 4, [.warmth: 18, .fun: 8], mood: 1,
                    good:
                        "She's bone dry. You're soaked from the knees down, and from the knees up. The rain has stopped, out of respect.",
                    bad: "It turned inside out. She'd like you to do that again. She's nice and dry."),
                Choice(
                    "shelter", "Shelter in a doorway", min: 11, [.warmth: 20, .happiness: 4], mood: 3, kind: true,
                    good:
                        "Two builders, a lawyer and a dog. Everybody said hello to her. The dog's called Kevin. The lawyer's called Biscuit."
                )
            ]),
        Spanner(
            id: "granny", title: "A friendly word",
            text: "A lady stops to say hello. She thinks the baby needs a hat. The baby's wearing a hat. It's a very good hat.",
            hint: "Somebody's coming over to say hello.", hurt: [.fun: -4], place: .street, from: 1, to: 7,
            choices: [
                Choice(
                    "nod", "Say thank you and have a chat", min: 3, [.happiness: 6], mood: 3, kind: true,
                    good:
                        "She raised five. \"You're doing a lovely job,\" she says, and gives you a biscuit. You haven't cried at a biscuit before."
                ),
                Choice(
                    "two", "Check that she's warm enough", min: 2, [.warmth: 14, .comfort: -4], mood: -1,
                    good:
                        "You check the back of her neck, as the health visitor showed you. Lovely and warm. Then the lady checks yours."
                )
            ]),
        Spanner(
            id: "pigeon", title: "Nine pigeons", text: "She had one rice cake. Now she has nine pigeons. Word gets round.",
            hint: "Somebody's spotted our snack.", hurt: [.food: 10, .happiness: 8], place: .street, from: 3, to: 7,
            choices: [
                Choice(
                    "save", "Save the rice cake", game: .catching, min: 2, [.food: 14, .fun: 12], mood: 3,
                    good: "Safe! She gave it a lick and dropped it anyway. Nine pigeons are very grateful.",
                    bad: "The pigeons got that one. She clapped. You've been upstaged by a pigeon."),
                Choice(
                    "give", "Open the spare snacks", min: 2, [.food: 18, .happiness: 6], mood: 1, needs: .snack,
                    good: "You packed a spare! You did a small, private fist pump. A man on a bench saw.")
            ]),
        Spanner(
            id: "strap", title: "Clever fingers",
            text:
                "She's worked out the buckle. It took you three weeks, and there was a video. She's standing beside you, holding your hand and beaming.",
            hint: "Click.",
            hurt: [.comfort: 6], place: .street, from: 4, to: 7,
            choices: [
                Choice(
                    "catch", "Brake on, straps back on", game: .dash, min: 3, [.fun: 18], mood: 2,
                    good: "Straps clicked, and checked twice. She checked them as well. You passed.",
                    bad: "It took a few goes. It's like putting a duvet cover on an octopus. All clicked in now."),
                Choice(
                    "race", "\"Can you help Daddy do the click?\"", min: 2, [.fun: 12, .happiness: 6], mood: 5,
                    good: "She did the click herself, and you checked it. She'd like to do it again. You're here until four.")
            ]),
        Spanner(
            id: "no", title: "A very big no",
            text: "\"No.\" To what? To pavements. To sleeves. To Tuesday. She isn't cross. She's just working through the list.",
            hint: "Somebody's got big feelings, and very small shoes.", hurt: [.happiness: 26, .comfort: 8], place: .street,
            from: 5, to: 5,
            choices: [
                Choice(
                    "two", "Offer two choices, both yours", min: 3, [.happiness: 26], mood: 4,
                    good: "\"Red cup or blue cup?\" She chose green. You haven't got a green one. She was delighted with blue."),
                Choice(
                    "wait", "Sit down and wait it out", game: .rock, min: 6, [.happiness: 30, .comfort: 8], mood: 1,
                    good:
                        "You sat down with her until it passed. A passer-by whispered, \"well done\". You've decided it was for both of you.",
                    bad:
                        "It took a while. Four tour groups went by. One took a leaflet from you. You weren't giving out leaflets."
                ),
                Choice(
                    "bribe", "A bit of banana", min: 1, [.happiness: 20, .food: 6], mood: 0, needs: .snack,
                    good: "She was hungry! It was never about the sleeve. It's so often banana.")
            ]),
        Spanner(
            id: "roadworks", title: "Pavement closed",
            text:
                "There are works ahead. A sign says use the other pavement. The other pavement has the same sign. They're pointing at each other.",
            hint: "Cones.",
            hurt: [.comfort: 6], place: .walk, from: 1, to: 7,
            choices: [
                Choice(
                    "squeeze", "Follow the marked path slowly", game: .dash, min: 3, [.fun: 8], mood: 3,
                    good: "Slow and steady. A builder held the gate and said, \"evening, madam\". He wasn't talking to you.",
                    bad:
                        "You bumped a cone, said sorry to it and stood it back up. The builders have asked if you're looking for work."
                ),
                Choice(
                    "around", "Go round", min: 8, [.rest: 6], mood: 0,
                    good:
                        "A whole new street, and a proper crossing. You waited for the green man. There were no cars. You waited anyway. That's who you are now."
                )
            ]),
        Spanner(
            id: "queue", title: "The queue",
            text:
                "There was a queue, so you joined it. You don't know what it's for. Nor does the man in front. He's been here since ten.",
            hint: "People, standing in a line.", hurt: [.fun: 8], place: .walk, from: 1, to: 7,
            choices: [
                Choice(
                    "leave", "Slip away politely", min: 3, [:], mood: 1,
                    good:
                        "\"Sorry. Excuse me. Sorry. Thank you. Sorry.\" You've left, and you've apologised to the whole queue by name."
                ),
                Choice(
                    "chat", "Show everybody the baby", min: 6, [.happiness: 14, .fun: 12], mood: 6, kind: true,
                    good: "Fourteen people waved. She waved to a bin. The bin had been very patient.")
            ]),
        Spanner(
            id: "rider", title: "Bicycle coming",
            text: "Somebody's wheeling a delivery bike along a narrow bit of pavement.",
            hint: "Ding ding! Somebody's coming.", hurt: [.happiness: 6], place: .walk, from: 1, to: 7,
            choices: [
                Choice(
                    "tuck", "Tuck in and let them by", game: .grip, min: 1, [.fun: 8], mood: 3,
                    good:
                        "In by the wall, brake on. \"Thank you!\" \"Thank you!\" \"No, thank you!\" It took longer than the bike.",
                    bad: "A bit of a squeeze, but everybody's fine. You smell faintly of somebody's noodles."),
                Choice(
                    "stop", "Stop, brake on, let them pass", min: 3, [:], mood: 0,
                    good: "You stopped. They stopped. You waved them on. They waved you on. It's getting dark.")
            ]),
        Spanner(
            id: "delay", title: "Signal failure", text: "delay", hint: "The train sighs.", hurt: [.fun: 12, .comfort: 6],
            place: .train, from: 1, to: 7,
            choices: [
                Choice(
                    "peek", "Peekaboo, whole carriage", game: .catching, min: 8, [.fun: 24, .happiness: 12], mood: 5,
                    good: "A man in a suit joined in. Then his boss did. The whole carriage missed its stop.",
                    bad: "You hid a bit too long. She'd started a new life. What a smile when you came back, though!"),
                Choice(
                    "nap", "Try for a nap", game: .rock, min: 12, [.rest: 26], mood: 1,
                    good:
                        "She slept in your arms, and you watched the world go by. You need the loo. You've needed it since Hendon. Worth it.",
                    bad: "Wide awake, and thrilled about it. You, however, were gone for nearly a minute. It was glorious.")
            ]),
        Spanner(
            id: "coffee", title: "The lid",
            text:
                "This morning's coffee, long since cold, has gone all over your lap. She's completely dry. You look like you've had an exciting tunnel.",
            hint: "Something's cold. Something's very cold.", hurt: [:], place: .train, from: 1, to: 7,
            choices: [
                Choice(
                    "wipe", "Wipes. All the wipes", min: 3, [:], mood: 2, needs: .wipes,
                    good: "Mopped up. You now smell of baby wipes and espresso. In some parts of London, that's a candle."),
                Choice(
                    "own", "Style it out", min: 1, [.fun: 8], mood: -3,
                    good: "You crossed your legs and looked out of the window like a man in a film. She's never laughed so much.")
            ]),
        Spanner(
            id: "smell", title: "Was that us?",
            text: "There's a whiff. The whole carriage is looking at its shoes. She's looking very, very proud.",
            hint: "Is that a whiff?", hurt: [.cleanliness: 24], place: .train, from: 2, to: 7,
            choices: [
                Choice(
                    "loo", "Find the changing table on board", game: .nappy, min: 6, [.cleanliness: 34], mood: 2, needs: .nappies,
                    good: "On a moving train, one hand on her the whole time. Surgeons have it easier. Surgeons get a table.",
                    bad:
                        "The train went left, the wipes went right, and you held on to her throughout. She's clean and comfy. You've got a wipe in your shoe."
                ),
                Choice(
                    "look", "Smile at the man opposite", min: 2, [.cleanliness: 6], mood: 3,
                    good:
                        "He smiled back. \"I've got three,\" he said. \"You're doing fine.\" Then, quietly, \"I think that one was me.\""
                )
            ])
    ]
    /// The fundraisers outside the station. They are lovely, and so is saying no.
    public static let clipboard = Spanner(
        id: "clipboard", title: "Two minutes?",
        text:
            "Two people with clipboards and enormous smiles are raising money for charity. \"Have you got two minutes?\" You haven't had two minutes since she was born.",
        hint: "Clipboards ahead. They've seen the pram.", hurt: [:], place: .street, from: 1, to: 7,
        choices: [
            Choice(
                "chat", "Stop for a chat", min: 5, [.happiness: 12, .fun: 10], mood: 8, kind: true,
                good:
                    "You signed up. Then you told them about the sleep, the carrots and the sleep again. One of them has offered to sponsor you."
            ),
            Choice(
                "no", "Smile and say \"not today, thank you\"", min: 1, [.happiness: 6], mood: 4,
                good:
                    "\"No problem! You're doing great!\" You said \"you too\". Then you said \"happy birthday\". You don't know why. They waved you off."
            ),
            Choice(
                "baby", "Let her do the talking", game: .catching, min: 4, [.fun: 20, .happiness: 12], mood: 6, kind: true,
                good: "She talked for four minutes without a breath. They've signed up for two raisins a month.",
                bad: "She looked them both in the eye and blew a raspberry. They hear that a lot. Hers was the nicest.")
        ])
    public static func pool(_ place: Spanner.Place, episode: Int) -> [Spanner] {
        all.filter { $0.place == place && episode >= $0.from && episode <= $0.to }
    }
}
