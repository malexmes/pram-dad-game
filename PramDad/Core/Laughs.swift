import Foundation

/// Work rings, and Nearly Nigel comes back. Each day has one of these that is sure to turn up.
extension Trouble {
    public static let calls: [Spanner] = [
        Spanner(
            id: "call_quick", title: "Just a quick one",
            text:
                "Work's ringing. \"It's just a quick one.\" It's never been a quick one. The last quick one had a lunch break. She's got a rattle, and she isn't afraid to use it.",
            hint: "Your pocket's buzzing. It isn't good news. It's Gary.", hurt: [.fun: 16, .happiness: 14, .comfort: 8],
            place: .street,
            from: 2, to: 7,
            choices: [
                Choice(
                    "take", "Pull in, brake on, take the call", game: .mute, min: 12, [.fun: 8], mood: 1,
                    good:
                        "You said \"let's take that offline\" with a sock on your shoulder. They've asked you to lead the project. You don't know what the project is.",
                    bad: "They heard all of it. Gary said the rattle was the clearest point anybody's made since March."),
                Choice(
                    "baby", "Let her answer it", game: .catching, min: 10, [.fun: 12, .happiness: 6], mood: 1, kind: true,
                    good:
                        "\"Ba,\" she said. There was a pause. \"She's right, you know,\" said Gary. The meeting's been cancelled.",
                    bad: "She hung up on Gary. You've wanted to do that for six years. You've never been prouder."),
                Choice(
                    "ring", "Let it ring", min: 6, [.happiness: 4], mood: 1,
                    good:
                        "They sent a message. \"No worries, sorted it.\" It took them eleven seconds. It would've taken you all a week."
                )
            ]),
        Spanner(
            id: "call_camera", title: "Cameras on, everybody",
            text:
                "It's a video call. Eight little faces, and one of them's you. There's carrot on your forehead. It's been there since breakfast. You've been to a bank like this.",
            hint: "\"Shall we all pop our cameras on?\" Oh no.", hurt: [.fun: 14, .happiness: 8], place: .street, from: 3, to: 7,
            choices: [
                Choice(
                    "nod", "Nod wisely and hold that button", game: .mute, min: 9, [.fun: 10], mood: 3,
                    good:
                        "You nodded eleven times. You've agreed to something in Leeds. Nobody mentioned the carrot. Three of them have sent you a carrot.",
                    bad: "She did her own closing remarks. They were loud, and they were mostly B. She got a round of applause."),
                Choice(
                    "swap", "Point the camera at her", min: 3, [.happiness: 16, .fun: 12], mood: 4, kind: true,
                    good:
                        "Eight people said \"aww\". The boss got his own baby. Somebody fetched a cat. It's the best meeting they've ever had, and nothing was decided."
                ),
                Choice(
                    "wall", "Point it at a nice wall", min: 2, [.fun: 4], mood: 2,
                    good: "They think you've redecorated. Two of them have asked for the colour. It's a bus shelter.")
            ]),
        Spanner(
            id: "call_share", title: "You're sharing your screen",
            text:
                "\"Can everybody see that?\" They can. It's not the sales figures. It's four hundred and twelve photos of her asleep. They're all the same photo. They'd like you to go on.",
            hint: "Somebody on the call just said \"aww\". That's not a sales noise.", hurt: [.fun: 14, .happiness: 8],
            place: .street,
            from: 4, to: 7,
            choices: [
                Choice(
                    "present", "Present the photos as if you meant to", game: .mute, min: 9, [.fun: 10], mood: 4,
                    good:
                        "\"As you can see, naps are up nine per cent.\" They asked for a copy of the slides. Finance would like to see March again.",
                    bad:
                        "She presented the last bit herself. She threw the phone. It was the strongest finish of any talk this year."
                ),
                Choice(
                    "stop", "Find the button that stops it", game: .dash, min: 3, [.fun: 8], mood: 2,
                    good: "Found it! They clapped. Then somebody asked if they could have the one with the hat.",
                    bad:
                        "You pressed them all. You've raised your hand, sent a heart and left your own meeting. It went well after that."
                ),
                Choice(
                    "honest", "\"Sorry, that's my daughter\"", min: 2, [.happiness: 12], mood: 4, kind: true,
                    good:
                        "Everybody showed you theirs. One's a tortoise. He's called Keith, he's forty, and he's doing really well."
                )
            ])
    ]
    public static let nigel: [Spanner] = [
        Spanner(
            id: "nigel_back", title: "Nearly Nigel's come back",
            text:
                "The man on the small scooter rolls up. He's holding one of your nappies at arm's length, between two fingers. \"I think this is yours,\" he says. \"I've looked inside. I wish I hadn't.\"",
            hint: "That scooter again. It's coming back very slowly.", hurt: [.fun: 8], place: .street, from: 2, to: 5,
            choices: [
                Choice(
                    "wipes", "Give him some wipes", min: 3, [.happiness: 12, .fun: 8], mood: 4, needs: .wipes, kind: true,
                    good:
                        "He used nine. He told you about the baking. \"Mum always said I'd good hands.\" You both looked at his hands. You gave him a tenth."
                ),
                Choice(
                    "grip", "Say thank you, and hold on to the phone", game: .grip, min: 2, [.fun: 14], mood: 3,
                    good:
                        "He had another go while you were saying thank you. He's got your thumb. You shook hands on it. It seemed the polite thing.",
                    bad:
                        "He had another go, and dropped his own phone in your pram. You gave it back. He said he'd never felt so seen."
                ),
                Choice(
                    "keep", "\"No, no. You keep it\"", min: 1, [.fun: 8], mood: 2,
                    good:
                        "He was too polite to say no. He rode off with it in his basket. It's the first thing he's ever got away with."
                )
            ]),
        Spanner(
            id: "nigel_baker", title: "Nearly Nigel's got news",
            text:
                "He's not on the scooter. He's in an apron, holding a paper bag. \"I've done it. I'm a baker. Four mornings a week.\" He looks at your phone. He looks at the bag. You can see him thinking about it.",
            hint: "Somebody's coming, and he smells of warm bread.", hurt: [.fun: 8], place: .street, from: 6, to: 6,
            choices: [
                Choice(
                    "bun", "Say yes to a bun", min: 4, [.food: 20, .happiness: 16], mood: 5, kind: true,
                    good:
                        "It's a lovely bun. She had half, and told him \"more\". He had to sit down. \"Nobody's ever wanted me to come back before,\" he said."
                ),
                Choice(
                    "grip", "One last go, for old times' sake", game: .grip, min: 2, [.fun: 18], mood: 4, kind: true,
                    good:
                        "You held the phone out. He missed. You both had a bit of a cry. He's still got it. He's still never got it.",
                    bad:
                        "He got it! He actually got it! It was a rice cake. He screamed anyway. He's having it framed."
                ),
                Choice(
                    "scooter", "Ask about the scooter", min: 2, [.fun: 10], mood: 3,
                    good:
                        "\"Oh, I still do Thursdays,\" he says. \"You can't just stop a career.\" He's put a basket on it, for the rolls."
                )
            ])
    ]
    /// The one that every player should see on that day. There is none on the first day out, when everything is news.
    public static func star(_ episode: Int) -> Spanner? {
        switch episode {
        case 2: calls[0]
        case 3: nigel[0]
        case 4: calls[1]
        case 5: calls[2]
        case 6: nigel[1]
        default: nil
        }
    }
}

extension Rush {
    /// What comes down the line while Dad has a thumb on the button. A different call each time.
    public static let calls: [(noises: [String], questions: [String])] = [
        (["WAAAH", "BUS", "SQUAWK", "WAAAH"], ["\"What do you think?\"", "\"Can you hear us?\"", "\"Shall we say Friday?\""]),
        (["BABABA", "DRILL", "PIGEON", "NO!"], ["\"Quick one for you?\"", "\"Is that a duck?\"", "\"Can you own that?\""]),
        (["RATTLE", "BURP", "BURP AGAIN", "SIREN"], ["\"Was that a yes?\"", "\"Any blockers?\"", "\"Do you want a minute?\""]),
        (
            ["\"DADA!\"", "LEAF BLOWER", "\"DADA! POO!\"", "TROMBONE"],
            ["\"How's the pipeline?\"", "\"Sorry, how's the what?\"", "\"Same time tomorrow?\""]
        )
    ]
    public static let muted = [
        "You're on mute! Best thing you've said all day.", "You're on mute! They're nodding anyway.",
        "You're on mute! That was your good idea, too."
    ]
    public static let overheard = [
        "They heard that.", "They heard that. They're writing it down.", "They heard that. Gary says bless her.",
        "They heard that. It's in the minutes."
    ]
}

extension Words {
    /// Doreen and Ron race prams, on walking frames, for fun. They have never lost.
    public static let challenge = [
        "Walking race! No running. One foot on the floor.", "Eighty-odd, and undefeated. Shall we?",
        "Straps on? Good. You and me, to that lamp post.", "I'll give you a head start. No, I won't.",
        "New hip. Both sides. Try and keep up."
    ]
    public static let racing = [
        "Oi! That was nearly a jog! I'm watching your knees!", "This is my slow one. My fast one's at home!",
        "Come on, slowcoach! I've a bus at ten past!", "Hello, sweetheart! Is he always this slow?",
        "Is that thing in reverse, love?"
    ]
    public static let won = [
        "Won by a tennis ball!", "I let the baby come second. You came third.",
        "Nine hundred and twelve in a row. Well walked, love.",
        "Same time Thursday? Bring a faster baby.", "I'd have a sit down, but I'm not tired."
    ]
    public static let lost = [
        "We walked it very safely. We lost it very safely.", "Overtaken. By tennis balls. And you're laughing!",
        "In my defence, that's four legs against two.", "Whose side are you on? You're on hers. Fair enough.",
        "We don't tell Mummy about this one."
    ]
    /// After three, five and ten goes at the phone.
    public static func goes(_ n: Int) -> String? {
        switch n {
        case 3: "That's three goes. I'm starting to look forward to it."
        case 5: "Five goes! He waved at me that time. I waved back."
        case 10: "Ten goes. We should get him a card."
        case 20: "Twenty goes. He knows my birthday."
        default: nil
        }
    }
}
