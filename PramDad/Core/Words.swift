import Foundation

/// What Dad says. He is new to this, he is kind, he looks where he is going, and he is getting better at it.
public enum Words {
    public static let pushing = [
        "Right. Keys, wipes, baby. In that order. No! Baby first.", "I just said sorry to a bollard. It took it very well.",
        "See that building? Very old. That's the end of the tour.", "Kerb. Gently. Gently. And the crowd goes wild!",
        "You're a great listener. You've not interrupted once.", "The map says nine minutes. The map hasn't got a baby.",
        "Can you smell fresh bread? No. No, that's you.", "I've sent Mum one photo of you. And then thirty more.",
        "We're making excellent time. I've no idea what time.", "Look, a bus! You wait ages, then you wave at all three.",
        "Page four of my plan says \"be spontaneous\". At 2.15.",
        "A zebra crossing! There's no zebra. I should've said.", "We're not lost. We're on the director's cut.",
        "I've got a degree. I can't fold this pram.",
        "I checked the brakes. Then I checked that I'd checked.",
        "I do all the voices at bedtime. They're all my voice."
    ]
    public static let tired = [
        "I'm not tired. I'm just blinking slowly at people.", "You were up at four. You'd had a thought about a duck.",
        "I made a coffee at seven. I hope it's happy, wherever it is.",
        "Found my keys! They were in the fridge. The milk's in my coat.",
        "You slept three hours in a row! I got up to check. Four times.",
        "I said good morning to a statue. I waited for an answer."
    ]
    public static let wired = [
        "That's good coffee. I can feel my eyebrows.", "I feel amazing! Shall we learn the trombone?",
        "I could build a shed! Where would we put a shed?", "I've had a brilliant idea! It's gone. It was brilliant."
    ]
    public static let anxious = [
        "Are you warm? You're warm. I'm cold. You've got my scarf.", "Wipes, nappies, spare hat. What have I forgotten? Lunch.",
        "Just checking on you. Still a baby. Good.", "I've never done this before. Nor have you. You look calmer.",
        "What if it rains? We've a cover. What if it doesn't? Bliss."
    ]
    /// At every kerb. He stops, he looks, and he tells her why.
    public static let crossing = [
        "Stop, look and listen. I heard a pigeon. All clear.", "Right. Left. Right again. I'd make a lovely owl.",
        "They've stopped for us! Do the wave. The big wave.", "We look both ways. Even on a one-way street. Even indoors.",
        "Steady across. Both hands on. Like a very slow racing driver."
    ]
    public static let bumpInto = [
        "Sorry!", "So sorry!", "Excuse us! She steers, I just push.", "Sorry! After you. After the pram. After you.",
        "Sorry, mate. I passed my car test third time.",
        "Oops, sorry! Lovely shoes.",
        "After you. No, after you. We could be here till Tuesday.", "Thank you! You're my favourite person since breakfast."
    ]
    /// What Dad says about pigeons, a dog, balloons and somebody waving, in that order.
    public static let sights: [[String]] = [
        [
            "Pigeons! One, two, three... four. They look like a committee.",
            "Look at him, hands behind his back. That's a manager.",
            "Bird! Can you say bird? She said \"ba\". Same thing.",
            "Hello, pigeons! I think that one nodded."
        ],
        [
            "A dog! We always ask first. We ask the owner, not the dog.", "Little legs, lots of opinions. You two would get on.",
            "That dog's got a nicer coat than me.",
            "Woof! That's dog for good morning."
        ],
        [
            "Balloons! We can look. We've been hurt by balloons before.", "Red, yellow, green! That's school done.",
            "Somebody's having a party! We'd have to leave by six.",
            "Wave to the balloons! They're not waving back. Busy, probably."
        ],
        [
            "Somebody waved! I waved back. It wasn't for us. Still nice.",
            "Good morning! It's the afternoon. Good morning anyway!",
            "They smiled at you! I've lived here years. Nobody smiled at me.",
            "Another dad! We did the nod. That's a whole conversation."
        ]
    ]
    public static let baby: [[String]] = [
        ["Aaah.", "Ooo.", "(studies a cloud)", "(sneezes, amazed)", "(smiles at you, then hiccups)"],
        ["Ha!", "Eeeee!", "(eats own hand)", "(laughs at a lamp post)", "(gasps at a drain)"],
        ["Bababa.", "Pfffft.", "Mamama.", "(waves at a van)", "(chews the strap)"],
        ["Dada!", "Dada! (To a bus.)", "Uh-oh.", "(points at everything)", "(claps, for no reason)"],
        ["No.", "Bus!", "Mine.", "Again.", "(finds a stick)", "(waves bye-bye to a bench)"],
        ["Daddy up.", "More bus.", "Me do it.", "What's that?", "(sings, one word)", "No shoe."]
    ]
    public static let orders: [(name: String, line: String, minutes: Int, energy: Double)] = [
        (
            "Flat white", "Lid on, well away from little hands. The barista knows your order. She also knows about the nappy.", 6,
            38
        ),
        ("Double espresso", "Gone in one. You can now hear in colour.", 3, 30),
        ("Oat latte and a pastry", "One pastry, to share. She had the flaky bits. Your jumper had the rest.", 11, 52)
    ]
}
