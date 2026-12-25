module Vessel exposing (Seat, floating, seat, view, wave)

{-| What the teams ride in, drawn like the creatures. Each one is in a box 436
wide and 354 high, floating at about the same height, with its crew aboard.

A crew sits behind the rail, or looks out of the portholes. They shrink to fit,
and past five they sit in two rows.

-}

import Creature
import Hats exposing (Look)
import Html exposing (Html)
import Html.Attributes
import Ink exposing (Part, ball, dot, form, ink, limb, line, shape, turned)
import Rides exposing (Ride(..))
import Svg exposing (Svg)
import Svg.Attributes as A
import Svg.Events
import Svg.Keyed


{-| `moves` is for anything else about them, like a hat that just landed.
-}
type alias Seat msg =
    { look : Look, shows : Int, moves : String, tap : Maybe msg }


seat : Look -> Seat msg
seat look =
    { look = look, shows = 0, moves = "", tap = Nothing }


view : Ride -> List (Seat msg) -> Html msg
view ride crew =
    let
        parts =
            drawing ride

        outside =
            [ Svg.g [] (Ink.draw parts.front) ]
    in
    Svg.svg
        [ A.viewBox "-14 -44 436 354"
        , A.class "vessel"
        , Html.Attributes.attribute "role" "img"
        , Html.Attributes.attribute "aria-label" (Rides.name ride)
        ]
        (Svg.g [] (Ink.draw parts.back)
            :: (case parts.rail of
                    Just rail ->
                        seated rail crew ++ outside

                    Nothing ->
                        outside ++ portholes crew
               )
        )


{-| With nobody in it, for a bigger drawing. Whoever is on board goes between the
two parts.
-}
floating : Ride -> { back : List (Svg msg), front : List (Svg msg) }
floating ride =
    let
        parts =
            drawing ride
    in
    { back = Ink.draw parts.back
    , front =
        Ink.draw parts.front
            ++ (if parts.rail == Nothing then
                    portholes []

                else
                    []
               )
    }


{-| The top of some water, as wide as whatever it is in.
-}
wave : Html msg
wave =
    Html.div [ Html.Attributes.class "crest" ] []


sitting : { x : Float, y : Float, size : Float } -> Seat msg -> Svg msg
sitting place { look, shows, moves, tap } =
    Svg.Keyed.node "g"
        (A.class
            (if shows > 0 then
                "seat showing-off " ++ moves

             else
                "seat " ++ moves
            )
            :: (case tap of
                    Just msg ->
                        [ Svg.Events.onClick msg, A.cursor "pointer" ]

                    Nothing ->
                        []
               )
        )
        -- A new key starts the movement from the top.
        [ ( String.fromInt shows, Creature.placed place look ) ]


type alias Rail =
    { from : Float, to : Float, y : Float }


seated : Rail -> List (Seat msg) -> List (Svg msg)
seated rail crew =
    let
        standing =
            if List.length crew > 5 then
                List.length crew // 2

            else
                0

        inset =
            (rail.to - rail.from) * 0.09
    in
    row { from = rail.from + inset, to = rail.to - inset, y = rail.y - 50 } (List.take standing crew)
        ++ row rail (List.drop standing crew)


row : Rail -> List (Seat msg) -> List (Svg msg)
row { from, to, y } crew =
    let
        each =
            (to - from) / toFloat (max 1 (List.length crew))

        size =
            min 122 (each * 1.42)

        step =
            min 98 each

        start =
            (from + to) / 2 - step * toFloat (List.length crew - 1) / 2
    in
    List.indexedMap (\i -> sitting { x = start + toFloat i * step, y = y - size * 0.33, size = size }) crew


portholes : List (Seat msg) -> List (Svg msg)
portholes crew =
    let
        half =
            List.length crew // 2

        rows =
            if List.isEmpty crew then
                [ ( 180, List.repeat 3 Nothing ) ]

            else if List.length crew > 5 then
                [ ( 158, List.map Just (List.take half crew) ), ( 212, List.map Just (List.drop half crew) ) ]

            else
                [ ( 180, List.map Just crew ) ]

        most =
            List.map (Tuple.second >> List.length) rows |> List.maximum |> Maybe.withDefault 1

        r =
            min (262 / toFloat most / 2 - 5)
                (if List.length rows > 1 then
                    25

                 else
                    42
                )

        window y count i who =
            let
                step =
                    min 100 (262 / toFloat count)

                x =
                    206 - step * toFloat (count - 1) / 2 + step * toFloat i
            in
            Svg.g []
                (Ink.draw [ limb "#f4fbfc" 7 (ring x y r), form "#bfe9f5" (ring x y r) ]
                    ++ (case who of
                            Just person ->
                                [ sitting { x = x, y = y + 1, size = r * 2.05 } person ]

                            Nothing ->
                                []
                       )
                )
    in
    List.concatMap (\( y, people ) -> List.indexedMap (window y (List.length people)) people) rows


ring : Float -> Float -> Float -> String
ring x y r =
    let
        arc dx =
            "a" ++ String.fromFloat r ++ " " ++ String.fromFloat r ++ " 0 1 0 " ++ String.fromFloat dx ++ " 0"
    in
    "M" ++ String.fromFloat (x - r) ++ " " ++ String.fromFloat y ++ arc (2 * r) ++ arc (-2 * r) ++ "z"


{-| The darker side, away from the light.
-}
shade : String -> Part msg
shade d =
    { behind = [], front = [ Svg.g [ A.opacity "0.17" ] (shape ink d).front ] }


drawing : Ride -> { back : List (Part msg), front : List (Part msg), rail : Maybe Rail }
drawing ride =
    case ride of
        PirateShip ->
            { back =
                [ limb "#7a4a26" 11 "M206 184V-6"
                , form "#0b2545" "M206-24C224-34 236-16 262-24L254-8 262 8C238 14 224-4 206 4z"
                , line "#ffffff" 3.2 "M222-9h20M228-14v10M234-14v10"
                , dot "#ffffff" 246 -9 4.6
                , form "#fff3d6" "M112 16C150 4 262 4 300 16 290 50 290 84 302 116 262 104 150 104 110 116 122 84 122 50 112 16z"
                , shade "M280 11L300 16C290 50 290 84 302 116L276 110C268 80 268 44 280 11z"
                , line "#d8432f" 7 "M121 40C160 30 252 30 291 40"
                , limb "#7a4a26" 8 "M104 15C150 3 262 3 308 15"
                , line "#a9774a" 3 "M66 150L200 6M346 144L212 6"
                ]
            , front =
                [ form "#9a5f33" "M40 128C40 206 74 262 128 262H290C340 262 368 204 376 116L330 124C328 160 318 172 298 172H112C92 172 84 160 82 130z"
                , shade "M376 116L352 120C346 196 322 242 262 262H290C340 262 368 204 376 116z"
                , form "#c98a3a" "M84 168h242c8 0 8 13 0 13H84c-8 0-8-13 0-13z"
                , line "#6f3f1d" 3.4 "M62 208H346M80 234H328"
                , form "#0b2545" "M118 190h24v22h-24zM194 190h24v22h-24zM270 190h24v22h-24z"
                , line "#ffffff" 2.6 "M122 197h16M122 203h10M198 197h16M198 203h10M274 197h16M274 203h10"
                ]
            , rail = Just { from = 92, to = 320, y = 170 }
            }

        Submarine ->
            { back =
                [ limb "#0f7378" 9 "M232 70V6h30"
                , form "#bfe9f5" "M258-6h12c6 0 6 24 0 24h-12z"
                , form "#0f7378" "M34 180C14 150 0 146-4 154c-4 10 6 16 6 26s-10 16-6 26c4 8 18 4 38-26z"
                ]
            , front =
                [ form "#1d8f94" "M160 122L172 66C174 56 238 56 240 66L252 122z"
                , shade "M226 58C234 60 239 62 240 66L252 122H234z"
                , line "#7fd8d6" 5 "M178 82h40"
                , form "#2aa3a8" "M20 182C20 130 70 108 200 108S392 134 392 182 330 256 200 256 20 234 20 182z"
                , shade "M392 182c0 48-62 74-192 74-62 0-108-5-138-16 130 14 296-2 296-66 0-20-6-34-20-46 38 12 54 32 54 54z"
                , dot "#0f7378" 60 150 3
                , dot "#0f7378" 50 200 3
                , dot "#0f7378" 366 158 3
                , dot "#0f7378" 366 206 3
                ]
            , rail = Nothing
            }

        Canoe ->
            { back = [ limb "#c98a3a" 8 "M120 200L58 60", form "#d8432f" "M70 78C50 74 38 44 44 28c16 2 34 30 34 48z" ]
            , front =
                [ form "#d6863c" "M8 142C4 214 40 256 104 256H296C360 256 396 214 392 142 372 176 344 186 300 188H100C56 186 28 176 8 142z"
                , shade "M392 142c-4 8-10 15-16 21-4 48-40 80-96 93h16C360 256 396 214 392 142z"
                , line "#8f5230" 3.4 "M46 212C90 224 310 224 354 212"
                , line "#fff3d6" 5 "M150 206l12 12 12-12 12 12 12-12 12 12 12-12 12 12 12-12"
                , limb "#c98a3a" 8 "M74 158L96 268"
                , form "#4db1f7" "M88 252c18-4 34 20 32 42-18 0-34-20-36-38z"
                , limb "#c98a3a" 8 "M340 152L312 264"
                , form "#c3abff" "M320 252c10 16 0 44-16 52-10-16-4-42 8-54z"
                ]
            , rail = Just { from = 66, to = 334, y = 190 }
            }

        Bathtub ->
            { back =
                [ limb "#9fb4c6" 8 "M52 190V-4C52-22 84-22 92-8"
                , form "#9fb4c6" "M74-6h40c4 16-44 16-40 0z"
                , line "#dff6ff" 4 "M82 16v12M94 20v14M106 16v12"
                ]
            , front =
                [ form "#c98a3a" "M92 240c-12 10-20 26-10 34 12 4 22-10 26-26zM308 240c12 10 20 26 10 34-12 4-22-10-26-26z"
                , form "#ffffff" "M46 186H354C352 226 326 256 280 256H120C74 256 48 226 46 186z"
                , shade "M354 186h-24c-4 36-28 62-78 70h28c46 0 72-30 74-70z"
                , form "#f3fbfd" "M40 170H360c14 0 14 24 0 24H40c-14 0-14-24 0-24z"
                , ball "#e9fbff" 330 162 17
                , ball "#e9fbff" 352 152 11
                , ball "#e9fbff" 306 166 11
                , ball "#e9fbff" 92 166 12
                , dot "#ffffff" 325 156 5
                , form "#ffd23f" "M196 206c0-8 14-10 18-2 8-6 18 2 14 12-4 8-28 8-34 0-2-4-2-8 2-10z"
                , form "#ff9f1c" "M196 206l-10 2 8 6z"
                , dot ink 202 206 1.8
                ]
            , rail = Just { from = 106, to = 306, y = 172 }
            }

        Couch ->
            { back =
                [ form "#b8455f" "M58 210V104C58 74 92 68 200 68S342 74 342 104V210z"
                , line "#8c2f47" 3.4 "M152 76v110M248 76v110"
                , dot "#8c2f47" 104 110 3.4
                , dot "#8c2f47" 296 110 3.4
                ]
            , front =
                [ form "#d05c76" "M62 186H338V250C338 258 62 258 62 250z"
                , line "#8c2f47" 3.4 "M154 190v60M246 190v60"
                , form "#d05c76" "M52 138C24 134 12 156 22 172V242C22 260 84 260 84 242V170C88 152 76 140 52 138z"
                , form "#d05c76" "M348 138c28-4 40 18 30 34v70c0 18-62 18-62 0v-72c-4-18 8-30 32-32z"
                , shade "M378 172v70c0 14-36 17-54 9 20 0 30-6 30-18v-68c0-12-2-20-8-26 26 0 42 16 32 33z"
                , line "#8c2f47" 4 "M36 166c4-8 20-10 28 0M334 166c8-10 24-8 28 0"
                , turned -14 116 226 [ form "#0b2545" "M100 214h36c6 0 6 14 0 14h-36c-6 0-6-14 0-14z", dot "#ee3b30" 104 221 2.4, dot "#ffffff" 114 221 1.8, dot "#ffffff" 122 221 1.8 ]
                ]
            , rail = Just { from = 84, to = 316, y = 188 }
            }

        SantasSleigh ->
            { back =
                [ limb "#ffffff" 9 "M66 84V30c0-22 32-22 32 0"
                , line "#d8432f" 5 "M63 72l6-5M63 52l6-5M66 28l7 2M81 11l1 6M95 24l5-4"
                , turned 10 132 66 [ form "#fff3d6" "M106 40h50v60h-50z", line "#2a9d6a" 7 "M131 42v56", line "#2a9d6a" 5 "M131 38c-20-2-20-20-8-18 6 2 8 10 8 18 0-8 2-16 8-18 12-2 12 16-8 18" ]
                , form "#b98a52" "M44 186C22 140 40 84 78 74c30-8 66 4 78 34 12 28 6 58-4 78z"
                , shade "M118 78c18 5 32 15 38 30 12 28 6 58-4 78h-22c12-30 12-76-12-108z"
                , line "#8a6233" 3.4 "M66 98c-8 12-10 26-8 40M92 94c-3 10-3 20-1 30"
                ]
            , front =
                [ limb "#ffc933" 9 "M128 240v34M276 240v34"
                , limb "#ffc933" 10 "M52 276H330C384 276 412 252 406 222c-4-16-26-14-24 2"
                , limb "#8f5230" 8 "M356 92C340 70 334 48 338 20M341 56C328 52 320 42 318 28M376 88C384 66 396 50 412 40M389 64C388 50 384 40 376 30"
                , form "#d8322f" "M58 104C40 82 4 90 6 118 8 136 28 138 34 126 38 176 44 244 112 248H288C350 246 370 204 372 152 398 156 408 138 404 116 398 82 350 80 344 114 340 140 334 170 300 172H120C92 170 78 150 70 126 68 118 64 110 58 104z"
                , shade "M372 152C370 204 350 246 288 248H254C320 238 344 196 348 130 354 144 362 151 372 152z"
                , limb "#ffc933" 9 "M58 104C66 112 70 126 74 136 84 160 98 172 120 172H300C334 170 340 140 344 114"
                , line "#ffc933" 4 "M84 212c22 18 46 18 62 0 8-12-8-20-12-8M330 204c-20 22-46 24-62 8-8-12 8-20 12-8"
                , ball "#ffc933" 176 206 8
                , ball "#ffc933" 207 212 8
                , ball "#ffc933" 238 206 8
                , dot ink 176 209 2
                , dot ink 207 215 2
                , dot ink 238 209 2
                , dot ink 368 112 4.4
                , ball "#ff4a3d" 402 122 13
                , dot "#ffffff" 397 117 3.6
                ]
            , rail = Just { from = 118, to = 322, y = 165 }
            }
