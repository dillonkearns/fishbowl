module ThingsScreens exposing (answerFor, hostGame, hostNow, judgeScreen, screen)

{-| The screens for Things. Everyone writes, then only the judge's phone matters:
all the others show the prompt and the points, and can be put down.
-}

import Bowl
import Creature
import Dict
import Finale
import Game exposing (Action(..), PlayerId)
import Html exposing (Html, button, div, h1, h2, p, span, text)
import Html.Attributes as Attr exposing (class, classList, disabled, id)
import Html.Events exposing (onClick, onInput, onSubmit)
import Html.Keyed
import Icon
import Medal
import RoomView exposing (Person, RoomView)
import Things
import ThingsView exposing (AnswerView, Mine, Moment(..), Revealed, ThingsView)
import Titles
import Types exposing (..)
import Ui


{-| What is being typed wins over what the server has.
-}
answerFor : FrontendModel -> Mine -> String
answerFor model mine =
    Dict.get mine.id model.answerDrafts |> Maybe.withDefault mine.text


do : Things.Action -> FrontendMsg
do =
    InThings >> Did


judgeName : RoomView -> ThingsView -> String
judgeName room things =
    Ui.findPerson room things.judge |> Maybe.map .name |> Maybe.withDefault "The judge"


{-| Screens that belong to the judge's phone even if nobody has joined on it.
-}
judgeScreen : FrontendModel -> RoomView -> ThingsView -> Maybe (Html FrontendMsg)
judgeScreen model room things =
    case ( things.judgeHere, things.moment ) of
        ( True, ChoosingPrompt options ) ->
            Just (promptScreen model room things options)

        ( True, ReadingAnswers reading ) ->
            Just (readingScreen model room reading)

        _ ->
            Nothing


screen : FrontendModel -> RoomView -> ThingsView -> Html FrontendMsg
screen model room things =
    case things.moment of
        ChoosingPrompt _ ->
            nextJudgeScreen room things

        WritingAnswers writing ->
            case List.filter (not << .done) writing.mine of
                mine :: _ ->
                    answerForm model room things writing mine

                [] ->
                    waitingScreen model room things writing

        ReadingAnswers reading ->
            listeningScreen model room things reading

        GameOver ->
            overScreen model room things



-- CHOOSING


nextJudgeScreen : RoomView -> ThingsView -> Html FrontendMsg
nextJudgeScreen room things =
    let
        name =
            judgeName room things

        mine =
            List.any (\m -> Just m.id == things.judge) room.mine
    in
    div [ class "between" ]
        [ div [ class "up-next team-lagoon", id "next-judge" ]
            [ h1 []
                [ text
                    (if things.judgeClaimed then
                        name ++ " is picking a prompt"

                     else if mine then
                        name ++ ", you're the judge"

                     else
                        name ++ " is the judge"
                    )
                ]
            , case Ui.findPerson room things.judge of
                Just person ->
                    div [ class "up-creature" ] [ div [ class "bob" ] [ Creature.wearing person ] ]

                Nothing ->
                    text ""
            , if things.judgeClaimed then
                p [ class "lead" ] [ text "Get ready to write." ]

              else if things.round == 1 then
                p [ class "lead" ] [ text "The judge picks a prompt, writes an answer like everyone else, then reads them all out loud." ]

              else
                text ""
            , if things.judgeClaimed then
                text ""

              else
                button
                    [ classList [ ( "primary", mine ), ( "secondary", not mine ) ], id "claim-judge", onClick (do Things.ClaimJudge) ]
                    [ text
                        (if mine then
                            "Pick a prompt"

                         else
                            "Judge on this phone instead"
                        )
                    ]
            , if room.isHost && things.round > 1 && not things.judgeClaimed then
                button [ class "quiet", id "finish-things", onClick (do Things.Finish) ] [ text "Stop here and see who won" ]

              else
                text ""
            ]
        , div [ class "between-side" ] [ scores Nothing Nothing room things ]
        ]


promptScreen : FrontendModel -> RoomView -> ThingsView -> List String -> Html FrontendMsg
promptScreen model room things options =
    let
        option index prompt =
            button [ class "prompt-option", id ("prompt-" ++ String.fromInt index), onClick (do (Things.PickPrompt prompt)) ] [ text prompt ]
    in
    div [ class "judge team-lagoon" ]
        [ div [ class "judge-side" ]
            [ h1 [] [ text "Pick one and read it out loud" ]
            , p [ class "lead" ] [ text (judgeName room things ++ " is judging round " ++ String.fromInt things.round ++ ".") ]
            , button [ class "quiet", id "release-judge", onClick (do Things.ReleaseJudge) ] [ text "Not this phone" ]
            ]
        , div [ class "judge-main" ]
            [ div [ class "prompt-options" ] (List.indexedMap option options)
            , button [ class "small", id "other-prompts", onClick (do Things.OtherPrompts) ] [ text "Show three others" ]
            , Html.form [ class "own-prompt", id "own-prompt-form", onSubmit (do (Things.PickPrompt model.promptDraft)) ]
                [ Html.label [ Attr.for "own-prompt" ] [ text "Or make one up" ]
                , div [ class "code-row" ]
                    [ Html.input
                        [ id "own-prompt"
                        , Attr.value model.promptDraft
                        , onInput TypedPrompt
                        , Attr.placeholder "Things that…"
                        , Attr.maxlength 140
                        , Attr.autocomplete False
                        , Attr.attribute "enterkeyhint" "go"
                        ]
                        []
                    , button [ class "primary", id "use-own-prompt", disabled (String.trim model.promptDraft == "") ] [ text "Use it" ]
                    ]
                ]
            ]
        ]



-- WRITING


type alias Writing =
    { prompt : String, mine : List Mine, done : List PlayerId }


stillWriting : RoomView -> Writing -> List Person
stillWriting room writing =
    List.filter (\person -> not (List.member person.id writing.done)) room.people


answerForm : FrontendModel -> RoomView -> ThingsView -> Writing -> Mine -> Html FrontendMsg
answerForm model room things writing mine =
    let
        person =
            Ui.findPerson room (Just mine.id)

        name =
            Maybe.map .name person |> Maybe.withDefault "You"

        answer =
            answerFor model mine

        -- Somebody else on this phone has already answered.
        passing =
            List.any .done writing.mine

        key =
            String.fromInt mine.id

        others =
            List.length (stillWriting room writing) - 1
    in
    Html.Keyed.node "div"
        [ class "answer-screen" ]
        [ ( key
          , Html.form [ class "answer-form", id ("answer-form-" ++ key), onSubmit (PressedAnswer mine.id) ]
                [ div [ class "answer-prompt team-lagoon" ]
                    [ h1 [ class (promptSize writing.prompt), id "prompt" ] [ text writing.prompt ] ]
                , div [ class "answer-write" ]
                    [ div [ class "answer-who" ]
                        [ div [ class "arrive" ] [ Maybe.map Creature.wearing person |> Maybe.withDefault (text "") ]
                        , Html.label [ Attr.for ("answer-" ++ key) ]
                            [ text
                                (if passing then
                                    "Pass the phone to " ++ name

                                 else
                                    Ui.possessive name ++ " answer"
                                )
                            ]
                        ]
                    , Html.input
                        [ id ("answer-" ++ key)
                        , Attr.value answer
                        , onInput (TypedAnswer mine.id)
                        , Attr.maxlength 140
                        , Attr.placeholder "Write anything"
                        , Attr.autocomplete False
                        , Attr.attribute "enterkeyhint" "send"
                        ]
                        []
                    , button [ class "primary", id ("send-answer-" ++ key), Attr.type_ "submit", disabled (String.trim answer == "") ] [ text "Drop it in the bowl" ]
                    , p [ class "hint" ]
                        [ text
                            (if others == 0 && List.length room.people > 1 then
                                "You're the last one. The room is waiting!"

                             else
                                "Only the judge will see it, without your name."
                            )
                        ]
                    ]
                ]
          )
        , ( "read"
          , if things.judgeHere && not (List.isEmpty writing.done) then
                div [ class "answer-skip" ] [ readEarly model ]

            else
                text ""
          )
        ]


{-| For the judge, when somebody has wandered off.
-}
readEarly : FrontendModel -> Html FrontendMsg
readEarly model =
    if askedHere model Things.StartReading then
        confirmEarly

    else
        button [ class "quiet", id "read-early", onClick (Asked (InThings Things.StartReading)) ] [ text "Start reading without waiting" ]


confirmEarly : Html FrontendMsg
confirmEarly =
    Ui.confirmation "Read only the answers that are in?" "Read them" (InThings Things.StartReading)


{-| When the host controls are open, they are the ones asking.
-}
askedHere : FrontendModel -> Things.Action -> Bool
askedHere model action =
    model.confirming == Just (InThings action) && not model.hostOpen


waitingScreen : FrontendModel -> RoomView -> ThingsView -> Writing -> Html FrontendMsg
waitingScreen model room things writing =
    let
        waitingFor =
            stillWriting room writing

        done =
            List.filter (\person -> List.member person.id writing.done) room.people

        ready =
            List.isEmpty waitingFor && not (List.isEmpty done)

        edit mine =
            div [ class "done-row" ]
                [ span [] [ text (Ui.possessive (Ui.findPerson room (Just mine.id) |> Maybe.map .name |> Maybe.withDefault "This") ++ " answer is in") ]
                , button [ class "small", id ("edit-answer-" ++ String.fromInt mine.id), onClick (do (Things.EditAnswer mine.id)) ] [ text "Edit" ]
                ]
    in
    div [ class "between" ]
        [ div [ class "up-next team-lagoon prompt-tank" ]
            [ h1 [ class (promptSize writing.prompt), id "prompt" ] [ text writing.prompt ]
            , h2 [ id "things-status", Attr.attribute "aria-live" "polite" ]
                [ text
                    (if ready then
                        if things.judgeHere then
                            "Every answer is in"

                        else
                            "Every answer is in. Over to " ++ judgeName room things ++ "."

                     else
                        "Waiting for " ++ Ui.listNames (List.map .name waitingFor)
                    )
                ]
            , if things.judgeHere then
                if ready then
                    button [ class "primary", id "start-reading", onClick (do Things.StartReading) ] [ text "Read the answers" ]

                else if List.isEmpty done then
                    text ""

                else
                    readEarly model

              else
                text ""
            ]
        , div [ class "between-side waiting-side" ]
            [ div [ class "waiting-bowl" ]
                [ Bowl.view
                    { level = 0.25 + 0.6 * toFloat (List.length done) / toFloat (max 1 (List.length room.people))
                    , bubbles = List.length done
                    , mostBubbles = List.length room.people
                    , creatures = List.map Ui.look done |> List.take 5
                    }
                ]
            , if List.isEmpty writing.mine then
                text ""

              else
                div [ class "done" ] (List.map edit writing.mine)
            ]
        ]



-- READING


type alias ReadingNow =
    { prompt : String, total : Int, left : Int, answers : List AnswerView, revealed : Maybe Revealed }


readingScreen : FrontendModel -> RoomView -> ReadingNow -> Html FrontendMsg
readingScreen model room reading =
    div [ class "judge team-lagoon" ]
        [ div [ class "judge-side" ]
            [ h1 [ class (promptSize reading.prompt), id "prompt" ] [ text reading.prompt ]

            -- This stays the same height, so that the cards never move while
            -- somebody is tapping one.
            , p [ class "lead" ] [ text "Read these out loud. If somebody guesses right, the writer owns up. Then tap that answer." ]
            ]
        , div [ class "judge-main" ]
            [ div [ class "answers", id "answers" ] (List.map (answerCard model room) reading.answers)
            , p [ class "lead", id "left-to-guess" ]
                [ text
                    (if reading.left == 0 then
                        "That's all of them."

                     else
                        String.fromInt reading.left ++ " left to guess"
                    )
                ]
            , if askedHere model Things.NextPrompt then
                confirmNext reading

              else
                button
                    [ classList [ ( "primary", reading.left == 0 ), ( "secondary", reading.left > 0 ) ]
                    , id "next-prompt"
                    , nextRound reading
                    ]
                    [ text "Next round" ]
            ]
        ]


{-| Moving on by accident would skip the answers nobody has guessed.
-}
nextRound : ReadingNow -> Html.Attribute FrontendMsg
nextRound reading =
    onClick
        (if reading.left == 0 then
            do Things.NextPrompt

         else
            Asked (InThings Things.NextPrompt)
        )


confirmNext : ReadingNow -> Html FrontendMsg
confirmNext reading =
    Ui.confirmation (Ui.plural reading.left "answer hasn't" "answers haven't" ++ " been guessed. Move on anyway?") "Next round" (InThings Things.NextPrompt)


answerCard : FrontendModel -> RoomView -> AnswerView -> Html FrontendMsg
answerCard model room answer =
    let
        open =
            model.openAnswer == Just answer.id

        key =
            String.fromInt answer.id

        name who =
            Ui.findPerson room who |> Maybe.map .name |> Maybe.withDefault "someone who left"

        result =
            case answer.guessedBy of
                Just _ ->
                    span [ class "answer-result" ]
                        [ text
                            (if answer.guessedBy == answer.writtenBy then
                                name answer.writtenBy ++ " wrote this one. Tap to change who guessed it."

                             else
                                name answer.writtenBy ++ " wrote it, " ++ name answer.guessedBy ++ " got it"
                            )
                        ]

                Nothing ->
                    text ""

        pick person =
            button
                [ classList [ ( "guesser", True ), ( "chosen", answer.guessedBy == Just person.id ) ]
                , id ("guesser-" ++ String.fromInt person.id)
                , onClick (do (Things.Award answer.id (Just person.id)))
                , Ui.pressed (answer.guessedBy == Just person.id)
                ]
                [ span [ class "guesser-bubble" ] [ Creature.wearing person ], span [] [ text person.name ] ]
    in
    div [ classList [ ( "answer", True ), ( "open", open ), ( "guessed", answer.guessedBy /= Nothing ) ] ]
        [ button
            [ class "answer-row"
            , id ("answer-card-" ++ key)
            , onClick (PressedAnswerCard answer.id)
            , Attr.attribute "aria-expanded"
                (if open then
                    "true"

                 else
                    "false"
                )
            ]
            [ span [ class "answer-words" ]
                [ span [ class "answer-text" ] [ text answer.text ]
                , if open then
                    text ""

                  else
                    result
                ]
            , case ( open, Ui.findPerson room answer.guessedBy ) of
                ( False, Just person ) ->
                    span [ class "guesser-bubble small-bubble" ] [ Creature.wearing person ]

                _ ->
                    text ""
            ]
        , if open then
            div [ class "answer-pick" ]
                [ h2 [] [ text "Who guessed right?" ]

                -- The card stays open and the result goes underneath, so nothing
                -- else slides under a finger that taps twice.
                , div [ class "guessers" ] (List.map pick room.people)
                , result
                , if answer.guessedBy == Nothing then
                    text ""

                  else
                    button [ class "quiet", id "nobody-guessed", onClick (do (Things.Award answer.id Nothing)) ] [ text "Nobody yet, take the point back" ]
                ]

          else
            text ""
        ]


listeningScreen : FrontendModel -> RoomView -> ThingsView -> ReadingNow -> Html FrontendMsg
listeningScreen model room things reading =
    let
        -- What was still being typed on this phone when the reading started.
        leftOut =
            List.filter (\mine -> Dict.get mine.id model.answerDrafts |> Maybe.map (String.trim >> (/=) "") |> (==) (Just True)) room.mine
                |> List.map .name

        missed =
            if List.isEmpty leftOut then
                text ""

            else
                p [ class "lead", id "left-out" ]
                    [ text ("They started without " ++ Ui.possessive (Ui.listNames leftOut) ++ " answer. It's still here if the host goes back.") ]

        count =
            div [ class "listening-count" ]
                (if reading.left == 0 && reading.revealed /= Nothing then
                    [ span [ class "display-count", id "answers-left" ] [ text "All guessed!" ] ]

                 else
                    [ span [ class "display-count", id "answers-left" ] [ text (String.fromInt reading.left) ]
                    , span [] [ text "left to guess" ]
                    ]
                )
    in
    div [ class "between listening" ]
        [ case reading.revealed of
            Just answer ->
                div [ class "up-next team-lagoon prompt-tank revealing" ]
                    [ h2 [ id "prompt" ] [ text reading.prompt ]
                    , Html.Keyed.node "div" [ class "reveals" ] [ ( String.fromInt answer.id, reveal room answer ) ]
                    , count
                    ]

            Nothing ->
                div [ class "up-next team-lagoon prompt-tank" ]
                    [ h1 [ class (promptSize reading.prompt), id "prompt" ] [ text reading.prompt ]
                    , h2 []
                        [ text
                            (if reading.left == 0 then
                                "All guessed!"

                             else
                                "Listen to " ++ judgeName room things ++ " and guess who wrote what"
                            )
                        ]
                    , if reading.left == reading.total then
                        p [ class "lead" ] [ text "If one is yours, own up when somebody gets it." ]

                      else
                        text ""
                    , missed
                    , count
                    ]
        , div [ class "between-side" ] [ scores Nothing (Maybe.map .guessedBy reading.revealed) room things ]
        ]


{-| The answer everybody just heard, and the creature who wrote it.
-}
reveal : RoomView -> Revealed -> Html msg
reveal room answer =
    let
        writer =
            Ui.findPerson room (Just answer.writtenBy)

        name who =
            Ui.findPerson room (Just who) |> Maybe.map .name |> Maybe.withDefault "Someone who left"
    in
    div [ class "reveal", id "reveal", Attr.attribute "aria-live" "polite" ]
        [ p [ classList [ ( "reveal-answer", True ), ( "long", String.length answer.text > 45 ) ] ] [ text answer.text ]
        , div [ class "reveal-who" ]
            [ div [ class "reveal-creature showing-off" ] [ Maybe.map Creature.wearing writer |> Maybe.withDefault (text "") ]
            , div []
                [ h1 [] [ text (name answer.writtenBy ++ " wrote it") ]
                , if answer.guessedBy == answer.writtenBy then
                    text ""

                  else
                    p [ class "lead" ] [ text (name answer.guessedBy ++ " got it") ]
                ]
            ]
        , case answer.fact of
            Just fact ->
                p [ class "reveal-fact", id "reveal-fact" ] [ text fact ]

            Nothing ->
                text ""
        ]


{-| Long prompts step down so that they always fit.
-}
promptSize : String -> String
promptSize prompt =
    if String.length prompt > 80 then
        "prompt-long"

    else if String.length prompt > 40 then
        "prompt-medium"

    else
        "prompt-short"



-- SCORES


type alias Tally =
    { person : Person, points : Int }


tallies : RoomView -> ThingsView -> List Tally
tallies room things =
    room.people
        |> List.map (\person -> { person = person, points = Dict.get person.id things.points |> Maybe.withDefault 0 })
        |> List.sortBy (\tally -> ( -tally.points, tally.person.id ))


{-| `counted` is how far the final count has got, and `scorer` just got a point.
-}
scores : Maybe Int -> Maybe PlayerId -> RoomView -> ThingsView -> Html msg
scores counted scorer room things =
    let
        row tally =
            ( String.fromInt tally.person.id
            , div [ class "tally team-lagoon" ]
                [ span [ class "guesser-bubble small-bubble" ] [ Creature.wearing tally.person ]
                , span [ class "tally-name" ] [ text tally.person.name ]
                , case tally.person.title of
                    Just title ->
                        span [ class "tally-medal", Attr.title (Titles.name title) ] [ Medal.view title ]

                    Nothing ->
                        text ""
                , span
                    [ classList [ ( "tally-points", True ), ( "landed", scorer == Just tally.person.id ) ]
                    , id ("points-" ++ String.fromInt tally.person.id)
                    ]
                    [ text (String.fromInt (Finale.shown counted tally.points)) ]
                ]
            )
    in
    Html.Keyed.node "div"
        [ classList [ ( "tallies", True ), ( "crowd", List.length room.people > 7 ) ], id "scores" ]
        (tallies room things
            |> (if counted == Nothing then
                    identity

                else
                    -- In the order people joined, so the list doesn't give it away.
                    List.sortBy (.person >> .id)
               )
            |> List.map row
        )


overScreen : FrontendModel -> RoomView -> ThingsView -> Html FrontendMsg
overScreen model room things =
    let
        everyone =
            tallies room things

        winners =
            Things.leader everyone

        title =
            case List.map (.person >> .name) winners of
                [ one ] ->
                    one ++ " wins"

                [ one, two ] ->
                    one ++ " and " ++ two ++ " tie"

                _ ->
                    "It's a tie"
    in
    Finale.screen model
        room
        { best = List.map .points everyone |> List.maximum |> Maybe.withDefault 0
        , title = title
        , tint = "team-lagoon"
        , creatures = List.map (.person >> Ui.look) winners |> List.take 5
        , next =
            if room.isHost then
                button [ class "primary", id "play-again", onClick (Did PlayAgain) ] [ text "Play Things again" ]
                    :: Ui.switchButtons room

            else
                []
        , story = text ""
        , scores = \counted -> scores counted Nothing room things
        }



-- HOST CONTROLS


hostNow : FrontendModel -> RoomView -> ThingsView -> Html FrontendMsg
hostNow model room things =
    div [ class "host-body" ]
        [ case things.moment of
            WritingAnswers writing ->
                if model.confirming == Just (InThings Things.StartReading) then
                    confirmEarly

                else
                    button
                        [ class "secondary"
                        , id "host-start-reading"
                        , disabled (List.isEmpty writing.done)
                        , onClick
                            (if List.isEmpty (stillWriting room writing) then
                                do Things.StartReading

                             else
                                Asked (InThings Things.StartReading)
                            )
                        ]
                        [ text "Stop writing, start reading" ]

            ReadingAnswers reading ->
                if model.confirming == Just (InThings Things.NextPrompt) then
                    confirmNext reading

                else
                    button [ class "secondary", id "host-next-prompt", nextRound reading ] [ text "Go to the next round" ]

            _ ->
                text ""
        , if things.moment == GameOver then
            text ""

          else
            div [ class "host-group" ]
                [ h2 [] [ text "Who's judging" ]
                , div [ class "chips" ]
                    (List.map
                        (\person ->
                            button
                                [ classList [ ( "chip", True ), ( "team-lagoon", True ), ( "chosen", Just person.id == things.judge ) ]
                                , id ("judge-" ++ String.fromInt person.id)
                                , onClick (do (Things.SetJudge person.id))
                                , Ui.pressed (Just person.id == things.judge)
                                ]
                                [ Creature.wearing person, text person.name ]
                        )
                        room.people
                    )
                , if things.judgeHere then
                    text ""

                  else
                    button [ class "secondary", id "take-judge", onClick (do Things.ClaimJudge) ] [ text "Judge on this phone" ]
                ]
        , div [ class "host-group" ]
            (h2 [] [ text "Points" ]
                :: List.map
                    (\person ->
                        let
                            key =
                                String.fromInt person.id
                        in
                        div [ class "points team-lagoon" ]
                            [ span [] [ text person.name ]
                            , button [ class "round", id ("points-minus-" ++ key), onClick (do (Things.AdjustPoints person.id -1)), Attr.attribute "aria-label" ("Take a point from " ++ person.name) ] [ Icon.minus ]
                            , span [ class "points-total" ] [ text (String.fromInt (Dict.get person.id things.points |> Maybe.withDefault 0)) ]
                            , button [ class "round", id ("points-plus-" ++ key), onClick (do (Things.AdjustPoints person.id 1)), Attr.attribute "aria-label" ("Give a point to " ++ person.name) ] [ Icon.plus ]
                            ]
                    )
                    room.people
            )
        , undoButton "undo" model things
        ]


undoButton : String -> FrontendModel -> ThingsView -> Html FrontendMsg
undoButton key model things =
    if things.undoLosesAnswers && model.confirming == Just (InThings Things.UndoPrompt) then
        Ui.confirmation "Go back to picking a prompt? Everybody's answers are thrown away." "Go back" (InThings Things.UndoPrompt)

    else
        button
            [ class "secondary"
            , id key
            , disabled (not things.canUndo)
            , onClick
                (if things.undoLosesAnswers then
                    Asked (InThings Things.UndoPrompt)

                 else
                    Did Undo
                )
            ]
            [ Icon.back, text "Undo the last thing" ]


hostGame : FrontendModel -> ThingsView -> Html FrontendMsg
hostGame model things =
    div [ class "host-group" ]
        [ h2 [] [ text ("Things, round " ++ String.fromInt things.round) ]
        , case things.moment of
            WritingAnswers _ ->
                if model.confirming == Just (InThings Things.ChangePrompt) then
                    Ui.confirmation "Pick another prompt? Answers so far are thrown away." "Pick another" (InThings Things.ChangePrompt)

                else
                    button [ class "secondary", id "change-prompt", onClick (Asked (InThings Things.ChangePrompt)) ] [ text "Pick a different prompt" ]

            _ ->
                text ""
        , if things.moment == GameOver then
            p [] [ text "The game is over. Undo brings it back." ]

          else
            button [ class "secondary", id "host-finish", onClick (do Things.Finish) ] [ text "Finish the game now" ]
        , undoButton "undo-game" model things
        ]
