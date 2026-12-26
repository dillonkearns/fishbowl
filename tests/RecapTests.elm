module RecapTests exposing (suite)

import Dict
import Expect
import Game exposing (Action(..), Phase(..), Room, Stage(..))
import Intro
import Recap
import Test exposing (Test, describe, test)


teams : List String
teams =
    [ "Coral", "Lagoon", "Kelp" ]


line : List Int -> List Int -> ( String, String )
line was now =
    Recap.news (\team -> List.drop team teams |> List.head |> Maybe.withDefault "") { was = was, now = now }
        |> (\{ headline, detail } -> ( headline, detail ))


suite : Test
suite =
    describe "The moments between turns"
        [ describe "What the race says happened"
            [ test "coming from behind to lead" <|
                \_ -> line [ 5, 3 ] [ 5, 7 ] |> Expect.equal ( "Lagoon takes the lead", "2 ahead of Coral" )
            , test "the first points of the game" <|
                \_ -> line [ 0, 0 ] [ 3, 0 ] |> Expect.equal ( "Coral takes the lead", "3 ahead of Lagoon" )
            , test "drawing level" <|
                \_ -> line [ 5, 3 ] [ 5, 5 ] |> Expect.equal ( "Lagoon draws level", "5 each" )
            , test "stretching a lead" <|
                \_ -> line [ 5, 3 ] [ 9, 3 ] |> Expect.equal ( "Coral pulls away", "6 ahead of Lagoon" )
            , test "closing in" <|
                \_ -> line [ 9, 3 ] [ 9, 7 ] |> Expect.equal ( "Lagoon closes in", "2 behind Coral" )
            , test "passing somebody, but not the leader" <|
                \_ -> line [ 9, 3, 2 ] [ 9, 3, 5 ] |> Expect.equal ( "Kelp passes Lagoon", "4 behind Coral" )
            , test "a turn with nothing in it" <|
                \_ -> line [ 9, 3 ] [ 9, 3 ] |> Expect.equal ( "Coral still leads", "6 ahead of Lagoon" )
            , test "nothing yet, for anybody" <|
                \_ -> line [ 0, 0 ] [ 0, 0 ] |> Expect.equal ( "Nobody's moved yet", "" )
            , test "a breakaway from a tie at the top" <|
                \_ -> line [ 4, 4 ] [ 5, 4 ] |> Expect.equal ( "Coral takes the lead", "1 ahead of Lagoon" )
            ]
        , describe "The race"
            [ test "goes one point at a time, and ends on the real score" <|
                \_ ->
                    shownDuring { was = [ 5, 3 ], now = [ 5, 7 ] }
                        |> Expect.equal [ [ 5, 3 ], [ 5, 4 ], [ 5, 5 ], [ 5, 6 ], [ 5, 7 ] ]
            , test "holds its breath before a team goes in front" <|
                \_ ->
                    let
                        gaps scores =
                            Recap.arrivals scores |> (\times -> List.map2 (-) (List.drop 1 times) times)
                    in
                    case gaps { was = [ 5, 3 ], now = [ 5, 7 ] } of
                        [ first, second, third ] ->
                            ( second > first, first == third ) |> Expect.equal ( True, True )

                        other ->
                            Expect.fail (String.join " " (List.map String.fromInt other))
            , test "a big turn doesn't take forever" <|
                \_ -> Recap.arrivals { was = [ 0, 9 ], now = [ 20, 9 ] } |> List.maximum |> Maybe.withDefault 0 |> Expect.lessThan 8000
            , test "zooms in, so that one point can always be seen" <|
                \_ ->
                    let
                        at =
                            Recap.closeUp { was = [ 51, 48 ], now = [ 51, 53 ] } |> .at
                    in
                    (at 52 - at 51) |> Expect.greaterThan 0.09
            , test "keeps every boat on the water" <|
                \_ ->
                    [ ( [ 0, 0 ], [ 0, 0 ] ), ( [ 40, 2 ], [ 40, 9 ] ), ( [ 7, 7 ], [ 19, 7 ] ), ( [ 3, 0 ], [ 3, -1 ] ) ]
                        |> List.concatMap (\( was, now ) -> List.map (Recap.closeUp { was = was, now = now }).at (was ++ now))
                        |> List.all (\at -> at >= 0 && at <= 1)
                        |> Expect.equal True
            ]
        , describe "The walk-up"
            [ test "somebody's first turn" <|
                \_ -> introOf 2 (playing identity) |> Expect.equal (Just "First turn. No mistakes so far")
            , test "is always about something that happened, and never says a word from the bowl" <|
                \_ ->
                    playing (\g -> { g | solved = List.map (solvedBy 2) [ 1, 2, 3 ] })
                        |> hadTurns 2 1
                        |> introOf 2
                        |> Expect.equal (Just "Got 3 words last time")
            , test "mentions the dare they slipped on" <|
                \_ ->
                    playing (\g -> { g | taken = [ dare False ] })
                        |> hadTurns 2 1
                        |> introOf 2
                        |> Expect.equal (Just "Last dare: “Talk like a pirate”. It didn't last")
            , test "says nothing unkind after a turn without a word" <|
                \_ -> playing identity |> hadTurns 2 1 |> introOf 2 |> Expect.equal (Just "Back for another go")
            ]
        ]


shownDuring : { was : List Int, now : List Int } -> List (List Int)
shownDuring scores =
    List.range 0 200
        |> List.map (\i -> Recap.shownAt (i * 50) scores)
        |> List.foldl
            (\shown all ->
                if List.head all == Just shown then
                    all

                else
                    shown :: all
            )
            []
        |> List.reverse


introOf : Int -> Room -> Maybe String
introOf player room =
    case room.phase of
        Playing game ->
            Dict.get player room.players |> Maybe.map (\person -> Intro.fact player person game)

        _ ->
            Nothing


hadTurns : Int -> Int -> Room -> Room
hadTurns player turns room =
    { room | players = Dict.update player (Maybe.map (\p -> { p | cluesGiven = turns })) room.players }


solvedBy : Int -> Int -> Game.Solved
solvedBy player word =
    { word = word, team = 1, round = 1, turn = 2, by = Just player, ms = Just 9000, into = Nothing, left = Nothing }


dare : Bool -> Game.Taken
dare kept =
    { dare = "Talk like a pirate", points = 2, from = 0, team = 1, player = Just 2, turn = 2, round = 1, kept = Just kept }


{-| Dillon 1 is Coral and Maya 2 is Lagoon.
-}
playing : (Game.Game -> Game.Game) -> Room
playing change =
    let
        at =
            Game.apply { now = 0, session = "host", hostHere = True, here = [] }

        room =
            Game.newRoom { code = "ABCD", now = 0, session = "host" }
                |> at (Join "Dillon" 0)
                |> at (Join "Maya" 1)
                |> at (SetWordsPerPlayer 1)
                |> at (SetWord 1 0 "Lighthouse")
                |> at (SetWord 2 0 "Truck")
                |> at StartGame
    in
    case room.phase of
        Playing game ->
            { room | phase = Playing (change game) }

        _ ->
            room
