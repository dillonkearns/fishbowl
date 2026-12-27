module CaughtTests exposing (suite)

{-| What the shared screen says when somebody's answer is guessed, from the
facts of a game written out by hand.
-}

import Caught
import Dict
import Expect
import Test exposing (Test, describe, test)
import Things


{-| Dillon 1, Maya 2, Sam 3 and Grandma 4. Each round is who wrote an answer and
who guessed it, in the order they were guessed, with 0 for not yet. The last
guess of the last round is the one on the screen.
-}
says : List (List ( Int, Int )) -> Maybe String
says rounds =
    saysWith (points rounds) rounds


saysWith : Dict.Dict Int Int -> List (List ( Int, Int )) -> Maybe String
saysWith scores rounds =
    let
        log =
            List.indexedMap reads rounds |> List.concat

        latest =
            List.reverse rounds |> List.head |> Maybe.withDefault [] |> List.filter (\( _, guesser ) -> guesser /= 0) |> List.length
    in
    Caught.fact (Just 5)
        (Dict.fromList [ ( 1, { name = "Dillon" } ), ( 2, { name = "Maya" } ), ( 3, { name = "Sam" } ), ( 4, { name = "Grandma" } ), ( 5, { name = "Joe" } ) ])
        { round = List.length rounds, points = scores, log = log }
        latest


reads : Int -> List ( Int, Int ) -> List Things.Read
reads round =
    List.indexedMap
        (\i ( by, guesser ) ->
            if guesser == 0 then
                { round = round + 1, card = i + 1, by = by, guessedBy = Nothing, place = 0, text = Nothing, judge = False }

            else
                { round = round + 1, card = i + 1, by = by, guessedBy = Just guesser, place = i + 1, text = Nothing, judge = False }
        )


points : List (List ( Int, Int )) -> Dict.Dict Int Int
points =
    List.concat >> List.foldl (\( _, guesser ) -> Dict.update guesser (Maybe.withDefault 0 >> (+) 1 >> Just)) Dict.empty >> Dict.remove 0


{-| So that a test about something else isn't about who is winning.
-}
noScores : List (List ( Int, Int )) -> Maybe String
noScores =
    saysWith Dict.empty


suite : Test
suite =
    describe "What to say when an answer is guessed"
        [ test "nothing about an ordinary guess" <|
            \_ -> says [ [ ( 1, 4 ), ( 2, 0 ), ( 3, 0 ), ( 4, 0 ) ] ] |> Expect.equal Nothing
        , test "somebody catches whoever has the crown, but only the first time" <|
            \_ ->
                Expect.all
                    [ \_ -> noScores [ [ ( 5, 4 ), ( 2, 0 ), ( 3, 0 ) ] ] |> Expect.equal (Just "Grandma caught the champ")
                    , \_ -> noScores [ [ ( 5, 4 ), ( 2, 0 ), ( 3, 0 ) ], [ ( 5, 3 ), ( 2, 0 ), ( 4, 0 ) ] ] |> Expect.notEqual (Just "Sam caught the champ")
                    ]
                    ()
        , test "somebody takes the lead" <|
            \_ -> says [ [ ( 1, 4 ), ( 2, 3 ), ( 3, 4 ), ( 4, 0 ) ] ] |> Expect.equal (Just "Grandma takes the lead")
        , test "the first point of the game isn't a lead worth mentioning" <|
            \_ -> says [ [ ( 1, 4 ), ( 2, 0 ), ( 3, 0 ) ] ] |> Expect.equal Nothing
        , test "getting further ahead isn't taking the lead" <|
            \_ -> says [ [ ( 1, 4 ), ( 2, 4 ), ( 3, 0 ), ( 4, 0 ) ] ] |> Expect.equal Nothing
        , test "revenge" <|
            \_ -> noScores [ [ ( 4, 1 ), ( 2, 3 ), ( 3, 2 ) ], [ ( 1, 4 ), ( 2, 0 ), ( 3, 0 ) ] ] |> Expect.equal (Just "Grandma gets Dillon back")
        , test "three in a row" <|
            \_ -> noScores [ [ ( 1, 4 ), ( 2, 4 ), ( 3, 4 ), ( 4, 0 ) ] ] |> Expect.equal (Just "3 in a row for Grandma")
        , test "a run stops when somebody else gets one" <|
            \_ -> noScores [ [ ( 1, 4 ), ( 2, 4 ), ( 4, 2 ), ( 3, 4 ), ( 5, 0 ) ] ] |> Expect.equal Nothing
        , test "the same two again" <|
            \_ -> noScores [ [ ( 1, 4 ), ( 2, 3 ) ], [ ( 2, 3 ), ( 1, 4 ), ( 3, 0 ) ] ] |> Expect.equal (Just "Grandma caught Dillon last round too")
        , test "and again" <|
            \_ -> noScores [ [ ( 1, 4 ), ( 2, 3 ) ], [ ( 1, 4 ), ( 2, 3 ) ], [ ( 1, 4 ), ( 2, 0 ) ] ] |> Expect.equal (Just "That's 3 times Grandma has caught Dillon")
        , test "somebody who has always got away with it" <|
            \_ -> noScores [ [ ( 1, 4 ), ( 3, 0 ) ], [ ( 1, 2 ), ( 3, 4 ), ( 2, 0 ) ] ] |> Expect.equal (Just "First time anybody has caught Sam")
        , test "caught first two rounds running" <|
            \_ -> noScores [ [ ( 1, 4 ), ( 2, 3 ) ], [ ( 1, 2 ), ( 2, 0 ) ] ] |> Expect.equal (Just "First one caught, 2 rounds running")
        , test "judging isn't getting away with it" <|
            \_ ->
                let
                    judged read =
                        { read | judge = read.round == 1 && read.by == 3 }
                in
                Caught.fact Nothing
                    (Dict.fromList [ ( 1, { name = "Dillon" } ), ( 2, { name = "Maya" } ), ( 3, { name = "Sam" } ), ( 4, { name = "Grandma" } ) ])
                    { round = 2
                    , points = Dict.empty
                    , log = List.map judged (reads 0 [ ( 1, 4 ), ( 3, 0 ) ] ++ reads 1 [ ( 1, 2 ), ( 3, 4 ), ( 2, 0 ) ])
                    }
                    2
                    |> Expect.equal Nothing
        , test "nothing when the judge taps the writer by mistake" <|
            \_ -> noScores [ [ ( 1, 4 ), ( 2, 3 ), ( 3, 3 ) ] ] |> Expect.equal Nothing
        , test "nothing about somebody who has left" <|
            \_ -> noScores [ [ ( 1, 9 ), ( 2, 3 ) ], [ ( 1, 9 ), ( 2, 0 ) ] ] |> Expect.equal Nothing
        ]
