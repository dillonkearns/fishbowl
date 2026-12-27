module Quiet exposing (guessing, isQuiet, listening)

{-| What a phone shows when it has no job and a shared screen has everything on
it: the lights go off, and it says who to look at. Nothing on it moves or
changes, so there is no reason to look down again.

A room with no shared screen never gets this, because the phones are all it has.

-}

import Creature
import Dict
import Html exposing (Html, button, div, h1, p, text)
import Html.Attributes exposing (class, id)
import Html.Events exposing (onClick)
import RoomView exposing (Person, RoomView, TurnView)
import ThingsView exposing (ThingsView)
import Types exposing (..)
import Ui


{-| Whether this phone has nothing to do that the shared screen isn't doing.

A turn in Fishbowl and the guessing in Things are the only times nobody needs
their phone. Whoever gives clues, and the judge, have a screen of their own that
comes before this one. The host's phone goes quiet like any other, and keeps the
way into the host controls in its corner.

-}
isQuiet : FrontendModel -> RoomView -> Bool
isQuiet model room =
    room.sharedScreen
        && not (model.watching || model.showHere)
        && (case ( Maybe.map .moment room.game, Maybe.map .moment room.things ) of
                ( Just (RoomView.Guessing turn), _ ) ->
                    not turn.mine

                ( _, Just (ThingsView.ReadingAnswers _) ) ->
                    Maybe.map .judgeHere room.things /= Just True

                _ ->
                    False
           )


{-| During a turn of Fishbowl.
-}
guessing : RoomView -> TurnView -> Html FrontendMsg
guessing room turn =
    let
        onTheTeam =
            List.any (\person -> person.team == turn.team && List.any (\mine -> mine.id == person.id) room.mine) room.people
    in
    lightsOut
        { lookAt = Ui.findPerson room turn.player
        , title =
            case Ui.findPerson room turn.player of
                Just person ->
                    "Watch " ++ person.name

                Nothing ->
                    "Watch whoever has the clues"
        , job =
            if onTheTeam then
                "Shout out your guesses. You don't need your phone."

            else
                "Not your turn to guess. Listen for cheating."
        }


{-| While the judge reads the answers out and the room guesses. It stays the same
until the next prompt, whoever is up and whatever gets revealed.
-}
listening : FrontendModel -> RoomView -> ThingsView -> Html FrontendMsg
listening model room things =
    let
        judge =
            Ui.findPerson room things.judge

        name =
            Maybe.map .name judge |> Maybe.withDefault "the judge"

        -- What was still being typed on this phone when the reading started.
        leftOut =
            List.filter (\mine -> Dict.get mine.id model.answerDrafts |> Maybe.map (String.trim >> (/=) "") |> (==) (Just True)) room.mine
    in
    lightsOut
        { lookAt = judge
        , title = "Listen to " ++ name
        , job =
            if List.isEmpty leftOut then
                "If somebody guesses your answer, own up."

            else
                "They started without " ++ Ui.possessive (Ui.listNames (List.map .name leftOut)) ++ " answer. It's still here if the host goes back."
        }


lightsOut : { lookAt : Maybe Person, title : String, job : String } -> Html FrontendMsg
lightsOut { lookAt, title, job } =
    div [ class "lights-out", id "lights-out" ]
        [ case lookAt of
            Just person ->
                div [ class "lights-out-creature" ] [ Creature.wearing person ]

            Nothing ->
                text ""
        , h1 [] [ text title ]
        , p [ class "lead" ] [ text job ]

        -- For anybody who can't see the shared screen from where they are.
        , button [ class "quiet", id "show-here", onClick PressedShowHere ] [ text "Show the game on this phone" ]
        ]
