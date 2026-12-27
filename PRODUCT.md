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

And it runs Deep Down, for teams: one person hides at a secret depth between two opposites and says a clue out loud. Their team dives to where they think that is, and the other team says whether the hider is above or below.

## Operating Context
- One phone is the shared display, often an iPhone Duo in landscape, propped where everyone can see it. The host also runs the game from it.
- A TV or laptop can be the shared display instead. While one is connected, the host's phone is quiet and leaves the score show to it. If it drops, the host's phone takes over again, and a refreshed screen goes straight back to its room.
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
- While a shared screen is connected, phones with nothing to do go dark during a turn of Fishbowl and during the guessing in Things. They say who to look at, and nothing on them moves. One tap brings the game back to that phone until the game is over. The clue giver's and the judge's never go dark, the host's keeps the host controls, and in a room without a shared screen no phone does.
- The app alternates teams and suggests a player. Between turns every screen shows the whole team with that player out in front, and tapping a teammate on any phone swaps them in.
- After a turn, the shared screen can remark on it (a word at the buzzer, a record), without giving away a word.
- Anyone can make their creature show off at any time, except while their own team is guessing.
- Host controls work at any moment: pause, add or remove time, change points, undo, end a turn, move to any round, and hand host to another phone. No state may be terminal.
- When a phone dies, its owner can carry on as themselves on another one, with their points and whatever job they were doing. Only people whose phones have gone quiet are offered.
- Shuffling teams during a game asks first, because undo can't put them back.
- The host picks the game in the lobby, before anyone writes, and can switch after a game with everyone still in the room.
- Things needs three people. The judge rotates, anyone can take over before the prompt is picked, and a host can move judging to another phone at any time.
- In Things the judge can't tell if a guess is right, so the writer owns up and then the judge taps right on that answer, or wrong. A guessed answer moves to its own pile below, and a second quick tap does nothing. Both can be undone, and going on while people are still in asks first.
- In Things the app keeps the turns, in the order people joined, starting after the judge. A right guess earns another one, and a wrong guess passes the turn. Whoever is caught is out for the round. The judge can tap anybody who is still in to make it their turn.
- An answer still being typed when the reading starts stays on that phone, in case the host goes back. Undo asks before it throws answers away.
- In Things, one point goes to whoever guessed and none to the writer. The judge gets one point for judging, however the round ends. Nobody can guess the judge's answer, and the judge doesn't guess. The judge's phone never shows which answer is the judge's own, in case somebody peeks. If the judge marks it as guessed, the app says that it doesn't count, without saying which one it was. Whoever makes the last guess gets a point for that answer too, without another tap. There is no fixed length; the host ends it.
- Things shows an answer, its writer and who got it to the whole room once it has been guessed, along with everybody caught this turn. Every screen shows who is in, who is out and who is up.
- Whoever last won a game of Things wears the crown, over their own hat and only in Things. It can't be stolen. Somebody has to win outright to take it, so on a tie it stays where it is. It is worth no points. If the champ leaves, the next to win gets it.
- Deep Down needs two people on every team. The clue is said, never typed, so the app doesn't know it.
- In Deep Down, the hider's team drags the depth on any of its own phones and locks it with "Dive here". Then the other team picks up or down on any of its phones. The host can do either for them. If the hider is the only one left on a team, anybody else can dive for them.
- Depths run from 0 at the surface to 100 m on the sea floor. Nobody hides or dives above 15 or below 85, so the whole target always fits.
- A dive is worth 4 within 3 m, 3 within 9 m, 2 within 15 m, and otherwise nothing. The right direction is worth 1, and nothing after a perfect 4. The zones and the points are always drawn in the color of the team that would get them.
- Teams swap after every clue. With three or four teams, the next team in turn has the flashlight. The first to 10 points wins; the host can change that, even mid-game.
- In Deep Down, teams get a ride, a color and a name without anybody finishing words, and the dive starts from the ride.
- Team members and hosts can name a team in the lobby.
- In the Fishbowl lobby, anyone whose words are in can swap hats with somebody else, every four seconds. People still writing can lose a hat but not take one. Whoever finishes bareheaded gets a hat. Hats stay as they are from the start of the game until the next lobby.
- In the Fishbowl lobby, the early ones on each team to finish their words decide about the team. The first is the captain and picks the ride, the second picks the color and the third picks the name. The last one to finish never has a job, so nobody waits for a laggard: on a team of three the second picks the color and the name, and on a team of two the first picks everything.
- There are six colors, and no two teams share one. A team is called after its color until somebody names it, and anybody on the team can change the name in the lobby. Colors and names stay for the next game.
- The rides are a pirate ship, submarine, canoe, bathtub and couch. No two teams share one. A team has a random free ride until its captain picks, and every game starts with new captains and new rides. If a captain leaves or moves, the next to finish takes over.
- Between turns the score is a race. The finish line is a team's even share of all the points in the game, so the winner always reaches it.
- After each turn of Fishbowl, the shared screen stops to tell the score. The boats race point by point in close-up, the screen fills with the color of the team in front, and one line says what changed and by how much. Then whoever is up next makes an entrance, with something true about their game so far.
- Other phones keep the score back until the race is over, so everybody finds out together. Starting the next turn cuts it all short, and so does Skip. With a dare still to settle, the entrance waits for the verdict, which gets a race of its own.
- The host can let the team that is behind start each round. It is off by default.
- In Fishbowl, the next team up can dare whoever is about to give clues. They pick one of three dares for the round (a British accent, slow motion) and say if it's worth 1, 2 or 3 points. It is one offer and one answer, with no haggling: the clue giver starts with the dare or without it, and the app never remarks on a no.
- A dare lasts for the turn, or until the bowl is empty. Everybody can see it. Afterwards the room says if they did it. If they did, their team gets the points, and if they slipped, the team that dared them does. No words are ever lost. If nobody says before the next turn starts, it counts as done.
- A dare on the last turn is settled before the winner is announced.
- Every game ends with a title for everybody, given out one at a time, worth no points. Titles come from what happened in the game and stay with people into the next lobby. There is no ranking of individuals in Fishbowl.
- Wins are kept for each person while the room lasts, across all the games.
- The shared screen plays creature voices and game sounds, and can be muted. With a TV or laptop connected, only that makes them, apart from the time-up sound on the phone giving clues.
- No existing users or data to preserve.

## Product Principles
1. The room is the game; the screen gets out of the way.
2. Every state has a way out, and the host can always reach it.
3. Any phone can do any job.
4. Joining takes seconds and needs no explanation.
5. Secrets stay secret: only the clue giver's phone ever receives the current word. In Things, only the judge's phone receives the answers, and nobody is told who wrote one until it has been guessed. In Deep Down, only the hider's phone receives the hiding spot until the flashlight is on.

## Game Design Principles
Use these to decide whether an idea belongs in a game, and what shape it should take. Each has the example it came from.

1. **Waiting is part of the game.** People finish at different times, so give the early ones something silly to do. Whoever is done can steal hats, and the first ones done pick their team's ride, color and name.
2. **Reward what keeps the game moving.** Prizes go to the thing we want more of. Finishing your words first makes you captain, and the first captain has the most rides to choose from. Nagging is the last resort.
3. **The prize is a privilege, never points.** Captains, hats, titles and wins never change the score. The one exception is a dare, because somebody has to choose to take it. The person who hates being timed loses nothing that matters.
4. **Make people deal with each other.** Prefer things you do to somebody in the room over things you set up alone. Stealing a hat starts an argument; choosing one from a menu doesn't.
5. **One of each.** A choice is worth making when somebody else might want the same thing. No two teams share a ride, and a hat can only be on one head. There is one crown, so only Things has it: teams win the other games, and half the room in crowns is nobody special.
6. **A choice has to show up later.** Don't add a choice that is seen once and forgotten. The ride picked in the lobby is the boat in the race. A stolen hat is worn all game.
7. **Show the stakes, don't explain them.** The score is a race with a finish line, so a glance from the sofa says who is ahead and how much is left.
8. **Everybody still has a chance, and everybody gets a moment.** A boat never slides back because another team scored. The ending has a title for each person, and never says who was worst.
9. **Fun never holds up the game.** Nothing optional can block the next step. A team gets a ride at once and the captain may change it. Nobody waits for a captain, a steal or a show-off, and the last one to finish is never given a job.
10. **Leave the turn alone.** During a turn people look at each other. Jokes, rides and scores belong before it, between turns and at the end.
11. **Tease with a straight face.** Jokes are deadpan, short and true. They poke at the situation or at what really happened, and never at how good somebody is.
12. **The laugh belongs to the room.** Give people the ammunition: a funny situation, a surprise, an odd constraint. What they do with it is the fun part, so the game sets it up and gets out of the way. A Things prompt is only a start, and the answer is what gets quoted.
13. **Silly rules make silly moments.** Few people volunteer to look ridiculous, but almost everybody will if the rules say so. Acting out a word without talking does it every time. Give people a rule to follow, and never just ask them to be funny.
14. **Hands before phones.** If people can do it by pointing, shouting or standing up, don't make it a tap. When it does need a tap, one on the shared screen beats one on everybody's phone. A dare is offered, argued over and judged out loud, and the screen only writes it down.
15. **Never stop the game to ask about the game.** The best extras come from what the game already knows: who guessed whom, how long a word took, who came from behind. A tap is fine when it is part of playing, or when people would have to do it with paper anyway, like writing a word or picking teams. Don't add one just to feed an award. Asking the room to vote on the funniest answer turns a laugh into paperwork, so let them laugh and move on.

Before building an idea, ask: who does it give something to do, and when? What does it make people say to each other? Where does it show up again? Are they looking at each other or at a phone? Does it ask for anything the game could have noticed by itself? What happens if everybody ignores it? If the last answer is "the game stops", change the idea.

## The Card
Anything a player writes for the room to see is a card, and it always reads the same way. This is what makes it look like ours, the way a tweet looks like a tweet. `DESIGN.md` says how it is drawn.

1. **A card belongs to whoever wrote it.** Their creature holds it up from behind like a sign, with their name stuck to the edge. That is the whole signature: never "wrote it", "by" or "said".
2. **The words are the biggest thing on it.** They are what everybody laughs at.
3. **Anybody else goes on top, as a sticker.** Whoever guessed it is a green seal on a card that is already somebody's. A sticker overlaps the edge, sits a little crooked, and is smaller than the owner. It never covers a word.
4. **An unsigned card is a secret.** With no creature on it, nobody has been told whose it is. Every unsigned card looks the same, the judge's own as well.
5. **Signing is the reveal.** Once the writer has owned up, their creature pops up from behind the card, grabs the edge and slaps its name on. Then the seal lands. The shared screen gets the big version, and the judge's phone a small, quick one.
6. **The same on every screen.** The shared screen, the judge's phone and everybody else's show the same card at different sizes.

If a card needs a sentence to explain who did what, the drawing is wrong.

## Accessibility & Inclusion
Time and words left must be readable from across a room. Honor reduced motion.
