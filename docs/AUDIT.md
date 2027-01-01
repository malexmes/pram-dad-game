# Audit: what was asked for, what was done, and the proof

Date: 1 January 2027. Build checked: `2998828`.

**How to read this.** *Pass* means it is done and the proof is named. *Part* means some of it is done, and the gap is stated. *Yours* means only the owner can do it. Nothing is marked Pass on trust.

**In short.** Of the 22 wishes in your brief, 20 pass and 2 pass in part. Of Apple's 23 rules that apply, 21 pass, 1 passes in part and 1 is yours. Nothing fails. What is left needs a real phone.

### The test player's results

A player inside the app plays each day from the first screen to the last, using the same thumb stick as you. The build fails if it never reaches the end or the app stops. In this run its log says STUCK once, on day 5. That was the test leaving the game for the phone's Settings: the game was paused, so nobody moved. The film shows it coming back and walking on.

**Newest full run, `2998828`**

| | Result | Length | Most memory | Longest freeze while opening | Longest pause after the first street opens |
|---|---|---|---|---|---|
| Day 1 | Gold Dad 93 | 10.7 min | 261 MB | 5.2 s | 2.7 s |
| Day 2 | Silver Dad 86 | 10.3 min | 231 MB | 5.5 s | 3.6 s |
| Day 3 | Gold Dad 91 | 9.2 min | 268 MB | 4.6 s | 2.8 s |
| Day 4 | Gold Dad 91 | 8.7 min | 290 MB | 4.3 s | 2.5 s |
| Day 5 | Gold Dad 91 | 11.4 min | 284 MB | 4.8 s | 1.9 s |
| Day 6 | Gold Dad 92 | 11.7 min | 246 MB | 3.5 s | 2.7 s |
| Day 7, the playground | Gold Dad 90 | 13.3 min | 279 MB | 4.1 s | 1.2 s |
| Side missions, small iPhone | Two done | 5.1 min | 257 MB | 3.7 s | 2.7 s |
| Side missions, iPad | Two done | 4.9 min | 241 MB | 4.3 s | None over 1.2 s |
| All at Once, twice | 97 and 96 | 5.6 min | 249 MB | 4.3 s | 3.3 s |

These are simulator figures, on shared test computers that are often badly overloaded. They say nothing exact about a real phone. Pauses under 1.2 seconds are not counted. The last column counts later loading screens as well as walks.

**How often it has stopped.** Three times, all while opening a screen, and each cause is dealt with. iOS once closed day 4 as it opened. On 29 December an older build stopped 11 seconds after opening, when Apple's sound service did not answer for nine seconds. The sound now has its own queue. On 1 January the new look stopped as All at Once opened, on the newest iPhone software, because a black and white picture had been saved in grey. Every picture the game draws is now full colour, and a check in `tools/check.py` stops it coming back. This full run came after that, and nothing stopped. That is a good sign and not proof. To show 99.9%, about 3,000 sessions without a stop are needed, and only Apple's own reports from real phones can give that.

**Memory, measured as a phone counts it.** The simulator leaves out most of the graphics memory. A real Mac does not, and the same app played there reached 479 MB at most, over days 1 and 4 and All at Once. The limit you set is 700 MB. Before the map was packed smaller, the worst moment was 918 MB. A real iPhone has not been measured.

**Still open: the first seconds.** In the simulator the screen freezes for a few seconds just after the app opens, while iOS draws the first 3D picture. Once, on a very overloaded computer, it lasted 82 seconds. The game did about 3 seconds of work in that time, so it was waiting. The first change took most of the freeze off the opening screen and moved it to the next one. A second change was aimed at that. It averaged 4.2 seconds over nine launches with it and 3.6 seconds over nine without it, so there is no proof that it helped. The test computers vary too much to say more. Look for it on your phone.

**Still open: short pauses in a walk.** The picture sometimes stops for a second or two. In one test, day 5 stopped for 28 seconds. It has not happened again in any play of day 5 since, and the cause was not found. Coming back from another app can also hold the picture still for a few seconds: 4.9 seconds once, on day 4. On your phone, look for any stop longer than a blink and note where it was.

**Safety, checked on film.** The films of the last three versions were read as rows of stills for anything a careful parent would mind. Four things were found and changed. Cars in every lane now wait while the pram crosses. Dad goes round a stopped car or bus and never through it: a separate test walks him at one from every side, and he can be seen going round a bus in All at Once. When she is old enough to walk she still rides, strapped in, near any road. Beside water Dad walks at the edge and she walks on his far side. The test player now fails the build if she is on foot in a road, if she walks beside water for more than three seconds, or if the pram is ever inside a car.

**Seen and left alone.** In Parliament Square the marked way follows a road for a few seconds. Dad walks there, never runs, and cars wait. A tree trunk can fill the picture for a moment when the camera swings, seen once in King's Cross. The moment when she changes sides beside water has been written, but the test player has not come across it on film yet.

## 1. Your brief, line by line

| # | Wish | Result | Proof | Gap, if any |
|---|---|---|---|---|
| 1 | A father crosses London with a baby: ready, travel, 10 km, home for bath | Pass | Films of days 1 to 6. `Core/Day.swift`. Every day must reach the end screen or the build fails | |
| 2 | Its own identity, not a wrapper | Pass | Swift only, no web view. `check.py`: "No web view", "No code from the earlier game" | |
| 3 | Home and destination stations, simulated times, catch or miss the train | Pass | Nine homes, five places to get off. The platform screen. The test player misses a train on day 2, on film | Fares are left out. The brief said "if appropriate", and real prices go out of date |
| 4 | Train, underground, bus. Only walking counts | Pass | `DayTests`, routes in `Core/Day.swift` | Underground and bus rides are short scenes, not driven or walked through |
| 5 | A baby with moods | Pass | Seven needs in `Core/Day.swift`. The balance test plays 400 days | |
| 6 | Grows from real sources | Pass | [BABY.md](BABY.md): WHO lengths, NHS milestones | |
| 7 | Poo explosions far from a changing table | Pass | `Core/Spanners.swift`. On film | |
| 8 | A premium pram of no known make, mittens, coffee holder | Pass | Own design in `tools/pram` | No design register search was made |
| 9 | Steps, lifts, strangers who must be asked | Pass | 2,229 real steps and 246 lifts from OpenStreetMap. The shy "ask" game comes up on the steps, and in the Lincoln's Inn mission. A stranger always says yes. Not caught on film by the test player yet | Lift working status is not known, and the game says so |
| 10 | A real London to explore | Pass | 881 map tiles, 16,197 buildings. All the places on your last list. A test walks all 29 streets on every build: each finish can be reached, almost no step leaves solid ground (at worst 2 in 100, at the edge of the lake in St James's Park) and at least 86% of every way is off the road | Greenwich and Richmond are outside this first map |
| 11 | Side missions | Pass | Eleven, in Wander London. Two are played on film | |
| 12 | Everyday hazards, never frightening | Pass | `Core/Spanners.swift` | |
| 13 | Short days | Pass | 5 to 7 minutes a day for the test player. A person who looks around takes longer | |
| 14 | Medals, badges, lasting statistics | Pass | `Core/Score.swift`, the notebook screen on film | |
| 15 | Realistic, homely, cute music, matching icon | Part | The films. Four CC0 tunes, in the licence register. The owner has heard samples and is happy with them for now | Taste is yours to judge. It is a small game for a phone, not a studio's |
| 16 | Six dads, six babies, mix and match | Pass | The family screen, on film | |
| 17 | Three or four buttons | Pass | Street screen: walk, care, map, look round | |
| 18 | Native, iPhone only, offline, under 700 MB, no crashes | Part | 346 MB at most over every play of the last ten versions. Two stops on older builds, answered at the top of this page | Measured in a simulator. A real iPhone has not been tried |
| 19 | Everything ours, CC0 or open. No brands. Disclaimer | Pass | [ASSET_LICENSING.md](ASSET_LICENSING.md). `check.py` reads the words and data for about 100 names. In the Credits | |
| 20 | App Store pack | Pass | [APP_STORE.md](APP_STORE.md), [PRIVACY.md](PRIVACY.md), [TESTFLIGHT.md](TESTFLIGHT.md), `docs/store` | |
| 21 | Clean parts, tests, documents, audit | Pass | [ARCHITECTURE.md](ARCHITECTURE.md). `check.py` fails the build if the parts mix | |
| 22 | Money proposal only. No submission | Pass | [MONETISATION.md](MONETISATION.md). Nothing has been sent to Apple | |

## 2. Apple's rules, one by one

Checked against the [App Review Guidelines](https://developer.apple.com/app-store/review/guidelines/) as published on 29 December 2026. Rules that cannot apply are grouped at the end.

| Rule | What Apple wants | Result | Proof |
|---|---|---|---|
| 1.1.1 | Nothing discriminatory or mean | Pass | The joke is always on Dad or the day. `check.py`: "No unkind words". No ethnic labels |
| 1.1.6 | No false features | Pass | Train times are labelled as simulated on the board |
| 1.1, 2.3.8 | Children in the game are shown suitably | Pass | Apple's rules, read on 30 December 2026, do not forbid children playing. They play dressed, in daylight, behind a shut gate, with grown-ups beside them. `GreenTests`: nothing starts until Dad is next to her |
| 1.3 | Kids category has its own rules | Pass | We do not choose it, and the listing does not say "for kids" |
| 1.4.1 | No unsafe health advice | Pass | Credits say it is not advice and send parents to a health visitor or the NHS |
| 1.5 | A way to reach the developer | Pass | Support address in the listing. The GitHub issues page is public |
| 1.6, 5.1 | Privacy | Pass | No permissions, and nothing is collected. The optional sign-in is written but switched off ([ACCOUNT.md](ACCOUNT.md)), so no part of it is offered or used. Policy linked and also shown in the app |
| 2.1 | Complete, no crashes, tested **on a device** | **Yours** | All days, two side missions and All at Once finish, in the simulator. Older builds were closed by iOS twice while opening: see the top of this page. Apple's wording is "tested on-device", so play it on your iPhone first |
| 2.3.1 | No hidden features | Pass | The test player exists only in the simulator build. It is not in the iPhone build |
| 2.3.3 | Screenshots show the game in use | Pass | `docs/store`: seven pictures from the game itself, enlarged by a tenth to the size Apple asks for |
| 2.3.6 | Honest age rating | Pass | Answers ready in APP_STORE.md |
| 2.3.7 | Unique name, 30 letters, no trade marks | Pass | Seven letters. A web search on 29 December found no other game or brand called Pram Dad. The owner searched the UK register by hand the same day, for similar marks with all words of "Pram dad": "No trade marks matching your search criteria were found". The owner also searched the App Store by hand at 10:26. The first results were an advert for a pregnancy app and a speedometer, and no Pram Dad was on that screen. Apple makes the final check when the name is reserved |
| 2.3.8, 2.3.9 | Icon and pictures fit all ages, and are ours | Pass | Rendered from our own models |
| 2.4.1 | Runs on iPad | Pass | Two side missions were played to the end on an iPad in the simulator |
| 2.4.2 | Does not drain the battery | Part | The street stops drawing when the game is put away. Battery use has not been measured on a phone |
| 2.5.1 | Public parts of iOS only | Pass | No private calls and no outside packages. The real iPhone build succeeds with Xcode 26 |
| 2.5.2 | Everything inside the app | Pass | Nothing is downloaded |
| 3.1 | Payments | Pass | There are none in this version |
| 4.1 | Not a copycat | Pass | Own idea, words and look. The music is CC0 and credited |
| 4.2 | More than a thin app | Pass | Seven days, eleven missions, All at Once, a dozen or so little games, a 3D city |
| 4.3 | Not spam | Pass | One app. No clones |
| 5.2.1 | No protected material | Pass | The licence register. No logos, liveries, roundel, black cab, hire bike or modern landmark. Place names are used as plain facts |
| 5.2.4, 5.2.5 | No hint of Apple's approval | Pass | None in the app or listing |
| 5.6 | Honest conduct | Pass | No fake reviews and no begging for stars |

Cannot apply, because the game has none of these: posts from users (1.2), contests and gambling (5.3), VPN (5.4), sign-in (4.8, while the optional one is switched off), adverts (2.5.18), web browsing (2.5.6), background work (2.5.4), location (5.1.5), subscriptions (3.1.2).

### How confident can we be?

| Measure | Count | Share |
|---|---|---|
| Rules that apply, fully proved now | 21 of 23 | 91% |
| All 32 rules looked at, with the 9 that cannot apply counted as met | 30 of 32 | 94% |
| The same, after you play it on your phone (job 1 below) | 31 of 32 | 97% |

The fairest single number is the first one: 91% proved, and 96% (22 of 23) after job 1. The last one, battery use, is measured on the phone as well.

That figure counts rules met, with proof. It is **not** a promise from Apple. A person there makes the decision, and no one can guarantee it.

## 3. Does anything look like "AI slop"?

| What reviewers and players complain about | Here | Proof |
|---|---|---|
| Generated pictures | None. No image generator was used. The icon and portraits are renders of our own 3D models | `tools/` holds the recipes |
| Generated or stock music | No generated music. Four CC0 tunes by a named composer | [ASSET_LICENSING.md](ASSET_LICENSING.md) |
| Empty filler text | Short jokes, written for this dad | `Core/Words.swift`, `Core/Episodes.swift` |
| Invented facts | Places come from a map with a date. Growth comes from the WHO | BABY.md, ASSET_LICENSING.md |
| Copied game with a new skin | No code from the earlier game | `check.py` |
| Broken or unfinished parts | A test player finishes every day on every build | The `play` job |

The credits say plainly: "Built with the help of AI coding tools". Apple does not ban that. Hiding it would be worse.

## 4. Only you can do these

| # | Job | Time | Why |
|---|---|---|---|
| 1 | Play all seven days on your iPhone. Note anything odd | 1 hour | Rule 2.1 |
| 2 | Done: the name was searched in the UK trade mark register and the App Store | | Rule 2.3.7 |
| 3 | Join the Apple Developer Program | 15 minutes, then Apple's checks | Needed for TestFlight |
| 4 | Say yes or no to the money proposal | 5 minutes | It decides the price |
| 5 | Consider an hour with a solicitor who knows games | | "Could I be sued?" is a legal question. This audit is careful, but it is not legal advice |
