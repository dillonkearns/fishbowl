module Ui exposing (confirmation, findPerson, gameKey, gameName, games, listNames, look, otherGames, plural, possessive, pressed, stepper, switchButtons, teamClass, teamName)

{-| Small pieces shared by the screens of every game.
-}

import Game exposing (Action(..), Mode(..), PlayerId, TeamId)
import Hats exposing (Look)
import Html exposing (Html, button, div, p, span, text)
import Html.Attributes as Attr exposing (class, disabled, id)
import Html.Events exposing (onClick)
import Icon
import RoomView exposing (Person, RoomView)
import TeamColor
import Types exposing (..)


findPerson : RoomView -> Maybe PlayerId -> Maybe Person
findPerson room player =
    List.filter (\person -> Just person.id == player) room.people |> List.head


{-| How somebody looks right now, in whichever hat they have.
-}
look : { a | emblem : Int, hat : Maybe Hats.Hat } -> Look
look { emblem, hat } =
    { emblem = emblem, hat = hat }


possessive : String -> String
possessive name =
    if String.endsWith "s" name then
        name ++ "'"

    else
        name ++ "'s"


listNames : List String -> String
listNames names =
    case names of
        [] ->
            "nobody"

        [ one ] ->
            one

        [ one, two ] ->
            one ++ " and " ++ two

        one :: two :: rest ->
            one ++ ", " ++ two ++ " and " ++ String.fromInt (List.length rest) ++ " more"


plural : Int -> String -> String -> String
plural count one many =
    String.fromInt count
        ++ " "
        ++ (if count == 1 then
                one

            else
                many
           )


confirmation : String -> String -> Action -> Html FrontendMsg
confirmation question yes action =
    div [ class "confirm" ]
        [ p [] [ text question ]
        , button [ class "primary", id "confirm-yes", Attr.type_ "button", onClick (Did action) ] [ text yes ]
        , button [ class "quiet", id "confirm-no", Attr.type_ "button", onClick ChangedMind ] [ text "Never mind" ]
        ]


pressed : Bool -> Html.Attribute msg
pressed on =
    Attr.attribute "aria-pressed"
        (if on then
            "true"

         else
            "false"
        )


{-| Paints whatever it is on in the team's color.
-}
teamClass : RoomView -> TeamId -> String
teamClass room team =
    List.filter (\boat -> boat.team == team) room.fleet
        |> List.head
        |> Maybe.map (.color >> TeamColor.class)
        |> Maybe.withDefault "team-none"


teamName : RoomView -> TeamId -> String
teamName room team =
    List.drop team room.teamNames |> List.head |> Maybe.withDefault "Team"


stepper : String -> String -> Int -> ( Int, Int ) -> (Int -> Action) -> Html FrontendMsg
stepper key label value ( least, most ) change =
    div [ class "stepper" ]
        [ button [ class "round", id (key ++ "-minus"), disabled (value <= least), onClick (Did (change (value - 1))), Attr.attribute "aria-label" ("Fewer: " ++ label) ] [ Icon.minus ]
        , div [ class "stepper-words" ] [ span [ class "stepper-value" ] [ text (String.fromInt value) ], span [] [ text label ] ]
        , button [ class "round", id (key ++ "-plus"), disabled (value >= most), onClick (Did (change (value + 1))), Attr.attribute "aria-label" ("More: " ++ label) ] [ Icon.plus ]
        ]



-- THE GAMES


games : List Mode
games =
    [ Fishbowl, Things, DeepDown ]


gameName : Mode -> String
gameName mode =
    case mode of
        Fishbowl ->
            "Fishbowl"

        Things ->
            "Things"

        DeepDown ->
            "Deep Down"


gameKey : Mode -> String
gameKey mode =
    case mode of
        Fishbowl ->
            "fishbowl"

        Things ->
            "things"

        DeepDown ->
            "deep"


otherGames : RoomView -> List Mode
otherGames room =
    List.filter ((/=) room.mode) games


{-| For the end of a game, when the host might want something else.
-}
switchButtons : RoomView -> List (Html FrontendMsg)
switchButtons room =
    List.map
        (\mode -> button [ class "secondary", id ("switch-" ++ gameKey mode), onClick (Did (SwitchTo mode)) ] [ text ("Switch to " ++ gameName mode) ])
        (otherGames room)
