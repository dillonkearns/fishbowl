module Ui exposing (confirmation, findPerson, listNames, look, plural, possessive, pressed, teamClass)

{-| Small pieces shared by the screens of both games.
-}

import Game exposing (Action, PlayerId, TeamId)
import Hats exposing (Look)
import Html exposing (Html, button, div, p, text)
import Html.Attributes as Attr exposing (class, id)
import Html.Events exposing (onClick)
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
        , button [ class "primary", id "confirm-yes", onClick (Did action) ] [ text yes ]
        , button [ class "quiet", id "confirm-no", onClick ChangedMind ] [ text "Never mind" ]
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
