# Licence register: every part is original, CC0, open data or open source

Checked on 29 December 2026. This is a working register, not legal advice. Nothing here needs anybody's individual permission. Some licences still carry conditions, and the last column says where each is met. `tools/check.py` fails the build when a file in the app is missing from this page.

## In the app

| Part | File or folder | Where it came from | Licence | Sold apps allowed | What we owe, and where it is met |
|---|---|---|---|---|---|
| Rules, screens, street, little games | `PramDad/Core`, `App`, `World` | Written for this game in Swift | MIT, © Andrew Jude Rajanathan | Yes | Nothing |
| Sound effects | made in code, `App/Sound.swift` | Sums. No recordings and no samples | MIT, as above | Yes | Nothing |
| Music | `Music` | Four tunes by one composer, Rrrrrose, who records as Komiku and Monplaisir. See below | [CC0 1.0](https://creativecommons.org/publicdomain/zero/1.0/) | Yes | Nothing. Credited anyway |
| Streets, ground, buildings | `Map` | [OpenStreetMap contributors](https://www.openstreetmap.org/copyright), with building heights from [Overture Maps](https://docs.overturemaps.org/attribution/) buildings and the Environment Agency | ODbL 1.0; OGL 3.0 for the agency's data | Yes | Credit in the app: Credits, and on the planning map. A public copy of the shaped data: this repository |
| Stations, steps, lifts, playgrounds | `places-osm.json` | OpenStreetMap contributors | ODbL 1.0 | Yes | As above |
| Changing tables | `changing-osm.json` | OpenStreetMap contributors | ODbL 1.0 | Yes | As above |
| Planning map | `planning-map.jpg` | Drawn by `tools/bake-map-image.mjs` from the same map | ODbL 1.0 | Yes | Credit is on the picture's corner in the app |
| Landmarks, benches, lamps, animals | `Models` | Built in code, not scanned. Made for the author's earlier game, on tools adapted from Boris Bikes | MIT, © altantutar, Terminum Labs and contributors | Yes | Notice in Credits and in [NOTICES](../NOTICES.md) |
| People, clothes, portraits | `People`, `Faces` | Bodies, hair and clothes start from MakeHuman community assets. Faces, including Dad's grin and gasp, fabrics, dyes and movement were made for this game | CC0 for the source shapes | Yes | Nothing. Credited anyway |
| Pram | `People/*.prm` | Our own design, built in code in `tools/pram` | MIT, © Andrew Jude Rajanathan | Yes | Nothing |
| Teapot Green, the playground | `Models/green.toy` | Our own design, built in code in `tools/play/green.mjs`. An invented place, not based on a real playground | MIT, © Andrew Jude Rajanathan | Yes | Nothing |
| Brick, stone, paving, road, grass, bark, skies | `Look` | Photographs from Poly Haven and ambientCG | CC0 | Yes | Nothing. Credited anyway |
| Trees | `Look/*.trt`, `*.png` | Grown in code for the earlier game | MIT, as Landmarks | Yes | Notice in Credits |
| Lettering | `Fonts` | Bowlby One, Cabin Condensed, Patrick Hand | SIL OFL 1.1 | Yes | Licence files are kept beside the fonts. The fonts are not sold on their own |
| Small symbols in buttons | drawn by iOS | Apple's SF Symbols | Apple's Xcode terms | Yes, inside apps for Apple devices | Not used in the icon or as a logo |

### The music

The licence was read on the composer's own site on 29 December 2026, not on a list. Each album page carries the CC0 badge and link. The [about page](https://loyaltyfreakmusic.com/about/) says "All art in this website is by Rrrrrose under Creative Commons 0 licence". The files came from the composer's albums on the Internet Archive, which show the same licence. They were trimmed, evened out in loudness and made smaller. `tools/check.py` holds a fingerprint of each and refuses any other music.

| File | Tune | Artist and album | Licence shown at |
|---|---|---|---|
| `road.m4a` | On the road, looking at your feet | Monplaisir, Relaxing Ukulele | [album page](https://loyaltyfreakmusic.com/music/relaxing-ukulele/) |
| `walk.m4a` | Time for the walk of the day | Komiku, Poupi's incredible adventures ! | [album page](https://loyaltyfreakmusic.com/music/poupis-incredible-adventures/) |
| `together.m4a` | Together to play ! | Komiku, Animal Summer Music Camp | [album page](https://loyaltyfreakmusic.com/music/animal-summer-music-camp/) |
| `lullaby.m4a` | Sleepy time, good night ! | Komiku, Animal Summer Music Camp | [album page](https://loyaltyfreakmusic.com/music/animal-summer-music-camp/) |

CC0 means the composer has given up the rights that they can. It is not a promise that nobody else has a claim, which is true of every free licence. The composer does not endorse this game.

## Left out on purpose

| Left out | Why |
|---|---|
| The big wheel, glass towers and any landmark by a designer still in copyright | A photograph is allowed in the UK. A model in a sold game is less clear. In doubt, so out |
| The red double-decker, the black cab, the hire bike, the roundel, station signs, line names and colours | Trademark or design rights |
| Red telephone boxes and post boxes | They belong to somebody and carry a crown |
| Names of shops, cafes, pubs, museums, train operators and pram makers | Nobody's name is used to sell this |
| A toilet dataset under CC BY 4.0 | Parts of it came from others, and we could not check every row |
| Recorded voices and motion capture | Not needed, and harder to prove |
| Music from sites that only say "royalty free", "no copyright" or "made by AI" | Their terms can change, and most ask for credit or a subscription |

## Conditions to keep for as long as the game is on sale

1. The map credit stays in the app, and the App Store page says "Map data © OpenStreetMap contributors".
2. The shaped map files stay public and free, as they are here. The rest of the game may be closed.
3. The MIT notice for Boris Bikes stays in the credits.

## Not settled by a licence

| # | Point | State |
|---|---|---|
| 1 | The name "Pram Dad". A web search on 29 December 2026 found no other game or brand with it. The UK register and the App Store refuse automatic searches, so neither has been searched | Owner to search both by hand before launch, free, at gov.uk/search-for-trademark |
| 2 | Station and place names are used as plain facts, without logos or a claim of connection | Usual practice for maps and guides. A solicitor can confirm |
| 3 | This repository is public under MIT, so others may reuse the code | Owner may make a private copy for anything new. Point 2 above still applies to the map files |
