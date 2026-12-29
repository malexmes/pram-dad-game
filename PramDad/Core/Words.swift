import Foundation

/// What Dad says. He is new to this, he is kind, he looks where he is going, and he is getting better at it.
public enum Words {
    public static let pushing = [
        "Both hands on, nice and steady. Off we go!", "I just said sorry to a bollard. Better safe than sorry!",
        "So much history here. I'll look it up for you later.", "Kerb coming up. Nice and gentle. There we go!",
        "You're wonderful company, you know.", "The map said nine minutes. We'll take our time.",
        "Can you smell that? Fresh bread! Or is it you?", "Let's stop and send a photo home. They'll love this.",
        "We're doing really well. No rush at all.", "Look, a bus! And another one! Isn't London brilliant?",
        "Page four of my plan just says \"enjoy it\". So let's.",
        "Look, a zebra crossing. We always wait for the cars to stop.", "I took a wrong turn, but look what we found!",
        "Your first time here. Mine too, really.",
        "I checked the wheels this morning. All good.",
        "Home in time for bath and a story. That's the plan."
    ]
    public static let tired = [
        "I'm a bit tired, but I wouldn't miss this.", "Early start, wasn't it? You were very chatty.",
        "Shall we find a coffee? And a nice sit down.", "I found my keys in the fridge. We're all learning.",
        "You slept three hours in a row! I'm so proud.", "I said good morning to a statue. Very polite of me."
    ]
    public static let wired = [
        "That coffee's done the trick. What a day!", "I feel brilliant. Shall we sing something?",
        "We could go anywhere! Let's stick to the plan.", "I've had a brilliant idea. More days like this."
    ]
    public static let anxious = [
        "Are you warm enough? Let me check. Yes, perfect.", "Wipes, nappies, spare hat. Yes, we've got everything.",
        "Just checking on you. You're absolutely fine.", "I've never done this before. I think we're doing OK.",
        "What if it rains? Then we'll use the cover. Good."
    ]
    /// At every kerb. He stops, he looks, and he tells her why.
    public static let crossing = [
        "Stop, look and listen. All clear? Off we go.", "Look right, look left, look right again. Lovely.",
        "They've stopped for us. Say thank you!", "We always look both ways, don't we?", "Nice and steady across. Both hands on."
    ]
    public static let bumpInto = [
        "Sorry!", "So sorry!", "Excuse the pram.", "Sorry! After you.", "Sorry, mate. Still learning.",
        "Oops, sorry! Lovely shoes.",
        "After you. No, please, after you!", "Thank you. That's so kind."
    ]
    /// What Dad says about pigeons, a dog, balloons and somebody waving, in that order.
    public static let sights: [[String]] = [
        [
            "Pigeons! Shall we count them? One, two, three...", "Hello, pigeon! Isn't he smart?",
            "Look, birds! Can you say bird?",
            "Let's say hello to the pigeons."
        ],
        [
            "Look, a dog! We always ask before we stroke.", "Little legs, big day out. Just like you.",
            "What a happy dog. What a waggy tail!",
            "Woof! That's dog for good morning."
        ],
        [
            "Balloons! Aren't they lovely?", "Red, yellow, green! You're so clever.",
            "Somebody's having a party. How lovely!", "Look up! Balloons! Wave to them."
        ],
        [
            "Somebody waved! Let's wave back.", "Good morning! Lovely day, isn't it?",
            "They smiled at you! Everybody does.",
            "Another dad! We're all in this together."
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
        ("Flat white", "Lid on, in the holder, well away from little hands. The barista already knows your name.", 6, 38),
        ("Double espresso", "A quick one at the counter. Just what you needed.", 3, 30),
        ("Oat latte and a pastry", "One pastry to share, and ten minutes to sit down together.", 11, 52)
    ]
}
