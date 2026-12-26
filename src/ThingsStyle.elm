module ThingsStyle exposing (css)

{-| Styles for the game switch and for Things. There are no teams in Things, so
everybody shares the Lagoon tank.
-}


css : String
css =
    """
/* Which game */
.lobby > .games { display: grid; gap: 8px; justify-items: start; }
.games .tabs { width: 100%; max-width: 400px; flex: none; background: var(--white); }
.games .tab { min-height: 50px; font-size: 20px; }
.over-next { display: flex; flex-wrap: wrap; gap: 0 10px; }
/* A tie fills the tank with yellow, where a yellow button would vanish. */
.team-none .over-next .primary, .team-none .over-next .primary:hover:not(:disabled) { background: var(--ink); color: var(--white); }

/* Prompts */
.prompt-short { font-size: 46px; letter-spacing: -.03em; }
.prompt-medium { font-size: 38px; letter-spacing: -.02em; }
.prompt-long { font-size: 28px; letter-spacing: -.01em; line-height: 1.1; }
.up-next.prompt-tank h1 { overflow-wrap: anywhere; }
.up-next h1.prompt-medium { font-size: 38px; }
.up-next h1.prompt-long { font-size: 28px; }

/* Writing an answer */
.answer-screen { min-height: 100dvh; display: grid; align-content: start; gap: 4px; }
.answer-form { display: grid; gap: 24px; }
.answer-prompt { background: var(--team); padding: calc(var(--safe-t) + 56px) var(--safe-r) 34px var(--safe-l); border-radius: 0 0 90px 54px / 0 0 54px 70px; overflow-wrap: anywhere; }
.answer-write { display: grid; gap: 12px; padding: 0 var(--safe-r) 0 var(--safe-l); }
.answer-write .hint { text-align: center; }
.answer-who { display: flex; align-items: center; gap: 12px; }
.answer-who .creature { display: block; width: 62px; }
.answer-skip { display: grid; justify-items: center; padding: 0 var(--safe-r) var(--safe-b) var(--safe-l); }

/* Waiting for the rest */
.waiting-side { justify-items: center; }
.waiting-side .done { width: 100%; max-width: 420px; }
.waiting-bowl { width: min(320px, 74vw); }

/* An answer the room has guessed */
.reveals, .reveal { display: grid; gap: 18px; min-width: 0; width: 100%; }
.reveal-creature { width: 96px; flex: none; animation: hop .7s .2s var(--out) backwards; }
.turn-now h1 { min-width: 0; overflow-wrap: anywhere; text-wrap: balance; }
.turn-now { display: flex; align-items: center; gap: 14px; min-width: 0; }
.up-next .turn-now h1 { font-size: 34px; }
#turn-now.lead { font-weight: 700; text-wrap: balance; }

/* Who is in, who is out and who is up */
.roster { display: grid; align-items: start; grid-template-columns: repeat(auto-fill, minmax(48px, 1fr)); gap: 10px 4px; width: 100%; }
.spot { display: grid; justify-items: center; align-content: start; min-width: 0; line-height: 1.1; text-align: center; border-radius: 24px; }
.spot .small-bubble { width: 54px; height: 54px; border: 4px solid transparent; }
/* Whoever is up takes twice the room, in the one bright spot of the row. */
.spot.up { grid-column: span 2; grid-row: span 2; }
.spot.up .small-bubble, .judge-side .roster .spot.up .small-bubble { width: 96px; height: 96px; padding: 5px; border: 5px solid var(--ink); background: var(--sun); animation: landed .6s var(--out); }
.spot.up .spot-name { font-size: 20px; font-weight: 800; }
.spot.up .spot-note { font-size: 16px; }
.spot.next .small-bubble { border-color: var(--ink); background: var(--white); }
.spot.next .spot-note { font-weight: 800; }
.spot-name { margin-top: 3px; font-weight: 700; font-size: 15px; max-width: 100%; overflow: hidden; text-overflow: ellipsis; white-space: nowrap; }
.spot-note { font-size: 14px; }
.spot.up .spot-note { font-weight: 800; }
/* The same order as a list, with the points. */
.seat-name, .seat-note { display: block; }
.seat-note { margin-top: 2px; font-size: 15px; font-weight: 500; }
.seat-row .small-bubble { border: 3px solid transparent; }
.seat-row.up { background: var(--sun); padding-block: 8px; }
.seat-row.up .small-bubble { width: 72px; height: 72px; border-color: var(--ink); background: var(--white); animation: landed .6s var(--out); }
.seat-row.up .tally-name { font-size: 25px; font-weight: 800; }
.seat-row.up .seat-note, .seat-row.next .seat-note { font-weight: 800; font-size: 16px; }
.seat-row.next .small-bubble { width: 58px; height: 58px; border-color: var(--ink); background: var(--white); }
.seat-row.next .tally-name { font-size: 23px; font-weight: 800; }
.seat-row.out { background: transparent; outline: 3px dashed var(--ink); outline-offset: -3px; }
.seat-row.out .creature { opacity: .4; }
.seat-row.out .small-bubble { background: transparent; }
.seat-row.out .seat-name { font-weight: 500; text-decoration: line-through; }
.spot.out .small-bubble { background: transparent; border: 3px dashed var(--ink); }
.spot.out .creature { opacity: .4; }
.spot.out .spot-name { font-weight: 500; text-decoration: line-through; }
.next-up { display: flex; align-items: center; gap: 10px; font-size: 20px; font-weight: 700; line-height: 1.15; overflow-wrap: anywhere; }
.unguessed-rows { display: grid; gap: 8px; }
/* The last card has its moment first. */
.revealing .unguessed-rows { animation: says .5s 2.1s var(--out) backwards; }
.unguessed-row { display: flex; align-items: center; gap: 10px; font-size: 17px; line-height: 1.2; }
.unguessed-row p { min-width: 0; overflow-wrap: anywhere; }
.haul { display: flex; flex-wrap: wrap; align-items: center; gap: 4px; font-weight: 700; }
.haul > span:first-child:not(.guesser-bubble) { margin-right: 6px; }
.reveal-fact { margin-top: 2px; font-size: 27px; font-weight: 700; line-height: 1.15; text-wrap: balance; overflow-wrap: anywhere; animation: says .5s 2.1s var(--out) backwards; }

/* The card. Whoever wrote it holds it up from behind, and whoever guessed it is
   stuck on top. "The Card" in PRODUCT.md has the grammar. Everything is measured
   in --u, so it is the same card at every size. */
.sign { --u: .86px; --pace: 1; position: relative; isolation: isolate; width: 100%; min-width: 0; margin-top: calc(114 * var(--u)); animation: floats-up calc(var(--pace) * .42s) var(--out) backwards; }
.sign.sealed { margin-bottom: calc(58 * var(--u)); }
.sign.ownerless { margin-top: calc(24 * var(--u)); }
.sign-sheet { position: relative; z-index: 1; padding: calc(40 * var(--u)) calc(34 * var(--u)) calc(42 * var(--u)); background: var(--white); border-radius: calc(52 * var(--u)) calc(44 * var(--u)) calc(58 * var(--u)) calc(46 * var(--u)) / calc(44 * var(--u)) calc(54 * var(--u)) calc(44 * var(--u)) calc(50 * var(--u)); transform-origin: 22% 100%; animation: grabbed calc(var(--pace) * .5s) calc(var(--pace) * .72s) var(--out); }
/* Room for the seal, so that it never covers a word. */
.sealed .sign-sheet { padding-bottom: calc(94 * var(--u)); }
.sign-words { font-weight: 800; font-size: calc(44 * var(--u)); line-height: 1.04; letter-spacing: -.02em; overflow-wrap: anywhere; text-wrap: balance; }
.long .sign-words { font-size: calc(31 * var(--u)); letter-spacing: -.01em; line-height: 1.1; }
.longest .sign-words { font-size: calc(26 * var(--u)); }
/* Cut off below the top edge, so nobody shows under a short card before popping up. */
.sign-holder { position: absolute; z-index: 0; left: calc(24 * var(--u)); bottom: calc(100% - 36 * var(--u)); width: calc(136 * var(--u)); clip-path: inset(-70% -40% 0); }
.sign-creature { transform-origin: 50% 100%; animation: pops-up calc(var(--pace) * 1s) calc(var(--pace) * .42s) backwards; }
.sign-paw { position: absolute; z-index: 2; top: calc(-9 * var(--u)); width: calc(25 * var(--u)); height: calc(27 * var(--u)); border: calc(4 * var(--u)) solid var(--ink); border-radius: 45% 45% 50% 50%; animation: grabs calc(var(--pace) * .26s) var(--out) backwards; }
.sign-paw.left { left: calc(38 * var(--u)); animation-delay: calc(var(--pace) * .66s); }
.sign-paw.right { left: calc(122 * var(--u)); animation-delay: calc(var(--pace) * .76s); }
.sign-name { position: absolute; z-index: 2; left: calc(168 * var(--u)); top: calc(-21 * var(--u)); max-width: calc(100% - 184 * var(--u)); padding: calc(8 * var(--u)) calc(19 * var(--u)) calc(10 * var(--u)); background: var(--ink); color: var(--white); font-weight: 800; font-size: calc(27 * var(--u)); line-height: 1.1; border-radius: calc(18 * var(--u)) calc(22 * var(--u)) calc(16 * var(--u)) calc(21 * var(--u)); transform: rotate(-2deg); animation: stuck-on calc(var(--pace) * .34s) calc(var(--pace) * 1.08s) var(--out) backwards; }
.ownerless .sign-name { left: calc(30 * var(--u)); }
.sign-name > span:first-child, .seal-name > span:first-of-type { display: block; overflow: hidden; text-overflow: ellipsis; white-space: nowrap; }
.seal { position: absolute; z-index: 3; right: calc(-10 * var(--u)); bottom: calc(-62 * var(--u)); width: calc(150 * var(--u)); height: calc(150 * var(--u)); transform: rotate(9deg); animation: sealed calc(var(--pace) * .46s) calc(var(--pace) * 1.55s) backwards; }
.seal-edge { display: block; width: 100%; height: 100%; }
.seal-face { position: absolute; left: 21%; top: 9%; width: 58%; }
.seal-name { position: absolute; right: 0; bottom: 9%; display: flex; align-items: center; justify-content: center; gap: calc(4 * var(--u)); min-width: 100%; width: max-content; max-width: calc(300 * var(--u)); padding: calc(3 * var(--u)) calc(12 * var(--u)) calc(4 * var(--u)) calc(8 * var(--u)); background: var(--kelp); border: calc(4 * var(--u)) solid var(--ink); border-radius: 99px; font-size: calc(23 * var(--u)); font-weight: 800; line-height: 1.1; }
.seal-name .icon { flex: none; width: calc(21 * var(--u)); height: calc(21 * var(--u)); stroke-width: 4.5; }
.unseen { position: absolute; width: 1px; height: 1px; overflow: hidden; clip-path: inset(50%); white-space: nowrap; }
/* Not `surface`, which cuts its own round corners and would change these ones. */
@keyframes floats-up { from { transform: translateY(46px) scale(.9); opacity: 0; } }
/* Up from behind, a lean over to slap the name on, and back. */
@keyframes pops-up { 0% { transform: translateY(105%); animation-timing-function: cubic-bezier(.16, 1, .3, 1); } 34% { transform: translateY(-11%) scale(.95, 1.07); } 48% { transform: translateY(2%) scale(1.03, .97); } 58% { transform: none; } 70% { transform: rotate(9deg) translateY(-3%); } 100% { transform: none; } }
@keyframes grabs { from { transform: translateY(70%) scale(.3); opacity: 0; } 60% { transform: scale(1.25, .85); } }
@keyframes grabbed { 0% { transform: none; } 30% { transform: translateY(calc(5 * var(--u))) rotate(-1.4deg); } }
@keyframes stuck-on { 0% { transform: translateY(-60%) scale(1.8) rotate(-22deg); opacity: 0; } 55% { transform: scale(.92) rotate(3deg); opacity: 1; } }
@keyframes sealed { 0% { transform: scale(2.3) rotate(-24deg); opacity: 0; animation-timing-function: cubic-bezier(.7, 0, .84, 0); } 45% { transform: scale(.88) rotate(13deg); opacity: 1; animation-timing-function: cubic-bezier(.16, 1, .3, 1); } 70% { transform: scale(1.05) rotate(7deg); } }

/* The judge's phone */
.judge { min-height: 100dvh; background: var(--team); display: grid; align-content: start; gap: 22px; padding: calc(var(--safe-t) + 56px) var(--safe-r) calc(var(--safe-b) + 6px) var(--safe-l); }
/* The bar at the bottom reaches every edge. */
.judge.reading { grid-template-rows: auto 1fr auto; align-content: normal; padding-bottom: 0; }
.judge-side, .judge-main { display: grid; gap: 14px; align-content: start; min-width: 0; }
.judge-side { justify-items: start; overflow-wrap: anywhere; }
.judge-side .quiet, #next-judge .quiet { padding-inline: 0; }
.reading-prompt { padding-right: 60px; font-size: 28px; line-height: 1.05; letter-spacing: -.02em; text-wrap: balance; }
.judge-side .roster .small-bubble { width: 48px; height: 48px; }
.judge-main > .small { justify-self: start; }
.prompt-options { display: grid; gap: 10px; }
.answers { display: grid; }
.prompt-option { min-height: 76px; padding: 16px 26px; border-radius: 38px; background: var(--white); text-align: left; font-weight: 700; font-size: 22px; line-height: 1.15; text-wrap: balance; }
.own-prompt { display: grid; gap: 8px; margin-top: 10px; }
.answer { display: flex; align-items: center; gap: 10px; min-height: 68px; padding: 9px 10px 9px 24px; border-radius: 34px 28px 36px 30px / 30px 36px 28px 34px; background: var(--white); }
.answer-text { flex: 1; min-width: 0; font-weight: 700; font-size: 25px; line-height: 1.12; overflow-wrap: anywhere; text-wrap: balance; }
.pile { display: grid; gap: 10px; }
.signed-pile { gap: 4px; }
.guessed-pile { margin-top: 8px; }
.guessed-pile .pile-head { padding-left: 21px; }
/* Smaller and quicker: the judge has the next guess to listen to. */
.signed-pile .sign { --u: .62px; --pace: .55; }
/* The same height with or without Undo, so the answers never jump. */
.pile-head { display: flex; align-items: center; justify-content: space-between; gap: 12px; min-height: 48px; padding-left: 24px; }
.pile-head h2 { flex: none; font-size: 21px; }
.pile-head .quiet { min-width: 0; min-height: 48px; padding-inline: 8px; gap: 6px; text-align: left; line-height: 1.1; }
.pile-head .icon { flex: none; }
/* An answer that is guessed leaves for the pile below, or the turn passes, and
   something else is now under the judge's finger. A second tap does nothing until
   it has settled. */
.settling { animation: settle .6s; }
@keyframes settle { from, 99% { pointer-events: none; } to { pointer-events: auto; } }
.slip { padding: 4px 8px 2px; font-weight: 600; font-size: 17px; line-height: 1.25; text-wrap: balance; }
/* Right and wrong are the only green and red buttons, and always say which. */
.verdict-right { flex: none; display: grid; place-items: center; width: 52px; height: 52px; border-radius: 50%; background: var(--kelp); }
.verdict-right .icon { width: 30px; height: 30px; stroke-width: 3.5; }
.verdict-wrong { flex-direction: column; gap: 1px; min-height: 70px; padding: 8px 20px 9px; line-height: 1.15; background: var(--wrong); }
.verdict-wrong strong, .verdict-wrong span { max-width: 100%; overflow-wrap: anywhere; text-wrap: balance; }
.verdict-wrong strong { font-size: 24px; font-weight: 800; }
.verdict-wrong span { font-size: 16px; font-weight: 600; }

/* Whose turn it is, along the whole bottom edge of the judge's phone */
.turn-bar { --wrong: #ff5a4d; position: sticky; bottom: 0; z-index: 2; display: grid; gap: 10px; margin-inline: calc(-1 * var(--safe-l)) calc(-1 * var(--safe-r)); padding: 12px var(--safe-r) var(--safe-b) var(--safe-l); border-radius: 34px 28px 0 0; background: var(--ink); color: var(--white); }
.turn-bar .primary, .turn-bar .small-bubble { color: var(--ink); }
.turn-bar .primary { width: 100%; }
.turn-bar-now { display: flex; align-items: center; gap: 12px; min-height: 50px; padding-left: 4px; }
.turn-bar-words { flex: 1; min-width: 0; display: grid; line-height: 1.15; overflow-wrap: anywhere; }
.turn-bar-words strong { font-size: 20px; }
.turn-bar-words span { font-size: 16px; text-wrap: balance; }
.turn-bar :focus-visible { outline-color: var(--sun); }
.guesser-bubble { display: block; width: 68px; height: 68px; padding: 1px; border-radius: 50%; background: var(--glass); border: 4px solid transparent; flex: none; }
.guesser-bubble .creature { display: block; }
.guesser-bubble .creature * { animation: none; }
.small-bubble { width: 48px; height: 48px; padding: 2px; border: 0; background: #effcfd; }
@media (hover: hover) {
  .prompt-option:hover { background: #effbfc; }
  .verdict-right:hover:not(:disabled) { background: #7eebb0; }
  .verdict-wrong:hover:not(:disabled) { background: #ff7468; }
  button.spot:hover .small-bubble { border-color: var(--white); }
}

/* Points for each person */
.tallies { display: grid; gap: 8px; }
.tally { display: flex; align-items: center; gap: 12px; background: var(--team); padding: 6px 24px 6px 12px; border-radius: 36px 30px 38px 28px / 32px 38px 28px 36px; }
.tally-name { flex: 1; min-width: 0; font-weight: 700; font-size: 20px; line-height: 1.05; overflow-wrap: anywhere; }
.tally-points { font-weight: 900; font-size: 42px; line-height: 1; letter-spacing: -.03em; font-variant-numeric: tabular-nums; }

@container stage (min-width: 600px) {
  .lobby > .games { grid-column: 1 / -1; display: flex; align-items: center; gap: 18px; padding-right: 172px; }
  .games .tabs { width: 300px; }
  .games ~ .lobby-room .status { padding-right: 0; min-height: 0; }
  .prompt-tank h1.prompt-short { font-size: min(7.4cqi, 72px); }
  .prompt-tank h1.prompt-medium { font-size: min(5.8cqi, 58px); }
  .prompt-tank h1.prompt-long { font-size: min(4.2cqi, 40px); }
  .prompt-tank { gap: 22px; }
  .prompt-tank h2 { font-size: min(3.4cqi, 30px); text-wrap: balance; }
  .revealing { gap: min(1.6dvh, 18px); }
  .revealing .sign { --u: min(.095cqi, .16dvh); }
  .revealing .sign.longest { --u: min(.095cqi, .13dvh); }
  /* More to say under the card, so it gives up some room. */
  .revealing.streak .sign { --u: min(.08cqi, .125dvh); }
  .revealing.streak .sign.longest { --u: min(.08cqi, .11dvh); }
  .revealing .small-bubble { width: 38px; height: 38px; }
  .revealing.round-over .sign { --u: min(.07cqi, .11dvh); }
  .revealing.round-over .sign.longest { --u: min(.07cqi, .075dvh); }
  .revealing h2 { font-size: min(3.2cqi, 5dvh); }
  .revealing .lead { font-size: min(2.3cqi, 3.6dvh); }
  .reveal-creature { width: min(16cqi, 25dvh); }
  .up-next .turn-now h1 { font-size: min(5.4cqi, 54px); }
  .next-up { font-size: min(2.6cqi, 4.2dvh); }
  .unguessed-row { font-size: min(2cqi, 3.2dvh); }
  .unguessed-row p { display: -webkit-box; -webkit-box-orient: vertical; -webkit-line-clamp: 2; overflow: hidden; }
  .turn-now .reveal-creature { width: min(20cqi, 34dvh); }
  .reveal-fact { font-size: min(3.9cqi, 6.4dvh); }
  .waiting-bowl { width: min(36cqi, 56dvh); }

  .answer-screen { align-content: center; }
  .answer-form { grid-template-columns: 1fr 1fr; gap: 40px; align-items: center; }
  .answer-prompt { align-self: stretch; min-height: 100dvh; display: grid; align-content: center; padding: 30px 44px 30px max(36px, env(safe-area-inset-left)); border-radius: 0 120px 84px 0 / 0 46% 54% 0; }
  .answer-prompt h1 { font-size: min(6cqi, 60px); }
  .answer-prompt h1.prompt-long { font-size: min(4cqi, 36px); }
  .answer-write { padding-left: 0; }

  .reading-prompt { padding-right: 0; font-size: 38px; }
  .judge { grid-template-columns: 4fr 6fr; gap: 22px 36px; padding-top: calc(var(--safe-t) + 20px); }
  .judge-side { position: sticky; top: calc(var(--safe-t) + 20px); align-self: start; }
  .judge.reading { grid-template-rows: 1fr auto; }
  .judge-main { padding-top: 42px; }
  .turn-bar { grid-column: 1 / -1; grid-template-columns: 4fr 6fr; align-items: center; gap: 12px 36px; }
  .slip { grid-column: 1 / -1; }
  .seat-row.up { padding-block: 10px; }
  .seat-row.up .small-bubble { width: 84px; height: 84px; }
  .seat-row.up .tally-name { font-size: 28px; }
  .crowd .seat-row.up { grid-column: 1 / -1; }
  .crowd { grid-template-columns: 1fr 1fr; }
  .crowd .tally { gap: 8px; padding: 4px 16px 4px 8px; }
  .crowd .tally-name { font-size: 17px; }
  .crowd .tally-medal { display: none; }
  .crowd .tally-points { font-size: 32px; }
}
"""
