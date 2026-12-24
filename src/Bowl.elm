module Bowl exposing (view, withTeam)

{-| The fishbowl. Water shows how much time is left (or how many words are
written), and there is one bubble in it for every word.
-}

import Creature
import Hats exposing (Look)
import Html exposing (Html)
import Svg exposing (Svg)
import Svg.Attributes as A


type alias Bowl =
    { level : Float
    , bubbles : Int
    , mostBubbles : Int
    , creatures : List Look
    }


glass : String
glass =
    "M92 40C38 80 16 146 28 218c14 82 66 134 114 138h116c48-4 100-56 114-138 12-72-10-138-64-178z"


bottom : Float
bottom =
    350


view : Bowl -> Html msg
view bowl =
    draw bowl (List.indexedMap (swimmer (List.length bowl.creatures)) bowl.creatures)


{-| The bowl during a turn: whoever is giving clues in the middle, with the
people guessing around them. `creatures` holds the ones guessing.
-}
withTeam : Look -> Bowl -> Html msg
withTeam giver bowl =
    draw bowl (List.indexedMap teammate (List.take 4 bowl.creatures) ++ [ { creature = giver, size = 150, dx = 0, dy = -14 } ])


type alias Swimmer =
    { creature : Look
    , size : Float
    , dx : Float
    , dy : Float
    }


draw : Bowl -> List Swimmer -> Html msg
draw bowl swimmers =
    let
        level =
            clamp 0 1 bowl.level

        surface =
            bottom - level * 268
    in
    Svg.svg [ A.viewBox "0 0 400 372", A.class "bowl" ]
        [ Svg.defs [] [ Svg.clipPath [ A.id "glass" ] [ Svg.path [ A.d glass ] [] ] ]
        , Svg.path [ A.d glass, A.fill "#effcfd" ] []
        , Svg.g [ A.clipPath "url(#glass)" ]
            [ Svg.g [ A.class "water", A.style ("transform: translateY(" ++ String.fromFloat surface ++ "px)") ]
                [ wave "#7fd0ee" "wave slow" -9
                , wave "#1f8fcb" "wave" 0
                ]
            , Svg.path [ A.fill "#46b36b", A.d "M84 372c-12-40 12-52 2-88 20 24 8 52 20 88zM112 372c-6-26 10-36 6-58 14 18 6 38 14 58zM300 372c-2-34 18-46 10-76 18 24 8 46 12 76z" ] []
            , Svg.path [ A.fill "#ffdf8a", A.d "M0 372v-30c40-14 80 4 122-4 50-10 86-8 130 2 50 10 96-10 148 2v30z" ] []
            , Svg.g [] (List.range 0 (bowl.mostBubbles - 1) |> List.map (\i -> bubble surface (i < bowl.bubbles) i))
            , Svg.g [] (List.map (swim surface) swimmers)
            ]
        , Svg.path [ A.fill "none", A.stroke "#ffffff", A.strokeWidth "8", A.strokeOpacity "0.6", A.strokeLinecap "round", A.d "M62 118c-16 30-20 66-12 98M56 240c2 8 5 16 9 23" ] []
        , Svg.rect [ A.x "78", A.y "26", A.width "244", A.height "20", A.rx "10", A.fill "#ffffff" ] []
        ]


wave : String -> String -> Float -> Svg msg
wave color class y =
    Svg.g [ A.style ("transform: translateY(" ++ String.fromFloat y ++ "px)") ]
        [ Svg.path
            [ A.class class
            , A.fill color
            , A.d "M-200 0c33-14 67-14 100 0s67 14 100 0 67-14 100 0 67 14 100 0 67-14 100 0 67 14 100 0 67-14 100 0 67 14 100 0v420H-200z"
            ]
            []
        ]


swimmer : Int -> Int -> Look -> Swimmer
swimmer count index creature =
    let
        size =
            case count of
                1 ->
                    154

                2 ->
                    124

                3 ->
                    110

                _ ->
                    94

        ( dx, dy ) =
            if count == 1 then
                ( 0, 0 )

            else
                case modBy 5 index of
                    0 ->
                        ( -72, -26 )

                    1 ->
                        ( 74, -44 )

                    2 ->
                        ( 14, 36 )

                    3 ->
                        ( -92, 58 )

                    _ ->
                        ( 96, 50 )
    in
    { creature = creature, size = size, dx = dx, dy = dy }


teammate : Int -> Look -> Swimmer
teammate index creature =
    let
        ( dx, dy ) =
            case index of
                0 ->
                    ( -106, 50 )

                1 ->
                    ( 106, 40 )

                2 ->
                    ( -100, -52 )

                _ ->
                    ( 100, -60 )
    in
    { creature = creature, size = 84, dx = dx, dy = dy }


{-| Mid-water while there is some, then settled on the sand. The glass curves
in towards the bottom, so anyone near the side drifts in as they sink.
-}
swim : Float -> Swimmer -> Svg msg
swim surface { creature, size, dx, dy } =
    let
        y =
            min (bottom - size * 0.36 - abs dx * 0.14) (surface + max (size * 0.42) ((bottom - surface) * 0.48) + dy)

        room =
            max 0 (sqrt (max 0 (172 * 172 - (y - 200) * (y - 200))) - size * 0.45)
    in
    Creature.placed { x = 200 + clamp -room room dx, y = y, size = size } creature


bubble : Float -> Bool -> Int -> Svg msg
bubble surface present index =
    let
        spread step offset =
            let
                value =
                    toFloat index * step + offset
            in
            value - toFloat (floor value)

        radius =
            9 + 5 * spread 0.754877 0.2

        room =
            max 30 (bottom - 14 - surface - 16)

        y =
            bottom - 14 - spread 0.56984 0.15 * room

        halfWidth =
            sqrt (max 2500 (172 * 172 - (y - 200) * (y - 200))) - 26

        x =
            200 + (spread 0.618034 0.3 * 2 - 1) * halfWidth
    in
    Svg.g [ A.class "float", A.style ("transform: translate(" ++ String.fromFloat x ++ "px, " ++ String.fromFloat y ++ "px)") ]
        [ Svg.g
            [ A.class
                (if present then
                    "bubble"

                 else
                    "bubble popped"
                )
            ]
            [ Svg.circle [ A.r (String.fromFloat radius), A.fill "#dff6ff", A.fillOpacity "0.9" ] []
            , Svg.circle [ A.r (String.fromFloat (radius * 0.26)), A.cx (String.fromFloat (radius * -0.35)), A.cy (String.fromFloat (radius * -0.35)), A.fill "#ffffff" ] []
            ]
        ]
