module MomentsStyle exposing (css, onAPhone, view)

{-| Styles for the page at /moments, and a way to make the app's own styles fit
a phone that is drawn on a page instead of filling a window.
-}

import DeepStyle
import Html exposing (Html)
import Regex exposing (Regex)
import Style
import ThingsStyle


{-| It takes a moment to work out, so use it with `Html.Lazy`.
-}
view : () -> Html msg
view () =
    Html.node "style" [] [ Html.text (onAPhone (Style.css ++ ThingsStyle.css ++ DeepStyle.css) ++ css) ]


{-| Parts of the window become parts of the phone, which says how big it is in
`--dvh` and `--dvw`. Questions about the window become questions about the phone.
-}
onAPhone : String -> String
onAPhone styles =
    styles
        |> Regex.replace windowUnits
            (\{ submatches } ->
                case submatches of
                    [ Just number, Just unit ] ->
                        "calc(" ++ number ++ " * var(--dv" ++ String.right 1 unit ++ "))"

                    _ ->
                        ""
            )
        |> Regex.replace windowQuestions (\_ -> "@container phone (m")


windowUnits : Regex
windowUnits =
    regex "(-?[0-9]*\\.?[0-9]+)(d?v[hw])\\b"


windowQuestions : Regex
windowQuestions =
    regex "@media \\(m(?=in-|ax-)"


regex : String -> Regex
regex =
    Regex.fromString >> Maybe.withDefault Regex.never


css : String
css =
    """
:root { --dvh: 1dvh; --dvw: 1vw; }

.moments { min-height: 100dvh; padding: var(--safe-t) var(--safe-r) var(--safe-b) var(--safe-l); display: grid; grid-template-columns: minmax(0, 1fr); gap: 18px; align-content: start; }
.moments-rail { display: grid; grid-template-columns: minmax(0, 1fr); gap: 14px; align-content: start; min-width: 0; }
.moments-list { display: flex; gap: 8px; overflow-x: auto; margin-inline: calc(-1 * var(--safe-l)); padding: 4px var(--safe-l); scrollbar-width: none; }
.moments-group { display: contents; }
.moments-group h2 { display: none; }
.moment-link { flex: none; display: flex; align-items: center; min-height: 44px; padding: 6px 18px; border-radius: 999px; background: var(--white); color: var(--ink); text-decoration: none; font-weight: 600; font-size: 17px; line-height: 1.1; }
.moment-link.chosen { background: var(--ink); color: var(--white); }
.moments-main { display: grid; grid-template-columns: minmax(0, 1fr); gap: 16px; align-content: start; min-width: 0; }
.moment-about { display: grid; gap: 6px; }
.moment-about p { max-width: 100ch; }

/* The tank and the phones in it */
.moments-stage { display: grid; grid-template-columns: minmax(0, 1fr); gap: 12px; min-width: 0; }
.moments-tank { background: #1f8fcb; border-radius: 44px 56px 48px 60px / 48px 44px 56px 46px; position: relative; overflow: clip; display: grid; grid-auto-flow: column; grid-template-rows: auto auto; align-items: end; gap: 10px 20px; padding: 22px 20px 12px; justify-content: center; }
.phone { flex: none; margin: 0; display: grid; grid-row: span 2; grid-template: subgrid / min-content; align-items: end; justify-items: center; }
.phone-label { align-self: start; }
.out-of-sight { position: absolute; top: 0; left: 0; visibility: hidden; }
.phone-box { position: relative; }
.phone-glass { position: absolute; top: 0; left: 0; transform-origin: 0 0; container: phone / size; overflow: hidden; background: var(--glass); border-radius: 36px; }
.phone-inside { height: 100%; overflow: hidden auto; scrollbar-width: none; }
.phone-label { display: inline-flex; align-items: center; justify-content: center; gap: 8px; min-height: 44px; max-width: 100%; padding: 4px 14px; border-radius: 999px; font-weight: 700; font-size: 16px; line-height: 1.1; overflow-wrap: anywhere; background: #ffffff47; }
.phone-label[aria-pressed=true] { background: var(--white); }
.is-frozen .phone-glass *, .is-frozen .phone-glass *::before, .is-frozen .phone-glass *::after { animation-play-state: paused !important; }

/* What happens next */
.transport { display: flex; flex-wrap: wrap; align-items: center; gap: 10px; }
.transport .on { background: var(--ink); color: var(--white); }
.transport .primary { flex: 1 1 230px; min-height: 56px; min-width: 0; overflow-wrap: anywhere; }
.off-script { flex: 1 1 100%; font-weight: 600; }

.moments-below { display: grid; grid-template-columns: minmax(0, 1fr); gap: 26px; }
.moments-below h2 { margin-bottom: 10px; }
.beats { list-style: none; margin: 0; padding: 0; display: grid; gap: 2px; }
.beat { width: 100%; min-height: 44px; display: grid; grid-template-columns: 26px minmax(0, 1fr); align-items: center; gap: 12px; padding: 6px 16px 6px 9px; border-radius: 22px; text-align: left; font-weight: 600; line-height: 1.2; overflow-wrap: anywhere; }
.beat-mark { width: 26px; height: 26px; border-radius: 50%; display: grid; place-items: center; background: #ffffffa8; font-weight: 800; font-size: 16px; line-height: 1; font-variant-numeric: tabular-nums; }
.beat.done .beat-mark { background: var(--ink); color: var(--white); font-size: 13px; }
.beat[aria-current] { background: var(--white); }

/* The options */
.options { display: grid; grid-template-columns: repeat(auto-fill, minmax(min(100%, 250px), 1fr)); gap: 16px 28px; align-items: start; }
.option { display: grid; grid-template-columns: minmax(0, 1fr); gap: 4px; min-width: 0; border: 0; margin: 0; padding: 0; }
.option-wide { grid-column: 1 / -1; }
.option-name { display: flex; justify-content: space-between; gap: 10px; padding: 0; font-weight: 600; font-size: 17px; line-height: 1.3; }
.option-name output { font-weight: 800; font-variant-numeric: tabular-nums; }
.option input[type=range] { min-height: 44px; padding: 0; border: 0; border-radius: 0; background: none; cursor: pointer; }
.option input[type=range]:focus-visible { outline: 4px solid var(--ink); outline-offset: 0; border-radius: 999px; }
.option input[type=range]::-webkit-slider-runnable-track { height: 14px; border-radius: 999px; background: linear-gradient(#1f8fcb, #1f8fcb) 0 / var(--full) 100% no-repeat var(--white); }
.option input[type=range]::-moz-range-track { height: 14px; border-radius: 999px; background: linear-gradient(#1f8fcb, #1f8fcb) 0 / var(--full) 100% no-repeat var(--white); }
.option input[type=range]::-webkit-slider-thumb { -webkit-appearance: none; width: 30px; height: 30px; margin-top: -8px; border-radius: 50%; background: var(--ink); }
.option input[type=range]::-moz-range-thumb { width: 30px; height: 30px; border: 0; border-radius: 50%; background: var(--ink); }
.option .tabs { background: var(--white); }
.option .tab { padding: 4px 8px; font-size: 16px; line-height: 1.05; }
.title-choices { display: grid; grid-template-columns: repeat(auto-fill, minmax(92px, 1fr)); gap: 6px; }
.title-choice { display: grid; justify-items: center; align-content: start; gap: 6px; min-height: 44px; padding: 8px 4px 10px; border-radius: 26px; font-weight: 700; font-size: 16px; line-height: 1.05; text-align: center; }
.title-choice .medal { width: 54px; height: auto; }
.title-choice.chosen { background: var(--ink); color: var(--white); }
.as-earned { align-content: center; background: #ffffff8c; }

@media (hover: hover) {
  .moment-link:not(.chosen):hover, .beat:hover, .title-choice:not(.chosen):hover { background: #effbfc; }
  .phone-label:hover { background: #ffffff70; }
  .phone-label[aria-pressed=true]:hover { background: var(--white); }
}
@media (max-width: 899px) {
  .moments-tank { display: flex; flex-wrap: wrap; align-items: flex-start; gap: 14px 12px; padding: 16px 16px 14px; }
  .phone { grid-template-rows: auto auto; gap: 10px; }
  .phone-label { min-width: 100%; padding-inline: 6px; border-radius: 22px; }
  .transport { position: sticky; bottom: 0; z-index: 4; flex-wrap: wrap; background: var(--glass); margin-inline: calc(-1 * var(--safe-l)) calc(-1 * var(--safe-r)); padding: 10px var(--safe-r) max(10px, env(safe-area-inset-bottom)) var(--safe-l); }
  .transport .small { width: 48px; height: 48px; padding: 0; justify-content: center; }
  .transport .primary { flex-basis: 150px; padding-inline: 18px; font-size: 18px; }
  .toggle-label { position: absolute; width: 1px; height: 1px; overflow: hidden; clip-path: inset(50%); }
  .moments-stage { display: contents; }
}
@media (min-width: 900px) {
  .moments { grid-template-columns: 236px minmax(0, 1fr); gap: 28px; padding: 24px 28px; }
  .moments-rail { position: sticky; top: 24px; max-height: calc(100dvh - 48px); overflow-y: auto; gap: 20px; }
  .moments-list { display: grid; gap: 18px; overflow: visible; margin: 0; padding: 0; }
  .moments-group { display: grid; gap: 2px; }
  .moments-group h2 { display: block; font-size: 17px; padding: 0 16px 4px; }
  .moment-link { background: none; padding-inline: 16px; }
  .moments-tank { padding: 26px 24px 12px; }
  .moments-below { grid-template-columns: minmax(230px, 3fr) 7fr; gap: 40px; }
}
@media (min-width: 900px) and (min-height: 800px) {
  .moments-stage { position: sticky; top: 0; z-index: 3; background: var(--glass); padding: 12px 0; margin-block: -12px; }
}
"""
