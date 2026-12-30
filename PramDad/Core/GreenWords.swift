import Foundation

/// What happens at Teapot Green, in order, and what everybody says about it.
extension Green {
    public static let turns: [Turn] = [
        Turn(
            thing: .egg, call: "EGG!", hint: "The fried egg", at: Spot(-6.3, -2.6),
            steps: [
                Step("Hold both hands", .on, 1.7, -7.7, -3, "ready", "Dad", "On three. One, two... you've gone on two."),
                Step("Boing", .hop(0.2), 2.6, -7.7, -3, "ready", "baby", "Boing! Boing! (Hiccup.) Boing!"),
                Step("Bigger boing", .hop(0.34), 3.0, -7.7, -3, "ready", "Dad", "Higher? You've just had lunch. So have I.")
            ], end: "Off the egg. Never thought I'd say that so often."),
        Turn(
            thing: .toast, call: "Hiding!", hint: "The toast", at: Spot(-6.775, 9.75),
            steps: [
                Step(
                    "Look behind this toast", .look, 2.0, -9.0, 8.3, "stand", "Dad",
                    "Is she behind this one? No. That's just toast."),
                Step("And this toast", .look, 2.0, -7.9, 8.3, "stand", "A slice of toast", "(giggling)"),
                Step("Found you!", .found, 2.8, -6.0, 8.5, "ready", "baby", "How you know?")
            ], end: "Very good hiding. I could only see all of you."),
        Turn(
            thing: .gate, call: "Bye bye!", hint: "The gate. It's shut", at: Spot(0, 13.0),
            steps: [
                Step(
                    "Hold her hand", .lead, 5.0, -0.5, 13.0, "lend", "Dad",
                    "It's shut, poppet. I checked. Then I checked it again.")
            ], end: "That's why there's a gate. And why I'm this tired."),
        Turn(
            thing: .teapot, call: "BIG TEAPOT!", hint: "The teapot", at: Spot(-3.25, -5.25),
            steps: [
                Step(
                    "Hold her hand up the steps", .climb, 4.2, -1.7, -5.3, "lend", "Dad",
                    "One hand on the rail, one hand on me. Up we go."),
                Step(
                    "Arms out at the spout", .slide, 2.9, 6.35, -4.0, "ready", "Dad", "Ready! I've warmed up. I haven't. Come on!"
                ),
                Step("Again! Up the steps", .climb, 4.0, -1.7, -5.3, "lend", "baby", "Again. Again. Again."),
                Step("Arms out at the spout", .slide, 2.9, 6.35, -4.0, "ready", "Dad", "One cup of toddler, please. No sugar.")
            ], end: "Poured beautifully. Two sugars and no socks."),
        Turn(
            thing: .lemon, call: "Lemon go round!", hint: "The lemon", at: Spot(6.2, 2.2),
            steps: [
                Step(
                    "Stop the lemon first", .still, 2.4, 6.5, 1.4, "lend", "Dad",
                    "We never board a moving lemon. That's just manners."),
                Step("Lift her on", .on, 1.8, 6.45, 1.4, "ready", "baby", "Me drive."),
                Step("Push, at a walk", .spin, 9, 6.45, 1.4, "lend", "Dad", "Nice and slow. I get dizzy, and I'm on the grass.")
            ], end: "Off you get. Mind the lemon. Thank the lemon."),
        Turn(
            thing: .spoon, call: "Spoon!", hint: "The seesaw spoon", at: Spot(7.9, 9.9),
            steps: [
                Step("Lift her on", .on, 1.8, 7.45, 9.25, "ready", "Dad", "Hold on tight. You've picked the end with no jam."),
                Step("Down you go", .down, 2.0, 7.45, 9.25, "lend", "Another dad", "Ours has had porridge. You'll need to push."),
                Step("And up", .up, 5.4, 7.45, 9.25, "lend", "Dad", "It's not a competition. We're winning, though.")
            ], end: "A draw. We all shook hands. One was sticky."),
        Turn(
            thing: .jelly, call: "Wobbly!", hint: "The jelly", at: Spot(0.9, 4.6),
            steps: [
                Step("Wobble the jelly", .wobble, 2.8, 1.5, 3.7, "ready", "baby", "Is it cold? Is it asleep? Is it Grandad?"),
                Step(
                    "Share the rice cakes", .share, 4.6, 2.1, 4.9, "lend", "Dad",
                    "I packed four. There are nine children. I've had none.")
            ], end: "She shared! Hers was licked first, but she shared."),
        Turn(
            thing: .swing, call: "Swing! Me!", hint: "The egg cup swings", at: Spot(9.2, -10.95),
            steps: [
                Step("Lift her in", .on, 1.9, 9.2, -9.65, "ready", "Dad", "Round the back, never the front. And... in."),
                Step("Push, gently", .push(0.18), 3.2, 9.2, -9.65, "ready", "baby", "Higher! No. That one. That's higher."),
                Step("Same again", .push(0.26), 3.4, 9.2, -9.65, "ready", "Dad", "I could do this all day. I've got no choice."),
                Step(
                    "One last push", .push(0.3), 3.6, 9.2, -9.65, "ready", "Another mum",
                    "Is that your one last push? I'm on my ninth.")
            ], end: "That was the last one. The last last one."),
        Turn(
            thing: .home, call: "Not home!", hint: "The gate, together", at: Spot(0.6, 11.2),
            steps: [
                Step(
                    "\"Five more minutes\"", .talk, 2.8, -0.1, 10.6, "stand", "Dad",
                    "Five more minutes. That's for me, not for her."),
                Step("\"Time to go home\"", .talk, 2.8, -0.1, 10.6, "stand", "baby", "No. (Yawns.) No."),
                Step("Carry her out", .carry, 3.6, 0.1, 10.8, "ready", "baby", "Again tomorrow, Daddy.")
            ], end: "")
    ]
    /// Heard over the hedge.
    static let chatter: [(String, String)] = [
        ("Another mum", "Barnaby! We don't lick the lemon!"), ("Another dad", "Ada, share the spoon. It's a very big spoon."),
        ("Another dad", "I said five minutes. That was at ten o'clock."),
        ("Another mum", "Whose shoe is this? Oh. It's mine."),
        ("Somebody's gran", "He's had one biscuit. I've had nine."),
        ("Another dad", "Yes, it's a real egg. No, you can't take it home."),
        ("Somebody's gran", "In my day, the teapot was just a teapot."),
        ("Another mum", "Which one's mine? The sticky one. Oh, they're all sticky."),
        ("Another dad", "I came with two and I'm leaving with two. Any two."),
        ("Somebody's gran", "Lovely manners. Whose is he? Oh! He's ours!")
    ]
}
