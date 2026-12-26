module DeepStyle exposing (css)

{-| Styles for Deep Down. One sea fits every screen: `--unit` is how big one of
the drawing's own units is, so that the words can sit at a depth too.
-}


css : String
css =
    """
/* Three games in the switch. */
.games .tab { padding-inline: 10px; white-space: nowrap; flex: 1 1 auto; }

.deep { --floor: calc(112px + var(--safe-b)); --unit: min(calc(100cqw / 402), calc((100dvh - var(--floor)) / 752)); position: relative; height: 100dvh; min-height: 460px; overflow: hidden; isolation: isolate; background: var(--sky); user-select: none; -webkit-user-select: none; }
.deep-world { position: absolute; z-index: -1; right: 0; bottom: var(--floor); width: calc(402 * var(--unit)); height: calc(752 * var(--unit)); }
.deep-steer { touch-action: none; cursor: grab; }
.deep-steer:active { cursor: grabbing; }
.deep-steer:focus-visible { outline: none; }
.deep-steer:focus-visible .deep-handle circle { stroke-width: 9; }
.deep-sea { display: block; width: 100%; height: 100%; overflow: visible; }
.deep-sea text { font-family: inherit; font-weight: 800; font-variant-numeric: tabular-nums; stroke: none; }

.dive-fill { fill: var(--dive); }
.light-fill { fill: var(--light); }
.day-sky { fill: var(--sky); transition: fill .5s var(--out); }
.night-sky { fill: #0b2545; }
.day-sea { fill: #c3eaf3; }
.night-sea { fill: #0f2f57; }
.deep-night .night-sea { fill: #17477a; }
.day-sand { fill: #ffdf8a; }
.night-sand { fill: #35526f; }

.deep-ink { fill: var(--ink); stroke: var(--ink); }
.deep-white { fill: var(--white); stroke: var(--white); }
.deep-gauge path { stroke-linecap: round; }
.deep-metres { text-anchor: end; font-size: 18px; }
.deep-worth { text-anchor: middle; font-size: 25px; }
/* The middle is always in the team's color, whatever the light is like. */
.deep-worth.best { fill: var(--ink); }
.deep-tag text { text-anchor: middle; font-size: 19px; }
.deep-tag.deep-ink text { fill: var(--white); }
.deep-tag.deep-white text { fill: var(--ink); }
.deep-badge { animation: arrive .5s var(--out); }
.deep-badge text { text-anchor: middle; font-size: 20px; }
.deep-eyes { animation: blink 1s .35s steps(1) infinite; transform-origin: 0 0; }
.deep-scenery .bob { animation: none; }
@keyframes blink { 0%, 100% { transform: none; } 45% { transform: scaleY(.1); } 58% { transform: none; } }

/* The top word sits at the surface, or lower if the heading needs the room. */
.deep-words { --surface: 516; position: absolute; inset: var(--safe-t) auto 0 var(--safe-l); display: grid; align-content: start; justify-items: start; row-gap: 10px; grid-template-rows: minmax(max(0px, calc(100% - var(--floor) - var(--surface) * var(--unit) - 10px)), auto) auto; pointer-events: none; }
.deep-head { align-self: start; width: calc(100cqw - var(--safe-l) - var(--safe-r) - 176px); display: grid; gap: 7px; pointer-events: none; }
.deep-head h1 { font-size: 30px; line-height: 1.02; letter-spacing: -.03em; overflow-wrap: anywhere; }
.deep-head h1 span { display: block; }
.deep-head p { font-size: 17px; font-weight: 600; line-height: 1.2; }
.deep-top, .deep-bottom { font-weight: 800; line-height: 1; letter-spacing: -.03em; pointer-events: none; }
.deep-short { --words: 42px; }
.deep-long { --words: 29px; }
.deep-top { width: min(190px, 46cqw); font-size: var(--words); text-wrap: balance; }
.deep-floor { position: absolute; inset: auto 0 0 0; height: var(--floor); padding: 6px var(--safe-r) var(--safe-b) var(--safe-l); display: grid; align-content: space-between; gap: 8px; }
.deep-bottom { font-size: min(var(--words), 38px); min-height: 1em; }
.deep-go { display: flex; align-items: center; gap: 10px; min-height: 58px; }
.deep-go .primary { flex: 1; padding-inline: 14px; }
.primary.on-sand, .primary.on-sand:hover:not(:disabled) { background: var(--ink); color: var(--white); }
.primary.on-sand:disabled { background: #f6cf72; color: var(--soft); }
.deep-ways { display: flex; gap: 4px; }
.deep-way { display: inline-flex; align-items: center; justify-content: center; gap: 6px; min-height: 58px; padding: 8px 16px; background: var(--white); font-weight: 800; font-size: 20px; border-radius: 999px 14px 14px 999px; }
.deep-way:last-child { border-radius: 14px 999px 999px 14px; }
.deep-way.chosen { background: var(--light); }
.deep-asides { position: absolute; left: var(--safe-l); bottom: calc(var(--floor) + 20px); display: grid; justify-items: start; }
.deep-asides .quiet, .deep-go .quiet { padding-inline: 0; }
.deep-note { flex: 1; font-size: 18px; font-weight: 600; }

/* Words come out white while it's dark, and the ones in the sea wait outside. */
.deep-night, .deep-search { color: var(--white); }
.deep-night .primary { color: var(--ink); }
.deep-top, .deep-bottom { transition: opacity .5s var(--out); }
.deep-search .deep-top, .deep-search .deep-bottom { opacity: 0; }
.stage:has(> .deep-night) .corner, .stage:has(> .deep-search) .corner { background: var(--white); color: var(--ink); }

.deep-standing { display: grid; gap: 2px; }
.deep-standing p { font-weight: 600; }

@container stage (max-width: 599px) {
  /* The host has enough up there already. */
  .deep ~ .corners:has(#host-button) .my-creature { display: none; }
}
@container stage (min-width: 600px) {
  .deep { --floor: calc(92px + var(--safe-b)); }
  .deep-words { --surface: 500; top: calc(var(--safe-t) + 10px); }
  .deep-head { width: calc(100cqw - 402 * var(--unit) - var(--safe-l)); gap: 12px; }
  .deep-head h1 { font-size: min(6.6cqi, 10.5dvh); }
  .deep-head p { font-size: min(2.8cqi, 4.2dvh); max-width: 34em; }
  /* One line for each team. */
  .deep-result .deep-head { gap: 6px; }
  .deep-result h1 { font-size: min(4.8cqi, 7dvh); }
  .deep-short { --words: min(9.5cqi, 14dvh); }
  .deep-long { --words: min(5.6cqi, 9dvh); }
  .deep-top { width: calc(100cqw - 402 * var(--unit) - var(--safe-l)); }
  .deep-floor { grid-template-columns: minmax(0, 1fr) auto; align-content: center; align-items: center; gap: 24px; padding-top: 14px; }
  .deep-bottom { font-size: min(var(--words), 11dvh); }
  /* Up and Down leave the bottom word less room. */
  .deep-floor:has(.deep-ways) .deep-bottom { font-size: min(var(--words), 5cqi, 8dvh); }
  .deep-long .deep-floor:has(.deep-ways) .deep-bottom { font-size: min(3.6cqi, 6dvh); }
  .deep-go .primary { min-width: 230px; }
  .deep-asides { bottom: calc(var(--floor) + 40px); }
  .deep-note { white-space: nowrap; }
}
@media (max-width: 719px) and (max-height: 660px) {
  .deep-head h1 { font-size: 25px; }
  .deep-head p { font-size: 16px; }
  .deep-short { --words: 34px; }
  .deep-long { --words: 24px; }
}
"""
