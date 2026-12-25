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
.listening-count { display: flex; align-items: center; gap: 14px; font-weight: 700; font-size: 26px; line-height: 1; margin-top: 8px; }

/* An answer the room has guessed */
.reveals, .reveal { display: grid; gap: 18px; min-width: 0; width: 100%; }
.reveal { gap: 0; }
.reveal-answer { background: var(--white); padding: 24px 30px 30px; border-radius: 60px 48px 66px 52px / 50px 62px 48px 58px; font-weight: 800; font-size: 34px; line-height: 1.05; letter-spacing: -.02em; overflow-wrap: anywhere; text-wrap: balance; animation: surface .42s var(--out); }
.reveal-answer.long { font-size: 25px; letter-spacing: -.01em; }
.reveal-who { display: flex; align-items: center; gap: 14px; margin-top: -12px; }
.reveal-creature { width: 128px; flex: none; animation: hop .7s .2s var(--out) backwards; }
.reveal-who h1 { overflow-wrap: anywhere; }
.up-next .reveal-who h1 { font-size: 34px; }
.revealing .display-count { font-size: 40px; }
.reveal-fact { margin-top: 16px; font-size: 27px; font-weight: 700; line-height: 1.15; text-wrap: balance; overflow-wrap: anywhere; animation: says .5s 1.1s var(--out) backwards; }

/* The judge's phone */
.judge { min-height: 100dvh; background: var(--team); display: grid; align-content: start; gap: 22px; padding: calc(var(--safe-t) + 56px) var(--safe-r) calc(var(--safe-b) + 6px) var(--safe-l); }
.judge-side, .judge-main { display: grid; gap: 14px; align-content: start; min-width: 0; }
.judge-side { justify-items: start; overflow-wrap: anywhere; }
.judge-side .quiet, #next-judge .quiet { padding-inline: 0; }
.judge-main > .small { justify-self: start; }
.prompt-options, .answers { display: grid; gap: 10px; }
.prompt-option { min-height: 76px; padding: 16px 26px; border-radius: 38px; background: var(--white); text-align: left; font-weight: 700; font-size: 22px; line-height: 1.15; text-wrap: balance; }
.own-prompt { display: grid; gap: 8px; margin-top: 10px; }
.answer { background: var(--white); border-radius: 36px; }
.answer.guessed { background: #ffffff8c; }
.answer.open { background: var(--white); }
.answer-row { width: 100%; min-height: 72px; padding: 14px 16px 14px 26px; display: flex; align-items: center; justify-content: space-between; gap: 12px; text-align: left; border-radius: 36px; }
.answer-words { display: grid; gap: 3px; min-width: 0; overflow-wrap: anywhere; }
.answer-text { font-weight: 700; font-size: 25px; line-height: 1.12; }
.answer.guessed:not(.open) .answer-text { font-size: 20px; font-weight: 600; }
.answer-result { font-weight: 600; font-size: 16px; }
.answer-pick { display: grid; gap: 12px; padding: 2px 20px 18px; }
.answer-pick h2 { font-size: 18px; padding-left: 6px; }
.answer-pick .answer-result { padding-left: 6px; }
.answer-pick .quiet { justify-self: start; padding-inline: 6px; font-size: 17px; }
.guessers { display: grid; grid-template-columns: repeat(auto-fill, minmax(76px, 1fr)); gap: 12px 4px; }
.guesser { display: grid; align-content: start; justify-items: center; gap: 4px; min-width: 0; font-weight: 700; font-size: 16px; line-height: 1.1; overflow-wrap: anywhere; }
.guesser-bubble { display: block; width: 68px; height: 68px; padding: 1px; border-radius: 50%; background: var(--glass); border: 4px solid transparent; flex: none; }
.guesser.chosen .guesser-bubble { border-color: var(--ink); background: var(--white); }
.guesser-bubble .creature { display: block; }
.guesser-bubble .creature * { animation: none; }
.small-bubble { width: 48px; height: 48px; padding: 2px; border: 0; background: #effcfd; }
@media (hover: hover) {
  .prompt-option:hover, .answer:not(.open, .guessed) .answer-row:hover { background: #effbfc; }
  .guesser:hover .guesser-bubble { background: #eafafb; }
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
  .listening-count { font-size: min(4cqi, 32px); }
  .listening-count .display-count { font-size: min(12cqi, 20dvh); }
  /* The answer is the news, so the count steps back. */
  .revealing { gap: min(2.6dvh, 22px); }
  .revealing .listening-count { margin-top: 0; font-size: min(2.8cqi, 26px); }
  .revealing .listening-count .display-count { font-size: min(5cqi, 9dvh); }
  .reveal-answer { font-size: min(5.4cqi, 54px); }
  .reveal-answer.long { font-size: min(3.6cqi, 34px); }
  .reveal-creature { width: min(19cqi, 30dvh); }
  .up-next .reveal-who h1 { font-size: min(4.6cqi, 44px); }
  .reveal-fact { font-size: min(3.9cqi, 6.4dvh); }
  .waiting-bowl { width: min(36cqi, 56dvh); }

  .answer-screen { align-content: center; }
  .answer-form { grid-template-columns: 1fr 1fr; gap: 40px; align-items: center; }
  .answer-prompt { align-self: stretch; min-height: 100dvh; display: grid; align-content: center; padding: 30px 44px 30px max(36px, env(safe-area-inset-left)); border-radius: 0 120px 84px 0 / 0 46% 54% 0; }
  .answer-prompt h1 { font-size: min(6cqi, 60px); }
  .answer-prompt h1.prompt-long { font-size: min(4cqi, 36px); }
  .answer-write { padding-left: 0; }

  .judge { grid-template-columns: 4fr 6fr; gap: 36px; padding-top: calc(var(--safe-t) + 20px); }
  .judge-side { position: sticky; top: calc(var(--safe-t) + 20px); align-self: start; }
  .judge-main { padding-top: 42px; }
  .crowd { grid-template-columns: 1fr 1fr; }
  .crowd .tally { gap: 8px; padding: 4px 16px 4px 8px; }
  .crowd .tally-name { font-size: 17px; }
  .crowd .tally-medal { display: none; }
  .crowd .tally-points { font-size: 32px; }
}
"""
