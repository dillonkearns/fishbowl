module Graph exposing (view)

{-| Every team's points over a finished game, drawn like the creatures: flat
colour with a navy outline. Each line ends in the number on that team's score row,
so nobody has to tell the colours apart.
-}

import Html exposing (Html)
import Html.Attributes
import Story
import Svg exposing (Svg)
import Svg.Attributes exposing (class, cx, cy, d, dy, pathLength, r, textAnchor, viewBox, x, x1, x2, y, y1, y2)


width : Float
width =
    560


{-| Where the points sit, leaving room for the numbers at the end and the rounds
underneath.
-}
plot : { left : Float, right : Float, top : Float, bottom : Float }
plot =
    { left = 14, right = 486, top = 28, bottom = 190 }


view : (Int -> String) -> List Story.Point -> Html msg
view teamClass points =
    let
        final =
            List.reverse points |> List.head |> Maybe.map .totals |> Maybe.withDefault []

        highest =
            List.concatMap .totals points |> List.maximum |> Maybe.withDefault 1 |> max 1

        -- A correction can take a team below nothing.
        lowest =
            List.concatMap .totals points |> List.minimum |> Maybe.withDefault 0 |> min 0

        across index =
            plot.left + (plot.right - plot.left) * toFloat index / toFloat (max 1 (List.length points - 1))

        up total =
            plot.bottom - (plot.bottom - plot.top) * toFloat (total - lowest) / toFloat (highest - lowest)

        line team =
            List.indexedMap
                (\index point ->
                    String.fromFloat (across index) ++ " " ++ String.fromFloat (up (List.drop team point.totals |> List.head |> Maybe.withDefault 0))
                )
                points
                |> String.join " L "
                |> (++) "M "

        teams =
            List.range 0 (List.length final - 1)

        stroke kind team =
            Svg.path [ class (kind ++ " " ++ teamClass team), pathLength "1", d (line team) ] []

        -- The numbers keep clear of each other when teams finish close
        -- together. Level teams share one.
        places =
            List.sortBy negate final
                |> List.foldl
                    (\total found ->
                        case found of
                            ( above, at ) :: _ ->
                                if above == total then
                                    found

                                else
                                    ( total, max (up total) (at + apart) ) :: found

                            [] ->
                                [ ( total, up total ) ]
                    )
                    []
                |> List.foldl
                    (\( total, at ) found ->
                        case found of
                            ( _, below ) :: _ ->
                                ( total, min at (below - apart) ) :: found

                            [] ->
                                [ ( total, min at plot.bottom ) ]
                    )
                    []

        apart =
            40

        end ( total, at ) =
            let
                level =
                    List.indexedMap Tuple.pair final |> List.filter (\( _, one ) -> one == total) |> List.map Tuple.first

                circle place team =
                    Svg.circle
                        [ class (teamClass team)
                        , cx (String.fromFloat (plot.right + 16 + 12 * toFloat place))
                        , cy (String.fromFloat at)
                        , r "19"
                        ]
                        []
            in
            Svg.g [ class "graph-end" ]
                (List.indexedMap circle level
                    ++ [ Svg.text_
                            [ x (String.fromFloat (plot.right + 16 + 12 * toFloat (List.length level - 1))), y (String.fromFloat at), dy ".35em", textAnchor "middle" ]
                            [ Svg.text (String.fromInt total) ]
                       ]
                )
    in
    Svg.svg
        [ viewBox ("0 0 " ++ String.fromFloat width ++ " 222")
        , class "graph"
        , Html.Attributes.id "graph"
        , Html.Attributes.attribute "role" "img"
        , Html.Attributes.attribute "aria-label" "Each team's points after every turn"
        ]
        (List.concat
            [ rounds across points
            , List.map (stroke "graph-edge") teams
            , List.map (stroke "graph-line") teams
            , List.map end places
            ]
        )


{-| A line where each round starts, and its name underneath.
-}
rounds : (Int -> Float) -> List Story.Point -> List (Svg msg)
rounds across points =
    let
        starts round =
            List.indexedMap Tuple.pair points |> List.filter (\( _, point ) -> point.round == round) |> List.head |> Maybe.map (\( index, _ ) -> max 0 (index - 1))

        found =
            List.filterMap (\round -> Maybe.map (\index -> ( round, across index )) (starts round)) [ 1, 2, 3 ]

        ends =
            List.drop 1 (List.map Tuple.second found) ++ [ plot.right ]

        one ( round, from ) to =
            [ if round == 1 then
                Svg.text ""

              else
                Svg.line [ class "graph-round", x1 (String.fromFloat from), x2 (String.fromFloat from), y1 "8", y2 "214" ] []
            , Svg.text_ [ class "graph-label", x (String.fromFloat (from + 8)), y "214" ]
                [ Svg.text
                    (if to - from > 84 then
                        "Round " ++ String.fromInt round

                     else
                        String.fromInt round
                    )
                ]
            ]
    in
    List.map2 one found ends |> List.concat
