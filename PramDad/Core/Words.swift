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
    /// Nearly Nigel goes for the phone and gets a banana, the wipes, a nappy, a page of the plan or nothing, in that order.
    public static let nearly: [[String]] = [
        ["He wanted my phone. He's got my banana. We'll both cope.", "That's my banana! The phone's zipped up, mate."],
        ["He's got the wipes! He'll find out what they're worth.", "He went for the phone and got the wipes. Clean getaway."],
        ["He's got a nappy. A used one. I was looking for a bin.", "That's a nappy, mate! Mind how you go. Really. Mind."],
        ["He's got page three of my plan. That's the snack page.", "He's stolen my plan! Now he'll be nine minutes late, too."],
        ["He grabbed some air. He got a good handful, to be fair.", "Missed! He said sorry. I said sorry. Lovely manners."],
        [
            "He's got one sock. Join the club, mate. We've only got one.",
            "That's her sock! The other one's been gone since June."
        ],
        ["He's got the sick cloth. That's not a pattern, mate.", "That's the muslin! It's warm. Don't ask why it's warm."],
        [
            "He's stolen the bath duck! It squeaks. We'll hear him coming.",
            "He's got the duck! He squeezed it. So did I, at first."
        ]
    ]
    public static let nigel = [
        "That's never a phone.", "Oh, not again.", "I had a feeling it was a bit light.", "Eleven years I've been doing this.",
        "Mum said I should've been a baker.", "Sorry! Lovely baby, by the way.", "I'll be honest, I can't see a thing in these.",
        "I only borrowed the scooter. It's my niece's.", "It said \"easy work\" online. Eleven years ago.",
        "Is this... is this warm?", "Same time tomorrow?", "I've got a phone at home. I just like the ride."
    ]
    /// Nearly Nigel, one visit at a time. What he gets, what Dad says and what he says. It goes somewhere, slowly, like him.
    public static let saga: [(prize: Int, dad: String, him: String)] = [
        (0, "He wanted my phone. He's got my banana. We'll both cope.", "That's never a phone."),
        (4, "It's him again. He got a good handful of air.", "Sorry! Lovely baby, by the way."),
        (1, "He's got the wipes! He'll find out what they're worth.", "Eleven years I've been doing this."),
        (2, "He's got a nappy. A used one. I was looking for a bin.", "Is this... is this warm?"),
        (0, "Another banana! I'd packed him one, to be honest.", "Ooh. You remembered."),
        (3, "He's got my plan. He'll be nine minutes late, too.", "Page four's good. \"Be spontaneous.\""),
        (5, "He's got one sock. Join the club, mate.", "Mum said I should've been a baker."),
        (6, "He's got the sick cloth. He's wearing it. As a scarf.", "Do you know what? It's cosy."),
        (7, "He's stolen the bath duck! We'll hear him coming now.", "It squeaks! I'm finished in this business."),
        (4, "He missed by a metre. I think he's stopped trying.", "I made scones last night. Just saying."),
        (0, "Banana number three. We should set up an account.", "It's for the banana bread. I've got orders."),
        (3, "That's not the plan. That's my shopping list, mate.", "Eggs, flour... You're a baker too!"),
        (5, "He's got the other sock! That's the pair!", "I'll knit her some. I knit now."),
        (4, "He just waved. He didn't even reach. I miss it already.", "Can't stop! I've got loaves in!")
    ]
    /// While London is being unfolded.
    public static let waits = [
        "Nobody has ever folded a map back. Not once.",
        "Going back for the wipes. Then for the keys. Then for the baby. Joking. She's here.",
        "Putting one very small arm into one very small sleeve.", "Asking the pram nicely. The pram is thinking about it.",
        "Looking for the other shoe. It was in the kettle.", "Leaving the house. Attempt four.",
        "Pigeons are getting into position.", "Counting the muslins. Eleven. There were twelve.",
        "Dad is just closing his eyes for one sec", "Checking the bag. Checking it again. Smelling the bag.",
        "She was asleep. Then you opened a crisp packet in Leeds.", "Warming up the rain, in case it's needed."
    ]
    /// While a scene for something that went wrong is being set up.
    public static let brakes = [
        "Brake on. Deep breath.", "Pulling in. Brake on. Looking calm.", "Don't panic. Panic later. Book it in.",
        "You've read about this. It was a leaflet.", "Sleeves up. Sleeves further up.", "This is fine. This is completely fine.",
        "Somebody should film this. Nobody film this."
    ]
    public static let quiet = ["Nearly home.", "Lights on. Kettle on.", "One more street."]
    public static let fundraiser = [
        "Hiya! Love the pram! No? Have a gorgeous day!", "Have you got two min... No. You've got a baby. Go!",
        "Nobody's stopped since ten. The baby waved. I'm made up.", "It's for a good cause! So's getting her home. Bye!"
    ]
    public static let bumpInto = [
        "Sorry!", "So sorry!", "Excuse us! She steers, I just push.", "Sorry! After you. After the pram. After you.",
        "Sorry, mate. I passed my car test third time.",
        "Oops, sorry! Lovely shoes.",
        "After you. No, after you. We could be here till Tuesday.", "Thank you! You're my favourite person since breakfast."
    ]
    /// Something wants him, and he is in the road.
    public static let across = [
        "Over the road first. Then the world.", "Pavement first. Everything else second.",
        "Across we go. It can wait. It's never waited, but it can."
    ]
    /// Going fast.
    public static let whee = [
        "(giggles)", "(giggles so hard she gets hiccups)", "Eeeeee!", "(giggles, then looks round to check you're still there)",
        "(one enormous laugh, from somewhere near her feet)"
    ]
    public static let puffed = [
        "Faster than a pigeon! It was a slow pigeon. It still counts.",
        "I used to run for fun. This is fun. I can't feel my knees.",
        "Hold on, poppet! That's you holding on. I'm holding on.", "We just overtook a man in running shoes! Don't look back.",
        "Whee! That was me. I did the whee."
    ]
    public static let hush = ["Fast, but quiet. Like a librarian on wheels.", "She's asleep. We're a very smooth getaway."]
    /// The run button, while she is walking.
    public static let legs = [
        "Little legs! Her speed. Hop in the pram if you fancy a run.", "She's running already. That's her running.",
        "She holds the pram, I hold the pram, and nobody's running."
    ]
    public static let down = ["(wriggles) Down! Feet!", "Me walk!", "Out! Shoes!"]
    /// Near a road she rides, strapped in.
    public static let roadAhead = [
        "Road! In you hop. Straps on. Your chauffeur's nearly awake.", "Road ahead. Up you come. Feet off duty.",
        "Cars about, so you ride. You wave. I'll do the walking."
    ]
    /// Dad always walks next to the water.
    public static let waterSide = [
        "Swap sides! Dads go next to the water. It's in the manual.", "You that side. If anybody's falling in, it's me.",
        "Other side, poppet. I'll be the wall. I've been training for this."
    ]
    /// Water on both sides, so she rides.
    public static let waterBoth = [
        "Water both sides. In you hop. The ducks will wait.", "Up you come. You can wave at the ducks from there."
    ]
    /// When the player asks to let her out beside a road.
    public static let notHere = ["Not by the road, poppet. Shoes on standby.", "As soon as we're clear of the cars. Promise."]
    public static let upYouCome = [
        "Up you come. Straps on. Good view from there.", "In you hop. First class, this. There's a raisin."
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
        ["Daddy up.", "More bus.", "Me do it.", "What's that?", "(sings, one word)", "No shoe."],
        ["I do it.", "Why?", "Why, though?", "I not tired. (Yawns.)", "Daddy, that's a bus.", "(tells a pigeon about it)"]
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
