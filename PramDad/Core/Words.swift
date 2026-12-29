import Foundation

/// What Dad says. He narrates everything. The baby is a tough crowd.
public enum Words {
    public static let pushing = [
        "On your left. My left. Everybody's left.", "Sorry. Sorry. That was a bollard. Sorry.",
        "This is a load of history, this. All of it.",
        "We are making excellent time. We are not.", "Look, a bus! And another. And... that is just buses.",
        "Page four of the plan says enjoy it. Page four is laminated.",
        "I read that babies like high contrast. There, a zebra crossing. You are welcome.", "I am not lost. I am curating.",
        "When I was your age I had never been anywhere.",
        "That wheel did not squeak before I noticed it.",
        "Your mum said back by bath time. Your mum was not specific about which."
    ]
    public static let tired = [
        "Did I shut the front door? I shut it. I looked at it.", "I have been awake since a different day.",
        "Coffee. It is not a want. It is plumbing.", "I just said good morning to a statue."
    ]
    public static let wired = [
        "I can hear colours. Good colours.", "Who needs sleep? Not me. Never again.",
        "We could walk to Wales. Shall we walk to Wales?", "I have had a brilliant idea and forgotten it. Twice."
    ]
    public static let anxious = [
        "Is she too hot? She is too hot. She is cold.", "Have I got the wipes? I have the wipes. Have I got them, though?",
        "What if it rains? What if it does not rain and I look foolish?"
    ]
    public static let bumpInto = [
        "Sorry!", "So sorry.", "Excuse the pram.", "Sorry, was that your foot?", "Sorry, mate.", "Oops. Lovely shoes."
    ]
    public static let sights = [
        "Bus!", "Dog! Real dog!", "Big clock.", "That is a very old wall.", "A pigeon with one leg. Respect.", "Boat!",
        "A man dressed as a different man."
    ]
    public static let baby: [[String]] = [
        ["Aaah.", "Ooo.", "(smiles at you, then hiccups)"], ["Ha!", "Eeeee!", "(gasps at a drain)"],
        ["Bababa.", "Pfffft.", "(chews the strap)"],
        ["Dada!", "Mama? (He is not Mama.)", "(claps, for no reason)"], ["No.", "Bus!", "(waves bye-bye to a bench)"],
        ["Daddy up.", "More bus.", "No shoe."]
    ]
    public static let cafes = ["COFFEE"]  // no name at all: every good pun is somebody's shop
    public static let orders: [(name: String, line: String, minutes: Int, energy: Double)] = [
        ("Flat white", "The usual. The barista has started making it when she sees the pram.", 6, 38),
        ("Double espresso", "Ninety seconds. No conversation. Pure function.", 3, 30),
        ("Oat latte and a pastry", "The pastry is for sharing. The pastry was not shared.", 11, 52)
    ]
}
