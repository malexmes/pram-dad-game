# Rules for anybody, or anything, that works on this game

These are the owner's permanent requirements. `tools/check.py` enforces what a script can. The rest is on you.

## Reliability is the release standard: 99.9% of sessions without a crash

- The street gets lighter by itself when a phone is old, hot, short of memory or saving its battery: `Core/Ease.swift` decides, `World/Comfort.swift` listens. Anything new on the street must obey it.
- No forced answers (`!`), and no audio engine. `tools/check.py` refuses both.
- A version may go to players only when that exact version has finished all seven days, the side missions and the long run (eight rounds of All at Once, on all four settings, with low-memory warnings and a trip to another app) without a stop.
- Tests cannot prove 99.9%. It takes about 3,000 sessions in a row without a crash to be 95% sure of it. Apple's crash reports from TestFlight and the App Store are the real measure. Say so.

## The regulars
- **Nearly Nigel** goes for Dad's phone at random and always misses. He never gets it, never touches the pram or the baby, and passes on Dad's right. He is a hopeless gentleman in a stripy top on a child's scooter. Never make him young, hooded or from a minority. He is pale, with silver hair, a silver beard and a bright blue woolly hat (`tools/nigel.py`, `Scooterist`), so that nobody can read him any other way, even in the shade.
- Doreen and Ron race prams on walking frames because they enjoy it. They start it, they win it and the joke is always on Dad. It is a walking race: nobody runs, she is strapped in, and it never happens within 2.5 metres of a road. Say "walking frame", never a brand name.
- **The charity fundraisers** stand outside stations. They are kind, saying no is fine, and no real charity is named or hinted at.

## The objective
People find it funny, relatable and enjoyable enough to play again and tell a friend. It must also never crash: that is the condition for everything else. No version goes to a player until all seven days, the side missions and All at Once have finished on that exact version without a crash. Every change is judged by both. Passing tests shows that it works. Only real parents playing it can show that it is fun, so never claim that it is until they have.

## The game
1. Native Swift. SwiftUI and SceneKit only. No web view, no outside packages, no internet.
2. iPhone first, portrait. At most four controls on screen at any time.
3. It must never crash. No force tries, no forced casts, no deliberate stops. Under 700 MB of memory on a phone.
4. Short days, a little friction, and no way to fail for ever.
5. Warm, funny and kind. It never pokes fun at parents, babies, faith, bodies or backgrounds. Strangers always help when they are asked.
6. Dads and babies come from six families. Pictures choose, not labels. Baby matches Dad unless the player says otherwise.
7. No parenting advice that goes against the NHS, even as a joke.
   - **The voice.** Warm, bright and British. Dad is new to this, he is learning, and the game is on his side. Say "you", "we" and "our". Write as people speak, so "it's" and "you're". Lead with what went well. Short sentences, the doer first. No sarcasm, no scolding, nobody is the butt of a joke. The laugh comes from how hard he is trying, from her being gloriously unhelpful, or from London being London. Put the surprise at the end, be oddly specific, bring a good joke back once and cut every spare word. Every joke is original, never taken from a comedian or a book. When something goes wrong, say what he learned or who helped.
   - **Safe and sensible.** Dad runs only when the player asks, with both hands on the handle and her strapped in. It is a quick step until she is six months old, never across a road or within 2.5 metres of one (there, the button is only a quick walk), never up to somebody's back and never while she is on her feet. When she is old enough to walk she still rides, strapped in, near any road (`World.roadside`). Beside water she walks on the far side of Dad, and with water on both sides she rides (`World.dry`). He slows at every kerb, looks both ways, every lane of traffic waits from then until he is across, he goes round a car and never through it (`GiveWay`), and anything drawn as tarmac is a road (`Tarmac`), pulls in with the brake on before he answers a phone, keeps one hand on the baby at a nappy change and never carries steps alone. The game never rewards rushing for a train, juggling an umbrella on the move or leaving the baby. Hot drinks have a lid and stay away from her. Nothing is dealt with while the pram is in the road: a call, a cry or trouble waits for the pavement (`Director.across`).

## The law
8. Every part is original, CC0, open data or open source, and is listed in `docs/ASSET_LICENSING.md` before it is used.
9. No brand, logo, livery, line name, operator or shop. No likeness of a real person. **If in doubt, leave it out.**
10. No claim of a link with any London body. The disclaimer stays in the app.
11. Never say that no permission is needed unless the licence has been read.
12. Never invent a real timetable or a real facility. What the map does not say is "unknown".

## The code
13. `Core` holds the rules and imports no drawing code. `World` holds the 3D street and knows no screens. `App` holds screens and sound.
14. One file, one job. None over 560 lines.
15. Every change passes `swift test` and `python3 tools/check.py`. Then the iPhone build plays all seven days by itself.
16. Say only what is true: written, built, tested in the simulator, tested on a phone, on TestFlight, submitted, approved. Measure, do not guess.

## Safety
17. Never commit private keys, passwords, API keys or signing credentials.
18. Never destroy the original repository.
19. Do not submit to Apple without the owner's explicit approval.
20. Do not collect precise GPS information unless there is a clearly justified and separately approved feature.
21. No purchases or adverts until the owner agrees to a proposal. The owner asked for an optional sign-in on 29 December 2026: light, never required, and switched off until [docs/ACCOUNT.md](docs/ACCOUNT.md) is done.
22. The owner, creator, author and committer is always Andrew Jude Rajanathan. Set `git config user.name "Andrew Jude Rajanathan"` and `git config user.email "malexmes@users.noreply.github.com"` before the first commit. No co-author lines and no tool names in commits.

British English. Short sentences. No Oxford comma and no em dashes.
