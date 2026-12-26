module ThingsView exposing (AnswerView, Mine, Moment(..), Revealed, Round, Slip(..), ThingsView, forPhone)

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
    | ReadingAnswers Round
    | GameOver


{-| `turn` is whoever is guessing, and nobody once the round is over. `next` is
who a wrong guess passes it to. `haul` is who has been caught since the turn
began. `bonus` got the point for the judge's answer.
-}
type alias Round =
    { prompt : String
    , answers : List AnswerView
    , revealed : Maybe Revealed
    , turn : Maybe PlayerId
    , next : Maybe PlayerId
    , stillIn : List PlayerId
    , haul : List PlayerId
    , bonus : Maybe PlayerId
    , slip : Maybe Slip
    , takeBack : Maybe Things.LastTurn
    }


{-| The judge tapped an answer that can't have been guessed. It says whose but not
which, so that a peek at the phone gives nothing away.
-}
type Slip
    = TheirOwn
    | TheJudges


type alias Mine =
    { id : PlayerId, text : String, done : Bool }


{-| An answer that has been guessed, so it is no longer a secret. `fact` is
something true about the two of them, when there is something worth saying.
-}
type alias Revealed =
    { id : Int, text : String, writtenBy : PlayerId, guessedBy : PlayerId, fact : Maybe String }


{-| Nothing in here says which one is the judge's own until the round is over.
-}
type alias AnswerView =
    { id : Int, text : String, guessedBy : Maybe PlayerId, writtenBy : Maybe PlayerId }


{-| `champ` is whoever came into this game with the crown.
-}
forPhone : String -> Dict PlayerId { p | session : String, name : String } -> Maybe PlayerId -> Things.Game -> ThingsView
forPhone session players champ game =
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

            Reading reading ->
                let
                    { answers, bonus } =
                        reading
                in
                ReadingAnswers
                    { prompt = reading.prompt
                    , turn = reading.turn
                    , next = Maybe.andThen (Things.upNext players state reading) reading.turn
                    , stillIn = Things.stillIn players state reading
                    , haul = reading.haul
                    , bonus = bonus
                    , slip =
                        if judgeHere then
                            List.filter (\answer -> Just answer.id == reading.slip) answers
                                |> List.head
                                |> Maybe.map
                                    (\answer ->
                                        if Just answer.by == state.judge then
                                            TheJudges

                                        else
                                            TheirOwn
                                    )

                        else
                            Nothing
                    , takeBack = Things.takeableBack game
                    , answers =
                        -- Everybody finds out who wrote the rest once there is
                        -- nothing left to guess.
                        if judgeHere || reading.turn == Nothing then
                            List.map
                                (\answer ->
                                    { id = answer.id
                                    , text = answer.text
                                    , guessedBy = answer.guessedBy
                                    , writtenBy =
                                        -- There is nothing left to give away
                                        -- once the round is over.
                                        if answer.guessedBy /= Nothing || reading.turn == Nothing then
                                            Just answer.by

                                        else
                                            Nothing
                                    }
                                )
                                answers

                        else
                            []
                    , revealed =
                        List.filter (\answer -> Just answer.id == reading.latest) answers
                            |> List.head
                            |> Maybe.andThen (\answer -> Maybe.map (\by -> Revealed answer.id answer.text answer.by by (Caught.fact champ players (beforeBonus bonus state) answer.id)) answer.guessedBy)
                    }

            Over ->
                GameOver
    }


{-| The points as the last guess left them, since taking the lead is about the
guess. The bonus and the point for judging land together, so they cancel out.
-}
beforeBonus : Maybe PlayerId -> Things.State -> Things.State
beforeBonus bonus state =
    let
        less who =
            Maybe.map (\id -> Dict.update id (Maybe.map (\points -> points - 1))) who |> Maybe.withDefault identity
    in
    if bonus == Nothing then
        state

    else
        { state | points = state.points |> less bonus |> less state.judge }
