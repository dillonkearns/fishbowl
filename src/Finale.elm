module Finale exposing (awards, counted, lengthMs, screen, shown, winsSoFar)

{-| The end of a game, the same for both games. The scores count up together,
then the winners surface, then come the awards.
-}

import Awards exposing (Award(..))
import Bowl
import Creature
import Game exposing (PlayerId)
import Html exposing (Html, div, h1, h2, h3, p, span, text)
import Html.Attributes exposing (class, classList, id)
import RoomView exposing (RoomView)
import Types exposing (FrontendModel)
import Ui


{-| How long the count takes. The bubbles in elm-pkg-js-includes.js take this
long too.
-}
lengthMs : Int
lengthMs =
    2600


{-| How far the count has got, or nothing once it is done. Everybody climbs at
the same speed, so whoever is behind stops first.
-}
counted : FrontendModel -> Int -> Maybe Int
counted model best =
    Maybe.map
        (\from ->
            toFloat best * clamp 0 1 (toFloat (model.now - from) / toFloat (lengthMs - 400)) |> round
        )
        model.finaleFrom


shown : Maybe Int -> Int -> Int
shown so_far total =
    case so_far of
        Just count ->
            min count total

        Nothing ->
            total


screen :
    { counted : Maybe Int
    , title : String
    , tint : String
    , creatures : List Int
    , next : List (Html msg)
    , scores : Html msg
    , after : List (Html msg)
    }
    -> Html msg
screen ending =
    if ending.counted == Nothing then
        div [ class "between over" ]
            [ div [ class ("up-next " ++ ending.tint) ]
                [ h1 [ class "winner", id "winner" ] [ text ending.title ]
                , div [ class "over-bowl party" ] [ Bowl.view { level = 0.85, bubbles = 14, mostBubbles = 14, creatures = ending.creatures } ]
                , div [ class "over-next" ] ending.next
                ]
            , div [ class "between-side" ] (ending.scores :: ending.after)
            ]

    else
        div [ class "between over counting" ]
            [ div [ class "up-next team-wait" ]
                [ h1 [] [ text "And the winner is" ]
                , div [ class "over-bowl" ] [ Bowl.view { level = 0.85, bubbles = 14, mostBubbles = 14, creatures = [] } ]
                ]
            , div [ class "between-side" ] [ ending.scores ]
            ]


{-| No words are named, so they can still be a surprise another time.
-}
awards : RoomView -> List Award -> Html msg
awards room given =
    let
        people ids =
            List.filterMap (Just >> Ui.findPerson room) ids

        row title ids words =
            case people ids of
                [] ->
                    text ""

                holders ->
                    div [ class "award" ]
                        [ div [ class "award-creatures" ] (List.map (\person -> span [ class "guesser-bubble small-bubble" ] [ Creature.view person.emblem ]) holders)
                        , div []
                            [ h3 [] [ text title ]
                            , p [] [ text (words (List.map .name holders |> String.join " and ")) ]
                            ]
                        ]

        award one =
            case one of
                MindReader { players, words } ->
                    row "Mind reader"
                        players
                        (\names ->
                            Ui.possessive names
                                ++ " clues got "
                                ++ Ui.plural words "word" "words"
                                ++ (if List.length players > 1 then
                                        " each"

                                    else
                                        ""
                                   )
                        )

                FastestFins { players, words } ->
                    row "Fastest fins" players (\names -> names ++ ": " ++ Ui.plural words "word" "words" ++ " in one turn")

                BottomOfTheBowl { by, ms } ->
                    row "Bottom of the bowl" [ by ] (\name -> Ui.possessive name ++ " word took " ++ howLong ms)

                QuickCatch { by, ms } ->
                    row "Quick catch" [ by ] (\name -> Ui.possessive name ++ " clue landed in " ++ howLong ms)
    in
    if List.isEmpty given then
        text ""

    else
        div [ class "awards", id "awards" ] (List.map award given)


howLong : Int -> String
howLong ms =
    let
        seconds =
            max 1 (round (toFloat ms / 1000))
    in
    if seconds < 100 then
        Ui.plural seconds "second" "seconds"

    else
        Ui.plural (round (toFloat seconds / 60)) "minute" "minutes"


{-| Only the people who have won something, and only once there has been more
than one game, since before that it says what the winner's name already does.
-}
winsSoFar : RoomView -> Html msg
winsSoFar room =
    if room.wonBefore then
        div [ class "wins", id "wins" ]
            [ h2 [] [ text "Wins so far" ]
            , div [ class "wins-list" ]
                (List.filter (\person -> person.wins > 0) room.people
                    |> List.sortBy (\person -> ( -person.wins, person.id ))
                    |> List.map
                        (\person ->
                            span [ class "win" ]
                                [ Creature.view person.emblem
                                , text person.name
                                , span [ class "win-count" ] [ text (String.fromInt person.wins) ]
                                ]
                        )
                )
            ]

    else
        text ""
