module Things exposing
    ( Action(..)
    , Answer
    , Game
    , LastTurn(..)
    , PlayerId
    , Read
    , Round
    , Stage(..)
    , State
    , WrittenAnswer
    , apply
    , fewestPlayers
    , forget
    , leader
    , start
    , stillIn
    , takeableBack
    , undo
    , undoLosesAnswers
    , upNext
    )

{-| The rules of Things. A judge reads out a prompt, everybody writes an answer,
and the judge reads the answers aloud while the room guesses who wrote what.
Points go to people, not teams.

People take turns. A right guess is a point and another guess, and whoever wrote
that answer is out for the round. A wrong guess passes the turn on. The judge
can't be guessed: whoever makes the last guess gets a point for the judge's
answer too, and the judge gets one for judging.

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
quoting at the end, and only games from before it was kept go without. `judge`
says that the judge wrote it, so nobody was allowed to guess it.
-}
type alias Read =
    { round : Int, card : Int, by : PlayerId, guessedBy : Maybe PlayerId, place : Int, text : Maybe String, judge : Bool }


type Stage
    = Choosing (List String)
    | Writing { prompt : String, answers : Dict PlayerId WrittenAnswer }
    | Reading Round
    | Over


{-| `latest` is the answer guessed last, for the whole room to see, until the
turn passes. `turn` is whoever is guessing, and nobody once the round is over.
`haul` is who they have caught since their turn began, in order. `bonus` is who
got the point for the judge's answer. `slip` is an answer the judge tapped
that can't have been guessed: the guesser's own, or the judge's.
-}
type alias Round =
    { prompt : String
    , answers : List Answer
    , latest : Maybe Int
    , turn : Maybe PlayerId
    , haul : List PlayerId
    , bonus : Maybe PlayerId
    , slip : Maybe Int
    }


type alias WrittenAnswer =
    { text : String, done : Bool }


{-| The id is the place in the shuffled order, so it says nothing about the writer.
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
      -- These say who was up, so that a second tap can't count for the next person.
    | GuessedRight Int PlayerId
    | GuessedWrong PlayerId
    | SetTurn PlayerId
    | UndoTurn
    | NextPrompt
    | AdjustPoints PlayerId Int
    | Finish


{-| Whose right guess it was, or whose turn it was before somebody else's.
-}
type LastTurn
    = PointOf PlayerId
    | TurnOf PlayerId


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

        passTo next r =
            let
                remembered =
                    remember game
            in
            { remembered | state = { state | stage = Reading { r | turn = next, latest = Nothing, haul = [], slip = Nothing } } }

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
                    asHost
                        (set
                            ({ state
                                | judge = Just id
                                , judgeSession = Just player.session
                                , log =
                                    case state.stage of
                                        Reading _ ->
                                            List.map
                                                (\read ->
                                                    { read
                                                        | judge =
                                                            if read.round == state.round then
                                                                read.by == id

                                                            else
                                                                read.judge
                                                    }
                                                )
                                                state.log

                                        _ ->
                                            state.log
                             }
                                |> settle players
                            )
                        )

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
                asHost (stepBack players game)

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
                                        | log = List.indexedMap (\i ( id, answer ) -> { round = state.round, card = i + 1, by = id, guessedBy = Nothing, place = 0, text = Just answer.text, judge = Just id == state.judge }) order ++ state.log
                                        , stage =
                                            Reading
                                                { prompt = w.prompt
                                                , answers = List.indexedMap (\i ( id, answer ) -> { id = i + 1, by = id, text = answer.text, guessedBy = Nothing }) order
                                                , latest = Nothing

                                                -- The turn moves on from the judge.
                                                , turn = state.judge
                                                , haul = []
                                                , bonus = Nothing
                                                , slip = Nothing
                                                }
                                    }
                                        |> settle players
                            }

                _ ->
                    game

        GuessedRight card who ->
            case state.stage of
                Reading r ->
                    case ( r.turn == Just who, List.filter (\answer -> answer.id == card && answer.guessedBy == Nothing) r.answers ) of
                        ( True, [ answer ] ) ->
                            if answer.by == who || Just answer.by == state.judge then
                                asJudge (set { state | stage = Reading { r | slip = Just card } })

                            else
                                let
                                    remembered =
                                        remember game

                                    change other =
                                        if other.id == card then
                                            { other | guessedBy = Just who }

                                        else
                                            other
                                in
                                asJudge
                                    { remembered
                                        | state =
                                            { state
                                                | points = addPoints 1 (Just who) state.points
                                                , log = logGuess state.round card who state.log
                                                , stage =
                                                    Reading
                                                        { r
                                                            | answers = List.map change r.answers
                                                            , latest = Just card
                                                            , slip = Nothing
                                                            , haul =
                                                                -- Someone can be handed the turn while the
                                                                -- last person's catches are still showing.
                                                                if List.any (\other -> Just other.id == r.latest && other.guessedBy == Just who) r.answers then
                                                                    r.haul ++ [ answer.by ]

                                                                else
                                                                    [ answer.by ]
                                                        }
                                            }
                                                |> settle players
                                                |> giveBonus who
                                    }

                        _ ->
                            game

                _ ->
                    game

        GuessedWrong who ->
            case state.stage of
                Reading r ->
                    if r.turn == Just who then
                        asJudge (passTo (upNext players state r who) r)

                    else
                        game

                _ ->
                    game

        SetTurn who ->
            case state.stage of
                Reading r ->
                    if r.turn /= Nothing && r.turn /= Just who && canGuess players state r who then
                        asJudge (passTo (Just who) r)

                    else
                        game

                _ ->
                    game

        UndoTurn ->
            if takeableBack game /= Nothing then
                asJudge (stepBack players game)

            else
                game

        NextPrompt ->
            case state.stage of
                Reading _ ->
                    let
                        remembered =
                            remember game

                        paid =
                            payJudge state

                        judged =
                            addPoints 1 state.judge state.judged
                    in
                    asJudge
                        ({ remembered
                            | state =
                                { paid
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

                    paid =
                        payJudge state
                in
                asHost { remembered | state = { paid | stage = Over } }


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
            { game | state = settle players state }


{-| Everybody who can still take a turn, in the order they will guess, starting
with whoever is up. The judge reads, and whoever has been caught is out.
-}
stillIn : Players p -> { s | judge : Maybe PlayerId } -> Round -> List PlayerId
stillIn players { judge } reading =
    Dict.keys players
        |> List.partition (\id -> id >= Maybe.withDefault 0 reading.turn)
        |> (\( after, before ) -> after ++ before)
        |> List.filter (\id -> Just id /= judge && not (List.any (\answer -> answer.by == id && answer.guessedBy /= Nothing) reading.answers))


{-| Somebody needs an answer to go for: not guessed yet, not their own, not the
judge's, and by somebody who is still here to own up.
-}
canGuess : Players p -> { s | judge : Maybe PlayerId } -> Round -> PlayerId -> Bool
canGuess players state reading id =
    List.member id (stillIn players state reading)
        && List.any (\answer -> answer.guessedBy == Nothing && answer.by /= id && Just answer.by /= state.judge && Dict.member answer.by players) reading.answers


{-| Whoever is up after this person, which is the same person again if there is
nobody else, and nobody if there is nothing left to guess.
-}
upNext : Players p -> { s | judge : Maybe PlayerId } -> Round -> PlayerId -> Maybe PlayerId
upNext players state reading id =
    Dict.keys players
        |> List.partition (\other -> other > id)
        |> (\( after, before ) -> after ++ before)
        |> List.filter (canGuess players state reading)
        |> List.head


{-| Make sure that whoever is up has something to guess. If nobody does, the
round is over and the judge has earned their point.
-}
settle : Players p -> State -> State
settle players state =
    case state.stage of
        Reading reading ->
            case reading.turn of
                Just id ->
                    if canGuess players state reading id then
                        state

                    else
                        case upNext players state reading id of
                            Just next ->
                                { state | stage = Reading { reading | turn = Just next } }

                            Nothing ->
                                let
                                    paid =
                                        payJudge state
                                in
                                { paid | stage = Reading { reading | turn = Nothing } }

                Nothing ->
                    state

        _ ->
            state


{-| One point for judging, however the round ends. A round that is over has
already paid it.
-}
payJudge : State -> State
payJudge state =
    case state.stage of
        Reading reading ->
            if reading.turn == Nothing then
                state

            else
                { state | points = addPoints 1 state.judge state.points }

        _ ->
            state


{-| The last guess leaves nobody but the judge to guess, so it's worth that
answer as well.
-}
giveBonus : PlayerId -> State -> State
giveBonus who state =
    case state.stage of
        Reading reading ->
            if reading.turn == Nothing && List.any (\answer -> Just answer.by == state.judge) reading.answers then
                { state | points = addPoints 1 (Just who) state.points, stage = Reading { reading | bonus = Just who } }

            else
                state

        _ ->
            state


logGuess : Int -> Int -> PlayerId -> List Read -> List Read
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
                { read | guessedBy = Just who, place = next }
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
undo : Players p -> Game -> Game
undo players game =
    if undoLosesAnswers game then
        game

    else
        stepBack players game


{-| The last thing that happened, if it was a guess or a change of turn, which the
judge can take back. Anything else is up to the host.
-}
takeableBack : Game -> Maybe LastTurn
takeableBack game =
    case ( game.state.stage, List.map .stage game.history ) of
        ( Reading now, (Reading before) :: _ ) ->
            if { now | slip = Nothing } == { before | slip = Nothing } then
                Nothing

            else if now.answers /= before.answers then
                Maybe.map PointOf before.turn

            else
                Maybe.map TurnOf before.turn

        _ ->
            Nothing


{-| Answers written since then are kept, and the answers stay with whichever
phone is judging now.
-}
stepBack : Players p -> Game -> Game
stepBack players game =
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
                        -- Whoever was up may have left since.
                        |> settle players
            }
