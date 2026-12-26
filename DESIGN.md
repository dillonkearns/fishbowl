---
name: Yarrcade
description: An aquarium guide map for a family word game, where the draining bowl is the clock.
colors:
  sun: "#ffd23f"
  sun-hover: "#ffdf70"
  sun-disabled: "#f6e9b0"
  sun-disabled-ink: "#4a5a63"
  coral: "#ff7d69"
  lagoon: "#2fb0f7"
  kelp: "#62e39b"
  moon: "#d3bcf5"
  flamingo: "#ff6fb8"
  tangerine: "#ffa043"
  glass: "#d3f0f2"
  ink: "#0b2545"
  soft: "#35526f"
  placeholder: "#5b7389"
  white: "#ffffff"
  foam: "#eafafb"
  bubble: "#effcfd"
  water: "#1f8fcb"
  water-back: "#7fd0ee"
  sand: "#ffdf8a"
  weed: "#46b36b"
typography:
  numeral:
    fontFamily: "Gabarito, 'Avenir Next', sans-serif"
    fontSize: "min(52cqi, 34dvh)"
    fontWeight: 900
    lineHeight: 0.8
    letterSpacing: "-0.04em"
  display:
    fontFamily: "Gabarito, 'Avenir Next', sans-serif"
    fontSize: "min(21vw, 96px)"
    fontWeight: 800
    lineHeight: 0.9
    letterSpacing: "-0.04em"
  headline-large:
    fontFamily: "Gabarito, 'Avenir Next', sans-serif"
    fontSize: "46px"
    fontWeight: 800
    lineHeight: 1.04
    letterSpacing: "-0.03em"
  headline:
    fontFamily: "Gabarito, 'Avenir Next', sans-serif"
    fontSize: "34px"
    fontWeight: 800
    lineHeight: 1.04
    letterSpacing: "-0.02em"
  title:
    fontFamily: "Gabarito, 'Avenir Next', sans-serif"
    fontSize: "21px"
    fontWeight: 700
    lineHeight: 1.15
  lead:
    fontFamily: "Gabarito, 'Avenir Next', sans-serif"
    fontSize: "21px"
    fontWeight: 400
    lineHeight: 1.3
  body:
    fontFamily: "Gabarito, 'Avenir Next', sans-serif"
    fontSize: "18px"
    fontWeight: 400
    lineHeight: 1.35
  action:
    fontFamily: "Gabarito, 'Avenir Next', sans-serif"
    fontSize: "20px"
    fontWeight: 700
    lineHeight: 1.1
  label:
    fontFamily: "Gabarito, 'Avenir Next', sans-serif"
    fontSize: "16px"
    fontWeight: 600
    lineHeight: 1.35
rounded:
  pill: "999px"
  sheet: "40px"
  giant: "64px"
  giant-wide: "110px"
spacing:
  tight: "8px"
  close: "10px"
  row: "12px"
  group: "18px"
  edge: "20px"
  column: "44px"
components:
  button-primary:
    backgroundColor: "{colors.sun}"
    textColor: "{colors.ink}"
    typography: "{typography.action}"
    rounded: "{rounded.pill}"
    padding: "10px 28px"
    height: "58px"
  button-primary-hover:
    backgroundColor: "{colors.sun-hover}"
  button-primary-disabled:
    backgroundColor: "{colors.sun-disabled}"
    textColor: "{colors.sun-disabled-ink}"
  button-secondary:
    backgroundColor: "{colors.white}"
    textColor: "{colors.ink}"
    typography: "{typography.action}"
    rounded: "{rounded.pill}"
    padding: "10px 28px"
    height: "58px"
  button-round:
    backgroundColor: "{colors.white}"
    textColor: "{colors.ink}"
    rounded: "{rounded.pill}"
    size: "48px"
  button-giant:
    backgroundColor: "{colors.sun}"
    textColor: "{colors.ink}"
    rounded: "{rounded.giant}"
    height: "128px"
  host-capsule:
    backgroundColor: "{colors.ink}"
    textColor: "{colors.white}"
    rounded: "{rounded.pill}"
    padding: "6px 18px 6px 14px"
    height: "44px"
  input:
    backgroundColor: "{colors.white}"
    textColor: "{colors.ink}"
    rounded: "{rounded.pill}"
    padding: "8px 24px"
    height: "58px"
  stepper:
    backgroundColor: "{colors.foam}"
    textColor: "{colors.ink}"
    rounded: "{rounded.pill}"
    padding: "5px"
    height: "58px"
  tab-chosen:
    backgroundColor: "{colors.ink}"
    textColor: "{colors.white}"
    rounded: "{rounded.pill}"
    height: "44px"
---

# Design System: Yarrcade

## Overview

**Creative North Star: "Aquarium Map"**

The app looks like the fold-out map you get at an aquarium. Big flat pools of colour are tanks. They sit on pale sea glass, with navy ink for everything you read. Players are drawn sea creatures, and they live in the tanks.

The bowl is the clock. Its water falls as the turn runs out, each word left is a bubble, and the clue giver's creature sinks with the water, with the people guessing around it. On the clue giver's phone and on every display, the whole screen is the tank too, and the team colour drains down it.

The screens are loud but sparse. A turn shows very large numbers, one word and two buttons, so people can read it across a room and look away again.

**Key Characteristics:**
- Flat colour, with no gradients or textures
- One colour per team, filling whole areas
- Yellow buttons for the next step
- One rounded typeface at very different sizes
- Uneven, swelling tanks beside even, pill-shaped controls
- Drawn creatures and a drawn bowl, never emoji

### Named Rules
**The Fun Has a Job Rule.** Before designing or changing anything people play with, read "Game Design Principles" in PRODUCT.md and check the idea against it.

## Colors

Bright, flat sea-life colours on a pale blue-green ground, all carrying the same navy ink.

### Primary
- **Sun Yellow** (#ffd23f): the main action on a screen. It pales when disabled and lightens on hover.

### Secondary
Each of these belongs to one team. The colour fills the tank, race lane, turn screen and anything else about that team.
- **Coral** (#ff7d69): the first team, until it picks another. Also the text cursor in inputs.
- **Lagoon** (#2fb0f7): the second team, until it picks another. Also the tank wherever there are no teams: the home and join screens, and all of Things.
- **Kelp** (#62e39b): the third team, in the same way.
- **Moonlight** (#d3bcf5): the fourth team, in the same way.
- **Flamingo** (#ff6fb8) and **Tangerine** (#ffa043): only there to be picked.

No two teams share a color, and the six were chosen so that people who can't tell red from green can still tell them apart. Check that again before changing one. Tangerine also has to stay clear of Sun Yellow.

### Tertiary
These appear only inside the bowl drawing.
- **Deep Water** (#1f8fcb) and **Back Wave** (#7fd0ee): the two moving layers of water.
- **Sand** (#ffdf8a) and **Weed** (#46b36b): the floor of the bowl.

### Neutral
- **Sea Glass** (#d3f0f2): the page ground, and the colour left behind when a tank drains.
- **Navy Ink** (#0b2545): text, icons, focus rings, selected borders, and small solid capsules such as Host.
- **Soft Ink** (#35526f): hints, links and side notes.
- **White** (#ffffff): inputs, second-choice buttons, and the card holding the word.
- **Foam** (#eafafb): the host panel, steppers and caught-word chips.
- **Bubble White** (#effcfd): the air in the bowl and the circles behind creatures in a tank.

### Named Rules
**The Yellow Means Go Rule.** Use Sun Yellow for the next action. Do not use it for decoration or for a team. The one exception is whoever is up in the order of play in Things, which says whose go it is.

**The Whole Tank Rule.** Team colour fills an area. Do not reduce it to a stripe, a dot or coloured text.

**The Navy on Colour Rule.** Text on a team colour or on yellow is always full Navy Ink. Soft Ink is only for Sea Glass, Foam and White, because it is too faint on Coral and Lagoon.

## Typography

**Display Font:** Gabarito (with Avenir Next, sans-serif)
**Body Font:** Gabarito (with Avenir Next, sans-serif)

**Character:** One round, friendly sans-serif does every job. Weight and size separate the roles. The font files are served by the app.

### Hierarchy
- **Numeral** (900, 0.8 line height): seconds and other game counts. Seconds fill about half of the shared display and are 124px on the clue phone. Words left and team totals use the same weight at smaller sizes.
- **Display** (800, up to 96px): the name on the home screen.
- **Headline Large** (800, 46px, up to 72px on wide screens): who is up, the round, who won.
- **Headline** (800, 34px): headings on the join and word-writing screens. Lobby status is a smaller version at 28px.
- **Title** (700, 21px): team names, field labels and section headings.
- **Lead** (400, 21px): one opening sentence.
- **Body** (400, 18px): everything else.
- **Action** (700, 20px): button text. The largest buttons go up to 38px at weight 800.
- **Label** (600, 16px): names, round scores and side notes. This is the usual smallest size.

### Named Rules
**The Across the Room Rule.** During a turn, seconds, words guessed and words left are the largest things on the shared display. Between turns, they are who is up and the totals. Size them from the screen, not with fixed pixels.

**The Steady Digits Rule.** Every changing number uses tabular figures so it does not jiggle.

**The Word Fits Rule.** The word to guess steps down in size as it gets longer (62, 46 or 33px on a phone, then smaller for very long phrases) so all of it stays inside the card.

## Layout

Everything is built for a phone held in one hand or a phone propped up on a table. Phones get one column. When the stage reaches 600px wide, screens split into two: numbers beside the bowl, whose turn beside the scores, the word beside the buttons.

The split follows the width of the stage, not the window, so it still works when the host panel is open. The home screen and host panel change at 720px of window width. Below that, the host panel is a sheet along the bottom, at most 66% of the screen height. Above it, it is a 330px column at the side.

Screen edges keep at least 20px at the sides and 16px at the top and bottom, or the device's safe area when that is larger. Related items sit 8 to 12px apart, groups 18 to 30px, and columns 40 to 44px on the join, lobby and ready screens. Turn screens fill the height of the screen exactly. A short, narrow screen (under 720px wide and 660px high) gets smaller drawings and tighter gaps.

Large shapes may run off the edge. The home tank and bowl do, and so does the bowl on the shared display.

## Elevation & Depth

The system is flat. Depth comes from colour laid on colour: a white card on a tank, a tank on sea glass. The one shadow belongs to the host sheet, which slides over the game on a phone. The side column has no shadow.

### Shadow Vocabulary
- **Host sheet** (`box-shadow: 0 -10px 34px #0b254530`): only for a sheet that covers the live game.

### Named Rules
**The Flat Water Rule.** Tanks, buttons and cards have no shadow. If two things need separating, change the colour or add space.

## Shapes

There are two families of shape, and the difference tells you what you can press.

**Tanks swell.** Tanks, race lanes and the word card have a different radius at each corner, across and down. The lobby tank is `64px 44px 72px 48px / 48px 60px 44px 64px`. The word card is `120px 96px 128px 104px / 100px 124px 96px 116px`. Neighbouring lobby tanks alternate between two outlines. On wide screens the tank for whose turn it is bulges out along its right side.

**Controls are even.** Buttons, inputs, tabs, chips and steppers are full pills. Icon buttons and creature pickers are circles. The largest buttons are rounded blocks with corners of 60 to 110px.

Borders are rare. A 3 to 4px navy border means selected or focused. A pale ring around a creature means that player is still writing.

Icons are simple line drawings with round ends (2.75 stroke in a 24-unit box). Creatures are "the regulars": each is an animal and a person at once (the librarian goldfish, the boxing crab, the monk seal with brain freeze, the parrotfish who is both the pirate and the parrot), with one big prop, a deadpan face, a bold navy outline and a soft shadow down the right side. They are drawn in a 120-unit box with `Ink.elm`.

## Components

### Buttons
Big, soft and easy to hit without looking.
- **Shape:** full pill (999px), at least 58px high. Small ones are 44px.
- **Primary:** Sun Yellow with Navy Ink.
- **Secondary:** White with Navy Ink, for the other choice.
- **Quiet:** plain text with a 2px underline, for ways out such as "Not this phone".
- **Round:** a 48px white circle holding one icon, with a spoken label.
- **Giant:** at least 128px high, with a large line and a smaller line of detail. It starts a turn. During a turn, Got it and Skip are similar blocks, and Got it is larger.
- **States:** hover changes the fill. Pressing shrinks the button to 96%. Focus is a 4px navy outline set 3px away. A disabled primary goes pale yellow and can say what is missing, such as "3 more to write".

### Chips
- **Team choice:** in the host panel, team chips use the team colour. The chosen one has a 3px navy border.
- **Caught word:** Foam pill, 44px high, with a small cross that puts it back in the bowl. Only behind "Fix a mistake", because Fishbowl is a memory game.

### Cards / Containers
- **Tank:** team colour, swelling corners, 20 to 24px of padding, team name at the top left, creatures below.
- **Lane:** a shorter tank with the team name on the left, the team's ride in the water and a very large total on the right (see The race).
- **Word card:** white, swelling corners, one word in the centre. Each new word surfaces from below in 0.42s.

### Inputs / Fields
- **Style:** white pill, 58px high, with 21px text and a 3px clear border.
- **Focus:** the border turns navy and the cursor is coral.
- **Labels:** sit above the field in Title or slightly smaller. Word fields use spoken labels and a placeholder.

### Navigation
- **Host capsule:** a navy pill at the top right of the host's screens. It opens the host panel at any moment.
- **Tabs:** three equal pills in a Sea Glass track. The chosen tab is navy with white text.

### Stepper
A pill with a round minus button, a value in heavy digits with its label, and a round plus button. Team points use the same parts on a team-coloured pill.

### Game switch
Three pills in a white track at the top of the host's lobby, with one line saying how the chosen game works. It uses the same navy chosen state as Tabs.

### The card
How the game says that somebody wrote something. "The Card" in PRODUCT.md has the grammar, `Card.elm` draws it, and every length is a multiple of `--u`, so it is one drawing at every size.
- **Unsigned:** a white block with uneven corners and only the words.
- **Signed:** the writer's creature peeks over the top left edge, holding on with two paws in its own color. Its name is on a navy tag, a little crooked, stuck to the edge beside it. The words are the biggest thing on the card.
- **Seal:** a scalloped green sticker, white-edged with a navy line, over the bottom right corner. It has the guesser's creature, a check and the guesser's name. The card grows at the bottom to make room, so the seal never covers a word.
- **Signing (2 seconds):** the words surface, the creature pops up from behind, the paws grab and the card dips, the creature leans over as its name is slapped on, and the seal comes down last. The name and the seal each land with a thump. The judge's phone plays it in about half the time. With reduced motion the finished card is simply there.

### Answers on the judge's phone (Things)
Each open answer is an unsigned card with a round green check. The judge's own looks exactly like the others. The check has no words, because the turn bar already says who is guessing; a screen reader hears "Joe got this right". Once guessed, the card moves to a "Guessed" pile below, latest first, signed and sealed. Taps do nothing for 0.6 seconds after a card leaves, because the next one has just moved under the finger. When the round is over the rest are signed without a seal, under "Unguessed".

### Turn bar (Things)
A navy bar across the whole bottom edge of the judge's phone, always in reach of a thumb. It holds only the turn: whoever is up, who is next, and one big red button. The button says what happens in big words and why in small ones: "Next turn", "Joe guessed wrong". With nobody else left to guess it says "Try again". The button ignores taps for 0.6 seconds after the turn passes, so a double tap can't skip somebody. If the judge marks an answer that can't have been guessed, a line on top says so (it never says which). When the round is over the bar says why the last guess was worth two and that the judge gets one for judging, and the yellow "Next round" takes the red button's place. Right (Kelp green) and wrong (red, #ff5a4d) are the only buttons in those colors. Right is always a check and wrong is always in words, so color is never the only sign.

### Taking back a turn (Things)
Undo is a quiet button beside the "Answers" heading, away from the turn bar. It is only there when there is something to take back, and it says what: "Undo Joe's point" or "Back to Joe's turn". The heading keeps its height either way, so the answers never jump.

### Who is in and out (Things)
A row with everybody's creature, in the order they will guess. Whoever is up comes first, twice as big, on a yellow circle with a navy ring. The next guesser is beside them in a navy ring, and the row moves along when the turn does. Whoever is out comes after everybody still in, and the judge is last. Faded in a dashed ring with the name struck through is out. On the judge's phone, tapping somebody who is in makes it their turn.

Every other screen has the same order as a list with the points, so nobody is listed twice. Whoever is up has a tall yellow row on top, and whoever is next has the second biggest. When the round is over the list goes back to plain scores, best first, and under each name it says where this round's points came from: "+4 for guesses, +1 for Maya's answer", "+1 for judging".

### What the room is told (Things)
Guessing happens out loud and only the judge taps anything, so every screen says so for as long as somebody is guessing, not just the first time.
- **Before the first guess:** the judge reads every answer out loud first. The headline is "Sam guesses first".
- **Every turn after:** who says it out loud, that the writer owns up, and that the judge marks it. The guesser's own phone says "Sam, guess out loud".
- **Who is next** is in words with their face beside the guesser, as well as in the list, so it can be read from the sofa.
- **Round over:** why the last guess was worth two, and who wrote the answers nobody guessed. They stay secret until then.

On the shared screen the card gets smaller when there is more to say under it, so nothing runs off the bottom. Long answers there stop after two lines; phones show all of it.

### The sea (Deep Down)
One picture runs through the whole game: a sky, neutral water, a sand floor, and a gauge on the right, from 0 at the surface to 100 m on the sea floor. The top word is at the surface and the bottom word is on the sand. The sky takes the color of whoever's turn it is; the water never does.
- **Hiding:** navy, and only on the hider's phone. The yellow button says the clue is out.
- **Aiming:** a target, not a dive. Bands of the team's color marked 2 3 4 3 2 cross the water, and only that team's phones have the handle. The suit is still on the ride.
- **Pointing:** the flashlight faces out with two dotted outlines, each worth 1. It isn't on until the button is pressed.
- **Searching:** lights out, the view moves in, and the beam travels until it lands on somebody. The wrong way ends in "Nope." and a turn. Eyes blink just ahead of the light. The flashlight only goes sideways for a perfect 4.
- **The score:** each team's points sit in a badge of that team's color, beside what earned them, and again as words in the headline. Badges never cover the opposites or the numbers.
- **Buttons:** navy on the sand, where yellow would vanish.
- With reduced motion there is no drop and no search. The screen goes straight to where everybody ended up.

### Creature in a tank
A creature in a pale circle with a small white glint, the player's name below, and a navy tick once their words are in. Until then the circle is only a ring and the creature is faded. New arrivals swim up into place in 0.7s. In Fishbowl, once their words are in they leave the circle and climb aboard the team's ride. In the lobby, tapping your own creature plays its habit and its voice, at most once every three seconds. Wins from earlier games sit under the name.

### Rides
Six vessels, drawn with `Ink.elm` in `Vessel.elm`: pirate ship, submarine, canoe, bathtub, couch and Santa's sleigh. Each has the navy outline and right-hand shadow of the creatures, its own colours on any team's tank, and a deadpan line ("Mostly paperwork."). The crew sit behind the rail, or one to a porthole, wearing whatever hats they have. More than five sit in two rows. A new ride drops into the water and rocks once.

Water is Navy Ink at 17% over the team colour, with a wavy top edge. It is one shape, so it has no seam, and it fills the tank to the bottom.

### Picking the ride, the color and the name
On the phone of whoever has the job, a tank shows the ride with the crew in it. Below it are six circles with rides, six circles of color, or three name ideas that suit the ride and a field for their own. One person can have all three jobs: then each has a small heading and the picture shrinks, so that everything changes in view. On the shared screen there is no picture, because the real tanks are right below, and the headings move to the left of the choices. The chosen one has a navy border. Rides taken by another team fade and can't be pressed. A color that's taken stays bright and has that team's ride in it. Picking applies at once, so there is no button to confirm and Sun Yellow stays free for starting the game. Before anybody on a team is done, its tank says "First one done picks the ride". After that it says what the next one gets, as long as there is something left. Under the names of people aboard is what they pick.

### Stealing hats
A white "Steal" pill under anybody whose hat this phone can take, for people whose words are in. After a steal the pill fills from left to right over four seconds, and it can be used again when it is full. Both hats drop onto their new heads in 0.6s. A navy pill under the lobby's heading says who took what, and somebody who was robbed while writing reads it above their words. It never gets in the way of putting the phone down.

Every hat has its own drawing and every creature has a place to wear one (`headOf` in `Creature.elm`), set by hand. Some are not heads: the narwhal spears its hat and the anglerfish hangs it on the lure.

### The crown (Things)
Sun yellow with coral and blue stones, taller than any hat, so it stands out of the circles in lists and whoever has it can be found from the sofa. It is the only thing worn that glints.

It changes heads at the end of a game, right after the count and never before, or it would give away who won. One line under the winner's name says what happened ("Maya takes the crown from Dillon", "Maya keeps the crown, 3 in a row"). Beside it the crown lifts off the old champ, who is left bareheaded for the moment, and then drops onto the winner in the bowl and in the scores. A champ who keeps it just keeps it on. In the next game, the first time somebody catches them, the reveal says "Grandma caught the champ". `/moments/crown` plays it.

### Entrance
When somebody joins, the shared screen shows them for 2.6 seconds on a tank that rises from the bottom edge: the creature, the name in large type, and who it is ("The gentleman"). It never blocks taps, and only appears in the lobby.

### Who's up
The team that's up, all on one tank. Whoever goes next is large, with no circle, and named in the heading below. Teammates sit beside them in small pale circles, and tapping one swaps them in. The yellow "Start my turn" button is on that person's own phone. Other phones say to start there, with a quiet way to start here instead.

### Showing off during a game
Your own creature sits in a white circle in the top corner of your phone. Tapping it makes the creature pop up along the bottom of every screen for 2.4 seconds, with its name. During a turn it stays on the bowl's side, never over the numbers, and never appears on the clue giver's phone.

### The race
Between turns each team has a lane in place of a plain score row, beside who's up. Its ride sits as far along as its score, and a line of white buoys marks the finish, four fifths of the way across. The boat sails from its old place to its new one in 1.5s. The total stays the largest thing in the lane, because it has to be read from across the room. The points for each round are written in the water, only at the end. With reduced motion on, boats are simply in the right place. The turn screen never shows the race, because the bowl is the clock.

Below the lanes, one line says what the last turn got. A remarkable turn adds the medal for it and a short fact, but not the title's name, so the ending keeps its surprise.

One line above the lanes says what changed ("Lagoon takes the lead back") or what the team that's up needs ("Lagoon needs 4 to catch up", and near the end "Coral needs 3 of the last 5 to win"). It goes quiet about a gap that can't be closed any more. A white "+n" pill hops up beside the name of the team that just scored, and its total swells once. Before any points it says "Nobody's moved yet".

### The race, told
The race beside "who's up" shows the whole game, so one word moves a boat very little. Straight after a turn the shared screen shows only the stretch the boats are on, across the whole screen, with a buoy for every point.

1. **The count.** "Dillon got…" for a second and a half, then a push through the water for each word. The point that puts a new team in front is held back nearly a second.
2. **The news.** One line for what happened ("Lagoon takes the lead") and one for the gap ("2 ahead of Coral"). The water is always the color of the team in front, and a new leader floods in over the old one. The new leader's boat dances and the others rock in its wake.
3. **The entrance.** The next person's creature, as big as the screen allows, their name, then something true about them, then where their team stands. It never gives away a word, and after a bad turn it says "Back for another go".

It takes about ten seconds. `Recap.elm` has the timing and the words, `Intro.elm` has the facts, and `RecapScreen.elm` draws it.

### Dares
A tank in the color of the team that's waiting, under the race. Their three dares are rounded blocks side by side. One tap makes the offer for 2 points, and then +1, +2 and +3 appear beside the heading. The chosen ones turn white with a navy border. The team that's up only sees the tank once there is an offer. On a narrow phone it comes before the race.

The clue giver answers with the button that starts the turn: a giant yellow "Take it for 2 points", or a white "Start without it". During the turn the dare sits in a white pill under the numbers and on the clue giver's phone, always smaller than the seconds.

Afterwards the same spot asks "Did Dillon do it?" in the color of the clue giver's team, with two equal white buttons that say who gets the points. The rule for arguments is written below: "Still arguing? Then it's a yes." The result is one plain line. With the last bowl empty, the question gets the big tank and the finale waits for it.

Dares live in `Dares.elm`. Each one has to work with a phone in one hand and both eyes on it, suit the round, be fine for a grandparent, and be easy to catch somebody slipping on. Keep them under 40 letters, with no word longer than ten.

### The ending
"And the winner is" stays up for 2.6 seconds while the scores count up, the boats sail with them and the bowl is empty. Then the winner's colour fills the tank and the winning creatures bounce in the bowl. After about three seconds everybody gets a title, one at a time (see Titles). Then the winner comes back with every title listed, the best first. "Wins so far" appears from the second game.

In Fishbowl the points for each team sit beside all of this as a graph: one line per team, in team colour with a navy outline, ending in a circle with its score. It draws itself once, in 2.4 seconds. Under it are up to three facts about the teams, such as a comeback or how often the lead changed hands. They follow the same rules as titles. In the last list they go below the titles.

### A guessed answer in Things
Before a guess, whoever is up fills the shared screen. After a right one the card is signed and sealed there, bigger than anywhere else. From the second one in a turn, everybody they have caught lines up below, until the turn passes. Once the seal has landed, one true line about the two of them slides in, when there is something worth saying: "Grandma gets Dillon back", "3 in a row for Grandma", "Grandma takes the lead". The most dramatic fact wins, and an ordinary guess gets none, so a line always means something. The room is already looking up and laughing, so it adds to that moment and never asks for a tap. The last line says if they get another guess, or where the points went at the end of the round. `Caught.elm` has the facts.

### Titles
Everybody gets one at the end of every game. The drawing and the title come up on Foam with "goes to", and 1.4 seconds later the tank fills with colour, the creature surfaces and says its line, and one plain sentence says why. The best are saved for last. Each takes 2.8 to 4 seconds, and "Show them all" skips to the end. In the next lobby the drawing is pinned to the creature's circle and the title sits under the name.

Titles are deadpan. They may tease, but each is a true fact about the game, none says who was worst, and none gives away an answer that wasn't guessed. In Things, titles quote the answer that earned them. Titles for writing use the latest one and titles for guessing the first, so the same answer seldom comes up twice. A title may name its word, because by then Fishbowl is over. What gets said between turns never does. They are never worth points. Two are about dares: Daredevil for keeping one up, and Worth a shot for slipping. Both say which dare it was. Turning one down is never mentioned.

### Mute
A 48px navy circle beside the Host capsule, only on screens that play sound.

### The bowl
White rim, pale glass, two waves drifting at different speeds, sand and weed. The water level shows time left in a turn, or words written while joining. There is one bubble per word, and a bubble pops when its word is guessed. Creatures bob gently. The water moves in a straight line so it reads as a clock.

For the last ten seconds each new digit pulses as it appears. Movements that respond to people ease out quickly (`cubic-bezier(.16, 1, .3, 1)`). Each regular also has one small habit (the crab throws two punches, the axolotl looks over its shades) that lasts about two seconds and comes round every 9 to 14 seconds, never in step with the others. Creatures in pickers, chips and lists keep still. With reduced motion on, habits, waves, bobbing, pulses and entrances stop, but the water still falls because it carries the time.

## Sound

Sounds belong to the room, so they come from the shared screen and not from everybody's phone. The one exception is the sound at the end of a turn, which also plays on the phone giving clues.

- **Creature voices:** one for each regular, about a second long and in character (the librarian shushes, the commodore sounds a ship's horn). They play on joining, on walking up to give clues, on showing off, on getting a title, on stealing a hat, and in Things when an answer turns out to be theirs.
- **Game sounds:** a pop for a guessed word, a tick for each of the last five seconds, four falling plops for time up (the last water going down the plughole), a splash when the bowl is emptied, and at the end rising bubbles, then one loose, warm chord on soft mallets.
- **Deep Down:** a gulp and a trail of bubbles as the suit goes over the side, a click as the flashlight comes on, a low note for the wrong way, and two soft mallets when somebody is found, four for a perfect 4.
- **Made on the spot:** everything is synthesised in `elm-pkg-js-includes.js`. Struck sounds ring away; sung or blown ones hold, then fade.
- **Soft and round.** The plop for a guessed word sets the level. Nothing is harsher or much louder than it, so no buzzers, alarms, fanfares or video game jingles. It should suit a living room with everybody's mom in it.
- **No background music.** The room makes its own noise.

## Do's and Don'ts

### Do:
- **Do** use the bowl, or draining team colour, to show time.
- **Do** fill the whole turn screen with the guessing team's colour.
- **Do** keep one yellow action per screen, and make everything else white, quiet or navy.
- **Do** put the team's name next to its colour, on scores and in the lobby.
- **Do** keep controls at least 44px high, and much larger during a turn.
- **Do** draw new creatures with `Ink.elm`: animal first, one prop, an expression nobody else has. Check them at 34px and on blue water at `/creatures`.
- **Do** draw an object for each new title in `Medal.elm`, the same way. Check it at 34px, at the bottom of `/creatures`.
- **Do** play through `/moments` after changing a screen, with long names, more teams and other shared screens.
- **Do** look at every hat on a new creature, and every creature in a new hat, at the bottom of `/creatures`.
- **Do** try the longest names (20 wide letters) wherever a team or person is named.
- **Do** check new screens on a narrow phone, a short folded phone and a wide one, with the host panel open.

### Don't:
- **Don't** use a ring timer, or put the game on a purple gradient.
- **Don't** use emoji or stock icons in place of drawn creatures.
- **Don't** add shadows to tanks, cards or buttons.
- **Don't** give a button swelling tank corners, or a tank even pill corners.
- **Don't** set Soft Ink on a team colour.
- **Don't** add a second typeface.
- **Don't** let a sound be the only sign that something happened, or play one that gives away a word or a writer.
- **Don't** speed up, ease or bounce the falling water.
