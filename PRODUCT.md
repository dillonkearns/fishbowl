# Product

<!-- impeccable:product-schema 1 -->

## Platform

web

## Stack
Lamdera (latest compiler) with `lamdera/program-test` for multi-client end-to-end tests. Chosen by the user. Plain CSS served from the app.

## Users
One family, mostly adults, playing together in one room. Dillon runs the game (the host). Everyone else joins from a link, writes words, then puts their phone away. No public audience.

## Product Purpose
Yarrcade is a home for party games. It runs the social game Fishbowl: players each write a few words, two or more teams guess the same words over three rounds (describe, act out, one word). The app collects words, keeps time, deals words to the person giving clues, and keeps score. Success is that people look at each other, not at phones, and the game never gets stuck.

It also runs Things in the same rooms: a judge reads out a prompt, everyone (the judge too) writes an answer, the judge reads them aloud, and the room guesses who wrote what. Points go to people, not teams.

## Operating Context
- One phone is the shared display, often an iPhone Duo in landscape, propped where everyone can see it. The host also runs the game from it.
- One phone is held by the player giving clues. It may be any phone, including one passed around, or the display itself.
- Turns last 60 seconds. If a team empties the bowl mid-turn, the same player carries the remaining seconds into the next round.
- Interruptions are normal: a crying baby, a dropped phone, a disputed point.

## Capabilities and Constraints
- Create a room, share a link, join with a name, write words (host sets how many; default 3), edit freely until finalized.
- Lobby shows who is still writing. Each player picks a sea creature (a random free one is preselected; no two alike). Host sorts teams.
- A skipped word comes back after all other words.
- Words are hidden the moment time runs out, on every device.
- Guessed words are never shown for review, between turns or in the titles. The host and the clue giver can open them to fix a mistake.
- Scores show only between turns. During a turn, devices other than the clue giver's show time, words guessed this turn and words left.
- The app alternates teams and suggests a player. Between turns every screen shows the whole team with that player out in front, and tapping a teammate on any phone swaps them in.
- After a turn, the shared screen can remark on it (a word at the buzzer, a record), without giving away a word.
- Anyone can make their creature show off at any time, except while their own team is guessing.
- Host controls work at any moment: pause, add or remove time, change points, undo, end a turn, move to any round, and hand host to another phone. No state may be terminal.
- The host picks the game in the lobby, before anyone writes, and can switch after a game with everyone still in the room.
- Things needs three people. The judge rotates, anyone can take over before the prompt is picked, and a host can move judging to another phone at any time.
- In Things, one point goes to whoever guessed, none to the writer, and the judge can guess too. There is no fixed length; the host ends it.
- Things shows an answer, its writer and who got it to the whole room once it has been guessed.
- Team members and hosts can name a team in the lobby.
- In the Fishbowl lobby, anyone whose words are in can swap hats with somebody else, every four seconds. People still writing can lose a hat but not take one. Whoever finishes bareheaded gets a hat. Hats stay as they are from the start of the game until the next lobby.
- The host can let the team that is behind start each round. It is off by default.
- Both games end with a title for everybody, given out one at a time, worth no points. Titles come from what happened in the game and stay with people into the next lobby. There is no ranking of individuals in Fishbowl.
- Wins are kept for each person while the room lasts, across both games.
- The shared screen plays creature voices and game sounds, and can be muted.
- No existing users or data to preserve.

## Product Principles
1. The room is the game; the screen gets out of the way.
2. Every state has a way out, and the host can always reach it.
3. Any phone can do any job.
4. Joining takes seconds and needs no explanation.
5. Secrets stay secret: only the clue giver's phone ever receives the current word. In Things, only the judge's phone receives the answers, and nobody is told who wrote one until it has been guessed.

## Accessibility & Inclusion
Time and words left must be readable from across a room. Honor reduced motion.
