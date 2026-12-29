import Foundation

/// What Dad says. He narrates everything. The baby is a tough crowd.
public enum Words {
    public static let pushing = [
        "On your left. My left. Everybody's left.", "Sorry. Sorry. That was a bollard. Sorry.",
        "This is a load of history, this. All of it.", "Kerb. Easy. Easy. Beautiful parking.",
        "One day you will push me. Think about that.", "This was nine minutes on the map. The map has no children.",
        "Smell that? That is London. And possibly you.", "We should send a photo home. Nineteen photos sent.",
        "We are making excellent time. We are not.", "Look, a bus! And another. And... that is just buses.",
        "Page four of the plan says enjoy it. Page four is laminated.",
        "I read that babies like high contrast. There, a zebra crossing. You are welcome.", "I am not lost. I am curating.",
        "When I was your age I had never been anywhere.",
        "That wheel did not squeak before I noticed it.",
        "I said we would be back by bath time. I was not specific about which."
    ]
    public static let tired = [
        "Did I shut the front door? I shut it. I looked at it.", "I have been awake since a different day.",
        "Coffee. It is not a want. It is plumbing.", "I put my keys in the fridge. They are safe there.",
        "Three hours. In a row, that would be a holiday.", "I just said good morning to a statue."
    ]
    public static let wired = [
        "I can hear colours. Good colours.", "Who needs sleep? Not me. Never again.",
        "We could walk to Wales. Shall we walk to Wales?", "I have had a brilliant idea and forgotten it. Twice."
    ]
    public static let anxious = [
        "Is she too hot? She is too hot. She is cold.", "Have I got the wipes? I have the wipes. Have I got them, though?",
        "You are breathing. Good. I will check again in a minute.", "Everybody else looks as if they have done this before.",
        "What if it rains? What if it does not rain and I look foolish?"
    ]
    public static let bumpInto = [
        "Sorry!", "So sorry.", "Excuse the pram.", "Sorry, was that your foot?", "Sorry, mate.", "Oops. Lovely shoes.",
        "After you. No, after you.", "Wide load. Sorry."
    ]
    /// What Dad says about pigeons, a dog, balloons and somebody waving, in that order.
    public static let sights: [[String]] = [
        [
            "Pigeons! Four of them. A meeting.", "A pigeon with somewhere to be.", "Look, birds. City birds. They commute.",
            "Say hello to the pigeons. They were here first."
        ],
        [
            "Dog! Real dog!", "Short legs. Big day. We know the feeling.", "That dog is having a better walk than me.",
            "Woof. That is dog for good morning."
        ],
        [
            "Balloons! Not ours. Lovely, though.", "Red. Yellow. Green. That is school done.",
            "Somebody has lost a party.", "Balloons! No, we cannot. Because. Look, a wall!"
        ],
        [
            "Somebody waved! I waved. We may never know why.", "Morning! Afternoon. Hello.",
            "They smiled at you. Everybody smiles at you.",
            "A fellow parent. You can tell by the eyes."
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
        ("Flat white", "The usual. The barista has started making it when she sees the pram.", 6, 38),
        ("Double espresso", "Ninety seconds. No conversation. Pure function.", 3, 30),
        ("Oat latte and a pastry", "The pastry is for sharing. The pastry was not shared.", 11, 52)
    ]
}
