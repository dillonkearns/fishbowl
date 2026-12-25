module Sounds exposing (Sound(..), between, encode)

{-| What to play when the room changes. Only the shared screen makes these, so
that a room full of phones doesn't all pop at once. The sounds themselves are in
elm-pkg-js-includes.js.
-}

import DeepView
import Game exposing (PlayerId)
import Json.Encode as Encode
import RoomView exposing (Moment(..), RoomView)
import ThingsView


type Sound
    = -- A creature's own noise, after a wait in milliseconds.
      Voice Int Int
    | -- A guessed answer surfacing, then its writer's creature.
      Reveal Int
    | Pop
    | Splash
    | Tick
    | TimesUp
    | Finale
    | -- Somebody in a diving suit goes over the side.
      Plunge
    | -- The flashlight.
      Click
    | Nope
    | Found { perfect : Bool }
      -- A boat gets another point. The number is how many came before it.
    | Surge Int
      -- There is a new team in front.
    | TakesTheLead
    | Settles


encode : Sound -> List ( String, Encode.Value )
encode sound =
    let
        named name more =
            ( "do", Encode.string "sound" ) :: ( "name", Encode.string name ) :: more
    in
    case sound of
        Voice creature wait ->
            named "voice" [ ( "creature", Encode.int creature ), ( "wait", Encode.int wait ) ]

        Reveal creature ->
            named "reveal" [ ( "creature", Encode.int creature ) ]

        Pop ->
            named "pop" []

        Splash ->
            named "splash" []

        Tick ->
            named "tick" []

        TimesUp ->
            named "timesUp" []

        Finale ->
            named "finale" []

        Plunge ->
            named "plunge" []

        Click ->
            named "click" []

        Nope ->
            named "nope" []

        Found { perfect } ->
            named "found" [ ( "perfect", Encode.bool perfect ) ]

        Surge step ->
            named "surge" [ ( "step", Encode.int step ) ]

        TakesTheLead ->
            named "takesTheLead" []

        Settles ->
            named "settles" []


{-| A screen that was away for a while hears only a few voices, not a crowd.
-}
between : { shared : Bool } -> RoomView -> RoomView -> List Sound
between { shared } before after =
    if shared && before.code == after.code then
        List.concat [ people before after, hats before after, fishbowl before after, things before after, deep before after ]

    else
        []


people : RoomView -> RoomView -> List Sound
people before after =
    List.filterMap
        (\person ->
            case List.filter (\old -> old.id == person.id) before.people of
                old :: _ ->
                    if person.shows > old.shows then
                        Just (Voice person.emblem 0)

                    else
                        Nothing

                [] ->
                    Just (Voice person.emblem 0)
        )
        after.people
        |> List.take 3


{-| The thief can't resist saying something.
-}
hats : RoomView -> RoomView -> List Sound
hats before after =
    if after.thefts > before.thefts then
        voice after 0 (Maybe.map .thief after.theft)

    else
        []


voice : RoomView -> Int -> Maybe PlayerId -> List Sound
voice room wait player =
    List.filter (\person -> Just person.id == player) room.people
        |> List.map (\person -> Voice person.emblem wait)


{-| Whoever is up after a turn is heard when they walk up, in `Recap.elm`.
-}
fishbowl : RoomView -> RoomView -> List Sound
fishbowl before after =
    let
        moment =
            .game >> Maybe.map .moment

        guessing room =
            case moment room of
                Just (Guessing _) ->
                    True

                _ ->
                    False

        breaking room =
            case moment room of
                Just (BetweenRounds _) ->
                    True

                Just SettlingTheLastDare ->
                    True

                _ ->
                    False

        up room =
            case ( room.game, moment room ) of
                ( Just game, Just BetweenTurns ) ->
                    game.suggested

                ( _, Just (GettingReady turn) ) ->
                    turn.player

                _ ->
                    Nothing

        round =
            .game >> Maybe.map .round >> Maybe.withDefault 0

        left =
            .game >> Maybe.map .wordsLeft >> Maybe.withDefault 0

        emptied =
            guessing before && (breaking after || (round after > round before && moment after == Just BetweenTurns))
    in
    if moment after == Just GameOver then
        if moment before == Just GameOver then
            []

        else
            [ Finale ]

    else
        List.concat
            [ if emptied then
                [ Splash ]

              else if guessing before && guessing after && round before == round after && left after < left before then
                [ Pop ]

              else
                []
            , if not (guessing before) && moment before /= Nothing && up after /= up before then
                voice after 0 (up after)

              else
                []
            ]


things : RoomView -> RoomView -> List Sound
things before after =
    let
        moment =
            .things >> Maybe.map .moment

        judging room =
            case moment room of
                Just (ThingsView.ChoosingPrompt _) ->
                    room.things |> Maybe.andThen .judge

                _ ->
                    Nothing

        revealed room =
            case moment room of
                Just (ThingsView.ReadingAnswers reading) ->
                    reading.revealed

                _ ->
                    Nothing
    in
    if moment after == Just ThingsView.GameOver then
        if moment before == Just ThingsView.GameOver then
            []

        else
            [ Finale ]

    else
        List.concat
            [ if judging after /= judging before then
                voice after 0 (judging after)

              else
                []
            , case revealed after of
                Just answer ->
                    if Maybe.map .id (revealed before) == Just answer.id then
                        []

                    else
                        List.filter (\person -> person.id == answer.writtenBy) after.people
                            |> List.map (.emblem >> Reveal)

                Nothing ->
                    []
            ]


{-| The dive and the search have their own, in `Dive.elm`.
-}
deep : RoomView -> RoomView -> List Sound
deep before after =
    let
        moment =
            .deep >> Maybe.map .moment

        next room =
            if moment room == Just DeepView.NextUp then
                room.deep |> Maybe.andThen .hider

            else
                Nothing
    in
    if moment after == Just DeepView.GameOver && moment before /= Just DeepView.GameOver then
        [ Finale ]

    else if next after /= next before then
        voice after 0 (next after)

    else
        []
