module RecapScreen exposing (screen)

{-| What just happened, big enough for the whole room: a close-up of the race
that fills with the color of whoever is in front, then the next person's
entrance. `Recap.elm` decides when.
-}

import Creature
import Game exposing (TeamId)
import Html exposing (Html, button, div, h1, h2, p, span, text)
import Html.Attributes as Attr exposing (class, classList, id)
import Html.Events exposing (onClick)
import Html.Keyed
import Recap exposing (Moment(..), Recap)
import RoomView exposing (GameView, RoomView)
import Turns
import Types exposing (FrontendMsg(..))
import Ui
import Vessel


screen : { passed : Int } -> RoomView -> GameView -> Recap -> Html FrontendMsg
screen { passed } room game recap =
    let
        points =
            Recap.scores room recap

        news =
            Recap.news (Ui.teamName room) points

        body =
            case Recap.momentAfter passed room recap of
                Racing shown ->
                    race room recap { headline = opening room game recap shown, shown = shown, landed = False }

                Landed ->
                    race room recap { headline = ( news.headline, news.detail ), shown = points.now, landed = True }

                _ ->
                    walkUp room game
    in
    div [ class "recap", id "recap" ]
        [ body
        , button [ class "quiet", id "skip-recap", onClick PressedSkipRecap ] [ text "Skip" ]
        ]


{-| What it says while the boats are still moving.
-}
opening : RoomView -> GameView -> Recap -> List Int -> ( String, String )
opening room game recap shown =
    let
        who player team =
            Ui.findPerson room player |> Maybe.map .name |> Maybe.withDefault (Ui.teamName room team)
    in
    case ( recap.why, game.judged, game.played ) of
        ( Recap.DareJudged, Just { dare, kept }, _ ) ->
            ( who dare.player dare.team
                ++ (if kept then
                        " kept it up"

                    else
                        " slipped"
                   )
            , Ui.plural dare.points "point" "points"
                ++ " to "
                ++ Ui.teamName room
                    (if kept then
                        dare.team

                     else
                        dare.from
                    )
            )

        ( _, _, Just { player, team, words } ) ->
            let
                so_far =
                    List.map2 (-) shown recap.was |> List.drop team |> List.head |> Maybe.withDefault 0
            in
            ( who player team
                ++ " got "
                ++ (if words == 0 then
                        "no words"

                    else if so_far == 0 then
                        "…"

                    else
                        Ui.plural so_far "word" "words"
                   )
            , ""
            )

        _ ->
            ( "", "" )


{-| The water is the color of the team in front. A new one floods in over it.
-}
race : RoomView -> Recap -> { headline : ( String, String ), shown : List Int, landed : Bool } -> Html msg
race room recap { headline, shown, landed } =
    let
        points =
            Recap.scores room recap

        closeUp =
            Recap.closeUp points

        inFront =
            Recap.leader points.now

        water all =
            Recap.leader all |> Maybe.map (Ui.teamClass room) |> Maybe.withDefault "team-wait"

        overtaken =
            landed && inFront /= Nothing && inFront /= Recap.leader points.was

        lane team total =
            let
                gained =
                    total - (List.drop team recap.was |> List.head |> Maybe.withDefault 0)

                -- A new name starts the movement again.
                push =
                    if gained == 0 then
                        ""

                    else if modBy 2 gained == 0 then
                        " push-0"

                    else
                        " push-1"
            in
            div
                [ classList
                    [ ( "recap-lane", True )
                    , ( Ui.teamClass room team, True )
                    , ( "in-front", landed && inFront == Just team )
                    , ( "rocked", overtaken && inFront /= Just team )
                    ]
                , id ("recap-lane-" ++ String.fromInt team)
                , Attr.attribute "style" ("--at: " ++ String.fromFloat (closeUp.at total) ++ ";")
                ]
                [ div [ class "buoys" ] (List.map (closeUp.at >> buoy) closeUp.buoys)
                , div [ class "recap-boat" ]
                    [ div [ class ("push" ++ push) ]
                        [ case List.filter (\boat -> boat.team == team) room.fleet |> List.head |> Maybe.andThen .ride of
                            Just ride ->
                                Vessel.view ride (List.filter (\person -> person.team == team) room.people |> List.map (Ui.look >> Vessel.seat))

                            Nothing ->
                                text ""
                        ]
                    , div [ class ("spray" ++ push) ] [ span [] [], span [] [], span [] [] ]
                    ]
                , div [ class "sea recap-sea" ] [ Vessel.wave ]
                , h2 [] [ text (Ui.teamName room team) ]
                , Html.Keyed.node "div"
                    [ class "recap-total", id ("recap-total-" ++ String.fromInt team) ]
                    [ ( String.fromInt total
                      , span
                            [ class
                                (if gained == 0 then
                                    ""

                                 else
                                    "landed"
                                )
                            ]
                            [ text (String.fromInt total) ]
                      )
                    ]
                ]
    in
    div [ class ("recap-race " ++ water recap.was), Attr.attribute "data-teams" (String.fromInt (List.length shown)) ]
        [ if overtaken then
            div [ class ("flood " ++ water points.now), id "flood" ] []

          else
            text ""
        , div [ class "recap-news", Attr.attribute "aria-live" "polite" ]
            [ h1 [ id "recap-headline" ] [ text (Tuple.first headline) ]
            , p [ id "recap-detail" ] [ text (Tuple.second headline) ]
            ]
        , div [ class "recap-lanes" ] (List.indexedMap lane shown)
        ]


buoy : Float -> Html msg
buoy at =
    span [ class "buoy", Attr.attribute "style" ("--at: " ++ String.fromFloat at ++ ";") ] []


walkUp : RoomView -> GameView -> Html msg
walkUp room game =
    case Ui.findPerson room game.suggested of
        Just person ->
            Html.Keyed.node "div"
                [ class ("walk-up " ++ Ui.teamClass room game.upTeam), id "walk-up", Attr.attribute "aria-live" "polite" ]
                [ ( String.fromInt person.id
                  , div [ class "walk-up-body" ]
                        [ div [ class "walk-up-creature showing-off" ] [ Creature.wearing person ]
                        , div [ class "walk-up-words" ]
                            [ p [ class "walk-up-team" ] [ text ("Up for " ++ Ui.teamName room game.upTeam) ]
                            , h1 [ class (Turns.nameSize person.name) ] [ text person.name ]
                            , p [ class "walk-up-fact", id "walk-up-fact" ] [ text (Maybe.withDefault "" game.intro) ]
                            , case stakes room game game.upTeam of
                                Just line ->
                                    p [ class "walk-up-stakes", id "walk-up-stakes" ] [ text line ]

                                Nothing ->
                                    text ""
                            ]
                        ]
                  )
                ]

        Nothing ->
            text ""


stakes : RoomView -> GameView -> TeamId -> Maybe String
stakes room game team =
    Recap.stands (Ui.teamName room) (List.map .total game.scores) team
        |> Maybe.map (\line -> Ui.teamName room team ++ ": " ++ String.toLower (String.left 1 line) ++ String.dropLeft 1 line)
