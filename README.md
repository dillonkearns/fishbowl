# Yarrcade

A [Lamdera](https://lamdera.com) app for playing party games with everyone in the same room: Fishbowl, and
Things.

One phone starts a room and shows it to everybody. The others scan the code, pick a name and a
sea creature, and write their words. Then phones go away: one phone keeps the time, and whoever is
up taps "Start my turn" on their own phone, or starts it from any other.

The host picks the game at the top of the lobby, and can switch after any game without anybody
rejoining. In Things, a judge picks a prompt, everyone writes an answer, and the judge reads them out
while the room guesses who wrote what. The judge taps an answer, then whoever guessed it.

## Run it

```bash
lamdera live
```

In local development the backend runs inside the first browser tab you open. Keep that tab open on the
app while testing with other phones, or rooms will stop responding. Deployed apps don't have this limit.

To see all nineteen creatures and their movements, open `/creatures`.

## Test it

```bash
elm-test --compiler $(which lamdera)
```

- `tests/GameTests.elm`, `tests/ThingsTests.elm`, `tests/LivelierTests.elm`, `tests/HatTests.elm` and `tests/DareTests.elm` cover the rules.
- `tests/FamilyNight.elm` plays whole games with several phones connected to one server. To step
  through those games and see every phone's screen, run `lamdera live` and open `/tests/FamilyNight.elm`.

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
- `src/ThingsScreens.elm`, `src/ThingsStyle.elm`: the screens for Things. `src/Ui.elm` has the pieces both games use.
- `src/RoomView.elm`: what each phone may know. Words only go to the phone giving clues.
- `src/Backend.elm`: the rooms, and the clock that everyone follows.
- `src/View.elm`, `src/Style.elm`: the screens.
- `src/Bowl.elm`, `src/Creature.elm`: the drawings. `src/Hats.elm` lists the hats and who starts with one.
- `src/TeamColor.elm`: the colors a team can pick.
- `src/Dares.elm`: what the other team can dare a clue giver to do in each round.
- `src/Rides.elm`: the vessels a captain can pick, and name ideas to go with them. `src/Vessel.elm` draws them with their crew. `src/Race.elm` says how far along each boat is.
- `src/Standing.elm`, `src/Story.elm`, `src/Graph.elm`: how close it is, how the game went for the teams, and the graph of it.
- `src/Sounds.elm`: which sound goes with which change in the room. `elm-pkg-js-includes.js` makes the sounds.
- `src/Finale.elm`, `src/Awards.elm`: the ending and its awards. `src/Standing.elm` is the line above the scores.
