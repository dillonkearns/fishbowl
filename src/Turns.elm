module Turns exposing (Lane, nameSize, race, roster)

{-| What teams see between turns, whichever game they are playing: who's up, and
the score as a race between their rides.
-}

import Creature
import Game exposing (Action, PlayerId, TeamId)
import Html exposing (Html, button, div, h2, p, span, text)
import Html.Attributes as Attr exposing (class, classList, disabled, id)
import Html.Events exposing (onClick)
import Html.Keyed
import Race
import RoomView exposing (Person, RoomView)
import Types exposing (FrontendMsg(..))
import Ui
import Vessel


{-| Everybody on the team that's up, with whoever it is out in front.
Tapping somebody else swaps them in.
-}
roster : RoomView -> { label : String, pick : PlayerId -> Action, open : Bool } -> TeamId -> Maybe Person -> Html FrontendMsg
roster room { label, pick, open } team player =
    let
        up person =
            Maybe.map .id player == Just person.id

        teammates =
            List.filter (\person -> person.team == team) room.people

        one person =
            button
                [ classList [ ( "mate", True ), ( "up", up person ) ]
                , id ("pick-" ++ String.fromInt person.id)
                , onClick (Did (pick person.id))
                , disabled (not open)
                , Ui.pressed (up person)
                ]
                [ span [ class "mate-bubble" ] [ span [ class "bob" ] [ Creature.wearing person ] ]
                , span [ class "mate-name" ] [ text person.name ]
                ]
    in
    div [ class "roster-holder" ]
        [ Html.Keyed.node "div"
            [ class "roster", Attr.attribute "role" "group", Attr.attribute "aria-label" label ]
            (case List.partition up teammates of
                ( front, others ) ->
                    List.map (\person -> ( String.fromInt person.id, one person )) front
                        ++ (if List.isEmpty others then
                                []

                            else
                                [ ( "mates", div [ class "mates" ] (List.map one others) ) ]
                           )
            )
        , if open && List.length teammates > 1 then
            p [ class "roster-hint" ] [ text "Tap a teammate to swap" ]

          else
            text ""
        ]


{-| So that "is up" stays on the same line for most names.
-}
nameSize : String -> String
nameSize name =
    if String.length name <= 7 then
        "name-short"

    else if String.length name <= 12 then
        "name-medium"

    else
        "name-long"



-- THE RACE


type alias Lane =
    { team : TeamId, total : Int, gained : Int, notes : List String }


{-| The score, as a race. While it is being counted up, `counted` is how far
that has got. `notes` are for the end, to say where the points came from.
-}
race : { counted : Maybe Int, isOver : Bool, along : Int -> Float, headline : Maybe (Html msg) } -> RoomView -> List Lane -> Html msg
race { counted, isOver, along, headline } room scores =
    let
        lane score =
            let
                total =
                    Maybe.map (min score.total) counted |> Maybe.withDefault score.total

                landed =
                    score.gained > 0 && not isOver

                before =
                    if isOver then
                        total

                    else
                        score.total - score.gained

                place name value =
                    name ++ ": " ++ String.fromFloat value ++ ";"
            in
            div
                [ class ("lane " ++ Ui.teamClass room score.team)
                , id ("lane-" ++ String.fromInt score.team)
                , Attr.attribute "data-along" (String.fromFloat (along total))
                , Attr.attribute "style" (place "--at" (along total) ++ place "--from-at" (along before) ++ place "--finish" Race.finish)
                ]
                [ div [ class "lane-finish" ] []
                , case List.filter (\boat -> boat.team == score.team) room.fleet |> List.head |> Maybe.andThen .ride of
                    Just ride ->
                        div [ class "lane-boat" ]
                            [ Vessel.view ride (List.filter (\person -> person.team == score.team) room.people |> List.map (Ui.look >> Vessel.seat)) ]

                    Nothing ->
                        text ""
                , div [ class "sea" ] [ Vessel.wave ]
                , div [ class "lane-name" ]
                    [ div [ class "score-title" ]
                        [ h2 [] [ text (Ui.teamName room score.team) ]
                        , if landed then
                            span [ class "gained" ] [ text ("+" ++ String.fromInt score.gained) ]

                          else
                            text ""
                        ]
                    ]
                , if isOver then
                    p [ classList [ ( "lane-rounds", True ), ( "unread", counted /= Nothing ) ] ]
                        (List.map (\part -> span [ class "round-points" ] [ text part ]) score.notes)

                  else
                    text ""
                , div [ classList [ ( "total", True ), ( "landed", landed ) ], id ("total-" ++ String.fromInt score.team) ]
                    [ text (String.fromInt total) ]
                ]
    in
    div [ class "standing" ]
        [ Maybe.withDefault (text "") headline
        , div
            [ classList [ ( "race", True ), ( "many", List.length scores > 2 ), ( "told", isOver ), ( "counting-up", counted /= Nothing ) ]
            , id "scores"
            , Attr.attribute "data-count" (String.fromInt (List.length scores))
            ]
            (List.map lane scores)
        ]
