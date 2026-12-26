module Caught exposing (fact)

{-| What to say on the shared screen when somebody's answer in Things is guessed.
It is always something that happened between the people in the room, worked out
from who guessed whom. Most guesses are ordinary, and then it says nothing. It
never hints at who wrote an answer that is still out there.
-}

import Dict exposing (Dict)
import Things exposing (PlayerId)


{-| About the answer with this number in the round being read now. The most
dramatic thing comes first. `champ` is whoever has the crown.
-}
fact : Maybe PlayerId -> Dict PlayerId { p | name : String } -> { s | round : Int, points : Dict PlayerId Int, log : List Things.Read } -> Int -> Maybe String
fact champ people { round, points, log } card =
    let
        -- Naming the writer as the one who guessed is only ever a slip.
        caught =
            List.filterMap
                (\read ->
                    Maybe.andThen
                        (\by ->
                            if by == read.by then
                                Nothing

                            else
                                Just { by = by, writer = read.by, round = read.round, card = read.card, place = read.place }
                        )
                        read.guessedBy
                )
                log

        about now =
            Maybe.map2 (tell now)
                (Dict.get now.by people |> Maybe.map .name)
                (Dict.get now.writer people |> Maybe.map .name)
                |> Maybe.andThen identity

        tell now guesser writer =
            let
                earlier =
                    List.filter (\guess -> guess.round < round || guess.place < now.place) caught

                timesBefore by who =
                    List.filter (\guess -> guess.by == by && guess.writer == who) earlier

                -- Being ahead means nothing until somebody else has a point.
                rival =
                    Dict.filter (\id _ -> id /= now.by && Dict.member id people) points |> Dict.values |> List.maximum |> Maybe.withDefault 0

                run =
                    List.filter (\guess -> guess.round == round) earlier
                        |> List.sortBy (.place >> negate)
                        |> countWhile (\guess -> guess.by == now.by)
                        |> (+) 1

                times =
                    List.length (timesBefore now.by now.writer) + 1

                gotAwayBefore =
                    List.any
                        (\read ->
                            (read.by == now.writer && read.round < round)
                                -- Nobody could guess the judge.
                                && not read.judge
                                -- A round nobody guessed in was skipped.
                                && List.any (\guess -> guess.round == read.round) earlier
                        )
                        log

                -- How many rounds in a row the same person was caught first.
                firsts =
                    List.range 1 (round - 1)
                        |> List.reverse
                        |> List.map (\one -> List.filter (\guess -> guess.round == one) earlier |> List.sortBy .place |> List.head |> Maybe.map .writer)
                        |> countWhile ((==) (Just now.writer))
                        |> (+) 1
            in
            [ ( rival >= 1 && Dict.get now.by points == Just (rival + 1), guesser ++ " takes the lead" )
            , ( champ == Just now.writer && not (List.any (\guess -> guess.writer == now.writer) earlier), guesser ++ " caught the champ" )
            , ( times == 1 && not (List.isEmpty (timesBefore now.writer now.by)), guesser ++ " gets " ++ writer ++ " back" )
            , ( run >= 3, String.fromInt run ++ " in a row for " ++ guesser )
            , ( gotAwayBefore && not (List.any (\guess -> guess.writer == now.writer) earlier), "First time anybody has caught " ++ writer )
            , ( times >= 3, "That's " ++ String.fromInt times ++ " times " ++ guesser ++ " has caught " ++ writer )
            , ( List.any (\guess -> guess.round == round - 1) (timesBefore now.by now.writer), guesser ++ " caught " ++ writer ++ " last round too" )
            , ( firsts >= 2 && not (List.any (\guess -> guess.round == round) earlier), "First one caught, " ++ String.fromInt firsts ++ " rounds running" )
            ]
                |> List.filter Tuple.first
                |> List.head
                |> Maybe.map Tuple.second
    in
    List.filter (\guess -> guess.round == round && guess.card == card) caught
        |> List.head
        |> Maybe.andThen about


countWhile : (a -> Bool) -> List a -> Int
countWhile keep list =
    case list of
        first :: rest ->
            if keep first then
                1 + countWhile keep rest

            else
                0

        [] ->
            0
