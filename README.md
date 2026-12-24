# Yarrcade

A [Lamdera](https://lamdera.com) app for playing party games with everyone in the same room. The first
game is Fishbowl.

One phone starts a room and shows it to everybody. The others scan the code, pick a name and a
sea creature, and write their words. Then phones go away: one phone keeps the time, and whoever is
giving clues taps "Give clues on this phone" on any phone.

## Run it

```bash
lamdera live
```

In local development the backend runs inside the first browser tab you open. Keep that tab open on the
app while testing with other phones, or rooms will stop responding. Deployed apps don't have this limit.

To see all sixteen creatures and their movements, open `/creatures`.

## Test it

```bash
elm-test --compiler $(which lamdera)
```

- `tests/GameTests.elm` covers the rules.
- `tests/FamilyNight.elm` plays whole games with several phones connected to one server. To step
  through those games and see every phone's screen, run `lamdera live` and open `/tests/FamilyNight.elm`.

## Where things are

- `src/Game.elm`: every rule of the game, as plain functions.
- `src/RoomView.elm`: what each phone may know. Words only go to the phone giving clues.
- `src/Backend.elm`: the rooms, and the clock that everyone follows.
- `src/View.elm`, `src/Style.elm`: the screens.
- `src/Bowl.elm`, `src/Creature.elm`: the drawings.
