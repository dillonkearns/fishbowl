module Things exposing
    ( Action(..)
    , Answer
    , Game
    , PlayerId
    , Read
    , Stage(..)
    , State
    , WrittenAnswer
    , apply
    , fewestPlayers
    , forget
    , leader
    , start
    , undo
    , undoLosesAnswers
    )

{-| The rules of Things. A judge reads out a prompt, everybody writes an answer,
and the judge reads the answers aloud while the room guesses who wrote what.
Points go to people, not teams.

Like Fishbowl, there are no dead ends: a host can do anything the judge can.

-}

import Dict exposing (Dict)
import Prompts
import Random
import Random.List
import Set exposing (Set)


type alias PlayerId =
    Int


type alias Game =
    { state : State
    , history : List State
    , seen : Set String
    , seed : Random.Seed
    }


{-| Everything that undo brings back.
-}
type alias State =
    { round : Int
    , judge : Maybe PlayerId

    -- The one phone that gets to see the answers. Nobody's until it is claimed.
    , judgeSession : Maybe String
    , judged : Dict PlayerId Int
    , points : Dict PlayerId Int
    , log : List Read
    , stage : Stage
    }


{-| What became of an answer. `place` is when in the round it was guessed: a
bigger number is later, and it is 0 until somebody guesses it. `text` is for
quoting at the end, and only games from before it was kept go without.
-}
type alias Read =
    { round : Int, card : Int, by : PlayerId, guessedBy : Maybe PlayerId, place : Int, text : Maybe String }


type Stage
    = Choosing (List String)
    | Writing { prompt : String, answers : Dict PlayerId WrittenAnswer }
    | Reading { prompt : String, answers : List Answer, latest : Maybe Int }
    | Over


type alias WrittenAnswer =
    { text : String, done : Bool }


{-| `latest` is the answer guessed last, for the whole room to see.
The id is the place in the shuffled order, so it says nothing about the writer.
-}
type alias Answer =
    { id : Int, by : PlayerId, text : String, guessedBy : Maybe PlayerId }


type Action
    = ClaimJudge
    | ReleaseJudge
    | SetJudge PlayerId
    | PickPrompt String
    | OtherPrompts
    | ChangePrompt
    | UndoPrompt
    | WriteAnswer PlayerId String
    | EditAnswer PlayerId
    | StartReading
    | Award Int (Maybe PlayerId)
    | NextPrompt
    | AdjustPoints PlayerId Int
    | Finish


{-| With only two people there is nothing to guess.
-}
fewestPlayers : Int
fewestPlayers =
    3


type alias Players p =
    Dict PlayerId { p | session : String }


start : Set String -> Random.Seed -> Players p -> Game
start seen seed players =
    { state =
        { round = 1
        , judge = nextJudge players Dict.empty
        , judgeSession = Nothing
        , judged = Dict.empty
        , points = Dict.empty
        , log = []
        , stage = Choosing []
        }
    , history = []
    , seen = seen
    , seed = seed
    }
        |> offerPrompts


apply : { session : String, isHost : Bool, players : Players p } -> Action -> Game -> Game
apply { session, isHost, players } action game =
    let
        state =
            game.state

        owns id =
            Maybe.map .session (Dict.get id players) == Just session

        asHost change =
            if isHost then
                change

            else
                game

        asJudge change =
            if isHost || state.judgeSession == Just session then
                change

            else
                game

        set next =
            { game | state = next }

        setAnswer id change =
            case state.stage of
                Writing w ->
                    if owns id then
                        set { state | stage = Writing { w | answers = Dict.update id change w.answers } }

                    else
                        game

                _ ->
                    game
    in
    case action of
        ClaimJudge ->
            case state.stage of
                Choosing _ ->
                    let
                        mine =
                            Dict.filter (\_ p -> p.session == session) players |> Dict.keys
                    in
                    set
                        { state
                            | judgeSession = Just session
                            , judge =
                                if List.any (\id -> Just id == state.judge) mine || List.isEmpty mine then
                                    state.judge

                                else
                                    List.head mine
                        }

                Over ->
                    game

                _ ->
                    asHost (set { state | judgeSession = Just session })

        ReleaseJudge ->
            case state.stage of
                Choosing _ ->
                    asJudge (set { state | judgeSession = Nothing })

                _ ->
                    game

        SetJudge id ->
            case Dict.get id players of
                Just player ->
                    asHost (set { state | judge = Just id, judgeSession = Just player.session })

                Nothing ->
                    game

        PickPrompt raw ->
            case ( state.stage, cleanText raw ) of
                ( _, "" ) ->
                    game

                ( Choosing _, prompt ) ->
                    let
                        remembered =
                            remember game
                    in
                    asJudge
                        { remembered
                            | seen = Set.insert prompt game.seen
                            , state = { state | stage = Writing { prompt = prompt, answers = Dict.empty } }
                        }

                _ ->
                    game

        OtherPrompts ->
            case state.stage of
                Choosing _ ->
                    asJudge (offerPrompts game)

                _ ->
                    game

        ChangePrompt ->
            case state.stage of
                Writing _ ->
                    asJudge (remember game |> toChoosing)

                _ ->
                    game

        UndoPrompt ->
            if undoLosesAnswers game then
                asHost (stepBack game)

            else
                game

        WriteAnswer id raw ->
            if cleanText raw == "" then
                game

            else
                setAnswer id (\_ -> Just { text = cleanText raw, done = True })

        EditAnswer id ->
            setAnswer id (Maybe.map (\answer -> { answer | done = False }))

        StartReading ->
            case state.stage of
                Writing w ->
                    let
                        finished =
                            Dict.toList w.answers
                                |> List.filter (\( id, answer ) -> answer.done && Dict.member id players)

                        ( order, seed ) =
                            Random.step (Random.List.shuffle finished) game.seed

                        remembered =
                            remember game
                    in
                    if List.isEmpty finished then
                        game

                    else
                        asJudge
                            { remembered
                                | seed = seed
                                , state =
                                    { state
                                        | log = List.indexedMap (\i ( id, answer ) -> { round = state.round, card = i + 1, by = id, guessedBy = Nothing, place = 0, text = Just answer.text }) order ++ state.log
                                        , stage =
                                            Reading
                                                { prompt = w.prompt
                                                , latest = Nothing
                                                , answers = List.indexedMap (\i ( id, answer ) -> { id = i + 1, by = id, text = answer.text, guessedBy = Nothing }) order
                                                }
                                    }
                            }

                _ ->
                    game

        Award card who ->
            case state.stage of
                Reading r ->
                    case List.filter (\answer -> answer.id == card) r.answers of
                        [ before ] ->
                            if before.guessedBy == who || Maybe.withDefault False (Maybe.map (\id -> not (Dict.member id players)) who) then
                                game

                            else
                                let
                                    remembered =
                                        remember game

                                    change answer =
                                        if answer.id == card then
                                            { answer | guessedBy = who }

                                        else
                                            answer
                                in
                                asJudge
                                    { remembered
                                        | state =
                                            { state
                                                | points = state.points |> addPoints -1 before.guessedBy |> addPoints 1 who
                                                , log = logGuess state.round card who state.log
                                                , stage = Reading { r | answers = List.map change r.answers, latest = Maybe.map (\_ -> card) who }
                                            }
                                    }

                        _ ->
                            game

                _ ->
                    game

        NextPrompt ->
            case state.stage of
                Reading _ ->
                    let
                        remembered =
                            remember game

                        judged =
                            addPoints 1 state.judge state.judged
                    in
                    asJudge
                        ({ remembered
                            | state =
                                { state
                                    | round = state.round + 1
                                    , judged = judged
                                    , judge = nextJudge players judged
                                    , judgeSession = Nothing
                                }
                         }
                            |> toChoosing
                        )

                _ ->
                    game

        AdjustPoints id delta ->
            let
                remembered =
                    remember game
            in
            asHost { remembered | state = { state | points = addPoints delta (Just id) state.points } }

        Finish ->
            if state.stage == Over then
                game

            else
                let
                    remembered =
                        remember game
                in
                asHost { remembered | state = { state | stage = Over } }


{-| Someone was removed. If the room was waiting for them to judge, ask someone else.
-}
forget : PlayerId -> Players p -> Game -> Game
forget id players game =
    let
        state =
            game.state
    in
    case ( state.stage, state.judge == Just id ) of
        ( Choosing _, True ) ->
            { game | state = { state | judge = nextJudge players state.judged, judgeSession = Nothing } }

        _ ->
            game


{-| Correcting who guessed an answer doesn't change when it was guessed.
-}
logGuess : Int -> Int -> Maybe PlayerId -> List Read -> List Read
logGuess round card who log =
    let
        next =
            List.filter (\read -> read.round == round) log |> List.map .place |> List.maximum |> Maybe.withDefault 0 |> (+) 1
    in
    List.map
        (\read ->
            if read.round /= round || read.card /= card then
                read

            else
                { read
                    | guessedBy = who
                    , place =
                        if who == Nothing then
                            0

                        else if read.place > 0 then
                            read.place

                        else
                            next
                }
        )
        log


addPoints : Int -> Maybe PlayerId -> Dict PlayerId Int -> Dict PlayerId Int
addPoints delta who =
    case who of
        Just id ->
            Dict.update id (Maybe.withDefault 0 >> (+) delta >> Just)

        Nothing ->
            identity


{-| Whoever has judged the least, in the order people joined.
-}
nextJudge : Players p -> Dict PlayerId Int -> Maybe PlayerId
nextJudge players judged =
    Dict.keys players
        |> List.sortBy (\id -> ( Dict.get id judged |> Maybe.withDefault 0, id ))
        |> List.head


toChoosing : Game -> Game
toChoosing game =
    let
        state =
            game.state
    in
    offerPrompts { game | state = { state | stage = Choosing [] } }


{-| Three prompts this room hasn't played, and not the three on offer now.
-}
offerPrompts : Game -> Game
offerPrompts game =
    let
        state =
            game.state

        current =
            case state.stage of
                Choosing options ->
                    options

                _ ->
                    []

        others =
            List.filter (\prompt -> not (List.member prompt current)) Prompts.all

        unseen =
            List.filter (\prompt -> not (Set.member prompt game.seen)) others

        pool =
            if List.length unseen < 3 then
                others

            else
                unseen

        ( shuffled, seed ) =
            Random.step (Random.List.shuffle pool) game.seed
    in
    { game | seed = seed, state = { state | stage = Choosing (List.take 3 shuffled) } }


cleanText : String -> String
cleanText =
    String.words >> String.join " " >> String.left 140


{-| Everyone with the most points.
-}
leader : List { p | points : Int } -> List { p | points : Int }
leader people =
    let
        best =
            List.map .points people |> List.maximum |> Maybe.withDefault 0
    in
    List.filter (\person -> person.points == best) people



-- UNDO


remember : Game -> Game
remember game =
    { game | history = List.take 60 (game.state :: game.history) }


{-| The next step back is to before this prompt, which throws away everything
people are writing.
-}
undoLosesAnswers : Game -> Bool
undoLosesAnswers game =
    case ( game.state.stage, List.map .stage game.history ) of
        ( Writing _, (Writing _) :: _ ) ->
            False

        ( Writing _, _ :: _ ) ->
            True

        _ ->
            False


{-| Step back once, unless that loses answers. A second tap on undo can get here
before the phone has been told what the first one did, so that takes `UndoPrompt`.
-}
undo : Game -> Game
undo game =
    if undoLosesAnswers game then
        game

    else
        stepBack game


{-| Answers written since then are kept, and the answers stay with whichever
phone is judging now.
-}
stepBack : Game -> Game
stepBack game =
    case game.history of
        [] ->
            game

        previous :: older ->
            let
                now =
                    game.state

                sameRound =
                    previous.round == now.round
            in
            { game
                | history = older
                , state =
                    { previous
                        | judge =
                            if sameRound then
                                now.judge

                            else
                                previous.judge
                        , judgeSession =
                            if sameRound then
                                now.judgeSession

                            else
                                previous.judgeSession
                        , stage =
                            case ( previous.stage, now.stage ) of
                                ( Writing _, Writing _ ) ->
                                    now.stage

                                _ ->
                                    previous.stage
                    }
            }
