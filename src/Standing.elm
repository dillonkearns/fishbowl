module Standing exposing (Row, headline)

{-| The one line above the scores that says how close it is, and what the team
that's up needs. It says nothing about a gap that can't be closed any more, since
the totals already do.
-}


{-| `gained` is what the turn just ended added, so a change of leader can be news.
`up` is the team about to guess.
-}
type alias Row =
    { name : String, total : Int, gained : Int, up : Bool, ledBefore : Bool }


{-| Words left in this round, and in the rounds after it.
-}
headline : { wordsLeft : Int, later : Int } -> List Row -> Maybe String
headline words rows =
    if List.all (\row -> row.total == 0) rows then
        Nothing

    else
        case lastWords words rows of
            Just line ->
                Just line

            Nothing ->
                howClose (words.wordsLeft + words.later) rows


{-| Between two teams near the very end, it's possible to say what would settle
it. One team's word is a word the other can't have.
-}
lastWords : { wordsLeft : Int, later : Int } -> List Row -> Maybe String
lastWords { wordsLeft, later } rows =
    case ( List.filter .up rows, List.filter (not << .up) rows ) of
        ( [ us ], [ them ] ) ->
            let
                -- The fewest that leave us ahead even if they get all the rest.
                needed =
                    (them.total - us.total + wordsLeft) // 2 + 1

                needs what =
                    Just (us.name ++ " needs " ++ what)
            in
            if later > 0 || wordsLeft < 1 || wordsLeft > 10 || abs (them.total - us.total) > wordsLeft then
                Nothing

            else if them.total - us.total == wordsLeft then
                needs (allOf wordsLeft ++ " to tie")

            else if us.total - them.total == wordsLeft then
                needs "one more to win"

            else if needed == wordsLeft then
                needs (allOf wordsLeft ++ " to win")

            else
                needs (String.fromInt needed ++ " of the last " ++ String.fromInt wordsLeft ++ " to win")

        _ ->
            Nothing


allOf : Int -> String
allOf count =
    if count == 1 then
        "the last word"

    else
        "all of the last " ++ String.fromInt count


howClose : Int -> List Row -> Maybe String
howClose toCome rows =
    case List.sortBy (.total >> negate) rows of
        first :: second :: rest ->
            let
                gap =
                    first.total - second.total

                before row =
                    row.total - row.gained

                overtook =
                    List.any (\other -> before other > before first) (second :: rest)

                -- The team that's up, and the next one it could catch.
                chase =
                    List.filter .up rows
                        |> List.head
                        |> Maybe.andThen
                            (\us ->
                                List.filter (\row -> row.total > us.total) rows
                                    |> List.sortBy .total
                                    |> List.head
                                    |> Maybe.map (Tuple.pair us)
                            )
            in
            if List.all (\row -> row.total == first.total) rows then
                Just ("All level at " ++ String.fromInt first.total)

            else if gap > 0 && overtook then
                Just
                    (first.name
                        ++ (if first.ledBefore then
                                " takes the lead back"

                            else
                                " takes the lead"
                           )
                    )

            else
                case chase of
                    Just ( us, them ) ->
                        if them.total - us.total > toCome then
                            Nothing

                        else
                            Just
                                (us.name
                                    ++ " needs "
                                    ++ String.fromInt (them.total - us.total)
                                    ++ (if List.isEmpty rest then
                                            " to catch up"

                                        else
                                            " to catch " ++ them.name
                                       )
                                )

                    Nothing ->
                        if gap == 0 then
                            case List.filter (\row -> row.total == first.total) rows of
                                [ one, two ] ->
                                    Just (one.name ++ " and " ++ two.name ++ " are level")

                                level ->
                                    Just (String.fromInt (List.length level) ++ " teams are level at the top")

                        else if gap > toCome then
                            Nothing

                        else if List.isEmpty rest then
                            Just (second.name ++ " is " ++ String.fromInt gap ++ " behind")

                        else
                            Just (first.name ++ " leads by " ++ String.fromInt gap)

        _ ->
            Nothing
