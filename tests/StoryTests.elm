module StoryTests exposing (suite)

{-| How a game went for the teams: the points over time, what is worth saying
about it at the end, and what a team still needs before then.
-}

import Expect
import Standing
import Story
import Test exposing (Test, describe, test)


{-| Every word a team got, one entry each: turn, round, team, how many.
-}
solves : List ( Int, Int, ( Int, Int ) ) -> List { turn : Int, round : Int, team : Int }
solves =
    List.concatMap (\( turn, round, ( team, count ) ) -> List.repeat count { turn = turn, round = round, team = team })


history : Int -> List ( Int, Int ) -> List ( Int, Int, ( Int, Int ) ) -> List Story.Point
history taken corrections entries =
    Story.history { teams = 2, turns = taken, corrections = corrections, solved = solves entries }


{-| Points for two teams taking turns.
-}
turns : List Int -> List Story.Point
turns counts =
    List.indexedMap (\i count -> ( i + 1, 1, ( modBy 2 i, count ) )) counts |> history (List.length counts) []


says : List Story.Point -> List String
says =
    Story.notes [ "Coral", "Lagoon" ]


row : String -> Int -> Standing.Row
row name total =
    { name = name, total = total, gained = 0, up = False, ledBefore = False }


up : Standing.Row -> Standing.Row
up it =
    { it | up = True }


plenty : { wordsLeft : Int, later : Int }
plenty =
    { wordsLeft = 10, later = 40 }


suite : Test
suite =
    describe "How it went for the teams"
        [ describe "Points over time"
            [ test "starts at nothing and adds up, a turn at a time" <|
                \_ -> turns [ 3, 2, 1 ] |> List.map .totals |> Expect.equal [ [ 0, 0 ], [ 3, 0 ], [ 3, 2 ], [ 4, 2 ] ]
            , test "a turn with nothing in it still took its turn" <|
                \_ -> turns [ 3, 0, 1 ] |> List.map .totals |> Expect.equal [ [ 0, 0 ], [ 3, 0 ], [ 3, 0 ], [ 4, 0 ] ]
            , test "a turn that runs into the next round is in both" <|
                \_ ->
                    history 2 [] [ ( 1, 1, ( 0, 3 ) ), ( 1, 2, ( 0, 1 ) ), ( 2, 2, ( 1, 2 ) ) ]
                        |> List.map (\point -> ( point.round, point.totals ))
                        |> Expect.equal [ ( 1, [ 0, 0 ] ), ( 1, [ 3, 0 ] ), ( 2, [ 4, 0 ] ), ( 2, [ 4, 2 ] ) ]
            , test "ends on the final score, with the host's fixes in it" <|
                \_ -> history 1 [ ( 1, 2 ) ] [ ( 1, 1, ( 0, 3 ) ) ] |> List.reverse |> List.head |> Maybe.map .totals |> Expect.equal (Just [ 3, 2 ])
            ]
        , describe "At the end"
            [ test "zig-zagging" <|
                \_ -> turns [ 3, 5, 4, 5, 6 ] |> says |> List.member "The lead changed hands 4 times" |> Expect.equal True
            , test "drawing level isn't losing the lead" <|
                \_ -> turns [ 3, 3, 2, 2, 2 ] |> says |> List.filter (String.contains "lead changed") |> Expect.equal []
            , test "a comeback" <|
                \_ -> turns [ 8, 1, 0, 4, 0, 6 ] |> says |> List.member "Lagoon came back from 7 behind" |> Expect.equal True
            , test "in front all the way" <|
                \_ -> turns [ 5, 1, 4, 2, 4, 1 ] |> says |> List.member "Coral led from start to finish" |> Expect.equal True
            , test "a close one" <|
                \_ -> turns [ 5, 6 ] |> says |> List.member "Just 1 point in it" |> Expect.equal True
            , test "the team that lost had the best turn" <|
                \_ -> turns [ 5, 7, 5, 0, 5, 1 ] |> says |> List.member "Lagoon had the best turn, with 7 points" |> Expect.equal True
            , test "the best turn has to be the only one" <|
                \_ -> turns [ 7, 7, 5, 0 ] |> says |> List.filter (String.contains "best turn") |> Expect.equal []
            , test "never more than three" <|
                \_ -> turns [ 6, 9, 5, 5, 2, 0, 2 ] |> says |> List.length |> Expect.atMost 3
            , test "nothing to say about nothing" <|
                \_ -> turns [ 0, 0 ] |> says |> Expect.equal []
            ]
        , describe "What a team still needs"
            [ test "to catch up" <|
                \_ -> Standing.headline plenty [ row "Coral" 9, up (row "Lagoon" 5) ] |> Expect.equal (Just "Lagoon needs 4 to catch up")
            , test "with more teams, the next one to catch" <|
                \_ -> Standing.headline plenty [ row "Coral" 9, up (row "Lagoon" 2), row "Kelp" 5 ] |> Expect.equal (Just "Lagoon needs 3 to catch Kelp")
            , test "nothing once it's out of reach" <|
                \_ -> Standing.headline { wordsLeft = 3, later = 0 } [ row "Coral" 9, up (row "Lagoon" 5) ] |> Expect.equal Nothing
            , test "or when the others can't catch the team that's up" <|
                \_ -> Standing.headline { wordsLeft = 3, later = 0 } [ up (row "Coral" 9), row "Lagoon" 5 ] |> Expect.equal Nothing
            , test "taking the lead back" <|
                \_ ->
                    Standing.headline plenty [ row "Coral" 9, { name = "Lagoon", total = 10, gained = 4, up = False, ledBefore = True } ]
                        |> Expect.equal (Just "Lagoon takes the lead back")
            , test "the last few words" <|
                \_ -> Standing.headline { wordsLeft = 5, later = 0 } [ up (row "Coral" 12), row "Lagoon" 13 ] |> Expect.equal (Just "Coral needs 4 of the last 5 to win")
            , test "level with a few to go" <|
                \_ -> Standing.headline { wordsLeft = 5, later = 0 } [ up (row "Coral" 12), row "Lagoon" 12 ] |> Expect.equal (Just "Coral needs 3 of the last 5 to win")
            , test "every one of them" <|
                \_ -> Standing.headline { wordsLeft = 3, later = 0 } [ up (row "Coral" 12), row "Lagoon" 14 ] |> Expect.equal (Just "Coral needs all of the last 3 to win")
            , test "the very last word" <|
                \_ -> Standing.headline { wordsLeft = 1, later = 0 } [ up (row "Coral" 12), row "Lagoon" 12 ] |> Expect.equal (Just "Coral needs the last word to win")
            , test "only a tie left to play for" <|
                \_ -> Standing.headline { wordsLeft = 3, later = 0 } [ up (row "Coral" 12), row "Lagoon" 15 ] |> Expect.equal (Just "Coral needs all of the last 3 to tie")
            , test "not while there are lots of words" <|
                \_ -> Standing.headline { wordsLeft = 20, later = 0 } [ up (row "Coral" 12), row "Lagoon" 13 ] |> Expect.equal (Just "Coral needs 1 to catch up")
            ]
        ]
