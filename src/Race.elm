module Race exposing (along, finish, quietLine)

{-| Where each boat is when the score is shown as a race.
-}


{-| How far along the lane the finish line is. There is water past it, so that a
winner is seen to cross.
-}
finish : Float
finish =
    0.8


{-| From 0 at the start to just under 1, for a team with this score. `points` is
how many there are to win in the whole game.

The line is at a fair share of the points, so whoever wins has always crossed it.
A boat's place depends on its own score and nothing else: another team doing
well never pushes it back. Past the line each point moves it less, so two boats
are only ever side by side when their scores are the same.

-}
along : { points : Int, teams : Int } -> Int -> Float
along { points, teams } score =
    let
        shares =
            toFloat (max 0 score) * toFloat teams / toFloat (max 1 points)
    in
    if shares <= 1 then
        finish * shares

    else
        1 - (1 - finish) / (1 + 2 * (shares - 1))


{-| What to say above the race when there is no news about the score.
-}
quietLine : List Int -> Maybe String
quietLine totals =
    if List.all ((==) 0) totals then
        Just "Nobody's moved yet"

    else
        Nothing
