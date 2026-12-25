module ThingsView exposing (AnswerView, Mine, Moment(..), Revealed, ThingsView, forPhone)

{-| What one phone gets to know about a game of Things. The answers go only to
the judge's phone, and even the judge isn't told who wrote one until somebody
has guessed it. Then everybody gets to see it.
-}

import Caught
import Dict exposing (Dict)
import Things exposing (PlayerId, Stage(..))


type alias ThingsView =
    { round : Int
    , judge : Maybe PlayerId
    , judgeClaimed : Bool
    , judgeHere : Bool
    , points : Dict PlayerId Int
    , canUndo : Bool
    , undoLosesAnswers : Bool
    , moment : Moment
    }


type Moment
    = ChoosingPrompt (List String)
    | WritingAnswers { prompt : String, mine : List Mine, done : List PlayerId }
    | ReadingAnswers { prompt : String, total : Int, left : Int, answers : List AnswerView, revealed : Maybe Revealed }
    | GameOver


type alias Mine =
    { id : PlayerId, text : String, done : Bool }


{-| An answer that has been guessed, so it is no longer a secret. `fact` is
something true about the two of them, when there is something worth saying.
-}
type alias Revealed =
    { id : Int, text : String, writtenBy : PlayerId, guessedBy : PlayerId, fact : Maybe String }


type alias AnswerView =
    { id : Int, text : String, guessedBy : Maybe PlayerId, writtenBy : Maybe PlayerId }


forPhone : String -> Dict PlayerId { p | session : String, name : String } -> Things.Game -> ThingsView
forPhone session players game =
    let
        state =
            game.state

        judgeHere =
            state.judgeSession == Just session
    in
    { round = state.round
    , judge = state.judge
    , judgeClaimed = state.judgeSession /= Nothing
    , judgeHere = judgeHere
    , points = state.points
    , canUndo = not (List.isEmpty game.history)
    , undoLosesAnswers = Things.undoLosesAnswers game
    , moment =
        case state.stage of
            Choosing options ->
                ChoosingPrompt
                    (if judgeHere then
                        options

                     else
                        []
                    )

            Writing { prompt, answers } ->
                WritingAnswers
                    { prompt = prompt
                    , done = Dict.filter (\id answer -> answer.done && Dict.member id players) answers |> Dict.keys
                    , mine =
                        Dict.filter (\_ p -> p.session == session) players
                            |> Dict.keys
                            |> List.map
                                (\id ->
                                    case Dict.get id answers of
                                        Just answer ->
                                            -- A finished answer stays hidden, since the
                                            -- phone may be passed to someone else.
                                            { id = id
                                            , done = answer.done
                                            , text =
                                                if answer.done then
                                                    ""

                                                else
                                                    answer.text
                                            }

                                        Nothing ->
                                            { id = id, text = "", done = False }
                                )
                    }

            Reading { prompt, answers, latest } ->
                ReadingAnswers
                    { prompt = prompt
                    , total = List.length answers
                    , left = List.filter (\answer -> answer.guessedBy == Nothing) answers |> List.length
                    , answers =
                        if judgeHere then
                            List.map
                                (\answer ->
                                    { id = answer.id
                                    , text = answer.text
                                    , guessedBy = answer.guessedBy
                                    , writtenBy = Maybe.map (\_ -> answer.by) answer.guessedBy
                                    }
                                )
                                answers

                        else
                            []
                    , revealed =
                        List.filter (\answer -> Just answer.id == latest) answers
                            |> List.head
                            |> Maybe.andThen (\answer -> Maybe.map (\by -> Revealed answer.id answer.text answer.by by (Caught.fact players state answer.id)) answer.guessedBy)
                    }

            Over ->
                GameOver
    }
