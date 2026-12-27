# Yarrcade

A [Lamdera](https://lamdera.com) app for playing party games with everyone in the same room: Fishbowl,
Things, and Deep Down.

One phone starts a room and shows it to everybody. The others scan the code, pick a name and a
sea creature, and write their words. Then phones go away: one phone keeps the time, and whoever is
up taps "Start my turn" on their own phone, or starts it from any other.

To use a TV or laptop as the shared screen, open the room's link there and press "Just use this as a screen".
The host's phone then stops making sounds and showing the score show, and starts again if that screen drops.
The screen keeps `?screen` in its link, so it can be refreshed, or opened as `/ABCD?screen`, and go straight
to the room. Browsers keep a page silent until somebody touches it, so after a refresh, press "Sound is off".

The host picks the game at the top of the lobby, and can switch after any game without anybody
rejoining. In Things, a judge picks a prompt, everyone writes an answer, and the judge reads them out
while people take turns guessing who wrote what. The app says whose turn it is, and the judge taps
right or wrong. Whoever is caught is out for the round, and the judge gets a point for judging.

In Deep Down, one person hides at a secret depth between two opposites, say "useless" at the surface and
"useful" on the sea floor, and says one clue out loud. Their team drags a target to where they think that
is and dives. Then the other team shines a flashlight up or down.

## Run it

```bash
lamdera live
```

In local development the backend runs inside the first browser tab you open. Keep that tab open on the
app while testing with other phones, or rooms will stop responding. Deployed apps don't have this limit.

`lamdera live` doesn't load `elm-pkg-js-includes.js`, so there is no sound locally, the screen can go to
sleep, and a phone set to reduce motion still sees the dive move. All of that works once deployed.

To see all twenty creatures and their movements, open `/creatures`.

To play through the key moments of each game, open `/moments`. Each one is a real room with several real phones on the page, all running in your browser. Press the yellow button for the next step, tap the phones yourself, or change the options to see longer names, more teams, a tie, or any title. The link always has the step and the options in it, so you can go straight to something:

- `/moments/pulls-ahead?beat=3`: a team takes the lead
- `/moments/found-them?beat=6&off-by=0`: a perfect dive in Deep Down
- `/moments/titles?beat=3&title=evil-genius&names=longest`: a title, with names that barely fit

## Test it

```bash
scripts/test
```

To step through whole games and watch every phone, open `/tests/FamilyNight.elm` in:

```bash
scripts/live
```

Press play (or the space bar) to watch a game play itself, with a pointer that clicks, drags and types. ↑ and ↓ go
between main steps, ← and → go one step at a time, and shift with ↑ or ↓ selects another person.

Press **Take over** (or `o`) at any step to use everyone's screens yourself from there. **Share** then makes a document to
hand to someone, or to a coding agent, with what you did, what everyone sees now, and a recording that runs as a test. It
also has your moves as Elm code, as a start for a new test.

Both build the viewer first if it isn't there yet. It comes from
[a fork of `lamdera/program-test`](https://github.com/dillonkearns/program-test/tree/viewer-improvements), at the
commit in `scripts/program-test.sh`, and is kept in `~/.cache/yarrcade`. The app itself still uses the published
package, so `lamdera live` and deploys work without any of this. The tests don't: `tests/FamilyNight.elm` uses
`T.explain`, which only the fork has, so plain `elm-test` can't compile it. To try changes to the viewer, run
`PROGRAM_TEST=~/src/program-test scripts/live`.

`T.explain` puts a note on the screen that says why a set of steps is there, and adds it to the message if one of them
fails. Use it sparingly, for motivation that isn't obvious. "One team dives, the other shines the light" has examples.

- `tests/GameTests.elm`, `tests/ThingsTests.elm`, `tests/DeepTests.elm`, `tests/DiveTests.elm`, `tests/LivelierTests.elm`, `tests/HatTests.elm`, `tests/CrownTests.elm`, `tests/DareTests.elm` and `tests/RecapTests.elm` cover the rules.
- `tests/UpgradeTests.elm` upgrades rooms saved in the middle of each game before the crown, and plays on from there.
- `tests/FamilyNight.elm` plays whole games with several phones connected to one server. To step
  through those games and see every phone's screen, run `scripts/live` and open `/tests/FamilyNight.elm`.

## Deploy it

The live app runs `main`. From `main`, with everything committed:

```bash
lamdera deploy
```

This checks the data upgrade, then pushes `main` to Lamdera. From any other branch it makes a separate
preview app instead. Deploying reloads everybody's phone, so do it between games.

## Where things are

- `src/Game.elm`: the room and every rule of Fishbowl, as plain functions.
- `src/Things.elm`: every rule of Things. `src/Prompts.elm` is its list of prompts.
- `src/ThingsView.elm`: what each phone may know in Things. Answers only go to the judge's phone until they are guessed.
- `src/ThingsScreens.elm`, `src/ThingsStyle.elm`: the screens for Things. `src/Ui.elm` has the pieces all the games use.
- `src/Deep.elm`: every rule of Deep Down. `src/Depths.elm` is its list of opposites.
- `src/DeepView.elm`: what each phone may know in Deep Down. The hiding spot only goes to the hider's phone until the light is on.
- `src/Dive.elm`: how the dive and the search move, moment by moment. `src/DeepScene.elm` draws them.
- `src/DeepScreens.elm`, `src/DeepStyle.elm`: the screens for Deep Down.
- `src/Turns.elm`: who's up and the race, which Fishbowl and Deep Down share.
- `src/RoomView.elm`: what each phone may know. Words only go to the phone giving clues.
- `src/Backend.elm`: the rooms, and the clock that everyone follows.
- `src/View.elm`, `src/Style.elm`: the screens.
- `src/Quiet.elm`: what a phone with nothing to do shows while a shared screen has the game.
- `src/Bowl.elm`, `src/Creature.elm`: the drawings. `src/Hats.elm` lists the hats and who starts with one. `src/Crown.elm` decides who has the crown.
- `src/TeamColor.elm`: the colors a team can pick.
- `src/Dares.elm`: what the other team can dare a clue giver to do in each round.
- `src/Recap.elm`: the race and the entrance after each turn of Fishbowl. `src/RecapScreen.elm` draws them, and `src/Intro.elm` has something true to say about whoever is up.
- `src/Caught.elm`: something true to say when an answer in Things is guessed.
- `src/Rides.elm`: the vessels a captain can pick, and name ideas to go with them. `src/Vessel.elm` draws them with their crew. `src/Race.elm` says how far along each boat is.
- `src/Standing.elm`, `src/Story.elm`, `src/Graph.elm`: how close it is, how the game went for the teams, and the graph of it.
- `src/Sounds.elm`: which sound goes with which change in the room. `elm-pkg-js-includes.js` makes the sounds.
- `src/Moments.elm`: the key moments at `/moments`, each with a room, a script and options. Add a new one to `scenarios`. `src/MomentsScreen.elm`, `src/MomentsStyle.elm` are the page around the phones.
- `src/Finale.elm`, `src/Awards.elm`: the ending and its awards. `src/Standing.elm` is the line above the scores.
