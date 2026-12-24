module Standing exposing (Row, headline)

{-| The one line above the scores that says how close it is.
-}


type alias Row =
    { name : String, total : Int, gained : Int }


{-| `gained` is what the turn just ended added, so a change of leader can be news.
-}
headline : List Row -> Maybe String
headline rows =
    case List.sortBy (.total >> negate) rows of
        first :: second :: rest ->
            let
                gap =
                    first.total - second.total

                before row =
                    row.total - row.gained

                overtook =
                    List.any (\other -> before other > before first) (second :: rest)
            in
            if List.all (\row -> row.total == 0) rows then
                Nothing

            else if List.all (\row -> row.total == first.total) rows then
                Just ("All level at " ++ String.fromInt first.total)

            else if gap == 0 then
                case List.filter (\row -> row.total == first.total) rows of
                    [ one, two ] ->
                        Just (one.name ++ " and " ++ two.name ++ " are level")

                    level ->
                        Just (String.fromInt (List.length level) ++ " teams are level at the top")

            else if overtook then
                Just (first.name ++ " takes the lead")

            else if List.isEmpty rest then
                Just (second.name ++ " is " ++ String.fromInt gap ++ " behind")

            else
                Just (first.name ++ " leads by " ++ String.fromInt gap)

        _ ->
            Nothing
