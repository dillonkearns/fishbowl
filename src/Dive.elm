module Dive exposing (Plan, clickMs, dropMs, dropSounds, ease, floor, metre, search, searchSounds, surface, track)

{-| When everything happens in a dive, and in the search with the flashlight that
follows. Each phone runs through it by itself, from the moment it heard.

Distances are in the drawing's own units, where the sea starts at `surface` and
ends at `floor`.

-}

import Sounds exposing (Sound(..))


surface : Float
surface =
    216


floor : Float
floor =
    738


metre : Float
metre =
    5


{-| From the boat to where they stop.
-}
dropMs : Float
dropMs =
    1700


{-| The lights go out, and then the flashlight clicks on.
-}
clickMs : Float
clickMs =
    1100


{-| `reach` is how far the light goes and `turn` where it points: 0 is up and
-180 is down. `end` is when the lights are all back on.
-}
type alias Plan =
    { reach : List ( Float, Float )
    , turn : List ( Float, Float )
    , wrong : Maybe { nope : Float, again : Float }

    -- They were right there all along, and somebody has just noticed.
    , wait : Maybe Float
    , found : Float
    , out : Float
    , end : Float
    }


{-| The light travels away from the diver until it lands on whoever is hiding.
Which way it has to go settles one team's point, and how far settles the other's.
-}
search : { dive : Int, at : Int, up : Bool } -> Plan
search { dive, at, up } =
    let
        y =
            surface + metre * toFloat dive

        gap =
            toFloat (abs (dive - at)) * metre

        edge isUp =
            if isUp then
                y - surface - 14

            else
                floor - y - 4

        facing isUp =
            if isUp then
                0

            else
                -180

        travel distance =
            500 + 5 * distance
    in
    if abs (dive - at) <= 3 then
        let
            far =
                min 150 (edge up)

            found =
                clickMs + 1650
        in
        { reach = [ ( clickMs, 0 ), ( clickMs + 900, far ), ( clickMs + 1250, far ), ( found, 88 ) ]
        , turn = [ ( clickMs, facing up ), ( clickMs + 1250, facing up ), ( found, -90 + 5 * toFloat (dive - at) ) ]
        , wrong = Nothing
        , wait = Just (clickMs + 1250)
        , found = found
        , out = found + 1450
        , end = found + 2150
        }

    else if up == (at < dive) then
        let
            found =
                clickMs + travel gap
        in
        { reach = [ ( clickMs, 0 ), ( found, gap + 36 ) ]
        , turn = [ ( clickMs, facing up ) ]
        , wrong = Nothing
        , wait = Nothing
        , found = found
        , out = found + 1500
        , end = found + 2200
        }

    else
        let
            far =
                clickMs + travel (edge up)

            nope =
                far + 450

            again =
                nope + 750

            found =
                again + travel gap
        in
        { reach = [ ( clickMs, 0 ), ( far, edge up ), ( nope, edge up ), ( nope + 300, 0 ), ( again, 0 ), ( found, gap + 36 ) ]
        , turn = [ ( clickMs, facing up ), ( nope + 250, facing up ), ( again - 50, facing (not up) ) ]
        , wrong = Just { nope = nope, again = again }
        , wait = Nothing
        , found = found
        , out = found + 1500
        , end = found + 2200
        }


{-| Where something has got to, from where it should be at certain moments.
-}
track : List ( Float, Float ) -> Float -> Float
track moments t =
    case moments of
        ( start, from ) :: ( stop, to ) :: rest ->
            if t <= start then
                from

            else if t < stop then
                from + (to - from) * ease ((t - start) / (stop - start))

            else
                track (( stop, to ) :: rest) t

        [ ( _, only ) ] ->
            only

        [] ->
            0


ease : Float -> Float
ease along =
    let
        p =
            clamp 0 1 along
    in
    p * p * (3 - 2 * p)



-- SOUNDS


dropSounds : { before : Float, now : Float } -> List Sound
dropSounds =
    due [ ( 180, Plunge ) ]


searchSounds : { dive : Int, at : Int, up : Bool } -> { before : Float, now : Float } -> List Sound
searchSounds dived =
    let
        plan =
            search dived
    in
    due
        (( clickMs, Click )
            :: (case plan.wrong of
                    Just { nope, again } ->
                        [ ( nope, Nope ), ( again, Click ) ]

                    Nothing ->
                        []
               )
            ++ [ ( plan.found, Found { perfect = plan.wait /= Nothing } ) ]
        )


due : List ( Float, Sound ) -> { before : Float, now : Float } -> List Sound
due cues { before, now } =
    List.filter (\( when, _ ) -> before < when && when <= now) cues |> List.map Tuple.second
