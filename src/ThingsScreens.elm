module ThingsScreens exposing (answerFor, hostGame, hostNow, judgeScreen, screen)

{-| The screens for Things. Everyone writes, then only the judge's phone matters:
all the others show the prompt and the points, and can be put down.
-}

import Bowl
import Card
import Creature
import Dict
import Finale
import Game exposing (Action(..), PlayerId)
import Html exposing (Html, button, div, h1, h2, p, span, strong, text)
import Html.Attributes as Attr exposing (class, classList, disabled, id)
import Html.Events exposing (onClick, onInput, onSubmit)
import Html.Keyed
import Icon
import Medal
import Quiet
import RoomView exposing (Person, RoomView)
import Things
import ThingsView exposing (AnswerView, Mine, Moment(..), Revealed, Round, ThingsView)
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
            Just (readingScreen model room things reading)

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
            if Quiet.isQuiet model room then
                Quiet.listening model room things

            else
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
        , div [ class "between-side" ] [ scores Nothing Nothing (always "") room things ]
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


readingScreen : FrontendModel -> RoomView -> ThingsView -> Round -> Html FrontendMsg
readingScreen model room things reading =
    div [ class "judge reading team-lagoon" ]
        [ div [ class "judge-side" ]
            [ h1 [ class "reading-prompt", id "prompt" ] [ text reading.prompt ]
            , case Ui.findPerson room reading.turn of
                Just person ->
                    p []
                        [ text
                            ((if nothingYet room reading then
                                "Read every answer out loud. Then " ++ person.name ++ " guesses out loud who wrote one."

                              else
                                person.name ++ " guesses out loud."
                             )
                                ++ " When the writer owns up, tap the check on their answer. Nobody can guess yours."
                            )
                        ]

                Nothing ->
                    text ""
            , roster room things reading
            ]
        , div [ class "judge-main" ]
            [ answerPiles room things reading
            , if reading.turn == Nothing then
                text ""

              else if askedHere model Things.NextPrompt then
                confirmNext reading

              else
                button [ class "secondary", id "next-prompt", nextRound reading ] [ text "End round early" ]
            ]
        , turnBar room things reading
        ]


{-| The answers are being read out, or the first guess is still being made.
-}
nothingYet : RoomView -> Round -> Bool
nothingYet room reading =
    (reading.takeBack == Nothing) && (reading.revealed == Nothing) && List.length reading.stillIn == List.length room.people - 1


{-| Who is guessing, and the way to say they got it wrong, along the bottom of the
judge's phone. The button says what happens next, and under it why.
-}
turnBar : RoomView -> ThingsView -> Round -> Html FrontendMsg
turnBar room things reading =
    let
        slipped words =
            p [ class "slip", id "slip", Attr.attribute "role" "alert" ] [ text words ]

        bar faces title doing more action =
            div [ class "turn-bar", id "turn-bar" ]
                [ case reading.slip of
                    Just ThingsView.TheJudges ->
                        slipped "That one's yours, so it doesn't count. Nobody can guess the judge."

                    Just ThingsView.TheirOwn ->
                        slipped (title ++ " wrote that one, so somebody else must have guessed it. Tap whoever it was at the top.")

                    Nothing ->
                        text ""
                , div [ class "turn-bar-now" ]
                    [ faces
                    , div [ class "turn-bar-words", Attr.attribute "aria-live" "polite" ] [ strong [] [ text (title ++ doing) ], span [] [ text more ] ]
                    ]

                -- The next person's button is in the same place, so it settles
                -- first. Otherwise a double tap would skip them.
                , Html.Keyed.node "div"
                    []
                    [ ( Maybe.map String.fromInt reading.turn |> Maybe.withDefault "over", div [ class "settling" ] [ action ] ) ]
                ]
    in
    case Ui.findPerson room reading.turn of
        Just person ->
            bar (face person)
                person.name
                " is up"
                (case Ui.findPerson room reading.next of
                    Just next ->
                        if next.id == person.id then
                            "Nobody else is left to guess"

                        else
                            next.name ++ " is next"

                    Nothing ->
                        ""
                )
                (button [ class "primary verdict-wrong", id "wrong-guess", onClick (do (Things.GuessedWrong person.id)) ]
                    [ strong []
                        [ text
                            (if reading.next == Just person.id then
                                "Try again"

                             else
                                "Next turn"
                            )
                        ]
                    , span [] [ text (person.name ++ " guessed wrong") ]
                    ]
                )

        Nothing ->
            bar (text "")
                "Round over"
                ""
                (lastPoint room things reading ++ judgeName room things ++ " gets one for judging.")
                (button [ class "primary", id "next-prompt", nextRound reading ] [ text "Next round" ])


face : Person -> Html msg
face person =
    span [ class "guesser-bubble small-bubble" ] [ Creature.wearing person ]


{-| Everybody whoever is up has caught since their turn began.
-}
caughtThisTurn : RoomView -> Round -> Html msg
caughtThisTurn room reading =
    let
        caught =
            List.filterMap (\who -> Ui.findPerson room (Just who)) reading.haul
    in
    if List.isEmpty caught then
        span [ class "haul" ] []

    else
        div [ class "haul", id "haul", Attr.attribute "aria-label" ("Caught this turn: " ++ Ui.listNames (List.map .name caught)), Attr.attribute "role" "img" ]
            (span [] [ text "Caught" ] :: List.map face caught)


{-| Why the last guess is worth two.
-}
lastPoint : RoomView -> ThingsView -> Round -> String
lastPoint room things reading =
    case Ui.findPerson room reading.bonus of
        Just person ->
            "Only " ++ judgeName room things ++ " was left to guess, so " ++ person.name ++ " gets that point too. "

        Nothing ->
            ""


{-| Where somebody's points in a round that is over came from.
-}
earned : RoomView -> ThingsView -> Round -> Person -> String
earned room things reading person =
    let
        guesses =
            List.filter (\answer -> answer.guessedBy == Just person.id) reading.answers |> List.length
    in
    [ ( guesses == 1, "+1 for a guess" )
    , ( guesses > 1, "+" ++ String.fromInt guesses ++ " for guesses" )
    , ( reading.bonus == Just person.id, "+1 for " ++ Ui.possessive (judgeName room things) ++ " answer" )
    , ( things.judge == Just person.id, "+1 for judging" )
    ]
        |> List.filter Tuple.first
        |> List.map Tuple.second
        |> String.join ", "


type alias Seat =
    { person : Person, note : String, class : String }


{-| The order of play. Whoever is up comes first, then everybody still in, in
the order they will guess, then whoever is out, and the judge last.
-}
seats : RoomView -> ThingsView -> Round -> List Seat
seats room things reading =
    let
        isIn person =
            List.member person.id reading.stillIn

        isJudge person =
            Just person.id == things.judge

        seat person =
            if isJudge person then
                Seat person "judge" ""

            else if reading.turn == Just person.id then
                Seat person "up now" "up"

            else if reading.turn /= Nothing && reading.next == Just person.id then
                Seat person "next" "next"

            else if isIn person then
                Seat person
                    (if reading.turn == Nothing then
                        ""

                     else
                        "in"
                    )
                    ""

            else
                Seat person "out" "out"
    in
    List.map seat
        (List.filterMap (\id -> Ui.findPerson room (Just id)) reading.stillIn
            ++ List.filter (\person -> not (isIn person || isJudge person)) room.people
            ++ List.filter isJudge room.people
        )


{-| The order of play on the judge's phone, with whoever is up the biggest.
Tapping somebody who is in makes it their turn.
-}
roster : RoomView -> ThingsView -> Round -> Html FrontendMsg
roster room things reading =
    let
        spot { person, note, class } =
            let
                looks =
                    [ Attr.class ("spot " ++ class), id ("spot-" ++ String.fromInt person.id) ]

                inside =
                    [ face person, span [ Attr.class "spot-name" ] [ text person.name ], span [ Attr.class "spot-note" ] [ text note ] ]
            in
            ( String.fromInt person.id
            , if List.member person.id reading.stillIn && reading.turn /= Just person.id && reading.turn /= Nothing then
                button (Attr.attribute "aria-label" ("Make it " ++ Ui.possessive person.name ++ " turn") :: onClick (do (Things.SetTurn person.id)) :: looks) inside

              else
                div looks inside
            )
    in
    Html.Keyed.node "div" [ class "roster", id "roster" ] (List.map spot (seats room things reading))


{-| The order of play and the points in one list, on every other screen. Once the
round is over nobody is up, so it goes back to the scores with the best first,
and says where this round's points came from.
-}
lineup : RoomView -> ThingsView -> Round -> Html msg
lineup room things reading =
    let
        scorer =
            Maybe.map .guessedBy reading.revealed

        row { person, note, class } =
            ( String.fromInt person.id
            , div [ Attr.class ("tally team-lagoon seat-row " ++ class), id ("spot-" ++ String.fromInt person.id) ]
                [ face person
                , div [ Attr.class "tally-name" ]
                    [ span [ Attr.class "seat-name" ] [ text person.name ]
                    , span [ Attr.class "seat-note" ] [ text note ]
                    ]
                , pointsOf Nothing scorer { person = person, points = Dict.get person.id things.points |> Maybe.withDefault 0 }
                ]
            )
    in
    if reading.turn == Nothing then
        scores Nothing scorer (earned room things reading) room things

    else
        Html.Keyed.node "div"
            [ classList [ ( "tallies", True ), ( "crowd", List.length room.people > 7 ) ], id "scores" ]
            (List.map row (seats room things reading))


{-| Moving on by accident would cut the guessing short.
-}
nextRound : Round -> Html.Attribute FrontendMsg
nextRound reading =
    onClick
        (if reading.turn == Nothing then
            do Things.NextPrompt

         else
            Asked (InThings Things.NextPrompt)
        )


confirmNext : Round -> Html FrontendMsg
confirmNext reading =
    Ui.confirmation (Ui.plural (List.length reading.stillIn) "person is" "people are" ++ " still in. Move on anyway?") "Next round" (InThings Things.NextPrompt)


{-| What can still be guessed, and below it what has been, with the latest first.
Taps do nothing for a moment after a pile changes, because the next answer has
just moved under the judge's finger.
-}
answerPiles : RoomView -> ThingsView -> Round -> Html FrontendMsg
answerPiles room things reading =
    let
        ( guessed, open ) =
            List.partition (\answer -> answer.guessedBy /= Nothing) reading.answers

        latestFirst =
            List.sortBy (\answer -> Maybe.map .id reading.revealed /= Just answer.id |> boolToInt) guessed

        boolToInt yes =
            if yes then
                1

            else
                0

        -- By answer, so that only a card that is new here acts out its signing.
        signedPile name =
            List.map (\answer -> ( String.fromInt answer.id, signedCard room answer ))
                >> Html.Keyed.node "div" [ class "pile signed-pile", id name ]
    in
    div [ class "answers", id "answers" ]
        [ div [ class "pile-head" ]
            [ h2 []
                [ text
                    (if reading.turn == Nothing && not (List.isEmpty open) then
                        "Unguessed"

                     else
                        "Answers"
                    )
                ]
            , takeBack room reading
            ]
        , Html.Keyed.node "div"
            []
            [ ( String.fromInt (List.length guessed)
              , case ( Ui.findPerson room reading.turn, open ) of
                    ( _, [] ) ->
                        text ""

                    ( Just person, _ ) ->
                        div [ class "pile settling", id "open-answers" ] (List.map (openCard person) open)

                    ( Nothing, _ ) ->
                        signedPile "unguessed" open
              )
            ]
        , if List.isEmpty guessed then
            text ""

          else
            div [ class "guessed-pile" ] [ div [ class "pile-head" ] [ h2 [] [ text "Guessed" ] ], signedPile "guessed" latestFirst ]
        ]


{-| Only there when there is something to take back, and it says what.
-}
takeBack : RoomView -> Round -> Html FrontendMsg
takeBack room reading =
    let
        undo who words =
            button [ class "quiet", id "take-back", onClick (do Things.UndoTurn) ]
                [ Icon.back, span [] [ text (words (Ui.findPerson room (Just who) |> Maybe.map (.name >> Ui.possessive))) ] ]
    in
    case reading.takeBack of
        Just (Things.PointOf who) ->
            undo who (Maybe.map (\whose -> "Undo " ++ whose ++ " point") >> Maybe.withDefault "Undo the last point")

        Just (Things.TurnOf who) ->
            undo who (Maybe.map (\whose -> "Back to " ++ whose ++ " turn") >> Maybe.withDefault "Back to the last turn")

        Nothing ->
            text ""


{-| An answer nobody has guessed yet. They all look the same, the judge's own as
well, so a peek at the phone gives nothing away.
-}
openCard : Person -> AnswerView -> Html FrontendMsg
openCard guesser answer =
    div [ class "answer" ]
        [ p [ class "answer-text" ] [ text answer.text ]
        , button
            [ class "verdict-right"
            , id ("right-" ++ String.fromInt answer.id)
            , Attr.attribute "aria-label" (guesser.name ++ " got this right")
            , onClick (do (Things.GuessedRight answer.id guesser.id))
            ]
            [ Icon.check ]
        ]


signedCard : RoomView -> AnswerView -> Html msg
signedCard room answer =
    Card.signed
        { words = answer.text
        , owner = Ui.findPerson room answer.writtenBy
        , sticker = Maybe.map (Just >> Ui.findPerson room) answer.guessedBy
        }


listeningScreen : FrontendModel -> RoomView -> ThingsView -> Round -> Html FrontendMsg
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

        isMine person =
            List.any (\mine -> mine.id == person.id) room.mine
    in
    div [ class "between listening" ]
        [ case reading.revealed of
            Just answer ->
                div [ classList [ ( "up-next team-lagoon prompt-tank revealing", True ), ( "round-over", reading.turn == Nothing ), ( "streak", List.length reading.haul > 1 ) ] ]
                    [ h2 [ id "prompt" ] [ text reading.prompt ]
                    , Html.Keyed.node "div" [ class "reveals" ] [ ( String.fromInt answer.id, reveal room answer ) ]
                    , if List.length reading.haul > 1 && reading.turn /= Nothing then
                        caughtThisTurn room reading

                      else
                        text ""
                    , p [ class "lead", id "turn-now" ]
                        [ text
                            (case Ui.findPerson room reading.turn of
                                Just person ->
                                    if person.id /= answer.guessedBy then
                                        person.name ++ " is up next"

                                    else if isMine person then
                                        person.name ++ ", guess again"

                                    else
                                        person.name ++ " gets another guess"

                                Nothing ->
                                    "Round over. " ++ lastPoint room things reading
                            )
                        ]
                    , nextUp room reading
                    , unguessed room reading
                    ]

            Nothing ->
                div [ class "up-next team-lagoon prompt-tank" ]
                    [ h2 [ class (promptSize reading.prompt), id "prompt" ] [ text reading.prompt ]
                    , div [ class "turn-now", id "turn-now", Attr.attribute "aria-live" "polite" ]
                        (case Ui.findPerson room reading.turn of
                            Just person ->
                                [ Html.Keyed.node "div" [] [ ( String.fromInt person.id, div [ class "reveal-creature" ] [ Creature.wearing person ] ) ]
                                , h1 []
                                    [ text
                                        (case ( isMine person, nothingYet room reading ) of
                                            ( True, True ) ->
                                                person.name ++ ", you guess first"

                                            ( True, False ) ->
                                                person.name ++ ", guess out loud"

                                            ( False, True ) ->
                                                person.name ++ " guesses first"

                                            ( False, False ) ->
                                                person.name ++ " is guessing"
                                        )
                                    ]
                                ]

                            Nothing ->
                                [ h1 [] [ text "Round over" ] ]
                        )
                    , if reading.turn == Nothing then
                        p [ class "lead" ] [ text (lastPoint room things reading) ]

                      else
                        p [ class "lead", id "what-to-do" ] [ text (whatToDo room things reading) ]
                    , nextUp room reading
                    , unguessed room reading
                    , missed
                    ]
        , div [ class "between-side" ]
            [ lineup room things reading ]
        ]


{-| So that whoever is next can start thinking.
-}
nextUp : RoomView -> Round -> Html msg
nextUp room reading =
    case ( reading.next == reading.turn, Ui.findPerson room reading.next ) of
        ( False, Just person ) ->
            div [ class "next-up", id "next-up" ] [ face person, span [] [ text (person.name ++ " is next") ] ]

        _ ->
            text ""


{-| What nobody guessed, once the round is over: the judge's answer, and that of
whoever was left.
-}
unguessed : RoomView -> Round -> Html msg
unguessed room reading =
    let
        row answer =
            case ( answer.guessedBy, Ui.findPerson room answer.writtenBy ) of
                ( Nothing, Just person ) ->
                    Just (div [ class "unguessed-row" ] [ face person, p [] [ strong [] [ text (person.name ++ " wrote ") ], text answer.text ] ])

                _ ->
                    Nothing
    in
    if reading.turn == Nothing then
        div [ class "unguessed-rows", id "unguessed" ] (List.filterMap row reading.answers)

    else
        text ""


{-| Guessing happens out loud and only the judge taps anything, so every phone
says so. Whoever is guessing and everybody else have different jobs, so a phone
only says what the people holding it have to do.
-}
whatToDo : RoomView -> ThingsView -> Round -> String
whatToDo room things reading =
    let
        guessing person =
            Just person.id == reading.turn

        guesser =
            Ui.findPerson room reading.turn |> Maybe.map .name |> Maybe.withDefault "somebody"

        judge =
            judgeName room things

        ownUp =
            "f it's yours, own up, and " ++ judge ++ " marks it."

        guess =
            if nothingYet room reading then
                "First, " ++ judge ++ " reads every answer out loud. Then say who wrote one."

            else
                "Say who wrote what. " ++ judge ++ " marks it."
    in
    case ( List.any guessing room.mine, List.all guessing room.mine ) of
        ( True, True ) ->
            guess

        ( True, False ) ->
            guess ++ " Anybody else here: i" ++ ownUp

        _ ->
            if nothingYet room reading then
                "First, " ++ judge ++ " reads every answer out loud. Then " ++ guesser ++ " says who wrote one. I" ++ ownUp

            else
                guesser ++ " says out loud who wrote what. I" ++ ownUp


{-| The answer everybody just heard. Its writer pops up behind it and signs it,
and then whoever guessed it is stuck on top.
-}
reveal : RoomView -> Revealed -> Html msg
reveal room answer =
    div [ class "reveal", id "reveal", Attr.attribute "aria-live" "polite" ]
        [ Card.signed
            { words = answer.text
            , owner = Ui.findPerson room (Just answer.writtenBy)
            , sticker = Just (Ui.findPerson room (Just answer.guessedBy))
            }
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
`note` goes under a name.
-}
scores : Maybe Int -> Maybe PlayerId -> (Person -> String) -> RoomView -> ThingsView -> Html msg
scores counted scorer note room things =
    let
        row tally =
            ( String.fromInt tally.person.id
            , div [ class "tally team-lagoon" ]
                [ span [ class "guesser-bubble small-bubble" ] [ Creature.wearing tally.person ]
                , div [ class "tally-name" ]
                    [ text tally.person.name
                    , case note tally.person of
                        "" ->
                            text ""

                        words ->
                            span [ class "seat-note", id ("note-" ++ String.fromInt tally.person.id) ] [ text words ]
                    ]
                , case tally.person.title of
                    Just title ->
                        span [ class "tally-medal", Attr.title (Titles.name title) ] [ Medal.view title ]

                    Nothing ->
                        text ""
                , pointsOf counted scorer tally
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


pointsOf : Maybe Int -> Maybe PlayerId -> Tally -> Html msg
pointsOf counted scorer tally =
    span
        [ classList [ ( "tally-points", True ), ( "landed", scorer == Just tally.person.id ) ]
        , id ("points-" ++ String.fromInt tally.person.id)
        ]
        [ text (String.fromInt (Finale.shown counted tally.points)) ]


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
        , scores = \counted -> scores counted Nothing (always "") room things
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
