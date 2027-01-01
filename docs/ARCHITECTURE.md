# The rules, the street and the screens are three separate parts

None of the earlier Phone Snatcher game's code is in here. That was a web game. This was written again in Swift. Only map data and 3D models made for it were converted, by the scripts in `tools`.

```
Core    the rules     no drawing at all, tested on Linux in 13 seconds
  ^
World   the 3D street  SceneKit. Knows the rules' types, no screens
  ^
App     screens, sound, saves, and the Director, which joins it all up
```

## Core: what can happen

| File | Job |
|---|---|
| `Basics` | Needs, bag, weather, and dice that can be repeated |
| `Day` | One day out: clock, distance, moods, what each action does |
| `Episodes` | The seven days and the side missions |
| `Railway` | Stations, simulated times, the way home |
| `Rush` | All at Once: four things that overlap, and everything said in it |
| `Spanners` | What goes wrong, and the ways out |
| `Nav` | Walls to slide along, and the trail round them |
| `Score` | Medals, badges, looks, settings and safe saving |
| `Steer` | Thumb to direction and speed, reverse, easy turns |
| `Laughs` | Work calls, more of Nearly Nigel, and what is said in the walking race |
| `Words` | Everything Dad and the baby say |
| `Act`, `Acts...`, `Finale` | The scene at each stop and the last scene of each day: who stands where, what they say, what the thumb does. Every one ends by itself, and a test proves it |
| `ActsPoo`, `ActsNigel`, `ActsWork`, `ActsMuddle` | The surprises on the walks: the poo explosion, Nearly Nigel, Gary's calls and everything else. They play over the waiting street, and the walk carries on from the same spot |
| `Bits`, `BitsTrouble` | Small things made of boxes, balls and rods: a bottle, a carrot, a pigeon in a paper hat |
| `Green`, `GreenWords` | Teapot Green: who runs where, what needs a hand, and the jokes |

## World: what you see

| File | Job |
|---|---|
| `World` | Keeps the parts in step, sixty times a second |
| `City`, `Tiles` | Loads the map in 256 m squares round you, and lets go of the rest |
| `Crowd`, `Walker`, `Traffic`, `Vehicles` | Everybody else |
| `Person`, `Body` | Skinned people with 28 bones |
| `Family`, `DadFigure`, `BabyFigure`, `PramFigure` | The stars |
| `ChaseCamera`, `Light`, `Rain`, `Surface`, `Trees` | How it looks |
| `Facade`, `Paving` | Bricks, windows with rooms behind them, front doors, shop fronts, kerb stones and lawns. None of it is a picture: the graphics chip works it out for each dot, so it costs no memory and stays sharp close up |
| `Trim`, `Terrace` | The parts that stick out: kerbs, yellow lines, ledges, awnings, drainpipes and chimneys, worked out from the map as each square opens. And the same houses for the scenes |
| `Picture` | Draws shop signs in full colour, always, and packs the map into the graphics chip's memory once |
| `Regulars`, `Racer` | Nearly Nigel, the fundraisers, and Doreen and Ron with the walking frame |
| `ActScene` | Draws any scene from `Act` |
| `GreenScene` | The playground, its children and its camera |
| `StreetSet`, `Props`, `Shapes` | The coffee cart, arrows and things to spot |
| `Stage`, `SetPiece` | Small sets: cover, home, platform, train, steps, asking |

## App: what you touch

`Director` runs the day and is the only thing that changes it. Each screen has a small file. `Play` and `MiniGame` are the twelve little games. `Stick` is the thumb ring and the run button. `Keys` lets a keyboard do the same, on a Mac or an iPad. `DirectorActs` and `ActScreen` show the scene at each stop. `DirectorTrouble` is what goes wrong and how it is put right. `DirectorWalk` is what happens between stops: giggles, races, builders' steps. `DirectorRush`, `PlayRush` and `RushScreens` are All at Once. `Sound` makes every note in code. `Bot` plays the game by itself in the simulator and is not in the version for phones.

## Decisions

| Choice | Why | Risk |
|---|---|---|
| SceneKit | On every iPhone, small, native | Apple now points new games to RealityKit. SceneKit still works and is still supported. `World` is the only part that would change |
| Squares of map, 25 at a time | London is large and a phone is not | A quick turn can show a square arriving. Fog hides it |
| Walls worked out, not photographed | The old pictures of brick were flat and blurred close up | More work for the graphics chip. `Ease` and `Strain` make the street plainer when a phone is hot, full or slow |
| One app for phones, iPads and Macs | The same code, tested once | A Windows computer cannot run it |
| Save after every action, with a spare copy | A phone call must not lose a day | None known |
| Sounds made in code. Music from four small CC0 files, read from the disk as it plays | Nothing to pay or ask for, and almost no memory | The tunes are not ours alone. Any other game may use them |
