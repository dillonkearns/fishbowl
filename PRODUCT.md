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
- Scores show only between turns. During a turn, devices other than the clue giver's show time and words left.
- The app alternates teams and suggests a player; this can be overridden.
- Host controls work at any moment: pause, add or remove time, change points, undo, end a turn, move to any round, and hand host to another phone. No state may be terminal.
- No existing users or data to preserve.

## Product Principles
1. The room is the game; the screen gets out of the way.
2. Every state has a way out, and the host can always reach it.
3. Any phone can do any job.
4. Joining takes seconds and needs no explanation.
5. Secrets stay secret: only the clue giver's phone ever receives the current word.

## Accessibility & Inclusion
Time and words left must be readable from across a room. Honor reduced motion.
