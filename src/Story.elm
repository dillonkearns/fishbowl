module Story exposing (Point, history, isLedBefore, notes)

{-| How a game went for the teams: everybody's points after each turn, and the
few things about that worth saying at the end. Like the titles, each one is a
plain fact, and none of them says who was worst.
-}

import Dict exposing (Dict)


{-| Every team's points after a turn, in the order of the teams. A turn that ran
into the next round has one for each. Turn 0 is the start.
-}
type alias Point =
    { turn : Int, round : Int, totals : List Int }


{-| Corrections have no time of their own, so they go on the end.
-}
history : { teams : Int, turns : Int, corrections : List ( Int, Int ), solved : List { s | turn : Int, round : Int, team : Int } } -> List Point
history { teams, turns, corrections, solved } =
    let
        add gains totals =
            List.indexedMap (\team total -> total + (Dict.get team gains |> Maybe.withDefault 0)) totals

        gainsIn : Dict ( Int, Int ) (Dict Int Int)
        gainsIn =
            List.foldl
                (\s -> Dict.update ( s.turn, s.round ) (Maybe.withDefault Dict.empty >> Dict.update s.team (Maybe.withDefault 0 >> (+) 1 >> Just) >> Just))
                Dict.empty
                solved

        parts turn =
            case Dict.toList gainsIn |> List.filter (\( ( id, _ ), _ ) -> id == turn) of
                [] ->
                    [ ( turn, Nothing, Dict.empty ) ]

                found ->
                    List.map (\( ( _, round ), gains ) -> ( turn, Just round, gains )) found

        step ( turn, round, gains ) ( before, points ) =
            let
                point =
                    { turn = turn, round = Maybe.withDefault before.round round, totals = add gains before.totals }
            in
            ( point, point :: points )

        start =
            { turn = 0, round = 1, totals = List.repeat teams 0 }

        ( last, played ) =
            List.range 1 turns |> List.concatMap parts |> List.foldl step ( start, [ start ] )
    in
    List.reverse
        (if List.all (\( _, amount ) -> amount == 0) corrections then
            played

         else
            { last | turn = 0, totals = add (Dict.fromList corrections) last.totals } :: played
        )


{-| The team in front by itself.
-}
leader : Point -> Maybe Int
leader { totals } =
    let
        best =
            List.maximum totals
    in
    case List.indexedMap Tuple.pair totals |> List.filter (\( _, total ) -> Just total == best) of
        [ ( team, _ ) ] ->
            Just team

        _ ->
            Nothing


{-| Whether a team was in front at some point before this turn.
-}
isLedBefore : Int -> Int -> List Point -> Bool
isLedBefore turn team =
    List.any (\point -> point.turn < turn && leader point == Just team)


{-| Drawing level doesn't lose the lead. Somebody has to take it.
-}
leadChanges : List Point -> Int
leadChanges points =
    let
        next team ( holder, changes ) =
            if holder == Just team then
                ( holder, changes )

            else if holder == Nothing then
                ( Just team, changes )

            else
                ( Just team, changes + 1 )
    in
    List.filterMap leader points |> List.foldl next ( Nothing, 0 ) |> Tuple.second


{-| The best few sentences about a finished game.
-}
notes : List String -> List Point -> List String
notes names points =
    let
        name team =
            List.drop team names |> List.head |> Maybe.withDefault ""

        pointsIn count =
            if count == 1 then
                "1 point"

            else
                String.fromInt count ++ " points"

        final =
            List.reverse points |> List.head |> Maybe.map .totals |> Maybe.withDefault []

        champion =
            List.reverse points |> List.head |> Maybe.andThen leader

        -- Being behind means nothing until everybody has had a go.
        fair =
            List.filter (\point -> point.turn >= List.length names) points

        behind team { totals } =
            Maybe.withDefault 0 (List.maximum totals) - (List.drop team totals |> List.head |> Maybe.withDefault 0)

        changes =
            leadChanges points

        zigZag =
            if changes >= 3 then
                Just ("The lead changed hands " ++ String.fromInt changes ++ " times")

            else
                Nothing

        comeback =
            Maybe.andThen
                (\team ->
                    let
                        worst =
                            List.map (behind team) fair |> List.maximum |> Maybe.withDefault 0
                    in
                    if worst >= 4 then
                        Just (name team ++ " came back from " ++ String.fromInt worst ++ " behind")

                    else
                        Nothing
                )
                champion

        allTheWay =
            Maybe.andThen
                (\team ->
                    if List.length fair >= 4 && List.all (\point -> leader point == Just team) fair then
                        Just (name team ++ " led from start to finish")

                    else
                        Nothing
                )
                champion

        close =
            case List.sortBy negate final of
                first :: second :: _ ->
                    if first - second == 1 || first - second == 2 then
                        Just ("Just " ++ pointsIn (first - second) ++ " in it")

                    else
                        Nothing

                _ ->
                    Nothing

        turnGains =
            List.map2
                (\before after ->
                    if after.turn == 0 then
                        []

                    else
                        List.map2 (-) after.totals before.totals |> List.indexedMap (\team gain -> ( ( after.turn, team ), gain ))
                )
                points
                (List.drop 1 points)
                |> List.concat
                |> List.foldl (\( key, gain ) -> Dict.update key (Maybe.withDefault 0 >> (+) gain >> Just)) Dict.empty
                |> Dict.toList

        bestTurn =
            case List.sortBy (Tuple.second >> negate) turnGains of
                ( ( _, team ), most ) :: ( _, second ) :: _ ->
                    if most >= 3 && most > second && champion /= Just team then
                        Just (name team ++ " had the best turn, with " ++ pointsIn most)

                    else
                        Nothing

                _ ->
                    Nothing
    in
    List.filterMap identity [ comeback, zigZag, allTheWay, close, bestTurn ] |> List.take 3
