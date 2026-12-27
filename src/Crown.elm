module Crown exposing (Crown, after, news)

{-| There is one crown in a room, and whoever last won a game of Things wears it.
To take it somebody has to win outright, so a tie leaves it where it is.
-}


type alias PlayerId =
    Int


{-| `streak` is how many games in a row it has been won by the one wearing it.
-}
type alias Crown =
    { on : PlayerId, streak : Int }


{-| Where it is after a game that these people won. Nobody won if nobody scored.
-}
after : List PlayerId -> Maybe Crown -> Maybe Crown
after winners crown =
    case ( winners, crown ) of
        ( [ winner ], Just { on, streak } ) ->
            Just
                { on = winner
                , streak =
                    if winner == on then
                        streak + 1

                    else
                        1
                }

        ( [ winner ], Nothing ) ->
            Just { on = winner, streak = 1 }

        _ ->
            crown


{-| What to say about it at the end of a game. `nameOf` knows only the people
who are still here.
-}
news : (PlayerId -> Maybe String) -> List PlayerId -> Maybe Crown -> Maybe String
news nameOf winners crown =
    let
        champ =
            Maybe.andThen (.on >> nameOf) crown
    in
    case winners of
        [] ->
            Nothing

        [ winner ] ->
            let
                streak =
                    after winners crown |> Maybe.map .streak |> Maybe.withDefault 1
            in
            nameOf winner
                |> Maybe.map
                    (\name ->
                        if streak > 1 then
                            name ++ " keeps the crown, " ++ String.fromInt streak ++ " in a row"

                        else
                            case champ of
                                Just loser ->
                                    name ++ " takes the crown from " ++ loser

                                Nothing ->
                                    name ++ " wins the crown"
                    )

        _ ->
            Maybe.map (\name -> "A tie, so " ++ name ++ " keeps the crown") champ
