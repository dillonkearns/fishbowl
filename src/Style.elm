module Style exposing (css)

{-| The look: an aquarium guide map. Flat pools of colour on pale sea glass, one
typeface, and a yellow capsule for whatever you do next.
-}


css : String
css =
    """
@font-face { font-family: Gabarito; font-weight: 400 900; font-display: swap; src: url(/fonts/gabarito-latin.woff2) format("woff2"); unicode-range: U+0000-00FF, U+0131, U+0152-0153, U+02BB-02BC, U+02C6, U+02DA, U+02DC, U+2000-206F, U+20AC, U+2122, U+2191, U+2193, U+2212, U+2215, U+FEFF, U+FFFD; }
@font-face { font-family: Gabarito; font-weight: 400 900; font-display: swap; src: url(/fonts/gabarito-latin-ext.woff2) format("woff2"); unicode-range: U+0100-02BA, U+02BD-02C5, U+02C7-02CC, U+02CE-02D7, U+02DD-02FF, U+1E00-1E9F, U+20A0-20AB, U+2C60-2C7F, U+A720-A7FF; }

:root {
  --glass: #d3f0f2;
  --ink: #0b2545;
  --soft: #35526f;
  --sun: #ffd23f;
  --white: #ffffff;
  --coral: #ff7d69;
  --lagoon: #2fb0f7;
  --kelp: #62e39b;
  --moon: #d3bcf5;
  --flamingo: #ff6fb8;
  --tangerine: #ffa043;
  --out: cubic-bezier(.16, 1, .3, 1);
  --safe-l: max(20px, env(safe-area-inset-left));
  --safe-r: max(20px, env(safe-area-inset-right));
  --safe-t: max(16px, env(safe-area-inset-top));
  --safe-b: max(16px, env(safe-area-inset-bottom));
}
.team-coral { --team: var(--coral); }
.team-lagoon { --team: var(--lagoon); }
.team-kelp { --team: var(--kelp); }
.team-moonlight { --team: var(--moon); }
.team-flamingo { --team: var(--flamingo); }
.team-tangerine { --team: var(--tangerine); }
.team-none { --team: var(--sun); }
.team-wait { --team: #eafafb; }

*, *::before, *::after { box-sizing: border-box; }
html, body { margin: 0; height: 100%; background: var(--glass); }
body { font-family: Gabarito, "Avenir Next", sans-serif; font-size: 18px; line-height: 1.35; color: var(--ink); -webkit-text-size-adjust: 100%; -webkit-tap-highlight-color: transparent; }
h1, h2, p { margin: 0; }
h1 { font-weight: 800; font-size: 34px; line-height: 1.04; letter-spacing: -.02em; text-wrap: balance; }
h2 { font-weight: 700; font-size: 21px; line-height: 1.15; }
p { text-wrap: pretty; }
::selection { background: var(--sun); color: var(--ink); }
.lead { font-size: 21px; line-height: 1.3; }
.icon { width: 1.25em; height: 1.25em; flex: none; }
.creature { display: block; width: 100%; height: auto; overflow: visible; }

button { font: inherit; color: inherit; cursor: pointer; touch-action: manipulation; user-select: none; -webkit-user-select: none; border: 0; background: none; padding: 0; transition: transform .25s var(--out), background-color .2s, opacity .2s; }
button:active:not(:disabled) { transform: scale(.96); }
button:disabled { cursor: default; }
:focus-visible { outline: 4px solid var(--ink); outline-offset: 3px; }
.primary, .secondary, .quiet { display: inline-flex; align-items: center; justify-content: center; gap: 10px; min-height: 58px; padding: 10px 28px; border-radius: 999px; font-weight: 700; font-size: 20px; line-height: 1.1; }
.primary { background: var(--sun); }
.primary:disabled { background: #f6e9b0; color: #4a5a63; }
.secondary { background: var(--white); }
.secondary:disabled { color: var(--soft); opacity: .6; }
.quiet { min-height: 48px; font-weight: 600; font-size: 18px; text-decoration: underline; text-decoration-thickness: 2px; text-underline-offset: 5px; }
.small { display: inline-flex; align-items: center; gap: 8px; min-height: 44px; padding: 6px 18px; border-radius: 999px; background: var(--white); font-weight: 600; font-size: 17px; }
.round { display: inline-grid; place-items: center; width: 48px; height: 48px; border-radius: 50%; background: var(--white); flex: none; }
.round:disabled { opacity: .45; }
@media (hover: hover) {
  .primary:hover:not(:disabled) { background: #ffdf70; }
  .secondary:hover:not(:disabled), .small:hover, .round:hover:not(:disabled) { background: #effbfc; }
}

input { font: inherit; font-weight: 600; font-size: 21px; color: var(--ink); caret-color: var(--coral); width: 100%; min-height: 58px; padding: 8px 24px; border: 3px solid transparent; border-radius: 999px; background: var(--white); -webkit-appearance: none; appearance: none; }
input::placeholder { color: #5b7389; font-weight: 500; opacity: 1; }
input:focus { outline: none; border-color: var(--ink); }
label { font-weight: 700; font-size: 21px; }

.app { min-height: 100vh; min-height: 100dvh; position: relative; overflow-x: clip; }
.center { display: grid; place-content: center; justify-items: center; gap: 16px; }
.loading { width: 180px; }

/* Home */
.home { display: grid; overflow: hidden; padding: var(--safe-t) var(--safe-r) var(--safe-b) var(--safe-l); }
.home-tank { position: absolute; background: var(--lagoon); left: -20%; right: -30%; bottom: -12%; height: 58%; border-radius: 46% 54% 0 0 / 34% 22% 0 0; }
.home-bowl { position: absolute; width: min(94vw, 460px); right: -8vw; bottom: -36px; }
.home-words { position: relative; display: flex; flex-direction: column; align-items: flex-start; gap: 18px; max-width: 420px; }
.home h1 { font-size: min(21vw, 96px); letter-spacing: -.04em; line-height: .9; margin-top: 12px; }
.code-form { display: grid; gap: 8px; width: 100%; max-width: 330px; }
.code-form label { font-size: 18px; }
.code-row { display: grid; grid-template-columns: 1fr auto; gap: 8px; }
.code-row input { text-transform: uppercase; }
.code-row input::placeholder { text-transform: none; }
.notice { background: var(--sun); padding: 14px 22px; border-radius: 28px; font-weight: 600; }

/* The regulars */
.regulars { padding: var(--safe-t) var(--safe-r) calc(var(--safe-b) + 12px) var(--safe-l); display: grid; gap: 28px; align-content: start; }
.regulars-bowl { display: grid; gap: 10px; align-content: start; }
.regulars-bowl h1 { font-size: 46px; letter-spacing: -.03em; }
.regulars-bowl .bowl { display: block; width: min(100%, 460px); margin: 6px auto 0; }
.regulars-tank { background: #1f8fcb; border-radius: 72px 96px 80px 104px / 84px 72px 100px 76px; padding: 34px 18px 38px; display: grid; grid-template-columns: repeat(3, minmax(0, 1fr)); gap: 30px 10px; }
.regular { display: grid; justify-items: center; align-content: start; line-height: 1.2; color: var(--white); font-size: 16px; font-weight: 600; }
.regular .bob { width: min(100%, 138px); }
.regular-name { font-weight: 800; font-size: 20px; margin-top: 4px; }
.regular:nth-child(3n) .bob { animation-delay: -1.1s; }
.regular:nth-child(3n + 1) .bob { animation-delay: -2.2s; }
.regular:focus-visible { outline: 4px solid var(--sun); outline-offset: 4px; border-radius: 40px; }

/* Room shell */
.room { display: flex; }
.stage { flex: 1; min-width: 0; position: relative; container: stage / inline-size; }
.corners { position: absolute; z-index: 5; top: var(--safe-t); right: var(--safe-r); display: flex; gap: 8px; }
.corner { display: inline-flex; align-items: center; gap: 8px; min-height: 44px; padding: 6px 18px 6px 14px; border-radius: 999px; background: var(--ink); color: var(--white); font-weight: 600; font-size: 17px; }
.my-creature { width: 48px; height: 48px; margin-top: -2px; padding: 2px; border-radius: 50%; background: var(--white); flex: none; }
.my-creature:not(.showing-off) .creature * { animation: none; }
.corner.sound { width: 44px; padding: 0; justify-content: center; font-size: 18px; }

/* Somebody new swims up to meet the room, then sinks away */
.entrance { position: fixed; z-index: 8; left: 50%; bottom: 0; width: min(560px, 100vw - 24px); display: flex; align-items: center; gap: 18px; padding: 18px 34px calc(var(--safe-b) + 14px) 22px; background: #1f8fcb; color: var(--white); border-radius: 90px 120px 0 0 / 110px 84px 0 0; pointer-events: none; transform: translateX(-50%); animation: visit 2.6s both; }
.entrance-creature { width: 150px; flex: none; margin-top: -58px; animation: hop .7s .25s var(--out) backwards; }
.entrance-words { min-width: 0; font-size: 22px; font-weight: 600; line-height: 1.15; }
.entrance-name { font-size: 46px; font-weight: 800; letter-spacing: -.03em; line-height: 1; overflow-wrap: anywhere; }

/* Showing off during a game, from the bottom edge */
.audience { position: fixed; z-index: 6; inset: auto 0 0 0; height: 0; pointer-events: none; }
.peek { position: absolute; bottom: 0; width: min(26vw, 24dvh); display: grid; justify-items: center; transform: translateX(-50%); animation: peek 2.4s both; }
@media (min-width: 600px) {
  /* Over the bowl, so that nobody covers the numbers. */
  .audience.by-the-bowl { left: 50%; }
}
.peek-name { position: relative; margin-top: -14px; margin-bottom: 10px; padding: 5px 16px 6px; border-radius: 999px; background: var(--ink); color: var(--white); font-weight: 700; font-size: 20px; line-height: 1.1; white-space: nowrap; }

/* Joining */
.join { min-height: 100dvh; display: grid; gap: 16px; padding: calc(var(--safe-t) + 14px) var(--safe-r) var(--safe-b) var(--safe-l); max-width: 520px; margin: 0 auto; align-content: start; }
.join-me { display: grid; gap: 10px; align-content: start; }
.join-tank { position: relative; height: 142px; margin-bottom: 8px; border-radius: 88px 120px 96px 110px / 96px 88px 100px 80px; background: var(--lagoon); display: grid; place-items: center; }
.join-creature { width: 118px; }
.join-kind { position: absolute; right: 18px; bottom: -14px; background: var(--white); font-weight: 700; padding: 6px 18px; border-radius: 999px; }
.join-persona { font-weight: 600; font-size: 20px; }
.carry-on { display: grid; gap: 8px; font-weight: 600; }
.join-pick { display: grid; gap: 12px; }
.choices { display: grid; grid-template-columns: repeat(4, minmax(0, 78px)); justify-content: space-between; gap: 8px; }
.choice { aspect-ratio: 1; padding: 2px; border-radius: 50%; background: #eefbfc; border: 4px solid transparent; }
.choice.chosen { background: var(--white); border-color: var(--ink); }
.choice:disabled { opacity: .28; }
.join-go { display: grid; justify-items: center; gap: 4px; position: sticky; bottom: 0; padding: 10px 0 var(--safe-b); background: var(--glass); }
.join-go .primary { width: 100%; }

/* Stealing hats */
.news { justify-self: start; background: var(--ink); color: var(--white); font-weight: 700; padding: 10px 20px; border-radius: 26px; animation: arrive .5s var(--out); }
.theft:empty { display: none; }
.theft { display: grid; }
.swimmer-steal { display: block; margin-top: 2px; }
.steal { display: block; padding: 4px 14px; border-radius: 999px; background: linear-gradient(var(--white), var(--white)) 0 0 / 100% 100% no-repeat #ffffff66; font-weight: 700; font-size: 16px; line-height: 1.2; }
.steal.resting { animation: rest 4s linear; }
@keyframes rest { from { background-size: 0 100%; } }
.hat-lands-0 .hat { animation: hat-lands-0 .6s var(--out); }
.hat-lands-1 .hat { animation: hat-lands-1 .6s var(--out); }
@keyframes hat-lands-0 { 0% { transform: translateY(-44px) rotate(-16deg); } 60% { transform: translateY(3px); } }
@keyframes hat-lands-1 { 0% { transform: translateY(-44px) rotate(-16deg); } 60% { transform: translateY(3px); } }
.fittings { grid-column: 1 / -1; position: relative; z-index: 1; display: grid; gap: 10px; margin-top: -36px; padding-top: 48px; background: var(--glass); }
.fitting { display: grid; grid-template-columns: repeat(9, minmax(0, 96px)); justify-content: space-between; gap: 10px; padding: 18px 24px; border-radius: 40px; background: #4289c9; }

/* Rides, and the water they are in */
.vessel { display: block; width: 100%; height: auto; overflow: visible; }
.sea { position: relative; }
.sea > * { position: relative; }
.sea > .crest { --high: 16px; position: absolute; inset: calc(var(--high) * -1) 0 0; background: var(--ink); opacity: .17; pointer-events: none; -webkit-mask: var(--wave) 0 0 / 100% var(--high) no-repeat, linear-gradient(#000 0 0) 0 calc(var(--high) - 1px) / 100% 100% no-repeat; mask: var(--wave) 0 0 / 100% var(--high) no-repeat, linear-gradient(#000 0 0) 0 calc(var(--high) - 1px) / 100% 100% no-repeat; --wave: url("data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 400 20' preserveAspectRatio='none'%3E%3Cpath d='M0 10C25 0 42 0 67 10S108 20 133 10 175 0 200 10 242 20 267 10 308 0 333 10 375 20 400 10V20H0z'/%3E%3C/svg%3E"); }
.sea .shoal { margin-top: 0; }
.launching { animation: launch .7s var(--out); }
.tank-ride { width: min(100%, 330px); margin: -4px auto -34px; }
.tank .sea { flex: 1; margin: 0 -24px -22px; padding: 26px 24px 24px; display: grid; gap: 12px; align-content: start; }
.ride-name { text-align: center; text-wrap: balance; line-height: 1.2; }
.ride-name strong { font-weight: 800; }
.dare { margin-top: 14px; font-weight: 600; }
.crew { display: flex; flex-wrap: wrap; justify-content: center; align-items: start; gap: 8px; }
.sailor { min-width: 76px; min-height: 44px; display: grid; align-content: start; justify-items: center; gap: 3px; line-height: 1.1; max-width: 100%; animation: arrive .7s var(--out); }
button.sailor { font-size: inherit; }
.sailor-name { display: inline-flex; align-items: center; gap: 6px; font-weight: 700; font-size: 17px; overflow-wrap: anywhere; }
.aboard { display: grid; place-items: center; flex: none; width: 22px; height: 22px; border-radius: 50%; background: var(--ink); color: var(--white); font-size: 11px; }
.sailor-rank { max-width: 120px; font-weight: 600; font-size: 16px; text-align: center; text-wrap: balance; }
.honours { display: grid; justify-items: center; gap: 2px; }
.commands { display: grid; gap: 14px; }
.commands:empty { display: none; }
.captain { display: grid; gap: 14px; }
.captain-words { display: grid; gap: 4px; }
.commands .captain-words h1 { font-size: 24px; }
.captain-ride { overflow: hidden; background: var(--team); border-radius: 88px 60px 96px 66px / 70px 84px 62px 88px; padding-top: 10px; }
.captain-ride .vessel { width: min(82%, 320px); margin: 0 auto -30px; }
.captain.busy .captain-ride .vessel { width: min(64%, 240px); margin-bottom: -24px; }
.captain-ride .sea { padding: 26px 24px 20px; text-align: center; }
.captain-ride .sea h2 { font-size: 24px; font-weight: 800; }
.captain-ride .sea p { font-weight: 600; }
.rides { display: grid; grid-template-columns: repeat(6, minmax(0, 84px)); justify-content: space-between; gap: 8px; }
.rides .choice, .colors .choice { display: grid; place-items: center; padding: 5px; }
.captain-name { padding: 14px 40px 0; text-align: center; font-weight: 800; font-size: 28px; line-height: 1.05; letter-spacing: -.01em; overflow-wrap: anywhere; }
.pick { display: grid; gap: 8px; }
.colors { display: grid; grid-template-columns: repeat(6, minmax(0, 72px)); justify-content: space-between; gap: 8px; }
.colors .choice, .colors .choice.chosen { background: var(--team); }
.colors .choice:disabled { opacity: 1; }
.taken { font-weight: 700; font-size: 16px; }
.commands .pick.labelled { grid-template-columns: 52px minmax(0, 1fr); align-items: center; }
.commands .pick.labelled > * { grid-column: 2; }
.commands .pick.labelled > h2 { grid-column: 1; font-size: 18px; }
.commands .rides { grid-template-columns: repeat(6, minmax(0, 60px)); }
.commands .colors { grid-template-columns: repeat(6, minmax(0, 60px)); gap: 6px; }
.commands .rides, .commands .colors { justify-content: start; }
.commands .rides .choice { padding: 3px; }
@media (max-width: 479px) { .commands .rides { grid-template-columns: repeat(3, minmax(0, 60px)); } }
.commands .chips .chip { padding: 5px 14px; }
.name-form { position: relative; }
.name-form input { padding-right: 64px; }
.name-form .round { position: absolute; right: 5px; top: 5px; background: var(--ink); color: var(--white); }

/* Lobby */
.lobby { min-height: 100dvh; display: grid; gap: 30px; align-content: start; padding: calc(var(--safe-t) + 52px) var(--safe-r) calc(var(--safe-b) + 12px) var(--safe-l); }
.lobby-me, .lobby-room { display: grid; gap: 18px; align-content: start; min-width: 0; }
.words { display: grid; gap: 16px; }
.words-bowl { width: 150px; margin: -40px auto -6px; }
.words-head { display: grid; gap: 6px; }
.words-fields { display: grid; gap: 10px; }
.words-go { display: grid; gap: 10px; text-align: center; }
.nudge { justify-self: start; background: var(--ink); color: var(--white); font-weight: 700; padding: 10px 20px; border-radius: 999px; }
.phone-away { display: grid; gap: 10px; }
.away-bowl { width: min(250px, 64vw); margin: -34px auto 6px; }
.start { width: 100%; }
.hint { color: var(--soft); }
.done { display: grid; gap: 8px; }
.done-row { display: flex; align-items: center; justify-content: space-between; gap: 12px; font-weight: 600; }
.lobby-me > .quiet { justify-self: start; padding-inline: 0; text-align: left; }
.invite { display: flex; align-items: center; gap: 20px; }
.qr { flex: none; width: 136px; padding: 13px; border-radius: 26px; background: var(--white); }
.qr svg { display: block; width: 100%; height: auto; }
.invite-words { display: grid; gap: 4px; justify-items: start; min-width: 0; }
.room-code { font-weight: 800; font-size: 44px; line-height: 1; letter-spacing: .04em; }
.link { color: var(--soft); overflow-wrap: anywhere; font-size: 16px; }
.invite .secondary { min-height: 48px; padding-inline: 20px; font-size: 18px; margin-top: 6px; }
.status { font-size: 28px; font-weight: 800; letter-spacing: -.01em; line-height: 1.08; text-wrap: balance; }
.tanks { display: grid; gap: 12px; }
.tank { display: flex; flex-direction: column; overflow: hidden; background: var(--team); padding: 20px 24px 22px; border-radius: 64px 44px 72px 48px / 48px 60px 44px 64px; min-height: 150px; }
.tank:nth-child(even) { border-radius: 44px 70px 48px 66px / 60px 46px 66px 46px; }
.tank-head { display: flex; align-items: center; gap: 2px; min-height: 44px; margin: -8px 0 -4px; }
.tank-head h2 { overflow-wrap: anywhere; min-width: 0; }
.rename { display: grid; place-items: center; width: 44px; height: 44px; border-radius: 50%; flex: none; }
.tank-rename { display: flex; align-items: center; gap: 8px; margin: -8px 0 4px; }
.tank-rename input { min-height: 48px; padding: 4px 18px; }
button.swimmer { font-size: inherit; line-height: inherit; }
.swimmer-title { font-weight: 600; font-size: 16px; line-height: 1.1; text-align: center; }
.swimmer-medal { position: absolute; z-index: 2; left: -12px; top: -10px; width: 36px; transform: rotate(-12deg); }
.tally-medal { width: 34px; flex: none; }
.swimmer-wins { font-weight: 600; font-size: 16px; line-height: 1.1; }
.shoal { display: flex; flex-wrap: wrap; gap: 12px 10px; margin-top: 12px; }
.swimmer { width: 84px; display: grid; align-content: start; justify-items: center; gap: 4px; animation: arrive .7s var(--out); }
.swimmer-bubble { position: relative; width: 72px; height: 72px; padding: 3px; border-radius: 50%; background: #effcfd; }
.swimmer-bubble::after { content: ""; position: absolute; left: 12px; top: 11px; width: 13px; height: 9px; border-radius: 50%; background: var(--white); transform: rotate(-38deg); }
.swimmer-bubble .creature { position: relative; z-index: 1; }
.swimmer .tick { z-index: 2; }
.swimmer.writing .swimmer-bubble { background: transparent; box-shadow: inset 0 0 0 3px #effcfd; }
.swimmer.writing .creature { opacity: .55; }
.swimmer-name { font-weight: 700; font-size: 16px; line-height: 1.1; max-width: 100%; text-align: center; overflow-wrap: anywhere; }
.tick { position: absolute; right: -4px; bottom: -2px; width: 27px; height: 27px; display: grid; place-items: center; border-radius: 50%; background: var(--ink); color: var(--white); font-size: 13px; }
.setup { display: flex; flex-wrap: wrap; align-items: center; gap: 12px; }
.setup > .primary, .setup > .secondary { flex: 1 1 190px; }
.stepper { flex: 1 1 170px; display: flex; align-items: center; justify-content: space-between; gap: 8px; padding: 5px; min-height: 58px; border-radius: 999px; background: #eafafb; }
.stepper-words { display: flex; align-items: baseline; justify-content: center; gap: 7px; font-weight: 600; font-size: 16px; line-height: 1.05; text-align: center; }
.stepper-value { font-weight: 800; font-size: 25px; font-variant-numeric: tabular-nums; }
.toggle { flex: 1 1 100%; display: flex; align-items: center; justify-content: space-between; gap: 14px; min-height: 58px; padding: 5px 9px 5px 24px; border-radius: 999px; background: #eafafb; font-weight: 600; text-align: left; line-height: 1.1; }
.knob { flex: none; width: 68px; height: 40px; padding: 4px; border-radius: 999px; background: #718d9f; transition: background-color .2s; }
.knob::before { content: ""; display: block; width: 32px; height: 32px; border-radius: 50%; background: var(--white); transition: transform .3s var(--out); }
.toggle[aria-checked="true"] .knob { background: var(--ink); }
.toggle[aria-checked="true"] .knob::before { transform: translateX(28px); }
.confirm { flex: 1 1 100%; display: flex; flex-wrap: wrap; align-items: center; gap: 8px 12px; font-weight: 600; }
.confirm p { flex: 1 1 200px; }

/* The big display, mid-turn */
.display { height: 100dvh; min-height: 300px; position: relative; isolation: isolate; overflow: hidden; background: var(--glass); display: grid; grid-template-rows: auto minmax(0, 1fr); padding: calc(var(--safe-t) + 44px) var(--safe-r) 0 var(--safe-l); }
.seconds { font-weight: 900; line-height: .8; letter-spacing: -.04em; font-variant-numeric: tabular-nums; }
.display .seconds { font-size: min(52cqi, 34dvh); }
.display-numbers { display: grid; gap: 22px; justify-items: center; align-content: center; }
.display-words { display: flex; align-items: flex-start; gap: 44px; font-weight: 700; font-size: 24px; line-height: 1; }
.display-tally { display: grid; justify-items: center; gap: 8px; }
.display-paused { position: absolute; z-index: 2; top: var(--safe-t); left: var(--safe-l); background: var(--white); font-weight: 800; font-size: 24px; line-height: 1; padding: 9px 20px 11px; border-radius: 999px; }
.display-count { font-weight: 900; font-size: 64px; line-height: .85; font-variant-numeric: tabular-nums; }
.display-bowl { min-height: 0; display: flex; justify-content: center; align-items: flex-start; padding-top: 24px; }
.display-bowl .bowl { height: 112%; width: auto; max-width: 118%; }
.second { display: block; }
.hurry .second { animation: hurry 1s var(--out); }

/* A phone with nothing to do, while a shared screen has the game */
.lights-out { min-height: 100dvh; display: grid; align-content: center; justify-items: center; gap: 14px; text-align: center; padding: calc(var(--safe-t) + 60px) var(--safe-r) calc(var(--safe-b) + 24px) var(--safe-l); background: var(--ink); color: var(--white); }
.lights-out-creature { width: min(150px, 34dvh); padding: 14px; border-radius: 50%; background: #1d3a5f; }
.lights-out .creature * { animation: none; }
.lights-out h1 { overflow-wrap: anywhere; }
.lights-out .lead { max-width: 20em; text-wrap: balance; color: var(--glass); }
.lights-out .quiet { margin-top: 18px; color: var(--glass); }
.lights-out :focus-visible { outline-color: var(--white); }
.lights-out ~ .corners .corner { background: #1d3a5f; }

/* The bowl */
.bowl { display: block; width: 100%; height: auto; overflow: visible; }
.water, .placed, .float { transition: transform .35s linear; }
.wave { animation: drift 5s linear infinite; }
.wave.slow { animation-duration: 8s; animation-direction: reverse; }
.bob { animation: bob 3.4s ease-in-out infinite; }
.bubble { transition: transform .45s var(--out), opacity .3s; animation: none; }
.bubble.popped { transform: scale(2); opacity: 0; }

.titles-shelf { position: relative; z-index: 1; display: grid; gap: 22px; grid-column: 1 / -1; padding-top: 12px; background: var(--glass); }
.titles-shelf h2 { font-size: 30px; font-weight: 800; letter-spacing: -.01em; }
.titles-list { display: grid; grid-template-columns: repeat(auto-fill, minmax(104px, 1fr)); gap: 26px 12px; }
.title-sample { display: grid; justify-items: center; align-content: start; gap: 8px; font-weight: 700; font-size: 17px; line-height: 1.1; text-align: center; }
.title-sample .medal { width: 84px; }

/* Between turns */
.between { min-height: 100dvh; display: grid; align-content: start; }
.up-next { background: var(--team); padding: calc(var(--safe-t) + 52px) var(--safe-r) 34px var(--safe-l); display: grid; gap: 12px; align-content: center; justify-items: start; border-radius: 0 0 90px 54px / 0 0 54px 70px; }
.up-next h1 { font-size: 46px; letter-spacing: -.03em; }
.up-round { display: grid; gap: 3px; }
.up-creature { width: 132px; margin-left: -6px; }
.up-team { font-size: 20px; font-weight: 600; }
.turns { grid-template-columns: minmax(0, 1fr); }
.turns .race { grid-template-columns: minmax(0, 1fr); }
.turns .up-round h2 { font-size: 26px; font-weight: 800; letter-spacing: -.01em; }
.turns .up-round p { font-size: 21px; font-weight: 600; line-height: 1.2; }
.up-next .up-name { overflow-wrap: anywhere; line-height: 1; }
.up-next .name-medium { font-size: 40px; }
.up-next .name-long { font-size: 30px; }

/* Everybody on the team that's up. Whoever goes next is out in front. */
.roster-holder { display: grid; gap: 8px; justify-items: start; }
.roster { display: flex; align-items: flex-end; gap: 14px; }
.mates { display: flex; flex-wrap: wrap; gap: 10px 12px; min-width: 0; }
.mate { display: grid; justify-items: center; gap: 4px; line-height: 1.1; }
.mate-bubble { display: block; width: 64px; padding: 3px; border-radius: 50%; background: #effcfd; }
.mate-bubble .bob { display: block; }
.mate:not(.up) .bob, .mate:not(.up) .creature * { animation: none; }
.mate.up { flex: none; animation: arrive .6s var(--out); }
.mate.up .mate-bubble { width: 132px; padding: 0; background: none; }
.mate.up .mate-name { display: none; }
.mate-name { max-width: 104px; font-weight: 700; font-size: 16px; overflow-wrap: anywhere; }
.roster-hint { font-size: 16px; font-weight: 600; }

/* Starting a turn */
.up-next .go { width: 100%; min-height: 96px; flex-direction: column; gap: 4px; font-size: 32px; font-weight: 800; letter-spacing: -.01em; }
.go .under { font-size: 18px; letter-spacing: 0; }
.start-where { display: grid; justify-items: start; font-size: 24px; font-weight: 700; line-height: 1.15; overflow-wrap: anywhere; }
.start-where .quiet { padding-inline: 0; }
.up-next .primary, .up-next .secondary { margin-top: 8px; }
.between-side { display: grid; gap: 26px; align-content: center; padding: 28px var(--safe-r) calc(var(--safe-b) + 12px) var(--safe-l); }
.standing { display: grid; gap: 12px; }
.headline { overflow-wrap: anywhere; font-size: 28px; font-weight: 800; letter-spacing: -.01em; text-wrap: balance; }
/* What just happened, for the whole room. The screen fills with the color of
   whoever is in front, and one point is always far enough to see. */
.recap { position: relative; height: 100dvh; overflow: hidden; display: grid; }
.recap #skip-recap { position: absolute; z-index: 5; right: var(--safe-r); bottom: calc(var(--safe-b) - 4px); }
.recap-race { position: relative; min-width: 0; min-height: 0; background: var(--team); display: grid; grid-template-rows: auto minmax(0, 1fr); gap: min(2.6dvh, 22px); padding: calc(var(--safe-t) + 58px) var(--safe-r) calc(var(--safe-b) + 44px) var(--safe-l); }
.flood { position: absolute; inset: -14% -10% 0; border-radius: 50% 50% 0 0 / 12% 12% 0 0; background: var(--team); animation: flood 1.1s cubic-bezier(.3, .1, .2, 1) backwards; }
.recap-news { position: relative; display: grid; align-content: end; gap: 2px; min-height: 5.6em; font-size: 20px; }
.recap-news h1 { font-size: 40px; line-height: 1; letter-spacing: -.03em; overflow-wrap: anywhere; text-wrap: balance; }
.recap-news p { min-height: 1.2em; font-size: 24px; font-weight: 700; line-height: 1.2; overflow-wrap: anywhere; }
.recap-lanes { position: relative; min-height: 0; display: grid; grid-auto-rows: minmax(0, 1fr); gap: min(1.8dvh, 14px); }
.recap-lane { --start: 12px; --total: 76px; --tall: min(100cqh - 46px, 21cqw); --long: calc(var(--tall) * 1.2316); --room: calc(100cqw - var(--start) - var(--total) - var(--long)); position: relative; container-type: size; overflow: hidden; background: var(--team); border-radius: 48px 36px 52px 34px / 42px 50px 36px 52px; box-shadow: 0 0 0 5px var(--white); }
.recap-lane h2 { position: absolute; left: 26px; top: 10px; font-size: 24px; font-weight: 800; }
.recap-boat { position: absolute; left: var(--start); bottom: 6px; height: var(--tall); width: var(--long); transform: translateX(calc(var(--at) * var(--room))); transition: transform .5s cubic-bezier(.3, 1.5, .5, 1); }
.recap-boat .vessel { height: 100%; }
.push { height: 100%; transform-origin: 40% 90%; }
.push-0 { animation: push-0 .5s var(--out); }
.push-1 { animation: push-1 .5s var(--out); }
.spray { position: absolute; left: 6%; bottom: 8%; width: 0; height: 0; animation: none; }
.spray span { position: absolute; width: .5em; height: .5em; border-radius: 50%; background: var(--white); opacity: 0; font-size: max(16px, 7cqh); }
.spray.push-0 span { animation: spray-0 .55s ease-out; }
.spray.push-1 span { animation: spray-1 .55s ease-out; }
.spray span:nth-child(1) { --x: -2.6em; --y: -1.6em; }
.spray span:nth-child(2) { --x: -1.5em; --y: -2.7em; width: .7em; height: .7em; }
.spray span:nth-child(3) { --x: -3.4em; --y: -.6em; width: .36em; height: .36em; }
.buoy { position: absolute; bottom: calc(20% - 7px); left: calc(var(--start) + var(--long) + var(--at) * var(--room) - 5px); width: 10px; height: 10px; border-radius: 50%; background: var(--white); border: 2.5px solid var(--ink); }
.recap-sea { position: absolute; inset: auto 0 0 0; height: 18%; }
.recap-total { position: absolute; right: 22px; top: 50%; translate: 0 -50%; font-size: min(62cqh, 64px); font-weight: 800; line-height: 1; letter-spacing: -.04em; font-variant-numeric: tabular-nums; }
.recap-total .landed { animation-delay: 0s; }
.in-front .push { animation: party 1s ease-in-out infinite; }
.in-front .spray { animation: none; }
.rocked .push { animation: rocked 1.5s .25s ease-in-out; }

/* The next person's entrance */
.walk-up { min-width: 0; min-height: 0; background: var(--team); display: grid; align-content: safe center; padding: calc(var(--safe-t) + 58px) var(--safe-r) calc(var(--safe-b) + 44px) var(--safe-l); overflow: hidden; }
.walk-up-body { display: grid; gap: 22px; justify-items: start; }
.walk-up-creature { width: min(64cqi, 40dvh); animation: walk-up .9s .15s var(--out) backwards; }
.walk-up-words { display: grid; gap: 8px; min-width: 0; }
.walk-up-team { font-size: 24px; font-weight: 700; }
.walk-up h1 { font-size: 60px; line-height: .95; letter-spacing: -.04em; overflow-wrap: anywhere; animation: name-lands .5s .5s var(--out) backwards; }
.walk-up h1.name-medium { font-size: 46px; }
.walk-up h1.name-long { font-size: 34px; }
.walk-up-fact { font-size: 27px; font-weight: 700; line-height: 1.15; text-wrap: balance; overflow-wrap: anywhere; animation: says .5s 1.3s var(--out) backwards; }
.walk-up-stakes { font-size: 21px; font-weight: 600; overflow-wrap: anywhere; animation: says .5s 2.1s var(--out) backwards; }

/* The race. Each lane is a container, so a boat can be as tall as its lane and
   go as far along it as there is room. */
.race { display: grid; gap: 10px; }
.lane { --deep: 0px; --top: 34px; --tall: calc(100cqh - var(--top) - var(--deep) - 4px); --long: calc(var(--tall) * 1.2316); --start: 14px; --total: 104px; --room: calc(100cqw - var(--start) - var(--total) - var(--long)); position: relative; height: 146px; container-type: size; overflow: hidden; background: var(--team); border-radius: 44px 34px 48px 32px / 38px 46px 34px 48px; }
.many .lane { height: 116px; }
/* At the end the water is deep enough to write each round's points in. */
.told .lane, .told.many .lane { --deep: 36px; --top: 34px; --total: 128px; height: 172px; }
.told.many .lane { height: 146px; }
.lane-boat { position: absolute; left: var(--start); bottom: calc(var(--deep) + 4px); height: var(--tall); width: var(--long); transform: translateX(calc(var(--at) * var(--room))); animation: sail 1.5s .35s cubic-bezier(.4, 0, .15, 1) backwards; transition: transform .7s var(--out); }
.lane-boat .vessel { height: 100%; }
.counting-up .lane-boat { animation: none; transition: transform .25s linear; }
.lane-finish { position: absolute; top: calc(var(--top) - 2px); bottom: var(--deep); width: 18px; left: calc(var(--start) + var(--long) + var(--finish) * var(--room) - 9px); background: radial-gradient(circle, var(--white) 0 4.5px, var(--ink) 5.5px 8px, transparent 9px) 0 0 / 18px 30px no-repeat round; }
.lane .sea { position: absolute; left: 0; right: 0; bottom: 0; height: calc(18% + var(--deep) * .6); }
.lane .crest { --high: 10px; }
.lane-name { position: absolute; left: 24px; top: 9px; right: var(--total); }
.lane-name h2 { font-size: 24px; }
.lane-rounds { position: absolute; left: 24px; right: 16px; bottom: 9px; font-weight: 600; font-size: 16px; line-height: 1.2; display: flex; flex-wrap: wrap; column-gap: 9px; white-space: nowrap; letter-spacing: -.01em; }
.lane .total { position: absolute; right: 26px; top: calc(50% - var(--deep) / 2); translate: 0 -50%; }
.score-title { display: flex; flex-wrap: wrap; align-items: center; gap: 4px 10px; }
.score-title h2 { overflow-wrap: anywhere; min-width: 0; }
.gained { flex: none; background: var(--white); font-weight: 800; font-size: 20px; line-height: 1; padding: 5px 11px; border-radius: 999px; font-variant-numeric: tabular-nums; animation: gained .5s .15s var(--out) backwards; }
.landed { display: inline-block; animation: landed .6s .4s var(--out); }
.unread { visibility: hidden; }
.story { display: grid; gap: 10px; }
.story ul { margin: 0; padding: 0; list-style: none; display: grid; gap: 2px; font-size: 21px; font-weight: 700; line-height: 1.2; overflow-wrap: anywhere; }
.graph { display: block; width: 100%; height: auto; overflow: visible; }
.graph-edge, .graph-line { fill: none; stroke-linejoin: round; stroke-linecap: round; stroke-dasharray: 1; }
.graph-edge { stroke: var(--ink); stroke-width: 12; }
.graph-line { stroke: var(--team); stroke-width: 6; }
.graph path { animation: draw 2.4s var(--out); }
.graph-end circle { fill: var(--team); stroke: var(--ink); stroke-width: 3; }
.graph-end text { fill: var(--ink); font-size: 20px; font-weight: 800; }
.graph-round { stroke: #0b254533; stroke-width: 2; }
.graph-label { fill: var(--soft); font-size: 18px; font-weight: 600; }
@keyframes draw { from { stroke-dashoffset: 1; } }
.round-points { white-space: nowrap; min-width: 4.6em; }
.total { min-width: 1.15em; text-align: right; font-weight: 900; font-size: 76px; line-height: .95; letter-spacing: -.03em; font-variant-numeric: tabular-nums; }
.last-turn { display: flex; flex-wrap: wrap; align-items: center; gap: 12px 10px; }
.last-news { flex: 1 1 100%; display: flex; align-items: center; gap: 14px; }
.last-news p { font-weight: 600; font-size: 20px; line-height: 1.2; }
.last-medal { width: 60px; flex: none; animation: arrive .7s .5s var(--out) backwards; }
.fix-words summary { list-style: none; cursor: pointer; }
.fix-words summary::-webkit-details-marker { display: none; }
.fix-words p { margin: 12px 0 8px; font-size: 16px; }
.caught-list { display: flex; flex-wrap: wrap; gap: 8px; }
.caught { display: inline-flex; align-items: center; gap: 8px; min-height: 44px; padding: 6px 16px; border-radius: 999px; background: #eafafb; font-weight: 600; }
.caught .icon { width: 16px; height: 16px; }
.over-bowl { width: min(320px, 74vw); justify-self: center; }
.winner { overflow-wrap: anywhere; animation: arrive .7s var(--out); }
.crown-news { display: flex; align-items: center; gap: 12px; font-size: 22px; font-weight: 700; line-height: 1.2; overflow-wrap: anywhere; }
.loses-crown { width: 64px; flex: none; }
.crowning .creature .crown, .crowning .placed .crown { animation: crown-lands .8s 1.3s var(--out) backwards; }
.crowning .loses-crown .creature .crown { animation: crown-leaves 1.3s cubic-bezier(.5, 0, .8, .5) forwards; }
@keyframes crown-lands { 0% { transform: translateY(-90px) rotate(-14deg); opacity: 0; } 25% { opacity: 1; } 60% { transform: translateY(5px); } 100% { transform: none; } }
@keyframes crown-leaves { 0%, 35% { transform: none; opacity: 1; } 45% { transform: translateY(4px) rotate(-6deg); } 80% { opacity: 1; } 100% { transform: translateY(-80px) rotate(20deg); opacity: 0; } }
.party .bob { animation: party 1.1s cubic-bezier(.3, 0, .4, 1) infinite; animation-delay: calc(var(--from) * -1.1s); }
.awards { display: grid; gap: 14px; }
.award { display: flex; align-items: center; gap: 14px; }
.award-medal { position: relative; width: 64px; flex: none; margin-right: 6px; }
.award-creature { position: absolute; right: -12px; bottom: -6px; width: 38px; height: 38px; padding: 2px; border-radius: 50%; background: #effcfd; }
.medal { display: block; width: 100%; height: auto; }
.title-reveal { transition: background-color .45s var(--out); }
.title-stage { width: 100%; }
.title-card { display: grid; gap: 14px; animation: arrive .7s var(--out); }
.title-medal { width: min(180px, 26dvh); }
.title-holder { display: flex; align-items: center; gap: 14px; min-height: 124px; width: 100%; }
.title-holder > div:last-child { min-width: 0; }
.title-creature { width: 112px; flex: none; animation: arrive .7s var(--out); }
.title-name { font-size: 34px; font-weight: 800; letter-spacing: -.02em; line-height: 1.02; overflow-wrap: anywhere; }
.title-deed { font-size: 20px; font-weight: 600; line-height: 1.2; margin-top: 6px; overflow-wrap: anywhere; }
.title-name.long { font-size: 24px; }
.title-wait { font-size: 28px; font-weight: 700; }
.title-reveal .quiet { padding-inline: 4px; }
.award h3 { margin: 0; font-size: 21px; font-weight: 800; line-height: 1.1; }
.award p { line-height: 1.2; overflow-wrap: anywhere; }
.wins { display: grid; gap: 8px; }
.wins-list { display: flex; flex-wrap: wrap; gap: 8px; }
.win { display: inline-flex; align-items: center; gap: 8px; min-height: 44px; padding: 3px 16px 3px 8px; border-radius: 999px; background: #eafafb; font-weight: 600; }
.win .creature { width: 38px; }
.win .creature * { animation: none; }
.win-count { font-weight: 900; font-size: 22px; font-variant-numeric: tabular-nums; }

/* Giving clues */
.dare { display: grid; gap: 10px; background: var(--team); padding: 12px 18px 16px; border-radius: 44px 34px 48px 32px / 38px 46px 34px 48px; overflow-wrap: anywhere; }
.dare h2 { font-size: 22px; font-weight: 800; padding-left: 6px; }
.dare-top { display: flex; flex-wrap: wrap; align-items: center; justify-content: space-between; gap: 6px 12px; min-height: 44px; }
.dare-prices { display: flex; align-items: center; gap: 6px; font-weight: 700; }
.dare-price { width: 44px; height: 44px; border-radius: 50%; background: #ffffff8c; border: 3px solid transparent; font-weight: 800; font-size: 20px; }
.dare-price.chosen, .dare-card.chosen { background: var(--white); border-color: var(--ink); }
.dare-cards { display: grid; grid-template-columns: repeat(3, minmax(0, 1fr)); gap: 8px; }
.dare-card { min-height: 68px; padding: 6px 4px; border-radius: 26px; background: #ffffff8c; border: 3px solid transparent; font-weight: 700; font-size: 17px; line-height: 1.12; text-wrap: balance; }
.dare-text { font-size: 28px; font-weight: 800; line-height: 1.08; letter-spacing: -.01em; padding-left: 6px; text-wrap: balance; }
.dare-rule { font-weight: 600; padding-left: 6px; }
.verdict-question { display: flex; flex-wrap: wrap; align-items: baseline; gap: 2px 12px; padding-left: 6px; }
.verdict-question h2 { padding: 0; }
.verdict-question p { font-weight: 600; font-size: 20px; line-height: 1.15; }
.verdict-answers { display: grid; grid-template-columns: 1fr 1fr; gap: 8px; }
.up-next .verdict-answers button, .verdict-answers button { min-height: 58px; margin: 0; padding: 8px 14px; line-height: 1.05; min-width: 0; overflow-wrap: anywhere; }
#last-dare .verdict { width: 100%; padding: 24px 24px 26px; gap: 16px; }
#last-dare .verdict-answers button { min-height: 96px; border-radius: 48px; font-size: 24px; font-weight: 800; }
.dare-in-play { display: flex; align-items: center; justify-content: center; gap: 12px; text-wrap: balance; justify-self: center; max-width: 100%; background: var(--white); padding: 8px 20px 10px; border-radius: 28px; font-weight: 800; font-size: 22px; line-height: 1.1; }
.dare-worth { flex: none; white-space: nowrap; font-weight: 600; font-size: 17px; }
.ready-dare { width: 100%; display: grid; gap: 10px; }

.ready { min-height: 100dvh; background: var(--team); display: grid; grid-template-rows: auto 1fr auto; gap: 24px; padding: calc(var(--safe-t) + 52px) var(--safe-r) calc(var(--safe-b) + 6px) var(--safe-l); }
.ready h1 { font-size: 46px; letter-spacing: -.03em; }
.ready-words, .ready-who { display: grid; gap: 8px; align-content: start; }
.ready-words h2 { font-size: 30px; font-weight: 800; letter-spacing: -.01em; }
.ready-go { display: grid; justify-items: center; gap: 6px; }
.ready-creature { width: min(38vw, 22dvh); justify-self: center; margin-top: 14px; }
.ready .ready-name { font-size: 40px; overflow-wrap: anywhere; }
.giant { width: 100%; min-height: 128px; flex-direction: column; gap: 6px; font-size: 30px; font-weight: 800; border-radius: 64px; text-wrap: balance; }
.under { font-size: 19px; font-weight: 600; }
.chips { display: flex; flex-wrap: wrap; gap: 8px; }
.chip { display: inline-flex; align-items: center; gap: 8px; min-height: 48px; padding: 5px 18px; border-radius: 999px; font-weight: 700; line-height: 1.15; max-width: 100%; overflow-wrap: anywhere; background: #ffffff8c; border: 3px solid transparent; }
.chip .creature { width: 40px; margin-left: -8px; }
.up-team { overflow-wrap: anywhere; }
.chip.chosen { background: var(--white); border-color: var(--ink); }
.host .chip { background: var(--team); }

.clue { height: 100dvh; min-height: 420px; position: relative; isolation: isolate; overflow: hidden; background: var(--glass); display: grid; grid-template-rows: auto minmax(0, 1fr) auto auto; gap: 14px; padding: var(--safe-t) var(--safe-r) calc(var(--safe-b) + 6px) var(--safe-l); }
.drain { position: absolute; z-index: -1; inset: 0; background: var(--team); transition: transform .35s linear; }
.drain::before { content: ""; position: absolute; left: -10%; right: -10%; top: -16px; height: 34px; background: var(--team); border-radius: 50% 50% 0 0 / 100% 70% 0 0; }
.clue-top { display: flex; align-items: flex-end; gap: 22px; padding-top: 40px; }
.clue .seconds { font-size: 124px; min-width: 1.15em; }
.clue-count { display: grid; gap: 4px; font-weight: 700; font-size: 19px; line-height: 1; }
.clue .display-count { font-size: 46px; }
.clue-middle { display: grid; place-items: center; min-height: 0; }
.word-holder { width: 100%; display: grid; }
.word { background: var(--white); min-height: 210px; padding: 24px 26px; display: grid; place-items: center; text-align: center; border-radius: 120px 96px 128px 104px / 100px 124px 96px 116px; font-weight: 800; line-height: 1; letter-spacing: -.02em; overflow-wrap: anywhere; text-wrap: balance; animation: surface .42s var(--out); }
.word.short { font-size: 62px; }
.word.medium { font-size: 46px; }
.word.long { font-size: 33px; line-height: 1.08; }
.word.endless { font-size: max(15px, min(4.4cqi, 25px)); overflow-wrap: anywhere; }
.times-up { font-size: 64px; }
.clue-paused { display: grid; justify-items: center; gap: 20px; }
.clue-paused h1 { font-size: 60px; }
.clue-small { display: flex; justify-content: center; gap: 10px; min-height: 44px; }
.clue-buttons { display: grid; grid-template-columns: 2fr 3fr; gap: 12px; min-height: 132px; }
.clue-buttons button { min-height: 132px; border-radius: 60px; font-size: 26px; font-weight: 800; flex-direction: column; padding: 8px; }
.clue-buttons .got-it { font-size: 34px; }
.clue .secondary:disabled { opacity: 1; background: #ffffff8c; }

/* Host controls */
.host { position: fixed; z-index: 10; inset: auto 0 0 0; max-height: 66dvh; overflow-y: auto; overscroll-behavior: contain; background: #eafafb; border-radius: 40px 40px 0 0; padding: 14px var(--safe-r) calc(var(--safe-b) + 6px) var(--safe-l); box-shadow: 0 -10px 34px #0b254530; animation: rise .45s var(--out); scrollbar-color: var(--soft) transparent; }
.host-top { display: flex; align-items: center; justify-content: space-between; gap: 10px; min-height: 52px; }
.tabs { display: flex; flex: 1; background: var(--glass); border-radius: 999px; padding: 4px; }
.tab { flex: 1; min-height: 44px; border-radius: 999px; font-weight: 700; }
.tab.chosen { background: var(--ink); color: var(--white); }
.host-body { display: grid; grid-template-columns: minmax(0, 1fr); gap: 20px; padding-top: 14px; }
.host-group { display: grid; grid-template-columns: minmax(0, 1fr); gap: 10px; }
.host .stepper { background: var(--glass); }
.host .secondary, .host .primary { min-height: 52px; font-size: 18px; padding-inline: 18px; }
.host-pair { display: flex; gap: 10px; }
.host-pair > button { flex: 1; }
.points { display: grid; grid-template-columns: minmax(0, 1fr) auto 2.2em auto; align-items: center; gap: 8px; background: var(--team); border-radius: 999px; padding: 5px 5px 5px 20px; font-weight: 700; line-height: 1.1; overflow-wrap: anywhere; }
.points-total { text-align: center; font-weight: 900; font-size: 25px; font-variant-numeric: tabular-nums; }
.people { display: grid; gap: 6px; }
.person-row { width: 100%; display: flex; align-items: center; gap: 12px; min-height: 56px; text-align: left; font-weight: 700; }
.person-creature { width: 48px; height: 48px; padding: 2px; border-radius: 50%; background: var(--team); flex: none; }
.person-name { flex: 1; min-width: 0; overflow-wrap: anywhere; }
.person-note { font-weight: 500; font-size: 16px; color: var(--soft); }
.person-actions { display: grid; gap: 10px; padding: 4px 0 14px; }

/* Side by side once there is room: the Duo open, a tablet, a laptop */
@container stage (min-width: 600px) {
  .display { grid-template: 1fr / 10fr 11fr; padding-top: var(--safe-t); gap: 12px; }
  .display .seconds { font-size: min(37cqi, 64dvh); }
  .display-numbers { padding-bottom: var(--safe-b); gap: min(6dvh, 40px); }
  .display-words { font-size: min(3.6cqi, 5dvh); gap: 6cqi; }
  .display-count { font-size: min(14cqi, 20dvh); }
  .display-bowl { padding: 0; align-items: flex-end; justify-content: flex-end; }
  .display-bowl .bowl { flex: none; width: min(118%, 108dvh); height: auto; max-width: none; margin: 0 -4cqi -4cqi 0; }

  .join { max-width: 940px; grid-template-columns: minmax(280px, 5fr) 6fr; grid-template-rows: auto auto; column-gap: 44px; padding-top: calc(var(--safe-t) + 40px); align-content: center; }
  .join-tank { height: 220px; }
  .join-creature { width: 172px; }
  .join-pick { grid-row: 1 / span 2; grid-column: 2; align-content: center; }
  .choices { grid-template-columns: repeat(4, 1fr); gap: 10px; }
  .join-go { position: static; padding: 0; align-self: start; }

  .lobby { grid-template-columns: minmax(290px, 4fr) 7fr; gap: 40px; padding-top: calc(var(--safe-t) + 8px); }
  .words-bowl { display: none; }
  .lobby-me > .invite { flex-direction: column; align-items: stretch; gap: 14px; }
  .lobby-me > .invite .qr { width: min(100%, 300px); padding: 22px; border-radius: 44px; }
  .lobby-me > .invite .room-code { font-size: 72px; }
  .status { padding-right: 172px; min-height: 60px; display: flex; align-items: center; }
  .tanks { grid-template-columns: 1fr 1fr; }
  .tanks[data-count="3"] > :first-child { grid-row: span 2; }

  .between { grid-template: 1fr / 11fr 10fr; align-content: stretch; min-height: 100dvh; }
  .up-next { border-radius: 0 120px 84px 0 / 0 46% 54% 0; padding: var(--safe-t) 44px var(--safe-b) max(36px, env(safe-area-inset-left)); overflow-y: auto; align-content: safe center; }
  .between { height: 100dvh; }
  .up-next h1 { font-size: min(7cqi, 72px); }
  .up-round h2 { font-size: min(3.9cqi, 30px); text-wrap: balance; }
  .up-round p { font-size: 21px; }
  .up-creature { width: min(18cqi, 22dvh); }
  .between-side { padding: calc(var(--safe-t) + 54px) var(--safe-r) var(--safe-b) 32px; overflow-y: auto; align-content: safe center; }
  .total { font-size: 88px; }

  .recap-news { min-height: min(23dvh, 210px); }
  .recap-race { padding-top: calc(var(--safe-t) + 12px); }
  .recap-news h1 { font-size: min(7.2cqi, 12dvh); max-width: calc(100% - 210px); }
  .recap-news p { font-size: min(3.6cqi, 6dvh); }
  .recap-lane { --start: 2cqw; --total: 17cqw; --tall: min(76cqh, 25cqw); border-radius: 84px 64px 92px 60px / 72px 88px 64px 92px; }
  .recap-lane h2 { left: 4cqw; top: 5cqh; font-size: max(18px, min(3.6cqw, 18cqh)); }
  .recap-total { right: 4cqw; font-size: min(68cqh, 13cqw); }
  .buoy { margin-left: -4px; width: 18px; height: 18px; border-width: 4px; }
  .walk-up-body { grid-template-columns: auto minmax(0, 1fr); align-items: center; gap: min(5cqi, 64px); }
  .walk-up-creature { width: min(38cqi, 66dvh); }
  .walk-up-words { gap: min(1.8dvh, 16px); }
  .walk-up-team { font-size: min(3cqi, 5dvh); }
  .walk-up h1 { font-size: min(11cqi, 19dvh); }
  .walk-up h1.name-medium { font-size: min(7cqi, 14dvh); }
  .walk-up h1.name-long { font-size: min(5cqi, 10dvh); }
  .walk-up-fact { font-size: min(3.9cqi, 6.4dvh); }
  .walk-up-stakes { font-size: min(2.7cqi, 4.4dvh); }
  .turns { grid-template-columns: minmax(0, 11fr) minmax(0, 10fr); }
  .turns .up-next { gap: min(2.4dvh, 22px); }
  .turns .up-round h2 { font-size: min(3.6cqi, 5.6dvh); }
  .turns .up-round p { font-size: min(2.5cqi, 3.6dvh); }
  .up-next .name-short { font-size: min(7.4cqi, 14dvh); }
  .up-next .name-medium { font-size: min(5.2cqi, 11dvh); }
  .up-next .name-long { font-size: min(3.8cqi, 8dvh); }
  .turns .up-team { font-size: min(2.4cqi, 3.6dvh); }
  .mate-bubble { width: min(7cqi, 11dvh); }
  .mate-name { max-width: 7.2em; }
  .turns .mate.up .mate-bubble { width: min(21cqi, 31dvh); }
  .turns .mate-name { font-size: max(16px, min(1.6cqi, 2.4dvh)); }
  .up-next .go { width: auto; min-height: min(14dvh, 120px); padding-inline: min(5cqi, 72px); font-size: min(3.8cqi, 5.6dvh); }
  .go .under { font-size: max(16px, min(1.7cqi, 2.6dvh)); }
  .start-where { font-size: min(3cqi, 4.6dvh); }
  .turns .between-side { display: flex; flex-direction: column; gap: min(2.6dvh, 24px); }
  .turns .standing, .turns .race { flex: 1 0 auto; }
  .turns .standing { display: flex; flex-direction: column; }
  .turns .headline { font-size: min(3.2cqi, 5dvh); }
  .turns .race { align-content: stretch; grid-auto-rows: minmax(130px, 1fr); }
  .turns .lane { --top: min(8.4dvh, 24cqh); --total: 34cqw; --tall: min(100cqh - var(--top) - 6px, 27cqw); --start: 4cqw; height: auto; border-radius: 84px 64px 92px 60px / 72px 88px 64px 92px; }
  .turns .lane-name { left: 7cqw; top: 5cqh; right: 7cqw; }
  .turns .lane-name h2 { font-size: min(8.4cqw, 5.6dvh); }
  .turns .lane .total { right: 7cqw; top: calc(50% + 4cqh); }
  .turns .gained { font-size: min(6.4cqw, 4dvh); padding: .24em .56em .3em; }
  .turns .total { font-size: min(29cqw, 56cqh); line-height: .85; }
  .turns .last-news h2 { font-size: min(2.6cqi, 4dvh); }
  .turns .last-news p { font-size: min(2.2cqi, 3.2dvh); }
  .last-medal { width: min(7cqi, 10dvh); }
  .many { gap: 7px; }
  .many .total { font-size: 50px; }
  .turns .many .total { font-size: min(20cqw, 62cqh); }
  .turns .many .gained { font-size: max(16px, min(4.6cqw, 3dvh)); }
  .turns .many { grid-auto-rows: minmax(92px, 1fr); }
  .turns .many .lane { --top: 32cqh; --total: 27cqw; border-radius: 60px 44px 64px 42px / 48px 60px 44px 62px; }
  .turns .many .lane-name h2 { font-size: min(6.4cqw, 4.2dvh); }
  .over-bowl { width: min(34cqi, 54dvh); }
  .crown-news + .over-bowl { width: min(34cqi, 40dvh); }
  .title-medal { width: min(24cqi, 34dvh); }
  .title-creature { width: min(15cqi, 20dvh); }
  .title-name { font-size: min(5cqi, 48px); }
  .title-name.long { font-size: min(3.1cqi, 34px); }
  .title-holder { min-height: max(22dvh, 140px); }
  .title-deed { font-size: min(2.8cqi, 24px); }

  .ready { grid-template: auto 1fr / 1fr 1fr; column-gap: 44px; padding-top: calc(var(--safe-t) + 20px); }
  .ready-go { grid-area: 1 / 2 / span 2 / 2; align-content: center; }
  .ready-creature { width: min(26cqi, 36dvh); }
  .turns .race:not(.many) { grid-auto-rows: minmax(min(130px, 15.5dvh), 1fr); }
  .between-side:has(.many) .last-turn { order: 1; }
  .turns .dare h2 { font-size: max(20px, min(2.4cqi, 3.6dvh)); }
  .turns .dare-card { font-size: max(16px, min(2cqi, 3dvh)); }
  .display .dare-in-play { font-size: min(3cqi, 4.6dvh); }
  .display .dare-worth { font-size: max(16px, min(2.1cqi, 3.2dvh)); }
  .giant { min-height: 240px; border-radius: 110px; font-size: 38px; }
  .ready-dare .giant { min-height: 150px; border-radius: 75px; font-size: 32px; }

  .clue { grid-template: auto minmax(0, 1fr) auto / minmax(0, 1fr) 270px; column-gap: 24px; }
  .clue-top { grid-area: 1 / 1; padding-top: 6px; }
  .clue-middle { grid-area: 2 / 1; }
  .clue-small { grid-area: 3 / 1; justify-content: flex-start; }
  .clue-buttons { grid-area: 1 / 2 / span 3 / 2; grid-template: 3fr 2fr / 1fr; padding-top: 52px; }
  .clue-buttons .got-it { grid-row: 1; }
  .word { min-height: 300px; }
  .word.short { font-size: min(11.5cqi, 104px); }
  .word.medium { font-size: min(8.4cqi, 76px); }
  .word.long { font-size: 46px; }
  .word.endless { font-size: 30px; }
}
@container stage (min-width: 600px) and (max-width: 819px) {
  /* With the host panel open beside it. */
  .tanks { grid-template-columns: 1fr; }
  .tanks[data-count="3"] > :first-child { grid-row: auto; }
  .status { padding-right: 0; }
  .games p { display: none; }
  .turns .lane, .turns .many .lane { border-radius: 40px 32px 44px 30px / 34px 42px 32px 44px; }
  .turns .lane-name, .turns .many .lane-name { left: 20px; top: 8px; }
}
@container stage (min-width: 820px) {
  .choices { grid-template-columns: repeat(5, 1fr); }
}

@container stage (max-width: 599px) {
  .between-side .dare { order: -1; }
  .clue-top { flex-wrap: wrap; }
  .clue .dare-in-play { flex: 0 1 auto; justify-self: start; }
  .stealing .away-bowl { display: none; }
  .hosting .lobby-me { order: 2; }
}
@media (min-width: 720px) {
  .home { align-items: center; padding-left: max(48px, env(safe-area-inset-left)); }
  .home-tank { left: 46%; right: -14%; top: -12%; bottom: -12%; height: auto; border-radius: 44% 0 0 58% / 52% 0 0 48%; }
  .home-bowl { width: min(50vw, 78dvh); right: 3vw; bottom: auto; top: 50%; transform: translateY(-46%); }
  .home h1 { font-size: min(11.5vw, 96px); }
  .home-words { max-width: 40vw; gap: 22px; }
  .host { position: sticky; top: 0; inset-inline: auto; bottom: auto; flex: none; width: 330px; height: 100dvh; max-height: none; border-radius: 0; box-shadow: none; padding-left: 20px; animation: none; }
}
@media (min-width: 720px) and (max-height: 720px) {
  .lobby { gap: 32px; }
  .lobby-me > .invite .qr { width: 236px; padding: 18px; border-radius: 36px; }
  .lobby-me, .lobby-room { gap: 14px; }
}

/* The Duo folded shut, with Safari's bars showing. */
@media (max-width: 719px) and (max-height: 660px) {
  .home-words { gap: 12px; }
  .home-tank { height: 36%; }
  .home-bowl { width: 250px; right: 4vw; bottom: -104px; }
  .join { gap: 10px; padding-top: var(--safe-t); }
  .join-tank { height: 88px; margin-right: 118px; border-radius: 60px 72px 58px 66px; }
  .join-creature { width: 78px; }
  .choices { gap: 6px 8px; }
  .host-away { display: none; }
  .ready { gap: 12px; }
  .ready-creature { display: none; }
  .ready .mate.up .mate-bubble { width: 84px; }
  .ready-dare .giant { min-height: 92px; }
  .clue { gap: 10px; }
  .clue-top { padding-top: 0; }
  .clue .seconds { font-size: 104px; }
  .word { min-height: 0; padding: 26px 24px; }
  .word.short { font-size: 54px; }
  .word.medium { font-size: 42px; }
  .clue-small .small { background: #ffffffb8; }
  .clue-buttons, .clue-buttons button { min-height: 108px; }
}

@keyframes drift { to { transform: translateX(-200px); } }
@keyframes bob { 0%, 100% { transform: translateY(-3px) rotate(-2.5deg); } 50% { transform: translateY(4px) rotate(2.5deg); } }
.bob { transform-origin: 66px 66px; }
.placed .bob { animation-delay: calc(var(--from) * -7s); }
@keyframes surface { from { transform: translateY(46px) scale(.9); clip-path: inset(34% 6% 0 6% round 100px); } to { transform: none; clip-path: inset(0 round 90px); } }
@keyframes arrive { from { transform: translateY(26px) scale(.7); } }
.arrive { animation: arrive .6s var(--out); }
@keyframes launch { from { transform: translateY(60px) rotate(-7deg) scale(.86); } }
@keyframes sail { from { transform: translateX(calc(var(--from-at) * var(--room))); } }
@keyframes visit { 0% { transform: translate(-50%, 130%); animation-timing-function: cubic-bezier(.16, 1, .3, 1); } 24%, 84% { transform: translate(-50%, 0); animation-timing-function: cubic-bezier(.7, 0, .84, 0); } 100% { transform: translate(-50%, 150%); } }
@keyframes peek { 0% { transform: translate(-50%, 110%); animation-timing-function: cubic-bezier(.16, 1, .3, 1); } 22%, 82% { transform: translate(-50%, 0); animation-timing-function: cubic-bezier(.7, 0, .84, 0); } 100% { transform: translate(-50%, 110%); } }
@keyframes says { from { transform: translateY(20px); opacity: 0; } }
@keyframes flood { from { transform: translateY(112%); } }
@keyframes push-0 { 0% { transform: none; } 35% { transform: translateY(-9%) rotate(-7deg) scale(1.05); } 70% { transform: translateY(2%) rotate(2deg); } }
@keyframes push-1 { 0% { transform: none; } 35% { transform: translateY(-9%) rotate(-7deg) scale(1.05); } 70% { transform: translateY(2%) rotate(2deg); } }
@keyframes spray-0 { from { transform: none; opacity: 1; } to { transform: translate(var(--x), var(--y)) scale(.5); opacity: 0; } }
@keyframes spray-1 { from { transform: none; opacity: 1; } to { transform: translate(var(--x), var(--y)) scale(.5); opacity: 0; } }
@keyframes rocked { 0%, 100% { transform: none; } 15% { transform: rotate(9deg) translateY(4%); } 38% { transform: rotate(-8deg) translateY(-6%); } 60% { transform: rotate(5deg); } 80% { transform: rotate(-3deg); } }
@keyframes walk-up { from { transform: translateY(80%) scale(.5) rotate(-12deg); } }
@keyframes name-lands { from { transform: scale(1.7); opacity: 0; } }
@keyframes hop { from { transform: translateY(90px) rotate(-14deg); } }
@keyframes gained { from { transform: translateY(18px) scale(.4); } }
@keyframes landed { 0% { transform: none; } 30% { transform: scale(1.22); } }
@keyframes party { 0%, 100% { transform: translateY(6px) scale(1.05, .94) rotate(-3deg); } 45% { transform: translateY(-20px) scale(.97, 1.05) rotate(4deg); } }
@keyframes rise { from { transform: translateY(40%); } }
@keyframes hurry { 0% { transform: scale(1.05); } 60%, 100% { transform: none; } }
@media (min-width: 860px) {
  .regulars { grid-template-columns: minmax(320px, 5fr) 8fr; gap: 36px; }
  .regulars-bowl { position: sticky; top: var(--safe-t); }
  .regulars-tank { grid-template-columns: repeat(4, minmax(0, 1fr)); }
}

/* What each regular does every so often. --every is how often; the movement is
   the last fifth of it, so one lasts about two seconds. --from is how far in
   they start, so that nobody moves at the same time as anybody else. */
.cast-0 { --every: 11s; --from: .10; }
.cast-1 { --every: 12s; --from: .47; }
.cast-2 { --every: 10s; --from: .14; }
.cast-3 { --every: 13s; --from: .51; }
.cast-4 { --every: 12s; --from: .18; }
.cast-5 { --every: 9s; --from: .55; }
.cast-6 { --every: 11s; --from: .22; }
.cast-7 { --every: 14s; --from: .59; }
.cast-8 { --every: 13s; --from: .26; }
.cast-9 { --every: 10s; --from: .63; }
.cast-10 { --every: 12s; --from: .30; }
.cast-11 { --every: 11s; --from: .67; }
.cast-12 { --every: 12s; --from: .34; }
.cast-13 { --every: 9s; --from: .01; }
.cast-14 { --every: 14s; --from: .38; }
.cast-15 { --every: 13s; --from: .05; }
.cast-16 { --every: 10s; --from: .42; }
.cast-17 { --every: 12s; --from: .71; }
.cast-18 { --every: 11s; --from: .07; }
.cast-19 { --every: 12s; --from: .43; }
.showing-off .creature, .showing-off .placed { --from: .78; }
.blink, .glasses, .bowler, .puff, .paint, .bell, .trail, .stetson, .straw, .snooze, .bank, .scarf, .brows, .hook, .note, .aria, .arm-left, .arm-right, .jab, .cross, .hips, .quiff, .shades, .gills-left, .gills-right, .cap, .moustache, .shiver, .blower, .lure, .star, .uke, .strum, .brainfreeze, .hoho, .santa, .pompom, .patch, .hook-hand { animation: var(--every) ease-in-out calc(var(--every) * var(--from) * -1) infinite; }
.blink { opacity: 0; animation-name: blink; animation-duration: calc(var(--every) * .43); animation-timing-function: linear; }
.cast-15 .blink { animation-name: flutter; animation-duration: var(--every); }
@keyframes blink { 0%, 95.4% { opacity: 0; } 95.5%, 98.4% { opacity: 1; } 98.5%, 100% { opacity: 0; } }
@keyframes flutter { 0%, 82.9%, 84.1%, 84.9%, 86.1%, 86.9%, 89.1%, 100% { opacity: 0; } 83%, 84%, 85%, 86%, 87%, 89% { opacity: 1; } }

.glasses { animation-name: glasses; }
@keyframes glasses { 0%, 80%, 95%, 100% { transform: none; } 87%, 91% { transform: translateY(6px); } 93.5% { transform: translateY(-2px); } }
.puff { transform-origin: 60px 100px; animation-name: puff; }
.bowler { transform-origin: 58px 30px; animation-name: bowler; }
@keyframes puff { 0%, 80%, 97%, 100% { transform: none; } 84%, 90% { transform: scale(1.07, 1.06); } 94% { transform: scale(.985, .99); } }
@keyframes bowler { 0%, 80%, 98%, 100% { transform: none; } 84%, 90% { transform: translateY(-7px) rotate(4deg); } 95% { transform: translateY(1px) rotate(-1deg); } }
.paint { transform-origin: 92px 84px; animation-name: paint; }
@keyframes paint { 0%, 80%, 96%, 100% { transform: none; } 83% { transform: rotate(9deg); } 86% { transform: rotate(-3deg); } 89% { transform: rotate(10deg); } 92% { transform: rotate(-2deg); } }
.bell { transform-origin: 60px 74px; animation-name: bell; }
.trail { transform-origin: 60px 70px; animation-name: trail; }
@keyframes bell { 0%, 80%, 98%, 100% { transform: none; } 86% { transform: scale(1.05, .92); } 91% { transform: translateY(-5px) scale(.97, 1.04); } }
@keyframes trail { 0%, 80%, 100% { transform: none; } 86% { transform: scaleY(.9); } 91% { transform: translateY(-3px) scaleY(1.1); } 95% { transform: skewX(4deg); } }
.stetson { transform-origin: 34px 30px; animation-name: stetson; }
.straw { transform-origin: 104px 66px; animation-name: straw; }
@keyframes stetson { 0%, 80%, 97%, 100% { transform: none; } 85%, 90% { transform: translateY(3px) rotate(11deg); } }
@keyframes straw { 0%, 88%, 100% { transform: none; } 91%, 96% { transform: rotate(-26deg); } 93.5% { transform: rotate(6deg); } }
.snooze { transform-origin: 70px 75px; animation-name: snooze; }
@keyframes snooze { 0%, 45% { transform: scale(.72); opacity: 1; } 22%, 67% { transform: scale(1.05); } 86% { transform: scale(1.75); opacity: 1; } 86.8% { transform: scale(2.1); opacity: 0; } 87.6% { transform: scale(.05); opacity: 0; } 88% { transform: scale(.05); opacity: 1; } 100% { transform: scale(.72); } }
.bank { transform-origin: 60px 60px; animation-name: bank; }
.scarf { transform-origin: 82px 92px; animation-name: scarf; }
@keyframes bank { 0%, 80%, 100% { transform: none; } 86% { transform: rotate(-13deg) translateY(-4px); } 93% { transform: rotate(9deg) translateY(2px); } }
@keyframes scarf { 0%, 80%, 100% { transform: none; } 83%, 89%, 95% { transform: rotate(-12deg) scaleX(1.08); } 86%, 92% { transform: rotate(9deg); } }
.brows { animation-name: brows; }
.hook { transform-origin: 83px 6px; animation-name: hook; }
@keyframes brows { 0%, 80%, 95%, 100% { transform: none; } 84%, 91% { transform: translateY(-6px); } }
@keyframes hook { 0%, 80%, 100% { transform: none; } 84% { transform: rotate(-16deg); } 88% { transform: rotate(12deg); } 92% { transform: rotate(-7deg); } 96% { transform: rotate(3deg); } }
.aria { transform-origin: 60px 60px; animation-name: aria; }
.arm-left { transform-origin: 26px 58px; animation-name: arm-left; }
.arm-right { transform-origin: 94px 58px; animation-name: arm-right; }
.note { transform-origin: 108px 12px; animation-name: note; }
@keyframes aria { 0%, 80%, 97%, 100% { transform: none; } 83%, 87%, 91% { transform: scale(1.1, 1.16); } 85%, 89%, 93% { transform: scale(1.06, 1.1); } }
@keyframes arm-left { 0%, 80%, 98%, 100% { transform: none; } 84%, 93% { transform: rotate(20deg); } }
@keyframes arm-right { 0%, 80%, 98%, 100% { transform: none; } 84%, 93% { transform: rotate(-20deg); } }
@keyframes note { 0%, 80%, 100% { transform: none; opacity: 1; } 93% { transform: translate(6px, -16px) rotate(12deg); opacity: 0; } 93.5% { transform: translate(-6px, 10px) scale(.6); opacity: 0; } }
.jab { transform-origin: 8px 60px; animation-name: jab; }
.cross { transform-origin: 112px 60px; animation-name: cross; }
@keyframes jab { 0%, 80%, 87%, 100% { transform: none; } 82% { transform: translate(-3px, 4px); } 84% { transform: translate(9px, -9px) scale(1.18); } }
@keyframes cross { 0%, 86%, 94%, 100% { transform: none; } 88% { transform: translate(3px, 4px); } 90.5% { transform: translate(-9px, -9px) scale(1.18); } }
.hips { transform-origin: 60px 74px; animation-name: hips; }
.quiff { transform-origin: 60px 40px; animation-name: quiff; }
@keyframes hips { 0%, 80%, 98%, 100% { transform: none; } 83%, 91% { transform: translateX(-4px) rotate(9deg); } 87%, 95% { transform: translateX(4px) rotate(-8deg); } }
@keyframes quiff { 0%, 80%, 100% { transform: none; } 84%, 92% { transform: rotate(-5deg) scaleY(1.03); } 88%, 96% { transform: rotate(5deg); } }
.shades { animation-name: shades; }
.gills-left { transform-origin: 24px 58px; animation-name: gills-left; }
.gills-right { transform-origin: 96px 58px; animation-name: gills-right; }
@keyframes shades { 0%, 80%, 97%, 100% { transform: none; } 84%, 93% { transform: translateY(13px); } }
@keyframes gills-left { 0%, 80%, 100% { transform: none; } 85%, 93% { transform: rotate(6deg); } 89% { transform: rotate(-4deg); } }
@keyframes gills-right { 0%, 80%, 100% { transform: none; } 85%, 93% { transform: rotate(-6deg); } 89% { transform: rotate(4deg); } }
.moustache { transform-origin: 60px 74px; animation-name: moustache; }
.cap { transform-origin: 26px 32px; animation-name: cap; }
@keyframes moustache { 0%, 80%, 92%, 100% { transform: none; } 82%, 86% { transform: rotate(-5deg) translateY(-2px); } 84%, 88% { transform: rotate(5deg) translateY(-2px); } }
@keyframes cap { 0%, 89%, 99%, 100% { transform: none; } 92%, 95% { transform: rotate(-7deg); } }
.shiver { animation-name: shiver; animation-timing-function: linear; }
@keyframes shiver { 0%, 80%, 82%, 84%, 86%, 88%, 90%, 92%, 100% { transform: none; } 81%, 85%, 89% { transform: translateX(-1.8px) rotate(-.6deg); } 83%, 87%, 91% { transform: translateX(1.8px) rotate(.6deg); } }
.blower { transform-origin: 62px 93px; animation-name: blower; }
@keyframes blower { 0%, 80%, 97%, 100% { transform: none; } 83%, 90% { transform: rotate(-9deg) scaleX(1.3); } 86.5% { transform: rotate(-9deg) scaleX(1.24); } }
.lure { transform-origin: 42px 22px; animation-name: lure; }
.star { transform-origin: 100px 9px; animation-name: star; }
@keyframes lure { 0%, 80%, 100% { transform: none; } 85% { transform: rotate(-9deg); } 91% { transform: rotate(6deg); } 96% { transform: rotate(-2deg); } }
@keyframes star { 0%, 80%, 100% { transform: none; } 88% { transform: rotate(72deg) scale(1.3); } 95% { transform: rotate(144deg); } }
.uke { transform-origin: 66px 92px; animation-name: uke; }
.strum { transform-origin: 88px 72px; animation-name: strum; }
@keyframes uke { 0%, 80%, 98%, 100% { transform: none; } 84%, 92% { transform: rotate(-4deg); } 88%, 96% { transform: rotate(3deg); } }
@keyframes strum { 0%, 80%, 98%, 100% { transform: none; } 82%, 86%, 90%, 94% { transform: rotate(16deg); } 84%, 88%, 92%, 96% { transform: rotate(-10deg); } }
.brainfreeze { transform-origin: 54px 110px; animation-name: brainfreeze; }
@keyframes brainfreeze { 0%, 80%, 100% { transform: none; } 83% { transform: scale(1.04, .94); } 85%, 87%, 89% { transform: translateX(-1.5px) scale(1.04, .94); } 86%, 88%, 90% { transform: translateX(1.5px) scale(1.04, .94); } 95% { transform: scale(.985, 1.02); } }
.hoho { transform-origin: 60px 112px; animation-name: hoho; }
.santa { transform-origin: 60px 24px; animation-name: santa; }
.pompom { transform-origin: 106px 22px; animation-name: pompom; }
@keyframes hoho { 0%, 80%, 96%, 100% { transform: none; } 82%, 86%, 90% { transform: scale(1.03, .95); } 84%, 88%, 92% { transform: scale(.98, 1.03); } }
@keyframes santa { 0%, 80%, 96%, 100% { transform: none; } 82%, 86%, 90% { transform: translateY(4px); } 84%, 88%, 92% { transform: translateY(-4px); } }
@keyframes pompom { 0%, 80%, 100% { transform: none; } 83%, 87%, 91% { transform: rotate(-14deg); } 85%, 89%, 93% { transform: rotate(9deg); } }
.glint { animation: glint 4s ease-in-out infinite; }
@keyframes glint { 0%, 70%, 100% { opacity: .55; } 80% { opacity: 1; } 86% { opacity: .55; } 92% { opacity: 1; } }
.patch { transform-origin: 70px 42px; animation-name: patch; }
.hook-hand { transform-origin: 122px 72px; animation-name: hook-hand; }
@keyframes patch { 0%, 80%, 96%, 100% { transform: none; } 84%, 92% { transform: translateY(-25px) rotate(-8deg); } }
@keyframes hook-hand { 0%, 80%, 98%, 100% { transform: none; } 84%, 92% { transform: rotate(-14deg); } 88% { transform: rotate(-8deg); } }

/* Small ones are for telling people apart, so they keep still. */
.choice .creature *, .chip .creature *, .person-creature .creature * { animation: none; }

@media (prefers-reduced-motion: reduce) {
  *, *::before, *::after { animation: none !important; }
  /* This one says when you can steal again. */
  .steal.resting { animation: rest 4s linear !important; }
  /* And this one stops a second tap from marking the wrong answer. */
  .settling { animation: settle .6s !important; }
  .bubble, button, .lane-boat, .recap-boat { transition: none; }
}
"""
