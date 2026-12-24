module Creature exposing (name, placed, view)

{-| The sixteen sea creatures players can be. Each is drawn flat in a 120 by 120
box, facing right, so that any of them can swim in any tank.
-}

import Html exposing (Html)
import Svg exposing (Svg)
import Svg.Attributes as A


name : Int -> String
name index =
    case index of
        0 ->
            "Goldfish"

        1 ->
            "Pufferfish"

        2 ->
            "Octopus"

        3 ->
            "Jellyfish"

        4 ->
            "Seahorse"

        5 ->
            "Sea turtle"

        6 ->
            "Manta ray"

        7 ->
            "Whale shark"

        8 ->
            "Orca"

        9 ->
            "Crab"

        10 ->
            "Sea star"

        11 ->
            "Axolotl"

        12 ->
            "Sea otter"

        13 ->
            "Penguin"

        14 ->
            "Narwhal"

        _ ->
            "Anglerfish"


view : Int -> Html msg
view index =
    Svg.svg
        [ A.viewBox "0 0 120 120", A.class "creature" ]
        (drawing index)


{-| The same creature inside another drawing, centred on a point.
-}
placed : { x : Float, y : Float, size : Float } -> Int -> Svg msg
placed { x, y, size } index =
    Svg.g
        [ A.style
            ("transform: translate("
                ++ String.fromFloat (x - size / 2)
                ++ "px, "
                ++ String.fromFloat (y - size / 2)
                ++ "px) scale("
                ++ String.fromFloat (size / 120)
                ++ ")"
            )
        , A.class "placed"
        ]
        [ Svg.g [ A.class "bob" ] (drawing index) ]


ink : String
ink =
    "#0b2545"


shape : String -> String -> Svg msg
shape color d =
    Svg.path [ A.fill color, A.d d ] []


line : String -> Float -> String -> Svg msg
line color width d =
    Svg.path
        [ A.fill "none"
        , A.stroke color
        , A.strokeWidth (String.fromFloat width)
        , A.strokeLinecap "round"
        , A.strokeLinejoin "round"
        , A.d d
        ]
        []


dot : String -> Float -> Float -> Float -> Svg msg
dot color x y r =
    Svg.circle [ A.fill color, A.cx (String.fromFloat x), A.cy (String.fromFloat y), A.r (String.fromFloat r) ] []


eye : Float -> Float -> Svg msg
eye x y =
    Svg.g [] [ dot ink x y 5, dot "#ffffff" (x + 1.6) (y - 1.8) 1.8 ]


wideEye : Float -> Float -> Svg msg
wideEye x y =
    Svg.g [] [ dot "#ffffff" x y 8.5, dot ink (x + 1.5) y 5, dot "#ffffff" (x + 3.2) (y - 1.8) 1.7 ]


drawing : Int -> List (Svg msg)
drawing index =
    case index of
        0 ->
            -- Goldfish
            [ shape "#ffb648" "M40 62C30 40 14 26 6 34c-5 8 6 18 9 27-5 9-14 20-8 28 9 7 25-8 33-27z"
            , shape "#ffb648" "M48 44C52 22 78 18 88 42z"
            , shape "#ff7f2a" "M30 62C40 34 78 28 104 54c7 7 7 11 0 17C78 97 42 92 30 62z"
            , shape "#ffd9a0" "M44 79C62 90 86 86 102 72 84 74 62 74 44 79z"
            , shape "#ffb648" "M60 64c-10 6-10 20 0 24 8-2 14-14 10-22z"
            , line "#e8641a" 3 "M78 44c-6 10-6 22 0 32"
            , wideEye 90 56
            , line ink 3 "M100 70c-3 1-5 1-8 0"
            ]

        1 ->
            -- Pufferfish
            [ shape "#e8a800" "M62 12l7 14H55zM90 22l-3 16-11-9zM108 44l-12 10-4-13zM34 22l14 7-11 9zM88 100l-14-6 11-9zM62 110l-7-14h14zM36 100l3-15 11 9z"
            , shape "#e8a800" "M30 62C16 48 6 46 4 54c0 5 5 6 6 9-2 4-6 6-4 11 5 6 15 0 24-12z"
            , dot "#ffd23f" 62 62 37
            , shape "#fff6d6" "M27 68a37 37 0 0 0 70 0c-20 10-50 10-70 0z"
            , shape "#e8a800" "M46 58c-12 0-16 12-10 18 8 1 14-8 10-18z"
            , dot "#e8a800" 52 38 4
            , dot "#e8a800" 66 33 3.5
            , dot "#e8a800" 60 46 3
            , wideEye 82 52
            , Svg.ellipse [ A.fill ink, A.cx "95", A.cy "67", A.rx "4", A.ry "5" ] []
            ]

        2 ->
            -- Octopus
            [ line "#7a45c9" 11 "M36 74c0 16-12 22-22 14"
            , line "#7a45c9" 11 "M84 74c0 16 12 22 22 14"
            , line "#9a63ea" 11 "M46 78c0 18-8 26-18 28"
            , line "#9a63ea" 11 "M74 78c0 18 8 26 18 28"
            , line "#7a45c9" 11 "M60 78v30"
            , shape "#9a63ea" "M26 48a34 34 0 0 1 68 0c0 16-6 22-8 34-14 8-38 8-52 0-2-12-8-18-8-34z"
            , dot "#c5a2ff" 44 28 5
            , dot "#c5a2ff" 56 22 3.5
            , wideEye 48 56
            , wideEye 72 56
            , line ink 3 "M54 72c4 4 8 4 12 0"
            ]

        3 ->
            -- Jellyfish
            [ line "#ff9ccf" 5 "M34 60c8 12-6 20 2 34"
            , line "#ffc4e3" 7 "M48 60c8 14-8 24 2 48"
            , line "#ffc4e3" 7 "M72 60c-8 14 8 24-2 48"
            , line "#ff9ccf" 5 "M86 60c-8 12 6 20-2 34"
            , line "#ff9ccf" 5 "M60 60c-6 14 6 22 0 36"
            , shape "#ff6fb5" "M16 58C14 10 106 10 104 58c-2 8-10 8-14 2-4 8-12 8-16 0-4 8-12 8-14 8s-10 0-14-8c-4 8-12 8-16 0-4 6-12 6-14-2z"
            , shape "#ffb3d9" "M30 40c4-12 14-18 26-19-10 5-16 12-18 22-3 3-8 1-8-3z"
            , eye 50 46
            , eye 72 46
            , line ink 3 "M57 54c3 3 5 3 8 0"
            ]

        4 ->
            -- Seahorse
            [ line "#f0932b" 13 "M58 76c2 16 4 30 18 28 12-3 8-18-2-14"
            , shape "#ffd88a" "M44 52C28 50 24 62 32 70c6 4 14 2 18-4z"
            , shape "#ffb02e" "M52 24c16-8 30 2 28 16-1 8-8 12-6 20 4 14-2 28-16 28-14-1-18-16-12-28 4-8 0-12-2-18-2-8 1-14 8-18z"
            , shape "#ffd88a" "M70 58c4 12 0 26-10 28 4-10 2-20 10-28z"
            , shape "#ffb02e" "M74 28l28 8c5 2 4 9-1 9l-28-1z"
            , shape "#f0932b" "M46 24l4-13 7 7 6-10 6 10 8-5-1 13z"
            , line "#f0932b" 3 "M50 60h10M49 69h12M51 78h10"
            , eye 68 33
            ]

        5 ->
            -- Sea turtle
            [ shape "#5fcf80" "M36 74C22 78 10 92 14 100c12 2 28-6 36-20z"
            , shape "#8ce0a0" "M88 52c4-16 26-18 28-2 1 14-14 20-30 16z"
            , shape "#8ce0a0" "M66 76c-2 14 8 30 20 32 6-10 0-26-8-34z"
            , shape "#1f8f62" "M12 68C16 32 78 18 94 62c2 8-2 14-10 16-24 6-46 6-64 0-6-2-9-5-8-10z"
            , shape "#36b37e" "M34 48l14-10 14 6 1 16-14 8-15-6zM68 42c8 3 14 9 17 17l-15 3-5-7zM20 60l10-6 2 12-10 6c-4-2-5-6-2-12zM52 72l14-7 14 4-2 6c-9 2-18 3-26 2z"
            , eye 102 48
            , line ink 2.5 "M112 55c-3 2-6 2-8 1"
            ]

        6 ->
            -- Manta ray
            [ line "#2c4a7c" 4 "M58 84c-2 12-10 18-20 26"
            , shape "#3f68a8" "M60 26c12 2 18 8 26 14 12 8 26 12 32 24-14-2-24 2-32 10-8 8-16 14-26 14S42 82 34 74C26 66 16 62 2 64c6-12 20-16 32-24 8-6 14-12 26-14z"
            , shape "#3f68a8" "M48 32c-4-8-3-14 1-18 4 4 6 9 6 16zM72 32c4-8 3-14-1-18-4 4-6 9-6 16z"
            , shape "#7ea6de" "M40 54c-8 0-14 3-18 6 8-1 14 1 20 6 3-4 2-10-2-12zM80 54c8 0 14 3 18 6-8-1-14 1-20 6-3-4-2-10 2-12z"
            , dot "#bcd6f7" 54 70 2.5
            , dot "#bcd6f7" 66 70 2.5
            , dot "#bcd6f7" 60 77 2.5
            , eye 48 42
            , eye 72 42
            , line ink 3 "M54 52c4 4 8 4 12 0"
            ]

        7 ->
            -- Whale shark
            [ shape "#33688f" "M24 58C16 46 12 28 4 26c-4 12 2 24 6 34-6 8-10 20-6 28 10-2 18-14 24-24z"
            , shape "#33688f" "M50 42c0-12 6-20 14-22 0 10 4 16 12 22z"
            , shape "#4688b8" "M20 60C38 36 84 30 108 46c10 7 10 20 0 27C84 88 40 84 20 60z"
            , shape "#e6f4fb" "M36 71c20 6 50 6 76-4-3 5-8 9-14 11-20 8-46 5-62-7z"
            , shape "#33688f" "M66 72c-4 10-12 18-22 20 0-10 4-18 12-23z"
            , dot "#d4ecf8" 42 56 2.8
            , dot "#d4ecf8" 54 50 2.8
            , dot "#d4ecf8" 56 62 2.8
            , dot "#d4ecf8" 68 46 2.8
            , dot "#d4ecf8" 70 58 2.8
            , dot "#d4ecf8" 82 48 2.8
            , dot "#d4ecf8" 32 62 2.2
            , eye 97 54
            , line ink 3 "M112 64c-6 2-10 2-16 1"
            ]

        8 ->
            -- Orca
            [ shape ink "M26 66C18 60 6 60 2 68c4 6 12 6 16 6-2 6-2 14 4 18 8-4 12-14 12-22z"
            , shape ink "M50 40C48 24 54 10 66 6c0 14 4 24 12 32z"
            , shape ink "M22 70C36 38 84 26 108 48c10 10 8 22-2 28-26 14-62 14-84-6z"
            , shape "#ffffff" "M50 82c22 0 36-14 60-16 0 5-2 8-6 10-16 9-36 11-54 6z"
            , shape "#ffffff" "M80 42c8-3 16 0 18 5-6 4-15 3-18-5z"
            , shape "#8fb6d9" "M52 46c8-6 18-6 24-4-6 6-16 8-24 4z"
            , shape ink "M66 74c0 12-6 22-16 26-3-10 0-20 6-28z"
            , dot "#ffffff" 98 56 4.2
            , dot ink 98.8 56 2.6
            ]

        9 ->
            -- Crab
            [ line "#c93a28" 6 "M34 82l-14 10M38 90l-10 14M86 82l14 10M82 90l10 14"
            , line "#c93a28" 7 "M32 66C20 62 16 54 18 44M88 66c12-4 16-12 14-22"
            , shape "#f2543d" "M18 48C4 44 2 26 14 18l4 12 10-10c8 10 4 26-10 28zM102 48c14-4 16-22 4-30l-4 12-10-10c-8 10-4 26 10 28z"
            , line "#c93a28" 5 "M50 54V40M70 54V40"
            , shape "#f2543d" "M26 74c0-16 14-24 34-24s34 8 34 24c0 14-16 24-34 24S26 88 26 74z"
            , shape "#ff8a73" "M36 66c4-7 12-10 20-10-6 4-10 8-12 13-4 2-9 1-8-3z"
            , wideEye 50 36
            , wideEye 70 36
            , line ink 3 "M50 80c6 6 14 6 20 0"
            ]

        10 ->
            -- Sea star
            [ Svg.path [ A.fill "#ff7a59", A.stroke "#ff7a59", A.strokeWidth "16", A.strokeLinejoin "round", A.d "M60 18l12 28 30 3-23 20 7 30-26-16-26 16 7-30-23-20 30-3z" ] []
            , dot "#ffc2ae" 60 22 3.5
            , dot "#ffc2ae" 60 34 3
            , dot "#ffc2ae" 97 51 3.5
            , dot "#ffc2ae" 23 51 3.5
            , dot "#ffc2ae" 84 96 3.5
            , dot "#ffc2ae" 36 96 3.5
            , wideEye 50 58
            , wideEye 70 58
            , line ink 3 "M53 73c5 5 9 5 14 0"
            ]

        11 ->
            -- Axolotl
            [ line "#e0487f" 7 "M28 48C16 42 10 34 8 26M26 58C14 58 8 54 2 50M28 68c-10 4-16 6-22 6M92 48c12-6 18-14 20-22M94 58c12 0 18-4 24-8M92 68c10 4 16 6 22 6"
            , shape "#f9a8c9" "M40 82c-4 14 4 28 20 28s24-14 20-28z"
            , shape "#ffc3da" "M22 58c0-20 16-30 38-30s38 10 38 30-16 32-38 32-38-12-38-32z"
            , dot "#ff8fb5" 38 68 6
            , dot "#ff8fb5" 82 68 6
            , eye 42 56
            , eye 78 56
            , line ink 3 "M48 67c8 7 16 7 24 0"
            ]

        12 ->
            -- Sea otter
            [ shape "#6f4a35" "M30 74c-6 18 8 36 30 36s36-18 30-36z"
            , dot "#6f4a35" 30 34 9
            , dot "#6f4a35" 90 34 9
            , shape "#8a5f45" "M22 52c0-22 16-34 38-34s38 12 38 34-16 34-38 34-38-12-38-34z"
            , shape "#e9cfae" "M34 60c0-12 12-16 26-16s26 4 26 16-10 22-26 22-26-10-26-22z"
            , eye 44 46
            , eye 76 46
            , shape ink "M52 54c0-4 16-4 16 0s-5 8-8 8-8-4-8-8z"
            , line ink 2.5 "M60 62v5c-3 5-8 5-11 2M60 67c3 5 8 5 11 2"
            , line "#6f4a35" 2 "M38 62l-12-2M38 67l-11 3M82 62l12-2M82 67l11 3"
            , shape "#ff9f7a" "M42 100c0-14 36-14 36 0-6 8-30 8-36 0z"
            , line "#e0714b" 2.5 "M52 92l2 12M60 90v15M68 92l-2 12"
            , dot "#8a5f45" 40 96 7
            , dot "#8a5f45" 80 96 7
            ]

        13 ->
            -- Penguin
            [ shape "#ff9f1c" "M40 104c-8 0-14 4-14 8h26l2-8zM80 104c8 0 14 4 14 8H68l-2-8z"
            , shape "#14305a" "M28 56C14 66 8 82 12 92c10-2 18-12 22-22zM92 56c14 10 20 26 16 36-10-2-18-12-22-22z"
            , shape "#1c3f73" "M60 8c22 0 32 16 34 40 2 30-6 60-34 60S24 78 26 48C28 24 38 8 60 8z"
            , shape "#ffffff" "M60 40c-8-12-26-8-24 8 1 6 4 8 3 16-4 24 4 38 21 38s25-14 21-38c-1-8 2-10 3-16 2-16-16-20-24-8z"
            , eye 48 44
            , eye 72 44
            , shape "#ff9f1c" "M50 54c4-5 16-5 20 0-4 8-16 8-20 0z"
            , dot "#ffb8a8" 42 56 4
            , dot "#ffb8a8" 78 56 4
            ]

        14 ->
            -- Narwhal
            [ line "#ffd23f" 6 "M98 44l18-32"
            , line "#e0a800" 2.5 "M101 32l8 3M106 24l7 3"
            , shape "#6d9cc4" "M24 74C14 62 6 58 2 64c0 8 6 10 10 12-4 6-6 14 0 18 10 0 14-10 18-16z"
            , shape "#94c1e6" "M20 76C30 44 72 28 100 44c14 9 14 28 0 38C76 98 36 98 20 76z"
            , shape "#eaf5fd" "M34 86c22 4 50 2 74-14-2 5-5 8-8 10-18 12-46 14-66 4z"
            , shape "#6d9cc4" "M64 82c-2 10-10 18-20 20-2-10 4-18 12-22z"
            , dot "#6d9cc4" 48 58 3.5
            , dot "#6d9cc4" 60 50 3
            , dot "#6d9cc4" 58 63 2.5
            , dot "#6d9cc4" 72 48 2.5
            , eye 90 60
            , line ink 3 "M106 70c-4 3-8 3-12 1"
            ]

        _ ->
            -- Anglerfish
            [ line "#155e63" 4 "M56 34C58 10 88 4 98 20"
            , dot "#fff3b0" 100 25 9
            , dot "#ffd23f" 100 25 6
            , shape "#155e63" "M28 66C18 48 8 44 4 50c0 8 6 10 8 16-2 6-8 10-6 18 8 4 18-4 24-14z"
            , shape "#1f8288" "M22 66c4-26 30-40 56-32 18 6 26 20 26 32 0 22-18 36-42 36S20 86 22 66z"
            , shape "#0b2545" "M60 74c14 2 30 0 44-10 2 18-10 32-26 34-14-2-20-12-18-24z"
            , shape "#ffffff" "M64 75l5 11 5-10zM76 76l5 11 5-12zM88 74l4 10 5-13zM70 95l4-10 6 12zM84 96l3-10 6 6z"
            , shape "#155e63" "M44 66c-12 2-14 14-6 20 8-1 12-12 6-20z"
            , wideEye 80 54
            ]
