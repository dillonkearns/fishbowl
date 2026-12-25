module Intro exposing (fact)

{-| What to say about somebody as they walk up to give clues. It is always
something that happened, it never gives away a word, and it is never about who
is worst.
-}

import Dict
import Game exposing (Game, PlayerId)


{-| Someone with a few things worth saying gets a different one each time.
-}
fact : PlayerId -> { p | cluesGiven : Int, wins : Int } -> Game -> String
fact id { cluesGiven, wins } game =
    let
        mine =
            List.filter (\s -> s.by == Just id) game.solved

        others =
            List.filter (\s -> s.by /= Just id && s.by /= Nothing) game.solved

        turnSizes solved =
            List.foldl (\s -> Dict.update s.turn (Maybe.withDefault 0 >> (+) 1 >> Just)) Dict.empty solved

        latest =
            Dict.toList (turnSizes mine) |> List.reverse |> List.head

        best solved =
            Dict.values (turnSizes solved) |> List.maximum |> Maybe.withDefault 0

        record =
            -- Being best means nothing until somebody else has had a go.
            if best others >= 1 && best mine >= 3 && best mine > best others then
                Just ("Holds the record: " ++ String.fromInt (best mine) ++ " words in one turn")

            else
                Nothing

        quickest =
            case List.filterMap .ms mine |> List.minimum of
                Just ms ->
                    if ms <= 3000 then
                        Just ("Once got a word across in " ++ count (max 1 (ceiling (toFloat ms / 1000))) "second")

                    else
                        Nothing

                Nothing ->
                    Nothing

        skips =
            case Dict.get id game.skips of
                Just skipped ->
                    if skipped >= 3 then
                        Just ("Has skipped " ++ count skipped "word" ++ " so far")

                    else
                        Nothing

                Nothing ->
                    Nothing

        lastDare =
            List.filter (\dare -> dare.player == Just id) game.taken
                |> List.head
                |> Maybe.andThen
                    (\dare ->
                        Maybe.map
                            (\kept ->
                                "Last dare: “"
                                    ++ dare.dare
                                    ++ (if kept then
                                            "”. Kept it up"

                                        else
                                            "”. It didn't last"
                                       )
                            )
                            dare.kept
                    )
    in
    if cluesGiven == 0 then
        if wins > 0 then
            count wins "win" ++ " so far. First turn of this one"

        else
            "First turn. No mistakes so far"

    else
        case ( List.filterMap identity [ lastDare, record, quickest, skips ], latest ) of
            ( [], Just ( _, words ) ) ->
                "Got " ++ count words "word" ++ " last time"

            ( [], Nothing ) ->
                "Back for another go"

            ( facts, _ ) ->
                List.drop (modBy (List.length facts) (cluesGiven - 1)) facts |> List.head |> Maybe.withDefault ""


count : Int -> String -> String
count number thing =
    String.fromInt number
        ++ " "
        ++ thing
        ++ (if number == 1 then
                ""

            else
                "s"
           )
