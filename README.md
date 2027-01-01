# Pram Dad

**London is hard enough. Try doing it with a baby.**

A native iPhone game. You're a new dad with a pram, a plan and a lot to learn. Take the train in, walk the real streets, ask for a hand on the steps and be home in time for bath. Over seven days out the baby grows from two months to two and a half.

| | |
|---|---|
| Made by | Andrew Jude Rajanathan |
| For | iPhone, iOS 17 or later. Opens on iPad at iPhone size, and made to open on a Mac with an M1 chip or newer, with the keyboard. Not Windows |
| Written in | Swift, SwiftUI and SceneKit. No web view, no outside packages, no internet |
| Costs to run | Nothing. No server, no account |
| State | See [docs/AUDIT.md](docs/AUDIT.md) for what is proved and what is not |

| | | | |
|---|---|---|---|
| ![Title](docs/pictures/1-title.jpg) | ![Bankside at two months](docs/pictures/2-bankside.jpg) | ![Catching the train](docs/pictures/3-platform.jpg) | ![The Heath ponds at nearly two](docs/pictures/4-heath-ponds.jpg) |

Pictures from the real app, running in Apple's iPhone simulator.

## Play it

| You have | Do this |
|---|---|
| A Mac, a cable and an iPhone | [docs/PLAY-ON-YOUR-IPHONE.md](docs/PLAY-ON-YOUR-IPHONE.md). Free, no Apple membership needed |
| A Mac only | The same page, last section. The game runs in the iPhone simulator |
| No Mac | [docs/PLAY-IN-A-BROWSER.md](docs/PLAY-IN-A-BROWSER.md). A ready-made file for a simulator service |

GitHub itself cannot run an iPhone game. It keeps the code, builds it and tests it.

## The seven days

| Day | Age | Where |
|---|---|---|
| 1 | 2 months | Bankside, Borough, the river by London Bridge |
| 2 | 5 months | St John's Wood, the zoo gates, Regent's Park. Stairs at both underground stations |
| 3 | 8 months | St Pancras, King's Cross, Exmouth Market |
| 4 | 11 months | Primrose Hill, Russell Square, the museum steps |
| 5 | 16 months | Covent Garden, Trafalgar Square, St James's Park |
| 6 | 23 months | Hampstead, the Heath ponds, the top of the Heath |
| 7 | 30 months | South Kensington, the big round hall, and Teapot Green |

**Teapot Green** is a made-up playground: a giant's breakfast left out on a lawn. She runs ahead, Dad stays close, and one big button helps her up, across or down. It isn't a real place and isn't based on one. It is also in **Wander London**, open from the start.

**All at Once** is one short walk to a corner shop. Home rings, the baby cries, it rains and work rings, and none of them will take turns.

Eleven side missions are in **Wander London**: one real place, one little game, one stamp.

## For developers

| To | Do |
|---|---|
| Open the app | `open PramDad.xcodeproj` |
| Test the rules | `swift test` |
| Check the house rules | `python3 tools/check.py` |
| Watch the game play itself | Actions, iPhone build. Pictures and a film are kept for each day |

Start with [AGENTS.md](AGENTS.md) and [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).

## Licences

Code: [MIT](LICENSE). Map files: Open Database Licence, © OpenStreetMap contributors. Everything else is in [docs/ASSET_LICENSING.md](docs/ASSET_LICENSING.md) and [NOTICES.md](NOTICES.md).

Pram Dad is a work of fiction. It is not connected with any transport body, company, charity or place shown.
