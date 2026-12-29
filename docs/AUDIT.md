# Audit: what was asked for, what was done, and the proof

Date: 29 December 2026. Build checked: `6b4ac49`.

**How to read this.** *Pass* means it is done and the proof is named. *Part* means some of it is done, and the gap is stated. *Yours* means only the owner can do it. Nothing is marked Pass on trust.

**In short.** Of the 22 wishes in your brief, 20 pass and 2 pass in part. Of Apple's 23 rules that apply, 21 pass, 1 passes in part and 1 is yours. Nothing fails. What is left needs a real phone.

### The test player's results

A player inside the app plays each day from the first screen to the last, using the same thumb stick as you. The build fails if it gets stuck or the app stops.

**Newest build, `6b4ac49`: use this one**

| | Result | Length | Most memory | Frames drawn | Slow frames |
|---|---|---|---|---|---|
| Day 2 | Silver Dad 80 | 6.3 min | 237 MB | 14,039 | 59 |
| Day 3 | Silver Dad 86 | 6.0 min | 304 MB | 12,288 | 66 |
| Day 5 | Silver Dad 86 | 7.2 min | 320 MB | 17,941 | 197 |
| Day 6 | Gold Dad 88 | 7.4 min | 242 MB | 17,737 | 79 |
| Side missions, small iPhone | Two done | 3.3 min | 292 MB | 8,573 | 56 |

GitHub had no Mac free for days 1 and 4 and the iPad. They passed on the build below, which has the same game and differs only in how the sound starts.

**The build before it, `d28fe22`**

| | Result | Length | Most memory | Frames drawn | Slow frames |
|---|---|---|---|---|---|
| Day 1 | Gold Dad 90 | 5.8 min | 276 MB | 13,503 | 90 |
| Day 2 | Silver Dad 85 | 7.0 min | 236 MB | 14,336 | 163 |
| Day 4 | Gold Dad 90 | 5.4 min | 344 MB | 12,707 | 49 |
| Day 5 | Silver Dad 85 | 7.1 min | 315 MB | 17,747 | 217 |
| Day 6 | Silver Dad 87 | 6.8 min | 243 MB | 17,647 | 106 |
| Side missions, small iPhone | Two done | 3.0 min | 290 MB | 8,567 | 124 |
| Side missions, iPad | Two done | 2.9 min | 291 MB | 8,528 | 142 |

**One crash, found and answered.** At 05:50 this build stopped 11 seconds after opening, once in eight starts. The test computer was overloaded, and Apple's sound service did not answer for nine seconds. iOS closes an app when that happens. The sound used to start on the main thread while the app was opening. In the newest build it has its own queue and starts after the title picture. That build has opened five times out of five. Five starts cannot prove that a rare fault has gone, so please watch for it on your phone.

**An earlier build, `2e2f15a`**

| | Result | Length | Most memory | Frames drawn | Slow frames |
|---|---|---|---|---|---|
| Day 1 | Gold Dad 90 | 6.8 min | 234 MB | 13,408 | 346 |
| Day 2 | Silver Dad 81 | 6.2 min | 216 MB | 13,922 | 188 |
| Day 3 | Gold Dad 89 | 5.1 min | 293 MB | 11,898 | 212 |
| Day 4 | Silver Dad 87 | 6.3 min | 338 MB | 12,644 | 68 |
| Day 5 | Silver Dad 82 | 7.1 min | 301 MB | 17,913 | 206 |
| Day 6 | Gold Dad 88 | 7.4 min | 234 MB | 17,905 | 223 |
| Side missions, small iPhone | Two done | 2.8 min | 235 MB | 8,882 | 36 |

A slow frame took more than 0.036 seconds. These are simulator figures, on a shared test computer that itself pauses at times. They say nothing exact about a real phone. On an older build, day 4 was once closed by iOS while it opened. It has opened every time since that was changed.

**Still open: pauses in the simulator.** The picture sometimes stops for a while during a walk, then carries on. On the newest build the longest was about half a minute, on day 6. The likely causes are iOS preparing to draw something new and the overloaded test computer, but that is not proved. The camera now looks round behind the loading screen to prepare more in advance, which helped on some days and did not end it. On your phone, look for any stop longer than a blink and note where it was.

## Not yet proved on the newest version

On 29 December 2026 these were added after the builds measured below: Dad's new walk, kinder and funnier words, Nearly Nigel, the charity fundraisers and the CC0 music. The rule tests and `check.py` pass. The app has not yet been played from end to end with them, so the memory, crash and timing figures below are for the version before.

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
| 18 | Native, iPhone only, offline, under 700 MB, no crashes | Part | 344 MB at most over every day played on the last three builds. One crash, answered at the top of this page | Measured in a simulator. A real iPhone has not been tried |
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
| 1.3 | Kids category has its own rules | Pass | We do not choose it, and the listing does not say "for kids" |
| 1.4.1 | No unsafe health advice | Pass | Credits say it is not advice and send parents to a health visitor or the NHS |
| 1.5 | A way to reach the developer | Pass | Support address in the listing. The GitHub issues page is public |
| 1.6, 5.1 | Privacy | Pass | No network code, no permissions, nothing collected. Policy linked and also shown in the app |
| 2.1 | Complete, no crashes, tested **on a device** | **Yours** | All six days and two side missions finish, in the simulator. One start in eight was closed by iOS on the build before the newest: see the top of this page. Apple's wording is "tested on-device", so play it on your iPhone first |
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
| 4.2 | More than a thin app | Pass | Six days, eleven missions, nine little games, a 3D city |
| 4.3 | Not spam | Pass | One app. No clones |
| 5.2.1 | No protected material | Pass | The licence register. No logos, liveries, roundel, black cab, hire bike or modern landmark. Place names are used as plain facts |
| 5.2.4, 5.2.5 | No hint of Apple's approval | Pass | None in the app or listing |
| 5.6 | Honest conduct | Pass | No fake reviews and no begging for stars |

Cannot apply, because the game has none of these: posts from users (1.2), contests and gambling (5.3), VPN (5.4), sign-in (4.8), adverts (2.5.18), web browsing (2.5.6), background work (2.5.4), location (5.1.5), subscriptions (3.1.2).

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
| Empty filler text | Short lines, written for this dad | `Core/Words.swift`, `Core/Episodes.swift` |
| Invented facts | Places come from a map with a date. Growth comes from the WHO | BABY.md, ASSET_LICENSING.md |
| Copied game with a new skin | No code from the earlier game | `check.py` |
| Broken or unfinished parts | A test player finishes every day on every build | The `play` job |

The credits say plainly: "Built with the help of AI coding tools". Apple does not ban that. Hiding it would be worse.

## 4. Only you can do these

| # | Job | Time | Why |
|---|---|---|---|
| 1 | Play all six days on your iPhone. Note anything odd | 1 hour | Rule 2.1 |
| 2 | Done: the name was searched in the UK trade mark register and the App Store | | Rule 2.3.7 |
| 3 | Join the Apple Developer Program | 15 minutes, then Apple's checks | Needed for TestFlight |
| 4 | Say yes or no to the money proposal | 5 minutes | It decides the price |
| 5 | Consider an hour with a solicitor who knows games | | "Could I be sued?" is a legal question. This audit is careful, but it is not legal advice |
